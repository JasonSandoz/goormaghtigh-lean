"""Run all 5 batch-3 demos, write results.json.  Usage: python3 run_all.py

Pure Python 3 + NumPy.  Runtime on this throttled VM: a few minutes
(dominated by pure-Python hyper-dual passes in demos 2/4/5); timings in
the output are medians where stated and vary with CPU throttling --
accuracy/iteration numbers are deterministic (fixed seeds).
"""
from __future__ import annotations

import json
import time

import numpy as np

import demo1_hessian_accuracy as demo1
import demo2_newton_vs_gd_bfgs as demo2
import demo3_hvp_sharpness as demo3
import demo4_laplace_uncertainty as demo4
import demo5_hessian_pruning as demo5

DEMOS = [
    ("demo1_hessian_accuracy", demo1),
    ("demo2_newton_vs_gd_bfgs", demo2),
    ("demo3_hvp_sharpness", demo3),
    ("demo4_laplace_uncertainty", demo4),
    ("demo5_hessian_pruning", demo5),
]


def _jsonable(obj):
    if isinstance(obj, dict):
        return {str(k): _jsonable(v) for k, v in obj.items()}
    if isinstance(obj, (list, tuple)):
        return [_jsonable(v) for v in obj]
    if isinstance(obj, (np.floating, np.integer)):
        return obj.item()
    if isinstance(obj, np.bool_):
        return bool(obj)
    if isinstance(obj, np.ndarray):
        return obj.tolist()
    return obj


def main():
    results = {}
    t_all = time.time()
    for name, mod in DEMOS:
        print(f"\n===== {name} =====", flush=True)
        t0 = time.time()
        results[name] = _jsonable(mod.run())
        results[name]["_wall_seconds"] = round(time.time() - t0, 1)
        print(f"----- {name} done in {time.time()-t0:.1f} s -----", flush=True)
    results["_total_wall_seconds"] = round(time.time() - t_all, 1)
    with open("results.json", "w") as fh:
        json.dump(results, fh, indent=2)
    print(f"\nAll 5 demos done in {time.time()-t_all:.1f} s; wrote results.json")


if __name__ == "__main__":
    main()
