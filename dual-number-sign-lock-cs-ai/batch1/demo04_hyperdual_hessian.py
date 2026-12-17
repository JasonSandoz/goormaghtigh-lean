"""Demo 4: exact Hessians via hyper-dual numbers vs finite differences.

Hyper-dual seeding (e1, e2) carries the exact mixed partial in the e1e2
coefficient: n^2 passes, no step size. FD Hessian uses central differences
of f (diagonal) and the 4-point mixed stencil (off-diagonal), with an
h-sweep at n=4 to show its error floor. Rosenbrock, checked against the
analytic Hessian. Relevant to Newton methods / curvature in AI optimisation.
"""
from __future__ import annotations

import numpy as np

from common import hessian, median_time, us
from demo03_gradient_scaling import rosenbrock_rows

SIZES = [2, 4, 8, 16]


def rosenbrock_generic(xs):  # works for float / Dual / HyperDual entries
    total = xs[0] * 0
    for i in range(len(xs) - 1):
        total = total + 100 * (xs[i + 1] - xs[i] ** 2) ** 2 + (1 - xs[i]) ** 2
    return total


def hessian_analytic(x):
    n = len(x)
    H = np.zeros((n, n))
    for i in range(n - 1):
        H[i, i] += -400 * (x[i + 1] - 3 * x[i] ** 2) + 2
        H[i, i + 1] += -400 * x[i]
        H[i + 1, i] += -400 * x[i]
        H[i + 1, i + 1] += 200
    return H


def hessian_fd(x, h):
    n = len(x)
    f = lambda v: float(rosenbrock_rows(np.atleast_2d(v))[0])
    H = np.zeros((n, n))
    for i in range(n):
        ei = np.eye(n)[i] * h
        H[i, i] = (f(x + ei) - 2 * f(x) + f(x - ei)) / h**2
        for j in range(i + 1, n):
            ej = np.eye(n)[j] * h
            H[i, j] = H[j, i] = (f(x + ei + ej) - f(x + ei - ej)
                                 - f(x - ei + ej) + f(x - ei - ej)) / (4 * h**2)
    return H


def run() -> dict:
    rows = []
    for n in SIZES:
        x = np.linspace(-0.9, 1.1, n)
        truth = hessian_analytic(x)
        reps = 11 if n <= 2 else (5 if n == 4 else (3 if n == 8 else 1))
        t_hd, H_hd = median_time(
            lambda: np.array(hessian(rosenbrock_generic, list(x))), reps)
        # h-sweep for FD at every n (accuracy only), then time the best h.
        sweep = {h: float(np.max(np.abs(hessian_fd(x, h) - truth)))
                 for h in (1e-2, 1e-3, 1e-4, 1e-5, 1e-6)}
        best_h = min(sweep, key=sweep.get)
        t_fd, _ = median_time(lambda: hessian_fd(x, best_h), reps)
        row = {
            "n_inputs": n, "timing_repeats": reps,
            "hyperdual_us": us(t_hd),
            "hyperdual_max_abs_error": float(np.max(np.abs(H_hd - truth))),
            "fd_best_h": best_h, "fd_best_max_abs_error": sweep[best_h],
            "fd_us_at_best_h": us(t_fd),
            "fd_error_by_h": {f"{h:.0e}": e for h, e in sweep.items()},
        }
        assert row["hyperdual_max_abs_error"] < 1e-9, row
        rows.append(row)
    return {"demo": "04_hyperdual_hessian", "rows": rows}


if __name__ == "__main__":
    for r in run()["rows"]:
        print(f"n={r['n_inputs']:>3}: hyper-dual {r['hyperdual_us']:>10.1f} us "
              f"err {r['hyperdual_max_abs_error']:.1e} | FD best h={r['fd_best_h']:.0e} "
              f"{r['fd_us_at_best_h']:>10.1f} us err {r['fd_best_max_abs_error']:.1e} | "
              f"FD err by h: " + ", ".join(f"{h}:{e:.0e}" for h, e in r["fd_error_by_h"].items()))
