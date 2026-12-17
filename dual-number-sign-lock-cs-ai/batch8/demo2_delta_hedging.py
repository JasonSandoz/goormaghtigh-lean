"""Demo 2 -- Delta-hedging simulation: does an exact (dual) delta hedge
better than a bump-and-revalue delta?

Short 1 ATM call, rebalance shares daily (252 steps), 4000 GBM paths,
cash earns r. Strategies: unhedged, dual-delta, FD delta h=1.0,
FD delta h=0.01, dual-delta with 5bp transaction costs.
Honest expectation: discrete-rebalancing (gamma) error dominates;
FD with a sane bump hedges essentially as well as exact delta.
"""
import numpy as np

from finance import bs_dual_np, bs_price, bs_price_np

S0, K, T, R, SIG = 100.0, 100.0, 1.0, 0.05, 0.20
N_PATHS, N_STEPS = 4000, 252


def hedge(paths, delta_fn, cost_bps=0.0):
    """Terminal hedging error (hedge portfolio - payoff), short call.

    Start: receive premium, buy delta0 shares. Each step: cash grows
    at r, rebalance to new delta (pay cost on turnover). At expiry
    liquidate shares, pay payoff. Error 0 = perfect hedge.
    """
    dt = T / N_STEPS
    premium = bs_price(S0, K, T, R, SIG)
    shares = delta_fn(paths[:, 0], T)
    cash = premium - shares * paths[:, 0] - cost_bps * 1e-4 * np.abs(shares) * paths[:, 0]
    turnover = np.abs(shares) * paths[:, 0]
    for i in range(1, N_STEPS):
        cash *= np.exp(R * dt)
        tau = T - i * dt
        new = delta_fn(paths[:, i], tau)
        trade = new - shares
        cash -= trade * paths[:, i] + cost_bps * 1e-4 * np.abs(trade) * paths[:, i]
        turnover += np.abs(trade) * paths[:, i]
        shares = new
    cash *= np.exp(R * dt)
    payoff = np.maximum(paths[:, -1] - K, 0.0)
    err = cash + shares * paths[:, -1] - payoff
    return err, turnover


def run():
    rng = np.random.default_rng(42)
    dt = T / N_STEPS
    z = rng.standard_normal((N_PATHS, N_STEPS))
    log_incr = (R - 0.5 * SIG ** 2) * dt + SIG * np.sqrt(dt) * z
    paths = np.empty((N_PATHS, N_STEPS + 1))
    paths[:, 0] = S0
    paths[:, 1:] = S0 * np.exp(np.cumsum(log_incr, axis=1))

    def dual_delta(S, tau):
        return bs_dual_np(S, K, tau, R, SIG, seed="S")[1]

    def fd_delta(h):
        return lambda S, tau: (bs_price_np(S + h, K, tau, R, SIG)
                               - bs_price_np(S - h, K, tau, R, SIG)) / (2 * h)

    strategies = {
        "unhedged": (lambda S, tau: np.zeros_like(S), 0.0),
        "dual_delta": (dual_delta, 0.0),
        "fd_delta_h1.0": (fd_delta(1.0), 0.0),
        "fd_delta_h0.01": (fd_delta(0.01), 0.0),
        "dual_delta_5bp_cost": (dual_delta, 5.0),
    }
    out = {}
    print(f"== Demo 2: delta hedging ({N_PATHS} paths x {N_STEPS} steps,"
          f" short ATM call, premium {bs_price(S0,K,T,R,SIG):.4f}) ==")
    for name, (fn, cost) in strategies.items():
        err, turnover = hedge(paths, fn, cost)
        out[name] = dict(mean=float(err.mean()), std=float(err.std()),
                         rmse=float(np.sqrt(np.mean(err ** 2))),
                         p5=float(np.percentile(err, 5)),
                         p95=float(np.percentile(err, 95)),
                         mean_turnover=float(turnover.mean()))
        o = out[name]
        print(f"  {name:22s} mean={o['mean']:+.4f} std={o['std']:.4f}"
              f" rmse={o['rmse']:.4f} p5={o['p5']:+.3f} p95={o['p95']:+.3f}"
              f" turnover=${o['mean_turnover']:.0f}")
    # Sanity: hedging must massively cut dispersion vs unhedged, and
    # exact-vs-FD difference must be tiny relative to hedging error.
    assert out["dual_delta"]["std"] < 0.15 * out["unhedged"]["std"]
    rel = abs(out["dual_delta"]["std"] - out["fd_delta_h0.01"]["std"]) \
        / out["dual_delta"]["std"]
    print(f"  dual vs FD(h=0.01) hedge-std relative difference: {rel:.2%}"
          f"  (discrete gamma error dominates; exact delta is not magic)")
    out["dual_vs_fd_h001_std_rel_diff"] = float(rel)
    return out


if __name__ == "__main__":
    run()
