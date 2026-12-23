# lane130b — genuine moonshots 272–276: all five KILLED at pre-registered gates

**Verdict first: closes=0, delta_paid=t9 only, Coleman
promotions=0, judgement ~86%/~60% unchanged. H2 OPEN.**
C19 span 5/6, gap c5+c6=1 unchanged; no sixth generator,
no annihilator row, no delta payment. All five mechanisms
below were tested exactly (`drafts/lane130b_moonshots272_276.py`,
log `drafts/lane130b_moonshots272_276.log`, EXIT:0, ~27s)
and killed. Territory elimination only — not progress
toward closure. No commit, no Lean, caps frozen. Only
owned files `drafts/lane130b_moonshots272_276.{py,md,log}`.

Curve C_t: X²=f_t(y)=1+4(y+…+y^{2t−1}), genus g=t−1.
Frobenius charpolys via PARI `hyperellcharpoly` (pinned
sage-env gp, parisize 64MB), every one verified in-script:
degree/reciprocal symmetry, f separable mod p (own Euclid),
a_p vs direct Legendre point count; C19 p=5 also #C(F₂₅)=35
vs Newton power sum (own F₂₅ arithmetic), #J₁₉(F₅)=6069079169472.

Novelty: grepped moonshots/theories for Weil descent,
elliptic Chabauty, real/complex multiplication of J_t,
unit-root/slope filtration, ordinary-prime Coleman,
symmetric-power Chabauty — 0 hits each. Nearest neighbours:
261 (charpoly ℤ-factorisation / Q-isogeny factors — 272 is
quadratic-field factorisation, strictly stronger screen),
252 (automorphisms/quotient/Prym), 257 (Serre–Tate at
ordinary primes — 274 is Coleman disk bound there),
249 (mod-ℓ 1-dim quotient — 275 is full factor type),
265 (fake Selmer, untouched).

## 272 — Quadratic RM/CM + Weil-descent factor screen: KILLED (tested d)

Mechanism: Q-rational endomorphisms containing Q(√d)
commute with Frobenius, forcing charpoly at a good prime
to factor over Q(√d) as a conjugate pair (degrees g+g).
Eisenstein d=−3 motivated by x²+x+1 norm form.
Test p=5, PARI `nffactor`, sympy independent recheck
(t19, d=−3), synthetic norm polynomial splits as control:
**irreducible over Q(√d) for every tested d** —
t19 d∈{−5,−3,−1,2,3,5} degree [36]; t17 d∈{−3,5} [32];
t18 d∈{−3,5} [34]. Ceiling: excludes Q-rational RM/CM by
those quadratic fields only; endomorphisms defined over
larger fields, higher-degree RM, and elliptic factors over
Q(√d) at inert/ramified p are not excluded by this test.

## 273 — Frobenius Newton slopes / unit-root Coleman: KILLED

Mechanism: unit-root subspace (dim = p-rank) could supply
a clean Coleman annihilator space if p-rank ≥12 (=g−6)
with a slope gap at 1/2. Exact slopes from charpoly
Newton polygons; p-rank independently recomputed via
Hasse–Witt stable rank (own code), exact match:
C19 p=5 slopes {0¹², (1/2)¹², 1¹²} p-rank 12;
p=7 {0¹¹,(1/3)³,(1/2)⁸,(2/3)³,1¹¹} p-rank 11;
p=11 {0¹⁴,(1/2)⁸,1¹⁴} p-rank 14.
t17 p5 {0¹¹,(1/2)¹⁰,1¹¹}, t18 p5 {0⁹,(1/4)⁴,(1/2)⁸,(3/4)⁴,1⁹}.
Slope-1/2 mass at every Coleman prime (12/8/8 at p=5/7/11)
⇒ no clean unit-root annihilator subspace. KILLED.
Correction: lane129_257 quoted C19 p=7 p-rank 12; that is
rank(A), stable rank/slope-0 count is **11** (verified two
independent ways here). Do not quote 12 for p=7.

## 274 — Ordinary-prime Coleman bound (p=31,37): KILLED standalone

Mechanism: J₁₉ ordinary at p=31,37,101 (257), so Coleman
there avoids the p=3 α₀/SNF obstruction shape.
Exact counts (brute double-loop recheck p=31; coeff-5
mutation count 38≠37 discriminates): #C₁₉(F₃₁)=37,
#C₁₉(F₃₇)=40, #C₁₉(F₁₀₁)=117. Coleman bound with r≥5
(known span): 66 / 69 / 146 ≫ 3 known points. KILLED as
standalone. Ceiling: says nothing about p=31 as a
promotion/saturation prime for annihilator rows — that
needs log-lattice data not computed here; do not quote
274 against that use.

## 275 — Mod-ℓ Galois-image factor-type screen (ℓ=3,5): KILLED

Mechanism: small mod-ℓ image / ℓ-descent would show small
charpoly factor degrees mod ℓ (p≠ℓ). Exact factor degrees
(sympy GF, degree sums asserted, split-polynomial control):
mod3: p5 [18,12,4,1,1], p7 [16,16,4], p11 [12,12,4,4,4],
p13 [15,15,4,2]; mod5: p7 [14,6,6,3,3,2,1,1],
p11 [12,12,3,3,2,2,2], p13 [20,3,3,3,3,1,1,1,1].
Max degree ≥12 at every tested p ⇒ image not small.
KILLED as a small-image/descent screen. Ceiling: heuristic
screen only — not a proof of full GSp₃₆(F_ℓ) image.

## 276 — Symmetric-power Chabauty Sym⁵/Sym⁶ C19: KILLED

Mechanism: Chabauty on Sym^r C (r=5 known rank, r=6 rank
bound), residue disks = #Sym^r(Fp) from zeta series
L(T)/((1−T)(1−pT)); s₁=#C(Fp) and s₂=(#C(Fp)²+#C(Fp²))/2
asserted independently, t7 calibration slice included.
Exact: p=3 #Sym^r r=0..6 = [1,4,13,36,105,320,965];
p=5 [1,7,42,234,1204,6152,30990]. Sym⁵ disks 320 (p=3)
and 6152 (p=5) exceed the pre-registered ≤100 feasibility
gate. KILLED at gate. Salvage: exact disk counts; p=3
Sym⁵=320 is the smallest disk count if anyone re-prices
disk-by-disk work with a real annihilator in hand.

```
RESULT lane130b_moonshots272_276 m272=KILLED_tested_d m273=KILLED m274=KILLED_standalone m275=KILLED m276=KILLED closes=0 delta_paid=t9_only promotions=0 span_C19=5/6 EXIT:0
```

## Friction

- PARI `hyperellcharpoly` at C19 p=31 overflows default
  stack (8MB); parisize 64MB fixes it but p=31 charpoly
  still took ~34s in scratch — excluded from script
  (274 needs only point counts there). Rule: charpoly
  calls at genus 18 keep p≤13 unless parisize raised and
  time budgeted.
- GP one-line `default(parisize,...); f=...; for(...)`
  silently produced no output; newline after `default`
  required. Also `factor(P,K)` unimplemented for general
  P over nf — use `nffactor(K,P)` with nfinit variable
  ≠ charpoly variable (priority error otherwise).
- First reciprocal-symmetry check had the formula inverted
  (c_i = p^{g−i}c_{2g−i}, not the reverse) and synthetic
  mod-3 split control used x²+1, irreducible mod 3.
  Both caught by the checks themselves; rule: calibration
  controls must be verified, not assumed.
- 257's p=7 p-rank=12 is rank(A), not stable rank (11).
  Rule: quote p-rank only from stable rank / slope-0
  multiplicity, never rank(A) alone.
