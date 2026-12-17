"""Demo 4: differentiating through a root -- implicit vs unrolled vs FD.

AI relevance: implicit layers / deep equilibrium models (DEQ) define a
hidden state as a fixed point / root z* with F(z*, theta) = 0 and need
dz*/dtheta for training.  Two classical routes, both dual-friendly:

  * Implicit differentiation: dz*/dtheta = -F_theta / F_z (scalar), or
    -J^{-1} F_theta (system).  Partials by dual seeding: exact, and the
    cost is one root solve + a few dual evaluations, independent of how
    many iterations the solver took.
  * Unrolled differentiation: seed theta as a Dual and run Newton with
    dual arithmetic throughout; the derivative component converges to
    dz*/dtheta as the iterates converge.  Simple, but you pay dual
    arithmetic on every iteration and the derivative is only as good as
    the solver tolerance / iteration count (measured below).
  * Finite differences on theta: resolve the root at theta +/- h.
    Two extra solves and an h to tune, with the usual error floor.

Scalar problem: f(x, theta) = x^3 + theta*x - 1 = 0, theta = 1.
Analytic truth: dx/dtheta = -x / (3x^2 + theta) at the root.
System problem: F1 = x^2 + y^2 - (1+theta), F2 = x - y - theta,
theta = 0.3; validated against central FD on theta (no closed form
used, so FD is the check and its own error floor is visible).
"""
from __future__ import annotations

import math

from common import Dual, median_time, solve_linear
from demo2_newton_system import jac_dual


def f_scalar(x, theta):
    return x ** 3 + theta * x - 1.0


def solve_scalar(theta, x0=1.0, tol=1e-15, maxit=50):
    """Newton with dual derivative wrt x. theta may itself be a Dual
    (unrolled mode): then x becomes a Dual carrying dx/dtheta."""
    x = Dual(x0, 0.0) if isinstance(theta, Dual) else x0
    for it in range(1, maxit + 1):
        if isinstance(theta, Dual):
            # Dual in theta, plain Newton step on values; derivative
            # propagates through the iteration map.
            y = f_scalar(x, theta)
            d = 3 * x.val ** 2 + theta.val
            step = y / d
            x = x - step
            if abs(step.val) < tol:
                return x, it
        else:
            y = f_scalar(Dual(x, 1.0), theta)
            step = y.val / y.der
            x = x - step
            if abs(step) < tol:
                return x, it
    raise RuntimeError("no convergence")


def implicit_scalar(theta=1.0):
    x, iters = solve_scalar(theta)
    f_theta = f_scalar(x, Dual(theta, 1.0)).der   # seed theta
    f_x = f_scalar(Dual(x, 1.0), theta).der       # seed x
    return x, -f_theta / f_x, iters


def unrolled_scalar(theta=1.0, fixed_iters=None):
    if fixed_iters is None:
        x, iters = solve_scalar(Dual(theta, 1.0))
        return x.val, x.der, iters
    # Exactly k Newton iterations, derivative read off regardless of
    # convergence -- shows derivative error vs iteration count.
    x = Dual(1.0, 0.0)
    th = Dual(theta, 1.0)
    for _ in range(fixed_iters):
        y = f_scalar(x, th)
        d = 3 * x.val ** 2 + theta
        x = x - y / d
    return x.val, x.der, fixed_iters


def fd_scalar(theta=1.0, h=1e-6, central=True):
    if central:
        xp, _ = solve_scalar(theta + h)
        xm, _ = solve_scalar(theta - h)
        return (xp - xm) / (2 * h)
    xp, _ = solve_scalar(theta + h)
    x0, _ = solve_scalar(theta)
    return (xp - x0) / h


# ------------------------------------------------------------------- system
def F_system(z, theta):
    x, y = z
    return [x ** 2 + y ** 2 - (1.0 + theta), x - y - theta]


def solve_system(theta, z0=(1.0, 0.5), tol=1e-14, maxit=50):
    z = list(z0)
    for it in range(1, maxit + 1):
        Fz = F_system(z, theta)
        J = jac_dual(lambda zz: F_system(zz, theta), z)
        step = solve_linear(J, Fz)
        z = [a - s for a, s in zip(z, step)]
        if max(abs(s) for s in step) < tol:
            return z, it
    raise RuntimeError("no convergence")


def implicit_system(theta=0.3):
    z, iters = solve_system(theta)
    J = jac_dual(lambda zz: F_system(zz, theta), z)
    F_theta = [v.der for v in F_system(z, Dual(theta, 1.0))]
    dz = solve_linear(J, [-v for v in F_theta])
    return z, dz, iters


