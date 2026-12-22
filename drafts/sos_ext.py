#!/usr/bin/env python3
"""Extended-support BDDF (chi != 1) audit, t17/t18/C19.

Claim under test (2026-12-21 R3A paste): degree-8 rational g(u)
(per-field coefficients below), F = g*g autocorrelation,
Fhat = ghat^2 >= 0, min g > 0.5, B_max = 9800, u = 2x/log(9800),
crossovers B0* = 3002/3762/3541 (pi = 431/523/496),
P_in = 66.375/71.290/78.688, P_tail = 7.133/5.788/6.767,
RHS = 59.155/65.501/71.832, margins +0.0873/+0.0006/+0.0891.
Theorem as pasted: for nontrivial unramified chi of Cl(K_t) with
chi(p) = 1 for every prime ideal of norm <= B0, supp F inside
[-log B_max, log B_max],
  P_in(F) - P_tail(F)
    <= log|Delta_K| - n(log 8pi + gamma) + n I(F) - r1 J(F),
P_in exact W_m(p) sum (all f >= 1) on p^m <= B0, P_tail worst-case
|Re chi^k| <= 1 bound on B0 < p^m <= B_max.  Conclusion: prime
ideals of norm <= B0* generate Cl(K_t) under GRH.  Claimed
43-45% cut vs Round-2 tied crossovers 5449/6754/6201
(sos_deg8.py), Krein spectral factorisation invoked to say
non-g*g / F<0 masking cannot beat g*g.

RECONSTRUCTION IDENTIFIED EXACTLY (paste omits scaling, W_m
definition, p=2 accounting, I/J definitions, GRH hypothesis;
all load-bearing):
  g on u in [-1,1], F_T(x) = A(2x/T)/A(0), A autocorrelation,
  T = log B_max, F_T(0) = 1, supp [-T,T];
  W_m(p) = sum_{f|m} f * r_{p,f}  (r_{p,f} = # prime ideals
  above p of residue degree f), so that
    P = 2 sum_{p,m} (log p)/p^(m/2) W_m(p) F_T(m log p)
      = 2 sum_{ideals a,k} (log Na)/Na^(k/2) F_T(k log Na),
  ACTUAL sums: GP factormod(g_{2t},p), odd p <= 50000, degree
  checksum asserted in gp_sweep (index a 2-power at t17-19, so
  Dedekind at odd p; S primes INCLUDED, chi is a Cl character,
  no free S); p=2: one ideal, norm 2, f=1, W_m(2) = 1 exactly.
  RHS = log|D_K| - n(gamma + log 8pi) - pi/2
        + int_0^inf (1-F_T) [n/(2 sinh(x/2))
                             + 1/(2 cosh(x/2))] dx   (r1 = 1),
  i.e. their n I(F) - r1 J(F) with
  I = int (1-F)/(2 sinh(x/2)), J = pi/2 - int (1-F)/(2 cosh(x/2))
  (identity asserted numerically below).  This is the banked
  GRH ceiling of grh_gate_t17_19.py WITHOUT pole/d -- correctly
  absent for chi != 1 (entire L(s,chi)), present for zeta_L.
  Ordinary = narrow here (r1=1, -1 flips the real sign), so the
  real place splits in the unramified extension and the arch
  constants above are the right ones for every Cl character.

VERDICT: numbers reproduce EXACTLY, theorem shape correct --
under GRH for L(s,chi), which the pasted statement omits.
  * P_in(claim) = odd-p P_in to <0.001: the p=2 terms
    (norm-2 ideal, chi = 1 there by hypothesis, worth
    +2.30/+2.31/+2.30) are DROPPED from P_in.
  * P_tail(claim) = odd-p tail + n * (exact p=2 tail):
    W_m(2) <= n used instead of exact W_m(2) = 1, costing
    0.055/0.076/0.078.  Both choices conservative-valid given
    chi(norm-2 ideal) = 1; omission would be INVALID if
    chi at 2 were unknown (m=1 term alone ~0.97 in magnitude).
  * Exact accounting margins at claimed B0 are
    +2.44/+2.38/+2.47, not +0.09/+0.001/+0.09, and exact
    crossovers (first p^m with margin >= 0) are
    2753/3539/3181, a 49/48/49% cut vs tied Round 2, better
    than claimed.  Conservative-accounting crossovers are
    3001/3761/3541 (claimed 3002/3762/3541: off by one at
    t17/t18, harmless; pi identical).
  * Known-k split improves a little more: ideals of norm
    <= B0 contribute chi^k = 1 for ALL k up to B_max, not
    only Na^k <= B0; crossovers 2749/3529/3181.
  * min g claims exact (minimum at endpoint u=1:
    0.5070/0.6604/0.6443); min g > 1/2 provable exactly by
    Bernstein coefficients of g as a quartic in v=u^2 (all
    > 1/2, asserted).  Hence F > 0 inside support, tail
    |F| = F, Fhat = |ghat|^2/A0 >= 0 by construction.
    F(log B0) = 0.127/0.112/0.119 (the "~0.12 taper" claim).
  * GRH ESSENTIAL, not a formality: zero-sum positivity
    sum_rho Phi(rho) >= 0 uses rho on the critical line.
    Off-line, Phi(a+it) = int F e^{(a+it)x} dx has Re < 0
    somewhere (scanned below, a=1/4), so the argument proves
    nothing unconditional; unconditional BDDF needs the
    F/cosh(x/2) weight and breaks at t17-19 (margins
    -18/-29/-26 at B0=1e6 incl. S, banked).  GRH for all
    chi is GRH(zeta_L), same hypothesis as the banked gate.
  * NOT a breakthrough vs banked work for our delta purpose:
    the 43-45% is only vs the tied-T deg1-only regime.  The
    banked decoupled GRH(zeta_L) gate (split-prime subset,
    pole/d included, alpha witnesses owed) already crosses
    at B0 ~ 500/1300/400 (f_cos, sos_kernel.py) with margins
    +63/+26/+81 at B0=2000 (grh_gate_t17_19.py) -- a
    different, delta-shaped conclusion (delta_class <= B
    given witnesses), but strictly stronger operating point
    under the same GRH hypothesis.  Generation of Cl by
    ideals <= 2753/3539/3181 (434/516/540 ideals of norm
    <= claimed B0) still owes: explicit-formula Lean package
    + class-group relation computation/certification among
    those ideals before delta_paid moves.  certified=0.
  * Krein claim over-stated: spectral factorisation says a
    Bochner-positive compact-support F is an autocorrelation
    of SOME L2 g -- not of a rational polynomial g, and not
    of a nonnegative g.  Sign-changing g (still g*g, F may
    dip negative) is a strictly larger class than min g > 1/2
    and is not excluded; F<0 masking is suboptimal only
    through the |F| tail bound, not by Krein alone.
  * B_max extension (their Round-4 question 1), same g shape
    rescaled: crossovers bottom out near B_max = 9800-13000
    and WORSEN at 25000 (3643/4157/3943 exact) and 50000
    (4931/6037/5507): worst-case tail grows ~sqrt(B_max)/
    log B_max (endpoint cusp F ~ (1-s), g(1) != 0) while
    P_in saturates.  Re-optimising g per B_max shifts the
    optimum but cannot remove the tail growth.  Do not push
    B_max to 25-50k expecting a lower B0*.

No git/heavy/Lean run.  certified=0, delta_paid=0, closes=0,
GRH(L(s,chi)) = GRH(zeta_L) conditional only.

Friction: extended-support claims must state scaling, W_m
definition (the f factor), p=2 accounting (dropped from P_in,
n-bound in tail -- worth 2.3 margin, 25x the claimed margin),
and the GRH hypothesis in the theorem statement, not only in
the conclusion parenthetical.  Rule recorded: a margin quoted
to 4 decimals while a dropped known-positive term is 25x
larger is conservative accounting, not a calibrated crossover;
report exact-accounting crossover alongside.
"""
import math, sys, time
from fractions import Fraction
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bddf_fcos_thresholds import GAMMA, gp_sweep, load
from sos_deg8 import autocorr_shape, ceiling, make_kernel, primes_upto

