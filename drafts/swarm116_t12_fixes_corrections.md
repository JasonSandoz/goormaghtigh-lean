# swarm116 t12 exclusion fixes — exact corrections to the fixes note

Date: 2026-12-21. Light read-only audit except this note: no
execution, git, Lean, GHA, or CAS. H2 OPEN; `delta_paid=0`,
`closes=0`, GRH labels whole. Source:
`swarm116_t12_exclusion_fixes_review.md` §1 (gate 0 + fixes
1–8), applied as exact amendments to
`swarm116_t12_exclusion_fixes.md` (henceforth "fixes note")
and, through it, to `swarm116_t12_exclusion_table.md` and the
P1/P2/P3a/P3b/P4 lane headers. Where this note conflicts with
the fixes note, **this note wins**; unamended fixes-note text
stands. Nothing here changes spaces, counts, caps, screen,
precedence, or span 5/7, and no divisor is scored.
`dispatchable_after_folding_all_8=1` in the fixes note holds
only after these corrections are folded too (review verdict);
in particular fix 5 as written makes P3a's skip assert wrong
by one, and fix 8's gate checklist as written can pass a
header lacking fix 1/3/5 text.

Apply map (correction → fixes-note section amended; then the
fixes note's own apply map carries it to table/headers):
C0 → gate item 0. C1 → fix 1. C2 → fix 2 (+ record spec
shared by fixes 1/4/7). C3 → fix 3. C4 → fix 4. C5 → fix 5.
C6 → fix 6. C7 → fix 7. C8 → fix 8 (checklist replaces
§3.7 replacement; record fields amend its §3.2 append;
complement pointer corrected).

## C0 — gate item 0: `qr_mask` is a function, not a table

In the SCREEN-ZERO PIN block, replace
"`crack19 qr_mask[0]=True`). Assert `qr_mask[0]` is True"
with:

```
(crack19 qr_mask(det,p) is a function; its internal table has
table[0]=True). Assert qr_mask(0,p) is True for every screen
prime p at startup (or table[0] is True if the implementation
materialises the table), before enumeration.
```

Rest of gate item 0 unchanged (abort, no kill, no null;
E2/E3 both screen-survivor counts and cell totals).

## C1 — fix 1: combined-null scope, upgrade qualifier, shard null

Append to the fix-1 §5 replacement, after the combined-null
bullet:

```
- Combined-null scope sentence (mandatory, both branches,
  verbatim as for cell nulls): "Nonsquarefree exact divisors
  in the union of cells are contract-excluded and were not
  shown non-raising; reject_nonsquarefree is an exact-stage
  count (P1-P3) / analytic occurrence count (P4), not a cell
  or union total." A combined null without this sentence
  overclaims exactly as an unscoped cell null does.
- Upgrade qualifier retention: dropping "unramified" (census
  discharge or torsion ratified against) never by itself
  drops "within the exported ambient". That qualifier is
  RETAINED in every null/span sentence whenever
  outside_total>0 is cited, and may be dropped only when
  outside_total=0 is cited in the same sentence. (Census
  discharge already requires none outside ambient;
  ratified-against does not, hence this pin.)
- P4 shard/segment null (single shard or resumed segment;
  never quotable as the merged 959 null): branch on the
  segment outside_total = distinct-u count of
  (outside_ambient + ramified_outside_ambient) records whose
  first occurrence in this segment lies in the completed
  segment prefix. outside_total=0: "no raising unramified
  generator among qualifying divisors of the <n> completed v
  in shard <s> segment [<start>,<end_exclusive>) (new and
  owned zero in segment); ramified divisors side-scored
  separately as reported; outside_total=0 in segment."
  outside_total>0: same first clause with "within the
  exported ambient" inserted, then "; N distinct exact
  divisors in segment lie outside the exported ambient with
  e(c) undefined: span 5/7 is unchanged only within that
  ambient, and those N divisors are unresolved, not
  non-raising." Segment nulls are never summed into a merged
  null; the merged P4 null requires the §4 partition of
  [0,shard_size) per shard and merged distinct-u dedup.
```

## C2 — fix 2: PROGRESS/`block_id` pinning, hard-kill merge fields, dedup keys, HIT/divisor records

Append to the fix-2 §3.2 FLUSH RULE block (and every header):

```
PROGRESS / block_id PINNING: lane tokens are exactly
{P1,P2,P3a,P3b-neg,P3b-pos,P4a,P4b,P4c,P4d} (sign shards are
distinct lanes for every key below). P1-P3 blocks never mix
degrees or degree segments; block_size is a header constant
per lane script. block_id = "<lane>:m<deg>:<block_start>"
where block_start is the GLOBAL assigned-candidate index of
the block's first candidate (P3b-pos: global, i.e. local +
153433; never shard-local). After each completed block,
flush exactly one line:
  PROGRESS lane=<lane> block_id=<id> block_start=<g>
    block_end_exclusive=<g'> tested_prefix_end_exclusive=<g'>
    raw_next=<raw cursor: next raw tuple position in segment>
    block_size=<header constant>
A record is COUNTED iff its block_id's block_end_exclusive
<= tested_prefix_end_exclusive in the last PROGRESS (or
RESULT, if emitted); raw_next is what makes skip-coverage
(fix 5) decidable on a partial prefix. P4: after each
completed v, flush
  PROGRESS lane=<P4x> shard=<0-3> segment_start=<s>
    shard_local_ordinal=<o> global_idx=<g>
    tested_segment=<n> segment_end_exclusive=<s+n>
    last_global_index=<g>
and a P4 record is COUNTED iff its shard_local_ordinal is in
[segment_start, segment_end_exclusive) of the last PROGRESS
(or RESULT). No PROGRESS line = no completed prefix = every
record in the log is uncounted.
HARD-KILLED SLOT (no RESULT): log_partial_uncounted_* are
then computed AT MERGE from the last PROGRESS line plus the
raw log lines, by the counted/uncounted rule above; they are
merge-derived fields in that case, never expected in a
RESULT that does not exist. If RESULT is emitted, the slot
computes and emits them itself and merge cross-checks.
DEDUP KEYS (merge): SIDE_RAMIFIED by exact u;
LOG_NORM_ZERO by (lane, global_index, u); LOG_REJECT by
(lane, global_index, u, reason); DIVISOR/HIT by
(lane, global_index, u) in P1-P3 and by
(shard, segment_start, shard_local_ordinal, u) in P4.
global_index is always the lane-global assigned index
(P3b-pos included); lane distinguishes the P3b sign shards.
Cross-segment/cross-shard/lane duplicate u are then removed
by merged distinct-u dedup, not by these keys.
```

Append to table §3.2 / every header (the residual record
hole across fixes 1/2/4/7 — main-divisor records get the
same discipline as side/log records):

```
MAIN DIVISOR RECORDS: prefix DIVISOR for main-bucket
in_span and outside_ambient records, prefix HIT for
main-bucket raising records (raising_by_e), prefix
DUPLICATE for P4 duplicate_in_shard occurrences. All three
are flushed per record as produced, exactly like
SIDE_RAMIFIED/LOG_NORM_ZERO/LOG_REJECT, and obey the same
counted/uncounted partial-block rule (fix 2): uncounted
DIVISOR/HIT/DUPLICATE lines are valid merged evidence
(exact-stage verified before logging), deduplicated at
merge by the keys above, entering no prefix counter and no
prefix identity. Fields: lane (token above; +shard for P4),
block_id + global_index (P1-P3) or segment_start +
shard_local_ordinal + global v index (P4), u exact coeffs,
deg u, v exact coeffs (P1-P3; deg v < deg u) or v_coeffs +
v_mod (P4), bucket in {in_span, outside_ambient,
raising_(1,0), raising_(0,1), raising_(1,1)} (DIVISOR/HIT)
resp. first-occurrence (shard, segment_start,
shard_local_ordinal, global v index) (DUPLICATE), coords or
null + local coords, e(c) or NA_outside_ambient, owner in
{P1,P2,P3a,P3b,P4_new} (fix 8 predicate), factor subset +
exponent profile (P4), reduction_debt=(deg u==11), export
sha256, GRH=1. Fix 1's merged outside_total, fix 4's merged
distinct-u counts, and fix 7's component lookup are defined
over these records plus SIDE_RAMIFIED; a merge that cannot
produce them from the logs must not quote those quantities.
RESULT partial fields extended: log_partial_uncounted_divisor,
log_partial_uncounted_hit, log_partial_uncounted_duplicate
(P4 only for the last), with the same hard-kill merge
derivation as the other log_partial_uncounted_* fields.
```

Append to the fix-2 §4 LOG-COUNT ASSERTS block:

```
        #DIVISOR_counted[bucket=in_span]        == in_span
        #DIVISOR_counted[bucket=outside_ambient]
                                                == outside_ambient
        #HIT_counted                            == sum(raising_by_e)
P4/shard segment (segment counters, fix 4):
        #DIVISOR_counted[bucket=in_span]        == in_span
        #DIVISOR_counted[bucket=outside_ambient]
                                                == outside_ambient
        #HIT_counted                            == sum(raising_by_e)
        #DUPLICATE_counted                      == duplicate_in_shard
        (DIVISOR/HIT counted lines are segment-local first
         occurrences only; later occurrences are DUPLICATE.)
```

## C3 — fix 3: rename fold map completed; occurrence wording corrected

The `_occ` renames apply to **every** existing occurrence,
not only P4 RESULT. Exact occurrence list in the table
(grep-checkable; old names banned in P4 output, P1–P3
`reject_nonsquarefree` retained unchanged):

- §1 E1 primary-counter cell: `reject_c0_zero_analytic` →
  `reject_c0_zero_analytic_occ`.
- §1 E5 primary-counter cell: P4 `reject_nonsquarefree` →
  `reject_nonsquarefree_analytic_occ` (the P1–P3
  `reject_nonsquarefree` in the same cell is NOT renamed).
- §3.3 P4 RESULT field list: `reject_c0_zero_analytic` →
  `reject_c0_zero_analytic_occ`, and add
  `reject_nonsquarefree_analytic_occ` to that list.
- §4 P4 parenthetical: "`reject_nonsquarefree` and
  `reject_c0_zero_analytic`" → "`reject_nonsquarefree_analytic_occ`
  and `reject_c0_zero_analytic_occ`".
- RESULT line `new_counters=...reject_c0_zero_analytic...`
  → `...reject_c0_zero_analytic_occ...`.
- P4 header / P4 spec RESULT field list likewise
  (`reject_nonsquarefree` → `reject_nonsquarefree_analytic_occ`).

In the fix-3 ANALYTIC OCCURRENCE COUNTS block, replace
"counts ALL nonsquarefree divisors of v^2-f12" with
"counts exponent-vector divisors of the distinct
monic-normalised irreducible factors of v^2-f12 with some
exp_i>=2 in the divisor (content, units, and leading-
coefficient normalisation are not counted), including
deg>11, c0=0, and ramified ones", and replace "overlap
E2/E3" with "the nonsquarefree analytic counter overlaps
the c0=0 analytic counter and overlaps the ramified
*property*, but not the E2/E3 *counters* (those are
squarefree-only by construction/flag)". The never-sum rule
is unchanged.

## C4 — fix 4: `distinct_u` partition, exhaustive segment-only scope, `last_global_index`/`complete_shard`

In the P4 RESULT SEMANTICS block, replace the `distinct_u`
parenthetical "(main + ramified + outside_ambient + in_span
+ raising; the §4 partition)" — which double-counts if read
as a sum, main already containing outside/in-span/raising —
with the §4 partition verbatim:

