"""Demo 4 -- CSG smooth-min SDF: dual gradient + CAD design sensitivity.

Two spheres blended with the polynomial smooth-min (Quilez).  Dual numbers
give (a) the exact gradient of the blended field away from clamp kinks,
and (b) by seeding a *design parameter* (sphere-1 radius r1) instead of a
coordinate, df/dr1 -- which via the implicit function theorem predicts how
the surface moves when the CAD parameter changes:
    normal velocity  v_n = -(df/dr1) / |grad f|.
Baselines: central FD in space and in r1.  Honest caveats measured below:
polynomial smooth-min is C1 (the clamp kink is only in second derivatives),
so dual-vs-FD gradient discrepancy stays tiny even near the kink -- FD is
fine here, and the dual win is the design-parameter seeding, not kink
handling.  First-order surface tracking degrades as delta_r grows.
"""
from __future__ import annotations

import numpy as np

from dual_geom import VD, dsqrt, median_time, vd_gradient

C1 = np.array([-0.55, 0.0, 0.0])
C2 = np.array([0.55, 0.0, 0.0])
R1, R2, K_BLEND = 0.75, 0.65, 0.35


def _sphere(p, c, r):
    d = [p[i] - c[i] for i in range(3)]
    return dsqrt(d[0] * d[0] + d[1] * d[1] + d[2] * d[2]) - r


def _clamp01(h):
    if isinstance(h, VD):
        inside = (h.val > 0.0) & (h.val < 1.0)
        return VD(np.clip(h.val, 0.0, 1.0), np.where(inside, h.der, 0.0))
    return np.clip(h, 0.0, 1.0)


def smin_field(p, r1=R1):
    a = _sphere(p, C1, r1)
    b = _sphere(p, C2, R2)
    h = _clamp01(0.5 + 0.5 * (b - a) / K_BLEND)
    return b * (1 - h) + a * h - K_BLEND * h * (1 - h)


def fd_gradient(pts, h=1e-6):
    grad = np.empty_like(pts)
    for i in range(3):
        step = np.zeros(3)
        step[i] = h
        grad[:, i] = (smin_field([pts[:, j] + step[j] for j in range(3)])
                      - smin_field([pts[:, j] - step[j] for j in range(3)])) / (2 * h)
    return grad


def _surface_point(direction):
    """Bisection root of f(s*direction)=0, s in [0, 3] (float field)."""
    lo, hi = 0.0, 3.0
    for _ in range(80):
        mid = 0.5 * (lo + hi)
        if smin_field([mid * direction[j] for j in range(3)]) < 0:
            lo = mid
        else:
            hi = mid
    return 0.5 * (lo + hi) * direction


