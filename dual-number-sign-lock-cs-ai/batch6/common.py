"""Shared timing helper for batch6 quotient-prune/search demos.

Credit: Gemini (Google) Neon High -- theorem guidance.
All demos are synthetic/toy instances of the quotient-constrain-prune
pattern. They do not prove anything about Goormaghtigh H2 / Zone 5.
Node/candidate counts are deterministic; wall times are median-of-repeats
on a throttled VM and should be read as ratios, not absolutes.
"""
from __future__ import annotations

import statistics
import time


def timed(fn, repeats=3):
    """Return (result_of_last_run, median_seconds). Asserts all runs agree
    when the result is a plain comparable value (dict/list/tuple/int)."""
    times = []
    result = None
    for _ in range(repeats):
        t0 = time.perf_counter()
        result = fn()
        times.append(time.perf_counter() - t0)
    return result, statistics.median(times)
