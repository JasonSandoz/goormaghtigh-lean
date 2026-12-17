"""Demo 5 -- Hessian-saliency pruning (Optimal Brain Surgeon, diagonal).

Train a small MLP (6 -> 8 tanh -> 1, 65 params) on synthetic regression
with deliberately *mis-scaled* input features (scales 0.1..10): weights
on large-scale features are small but important, so magnitude pruning
is misled -- exactly the failure Hessian saliency is meant to fix.
(This synthetic scaling is disclosed, not hidden: it is the regime
where the methods are predicted to differ.)

Saliency of weight i (diagonal OBS / LeCun et al.):  s_i = 0.5 H_ii w_i^2,
with H_ii exact from hyper-dual diagonal passes (n passes).  Prune the
lowest-saliency / lowest-|w| / random weights, NO retraining, measure
test loss.  Averaged over 3 training seeds.  Diagonal Hessian ignores
weight correlations (full OBS uses H^-1 compensation) -- stated limit.
"""
from __future__ import annotations

import numpy as np

from hyperdual import hessian_diag, tanh_h
from problems import median_time

D_IN, D_HID = 6, 8
N_PARAMS = D_IN * D_HID + D_HID + D_HID + 1  # W1, b1, W2, b2 = 65
SCALES = np.array([10.0, 3.0, 1.0, 1.0, 0.3, 0.1])


def unpack(theta):
    i = 0
    W1 = theta[i:i + D_IN * D_HID].reshape(D_IN, D_HID); i += D_IN * D_HID
    b1 = theta[i:i + D_HID]; i += D_HID
    W2 = theta[i:i + D_HID]; i += D_HID
    b2 = theta[i]
    return W1, b1, W2, b2


def predict_np(theta, X):
    W1, b1, W2, b2 = unpack(theta)
    return np.tanh(X @ W1 + b1) @ W2 + b2


def loss_np(theta, X, y):
    r = predict_np(theta, X) - y
    return float(np.mean(r ** 2))


def grad_np(theta, X, y):
    W1, b1, W2, b2 = unpack(theta)
    n = len(X)
    H = np.tanh(X @ W1 + b1)
    r = H @ W2 + b2 - y
    g_out = 2.0 * r / n
    gW2 = H.T @ g_out
    gb2 = np.sum(g_out)
    gH = np.outer(g_out, W2) * (1.0 - H ** 2)
    gW1 = X.T @ gH
    gb1 = gH.sum(axis=0)
    return np.concatenate([gW1.ravel(), gb1, gW2, [gb2]])


def make_data(rng, n):
    X_raw = rng.standard_normal((n, D_IN))
    X = X_raw * SCALES
    # teacher acts on the *raw* features, so large-scale inputs need
    # small first-layer weights to have the same effect
    y = (np.sin(X_raw[:, 0] + X_raw[:, 2]) + 0.5 * X_raw[:, 1] * X_raw[:, 3]
         - 0.7 * np.tanh(2 * X_raw[:, 4]) + 0.3 * X_raw[:, 5]
         + 0.05 * rng.standard_normal(n))
    return X, y


def train(rng, X, y, epochs=3000, lr=0.01):
    theta = rng.standard_normal(N_PARAMS) * 0.3
    m = np.zeros(N_PARAMS); v = np.zeros(N_PARAMS)
    for t in range(1, epochs + 1):
        g = grad_np(theta, X, y)
        m = 0.9 * m + 0.1 * g
        v = 0.999 * v + 0.001 * g ** 2
        theta -= lr * (m / (1 - 0.9 ** t)) / (np.sqrt(v / (1 - 0.999 ** t)) + 1e-8)
    return theta


def loss_hyper_factory(X, y):
    """Mean squared loss as a hyper-dual function of the 65 params."""
    Xl, yl = X.tolist(), y.tolist()

    def f_h(theta):
        # theta: list[HyperDual]; index layout matches unpack()
        total = theta[0] * 0.0
        for s in range(len(Xl)):
            row = Xl[s]
            out = theta[-1]
            for h in range(D_HID):
                z = theta[D_IN * D_HID + h]  # b1[h]
                for j in range(D_IN):
                    z = z + row[j] * theta[j * D_HID + h]
                out = out + theta[D_IN * D_HID + D_HID + h] * tanh_h(z)
            r = out - yl[s]
            total = total + r ** 2
        return total / len(Xl)

    return f_h


