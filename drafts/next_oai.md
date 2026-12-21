# next_oai — dated STOP / execute trigger (swarm11 2/10)

Date: 2026-12-21. Scope ONLY this file. NO Lean/git/heavy CAS run by author.

## State, quoted whole

H2 OPEN, ~81% unconditional / ~55% LTS-submittable (judgement, unchanged).
Leaf order: R1.H2.R1.H1 (Branch A, y≡0 mod 6) first, then R1.H2.R1.H2
(Branch B), then R1.H2.R2, then R1.H2.R3 last (held; spend/submit needs
Jason approval). Nothing solved, nothing uploadable to Left to Solve.
δ_class unbounded (tightest slack B=2, t9/t12), Coleman promotions /
true-Ann / Coleman-closed = 0, caps frozen (no silent extension).
OAI modules are not LTS-legal in a submission file; credits travel whole
(Gemini Neon High guidance; spectral tail additionally OpenAI
openai/math d8a83e95f278 and Tariolle arXiv:2612.26449).

## Pre-state, re-measured at writing

- Head `4c906cc` ("Now sheets").
- `.github/workflows/heavy-slot.yml`: `grep -ci oai` = **0**. The OAI
  workflow patch is **unapplied**; no `oai` input/step exists, so
  OAI-importing targets cannot check on GitHub Actions yet.
- OAI imports verified by grep: `h2_spectral_adapter.lean`,
  `h2_spectral_adapter_v2.lean`, `h2_spectral_bridge_full.lean` each
  import `OAI.NumberTheory.Beal.Cyclic.Global`,
  `OAI.NumberTheory.Beal.Cyclic.Local` (:1–2) and
  `OAI.NumberTheory.Beal.Jets.Cast` (:10); `h2_spectral_hg_full.lean`
  imports OAI Global at :1. Bridge check (assembly fields 6→7→4) is
  therefore venue-blocked on GHA; local venue is balloon-gated
  (MemAvailable readings far below the B+D ≥1024 MiB gate).
- Prior OAI lane artefacts (10 sheets, zero gate logs):
  `build_oai_workflow.md`, `impl_oai_workflow_patch.md`,
  `apply_oai_workflow.md`, `gate_oai_apply_exec.md`,
  `exec_oai_patch_apply.md`, `run_oai_patch.md`, `do_oai.md`,
  `fold_oai_exec.md`, `go_oai.md`, `now_oai.md`. All expired unexecuted.
  This sheet is the dated STOP / execute trigger, not new design.

## Execute order (main only, same turn or dated STOP in STATUS)

1. Apply `impl_oai_workflow_patch.md` Patch 1–4 **plus** the
   tee-to-`slot-out/oai.log` amendment from `gate_oai_apply_exec.md`
   in one edit (acceptance lines must live in an uploaded artefact
   file, not only the job log).
2. Invariant: `oai=false` slots byte-identical to current behaviour.
   YAML-validate before any push.
3. Push workflow to R1.H2 and the identical workflow-only copy to the
   default branch R1.H1 (dispatch requires default branch), within
   Jason's approval scope for the authorised GHA queue work.
4. Dispatch bridge target with `oai=true`, inner cap 3600 /
   per-module cap 1800 frozen, job timeout = headroom only; dispatch a
   parallel non-OAI regression slot (per-target concurrency).
5. Fold artefact same turn (STATUS / status_2217 supersede-in-place /
   plan / OBLIGATIONS / README on material change), launch replacement
   work before reporting.

## Acceptance (conjunctive, parsed from artefact, not run conclusion)

- sha256 OK ×7 for the pinned OAI source files (local bytes; rev
  d8a83e95f278 alone is not a gate since local tree has no `.git`).
- `OAI <module> EXIT:0` ×7 and `oai_rev` line in `slot-out/oai.log`.
- Target `EXIT:0` + elapsed + peak RSS + head sha in `slot.log`.
- Non-OAI regression slot EXIT:0 (no behaviour change when `oai=false`).
- Missing RESULT/EXIT line = failure. Clone/hash failure = STOP;
  vendoring OAI sources only with licence check + Jason approval.
- Ceiling: venue unblock only. Bridge EXIT:0 ≠ hg proved here,
  ≠ spectral tail closed, ≠ any leaf/reduction solved, ≠ LTS upload.
  hg_full 798-module closure stays out of scope.

## Do-not list

- No unpinned clone; no partial-olean slot (fail step on partial build).
- No cap raise, no R3 spend, no LTS upload from a venue artefact.
- No further OAI prep sheet: lane returned unstaffed until applied
  diff + dispatch artefact or dated STOP is recorded.

## Friction footer

Trouble: ten prep sheets, zero gate logs in this lane; expiry clauses
written in every sheet and breached by staffing the next one — the
main-held workflow edit is the bottleneck, not design. Rule (smallest
fix): a main-held-edit lane gets exactly one execute-or-STOP trigger,
then is returned unstaffed until the applied diff + gate artefact (or
dated STOP) lands; acceptance lines must live in uploaded artefact
files, grep-verified pre-dispatch. Apply in next swarm briefs: staff
zero new OAI sheets; measure lanes staffed past expiry (target 0) and
artefact kind (target ≥1 gate log, 0 prep sheets); keep/revise/prune
by that measure.
