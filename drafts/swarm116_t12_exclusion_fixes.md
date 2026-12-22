# swarm116 t12 exclusion table — exact header amendments for the 8 review fixes

Date: 2026-12-21. Light read-only audit except this note: no
execution, git, Lean, GHA, or CAS. H2 OPEN; `delta_paid=0`,
`closes=0`, GRH labels whole. Source:
`swarm116_t12_exclusion_review.md` §2 fixes 1–8 (plus its §1
`qr_mask` 0-pass pin, gate item 0 below), applied to
`swarm116_t12_exclusion_table.md`. Each fix gives the exact text to
fold into the table section named and, verbatim, into every lane
script header it touches. Nothing here changes spaces, counts,
caps, screen, precedence, or span 5/7; no divisor is scored by
this note. With all 8 folded in, dispatch need not wait for the
torsion ruling; without fixes 1–3 the pre-dispatch gate stays
(review §3).

Apply map: 0 → table §2 + P1–P3 headers. 1 → table §5 + all
headers' null templates. 2 → table §§3.2/4 + all headers.
3 → table §1 E1/E5, §3.3, §4 + P4 header. 4 → table §1 E10, §4 +
P4 header. 5 → table §1 note (c) + all headers. 6 → table §3.6 +
P4 header/merge. 7 → table §3.5 + merge header. 8 → table
§§1 note (b)/3.2/3.7 + all headers.

## Gate item 0 (review §1) — QR screen passes 0

Insert in table §2 before the P1–P3 precedence block, and in each
P1–P3 header:

```
SCREEN-ZERO PIN: the F_p QR screen must PASS residue 0 at every
screen prime (crack19 qr_mask[0]=True). Assert qr_mask[0] is True
at startup, before enumeration. Rationale: w=0 (E2) and Norm(w)=0
(E3) candidates have determinant 0 at every screen prime and must
reach the exact stage; a screen rejecting 0 silently empties
reject_w_zero / reject_norm_zero and the whole P1-P3 side bucket
while P4 census counts mask the bug in merged totals. E2/E3
counters are therefore both screen-survivor counts and cell
totals. Startup assert failure = pipeline failure: abort, no
kill, no null.
```

## Fix 1 — null wording qualifies `outside_ambient` (table §5)

Replace table §5 wholesale with:

```
## 5. Null wording (until torsion ratified or §3.6 discharges it)

Outside-ambient exact divisors have e(c) UNDEFINED, not (0,0).
Every null therefore branches on the outside-ambient total
  P1-P3 lane:  outside_total = outside_ambient + w_zero_outside_ambient
  P4 merged:   outside_total = merged distinct-u count of
               (outside_ambient + ramified_outside_ambient) records
  combined:    outside_total = merged distinct-u count across lanes
               (never a sum of lane/shard counts; P4 overlaps P1-P3)
and cites it. "Span stays 5/7" / "no raising generator" without
the qualifier is permitted ONLY when outside_total=0 is cited in
the same sentence.

- P1/P2/P3a/P3b null, outside_total=0: "no raising unramified
  exact divisor in [cell] among squarefree, c0!=0, degree-in-range
  candidates (tested/skips as spec'd); reject_w_zero objects are
  exact torsion divisors side-scored as reported
  (w_zero_raising_by_e ...), reject_norm_zero objects are
  untested-as-divisors, logged for owed reconstruction if the
  ruling reverses; outside_ambient=0 and
  w_zero_outside_ambient=0."
- P1/P2/P3a/P3b null, outside_total>0: same first clause, then
  "; N exact divisors (outside_ambient=A main,
  w_zero_outside_ambient=B side) lie outside the exported ambient
  with e(c) undefined: no raising generator was found WITHIN the
  exported ambient, and span 5/7 is unchanged only within that
  ambient. This is not a proof that those N divisors are
  non-raising."
- Cell-null scope sentence (mandatory, both branches):
  "Nonsquarefree exact divisors in this cell are
  contract-excluded and were not shown non-raising;
  reject_nonsquarefree is an exact-stage count, not a cell total."
- P4 null: "the 959 canonical v factorisations' qualifying
  unramified divisors contain no raising generator within the
  exported ambient (merged, new and owned zero); ramified
  divisors side-scored separately (reject_ramified_full/partial,
  raising_ramified_by_e as reported); outside_total=N merged
  distinct u (main + ramified)." The words "within the exported
  ambient" may be dropped only if N=0 is cited.
- Combined P1-P4 null, outside_total=0: "no raising unramified
  generator in the union of cells; outside_total=0; span stays
  5/7, gap 2." Combined null, outside_total>0: "no raising
  unramified generator in the union of cells within the exported
  ambient; N merged distinct exact divisors have e(c) undefined
  outside the ambient, so span 5/7, gap 2 holds only within the
  exported ambient and those N divisors are unresolved, not
  non-raising."
- Upgrade to unqualified (dropping "unramified") only if §3.6
  census is complete and all-e=(0,0) with none outside ambient
  (cite census counts), or torsion is ratified against (cite side
  counts); upgrade to a span claim only via §3.5 rebucketing +
  verifier. Analytic counters (E1/E5 P4) and exact-stage counters
  (E5 P1-P3) are never quoted as cell totals or summed across
  lanes.
```

