import Mathlib.Data.ZMod.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Algebra.BigOperators.Intervals
import Mathlib.Data.Nat.GCD.Basic

/-!
# Goormaghtigh H2, Path 1A: the `n = 8` (`t = 4`) Chabauty curve `C_4`

Desk notation: a solution of `x ^ 2 + x + 1 = repunit y 8` with `y ≥ 2`
(Jay's notation: small base `a = y`, length `2t = 8`, so `t = 4`) gives a
rational point on the genus-3 curve

  `C₄ : x ^ 2 + x = y ^ 7 + y ^ 6 + y ^ 5 + y ^ 4 + y ^ 3 + y ^ 2 + y`,

monic model `v ^ 2 = F8(u)`, `u = 4y`, `v = 64 * (2x + 1)`,
`F8(u) = u^7 + 4u^6 + 16u^5 + 64u^4 + 256u^3 + 1024u^2 + 4096u + 4096`,
`D₀ = [(0, 64) - ∞]`.

Jay's argument (2026-12-17) claims `rank J(C₄)(ℚ) = 1 < g = 3`, a
one-prime (`p = 5`) Chabauty–Coleman closure, with the mod-5 orbit sieve
proved separately in `c4_mod5_sieve.lean` (`ord₅ D₀ = 53`, only
`∞ , (0,4), (0,1)` in the orbit).  Mathlib has no genus-3 Jacobian, no
2-descent/Selmer group for it, and no Chabauty–Coleman theorem, so this
file separates three honestly labelled layers:

1. **Verified finite certificates** (proved here, standard axioms only):
   discriminant factorisations, exact `#C₄(𝔽_p)` for `p ∈ {2,3,5,7}`
   (`3, 4, 5, 10`), `gcd(11, 32) = 1` with its elementary torsion
   consequence, evaluations of the reciprocal septic
   `g₈(z) = z⁷ + 4z⁶ + 4z⁵ + 4z⁴ + 4z³ + 4z² + 4z + 4` behind
   `N(u₁) = 1` (`u₁ = -3 - z`), and the bad-prime finite data at `23`
   (double root `z ≡ 6`, `u₁(6) ≡ 14` a nonsquare) and at `282809`
   (double root `z ≡ 176753`, `u₁ ≡ 106053`).
   The Jacobian orders `#J(𝔽_p) = 11, 32, 106, 490` were verified
   externally by exact `N₁, N₂, N₃` point counts (audit 2026-12-17);
   deriving them in Lean needs the genus-3 `L_p` formula, so they enter
   layer 2 as labelled inputs, not as proved facts here.

2. **Labelled hypotheses** (`ChabautyHypothesesN8` — NOT proved, NOT
   axioms): Jacobian orders / torsion divisibility, class number
   `h_{K₈} = 1` for `K₈ = ℚ[z]/(g₈)` (**pending mechanical
   `bnfcertify`; the analytic value `1.0001` is not a proof**), integral
   basis and fundamental units `u₁, u₂, u₃` with 2-saturation and the
   `p = 2` local kills, exact `dim Sel⁽²⁾ = 1`, `rank ≤ dim Sel⁽²⁾`,
   odd index `[J(ℚ) : ℤ D₀]`, reduction image at `5` equal to
   `⟨D₀ mod 5⟩` (the orbit itself is proved in `c4_mod5_sieve.lean`),
   the Coleman integral direction `(L₀,L₁,L₂) ≡ (2,2,3) (mod 5)` with
   cross-check `2L(53D₀) = L(106D₀)` to `5¹⁴`, an annihilating
   differential with `c₀, c₂ ≢ 0 (mod 5)`, and the Chabauty conclusion.

3. **Elementary consequences**: `rank = 1 < 3`, affine rational points
   contained in `{(0,0), (0,-1)}`, hence no `n = 8` solution among the
   supplied rational points.  Nothing here closes `n = 8`
   unconditionally until layer 2 is formalised.
-/

namespace GoormaghtighH2N8

/-- Local repunit, matching `Goormaghtigh.repunit`. -/
def repunit (a n : ℕ) : ℕ := ∑ i ∈ Finset.range n, a ^ i

/-- Right side of `C₄ : x² + x = h y`, over any ring. -/
def h {R : Type*} [CommRing R] (y : R) : R :=
  y ^ 7 + y ^ 6 + y ^ 5 + y ^ 4 + y ^ 3 + y ^ 2 + y

/-- Reciprocal septic `g₈` defining `K₈ = ℚ[z]/(g₈)` in the 2-descent. -/
def g8 {R : Type*} [CommRing R] (z : R) : R :=
  z ^ 7 + 4 * z ^ 6 + 4 * z ^ 5 + 4 * z ^ 4 + 4 * z ^ 3 + 4 * z ^ 2
    + 4 * z + 4

theorem repunit_eight (y : ℕ) :
    repunit y 8 = y ^ 7 + y ^ 6 + y ^ 5 + y ^ 4 + y ^ 3 + y ^ 2 + y + 1 := by
  simp [repunit, Finset.sum_range_succ]
  ring

/-- A putative `n = 8` solution lies on `C₄`. -/
theorem curve_of_repunit_eight {x y : ℕ}
    (hsol : x ^ 2 + x + 1 = repunit y 8) :
    (x : ℤ) ^ 2 + x = h (y : ℤ) := by
  rw [repunit_eight] at hsol
  have hsolZ : (x : ℤ) ^ 2 + x + 1
      = (y : ℤ) ^ 7 + y ^ 6 + y ^ 5 + y ^ 4 + y ^ 3 + y ^ 2 + y + 1 := by
    exact_mod_cast hsol
  unfold h
  linarith

theorem known_points_on_curve :
    (0 : ℤ) ^ 2 + 0 = h 0 ∧ (-1 : ℤ) ^ 2 + (-1) = h 0 := by
  norm_num [h]

/-! ## Layer 1a: discriminant factorisations -/

/-- `disc(F8) = -2¹² · 23 · 282809` as an integer identity; the
identification of the left side with the polynomial discriminant is
layer 2.  Smooth at `2` (`2x + 1 = 1` in `ZMod 2`), so the odd bad
primes are `23` and `282809`, each to valuation `1`. -/
theorem disc_value_factorisation : -(2 ^ 12 * 23 * 282809 : ℤ)
    = -26642870272 := by norm_num

/-- Field discriminant value `d_{K₈} = -2⁶ · 23 · 282809`. -/
theorem field_disc_value : -(2 ^ 6 * 23 * 282809 : ℤ) = -416294848 := by
  norm_num

theorem smooth_at_two : ∀ x : ZMod 2, 2 * x + 1 = 1 := by decide

/-! ## Layer 1b: exact point counts `#C₄(𝔽_p)`, `p ∈ {2,3,5,7}` -/

def affineCountFp (p : ℕ) : ℕ :=
  ((List.range p).product (List.range p)).countP fun q =>
    (q.1 ^ 2 + q.1) % p
      = (q.2 ^ 7 + q.2 ^ 6 + q.2 ^ 5 + q.2 ^ 4 + q.2 ^ 3 + q.2 ^ 2
        + q.2) % p

theorem count_fp_two : affineCountFp 2 + 1 = 3 := by decide +kernel
theorem count_fp_three : affineCountFp 3 + 1 = 4 := by decide +kernel
theorem count_fp_five : affineCountFp 5 + 1 = 5 := by decide +kernel
theorem count_fp_seven : affineCountFp 7 + 1 = 10 := by decide +kernel

/-! ## Layer 1c: torsion arithmetic

`#J(C₄)(𝔽₂) = 11`, `#J(C₄)(𝔽₃) = 32` (externally verified, layer 2);
their gcd is `1`, so any torsion order dividing both is `1`. -/

theorem gcd_jac_orders : Nat.gcd 11 32 = 1 := by decide

theorem torsion_trivial_of_dvd {T : ℕ} (h11 : T ∣ 11) (h32 : T ∣ 32) :
    T = 1 := by
  have h1 : T ∣ Nat.gcd 11 32 := Nat.dvd_gcd h11 h32
  rw [gcd_jac_orders] at h1
  exact Nat.eq_one_of_dvd_one h1

/-- `#J(C₄)(𝔽₅) = 106 = 2 · 53` and `ord₅(D₀) = 53`
(`c4_mod5_sieve.lean`): the index arithmetic behind the reduction-image
claim, given odd `[J(ℚ) : ℤ D₀]` (layer 2). -/
theorem jac_order_five_factorisation : 106 = 2 * 53 := by norm_num

/-! ## Layer 1d: unit / bad-prime finite data -/

/-- Evaluations behind `N(u₁) = N(-3-z) = 1`, `N(-1-z) = 3`, `N(z) = -4`
in `K₈` (norm identification itself is layer 2). -/
theorem g8_evaluations : g8 (-3 : ℤ) = 1 ∧ g8 (-1 : ℤ) = 3
    ∧ g8 (0 : ℤ) = 4 := by norm_num [g8]

/-- Bad prime `23`: double root `z ≡ 6`, simple root `z ≡ 7`. -/
theorem g8_six_mod_23 : g8 (6 : ZMod 23) = 0 := by decide
theorem g8_deriv_six_mod_23 :
    7 * (6 : ZMod 23) ^ 6 + 24 * 6 ^ 5 + 20 * 6 ^ 4 + 16 * 6 ^ 3
      + 12 * 6 ^ 2 + 8 * 6 + 4 = 0 := by decide
theorem g8_seven_mod_23 : g8 (7 : ZMod 23) = 0 := by decide

/-- `u₁(6) = -9 ≡ 14 (mod 23)`, a nonsquare: `(14/23) = -1`. -/
theorem u1_at_six_mod_23 : (-3 - 6 : ZMod 23) = 14 := by decide
theorem nonsquare_fourteen_mod_23 : ∀ a : ZMod 23, a ^ 2 ≠ 14 := by decide

/-- Bad prime `282809`: double root `z ≡ 176753`, `u₁ ≡ 106053`.
The Legendre claim `(106053/282809) = -1` is layer 2 (externally
verified by Euler criterion); the root equations are checked here as
integer congruences. -/
theorem g8_root_mod_282809 : g8 (176753 : ℤ) % 282809 = 0 := by
  norm_num [g8]
theorem u1_at_root_mod_282809 : (-3 - 176753 : ℤ) % 282809 = 106053 := by
  norm_num

/-! ## Layer 2: labelled hypotheses (NOT proved, NOT axioms) -/

structure ChabautyHypothesesN8 where
  /-- Jacobian orders `#J(C₄)(𝔽_p) = 11, 32, 106, 490` for
  `p = 2, 3, 5, 7`, as externally verified exact values. -/
  jac_orders : ℕ × ℕ × ℕ × ℕ
  jac_orders_eq : jac_orders = (11, 32, 106, 490)
  /-- `rank J(C₄)(ℚ)`, supplied by the descent. -/
  rank : ℕ
  rank_ge_one : 1 ≤ rank
  /-- `dim_{𝔽₂} Sel⁽²⁾(J(C₄)/ℚ)`, supplied by the exact 2-Selmer
  computation: `h_{K₈} = 1` (PENDING `bnfcertify`; analytic value
  `1.0001` is not a proof), integral basis
  `{1, z, z², z³, z⁴/2, z⁵/2, z⁶/2}`, fundamental units
  `u₁ = -3-z`, `u₂ = 1+z+z²+z³+(z⁴+z⁵+z⁶)/2`,
  `u₃ = 3+4z+4z²+7z³+(16z⁴+7z⁵+z⁶)/2`, 2-saturation, `p = 2` local
  kills of all non-`u₁` unit classes, bad primes `23, 282809`
  eliminated by even valuation. -/
  selmer_dim : ℕ
  selmer_dim_eq_one : selmer_dim = 1
  rank_le_selmer : rank ≤ selmer_dim
  /-- Index `[J(ℚ) : ℤ D₀]`, odd by `dim Sel⁽²⁾ = 1`. -/
  index : ℕ
  index_odd : Odd index
  /-- Reduction image at `5` is `⟨D₀ mod 5⟩` (orbit proved in
  `c4_mod5_sieve.lean`: order `53`, only `∞, (0,4), (0,1)`), and the
  Coleman direction is `(2,2,3) mod 5` with an annihilating
  differential `c₀, c₂ ≢ 0 (mod 5)`, cross-checked
  `2L(53D₀) = L(106D₀) mod 5¹⁴`.  Packaged as the Chabauty conclusion: -/
  rational_points : Set (ℤ × ℤ)
  rational_points_on_curve :
    ∀ q ∈ rational_points, q.1 ^ 2 + q.1 = h q.2
  chabauty : rank < 3 → rational_points ⊆ {(0, 0), (0, -1)}

/-! ## Layer 3: elementary consequences of layers 1+2 -/

theorem rank_eq_one (H : ChabautyHypothesesN8) : H.rank = 1 :=
  Nat.le_antisymm
    (H.selmer_dim_eq_one ▸ H.rank_le_selmer) H.rank_ge_one

theorem rank_lt_genus (H : ChabautyHypothesesN8) : H.rank < 3 := by
  rw [rank_eq_one H]; norm_num

theorem rational_points_subset (H : ChabautyHypothesesN8) :
    H.rational_points ⊆ {(0, 0), (0, -1)} :=
  H.chabauty (rank_lt_genus H)

/-- Conditional `n = 8` closure: assuming the labelled hypotheses, no
solution of `x ^ 2 + x + 1 = repunit y 8` with `y ≥ 2` exists among the
supplied rational points.  Unconditional closure awaits layer 2
(in particular `bnfcertify` for `h_{K₈} = 1`). -/
theorem no_repunit_eight_solution (H : ChabautyHypothesesN8)
    {x y : ℕ} (hy : 2 ≤ y)
    (hmem : ((x : ℤ), (y : ℤ)) ∈ H.rational_points) :
    x ^ 2 + x + 1 ≠ repunit y 8 := by
  intro _
  have hsub := rational_points_subset H hmem
  simp only [Set.mem_insert_iff, Set.mem_singleton_iff, Prod.mk.injEq]
    at hsub
  rcases hsub with ⟨-, hy0⟩ | ⟨-, hy0⟩ <;> omega

#print axioms count_fp_seven
#print axioms torsion_trivial_of_dvd
#print axioms no_repunit_eight_solution

end GoormaghtighH2N8
