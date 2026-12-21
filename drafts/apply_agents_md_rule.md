# Apply sheet — GHA heavy-slot rule into agents.md (swarm3 6/10)

Scope: this file only. No Lean/git/heavy CAS. Source:
`drafts/impl_agents_md_gha_rule.md` (paste-ready rule, swarm2 10/10).
Target: `agents.md` (4422 lines at writing). This sheet is the
apply instruction for main; the rule is **not** in agents.md yet
(grep `GitHub Actions|heavy-slot|GHA` in agents.md = 0 hits at
writing — verify again at apply time; if hits exist, merge, do not
duplicate).

## Conflict that must be resolved in the same edit

`agents.md:533` Lean check rule (strict) currently reads: "Lean
checks are serialized: only one Lean check at a time, ever. No
parallel `lean`/`lake` checks, including by swarm agents." That
"ever" now contradicts authorised practice (Jason 2026-12-21:
GitHub Actions heavy slots, parallel per target; runs already
landed in parallel). Applying the GHA rule without amending that
line leaves agents.md self-contradictory and briefs will cite
whichever half suits them. Both edits land in one commit.

## Edit 1 — amend Lean check rule first bullet (agents.md:535-538)

Replace:

> - Lean checks are serialized: only one Lean check at a time, ever.
>   No parallel `lean`/`lake` checks, including by swarm agents.
>   Swarm agents do not run Lean at all; the main agent runs checks
>   one at a time and records command, exit code, and log path.

With:

> - Lean checks are serialized **locally**: only one Lean check at a
>   time on this VM, ever; no parallel local `lean`/`lake` checks,
>   including by swarm agents (swarm agents do not run Lean at
>   all). The main agent runs local checks one at a time and
>   records command, exit code, and log path. On GitHub Actions,
>   independent targets may check in parallel on separate runners
>   (Heavy-slot rule below); same target still serializes, and
>   acceptance/fold-in order is unchanged.

## Edit 2 — insert new section between Lean check rule and Documentation rule

Insertion point: immediately before `## Documentation rule`
(agents.md:567 at writing). Insert verbatim:

> ## Heavy-slot rule — GitHub Actions venue (Jason, 2026-12-21)
>
> Local VM: virtio balloon held 6,443,824 kB of 8,189,764 kB
> (2026-12-21 measurement), effective ~1.8 GiB; a small Lean check
> peaked at 2.03 GB RSS on a GitHub runner (15 GiB total). Heavy
> Lean/CAS therefore runs on GitHub Actions; the local swarm preps
> artefacts. A slot that cannot run locally gets a GHA dispatch
> log as its next artefact, not another design sheet.
>
> - Venue: `.github/workflows/heavy-slot.yml`, manual dispatch
>   only, kinds `lean|gp|python`, pins Lean v4.34.1 / Mathlib
>   d13f23b7. Workflow file must exist on BOTH the working branch
>   and the default branch (dispatch requirement); the
>   default-branch copy is workflow-file-only, never work product.
> - Parallelism: concurrency group is per kind+target. Independent
>   targets run simultaneously on separate runners; same target
>   serializes. Local rule unchanged (Lean serialized main-only,
>   one heavy CAS locally); parallel only on GHA.
> - Caps travel: `inner_timeout_seconds` enforces the authorised
>   cap; job `timeout_minutes` is headroom only, never a cap
>   extension. Env via `env` input (`KEY=VAL` pairs). Caps/gates
>   are never extended/lowered in-slot, on either venue.
> - Acceptance = artefact bundle, never run colour alone: download
>   `heavy-slot-log`, quote `slot.log` EXIT/elapsed/peak RSS/head
>   sha plus the RESULT line. GP exits 0 on syntax error — missing
>   RESULT is failure. Generated GP ships per-row assignments
>   (multi-line top-level literals parse-fail) + a definitions-load
>   toy RESULT before dispatch.
> - Provenance rides the log: runner GP is apt's version (not the
>   local Sage-env 2.17.4); runner RAM and head sha logged per
>   run; GRH/Stage-1 labels quoted whole with every number.
> - Scripts must be venue-portable before dispatch: no hardcoded
>   `~/miniforge3/...` paths (use `GP_BIN` env / `shutil.which`
>   fallback), no local-only gate floors that protect nothing on a
>   runner without a logged main/Jason decision, outputs copied
>   into `slot-out/` so the artifact contains the evidence.
> - Dispatch requires the target committed/pushed on the working
>   branch; that push needs Jason approval for that action
>   (defaults authorisation is not push approval). One reduction
>   at a time (R1.H2.R1.H1 Branch A first) governs queue
>   priority; parallel dispatch does not reorder acceptance or
>   fold-in.
> - Fold results into STATUS/plan/OBLIGATIONS/README/status sheet
>   the same turn the artefact lands. A failed/killed run (e.g.
>   exit 143 SIGTERM) is recorded as inconclusive, never as a
>   check result, and requeued only with the differing discipline
>   stated.

## Apply checklist (main, one commit)

1. Re-grep agents.md for `heavy-slot` — 0 hits required, else merge.
2. Edit 1 + Edit 2 in the same commit; no other agents.md changes
   ride along (rule diffs stay reviewable).
3. Verify: `grep -n "Heavy-slot rule" agents.md` = 1 hit, section
   sits between Lean check rule and Documentation rule; the word
   "ever" no longer scopes GHA.
4. Mark `drafts/impl_agents_md_gha_rule.md` and this sheet
   superseded in place with the commit hash (one-live-sheet rule,
   agents.md Documentation rule).
5. Next swarm briefs cite "Heavy-slot rule" by name; measure gate
   artefacts landed vs prep sheets per swarm (self-improving loop).

## Friction footer

- Friction: rule drafted (swarm2) but agents.md still says
  serialized "ever" while parallel GHA runs are already landing —
  practice outran the rulebook, the exact failure the
  self-improving loop exists to prevent. Fix: apply sheets name
  the contradicting line and amend it in the same edit, never
  append-only.
- Friction: apply-sheet stacking risk (impl sheet → apply sheet →
  ...). This sheet expires after one swarm unapplied: main either
  lands both edits or records a dated refusal; a third sheet on
  this rule is returned unstaffed.
- Measure: after apply, count briefs citing the Heavy-slot rule
  and GHA gate artefacts per swarm; keep/revise if runner version
  drift or artifact loss becomes the bottleneck.
