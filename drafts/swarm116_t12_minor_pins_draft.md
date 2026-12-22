# swarm116 t12 minor pins — exact amendments (draft, fold-ready)

Date: 2026-12-21. Light read-only audit except this note: no
execution, git, Lean, GHA, or CAS. H2 OPEN; `delta_paid=0`,
`closes=0`, GRH labels whole, span 5/7. Source:
`swarm116_t12_corrections_review.md` verdict
PASS-WITH-MINOR-CORRECTIONS — the four minor pins (C2, C3, C4,
C6) plus the confirmed Φ24 shard label (§2 of the review).
This note gives the exact amendment text for each, ready to
fold with C0–C8 into the table / fixes / lane specs / headers.
Nothing here changes spaces, counts, caps, screen, precedence,
or scores a divisor. Segment-only ratification (C4) remains
the main-agent sign-off already named in the corrections note;
these pins assume it and extend the same semantics to P1–P3
resume (M1b), which is the review's requested treatment, not a
new fork.

## M1 — C2 pins: `raw_next` coordinates + P1–P3 resume scope

### M1a. `raw_next` is lane-global raw position

In the C2 PROGRESS/`block_id` block, replace the PROGRESS line
field

```
    raw_next=<raw cursor: next raw tuple position in segment>
```

with

```
    raw_next=<lane-global raw ordinal of next raw tuple>
```

and append immediately after the PROGRESS line definition:

```
RAW_NEXT COORDINATES (pinned): raw_next is the 0-based ordinal,
in THIS LANE's full raw enumeration, of the next raw tuple to
be examined after the completed block — i.e. the count of raw
tuples already passed in this lane, SKIPPED tuples included,
assigned-candidate indices NOT used. It is lane-global, never
segment-local and never degree-local: raw_next = (raw tuples
in all preceding degree/profile segments of this lane) +
(within-segment raw position of the next tuple). Lane tokens
are as above, so P3b-neg and P3b-pos each count within their
own sign-shard raw enumeration (raw total 156,250 each; the
+153,433 offset applies to assigned global_index only, never
to raw_next). A fresh lane starts at raw_next=0; a resumed
segment's first PROGRESS raw_next counts from the lane start,
not from the resume point, so raw_next is comparable across
segments of the same lane. At lane completion raw_next equals
the lane raw total. The header tabulates, for each calibration
object in the lane's raw space, its lane-global raw ordinal
(derived from the enumeration definition, printed by the
generator self-test, not copied from a prior note): the object
has been passed by the completed prefix iff
raw_next > raw_ordinal(object). RESULT also carries the final
raw_next of the segment (same coordinates).
```

Consequential wording fix in C5's skip encounter assert:
replace "if raw_next (fix 2 PROGRESS) has passed the object's
raw tuple in its segment" with "if raw_next (fix 2 PROGRESS /
RESULT) > raw_ordinal(object) in that lane's raw enumeration
(M1a coordinates)". This is the dependency the review flagged:
without M1a the C5 skip asserts are undecidable on a partial
prefix.

### M1b. P1–P3 resume RESULT counters are segment-only

Append to the C2 block (and to every P1/P2/P3 header; add the
new fields to the P1 spec §2 item 7 and P2P3 spec §1 item 7
RESULT lists):

```
P1-P3 RESUME RESULT SCOPE (pinned, mirrors P4 fix 4): a
resumed run is a SEGMENT of the lane. RESULT carries
segment_start_index=<global assigned index of this segment's
first candidate; 0 for a fresh run, else the --start-index /
previous last_index+1 it was launched with>,
segment_end_exclusive=<tested_prefix_end_exclusive of the
last PROGRESS, or segment_start_index if no block completed>,
tested_segment=segment_end_exclusive-segment_start_index, and
counters_scope=segment. EVERY counter in the RESULT covers
exactly the completed blocks of THIS segment
[segment_start_index, segment_end_exclusive): tested_segment,
skips (with breakdown; P2/P3), screen_survivors,
exact_norm_pass, exact_divisors, in_span, raising_by_e (per
type), reject_w_zero, reject_norm_zero, reject_nonsquarefree,
reconstruct_empty, w_zero_squarefree, w_zero_nonsquarefree,
w_zero_in_span, w_zero_raising_by_e (per type),
w_zero_outside_ambient, outside_ambient, side_raising_present
(segment flag; merged is the OR over segments), and all
log_partial_uncounted_* fields. The only non-segment fields
are identifiers/constants (lane, sha256, GRH, delta_paid,
closes, calib_recovered/calib_ok, block_size, stop) and the
legacy cumulative fields: tested = tested_prefix =
segment_end_exclusive (cumulative prefix length, valid only
under the merge partition assert below; never summed across
segments), last_index = segment_end_exclusive-1 (so
segment_start_index-1, possibly -1, if tested_segment=0), and
complete = 1 iff tested equals the lane assigned count.
Banked raising types carried into a resume for the
two-distinct-e stop condition are stop state, not counters:
they never re-enter this segment's raising_by_e. No other
cumulative counter may be emitted. Merge sums segment
counters only over segments partitioning [0, tested) without
overlap or gap (a prefix claim) resp. [0, assigned) for a
lane-complete claim; a segment whose segment_start_index does
not continue the previous segment's segment_end_exclusive
blocks the prefix claim until the gap/overlap is resolved.
```

