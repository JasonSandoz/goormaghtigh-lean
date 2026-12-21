# Build OAI modules in heavy-slot workflow — design

Scope: this file only. No Lean/git/heavy CAS run by author.

## Problem

`heavy-slot.yml` lean mode installs Lean v4.34.1 + Mathlib d13f23b7
cache and sets `LEAN_PATH=$GITHUB_WORKSPACE:mathlib...`. It has **no
OAI modules**, so any target importing `OAI.*` fails on the runner:
`h2_spectral_adapter.lean`, `h2_spectral_adapter_v2.lean`,
`h2_spectral_bridge_full.lean`, `h2_spectral_hg_full.lean`
(imports e.g. `OAI.NumberTheory.Beal.Cyclic.Global`,
`...Cyclic.Local`, `...Jets.Cast`). Spectral bridge checks therefore
still queue behind the local VM balloon — the exact blocker GHA was
set up to remove.

Local state: `~/workspace/oai-lean` is **not a git repo** (7 `.lean`
files, oleans built). `h2_check.sh` builds them in dependency order
only if oleans are missing:
`Cyclic/Cover, Cyclic/Global, Jets, Cyclic/Local, Jets/Valuation,
Jets/Algebra, Jets/Cast` under `OAI/NumberTheory/Beal/`, with
`lean -j1 -s65536 -DautoImplicit=false -R . -o <olean> <src>`,
timeout 1800 each, and puts `$HOME/workspace/oai-lean` on LEAN_PATH.
Recorded provenance: OpenAI `openai/math` rev `d8a83e95f278`
(verify before quoting in a submission; local tree has no `.git`
to re-derive it from).

## Options

1. **Clone in workflow (preferred if public at that rev).** Add a
   step gated on a new boolean input `oai` (default false, so
   existing slots unchanged):
   - clone the OAI source repo at the pinned rev into `$HOME/oai-lean`;
   - build the 7 modules in `h2_check.sh` order (copy the loop
     verbatim, paths adjusted), logging `OAI <m> EXIT:<ec>` per module;
   - prepend `$HOME/oai-lean` to LEAN_PATH in the lean branch.
   Risk: if the rev is not fetchable publicly, this fails at clone —
   that failure is itself the signal to use option 2. Do not silently
   fall back to a different rev: pin or refuse.
2. **Vendor sources into this repo** (e.g. `vendor/oai-lean/…`,
   7 files). Self-contained, no external fetch, exact bytes pinned
   by our own commit. Costs: licence/attribution check required
   before committing third-party code, repo grows, updates are manual.
   Needs Jason approval for the vendoring commit specifically.
3. **Cache oleans as workflow artifact/cache.** Rejected as primary:
   oleans are toolchain+Mathlib-pin specific; a stale cache silently
   checking against wrong oleans is worse than a slow build. Only
   acceptable keyed by (Lean version, Mathlib rev, OAI rev, module
   source hashes) with hash verification on restore.

## Recommended implementation (option 1, cache optional later)

- New input `oai: "true"|"false"` default `"false"`.
- Step `Install OAI modules` `if: inputs.kind == 'lean' && inputs.oai == 'true'`:
  clone at pin, build loop from `h2_check.sh:26-36` verbatim except
  root path, `set -e` semantics via explicit EXIT check per module
  (workflow `set +e` in slot step must not mask an OAI build failure:
  fail the step, no slot run on partial oleans).
- LEAN_PATH: `$GITHUB_WORKSPACE:$HOME/oai-lean:$HOME/mathlib4/...`
  (same relative order as `h2_check.sh:14`).
- Log provenance in slot header: OAI rev, per-module EXIT, build
  elapsed. Acceptance bundle unchanged: slot.log EXIT/elapsed/peak
  RSS/head sha + OAI lines.
- hg_full (798-module closure) stays out of scope: this is the
  7-module adapter/v2/bridge closure only, same as local.

## Acceptance

1. Dispatch `kind=lean oai=true target=h2_spectral_bridge_full.lean`
   → EXIT:0 in slot.log, OAI module EXIT:0 ×7, peak RSS recorded.
2. Negative control: same target `oai=false` still fails import
   (proves the step, not cache luck, did the work) — one cheap slot,
   optional if (1) log shows fresh clone+build.
3. Existing non-OAI lean slot still green with default `oai=false`.
4. Docs fold same turn: STATUS/plan queue line "spectral bridge
   GHA-checkable", credits unchanged (OpenAI openai/math +
   Tariolle arXiv:2612.26449 for spectral tail; Gemini Neon High).

## Do-not list

- No unpinned `git clone` of OAI HEAD; no vendoring without licence
  check + Jason approval; no olean cache without hash keying.
- No claiming spectral/H1-tail closure from a bridge check alone:
  hg hypothesis and LTS packaging (OAI imports are not LTS-legal
  in a submission file) remain labelled debts.

## Friction footer

Friction: GHA route removed the memory gate for Mathlib-only files
but spectral targets silently stayed local-only; the gap surfaced
only as a caveat in a status message, not as a queued slot.
Rule: every new heavy-slot venue capability lists which previously
blocked targets it does **not** cover, and each uncovered class gets
a named design sheet + acceptance dispatch in the same swarm.
