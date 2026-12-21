# then_delta — δ lane: execute-or-STOP trigger (swarm12 8/10)

Head at writing: `a29a759`. Scope: this file only. No Lean/git/heavy CAS run.

## State, quoted whole

- GRH removal turns on **δ_class ≤ slack alone**: δ_unit sweep done,
  dunit_hi=0 for C13/C19/t9–t18. δ_class is still **unbounded**; no
  δ_class bound exists at any t.
- Tightest slacks: **t9 B=2, t12 B=2**. Others: t10 B=5, t15 B=7,
  t16 honest B=8 (kerDimUpper=5, isoUsed=2).
- Dead routes, do not restaff: Route A (reciprocity forces shave=0 at
  every t, C7 control PASS), immunity R3 (immunity iff δ_class=0),
  R1 literature, all six R5 routes, finiteness/Route B literature.
  GS computation undecided (C13 EXIT:124 @cap600) is **not** a live
  route — undecided ≠ live; no GS rerun staffed.
- Live: R2 Slot V identification, R4b t9 certify diag, R6 deferred
  (Jason defaults 2026-12-21: `1:R4b 2:defer 3:B+C 4:B+D 5:hold-R3`).
- Slot V landings, all s=0 identification, **paying nothing toward
  δ_class**: C13 rankV=32/kerVdim=13, C7 11/7, C19 33/19,
  t16 GHA 50851319589 PASS `rankV=40 kerVdim=16 permBlock=1
  unitValsZero=1 decPinned=1`, t15 and t10 Slot V GHA success
  (RESULT lines to copy verbatim from artefacts at fold).
- R4b t9 diag in flight on GHA (run 50850919084, `T=9 MODE=diag`,
  inner cap600 frozen). Prior t9 diag: PHASE 1 passing
  p = 12502027/47685028 (26.2%), EXIT:124 @600s.
- Artefact re-grep at writing: `t10/t15/t16_sgen_valuations.gp`
  exist; `t11/t12/t14/t17/t18_sgen_valuations.gp` **absent** — build
  precedes dispatch for every remaining Slot V t.
- Labels travel whole: t9/t12 GRH-conditional, cond1/cond2 done at
  t12, t9 cond1=0 (kerSigmaDim=1, paircheck PASS), certify
  EXIT:124 @900s at t9–t12. Caps frozen; no silent extension.

## Then-order for main (execute, do not re-sheet)

1. **Fold landed RESULTs verbatim** from GHA artefacts (t15/t10 Slot V
   slot.log, t16 already folded) into STATUS/status_2217
   supersede-in-place + plan/OBLIGATIONS/README where superseded;
   stale-phrase grep. Every Slot V RESULT is quoted only paired with
   "δ_class still unbounded, B=<slack>".
2. **Build `drafts/t12_sgen_valuations.gp`** mirroring the t15
   template (194 lines): nf-only, **no nfhilbert** (e≥13 norm-image
   Gram rule), per-row GP assignments (multi-line literals parse-fail;
   GP exits 0 on syntax error), `quit;`, export pin asserted in-script
   (t12 export sha `b5efe3fd…fb01`, ambientDim 39, fuCount 11),
   definitions-load toy RESULT before dispatch. Pre-registered
   expected shape: **rankV=27 / kerVdim=12**, s=0.
3. **Dispatch t12 Slot V on GHA**: kind=gp, inner cap300 frozen,
   timeout_minutes=30 headroom only, parallel-safe per-target.
   Acceptance conjunctive from artefact slot.log: EXIT:0 + exact
   RESULT line + head sha; missing RESULT = failure (run conclusion
   alone is not evidence). Expected outcome = s=0 identification,
   paying nothing; surprise shape = stop-and-re-derive, not a claim;
   EXIT:124 = censored expiry finding, no cap raise.
4. **Slot V queue after t12**: t11/t18 → t14 → t17, same
   build-then-dispatch discipline, cap300 frozen each. Phase order
   under one-reduction-at-a-time (R1.H2.R1.H1 Branch A first):
   t9 R4b → t12 → t11/t18 → t10/t14 → t15/t17 → t16; Branch B
   C13→C19 only after Branch A leaf closes; R6 fallback last.
5. **R4b fold branches** when run 50850919084 lands: cert=1 ⇒ t9
   δ_class paid, GRH label shrinks for t9 only; EXIT:124 ⇒ pricing
   only (passing-p rate + Phase-1 extrapolation vs 26.2% baseline),
   R4d priced not authorised, no cap escalation; missing RESULT =
   failure. Venue supersession recorded honestly (GHA runner, apt GP
   version logged, not local gate-B/Sage GP 2.17.4).
6. Same-turn docs fold + replacement work launched before reporting;
   commit/push only within Jason's approval scope.

## Ceiling / do-not list

- Slot V s=0 is identification landed, never δ progress; quote it
  only with "δ_class still unbounded, B=<slack>".
- No cap escalation on tightest-B t9/t12; longer certify caps, R6
  fallback, and R3 spend/submit are Jason decisions — price, don't take.
- No GS/Route A/immunity/R5 restaffing without a new idea on record.
- Closes no curve, no leaf; H2 open ~81% unconditional / ~55%
  LTS-submittable (judgement, unchanged); nothing solved, nothing
  uploadable to Left to Solve from this lane.
- Fully-qualified leaf names only (R1.H2.R1.H1, not bare "H1").

## Friction footer

- Trouble: δ lane prep:gate failure — do/now/next sheets stacked while
  five Slot V scripts sat absent and landed RESULTs sat unfolded;
  this sheet itself breaches `next_delta.md`'s expiry and logs that.
- Rule (smallest fixing): one execute-or-STOP trigger per lane, then
  the lane is returned unstaffed until a gate log lands; build cards
  re-grep artefact existence at writing (absent script = build step
  named, never a dispatch card for a nonexistent file); fold is part
  of the slot, same turn as landing.
- Expected effect / measure: next swarm by artefact kind — ≥1 δ gate
  log (t12 Slot V slot.log or R4b fold), 0 new δ prep sheets;
  lanes staffed past expiry target 0.
