# Exec pronic apply2 — swarm5 5/10 main-execution packet

Date: 2026-12-21. Scope: this sheet only; author ran no
Lean/git/heavy CAS. Supersedes stacking: payloads are
`gate_pronic_exec.md`, `apply_pronic_patch.md`,
`pronic_hensel_exact.md`, `impl_pronic_topo.py`. This is
the last pronic sheet before the applied diff; main
executes from here, no further checklist is staffed.

## Pre-state re-measured at writing (re-assert at exec)

- `hensel_split.lean` absent, `hensel_split_full.lean`
  present (rename unapplied).
- `h2_check.sh` = 43 lines (extension unapplied).
- `Q ≠ 0` count in `h2_pronic_complete_bhv.lean` = 0
  (BHV repair unapplied; `odd_ne_pm_one` FALSE as
  quantified, counterexample (R,Q,ℓ)=(−1,0,15)).
- `import qadic_aligned` in exactly `composite_certs.lean`,
  `composite_helpers.lean`, `h2_trackB_ruleB.lean`.
Any deviation at exec minute = partial apply: STOP, diff
against payloads, never stack a second apply.

## Apply (main only, hand edits, no `git apply`)

1. A: `h2_check.sh` extension verbatim from
   `h2_check_extension_apply.md`; rollback inverse named
   in `pronic_hensel_exact.md`.
2. B: `mv hensel_split_full.lean hensel_split.lean`,
   uncomment quad import (:12), 3 qadic import edits,
   text refs. Plain mv, no history rewrite.
3. BHV two hunks: insert `Q ≠ 0 →` in `odd_ne_pm_one`
   (`h2_pronic_complete_bhv.lean:208-214` region) and
   `(pow_ne_zero 2 (by omega : y ≠ 0))` at the call site;
   concatenated copy patched identically. Pronic19
   untouched (unconditional non-Wieferich kill, no BHV).
4. Commit/push within Jason approval scope, then check.

## Check venue + acceptance (conjunctive)

GHA heavy-slot one job via `impl_pronic_topo.py`
(fresh runners share no dep oleans; direct importer
dispatch fails missing-olean). Topo: quad → hensel →
small_bases → qadic_jay → free_kills → engine → ruleB →
helpers → closed → composite → bridge; per-module caps
frozen (hensel/composite 1800, others 900), no raise.
General-k bridge (555 lines/36 thm, UNCHECKED,
`PronicCollapseInputs` owed, even-t uncovered) checked
only after rename chain passes; labels travel whole.

PASS requires ALL: artefact slot.log `EXIT:0` + harness
`RESULT` line (missing RESULT = failure, green ≠ pass) +
head sha + peak RSS + axioms scratch ⊆ {propext,
Classical.choice, Quot.sound} for BHV/general-k +
STATUS/plan/OBLIGATIONS fold same turn. First failing
module stops chain; record verbatim; no same-shape retry
without named fix; no cap extension in-slot.

## Ceiling

PASS closes no curve, discharges no `pronic_large_t`;
BHV stays OPEN-PUBLISHED, pronic closure conditional.
No leaf/reduction solved; nothing uploads to Left to
Solve from this packet.

## Friction footer
- 20+ pronic sheets, zero applied edits: this packet
  expires after one swarm; next artefact must be applied
  diff + gate slot.log or dated STOP naming blocker.
- Venue/dep-olean named per file in every exec brief;
  GHA parallel ≠ dep-olean sharing.
- Hand edits only (corrupt-payload precedent); anchors
  and pre-state counts re-asserted at exec minute.
