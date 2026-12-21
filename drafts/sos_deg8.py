#!/usr/bin/env python3
"""Degree-8 rational SoS kernel crossover audit, t17/t18/C19.

Claim under test (2026-12-21 paste): degree-8 even rational g(u)
(per-field coefficients below), F = g*g autocorrelation,
Fhat = ghat^2 >= 0, min g = 1, exact calibrated crossovers for
real W_1(p) root counts (m>=1, f=1 prime ideals)
  t17 B0*=5449 (pi=721, 477 active p^m, margin +0.00430)
  t18 B0*=6754 (pi=869, 561 active p^m, margin +0.00483)
  C19 B0*=6201 (pi=806, 537 active p^m, margin +0.00201)
with global L2 autocorrelation limits 5443/6748/6197, i.e. the
rational picks sit within 6 primes of the ceiling.

RECONSTRUCTION IDENTIFIED EXACTLY (claim omits support, scaling,
W variant and ceiling terms; all load-bearing):
  g supported on u in [-1,1], F_T(x) = A(2x/T)/A(0) where
  A(s) = int g(u)g(u+s) du, so supp F_T = [-T,T], F_T(0)=1,
  tied regime T = log B0;
  W_1 = sum over f=1 prime ideals above odd p (S primes INCLUDED,
  p=2 excluded), m>=1, of 2 log p / p^(m/2) * F_T(m log p);
  active p^m = distinct (p,m), p^m<=B0, root count r_p>0.
Under this reconstruction pi(B0) and active counts match the claim
EXACTLY (721/477, 869/561, 806/537; t17 active includes the
zero-weight endpoint term p^m=B0=5449 itself), and the claimed
crossovers reproduce EXACTLY -- but only with the pole term
pole/d DROPPED from the GRH ceiling
  ceil = log|D_K| - n(gamma+log 8pi) - pi/2
         + int_0^inf (1-F_T) H_GRH dx + pole/d,
  H_GRH = n/(2 sinh(x/2)) + 1/(2 cosh(x/2)),  r1=1,
  pole = int F_T(x) 2cosh(x/2) dx  [= Phi(1)+Phi(0) > 0],
  d = 2^(B+1) = 256/32/1024.
Pole/d at the claimed points is 0.306/2.683/0.081 -- at t18 it is
~550x the claimed margin, not negligible.  With pole/d included
(the banked ceiling of grh_gate_t17_19.py / grh_triangle_audit.py /
hann_kernel.py, coefficient and pole pinned there) margins at the
claimed B0* are -0.303/-2.678/-0.080 and tied crossovers move to
5496/7256/6214.  (No-pole margins here +0.00360/+0.00541/
+0.00095 vs claimed +0.00430/+0.00483/+0.00201: <=0.0011
quadrature/rounding differences in their calibration; the
integer crossovers matching exactly at all three fields is the
decisive identification.)  The claimed L2 limits inherit the omission:
true crossovers exceed them by 53/508/17, so "within 6 of the
ceiling" is an artefact of the dropped term, whatever the
unverified global-optimisation claim is worth in its own
(no-pole) formulation.

KERNEL FACTS (exact rational arithmetic below): min g = 1 is
TRUE and provable elementarily: g(u)-1 = u^2 q(u^2) with q cubic
whose Bernstein coefficients on [0,1] are all >0, so q>0 and
g>=1 with equality only at u=0.  F is a degree-17 polynomial in
s=x/T (autocorrelation of a degree-8 g), F>=0, slope
-F'(0) = 1.534/1.520/1.463 per unit s (triangle: 1), int_0^1 F =
0.468/0.471/0.471 (triangle 0.5, f_cos 0.405).  Fhat>=0 holds by
autocorrelation construction; in Lean sq_nonneg is only the last
line after Fourier/convolution/integrability formalisation.
g(+-1)!=0 gives F a cusp at 0 and slope jump at +-T, so
Fhat = O(gamma^-2), worse than f_cos/Hann for contour edges.
Lean certificate cost: degree-17 polynomial in log p per record
(exact F coefficients have denominators up to ~10^21) vs
triangle's linear term, and ideal-weighted records
(deg1 ideals p<=B0, incl. S) number 723/837/850, not the
477/561/537 distinct (p,m) -- alpha witnesses are per ideal.

PRICING CONTEXT: the tied T=log B0, deg1-only regime is itself
dominated.  Decoupled T (support and B0 independent, dropping
Q>B0 valid since F>=0, Fhat>=0) at B0=2000 gives triangle
deg1-inclS margins +45.5/+12.7/+59.1 (deg8 itself +15.9/-7.0/
+25.8 -- worse than triangle decoupled, pole/d at d=32 kills
t18 at large T; banked triangle deg1-noS margin at B0=2000 is
+43.6/+5.9/+56.3, pdf_interval.py).  Within the tied deg1 regime deg8 does beat
triangle (crossovers with pole 5496/7256/6214 vs 6666/8794/7481)
but only ~1.2-1.5% better than the simple sos4 kernel
g=1+4u^2 (5579/7332/6288), at degree-17 vs degree-5 cost.
ACTUAL sums: GP factormod cap 12000, degree checksum asserted in
gp_sweep.  certified=0, delta_paid=0, closes=0, GRH(zeta_L)
conditional only; margin>0 is necessary, not sufficient (alpha
witnesses + Poitou/GRH explicit-formula Lean package owed).
No Lean/heavy run here.

Friction: crossover claims must state support scaling, W variant
(deg1/all, S in/out), tied-vs-decoupled T, and every ceiling
term -- here pi/active/crossover reproduced to the integer only
after identifying all four, and the identification exposed a
dropped pole/d worth 0.08-2.68 margin.  Rule recorded: a margin
quoted to 5 decimals with a ceiling term larger than the margin
unaccounted for is not a calibration, it is a red flag; audit
pole/arch/C0 jointly before optimising kernel shape.
"""
import math, sys, time
from fractions import Fraction
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bddf_fcos_thresholds import GAMMA, gp_sweep, load