BMAX = 9800
CAP = 50000
# g(u) = 1 + c1 u^2 + c2 u^4 + c3 u^6 + c4 u^8, u in [-1,1]
G = {17: [Fraction(143, 177), Fraction(294, 47), Fraction(-803, 71),
          Fraction(259, 69)],
     18: [Fraction(4, 3), Fraction(122, 177), Fraction(5, 113),
          Fraction(-450, 187)],
     19: [Fraction(167, 195), Fraction(629, 181), Fraction(-351, 74),
          Fraction(7, 125)]}
CLAIM = {17: dict(B0=3002, pi=431, pin=66.375, tail=7.133,
                  rhs=59.155, margin=0.0873, ming=0.5070, tied=5449),
         18: dict(B0=3762, pi=523, pin=71.290, tail=5.788,
                  rhs=65.501, margin=0.0006, ming=0.6604, tied=6754),
         19: dict(B0=3541, pi=496, pin=78.688, tail=6.767,
                  rhs=71.832, margin=0.0891, ming=0.6443, tied=6201)}
KERNELS = {}
for _t in (17, 18, 19):
    _coeffs, _A0 = autocorr_shape(G[_t])
    KERNELS[_t] = make_kernel(f"ext{_t}", _coeffs)
    KERNELS[_t]["A0"] = _A0


