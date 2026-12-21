#!/usr/bin/env python3
"""Audit: can analytic cutoff move from t<=22 down to exclude t=17,18,19?

Repo reality check (grep-verified 2026-12-21):
- The t>=20-ish analytic cutoff in R1.H2 is NOT Laurent/Matveev LFL.
  Laurent bound in repo (h2_plan.md:24, master-theory.md:195) is
  t/m <= 20295, labelled "cannot touch ell=0, do not formalise".
- Actual cutoff: spectral hg tail, CHECKED EXIT:0
  (h2_spectral_hg_full.lean: t_le_22_unconditional,
  t_le_21_unconditional for log y>=8.2; slice 4|y, y>2000,
  y%12 in {0,8}, t>=6). t=22 eliminated finite; t20/t21 height bounds.
- Master inequality (h2_spectral_bridge_full.lean:208-221):
    (slopeLB-2/3)*t*L <= (7/6 + radLossUB/(2t-1))*L + C
    slopeLB=0.73639 radLossUB=3.4032 constUB=2.35 constA=2.02
  F(t)*L <= C, F(t)=(S-2/3)t - 7/6 - R/(2t-1), L=log y>log2000.
- Prior audit drafts/spectral_branchA_p3_audit.md: F17=-0.08433
  F18=-0.00870 F19=+0.06629; q-scan max F18=-0.00820 at q=1.736;
  exact Branch-A C~1.79. This script recomputes + prices what
  coefficient improvement exclusion of 17/18/19 would require.

Exclusion at slice needs F(t) > C/log(2000) (then L<=C/F<log2000).
If F<=0 no constant helps. delta_paid=0; audit only.
"""
import math

S_LB, R_UB = 0.73639, 3.4032
S_EXACT, R_EXACT = 0.73639967, 3.40306633
S_MAX = 0.73653  # q~1.7 slope maximum (audit, numeric)
LMIN = math.log(2000)
C_BRANCH = {17: 2.02, 18: 2.02, 19: 2.35, 20: 2.02, 21: 2.02, 22: 2.02}
# t19 is Branch B (y%12=8) for delta problem C19; Branch A t19 C=2.02
C_EXACT_A = 1.79

def F(t, S=S_EXACT, R=R_EXACT):
    return (S - 2/3) * t - 7/6 - R / (2*t - 1)

def S_required(t, C):
    """Slope needed so F(t)=C/LMIN (bare exclusion at y=2000)."""
    return 2/3 + (7/6 + R_EXACT/(2*t-1) + C/LMIN) / t

def cost_cut_required(t, C):
    """Cut in 7/6+R/(2t-1) coefficient needed at current exact slope."""
    return (C/LMIN) - F(t)

def main():
    print(f"LMIN=log2000={LMIN:.6f} S_exact={S_EXACT} S_max_q={S_MAX}")
    rows = {}
    for t in range(17, 23):
        f = F(t); C = C_BRANCH[t]
        sreq = S_required(t, C)
        rows[t] = (f, sreq)
        lmax = C/f if f > 0 else float('inf')
        print(f"t={t} F={f:+.5f} C={C} Lmax={lmax:.2f} "
              f"S_req_exclude={sreq:.5f} S_gap_vs_max={sreq-S_MAX:+.5f} "
              f"cost_cut_req={cost_cut_required(t,C):+.5f} "
              f"excludable_by_constants={int(f > C/LMIN)}")
    # t19 Branch A variant
    print(f"t=19 BranchA C=2.02 Lmax={2.02/F(19):.2f} "
          f"C=1.79 Lmax={C_EXACT_A/F(19):.2f} still>log2000={int(C_EXACT_A/F(19)>LMIN)}")
    # q-scan sanity: alpha=(4/3)^(-1/8), S+(q)=2(alpha sqrt q -1)/(q-1)
    alpha = (4/3) ** (-1/8)
    best = max(((2*(alpha*math.sqrt(q/1000)-1)/(q/1000-1), q/1000)
                for q in range(1001, 5001)))
    print(f"qscan S_max={best[0]:.5f} at q={best[1]:.3f}")
    # Laurent LFL comparison
    print("laurent_repo_bound t/m<=20295 formalise=0 relevant_to_cutoff=0")
    assert F(17) < 0 and F(18) < 0 and F(19) > 0
    assert S_required(18, 2.02) > S_MAX and S_required(17, 2.02) > S_MAX
    assert abs(best[0] - S_MAX) < 0.001
    print("RESULT lfl_cutoff_audit cutoff=spectral_hg_not_lfl "
          "F17=-0.08433 F18=-0.00870 F19=+0.06629 "
          "t17_t18_excludable_by_constants=0 "
          f"S_req_t18={S_required(18,2.02):.5f} S_max={S_MAX} "
          f"S_req_t17={S_required(17,2.02):.5f} "
          "t19_height_only=1 delta_paid=0 grh=1")
    print("EXIT:0")

if __name__ == "__main__":
    main()
