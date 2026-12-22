# swarm117 lane30 — review of t12 dispatch spec (queue/caps/R1–R6 vs pins)

Date: 2026-12-21. Review only: no execution, Lean, GHA, or git;
this file is the only write. H2 OPEN; `delta_paid=0`, `closes=0`,
GRH=1. Audited: `drafts/swarm117_t12_dispatch_spec.md` against
`drafts/swarm117_t12_pins_gap.md` (sha256 re-hashed this lane:
`b3b79315…a68`, matches the spec's citation; export
`t12_selmer_fast_v3.json` `b5efe3fd…b01` also matches), plus
Planes/P1/P2P3/P4 specs, corrections C0–C8, minor pins M1–M5.

## Verdict

**Not quite verbatim-ratifiable; dispatch-ready modulo
ratification after three exact text fixes (F1–F3) and two
ratification-list additions (F4).** Queue arithmetic, caps, and
R2/R3/R4 are exact against the pins sheet. Nothing found moves a
count, denominator, screen, or null wording; every fix below is
scoping/completeness of the ratification text, not design.

## Queue (§2–§3): PASS, arithmetic rechecked

- Assigned/raw/skip triples all reconcile: P1 176,904; P2
  12,364+33,536=45,900 (raw 47,320, skips 180+1,240=1,420);
  P3a 11,394+60,130=71,524 (raw 75,000, skips
  1,700/1,532/244=3,476); P3b 2×153,433=306,866 (raw
  2×156,250=312,500, skips 2×2,817=5,634=4,178/1,260/196);
  P1–P3 total 601,194 = Planes. P4 240/240/240/239=959
  (646+313; histogram 11+68+108+308+8×58=959), idx mod 4 sizes
  correct for indices 0–958, v=1 at idx 1 in P4b. Lane-base
  table (§3) is pin (a) verbatim, incl. P3b-pos base 153,433,
  end-exclusive 306,866, last index 306,865.
- Order P1,P2,P3a,P3b-neg,P3b-pos,P4a–d matches Planes/P2P3
  sequence (P1+P2, then P3a, then P3b, P4 parallel disjoint);
  "priority, not barrier" is a faithful reading. No P5, P5
  pricing reserved to main after outcome matrix: matches Planes.
