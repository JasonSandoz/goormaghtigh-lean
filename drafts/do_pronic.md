# H2 swarm7 5/10 — DO pronic (main executes, this sheet expires)

Scope: ONLY this file. NO Lean/git/heavy CAS run by author.
Leaf: R1.H2.R1.H1 (Branch A) pronic/small-t lane. H2 OPEN,
~81% unconditional / ~55% LTS (judgement). Nothing solved/uploadable.

## Pre-state re-measured at writing (deviation = STOP, re-derive)

- `hensel_split.lean` absent (rename unapplied).
- `Q ≠ 0` count in `h2_pronic_complete_bhv.lean` = 0 (BHV repair unapplied;
  `BHVOddLehmerHyp` as quantified false, Q=0 counterexample
  (R,Q,ℓ)=(−1,0,15)).
- Stale `import qadic_aligned` still in `composite_certs.lean:5`,
  `composite_helpers.lean:8`.
- Inputs on disk: `drafts/run_pronic.md`, `drafts/exec_pronic_apply2.md`,
  `drafts/pronic_hensel_exact.md`, `drafts/impl_pronic_topo.py`
  (skeleton, `--check-only` refuses rc=2 while rename absent — correct).

## DO order (main only, one pass, no new sheet)

1. **A harness**: apply `h2_check.sh` extension per
   `pronic_hensel_exact.md` verbatim.
2. **B rename**: plain `mv` hensel file → `hensel_split.lean`,
   uncomment quad import, 3 qadic edits, fix stale
   `import qadic_aligned` in the two composite files.
3. **BHV repair**: two hunks only — insert `Q ≠ 0 →` at
   `h2_pronic_complete_bhv.lean:208-214`, call site
   `(pow_ne_zero 2 (by omega: y ≠ 0))`; regenerate/hand-patch
   concatenated copy in same commit.
4. **Check**: one GHA heavy-slot job, `impl_pronic_topo.py` one-job
   topo harness (fresh runners share no oleans; parallel per-target
   cannot build the chain). Frozen caps: hensel/composite_certs
   1800s, others 900s. Inner timeout = cap; job timeout = headroom.
   General-k bridge (555 lines, 36 thm, UNCHECKED) only after
   rename+BHV land; even-t uncovered, `PronicCollapseInputs` owed.
5. **Axioms scratch** (`#print axioms` never in submission files) +
   same-turn fold STATUS/plan/OBLIGATIONS/README/status sheet.

## Acceptance (conjunctive, parsed from artefact slot.log)

EXIT:0 + `RESULT pronic_topo upto=<n> ok=<k>/<n> fail=none` last line
+ head sha + peak RSS + axioms ⊆ {propext, Classical.choice,
Quot.sound}. Missing RESULT = failure (GP/Lean green ≠ pass).
Failure routing: first failing module named, stop, fix that module
only, no cap raise in-slot, rollback = inverse patches in
`pronic_hensel_exact.md`.

## Ceiling (quote whole)

PASS = elaboration prerequisite only. Closes no curve, discharges no
`pronic_large_t`, BHV stays labelled OPEN-PUBLISHED, pronic19
unconditional non-Wieferich kill unchanged, 4 surviving splits
(380,5),(552,8),(600,8),(1892,11) unchanged, assembly restatement
with labelled `pronic_large_t` field still owed. No LTS upload.

## Friction footer

Trouble: pronic lane stacked ≥4 prep sheets (next/build/impl/apply/
gate/exec/run) with zero applied diffs or gate logs — prep:gate
failure, same pattern as sage/oai/agents.md lanes this swarm.
Rule (smallest fix): a lane whose exec card exists gets ONE "do it"
brief to main, never another sheet; this sheet expires after this
swarm — next pronic artefact must be applied diff + RESULT gate log
or a dated STOP, further prep sheet returned unstaffed. Measure:
count lanes staffed past expiry next swarm, target 0. Venue rule
restated: dep-olean persistence named in every multi-module brief;
artefact-existence grep opens every build card.
