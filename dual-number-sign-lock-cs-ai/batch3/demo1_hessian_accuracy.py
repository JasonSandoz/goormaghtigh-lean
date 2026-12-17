"""Demo 1 -- Hyper-dual Hessian accuracy + scaling benchmark.

Question: how accurate is a hyper-dual Hessian vs finite differences,
and what does it cost as n grows?
Ground truth: analytic Rosenbrock Hessian.  FD uses function values only
(central differences), swept over step size h -- we report FD at its
*best* h as well as at a careless h, so the baseline is not strawmanned.
"""
from __future__ import annotations

import numpy as np

from hyperdual import hessian_and_grad
from problems import (fd_hessian, median_time, rosenbrock, rosenbrock_grad,
                      rosenbrock_h, rosenbrock_hess)


def run():
    rng = np.random.default_rng(0)
    out = {}

    # ---- accuracy at n=8, FD step sweep
    n = 8
    x = rng.standard_normal(n)
    H_true = rosenbrock_hess(x)
    g_true = rosenbrock_grad(x)
    t_hd, (val, g_hd, H_hd, passes) = median_time(
        lambda: hessian_and_grad(rosenbrock_h, x), repeats=7)
    err_hd = float(np.max(np.abs(H_hd - H_true)))
    err_g = float(np.max(np.abs(g_hd - g_true)))
    print(f"[demo1] Rosenbrock n={n} at random x (seed 0)")
    print(f"  hyper-dual Hessian: max|err|={err_hd:.3e}  grad max|err|={err_g:.3e}"
          f"  passes={passes} (=n(n+1)/2)  median time={t_hd*1e3:.2f} ms")

    sweep = []
    for h in [1e-1, 1e-2, 1e-3, 1e-4, 1e-5, 1e-6, 1e-7]:
        t_fd, H_fd = median_time(lambda h=h: fd_hessian(rosenbrock, x, h),
                                 repeats=3)
        err = float(np.max(np.abs(H_fd - H_true)))
        sweep.append({"h": h, "max_err": err, "time_ms": t_fd * 1e3})
        print(f"  FD Hessian h={h:.0e}: max|err|={err:.3e}  median time={t_fd*1e3:.2f} ms")
    best_fd = min(sweep, key=lambda r: r["max_err"])
    print(f"  -> best FD over sweep: h={best_fd['h']:.0e} err={best_fd['max_err']:.3e}; "
          f"hyper-dual is {best_fd['max_err']/max(err_hd,1e-300):.3g}x more accurate "
          f"with no h to tune")
    out["accuracy_n8"] = {
        "hyperdual_max_err": err_hd, "hyperdual_grad_max_err": err_g,
        "hyperdual_passes": passes, "hyperdual_time_ms": t_hd * 1e3,
        "fd_sweep": sweep, "fd_best": best_fd,
    }

    # ---- scaling n = 2..32: hyper-dual vs analytic vs FD (best-ish h=1e-4)
    print("[demo1] scaling (median ms, max Hessian error vs analytic):")
    scaling = []
    for n in [2, 4, 8, 16, 32]:
        x = rng.standard_normal(n)
        H_true = rosenbrock_hess(x)
        reps = 5 if n <= 16 else 3
        t_hd, (_, _, H_hd, passes) = median_time(
            lambda x=x: hessian_and_grad(rosenbrock_h, x), repeats=reps)
        t_an, _ = median_time(lambda x=x: rosenbrock_hess(x), repeats=reps)
        t_fd, H_fd = median_time(lambda x=x: fd_hessian(rosenbrock, x, 1e-4),
                                 repeats=reps)
        row = {"n": n, "passes": passes,
               "hyperdual_ms": t_hd * 1e3,
               "hyperdual_err": float(np.max(np.abs(H_hd - H_true))),
               "analytic_ms": t_an * 1e3,
               "fd_ms": t_fd * 1e3,
               "fd_err_h1e-4": float(np.max(np.abs(H_fd - H_true)))}
        scaling.append(row)
        print(f"  n={n:2d} passes={passes:4d}  hyper-dual {row['hyperdual_ms']:8.2f} ms "
              f"err={row['hyperdual_err']:.2e} | analytic {row['analytic_ms']:7.3f} ms | "
              f"FD {row['fd_ms']:8.2f} ms err={row['fd_err_h1e-4']:.2e}")
    out["scaling"] = scaling
    print("  Honest read: hyper-dual error is roundoff-level at every n and "
          "needs no step size, but cost grows as O(n^2) seeded passes in "
          "pure Python; a hand-derived analytic Hessian (when available) "
          "is far faster, and FD is competitive on time at large n while "
          "carrying a truncation/cancellation error floor.")
    out["verdict"] = ("Exactness win, not a speed win: roundoff-level Hessian "
                      "error with no h, at O(n^2)-pass pure-Python cost.")
    return out


if __name__ == "__main__":
    run()
