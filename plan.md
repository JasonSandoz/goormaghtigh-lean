# Plan — main (whole conjecture)

Status as of 2026-12-18. This branch holds everything; per-node branches
hold only their relevant files + README/plan.

## ⚠️ Uncommitted work not in this commit

The following exists in the working tree of the `R1.H2` checkout but is
**not** committed to main yet — do not treat main as containing it:

- `h2_spectral_adapter.lean` (2,743 lines, compile-checked clean,
  axiom-clean): spectral tail $t\le22$ conditional only on
  `hg : Global Shape.Local`.
- Import minimization of all 109 Lean files (wholesale `import Mathlib`
  replaced by specific modules; serialized re-checks pending).
- Drafts: spectral audit/signatures, repo scans, Left-to-Solve map and
  reduction skeleton (`drafts/lefttosolve/`).

## Done

- **Reduction R1** formalized (`lab/tree/R1.lean`): H1 → H2 → H3 → root.
- **H1 (odd length):** substantial formalization toward Yuan's theorem
  (branch `…R1.H1` @ `0be4834`); site leaves R1.H1.R1.H1 and R1.H1.R2.H1
  proved, R1.H1.R1.H2 / R1.H1.R2.H2 open.
- **H2 (even length):** repo closes $y\equiv2\pmod4$ (all $t$) and
  $y\le2000$ (LEAN-GREEN per repo). Open remainder was $4\mid y$,
  $y>2000$, $t\ge6$, surviving $y\equiv0,8\pmod{12}$.
- **H2 spectral tail (uncommitted, above):** $t\le22$ on the remainder,
  $t\in\{7,13,19\}$ on $y\equiv8\pmod{12}$, conditional only on `hg`.
- **Branches:** all 27 Left-to-Solve tree nodes now have matching branches
  on GitHub; per-branch README/plan/prune in progress (20-agent swarm).

## In progress

- **hg discharge:** serialized→3-wide build of the 798-module openai/math
  closure (pinned `d8a83e95f278`) to prove
  `hg = global_of_spectral @Spectral.inequality localBridge`, making the
  spectral tail unconditional.
- Serialized checks of import-minimized files, dependencies first.

## Next

1. Commit adapter + import minimization to main / R1.H2 once checks pass.
2. Finite H2 curves in cost order: $t=22$ finite range ($y\lesssim3010$),
   $t=6$ Selmer pipeline, $t=7,13,19$ reconnaissance, composites via
   Eisenstein/cyclotomic cuts. Zone 3 ($t=3,4,5$) Coleman gap; pronic BHV.
3. H1 remaining leaves; H3 untouched (template plans on its branches).
4. Left-to-Solve submission mapping — nothing submitted without Jason's
   explicit approval. Single-file embedding of the spectral tail is
   infeasible (adapter + 798-module closure, Lean pin mismatch); a
   reduction submission (R1.H2.R2-style) is the realistic route.

## Rules

- Minimal imports only; never wholesale `import Mathlib`.
- One Lean check at a time (upstream closure ≤3-wide).
- No commits/pushes/submissions beyond branch docs without Jason's say-so.

## Overnight 2026-12-19
hg discharged + t=22 eliminated (both kernel-checked, axiom-clean). Next: check_queue serialized; closed_small_52 v2 fix (decide OOM); BHV repair check after dep oleans; C6 Selmer local conditions (PARI, h_K=1 certified); C7 field h=1 certified, Selmer dim go/no-go.
