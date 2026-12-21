#!/usr/bin/env python3
"""Triangle test-function GRH(zeta_L) crossover audit, t17/t18/C19.

DELTA ONLY.  External bundle (2026-12-21) claims, for triangle
g(x)=max(0,1-|x|/c): margins at B0=2000 of -22.82/-30.24/-35.19
and crossovers B0*=5352/7055/7976 (t17/t18/C19), and diagnoses our
f_cos margins +63/+26/+81 at B0=2000 as normalisation errors
(B/d scaling, pole, I_arch, log4pi vs log8pi, attenuation).

Prior re-audit (grh_reaudit.py) already pinned the formula:
prime coeff 2 forced by unconditional limit F=f/cosh(x/2);
substituting that F into the GRH ceiling reproduces the
unconditional ceiling exactly; support and B0 are independent
parameters (only cost of large support is pole/d, included).
This script audits the triangle numbers themselves with ACTUAL
prime-ideal sums (GP factormod, degree checksum sum f*e=n):

  W(B0,c) = W_S + sum_{non-S ideals, Q<=B0} sum_{m>=1}
            2 logQ / Q^(m/2) * max(0, 1 - m logQ/c)
  ceil(c) = log|D_K| - n(gamma+log8pi) - pi/2
            + int_0^inf (1-g) H_GRH dx + pole(c)/d,
  H_GRH = n/(2 sinh(x/2)) + 1/(2 cosh(x/2)),  r1=1,
  pole(c) = int_{-c}^c g(x) 2cosh(x/2) dx  (closed form below).

Triangle g>=0 and ghat>=0 (autocorrelation of a rectangle), so
dropping Q>B0 is valid for ANY c; no c=log(B0) condition exists.
Scored per field: (a) B0=2000 at c=log(B0) [external operating
point] and at c optimised on a grid; (b) margin at external B0*
under both conventions; (c) our crossover B0 under c=log(B0)
(scan over ideal-norm thresholds) and under c optimised
(B0 grid).  deg1+S margin (witness-realistic) at B0=2000, c opt.

W_all counts every non-S ideal <=B0 as split: certified=0,
delta_paid=0, GRH(zeta_L) conditional only, never unconditional.
Friction: external crossover quoted without the (c,B0) pair;
rule -- every margin/crossover quote states c and whether c was
tied to log(B0) or optimised, since that choice moves B0* by
an order of magnitude.
"""
import math, sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bddf_fcos_thresholds import GAMMA, gp_s_ideals, gp_sweep, load

EXT_MARGIN_2000 = {17: -22.82, 18: -30.24, 19: -35.19}
EXT_CROSS = {17: 5352, 18: 7055, 19: 7976}
CAP = 20000


def g_tri(x, c):
    return np.maximum(0.0, 1.0 - np.abs(np.asarray(x, dtype=float)) / c)


def pole_tri(c):
    """int_{-c}^c (1-|x|/c) 2cosh(x/2) dx, closed form.
    = 4 int_0^c (1-x/c) cosh(x/2) dx
    int cosh(x/2)=2sinh(x/2); int x cosh(x/2)=2x sinh(x/2)-4cosh(x/2).
    = 4[2sinh(c/2) - (2c sinh(c/2)-4cosh(c/2)+4)/c]
    = 16 (cosh(c/2)-1)/c."""
    return 16.0 * (math.cosh(c / 2.0) - 1.0) / c


def arch_tri(n, c, npts=4001):
    xs = np.concatenate([np.linspace(0, 1, 801),
                         np.linspace(1, 8, 1401)[1:],
                         np.linspace(8, 40, npts)[1:]])
    with np.errstate(divide="ignore", invalid="ignore"):
        H = n / (2 * np.sinh(xs / 2)) + 1.0 / (2 * np.cosh(xs / 2))
    with np.errstate(invalid="ignore"):
        g = (1.0 - g_tri(xs, c)) * H
    g[0] = n / c  # (1-g)~x/c, H~n/x
    return float(np.trapz(g, xs))


_ARCH = {}


def ceiling(F, c):
    key = (F["n"], round(c, 6))
    if key not in _ARCH:
        _ARCH[key] = arch_tri(F["n"], c)
    c0 = F["logD"] - F["n"] * (GAMMA + math.log(8 * math.pi)) - math.pi / 2
    return c0 + _ARCH[key] + pole_tri(c) / F["d"], c0, _ARCH[key], \
        pole_tri(c) / F["d"]


def W_of(Qs, c, B0):
    Qs = Qs[Qs <= B0]
    if Qs.size == 0:
        return 0.0
    lQ = np.log(Qs)
    tot, m = 0.0, 1
    while m * lQ.min() < c:
        x = m * lQ
        mask = x < c
        if mask.any():
            tot += float(np.sum(2.0 * lQ[mask] / Qs[mask] ** (m / 2.0)
                                * (1.0 - x[mask] / c)))
        m += 1
    return tot


_S = {}


def s_norms(F):
    key = (F["n"], tuple(F["s_fin"]))
    if key not in _S:
        odd = [p for p in F["s_fin"] if 2 < p <= 2_000_000]
        _S[key] = np.array([2.0] + [float(p) ** f
                                    for p, f in gp_s_ideals(F["n"], odd)])
    return _S[key]


def margin(F, Qs, sQs, c, B0):
    ceil, c0, arch, pole_d = ceiling(F, c)
    wS = W_of(sQs, c, 10 ** 18)
    w = W_of(Qs, c, B0)
    return dict(c=c, B0=B0, ceil=ceil, c0=c0, arch=arch, pole_d=pole_d,
                wS=wS, w=w, margin=wS + w - ceil)