## Fix 2 — log-line count asserts + partial-block flush rule (table §§3.2, 4)

Append to table §3.2:

```
FLUSH RULE (pinned, no alternative): SIDE_RAMIFIED, LOG_NORM_ZERO
and LOG_REJECT lines are flushed per record as produced.
tested/counters are block-atomic (P1-P3) / v-atomic (P4). A
killed slot's log may therefore contain records from an uncounted
partial block/v. Every log line carries its block_id (P1-P3) or
global v index (P4). A record is COUNTED iff its block/v is in
the completed prefix reported by PROGRESS/RESULT; records from
the partial block/v are UNCOUNTED: they are valid merged evidence
(each was exact-stage verified before logging; LOG_NORM_ZERO
records are valid untested-candidate logs), deduplicated at merge
by u (SIDE_RAMIFIED), (lane,index,u) (LOG_NORM_ZERO), or
(lane,index,u,reason) (LOG_REJECT) against the resumed run's
re-logging of the same block/v, but they enter NO prefix counter
and NO prefix identity. RESULT emits, per prefix:
log_partial_uncounted_side, log_partial_uncounted_norm_zero,
log_partial_uncounted_reject (counts of uncounted lines in this
slot's log). §4's partition claim is about counters and COUNTED
lines only; at raw line level a killed slot's log does not
partition.
```

Append to table §4 identity block (asserted before RESULT;
failure = abort, no kill, no null):

```
LOG-COUNT ASSERTS (counted lines only, per completed prefix):
P1-P3:  #SIDE_RAMIFIED_counted   == w_zero_squarefree
        #LOG_NORM_ZERO_counted   == reject_norm_zero
        #LOG_REJECT_counted[reason=w_zero_nonsquarefree]
                                 == w_zero_nonsquarefree
        #LOG_REJECT_counted[reason=nonsquarefree]
                                 == reject_nonsquarefree
        #LOG_REJECT_counted[reason=reconstruct_empty]
                                 == reconstruct_empty
P4/shard segment:
        #SIDE_RAMIFIED_counted   == reject_ramified_full
                                  + reject_ramified_partial
        (P4 emits no LOG_NORM_ZERO / LOG_REJECT lines; E5/E1 are
         analytic-only, §1. If a P4 implementation logs rejects
         anyway, those lines are uncounted evidence and must use
         prefix LOG_REJECT_UNCOUNTED, never LOG_REJECT.)
RESULT field: log_asserts_ok=1 (emitted only if every assert
above passed; on failure abort before RESULT, no kill, no null).
```

## Fix 3 — analytic counters are per-`v` occurrence sums (table §1 E1/E5, §3.3, §4; P4 header)

Rename in P4 RESULT (old names banned in P4 output to prevent
denominator confusion with P1–P3): `reject_c0_zero_analytic` →
`reject_c0_zero_analytic_occ`, P4 `reject_nonsquarefree` →
`reject_nonsquarefree_analytic_occ`. Insert in table §1 after
note (a), and in the P4 header:

