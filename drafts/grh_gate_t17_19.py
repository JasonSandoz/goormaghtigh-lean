#!/usr/bin/env python3
"""Targeted GRH(zeta_L) BDDF gate, t17/t18/C19, ACTUAL sums (DELTA ONLY).

External design (2026-12-21, Exit B): isolate {17,18,19} behind GRH
for zeta_L, L/K putative unramified elementary 2-extension,
d=2^(B+1).  Under GRH the cosh(x/2) denominator disappears:
F=f (not f/cosh(x/2)), prime weight per split prime ideal, norm Q,

  w_GRH(Q) = sum_{m>=1} 2 logQ / Q^(m/2) * f(m logQ)

(coefficient pinned by unconditional limit: F=f/cosh(x/2) gives
2logQ/Q^(m/2) * 2Q^(m/2)/(Q^m+1) f = 4logQ/(Q^m+1) f, our verified
unconditional weight; growth sum_p 2logp/sqrt(p) ~ 4 sqrt(B0)).
Ceiling (f=f_cos, support T, r1=1):

  ceil = log|D_K| - n(gamma+log 8pi) - pi/2
         + int_0^inf (1-f) H_GRH dx + pole/d,
  H_GRH = n/(2 sinh(x/2)) + 1/(2 cosh(x/2)),
  pole  = int_{-T}^T f(x) 2cosh(x/2) dx   [= Fhat(1)+Fhat(0)]

C0^GRH := log|D_K|-n(gamma+log8pi)-pi/2 reproduces external table
38.12/43.04/48.07 exactly.  Arch bound (Lean-consumable, zero
quadrature): 1-f_cos <= pi^2 x^2/(2T^2), int x^2/(2sinh(x/2)) =
14 zeta(3), int x^2/(2cosh(x/2)) = pi^3/2 (both recomputed
numerically in self-test), so
  arch <= pi^2/(2T^2) * (14 zeta(3) n + pi^3/2).
External pole/d values (1.75/5.48/0.44 at T=16/14/16) vs exact
quadrature pole/d here (1.349/5.475/0.337): t18 matches, t17/C19
external ~1.3x exact -- external is conservative there, not
load-bearing; this script scores BOTH exact ceiling and
bound ceiling (arch bound + exact pole).

ACTUAL SUMS: GP factormod(g_{2t},p) odd p<=B0 (default 2000),
all residue degrees, degree checksum sum f*e=n asserted; index
is a 2-power (65536/131072/262144) so Dedekind at odd p.
W_nonS = sum over non-S ideals Np<=B0 of w_GRH(Q) (deg>1, m>=2
included); W_S = all S_fin prime ideals (free, L=Cl_S quotient;
p=2 norm-2 by hand, odd S p<=2e6 idealprimedec, larger omitted =
labelled lower bound, f>=0 skip-safe).  W_all counts every non-S
ideal as certified split: certified=0, delta_paid=0.  This is a
CONDITIONAL gate: margin>0 pays delta only under GRH(zeta_L)
hypothesis + alpha witnesses + Poitou/GRH-explicit-formula Lean
package.  GRH label whole, never unconditional.

Friction: external W_GRH~77-80/margins were density estimates;
rule -- actual W at stated (T,B0) + exact-vs-bound ceiling +
witness count, never bare margin.  Pole convention stated whole:
Fhat(1)+Fhat(0) both terms, not one.
"""
import argparse, math, sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bddf_fcos_thresholds import (GAMMA, f_cos, gp_s_ideals, gp_sweep,
                                  load)

EXT = {17: dict(T=16.0, ceil=50.87, W=77.0, margin=26.0),
       18: dict(T=14.0, ceil=63.74, W=80.0, margin=16.0),
       19: dict(T=16.0, ceil=60.81, W=77.0, margin=16.0)}


def w_grh(Q, T):
    lQ = math.log(Q)
    tot, m = 0.0, 1
    while m * lQ < T:
        tot += 2.0 * lQ / Q ** (m / 2.0) * float(f_cos(m * lQ, T))
        m += 1
    return tot


