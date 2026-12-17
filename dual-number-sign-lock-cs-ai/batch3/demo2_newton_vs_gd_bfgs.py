"""Demo 2 -- Damped Newton (hyper-dual Hessian) vs GD vs BFGS.

Baselines get the *analytic* gradient (best case for them); Newton gets
its gradient+Hessian from hyper-dual seeding, i.e. no hand derivation.
All use the same Armijo backtracking line search and stopping rule
||grad||_inf < 1e-8.  We report iterations, evaluations and wall time
(median of repeats) -- Newton should win iterations, not necessarily time.
"""
from __future__ import annotations

import numpy as np

from hyperdual import hessian_and_grad
from problems import (make_logistic, make_quadratic, median_time, rosenbrock,
                      rosenbrock_grad, rosenbrock_h)

TOL = 1e-8


def _armijo(f, x, fx, g, step):
    """Backtracking; returns (x_new, f_new, n_evals) or None on failure."""
    slope = float(g @ step)
    if slope >= 0:
        return None
    alpha, evals = 1.0, 0
    for _ in range(60):
        x_new = x + alpha * step
        f_new = f(x_new)
        evals += 1
        if f_new <= fx + 1e-4 * alpha * slope:
            return x_new, f_new, evals
        alpha *= 0.5
    return None


def run_gd(f, grad, x0, max_iter=2000):
    """Gradient descent with Barzilai-Borwein step + Armijo safeguard.

    Plain fixed-step GD needs a Lipschitz constant the problem does not
    hand us; BB is the standard first-order remedy and still uses only
    gradients.  Labelled GD-BB in output so the baseline is not oversold
    or strawmanned.
    """
    x, fx, evals = np.array(x0, float), f(x0), 1
    g = grad(x)
    alpha = 1.0 / max(1.0, np.max(np.abs(g)))  # initial step length scale
    for it in range(max_iter):
        if np.max(np.abs(g)) < TOL:
            return x, fx, it, evals, True
        res = _armijo(f, x, fx, g, -alpha * g)
        if res is None:
            return x, fx, it, evals, False
        x_new, f_new, ev = res
        evals += ev
        g_new = grad(x_new)
        s_vec, y_vec = x_new - x, g_new - g
        sy = float(s_vec @ y_vec)
        if sy > 1e-14:
            alpha = float(s_vec @ s_vec) / sy          # BB1
            alpha = min(max(alpha, 1e-12), 1e12)
        x, fx, g = x_new, f_new, g_new
    return x, fx, max_iter, evals, np.max(np.abs(g)) < TOL


def run_bfgs(f, grad, x0, max_iter=2000):
    x, fx, evals = np.array(x0, float), f(x0), 1
    n = len(x)
    Hinv = np.eye(n)
    g = grad(x)
    for it in range(max_iter):
        if np.max(np.abs(g)) < TOL:
            return x, fx, it, evals, True
        step = -Hinv @ g
        res = _armijo(f, x, fx, g, step)
        if res is None:  # reset to steepest descent once
            Hinv = np.eye(n)
            res = _armijo(f, x, fx, g, -g / max(1.0, np.max(np.abs(g))))
            if res is None:
                return x, fx, it, evals, False
        x_new, f_new, ev = res
        evals += ev
        g_new = grad(x_new)
        s, yv = x_new - x, g_new - g
        sy = float(s @ yv)
        if sy > 1e-12:
            rho = 1.0 / sy
            I = np.eye(n)
            Hinv = (I - rho * np.outer(s, yv)) @ Hinv @ (I - rho * np.outer(yv, s)) \
                + rho * np.outer(s, s)
        x, fx, g = x_new, f_new, g_new
    return x, fx, max_iter, evals, np.max(np.abs(g)) < TOL


def run_newton(f, f_h, x0, max_iter=200):
    """Damped Newton; Hessian+grad from hyper-dual, Levenberg damping
    increased until the step is a descent direction / line search works."""
    x, evals, hess_evals, passes = np.array(x0, float), 0, 0, 0
    fx = f(x); evals += 1
    for it in range(max_iter):
        _, g, H, p = hessian_and_grad(f_h, x)
        hess_evals += 1
        passes += p
        if np.max(np.abs(g)) < TOL:
            return x, fx, it, evals, True, hess_evals, passes
        lam = 1e-10
        done = False
        for _ in range(30):
            try:
                step = np.linalg.solve(H + lam * np.eye(len(x)), -g)
            except np.linalg.LinAlgError:
                lam *= 10.0
                continue
            res = _armijo(f, x, fx, g, step)
            if res is not None:
                x, fx, ev = res
                evals += ev
                done = True
                break
            lam = max(lam * 10.0, 1e-8)
        if not done:
            return x, fx, it, evals, False, hess_evals, passes
    return x, fx, max_iter, evals, False, hess_evals, passes


