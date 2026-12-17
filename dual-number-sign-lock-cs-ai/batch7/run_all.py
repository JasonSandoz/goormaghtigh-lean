"""Run all 5 batch7 physics/ODE sensitivity demos; write results.json.

Usage: python3 run_all.py   (from this folder)
Honesty note: timings are median process-CPU times on a throttled, contended VM -- ratios and
errors are the point, not absolutes. Dual derivatives are exact for the RK4
discretisation; continuous-ODE accuracy is bounded by RK4 truncation and is
reported separately wherever an analytic/variational reference exists.
"""
from __future__ import annotations

import json
import os
import time

import demo1_oscillator
import demo2_projectile_drag
import demo3_lorenz_chaos
import demo4_sir_epidemic
import demo5_neural_ode_fit

DEMOS = [demo1_oscillator, demo2_projectile_drag, demo3_lorenz_chaos,
         demo4_sir_epidemic, demo5_neural_ode_fit]


def main():
    results = {}
    for mod in DEMOS:
        s = time.perf_counter()
        r = mod.run()
        results[r["demo"]] = r
        print(f"[{r['demo']}] ok in {time.perf_counter() - s:.2f}s")

    d1, d2, d3, d4, d5 = (results[k] for k in sorted(results))
    print("\n=== Headline numbers (see results.json for full data) ===")
    print(f"1 oscillator dx/dzeta dual={d1['zeta']['dx_dparam_dual']:.10f} "
          f"err_vs_analytic={d1['zeta']['dual_err_vs_analytic']:.2e} "
          f"dual/float cost={d1['zeta']['dual_over_float_cost']:.2f}x")
    print(f"2 projectile dy/dc dual={d2['c']['dy_dparam_dual']:.6f} "
          f"best FD err vs dual={d2['c']['best_fd_err_vs_dual']:.2e} "
          f"nodrag dy err={d2['nodrag_check']['dy_err']:.2e}")
    for T, h in d3["horizons"].items():
        print(f"3 Lorenz T={T}: |tangent|={h['tangent_norm_dual']:.4g} "
              f"growth/time={h['growth_rate_per_time']:.3f} "
              f"dual-vs-variational rel={h['dual_vs_variational_rel_err']:.2e} "
              f"FD rel errs={ {k: f'{v:.1e}' for k, v in h['fd_rel_err_vs_dual'].items()} }")
    print(f"4 SIR peak I={d4['beta']['peak_I']:.6f} at t={d4['beta']['peak_time']:.1f} "
          f"dpeak/dbeta dual={d4['beta']['dpeak_dparam_dual_at_argmax_step']:.6f} "
          f"FD={d4['beta']['dpeak_dparam_central_fd_h1e-6']:.6f} "
          f"dRinf/dbeta dual={d4['beta']['dR_dparam_dual']:.6f} "
          f"analytic={d4['beta']['dR_dparam_analytic']:.6f}")
    for label in ("noiseless", "noise_sigma_1e-3"):
        for mode in ("dual", "central_fd"):
            r = d5[label][mode]
            print(f"5 pendulum fit {label}/{mode}: g={r['g_fit']:.8f} "
                  f"err={r['g_err']:.2e} iters={r['iterations']} "
                  f"mse={r['final_mse']:.2e} time={r['time_fit_s_median']*1e3:.1f}ms")
    jc = d5["jacobian_cost"]
    print(f"5 Jacobian cost: dual={jc['dual_one_unroll_s']*1e3:.2f}ms "
          f"centralFD={jc['central_fd_two_unrolls_s']*1e3:.2f}ms "
          f"float={jc['float_one_unroll_s']*1e3:.2f}ms "
          f"dual/float={jc['dual_over_float']:.2f}x")

    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "results.json")
    with open(path, "w") as fh:
        json.dump(results, fh, indent=2)
    print(f"\nwrote {path}")
    return results


if __name__ == "__main__":
    main()
