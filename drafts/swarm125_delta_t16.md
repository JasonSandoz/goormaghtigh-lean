# swarm125 delta-t16 — BDDF/delta t16 audit within frozen caps (B0=6e6, cap900)

Date: 2026-12-22. Light audit only: read `drafts/swarm121_delta_t15.md`,
`drafts/swarm122_delta_t15_harden.md`, `drafts/swarm117_delta_next.md`,
`drafts/swarm116_bddf_t15t16_pricing.md`, header/FIELDS/checkpoints of
`drafts/bddf_plateau_actual_t15_t16.py`, kind pin in
`drafts/swarm117_dispatch_fixed_review.md` + `swarm117_dispatch_g1g2_fixes.md`;
grep for any landed t16 envelope RESULT (none — banked
`banked_20261221_delta_t16_50851319589.log` is the delta_r2 valuations
wrapper, not BDDF). No Lean/GHA/git/CAS run. This file is the only write.
Labels whole: delta_paid=0, poitou_owed=1, grh=1, certified=0, closes=0.

## Verdict: BLOCKED for delta payment at frozen caps; one gated measurement feasible

t16 delta_class is **not payable within any frozen cap on current
evidence**, by a much wider margin than t15, and no pairing/certify
dispatch is justified. The single feasible next step inside frozen caps
is the already-priced actual-envelope measurement (B0=6e6, cap900, main
dispatch), strictly **gated behind the t15 envelope RESULT** (same
kind+target, never co-dispatch; swarm117 order). Its value is only
falsifying the t14-anchored calibration / measuring slope for
t17–C19 pricing — it is not expected to price a Jason B0 step, since
even the priced crossing is a large campaign. Everything beyond that
(B0>6e6, cap>900/shard, pairing shards, t16 campaign at any B0) is
Jason's, default do-not-run on silence.

## Frozen caps (which system)

Delta feasibility is priced solely against BDDF **B0=6e6
(pi=412849), cap900/slot**. No cond2-halving N/cap allowance applies
to delta (cf. swarm121 cap disambiguation at t15); quoting any
halving/valuations log as delta evidence would be a category error.

## Feasibility arithmetic (t14-anchored estimate, NOT measured)

From swarm116/117, consistency re-checked (not re-derived); no actual
`W_all/margin/rho_needed` RESULT exists for t16 (script envelope mode
UNRUN at t16):

- t16: n=31, B=8 (kerDimUpper=5, kerDim=3, isoUsed=2 — honest B uses
  the upper bound), d=512, index=32768=2^15, rd=138.01, ceiling
  55.7699 at A=B_taper=32.5; W_all est. 46.54±1.5 at B0=6e6; margin
  est. excl-S **-9.23±1.5**, rho_needed 1.198 (>1 ⇒ impossible to
  meet by witnesses at this B0). Even the +1.5 band end (-7.73) is
  deeply negative: predicted-dead at frozen B0 is robust to the
  stated calibration error, not to calibration failure — which only
  the run detects.
- S: S_fin={2,3,7,101,107,8651143,…}; odd S primes ≤6e6 are
  3,7,101,107 (8651143>B0), all Dedekind-valid (index a 2-power;
  only p=2 omitted). In-script incl-S-odd gain is uncomputed
  (per-degree-1-ideal weights 1.772/1.151/0.181/0.173, counts unknown
  without enumeration). Scenario, not bound: gain 2/3/4 ⇒ incl-S
  margin -7.23/-6.23/-5.23, crossing 4.6e7/3.5e7/2.6e7. Even a
  t14-sized gain (3.0125) leaves ≈-6.2. **S does not rescue t16 at
  6e6 on any priced scenario**; exact W_S is owed before quoting
  incl-S at all, and it cannot change the frozen-B0 verdict unless it
  exceeds every priced scenario by >5.
- Crossing B0 est. ~8.1e7 excl-S (range 5.3e7–1.24e8 at ±1.5) ⇒
  ≥186 shards at cap900 even at S gain 4. That is a large-B0
  campaign: Jason decision, not authorised, defer unless the actual
  measurement refutes this calibration.
- Caveat: estimate is at density-opt params; script `actual_opt`
  wide grid (A,B_taper to 60/55; wide ceiling 55.9507) can only
  improve margin by an unknown amount. Unknown ≠ rescue: no pairing
  dispatch until a *measured* incl-S margin ≥0 at an approved B0.
  Density B0 2.51e6 is not a price (6–300× optimistic at t9/t12).

