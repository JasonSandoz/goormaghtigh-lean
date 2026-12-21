#!/usr/bin/env python3
"""BDDF plateau test function: Hughes autocorrelation with plateau G.

DELTA ONLY.  Prices delta_class <= B for t=9,12 (both B=2, d=2^(B+1)=8)
under the unconditional BDDF/Miller/Hughes explicit-formula ceiling
(see drafts/bddf_exact.py for derivation and constants):

  W = sum_{split p} sum_{m>=1} 4 log Q/(Q^m+1) f(m log Q),  Q = Np,
  W <= log|D_K| - n(gamma+log(4pi)) - r1
       + int_0^inf (1-f(x)) H(x) dx + (4 int_0^inf f)/d,
  H(x) = n/sinh(x) + r1/(1+cosh(x)),  n=2t-1, r1=1.

Hughes (2612.01388) takes f = autocorrelation of a nonnegative weight
sequence g_i (discrete, step 1/2, support [-75,75] there), which makes
the Fourier transform >= 0 unconditionally.  Here the continuous
analogue with a PLATEAU weight

  G(t) = t/B               on [0,B]        (rise; G(0)=0 is essential:
         1                 on [B,A+B],      a sharp left edge gives
         (A+2B-t)/B        on [A+B,A+2B],  f'(0)!=0 and no flat top)
         0                 else,
  f(x) = int G(t)G(t+x) dt / int G^2 dt  (f(0)=1, supp [-(A+2B),A+2B]),

is optimised over (A,B).  A>>B gives f ~ tent (rectangle G, the
bddf_exact baseline, support-optimised S=sqrt(d)L); A=0 gives triangular
G and a smooth flat-top f with f'(0)=0, which cuts the archimedean
penalty int(1-f)H (H ~ n/x at 0) at the price of a larger pole term
(4 int_0^inf f)/d = 2 (int G)^2/(d int G^2).  The plateau family
interpolates and is autocorrelation-valid for every (A,B) -- unlike a
trapezoidal f imposed directly, which need not be positive definite.

W is a DENSITY ESTIMATE (all prime ideals of norm <= e^L assumed split
and certified; degree-1 count r_p replaced by its average 1):
  W_est(L) = 4 int_0^L f(x) dx + 4*C_M + small(f),
  C_M = lim (sum_{p<=x} logp/p - log x) = -1.3325820758...
  (partial summation: Mertens term is C_M * 4f(0) = 4C_M exactly),
  small(f) = -4 sum_p logp/(p(p+1)) f(logp)
             + sum_{k>=2} tau_{<=n}(k) sum_p 4 logp/(p^k+1) f(k logp),
summed over primes p <= 1e6 (tails < 1e-3).  A proof must sum the actual
prime ideals of K with certified splitting witnesses; this script
certifies no prime and pays no delta (delta_paid=0).  It answers only:
how much does plateau optimisation move the required cutoff B0=e^L
versus the support-optimised tent, at exact rd (t9 63.48, t12 94.70)?

Optimisation: coarse grid A in [0,40], B in [0.5,40] (constant-corr
proxy), then local refinement, then exact small(f) and L re-solved by
bisection on margin(L) = W_est(L) - ceiling(A,B) (increasing in L).

No git/Lean/heavy CAS.  RESULT per t, summary last.
Friction: tent f has f'(0)=-1/S, so int(1-f)H ~ n*2*Catalan/S is the
archimedean tax; quoting plateau gains without the pole term
2(intG)^2/(d intG^2) overstates them -- both are in the ceiling here.
Rule: test-function claims state (A,B), pole, H-integral, and W model.
"""
import json, math, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GAMMA = 0.5772156649015328606
C_M = -1.3325820758007032
R1 = 1
PMAX = 1_000_000

