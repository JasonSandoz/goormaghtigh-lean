"""Demo 3 -- CAD: Bezier curve tangent/curvature and Bezier surface normal.

One hyper-dual evaluation of a cubic Bezier curve (seed t with e1=e2=1)
returns r, r' and r'' together, hence exact tangent and curvature
kappa = |r' x r''| / |r'|^3.  Two dual evaluations of a bicubic patch
(seed u, then v) return exact partials and the surface normal.
Baselines: central finite differences.  Truth: Bernstein derivative
formulas (derivative control nets), implemented independently.
"""
from __future__ import annotations

import numpy as np

from dual_geom import Dual, HyperDual, median_time

CTRL = np.array([[0.0, 0.0, 0.0], [1.0, 2.0, 0.5],
                 [3.0, 2.5, -0.5], [4.0, 0.0, 1.0]])


def bezier_curve(t, ctrl=CTRL):
    """Generic in t: float, Dual or HyperDual. Returns list of 3 comps."""
    u = 1 - t
    basis = [u * u * u, 3 * u * u * t, 3 * u * t * t, t * t * t]
    return [sum(basis[i] * ctrl[i, k] for i in range(4)) for k in range(3)]


def bezier_curve_exact(t, ctrl=CTRL):
    """(r, r', r'') from derivative control nets."""
    def eval3(c, tt):
        b = np.array([(1 - tt) ** 3, 3 * (1 - tt) ** 2 * tt,
                      3 * (1 - tt) * tt ** 2, tt ** 3])
        return b @ c
    d1 = 3 * np.diff(ctrl, axis=0)                    # quadratic net
    d2 = 2 * np.diff(d1, axis=0)                      # linear net
    r = eval3(ctrl, t)
    rp = np.array([(1 - t) ** 2, 2 * (1 - t) * t, t ** 2]) @ d1
    rpp = np.array([1 - t, t]) @ d2
    return r, rp, rpp


def curvature(rp, rpp):
    return np.linalg.norm(np.cross(rp, rpp)) / np.linalg.norm(rp) ** 3


# Bicubic patch: wavy control net, deterministic.
_u = np.linspace(0, 3, 4)
PATCH = np.array([[[i, j, 0.4 * np.sin(i * 1.3) * np.cos(j * 1.1)
                     + 0.15 * i * j / 3] for j in range(4)] for i in range(4)],
                 dtype=float)
PATCH[:, :, 0] = _u[:, None]
PATCH[:, :, 1] = _u[None, :]


def _bern3(t):
    u = 1 - t
    return [u * u * u, 3 * u * u * t, 3 * u * t * t, t * t * t]


def bezier_surface(u, v, ctrl=PATCH):
    bu, bv = _bern3(u), _bern3(v)
    return [sum(bu[i] * bv[j] * ctrl[i, j, k]
                for i in range(4) for j in range(4)) for k in range(3)]


def bezier_surface_exact(u, v, ctrl=PATCH):
    def bern(t):
        return np.array([(1 - t) ** 3, 3 * (1 - t) ** 2 * t,
                         3 * (1 - t) * t ** 2, t ** 3])
    def bern2(t):
        return np.array([(1 - t) ** 2, 2 * (1 - t) * t, t ** 2])
    bu, bv = bern(u), bern(v)
    du = 3 * np.diff(ctrl, axis=0)      # (3,4,3)
    dv = 3 * np.diff(ctrl, axis=1)      # (4,3,3)
    r = np.einsum("i,j,ijk->k", bu, bv, ctrl)
    ru = np.einsum("i,j,ijk->k", bern2(u), bv, du)
    rv = np.einsum("i,j,ijk->k", bu, bern2(v), dv)
    return r, ru, rv


