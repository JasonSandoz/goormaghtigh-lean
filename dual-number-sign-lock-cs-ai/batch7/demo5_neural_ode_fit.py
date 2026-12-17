"""Demo 5 -- Differentiable physics / neural-ODE-style parameter identification.

Pendulum theta'' = -(g/L) sin(theta) - c*theta'. Synthetic observations of
theta(t_i) are generated at true g=9.81 (noiseless, plus a seeded-noise
variant). Fit g from g0=7.0 by Gauss-Newton, where the Jacobian d theta(t_i)/dg
comes from ONE dual-seeded RK4 unroll (the same mechanism as backprop through
a neural ODE, forward-mode). Baseline: identical Gauss-Newton with central-FD
Jacobian (2 extra unrolls per iteration, step-size to tune).
"""
from __future__ import annotations

import math
import random

from common import Dual, rk4, median_time, dsin

L, C_DAMP, G_TRUE, THETA0, T, DT = 1.0, 0.10, 9.81, 1.0, 4.0, 0.01
OBS_EVERY = 20            # observe every 20 steps -> 21 points incl. t=0
G0 = 7.0


def simulate(g):
    """theta at observation times; g float or Dual (der = d theta/dg)."""
    def f(t, s):
        th, om = s
        return [om, -(g / L) * dsin(th) - C_DAMP * om]
    zero = Dual(0.0) if isinstance(g, Dual) else 0.0
    _, traj = rk4(f, [THETA0 + zero, zero], 0.0, T, DT)
    return [traj[i][1][0] for i in range(0, len(traj), OBS_EVERY)]  # theta component


def fit(obs, jac_mode, iters=12):
    g, hist = G0, []
    for it in range(iters):
        if jac_mode == "dual":
            th = simulate(Dual(g, 1.0))
            pred = [x.val for x in th]
            jac = [x.der for x in th]
        else:  # central FD, h=1e-6
            h = 1e-6
            pred = simulate(g)
            plus, minus = simulate(g + h), simulate(g - h)
            jac = [(a - b) / (2 * h) for a, b in zip(plus, minus)]
        resid = [p - o for p, o in zip(pred, obs)]
        loss = sum(r * r for r in resid) / len(resid)
        hist.append({"iter": it, "g": g, "mse": loss})
        if loss < 1e-24:
            break
        # Gauss-Newton step: dg = -(J^T r)/(J^T J)
        dg = -sum(j * r for j, r in zip(jac, resid)) / sum(j * j for j in jac)
        g += dg
        if abs(dg) < 1e-13:
            hist.append({"iter": it + 1, "g": g,
                         "mse": sum((p - o) ** 2 for p, o in
                                    zip(simulate(g), obs)) / len(obs)})
            break
    return g, hist


def run():
    out = {"demo": "5_neural_ode_fit", "g_true": G_TRUE, "g0": G0,
           "n_obs": len(simulate(G_TRUE)), "dt": DT}
    clean = simulate(G_TRUE)
    rng = random.Random(20261217)
    noisy = [x + rng.gauss(0, 1e-3) for x in clean]
    for label, obs in [("noiseless", clean), ("noise_sigma_1e-3", noisy)]:
        out[label] = {}
        for mode in ("dual", "central_fd"):
            t, (g_fit, hist) = median_time(lambda: fit(obs, mode), reps=3)
            out[label][mode] = {
                "g_fit": g_fit, "g_err": abs(g_fit - G_TRUE),
                "iterations": len(hist) - 1, "final_mse": hist[-1]["mse"],
                "history": hist, "time_fit_s_median": t,
            }
    # Per-Jacobian cost at g=9: 1 dual unroll vs 2 float unrolls (central FD).
    t_dual, _ = median_time(lambda: simulate(Dual(9.0, 1.0)), reps=5)
    t_fd, _ = median_time(lambda: (simulate(9.0 + 1e-6), simulate(9.0 - 1e-6)), reps=5)
    t_float, _ = median_time(lambda: simulate(9.0), reps=5)
    out["jacobian_cost"] = {"dual_one_unroll_s": t_dual,
                            "central_fd_two_unrolls_s": t_fd,
                            "float_one_unroll_s": t_float,
                            "dual_over_float": t_dual / t_float}
    assert out["noiseless"]["dual"]["g_err"] < 1e-8, out["noiseless"]["dual"]
    return out


if __name__ == "__main__":
    import json
    print(json.dumps(run(), indent=2))
