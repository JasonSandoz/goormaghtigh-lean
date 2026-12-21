# go_sage — execute Sage-on-GHA now or dated STOP

Date: 2026-12-21. Scope: ONLY this file. No Lean/git/heavy CAS run by author.

## Pre-state (measured at writing)

- Head `81bb8c3`; `grep -c sage .github/workflows/heavy-slot.yml` = 0 — patch unapplied, no smoke run.
- Prior lane sheets (build/impl/apply/gate/exec/run/do/fold) all expired unexecuted; prep:gate failure.
- Smoke target on record: t8 re-export, landed `kernel_dim=13`, `alpha0_hol_pass_rows=1`, gate=alpha0-unit, Stage-1 not true-Ann, promotions=0. Labels travel whole.

## Go order (main, same turn)

1. Apply `exec_sage_patch_apply.md` verbatim: count-asserted workflow edit adding `sage` kind (micromamba sage=10.10 pinned + cache), excluding the superseded artifact-copy hunk (glob already `drafts/*.json`). YAML-parse gate before any push.
2. Push R1.H2 + workflow-only copy to default branch R1.H1 (dispatch requires it). Within Jason's authorised GHA/queue scope; no other files ride along.
3. Binding smoke dispatch: kind=sage, t8 re-export, inner cap900 frozen, timeout_minutes=60 install headroom only. Parallel per-target; φ/R4b slots unaffected.
4. Acceptance parsed from artefact `slot.log`, conjunctive: EXIT:0 + RESULT line + export JSON in artefact + `kernel_dim=13` + `alpha0_hol_pass_rows=1` + Sage 10.10 version line + head sha. Missing RESULT = failure (green run ≠ pass).
5. On PASS: launch production in parallel same turn — t10 p3 Stage-1, t5/t6 p5 — each RESULT+JSON sha+validator+mutation bundle, prec10/caps frozen, `gate=` field mandatory, j0 banned. Fold STATUS/status_2217/plan/OBLIGATIONS same turn.
6. On FAIL: one fix per smoke; rollback after two toolchain failures; mismatch vs landed values = stop-and-re-derive, never widen tolerance; EXIT:124 = expiry finding, cap never raised in-slot.

## Ceiling

Smoke PASS proves venue only: reproduces t8 Stage-1, promotions/true-Ann/closed stay 0, δ_class unbounded (tightest B=2), H2 open ~81%/~55% judgement, nothing solved/uploadable to Left to Solve.

## Friction footer

- Trouble: ≥7 sage prep sheets, 0 gate logs; expiry clauses written but unenforced by staffing.
- Rule: this is the last sage sheet. Next artefact in lane must be smoke `slot.log` artefact or a dated STOP in STATUS; a further prep sheet is returned unstaffed.
- Measure next swarm: lanes staffed past expiry (target 0), prep:gate ratio per lane.
