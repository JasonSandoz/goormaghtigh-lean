"""Run all 5 Batch-4 demos, aggregate results into results.json.

Usage: python3 run_all.py   (from this folder; ~1 min on a throttled VM)
Each demo asserts its own correctness checks; a failed assert aborts
the run rather than writing partial results.
"""
from __future__ import annotations

import json
import os
import time

import demo1_gd_exact_vs_fd
import demo2_mlp_training
import demo3_newton_hyperdual
import demo4_hessian_vector
import demo5_hypergradient

DEMOS = [demo1_gd_exact_vs_fd, demo2_mlp_training, demo3_newton_hyperdual,
         demo4_hessian_vector, demo5_hypergradient]


def main():
    here = os.path.dirname(os.path.abspath(__file__))
    all_results = {
        "batch": "batch4_ml_gradients_optimization",
        "note": "Median wall times on this VM (throttled CPU); ratios and "
                "accuracy/iteration counts are the point, not absolutes. "
                "Dual numbers are classical; baselines are FD, hand-coded "
                "backprop/analytic gradients, and grid search.",
        "demos": [],
    }
    for mod in DEMOS:
        t0 = time.perf_counter()
        res = mod.main()
        res["demo_wall_time_s"] = time.perf_counter() - t0
        all_results["demos"].append(res)
        print(f"\n[{mod.__name__} done in {res['demo_wall_time_s']:.1f}s]\n"
              + "=" * 72)
    out = os.path.join(here, "results.json")
    with open(out, "w") as fh:
        json.dump(all_results, fh, indent=2)
    print(f"Wrote {out}")


if __name__ == "__main__":
    main()