```
ANALYTIC OCCURRENCE COUNTS (P4 only): reject_c0_zero_analytic_occ
and reject_nonsquarefree_analytic_occ are sums over the completed
v of this shard segment of per-v formula/DP counts. The same u is
counted once per v (and per shard) under which it occurs. They
are OCCURRENCE counts, never distinct-divisor counts; the
distinct count is not computed and must not be inferred. Merged
quoting sums shard segments and labels the total
occ_over_<n>_completed_v (e.g. occ_over_959_v), never "divisors".
The two analytic counters overlap each other and overlap E2/E3:
never sum them with each other, with any partition counter, or
with P1-P3 reject_nonsquarefree (different denominator:
exact-stage candidates vs per-v analytic occurrences).
reject_nonsquarefree_analytic_occ per v
= prod(exp_i+1) - 2^{n_distinct} counts ALL nonsquarefree
divisors of v^2-f12, including deg>11, c0=0, and ramified ones:
it is not even an occurrence count of contract-shaped rejects
and must never be quoted as one.
reject_c0_zero_analytic_occ per v is the DP count of squarefree
subsets deg 1-11 containing the (at most one distinct)
zero-constant factor; occurrence-labelled as above.
```

## Fix 4 — P4 RESULT semantics pinned (table §1 E10, §4; P4 header)

Insert in table §4 after the P4/shard identity block, and in the
P4 header:

```
P4 RESULT SEMANTICS (per shard segment; all counters below are
SEGMENT-ONLY, covering exactly the completed v with shard-local
ordinals in [start, start+tested_segment)):
  tested_segment     = completed v in this segment.
  tested             = start + tested_segment (cumulative prefix
                       length; legacy field, defined this way).
  segment_start=start, segment_end_exclusive=start+tested_segment,
  counters_scope=segment.
  factorisations     = tested_segment (completed-v factorisations
                       used; pre-run calibration factorisations
                       and a subset-cap-aborted v are excluded;
                       the aborted v is reported via abort fields,
                       never in factorisations/tested).
  distinct_u         = qualifying_divisors = number of distinct-u
                       FIRST occurrences within this segment
                       (main + ramified + outside_ambient +
                       in_span + raising; the §4 partition).
  duplicate_in_shard = later occurrences within this segment only.
  raising identity (assert before RESULT):
    raising_new_P4 + raising_owned_P1 + raising_owned_P2
                   + raising_owned_P3 == sum(raising_by_e)
    raising_owned_P3 == raising_owned_P3a + raising_owned_P3b
  (raising_owned_P3a/P3b are new RESULT fields; owner record
  fields already distinguish P3a/P3b, fix 8.)
RESUME/MERGE: merge sums segment counters only over segments
that partition [0, shard_size) without overlap or gap; a prefix
claim requires segments partitioning [0, tested). Dedup state is
NOT carried across segments: a u first seen in an earlier segment
is a first occurrence again in a later segment, so cross-segment
and cross-shard duplicates exist in segment/shard-local counts by
design. Merged distinct-u counts (from records, dedup by exact u)
are the only quotable divisor/raising/side counts; shard/segment
counts are never summed into a distinct-u claim.
```

Replace table §1 E10 logged-record cell text "never
double-counted in any bucket, main or side" with:

```
counted once per shard segment at its segment-local first
occurrence; double-counting across shards/segments/lanes in local
counts is by design and is removed only by merged distinct-u
dedup (§4) — "never double-counted" holds only for merged counts
```

## Fix 5 — calibration objects in normal runs are counted (table §1 note (c))

Replace table §1 note (c) wholesale with:

```
(c) CALIBRATION COUNTING (pinned): pre-run gate checks are
uncounted (no tested, no bucket, no log record counted); the
same objects encountered again in the NORMAL run are counted
normally, exactly like any other candidate/divisor, and the gate
never substitutes for the normal-run encounter.
- P1: Phi7/Phi24, when reached in normal enumeration, count in
  tested and in_span (e=(0,0) expected; any other bucket is
  pipeline failure). Excluding them from either side of the §4
  identity is forbidden.
- P2/P3: out-of-lane Phi7/Phi24 gate is uncounted; in-space
  encounters follow the lane rules (Phi24 profile-skip counts in
  skips/E0 only, never tested; Phi7 is not in P2/P3 space). No
  other calibration exclusion exists in P2/P3.
- P4: gate factorisations of v=1 (idx 1), v=1+2y (idx 48),
  v=1+2y^2 (idx 144) are uncounted in every shard. In the normal
  run the OWNING shard counts each such v normally: tested,
  factorisations, qualifying_divisors, and its divisors
  (Phi3/Phi6/Phi7 and all composites) in
  in_span/raising_by_e/outside_ambient/ramified buckets per §2
  precedence, dedup by segment-local first occurrence.
  Non-owning shards check named factors at the gate only and emit
  no counters/records for these v. v=0 census (§3.6) is likewise
  counted normally by P4a, not as extra calibration.
- Assert: normal-run calibration encounters land in the buckets
  above; a calibration object missing from its normal-run bucket
  (or present twice) trips the §4/log asserts, it is never
  silently excluded from both sides.
```

