# swarm116 t12 minor pins (M1–M5) — audit review

Date: 2026-12-21. Light read-only audit except this note: no
execution, git, Lean, GHA, or CAS. H2 OPEN; `delta_paid=0`,
`closes=0`, GRH labels whole, span 5/7. Audited
`swarm116_t12_minor_pins_draft.md` against
`swarm116_t12_corrections_review.md` (the four pins + §2),
`swarm116_t12_fixes_corrections.md` C2–C6/C8,
`swarm116_t12_exclusion_fixes.md` fixes 2/4/6, the table, and
P1/P2P3/P4 specs. Verdict: **PASS-WITH-MINOR-CORRECTIONS** —
M2/M4/M5 are exact and complete; M1a/M1c/M3 are right in
substance; M1b has one real coordinate bug (P3b-pos offset)
and M1b/M3 field lists each omit fields the fold itself
requires. Three small pins below; none is a design fork, no
space/count/cap/screen/precedence change, no divisor scored.

## 1. Per-pin verdicts

- **M1a (`raw_next` lane-global): PASS.** Lane-global raw
  ordinal incl. skipped tuples, never segment-/degree-local,
  sign shards counting in their own raw enumeration (raw
  total 156,250 each = 2·5⁷, half of P2P3 §3 raw 312,500;
  +153,433 offset assigned-index only) — exactly the
  corrections-review C2 pin (i), and it makes the C5 skip
  assert decidable as `raw_next > raw_ordinal(object)`.
  Header-tabulated, generator-printed calibration ordinals
  (not copied numbers) is the right provenance. RESULT
  carrying final `raw_next` is needed by M1c — but see pin
  (b): M1b's field list forgets to admit it.
- **M1b (P1–P3 resume segment-only): PASS in design, one
  coordinate bug.** Segment-only counters mirroring C4,
  banked raising types as stop state not counters, merge
  partition assert, `last_index = segment_end_exclusive-1`
  (incl. −1 / start−1 empty cases) all correct, and the
  counter enumeration matches P1 §2.7 / P2P3 §1.7 RESULT
  lists plus table §3.3 side/`w_zero_*`/`reconstruct_empty`
  fields. Bug: the block silently assumes lane assigned
  indices start at 0 ("0 for a fresh run", `tested =
  segment_end_exclusive`, `complete` iff `tested` = lane
  assigned count, merge partitions `[0, tested)` /
  `[0, assigned)`). For P3b-pos, C2 pins `block_start`
  global (local + 153,433), so a fresh segment starts at
  153,433 and ends at 306,866: as written `complete` would
  fire at `tested=153,433` mid-shard and never at shard
  end, and the merge partition interval is wrong. Pin (a)
  below fixes it with a lane base; M1a already handled the
  same offset correctly for `raw_next`, M1b must match.
