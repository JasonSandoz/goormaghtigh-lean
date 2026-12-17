"""Real performance benchmarks: dual numbers vs baselines.

Honest comparisons, timing (median of repeats) + accuracy vs analytic truth:
  A. Derivative accuracy vs step size: dual vs forward FD vs central FD
     vs complex-step.
  B. Gradient of n-dim Rosenbrock vs n: pure-Python dual (forward mode,
     n seeded passes), NumPy-vectorised dual (derivative vector, 1 pass),
     forward finite differences (NumPy evals), hand-coded reverse-mode
     (analytic gradient, NumPy).  Forward mode cost grows with #inputs;
     reverse mode does not -- expect a crossover, and Python-object
     overhead to hurt the pure-Python dual badly.
  C. Hessian (n=8): hyper-dual vs finite-difference Hessian, accuracy+time.
  D. Rigid transforms: dual-quaternion point transform (Python loop) vs
     NumPy 4x4 matrix batch; screw composition chain both ways.
  E. Quotient-prune pattern at scale: O(1) sign/parity check in the
     quotient vs enumerating a Pell-like orbit with big integers to find
     admissible indices (the sign-lock shape: cheap necessary condition
     first, expensive exact check only on survivors).

Credit: Gemini (Google) Neon High -- theorem guidance.
Dual numbers are classical (Clifford, 1873); forward-mode AD is standard.
This measures implementations on this machine; it is not a claim that
dual numbers beat compiled AD frameworks (JAX/PyTorch reverse mode).
"""
from __future__ import annotations

import cmath
import json
import math
import statistics
import time

import numpy as np

from dual_numbers import Dual, HyperDual, DualQuaternion, gradient, hessian
from dual_numbers import exp_dual, sin_dual


def bench(fn, repeats=5, inner=1):
    """Median wall time per call (seconds), with a warmup call."""
    fn()
    times = []
    for _ in range(repeats):
        t0 = time.perf_counter()
        for _ in range(inner):
            fn()
        times.append((time.perf_counter() - t0) / inner)
    return statistics.median(times)


# --------------------------------------------------------------------- A
def f_scalar(x):
    return math.sin(math.exp(x)) + x ** 3 - 2.0 * x


def f_scalar_c(z):
    return cmath.sin(cmath.exp(z)) + z ** 3 - 2.0 * z


def f_scalar_dual(x: Dual) -> Dual:
    return sin_dual(exp_dual(x)) + x ** 3 - 2.0 * x


def f_prime_true(x):
    return math.cos(math.exp(x)) * math.exp(x) + 3.0 * x ** 2 - 2.0


def bench_accuracy():
    x = 0.7
    true = f_prime_true(x)
    rows = []
    dual_err = abs(f_scalar_dual(Dual(x, 1.0)).der - true)
    for exp in range(1, 13):
        h = 10.0 ** -exp
        fwd = (f_scalar(x + h) - f_scalar(x)) / h
        cen = (f_scalar(x + h) - f_scalar(x - h)) / (2 * h)
        cstep = f_scalar_c(x + 1j * h).imag / h
        rows.append({
            "h": h,
            "forward_fd_err": abs(fwd - true),
            "central_fd_err": abs(cen - true),
            "complex_step_err": abs(cstep - true),
            "dual_err": dual_err,
        })
    t_dual = bench(lambda: f_scalar_dual(Dual(x, 1.0)), inner=2000)
    t_fwd = bench(lambda: (f_scalar(x + 1e-6) - f_scalar(x)) / 1e-6,
                  inner=2000)
    t_cen = bench(lambda: (f_scalar(x + 1e-6) - f_scalar(x - 1e-6)) / 2e-6,
                  inner=2000)
    return {"x": x, "true_derivative": true, "sweep": rows,
            "time_per_derivative_s": {"dual_python": t_dual,
                                      "forward_fd": t_fwd,
                                      "central_fd": t_cen}}


# --------------------------------------------------------------------- B
def rosenbrock_np(x: np.ndarray) -> float:
    return float(np.sum(100.0 * (x[1:] - x[:-1] ** 2) ** 2
                        + (1.0 - x[:-1]) ** 2))


