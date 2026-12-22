#!/usr/bin/env python3
"""Thin degree-4 extended-support BDDF audit, t17/t18/C19.

Claim under test (2026-12-21 R4A paste): pushing extended-support
BDDF to B_max = 20000 bottoms out the curve and beats Round 3's
degree-8 polynomials (sos_ext.py, B_max=9800, claimed conservative
crossovers 3002/3762/3541) by 75/191/284, using degree-4 g
(denominators <= 3), for both no-pole L(s,chi) and with-pole
zeta_L(s) with pole +(4/d) int_0^inf F(x) cosh(x/2) dx:
  t17 n=33 d=256  g = 1+4u^2-5u^4 = (1-u^2)(1+5u^2), min g = 0
      no-pole B0* = 2927 (pi=423)
      with-pole Pole=0.361, B0* = 2969 (pi=428, margin +0.0163)
  t18 n=35 d=32
      no-pole g = 1+(7/2)u^2-(13/3)u^4, min g = 1/6,
              B0* = 3571 (pi=500, margin +0.0489)
      with-pole g = 1+3u^2-(11/3)u^4, min g = 1/3, Pole=3.128,
              B0* = 3919 (pi=543, margin +0.0128)
  C19 n=37 d=1024  g = 1+(7/2)u^2-(13/3)u^4, min g = 1/6
      no-pole B0* = 3257 (pi=460, margin +0.0322)
      with-pole Pole=0.094, B0* = 3259 (pi=461, margin +0.0190)

RECONSTRUCTION (same accounting as sos_ext.py, identified there;
paste again omits scaling/W_m/p=2 accounting/GRH):
  g on u in [-1,1], F_T(x) = A(2x/T)/A(0), A autocorrelation,
  T = log B_max = log 20000, supp F_T = [-T,T], F_T(0) = 1;
  P = 2 sum_{ideals a,k} (log Na)/Na^(k/2) F_T(k log Na),
  ACTUAL sums GP factormod(g_{2t},p), odd p <= 50000, all f >= 1,
  S included, p=2 one ideal norm 2; inequality
  P_in - P_tail <= RHS with P_in on Na^k <= B0, worst-case tail
  B0 < Na^k <= B_max; RHS = banked GRH ceiling
  log|D_K| - n(gamma+log 8pi) - pi/2
    + int_0^inf (1-F_T)[n/(2 sinh(x/2)) + 1/(2 cosh(x/2))] dx
  (r1=1), plus pole/d only in the with-pole variant, where
  pole/d = (1/d) int_{-T}^T F_T(x) 2cosh(x/2) dx
         = (4/d) int_0^T F_T(x) cosh(x/2) dx   [asserted below]
  -- exactly the pasted formula, and exactly the banked
  grh_gate_t17_19.py pole.  It is NOT the unconditional BDDF
  pole (4/d) int_0^T F_T dx: cosh(x/2) >= 1 makes the GRH pole
  larger (0.361/3.128/0.094 vs 0.071/0.590/0.018 here), so
  "exact stronger" is correct as a conservative RHS term; using
  the unconditional pole in the GRH formula would inflate
  margins by 0.29/2.54/0.08.
  CONSERVATIVE p=2 accounting (as in R3): P_in drops the norm-2
  ideal terms (known positive, chi=1 there), P_tail bounds
  W_m(2) <= n instead of exact 1.

VERDICT: every pasted number reproduces EXACTLY under that
accounting -- B0*, pi, margins (+0.0349 t17 no-pole, unquoted),
Pole values, min g (exact fractions 0, 1/6, 1/3, 1/6; Bernstein
coefficients of g as quadratic in v=u^2 are >= min g), and the
75/191/284 improvement over R3's claimed conservative crossovers.
Exact p=2 accounting is better still and the improvement over
R3 survives it: exact no-pole crossovers 2731/3331/3019 vs R3
deg8 exact 2753/3539/3181 (beats by 22/208/162), exact margins
at claimed B0 ~ +2.52/+2.58/+2.57; known-k split 2731/3313/3001.
With-pole exact crossovers 2749/3637/3019.

WHY IT WORKS / B_max scan (same g rescaled, exact/conservative):
the gain is the g shape, not B_max alone.  Thin g has small
endpoint g(1) = 0, 1/6, 1/3 (R3 deg8: 0.507/0.660/0.644), so
F_T has a soft endpoint (t17: F(1)=F'(1)=F''(1)=0 exactly,
slope -F'(0)=0, 1-F <= 15 s^2 on grid; t18/C19 slope
45/2921=0.0154, with-pole t18 slope 63/955=0.0660) and the
worst-case tail grows slowly enough to profit from
B_max/B0 ~ 6-7.  At B_max=9800 the same thin g is terrible
(conservative crossover 7351/none/none: tail truncation bites),
at 20000 it bottoms out on the scan grid
{7000,9800,13000,16000,20000,25000,32000,50000}, and worsens
at 25000+ (exact no-pole 2809/3433/3067 at 25000,
3671/4051/3797 at 50000).  R3 deg8 rescaled to B_max=20000
worsens instead (exact 3259/3911/3659), confirming sos_ext.py's
scan.  "Bottoms out at 20000" = grid optimum for these shapes;
re-optimising g per B_max could shift it slightly.
Thinness is real for g (degree 4, denominators <= 3, t17 pure
integer) but F is degree 9 with coefficient denominators up to
20447 (A0 normalisation; t17 max 19) -- still negligible vs
R3 deg8 F denominators ~1e21.  Records: ideals of norm <= B0
number 426-533 (printed), not pi(B0).

CEILING / what it does not prove:
  * GRH essential and omitted from the paste again: zero-sum
    positivity is a critical-line statement (off-line scan
    below: min Re Phi(1/4+it) < 0).  GRH(L(s,chi)) for all chi
    = GRH(zeta_L), same hypothesis as the banked gate.
  * With-pole variant: arithmetically correct, but as a
    generation bound it is strictly dominated by no-pole
    (failure to generate gives a nontrivial chi, whose L has
    no pole).  As a delta_class/zeta_L bound the pasted P_in
    is the wrong sum (all ideals, not the split/certified
    subset the delta gate averages over) -- and that gate,
    decoupled, already crosses at B0 ~ 500/1300/400 with
    margins +63/+26/+81 at B0=2000 (grh_gate_t17_19.py).
    So with-pole crossovers here prove nothing beyond the
    weaker generation statement.
  * Generation of Cl(K_t) by ideals <= 2731/3331/3019 (exact)
    still owes explicit-formula Lean package + relation
    computation/certification among those ideals before
    delta_paid moves.  certified=0, delta_paid=0, closes=0.

No git/heavy/Lean run.

Friction: R4A quotes conservative-accounting crossovers as
calibrated B0* without naming the accounting (exact crossovers
are 196/240/238 lower no-pole), and "beats R3 by 75/191/284"
compares conservative-to-conservative -- it happens to survive
exact accounting (22/208/162) but that had to be checked, not
assumed.  Rule recorded: crossover comparisons state accounting
(conservative/exact/known-k) on BOTH sides, B_max, and endpoint
g(1)/slope, since the B_max optimum is shape-driven; with-pole
rows state the conclusion the pole is paying for (generation vs
delta) and which prime sum P_in runs over.
"""
import math, sys, time
from fractions import Fraction
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bddf_fcos_thresholds import gp_sweep, load
from sos_deg8 import autocorr_shape, ceiling, make_kernel, primes_upto
from sos_ext import G as G8, crossovers, margins_at, terms

