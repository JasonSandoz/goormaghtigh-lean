"""Demo 4: Gauss-Newton nonlinear least squares with a dual Jacobian.

Fit y(t) = a*exp(-b t) + c*sin(d t + e)  (5 params, 200 residuals) to
noisy data.  Gauss-Newton needs the residual Jacobian J (200x5): many
outputs, few inputs -- forward mode's home turf.  One multi-directional
dual pass (5 tangents carried together) gives J exactly; central FD
needs 10 residual evaluations and has a step-size error floor that shows
up as a noisier final fit.  Also reports parameter sensitivity: the
linearised covariance sigma^2 (J^T J)^{-1} from the dual Jacobian.
"""
from __future__ import annotations

import numpy as np

from dual_vec import d_exp, d_sin, expand_val, median_time, rel_err

rng = np.random.default_rng(3)
THETA_TRUE = np.array([2.0, 0.8, 1.5, 3.0, 0.4])
T = np.linspace(0, 4, 200)
SIGMA = 0.02
Y = (THETA_TRUE[0] * np.exp(-THETA_TRUE[1] * T)
     + THETA_TRUE[2] * np.sin(THETA_TRUE[3] * T + THETA_TRUE[4])
     + rng.standard_normal(len(T)) * SIGMA)


def resid(theta):
    a, b, c, d, e = theta
    return a * np.exp(-b * T) + c * np.sin(d * T + e) - Y


def resid_jac_dual(theta):
    """Multi-directional dual: each parameter seeded with a unit tangent."""
    a, b, c, d, e = theta
    eye = np.eye(5)
    # dual pairs; tangent axis = parameter axis (trailing)
    da = (np.full_like(T, a), np.tile(eye[0], (len(T), 1)))
    # exp(-b t): val (m,), tan (m,5)
    arg = (-b * T, -np.outer(T, eye[1]))
    ex = d_exp(arg)
    term1 = (da[0] * ex[0], da[1] * expand_val(ex[0], da[1])
             + expand_val(da[0], ex[1]) * ex[1])
    dc = (np.full_like(T, c), np.tile(eye[2], (len(T), 1)))
    phase = (d * T + e, np.outer(T, eye[3]) + np.tile(eye[4], (len(T), 1)))
    sn = d_sin(phase)
    term2 = (dc[0] * sn[0], dc[1] * expand_val(sn[0], dc[1])
             + expand_val(dc[0], sn[1]) * sn[1])
    return term1[0] + term2[0] - Y, term1[1] + term2[1]


def resid_jac_analytic(theta):
    a, b, c, d, e = theta
    ex, ph = np.exp(-b * T), d * T + e
    return np.column_stack([ex, -a * T * ex, np.sin(ph),
                            c * T * np.cos(ph), c * np.cos(ph)])


def resid_jac_fd(theta, h=1e-6):
    return np.column_stack([
        (resid(theta + h * np.eye(5)[i])
         - resid(theta - h * np.eye(5)[i])) / (2 * h) for i in range(5)])


def gauss_newton(jac_fn, theta0, iters=50):
    theta = theta0.copy()
    for it in range(iters):
        r = resid(theta)
        J = jac_fn(theta)
        step = np.linalg.solve(J.T @ J + 1e-10 * np.eye(5), -J.T @ r)
        theta = theta + step
        if np.linalg.norm(step) < 1e-12:
            return theta, it + 1
    return theta, iters


def run():
    theta0 = THETA_TRUE * np.array([1.3, 0.7, 0.8, 1.15, 1.5])
    _, J = resid_jac_dual(theta0)
    J_ref = resid_jac_analytic(theta0)
    print(f"Jacobian at start: dual rel err {rel_err(J, J_ref):.2e}, "
          f"central FD rel err {rel_err(resid_jac_fd(theta0), J_ref):.2e}")
    t_dual = median_time(lambda: resid_jac_dual(theta0), reps=51)
    t_fd = median_time(lambda: resid_jac_fd(theta0), reps=51)
    print(f"Jacobian timing: dual {t_dual*1e3:.3f} ms, FD {t_fd*1e3:.3f} ms")

    out = {}
    for name, jac_fn in (("dual", lambda th: resid_jac_dual(th)[1]),
                         ("fd", resid_jac_fd),
                         ("analytic", resid_jac_analytic)):
        theta, iters = gauss_newton(jac_fn, theta0)
        rms = float(np.sqrt(np.mean(resid(theta) ** 2)))
        out[name] = {"theta": theta.tolist(), "iters": iters, "rms": rms,
                      "param_err_vs_true": float(np.linalg.norm(theta - THETA_TRUE))}
        print(f"GN[{name:8s}] iters={iters} rms={rms:.5f} "
              f"|theta-theta_true|={out[name]['param_err_vs_true']:.4f} "
              f"theta={np.round(theta, 4)}")

    theta_hat, _ = gauss_newton(lambda th: resid_jac_dual(th)[1], theta0)
    _, J = resid_jac_dual(theta_hat)
    cov = SIGMA ** 2 * np.linalg.inv(J.T @ J)
    se = np.sqrt(np.diag(cov))
    print(f"Linearised param std errors (dual J): {np.round(se, 4)}; "
          f"actual errors {np.round(np.abs(theta_hat - THETA_TRUE), 4)}")
    assert rel_err(J, resid_jac_analytic(theta_hat)) < 1e-12
    return {"jac_dual_rel_err": rel_err(resid_jac_dual(theta0)[1], J_ref),
            "jac_fd_rel_err": rel_err(resid_jac_fd(theta0), J_ref),
            "jac_dual_ms": t_dual * 1e3, "jac_fd_ms": t_fd * 1e3,
            "fits": out, "param_std_errors": se.tolist()}


if __name__ == "__main__":
    run()
