"""Demo 3: full-gradient scaling -- where forward mode loses.

Rosenbrock gradient (1 output, n inputs) four ways:
  * dual_python          n seeded passes over Dual objects, O(n^2) Python ops
  * dual_numpy_batched   all n directions at once: der is an (n x n) matrix
  * forward_fd_batched   n perturbed rows evaluated as one NumPy batch
  * analytic_reverse     hand-coded gradient, one O(n) pass (reverse-mode shape)
This is the ML-training regime (many parameters, one loss): reverse mode
wins by orders of magnitude; dual buys exactness, not gradient speed.
Checked against the analytic gradient (itself the reverse baseline, so its
error is 0 by construction -- the others are measured against it).
"""
from __future__ import annotations

import numpy as np

from common import Dual, median_time, us

SIZES = [2, 8, 32, 128, 512]


def rosenbrock_dual(xs):
    total = Dual(0.0, 0.0)
    for i in range(len(xs) - 1):
        total = total + 100 * (xs[i + 1] - xs[i] ** 2) ** 2 + (1 - xs[i]) ** 2
    return total


def grad_dual_python(x):
    return np.array([
        rosenbrock_dual([Dual(float(x[j]), 1.0 if j == i else 0.0)
                         for j in range(len(x))]).der
        for i in range(len(x))])


def grad_dual_numpy_batched(x):
    n = len(x)
    der = np.eye(n)                            # seed every direction at once
    d = x[1:] - x[:-1] ** 2                    # (n-1,) values
    dd = der[1:] - 2 * x[:-1, None] * der[:-1]  # (n-1, n) derivatives
    grad = np.sum(200 * d[:, None] * dd, axis=0) \
        + np.sum(-2 * (1 - x[:-1])[:, None] * der[:-1], axis=0)
    return grad


def rosenbrock_rows(X):  # X: (batch, n) -> (batch,)
    return np.sum(100 * (X[:, 1:] - X[:, :-1] ** 2) ** 2
                  + (1 - X[:, :-1]) ** 2, axis=1)


def grad_fd_batched(x, h=1e-6):
    X = np.tile(x, (len(x) + 1, 1))
    X[1:] += h * np.eye(len(x))
    vals = rosenbrock_rows(X)
    return (vals[1:] - vals[0]) / h


def grad_analytic(x):
    g = np.zeros_like(x)
    d = x[1:] - x[:-1] ** 2
    g[:-1] += -400 * x[:-1] * d - 2 * (1 - x[:-1])
    g[1:] += 200 * d
    return g


def run() -> dict:
    rows = []
    for n in SIZES:
        x = np.linspace(-0.9, 1.1, n)
        truth = grad_analytic(x)
        # Repeat counts shrink as cost grows; recorded per row, not hidden.
        # Pure-Python dual at n=512 is omitted to bound runtime (one pass set
        # measured >20 s under this VM's CPU throttling in a trial run; the
        # parent folder's benchmark.py reports n=512 for its variant).
        reps_py = 11 if n <= 8 else (3 if n == 32 else 1)
        reps_np = 51 if n <= 128 else 21
        if n <= 128:
            t_py, g_py = median_time(lambda: grad_dual_python(x), reps_py)
        else:
            t_py, g_py = None, None
        t_dn, g_dn = median_time(lambda: grad_dual_numpy_batched(x), reps_np)
        t_fd, g_fd = median_time(lambda: grad_fd_batched(x), reps_np)
        t_an, _ = median_time(lambda: grad_analytic(x), reps_np, inner=20)
        row = {
            "n_inputs": n,
            "dual_python_us": us(t_py) if t_py is not None else None,
            "dual_python_repeats": reps_py if t_py is not None else 0,
            "dual_python_note": None if t_py is not None else
                "omitted at n=512 to bound runtime under CPU throttling",
            "dual_python_max_abs_error":
                float(np.max(np.abs(g_py - truth))) if g_py is not None else None,
            "dual_numpy_batched_us": us(t_dn), "dual_numpy_repeats": reps_np,
            "dual_numpy_max_abs_error": float(np.max(np.abs(g_dn - truth))),
            "forward_fd_batched_us": us(t_fd), "forward_fd_h": 1e-6,
            "forward_fd_max_abs_error": float(np.max(np.abs(g_fd - truth))),
            "analytic_reverse_us": us(t_an),
        }
        assert row["dual_numpy_max_abs_error"] < 1e-9, row
        rows.append(row)
    return {"demo": "03_gradient_scaling", "rows": rows}


if __name__ == "__main__":
    for r in run()["rows"]:
        py = (f"{r['dual_python_us']:>12.1f} us (x{r['dual_python_repeats']}) "
              f"err {r['dual_python_max_abs_error']:.1e}"
              if r["dual_python_us"] is not None else "omitted (runtime bound)")
        print(f"n={r['n_inputs']:>4}: dual-python {py} | "
              f"dual-numpy {r['dual_numpy_batched_us']:>9.1f} us err {r['dual_numpy_max_abs_error']:.1e} | "
              f"FD {r['forward_fd_batched_us']:>9.1f} us err {r['forward_fd_max_abs_error']:.1e} | "
              f"analytic-reverse {r['analytic_reverse_us']:.1f} us")