BMAX = 20000
CAP = 50000
# (label, g coeffs [c1,c2] for 1+c1 u^2+c2 u^4, B0, pi, margin,
#  pole_claim or None, min_g)
CASES = {
    17: [("nopole", [Fraction(4), Fraction(-5)], 2927, 423,
          None, None, Fraction(0)),
         ("pole", [Fraction(4), Fraction(-5)], 2969, 428,
          0.0163, 0.361, Fraction(0))],
    18: [("nopole", [Fraction(7, 2), Fraction(-13, 3)], 3571, 500,
          0.0489, None, Fraction(1, 6)),
         ("pole", [Fraction(3), Fraction(-11, 3)], 3919, 543,
          0.0128, 3.128, Fraction(1, 3))],
    19: [("nopole", [Fraction(7, 2), Fraction(-13, 3)], 3257, 460,
          0.0322, None, Fraction(1, 6)),
         ("pole", [Fraction(7, 2), Fraction(-13, 3)], 3259, 461,
          0.0190, 0.094, Fraction(1, 6))],
}
CLAIM_ND = {17: (33, 256), 18: (35, 32), 19: (37, 1024)}
R3_CONSERV = {17: 3002, 18: 3762, 19: 3541}   # claimed, Bmax 9800
R3_EXACT = {17: 2753, 18: 3539, 19: 3181}     # sos_ext.py exact
EXPECTED_EXACT = {(17, "nopole"): 2731, (17, "pole"): 2749,
                  (18, "nopole"): 3331, (18, "pole"): 3637,
                  (19, "nopole"): 3019, (19, "pole"): 3019}


