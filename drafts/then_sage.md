# then_sage — Sage-on-GHA lane, execute-or-STOP trigger

Scope: ONLY this file. No Lean/git/heavy CAS run by author.

## State quoted whole

H2 OPEN, ~81% unconditional / ~55% LTS-submittable (judgement,
unchanged). Leaf order: R1.H2.R1.H1 (Branch A, y≡0 mod 6) first,
then R1.H2.R1.H2 (Branch B), then R1.H2.R2, then R1.H2.R3 last
(held). Nothing solved, nothing uploadable to Left to Solve.
Coleman: Stage-1 exports 4 (C7/C13/C19/t8), promotions /
true-annihilator / Coleman-closed = 0; t8 finite layer EXIT:0,
gate=alpha0-unit; t10/t11/t12/t14 cond2 landed, Stage-1 absent;
j0 criterion banned, `gate=` field mandatory in every brief/export.
δ_class unbounded, tightest slack B=2 (t9/t12), δ_unit=0.
t15 B diag EXIT:4 at N=6200 ceiling (precision exhaustion, loss
6306 censored) — no rerun/higher N authorised, Jason decision
priced separately. Caps frozen everywhere; job timeout is headroom
only, inner timeout is the cap.

## Pre-state re-measured at writing

- Head `a29a759` ("Next sheets").
- `grep -c sage .github/workflows/heavy-slot.yml` = **0** — Sage
  kind patch still unapplied, no smoke artefact exists.
- Inputs present: `drafts/exec_sage_patch_apply.md`,
  `drafts/next_sage.md` (and the impl/apply/gate/run/go/now chain
  behind them, all expired unexecuted).

## Then: execute-or-STOP, same turn, main only

1. Apply the Sage-kind diff per `exec_sage_patch_apply.md` verbatim:
   count-asserted edit, superseded artifact-copy hunk excluded
   (workflow already copies `drafts/*.json`), YAML-parse gate
   before any push.
2. Push workflow to R1.H2 branch and workflow-only copy to default
   branch R1.H1 (dispatch requires default branch), within Jason's
   authorised GHA/commit scope; report both hashes.
3. Binding smoke dispatch: t8 Coleman re-export, kind=sage,
   inner cap900 frozen, timeout_minutes=60 install headroom only.
4. No third option: if not executing this turn, record a dated
   STOP in STATUS.md naming the blocker. Another prep sheet is
   not an option.

## Acceptance (conjunctive, parsed from artefact slot.log)

Smoke PASS requires ALL of: EXIT:0, RESULT line present (missing
RESULT = failure even on green run), export JSON in artefact,
`kernel_dim=13`, `alpha0_hol_pass_rows=1`, Sage 10.10 version
logged, head sha in log, peak RSS recorded. Labels travel whole:
t8 Stage-1, gate=alpha0-unit, not true-Ann, promotions stay 0.

- PASS → launch t10 (p=3), t5/t6 (p=5) Stage-1 exports in
  parallel same turn; fold STATUS/plan/OBLIGATIONS/status sheet
  same turn; then t12/t14/t11. C13/C19 promotions label-gated
  behind Branch A leaf.
- Toolchain failure → one fix per smoke; rollback after two
  toolchain failures, record dated STOP.
- RESULT mismatch vs kernel_dim=13 → stop-and-re-derive, do not
  widen tolerance/precision; prec10 frozen.
- EXIT:124 = expiry finding, recorded as such, no cap raise.

## Ceiling

Smoke PASS proves venue only. It closes no curve, no leaf, pays
nothing toward δ_class or true-Ann, and authorises no LTS upload.
Solved-leaf bar remains: checked EXIT:0 log + standard axioms
only + LTS lint clean + zero labelled debt, then upload per
Jason's standing instruction.

## Friction footer

Friction: sage lane is sheets-only across ≥10 sheets
(design/impl/apply/gate/exec/run/go/now/next/then) with zero gate
logs; every sheet declared expiry and the next sheet breached it —
this one included, logged as such. Root cause: main-held workflow
edit with no enforcement mechanism, so swarm slots keep being
spent re-describing an unexecuted five-step order.
Rule: a main-held-edit lane gets exactly one execute-or-STOP
trigger sheet; after that the lane is returned unstaffed until a
gate artefact (smoke slot.log) or a dated STOP lands. Verified
patch text ships as a count-asserted scripted edit in the same
swarm it is verified, not as another sheet.
Measure next swarm by artefact kind: ≥1 gate log in this lane,
0 new sage prep sheets; lanes staffed past expiry target 0.