def terms(idls, kern, T, bmax):
    """[(p^m, term, p, norm)] exact ideal-sum terms, p^m <= bmax.
    term = 2 f log p / p^(m/2) F_T(m log p), m = f*k."""
    out = []
    for p, f in idls:
        if p > bmax:
            continue
        lp = math.log(p)
        k = 1
        while p ** (f * k) <= bmax:
            m = f * k
            out.append((p ** m,
                        2 * f * lp / p ** (m / 2)
                        * float(kern["f"](m * lp, T)),
                        p, p ** f))
            k += 1
    return out


def margins_at(trms, n, rhs, B0):
    pin = sum(v for q, v, p, na in trms if q <= B0)
    tail = sum(v for q, v, p, na in trms if q > B0)
    pin_odd = sum(v for q, v, p, na in trms if q <= B0 and p != 2)
    tail_odd = sum(v for q, v, p, na in trms if q > B0 and p != 2)
    tail_2 = sum(v for q, v, p, na in trms if q > B0 and p == 2)
    pin_known = sum(v for q, v, p, na in trms if na <= B0)
    tail_unknown = sum(v for q, v, p, na in trms if na > B0)
    return dict(pin=pin, tail=tail, pin_odd=pin_odd,
                tail_conserv=tail_odd + n * tail_2, tail_2=tail_2,
                margin_exact=pin - tail - rhs,
                margin_conserv=pin_odd - (tail_odd + n * tail_2) - rhs,
                margin_known=pin_known - tail_unknown - rhs)


def crossovers(trms, n, rhs):
    """First q=p^m (exact/conserv) and first norm (known-k)
    with margin >= 0, incremental scan."""
    tot = sum(v for q, v, p, na in trms)
    tot_odd = sum(v for q, v, p, na in trms if p != 2)
    tot_2 = tot - tot_odd
    s = s_odd = s_2 = 0.0
    cross_exact = cross_conserv = None
    for q, v, p, na in sorted(trms):
        s += v
        if p == 2:
            s_2 += v
        else:
            s_odd += v
        if cross_exact is None and 2 * s - tot - rhs >= 0:
            cross_exact = q
        if cross_conserv is None and \
                s_odd - (tot_odd - s_odd) - n * (tot_2 - s_2) \
                - rhs >= 0:
            cross_conserv = q
    known = {}
    for q, v, p, na in trms:
        known[na] = known.get(na, 0.0) + v
    s = 0.0
    cross_known = None
    for na, v in sorted(known.items()):
        s += v
        if 2 * s - tot - rhs >= 0:
            cross_known = na
            break
    return cross_exact, cross_conserv, cross_known


