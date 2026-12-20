# Audit: user theorem 2 — Jacobi(8t−3, y−1) = +1 (Branch A)

Date: 2026-12-19. Scope: audit only, no Lean/CAS run, no other file edited.
Claim as supplied: from X²+3 = 4R_{2t}(y) ≡ 8t (mod y−1), every Branch A
solution satisfies X² ≡ 8t−3 (mod y−1), so Jacobi(8t−3, y−1) = +1 whenever
gcd(y−1, 8t−3) = 1; "3-line Lean lemma"; cuts t=17: 18/36 (50.0%),
t=18: 23/46 (50.0%, reduces to (47/(y−1)) = +1), t=19: 21/49 (42.9%).

## Verdict

**Statement TRUE as stated (with the gcd hypothesis load-bearing).
Cut counts: t=18 reproduced exactly; t=17 and t=19 denominators not
reproduced — the intrinsic density is exactly 1/2 of coprime Branch A
classes at every t audited, so 18/36 has the right percentage with an
unstated denominator and 21/49 (42.9%) is not the intrinsic density.
Utility: genuine sieve thinning, not a closure mechanism.**

## Proof check

Notation pin: X = 2x+1 (desk x), so X² = 4(x²+x+1) − 3 = 4R_{2t}(y) − 3,
i.e. X² + 3 = 4R_{2t}(y). Modulo y−1, y ≡ 1, so
R_{2t}(y) = Σ_{i<2t} y^i ≡ 2t, giving X² ≡ 8t − 3 (mod y−1). Correct;
no Branch A hypothesis is even needed for the congruence — it holds for
any desk solution with y > 1. Branch A (y ≡ 0 mod 12) supplies what the
Jacobi symbol needs: y−1 odd, positive (y ≥ 12), y−1 ≡ 11 (mod 12).

Jacobi step: if gcd(8t−3, y−1) = 1, then 8t−3 is a square mod (y−1)
(witness X) coprime to the modulus, hence every Legendre factor in
Jacobi(8t−3, y−1) is +1 (a prime dividing both X and y−1 would divide
8t−3, excluded). So the symbol is +1. Correct.

Gcd caveat (must stay in any quoted form): if gcd > 1 the symbol is 0
and the statement gives no information; those classes survive the sieve.
This case is a priori possible (p | y−1 and p | 8t−3 forces p | X, no
contradiction). Fraction of Branch A classes excluded this way is small
at the named t (see table: t=17 keeps 25/133 classes untouched by the
gcd condition, t=18 1/47, t=19 1/149).

t=18 reduction check: 8t−3 = 141 = 3·47. y−1 ≡ 11 (mod 12), so
(3/(y−1)) = +1 (reciprocity: −((y−1)/3) = −(2/3) = +1), hence
Jacobi(141, y−1) = (47/(y−1)) and the claim reduces to (47/(y−1)) = +1
when gcd(y−1,141)=1. Correct as supplied. (Equivalently
−((y−1)/47) = +1 since both 47 and y−1 are ≡ 3 mod 4.)

## Cut counts recomputed (Python, exact Jacobi, period lcm(12, 4(8t−3)))

Branch A classes y ≡ 0 (mod 12), one full period; "coprime" =
gcd(y−1, 8t−3) = 1; cut = symbol −1.

| t | 8t−3 | classes/period | coprime | +1 | −1 (cut) | cut/all |
|---|---|---|---|---|---|---|
| 6 | 45 | 15 | 12 | 6 | 6 | 40.0% |
| 9 | 69 | 23 | 22 | 11 | 11 | 47.8% |
| 10 | 77 | 77 | 60 | 30 | 30 | 39.0% |
| 11 | 85 | 85 | 64 | 32 | 32 | 37.6% |
| 12 | 93 | 31 | 30 | 15 | 15 | 48.4% |
| 14 | 109 | 109 | 108 | 54 | 54 | 49.5% |
| 15 | 117 | 39 | 36 | 18 | 18 | 46.2% |
| 16 | 125 | 125 | 100 | 50 | 50 | 40.0% |
| 17 | 133 | 133 | 108 | 54 | 54 | 40.6% |
| 18 | 141 | 47 | 46 | 23 | 23 | 48.9% |
| 19 | 149 | 149 | 148 | 74 | 74 | 49.7% |

