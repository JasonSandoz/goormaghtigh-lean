#!/usr/bin/env python3
"""Moonshot236: quadratic Chabauty / Coleman-Gross p-adic height gate.

Question (pre-registered): does rank-vs-genus arithmetic at any H2 slice
put us in the regime where quadratic Chabauty (QC) buys anything over
classical Chabauty-Coleman / Stoll?  QC (Balakrishnan-Dogra) dimension
condition:  r < g + rho - 1,  rho = rank NS(J/Q) >= 1 (theta divisor).
Classical:   r < g.   Gain of QC over classical = rho - 1 headroom.
So QC is only *needed* if r >= g, and only *helps absorb* an unproved
rank excess of at most rho-1.

Curve C_t: x^2+x = y+...+y^(2t-1), genus g = t-1.
Inputs (repo, quoted with labels; this script does arithmetic only):
  s      = kerDim = dim 2-Selmer (computed; GRH-conditional except
           certify-unconditional t4,t5,C7,t6,t8,t9)
  s_up   = kerDimUpper (honest upper where iso debt inflates it:
           t16 5, C19 7; t17 discharged to 5 on 2026-12-22)
  r_lb   = known orbit-span dimension where documented, else 1 (D0,
           delta(D0) = -z non-square); span classes are explicit
           divisor classes, so r >= span.  Full spans: C13 2/2,
           t15 5/5, t17 5/5, t18 11/11; gaps: t12 5/7, C19 5/6.
  B      = honest delta_class budget (STATUS design fold):
           t9/t12=2, t11/t18=4, t10/t14=5, t15/t17=7, t16/C13=8, C19=9.
Rank bounds: r_lb <= r <= s_up (upper conditional as labelled).
"""
# t, s, s_up, r_lb, B (None = not in delta-open list)
ROWS = [
    (3, 1, 1, 1, None), (4, 1, 1, 1, None), (5, 2, 2, 1, None),
    (6, 3, 3, 1, None), (7, 1, 1, 1, None), (8, 3, 3, 1, None),
    (9, 4, 4, 1, 2), (10, 2, 2, 1, 5), (11, 4, 4, 1, 4),
    (12, 7, 7, 5, 2), (13, 2, 2, 2, 8), (14, 6, 6, 1, 5),
    (15, 5, 5, 5, 7), (16, 3, 5, 1, 8), (17, 5, 5, 5, 7),
    (18, 11, 11, 11, 4), (19, 6, 7, 5, 9),
]

def main():
    print(f"{'t':>3} {'g':>3} {'r_lb':>4} {'r_ub':>4} {'g-r_ub':>6} "
          f"{'ann>=':>5} {'rho_need':>8} {'r_ub+B':>6} {'g-(r_ub+B)':>10}")
    classical_all = True
    qc_needed_any = False
    worst_slack = 99
    for t, s, s_up, r_lb, B in ROWS:
        g = t - 1
        assert r_lb <= s <= s_up, (t, r_lb, s, s_up)
        slack = g - s_up                # classical headroom at r_ub
        ann = g - s_up                  # annihilator dim >= this
        # rho needed for QC condition r_ub < g+rho-1  <=>  rho > r_ub-g+1
        rho_need = max(1, s_up - g + 2)
        classical = s_up < g
        classical_all &= classical
        qc_needed_any |= not classical
        worst_slack = min(worst_slack, slack)
        b_str = str(s_up + B) if B is not None else "-"
        gb_str = str(g - (s_up + B)) if B is not None else "-"
        print(f"{t:>3} {g:>3} {r_lb:>4} {s_up:>4} {slack:>6} "
              f"{ann:>5} {rho_need:>8} {b_str:>6} {gb_str:>10}")
        # even if delta_class consumed its whole budget B on top of s_up,
        # classical r<g survives at every delta-open slice
        if B is not None:
            assert s_up + B < g, (t, s_up, B, g)
    # tightest classical slack is t3 (g=2,r=1) and t4 (g=3,r=1): slack>=1
    assert worst_slack >= 1
    # rho_need = 1 everywhere: theta divisor alone; QC gain rho-1 = 0 needed
    assert all(max(1, s_up - (t - 1) + 2) == 1 for t, _, s_up, _, _ in ROWS)
    # rank lower bounds never reach genus either (no r_lb >= g slice)
    assert all(r_lb < t - 1 for t, _, _, r_lb, _ in ROWS)
    print("classical_r_lt_g_all_slices=1 (at r_ub, labels as in docstring)")
    print("qc_needed_any_slice=0 rho_needed_max=1 qc_gain_needed=0")
    print("delta_budget_worst_case_still_classical=1")
    print("RESULT moonshot236 mechanism=quadratic_chabauty_coleman_gross "
          "duplicate=theories_t08+mw_generators_s2+swarm96_rank_a "
          "classical_slack_min=1 qc_gain_needed=0 verdict=KILLED "
          "delta_paid=0 closes=0 promotions=0 EXIT:0")

if __name__ == "__main__":
    main()
