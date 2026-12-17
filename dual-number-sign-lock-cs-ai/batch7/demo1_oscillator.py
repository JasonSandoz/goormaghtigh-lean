"""Demo 1 -- Damped oscillator: sensitivity to damping ratio zeta and omega.

x'' + 2*zeta*omega*x' + omega^2*x = 0, x(0)=1, x'(0)=0 (underdamped).
Reference: closed-form solution, differentiated by complex-step (independent
of the dual/RK4 code path). Also FD of the *same* RK4 map, to separate
AD exactness (dual vs FD on one discretisation) from RK4 truncation
(dual-RK4 vs analytic).
"""
from __future__ import annotations

import cmath
import math

from common import Dual, rk4, central_fd, forward_fd, median_time

OMEGA, ZETA, T, DT = 2 * math.pi, 0.10, 2.0, 1e-3


def rhs(zeta, omega):
    def f(t, y):
        x, v = y
        return [v, -2 * zeta * omega * v - omega * omega * x]
    return f


def analytic_x(zeta, omega, t=T):
    """Closed form; accepts complex zeta/omega for complex-step reference."""
    wd = omega * cmath.sqrt(1 - zeta * zeta)
    return (cmath.exp(-zeta * omega * t)
            * (cmath.cos(wd * t)
               + zeta / cmath.sqrt(1 - zeta * zeta) * cmath.sin(wd * t))).real \
        if not isinstance(zeta, complex) and not isinstance(omega, complex) \
        else (cmath.exp(-zeta * omega * t)
              * (cmath.cos(wd * t)
                 + zeta / cmath.sqrt(1 - zeta * zeta) * cmath.sin(wd * t)))


def run():
    out = {"demo": "1_oscillator", "omega": OMEGA, "zeta": ZETA, "T": T, "dt": DT}
    for name, val in [("zeta", ZETA), ("omega", OMEGA)]:
        # Dual through RK4, seeding the chosen parameter.
        def dual_run():
            z = Dual(ZETA, 1.0 if name == "zeta" else 0.0)
            w = Dual(OMEGA, 1.0 if name == "omega" else 0.0)
            y, _ = rk4(rhs(z, w), [Dual(1.0), Dual(0.0)], 0.0, T, DT)
            return y[0]

        t_dual, xd = median_time(dual_run, reps=5)

        # Float RK4 map of the same parameter, for FD.
        def float_map(p):
            z, w = (p, OMEGA) if name == "zeta" else (ZETA, p)
            y, _ = rk4(rhs(z, w), [1.0, 0.0], 0.0, T, DT)
            return y[0]

        # Analytic truth via complex-step on the closed form (h=1e-20).
        h_cs = 1e-20
        if name == "zeta":
            truth = analytic_x(ZETA + 1j * h_cs, OMEGA).imag / h_cs
        else:
            truth = analytic_x(ZETA, OMEGA + 1j * h_cs).imag / h_cs

        fd = {}
        for h in (1e-4, 1e-6, 1e-8):
            fd[f"central_h{h:g}"] = central_fd(float_map, val, h)
        fd["forward_h1e-6"] = forward_fd(float_map, val, 1e-6)
        t_fd, _ = median_time(lambda: central_fd(float_map, val, 1e-6), reps=5)
        t_float, _ = median_time(lambda: float_map(val), reps=5)

        out[name] = {
            "x_T_dual": xd.val, "dx_dparam_dual": xd.der,
            "dx_dparam_analytic_complex_step": truth,
            "dual_err_vs_analytic": abs(xd.der - truth),
            "fd_of_rk4_map": fd,
            "fd_err_vs_dual": {k: abs(v - xd.der) for k, v in fd.items()},
            "time_dual_s_median": t_dual,
            "time_central_fd_s_median": t_fd,
            "time_float_eval_s_median": t_float,
            "dual_over_float_cost": t_dual / t_float,
        }
    # Sanity: state itself vs analytic.
    out["x_T_analytic"] = analytic_x(ZETA, OMEGA)
    out["x_T_err_rk4"] = abs(out["zeta"]["x_T_dual"] - out["x_T_analytic"])
    assert out["x_T_err_rk4"] < 1e-8, out["x_T_err_rk4"]
    assert out["zeta"]["dual_err_vs_analytic"] < 1e-7
    assert out["omega"]["dual_err_vs_analytic"] < 1e-7
    return out


if __name__ == "__main__":
    import json
    print(json.dumps(run(), indent=2))
