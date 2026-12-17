"""Demo 3 -- Newton's method with hyper-dual Hessians (logistic regression).

Hyper-dual numbers (e1^2 = e2^2 = 0, e1 e2 != 0) give exact second
derivatives: seeding e1 on parameter i and e2 on parameter j makes the
e1e2 component carry the exact Hessian entry H_ij. No finite-difference
step, no hand-derived Hessian formula.

Problem: L2-regularised logistic regression, d = 5 features + bias
(6 params), N = 200 seeded synthetic points, lambda = 1e-3.
Methods, same init w = 0:
  * Newton + hyper-dual Hessian (exact), damped solve (H + 1e-8 I).
  * Newton + central-FD Hessian (h = 1e-4, from loss values).
  * GD + dual exact gradient, lr = 1.0 (loss is ~0.25-Lipschitz here),
    capped at 150 steps (dual gradients in pure Python are slow;
    the cap is reported, not hidden), stop early at ||grad|| < 1e-8.
  * Analytic gradient/Hessian (NumPy) as ground truth for errors.
Report: iterations to ||grad|| < 1e-8, final loss / accuracy,
Hessian error at w=0, median time per Hessian/gradient.
Expectation: Newton converges in ~5-8 iterations vs hundreds for GD;
FD-Newton also converges (convex, well-conditioned -- FD is fine here)
but with a measurably wrong Hessian; hyper-dual Hessian is exact and
slower per evaluation in Python.
"""
from __future__ import annotations

import numpy as np

from dual_ml_common import (Dual, HyperDual, bench, gradient, hessian,
                            sigmoid, softplus_dual, softplus_hyper)

rng = np.random.default_rng(2)
N_DATA, D = 200, 5
X = rng.normal(size=(N_DATA, D))
W_TRUE = np.array([1.5, -2.0, 0.5, 1.0, -0.5, 0.3])   # last = bias
XA = np.hstack([X, np.ones((N_DATA, 1))])
Y = (rng.uniform(size=N_DATA) < 1.0 / (1.0 + np.exp(-(XA @ W_TRUE)))).astype(float)
LAM = 1e-3
P = D + 1


def loss_np(w):
    z = XA @ w
    return float(np.mean(np.logaddexp(0.0, z) - Y * z) + 0.5 * LAM * np.sum(w[:-1] ** 2))


def grad_np(w):
    p = 1.0 / (1.0 + np.exp(-(XA @ w)))
    g = XA.T @ (p - Y) / N_DATA
    g[:-1] += LAM * w[:-1]
    return g


def hess_np(w):
    p = 1.0 / (1.0 + np.exp(-(XA @ w)))
    s = p * (1.0 - p) / N_DATA
    H = (XA * s[:, None]).T @ XA
    H[np.diag_indices(D)] += LAM
    return H


def loss_dual(params):
    total = Dual(0.0)
    for n in range(N_DATA):
        z = params[D]
        for j in range(D):
            z = z + params[j] * float(X[n, j])
        total = total + softplus_dual(z) - float(Y[n]) * z
    reg = Dual(0.0)
    for j in range(D):
        reg = reg + params[j] * params[j]
    return total * (1.0 / N_DATA) + reg * (0.5 * LAM)


def loss_hyper(params):
    total = HyperDual(0.0)
    for n in range(N_DATA):
        z = params[D]
        for j in range(D):
            z = z + params[j] * float(X[n, j])
        total = total + softplus_hyper(z) - float(Y[n]) * z
    reg = HyperDual(0.0)
    for j in range(D):
        reg = reg + params[j] * params[j]
    return total * (1.0 / N_DATA) + reg * (0.5 * LAM)


def grad_dual(w):
    return np.array(gradient(loss_dual, list(w)))


def hess_hyper(w):
    return np.array(hessian(loss_hyper, list(w)))