def self_test():
    for t, cases in CASES.items():
        for label, g, B0, pi, margin, pole_claim, min_g in cases:
            # min g exact: g quadratic in v=u^2, Bernstein coeffs
            a = [Fraction(1)] + list(g)
            bern = [a[0], a[0] + a[1] / 2, a[0] + a[1] + a[2]]
            assert min(bern) == min_g and all(b >= min_g for b in bern)
            assert a[0] + a[1] + a[2] == min_g  # min at u=1
            u = np.linspace(0, 1, 200001)
            gv = 1 + float(g[0]) * u ** 2 + float(g[1]) * u ** 4
            assert abs(gv.min() - float(min_g)) < 1e-9
            coeffs, A0 = autocorr_shape(g)
            kern = make_kernel(f"thin{t}{label}", coeffs)
            assert len(coeffs) - 1 == 9          # F degree 9
            assert coeffs[0] == 1 and sum(coeffs) == 0
            s = np.linspace(0, 1, 20001)
            assert kern["f"](s, 1.0).min() >= -1e-12   # F >= 0
            if t == 17:
                # g = (1-u^2)(1+5u^2) exactly; soft endpoint
                assert g == [Fraction(4), Fraction(-5)]
                assert kern["slope"] == 0
                assert sum(i * c for i, c in enumerate(coeffs)) == 0
                assert sum(i * (i - 1) * c
                           for i, c in enumerate(coeffs)) == 0
                ratio2 = (1 - kern["f"](s[1:], 1.0)) / s[1:] ** 2
                assert ratio2.max() <= 15.0 + 1e-6
            # pole formula identity vs banked ceiling quadrature
            F = load(t)
            assert (F["n"], F["d"]) == CLAIM_ND[t]
            T = math.log(BMAX)
            _, _, pole_d = ceiling(F, T, kern)
            xs = np.linspace(0, T, 20001)
            pv = kern["f"](xs, T) * np.cosh(xs / 2)
            pole_formula = 4 / F["d"] * float(np.trapz(pv, xs))
            assert abs(pole_formula - pole_d) < 1e-6, \
                (t, label, pole_formula, pole_d)
            if pole_claim is not None:
                assert abs(pole_d - pole_claim) < 0.001, (t, pole_d)
            # unconditional pole strictly smaller (cosh >= 1)
            pole_uncond = 4 * T * float(kern["int_f"]) / F["d"]
            assert pole_uncond < pole_d
            # GRH essential: off-line Re Phi < 0 somewhere
            fv = kern["f"](xs, T)
            re_min = min(
                2 * np.trapz(fv * np.cosh((0.25 + 1j * ti) * xs),
                             xs).real
                for ti in np.linspace(0.1, 6.0, 119))
            assert re_min < 0, (t, label, re_min)
            print(f"RESULT sos_thin self_test t={t} {label} "
                  f"min_g={min_g} bernstein=1 F_degree9=1 "
                  f"slope={float(kern['slope']):.4f} "
                  f"int_f={float(kern['int_f']):.4f} "
                  f"F_max_denominator="
                  f"{max(c.denominator for c in coeffs)} "
                  f"pole_d={pole_d:.4f} pole_formula_matches=1 "
                  f"pole_uncond={pole_uncond:.4f} "
                  f"offline_RePhi_min={re_min:.3f} "
                  "delta_paid=0 grh=1")
    print("RESULT sos_thin self_test=1 delta_paid=0 grh=1")


