# swarm117 lane15 — t12 P1–P4 two-hit dispatch spec (order/caps/acceptance)

Date: 2026-12-21; fold applied 2026-12-22 (swarm125: R1–R8
replacement + R9/R10 + H1/H2 + nits D, §1/§2/§4/§6 + RESULT
token; **unsigned — main signature + E1/E2 acceptance still
owed, E1 wrapper not yet built; not dispatched**). Spec only: no dispatch, execution, Lean, GHA, or
git by this lane; this file is the only write. H2 OPEN;
`delta_paid=0`, `closes=0`, GRH=1 throughout. Sources:
`drafts/swarm117_t12_pins_gap.md` (sha256 `b3b79315…a68`),
`drafts/swarm116_t12_Planes_spec.md`,
`drafts/swarm116_t12_P1_script_spec.md` (`ce981e4b…49d`),
`drafts/swarm116_t12_P2P3_spec.md` (`0137101e…fd`),
`drafts/swarm116_t12_P4_spec.md` (`71a35c35…f14`),
`drafts/swarm116_t12_exclusion_table.md` (`284e46b8…492`),
`drafts/swarm116_t12_fixes_corrections.md` C0–C8 (`591f22da…a9`),
minor-pins draft/review M1–M5 + pins (a)–(c).

## 0. State being dispatched against (never re-derive in a header)

Span **5/7, gap 2** (not 6/7 — rejected, no sixth-generator
record exists). Basis {D0,D3,D6,D7,D12} in the pinned export
`drafts/t12_selmer_fast_v3.json`, sha256
`b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01`,
kerDim=kerDimUpper=7, isoUsed=0, certifyResult=0 (GRH=1),
omittedModelBadPrimes=[]. Screen `e(c)=(c[4], c[3]^c[5])`;
raising iff `e(c)≠(0,0)`, types `(1,0),(0,1),(1,1)`.
**Two-hit rule:** span-full needs two verified raising hits of
distinct nonzero `e` types; one type ⇒ 6/7, gap 1. No lane stops
at the first hit or first type. Payoff ceiling: enlarged-Γ cond2
vacuity / S1b retirement only (t12 cond2 already landed
GRH-conditional); not t12, delta_class, Coleman, saturation
3-, or H2. Priority below t17/t18 gap-1 hunts.

## 1. Pre-dispatch gate (all items, before any producer slot)

Dispatch is permitted iff every item below holds for the lane
being dispatched. Any miss ⇒ no dispatch of that lane; the miss
is reported, not worked around in-slot.

