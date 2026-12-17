"""Shared helpers for batch7: physics / ODE sensitivity with dual numbers.

Dual numbers (eps^2=0) seeded on a parameter or initial condition and pushed
through an RK4 integrator give the *exact* derivative of the discretised
trajectory map (forward-mode AD). That is not the same as the exact derivative
of the continuous ODE: RK4 truncation error remains, and every demo reports
both errors separately where an analytic / variational reference exists.

Credit: Gemini (Google) Neon High -- theorem guidance (parent folder).
Dual numbers are classical (Clifford, 1873); forward-mode AD through ODE
solvers is standard scientific computing, not a new algorithm.
"""
from __future__ import annotations

import math
import os
import statistics
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from dual_numbers import Dual, sin_dual, cos_dual  # noqa: E402


def dsin(x):
    return sin_dual(x) if isinstance(x, Dual) else math.sin(x)


def dcos(x):
    return cos_dual(x) if isinstance(x, Dual) else math.cos(x)


def rk4(f, y, t0, t1, dt):
    """Classic RK4. y: list of float or Dual; f(t, y) -> list, same type.

    Works unchanged for float and Dual states because Dual overloads
    arithmetic -- that overloading *is* the sensitivity propagation.
    Returns (final_state, trajectory) with trajectory = [(t, state), ...]
    including both endpoints.
    """
    n = int(round((t1 - t0) / dt))
    assert n >= 1 and abs(t0 + n * dt - t1) < 1e-9, (t0, t1, dt)
    traj = [(t0, list(y))]
    t = t0
    for _ in range(n):
        k1 = f(t, y)
        k2 = f(t + dt / 2, [yi + dt / 2 * ki for yi, ki in zip(y, k1)])
        k3 = f(t + dt / 2, [yi + dt / 2 * ki for yi, ki in zip(y, k2)])
        k4 = f(t + dt, [yi + dt * ki for yi, ki in zip(y, k3)])
        y = [yi + dt / 6 * (a + 2 * b + 2 * c + d)
             for yi, a, b, c, d in zip(y, k1, k2, k3, k4)]
        t += dt
        traj.append((t, list(y)))
    return y, traj


def central_fd(g, x, h):
    """Central finite difference of scalar g at x."""
    return (g(x + h) - g(x - h)) / (2 * h)


def forward_fd(g, x, h):
    return (g(x + h) - g(x)) / h


def median_time(fn, reps):
    """Median process-CPU time (seconds) of fn() over reps calls.

    CPU time, not wall time: this VM runs many agents concurrently and wall
    medians were inflated several-fold with run-to-run ratio swings
    (observed dual/float 37x-88x wall vs ~5-10x CPU). Returns (t, last).
    """
    times, out = [], None
    for _ in range(reps):
        s = time.process_time()
        out = fn()
        times.append(time.process_time() - s)
    return statistics.median(times), out
