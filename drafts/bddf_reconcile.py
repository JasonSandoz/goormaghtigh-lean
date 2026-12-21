#!/usr/bin/env python3
"""DELTA ONLY: reconcile bddf_exact.py vs bddf_t9_exact.py B0 for t9.

Both price the same Hughes/BDDF-sec5 ceiling for putative unramified
L/K, d=8, n=17, r1=1, rd=63.48, delta_paid=0.  They differ in FOUR
independent choices, and the B0 gap is fully accounted for by them:

1. SUPPORT vs CUTOFF (dominant).  bddf_t9_exact ties test-function
   support to prime cutoff: f supported on [-L,L], B0=e^L.
   bddf_exact's headline B0_opt decouples them: tent support
   S=sqrt(d)*L, certified primes only Q<=B0=e^L.  This is legitimate:
   Hughes' W bound holds for ANY autocorrelation f and ANY subset of
   split primes (dropped prime/zero terms are >=0); nothing requires
   supp f = log B0.  Larger S raises f on the certified range and
   shrinks int(1-f)H, at pole cost 2S/d; S=sqrt(d)L optimises the
   tent main-term slope 4(1-1/sqrt(d)).  Comparing B0_opt=2.7e3 with
   t9_exact's B0_star without this is apples-to-oranges; the like-for-
   like bddf_exact number is B0_tent (S=L).
2. SHAPE.  Within S=L, t9_exact optimises g exactly (largest
   eigenvalue of A-(2h/d)J); bddf_exact tent is the rectangle
   autocorrelation.  Optimised shape beats tent at fixed support.
3. CONSTANT -2 vs -r1=-1.  t9_exact used Hughes' -2 verbatim
   (Hughes r1=2); bddf_exact shows it is -r1, so t9 ceiling is 1
   too low, i.e. its margin is 1 too high / B0 slightly too small.
   Shift in L ~ 1/slope ~ 0.3-0.4.
4. PRIME SUM.  t9_exact sums actual a_p=#{roots g mod p} (deg-1
   ideals only, deg>1 bonus reported separately); bddf_exact uses
   density (a_p avg 1, Mertens correction, k>=2 tau_{<=n} terms
   including expected deg>1 ideals).  The deg>1 bonus alone is
   ~1.45 in W at L~12.3 (attr_deggt1_bonus_dL below); exact-a_p vs
   density at fixed deg-1 set is a further O(1) W shift.  Exact
   a_p is the one to trust at fixed (S,shape,constant).

This script recomputes all variants in ONE framework (density prime
sum, a_p=1, from bddf_exact's sieve/correction/H-integral) so each
effect is isolated: opt-support tent, S=L tent (-1 and -2), and
S=L eigenvalue-optimised g (-2 and -1, density w_k).  The last is
the density analogue of t9_exact's B0_star; residual vs its exact
a_p value is effect 4 only.

Verdict: no contradiction.  Headline for planning = support-optimised
pricing (B0~2.7e3 density; exact-a_p recompute owed at S=sqrt(d)L,
including truncating bx's k>=2 bonus to certified Q<=B0, which
bx's correction does not do -- B0_opt is thus somewhat optimistic);
t9_exact B0_star is the S=L-restricted price, useful as an upper
bound on needed cutoff if support decoupling were disallowed -- it
is not.  Neither certifies splitting; delta_paid=0.

No git/Lean/heavy CAS (no GP factormod rerun).
Friction: two scripts priced different (support,shape,constant,
prime-sum) tuples under the same name B0.  Rule: every BDDF B0
quote carries (S/L ratio, shape, -r1 constant, exact-vs-density).
"""
import importlib.util, math, sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
spec = importlib.util.spec_from_file_location(
    "bddf_exact", ROOT / "drafts/bddf_exact.py")
bx = importlib.util.module_from_spec(spec); spec.loader.exec_module(bx)

N, D, R1 = 17, 8, 1
H_BIN = 0.25

def density_w(Lmax):
    """w_k with a_p=1 for all p: W=sum w_k f_k, f piecewise linear."""
    K = int(round(Lmax / H_BIN)); w = np.zeros(K + 1)
    for p, lp in zip(bx.PRIMES, bx.LOGP):
        if lp > Lmax: break
        m = 1
        while m * lp <= Lmax:
            x = m * lp; coef = 4 * lp / (p ** m + 1)
            k = int(math.floor(x / H_BIN)); frac = x / H_BIN - k
            w[k] += coef * (1 - frac)
            if k + 1 <= K: w[k + 1] += coef * frac
            m += 1
    return w

