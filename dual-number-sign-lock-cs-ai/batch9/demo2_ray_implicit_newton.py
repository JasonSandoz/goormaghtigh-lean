"""Demo 2 -- Ray vs implicit surface: Newton with a dual-seeded ray.

Seed the ray parameter t as a dual number: one evaluation of f(o + t d)
returns both f and df/dt exactly, so each Newton step costs 1 dual eval.
Baselines: Newton with central-difference df/dt (3 float evals/step) and
sphere tracing on the exact torus SDF (1 float eval/step, many steps,
but globally safe -- Newton is only locally convergent, stated plainly).
Truth: closed-form first intersection of an x-ray with the torus.
"""
from __future__ import annotations

import numpy as np

from dual_geom import Dual, dsqrt, median_time

R_TORUS, r_TORUS = 1.2, 0.45
TOL, MAX_ITER = 1e-13, 50


def torus_f(p):
    x, y, z = p
    q = dsqrt(x * x + y * y) - R_TORUS
    return q * q + z * z - r_TORUS ** 2


def torus_sdf(p):
    x, y, z = p
    q = np.sqrt(x * x + y * y) - R_TORUS
    return np.sqrt(q * q + z * z) - r_TORUS


def exact_t(y0, z0):
    """First hit of ray (-3,y0,z0)+t(1,0,0) on the torus (outer sheet)."""
    return 3.0 - np.sqrt((R_TORUS + np.sqrt(r_TORUS ** 2 - z0 ** 2)) ** 2
                         - y0 ** 2)


def newton_dual(y0, z0, t0=1.0):
    t, evals = t0, 0
    for it in range(1, MAX_ITER + 1):
        y = torus_f([Dual(-3.0, 0.0) + Dual(t, 1.0), y0, z0])
        evals += 1
        step = y.val / y.der
        t -= step
        if abs(step) < TOL:
            return t, it, evals, True
    return t, MAX_ITER, evals, False


def newton_fd(y0, z0, t0=1.0, h=1e-6):
    def f(t):
        return torus_f([t - 3.0, y0, z0])
    t, evals = t0, 0
    for it in range(1, MAX_ITER + 1):
        fv, fp, fm = f(t), f(t + h), f(t - h)
        evals += 3
        step = fv / ((fp - fm) / (2 * h))
        t -= step
        if abs(step) < TOL:
            return t, it, evals, True
    return t, MAX_ITER, evals, False


def sphere_trace(y0, z0, t0=0.0):
    t, evals = t0, 0
    for it in range(1, 10000):
        d = torus_sdf([t - 3.0, y0, z0])
        evals += 1
        if d < 1e-10:
            return t, it, evals, True
        t += max(d, 1e-12)
        if t > 6.0:
            break
    return t, evals, evals, False


def run(n_side=32):
    ys = np.linspace(-0.2, 0.2, n_side)
    zs = np.linspace(-0.2, 0.2, n_side)
    rays = [(float(y), float(z)) for y in ys for z in zs]
    methods = {"newton_dual": newton_dual, "newton_fd": newton_fd,
               "sphere_tracing": sphere_trace}
    out = {"n_rays": len(rays), "tolerance_step": TOL}
    for name, fn in methods.items():
        results = [fn(y, z) for y, z in rays]
        errs = [abs(t - exact_t(y, z))
                for (t, *_), (y, z) in zip(results, rays)]
        out[name] = {
            "success_rate": float(np.mean([r[3] for r in results])),
            "mean_iterations": float(np.mean([r[1] for r in results])),
            "mean_evaluations": float(np.mean([r[2] for r in results])),
            "max_abs_t_err_vs_exact": float(np.max(errs)),
            "batch_time_s_median": median_time(
                lambda fn=fn: [fn(y, z) for y, z in rays], repeats=3),
        }
    return out


def print_results(r):
    print(f"Demo 2: ray-torus intersection, {r['n_rays']} rays, "
          f"Newton step tol {r['tolerance_step']:g}")
    for name in ("newton_dual", "newton_fd", "sphere_tracing"):
        e = r[name]
        print(f"  {name:15s} success={e['success_rate']:.3f} "
              f"mean iters={e['mean_iterations']:.2f} "
              f"mean evals={e['mean_evaluations']:.2f} "
              f"max|t err|={e['max_abs_t_err_vs_exact']:.3e} "
              f"batch={e['batch_time_s_median']*1e3:.1f} ms")
    print("  note: Newton needs a decent t0 (here 1.0, before the surface); "
          "sphere tracing cannot overshoot. Dual Newton wins eval count "
          "and precision; scalar-Python wall-time ordering varied between "
          "runs on this throttled VM (float evals are cheap, Dual objects "
          "are not).")


if __name__ == "__main__":
    print_results(run())