### M1c. Merge retains every PROGRESS line

Append to the C2 hard-kill paragraph:

```
MERGE RETAINS ALL PROGRESS LINES: merge input for a P1-P3
segment is every PROGRESS line in the log, verbatim, not only
the last. Merge asserts the PROGRESS block intervals
[block_start, block_end_exclusive) partition
[segment_start_index, segment_end_exclusive) contiguously
without overlap or gap, each block single-degree, block_id
consistent with block_start, raw_next nondecreasing and final
raw_next equal to the RESULT raw_next (or, hard-killed, to
the last PROGRESS raw_next). A degree-segment tail block's
block_end_exclusive is read from its PROGRESS line, never
recomputed as block_start+block_size (tail blocks are short).
The last PROGRESS line alone still defines the counted
prefix for the counted/uncounted record rule.
```

## M2 — C3 pin: three missing `_occ` occurrences

Append to the C3 exact occurrence list (the claim "every
existing occurrence" then holds over the normative artefacts):

- P4 spec §2.3 (divisor enumeration, normative): "counted
  analytically as `∏(exp_i+1) − 2^{n_distinct}` per v
  (`reject_nonsquarefree`)" → "(`reject_nonsquarefree_analytic_occ`)".
- Table friction footer, first bullet: "P4
  `reject_nonsquarefree` analytic vs P1–P3 exact-stage" →
  "P4 `reject_nonsquarefree_analytic_occ` analytic vs P1–P3
  exact-stage `reject_nonsquarefree`" (non-normative, renamed
  so the banned-name grep is clean).
- Table friction footer, second bullet:
  "`reject_c0_zero_analytic` via the existing subset DP" →
  "`reject_c0_zero_analytic_occ` via the existing subset DP".

Grep gate after the fold (normative artefacts only — table,
P4 spec, lane headers/scripts; fix/correction/review notes
quoting old→new are excluded by scope, stated in the header):
`reject_c0_zero_analytic` not followed by `_occ` has zero
hits; `reject_nonsquarefree` hits occur only in P1–P3
exact-stage contexts (table §1 E5 P1–P3 clause, §3.2 step 4,
§4 exact-stage identity; P1/P2P3 specs), each retained
unchanged. Any other hit = fold incomplete, abort before
dispatch.

## M3 — C4 pin: non-segment field list completed

In the C4 SEGMENT-ONLY SCOPE block, replace

```
log_partial_uncounted_* fields. The only non-segment fields
are identifiers/constants (shard, shard_size, segment_start,
sha256, GRH, delta_paid, closes, calib_ok) and the two
legacy/derived fields pinned next. No other cumulative
counter may be emitted.
```

with

```
log_partial_uncounted_* fields. The only non-segment fields
are: identifiers/constants (shard, shard_size, segment_start
[legacy alias start = segment_start], counters_scope=segment,
census_v0_cap=200000, sha256, GRH, delta_paid, closes,
calib_ok); the segment-boundary/legacy fields tested
(= segment_start + tested_segment, cumulative prefix length,
fix 4; never summed across segments), segment_end_exclusive
(= segment_start + tested_segment), stop (termination reason
for THIS segment, e.g. none / two_e_types_candidate /
timeout / cap_abort; a reason token, not a counter); and the
two legacy/derived fields pinned next (last_global_index,
segment_reached_shard_end / complete_shard). No other
cumulative counter may be emitted, and no field outside the
segment list above plus this non-segment list may appear in
a P4 segment RESULT.
```

