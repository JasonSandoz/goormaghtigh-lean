"""Demo 4 -- Hessian-vector products (HVPs) with dual numbers.

Trick: write the *gradient* function generically, then evaluate it on
dual numbers seeded with a direction v. The derivative component of
the output is exactly H v (forward-over-reverse / forward-over-analytic),
at the cost of one gradient evaluation -- no Hessian matrix formed.
HVPs power Hessian-free optimization (Newton-CG), curvature estimation
(power iteration for the top eigenvalue, used in sharpness-aware /
generalization analysis), and gradient penalties.

Parts:
  A. Accuracy/time: H v for Rosenbrock n=64, dual-HVP vs central FD of
     the analytic gradient vs analytic H v. (FD of a vectorised NumPy
     gradient may well be faster in wall time -- report whatever happens.)
  B. Power iteration with dual HVPs only -> largest Hessian eigenvalue
     at the Rosenbrock optimum-ish point x = (1,...,1) perturbed,
     checked against numpy.linalg.eigvalsh of the analytic Hessian.
  C. Hessian-free Newton-CG for logistic regression (d=20, N=300):
     each Newton step solves H step = grad by CG using only dual HVPs
     (gradient function written over Duals). Compare iterations/final
     loss vs plain GD with dual gradients.
"""
from __future__ import annotations

import numpy as np

from dual_ml_common import Dual, bench, sigmoid_dual

# ---------------------------------------------------------- Rosenbrock
def rosen_grad_float(x):
    g = np.zeros_like(x)
    d = x[1:] - x[:-1] ** 2
    g[:-1] += -400.0 * x[:-1] * d - 2.0 * (1.0 - x[:-1])
    g[1:] += 200.0 * d
    return g


def rosen_hess_float(x):
    n = len(x)
    H = np.zeros((n, n))
    for i in range(n - 1):
        H[i, i] += 1200.0 * x[i] ** 2 - 400.0 * x[i + 1] + 2.0
        H[i, i + 1] += -400.0 * x[i]
        H[i + 1, i] += -400.0 * x[i]
        H[i + 1, i + 1] += 200.0
    return H


def rosen_grad_dual(xs):
    """Gradient formula written generically over Dual inputs."""
    n = len(xs)
    g = [Dual(0.0) for _ in range(n)]
    for i in range(n - 1):
        d = xs[i + 1] - xs[i] * xs[i]
        g[i] = g[i] - 400.0 * xs[i] * d - 2.0 * (1.0 - xs[i])
        g[i + 1] = g[i + 1] + 200.0 * d
    return g


def hvp_dual(grad_dual_fn, x, v):
    seeded = [Dual(float(x[i]), float(v[i])) for i in range(len(x))]
    return np.array([gi.der for gi in grad_dual_fn(seeded)])


def hvp_fd(grad_fn, x, v, h=1e-6):
    return (grad_fn(x + h * v) - grad_fn(x - h * v)) / (2 * h)


# ------------------------------------------------- logistic Newton-CG
rng = np.random.default_rng(3)
N_DATA, D = 300, 20
X = rng.normal(size=(N_DATA, D))
XA = np.hstack([X, np.ones((N_DATA, 1))])
W_TRUE = rng.normal(size=D + 1)
Y = (rng.uniform(size=N_DATA)
     < 1.0 / (1.0 + np.exp(-(XA @ W_TRUE)))).astype(float)
LAM = 1e-2


def logreg_loss(w):
    z = XA @ w
    return float(np.mean(np.logaddexp(0.0, z) - Y * z)
                 + 0.5 * LAM * np.sum(w[:-1] ** 2))


def logreg_grad_np(w):
    p = 1.0 / (1.0 + np.exp(-(XA @ w)))
    g = XA.T @ (p - Y) / N_DATA
    g[:-1] += LAM * w[:-1]
    return g


def logreg_grad_dual(params):
    """Analytic gradient, generic over Dual params -> dual HVP."""
    g = [Dual(0.0) for _ in range(D + 1)]
    for n in range(N_DATA):
        z = params[D]
        for j in range(D):
            z = z + params[j] * float(X[n, j])
        r = sigmoid_dual(z) - float(Y[n])          # residual, Dual
        for j in range(D):
            g[j] = g[j] + r * (float(X[n, j]) / N_DATA)
        g[D] = g[D] + r * (1.0 / N_DATA)
    for j in range(D):
        g[j] = g[j] + params[j] * LAM
    return g