1. **Fold complete:** C0–C8 + M1–M5 + pins (a)–(c) folded into
   the exclusion table, lane specs, and the script header
   (verbatim or by pinned section reference), incl. the M5
   wording nit ("the coefficient-negated tuple
   (`y^8+y^4−1`)", not "the negated polynomial") and Φ24
   written as **P3b-pos** everywhere (c0=+1; resolved, not owed).
2. **C8 checklist in header**, each applicable item marked
   present: [gate 0] `qr_mask(0,p)` screen-zero assert
   (P1–P3); [fix 1] null templates branching on
   `outside_total`, combined-null scope, upgrade qualifier,
   P4 shard/segment template; [fix 2] flush-per-record,
   PROGRESS/`block_id` pinning, counted/uncounted partial-block
   rule, dedup keys, log-count asserts incl.
   DIVISOR/HIT/DUPLICATE, `log_partial_uncounted_*` + hard-kill
   merge derivation; [fix 3] analytic `_occ` renames, old P4
   names absent; [fix 4] P4 segment-only semantics (§5 R1);
   [fix 5] calibration truth table + encounter asserts;
   [fix 6] v=0 census conditions + merge derivation;
   [fix 7] additivity caveat + merge status counts;
   [fix 8] record fields (SIDE_RAMIFIED `v_coeffs` AND `v_mod`
   + segment identity, LOG_NORM_ZERO, LOG_REJECT,
   DIVISOR/HIT/DUPLICATE, owner predicate
   {P1,P2,P3a,P3b,P4_new}, E1 complement limits);
   [base] §§3.1–3.3 side scoring + split counters + partition
   asserts, LOG_NORM_ZERO logging mandatory in P1–P3.
3. **Grep gates pass** (normative artefacts only: table, lane
   specs/headers/scripts; fix/review/pin notes quoting old→new
   excluded by stated scope): `lane_base` in every P1–P3 header
   with §3 constants; no `partitioning [0,` in a P1–P3 merge
   sentence; `calib_ok` absent from P1–P3 RESULT lists, present
   only in P4's (`calib_recovered` is P1–P3's field);
   `log_asserts_ok` admitted in both M1b and M3 lists;
   `abort_global_idx`/`abort_n_distinct`/`abort_factor_degrees`/
   `abort_subset_dp_count` each exactly in the M3 list + P4
   header; `reject_c0_zero_analytic` not followed by `_occ` has
   zero hits; `reject_nonsquarefree` only in P1–P3 exact-stage
   contexts (P4's is `reject_nonsquarefree_analytic_occ`).
4. **Ratification R1–R10 recorded in each header (§5:
   segment-only semantics R1–R6, P3b always-sharded R7,
   `block_size=8192` R8, 300s start-deadline + 450s backstop
   R9, verifier extra slot R10). This is the one main-agent
   sign-off dispatch waits on.**
5. **Not dispatch gates** (given item 2 [base]): the
   torsion/ramified ruling. It gates only quoting a span number
   or an unqualified null (§6). Side-bucket records are
   side-scored and logged either way; they never bank toward
   span, the two-hit stop, or any kill.

## 2. Dispatch order (exact priority queue)

Allocate producer slots strictly in this order as slots free;
lanes are pairwise disjoint (P1>P2>P3 by profile predicate; P4
v-space, dedup by exact `u` at merge), so any prefix of the
queue may run concurrently and no lane waits on another's
result except through the stop rules in §6.

| # | slot | cell | assigned | raw / skips |
|---|---|---|---|---|
| 1 | P1 | ternary deg 6–11 | 176,904 | raw=assigned, skips 0 |
| 2 | P2 | sparse deg 5–11 excl. P1 (tri 12,364 + quad 33,536) | 45,900 | raw 47,320, skips 1,420 (180+1,240) |
| 3 | P3a | dense box-2 deg 6–7 excl. P1∪P2 (11,394+60,130) | 71,524 | raw 75,000, skips 3,476 (1,700/1,532/244) |
| 4 | P3b-neg | dense box-2 deg 8 excl. P1∪P2, c0<0 | 153,433 | raw 156,250, skips 2,817 (2,089/630/98) |
| 5 | P3b-pos | same, c0>0 (Φ24 skip_both lives here) | 153,433 | raw 156,250, skips 2,817 (2,089/630/98) |
| 6 | P4a | canonical v, global idx ≡0 mod 4 | 240 v | of 959 (sparse 646 + cubic 313) |
| 7 | P4b | idx ≡1 mod 4 (owns v=1, idx 1) | 240 v | |
| 8 | P4c | idx ≡2 mod 4 | 240 v | |
| 9 | P4d | idx ≡3 mod 4 | 239 v | |

Decisions pinned by this spec (no in-slot discretion):

- **P3b is always sign-sharded** (slots 4–5), never unsharded.
  The P2P3 rate trigger (~1,100 u/s from P3a) is thereby not
  needed and no screen-rate measurement gates dispatch (Ratified as §5 R7.); cost is
  one extra slot, caps per slot unchanged (§4). P3b null
  requires both shards complete at merge.
- P1+P2 head the queue (cheapest, crack19/20 machinery,
  P1 calibrations in-space); P3a next; P4a–d last in queue
  order but start immediately if slots are free — "after
  P1+P2" is a priority statement, not a barrier.
- **No P5** (dense box-2 deg 9) in this dispatch. P5 pricing
  is a main-agent call after the §6 outcome matrix, using
  measured rates; dense deg 9–11, box >2, and sparse beyond P2
  ranges stay unsearched and are never implied absent.
- A HIT candidate in any lane spawns an independent verifier
  slot immediately (not importing the producer coords path;
  t18 deg-15 precedent) **without pausing the queue**, unless
  §6's two-verified-types stop has fired. (R10: extra slot,
  peak 10, hard 300s, preempts nothing, dedup by exact `u`
  before spawn; no spawn once the two-verified-types stop has
  fired.)

## 3. Lane constants (generator-printed header asserts, not copied)

| lane | lane_base | assigned | end-exclusive | last global idx |
|---|---|---|---|---|
| P1 | 0 | 176,904 | 176,904 | 176,903 |
| P2 | 0 | 45,900 | 45,900 | 45,899 |
| P3a | 0 | 71,524 | 71,524 | 71,523 |
| P3b-neg | 0 | 153,433 | 153,433 | 153,432 |
| P3b-pos | 153,433 | 153,433 | 306,866 | 306,865 |

P4 shards: shard_size 240/240/240/239, shard-local ordinals
0-based; every shard generates the full 959 list and asserts
count/histogram (deg 0–3: 11/68/108/308; deg 4–11: 58 each)
before filtering. Enumeration orders are exactly as spec'd per
lane (P1 lexicographic c0-first, crack19 row order rejected;
P2 trinomials then quadrinomials, m/k/(l)/coeffs ascending;
P3 lexicographic over (−2,−1,0,1,2), c0≠0, profile-predicate
skips — never a `terms≤4` shortcut, `retained_binomials=2`
per m asserted; P4 sort `(deg v, low→high tuple)`, v=0 as
`(0,)`). Screen primes P1–P3:
`[101,103,107,109,113,127,131,137,139,149]`, unchanged.

