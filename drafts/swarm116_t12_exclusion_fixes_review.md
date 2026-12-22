# swarm116 t12 exclusion fixes — audit review of gate 0 + 8 amendments

Date: 2026-12-21. Light read-only audit except this note: no
execution, git, Lean, GHA, or CAS. H2 OPEN; `delta_paid=0`,
`closes=0`, GRH labels whole. Audited
`swarm116_t12_exclusion_fixes.md` against
`swarm116_t12_exclusion_review.md` §1–§2,
`swarm116_t12_exclusion_table.md`, and the lane specs it folds
into (Planes, P1, P2P3, P4, `crack19.py` `qr_mask`).
Verdict: **substance correct, foldable after the corrections
below** — no amendment changes spaces, counts, caps, screen,
precedence, or span 5/7, and none scores a divisor. But three
items are wrong or under-pinned as written (fix 5 P3a Φ7,
fix 4 `distinct_u` parenthetical + unpinned RESULT fields,
fix 8 gate checklist not covering all 8 fixes), so the fixes
note's `dispatchable_after_folding_all_8=1` holds only once
those are corrected in the fold; a header passing fix 8's
§3.7 checklist verbatim could still lack fix 1/3/5 text.

## 1. Per-amendment verdicts

- **Gate 0 (QR screen passes 0): PASS with notation fix.**
  Correct that `w=0`/`Norm(w)=0` give determinant 0 at every
  screen prime and E2/E3 are then both screen-survivor counts
  and cell totals. But crack19's `qr_mask` is a *function*
  (`qr_mask(det,p)`, internal `table[0]=True`), so the pinned
  assert "`qr_mask[0]` is True" is not literally runnable
  against the reused code. Pin instead: assert
  `qr_mask(0,p)` for every screen prime `p` (or `table[0]`
  if the implementer materialises the table). Abort/no-kill/
  no-null on failure is right.
- **Fix 1 (null `outside_ambient` branching): PASS, two
  scope gaps.** Branching on `outside_total`, merged
  distinct-`u` (never lane sums) for P4/combined, the
  squarefree/`c0≠0`/degree-in-range cell wording, and the
  mandatory nonsquarefree sentence all satisfy review fix 1.
  Gaps: (i) the combined P1–P4 templates drop the
  nonsquarefree/contract scope sentence that is mandatory
  for cell nulls — "union of cells" must carry it too, or
  the combined null overclaims exactly as the cell null did;
  (ii) the upgrade sentence (drop "unramified" on census
  discharge or torsion ratified against) does not say the
  "within the exported ambient" qualifier is *retained*
  whenever `outside_total>0` — census discharge already
  requires none outside ambient, but ratified-against does
  not. Also no shard/segment-level P4 null template is
  given (only the merged 959 form); a single-shard null
  needs the same branching with segment `outside_total`.
- **Fix 2 (log-count asserts + partial-block flush): PASS,
  determination gaps.** Flush-per-record + counted-iff-in-
  completed-prefix + uncounted-partial-as-merged-evidence is
  a sound pinning of the review's either/or, and the assert
  identities are right (incl. P4 duplicate-precedence: a
  repeated ramified `u` in-segment is E10, so
  `#SIDE_RAMIFIED_counted = full+partial` holds).
  Gaps: (i) counted/uncounted determination at merge needs
  a pinned `PROGRESS` format carrying `block_id`/tested
  prefix (P1–P3) — none is specified, and `block_id` itself
  is never defined (block size is a header constant in
  P2P3 §4, so block boundaries differ per lane script);
  (ii) `log_partial_uncounted_*` as RESULT fields cannot
  exist for a hard-killed slot (no RESULT) — state merge
  computes them from `PROGRESS` + raw lines in that case;
  (iii) dedup keys `(lane,index,u[,reason])` need `lane` to
  distinguish P3b sign shards and `index` pinned global,
  else cross-shard key collisions; (iv) `HIT` and main
  divisor records (in-span/outside-ambient) get no flush
  rule, count assert, or partial-block status, yet fix 1's
  merged `outside_total`, fix 4's merged distinct-`u`
  counts, and fix 7's component lookup all presuppose those
  records exist and are merge-trustworthy. That record
  prefix/fields/flush/count-assert set is the one residual
  spec hole across fixes 1/2/4/7.