```
  distinct_u = qualifying_divisors = number of distinct-u
    FIRST occurrences within this segment, partitioned as
    in_span + sum(raising_by_e) + outside_ambient
    + reject_ramified_full + reject_ramified_partial.
```

Replace "all counters below are SEGMENT-ONLY" with an
exhaustive scope pin (append to the block):

```
SEGMENT-ONLY SCOPE (exhaustive): every counter/flag in a P4
segment RESULT covers exactly the completed v with
shard-local ordinals in [segment_start,
segment_end_exclusive), namely: tested_segment,
factorisations, distinct_u, qualifying_divisors,
duplicate_in_shard, in_span, raising_by_e (per type),
raising_new_P4, raising_owned_P1, raising_owned_P2,
raising_owned_P3, raising_owned_P3a, raising_owned_P3b,
outside_ambient, reject_ramified_full,
reject_ramified_partial, ramified_in_span,
raising_ramified_by_e (per type),
ramified_outside_ambient,
reject_c0_zero_analytic_occ,
reject_nonsquarefree_analytic_occ, side_raising_present
(segment flag: any side record in THIS segment with
e(c)!=(0,0); merged side_raising_present is the OR over
segments, quoted only as merged), census_v0_status /
census_v0_subset_dp_count (per segment, fix 6), and all
log_partial_uncounted_* fields. The only non-segment fields
are identifiers/constants (shard, shard_size, segment_start,
sha256, GRH, delta_paid, closes, calib_ok) and the two
legacy/derived fields pinned next. No other cumulative
counter may be emitted.
  last_global_index = global v index of the last completed
    v IN THIS SEGMENT, or -1 if tested_segment=0. It is not
    a shard-prefix claim under resume.
  segment_reached_shard_end = 1 iff
    segment_end_exclusive == shard_size, else 0.
    complete_shard (legacy name) := segment_reached_shard_end
    and means ONLY that this segment reached the shard end:
    a resumed tail segment reporting complete_shard=1 does
    NOT mean the shard is complete. Shard completeness is
    established only at merge, by segments partitioning
    [0, shard_size) without overlap or gap (fix 4
    RESUME/MERGE), and is quoted only as a merged claim.
```

