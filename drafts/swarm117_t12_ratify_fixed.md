# swarm117 lane41 — t12 corrected R1–R8 ratification list (F1–F4 applied, draft only)

Date: 2026-12-21. Draft only: nothing applied; no execution,
Lean, GHA, or git; this file is the only write. H2 OPEN;
`delta_paid=0`, `closes=0`, GRH=1. Input:
`drafts/swarm117_t12_dispatch_review.md` F1–F4 against
`drafts/swarm117_t12_dispatch_spec.md` §5 (R1–R6 as written),
checked against M1c/M3/M4 (`swarm116_t12_minor_pins_draft.md`),
C2 (`swarm116_t12_fixes_corrections.md`), and the exclusion-fixes
raising identity. Below is the exact replacement text for
dispatch-spec §5, plus the exact consequential text fixes
outside §5. R2/R4 are unchanged in substance (R2 gains only the
review's "of the last segment" nit); no count, denominator,
screen, cap value, or null wording moves.

## Fix map (what changed and why)

- **F1 → R6 rescoped.** Block intervals, single-degree blocks,
  `block_id`, and `raw_next` are P1–P3 only (M1c/C2); P4
  PROGRESS is per-v with no blocks and no `raw_next`. R6 now
  has a P1–P3 clause (M1c verbatim in effect, incl. the dropped
  `block_id`-consistency and tail-block sentences) and a P4
  clause (per-v PROGRESS, counted rule, census from
  CENSUS_V0_* records). The two all-lane sentences (no invented
  RESULT fields; no PROGRESS = nothing counted) are retained
  unscoped, as the review directed.
- **F2 → R5 completed.** Added M4's three omitted pins:
  (i) exactly one `outcome=complete` for ordinal 0, a second
  aborts merge as a partition violation; (ii) full
  `census_v0_subset_dp_count` NA conditions (integer iff the DP
  count was computed — complete/cap_abort, and
  incomplete-after-DP-flush; token `NA` otherwise —
  not_reached, incomplete-before-DP; never 0/−1, no arithmetic
  on NA); (iii) merged dp_count rule + cap-bound asserts
  (complete ⇒ ≤200,000, cap_abort ⇒ >200,000).
- **F3 → R1 + R3 completed.** R1 now restates
  `raising_owned_P3 = raising_owned_P3a + raising_owned_P3b`
  (and the full raising identity it sits in), so the five owned
  fields cannot be summed. R3 now restates M3's P4 formulas
  `tested = segment_start + tested_segment` and
  `segment_end_exclusive = segment_start + tested_segment`
  (cumulative prefix length, never summed), closing the
  P3b-pos-class bug for P4 `tested`.
- **F4 → R7 + R8 added.** The spec's two judgement calls not in
  the pins — always sign-sharding P3b (aggregate cap 2×300s,
  rate trigger deleted) and `block_size=8192` — become
  ratification items, so the recorded sign-off covers
  everything dispatch waits on.

## Exact replacement text for dispatch-spec §5

> ## 5. Ratification items (main-agent sign-off, recorded per header)
>
> Ratification is a sign-off, not a design fork: dedup state is
> not carried across segments, so segment-only (R1–R6) is the
> only implementable semantics as spec'd; R7–R8 ratify the two
> judgement calls this spec makes beyond the pins. Dispatch
> without the sign-off recorded in the header reopens the
> ambiguity fix 4 exists to close. The main agent ratifies,
> verbatim in effect:
>
> - **R1 (P4, C4).** Every counter/flag in a P4 segment RESULT
>   covers exactly the completed v with shard-local ordinals in
>   `[segment_start, segment_end_exclusive)` — the exhaustive C4
>   list (tested_segment, factorisations, distinct_u,
>   qualifying_divisors, duplicate_in_shard, in_span,
>   raising_by_e per type, raising_new_P4, raising_owned_P1/P2/
>   P3/P3a/P3b, outside_ambient, reject_ramified_full/partial,
>   ramified_in_span, raising_ramified_by_e per type,
>   ramified_outside_ambient, reject_c0_zero_analytic_occ,
>   reject_nonsquarefree_analytic_occ, side_raising_present as a
>   segment flag, census_v0_status/census_v0_subset_dp_count per
>   segment, all log_partial_uncounted_*).
>   `distinct_u = qualifying_divisors = in_span +
>   sum(raising_by_e) + outside_ambient + reject_ramified_full +
>   reject_ramified_partial` (segment-local first occurrences).
>   Raising identity (asserted before RESULT):
>   `raising_new_P4 + raising_owned_P1 + raising_owned_P2 +
>   raising_owned_P3 = sum(raising_by_e)` with
>   `raising_owned_P3 = raising_owned_P3a + raising_owned_P3b`
>   — P3a/P3b are a breakdown of P3, never added to it; the five
>   owned fields are never summed.
>   `last_global_index` = last completed v in this segment, or
>   −1 if tested_segment=0 — not a shard-prefix claim.
>   `complete_shard := segment_reached_shard_end` means only
>   that this segment reached the shard end; shard completeness
>   is a merge-only claim over segments partitioning
>   `[0, shard_size)` without overlap or gap.
> - **R2 (P1–P3, M1b as amended by pins (a)–(b)).** A resumed run
>   is a segment; `counters_scope=segment`; every counter covers
>   exactly `[segment_start_index, segment_end_exclusive)` (the
>   M1b list incl. skips with breakdown, screen_survivors,
>   exact_norm_pass, exact_divisors, in_span, raising_by_e per
>   type, the three reject counters, reconstruct_empty, the
>   w_zero_* split, outside_ambient, side_raising_present segment
>   flag, log_partial_uncounted_*). Coordinates are lane-base
>   anchored: `segment_start_index` = lane_base for a fresh run
>   (§3 table; P3b-pos fresh start 153,433);
>   `tested = segment_end_exclusive − lane_base` (a count, never
>   summed across segments; a `tested_prefix` field, if emitted,
>   is the end-exclusive global index, never the count);
>   `last_index = segment_end_exclusive − 1` (global; −1 only for
>   a fresh lane_base=0 empty segment, 153,432 for fresh empty
>   P3b-pos); `complete=1` iff `segment_end_exclusive =
>   lane_base + assigned`. Merge sums segment counters only over
>   segments partitioning `[lane_base, segment_end_exclusive)`
>   of the last segment (prefix claim) resp.
>   `[lane_base, lane_base+assigned)` (lane-complete claim); a
>   non-continuing segment blocks the claim until the
>   gap/overlap is resolved.
> - **R3 (non-segment field exhaustiveness, pins (b)–(c)).**
>   P1–P3 non-segment fields are exactly: identifiers/constants
>   (lane, lane_base, sha256, GRH, delta_paid, closes,
>   calib_recovered, block_size, stop), segment-boundary fields
>   (segment_start_index, segment_end_exclusive,
>   counters_scope=segment), `raw_next` (M1a lane-global raw
>   cursor; +153,433 never applies; never summed),
>   `log_asserts_ok` (=1 in any emitted RESULT), and the legacy
>   derived fields of R2. P4 non-segment fields are exactly the
>   M3 list (shard, shard_size, segment_start [= legacy start],
>   counters_scope=segment, census_v0_cap=200000, sha256, GRH,
>   delta_paid, closes, calib_ok; tested/segment_end_exclusive/
>   stop; last_global_index, segment_reached_shard_end/
>   complete_shard), plus `log_asserts_ok`, plus — present iff
>   `stop=cap_abort`, absent otherwise — `abort_global_idx`,
>   `abort_n_distinct`, `abort_factor_degrees`,
>   `abort_subset_dp_count` (>200,000; for v=0 equal to the
>   CENSUS_V0_DP count). P4 formulas (M3): `tested =
>   segment_start + tested_segment` (cumulative prefix length,
>   never a segment count, never summed across segments) and
>   `segment_end_exclusive = segment_start + tested_segment`.
>   No other cumulative counter, and no field outside these
>   lists, may appear in a segment RESULT.
> - **R4 (dedup/banking across segments).** First occurrence is
>   segment-local: an occurrence in an earlier segment does not
>   make a later segment's record a duplicate. Cross-segment and
>   cross-shard duplicates resolve only at merge, by exact `u`
>   coeff tuple, owner = P1–P3 profile predicate first, else
>   lowest global v index (P4). Banked raising `e` types carried
>   into a resume are stop state, not counters: they never
>   re-enter the segment's `raising_by_e`. Merged
>   `side_raising_present` is the OR over segments, quoted only
>   as merged. Exact divisors counted per `u` once (v/−v is one
>   divisor, one recorded v).
> - **R5 (census, M4/C6).** `census_v0_status` is per-segment;
>   merged status derives at merge from the explicit
>   CENSUS_V0_ATTEMPT/DP/OUTCOME records of the P4a segment that
>   attempts ordinal 0 (precedence complete > cap_abort >
>   incomplete > not_reached; a resume segment's not_reached
>   never overrides an earlier complete; covering-for-census is
>   established by the attempt record, never by the
>   completed-coverage interval). Exactly one segment may emit
>   `outcome=complete` for ordinal 0; a second is a partition
>   violation and aborts merge. `census_v0_subset_dp_count` is
>   the exact DP count the 200,000 cap guards at v=0: the exact
>   integer whenever the DP count was computed (status complete
>   or cap_abort — on cap_abort the exact count exceeding
>   200,000, reported, not censored at the cap; also on
>   incomplete if CENSUS_V0_DP was flushed), and the token `NA`
>   otherwise (status not_reached, or incomplete before the DP
>   count finished). `NA` is never written as 0 or −1, and no
>   arithmetic is done on it. Merge asserts: status in
>   {complete, cap_abort} ⇒ integer dp_count, with complete ⇒
>   dp_count ≤ 200,000 and cap_abort ⇒ dp_count > 200,000;
>   status=not_reached ⇒ dp_count=NA. Merged dp_count is the
>   integer from the covering segment's CENSUS_V0_DP if any,
>   else `NA`.
> - **R6 (hard-kill merge, scoped by lane class).**
>   *P1–P3 (M1c):* merge input is every PROGRESS line verbatim,
>   not only the last; merge asserts the PROGRESS block
>   intervals `[block_start, block_end_exclusive)` partition
>   `[segment_start_index, segment_end_exclusive)` contiguously
>   without overlap or gap, each block single-degree, `block_id`
>   consistent with `block_start`, `raw_next` nondecreasing with
>   final value equal to the RESULT `raw_next` (or, hard-killed,
>   to the last PROGRESS `raw_next`). A degree-segment tail
>   block's `block_end_exclusive` is read from its PROGRESS
>   line, never recomputed as `block_start + block_size`. The
>   last PROGRESS line alone defines the counted prefix for the
>   counted/uncounted record rule.
>   *P4 (C2):* there are no blocks and no `raw_next`; merge
>   input is every per-v PROGRESS line verbatim
>   (`lane/shard/segment_start/shard_local_ordinal/global_idx/
>   tested_segment/segment_end_exclusive/last_global_index`),
>   and a record is counted iff its `shard_local_ordinal` is in
>   `[segment_start, segment_end_exclusive)` of the last
>   PROGRESS (or RESULT). Census status on a hard-killed P4a
>   slot derives from the CENSUS_V0_ATTEMPT/DP/OUTCOME records
>   per R5, never from segment intervals.
>   *All lanes:* a slot with no RESULT merges from PROGRESS +
>   `log_partial_uncounted_*` derivation only; no RESULT field
>   is invented for it. No PROGRESS line = no completed prefix
>   = nothing counted.
> - **R7 (P3b always sign-sharded; spec judgement, F4).** P3b
>   dispatches as two sign shards (P3b-neg, P3b-pos, 153,433
>   assigned each), never unsharded; the P2P3 ~1,100 u/s
>   screen-rate trigger is deleted and no screen-rate
>   measurement gates dispatch. Aggregate P3b wall cap is
>   therefore 2×300s (per-slot cap unchanged, §4); denominators
>   unchanged (306,866 total); a P3b null requires both shards
>   complete at merge.
> - **R8 (`block_size=8192`; spec judgement, F4).** P1–P3 block
>   size is pinned `block_size=8192` as a header constant in
>   every P1–P3 header (lane specs' "e.g. 8,192 — judgement"
>   made exact); a block never mixes degrees, degree-segment
>   tail blocks are short with end read from PROGRESS (R6),
>   `tested_segment` counts only fully completed blocks, and a
>   mid-block interruption contributes 0 and is re-run on
>   resume. Changing 8192 after ratification is a new sign-off,
>   not an in-slot choice.

## Exact consequential text fixes outside §5 (apply with §5)

1. **§1 item 4** — replace
   "Segment-only ratification recorded in each header (§5).
   This is the one main-agent sign-off dispatch waits on."
   with
   "Ratification R1–R8 recorded in each header (§5: segment-only
   semantics R1–R6, P3b always-sharded R7, `block_size=8192`
   R8). This is the one main-agent sign-off dispatch waits on."
