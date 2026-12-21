#!/usr/bin/env python3
"""Rational SoS kernel g(u)=1+4u^2, F=g*g audit, t17/t18/C19.

Claim under test (2026-12-21 paste): "simple integer self-convolution
g(u)=1+4u^2, F=g*g cuts B0* by 38%-41% vs Triangle
(3,310/4,212/4,695, or 465/576/634 primes), proves Fhat(gamma)>=0
in one line via sq_nonneg, fits inside <1 min Lean 4 compilation"
(GRH test-function track; inert-prime masking not in this claim).

RECONSTRUCTION (claim omits support/normalisation, both load-bearing):
literal g(u)=1+4u^2 on R is not in L1/L2, its self-convolution
diverges and Fhat>=0 as a function is meaningless.  The only reading
that is a BDDF/GRH test function is the truncated, normalised
autocorrelation (g even, so convolution = autocorrelation)
  g_T(t) = 1+4(t/T)^2  for |t|<=T/2, else 0,
  F_T(x) = A(x)/A(0),  A(x)=int g_T(t)g_T(t+x)dt,  support |x|<=T.
Exact rational form (derived by Fraction polynomial integration
below, s=|x|/T in [0,1]):
  F(s) = 1 - (15/7)s + (20/7)s^2 - (10/7)s^3 - (2/7)s^5
       = (1-s)(1 - (8/7)s + (12/7)s^2 + (2/7)s^3 + (2/7)s^4) >= 0,
  A(0)/T = 28/15, int g_T/T = 4/3, int_0^1 F = 10/21,
  F'(0+) = -15/(7T)  (cusp; triangle slope -1/T, f_cos slope 0),
  1-F(s) <= (15/7)s exactly, so the Lean-consumable arch bound is
  arch <= (15/7)(n pi^2/2 + 4)/T, i.e. 15/7 x the triangle bound.
Fhat = |ghat_T|^2/A(0) >= 0 mathematically; in Lean sq_nonneg is
only the last line after Fourier transform, convolution theorem,
integrability and normalisation are formalised (or, in a discrete
finite analogue, after error bounds vs the continuous explicit
formula, which the claim does not supply).  F is not C1 at 0 or
+-T (slope jumps 15/(7T)), so Fhat decays only O(gamma^-2), worse
than f_cos/Hann O(gamma^-4/-6) for contour-edge killing.  Prime
terms are degree-5 polynomials in log p (denominator 7) vs the
triangle's linear term: rational, but strictly more enclosure work
per record than the banked triangle certificate (pdf_interval.py).

PRICING (actual sums, GP factormod cap 20000, degree checksum;
GRH(zeta_L) ceiling as in grh_triangle_audit.py / pdf_interval.py):
  W = sum_{ideals Q<=B0} sum_m 2logQ/Q^(m/2) F(m logQ),
  ceil = log|D_K|-n(gamma+log8pi)-pi/2 + arch_exact + pole_exact/d.
Two operating regimes, stated whole in every row:
  (i) TIED T=log B0 -- the regime of the claimed numbers: claimed
      B0* 3310/4212/4695 are 38-41% below the external triangle
      crossovers 5352/7055/7976, which grh_triangle_audit.py already
      showed are the c=log B0 operating point, not optimised c.
  (ii) DECOUPLED T optimised on a grid (support and B0 independent;
      dropping Q>B0 valid for any T since F>=0, Fhat>=0).
W_all+S counts every non-S ideal as split plus free S weight;
W_deg1 drops S and deg>1 (witness-realistic lower bound).
Controls: triangle (a=0), a=16 reading (u in [-1,1], endpoints 5),
parabola a=-4 (sign flip, g vanishes at endpoints, slope 0), f_cos,
and an a-scan.  Unconditional spot check at B0=20000 included.
certified=0, delta_paid=0, closes=0, GRH(zeta_L) conditional only;
margin>0 is necessary, not sufficient (alpha witnesses + Poitou /
GRH explicit-formula Lean package owed).  No Lean/heavy run here:
the <1min compilation claim is unmeasured, Python timing is a proxy
only, never Lean kernel throughput.

MEASURED (2026-12-21, this script EXIT:0, actual sums): claim NOT
reproduced under any reconstructed convention.  Even tied T=log B0
(all+S, exact ceiling, generous): sos4 crossover 5000/6398/5731
t17/t18/C19, not 3310/4212/4695; margin at claimed B0 is
-12.87/-13.94/-7.45; cut vs actual triangle tied crossover
5800/7386/6664 is only 14/13/14%, not 38-41% (the 38-41% is
against the external triangle numbers, themselves the tied
operating point).  Decoupled T optimised, sos4 is strictly worse
than triangle and f_cos: deg1 crossover (grid 100) 1200/2700/1100
vs triangle 700/1800/600 and f_cos 500/1300/400; B0=2000 deg1
margin +19.33/-11.51/+27.13 vs triangle +43.67/+6.02/+56.33
(calibration: pdf_interval triangle deg1 bound-ceiling margins
+43.63/+5.94/+56.31).  a-scan is monotone decreasing in a at
B0=2000: a=4 is far from optimal in its own family.  Salvage:
the sign flip a=-4, g(u)=1-4u^2, F=1-5s^2+5s^3-s^5 (rational,
slope 0, 1-F<=5s^2) essentially ties f_cos (deg1 margin
+55.94/+14.29/+71.94 vs f_cos +55.54/+13.74/+71.64; same grid
crossovers) with no trig enclosures -- if a rational SoS
certificate is wanted, that is the kernel, not 1+4u^2.
Unconditional spot check B0=20000: sos4 margin worse than
triangle/f_cos at every t.  delta_paid=0 closes=0.

Friction: kernel claims must state support, normalisation, and the
(T,B0) operating regime -- a B0* cut measured only at T=log B0
against a triangle baseline also frozen at T=log B0 does not
survive decoupling T, which is free.  Rule recorded here: every
B0*/margin quote states kernel, T (tied or optimised), W variant
(all+S vs deg1), and exact-vs-bound ceiling.
"""
import math, sys, time
from fractions import Fraction
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bddf_fcos_thresholds import GAMMA, f_cos, gp_s_ideals, gp_sweep, load

