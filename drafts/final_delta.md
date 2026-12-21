# Final δ sheet — GRH removal accounting (R1.H2.R1.H1 Branch A first)

Scope: this file only. No Lean/git/heavy CAS run by author.
Head at writing: `c35d450` (read-only check). H2 OPEN,
~81% unconditional / ~55% LTS-submittable (judgement, unchanged),
nothing solved, nothing uploadable to Left to Solve.

## State, quoted whole

- GRH removal turns on **δ_class ≤ slack alone**. δ_unit sweep is
  done: `dunit_hi = 0` for C13/C19/t9–t18. No other δ term is live.
- Tightest slacks: **t9 B=2, t12 B=2**. Every δ claim must carry
  its B and the phrase "δ_class still unbounded" until a gate log
  bounds it; s=0 identification is never δ progress.
- Dead routes, do not restaff: Route A (reciprocity forces
  shave=0 at every t), immunity R3 (immunity iff δ_class=0),
  R1 literature, all six R5 routes, GS computation as staffed
  (C13 EXIT:124 @cap600 and Route A mathematically dead —
  undecided ≠ live; any future GS needs no-`nfhilbert` redesign
  and does not resurrect Route A).
- Live: R2 Slot V identification, R4b t9 certify diag, R6 deferred
  to δ-exhaustion / pre-R3 trigger (Jason decision).
- Slot V landings (identification only, pay nothing toward
  δ_class): C7 rankV=11/kerVdim=7, C13 32/13, C19 33/19,
  t16 GHA 50851319589 PASS `rankV=40 kerVdim=16 permBlock=1
  unitValsZero=1 decPinned=1` (s=0), t15 and t10 Slot V success
  on GHA (RESULT lines to be copied verbatim from artefacts at
  fold; ceilings pre-registered as (0,2)-shave kill / GS kill).
- R4b t9 diag dispatched on GHA (run 50850919084, `T=9 MODE=diag`,
  inner cap600 frozen, env input), in flight at last check.
  Prior t9 diag reached PHASE 1 `passing p = 12502027/47685028`
  (26.2%, EXIT:124); R4b buys gate readings / peak RSS /
  heartbeat / passing-p rate, not stage discovery. R4d held,
  no cap escalation in-slot.
- Artefact state re-grepped at writing: Slot V scripts exist for
  t10/t15/t16 (`drafts/t{10,15,16}_sgen_valuations.gp`);
  **t11/t12/t14/t17/t18 scripts absent** — build precedes dispatch.

## Next order (main-held, GHA parallel per-target)

1. Fold landed Slot V RESULTs (t15/t10) verbatim from artefact
   `slot.log` into STATUS/status_2217/plan/OBLIGATIONS same turn;
   missing RESULT = failure, run conclusion alone is not evidence.
2. Build `drafts/t12_sgen_valuations.gp` mirroring the t15
   template: nf-only, **no `nfhilbert`** (norm-image Gram rule,
   e≥13), per-row GP assignments (multi-line literals parse-fail;
   GP exits 0 on syntax error), definitions-load toy RESULT
   before dispatch, export sha pin in-script. t12 quotable whole:
   kerDim=7, threshold 9, B=2, cond1/cond2 done, GRH-conditional,
   δ_unit=0, debt δ_class≤2. Pre-registered expected shape:
   rankV=27 / kerVdim=12 (s=0 identification).
3. Dispatch t12 Slot V on GHA: kind=gp, inner cap300 frozen,
   job timeout = headroom only. Then Slot V t11/t18 → t14 → t17,
   same discipline, caps frozen.
4. Fold R4b on landing, pre-registered branches: cert=1 ⇒ t9
   δ_class paid, GRH label shrinks for t9 only; EXIT:124 ⇒
   pricing only, R4d priced not authorised, no cap raise;
   missing RESULT = failure; ABORT quoted verbatim.
5. Phase order stands: Branch A tightest-B first (t9/t12 → t11/t18
   → t10/t14 → t15/t17 → t16), Branch B C13→C19 only after the
   Branch A leaf, R6 fallback last. One reduction at a time.

## Acceptance

Conjunctive, parsed from artefact `slot.log`, never run
conclusion: EXIT:0 + exact RESULT line + head sha + peak RSS +
apt GP version (≠ Sage-env 2.17.4, provenance rides the log).
Surprise shape (rankV/kerVdim off pre-registration) =
stop-and-re-derive, not a claim. EXIT:124 = censored expiry,
recorded as timeout, field stays GRH-labelled. Labels travel
whole with every number; fully-qualified leaf names only
(R1.H2.R1.H1, never bare "H1").

## Ceiling

Slot V PASS closes no curve and no leaf, bounds no δ_class, and
authorises no cap/N raise, no R6 spend, no R3 submission, and no
LTS upload. δ_class≤2 at t9/t12 remains the hardest open term;
certify caps (C13 EXIT:124 @3600s, t9–t12 @900s) are Jason
decisions, never silently extended.

## Friction footer

Trouble: δ lane has stacked prep sheets (next/now/then/after/
later/final) with zero new δ gate logs since the t10/t15/t16
Slot V landings; each sheet correctly logged the previous
sheet's expiry breach and was staffed anyway — expiry clauses
written but unenforced by the swarm brief itself, so the
prep:gate ratio keeps regressing while the actual blockers
(absent t12 script, unfolded RESULTs, R4b fold) are main-held
executions, not design gaps.
Rule (smallest fix): a lane whose next artefact is a named
gate log gets **one** execute-or-STOP sheet; after that it is
returned unstaffed — freed slots move to lanes with a
dispatchable artefact — until the gate log lands or a dated
STOP is recorded in STATUS. Briefs must name the gate artefact
(script sha / run id / slot.log) the sheet is waiting on;
a brief that cannot name one is not staffed.
Expected effect / measure: next swarm by artefact kind —
≥1 δ gate log (t12 build sha + dispatch RESULT, or R4b fold),
0 new δ prep sheets; lanes staffed past expiry target 0.
Keep/revise/prune at next swarm review per agents.md loop.
