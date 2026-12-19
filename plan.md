# Plan — Goormaghtigh.goormaghtigh_conjecture.R1.H1.R2.H1

<!-- Template: Status / Statement / Known results / Approach / Tasks /
     Dependencies / Risks. Fill in for work done; leave templated on
     untouched branches. -->

## Status

**PROVED** on Left to Solve (hypothesis H1 of reduction R1.H1.R2).
No open work on this leaf. This branch is documentation + the parent
reduction file only; the proof itself is upstream (see below).

## Statement

```lean
def H1 : Prop :=
  ∀ x n : ℕ, 3 ≤ x → 5 ≤ n → Odd n → n ≠ 5 → n ≠ 13 →
    x ^ 2 + x + 1 = 2 ^ n - 1 → False
```

(Exact definition in `lab/tree/R1.H1.R2.lean`, namespace
`OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2`.)

## Known results

- Equivalent to Ramanujan–Nagell $2^{n+2} - (2x+1)^2 = 7$; complete solution
  $n+2 \in \{3,4,5,7,15\}$ (Nagell 1948), leaving only $(x,n) = (5,5)$ and
  $(90,13)$ in range — both excluded by hypothesis.
- Parent reduction R1.H1.R2 (@danwahl) proved: `H1 → H2 → R1.H1`, including
  $n=5 \Rightarrow 31$, $n=13 \Rightarrow 8191$ stitching.
- Repo audit (on `main`: `lab/trackC-bridge-design.md`, 2026-12-16) records
  the H1 proof as `proofs-R1.H1.R2.H1.lean` (484 lines, @mjkang-estrella)
  covering exactly this edge; not vendored in this repo.

## Approach

Done — no approach needed. If the proof ever needs to be vendored/replayed
here: factorisation in $\mathbb{Q}(\sqrt{-7})$ (class number 1) via
$N((u+\sqrt{-7})/2) = 2^{n}$ with $u = 2x+1$, then 2-adic coefficient
comparison; or import the upstream proof file unchanged.

## Tasks

- [x] Identify exact statement and proved status (Left to Solve tree map).
- [x] Prune branch to relevant files only (`lab/tree/R1.H1.R2.lean`).
- [x] README with problem, exact Lean statement, theory, formulas.
- [ ] (Optional, only if Jason asks) Vendor upstream H1 proof into this
      branch and replay-check it serialized, minimal imports.
- [ ] Push branch (orchestrator/Jason; local commit only for now).

## Dependencies

- Parent: R1.H1.R2 reduction (in-branch). Sibling R1.H1.R2.H2 remains open
  (11 pts) — tracked on its own branch, not here.
- Upstream proof file not in repo; statement/status from Left to Solve via
  `drafts/lefttosolve/reduction_tree_map.md` on `main`.

## Risks

- None mathematical (proved). Only bookkeeping: keep credit lines
  (@danwahl reduction, @mjkang-estrella proof, Gemini Neon High guidance
  where applicable) if material is ever submitted.
