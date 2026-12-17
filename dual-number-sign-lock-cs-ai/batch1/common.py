"""Shared helpers for batch1 dual-number AD demos/benchmarks.

Imports the parent folder's dual_numbers.py (Dual / HyperDual) rather than
copying it. Timing is median-of-repeats with a warmup call; repeat counts
are recorded in every result so single-run timings are never disguised
as medians of many.

Clock choice (measured, not assumed): this VM is CPU-throttled and
wall-clock (perf_counter) timings varied several-fold between repeats and
even inverted size ordering (FD Hessian n=8 slower than n=16). CPU time
(time.process_time) was stable to a few percent and gave clean scaling,
so all per-call times below are median CPU time. process_time sums all
threads; total wall time of run_all is reported separately.
"""
from __future__ import annotations

import statistics
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from dual_numbers import (  # noqa: E402,F401
    Dual, HyperDual, cos_dual, exp_dual, gradient, hessian, jvp,
    log_dual, sin_dual, sqrt_dual, tanh_dual,
)


def median_time(fn, repeats: int, inner: int = 1):
    """Return (median seconds per call, last result).

    `inner` loops fn inside one timed sample (for sub-microsecond calls).
    """
    result = fn()  # warmup, also proves fn runs
    samples = []
    for _ in range(repeats):
        t0 = time.process_time()
        for _ in range(inner):
            result = fn()
        samples.append((time.process_time() - t0) / inner)
    return statistics.median(samples), result


def us(seconds: float) -> float:
    return seconds * 1e6
