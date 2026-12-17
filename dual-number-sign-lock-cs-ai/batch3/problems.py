"""Shared test problems with analytic gradient/Hessian (ground truth).

Every hyper-dual number in this batch is checked against these closed
forms, never against another numerical method alone.
"""
from __future__ import annotations

import numpy as np

from hyperdual import HyperDual, exp_h, log_h, sigmoid_h, sin_h  # noqa: F401


# ---------------------------------------------------------- Rosenbrock
def rosenbrock_h(xs):
    """f(xs) for a list of HyperDual (also works for floats)."""
    total = xs[0] * 0.0
    for i in range(len(xs) - 1):
        total = total + 100.0 * (xs[i + 1] - xs[i] ** 2) ** 2 + (1.0 - xs[i]) ** 2
    return total


def rosenbrock(x):
    x = np.asarray(x, dtype=float)
    return float(np.sum(100.0 * (x[1:] - x[:-1] ** 2) ** 2 + (1.0 - x[:-1]) ** 2))


def rosenbrock_grad(x):
    x = np.asarray(x, dtype=float)
    g = np.zeros_like(x)
    d = x[1:] - x[:-1] ** 2
    g[:-1] += -400.0 * x[:-1] * d - 2.0 * (1.0 - x[:-1])
    g[1:] += 200.0 * d
    return g


def rosenbrock_hess(x):
    x = np.asarray(x, dtype=float)
    n = len(x)
    H = np.zeros((n, n))
    for i in range(n - 1):
        H[i, i] += 1200.0 * x[i] ** 2 - 400.0 * x[i + 1] + 2.0
        H[i, i + 1] += -400.0 * x[i]
        H[i + 1, i] += -400.0 * x[i]
        H[i + 1, i + 1] += 200.0
    return H


# ------------------------------------------- ill-conditioned quadratic
def make_quadratic(n=20, kappa=1000.0, seed=0):
    """f(x) = 1/2 (x-x*)^T Q diag(lam) Q^T (x-x*), lam log-spaced 1..kappa."""
    rng = np.random.default_rng(seed)
    Q, _ = np.linalg.qr(rng.standard_normal((n, n)))
    lam = np.logspace(0, np.log10(kappa), n)
    A = (Q * lam) @ Q.T
    A = 0.5 * (A + A.T)
    x_star = rng.standard_normal(n)

    A_list = A.tolist()          # Python floats: np.float64 * HyperDual
    xs_list = x_star.tolist()    # would hit NumPy's slow object-ufunc path

    def f_h(xs):
        d = [xs[i] - xs_list[i] for i in range(n)]
        total = xs[0] * 0.0
        for i in range(n):
            row = xs[0] * 0.0
            for j in range(n):
                row = row + A_list[i][j] * d[j]
            total = total + d[i] * row
        return 0.5 * total

    def f(x):
        d = np.asarray(x) - x_star
        return 0.5 * float(d @ A @ d)

    def grad(x):
        return A @ (np.asarray(x) - x_star)

    return f_h, f, grad, A, x_star


# ------------------------------------------------- logistic regression
def make_logistic(n_samples=200, d=10, seed=0, l2=1.0, scale=None):
    """Synthetic logistic regression; returns data + analytic derivatives.

    Loss = mean BCE + (l2 / (2N)) ||w||^2  (bias is last coord, unpenalised
    only if caller passes l2 accordingly -- here all coords penalised,
    stated plainly so Hessian ground truth matches).
    """
    rng = np.random.default_rng(seed)
    X = rng.standard_normal((n_samples, d))
    if scale is not None:
        X = X * np.asarray(scale)
    w_true = rng.standard_normal(d)
    logits = X @ w_true + 0.3
    p = 1.0 / (1.0 + np.exp(-logits))
    y = (rng.random(n_samples) < p).astype(float)
    Xa = np.hstack([X, np.ones((n_samples, 1))])  # bias column
    m = d + 1

    Xa_list = Xa.tolist()  # Python floats, see make_quadratic note
    y_list = y.tolist()

    def f_h(ws):
        total = ws[0] * 0.0
        for s in range(n_samples):
            z = ws[-1]
            row = Xa_list[s]
            for j in range(d):
                z = z + row[j] * ws[j]
            # BCE via log(1+exp(z)) - y z, stable branch on value
            if z.val >= 0:
                total = total + z + log_h(1.0 + exp_h(-z)) - y_list[s] * z
            else:
                total = total + log_h(1.0 + exp_h(z)) - y_list[s] * z
        reg = ws[0] * 0.0
        for j in range(m):
            reg = reg + ws[j] ** 2
        return total / n_samples + (l2 / (2.0 * n_samples)) * reg

    def f(w):
        z = Xa @ np.asarray(w)
        bce = np.mean(np.logaddexp(0.0, z) - y * z)
        return float(bce + (l2 / (2.0 * n_samples)) * np.dot(w, w))

    def grad(w):
        w = np.asarray(w, dtype=float)
        z = Xa @ w
        p_hat = 1.0 / (1.0 + np.exp(-z))
        return Xa.T @ (p_hat - y) / n_samples + (l2 / n_samples) * w

    def hess(w):
        w = np.asarray(w, dtype=float)
        z = Xa @ w
        p_hat = 1.0 / (1.0 + np.exp(-z))
        s = p_hat * (1.0 - p_hat) / n_samples
        return (Xa.T * s) @ Xa + (l2 / n_samples) * np.eye(m)

    return {"X": Xa, "y": y, "w_true": np.append(w_true, 0.3),
            "f_h": f_h, "f": f, "grad": grad, "hess": hess, "m": m,
            "n": n_samples, "l2": l2}


def fd_hessian(f, x, h):
    """Central finite-difference Hessian from function values only."""
    x = np.asarray(x, dtype=float)
    n = len(x)
    H = np.zeros((n, n))
    f0 = f(x)
    for i in range(n):
        ei = np.zeros(n); ei[i] = h
        H[i, i] = (f(x + ei) - 2.0 * f0 + f(x - ei)) / h ** 2
        for j in range(i + 1, n):
            ej = np.zeros(n); ej[j] = h
            H[i, j] = H[j, i] = (
                f(x + ei + ej) - f(x + ei - ej)
                - f(x - ei + ej) + f(x - ei - ej)) / (4.0 * h ** 2)
    return H


def median_time(fn, repeats=5):
    """Median wall time (s) of fn() over repeats; returns (median, result)."""
    import time
    times, result = [], None
    for _ in range(repeats):
        t0 = time.perf_counter()
        result = fn()
        times.append(time.perf_counter() - t0)
    return float(np.median(times)), result