def main():
    t0 = time.time()
    self_test()
    summary = {}
    for t in (17, 18, 19):
        F = load(t)
        assert F["index"] & (F["index"] - 1) == 0
        idls = [(2, 1)] + gp_sweep(F["n"], CAP)
        T = math.log(BMAX)
        # R3 deg8 exact crossover at its Bmax=9800, recomputed
        coeffs8, _ = autocorr_shape(G8[t])
        kern8 = make_kernel(f"deg8_{t}", coeffs8)
        ceil8, _, pole8 = ceiling(F, math.log(9800), kern8)
        r3_exact = crossovers(
            terms(idls, kern8, math.log(9800), 9800),
            F["n"], ceil8 - pole8)[0]
        assert r3_exact == R3_EXACT[t], (t, r3_exact)
        # R3 deg8 shape rescaled to Bmax=20000 worsens
        ceil8b, _, pole8b = ceiling(F, T, kern8)
        r3_at_20k = crossovers(terms(idls, kern8, T, BMAX),
                               F["n"], ceil8b - pole8b)[0]
        assert r3_at_20k > r3_exact, (t, r3_at_20k)
        for label, g, B0, pi, margin_claim, pole_claim, min_g \
                in CASES[t]:
            coeffs, _ = autocorr_shape(g)
            kern = make_kernel(f"thin{t}{label}", coeffs)
            ceil, arch, pole_d = ceiling(F, T, kern)
            rhs = ceil if label == "pole" else ceil - pole_d
            trms = terms(idls, kern, T, BMAX)
            mg = margins_at(trms, F["n"], rhs, B0)
            mg_prev = margins_at(trms, F["n"], rhs, B0 - 1)
            cross_e, cross_c, cross_k = crossovers(trms, F["n"], rhs)
            assert len(primes_upto(B0)) == pi
            assert cross_c == B0, (t, label, cross_c, B0)
            assert mg_prev["margin_conserv"] < 0 \
                <= mg["margin_conserv"]
            if margin_claim is not None:
                assert abs(mg["margin_conserv"] - margin_claim) \
                    < 0.0002, (t, label, mg["margin_conserv"])
            assert cross_e == EXPECTED_EXACT[(t, label)], \
                (t, label, cross_e)
            assert mg["margin_exact"] > 2.4
            ideals_le = sum(1 for p, f in idls if p ** f <= B0)
            # Bmax scan, same g shape rescaled (no-pole RHS for
            # nopole case, with-pole RHS for pole case)
            scan = {}
            for bmax in (7000, 9800, 13000, 16000, 20000, 25000,
                         32000, 50000):
                Tb = math.log(bmax)
                ceil_b, _, pole_b = ceiling(F, Tb, kern)
                rhs_b = ceil_b if label == "pole" else ceil_b - pole_b
                scan[bmax] = crossovers(
                    terms(idls, kern, Tb, bmax), F["n"], rhs_b)[:2]
            assert scan[20000] == (cross_e, cross_c)
            assert scan[25000][0] > cross_e
            assert scan[50000][0] > scan[25000][0]
            print(f"RESULT sos_thin t={t} {label} n={F['n']} "
                  f"d={F['d']} B0_claim={B0} pi={pi} "
                  f"ideals_norm_le_B0={ideals_le} "
                  f"F_at_B0={float(kern['f'](math.log(B0), T)):.4f} "
                  f"pin_odd={mg['pin_odd']:.3f} "
                  f"tail_conserv={mg['tail_conserv']:.3f} "
                  f"rhs={rhs:.3f} arch={arch:.3f} "
                  f"pole_d={pole_d:.4f} "
                  f"margin_conserv={mg['margin_conserv']:+.4f} "
                  f"margin_exact={mg['margin_exact']:+.4f} "
                  f"margin_knownk={mg['margin_known']:+.4f} "
                  f"cross_conserv={cross_c} cross_exact={cross_e} "
                  f"cross_knownk={cross_k} "
                  f"bmax_scan_exact_conserv={scan} "
                  "certified=0 delta_paid=0 grh=1")
            summary[(t, label)] = dict(cross_e=cross_e,
                                       cross_c=cross_c, mg=mg,
                                       scan=scan)
        beat_cons = R3_CONSERV[t] - summary[(t, "nopole")]["cross_c"]
        beat_exact = r3_exact - summary[(t, "nopole")]["cross_e"]
        print(f"RESULT sos_thin t={t} beat_R3_conserv={beat_cons} "
              f"beat_R3_exact={beat_exact} "
              f"R3_deg8_exact_at_Bmax20000={r3_at_20k} "
              "delta_paid=0 grh=1")
        summary[t] = dict(beat_cons=beat_cons, beat_exact=beat_exact,
                          r3_at_20k=r3_at_20k)
    assert [summary[t]["beat_cons"] for t in (17, 18, 19)] \
        == [75, 191, 284]
    print("RESULT sos_thin_summary "
          + " ".join(
              f"t{t}_nopole_conserv={summary[(t, 'nopole')]['cross_c']}"
              f"_exact={summary[(t, 'nopole')]['cross_e']}"
              f"_pole_conserv={summary[(t, 'pole')]['cross_c']}"
              f"_exact={summary[(t, 'pole')]['cross_e']}"
              f"_beatR3_cons={summary[t]['beat_cons']}"
              f"_exact={summary[t]['beat_exact']}"
              for t in (17, 18, 19))
          + " claim_reproduces_conservative_p2=1 "
            "exact_accounting_better_and_beat_survives=1 "
            "pole_formula_exact_grh=1 pole_uncond_smaller=1 "
            "bmax20000_grid_optimum_thin_shape=1 "
            "deg8_shape_worsens_at_20000=1 "
            "with_pole_dominated_for_generation=1 "
            "with_pole_wrong_sum_for_delta=1 "
            "grh_essential_omitted_in_paste=1 "
            f"elapsed_s={time.time() - t0:.1f} "
            "certified=0 delta_paid=0 closes=0 grh_chi=1 "
            "conditional_only=1")
    return 0


if __name__ == "__main__":
    sys.exit(main())