CAP = 20000
CLAIM_B0 = {17: 3310, 18: 4212, 19: 4695}
CLAIM_PRIMES = {17: 465, 18: 576, 19: 634}
EXT_TRI_CROSS = {17: 5352, 18: 7055, 19: 7976}
ZETA3 = 1.2020569031595942


# ---- exact kernel polynomials F_a(s), g(u)=1+a u^2 on [-1/2,1/2] ----
def f_coeffs(a):
    """Exact Fraction coeffs (low->high) of F_a(s)=A(s)/A(0),
    A(s)=int_{-1/2}^{1/2-s} (1+a u^2)(1+a(u+s)^2) du."""
    a = Fraction(a)
    # integrand as dict (pow_u, pow_s) -> coeff
    terms = {}
    def add(pu, ps, c):
        terms[(pu, ps)] = terms.get((pu, ps), Fraction(0)) + c
    add(0, 0, Fraction(1))
    add(2, 0, a)                       # a u^2
    add(2, 0, a); add(1, 1, 2 * a); add(0, 2, a)          # a(u+s)^2
    add(4, 0, a * a); add(3, 1, 2 * a * a); add(2, 2, a * a)  # a^2 u^2(u+s)^2
    poly = {}  # pow_s -> coeff of A(s)
    for (pu, ps), c in terms.items():
        k = pu + 1
        # int_{-1/2}^{1/2-s} u^pu du = ((1/2-s)^k - (-1/2)^k)/k
        for j in range(k + 1):
            coef = Fraction(math.comb(k, j)) * Fraction(1, 2) ** (k - j) \
                * (-1) ** j / k
            poly[ps + j] = poly.get(ps + j, Fraction(0)) + c * coef
        poly[ps] -= c * Fraction(-1, 2) ** k / k
    A0 = poly[0]
    coeffs = [poly.get(i, Fraction(0)) / A0 for i in range(max(poly) + 1)]
    while len(coeffs) > 1 and coeffs[-1] == 0:
        coeffs.pop()
    return coeffs, A0


def make_kernel(a):
    coeffs, A0 = f_coeffs(a)
    cf = [float(c) for c in coeffs]
    def f(x, T):
        s = np.abs(np.asarray(x, dtype=float)) / T
        y = np.zeros_like(s)
        for c in reversed(cf):
            y = y * s + c
        return np.where(s >= 1.0, 0.0, y)
    int_f = sum(c / (i + 1) for i, c in enumerate(coeffs))  # int_0^1 F
    slope = -coeffs[1] if len(coeffs) > 1 else Fraction(0)  # -F'(0)
    return dict(name=f"a{a}", a=a, coeffs=coeffs, A0=A0, f=f,
                int_f=int_f, slope=slope)