2. **§2 P3b bullet** — append "(Ratified as §5 R7.)" to the
   always-sign-sharded bullet; no other wording change (the
   2×300s aggregate is now stated in R7, caps per slot still
   §4).
3. **§4 block-size bullet** — append "(Ratified as §5 R8.)";
   the bullet's semantics are unchanged and now match R8
   verbatim in effect.
4. **§4 early-stop bullet** — replace "Early stop inside a
   slot: only `stop=two_e_types_candidate` (§6). Nothing else
   stops a slot early" with "Only voluntary early stop inside
   a slot: `stop=two_e_types_candidate` (§6). Nothing else
   stops a slot early voluntarily" (cap-abort / PARI-timeout /
   calibration-failure aborts in the same section are
   involuntary terminations, not early stops; review caps
   note). Rest of bullet unchanged.
5. **RESULT token** — replace
   `segment_only_ratification=R1_P4_C4,R2_P1P3_M1b_lane_base,R3_field_exhaustiveness_pins_bc,R4_dedup_stop_state,R5_census_merge,R6_hardkill_PROGRESS`
   with
   `ratification=R1_P4_C4_raising_owned_P3_identity,R2_P1P3_M1b_lane_base,R3_field_exhaustiveness_pins_bc_P4_tested_formulas,R4_dedup_stop_state,R5_census_unique_complete_NA_merged_dp,R6_hardkill_scoped_P1P3_blocks_P4_per_v,R7_P3b_always_sign_sharded_2x300s,R8_block_size_8192`.

