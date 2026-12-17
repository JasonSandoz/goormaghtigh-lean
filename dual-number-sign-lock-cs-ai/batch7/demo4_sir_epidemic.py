"""Demo 4 -- SIR epidemic ODE: sensitivity of peak prevalence and final size.

S'=-beta*S*I, I'=beta*S*I-gamma*I, R'=gamma*I (fractions, S+I+R=1).
Outputs: peak I (discrete max over RK4 steps; dual derivative is taken at the
argmax step -- an approximation to d(peak)/d(beta), labelled as such) and
final size R(T). Reference for final size: implicit differentiation of the
final-size relation S_inf = S0*exp(-(beta/gamma)*R_inf), R_inf = 1 - S_inf.
"""
from __future__ import annotations

import math

from common import Dual, rk4, central_fd, median_time

BETA, GAMMA, I0, T, DT = 0.30, 0.10, 0.01, 200.0, 0.05


def simulate(beta, gamma):
    def f(t, s):
        S, I, R = s
        inf = beta * S * I
        return [-inf, inf - gamma * I, gamma * I]
    zero = Dual(0.0) if isinstance(beta, Dual) else 0.0
    y, traj = rk4(f, [1 - I0 + zero, I0 + zero, zero], 0.0, T, DT)
    peak_t, peak = max(((t, s[1]) for t, s in traj),
                       key=lambda p: p[1].val if isinstance(p[1], Dual) else p[1])
    return y, peak_t, peak


def final_size_analytic(beta=BETA, gamma=GAMMA):
    """Solve R = 1 - S0*exp(-(beta/gamma)*R) by fixed-point/Newton; dR/dbeta
    by implicit differentiation."""
    S0, r = 1 - I0, beta / gamma
    R = 0.9
    for _ in range(100):
        e = S0 * math.exp(-r * R)
        F = R - 1 + e
        dF = 1 - r * e
        R -= F / dF
    e = S0 * math.exp(-r * R)          # = S_inf
    # dR/dbeta: R = 1 - S0 exp(-(beta/gamma) R)
    #  => R' = (S_inf/gamma)*(R + beta R')  => R' = S_inf*R/(gamma - beta*S_inf)
    dR_dbeta = e * R / (gamma - beta * e)
    # exponent a=(beta/gamma)R; da/dgamma = -beta R/gamma^2 + (beta/gamma)R'
    # R' = S_inf * da/dgamma  => R'(1 - S_inf beta/gamma) = -S_inf beta R/gamma^2
    dR_dgamma = (-e * beta * R / gamma ** 2) / (1 - e * beta / gamma)
    return R, dR_dbeta, dR_dgamma


def run():
    out = {"demo": "4_sir_epidemic", "beta": BETA, "gamma": GAMMA,
           "R0": BETA / GAMMA, "T": T, "dt": DT}
    R_inf, dR_dbeta_true, dR_dgamma_true = final_size_analytic()
    out["final_size_analytic"] = {"R_inf": R_inf, "dR_dbeta": dR_dbeta_true,
                                  "dR_dgamma": dR_dgamma_true}
    for name, val, truth in [("beta", BETA, dR_dbeta_true),
                             ("gamma", GAMMA, dR_dgamma_true)]:
        def dual_run():
            b = Dual(BETA, 1.0 if name == "beta" else 0.0)
            g = Dual(GAMMA, 1.0 if name == "gamma" else 0.0)
            return simulate(b, g)

        t_dual, (y, peak_t, peak) = median_time(dual_run, reps=5)

        def float_peak(p):
            b, g = (p, GAMMA) if name == "beta" else (BETA, p)
            return simulate(b, g)[2]

        def float_final(p):
            b, g = (p, GAMMA) if name == "beta" else (BETA, p)
            return simulate(b, g)[0][2]

        out[name] = {
            "peak_I": peak.val, "peak_time": peak_t,
            "dpeak_dparam_dual_at_argmax_step": peak.der,
            "dpeak_dparam_central_fd_h1e-6": central_fd(float_peak, val, 1e-6),
            "R_T_dual": y[2].val, "dR_dparam_dual": y[2].der,
            "dR_dparam_analytic": truth,
            "dR_err_vs_analytic": abs(y[2].der - truth),
            "dR_central_fd_h1e-6": central_fd(float_final, val, 1e-6),
            "time_dual_s_median": t_dual,
        }
        assert out[name]["dR_err_vs_analytic"] < 5e-5  # RK4 dt=0.05 truncation, not AD error, out[name]
    y, _, _ = simulate(BETA, GAMMA)
    out["conservation_err_SIR_minus_1"] = abs(sum(y) - 1.0)
    assert out["conservation_err_SIR_minus_1"] < 1e-12
    return out


if __name__ == "__main__":
    import json
    print(json.dumps(run(), indent=2))
