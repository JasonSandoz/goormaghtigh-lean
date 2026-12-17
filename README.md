# The Even-Length Case of the Goormaghtigh Equation

**Left to Solve problem:** `Goormaghtigh.goormaghtigh_conjecture.R1.H2`

## Status, theory, and theorems for R₂ₜ(a) = R₃(b)

### Abstract

This branch records work on the even-length case of the Goormaghtigh
equation: a repunit of even length 2t ≥ 4 in base a equalling a
three-digit repunit in a larger base b,

    R₂ₜ(a)    =    (a²ᵗ−1)/(a−1)    =    b²+b+1    =    R₃(b),
    2 ≤ a < b,    t ≥ 2.

The case t = 2 is proved unconditionally in Lean 4 and kernel-checked
with only the standard axioms. For t ≥ 3 the problem is **open** in
full generality. What is established here is a layered reduction: a set
of universal congruence and factorisation kills; a quadratic-order
(Track B) certificate scheme designed to close every base 2 ≤ a ≤ 60
for all even lengths simultaneously; fixed-exponent Chabauty–Coleman
analyses at t = 3 (n = 6) and t = 4 (n = 8) carried out
mathematically, with their finite, decidable parts formalised; and a
precise identification of the remaining obstruction — the
ℓ = 0 wall for large balanced composite bases. Several classical
attack routes are proved or shown to be dead ends for this wall, and are
documented as such. Nothing in this document claims a complete proof of
the even-length case.

**Verification convention.** A result is called *Lean-green* only when a
completed Lean check log shows zero errors and the declaration depends
only on the axioms `propext`, `Classical.choice`, and `Quot.sound`.
Results proved on paper or verified by exact computer algebra but not
yet kernel-checked are labelled *mathematical* or *computational*.
Conjectural or externally supplied claims not yet independently verified
are labelled *unverified*. Files committed before their checks complete
are labelled *unchecked*; their presence in the repository is not a
proof claim.

---

## 1. The equation and its reformulations

Write Rₙ(a) = 1 + a + … + aⁿ⁻¹. Throughout, a denotes the
smaller base (longer length 2t) and b the larger base (length 3).
In the reduction tree of the Goormaghtigh conjecture this is hypothesis
**R1.H2**; note that the desk files for R1.H1 and R1.H2 use the opposite
letter convention (x = b, y = a), and all statements below are
translated into the (a, b, t) convention.

Two reformulations drive everything that follows.

**Factorisation.** Since the length is even,

    R₂ₜ(a)    =    Rₜ(a) (aᵗ + 1)    =    b² + b + 1.    (1)

**Quadratic form.** Clearing denominators in
(a−1)(b²+b+1) = a²ᵗ − 1 and completing the square in b gives

    (a−1)(2b+1)² + (3a+1)    =    4a²ᵗ,
    equivalently
    (2aᵗ)² − (a−1)(2b+1)²    =    3a+1.    (2)

Equation (2) is a norm equation in the quadratic order
𝒪ₐ = ℤ[ωₐ] of discriminant
D = −(a−1)(3a+1) used in §4, and, for fixed t, a hyperelliptic
curve used in §5.

The known Goormaghtigh numbers 31 = R₅(2) = R₃(5) and
8191 = R₁₃(2) = R₃(90) have odd length, so the even-length case
is expected to have **no solutions at all**: the target theorem is that
R₂ₜ(a) = b²+b+1 has no solutions with 2 ≤ a < b and t ≥ 2.

---

## 2. What is proved

### 2.1 The case t = 2 (n = 4): Lean-green

**Theorem 1** (`h2_r2_h1.lean`, `no_sol_t2`, `H1`; check 4 green,
standard axioms only).
*There are no natural numbers 1 ≤ a < b with
b² + b + 1 = R₄(a) = a³ + a² + a + 1.*

