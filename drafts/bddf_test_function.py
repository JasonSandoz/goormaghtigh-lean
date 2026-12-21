#!/usr/bin/env python3
"""BDDF/Miller autocorrelation test-function optimizer (delta_class only).

Scope: this file only.  No git/Lean/heavy CAS.  delta_paid=0 always:
this optimizes weights for a *proxy* prime sum; it certifies no prime
splitting and proves no delta_class bound.

Formula shape (Hughes 2612.01388 Lemma, BDDF S5 explicit formula,
generalised to our fields n=2t-1, r1=1, putative unramified degree
d=2^(B+1), B = threshold-kerDimUpper honest from Selmer exports):

  W(f) = sum_{prime ideals p} sum_{m>=1} 4 log Q/(Q^m+1) f(m log Q),
         Q = Np,
  W(f) <= D0 + int_0^inf (1-f(x)) H(x) dx + pole(f)/d,
  H(x) = n/sinh(x) + r1/(1+cosh(x)),
  pole(f) = 4 int_0^inf f(x) dx,
  D0 = log|disc_K| - n*(gamma+log(4*pi)) - r1     [ASSUMED offset]

f is the autocorrelation of nonnegative weights g_i on a grid of
step h (Hughes: h=1/2, integer g_i):  f_j = R_j/R_0 at x=j*h,
R_j = sum_i g_i g_{i+j}, f_0=1, support T=M*h, f_M=0, piecewise
linear between nodes.  Nonnegativity of g makes the Fourier side
nonnegative, which is what makes the ceiling unconditional.

Exact-constant caveats (owed before any certificate use):
  * D0 offset: Hughes has -2 with r1=2; -r1 vs -2 is ambiguous from
    that source alone.  --d0-offset exposes the sensitivity (margin
    shifts by exactly the offset difference).
  * W(f) here is a density proxy, not a certified sum: grouping by
    s=f*m (f=prime-ideal degree, m=prime power), expected count of
    degree-f ideals above a rational prime is 1/f, giving
        W_proxy(f) = sum_{s>=1} (4*tau(s)/s)
                     int_{s*log2}^T exp(-(1-1/s) y) f(y) dy,
    tau = divisor count.  s=1 term is 4*int_{log2}^T f.  Real W
    uses only certified-split prime ideals and fluctuates around
    this proxy; skip-safe dropping only lowers real W.
  * Certified splitting ([p] in G_S + 2 Cl_S) is a separate lane.

Optimization is exact for the proxy: margin(g) = W_proxy - ceiling
is C + (g^T A g)/(g^T g) with A symmetric, all entries > 0
(coefficients c_j of f_j in margin, A_ii=c_0, A_{i,i+j}=c_j/2,
minus pole/d term (2h/d) J).  Hence the optimum over g>=0 is the
Perron eigenvector (positive), margin = C + lambda_max(A).
Compared against the Fejer tent (g constant, f_j=1-j/M).

Friction: naive degree-1 candidate enumeration (root scan over all
r mod p for each p<=B0, as in bddf_t12_prime_reduction.candidates)
was killed after >120s at B0=2e5 in exploration -- the optimizer
must never enumerate candidates at production B0; density proxy for
weight design, certified-prime lane for the real sum.  Rule: any
script pricing B0>=5e4 by enumeration needs a root-finding method
whose cost is measured at that B0 first.
"""
import argparse, json, math, sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
GL_X, GL_W = np.polynomial.legendre.leggauss(24)
EULER_GAMMA = 0.5772156649015329


def export_path(t):
    if t in (13, 19):
        return ROOT / f"drafts/c{t}_selmer_export.json"
    return ROOT / f"drafts/t{t}_selmer_fast_v3.json"


def field_data(t):
    d = json.loads(export_path(t).read_text())
    n = d["degree"]
    assert n == 2 * t - 1, (t, n)
    B = d["threshold"] - d["kerDimUpper"]  # honest, not export slack
    return dict(t=t, n=n, B=B, d=2 ** (B + 1),
                logdisc=math.log(abs(int(d["fieldDisc"]))),
                ker_upper=d["kerDimUpper"], thr=d["threshold"])


def tau(s):
    return sum(1 for f in range(1, s + 1) if s % f == 0)


