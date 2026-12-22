#!/usr/bin/env python3
"""Lane129 moonshot258 -- Phi_d factor-curve Chabauty bypass at C19.

NOTE numbering collision: drafts/moonshot258.py (parallel lane, cubic-field
points, crashed) already exists; this lane's assigned files are
drafts/lane129_moonshot258.{py,md} and the mechanism is different.

State: H2 OPEN, closes=0, delta_paid=t9 only, C19 span 5/6 gap c5+c6=1,
GRH=1 (STATUS lane127+128 fold).  Equation x^2+x+1 = R_38(y).

Mechanism (factorwise Eisenstein norm -> genus-8 factor curves):
  R_38(y) = Phi_2(y) Phi_19(y) Phi_38(y)
          = (y+1)(1+y+...+y^18)(1-y+y^2-...+y^18).
  x^2+x+1 = N_{Z[omega]}(x-omega).  For inert p=2 mod 3, v_p(N(alpha))
  is even.  Pairwise gcds: gcd(y+1,Phi_19)=1, gcd(Phi_19,Phi_38)=1,
  gcd(y+1,Phi_38) | 19 (19=1 mod 3, split).  Hence an inert p divides
  at most one factor, so EACH factor has even inert valuations, i.e.
  each factor is itself an Eisenstein norm (positive for y>=2; y<=-2
  gives R_38(y)<0<=x^2+x+1, y=-1,0,1 trivial/excluded).
  Phi_2: y+1=a^2+a+1 (pronic, known).  New: Phi_19(y) and Phi_38(y)
  norms give rational points on genus-8 hyperelliptic curves
    D19: X^2 = 4*Phi_19(y)-3,   D38: X^2 = 4*Phi_38(y)-3
  (norm n=a^2+a+1 iff 4n-3=(2a+1)^2; conversely X^2=4n-3, X odd,
  gives a=(X-1)/2).  If rank Jac(D) < 8 for either D, Chabauty-Coleman
  on D determines its rational y-values, hence all H2 y at t=19,
  bypassing C19 span gap 5/6, delta_class/GRH, and Coleman saturation.
  Distinctness: theories/t23 M4 proposed Phi_d factor curves at t18
  (Selmer test) but grep shows no moonshot executed it; moonshot242
  only sieved A=R_t,B=y^t+1 densities; 226-228 reciprocity/CF locks;
  pronic route is the Phi_2 factor only.  This executes the prime-t=19
  case with explicit map + rank gate.

Pre-registered gate (cheap kill test):
  Nagao rank estimate  r(N) = -(1/log N) sum_{50<p<=N} a_p log p / p,
  a_p = p+1-#C(F_p) exact via Legendre sums, N=20000 (also 1k/5k).
  Calibration on known ranks: E11a r0, E37a r1, E389a r2, C13 r2
  (span=kerDim=2), C19 r in [5,6] (span5/ker6), t12 r in [5,7].
  LIVE iff calibration max |err|<=1.6 (C19/t12 vs interval) AND
  min(r_D19, r_D38) <= 6.5 at N=20000 (margin >=1.5 below genus 8).
  KILLED otherwise (both estimates >=~7.5, or calibration unreliable).
  D38 is Q-isomorphic to D19 via y->-y (Phi_38(y)=Phi_19(-y)), so the
  two conditions are points at y and -y on the SAME genus-8 curve.
  Smoothed Nagao (weights logp/p*(1-logp/logN)) printed as post-hoc
  diagnostic only; verdict uses the pre-registered raw gate above.
  Plus exact rational-point search on D19/D38, |y|<=10^6 (sieve+isqrt),
  and exact gcd/factorisation checks.  Nagao is heuristic: LIVE means
  "staff a real rank bound (2-descent/Selmer) on D", not a proof.
No Lean, no commit, no Magma.  Stdlib + numpy only.
"""
import math
from math import gcd, isqrt, log
import numpy as np

def primes_upto(n):
    sieve = bytearray(b"\x01") * (n + 1)
    sieve[0:2] = b"\x00\x00"
    for i in range(2, isqrt(n) + 1):
        if sieve[i]:
            sieve[i*i::i] = b"\x00" * len(sieve[i*i::i])
    return [i for i in range(n + 1) if sieve[i]]

