"""Run all 5 batch10 demos, write results.json, print everything.

Usage: python3 run_all.py [> results.log]
Timings are medians on a shared, CPU-throttled VM (other agents may be
running in parallel): treat wall times as order-of-magnitude, and the
deterministic counts (iterations, evaluations, boxes, errors) as the
actual results.
"""
from __future__ import annotations

import json
import os
import platform
import time

import demo1_newton_scalar as d1
import demo2_newton_system as d2
import demo3_interval_newton as d3
import demo4_differentiable_root as d4
import demo5_halley_hyperdual as d5

HERE = os.path.dirname(os.path.abspath(__file__))


def main():
    t0 = time.time()
    results = {
        "meta": {
            "batch": "batch10 root-finding/Newton/interval",
            "python": platform.python_version(),
            "platform": platform.platform(),
            "note": "wall times: medians on shared throttled VM, "
                    "order-of-magnitude only; counts/errors deterministic",
        },
        "demo1_newton_scalar": d1.main(),
        "demo2_newton_system": d2.main(),
        "demo3_interval_newton": d3.main(),
        "demo4_differentiable_root": d4.main(),
        "demo5_halley_hyperdual": d5.main(),
    }
    results["meta"]["total_seconds"] = time.time() - t0
    path = os.path.join(HERE, "results.json")
    with open(path, "w") as fh:
        json.dump(results, fh, indent=2)
    print(f"\nwrote {path}  (total {results['meta']['total_seconds']:.1f}s)")


if __name__ == "__main__":
    main()
