"""Vectorised dual numbers for JVP / sensitivity work (batch 2).

A dual array is a pair (val, tan): val is a NumPy array, tan is the
tangent (directional derivative) with the same shape -- or, for
multi-directional seeding, tan has one extra trailing axis holding
k tangents at once.  Arithmetic is the eps^2=0 rule applied elementwise:

    (a + a' eps)(b + b' eps) = ab + (a'b + ab') eps
    f(a + a' eps)             = f(a) + a' f'(a) eps

This is forward-mode AD: one seeded pass gives an exact (to roundoff)
Jacobian-vector product J @ v, with no step size and no truncation error.
Dual numbers are classical (Clifford, 1873); nothing here is a new
algorithm.  No JAX/PyTorch on this machine, so baselines are finite
differences and hand-derived analytic formulas only.
"""
from __future__ import annotations

import time

import numpy as np


def median_time(fn, reps=7):
    """Median wall time (seconds) of fn() over reps, after one warm-up."""
    fn()
    ts = []
    for _ in range(reps):
        t0 = time.perf_counter()
        fn()
        ts.append(time.perf_counter() - t0)
    return float(np.median(ts))


# --- elementwise dual operations on (val, tan) pairs -----------------------
# tan may carry extra trailing direction axes; broadcasting handles it if
# val is expanded by the caller where needed (see expand_val).

def expand_val(val, tan):
    """Broadcast val to tan's shape (multi-directional seeding)."""
    if tan.ndim > val.ndim:
        val = np.broadcast_to(val[..., None], tan.shape)
    return val


def d_mul(a, b):
    av, at = a
    bv, bt = b
    return av * bv, at * expand_val(bv, at) + expand_val(av, bt) * bt


def d_add(a, b):
    return a[0] + b[0], a[1] + b[1]


def d_tanh(a):
    v = np.tanh(a[0])
    return v, a[1] * expand_val(1.0 - v * v, a[1])


def d_exp(a):
    v = np.exp(a[0])
    return v, a[1] * expand_val(v, a[1])


def d_sin(a):
    return np.sin(a[0]), a[1] * expand_val(np.cos(a[0]), a[1])


def d_cos(a):
    return np.cos(a[0]), -a[1] * expand_val(np.sin(a[0]), a[1])


def d_sigmoid(a):
    v = 1.0 / (1.0 + np.exp(-a[0]))
    return v, a[1] * expand_val(v * (1.0 - v), a[1])


def d_softmax_rows(a):
    """Softmax over the last axis of val; tangent via s*(t - <s,t>)."""
    v, t = a
    e = np.exp(v - v.max(axis=-1, keepdims=True))
    s = e / e.sum(axis=-1, keepdims=True)
    if t.ndim > v.ndim:  # multi-directional: t shape (..., L, k)
        dot = np.einsum("...i,...ik->...k", s, t)
        tan = s[..., None] * (t - dot[..., None, :])
    else:
        dot = np.sum(s * t, axis=-1, keepdims=True)
        tan = s * (t - dot)
    return s, tan


def rel_err(approx, exact):
    """||approx-exact|| / max(1, ||exact||)."""
    approx = np.asarray(approx, dtype=float)
    exact = np.asarray(exact, dtype=float)
    return float(np.linalg.norm(approx - exact) / max(1.0, np.linalg.norm(exact)))
