# agents.md rule — GitHub Actions heavy slots (impl draft, swarm2 10/10)

Scope: this file only. No Lean/git/heavy CAS run. Proposed rule text for
main to fold into `agents.md`; not applied here.

## Why

Local VM: virtio balloon held 6,443,824 kB of 8,189,764 kB
(2026-12-21 measurement), effective ~1.8 GiB. A small Lean check
(`h2_valuation_kill.lean`) peaked at 2.03 GB RSS on a GitHub runner
(15 GiB total / 14 GiB available, EXIT:0 in 3s) — i.e. even "light"
checks exceed local effective memory. Heavy Lean/CAS therefore runs on
GitHub Actions (`heavy-slot.yml`), local swarm preps artefacts.

## Rule (paste-ready)

> **Heavy slots run on GitHub Actions, in parallel per target.**
> - Venue: `.github/workflows/heavy-slot.yml`, manual dispatch only,
>   kinds `lean|gp|python`, pins Lean v4.34.1 / Mathlib d13f23b7.
>   Workflow file must exist on BOTH the working branch and the
>   default branch (dispatch requirement); default-branch copy is
>   workflow-file-only, never work product.
> - Parallelism: concurrency group is per kind+target. Independent
>   targets run simultaneously on separate runners; same target
>   serializes. Local rule unchanged: Lean serialized main-only and
>   one heavy CAS locally (memory), parallel only on GHA.
> - Caps travel: inner timeout (`inner_timeout_seconds`) enforces the
>   authorised cap; job `timeout_minutes` is headroom only, never a
>   cap extension. Env via `env` input (`KEY=VAL` pairs). Caps/gates
>   are never extended/lowered in-slot, on either venue.
> - Acceptance = artefact bundle, never run colour alone: download
>   `heavy-slot-log`, quote `slot.log` EXIT/elapsed/peak RSS/head sha
>   plus RESULT line. GP exits 0 on syntax error — missing RESULT is
>   failure. Generated GP ships per-row assignments (multi-line
>   top-level literals parse-fail) + definitions-load toy RESULT
>   before dispatch.
> - Provenance rides the log: runner GP is apt's version (≠ local
>   Sage-env 2.17.4), runner RAM/head sha logged per run; GRH/Stage-1
>   labels quoted whole with every number.
> - Scripts must be venue-portable before dispatch: no hardcoded
>   `~/miniforge3/...` paths (use `GP_BIN` env / `shutil.which`
>   fallback), no local-only gate floors that protect nothing on a
>   runner without a logged main/Jason decision, outputs copied into
>   `slot-out/` so the artifact contains the evidence.
> - Dispatch requires the target committed/pushed on the working
>   branch; that push needs Jason approval for that action (defaults
>   authorisation ≠ push approval). One reduction at a time order
>   (R1.H2.R1.H1 Branch A first) governs queue priority; parallel
>   dispatch does not reorder acceptance/fold-in.
> - Fold results into STATUS/plan/OBLIGATIONS/README/status sheet
>   same turn as the artefact lands; a failed/killed run (e.g.
>   exit 143 SIGTERM) is recorded as inconclusive, never as a check
>   result, and requeued only with the differing discipline stated.

## Friction footer

- Friction: heavy slots queued for days behind a local memory gate
  that the balloon made never-passable; prep sheets stacked while
  gate artefacts = 0. Rule above moves the gate to venue selection:
  if a slot cannot run locally, its next artefact is a GHA dispatch
  log, not another design sheet.
- Friction: first parallel dispatches cancelled/killed each other
  under a single concurrency group (t3 cancelled, φ exit 143).
  Per-target group + acceptance-by-artefact fixes both.
- Friction: GP syntax-error run showed green. RESULT-required
  acceptance is now explicit for every venue.
- Measure: count gate artefacts landed per swarm vs prep sheets;
  keep/revise this rule if GHA queueing, runner version drift, or
  artifact loss becomes the new bottleneck.
