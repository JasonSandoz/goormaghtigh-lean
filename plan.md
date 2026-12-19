# Plan — `Goormaghtigh.goormaghtigh_conjecture.R1.H1.R1`

Template plan for a Left-to-Solve reduction branch. Fill in each section as
work is done; leave untouched sections as template text.

## Goal

Prove child **H2** (`∀ x y k, 2 ≤ y → y < x → (x²+x+1)(y-1)+1 = y^(2k+5) → x = 5 ∨ x = 90`),
which with the proved H1 and the @Oceanswave reduction implication closes
parent R1.H1. See `README.md` for exact statements.

## Child status

| Child | Statement | Status |
|---|---|---|
| R1.H1.R1.H1 | (implication form, no step page) | ✅ PROVED on Left to Solve |
| R1.H1.R1.H2 | `∀ x y k, 2≤y → y<x → (x²+x+1)(y-1)+1 = y^(2k+5) → x=5 ∨ x=90` | ⬜ OPEN, 11 pts |

## Work done

- [x] Branch created matching the Left-to-Solve revision name exactly,
      based on R1.H1 head `0be4834`.
- [x] Branch pruned to reduction-relevant files only (35 files; `main`
      keeps everything). Removed: logs, lab round notes, other branches'
      submission files, H2/H3-specific material.
- [x] README.md written (problem, exact Lean statements, theory, formulas).
- [ ] H2 proof adapted from this repo's odd-case closure
      (`h1_complete_jay.lean` assembly: BGK Padé track for large base/length,
      composite certificates for small bases, Ramanujan–Nagell / Runge
      boundary cases) into the single-file submission shape.
- [ ] Serialized Lean check of the submission file (one check at a time,
      orchestrator-run; minimal imports only).
- [ ] Submission to Left to Solve (needs Jason's explicit approval).

## Approach / next steps

1. Bridge lemma: H2 equation ⟺ `x²+x+1 = R_{2k+5}(y)`; map onto the
   hypotheses of the existing H1 closure theorems in `h1_complete_jay.lean`.
2. Resolve concatenation imports (`bgk4`, `hensel_split`, …) so the proof
   is a single self-contained file at the submission Lean pin.
3. Check, print axioms (standard three only), then submit.

## Risks / open questions

- Exact form of the proved H1 child is not linked on the site; confirm the
  reduction implication's hypothesis order before submitting H2.
- Single-file embedding size vs. submission lint limits.
- Lean/Mathlib pin drift between this repo and the submission environment.

## Log

- 2026-12-18: branch pruned + README/plan written by branch agent 3/20.
  No Lean check run (serialized-check rule); commit is local, not pushed.