## Not in R1–R8 (review F5, left for main, not drafted as ratified)

F5a (300s soft deadline-between-blocks vs external hard kill)
and F5b (independent verifier slot cap/priority/RESULT fields;
review suggests 300s, extra slot, preempts nothing) are
record/price decisions for the main agent; this draft does not
ratify either reading. Until F5 is recorded, §4's "300s hard
cap … deadline checked between blocks" wording stands as-is
and the verifier slot stays unpriced — dispatch-ready modulo
ratification (R1–R8) **and** F5 recording, per the review
verdict.

RESULT swarm117_t12_ratify_fixed fixes=F1_R6_scoped_P1P3_M1c_plus_P4_per_v_PROGRESS,F2_R5_unique_complete_NA_conditions_merged_dp_cap_asserts,F3_R1_raising_owned_P3_identity_R3_P4_tested_segment_end_formulas,F4_R7_always_shard_P3b_2x300s_R8_block_size8192 R2_R4_unchanged_substance consequential=sec1_item4,sec2_P3b_R7_ref,sec4_blocksize_R8_ref,sec4_voluntary_early_stop,RESULT_token applied=0 F5_left_for_main=verifier_slot_cap_soft_vs_hard_300s GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: R5/R6 exactness required re-reading M4/M1c/C2
  source blocks rather than trusting the review's summaries —
  the review correctly named the omissions but the NA
  conditions and P4 PROGRESS field list only exist verbatim in
  the minor-pins/corrections drafts.
- Guessed: nothing computational. Judgement calls, flagged:
  R8's "changing 8192 is a new sign-off" sentence (consequence
  of ratifying, not in sources) and keeping F5 out of R1–R8
  per the F1–F4 brief, recorded as an explicit open item
  instead of silently dropping it.
- Rule that would help: ratification items carry scope tags
  (P1–P3 / P4 / all) in their headings — R6's defect was a
  scope error, and the tag makes the next such error visible
  at a glance (review's rule, adopted in R6's clause labels).
