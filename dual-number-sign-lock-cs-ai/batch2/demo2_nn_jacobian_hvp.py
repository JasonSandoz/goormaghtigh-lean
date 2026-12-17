"""Demo 2: neural-net Jacobian (many outputs, few inputs) + Hessian-vector
product, both by dual seeding.

(a) Jacobian: MLP R^4 -> R^128.  Forward mode needs one seeded pass per
    input direction (4), or one multi-directional pass carrying all 4
    tangents; reverse mode would need one pass per output (128).  This is
    the regime where dual/forward mode is the right tool -- the mirror
    image of training (many parameters, one loss), where it is not.
(b) HVP: H @ v for a scalar MLP loss, by dual-seeding the hand-written
    backprop gradient computation (forward-over-reverse).  Checked
    against finite differences of the analytic gradient and against the
    symmetry identity v^T H w = w^T H v.  HVPs are what Newton / trust-
    region / influence-function methods in ML actually consume.
"""
from __future__ import annotations

import numpy as np

from dual_vec import d_tanh, median_time, rel_err

rng = np.random.default_rng(1)


# ---------------------------------------------------------------- (a) Jac
def mlp_params(n_in, n_hid, n_out):
    return (rng.standard_normal((n_hid, n_in)) / np.sqrt(n_in),
            rng.standard_normal(n_hid) * 0.1,
            rng.standard_normal((n_out, n_hid)) / np.sqrt(n_hid),
            rng.standard_normal(n_out) * 0.1)


def mlp(x, P):
    W1, b1, W2, b2 = P
    return W2 @ np.tanh(W1 @ x + b1) + b2


def mlp_jac_dual(x, P):
    """Multi-directional dual: tangent axis carries all n_in directions."""
    W1, b1, W2, b2 = P
    n_in = len(x)
    z = (W1 @ x + b1, W1.copy())            # dz/dx = W1, shape (hid, in)
    a_val, a_tan = d_tanh(z)
    out = W2 @ a_val + b2
    jac = W2 @ a_tan                        # (out, in)
    return out, jac


def mlp_jac_analytic(x, P):
    W1, b1, W2, b2 = P
    a = np.tanh(W1 @ x + b1)
    return (W2 * (1 - a ** 2)) @ W1


def jac_part():
    rows = []
    print("MLP Jacobian R^n -> R^128: dual (multi-tangent) vs FD vs analytic")
    for n_in in (2, 4, 8, 32):
        P = mlp_params(n_in, 64, 128)
        x = rng.standard_normal(n_in)
        out, J = mlp_jac_dual(x, P)
        J_ref = mlp_jac_analytic(x, P)
        h = 1e-6
        J_fd = np.column_stack([
            (mlp(x + h * np.eye(n_in)[i], P)
             - mlp(x - h * np.eye(n_in)[i], P)) / (2 * h)
            for i in range(n_in)])
        t_dual = median_time(lambda: mlp_jac_dual(x, P), reps=21)
        t_fd = median_time(lambda: np.column_stack([
            (mlp(x + h * np.eye(n_in)[i], P)
             - mlp(x - h * np.eye(n_in)[i], P)) / (2 * h)
            for i in range(n_in)]), reps=21)
        row = {"n_in": n_in, "n_out": 128,
               "dual_rel_err": rel_err(J, J_ref),
               "fd_rel_err": rel_err(J_fd, J_ref),
               "dual_ms": t_dual * 1e3, "fd_ms": t_fd * 1e3}
        rows.append(row)
        print(f"n_in={n_in:3d}  dual err {row['dual_rel_err']:.2e} "
              f"({row['dual_ms']:.3f} ms)   FD err {row['fd_rel_err']:.2e} "
              f"({row['fd_ms']:.3f} ms)")
        assert row["dual_rel_err"] < 1e-12
    return rows


