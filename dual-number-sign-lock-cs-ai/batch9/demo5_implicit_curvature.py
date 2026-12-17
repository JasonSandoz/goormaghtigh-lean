"""Demo 5 -- Implicit-surface curvature from a dual gradient+Hessian.

Second-order forward AD (Dual2: value, gradient, Hessian propagated
together) gives grad f and Hess f in one batched pass.  Principal
curvatures are the tangent-plane eigenvalues of
    P Hess(f) P / |grad f|,   P = I - n n^T,  n = grad f/|grad f|
(sign convention: sphere f=|p|^2-R^2 gives kappa1=kappa2=+1/R).
Baseline: FD Hessian (19 field evaluations per point: centre, 6 axial,
12 diagonal) + FD gradient.  Truth: analytic torus curvatures
kappa_tube = 1/r, kappa_ring = cos(phi)/(R + r cos(phi)).
Curvature is where FD hurts most: second differences amplify roundoff
like eps/h^2, so there is an accuracy floor no step size escapes.
"""
from __future__ import annotations

import numpy as np

from dual_geom import dsqrt, dual2_grad_hess, median_time
from demo1_implicit_normals import R_TORUS, r_TORUS, torus


def principal_curvatures(grad, hess):
    """(kappa1, kappa2) sorted, from grad (N,3) and hess (N,3,3)."""
    gn = np.linalg.norm(grad, axis=1)
    n = grad / gn[:, None]
    P = np.eye(3)[None] - n[:, :, None] * n[:, None, :]
    S = P @ hess @ P / gn[:, None, None]
    eig = np.linalg.eigvalsh(S)              # ascending, one ~0 (normal)
    # Drop the eigenvalue closest to zero (the normal direction).
    drop = np.argmin(np.abs(eig), axis=1)
    ks = np.array([np.delete(eig[i], drop[i]) for i in range(len(eig))])
    return np.sort(ks, axis=1)


def fd_grad_hess(f, pts, h):
    n = len(pts)
    grad = np.empty((n, 3))
    hess = np.empty((n, 3, 3))
    f0 = f([pts[:, j] for j in range(3)])
    for i in range(3):
        step = np.zeros(3)
        step[i] = h
        fp = f([pts[:, j] + step[j] for j in range(3)])
        fm = f([pts[:, j] - step[j] for j in range(3)])
        grad[:, i] = (fp - fm) / (2 * h)
        hess[:, i, i] = (fp - 2 * f0 + fm) / h ** 2
    for i in range(3):
        for j in range(i + 1, 3):
            si = np.zeros(3); si[i] = h
            sj = np.zeros(3); sj[j] = h
            fpp = f([pts[:, k] + si[k] + sj[k] for k in range(3)])
            fpm = f([pts[:, k] + si[k] - sj[k] for k in range(3)])
            fmp = f([pts[:, k] - si[k] + sj[k] for k in range(3)])
            fmm = f([pts[:, k] - si[k] - sj[k] for k in range(3)])
            hess[:, i, j] = hess[:, j, i] = (fpp - fpm - fmp + fmm) / (4 * h ** 2)
    return grad, hess


def run(n=5000, seed=9):
    rng = np.random.default_rng(seed)
    theta = rng.uniform(0, 2 * np.pi, n)
    phi = rng.uniform(0, 2 * np.pi, n)
    pts = np.column_stack([(R_TORUS + r_TORUS * np.cos(phi)) * np.cos(theta),
                           (R_TORUS + r_TORUS * np.cos(phi)) * np.sin(theta),
                           r_TORUS * np.sin(phi)])
    k_exact = np.sort(np.column_stack([
        np.full(n, 1.0 / r_TORUS),
        np.cos(phi) / (R_TORUS + r_TORUS * np.cos(phi))]), axis=1)

    _, g, H = dual2_grad_hess(torus, pts)
    k_dual = principal_curvatures(g, H)
    out = {
        "n_points": n,
        "dual2_max_curvature_err": float(np.max(np.abs(k_dual - k_exact))),
        "dual2_mean_curvature_err": float(np.mean(
            np.abs(np.mean(k_dual, axis=1) - np.mean(k_exact, axis=1)))),
        "dual2_gaussian_curvature_max_err": float(np.max(np.abs(
            k_dual[:, 0] * k_dual[:, 1] - k_exact[:, 0] * k_exact[:, 1]))),
        "dual2_time_s_median": median_time(lambda: dual2_grad_hess(torus, pts)),
        "fd": {},
    }
    for h in (1e-2, 1e-3, 1e-4, 1e-5):
        gf, Hf = fd_grad_hess(torus, pts, h)
        kf = principal_curvatures(gf, Hf)
        out["fd"][f"h={h:g}"] = {
            "max_curvature_err": float(np.max(np.abs(kf - k_exact))),
            "gaussian_curvature_max_err": float(np.max(np.abs(
                kf[:, 0] * kf[:, 1] - k_exact[:, 0] * k_exact[:, 1]))),
        }
    out["fd_time_s_median_h1e-3"] = median_time(
        lambda: fd_grad_hess(torus, pts, 1e-3))
    out["dual2_over_fd_time_ratio"] = (out["dual2_time_s_median"]
                                       / out["fd_time_s_median_h1e-3"])
    return out


def print_results(r):
    print(f"Demo 5: torus principal curvatures, N={r['n_points']} surface pts")
    print(f"  dual2 (1 pass): max kappa err {r['dual2_max_curvature_err']:.3e}, "
          f"mean-curv err {r['dual2_mean_curvature_err']:.3e}, "
          f"Gaussian err {r['dual2_gaussian_curvature_max_err']:.3e}, "
          f"{r['dual2_time_s_median']*1e3:.2f} ms")
    for h, v in r["fd"].items():
        print(f"  FD {h}: max kappa err {v['max_curvature_err']:.3e}, "
              f"Gaussian err {v['gaussian_curvature_max_err']:.3e}")
    print(f"  FD time (h=1e-3, 19 evals/pt): "
          f"{r['fd_time_s_median_h1e-3']*1e3:.2f} ms "
          f"(dual2/FD = {r['dual2_over_fd_time_ratio']:.2f}x; "
          f"eigvalsh excluded from both timings)")


if __name__ == "__main__":
    print_results(run())
