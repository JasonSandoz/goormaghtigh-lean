# Jay's abc-finiteness sketch for Goormaghtigh (received 2026-12-15 ~22:53 PST)

NOTE: equations rendered missing in several places in the original message (marked [MISSING] below).
The lab must reconstruct and verify every step; do not assume the missing formulas.

Claim: assuming OpenAI Family 383 explicit abc (c ≤ K_ε rad(abc)^{1+ε}), full finiteness
of Goormaghtigh across every exponent pair (n,m), with boundary cases solved completely.
Notation: (x^m−1)/(x−1) = (y^n−1)/(y−1), m > n, so x < y. [setup equation MISSING]

## Case 1: n ≥ 4 (all m > n) — finiteness via tighter abc
Coprime triple a + b = c with g = gcd(y^n(x−1), y−x, x^m(y−1)).
- Since (x^m−1)/(x−1) = (y^n−1)/(y−1) > y^{n−1}, x^m > (x−1)y^{n−1}, so [MISSING].
- a,b,c pairwise coprime, dividing y^n(x−1), (y−x)/g, x^m(y−1) respectively: [MISSING].
- Dividing cancels (x−1), (y−1), g: [MISSING ratio bound].
- Force x away from y: y ≥ 3, m−1 ≥ n, [MISSING: presumably x < 2^{1/n} y^{1−1/n}].
- rad(abc) < x²y³ < 2^{2/n} y^{5−2/n} < 2y⁵.
- ε = 1/40 (5ε = 1/8): [MISSING main inequality].
  - n = 4: y-exponent 1/4 − 1/8 = 1/8 > 0, bounds y (hence x < y, m via 2^{m−1} < 2y³).
  - n ≥ 5: exponent exceeds n − 4.125 ≥ 0.875, bounds n and y (y ≥ 3), hence x and m.

## Case 2: n = 3, m ≥ 6 — finiteness via completing the square
(x^m−1)/(x−1) = y²+y+1; multiply by 4(x−1), u = 2y+1: [MISSING: presumably
4x^m = (x−1)u² + (3x+1), cf. closing paragraph].
g = gcd((x−1)u², 3x+1); coprime abc triple [MISSING].
- Tight radical bound, only ONE power of u: [MISSING].
  2x(x−1)(3x+1) = 6x³−4x²−2x < 6x³; 2x(3x+1) ≤ 7x². C > A = (x−1)u²/g: [MISSING].
- m ≥ 6, x ≥ 2 ⇒ x^m ≥ 32x > 3x+1, so [MISSING lower bound on u].
- Apply explicit abc: [MISSING]. ε = 1/22; x-exponent (21m−115)/44;
  7·6^{1/22}/3^{21/44} < 5: [MISSING conclusion].
- m ≥ 6 ⇒ (21m−115)/44 ≥ 1/4, growing linearly in m; x ≥ 2 bounds x and m, hence y.

## Case 3: (n,m) = (3,5) — completely solved
x⁴+x³+x²+x+1 = y²+y+1 completes to (2y+1)² = 4x⁴+4x³+4x²+4x+1. [equation MISSING in msg,
reconstructed by main agent]
- (2x²+x)² = 4x⁴+4x³+x² < (2y+1)² for x ≥ 1.
- (2x²+x+1)² − (2y+1)² = x(x−2).
- x ≥ 3: strictly between consecutive squares, impossible. x = 2: 2y+1 = 11, y = 5 (solution 31).
MAIN AGENT VERIFIED this case by hand 2026-12-15: correct and elementary.

## Case 4: (n,m) = (3,4) — completely solved, zero solutions
x³+x²+x+1 = y²+y+1 ⟹ y²+y = x³+x²+x. [equation MISSING in msg, reconstructed]
- Weierstrass (a1,a2,a3,a4,a6) = (0,1,1,1,0), Δ = −19, globally minimal, conductor 19.
- #E(F5) = 3: (0,0), (0,4), ∞. Torsion injects into E(F5) ⇒ |tors| | 3; P=(0,0) order 3
  (tangent y=x meets E with multiplicity 3).
- Every conductor-19 curve has rank 0 (standard 3-descent).
- E(Q) = {∞, (0,0), (0,−1)}; zero solutions with x ≥ 2.

## Claimed status (assuming Family 383 abc)
| (3,4) | solved, 0 solutions | rank-0 conductor-19 elliptic curve |
| (3,5) | solved, only 31 | square-squeezing |
| n=3, m≥6 | finiteness | completed-square abc triple, ε=1/22 |
| n≥4, m>n | finiteness | tightened abc bound, ε=1/40 |

Remaining wall to full conjecture: size of K_{1/40}, K_{1/22}; needs sharper abc constant
or Beal cover-height method adapted to unpowered linear cofactors (x−1), (3x+1) in
4x^m = (x−1)u² + (3x+1).

## Main-agent notes for the lab
- Audit of openai/math lean/ clone (~/workspace/magic-squares/openai-math-lean):
  211,584 files in lean/OAI; exactly 5 files contain "sorry" (7 occurrences, none in
  NumberTheory); 6 "axiom" grep hits are ALL prose in comments — zero axiom declarations;
  Beal tree 655 files, 0 sorry; Nagell/Ljunggren: zero mentions in Lean (manuscript-only).
  Grep ≠ compilation proof; nobody here has built it.
- ABC subtree: 333 files, 36,242 lines, 2.1 MB; Main.lean imports Rational.ProbesGrouping,
  Rational.Reduction, FiniteObstruction. Dependency closure within OAI unknown — measure it.
  Checker: one file, Mathlib-only imports, restricted commands, no double-quote character,
  ~30 min / 7 GB. Vendoring question is central.
- Case 3 is formalizable NOW, no abc needed: genuine partial result (H1 sub-case m=5).
- Case 4 needs rank-0 for conductor-19 curve: Mathlib has elliptic-curve group law,
  no descent/rank machinery. Assess elementary alternatives (modular sieve? Chabauty?
  integral points via Catalan-type arguments?) honestly.
- Cases 1–2: reconstruct missing equations, verify every inequality, then assess what
  "formalize on top of Family 383 abc" could even mean under checker rules.
