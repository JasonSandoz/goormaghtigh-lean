#!/usr/bin/env python3
"""Test Breakthrough 3 claim: asymmetric variational spectral functional.

Claim (external paste 2026-12-21, formulas stripped): weights
(alpha,beta,gamma) matched to height profile (1, eps_t, 1),
eps_t ~ 1/(2t), exponent profile (2,1,2t) for
4y^{2t} - (y-1)(2x+1)^2 = 3y+1, drops q_eff 1.750 -> 1.740
(0.6%) flipping M18 finite, -> 1.70 giving M18 <= 25,
-> 1.725 (1.5%) flipping both M17 and M18 finite.  Plus local
lift Delta_loc >= 2ln2+ln3+ln5 = 4.094 shrinking numerator.

Test against the actual checked hg shape (spectral_two_orient.py,
spectral_m_audit.py; OAI Cyclic score/weightLog/budget verbatim):

    F(t)*L <= C,  F(t) = (S-2/3)*t - 7/6 - R/(2t-1),  L = log y
    S(q) = 2*(alpha*sqrt(q)-1)/(q-1),  R(q) = 2*alpha*sqrt(q)/(q-1)
    alpha = (4/3)^(-1/8)  (short flag, active p|y known short)
    q0 = 7/4, S0 = 0.73639967, R0 = 3.40306633
    C = 2.02 Branch A (t17,t18), 2.35 Branch B (C19)
    overhead(q) charged to C when q moves off 7/4.

Three readings priced:
1. Literal: q_eff values ARE q in S(q),R(q).  q is already
   near-optimal (S max ~0.73653 at q~1.7), so a 0.6-1.5% q drop
   moves F by ~1e-4, not across zero.  This is plain
   q-optimisation, already audited (max F18 = -0.00820).
2. What WOULD be needed: dS for F>0 / M<=29 / M<=25 at t17,t18,
   and the equivalent alpha increase or arch-cost (2/3) decrease.
   The paste gives no map eps_t -> (alpha, S, C): the skew is
   already encoded in the mark (a1 = X*sqrt(D)+2y^t, arch 2/3,
   active primes known-short); a new functional must exhibit
   that map with constants, not a q percentage.
3. Local lift: C already assembled (2.02/2.35); subtracting
   Delta_loc double-counts, and no C subtraction bounds L
   when F <= 0 anyway (spectral_m_audit).

Verdict shape: closes=0 delta_paid=0; no Lean/heavy run.
"""
import math

ALPHA = (4 / 3) ** (-1 / 8)
Q0 = 7 / 4
ROWS = {17: (2.02, "A"), 18: (2.02, "A"), 19: (2.35, "B")}


def slope(alpha, q):
    return 2 * (alpha * math.sqrt(q) - 1) / (q - 1)


def rad(alpha, q):
    return 2 * alpha * math.sqrt(q) / (q - 1)


def budget(q):
    return 2 * math.log(q) + 2 * (q / (q - 1) * math.log(q)
                                   - math.log(q - 1)) - 4.83


def overhead(q):
    return 0.5 * math.log(3) + max(0.0, math.log(3) + budget(q))


def F(t, S, R):
    return (S - 2 / 3) * t - 7 / 6 - R / (2 * t - 1)