- **M1c (merge retains all PROGRESS): PASS.** Contiguous
  partition of `[segment_start_index,
  segment_end_exclusive)`, single-degree blocks, `block_id`
  consistency, `raw_next` nondecreasing with final value
  tied to RESULT/last PROGRESS, tail-block end read from
  the line not recomputed — exactly review C2 pin (ii)'s
  merge half. (Interval is in global assigned indices, so
  it is already P3b-pos-safe, unlike M1b's merge sentence.)
- **M2 (three `_occ` occurrences): PASS, exact.** All three
  strings verified verbatim: P4 spec §2 item 3
  (`reject_nonsquarefree` normative), table friction
  bullets 1–2 (lines 309/320). With C3's six, the
  occurrence list is now complete over the normative
  artefacts, and the grep gate is correctly scoped
  (old-name hits only in P1–P3 exact-stage contexts:
  table §1 E5 P1–P3 clause, §3.2 step 4, §4 identity,
  P1/P2P3 specs; fix/correction/review notes quoting
  old→new excluded by stated scope).
- **M3 (C4 non-segment list): PASS in substance, list
  still not exhaustive.** `tested`, `segment_end_exclusive`,
  `counters_scope`, `census_v0_cap=200000`, `stop`, and the
  `start` legacy alias are exactly the fields the review
  named, correctly classified. But the new closing sentence
  ("no field outside the segment list plus this non-segment
  list may appear") over-bans two things the fold itself
  mandates: `log_asserts_ok` (fixes fix 2 RESULT field,
  all lanes incl. P4) and the cap-abort report fields
  (fix 4 "the aborted v is reported via abort fields";
  P4 spec §2.4: global index, `n_distinct`, factor
  degrees). Pin (c) adds them by name.
- **M4 (census attempt/DP/outcome records): PASS.** The
  three flushed records make covering-for-census decidable
  in exactly the cap-abort case where the C6 interval
  failed (`segment_end_exclusive` can be 0), and hard-kill
  (`incomplete`, merge-derived, no RESULT) vs not-reached
  vs cap-abort are each distinguishable from the log
  alone. Per-segment status derivation, merged derivation
  (complete > cap_abort > incomplete > not_reached, resume
  `not_reached` never overriding), single
  `outcome=complete` partition assert, and completed-
  coverage interval retained for ordinary `v` coverage are
  all correct. DP-count value pin is complete: exact
  integer whenever computed (complete ≤ 200,000 <
  cap_abort, asserted free from the cap rule; incomplete-
  after-DP integer), token `NA` otherwise, never 0/−1, no
  arithmetic on `NA`, merged value from the covering
  segment's `CENSUS_V0_DP`. Restricted unconditional-
  direction assert correctly left standing.
- **M5 (Φ24 = P3b-pos): PASS, definitively resolved.**
  Φ24 tuple `(1,0,0,0,−1,0,0,0)`, `c0=+1`; P2P3 §3
  enumeration `c0<0` half first, P3b-neg global
  0–153,432 (`c0∈{−2,−1}`), P3b-pos 153,433–306,865
  (`c0∈{+1,+2}`, first row `c0=+1`) — Φ24 is in P3b-pos,
  confirming corrections-review §2. All five exact
  replacements verified against source strings (P2P3 §3
  calibration paragraph, §4 item 4; corrections C5 truth
  table + encounter assert, C8 checklist), label-check
  bracket deleted wholesale, fixes-review label superseded
  not edited. Counts unchanged: one `skip_both` in one
  shard, per-shard skips 2,817 = 2,089/630/98 (P2P3 §3).
  One wording nit: "the negated polynomial" should read
  "the coefficient-negated tuple (`y^8+y^4−1`)" — the
  leading coefficient stays 1, so it is not −Φ24; the
  review's "negated tuple, a different polynomial" is the
  exact phrasing. No count depends on it.
- **M5a (C5 wording nit): PASS.** "Attributable to that
  `v`" with the DUPLICATE-case clarification is exactly
  the review's requested reading.

## 2. Pins owed (fold with M1–M5)

- **(a) M1b lane base (P3b-pos offset).** Add: `lane_base`
  = 0 for P1/P2/P3a/P3b-neg, 153,433 for P3b-pos;
  `segment_start_index` fresh = `lane_base` (not 0);
  `tested = tested_prefix_count =
  segment_end_exclusive − lane_base` (cumulative completed
  count, never summed across segments; if a
  `tested_prefix` end-exclusive field is emitted it equals
  `segment_end_exclusive`, global); `complete=1` iff
  `segment_end_exclusive = lane_base + lane assigned
  count`; merge partitions `[lane_base, segment_end)` for
  a prefix claim resp. `[lane_base, lane_base+assigned)`
  for lane-complete. `last_index` unchanged (global).
- **(b) M1b field list completion.** The "only non-segment
  fields" sentence must also admit: segment-boundary
  fields (`segment_start_index`, `segment_end_exclusive`,
  `counters_scope=segment`), `raw_next` (M1a final value,
  lane-global cursor, never summed), and `log_asserts_ok`
  (fix 2). As written, M1c's final-`raw_next` tie and fix
  2's assert field would violate M1b's own exhaustiveness.
  (`calib_ok` in the list is P4's field; P1–P3 emit
  `calib_recovered` — harmless, but drop or mark either/or
  so the grep stays exact.)
- **(c) M3 field list completion.** Add to the non-segment
  list: `log_asserts_ok`, and the named cap-abort report
  fields (aborted global index, `n_distinct`, factor
  degrees — fix 4 / P4 spec §2.4), present only on a
  cap-abort segment. Then the closing exhaustiveness
  sentence is grep-true.

## 3. Dispatch condition

The draft's condition is right in shape but not yet met
as written: `dispatchable_after_corrected_fold=1` holds
once C0–C8 + M1–M5 + pins (a)–(c) above are folded,
subject to the already-named main-agent segment-only
ratification (C4, covering M1b's P1–P3 mirror). Without
pin (a), a P3b-pos resume/merge would misreport
`complete` and the partition interval; without (b)/(c)
the exhaustiveness greps fail on fields the fold itself
requires — the same failure mode M3 was written to close.
Everything else stands: precedence, epistemic split, side
bucket never banks, caps frozen incl. 200,000 subset cap,
screen, `delta_paid=0`, `closes=0`, GRH=1, span 5/7. No
script was written or run by this review.

RESULT swarm116_t12_minor_pins_review source=swarm116_t12_minor_pins_draft M1a=pass_raw_next_lane_global M1b=pass_design_P3bpos_lane_base_bug M1c=pass_retain_all_PROGRESS M2=pass_3_occurrences_exact_grep_gate_scoped M3=pass_substance_list_omits_log_asserts_ok_and_abort_fields M4=pass_census_attempt_dp_outcome_dp_NA_complete M5=pass_Phi24_P3b_pos_confirmed_counts_unchanged_wording_nit M5a=pass pins_owed=lane_base_offset,field_list_completions_x2 dispatchable_after_C0_C8_M1_M5_pins_abc_and_segment_only_ratification=1 GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: M1b reads correctly lane-by-lane until the
  P3b-pos global-index offset (C2 `block_start`) is traced
  through `tested`/`complete`/merge-partition — the same
  offset M1a handles explicitly for `raw_next` and M1b
  drops. Field-list exhaustiveness (M1b/M3) again only
  falsifiable by grepping the full RESULT field set across
  fixes 2/4 and P4 spec §2.4, incl. fields (`log_asserts_ok`,
  abort fields, `raw_next`) introduced by other pins in
  the same fold.
- Guessed: nothing computational. P1 raw ordinals for
  Φ7/Φ24 not asserted equal to assigned indices 485/5197
  (M1a's generator-printed header values govern); whether
  `f12` squarefree is established elsewhere still
  unverified (C6 restricted default stands).
- Rule that would help: every index/counter definition
  states its lane base and coordinate system in the same
  sentence (third offset/coordinate catch in this fold
  chain: `raw_next`, Φ24 shard, now `tested`); and an
  exhaustiveness claim over RESULT fields ships with the
  grep over every artefact that mandates a field, not
  only the artefact being amended — twelfth recurrence of
  exclusion/calibration provenance friction in the t12
  lanes.