*Proof.* Rearranging,
(b−a)(b+a+1) = a³. The two factors are coprime: any common divisor
divides their sum 2b+1 and difference 2a+1, and a short gcd
computation using (b−a)(b+a+1) = a³ shows the gcd is 1. Coprime
factors of a cube are cubes, so b − a = u³ and b + a + 1 = v³
with uv = a and v > u ≥ 1. Subtracting,
v³ − u³ = 2a + 1 = 2uv + 1. But v³ − u³ − 2uv − 1 is
increasing in v for v > u, and already at v = u+1 it equals
u² + u > 0 — a contradiction. □

This closes the leaf R1.H2.R2.H1 of the reduction tree, with hypotheses
strictly weaker than the leaf requires (no parity or lower-bound
assumptions on a are needed).

### 2.2 Universal free kills: mathematical, Lean in check cycle

The following are proved mathematically and formalised in
`h2_free_kills.lean` and `h2_free_aligned.lean`; at the time of writing
the aligned file's check 4 stands at two tactic errors
(`simp` no progress; an `omega` goal), and the free-kills check has not
completed. They are therefore **not yet Lean-green**.

**Theorem 2** (free kills). *Let R₂ₜ(a) = b²+b+1 with a ≥ 2,
t ≥ 2. Then:*

1. *a is even.* (Parity: b²+b+1 is odd, while for odd a the
   factor aᵗ+1 in (1) is even.)
2. *a ≢ 1 (mod 3).* (If a ≡ 1 (mod 3) then
   aᵗ + 1 ≡ 2 (mod 3), so aᵗ+1 has a prime divisor
   p ≡ 2 (mod 3); but every prime divisor of b²+b+1 is 3 or
   ≡ 1 (mod 3), since −3 must be a quadratic residue mod p.)
3. *If a ≡ 2 (mod 3) then t is odd, 3 ∤ t is forced by
   the same Eisenstein argument applied one level up, and
   a ≢ 8 (mod 9)* (since 9 ∤ aᵗ+1 for odd t when
   a ≡ 2 (mod 3): v₃(aᵗ+1) = v₃(a+1) by LTE, and
   a ≡ 8 (mod 9) would force 9 ∣ aᵗ + 1 ∣ b²+b+1,
   impossible as b²+b+1 ≢ 0 (mod 9)).
4. *No prime p ≡ 2 (mod 3) divides aᵗ + 1; for odd t, none
   divides a+1.* This kills e.g. a ∈ {8, 14, 26, 32, 44, 50}
   in the surviving congruence classes.
5. *a − 1 is not a perfect square.* (If a − 1 = c², equation (2)
   factors as
   (2aᵗ − c(2b+1))(2aᵗ + c(2b+1)) = 3a+1,
   but the second factor exceeds 3a+1 for t ≥ 2.)

Consequently every solution has a ≡ 0 (mod 6) or
a ≡ 2 (mod 6) with t odd, 3 ∤ t, a ≢ 8 (mod 9), and no bad prime dividing a+1; in [2, 60] the survivors
of the congruence kills alone are a ≡ 0 (mod 6) together with
{2, 20, 38, 56}.

### 2.3 Aligned collapse and prime-power bases: mathematical, Lean in check cycle

Equation (2) says that the element γᵤ ∈ 𝒪ₐ
attached to a solution (with γᵤ's second coordinate equal to
± 1) has norm

    N(γᵤ)    =    (a−1) a²ᵗ.    (3)

**Theorem 3** (aligned collapse; `h2_free_aligned.lean`,
`aligned_impossible_pos/neg`, `prime_power_impossible_h2`).
*If a prime power pᵉ ∥ a is "aligned" — the prime ideals
above p in 𝒪ₐ do not split the factorisation of
(γᵤ) — then no solution exists. In particular there is no
solution with a = 2ᵉ for any e ≥ 1, and the aligned branch of
every composite base is impossible.*

The mechanism is that alignment forces a square to divide a quantity
whose exact valuation is odd, contradicting (3) together with the
coordinate condition. This disposes of all prime-power bases
2, 4, 8, 16, 32, … without any appeal to Ramanujan–Nagell-type
results.

---

