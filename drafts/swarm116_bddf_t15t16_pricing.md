# swarm116 lane 8 — BDDF t15/t16 actual-envelope pricing audit

Date: 2026-12-21. Light audit only: read
`drafts/swarm116_next_critical.md` lane 8,
`drafts/swarm109_t15_t16_bddf_envelope.md`, and
`drafts/bddf_plateau_actual_t15_t16.py` (header/defaults/modes);
grep of drafts/ for any landed actual-margin RESULT (none);
independent re-arithmetic of the swarm109 calibration. No
git/Lean/GHA/dispatch/CAS/heavy run; the envelope script was NOT
run here (GP enumeration to B0=3e6/6e6 is a main-dispatched
cap900 slot, not a light audit). This file is the only write.
Labels whole: delta_paid=0, grh=1, certified=0, closes=0 both t.

## Verdict at frozen B0 (predicted, not measured)

No actual `W_all/margin/rho_needed` RESULT exists for t15 or t16
(script UNRUN, confirmed by grep: only swarm108/109/116 mentions,
all pricing/owed). So there is no measured margin to quote; the
verdict below is the swarm109 t14-anchored calibration, arithmetic
re-verified here, and it predicts both fields dead at frozen B0.
That prediction kills a *pairing dispatch* at frozen B0; it does
not replace the envelope measurement, which remains the gate.

| | t15 | t16 |
|---|---|---|
| B, d=2^(B+1) | 7, 256 | 8, 512 |
| frozen B0, pi(B0) | 3e6, 216816 | 6e6, 412849 |
| ceiling A=B_taper=32.5 | 47.8360 | 55.7699 |
| W_all est. (t14 anchor, slope) | 44.07 ± 1.5 | 46.54 ± 1.5 |
| margin est. excl-S | **-3.76 ± 1.5** | **-9.23 ± 1.5** |
| rho_needed est. | 1.085 (>1, impossible) | 1.198 (>1, impossible) |
| in-script incl-S-odd gain | exactly 0 | uncomputed, see below |
| crossing B0 est. excl-S | 8.6e6 (range 5.7e6–1.31e7 at ±1.5) | 8.1e7 (range 5.3e7–1.24e8) |

Re-arithmetic: W_est = 45.8967 + slope·(log B0 − log 5e6) with
slope 3.57 (t15) / 3.54 (t16) reproduces 44.073 / 46.542,
margins -3.763 / -9.228, rho 1.0854 / 1.1983, crossings
3e6·e^(3.763/3.57)=8.61e6 and 6e6·e^(9.228/3.54)=8.13e7.
Even the +1.5 end of the band leaves both margins negative
(t15 -2.26, t16 -7.73 excl-S), so the frozen-B0 verdict is
robust to the stated calibration error; it is not robust to a
calibration failure, which only the actual run can detect.

Caveats that keep this an estimate, not a kill proof:
- Calibration is at density-opt params A=B_taper=32.5. The
  script's actual_opt wide grid (A,B_taper to 60/55) can only
  improve the margin vs near-(32,32) grid points, by an unknown
  amount (wide-point ceilings rise to 48.2495/55.9507, W rises
  too). How much is exactly what the envelope RESULT measures.
- t15 S: in-script incl-S-odd gain at 3e6 is exactly 0 (odd S
  primes ≤3e6: only p=3, omitted, 3|index=49152; next S prime
  3559559 > B0). Omitted p=2,3 true S weight is uncomputed and
  is t15's only S upside; no number exists, so none is claimed.
- t16 S: gain from ideals above p=3,7,101,107 is uncomputed
  (per-degree-1-ideal weights 1.772/1.151/0.181/0.173, counts
  unknown without enumeration). Scenario, not bound: gain
  2/3/4 ⇒ incl-S margin -7.23/-6.23/-5.23, crossing
  4.6e7/3.5e7/2.6e7. Even a t14-sized gain (3.0125) leaves
  margin ≈ -6.2. S does not rescue t16 at 6e6 on any priced
  scenario; exact W_S is owed before quoting incl-S at all.

## What is authorised / what is Jason's

- Envelope measurement at frozen defaults (t15 B0=3e6,
  t16 B0=6e6, cap900 each, main dispatch, R1.H2 ref): the
  next step, no Jason decision owed (swarm109 §5). Score as
  (B0, A, B_taper, S-inclusion, W_all, ceiling, margin,
  rho_needed, slope_last, extrap_cross_B0); missing RESULT =
  failure. Harden first per swarm109 §4(c): script prints only
  after full enumeration, so cap900 timeout currently = no data.
- Pairing shards / `bddf_t15_t16_shards.py`: do NOT build or
  dispatch at frozen B0 (predicted margin<0, rho>1). Build only
  if a measured incl-S margin ≥ 0 at an approved B0.
- **Jason decision owed before**: any B0 > 3e6 (t15) / > 6e6
  (t16), cap > 900/shard, or a t16 campaign at any B0.
  Default on silence: do not run.
- If Jason prices the t15 crossing step (~8.6e6, pi≈5.8e5):
  64 shards ≈ 544s/shard at 60ms/candidate but ≈816s at 90ms
  (borderline vs cap900 before overhead); 96 shards is the
  cap900-safe shape at 90ms. Unit cost at n=29 is unmeasured
  (37ms is t12/n=23). t16 crossing scale (≥2.6e7 even at S
  gain 4) is a large-B0 campaign (≥186 shards), defer unless
  the actual measurement refutes this calibration.
- Density B0s (2.83e5 / 2.51e6) are not prices and must not be
  quoted as such (6–300× optimistic at t9/t12).

Either way delta_paid=0, grh=1 until verified W > ceiling AND
the Poitou gate (lane 1/2) discharges; S gain, if ever
load-bearing, puts Poitou debt 3 on the critical path.

RESULT swarm116_bddf_t15t16_pricing actual_RESULT_owed=1 envelope_run=0 t15_B7_d256_ceil47.8360_B0frozen3e6_West44.07_margin_est-3.76_pm1.5_rho1.085_inclSodd_gain0_cross_est8.6e6_range5.7e6-1.31e7 verdict_frozenB0=predicted_dead_no_pairing_dispatch t16_B8_d512_ceil55.7699_B0frozen6e6_West46.54_margin_est-9.23_pm1.5_rho1.198_inclS_scenario_gain3_margin-6.23_cross_est8.1e7_exclS verdict_frozenB0=predicted_dead_defer larger_B0=Jason cap_gt900=Jason density_B0_not_a_price delta_paid=0 grh=1 certified=0 closes=0
EXIT:0

## Friction footer

- Trouble: lane 8 says "run actual-margin pricing", but the
  run is a GP enumeration to 3e6/6e6 — a cap900 GHA slot, not
  light-audit work; a light lane can only re-price the
  calibration and state the gate. Rule: briefs must say
  "measure (main dispatch)" vs "audit pricing (light)" —
  conflating them produces either an unauthorised heavy run
  or a pricing sheet masquerading as a measurement.
- Trouble: this is the third sheet (swarm108/109/116) pricing
  t15/t16 from the same t14 anchor with no actual RESULT
  landing between them. Rule (restating swarm109 measure):
  next t15/t16 artefact is an envelope RESULT or exact W_S
  number; 0 further calibration sheets until one lands.
- Trouble: ±1.5 margin band maps to a 2.3× crossing-B0 range
  at t15 (5.7e6–1.31e7), so "crossing ~8.7e6" read alone
  overstates precision for a Jason B0 decision. Rule: crossing
  B0 always quoted with its margin-band range.