The closing sentence makes the exhaustiveness claim
grep-checkable against the emitted RESULT field set, which is
what the review's grep falsified.

## M4 — C6 pins: cap-abort covering record + dp-count NA

Replace the C6 MERGE PINNING block wholesale with:

```
MERGE PINNING: census_v0_status is a PER-SEGMENT field, and
covering-for-census is established by an explicit attempt
record, never by the completed-coverage interval (a cap abort
at v=0 does not complete v=0, so segment_end_exclusive can be
0 and segment_start <= 0 < segment_end_exclusive fails
exactly in the case it must detect). The P4a segment that
attempts shard-local ordinal 0 (global idx 0, v=0) flushes,
in order: (i) CENSUS_V0_ATTEMPT shard=0
segment_start=<s> attempted_ordinal=0 global_idx=0
outcome=pending, immediately before the v=0 subset DP count;
(ii) CENSUS_V0_DP shard=0 segment_start=<s>
attempted_ordinal=0 census_v0_subset_dp_count=<exact DP
count> census_v0_cap=200000, as soon as the DP count is
known, before subset generation; (iii) CENSUS_V0_OUTCOME
shard=0 segment_start=<s> attempted_ordinal=0
outcome=complete|cap_abort, when v=0 completes resp. the cap
aborts it. Per-segment census_v0_status := complete iff this
segment emitted outcome=complete; cap_abort iff outcome=
cap_abort; incomplete iff CENSUS_V0_ATTEMPT was emitted with
no outcome (hard kill / timeout during v=0; on a hard-killed
slot merge derives this from the log, no RESULT expected);
not_reached iff this segment emitted no CENSUS_V0_ATTEMPT.
Merged census status is derived at merge from these records
across segments, never from the last segment and never from
segment intervals: merged = complete iff SOME segment emitted
outcome=complete; else cap_abort iff some segment emitted
outcome=cap_abort; else incomplete iff some segment attempted
without outcome; else not_reached. A resume segment
(start>0) reporting not_reached never overrides an earlier
segment's complete/cap_abort. Exactly one segment may emit
outcome=complete for ordinal 0; a second is a partition
violation, abort merge. (Completed coverage
segment_start <= 0 < segment_end_exclusive remains the right
test for ordinary v coverage; it is simply not the census
test.)
census_v0_subset_dp_count := the P4 spec section 2.4
qualifying-subset DP count for v=0 — the DP count, by
degree over the distinct monic-normalised factors of
-f12, of squarefree subsets with 1<=deg<=11 and c0!=0 —
i.e. exactly the count the 200,000 per-v subset cap guards
for that v. Value pin: the exact integer whenever the DP
count was computed (status complete or cap_abort — on
cap_abort it is the exact count exceeding 200,000, reported,
not censored at the cap; also on incomplete if CENSUS_V0_DP
was flushed), and the token NA otherwise (status not_reached,
or incomplete before the DP count finished). NA is never
written as 0 or -1, and no arithmetic is done on it. Merge
asserts: status in {complete, cap_abort} implies integer
dp_count, with cap_abort implying dp_count > 200000 and
complete implying dp_count <= 200000; status=not_reached
implies dp_count=NA. Merged
dp_count is the integer from the covering segment's
CENSUS_V0_DP if any, else NA.
```

Note the bound assert is free: complete ⇒ DP count ≤ cap and
cap_abort ⇒ DP count > cap are the cap rule itself, now
checkable from the records. The restricted
unconditional-direction assert in C6 stands unchanged.

## M5 — Φ24 shard label resolved: P3b-pos (review §2)

Φ24 = `y^8−y^4+1`, tuple `(1,0,0,0,−1,0,0,0)`, `c0=+1`, lies
in P3b-pos (global 153,433–306,865) under the P2P3 §3
enumeration (`c0<0` half first). Exact replacements:

- P2P3 spec §3, calibration paragraph: "Φ24 (m=8) is P1∩P2 —
  P3b-neg must skip it, counted in `skip_both`" → "Φ24 (m=8,
  `c0=+1`) is P1∩P2 — **P3b-pos** must skip it, counted in
  `skip_both` of the pos shard; P3b-neg never encounters Φ24
  (its corresponding raw tuple is the negated polynomial, a
  different object, skip-counted in the neg shard's own
  `skip_both` total)".
- P2P3 spec §4 item 4: "Φ24-skip (P2, P3b-neg) / Φ7-skip
  (P3a) assertions" → "Φ24-skip (P2, P3b-pos) / Φ7-skip
  (P3a) assertions".
