# Round 11 — Outside-the-Box (Dr. Tomás Ibarra)

Scope: alternative routes around the Baker gate (H2 lifting bases, H3
gcd = 2 residual, N = 5 fixed bases), fixed-pair Runge (N,M) = (4,10),
M = 6 genus-2 Jacobian rank gate, cheaper en-masse orbit certificates.
No Lean checks run, nothing submitted. Notation Jay: R_M(a) = R_N(b),
a smaller/longer, b larger/shorter. Gemini-digest claims treated as
unverified unless re-derived below; two are corrected (Baker gate is
real but for a subtler reason than stated; M = 6 rank is already known).

## 0. Headline verdicts

| Route | H2 lifting (fixed a) | H3 gcd=2 residual / N=5 fixed a | Lean odds |
|---|---|---|---|
| Skolem / Strassmann p-adic | finiteness only, non-effective; effective form **is** Bugeaud–Laurent | same, worse (no linear valuation) | <2% as Baker bypass |
| LTE for Lucas sequences | works only in special case α/α′ ∈ ±ε^Z (see §1.2) | n/a | per-a test worth doing |
| Bilu–Hanrot–Tzanakis / Thue | wrong shape (index r ≠ exponent k); Thue solver is Baker-based anyway | wrong shape | <2% |
| Modular / Frey | plausible per fixed a, prime exponent ℓ \| k, Hilbert forms over Q(√(a−1)); expert-months, elimination uncertain | signature (ℓ,4) for N=5 over Q, still heavy; H3 both exponents vary: no | ~0% |
| Ljunggren-type | already encoded in Pell orbit; extra factorisation gives mod-3 package in tree | primitive-divisor size argument borderline, no bound | <5% new |
| **3a+1 bad-prime certificate (§4)** | **kills ~40% of even a en masse, elementary descent, not in tree** | N=3 even M only | **~70%, 200–350 lines** |
| (4,10) Runge (§2) | — | **works elementarily, mod-3 split, all a ≥ 2** | ~85%, 120–220 lines |
| M=6 Chabauty (§3) | rank = 1 already (BGM, Magma); viable in Magma, park for Lean | — | ~0% |

Full-solve odds unchanged (<1%). The two actionable items are §4
(density-40% H2 base exclusion, infinite family) and §2 (fixed-pair
fragment). Neither closes a leaf.

## 1. H2 lifting bases: why Baker is really the gate

### 1.1 Setup re-derived

N = 3, M = 2k, k ≥ 3 (M = 4 closed on main), a even (parity),
u = 2b+1, D = a−1:

  4a^{2k} − (a−1)u² = 3a+1,   X := 2a^k,   X² − DY² = 3a+1, Y = u.

Solutions (X,Y) lie in finitely many orbits under the fundamental unit
ε > 1 of Q(√D) (D non-square; a = s²+1 already dead on main):
α_r = αε^r, α = (X₀+Y₀√D)/2, X_r = α_r + α_r′, N(α) = (3a+1)/4.
Size: r = k·log a / log ε + O(1). Orbit-obstructed a: X_r ≢ 0 mod a²
for all r, all seed orbits (a = 6). Lifting a: some r hits 0 mod a²
and p-adic lifting continues (a = 12, X₂₀ divisible by 288, per digest;
my recomputation: seeds (9,2), (24,7), ε = 10+3√11, hits mod 144 at
r = 3 and r = 20 respectively — consistent).

### 1.2 Skolem/Strassmann: finiteness yes, effectivity no — ξ is the obstruction

Fix prime p | a. On a residue class r = r₀ + st (s = order of ε² mod
𝔭), F(t) = X_{r₀+st} is p-adic analytic on Z_p, not identically zero.
Strassmann ⇒ finitely many zeros; Skolem–Mahler–Lech ⇒ finitely many
r with X_r = 0-type conditions. But we need an effective bound from
v_p(F(t)) = k·v_p(a) + O(1) with t ≍ k. Factor F via Weierstrass
preparation: large valuation forces t p-adically close to a root t* of
F, where ε^{2(r₀+st*)} = −α′/α, i.e.

  t* = log_p(−α′/α) / (2s·log_p ε) − r₀/s,

