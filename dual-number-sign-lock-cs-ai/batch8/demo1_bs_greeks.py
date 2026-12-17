"""Demo 1 -- Black-Scholes Greeks: dual (exact) vs analytic vs bump-and-revalue.

One seeded dual pass per Greek; hyper-dual for gamma. Benchmark on a
200k-option book: vectorised dual vs analytic delta vs FD delta, and
all-5-Greeks cost (forward mode = 5 passes; analytic = 1 formula set).
Honest expectation: dual matches analytic accuracy, does NOT beat a
hand-derived analytic formula on speed.
"""
import numpy as np

from finance import (Dual, HyperDual2, bs_dual_np, bs_delta_analytic_np,
                     bs_greeks_analytic, bs_price, bs_price_np, median_time)

S, K, T, R, SIG = 100.0, 100.0, 1.0, 0.05, 0.20


def run():
    truth = bs_greeks_analytic(S, K, T, R, SIG)
    seeded = {
        "delta": bs_price(Dual(S, 1.0), K, T, R, SIG).der,
        "vega": bs_price(S, K, T, R, Dual(SIG, 1.0)).der,
        "rho": bs_price(S, K, T, Dual(R, 1.0), SIG).der,
        "dVdT": bs_price(S, K, Dual(T, 1.0), R, SIG).der,
        "gamma": bs_price(HyperDual2(S, 1.0, 1.0), K, T, R, SIG).d12,
        "vanna": bs_price(HyperDual2(S, 1.0, 0.0), K, T, R,
                          HyperDual2(SIG, 0.0, 1.0)).d12,
        "volga": bs_price(S, K, T, R, HyperDual2(SIG, 1.0, 1.0)).d12,
    }
    dual_err = {k: abs(v - truth[k]) for k, v in seeded.items()}
    assert max(dual_err.values()) < 1e-12, dual_err

    # Bump-and-revalue delta error vs bump size (central and forward).
    fd_rows = []
    for h in [1.0, 0.1, 0.01, 1e-4, 1e-6, 1e-8]:
        cen = (bs_price(S + h, K, T, R, SIG)
               - bs_price(S - h, K, T, R, SIG)) / (2 * h)
        fwd = (bs_price(S + h, K, T, R, SIG)
               - bs_price(S, K, T, R, SIG)) / h
        fd_rows.append(dict(h=h, central_err=abs(cen - truth["delta"]),
                            forward_err=abs(fwd - truth["delta"])))

    # Book benchmark: 200k random calls.
    rng = np.random.default_rng(8)
    n = 200_000
    Sb = rng.uniform(50, 150, n)
    Kb = rng.uniform(50, 150, n)
    Tb = rng.uniform(0.05, 2.0, n)
    rb = rng.uniform(0.0, 0.08, n)
    gb = rng.uniform(0.08, 0.6, n)

    t_dual, (p_dual, d_dual) = median_time(
        lambda: bs_dual_np(Sb, Kb, Tb, rb, gb, seed="S"))
    t_analytic, d_an = median_time(
        lambda: bs_delta_analytic_np(Sb, Kb, Tb, rb, gb))
    t_price, p_an = median_time(lambda: bs_price_np(Sb, Kb, Tb, rb, gb))
    h = 0.01
    t_fd_cen, d_fd = median_time(
        lambda: (bs_price_np(Sb + h, Kb, Tb, rb, gb)
                 - bs_price_np(Sb - h, Kb, Tb, rb, gb)) / (2 * h))
    # All five first-order Greeks by dual = five seeded passes.
    def five_greeks():
        return [bs_dual_np(Sb, Kb, Tb, rb, gb, seed=s)[1]
                for s in ("S", "sigma", "r", "T")]
    t_dual4, _ = median_time(five_greeks, reps=5)

    book = dict(
        n=n,
        dual_price_delta_ms=t_dual * 1e3,
        analytic_delta_ms=t_analytic * 1e3,
        price_only_ms=t_price * 1e3,
        fd_central_delta_ms=t_fd_cen * 1e3,
        dual_4_greeks_ms=t_dual4 * 1e3,
        dual_delta_max_err=float(np.max(np.abs(d_dual - d_an))),
        dual_price_max_err=float(np.max(np.abs(p_dual - p_an))),
        fd_delta_max_err=float(np.max(np.abs(d_fd - d_an))),
        fd_delta_rms_err=float(np.sqrt(np.mean((d_fd - d_an) ** 2))),
    )
    assert book["dual_delta_max_err"] < 1e-12

    print("== Demo 1: Black-Scholes Greeks (S=K=100,T=1,r=5%,vol=20%) ==")
    print(f"price={truth['price']:.10f}")
    for k in seeded:
        print(f"  {k:6s} dual={seeded[k]: .10f}  analytic={truth[k]: .10f}"
              f"  |err|={dual_err[k]:.2e}")
    print("bump-and-revalue delta error:")
    for row in fd_rows:
        print(f"  h={row['h']:8.0e}  central={row['central_err']:.2e}"
              f"  forward={row['forward_err']:.2e}")
    print(f"book n={n}: dual price+delta {book['dual_price_delta_ms']:.1f} ms"
          f" | analytic delta {book['analytic_delta_ms']:.1f} ms"
          f" | price only {book['price_only_ms']:.1f} ms"
          f" | FD central delta {book['fd_central_delta_ms']:.1f} ms")
    print(f"  dual delta max err {book['dual_delta_max_err']:.2e};"
          f" FD(h=0.01) max err {book['fd_delta_max_err']:.2e},"
          f" rms {book['fd_delta_rms_err']:.2e}")
    print(f"  4 Greeks by dual (4 seeded passes):"
          f" {book['dual_4_greeks_ms']:.1f} ms"
          f"  ({book['dual_4_greeks_ms']/book['analytic_delta_ms']:.1f}x"
          f" one analytic-delta pass)")
    return dict(truth={k: truth[k] for k in seeded}, dual=seeded,
                dual_err=dual_err, fd_rows=fd_rows, book=book)


if __name__ == "__main__":
    run()
