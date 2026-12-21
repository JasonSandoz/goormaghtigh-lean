# next_pronic — H2 swarm11 5/10

Scope: ONLY this file. NO Lean/git/heavy CAS run by this agent.

## State, quoted whole

- Leaf R1.H2.R1.H1 (Branch A) first; H2 OPEN, ~81% unconditional /
  ~55% LTS-submittable (judgement, unchanged). Nothing solved,
  nothing uploadable to Left to Solve.
- Pronic19: unconditional non-Wieferich kill, no BHV needed.
  Orientation generator 134 = 38 k-split + 88 u-order + 8 patterns /
  4 splits survive: (380,5), (552,8), (600,8), (1892,11).
- General-k bridge draft: 555 lines, 36 theorems, sha `5c124c4c…`,
  UNCHECKED, labelled `PronicCollapseInputs` owed, even-t uncovered.
- `BHVOddLehmerHyp` as quantified is FALSE (Q=0 counterexample
  (R,Q,ℓ)=(−1,0,15)); BHV stays labelled OPEN-PUBLISHED.
- δ_class unbounded (tightest t9/t12 B=2), Coleman promotions=0,
  R3 held, caps frozen. Pronic work pays none of those debts.

## Pre-state re-measured at writing (2026-12-21)

- `hensel_split.lean` absent — rename NOT applied.
- `Q ≠ 0` count in `h2_pronic_complete_bhv.lean` = 0 — BHV repair
  NOT applied.
- Stale `import qadic_aligned` live in `composite_certs.lean:5`,
  `composite_helpers.lean:8`, `h2_trackB_ruleB.lean:10`.
- `h2_check.sh` extension NOT applied (per prior sheets).
- Deviation from any line above at apply minute = STOP, re-derive.

## Next, in order (main-held apply, then GHA)

1. A: `h2_check.sh` extension (exact patch in
   `drafts/pronic_hensel_exact.md`).
2. B: plain mv rename to `hensel_split.lean`, uncomment quad import
   (:12), 3 qadic edits killing every `import qadic_aligned`.
3. BHV two-hunk repair: insert `Q ≠ 0 →` at
   `h2_pronic_complete_bhv.lean:208-214`; call site
   `(pow_ne_zero 2 (by omega: y ≠ 0))`; regenerate/hand-patch the
   concatenated copy. False-quantification check re-run after edit.
4. One-job GHA topo harness (`drafts/impl_pronic_topo.py` skeleton):
   12-module order quad → hensel → small_bases → qadic_jay →
   free_kills → engine → ruleB → helpers → closed → composite →
   bridge; frozen per-module caps (hensel/composite 1800, others
   900); dep oleans built in-job, never assumed across runners.
   First dispatch `--check-only` with RESULT required.
5. General-k bridge check, then u-order lemma → one-split ClassEq
   gate → bulk → collapse → assembly `pronic_large_t` wiring.
6. Axioms scratch (standard three only; no `#` in submission files),
   same-turn fold STATUS/plan/OBLIGATIONS/README/status sheet.

## Acceptance (conjunctive, parsed from artefact slot.log)

EXIT:0 + `RESULT pronic_topo … ok=<n>/<n> fail=none` last line +
head sha + peak RSS + axioms ⊆ {propext, Classical.choice,
Quot.sound}. Missing RESULT = failure (GP/Lean green alone is not
a pass). Applied-unchecked ≠ discharged. PASS = elaboration
prerequisite only: closes no curve/leaf, discharges no
`pronic_large_t`, BHV remains OPEN-PUBLISHED, no LTS upload.

## Do-not list

- No cap/tolerance raise, no in-slot patch widening.
- No hand-editing copied bodies; module-local fix, one per slot.
- No new pronic prep sheet until applied diff + gate log lands.

## Friction footer

Trouble: ≥6 pronic prep sheets (next/apply/gate/exec/do/go/fold/now)
with zero applied diffs or gate logs — prep:gate failure, expiry
clauses written but unenforced, because the apply is main-held and
each swarm re-staffs the sheet instead of the edit.
Rule (smallest fix): a main-held-edit lane gets ONE execute-trigger
sheet, then is returned unstaffed until the applied diff + gate log
(or a dated STOP) lands; freed slots move to gate-ready lanes in the
same swarm. Trigger: lane sheet count ≥3 with 0 gate artefacts.
Expected effect: next pronic artefact is a diff/log, prep:gate
measured next swarm by artefact kind (target ≥1 gate log, 0 new
pronic sheets). Keep/revise/prune after that measurement.
