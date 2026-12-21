# final_sage — Sage-on-GHA lane, execute-or-STOP (swarm15 1/10)

Scope: ONLY this file. NO Lean/git/heavy CAS run by this agent.

## State quoted whole

H2 OPEN, ~81% unconditional / ~55% LTS-submittable (judgement estimates,
unchanged). Leaf order: R1.H2.R1.H1 (Branch A, y≡0 mod 6) first, then
R1.H2.R1.H2 (Branch B), then R1.H2.R2, then R1.H2.R3 (held, last LTS
slot). Nothing solved, nothing uploadable to Left to Solve. Coleman:
Stage-1 exports 4 (C7/C13/C19/t8), promotions / true-annihilator /
Coleman-closed = 0. δ_class unbounded, tightest slack B=2 (t9/t12),
δ_unit=0. t15 B diag EXIT:4 at N=6200 ceiling (precision exhaustion,
loss 6306 censored; no rerun/higher N authorised, Jason decision priced:
structural loss vs raise ceiling vs defer). Caps frozen everywhere;
job timeout is headroom only, inner timeout is the cap.

## Pre-state re-measured at writing

- Head `c35d450` ("Later sheets").
- `grep -ci sage .github/workflows/heavy-slot.yml` = **0**: the Sage
  kind patch is still unapplied; no smoke artefact exists.
- Lane history: ≥13 sage prep sheets (build/impl/apply/gate/exec/run/
  do/go/now/next/then/after/later), zero gate logs. Every prior sheet's
  one-swarm expiry has been breached by staffing the next sheet,
  including this one; logged, not excused.

## Execute-or-STOP order for main (no third option)

1. Apply `drafts/exec_sage_patch_apply.md` verbatim, excluding the
   superseded artefact-copy hunk (workflow already copies
   `drafts/*.json` into `slot-out/`). Count-asserted edit; drift = STOP.
2. YAML-validate; push R1.H2, then workflow-only copy to default
   branch R1.H1 (dispatch requires workflow on default branch).
3. Binding smoke: t8 re-export, `kind=sage`, inner cap900 frozen,
   `timeout_minutes=60` install headroom only.
4. Conjunctive acceptance parsed from artefact `slot.log`, never the
   run conclusion: EXIT:0 + RESULT line + export JSON in artefact +
   `kernel_dim=13` + `alpha0_hol_pass_rows=1` + Sage 10.10 version
   line + head sha. Missing RESULT = failure (GP/Sage green ≠ pass).
5. On PASS: launch t10 p3, t5/t6 p5 Stage-1 exports in parallel
   (per-target concurrency), fold STATUS/plan/OBLIGATIONS/status sheet
   same turn, labels whole (Stage-1, not true-Ann; gate= field
   mandatory, j0 banned; GRH labels per curve unchanged).
6. On failure: one fix per smoke; rollback the sage kind after two
   toolchain failures; mismatch vs landed t8 numbers = stop-and-
   re-derive, never widen tolerance or raise cap/prec in-slot.
7. If not executed this turn: record a dated STOP in STATUS naming
   the blocker. Silence is not a state.

## Ceiling

Smoke PASS proves venue only. It pays nothing toward δ_class,
true-annihilator assembly, cond2 t15–t18, t9 enlarged-Γ, or LTS
packaging; promotions stay 0 until t8 template labels land. No LTS
upload from any Stage-1 artefact. R3 spend/submit, cap raises, and
the t15 ceiling fork remain Jason decisions.

## Friction footer

Trouble: sage lane is sheets-only across ≥13 sheets with zero gate
logs; expiry clauses written in every sheet and breached by staffing
the next, so prep:gate is the failure, not the patch design.
Rule (smallest fix): a main-held workflow-patch lane gets exactly one
execute-or-STOP trigger sheet; after it, the lane is returned
unstaffed until a gate log or dated STOP lands, and verified patch
text ships as a scripted count-asserted edit in the same swarm that
verifies it. Trigger: any brief naming a new sage prep sheet.
Action: return unstaffed, cite this file. Expected effect: next sage
artefact is a smoke `slot.log` or a dated STOP.
Measure next swarm by artefact kind: ≥1 gate log, 0 new sage sheets;
if a 14th sheet is staffed, the rule itself has failed and main must
say so in STATUS rather than write a 15th.