def phi19(y):  # exact int
    return sum(y**i for i in range(19))
def phi38(y):
    return sum((-1)**i * y**i for i in range(19))

# --- exact structural checks ---
checks = []
for y in range(2, 2001):
    a, b, c = y + 1, phi19(y), phi38(y)
    assert a * b * c == sum(y**i for i in range(38)), y
    assert gcd(a, b) == 1 and gcd(b, c) == 1 and gcd(a, c) in (1, 19), y
checks.append("factorisation+gcds y=2..2000 PASS (gcd(a,c) in {1,19})")
# norm equivalence sanity: n=a^2+a+1 iff 4n-3 odd square
for a in range(-500, 501):
    n = a*a + a + 1
    assert isqrt(4*n - 3)**2 == 4*n - 3
checks.append("norm<->X^2=4n-3 sanity PASS")
# separability of D19/D38 polys mod 101 (=> separable over Q, genus 8)
def poly_mod_gcd_deg(f, g, p):
    f = [c % p for c in f]; g = [c % p for c in g]
    def deg(h):
        h = h[:]
        while len(h) > 1 and h[-1] % p == 0: h.pop()
        return len(h) - 1, h
    while True:
        dg, g = deg(g)
        if dg == 0: return 0
        # f mod g
        df, f = deg(f)
        inv = pow(g[-1], -1, p)
        while df >= dg and not (df == 0 and f[0] % p == 0):
            coef = f[-1] * inv % p; sh = df - dg
            for i in range(dg + 1):
                f[sh + i] = (f[sh + i] - coef * g[i]) % p
            df, f = deg(f)
        f, g = g, f
for name, coeffs in [("D19", [1]*19), ("D38", [(-1)**i for i in range(19)])]:
    f = [4*c for c in coeffs]; f[0] -= 3
    fp = [i*f[i] for i in range(1, len(f))]
    assert poly_mod_gcd_deg(f, fp, 101) == 0, name
checks.append("D19/D38 separable mod101 PASS (deg18, genus8, 2 infinities)")

# --- a_p via numpy Legendre sums ---
# curve spec: (coeffs low->high, n_infinities)
def coeffs_D(sign):  # X^2 = 4*sum sign^i y^i - 3, i=0..18
    c = [4 * (sign**i) for i in range(19)]; c[0] -= 3; return c
def coeffs_C(t):     # X^2 = 1+4y+...+4y^{2t-1}
    return [1] + [4]*(2*t - 1)
CURVES = {
    "E11a_r0":  ([0, -1, 0, 1], 1),          # y^2=x^3-x^2-10x-20? use 11a3: y^2+y=x^3-x^2-10x-20 -> complete square below instead
    "E37a_r1":  ([0, -1, 0, 1], 1),
    "E389a_r2": ([0, -1, 0, 1], 1),
}
# Use simple models with known rank: 11a: y^2=x^3-432? no. Use:
#  r0: y^2=x^3-x (rank0, CM) ; r1: y^2=x^3-2 (rank1); r2: y^2=x^3-25x? rank?
# Safer textbook: 37a1 y^2+y=x^3-x (r1), 389a1 y^2+y=x^3+x^2-2x (r2),
# 11a1 y^2+y=x^3-x^2-10x-20 (r0).  Complete square: Y=2y+1 => Y^2=4f+1.
def ell(fcoeffs):  # f = x^3+... for y^2+y=f(x)
    c = [4*v for v in fcoeffs]; c[0] += 1; return c
CURVES = {
    "E11a_r0":  (ell([-20, -10, -1, 1]), 1),
    "E37a_r1":  (ell([0, -1, 0, 1]), 1),
    "E389a_r2": (ell([0, -2, 1, 1]), 1),
    "C13_r2":   (coeffs_C(13), 1),
    "C19_r5-6": (coeffs_C(19), 1),
    "t12_r5-7": (coeffs_C(12), 1),
    "D19_g8":   (coeffs_D(1), 2),
    "D38_g8":   (coeffs_D(-1), 2),
}
PRIMES = [p for p in primes_upto(20000) if p > 50]
def ap_list(coeffs, ninf):
    out = []
    for p in PRIMES:
        y = np.arange(p, dtype=np.int64)
        acc = np.zeros(p, dtype=np.int64)
        for c in reversed(coeffs):
            acc = (acc * y + (c % p)) % p
        leg = np.zeros(p, dtype=np.int64)
        sq = (np.arange(1, p, dtype=np.int64)**2) % p
        leg[sq] = 1
        nz = acc != 0
        s = int(np.where(nz, np.where(leg[acc] == 1, 1, -1), 0).sum())
        # #C = p + s + ninf ; a_p = p+1-#C = 1-ninf-s
        out.append(1 - ninf - s)
    return out

