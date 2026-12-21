# do_oai — execute OAI workflow patch (main-held)

Scope: ONLY this file. NO Lean/git/heavy CAS run by author.
Pre-state re-verified 2026-12-21: head `30202b8`, workflow 107 lines,
`grep -ci oai` = 0 — patch still unapplied. This is the seventh sheet
in this lane with zero gate logs; it is an execute-order, not design.
Inputs (do not re-derive): `drafts/impl_oai_workflow_patch.md`
(Patch 1–4), `drafts/gate_oai_apply_exec.md` (tee amendment),
`drafts/run_oai_patch.md` (run order).

## Do, in order, main only

1. Apply impl Patch 1–4 to `.github/workflows/heavy-slot.yml` plus the
   gate amendment in the same edit: OAI step tees to
   `slot-out/oai.log` under `set -euo pipefail`, so every acceptance
   line rides the uploaded artefact (job-log-only output is not
   evidence; upload is `slot-out/` only).
2. Invariant: with `oai=false` (default) existing slots are
   byte-identical in behaviour. YAML-parse gate before any push;
   diff touches workflow only.
3. Commit + push R1.H2, then identical workflow-only copy to default
   branch R1.H1 (dispatch requires workflow on default branch).
   Within Jason's authorised GHA-queue scope; no other files ride.
4. Dispatch bridge target with `oai=true`, inner cap3600 /
   per-module 1800 frozen, job timeout = headroom only. In parallel
   (per-target concurrency) dispatch one non-OAI regression slot.
5. Fold same turn: parse artefact, not run conclusion.

## Acceptance (conjunctive, from artefact)

- sha256 OK ×7 OAI source files (pins in impl sheet, verified
  on-runner before build; local tree has no `.git`, rev alone is
  not a gate; clone at pinned rev `d8a83e95f278…`).
- `OAI <module> EXIT:0` ×7 in `slot-out/oai.log`, `oai_rev` line.
- Target slot EXIT:0 + peak RSS + head sha in `slot.log`;
  regression slot EXIT:0 unchanged.
- Missing RESULT/EXIT line = failure, however green the run.
- Clone/hash failure = stop and report; vendoring only with licence
  check + Jason approval. Optional negative control (corrupt pin
  must fail) before trusting PASS.

## Ceiling / labels whole

Bridge EXIT:0 ≠ hg/spectral/leaf closure; H2 OPEN, ~81%/~55%
judgement unchanged, nothing solved/uploadable. OAI modules are not
LTS-legal imports; spectral tail stays a labelled leaf in any LTS
packaging. Credits whole: Gemini Neon High guidance; spectral tail
additionally OpenAI `openai/math d8a83e95f278` + Tariolle
arXiv:2612.26449. Caps frozen; no cap raise in-slot; killed run =
inconclusive, shape fix before retry, never same-shape rerun.

## Friction footer

Trouble: six prep sheets (design/impl/apply/gate/exec/run), zero
gate logs; practice outran rulebook and venue. Rule: expired lane
gets one execute-order brief to main, never another design sheet;
every workflow-step patch names which uploaded file carries each
acceptance line, grep-verified before dispatch. Measure: next OAI
artefact must be applied diff + dispatch artefact or dated STOP;
an eighth prep sheet is returned unstaffed. Apply in next briefs;
keep/revise/prune by whether gate log lands this swarm.