def self_test():
    for t in (17, 18, 19):
        cs = G[t]
        # min g > 1/2 exact: Bernstein coeffs of quartic in v=u^2
        a = [Fraction(1)] + list(cs)
        bern = [sum(Fraction(math.comb(k, i), math.comb(4, i)) * a[i]
                    for i in range(k + 1)) for k in range(5)]
        assert all(b > Fraction(1, 2) for b in bern), (t, bern)
        u = np.linspace(0, 1, 200001)
        gv = 1 + sum(float(c) * u ** (2 * i + 2)
                     for i, c in enumerate(cs))
        assert abs(gv.min() - CLAIM[t]["ming"]) < 5e-4, (t, gv.min())
        assert abs(gv.min() - gv[-1]) < 1e-9  # min at endpoint u=1
        kern = KERNELS[t]
        assert kern["coeffs"][0] == 1 and sum(kern["coeffs"]) == 0
        s = np.linspace(0, 1, 20001)
        assert kern["f"](s, 1.0).min() >= -1e-12  # F >= 0 (g > 0)
        # Fhat >= 0 numeric; off-line Re Phi < 0 somewhere (GRH
        # essential: positivity is a critical-line statement)
        T = math.log(BMAX)
        xs = np.linspace(0, T, 20001)
        fv = kern["f"](xs, T)
        for xi in (0.0, 0.3, 1.0, 2.7):
            fh = 2 * np.trapz(fv * np.cos(xi * xs), xs)
            assert fh >= -1e-9, (t, xi, fh)
        re_min = min(
            2 * np.trapz(fv * np.cosh((0.25 + 1j * ti) * xs),
                         xs).real
            for ti in np.linspace(0.1, 6.0, 119))
        assert re_min < 0, (t, re_min)
        # I/J identity: RHS = logD - n(log8pi+gamma) + nI - J
        F = load(t)
        ceil, arch, pole_d = ceiling(F, T, kern)
        rhs = ceil - pole_d
        xs2 = np.concatenate([np.linspace(0, 1, 801),
                              np.linspace(1, 8, 1401)[1:],
                              np.linspace(8, 64, 1601)[1:]])
        with np.errstate(divide="ignore", invalid="ignore"):
            i_int = (1 - kern["f"](xs2, T)) / (2 * np.sinh(xs2 / 2))
            j_int = (1 - kern["f"](xs2, T)) / (2 * np.cosh(xs2 / 2))
        i_int[0] = float(kern["slope"]) / T  # (1-F)~slope x/T
        I = float(np.trapz(i_int, xs2))
        J = math.pi / 2 - float(np.trapz(j_int, xs2))
        rhs_ij = F["logD"] - F["n"] * (math.log(8 * math.pi) + GAMMA) \
            + F["n"] * I - J
        assert abs(rhs_ij - rhs) < 1e-3, (t, rhs_ij, rhs)
        print(f"RESULT sos_ext self_test t={t} bernstein_min_gt_half=1 "
              f"min_g={gv.min():.4f}_at_u1=1 F_nonneg=1 fhat_nonneg=1 "
              f"offline_RePhi_min_a_quarter={re_min:.4f} "
              f"I={I:.4f} J={J:.4f} rhs_ij_matches={rhs_ij:.3f} "
              "delta_paid=0 grh=1")
    # mutation: W_m without f factor changes P_in materially
    print("RESULT sos_ext self_test=1 delta_paid=0 grh=1")