def run(n_curve=1001, n_surf_side=32):
    ts = np.linspace(0.0, 1.0, n_curve)
    # --- curve: hyper-dual vs FD (h=1e-5 tangent, h=1e-4 second deriv)
    def curve_dual():
        out = []
        for t in ts:
            c = bezier_curve(HyperDual(float(t), 1.0, 1.0, 0.0))
            rp = np.array([c[k].d1 for k in range(3)])
            rpp = np.array([c[k].d12 for k in range(3)])
            out.append((rp, curvature(rp, rpp)))
        return out

    def curve_fd(h1=1e-5, h2=1e-4):
        out = []
        for t in ts:
            rp = (np.array(bezier_curve(t + h1))
                  - np.array(bezier_curve(t - h1))) / (2 * h1)
            rpp = (np.array(bezier_curve(t + h2))
                   - 2 * np.array(bezier_curve(t))
                   + np.array(bezier_curve(t - h2))) / h2 ** 2
            out.append((rp, curvature(rp, rpp)))
        return out

    exact = [bezier_curve_exact(float(t)) for t in ts]
    dual_res, fd_res = curve_dual(), curve_fd()
    curve = {
        "n_points": n_curve,
        "hyperdual_max_tangent_err": float(max(
            np.max(np.abs(d[0] - e[1])) for d, e in zip(dual_res, exact))),
        "hyperdual_max_curvature_err": float(max(
            abs(d[1] - curvature(e[1], e[2]))
            for d, e in zip(dual_res, exact))),
        "fd_max_tangent_err": float(max(
            np.max(np.abs(d[0] - e[1])) for d, e in zip(fd_res, exact))),
        "fd_max_curvature_err": float(max(
            abs(d[1] - curvature(e[1], e[2]))
            for d, e in zip(fd_res, exact))),
        "hyperdual_time_s_median": median_time(curve_dual, repeats=3),
        "fd_time_s_median": median_time(curve_fd, repeats=3),
        "arc_length_trapezoid_speed_dual": float(np.trapz(
            [np.linalg.norm(d[0]) for d in dual_res], ts)),
    }

    # --- surface: dual partials vs FD
    us = np.linspace(0.05, 0.95, n_surf_side)
    uvs = [(float(u), float(v)) for u in us for v in us]

    def surf_dual():
        out = []
        for u, v in uvs:
            cu = bezier_surface(Dual(u, 1.0), v)
            cv = bezier_surface(u, Dual(v, 1.0))
            ru = np.array([cu[k].der for k in range(3)])
            rv = np.array([cv[k].der for k in range(3)])
            n = np.cross(ru, rv)
            out.append((ru, rv, n / np.linalg.norm(n)))
        return out

    def surf_fd(h=1e-6):
        out = []
        for u, v in uvs:
            ru = (np.array(bezier_surface(u + h, v))
                  - np.array(bezier_surface(u - h, v))) / (2 * h)
            rv = (np.array(bezier_surface(u, v + h))
                  - np.array(bezier_surface(u, v - h))) / (2 * h)
            n = np.cross(ru, rv)
            out.append((ru, rv, n / np.linalg.norm(n)))
        return out

    sexact = [bezier_surface_exact(u, v) for u, v in uvs]
    sdual, sfd = surf_dual(), surf_fd()

    def surf_errs(res):
        perr = max(max(np.max(np.abs(r[0] - e[1])),
                       np.max(np.abs(r[1] - e[2])))
                   for r, e in zip(res, sexact))
        def ang(r, e):
            ne = np.cross(e[1], e[2]); ne = ne / np.linalg.norm(ne)
            return float(np.arctan2(np.linalg.norm(np.cross(r[2], ne)),
                                    r[2] @ ne))
        nerr = max(ang(r, e) for r, e in zip(res, sexact))
        return float(perr), nerr

    dp, dn = surf_errs(sdual)
    fp, fn = surf_errs(sfd)
    surface = {
        "n_points": len(uvs),
        "dual_max_partial_err": dp, "dual_max_normal_angle_err_rad": dn,
        "fd_max_partial_err": fp, "fd_max_normal_angle_err_rad": fn,
        "dual_time_s_median": median_time(surf_dual, repeats=3),
        "fd_time_s_median": median_time(surf_fd, repeats=3),
    }
    return {"curve": curve, "surface": surface}


def print_results(r):
    c, s = r["curve"], r["surface"]
    print(f"Demo 3: Bezier CAD, curve {c['n_points']} pts, "
          f"patch {s['n_points']} pts")
    print(f"  curve hyper-dual: tangent err {c['hyperdual_max_tangent_err']:.3e}, "
          f"curvature err {c['hyperdual_max_curvature_err']:.3e}, "
          f"{c['hyperdual_time_s_median']*1e3:.1f} ms")
    print(f"  curve FD        : tangent err {c['fd_max_tangent_err']:.3e}, "
          f"curvature err {c['fd_max_curvature_err']:.3e}, "
          f"{c['fd_time_s_median']*1e3:.1f} ms")
    print(f"  arc length (trapezoid on exact dual speed): "
          f"{c['arc_length_trapezoid_speed_dual']:.6f}")
    print(f"  patch dual: partial err {s['dual_max_partial_err']:.3e}, "
          f"normal angle err {s['dual_max_normal_angle_err_rad']:.3e} rad, "
          f"{s['dual_time_s_median']*1e3:.1f} ms")
    print(f"  patch FD  : partial err {s['fd_max_partial_err']:.3e}, "
          f"normal angle err {s['fd_max_normal_angle_err_rad']:.3e} rad, "
          f"{s['fd_time_s_median']*1e3:.1f} ms")


if __name__ == "__main__":
    print_results(run())