CAP = 12000
# g(u) = 1 + c1 u^2 + c2 u^4 + c3 u^6 + c4 u^8, u in [-1,1]
G = {17: [Fraction(312, 179), Fraction(-83, 117), Fraction(89, 46),
          Fraction(-405, 196)],
     18: [Fraction(457, 194), Fraction(-665, 131), Fraction(1453, 154),
          Fraction(-1129, 193)],
     19: [Fraction(335, 174), Fraction(-271, 75), Fraction(1523, 198),
          Fraction(-271, 52)]}
CLAIM = {17: dict(B0=5449, pi=721, active=477, margin=0.00430,
                  limit=5443),
         18: dict(B0=6754, pi=869, active=561, margin=0.00483,
                  limit=6748),
         19: dict(B0=6201, pi=806, active=537, margin=0.00201,
                  limit=6197)}


def autocorr_shape(gcoeffs):
    """Exact Fraction coeffs (low->high) of F(s)=A(2s)/A(0),
    A(s)=int_{-1}^{1-s} g(u)g(u+s) du, g(u)=1+sum c_i u^(2i+2).
    F supported on s in [0,1] (even extension), F(0)=1."""
    cs = [Fraction(1)] + list(gcoeffs)
    poly = {}
    for i, ci in enumerate(cs):
        for j, cj in enumerate(cs):
            for k in range(2 * j + 1):
                pu, ps = 2 * i + 2 * j - k, k
                coef = ci * cj * math.comb(2 * j, k)
                q = pu + 1
                # int_{-1}^{1-s} u^pu du = ((1-s)^q - (-1)^q)/q
                for jj in range(q + 1):
                    poly[ps + jj] = poly.get(ps + jj, Fraction(0)) \
                        + coef * math.comb(q, jj) * (-1) ** jj / q
                poly[ps] -= coef * Fraction(-1) ** q / q
    A0 = poly[0]
    # shape in s_shape = s/2: coeff_i -> coeff_i * 2^i
    coeffs = [poly.get(i, Fraction(0)) / A0 * 2 ** i
              for i in range(max(poly) + 1)]
    while len(coeffs) > 1 and coeffs[-1] == 0:
        coeffs.pop()
    return coeffs, A0