Decision still owed (not a text correction): main-agent
ratification of segment-only semantics, recorded in the P4
header before dispatch. It is the only implementable choice
as spec'd (dedup state is not carried across segments), so
ratification is a sign-off, not a design fork; dispatch
without the sign-off recorded reopens the ambiguity fix 4
exists to close.

## C5 — fix 5: Φ7/Φ24 per-lane truth table + explicit encounter asserts

Replace the fix-5 bullet "- P2/P3: ..." wholesale (it is
false for P3a: Φ7 is P1-profile and P3a must skip it,
counted in m=6 `skip_P1_only`, P2P3 spec §3; as written the
header assert misstates P3a skips by one) with:

```
- P2: Phi24 (trinomial profile m=8,k=4) is P1-owned: skipped
  in the normal run, counted in the 180 trinomial skips
  (of 1,420 total), never tested. Phi7 (7 terms) is in
  neither raw P2 profile: neither tested nor skip-counted.
- P3a: Phi7 (m=6, all-ones, P1-only profile) is skipped in
  the normal run, counted in m=6 skip_P1_only (of P3a skips
  3,476 = 1,700/1,532/244), never tested. Phi24 (deg 8) is
  outside P3a's m in {6,7} space: neither tested nor
  skip-counted in P3a.
- P3b: Phi24 (m=8, P1 and P2 profile) is skipped in the
  normal run, counted in skip_both of the single sign shard
  containing its raw tuple, never tested. Phi7 (deg 6) is
  outside P3b's m=8 space: neither tested nor skip-counted.
  [Label check before dispatch: Phi24 c0=+1, so under P2P3
  spec section 3 enumeration (c0<0 half first) it lies in
  P3b-pos; the P2P3 spec section 3/4 and the fixes review
  label the Phi24 skip "P3b-neg". Resolve the label against
  the enumeration before any header is written; the count
  itself is exactly one skip_both in exactly one shard
  either way, and the encounter assert below is stated
  shard-neutrally for this reason.]
- Out-of-lane gate checks of Phi7/Phi24 in P2/P3 (P2P3 spec
  section 4 item 3) remain uncounted: no tested, no bucket,
  no skip, no log record counted. The normal-run skip
  encounters above are the counted encounters; the gate
  never substitutes for them.
```

