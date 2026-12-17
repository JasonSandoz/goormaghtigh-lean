"""Demo 5: dual numbers as an AI gradient checker + training-gradient cost.

Small MLP (8 -> 16 tanh -> 1), 161 parameters, batch 32, MSE + L2.
  * Correct hand-written backprop vs dual-number gradient: must agree to
    roundoff -- that agreement is the gradient check.
  * Buggy backprop (tanh derivative omitted, a classic mistake): the dual
    check exposes it with a large discrepancy, no step-size ambiguity.
  * Forward FD gradient: close but with an error floor; a bug smaller than
    that floor could hide in an FD check, not in a dual check.
  * Cost per gradient and 60 steps of full-batch GD under each gradient
    source (reverse / FD / dual-NumPy): dual is exact but O(#params) passes.
Data and init are seeded/deterministic; target is a fixed nonlinear function.
"""
from __future__ import annotations

import numpy as np

from common import median_time, us

D_IN, D_HID, BATCH, L2 = 8, 16, 32, 1e-3
SHAPES = [(D_HID, D_IN), (D_HID,), (D_HID,), (1,)]  # W1, b1, w2, b2
N_PARAMS = sum(int(np.prod(s)) for s in SHAPES)


def make_data(seed=0):
    rng = np.random.default_rng(seed)
    X = rng.standard_normal((BATCH, D_IN))
    y = np.sin(X[:, 0] + 0.5 * X[:, 1] ** 2) + 0.3 * X[:, 2] - 0.2 * X[:, 3] * X[:, 4]
    return X, y


def init_params(seed=1):
    rng = np.random.default_rng(seed)
    W1 = rng.standard_normal(SHAPES[0]) / np.sqrt(D_IN)
    return [W1, np.zeros(D_HID), rng.standard_normal(D_HID) / np.sqrt(D_HID),
            np.zeros(1)]


def unpack(theta):
    out, k = [], 0
    for s in SHAPES:
        size = int(np.prod(s))
        out.append(theta[k:k + size].reshape(s))
        k += size
    return out


def pack(params):
    return np.concatenate([p.ravel() for p in params])


def loss(theta, X, y):
    W1, b1, w2, b2 = unpack(theta)
    pred = np.tanh(X @ W1.T + b1) @ w2 + b2[0]
    return float(np.mean((pred - y) ** 2) + L2 * np.sum(theta**2))


def grad_reverse(theta, X, y, buggy=False):
    W1, b1, w2, b2 = unpack(theta)
    H = np.tanh(X @ W1.T + b1)                       # (batch, hid)
    pred = H @ w2 + b2[0]
    dpred = 2 * (pred - y) / len(y)
    gw2 = H.T @ dpred
    dH = np.outer(dpred, w2)
    if not buggy:
        dH = dH * (1 - H**2)                          # tanh' -- omitted if buggy
    gW1 = dH.T @ X
    return pack([gW1, dH.sum(axis=0), gw2, np.array([dpred.sum()])]) + 2 * L2 * theta


def grad_dual_numpy(theta, X, y):
    """One seeded forward pass per parameter, derivatives as NumPy arrays."""
    W1, b1, w2, b2 = unpack(theta)
    Z = X @ W1.T + b1
    H = np.tanh(Z)
    pred = H @ w2 + b2[0]
    grad = np.empty_like(theta)
    offsets = np.cumsum([0] + [int(np.prod(s)) for s in SHAPES])
    for p in range(len(theta)):
        # Seed derivative of parameter p, propagate (val, der) pairs.
        dW1 = np.zeros_like(W1); db1 = np.zeros_like(b1)
        dw2 = np.zeros_like(w2); db2 = 0.0
        if p < offsets[1]:
            dW1.ravel()[p] = 1.0
        elif p < offsets[2]:
            db1[p - offsets[1]] = 1.0
        elif p < offsets[3]:
            dw2[p - offsets[2]] = 1.0
        else:
            db2 = 1.0
        dH = (1 - H**2) * (X @ dW1.T + db1)
        dpred = dH @ w2 + H @ dw2 + db2
        grad[p] = np.mean(2 * (pred - y) * dpred) + 2 * L2 * theta[p]
    return grad


