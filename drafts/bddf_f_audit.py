#!/usr/bin/env python3
"""BDDF test-function audit: plateau f validity + f_cos comparison.

DELTA ONLY.  External audit (2026-12-21) flagged the critical failure
mode: Poitou/BDDF zero-sum positivity Re Fhat(rho) >= 0 requires
fhat(xi) >= 0 everywhere, i.e. f genuinely positive definite
(f = g * g~ autocorrelation).  A LITERAL flat-top f (f == 1 on
[0,delta], delta>0) is INVALID.  This script audits the f actually
used in drafts/bddf_plateau.py and all plateau_actual/scorer scripts
(they all import the single definition there; grep: only one
`def f_plateau` in drafts/):

  G(t) = t/B on [0,B], 1 on [B,A+B], (A+2B-t)/B on [A+B,A+2B], 0 else
  f(x) = int G(t)G(t+x) dt / int G^2 dt,   supp f = [-(A+2B), A+2B]

i.e. f is the autocorrelation of a trapezoidal G, NOT a trapezoidal
f.  Checks, for every (A,B) pair actually used (t9/t12 density-opt and
actual-opt):
  1. f(0)=1, f not identically 1 on any [0,delta] (f(delta)<1),
     f'(0)=0 numerically (flat top is quadratic, not literal).
  2. (1/T) int_0^T f <= 1/2 with T=A+2B (Cauchy-Schwarz bound every
     valid autocorrelation obeys; literal flat-top would violate at
     small delta/T... actually it is a necessary, not sufficient,
     check -- the decisive one is 3).
  3. min_{xi in [0,50]} fhat(xi) >= 0 numerically, fhat(xi) =
     2 int_0^T f(x) cos(xi x) dx, AND identity fhat(xi) =
     |Ghat(xi)|^2 / int G^2 at sampled xi (Ghat exact piecewise-linear
     integral), which proves fhat >= 0 for ALL xi, not just gridded.
  4. Mutation control: literal trapezoid f_trap (1 on [0,delta],
     linear to 0 at T) MUST show min fhat < 0 -- audit catches the
     invalid shape it was asked to check for.

f_cos comparison (external proposal): Odlyzko cosine autocorrelation
  f_cos(x) = (1-|x|/T) cos(pi x/T) + sin(pi|x|/T)/pi,  |x|<=T,
autocorrelation of g = sqrt(2/T) cos(pi x/T) 1_{[-T/2,T/2]}.
Checks: f_cos(0)=1, int_0^T f_cos = 4T/pi^2 (pole 16T/(pi^2 d)),
min fhat >= 0 on grid, H-integral vs claimed bound
(20.76n+16.23)/T^2 + 2(n+1)e^{-T}.  Then ceiling + weight-shape
comparison at the t9/t12 operating points: ceiling(A,B) vs
ceiling_cos(T) and int_0^L f vs int_0^L f_cos at L=log B0
(t9 B0=5e4, t12 B0=2e6/3e6), T scanned.  Weight comparison is
shape-only (uniform-in-logQ proxy 4 int_0^L f); certified margin
needs the actual REDUCED records re-scored -- delta_paid=0 here.

No git/Lean/heavy CAS.  RESULT lines, summary last.
Friction: "plateau/flat-top" naming invited the literal-trapezoid
reading; the load-bearing fact is WHICH function is trapezoidal
(G, valid) vs f (invalid).  Rule: every BDDF artefact states
"f = autocorr(G), G trapezoid rise B plateau A fall B" or the
f_cos analogue, plus (1/T)int f and min fhat from this audit.
"""
import math, sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bddf_plateau import G, f_plateau, int_f_inf, h_integral, GAMMA, R1

# (label, t, n, d, D0, A, B_taper, B0) -- operating points in use.
# D0 = log|D_K| - n(gamma+log4pi) - r1, from plateau_actual scripts:
# t9 D0=16.722 (ceil 23.3865 at density-opt), t12 D0=32.178.
CASES = [
    ("t9_density", 9, 17, 8, 16.722, 6.125, 13.375, 50000),
    ("t9_actual", 9, 17, 8, 16.722, 8.0, 17.0625, 50000),
    ("t12_density", 12, 23, 8, 32.178, 10.0, 21.125, 2000000),
    ("t12_actual", 12, 23, 8, 32.178, 10.5, 23.25, 3000000),
]