## 4. Caps (frozen; no raise authorised by this spec)

- **300s start-deadline cap per slot (R9; external backstop
  kill at 450s, occupancy only)** (each of slots 1–9; P3b per sign
  shard, P4 per shard). Deadline checked between blocks
  (P1–P3) / between v (P4, v atomic, flushed PROGRESS per
  completed v).
- P1–P3 block size pinned `block_size=8192` (header constant;
  a block never mixes degrees; degree-segment tail blocks are
  short and their end is read from PROGRESS, never recomputed).
  (Ratified as §5 R8.)
  `tested_segment` counts only fully completed blocks; a
  mid-block interruption contributes 0 and is re-run on resume.
- `pari_sqrt` subprocess timeout **120s** stays (P1–P3, exact-
  norm passers only). A PARI timeout aborts the segment as
  incomplete with the last completed prefix — never as null.
- P4 subset cap **`census_v0_cap=200000`** qualifying subsets
  per v (DP-counted before generation; generated count asserted
  equal to DP count). Exceeding it aborts the segment at that v
  (`stop=cap_abort`, pin (c) `abort_*` fields emitted); the
  aborted v is in no counter. Never truncate and call v tested.
- **Timeout/crash/cap-abort kills nothing.** The segment reports
  its exact tested prefix; the suffix is unsearched, not absent.
  There is **no auto-resume and no auto-retry**: an incomplete
  segment returns to the main agent, and a resume segment
  (`--start-index` / `--start`, continuing exactly at the
  previous `segment_end_exclusive`) is a fresh slot allocation
  at the same 300s cap, merged under §5. A calibration failure
  invalidates the segment (no kill, no null) and likewise
  returns to main — it is not retried in-slot.
- Only voluntary early stop inside a slot:
  `stop=two_e_types_candidate` (§6). Nothing else stops a slot
  early voluntarily — in particular not a first hit, not a
  side-bucket raising record, not `outside_ambient`.
  `stop=deadline` (R9 normal exhaustion) and
  `stop=backstop_kill` (R9 wrapper record) are involuntary
  terminations, not early stops.

## 5. Ratification items (main-agent sign-off, recorded per header)

Ratification is a sign-off, not a design fork: dedup state is
not carried across segments, so segment-only (R1–R6) is the
only implementable semantics as spec'd; R7–R8 ratify the two
judgement calls this spec makes beyond the pins; R9–R10 record the F5 decisions
(300s start-deadline + 450s occupancy backstop; verifier
extra slot, peak 10, hard 300s). Dispatch
without the sign-off recorded in the header reopens the
ambiguity fix 4 exists to close. The main agent ratifies,
verbatim in effect:

- **R1 (P4, C4).** Every counter/flag in a P4 segment RESULT
  covers exactly the completed v with shard-local ordinals in
  `[segment_start, segment_end_exclusive)` — the exhaustive C4
  list (tested_segment, factorisations, distinct_u,
  qualifying_divisors, duplicate_in_shard, in_span,
  raising_by_e per type, raising_new_P4, raising_owned_P1/P2/
  P3/P3a/P3b, outside_ambient, reject_ramified_full/partial,
  ramified_in_span, raising_ramified_by_e per type,
  ramified_outside_ambient, reject_c0_zero_analytic_occ,
  reject_nonsquarefree_analytic_occ, side_raising_present as a
  segment flag, census_v0_status/census_v0_subset_dp_count per
  segment, all log_partial_uncounted_*).
  `distinct_u = qualifying_divisors = in_span +
  sum(raising_by_e) + outside_ambient + reject_ramified_full +
  reject_ramified_partial` (segment-local first occurrences).
  Raising identity (asserted before RESULT):
  `raising_new_P4 + raising_owned_P1 + raising_owned_P2 +
  raising_owned_P3 = sum(raising_by_e)` with
  `raising_owned_P3 = raising_owned_P3a + raising_owned_P3b`
  — P3a/P3b are a breakdown of P3, never added to it; the five
  owned fields are never summed.
  `last_global_index` = last completed v in this segment, or
  −1 if tested_segment=0 — not a shard-prefix claim.
  `complete_shard := segment_reached_shard_end` means only
  that this segment reached the shard end; shard completeness
  is a merge-only claim over segments partitioning
  `[0, shard_size)` without overlap or gap.
