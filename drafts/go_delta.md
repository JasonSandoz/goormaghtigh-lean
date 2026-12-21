# Go δ — execute, don't sheet (R1.H2.R1.H1 Branch A first)

Date: 2026-12-21. Scope: this file only. No Lean/git/heavy CAS run
by author. Main executes `drafts/do_delta.md` verbatim; this is the
last δ prep sheet — next δ artefact must be a gate log or dated STOP.

## State, quotable whole

- GRH removal turns on **δ_class ≤ slack alone**: δ_unit sweep done,
  dunit_hi=0 for C13/C19/t9–t18. Tightest slacks **t9/t12 B=2**.
  δ_class still unbounded everywhere; GRH labels unchanged.
- Dead, do not revive: Route A (reciprocity shave=0 every t),
  immunity R3 (iff δ_class=0), R1 literature, all six R5 routes,
  GS rerun (undecided ≠ live). Live: R2 Slot V identification,
  R4b t9 diag (cap600, in flight at writing), R6 deferred
  (Jason decision at δ-exhaustion/pre-R3).
- Slot V landings pay **nothing** toward δ_class (s=0 S-unit
  identification): C7 rankV=11/kerVdim=7, C13 32/13, C19 33/19,
  t16 40/16 (GHA 50851319589), t15, t10 (GHA cap300). Quote every
  Slot V RESULT paired with "δ_class still unbounded, B=<slack>".
- t12: kerDim=kerDimUpper=7, threshold 9, B=2, cond1=cond2=1,
  isoUsed=0, GRH-conditional, Stage-1 not true-Ann; export
  `drafts/t12_selmer_fast_v3.json` sha256 prefix `b5efe3fdce4bffca`
  (re-measured at writing), ambientDim 39, fuCount 11,
  S=[2,3,131,1093,1677323,30156950740058633].
  Full certify EXIT:124 @900s — no rerun, no cap escalation.

## Go, in order (main only)

1. **Fold landed artefacts verbatim** (t15/t10 Slot V RESULTs from
   GHA artefact `slot.log`; R4b when it lands) into
   STATUS/status_2217/plan/OBLIGATIONS same turn; stale-phrase
   grep. Missing RESULT = failure, never green-by-conclusion.
2. **Build `drafts/t12_sgen_valuations.gp`** — verified absent at
   writing, as are t11/t14/t17/t18 scripts (`ls` 2026-12-21).
   Mirror `t15_sgen_valuations.gp`: nf-only, no `nfhilbert`,
   coefficients round-trip-checked from export (never hand-copied),
   export sha pin in-script, per-row GP assignments, `quit;`,
   definitions-load toy RESULT before dispatch.
   Pre-registered expected shape: rankV=27/kerVdim=12, s=0.
3. **Dispatch t12 Slot V on GHA** heavy-slot, kind=gp, inner
   timeout **300 frozen**, job timeout headroom only, parallel
   per-target. Acceptance conjunctive: EXIT:0 + exact RESULT +
   head sha in artefact `slot.log`. Surprise shape = stop and
   re-derive; EXIT:124 = censored finding, no in-slot raise.
4. **Queue after t12**: Slot V t11/t18 → t14 → t17, cap300 each,
   artefact-existence re-grep before each build/dispatch.
   Branch B (C13→C19) only after Branch A leaf order.
5. **R4b fold branches** (t9, B=2): cert=1 pays t9 δ_class, GRH
   shrinks t9 only; EXIT:124 prices R4d, does not authorise it —
   longer certify caps are a Jason decision, never silent.

## Ceiling

Slot V completion closes no curve and no leaf; δ_class ≤ B remains
the debt at every GRH-conditional t. H2 open (~81% unconditional /
~55% LTS, judgement), nothing solved, nothing uploadable to Left
to Solve from δ work alone.

## Friction footer

- Prep:gate failure in δ lane: design/queue/do sheets stacked,
  gate logs only via GHA landings, t12 script still unbuilt.
  Rule: next δ artefact must be built script sha + toy RESULT,
  then dispatch `slot.log`; a further prep sheet without one is
  returned unstaffed. Measure next swarm by artefact kind.
- Artefact-existence claims go stale within a day: re-grep
  existence in the same turn as any build/dispatch claim
  (done above: five Slot V scripts absent).
- Expected-identification results (s=0) must never be quoted as
  δ progress; pair every RESULT with the unbounded-δ_class line.
