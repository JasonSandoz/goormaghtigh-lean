# then_pronic — execute-or-STOP trigger (swarm12 5/10)

Scope: ONLY this file. No Lean/git/heavy CAS run by author.

## State, quoted whole

H2 OPEN, ~81% unconditional / ~55% LTS-submittable (judgement, unchanged).
Leaf order: R1.H2.R1.H1 (Branch A, y≡0 mod 6) first, then R1.H2.R1.H2
(Branch B), then R1.H2.R2, then R1.H2.R3 last (held). Nothing solved,
nothing uploadable to Left to Solve.

Pronic lane settled state: Pronic19 unconditional non-Wieferich kill (no
BHV needed); orientation generator 134 = 38 k-split + 88 u-order + 8
patterns / 4 splits survive — (380,5), (552,8), (600,8), (1892,11);
general-k bridge draft 555 lines / 36 theorems UNCHECKED, labelled
`PronicCollapseInputs` owed, even-t uncovered; `BHVOddLehmerHyp` as
quantified FALSE (Q=0 counterexample (R,Q,ℓ)=(−1,0,15)), BHV stays
OPEN-PUBLISHED, never a discharge.

## Pre-state, re-measured at writing (head a29a759)

- `hensel_split.lean` absent — rename patch B unapplied.
- `grep -c "Q ≠ 0" h2_pronic_complete_bhv.lean` = 0 — BHV repair unapplied.
- Stale `import qadic_aligned` still in `composite_certs.lean`,
  `composite_helpers.lean`, `h2_trackB_ruleB.lean`.
- `h2_check.sh` topo extension (patch A) likewise unapplied per prior sheets.
- Deviation from any line above at apply minute = STOP, re-derive, do not
  improvise the patch.

Exact patches live in `drafts/pronic_hensel_exact.md` (272 lines); this
sheet does not restate them.

## Then order (main only, same turn or dated STOP)

1. **A — harness extension** to `h2_check.sh` first (topo build order).
2. **B — rename + qadic edits**: plain `mv` to `hensel_split.lean`,
   uncomment quad import (:12), 3 qadic edits, fix stale
   `import qadic_aligned` in the 3 files above.
3. **BHV two-hunk repair**: insert `Q ≠ 0 →` at
   `h2_pronic_complete_bhv.lean:208-214` (structure), call site
   `(pow_ne_zero 2 (by omega : y ≠ 0))`; regenerate/hand-patch the
   concatenated copy in the same edit.
4. **One-job GHA topo harness** (`impl_pronic_topo.py`): 12-module topo
   order quad → hensel → small_bases → qadic_jay → free_kills → engine →
   ruleB → helpers → closed → composite → bridge; frozen caps
   hensel/composite_certs 1800s, others 900s; dep oleans built in the
   same job (fresh runners share none — parallel per-target dispatch
   cannot build this chain). Venue: GHA heavy-slot, parallel per-target;
   local Lean stays serialized (balloon).
5. **General-k check** after rename+topo green, then u-order lemma →
   one-split ClassEq gate → bulk → collapse → assembly wiring of the
   labelled `pronic_large_t` field.
6. **Axioms scratch** (`#print axioms` in scratch only, never in
   submission files) + same-turn fold into STATUS.md / plan.md /
   OBLIGATIONS.md / README.md / drafts/status_2217.md (supersede in
   place, one live sheet).

## Acceptance (conjunctive, parsed from artefact slot.log)

- EXIT:0 **and** `RESULT pronic_topo upto=<n> ok=<k>/<n> fail=none` as
  last line — missing RESULT = failure even on green run conclusion
  (GP/Lean green ≠ pass discipline).
- Head sha + peak RSS + elapsed in artefact; caps frozen, no in-slot
  raise, expiry = recorded finding, never silent extension.
- Axioms ⊆ {propext, Classical.choice, Quot.sound}; sorryAx = FAIL.
- Docs folded same turn; replacement work launched before reporting.
- Failure routing: module-local fix, one fix per slot, rollback inverses
  per exact sheet; applied-but-unchecked ≠ discharged.

## Ceiling — what PASS does not finish

Elaboration prerequisite only. Closes no curve, no leaf, no reduction.
Does not discharge `pronic_large_t`, does not prove BHV (OPEN-PUBLISHED),
does not touch δ_class (unbounded, tightest slack B=2 at t9/t12),
Coleman true-Ann (promotions=0), or LTS packaging (R3 held, Jason
decision). No Left-to-Solve upload from this lane alone; upload only on
a genuinely solved leaf (EXIT:0 + standard axioms + LTS lint clean),
per Jason 2026-12-21.

## Friction footer

- Trouble: ≥7 pronic prep sheets (next_/now_/go_/do_/run_/exec_/gate_/
  apply_/fold_) with zero applied diffs and zero gate logs — prep:gate
  failure; expiry clauses written every sheet, enforced none. This sheet
  itself breaches the prior expiry and logs that breach.
- Rule (smallest fix): a main-held-edit lane gets ONE execute-or-STOP
  trigger, then is returned unstaffed until an applied diff + gate log
  or a dated STOP lands. Verified patch text ships as a scripted,
  count-asserted edit in the same swarm it is verified — sheets only
  for unverified anchors, with one-swarm expiry.
- Apply: next swarm staffs pronic only with the applied diff / topo
  RESULT log as its artefact; a further prep sheet is returned unstaffed.
- Measure: next swarm by artefact kind — target ≥1 gate log in this
  lane, 0 new pronic prep sheets; prep:gate ≤2:1 overall.
