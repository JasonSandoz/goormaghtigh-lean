"""Demo 3: sensitivity of an equilibrium / implicit layer.

Solve x = tanh(A x + p) (a fixed-point "deep equilibrium" layer, spectral
norm of A < 1 so it contracts).  Question: dx/dp in a direction u?
Three routes:
  (a) implicit function theorem: solve (I - diag(sech^2) A) dx = diag(sech^2) u
      -- one linear solve, exact for the converged fixed point;
  (b) dual numbers unrolled through K fixed-point iterations -- what you
      get if you just differentiate the solver code as written;
  (c) central FD: re-solve the fixed point at p +/- h u.
Honest point: (b) is exact for the K-iteration *program* but biased for
the *equilibrium*; the bias decays at the contraction rate.  Dual numbers
differentiate the code you ran, not the equation you meant -- a real
pitfall in differentiable-physics / implicit-layer practice.
"""
from __future__ import annotations

import numpy as np

from dual_vec import median_time, rel_err

rng = np.random.default_rng(2)


def make_problem(n, contract=0.7):
    A = rng.standard_normal((n, n))
    A *= contract / np.linalg.norm(A, 2)
    p = rng.standard_normal(n) * 0.5
    u = rng.standard_normal(n); u /= np.linalg.norm(u)
    return A, p, u


def solve(A, p, tol=1e-13, max_iter=10000):
    x = np.zeros_like(p)
    for _ in range(max_iter):
        x_new = np.tanh(A @ x + p)
        if np.linalg.norm(x_new - x) < tol:
            return x_new
        x = x_new
    raise RuntimeError("no convergence")


def ift_sensitivity(A, p, u):
    x = solve(A, p)
    s = 1 - np.tanh(A @ x + p) ** 2          # sech^2 at the fixed point
    return np.linalg.solve(np.eye(len(p)) - s[:, None] * A, s * u)


def dual_unrolled(A, p, u, K):
    """Seed p with tangent u; push the dual pair through K iterations."""
    x, t = np.zeros_like(p), np.zeros_like(p)
    for _ in range(K):
        z, dz = A @ x + p, A @ t + u
        x = np.tanh(z)
        t = (1 - x ** 2) * dz
    return x, t


def run():
    A, p, u = make_problem(60)
    dx_ref = ift_sensitivity(A, p, u)
    print(f"Equilibrium x=tanh(Ax+p), n=60, |dx/dp . u| = "
          f"{np.linalg.norm(dx_ref):.4f} (IFT reference)")
    rows = []
    for K in (5, 10, 20, 40, 80):
        _, t = dual_unrolled(A, p, u, K)
        row = {"K": K, "dual_unrolled_rel_err_vs_ift": rel_err(t, dx_ref)}
        rows.append(row)
        print(f"  dual unrolled K={K:3d}: rel err vs IFT "
              f"{row['dual_unrolled_rel_err_vs_ift']:.3e}")
    best = (np.inf, None)
    for h in (1e-4, 1e-5, 1e-6, 1e-7):
        fd = (solve(A, p + h * u) - solve(A, p - h * u)) / (2 * h)
        err = rel_err(fd, dx_ref)
        if err < best[0]:
            best = (err, h)
    print(f"  central FD (re-solve): best rel err {best[0]:.3e} at h={best[1]:.0e}")

    scaling = []
    print("Scaling (median ms): IFT solve vs dual-unrolled K=40 vs FD re-solve")
    for n in (30, 60, 120, 240):
        A, p, u = make_problem(n)
        t_ift = median_time(lambda: ift_sensitivity(A, p, u), reps=11)
        t_dual = median_time(lambda: dual_unrolled(A, p, u, 40), reps=11)
        t_fd = median_time(lambda: (solve(A, p + 1e-6 * u)
                                    - solve(A, p - 1e-6 * u)), reps=11)
        scaling.append({"n": n, "ift_ms": t_ift * 1e3,
                        "dual_unrolled40_ms": t_dual * 1e3,
                        "fd_resolve_ms": t_fd * 1e3})
        print(f"  n={n:4d}: IFT {t_ift*1e3:7.3f}  dualK40 {t_dual*1e3:7.3f}"
              f"  FD {t_fd*1e3:7.3f}")
    assert rows[-1]["dual_unrolled_rel_err_vs_ift"] < 1e-10
    return {"unrolled": rows, "fd_best_rel_err": best[0],
            "fd_best_h": best[1], "scaling": scaling}


if __name__ == "__main__":
    run()
