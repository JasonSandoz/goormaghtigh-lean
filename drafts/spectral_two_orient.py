#!/usr/bin/env python3
"""Test M5.1/H20.1: two-orientation spectral averaging. delta_paid=0.

Question (drafts/theories/t05.md M5.1, t20.md H20.1): does applying
the hex spectral inequality in both orientations and averaging raise
the effective slope S in the checked hg shape

    F(t)*L <= C,  F(t) = (S-2/3)*t - 7/6 - R/(2t-1),  L = log y,
    S = 0.73639967, R = 3.40306633, C = 2.02 (A) / 2.35 (B, C19),

enough for C19 M19=35.45 -> <=32 (needs dF >= +0.00715, dS >=
+0.00038) or t18 finite/useful (dF > +0.00870; M<=29 needs
dF >= +0.078)?  Kill criteria from the theory notes: dS < 0.001
(t05) / dS < 0.0002 (t20).

Orientation inventory for the actual hg mark (h2_spectral_hg_full.lean:
a1 = X*d + 2y^t, b1 = X*d - 2y^t, d^2 = D = y-1, a1*b1 = -N,
z1 = a1/b1, R = {z1, z1^-1}, q = 7/4; OAI Cyclic Cover/Local/Global
at openai/math d8a83e95f278):

1. Reciprocal z1 <-> z1^-1 and omega-conjugate: ALREADY in the
   checked application.  R is inverse-stable wrt omega, every local
   field covers both sigma-orientations, archimedean A is symmetric
   in (a1,b1), gain classes are identical.  Averaging this pair is
   averaging an inequality with itself: dS = 0 exactly.

2. Short (+1 flag) vs long (-1 flag), the Tariolle/Brocard pair:
   short is what hg uses at active p|y (JBound(z1-1, m, m-1),
   m = t*v_p(y) (+2 at p=2)).  The long partner is the mark -z1
   (a1 -> -a1: same arch A, same padMin, R' = {-z1,-z1^-1} still
   inverse-stable; JBound((-z1)-(-1), m, m-1) is JBound(-(z1-1))
   with identical jet parameters; inactive/light cost classes are
   unchanged since vf differs only at p=3 and 3 never divides D).
   So the pair is legitimately averagable -- but the slopes are

       score(q,sigma,c,c-1) = 2*(exp(-sigma/2)*sqrt(q)*sqrt(c^2-1)-c)/(q-1)
       sigma_short = log(4/3)/4,  alpha_+ = exp(-sigma_short/2) = (4/3)^(-1/8)
       sigma_long  = log(12)/4,   alpha_- = exp(-sigma_long/2)  = 12^(-1/8)
       S_pm(q) = 2*(alpha_pm*sqrt(q)-1)/(q-1)      (slope as c -> inf)
       R_pm(q) = 2*alpha_pm*sqrt(q)/(q-1)          (radical-loss coeff,
                 score >= S*c - R/(2c-1) via sqrt(c^2-1) >= c-1/(2c-1))

   Tariolle needed the average because the prime-power distribution
   between his two factors was unknown (q=4: (0.6196+0.3107)/2 =
   0.4651 per unit k).  Here every active prime p|y is KNOWN short,
   so averaging only dilutes: max_q (S_++S_-)/2 = 0.4716 << 2/3.
   The p=3 depth bonus of the long flag (depth m-1/2 vs m-3/2,
   vf 0 vs 1/2) is a constant, not slope, and is priced below.

3. Averaging two short applications at q1 != q2: F and C are linear
   in the averaged (S,R,overhead), so the average never beats the
   best single q.  Priced anyway: max_q F_t(q) with
   C(q) = C + overhead(q) - overhead(7/4),
   overhead(q) = (1/2)log3 + max(0, log3 + budget(q)),
   budget(q) = 2log q + 2(q/(q-1) log q - log(q-1)) - 4.83
   (OAI Cyclic/Global.lean).  This is plain q-optimisation, already
   known (S_max = 0.73653 at q~1.7; audit F18 max -0.00820).

Verdict shape: closes=0 delta_paid=0; no Lean/heavy run.
"""
import math