- **R2 (P1–P3, M1b as amended by pins (a)–(b)).** A resumed run
  is a segment; `counters_scope=segment`; every counter covers
  exactly `[segment_start_index, segment_end_exclusive)` (the
  M1b list incl. skips with breakdown, screen_survivors,
  exact_norm_pass, exact_divisors, in_span, raising_by_e per
  type, the three reject counters, reconstruct_empty, the
  w_zero_* split, outside_ambient, side_raising_present segment
  flag, log_partial_uncounted_*). Coordinates are lane-base
  anchored: `segment_start_index` = lane_base for a fresh run
  (§3 table; P3b-pos fresh start 153,433);
  `tested = segment_end_exclusive − lane_base` (a count, never
  summed across segments; a `tested_prefix` field, if emitted,
  is the end-exclusive global index, never the count);
  `last_index = segment_end_exclusive − 1` (global; −1 only for
  a fresh lane_base=0 empty segment, 153,432 for fresh empty
  P3b-pos); `complete=1` iff `segment_end_exclusive =
  lane_base + assigned`. Merge sums segment counters only over
  segments partitioning `[lane_base, segment_end_exclusive)`
  of the last segment (prefix claim) resp.
  `[lane_base, lane_base+assigned)` (lane-complete claim); a
  non-continuing segment blocks the claim until the
  gap/overlap is resolved.
- **R3 (non-segment field exhaustiveness, pins (b)–(c)).**
  P1–P3 non-segment fields are exactly: identifiers/constants
  (lane, lane_base, sha256, GRH, delta_paid, closes,
  calib_recovered, block_size, stop), segment-boundary fields
  (segment_start_index, segment_end_exclusive,
  counters_scope=segment), `raw_next` (M1a lane-global raw
  cursor; +153,433 never applies; never summed),
  `log_asserts_ok` (=1 in any emitted RESULT), `elapsed_s`, `overrun_s` (R9), and the legacy
  derived fields of R2. P4 non-segment fields are exactly the
  M3 list (shard, shard_size, segment_start [= legacy start],
  counters_scope=segment, census_v0_cap=200000, sha256, GRH,
  delta_paid, closes, calib_ok; tested/segment_end_exclusive/
  stop; last_global_index, segment_reached_shard_end/
  complete_shard), plus `log_asserts_ok`, plus `elapsed_s`, `overrun_s`
  (R9), plus — present iff
  `stop=cap_abort`, absent otherwise — `abort_global_idx`,
  `abort_n_distinct`, `abort_factor_degrees`,
  `abort_subset_dp_count` (>200,000; for v=0 equal to the
  CENSUS_V0_DP count). P4 formulas (M3): `tested =
  segment_start + tested_segment` (cumulative prefix length,
  never a segment count, never summed across segments) and
  `segment_end_exclusive = segment_start + tested_segment`.
  No other cumulative counter, and no field outside these
  lists, may appear in a segment RESULT.
- **R4 (dedup/banking across segments).** First occurrence is
  segment-local: an occurrence in an earlier segment does not
  make a later segment's record a duplicate. Cross-segment and
  cross-shard duplicates resolve only at merge, by exact `u`
  coeff tuple, owner = P1–P3 profile predicate first, else
  lowest global v index (P4). Banked raising `e` types carried
  into a resume are stop state, not counters: they never
  re-enter the segment's `raising_by_e`. Merged
  `side_raising_present` is the OR over segments, quoted only
  as merged. Exact divisors counted per `u` once (v/−v is one
  divisor, one recorded v).
- **R5 (census, M4/C6).** `census_v0_status` is per-segment;
  merged status derives at merge from the explicit
  CENSUS_V0_ATTEMPT/DP/OUTCOME records of the P4a segment that
  attempts ordinal 0 (precedence complete > cap_abort >
  incomplete > not_reached; a resume segment's not_reached
  never overrides an earlier complete; covering-for-census is
  established by the attempt record, never by the
  completed-coverage interval). Exactly one segment may emit
  `outcome=complete` for ordinal 0; a second is a partition
  violation and aborts merge. `census_v0_subset_dp_count` is
  the exact DP count the 200,000 cap guards at v=0: the exact
  integer whenever the DP count was computed (status complete
  or cap_abort — on cap_abort the exact count exceeding
  200,000, reported, not censored at the cap; also on
  incomplete if CENSUS_V0_DP was flushed), and the token `NA`
  otherwise (status not_reached, or incomplete before the DP
  count finished). `NA` is never written as 0 or −1, and no
  arithmetic is done on it. Merge asserts: status in
  {complete, cap_abort} ⇒ integer dp_count, with complete ⇒
  dp_count ≤ 200,000 and cap_abort ⇒ dp_count > 200,000;
  status=not_reached ⇒ dp_count=NA. Merged dp_count is the
  integer from the covering segment's CENSUS_V0_DP if any,
  else `NA`.
