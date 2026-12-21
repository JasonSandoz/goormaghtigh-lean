# Run pronic — swarm6 5/10 execution card

Date: 2026-12-21. Scope: ONLY this file. Author ran no Lean, no git,
no heavy CAS. This is the run card main executes; payloads are
`drafts/exec_pronic_apply2.md`, `drafts/gate_pronic_exec.md`,
`drafts/apply_pronic_patch.md`, `drafts/pronic_hensel_exact.md`,
harness `drafts/impl_pronic_topo.py`. If this card and a payload
disagree, STOP and reconcile before running anything.

## Pre-state (re-measured at writing, deviation = STOP)

- `hensel_split.lean` absent (rename unapplied).
- `Q ≠ 0` count in `h2_pronic_complete_bhv.lean` = 0 (BHV repair
  unapplied; `BHVOddLehmerHyp` as quantified is false, Q=0
  counterexample — do not dispatch a check expecting green before
  the repair lands).
- Pronic19 needs no BHV (unconditional non-Wieferich kill); the
  general-k bridge draft is UNCHECKED with labelled
  `PronicCollapseInputs` owed and even-t uncovered.

## Run order (main only, one job)

1. A: `h2_check.sh` harness extension (exact patch in payload).
2. B: plain rename to `hensel_split.lean`, uncomment quad import,
   3 qadic edits. Hand edits only; copied bodies never edited.
3. BHV two hunks: insert `Q ≠ 0 →` at
   `h2_pronic_complete_bhv.lean:208-214`, call site
   `(pow_ne_zero 2 (by omega : y ≠ 0))`; regenerate/hand-patch the
   concatenated copy in the same commit.
4. Dispatch ONE GHA heavy-slot job running the topo harness
   (`impl_pronic_topo.py`, 12-module topo order, frozen per-module
   caps hensel/composite 1800, others 900) — fresh runners share
   no oleans, so parallel per-target dispatch cannot build the
   chain. Inner timeouts are the caps; job timeout is headroom
   only. Caps frozen: no in-slot raise, expiry recorded as expiry.
5. Axioms scratch check (`#print axioms` in scratch only, never in
   submission files): subset of {propext, Classical.choice,
   Quot.sound}; sorryAx = FAIL.
6. Same-turn fold: STATUS/plan/OBLIGATIONS/README/status sheet,
   stale-phrase grep, replacement work launched before reporting.

## Acceptance (conjunctive, parsed from slot.log artefact)

EXIT:0 + RESULT last line (`RESULT pronic_topo upto=<n> ok=<k>/<n>
fail=none`) + head sha + peak RSS + axioms standard-only + docs
fold. Missing RESULT = failure even if run conclusion is green.
Killed/timed-out run = inconclusive, shape fix before retry, never
retry the identical shape.

## Ceiling (quote whole)

PASS = elaboration prerequisite only. It closes no curve, does not
discharge `pronic_large_t`, BHV stays labelled OPEN-PUBLISHED,
even-t remains uncovered, H2 (R1.H2.R1.H1 Branch A first) remains
open, nothing is solved or uploadable to Left to Solve from this
lane. Commit/push only within Jason's approval scope; R3 held.

## Friction footer

- Trouble: this is the Nth pronic prep sheet (apply/gate/exec/run)
  with zero applied diffs and zero gate logs — prep:gate failure,
  same pattern as sage/oai/agents.md lanes this swarm.
- Rule (smallest fix): a run card expires after one swarm
  unexecuted; the next pronic artefact must be the applied diff +
  topo RESULT log or a dated STOP naming the blocker. A fifth
  pronic sheet is returned unstaffed.
- Measure: count pronic sheets vs pronic gate logs at next swarm
  review; keep rule only if ratio moves toward gate artefacts.
