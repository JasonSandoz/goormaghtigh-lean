"""Demo 2: Jacobian-vector products, many outputs (forward mode's niche).

f(x) = tanh(Ax+b) + 0.1*sin(Ax),  f: R^n -> R^m. One dual pass seeded with
direction v gives the exact JVP J*v for ALL m outputs at once; central FD
needs two function evaluations and has truncation/cancellation error.
Variants timed: NumPy-vectorised dual (val/der arrays), pure-Python Dual
objects (small sizes only -- it is slow), central FD, plain function eval.
Checked against the analytic Jacobian diag(sech^2(Ax+b)+0.1cos(Ax)) @ A.
"""
from __future__ import annotations

import numpy as np

from common import Dual, median_time, sin_dual, tanh_dual, us

SIZES = [(16, 16), (128, 64), (1024, 256), (4096, 512)]


def make(n, m, seed=0):
    rng = np.random.default_rng(seed)
    A = rng.standard_normal((m, n)) / np.sqrt(n)
    x = rng.standard_normal(n)
    b = rng.standard_normal(m) * 0.1
    v = rng.standard_normal(n)
    v /= np.linalg.norm(v)
    return A, x, b, v


def f_np(A, x, b):
    z = A @ x
    return np.tanh(z + b) + 0.1 * np.sin(z)


def jvp_dual_np(A, x, b, v):
    z, dz = A @ x, A @ v                      # dual pair (z, dz)
    t = np.tanh(z + b)
    val = t + 0.1 * np.sin(z)
    der = (1 - t ** 2) * dz + 0.1 * np.cos(z) * dz
    return val, der


def jvp_dual_python(A, x, b, v):
    xd = [Dual(float(x[j]), float(v[j])) for j in range(len(x))]
    out = []
    for i in range(A.shape[0]):
        z = Dual(0.0, 0.0)
        for j in range(A.shape[1]):
            z = z + float(A[i, j]) * xd[j]
        out.append((tanh_dual(z + float(b[i])) + 0.1 * sin_dual(z)).der)
    return np.array(out)


def run() -> dict:
    rows = []
    for n, m in SIZES:
        A, x, b, v = make(n, m)
        z = A @ x
        truth = ((1 - np.tanh(z + b) ** 2) + 0.1 * np.cos(z)) * (A @ v)
        reps = 51 if n <= 128 else 21
        t_eval, _ = median_time(lambda: f_np(A, x, b), reps)
        t_dual, (_, der) = median_time(lambda: jvp_dual_np(A, x, b, v), reps)
        h = 1e-6
        t_fd, fd = median_time(
            lambda: (f_np(A, x + h * v, b) - f_np(A, x - h * v, b)) / (2 * h), reps)
        row = {
            "n_inputs": n, "m_outputs": m, "timing_repeats": reps,
            "function_eval_us": us(t_eval),
            "dual_numpy_jvp_us": us(t_dual),
            "dual_numpy_max_abs_error": float(np.max(np.abs(der - truth))),
            "central_fd_jvp_us": us(t_fd), "central_fd_h": h,
            "central_fd_max_abs_error": float(np.max(np.abs(fd - truth))),
            "dual_over_eval_cost_ratio": t_dual / t_eval,
        }
        if n <= 128:  # pure-Python Dual objects: show the overhead honestly
            t_py, der_py = median_time(lambda: jvp_dual_python(A, x, b, v), repeats=3)
            row["dual_python_jvp_us"] = us(t_py)
            row["dual_python_timing_repeats"] = 3
            row["dual_python_max_abs_error"] = float(np.max(np.abs(der_py - truth)))
        assert row["dual_numpy_max_abs_error"] < 1e-12, row
        rows.append(row)
    return {"demo": "02_jvp_many_outputs", "rows": rows}


if __name__ == "__main__":
    for r in run()["rows"]:
        py = (f" | dual-python {r['dual_python_jvp_us']:.1f} us"
              if "dual_python_jvp_us" in r else "")
        print(f"n={r['n_inputs']:>5} m={r['m_outputs']:>4}: eval {r['function_eval_us']:.1f} us | "
              f"dual-numpy JVP {r['dual_numpy_jvp_us']:.1f} us err {r['dual_numpy_max_abs_error']:.1e} | "
              f"central-FD JVP {r['central_fd_jvp_us']:.1f} us err {r['central_fd_max_abs_error']:.1e}{py}")