def run(n=20000, seed=9):
    rng = np.random.default_rng(seed)
    pts = rng.uniform(-1.4, 1.4, (n, 3))
    # Keep points away from sphere centres (SDF gradient undefined there).
    pts = pts[np.linalg.norm(pts - C1, axis=1) > 0.2]
    pts = pts[np.linalg.norm(pts - C2, axis=1) > 0.2]

    vals, g_dual = vd_gradient(lambda p: smin_field(p), pts)
    g_fd = fd_gradient(pts)
    a = np.linalg.norm(pts - C1, axis=1) - R1
    b = np.linalg.norm(pts - C2, axis=1) - R2
    h_raw = 0.5 + 0.5 * (b - a) / K_BLEND
    # "Smooth region": clamp inactive-or-interior and not near a kink.
    smooth = (np.abs(h_raw) > 0.02) & (np.abs(h_raw - 1) > 0.02)
    disc = np.linalg.norm(g_dual - g_fd, axis=1)

    # --- design sensitivity df/dr1: seed r1 as a vectorised dual
    def df_dr1(points):
        r1 = VD(np.full(len(points), R1), np.ones(len(points)))
        return smin_field([VD(points[:, j]) for j in range(3)], r1=r1).der

    sens_dual = df_dr1(pts)
    hr = 1e-6
    sens_fd = (smin_field([pts[:, j] for j in range(3)], r1=R1 + hr)
               - smin_field([pts[:, j] for j in range(3)], r1=R1 - hr)) / (2 * hr)

    # --- first-order surface tracking under r1 -> r1 + delta
    dirs = []
    for theta in np.linspace(0, 2 * np.pi, 24, endpoint=False):
        for zc in (-0.5, 0.0, 0.5):
            d = np.array([np.cos(theta) * np.sqrt(1 - zc ** 2),
                          np.sin(theta) * np.sqrt(1 - zc ** 2), zc])
            dirs.append(d)
    surf = np.array([_surface_point(d) for d in dirs])
    _, g_surf = vd_gradient(lambda p: smin_field(p), surf)
    n_surf = g_surf / np.linalg.norm(g_surf, axis=1, keepdims=True)
    v_n = -df_dr1(surf) / np.linalg.norm(g_surf, axis=1)
    tracking = {}
    for delta in (0.01, 0.05, 0.15):
        pred = surf + (delta * v_n)[:, None] * n_surf
        resid_pred = np.abs(smin_field([pred[:, j] for j in range(3)],
                                       r1=R1 + delta))
        resid_stay = np.abs(smin_field([surf[:, j] for j in range(3)],
                                       r1=R1 + delta))
        tracking[f"delta_r={delta:g}"] = {
            "mean_abs_f_at_predicted_point": float(np.mean(resid_pred)),
            "mean_abs_f_at_unmoved_point": float(np.mean(resid_stay)),
            "max_abs_f_at_predicted_point": float(np.max(resid_pred)),
        }

    return {
        "n_points": int(len(pts)),
        "smooth_region_fraction": float(np.mean(smooth)),
        "gradient_dual_vs_fd_max_discrepancy_smooth": float(np.max(disc[smooth])),
        "gradient_dual_vs_fd_max_discrepancy_near_kink": float(
            np.max(disc[~smooth])) if np.any(~smooth) else 0.0,
        "gradient_dual_time_s_median": median_time(
            lambda: vd_gradient(lambda p: smin_field(p), pts)),
        "gradient_fd_time_s_median": median_time(lambda: fd_gradient(pts)),
        "sensitivity_df_dr1_dual_vs_fd_max_abs_diff_smooth": float(
            np.max(np.abs(sens_dual[smooth] - sens_fd[smooth]))),
        "sensitivity_range": [float(np.min(sens_dual)),
                              float(np.max(sens_dual))],
        "surface_tracking": tracking,
        "n_surface_points": int(len(surf)),
    }


def print_results(r):
    print(f"Demo 4: CSG smooth-min, N={r['n_points']} points, "
          f"smooth region {r['smooth_region_fraction']:.3f}")
    print(f"  grad dual-vs-FD max discrepancy: smooth "
          f"{r['gradient_dual_vs_fd_max_discrepancy_smooth']:.3e}, "
          f"near kink {r['gradient_dual_vs_fd_max_discrepancy_near_kink']:.3e} "
          f"(smin is C1, so FD is fine here)")
    print(f"  grad time: dual {r['gradient_dual_time_s_median']*1e3:.2f} ms vs "
          f"FD {r['gradient_fd_time_s_median']*1e3:.2f} ms")
    print(f"  df/dr1 dual-vs-FD max diff (smooth): "
          f"{r['sensitivity_df_dr1_dual_vs_fd_max_abs_diff_smooth']:.3e}; "
          f"df/dr1 range [{r['sensitivity_range'][0]:.3f}, "
          f"{r['sensitivity_range'][1]:.3f}]")
    for k, v in r["surface_tracking"].items():
        print(f"  tracking {k}: mean|f| predicted "
              f"{v['mean_abs_f_at_predicted_point']:.3e} vs unmoved "
              f"{v['mean_abs_f_at_unmoved_point']:.3e} "
              f"(max predicted {v['max_abs_f_at_predicted_point']:.3e})")


if __name__ == "__main__":
    print_results(run())
