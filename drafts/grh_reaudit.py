#!/usr/bin/env python3
"""Re-audit GRH(zeta_L) margins B0=2000 vs 99k, t17/t18/C19. DELTA ONLY.

External audit claim (2026-12-21): at B0=2000 (T~7.6) margins
-42.1/-48.9/-54.4, crossing positive only near B0~99k (T~11.5,
+17.7/+9.9/+6.5); suspected missing I_arch or factor-of-d error
creating +80..100 shift vs our +63/+26/+81 at B0=2000.

This script recomputes ACTUAL prime-ideal sums (GP factormod,
degree checksum) at B0=2000 and B0=99000 and scores, per field:
  (a) our formula, T optimised on grid (bound arch, exact arch);
  (b) T = log(B0) imposed (external operating point);
  (c) variants: prime coeff 1 vs 2, S excluded, deg1-only,
      pole omitted/one-term, arch omitted, d=1 pole;
  (d) B0 crossing scan with T optimised vs T=log(B0).
Formula pins (self-test):
  * Master Weil formula (BDDF eq.(3), see bddf_hughes_constants.py):
      sum_rho Phi(rho) = 4 int_0^inf F cosh(x/2) + log|D|
        - n(gamma+log8pi) - r1 pi/2
        - 2 sum_{p,m} log(Np)/Np^(m/2) F(m log Np)
        + int_0^inf (1-F) H_GRH,  H_GRH=n/(2sinh(x/2))+r1/(2cosh(x/2)).
    Prime coeff 2 is forced: F=f/cosh(x/2) must reproduce the
    verified unconditional weight 4logQ/(Q^m+1) f(m logQ)
    (BDDF eq.(20)/Hughes); coeff 1 would give half that.
  * Substituting F=f/cosh(x/2) into the GRH ceiling must reproduce
    the unconditional ceiling log|D|-n(gamma+log4pi)-1
    +int(1-f)H+4int f/d exactly (numeric identity asserted):
    pins C0, I_arch kernel, pole jointly -- no missing I_arch.
  * f_cos >= 0 on [0,T], f_cos(0)=1, autocorrelation of cos:
    prime terms >=0, so dropping Np>B0 is valid for ANY T;
    no condition T=log(B0) exists in the explicit formula.
    Support T and prime cutoff B0 are independent parameters;
    pole/d is the only cost of large T (d=256/32/1024).
W_all counts every non-S ideal <=B0 as split (certified=0);
deg1+S margin also scored (witness-realistic).  delta_paid=0,
GRH(zeta_L) conditional only, never unconditional.
Friction: external T~log(B0) values quoted as if forced;
rule -- state (T,B0) pair and whether T was optimised or tied
to B0 in every margin quote.
"""
import functools, math, sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bddf_fcos_thresholds import GAMMA, f_cos, gp_s_ideals, gp_sweep, load
from grh_gate_t17_19 import arch_bound, arch_exact, ceiling, pole, w_grh

EXT_NEG = {17: -42.1, 18: -48.9, 19: -54.4}
EXT_99K = {17: 17.7, 18: 9.9, 19: 6.5}
_S = {}


def s_ideals(F):
    key = (F["n"], tuple(F["s_fin"]))
    if key not in _S:
        odd = [p for p in F["s_fin"] if 2 < p <= 2_000_000]
        _S[key] = [(2, 1)] + gp_s_ideals(F["n"], odd)
    return _S[key]


def W(idls, T, B0, coeff=2.0, deg1_only=False):
    Qs = np.array([p ** f for p, f in idls
                   if p ** f <= B0 and not (deg1_only and f != 1)],
                  dtype=float)
    if Qs.size == 0:
        return 0.0
    lQ = np.log(Qs)
    tot, m = 0.0, 1
    while m * lQ.min() < T:
        x = m * lQ
        mask = x < T
        if mask.any():
            tot += float(np.sum(2.0 * lQ[mask] / Qs[mask] ** (m / 2.0)
                                * f_cos(x[mask], T)))
        m += 1
    return (coeff / 2.0) * tot