## 3. Track B: the quadratic order and finite-base certificates

### 3.1 Setup

For a non-aligned split a = AB with gcd(A, B) = 1, A, B > 1,
let 𝔄, 𝔅 be the prime-ideal factors of A, B
in 𝒪ₐ and ℜₐ₋₁ the ramified ideal above
a−1, with ℜₐ₋₁² = (a−1). The factorisation of
(γᵤ) and the unit group 𝒪ₐˣ = {± 1}
(for |D| = (a−1)(3a+1) > 4) force the class-group relation

    [𝔄]⁴ᵗ    =    [ℜₐ₋₁]
    in    Cl(𝒪ₐ),    (4)

where [ℜₐ₋₁] has order 2. Writing
ord([𝔄]) = 8m when 8 ∣ ord([𝔄]), (4) forces t = m(2ℓ+1) for some
ℓ ≥ 0 and a collapse

    γᵤ    =    ±    Ψ Φˡ,    (5)

where Ψ generates
ℜₐ₋₁𝔄²ᵐ𝔅̄²ᵐ
(norm (a−1)a²ᵐ) and Φ generates
𝔄⁴ᵐ𝔅̄⁴ᵐ (norm a⁴ᵐ), with
Ψ² = ± (a−1)Φ.

### 3.2 Rules A and B

**Rule A** (8 ∤ ord([𝔄])). Then (4) is
impossible. Formally (`h2_trackB_engine.lean`, `h2_ruleA_kill_core`
and sign variants) a single explicit element ψ₀ of norm Aᵈ
with 8 ∤ d certifies the kill; no Gauss reduction or
non-principality certificate is needed. This closes the splits at
a ∈ {18, 24, 36, 38, 48, 60} among bases ≤ 60.

**Rule B** (8 ∣ ord([𝔄]), so (5) applies).
Two sub-kills:

- *GCD kill.* If a common divisor g ≥ 2 divides both coordinates
  entering (ΨΦˡ).y = ± 1 — concretely when
  gcd(8t, 8m) ∣ 4t fails in the Bézout sense, or strict divisors
  g ∈ {8, 16} are certified non-principal — the coordinate
  condition is impossible. This closes a = 30 (A = 2, 3),
  a = 42 (A = 3), a = 54 (A = 2).
- *Pronic stride kill.* For pronic bases a = k(k+1) (m = 1),
  Ψ = γᵤ at ℓ = 0 corresponds to the trivial solution
  R₂(a) = a+1 = k²+k+1, so ℓ ≥ 1 must be excluded
  directly. A p-adic stride argument
  (`h2_trackB_ruleB.lean`, `h2_pronic_y_ne_pm_one`) shows
  (ΨΦˡ).y ≠ ± 1 for all ℓ ≥ 1: writing
  ℓ = rq + j with Φʳ ≡ ⟨ 1, 0⟩ (mod p²)
  for a chosen prime p ∣ 2k+1, the residue table forces j = 0,
  and the binomial expansion of Ψ(Φʳ)^q then has a leading
  term of exact p-valuation vₚ(q) + 2 dominating all higher terms.
  This closes a ∈ {6, 12, 20, 30, 42, 56} (the A = 5 and
  A = 7 splits of 30 and 42 respectively).

**Theorem 4** (Track B closure, mathematical; Lean assembly
`h2_trackB_closed.lean` built, check queued, **not yet Lean-green**).
*Every base 2 ≤ a ≤ 60 admits no solution to
R₂ₜ(a) = b²+b+1 for any t ≥ 2.*

The 59 bases partition as: 30 odd bases (Theorem 2.1); 10 bases
≡ 4 (mod 6) (Theorem 2.2); prime powers 2, 8, 32 (Theorem 3);
a = 26 (Theorem 2.3, mod 9); a ∈ {14, 44, 50} (Theorem 2.4,
bad prime); and 19 non-aligned splits closed by Rules A and B above
(9 Rule A, 4 Rule B GCD, 6 Rule B pronic).

### 3.3 Two collapses (unverified)

