# swarm8 7/10 — pronic fold / exec trigger (2026-12-21)

Scope ONLY this file. NO Lean/git/heavy CAS run by author.

## Pre-state re-measured at writing (head `0e7d291`)

- `hensel_split.lean` **absent** (rename unapplied).
- `Q ≠ 0` count in `h2_pronic_complete_bhv.lean` = **0** (BHV repair
  unapplied; `BHVOddLehmerHyp` as quantified remains false, Q=0
  counterexample).
- Prior sheets in lane: `pronic_hensel_exact.md` (272 lines, exact
  patches), `apply_pronic_patch.md`, `gate_pronic_exec.md`,
  `exec_pronic_apply2.md`, `do_pronic.md`, `impl_pronic_topo.py`
  (12-module topo harness skeleton, `--check-only` refuses rc=2
  while rename absent — correct fail-closed behaviour).

## Fold (what is settled, quote whole)

- Pronic19 needs no BHV: unconditional non-Wieferich kill.
- Orientation: 134 = 38 k-split + 88 u-order + 8 patterns; 4 splits
  survive (380,5),(552,8),(600,8),(1892,11).
- General-k bridge draft 555 lines / 36 theorems, UNCHECKED, labelled
  `PronicCollapseInputs` owed; even-t uncovered.
- BHV stays labelled OPEN-PUBLISHED until Q≠0 repair + check land.
- Ceiling: pronic elaboration closes **no curve, no leaf**; discharges
  no `pronic_large_t`; nothing uploadable to Left to Solve from this
  lane. H2 open (~81%/55% judgement unchanged).

## Exec order (main only, next artefact must be gate log)

1. **A harness**: `h2_check.sh` extension per `pronic_hensel_exact.md`.
2. **B rename+qadic**: plain `mv` rename to `hensel_split.lean`,
   uncomment quad import, 3 qadic edits, kill stale
   `import qadic_aligned`.
3. **BHV two hunks**: insert `Q ≠ 0 →` at
   `h2_pronic_complete_bhv.lean:208-214`; call site
   `(pow_ne_zero 2 (by omega : y ≠ 0))`; regenerate/hand-patch
   concatenated copy.
4. **Check**: one-job GHA topo harness (`impl_pronic_topo.py`),
   frozen caps hensel/composite 1800, others 900, dep-olean
   persistence named (fresh runners share none — parallel per-target
   dispatch cannot build the chain). Then general-k check.
5. **Acceptance (conjunctive)**: `RESULT pronic_topo … ok=<n>/<n>
   fail=none` last line + EXIT:0 + head sha + peak RSS in artefact
   `slot.log`; axioms scratch ⊆ {propext, Classical.choice,
   Quot.sound}; missing RESULT = failure (GP/Lean green alone ≠ pass).
6. **Fold same turn**: STATUS/plan/OBLIGATIONS/README/status_2217,
   stale-phrase grep (`qadic_aligned`, "BHV unrepaired" superseded
   only on gate PASS), replacement work launched before reporting.
   Commit/push within Jason's approval scope only.

## Routing

- Any pre-state deviation from above at exec minute = STOP, re-measure,
  do not improvise patches.
- Topo failure at module m: fix that module only, rerun harness from
  m (`--upto`), caps unchanged, no tolerance widening.
- BHV check failure after Q≠0: BHV stays OPEN-PUBLISHED, report
  verbatim goal, do not restate hypothesis further without Jason.

## Friction footer

- Trouble: ≥6 pronic prep sheets, 0 applied diffs, 0 gate logs —
  prep:gate failure, same pattern as sage/oai/agents lanes.
- Rule: expired lane gets one exec trigger (this sheet); next pronic
  artefact must be applied diff + RESULT gate log or dated STOP in
  STATUS. Further pronic prep sheet returned unstaffed.
- Measure next swarm by artefact kind: target ≥1 gate log, 0 new
  prep sheets in this lane.
