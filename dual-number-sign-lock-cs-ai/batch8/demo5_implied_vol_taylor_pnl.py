"""Demo 5 -- (a) Implied-vol Newton with exact dual vega vs FD vega;
(b) Taylor P&L explain (delta / delta-gamma / +vega / +vanna-volga
via hyper-dual) vs full revaluation over a spot x vol shock grid.

(a) counts pricer evaluations to |price error| < 1e-12 over a strike/
maturity grid, including deep-OTM short-dated options where vega ~ 0
and Newton (any flavour) struggles -- failures counted, not hidden.
(b) is the risk-desk 'explain': how far first/second-order Greeks
(hyper-dual cross terms included) get you before full reval.
"""
import numpy as np

from finance import Dual, HyperDual2, bs_greeks_analytic, bs_price

S, R = 100.0, 0.05


def implied_vol(target, K, T, mode, sigma0=0.25, tol=1e-12, max_iter=100):
    """Newton; mode='dual' (price+vega one pass), 'fd_fwd', 'fd_cen'.
    Returns (sigma, n_pricer_evals, converged)."""
    sigma, evals = sigma0, 0
    for _ in range(max_iter):
        if mode == "dual":
            y = bs_price(S, K, T, R, Dual(sigma, 1.0))
            price, vega = y.val, y.der
            evals += 1
        elif mode == "fd_fwd":
            h = 1e-5
            price = bs_price(S, K, T, R, sigma)
            vega = (bs_price(S, K, T, R, sigma + h) - price) / h
            evals += 2
        else:  # fd_cen
            h = 1e-5
            price = bs_price(S, K, T, R, sigma)
            vega = (bs_price(S, K, T, R, sigma + h)
                    - bs_price(S, K, T, R, sigma - h)) / (2 * h)
            evals += 3
        if abs(price - target) < tol:
            return sigma, evals, True
        if vega < 1e-12 or not np.isfinite(vega):
            return sigma, evals, False
        step = (price - target) / vega
        sigma -= step
        if sigma <= 1e-8 or sigma > 5.0 or not np.isfinite(sigma):
            return sigma, evals, False
    return sigma, evals, False


def run():
    # (a) implied vol grid; true sigma = 0.20 everywhere
    strikes = [60, 80, 90, 100, 110, 125, 150]
    maturities = [0.02, 0.25, 1.0, 2.0]
    modes = ["dual", "fd_fwd", "fd_cen"]
    agg = {m: dict(evals=[], failures=0, sigma_err=[], unidentified=0)
           for m in modes}
    worst = []
    for K in strikes:
        for T in maturities:
            target = bs_price(S, float(K), T, R, 0.20)
            for m in modes:
                sigma, evals, ok = implied_vol(target, float(K), T, m)
                if ok:
                    agg[m]["evals"].append(evals)
                    agg[m]["sigma_err"].append(abs(sigma - 0.20))
                    if abs(sigma - 0.20) > 1e-4:
                        # Price tolerance met at the wrong vol: vega ~ 0,
                        # so vol is unidentified by price alone. Counted
                        # separately -- "converged" would be misleading.
                        agg[m]["unidentified"] += 1
                        if m == "dual":
                            worst.append((K, T, target))
                else:
                    agg[m]["failures"] += 1
                    if m == "dual":
                        worst.append((K, T, target))
    iv = {}
    print("== Demo 5a: implied-vol Newton (28 options, true vol 20%,"
          " tol 1e-12) ==")
    for m in modes:
        a = agg[m]
        identified = [e for e in a["sigma_err"] if e <= 1e-4]
        iv[m] = dict(mean_evals=float(np.mean(a["evals"])) if a["evals"] else None,
                     max_evals=int(np.max(a["evals"])) if a["evals"] else None,
                     failures=a["failures"], n_ok=len(a["evals"]),
                     unidentified=a["unidentified"],
                     max_sigma_err_identified=float(np.max(identified)) if identified else None)
        print(f"  {m:7s} price-converged {iv[m]['n_ok']}/28"
              f"  failures {iv[m]['failures']}"
              f"  vol-unidentified {iv[m]['unidentified']}"
              f"  mean pricer evals {iv[m]['mean_evals']:.2f}"
              f"  max {iv[m]['max_evals']}"
              f"  max |sigma-0.20| (identified)"
              f" {iv[m]['max_sigma_err_identified']:.2e}")
    if worst:
        print("  dual-Newton problem cases (vega~0, short-dated far-from-strike;"
              " price tol met at wrong vol or no convergence): "
              + ", ".join(f"K={K},T={T},price={p:.2e}" for K, T, p in worst))

    # (b) Taylor P&L explain vs full reval
    K0, T0, SIG0 = 100.0, 1.0, 0.20
    g = bs_greeks_analytic(S, K0, T0, R, SIG0)
    # cross Greeks from hyper-dual, checked against analytic
    vanna = bs_price(HyperDual2(S, 1.0, 0.0), K0, T0, R,
                     HyperDual2(SIG0, 0.0, 1.0)).d12
    volga = bs_price(S, K0, T0, R, HyperDual2(SIG0, 1.0, 1.0)).d12
    gamma = bs_price(HyperDual2(S, 1.0, 1.0), K0, T0, R, SIG0).d12
    assert abs(vanna - g["vanna"]) < 1e-12
    assert abs(volga - g["volga"]) < 1e-10

    spot_shocks = np.linspace(-0.20, 0.20, 41) * S
    vol_shocks = np.linspace(-0.10, 0.10, 21)
    errs = {k: [] for k in ["delta", "delta_gamma", "dg_vega",
                            "dg_vega_vanna_volga"]}
    for dS in spot_shocks:
        for dvol in vol_shocks:
            full = bs_price(S + dS, K0, T0, R, SIG0 + dvol) - g["price"]
            approx = {
                "delta": g["delta"] * dS,
                "delta_gamma": g["delta"] * dS + 0.5 * gamma * dS ** 2,
                "dg_vega": g["delta"] * dS + 0.5 * gamma * dS ** 2
                           + g["vega"] * dvol,
                "dg_vega_vanna_volga": g["delta"] * dS
                           + 0.5 * gamma * dS ** 2 + g["vega"] * dvol
                           + vanna * dS * dvol + 0.5 * volga * dvol ** 2,
            }
            for k, v in approx.items():
                errs[k].append(abs(v - full))
    taylor = {k: dict(max_err=float(np.max(v)),
                      rms_err=float(np.sqrt(np.mean(np.square(v)))))
              for k, v in errs.items()}
    print("== Demo 5b: Taylor P&L explain vs full reval"
          " (spot +-20%, vol +-10pts, 861 shocks) ==")
    for k, v in taylor.items():
        print(f"  {k:22s} max err ${v['max_err']:.4f}"
              f"  rms err ${v['rms_err']:.4f}  (option price ${g['price']:.2f})")
    return dict(implied_vol=iv,
                dual_newton_problem_cases=[dict(K=K, T=T, price=p)
                                      for K, T, p in worst],
                taylor=taylor, greeks={k: g[k] for k in
                                       ("price", "delta", "gamma", "vega",
                                        "vanna", "volga")})


if __name__ == "__main__":
    run()