a **ratio of two p-adic logarithms**. Bounding v_p(t − t*) for integer
t ≍ k is exactly a lower bound for a linear form in two p-adic
logarithms — Bugeaud–Laurent (J. Number Theory 61 (1996) 311–342),
not an elementary Strassmann corollary. The naive hope
"v_p(X_r) = O(log r) by LTE" is false for shifted Lucas sequences:
writing δ = αε^{2r₀}/(−α′), γ = ε^{2s}, one gets
v_𝔭(X_{r₀+st}) = v_𝔭(δγ^t − 1) + O(1) = v_𝔭(t + ξ) + O(1) with
ξ = log δ / log γ ∈ Z_p generally irrational (Sanna's formula for
Lucas valuations has exactly this ξ_p term; cf. Sanna, Fibonacci
Quart. 54 (2016)). LTE's clean v_p(U_{τt}) = v_p(U_τ) + v_p(t) holds
for the unshifted U-sequence because δ = 1 exactly there.

**Special case worth testing per lifting a:** if α/α′ ∈ ±ε^Z
(equivalently δ is a root of unity times a power of γ, ξ ∈ Q with
small denominator), then X_r is an unshifted V/U-sequence up to
half-shift and LTE gives v_p(X_r) = O(log r) elementarily, bounding k
with no Baker. This is a finite algebraic test per seed orbit
(α²/N(α) = ±ε^m for some m, checkable via regulator/log embedding).
Generic a will fail it; a = 12: α = (24+7√11)/2 for the k=1 orbit,
α/α′ = α²/((37)/4) — no reason to be a power of ε = 10+3√11.
Odds this rescues a positive-density set of lifting bases: <10%.
Odds Skolem/Strassmann alone (no BL) bounds k for a = 12: <2%.
The digest's BL blueprint (a=12, p=3, D=11, |n| < 7.5e6, 15 base-3
digits) remains the honest route for lifting bases; my analysis
confirms the gate rather than removing it. Note BL is *p-adic* Baker:
formalising it is formalising interpolation determinants, not a
shortcut around transcendence.

### 1.3 Bilu–Hanrot–Tzanakis / Thue: wrong shape

