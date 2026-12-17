"""Run all 5 batch6 quotient-prune/search demos; write results.json.

Usage: python3 run_all.py   (from this directory)
Each demo asserts its pruned/abstract result equals the brute/concrete
result, so a completed run is also the correctness check.
"""
from __future__ import annotations

import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import demo1_signlock_pell_orbit as d1
import demo2_abstract_interpretation as d2
import demo3_xor_parity_sat as d3
import demo4_modular_sieve_repunit as d4
import demo5_state_abstraction_planning as d5


def main():
    results = [d.run() for d in (d1, d2, d3, d4, d5)]
    out = os.path.join(os.path.dirname(os.path.abspath(__file__)),
                       "results.json")
    with open(out, "w") as f:
        json.dump(results, f, indent=2)
    print(f"\nAll 5 demos passed their brute-force equality asserts. "
          f"Wrote {out}")


if __name__ == "__main__":
    main()
