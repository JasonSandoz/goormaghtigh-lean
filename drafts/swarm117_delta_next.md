# swarm117 lane9 — BDDF delta t14–t18/C19: state + cheapest next bounded computation

HEAD `acb792a`. Light grep/read only; no Lean/GHA/git/CAS run here.
Caps frozen throughout: cap900/shard-or-slot, timeout_minutes=30,
no B0 raise, no re-shard on silence — each is a named Jason decision.
Labels whole: `delta_paid=0 poitou_owed=1 grh=1 closes=0` at all six
fields; no margin below is quotable as paid, and producer counts are
never scored. Sources: `swarm116_bddf_t14_prep.md`,
`swarm116_bddf_t14_verifier_wrapper_spec.md`,
`swarm116_bddf_t15t16_pricing.md`,
`swarm116_bddf_t17t18c19_pricing.md`, `swarm109_t14_bddf_dispatch.md`,
`swarm109_t15_t16_bddf_envelope.md`; banked-dir/wrapper existence
re-checked by `ls` this lane.

## Per-field state (W / ceiling / banked shards)

Ceilings exact at A=B_taper=32.5. W is *measured* only at t14
(actual-envelope anchor); t15–C19 W/margins are t14-anchored
calibration estimates (±1.5), NOT measured RESULTs — no actual
`W_all/margin/rho_needed` RESULT exists for any of t15/t16/t17/t18/C19.

| field | B, d | frozen/default B0 | ceiling | W (status) | margin est. excl-S | banked shards |
|---|---|---|---|---|---|---|
| t14 | 5, 64 | 5e6 | 45.9673 | 45.8967 actual excl-S | **-0.0706**; incl-S-odd **+2.9419** expected (W_S gain 3.0125, unscored) | **32/32 producer**, EXIT:0 each, paired=348145, skipped=0, 99–161s/shard |
| t15 | 7, 256 | 3e6 | 47.8360 | 44.07±1.5 est. | -3.76±1.5, rho 1.085; incl-S-odd gain exactly 0 in-script | 0 (no generator/shards) |
| t16 | 8, 512 | 6e6 | 55.7699 | 46.54±1.5 est. | -9.23±1.5, rho 1.198; S scenario gain 3 ⇒ -6.23 | 0 |
| t17 | 7, 256 | 1e6 default | 62.2534 | 40.1±1.5 est. | -22.1, rho 1.55; crossing ~6.1e8 | 0 |
| t18 | 4, 32 | 1e6 default | 72.8263 | 40.1±1.5 est. | -32.7, rho 1.81; crossing ~1.7e10 | 0 |
| C19 | 9, 1024 | 1e6 default | 74.5317 | 40.1±1.5 est. | -34.4, rho 1.86; crossing ~3.0e10 | 0 |

t14 detail: producer campaign is SPENT — never re-dispatch the 32 gp
shards. No shard-scale verifier RESULT exists (shard0 local calib
killed EXIT:124 at 300s; only ≤5-record self-tests pass). Wrapper
`drafts/bddf_t14_verify_shard0.py` and `drafts/banked_t14_verify_shard0/`
still absent (re-checked this lane). W_S scorer also owed; because
the S gain is load-bearing at t14, Poitou debt 3 joins its path even
after a numeric pass.

## Cheapest next bounded computation per field (in priority order)

1. **t14 — ONE shard0 verifier calibration slot (only live numeric
   step in this set).** Main first creates the 16-line wrapper
   verbatim from `swarm116_bddf_t14_verifier_wrapper_spec.md`
   (sha256 `a1c6ecf8…962e`, hardcoded shard0 log, B0=5e6,
   progress_every=10), commits/pushes with patched
   `bddf_t14_shards.py` + banked shard0 log on the R1.H2 ref, then
   exactly one dispatch: kind=python,
   target=`drafts/bddf_t14_verify_shard0.py`, inner 900,
   timeout_minutes=30, oai=false. Records=14165; completion needs
   ≤63.5ms/rec. Branch A (EXIT:0, pass=1, rejected=0) ⇒ price
   shards 1..31 as distinct wrappers, each predicted ≤720s, then
   W_S scorer. Branch B (EXIT:124 + PROGRESS rate) ⇒ stop, reprice
   (optimise / sub-shard chunk / Jason cap decision), no cap raise.
   Branch C (rejected>0) overrides A/B: stop, diagnose. This is
   cheaper than any other field's next step because the expensive
   producer data is already banked.