Two further structural claims, currently **unverified** and not yet
formalised, would sharpen Track B considerably:

1. From Ψ² = ±(a−1)Φ and Ψ ∈ ℜₐ₋₁ one
   gets Ψ.y ∣ Φ.y, hence by (5) and induction
   Ψ.y ∣ γᵤ.y = ± 1, so |Ψ.y| = 1. For m ≥ 2
   this means either |Ψ.y| ≥ 2 kills every ℓ ≥ 0 at
   once, or ℓ = 0 (t = m) is already a genuine solution.
2. A universal non-Wieferich kill for the pronic family: for
   a = k(k+1) and any odd prime p ∣ 2k+1 that is not Wieferich,
   LTE applied to the expansion of (ΨΦˡ).y around
   a²ˡ gives (ΨΦˡ).y ≠ ± 1 for all
   ℓ ≥ 1, replacing the six stride tables by one theorem and
   killing infinitely many bases. The only possible exceptions have
   2k+1 composed exclusively of Wieferich primes (1093, 3511, …).

---

## 4. Fixed exponents: Chabauty–Coleman at t = 3 and t = 4

For fixed t, equation (2) defines the hyperelliptic curve

    Cₜ :    x² + x    =    y²ᵗ⁻¹ + y²ᵗ⁻² + … + y,
    g(Cₜ) = t − 1,

with known rational points {∞, (0,0), (0,−1)} only. A solution
of the even-length equation at exponent t gives a further rational
point. When rank  J(Cₜ)(ℚ) < g(Cₜ),
Chabauty–Coleman applies. Mathlib currently has no hyperelliptic
Jacobians, Coleman integration, or genus-≥ 2 descent, so the
formalisation strategy is: kernel-check every finite, decidable
ingredient (point counts, Cantor orbit sieves, valuation tail bounds),
and carry the descent/Chabauty inputs as explicitly labelled hypotheses
until elementary certificates replace them.

### 4.1 t = 3 (n = 6, genus 2): mathematical, formalisation partial

The curve C₃ : x²+x = y⁵+y⁴+y³+y²+y has discriminant
2⁸ · 3⁵ · 23, is smooth at p = 2, and has bad primes
only 3 and 23. Corrected Jacobian orders (an earlier table with a
sign error in the c₂ coefficient is superseded; the file
`h2_n6_chabauty.lean` still contains the superseded values
23, 24, 109 and must be corrected before use) are

    ♯J(C₃)(𝔽ₚ) = 7, 35, 120, 133, 208
    for    p = 2, 5, 7, 11, 13,

so gcd(35, 120, 133) = 1 and the torsion is trivial; the divisor
D₀ = [(0,0) − ∞] has infinite order. A 2-Selmer computation on
K = ℚ[z]/(z⁵+4z⁴+4z³+4z²+4z+4) — class number 1 via
explicit principal generators below the Minkowski bound ≈ 18.6,
fundamental units u₁ = −3−z and
u₂ = 1/2(−2−4z−4z²−z³), local kills at p = 23, 3, 2 —
gives dim_(𝔽2) Sel⁽²⁾(J(C₃)/ℚ) = 1,
hence rank  J(C₃)(ℚ) = 1 < g = 2 with odd index
[J(ℚ) : ℤ D₀]. At p = 13,
ord_(𝔽13)(D₀) = 26 and
♯J(𝔽₁₃) = 208 = 2⁴ · 13, so the odd-index argument
forces the reduction image to be exactly ⟨ D₀ mod 13⟩;
only the three known points lie in it, emptying 13 of 16 residue
disks. The Coleman integral ratio from 26 D₀ gives the annihilating
differential ω̄ = (4+u) du/2v (mod 13), nonvanishing
on all three surviving disks, so each contains at most one rational
point.

**Theorem 5** (mathematical; not Lean-green).
C₃(ℚ) = {∞, (0,0), (0,−1)}; in particular
x²+x+1 = R₆(a) has no solutions.

