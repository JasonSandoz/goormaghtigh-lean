# next_sage — execute-or-STOP trigger, Sage-on-GHA lane (swarm11 1/10)

Date: 2026-12-21. Scope: ONLY this file. No Lean/git/heavy CAS run by author.

## Pre-state (measured at writing)

- Head `4c906cc`; `grep -c sage .github/workflows/heavy-slot.yml` = 0 — Sage
  kind still unapplied, no smoke artefact exists.
- Prior sage sheets (build/impl/apply/gate/exec/run/do/go/fold/now) all expired
  unexecuted; `now_sage.md` declared itself the last sheet, so staffing this
  one is the logged expiry breach, not new design.
- Smoke target unchanged: t8 re-export, landed `kernel_dim=13`,
  `alpha0_hol_pass_rows=1`, gate=alpha0-unit, Stage-1 not true-Ann,
  promotions=0. Labels travel whole; fully-qualified leaf R1.H2.R1.H1
  (Branch A) first.

## Next order (main, same turn — pick exactly one)

A. Execute `exec_sage_patch_apply.md` verbatim: count-asserted workflow edit
   (micromamba sage=10.10 pinned + cache), superseded artifact-copy hunk
   excluded (glob already `drafts/*.json`), YAML gate, push R1.H2 +
   workflow-only R1.H1 default-branch copy, binding t8 smoke inner cap900
   frozen / `timeout_minutes=60` install headroom only, parallel per-target.
   Acceptance conjunctive from artefact `slot.log`: EXIT:0 + RESULT + export
   JSON + `kernel_dim=13` + `alpha0_hol_pass_rows=1` + Sage 10.10 + head sha.
   Missing RESULT = failure (green run ≠ pass).
   On PASS: launch t10 p3, t5/t6 p5 Stage-1 exports in parallel same turn
   (RESULT+JSON sha+validator+mutation bundle, prec10/caps frozen, `gate=`
   mandatory, j0 banned), then t12 p5, t14/t11 p3; fold
   STATUS/status_2217/plan/OBLIGATIONS same turn.
   On FAIL: one fix per smoke, rollback after two toolchain failures,
   mismatch = stop-and-re-derive, EXIT:124 = expiry finding, no cap raise,
   killed run = inconclusive.
B. Or record a dated STOP for the Sage lane in STATUS with reason and
   re-entry condition. No third option; no further sheet staffed.

## Ceiling

Smoke PASS proves venue only. Promotions/true-Ann/Coleman-closed stay 0,
δ_class unbounded (tightest t9/t12 B=2), H2 open ~81% unconditional /
~55% LTS-submittable (judgement), nothing solved or uploadable to
Left to Solve. C13/C19 promotions remain label-gated behind Branch A leaf.

## Friction footer

- Trouble: sage lane prep:gate is sheets-only across ≥9 sheets; each sheet
  wrote an expiry rule and the next swarm breached it by staffing another.
- Rule: a main-held lane past expiry gets exactly one execute-or-STOP
  trigger, then is returned unstaffed until a gate artefact (`slot.log`)
  or dated STOP lands. Staffing another prep sheet is the logged
  violation, not progress; acceptance lines must live in uploaded
  artefact files, glob grep-verified pre-dispatch.
- Measure next swarm: artefact kind per lane (target ≥1 gate log,
  0 new sage sheets); lanes staffed past expiry target 0; prep:gate ≤2:1.
