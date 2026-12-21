# swarm92 latest5 — run 50859597247 + any newer (RESULT/EXIT)

Checked: 2026-12-21 17:37:34Z (09:37 PST) via light `gh` only. No Lean/git/heavy/dispatch.
Scope: ONLY this file.

## Newer than 50859597247?
- **None** as of 17:37:34Z. `gh run list --limit 5` head is 50859597247 itself;
  next are 50859153137, 50859145843, 50859137698, 50859131135 (all heavy-slot,
  completed/success, 17:33Z) — i.e. older, not newer.

## Run 50859597247 identified
- Workflow: `heavy-slot` #100, `workflow_dispatch`, attempt 1
- Status/conclusion: **completed / success**
- Created 2026-12-21T17:36:05Z, updated 17:36:55Z (~50s wall; job `slot`
  17:36:14–17:36:55Z, id 156977607656)
- Branch: `Goormaghtigh.goormaghtigh_conjecture.R1.H2`
- Head SHA: `8cbe3edad4be23370aa7e161387d1d6914825660`
- URL: https://github.com/JasonSandoz/goormaghtigh-lean/actions/runs/50859597247
- Kind/target (from log): `kind: gp`, `target: drafts/bddf_t9_reduction2.gp`, args empty
- Command timed: `timeout 1800 gp -q drafts/bddf_t9_reduction2.gp`
  (PARI/GP installed; Lean/Sage steps skipped)
- Runtime: elapsed_seconds 11 (wall 0:10.98, user 10.95s, max RSS 25732 kB)

## RESULT / EXIT (verbatim from log)
```
RESULT bddf_t9_reduction_gp candidates=5144 reduced=2572 skipped=2572 B0=50000 delta_paid=0 grh=1
EXIT:0
```
(Exit status: 0; `EXIT:0` appears twice in Run-slot tail — wrapper + timed block.)

## Reading (no overclaim)
- Exactly half reduced (2572/5144), half skipped (2572; tail SKIPs are
  `why=not_principal e=[1]~`); tail REDUCED rows run to p=49999, consistent
  with B0=50000.
- `delta_paid=0` and `grh=1`: this run does **not** by itself pay delta_class
  and is GRH-flagged — do not fold as unconditional/delta closure without
  the owning agent's interpretation of reduced-vs-skipped coverage.

## Friction
- FOLD: write-early placeholder was written before gh queries, then replaced
  with this final version in the same scope file; no friction encountered —
  `gh run view/list --json` + `--log | grep RESULT/EXIT` identified target,
  result, and no-newer in 3 light calls.