def make_kernel(name, coeffs):
    cf = [float(c) for c in coeffs]
    def f(x, T):
        s = np.abs(np.asarray(x, dtype=float)) / T
        y = np.zeros_like(s)
        for c in reversed(cf):
            y = y * s + c
        return np.where(s >= 1.0, 0.0, y)
    return dict(name=name, coeffs=coeffs, f=f,
                slope=-coeffs[1] if len(coeffs) > 1 else Fraction(0),
                int_f=sum(c / (i + 1) for i, c in enumerate(coeffs)))


KERNELS = {}
for _t in (17, 18, 19):
    _coeffs, _A0 = autocorr_shape(G[_t])
    KERNELS[(_t, "deg8")] = make_kernel("deg8", _coeffs)
    KERNELS[(_t, "deg8")]["A0"] = _A0
for _t in (17, 18, 19):
    KERNELS[(_t, "tri")] = make_kernel("tri", [Fraction(1), Fraction(-1)])
    KERNELS[(_t, "sos4")] = make_kernel(
        "sos4", [Fraction(1), Fraction(-15, 7), Fraction(20, 7),
                 Fraction(-10, 7), Fraction(0), Fraction(-2, 7)])

_ARCH_XS = np.concatenate([np.linspace(0, 1, 801),
                           np.linspace(1, 8, 1401)[1:],
                           np.linspace(8, 64, 1601)[1:]])
_CEIL = {}


def ceiling(F, T, kernel):
    """Exact-quadrature GRH ceiling; returns (ceil, arch, pole_d)."""
    key = (F["n"], F["d"], round(T, 6), kernel["name"],
           id(kernel["coeffs"]))
    if key in _CEIL:
        return _CEIL[key]
    f = kernel["f"]
    xs = _ARCH_XS
    with np.errstate(divide="ignore", invalid="ignore", over="ignore"):
        H = F["n"] / (2 * np.sinh(xs / 2)) + 1 / (2 * np.cosh(xs / 2))
    H[0] = 0.0
    g = (1 - f(xs, T)) * H
    g[0] = float(kernel["slope"]) * F["n"] / T  # (1-F)~slope x/T, H~n/x
    arch = float(np.trapz(g, xs))
    px = np.linspace(-T, T, 4001)
    pv = f(px, T) * 2 * np.cosh(px / 2)
    pole = float((T / 2000 / 3) * (pv[0] + pv[-1]
                 + 4 * pv[1:-1:2].sum() + 2 * pv[2:-1:2].sum()))
    c0 = F["logD"] - F["n"] * (GAMMA + math.log(8 * math.pi)) \
        - math.pi / 2
    out = (c0 + arch + pole / F["d"], arch, pole / F["d"])
    _CEIL[key] = out
    return out


class Terms:
    """Deg1 ideal terms (Q=p, x=m log p, coeff=2 log p/p^(m/2))."""
    def __init__(self, ideals):
        rows = []
        for p, fd in ideals:
            if fd != 1 or p > CAP:
                continue
            lp = math.log(p)
            m = 1
            while m * lp < 12:
                rows.append((float(p), m * lp, 2 * lp / p ** (m / 2)))
                m += 1
        rows.sort()
        self.Q = np.array([r[0] for r in rows])
        self.x = np.array([r[1] for r in rows])
        self.c = np.array([r[2] for r in rows])

    def W(self, T, kernel, B0):
        mask = (self.Q <= B0) & (self.x < T)
        if not mask.any():
            return 0.0
        return float(np.sum(self.c[mask]
                            * kernel["f"](self.x[mask], T)))


def margin(F, terms, kernel, B0, pole=True, T=None):
    T = math.log(B0) if T is None else T
    ceil, arch, pole_d = ceiling(F, T, kernel)
    if not pole:
        ceil -= pole_d
    return terms.W(T, kernel, B0) - ceil


def crossover(F, terms, kernel, pole=True):
    """First integer B0 (tied T=log B0) with margin>=0, scan+refine."""
    prev = None
    for B0 in range(500, CAP + 1, 100):
        if margin(F, terms, kernel, B0, pole) >= 0:
            for b in range(prev or B0, B0 + 1):
                if margin(F, terms, kernel, b, pole) >= 0:
                    return b
            return B0
        prev = B0
    return None


def primes_upto(n):
    sieve = bytearray(b"\x01") * (n + 1)
    sieve[0:2] = b"\x00\x00"
    for i in range(2, int(n ** 0.5) + 1):
        if sieve[i]:
            sieve[i * i::i] = b"\x00" * len(sieve[i * i::i])
    return [i for i, v in enumerate(sieve) if v]