def arch_exact(n, T):
    xs = np.concatenate([np.linspace(0, 1, 801), np.linspace(1, 8, 1401)[1:],
                         np.linspace(8, 40, 801)[1:]])
    with np.errstate(divide="ignore", invalid="ignore"):
        H = n / (2 * np.sinh(xs / 2)) + 1.0 / (2 * np.cosh(xs / 2))
    g = (1.0 - f_cos(xs, T)) * H
    g[0] = 0.0  # (1-f)~x^2, H~n/x
    return float(np.trapz(g, xs))


def arch_bound(n, T):
    zeta3 = 1.2020569031595942
    return math.pi ** 2 / (2 * T ** 2) * (14 * zeta3 * n + math.pi ** 3 / 2)


def pole(T):
    xs = np.linspace(-T, T, 20001)
    return float(np.trapz(f_cos(xs, T) * 2 * np.cosh(xs / 2), xs))


def ceiling(F, T, bound=True):
    c0 = F["logD"] - F["n"] * (GAMMA + math.log(8 * math.pi)) - math.pi / 2
    arch = arch_bound(F["n"], T) if bound else arch_exact(F["n"], T)
    return c0 + arch + pole(T) / F["d"], c0, arch, pole(T) / F["d"]


_S_IDEALS = {}


def s_weight_grh(F, T):
    key = (F["n"], tuple(F["s_fin"]))
    if key not in _S_IDEALS:
        odd = [p for p in F["s_fin"] if 2 < p <= 2_000_000]
        _S_IDEALS[key] = [(2, 1)] + gp_s_ideals(F["n"], odd)
    idls = _S_IDEALS[key]
    return sum(w_grh(p ** f, T) for p, f in idls), len(idls)


def run_t(t, B0):
    F = load(t)
    assert F["index"] & (F["index"] - 1) == 0, F["index"]
    idls = [(p, f) for p, f in gp_sweep(F["n"], B0)
            if p not in F["s_fin"]]
    deg1 = [(p, f) for p, f in idls if f == 1]
    best = None
    for T in np.arange(6.0, 40.25, 0.25):
        T = float(T)
        ceil_b, c0, arch_b, pole_d = ceiling(F, T, bound=True)
        ceil_e, _, arch_e, _ = ceiling(F, T, bound=False)
        assert ceil_b >= ceil_e - 1e-9
        wS, nS = s_weight_grh(F, T)
        w_nonS = sum(w_grh(p ** f, T) for p, f in idls if p ** f <= B0)
        w_deg1 = sum(w_grh(p, T) for p, f in deg1)
        margin_b = wS + w_nonS - ceil_b
        if best is None or margin_b > best["margin_b"]:
            best = dict(T=T, ceil_b=ceil_b, ceil_e=ceil_e, c0=c0,
                        arch_b=arch_b, arch_e=arch_e, pole_d=pole_d,
                        wS=wS, nS=nS, w_nonS=w_nonS, w_deg1=w_deg1,
                        margin_b=margin_b,
                        margin_e=wS + w_nonS - ceil_e)
    # external operating point, same actual sum
    Te = EXT[t]["T"]
    ceil_be, c0e, arch_be, pole_de = ceiling(F, Te, bound=True)
    wSe, _ = s_weight_grh(F, Te)
    w_nonSe = sum(w_grh(p ** f, Te) for p, f in idls if p ** f <= B0)
    chk = []
    for b in (100, 200, 500, 1000, 2000):
        if b <= B0:
            wb = sum(w_grh(p ** f, Te) for p, f in idls if p ** f <= b)
            chk.append(f"{b}:{wSe + wb - ceil_be:.2f}")
    print(f"CHECKPOINTS t={t} ext_T_margin_bound_by_B0=" + ",".join(chk))
    print(f"RESULT grh_gate_t17_19 t={t} n={F['n']} B={F['B']} d={F['d']} "
          f"rd={F['rd']:.2f} B0={B0} ideals={len(idls)} deg1={len(deg1)} "
          f"T_opt={best['T']:.2f} C0grh={best['c0']:.3f} "
          f"arch_bound={best['arch_b']:.3f} arch_exact={best['arch_e']:.3f} "
          f"pole_over_d={best['pole_d']:.4f} ceil_bound={best['ceil_b']:.3f} "
          f"ceil_exact={best['ceil_e']:.3f} W_S_lb={best['wS']:.4f} "
          f"W_nonS={best['w_nonS']:.4f} W_deg1={best['w_deg1']:.4f} "
          f"W_all_lb={best['wS'] + best['w_nonS']:.4f} "
          f"margin_bound={best['margin_b']:.4f} "
          f"margin_exact={best['margin_e']:.4f} "
          f"ext_T={Te:.0f} ext_ceil_bound={ceil_be:.3f} "
          f"ext_W_all_lb={wSe + w_nonSe:.4f} "
          f"ext_margin_bound={wSe + w_nonSe - ceil_be:.4f} "
          f"ext_claim_margin={EXT[t]['margin']:.0f} "
          f"closes_numeric_grh={1 if best['margin_b'] > 0 else 0} "
          f"certified=0 delta_paid=0 grh_zetaL=1")
    return best


