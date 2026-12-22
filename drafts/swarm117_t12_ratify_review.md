# swarm117 lane47 — review of t12 corrected R1–R8 ratification list

Date: 2026-12-21. Review only: no execution, Lean, GHA, or git;
this file is the only write. H2 OPEN; `delta_paid=0`, `closes=0`,
GRH=1. Audited: `drafts/swarm117_t12_ratify_fixed.md` (R1–R8 +
consequential fixes 1–5) against
`drafts/swarm117_t12_dispatch_review.md` F1–F4 (F5 expressly out
of scope for the fixed draft), spot-checked against
`drafts/swarm117_t12_dispatch_spec.md` §§1–5 for the exact
consequential-fix anchors.

## Verdict

**Ratify-ready modulo F5.** F1–F4 are each fully and exactly
applied; R1–R8 as drafted can be signed verbatim in effect.
This is ratify-ready, not dispatch-ready: dispatch still waits
on F5 recording (F5a soft-vs-hard 300s, F5b verifier-slot
cap/priority/RESULT fields) plus the pre-existing fold/grep/
checklist gates, exactly as the fixed draft's closing section
states. Nothing in R1–R8 moves a count, denominator, screen,
cap value, or null wording.

## F1 → R6 rescoped: PASS

- Block intervals, single-degree blocks, `block_id`, and
  `raw_next` are now confined to the P1–P3 (M1c) clause,
  including both sentences the review said R6 dropped:
  `block_id` consistent with `block_start`, and the
  degree-segment tail block's `block_end_exclusive` read from
  PROGRESS, never recomputed as `block_start + block_size`.
  Partition contiguity and `raw_next` nondecreasing with final
  value tied to RESULT/last-PROGRESS are retained.
- The P4 (C2) clause is present in full: no blocks, no
  `raw_next`; merge from every per-v PROGRESS line verbatim
  with the field list; counted iff `shard_local_ordinal` in
  `[segment_start, segment_end_exclusive)` of the last
  PROGRESS (or RESULT); hard-killed P4a census status from
  CENSUS_V0_ATTEMPT/DP/OUTCOME records per R5, never from
  segment intervals. The impossible P4 block/`raw_next`
  condition is gone.
- The two all-lane sentences are retained unscoped as directed:
  no invented RESULT fields for a no-RESULT slot (PROGRESS +
  `log_partial_uncounted_*` derivation only); no PROGRESS =
  nothing counted.

## F2 → R5 completed: PASS

All three omitted M4 pins are now in R5: (i) exactly one
segment may emit `outcome=complete` for ordinal 0, a second
aborts merge as a partition violation; (ii) full NA conditions
— exact integer iff the DP count was computed (complete,
cap_abort with the exact over-cap count reported not censored,
incomplete-after-DP-flush), token `NA` otherwise (not_reached,
incomplete-before-DP), never 0/−1, no arithmetic on NA — so
the incomplete cases the old R5 left undecidable are decided;
(iii) merged dp_count = integer from the covering segment's
CENSUS_V0_DP if any, else `NA`, with cap-bound asserts
(complete ⇒ ≤200,000, cap_abort ⇒ >200,000, not_reached ⇒ NA).
Precedence and resume-`not_reached`-never-overrides are
unchanged and correct.

## F3 → R1 + R3 completed: PASS

- R1 restates `raising_owned_P3 = raising_owned_P3a +
  raising_owned_P3b` inside the full raising identity
  (`raising_new_P4 + raising_owned_P1 + raising_owned_P2 +
  raising_owned_P3 = sum(raising_by_e)`), with the explicit
  "five owned fields are never summed" — the summing trap in
  the bare C4 list is closed. Rest of R1 (counter list,
  `distinct_u` partition, `last_global_index` −1 case,
  merge-only shard completeness) unchanged from the PASSed
  text.