def opt_g_margin(L, D0, w, u_cache):
    """Eigenvalue-optimised g, support S=L, density w (t9_exact form)."""
    Nn = int(round(L / H_BIN))
    if Nn not in u_cache:
        # u_k = int hat_k H dx via Simpson on each hat support
        u = np.zeros(Nn + 1)
        for k in range(1, Nn + 1):
            a, b = (k - 1) * H_BIN, (k + 1) * H_BIN
            xs = np.linspace(a, b, 41)
            hat = 1 - np.abs(xs - k * H_BIN) / H_BIN
            Hv = np.array([N / math.sinh(x) + R1 / (1 + math.cosh(x))
                           if x > 0 else 0.0 for x in xs])
            prod = hat * Hv
            if a == 0.0:
                prod[0] = N / H_BIN  # lim hat_1(x) H(x) = (x/h)(n/x)
            u[k] = np.trapz(prod, xs)
        # tail int_L^inf H dx, numeric
        xs = np.linspace(L, L + 60, 2001)
        Hv = N / np.sinh(xs) + R1 / (1 + np.cosh(xs))
        u_cache[Nn] = (u, float(np.trapz(Hv, xs)))
    u, tail = u_cache[Nn]
    c = w[:Nn] + u[:Nn]; c[0] = w[0]
    const = -D0 - tail - u[1:Nn].sum()
    M = np.full((Nn, Nn), -2 * H_BIN / D)
    for i in range(Nn):
        M[i, i] += c[0]
        for k in range(1, Nn - i):
            M[i, i + k] += c[k] / 2; M[i + k, i] += c[k] / 2
    return const + float(np.linalg.eigvalsh(M)[-1])

def tent_density_margin(L, D0, w):
    """Tent f, S=L, same density w as opt-g (no deg>1 bonus)."""
    Nn = int(round(L / H_BIN))
    f = np.array([max(0.0, 1 - k * H_BIN / L) for k in range(Nn + 1)])
    W = float(w[:Nn + 1] @ f)
    return W - (D0 + bx.h_integral(N, L) + 2 * L / D)

def solve_bisect(fn, lo=6.0, hi=16.0):
    assert fn(lo) < 0 < fn(hi)
    for _ in range(32):
        mid = (lo + hi) / 2
        if fn(mid) < 0: lo = mid
        else: hi = mid
    return (lo + hi) / 2

def solve_opt_g(D0, w):
    cache = {}
    lo, hi = 6.0, 14.0
    assert opt_g_margin(lo, D0, w, cache) < 0 < opt_g_margin(hi, D0, w, cache)
    for _ in range(28):
        mid = (lo + hi) / 2
        if opt_g_margin(mid, D0, w, cache) < 0: lo = mid
        else: hi = mid
    return (lo + hi) / 2

def main():
    import json
    exp = json.loads((ROOT / "drafts/t9_selmer_fast_v3.json").read_text())
    assert (exp["degree"], exp["threshold"] - exp["kerDimUpper"]) == (17, 2)
    logD = math.log(abs(int(exp["fieldDisc"])))
    D0_m1 = logD - N * (bx.GAMMA + math.log(4 * math.pi)) - 1  # -r1
    D0_m2 = D0_m1 - 1                                          # Hughes -2
    rd = math.exp(logD / N)

    L_opt, S_opt, *_ = bx.solve_L(N, D, D0_m1, "opt")
    L_tent, *_ = bx.solve_L(N, D, D0_m1, "tent")
    L_tent_m2, *_ = bx.solve_L(N, D, D0_m2, "tent")
    w = density_w(16.0)
    L_g_m2 = solve_opt_g(D0_m2, w)
    L_g_m1 = solve_opt_g(D0_m1, w)
    L_tentdens_m2 = solve_bisect(lambda L: tent_density_margin(L, D0_m2, w))

    rows = [
        ("exact_opt_support_tent_m1", L_opt),
        ("exact_tent_SL_m1", L_tent),
        ("exact_tent_SL_m2_with_deggt1_bonus", L_tent_m2),
        ("tent_SL_m2_density_no_bonus", L_tentdens_m2),
        ("t9form_optg_SL_m2_density", L_g_m2),
        ("t9form_optg_SL_m1_density", L_g_m1),
    ]
    for name, L in rows:
        print(f"variant {name} L={L:.3f} B0={math.exp(L):.4g}")
    # attribution in log-B0 (i.e. L) units
    support = L_tent - L_opt          # S=L restriction, tent, -1
    shape = L_tentdens_m2 - L_g_m2    # tent -> optimised g, same w, S=L, -2
    bonus = L_tentdens_m2 - L_tent_m2  # deg>1 tau bonus in bx correction
    const = L_g_m1 - L_g_m2           # -2 -> -r1=-1 correction
    total = L_g_m1 - L_opt            # t9-form (corrected) vs headline
    assert support > 3, support       # dominant effect
    assert 0 < shape < support, shape
    assert 0 < bonus < 1, bonus
    assert 0.1 < const < 0.8, const
    print(f"RESULT bddf_reconcile t=9 n=17 d=8 rd={rd:.2f} "
          f"B0_opt={math.exp(L_opt):.4g} L_opt={L_opt:.3f} S_opt={S_opt:.1f} "
          f"B0_tent_SL={math.exp(L_tent):.4g} "
          f"B0_optg_SL_m2_density={math.exp(L_g_m2):.4g} "
          f"B0_optg_SL_m1_density={math.exp(L_g_m1):.4g} "
          f"attr_support_dL={support:.3f} attr_shape_dL={shape:.3f} "
          f"attr_deggt1_bonus_dL={bonus:.3f} "
          f"attr_minus2_dL={const:.3f} total_dL={total:.3f} "
          f"support_decoupling_legit=1 headline=opt_support "
          f"exact_ap_recompute_at_Sopt_owed=1 bonus_truncation_at_B0_owed=1 delta_paid=0")
    return 0

if __name__ == "__main__":
    sys.exit(main())
