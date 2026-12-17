"""Demo 4 -- Monte Carlo Greeks: pathwise (dual through the payoff)
vs bump-and-revalue vs likelihood-ratio.

Seeding S0 as a dual and pushing it through S_T = S0*exp(...) gives
dS_T/dS0 = S_T/S0 per path; times the payoff derivative = pathwise
delta estimator. For a vanilla call it is exact-per-path and low
variance. For a DIGITAL call the payoff derivative is 0 a.e., so
pathwise/dual returns exactly 0 -- confidently wrong. Bump with
common random numbers (CRN) and likelihood-ratio still work.
That failure mode is the point of including the digital.
"""
import numpy as np

from finance import (bs_greeks_analytic, digital_call_delta,
                     digital_call_price, median_time)

S0, K, T, R, SIG = 100.0, 100.0, 1.0, 0.05, 0.20
N = 200_000


def est(x):
    return dict(mean=float(x.mean()),
                se=float(x.std(ddof=1) / np.sqrt(len(x))))


def run():
    rng = np.random.default_rng(7)
    z = rng.standard_normal(N)
    drift = (R - 0.5 * SIG ** 2) * T
    vol_sqrtT = SIG * np.sqrt(T)
    disc = np.exp(-R * T)
    # Dual pair for S_T: value and dS_T/dS0 (seed S0 with der=1).
    ST_val = S0 * np.exp(drift + vol_sqrtT * z)
    ST_der = ST_val / S0
    truth = bs_greeks_analytic(S0, K, T, R, SIG)

    # --- vanilla call: pathwise delta & vega
    itm = ST_val > K
    pw_delta = disc * itm * ST_der
    # dS_T/dsigma = S_T * (-sigma*T + sqrt(T) z)
    pw_vega = disc * itm * ST_val * (-SIG * T + np.sqrt(T) * z)

    def payoff(S_start, zz):
        ST = S_start * np.exp(drift + vol_sqrtT * zz)
        return disc * np.maximum(ST - K, 0.0)

    base = payoff(S0, z)
    vanilla = dict(price_mc=est(base), price_true=truth["price"],
                   pathwise_delta=est(pw_delta), delta_true=truth["delta"],
                   pathwise_vega=est(pw_vega), vega_true=truth["vega"],
                   bump_crn={}, bump_indep={})
    for h in [1.0, 0.1, 0.01]:
        vanilla["bump_crn"][str(h)] = est(
            (payoff(S0 + h, z) - payoff(S0 - h, z)) / (2 * h))
        z2 = rng.standard_normal(N)
        vanilla["bump_indep"][str(h)] = est(
            (payoff(S0 + h, z2) - payoff(S0 - h, z)) / (2 * h))

    # --- digital call: pathwise fails, bump-CRN and LR work
    dig_pw = disc * np.zeros(N)  # d/dS0 1{S_T>K} = 0 a.e. -> dual says 0
    dig_true = digital_call_delta(S0, K, T, R, SIG)
    def dig_payoff(S_start, zz):
        ST = S_start * np.exp(drift + vol_sqrtT * zz)
        return disc * (ST > K).astype(float)
    digital = dict(price_true=digital_call_price(S0, K, T, R, SIG),
                   delta_true=dig_true,
                   pathwise_delta=est(dig_pw), bump_crn={})
    for h in [1.0, 0.1, 0.01]:
        digital["bump_crn"][str(h)] = est(
            (dig_payoff(S0 + h, z) - dig_payoff(S0 - h, z)) / (2 * h))
    # Likelihood-ratio (score) delta: payoff * z / (S0 sigma sqrt(T))
    lr = dig_payoff(S0, z) * z / (S0 * vol_sqrtT)
    digital["likelihood_ratio_delta"] = est(lr)

    # Timing: pathwise (one pass, price+delta) vs bump-CRN (2 pricings)
    t_pw, _ = median_time(lambda: est(disc * (ST_val > K) * (ST_val / S0)))
    t_bump, _ = median_time(
        lambda: est((payoff(S0 + 0.1, z) - payoff(S0 - 0.1, z)) / 0.2))

    print(f"== Demo 4: MC Greeks (N={N} paths) ==")
    v = vanilla
    print(f"vanilla call price MC {v['price_mc']['mean']:.4f}"
          f" +- {v['price_mc']['se']:.4f} (true {v['price_true']:.4f})")
    print(f"  delta true {v['delta_true']:.6f}")
    print(f"  pathwise(dual) {v['pathwise_delta']['mean']:.6f}"
          f" +- {v['pathwise_delta']['se']:.6f}")
    for h in ["1.0", "0.1", "0.01"]:
        b, bi = v["bump_crn"][h], v["bump_indep"][h]
        print(f"  bump CRN h={h}: {b['mean']:.6f} +- {b['se']:.6f}"
              f" | bump indep: {bi['mean']:.4f} +- {bi['se']:.4f}")
    print(f"  vega true {v['vega_true']:.4f}; pathwise"
          f" {v['pathwise_vega']['mean']:.4f} +- {v['pathwise_vega']['se']:.4f}")
    d = digital
    print(f"digital call price true {d['price_true']:.4f},"
          f" delta true {d['delta_true']:.6f}")
    print(f"  pathwise(dual) {d['pathwise_delta']['mean']:.6f}"
          f" +- {d['pathwise_delta']['se']:.6f}   <-- WRONG: payoff"
          f" derivative is 0 a.e.; dual cannot see the jump")
    for h in ["1.0", "0.1", "0.01"]:
        b = d["bump_crn"][h]
        print(f"  bump CRN h={h}: {b['mean']:.6f} +- {b['se']:.6f}")
    print(f"  likelihood-ratio {d['likelihood_ratio_delta']['mean']:.6f}"
          f" +- {d['likelihood_ratio_delta']['se']:.6f}")
    print(f"timing: pathwise estimator {t_pw*1e3:.1f} ms vs bump-CRN"
          f" {t_bump*1e3:.1f} ms (excl. shared path generation)")
    assert abs(v["pathwise_delta"]["mean"] - v["delta_true"]) \
        < 4 * v["pathwise_delta"]["se"]
    assert d["pathwise_delta"]["mean"] == 0.0
    return dict(n=N, vanilla=vanilla, digital=digital,
                timing_ms=dict(pathwise=t_pw * 1e3, bump_crn=t_bump * 1e3))


if __name__ == "__main__":
    run()