BHT-style results solve U_n = y^q (Lucas term a perfect power) by
reducing, when q | n or n = q prime, to Thue equations F(U,V) = small.
Our equation is X_r = 2a^k with **index r and exponent k unrelated**
(r/k → log a/log ε, generally irrational). No Thue equation arises
except in subcases (r = k, or q | r and q | k simultaneously with
q | k prime — then α(ε^{r/q})^q + α′(ε^{−r/q})^q = 2(a^{k/q})^q is a
binary-form equation in K = Q(√D), a Thue equation over a quadratic
field, still solved by Baker + LLL: Bilu–Hanrot's Thue solver is
itself Baker-based, as is PARI's `thue`). So BHT neither applies in
general nor avoids Baker where it does. Odds <2%.

Primitive divisors (BHV) similarly miss: X_r = 2a^k has prime factors
only from 2a, but X_r is a shifted V-sequence, not U_r; the associated
U_r(γ), γ = (α/α′)ε², divides X_rY_r/const, and a primitive prime
divisor can hide in Y_r. No contradiction. This is why Le/BHV is a
wall in H1 and not a tool here.

### 1.4 Modular methods: plausible per a, not uniform, not Lean

Reduce to prime exponent ℓ | k, ℓ large: α ε^r + α′ ε^{−r} = 2z^ℓ,
z = a^{k/ℓ}. This is an S-unit equation A + B = C in K = Q(√(a−1))
with A, B S-units (S = primes dividing 2(3a+1)a) and C = 2z^ℓ.
A Frey curve over K with discriminant an ℓ-th power up to S-factor,
level lowering to Hilbert modular forms over the real quadratic K,
then elimination via inertia images at S — the Bennett–Siksek
Lebesgue–Nagell programme (x²+D = y^n, TAMS 2023) transplanted.
In the literature this *does* solve fixed-a exponential equations of
this shape sometimes. Costs: Hilbert modular form computation at
level depending on a (Magma), elimination may fail for specific a
(the analogue of a = 12 lifting: local obstructions absent), ℓ small
cases remain. Per-a expert feasibility maybe 15–30% in months;
uniform in a <5%; Lean formalisation ~0% (no modularity, no Hilbert
forms, no level lowering in Mathlib). Record as literature route,
zero sprint budget.

### 1.5 Ljunggren-type

R_{2k}(a) = (a^k−1)(a^k+1)/(a−1) = b²+b+1 = Norm_{Q(√−3)}(b−ω).
All prime factors of the value are 3 or ≡1 mod 3 — already the tree's
prime-divisor package. Nagell–Ljunggren (repunit = perfect power) is
the wrong equation: RHS here is a norm form, not a power; both known
Goormaghtigh values are prime. Factoring a^k ± 1 separately: gcd ∈
{1,2}, each part (after removing gcd with a−1) has prime factors
≡1 mod 3 or 3, giving mod-3 conditions on a, k already in the tree.
For k = ℓ prime, Φ_{2ℓ}(a) | b²+b+1 represents Φ_{2ℓ}(a) by
x²+xy+y² with x,y ≍ a^{(ℓ−1)/2}: a Thue-type approximation whose
effective treatment is again Baker. No new route. Odds <5%.

## 2. H3 gcd = 2 residual and N = 5 fixed bases

d = gcd(M−1,N−1) = 2, M = 2m₀+1, N = 2n₀+1, gcd(m₀,n₀) = 1.
BGK Padé excludes a ≥ ~6.8^N (floor 4^N, residual a < 36^N per
digest; constants unverified by me, shape consistent with Round 10).
Residual: a relatively small, N unbounded. Alternatives:

- **Skolem/Strassmann:** fix a and n₀: R_{2m₀+1}(a) = R_{2n₀+1}(b).
  LHS ≡ 1 mod a — no prime has valuation growing linearly in m₀
  (contrast H2, where v_p(X) = k·v_p(a)). The p-adic analytic function
  in m₀ takes values in the image of a polynomial in b; Strassmann
  gives finiteness for fixed a, n₀ (already S-unit finiteness),
  no effective bound. Worse than H2.
- **Primitive divisors:** ℓ primitive for a^M−1 ⇒ ℓ ≡ 1 mod M or
  ℓ | M; ℓ | R_N(b) ⇒ ord_b(ℓ) = N (so N | ℓ−1) or ℓ | N. Hence
  prime factors of Φ_M(a) are ≡1 mod lcm(M,N) or divide MN. But
  Φ_M(a) ≍ a^{φ(M)} can perfectly well be prime ≡1 mod MN. Size
  gives no contradiction; CRT witnesses exist (same 0%-ceiling
  phenomenon as H2 congruences, Round 8). Quantitative largest
  primitive divisor bounds (Stewart) are ≪ a^M. No bound.
- **Modular:** both exponents vary; no fixed signature, no Frey
  curve. For **N = 5, a fixed** (addendum): R_M(a) = R₅(b) =
  t²+t+1 with t = b(b+1); M = ℓ prime gives signature (ℓ,ℓ,2)-ish
  over Q after completing the square, Darmon–Granville territory.
  Per-a literature feasibility maybe 10–20% expert-months; Runge
  gives no M bound (b/a^{(M−1)/4} → (a/(a−1))^{1/4} ≠ 1, no squeeze);
  congruences close no fixed a (digest, consistent with CRT witness
  logic). Lean ~0%.
- **Improving Padé constants** (d = 2 specialisation, off-diagonal
  parameters) shrinks 36^N toward 6.8^N but residual stays infinite
  in N. Only Baker (bound N by (log a)^C, contradicting a < 36^N for
  large N) or abc/subspace closes it. Honest odds any alternative
  above closes gcd=2 residual: <3% total. Document as Baker-gated
  leaf, as digest wrap-up says.

## 3. Fixed-pair Runge (N,M) = (4,10): works, elementary, all a ≥ 2

R₁₀(a) = R₄(b) = b³+b²+b+1. Complete the cube: T := 3b+1 gives

  T³ + 6T + 20 = 27·R₁₀(a),   f(T) := T³+6T+20 strictly increasing.

Series: T = 3a³ + a² + (2/3)a + 14/27 + 35/(81a) + O(a⁻²).
The fractional part depends on a mod 3, so split a ≡ r (mod 3),
P_r(a) := 3a³+a²+⌊2a/3⌋. Claim T is strictly between consecutive
integers P_r(a)+s_r−1 and P_r(a)+s_r with s = (1,2,1) for r = (0,1,2),
for all a ≥ 2 except a = 2 checked directly (R₁₀(2) = 1023,
R₄(9) = 820 < 1023 < 1111 = R₄(10)). Verified symbolically (sympy,
exact rational coefficients): D_{r,s}(a) := f(P_r(a)+s) − 27R₁₀(a)
is degree 6 with

- r=0: D_{0,0} = −14a⁶−21a⁵−(77/3)a⁴−(235/27)a³−21a²−23a−7 < 0
  (all coefficients negative); D_{0,1} = 13a⁶−3a⁵−(32/3)a⁴+
  (116/27)a³−(50/3)a²−21a > 0 for a ≥ 3.
- r=1: D_{1,1} = −5a⁶−15a⁵−(62/3)a⁴−(172/27)a³−(182/9)a²−
  (205/9)a−134/27 < 0 (all negative); D_{1,2} = 22a⁶+3a⁵−
  (17/3)a⁴+(341/27)a³−(125/9)a²−(175/9)a+91/27 > 0 for a ≥ 4
  (22a⁶ dominates).
- r=2: D_{2,0} = −23a⁶−27a⁵−(92/3)a⁴−(244/27)a³−(190/9)a²−
  (205/9)a−244/27 < 0 (all negative); D_{2,1} = 4a⁶−9a⁵−
  (47/3)a⁴−(55/27)a³−(169/9)a²−(199/9)a−73/27 > 0 for a ≥ 5
  (4a⁶−9a⁵ = a⁵(4a−9) ≥ 11a⁵ dominates the rest).

Hence no solutions (4,10) at all. This is the fencepost k=3 mechanism
succeeding for a *fixed* pair because the denominator is only 3 and
the mod-3 split makes every lower-bound polynomial coefficientwise
negative — the uniform-k=3 failure (Round 8: surviving residue
classes) does not bite at fixed (4,10). Template: fixed pair
(N, k(N−1)+1), compute series, denominator L, split a mod L, check
sign polynomials; each pair is a finite sympy check before any Lean.
Caveats: (4,10) is literature-solved (Round 7 record; BGM ratio-3
section via Bugeaud–Shorey), closes no leaf, fragment value only.
Lean estimate 120–220 lines (mod-3 split a = 3t+r, P integer
polynomial in t, monotonicity of f, ring_nf identities, nlinarith
sign bounds), 2–4 checks, ~85% formalises. Worth it only as a
cheap fragment / template validation, not as leaf progress.

## 4. M = 6 genus-2 rank gate: already decided, rank 1, park for Lean

Curve (N=3, M=6): b²+b+1 = R₆(a), scaled model in
Bennett–Garbuz–Marten 2020 §5 (PDF in lab/, read directly):
X = 4a, Y = 16(2b+1),

  C: Y² = X⁵ + 4X⁴ + 16X³ + 64X² + 256X + 256,  genus 2.

BGM's Magma computation: points to bound 1000 are ∞, (0,±16)
(i.e. a = 0); `RankBound(J) = 1`; torsion trivial; P_J = [(0,−16)−∞]
infinite order, height 0.05942…; height-constant saturation shows
P_J generates J(Q) ≅ Z; bad primes {2,3,23}; `Chabauty(P_J,7)`
returns only the known points. So **rank = 1** (not 0, not ≥2):
Chabauty–Coleman viable in Magma, (3,6) already closed in literature.
The addendum's gate is answered before any Lean: park.

What computation decides viability in general (if redoing): rank
bound ≤ 1 via 2-descent on J (2-Selmer, Stoll's algorithms as in
Magma) **plus** an infinite-order point **plus** torsion **plus**
saturation of the generator via height constant — rank alone is
insufficient, Chabauty needs a finite-index subgroup explicitly.
Then Coleman integrals at a good prime p (here 7) disc by disc +
Mordell–Weil sieve. Tools on this machine (checked): python3.12 with
sympy/mpmath/numpy present; **sage, magma, gp (PARI) all absent**.
Stock PARI/GP, even if installed, has hyperelliptic L-functions
(`hyperellcharpoly`) and elliptic `ellrank`, but no genus-2
Mordell–Weil rank, saturation, or Chabauty; implementing Stoll
2-descent in GP/python is weeks and still leaves saturation +
Coleman integrals. Python alone can verify points, discriminant,
point counts mod p (analytic rank evidence, not proof). Lean: no
Chabauty/Coleman/height-constant API in Mathlib; formalising the
certificate is a research project, not a sprint. Budget 0.

## 5. Cheaper en-masse certificate: the 3a+1 bad-prime obstruction

New (grep: not in tree R1.H2.R1.lean, not in research record as an
obstruction; 3a+1 appears only as BGK/Pell constant). Claim:

**If p ≡ 2 (mod 3) is prime with v_p(3a+1) odd, H2 has no solution
for this a, for any even M = 2k.** Proof: X² − DY² = 3a+1 with
X = 2a^k, Y = 2b+1, D = a−1. Mod p: 3a ≡ −1, so D ≡ −4/3, and
X² ≡ DY² (mod p). −3 is a non-residue mod p (p ≡ 2 mod 3: x²+x+1
has no root mod p, else order-3 element in F_p^×, 3 ∤ p−1), and
D = −3·(2/3)²·… precisely −4/3 = −3(2·3⁻¹)², so D is a non-residue
mod p. Hence p | Y and then p | X. Descent: v_p(X²−DY²) is even
(or infinite), contradicting v_p(3a+1) odd. ∎

Consequences, computed exactly:
- Kills every even a where 3a+1 has a prime factor p ≡ 2 (mod 3) to
  odd power: 1986/4999 ≈ **40% of even a ≤ 10000** (3013 pass).
  Both H2 branches hit (a=18, 48, 78 branch A; a=38, 128 branch B).
- Explains all "noseed" cases in my a ≤ 40 orbit scan (a=3,7,11,13,
  15,18,19,23,27,28,29,31,35,38,39: each 3a+1 has such a prime).
  Converse false: 16/138 even a ≤ 400 with moderate regulator pass
  the condition but have no seed (class-group obstruction, e.g.
  a=80, 3a+1=241; a=102, 307; a=142, 427) — condition is necessary,
  not sufficient, exactly as genus theory predicts.
- Parametric subfamilies en masse: 3a+1 = 55t², t odd, 3∤t, 5∤t,
  11∤t ⇒ a = (55t²−1)/3 even, v₅ = v₁₁ = 1, dead. CRT families:
  a ≡ 18 (mod 55), a ≢ 18 (mod 25), a ≢ 18 (mod 121) ⇒ v₅=v₁₁=1,
  positive density. Any fixed pair of bad primes works similarly.
- Lean: valuation-parity lemma via padicValNat/multiplicity,
  ZMod p non-residue of −3 via orderOf argument (ω²+ω+1=0 ⇒
  orderOf ω = 3 | p−1). Estimate 200–350 lines, 3–6 checks, ~70%.
  Value: hypothesis-strengthening for both H2 leaves (density-40%
  base exclusion, infinite family), not leaf closure. Skeptic should
  duplication-check against tree prime-divisor package (which is
  about prime factors of b²+b+1, not of 3a+1 — different statement).

Cheaper orbit certificates for remaining obstructed a: obstruction
often already mod a small divisor d | a², not full a² period —
computed examples: a=6 mod 9, a=8 mod 16, a=24 mod 6, a=30 mod 9,
a=40 mod 2, a=60 mod 3, a=70 mod 25, a=90 mod 25, a=96 mod 2,
a=126 mod 21 (seed orbits from exact enumeration; period mod d
small). Certificate search order: (i) 3a+1 bad prime, (ii) small
d | a² orbit miss, (iii) full mod a² period. Parametric families
beyond §5 first bullet: a = t², t²−1 descents (Gemini, unverified
by me), a = s²+1 dead; Richaud–Degert families a = s²+2, s²+3,
2s²±2 show mixed noseed/obstructed/lifting in exact scans
(s ≤ 21) with no clean en-masse pattern — seed classification is
the gate, as Round 10 concluded. Do not budget parametric RD
certificates beyond the 3a+1 mechanism.

## 6. Recommendations

1. Formalise §5 certificate (best value/check in H2 right now) after
   Skeptic duplication check; state as leaf hypothesis-strengthening.
2. (4,10) Runge only if a cheap fragment is wanted; template-check
   other fixed pairs (N, k(N−1)+1) in sympy first, batch the sign
   polynomials, formalise only pairs with coefficientwise-negative
   lower bounds.
3. Lifting bases: BL blueprint or nothing; test α/α′ ∈ ±ε^Z per
   seed orbit first (cheap, occasionally elementary). Modular route
   documented, zero budget.
4. H3 gcd=2 residual, N=5 fixed a: document Baker-gated, no
   alternative route budgeted. M=6: rank 1, literature-closed, park.
5. Never claim closure: H2/H3 leaves remain open; §5+§3 are
   exclusions of density/fixed-pair slices only.