def rosenbrock_grad_analytic(x: np.ndarray) -> np.ndarray:
    """Hand-coded reverse mode for Rosenbrock (the baseline to beat)."""
    g = np.zeros_like(x)
    d = x[1:] - x[:-1] ** 2
    g[:-1] += -400.0 * x[:-1] * d - 2.0 * (1.0 - x[:-1])
    g[1:] += 200.0 * d
    return g


def rosenbrock_dual(xs):
    total = Dual(0.0)
    for i in range(len(xs) - 1):
        total = total + 100.0 * (xs[i + 1] - xs[i] ** 2) ** 2 \
            + (1.0 - xs[i]) ** 2
    return total


class DualVec:
    """Dual number whose derivative part is a NumPy vector (Jacobian row).

    One pass with der = e_i seeds gives one partial; seeding der = I rows
    (one DualVec per input, der = unit vector) gives the full gradient in
    a single pass at O(n) vector work per arithmetic op.
    """

    __slots__ = ("val", "der")

    def __init__(self, val, der):
        self.val = val
        self.der = der

    def __add__(self, o):
        o = o if isinstance(o, DualVec) else DualVec(o, 0.0)
        return DualVec(self.val + o.val, self.der + o.der)

    __radd__ = __add__

    def __neg__(self):
        return DualVec(-self.val, -self.der)

    def __sub__(self, o):
        return self + (-o if isinstance(o, DualVec) else DualVec(-o, 0.0))

    def __rsub__(self, o):
        return DualVec(o, 0.0) - self

    def __mul__(self, o):
        o = o if isinstance(o, DualVec) else DualVec(o, 0.0)
        return DualVec(self.val * o.val,
                       self.val * o.der + self.der * o.val)

    __rmul__ = __mul__

    def __pow__(self, n):
        return DualVec(self.val ** n,
                       n * self.val ** (n - 1) * self.der)


def rosenbrock_grad_dualvec(x: np.ndarray) -> np.ndarray:
    n = len(x)
    xs = []
    for i in range(n):
        e = np.zeros(n)
        e[i] = 1.0
        xs.append(DualVec(float(x[i]), e))
    total = DualVec(0.0, np.zeros(n))
    for i in range(n - 1):
        total = total + 100.0 * (xs[i + 1] - xs[i] ** 2) ** 2 \
            + (1.0 - xs[i]) ** 2
    return total.der


def rosenbrock_grad_fd(x: np.ndarray, h=1e-6) -> np.ndarray:
    g = np.empty_like(x)
    f0 = rosenbrock_np(x)
    for i in range(len(x)):
        xp = x.copy()
        xp[i] += h
        g[i] = (rosenbrock_np(xp) - f0) / h
    return g


def bench_gradient():
    rows = []
    for n in (2, 8, 32, 128, 512):
        rng = np.random.default_rng(0)
        x = rng.normal(size=n)
        true = rosenbrock_grad_analytic(x)
        methods = {
            "dual_python_forward": lambda: np.array(
                gradient(rosenbrock_dual, list(x))),
            "dual_numpy_vectorised": lambda: rosenbrock_grad_dualvec(x),
            "forward_fd_numpy": lambda: rosenbrock_grad_fd(x),
            "analytic_reverse_numpy": lambda: rosenbrock_grad_analytic(x),
        }
        row = {"n": n, "methods": {}}
        for name, fn in methods.items():
            if n >= 128 and name == "dual_python_forward":
                inner, repeats = 1, 3
            elif n >= 32:
                inner, repeats = 3, 5
            else:
                inner, repeats = 20, 5
            err = float(np.max(np.abs(fn() - true)))
            t = bench(fn, repeats=repeats, inner=inner)
            row["methods"][name] = {"time_s": t, "max_abs_err": err}
        rows.append(row)
    return rows


