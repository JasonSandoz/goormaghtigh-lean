#!/usr/bin/env python3
"""Exact BDDF/Miller ceiling for delta_class, t=9..19. DELTA ONLY.

Math (BDDF Math.Comp.77 (2008) Thm 5.1 / §5, unconditional; Miller/Hughes
application to a putative unramified extension):
  Suppose delta_class > B. Then Cl_S(K)/2Cl_S(K) has an elementary abelian
  2-quotient of dimension >= B+1 beyond the known part, i.e. there is an
  unramified (ordinary, real place splits since Cl^+=Cl here) extension
  L/K of degree d=2^(B+1) in which every prime ideal p with
  [p] in G_S + 2Cl_S(K)  (certified split set P) splits completely.
  n_L=d*n, r1(L)=d*r1, r1=1, |D_L|=|D_K|^d.
  For f even, f(0)=1, supp[-T,T], Fourier transform >=0 (Fejer tent
  f(x)=max(0,1-|x|/T) used here), BDDF explicit formula for zeta_L,
  divided by d, gives for W over any certified split subset P:
    W := sum_{p in P} sum_{m>=1} 4 log Q/(Q^m+1) * f(m log Q), Q=Np
    W <= C(T,d) := log|D_K| - n*(gamma+log(4*pi)) - r1
                   + int_0^inf (1-f(x)) * H(x) dx + (4*int_0^inf f)/d
    H(x) = n/sinh(x) + r1/(1+cosh(x)).
  (Hughes 2612.01388 Lemma: n=24,r1=2,d=11 specialisation, D0 term -2=-r1.)
  Contradiction iff certified W > C(T,d).  This script computes C exactly
  (numeric quadrature, exact disc/B from Selmer exports) and prices the
  required T=log B0 under prime-ideal-density scenarios for the certified
  split subset: by PNT for K, sum_{Np<=e^x} logNp/Np ~ x, so with Fejer f
    W_all(T) ~ 4*int_0^T (1-x/T) dx = 2T   (m>=2, +1 denom negligible),
  and W_rho ~ 2*rho*T if certified split primes have density rho among
  prime ideals (rho=1: all reduce; rho=1/2,1/4: quotient-density loss).
  rho is NOT proved here; scenarios only.  delta_paid=0 always: no prime
  is certified by this script.
Honest B = threshold - kerDimUpper from exports (t16 B=8, t17 B=7;
export slack field / pasted table overquote at iso curves).
No git/Lean/heavy CAS.
Friction: earlier step0 heuristic used coeff 1/n prime density, ~n/2 too
small, giving B0 100-1000x too optimistic; exact W density is 2T.
Rule: BDDF pricing from exact ceiling + PNT density 2T, rho named.
"""
import json, math, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GAMMA = 0.5772156649015329
R1 = 1

def export_path(t):
    if t in (13, 19):
        return ROOT / f"drafts/c{t}_selmer_export.json"
    return ROOT / f"drafts/t{t}_selmer_fast_v3.json"

def f_fejer(x, T):
    return max(0.0, 1.0 - x / T) if x < T else 0.0

def H(x, n):
    if x < 1e-12:
        return n / x + R1 / 2.0
    return n / math.sinh(x) + R1 / (1.0 + math.cosh(x))

def integral_H(T, n):
    """int_0^inf (1-f) H dx, Simpson on [0,T+30] with graded mesh near 0."""
    # substitute panels: geometric near 0, uniform after
    pts = [0.0]
    x = 1e-7
    while x < T + 30:
        pts.append(x)
        x = x * 1.25 + 0.01
    pts.append(T + 30)
    total = 0.0
    for a, b in zip(pts, pts[1:]):
        m = 0.5 * (a + b)
        def g(y):
            if y == 0.0:
                return n / T  # (x/T)*(n/x) limit
            return (1.0 - f_fejer(y, T)) * H(y, n)
        total += (b - a) / 6.0 * (g(a) + 4 * g(m) + g(b))
    return total

