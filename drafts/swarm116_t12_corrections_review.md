# swarm116 t12 fixes corrections (C0–C8) — audit review

Date: 2026-12-21. Light read-only audit except this note: no
execution, git, Lean, GHA, or CAS. H2 OPEN; `delta_paid=0`,
`closes=0`, GRH labels whole, span 5/7. Audited
`swarm116_t12_fixes_corrections.md` against
`swarm116_t12_exclusion_fixes_review.md` §1,
`swarm116_t12_exclusion_fixes.md`,
`swarm116_t12_exclusion_table.md`, and P1/P2P3/P4 specs.
Verdict: **PASS-WITH-MINOR-CORRECTIONS** — C0–C8 faithfully
implement every review item, change no spaces/counts/caps/
screen/precedence, and score no divisor. Four small textual
pins below (C2/C3/C4/C6) should fold with them; none is a
design fork. The extra Φ24 shard-label catch is **confirmed
and definitively resolvable** (§2).

## 1. Per-correction verdicts

- **C0 (qr_mask function): PASS.** Exact replacement matches
  review gate 0 (`qr_mask(0,p)` ∀ screen `p`, or `table[0]`);
  abort/no-kill/no-null retained.
- **C1 (combined scope / upgrade qualifier / shard null):
  PASS.** All three review gaps closed. Segment
  `outside_total` (distinct-`u`, first occurrence in segment,
  main + ramified-outside) is the right denominator; segment
  nulls never summed into merged 959 null — correct.
- **C2 (PROGRESS/block_id/hard-kill/dedup/DIVISOR-HIT-
  DUPLICATE records): PASS, two pins owed.** Lane tokens with
  sign shards distinct, global `block_start` (P3b-pos local +
  153433), counted-iff-in-completed-prefix, merge-derived
  `log_partial_uncounted_*` on hard kill, dedup keys, and the
  main-record flush/count discipline close the review's
  residual hole across fixes 1/2/4/7; log-count asserts match
  the §4 partition. Pins owed: (i) `raw_next` coordinate system
  is undefined per lane (global raw index incl. skips? per
  degree segment?) — C5's skip-encounter assert depends on it,
  so pin it as the lane-global raw position in that lane's
  enumeration; (ii) P1–P3 resume RESULT counter scope
  (cumulative prefix vs segment) is still unpinned — C4 pins
  P4 segment-only, but a resumed P1–P3 log's counters and its
  segment start need the same treatment, and merge must retain
  every PROGRESS line (a degree-segment tail block's
  `block_end_exclusive` is not derivable from `block_id` +
  `block_size` alone).
- **C3 (_occ rename list + wording): PASS, list incomplete
  vs its own claim.** The six listed occurrences are correct
  (table §1 E1/E5, §3.3, §4, RESULT `new_counters=`, P4 spec
  RESULT list; P1–P3 `reject_nonsquarefree` correctly
  retained, incl. table §3.2/§4 exact-stage uses), and the
  exponent-vector / overlap wording fixes are exact. But
  "every existing occurrence" misses three: P4 spec §2.3
  (`reject_nonsquarefree`, normative), and table friction
  footer P4 `reject_nonsquarefree` + `reject_c0_zero_analytic`
  (non-normative). Add them or scope the claim to normative
  text; otherwise a grep for banned old names still hits.
- **C4 (distinct_u partition / segment scope / complete_shard):
  PASS, exhaustive list not quite exhaustive.** Partition
  verbatim from §4, segment-only enumeration incl. side
  sub-buckets/`_occ`/`side_raising_present`/census fields,
  `last_global_index=-1` on empty segment, and
  `complete_shard := segment_reached_shard_end` (shard
  completeness merge-only) all correct; segment-only
  ratification correctly left as main-agent sign-off. But
  "only non-segment fields are identifiers/constants + two
  legacy/derived" omits fix-4 fields `tested`
  (= start + tested_segment, legacy cumulative),
  `segment_end_exclusive`, `counters_scope`, plus
  `census_v0_cap` (fix 6) and `stop` (P4 spec). Add them to
  the non-segment list or the exhaustiveness claim fails its
  own grep.
- **C5 (Φ7/Φ24 truth table + encounter asserts): PASS —
  the load-bearing fix.** P2: Φ24 skip in 180 trinomial (of
  1,420), Φ7 neither; P3a: Φ7 m=6 `skip_P1_only` (skips
  3,476 = 1,700/1,532/244), Φ24 out of space; P3b: Φ24
  `skip_both` in containing shard, Φ7 out of space — all
  verified against P2P3 §§2–3. Encounter asserts correctly
  replace the vacuous identity argument: P1 prefix-end
  `>485` (Φ7 idx 485) / `>5197` (Φ24 idx 5197, P1 spec §3/
  RESULT) ⇒ exactly one counted in-span DIVISOR each; skip
  asserts conditional on `raw_next` passing the raw tuple
  (needs C2 pin (i)); P4 owning-shard idx 1 (0 qualifying) /
  48 (Φ3, Φ7) / 144 (Φ6) with segment-local DUPLICATE
  alternative — correct, one wording nit: "exactly one
  counted record per named divisor per covering segment"
  should read "attributable to that `v`", since the DUPLICATE
  case also has the earlier first-occurrence DIVISOR counted
  in the same segment. Gate checks stay uncounted and never
  substitute — correct.
