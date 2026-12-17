"""Demo 2 -- Projectile with quadratic drag: sensitivity to drag c and angle.

v' = -g*j - c*|v|*v. No closed form with drag, so the reference is FD of the
same RK4 map over a step sweep (best FD should approach the dual value, then
degrade from cancellation). Sanity anchor: c=0 must reproduce the analytic
no-drag trajectory and its angle derivative.
"""
from __future__ import annotations

import math

from common import Dual, rk4, central_fd, median_time, dsin, dcos

G, V0, ANGLE, C, T, DT = 9.81, 30.0, math.radians(45), 0.01, 2.5, 1e-3


def simulate(c, angle):
    """State [x, y, vx, vy] at time T; c/angle float or Dual."""
    def f(t, s):
        x, y, vx, vy = s
        speed = (vx * vx + vy * vy) ** 0.5
        return [vx, vy, -c * speed * vx, -G - c * speed * vy]
    zero = Dual(0.0) if isinstance(c, Dual) or isinstance(angle, Dual) else 0.0
    y0 = [zero, zero, V0 * dcos(angle), V0 * dsin(angle)]
    y, _ = rk4(f, y0, 0.0, T, DT)
    return y


def run():
    out = {"demo": "2_projectile_drag", "c": C, "angle_deg": 45.0, "T": T, "dt": DT}
    base = simulate(C, ANGLE)
    out["state_T"] = base
    for name, val in [("c", C), ("angle_rad", ANGLE)]:
        def dual_run():
            c = Dual(C, 1.0 if name == "c" else 0.0)
            a = Dual(ANGLE, 1.0 if name == "angle_rad" else 0.0)
            return simulate(c, a)

        t_dual, yd = median_time(dual_run, reps=5)

        def float_map(p):  # y(T) as scalar output
            c, a = (p, ANGLE) if name == "c" else (C, p)
            return simulate(c, a)[1]

        sweep = {}
        for h in (1e-3, 1e-5, 1e-7, 1e-9):
            hh = h * max(1.0, abs(val)) if name == "angle_rad" else h
            sweep[f"h{hh:g}"] = central_fd(float_map, val, hh)
        t_fd, _ = median_time(lambda: central_fd(float_map, val, 1e-6), reps=5)
        out[name] = {
            "dy_dparam_dual": yd[1].der, "dx_dparam_dual": yd[0].der,
            "central_fd_dy_sweep": sweep,
            "fd_err_vs_dual": {k: abs(v - yd[1].der) for k, v in sweep.items()},
            "best_fd_err_vs_dual": min(abs(v - yd[1].der) for v in sweep.values()),
            "time_dual_s_median": t_dual, "time_central_fd_s_median": t_fd,
        }
        assert out[name]["best_fd_err_vs_dual"] < 1e-6, out[name]

    # No-drag analytic anchor: y(T)=V0 sin(a) T - g T^2/2, dy/da = V0 cos(a) T.
    yd = simulate(Dual(0.0), Dual(ANGLE, 1.0))
    out["nodrag_check"] = {
        "y_dual": yd[1].val, "y_analytic": V0 * math.sin(ANGLE) * T - G * T * T / 2,
        "dy_dangle_dual": yd[1].der,
        "dy_dangle_analytic": V0 * math.cos(ANGLE) * T,
    }
    out["nodrag_check"]["y_err"] = abs(yd[1].val - out["nodrag_check"]["y_analytic"])
    out["nodrag_check"]["dy_err"] = abs(
        yd[1].der - out["nodrag_check"]["dy_dangle_analytic"])
    assert out["nodrag_check"]["y_err"] < 1e-9
    assert out["nodrag_check"]["dy_err"] < 1e-8
    return out


if __name__ == "__main__":
    import json
    print(json.dumps(run(), indent=2))
