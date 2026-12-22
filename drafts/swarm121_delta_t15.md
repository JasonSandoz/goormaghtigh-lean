# swarm121 delta-t15 — BDDF/delta t15 audit within frozen caps (N≤6200, cap1800)

Date: 2026-12-22. Light audit only: read `drafts/swarm117_delta_next.md`,
`drafts/swarm116_bddf_t15t16_pricing.md`, `drafts/swarm109_t15_t16_bddf_envelope.md`,
`drafts/swarm104_orbit_cond2_t15_reconcile.md`, `drafts/bddf_plateau_actual_t15_t16.py`
(defaults + `run_t`), banked t15 logs; grep for any landed t15 envelope RESULT
(none). No Lean/GHA/git/CAS run. This file is the only write.
Labels whole: delta_paid=0, poitou_owed=1, grh=1, certified=0, closes=0.

## Verdict: BLOCKED for delta payment at frozen caps; one measurement feasible

t15 delta_class is **not payable within any frozen cap on current evidence**,
and no pairing/certify dispatch is justified. The single feasible next step
inside frozen caps is the already-priced actual-envelope measurement
(B0=3e6, cap900, main dispatch) — it buys a measured margin/slope to price a
Jason B0 decision, not delta payment. Everything beyond that (B0>3e6,
cap>900/shard, pairing shards) is Jason's, default do-not-run on silence.

## Cap disambiguation (load-bearing)

Two unrelated frozen cap systems touch t15; neither substitutes for the other:

| system | frozen cap | state |
|---|---|---|
| cond2 halving diag | N ceiling 6200, cap1800 | EXIT:4 at N=6200, loss ≥6306 censored (`banked_20261221_t15b_50850926820.log`); **moot for cond2** — orbit divisors span 5/5=kerDim, cond2 vacuous under enlarged Γ (swarm104, contingent on enlarged-Γ acceptance + Lean row). No rerun/raise authorised, and none needed for delta. |
| BDDF/delta envelope | B0=3e6, cap900 | Script `bddf_plateau_actual_t15_t16.py` UNRUN; no actual `W_all/margin/rho_needed` RESULT exists for t15 (grep: only swarm108/109/116/117 pricing mentions). |

Spending the N6200/cap1800 allowance on delta, or quoting the halving EXIT:4
as delta evidence, would be a category error. Delta feasibility is priced
solely against B0=3e6/cap900.

## Feasibility arithmetic (t14-anchored estimate, NOT measured)

From swarm109/116/117, re-checked for consistency (not re-derived):

- t15: B=7, d=256, ceiling 47.8360 at A=B_taper=32.5; W_all est. 44.07±1.5
  at B0=3e6 (pi=216816); margin est. excl-S **-3.76±1.5**, rho_needed 1.085
  (>1 ⇒ impossible to meet by witnesses at this B0). Even the +1.5 band end
  (-2.26) is negative, so predicted-dead at frozen B0 is robust to the stated
  calibration error — but not to calibration failure, which only the run detects.
- Incl-S-odd gain in-script is exactly 0 at 3e6 (only odd S prime ≤3e6 is
  p=3, omitted, 3|index=49152; next S prime 3559559>B0). True S weight from
  omitted p=2,3 is uncomputed — t15's only S upside, no number exists, none claimed.
- Crossing B0 est. ~8.6e6 excl-S (range 5.7e6–1.31e7 at ±1.5) ⇒ 64–96 shards
  at cap900 if Jason prices it. That is a B0 raise: Jason decision, not authorised.
- Caveat: estimate is at density-opt params; script `actual_opt` wide grid
  (A,B_taper to 60/55) can only improve margin by an unknown amount. Unknown
  ≠ rescue: no pairing dispatch until a *measured* incl-S margin ≥0 at an
  approved B0.

## Next step (only one, within frozen caps)

1. **Harden then measure** (main dispatch, R1.H2 ref): `run_t` prints RESULTs
   only after `ideals(t,b0)` full enumeration; checkpoint RESULTs are also
   post-enumeration, so a cap900 timeout still yields no data (swarm109 §4c
   unaddressed in current script). Add progress/checkpoint flush *during*
   enumeration first (light edit, separate lane), then one envelope slot
   t15 B0=3e6 cap900. Acceptance: RESULT tuple (B0, A, B_taper, S-inclusion,
   W_all, ceiling, margin, rho_needed, slope_last, extrap_cross_B0) whole;
   missing RESULT = failure even on EXIT:0.
2. Outcome tree: margin ≥0 incl-S ⇒ pairing priceable at frozen B0 (new sheet);
   margin in (-2,0) ⇒ reprice one B0 step for Jason; margin ≤-5 or near
   predicted -3.76 ⇒ defer t15 delta behind R6/new method, feed slope to
   t16–C19 pricing. Exact W_S (p=2,3) computation is the only parallel
   light item that could move the incl-S number without a cap raise.
3. **Do not**: rerun/raise N6200 halving, build `bddf_t15_t16_shards.py`,
   dispatch pairing shards, or quote -3.76 as measured. Jason decisions owed:
   B0>3e6 (~8.6e6 crossing), cap>900/shard. No Jason decision owed for the
   frozen-B0 envelope measurement itself.

RESULT swarm121_delta_t15 verdict=blocked_for_payment_at_frozen_caps envelope_RESULT_exists=0 script_unrun=1 B7_d256_ceil47.8360_B0frozen3e6_cap900_West44.07_margin_est-3.76_pm1.5_rho1.085_inclSodd_gain0_WS_p23_uncomputed_cross_est8.6e6_range5.7e6-1.31e7_shards64-96_Jason N6200_cap1800=cond2_halving_EXIT4_loss_ge6306_moot_orbit_span5of5_not_delta_cap next=1_harden_checkpoint_then_envelope_cap900_main_dispatch pairing_dispatch=0 B0_or_cap_raise=Jason delta_paid=0 poitou_owed=1 grh=1 certified=0 closes=0 dispatched=0

## Friction footer

- Trouble: brief's "N ceiling 6200/cap1800" reads as the delta cap; it is the
  cond2 halving cap, already moot via orbit span. Rule: every t15 brief names
  which cap system (halving N/cap vs BDDF B0/cap900) it freezes.
- Trouble: swarm109/116/117 already priced this field three times with no
  measured RESULT; a fourth pricing adds nothing. Rule: next t15 delta
  artefact is the envelope RESULT (or exact W_S), 0 further pricing sheets.
- Measure: checkpoint-flush edit + one cap900 envelope slot converts
  ±1.5 estimate into measured margin/slope; until then delta_paid=0 stands.