def hess_fd(w, h=1e-4):
    H = np.empty((P, P))
    for i in range(P):
        for j in range(P):
            wpp = w.copy(); wpp[i] += h; wpp[j] += h
            wpm = w.copy(); wpm[i] += h; wpm[j] -= h
            wmp = w.copy(); wmp[i] -= h; wmp[j] += h
            wmm = w.copy(); wmm[i] -= h; wmm[j] -= h
            H[i, j] = (loss_np(wpp) - loss_np(wpm) - loss_np(wmp)
                       + loss_np(wmm)) / (4 * h * h)
    return H


def accuracy(w):
    return float(np.mean((XA @ w > 0) == (Y > 0.5)))


def run_newton(hess_fn, tol=1e-8, max_iter=50):
    w = np.zeros(P)
    for it in range(1, max_iter + 1):
        g = grad_dual(w)                      # exact gradient for both
        if np.linalg.norm(g) < tol:
            return w, it - 1
        H = hess_fn(w)
        step = np.linalg.solve(H + 1e-8 * np.eye(P), g)
        w = w - step
    return w, max_iter


def run_gd(lr=1.0, tol=1e-8, max_iter=150):
    w = np.zeros(P)
    for it in range(1, max_iter + 1):
        g = grad_dual(w)
        if np.linalg.norm(g) < tol:
            return w, it - 1
        w = w - lr * g
    return w, max_iter


def main():
    print("== Demo 3: Newton (hyper-dual Hessian) vs FD-Newton vs GD ==")
    print(f"logistic regression d={D}+bias, N={N_DATA}, lambda={LAM}, "
          f"loss(w=0)={loss_np(np.zeros(P)):.6f}")
    w0 = np.zeros(P)
    H_true = hess_np(w0)
    err_hyper = float(np.max(np.abs(hess_hyper(w0) - H_true)))
    err_fd = float(np.max(np.abs(hess_fd(w0) - H_true)))
    t_hyper = bench(lambda: hess_hyper(w0), repeats=2, inner=1)
    t_fd = bench(lambda: hess_fd(w0), repeats=3, inner=3)
    t_grad = bench(lambda: grad_dual(w0), repeats=3, inner=3)
    print(f"Hessian max err @0: hyper-dual {err_hyper:.3e} ({t_hyper*1e3:.1f}ms), "
          f"FD {err_fd:.3e} ({t_fd*1e3:.2f}ms); dual gradient {t_grad*1e3:.2f}ms")

    results = {"demo": "3_newton_hyperdual", "n_data": N_DATA, "params": P,
               "hessian_err_hyperdual": err_hyper, "hessian_err_fd": err_fd,
               "time_hessian_hyperdual_s": t_hyper, "time_hessian_fd_s": t_fd,
               "time_gradient_dual_s": t_grad, "methods": {}}
    for name, runner in (("newton_hyperdual", lambda: run_newton(hess_hyper)),
                         ("newton_fd", lambda: run_newton(hess_fd)),
                         ("gd_dual_lr1", run_gd)):
        w, iters = runner()
        results["methods"][name] = {
            "iterations": iters,
            "converged_grad_tol_1e-8": bool(np.linalg.norm(grad_np(w)) < 1e-8),
            "final_loss": loss_np(w),
            "final_grad_norm": float(np.linalg.norm(grad_np(w))),
            "train_accuracy": accuracy(w),
        }
        print(f"{name:<18} iters={iters:>4}  loss={loss_np(w):.8f}  "
              f"||grad||={np.linalg.norm(grad_np(w)):.3e}  acc={accuracy(w):.3f}")
    assert err_hyper < 1e-12
    assert results["methods"]["newton_hyperdual"]["iterations"] <= 10
    print("\nVerdict: exact hyper-dual Hessians make Newton converge in a "
          "handful of iterations with no Hessian derivation and no FD step "
          "to tune; GD had not converged after 150 steps. FD-Newton also "
          "works on this well-conditioned convex problem -- the hyper-dual win is "
          "exactness/robustness, paid for with slower Python evaluation.")
    return results


if __name__ == "__main__":
    main()