def prune(theta, order, k):
    """Zero the k weights listed first in `order` (least important first)."""
    th = theta.copy()
    th[order[:k]] = 0.0
    return th


def run():
    out = {"n_params": N_PARAMS, "scales": SCALES.tolist(), "seeds": []}
    fracs = [0.1, 0.2, 0.3, 0.5]
    agg = {m: {f: [] for f in fracs}
           for m in ["hessian_saliency", "magnitude", "random"]}
    base_losses = []

    for seed in range(3):
        rng = np.random.default_rng(seed)
        Xtr, ytr = make_data(rng, 256)
        Xte, yte = make_data(rng, 2000)
        theta = train(rng, Xtr, ytr)
        base = loss_np(theta, Xte, yte)
        base_losses.append(base)

        f_h = loss_hyper_factory(Xtr, ytr)
        t, (val, grad_hd, diag) = median_time(
            lambda: hessian_diag(f_h, theta), repeats=1)
        # validate hyper-dual diag/grad against analytic grad + FD diag subset
        g_true = grad_np(theta, Xtr, ytr)
        grad_err = float(np.max(np.abs(grad_hd - g_true)))
        fd_errs = []
        for i in range(0, N_PARAMS, 8):
            h = 1e-4
            tp = theta.copy(); tp[i] += h
            tm = theta.copy(); tm[i] -= h
            fd = (loss_np(tp, Xtr, ytr) - 2 * loss_np(theta, Xtr, ytr)
                  + loss_np(tm, Xtr, ytr)) / h ** 2
            fd_errs.append(abs(fd - diag[i]))
        print(f"[demo5] seed={seed} base test MSE={base:.4f} "
              f"hyper-dual diag Hessian: {N_PARAMS} passes, {t*1e3:.0f} ms, "
              f"grad max|err| vs analytic={grad_err:.3e}, "
              f"diag vs FD (every 8th) max diff={max(fd_errs):.3e}, "
              f"H_ii range [{diag.min():.3e}, {diag.max():.3e}]"
              + ("  (some H_ii<0: not at a strict local min / nonconvex)"
                 if diag.min() < 0 else ""))

        saliency = 0.5 * np.abs(diag) * theta ** 2
        orders = {
            "hessian_saliency": np.argsort(saliency),
            "magnitude": np.argsort(np.abs(theta)),
            "random": np.random.default_rng(100 + seed).permutation(N_PARAMS),
        }
        row = {"seed": seed, "base_test_mse": base, "diag_time_ms": t * 1e3,
               "grad_max_err": grad_err, "diag_fd_max_diff": float(max(fd_errs)),
               "h_ii_min": float(diag.min()), "h_ii_max": float(diag.max()),
               "pruned": {}}
        for method, order in orders.items():
            row["pruned"][method] = {}
            for frac in fracs:
                k = int(round(frac * N_PARAMS))
                mse = loss_np(prune(theta, order, k), Xte, yte)
                agg[method][frac].append(mse)
                row["pruned"][method][str(frac)] = mse
        out["seeds"].append(row)

    print(f"[demo5] mean test MSE over 3 seeds (base={np.mean(base_losses):.4f}), "
          f"no retraining after pruning:")
    out["mean_base_test_mse"] = float(np.mean(base_losses))
    out["mean_pruned_test_mse"] = {}
    for method in agg:
        out["mean_pruned_test_mse"][method] = {
            str(f): float(np.mean(agg[method][f])) for f in fracs}
        cells = "  ".join(f"{int(f*100)}% pruned: {np.mean(agg[method][f]):.4f}"
                           for f in fracs)
        print(f"  {method:18s} {cells}")

    print("  Honest read: diagonal Hessian saliency is exact-curvature-aware "
          "pruning at n hyper-dual passes; it is expected to beat magnitude "
          "mainly when feature/weight scales are misleading (constructed "
          "here, disclosed). It ignores Hessian off-diagonals, so it is not "
          "full OBS, and without retraining all methods degrade as the "
          "pruned fraction grows.")
    out["verdict"] = ("Compare mean MSE table: Hessian saliency vs magnitude "
                      "vs random under disclosed mis-scaling; diagonal-only, "
                      "no retraining, 3 seeds.")
    return out


if __name__ == "__main__":
    run()
