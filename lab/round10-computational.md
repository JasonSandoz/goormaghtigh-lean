# Round 10 — Computational Mathematician (hypothesis generation, never proof)

Notation: R_M(a) = R_N(b), a smaller/longer M, b larger/shorter N.
Solutions (2,5,5,3), (2,90,13,3). Lightweight Python only (seconds);
no Lean/builds. Script: /tmp/r10.py (ephemeral; key outputs reproduced here).

## 1. Banwait gate: PASS

arXiv:2604.09808 exists, matches roadmap. Full details in
`banwait-source-info.md` (same directory). Headlines: Barinder S. Banwait,
v1 2026-04-10, v2 2026-06-01; x²+7=2ⁿ solutions exactly
(n,x) ∈ {(3,±1),(4,±3),(5,±5),(7,±11),(15,±181)}; ~1,811 LOC
Helpers.lean (506) + Basic.lean (1,305); `QuadraticAlgebra ℤ (-2) 1`
Euclidean domain + 7-adic uniqueness; sorry-free claimed (not re-built);
Lean v4.30.0 / Mathlib fa08db7d; code Apache-2.0 at
github.com/BarinderBanwait/ramanujan_nagell; paper under arXiv
non-exclusive license. Caveat: paper Table 1 misprints `Helper.lean`;
repo file is `Helpers.lean`.

## 2a. a = s²+1 in H2 (N=3, M=2k even): identity + gap confirmed

Reconstruction: R_{2k}(a) = b²+b+1 ⇔ 4a^{2k} − (a−1)u² = 3a+1 with
u = 2b+1. If a−1 = s²: (2a^k − su)(2a^k + su) = 3s²+4.
Both factors positive integers (second obviously, product > 0), so
2a^k + su ≤ 3s²+4. But a = s²+1, k ≥ 2 gives 2a^k ≥ 2(s²+1)², and
2(s²+1)² − (3s²+4) = 2s⁴ + s² − 2 ≥ 1 for s ≥ 1 — contradiction even
dropping su > 0. Roadmap's gap formula is exact.

Numeric check (s=1..6, k=2..4, several b): factorization identity holds
exactly in all cases; gap 2a^k − (3s²+4) at k=2 equals 2s⁴+s²−2
(s=1: 1, s=2: 34, s=3: 169, s=4: 526, s=5: 1273, s=6: 2626), growing in k.
Tightest case s=1 (a=2), k=2 (M=4): gap exactly 1 before adding su.
Hypothesis status: this is a complete elementary argument on paper;
computation only confirms the algebra/gap. Subsumption on main still to check.

## 2b. BGK linear form, d=2 sanity (elementary reconstruction only)

For H1 (N=3, M=2k+1 odd), the equation 4a^{2k+1} − (a−1)u² = 3a+1
(u=2b+1) rearranges to Λ := P − αQ with P = 2a^k, Q = 2b+1,
α = √((a−1)/a), and Λ(P+αQ) = (3a+1)/a exactly at a solution, so
|Λ| ≈ (3a+1)/(2a·P) = O(1/b). This matches the roadmap's shape
Λ = P − ((a−1)/a)^{1/d} Q at d=2. **Caveat:** BGK's actual P, Q are
Padé approximant polynomials, not these elementary P, Q; I could not
reconstruct their exact P, Q from the roadmap alone, so this is a
magnitude sanity check of the linear-form shape, not of BGK's constants.

At the two solutions:
- (a,b,M)=(2,5,5): P=8, Q=11, Λ = 8 − 11/√2 ≈ 0.2218, |Λ|·b ≈ 1.11.
- (a,b,M)=(2,90,13): P=128, Q=181, Λ ≈ 0.01367, |Λ|·b ≈ 1.23.
Λ > 0 and |Λ|·b = O(1) as predicted; product Λ(P+αQ) = 3.5 = (3a+1)/a exact.

Near misses (b = nearest integer to √R_M(a), a=2..6, M=5,7,9, not
solutions): |Λ| stays O(1) (0.04–0.85), so |Λ|·b grows roughly like b
(e.g. a=5,M=9: |Λ|·b ≈ 339; a=6,M=9: ≈ 511), versus O(1) at solutions.
The form discriminates solutions from near misses by a factor ~b —
consistent with a Padé lower bound |Λ| ≫ b^{−c} with c<1 being the
engine. One near miss is unusually small: a=4,M=5,b=18 (residual
b²+b+1−R_5(4)=2), Λ≈−0.043, |Λ|·b≈0.77 — smaller than at the true
solutions; a warning that constants, not just exponents, will matter
for small a. (a=4 is s²+1-adjacent? No: a−1=3. R_5(4)=341, 18²+18+1=343.)

## 2c. a ∈ 3..39: D_a and local obstructions (hypothesis only)

D_a = −(a−1)(3a+1), squarefree kernel of ℚ(√D_a):
a=3:−5, 4:−39, 5:−1, 6:−95, 7:−33, 8:−7, 9:−14, 10:−31, 11:−85,
12:−407, 13:−30, 14:−559, 15:−161, 16:−15, 17:−13, 18:−935, 19:−29,
20:−1159, 21:−5, 22:−1407, 23:−385, 24:−1679, 25:−114, 26:−79,
27:−533, 28:−255, 29:−154, 30:−2639, 31:−705, 32:−3007, 33:−2,
34:−3399, 35:−901, 36:−3815, 37:−7, 38:−4255, 39:−1121.
(|D_a| ≤ 4484. Kernels −1,−2,−5,−7,−13,−14,−15,−30,−33,−39 are the
small/class-number-friendly ones; a=8 and a=37 give kernel −7, same
field as Banwait — a=37 is s²+1, a=8 is not. a=5 gives ℚ(i), a=33 ℚ(√−2).)

Local residue scan: primes p ≤ 17, M ranging over a full period
2p(p−1) in each parity class, asking whether R_M(a) ≡ b²+b+1 (mod p)
is attainable for some b, M in class.
- **H1 (M odd): no a ∈ 3..39 eliminated by any p ≤ 17.** As expected.
- **H2 (M even): many eliminated.** All odd a die mod 2 (R_M(a) even,
  b²+b+1 odd — trivial parity). Even a eliminated: 4,8,14,18,24,28,34,38
  (mod 5), 10,18,32 (mod 11), 16,28 (mod 17). Survivors in 3..39:
  **a ∈ {6, 12, 20, 22, 26, 30, 36}**, and 26 = 5²+1 is killed by §2a,
  leaving {6,12,20,22,30,36} untouched by p≤17 congruence + s²+1.
  (Periodicity makes each elimination an elementary finite check in
  principle, but per lab discipline this is reported as computation-found
  hypothesis until someone writes the argument; e.g. a≡−1 mod 5, M even
  ⇒ R_M(a)≡0 mod 5, but b²+b+1 ≢ 0 mod 5.)
- Mod (a−1) thinning: b²+b+1 ≡ M (mod a−1) restricts M residues, e.g.
  a=7: M≡1,3 mod 6 only; a=9: M odd only (already parity); a=13:
  M≡1,3,7,9 mod 12. Thinning only, kills no a outright.

Adversarial note: congruence survivors {6,12,20,22,30,36} in H2 are
exactly where the roadmap says congruence has 0% ceiling — consistent.
No new local obstruction beyond small primes was looked for (CPU discipline).