- **Fix 3 (analytic occurrence counts): PASS, fold map
  incomplete.** `_occ` renames, occurrence labelling,
  `occ_over_<n>_completed_v`, never-sum rules, and the
  E5-formula caveat (deg>11/`c0=0`/ramified included) are
  correct; summing over *completed* `v` correctly excludes
  a cap-aborted `v`. But the apply map renames only in P4
  RESULT: table §1 E1/E5 cells, §3.3 RESULT field list, and
  §4's parenthetical still name `reject_c0_zero_analytic` /
  P4 `reject_nonsquarefree`, so a literal fold leaves the
  table internally inconsistent — amend those three places
  too. Minor: "`prod(exp_i+1)-2^{n_distinct}` counts ALL
  nonsquarefree divisors" overstates by content/units/
  leading-coeff normalisation — it counts exponent-vector
  divisors of the distinct monic-normalised factors; and
  the nonsquarefree analytic counter does not overlap the
  E2/E3 *counters* (those are squarefree-only), only the
  ramified property. Neither affects the never-sum rule.
- **Fix 4 (P4 RESULT semantics): PASS-WITH-CORRECTIONS.**
  Segment-only counters + `tested=start+tested_segment`
  legacy cumulative is implementable and consistent with
  P4 §4's cumulative `tested`; dedup-not-carried and
  merged-distinct-only-quotable are right; raising-owned
  identity is exhaustive given fix 8's owner predicate
  (non-integer/deg<5/no-profile ⇒ `P4_new`).
  Corrections: (i) `distinct_u` parenthetical "(main +
  ramified + outside_ambient + in_span + raising)" double-
  counts if read as a sum — main already contains
  outside/in-span/raising; replace with the §4 partition
  verbatim (`in_span + Σraising_by_e + outside_ambient +
  reject_ramified_full + reject_ramified_partial`);
  (ii) "all counters below are SEGMENT-ONLY" enumerates
  only some fields — side sub-buckets
  (`ramified_in_span`, `raising_ramified_by_e`,
  `ramified_outside_ambient`), analytic `_occ`, and
  `side_raising_present` scope must be pinned segment-only
  explicitly; (iii) `last_global_index` and
  `complete_shard` (P4 §4 RESULT fields) are unpinned under
  resume: `complete_shard=1` must mean segment reached
  shard end, with shard completeness only via the merge
  partition rule, or a resumed tail segment will read as a
  complete shard. Main-agent ratification of segment-only
  (fixes friction footer) still owed as a decision, but it
  is the only implementable choice as spec'd.
- **Fix 5 (calibration counting): ONE ERROR + assert gap.**
  Gate-uncounted / normal-run-counted pinning is correct
  for P1 (Φ7/Φ24 in `in_span`) and P4 (owning shard counts
  `v=1` idx 1/P4b, `v=1+2y` idx 48, `v=1+2y^2` idx 144/P4a
  normally; non-owning shards gate-only — indices/shards
  verified against P4 §3.4). Error: "Φ7 is not in P2/P3
  space" is false for P3a — Φ7 is P1-profile and P3a must
  skip it, counted in m=6 `skip_P1_only` (P2P3 §3); only
  P2 (neither tested nor skip-counted) and P3b (deg 8)
  never meet it, and Φ24 is skip-counted in P2 and P3b-neg
  (`skip_both`), not P3a. As written the header assert
  would misstate P3a skips by one. Assert gap: "missing
  from its normal-run bucket trips the §4/log asserts" is
  not true — §4 identities hold if a calibration object is
  excluded from both sides, which is the exact failure
  review fix 5 flagged. Pin an explicit encounter assert
  conditional on the completed prefix covering the object's
  index/`v` (P1 Φ7/Φ24 indices; P4 owning-shard `v`), with
  P4 divisors allowed to land in `duplicate_in_shard` on
  segment-local dedup rather than `in_span`.
- **Fix 6 (`v=0` census conditions): PASS, merge-status
  pinning needed.** Complete/cap-abort/not-reached NA
  treatment, merge-proceeds on cap-abort, empirical-
  mootness forbidden without completion, and cap-raise as
  an owed decision are all correct. Pinning needed:
  (i) `census_v0_status` is per-segment — a resume segment
  (`start>0`) reporting `not_reached` must not override an
  earlier segment's `complete` at merge (any segment with
  `segment_start ≤ 0 < segment_end_exclusive` completed
  wins); "tested covers it" is ambiguous under cumulative
  `tested` and should be replaced by that segment-interval
  condition; (ii) `census_v0_subset_dp_count` should be
  defined as the P4 §2.4 qualifying-subset DP count the
  cap actually guards; (iii) the unconditional direction
  ("every E3 component `g` is squarefree") needs its
  premise stated — for P1–P3 nonsquarefree-`u`
  `LOG_NORM_ZERO` records it rests on `f12` being
  squarefree, cited nowhere in the table/fixes; either
  cite/prove that premise in the header or restrict the
  assert to squarefree-`u` records (all P4, flagged P1–P3).