def main():
    S0, R0 = slope(ALPHA, Q0), rad(ALPHA, Q0)
    # self-tests vs audited baseline
    assert abs(S0 - 0.73639967) < 1e-8
    assert abs(R0 - 3.40306633) < 1e-8
    assert abs(F(17, S0, R0) - (-0.08433)) < 1e-5
    assert abs(F(18, S0, R0) - (-0.00870)) < 1e-5
    assert abs(F(19, S0, R0) - 0.06629) < 1e-5
    # height skew sanity: log(3y+1)/(2t log y) -> 1/(2t)
    for t in (17, 18):
        y = math.exp(30)
        eps = math.log(3 * y + 1) / (2 * t * math.log(y))
        assert abs(eps - 1 / (2 * t)) < 0.002
    print(f"self_test=1 S0={S0:.8f} R0={R0:.8f} "
          f"F17={F(17, S0, R0):+.5f} F18={F(18, S0, R0):+.5f} "
          f"F19={F(19, S0, R0):+.5f} eps17={1/34:.4f} eps18={1/36:.4f}")

    # --- 1. literal q_eff reading ---
    print("literal_q_reading (C overhead-adjusted):")
    lit = {}
    for q in (1.75, 1.74, 1.725, 1.70):
        S, R = slope(ALPHA, q), rad(ALPHA, q)
        row = {}
        for t, (C, br) in ROWS.items():
            c = C + overhead(q) - overhead(Q0)
            f = F(t, S, R)
            row[t] = (f, c / f if f > 0 else math.inf)
        lit[q] = row
        print(f"  q={q:.3f} S={S:.6f} dS={S - S0:+.6f} "
              f"F17={row[17][0]:+.5f} F18={row[18][0]:+.5f} "
              f"M17={row[17][1]:.2f} M18={row[18][1]:.2f} "
              f"M19={row[19][1]:.2f}")
    # claims: q=1.74 -> M18 finite; q=1.70 -> M18<=25; q=1.725 -> both finite
    assert lit[1.74][18][0] < 0, "claim q1.74 flips M18"
    assert lit[1.725][17][0] < 0 and lit[1.725][18][0] < 0
    assert lit[1.70][18][1] > 25
    print("  claim_q174_M18_finite=0 claim_q1725_both_finite=0 "
          "claim_q170_M18_le25=0")

    # q already optimal: scan max F18 (audit cross-check -0.00820)
    best = max((F(18, slope(ALPHA, q / 1000), rad(ALPHA, q / 1000)),
                q / 1000) for q in range(1001, 8001))
    print(f"  q_scan_max_F18={best[0]:+.5f} at q={best[1]:.3f} "
          f"(still negative: no q in (1,8] flips t18)")
    assert best[0] < 0 and abs(best[0] - (-0.00820)) < 5e-5

    # --- 2. what a genuine asymmetric functional must deliver ---
    print("required_gains (dS at fixed R,C; alpha equiv at q=7/4):")
    need = {}
    for t in (17, 18):
        C, br = ROWS[t]
        f0 = F(t, S0, R0)
        for target in (None, 29.0, 25.0):
            f_need = 0.0 if target is None else C / target
            dS = (f_need - f0) / t
            # alpha solving slope(alpha,Q0) = S0+dS
            a_need = ((S0 + dS) * (Q0 - 1) / 2 + 1) / math.sqrt(Q0)
            label = "finite" if target is None else f"M<={target:.0f}"
            need[(t, label)] = dS
            print(f"  t={t} {label}: dF={f_need - f0:+.5f} dS={dS:+.6f} "
                  f"alpha {ALPHA:.6f}->{a_need:.6f} "
                  f"(+{100 * (a_need / ALPHA - 1):.3f}%) "
                  f"or arch 2/3->{2/3 - dS:.6f}")
    dS_lit_max = max(slope(ALPHA, q) - S0 for q in (1.74, 1.725, 1.70))
    print(f"  literal_q_dS_max={dS_lit_max:+.6f} vs needed "
          f"t18_finite={need[(18, 'finite')]:+.6f} "
          f"t17_finite={need[(17, 'finite')]:+.6f} "
          f"ratio_t18={dS_lit_max / need[(18, 'finite')]:.3f} "
          f"ratio_t17={dS_lit_max / need[(17, 'finite')]:.3f}")
    assert dS_lit_max < need[(18, "finite")] / 3

    # --- 3. local lift double-count ---
    dl = 2 * math.log(2) + math.log(3) + math.log(5)
    print(f"local_lift Delta_loc={dl:.4f} C18-dl={2.02 - dl:+.4f} "
          f"F18={F(18, S0, R0):+.5f}<0 so M18=inf for any C "
          f"(C already assembled; subtraction double-counts)")

    print(f"RESULT asym_spectral literal_q_dS_max={dS_lit_max:+.6f} "
          f"F18_q174={lit[1.74][18][0]:+.5f} F17_q1725={lit[1.725][17][0]:+.5f} "
          f"M18_q170={lit[1.70][18][1]:.2f} "
          f"dS_need_t18_finite={need[(18, 'finite')]:+.6f} "
          f"dS_need_t17_finite={need[(17, 'finite')]:+.6f} "
          f"dS_need_t18_M25={need[(18, 'M<=25')]:+.6f} "
          "eps_to_alpha_map_given=0 local_lift_double_count=1 "
          "M17=inf M18=inf kill_as_stated=1 closes=0 delta_paid=0 grh=1")
    print("EXIT:0")


if __name__ == "__main__":
    main()
