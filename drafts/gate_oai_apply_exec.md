# Gate: OAI workflow apply — executable sequence (main only)

Scope: this file only. No Lean/git/heavy CAS run by author.
Sources: `drafts/impl_oai_workflow_patch.md` (exact patch,
unapplied), `drafts/apply_oai_workflow.md` (checklist),
`drafts/build_oai_workflow.md` (design). Venue: GitHub Actions
heavy-slot, under Jason's 2026-12-21 GHA approval. Ceiling:
bridge EXIT:0 discharges no `hg`/spectral debt, closes no
R1.H2.R1.H1 leaf, OAI imports are not LTS-legal in a submission
file; credits OpenAI `openai/math` + Tariolle arXiv:2612.26449
+ Gemini Neon High unchanged, labels travel whole.

## Pre-state re-verified at writing (2026-12-21)

- `.github/workflows/heavy-slot.yml` (107 lines): no `oai`
  input/step (grep 0 hits); inputs end at `timeout_minutes`
  (default 120); concurrency per kind+target (parallel);
  header still stale "one slot at a time".
- Anchors for the impl patch all present verbatim:
  `Install Lean + Mathlib cache` step, then
  `Install PARI/GP` (`if: inputs.kind != 'lean'`), slot-step
  LEAN_PATH line
  `export LEAN_PATH="$GITHUB_WORKSPACE:$HOME/mathlib4/.lake/build/lib/lean${DEPS:+:$DEPS}"`.
- Targets needing it: `h2_spectral_bridge_full.lean`
  (imports `OAI.NumberTheory.Beal.Cyclic.Global/.Local`,
  `Jets.Cast`), `h2_spectral_adapter{,_v2}.lean`.
  hg_full 798-module closure out of scope.

## Gate-blocking amendment to impl patch (apply with it)

Impl acceptance requires sha256 `OK` ×7 + `OAI <m> EXIT:0` ×7
+ `oai_rev:` in the artefact, but the workflow uploads only
`slot-out/` and the OAI step as written prints to the job log,
which is **not** in the artefact — a green run would be
unfoldable. Fix in the same edit, no extra slot:

- OAI step first line: `set -euo pipefail; mkdir -p slot-out`
  and wrap the body so its stdout tees to `slot-out/oai.log`
  (e.g. `{ ...; } 2>&1 | tee slot-out/oai.log` with pipefail,
  so clone/hash/build failure still fails the step and the
  slot never runs on partial oleans).
- Slot step already creates `slot-out/` with `mkdir -p`
  (no clobber) and uploads the whole dir — `oai.log` rides.
- Acceptance greps run over `slot.log` + `oai.log` together.

## Exec sequence (main, in order, stop on any failure)

1. Apply impl §Patch 1–4 + amendment above to
   `.github/workflows/heavy-slot.yml` only. Invariant:
   `oai=false` ⇒ `OAI_LEAN_PATH` unset ⇒ LEAN_PATH
   byte-identical to today; gp/python paths untouched.
2. YAML-validate; diff review: only input + OAI step +
   LEAN_PATH line + header wording changed.
3. Commit workflow-only on
   `Goormaghtigh.goormaghtigh_conjecture.R1.H2`, push;
   copy identical file to R1.H1 (default) worktree, commit,
   push (dispatch resolves workflow from default branch).
   Record both hashes in STATUS same turn.
4. Dispatch acceptance (parallel-safe, distinct target):

```bash
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f oai=true \
  -f target=h2_spectral_bridge_full.lean \
  -f inner_timeout_seconds=3600 -f timeout_minutes=180
```

   Caps frozen: inner 3600, per-OAI-module 1800;
   `timeout_minutes=180` is install/cache headroom only,
   never an inner-cap extension.
5. Regression in parallel: one known-green non-OAI lean slot
   at default `oai=false` (proves byte-identical path).
   Optional negative control: bridge target `oai=false`
   must fail on `OAI.*` import.

## Acceptance (conjunctive; run conclusion alone ≠ pass)

Artefact bundle: `oai.log` sha256 `OK` ×7, `OAI <m> EXIT:0`
×7, `oai_rev: d8a83e95f2784780115951f4e26343f0de305676`;
`slot.log` LEAN_PATH workspace:oai:mathlib order, target
`EXIT:0`, elapsed + peak RSS + head sha. Missing any line =
failure even if run green. Then: download artefact, fold
logs into `drafts/`, STATUS/plan/OBLIGATIONS same turn,
quote bridge with labels (constA=202/100 assuming `hg`).
Clone/checkout/hash failure ⇒ stop, record exact error, no
retry at another rev/HEAD; vendoring only after licence
check + Jason approval. Slot running after OAI-step failure
= workflow bug; fix before any further `oai=true` dispatch.

## Rollback / do-not

Revert workflow commit on both branches (needed only if
non-OAI slots break; regression slot is the detector). No
unpinned clone, no olean cache without (Lean, Mathlib rev,
OAI rev, source-hash) keying, no `oai=true` on gp/python,
no widening to hg_full, bridge EXIT:0 ≠ spectral/leaf
closure, nothing uploaded to Left to Solve from this gate.

## Friction footer

Friction: impl patch's acceptance bundle named artefact lines
its own step never wrote into the artefact — same class as
the t3 exporter JSON glob miss; would have burned a green
180-minute slot. Rule: every workflow-step patch states, per
acceptance line, which uploaded file carries it, verified by
grep of the upload path before dispatch; job-log-only output
is not evidence. Measure: zero green-but-unfoldable slots.
