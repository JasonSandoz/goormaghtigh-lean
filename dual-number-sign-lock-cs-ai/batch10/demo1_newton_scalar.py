"""Demo 1: scalar Newton -- dual derivative vs analytic vs finite differences.

One dual evaluation f(Dual(x, 1)) returns (f(x), f'(x)) exactly (to
roundoff), so Newton needs no hand-derived derivative and no step size h.
Baselines: hand-coded analytic derivative (the gold standard when you
have it), forward FD and central FD (what people reach for when they
don't), and secant (derivative-free, superlinear order ~1.618).

Honest expectation: iteration counts for dual/analytic should match
exactly.  FD's derivative error does NOT move Newton's fixed point
(the root), so FD can still converge to machine precision -- it costs
extra iterations when h is badly chosen (truncation for large h,
cancellation for tiny h), which the h-sweep below shows.  Secant needs
more iterations but only plain float evaluations.  In pure
Python a dual evaluation costs several float evaluations, so dual may
lose on wall time for cheap f -- measured below, not assumed.
"""
from __future__ import annotations

import math

from common import Dual, cos_any, exp_any, median_time, sin_any

# (name, f (polymorphic float/Dual), analytic f', x0, known root)
PROBLEMS = [
    ("x^3-2x-5", lambda x: x ** 3 - 2 * x - 5,
     lambda x: 3 * x ** 2 - 2, 2.0, 2.0945514815423265),
    ("cos(x)-x", lambda x: cos_any(x) - x,
     lambda x: -math.sin(x) - 1.0, 0.5, 0.7390851332151607),
    ("x^2-2", lambda x: x ** 2 - 2,
     lambda x: 2 * x, 1.0, math.sqrt(2.0)),
    ("exp(x)-3x", lambda x: exp_any(x) - 3 * x,
     lambda x: math.exp(x) - 3.0, 0.5, 0.6190612867359451),
    # Kepler's equation E - e sin(E) = M, e=0.8, M=1 (astrodynamics).
    ("Kepler e=0.8", lambda x: x - 0.8 * sin_any(x) - 1.0,
     lambda x: 1.0 - 0.8 * math.cos(x), 1.0, 1.7821913289379006),
]

TOL = 1e-15
MAXIT = 60


def newton(f, fp, x0, method, h=1e-6):
    """Returns dict(root, iterations, f_evals, dual_evals, history)."""
    x = x0
    f_evals = dual_evals = 0
    hist = [x]
    x_prev, f_prev = None, None
    for it in range(1, MAXIT + 1):
        if method == "dual":
            y = f(Dual(x, 1.0))
            dual_evals += 1
            fx, dfx = y.val, y.der
        elif method == "analytic":
            fx, dfx = f(x), fp(x)
            f_evals += 2
        elif method == "forward_fd":
            fx = f(x)
            dfx = (f(x + h) - fx) / h
            f_evals += 2
        elif method == "central_fd":
            fx = f(x)
            dfx = (f(x + h) - f(x - h)) / (2 * h)
            f_evals += 3
        elif method == "secant":
            fx = f(x)
            f_evals += 1
            if x_prev is None:
                # bootstrap with one FD slope
                dfx = (f(x + h) - fx) / h
                f_evals += 1
            else:
                dfx = (fx - f_prev) / (x - x_prev)
        else:
            raise ValueError(method)
        step = fx / dfx
        x_prev, f_prev = x, fx
        x = x - step
        hist.append(x)
        if abs(step) < TOL:
            return {"root": x, "iterations": it, "f_evals": f_evals,
                    "dual_evals": dual_evals, "history": hist}
    return {"root": x, "iterations": MAXIT, "f_evals": f_evals,
            "dual_evals": dual_evals, "history": hist}


METHODS = ["dual", "analytic", "forward_fd", "central_fd", "secant"]


def run():
    rows = []
    for name, f, fp, x0, root in PROBLEMS:
        for method in METHODS:
            r = newton(f, fp, x0, method)
            rows.append({
                "problem": name, "method": method,
                "iterations": r["iterations"],
                "f_evals": r["f_evals"], "dual_evals": r["dual_evals"],
                "root": r["root"], "error": abs(r["root"] - root),
                "residual": abs(f(r["root"])),
            })

    # Timing: whole 5-problem suite per method, median of batches.
    timing = {}
    for method in METHODS:
        def suite(method=method):
            return [newton(f, fp, x0, method)["root"]
                    for _, f, fp, x0, _ in PROBLEMS]
        t, _ = median_time(suite, repeats=9, inner=200)
        timing[method] = {"suite_seconds": t,
                          "per_solve_us": t / len(PROBLEMS) * 1e6}

    # FD step-size sensitivity on one problem: derivative error floor
    # propagates into where Newton can converge to.
    name, f, fp, x0, root = PROBLEMS[1]  # cos(x)-x
    fd_sweep = []
    for h in (1e-2, 1e-4, 1e-6, 1e-8, 1e-10, 1e-12, 1e-14):
        r = newton(f, fp, x0, "forward_fd", h=h)
        fd_sweep.append({"h": h, "iterations": r["iterations"],
                         "error": abs(r["root"] - root)})

    summary = {}
    for method in METHODS:
        rs = [r for r in rows if r["method"] == method]
        summary[method] = {
            "total_iterations": sum(r["iterations"] for r in rs),
            "max_error": max(r["error"] for r in rs),
            "max_residual": max(r["residual"] for r in rs),
            "per_solve_us": timing[method]["per_solve_us"],
        }
    return {"rows": rows, "summary": summary, "fd_sweep_cos": fd_sweep}


def main():
    res = run()
    print("== Demo 1: scalar Newton, dual vs analytic vs FD vs secant ==")
    print(f"{'problem':<14}{'method':<12}{'iters':>6}{'f_evals':>8}"
          f"{'dual_evals':>11}{'error':>12}{'residual':>12}")
    for r in res["rows"]:
        print(f"{r['problem']:<14}{r['method']:<12}{r['iterations']:>6}"
              f"{r['f_evals']:>8}{r['dual_evals']:>11}"
              f"{r['error']:>12.2e}{r['residual']:>12.2e}")
    print("\nsummary (5 problems):")
    for m, s in res["summary"].items():
        print(f"  {m:<12} total iters {s['total_iterations']:>3}  "
              f"max err {s['max_error']:.2e}  max resid "
              f"{s['max_residual']:.2e}  {s['per_solve_us']:.1f} us/solve")
    print("\nforward-FD step sweep, cos(x)-x (dual needs no h):")
    for s in res["fd_sweep_cos"]:
        print(f"  h={s['h']:.0e}  iters {s['iterations']}  "
              f"error {s['error']:.2e}")
    return res


if __name__ == "__main__":
    main()