def cg_solve(hvp, b, tol=1e-10, max_iter=100):
    x = np.zeros_like(b)
    r = b - hvp(x)
    p = r.copy()
    rs = float(r @ r)
    for it in range(1, max_iter + 1):
        Hp = hvp(p)
        alpha = rs / float(p @ Hp)
        x = x + alpha * p
        r = r - alpha * Hp
        rs_new = float(r @ r)
        if np.sqrt(rs_new) < tol:
            return x, it
        p = r + (rs_new / rs) * p
        rs = rs_new
    return x, max_iter


def main():
    print("== Demo 4: Hessian-vector products via dual numbers ==")
    results = {"demo": "4_hessian_vector_products"}

    # A. accuracy / time, Rosenbrock n=64
    n = 64
    r = np.random.default_rng(4)
    x = r.normal(size=n)
    v = r.normal(size=n); v /= np.linalg.norm(v)
    true = rosen_hess_float(x) @ v
    err_dual = float(np.max(np.abs(hvp_dual(rosen_grad_dual, x, v) - true)))
    err_fd = float(np.max(np.abs(hvp_fd(rosen_grad_float, x, v) - true)))
    t_dual = bench(lambda: hvp_dual(rosen_grad_dual, x, v), repeats=5, inner=20)
    t_fd = bench(lambda: hvp_fd(rosen_grad_float, x, v), repeats=5, inner=50)
    results["A_rosenbrock_hvp"] = {
        "n": n, "err_dual": err_dual, "err_central_fd": err_fd,
        "time_dual_s": t_dual, "time_fd_numpy_s": t_fd}
    print(f"A. Rosenbrock n={n} Hv: dual err {err_dual:.3e} ({t_dual*1e6:.0f}us), "
          f"central-FD err {err_fd:.3e} ({t_fd*1e6:.0f}us)")

    # B. power iteration, dual HVPs only
    x_star = np.ones(16) + 0.05 * np.random.default_rng(5).normal(size=16)
    lam_true = float(np.linalg.eigvalsh(rosen_hess_float(x_star))[-1])
    vec = np.random.default_rng(6).normal(size=16)
    vec /= np.linalg.norm(vec)
    for _ in range(500):
        hv = hvp_dual(rosen_grad_dual, x_star, vec)
        lam_est = float(vec @ hv)
        vec = hv / np.linalg.norm(hv)
    results["B_power_iteration"] = {
        "lambda_max_true": lam_true, "lambda_max_est_dual_hvp": lam_est,
        "abs_err": abs(lam_est - lam_true), "iterations": 500}
    print(f"B. power iteration (dual HVPs only): lambda_max est {lam_est:.6f} "
          f"vs true {lam_true:.6f}, err {abs(lam_est-lam_true):.3e}")

    # C. Hessian-free Newton-CG vs GD, logistic regression
    w = np.zeros(D + 1)
    total_cg = 0
    newton_iters = 0
    for newton_iters in range(1, 21):
        g = logreg_grad_np(w)
        if np.linalg.norm(g) < 1e-8:
            newton_iters -= 1
            break
        step, cg_iters = cg_solve(
            lambda p: hvp_dual(logreg_grad_dual, w, p), g)
        total_cg += cg_iters
        w = w - step
    w_newton, loss_newton = w, logreg_loss(w)

    w = np.zeros(D + 1)
    gd_iters = 0
    for gd_iters in range(1, 2001):
        g = logreg_grad_np(w)
        if np.linalg.norm(g) < 1e-8:
            gd_iters -= 1
            break
        w = w - 1.0 * g
    results["C_newton_cg_vs_gd"] = {
        "params": D + 1, "n_data": N_DATA,
        "newton_iters": newton_iters, "total_cg_hvp_evals": total_cg,
        "newton_final_loss": loss_newton,
        "gd_iters_lr1": gd_iters, "gd_final_loss": logreg_loss(w)}
    print(f"C. logistic d={D}: Newton-CG {newton_iters} Newton iters "
          f"({total_cg} dual HVPs) loss {loss_newton:.8f}; "
          f"GD {gd_iters} iters loss {logreg_loss(w):.8f}")

    assert err_dual < 1e-9
    assert abs(lam_est - lam_true) < 1e-6
    assert loss_newton <= logreg_loss(w) + 1e-9
    print("\nVerdict: one seeded dual pass through a gradient function gives "
          "an exact HVP -- enough for power iteration and Hessian-free "
          "Newton-CG with no Hessian matrix and no FD step. In pure Python "
          "it is slower than FD of a vectorised NumPy gradient; in a "
          "compiled framework the same trick (forward-over-reverse) is "
          "standard and cheap.")
    return results


if __name__ == "__main__":
    main()
