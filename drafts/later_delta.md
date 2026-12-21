# later_delta — δ_class execute-or-STOP trigger (swarm14 8/10)

Scope: ONLY this file. No Lean/git/heavy CAS run by this agent.

## State, quoted whole

- H2 OPEN, ~81% unconditional / ~55% LTS-submittable (judgement,
  unchanged). Leaf order: R1.H2.R1.H1 (Branch A, y≡0 mod 6) first,
  then R1.H2.R1.H2 (Branch B), then R1.H2.R2, then R1.H2.R3 (held).
  Nothing solved, nothing uploadable to Left to Solve.
- GRH removal turns on **δ_class ≤ slack alone**: δ_unit sweep done,
  dunit_hi=0 for C13/C19/t9–t18. Tightest slacks **t9/t12 B=2**;
  t10 B=5, t15 B=7. δ_class is still unbounded at every GRH curve.
- Dead, do not restaff: Route A every t (reciprocity forces shave=0),
  immunity R3 (immunity iff δ_class=0), R1 literature, all six R5
  routes, GS rerun (C13 EXIT:124 @cap600 and Route A dead —
  undecided ≠ live; no-nfhilbert redesign binding if ever staffed).
- Slot V (R2 identification) landed: C7 rankV=11/kerVdim=7,
  C13 32/13, C19 33/19, t16 GHA 50851319589 PASS
  `rankV=40 kerVdim=16 permBlock=1 unitValsZero=1 decPinned=1`
  (s=0), t15 GHA 50851564083 success, t10 GHA 50851706711 success
  (RESULTs to copy verbatim from artefacts at fold). **s=0 pays
  nothing toward δ_class** and is never quoted as δ progress.
- R4b t9 certify diag (GHA 50850919084, cap600 inner, T=9 MODE=diag)
  in flight at writing; R6 GRH-fallback deferred to
  δ-exhaustion / pre-R3 trigger (Jason decision).
- Labels whole: all δ numbers GRH-conditional except C7/t6/t8
  (bnfcertify=1); cond2 Stage-1 not true-annihilator; t9 cond1=0
  genuine (paircheck PASS GHA 50848701579); t15 B EXIT:4 at
  N=6200 ceiling is a separate cond2 lane, not a δ gate.

## Artefact state, re-grepped at writing (head 5d136d3)

- Present: `drafts/{c7,c13,c19,t10,t15,t16}_sgen_valuations.gp`.
- **Absent: `t11/t12/t14/t17/t18_sgen_valuations.gp`** — build
  precedes dispatch; t15 script is the template.
- Prior δ sheets (next/now/then/after_delta) all expired
  unexecuted; staffing this sheet breaches that expiry and is
  logged as such below.

## Execute-or-STOP order for main (no third option)

1. Fold landed Slot V RESULTs (t15/t10 verbatim from artefact
   slot.log, not run conclusion) into STATUS/status_2217
   supersede-in-place + plan/OBLIGATIONS/README same turn.
2. Build `drafts/t12_sgen_valuations.gp` mirroring the t15
   template: nf-only, **no nfhilbert anywhere** (e≥13 ban),
   per-row GP assignments (multi-line literals parse-fail),
   `quit;`, export sha pin asserted in-script, definitions-load
   toy RESULT before dispatch. Pre-registered expected shape:
   rankV=27 / kerVdim=12 (s=0 identification).
3. Dispatch GHA heavy-slot kind=gp, inner_timeout_seconds=300
   frozen (job timeout = headroom only), parallel per-target.
   Acceptance conjunctive from artefact slot.log: EXIT:0 +
   exact RESULT line; missing RESULT = failure (GP exits 0 on
   syntax error). Surprise shape = stop-and-re-derive, never
   re-label; EXIT:124 = censored expiry, no cap raise.
4. Then Slot V t11/t18 → t14 → t17, same build/dispatch/
   acceptance discipline, caps frozen 300.
5. Fold R4b when it lands, pre-registered branches: cert=1 ⇒
   t9 δ_class paid, GRH shrinks t9 only; EXIT:124 ⇒ pricing
   only, R4d priced not authorised, no cap escalation;
   missing RESULT = failure; ABORT = verbatim finding.
6. Or record a dated STOP in STATUS naming the blocker.
   Further δ prep sheet without a gate log is returned
   unstaffed.

## Ceiling

Slot V landings close no curve and no leaf; δ_class ≤ B
(tightest 2) remains the GRH debt after every step above.
No LTS upload, no R3 spend, no certify-cap extension, no R6
without Jason. Coleman promotions/true-Ann remain 0 and are
a separate lane; δ PASS does not discharge them.

## Friction footer

- Trouble: δ lane prep:gate failure — ≥5 consecutive prep
  sheets (next/now/then/after/later) with zero new gate logs
  since t10/t15/t16 Slot V landed; expiry clauses written but
  unenforced, and staffing this sheet breaches them.
- Rule (smallest fix): a lane whose next artefact is a build
  gets ONE execute-or-STOP trigger sheet, then is returned
  unstaffed until a gate log or dated STOP lands; freed slots
  move to lanes with dispatchable artefacts same swarm.
  Artefact-existence re-grep opens every δ sheet; fold is
  part of the slot, same turn as landing.
- Expected effect / measure: next swarm by artefact kind —
  ≥1 δ gate log (t12 RESULT), 0 new δ prep sheets; lanes
  staffed past expiry target 0. Keep/revise/prune by that
  count, per agents.md self-improving loop.
