# H1 final-three audit — a ∈ {3,4,7}, non-principality certificates, execution cost

Zero Lean checks. Python/paper only. Context: BGK excludes a ≥ 38–40;
q-adic argument kills prime powers a ∉ {3,4,7} and aligned composite
pattern; class-group Rules A/B kill composite bases in [6,52]
(`jay-three-claims-audit.md`). H1: R_M(a) = b²+b+1, M = 2k+1 odd,
k ≥ 2 (M ≥ 5; Runge already gives M ≥ 15), equation
(a−1)u² + (3a+1) = 4a^M, u = 2b+1.
Notation: d = a−1, θ = √(−d(3a+1)), γ₁ = (d+θ)/2,
ᾱ = (a+1−θ)/2, c_k = 2[θ](γ₁ᾱ^k) ∈ ℤ, c₀ = c₁ = 1,
c_{k+2} = (a+1)c_{k+1} − a²c_k.

## 1. Universal matrix lemma: SOUND (one notational repair)

Rename the matrix B (Jay's M collides with the H1 length).
Claim: p prime, e ≥ 2, B = I + p^eA, A ∈ M₂(ℤ), n = p^k·m, p ∤ m,
n ≥ 1. Then (B^n − I)v ≡ p^{e+k}m(Av) (mod p^{e+k+1}) for v ∈ ℤ².

Proof audit: B^n − I = Σ_{j≥1} C(n,j)p^{ej}A^j. The j=1 term is
exactly p^{e+k}mA. For j ≥ 2 write j = p^s·t, p ∤ t. From
j·C(n,j) = n·C(n−1,j−1):
  t·C(n,j)·p^{ej} = p^k·m·C(n−1,j−1)·p^{ej−s}.
s ≤ j−1 (since p^s ≤ j, p ≥ 2), so ej − s ≥ (e−1)j + 1 ≥ e+1
for e ≥ 2, j ≥ 2. Hence RHS is divisible by p^{e+k+1}; gcd(t,p)=1
and Euclid give p^{e+k+1} | C(n,j)p^{ej}. ∎
Remarks: primality is more than needed (any integer p > 1 works);
the identity as Jay wrote it is correct but only after noting both
sides are integers (ej − s ≥ 0). Corollary: if p ∤ (Av)₂ then
(B^n v)₂ ≠ v₂ for all n ≥ 1, since the difference has exact
p-adic valuation e+k. ✓ No gaps.

Application mechanism (must be made explicit in Lean): choose an
integral basis in which the second coordinate of γ₁ᾱ^k is exactly
c_k (true for {1,√−5}, {1,ω}, {1,√−33} below, since θ = 2√−5,
√−39, 2√−33 respectively). β = ᾱ^r = 1 + p^eδ, δ ∈ O_K, B =
multiplication-by-β matrix = I + p^eA with A = mult-by-δ, integral.
v₀ = coords(γ₁), v₁ = coords(γ₁ᾱ). Then (B^n v₀)₂ = c_{rn},
(B^n v₁)₂ = c_{rn+1}, and (Av₀)₂ = (c_r − 1)/p^e =: a₁,
(Av₁)₂ = (c_{r+1} − 1)/p^e =: b₁. Lemma: c_{rn} ≠ 1 and
c_{rn+1} ≠ 1 for n ≥ 1 whenever p ∤ a₁, p ∤ b₁. ✓

## 2. Table a = 3, 4, 7: ALL VALUES VERIFIED EXACTLY

Recomputed in exact rational arithmetic (ᾱ, β, c_k, congruences):

a=3: K=ℚ(√−5), O_K=ℤ[√−5] (disc −20), γ₁=1+√−5, ᾱ=2−√−5.
  c = 1,1,−5,−29,−71,−23,547,…; c mod 8 period (1,1,3,3).
  c_k = −1 impossible; c_k = 1 ⇒ k ≡ 0,1 (mod 4); k ≥ 2 ⇒ k ≥ 4.
  β = ᾱ⁴ = −79+8√−5 = 1+2³(−10+√−5) ✓ (p=2,e=3).
  a₁ = (c₄−1)/8 = −9 (odd ✓), b₁ = (c₅−1)/8 = −3 (odd ✓).

a=4: K=ℚ(√−39), O_K=ℤ[ω], ω=(1+√−39)/2 (disc −39), γ₁=1+ω,
  ᾱ=(5−√−39)/2 = 3−ω.
  c = 1,1,−11,−71,−179,241,…; c mod 9 period (1,1,7).
  c_k = −1 impossible; c_k = 1 ⇒ k ≡ 0,1 (mod 3); k ≥ 2 ⇒ k ≥ 3.
  β = ᾱ³ = −53−9ω = 1+3²(−6−ω) ✓ (p=3,e=2).
  a₁ = (c₃−1)/9 = −8 (3∤ ✓), b₁ = (c₄−1)/9 = −20 (3∤ ✓).

a=7: K=ℚ(√−33), O_K=ℤ[√−33] (disc −132), γ₁=3+√−33, ᾱ=4−√−33.
  c = 1,1,−41,−377,−1007,10417,…; c mod 9 period (1,1,4),
  c mod 8 period (1,1,−1,−1).
  c_k = −1 impossible mod 9; c_k = 1 ⇒ k ≡ 0,1 (mod 4); k ≥ 2 ⇒ k ≥ 4.
  β = ᾱ⁴ = −1823+272√−33 = 1+2⁴(−114+17√−33) ✓ (p=2,e=4).
  a₁ = (c₄−1)/16 = −63 (odd ✓), b₁ = (c₅−1)/16 = 651 (odd ✓).

Units: K = ℚ(√−5), ℚ(√−39), ℚ(√−33) — none is ℚ(i) or ℚ(√−3),
so O_K^× = {±1} ✓.

Forcing c_k = ±1: this is the aligned prime-power argument of the
previous audit (a = 3,7 prime, a = 4 = 2²; p|a splits in K since
disc ≡ 1 mod p, resp. −39 ≡ 1 mod 8; orientation aligned after
conjugation; ratio a unit ±1; θ-coefficient gives c_k = ±1).
Jay's phrase "every prime dividing d ramifies, so the ideal
factorization forces c_k = ±1" is true about ramification
(d = 2,3,6; disc divisible by 2, resp. 3, resp. 2·3) but is NOT
the mechanism — ramification of d-primes is already used in the
𝔤₁ separation for all a. The load-bearing inputs are: prime-power
a (single orientation), units {±1}. No gap, but the Lean file
should cite the aligned-pattern lemma, not ramification.

Verdict §2: a ∈ {3,4,7} dead for all k ≥ 2 (M ≥ 5), unconditionally,
modulo the shared ideal-factorization bridge. Combined residue
for H1 is EMPTY on paper. BS/BHV leaf droppable entirely.

## 3. Non-principality lemma: SOUND, with primitivity/disc caveats

Lemma: K=ℚ(√D), D<0 squarefree, 𝔍 ⊂ O_K primitive
(n ∈ 𝔍 ∩ ℤ ⇒ N(𝔍) | n), 1 < N(𝔍) < |D|/4 (or < |D| if
D ≢ 1 mod 4). Then 𝔍 non-principal.
Proof audit: 𝔍=(α), α=(x+y√D)/2, x²+|D|y²=4N(𝔍)<|D| ⇒ y=0
(in the D≢1 mod 4 case y is even, so y≠0 gives ≥4|D|>4N(𝔍)).
α ∈ O_K ∩ ℚ = ℤ; primitivity N(𝔍)|α; N(α)=α²=N(𝔍) forces
N(𝔍)=1, contradiction. ✓
Caveats for Lean: (i) primitivity is a real hypothesis — e.g.
(2) ⊂ ℤ[i] has norm 4 but 2 ∈ (2), 4∤2; certificates must prove
𝔍 ∩ ℤ = N(𝔍)ℤ (HNF basis makes this a finite check).
(ii) Reduced-ideal bound uses field discriminant, not D:
N(𝔍) ≤ √(|disc_K|/3); disc_K = D if D≡1 mod 4 else 4D.
Both cases give N(𝔍) below the lemma threshold for |D| ≥ 6
(D≡1 mod 4: √(|D|/3)<|D|/4 ⇔ |D|>16/3; else 2√(|D|/3)<|D|
⇔ |D|>4/3). Jay's claim survives with disc_K bookkeeping.
(iii) A reduced principal ideal has norm 1, so reduced +
norm > 1 + primitive ⇒ non-principal is consistent.

Certificate logic audit:
Rule A (t_A = ord(𝔄²) even): suffices to exhibit ψ with
(𝔄²)^{t_A} = (ψ) and primitive 𝔍, 1<N(𝔍)<threshold, with
μ(𝔄²)^{t_A/2} = ν𝔍 (μ,ν ∈ O_K nonzero), i.e. [(𝔄²)^{t_A/2}]=[𝔍]
non-principal. Then ord(𝔄²) ∤ t_A/2 but | t_A, so v₂(ord) = v₂(t_A)
≥ 1, t_A even, t_A ∤ M odd. ✓ (Jay's 2^s·m form equivalent.)
Rule B (t_A odd): ψ₀ with (𝔄²)^{t_A}=(ψ₀); per prime q|t_A a
primitive small-norm 𝔍_q with [(𝔄²)^{t_A/q}]=[𝔍_q] ⇒ ord = t_A
exactly ⇒ t_A | M; then ψ for (𝔄B̄)^{t_A} (up to 𝔤₁) and the
valuation/Lucas kill. ✓ t_A=1 bases need no 𝔍_q.
All certificate equalities are ideal equalities checkable by
HNF/membership + norm equality — finite integer arithmetic,
no class-group enumeration, no Minkowski. ✓

a=6 example: K=ℚ(√−95), disc −95, O_K=ℤ[ω], ω=(1+√−95)/2,
γ₁=2+ω, 𝔭₂=(2,ω) (orientation of γ₁: ω≡0 mod 𝔭₂).
Jay's ψ=(13+3√−95)/2=5+3ω has N=256=2⁸ but ψ ≡ 1+ω (mod 2):
ψ ∈ 𝔭̄₂⁸, NOT 𝔭₂⁸ — orientation flipped. Correct certificate:
ψ̄=(13−3√−95)/2=8−3ω ∈ 𝔭₂⁸, N=256 ⇒ 𝔭₂⁸=(ψ̄). Since
𝔄=𝔭₂, (𝔄²)⁴=(ψ̄), t_A=4. 𝔍=𝔭₂⁴: N=16<95/4, primitive
(n∈𝔭₂⁴ ⇒ v₂(n)=v_{𝔭₂}(n)≥4 ⇒ 16|n) ⇒ non-principal by lemma
⇒ [(𝔄²)²]≠1. Rule A closes a=6. ✓ after sign flip — flag for
certificate generation: always fix orientation against γ₁.

Certificate needs, composite bases in [6,37] (BGK a≥38; add
38 Rule B t=9, 39 Rule B t=11 if BGK target is a≥40):
D = squarefree kernel of −(a−1)(3a+1); t_A from previous audit.
Rule A (ψ for (𝔄²)^{t_A} + one 𝔍 for half-power):
  6(D−95,t4) 12(−407,t4) 14(−559,t8) 15(−161,t4) 20(−1159,t4)
  22(−1407,t6) 30(−2639,t16/16/4 per split — 3 patterns)
  34(−3399,t10) 35(−901,t6)
Rule B (ψ₀ + 𝔍_q per q|t_A + ψ valuation certificate):
  10(−31,t3,valuation) 18(−935,t7) 21(−5,t1,valuation)
  24(−1679,t13) 26(−79,t5) 28(−255,t3) 33(−2,t1,mod-17)
  36(−3815,t7)
Per base: 1–3 explicit elements ψ, 0–1 ideals 𝔍 (HNF basis),
primitivity + norm checks, Lucas/valuation equation for Rule B.
Data generation is a script; Lean side needs one generic
certificate-checker lemma set, then per-base `decide`/norm_num
instances. a=30 needs all three splits certified.

## 4. Execution plan cost (estimates, honest ranges)

Track 1 — BGK a≥38/40: bgk1 check 1 first (gate). Modules B–E
with Pfaff all-positive Q bound, entropy binomial bound,
AM-GM remainder, integer m₁ table + tail induction.
Sharper constants remove (1+1/a)^{m₁} bookkeeping but add
Pfaff identity + H(λ) estimates. Estimate 900–1,600 lines,
14–26 checks. Risk: tail induction and δ integral bound
formalization; a≥40 target buys slack for ~2 extra bases in
Track 2 — recommend a≥40 unless table at 38 is free.

Track 2 — finite bases [3,39]:
  shared Dedekind bridge (γ factorization, orientation, units,
  pattern derivation): 400–800 lines — the critical path;
  generic q-adic file (prime powers [5,37]\{7} + aligned
  composite, unit patches): 250–500 lines;
  stride file a∈{3,4,7} (matrix lemma + table): 150–300 lines;
  certificate checker + 17–19 bases data: 400–900 lines.
  Total 1,200–2,500 lines, 18–40 checks.
Combined: ~2,100–4,100 lines, ~32–66 checks, split across
desk reduction files (2–4 leaves each). Main risks: Mathlib
ideal-theory API friction in the bridge (splitting, norm,
primitivity), not the mathematics.

Recommendation: drop BS/BHV leaf from queue (keep file as
fallback until bridge lands). Sequence: bgk1 check 1 → bridge
spike (γ factorization for one base, e.g. a=6) → Track 1/2 in
parallel chunks, each checked before building on it.