def ceiling(T, n, logdisc, d):
    return (logdisc - n * (GAMMA + math.log(4 * math.pi)) - R1
            + integral_H(T, n) + 2.0 * T / d)  # 4*int f /d = 4*(T/2)/d

def required_T(n, logdisc, d, rho):
    lo, hi = 0.1, 200.0
    for _ in range(80):
        mid = 0.5 * (lo + hi)
        if 2 * rho * mid > ceiling(mid, n, logdisc, d):
            hi = mid
        else:
            lo = mid
    return hi

def main():
    rows = []
    for t in range(9, 20):
        e = json.loads(export_path(t).read_text())
        n = e["degree"]; assert n == 2 * t - 1
        B = e["threshold"] - e["kerDimUpper"]
        d = 2 ** (B + 1)
        disc = abs(int(e["fieldDisc"]))
        logdisc = math.log(disc)
        rd = math.exp(logdisc / n)
        C0 = logdisc - n * (GAMMA + math.log(4 * math.pi)) - R1
        out = {}
        for rho in (1.0, 0.5, 0.25, 2.0/d, 1.0/d):
            T = required_T(n, logdisc, d, rho)
            out[rho] = (T, math.exp(T) if T < 700 else float("inf"))
        rows.append((t, n, B, d, rd, C0, out))
        print(f"t={t} n={n} B={B} d={d} rd={rd:.2f} logdisc={logdisc:.3f} "
              f"C0={C0:.3f} "
              f"rho1_T={out[1.0][0]:.2f} rho1_B0={out[1.0][1]:.3g} "
              f"rhoHalf_T={out[0.5][0]:.2f} rhoHalf_B0={out[0.5][1]:.3g} "
              f"rhoQtr_T={out[0.25][0]:.2f} rhoQtr_B0={out[0.25][1]:.3g} "
              f"rho2d_T={out[2.0/d][0]:.2f} rho2d_B0={out[2.0/d][1]:.3g} "
              f"rhoCrit_T={out[1.0/d][0]:.2f}")
    # self-tests / mutations
    by = {r[0]: r for r in rows}
    assert by[16][2] == 8 and by[17][2] == 7, "honest B iso curves"
    assert by[9][2] == 2 and by[12][2] == 2
    # integral_H sanity: large T -> ~ n*2*Catalan/T small; monotone decreasing
    i10, i20 = integral_H(10, 23), integral_H(20, 23)
    assert 0 < i20 < i10 < 23 * 2 * 0.916 / 10 * 1.5, (i10, i20)
    # ceiling at required T equals 2T (rho=1) by construction, t12
    t, n, B, d, rd, C0, out = by[12]
    assert abs(2 * out[1.0][0] - ceiling(out[1.0][0], n, math.log(abs(int(json.loads(export_path(12).read_text())["fieldDisc"]))), d)) < 1e-6
    feas1 = [r[0] for r in rows if r[6][1.0][1] <= 2e9]
    feasH = [r[0] for r in rows if r[6][0.5][1] <= 2e9]
    feasQ = [r[0] for r in rows if r[6][0.25][1] <= 2e9]
    print(f"feasible_B0_le2e9 rho1={feas1} rhoHalf={feasH} rhoQtr={feasQ}")
    print(f"RESULT bddf_all_exact rows=11 B9=2 B12=2 B16=8 B17=7 "
          f"t9_B0_rho1={by[9][6][1.0][1]:.3g} t12_B0_rho1={by[12][6][1.0][1]:.3g} "
          f"t12_B0_rhoHalf={by[12][6][0.5][1]:.3g} "
          f"feas_rho1={len(feas1)} feas_rhoHalf={len(feasH)} feas_rhoQtr={len(feasQ)} "
          f"exact_ceiling=1 rho_scenarios_only=1 delta_paid=0")
    return 0

if __name__ == "__main__":
    sys.exit(main())
