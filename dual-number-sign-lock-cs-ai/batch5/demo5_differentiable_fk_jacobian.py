"""Demo 5 -- Differentiable kinematics: dual numbers THROUGH dual
quaternions (two different nilpotents composed).

Each dual-quaternion component becomes a scalar dual number
a + b*delta, delta^2 = 0 (forward-mode AD), while the dual quaternion
itself carries eps^2 = 0 for translation.  Seeding joint i's angle
with delta-derivative 1 and running 6-DOF forward kinematics (demo1's
arm) yields, in the delta parts of the end-effector position, column i
of the manipulator Jacobian -- exactly, in one seeded pass per joint.

This is the robotics/AI pattern behind differentiable simulators and
learned IK: exact Jacobians through a kinematic chain, no finite
differences.  Checked against (a) the analytic geometric Jacobian
J_i = omega_i x (p_e - o_i) from matrix frames, and (b) central finite
differences over a step sweep.  Also: gradient of a target-reaching
loss ||p_e - target||^2, and timing vs FD vs analytic.

Honest expectation: pure-Python DualScalar objects are slow; analytic
geometric Jacobian (one FK pass + cross products) will beat both dual
and FD here.  Dual-number AD wins on generality (any differentiable
chain, no hand-derived Jacobian) and exactness vs FD -- the same
trade-off as the parent folder's AD benchmarks.  In JAX/PyTorch this
would be compiled; none available on this machine, so no such claim.
"""
from __future__ import annotations

import numpy as np

from demo1_fk_chain import AXES, LINKS, fk_dq, fk_matrix
from dq_lib import DualScalar, cos_dual, dq_to_rt, median_times, sin_dual

D = DualScalar


def _quat_mul(a, b):
    return [a[0]*b[0] - a[1]*b[1] - a[2]*b[2] - a[3]*b[3],
            a[0]*b[1] + a[1]*b[0] + a[2]*b[3] - a[3]*b[2],
            a[0]*b[2] - a[1]*b[3] + a[2]*b[0] + a[3]*b[1],
            a[0]*b[3] + a[1]*b[2] - a[2]*b[1] + a[3]*b[0]]


def _dq_from_rt(axis, angle: D, link):
    """Dual-quaternion (8 DualScalars) for rotation+link translation."""
    ax = np.asarray(axis, dtype=float)
    ax = ax / np.linalg.norm(ax)
    half = angle * 0.5
    s, c = sin_dual(half), cos_dual(half)
    qr = [c, s * ax[0], s * ax[1], s * ax[2]]
    t_quat = [D(0.0), D(link[0]), D(link[1]), D(link[2])]
    qd = [v * 0.5 for v in _quat_mul(t_quat, qr)]
    return qr + qd


def _dq_mul(a, b):
    real = _quat_mul(a[:4], b[:4])
    dual = [x + y for x, y in zip(_quat_mul(a[:4], b[4:]),
                                  _quat_mul(a[4:], b[:4]))]
    return real + dual


def fk_position_dual(angles):
    """angles: list of DualScalar. Returns end-effector position as
    3 DualScalars (val = position, der = d position / d seeded angle)."""
    q = _dq_from_rt(AXES[0], angles[0], LINKS[0])
    for ax, ang, link in zip(AXES[1:], angles[1:], LINKS[1:]):
        q = _dq_mul(q, _dq_from_rt(ax, ang, link))
    qr, qd = q[:4], q[4:]
    conj = [qr[0], -qr[1], -qr[2], -qr[3]]
    t = [v * 2.0 for v in _quat_mul(qd, conj)[1:]]
    return t


def jacobian_dual(angles) -> np.ndarray:
    J = np.zeros((3, 6))
    for i in range(6):
        seeded = [D(a, 1.0 if j == i else 0.0)
                  for j, a in enumerate(angles)]
        pos = fk_position_dual(seeded)
        J[:, i] = [p.der for p in pos]
    return J


