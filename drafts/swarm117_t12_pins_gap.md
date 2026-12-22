# swarm117 lane3 — t12 pins (a)–(c) exact amendments + closing-generator verdict

Date: 2026-12-21. HEAD `acb792a`. Grep/hash only; no execution,
Lean, GHA, or git by this lane; this file is the only write.
H2 OPEN; `delta_paid=0`, `closes=0`, GRH=1 throughout.
Sources: `drafts/swarm116_t12_minor_pins_draft.md`
(sha256 `811f0ce3…dc06`), `drafts/swarm116_t12_minor_pins_review.md`
§2 pins (a)–(c) (sha256 `bad59ab8…a0c3`),
`drafts/swarm116_t12_D0_recompute.md` (sha256 `891e35f4…b693b`),
P1/P2P3/P4 specs, exclusion fixes 2/4, corrections C4.
This note finishes the incomplete pins lane: it gives the exact
fold text for (a)–(c). It changes no space, count, cap, screen,
precedence, or denominator, and scores no divisor.

## 0. Closing generator: none exists in the artefacts; span is 5/7, gap 2

**No closing (span-raising) generator for t12 exists in any
artefact on disk, and the brief's "span gap (6/7)" premise is
rejected.** D0 recomputed from the pinned export
`drafts/t12_selmer_fast_v3.json`
(sha256 `b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01`,
re-hashed this lane, matches): orbit+D0 span = **5/7, gap 2**,
basis {D0,D3,D6,D7,D12}, annihilator basis
`w1=[0,0,0,0,1,0,0]`, `w2=[0,0,0,1,0,1,0]`, screen
`e(c)=(c[4], c[3]^c[5]) ≠ (0,0)`. The 6/7 was swarm110's
flagged-unverified brief transcription
(`swarm110_saturation_pricing.md:36,170,178`); no sixth-generator
`(u,v,coords)` record backs it.

Fresh grep this lane over `drafts/*.{md,log,py}` for t12 HIT /
raising records and 6/7 / 7/7 span claims: every hit is either
swarm110's flagged 6/7, swarm116's own rejection/discussion of
it (D0, gap_next, fold checklists, ledger specs, Planes spec),
or spec text for the un-run P1–P4 producer lanes. There is no
`HIT t=12` record, no t12 `raising_by_e` RESULT, no P1/P2/P3/P4
script or banked run log — only the three spec files
(`swarm116_t12_P1_script_spec.md`, `swarm116_t12_P2P3_spec.md`,
`swarm116_t12_P4_spec.md`). mumford_gap likewise has no banked
RESULT log at t12 (D0), so even its larger boxes are not on
record as searched.

Consequence, stated plainly: span-full at t12 needs **two**
verified raising hits of distinct nonzero `e` types
(`(1,0)`, `(0,1)`, `(1,1)` — any two distinct span F2²), not
one; a single hit would give 6/7, gap 1. Payoff ceiling is
unchanged: t12 cond2 already landed GRH-conditional, so closing
buys enlarged-Γ cond2 vacuity / S1b retirement only — not t12,
delta_class, Coleman, saturation 3-, or H2. Never quote t12
6/7 or gap-1.

## 1. Pin (a) — M1b lane base (exact amendment)

In the M1b block of `swarm116_t12_minor_pins_draft.md`, replace
the three coordinate sentences

```
segment_start_index=<global assigned index of this segment's
first candidate; 0 for a fresh run, else the --start-index /
previous last_index+1 it was launched with>,
```

```
legacy cumulative fields: tested = tested_prefix =
segment_end_exclusive (cumulative prefix length, valid only
under the merge partition assert below; never summed across
segments), last_index = segment_end_exclusive-1 (so
segment_start_index-1, possibly -1, if tested_segment=0), and
complete = 1 iff tested equals the lane assigned count.
```

```
Merge sums segment counters only over segments partitioning
[0, tested) without overlap or gap (a prefix claim) resp.
[0, assigned) for a lane-complete claim;
```

with, respectively:

```
segment_start_index=<global assigned index of this segment's
first candidate; lane_base for a fresh run, else the
--start-index / previous last_index+1 it was launched with>,
lane_base=<global assigned index of this lane's first
candidate: 0 for P1/P2/P3a/P3b-neg, 153433 for P3b-pos>,
```

