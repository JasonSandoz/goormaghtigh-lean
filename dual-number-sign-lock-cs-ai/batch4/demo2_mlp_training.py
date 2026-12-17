"""Demo 2 -- Training a small MLP: dual forward-mode vs backprop vs FD.

MLP 2 -> 4 (tanh) -> 1, 17 parameters, regression target
y = sin(x1) * cos(x2) + 0.3*x1 on 32 seeded points. Full-batch GD,
120 epochs, identical init / lr for every method, so any difference in
the trained loss is purely gradient quality.

  * dual: exact gradient by 17 seeded forward passes (no backprop code
    written at all -- the loss is written once, generically).
  * backprop: hand-coded analytic gradient, NumPy-vectorised over data.
  * central FD: 34 loss evaluations per gradient, h = 1e-6.

Expectation (stated before running): dual and backprop trajectories
agree to ~machine precision; FD is close but measurably off; dual is
by far the slowest per epoch in pure Python (17 passes x Python-object
arithmetic vs one vectorised reverse pass). That is exactly why real
frameworks train with reverse mode -- forward mode's niche is few
inputs / many outputs, gradient *checking*, and code with no adjoint.
"""
from __future__ import annotations

import math

import numpy as np

from dual_ml_common import Dual, bench, gradient
from dual_numbers import tanh_dual as _tanh_dual

rng = np.random.default_rng(1)
N_DATA, H = 32, 4
X = rng.uniform(-2, 2, size=(N_DATA, 2))
Y = np.sin(X[:, 0]) * np.cos(X[:, 1]) + 0.3 * X[:, 0]
# Parameter layout: W1 (2xH), b1 (H), W2 (H), b2 (1) -> 17 params.
P0 = rng.normal(scale=0.5, size=2 * H + H + H + 1)
EPOCHS, LR = 120, 0.3


def unpack(p):
    W1 = p[:2 * H].reshape(2, H)
    b1 = p[2 * H:3 * H]
    W2 = p[3 * H:4 * H]
    b2 = p[4 * H]
    return W1, b1, W2, b2


def loss_np(p):
    W1, b1, W2, b2 = unpack(np.asarray(p, dtype=float))
    h = np.tanh(X @ W1 + b1)
    pred = h @ W2 + b2
    return float(np.mean((pred - Y) ** 2))


def grad_backprop(p):
    W1, b1, W2, b2 = unpack(np.asarray(p, dtype=float))
    h = np.tanh(X @ W1 + b1)                       # (N,H)
    pred = h @ W2 + b2                             # (N,)
    dpred = 2.0 * (pred - Y) / N_DATA              # (N,)
    gW2 = h.T @ dpred
    gb2 = np.array([dpred.sum()])
    dh = np.outer(dpred, W2) * (1.0 - h ** 2)      # (N,H)
    gW1 = X.T @ dh
    gb1 = dh.sum(axis=0)
    return np.concatenate([gW1.ravel(), gb1, gW2, gb2])


def loss_dual(params):
    """Same loss, written generically over Dual parameters."""
    total = Dual(0.0)
    for n in range(N_DATA):
        pred = params[4 * H]                       # b2
        for j in range(H):
            z = (params[j] * float(X[n, 0])        # W1[0,j]
                 + params[H + j] * float(X[n, 1])  # W1[1,j]
                 + params[2 * H + j])              # b1[j]
            pred = pred + params[3 * H + j] * _tanh_dual(z)
        diff = pred - float(Y[n])
        total = total + diff * diff
    return total * (1.0 / N_DATA)


def grad_dual(p):
    return np.array(gradient(loss_dual, list(p)))


def grad_fd(p, h=1e-6):
    g = np.empty_like(p)
    for i in range(len(p)):
        pp = p.copy(); pp[i] += h
        pm = p.copy(); pm[i] -= h
        g[i] = (loss_np(pp) - loss_np(pm)) / (2 * h)
    return g


def train(grad_fn, epochs=EPOCHS):
    p = P0.copy()
    for _ in range(epochs):
        p = p - LR * grad_fn(p)
    return p


def main():
    print("== Demo 2: MLP training, dual vs backprop vs FD ==")
    print(f"2->{H}->1 tanh MLP, {len(P0)} params, {N_DATA} points, "
          f"{EPOCHS} epochs full-batch GD, lr={LR}, loss0={loss_np(P0):.6f}")
    methods = {"dual_forward": grad_dual, "backprop_numpy": grad_backprop,
               "central_fd": grad_fd}
    results = {"demo": "2_mlp_training", "params": int(len(P0)),
               "epochs": EPOCHS, "lr": LR, "loss0": loss_np(P0),
               "methods": {}}
    g_true = grad_backprop(P0)
    print(f"{'method':<16} {'grad err @p0':>13} {'final loss':>12} "
          f"{'time/epoch':>12} {'train time':>11}")
    for name, gfn in methods.items():
        err = float(np.max(np.abs(gfn(P0) - g_true)))
        t_epoch = bench(lambda: gfn(P0), repeats=3, inner=3)
        import time
        t0 = time.perf_counter()
        p_final = train(gfn)
        t_train = time.perf_counter() - t0
        results["methods"][name] = {
            "grad_max_abs_err_at_p0": err,
            "final_loss": loss_np(p_final),
            "time_per_gradient_s": t_epoch,
            "train_wall_time_s_single_run": t_train,
        }
        print(f"{name:<16} {err:>13.3e} {loss_np(p_final):>12.8f} "
              f"{t_epoch*1e3:>10.2f}ms {t_train:>10.2f}s")
    d = results["methods"]["dual_forward"]
    b = results["methods"]["backprop_numpy"]
    assert d["grad_max_abs_err_at_p0"] < 1e-12
    assert abs(d["final_loss"] - b["final_loss"]) < 1e-9
    print("\nVerdict: dual gradient = backprop gradient to machine precision "
          "with zero adjoint code, and the trained losses agree; FD is "
          "close but not exact. Per epoch, pure-Python dual is orders of "
          "magnitude slower than vectorised backprop -- forward mode is a "
          "correctness/checking tool here, not a training accelerator.")
    return results


if __name__ == "__main__":
    main()