The decidable core — Cantor arithmetic over 𝔽₁₃ proving
ord(D₀) = 26 and the orbit sieve, plus the 13-adic tail
inequality nk ≥ k + e + 1 for n ≥ 2, 13ᵉ ∣ n that
replaces Strassmann's theorem on simple-zero disks — is formalised in
`c3_mod13_sieve.lean` (check queued).

### 4.2 t = 4 (n = 8, genus 3): largely verified computationally

For C₄ : x²+x = y⁷+…+y, independent exact computation
(brute-force point counts, Cantor arithmetic) confirms:
disc = −2¹² · 23 · 282809;
♯C₄(𝔽ₚ) = 3, 4, 5, 10 and
♯J(C₄)(𝔽ₚ) = 11, 32, 106, 490 for p = 2, 3, 5, 7;
torsion trivial (gcd(11,32) = 1); orbit sieves at p = 3
(ord₃(D₀) = 8) and p = 5 (ord₅(D₀) = 53)
leave exactly the three known disks. On the degree-7 field
K₈ = ℚ[z]/(z⁷+4z⁶+…+4) the integral basis
{1, z, z², z³, z⁴/2, z⁵/2, z⁶/2} is proved maximal,
d_(K8) = −2⁶ · 23 · 282809, and h_(K8) = 1 is proved by
explicit generators for all 49 prime ideals of norm ≤ 258
(Minkowski bound 257.7). A third unit
u₃ = −1+2z−2z²+2z³−z⁴+1/2z⁵+1/2z⁶ completes
{u₁, u₂, u₃} with regulator ≈ 86.505, and saturation
modulo squares is proved, so
𝒪_(K8)ˣ/(𝒪_(K8)ˣ)² is generated by
{−1, u₁, u₂, u₃}.

**Not yet verified:** the Coleman integral values (the claimed
(2,1,1) mod 3 direction must be L/3 mod 3 by valuation, and a
genuine Kedlaya-type computation is needed), the Selmer local kills for
u₃, and hence rank  J(C₄)(ℚ) = 1 itself.
The p = 5 sieve core is formalised in `c4_mod5_sieve.lean` and the
labelled-hypothesis assembly in `h2_n8_chabauty.lean` (checks queued).

### 4.3 The family {Cₜ} and Architecture A

Across C₃, C₄ and a computed C₅ (n = 10, genus 4, claimed
rank 2, class-number certification pending), a uniform structure is
visible. The field K₂ₜ = ℚ[z]/(z²ᵗ⁻¹ + 4(z²ᵗ⁻² + … + 1)) is totally ramified at 2 with uniformizer
π = zᵗ/2; u₁ = −3−z is a universal norm-1 unit with
(−3−z)(z²ᵗ⁻²+…+1) = 1; and the local image
J(Cₜ)(ℚ₂)/2J(Cₜ)(ℚ₂) is trapped in the top
t−1 odd-valuation slots of
𝒪_(K2t,2)ˣ/(𝒪_(K2t,2)ˣ)² ≅ 𝔽₂²ᵗ (the "p = 2 valuation trap", proved on
paper for all t ≥ 2; algebraic core formalised in
`h2_ct_algebra.lean` and `h2_p2_trap_core.lean`, checks queued).
Cyclotomic divisors d ∣ 2t−1, d > 1, contribute independent
generators, suggesting
rank  J(Cₜ)(ℚ) = τ(2t−1) − 1 ≪ g = t−1
(conjectural in general). The obstruction to a uniform-in-t theorem
is controlling Cl(K₂ₜ)[2] and non-cyclotomic units
uniformly in t, for which no method is known; Architecture A
therefore closes fixed exponents one at a time (t = 2 in Lean;
t = 3, 4 mathematically; t = 5 claimed), not the family.

---

## 5. The wall: what remains open

After §§2–4, the entire remaining content of R1.H2 is:

