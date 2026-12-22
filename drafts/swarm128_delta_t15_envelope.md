# swarm128 delta-t15-envelope — measured envelope at frozen B0=3e6, incl-S folded

Date: 2026-12-22. Read `drafts/swarm127_delta_ws_t15.md` +
`drafts/swarm122_delta_t15_harden.md`. Ran locally exactly
`timeout 900 python3 -u drafts/bddf_plateau_actual_t15_t16.py
--t 15 --b0-15 3000000`, log `drafts/delta_t15_envelope.log`
(27 RESULT lines, gp_elapsed_s=46.0, total 62.4 s, EXIT:0).
Caps frozen B0=3e6/cap900, no raise/rerun. No Lean/GHA/git.
Labels whole: delta_paid=0, poitou_owed=1, grh=1, certified=0,
closes=0. W_all is an upper envelope (every ideal norm<=B0 as if
certified split); no prime is certified here.

## Verdict: envelope PASSES at frozen B0, even excl-S; incl-S margin +7.28

| mode | A | B_taper | W_exclS | ceil | margin excl-S | W_S(p=2,3) | margin incl-S | rho_needed incl-S |
|---|---|---|---|---|---|---|---|---|
| density_opt | 32.5 | 32.5 | 47.9574 | 47.8360 | **+0.1215** | 6.0884773323 | **+6.2100** | 0.8851 |
| actual_opt | 58.0 | 60.0 | 49.4730 | 48.2885 | **+1.1845** | 6.1000125633 | **+7.2845** | 0.8689 |

Whole tuple: t=15, n=29, B=7, d=256, rd=117.78, logD=138.296,
B0=3000000, primes=216815 (=pi(3e6)-1 odd, asserted in-script),
ideals_exclS=217303, deg1=217156, s_odd_ideals=0,
s_omitted=[2,3], S_odd_gain_lb=0.0000 (as swarm127 predicted —
in-script incl-S line is excl-S in effect, folded here),
slope_last=3.870 (actual params, 2e6->3e6), cross_checkpoint=
3000000, tent_opt_margin=-0.9689, plateau_gain_margin=2.1534.
Checkpoints (actual params) W: 36.2032@1e5, 39.8122@2.5e5,
42.5195@5e5, 45.2042@1e6, 47.9038@2e6, 49.4730@3e6.

W_S folded at measured params per swarm127 (not blind 6.0885):
w(Q)=sum_m 4logQ/(Q^m+1) f(m logQ), ideals Q=2; 3,3,81,81.
Density: w2=2.1156800757, w3=1.7716783775, w81=0.2147202508,
W_S=6.0884773323 (reproduces swarm127 exactly — formula check).
Actual (58,60): w2=2.1184386925, w3=1.7744325728,
w81=0.2163543626, W_S=2.1184386925+2*1.7744325728+2*0.2163543626
=6.1000125633. Big-S ideals all norm>B0, contribute 0 under cut.
Incl-S W: 54.0459 (density) / 55.5730 (actual). Note actual_opt
maximised the excl-S margin; incl-S optimum over f is >= +7.2845.
A=58/B_taper=60 came from the script grid+refinement; margin at
that fixed f is measured regardless of global optimality, and
choosing f after seeing prime data is pricing, not a certificate.

## STOP check (swarm127): positive excl-S = calibration failure, not double-count

Swarm127: "excl-S margin must still print negative-ish
(construction check — a positive excl-S margin at B0=3e6 would
signal double-count/calibration failure, STOP)." It printed
positive at both param sets, so this was checked before scoring:

- Slope is as predicted, intercept is not. Density checkpoint
  slopes: 3.738 (1e5->2.5e5), 3.683, 3.631, 3.628, 3.586
  (2e6->3e6), vs swarm116 assumed slope 3.57 and theory
  4*f(log 3e6)=3.5719 at (32.5,32.5). No jump/discontinuity.
- The estimate W_est=44.073 was t14-anchored:
  45.8967 + 3.57*log(3e6/5e6) (swarm116), i.e. it assumed the
  t15 W-curve equals t14's shifted only in B0. Measured
  W=47.9574 is +3.884 above estimate, outside the stated
  +/-1.5 — the W intercept is field-dependent and the anchor
  transfer was the failure. (44.07 coincidentally equals the
  measured density W at B0~1.02e6.)