## Fix 6 — `v=0` census completion/cap conditions (table §3.6; P4 header + merge)

Append to table §3.6:

```
CENSUS VALIDITY CONDITIONS (pinned): merged-E2 == census-set
equality, and the §5 empirical-mootness upgrade, are asserted
ONLY IF P4a completed v=0 in its normal run: census_v0_status=
complete, i.e. global index 0 is inside a completed segment
(tested covers it) and the subset DP count for v=0 did not exceed
the per-v subset cap (200,000; caps frozen, no raise authorised
by this table). P4a RESULT fields: census_v0_status in
{complete, cap_abort, not_reached, incomplete},
census_v0_subset_dp_count, census_v0_cap=200000.
- cap_abort at v=0 (v=0 factorises -f12; a plausible worst case
  for squarefree subsets deg<=11): merge PROCEEDS, merged E2 is
  reported as the observed subset only, census equality is NA
  (not failed, not passed), the empirical-mootness upgrade is
  FORBIDDEN, nulls keep the "unramified" qualifier, and closing
  the census is an owed decision (cap raise / alternate census
  route needs main-agent/Jason approval; this table authorises
  neither). A cap abort at v=0 does not abort merge and kills
  nothing.
- not_reached/incomplete: same NA treatment; equality asserted
  only once a later segment completes index 0.
- Unconditional direction (asserted at merge regardless of
  census status): every P1-P3 w_zero_squarefree u and every E3
  component g (all lanes) is squarefree, c0!=0, 1<=deg<=11, and
  divides f12 exactly; violation = accounting bug, abort merge.
  Only the converse (every census divisor appears in merged E2)
  needs census_v0_status=complete.
```

## Fix 7 — additivity caveat (table §3.5; merge header)

Replace the §3.5 sentence "so `e(c(u))=e(c(g))+e(c(u'))` is
checkable from records" clause with:

```
so e(c(u)) = e(c(g)) + e(c(u')) is checkable AT MERGE from the
merged distinct-u records (g from the side bucket, u' from the
main bucket, u from the P4 E3 side record), where the component
records may come from a different v, shard, segment, or lane than
the E3 record itself (duplicate_in_shard / cross-shard /
P1-P3-owned first records); it is not in general checkable from
the same v's shard RESULT counters. Check status per E3 record:
additivity_check in {pass, fail, na_outside_ambient,
na_missing_component}.
- If any of u, g, u' is outside ambient (e=NA_outside_ambient),
  the identity is NA, not a pipeline failure.
- If a component record is absent from merged accounting because
  its lane/shard/segment is incomplete, the check is
  na_missing_component, not a failure; it must be re-run when
  that accounting completes before any rebucketing/span claim.
- fail (all three e defined, records present, identity false) =
  pipeline failure: abort merge, no kill, no span number.
The only information the ramification convention can lose remains
e(c(g)), the full-ramified torsion question (ruling §§2-3).
```

## Fix 8 — dispatch gate + record fields + E1 complement (table §§3.7, 3.2, 1 note (b))

Replace table §3.7 wholesale with:

```
### 3.7 Dispatch gate

P4 "ratify before dispatch" downgrades to "ratify before quoting
a span number or an unqualified null" IFF the P4 script header
contains §§3.1-3.3 side scoring, split counters, partition +
log-count asserts (fix 2), RESULT semantics (fix 4), and census
fields (fix 6). P1-P3 dispatch likewise IFF each header contains
ALL of: w=0 side scoring (SIDE_RAMIFIED), LOG_NORM_ZERO logging
for every reject_norm_zero candidate, LOG_REJECT logging, the
screen-zero pin (gate item 0), and the §4 + log-count asserts.
LOG_NORM_ZERO is not optional: without it a reversed partial-
ramification ruling forces a P1-P3 rerun, which is exactly the
failure this gate exists to prevent. Missing any item: keep the
pre-dispatch gate — an unscored/unlogged discard makes the null
conditional in a way no later paperwork can repair.
```