def run():
    theta = 1.0
    x, dx_implicit, iters = implicit_scalar(theta)
    truth = -x / (3 * x ** 2 + theta)
    _, dx_unrolled, it_unrolled = unrolled_scalar(theta)
    unrolled_by_k = []
    for k in range(1, 9):
        xk, dxk, _ = unrolled_scalar(theta, fixed_iters=k)
        unrolled_by_k.append({"k": k, "x_error": abs(xk - x),
                              "dx_error": abs(dxk - truth)})
    fd_sweep = []
    for h in (1e-2, 1e-4, 1e-6, 1e-8, 1e-10):
        fd_sweep.append({"h": h,
                         "forward_error": abs(fd_scalar(theta, h, False) - truth),
                         "central_error": abs(fd_scalar(theta, h, True) - truth)})

    timing = {}
    for name, fn in (("implicit", lambda: implicit_scalar(theta)),
                     ("unrolled", lambda: unrolled_scalar(theta)),
                     ("central_fd", lambda: fd_scalar(theta, 1e-6, True))):
        t, _ = median_time(fn, repeats=7, inner=200)
        timing[name] = t * 1e6

    z, dz, it_sys = implicit_system(0.3)
    h = 1e-6
    zp, _ = solve_system(0.3 + h)
    zm, _ = solve_system(0.3 - h)
    dz_fd = [(a - b) / (2 * h) for a, b in zip(zp, zm)]

    return {
        "scalar": {"theta": theta, "root": x, "dx_dtheta_truth": truth,
                   "implicit": dx_implicit,
                   "implicit_error": abs(dx_implicit - truth),
                   "implicit_iters": iters,
                   "unrolled": dx_unrolled,
                   "unrolled_error": abs(dx_unrolled - truth),
                   "unrolled_iters": it_unrolled,
                   "unrolled_by_k": unrolled_by_k,
                   "fd_sweep": fd_sweep,
                   "timing_us": timing},
        "system": {"theta": 0.3, "z": z, "dz_dtheta_implicit": dz,
                   "dz_dtheta_central_fd": dz_fd,
                   "max_abs_diff_vs_fd":
                       max(abs(a - b) for a, b in zip(dz, dz_fd)),
                   "iters": it_sys},
    }


def main():
    res = run()
    s = res["scalar"]
    print("== Demo 4: differentiating through a root (implicit layer / DEQ "
          "shape) ==")
    print(f"scalar x^3+theta*x-1=0, theta=1: root {s['root']:.15f}, "
          f"dx/dtheta truth {s['dx_dtheta_truth']:.15f}")
    print(f"  implicit dual : {s['implicit']:.15f}  err "
          f"{s['implicit_error']:.2e}  ({s['implicit_iters']} Newton iters, "
          f"{s['timing_us']['implicit']:.1f} us)")
    print(f"  unrolled dual : {s['unrolled']:.15f}  err "
          f"{s['unrolled_error']:.2e}  ({s['unrolled_iters']} iters, "
          f"{s['timing_us']['unrolled']:.1f} us)")
    print(f"  central FD    : err "
          f"{[r for r in s['fd_sweep'] if r['h'] == 1e-6][0]['central_error']:.2e}"
          f" at h=1e-6 (2 extra solves, {s['timing_us']['central_fd']:.1f} us)")
    print("\nunrolled derivative error vs fixed iteration count k "
          "(derivative lags the root):")
    for r in s["unrolled_by_k"]:
        print(f"  k={r['k']}  |x_k-x*| {r['x_error']:.2e}   "
              f"|dx_k/dx - truth| {r['dx_error']:.2e}")
    print("\nFD on theta, error vs h (implicit dual has no h):")
    for r in s["fd_sweep"]:
        print(f"  h={r['h']:.0e}  forward {r['forward_error']:.2e}   "
              f"central {r['central_error']:.2e}")
    y = res["system"]
    print(f"\nsystem theta=0.3: z={['%.12f' % v for v in y['z']]} "
          f"({y['iters']} iters)")
    print(f"  dz/dtheta implicit (dual J + dual F_theta): "
          f"{['%.12f' % v for v in y['dz_dtheta_implicit']]}")
    print(f"  dz/dtheta central FD check               : "
          f"{['%.12f' % v for v in y['dz_dtheta_central_fd']]}")
    print(f"  max |implicit - FD| = {y['max_abs_diff_vs_fd']:.2e} "
          f"(FD's own floor at h=1e-6)")
    print("\nHonest scope: scalar/2D analogue of DEQ training. In a real "
          "framework the\nimplicit route is reverse-mode (adjoint) for "
          "many thetas; dual/forward mode\nfits few-parameter "
          "sensitivities. Python timings are implementation overhead.")
    return res


if __name__ == "__main__":
    main()
