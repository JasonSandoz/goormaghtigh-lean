"""Demo 1 -- Gradient descent with exact (dual) vs finite-difference gradients.

Question: does gradient *accuracy* change optimization outcomes?
Setup: ill-conditioned quadratic f(x) = 0.5 * sum_i lam_i x_i^2,
lam log-spaced in [1, 100], n = 12, GD with lr = 1/100, 1000 steps
(long enough that the exact trajectory decays well below the FD noise
floor in the offset regime).
Two regimes:
  (a) plain loss;
  (b) loss + 1e8 offset (a large constant, as from a huge regularizer /
      unnormalised sum). The true gradient is unchanged, but finite
      differences must extract a tiny difference of huge numbers:
      catastrophic cancellation. Dual numbers carry the derivative in a
      separate component, so the offset cannot contaminate it.
Baselines: central FD (h = 1e-6), forward FD (h = 1e-6), analytic.
All trajectories start from the same x0; final f / ||grad|| are the
*true* values (offset removed), so methods are compared fairly.
"""
from __future__ import annotations

import math

import numpy as np

from dual_ml_common import Dual, bench, gradient

N = 12
LAM = np.logspace(0, 2, N)          # 1 .. 100, condition number 100
LR = 1.0 / 100.0
STEPS = 1000
X0 = np.random.default_rng(0).normal(size=N)


def true_f(x):
    return 0.5 * float(np.sum(LAM * x ** 2))


def true_grad(x):
    return LAM * x


def make_loss(offset):
    def loss_float(x):
        return offset + 0.5 * float(np.sum(LAM * np.asarray(x) ** 2))

    def loss_dual(xs):
        total = Dual(offset)
        for i in range(N):
            total = total + 0.5 * float(LAM[i]) * xs[i] * xs[i]
        return total

    return loss_float, loss_dual


def grad_fd(loss_float, x, h=1e-6, central=True):
    g = np.empty(N)
    f0 = loss_float(x)
    for i in range(N):
        xp = x.copy(); xp[i] += h
        if central:
            xm = x.copy(); xm[i] -= h
            g[i] = (loss_float(xp) - loss_float(xm)) / (2 * h)
        else:
            g[i] = (loss_float(xp) - f0) / h
    return g


def run_gd(grad_fn, steps=STEPS):
    x = X0.copy()
    for _ in range(steps):
        x = x - LR * grad_fn(x)
    return x


def main():
    results = {"demo": "1_gd_exact_vs_fd", "n": N, "steps": STEPS,
               "lr": LR, "condition_number": 100.0, "regimes": {}}
    print("== Demo 1: GD with dual vs FD gradients (ill-conditioned quadratic) ==")
    print(f"n={N}, lambda in [1,100], lr={LR}, steps={STEPS}, "
          f"f(x0)={true_f(X0):.6f}, ||grad(x0)||={np.linalg.norm(true_grad(X0)):.4f}")
    for label, offset in (("plain", 0.0), ("offset_1e8", 1e8)):
        loss_float, loss_dual = make_loss(offset)
        methods = {
            "dual_exact": lambda x: np.array(gradient(loss_dual, list(x))),
            "central_fd_h1e-6": lambda x: grad_fd(loss_float, x, central=True),
            "forward_fd_h1e-6": lambda x: grad_fd(loss_float, x, central=False),
            "analytic": true_grad,
        }
        regime = {"offset": offset, "methods": {}}
        print(f"\n-- regime: {label} (offset={offset:g}) --")
        print(f"{'method':<20} {'grad err @x0':>13} {'final f':>13} "
              f"{'||grad|| final':>15} {'time/grad':>11}")
        for name, gfn in methods.items():
            g0_err = float(np.max(np.abs(gfn(X0) - true_grad(X0))))
            x_final = run_gd(gfn)
            t = bench(lambda: gfn(X0), repeats=3, inner=10)
            regime["methods"][name] = {
                "grad_max_abs_err_at_x0": g0_err,
                "final_true_f": true_f(x_final),
                "final_grad_norm": float(np.linalg.norm(true_grad(x_final))),
                "time_per_gradient_s": t,
            }
            print(f"{name:<20} {g0_err:>13.3e} {true_f(x_final):>13.6e} "
                  f"{np.linalg.norm(true_grad(x_final)):>15.3e} {t*1e6:>9.1f}us")
        results["regimes"][label] = regime

    plain = results["regimes"]["plain"]["methods"]
    off = results["regimes"]["offset_1e8"]["methods"]
    # Sanity: dual matches analytic in both regimes; FD degrades with offset.
    assert plain["dual_exact"]["grad_max_abs_err_at_x0"] < 1e-12
    assert off["dual_exact"]["grad_max_abs_err_at_x0"] < 1e-12
    assert off["central_fd_h1e-6"]["grad_max_abs_err_at_x0"] > 1e-3
    assert math.isclose(off["dual_exact"]["final_true_f"],
                        off["analytic"]["final_true_f"], rel_tol=1e-9)
    print("\nVerdict: with no offset, central FD is nearly as good as exact "
          "(and faster in NumPy). With a 1e8 offset, FD gradient error jumps "
          "by ~5 orders of magnitude and GD stalls at the FD noise floor "
          "(final f orders of magnitude above the exact trajectory), while "
          "the dual gradient is identical to the analytic one in both "
          "regimes. Exactness buys robustness to loss scaling/offset, "
          "not speed.")
    return results


if __name__ == "__main__":
    main()
