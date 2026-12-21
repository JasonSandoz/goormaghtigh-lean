# Apply pronic patch — swarm3 3/10 execution card

Date: 2026-12-21. Scope: this sheet only; author ran no
Lean/git/heavy CAS. Main agent applies by hand (no
`git apply`: `drafts/pronic_hensel_patch.md` is corrupt,
swarm79). Payloads, swarm79 wins on conflict:
`drafts/swarm80_pronic_edits.md`,
`drafts/pronic_hensel_exact.md`,
`drafts/h2_check_extension_apply.md`,
`drafts/impl_pronic_topo.py` (topo harness skeleton).

## Pre-state re-verified at writing (light grep, 2026-12-21)

- No `hensel_split.lean`; `hensel_split_full.lean` 2050
  lines, quad import still commented at :12
  (`-- import quad_ideal_bridge ...`): rename NOT applied.
- `h2_check.sh` 43 lines: extension NOT applied.
- `Q ≠ 0` count in `h2_pronic_complete_bhv.lean`: 0.
  `BHVOddLehmerHyp.odd_ne_pm_one` at :209 still lacks
  `Q ≠ 0 →`; as quantified it is FALSE
  (counterexample (R,Q,ℓ)=(−1,0,15)). Call site :231
  `hBHV.odd_ne_pm_one M (y ^ 2) ℓ` unpatched.
- Stale `import qadic_aligned` still in
  `composite_certs.lean:5`, `composite_helpers.lean:8`,
  `h2_trackB_ruleB.lean:10`.
Any deviation at apply time = partial apply: STOP, diff
against payload docs, never stack a second apply.

## Apply order (main only, hand edits, anchors re-grepped)

1. **A — harness extension** verbatim per
   `drafts/h2_check_extension_apply.md` (extraction
   asserts, backup, `.gitignore=.h2build/`, lint
   exactness). First, so every later check has a harness.
2. **B — rename**: plain `mv hensel_split_full.lean
   hensel_split.lean` (zero importer edits: 7 files
   already `import hensel_split`); uncomment
   `import quad_ideal_bridge` at :12; three
   `qadic_aligned` → `qadic_aligned_jay` import edits
   (files above); text refs README:2485,
   OBLIGATIONS:2293-2294, h2_free_aligned:14
   (line numbers unchanged by rename).
3. **BHV repair, two hunks**: insert `Q ≠ 0 →` in
   `odd_ne_pm_one` (:208-214 region) and pass
   `(pow_ne_zero 2 (by omega : y ≠ 0))` at call site
   :231; regenerate/hand-patch the concatenated copy
   identically. Pronic19 needs no BHV (unconditional
   non-Wieferich kill) — do not touch it.
4. **General-k bridge** (`drafts/pronic_general_k_exact.md`,
   555 lines/36 thm, UNCHECKED, labelled
   `PronicCollapseInputs` owed, even-t uncovered):
   check only after rename checks pass.

## Venue + checks (GHA parallel, dep oleans named)

GitHub heavy-slot runners (15 GiB, per-target parallel)
are the venue; local B+D gate is not. Caveat: fresh
runners share no local-dep oleans (quad_ideal_bridge,
hensel_split, qadic_aligned_jay, small_bases), so an
importer dispatched directly fails missing-olean.
Use `drafts/impl_pronic_topo.py` (12-module topo order,
frozen per-module caps, RESULT last line) in ONE job,
or extend the workflow with a topo build step — record
choice in dispatch log. Serialized topo order:
quad → hensel → small_bases → qadic_jay → free_kills →
engine → ruleB → helpers → closed → composite → bridge.

Acceptance per check: slot.log EXIT:0 + RESULT where
the harness emits one (missing RESULT = failure, GP/Lean
green alone ≠ pass) + head sha + peak RSS folded into
STATUS/plan/OBLIGATIONS same turn; axioms scratch
standard-only ({propext, Classical.choice, Quot.sound})
for BHV/general-k. Rollback = inverse edits in
`drafts/pronic_hensel_exact.md`.

## Ceiling — what this does NOT do

Rename/extension/BHV-repair close no curve and discharge
no `pronic_large_t`; BHV stays a labelled published
hypothesis (OBLIGATIONS row 24, OPEN-PUBLISHED), pronic
closure stays conditional on it. Nothing here is a
solved leaf/reduction; nothing uploads to Left to Solve.

## Friction footer
- 20+ pronic sheets stacked over zero applied edits:
  next artefact must be the applied rename diff + a gate
  log, or a dated STOP — not another checklist.
- Venue changed mid-plan (local balloon → GHA parallel)
  while dep-olean persistence went unnamed: every apply
  card names venue + dep-olean handling per file.
- Corrupt `git apply` payload burned a cycle: hand edits
  only, anchors re-grepped at apply minute, pre-state
  counts (0 `Q ≠ 0`, 43-line harness) asserted first.