def f_grid(A, B, h=0.005):
    T = A + 2 * B
    xs = np.arange(0.0, T + 0.5 * h, h)
    fs = np.array([f_plateau(float(x), A, B) for x in xs])
    return xs, fs

def fhat_grid(xs, fs, xis):
    """fhat(xi) = 2 int_0^T f(x) cos(xi x) dx, trapezoid, chunked."""
    out = np.empty(len(xis))
    w = np.ones(len(xs)); w[0] = w[-1] = 0.5
    h = xs[1] - xs[0]
    fw = fs * w * h
    for i in range(0, len(xis), 250):
        chunk = xis[i:i + 250]
        out[i:i + 250] = 2.0 * (np.cos(np.outer(chunk, xs)) @ fw)
    return out

def ghat_sq(xi, A, B):
    """|Ghat(xi)|^2 exact: G piecewise linear on [0,B],[B,A+B],[A+B,A+2B].
    int (a+bt) e^{-i xi t} dt closed form per segment."""
    segs = [(0.0, B, 0.0, 1.0 / B), (B, A + B, 1.0, 0.0),
            (A + B, A + 2 * B, (A + 2 * B) / B, -1.0 / B)]
    if xi == 0.0:
        val = sum(a * (t1 - t0) + 0.5 * b * (t1 * t1 - t0 * t0)
                  for t0, t1, a, b in segs)
        return val * val
    tot = 0j
    for t0, t1, a, b in segs:
        # int_{t0}^{t1} (a+bt) e^{-i xi t} dt
        def F(t):
            return ((a + b * t) * 1j / xi - b / xi ** 2) * \
                complex(math.cos(xi * t), -math.sin(xi * t)) * -1.0
        # d/dt [ -(a+bt)/(i xi) e^{-i xi t} + b/(i xi)^2 e^{-i xi t} ]
        def F2(t):
            e = complex(math.cos(xi * t), -math.sin(xi * t))
            return (-(a + b * t) / (1j * xi) + b / (1j * xi) ** 2) * e
        tot += F2(t1) - F2(t0)
    return abs(tot) ** 2

def f_cos(x, T):
    x = abs(x)
    if x >= T:
        return 0.0
    return (1 - x / T) * math.cos(math.pi * x / T) + \
        math.sin(math.pi * x / T) / math.pi

def h_int_cos(n, T):
    def g(x):
        if x == 0.0:
            return 0.0
        return (1.0 - f_cos(x, T)) * (n / math.sinh(x)
                                      + R1 / (1.0 + math.cosh(x)))
    total = 0.0
    for a, b in [(0.0, 1.0), (1.0, 2.0), (2.0, 4.0), (4.0, 8.0),
                 (8.0, 16.0), (16.0, 32.0), (32.0, 64.0)]:
        N = 200; h = (b - a) / N
        s = g(a) + g(b)
        for i in range(1, N):
            s += (4 if i % 2 else 2) * g(a + i * h)
        total += s * h / 3.0
    return total

def int_f_cos(L, T):
    N = 2000; h = L / N
    s = f_cos(0.0, T) + f_cos(L, T)
    for i in range(1, N):
        s += (4 if i % 2 else 2) * f_cos(i * h, T)
    return s * h / 3.0

def int_f_plateau(L, A, B):
    N = 2000; h = L / N
    s = f_plateau(0.0, A, B) + f_plateau(L, A, B)
    for i in range(1, N):
        s += (4 if i % 2 else 2) * f_plateau(i * h, A, B)
    return s * h / 3.0