Replace the fix-5 Assert bullet wholesale (the §4/log
identities do NOT trip if a calibration object is excluded
from both sides — that is the exact failure review fix 5
flagged) with explicit encounter asserts:

```
- ENCOUNTER ASSERTS (explicit; identity asserts alone do
  not suffice): each assert is conditional on the completed
  prefix covering the object, and failure = pipeline
  failure, abort, no kill, no null.
  P1: if tested_prefix_end_exclusive > 485 then exactly one
    counted DIVISOR record with u=Phi7, bucket=in_span,
    e=(0,0) exists; if > 5197 then exactly one counted
    DIVISOR record with u=Phi24, bucket=in_span, e=(0,0)
    exists. (Indices per P1 spec section 3.)
  P2/P3 skips: if raw_next (fix 2 PROGRESS) has passed the
    object's raw tuple in its segment, the corresponding
    skip counter (P2 trinomial skips for Phi24; P3a m=6
    skip_P1_only for Phi7; P3b skip_both, containing shard,
    for Phi24) includes it exactly once; at segment
    completion the segment skip totals assert against the
    P2P3 tables, which include these objects. Startup
    generator self-test additionally asserts the profile
    classification of each object (skip predicate fires /
    does not fire) as an uncounted gate check.
  P4: in the OWNING shard, if the completed segment prefix
    covers the shard-local ordinal of global idx 1 (v=1,
    P4b) / 48 (v=1+2y, P4a) / 144 (v=1+2y^2, P4a), that v is
    counted in tested_segment and factorisations, and:
    idx 1 contributes exactly 0 qualifying divisors;
    idx 48 contributes a counted record for each of Phi3
    and Phi7, idx 144 for Phi6 — each such record being
    DIVISOR bucket=in_span with e=(0,0) at its segment-local
    first occurrence, or DUPLICATE if the same u already
    occurred earlier IN THE SAME SEGMENT (segment-local
    dedup; an occurrence in an earlier segment does not
    make it a duplicate here). Exactly one counted record
    per named divisor per covering segment; missing or
    doubled = pipeline failure. Non-owning shards emit no
    counters/records for these v (gate-only, uncounted).
  A calibration object excluded from both sides of any
  identity, or present twice counted, trips these asserts;
  it is never silently excluded.
```

