"""Shared helpers for batch10 dual-number root-finding demos.

Pure Python 3, no dependencies.  Reuses the parent folder's Dual /
HyperDual implementation (../dual_numbers.py) rather than redefining it,
so these demos exercise exactly the code the earlier demos verified.

Credit: Gemini (Google) Neon High -- theorem guidance.
Dual numbers are classical (Clifford, 1873); Newton, Halley, interval
Newton and implicit differentiation are all classical too.  Nothing here
is a new algorithm; the point is measured, honest comparison.
"""
from __future__ import annotations

import math
import os
import statistics
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from dual_numbers import (  # noqa: E402,F401
    Dual, HyperDual, cos_dual, exp_dual, exp_hyper, log_dual,
    sin_dual, sin_hyper, sqrt_dual, tanh_dual,
)


# Polymorphic elementary functions: same source code runs on float
# (plain evaluation) and on Dual (value + exact derivative).
def sin_any(x):
    return sin_dual(x) if isinstance(x, Dual) else math.sin(x)


def cos_any(x):
    return cos_dual(x) if isinstance(x, Dual) else math.cos(x)


def exp_any(x):
    return exp_dual(x) if isinstance(x, Dual) else math.exp(x)


def tanh_any(x):
    return tanh_dual(x) if isinstance(x, Dual) else math.tanh(x)


def solve_linear(A, b):
    """Dense Gaussian elimination with partial pivoting. A: list of rows."""
    n = len(b)
    M = [list(A[i]) + [b[i]] for i in range(n)]
    for col in range(n):
        piv = max(range(col, n), key=lambda r: abs(M[r][col]))
        if abs(M[piv][col]) < 1e-300:
            raise ZeroDivisionError("singular matrix")
        M[col], M[piv] = M[piv], M[col]
        for r in range(col + 1, n):
            factor = M[r][col] / M[col][col]
            for c in range(col, n + 1):
                M[r][c] -= factor * M[col][c]
    x = [0.0] * n
    for i in range(n - 1, -1, -1):
        s = M[i][n] - sum(M[i][j] * x[j] for j in range(i + 1, n))
        x[i] = s / M[i][i]
    return x


def median_time(fn, repeats=7, inner=1):
    """Median wall time (seconds) of one fn() call.

    fn is called `inner` times per timed batch; the batch time is divided
    by `inner`.  Median over `repeats` batches (robust to scheduler noise
    on this throttled VM).  Returns (median_seconds, last_result).
    """
    times = []
    result = None
    for _ in range(repeats):
        t0 = time.perf_counter()
        for _ in range(inner):
            result = fn()
        times.append((time.perf_counter() - t0) / inner)
    return statistics.median(times), result


def fmt(x, spec=".3e"):
    return format(x, spec)