Findings:
- Among coprime classes the cut is **exactly 1/2 at every t** (the
  character n ↦ Jacobi(8t−3, n) is nontrivial on the Branch A
  progression in all cases, including t=6 where 45 = 9·5 and t=16 where
  125 = 5³). So the filter is not special to t ∈ {17,18,19} in strength;
  its value there is contextual (those curves lack q ≡ 2 (mod 3) cuts),
  not intrinsic.
- t=18 claimed 23/46: reproduced exactly (coprime classes per period).
- t=17 claimed 18/36: percentage right, denominator is not the period
  class count (108 coprime, 54 cut) — presumably classes surviving some
  prior sieve in an unstated modulus. Needs the denominator's provenance
  before quoting.
- t=19 claimed 21/49 = 42.9%: **not reproduced**; intrinsic is
  74/148 = 50.0% of coprime, 74/149 = 49.7% of all classes. 42.9%
  presumably measures interaction with a prior sieve (classes already
  thinned), which would make it a conditional, not intrinsic, cut.
  Do not quote 42.9% as the filter's strength.

## Lean feasibility

Mathlib has the Jacobi symbol: `jacobiSym a b`
(`Mathlib/NumberTheory/LegendreSymbol/JacobiSymbol.lean`, import only
that module). Proof route, ~10 lines rather than 3:
1. Congruence X² ≡ 8t−3 [ZMOD (y−1)] from the desk equation
   (R_{2t}(y) ≡ 2t mod (y−1) via y ≡ 1; finite geometric sum).
2. `jacobiSym.mod_left'` to replace 8t−3 by X² modulo y−1.
3. `jacobiSym.sq_one'` : J(a² | b) = 1 given `a.gcd b = 1` — needs
   gcd(X, y−1) = 1, derived from gcd(8t−3, y−1) = 1 and the congruence.
No reciprocity needed for the lemma itself; reciprocity
(`jacobiSym.quadratic_reciprocity*`) is only needed to turn it into
explicit residue classes mod 133 / 47 / 149 for a sieve consumer.
Note `ZMod.nonsquare_of_jacobiSym_eq_neg_one` is the contrapositive
packaging if a consumer wants "symbol −1 ⇒ no solution" directly.

## Utility / routing

- Sieve thinning only: halves surviving coprime residue classes. It does
  not interact with Selmer/Coleman closure and cannot close t=17/18/19
  alone (no height bound at t=18, sweep infeasible at t=17/19).
- Real consumers: MW-sieve class lists, finite sweeps where they exist,
  and as a cheap pre-filter in any future residue-class enumeration.
  Worth formalising once, parametrically in t, alongside the existing
  leaf Jacobi filters (`jacobi205.lean` etc.), not per-t.
- Quote form: "Jacobi(8t−3, y−1) = +1 or gcd(y−1, 8t−3) > 1; cuts
  exactly half the coprime Branch A classes" — with t=17/t=19 supplied
  fractions either re-derived with stated denominators or dropped.

## Friction footer

- Trouble: supplied cut fractions mixed intrinsic density (t=18,
  reproduced) with unstated-denominator/conditional counts (t=17 18/36,
  t=19 21/49); 42.9% at t=19 contradicts the exact 1/2 character
  density and would mislead sieve budgeting if quoted.
- Rule: every sieve-cut claim states its class universe (modulus,
  prior filters applied, coprime restriction) and is recomputed over
  one full period before entering STATUS/plan; intrinsic density and
  conditional-on-prior-sieve cut are reported as separate numbers.
- Also: "3-line Lean lemma" underestimates by ~3× (congruence +
  gcd transfer + mod_left'/sq_one'); estimate Lean lemmas by named
  Mathlib lemmas required, not by math-proof length.
