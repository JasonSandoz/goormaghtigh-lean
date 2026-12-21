# next_delta — δ lane next artefact trigger (swarm11 8/10)

Date: 2026-12-21. Scope: ONLY this file. NO Lean/git/heavy CAS run
by author; main executes. Leaf: R1.H2.R1.H1 (Branch A) first;
H2 OPEN, ~81% unconditional / ~55% LTS (judgement, unchanged);
nothing solved, nothing uploadable to Left to Solve.

Honesty note: `now_delta.md` declared no further δ prep sheet until
a gate log lands. Staffing this sheet breaches that expiry; it is
logged here rather than hidden. This is the last δ sheet — the next
δ artefact must be a gate log (t12 Slot V RESULT) or a dated STOP
in STATUS, and any further δ prep assignment is returned unstaffed.

## State, quotable whole

- GRH removal turns on **δ_class ≤ slack alone**: δ_unit sweep done,
  dunit_hi = 0 for C13/C19/t9–t18. Tightest slacks **t9/t12 B = 2**.
- Dead, do not restaff: Route A every t (reciprocity forces
  shave = 0), immunity R3 (immunity iff δ_class = 0), R1
  literature, all six R5 routes. GS undecided ≠ live; no GS rerun,
  and any future GS redesign is no-nfhilbert by binding rule.
- Live: R2 Slot V identification, R4b t9 certify diag (GHA run
  50850919084, cap600 frozen, in flight at last check), R6 deferred
  to δ-exhaustion / pre-R3 trigger (Jason decision).
- Slot V landings, all s = 0 identification paying **nothing**
  toward δ_class: C13 rankV=32/kerVdim=13, C7 11/7, C19 33/19,
  t16 GHA 50851319589 PASS rankV=40 kerVdim=16 permBlock=1
  unitValsZero=1 decPinned=1, t15 GHA 50851564083 success,
  t10 GHA 50851706711 success. RESULT lines are copied verbatim
  from artefacts at fold, never inferred from run conclusion;
  missing RESULT in artefact = failure whatever the run colour.
- Artefact state re-grepped at writing (2026-12-21): 
  `t10/t15/t16_sgen_valuations.gp` exist (t15 template sha256
  prefix `814e0a862aa9cab0`); **`t11/t12/t14/t17/t18_sgen_valuations.gp`
  all ABSENT** — build precedes dispatch for every remaining
  Branch A Slot V slot. Do not queue a dispatch for a script that
  does not exist.

## Next, in order (main only)

1. **Fold landed RESULTs verbatim** (t15/t10 Slot V) into STATUS /
   status_2217 supersede-in-place / plan / OBLIGATIONS same turn,
   each paired with "δ_class still unbounded, B = <slack>".
2. **Build `drafts/t12_sgen_valuations.gp`** (B = 2, tightest
   first) mirroring the t15 template: nf-only, **no nfhilbert**
   (e ≥ 13 norm-image Gram rule; nfhilbert at P₂ banned), per-row
   GP assignments (multi-line literals parse-fail and GP exits 0
   on syntax error), `quit;`, export sha pin asserted in-script,
   definitions-load toy RESULT before dispatch. Pre-registered
   expected shape (`exec_delta_t12_card.md`): **rankV=27 /
   kerVdim=12**. t12 state riding along: kerDim=7, threshold 9,
   cond1=1, cond2=1 prod verified, GRH-conditional, Stage-1 not
   true-Ann, full certify EXIT:124 @900s.
3. **Dispatch t12 Slot V on GHA** heavy-slot, kind=gp, inner
   timeout **300 frozen** (job timeout is headroom only), parallel
   per-target concurrency. Acceptance conjunctive from artefact
   `slot.log`: EXIT:0 + exact RESULT line + head sha + apt GP
   version logged (≠ Sage-env 2.17.4). Expected s = 0 =
   identification landed, not δ progress, not failure. Surprise
   shape = stop-and-re-derive before any quote. EXIT:124 =
   censored expiry finding; **no cap escalation on B = 2** without
   a Jason decision.
4. **Build + dispatch Slot V t11/t18 → t14 → t17**, same build
   discipline and cap300 frozen each; parallel dispatch allowed
   (separate runners, 15 GiB each). Branch B C13/C19 δ work only
   after the Branch A leaf closes (one-reduction-at-a-time).
5. **R4b fold on landing** per `apply_r4b_fold_card.md` branches:
   cert=1 ⇒ t9 δ_class paid, GRH label shrinks for t9 only;
   EXIT:124 ⇒ pricing only, R4d priced not authorised, no cap
   extension; missing RESULT = failure. Labels whole:
   GRH-conditional, slack B = 2, cond1 = 0. A t12 certify diag
   is staffed only if R4b's measured passing-p rate makes a
   cap-feasible case **and** Jason approves the spend.

## Ceiling / do-not

- Slot V PASS closes no curve, no leaf, no δ_class bound; never
  quote s = 0 as δ progress. δ_class ≤ slack for a curve counts
  only with named route + hypotheses + RESULT/export/verifier
  bundle, and removes the GRH label for that curve only.
- No certify cap extension, no R6 spend, no R3 spend/submit —
  Jason decisions, priced not taken.
- Fully-qualified leaf names only (R1.H2.R1.H1, never bare "H1").

## Friction footer

- Trouble: δ prep:gate stacking — design/build/exec/run/do/go/
  fold/now sheets against three Slot V gate logs, and this sheet
  itself breaches the expiry `now_delta.md` set. Artefact-existence
  claims also went stale twice (t15 script "absent" after it
  existed; t12 queued while absent — re-grep above confirms
  t11/t12/t14/t17/t18 scripts still absent).
- Rule: one execute trigger per lane, then unstaffed until gate
  log or dated STOP; every dispatch card re-greps artefact
  existence at writing and names the build step when absent;
  RESULT lines always paired with "δ_class still unbounded,
  B = <slack>".
- Measure next swarm by artefact kind: target ≥1 δ gate log
  (t12 Slot V), 0 new δ prep sheets. Keep/revise/prune by that
  count; if the count fails again, the rule is pruned as
  unenforced and main-held execution replaces swarm staffing
  for this lane.
