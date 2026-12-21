# go_pronic — main-execution trigger (H2 swarm9 5/10)

Scope: ONLY this file. NO Lean/git/heavy CAS run by author.
Head at writing: `81bb8c3`. Leaf context: R1.H2.R1.H1 (Branch A)
first, one reduction at a time; H2 OPEN, ~81% unconditional /
~55% LTS-submittable (judgement estimates, unchanged). Nothing
solved, nothing uploadable to Left to Solve from this lane.

## Pre-state re-measured at writing (deviation = STOP)

- `hensel_split.lean` absent — rename (patch B) unapplied.
- `grep -c "Q ≠ 0" h2_pronic_complete_bhv.lean` = 0 — BHV repair
  unapplied. `BHVOddLehmerHyp` as quantified is still false
  (Q=0 counterexample (R,Q,ℓ)=(−1,0,15)); exact patch is insert
  `Q ≠ 0 →` at `h2_pronic_complete_bhv.lean:208-214`, call site
  `(pow_ne_zero 2 (by omega: y ≠ 0))`, concatenated copy
  regenerate/hand-patch.
- Stale `import qadic_aligned` still live in 3 files:
  `composite_certs.lean:5`, `composite_helpers.lean:8`,
  `h2_trackB_ruleB.lean:10`.
- `drafts/impl_pronic_topo.py` exists (skeleton, `--check-only`
  refuses rc=2 while rename absent — correct fail-closed);
  `drafts/fold_pronic_exec.md` is the latest fold sheet.
- Settled state quoted whole: Pronic19 unconditional
  non-Wieferich kill (needs no BHV); 4 surviving splits
  (380,5),(552,8),(600,8),(1892,11); general-k bridge draft
  555 lines / 36 theorems UNCHECKED, labelled
  `PronicCollapseInputs` owed, even-t uncovered; BHV stays
  labelled OPEN-PUBLISHED; `closed_small` restatement owed
  (`pronic_large_t` field, coverage 970 = 538 frontier + 52
  closed52 + 216 mod4 + 162 mod12=4 + 2 prime-power {128,512}).

## GO order (main only, execute verbatim, no new design)

1. A: harness extension (`h2_check.sh` extension first, per
   `drafts/pronic_hensel_exact.md`).
2. B: plain `mv` rename to `hensel_split.lean` + uncomment quad
   import + 3 qadic edits (kill stale `import qadic_aligned`
   ×3 above). Hand edits only; copied bodies never edited.
3. BHV two-hunk `Q ≠ 0` repair (structure + call site +
   concatenated copy).
4. One GHA heavy-slot job running `impl_pronic_topo.py`
   (12-module topo chain in one job — fresh runners share no
   dep oleans, parallel per-target dispatch cannot build it;
   frozen caps hensel/composite_certs 1800, others 900;
   job timeout = install headroom only, never a cap raise).
   First dispatch `--check-only` if pins drifted.
5. General-k bridge check in the same topo order after rename;
   axioms scratch (`#print axioms` in scratch only, never in
   submission files).
6. Same-turn fold: STATUS/plan/OBLIGATIONS/README/status sheet
   supersede-in-place, stale-phrase grep, replacement work
   launched before reporting. Commit/push only within Jason's
   approval scope; R3 held, caps frozen.

## Acceptance (conjunctive, parsed from artefact slot.log)

EXIT:0 + `RESULT pronic_topo upto=<n> ok=<n>/<n> fail=none`
last line + head sha + peak RSS + axioms ⊆
{propext, Classical.choice, Quot.sound} + docs fold.
Missing RESULT = failure (GP/Lean green alone is not a pass).
Failure routing: module-local fix only, no cap/tolerance
changes, no in-slot N/cap raise; deviation from pre-state
above = STOP and re-derive, never improvise.

## Ceiling

PASS = elaboration prerequisite only. Closes no curve, no
leaf, no reduction; discharges no `pronic_large_t`; BHV
remains OPEN-PUBLISHED labelled debt; δ_class still
unbounded (tightest t9/t12 B=2); no LTS upload from this
lane. Queue after PASS: u-order lemma → one-split ClassEq
gate → bulk → collapse → assembly wiring.

## Friction footer

Trouble: pronic lane prep:gate failure — ≥5 prep/fold sheets
(next/apply/gate/exec/run/do/fold) with zero applied diffs
and zero gate logs; every sheet correctly re-measured the
same unapplied pre-state and expired unexecuted, because
the apply step is main-held and no sheet can execute it.
Rule (smallest fix): a main-held-edit lane gets ONE
execute-trigger sheet (this one) naming the exact GO order
and acceptance; after that the lane is returned unstaffed
until an applied diff + gate log (or dated STOP/refusal)
lands — staffing another prep sheet in this lane is the
logged violation. Apply immediately in next swarm briefs;
measure next swarm by artefact kind (target: ≥1 gate log,
0 new pronic prep sheets); keep/revise/prune by that count.
