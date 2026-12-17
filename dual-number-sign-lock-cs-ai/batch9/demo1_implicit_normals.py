"""Demo 1 -- Implicit-surface normals: dual gradient vs finite differences.

Shading / SDF rendering needs grad f / |grad f| at many points.  Three
seeded vectorised-dual passes give the exact gradient; central differences
need 6 float evaluations and carry truncation + cancellation error.
Truth: closed-form gradients of a torus implicit and a gyroid.
"""
from __future__ import annotations

import numpy as np

from dual_geom import VD, dcos, dsin, dsqrt, median_time, vd_gradient

R_TORUS, r_TORUS = 1.2, 0.45


def torus(p):
    x, y, z = p
    q = dsqrt(x * x + y * y) - R_TORUS
    return q * q + z * z - r_TORUS ** 2


def torus_grad_exact(pts):
    x, y, z = pts[:, 0], pts[:, 1], pts[:, 2]
    rho = np.sqrt(x ** 2 + y ** 2)
    q = rho - R_TORUS
    return np.column_stack([2 * q * x / rho, 2 * q * y / rho, 2 * z])


def gyroid(p):
    x, y, z = p
    return dsin(x) * dcos(y) + dsin(y) * dcos(z) + dsin(z) * dcos(x)


def gyroid_grad_exact(pts):
    x, y, z = pts[:, 0], pts[:, 1], pts[:, 2]
    return np.column_stack([
        np.cos(x) * np.cos(y) - np.sin(z) * np.sin(x),
        -np.sin(x) * np.sin(y) + np.cos(y) * np.cos(z),
        -np.sin(y) * np.sin(z) + np.cos(z) * np.cos(x),
    ])


def fd_gradient(f, pts, h):
    grad = np.empty_like(pts)
    for i in range(3):
        step = np.zeros(3)
        step[i] = h
        grad[:, i] = (f([pts[:, j] + step[j] for j in range(3)])
                      - f([pts[:, j] - step[j] for j in range(3)])) / (2 * h)
    return grad


def _angle_err(grad, exact):
    a = grad / np.linalg.norm(grad, axis=1, keepdims=True)
    b = exact / np.linalg.norm(exact, axis=1, keepdims=True)
    cross = np.linalg.norm(np.cross(a, b), axis=1)
    return float(np.max(np.arctan2(cross, np.sum(a * b, axis=1))))


def run(n=20000, seed=9):
    rng = np.random.default_rng(seed)
    # Points near the torus surface (where normals are actually used):
    theta = rng.uniform(0, 2 * np.pi, n)
    phi = rng.uniform(0, 2 * np.pi, n)
    rad = r_TORUS + rng.normal(0, 0.02, n)
    pts_t = np.column_stack([(R_TORUS + rad * np.cos(phi)) * np.cos(theta),
                             (R_TORUS + rad * np.cos(phi)) * np.sin(theta),
                             rad * np.sin(phi)])
    pts_g = rng.uniform(-np.pi, np.pi, (n, 3))

    out = {"n_points": n}
    for name, f, exact_fn, pts in [
            ("torus", torus, torus_grad_exact, pts_t),
            ("gyroid", gyroid, gyroid_grad_exact, pts_g)]:
        exact = exact_fn(pts)
        _, g_dual = vd_gradient(f, pts)
        entry = {
            "dual_max_grad_abs_err": float(np.max(np.abs(g_dual - exact))),
            "dual_max_normal_angle_err_rad": _angle_err(g_dual, exact),
            "dual_time_s_median": median_time(lambda: vd_gradient(f, pts)),
            "fd": {},
        }
        for h in (1e-3, 1e-5, 1e-7):
            g_fd = fd_gradient(f, pts, h)
            entry["fd"][f"h={h:g}"] = {
                "max_grad_abs_err": float(np.max(np.abs(g_fd - exact))),
                "max_normal_angle_err_rad": _angle_err(g_fd, exact),
            }
        entry["fd_time_s_median_h1e-5"] = median_time(
            lambda: fd_gradient(f, pts, 1e-5))
        entry["dual_over_fd_time_ratio"] = (
            entry["dual_time_s_median"] / entry["fd_time_s_median_h1e-5"])
        out[name] = entry
    return out


def print_results(r):
    print(f"Demo 1: implicit normals, N={r['n_points']} points/surface")
    for name in ("torus", "gyroid"):
        e = r[name]
        print(f"  {name}: dual max|grad err|={e['dual_max_grad_abs_err']:.3e} "
              f"max normal angle err={e['dual_max_normal_angle_err_rad']:.3e} rad")
        for h, v in e["fd"].items():
            print(f"    FD central {h}: max|grad err|={v['max_grad_abs_err']:.3e} "
                  f"angle err={v['max_normal_angle_err_rad']:.3e} rad")
        print(f"    time: dual {e['dual_time_s_median']*1e3:.2f} ms vs "
              f"FD {e['fd_time_s_median_h1e-5']*1e3:.2f} ms "
              f"(dual/FD = {e['dual_over_fd_time_ratio']:.2f}x)")


if __name__ == "__main__":
    print_results(run())