@functools.lru_cache(maxsize=None)
def _ceiling_cached(n, d, logD, T, bound):
    return ceiling(dict(n=n, d=d, logD=logD), T, bound=bound)


def score(F, idls, s_idls, T, B0, **kw):
    ceil_b, c0, arch_b, pole_d = _ceiling_cached(F["n"], F["d"], F["logD"], T, True)
    ceil_e, _, arch_e, _ = _ceiling_cached(F["n"], F["d"], F["logD"], T, False)
    wS = W(s_idls, T, 10 ** 18)  # S free, all norms (f>=0 skip-safe lb)
    w = W(idls, T, B0, **kw)
    return dict(T=T, ceil_b=ceil_b, ceil_e=ceil_e, c0=c0, arch_b=arch_b,
                arch_e=arch_e, pole_d=pole_d, wS=wS, w=w,
                margin_b=wS + w - ceil_b, margin_e=wS + w - ceil_e)


def opt_T(F, idls, s_idls, B0, **kw):
    return max((score(F, idls, s_idls, float(T), B0, **kw)
                for T in np.arange(4.0, 40.25, 0.25)),
               key=lambda r: r["margin_b"])


def self_test():
    # f_cos: f(0)=1, >=0, autocorrelation of cos(pi t/T) on [-T/2,T/2]
    for T in (7.6, 16.0, 22.0):
        xs = np.linspace(0, T, 4001)
        assert abs(float(f_cos(0.0, T)) - 1.0) < 1e-12
        assert float(np.min(f_cos(xs, T))) >= -1e-12
        ts = np.linspace(-T / 2, T / 2, 20001)
        g = np.cos(np.pi * ts / T)
        norm = np.trapz(g * g, ts)
        for x in (0.3 * T, 0.7 * T):
            gg = np.where(np.abs(ts + x) <= T / 2,
                          np.cos(np.pi * (ts + x) / T), 0.0)
            assert abs(np.trapz(g * gg, ts) / norm
                       - float(f_cos(x, T))) < 2e-3, (T, x)
    # coeff pin: 2logQ/Q^(m/2) * 1/cosh(m logQ/2) = 4logQ/(Q^m+1)
    for Q, m in [(3, 1), (101, 2), (2000, 1)]:
        lhs = 2 * math.log(Q) / Q ** (m / 2) / math.cosh(m * math.log(Q) / 2)
        assert abs(lhs - 4 * math.log(Q) / (Q ** m + 1)) < 1e-12
    # ceiling identity: master(F=f/cosh) == unconditional ceiling
    for t in (17, 18, 19):
        F, n, d, T = load(t), load(t)["n"], load(t)["d"], 16.0
        xs = np.concatenate([np.linspace(0, 1, 801),
                             np.linspace(1, 40, 4001)[1:]])
        f = f_cos(xs, T)
        Fc = f / np.cosh(xs / 2)
        with np.errstate(divide="ignore", invalid="ignore"):
            Hg = n / (2 * np.sinh(xs / 2)) + 1 / (2 * np.cosh(xs / 2))
            Hu = n / np.sinh(xs) + 1 / (1 + np.cosh(xs))
        # integrand finite at 0: (1-F)~x^2/8+.., Hg~n/x
        with np.errstate(invalid="ignore"):
            gm = (1 - Fc) * Hg; gm[0] = 0.0
            gu = (1 - f) * Hu; gu[0] = 0.0
        master = (F["logD"] - n * (GAMMA + math.log(8 * math.pi))
                  - math.pi / 2 + np.trapz(gm, xs)
                  + 4 * np.trapz(Fc * np.cosh(xs / 2), xs) / d)
        uncond = (F["logD"] - n * (GAMMA + math.log(4 * math.pi)) - 1
                  + np.trapz(gu, xs) + 4 * np.trapz(f, xs) / d)
        assert abs(master - uncond) < 1e-3, (t, master, uncond)
    print("RESULT grh_reaudit self_test=1 f_cos_autocorr_nonneg=1 "
          "coeff2_pinned_by_uncond_limit=1 "
          "master_ceiling_eq_uncond_ceiling=1 delta_paid=0 grh_zetaL=1")