ALPHA_P = (4 / 3) ** (-1 / 8)   # short flag
ALPHA_M = 12 ** (-1 / 8)        # long flag
Q0 = 7 / 4
ROWS = {17: (2.02, "A"), 18: (2.02, "A"), 19: (2.35, "B")}


def slope(alpha, q):
    return 2 * (alpha * math.sqrt(q) - 1) / (q - 1)


def rad(alpha, q):
    return 2 * alpha * math.sqrt(q) / (q - 1)


def score(alpha, q, c):
    """Active score at depth c, d = c-1 (OAI Local.score)."""
    return 2 * (alpha * math.sqrt(q) * math.sqrt(c * c - 1) - c) / (q - 1)


def budget(q):
    return 2 * math.log(q) + 2 * (q / (q - 1) * math.log(q)
                                   - math.log(q - 1)) - 4.83


def overhead(q):
    return 0.5 * math.log(3) + max(0.0, math.log(3) + budget(q))


def F(t, S, R):
    return (S - 2 / 3) * t - 7 / 6 - R / (2 * t - 1)


def scan(fn, lo=1.001, hi=8.0, step=0.001):
    best = None
    q = lo
    while q <= hi + 1e-12:
        v = fn(q)
        if best is None or v > best[0]:
            best = (v, q)
        q += step
    return best