def self_test():
    for t in (17, 18, 19):
        # min g = 1 exactly: g(u)-1 = u^2 q(u^2), q Bernstein >0
        cs = G[t]
        bern = [sum(Fraction(math.comb(k, i), math.comb(3, i)) * cs[i]
                    for i in range(k + 1)) for k in range(4)]
        assert all(b > 0 for b in bern), (t, bern)
        u = np.linspace(0, 1, 20001)
        gv = 1 + sum(float(c) * u ** (2 * i + 2)
                     for i, c in enumerate(cs))
        assert gv.min() >= 1 - 1e-12 and abs(gv[0] - 1) < 1e-12
        kern = KERNELS[(t, "deg8")]
        coeffs = kern["coeffs"]
        assert len(coeffs) - 1 == 17, (t, len(coeffs))   # F degree 17
        assert coeffs[0] == 1                            # F(0)=1
        assert sum(coeffs) == 0                          # F(1)=0 exact
        assert Fraction(2, 5) < kern["int_f"] < Fraction(1, 2)
        assert Fraction(7, 5) < kern["slope"] < Fraction(8, 5)
        s = np.linspace(0, 1, 20001)
        Fv = kern["f"](s, 1.0)
        assert Fv.min() >= -1e-12, (t, Fv.min())         # F>=0
        # 1-F(s) <= C*s with C=max ratio ~1.90 > slope (Lean arch
        # bound coefficient, grid check; slope alone is NOT enough)
        ratio = (1 - Fv[1:]) / s[1:]
        assert ratio.max() < 1.91 and ratio.max() > float(kern["slope"])
        # autocorrelation quadrature vs polynomial, Fhat=|ghat|^2/A0
        T = 16.0
        us = np.linspace(-T / 2, T / 2, 20001)
        g = 1 + sum(float(c) * (2 * us / T) ** (2 * i + 2)
                    for i, c in enumerate(cs))
        A0 = float(np.trapz(g * g, us))
        assert abs(A0 / T - float(kern["A0"]) / 2) < 1e-6, (t, A0)
        for x in (0.0, 0.13 * T, 0.5 * T, 0.9 * T):
            uu = np.linspace(-T / 2, T / 2 - x, 8001)
            gg = lambda v: 1 + sum(float(c) * (2 * v / T) ** (2 * i + 2)
                                   for i, c in enumerate(cs))
            direct = np.trapz(gg(uu) * gg(uu + x), uu) / A0
            assert abs(direct - float(kern["f"](x, T))) < 1e-7, (t, x)
        xs = np.linspace(0, T, 20001)
        for xi in (0.0, 0.3, 1.0, 2.7):
            fh = 2 * np.trapz(kern["f"](xs, T) * np.cos(xi * xs), xs)
            gh = np.trapz(g * np.exp(-1j * xi * us), us)
            assert abs(fh - abs(gh) ** 2 / A0) < 1e-6, (t, xi, fh)
            assert fh >= -1e-9
    # mutation: flipping c4 sign breaks min g>=1 / endpoint shape
    cs = list(G[17]); cs[3] = -cs[3]
    u = np.linspace(0, 1, 20001)
    gv = 1 + sum(float(c) * u ** (2 * i + 2) for i, c in enumerate(cs))
    assert gv.max() > 3, gv.max()
    print("RESULT sos_deg8 self_test=1 min_g_eq_1_bernstein=1 "
          "F_degree17=1 F0_1_F1_0_exact=1 int_f_in_2_5_1_2=1 "
          "slope_in_7_5_8_5=1 F_nonneg=1 one_minus_F_le_1p91_s_grid=1 "
          "autocorr_quad=1 fhat_sq_nonneg=1 mutation_rejected=1 "
          "delta_paid=0")


