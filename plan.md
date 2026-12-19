# Plan — Goormaghtigh.goormaghtigh_conjecture.R1.H3.R2.H1

## Status
- [ ] Not started / in progress / proved (circle one; currently: **not started**)
- Left-to-Solve: 11 pts, open. Parent: R1.H3.R2. Reduction credit: @i-kacba.

## Exact target
See README.md on this branch for the exact Lean statement to prove
(or disprove: prove its negation).

## Work done so far
Nothing leaf-specific. Shared exclusions: fencepost (lengths $n+t=2n-1$, i.e. $t=n-1$, impossible), gap-two ($d=2$, odd $x$, even lengths).

## Next steps (template — fill in as work happens)
1. Restate target in a scratch file with minimal imports only
   (never wholesale `import Mathlib`); check serialized, one Lean
   process at a time (orchestrator rule).
2. Normalization: order bases/lengths, record cross equation
   $(y-1)(x^m-1)=(x-1)(y^n-1)$ and size constraints.
3. Arithmetic filters: gcd/coprimality, primitive prime divisors
   (Zsigmondy), order arguments mod prime divisors, LTE where applicable.
4. Exclude infinite families first (fencepost lengths $m=2n-1$,
   gap-two bases), then bound remaining parameters
   (Baker/Ljunggren-type or abc-conditional routes must be labelled).
5. Finite remainder: explicit bounds + verified computation.
6. Assemble single-file submission shape; axioms only
   propext/Classical.choice/Quot.sound; credits in header
   (@JasonSandoz; Gemini (Google) Neon High theorem guidance where derived).

## Relevant files on this branch
- `lab/tree/R1.lean`
- `lab/tree/R1.H3.R1.lean`
- `submission/Goormaghtigh.goormaghtigh_conjecture.R1.H3.R2.lean`
- `submission/MANIFEST.md`
- `fencepost.lean`
- `gap2.lean`
- `gap2odd.lean`
- `jay-h3-fencepost-and-h2-filters.md`
- `README.md`, `plan.md` (this file)

## Blockers / dead ends
Desk notes (other agents, verify): conclusion unsatisfiable, equivalent to restricted no-solutions; open exponential Diophantine core.