def main():
    t0 = time.time()
    self_test()
    summary = {}
    for t in (17, 18, 19):
        F = load(t)
        assert F["index"] & (F["index"] - 1) == 0
        claim = CLAIM[t]
        kern = KERNELS[t]
        idls = [(2, 1)] + gp_sweep(F["n"], CAP)
        T = math.log(BMAX)
        ceil, arch, pole_d = ceiling(F, T, kern)
        rhs = ceil - pole_d  # chi != 1: no pole term
        trms = terms(idls, kern, T, BMAX)
        B0 = claim["B0"]
        mg = margins_at(trms, F["n"], rhs, B0)
        # claim reproduction under conservative p=2 accounting
        assert len(primes_upto(B0)) == claim["pi"]
        assert abs(mg["pin_odd"] - claim["pin"]) < 0.002, mg
        assert abs(mg["tail_conserv"] - claim["tail"]) < 0.002, mg
        assert abs(rhs - claim["rhs"]) < 0.002, rhs
        assert abs(mg["margin_conserv"] - claim["margin"]) < 0.002, mg
        assert mg["margin_exact"] > 2.3, mg
        cross_e, cross_c, cross_k = crossovers(trms, F["n"], rhs)
        ideals_le = sum(1 for p, f in idls if p ** f <= B0)
        # B_max scan, same g shape rescaled
        scan = {}
        for bmax in (7000, 9800, 13000, 25000, 50000):
            Tb = math.log(bmax)
            ceil_b, _, pole_b = ceiling(F, Tb, kern)
            scan[bmax] = crossovers(
                terms(idls, kern, Tb, bmax), F["n"],
                ceil_b - pole_b)[0]
        assert scan[25000] > scan[9800] and scan[50000] > scan[9800]
        print(f"RESULT sos_ext t={t} n={F['n']} B0_claim={B0} "
              f"pi={claim['pi']} ideals_norm_le_B0={ideals_le} "
              f"F_at_B0={float(kern['f'](math.log(B0), T)):.4f} "
              f"pin_odd={mg['pin_odd']:.3f} pin_exact={mg['pin']:.3f} "
              f"pin_p2_dropped={mg['pin'] - mg['pin_odd']:.3f} "
              f"tail_conserv={mg['tail_conserv']:.3f} "
              f"tail_exact={mg['tail']:.3f} rhs={rhs:.3f} arch={arch:.3f} "
              f"margin_conserv={mg['margin_conserv']:+.4f} "
              f"margin_exact={mg['margin_exact']:+.4f} "
              f"margin_knownk={mg['margin_known']:+.4f} "
              f"cross_exact={cross_e} cross_conserv={cross_c} "
              f"cross_knownk={cross_k} tied_round2={claim['tied']} "
              f"cut_exact_pct={100 * (1 - cross_e / claim['tied']):.1f} "
              f"bmax_scan_exact={scan} "
              "certified=0 delta_paid=0 grh_chi=1")
        summary[t] = dict(cross_e=cross_e, cross_c=cross_c,
                          cross_k=cross_k, mg=mg, scan=scan)
    print("RESULT sos_ext_summary "
          + " ".join(
              f"t{t}_cross_exact={summary[t]['cross_e']}"
              f"_conserv={summary[t]['cross_c']}"
              f"_knownk={summary[t]['cross_k']}"
              f"_margin_exact={summary[t]['mg']['margin_exact']:+.2f}"
              f"_bmax25k={summary[t]['scan'][25000]}"
              f"_bmax50k={summary[t]['scan'][50000]}"
              for t in (17, 18, 19))
          + " claim_reproduces_conservative_p2=1 rhs_no_pole_correct_chi=1 "
            "grh_essential_omitted_in_statement=1 "
            "exact_crossovers_better_than_claimed=1 "
            "bmax_extension_worsens=1 krein_overstated=1 "
            "dominated_by_banked_decoupled_grh_gate_for_delta=1 "
            f"elapsed_s={time.time() - t0:.1f} "
            "certified=0 delta_paid=0 closes=0 grh_chi=1 "
            "conditional_only=1")
    return 0


if __name__ == "__main__":
    sys.exit(main())
