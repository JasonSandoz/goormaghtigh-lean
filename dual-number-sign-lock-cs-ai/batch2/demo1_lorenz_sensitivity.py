"""Demo 1: JVP sensitivity through a chaotic ODE (Lorenz-63).

Question: how does the state at time T respond to a perturbation of the
initial condition / parameter rho?  One dual-seeded RK4 integration
carries the exact tangent (variational) solution alongside the primal.
Baselines: central finite differences (re-integrate at +/- h) and an
independent variational-equation integration using the analytic Jacobian
matrix.  Honest expectation: in a chaotic system the tangent grows like
e^{lambda T}; FD inherits that growth as *error* amplification plus its
own truncation/cancellation floor, while the dual tangent tracks the
variational equation to roundoff at ~1 extra primal cost.
"""
from __future__ import annotations

import numpy as np

from dual_vec import median_time, rel_err

SIGMA, BETA = 10.0, 8.0 / 3.0


def rhs(x, rho):
    return np.array([SIGMA * (x[1] - x[0]),
                     x[0] * (rho - x[2]) - x[1],
                     x[0] * x[1] - BETA * x[2]])


def jac(x, rho):
    return np.array([[-SIGMA, SIGMA, 0.0],
                     [rho - x[2], -1.0, -x[0]],
                     [x[1], x[0], -BETA]])


def rk4_primal(x0, rho, T, dt=0.005):
    x = x0.astype(float).copy()
    for _ in range(int(round(T / dt))):
        k1 = rhs(x, rho); k2 = rhs(x + dt / 2 * k1, rho)
        k3 = rhs(x + dt / 2 * k2, rho); k4 = rhs(x + dt * k3, rho)
        x = x + dt / 6 * (k1 + 2 * k2 + 2 * k3 + k4)
    return x


def rk4_dual(x0, v0, rho, rho_tan, T, dt=0.005):
    """Dual RK4: tangent obeys d(tan)/dt = J(x) tan + d rhs/d rho * rho_tan,
    obtained by applying the eps^2=0 rule to rhs, not by writing J down."""
    x, t = x0.astype(float).copy(), v0.astype(float).copy()

    def f(x, t):
        # dual rhs: products x*(rho-z) and x*y linearised by the dual rule
        val = rhs(x, rho)
        tan = np.array([
            SIGMA * (t[1] - t[0]),
            t[0] * (rho - x[2]) + x[0] * (rho_tan - t[2]) - t[1],
            t[0] * x[1] + x[0] * t[1] - BETA * t[2],
        ])
        return val, tan

    for _ in range(int(round(T / dt))):
        k1, l1 = f(x, t)
        k2, l2 = f(x + dt / 2 * k1, t + dt / 2 * l1)
        k3, l3 = f(x + dt / 2 * k2, t + dt / 2 * l2)
        k4, l4 = f(x + dt * k3, t + dt * l3)
        x = x + dt / 6 * (k1 + 2 * k2 + 2 * k3 + k4)
        t = t + dt / 6 * (l1 + 2 * l2 + 2 * l3 + l4)
    return x, t


def rk4_variational(x0, v0, rho, rho_tan, T, dt=0.005):
    """Independent check: primal RK4 + tangent via analytic Jacobian matrix."""
    x, t = x0.astype(float).copy(), v0.astype(float).copy()
    drho = np.array([0.0, 1.0, 0.0])  # d rhs/d rho = (0, x, 0), scaled below

    def step(x, t):
        def g(x, t):
            return rhs(x, rho), jac(x, rho) @ t + rho_tan * drho * x[0]
        k1, l1 = g(x, t)
        k2, l2 = g(x + dt / 2 * k1, t + dt / 2 * l1)
        k3, l3 = g(x + dt / 2 * k2, t + dt / 2 * l2)
        k4, l4 = g(x + dt * k3, t + dt * l3)
        return (x + dt / 6 * (k1 + 2 * k2 + 2 * k3 + k4),
                t + dt / 6 * (l1 + 2 * l2 + 2 * l3 + l4))

    for _ in range(int(round(T / dt))):
        x, t = step(x, t)
    return x, t


def run():
    rng = np.random.default_rng(0)
    x0 = np.array([1.0, 1.0, 1.0])
    rho = 28.0
    v0 = rng.standard_normal(3); v0 /= np.linalg.norm(v0)
    rows = []
    print("Lorenz JVP: tangent wrt (x0 direction v, rho) seeded together")
    print(f"{'T':>5} {'|tangent|':>12} {'dual vs var.':>13} "
          f"{'central FD err':>15} {'best FD h':>10}")
    for T in (1.0, 2.0, 5.0, 10.0):
        _, tan = rk4_dual(x0, v0, rho, 1.0, T)
        _, tan_ref = rk4_variational(x0, v0, rho, 1.0, T)
        best = (np.inf, None)
        for h in (1e-4, 1e-5, 1e-6, 1e-7, 1e-8):
            xp = rk4_primal(x0 + h * v0, rho + h, T)
            xm = rk4_primal(x0 - h * v0, rho - h, T)
            err = rel_err((xp - xm) / (2 * h), tan_ref)
            if err < best[0]:
                best = (err, h)
        row = {"T": T, "tangent_norm": float(np.linalg.norm(tan)),
               "dual_vs_variational_rel_err": rel_err(tan, tan_ref),
               "central_fd_best_rel_err": best[0], "central_fd_best_h": best[1]}
        rows.append(row)
        print(f"{T:5.1f} {row['tangent_norm']:12.4g} "
              f"{row['dual_vs_variational_rel_err']:13.3e} "
              f"{best[0]:15.3e} {best[1]:10.0e}")
        assert row["dual_vs_variational_rel_err"] < 1e-9

    T = 5.0
    t_primal = median_time(lambda: rk4_primal(x0, rho, T), reps=5)
    t_dual = median_time(lambda: rk4_dual(x0, v0, rho, 1.0, T), reps=5)
    t_fd = median_time(lambda: (rk4_primal(x0 + 1e-6 * v0, rho + 1e-6, T),
                                rk4_primal(x0 - 1e-6 * v0, rho - 1e-6, T)),
                       reps=5)
    print(f"T=5 timing: primal {t_primal*1e3:.1f} ms, dual JVP "
          f"{t_dual*1e3:.1f} ms ({t_dual/t_primal:.2f}x primal), "
          f"central FD (2 primals) {t_fd*1e3:.1f} ms")
    return {"rows": rows, "timing_T5_s": {"primal": t_primal, "dual_jvp": t_dual,
                                          "central_fd": t_fd}}


if __name__ == "__main__":
    run()
