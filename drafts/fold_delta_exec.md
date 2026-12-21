# fold δ exec — swarm8 9/10

Scope ONLY this file. NO Lean/git/heavy CAS run by this agent.
Leaf: **R1.H2.R1.H1 (Branch A)** first; H2 OPEN, ~81% unconditional /
~55% LTS-submittable (judgement, unchanged). Nothing solved/uploadable.

## δ state, quotable whole

- GRH removal turns on **δ_class ≤ slack alone**: δ_unit sweep done,
  `dunit_hi=0` for C13/C19/t9–t18. Tightest slacks **t9/t12 B=2**.
- Dead, do not restaff: Route A every t (reciprocity forces shave=0),
  immunity R3 (iff δ_class=0), R1 literature, all six R5 routes.
  GS undecided ≠ live; no GS rerun, no-nfhilbert redesign binding if
  ever staffed, does not resurrect Route A.
- Live: R2 Slot V identification, R4b t9 diag (authorised, in flight
  on GHA), R6 deferred to δ-exhaustion / pre-R3 trigger.
- Slot V landed, s=0 identification, pays **nothing** toward δ_class:
  C7 rankV=11/kerVdim=7, C13 32/13, C19 33/19,
  **t16 GHA 50851319589 PASS**
  `RESULT t16_valuations rankV=40 kerVdim=16 permBlock=1 unitValsZero=1 decPinned=1`
  EXIT:0. Void first t16 dispatch (missing `--main-agent-held`,
  EXIT:99) recorded, not a result.
- δ t15 Slot V GHA 50851564083 success; δ t10 Slot V GHA 50851706711
  success — RESULT lines must be copied verbatim from artefacts at
  fold, never inferred from run conclusion. Pre-registered ceilings:
  t15 (0,2)-shave kill, t10 GS kill + S-unit identification; neither
  is δ_class progress. δ_class still unbounded after both.
- t15 B cond2 diag is a separate lane: EXIT:4 at N=6200 ceiling
  (precision exhaustion, loss 6306) — Jason structural decision,
  authorises no rerun/higher N, and pays nothing toward δ.

## Exec order (main)

1. Fold t15/t10 Slot V RESULT+EXIT verbatim from artefacts into
   STATUS.md / drafts/status_2217.md (supersede in place) /
   plan.md / OBLIGATIONS.md same turn; stale-phrase grep
   (`Slot V pending`, `t15.*not run`, `t10.*not run`).
2. Build absent `drafts/t12_sgen_valuations.gp` mirroring the t15
   template: nf-only, **no nfhilbert**, per-row GP assignments,
   `quit;`, definitions-load toy RESULT, export pin in-script.
   State quotable whole: t12 kerDim=7, threshold 9, B=2 (tightest
   with t9), cond1/cond2 done, GRH-conditional, δ_unit=0,
   debt δ_class≤2. Pre-registered expected shape rankV=27/kerVdim=12.
3. Dispatch t12 Slot V on GHA heavy-slot, kind=gp, inner cap300
   frozen (job timeout headroom only). Then Slot V t11/t18 → t14 →
   t17, same cap, parallel per-target.
4. Fold R4b t9 diag when it lands: cert=1 shrinks GRH for t9 only;
   EXIT:124 = pricing only, R4d priced not authorised, no cap
   escalation in-slot. t9 labels whole: GRH-conditional, s=4,
   slack B=2, cond1=0 genuine via paircheck PASS
   (`v_all_plus=1 d0_pattern_ok=1 calls=38`).

## Acceptance

- Conjunctive: artefact `slot.log` EXIT:0 **and** exact RESULT line;
  missing RESULT = failure (GP exits 0 on syntax error). Parse the
  artefact, never the run conclusion. Head sha + apt GP version
  quoted (≠ Sage-env 2.17.4).
- Expected s=0 shape = identification landed, quoted only paired with
  "δ_class still unbounded, B=<slack>". Surprise shape =
  stop-and-re-derive, no in-slot reinterpretation. EXIT:124 =
  censored expiry, recorded, cap never raised without Jason.
- Ceiling: Slot V closes no curve/leaf, discharges no GRH label,
  nothing uploadable to Left to Solve. R6/cap raises/R3 remain
  Jason decisions.

## Friction footer

- Trouble: δ lane accumulated design/impl/gate/exec/run/do sheets
  (≥6) while the t12 script still does not exist and landed t15/t10
  RESULTs sat unfolded — prep:gate failure, expiry clauses unenforced.
- Rule (smallest fix): a δ sheet is staffed only if the previous
  sheet's gate artefact (built .gp sha, dispatch RESULT log, or
  verbatim fold) exists; otherwise the lane returns one execute
  trigger to main and is unstaffed until a gate log lands. Every
  Slot V RESULT is quoted paired with "δ_class still unbounded,
  B=<slack>" so s=0 identification is never read as δ progress.
- Measure next swarm: artefact kind per lane (target ≥1 gate log,
  0 new δ prep sheets); prune/revise this rule if t12 build+dispatch
  lands without another sheet.
