"""Run all 5 batch9 demos once, print results, write results.json."""
from __future__ import annotations

import json
import os

import demo1_implicit_normals as d1
import demo2_ray_implicit_newton as d2
import demo3_bezier_cad as d3
import demo4_csg_sensitivity as d4
import demo5_implicit_curvature as d5

HERE = os.path.dirname(os.path.abspath(__file__))


def main():
    results = {}
    for name, mod in [("demo1_implicit_normals", d1),
                      ("demo2_ray_implicit_newton", d2),
                      ("demo3_bezier_cad", d3),
                      ("demo4_csg_sensitivity", d4),
                      ("demo5_implicit_curvature", d5)]:
        print("=" * 72)
        r = mod.run()
        mod.print_results(r)
        results[name] = r
    path = os.path.join(HERE, "results.json")
    with open(path, "w") as fh:
        json.dump(results, fh, indent=2)
    print("=" * 72)
    print(f"wrote {path}")


if __name__ == "__main__":
    main()