```
legacy cumulative fields: tested = tested_prefix_count =
segment_end_exclusive - lane_base (cumulative completed count
from the lane start, valid only under the merge partition
assert below; never summed across segments; if a tested_prefix
field is emitted it is the end-exclusive global index and
equals segment_end_exclusive, never the count),
last_index = segment_end_exclusive-1 (global; so
segment_start_index-1 if tested_segment=0 — that is -1 only
for a fresh lane_base=0 lane, and 153432 for a fresh empty
P3b-pos segment), and complete = 1 iff
segment_end_exclusive = lane_base + lane assigned count
(equivalently tested = lane assigned count).
```

```
Merge sums segment counters only over segments partitioning
[lane_base, segment_end_exclusive) of the last segment
without overlap or gap (a prefix claim) resp.
[lane_base, lane_base + assigned) for a lane-complete claim;
```

Lane constants (asserted in each header, generator-printed,
not copied): P1 `lane_base=0, assigned=176904`, end-exclusive
176904; P2 `0, 45900`, 45900; P3a `0, 71524`, 71524; P3b-neg
`0, 153433`, 153433; P3b-pos `153433, 153433`, 306866
(last global index 306865). Worked check, fresh complete
P3b-pos segment: `segment_start_index=153433`,
`segment_end_exclusive=306866`, `tested_segment=153433`,
`tested=306866-153433=153433=assigned`, `complete=1`,
merge partition `[153433, 306866)`. Under the unamended text
`complete` fired at `tested=153433` read as an end-exclusive
index — i.e. at segment start — and never at shard end; that
is the bug this pin closes. `raw_next` (M1a) is unaffected:
lane-local raw ordinal, +153433 never applies to it. M1c's
PROGRESS partition interval was already global and needs no
change.

## 2. Pin (b) — M1b non-segment field list completed (exact amendment)

In the same M1b block, replace

```
The only non-segment fields
are identifiers/constants (lane, sha256, GRH, delta_paid,
closes, calib_recovered/calib_ok, block_size, stop) and the
```

with

```
The only non-segment fields
are identifiers/constants (lane, lane_base, sha256, GRH,
delta_paid, closes, calib_recovered, block_size, stop), the
segment-boundary fields (segment_start_index,
segment_end_exclusive, counters_scope=segment), raw_next
(M1a final value: lane-global raw cursor, never summed across
segments), log_asserts_ok (fix 2; =1 in any emitted RESULT,
since an assert failure aborts before RESULT), and the
```

`calib_ok` is deleted from the P1–P3 list (it is P4's field;
P1 §2.7 / P2P3 §1.7 emit `calib_recovered`) so the
exhaustiveness grep is exact rather than either/or. With this,
M1c's final-`raw_next` tie to RESULT and fix 2's
`log_asserts_ok` no longer violate M1b's own closing sentence
("No other cumulative counter may be emitted" — neither field
is a counter, and both are now named).

## 3. Pin (c) — M3 non-segment field list completed (exact amendment)

In the M3 replacement block, replace

```
two legacy/derived fields pinned next (last_global_index,
segment_reached_shard_end / complete_shard). No other
cumulative counter may be emitted, and no field outside the
segment list above plus this non-segment list may appear in
a P4 segment RESULT.
```

with

```
two legacy/derived fields pinned next (last_global_index,
segment_reached_shard_end / complete_shard); log_asserts_ok
(fix 2; =1 in any emitted RESULT); and, present iff
stop=cap_abort and absent otherwise, the cap-abort report
fields for the single aborted v of this segment (P4 spec
section 2.4 / fix 4): abort_global_idx=<global v index of the
aborted v>, abort_n_distinct=<n_distinct of -f12 at that v>,
abort_factor_degrees=<factor degrees of -f12 at that v, in
the factorisation's deterministic order>,
abort_subset_dp_count=<exact qualifying-subset DP count for
that v, > census_v0_cap=200000 by the cap rule>. The aborted
v is in no counter: not in tested_segment, factorisations,
or any bucket. No other cumulative counter may be emitted,
and no field outside the segment list above plus this
non-segment list may appear in a P4 segment RESULT.
```

