"""Demo 3 -- Bond / rates risk: DV01, convexity, key-rate durations.

(a) 30y semiannual 4% bond at 4.5% yield: dual DV01 + hyper-dual
    convexity vs analytic formulas and bump-and-revalue.
(b) Key-rate durations: each cashflow discounted at its own tenor
    zero rate; seeding tenor i gives that key-rate DV01 exactly.
    Cost scaling in #tenors: forward-mode dual needs one pass per
    tenor (O(n^2) total here), bump needs two pricings per tenor --
    same order, ~2x constant; reverse mode / adjoint would be O(n).
    That is the honest scaling story for many risk factors.
"""
import math

import numpy as np

from finance import Dual, HyperDual2, exp_dual, median_time


def bond_price(yield_, coupon=0.04, years=30, freq=2, face=100.0):
    """Generic over float / Dual / HyperDual2 yield (continuous comp.
    per-period discounting: DF = (1+y/f)^(-f t), via exp/log lift)."""
    n = years * freq
    cpn = face * coupon / freq
    total = None
    for i in range(1, n + 1):
        cf = cpn + (face if i == n else 0.0)
        # discount factor (1+y/f)^(-i); lift through exp/log for Dual/HD
        if isinstance(yield_, Dual):
            base = Dual(1.0 + yield_.val / freq, yield_.der / freq)
            from finance import _exp, _log
            df = _exp(-i * _log(base))
        elif isinstance(yield_, HyperDual2):
            base = HyperDual2(1.0 + yield_.val / freq,
                              yield_.d1 / freq, yield_.d2 / freq,
                              yield_.d12 / freq)
            from finance import _exp, _log
            df = _exp(-i * _log(base))
        else:
            df = (1.0 + yield_ / freq) ** (-i)
        term = cf * df
        total = term if total is None else total + term
    return total


def bond_analytic(y, coupon=0.04, years=30, freq=2, face=100.0):
    n = years * freq
    cpn = face * coupon / freq
    price = d1 = d2 = 0.0
    for i in range(1, n + 1):
        cf = cpn + (face if i == n else 0.0)
        df = (1.0 + y / freq) ** (-i)
        price += cf * df
        d1 += cf * (-i / freq) * (1.0 + y / freq) ** (-i - 1)
        d2 += cf * (i * (i + 1) / freq ** 2) * (1.0 + y / freq) ** (-i - 2)
    return price, d1, d2  # price, dP/dy, d2P/dy2


def key_rate_dv01s(rates, cashflows, times):
    """rates[i] discounts cashflow i (own-tenor zero rate, cont. comp).
    Returns price and exact dP/dr_i for all i via n seeded dual passes."""
    n = len(rates)
    price = None
    dv01 = []
    for i in range(n):
        total = Dual(0.0, 0.0)
        for j in range(n):
            rj = Dual(rates[j], 1.0 if j == i else 0.0)
            total = total + cashflows[j] * exp_dual(-rj * times[j])
        price = total.val
        dv01.append(total.der * 1e-4)  # per 1bp
    return price, dv01