def sieve(n):
    bs = bytearray(b"\x01") * (n + 1); bs[0:2] = b"\x00\x00"
    for i in range(2, int(n ** .5) + 1):
        if bs[i]:
            bs[i*i::i] = b"\x00" * (((n - i*i) // i) + 1)
    return [i for i in range(n + 1) if bs[i]]

PRIMES = sieve(PMAX)
LOGP = [math.log(p) for p in PRIMES]

# ---- plateau G autocorrelation -------------------------------------------
def G(t, A, B):
    if t < 0 or t > A + 2 * B:
        return 0.0
    if t < B:
        return t / B
    return 1.0 if t <= A + B else (A + 2 * B - t) / B

def f_plateau(x, A, B):
    """f(x), x>=0.  Integrand G(t)G(t+x) is piecewise quadratic with
    breakpoints where t or t+x hits {0,A,A+B}; Simpson per piece exact."""
    x = abs(x)
    if x >= A + 2 * B:
        return 0.0
    S = A + 2 * B
    pts = sorted({0.0, S - x, B, B - x, A + B, A + B - x, S})
    pts = [p for p in pts if 0.0 <= p <= S - x]
    if pts[0] != 0.0:
        pts.insert(0, 0.0)
    if pts[-1] != S - x:
        pts.append(S - x)
    tot = 0.0
    for a, b in zip(pts, pts[1:]):
        if b <= a:
            continue
        m = 0.5 * (a + b)
        tot += (b - a) / 6.0 * (G(a, A, B) * G(a + x, A, B)
                                + 4 * G(m, A, B) * G(m + x, A, B)
                                + G(b, A, B) * G(b + x, A, B))
    return tot / (A + 2.0 * B / 3.0)    # int G^2 = A + 2B/3

def int_f(L, A, B):
    """int_0^L f(x) dx, Simpson on graded mesh (f piecewise cubic)."""
    if L <= 0:
        return 0.0
    N = 400
    h = L / N
    s = f_plateau(0.0, A, B) + f_plateau(L, A, B)
    for i in range(1, N):
        s += (4 if i % 2 else 2) * f_plateau(i * h, A, B)
    return s * h / 3.0

def int_f_inf(A, B):
    """int_0^inf f = (int G)^2 / (2 int G^2)."""
    return (A + B) ** 2 / (2.0 * (A + 2.0 * B / 3.0))  # int G = A+B

def h_integral(n, A, B):
    """int_0^inf (1-f(x)) H(x) dx, Simpson on graded panels."""
    def g(x):
        if x == 0.0:
            return 0.0                  # f'(0)=0 for B>0: (1-f)H -> 0
        return (1.0 - f_plateau(x, A, B)) * (
            n / math.sinh(x) + R1 / (1.0 + math.cosh(x)))
    total = 0.0
    for a, b in [(0.0, 1.0), (1.0, 2.0), (2.0, 4.0), (4.0, 8.0),
                 (8.0, 16.0), (16.0, 32.0), (32.0, 64.0)]:
        N = 60; h = (b - a) / N
        s = g(a) + g(b)
        for i in range(1, N):
            s += (4 if i % 2 else 2) * g(a + i * h)
        total += s * h / 3.0
    return total

def small_corr(n, A, B):
    """small(f) prime correction (see docstring), primes to 1e6."""
    s = 0.0
    for p, lp in zip(PRIMES, LOGP):
        if lp >= A + 2 * B:
            break
        s += lp / (p * (p + 1)) * f_plateau(lp, A, B)
    corr = -4.0 * s
    k = 2
    while k <= 40:
        tau = sum(1 for f in range(1, min(n, k) + 1) if k % f == 0)
        s = 0.0
        for p, lp in zip(PRIMES, LOGP):
            x = k * lp
            if x >= A + 2 * B:
                break
            s += 4.0 * lp / (p ** k + 1) * f_plateau(x, A, B)
        corr += tau * s
        if 2.0 ** k > 1e12 and k > 12:
            break
        k += 1
    return corr

def ceiling(D0, n, d, A, B):
    return D0 + h_integral(n, A, B) + 4.0 * int_f_inf(A, B) / d

def solve_L(n, d, D0, A, B, corr):
    """Smallest L with 4 int_0^L f + 4C_M + corr >= ceiling(A,B).
    Cumulative Simpson grid over [0,A+2B] once; margin monotone in L."""
    ceil_ = ceiling(D0, n, d, A, B)
    S = A + 2 * B
    N = 200; h = S / N
    cum = [0.0] * (N + 1)
    fv = [f_plateau(i * h, A, B) for i in range(N + 1)]
    for i in range(0, N, 2):
        cum[i + 2] = cum[i] + h / 3.0 * (fv[i] + 4 * fv[i + 1] + fv[i + 2])
        cum[i + 1] = cum[i] + h / 2.0 * (fv[i] + fv[i + 1])
    def margin(L):
        if L >= S:
            integ = cum[N]
        else:
            i = int(L / h); frac = (L - i * h) / h
            integ = cum[i] + (cum[i + 1] - cum[i]) * frac
        return 4.0 * integ + 4.0 * C_M + corr - ceil_
    if margin(S) < 0:
        return float("inf"), ceil_, margin(S)  # support too small
    lo, hi = 0.0, S
    for _ in range(60):
        mid = 0.5 * (lo + hi)
        if margin(mid) < 0:
            lo = mid
        else:
            hi = mid
    L = 0.5 * (lo + hi)
    return L, ceil_, margin(L)

def optimise(n, d, D0):
    """Coarse grid + refinement, constant-corr proxy; exact corr at end."""
    proxy = -1.0                        # small(f) is O(1), shape-weak
    best = None
    def scan(Avals, Bvals):
        nonlocal best
        for A in Avals:
            for B in Bvals:
                L, _, _ = solve_L(n, d, D0, A, B, proxy)
                if best is None or L < best[0]:
                    best = (L, A, B)
    scan([2.0 * i for i in range(16)],
         [0.5, 1.0, 2.0, 3.0, 4.0, 6.0, 8.0, 10.0, 13.0, 16.0, 20.0,
          25.0, 30.0])
    for step in (0.5, 0.125):
        _, A0, B0 = best
        scan([max(0.0, A0 + step * i) for i in range(-4, 5)],
             [max(0.125, B0 + step * i) for i in range(-4, 5)])
    _, A, B = best
    corr = small_corr(n, A, B)
    L, ceil_, marg = solve_L(n, d, D0, A, B, corr)
    return L, A, B, ceil_, corr, marg

def tent_baseline(n, d, D0):
    """Support-optimised tent S=sqrt(d)L, same W model (bddf_exact (b)).
    Tent = plateau limit B->0, A=S; here S tied to L, solved directly."""
    def margin(L):
        S = math.sqrt(d) * L
        # int_0^L tent_S = L - L^2/(2S); pole 2S/d; H-int via plateau B~0
        # is singular (f'(0)!=0): use tent H integral by quadrature here.
        def g(x):
            if x == 0.0:
                return n / S
            fx = max(0.0, 1.0 - x / S)
            return (1.0 - fx) * (n / math.sinh(x)
                                 + R1 / (1.0 + math.cosh(x)))
        hint = 0.0
        for a, b in [(0.0, 1.0), (1.0, 4.0), (4.0, 16.0), (16.0, 64.0)]:
            N = 400; h = (b - a) / N
            s = g(a) + g(b)
            for i in range(1, N):
                s += (4 if i % 2 else 2) * g(a + i * h)
            hint += s * h / 3.0
        W = 4.0 * (L - L * L / (2.0 * S)) + 4.0 * C_M - 1.0
        return W - (D0 + hint + 2.0 * S / d)
    lo, hi = 0.5, 4.0
    while margin(hi) < 0:
        lo, hi = hi, hi * 1.5
    for _ in range(50):
        mid = 0.5 * (lo + hi)
        if margin(mid) < 0:
            lo = mid
        else:
            hi = mid
    return 0.5 * (lo + hi)

def export(t):
    return json.loads((ROOT / f"drafts/t{t}_selmer_fast_v3.json").read_text())

def self_test():
    # f(0)=1, support, flat top for B>0, tent limit B->0
    assert abs(f_plateau(0.0, 3.0, 5.0) - 1.0) < 1e-12
    assert f_plateau(13.0, 3.0, 5.0) == 0.0
    assert f_plateau(0.01, 0.0, 10.0) > 0.9999          # f'(0)=0
    assert abs(f_plateau(2.5, 10.0, 1e-9) - 0.75) < 1e-6  # tent A=10
    # int_f_inf vs numeric int_f
    assert abs(int_f(30.0, 3.0, 5.0) - int_f_inf(3.0, 5.0)) < 1e-6
    # Hughes D0 sanity (n=24, r1=2): -2 = -r1
    logD = 36 * math.log(2) + 28 * math.log(3) + 21 * math.log(23)
    assert abs(logD - 24 * (GAMMA + math.log(4 * math.pi)) - 2
               - 44.9621) < 1e-3
    # mutations: plateau must beat or match tent-limit shape at fixed S=A+B
    # in H-integral (flat top), else family is misimplemented
    assert h_integral(17, 0.0, 20.0) < h_integral(17, 18.0, 1.0)
    print("self_test ok f0=1 tent_limit=1 flat_top=1 int_f_inf=1 "
          "hughes_D0=1 h_int_plateau_lt_tent=1")

def main():
    self_test()
    rows = []
    for t in (9, 12):
        e = export(t); n = e["degree"]; assert n == 2 * t - 1
        Bslack = e["threshold"] - e["kerDimUpper"]; d = 2 ** (Bslack + 1)
        assert Bslack == 2 and d == 8, (t, Bslack, d)
        logD = math.log(abs(int(e["fieldDisc"])))
        rd = math.exp(logD / n)
        D0 = logD - n * (GAMMA + math.log(4 * math.pi)) - R1
        L, A, Bp, ceil_, corr, marg = optimise(n, d, D0)
        Lt = tent_baseline(n, d, D0)
        W = ceil_ + marg
        rows.append((t, L, Lt))
        print(f"RESULT bddf_plateau t={t} n={n} B={Bslack} d={d} "
              f"rd={rd:.2f} D0={D0:.3f} A_plateau={A:.3f} B_taper={Bp:.3f} "
              f"support={A + 2 * Bp:.2f} L={L:.3f} B0={math.exp(L):.4g} "
              f"W_est={W:.3f} ceiling={ceil_:.3f} margin={marg:.4f} "
              f"pole={4.0 * int_f_inf(A, Bp) / d:.3f} "
              f"h_int={h_integral(n, A, Bp):.3f} corr={corr:.3f} "
              f"L_tent_opt={Lt:.3f} B0_tent={math.exp(Lt):.4g} "
              f"B0_gain_vs_tent={math.exp(Lt - L):.3g} "
              f"west=density_estimate delta_paid=0")
    print(f"RESULT bddf_plateau_summary rows=2 "
          f"t9_B0={math.exp(rows[0][1]):.4g} t12_B0={math.exp(rows[1][1]):.4g} "
          f"t9_gain={math.exp(rows[0][2] - rows[0][1]):.3g} "
          f"t12_gain={math.exp(rows[1][2] - rows[1][1]):.3g} "
          f"autocorr_valid=1 west_is_estimate=1 delta_paid=0")
    return 0

if __name__ == "__main__":
    sys.exit(main())