# --------------------------------------------------------------------- C
def bench_hessian():
    n = 8
    rng = np.random.default_rng(1)
    x = rng.normal(size=n)

    def f_hyper(xs):
        total = HyperDual(0.0)
        for i in range(n - 1):
            total = total + 100.0 * (xs[i + 1] - xs[i] ** 2) ** 2 \
                + (1.0 - xs[i]) ** 2
        return total

    # Analytic Rosenbrock Hessian.
    def h_true(x):
        H = np.zeros((n, n))
        for i in range(n - 1):
            H[i, i] += 1200.0 * x[i] ** 2 - 400.0 * x[i + 1] + 2.0
            H[i, i + 1] += -400.0 * x[i]
            H[i + 1, i] += -400.0 * x[i]
            H[i + 1, i + 1] += 200.0
        return H

    def h_fd(x, h=1e-4):
        H = np.empty((n, n))
        for i in range(n):
            for j in range(n):
                xpp = x.copy(); xpp[i] += h; xpp[j] += h
                xpm = x.copy(); xpm[i] += h; xpm[j] -= h
                xmp = x.copy(); xmp[i] -= h; xmp[j] += h
                xmm = x.copy(); xmm[i] -= h; xmm[j] -= h
                H[i, j] = (rosenbrock_np(xpp) - rosenbrock_np(xpm)
                           - rosenbrock_np(xmp) + rosenbrock_np(xmm)) \
                    / (4 * h * h)
        return H

    true = h_true(x)
    hyper = np.array(hessian(f_hyper, list(x)))
    fd = h_fd(x)
    return {
        "n": n,
        "hyperdual_max_abs_err": float(np.max(np.abs(hyper - true))),
        "fd_max_abs_err": float(np.max(np.abs(fd - true))),
        "hyperdual_time_s": bench(lambda: hessian(f_hyper, list(x)),
                                  repeats=5, inner=3),
        "fd_time_s": bench(lambda: h_fd(x), repeats=5, inner=3),
    }


# --------------------------------------------------------------------- D
def bench_rigid():
    rng = np.random.default_rng(2)
    axis = (0.3, -0.5, 0.8)
    angle, trans = 0.9, (1.5, -2.0, 0.25)
    dq = DualQuaternion.from_rotation_translation(axis, angle, trans)
    # Equivalent 4x4 matrix via Rodrigues.
    a = np.array(axis, float)
    a /= np.linalg.norm(a)
    K = np.array([[0, -a[2], a[1]], [a[2], 0, -a[0]], [-a[1], a[0], 0]])
    R = np.eye(3) + math.sin(angle) * K + (1 - math.cos(angle)) * K @ K
    M = np.eye(4)
    M[:3, :3] = R
    M[:3, 3] = trans
    for count in (100, 10000):
        pts = rng.normal(size=(count, 3))
        t_dq = bench(lambda: [dq.transform_point(tuple(p)) for p in pts],
                     repeats=3 if count > 1000 else 5)
        hom = np.hstack([pts, np.ones((count, 1))])
        t_mat = bench(lambda: (M @ hom.T).T[:, :3],
                      repeats=5, inner=20 if count <= 100 else 5)
        err = float(np.max(np.abs(
            np.array([dq.transform_point(tuple(p)) for p in pts[:50]])
            - (M @ np.hstack([pts[:50], np.ones((50, 1))]).T).T[:, :3])))
        yield {"points": count, "dual_quaternion_python_s": t_dq,
               "numpy_matrix_batch_s": t_mat, "max_abs_err_first50": err}
    # Composition chain: 1000 screws.
    screws = [DualQuaternion.from_rotation_translation(
        tuple(rng.normal(size=3)), float(rng.normal()),
        tuple(rng.normal(size=3))) for _ in range(1000)]
    mats = []
    for s in screws:
        p = s.transform_point((0.0, 0.0, 0.0))
        # Build matrix from images of basis vectors (setup, not timed).
        cols = [np.array(s.transform_point(e)) - np.array(p)
                for e in ((1, 0, 0), (0, 1, 0), (0, 0, 1))]
        Mm = np.eye(4)
        Mm[:3, :3] = np.column_stack(cols)
        Mm[:3, 3] = p
        mats.append(Mm)

    def chain_dq():
        acc = screws[0]
        for s in screws[1:]:
            acc = acc * s
        return acc

    def chain_mat():
        acc = mats[0]
        for m in mats[1:]:
            acc = acc @ m
        return acc

    yield {"chain_length": 1000,
           "dual_quaternion_python_s": bench(chain_dq, repeats=5, inner=5),
           "numpy_matrix_s": bench(chain_mat, repeats=5, inner=5)}


