# Jay's roadmap (received 2026-12-16 ~10:23 PST) — notation fixed

NOTATION (entire roadmap, avoid orientation flips):
R_M(a) = R_N(b), a = smaller base (longer length M), b = larger base
(shorter length N). Solutions: (a,b,M,N) = (2,5,5,3) and (2,90,13,3).
[Desk/tree letters differ — translate explicitly in every brief.]
Equations partially missing in rendering — reconstruct and verify.

Context: runge2 chips H1 vertically (one odd M at a time); congruence
thinning 0% ceiling on H2; Le/Bugeaud–Shorey dead-ends at BHV.

## 1. BGK 2020 Padé (highest ROI)
Bennett–Gherga–Kreso, TAMS 2020, open access PDF:
personal.math.ubc.ca/~bennett/BeGhKr-TAMS-2020.pdf [verify].
d = gcd(M−1, N−1) ≥ 2, M−1 = d·m₀, N−1 = d·n₀. Expansion of
(1 − b⁻¹)^{−1/d} gives integer linear form Λ = P − ((a−1)/a)^{1/d}·Q
small in b; Beukers off-diagonal Padé to (1+z)^{1/d} at z = −1/a.
Theorem 1 unconditional [DISPLAY MISSING], zero BHV/Baker, zero M-dependence.
- H1 (N=3, M odd ⇒ d=2): Prop 2.1 ⇒ 2 ≤ a ≤ 39 across ALL odd M ≥ 5.
  Formalizing Padé half kills a ≥ 40 in H1, leaves 38 fixed-base equations
  [DISPLAY MISSING: presumably R_M(a) = b²+b+1 per a].
- H3: same module for gcd(M−1,N−1) ≥ 2 slice (all odd–odd pairs;
  N=4, M≡1 mod 3; ratio families M−1=3(N−1) where k=3 fencepost failed).
- Lean shortcut: Padé polynomials explicit finite binomial sums,
  determinant pure algebraic identity, remainder 1D real integral on [0,1]
  (intervalIntegral or positive power-series bounds). No contour integrals.

## 2. Banwait 2026 Ramanujan–Nagell port (a = 2)
a=2, N=3: 2^M − 1 = b²+b+1 ⇔ [DISPLAY MISSING] Ramanujan–Nagell,
both parities of M.
- Banwait, complete sorry-free Lean4+Mathlib RN formalization 2026,
  arXiv:2604.09808 [verify existence/statement], Helpers.lean + Basic.lean,
  QuadraticAlgebra ℤ (−2) 1 Euclidean domain + 7-adic LTE.
- Port discharges a=2 across H1+H2 (M=5→31, M=13→8191).
  NOTE: H1 a=2 already proved on main (R1.H1.R2.H1, 484 lines) — port
  value = H2 a=2 + template, duplication-check first.
- Template for a ∈ {3..39}: Q(√(−(a−1)(3a+1))) small class number,
  local obstructions, Skolem p-adic / Strassmann vs Baker.

## 3. H2 non-congruence moves (N=3, M=2k even)
deg R_{2k}(a) odd kills Runge; gcd(2k−1,2)=1 kills BGK.
- a = s²+1 impossible in H2 (quick gate, ~10 lines): rewrite [MISSING];
  a−1=s² ⇒ LHS factors over ℤ [MISSING]; both factors positive ⇒
  2a^k + s(2b+1) ≤ 3s²+4, but k≥2, s≥1 gives [MISSING] gap 2s⁴+s²−2 ≥ 1.
  Check main subsumption; if new, 5-line nlinarith, all even M ≥ 4.
- Non-square D = a−1 Pell-power recurrences: X² − DY² = 3D+4, X = 2a^k
  in finite union of u_r = αε^r + ᾱε̄^r in Q(√D). Richaud–Degert bases
  (a−1 = s²±1, s²±2, s²±2s, explicit ε): p-adic valuation growth vs
  u_r = 2(D+1)^k. Parametric-family attack.
- (N,M)=(3,6) genus-2 hyperelliptic [DISPLAY MISSING]: Chabauty–Coleman /
  elliptic Chabauty certificate. Long-term, not a sprint.

## 4. Moonshot (exploratory, zero Lean budget)
No unconditional finiteness known for gcd(M−1,N−1)=1 core (all H2,
hardest H3) without abc. OpenAI Beal cover-height method adapted to
Goormaghtigh shape a^M(b−1) − b^N(a−1) = b − a, or 4a^M − (a−1)u² = 3a+1:
coupled linear-polynomial cofactors vs arbitrary squarefree. Pure-math
probe only until a bound beats generic abc tower.

## Sprint order (after 3-PR submission clears)
1. BGK Padé engine (a ≤ 39 H1; gcd ≥ 2 H3 slice).
2. Banwait RN port (a=2; template for 3..39).
3. a=s²+1 check + Richaud–Degert Pell probe.
4. Coupled-cofactor height exploration (no Lean).