- R3 restates both M3 P4 formulas, `tested = segment_start +
  tested_segment` (cumulative prefix length, never a segment
  count, never summed) and `segment_end_exclusive =
  segment_start + tested_segment`, closing the P3b-pos-class
  bug for P4 `tested`. Field-exhaustiveness lists unchanged.

## F4 → R7 + R8 added: PASS

- R7 ratifies always sign-sharding P3b: two shards, 153,433
  assigned each, never unsharded, ~1,100 u/s rate trigger
  deleted, no screen-rate measurement gates dispatch, aggregate
  cap 2×300s with per-slot cap unchanged, denominators
  unchanged (306,866), P3b null requires both shards complete
  at merge. Matches spec §2 exactly, now inside the sign-off.
- R8 ratifies `block_size=8192` as a P1–P3 header constant,
  with the §4 semantics (no degree mixing, short tail blocks
  with end from PROGRESS per R6, `tested_segment` counts only
  fully completed blocks, mid-block interruption contributes 0
  and re-runs on resume). The one sentence beyond the sources
  — changing 8192 after ratification is a new sign-off — is
  flagged as judgement in the fixed draft's friction footer
  and is the correct consequence of ratifying; not a defect.

## R2/R4 and consequential fixes

- R2 gains only the review's nit ("of the last segment" on the
  prefix partition); R4 is unchanged in substance. Both were
  PASS-exact in the dispatch review and remain so.
- Consequential fixes 1–5 are the right set and correctly
  scoped: §1 item 4 now names R1–R8, §2 P3b bullet gains the
  R7 reference, §4 block-size bullet gains the R8 reference,
  §4 early-stop gains "voluntary" (the review's caps note),
  and the RESULT token is replaced with the R1–R8 token whose
  components match the new items. Anchors spot-checked against
  the spec: §2/§4/RESULT-token strings match verbatim.
- One nit, non-blocking: fix 1's quoted old text drops the
  spec's bold markers (`**Segment-only ratification
  recorded**`), so a literal string replace on the quoted
  text will not match; apply fix 1 by line, preserving or
  consciously dropping the bold on the new first sentence.

## F5 (left for main, correctly not ratified)

The fixed draft does not ratify either F5 reading and says so
explicitly: F5a (300s deadline-between-blocks soft cap vs
external hard kill) and F5b (verifier slot cap/priority/RESULT
fields; review suggests 300s, extra slot, preempts nothing)
remain record/price decisions for the main agent. Until F5 is
recorded, §4's wording stands and the verifier slot stays
unpriced. No part of R1–R8 prejudges F5: R7's 2×300s is an
aggregate of per-slot caps and is compatible with either F5a
reading.

RESULT swarm117_t12_ratify_review verdict=ratify_ready_modulo_F5 F1=PASS_R6_scoped_P1P3_M1c_P4_per_v_all_lane_sentences_kept F2=PASS_R5_unique_complete_full_NA_merged_dp_cap_asserts F3=PASS_R1_raising_owned_P3_identity_R3_P4_tested_formulas F4=PASS_R7_always_shard_P3b_2x300s_R8_block_size8192 R2_R4=unchanged_substance consequential=PASS_1_to_5 nit=fix1_bold_markers_apply_by_line dispatch_ready=0_pending_F5_recording_plus_fold_gates GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: nothing material; the fixed draft's fix map made
  each F-item traceable to its R-item, so the audit was
  verification rather than reconstruction. The only re-read
  beyond the two named files was the spec §§1–4 anchors for
  consequential fixes 1–5, which caught the bold-marker nit.
- Guessed: nothing. "Ratify-ready modulo F5" is deliberately
  distinguished from dispatch-ready, which additionally needs
  F5 recording and the fold/grep/checklist gates.
- Rule that would help: consequential-fix quotes should be
  copied character-for-character from the target file,
  markdown markers included, so each fix is a literal
  find-and-replace (fix 1's dropped `**` is the failure mode).