def coefficients(n, d, M, h, r1=1):
    """Return (c, C_arch_tail) s.t. margin = -D0 + C_arch_tail
    + sum_j c_j f_j - pole/d, f_0=1, f_M=0.

    c_j (j>=1) = w_j + a_j - 4h/d ; c_0 = w_0 - 2h/d, where
    w_j = proxy-W coefficient of f_j,
    a_j = int phi_j H  (archimedean, phi_j hat basis),
    C_arch_tail = -(tail + sum_{j>=1} a_j), tail=int_T^inf H.
    Pole coefficient: pole=4h(1/2+sum_{1}^{M-1} f_j).
    """
    T = M * h
    # Gauss-Legendre nodes on each interval [j h, (j+1) h]
    jidx = np.arange(M)
    x = (jidx[:, None] + 0.5 * (GL_X[None, :] + 1.0)) * h   # (M,K)
    wgt = GL_W[None, :] * (h / 2.0)
    frac = (x / h) - jidx[:, None]                            # in [0,1]
    phi_l, phi_r = 1.0 - frac, frac
    H = n / np.sinh(x) + r1 / (1.0 + np.cosh(x))
    a = np.zeros(M + 1)
    np.add.at(a, jidx, np.sum(wgt * phi_l * H, axis=1))
    np.add.at(a, jidx + 1, np.sum(wgt * phi_r * H, axis=1))
    # tail int_T^inf H, panels of doubling width (H ~ (2n+2r1)e^-x)
    tail, lo = 0.0, T
    for width in (2.0, 3.0, 5.0, 10.0, 20.0, 40.0):
        xs = lo + 0.5 * (GL_X + 1.0) * width
        tail += float(np.sum(GL_W * (width / 2.0) *
                             (n / np.sinh(xs) + r1 / (1.0 + np.cosh(xs)))))
        lo += width
    # proxy W coefficients
    w = np.zeros(M + 1)
    s = 1
    while s * math.log(2.0) < T:
        coeff = 4.0 * tau(s) / s
        dens = coeff * np.exp(-(1.0 - 1.0 / s) * x) * (x >= s * math.log(2.0))
        np.add.at(w, jidx, np.sum(wgt * phi_l * dens, axis=1))
        np.add.at(w, jidx + 1, np.sum(wgt * phi_r * dens, axis=1))
        s += 1
    c = w + a
    c[0] = w[0]           # a_0 never enters: (1-f) expansion, f_0=1
    c[M] = 0.0            # f_M = 0 fixed
    c[1:M] -= 4.0 * h / d
    c[0] -= 2.0 * h / d
    C = -(tail + float(np.sum(a[1:])))
    return c, C, dict(tail=tail, a=a, w=w)


def margin_from_f(f, c, C, D0):
    return -D0 + C + float(np.dot(c, f))


def f_from_g(g):
    M = len(g)
    R = np.array([np.dot(g[:M - j], g[j:]) if j < M else 0.0
                  for j in range(M + 1)])
    return R / R[0]


def optimize(n, d, logdisc, M, h=0.5, r1=1, d0_offset=None):
    if d0_offset is None:
        d0_offset = r1
    D0 = logdisc - n * (EULER_GAMMA + math.log(4.0 * math.pi)) - d0_offset
    c, C, parts = coefficients(n, d, M, h, r1)
    # Rayleigh matrix: margin = -D0 + C + g^T A g / g^T g
    A = np.zeros((M, M))
    for i in range(M):
        for k in range(M):
            j = abs(i - k)
            A[i, k] = c[0] if j == 0 else c[j] / 2.0
    evals, evecs = np.linalg.eigh(A)
    lam, g = float(evals[-1]), evecs[:, -1]
    if g[np.argmax(np.abs(g))] < 0:
        g = -g
    g = g / np.max(g)
    f = f_from_g(g)
    margin = margin_from_f(f, c, C, D0)
    # Fejer tent comparison
    g_tent = np.ones(M)
    margin_tent = margin_from_f(f_from_g(g_tent), c, C, D0)
    # integer-rounded weights (certificate shape), scale 10000
    g_int = np.maximum(0, np.round(g * 10000)).astype(int)
    margin_int = margin_from_f(f_from_g(g_int.astype(float)), c, C, D0)
    return dict(T=M * h, M=M, D0=D0, margin=margin, lam=lam,
                margin_tent=margin_tent, margin_int=margin_int,
                g=g, g_int=g_int, f=f, c=c, C=C,
                min_g=float(np.min(g)), pole=4.0 * h * (0.5 + np.sum(f[1:M])))


