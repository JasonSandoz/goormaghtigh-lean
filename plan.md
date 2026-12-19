# Plan — R1.H1.R1.H2

Template plan. Fill in each section as work is done; untouched branches keep
the template.

## Target

`∀ x y k : ℕ, 2 ≤ y → y < x → (x²+x+1)(y-1)+1 = y^(2k+5) → x = 5 ∨ x = 90`
(open, 11 pts; solutions (5,2,0), (90,2,4)).

## Status

- [ ] Statement formalized exactly as on Left to Solve (module/stub checked)
- [ ] Relevant files pruned to this branch; README written
- [ ] Proof complete, kernel-checked, standard axioms only
- [ ] Submitted (needs Jason approval)

## Known / inherited

- Parent H1 (odd length) and sibling R1.H1.R1.H1 proved upstream (@Oceanswave).
- Repo H1 work on the R1.H1 branch (base 0be4834) may contain reusable
  odd-length machinery — audit before rewriting.
- Both known solutions have y = 2.

## Attack ideas

1. Split y = 2 vs y ≥ 3.
   - y = 2: (2x+1)² + 7 = 2^(2k+7), Ramanujan–Nagell/Lebesgue–Nagell type;
     factor in Z[√-7] or use known elementary descent for x²+x+2 = 2^n.
   - y ≥ 3: primitive prime divisor (Zsigmondy) of y^(2k+5) − 1 dividing
     x²+x+1, hence ≡ 1 mod 6 and ≡ 1 mod (2k+5); size bounds vs x.
2. Eisenstein-integer factorization of x²+x+1 = Norm(x − ω); gcd arguments
   between the factors coming from (y^n−1)/(y−1).
3. Modulo sieves: y mod small primes, x mod y (x²+x+1 ≡ 1 mod y forces
   constraints after clearing denominators), quadratic reciprocity for
   −3 being a residue mod prime divisors.
4. Perfect-power / Catalan: if y is a perfect power, Mihăilescu-type gaps.
5. Lower bounds for linear forms in logarithms (Baker) as a finiteness
   backstop; effective bounds likely too large for Lean, prefer elementary.
6. Small-case computation: bounded search for small y, k to confirm no
   extra solutions and calibrate which congruence classes survive.

## Files

- (list kept files and why each is relevant)

## Checks

- Serialized Lean checks only (orchestrator); minimal imports, never
  wholesale `import Mathlib`.

## Log

- 2026-12-18: branch created matching Left to Solve tree; README + this
  plan drafted. Prune/commit pending.