# ---------------------------------------------------------------- (b) HVP
class SmallMLP:
    """Scalar-loss MLP; parameters packed in one vector theta."""

    def __init__(self, d=16, hid=32, m=64):
        self.d, self.hid, self.m = d, hid, m
        self.X = rng.standard_normal((m, d))
        self.y = np.sin(self.X[:, 0]) + 0.5 * self.X[:, 1]
        self.n_par = hid * d + hid + hid + 1

    def unpack(self, th):
        d, hid = self.d, self.hid
        i = 0
        W1 = th[i:i + hid * d].reshape(hid, d); i += hid * d
        b1 = th[i:i + hid]; i += hid
        w2 = th[i:i + hid]; i += hid
        b2 = th[i]
        return W1, b1, w2, b2

    def loss_grad(self, th):
        W1, b1, w2, b2 = self.unpack(th)
        a = np.tanh(self.X @ W1.T + b1)              # (m, hid)
        r = a @ w2 + b2 - self.y
        loss = np.mean(r ** 2)
        delta2 = 2 * r / self.m                      # d loss/d out
        g_w2 = a.T @ delta2
        g_b2 = delta2.sum()
        delta1 = np.outer(delta2, w2) * (1 - a ** 2)
        g_W1 = delta1.T @ self.X
        g_b1 = delta1.sum(axis=0)
        return loss, np.concatenate([g_W1.ravel(), g_b1, g_w2, [g_b2]])

    def hvp_dual(self, th, v):
        """Dual-seed theta with tangent v and push it through backprop:
        the tangent part of the gradient is exactly H @ v."""
        W1, b1, w2, b2 = self.unpack(th)
        dW1, db1, dw2, db2 = self.unpack(v)
        z = self.X @ W1.T + b1
        dz = self.X @ dW1.T + db1
        a = np.tanh(z)
        da = (1 - a ** 2) * dz
        r = a @ w2 + b2 - self.y
        dr = da @ w2 + a @ dw2 + db2
        delta2, ddelta2 = 2 * r / self.m, 2 * dr / self.m
        hg_w2 = da.T @ delta2 + a.T @ ddelta2
        hg_b2 = ddelta2.sum()
        # delta1 = outer(delta2, w2) * (1-a^2); dual product rule throughout
        s = 1 - a ** 2
        ds = -2 * a * da
        delta1 = np.outer(delta2, w2) * s
        ddelta1 = (np.outer(ddelta2, w2) + np.outer(delta2, dw2)) * s \
            + np.outer(delta2, w2) * ds
        hg_W1 = ddelta1.T @ self.X
        hg_b1 = ddelta1.sum(axis=0)
        return np.concatenate([hg_W1.ravel(), hg_b1, hg_w2, [hg_b2]])


def hvp_part():
    net = SmallMLP()
    th = rng.standard_normal(net.n_par) * 0.3
    v = rng.standard_normal(net.n_par); v /= np.linalg.norm(v)
    w = rng.standard_normal(net.n_par); w /= np.linalg.norm(w)
    hv = net.hvp_dual(th, v)
    hw = net.hvp_dual(th, w)
    best = (np.inf, None)
    for h in (1e-4, 1e-5, 1e-6, 1e-7):
        fd = (net.loss_grad(th + h * v)[1]
              - net.loss_grad(th - h * v)[1]) / (2 * h)
        err = rel_err(fd, hv)
        if err < best[0]:
            best = (err, h)
    sym = abs(v @ hw - w @ hv)
    t_dual = median_time(lambda: net.hvp_dual(th, v), reps=21)
    t_grad = median_time(lambda: net.loss_grad(th), reps=21)
    t_fd = median_time(lambda: (net.loss_grad(th + 1e-6 * v)[1]
                                - net.loss_grad(th - 1e-6 * v)[1]), reps=21)
    print(f"HVP: n_par={net.n_par}, |Hv|={np.linalg.norm(hv):.4f}, "
          f"symmetry |v'Hw-w'Hv|={sym:.2e}, best FD-of-grad rel err "
          f"{best[0]:.2e} (h={best[1]:.0e})")
    print(f"timing: grad {t_grad*1e3:.3f} ms, dual HVP {t_dual*1e3:.3f} ms "
          f"({t_dual/t_grad:.2f}x grad), FD HVP {t_fd*1e3:.3f} ms")
    assert sym < 1e-10
    return {"n_par": net.n_par, "hv_norm": float(np.linalg.norm(hv)),
            "symmetry_abs": float(sym), "fd_best_rel_err": best[0],
            "fd_best_h": best[1], "grad_ms": t_grad * 1e3,
            "dual_hvp_ms": t_dual * 1e3, "fd_hvp_ms": t_fd * 1e3}


def run():
    return {"jacobian": jac_part(), "hvp": hvp_part()}


if __name__ == "__main__":
    run()