def nagao(aps, N):
    tot = sum(-a * log(p) / p for p, a in zip(PRIMES, aps) if p <= N)
    return tot / log(N)

def nagao_smooth(aps, N):
    # weighted average of -a_p, weights (log p)/p * (1-log p/log N)
    num = den = 0.0
    for p, a in zip(PRIMES, aps):
        if p > N: break
        w = log(p)/p * (1 - log(p)/log(N))
        num += w * (-a); den += w
    return num/den

results = {}
for name, (coeffs, ninf) in CURVES.items():
    aps = ap_list(coeffs, ninf)
    results[name] = {N: nagao(aps, N) for N in (1000, 5000, 20000)}
    results[name]["smooth20k"] = nagao_smooth(aps, 20000)
    print(f"{name:10s} Nagao N=1k {results[name][1000]:6.3f}  "
          f"5k {results[name][5000]:6.3f}  20k {results[name][20000]:6.3f}  "
          f"smooth20k {results[name]['smooth20k']:6.3f}")

known = {"E11a_r0": (0, 0), "E37a_r1": (1, 1), "E389a_r2": (2, 2),
         "C13_r2": (2, 2), "C19_r5-6": (5, 6), "t12_r5-7": (5, 7)}
def interval_err(v, lo, hi):
    return max(lo - v, v - hi, 0.0)
cal_err = max(interval_err(results[k][20000], lo, hi) for k, (lo, hi) in known.items())
smooth_err = max(interval_err(results[k]["smooth20k"], lo, hi) for k, (lo, hi) in known.items())
print(f"calibration max interval err @20k raw={cal_err:.3f} smooth={smooth_err:.3f}")

# --- exact point search D19/D38 |y|<=10^6 ---
def point_search(sign, bound=10**6):
    ys = np.arange(-bound, bound + 1, dtype=np.int64)
    alive = np.ones(len(ys), dtype=bool)
    coeffs = coeffs_D(sign)
    for p in primes_upto(100):
        if p == 2: continue
        r = np.arange(p, dtype=np.int64)
        acc = np.zeros(p, dtype=np.int64)
        for c in reversed(coeffs):
            acc = (acc * r + (c % p)) % p
        leg = np.zeros(p, dtype=np.int64)
        leg[(np.arange(1, p, dtype=np.int64)**2) % p] = 1
        bad = (acc != 0) & (leg[acc] == 0)
        if bad.any():
            alive &= ~bad[ys % p]
    surv = ys[alive]
    pts = []
    for y in surv.tolist():
        n = phi19(y) if sign == 1 else phi38(y)
        v = 4*n - 3
        if v >= 0 and isqrt(v)**2 == v:
            pts.append((y, isqrt(v)))
    return len(surv), pts

for name, sign in [("D19", 1), ("D38", -1)]:
    nsurv, pts = point_search(sign)
    print(f"{name} point search |y|<=1e6: sieve survivors={nsurv} points(y,X)={pts}")

for c in checks: print("check", c)
dmin = min(results["D19_g8"][20000], results["D38_g8"][20000])
live = cal_err <= 1.6 and dmin <= 6.5
print(f"RESULT moonshot258 factor_curve_chabauty_C19 "
      f"nagao_D19={results['D19_g8'][20000]:.3f} nagao_D38={results['D38_g8'][20000]:.3f} "
      f"smooth_D19={results['D19_g8']['smooth20k']:.3f} "
      f"cal_err={cal_err:.3f} smooth_cal_err={smooth_err:.3f} genus=8 "
      f"verdict={'LIVE' if live else 'KILLED_at_gate'} "
      f"closes=0 delta_paid=0 span_C19=5/6")
