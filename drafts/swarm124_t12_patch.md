# swarm124 t12 pilot patch — swarm123 blockers B4/B5/B6 (+B1 gate)

Date: 2026-12-22. FAST patch + self-test only: no full run/GHA/git.
H2 OPEN, span 5/7 gap 2, GRH=1, `delta_paid=0`, `closes=0`, caps
frozen. Patched `drafts/t12_p2_pilot.py`
sha256 `7aacf1f63e4f49a44134c2b688893eb166bc4ee65a4996a13cf5d50d292d4e4f`
(was `2e13a9ca…bda75b`). **`fold_ok` still 0**: B2 dispatch fold,
B3 E1 wrapper, B7 nits-D text untouched; B1 signature still owed
(gate now checks content, main must still sign).

## What changed

- **B4 candidate_ref**: HIT emits `candidate_ref=P2:<gidx>` (lane +
  lane-base-anchored global index, R10/G4); IN_SPAN/OUTSIDE_AMBIENT
  carry it too (OUTSIDE still no coords/e_type, H1). H1/H2 exact
  substance now in pilot header. `also_refs`/`reject_reason` remain
  verifier-record fields, not producer — marked as such in header.
- **B5 segment fields**: RESULT now emits `lane_base=0`,
  `segment_start_index`, `segment_end_exclusive`, `raw_next`
  (lane-global raw cursor after last completed candidate, init =
  raw ordinal of start candidate so empty/resume segments tie),
  `log_asserts_ok=1`, `block_size`; `tested` fixed to R2 semantics
  (`segment_end_exclusive − lane_base`, prefix count) with segment
  count as `tested_segment`; `complete` = end reaches
  `lane_base+assigned` (resume-to-end counts, merge claim separate).
  PROGRESS emits `block_id` (0-based per run), `block_start_index`,
  `block_end_exclusive`, `raw_next`, R2 `tested` + `tested_segment`
  — R6 partition/raw_next tie derivable. Legacy
  `skips_prefix/skips_total/assigned_total/raw_total` retained:
  R3 field-exhaustiveness still owed a fold/waiver decision, not
  claimed exact.
- **B5 flush-all**: single `emit()` = `print(..., flush=True)` for
  every record (header/calib/HIT/IN_SPAN/OUTSIDE/PROGRESS/RESULT/
  REFUSED/SELF_TEST); grep: only `print(` left is inside `emit`.
- **B6 qr_mask(0) + log asserts**: `assert_qr_mask_zero()` asserts
  `qr_mask(0,p)` passes for all 10 screen primes, called in
  self-test and at run start. Before RESULT, asserts gate
  `log_asserts_ok=1`: HIT/IN_SPAN/OUTSIDE emitted-line counts =
  counters, `exact_divisors = in_span + Σraising + outside_ambient`,
  `tested_segment = segment_end − segment_start`,
  `skips_prefix = raw_next − segment_end_exclusive`. C8 header now
  marks applicability: side/ramified counters,
  `log_partial_uncounted_*`, DIVISOR/DUPLICATE records NOT emitted,
  applicability owed at fold — not silently dropped, not claimed.
- **B1 ratification substring check**: `--run` refused (EXIT:2,
  `missing=…` listed) unless sign line contains `R1-R10`, `E1`,
  `E2`, `H1/H2`, `nits-D`, `signed:<non-placeholder>`
  (`<main>`/`<date/time>` placeholders refused; en/em-dash
  normalised). Self-test unit-checks accept-shape / junk /
  placeholder cases with a synthetic `signed:TEST` string (not a
  signature, no run).

## Self-test

`python3 -B drafts/t12_p2_pilot.py --self-test` EXIT:0 (7.8s):
denominator 45900/47320/1420, retained_m5_ternary=64,
phi24_skipped=1, batch_det_vs_exact=1, named_gens 8 e0,
`qr_mask0_assert=1 ratification_substring_check=1 flush_all=1
candidate_ref=P2:<index> lane_base=0 full_run=0`. No `--run`
invoked; RESULT/PROGRESS/HIT new fields are code-inspected only,
not exercised — first real segment log still needs the B2/B3 fold
+ wrapper + signature before dispatch.

RESULT swarm124_t12_patch pilot=drafts/t12_p2_pilot.py pilot_sha256=7aacf1f63e4f49a44134c2b688893eb166bc4ee65a4996a13cf5d50d292d4e4f B4=candidate_ref_P2_index_on_HIT_IN_SPAN_OUTSIDE_H1H2_header_also_refs_reject_reason_verifier_side B5=lane_base0_segment_start_end_raw_next_log_asserts_ok_block_id_interval_tested_R2_plus_tested_segment_complete_R2_flush_all_legacy_nonR3_retained B6=qr_mask0_assert_all10primes_log_count_asserts_gate_log_asserts_ok_C8_applicability_marked_side_ramified_partial_DIVISOR_DUPLICATE_owed B1=ratification_substring_check_placeholder_refused_signature_still_owed B2_B3_B7=untouched fold_ok=0 self_test=EXIT0 full_run=0 span=5/7 gap=2 GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: R3 exhaustiveness vs legacy RESULT fields — removing
  `skips_*/assigned_total/raw_total` unilaterally would break
  swarm122's quoted null template; kept them and flagged the
  fold/waiver decision instead of deciding it in a patch lane.
- Guessed: `candidate_ref=P2:<index>` format (spec pins content —
  lane + lane-base-anchored index — not separator); `block_id`
  0-based per run with interval as disambiguator on resume.
- Rule that would help: sign-line canonical text pinned in one
  place (dispatch spec) so producer substring gates copy it
  verbatim instead of reconstructing from swarm122's command line.