P1 and P4 bullets of fix 5 otherwise stand (gate uncounted /
normal-run counted; owning-shard indices/shards verified
against P4 spec §3.4).

## C6 — fix 6: census status merge pinning, DP-count definition, squarefree premise

Append to the fix-6 CENSUS VALIDITY CONDITIONS block:

```
MERGE PINNING: census_v0_status is a PER-SEGMENT field.
Merged census status is derived at merge, never taken from
the last segment: merged = complete iff SOME segment with
segment_start <= 0 < segment_end_exclusive (shard-local
ordinals, P4a; global index 0 is shard-local ordinal 0)
completed v=0 with census_v0_status=complete; else
cap_abort iff such a covering segment aborted at v=0 on the
subset cap; else not_reached/incomplete. A resume segment
(start>0) reporting not_reached never overrides an earlier
segment's complete, and "tested covers it" is replaced
everywhere by the segment-interval condition above
(cumulative tested is ambiguous under resume).
census_v0_subset_dp_count := the P4 spec section 2.4
qualifying-subset DP count for v=0 — the DP count, by
degree over the distinct monic-normalised factors of
-f12, of squarefree subsets with 1<=deg<=11 and c0!=0 —
i.e. exactly the count the 200,000 per-v subset cap guards
for that v, reported whether or not the cap aborted.
```

Replace the unconditional-direction sentence's scope:
"every P1-P3 w_zero_squarefree u and every E3 component g
(all lanes) is squarefree..." becomes:

```
Unconditional direction (asserted at merge regardless of
census status): every P1-P3 w_zero_squarefree u, every P4
E3 component g, and every P1-P3 LOG_NORM_ZERO component g
whose record carries squarefree=1, is squarefree, c0!=0,
1<=deg<=11, and divides f12 exactly; violation =
accounting bug, abort merge. Nonsquarefree-u LOG_NORM_ZERO
records are EXCLUDED from this assert unless the header
cites/proves the premise that f12 is squarefree (in which
case g | f12 gives g squarefree for every record and the
assert extends to all of them); that premise is cited
nowhere in the table/fixes note as written, so the
restricted form is the default pin.
```

## C7 — fix 7: merge RESULT counts by `additivity_check` status

Append to the fix-7 §3.5 replacement:

```
MERGE RESULT PINNING: merged RESULT emits
additivity_total (merged distinct-u P4 E3 records),
additivity_pass, additivity_fail,
additivity_na_outside_ambient, additivity_na_missing_component,
asserted to sum to additivity_total. The check is quoted
only with these counts (e.g. "additivity 12 pass / 0 fail /
3 na_outside_ambient / 0 na_missing_component of 15"); an
all-NA merge (pass=0) must never be quoted as a passed
check, and any na_missing_component>0 blocks rebucketing/
span claims until the check is re-run on completed
accounting. fail>0 aborts merge as above, counts reported.
```

## C8 — fix 8: gate checklist covers all 8 fixes; complement pointer; SIDE_RAMIFIED fields retained

Replace the fix-8 §3.7 replacement's gate conditions with
an enumerated checklist (passing it must guarantee all 8
fixes folded, per lane). Exact §3.7 text:

```
### 3.7 Dispatch gate

Dispatch of a lane is permitted (torsion ratification then
gates only quoting a span number or an unqualified null)
IFF that lane's script header contains, verbatim or by
pinned reference to the table section, every item below
applicable to it; the header must carry this checklist with
each applicable item marked present. Missing any applicable
item: keep the pre-dispatch gate — an unscored/unlogged
discard makes the null conditional in a way no later
paperwork can repair.

  [gate 0] screen-zero pin qr_mask(0,p) assert
           (P1,P2,P3a,P3b; table section 2).
  [fix 1]  null templates branching on outside_total,
           incl. combined-null scope sentence, upgrade
           qualifier retention, P4 shard/segment template
           (all lanes + merge; table section 5).
  [fix 2]  flush-per-record rule, PROGRESS/block_id pinning,
           counted/uncounted partial-block rule, dedup keys,
           log-count asserts incl. DIVISOR/HIT/DUPLICATE,
           log_partial_uncounted_* fields + hard-kill merge
           derivation (all lanes; table sections 3.2, 4).
  [fix 3]  analytic _occ renames + occurrence-count text;
           old P4 names absent (P4; table sections 1, 3.3, 4).
  [fix 4]  P4 RESULT segment-only semantics incl. exhaustive
           scope list, distinct_u partition,
           last_global_index / segment_reached_shard_end
           pinning, raising-owned identity, resume/merge
           partition rule, and the recorded main-agent
           ratification of segment-only (P4; table
           sections 1 E10, 4).
  [fix 5]  calibration counting: gate uncounted, normal-run
           counted, per-lane Phi7/Phi24 truth table (P3a
           Phi7 skip_P1_only; P3b Phi24 skip_both containing
           shard, label resolved), explicit encounter
           asserts (all lanes; table section 1 note (c)).
  [fix 6]  v=0 census validity conditions, per-segment
           census_v0_status + merge derivation,
           census_v0_subset_dp_count definition, restricted
           unconditional-direction assert (P4 + merge;
           table section 3.6).
  [fix 7]  additivity caveat with na_outside_ambient /
           na_missing_component / fail split and merge
           RESULT status counts (merge; table section 3.5).
  [fix 8]  record fields: SIDE_RAMIFIED (v_coeffs AND v_mod
           retained, segment identity), LOG_NORM_ZERO
           (block_id), LOG_REJECT provenance, DIVISOR/HIT/
           DUPLICATE fields, owner predicate
           {P1,P2,P3a,P3b,P4_new}, E1 complement limits
           (all lanes; table sections 1 E1, 3.2).
  [base]   sections 3.1-3.3 side scoring + split counters +
           partition asserts (all lanes); LOG_NORM_ZERO
           logging for every reject_norm_zero candidate is
           mandatory in P1-P3, not optional: without it a
           reversed partial-ramification ruling forces a
           P1-P3 rerun, which is exactly the failure this
           gate exists to prevent.
```

