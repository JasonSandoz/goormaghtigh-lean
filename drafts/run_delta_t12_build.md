# Run sheet — build δ Slot V t12 script (Branch A, R1.H2.R1.H1)

Date: 2026-12-21. Scope: this file only. No Lean/git/heavy CAS run by
author. Main builds + dispatches. Supersedes nothing; executes
`drafts/exec_delta_t12_card.md` step 1 verbatim.

## State, quotable whole

- t12: kerDim=kerDimUpper=7, threshold t−3=9, **honest slack B=2**
  (tightest with t9), cond1=1, cond2=1 prod verified, isoUsed=0,
  GRH-conditional, Stage-1 not true-Ann. Export
  `drafts/t12_selmer_fast_v3.json` sha256 `b5efe3fd…fb01`: degree 23,
  genus 11, ambientDim 39, fuCount 11, clgpOrder 1
  (GRH-conditional), S=[2,3,131,1093,1677323,30156950740058633],
  targets [11,4,4,5,2,6], slack 2.
- δ_unit^hi=0 (sweep done); remaining debt is **δ_class ≤ 2 alone**.
  Full certify EXIT:124 @900s, past cliff, no rerun on spec.
- Dead, do not revive: Route A (shave=0), immunity R3, R1 literature,
  all six R5 routes. R6 deferred (defaults). R4 lane gated on R4b
  t9 pricing + Jason approval.
- Slot V landings (C13/C7/C19/t16 rankV=40/kerVdim=16, t15, t10)
  are s=0 S-unit identifications: **pay nothing toward δ_class**.

## Artefact state at writing (re-grepped 2026-12-21)

- `drafts/t12_sgen_valuations.gp` **does not exist** (ls of
  `drafts/*sgen*` shows c7/c13/c19/t10/t15/t16 only). Build is
  step 1, not dispatch.
- Templates on disk: `drafts/t15_sgen_valuations.gp`,
  `drafts/t10_sgen_valuations.gp`, both landed GHA cap300.
- Export present: `drafts/t12_selmer_fast_v3.json`.

## Build spec (main, exact)

1. Mirror `t15_sgen_valuations.gp` structure; nf-only
   (`nfinit` + `idealprimedec` + `idealval`; no class-group calls,
   no `nfhilbert` — banned at high ramification).
2. Coefficients a0..a38 transcribed verbatim from export
   `ambientGeneratorCoeffs`, Python round-trip check before write;
   never hand-copy.
3. Export sha256 `b5efe3fd…fb01` pinned in-script, re-checked at
   runtime; drift = STOP, no re-derive in-slot.
4. Per-row assignments only (multi-line matrix literals parse-fail
   at EXIT:0 with no RESULT — measured t9 paircheck); script ends
   `quit;`; definitions-load toy RESULT before dispatch.
5. Pre-registered expected shape: a0=−1, a1..a11 units,
   **rankV=27, kerVdim=12** (=1+fuCount), permBlock=1,
   unitValsZero=1, decPinned=1, i.e. ker V = span{a0..a11}.
   Deviation ⇒ ker V basis printed verbatim, stop, re-derive.

## Dispatch + acceptance

- GHA heavy-slot, kind=gp, target=`drafts/t12_sgen_valuations.gp`,
  inner_timeout_seconds=300 (frozen cap; job timeout headroom
  only), parallel per-target concurrency. START header: script
  sha + export pin + apt GP version (≠ Sage-env 2.17.4,
  provenance rides log).
- Acceptance conjunctive: slot.log EXIT:0 **and** exact
  `RESULT t12_valuations rankV=27 kerVdim=12 permBlock=1
  unitValsZero=1 decPinned=1`. Missing RESULT = failure even on
  EXIT:0; run conclusion ≠ pass. Fold same turn
  (STATUS/status_2217/plan/OBLIGATIONS); RESULT always paired
  with "δ_class still unbounded, B=2".
- Routing: expected = identification landed, no label moves,
  queue t11/t18 → t14 → t17. Surprise (kerVdim≠12 or
  permBlock/unitValsZero=0) = stop-and-report, δ re-derivation
  before any quote; a paying surprise is not δ_class≤2 until
  route+hypotheses+verifier bundle lands. EXIT:124/missing
  RESULT = censored, no in-slot cap raise/rerun.

## Ceiling

Slot V PASS closes nothing: t12 stays GRH-conditional, δ_class≤2
still owed via R4-priced certify (Jason approval) or R6 at
trigger. No leaf/reduction solved, nothing uploadable to
Left to Solve.

## Friction footer

- Friction: queue sheets said "Slot V t12 next" while the script
  did not exist — dispatch-first reading burns a slot. Rule: run
  sheets re-grep artefact existence at writing; build step named
  before dispatch, with template named.
- Friction: B=2 tightness tempts cap escalation. Rule: caps
  frozen in-slot; spend only on measured R4b rate + Jason
  approval.
- Friction: Slot V PASS quoted as GRH progress. Rule: RESULT
  line and "δ_class still unbounded, B=2" travel in the same
  sentence.
- Next artefact in this lane must be the built script sha + toy
  RESULT, then the slot.log — not another sheet. This sheet
  expires after one swarm unbuilt.
