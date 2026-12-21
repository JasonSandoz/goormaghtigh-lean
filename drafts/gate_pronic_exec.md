# Gate pronic exec — swarm4 5/10 execution gate card

Date: 2026-12-21. Scope: this sheet only; author ran no
Lean/git/heavy CAS. Payloads: `drafts/apply_pronic_patch.md`
(apply order + pre-state), `drafts/pronic_hensel_exact.md`,
`drafts/swarm80_pronic_edits.md`, `drafts/impl_pronic_topo.py`.
Main agent executes; this card is the gate, not the apply.

## Gate 0 — pre-state asserts (any failure = STOP, no apply)

Re-grep at the exec minute; do not trust sheet-time counts:

- `hensel_split.lean` absent; `hensel_split_full.lean`
  present, quad import still commented at :12.
- `h2_check.sh` still 43 lines (extension unapplied).
- `Q ≠ 0` count in `h2_pronic_complete_bhv.lean` = 0;
  `odd_ne_pm_one` still unrepaired (FALSE as quantified,
  counterexample (R,Q,ℓ)=(−1,0,15)).
- `import qadic_aligned` still in exactly
  `composite_certs.lean`, `composite_helpers.lean`,
  `h2_trackB_ruleB.lean`.
Deviation = partial apply already landed: diff against
payload docs, never stack a second apply on top.

## Exec sequence (main only, hand edits, no `git apply`)

1. A harness extension verbatim (`h2_check_extension_apply.md`).
2. B rename `mv hensel_split_full.lean hensel_split.lean`,
   uncomment quad import, 3 qadic import edits, text refs.
3. BHV two hunks: `Q ≠ 0 →` in `odd_ne_pm_one` +
   `(pow_ne_zero 2 (by omega : y ≠ 0))` at call site;
   concatenated copy patched identically. Pronic19
   untouched (unconditional non-Wieferich kill).
4. General-k bridge check only after rename checks pass
   (555 lines/36 thm, UNCHECKED, `PronicCollapseInputs`
   owed, even-t uncovered — labels travel whole).

## Check venue + acceptance (conjunctive, per module)

GHA heavy-slot, one job via `impl_pronic_topo.py` topo
harness (fresh runners share no dep oleans; direct
importer dispatch = missing-olean failure). Order:
quad → hensel → small_bases → qadic_jay → free_kills →
engine → ruleB → helpers → closed → composite → bridge.
Frozen per-module caps; no in-slot raise.

PASS requires ALL of: slot.log `EXIT:0` + harness
`RESULT` line (missing RESULT = failure; green alone ≠
pass) + head sha + peak RSS in artefact + axioms
scratch ⊆ {propext, Classical.choice, Quot.sound} for
BHV/general-k + STATUS/plan/OBLIGATIONS fold same turn.
Failure routing: first failing module stops the chain;
record verbatim, rollback = inverse edits in
`pronic_hensel_exact.md`; no cap extension, no retry of
same shape without a named fix.

## Ceiling — what PASS does not buy

Rename/extension/BHV-repair close no curve, discharge
no `pronic_large_t`; BHV stays labelled OPEN-PUBLISHED,
pronic closure conditional on it. No leaf/reduction
solved; nothing uploads to Left to Solve from this gate.

## Friction footer
- Pronic lane has stacked 20+ sheets over zero applied
  edits: next artefact in this lane must be the applied
  diff + gate slot.log, or a dated STOP naming the
  blocker — another checklist returns unstaffed.
- Venue/dep-olean handling must be named per file in
  every exec brief (GHA parallel ≠ dep-olean sharing).
- Corrupt patch payload precedent: hand edits only,
  anchors + pre-state counts re-asserted at exec minute.