KERNELS = {name: make_kernel(a) for name, a in
           [("tri", 0), ("sos4", 4), ("sos16", 16), ("parab", -4)]}
KERNELS["cos"] = dict(name="cos", a=None, coeffs=None, f=lambda x, T: f_cos(x, T),
                      int_f=4 / math.pi ** 2,
                      slope=Fraction(0))


# ---- ceiling (exact quadrature, cached) ----
_ARCH_XS = np.concatenate([np.linspace(0, 1, 801),
                           np.linspace(1, 8, 1401)[1:],
                           np.linspace(8, 64, 1601)[1:]])
_CEIL = {}


def ceiling(F, T, kernel, grh=True):
    key = (F["n"], F["d"], round(T, 6), kernel["name"], grh)
    if key in _CEIL:
        return _CEIL[key]
    f = kernel["f"]
    xs = _ARCH_XS
    with np.errstate(divide="ignore", invalid="ignore", over="ignore"):
        if grh:
            H = F["n"] / (2 * np.sinh(xs / 2)) + 1 / (2 * np.cosh(xs / 2))
        else:
            H = F["n"] / np.sinh(xs) + 1 / (1 + np.cosh(xs))
    H[0] = 0.0
    g = (1 - f(xs, T)) * H
    # x->0 limit: (1-F)~slope*x/T (or quad), H~n/x (grh) / n/x (uncond)
    g[0] = float(kernel["slope"]) * F["n"] / T
    arch = float(np.trapz(g, xs))
    if grh:
        # pole = int_{-T}^T F 2cosh(x/2) dx, Simpson
        px = np.linspace(-T, T, 4001)
        pv = f(px, T) * 2 * np.cosh(px / 2)
        pole = float((T / 2000 / 3) * (pv[0] + pv[-1]
                     + 4 * pv[1:-1:2].sum() + 2 * pv[2:-1:2].sum()))
        c0 = F["logD"] - F["n"] * (GAMMA + math.log(8 * math.pi)) - math.pi / 2
        ceil = c0 + arch + pole / F["d"]
        # Lean-consumable arch bound
        if kernel["a"] is not None and kernel["slope"] > 0:
            # 1-F(s) <= slope*s on [0,1] for a>=0 kernels (checked in
            # self-test for sos4; triangle slope=1 is equality)
            arch_b = float(kernel["slope"]) * (F["n"] * math.pi ** 2 / 2 + 4) / T
        elif kernel["a"] == -4:
            arch_b = 5.0 / T ** 2 * (14 * ZETA3 * F["n"] + math.pi ** 3 / 2)
        else:
            arch_b = math.pi ** 2 / (2 * T ** 2) * \
                (14 * ZETA3 * F["n"] + math.pi ** 3 / 2)
        ceil_b = c0 + arch_b + pole / F["d"]
    else:
        pole = 4.0 * T * float(kernel["int_f"])  # 4 int_0^T F dx
        ceil = F["C0"] + arch + pole / F["d"]
        ceil_b = ceil
        arch_b = arch
    out = dict(ceil=ceil, ceil_b=ceil_b, arch=arch, arch_b=arch_b,
               pole_d=pole / F["d"])
    _CEIL[key] = out
    return out


# ---- prime-ideal terms ----
class Terms:
    """Flattened (Q, x=m logQ, coeff) sorted by Q; W(T,B0) via
    cumulative weights per T (reused across B0 scans)."""
    def __init__(self, ideals, grh=True):
        rows = []
        for p, fd in ideals:
            Q = float(p) ** fd
            lQ = fd * math.log(p)
            m = 1
            while m * lQ < 64:
                c = (2 * lQ / Q ** (m / 2)) if grh \
                    else (4 * lQ / (Q ** m + 1))
                if c < 1e-15 and m > 1:
                    break
                rows.append((Q, m * lQ, c))
                m += 1
        rows.sort()
        self.Q = np.array([r[0] for r in rows])
        self.x = np.array([r[1] for r in rows])
        self.c = np.array([r[2] for r in rows])

    def W(self, T, kernel, B0):
        mask = (self.Q <= B0) & (self.x < T)
        if not mask.any():
            return 0.0
        return float(np.sum(self.c[mask] * kernel["f"](self.x[mask], T)))

    def cum_weights(self, T, kernel):
        w = np.where(self.x < T, self.c * kernel["f"](self.x, T), 0.0)
        return np.cumsum(w)

    def W_from_cum(self, cum, B0):
        i = int(np.searchsorted(self.Q, B0, side="right")) - 1
        return float(cum[i]) if i >= 0 else 0.0


