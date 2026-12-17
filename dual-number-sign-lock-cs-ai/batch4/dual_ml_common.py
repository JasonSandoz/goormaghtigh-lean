"""Shared helpers for Batch 4: dual numbers for ML gradients/optimization.

Imports Dual / HyperDual from the parent folder's dual_numbers.py
(forward-mode AD, eps^2 = 0; hyper-dual for exact second derivatives).
Adds only what the parent module lacks: sigmoid/log chain rules for
Dual and HyperDual, a median-timing helper, and JSON-friendly rounding.

Honesty note: dual numbers / forward-mode AD are classical (Clifford,
1873; Griewank & Walther). Nothing here is a new algorithm. The point
of Batch 4 is measured accuracy / iteration counts / wall time against
real baselines (finite differences, hand-coded backprop / analytic
gradients, grid search) on this machine.
"""
from __future__ import annotations

import math
import os
import statistics
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from dual_numbers import Dual, HyperDual, gradient, hessian  # noqa: E402,F401


def bench(fn, repeats=5, inner=1):
    """Median wall time per call (seconds), after one warmup call."""
    fn()
    times = []
    for _ in range(repeats):
        t0 = time.perf_counter()
        for _ in range(inner):
            fn()
        times.append((time.perf_counter() - t0) / inner)
    return statistics.median(times)


def sigmoid(z: float) -> float:
    if z >= 0:
        return 1.0 / (1.0 + math.exp(-z))
    e = math.exp(z)
    return e / (1.0 + e)


def sigmoid_dual(x: Dual) -> Dual:
    s = sigmoid(x.val)
    return Dual(s, x.der * s * (1.0 - s))


def log_dual_ext(x: Dual) -> Dual:
    return Dual(math.log(x.val), x.der / x.val)


def _chain_hyper(x: HyperDual, f, fp, fpp) -> HyperDual:
    # phi(x): d12 picks up phi'' * d1 * d2 -- the hyper-dual cross term.
    return HyperDual(
        f(x.val),
        x.d1 * fp(x.val),
        x.d2 * fp(x.val),
        x.d12 * fp(x.val) + x.d1 * x.d2 * fpp(x.val),
    )


def sigmoid_hyper(x: HyperDual) -> HyperDual:
    return _chain_hyper(
        x,
        sigmoid,
        lambda v: sigmoid(v) * (1.0 - sigmoid(v)),
        lambda v: sigmoid(v) * (1.0 - sigmoid(v)) * (1.0 - 2.0 * sigmoid(v)),
    )


def log_hyper(x: HyperDual) -> HyperDual:
    return _chain_hyper(x, math.log, lambda v: 1.0 / v, lambda v: -1.0 / v ** 2)


def softplus_hyper(x: HyperDual) -> HyperDual:
    """log(1 + exp(x)), stably, as a hyper-dual chain rule."""
    def f(v):
        return math.log1p(math.exp(-abs(v))) + max(v, 0.0)
    return _chain_hyper(x, f, sigmoid,
                        lambda v: sigmoid(v) * (1.0 - sigmoid(v)))


def softplus_dual(x: Dual) -> Dual:
    v = x.val
    return Dual(math.log1p(math.exp(-abs(v))) + max(v, 0.0),
                x.der * sigmoid(v))


def r6(x):
    """Round floats for JSON output without hiding tiny errors."""
    if isinstance(x, float):
        return float(f"{x:.6g}")
    return x
