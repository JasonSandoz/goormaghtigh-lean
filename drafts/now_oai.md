# now_oai — execute trigger (swarm10 2/10)

Scope ONLY this file. NO Lean/git/heavy CAS run by author.

## State, quoted whole
H2 OPEN, ~81% unconditional / ~55% LTS-submittable (judgement).
Leaf in progress: R1.H2.R1.H1 (Branch A, y≡0 mod 6) first, then
R1.H2.R1.H2 (Branch B), then R1.H2.R2, then R1.H2.R3 last/held.
Nothing solved, nothing uploadable to Left to Solve. δ_class
unbounded, tightest slack B=2 (t9/t12); δ_unit=0. Coleman
promotions/true-Ann/closed = 0. Caps frozen. OAI modules are
not LTS-legal; credits travel whole (Gemini Neon High; spectral
tail also OpenAI openai/math d8a83e95f278 + Tariolle
arXiv:2612.26449).

## Measured pre-state (2026-12-21, head 6034bfd)
- `.github/workflows/heavy-slot.yml`: `grep -ci oai` = 0. Patch
  unapplied. Nine prior OAI sheets on disk (build/impl/apply/
  gate/exec/run/do/fold/go), zero gate logs.
- `h2_spectral_bridge_full.lean:1-2,10` imports
  `OAI.NumberTheory.Beal.Cyclic.Global`, `.Local`,
  `OAI.NumberTheory.Beal.Jets.Cast` — bridge cannot check on
  GHA until the OAI closure lands in the workflow; local venue
  is balloon-gated (MemAvailable far below B+D ≥1024 MiB).
- Assembly fields 6→7→4 (10→7 BridgeInputs fields) are
  venue-blocked behind this lane, not math-blocked.

## NOW order (main, same turn — no tenth prep sheet)
1. Apply `drafts/impl_oai_workflow_patch.md` Patch 1–4 plus the
   gate amendment (OAI step tees to `slot-out/oai.log` under
   `set -euo pipefail`) in one edit. `oai=false` slots must stay
   byte-identical in behaviour.
2. YAML-validate; diff-check that only workflow lines changed.
3. Commit/push R1.H2, then identical workflow-only copy to
   default branch R1.H1 (dispatch requires default branch).
4. Dispatch bridge target with `oai=true`, inner cap3600 /
   per-module 1800 frozen, job timeout = headroom only; in
   parallel dispatch one non-OAI regression slot (per-target
   concurrency).
5. Fold artefact same turn (STATUS/status_2217 supersede in
   place, plan/OBLIGATIONS/README where superseded); launch
   replacement work before reporting.

## Acceptance (conjunctive, parsed from artefact, not run colour)
- sha256 OK ×7 OAI source pins in `slot-out/oai.log`.
- `OAI <module> EXIT:0` ×7, `oai_rev` line present.
- Slot `EXIT:0` + head sha + peak RSS in `slot.log`.
- Missing line = failure. Clone/hash failure = STOP; vendoring
  only with licence check + Jason approval. Killed run =
  inconclusive, shape fix before retry, caps never raised
  in-slot.

## Ceiling
Venue unblock only. Bridge EXIT:0 ≠ hg discharged here, ≠
spectral/leaf closure, ≠ LTS submission. Assembly wiring,
δ_class≤slack, Coleman true-Ann, cond2 t15–t18/t9 repair all
still owed after a PASS.

## Friction footer
Nine prep sheets, zero gate logs in this lane: prep:gate
failure, expiry clauses written but unenforced. Rule: a
main-held workflow-patch lane gets ONE execute-trigger sheet,
then is returned unstaffed until an applied diff + dispatch
artefact or a dated STOP lands; acceptance lines must live in
uploaded artefact files, grep-verified pre-dispatch (job-log
output is not evidence). Measure next swarm: lanes staffed
past expiry, target 0; artefact kind, target ≥1 gate log.