def main():
    t0 = time.time()
    self_test()
    summary = {}
    for t in (17, 18, 19):
        F = load(t)
        assert F["index"] & (F["index"] - 1) == 0
        claim = CLAIM[t]
        B0 = claim["B0"]
        # deg1 ideals incl. S odd primes (gp_sweep: odd p only)
        idls = gp_sweep(F["n"], CAP)
        terms = Terms(idls)
        roots = {p for p, fd in idls if fd == 1}
        pi_b0 = len(primes_upto(B0))
        active = len({(p, m) for p in roots for m in range(1, 40)
                      if p ** m <= B0})
        deg1_ideals_b0 = sum(1 for p, fd in idls if fd == 1 and p <= B0)
        assert pi_b0 == claim["pi"], (t, pi_b0)
        assert active == claim["active"], (t, active)
        kern = KERNELS[(t, "deg8")]
        T = math.log(B0)
        ceil, arch, pole_d = ceiling(F, T, kern)
        w = terms.W(T, kern, B0)
        m_pole = w - ceil
        m_nopole = m_pole + pole_d
        cross_nopole = crossover(F, terms, kern, pole=False)
        cross_pole = crossover(F, terms, kern, pole=True)
        assert cross_nopole == B0, (t, cross_nopole, B0)
        assert m_pole < 0 < m_nopole, (t, m_pole, m_nopole)
        cross_tri = crossover(F, terms, KERNELS[(t, "tri")], pole=True)
        cross_sos4 = crossover(F, terms, KERNELS[(t, "sos4")],
                               pole=True)
        # decoupled T at B0=2000: tied constraint is dominated
        dec = {}
        for name in ("deg8", "tri"):
            k2 = KERNELS[(t, name)]
            dec[name] = max((margin(F, terms, k2, 2000, pole=True,
                                    T=float(Tg)), float(Tg))
                            for Tg in np.arange(4.0, 40.25, 0.5))
        max_den = max(c.denominator for c in kern["coeffs"])
        print(f"RESULT sos_deg8 t={t} n={F['n']} d={F['d']} "
              f"claim_B0={B0} pi={pi_b0} active_pm={active} "
              f"deg1_ideals_le_B0={deg1_ideals_b0} "
              f"slope={float(kern['slope']):.4f} "
              f"int_f={float(kern['int_f']):.4f} "
              f"F_max_denominator={max_den} "
              f"W1={w:.4f} arch={arch:.4f} pole_over_d={pole_d:.4f} "
              f"margin_claim={claim['margin']:+.5f} "
              f"margin_no_pole={m_nopole:+.5f} "
              f"margin_with_pole={m_pole:+.5f} "
              f"cross_no_pole={cross_nopole} cross_with_pole={cross_pole} "
              f"claim_limit={claim['limit']} "
              f"cross_minus_limit_no_pole={cross_nopole - claim['limit']} "
              f"cross_minus_limit_with_pole={cross_pole - claim['limit']} "
              f"tied_cross_tri_pole={cross_tri} "
              f"tied_cross_sos4_pole={cross_sos4} "
              f"decoupled2000_deg8_margin={dec['deg8'][0]:+.2f}"
              f"@T{dec['deg8'][1]:.1f} "
              f"decoupled2000_tri_margin={dec['tri'][0]:+.2f}"
              f"@T{dec['tri'][1]:.1f} "
              "certified=0 delta_paid=0 grh_zetaL=1")
        summary[t] = dict(cross_pole=cross_pole,
                          cross_nopole=cross_nopole, m_pole=m_pole,
                          pole_d=pole_d, cross_tri=cross_tri,
                          cross_sos4=cross_sos4)
    print("RESULT sos_deg8_summary "
          + " ".join(
              f"t{t}_cross_nopole={summary[t]['cross_nopole']}"
              f"_cross_pole={summary[t]['cross_pole']}"
              f"_margin_pole={summary[t]['m_pole']:+.3f}"
              f"_pole_d={summary[t]['pole_d']:.3f}"
              f"_tri={summary[t]['cross_tri']}"
              f"_sos4={summary[t]['cross_sos4']}"
              for t in (17, 18, 19))
          + " pi_active_exact=1 cross_exact_only_no_pole=1 "
            "pole_omission_load_bearing=1 l2_limit_unverified=1 "
            "tied_deg1_regime_dominated_by_decoupled=1 "
            f"elapsed_s={time.time() - t0:.1f} "
            "certified=0 delta_paid=0 closes=0 grh_zetaL=1 "
            "conditional_only=1")
    return 0


if __name__ == "__main__":
    sys.exit(main())