def _bench(name, f, grad, f_h, x0, f_star=None):
    print(f"[demo2] {name}  (stop ||grad||_inf < {TOL:g})")
    rows = {}
    # GD timed once (it can take thousands of iterations; deterministic
    # iteration count is the point, and repeats would dominate runtime)
    t, (x, fx, it, ev, ok) = median_time(lambda: run_gd(f, grad, x0), repeats=1)
    rows["gd_bb_analytic_grad"] = {"iters": it, "f_evals": ev, "final_f": fx, "converged": bool(ok),
                  "time_ms": t * 1e3, "grad_inf": float(np.max(np.abs(grad(x))))}
    t, (x, fx, it, ev, ok) = median_time(lambda: run_bfgs(f, grad, x0), repeats=3)
    rows["bfgs_analytic_grad"] = {"iters": it, "f_evals": ev, "final_f": fx,
                                  "converged": bool(ok), "time_ms": t * 1e3,
                                  "grad_inf": float(np.max(np.abs(grad(x))))}
    t, (x, fx, it, ev, ok, hev, passes) = median_time(
        lambda: run_newton(f, f_h, x0), repeats=3)
    rows["newton_hyperdual"] = {"iters": it, "f_evals": ev, "hessian_evals": hev,
                                "hyperdual_passes": passes, "final_f": fx,
                                "converged": bool(ok), "time_ms": t * 1e3,
                                "grad_inf": float(np.max(np.abs(grad(x))))}
    for k, r in rows.items():
        extra = (f" hess_evals={r['hessian_evals']} passes={r['hyperdual_passes']}"
                 if "hessian_evals" in r else "")
        print(f"  {k:22s} iters={r['iters']:6d} f_evals={r['f_evals']:6d}{extra} "
              f"final_f={r['final_f']:.6e} |grad|inf={r['grad_inf']:.2e} "
              f"converged={r['converged']} time={r['time_ms']:.1f} ms")
    if f_star is not None:
        print(f"  known optimum f* = {f_star:.6e}")
    return rows


def run():
    out = {}

    # (a) ill-conditioned quadratic, kappa = 1000, n = 20
    f_h, f, grad, A, x_star = make_quadratic(n=20, kappa=1000.0, seed=0)
    rng = np.random.default_rng(1)
    x0 = x_star + rng.standard_normal(20)
    out["quadratic_kappa1000_n20"] = _bench(
        "ill-conditioned quadratic n=20, kappa=1000", f, grad, f_h, x0, f_star=0.0)

    # (b) Rosenbrock n = 10, classic start (-1.2, 1, -1.2, 1, ...)
    x0 = np.tile([-1.2, 1.0], 5)
    out["rosenbrock_n10"] = _bench(
        "Rosenbrock n=10", rosenbrock, rosenbrock_grad, rosenbrock_h, x0, f_star=0.0)

    # (c) logistic regression, d=10 (+bias), N=200, L2=1
    prob = make_logistic(n_samples=200, d=10, seed=0, l2=1.0)
    x0 = np.zeros(prob["m"])
    out["logistic_d10_N200"] = _bench(
        "logistic regression d=10+1, N=200, L2=1",
        prob["f"], prob["grad"], prob["f_h"], x0)

    print("  Honest read: Newton converges in far fewer iterations (1 step on "
          "the quadratic, quadratic convergence near the optimum) and needs "
          "no hand-derived Hessian, but each iteration costs n(n+1)/2 "
          "hyper-dual passes in pure Python, so wall time can lose to BFGS "
          "with an analytic gradient. GD-BB is iteration-crippled by "
          "ill-conditioning exactly as theory predicts.")
    out["verdict"] = ("Newton/hyper-dual: fewest iterations, zero derivation, "
                      "but per-iteration O(n^2)-pass cost; BFGS+analytic grad "
                      "often wins wall time; GD-BB slow under kappa=1000.")
    return out


if __name__ == "__main__":
    run()
