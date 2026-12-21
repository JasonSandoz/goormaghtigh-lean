# Run: OAI heavy-slot patch (main executes, no more sheets)

Scope: this file only. No Lean/git/heavy CAS run by author.
Inputs: `impl_oai_workflow_patch.md` (patch + sha256 pins),
`gate_oai_apply_exec.md` (tee amendment), exec order
`exec_oai_patch_apply.md`. This is a run card, not a redesign.

## Pre-state verified 2026-12-21 (this swarm)

- Head `e23ddc6`; `.github/workflows/heavy-slot.yml` 107 lines,
  `grep -c oai` = 0 — patch unapplied.
- Blocked targets: `h2_spectral_bridge_full.lean`,
  `h2_spectral_adapter{,_v2}.lean`, assembly bridge (import
  `OAI.*`). hg_full 798-module closure out of scope.

## Run order (main only, stop on any failure)

1. Apply impl Patch 1–4 verbatim: input `oai` default `false`;
   `Install OAI modules` step clone-at-pin
   `d8a83e95f2784780115951f4e26343f0de305676`, 7 sha256 pins
   verified before build, per-module cap 1800 frozen;
   LEAN_PATH workspace:oai:mathlib:deps; header pins line.
   Same edit, gate amendment: OAI step
   `set -euo pipefail; mkdir -p slot-out`, body teed to
   `slot-out/oai.log` (job-log-only output is not evidence).
   Invariant: `oai=false` ⇒ LEAN_PATH byte-identical, existing
   gp/python/lean slots untouched.
2. YAML-validate; diff review — only input + OAI step +
   LEAN_PATH line + header wording may change. Extra hunk =
   STOP, hand-merge, do not push.
3. Commit workflow-only on
   `Goormaghtigh.goormaghtigh_conjecture.R1.H2`, push; identical
   file to R1.H1 default-branch worktree, commit, push
   (dispatch resolves workflow from default branch). Record
   both hashes in STATUS same turn.
4. Dispatch (parallel-safe, caps frozen):

   ```bash
   gh workflow run heavy-slot.yml \
     --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
     -f kind=lean -f oai=true \
     -f target=h2_spectral_bridge_full.lean \
     -f inner_timeout_seconds=3600 -f timeout_minutes=180
   # regression in parallel: known-green non-OAI lean, oai=false
   ```

   Inner 3600 / per-module 1800 frozen; `timeout_minutes=180`
   is install headroom only, never a cap extension.

## Acceptance (conjunctive, from artefact, not run conclusion)

- `oai.log`: sha256 `OK` ×7, `OAI <m> EXIT:0` ×7, `oai_rev:`
  line present.
- `slot.log`: target `EXIT:0`, elapsed, peak RSS, head sha.
- Regression slot `EXIT:0`.
- Missing any line = failure even if run green. Clone/hash
  failure ⇒ stop, record exact error, no other rev/HEAD;
  vendoring only after licence check + Jason approval.
- Fold artefact logs into `drafts/` + STATUS/plan/OBLIGATIONS
  same turn, labels whole (bridge constA=202/100 assuming
  `hg`).

Ceiling: bridge EXIT:0 discharges no `hg`/spectral debt,
closes no R1.H2.R1.H1 (Branch A) leaf, OAI imports not
LTS-legal in a submission file, nothing uploaded to Left to
Solve. Credits whole: OpenAI `openai/math` + Tariolle
arXiv:2612.26449 + Gemini Neon High.

## Friction footer

Friction: sixth sheet in this lane (design/impl/apply/gate/
exec/run), zero applied patches or gate logs — prep:gate
failure, exec sheet's one-swarm expiry already breached by
commissioning this card. Rule restated, binding: next artefact
in this lane must be the applied workflow diff + dispatch
artefact, or a dated STOP with reason + owner; briefs for a
seventh sheet returned unstaffed. Measure: gate logs per lane
vs prep sheets, reviewed each swarm; a lane at 0 gate logs
after its exec sheet gets execution or STOP, never prose.
