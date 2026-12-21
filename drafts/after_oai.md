# after_oai — execute-or-STOP trigger (swarm13 2/10)

Scope: ONLY this file. No Lean/git/heavy CAS run by this agent.

## State quoted whole

H2 open, ~81% unconditional / ~55% LTS-submittable (judgement,
unchanged). Leaf order: R1.H2.R1.H1 (Branch A, y≡0 mod 6) first,
then R1.H2.R1.H2 (Branch B), then R1.H2.R2, then R1.H2.R3 last
(held). Nothing solved, nothing uploadable to Left to Solve.
δ_class unbounded (tightest slack t9/t12 B=2, δ_unit=0); Coleman
promotions/true-Ann/closed = 0; caps frozen; R3 spend/submit and
cap raises are Jason decisions. OAI modules are not LTS-legal;
credits travel whole (Gemini Neon High; spectral tail additionally
OpenAI openai/math d8a83e95f278 and Tariolle arXiv:2612.26449).

## Measured pre-state (head df1dbdf)

- `.github/workflows/heavy-slot.yml`: `grep -ci oai` = 0 — the OAI
  patch is still unapplied; no `oai` input, no OAI install step.
- `h2_spectral_bridge_full.lean` imports OAI modules at :1–2 and
  :10 (`OAI.NumberTheory.Beal.Cyclic.Global`, `.Local`,
  `OAI.NumberTheory.Beal.Jets.Cast`), so the bridge and assembly
  fields 6→7→4 cannot check on GitHub Actions until the patch
  lands; locally they are balloon/B+D-gate blocked.
- 12 prior OAI-lane sheets in drafts/, zero gate logs. This sheet
  breaches their expiry clauses by being staffed; logged as such.

## Execute-or-STOP order for main (same turn, no third option)

1. Apply impl Patch 1–4 (`drafts/impl_oai_workflow_patch.md`) plus
   the gate amendment (OAI step tees to `slot-out/oai.log` under
   `set -euo pipefail`) in one edit; `oai=false` slots must stay
   byte-identical to current behaviour.
2. YAML-validate; push workflow to R1.H2 and the identical
   workflow-only copy to default branch R1.H1 (dispatch requires
   the workflow on the default branch).
3. Dispatch bridge target with `oai=true`, inner cap3600 /
   per-module cap1800 frozen, job timeout = install headroom only;
   dispatch a parallel non-OAI regression slot.
4. Fold artefact same turn (STATUS/plan/OBLIGATIONS/README where
   superseded, stale-phrase grep, replacement work launched before
   reporting).
   — Or record a dated STOP/refusal in STATUS naming the blocker.

## Acceptance (conjunctive, parsed from artefact, not run conclusion)

- sha256 OK ×7 (pinned OAI source files verified on-runner before
  build; local tree has no .git, rev alone is not a gate).
- `OAI <module> EXIT:0` ×7 and `oai_rev` line in `slot-out/oai.log`.
- Target `EXIT:0` + head sha + peak RSS in `slot.log`.
- Missing line / missing RESULT = failure. Clone or hash failure =
  STOP; vendoring only with licence check + Jason approval.
- Ceiling: venue unblock only. Bridge EXIT:0 ≠ hg/spectral/leaf
  closure; δ_class, true-Ann, and LTS packaging remain owed.

## Friction footer

- Trouble: 12 OAI prep sheets, zero applied diffs/gate logs;
  expiry clauses written but unenforced, and this staffing itself
  breaches them. Prep:gate = 12:0.
- Rule: a main-held workflow-patch lane gets ONE execute-or-STOP
  trigger, then is returned unstaffed until an applied diff +
  dispatch artefact or a dated STOP lands. Verified patch text
  ships as a scripted, count-asserted edit in the same swarm it is
  verified — never as another sheet.
- Acceptance lines must live in uploaded artefact files
  (`slot-out/`), grep-verified against the workflow's artefact
  globs before dispatch; job-log-only output is not evidence.
- Measure next swarm by artefact kind: ≥1 OAI gate log,
  0 new OAI prep sheets, lanes staffed past expiry = 0.
