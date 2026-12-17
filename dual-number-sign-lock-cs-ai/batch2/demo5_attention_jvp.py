"""Demo 5: JVP sensitivity of a transformer attention block.

Single-head scaled dot-product attention, out = softmax(QK^T/sqrt(d)) V
with Q=X Wq etc.  Seed the input X with a tangent direction U (e.g. an
adversarial / embedding perturbation) and push the dual pair through the
block: one pass gives the exact first-order output sensitivity
d out = J_X @ U, including through the softmax.  Baselines: central FD
(2 primals, step-size floor) and the primal itself (cost ratio).
Also measures sensitivity amplification ||d out||/||U|| vs sequence
length and vs attention temperature -- the kind of local Lipschitz
estimate used in robustness / sensitivity analysis of LLMs.  Honest
scope: one head, no layernorm/MLP, NumPy only; this measures the JVP
mechanism, not a production transformer.
"""
from __future__ import annotations

import numpy as np

from dual_vec import d_softmax_rows, median_time, rel_err

rng = np.random.default_rng(4)


def attention(X, Wq, Wk, Wv, temp=1.0):
    d = X.shape[1]
    Q, K, V = X @ Wq, X @ Wk, X @ Wv
    S = Q @ K.T / (np.sqrt(d) * temp)
    E = np.exp(S - S.max(axis=-1, keepdims=True))
    P = E / E.sum(axis=-1, keepdims=True)
    return P @ V


def attention_jvp(X, U, Wq, Wk, Wv, temp=1.0):
    """Dual pass: (val, tan) through QK^T, softmax, and the V mix."""
    d = X.shape[1]
    Q, dQ = X @ Wq, U @ Wq
    K, dK = X @ Wk, U @ Wk
    V, dV = X @ Wv, U @ Wv
    scale = 1.0 / (np.sqrt(d) * temp)
    S = (Q @ K.T) * scale
    dS = (dQ @ K.T + Q @ dK.T) * scale        # dual product rule
    P, dP = d_softmax_rows((S, dS))
    return P @ V, dP @ V + P @ dV             # dual product rule again


def make(L, d=64):
    X = rng.standard_normal((L, d))
    U = rng.standard_normal((L, d)); U /= np.linalg.norm(U)
    W = [rng.standard_normal((d, d)) / np.sqrt(d) for _ in range(3)]
    return X, U, W


def run():
    rows = []
    print("Attention JVP vs central FD (d=64)")
    for L in (16, 64, 256):
        X, U, (Wq, Wk, Wv) = make(L)
        out, dout = attention_jvp(X, U, Wq, Wk, Wv)
        best = (np.inf, None)
        for h in (1e-4, 1e-5, 1e-6, 1e-7):
            fd = (attention(X + h * U, Wq, Wk, Wv)
                  - attention(X - h * U, Wq, Wk, Wv)) / (2 * h)
            err = rel_err(fd, dout)
            if err < best[0]:
                best = (err, h)
        t_primal = median_time(lambda: attention(X, Wq, Wk, Wv), reps=21)
        t_dual = median_time(lambda: attention_jvp(X, U, Wq, Wk, Wv), reps=21)
        t_fd = median_time(lambda: (attention(X + 1e-6 * U, Wq, Wk, Wv)
                                    - attention(X - 1e-6 * U, Wq, Wk, Wv)),
                           reps=21)
        row = {"L": L, "amplification": float(np.linalg.norm(dout)),
               "fd_best_rel_err": best[0], "fd_best_h": best[1],
               "primal_ms": t_primal * 1e3, "dual_jvp_ms": t_dual * 1e3,
               "fd_ms": t_fd * 1e3}
        rows.append(row)
        print(f"L={L:4d} |dout|/|U|={row['amplification']:.3f}  "
              f"FD best err {best[0]:.2e} (h={best[1]:.0e})  "
              f"primal {row['primal_ms']:.3f} ms  dual {row['dual_jvp_ms']:.3f} ms "
              f"({row['dual_jvp_ms']/row['primal_ms']:.2f}x)  FD {row['fd_ms']:.3f} ms")

    # temperature sweep: sharper attention -> larger local sensitivity?
    X, U, (Wq, Wk, Wv) = make(64)
    temps = []
    print("Temperature sweep (L=64): sensitivity amplification")
    for temp in (2.0, 1.0, 0.5, 0.25):
        _, dout = attention_jvp(X, U, Wq, Wk, Wv, temp=temp)
        amp = float(np.linalg.norm(dout))
        temps.append({"temp": temp, "amplification": amp})
        print(f"  temp={temp:4.2f}: |dout|/|U| = {amp:.3f}")
    return {"scaling": rows, "temperature": temps}


if __name__ == "__main__":
    run()