def self_test():
    k = KERNELS["sos4"]
    assert k["coeffs"] == [Fraction(1), Fraction(-15, 7), Fraction(20, 7),
                           Fraction(-10, 7), Fraction(0), Fraction(-2, 7)], \
        k["coeffs"]
    assert k["A0"] == Fraction(28, 15) and k["int_f"] == Fraction(10, 21)
    assert k["slope"] == Fraction(15, 7)
    assert KERNELS["tri"]["coeffs"] == [Fraction(1), Fraction(-1)]
    assert KERNELS["parab"]["coeffs"] == [Fraction(1), Fraction(0),
                                          Fraction(-5), Fraction(5),
                                          Fraction(0), Fraction(-1)]
    for name, kern in KERNELS.items():
        if name == "cos":
            continue
        assert abs(float(kern["f"](0.0, 10.0)) - 1) < 1e-12
        assert abs(float(kern["f"](10.0, 10.0))) < 1e-12
        s = np.linspace(0, 1, 20001)
        assert kern["f"](s, 1.0).min() >= -1e-12, name
    # factorisation + 1-F <= (15/7)s, exact on grid
    s = np.linspace(0, 1, 20001)
    Fv = k["f"](s, 1.0)
    fac = (1 - s) * (1 - 8 * s / 7 + 12 * s ** 2 / 7
                     + 2 * s ** 3 / 7 + 2 * s ** 4 / 7)
    assert np.max(np.abs(Fv - fac)) < 1e-12
    assert np.all(1 - Fv <= 15 * s / 7 + 1e-12)
    # autocorrelation quadrature vs polynomial; Fhat = |ghat|^2/A0 >= 0
    T = 16.0
    us = np.linspace(-T / 2, T / 2, 20001)
    g = 1 + 4 * (us / T) ** 2
    A0 = float(np.trapz(g * g, us))
    assert abs(A0 / T - 28 / 15) < 1e-6
    for x in (0.0, 0.13 * T, 0.5 * T, 0.9 * T):
        uu = np.linspace(-T / 2, T / 2 - x, 8001)
        direct = np.trapz((1 + 4 * (uu / T) ** 2)
                          * (1 + 4 * ((uu + x) / T) ** 2), uu) / A0
        assert abs(direct - float(k["f"](x, T))) < 1e-7, x
    xs = np.linspace(0, T, 20001)
    for xi in (0.0, 0.3, 1.0, 2.7, 10.0):
        fh = 2 * np.trapz(k["f"](xs, T) * np.cos(xi * xs), xs)
        gh = np.trapz(g * np.exp(-1j * xi * us), us)
        assert abs(fh - abs(gh) ** 2 / A0) < 1e-6, (xi, fh)
        assert fh >= -1e-9
    # cusp: slope jump at 0 and at T (Fourier decay only O(gamma^-2))
    eps = 1e-6
    slope0 = float((1 - k["f"](eps, 1.0)) / eps)
    assert abs(slope0 - 15 / 7) < 1e-4, slope0
    # literal untruncated g is not L2: int_{-R}^R (1+4u^2)^2 du ~ 32 R^5/5
    for R in (10.0, 20.0):
        val = 2 * (R + 8 * R ** 3 / 3 + 16 * R ** 5 / 5)
        assert val > R ** 5
    # arch bound >= exact arch at sample points, all kernels
    for t in (17, 18, 19):
        F = load(t)
        for kern in KERNELS.values():
            for T in (8.0, 16.0, 25.0):
                c = ceiling(F, T, kern, grh=True)
                assert c["arch_b"] >= c["arch"] - 1e-9, (t, kern["name"], T)
                assert c["ceil_b"] >= c["ceil"] - 1e-9
    print("RESULT sos_kernel self_test=1 coeffs_exact=1 A0=28/15 "
          "int_f=10/21 slope=15/7 factorised_nonneg=1 "
          "one_minus_f_le_15s_over_7=1 autocorr_quad=1 fhat_sq_nonneg=1 "
          "cusp_slope_jump=1 untruncated_not_L2=1 arch_bound_ge_exact=1 "
          "delta_paid=0")


