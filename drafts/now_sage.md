# now_sage — dated STOP trigger for Sage-on-GHA lane

Date: 2026-12-21. Scope: ONLY this file. No Lean/git/heavy CAS run by author.

## Pre-state (measured at writing)

- Head `6034bfd`; `grep -c sage .github/workflows/heavy-slot.yml` = 0 — Sage kind still unapplied, no smoke artefact exists.
- `go_sage.md` declared itself the last sage sheet; this sheet therefore records the expiry breach, it is not new design.
- Smoke target unchanged: t8 re-export, landed `kernel_dim=13`, `alpha0_hol_pass_rows=1`, gate=alpha0-unit, Stage-1 not true-Ann, promotions=0. Labels travel whole.

## Now order (main, same turn — pick exactly one)

A. Execute `exec_sage_patch_apply.md` verbatim: count-asserted workflow edit (micromamba sage=10.10 pinned + cache), superseded artifact-copy hunk excluded (glob already `drafts/*.json`), YAML gate, push R1.H2 + workflow-only R1.H1 copy, binding t8 smoke inner cap900 frozen / timeout_minutes=60 headroom only.
   Acceptance conjunctive from artefact `slot.log`: EXIT:0 + RESULT + export JSON + `kernel_dim=13` + `alpha0_hol_pass_rows=1` + Sage 10.10 + head sha. Missing RESULT = failure.
   On PASS launch t10 p3, t5/t6 p5 Stage-1 in parallel same turn (RESULT+JSON sha+validator+mutation, prec10/caps frozen, `gate=` mandatory, j0 banned) and fold STATUS/status_2217/plan/OBLIGATIONS.
   On FAIL: one fix per smoke, rollback after two toolchain failures, mismatch = stop-and-re-derive, EXIT:124 = expiry finding, no cap raise.
B. Or record a dated STOP for the Sage lane in STATUS with reason and re-entry condition. No third option; no further sheet.

## Ceiling

Smoke PASS proves venue only. Promotions/true-Ann/closed stay 0, δ_class unbounded (tightest B=2), H2 open ~81%/~55% judgement, nothing solved or uploadable to Left to Solve.

## Friction footer

- Trouble: sage lane prep:gate is sheets-only across ≥8 sheets; expiry rules were written into each sheet and breached by staffing the next one.
- Rule: a main-held lane past expiry gets exactly one execute-or-STOP trigger (this file), then is returned unstaffed until a gate artefact (`slot.log`) or dated STOP lands. Staffing another prep sheet is the logged violation, not progress.
- Measure next swarm: artefact kind per lane (target ≥1 gate log, 0 new sage sheets); lanes staffed past expiry target 0.
