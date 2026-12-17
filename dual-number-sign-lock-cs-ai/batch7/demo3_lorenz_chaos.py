"""Demo 3 -- Lorenz chaos: tangent (sensitivity) growth, dual vs FD vs variational.

Seeding x(0) with eps and pushing Duals through RK4 propagates the exact
tangent of the discretised flow. The seed point is on the attractor (20 time units of float spin-up from
(1,1,1)); seeding the transient instead would show almost no growth.
References: (a) the variational equation s' = J(x(t)) s integrated alongside
in float -- for RK4 this is algebraically the same discretisation as the dual
tangent, so agreement to roundoff is expected and is NOT independent
validation; (b) central FD of the RK4 map at several h -- FD must break down
at long horizon because a finite perturbation leaves the linear regime /
saturates on the attractor, while the dual tangent keeps growing ~e^{lambda t}.
"""
from __future__ import annotations

import math

from common import Dual, rk4, central_fd, median_time

SIGMA, RHO, BETA, DT = 10.0, 28.0, 8.0 / 3.0, 2e-3
_spin, _ = rk4(lambda t, s: [SIGMA * (s[1] - s[0]),
                             s[0] * (RHO - s[2]) - s[1],
                             s[0] * s[1] - BETA * s[2]],
               [1.0, 1.0, 1.0], 0.0, 20.0, 5e-3)
Y0 = _spin  # on-attractor seed point
HORIZONS = [1.0, 2.0, 5.0, 10.0]


def rhs(t, s):
    x, y, z = s
    return [SIGMA * (y - x), x * (RHO - z) - y, x * y - BETA * z]


def dual_tangent(T):
    y, _ = rk4(rhs, [Dual(Y0[0], 1.0), Dual(Y0[1]), Dual(Y0[2])], 0.0, T, DT)
    return [yi.val for yi in y], [yi.der for yi in y]


def variational_tangent(T):
    """Float integration of state + variational equation s'=J(x)s, s(0)=e_x."""
    def f(t, s):
        x, y, z, sx, sy, sz = s
        return [SIGMA * (y - x), x * (RHO - z) - y, x * y - BETA * z,
                SIGMA * (sy - sx),
                (RHO - z) * sx - sy - x * sz,
                y * sx + x * sy - BETA * sz]
    y, _ = rk4(f, Y0 + [1.0, 0.0, 0.0], 0.0, T, DT)
    return y[:3], y[3:]


def norm(v):
    return math.sqrt(sum(a * a for a in v))


def run():
    out = {"demo": "3_lorenz_chaos", "dt": DT, "seed_point_on_attractor": Y0, "horizons": {}}
    for T in HORIZONS:
        _, tang = dual_tangent(T)
        _, var = variational_tangent(T)

        def float_map(x0):  # x(T) as function of x(0)
            y, _ = rk4(rhs, [x0, Y0[1], Y0[2]], 0.0, T, DT)
            return y[0]

        fd = {f"h{h:g}": central_fd(float_map, Y0[0], h)
              for h in (1e-4, 1e-6, 1e-8)}
        out["horizons"][str(T)] = {
            "tangent_dual": tang, "tangent_norm_dual": norm(tang),
            "growth_rate_per_time": math.log(norm(tang)) / T,
            "tangent_variational": var,
            "dual_vs_variational_rel_err":
                norm([a - b for a, b in zip(tang, var)]) / norm(var),
            "fd_dxdx0": fd,
            "fd_rel_err_vs_dual": {k: abs(v - tang[0]) / max(1.0, abs(tang[0]))
                                   for k, v in fd.items()},
        }
    # Short horizon: dual and variational must agree closely.
    assert out["horizons"]["1.0"]["dual_vs_variational_rel_err"] < 1e-6
    assert out["horizons"]["2.0"]["dual_vs_variational_rel_err"] < 1e-5
    # Timing at T=5: one dual pass (full tangent vector) vs FD for one component.
    t_dual, _ = median_time(lambda: dual_tangent(5.0), reps=5)
    def fd_one():
        y, _ = rk4(rhs, [Y0[0] + 1e-6, Y0[1], Y0[2]], 0.0, 5.0, DT)
        y2, _ = rk4(rhs, [Y0[0] - 1e-6, Y0[1], Y0[2]], 0.0, 5.0, DT)
        return (y[0] - y2[0]) / 2e-6
    t_fd, _ = median_time(fd_one, reps=5)
    t_float, _ = median_time(lambda: rk4(rhs, list(Y0), 0.0, 5.0, DT), reps=5)
    out["timing_T5"] = {"dual_full_tangent_s": t_dual, "central_fd_one_component_s": t_fd,
                        "float_eval_s": t_float, "dual_over_float": t_dual / t_float}
    return out


if __name__ == "__main__":
    import json
    print(json.dumps(run(), indent=2))