def run():
    y = 0.045
    price, dpdy, d2pdy2 = bond_analytic(y)
    dual = bond_price(Dual(y, 1.0))
    hyper = bond_price(HyperDual2(y, 1.0, 1.0))
    dv01_dual = -dual.der * 1e-4
    dv01_true = -dpdy * 1e-4
    convexity_dual = hyper.d12 / price
    convexity_true = d2pdy2 / price
    mod_duration = -dpdy / price
    # bump-and-revalue DV01 / convexity
    rows = []
    for h in [1e-2, 1e-4, 1e-6, 1e-8]:
        dv01_fd = -(bond_price(y + h) - bond_price(y - h)) / (2 * h) * 1e-4
        conv_fd = (bond_price(y + h) - 2 * price + bond_price(y - h)) \
            / (h ** 2 * price)
        rows.append(dict(h=h, dv01_err=abs(dv01_fd - dv01_true),
                         convexity_err=abs(conv_fd - convexity_true)))
    assert abs(dual.val - price) < 1e-10
    assert abs(dv01_dual - dv01_true) < 1e-12
    assert abs(convexity_dual - convexity_true) < 1e-10

    print("== Demo 3a: 30y 4% semiannual bond @ 4.5% yield ==")
    print(f"  price={price:.6f}  mod.duration={mod_duration:.4f}"
          f"  DV01 dual={dv01_dual:.6f} (err {abs(dv01_dual-dv01_true):.2e})"
          f"  convexity dual={convexity_dual:.4f}"
          f" (err {abs(convexity_dual-convexity_true):.2e})")
    for row in rows:
        print(f"  bump h={row['h']:.0e}: DV01 err={row['dv01_err']:.2e}"
              f"  convexity err={row['convexity_err']:.2e}")

    # (b) key-rate durations on a 10-tenor curve + scaling benchmark
    times10 = np.array([0.5, 1, 2, 3, 5, 7, 10, 15, 20, 30], dtype=float)
    rates10 = 0.03 + 0.001 * times10  # upward curve 3.05%..6%
    cfs10 = np.full(10, 2.0); cfs10[-1] += 100.0
    p_kr, dv01s = key_rate_dv01s(list(rates10), list(cfs10), list(times10))
    # check vs central bump
    bump_err = 0.0
    for i in range(10):
        h = 1e-6
        rp = rates10.copy(); rp[i] += h
        rm = rates10.copy(); rm[i] -= h
        fd = (np.sum(cfs10 * np.exp(-rp * times10))
              - np.sum(cfs10 * np.exp(-rm * times10))) / (2 * h) * 1e-4
        bump_err = max(bump_err, abs(fd - dv01s[i]))
    parallel_dv01 = -sum(dv01s)
    print("== Demo 3b: key-rate DV01s (10 tenors) ==")
    print("  " + "  ".join(f"{t:g}y:{d:+.4f}" for t, d in zip(times10, dv01s)))
    print(f"  price={p_kr:.4f}  sum key-rate DV01={sum(dv01s):+.4f}"
          f" (= -parallel DV01 {parallel_dv01:.4f})"
          f"  max |dual-bump(h=1e-6)|={bump_err:.2e}")

    scaling = []
    for n in [5, 10, 20, 40, 80]:
        times = list(np.linspace(0.5, 30, n))
        rates = list(0.03 + 0.001 * np.array(times))
        cfs = [2.0] * n; cfs[-1] += 100.0
        t_dual, _ = median_time(lambda: key_rate_dv01s(rates, cfs, times),
                                reps=9)
        def bump_all():
            out = []
            h = 1e-6
            for i in range(n):
                rp = list(rates); rp[i] += h
                rm = list(rates); rm[i] -= h
                out.append((sum(c * math.exp(-r * t)
                                for c, r, t in zip(cfs, rp, times))
                            - sum(c * math.exp(-r * t)
                                  for c, r, t in zip(cfs, rm, times)))
                           / (2 * h))
            return out
        t_bump, _ = median_time(bump_all, reps=9)
        # Vectorised dual: (value, derivative) array pairs, one seeded
        # pass per tenor but NumPy inner loop -- separates algorithm
        # cost from pure-Python Dual-object overhead.
        rates_a = np.array(rates); times_a = np.array(times)
        cfs_a = np.array(cfs)
        def dual_np_all():
            out = []
            for i in range(n):
                der = np.zeros(n); der[i] = 1.0
                df_v = np.exp(-rates_a * times_a)
                df_d = df_v * (-times_a * der)
                out.append(float(np.sum(cfs_a * df_d)))
            return out
        t_dual_np, _ = median_time(dual_np_all, reps=9)
        scaling.append(dict(n=n, dual_ms=t_dual * 1e3, bump_ms=t_bump * 1e3,
                            dual_np_ms=t_dual_np * 1e3))
        print(f"  n_tenors={n:3d}: dual(python) {t_dual*1e3:8.2f} ms"
              f"  dual(numpy) {t_dual_np*1e3:8.2f} ms"
              f"  bump(python float) {t_bump*1e3:8.2f} ms"
              f"  (all O(n^2) in passes; adjoint would be O(n))")
    return dict(price=price, dv01_dual=dv01_dual, dv01_true=dv01_true,
                convexity_dual=convexity_dual,
                convexity_true=convexity_true, mod_duration=mod_duration,
                bump_rows=rows, key_rate_times=list(times10),
                key_rate_dv01=dv01s, key_rate_price=p_kr,
                key_rate_bump_max_err=float(bump_err), scaling=scaling)


if __name__ == "__main__":
    run()