def grad_fd(theta, X, y, h=1e-6):
    base = loss(theta, X, y)
    g = np.empty_like(theta)
    for p in range(len(theta)):
        t = theta.copy(); t[p] += h
        g[p] = (loss(t, X, y) - base) / h
    return g


def train(grad_fn, theta0, X, y, steps=60, lr=0.5):
    theta = theta0.copy()
    for _ in range(steps):
        theta = theta - lr * grad_fn(theta, X, y)
    return loss(theta, X, y)


def run() -> dict:
    X, y = make_data()
    theta = pack(init_params())
    g_rev = grad_reverse(theta, X, y)
    g_bug = grad_reverse(theta, X, y, buggy=True)
    g_dual = grad_dual_numpy(theta, X, y)
    g_fd = grad_fd(theta, X, y)

    def rel(a, b):
        return float(np.max(np.abs(a - b)) / max(1.0, np.max(np.abs(b))))

    t_rev, _ = median_time(lambda: grad_reverse(theta, X, y), 51, inner=20)
    t_dual, _ = median_time(lambda: grad_dual_numpy(theta, X, y), 11)
    t_fd, _ = median_time(lambda: grad_fd(theta, X, y), 11)

    loss0 = loss(theta, X, y)
    train_rows = {}
    for name, fn in [("reverse", grad_reverse), ("forward_fd", grad_fd),
                     ("dual_numpy", grad_dual_numpy)]:
        t_train, final = median_time(lambda fn=fn: train(fn, theta, X, y), 3)
        train_rows[name] = {"final_loss_after_60_steps_lr0.5": final,
                            "train_60_steps_cpu_seconds_median_of_3": t_train}
    row = {
        "n_params": N_PARAMS, "batch": BATCH, "initial_loss": loss0,
        "dual_vs_correct_backprop_max_abs_diff": float(np.max(np.abs(g_dual - g_rev))),
        "dual_vs_buggy_backprop_max_abs_diff": float(np.max(np.abs(g_dual - g_bug))),
        "dual_vs_buggy_backprop_rel_diff": rel(g_bug, g_dual),
        "fd_vs_dual_max_abs_diff": float(np.max(np.abs(g_fd - g_dual))),
        "gradient_us": {"reverse": us(t_rev), "dual_numpy": us(t_dual),
                        "forward_fd": us(t_fd)},
        "gradient_timing_repeats": {"reverse": "51x20 inner", "dual_numpy": 11,
                                    "forward_fd": 11},
        "training": train_rows,
    }
    assert row["dual_vs_correct_backprop_max_abs_diff"] < 1e-12, row
    assert row["dual_vs_buggy_backprop_max_abs_diff"] > 1e-3, row
    return {"demo": "05_mlp_gradient_check_training", "rows": [row]}


if __name__ == "__main__":
    r = run()["rows"][0]
    print(f"MLP {r['n_params']} params, batch {r['batch']}, initial loss {r['initial_loss']:.6f}")
    print(f"  dual vs correct backprop: max diff {r['dual_vs_correct_backprop_max_abs_diff']:.1e} (check passes)")
    print(f"  dual vs buggy backprop:   max diff {r['dual_vs_buggy_backprop_max_abs_diff']:.1e} (bug caught)")
    print(f"  FD   vs dual:             max diff {r['fd_vs_dual_max_abs_diff']:.1e} (FD error floor)")
    print(f"  gradient cost us: " + ", ".join(f"{k} {v:.1f}" for k, v in r["gradient_us"].items()))
    for name, t in r["training"].items():
        print(f"  train[{name}]: loss {r['initial_loss']:.6f} -> "
              f"{t['final_loss_after_60_steps_lr0.5']:.6f} in {t['train_60_steps_cpu_seconds_median_of_3']:.3f} s (60 steps)")