Naming note: fix 4 / P4 §2.4 mandated the abort report
(global index, `n_distinct`, factor degrees) without naming
the RESULT fields; the four `abort_*` names above are the pin,
including the DP count so the cap-abort is checkable from the
RESULT alone (for v=0 it must equal the `CENSUS_V0_DP`
`census_v0_subset_dp_count` of M4). At most one aborted v per
segment exists because the shard aborts at that v, so no
list-of-aborts field is needed; a resume segment that aborts
again reports its own `abort_*` fields under its own RESULT.

## 4. Fold map, grep gates, dispatch condition

| Pin | Folds into | Replaces |
|---|---|---|
| (a) | M1b block in corrections C2; P1 §2.7 / P2P3 §1.7 RESULT lists; every P1–P3 header | segment_start / legacy-fields / merge-partition sentences (§1 above) |
| (b) | M1b block; P1–P3 headers | "only non-segment fields" sentence (§2) |
| (c) | M3 block in corrections C4; P4 header | closing sentences of the non-segment list (§3) |

Grep gates after the fold (normative artefacts: table, lane
specs/headers/scripts; fix/correction/review/pin notes quoting
old→new excluded by stated scope): `lane_base` present in every
P1–P3 header with the §1 constants; no `partitioning [0,`
survives in a P1–P3 merge sentence; `calib_ok` absent from
P1–P3 RESULT lists, present only in P4's; `log_asserts_ok`
admitted in both M1b and M3 lists; `abort_global_idx` /
`abort_n_distinct` / `abort_factor_degrees` /
`abort_subset_dp_count` each present exactly in the M3 list
and the P4 header. Any miss = fold incomplete, abort before
dispatch. (One adjacent exact replacement from the same
review, outside (a)–(c): M5's "the negated polynomial" →
"the coefficient-negated tuple (`y^8+y^4−1`)" — leading
coefficient stays 1, it is not −Φ24; no count depends on it.)

Dispatch condition, now met in text: C0–C8 + M1–M5 + pins
(a)–(c) folded, subject only to the already-named main-agent
segment-only ratification (C4, covering M1b's P1–P3 mirror).
Nothing else moves: precedence, epistemic split, side bucket
never banks, caps frozen incl. 200,000 subset cap and 300s
lane caps, screen `e=(c4,c3xor_c5)`, `delta_paid=0`,
`closes=0`, GRH=1, span 5/7 gap 2. No script was written or
run by this lane; the P-lanes remain spec-only until dispatched.

RESULT swarm117_t12_pins_gap span=5/7 gap=2 closing_generator_in_artefacts=none sixth_record=missing_6over7_rejected hits_needed=2_distinct_e_types screen=e=(c4,c3xor_c5) export_sha256=b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01 pin_a=lane_base_P3bpos153433_tested_eq_end_minus_base_complete_iff_end_eq_base_plus_assigned_merge_partition_base_anchored pin_b=M1b_nonsegment_list_plus_segment_boundary_raw_next_log_asserts_ok_calib_ok_deleted pin_c=M3_nonsegment_list_plus_log_asserts_ok_abort_global_idx_abort_n_distinct_abort_factor_degrees_abort_subset_dp_count_iff_stop_cap_abort dispatchable_after_C0_C8_M1_M5_pins_abc_and_segment_only_ratification=1 GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: the brief still carried the rejected "6/7" span
  premise three artefacts after D0 killed it (gap_next →
  D0 → fold checklists), so the verdict had to be re-derived
  and re-grepped rather than cited; and fix 4 / P4 §2.4
  mandated abort reporting without naming fields, so pin (c)
  had to coin the `abort_*` names instead of transcribing.
- Guessed: nothing computational. The `abort_*` field names
  and `abort_subset_dp_count` are new pins (any deterministic
  names work, but one set must be pinned before the P4 header
  is written); lane constants are transcribed from P1/P2P3
  spec RESULTs and pinned as generator-printed header asserts,
  not recomputed here.
- Rule that would help: briefs quote span fractions only with
  producing script + basis + `w` + export sha256 (fourth
  recurrence — the 6/7 error survived into this lane's brief);
  every mandated report field is named in the mandating
  artefact, and every index/counter definition states its
  lane base and coordinate system in the same sentence.