- Enumeration counts sane: primes_seen=216815 asserted =
  pi(3e6)-1; deg1/primes=1.0016 (expected ~1, Chebotarev
  fixed points; a root double-count would give ~2);
  ideals_exclS-deg1=147 (deg>=2 norms<=3e6 only above
  p<=1732). phase=start partial present (hardened script),
  ceiling 47.8360 at density params matches prior sheets,
  s_omitted=[2,3] and S_odd_gain=0 exactly as predicted, so
  the positive excl-S margin is not S leaking in.
- Residual caveat: W/ceiling formulas are the same script
  family as the t14 scorer; this run does not independently
  re-derive them. certified=0 stands.

Disposition: STOP condition triggered and resolved as estimate
calibration failure; measured numbers above are quotable whole
(B0, A, B_taper, S-inclusion, W, ceiling, margin, rho_needed).

## What this buys / does not buy

Buys: t15 pairing/witness lane is priceable at frozen B0=3e6
with no B0 raise — witnesses must capture rho_needed=0.8689 of
incl-S envelope weight at (58,60) (0.8851 at density params),
and even the excl-S envelope crosses (rho 0.9761), so S weight
is margin, not load-bearing for the sign at actual_opt. The
swarm121 Jason B0-raise decision (~8.6e6 crossing) is moot.
Does not buy: delta payment. delta_paid=0 until certified
subset/pairing witnesses capturing >=86.9% of envelope weight
+ Poitou formalisation; grh=1, poitou_owed=1, closes=0.
Next: pairing-lane pricing sheet at frozen B0 (new sheet, main
dispatch); no Jason decision owed for that pricing. Flag: t16
estimate (W 46.54, margin -9.23 at B0=6e6) used the same
t14-anchor transfer (swarm116) — its intercept may be off by a
similar field-dependent amount; do not quote t16 predicted-dead
until measured (same caution for any t17/t18/C19 anchored
estimates).

RESULT swarm128_delta_t15_envelope measured=1 B0=3000000 cap900_used62.4s primes=216815 ideals_exclS=217303 deg1=217156 s_omitted=[2,3] S_odd_gain=0 density_A32.5_Bt32.5_W47.9574_ceil47.8360_margin_excl+0.1215_WS6.0884773323_margin_incl+6.2100_rho_incl0.8851 actual_A58_Bt60_W49.4730_ceil48.2885_margin_excl+1.1845_rho_excl0.9761 w2=2.1184386925 w3=1.7744325728 w81=0.2163543626 WS_p23_actual=6.1000125633 W_incl55.5730 margin_incl+7.2845 rho_needed_incl0.8689 slope_last3.870 cross_checkpoint3000000 tent_margin-0.9689 stop_check_positive_excl=triggered_resolved_calibration_failure_anchor_intercept+3.884_slope3.586_vs_pred3.57_deg1_per_prime1.0016 B0_raise_moot=1 pairing_priceable_frozen_B0=1 t16_anchor_estimate_suspect=1 delta_paid=0 poitou_owed=1 grh=1 certified=0 closes=0 log=drafts/delta_t15_envelope.log
EXIT:0

## Friction footer

- Trouble: swarm127's STOP check fired (positive excl-S) and
  the estimate band (+/-1.5) did not contain the measurement
  (+3.884) — the band priced slope error only, while the
  t14->t15 anchor transfer hid a field-dependent intercept.
  Rule: cross-field anchored W estimates carry an intercept
  error term (unbounded until measured) separate from slope
  error; never quote a sign verdict from another field's
  W-curve. Same flaw may infect t16/t17/t18/C19 pricing.
- Trouble: in-script `inclS_margin=1.1845` summary line is
  excl-S in effect (gain 0, p=2,3 omitted) — exactly the
  swarm127 folding trap; folded W_S at measured params here
  (+6.1000 actual, +6.0885 density). Rule stands: incl-S
  RESULTs name which S primes are in.
- Measure: 62 s local run at frozen caps replaced a
  predicted-dead verdict + pending Jason B0 decision with a
  measured pass (rho_needed 0.8689 incl-S); envelope slots
  are cheap — measure before pricing decisions, every field.