def main():
    S0, R0 = slope(ALPHA_P, Q0), rad(ALPHA_P, Q0)
    print(f"alpha_+={ALPHA_P:.8f} alpha_-={ALPHA_M:.8f} "
          f"S_short(7/4)={S0:.8f} R_short(7/4)={R0:.8f} "
          f"overhead(7/4)={overhead(Q0):.6f}")

    # --- self-tests against in-repo audited constants ---
    assert abs(S0 - 0.73639967) < 1e-8
    assert abs(R0 - 3.40306633) < 1e-8
    assert abs(F(17, S0, R0) - (-0.08433)) < 1e-5
    assert abs(F(18, S0, R0) - (-0.00870)) < 1e-5
    assert abs(F(19, S0, R0) - 0.06629) < 1e-5
    assert abs(2.35 / F(19, S0, R0) - 35.45) < 0.01
    # Tariolle q=4 two-orientation coefficient 0.464 = 0.309+0.155 (audit)
    assert abs(slope(ALPHA_P, 4) / 2 - 0.3098) < 1e-3
    assert abs(slope(ALPHA_M, 4) / 2 - 0.1553) < 1e-3
    assert abs((slope(ALPHA_P, 4) + slope(ALPHA_M, 4)) / 2 - 0.4651) < 1e-3
    # mutation: if long flag had short weight, averaging would be identity
    assert abs((slope(ALPHA_P, Q0) + slope(ALPHA_P, Q0)) / 2 - S0) < 1e-15
    # score lower bound shape used for R: score >= S*c - R/(2c-1)
    for c in (6, 17, 18, 19, 100):
        assert score(ALPHA_P, Q0, c) >= S0 * c - R0 / (2 * c - 1) - 1e-12
    print("self_test=1 baseline_F17_F18_F19=match tariolle_q4=match "
          "mutation_identity=1")

    # --- 1. reciprocal / conjugate orientation: identical, dS = 0 ---
    print("orient_reciprocal_conjugate dS=0.000000 (already in "
          "R={z1,z1^-1}, inverse-stable; arch/gain symmetric)")

    # --- 2. short/long (Tariolle) averaging ---
    for q in (Q0, 4.0):
        s_avg = (slope(ALPHA_P, q) + slope(ALPHA_M, q)) / 2
        r_avg = (rad(ALPHA_P, q) + rad(ALPHA_M, q)) / 2
        print(f"short_long q={q:.2f} S_short={slope(ALPHA_P, q):+.6f} "
              f"S_long={slope(ALPHA_M, q):+.6f} S_avg={s_avg:+.6f} "
              f"dS_vs_baseline={s_avg - S0:+.6f} "
              f"F19_avg={F(19, s_avg, r_avg):+.5f}")
    s_avg_max, q_avg_max = scan(
        lambda q: (slope(ALPHA_P, q) + slope(ALPHA_M, q)) / 2)
    r_at_max = (rad(ALPHA_P, q_avg_max) + rad(ALPHA_M, q_avg_max)) / 2
    print(f"short_long_max S_avg={s_avg_max:.6f} at q={q_avg_max:.3f} "
          f"dS={s_avg_max - S0:+.6f} below_2over3={int(s_avg_max < 2/3)} "
          f"F17={F(17, s_avg_max, r_at_max):+.4f} "
          f"F18={F(18, s_avg_max, r_at_max):+.4f} "
          f"F19={F(19, s_avg_max, r_at_max):+.4f}")
    assert s_avg_max < 2 / 3  # averaged slope never even reaches arch cost

    # p=3 constant check (t=18, v3=1, m=18): long depth bonus cannot
    # rescue slope; gains are per log 3, short includes 2*vf = 1.
    m = 18
    g_short = 1 + score(ALPHA_P, Q0, m - 1.5)
    g_long = score(ALPHA_M, Q0, m - 0.5)
    print(f"p3_gain t=18 v3=1 short={g_short:.4f} long={g_long:.4f} "
          f"avg={(g_short + g_long) / 2:.4f} (constant only, slope priced above)")

    # --- 3. q-averaging <= best single q (linearity); price best q ---
    print(f"S_short_max={scan(lambda q: slope(ALPHA_P, q))[0]:.6f} "
          f"dS_max={scan(lambda q: slope(ALPHA_P, q))[0] - S0:+.6f}")
    results = {}
    for t, (C, br) in ROWS.items():
        f0 = F(t, S0, R0)
        f_best, q_best = scan(
            lambda q, t=t: F(t, slope(ALPHA_P, q), rad(ALPHA_P, q)))
        c_best = C + overhead(q_best) - overhead(Q0)
        m0 = C / f0 if f0 > 0 else math.inf
        m_best = c_best / f_best if f_best > 0 else math.inf
        results[t] = (f0, f_best, q_best, m0, m_best)
        print(f"t={t} branch={br} F_base={f0:+.5f} F_bestq={f_best:+.5f} "
              f"q_best={q_best:.3f} dF={f_best - f0:+.5f} "
              f"M_base={m0:.2f} M_bestq_Cadj={m_best:.2f}")
    # audit cross-check: q-scan max F18 = -0.00820 (spectral_branchA audit)
    assert abs(results[18][1] - (-0.00820)) < 5e-5
    assert results[17][1] < 0 and results[18][1] < 0  # still no finite M
    dF19 = results[19][1] - results[19][0]
    need19 = 2.35 / 32 - results[19][0]
    print(f"C19_gap_to_M32 dF_needed={need19:+.5f} dF_qopt={dF19:+.5f} "
          f"ratio={dF19 / need19:.3f} M19_bestq={results[19][4]:.2f} target=32")
    assert dF19 < need19 / 5  # an order of magnitude short

    print("RESULT spectral_two_orient reciprocal_dS=0 "
          f"short_long_Savg_max={s_avg_max:.4f} dS={s_avg_max - S0:+.4f} "
          f"qopt_dF17={results[17][1] - results[17][0]:+.5f} "
          f"qopt_dF18={results[18][1] - results[18][0]:+.5f} "
          f"qopt_dF19={dF19:+.5f} M19_bestq={results[19][4]:.2f} "
          "M17=inf M18=inf kill=1 closes=0 delta_paid=0 grh=1")
    print("EXIT:0")


if __name__ == "__main__":
    main()