def main():
    self_test()
    for t in (17, 18, 19):
        F = load(t)
        assert F["index"] & (F["index"] - 1) == 0
        idls_all = [(p, f) for p, f in gp_sweep(F["n"], 99000)
                    if p not in F["s_fin"]]
        s_idls = s_ideals(F)
        for B0 in (2000, 99000):
            best = opt_T(F, idls_all, s_idls, B0)
            tlog = score(F, idls_all, s_idls, math.log(B0), B0)
            deg1 = opt_T(F, idls_all, s_idls, B0, deg1_only=True)
            ndeg1 = sum(1 for p, f in idls_all if f == 1 and p <= B0)
            print(f"RESULT grh_reaudit t={t} n={F['n']} d={F['d']} B0={B0} "
                  f"deg1={ndeg1} T_opt={best['T']:.2f} "
                  f"ceil_bound={best['ceil_b']:.3f} "
                  f"arch_bound={best['arch_b']:.3f} "
                  f"arch_exact={best['arch_e']:.3f} "
                  f"pole_over_d={best['pole_d']:.4f} "
                  f"W_S={best['wS']:.3f} W_nonS={best['w']:.3f} "
                  f"margin_bound={best['margin_b']:.3f} "
                  f"margin_exact={best['margin_e']:.3f} "
                  f"margin_deg1S_optT={deg1['margin_b']:.3f} "
                  f"T_logB0={math.log(B0):.3f} "
                  f"margin_TlogB0_bound={tlog['margin_b']:.3f} "
                  f"margin_TlogB0_exact={tlog['margin_e']:.3f} "
                  f"ext_claim={EXT_NEG[t] if B0 == 2000 else EXT_99K[t]} "
                  f"certified=0 delta_paid=0 grh_zetaL=1")
        # variants at B0=2000, T optimised unless stated
        B0 = 2000
        base = opt_T(F, idls_all, s_idls, B0)
        c1 = opt_T(F, idls_all, s_idls, B0, coeff=1.0)
        nos = base["margin_b"] - base["wS"]
        print(f"VARIANTS t={t} B0=2000 margin_optT={base['margin_b']:.2f} "
              f"coeff1_optT={c1['margin_b']:.2f} noS={nos:.2f} "
              f"pole_omitted={base['margin_b'] + base['pole_d']:.2f} "
              f"pole_d1={base['margin_b'] - pole(base['T']) + base['pole_d']:.2f} "
              f"arch_omitted={base['margin_b'] + base['arch_b']:.2f} "
              f"TlogB0_bound={score(F, idls_all, s_idls, math.log(B0), B0)['margin_b']:.2f} "
              f"ext_claim={EXT_NEG[t]}")
        # crossing scan
        for mode in ("optT", "TlogB0"):
            cross = None
            for B0 in (100, 200, 500, 1000, 1500, 2000, 3000, 5000,
                       10000, 20000, 50000, 99000):
                sub = [(p, f) for p, f in idls_all if p ** f <= B0]
                r = (opt_T(F, sub, s_idls, B0) if mode == "optT"
                     else score(F, sub, s_idls, math.log(B0), B0))
                if r["margin_b"] > 0:
                    cross = (B0, round(r["margin_b"], 2))
                    break
            print(f"CROSSING t={t} mode={mode} first_positive={cross}")
    print("RESULT grh_reaudit_summary certified=0 delta_paid=0 "
          "grh_zetaL=1 conditional_only=1")


if __name__ == "__main__":
    main()
