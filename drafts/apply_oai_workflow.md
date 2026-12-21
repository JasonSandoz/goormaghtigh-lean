# Apply: OAI closure in heavy-slot workflow (main-only)

Scope: this file only. No Lean/git/heavy CAS run by author.
Source spec: `drafts/impl_oai_workflow_patch.md` (unapplied at
writing); design: `drafts/build_oai_workflow.md` option 1.
This sheet is the apply checklist for main, under Jason's
2026-12-21 GHA approval. Nothing here closes a leaf: bridge
EXIT:0 on GHA discharges no `hg`/spectral debt and OAI imports
are not LTS-legal in a submission file (labels travel whole;
credits OpenAI `openai/math` + Tariolle arXiv:2612.26449 +
Gemini Neon High unchanged).

## Pre-state verified at writing (2026-12-21)

- `.github/workflows/heavy-slot.yml`: no `oai` input, no OAI
  step; lean LEAN_PATH =
  `$GITHUB_WORKSPACE:$HOME/mathlib4/.lake/build/lib/lean[:deps]`;
  header still says stale "one slot at a time" (concurrency
  group is already per kind+target, parallel).
- Target need is real: `h2_spectral_bridge_full.lean:1-2,10`
  imports `OAI.NumberTheory.Beal.Cyclic.Global`,
  `...Cyclic.Local`, `...Jets.Cast` — dispatching it today
  fails on import, not on math. Same class:
  `h2_spectral_adapter.lean`, `h2_spectral_adapter_v2.lean`.
  hg_full 798-module closure stays out of scope.
- Local order to mirror: `h2_check.sh:14`
  `LEAN_PATH=$REPO:$HOME/workspace/oai-lean:$MATHLIB_LEAN[:deps]`;
  build loop `h2_check.sh:26-34`, 7 modules
  `Cyclic/Cover Cyclic/Global Jets Cyclic/Local
  Jets/Valuation Jets/Algebra Jets/Cast`, per-module
  `timeout 1800 lean -j1 -s65536 -DautoImplicit=false -R .`.
- Hash pins spot-re-verified against local bytes at writing:
  `Cyclic/Cover.lean` `7a3d0a46…01020` ✓,
  `Jets/Cast.lean` `c2673061…2e925` ✓ (full 7 in impl sheet).
  Local `~/workspace/oai-lean` has no `.git`; recorded rev
  `d8a83e95f2784780115951f4e26343f0de305676` is provenance,
  the sha256 set is the gate. Do not substitute HEAD.

## Apply order (main only, one commit per branch)

1. Edit `.github/workflows/heavy-slot.yml` exactly per impl
   sheet §Patch 1–4: `oai` input (default `"false"`),
   `Install OAI modules` step between Lean/Mathlib and
   PARI/GP steps (`if: kind == 'lean' && oai == 'true'`,
   `set -e`, clone+checkout pin, `sha256sum -c` 7 files,
   build 7 modules, export `OAI_LEAN_PATH` via `$GITHUB_ENV`),
   slot-step LEAN_PATH gains
   `${OAI_LEAN_PATH:+:$OAI_LEAN_PATH}` after workspace,
   header pins line + per-target wording fix.
2. Invariant check before commit: with `oai=false`,
   `OAI_LEAN_PATH` unset ⇒ LEAN_PATH byte-identical to today;
   gp/python paths untouched. YAML-validate the file.
3. Commit workflow file only on
   `Goormaghtigh.goormaghtigh_conjecture.R1.H2`, push.
   Copy identical file to R1.H1 (default branch) worktree,
   commit, push — dispatch resolves the workflow from the
   default branch (procedure as 832c958/a73db07, cabb6b7/
   435e37a). Record both hashes in STATUS same turn.
4. Dispatch acceptance slot (parallel-safe, distinct target
   ⇒ distinct concurrency group; may run beside φ/CAS slots):

```bash
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f oai=true \
  -f target=h2_spectral_bridge_full.lean \
  -f inner_timeout_seconds=3600 -f timeout_minutes=180
```

   `timeout_minutes=180` is job headroom for Mathlib cache +
   7 OAI builds + slot, never an inner-cap extension; inner
   cap 3600 matches local discipline, per-module cap 1800.

## Acceptance (conjunctive; run conclusion alone is not pass)

1. Artefact `slot.log`: sha256 `OK` ×7, `OAI <m> EXIT:0` ×7,
   `oai_rev: d8a83e95…`, LEAN_PATH showing workspace:oai:
   mathlib order, target `EXIT:0`, elapsed + peak RSS +
   head sha. Missing any line = failure, even if run is green.
2. Download artefact, fold log into `drafts/` + STATUS/plan/
   OBLIGATIONS same turn; quote bridge result with its labels
   (constA=202/100, assuming `hg`; t20/t21 bounds as before).
3. Regression: one known-green non-OAI lean slot at default
   `oai=false` still EXIT:0 (proves byte-identical path).
4. Optional negative control: same bridge target `oai=false`
   fails on `OAI.*` import — proves the step did the work.
5. Clone/checkout/hash failure ⇒ stop, record exact error,
   do not retry with another rev; fallback is vendoring only
   after licence check + Jason approval. Partial oleans must
   never reach the slot (`set -e` step separation guarantees
   this; if a log shows slot ran after OAI failure, treat as
   workflow bug, fix before any further oai=true dispatch).

## Rollback

Revert the workflow commit on both branches (input defaults
false, so rollback is only needed if the step breaks non-OAI
slots — regression slot in acceptance is the detector).
No repo Lean file changes in this apply; nothing to roll
back in proof state.

## Do-not list

- No unpinned clone/HEAD, no olean caching without
  (Lean, Mathlib rev, OAI rev, source-hash) keying, no
  vendoring without licence check + Jason approval.
- No `oai=true` on gp/python kinds (step is lean-gated;
  passing it there is a brief error, return unstaffed).
- Bridge/adapter EXIT:0 ≠ spectral tail or R1.H2.R1.H1
  closure; `hg` hypothesis + LTS packaging remain labelled.
- Do not widen to hg_full closure in this apply.

## Friction footer

Friction: venue moved to GHA parallel slots while OAI-importing
targets silently stayed balloon-gated locally — two venues,
one target class uncovered, discovered by audit not dispatch.
Rule: every venue/workflow change ships, in the same swarm, a
target-class coverage list (which files the venue can/cannot
check, with import evidence) plus the patch sheet for the
uncovered class; dispatch briefs name check venue per file.
Measure: zero dispatches failing on import/venue mismatch.