def tied_cross(F, terms_all, terms_s, kernel, deg1_terms=None):
    """First B0 (scan step 5, refine step 1) with margin>=0 at
    T=log B0, exact ceiling.  deg1_terms set => deg1-only, no S."""
    def margin(B0):
        T = math.log(B0)
        if deg1_terms is not None:
            w = deg1_terms.W(T, kernel, B0)
        else:
            w = terms_all.W(T, kernel, B0) + terms_s.W(T, kernel, 10 ** 18)
        return w - ceiling(F, T, kernel)["ceil"]
    prev = None
    for B0 in range(200, 12001, 5):
        if margin(B0) >= 0:
            lo = prev if prev is not None else B0
            for b in range(max(200, lo), B0 + 1):
                if margin(b) >= 0:
                    return b, margin(b)
            return B0, margin(B0)
        prev = B0
    return None, margin(12000)


def opt_scan(F, terms_all, terms_s, terms_deg1, kernel):
    """Decoupled T grid; returns opt margins at B0=2000 and
    crossover B0 (grid 100) for all+S and deg1-noS."""
    Tgrid = np.arange(4.0, 40.25, 0.25)
    B0grid = np.arange(200, 8100, 100)
    best_all = {int(b): (-1e18, None) for b in B0grid}
    best_deg1 = {int(b): (-1e18, None) for b in B0grid}
    at2000 = {}
    for T in Tgrid:
        T = float(T)
        ceil = ceiling(F, T, kernel)["ceil"]
        cum_all = terms_all.cum_weights(T, kernel)
        cum_deg1 = terms_deg1.cum_weights(T, kernel)
        wS = terms_s.W(T, kernel, 10 ** 18)
        for b in B0grid:
            b = int(b)
            m_all = wS + terms_all.W_from_cum(cum_all, b) - ceil
            if m_all > best_all[b][0]:
                best_all[b] = (m_all, T)
            m_d = terms_deg1.W_from_cum(cum_deg1, b) - ceil
            if m_d > best_deg1[b][0]:
                best_deg1[b] = (m_d, T)
    def cross(best):
        for b in sorted(best):
            if best[b][0] >= 0:
                return b, best[b][1], best[b][0]
        return None, None, best[max(best)][0]
    return (best_all[2000], best_deg1[2000],
            cross(best_all), cross(best_deg1))


