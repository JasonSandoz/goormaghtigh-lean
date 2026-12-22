# swarm116 — order nits fixes review (2 pairs, post-15 simulation)

2026-12-21 ~15:51 PST. Light read-only audit; this note is the only
write. No edits to targets/order, no git, no Lean, no GHA/dispatch.
Reviewed: `drafts/swarm116_order_nits_fixes.md` (2 FIND-REPLACE
pairs for the 2 cosmetic nits in
`drafts/swarm116_order_corrections_review.md`) against
`drafts/swarm116_apply_order_amendments.md` after simulating all
15 pairs in `drafts/swarm116_order_corrections_draft.md` in memory.
H2 OPEN, closes=0, delta_paid=0. Nothing here
applies/dispatches/banks.

## Verdict: APPLY-READY (after the 15 pairs, or folded in — not both)

Independent re-simulation, machine-counted:

- Precondition re-derived, not trusted: all 15 draft FINDs occur
  verbatim exactly once in the current target, all 15 REPLACEs
  absent (count 0), sequential in-memory application of the 15
  succeeds with no pair invalidated.
- Both nit FINDs: count 0 in the pre-correction target, count 1
  verbatim in the post-15 simulated text; both nit REPLACEs count
  0 post-15. Sequential application of the 2 nit pairs on the
  post-15 text succeeds; afterwards each FIND count = 0, each
  REPLACE count = 1. The sheet's stated precondition (must not be
  applied before the 15) is correct and necessary.
- Provenance exact: nit 1's FIND is byte-identical to draft
  pair 7's REPLACE (amendment-map B3/4 row); nit 2's FIND occurs
  exactly once inside draft pair 12's REPLACE (step 7.5 tail).
- Fold-in alternative verified equivalent, not just plausible:
  substituting each nit REPLACE into pair 7 / pair 12's REPLACE
  block and applying the modified 15 yields byte-identical output
  to applying 15 then the 2 nit pairs. After fold-in, both nit
  FINDs count 0 — so applying both ways fails loudly at count 0
  rather than double-editing; the not-both warning is sound.

## Nit-by-nit check

1. **Map preflight wording.** Post-15, `py_compile` occurs 3×:
   map row (bare `py_compile preflight`, the stale one), step 7
   ("if `python3 -m py_compile` is used instead, delete the
   `__pycache__`…"), commit E ("or py_compile + cache cleanup").
   Post-nit, still 3 occurrences, all qualified fallback-with-
   cleanup; the map row now carries commit E's exact phrase
   `in-memory compile preflight (or py_compile + cache cleanup)`
   (phrase count 2 post-nit: map + commit E). Map, step, and
   commit table name the same default. Zero unqualified survivors.
2. **Step 7.5 order.** Post-15 `after push, verify` count = 1;
   post-nit = 0. Token order in the rewritten segment
   (machine-checked indices): `Push, record head H2` <
   `confirm ls-remote = H2` < `then verify E's labels present
   at H2 (not just ls-remote = H2)` < `and re-run`, flowing into
   the unchanged next line `step-0 ledger dedupe. NO step-8
   dispatch before this` (present verbatim pre- and post-nit).
   Diff vs post-15 text is confined to the 2 intended hunks
   (map line 18; step 7.5 lines ~199–201) — no collateral change.

## Not verified in this lane

Anything about executing the underlying order (remote head/run
state, dispatch, Lean, fused/interface paths) — main-held,
unchanged by these cosmetic fixes, as the fixes sheet states.

RESULT swarm116_order_nits_review verdict=apply_ready_after15_or_foldin_not_both pairs=2of2_FIND_verbatim_unique_post15 find_pre15=0of2 replace_absent_post15=2of2 sequential15_then2=in_memory_ok foldin_identical_to_sequential=1 py_compile_survivors_postnit=3_all_qualified after_push_verify_postnit=0 diff_hunks=2_intended_only blockers=0 edits=0 git=0 lean_run=0 gha_run=0 closes=0 H2_open EXIT:0

## Friction footer

- Trouble: none new in-lane; the fixes sheet's own rules
  (state precondition + pre-state count for FINDs created by an
  earlier sheet; grep simulated result for old-procedure keywords
  and classify survivors) both held under independent re-run —
  precondition counts and `py_compile` survivor classification
  reproduced exactly. Keep both rules; this is their second
  consecutive clean application.
- Trouble: the fold-in alternative was asserted equivalent in the
  fixes sheet but not machine-checked there. Rule: when a sheet
  offers two apply paths, reviewer checks byte-identity of both
  paths and that double-application fails at count 0 (done above:
  identical, FINDs 0 after fold-in). Measure: zero apply-path
  divergences reaching main.
- Guessed: nothing load-bearing. Measured in-lane: 15-pair and
  2-pair FIND/REPLACE counts pre/post, sequential application,
  fold-in byte-identity, `py_compile` survivors, push/record/
  confirm/verify token order, 2-hunk diff confinement. Not
  verified: order execution, remote state, Lean — main-held.