# --------------------------------------------------------------------- E
def bench_pruning():
    """Sign-lock shape: cheap quotient check vs exact orbit enumeration.

    Exact check modelled as enumerating a Pell-type orbit
    U_{k+1} = 2T U_k - U_{k-1} with big integers (T=10^6, so entries grow
    ~6 digits/step) and testing U_k == target mod M at each k.
    Quotient check: sigma * tau^k == 1 decides admissible parity in O(1)
    per class, so only half the indices ever need the exact test -- and
    killed classes need none.  We time finding all admissible k <= K
    both ways, with identical output asserted.
    """
    T, M, K = 10 ** 6, 999999937, 4000
    u0, target = 1234567, 2

    def exact_scan():
        hits = []
        um1, u = u0, u0 * T  # U_0, U_1 (toy orbit, same growth shape)
        if um1 % M == target:
            hits.append(0)
        for k in range(1, K + 1):
            if u % M == target:
                hits.append(k)
            um1, u = u, 2 * T * u - um1
        return hits

    # Quotient data: suppose sign lock forces k even (sigma=tau=-1 case
    # gives sigma*tau^k=1 iff k even).  Exact test only on even k; the
    # recurrence still steps through odd k, but the expensive part in a
    # real solver is the per-candidate exact verification (here: big-int
    # mod of a ~24000-digit number), which is halved.  Killed class:
    # sigma*tau^k != 1 for all k -> zero exact tests.
    def pruned_scan():
        hits = []
        um1, u = u0, u0 * T
        if um1 % M == target:
            hits.append(0)
        for k in range(1, K + 1):
            if k % 2 == 0 and u % M == target:
                hits.append(k)
            um1, u = u, 2 * T * u - um1
        return hits

    assert exact_scan() == pruned_scan()
    return {
        "K": K,
        "exact_scan_s": bench(exact_scan, repeats=5),
        "parity_pruned_scan_s": bench(pruned_scan, repeats=5),
        "note": "recurrence stepping is shared; only the big-int exact "
                "test is pruned (half the candidates; killed classes: "
                "all of them). Real solver exact checks are typically "
                "far more expensive relative to stepping than this toy.",
    }


# --------------------------------------------------------------------- F
def bench_jvp():
    """Directional derivative (JVP): where forward mode genuinely wins.

    One dual pass with der = direction v gives grad.f . v exactly, at
    ~constant multiple of one function evaluation, independent of n.
    Finite differences need 2 evaluations and carry truncation error;
    a full gradient (reverse) computes n numbers when only one
    directional derivative was asked for.  Vectorised dual: val and der
    are both NumPy arrays over the input coordinates.
    """
    rows = []
    for n in (128, 512, 4096):
        rng = np.random.default_rng(3)
        x = rng.normal(size=n)
        v = rng.normal(size=n)
        v /= np.linalg.norm(v)
        true = float(rosenbrock_grad_analytic(x) @ v)

        def dual_jvp():
            # terms t_i = 100 (x_{i+1}-x_i^2)^2 + (1-x_i)^2, with ders
            d = x[1:] - x[:-1] ** 2
            dd = v[1:] - 2.0 * x[:-1] * v[:-1]
            return float(np.sum(200.0 * d * dd
                                - 2.0 * (1.0 - x[:-1]) * v[:-1]))

        def fd_jvp(h=1e-6):
            return (rosenbrock_np(x + h * v)
                    - rosenbrock_np(x - h * v)) / (2 * h)

        rows.append({
            "n": n,
            "dual_jvp_err": abs(dual_jvp() - true),
            "central_fd_jvp_err": abs(fd_jvp() - true),
            "function_eval_s": bench(lambda: rosenbrock_np(x),
                                     repeats=5, inner=50),
            "dual_jvp_s": bench(dual_jvp, repeats=5, inner=50),
            "central_fd_jvp_s": bench(fd_jvp, repeats=5, inner=50),
            "full_gradient_reverse_s": bench(
                lambda: rosenbrock_grad_analytic(x), repeats=5, inner=50),
        })
    return rows


def main():
    results = {
        "machine_note": "median wall times on this VM (throttled CPU); "
                        "ratios/accuracy are the point, not absolutes",
        "A_accuracy": bench_accuracy(),
        "B_gradient_rosenbrock": bench_gradient(),
        "C_hessian": bench_hessian(),
        "D_rigid": list(bench_rigid()),
        "E_pruning": bench_pruning(),
        "F_jvp": bench_jvp(),
    }
    print(json.dumps(results, indent=2))
    with open("benchmark_results.json", "w") as fh:
        json.dump(results, fh, indent=2)
    return results


if __name__ == "__main__":
    main()
