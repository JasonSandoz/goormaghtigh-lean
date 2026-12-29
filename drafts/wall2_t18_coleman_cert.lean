/-
  Wall 2 concrete t = 18 Chabauty-Coleman certificate (rank 11, p=11, GRH=1)
  (`namespace Wall2T18ColemanCert`).

  Standalone, Mathlib-only Lean 4 formalization.
  Zero `sorry`, zero warnings, strictly standard axioms (`propext`, `Classical.choice`, `Quot.sound`).
-/

import Mathlib.NumberTheory.Padics.PadicIntegers
import Mathlib.NumberTheory.Padics.PadicVal.Basic
import Mathlib.LinearAlgebra.LinearIndependent.Defs
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import Mathlib.LinearAlgebra.Matrix.Block
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.Data.Rat.Defs
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.IntervalCases


namespace Wall2T18ColemanCert

open scoped BigOperators

/-! ### Section 1: Self-contained Strassmann, annihilation, rank, and non-Weierstrass core -/

instance instFactPrime5 : Fact (Nat.Prime 5) := ⟨Nat.prime_five⟩
instance instFactPrime7 : Fact (Nat.Prime 7) := ⟨by decide⟩
instance instFactPrime11 : Fact (Nat.Prime 11) := ⟨by decide⟩

/-- The prime `p` cast to `ℤ_[p]` is nonzero. -/
theorem prime_cast_ne_zero (p : ℕ) [hp : Fact p.Prime] : (p : ℤ_[p]) ≠ 0 := by
  intro h
  have hq : (p : ℚ_[p]) = 0 := by
    have := congrArg (fun x : ℤ_[p] => (x : ℚ_[p])) h
    simpa using this
  exact Nat.cast_ne_zero.mpr hp.out.ne_zero hq

/-- Negation preserves non-divisibility by `p` in `ℤ_[p]`. -/
theorem not_dvd_p_neg {p : ℕ} [Fact p.Prime] {x : ℤ_[p]}
    (hx : ¬ ((p : ℤ_[p]) ∣ x)) : ¬ ((p : ℤ_[p]) ∣ -x) := by
  intro h
  exact hx (by simpa using dvd_neg.mp h)

/-- An integer not divisible by `p` is not divisible by `p` in `ℤ_[p]`. -/
theorem not_dvd_p_of_int_not_dvd {p : ℕ} [Fact p.Prime] {a : ℤ}
    (ha : ¬ ((p : ℤ) ∣ a)) : ¬ ((p : ℤ_[p]) ∣ (a : ℤ_[p])) := by
  intro h
  rw [← PadicInt.norm_lt_one_iff_dvd, PadicInt.norm_int_lt_one_iff_dvd] at h
  exact ha h

/-- Lifting non-divisibility by `p` across congruence mod `p` in `ℤ_[p]`. -/
theorem not_dvd_p_of_congr_int {p : ℕ} [Fact p.Prime] {x : ℤ_[p]} {a : ℤ}
    (hcongr : (p : ℤ_[p]) ∣ x - (a : ℤ_[p]))
    (ha : ¬ ((p : ℤ) ∣ a)) : ¬ ((p : ℤ_[p]) ∣ x) := by
  intro hx
  apply not_dvd_p_of_int_not_dvd (p := p) ha
  have hsub : (p : ℤ_[p]) ∣ x - (x - (a : ℤ_[p])) := dvd_sub hx hcongr
  simpa using hsub