- **R6 (hard-kill merge, scoped by lane class).**
  *P1–P3 (M1c):* merge input is every PROGRESS line verbatim,
  not only the last; merge asserts the PROGRESS block
  intervals `[block_start, block_end_exclusive)` partition
  `[segment_start_index, segment_end_exclusive)` contiguously
  without overlap or gap, each block single-degree, `block_id`
  consistent with `block_start`, `raw_next` nondecreasing with
  final value equal to the RESULT `raw_next` (or, hard-killed,
  to the last PROGRESS `raw_next`). A degree-segment tail
  block's `block_end_exclusive` is read from its PROGRESS
  line, never recomputed as `block_start + block_size`. The
  last PROGRESS line alone defines the counted prefix for the
  counted/uncounted record rule.
  *P4 (C2):* there are no blocks and no `raw_next`; merge
  input is every per-v PROGRESS line verbatim
  (`lane/shard/segment_start/shard_local_ordinal/global_idx/
  tested_segment/segment_end_exclusive/last_global_index`),
  and a record is counted iff its `shard_local_ordinal` is in
  `[segment_start, segment_end_exclusive)` of the last
  PROGRESS (or RESULT). Census status on a hard-killed P4a
  slot derives from the CENSUS_V0_ATTEMPT/DP/OUTCOME records
  per R5, never from segment intervals.
  *All lanes:* a slot with no RESULT merges from PROGRESS +
  `log_partial_uncounted_*` derivation only; no RESULT field
  is invented for it. No PROGRESS line = no completed prefix
  = nothing counted.
- **R7 (P3b always sign-sharded; spec judgement, F4).** P3b
  dispatches as two sign shards (P3b-neg, P3b-pos, 153,433
  assigned each), never unsharded; the P2P3 ~1,100 u/s
  screen-rate trigger is deleted and no screen-rate
  measurement gates dispatch. Aggregate P3b wall cap is
  therefore 2×300s (per-slot cap unchanged, §4); denominators
  unchanged (306,866 total); a P3b null requires both shards
  complete at merge.
- **R8 (`block_size=8192`; spec judgement, F4).** P1–P3 block
  size is pinned `block_size=8192` as a header constant in
  every P1–P3 header (lane specs' "e.g. 8,192 — judgement"
  made exact); a block never mixes degrees, degree-segment
  tail blocks are short with end read from PROGRESS (R6),
  `tested_segment` counts only fully completed blocks, and a
  mid-block interruption contributes 0 and is re-run on
  resume. Changing 8192 after ratification is a new sign-off,
  not an in-slot choice.
- **R9 (300s is a start-deadline, F5a; all producer slots).**
  The 300s slot cap is a deadline on starting work, on a
  monotonic clock whose epoch is slot process start
  (calibration included; no post-calibration re-zeroing): no
  block (P1–P3) / v (P4) starts at or after 300s elapsed. The
  unit in flight at 300s runs to completion and counts under
  R2/R6 **iff it completes**; a block whose passer hits the
  120s `pari_sqrt` timeout aborts the segment incomplete and
  counts 0, and a P4 v hitting `census_v0_cap` is
  `stop=cap_abort` and in no counter — both keep their §4
  semantics regardless of start time (G2). Every
  producer-emitted segment RESULT records `elapsed_s`
  (integer seconds, ceiling of monotonic elapsed from slot
  process start to RESULT emission, after the last unit's
  PROGRESS flush and log asserts) and
  `overrun_s = max(0, elapsed_s − 300)`; these two fields are
  admitted to both R3 non-segment lists by the R3 amendment
  below and to no other list (G1). Normal deadline exhaustion
  — slot ends because no new unit may start, assigned work
  incomplete, and no other termination fired — is
  `stop=deadline`; any specific termination token
  (`cap_abort`, PARI-timeout abort, calibration failure,
  `two_e_types_candidate`) takes precedence over `deadline`,
  and a slot whose in-flight unit completes the assigned work
  is complete, not `stop=deadline`. An external backstop kill
  at 450s elapsed (same epoch) bounds slot occupancy only and
  grants no additional counted work; the wrapper kills the
  whole process group (incl. any `pari_sqrt` subprocess), and
  the in-flight unit counts 0 unless its completion was
  already flushed to PROGRESS. A backstop-killed slot emits
  no RESULT: the wrapper writes a kill record with exactly
  the fields `record=wrapper_kill`, `lane` (field name pinned
  `lane`; value = shard id for P4, no separate `shard` field),
  segment identity (`segment_start_index` + `lane_base` for
  P1–P3; `segment_start` + `lane`[=shard id] for P4),
  `stop=backstop_kill`, `elapsed_s`, `overrun_s`, `GRH=1`,
  `delta_paid=0`, `closes=0` — no counters and no
  `log_asserts_ok`. That record is **not a RESULT** and
  invents no RESULT field: the counted prefix derives from
  PROGRESS under R6 exactly as for any hard-killed slot (G3).
  `pari_sqrt` 120s and `census_v0_cap=200000` unchanged.
