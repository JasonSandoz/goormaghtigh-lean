# Exec: apply OAI heavy-slot patch (main only, final sheet)

Scope: this file only. No Lean/git/heavy CAS run by author.
Supersedes as exec order: `build_oai_workflow.md` (design) →
`impl_oai_workflow_patch.md` (exact patch + sha256 pins) →
`apply_oai_workflow.md` (checklist) → `gate_oai_apply_exec.md`
(sequence + tee amendment). This sheet is the one main executes
from; the other four are inputs, not parallel orders. **Expiry:
one swarm.** If unapplied after that, main records a dated STOP
(reason + owner) instead of commissioning a fifth sheet — four
prep sheets, zero gate logs in this lane is itself the friction.

## Pre-state re-verified 2026-12-21 (this swarm)

- `.github/workflows/heavy-slot.yml`: 107 lines, `grep -c oai`
  = 0 — patch still unapplied, anchors as in gate sheet.
- Targets blocked until applied: `h2_spectral_bridge_full.lean`,
  `h2_spectral_adapter{,_v2}.lean` (import `OAI.*`); assembly
  bridge check likewise venue-blocked. hg_full 798-module
  closure out of scope.

## Apply (main, stop on any failure, no partial state)

1. Apply impl Patch 1–4 verbatim (input `oai` default false;
   `Install OAI modules` step clone-at-pin
   `d8a83e95f2784780115951f4e26343f0de305676` + 7 sha256 pins
   from impl sheet, verified before build; LEAN_PATH
   workspace:oai:mathlib:deps; header pins line) **plus gate
   amendment in the same edit**: OAI step
   `set -euo pipefail; mkdir -p slot-out`, body teed to
   `slot-out/oai.log`, so every acceptance line lands in the
   uploaded artefact (job-log-only output is not evidence).
   Invariant: `oai=false` ⇒ LEAN_PATH byte-identical, existing
   gp/python/lean slots untouched.
2. YAML-validate; diff review — only input + OAI step +
   LEAN_PATH line + header wording may change. Any other hunk
   = STOP, hand-merge, do not push.
3. Commit workflow-only on
   `Goormaghtigh.goormaghtigh_conjecture.R1.H2`, push; copy
   identical file to R1.H1 default-branch worktree, commit,
   push (dispatch resolves workflow from default branch).
   Record both hashes in STATUS same turn.

## Dispatch + acceptance (parallel-safe, caps frozen)

```bash
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f oai=true \
  -f target=h2_spectral_bridge_full.lean \
  -f inner_timeout_seconds=3600 -f timeout_minutes=180
# regression in parallel: known-green non-OAI lean slot, oai=false
```

Inner 3600 / per-module 1800 frozen; `timeout_minutes=180` is
install headroom only. Conjunctive acceptance, parsed from
artefact (run conclusion alone ≠ pass): `oai.log` sha256 `OK`
×7 + `OAI <m> EXIT:0` ×7 + `oai_rev:` line; `slot.log` target
`EXIT:0` + elapsed + peak RSS + head sha; regression EXIT:0.
Missing line = failure even if green. Clone/hash failure ⇒
stop, record exact error, no other rev/HEAD; vendoring only
after licence check + Jason approval. Fold artefact logs into
`drafts/` + STATUS/plan/OBLIGATIONS same turn, labels whole
(bridge constA=202/100 assuming `hg`).

Ceiling: bridge EXIT:0 discharges no `hg`/spectral debt,
closes no R1.H2.R1.H1 leaf, OAI imports not LTS-legal in a
submission file, nothing uploaded to Left to Solve. Credits:
OpenAI `openai/math` + Tariolle arXiv:2612.26449 + Gemini
Neon High, unchanged.

## Friction footer

Friction: this lane now has design/impl/apply/gate/exec sheets
(5) and no applied patch or gate log — prep:gate failure, same
class as status-sheet stacking. Rule: a lane gets at most one
exec sheet after its impl patch; the next artefact must be the
applied diff + dispatch artefact or a dated STOP, and briefs
for a fifth sheet are returned unstaffed. Measure: gate logs
per lane vs prep sheets, reviewed each swarm.
