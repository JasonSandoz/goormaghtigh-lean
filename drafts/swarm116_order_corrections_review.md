# swarm116 — order corrections review

2026-12-21 ~15:48 PST. Light read-only audit; this note is the only
write. No edits to targets/order, no git, no Lean, no GHA/dispatch.
Reviewed: `drafts/swarm116_order_corrections_draft.md` (15
FIND-REPLACE pairs) against its target
`drafts/swarm116_apply_order_amendments.md` at local HEAD `850d710`.
H2 OPEN, closes=0, delta_paid=0. Nothing here applies/dispatches/banks.

## Verdict: APPLY-READY (2 cosmetic nits, no blockers)

All 15 FIND blocks occur **verbatim exactly once** in the target
(machine-counted, pairs 1–15 in draft order: correction 1 = pairs
1–5, correction 2 = pair 6, correction 3 = pairs 7–11, correction
4 = pairs 12–13, correction 5 = pair 14, RESULT honesty = pair
15). No REPLACE block is already present (count 0 each).
Sequential in-memory application of all 15 succeeds with no pair
invalidated by an earlier replacement; afterwards the only
surviving `6× OAI` / `:42–214` strings are the intentional
historical mentions inside the new correction-5 / refutation text,
and `6×1800`, `6-module`, `paste42`, `blockers_fixed=4`,
`never built standalone` are all gone.

## Anchors re-verified from source files (not from sheets)

- `.github/workflows/heavy-slot.yml:100` loop tokens = 7, in order
  `Cyclic/Cover Cyclic/Global Jets Cyclic/Local Jets/Valuation
  Jets/Algebra Jets/Cast` — `Cyclic/Local` IS built standalone,
  4th. Sha lines `:89–95` = 7, same 7 files (incl.
  `Cyclic/Local.lean` :91). Per-module `timeout 1800` at :103,
  `OAI $m EXIT:0` echo at :104 → 7× OAI EXIT:0 is the correct
  acceptance count; correction 1 is right and B2 was a false
  blocker.
- `drafts/swarm116_dispatch_queue.md:66` already says `7× OAI
  EXIT:0` (its only ×-count) — pair 3's "do not edit/mark
  superseded" is correct; pair 14's step-9 carve-out matches.
- Arithmetic pair 6: 7×1800 s = 12600 s = 210 min > Q2 180-min job
  cap, before the 3600 s inner target — correct as stated.
- `drafts/swarm110_coleman_labels_draft.md`: fence :40,
  `MAIN_LABELS = {` :41, `MAIN_DECISIONS = {` :124, final `}`
  :214, closing fence :215. Slice :41–214 `compile()`s clean and
  defines exactly `MAIN_LABELS` + `MAIN_DECISIONS` (matching the
  `gen_t8_promotion.py:150–164` stub range it replaces); slice
  :42–214 raises `IndentationError` as claimed. Correction 3 is
  right and B3 was a false blocker.
- `drafts/gen_t8_promotion.py`: `MAIN_LABELS = {` :150,
  `def emit_fused():` :543 — pair 12/13's naming of the gen file
  itself in commit G is grounded; omitting it would indeed push
  the stub generator.
- Pair 15 RESULT honesty (`blockers_fixed=2_B1_B4
  blockers_refuted=2_B2_B3`) is consistent with the above: B2/B3
  refuted, not fixed.

## Nits (fix on apply or accept; neither blocks)

1. Pair 7's REPLACE leaves `py_compile preflight` in the amendment
   map (target line 18 after application), while pairs 9–10 switch
   step 7 / commit E to in-memory `compile()` (py_compile only with
   cache cleanup). Map and step text disagree on the default;
   main should align the map wording when applying, else a reader
   following the map re-creates the `__pycache__` hazard pair 9
   exists to avoid.
2. Pair 12's REPLACE reads "after push, verify E's labels present
   at H2 … Push, record head H2, confirm `ls-remote` = H2" — push
   is mentioned before it is instructed. Harmless if read whole,
   but the verify-at-H2 check logically sits after
   record/confirm; main may reorder the two sentences on apply.

## Not verified in this lane

Correction 6 keep-list contents (B1 `Nat.lt_or_ge` block, 18282 B
pin, step-0 ledger, C1 envelope, forward-quote file set for
`bea56a38…`) — out of scope here, main-held as the draft states.
Remote head / run state, fused + interface exact paths (named at
commit G per pair 12/13). No compilation of any Lean, no dispatch.

RESULT swarm116_order_corrections_review verdict=apply_ready pairs=15of15_FIND_verbatim_unique replace_absent=15of15 sequential_apply=in_memory_ok anchors=workflow7_sha7_dispatchQ2_7x_correct_fence40_41_124_214_215_emit_fused543 nits=2_cosmetic blockers=0 edits=0 git=0 lean_run=0 gha_run=0 closes=0 H2_open EXIT:0

## Friction footer

- Trouble: none new in-lane; the draft's own friction rules
  (recount from emitting file, fixed-vs-refuted RESULT) held up
  under independent recount — every number in the 15 pairs traced
  to a counted artefact. Rule: keep requiring that trace; this
  review is the measure (15/15 pairs, 6/6 anchors re-derived).
- Trouble: pair 7 shows a correction can fix the step text and
  leave its own map row stale in the same sheet. Rule: when a
  FIND-REPLACE set touches a procedure, grep the simulated result
  for the old procedure's keywords (`py_compile` here) and
  classify each survivor intentional vs stale before declaring
  apply-ready. Measure: zero unclassified keyword survivors.
- Guessed: nothing load-bearing. Measured in-lane: FIND/REPLACE
  counts, sequential application, loop/sha/fence line numbers,
  paste-slice compile both ways, 7×1800 arithmetic. Not verified:
  correction-6 keep-list, remote state, Lean compilation.