- **R10 (verifier slot, F5b).** Each HIT candidate spawns an
  independent verifier as an extra slot (peak 10),
  immediately, preempting nothing and pausing nothing —
  unless §6's two-verified-types stop has already fired, in
  which case no verifier spawns for a later HIT (§2's
  qualifier, restated). The verifier does not import the
  producer coords path (t18 deg-15 precedent): its inputs are
  the candidate `u`, `v`, `candidate_ref`, and the pinned
  export sha256 only, and it recomputes coords, `e(c)`, and
  the rank cross-check itself. Duplicate candidates — same
  exact `u` coeff tuple HIT in two lanes/segments — are
  deduped by exact `u` **before** spawn: the first HIT
  spawns the verifier, later duplicates spawn nothing, are
  carried in the verifier RESULT's `also_refs` if known at
  emission, and otherwise inherit the verdict at merge as
  aliases of the first `candidate_ref` (G4). Verifiers run
  one at a time in HIT order, a second-distinct-`e`-type
  candidate first. The verifier cap is a **hard 300s kill**
  (same clock epoch as R9: verifier process start), enforced
  by the wrapper killing the process group; there is no
  450s backstop extension for the verifier, since the check
  is atomic and has no counted prefix to protect — its
  effective cap is the advertised 300s. No auto-retry:
  timeout/crash ⇒ candidate **unverified**, returned to main,
  never rejected-by-timeout. A verifier-emitted RESULT has
  exactly these fields: `lane=verifier`; `candidate_ref`
  (producer lane + lane-base-anchored global enumeration
  index — P3b-pos refs are ≥153,433, never segment offsets;
  P4: shard + global v index); `also_refs` (possibly empty);
  `u`; `v`; `coords` (**verifier-recomputed** in the pinned
  basis; mismatch with the producer HIT record's coords ⇒
  `verdict=rejected`, `reject_reason=coords_mismatch`);
  `e_type` in the exact format `(a,b)`, `a,b ∈ {0,1}`
  (confirmed ⇒ one of `(1,0)`, `(0,1)`, `(1,1)`; `(0,0)` ⇒
  rejected, `reject_reason=e_zero`); `deg_u`;
  `reduction_debt` (=1 iff `deg_u==11`, else 0, carried from
  §6's HIT record); `export_sha256`; `verdict ∈ {confirmed,
  rejected}`; `reject_reason` (present iff rejected, naming
  the failed exact check: `not_monic`, `deg_u_range`,
  `c0_zero`, `not_squarefree`, `deg_v_range`,
  `not_divisor`, `coords_mismatch`, `e_zero`,
  `rank_crosscheck`); `elapsed_s`; `overrun_s =
  max(0, elapsed_s − 300)` (normally 0 in any verifier-emitted
  RESULT, since the hard kill fires at 300s; the formula
  governs at the boundary; present for R9 consistency, G1); `GRH=1`; `delta_paid=0`; `closes=0`;
  `log_asserts_ok=1`. Present iff the producer is P4, absent
  otherwise: `owner_lane`, `factor_subset` (subset identity +
  exponent profile), `v_mod` — §6's P4 HIT-record fields,
  carried through for the quote gate (G4). A crashed or
  hard-killed verifier emits no RESULT: the wrapper authors
  the unverified record with exactly `record=
  wrapper_unverified`, `lane=verifier`, `candidate_ref`, `u`,
  `verdict ∈ {unverified_timeout, unverified_crash}`,
  `elapsed_s`, `overrun_s`, `GRH=1`, `delta_paid=0`,
  `closes=0` — `log_asserts_ok`, `coords`, and `e_type`
  absent, nothing invented (G3). Only a verifier-emitted
  `verdict=confirmed` satisfies the §6 verifier-before-quote
  gate; rejected kills that candidate only, never the cell;
  unverified is neither and banks no `e` type. Queue state
  while a candidate sits unverified (G5): producer dispatch
  is exactly as §6 left it — in particular, if two candidate
  types have stopped new producer dispatch, dispatch **stays
  stopped** and does not auto-resume on an unverified
  verdict (contrast §6's rejected-resume); running slots are
  unaffected; dispatch resumes, a fresh verifier slot is
  allocated, or the candidate is abandoned only by main's
  explicit act. Verifier records emit no counters and never
  merge into producer denominators.

- **H1 (verifier record field presence; fold clause, same
  sign-off).** "Checks run in §6's listed order; `coords` and
  `e_type` are present iff the coords stage was reached (so
  present for `coords_mismatch`, `e_zero`, `rank_crosscheck`
  and any confirmed verdict), absent otherwise, never NA or
  invented."
- **H2 (verifier input contract; fold clause, same sign-off).**
  "Computational inputs are `u`, `v`, `candidate_ref`, and the
  pinned export sha256 only; producer coords (comparison
  target, consulted only after recomputation), P4
  owner/factor-subset/`v_mod`, and `also_refs` are pass-through
  metadata, never inputs to the recomputation."
- **Nits D (applied at fold, swarm125).** (i) R10 `overrun_s`
  parenthetical reads "normally 0" above; formula
  `max(0, elapsed_s − 300)` governs at the boundary.
  (ii) `wrapper_kill` field name pinned `lane` in R9 (value =
  shard id for P4; no separate `shard` field); the field set
  is exact as listed. (iii) V2-only no-spawn qualifier: N/A
  under E2 as written (R10 already carries it); if main
  declines E2 for V2, carry it into the V2 replacement first
  sentence. (iv) §4 timeout/crash bullet: no edit (covered by
  §4 early-stop append + R6 fresh-allocation rule).

Canonical sign line (main fills in; producer `--ratification`
must contain it verbatim in substance — `R1-R10`, `E1`, `E2`,
`H1/H2`, `nits-D`, and a non-placeholder `signed:<name>`):

```
t12 sign-off: R1-R10 as written E1 backstop450 accepted E2 peak10 accepted H1/H2 folded nits-D applied signed:<main> <date/time>
```

(Declining E1/E2: substitute the pure-A R9 / V2 R10 alternate
text and token segments from `swarm117_t12_f5_fixed.md` §3 and
record the decline in the sign line; R9/R10 above are the
as-written E1/E2 text, unsigned until main signs.)

## 6. Acceptance: calibration, RESULT, outcome matrix

**Calibration gate (every slot, before its counts; failure =
invalid segment, no kill/null):** export sha256 asserted on raw
bytes before `Slice(12)`; kerDim 7, base span 5 (local=kernel),
isoUsed 0; all 8 named gens reproduce D0 coords with e=0,
dependencies D21=D0+D3+D7, D23=D0, D24=D0+D3+D6+D7+D12 asserted.
Per lane: P1 recovers Φ7 (global idx 485) and Φ24 (idx 5,197)
in-space as in-span, exactly one counted DIVISOR each once the
prefix covers them (encounter asserts, C5). P2/P3a/P3b have
zero in-space orbit calibration divisors: out-of-lane Φ7/Φ24
exact-pipeline gate, counted nowhere, or a cited banked P1
calibration RESULT in the header — one of the two, never
neither; skip encounters counted exactly once (P2 Φ24 in the
180 trinomial skips; P3a Φ7 in m=6 skip_P1_only; P3b-pos Φ24 in
skip_both), conditional on `raw_next > raw_ordinal(object)`.
P2 asserts `retained_m5_ternary=64`; P3 asserts
`retained_binomials=2` per m and per-segment assigned/skip
counts with first/last rows. P4 owning-shard calibrations:
idx 1 (v=1, P4b) 0 qualifying divisors; idx 48 (v=1+2y, P4a)
Φ3+Φ7 in-span e=0; idx 144 (v=1+2y², P4a) Φ6 in-span e=0;
per-v relation check `div(X−v)=0` for every completed v.
Batch-determinant self-test retargeted to t=12 from the lane's
own assigned generator, fixed seed printed. No mutation-control
number is carried from another slice (683 is t17's; dropped).

**Scoring/RESULT acceptance:** precedence and epistemic split
per the exclusion table, all lanes; accounting identities
asserted before RESULT is emitted (`log_asserts_ok=1`),
failure = abort, no kill. Analytic `_occ` counters overlap and
are never summed or quoted as cell totals. A raising hit
requires monic `u`, 1≤deg≤11, c0≠0, squarefree, deg v<deg u,
exact `u | v²−f12` over Q, coords in the pinned basis,
`e(c)≠(0,0)`, and the rank cross-check
`(e(c)≠(0,0)) == (rank(base+[kernel])==6)`;
`kernel is None` ⇒ `outside_ambient`, never a hit, never
forced. HIT record per candidate: `(u, v, coords, e(c), deg u,
export sha256, GRH=1, lane, global enumeration index,
candidate_ref, reduction_debt=(deg u==11))` (verifier
contract R10 + H1/H2, §5), P4 additionally `(global v index
+ shard, v_mod, factor subset + exponent profile, owner lane)`;
SIDE_RAMIFIED is a distinct prefix, never HIT. RESULT carries
the full segment field set of §5 plus `raising_by_e` per type,
`sha256`, `GRH=1`, `delta_paid=0`, `closes=0`, `stop`.

**Outcome matrix (merge-level; merged distinct-`u` counts are
the only quotable counts):**

- **Two distinct nonzero `e` types, candidates:** stop
  dispatching new producer slots; running slots may be stopped
  by main. Quote nothing until the independent verifier
  confirms both hits. Both verified ⇒ span 7/7, enlarged-Γ
  cond2-vacuity candidate (GRH-labelled, S1b retirement only);
  unsearched cells recorded as unsearched, never as absence.
  One rejected ⇒ resume the queue from the recorded prefixes
  with the surviving type banked as stop state. A verifier
  timeout/crash leaves its candidate unverified (R10):
  dispatch stays stopped, nothing is quoted, and neither
  resume nor re-verification happens without main's explicit
  act.
- **Exactly one `e` type (verified), all dispatched cells
  complete:** span 6/7, gap 1, not closed. Continuation screen
  for the last dimension: type `(1,0)` ⇒ need `c[3]^c[5]=1`;
  `(0,1)` ⇒ need `c[4]=1`; `(1,1)` ⇒ need `c[4]^c[3]^c[5]=1`.
  Next step (P5 pricing vs accept q_computed cond2) is a
  main-agent call.
- **Lane/shard null** (complete per §5 merge partition,
  calibration passed, merged raising zero incl. P4 owned):
  kills exactly that cell, worded with the **unramified**
  qualifier and side counts cited (exclusion table §5 as
  corrected by C1: combined-null scope sentence, upgrade
  qualifier retained, P4 shard/segment template). Upgrade to
  unqualified only if the §3.6 v=0 census is all-e=(0,0)
  (cite census counts) or torsion is ratified against (cite
  side counts); upgrade to a span claim only via §3.5
  rebucketing (additivity counts quoted in full, never an
  all-NA merge as "passed") + verifier.
- **All nine slots complete, zero raising:** no raising
  unramified generator in the union of the stated cells; span
  stays 5/7, gap 2. Not a height bound, not non-existence at
  deg ≤11. P5-vs-accept is a main-agent call; no cap raise.
- **Any slot incomplete:** that cell is open to exactly its
  unsearched suffix; no combined-null or span wording may
  silently absorb it. `outside_total>0` branches the null
  template per fix 1.

Nothing in this dispatch closes t12 or H2, moves
`delta_paid=0`/`closes=0`/GRH=1, or authorises a cap raise, a
P5 launch, or quoting 6/7 from the pre-dispatch state.

RESULT swarm117_t12_dispatch_spec span=5/7 gap=2 hits_needed=2_distinct_e_types screen=e=(c4,c3xor_c5) queue=P1_176904,P2_45900,P3a_71524,P3bneg_153433,P3bpos_153433,P4a240,P4b240,P4c240,P4d239 P3b_always_sign_sharded=1 rate_trigger_not_needed=1 cap_s_per_slot=300 pari_timeout_s=120 block_size=8192 subset_cap_per_v=200000 auto_resume=0 auto_retry=0 P5_not_dispatched=1 predispatch=C0_C8_M1_M5_pins_abc_fold_plus_grep_gates_plus_C8_checklist ratification=R1_P4_C4_raising_owned_P3_identity,R2_P1P3_M1b_lane_base,R3_field_exhaustiveness_pins_bc_P4_tested_formulas,R4_dedup_stop_state,R5_census_unique_complete_NA_merged_dp,R6_hardkill_scoped_P1P3_blocks_P4_per_v,R7_P3b_always_sign_sharded_2x300s,R8_block_size_8192,R9_soft_start_deadline_300s_elapsed_overrun_stop_deadline_backstop450_wrapper_kill,R10_verifier_extra_slot_peak10_hard300_dedup_exact_u_unverified_holds_dispatch H1_H2_folded=1 nitsD_applied=1 signed=0 torsion_gates_quoting_only=1 side_bucket_never_banks=1 verifier_before_span_quote=1 GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: the dispatch condition was spread over five
  artefacts (Planes sequence, three lane specs, exclusion
  table, C0–C8, M1–M5/pins) with the segment-only ratification
  named in three places at three scopes (C4 P4-only, M1b P1–P3
  mirror, pins (a)–(c) field lists) and never enumerated as one
  sign-off list; and P3b dispatch hinged on a screen-rate
  trigger (~1,100 u/s) whose measurement (elapsed field,
  calibration inclusion) no artefact pins.
- Guessed: always-sharding P3b (spends one extra slot to delete
  the unpinned rate measurement; denominators/caps unchanged,
  but it is this spec's call, not a quote) and pinning
  `block_size=8192` from the lane specs' "e.g." judgement.
  Counts, caps, lane_base constants, calibration indices, and
  outcome wording are transcribed exact from the sources.
- Rule that would help: a dispatch spec is written when the
  lane specs are, as one artefact owning queue order, caps,
  and the ratification checklist, with later fixes amending it
  by section — not reconstructed from five notes at dispatch
  time; and every conditional dispatch trigger names its
  measured quantity, its RESULT field, and its threshold in
  the same sentence.
