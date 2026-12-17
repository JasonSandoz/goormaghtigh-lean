"""Run all 5 batch8 finance demos; write results.json."""
import json
import os
import time

import demo1_bs_greeks
import demo2_delta_hedging
import demo3_bond_risk
import demo4_mc_pathwise_greeks
import demo5_implied_vol_taylor_pnl

DEMOS = [
    ("demo1_bs_greeks", demo1_bs_greeks),
    ("demo2_delta_hedging", demo2_delta_hedging),
    ("demo3_bond_risk", demo3_bond_risk),
    ("demo4_mc_pathwise_greeks", demo4_mc_pathwise_greeks),
    ("demo5_implied_vol_taylor_pnl", demo5_implied_vol_taylor_pnl),
]


def main():
    results = {}
    for name, mod in DEMOS:
        t0 = time.perf_counter()
        results[name] = mod.run()
        results[name]["_runtime_s"] = time.perf_counter() - t0
        print(f"[{name} done in {results[name]['_runtime_s']:.1f}s]\n")
    out = os.path.join(os.path.dirname(__file__), "results.json")
    with open(out, "w") as f:
        json.dump(results, f, indent=2)
    print(f"wrote {out}")


if __name__ == "__main__":
    main()