## Next measurement (only one, within frozen caps, gated)

1. **Gate first**: t15 envelope RESULT landed and read (swarm121/122
   slot). Same target `bddf_plateau_actual_t15_t16.py` ⇒ serialize,
   never co-dispatch (concurrency group excludes args). If t15
   confirms calibration within ±1.5, t16's slot is slope/falsification
   only and may be deferred behind t17-slope (swarm117 order:
   t14-verify ≫ t15-envelope > t17-slope > t16-envelope); if t15
   refutes calibration upward by >~4, t16 re-prices and its slot
   becomes decision-relevant. Either way no Jason decision is owed
   for the frozen-B0 measurement itself.
2. **Dispatch shape** (main, R1.H2 ref, hardened script pushed first —
   swarm122 partials are generic in t: phase=start/checkpoint
   {1e5,2.5e5,5e5,1e6,2e6,3e6}/enumerating/enumerated/signal,
   partial=1 final=0, density params): `kind=sage` (**not** python —
   script imports numpy at line ~92; kind=python installs pari-gp
   only, swarm117 g1g2 pin; swarm122's kind=python t15 shape carries
   that import-failure risk), target as above,
   `args="--t 16 --b0-16 6000000"`, inner_timeout_seconds=900,
   timeout_minutes=30. Acceptance: phase=start partial present early
   (absence = stale/wrong ref, vacuous, do not score); success =
   summary RESULT + EXIT:0 scored whole as (B0, A, B_taper,
   S-inclusion, W_all, ceiling, margin, rho_needed, slope_last,
   extrap_cross_B0) for actual_opt and incl-S-odd; EXIT:124 scores
   only the partial slope; missing RESULT = failure even on EXIT:0.
3. **Cheap parallel light item**: exact W_S at p=3,7,101,107
   (4 factormods, degree 31) pins the incl-S scenario to a number
   before the slot; expected to confirm non-rescue, so it gates
   nothing — do it only if a lane is otherwise idle.
4. **Outcome tree**: measured incl-S margin ≥0 (would refute
   calibration by >9) ⇒ pairing priceable at frozen B0, new sheet;
   margin in (-5,0) ⇒ reprice crossing for Jason, still no dispatch;
   near predicted -9.23 excl-S / ≤-5 incl-S ⇒ defer t16 delta behind
   R6/new method, feed measured slope to t17–C19 pricing.
   **Do not**: build `bddf_t15_t16_shards.py`, dispatch pairing
   shards, batch t15+t16 slots, or quote -9.23 as measured.
   Jason decisions owed: B0>6e6 (~8.1e7 crossing excl-S), cap>900,
   any t16 campaign.

RESULT swarm125_delta_t16 verdict=blocked_for_payment_at_frozen_caps envelope_RESULT_exists=0 script_envelope_unrun_t16=1 n31_B8_d512_ceil55.7699_B0frozen6e6_pi412849_cap900_West46.54_margin_est-9.23_pm1.5_rho1.198_Sodd_3_7_101_107_gain_uncomputed_scenario3_margin-6.23_cross_est8.1e7_range5.3e7-1.24e8_shards_ge186_Jason next=1_envelope_cap900_kind_sage_args_t16_b0_6000000_gated_behind_t15_RESULT_serial_same_target exact_WS_4primes_light_optional pairing_dispatch=0 B0_or_cap_raise=Jason delta_paid=0 poitou_owed=1 grh=1 certified=0 closes=0 dispatched=0

## Friction footer

- Trouble: swarm122's t15 dispatch pins kind=python while swarm117
  g1g2 pins kind=sage for the same numpy-importing script; copying
  the t15 shape to t16 would inherit a possible import-failure slot.
  Rule: envelope dispatch sheets cite the kind pin's source
  (numpy ⇒ sage) next to the command, every time.
- Trouble: swarm109/116/117 already priced t16 three times with no
  measured RESULT; this sheet adds only the gate/kind/exact-W_S
  pins. Rule: next t16 delta artefact is the envelope RESULT (or
  exact W_S), 0 further pricing sheets until one lands.
- Measure: one gated cap900 slot converts ±1.5 estimate into
  measured margin/slope; until then delta_paid=0 stands and t16
  stays behind t15/t17 in information order.