- **C6 (census merge pinning): PASS, one logic hole.**
  Per-segment status with merge derivation, DP-count
  definition (= the count the 200,000 cap guards), and the
  restricted unconditional-direction assert (nonsquarefree-`u`
  `LOG_NORM_ZERO` excluded absent a cited `f12`-squarefree
  premise) all match the review. Hole: the cap-abort branch
  reuses the covering interval
  `segment_start ≤ 0 < segment_end_exclusive`, but a cap
  abort at `v=0` does not complete `v=0`, so
  `segment_end_exclusive = segment_start + tested_segment`
  can be 0 and the interval fails exactly in the case it must
  detect. Pin covering-for-cap-abort via an explicit census
  attempt/abort record (attempted ordinal 0), distinct from
  completed coverage. Also pin `census_v0_subset_dp_count`
  value when `not_reached` (NA/−1), since C6 says "reported
  whether or not the cap aborted" without the not-reached case.
- **C7 (additivity status counts): PASS.** Merge RESULT
  counts sum to total; all-NA never quotable as pass;
  `na_missing_component>0` blocks rebucketing; fail aborts
  with counts. Exactly review fix 7's minor pin.
- **C8 (gate checklist / E1 pointer / v_mod): PASS.**
  Checklist enumerates gate 0 + fixes 1–8 + base per lane,
  so passing it now guarantees all 8 folded (the review's
  central fix-8 complaint); segment-only ratification (C4)
  and Φ24 label resolution (C5) are inside it. Complement
  pointer corrected to §1 E1 cell (verified: string lives
  there, fixes apply-map said note (b)). `v_coeffs` in
  addition to retained `v_mod`, segment identity on
  SIDE_RAMIFIED, `block_id`+`global_index` on
  LOG_NORM_ZERO/LOG_REJECT — all as reviewed.

## 2. Φ24 shard-label catch: CONFIRMED, resolve to P3b-pos

Corrections C5 flags: Φ24 = `y^8−y^4+1` has `c0=+1`, but
P2P3 spec §3 ("P3b-neg must skip it, counted in skip_both")
and §4 item 4 ("Φ24-skip (P2, P3b-neg)"), and the fixes
review fix 5, label it P3b-neg. Verified against P2P3 §3
enumeration: coefficient tuple `(c0,…,c7)` lexicographic,
`c0<0` half first, `P3b-neg` = global 0–153,432 (`c0∈{−2,−1}`),
`P3b-pos` = 153,433–306,865 (`c0∈{+1,+2}`), first pos row
`c0=+1`. Φ24's tuple `(1,0,0,0,−1,0,0,0)` therefore lies in
**P3b-pos**, definitively — not merely "resolve before
dispatch". The corrections note was right to state the
encounter assert shard-neutrally, but the fold should write
P3b-pos into P2P3 §§3/4, the fixes review's label being
superseded. Counts unchanged either way: exactly one
`skip_both` in exactly one shard (per-shard skips
2,817 = 2,089/630/98 by negation symmetry; the neg shard's
corresponding object is the negated tuple, a different
polynomial). No denominator, cap, or null wording moves.

## 3. What stands / dispatch condition

Everything unamended in fixes note/table stands: precedence,
epistemic split, side bucket never banks, caps frozen incl.
200,000 subset cap, screen, `delta_paid=0`, `closes=0`,
GRH=1, span 5/7. `dispatchable_after_corrected_fold=1` holds
once C0–C8 plus the four minor pins above (C2 `raw_next` +
P1–P3 resume scope, C3 three occurrences, C4 non-segment
field list, C6 cap-abort covering + dp-count NA) are folded,
subject to the two header-level items already named:
main-agent segment-only ratification (C4) and Φ24 label
written as P3b-pos (C5/§2). Without C5, P3a's skip assert is
wrong by one; without fixes 1–3 the pre-dispatch gate stays.
No script was written or run by this review.

RESULT swarm116_t12_corrections_review source=swarm116_t12_fixes_corrections C0=pass C1=pass C2=pass_raw_next_and_P1P3_resume_scope_pins_owed C3=pass_3_occurrences_missing C4=pass_nonsegment_field_list_incomplete C5=pass_truth_table_and_encounter_asserts C6=pass_cap_abort_covering_interval_hole_dp_na_unpinned C7=pass C8=pass Phi24_shard_label=confirmed_P3b_pos_not_neg_counts_unchanged dispatchable_after_C0_C8_plus_4_minor_pins_and_segment_only_ratification=1 GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: verifying C5/C2 against lane enumeration text
  (P2P3 sign-shard definition, P1 indices, P4 owning shards)
  rather than the corrections note alone — the Φ24 label and
  the `raw_next` dependency are invisible from the table.
  C4/C6 holes surfaced only by grepping the full RESULT field
  set and tracing `segment_end_exclusive` through the
  cap-abort path.
- Guessed: nothing computational. Whether `f12` squarefree is
  established elsewhere in-repo still unverified (C6's
  restricted default stands); P1 Φ24 idx 5197 taken from P1
  spec RESULT, not recomputed.
- Rule that would help: calibration truth tables must state
  the containing shard/segment derived from the enumeration
  sign convention, not copied from a prior note (Φ24
  P3b-neg was copied through three notes); and every
  "exhaustive/every occurrence" claim ships with the grep
  that backs it — tenth recurrence of exclusion/calibration
  provenance friction in the t12 lanes.