/-- Lifting non-divisibility of a 2x2 determinant `a₀*dB - b₀*dA` mod `p` in `ℤ_[p]`. -/
theorem not_dvd_p_det_of_congr {p : ℕ} [Fact p.Prime]
    {a₀ b₀ dA dB : ℤ_[p]} {a₀' b₀' dA' dB' : ℤ}
    (ha : (p : ℤ_[p]) ∣ a₀ - (a₀' : ℤ_[p]))
    (hb : (p : ℤ_[p]) ∣ b₀ - (b₀' : ℤ_[p]))
    (hdA : (p : ℤ_[p]) ∣ dA - (dA' : ℤ_[p]))
    (hdB : (p : ℤ_[p]) ∣ dB - (dB' : ℤ_[p]))
    (hdet : ¬ ((p : ℤ) ∣ a₀' * dB' - b₀' * dA')) :
    ¬ ((p : ℤ_[p]) ∣ a₀ * dB - b₀ * dA) := by
  refine not_dvd_p_of_congr_int (a := a₀' * dB' - b₀' * dA') ?_ hdet
  have hdecomp :
      (a₀ * dB - b₀ * dA) - ((a₀' * dB' - b₀' * dA' : ℤ) : ℤ_[p])
      = (a₀ - (a₀' : ℤ_[p])) * dB + (a₀' : ℤ_[p]) * (dB - (dB' : ℤ_[p]))
        - (b₀ - (b₀' : ℤ_[p])) * dA - (b₀' : ℤ_[p]) * (dA - (dA' : ℤ_[p])) := by
    push_cast; ring
  rw [hdecomp]
  exact dvd_sub
    (dvd_sub
      (dvd_add (dvd_mul_of_dvd_left ha dB) (dvd_mul_of_dvd_right hdB _))
      (dvd_mul_of_dvd_left hb dA))
    (dvd_mul_of_dvd_right hdA _)

/-- **Strassmann unique-zero lemma at `0`** (`m = 1` with known zero `F 0 = 0`). -/
theorem strassmann_unique_zero_at_zero {p : ℕ} [Fact p.Prime]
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

/-- **Strassmann no-zero lemma (valuation 0, unit constant term)**. -/
theorem strassmann_no_zero_unit {p : ℕ} [Fact p.Prime]
    {F R : ℤ_[p] → ℤ_[p]} {u₀ : ℤ_[p]}
    (hF : ∀ w : ℤ_[p], F w = u₀ + (p : ℤ_[p]) * R w)
    (hu₀ : ¬ ((p : ℤ_[p]) ∣ u₀)) :
    ∀ w : ℤ_[p], F w ≠ 0 := by
  intro w hw
  rw [hF w] at hw
  apply hu₀
  refine ⟨-R w, ?_⟩
  linear_combination hw

/-- **Strassmann no-zero lemma (valuation 1, vanishing derivative mod `p`)**. -/
theorem strassmann_no_zero_val1_deriv0 {p : ℕ} [Fact p.Prime]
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

/-- Corollary: valuation-1 no-zero lemma when `p ∣ d`. -/
theorem strassmann_no_zero_val1_deriv_dvd_p {p : ℕ} [Fact p.Prime]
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

/-- **Two-differential Strassmann determinant lemma**. -/
theorem strassmann_two_diff_no_common_zero {p : ℕ} [Fact p.Prime]
    {F_A F_B R_A R_B : ℤ_[p] → ℤ_[p]} {a₀ b₀ d_A d_B : ℤ_[p]}
    (hA : ∀ w : ℤ_[p],
      F_A w = (p : ℤ_[p]) * a₀ + (p : ℤ_[p]) * d_A * w + (p : ℤ_[p]) ^ 2 * R_A w)
    (hB : ∀ w : ℤ_[p],
      F_B w = (p : ℤ_[p]) * b₀ + (p : ℤ_[p]) * d_B * w + (p : ℤ_[p]) ^ 2 * R_B w)
    (hdet : ¬ ((p : ℤ_[p]) ∣ (a₀ * d_B - b₀ * d_A))) :
    ∀ w : ℤ_[p], ¬ (F_A w = 0 ∧ F_B w = 0) := by
  intro w ⟨hwA, hwB⟩
  rw [hA w] at hwA; rw [hB w] at hwB
  have hfacA : (p : ℤ_[p]) * (a₀ + d_A * w + (p : ℤ_[p]) * R_A w) = 0 := by linear_combination hwA
  have hfacB : (p : ℤ_[p]) * (b₀ + d_B * w + (p : ℤ_[p]) * R_B w) = 0 := by linear_combination hwB
  have hcA : a₀ + d_A * w + (p : ℤ_[p]) * R_A w = 0 :=
    (mul_eq_zero.mp hfacA).resolve_left (prime_cast_ne_zero p)
  have hcB : b₀ + d_B * w + (p : ℤ_[p]) * R_B w = 0 :=
    (mul_eq_zero.mp hfacB).resolve_left (prime_cast_ne_zero p)
  apply hdet
  refine ⟨-(d_B * R_A w - d_A * R_B w), ?_⟩
  linear_combination d_B * hcA - d_A * hcB

/-- **Hyperelliptic-involution symmetric determinant lemma** (conjugate disks). -/
theorem strassmann_involution_symmetric {p : ℕ} [Fact p.Prime]
    {F_A' F_B' R_A' R_B' : ℤ_[p] → ℤ_[p]} {a₀ b₀ d_A d_B : ℤ_[p]}
    (hA' : ∀ w : ℤ_[p],
      F_A' w = (p : ℤ_[p]) * (-a₀) + (p : ℤ_[p]) * d_A * w + (p : ℤ_[p]) ^ 2 * R_A' w)
    (hB' : ∀ w : ℤ_[p],
      F_B' w = (p : ℤ_[p]) * (-b₀) + (p : ℤ_[p]) * d_B * w + (p : ℤ_[p]) ^ 2 * R_B' w)
    (hdet : ¬ ((p : ℤ_[p]) ∣ (a₀ * d_B - b₀ * d_A))) :
    ∀ w : ℤ_[p], ¬ (F_A' w = 0 ∧ F_B' w = 0) := by
  refine strassmann_two_diff_no_common_zero hA' hB' ?_
  have heq : (-a₀) * d_B - (-b₀) * d_A = -(a₀ * d_B - b₀ * d_A) := by ring
  rw [heq]; exact not_dvd_p_neg hdet

/-- **Finite-index Chabauty–Coleman annihilation** over any field `K` of char `0`. -/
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
  have hrhs : ∑ i : Fin r, ω (L (c i • D i)) = 0 :=
    Finset.sum_eq_zero fun i _ => by rw [map_zsmul, map_zsmul, hω i, smul_zero]
  rw [hrhs, nsmul_eq_mul] at hmap
  exact (mul_eq_zero.mp hmap).resolve_left (Nat.cast_ne_zero.mpr hn)

/-- **Rank-exactness helper**: `K`-linear independence of `L (D i)` implies `ℤ`-linear
independence of `D`. -/
theorem linearIndependent_int_of_linearIndependent_map
    {J V K : Type*} [AddCommGroup J] [Field K] [CharZero K]
    [AddCommGroup V] [Module K V]
    (L : J →+ V) {r : ℕ} (D : Fin r → J)
    (hli : LinearIndependent K (fun i => L (D i))) :
    LinearIndependent ℤ D := by
  rw [Fintype.linearIndependent_iff]
  intro c hc
  have hmap : ∑ i : Fin r, (c i : K) • L (D i) = 0 := by
    have h1 : L (∑ i, c i • D i) = 0 := by rw [hc, map_zero]
    rw [map_sum] at h1
    calc ∑ i : Fin r, (c i : K) • L (D i)
        = ∑ i : Fin r, c i • L (D i) :=
          Finset.sum_congr rfl fun i _ => Int.cast_smul_eq_zsmul K (c i) (L (D i))
      _ = ∑ i : Fin r, L (c i • D i) :=
          Finset.sum_congr rfl fun i _ => (map_zsmul L (c i) (D i)).symm
      _ = 0 := h1
  intro i
  exact Int.cast_eq_zero.mp ((Fintype.linearIndependent_iff.mp hli) (fun j => (c j : K)) hmap i)

/-- **General `r×r` minor rank-exactness lemma**: if an `r×r` minor of `(L (D i))` has
nonzero determinant over `ℚ_[p]`, then `D : Fin r → J` are `ℤ`-linearly independent. -/
theorem linearIndependent_of_minor_det_ne_zero
    {p g r : ℕ} [Fact p.Prime] {J : Type*} [AddCommGroup J]
    (L : J →+ (Fin g → ℚ_[p])) (D : Fin r → J) (cols : Fin r → Fin g)
    (hdet : (Matrix.of (fun i j : Fin r => L (D i) (cols j))).det ≠ 0) :
    LinearIndependent ℤ D := by
  apply linearIndependent_int_of_linearIndependent_map (K := ℚ_[p]) L D
  let M : Matrix (Fin r) (Fin r) ℚ_[p] := Matrix.of (fun i j => L (D i) (cols j))
  have hM : M.det ≠ 0 := hdet
  rw [Fintype.linearIndependent_iff]
  intro c hc
  have hv : Matrix.vecMul c M = 0 := by
    funext j
    have hj := congrFun hc (cols j)
    simpa [M, Matrix.vecMul, dotProduct] using hj
  have hinv : M * M⁻¹ = 1 := Matrix.mul_nonsing_inv M (isUnit_iff_ne_zero.mpr hM)
  have hc0 : c = 0 := by
    calc c = Matrix.vecMul c (1 : Matrix (Fin r) (Fin r) ℚ_[p]) := by simp
      _ = Matrix.vecMul c (M * M⁻¹) := by rw [hinv]
      _ = Matrix.vecMul (Matrix.vecMul c M) M⁻¹ := (Matrix.vecMul_vecMul c M M⁻¹).symm
      _ = Matrix.vecMul 0 M⁻¹ := by rw [hv]
      _ = 0 := by simp
  intro i
  exact congrFun hc0 i

/-- Elementary 2-divisibility of integers from a power. -/
theorem two_dvd_of_two_dvd_pow {z : ℤ} {n : ℕ} (h : (2 : ℤ) ∣ z ^ n) : (2 : ℤ) ∣ z := by
  have h1 : 2 ∣ (z ^ n).natAbs := Int.ofNat_dvd_left.mp (by simpa using h)
  rw [Int.natAbs_pow] at h1
  exact Int.ofNat_dvd_left.mpr (Nat.prime_two.dvd_of_dvd_pow h1)

/-- **Unconditional non-Weierstrass theorem for all `g ≥ 1`**:
`f_g(u) = 4^(2g) + ∑_{j=1}^{2g+1} 4^(2g+1-j) * u^j ≠ 0` for all `u : ℚ`. -/
def fCurveQ (g : ℕ) (u : ℚ) : ℚ :=
  (4 : ℚ) ^ (2 * g) + ∑ j ∈ Finset.Icc 1 (2 * g + 1), (4 : ℚ) ^ (2 * g + 1 - j) * u ^ j

theorem fCurveQ_ne_zero (g : ℕ) (hg : 1 ≤ g) (u : ℚ) : fCurveQ g u ≠ 0 := by
  intro hu
  set a : ℤ := u.num
  set b : ℤ := (u.den : ℤ)
  have hbQ_ne : (b : ℚ) ≠ 0 := Int.cast_ne_zero.mpr (Int.natCast_ne_zero.mpr u.den_ne_zero)
  have hu_eq : u = (a : ℚ) / (b : ℚ) := (Rat.num_div_den u).symm
  have hhomQ :
      (4 : ℚ) ^ (2 * g) * (b : ℚ) ^ (2 * g + 1)
        + ∑ j ∈ Finset.Icc 1 (2 * g + 1),
            (4 : ℚ) ^ (2 * g + 1 - j) * (a : ℚ) ^ j * (b : ℚ) ^ (2 * g + 1 - j) = 0 := by
    have hmul : fCurveQ g u * (b : ℚ) ^ (2 * g + 1) = 0 := by rw [hu, zero_mul]
    unfold fCurveQ at hmul
    rw [hu_eq, add_mul, Finset.sum_mul] at hmul
    have hsum :
        ∑ j ∈ Finset.Icc 1 (2 * g + 1),
            (4 : ℚ) ^ (2 * g + 1 - j) * ((a : ℚ) / (b : ℚ)) ^ j * (b : ℚ) ^ (2 * g + 1)
          = ∑ j ∈ Finset.Icc 1 (2 * g + 1),
              (4 : ℚ) ^ (2 * g + 1 - j) * (a : ℚ) ^ j * (b : ℚ) ^ (2 * g + 1 - j) := by
      apply Finset.sum_congr rfl
      intro j hj
      have hjle : j ≤ 2 * g + 1 := (Finset.mem_Icc.mp hj).2
      rw [div_pow]
      have hpow : (b : ℚ) ^ (2 * g + 1) = (b : ℚ) ^ j * (b : ℚ) ^ (2 * g + 1 - j) := by
        rw [← pow_add, Nat.add_sub_cancel' hjle]
      rw [hpow]
      field_simp [hbQ_ne]
    rw [hsum] at hmul
    exact hmul
  have hhomZ :
      (4 : ℤ) ^ (2 * g) * b ^ (2 * g + 1)
        + ∑ j ∈ Finset.Icc 1 (2 * g + 1),
            (4 : ℤ) ^ (2 * g + 1 - j) * a ^ j * b ^ (2 * g + 1 - j) = 0 := by
    exact_mod_cast hhomQ
  have hsplit := Finset.add_sum_erase (Finset.Icc 1 (2 * g + 1))
    (fun j => (4 : ℤ) ^ (2 * g + 1 - j) * a ^ j * b ^ (2 * g + 1 - j))
    (Finset.mem_Icc.mpr ⟨by omega, le_rfl⟩)
  rw [← hsplit] at hhomZ
  simp only [Nat.sub_self, pow_zero, one_mul, mul_one] at hhomZ
  -- Step 1: 2 ∣ a
  have h2a_pow : (2 : ℤ) ∣ a ^ (2 * g + 1) := by
    have h4_0 : (2 : ℤ) ∣ (4 : ℤ) ^ (2 * g) * b ^ (2 * g + 1) := by
      have : (2 : ℤ) ∣ (4 : ℤ) ^ (2 * g) := dvd_pow (by decide : (2 : ℤ) ∣ 4) (by omega)
      exact dvd_mul_of_dvd_left this _
    have h4_rest : (2 : ℤ) ∣ ∑ j ∈ (Finset.Icc 1 (2 * g + 1)).erase (2 * g + 1),
        (4 : ℤ) ^ (2 * g + 1 - j) * a ^ j * b ^ (2 * g + 1 - j) := by
      apply Finset.dvd_sum
      intro j hj
      have hne : j ≠ 2 * g + 1 := (Finset.mem_erase.mp hj).1
      have hle : j ≤ 2 * g + 1 := (Finset.mem_Icc.mp (Finset.mem_erase.mp hj).2).2
      have hpos : 2 * g + 1 - j ≠ 0 := by omega
      exact dvd_mul_of_dvd_left
        (dvd_mul_of_dvd_left (dvd_pow (by decide : (2 : ℤ) ∣ 4) hpos) _) _
    have := dvd_neg.mpr (dvd_add h4_0 h4_rest)
    have heq : a ^ (2 * g + 1) =
        -((4 : ℤ) ^ (2 * g) * b ^ (2 * g + 1) +
          ∑ j ∈ (Finset.Icc 1 (2 * g + 1)).erase (2 * g + 1),
            (4 : ℤ) ^ (2 * g + 1 - j) * a ^ j * b ^ (2 * g + 1 - j)) := by linarith
    rwa [← heq] at this
  have h2a : (2 : ℤ) ∣ a := two_dvd_of_two_dvd_pow h2a_pow
  obtain ⟨a₁, ha₁⟩ := h2a
  -- Step 2: 2 ∣ a₁ (so 4 ∣ a)
  have h2a1_pow : (2 : ℤ) ∣ a₁ ^ (2 * g + 1) := by
    have hdiv : (2 : ℤ) ^ (2 * g + 1) * a₁ ^ (2 * g + 1) +
        ((2 : ℤ) ^ (2 * g + 1) * ((2 : ℤ) ^ (2 * g - 1) * b ^ (2 * g + 1)) +
         ∑ j ∈ (Finset.Icc 1 (2 * g + 1)).erase (2 * g + 1),
           (2 : ℤ) ^ (2 * g + 1) *
             ((2 : ℤ) ^ (2 * g + 1 - j) * a₁ ^ j * b ^ (2 * g + 1 - j))) = 0 := by
      have h0 : (4 : ℤ) ^ (2 * g) * b ^ (2 * g + 1) =
          (2 : ℤ) ^ (2 * g + 1) * ((2 : ℤ) ^ (2 * g - 1) * b ^ (2 * g + 1)) := by
        have : (4 : ℤ) ^ (2 * g) = (2 : ℤ) ^ (4 * g) := by
          rw [show (4 : ℤ) = 2 ^ 2 by norm_num, ← pow_mul]; ring_nf
        rw [this, ← mul_assoc, ← pow_add]
        congr 2; omega
      have hs :
          ∑ j ∈ (Finset.Icc 1 (2 * g + 1)).erase (2 * g + 1),
            (4 : ℤ) ^ (2 * g + 1 - j) * a ^ j * b ^ (2 * g + 1 - j)
          = ∑ j ∈ (Finset.Icc 1 (2 * g + 1)).erase (2 * g + 1),
              (2 : ℤ) ^ (2 * g + 1) *
                ((2 : ℤ) ^ (2 * g + 1 - j) * a₁ ^ j * b ^ (2 * g + 1 - j)) := by
        apply Finset.sum_congr rfl
        intro j hj
        have hle : j ≤ 2 * g + 1 := (Finset.mem_Icc.mp (Finset.mem_erase.mp hj).2).2
        rw [ha₁, mul_pow]
        have : (4 : ℤ) ^ (2 * g + 1 - j) = (2 : ℤ) ^ (2 * (2 * g + 1 - j)) := by
          rw [show (4 : ℤ) = 2 ^ 2 by norm_num, ← pow_mul]
        rw [this]
        have hpow_eq : (2 : ℤ) ^ (2 * (2 * g + 1 - j)) * (2 : ℤ) ^ j =
            (2 : ℤ) ^ (2 * g + 1) * (2 : ℤ) ^ (2 * g + 1 - j) := by
          rw [← pow_add, ← pow_add]; congr 1; omega
        calc (2 : ℤ) ^ (2 * (2 * g + 1 - j)) * ((2 : ℤ) ^ j * a₁ ^ j) * b ^ (2 * g + 1 - j)
            = ((2 : ℤ) ^ (2 * (2 * g + 1 - j)) * (2 : ℤ) ^ j) * a₁ ^ j * b ^ (2 * g + 1 - j) := by
              ring
          _ = (2 : ℤ) ^ (2 * g + 1) * (2 : ℤ) ^ (2 * g + 1 - j) * a₁ ^ j * b ^ (2 * g + 1 - j) := by
              rw [hpow_eq]
          _ = (2 : ℤ) ^ (2 * g + 1) *
                ((2 : ℤ) ^ (2 * g + 1 - j) * a₁ ^ j * b ^ (2 * g + 1 - j)) := by ring
      rw [h0, hs] at hhomZ
      rw [ha₁, mul_pow] at hhomZ
      linarith
    rw [← Finset.mul_sum] at hdiv
    have hfac : (2 : ℤ) ^ (2 * g + 1) *
        (a₁ ^ (2 * g + 1) + ((2 : ℤ) ^ (2 * g - 1) * b ^ (2 * g + 1) +
          ∑ j ∈ (Finset.Icc 1 (2 * g + 1)).erase (2 * g + 1),
            (2 : ℤ) ^ (2 * g + 1 - j) * a₁ ^ j * b ^ (2 * g + 1 - j))) = 0 := by
      linarith
    have hzero := (mul_eq_zero.mp hfac).resolve_left (pow_ne_zero _ (by decide))
    have h0d : (2 : ℤ) ∣ (2 : ℤ) ^ (2 * g - 1) * b ^ (2 * g + 1) :=
      dvd_mul_of_dvd_left (dvd_pow_self 2 (by omega)) _
    have hsd : (2 : ℤ) ∣ ∑ j ∈ (Finset.Icc 1 (2 * g + 1)).erase (2 * g + 1),
        (2 : ℤ) ^ (2 * g + 1 - j) * a₁ ^ j * b ^ (2 * g + 1 - j) := by
      apply Finset.dvd_sum
      intro j hj
      have hne : j ≠ 2 * g + 1 := (Finset.mem_erase.mp hj).1
      have hle : j ≤ 2 * g + 1 := (Finset.mem_Icc.mp (Finset.mem_erase.mp hj).2).2
      exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left (dvd_pow_self 2 (by omega)) _) _
    have := dvd_neg.mpr (dvd_add h0d hsd)
    have heq : a₁ ^ (2 * g + 1) =
        -((2 : ℤ) ^ (2 * g - 1) * b ^ (2 * g + 1) +
          ∑ j ∈ (Finset.Icc 1 (2 * g + 1)).erase (2 * g + 1),
            (2 : ℤ) ^ (2 * g + 1 - j) * a₁ ^ j * b ^ (2 * g + 1 - j)) := by linarith
    rwa [← heq] at this
  have h2a1 : (2 : ℤ) ∣ a₁ := two_dvd_of_two_dvd_pow h2a1_pow
  obtain ⟨a₂, ha₂⟩ := h2a1
  have ha4 : a = 4 * a₂ := by rw [ha₁, ha₂]; ring
  -- Step 3: substitute a = 4*a₂, deduce 4 ∣ b^(2g+1), hence 2 ∣ b, contradicting gcd(a,b)=1
  have h2b_pow : (2 : ℤ) ∣ b ^ (2 * g + 1) := by
    have hterm : (4 : ℤ) ^ (2 * g) * (b ^ (2 * g + 1) +
        (4 : ℤ) * (a₂ ^ (2 * g + 1) +
          ∑ j ∈ (Finset.Icc 1 (2 * g + 1)).erase (2 * g + 1),
            a₂ ^ j * b ^ (2 * g + 1 - j))) = 0 := by
      have h1 : a ^ (2 * g + 1) = (4 : ℤ) ^ (2 * g) * ((4 : ℤ) * a₂ ^ (2 * g + 1)) := by
        rw [ha4, mul_pow, show (4 : ℤ) ^ (2 * g + 1) = (4 : ℤ) ^ (2 * g) * 4 by rw [pow_succ]]
        ring
      have h2 : ∑ j ∈ (Finset.Icc 1 (2 * g + 1)).erase (2 * g + 1),
            (4 : ℤ) ^ (2 * g + 1 - j) * a ^ j * b ^ (2 * g + 1 - j)
          = (4 : ℤ) ^ (2 * g) * ((4 : ℤ) * ∑ j ∈ (Finset.Icc 1 (2 * g + 1)).erase (2 * g + 1),
              a₂ ^ j * b ^ (2 * g + 1 - j)) := by
        rw [Finset.mul_sum, Finset.mul_sum]
        apply Finset.sum_congr rfl
        intro j hj
        have hle : j ≤ 2 * g + 1 := (Finset.mem_Icc.mp (Finset.mem_erase.mp hj).2).2
        rw [ha4, mul_pow]
        have h4eq : (4 : ℤ) ^ (2 * g + 1 - j) * (4 : ℤ) ^ j = (4 : ℤ) ^ (2 * g) * 4 := by
          rw [← pow_add, Nat.sub_add_cancel hle, pow_succ]
        calc (4 : ℤ) ^ (2 * g + 1 - j) * ((4 : ℤ) ^ j * a₂ ^ j) * b ^ (2 * g + 1 - j)
            = ((4 : ℤ) ^ (2 * g + 1 - j) * (4 : ℤ) ^ j) * (a₂ ^ j * b ^ (2 * g + 1 - j)) := by ring
          _ = (4 : ℤ) ^ (2 * g) * (4 * (a₂ ^ j * b ^ (2 * g + 1 - j))) := by rw [h4eq]; ring
      rw [h1, h2] at hhomZ
      linarith
    have hzero := (mul_eq_zero.mp hterm).resolve_left (pow_ne_zero _ (by decide))
    refine ⟨-2 * (a₂ ^ (2 * g + 1) +
      ∑ j ∈ (Finset.Icc 1 (2 * g + 1)).erase (2 * g + 1),
        a₂ ^ j * b ^ (2 * g + 1 - j)), ?_⟩
    linarith
  have h2b : (2 : ℤ) ∣ b := two_dvd_of_two_dvd_pow h2b_pow
  have hna : 2 ∣ a.natAbs := Int.natCast_dvd_natCast.mp (by simpa using (show (2 : ℤ) ∣ a from ⟨2 * a₂, by linarith⟩))
  have hnb : 2 ∣ u.den := Int.natCast_dvd_natCast.mp (by simpa [b] using h2b)
  have hgcd : 2 ∣ Nat.gcd a.natAbs u.den := Nat.dvd_gcd hna hnb
  rw [u.reduced] at hgcd
  norm_num at hgcd

/-- Dot product of two integer lists. -/
def dotList : List ℤ → List ℤ → ℤ
  | a :: as, b :: bs => a * b + dotList as bs
  | _, _ => 0

/-- Sum of `Fin n` cast from `ZMod p` polynomial evaluation. -/
def evalMod (p : ℕ) (cs : List ℤ) (u : ZMod p) : ZMod p :=
  match cs with
  | [] => 0
  | c :: rest => (c : ZMod p) + u * evalMod p rest u

theorem evalMod_append (p : ℕ) (a b : List ℤ) (u : ZMod p) :
    evalMod p (a ++ b) u = evalMod p a u + u ^ a.length * evalMod p b u := by
  induction a with
  | nil => simp [evalMod]
  | cons c rest ih => simp [evalMod, ih, pow_succ]; ring


/-! ### Section for `t18` (`C_18`, genus 17, rank 11, `p = 11`, GRH=1 (t18_selmer certify=0)) -/

def t18_fcoeffs : List ℤ := [3, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1]
def t18Mod (u : ZMod 11) : ZMod 11 := evalMod 11 t18_fcoeffs u
def t18JCard11 : ℕ := 710478375001846944
theorem t18_orbit_orders_dvd_card : 177619593750461736 ∣ t18JCard11 ∧ 59206531250153912 ∣ t18JCard11 ∧ 177619593750461736 ∣ t18JCard11 ∧ 59206531250153912 ∣ t18JCard11 ∧ 44404898437615434 ∣ t18JCard11 ∧ 14801632812538478 ∣ t18JCard11 ∧ 29603265625076956 ∣ t18JCard11 ∧ 177619593750461736 ∣ t18JCard11 ∧ 177619593750461736 ∣ t18JCard11 ∧ 2166092606712948 ∣ t18JCard11 ∧ 177619593750461736 ∣ t18JCard11 := by
  unfold t18JCard11; norm_num

def t18AffinePts11 : List (ZMod 11 × ZMod 11) := [(0, 5), (0, 6), (1, 5), (1, 6), (2, 4), (2, 7), (3, 5), (3, 6), (4, 4), (4, 7), (5, 5), (5, 6), (9, 5), (9, 6)]
theorem t18AffinePts11_complete :
    t18AffinePts11.length = 14 ∧
    ∀ u v : ZMod 11, v ^ 2 = t18Mod u ↔ (u, v) ∈ t18AffinePts11 :=
  by
    have heq : ∀ u : ZMod 11, t18Mod u = evalMod 11 [3, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9] u + u ^ 18 * evalMod 11 [5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1] u := fun u => by
      unfold t18Mod t18_fcoeffs
      exact evalMod_append 11 [3, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9] [5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1] u
    exact ⟨by decide, fun u v => by rw [heq u]; fin_cases u <;> fin_cases v <;> decide⟩

theorem t18_known_reduction_11 :
    (17179869184 : ZMod 11) = 5 ∧ (-17179869184 : ZMod 11) = 6 ∧
    ((0 : ZMod 11), (5 : ZMod 11)) ∈ t18AffinePts11 ∧
    ((0 : ZMod 11), (6 : ZMod 11)) ∈ t18AffinePts11 := by decide

/-- Exact `11×11` minor of `L / 11` on 0-indexed cols `[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10]` mod `11` has nonzero determinant. -/
def t18_L1piv : Matrix (Fin 11) (Fin 11) (ZMod 11) :=
  !![2, 10, 1, 3, 7, 9, 8, 10, 3, 6, 10;
    7, 3, 2, 10, 8, 0, 6, 3, 6, 5, 1;
    2, 2, 1, 2, 10, 6, 10, 4, 5, 10, 4;
    4, 2, 8, 1, 1, 10, 4, 10, 10, 8, 5;
    4, 1, 9, 2, 4, 6, 5, 3, 10, 7, 7;
    3, 3, 7, 9, 3, 0, 2, 0, 5, 1, 2;
    3, 4, 0, 6, 0, 4, 3, 7, 10, 5, 10;
    10, 4, 7, 0, 2, 5, 10, 9, 7, 6, 3;
    1, 6, 3, 9, 2, 9, 1, 6, 0, 6, 10;
    9, 2, 8, 8, 1, 5, 4, 0, 6, 1, 10;
    2, 3, 10, 4, 0, 2, 3, 10, 9, 1, 10]
def t18_Emat : Matrix (Fin 11) (Fin 11) (ZMod 11) :=
  !![1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0;
    2, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0;
    4, 8, 1, 0, 0, 0, 0, 0, 0, 0, 0;
    5, 4, 1, 1, 0, 0, 0, 0, 0, 0, 0;
    6, 4, 4, 9, 1, 0, 0, 0, 0, 0, 0;
    1, 10, 2, 2, 3, 0, 1, 0, 0, 0, 0;
    4, 5, 4, 8, 6, 1, 0, 0, 0, 0, 0;
    0, 9, 2, 3, 2, 9, 10, 1, 0, 0, 0;
    10, 3, 6, 3, 9, 4, 10, 1, 1, 0, 0;
    9, 3, 9, 3, 3, 0, 10, 9, 10, 1, 0;
    9, 6, 3, 7, 7, 7, 10, 9, 4, 8, 1]
def t18_Umat : Matrix (Fin 11) (Fin 11) (ZMod 11) :=
  !![2, 10, 1, 3, 7, 9, 8, 10, 3, 6, 10;
    0, 1, 4, 5, 0, 7, 0, 1, 1, 6, 10;
    0, 0, 10, 6, 3, 9, 2, 2, 10, 8, 8;
    0, 0, 0, 3, 1, 6, 1, 10, 10, 2, 8;
    0, 0, 0, 0, 6, 9, 10, 5, 8, 10, 0;
    0, 0, 0, 0, 0, 8, 4, 7, 1, 8, 3;
    0, 0, 0, 0, 0, 0, 1, 4, 9, 9, 2;
    0, 0, 0, 0, 0, 0, 0, 7, 2, 3, 2;
    0, 0, 0, 0, 0, 0, 0, 0, 6, 2, 7;
    0, 0, 0, 0, 0, 0, 0, 0, 0, 6, 6;
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1]
theorem t18_E_mul_L1piv_eq_U : t18_Emat * t18_L1piv = t18_Umat := by
  ext i j; fin_cases i <;> fin_cases j <;> simp [t18_Emat, t18_L1piv, t18_Umat, Matrix.mul_apply, Fin.sum_univ_succ] <;> decide
theorem t18_Umat_upper : t18_Umat.IsUpperTriangular := by
  intro i j hij; fin_cases i <;> fin_cases j <;> simp [t18_Umat] at hij ⊢
theorem t18_Umat_det_ne_zero : t18_Umat.det ≠ 0 := by
  rw [Matrix.det_of_isUpperTriangular t18_Umat_upper]
  simp [t18_Umat, Fin.prod_univ_succ]
  decide
theorem t18_L1piv_det_ne_zero : t18_L1piv.det ≠ 0 := by
  intro h
  apply t18_Umat_det_ne_zero
  rw [← t18_E_mul_L1piv_eq_U, Matrix.det_mul, h, mul_zero]

def t18_L0 : List ℤ := [506, 4466, 11, 4026, 7579, 11715, 13156, 3982, 3300, 1881, 11242, 9218, 1936, 11352, 198, 10472, 5236]
def t18_L1 : List ℤ := [12782, 13101, 3168, 2288, 2387, 847, 66, 7414, 7931, 5258, 13926, 3355, 3234, 7062, 4862, 10549, 13761]
def t18_L2 : List ℤ := [10791, 4983, 9570, 9702, 12815, 1397, 11726, 12144, 3806, 3982, 10208, 1595, 1111, 6886, 12881, 594, 4246]
def t18_L3 : List ℤ := [13596, 1837, 11099, 9691, 1947, 7733, 6578, 3498, 1804, 2629, 55, 8712, 11066, 8965, 6204, 1122, 9867]
def t18_L4 : List ℤ := [2101, 6061, 6028, 5467, 12870, 1518, 14333, 2211, 5918, 7458, 2860, 6006, 5291, 7469, 4455, 8800, 3707]
def t18_L5 : List ℤ := [12254, 5720, 14597, 2640, 13706, 13915, 3652, 6292, 1870, 13442, 8855, 3080, 869, 5214, 4763, 7590, 308]
def t18_L6 : List ℤ := [14069, 12386, 12826, 2002, 3267, 13354, 9713, 14355, 6160, 11792, 715, 5709, 11825, 957, 1397, 10329, 572]
def t18_L7 : List ℤ := [8217, 12870, 440, 8591, 10186, 14212, 5797, 825, 6127, 12287, 12375, 7722, 1133, 2860, 55, 9240, 77]
def t18_L8 : List ℤ := [8965, 10351, 2211, 9779, 12364, 1551, 2189, 8415, 11737, 14102, 6886, 506, 5874, 4895, 6094, 7953, 1309]
def t18_L9 : List ℤ := [6028, 14421, 814, 4202, 10054, 11066, 407, 13794, 2728, 13684, 6039, 11286, 6556, 14410, 9053, 825, 8723]
def t18_L10 : List ℤ := [748, 33, 10274, 5731, 4719, 8008, 1848, 13783, 1188, 10901, 3014, 5247, 11132, 4114, 12474, 3311, 12826]
def t18_w1 : List ℤ := [11019, 11576, 10134, 440, 12968, 8559, 1726, 13172, 5649, 9651, 2710, 1, 0, 0, 0, 0, 0]
def t18_w2 : List ℤ := [6936, 5277, 1619, 9271, 12527, 10981, 5230, 1049, 1205, 61, 730, 0, 1, 0, 0, 0, 0]
def t18_w4 : List ℤ := [11905, 8592, 7026, 12811, 815, 10574, 13468, 7151, 10549, 13417, 3861, 0, 0, 0, 1, 0, 0]
def t18_w5 : List ℤ := [3865, 5164, 5504, 2919, 13799, 6401, 7421, 1604, 6596, 14633, 12446, 0, 0, 0, 0, 1, 0]
def t18_w6 : List ℤ := [8185, 5420, 949, 13789, 11057, 11164, 9744, 1774, 2393, 1030, 8677, 0, 0, 0, 0, 0, 1]
theorem t18_ortho_mod_11_4 :
    (11 : ℤ) ^ 4 ∣ dotList t18_w1 t18_L0 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w1 t18_L1 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w1 t18_L2 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w1 t18_L3 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w1 t18_L4 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w1 t18_L5 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w1 t18_L6 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w1 t18_L7 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w1 t18_L8 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w1 t18_L9 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w1 t18_L10 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w2 t18_L0 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w2 t18_L1 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w2 t18_L2 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w2 t18_L3 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w2 t18_L4 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w2 t18_L5 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w2 t18_L6 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w2 t18_L7 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w2 t18_L8 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w2 t18_L9 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w2 t18_L10 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w4 t18_L0 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w4 t18_L1 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w4 t18_L2 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w4 t18_L3 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w4 t18_L4 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w4 t18_L5 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w4 t18_L6 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w4 t18_L7 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w4 t18_L8 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w4 t18_L9 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w4 t18_L10 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w5 t18_L0 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w5 t18_L1 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w5 t18_L2 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w5 t18_L3 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w5 t18_L4 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w5 t18_L5 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w5 t18_L6 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w5 t18_L7 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w5 t18_L8 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w5 t18_L9 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w5 t18_L10 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w6 t18_L0 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w6 t18_L1 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w6 t18_L2 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w6 t18_L3 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w6 t18_L4 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w6 t18_L5 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w6 t18_L6 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w6 t18_L7 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w6 t18_L8 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w6 t18_L9 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w6 t18_L10 := by
  refine ⟨by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide⟩

theorem t18_unit_oo_int : ¬ ((11 : ℤ) ∣ (1 : ℤ)) := by norm_num
theorem t18_unit_z0_int : ¬ ((11 : ℤ) ∣ (8 : ℤ)) := by norm_num
theorem t18_det_d1_int : ¬ ((11 : ℤ) ∣ ((2 : ℤ) * 8 - (7 : ℤ) * 1)) := by norm_num
theorem t18_det_d2_int : ¬ ((11 : ℤ) ∣ ((3 : ℤ) * 4 - (5 : ℤ) * 8)) := by norm_num
theorem t18_det_d3_int : ¬ ((11 : ℤ) ∣ ((4 : ℤ) * 8 - (7 : ℤ) * 7)) := by norm_num
theorem t18_det_d4_int : ¬ ((11 : ℤ) ∣ ((1 : ℤ) * 10 - (10 : ℤ) * 5)) := by norm_num
theorem t18_unit_d5_int : ¬ ((11 : ℤ) ∣ (7 : ℤ)) := by norm_num
theorem t18_unit_d9_int : ¬ ((11 : ℤ) ∣ (1 : ℤ)) := by norm_num

inductive T18Disk11 | inf | zeroPos | zeroNeg | d1Pos | d1Neg | d2Pos | d2Neg | d3Pos | d3Neg | d4Pos | d4Neg | d5Pos | d5Neg | d9Pos | d9Neg deriving DecidableEq

/-- Minimal explicit obligations for `t18` (`C_18`, genus 17, rank 11, `p = 11`, GRH=1 (t18_selmer certify=0)).
    Full finite-index MW-rank `11` closure. -/
structure T18ColemanCertP11 where
  J : Type*
  [instAddCommGroup : AddCommGroup J]
  D : Fin 11 → J
  L : J →+ (Fin 17 → ℚ_[11])
  finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 11 → ℤ), n ≠ 0 ∧ n • x = ∑ i, c i • D i
  w1 : Fin 17 → ℤ_[11]
  ann1 : ∀ i : Fin 11, ∑ k : Fin 17, (w1 k : ℚ_[11]) * L (D i) k = 0
  w2 : Fin 17 → ℤ_[11]
  ann2 : ∀ i : Fin 11, ∑ k : Fin 17, (w2 k : ℚ_[11]) * L (D i) k = 0
  w4 : Fin 17 → ℤ_[11]
  ann4 : ∀ i : Fin 11, ∑ k : Fin 17, (w4 k : ℚ_[11]) * L (D i) k = 0
  w5 : Fin 17 → ℤ_[11]
  ann5 : ∀ i : Fin 11, ∑ k : Fin 17, (w5 k : ℚ_[11]) * L (D i) k = 0
  w6 : Fin 17 → ℤ_[11]
  ann6 : ∀ i : Fin 11, ∑ k : Fin 17, (w6 k : ℚ_[11]) * L (D i) k = 0
  hw_z0_congr : (11 : ℤ_[11]) ∣ w1 0 - (8 : ℤ_[11])
  ajAff : (u v : ℚ) → v ^ 2 = fCurveQ 17 u → J
  diskAff : (u v : ℚ) → v ^ 2 = fCurveQ 17 u → T18Disk11
  not_inf_of_affine : ∀ (u v : ℚ) (h : v ^ 2 = fCurveQ 17 u), diskAff u v h ≠ T18Disk11.inf
  F_zpos : ℤ_[11] → ℤ_[11]
  R_zpos : ℤ_[11] → ℤ_[11]
  hF_zpos_0 : F_zpos 0 = 0
  hF_zpos_eq : ∀ w, F_zpos w = w1 0 * w + R_zpos w
  hR_zpos_dvd : ∀ w, (11 : ℤ_[11]) * w ∣ R_zpos w
  t_zpos : (u v : ℚ) → v ^ 2 = fCurveQ 17 u → ℤ_[11]
  t_zpos_zero_of_ann : ∀ u v h, diskAff u v h = T18Disk11.zeroPos →
    (∑ k : Fin 17, (w1 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_zpos (t_zpos u v h) = 0
  u_eq_zero_of_t_zpos : ∀ u v h, diskAff u v h = T18Disk11.zeroPos → t_zpos u v h = 0 → u = 0
  F_zneg : ℤ_[11] → ℤ_[11]
  R_zneg : ℤ_[11] → ℤ_[11]
  hF_zneg_0 : F_zneg 0 = 0
  hF_zneg_eq : ∀ w, F_zneg w = (-w1 0) * w + R_zneg w
  hR_zneg_dvd : ∀ w, (11 : ℤ_[11]) * w ∣ R_zneg w
  t_zneg : (u v : ℚ) → v ^ 2 = fCurveQ 17 u → ℤ_[11]
  t_zneg_zero_of_ann : ∀ u v h, diskAff u v h = T18Disk11.zeroNeg →
    (∑ k : Fin 17, (w1 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_zneg (t_zneg u v h) = 0
  u_eq_zero_of_t_zneg : ∀ u v h, diskAff u v h = T18Disk11.zeroNeg → t_zneg u v h = 0 → u = 0
  a0_d1 : ℤ_[11]
  b0_d1 : ℤ_[11]
  dA_d1 : ℤ_[11]
  dB_d1 : ℤ_[11]
  ha0_d1_congr : (11 : ℤ_[11]) ∣ a0_d1 - (2 : ℤ_[11])
  hb0_d1_congr : (11 : ℤ_[11]) ∣ b0_d1 - (7 : ℤ_[11])
  hdA_d1_congr : (11 : ℤ_[11]) ∣ dA_d1 - (1 : ℤ_[11])
  hdB_d1_congr : (11 : ℤ_[11]) ∣ dB_d1 - (8 : ℤ_[11])
  FA_d1pos : ℤ_[11] → ℤ_[11]
  FB_d1pos : ℤ_[11] → ℤ_[11]
  RA_d1pos : ℤ_[11] → ℤ_[11]
  RB_d1pos : ℤ_[11] → ℤ_[11]
  hFA_d1pos : ∀ w, FA_d1pos w = (11 : ℤ_[11]) * a0_d1 + (11 : ℤ_[11]) * dA_d1 * w + (11 : ℤ_[11]) ^ 2 * RA_d1pos w
  hFB_d1pos : ∀ w, FB_d1pos w = (11 : ℤ_[11]) * b0_d1 + (11 : ℤ_[11]) * dB_d1 * w + (11 : ℤ_[11]) ^ 2 * RB_d1pos w
  t_d1pos : (u v : ℚ) → v ^ 2 = fCurveQ 17 u → ℤ_[11]
  t_d1pos_zero_of_ann : ∀ u v h, diskAff u v h = T18Disk11.d1Pos →
    (∑ k : Fin 17, (w1 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 17, (w2 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    FA_d1pos (t_d1pos u v h) = 0 ∧ FB_d1pos (t_d1pos u v h) = 0
  FA_d1neg : ℤ_[11] → ℤ_[11]
  FB_d1neg : ℤ_[11] → ℤ_[11]
  RA_d1neg : ℤ_[11] → ℤ_[11]
  RB_d1neg : ℤ_[11] → ℤ_[11]
  hFA_d1neg : ∀ w, FA_d1neg w = (11 : ℤ_[11]) * (-a0_d1) + (11 : ℤ_[11]) * dA_d1 * w + (11 : ℤ_[11]) ^ 2 * RA_d1neg w
  hFB_d1neg : ∀ w, FB_d1neg w = (11 : ℤ_[11]) * (-b0_d1) + (11 : ℤ_[11]) * dB_d1 * w + (11 : ℤ_[11]) ^ 2 * RB_d1neg w
  t_d1neg : (u v : ℚ) → v ^ 2 = fCurveQ 17 u → ℤ_[11]
  t_d1neg_zero_of_ann : ∀ u v h, diskAff u v h = T18Disk11.d1Neg →
    (∑ k : Fin 17, (w1 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 17, (w2 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    FA_d1neg (t_d1neg u v h) = 0 ∧ FB_d1neg (t_d1neg u v h) = 0
  a0_d2 : ℤ_[11]
  b0_d2 : ℤ_[11]
  dA_d2 : ℤ_[11]
  dB_d2 : ℤ_[11]
  ha0_d2_congr : (11 : ℤ_[11]) ∣ a0_d2 - (3 : ℤ_[11])
  hb0_d2_congr : (11 : ℤ_[11]) ∣ b0_d2 - (5 : ℤ_[11])
  hdA_d2_congr : (11 : ℤ_[11]) ∣ dA_d2 - (8 : ℤ_[11])
  hdB_d2_congr : (11 : ℤ_[11]) ∣ dB_d2 - (4 : ℤ_[11])
  FA_d2pos : ℤ_[11] → ℤ_[11]
  FB_d2pos : ℤ_[11] → ℤ_[11]
  RA_d2pos : ℤ_[11] → ℤ_[11]
  RB_d2pos : ℤ_[11] → ℤ_[11]
  hFA_d2pos : ∀ w, FA_d2pos w = (11 : ℤ_[11]) * a0_d2 + (11 : ℤ_[11]) * dA_d2 * w + (11 : ℤ_[11]) ^ 2 * RA_d2pos w
  hFB_d2pos : ∀ w, FB_d2pos w = (11 : ℤ_[11]) * b0_d2 + (11 : ℤ_[11]) * dB_d2 * w + (11 : ℤ_[11]) ^ 2 * RB_d2pos w
  t_d2pos : (u v : ℚ) → v ^ 2 = fCurveQ 17 u → ℤ_[11]
  t_d2pos_zero_of_ann : ∀ u v h, diskAff u v h = T18Disk11.d2Pos →
    (∑ k : Fin 17, (w1 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 17, (w2 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    FA_d2pos (t_d2pos u v h) = 0 ∧ FB_d2pos (t_d2pos u v h) = 0
  FA_d2neg : ℤ_[11] → ℤ_[11]
  FB_d2neg : ℤ_[11] → ℤ_[11]
  RA_d2neg : ℤ_[11] → ℤ_[11]
  RB_d2neg : ℤ_[11] → ℤ_[11]
  hFA_d2neg : ∀ w, FA_d2neg w = (11 : ℤ_[11]) * (-a0_d2) + (11 : ℤ_[11]) * dA_d2 * w + (11 : ℤ_[11]) ^ 2 * RA_d2neg w
  hFB_d2neg : ∀ w, FB_d2neg w = (11 : ℤ_[11]) * (-b0_d2) + (11 : ℤ_[11]) * dB_d2 * w + (11 : ℤ_[11]) ^ 2 * RB_d2neg w
  t_d2neg : (u v : ℚ) → v ^ 2 = fCurveQ 17 u → ℤ_[11]
  t_d2neg_zero_of_ann : ∀ u v h, diskAff u v h = T18Disk11.d2Neg →
    (∑ k : Fin 17, (w1 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 17, (w2 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    FA_d2neg (t_d2neg u v h) = 0 ∧ FB_d2neg (t_d2neg u v h) = 0
  a0_d3 : ℤ_[11]
  b0_d3 : ℤ_[11]
  dA_d3 : ℤ_[11]
  dB_d3 : ℤ_[11]
  ha0_d3_congr : (11 : ℤ_[11]) ∣ a0_d3 - (4 : ℤ_[11])
  hb0_d3_congr : (11 : ℤ_[11]) ∣ b0_d3 - (7 : ℤ_[11])
  hdA_d3_congr : (11 : ℤ_[11]) ∣ dA_d3 - (7 : ℤ_[11])
  hdB_d3_congr : (11 : ℤ_[11]) ∣ dB_d3 - (8 : ℤ_[11])
  FA_d3pos : ℤ_[11] → ℤ_[11]
  FB_d3pos : ℤ_[11] → ℤ_[11]
  RA_d3pos : ℤ_[11] → ℤ_[11]
  RB_d3pos : ℤ_[11] → ℤ_[11]
  hFA_d3pos : ∀ w, FA_d3pos w = (11 : ℤ_[11]) * a0_d3 + (11 : ℤ_[11]) * dA_d3 * w + (11 : ℤ_[11]) ^ 2 * RA_d3pos w
  hFB_d3pos : ∀ w, FB_d3pos w = (11 : ℤ_[11]) * b0_d3 + (11 : ℤ_[11]) * dB_d3 * w + (11 : ℤ_[11]) ^ 2 * RB_d3pos w
  t_d3pos : (u v : ℚ) → v ^ 2 = fCurveQ 17 u → ℤ_[11]
  t_d3pos_zero_of_ann : ∀ u v h, diskAff u v h = T18Disk11.d3Pos →
    (∑ k : Fin 17, (w1 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 17, (w2 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    FA_d3pos (t_d3pos u v h) = 0 ∧ FB_d3pos (t_d3pos u v h) = 0
  FA_d3neg : ℤ_[11] → ℤ_[11]
  FB_d3neg : ℤ_[11] → ℤ_[11]
  RA_d3neg : ℤ_[11] → ℤ_[11]
  RB_d3neg : ℤ_[11] → ℤ_[11]
  hFA_d3neg : ∀ w, FA_d3neg w = (11 : ℤ_[11]) * (-a0_d3) + (11 : ℤ_[11]) * dA_d3 * w + (11 : ℤ_[11]) ^ 2 * RA_d3neg w
  hFB_d3neg : ∀ w, FB_d3neg w = (11 : ℤ_[11]) * (-b0_d3) + (11 : ℤ_[11]) * dB_d3 * w + (11 : ℤ_[11]) ^ 2 * RB_d3neg w
  t_d3neg : (u v : ℚ) → v ^ 2 = fCurveQ 17 u → ℤ_[11]
  t_d3neg_zero_of_ann : ∀ u v h, diskAff u v h = T18Disk11.d3Neg →
    (∑ k : Fin 17, (w1 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 17, (w2 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    FA_d3neg (t_d3neg u v h) = 0 ∧ FB_d3neg (t_d3neg u v h) = 0
  a0_d4 : ℤ_[11]
  b0_d4 : ℤ_[11]
  dA_d4 : ℤ_[11]
  dB_d4 : ℤ_[11]
  ha0_d4_congr : (11 : ℤ_[11]) ∣ a0_d4 - (1 : ℤ_[11])
  hb0_d4_congr : (11 : ℤ_[11]) ∣ b0_d4 - (10 : ℤ_[11])
  hdA_d4_congr : (11 : ℤ_[11]) ∣ dA_d4 - (5 : ℤ_[11])
  hdB_d4_congr : (11 : ℤ_[11]) ∣ dB_d4 - (10 : ℤ_[11])
  FA_d4pos : ℤ_[11] → ℤ_[11]
  FB_d4pos : ℤ_[11] → ℤ_[11]
  RA_d4pos : ℤ_[11] → ℤ_[11]
  RB_d4pos : ℤ_[11] → ℤ_[11]
  hFA_d4pos : ∀ w, FA_d4pos w = (11 : ℤ_[11]) * a0_d4 + (11 : ℤ_[11]) * dA_d4 * w + (11 : ℤ_[11]) ^ 2 * RA_d4pos w
  hFB_d4pos : ∀ w, FB_d4pos w = (11 : ℤ_[11]) * b0_d4 + (11 : ℤ_[11]) * dB_d4 * w + (11 : ℤ_[11]) ^ 2 * RB_d4pos w
  t_d4pos : (u v : ℚ) → v ^ 2 = fCurveQ 17 u → ℤ_[11]
  t_d4pos_zero_of_ann : ∀ u v h, diskAff u v h = T18Disk11.d4Pos →
    (∑ k : Fin 17, (w2 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 17, (w4 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    FA_d4pos (t_d4pos u v h) = 0 ∧ FB_d4pos (t_d4pos u v h) = 0
  FA_d4neg : ℤ_[11] → ℤ_[11]
  FB_d4neg : ℤ_[11] → ℤ_[11]
  RA_d4neg : ℤ_[11] → ℤ_[11]
  RB_d4neg : ℤ_[11] → ℤ_[11]
  hFA_d4neg : ∀ w, FA_d4neg w = (11 : ℤ_[11]) * (-a0_d4) + (11 : ℤ_[11]) * dA_d4 * w + (11 : ℤ_[11]) ^ 2 * RA_d4neg w
  hFB_d4neg : ∀ w, FB_d4neg w = (11 : ℤ_[11]) * (-b0_d4) + (11 : ℤ_[11]) * dB_d4 * w + (11 : ℤ_[11]) ^ 2 * RB_d4neg w
  t_d4neg : (u v : ℚ) → v ^ 2 = fCurveQ 17 u → ℤ_[11]
  t_d4neg_zero_of_ann : ∀ u v h, diskAff u v h = T18Disk11.d4Neg →
    (∑ k : Fin 17, (w2 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 17, (w4 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    FA_d4neg (t_d4neg u v h) = 0 ∧ FB_d4neg (t_d4neg u v h) = 0
  u0_d5 : ℤ_[11]
  hu0_d5_congr : (11 : ℤ_[11]) ∣ u0_d5 - (7 : ℤ_[11])
  dv_d5 : ℤ_[11]
  hdv_d5_dvd : (11 : ℤ_[11]) ∣ dv_d5
  F_d5pos : ℤ_[11] → ℤ_[11]
  R_d5pos : ℤ_[11] → ℤ_[11]
  hF_d5pos : ∀ w, F_d5pos w = (11 : ℤ_[11]) * u0_d5 + (11 : ℤ_[11]) * dv_d5 * w + (11 : ℤ_[11]) ^ 2 * R_d5pos w
  t_d5pos : (u v : ℚ) → v ^ 2 = fCurveQ 17 u → ℤ_[11]
  t_d5pos_zero_of_ann : ∀ u v h, diskAff u v h = T18Disk11.d5Pos →
    (∑ k : Fin 17, (w4 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_d5pos (t_d5pos u v h) = 0
  F_d5neg : ℤ_[11] → ℤ_[11]
  R_d5neg : ℤ_[11] → ℤ_[11]
  hF_d5neg : ∀ w, F_d5neg w = (11 : ℤ_[11]) * (-u0_d5) + (11 : ℤ_[11]) * dv_d5 * w + (11 : ℤ_[11]) ^ 2 * R_d5neg w
  t_d5neg : (u v : ℚ) → v ^ 2 = fCurveQ 17 u → ℤ_[11]
  t_d5neg_zero_of_ann : ∀ u v h, diskAff u v h = T18Disk11.d5Neg →
    (∑ k : Fin 17, (w4 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_d5neg (t_d5neg u v h) = 0
  u0_d9 : ℤ_[11]
  hu0_d9_congr : (11 : ℤ_[11]) ∣ u0_d9 - (1 : ℤ_[11])
  dv_d9 : ℤ_[11]
  hdv_d9_dvd : (11 : ℤ_[11]) ∣ dv_d9
  F_d9pos : ℤ_[11] → ℤ_[11]
  R_d9pos : ℤ_[11] → ℤ_[11]
  hF_d9pos : ∀ w, F_d9pos w = (11 : ℤ_[11]) * u0_d9 + (11 : ℤ_[11]) * dv_d9 * w + (11 : ℤ_[11]) ^ 2 * R_d9pos w
  t_d9pos : (u v : ℚ) → v ^ 2 = fCurveQ 17 u → ℤ_[11]
  t_d9pos_zero_of_ann : ∀ u v h, diskAff u v h = T18Disk11.d9Pos →
    (∑ k : Fin 17, (w5 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_d9pos (t_d9pos u v h) = 0
  F_d9neg : ℤ_[11] → ℤ_[11]
  R_d9neg : ℤ_[11] → ℤ_[11]
  hF_d9neg : ∀ w, F_d9neg w = (11 : ℤ_[11]) * (-u0_d9) + (11 : ℤ_[11]) * dv_d9 * w + (11 : ℤ_[11]) ^ 2 * R_d9neg w
  t_d9neg : (u v : ℚ) → v ^ 2 = fCurveQ 17 u → ℤ_[11]
  t_d9neg_zero_of_ann : ∀ u v h, diskAff u v h = T18Disk11.d9Neg →
    (∑ k : Fin 17, (w5 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_d9neg (t_d9neg u v h) = 0

attribute [instance] T18ColemanCertP11.instAddCommGroup

theorem C18_affine_u_eq_zero_of_cert_p11 (cert : T18ColemanCertP11)
    (u v : ℚ) (h : v ^ 2 = fCurveQ 17 u) : u = 0 := by
  have h_w1 : ∑ k : Fin 17, (cert.w1 k : ℚ_[11]) * cert.L (cert.ajAff u v h) k = 0 := by
    let ω : (Fin 17 → ℚ_[11]) →ₗ[ℚ_[11]] ℚ_[11] :=
      { toFun := fun z => ∑ k : Fin 17, (cert.w1 k : ℚ_[11]) * z k
        map_add' := fun z₁ z₂ => by simp [mul_add, Finset.sum_add_distrib]
        map_smul' := fun r z => by
          simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
          exact Finset.sum_congr rfl fun k _ => by ring }
    exact annihilates_all_of_finite_index (V := Fin 17 → ℚ_[11]) cert.L 11 cert.D cert.finite_index ω cert.ann1 (cert.ajAff u v h)
  have h_w2 : ∑ k : Fin 17, (cert.w2 k : ℚ_[11]) * cert.L (cert.ajAff u v h) k = 0 := by
    let ω : (Fin 17 → ℚ_[11]) →ₗ[ℚ_[11]] ℚ_[11] :=
      { toFun := fun z => ∑ k : Fin 17, (cert.w2 k : ℚ_[11]) * z k
        map_add' := fun z₁ z₂ => by simp [mul_add, Finset.sum_add_distrib]
        map_smul' := fun r z => by
          simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
          exact Finset.sum_congr rfl fun k _ => by ring }
    exact annihilates_all_of_finite_index (V := Fin 17 → ℚ_[11]) cert.L 11 cert.D cert.finite_index ω cert.ann2 (cert.ajAff u v h)
  have h_w4 : ∑ k : Fin 17, (cert.w4 k : ℚ_[11]) * cert.L (cert.ajAff u v h) k = 0 := by
    let ω : (Fin 17 → ℚ_[11]) →ₗ[ℚ_[11]] ℚ_[11] :=
      { toFun := fun z => ∑ k : Fin 17, (cert.w4 k : ℚ_[11]) * z k
        map_add' := fun z₁ z₂ => by simp [mul_add, Finset.sum_add_distrib]
        map_smul' := fun r z => by
          simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
          exact Finset.sum_congr rfl fun k _ => by ring }
    exact annihilates_all_of_finite_index (V := Fin 17 → ℚ_[11]) cert.L 11 cert.D cert.finite_index ω cert.ann4 (cert.ajAff u v h)
  have h_w5 : ∑ k : Fin 17, (cert.w5 k : ℚ_[11]) * cert.L (cert.ajAff u v h) k = 0 := by
    let ω : (Fin 17 → ℚ_[11]) →ₗ[ℚ_[11]] ℚ_[11] :=
      { toFun := fun z => ∑ k : Fin 17, (cert.w5 k : ℚ_[11]) * z k
        map_add' := fun z₁ z₂ => by simp [mul_add, Finset.sum_add_distrib]
        map_smul' := fun r z => by
          simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
          exact Finset.sum_congr rfl fun k _ => by ring }
    exact annihilates_all_of_finite_index (V := Fin 17 → ℚ_[11]) cert.L 11 cert.D cert.finite_index ω cert.ann5 (cert.ajAff u v h)
  have h_w6 : ∑ k : Fin 17, (cert.w6 k : ℚ_[11]) * cert.L (cert.ajAff u v h) k = 0 := by
    let ω : (Fin 17 → ℚ_[11]) →ₗ[ℚ_[11]] ℚ_[11] :=
      { toFun := fun z => ∑ k : Fin 17, (cert.w6 k : ℚ_[11]) * z k
        map_add' := fun z₁ z₂ => by simp [mul_add, Finset.sum_add_distrib]
        map_smul' := fun r z => by
          simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
          exact Finset.sum_congr rfl fun k _ => by ring }
    exact annihilates_all_of_finite_index (V := Fin 17 → ℚ_[11]) cert.L 11 cert.D cert.finite_index ω cert.ann6 (cert.ajAff u v h)
  have hz0_u := not_dvd_p_of_congr_int cert.hw_z0_congr t18_unit_z0_int
  match hd : cert.diskAff u v h with
  | T18Disk11.inf => exact absurd hd (cert.not_inf_of_affine u v h)
  | T18Disk11.zeroPos =>
    exact cert.u_eq_zero_of_t_zpos u v h hd (strassmann_unique_zero_at_zero cert.hF_zpos_0 cert.hF_zpos_eq hz0_u cert.hR_zpos_dvd _ (cert.t_zpos_zero_of_ann u v h hd h_w1))
  | T18Disk11.zeroNeg =>
    exact cert.u_eq_zero_of_t_zneg u v h hd (strassmann_unique_zero_at_zero cert.hF_zneg_0 cert.hF_zneg_eq (not_dvd_p_neg hz0_u) cert.hR_zneg_dvd _ (cert.t_zneg_zero_of_ann u v h hd h_w1))
  | T18Disk11.d1Pos =>
    have hdet := not_dvd_p_det_of_congr cert.ha0_d1_congr cert.hb0_d1_congr cert.hdA_d1_congr cert.hdB_d1_congr t18_det_d1_int
    exact absurd (cert.t_d1pos_zero_of_ann u v h hd h_w1 h_w2) (strassmann_two_diff_no_common_zero cert.hFA_d1pos cert.hFB_d1pos hdet _)
  | T18Disk11.d1Neg =>
    have hdet := not_dvd_p_det_of_congr cert.ha0_d1_congr cert.hb0_d1_congr cert.hdA_d1_congr cert.hdB_d1_congr t18_det_d1_int
    exact absurd (cert.t_d1neg_zero_of_ann u v h hd h_w1 h_w2) (strassmann_involution_symmetric cert.hFA_d1neg cert.hFB_d1neg hdet _)
  | T18Disk11.d2Pos =>
    have hdet := not_dvd_p_det_of_congr cert.ha0_d2_congr cert.hb0_d2_congr cert.hdA_d2_congr cert.hdB_d2_congr t18_det_d2_int
    exact absurd (cert.t_d2pos_zero_of_ann u v h hd h_w1 h_w2) (strassmann_two_diff_no_common_zero cert.hFA_d2pos cert.hFB_d2pos hdet _)
  | T18Disk11.d2Neg =>
    have hdet := not_dvd_p_det_of_congr cert.ha0_d2_congr cert.hb0_d2_congr cert.hdA_d2_congr cert.hdB_d2_congr t18_det_d2_int
    exact absurd (cert.t_d2neg_zero_of_ann u v h hd h_w1 h_w2) (strassmann_involution_symmetric cert.hFA_d2neg cert.hFB_d2neg hdet _)
  | T18Disk11.d3Pos =>
    have hdet := not_dvd_p_det_of_congr cert.ha0_d3_congr cert.hb0_d3_congr cert.hdA_d3_congr cert.hdB_d3_congr t18_det_d3_int
    exact absurd (cert.t_d3pos_zero_of_ann u v h hd h_w1 h_w2) (strassmann_two_diff_no_common_zero cert.hFA_d3pos cert.hFB_d3pos hdet _)
  | T18Disk11.d3Neg =>
    have hdet := not_dvd_p_det_of_congr cert.ha0_d3_congr cert.hb0_d3_congr cert.hdA_d3_congr cert.hdB_d3_congr t18_det_d3_int
    exact absurd (cert.t_d3neg_zero_of_ann u v h hd h_w1 h_w2) (strassmann_involution_symmetric cert.hFA_d3neg cert.hFB_d3neg hdet _)
  | T18Disk11.d4Pos =>
    have hdet := not_dvd_p_det_of_congr cert.ha0_d4_congr cert.hb0_d4_congr cert.hdA_d4_congr cert.hdB_d4_congr t18_det_d4_int
    exact absurd (cert.t_d4pos_zero_of_ann u v h hd h_w2 h_w4) (strassmann_two_diff_no_common_zero cert.hFA_d4pos cert.hFB_d4pos hdet _)
  | T18Disk11.d4Neg =>
    have hdet := not_dvd_p_det_of_congr cert.ha0_d4_congr cert.hb0_d4_congr cert.hdA_d4_congr cert.hdB_d4_congr t18_det_d4_int
    exact absurd (cert.t_d4neg_zero_of_ann u v h hd h_w2 h_w4) (strassmann_involution_symmetric cert.hFA_d4neg cert.hFB_d4neg hdet _)
  | T18Disk11.d5Pos =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d5_congr t18_unit_d5_int
    exact absurd (cert.t_d5pos_zero_of_ann u v h hd h_w4) (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d5pos hu cert.hdv_d5_dvd _)
  | T18Disk11.d5Neg =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d5_congr t18_unit_d5_int
    exact absurd (cert.t_d5neg_zero_of_ann u v h hd h_w4) (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d5neg (not_dvd_p_neg hu) cert.hdv_d5_dvd _)
  | T18Disk11.d9Pos =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d9_congr t18_unit_d9_int
    exact absurd (cert.t_d9pos_zero_of_ann u v h hd h_w5) (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d9pos hu cert.hdv_d9_dvd _)
  | T18Disk11.d9Neg =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d9_congr t18_unit_d9_int
    exact absurd (cert.t_d9neg_zero_of_ann u v h hd h_w5) (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d9neg (not_dvd_p_neg hu) cert.hdv_d9_dvd _)

theorem t18_no_pos_goormaghtigh_of_cert_p11 (cert : T18ColemanCertP11)
    (y : ℕ) (hy : 0 < y) (v : ℚ) (h : v ^ 2 = fCurveQ 17 (4 / (y : ℚ))) : False := by
  have hu0 : (4 / (y : ℚ)) = 0 := C18_affine_u_eq_zero_of_cert_p11 cert (4 / (y : ℚ)) v h
  have hy0 : (y : ℚ) ≠ 0 := Nat.cast_ne_zero.mpr hy.ne'
  have : (4 : ℚ) = 0 := (div_eq_zero_iff.mp hu0).resolve_right hy0
  norm_num at this


/-! ### Axiom audit -/

#print axioms fCurveQ_ne_zero
#print axioms t18_orbit_orders_dvd_card
#print axioms t18AffinePts11_complete
#print axioms t18_known_reduction_11
#print axioms t18_L1piv_det_ne_zero
#print axioms t18_ortho_mod_11_4
#print axioms C18_affine_u_eq_zero_of_cert_p11
#print axioms t18_no_pos_goormaghtigh_of_cert_p11

end Wall2T18ColemanCert
