"""Demo 1: scalar derivative accuracy vs step size (dual / FD / complex-step).

Four functions, including a high-frequency and a steep-sigmoid case where
finite differences need a carefully chosen h. Dual numbers and complex-step
have no h and no truncation error; FD error falls then rises (cancellation).
Checked against closed-form analytic derivatives.
"""
from __future__ import annotations

import cmath
import math

from common import Dual, exp_dual, log_dual, median_time, sin_dual, sqrt_dual, tanh_dual, us

# Each case: float f, dual f, complex f, analytic f', point x.
CASES = [
    {
        "name": "sin(exp(x)) + x^3 - 2x",
        "x": 0.7,
        "f": lambda x: math.sin(math.exp(x)) + x**3 - 2 * x,
        "f_dual": lambda x: sin_dual(exp_dual(x)) + x**3 - 2 * x,
        "f_cplx": lambda x: cmath.sin(cmath.exp(x)) + x**3 - 2 * x,
        "fp": lambda x: math.cos(math.exp(x)) * math.exp(x) + 3 * x**2 - 2,
    },
    {
        "name": "tanh(2x)*exp(-x^2) + sqrt(x^2+1)",
        "x": 1.3,
        "f": lambda x: math.tanh(2 * x) * math.exp(-x**2) + math.sqrt(x**2 + 1),
        "f_dual": lambda x: tanh_dual(2 * x) * exp_dual(-(x**2)) + sqrt_dual(x**2 + 1),
        "f_cplx": lambda x: cmath.tanh(2 * x) * cmath.exp(-x**2) + cmath.sqrt(x**2 + 1),
        "fp": lambda x: (
            2 * (1 - math.tanh(2 * x) ** 2) * math.exp(-x**2)
            - 2 * x * math.tanh(2 * x) * math.exp(-x**2)
            + x / math.sqrt(x**2 + 1)
        ),
    },
    {
        "name": "sin(50x)  (high frequency)",
        "x": 0.7,
        "f": lambda x: math.sin(50 * x),
        "f_dual": lambda x: sin_dual(50 * x),
        "f_cplx": lambda x: cmath.sin(50 * x),
        "fp": lambda x: 50 * math.cos(50 * x),
    },
    {
        "name": "log(1+exp(10(x-0.3)))  (steep softplus)",
        "x": 0.31,
        "f": lambda x: math.log(1 + math.exp(10 * (x - 0.3))),
        "f_dual": lambda x: log_dual(1 + exp_dual(10 * (x - 0.3))),
        "f_cplx": lambda x: cmath.log(1 + cmath.exp(10 * (x - 0.3))),
        "fp": lambda x: 10 / (1 + math.exp(-10 * (x - 0.3))),
    },
]

HS = [10.0**-k for k in range(1, 13)]


def run() -> dict:
    rows = []
    for case in CASES:
        x, truth = case["x"], case["fp"](case["x"])
        dual = case["f_dual"](Dual(x, 1.0)).der
        cstep = case["f_cplx"](complex(x, 1e-20)).imag / 1e-20
        fwd = {h: abs((case["f"](x + h) - case["f"](x)) / h - truth) for h in HS}
        cen = {h: abs((case["f"](x + h) - case["f"](x - h)) / (2 * h) - truth) for h in HS}
        best_fwd_h = min(fwd, key=fwd.get)
        best_cen_h = min(cen, key=cen.get)
        t_dual, _ = median_time(lambda: case["f_dual"](Dual(x, 1.0)).der,
                                repeats=21, inner=2000)
        t_fd, _ = median_time(lambda: (case["f"](x + 1e-6) - case["f"](x)) / 1e-6,
                              repeats=21, inner=2000)
        rows.append({
            "function": case["name"], "x": x, "analytic_derivative": truth,
            "dual_abs_error": abs(dual - truth),
            "complex_step_abs_error": abs(cstep - truth),
            "forward_fd_best_abs_error": fwd[best_fwd_h], "forward_fd_best_h": best_fwd_h,
            "central_fd_best_abs_error": cen[best_cen_h], "central_fd_best_h": best_cen_h,
            "forward_fd_error_h_1e-6": fwd[1e-6], "forward_fd_error_h_1e-12": fwd[1e-12],
            "central_fd_error_h_1e-6": cen[1e-6], "central_fd_error_h_1e-12": cen[1e-12],
            "dual_us_per_derivative": us(t_dual), "forward_fd_us_per_derivative": us(t_fd),
            "timing_repeats": 21, "timing_inner": 2000,
        })
        assert rows[-1]["dual_abs_error"] < 1e-12, rows[-1]
    return {"demo": "01_scalar_accuracy_sweep", "rows": rows}


if __name__ == "__main__":
    r = run()
    for row in r["rows"]:
        print(f"{row['function']}  x={row['x']}  f'={row['analytic_derivative']:.10g}")
        print(f"  dual err {row['dual_abs_error']:.2e} ({row['dual_us_per_derivative']:.2f} us) | "
              f"complex-step err {row['complex_step_abs_error']:.2e}")
        print(f"  fwd FD best {row['forward_fd_best_abs_error']:.2e} @h={row['forward_fd_best_h']:.0e}, "
              f"h=1e-12: {row['forward_fd_error_h_1e-12']:.2e} ({row['forward_fd_us_per_derivative']:.2f} us)")
        print(f"  cen FD best {row['central_fd_best_abs_error']:.2e} @h={row['central_fd_best_h']:.0e}, "
              f"h=1e-12: {row['central_fd_error_h_1e-12']:.2e}")