- **Fix 7 (additivity caveat): PASS.** Merge-time check,
  `na_outside_ambient` / `na_missing_component` vs `fail`
  split, re-run-before-rebucketing, and abort-on-fail are
  exactly review fix 7. Minor: pin merge RESULT counts by
  `additivity_check` status, so an all-NA merge cannot be
  quoted as a passed check.
- **Fix 8 (dispatch gate + record fields + E1 complement):
  PASS-WITH-CORRECTIONS.** `LOG_NORM_ZERO` mandatory in the
  P1–P3 gate, owner predicate with P3a/P3b/`P4_new` split,
  `LOG_REJECT` provenance fields, `LOG_NORM_ZERO`
  `block_id`, and the complement-representative limits
  (nonempty, deg 1–11, `c0≠0`; `v=1` Φ23/`y` example
  correct) all satisfy review fix 8. Corrections:
  (i) the §3.7 gate checklist does not include fix 1 null
  templates, fix 3 `_occ` renames, fix 5 calibration
  counting, or fix 8's own record fields (either lane), so
  passing the gate as written does not guarantee "all 8
  folded" — extend the checklist to enumerate every fix's
  header text per lane; (ii) apply-map mislabel: the
  complement sentence lives in the §1 E1 table cell, not
  note (b) (string is unique, so findable, but fix the
  pointer); (iii) P4 `SIDE_RAMIFIED` adding `v_coeffs`
  should state `v_mod` is retained alongside (table §3.2),
  and segment identity (`segment_start`/shard-local
  ordinal) must be on the record for fix 2's counted
  determination — table §3.2 has the ordinal, fix 8 should
  not silently drop it.

## 2. What stands unchanged

Precedence (crack19 order), epistemic split, side bucket
never banks toward span/two-hit/kill, contract-vs-convention
split, counts/cells/shards/sha256, caps frozen (incl. the
200,000 subset cap), screen, `delta_paid=0`, `closes=0`,
GRH=1, span 5/7. The fixes note correctly claims no script
written/run and `_occ` renames applying to future P4 output
only. With the §1 corrections folded (fix 5 Φ7/P3a, fix 4
parenthetical + field scope, fix 8 gate checklist, plus the
minor pinnings), dispatch need not wait for the torsion
ruling; without fixes 1–3 the pre-dispatch gate stays
(review §3), and without the fix 5 correction P3a's skip
assert is wrong by construction.

RESULT swarm116_t12_exclusion_fixes_review source=swarm116_t12_exclusion_fixes gate0=pass_qr_mask_notation_fix fix1=pass_combined_scope_and_upgrade_qualifier_gaps fix2=pass_progress_blockid_hit_divisor_record_gaps fix3=pass_rename_fold_map_incomplete fix4=pass_with_corrections_distinct_u_parenthetical_field_scope_complete_shard fix5=error_Phi7_P3a_skip_assert_gap fix6=pass_segment_status_merge_pinning fix7=pass fix8=pass_with_corrections_gate_checklist_incomplete dispatchable_after_corrected_fold=1 GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: cross-checking fix 5/fix 4 against P2P3/P4
  lane text rather than the table alone — both errors
  (P3a Φ7 skip, cumulative-vs-segment RESULT fields) are
  invisible from the exclusion table, which is where the
  fixes note was written from.
- Guessed: nothing computational. Whether `f12` squarefree
  is already established somewhere in-repo (fix 6 premise)
  was not verified beyond the t12 lane specs; whether
  `v=0` approaches the subset cap remains empirical.
- Rule that would help: every fixes note's apply map gets
  a grep-checkable list of every existing occurrence of a
  renamed/replaced string (fix 3 renames, fix 8 complement
  pointer), and every dispatch-gate checklist enumerates
  the fixes it gates on by number — eighth recurrence of
  exclusion/calibration provenance friction in the t12
  lanes.
