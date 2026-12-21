#!/usr/bin/env python3
"""Exact BDDF/Miller ceiling + density estimate of max split-prime weight W.

Setup (per t=9..19): K=Q[z]/(g_{2t}), n=2t-1, signature (1,t-1), r1=1.
Honest slack B = threshold - kerDimUpper from Selmer export JSONs
(t16 B=8, t17 B=7; NOT kerDim-based 10/9).  Putative failure
delta_class > B gives a quotient (Z/2)^{B+1} of Cl_S(K)/H_known, i.e. an
unramified (outside S; S-ideals are trivial in Cl_S) extension L/K of
degree d=2^{B+1} in which every prime ideal of norm <= B0 whose class lies
in H_known -- in particular every factor-base prime ideal, under the
assumption that the factor base does not generate modulo H_known -- splits
completely.  This script prices that contradiction; it proves nothing
(delta_paid=0): W below is a density ESTIMATE, a proof must sum the actual
prime ideals of K.

CEILING (verified constants).  Hughes 2612.01388 Lemma (BDDF Math.Comp.
77 (2008) 1185-1197, sec.5 eqs.(18),(20),(21); Miller Acta Arith. 164
(2014) secs.4-5): for f even, f(0)=1, autocorrelation (nonnegative Fourier
transform), F(x)=f(x)/cosh(x/2) in Weil's explicit formula for zeta_L,
discarding nonnegative zero contributions and non-split prime terms,

  W := sum_{split p} sum_{m>=1} 4 log Q/(Q^m+1) f(m log Q),  Q=Np,
  W <= log|D_K| - n(gamma+log(4pi)) - r1
       + int_0^inf (1-f(x)) H(x) dx + (4 int_0^inf f(x) dx)/d,
  H(x) = n/sinh(x) + r1/(1+cosh(x)).

Generalisation check: Hughes has n=24, r1=2, hence D0=log|D_K|
-24(gamma+log(4pi))-2 and H=24/sinh(x)+2/(1+cosh(x)); reproduced below
(D0=44.9621 / 51.2331 for disc 2^36 3^28 23^{21,23}, matching Hughes
D0<44.963 / <51.234).  *** The "-2" is -r1, not a universal constant. ***
Here r1=1, so the term is -1 and H=n/sinh(x)+1/(1+cosh(x)); using -2
would lower the ceiling by 1 and is NOT justified.  Division by d uses
log|D_L|=d log|D_K| (unramified), n_L=d n, r1_L=d r1_K (real place splits:
narrow=ordinary class group when r1=1, since alpha and -alpha generate the
same ideal and one is positive at the sole real place), H_L=d H_K, and d
copies of each split prime.  Pole term: 4 int_0^inf f, divided by d.

TEST FUNCTION.  Tent autocorrelation f_S(x)=max(0,1-|x|/S) (autocorrelation
of a rectangle), support [-S,S], f(0)=1, pole 4 int_0^inf f = 2S.
Two pricings, L=log B0:
  (a) literal tent: S=T=L (support = log cutoff, as in the pasted brief);
  (b) support-optimised tent: S=sqrt(d) L, maximising the main-term slope
      4(1-1/sqrt(d)) per unit L within the tent family (Hughes/Jaswal
      optimised coefficients can improve constants further; not computed).
(a) alone grossly overstates B0 for large d; (b) is the BDDF/Miller regime.

W ESTIMATE (density, not proof).  If ALL prime ideals of norm <= e^L split:
main term from degree-1 ideals, m=1: sum_p r_p 4 logp/(p+1) f(logp) with
r_p=#roots of g mod p replaced by its average 1, giving
4 int_0^L f(x) dx + 4 C_M - 4 sum_p logp/(p(p+1)) f(logp),
C_M = lim (sum_{p<=x} logp/p - log x) = -(gamma+sum_p logp/(p(p-1)))
    = -1.3325820758...
plus k>=2 terms (degree-f ideals, exponent m, fm=k, expected count
a_f=1/f heuristic, f<=n): tau_{<=n}(k) sum_p 4 logp/(p^k+1) f(k logp).
Actual r_p / a_f for this K, and the K-Mertens constant, shift W by O(1);
treat B0 as order-of-magnitude (factor of a few), exact W requires summing
actual prime ideals (factor g mod p, p<=B0).

No git/Lean/heavy CAS.  RESULT per t, summary last.
Friction: pasted brief used rd ~1.65-1.97x too small, kerDim slack at
t16/t17, and support=log-cutoff tent; all three distort B0 by orders of
magnitude.  Rule: honest B and exact fieldDisc from exports, -r1 not -2,
and always price support-optimised f alongside literal tent.
"""
import bisect, json, math, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GAMMA = 0.5772156649015328606
C_M = -1.3325820758007032  # Mertens: sum_{p<=x} logp/p - log x limit
PMAX = 2_000_000           # correction prime sums; tails < 1e-4

