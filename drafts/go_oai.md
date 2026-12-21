# go_oai — main execute trigger (swarm9 2/10)

Date: 2026-12-21. Scope ONLY this file. NO Lean/git/heavy CAS run by
author; nothing committed/pushed/submitted by author.

## State, quoted whole

H2 OPEN, ~81% unconditional / ~55% LTS-submittable (judgement).
Sequence: R1.H2.R1.H1 (Branch A, y≡0 mod 6) first, then R1.H2.R1.H2
(Branch B), then R1.H2.R2, then R1.H2.R3 last/held. Nothing solved,
nothing uploadable to Left to Solve. δ_class unbounded, tightest
slacks t9/t12 B=2, δ_unit=0. Coleman promotions/true-Ann/closed = 0.
Caps frozen; no cap/N escalation in-slot; R3 spend/submit and any
push beyond Jason's stated scope need Jason approval.

OAI lane purpose: venue unblock only. `h2_spectral_bridge_full.lean`
imports `OAI.NumberTheory.Beal.Cyclic.Global` and
`OAI.NumberTheory.Beal.Cyclic.Local` (lines 1–2, re-grepped at
writing), so the bridge and assembly fields 6→7→4 cannot check on
GitHub Actions until the heavy-slot workflow gains the OAI closure;
locally the ~6.15 GiB balloon / B+D gate may never pass. OAI modules
are not LTS-legal imports; credits travel whole (Gemini Neon High;
spectral tail additionally OpenAI openai/math d8a83e95f278 and
Tariolle arXiv:2612.26449).

Pre-state re-verified at writing: `grep -c -i oai
.github/workflows/heavy-slot.yml` = 0 — patch still unapplied, no
`oai` input/step, no smoke artefact. Eight prep sheets exist in this
lane (build/impl/apply/gate/exec/run/do/fold), zero gate logs.

## Go order (main only, execute verbatim or dated STOP)

1. Apply `drafts/impl_oai_workflow_patch.md` Patch 1–4 plus the
   gate amendment in the same edit: OAI step tees to
   `slot-out/oai.log` under `set -euo pipefail`, so every acceptance
   line lives in the uploaded artefact, not the job log.
2. Invariant: `oai=false` slots byte-identical to current workflow.
   YAML-validate before any push.
3. Commit/push workflow to R1.H2 and identical workflow-only copy to
   default branch R1.H1 (dispatch requires default branch), within
   Jason's authorised GHA-queue scope; report both hashes.
4. Dispatch bridge target with `oai=true`, inner cap 3600,
   per-module cap 1800 frozen, job timeout headroom only; dispatch a
   parallel non-OAI regression slot (per-target concurrency).
5. Fold artefact same turn: STATUS/plan/OBLIGATIONS/README/status
   sheet supersede-in-place, stale-phrase grep, replacement work
   launched before reporting.

## Acceptance (conjunctive, parsed from artefact)

- sha256 OK ×7 for pinned OAI sources, verified on-runner before build.
- `OAI <module> EXIT:0` ×7 in `slot-out/oai.log`.
- `oai_rev` = pinned rev d8a83e95f278… recorded in artefact.
- Target `EXIT:0` + elapsed + peak RSS + head sha in `slot.log`.
- Regression slot EXIT:0. Missing RESULT/EXIT line = failure;
  run conclusion alone is never acceptance.
- Clone/hash failure = STOP. Vendoring OAI sources only with licence
  check + Jason approval. No unpinned clone; hg_full 798-module
  closure out of scope.

Ceiling: bridge EXIT:0 is a venue/elaboration result only. It does
not close hg, the spectral tail as an LTS leaf, any curve, or any
reduction; δ_class, Coleman true-Ann, and B1/B2/C1/C2 labelled
theory fields are untouched. No LTS upload from this lane.

## Friction footer

- Trouble: eight prep sheets, zero gate logs in the OAI lane; expiry
  clauses written but unenforced, prep:gate ratio unbounded.
- Rule: a main-held workflow-patch lane gets one go-trigger sheet,
  then is returned unstaffed until the applied diff + dispatch
  artefact lands or a dated STOP/refusal is recorded in STATUS.
  Every workflow-step patch states which uploaded file carries each
  acceptance line, grep-verified before dispatch; job-log-only
  output is not evidence.
- Measure: next swarm, count lanes staffed past expiry (target 0)
  and artefacts by kind (target ≥1 gate log, 0 new prep sheets in
  this lane). Keep/revise/prune this rule by that count.