> **The ℓ = 0 wall.** For balanced composite a = AB ≥ 62
> (a ≡ 0, 2 (mod 6), gcd(A,B) = 1) with
> ord_(Cl(𝒪a))(𝔄) = 8m,
> m ≥ 5, prove |Ψ.y| ≥ 2 for the generator Ψ of
> ℜₐ₋₁𝔄²ᵐ𝔅̄²ᵐ —
> equivalently, rule out t = m with Ψ.y = ± 1.

This is an open problem. The solution, if it existed, would sit at the
square-root barrier: α = Ψ/Ψ̄ is a unit-circle
S-unit of height ≈ m log a with
|α − 1| ≈ e^(−m log a), exactly where Liouville/Roth
bounds lose a square root, and with ℓ = 0 there is no power
Φˡ to feed a two-logarithm form. A Laurent (2008) two-log
bound does give the absolute estimate t/m ≤ 20 295
(ℓ ≤ 10 147) independent of a and m — in particular
t ≤ 20 295 on the whole pronic family — but it is vacuous at
ℓ = 0 and is not worth formalising for this problem.

### Dead ends (documented, do not repeat without a new idea)

- **Padé / Runge (the odd-length Track A method).** √(a−1) is
  ramified at 1/a = 0; there is no uniform square-squeeze and no
  base cutoff. This is the fundamental asymmetry with the odd case.
- **Congruence and Jacobi-symbol thinning.** CRT/Hensel obstructions
  have a provable ceiling: admissible residue classes always survive,
  so thinning never closes a leaf.
- **Composite-t descent (Path 2).** For 3 ∣ t the
  ℤ[ω]-quotient (b−ω)/(aˢ−ω) either does
  not divide (composite splitting across conjugate factors) or, when
  it does, reproduces the original equation with no degree drop. For
  2 ∣ t, Eisenstein admissibility thins but never empties
  (e.g. a = 6, 90, 180 survive at n = 8), and 4R₈(a)−3 is
  irreducible, so there is no elliptic quotient.
- **Laurent/Baker two-log bounds.** Bound ℓ absolutely; cannot
  touch ℓ = 0 (§5).
- **Fencepost at k = 3.** The gap family that closes long-vs-long
  cases is a mathematical no-go at the three-digit end.
- **Frey–Ribet–Wiles.** The conductor of a Frey curve attached to
  (a−1)X² + (3a+1) = 4a²ᵐ retains the primes dividing
  (a−1)(3a+1) at exponent 1; level lowering cannot strip them.
- **Bilu–Hanrot–Voutier primitive divisors.** Ψ is not a
  2m-th power in 𝒪ₐ (precisely because
  ord(𝔄) = 8m); passing to the Hilbert class
  field makes it one, but the degree ∼ a grows, while BHV needs
  fixed degree.
- **Effective subspace theorem.** The two-place (A-adic/B-adic)
  configuration is exactly Corvaja–Zannier territory, but Schmidt's
  theorem is ineffective and no effective coupled Padé zero estimate
  is known for this family.

### Candidate routes

1. **Architecture A continued:** fixed-t Chabauty (t = 5, 6, …)
   plus the uniform p = 2 trap; banks exponents, not uniformity.
2. **Sub-reduction submission:** carve a ≤ 60, prime powers,
   non-Wieferich pronic bases, and 8 ∤ ord splits into
   verified leaves, isolating the ℓ = 0, a ≥ 66, m ≥ 5
   wall as the lone open child of R1.H2.R1.
3. **New mathematics** for the ℓ = 0 wall (uniform class-group
   control, effective two-place Padé, or relative primitive divisors);
   none currently exists.

---

## 6. Formalisation status

Checks run serially in the order of `h2_check_queue.md`; each file is
committed before its check and again after a green check, with the
status stated honestly in the commit message.