def jacobian_analytic(angles) -> np.ndarray:
    """Geometric Jacobian from matrix frames: J_i = omega_i x (p_e - o_i)."""
    # Cumulative frames A_i = T_0 ... T_i; omega_i uses R_{<i}.
    from dq_lib import matrix4_from_rt
    frames, A = [], np.eye(4)
    omegas = []
    for ax, ang, link in zip(AXES, angles, LINKS):
        omegas.append(A[:3, :3] @ (np.asarray(ax, float)
                                   / np.linalg.norm(ax)))
        A = A @ matrix4_from_rt(ax, ang, link)
        frames.append(A.copy())
    p_e = frames[-1][:3, 3]
    J = np.zeros((3, 6))
    for i in range(6):
        J[:, i] = np.cross(omegas[i], p_e - frames[i][:3, 3])
    return J


def jacobian_fd(angles, h) -> np.ndarray:
    J = np.zeros((3, 6))
    for i in range(6):
        ap, am = list(angles), list(angles)
        ap[i] += h; am[i] -= h
        pp = dq_to_rt(fk_dq(ap))[1]
        pm = dq_to_rt(fk_dq(am))[1]
        J[:, i] = (pp - pm) / (2 * h)
    return J


def main() -> dict:
    angles = np.array([0.4, -0.7, 1.1, 0.3, -0.9, 0.6])
    target = np.array([0.45, 0.20, 0.55])

    J_dual = jacobian_dual(angles)
    J_ana = jacobian_analytic(angles)
    err_dual = float(np.max(np.abs(J_dual - J_ana)))
    assert err_dual < 1e-12

    sweep = []
    for h in [1e-2, 1e-4, 1e-6, 1e-8, 1e-10]:
        err = float(np.max(np.abs(jacobian_fd(angles, h) - J_ana)))
        sweep.append({"h": h, "central_fd_jacobian_max_err": err})

    # Loss gradient: L = ||p_e - target||^2, grad = 2 J^T (p_e - target).
    p_e = dq_to_rt(fk_dq(angles))[1]
    grad_dual = 2.0 * J_dual.T @ (p_e - target)
    grad_ana = 2.0 * J_ana.T @ (p_e - target)
    grad_err = float(np.max(np.abs(grad_dual - grad_ana)))

    # One gradient-descent IK run using the dual Jacobian (damped least
    # squares step from J_dual each iteration) -- does it reach target?
    a = angles.copy()
    for _ in range(60):
        p = dq_to_rt(fk_dq(a))[1]
        err_vec = target - p
        if np.linalg.norm(err_vec) < 1e-10:
            break
        J = jacobian_dual(a)
        step = J.T @ np.linalg.solve(J @ J.T + 1e-8 * np.eye(3), err_vec)
        a = a + step
    ik_final_err = float(np.linalg.norm(target - dq_to_rt(fk_dq(a))[1]))
    ik_iters = _ + 1

    jac_t = median_times({"dual": lambda: jacobian_dual(angles),
                          "fd": lambda: jacobian_fd(angles, 1e-6),
                          "ana": lambda: jacobian_analytic(angles)}, repeats=7)
    t_dual, t_fd, t_ana = jac_t["dual"], jac_t["fd"], jac_t["ana"]

    result = {
        "angles_rad": angles.tolist(),
        "jacobian_max_err_dual_vs_analytic": err_dual,
        "fd_sweep": sweep,
        "loss_grad_max_err_dual_vs_analytic": grad_err,
        "ik_damped_least_squares_with_dual_jacobian": {
            "iterations": ik_iters, "final_position_err_m": ik_final_err},
        "jacobian_time_us": {"dual_6_seeded_passes": t_dual * 1e6,
                             "central_fd_12_fk": t_fd * 1e6,
                             "analytic_geometric": t_ana * 1e6},
    }
    print("== Demo5: dual-number AD through dual-quaternion FK ==")
    print(f"Jacobian max err dual vs analytic geometric: {err_dual:.2e}")
    for row in sweep:
        print(f"  central FD h={row['h']:.0e}: max err "
              f"{row['central_fd_jacobian_max_err']:.2e}")
    print(f"loss gradient max err dual vs analytic: {grad_err:.2e}")
    print(f"IK (damped LS, dual Jacobian): {ik_iters} iters, "
          f"final |p-target| = {ik_final_err:.2e} m")
    print(f"Jacobian CPU time: dual {t_dual*1e6:.0f} us (6 seeded passes) vs "
          f"central FD {t_fd*1e6:.0f} us (12 FK) vs "
          f"analytic {t_ana*1e6:.0f} us")
    return result


if __name__ == "__main__":
    main()