2. **t15 — ONE actual-envelope slot at frozen B0=3e6, cap900**
   (`bddf_plateau_actual_t15_t16.py`, main dispatch, R1.H2 ref),
   after checkpoint hardening (script currently prints only after
   full enumeration, so a cap expiry returns no data). Score
   (B0, A, B_taper, S-inclusion, W_all, ceiling, margin, rho_needed,
   slope_last, extrap_cross_B0) whole; missing RESULT = failure.
   No Jason decision owed at frozen B0. Pairing shards only if
   measured incl-S margin ≥0 at an approved B0; crossing ~8.6e6
   (range 5.7e6–1.31e7) is Jason's B0 decision, priced 64–96 shards.
   t15 is the only unmeasured field within one modest B0 step.
3. **t16 — same shape, ONE envelope slot at frozen B0=6e6, cap900**,
   checkpoint-hardened first; strictly lower priority than t15
   (predicted dead by -9.23, S does not rescue on any priced
   scenario, crossing ~8.1e7 excl-S). Value is falsifying the
   calibration only. No pairing generator/dispatch; any B0>6e6,
   cap>900, or t16 campaign at any B0 = Jason.
4. **t17 — at most ONE envelope slope slot at default B0=1e6,
   cap900**, checkpoint-hardened; pre-registered reading: incl-S
   margin above ~-10 reprices, near -22 confirms deferral and feeds
   the R6 delta-exhaustion trigger (default `2:defer`; R6 is
   Jason's, pre-R3 at latest). No generator/pairing/certify slot.
   Crossing-scale campaign (~2–3k shards at ~6.1e8) = Jason.
5. **t18 — same ONE B0=1e6 envelope slot shape, but defer behind
   t17**: margin est. -32.7, reprice threshold ~-20, crossing
   ~1.7e10 ⇒ ~47k–77k shards. Running it before t17's slope RESULT
   buys no decision. Large-B0/R6/cap = Jason; default do not run.
6. **C19 — same, defer last**: margin est. -34.4, reprice threshold
   ~-22, crossing ~3.0e10 (wide grid ~1.0e10) ⇒ ~29k–132k shards.
   Exact W_S owed before quoting incl-S anywhere; a t14-sized S
   gain moves any of t17/t18/C19 crossings only ~2.4×.

Sequencing note: do not batch t15–C19 envelope slots as a campaign.
Cheapest information order is t14-verify ≫ t15-envelope > t17-slope
> t16-envelope > t18/C19 slopes, each gated on the previous RESULT;
density B0s (2.83e5/2.51e6/1.6e7/3.6e8/6.0e8) are not prices and
must never be quoted as slot B0s. Even a verified W>ceiling pays
nothing until the Poitou gate discharges (`poitou_owed=1`).

RESULT swarm117_delta_next head=acb792a t14_ceil45.9673_Wactual45.8967_exclS-0.0706_inclSodd+2.9419_expected_banked32of32_verifier0_next=1_shard0_verify_cap900_wrapper_missing t15_ceil47.8360_B0frozen3e6_West44.07_margin-3.76_banked0_next=1_envelope_cap900_checkpoint_first t16_ceil55.7699_B0frozen6e6_West46.54_margin-9.23_banked0_next=1_envelope_cap900_low_priority t17_ceil62.2534_B0default1e6_West40.1_margin-22.1_cross6.1e8_banked0_next=atmost1_slope_cap900 t18_ceil72.8263_margin-32.7_cross1.7e10_banked0_next=defer_behind_t17 C19_ceil74.5317_margin-34.4_cross3.0e10_banked0_next=defer_last caps_frozen=1 B0_or_cap_raise=Jason delta_paid=0 poitou_owed=1 grh=1 closes=0 dispatched=0
EXIT:0

## Friction footer

- Trouble: swarm116 already priced all six fields; a lane briefed
  "state + cheapest next" re-derives the same table unless it first
  checks for new banked artefacts. This lane's only new facts are
  negative re-checks (wrapper + verify-banked dir still absent, no
  t15–C19 banked dirs). Rule: delta_next lanes must open with the
  `ls drafts/banked_*` + wrapper-existence diff vs the last pricing
  sheet, and if the diff is empty, say so in one line instead of
  restating estimates at length.
- Trouble: t14's W is measured while t15–C19 W are ±1.5 estimates,
  but one table column invites quoting them alike. Rule: W column
  always carries measured/est. tag per row (done above); margins
  from estimates never quoted without the band.
- Measure: next delta artefact is the t14 shard0 verifier RESULT
  (branch A/B/C) or a t15 envelope RESULT; 0 further delta_next
  sheets until one lands.