def sieve(n):
    bs = bytearray(b"\x01") * (n + 1); bs[0:2] = b"\x00\x00"
    for i in range(2, int(n ** .5) + 1):
        if bs[i]:
            bs[i*i::i] = b"\x00" * (((n - i*i) // i) + 1)
    return [i for i in range(n + 1) if bs[i]]

PRIMES = sieve(PMAX)
LOGP = [math.log(p) for p in PRIMES]

def _prefix(vals):
    out = [0.0]
    for v in vals: out.append(out[-1] + v)
    return out

# Correction prefix sums: sum_{lp<S} a_p (1-lp/S) via PA, PB.
_A = [lp/(p*(p+1)) for p, lp in zip(PRIMES, LOGP)]
PA, PB = _prefix(_A), _prefix([a*lp for a, lp in zip(_A, LOGP)])
# Per k>=2: (k*lp list, prefix of c=4lp/(p^k+1), prefix of c*k*lp).
KCORR = {}
for _k in range(2, 41):
    xs, cs = [], []
    for p, lp in zip(PRIMES, LOGP):
        if p > 100000 and _k >= 3: break
        xs.append(_k*lp); cs.append(4*lp/(p**_k + 1))
    KCORR[_k] = (xs, _prefix(cs), _prefix([c*x for c, x in zip(cs, xs)]))

def f_tent(x, S):
    return max(0.0, 1.0 - x / S) if x >= 0 else f_tent(-x, S)

def int_f(L, S):
    """int_0^L f_S(x) dx, tent."""
    if L <= S:
        return L - L * L / (2 * S)
    return S / 2

def h_integral(n, S):
    """int_0^inf (1-f_S(x)) (n/sinh x + 1/(1+cosh x)) dx, adaptive Simpson."""
    def g(x):
        if x == 0.0:
            return n / S
        return (1.0 - f_tent(x, S)) * (n / math.sinh(x) + 1.0 / (1.0 + math.cosh(x)))
    def simp(a, b, fa, fb, fm):
        return (b - a) * (fa + 4 * fm + fb) / 6
    def adapt(a, b, eps, fa, fb, fm, whole, depth):
        m = (a + b) / 2
        lm, rm = (a + m) / 2, (m + b) / 2
        flm, frm = g(lm), g(rm)
        left = simp(a, m, fa, fm, flm); right = simp(m, b, fm, fb, frm)
        if depth <= 0 or abs(left + right - whole) <= 15 * eps:
            return left + right + (left + right - whole) / 15
        return (adapt(a, m, eps/2, fa, fm, flm, left, depth-1)
                + adapt(m, b, eps/2, fm, fb, frm, right, depth-1))
    X = max(S, 60.0)
    total = 0.0
    for a, b in [(0.0, 1.0), (1.0, 10.0), (10.0, X)]:
        fa, fb, fm = g(a), g(b), g((a + b) / 2)
        total += adapt(a, b, 1e-10, fa, fb, fm, simp(a, b, fa, fb, fm), 24)
    return total

def correction(n, S):
    """O(1) density correction to W main term (see docstring)."""
    corr = 4 * C_M
    i = bisect.bisect_left(LOGP, S)
    corr -= 4 * (PA[i] - PB[i] / S)
    for k in range(2, 41):
        tau = sum(1 for f in range(1, min(n, k) + 1) if k % f == 0)
        xs, pc, pcx = KCORR[k]
        j = bisect.bisect_left(xs, S)
        corr += tau * (pc[j] - pcx[j] / S)
    return corr

def ceiling(D0, n, d, S):
    return D0 + h_integral(n, S) + 2 * S / d

def w_est(n, L, S):
    return 4 * int_f(L, S) + correction(n, S)

def solve_L(n, d, D0, mode):
    """Smallest L with W_est(L) >= ceiling; S=L (tent) or sqrt(d)L (opt)."""
    def F(L):
        S = L if mode == "tent" else math.sqrt(d) * L
        return w_est(n, L, S) - ceiling(D0, n, d, S)
    lo, hi = 0.5, 4.0
    while F(hi) < 0:
        lo, hi = hi, hi * 1.5
        assert hi < 500, (n, d, mode)
    for _ in range(45):
        mid = (lo + hi) / 2
        if F(mid) < 0: lo = mid
        else: hi = mid
    L = (lo + hi) / 2
    S = L if mode == "tent" else math.sqrt(d) * L
    return L, S, w_est(n, L, S), ceiling(D0, n, d, S), correction(n, S)

def export(t):
    p = ROOT / (f"drafts/c{t}_selmer_export.json" if t in (13, 19)
                else f"drafts/t{t}_selmer_fast_v3.json")
    return json.loads(p.read_text())

def self_test():
    # Hughes D0 reproduction (n=24, r1=2): -2 = -r1
    for e23, expect in [(21, 44.9621), (23, 51.2331)]:
        logD = 36*math.log(2) + 28*math.log(3) + e23*math.log(23)
        D0 = logD - 24*(GAMMA + math.log(4*math.pi)) - 2
        assert abs(D0 - expect) < 1e-3, (D0, expect)
    # tent pole: 4 int_0^inf f_S = 2S
    assert abs(4*int_f(1e9, 7.0) - 14.0) < 1e-12
    # H integral: brute Simpson cross-check, n=17 S=10
    N = 200000; X = 60.0; h = X/N; s = 0.0
    for i in range(N+1):
        x = i*h
        gx = 17/10 if x == 0 else (1-f_tent(x,10))*(17/math.sinh(x)+1/(1+math.cosh(x)))
        s += gx * (1 if i in (0,N) else (4 if i % 2 else 2))
    assert abs(s*h/3 - h_integral(17, 10.0)) < 1e-6
    # correction is O(1), negative-ish
    c = correction(17, 20.0)
    assert -4 < c < 2, c
    print(f"self_test ok hughes_D0=44.9621/51.2331 corr_n17_S20={c:.3f}")

def main():
    self_test()
    rows = []
    for t in range(9, 20):
        e = export(t); n = e["degree"]; assert n == 2*t - 1
        B = e["threshold"] - e["kerDimUpper"]; d = 2 ** (B + 1)
        logD = math.log(abs(int(e["fieldDisc"])))
        rd = math.exp(logD / n)
        D0 = logD - n*(GAMMA + math.log(4*math.pi)) - 1  # -r1, r1=1
        Lt, St, Wt, Ct, corrt = solve_L(n, d, D0, "tent")
        Lo, So, Wo, Co, corro = solve_L(n, d, D0, "opt")
        feas = "B0le1e7" if math.exp(Lo) <= 1e7 else ("B0le1e9" if math.exp(Lo) <= 1e9 else "B0gt1e9")
        rows.append((t, Lo))
        print(f"RESULT bddf_exact t={t} n={n} B={B} d={d} rd={rd:.2f} "
              f"logD={logD:.3f} D0={D0:.3f} minus_r1=1 "
              f"T_tent={Lt:.2f} B0_tent={math.exp(Lt):.3g} "
              f"L_opt={Lo:.2f} S_opt={So:.1f} B0_opt={math.exp(Lo):.3g} "
              f"W_opt={Wo:.2f} ceil_opt={Co:.2f} corr_opt={corro:.2f} "
              f"slope_opt={4*(1-1/math.sqrt(d)):.3f} feas={feas} "
              f"west=density_estimate delta_paid=0")
    easy = [t for t, Lo in rows if math.exp(Lo) <= 1e7]
    mid = [t for t, Lo in rows if 1e7 < math.exp(Lo) <= 1e9]
    hard = [t for t, Lo in rows if math.exp(Lo) > 1e9]
    print(f"RESULT bddf_exact_summary rows={len(rows)} "
          f"B0opt_le1e7={','.join(map(str,easy)) or 'none'} "
          f"B0opt_1e7_1e9={','.join(map(str,mid)) or 'none'} "
          f"B0opt_gt1e9={','.join(map(str,hard)) or 'none'} "
          f"minus_term=-r1=-1_not_-2 west_is_estimate=1 delta_paid=0")
    return 0

if __name__ == "__main__":
    sys.exit(main())
