"""Run all 5 batch-2 dual-number JVP/sensitivity demos; write results.json."""
import json
import platform
import time

import numpy as np

import demo1_lorenz_sensitivity as d1
import demo2_nn_jacobian_hvp as d2
import demo3_implicit_newton as d3
import demo4_gauss_newton as d4
import demo5_attention_jvp as d5


def main():
    results = {"meta": {"python": platform.python_version(),
                        "numpy": np.__version__,
                        "note": "throttled VM; ratios/accuracy are the point"}}
    for name, mod in (("demo1_lorenz_sensitivity", d1),
                      ("demo2_nn_jacobian_hvp", d2),
                      ("demo3_implicit_newton", d3),
                      ("demo4_gauss_newton", d4),
                      ("demo5_attention_jvp", d5)):
        print(f"\n=== {name} ===")
        t0 = time.perf_counter()
        results[name] = mod.run()
        print(f"[{name} ok in {time.perf_counter()-t0:.1f}s]")
    with open("results.json", "w") as f:
        json.dump(results, f, indent=2)
    print("\nwrote results.json")


if __name__ == "__main__":
    main()