def self_test():
    fd = field_data(12)
    assert (fd["n"], fd["B"], fd["d"], fd["ker_upper"]) == (23, 2, 8, 7)
    r = optimize(fd["n"], fd["d"], fd["logdisc"], M=28, h=0.5)
    # Perron positivity + Rayleigh identity
    assert r["min_g"] > 0, r["min_g"]
    assert abs(r["margin"] - (-r["D0"] + r["C"] + r["lam"])) < 1e-9
    # f shape: f0=1, support, decreasing-ish endpoints
    assert abs(r["f"][0] - 1.0) < 1e-12 and r["f"][-1] == 0.0
    assert np.all(r["f"] >= -1e-12) and np.all(r["f"] <= 1.0 + 1e-12)
    # scale invariance + random weights never beat optimum (mutation)
    rng = np.random.default_rng(20261221)
    c, C, D0 = r["c"], r["C"], r["D0"]
    for _ in range(200):
        g = rng.random(28) ** 2
        m = margin_from_f(f_from_g(g), c, C, D0)
        assert m <= r["margin"] + 1e-9, (m, r["margin"])
    assert abs(margin_from_f(f_from_g(3.7 * r["g"]), c, C, D0)
               - r["margin"]) < 1e-9
    # tent is a feasible point, optimum >= tent; integer rounding close
    assert r["margin"] >= r["margin_tent"]
    assert abs(r["margin_int"] - r["margin"]) < 0.01
    # D0 offset sensitivity is exact shift
    r2 = optimize(fd["n"], fd["d"], fd["logdisc"], M=28, h=0.5, d0_offset=2)
    assert abs((r2["margin"] - r["margin"]) - 1.0) < 1e-9
    print(f"RESULT bddf_test_function self_test=1 t=12 T={r['T']:.1f} "
          f"margin={r['margin']:.4f} margin_tent={r['margin_tent']:.4f} "
          f"margin_int={r['margin_int']:.4f} min_g={r['min_g']:.4f} "
          f"mutations_ok=1 delta_paid=0")
    return 0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--scan", action="store_true",
                    help="all t=9..19, first T with proxy margin>0 and >1")
    ap.add_argument("--t", type=int, default=12)
    ap.add_argument("--T", type=float, default=14.0)
    ap.add_argument("--h", type=float, default=0.5)
    ap.add_argument("--d0-offset", type=float, default=None)
    a = ap.parse_args()
    if a.self_test:
        return self_test()
    if a.scan:
        for t in range(9, 20):
            fd = field_data(t)
            first0 = first1 = None
            for Mi in range(8, 97):
                r = optimize(fd["n"], fd["d"], fd["logdisc"], Mi, a.h,
                             d0_offset=a.d0_offset)
                if first0 is None and r["margin"] > 0:
                    first0 = r
                if r["margin"] > 1.0:
                    first1 = r
                    break
            def fmt(r):
                return ("none" if r is None else
                        f"T{r['T']:.1f}/B0={math.exp(r['T']):.3g}/"
                        f"m={r['margin']:.3f}/tent={r['margin_tent']:.3f}")
            print(f"RESULT bddf_test_function t={t} n={fd['n']} B={fd['B']} "
                  f"d={fd['d']} first_margin_pos={fmt(first0)} "
                  f"first_margin_gt1={fmt(first1)} proxy=1 delta_paid=0")
        return 0
    fd = field_data(a.t)
    M = int(round(a.T / a.h))
    r = optimize(fd["n"], fd["d"], fd["logdisc"], M, a.h,
                 d0_offset=a.d0_offset)
    print(f"t={a.t} n={fd['n']} B={fd['B']} d={fd['d']} T={r['T']:.2f} "
          f"B0={math.exp(r['T']):.6g} D0={r['D0']:.4f} pole={r['pole']:.4f}")
    print("g_opt=" + ",".join(f"{v:.6f}" for v in r["g"]))
    print("g_int10000=" + ",".join(str(int(v)) for v in r["g_int"]))
    print("f_nodes=" + ",".join(f"{v:.6f}" for v in r["f"]))
    print(f"RESULT bddf_test_function t={a.t} n={fd['n']} B={fd['B']} "
          f"d={fd['d']} T={r['T']:.2f} B0={math.exp(r['T']):.6g} "
          f"margin_proxy={r['margin']:.4f} margin_tent={r['margin_tent']:.4f} "
          f"margin_int={r['margin_int']:.4f} min_g={r['min_g']:.4f} "
          f"proxy=1 exact_constants_owed=1 delta_paid=0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