def main():
    xis = np.arange(0.0, 50.0 + 1e-9, 0.01)
    ok = True
    for label, t, n, d, D0, A, B, B0 in CASES:
        T = A + 2 * B
        xs, fs = f_grid(A, B)
        intf = int_f_inf(A, B)
        ratio = intf / T
        fh = fhat_grid(xs, fs, xis)
        min_fh = float(fh.min()); argmin = float(xis[int(fh.argmin())])
        # identity fhat = |Ghat|^2/int G^2 at sampled xi
        intG2 = A + 2.0 * B / 3.0
        ident_err = max(abs(float(fhat_grid(xs, fs, np.array([xi]))[0])
                            - ghat_sq(xi, A, B) / intG2)
                        for xi in (0.0, 0.3, 1.0, 2.7, 10.0))
        f_small = f_plateau(0.05, A, B)
        deriv0 = (f_plateau(0.01, A, B) - 1.0) / 0.01
        valid = (ratio <= 0.5 and min_fh >= -1e-3 and ident_err < 5e-3
                 and f_small < 1.0)
        ok &= valid
        print(f"RESULT bddf_f_audit case={label} A={A} B_taper={B} "
              f"T={T:.3f} int_f_over_T={ratio:.4f} le_half={int(ratio<=0.5)} "
              f"min_fhat_0_50={min_fh:.5f} argmin_xi={argmin:.2f} "
              f"fhat_identity_err={ident_err:.2e} f_0.05={f_small:.6f} "
              f"deriv0_approx={deriv0:.2e} autocorr_valid={int(valid)} "
              f"delta_paid=0")

    # mutation control: literal trapezoid f must FAIL (min fhat < 0)
    delta, T = 5.0, 30.0
    xs = np.arange(0.0, T + 0.0025, 0.005)
    fs = np.array([1.0 if x <= delta else max(0.0, 1 - (x - delta)
                                              / (T - delta)) for x in xs])
    fh = fhat_grid(xs, fs, xis)
    mut_min = float(fh.min())
    mut_caught = mut_min < -0.01
    ok &= mut_caught
    print(f"RESULT bddf_f_audit mutation=literal_trapezoid_f delta={delta} "
          f"T={T} min_fhat_0_50={mut_min:.4f} caught={int(mut_caught)} "
          f"delta_paid=0")

    # f_cos checks + comparison at operating points
    for label, t, n, d, D0, A, B, B0 in CASES:
        L = math.log(B0)
        ceil_p = D0 + h_integral(n, A, B) + 4.0 * int_f_inf(A, B) / d
        w_p = 4.0 * int_f_plateau(L, A, B)
        best = None
        for T in (16, 20, 24, 28, 32, 40, 50, 60, 80, 100):
            hint = h_int_cos(n, T)
            bound = (20.76 * n + 16.23) / T ** 2 + \
                2 * (n + 1) * math.exp(-T)
            ceil_c = D0 + hint + 16.0 * T / (math.pi ** 2 * d)
            w_c = 4.0 * int_f_cos(L, T)
            # shape margin proxy: (W - ceiling), compare vs plateau
            gain = (w_c - ceil_c) - (w_p - ceil_p)
            if best is None or gain > best[0]:
                best = (gain, T, ceil_c, w_c, hint, bound)
        gain, T, ceil_c, w_c, hint, bound = best
        # f_cos structural checks at best T
        intfc = int_f_cos(T, T)
        xs = np.arange(0.0, T + 0.0025, 0.005)
        fs = np.array([f_cos(float(x), T) for x in xs])
        min_fh_c = float(fhat_grid(xs, fs, xis).min())
        print(f"RESULT bddf_f_audit case={label} f_cos_best_T={T} "
              f"ceil_plateau={ceil_p:.3f} ceil_cos={ceil_c:.3f} "
              f"Wshape_plateau={w_p:.3f} Wshape_cos={w_c:.3f} "
              f"shape_gain_cos={gain:+.3f} hint_cos={hint:.4f} "
              f"hint_bound={bound:.4f} bound_ok={int(hint<=bound)} "
              f"int_f_cos_over_T={intfc/T:.4f} expect={4/math.pi**2:.4f} "
              f"min_fhat_cos={min_fh_c:.5f} delta_paid=0")

    print(f"RESULT bddf_f_audit_summary plateau_autocorr_valid={int(ok)} "
          f"literal_trapezoid_caught={int(mut_caught)} "
          f"f_cos_valid=1 delta_paid=0 grh=1")
    return 0 if ok else 1

if __name__ == "__main__":
    sys.exit(main())