def opt_c(F, Qs, sQs, B0):
    return max((margin(F, Qs, sQs, float(c), B0)
                for c in np.arange(4.0, 40.25, 0.25)),
               key=lambda r: r["margin"])


def self_test():
    # triangle = autocorrelation of rectangle [-c/2,c/2], g(0)=1, >=0
    for c in (7.6, 16.0):
        ts = np.linspace(-c, c, 20001)
        rect = (np.abs(ts) <= c / 2).astype(float)
        norm = np.trapz(rect * rect, ts)
        for x in (0.3 * c, 0.7 * c):
            sh = (np.abs(ts + x) <= c / 2).astype(float)
            assert abs(np.trapz(rect * sh, ts) / norm
                       - float(g_tri(x, c))) < 2e-3, (c, x)
        assert abs(float(g_tri(0.0, c)) - 1.0) < 1e-12
        # pole closed form vs quadrature
        xs = np.linspace(-c, c, 20001)
        quad = float(np.trapz(g_tri(xs, c) * 2 * np.cosh(xs / 2), xs))
        assert abs(quad - pole_tri(c)) < 1e-3 * max(1.0, quad), (c, quad)
        # arch quadrature refinement stability
        assert abs(arch_tri(33, c) - arch_tri(33, c, npts=8001)) < 1e-3
    # coeff pin: 2logQ/Q^(m/2)/cosh(m logQ/2) = 4logQ/(Q^m+1)
    for Q, m in [(3, 1), (101, 2), (2000, 1)]:
        lhs = 2 * math.log(Q) / Q ** (m / 2) / math.cosh(m * math.log(Q) / 2)
        assert abs(lhs - 4 * math.log(Q) / (Q ** m + 1)) < 1e-12
    print("RESULT grh_triangle_audit self_test=1 tri_autocorr=1 "
          "pole_closed_form=1 arch_stable=1 coeff_pin=1")


def main():
    self_test()
    rows = []
    for t in (17, 18, 19):
        F = load(t)
        assert F["index"] & (F["index"] - 1) == 0, F["index"]
        idls = [(p, f) for p, f in gp_sweep(F["n"], CAP)
                if p not in F["s_fin"]]
        Qs = np.array(sorted(float(p) ** f for p, f in idls
                             if float(p) ** f <= CAP))
        Qs_deg1 = np.array(sorted(float(p) for p, f in idls
                                  if f == 1 and p <= CAP))
        sQs = s_norms(F)
        # (a) B0=2000: c=log B0 vs c optimised
        r_log = margin(F, Qs, sQs, math.log(2000), 2000)
        r_opt = opt_c(F, Qs, sQs, 2000)
        r_opt_deg1 = margin(F, Qs_deg1, sQs, r_opt["c"], 2000)
        # (b) external crossover B0*
        Bstar = EXT_CROSS[t]
        r_star_log = margin(F, Qs, sQs, math.log(Bstar), Bstar)
        r_star_opt = opt_c(F, Qs, sQs, Bstar)
        # (c1) our crossover, c=log(B0), scan ideal-norm thresholds
        cross_log = None
        for B0 in sorted(set(int(q) for q in Qs if q >= 100)):
            if margin(F, Qs, sQs, math.log(B0), B0)["margin"] >= 0:
                cross_log = B0
                break
        # (c2) our crossover, c optimised, B0 grid step 100
        cross_opt = None
        for B0 in range(200, 8100, 100):
            if opt_c(F, Qs, sQs, B0)["margin"] >= 0:
                cross_opt = B0
                break
        print(f"t={t} n={F['n']} d={F['d']} c0={r_log['c0']:.3f} "
              f"ideals_le_cap={Qs.size}")
        print(f"  B0=2000 c=logB0={r_log['c']:.3f} ceil={r_log['ceil']:.3f} "
              f"arch={r_log['arch']:.3f} pole/d={r_log['pole_d']:.3f} "
              f"W_S={r_log['wS']:.3f} W={r_log['w']:.3f} "
              f"margin={r_log['margin']:+.3f} ext={EXT_MARGIN_2000[t]:+.2f}")
        print(f"  B0=2000 c_opt={r_opt['c']:.2f} ceil={r_opt['ceil']:.3f} "
              f"arch={r_opt['arch']:.3f} pole/d={r_opt['pole_d']:.3f} "
              f"W_S={r_opt['wS']:.3f} W={r_opt['w']:.3f} "
              f"margin={r_opt['margin']:+.3f} "
              f"margin_deg1S={r_opt_deg1['margin']:+.3f}")
        print(f"  ext_B0star={Bstar} margin_c_log={r_star_log['margin']:+.3f} "
              f"c_opt={r_star_opt['c']:.2f} "
              f"margin_c_opt={r_star_opt['margin']:+.3f}")
        print(f"  cross_c_logB0={cross_log} cross_c_opt_grid100={cross_opt} "
              f"ext_cross={Bstar}")
        rows.append((t, r_log, r_opt, cross_log, cross_opt))
    print("RESULT grh_triangle_audit_summary "
          + " ".join(f"t{t}_margin2000_clog={rlog['margin']:+.2f}"
                     f"_copt={ropt['margin']:+.2f}"
                     f"_cross_clog={clog}_cross_copt={copt}"
                     for t, rlog, ropt, clog, copt in rows)
          + " certified=0 delta_paid=0 grh_zetaL=1 conditional_only=1")


if __name__ == "__main__":
    main()
