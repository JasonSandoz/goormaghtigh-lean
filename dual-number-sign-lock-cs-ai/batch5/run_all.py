"""Run all 5 batch5 demos, write results.json next to this file.

Usage:  python3 run_all.py            (from this directory)
Timings are median CPU times (process_time) on this shared/throttled
VM -- wall time here is dominated by co-tenants; ratios and accuracy
are the point, not absolute numbers.  No GPU/JAX/PyTorch on
this machine -- no compiled-AD or GPU comparison is claimed anywhere.
"""
from __future__ import annotations

import json
import platform
import sys
from pathlib import Path

import numpy as np

import demo1_fk_chain
import demo2_skinning_dqs_vs_lbs
import demo3_screw_interpolation
import demo4_pointcloud_throughput
import demo5_differentiable_fk_jacobian

DEMOS = [
    ("demo1_fk_chain", demo1_fk_chain),
    ("demo2_skinning_dqs_vs_lbs", demo2_skinning_dqs_vs_lbs),
    ("demo3_screw_interpolation", demo3_screw_interpolation),
    ("demo4_pointcloud_throughput", demo4_pointcloud_throughput),
    ("demo5_differentiable_fk_jacobian", demo5_differentiable_fk_jacobian),
]


def main() -> dict:
    results = {
        "machine_note": "median CPU times (process_time, interleaved) on "
                        "this shared/throttled VM; wall time is dominated "
                        "by co-tenants. Ratios/accuracy are the point, "
                        "not absolutes. BLAS timings include multithreading "
                        "(process_time sums threads).",
        "python": sys.version.split()[0],
        "numpy": np.__version__,
        "platform": platform.platform(),
    }
    for name, mod in DEMOS:
        results[name] = mod.main()
        print()
    out = Path(__file__).with_name("results.json")
    out.write_text(json.dumps(results, indent=2) + "\n")
    print(f"wrote {out}")
    return results


if __name__ == "__main__":
    main()