- Corrections C5 truth table, P3b bullet: replace "counted in
  skip_both of the single sign shard containing its raw
  tuple" with "counted in skip_both of P3b-pos (its raw tuple
  has c0=+1; P3b-neg neither tests nor skip-counts Φ24)", and
  delete the "[Label check before dispatch: …]" bracket
  wholesale — resolved, not a dispatch-time check.
- Corrections C5 encounter assert: "P3b skip_both, containing
  shard, for Phi24" → "P3b-pos skip_both for Phi24 (assert
  fires only in the P3b-pos lane; the P3b-neg header asserts
  no Φ24 encounter)".
- Corrections C8 gate checklist: "P3b Phi24 skip_both
  containing shard" → "P3b-pos Phi24 skip_both".
- The fixes review's "P3b-neg" label (fix 5) is superseded by
  this resolution; historical review notes are not edited,
  the fold artefacts above are.

Counts unchanged: exactly one `skip_both` for Φ24, in exactly
one shard; per-shard skips stay 2,817 = 2,089/630/98 by
negation symmetry. No denominator, cap, or null wording moves.

### M5a. C5 wording nit (same review paragraph)

In C5's P4 encounter assert, replace "Exactly one counted
record per named divisor per covering segment" with "Exactly
one counted record attributable to that v per named divisor
per covering segment (in the DUPLICATE case the earlier
first-occurrence DIVISOR in the same segment is a separate
counted record, attributable to the earlier v)".

## Apply map / dispatch condition

| Pin | Folds into | Replaces/appends |
|---|---|---|
| M1a | corrections C2 block; C5 assert wording; every P1–P3 header | `raw_next` field gloss; append coordinates block |
| M1b | corrections C2 block; P1 §2.7 / P2P3 §1.7 RESULT lists; headers | append resume-scope block; add segment fields |
| M1c | corrections C2 hard-kill paragraph; merge header | append retain-all-PROGRESS block |
| M2 | corrections C3 list; P4 spec §2.3; table friction footer | append 3 occurrences + grep gate |
| M3 | corrections C4 scope block | replace non-segment sentence |
| M4 | corrections C6 merge-pinning block; P4a header + merge | replace block wholesale |
| M5/M5a | P2P3 §§3/4; corrections C5/C8 | exact string replacements above |

With C0–C8 + M1–M5 folded, the review's
`dispatchable_after_corrected_fold=1` condition is met subject
only to the already-named main-agent segment-only
ratification (C4, now also covering M1b's P1–P3 mirror).
Everything else stands: precedence, epistemic split, side
bucket never banks, caps frozen incl. 200,000 subset cap,
screen, `delta_paid=0`, `closes=0`, GRH=1, span 5/7. No
script was written or run by this note.

RESULT swarm116_t12_minor_pins_draft source=swarm116_t12_corrections_review M1_C2=raw_next_lane_global_raw_ordinal_P1P3_resume_segment_only_retain_all_PROGRESS M2_C3=3_occurrences_added_P4spec2.3_table_friction_x2_grep_gate M3_C4=nonsegment_list_completed_tested_segment_end_counters_scope_census_cap_stop M4_C6=census_attempt_dp_outcome_records_covering_dp_NA_pinned M5_Phi24=P3b_pos_exact_replacements_counts_unchanged M5a_C5_wording=attributable_to_that_v dispatchable_after_C0_C8_plus_M1_M5_and_segment_only_ratification=1 GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: M1b/M4 are small designs, not transcriptions —
  choosing segment-only (vs cumulative) for P1–P3 resume to
  mirror C4, and the three-line census attempt/DP/outcome
  record so hard-kill, cap-abort, and not-reached are each
  decidable from the log alone. Both choices are forced by
  consistency with C4/C6 but still had to be made explicitly.
- Guessed: nothing computational. Calibration raw ordinals
  (M1a) deliberately not computed here — pinned as
  header-tabulated, generator-self-test-printed values, since
  no execution was authorised and a copied number is exactly
  the Φ24 failure mode.
- Rule that would help: every counter/field definition ships
  with its coordinate system and its resume scope in the same
  sentence (raw_next and P1–P3 RESULT both lacked one of the
  two); and any status derived at merge names the log record
  it is derived from, never an interval that the failure case
  itself breaks — eleventh recurrence of exclusion/calibration
  provenance friction in the t12 lanes.
