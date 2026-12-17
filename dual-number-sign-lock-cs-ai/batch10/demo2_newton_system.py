"""Demo 2: multivariate Newton -- Jacobian by dual seeding vs FD vs analytic.

Forward-mode dual numbers give one Jacobian *column* per seeded pass,
so an n x n Jacobian costs n dual evaluations of F.  Forward FD costs
n+1 float evaluations (one base + n perturbed) but each column carries
O(h) truncation + cancellation error.  A hand-coded analytic Jacobian
is one cheap pass -- when someone has derived and debugged it.

System (chain, solution x_i = 1 for all i by construction):
    F_i(x) = x_i + 0.3*sin(x_{i+1}) - (1 + 0.3*sin(1)),  i < n-1
    F_{n-1}(x) = x_{n-1}^2 - 1
Jacobian is almost bidiagonal; we still solve dense (Gaussian
elimination) so the linear algebra cost is shared by all methods and
the comparison isolates Jacobian construction.  That also means: as n
grows, the O(n^3) dense solve swamps Jacobian cost for every method --
measured below.  (A sparse solver would change the balance; not
claimed here.)
"""
from __future__ import annotations

import math
import statistics
import time

from common import Dual, median_time, sin_any, solve_linear

C = 1.0 + 0.3 * math.sin(1.0)


def make_F(n):
    def F(xs):
        out = []
        for i in range(n - 1):
            out.append(xs[i] + 0.3 * sin_any(xs[i + 1]) - C)
        out.append(xs[n - 1] ** 2 - 1.0)
        return out
    return F


def jac_dual(F, xs):
    n = len(xs)
    cols = []
    for j in range(n):
        seeded = [Dual(v, 1.0 if k == j else 0.0) for k, v in enumerate(xs)]
        cols.append([y.der for y in F(seeded)])
    return [[cols[j][i] for j in range(n)] for i in range(n)]


def jac_fd(F, xs, h=1e-6):
    n = len(xs)
    base = F(xs)
    cols = []
    for j in range(n):
        xp = list(xs)
        xp[j] += h
        fp_ = F(xp)
        cols.append([(fp_[i] - base[i]) / h for i in range(n)])
    return [[cols[j][i] for j in range(n)] for i in range(n)]


def jac_analytic(xs):
    n = len(xs)
    J = [[0.0] * n for _ in range(n)]
    for i in range(n - 1):
        J[i][i] = 1.0
        J[i][i + 1] = 0.3 * math.cos(xs[i + 1])
    J[n - 1][n - 1] = 2.0 * xs[n - 1]
    return J


def newton_system(n, method, x0=None, tol=1e-14, maxit=50):
    F = make_F(n)
    # x0 = 0 would make the last Jacobian row exactly zero (2*x_{n-1});
    # Newton cannot start at a singular Jacobian -- for any method.
    xs = list(x0) if x0 is not None else [0.5] * n
    evals = 0
    for it in range(1, maxit + 1):
        fx = F(xs)
        evals += 1
        if method == "dual":
            J = jac_dual(F, xs)
            evals += n  # dual passes
        elif method == "fd":
            J = jac_fd(F, xs)
            evals += n + 1
        elif method == "analytic":
            J = jac_analytic(xs)
        else:
            raise ValueError(method)
        step = solve_linear(J, fx)
        xs = [x - s for x, s in zip(xs, step)]
        if max(abs(s) for s in step) < tol:
            return {"x": xs, "iterations": it, "evals": evals,
                    "residual": max(abs(v) for v in F(xs)),
                    "error": max(abs(x - 1.0) for x in xs)}
    raise RuntimeError("no convergence")


def run():
    rows = []
    for n in (2, 4, 8, 16):
        for method in ("dual", "fd", "analytic"):
            r = newton_system(n, method)
            # Jacobian accuracy at a generic point, vs analytic truth.
            probe = [0.3 + 0.1 * i for i in range(n)]
            F = make_F(n)
            J_true = jac_analytic(probe)
            J = {"dual": lambda: jac_dual(F, probe),
                 "fd": lambda: jac_fd(F, probe),
                 "analytic": lambda: jac_analytic(probe)}[method]()
            jac_err = max(abs(J[i][j] - J_true[i][j])
                          for i in range(n) for j in range(n))
            rows.append({"n": n, "method": method,
                         "iterations": r["iterations"], "evals": r["evals"],
                         "error": r["error"], "residual": r["residual"],
                         "jac_error": jac_err, "solve_us": None})
    # Interleaved timing: rotate method order each batch so that
    # time-varying CPU contention on this shared/throttled VM hits all
    # methods roughly equally instead of whichever runs during a spike.
    methods = ("dual", "fd", "analytic")
    for n in (2, 4, 8, 16):
        inner = {2: 50, 4: 20, 8: 10, 16: 3}[n]
        samples = {m: [] for m in methods}
        for rep in range(9):
            order = methods[rep % 3:] + methods[:rep % 3]
            for m in order:
                t0 = time.perf_counter()
                for _ in range(inner):
                    newton_system(n, m)
                samples[m].append((time.perf_counter() - t0) / inner)
        for row in rows:
            if row["n"] == n:
                row["solve_us"] = statistics.median(
                    samples[row["method"]]) * 1e6
    return {"rows": rows}


def main():
    res = run()
    print("== Demo 2: multivariate Newton, Jacobian by dual seeding ==")
    print(f"{'n':>4}{'method':<10}{'iters':>6}{'evals':>7}{'error':>11}"
          f"{'jac_err':>11}{'us/solve':>11}")
    for r in res["rows"]:
        print(f"{r['n']:>4}{r['method']:<10}{r['iterations']:>6}"
              f"{r['evals']:>7}{r['error']:>11.2e}{r['jac_error']:>11.2e}"
              f"{r['solve_us']:>11.1f}")
    print("\nNote: dense O(n^3) solve is shared and grows to dominate "
          "every method.\nDual Jacobian error is roundoff-only; FD "
          "Jacobian error is 1e-6 (h=1e-6, from the x^2 row) yet\nNewton still "
          "converges -- the fixed point is unaffected, only the path.")
    return res


if __name__ == "__main__":
    main()