def main():
    t0 = time.time()
    self_test()
    summary = {}
    for t in (17, 18, 19):
        F = load(t)
        assert F["index"] & (F["index"] - 1) == 0
        idls = [(p, fd) for p, fd in gp_sweep(F["n"], CAP)
                if p not in F["s_fin"]]
        terms_all = Terms([(p, fd) for p, fd in idls if p ** fd <= CAP])
        terms_deg1 = Terms([(p, fd) for p, fd in idls if fd == 1])
        odd = [p for p in F["s_fin"] if 2 < p <= 2_000_000]
        terms_s = Terms([(2, 1)] + gp_s_ideals(F["n"], odd))
        deg1_count = lambda B0: sum(1 for p, fd in idls
                                    if fd == 1 and p <= B0)
        pi_count = lambda B0: len({p for p, fd in idls if p <= B0})
        rows = {}
        for name in ("tri", "sos4", "sos16", "parab", "cos"):
            kern = KERNELS[name]
            cross_tied, _ = tied_cross(F, terms_all, terms_s, kern)
            (m_all_2000, T_all), (m_d_2000, T_d), cross_all, cross_deg1 = \
                opt_scan(F, terms_all, terms_s, terms_deg1, kern)
            rows[name] = dict(cross_tied=cross_tied,
                              m_all_2000=m_all_2000, T_all=T_all,
                              m_d_2000=m_d_2000, T_d=T_d,
                              cross_all=cross_all, cross_deg1=cross_deg1)
            print(f"RESULT sos_kernel t={t} kernel={name} regime=GRH_zetaL "
                  f"tied_cross_allS={cross_tied} "
                  f"opt2000_allS_T={T_all:.2f} opt2000_allS_margin={m_all_2000:+.3f} "
                  f"opt2000_deg1_T={T_d:.2f} opt2000_deg1_margin={m_d_2000:+.3f} "
                  f"opt_cross_allS={cross_all[0]} opt_cross_deg1={cross_deg1[0]} "
                  f"certified=0 delta_paid=0 grh_zetaL=1")
        # claimed operating point, sos4 tied, both W variants + bound ceil
        kern = KERNELS["sos4"]
        B0c = CLAIM_B0[t]
        T = math.log(B0c)
        c = ceiling(F, T, kern)
        w_all = terms_all.W(T, kern, B0c) + terms_s.W(T, kern, 10 ** 18)
        w_deg1 = terms_deg1.W(T, kern, B0c)
        # a-scan at B0=2000 decoupled (deg1) and tied at claimed B0
        a_rows = []
        for a in (-4, -2, 0, 2, 4, 8, 16):
            ka = make_kernel(a)
            best = max((terms_deg1.W(float(Tg), ka, 2000)
                        - ceiling(F, float(Tg), ka)["ceil"], float(Tg))
                       for Tg in np.arange(4.0, 40.25, 0.5))
            a_rows.append((a, best[0], best[1]))
        print(f"RESULT sos_kernel_claim t={t} claim_B0={B0c} "
              f"claim_primes={CLAIM_PRIMES[t]} pi_actual={pi_count(B0c)} "
              f"deg1_actual={deg1_count(B0c)} deg1_at_2000={deg1_count(2000)} "
              f"sos4_tied_margin_allS_exact={w_all - c['ceil']:+.3f} "
              f"sos4_tied_margin_deg1_exact={w_deg1 - c['ceil']:+.3f} "
              f"sos4_tied_margin_allS_boundceil={w_all - c['ceil_b']:+.3f} "
              f"arch_exact={c['arch']:.3f} arch_bound={c['arch_b']:.3f} "
              f"pole_d={c['pole_d']:.3f} "
              f"tri_tied_cross={rows['tri']['cross_tied']} "
              f"ext_tri_cross={EXT_TRI_CROSS[t]} "
              f"sos4_tied_cross={rows['sos4']['cross_tied']} "
              f"a_scan_opt2000_deg1=" +
              ",".join(f"a{a}:{m:+.2f}@T{Tg:.1f}" for a, m, Tg in a_rows) +
              " certified=0 delta_paid=0 grh_zetaL=1")
        # unconditional spot check B0=20000, T optimised
        terms_all_u = Terms([(p, fd) for p, fd in idls if p ** fd <= CAP],
                            grh=False)
        terms_s_u = Terms([(2, 1)] + gp_s_ideals(F["n"], odd), grh=False)
        u_rows = []
        for name in ("tri", "sos4", "parab", "cos"):
            kern_u = KERNELS[name]
            best = max((terms_all_u.W(float(Tg), kern_u, CAP)
                        + terms_s_u.W(float(Tg), kern_u, 10 ** 18)
                        - ceiling(F, float(Tg), kern_u, grh=False)["ceil"],
                        float(Tg))
                       for Tg in np.arange(8.0, 200.5, 2.0))
            u_rows.append((name, best[0], best[1]))
        print(f"RESULT sos_kernel_uncond t={t} B0={CAP} " +
              " ".join(f"{n}_margin={m:+.3f}@T{Tg:.0f}"
                       for n, m, Tg in u_rows) +
              " certified=0 delta_paid=0 grh=1")
        summary[t] = rows
    def g(t, name, key):
        return summary[t][name][key]
    print("RESULT sos_kernel_summary "
          + " ".join(
              f"t{t}_tied_tri={g(t,'tri','cross_tied')}"
              f"_tied_sos4={g(t,'sos4','cross_tied')}"
              f"_claim={CLAIM_B0[t]}"
              f"_opt_cross_allS_tri={g(t,'tri','cross_all')[0]}"
              f"_sos4={g(t,'sos4','cross_all')[0]}"
              f"_cos={g(t,'cos','cross_all')[0]}"
              f"_opt_cross_deg1_tri={g(t,'tri','cross_deg1')[0]}"
              f"_sos4={g(t,'sos4','cross_deg1')[0]}"
              f"_opt2000_deg1_margin_tri={g(t,'tri','m_d_2000'):+.2f}"
              f"_sos4={g(t,'sos4','m_d_2000'):+.2f}"
              for t in (17, 18, 19))
          + f" elapsed_s={time.time() - t0:.1f} lean_compile_measured=0 "
            "certified=0 delta_paid=0 closes=0 grh_zetaL=1 conditional_only=1")
    return 0


if __name__ == "__main__":
    sys.exit(main())