Append to table §3.2 (record-field completions):

```
RECORD FIELDS (completed): P4 SIDE_RAMIFIED additionally carries
v_coeffs (exact, not only v_mod/global index), squarefree=1
explicit (asserted; P4 E2/E3 are squarefree by construction),
and owner in {P1,P2,P3a,P3b,P4_new} by the profile predicate in
order P1 (ternary deg 6-11) > P2 (sparse deg 5-11) > P3a (box-2
deg 6-7 excl. P1/P2) > P3b (box-2 deg 8 excl. P1/P2) > P4_new;
non-integer coeffs, deg<5, and every u matching no P1-P3 profile
are owner=P4_new. P1-P3 SIDE_RAMIFIED carries squarefree=1
explicit and the same owner field. LOG_REJECT carries lane,
block_id, index, u, reason in {w_zero_nonsquarefree,
nonsquarefree, reconstruct_empty}, squarefree flag, export
sha256, GRH=1 — same provenance fields as SIDE_RAMIFIED /
LOG_NORM_ZERO. LOG_NORM_ZERO additionally carries block_id.
```

Replace table §1 note (b)'s complement-adjacent E1 cell text
"deg>11: no counter, complement is representative" with:

```
deg>11: no counter. The complement subset is a representative
ONLY when it is nonempty, deg 1-11, and c0!=0 (and then it is
scored/bucketed on its own merits, ramified or not); when the
complement is empty or c0=0 (e.g. v=1: Phi23, complement y with
c0=0) those classes are contract-excluded and NOT covered by any
representative — do not quote the complement as covering them.
The contract exclusion itself stands under every ruling.
```

## What stands unchanged

Precedence (crack19 order), epistemic split, side bucket never
banks toward span/two-hit/kill, contract-vs-convention split,
counts/cells/shards/sha256, caps frozen, `delta_paid=0`,
`closes=0`, GRH=1, span 5/7. These amendments are header/table
text only: no script was written or run, no counter renamed in
any existing artefact (P4 scripts do not exist yet), and the
`_occ` renames in fix 3 apply to future P4 output only.

RESULT swarm116_t12_exclusion_fixes source=swarm116_t12_exclusion_review_8_fixes amendments=gate0_qr_mask_zero_pin,fix1_null_outside_ambient_branch_templates,fix2_log_count_asserts_partial_block_flush_uncounted_evidence,fix3_analytic_occ_rename_occurrence_labelling,fix4_P4_RESULT_segment_only_distinct_u_factorisations_raising_owned_identity,fix5_calibration_normal_run_counted_gate_uncounted,fix6_v0_census_complete_cap_abort_NA_conditions,fix7_additivity_na_outside_ambient_missing_component,fix8_dispatch_gate_LOG_NORM_ZERO_record_fields_E1_complement_limits exact_header_text=1 dispatchable_after_folding_all_8=1 pre_dispatch_gate_kept_without_fixes_1_to_3=1 GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: fix 4 forced a choice the review left open
  (cumulative vs segment-only counters); segment-only was chosen
  because dedup state is not carried across `--start` segments in
  any lane spec, so cumulative counters are unimplementable as
  spec'd — main agent should ratify or override explicitly.
  Fix 2 likewise pinned flush-per-record + uncounted-partial over
  buffer-to-block-end, to preserve killed-slot evidence.
- Guessed: nothing computational. Whether `v=0` subset count
  approaches the 200,000 cap and whether any census/outside-
  ambient divisor has `e≠(0,0)` remain empirical until P4a runs.
- Rule that would help: review fixes that offer implementer
  alternatives ("or buffer", "cumulative or segment") should be
  resolved to one pinned choice in the fixes note itself, as
  done here, before any script header is written — seventh
  recurrence of exclusion/calibration provenance friction in the
  t12 lanes.