- One deviation, disclosed in-spec as its own call: P3b always
  sign-sharded, deleting the ~1,100 u/s P3a-rate trigger. Sound
  (trigger's measured quantity was never pinned), denominators
  unchanged, but aggregate P3b wall cap becomes 2×300s where an
  unsharded run would be 1×300s — see F4.

## Caps (§4): PASS vs pins, two semantics to record

- 300s/slot (P3b per shard, P4 per shard), `pari_sqrt` 120s,
  `census_v0_cap=200000`/v DP-guarded, no auto-resume/retry,
  resume = fresh main-allocated slot at same cap, timeout/
  crash/cap-abort/calibration-failure kill nothing: all match
  Planes/P1/P2P3/P4 and pins sheet ("caps frozen incl. 200,000
  subset cap and 300s lane caps"). No raise authorised anywhere.
- F5a (record, non-blocking): "300s hard cap" + "deadline
  checked between blocks" + 120s PARI timeout is a soft cap as
  written — a block starting before 300s can overrun by one
  block, incl. up to 120s in PARI. Inherited wording, prefix
  semantics make it safe, but the header should say which:
  deadline-between-blocks (soft) or external kill at 300s with
  PROGRESS prefix. Ratify one.
- F5b (gap): the independent verifier slot (§2, §6) has no cap,
  no queue priority vs producer slots, and no RESULT field set.
  It is spawned "immediately, without pausing the queue" — if
  slots are saturated that is either a 10th slot or a preemption;
  say which, and price it (suggested: same 300s cap, preempts
  nothing, runs as extra slot). Pins sheet is silent; this is
  the dispatch spec's own surface to close.
- §4 "early stop inside a slot: only two_e_types_candidate"
  literally conflicts with cap_abort / PARI-timeout /
  calibration-failure aborts in the same section. Read as
  "only voluntary early stop"; add that word.

## R1–R6 (§5) vs pins/C4/M1–M4

- **R1 (P4/C4): PASS.** Counter list is C4's exhaustive list
  verbatim; `distinct_u` partition identity, `last_global_index`
  segment-local/−1, `complete_shard := segment_reached_shard_end`
  merge-only completeness all exact. Omission (F3): the
  `raising_owned_P3 = raising_owned_P3a + raising_owned_P3b`
  identity (exclusion fixes) is not restated, so R1's list read
  alone invites summing all five owned fields. Add the identity
  or incorporate the fixes block by reference in R1's text.
- **R2 (P1–P3/M1b+pin (a)): PASS.** Lane-base anchoring,
  `tested = segment_end_exclusive − lane_base`,
  `tested_prefix` = end-exclusive index never count,
  `last_index` global with 153,432 fresh-empty P3b-pos case,
  `complete` iff end = base+assigned, base-anchored merge
  partitions: all pin (a) exact. Nit: prefix partition should
  read `[lane_base, segment_end_exclusive)` "of the last
  segment" (pin (a)'s words) — with several segments the bare
  name is ambiguous.
- **R3 (field exhaustiveness, pins (b)–(c)): PASS in lists,
  one formula missing (F3).** P1–P3 list = pin (b) exact
  (`calib_ok` deleted, `raw_next`/`log_asserts_ok`/boundary
  fields admitted, +153,433 never on `raw_next`). P4 list =
  M3 + pin (c) exact, incl. `abort_*` present iff
  `stop=cap_abort`, `abort_subset_dp_count > 200000`, v=0 tie
  to CENSUS_V0_DP. But neither R1 nor R3 restates M3's formulas
  `tested = segment_start + tested_segment`,
  `segment_end_exclusive = segment_start + tested_segment`;
  a header written from §5 alone could emit P4 `tested` as a
  segment count (the exact P3b-pos-class bug pin (a) closed
  for P1–P3). Add both formulas to R3.
- **R4 (dedup/banking): PASS.** Segment-local first occurrence,
  merge-only cross-segment/shard dedup by exact `u`, owner =
  P1–P3 profile predicate else lowest global v index, banked
  `e` types as stop state never re-entering `raising_by_e`,
  merged `side_raising_present` = OR quoted only as merged,
  per-`u`-once counting: matches M1b/C4/P4. No change.
- **R5 (census, M4/C6): incomplete (F2).** Precedence
  complete > cap_abort > incomplete > not_reached and
  resume-`not_reached` never overriding are right, but R5 omits
  three M4 pins a header writer needs: (i) exactly one segment
  may emit outcome=complete for ordinal 0, a second is a
  partition violation aborting merge; (ii) `census_v0_subset_
  dp_count` NA conditions in full — integer iff DP count was
  computed (complete/cap_abort, and incomplete-after-DP-flush),
  token NA otherwise (not_reached, incomplete-before-DP), never
  0/−1; R5's "NA-pinned when not reached" leaves the
  incomplete cases undecidable; (iii) merged dp_count = integer
  from the covering segment's CENSUS_V0_DP if any, else NA,
  with cap-bound asserts (complete ⇒ ≤200,000, cap_abort ⇒
  >200,000). §1's fold gate would catch these in the header,
  but R5 purports to be the verbatim-in-effect ratification;
  complete it.
- **R6 (hard-kill merge): mis-scoped (F1, the one real defect).**
  As written R6 is unscoped, but block intervals, single-degree
  blocks, and `raw_next` exist only for P1–P3 (M1c); P4 PROGRESS
  is per-v (`shard_local_ordinal/global_idx/tested_segment/
  segment_end_exclusive/last_global_index`, C2) with no blocks
  and no `raw_next`. Ratifying R6 verbatim ratifies an
  impossible condition for P4a–d. Fix: scope the
  partition/`raw_next` sentences to P1–P3 (M1c verbatim,
  incl. `block_id` consistency, which R6 also drops), and add
  the P4 clause: merge from every per-v PROGRESS line verbatim,
  counted iff ordinal in `[segment_start,
  segment_end_exclusive)` of last PROGRESS, census status from
  CENSUS_V0_* records, no-RESULT slot merges from PROGRESS +
  `log_partial_uncounted_*` derivation only. The last two R6
  sentences (no invented RESULT fields; no PROGRESS = nothing
  counted) are correct for all lanes and stay.

## Ratification completeness (F4)

§1 item 4 calls segment-only "the one main-agent sign-off
dispatch waits on", matching pins sheet. But the spec itself
makes two further judgement calls the pins do not contain, both
honestly flagged in its friction footer: always-sharding P3b
(aggregate cap 2×300s, deletes rate trigger) and
`block_size=8192` (lane specs say "e.g. 8,192 — judgement";
corrections say only "header constant per lane script"). Both
are good calls; neither is ratified by ratifying R1–R6. Add
them as R7/R8 (or a §5 preamble sentence) so the sign-off the
main agent records covers everything dispatch actually waits
on. With F1–F3 applied and F4/F5 recorded, verdict becomes:
**dispatch-ready modulo ratification** (fold C0–C8+M1–M5+
pins (a)–(c), C8 checklist, grep gates §1.3 — spot-checked
against pins §4 + M2, exact — then R1–R8 sign-off in each
header). Torsion ruling correctly gates quoting only (§1.5);
side bucket never banks; two-distinct-`e` stop and
verifier-before-span-quote preserved throughout.

RESULT swarm117_t12_dispatch_review verdict=dispatch_ready_modulo_ratification_after_F1_F3_text_fixes_and_F4_ratification_additions queue=PASS_counts_reconciled_P1_176904_P2_45900_P3a_71524_P3b_2x153433_P4_240_240_240_239_total601194 caps=PASS_300s_slot_pari120s_subset200000_no_autoresume F1=R6_unscoped_block_rawnext_is_P1P3_only_add_P4_per_v_PROGRESS_clause F2=R5_census_omits_unique_complete_NA_conditions_merged_dp F3=R1_R3_omit_raising_owned_P3_identity_and_P4_tested_segment_end_formulas F4=ratify_always_shard_P3b_and_block_size8192_as_R7_R8 F5=verifier_slot_uncapped_unprioritised_soft_vs_hard_300s R2_R4=PASS_exact_vs_pins_a_M1b_C4 hashes_match=1 GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: the ratification list had to be checked against
  four sources at four scopes (C4, M1b/M1c, M3/M4, pins
  (a)–(c)) because §5 restates rather than references them, and
  every omission (R5 NA cases, P4 `tested` formula) required
  deciding whether §1's fold gate already covered it — it does
  for headers, it does not for the ratification text itself.
- Guessed: nothing computational; counts re-added, hashes
  re-run. The verifier-slot pricing suggestion (300s, extra
  slot) is judgement, flagged as such.
- Rule that would help: a ratification section either quotes
  its source blocks verbatim with scope tags per item
  (P1–P3 / P4 / all) or incorporates them by pinned reference
  — paraphrase at a wider scope than the source (R6) is how
  an impossible condition gets signed.
