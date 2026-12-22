# swarm116 — order corrections: 2-nit fixes (exact FIND-REPLACE)

2026-12-21 ~15:50 PST. Light read-only audit; this note is the only
write. No edits to targets/order, no git, no Lean, no GHA/dispatch.
Source: the 2 cosmetic nits in
`drafts/swarm116_order_corrections_review.md` (verdict apply-ready,
15/15 pairs, blockers=0). Target:
`drafts/swarm116_apply_order_amendments.md` **after** the 15
FIND-REPLACE pairs in `drafts/swarm116_order_corrections_draft.md`
are applied — both FIND blocks below are verbatim text created by
pairs 7 and 12, so they do not exist in the pre-correction target
(count 0 each, machine-checked) and must not be applied before the
15 pairs. Equivalent alternative for main: substitute each REPLACE
below into the corresponding draft pair's REPLACE block before
applying the 15, then skip this sheet. Apply one way only, not
both. H2 OPEN, closes=0, delta_paid=0. Nothing here
applies/dispatches/banks.

Verified in-lane by simulating all 15 pairs in memory on the target
at local HEAD `850d710`, then checking these 2 pairs against the
simulated result: each FIND occurs verbatim exactly once, each
REPLACE is absent, sequential application succeeds.

## Nit 1 — amendment map: align preflight default with step 7 / commit E

Review nit: pair 7's REPLACE leaves bare `py_compile preflight` in
the amendment map, while pairs 9–10 make in-memory `compile()` the
default (py_compile only with cache cleanup) in step 7 and commit
E. Fix mirrors commit E's exact wording in the map row.

FIND (amendment map, post-pair-7):
```
| B3/4 | t8 paste :41–214 + py_compile preflight (B3 refuted as blocker: fence :40/:215; :42–214 drops `MAIN_LABELS = {` → IndentationError) | step 7 |
```
REPLACE:
```
| B3/4 | t8 paste :41–214 + in-memory compile preflight (or py_compile + cache cleanup) (B3 refuted as blocker: fence :40/:215; :42–214 drops `MAIN_LABELS = {` → IndentationError) | step 7 |
```

Post-fix `py_compile` survivors in the simulated sheet: 3, all
intentional and all qualified as fallback-with-cleanup — amendment
map (this row), step 7 ("if `python3 -m py_compile` is used
instead, delete the `__pycache__`…"), commit E ("or py_compile +
cache cleanup"). Zero unqualified survivors; map, step, and commit
table now name the same default.

## Nit 2 — step 7.5: instruct push/record/confirm before verify-at-H2

Review nit: pair 12's REPLACE mentions "after push, verify E's
labels present at H2" before instructing "Push, record head H2,
confirm `ls-remote` = H2". Fix reorders to the logical sequence
(push → record H2 → confirm `ls-remote` = H2 → verify E labels at
H2 → re-run dedupe) with no other wording change; the following
line (`step-0 ledger dedupe. NO step-8 dispatch before this`) is
unchanged and still reads correctly after "and re-run".

FIND (step 7.5, post-pair-12):
```
>    "fused emission + any interface byte change"). G stacks on
>    E (E pushed only as G's ancestor): after push, verify E's
>    labels present at H2 (not just `ls-remote` = H2). Push,
>    record head H2, confirm `ls-remote` = H2, re-run
```
REPLACE:
```
>    "fused emission + any interface byte change"). G stacks on
>    E (E pushed only as G's ancestor). Push, record head H2,
>    confirm `ls-remote` = H2, then verify E's labels present
>    at H2 (not just `ls-remote` = H2), and re-run
```

Post-fix check on the simulated sheet: `after push, verify`
count = 0; token order in the segment is Push/record <
confirm `ls-remote` < then verify (machine-checked indices).

RESULT swarm116_order_nits_fixes nits=2 find_replace_pairs=2_both_FIND_verbatim_unique_post15 replace_absent=2of2 sequential_apply=in_memory_ok py_compile_survivors=3_all_qualified_fallback after_push_verify=0 apply_after_15_pairs_or_fold_into_draft_pairs_not_both edits=0 git=0 lean_run=0 gha_run=0 closes=0 H2_open EXIT:0

## Friction footer

- Trouble: nit-fix FIND blocks exist only in the post-15-pairs
  text, so a main applying sheets out of order gets count-0 FINDs
  and may misread them as stale. Rule: any FIND-REPLACE sheet
  whose FINDs are created by an earlier sheet states the
  precondition and the pre-state count in its header (done above:
  count 0 pre-correction, count 1 post), plus the fold-in
  alternative with a not-both warning. Measure: zero count-0
  surprises at apply time.
- Trouble: none else new; the review's own proposed rule (grep the
  simulated result for the old procedure's keywords and classify
  survivors) is what nit 1's fix was checked with — `py_compile`
  survivors went 1 unqualified + 2 qualified → 3 qualified.
  Keep that rule; this sheet is its first application.
- Guessed: nothing load-bearing. Measured in-lane: 15-pair
  simulation, FIND/REPLACE counts pre/post, `py_compile` survivor
  classification, push/record/confirm/verify token order. Not
  verified: anything about the underlying order's execution
  (remote state, dispatch, Lean) — main-held, unchanged by these
  cosmetic fixes.
