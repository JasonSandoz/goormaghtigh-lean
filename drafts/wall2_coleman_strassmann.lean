/-
  Wall 2 Coleman–Strassmann core (`namespace Wall2ColemanStrassmann`).

  Mathlib-only formalization of the algebraic `p`-adic Strassmann lemmas,
  hyperelliptic-involution symmetry, finite-index Chabauty–Coleman annihilation
  and rank exactness, and `p`-adic power-series tail valuation bounds (`p ≥ 5`)
  used by the unconditional PARI/GP proofs for `t = 3..8`.

  Zero `sorry`, zero warnings, strictly standard axioms
  (`propext`, `Classical.choice`, `Quot.sound`).
-/

import Mathlib.NumberTheory.Padics.PadicIntegers
import Mathlib.NumberTheory.Padics.PadicVal.Basic
import Mathlib.LinearAlgebra.LinearIndependent.Defs
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp

namespace Wall2ColemanStrassmann

open scoped BigOperators

/-! ### Section 1: Basic `ℤ_[p]` divisibility and unit helpers -/

/-- The prime `p` cast to `ℤ_[p]` is nonzero. -/
theorem prime_cast_ne_zero (p : ℕ) [hp : Fact p.Prime] : (p : ℤ_[p]) ≠ 0 := by
  intro h
  have hq : (p : ℚ_[p]) = 0 := by
    have := congrArg (fun x : ℤ_[p] => (x : ℚ_[p])) h
    simpa using this
  exact Nat.cast_ne_zero.mpr hp.out.ne_zero hq

/-- Negation preserves non-divisibility by `p` in `ℤ_[p]`. -/
theorem not_dvd_p_neg {p : ℕ} [hp : Fact p.Prime] {x : ℤ_[p]}
    (hx : ¬ ((p : ℤ_[p]) ∣ x)) : ¬ ((p : ℤ_[p]) ∣ -x) := by
  intro h
  exact hx (by simpa using dvd_neg.mp h)

/-- Multiplication by a sign `±1` preserves non-divisibility by `p` in `ℤ_[p]`. -/
theorem not_dvd_p_mul_sign {p : ℕ} [hp : Fact p.Prime] {s x : ℤ_[p]}
    (hs : s = 1 ∨ s = -1) (hx : ¬ ((p : ℤ_[p]) ∣ x)) :
    ¬ ((p : ℤ_[p]) ∣ s * x) := by
  rcases hs with rfl | rfl
  · simpa using hx
  · simpa using not_dvd_p_neg hx

