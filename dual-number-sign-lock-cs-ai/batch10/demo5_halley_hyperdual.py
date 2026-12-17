"""Demo 5: Halley (cubic) vs Newton (quadratic) -- hyper-dual second derivative.

Halley's method uses f, f', f'':
    x <- x - 2 f f' / (2 f'^2 - f f'')
and converges cubically near a simple root (Newton: quadratically).
A hyper-dual evaluation f(HyperDual(x,1,1,0)) returns (f, f', f'') in
one pass, exactly.  Alternatives: Newton with dual f'; Halley with FD
f' and f'' (extra evaluations, cancellation-prone second difference);
Newton with analytic f'.

Question measured: does cubic convergence actually save anything?
Fewer iterations, but each hyper-dual pass costs more arithmetic than a
dual pass, and at machine-precision tolerance Newton often needs only
one extra iteration -- the cubic advantage is capped by the tolerance
floor.  Where f itself is expensive (a simulation), saving whole
evaluations matters more than arithmetic overhead; where f is cheap
(here), it may not.  Both regimes are reported: iteration/evaluation
counts (regime-independent) and Python wall time (cheap-f regime).
"""
from __future__ import annotations

import math

from common import (Dual, HyperDual, exp_any, exp_hyper,
                    median_time, sin_any, sin_hyper)

# f must run on float, Dual and HyperDual.  HyperDual in the parent
# module supports +,-,*,integer powers, exp_hyper, sin_hyper.
def _exp(x):
    if isinstance(x, HyperDual):
        return exp_hyper(x)
    return exp_any(x)


def _sin(x):
    if isinstance(x, HyperDual):
        return sin_hyper(x)
    return sin_any(x)



PROBLEMS = [
    ("x^3-2x-5", lambda x: x ** 3 - 2 * x - 5,
     lambda x: 3 * x ** 2 - 2, 2.0, 2.0945514815423265),
    ("sin(x)-x/2", lambda x: _sin(x) - x * 0.5,
     lambda x: math.cos(x) - 0.5, 2.0, 1.895494267033981),
    ("exp(x)-3x", lambda x: _exp(x) - 3 * x,
     lambda x: math.exp(x) - 3.0, 0.5, 0.6190612867359451),
    ("x^2-2", lambda x: x ** 2 - 2,
     lambda x: 2 * x, 1.0, math.sqrt(2.0)),
    # Far start: cubic vs quadratic before the asymptotic regime.
    ("x^3-2x-5 far", lambda x: x ** 3 - 2 * x - 5,
     lambda x: 3 * x ** 2 - 2, 5.0, 2.0945514815423265),
]

TOL = 1e-15
MAXIT = 60


def solve(f, fp, x0, method, h=1e-5):
    x = x0
    evals = 0          # float f evaluations
    dual_evals = 0     # dual passes (f,f')
    hyper_evals = 0    # hyper-dual passes (f,f',f'')
    errors = []
    for it in range(1, MAXIT + 1):
        if method == "newton_dual":
            y = f(Dual(x, 1.0))
            dual_evals += 1
            step = y.val / y.der
        elif method == "halley_hyper":
            y = f(HyperDual(x, 1.0, 1.0, 0.0))
            hyper_evals += 1
            fv, d1, d2 = y.val, y.d1, y.d12
            step = 2 * fv * d1 / (2 * d1 ** 2 - fv * d2)
        elif method == "halley_fd":
            fv, fph, fmh = f(x), f(x + h), f(x - h)
            fp_ = (fph - fmh) / (2 * h)
            fpp = (fph - 2 * fv + fmh) / h ** 2
            evals += 3  # f(x-h), f(x), f(x+h), reused for f' and f''
            step = 2 * fv * fp_ / (2 * fp_ ** 2 - fv * fpp)
        elif method == "newton_analytic":
            step = f(x) / fp(x)
            evals += 2
        else:
            raise ValueError(method)
        x = x - step
        errors.append(x)
        if abs(step) < TOL:
            return {"root": x, "iterations": it, "evals": evals,
                    "dual_evals": dual_evals, "hyper_evals": hyper_evals,
                    "iterates": errors}
    raise RuntimeError("no convergence")


METHODS = ["newton_dual", "halley_hyper", "halley_fd", "newton_analytic"]


def run():
    rows = []
    for name, f, fp, x0, root in PROBLEMS:
        for method in METHODS:
            r = solve(f, fp, x0, method)
            rows.append({"problem": name, "method": method,
                         "iterations": r["iterations"],
                         "evals": r["evals"],
                         "dual_evals": r["dual_evals"],
                         "hyper_evals": r["hyper_evals"],
                         "error": abs(r["root"] - root)})
    timing = {}
    for method in METHODS:
        def suite(method=method):
            return [solve(f, fp, x0, method)["root"]
                    for _, f, fp, x0, _ in PROBLEMS]
        t, _ = median_time(suite, repeats=7, inner=200)
        timing[method] = t / len(PROBLEMS) * 1e6
    # Convergence order check on x^2-2 from x0=1: error ratios.
    name, f, fp, x0, root = PROBLEMS[3]
    order = {}
    for method in ("newton_dual", "halley_hyper"):
        r = solve(f, fp, x0, method)
        errs = [abs(v - root) for v in r["iterates"]]
        order[method] = errs
    summary = {}
    for method in METHODS:
        rs = [r for r in rows if r["method"] == method]
        summary[method] = {
            "total_iterations": sum(r["iterations"] for r in rs),
            "max_error": max(r["error"] for r in rs),
            "per_solve_us": timing[method]}
    return {"rows": rows, "summary": summary,
            "error_sequence_x2minus2": order}


def main():
    res = run()
    print("== Demo 5: Halley (hyper-dual f,f',f'') vs Newton (dual f,f') ==")
    print(f"{'problem':<16}{'method':<16}{'iters':>6}{'passes':>8}"
          f"{'error':>12}")
    for r in res["rows"]:
        passes = r["evals"] + r["dual_evals"] + r["hyper_evals"]
        print(f"{r['problem']:<16}{r['method']:<16}{r['iterations']:>6}"
              f"{passes:>8}{r['error']:>12.2e}")
    print("\nsummary (5 problems):")
    for m, s in res["summary"].items():
        print(f"  {m:<16} total iters {s['total_iterations']:>3}  "
              f"max err {s['max_error']:.2e}  {s['per_solve_us']:.1f} us/solve")
    print("\nerror sequence, x^2-2 from x0=1 (quadratic vs cubic):")
    for m, errs in res["error_sequence_x2minus2"].items():
        print(f"  {m:<14} " + "  ".join(f"{e:.2e}" for e in errs))
    print("\nHonest read: Halley saves iterations, but at 1e-15 tolerance "
          "the saving is\nsmall in absolute terms and a hyper-dual pass "
          "costs more than a dual pass.\nIt wins when f is expensive "
          "and f'' comes nearly free via AD; for cheap f\nin Python, "
          "Newton+dual (or analytic) is hard to beat on wall time.")
    return res


if __name__ == "__main__":
    main()