| File | Content | Status |
|---|---|---|
| `h2_r2_h1.lean` | Theorem 1 (t = 2) | **Lean-green**, standard axioms |
| `h2_free_aligned.lean` | Theorems 2–3 | check 4: 2 errors; patch/restart queued |
| `h2_free_kills.lean` | Theorem 2 (standalone) | check started, no verdict |
| `h2_trackB_engine.lean` | Rule A, aligned core | unchecked assembly |
| `h2_trackB_ruleB.lean` | Rule B, pronic stride | check running, log empty |
| `h2_trackB_helpers.lean` | GCD/Bézout glue, split dispatch | unchecked |
| `h2_trackB_closed.lean` | Theorem 4 (a ≤ 60) | assembly built, check queued |
| `c3_mod13_sieve.lean` | t = 3 orbit sieve, tail bound | check queued |
| `h2_n6_chabauty.lean` | t = 3 certificates + labelled hypotheses | check queued; Jacobian-order table superseded, correction required |
| `c4_mod5_sieve.lean` | t = 4 orbit sieve, tail bound | check queued |
| `h2_n8_chabauty.lean` | t = 4 certificates + labelled hypotheses | check queued |
| `h2_ct_algebra.lean` | Cₜ algebraic identities | check queued |
| `h2_p2_trap_core.lean` | p = 2 trap arithmetic core | check queued |

Supporting files: `h2_plan.md` (done / remaining / dead ends, including
the C₄ audit certificates), `h2_check_queue.md` (serial check
order), `gen_h2_trackB_certs.py` (certificate generator).

## 7. Summary

Proved in Lean: t = 2. Proved mathematically, formalisation in
progress: the universal free kills, the aligned/prime-power collapse,
Track B closure of all bases a ≤ 60, and the fixed-exponent
Chabauty analyses at t = 3 and (modulo Coleman verification) t = 4.
Open: large balanced composite bases at ℓ = 0 (t = m ≥ 5),
which no current method — Padé, congruence thinning, descent,
linear forms in logarithms, modularity, or primitive divisors —
reaches. The even-length case R1.H2 is therefore **not closed**; this
branch documents exactly how far the reduction goes and where the
wall stands.

## References

- Y. Bugeaud, T. N. Shorey, *On the number of solutions of the
  generalized Ramanujan–Nagell equation*, J. Reine Angew. Math. 539
  (2001).
- P. Corvaja, U. Zannier, *Some new applications of the subspace
  theorem*, Compositio Math. 131 (2003).
- M. Laurent, *Linear forms in two logarithms and interpolation
  determinants*, Acta Arith. 133 (2008); Cor. 2, Table 1.
- R. L. Miller et al., Chabauty–Coleman method; M. Stoll,
  *Chabauty without the Mordell–Weil group*, and uniform Chabauty
  (Katz–Rabinoff–Zureick-Brown, 2016).
- Bilu, Hanrot, Voutier, *Existence of primitive divisors of Lucas
  and Lehmer numbers*, J. Reine Angew. Math. 539 (2001).

## Architecture A / C5 (n = 10) — added before check, 2026-12-17

New files, checks pending (queue items 8-10 in `h2_check_queue.md`),
nothing claimed proved until green with standard axioms:

- `c5_mod3_sieve.lean`: explicit 𝔽₃ Cantor arithmetic for
  C₅ (genus 4), D₀=[(0,1)−∞], cyclotomic
  D₃=(u²+u+1,1); `decide` theorems
  ord(D₀)=9, ord(D₃)=36, only
  (0,1),(0,2) among finite 𝔽₃-points in
  ⟨ D₀,D₃⟩. Independent Python verification gives
  |⟨ D₀,D₃⟩|=72, not 36 as claimed in the source
  theory, so the odd-index reduction-image step is flagged open.
- `h2_p2_trap_core.lean`: algebraic core of the uniform p=2
  valuation trap: correct unit identity (−3−z)Sₘ=1−gₘ(z),
  Eisenstein data, slot count 2t−(t−1)−2=t−1, norm congruences.
  Notes `h2_ct_algebra.lean` theorems 2-3 are false as stated.
- `h2_architectureA_hypotheses.lean`: labelled hypotheses (p=2 trap,
  Selmer dimension τ(2t−1)−1, class-group control, Chabauty)
  with elementary consequences; no axioms.