def self_test():
    # weight coefficient: unconditional limit identity, numeric
    for Q, m, T in [(3, 1, 16.0), (101, 2, 14.0), (2000, 1, 20.0)]:
        x = m * math.log(Q)
        lhs = 2 * math.log(Q) / Q ** (m / 2) / math.cosh(x / 2)
        rhs = 4 * math.log(Q) / (Q ** m + 1)
        assert abs(lhs - rhs) < 1e-12, (Q, m, lhs, rhs)
    # arch integral constants
    xs = np.concatenate([np.linspace(0, 1, 2001), np.linspace(1, 60, 12001)[1:]])
    with np.errstate(divide="ignore", invalid="ignore"):
        i1 = xs ** 2 / (2 * np.sinh(xs / 2)); i1[0] = 0.0
        i2 = xs ** 2 / (2 * np.cosh(xs / 2))
    zeta3 = 1.2020569031595942
    assert abs(np.trapz(i1, xs) - 14 * zeta3) < 0.01, np.trapz(i1, xs)
    assert abs(np.trapz(i2, xs) - math.pi ** 3 / 2) < 0.01, np.trapz(i2, xs)
    for n, T in [(33, 16.0), (35, 14.0), (37, 16.0)]:
        assert arch_exact(n, T) <= arch_bound(n, T) + 1e-9, (n, T)
    # C0^GRH vs external table
    for t, c0ext in [(17, 38.12), (18, 43.04), (19, 48.07)]:
        F = load(t)
        _, c0, _, _ = ceiling(F, EXT[t]["T"])
        assert abs(c0 - c0ext) < 0.01, (t, c0, c0ext)
    # pole: Fhat(1)+Fhat(0) = 2 * int f e^{x/2} (f even), mutation:
    # one-term pole would halve it -- assert both-term value used
    T = 16.0
    xs = np.linspace(-T, T, 20001)
    one = float(np.trapz(f_cos(xs, T) * np.exp(xs / 2), xs))
    assert abs(pole(T) - 2 * one) < 1e-6 * pole(T)
    print("RESULT grh_gate_t17_19 self_test=1 weight_coeff=1 "
          "arch_consts=1 arch_bound_ge_exact=1 C0grh_matches_ext=1 "
          "pole_both_terms=1 delta_paid=0 grh_zetaL=1")
    return 0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--b0", type=int, default=2000)
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args()
    if a.self_test:
        return self_test()
    rows = [run_t(t, a.b0) for t in (17, 18, 19)]
    print(f"RESULT grh_gate_t17_19_summary B0={a.b0} "
          f"closes_numeric_grh={[t for t, r in zip((17, 18, 19), rows) if r['margin_b'] > 0]} "
          f"margins_bound={[round(r['margin_b'], 3) for r in rows]} "
          f"certified=0 delta_paid=0 grh_zetaL=1 conditional_only=1")
    return 0


if __name__ == "__main__":
    sys.exit(main())
