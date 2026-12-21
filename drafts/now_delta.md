# now_delta — δ lane execute trigger (swarm10 8/10)

Date: 2026-12-21. Scope: ONLY this file. NO Lean/git/heavy CAS run
by author; main executes. Leaf: R1.H2.R1.H1 (Branch A) first;
H2 OPEN, ~81% unconditional / ~55% LTS (judgement, unchanged);
nothing solved, nothing uploadable to Left to Solve.

## State, quotable whole

- GRH removal turns on **δ_class ≤ slack alone**: δ_unit sweep done,
  dunit_hi = 0 for C13/C19/t9–t18. Tightest slacks **t9/t12 B = 2**.
- Dead, do not restaff: Route A every t (reciprocity forces
  shave = 0), immunity R3 (immunity iff δ_class = 0), R1
  literature, all six R5 routes. GS undecided ≠ live; no GS rerun.
- Live: R2 Slot V identification, R4b t9 certify diag (GHA run
  50850919084 in flight at writing, cap600 frozen), R6 deferred to
  δ-exhaustion / pre-R3 trigger (Jason decision).
- Slot V landings, all s = 0 identification paying **nothing**
  toward δ_class: C13 rankV=32/kerVdim=13, C7 11/7, C19 33/19,
  t16 GHA 50851319589 PASS rankV=40 kerVdim=16 permBlock=1
  unitValsZero=1 decPinned=1, t15 GHA 50851564083 success,
  t10 GHA 50851706711 success (RESULT lines copied verbatim from
  artefacts at fold, never from run conclusion).
- Artefact state re-grepped at writing: `t10/t15/t16_sgen_valuations.gp`
  exist; **`t12_sgen_valuations.gp` does not exist** — build precedes
  dispatch. Same for t11/t14/t17/t18 Slot V scripts unless re-grep
  at execution minute shows otherwise.

## Do now, in order (main only)

1. **Fold landed RESULTs verbatim** (t15/t10 Slot V) into STATUS /
   status_2217 supersede-in-place / plan / OBLIGATIONS same turn,
   each paired with "δ_class still unbounded, B = <slack>".
   Missing RESULT in artefact = failure, whatever the run colour.
2. **Build `drafts/t12_sgen_valuations.gp`** mirroring the t15
   template: nf-only, **no nfhilbert** (e ≥ 13 norm-image Gram rule;
   nfhilbert at P₂ banned), per-row GP assignments (multi-line
   literals parse-fail, GP exits 0 on syntax error), `quit;`,
   export sha pin asserted in-script, definitions-load toy RESULT
   before dispatch. Pre-registered expected shape from
   `exec_delta_t12_card.md`: **rankV=27 / kerVdim=12**.
3. **Dispatch t12 Slot V on GHA** heavy-slot, kind=gp, inner
   timeout **300 frozen**, job timeout headroom only, parallel
   per-target. Acceptance conjunctive from artefact `slot.log`:
   EXIT:0 + exact RESULT line + head sha. Expected s = 0 =
   identification landed, not δ progress, not failure. Surprise
   shape = stop-and-re-derive. EXIT:124 = censored expiry finding;
   **no cap escalation on B = 2**, ever, without Jason decision.
4. **Queue Slot V t11/t18 → t14 → t17**, same build discipline,
   cap300 frozen each, parallel dispatch allowed (separate
   runners). Phase order tightest-B first within Branch A; Branch B
   C13/C19 δ work only after Branch A leaf closes
   (one-reduction-at-a-time).
5. **R4b fold on landing** per `apply_r4b_fold_card.md` branches:
   cert=1 ⇒ t9 δ_class paid, GRH shrinks t9 only; EXIT:124 ⇒
   pricing only, R4d priced not authorised, no cap extension;
   missing RESULT = failure. Labels whole: GRH-conditional,
   slack B = 2, cond1 = 0.

## Ceiling / do-not

- Slot V PASS closes no curve, no leaf, no δ_class bound; never
  quote s = 0 as δ progress.
- No certify cap extension, no R6 spend, no R3 spend/submit —
  all Jason decisions, priced not taken.
- No further δ prep sheet until a gate log lands; this lane has
  stacked design/build/exec/run/do/go/fold sheets against three
  Slot V gate logs. Next δ artefact must be the t12 RESULT log
  or a dated STOP.

## Friction footer

- Trouble: prep:gate stacking in δ lane; artefact-existence claims
  went stale twice (t15 script "does not exist" after it existed;
  t12 script assumed in queue while absent).
- Rule: every dispatch card re-greps artefact existence at writing
  and names the build step when absent; gate-artefact-before-next-
  sheet, one execute trigger per lane, then unstaffed until gate
  log or dated STOP. RESULT lines always paired with
  "δ_class still unbounded, B = <slack>".
- Measure next swarm by artefact kind: target ≥1 δ gate log
  (t12 Slot V), 0 new δ prep sheets. Keep/revise/prune by that count.