Correct the fix-8 apply-map pointer: the complement sentence
being replaced lives in the **§1 E1 table cell**
("deg>11: no counter, complement is representative"), not
in note (b). The replacement text itself stands; amend the
fixes note's apply map entry "8 → table §§1 note (b)/3.2/3.7"
to "8 → table §§1 E1 cell/3.2/3.7".

Append to the fix-8 §3.2 RECORD FIELDS append:

```
P4 SIDE_RAMIFIED carries v_coeffs (exact) IN ADDITION TO
v_mod (retained, table section 3.2), never instead of it,
and carries segment identity for fix 2 counted
determination: shard, segment_start, shard_local_ordinal,
and global v index (the ordinal already in table section
3.2 is not dropped). P1-P3 SIDE_RAMIFIED likewise carries
block_id + global_index. LOG_NORM_ZERO carries block_id +
global_index; LOG_REJECT carries block_id + global_index
(already lane/index in fix 8; index := global_index).
```

## What stands unchanged

Everything in the fixes note not amended above, and through
it: precedence (crack19 order), epistemic split, side bucket
never banks toward span/two-hit/kill, contract-vs-convention
split, counts/cells/shards/sha256, caps frozen (incl. the
200,000 subset cap), screen, `delta_paid=0`, `closes=0`,
GRH=1, span 5/7. With C0–C8 folded, dispatch need not wait
for the torsion ruling (subject to the C4 segment-only
ratification sign-off and the C5 P3b shard-label resolution,
both header-level); without fixes 1–3 the pre-dispatch gate
stays, and without C5 the P3a skip assert is wrong by
construction. No script was written or run by this note.

RESULT swarm116_t12_fixes_corrections source=swarm116_t12_exclusion_fixes_review corrections=C0_qr_mask_function_assert,C1_combined_scope_upgrade_qualifier_shard_null,C2_progress_blockid_hardkill_merge_dedup_keys_DIVISOR_HIT_DUPLICATE_records,C3_occ_rename_occurrence_list_wording,C4_distinct_u_partition_exhaustive_segment_scope_last_global_index_complete_shard,C5_Phi7_P3a_skip_P1_only_Phi24_skip_both_encounter_asserts,C6_census_segment_merge_dp_count_squarefree_premise_restriction,C7_additivity_status_counts,C8_gate_checklist_all_8_fixes_E1_cell_pointer_v_mod_segment_identity extra_catch=Phi24_c0pos_P3b_shard_label_conflict_flagged dispatchable_after_corrected_fold=1 segment_only_ratification_owed=1 GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: pinning the record/PROGRESS layer (C2) that
  fixes 1/4/7 all presupposed but none specified — counted/
  uncounted determination, hard-kill field derivation, and
  HIT/divisor flush/count discipline had to be designed
  consistently across five lane tokens plus sign shards,
  not merely transcribed from the review. The Φ24 shard
  label conflict (c0=+1 vs "P3b-neg" in both P2P3 spec and
  review) surfaced only by checking the enumeration sign
  convention against the calibration object.
- Guessed: nothing computational. `block_id` format,
  DIVISOR/DUPLICATE prefix names, and `raw_next` PROGRESS
  field are new pins (any deterministic equivalent works,
  but one must be pinned); whether `f12` squarefree is
  established elsewhere in-repo was not verified, hence
  C6's restricted default; whether `v=0` approaches the
  subset cap remains empirical.
- Rule that would help: every fixes note ships (i) a
  grep-checkable occurrence list for every renamed/replaced
  string, (ii) a dispatch-gate checklist enumerating the
  fixes it gates on by number and lane, and (iii) a
  calibration truth table checked against each lane's
  enumeration (profile, degree, sign shard) — ninth
  recurrence of exclusion/calibration provenance friction
  in the t12 lanes.