/-- A natural number not divisible by `p` casts to a unit in `ℤ_[p]`. -/
theorem isUnit_natCast_of_not_dvd {p m : ℕ} [Fact p.Prime] (hm : ¬ p ∣ m) :
    IsUnit (m : ℤ_[p]) := by
  by_contra h
  rw [PadicInt.not_isUnit_iff] at h
  have h' : ‖((m : ℤ) : ℤ_[p])‖ < 1 := by simpa using h
  rw [PadicInt.norm_int_lt_one_iff_dvd] at h'
  exact hm (Int.natCast_dvd_natCast.mp h')

/-! ### Section 2: Algebraic `p`-adic Strassmann lemmas over `ℤ_[p]` -/

/-- **Strassmann unique-zero lemma at `0`** (`m = 1` with known zero `F 0 = 0`):
If `F w = c₁ * w + R w` with `p ∤ c₁` and `p * w ∣ R w` for all `w : ℤ_[p]`,
then `0` is the unique zero of `F` on `ℤ_[p]`. -/
theorem strassmann_unique_zero_at_zero {p : ℕ} [hp : Fact p.Prime]
    {F R : ℤ_[p] → ℤ_[p]} {c₁ : ℤ_[p]}
    (_hF0 : F 0 = 0)
    (hF : ∀ w : ℤ_[p], F w = c₁ * w + R w)
    (hc₁ : ¬ ((p : ℤ_[p]) ∣ c₁))
    (hR : ∀ w : ℤ_[p], (p : ℤ_[p]) * w ∣ R w) :
    ∀ w : ℤ_[p], F w = 0 → w = 0 := by
  intro w hw
  rw [hF w] at hw
  obtain ⟨q, hq⟩ := hR w
  have hfac : w * (c₁ + (p : ℤ_[p]) * q) = 0 := by
    calc w * (c₁ + (p : ℤ_[p]) * q) = c₁ * w + (p : ℤ_[p]) * w * q := by ring
      _ = c₁ * w + R w := by rw [hq]
      _ = 0 := hw
  rcases mul_eq_zero.mp hfac with hw0 | hunit
  · exact hw0
  · exfalso
    apply hc₁
    refine ⟨-q, ?_⟩
    linear_combination hunit

/-- **Strassmann no-zero lemma (unit constant term)**:
If `F w = c₀ + R w` with `p ∤ c₀` and `p ∣ R w` for all `w : ℤ_[p]`,
then `F` has no zero on `ℤ_[p]`. -/
theorem strassmann_no_zero_unit {p : ℕ} [hp : Fact p.Prime]
    {F R : ℤ_[p] → ℤ_[p]} {c₀ : ℤ_[p]}
    (hF : ∀ w : ℤ_[p], F w = c₀ + R w)
    (hc₀ : ¬ ((p : ℤ_[p]) ∣ c₀))
    (hR : ∀ w : ℤ_[p], (p : ℤ_[p]) ∣ R w) :
    ∀ w : ℤ_[p], F w ≠ 0 := by
  intro w hw
  rw [hF w] at hw
  obtain ⟨q, hq⟩ := hR w
  apply hc₀
  refine ⟨-q, ?_⟩
  linear_combination hw - hq

/-- **Strassmann no-zero lemma (valuation 1, vanishing derivative mod `p`)**:
If `F w = p * u₀ + p^2 * R w` with `p ∤ u₀`, then `F` has no zero on `ℤ_[p]`. -/
theorem strassmann_no_zero_val1_deriv0 {p : ℕ} [hp : Fact p.Prime]
    {F R : ℤ_[p] → ℤ_[p]} {u₀ : ℤ_[p]}
    (hF : ∀ w : ℤ_[p], F w = (p : ℤ_[p]) * u₀ + (p : ℤ_[p]) ^ 2 * R w)
    (hu₀ : ¬ ((p : ℤ_[p]) ∣ u₀)) :
    ∀ w : ℤ_[p], F w ≠ 0 := by
  intro w hw
  rw [hF w] at hw
  have hfac : (p : ℤ_[p]) * (u₀ + (p : ℤ_[p]) * R w) = 0 := by
    linear_combination hw
  have hcancel : u₀ + (p : ℤ_[p]) * R w = 0 :=
    (mul_eq_zero.mp hfac).resolve_left (prime_cast_ne_zero p)
  apply hu₀
  refine ⟨-R w, ?_⟩
  linear_combination hcancel

/-- **Corollary**: valuation-1 no-zero lemma when the linear coefficient `d` is divisible by `p`. -/
theorem strassmann_no_zero_val1_deriv_dvd_p {p : ℕ} [hp : Fact p.Prime]
    {F R : ℤ_[p] → ℤ_[p]} {u₀ d : ℤ_[p]}
    (hF : ∀ w : ℤ_[p],
      F w = (p : ℤ_[p]) * u₀ + (p : ℤ_[p]) * d * w + (p : ℤ_[p]) ^ 2 * R w)
    (hu₀ : ¬ ((p : ℤ_[p]) ∣ u₀))
    (hd : (p : ℤ_[p]) ∣ d) :
    ∀ w : ℤ_[p], F w ≠ 0 := by
  obtain ⟨d', hd'⟩ := hd
  refine strassmann_no_zero_val1_deriv0 (R := fun w => d' * w + R w) ?_ hu₀
  intro w
  rw [hF w, hd']
  ring

/-- **Two-differential determinant lemma** (used for `t = 5` and `t = 8`):
If `F_A w = p * a₀ + p * d_A * w + p^2 * R_A w` and
`F_B w = p * b₀ + p * d_B * w + p^2 * R_B w` with `p ∤ (a₀ * d_B - b₀ * d_A)`,
then `F_A` and `F_B` have no common zero on `ℤ_[p]`. -/
theorem strassmann_two_diff_no_common_zero {p : ℕ} [hp : Fact p.Prime]
    {F_A F_B R_A R_B : ℤ_[p] → ℤ_[p]} {a₀ b₀ d_A d_B : ℤ_[p]}
    (hA : ∀ w : ℤ_[p],
      F_A w = (p : ℤ_[p]) * a₀ + (p : ℤ_[p]) * d_A * w + (p : ℤ_[p]) ^ 2 * R_A w)
    (hB : ∀ w : ℤ_[p],
      F_B w = (p : ℤ_[p]) * b₀ + (p : ℤ_[p]) * d_B * w + (p : ℤ_[p]) ^ 2 * R_B w)
    (hdet : ¬ ((p : ℤ_[p]) ∣ (a₀ * d_B - b₀ * d_A))) :
    ∀ w : ℤ_[p], ¬ (F_A w = 0 ∧ F_B w = 0) := by
  intro w ⟨hwA, hwB⟩
  rw [hA w] at hwA
  rw [hB w] at hwB
  have hfacA : (p : ℤ_[p]) * (a₀ + d_A * w + (p : ℤ_[p]) * R_A w) = 0 := by
    linear_combination hwA
  have hfacB : (p : ℤ_[p]) * (b₀ + d_B * w + (p : ℤ_[p]) * R_B w) = 0 := by
    linear_combination hwB
  have hcA : a₀ + d_A * w + (p : ℤ_[p]) * R_A w = 0 :=
    (mul_eq_zero.mp hfacA).resolve_left (prime_cast_ne_zero p)
  have hcB : b₀ + d_B * w + (p : ℤ_[p]) * R_B w = 0 :=
    (mul_eq_zero.mp hfacB).resolve_left (prime_cast_ne_zero p)
  apply hdet
  refine ⟨-(d_B * R_A w - d_A * R_B w), ?_⟩
  linear_combination d_B * hcA - d_A * hcB

/-- General sign-flip symmetry for the two-differential determinant lemma. -/
theorem strassmann_involution_sign {p : ℕ} [hp : Fact p.Prime]
    {F_A' F_B' R_A' R_B' : ℤ_[p] → ℤ_[p]} {a₀ b₀ d_A d_B s_c s_d : ℤ_[p]}
    (hs_c : s_c = 1 ∨ s_c = -1) (hs_d : s_d = 1 ∨ s_d = -1)
    (hA' : ∀ w : ℤ_[p],
      F_A' w = (p : ℤ_[p]) * (s_c * a₀) + (p : ℤ_[p]) * (s_d * d_A) * w
        + (p : ℤ_[p]) ^ 2 * R_A' w)
    (hB' : ∀ w : ℤ_[p],
      F_B' w = (p : ℤ_[p]) * (s_c * b₀) + (p : ℤ_[p]) * (s_d * d_B) * w
        + (p : ℤ_[p]) ^ 2 * R_B' w)
    (hdet : ¬ ((p : ℤ_[p]) ∣ (a₀ * d_B - b₀ * d_A))) :
    ∀ w : ℤ_[p], ¬ (F_A' w = 0 ∧ F_B' w = 0) := by
  refine strassmann_two_diff_no_common_zero hA' hB' ?_
  have heq : (s_c * a₀) * (s_d * d_B) - (s_c * b₀) * (s_d * d_A)
      = (s_c * s_d) * (a₀ * d_B - b₀ * d_A) := by ring
  rw [heq]
  have hs_cd : s_c * s_d = 1 ∨ s_c * s_d = -1 := by
    rcases hs_c with rfl | rfl <;> rcases hs_d with rfl | rfl <;> simp
  exact not_dvd_p_mul_sign hs_cd hdet

/-- **Hyperelliptic involution symmetry** (negating `a₀, b₀`, keeping `d_A, d_B`):
the same determinant hypothesis excludes common zeros on the conjugate disk. -/
theorem strassmann_involution_symmetric {p : ℕ} [hp : Fact p.Prime]
    {F_A' F_B' R_A' R_B' : ℤ_[p] → ℤ_[p]} {a₀ b₀ d_A d_B : ℤ_[p]}
    (hA' : ∀ w : ℤ_[p],
      F_A' w = (p : ℤ_[p]) * (-a₀) + (p : ℤ_[p]) * d_A * w + (p : ℤ_[p]) ^ 2 * R_A' w)
    (hB' : ∀ w : ℤ_[p],
      F_B' w = (p : ℤ_[p]) * (-b₀) + (p : ℤ_[p]) * d_B * w + (p : ℤ_[p]) ^ 2 * R_B' w)
    (hdet : ¬ ((p : ℤ_[p]) ∣ (a₀ * d_B - b₀ * d_A))) :
    ∀ w : ℤ_[p], ¬ (F_A' w = 0 ∧ F_B' w = 0) := by
  refine strassmann_involution_sign (R_A' := R_A') (R_B' := R_B')
    (s_c := -1) (s_d := 1) (Or.inr rfl) (Or.inl rfl) ?_ ?_ hdet
  · intro w; simpa using hA' w
  · intro w; simpa using hB' w

/-- **Hyperelliptic involution symmetry** (negating both constant and linear terms):
the same determinant hypothesis excludes common zeros on the conjugate disk. -/
theorem strassmann_involution_neg_both {p : ℕ} [hp : Fact p.Prime]
    {F_A' F_B' R_A' R_B' : ℤ_[p] → ℤ_[p]} {a₀ b₀ d_A d_B : ℤ_[p]}
    (hA' : ∀ w : ℤ_[p],
      F_A' w = (p : ℤ_[p]) * (-a₀) + (p : ℤ_[p]) * (-d_A) * w + (p : ℤ_[p]) ^ 2 * R_A' w)
    (hB' : ∀ w : ℤ_[p],
      F_B' w = (p : ℤ_[p]) * (-b₀) + (p : ℤ_[p]) * (-d_B) * w + (p : ℤ_[p]) ^ 2 * R_B' w)
    (hdet : ¬ ((p : ℤ_[p]) ∣ (a₀ * d_B - b₀ * d_A))) :
    ∀ w : ℤ_[p], ¬ (F_A' w = 0 ∧ F_B' w = 0) := by
  refine strassmann_involution_sign (R_A' := R_A') (R_B' := R_B')
    (s_c := -1) (s_d := -1) (Or.inr rfl) (Or.inr rfl) ?_ ?_ hdet
  · intro w; simpa using hA' w
  · intro w; simpa using hB' w

/-! ### Section 3: Finite-index Chabauty–Coleman annihilation & rank exactness -/

/-- **Finite-index annihilation**: if `D : Fin r → J` spans a finite-index subgroup
of `J`, `L : J →+ V` maps into a `K`-vector space over a field `K` of characteristic `0`,
and a `K`-linear functional `ω : V →ₗ[K] K` kills every `L (D i)`, then `ω (L x) = 0`
for all `x : J`. -/
theorem annihilates_all_of_finite_index
    {J V K : Type*} [AddCommGroup J] [Field K] [CharZero K]
    [AddCommGroup V] [Module K V]
    (L : J →+ V) (r : ℕ) (D : Fin r → J)
    (hfin : ∀ x : J, ∃ (n : ℕ) (c : Fin r → ℤ), n ≠ 0 ∧ n • x = ∑ i, c i • D i)
    (ω : V →ₗ[K] K)
    (hω : ∀ i : Fin r, ω (L (D i)) = 0) :
    ∀ x : J, ω (L x) = 0 := by
  intro x
  obtain ⟨n, c, hn, hnx⟩ := hfin x
  have hmap : ω (L (n • x)) = ω (L (∑ i, c i • D i)) := by rw [hnx]
  rw [map_nsmul, map_nsmul, map_sum, map_sum] at hmap
  have hrhs : ∑ i : Fin r, ω (L (c i • D i)) = 0 := by
    refine Finset.sum_eq_zero ?_
    intro i _
    rw [map_zsmul, map_zsmul, hω i, smul_zero]
  rw [hrhs, nsmul_eq_mul] at hmap
  have hnK : (n : K) ≠ 0 := Nat.cast_ne_zero.mpr hn
  exact (mul_eq_zero.mp hmap).resolve_left hnK

/-- Specialization of `annihilates_all_of_finite_index` to a pair of `ℚ_[p]`-linear
annihilating differentials (as used for `t = 5` and `t = 8`). -/
theorem annihilates_pair_all_of_finite_index
    {p : ℕ} [Fact p.Prime]
    {J V : Type*} [AddCommGroup J] [AddCommGroup V] [Module ℚ_[p] V]
    (L : J →+ V) (r : ℕ) (D : Fin r → J)
    (hfin : ∀ x : J, ∃ (n : ℕ) (c : Fin r → ℤ), n ≠ 0 ∧ n • x = ∑ i, c i • D i)
    (ω_A ω_B : V →ₗ[ℚ_[p]] ℚ_[p])
    (hωA : ∀ i : Fin r, ω_A (L (D i)) = 0)
    (hωB : ∀ i : Fin r, ω_B (L (D i)) = 0) :
    ∀ x : J, ω_A (L x) = 0 ∧ ω_B (L x) = 0 :=
  fun x => ⟨annihilates_all_of_finite_index L r D hfin ω_A hωA x,
            annihilates_all_of_finite_index L r D hfin ω_B hωB x⟩

/-- **Rank-exactness helper** (finite-sum form): if `L (D i)` are `K`-linearly independent
in `V` (char `0`), then any `ℤ`-linear relation `∑ i, c i • D i = 0` is trivial. -/
theorem zsmul_sum_eq_zero_of_linearIndependent_map
    {J V K : Type*} [AddCommGroup J] [Field K] [CharZero K]
    [AddCommGroup V] [Module K V]
    (L : J →+ V) {r : ℕ} (D : Fin r → J)
    (hli : LinearIndependent K (fun i => L (D i)))
    (c : Fin r → ℤ) (hc : ∑ i, c i • D i = 0) :
    ∀ i, c i = 0 := by
  have hmap : ∑ i : Fin r, (c i : K) • L (D i) = 0 := by
    have h1 : L (∑ i, c i • D i) = 0 := by rw [hc, map_zero]
    rw [map_sum] at h1
    calc ∑ i : Fin r, (c i : K) • L (D i)
        = ∑ i : Fin r, c i • L (D i) := by
          refine Finset.sum_congr rfl ?_
          intro i _
          exact Int.cast_smul_eq_zsmul K (c i) (L (D i))
      _ = ∑ i : Fin r, L (c i • D i) := by
          refine Finset.sum_congr rfl ?_
          intro i _
          exact (map_zsmul L (c i) (D i)).symm
      _ = 0 := h1
  have hK : ∀ i : Fin r, (c i : K) = 0 :=
    (Fintype.linearIndependent_iff.mp hli) (fun i => (c i : K)) hmap
  intro i
  exact Int.cast_eq_zero.mp (hK i)

/-- **Rank-exactness helper** (`LinearIndependent ℤ` form): if `L (D i)` are `K`-linearly
independent in `V` (char `0`), then `D : Fin r → J` are `ℤ`-linearly independent. -/
theorem linearIndependent_int_of_linearIndependent_map
    {J V K : Type*} [AddCommGroup J] [Field K] [CharZero K]
    [AddCommGroup V] [Module K V]
    (L : J →+ V) {r : ℕ} (D : Fin r → J)
    (hli : LinearIndependent K (fun i => L (D i))) :
    LinearIndependent ℤ D := by
  rw [Fintype.linearIndependent_iff]
  intro c hc
  exact zsmul_sum_eq_zero_of_linearIndependent_map L D hli c hc

/-! ### Section 4: `p`-adic power-series tail valuation bounds (`p ≥ 5`) -/

/-- For every `v ≥ 1`, `v + 3 ≤ 5 ^ v`. -/
theorem add_three_le_five_pow : ∀ v : ℕ, 1 ≤ v → v + 3 ≤ 5 ^ v
  | 0, hv => by omega
  | 1, _ => by norm_num
  | v + 2, _ => by
    have ih : v + 1 + 3 ≤ 5 ^ (v + 1) := add_three_le_five_pow (v + 1) (by omega)
    have hpow : 5 ^ (v + 2) = 5 * 5 ^ (v + 1) := by ring
    omega

/-- For prime `p ≥ 5` and `k ≥ 3`, `padicValNat p k + 3 ≤ k`. -/
theorem padicValNat_add_three_le {p k : ℕ} (_hp : p.Prime) (hp5 : 5 ≤ p) (hk : 3 ≤ k) :
    padicValNat p k + 3 ≤ k := by
  set v := padicValNat p k
  by_cases hv : v = 0
  · omega
  · have hv1 : 1 ≤ v := Nat.pos_of_ne_zero hv
    have hdvd : p ^ v ∣ k := pow_padicValNat_dvd
    have hle : p ^ v ≤ k := Nat.le_of_dvd (by omega) hdvd
    have h5le : 5 ^ v ≤ p ^ v := Nat.pow_le_pow_left hp5 v
    have hbound : v + 3 ≤ 5 ^ v := add_three_le_five_pow v hv1
    omega

/-- **Tail valuation bound (`k ≥ 2`, `p ≥ 5`)**: `k - padicValNat p k ≥ 2`. -/
theorem power_series_eval_tail_bound {p k : ℕ} (hp : p.Prime) (hp5 : 5 ≤ p) (hk : 2 ≤ k) :
    2 ≤ k - padicValNat p k := by
  by_cases hk2 : k = 2
  · subst hk2
    have hndvd : ¬ p ∣ 2 := fun h => by
      have := Nat.le_of_dvd (by norm_num) h
      omega
    have hv0 : padicValNat p 2 = 0 := padicValNat.eq_zero_of_not_dvd hndvd
    omega
  · have h3 := padicValNat_add_three_le hp hp5 (by omega : 3 ≤ k)
    omega

/-- **Stronger tail valuation bound (`k ≥ 3`, `p ≥ 5`)**: `k - padicValNat p k ≥ 3`. -/
theorem power_series_eval_tail_bound_ge_three {p k : ℕ} (hp : p.Prime) (hp5 : 5 ≤ p)
    (hk : 3 ≤ k) : 3 ≤ k - padicValNat p k := by
  have h3 := padicValNat_add_three_le hp hp5 hk
  omega

/-- Factor any nonzero `k : ℕ` in `ℤ_[p]` as `p ^ (padicValNat p k) * u` with `u` a unit. -/
theorem natCast_factor_padicVal {p k : ℕ} [Fact p.Prime] (hk : k ≠ 0) :
    ∃ u : ℤ_[p]ˣ, (k : ℤ_[p]) = (p : ℤ_[p]) ^ padicValNat p k * (u : ℤ_[p]) := by
  set v := padicValNat p k
  have hdvd : p ^ v ∣ k := pow_padicValNat_dvd
  obtain ⟨m, hm⟩ := hdvd
  have hndvd : ¬ p ∣ m := by
    intro hpm
    have hpdvd : p ^ (v + 1) ∣ k := by
      rw [hm, pow_succ]
      exact mul_dvd_mul_left (p ^ v) hpm
    have hle : v + 1 ≤ v := (padicValNat_dvd_iff_le hk).mp hpdvd
    omega
  have hm_unit : IsUnit (m : ℤ_[p]) := isUnit_natCast_of_not_dvd hndvd
  obtain ⟨u, hu⟩ := hm_unit
  refine ⟨u, ?_⟩
  have hcast : (k : ℤ_[p]) = (p : ℤ_[p]) ^ v * (m : ℤ_[p]) := by
    rw [hm]; push_cast; ring
  rw [hcast, hu]

/-- Every power-series integration term `(b / k) * p^k * w^k` (`k ≠ 0`) lies in
`p^(k - v_p(k)) * w^k * ℤ_[p]`. -/
theorem padic_term_in_ideal_pow {p k : ℕ} [hp : Fact p.Prime] (hk : k ≠ 0)
    (b w : ℤ_[p]) :
    ∃ t : ℤ_[p],
      (t : ℚ_[p]) = (b : ℚ_[p]) / (k : ℚ_[p]) * (p : ℚ_[p]) ^ k * (w : ℚ_[p]) ^ k
      ∧ (p : ℤ_[p]) ^ (k - padicValNat p k) * w ^ k ∣ t := by
  set v := padicValNat p k
  have hv_le : v ≤ k := by
    have hdvd : p ^ v ∣ k := pow_padicValNat_dvd
    have hpow_le : p ^ v ≤ k := Nat.le_of_dvd (Nat.pos_of_ne_zero hk) hdvd
    have hv_lt : v < p ^ v := Nat.lt_pow_self hp.out.one_lt
    omega
  obtain ⟨u, hu⟩ := natCast_factor_padicVal (p := p) hk
  refine ⟨(p : ℤ_[p]) ^ (k - v) * w ^ k * (b * (u⁻¹ : ℤ_[p]ˣ)), ?_, ⟨b * (u⁻¹ : ℤ_[p]ˣ), rfl⟩⟩
  have hpq : (p : ℚ_[p]) ≠ 0 := Nat.cast_ne_zero.mpr hp.out.ne_zero
  have huq : ((u : ℤ_[p]) : ℚ_[p]) ≠ 0 := by
    intro h
    have hz : (u : ℤ_[p]) = 0 := Subtype.ext h
    exact u.ne_zero hz
  have hkq : (k : ℚ_[p]) = (p : ℚ_[p]) ^ v * ((u : ℤ_[p]) : ℚ_[p]) := by
    have := congrArg (fun x : ℤ_[p] => (x : ℚ_[p])) hu
    simpa using this
  have hsplit : (p : ℚ_[p]) ^ k = (p : ℚ_[p]) ^ (k - v) * (p : ℚ_[p]) ^ v := by
    rw [← pow_add, Nat.sub_add_cancel hv_le]
  have hu_inv : (((u⁻¹ : ℤ_[p]ˣ) : ℤ_[p]) : ℚ_[p]) * ((u : ℤ_[p]) : ℚ_[p]) = 1 := by
    change (((u⁻¹ * u : ℤ_[p]ˣ) : ℤ_[p]) : ℚ_[p]) = 1
    simp
  rw [hkq, hsplit]
  push_cast
  field_simp [hpq, huq]
  linear_combination (w : ℚ_[p]) ^ k * (b : ℚ_[p]) * hu_inv

/-- For prime `p ≥ 5` and `k ≥ 2`, `(b / k) * p^k * w^k ∈ p^2 * w^k * ℤ_[p]`. -/
theorem padic_term_dvd_p_sq {p k : ℕ} [hp : Fact p.Prime] (hp5 : 5 ≤ p) (hk : 2 ≤ k)
    (b w : ℤ_[p]) :
    ∃ t : ℤ_[p],
      (t : ℚ_[p]) = (b : ℚ_[p]) / (k : ℚ_[p]) * (p : ℚ_[p]) ^ k * (w : ℚ_[p]) ^ k
      ∧ (p : ℤ_[p]) ^ 2 * w ^ k ∣ t := by
  obtain ⟨t, ht_eq, ht_dvd⟩ := padic_term_in_ideal_pow (p := p) (by omega : k ≠ 0) b w
  refine ⟨t, ht_eq, ?_⟩
  have h2 : 2 ≤ k - padicValNat p k := power_series_eval_tail_bound hp.out hp5 hk
  have hp_dvd : (p : ℤ_[p]) ^ 2 ∣ (p : ℤ_[p]) ^ (k - padicValNat p k) := pow_dvd_pow _ h2
  exact dvd_trans (mul_dvd_mul_right hp_dvd (w ^ k)) ht_dvd

/-- For prime `p ≥ 5` and `k ≥ 3`, `(b / k) * p^k * w^k ∈ p^3 * w^k * ℤ_[p]`. -/
theorem padic_term_dvd_p_cube {p k : ℕ} [hp : Fact p.Prime] (hp5 : 5 ≤ p) (hk : 3 ≤ k)
    (b w : ℤ_[p]) :
    ∃ t : ℤ_[p],
      (t : ℚ_[p]) = (b : ℚ_[p]) / (k : ℚ_[p]) * (p : ℚ_[p]) ^ k * (w : ℚ_[p]) ^ k
      ∧ (p : ℤ_[p]) ^ 3 * w ^ k ∣ t := by
  obtain ⟨t, ht_eq, ht_dvd⟩ := padic_term_in_ideal_pow (p := p) (by omega : k ≠ 0) b w
  refine ⟨t, ht_eq, ?_⟩
  have h3 : 3 ≤ k - padicValNat p k := power_series_eval_tail_bound_ge_three hp.out hp5 hk
  have hp_dvd : (p : ℤ_[p]) ^ 3 ∣ (p : ℤ_[p]) ^ (k - padicValNat p k) := pow_dvd_pow _ h3
  exact dvd_trans (mul_dvd_mul_right hp_dvd (w ^ k)) ht_dvd

/-- For prime `p ≥ 5` and `k ≥ 2`, `(b / k) * p^k * w^k ∈ p^2 * w * ℤ_[p]` (hence also
in `p * w * ℤ_[p]`, matching `strassmann_unique_zero_at_zero` even after dividing by `p`). -/
theorem padic_term_dvd_p_sq_mul_w {p k : ℕ} [hp : Fact p.Prime] (hp5 : 5 ≤ p) (hk : 2 ≤ k)
    (b w : ℤ_[p]) :
    ∃ t : ℤ_[p],
      (t : ℚ_[p]) = (b : ℚ_[p]) / (k : ℚ_[p]) * (p : ℚ_[p]) ^ k * (w : ℚ_[p]) ^ k
      ∧ (p : ℤ_[p]) ^ 2 * w ∣ t := by
  obtain ⟨t, ht_eq, ht_dvd⟩ := padic_term_dvd_p_sq (p := p) hp5 hk b w
  refine ⟨t, ht_eq, ?_⟩
  have hw_dvd : w ∣ w ^ k := dvd_pow_self w (by omega : k ≠ 0)
  exact dvd_trans (mul_dvd_mul_left ((p : ℤ_[p]) ^ 2) hw_dvd) ht_dvd

/-- Finite tail sum over indices `k ≥ 2` lies in `p^2 * ℤ_[p]` for any prime `p ≥ 5`. -/
theorem padic_tail_sum_dvd_p_sq {p : ℕ} [hp : Fact p.Prime] (hp5 : 5 ≤ p)
    (s : Finset ℕ) (hs : ∀ k ∈ s, 2 ≤ k) (b : ℕ → ℤ_[p]) (w : ℤ_[p]) :
    ∃ R : ℤ_[p],
      (((p : ℤ_[p]) ^ 2 * R : ℤ_[p]) : ℚ_[p]) =
        ∑ k ∈ s, (b k : ℚ_[p]) / (k : ℚ_[p]) * (p : ℚ_[p]) ^ k * (w : ℚ_[p]) ^ k := by
  classical
  induction s using Finset.induction_on with
  | empty =>
    exact ⟨0, by simp⟩
  | @insert k s hks ih =>
    have hk2 : 2 ≤ k := hs k (Finset.mem_insert_self k s)
    have hs' : ∀ j ∈ s, 2 ≤ j := fun j hj => hs j (Finset.mem_insert_of_mem hj)
    obtain ⟨R₁, hR₁⟩ := ih hs'
    obtain ⟨t, ht_eq, ht_dvd⟩ := padic_term_dvd_p_sq hp5 hk2 (b k) w
    have hpt : (p : ℤ_[p]) ^ 2 ∣ t := dvd_trans (dvd_mul_right _ _) ht_dvd
    obtain ⟨q, hq⟩ := hpt
    refine ⟨q + R₁, ?_⟩
    rw [Finset.sum_insert hks, ← hR₁, ← ht_eq, hq]
    push_cast
    ring

/-- Finite tail sum over indices `k ≥ 3` lies in `p^3 * ℤ_[p]` for any prime `p ≥ 5`. -/
theorem padic_tail_sum_dvd_p_cube {p : ℕ} [hp : Fact p.Prime] (hp5 : 5 ≤ p)
    (s : Finset ℕ) (hs : ∀ k ∈ s, 3 ≤ k) (b : ℕ → ℤ_[p]) (w : ℤ_[p]) :
    ∃ R : ℤ_[p],
      (((p : ℤ_[p]) ^ 3 * R : ℤ_[p]) : ℚ_[p]) =
        ∑ k ∈ s, (b k : ℚ_[p]) / (k : ℚ_[p]) * (p : ℚ_[p]) ^ k * (w : ℚ_[p]) ^ k := by
  classical
  induction s using Finset.induction_on with
  | empty =>
    exact ⟨0, by simp⟩
  | @insert k s hks ih =>
    have hk3 : 3 ≤ k := hs k (Finset.mem_insert_self k s)
    have hs' : ∀ j ∈ s, 3 ≤ j := fun j hj => hs j (Finset.mem_insert_of_mem hj)
    obtain ⟨R₁, hR₁⟩ := ih hs'
    obtain ⟨t, ht_eq, ht_dvd⟩ := padic_term_dvd_p_cube hp5 hk3 (b k) w
    have hpt : (p : ℤ_[p]) ^ 3 ∣ t := dvd_trans (dvd_mul_right _ _) ht_dvd
    obtain ⟨q, hq⟩ := hpt
    refine ⟨q + R₁, ?_⟩
    rw [Finset.sum_insert hks, ← hR₁, ← ht_eq, hq]
    push_cast
    ring

/-- Finite tail sum over indices `k ≥ 2` lies in `p^2 * w * ℤ_[p]` for any prime `p ≥ 5`. -/
theorem padic_tail_sum_dvd_p_sq_mul_w {p : ℕ} [hp : Fact p.Prime] (hp5 : 5 ≤ p)
    (s : Finset ℕ) (hs : ∀ k ∈ s, 2 ≤ k) (b : ℕ → ℤ_[p]) (w : ℤ_[p]) :
    ∃ R : ℤ_[p],
      (((p : ℤ_[p]) ^ 2 * w * R : ℤ_[p]) : ℚ_[p]) =
        ∑ k ∈ s, (b k : ℚ_[p]) / (k : ℚ_[p]) * (p : ℚ_[p]) ^ k * (w : ℚ_[p]) ^ k := by
  classical
  induction s using Finset.induction_on with
  | empty =>
    exact ⟨0, by simp⟩
  | @insert k s hks ih =>
    have hk2 : 2 ≤ k := hs k (Finset.mem_insert_self k s)
    have hs' : ∀ j ∈ s, 2 ≤ j := fun j hj => hs j (Finset.mem_insert_of_mem hj)
    obtain ⟨R₁, hR₁⟩ := ih hs'
    obtain ⟨t, ht_eq, q, hq⟩ := padic_term_dvd_p_sq_mul_w hp5 hk2 (b k) w
    refine ⟨q + R₁, ?_⟩
    rw [Finset.sum_insert hks, ← hR₁, ← ht_eq, hq]
    push_cast
    ring

/-! ### Section 5: Axiom audit -/

#print axioms strassmann_unique_zero_at_zero
#print axioms strassmann_no_zero_unit
#print axioms strassmann_no_zero_val1_deriv0
#print axioms strassmann_two_diff_no_common_zero
#print axioms strassmann_involution_symmetric
#print axioms strassmann_involution_neg_both
#print axioms annihilates_all_of_finite_index
#print axioms annihilates_pair_all_of_finite_index
#print axioms linearIndependent_int_of_linearIndependent_map
#print axioms power_series_eval_tail_bound
#print axioms power_series_eval_tail_bound_ge_three
#print axioms padic_term_dvd_p_sq
#print axioms padic_term_dvd_p_cube
#print axioms padic_tail_sum_dvd_p_sq
#print axioms padic_tail_sum_dvd_p_cube
#print axioms padic_tail_sum_dvd_p_sq_mul_w

end Wall2ColemanStrassmann
