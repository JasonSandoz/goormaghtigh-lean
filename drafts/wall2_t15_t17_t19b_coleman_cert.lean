/-
  Wall 2 concrete t = 15, 17, 19B Chabauty-Coleman certificates (all GRH=1)
  (`namespace Wall2T15T17T19BColemanCert`).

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


namespace Wall2T15T17T19BColemanCert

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


/-! ### Section for `t15` (`C_15`, genus 14, rank 5, `p = 7`, GRH=1 (t15_selmer certify=0)) -/

def t15_fcoeffs : List ℤ := [4, 4, 1, 2, 4, 1, 2, 4, 1, 2, 4, 1, 2, 4, 1, 2, 4, 1, 2, 4, 1, 2, 4, 1, 2, 4, 1, 2, 4, 1]
def t15Mod (u : ZMod 7) : ZMod 7 := evalMod 7 t15_fcoeffs u
def t15JCard7 : ℕ := 1460652027392
theorem t15_orbit_orders_dvd_card : 365163006848 ∣ t15JCard7 ∧ 45645375856 ∣ t15JCard7 ∧ 91290751712 ∣ t15JCard7 ∧ 365163006848 ∣ t15JCard7 ∧ 365163006848 ∣ t15JCard7 := by
  unfold t15JCard7; norm_num

def t15AffinePts7 : List (ZMod 7 × ZMod 7) := [(0, 2), (0, 5), (1, 3), (1, 4), (2, 3), (2, 4), (3, 3), (3, 4), (5, 3), (5, 4), (6, 3), (6, 4)]
theorem t15AffinePts7_complete :
    t15AffinePts7.length = 12 ∧
    ∀ u v : ZMod 7, v ^ 2 = t15Mod u ↔ (u, v) ∈ t15AffinePts7 :=
  ⟨by decide, fun u v => by fin_cases u <;> fin_cases v <;> decide⟩

theorem t15_known_reduction_7 :
    (268435456 : ZMod 7) = 2 ∧ (-268435456 : ZMod 7) = 5 ∧
    ((0 : ZMod 7), (2 : ZMod 7)) ∈ t15AffinePts7 ∧
    ((0 : ZMod 7), (5 : ZMod 7)) ∈ t15AffinePts7 := by decide

/-- Exact `5×5` minor of `L / 7` on 0-indexed cols `[0, 1, 2, 3, 4]` mod `7` has nonzero determinant. -/
def t15_L1piv : Matrix (Fin 5) (Fin 5) (ZMod 7) :=
  !![3, 6, 4, 0, 0;
    0, 5, 2, 1, 4;
    3, 3, 1, 0, 1;
    0, 4, 5, 5, 4;
    0, 6, 0, 1, 4]
def t15_Emat : Matrix (Fin 5) (Fin 5) (ZMod 7) :=
  !![1, 0, 0, 0, 0;
    0, 1, 0, 0, 0;
    6, 2, 1, 0, 0;
    2, 5, 5, 1, 0;
    2, 2, 5, 5, 1]
def t15_Umat : Matrix (Fin 5) (Fin 5) (ZMod 7) :=
  !![3, 6, 4, 0, 0;
    0, 5, 2, 1, 4;
    0, 0, 1, 2, 2;
    0, 0, 0, 3, 1;
    0, 0, 0, 0, 2]
theorem t15_E_mul_L1piv_eq_U : t15_Emat * t15_L1piv = t15_Umat := by
  ext i j; fin_cases i <;> fin_cases j <;> simp [t15_Emat, t15_L1piv, t15_Umat, Matrix.mul_apply, Fin.sum_univ_succ] <;> decide
theorem t15_Umat_upper : t15_Umat.IsUpperTriangular := by
  intro i j hij; fin_cases i <;> fin_cases j <;> simp [t15_Umat] at hij ⊢
theorem t15_Umat_det_ne_zero : t15_Umat.det ≠ 0 := by
  rw [Matrix.det_of_isUpperTriangular t15_Umat_upper]
  simp [t15_Umat, Fin.prod_univ_succ]
  decide
theorem t15_L1piv_det_ne_zero : t15_L1piv.det ≠ 0 := by
  intro h
  apply t15_Umat_det_ne_zero
  rw [← t15_E_mul_L1piv_eq_U, Matrix.det_mul, h, mul_zero]

def t15_L0 : List ℤ := [1197, 2198, 1302, 294, 343, 392, 1834, 1533, 2086, 2016, 2338, 1638, 2212, 896]
def t15_L1 : List ℤ := [1372, 1358, 259, 2065, 1547, 1855, 1120, 63, 1162, 1841, 231, 455, 1778, 665]
def t15_L2 : List ℤ := [1981, 854, 2163, 637, 1330, 1407, 686, 1400, 679, 1456, 1127, 1428, 546, 1309]
def t15_L3 : List ℤ := [1372, 1400, 476, 525, 469, 343, 91, 868, 2100, 910, 630, 1337, 630, 1841]
def t15_L4 : List ℤ := [49, 875, 686, 154, 469, 1589, 609, 224, 490, 2100, 1848, 42, 952, 1421]
def t15_w1 : List ℤ := [646, 350, 1374, 532, 1177, 1, 0, 0, 0, 0, 0, 0, 0, 0]
def t15_w2 : List ℤ := [1738, 1495, 368, 1125, 2197, 0, 1, 0, 0, 0, 0, 0, 0, 0]
def t15_w5 : List ℤ := [1449, 1136, 1864, 1273, 1128, 0, 0, 0, 0, 1, 0, 0, 0, 0]
def t15_w6 : List ℤ := [1296, 2365, 353, 1567, 1943, 0, 0, 0, 0, 0, 1, 0, 0, 0]
def t15_w8 : List ℤ := [99, 148, 1828, 156, 1896, 0, 0, 0, 0, 0, 0, 0, 1, 0]
def t15_w9 : List ℤ := [26, 82, 249, 630, 934, 0, 0, 0, 0, 0, 0, 0, 0, 1]
theorem t15_ortho_mod_7_4 :
    (7 : ℤ) ^ 4 ∣ dotList t15_w1 t15_L0 ∧
    (7 : ℤ) ^ 4 ∣ dotList t15_w1 t15_L1 ∧
    (7 : ℤ) ^ 4 ∣ dotList t15_w1 t15_L2 ∧
    (7 : ℤ) ^ 4 ∣ dotList t15_w1 t15_L3 ∧
    (7 : ℤ) ^ 4 ∣ dotList t15_w1 t15_L4 ∧
    (7 : ℤ) ^ 4 ∣ dotList t15_w2 t15_L0 ∧
    (7 : ℤ) ^ 4 ∣ dotList t15_w2 t15_L1 ∧
    (7 : ℤ) ^ 4 ∣ dotList t15_w2 t15_L2 ∧
    (7 : ℤ) ^ 4 ∣ dotList t15_w2 t15_L3 ∧
    (7 : ℤ) ^ 4 ∣ dotList t15_w2 t15_L4 ∧
    (7 : ℤ) ^ 4 ∣ dotList t15_w5 t15_L0 ∧
    (7 : ℤ) ^ 4 ∣ dotList t15_w5 t15_L1 ∧
    (7 : ℤ) ^ 4 ∣ dotList t15_w5 t15_L2 ∧
    (7 : ℤ) ^ 4 ∣ dotList t15_w5 t15_L3 ∧
    (7 : ℤ) ^ 4 ∣ dotList t15_w5 t15_L4 ∧
    (7 : ℤ) ^ 4 ∣ dotList t15_w6 t15_L0 ∧
    (7 : ℤ) ^ 4 ∣ dotList t15_w6 t15_L1 ∧
    (7 : ℤ) ^ 4 ∣ dotList t15_w6 t15_L2 ∧
    (7 : ℤ) ^ 4 ∣ dotList t15_w6 t15_L3 ∧
    (7 : ℤ) ^ 4 ∣ dotList t15_w6 t15_L4 ∧
    (7 : ℤ) ^ 4 ∣ dotList t15_w8 t15_L0 ∧
    (7 : ℤ) ^ 4 ∣ dotList t15_w8 t15_L1 ∧
    (7 : ℤ) ^ 4 ∣ dotList t15_w8 t15_L2 ∧
    (7 : ℤ) ^ 4 ∣ dotList t15_w8 t15_L3 ∧
    (7 : ℤ) ^ 4 ∣ dotList t15_w8 t15_L4 ∧
    (7 : ℤ) ^ 4 ∣ dotList t15_w9 t15_L0 ∧
    (7 : ℤ) ^ 4 ∣ dotList t15_w9 t15_L1 ∧
    (7 : ℤ) ^ 4 ∣ dotList t15_w9 t15_L2 ∧
    (7 : ℤ) ^ 4 ∣ dotList t15_w9 t15_L3 ∧
    (7 : ℤ) ^ 4 ∣ dotList t15_w9 t15_L4 := by
  refine ⟨by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide⟩

theorem t15_unit_oo_int : ¬ ((7 : ℤ) ∣ (1 : ℤ)) := by norm_num
theorem t15_unit_z0_int : ¬ ((7 : ℤ) ∣ (2 : ℤ)) := by norm_num
theorem t15_unit_d1_int : ¬ ((7 : ℤ) ∣ (5 : ℤ)) := by norm_num
theorem t15_unit_d2_int : ¬ ((7 : ℤ) ∣ (3 : ℤ)) := by norm_num
theorem t15_unit_d3_int : ¬ ((7 : ℤ) ∣ (2 : ℤ)) := by norm_num
theorem t15_unit_d5_int : ¬ ((7 : ℤ) ∣ (6 : ℤ)) := by norm_num
theorem t15_det_d6_int : ¬ ((7 : ℤ) ∣ ((0 : ℤ) * 4 - (3 : ℤ) * 4)) := by norm_num

inductive T15Disk7 | inf | zeroPos | zeroNeg | d1Pos | d1Neg | d2Pos | d2Neg | d3Pos | d3Neg | d5Pos | d5Neg | d6Pos | d6Neg deriving DecidableEq

/-- Minimal explicit obligations for `t15` (`C_15`, genus 14, rank 5, `p = 7`, GRH=1 (t15_selmer certify=0)).
    Full finite-index MW-rank `5` closure. -/
structure T15ColemanCertP7 where
  J : Type*
  [instAddCommGroup : AddCommGroup J]
  D : Fin 5 → J
  L : J →+ (Fin 14 → ℚ_[7])
  finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 5 → ℤ), n ≠ 0 ∧ n • x = ∑ i, c i • D i
  w1 : Fin 14 → ℤ_[7]
  ann1 : ∀ i : Fin 5, ∑ k : Fin 14, (w1 k : ℚ_[7]) * L (D i) k = 0
  w2 : Fin 14 → ℤ_[7]
  ann2 : ∀ i : Fin 5, ∑ k : Fin 14, (w2 k : ℚ_[7]) * L (D i) k = 0
  w5 : Fin 14 → ℤ_[7]
  ann5 : ∀ i : Fin 5, ∑ k : Fin 14, (w5 k : ℚ_[7]) * L (D i) k = 0
  w6 : Fin 14 → ℤ_[7]
  ann6 : ∀ i : Fin 5, ∑ k : Fin 14, (w6 k : ℚ_[7]) * L (D i) k = 0
  w8 : Fin 14 → ℤ_[7]
  ann8 : ∀ i : Fin 5, ∑ k : Fin 14, (w8 k : ℚ_[7]) * L (D i) k = 0
  w9 : Fin 14 → ℤ_[7]
  ann9 : ∀ i : Fin 5, ∑ k : Fin 14, (w9 k : ℚ_[7]) * L (D i) k = 0
  hw_z0_congr : (7 : ℤ_[7]) ∣ w1 0 - (2 : ℤ_[7])
  ajAff : (u v : ℚ) → v ^ 2 = fCurveQ 14 u → J
  diskAff : (u v : ℚ) → v ^ 2 = fCurveQ 14 u → T15Disk7
  not_inf_of_affine : ∀ (u v : ℚ) (h : v ^ 2 = fCurveQ 14 u), diskAff u v h ≠ T15Disk7.inf
  F_zpos : ℤ_[7] → ℤ_[7]
  R_zpos : ℤ_[7] → ℤ_[7]
  hF_zpos_0 : F_zpos 0 = 0
  hF_zpos_eq : ∀ w, F_zpos w = w1 0 * w + R_zpos w
  hR_zpos_dvd : ∀ w, (7 : ℤ_[7]) * w ∣ R_zpos w
  t_zpos : (u v : ℚ) → v ^ 2 = fCurveQ 14 u → ℤ_[7]
  t_zpos_zero_of_ann : ∀ u v h, diskAff u v h = T15Disk7.zeroPos →
    (∑ k : Fin 14, (w1 k : ℚ_[7]) * L (ajAff u v h) k = 0) → F_zpos (t_zpos u v h) = 0
  u_eq_zero_of_t_zpos : ∀ u v h, diskAff u v h = T15Disk7.zeroPos → t_zpos u v h = 0 → u = 0
  F_zneg : ℤ_[7] → ℤ_[7]
  R_zneg : ℤ_[7] → ℤ_[7]
  hF_zneg_0 : F_zneg 0 = 0
  hF_zneg_eq : ∀ w, F_zneg w = (-w1 0) * w + R_zneg w
  hR_zneg_dvd : ∀ w, (7 : ℤ_[7]) * w ∣ R_zneg w
  t_zneg : (u v : ℚ) → v ^ 2 = fCurveQ 14 u → ℤ_[7]
  t_zneg_zero_of_ann : ∀ u v h, diskAff u v h = T15Disk7.zeroNeg →
    (∑ k : Fin 14, (w1 k : ℚ_[7]) * L (ajAff u v h) k = 0) → F_zneg (t_zneg u v h) = 0
  u_eq_zero_of_t_zneg : ∀ u v h, diskAff u v h = T15Disk7.zeroNeg → t_zneg u v h = 0 → u = 0
  u0_d1 : ℤ_[7]
  hu0_d1_congr : (7 : ℤ_[7]) ∣ u0_d1 - (5 : ℤ_[7])
  dv_d1 : ℤ_[7]
  hdv_d1_dvd : (7 : ℤ_[7]) ∣ dv_d1
  F_d1pos : ℤ_[7] → ℤ_[7]
  R_d1pos : ℤ_[7] → ℤ_[7]
  hF_d1pos : ∀ w, F_d1pos w = (7 : ℤ_[7]) * u0_d1 + (7 : ℤ_[7]) * dv_d1 * w + (7 : ℤ_[7]) ^ 2 * R_d1pos w
  t_d1pos : (u v : ℚ) → v ^ 2 = fCurveQ 14 u → ℤ_[7]
  t_d1pos_zero_of_ann : ∀ u v h, diskAff u v h = T15Disk7.d1Pos →
    (∑ k : Fin 14, (w6 k : ℚ_[7]) * L (ajAff u v h) k = 0) → F_d1pos (t_d1pos u v h) = 0
  F_d1neg : ℤ_[7] → ℤ_[7]
  R_d1neg : ℤ_[7] → ℤ_[7]
  hF_d1neg : ∀ w, F_d1neg w = (7 : ℤ_[7]) * (-u0_d1) + (7 : ℤ_[7]) * dv_d1 * w + (7 : ℤ_[7]) ^ 2 * R_d1neg w
  t_d1neg : (u v : ℚ) → v ^ 2 = fCurveQ 14 u → ℤ_[7]
  t_d1neg_zero_of_ann : ∀ u v h, diskAff u v h = T15Disk7.d1Neg →
    (∑ k : Fin 14, (w6 k : ℚ_[7]) * L (ajAff u v h) k = 0) → F_d1neg (t_d1neg u v h) = 0
  u0_d2 : ℤ_[7]
  hu0_d2_congr : (7 : ℤ_[7]) ∣ u0_d2 - (3 : ℤ_[7])
  dv_d2 : ℤ_[7]
  hdv_d2_dvd : (7 : ℤ_[7]) ∣ dv_d2
  F_d2pos : ℤ_[7] → ℤ_[7]
  R_d2pos : ℤ_[7] → ℤ_[7]
  hF_d2pos : ∀ w, F_d2pos w = (7 : ℤ_[7]) * u0_d2 + (7 : ℤ_[7]) * dv_d2 * w + (7 : ℤ_[7]) ^ 2 * R_d2pos w
  t_d2pos : (u v : ℚ) → v ^ 2 = fCurveQ 14 u → ℤ_[7]
  t_d2pos_zero_of_ann : ∀ u v h, diskAff u v h = T15Disk7.d2Pos →
    (∑ k : Fin 14, (w5 k : ℚ_[7]) * L (ajAff u v h) k = 0) → F_d2pos (t_d2pos u v h) = 0
  F_d2neg : ℤ_[7] → ℤ_[7]
  R_d2neg : ℤ_[7] → ℤ_[7]
  hF_d2neg : ∀ w, F_d2neg w = (7 : ℤ_[7]) * (-u0_d2) + (7 : ℤ_[7]) * dv_d2 * w + (7 : ℤ_[7]) ^ 2 * R_d2neg w
  t_d2neg : (u v : ℚ) → v ^ 2 = fCurveQ 14 u → ℤ_[7]
  t_d2neg_zero_of_ann : ∀ u v h, diskAff u v h = T15Disk7.d2Neg →
    (∑ k : Fin 14, (w5 k : ℚ_[7]) * L (ajAff u v h) k = 0) → F_d2neg (t_d2neg u v h) = 0
  u0_d3 : ℤ_[7]
  hu0_d3_congr : (7 : ℤ_[7]) ∣ u0_d3 - (2 : ℤ_[7])
  dv_d3 : ℤ_[7]
  hdv_d3_dvd : (7 : ℤ_[7]) ∣ dv_d3
  F_d3pos : ℤ_[7] → ℤ_[7]
  R_d3pos : ℤ_[7] → ℤ_[7]
  hF_d3pos : ∀ w, F_d3pos w = (7 : ℤ_[7]) * u0_d3 + (7 : ℤ_[7]) * dv_d3 * w + (7 : ℤ_[7]) ^ 2 * R_d3pos w
  t_d3pos : (u v : ℚ) → v ^ 2 = fCurveQ 14 u → ℤ_[7]
  t_d3pos_zero_of_ann : ∀ u v h, diskAff u v h = T15Disk7.d3Pos →
    (∑ k : Fin 14, (w2 k : ℚ_[7]) * L (ajAff u v h) k = 0) → F_d3pos (t_d3pos u v h) = 0
  F_d3neg : ℤ_[7] → ℤ_[7]
  R_d3neg : ℤ_[7] → ℤ_[7]
  hF_d3neg : ∀ w, F_d3neg w = (7 : ℤ_[7]) * (-u0_d3) + (7 : ℤ_[7]) * dv_d3 * w + (7 : ℤ_[7]) ^ 2 * R_d3neg w
  t_d3neg : (u v : ℚ) → v ^ 2 = fCurveQ 14 u → ℤ_[7]
  t_d3neg_zero_of_ann : ∀ u v h, diskAff u v h = T15Disk7.d3Neg →
    (∑ k : Fin 14, (w2 k : ℚ_[7]) * L (ajAff u v h) k = 0) → F_d3neg (t_d3neg u v h) = 0
  u0_d5 : ℤ_[7]
  hu0_d5_congr : (7 : ℤ_[7]) ∣ u0_d5 - (6 : ℤ_[7])
  dv_d5 : ℤ_[7]
  hdv_d5_dvd : (7 : ℤ_[7]) ∣ dv_d5
  F_d5pos : ℤ_[7] → ℤ_[7]
  R_d5pos : ℤ_[7] → ℤ_[7]
  hF_d5pos : ∀ w, F_d5pos w = (7 : ℤ_[7]) * u0_d5 + (7 : ℤ_[7]) * dv_d5 * w + (7 : ℤ_[7]) ^ 2 * R_d5pos w
  t_d5pos : (u v : ℚ) → v ^ 2 = fCurveQ 14 u → ℤ_[7]
  t_d5pos_zero_of_ann : ∀ u v h, diskAff u v h = T15Disk7.d5Pos →
    (∑ k : Fin 14, (w8 k : ℚ_[7]) * L (ajAff u v h) k = 0) → F_d5pos (t_d5pos u v h) = 0
  F_d5neg : ℤ_[7] → ℤ_[7]
  R_d5neg : ℤ_[7] → ℤ_[7]
  hF_d5neg : ∀ w, F_d5neg w = (7 : ℤ_[7]) * (-u0_d5) + (7 : ℤ_[7]) * dv_d5 * w + (7 : ℤ_[7]) ^ 2 * R_d5neg w
  t_d5neg : (u v : ℚ) → v ^ 2 = fCurveQ 14 u → ℤ_[7]
  t_d5neg_zero_of_ann : ∀ u v h, diskAff u v h = T15Disk7.d5Neg →
    (∑ k : Fin 14, (w8 k : ℚ_[7]) * L (ajAff u v h) k = 0) → F_d5neg (t_d5neg u v h) = 0
  a0_d6 : ℤ_[7]
  b0_d6 : ℤ_[7]
  dA_d6 : ℤ_[7]
  dB_d6 : ℤ_[7]
  ha0_d6_congr : (7 : ℤ_[7]) ∣ a0_d6 - (0 : ℤ_[7])
  hb0_d6_congr : (7 : ℤ_[7]) ∣ b0_d6 - (3 : ℤ_[7])
  hdA_d6_congr : (7 : ℤ_[7]) ∣ dA_d6 - (4 : ℤ_[7])
  hdB_d6_congr : (7 : ℤ_[7]) ∣ dB_d6 - (4 : ℤ_[7])
  FA_d6pos : ℤ_[7] → ℤ_[7]
  FB_d6pos : ℤ_[7] → ℤ_[7]
  RA_d6pos : ℤ_[7] → ℤ_[7]
  RB_d6pos : ℤ_[7] → ℤ_[7]
  hFA_d6pos : ∀ w, FA_d6pos w = (7 : ℤ_[7]) * a0_d6 + (7 : ℤ_[7]) * dA_d6 * w + (7 : ℤ_[7]) ^ 2 * RA_d6pos w
  hFB_d6pos : ∀ w, FB_d6pos w = (7 : ℤ_[7]) * b0_d6 + (7 : ℤ_[7]) * dB_d6 * w + (7 : ℤ_[7]) ^ 2 * RB_d6pos w
  t_d6pos : (u v : ℚ) → v ^ 2 = fCurveQ 14 u → ℤ_[7]
  t_d6pos_zero_of_ann : ∀ u v h, diskAff u v h = T15Disk7.d6Pos →
    (∑ k : Fin 14, (w1 k : ℚ_[7]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 14, (w2 k : ℚ_[7]) * L (ajAff u v h) k = 0) →
    FA_d6pos (t_d6pos u v h) = 0 ∧ FB_d6pos (t_d6pos u v h) = 0
  FA_d6neg : ℤ_[7] → ℤ_[7]
  FB_d6neg : ℤ_[7] → ℤ_[7]
  RA_d6neg : ℤ_[7] → ℤ_[7]
  RB_d6neg : ℤ_[7] → ℤ_[7]
  hFA_d6neg : ∀ w, FA_d6neg w = (7 : ℤ_[7]) * (-a0_d6) + (7 : ℤ_[7]) * dA_d6 * w + (7 : ℤ_[7]) ^ 2 * RA_d6neg w
  hFB_d6neg : ∀ w, FB_d6neg w = (7 : ℤ_[7]) * (-b0_d6) + (7 : ℤ_[7]) * dB_d6 * w + (7 : ℤ_[7]) ^ 2 * RB_d6neg w
  t_d6neg : (u v : ℚ) → v ^ 2 = fCurveQ 14 u → ℤ_[7]
  t_d6neg_zero_of_ann : ∀ u v h, diskAff u v h = T15Disk7.d6Neg →
    (∑ k : Fin 14, (w1 k : ℚ_[7]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 14, (w2 k : ℚ_[7]) * L (ajAff u v h) k = 0) →
    FA_d6neg (t_d6neg u v h) = 0 ∧ FB_d6neg (t_d6neg u v h) = 0

attribute [instance] T15ColemanCertP7.instAddCommGroup

theorem C15_affine_u_eq_zero_of_cert_p7 (cert : T15ColemanCertP7)
    (u v : ℚ) (h : v ^ 2 = fCurveQ 14 u) : u = 0 := by
  have h_w1 : ∑ k : Fin 14, (cert.w1 k : ℚ_[7]) * cert.L (cert.ajAff u v h) k = 0 := by
    let ω : (Fin 14 → ℚ_[7]) →ₗ[ℚ_[7]] ℚ_[7] :=
      { toFun := fun z => ∑ k : Fin 14, (cert.w1 k : ℚ_[7]) * z k
        map_add' := fun z₁ z₂ => by simp [mul_add, Finset.sum_add_distrib]
        map_smul' := fun r z => by
          simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
          exact Finset.sum_congr rfl fun k _ => by ring }
    exact annihilates_all_of_finite_index (V := Fin 14 → ℚ_[7]) cert.L 5 cert.D cert.finite_index ω cert.ann1 (cert.ajAff u v h)
  have h_w2 : ∑ k : Fin 14, (cert.w2 k : ℚ_[7]) * cert.L (cert.ajAff u v h) k = 0 := by
    let ω : (Fin 14 → ℚ_[7]) →ₗ[ℚ_[7]] ℚ_[7] :=
      { toFun := fun z => ∑ k : Fin 14, (cert.w2 k : ℚ_[7]) * z k
        map_add' := fun z₁ z₂ => by simp [mul_add, Finset.sum_add_distrib]
        map_smul' := fun r z => by
          simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
          exact Finset.sum_congr rfl fun k _ => by ring }
    exact annihilates_all_of_finite_index (V := Fin 14 → ℚ_[7]) cert.L 5 cert.D cert.finite_index ω cert.ann2 (cert.ajAff u v h)
  have h_w5 : ∑ k : Fin 14, (cert.w5 k : ℚ_[7]) * cert.L (cert.ajAff u v h) k = 0 := by
    let ω : (Fin 14 → ℚ_[7]) →ₗ[ℚ_[7]] ℚ_[7] :=
      { toFun := fun z => ∑ k : Fin 14, (cert.w5 k : ℚ_[7]) * z k
        map_add' := fun z₁ z₂ => by simp [mul_add, Finset.sum_add_distrib]
        map_smul' := fun r z => by
          simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
          exact Finset.sum_congr rfl fun k _ => by ring }
    exact annihilates_all_of_finite_index (V := Fin 14 → ℚ_[7]) cert.L 5 cert.D cert.finite_index ω cert.ann5 (cert.ajAff u v h)
  have h_w6 : ∑ k : Fin 14, (cert.w6 k : ℚ_[7]) * cert.L (cert.ajAff u v h) k = 0 := by
    let ω : (Fin 14 → ℚ_[7]) →ₗ[ℚ_[7]] ℚ_[7] :=
      { toFun := fun z => ∑ k : Fin 14, (cert.w6 k : ℚ_[7]) * z k
        map_add' := fun z₁ z₂ => by simp [mul_add, Finset.sum_add_distrib]
        map_smul' := fun r z => by
          simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
          exact Finset.sum_congr rfl fun k _ => by ring }
    exact annihilates_all_of_finite_index (V := Fin 14 → ℚ_[7]) cert.L 5 cert.D cert.finite_index ω cert.ann6 (cert.ajAff u v h)
  have h_w8 : ∑ k : Fin 14, (cert.w8 k : ℚ_[7]) * cert.L (cert.ajAff u v h) k = 0 := by
    let ω : (Fin 14 → ℚ_[7]) →ₗ[ℚ_[7]] ℚ_[7] :=
      { toFun := fun z => ∑ k : Fin 14, (cert.w8 k : ℚ_[7]) * z k
        map_add' := fun z₁ z₂ => by simp [mul_add, Finset.sum_add_distrib]
        map_smul' := fun r z => by
          simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
          exact Finset.sum_congr rfl fun k _ => by ring }
    exact annihilates_all_of_finite_index (V := Fin 14 → ℚ_[7]) cert.L 5 cert.D cert.finite_index ω cert.ann8 (cert.ajAff u v h)
  have h_w9 : ∑ k : Fin 14, (cert.w9 k : ℚ_[7]) * cert.L (cert.ajAff u v h) k = 0 := by
    let ω : (Fin 14 → ℚ_[7]) →ₗ[ℚ_[7]] ℚ_[7] :=
      { toFun := fun z => ∑ k : Fin 14, (cert.w9 k : ℚ_[7]) * z k
        map_add' := fun z₁ z₂ => by simp [mul_add, Finset.sum_add_distrib]
        map_smul' := fun r z => by
          simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
          exact Finset.sum_congr rfl fun k _ => by ring }
    exact annihilates_all_of_finite_index (V := Fin 14 → ℚ_[7]) cert.L 5 cert.D cert.finite_index ω cert.ann9 (cert.ajAff u v h)
  have hz0_u := not_dvd_p_of_congr_int cert.hw_z0_congr t15_unit_z0_int
  match hd : cert.diskAff u v h with
  | T15Disk7.inf => exact absurd hd (cert.not_inf_of_affine u v h)
  | T15Disk7.zeroPos =>
    exact cert.u_eq_zero_of_t_zpos u v h hd (strassmann_unique_zero_at_zero cert.hF_zpos_0 cert.hF_zpos_eq hz0_u cert.hR_zpos_dvd _ (cert.t_zpos_zero_of_ann u v h hd h_w1))
  | T15Disk7.zeroNeg =>
    exact cert.u_eq_zero_of_t_zneg u v h hd (strassmann_unique_zero_at_zero cert.hF_zneg_0 cert.hF_zneg_eq (not_dvd_p_neg hz0_u) cert.hR_zneg_dvd _ (cert.t_zneg_zero_of_ann u v h hd h_w1))
  | T15Disk7.d1Pos =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d1_congr t15_unit_d1_int
    exact absurd (cert.t_d1pos_zero_of_ann u v h hd h_w6) (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d1pos hu cert.hdv_d1_dvd _)
  | T15Disk7.d1Neg =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d1_congr t15_unit_d1_int
    exact absurd (cert.t_d1neg_zero_of_ann u v h hd h_w6) (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d1neg (not_dvd_p_neg hu) cert.hdv_d1_dvd _)
  | T15Disk7.d2Pos =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d2_congr t15_unit_d2_int
    exact absurd (cert.t_d2pos_zero_of_ann u v h hd h_w5) (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d2pos hu cert.hdv_d2_dvd _)
  | T15Disk7.d2Neg =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d2_congr t15_unit_d2_int
    exact absurd (cert.t_d2neg_zero_of_ann u v h hd h_w5) (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d2neg (not_dvd_p_neg hu) cert.hdv_d2_dvd _)
  | T15Disk7.d3Pos =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d3_congr t15_unit_d3_int
    exact absurd (cert.t_d3pos_zero_of_ann u v h hd h_w2) (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d3pos hu cert.hdv_d3_dvd _)
  | T15Disk7.d3Neg =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d3_congr t15_unit_d3_int
    exact absurd (cert.t_d3neg_zero_of_ann u v h hd h_w2) (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d3neg (not_dvd_p_neg hu) cert.hdv_d3_dvd _)
  | T15Disk7.d5Pos =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d5_congr t15_unit_d5_int
    exact absurd (cert.t_d5pos_zero_of_ann u v h hd h_w8) (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d5pos hu cert.hdv_d5_dvd _)
  | T15Disk7.d5Neg =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d5_congr t15_unit_d5_int
    exact absurd (cert.t_d5neg_zero_of_ann u v h hd h_w8) (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d5neg (not_dvd_p_neg hu) cert.hdv_d5_dvd _)
  | T15Disk7.d6Pos =>
    have hdet := not_dvd_p_det_of_congr cert.ha0_d6_congr cert.hb0_d6_congr cert.hdA_d6_congr cert.hdB_d6_congr t15_det_d6_int
    exact absurd (cert.t_d6pos_zero_of_ann u v h hd h_w1 h_w2) (strassmann_two_diff_no_common_zero cert.hFA_d6pos cert.hFB_d6pos hdet _)
  | T15Disk7.d6Neg =>
    have hdet := not_dvd_p_det_of_congr cert.ha0_d6_congr cert.hb0_d6_congr cert.hdA_d6_congr cert.hdB_d6_congr t15_det_d6_int
    exact absurd (cert.t_d6neg_zero_of_ann u v h hd h_w1 h_w2) (strassmann_involution_symmetric cert.hFA_d6neg cert.hFB_d6neg hdet _)

theorem t15_no_pos_goormaghtigh_of_cert_p7 (cert : T15ColemanCertP7)
    (y : ℕ) (hy : 0 < y) (v : ℚ) (h : v ^ 2 = fCurveQ 14 (4 / (y : ℚ))) : False := by
  have hu0 : (4 / (y : ℚ)) = 0 := C15_affine_u_eq_zero_of_cert_p7 cert (4 / (y : ℚ)) v h
  have hy0 : (y : ℚ) ≠ 0 := Nat.cast_ne_zero.mpr hy.ne'
  have : (4 : ℚ) = 0 := (div_eq_zero_iff.mp hu0).resolve_right hy0
  norm_num at this


/-! ### Section for `t17` (`C_17`, genus 16, rank 5, `p = 11`, GRH=1 (t17_selmer certify=0)) -/

def t17_fcoeffs : List ℤ := [5, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1]
def t17Mod (u : ZMod 11) : ZMod 11 := evalMod 11 t17_fcoeffs u
def t17JCard11 : ℕ := 43132953930433176
theorem t17_orbit_orders_dvd_card : 21566476965216588 ∣ t17JCard11 ∧ 937672911531156 ∣ t17JCard11 ∧ 3594412827536098 ∣ t17JCard11 ∧ 10783238482608294 ∣ t17JCard11 ∧ 3594412827536098 ∣ t17JCard11 := by
  unfold t17JCard11; norm_num

def t17AffinePts11 : List (ZMod 11 × ZMod 11) := [(0, 4), (0, 7), (1, 2), (1, 9), (4, 4), (4, 7), (9, 5), (9, 6), (10, 5), (10, 6)]
theorem t17AffinePts11_complete :
    t17AffinePts11.length = 10 ∧
    ∀ u v : ZMod 11, v ^ 2 = t17Mod u ↔ (u, v) ∈ t17AffinePts11 :=
  ⟨by decide, fun u v => by fin_cases u <;> fin_cases v <;> decide⟩

theorem t17_known_reduction_11 :
    (4294967296 : ZMod 11) = 4 ∧ (-4294967296 : ZMod 11) = 7 ∧
    ((0 : ZMod 11), (4 : ZMod 11)) ∈ t17AffinePts11 ∧
    ((0 : ZMod 11), (7 : ZMod 11)) ∈ t17AffinePts11 := by decide

/-- Exact `5×5` minor of `L / 11` on 0-indexed cols `[0, 1, 2, 3, 4]` mod `11` has nonzero determinant. -/
def t17_L1piv : Matrix (Fin 5) (Fin 5) (ZMod 11) :=
  !![1, 8, 4, 3, 7;
    1, 2, 1, 8, 5;
    4, 2, 5, 0, 7;
    8, 8, 3, 10, 10;
    2, 3, 4, 10, 7]
def t17_Emat : Matrix (Fin 5) (Fin 5) (ZMod 11) :=
  !![1, 0, 0, 0, 0;
    10, 1, 0, 0, 0;
    1, 6, 1, 0, 0;
    8, 5, 3, 1, 0;
    8, 0, 1, 1, 1]
def t17_Umat : Matrix (Fin 5) (Fin 5) (ZMod 11) :=
  !![1, 8, 4, 3, 7;
    0, 5, 8, 5, 9;
    0, 0, 4, 7, 0;
    0, 0, 0, 8, 2;
    0, 0, 0, 0, 3]
theorem t17_E_mul_L1piv_eq_U : t17_Emat * t17_L1piv = t17_Umat := by
  ext i j; fin_cases i <;> fin_cases j <;> simp [t17_Emat, t17_L1piv, t17_Umat, Matrix.mul_apply, Fin.sum_univ_succ] <;> decide
theorem t17_Umat_upper : t17_Umat.IsUpperTriangular := by
  intro i j hij; fin_cases i <;> fin_cases j <;> simp [t17_Umat] at hij ⊢
theorem t17_Umat_det_ne_zero : t17_Umat.det ≠ 0 := by
  rw [Matrix.det_of_isUpperTriangular t17_Umat_upper]
  simp [t17_Umat, Fin.prod_univ_succ]
  decide
theorem t17_L1piv_det_ne_zero : t17_L1piv.det ≠ 0 := by
  intro h
  apply t17_Umat_det_ne_zero
  rw [← t17_E_mul_L1piv_eq_U, Matrix.det_mul, h, mul_zero]

def t17_L0 : List ℤ := [12958, 12430, 4642, 1969, 6006, 7667, 8679, 12628, 13673, 1199, 2024, 7997, 3146, 4356, 2178, 4686]
def t17_L1 : List ℤ := [8965, 4499, 10054, 1661, 11913, 1144, 7579, 11308, 12617, 6919, 8448, 2079, 913, 946, 13013, 8118]
def t17_L2 : List ℤ := [10087, 7282, 13365, 5687, 12782, 10747, 9053, 5632, 4851, 6259, 12617, 6809, 7700, 11781, 5423, 12870]
def t17_L3 : List ℤ := [1661, 2145, 12617, 10516, 2046, 1078, 6259, 11825, 627, 10879, 12166, 6864, 14630, 14421, 7205, 5027]
def t17_L4 : List ℤ := [1474, 7293, 5973, 8338, 12903, 7249, 8162, 2079, 14069, 10615, 9009, 11759, 13783, 308, 2442, 7876]
def t17_w1 : List ℤ := [2500, 5843, 11000, 1680, 7995, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
def t17_w2 : List ℤ := [13427, 1756, 8431, 3394, 206, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0]
def t17_w3 : List ℤ := [12865, 6508, 392, 14185, 14526, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0]
def t17_w11 : List ℤ := [6203, 4698, 12007, 1116, 11492, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1]
theorem t17_ortho_mod_11_4 :
    (11 : ℤ) ^ 4 ∣ dotList t17_w1 t17_L0 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w1 t17_L1 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w1 t17_L2 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w1 t17_L3 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w1 t17_L4 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w2 t17_L0 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w2 t17_L1 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w2 t17_L2 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w2 t17_L3 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w2 t17_L4 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w3 t17_L0 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w3 t17_L1 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w3 t17_L2 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w3 t17_L3 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w3 t17_L4 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w11 t17_L0 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w11 t17_L1 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w11 t17_L2 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w11 t17_L3 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w11 t17_L4 := by
  refine ⟨by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide⟩

theorem t17_unit_oo_int : ¬ ((11 : ℤ) ∣ (1 : ℤ)) := by norm_num
theorem t17_unit_z0_int : ¬ ((11 : ℤ) ∣ (3 : ℤ)) := by norm_num
theorem t17_unit_d1_int : ¬ ((11 : ℤ) ∣ (10 : ℤ)) := by norm_num
theorem t17_det_d4_int : ¬ ((11 : ℤ) ∣ ((8 : ℤ) * 10 - (4 : ℤ) * 1)) := by norm_num
theorem t17_unit_d9_int : ¬ ((11 : ℤ) ∣ (4 : ℤ)) := by norm_num
theorem t17_det_d10_int : ¬ ((11 : ℤ) ∣ ((6 : ℤ) * 8 - (7 : ℤ) * 1)) := by norm_num

inductive T17Disk11 | inf | zeroPos | zeroNeg | d1Pos | d1Neg | d4Pos | d4Neg | d9Pos | d9Neg | d10Pos | d10Neg deriving DecidableEq

/-- Minimal explicit obligations for `t17` (`C_17`, genus 16, rank 5, `p = 11`, GRH=1 (t17_selmer certify=0)).
    Full finite-index MW-rank `5` closure. -/
structure T17ColemanCertP11 where
  J : Type*
  [instAddCommGroup : AddCommGroup J]
  D : Fin 5 → J
  L : J →+ (Fin 16 → ℚ_[11])
  finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 5 → ℤ), n ≠ 0 ∧ n • x = ∑ i, c i • D i
  w1 : Fin 16 → ℤ_[11]
  ann1 : ∀ i : Fin 5, ∑ k : Fin 16, (w1 k : ℚ_[11]) * L (D i) k = 0
  w2 : Fin 16 → ℤ_[11]
  ann2 : ∀ i : Fin 5, ∑ k : Fin 16, (w2 k : ℚ_[11]) * L (D i) k = 0
  w3 : Fin 16 → ℤ_[11]
  ann3 : ∀ i : Fin 5, ∑ k : Fin 16, (w3 k : ℚ_[11]) * L (D i) k = 0
  w11 : Fin 16 → ℤ_[11]
  ann11 : ∀ i : Fin 5, ∑ k : Fin 16, (w11 k : ℚ_[11]) * L (D i) k = 0
  hw_z0_congr : (11 : ℤ_[11]) ∣ w1 0 - (3 : ℤ_[11])
  ajAff : (u v : ℚ) → v ^ 2 = fCurveQ 16 u → J
  diskAff : (u v : ℚ) → v ^ 2 = fCurveQ 16 u → T17Disk11
  not_inf_of_affine : ∀ (u v : ℚ) (h : v ^ 2 = fCurveQ 16 u), diskAff u v h ≠ T17Disk11.inf
  F_zpos : ℤ_[11] → ℤ_[11]
  R_zpos : ℤ_[11] → ℤ_[11]
  hF_zpos_0 : F_zpos 0 = 0
  hF_zpos_eq : ∀ w, F_zpos w = w1 0 * w + R_zpos w
  hR_zpos_dvd : ∀ w, (11 : ℤ_[11]) * w ∣ R_zpos w
  t_zpos : (u v : ℚ) → v ^ 2 = fCurveQ 16 u → ℤ_[11]
  t_zpos_zero_of_ann : ∀ u v h, diskAff u v h = T17Disk11.zeroPos →
    (∑ k : Fin 16, (w1 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_zpos (t_zpos u v h) = 0
  u_eq_zero_of_t_zpos : ∀ u v h, diskAff u v h = T17Disk11.zeroPos → t_zpos u v h = 0 → u = 0
  F_zneg : ℤ_[11] → ℤ_[11]
  R_zneg : ℤ_[11] → ℤ_[11]
  hF_zneg_0 : F_zneg 0 = 0
  hF_zneg_eq : ∀ w, F_zneg w = (-w1 0) * w + R_zneg w
  hR_zneg_dvd : ∀ w, (11 : ℤ_[11]) * w ∣ R_zneg w
  t_zneg : (u v : ℚ) → v ^ 2 = fCurveQ 16 u → ℤ_[11]
  t_zneg_zero_of_ann : ∀ u v h, diskAff u v h = T17Disk11.zeroNeg →
    (∑ k : Fin 16, (w1 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_zneg (t_zneg u v h) = 0
  u_eq_zero_of_t_zneg : ∀ u v h, diskAff u v h = T17Disk11.zeroNeg → t_zneg u v h = 0 → u = 0
  u0_d1 : ℤ_[11]
  hu0_d1_congr : (11 : ℤ_[11]) ∣ u0_d1 - (10 : ℤ_[11])
  dv_d1 : ℤ_[11]
  hdv_d1_dvd : (11 : ℤ_[11]) ∣ dv_d1
  F_d1pos : ℤ_[11] → ℤ_[11]
  R_d1pos : ℤ_[11] → ℤ_[11]
  hF_d1pos : ∀ w, F_d1pos w = (11 : ℤ_[11]) * u0_d1 + (11 : ℤ_[11]) * dv_d1 * w + (11 : ℤ_[11]) ^ 2 * R_d1pos w
  t_d1pos : (u v : ℚ) → v ^ 2 = fCurveQ 16 u → ℤ_[11]
  t_d1pos_zero_of_ann : ∀ u v h, diskAff u v h = T17Disk11.d1Pos →
    (∑ k : Fin 16, (w3 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_d1pos (t_d1pos u v h) = 0
  F_d1neg : ℤ_[11] → ℤ_[11]
  R_d1neg : ℤ_[11] → ℤ_[11]
  hF_d1neg : ∀ w, F_d1neg w = (11 : ℤ_[11]) * (-u0_d1) + (11 : ℤ_[11]) * dv_d1 * w + (11 : ℤ_[11]) ^ 2 * R_d1neg w
  t_d1neg : (u v : ℚ) → v ^ 2 = fCurveQ 16 u → ℤ_[11]
  t_d1neg_zero_of_ann : ∀ u v h, diskAff u v h = T17Disk11.d1Neg →
    (∑ k : Fin 16, (w3 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_d1neg (t_d1neg u v h) = 0
  a0_d4 : ℤ_[11]
  b0_d4 : ℤ_[11]
  dA_d4 : ℤ_[11]
  dB_d4 : ℤ_[11]
  ha0_d4_congr : (11 : ℤ_[11]) ∣ a0_d4 - (8 : ℤ_[11])
  hb0_d4_congr : (11 : ℤ_[11]) ∣ b0_d4 - (4 : ℤ_[11])
  hdA_d4_congr : (11 : ℤ_[11]) ∣ dA_d4 - (1 : ℤ_[11])
  hdB_d4_congr : (11 : ℤ_[11]) ∣ dB_d4 - (10 : ℤ_[11])
  FA_d4pos : ℤ_[11] → ℤ_[11]
  FB_d4pos : ℤ_[11] → ℤ_[11]
  RA_d4pos : ℤ_[11] → ℤ_[11]
  RB_d4pos : ℤ_[11] → ℤ_[11]
  hFA_d4pos : ∀ w, FA_d4pos w = (11 : ℤ_[11]) * a0_d4 + (11 : ℤ_[11]) * dA_d4 * w + (11 : ℤ_[11]) ^ 2 * RA_d4pos w
  hFB_d4pos : ∀ w, FB_d4pos w = (11 : ℤ_[11]) * b0_d4 + (11 : ℤ_[11]) * dB_d4 * w + (11 : ℤ_[11]) ^ 2 * RB_d4pos w
  t_d4pos : (u v : ℚ) → v ^ 2 = fCurveQ 16 u → ℤ_[11]
  t_d4pos_zero_of_ann : ∀ u v h, diskAff u v h = T17Disk11.d4Pos →
    (∑ k : Fin 16, (w1 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 16, (w2 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    FA_d4pos (t_d4pos u v h) = 0 ∧ FB_d4pos (t_d4pos u v h) = 0
  FA_d4neg : ℤ_[11] → ℤ_[11]
  FB_d4neg : ℤ_[11] → ℤ_[11]
  RA_d4neg : ℤ_[11] → ℤ_[11]
  RB_d4neg : ℤ_[11] → ℤ_[11]
  hFA_d4neg : ∀ w, FA_d4neg w = (11 : ℤ_[11]) * (-a0_d4) + (11 : ℤ_[11]) * dA_d4 * w + (11 : ℤ_[11]) ^ 2 * RA_d4neg w
  hFB_d4neg : ∀ w, FB_d4neg w = (11 : ℤ_[11]) * (-b0_d4) + (11 : ℤ_[11]) * dB_d4 * w + (11 : ℤ_[11]) ^ 2 * RB_d4neg w
  t_d4neg : (u v : ℚ) → v ^ 2 = fCurveQ 16 u → ℤ_[11]
  t_d4neg_zero_of_ann : ∀ u v h, diskAff u v h = T17Disk11.d4Neg →
    (∑ k : Fin 16, (w1 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 16, (w2 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    FA_d4neg (t_d4neg u v h) = 0 ∧ FB_d4neg (t_d4neg u v h) = 0
  u0_d9 : ℤ_[11]
  hu0_d9_congr : (11 : ℤ_[11]) ∣ u0_d9 - (4 : ℤ_[11])
  dv_d9 : ℤ_[11]
  hdv_d9_dvd : (11 : ℤ_[11]) ∣ dv_d9
  F_d9pos : ℤ_[11] → ℤ_[11]
  R_d9pos : ℤ_[11] → ℤ_[11]
  hF_d9pos : ∀ w, F_d9pos w = (11 : ℤ_[11]) * u0_d9 + (11 : ℤ_[11]) * dv_d9 * w + (11 : ℤ_[11]) ^ 2 * R_d9pos w
  t_d9pos : (u v : ℚ) → v ^ 2 = fCurveQ 16 u → ℤ_[11]
  t_d9pos_zero_of_ann : ∀ u v h, diskAff u v h = T17Disk11.d9Pos →
    (∑ k : Fin 16, (w11 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_d9pos (t_d9pos u v h) = 0
  F_d9neg : ℤ_[11] → ℤ_[11]
  R_d9neg : ℤ_[11] → ℤ_[11]
  hF_d9neg : ∀ w, F_d9neg w = (11 : ℤ_[11]) * (-u0_d9) + (11 : ℤ_[11]) * dv_d9 * w + (11 : ℤ_[11]) ^ 2 * R_d9neg w
  t_d9neg : (u v : ℚ) → v ^ 2 = fCurveQ 16 u → ℤ_[11]
  t_d9neg_zero_of_ann : ∀ u v h, diskAff u v h = T17Disk11.d9Neg →
    (∑ k : Fin 16, (w11 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_d9neg (t_d9neg u v h) = 0
  a0_d10 : ℤ_[11]
  b0_d10 : ℤ_[11]
  dA_d10 : ℤ_[11]
  dB_d10 : ℤ_[11]
  ha0_d10_congr : (11 : ℤ_[11]) ∣ a0_d10 - (6 : ℤ_[11])
  hb0_d10_congr : (11 : ℤ_[11]) ∣ b0_d10 - (7 : ℤ_[11])
  hdA_d10_congr : (11 : ℤ_[11]) ∣ dA_d10 - (1 : ℤ_[11])
  hdB_d10_congr : (11 : ℤ_[11]) ∣ dB_d10 - (8 : ℤ_[11])
  FA_d10pos : ℤ_[11] → ℤ_[11]
  FB_d10pos : ℤ_[11] → ℤ_[11]
  RA_d10pos : ℤ_[11] → ℤ_[11]
  RB_d10pos : ℤ_[11] → ℤ_[11]
  hFA_d10pos : ∀ w, FA_d10pos w = (11 : ℤ_[11]) * a0_d10 + (11 : ℤ_[11]) * dA_d10 * w + (11 : ℤ_[11]) ^ 2 * RA_d10pos w
  hFB_d10pos : ∀ w, FB_d10pos w = (11 : ℤ_[11]) * b0_d10 + (11 : ℤ_[11]) * dB_d10 * w + (11 : ℤ_[11]) ^ 2 * RB_d10pos w
  t_d10pos : (u v : ℚ) → v ^ 2 = fCurveQ 16 u → ℤ_[11]
  t_d10pos_zero_of_ann : ∀ u v h, diskAff u v h = T17Disk11.d10Pos →
    (∑ k : Fin 16, (w1 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 16, (w2 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    FA_d10pos (t_d10pos u v h) = 0 ∧ FB_d10pos (t_d10pos u v h) = 0
  FA_d10neg : ℤ_[11] → ℤ_[11]
  FB_d10neg : ℤ_[11] → ℤ_[11]
  RA_d10neg : ℤ_[11] → ℤ_[11]
  RB_d10neg : ℤ_[11] → ℤ_[11]
  hFA_d10neg : ∀ w, FA_d10neg w = (11 : ℤ_[11]) * (-a0_d10) + (11 : ℤ_[11]) * dA_d10 * w + (11 : ℤ_[11]) ^ 2 * RA_d10neg w
  hFB_d10neg : ∀ w, FB_d10neg w = (11 : ℤ_[11]) * (-b0_d10) + (11 : ℤ_[11]) * dB_d10 * w + (11 : ℤ_[11]) ^ 2 * RB_d10neg w
  t_d10neg : (u v : ℚ) → v ^ 2 = fCurveQ 16 u → ℤ_[11]
  t_d10neg_zero_of_ann : ∀ u v h, diskAff u v h = T17Disk11.d10Neg →
    (∑ k : Fin 16, (w1 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 16, (w2 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    FA_d10neg (t_d10neg u v h) = 0 ∧ FB_d10neg (t_d10neg u v h) = 0

attribute [instance] T17ColemanCertP11.instAddCommGroup

theorem C17_affine_u_eq_zero_of_cert_p11 (cert : T17ColemanCertP11)
    (u v : ℚ) (h : v ^ 2 = fCurveQ 16 u) : u = 0 := by
  have h_w1 : ∑ k : Fin 16, (cert.w1 k : ℚ_[11]) * cert.L (cert.ajAff u v h) k = 0 := by
    let ω : (Fin 16 → ℚ_[11]) →ₗ[ℚ_[11]] ℚ_[11] :=
      { toFun := fun z => ∑ k : Fin 16, (cert.w1 k : ℚ_[11]) * z k
        map_add' := fun z₁ z₂ => by simp [mul_add, Finset.sum_add_distrib]
        map_smul' := fun r z => by
          simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
          exact Finset.sum_congr rfl fun k _ => by ring }
    exact annihilates_all_of_finite_index (V := Fin 16 → ℚ_[11]) cert.L 5 cert.D cert.finite_index ω cert.ann1 (cert.ajAff u v h)
  have h_w2 : ∑ k : Fin 16, (cert.w2 k : ℚ_[11]) * cert.L (cert.ajAff u v h) k = 0 := by
    let ω : (Fin 16 → ℚ_[11]) →ₗ[ℚ_[11]] ℚ_[11] :=
      { toFun := fun z => ∑ k : Fin 16, (cert.w2 k : ℚ_[11]) * z k
        map_add' := fun z₁ z₂ => by simp [mul_add, Finset.sum_add_distrib]
        map_smul' := fun r z => by
          simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
          exact Finset.sum_congr rfl fun k _ => by ring }
    exact annihilates_all_of_finite_index (V := Fin 16 → ℚ_[11]) cert.L 5 cert.D cert.finite_index ω cert.ann2 (cert.ajAff u v h)
  have h_w3 : ∑ k : Fin 16, (cert.w3 k : ℚ_[11]) * cert.L (cert.ajAff u v h) k = 0 := by
    let ω : (Fin 16 → ℚ_[11]) →ₗ[ℚ_[11]] ℚ_[11] :=
      { toFun := fun z => ∑ k : Fin 16, (cert.w3 k : ℚ_[11]) * z k
        map_add' := fun z₁ z₂ => by simp [mul_add, Finset.sum_add_distrib]
        map_smul' := fun r z => by
          simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
          exact Finset.sum_congr rfl fun k _ => by ring }
    exact annihilates_all_of_finite_index (V := Fin 16 → ℚ_[11]) cert.L 5 cert.D cert.finite_index ω cert.ann3 (cert.ajAff u v h)
  have h_w11 : ∑ k : Fin 16, (cert.w11 k : ℚ_[11]) * cert.L (cert.ajAff u v h) k = 0 := by
    let ω : (Fin 16 → ℚ_[11]) →ₗ[ℚ_[11]] ℚ_[11] :=
      { toFun := fun z => ∑ k : Fin 16, (cert.w11 k : ℚ_[11]) * z k
        map_add' := fun z₁ z₂ => by simp [mul_add, Finset.sum_add_distrib]
        map_smul' := fun r z => by
          simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
          exact Finset.sum_congr rfl fun k _ => by ring }
    exact annihilates_all_of_finite_index (V := Fin 16 → ℚ_[11]) cert.L 5 cert.D cert.finite_index ω cert.ann11 (cert.ajAff u v h)
  have hz0_u := not_dvd_p_of_congr_int cert.hw_z0_congr t17_unit_z0_int
  match hd : cert.diskAff u v h with
  | T17Disk11.inf => exact absurd hd (cert.not_inf_of_affine u v h)
  | T17Disk11.zeroPos =>
    exact cert.u_eq_zero_of_t_zpos u v h hd (strassmann_unique_zero_at_zero cert.hF_zpos_0 cert.hF_zpos_eq hz0_u cert.hR_zpos_dvd _ (cert.t_zpos_zero_of_ann u v h hd h_w1))
  | T17Disk11.zeroNeg =>
    exact cert.u_eq_zero_of_t_zneg u v h hd (strassmann_unique_zero_at_zero cert.hF_zneg_0 cert.hF_zneg_eq (not_dvd_p_neg hz0_u) cert.hR_zneg_dvd _ (cert.t_zneg_zero_of_ann u v h hd h_w1))
  | T17Disk11.d1Pos =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d1_congr t17_unit_d1_int
    exact absurd (cert.t_d1pos_zero_of_ann u v h hd h_w3) (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d1pos hu cert.hdv_d1_dvd _)
  | T17Disk11.d1Neg =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d1_congr t17_unit_d1_int
    exact absurd (cert.t_d1neg_zero_of_ann u v h hd h_w3) (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d1neg (not_dvd_p_neg hu) cert.hdv_d1_dvd _)
  | T17Disk11.d4Pos =>
    have hdet := not_dvd_p_det_of_congr cert.ha0_d4_congr cert.hb0_d4_congr cert.hdA_d4_congr cert.hdB_d4_congr t17_det_d4_int
    exact absurd (cert.t_d4pos_zero_of_ann u v h hd h_w1 h_w2) (strassmann_two_diff_no_common_zero cert.hFA_d4pos cert.hFB_d4pos hdet _)
  | T17Disk11.d4Neg =>
    have hdet := not_dvd_p_det_of_congr cert.ha0_d4_congr cert.hb0_d4_congr cert.hdA_d4_congr cert.hdB_d4_congr t17_det_d4_int
    exact absurd (cert.t_d4neg_zero_of_ann u v h hd h_w1 h_w2) (strassmann_involution_symmetric cert.hFA_d4neg cert.hFB_d4neg hdet _)
  | T17Disk11.d9Pos =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d9_congr t17_unit_d9_int
    exact absurd (cert.t_d9pos_zero_of_ann u v h hd h_w11) (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d9pos hu cert.hdv_d9_dvd _)
  | T17Disk11.d9Neg =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d9_congr t17_unit_d9_int
    exact absurd (cert.t_d9neg_zero_of_ann u v h hd h_w11) (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d9neg (not_dvd_p_neg hu) cert.hdv_d9_dvd _)
  | T17Disk11.d10Pos =>
    have hdet := not_dvd_p_det_of_congr cert.ha0_d10_congr cert.hb0_d10_congr cert.hdA_d10_congr cert.hdB_d10_congr t17_det_d10_int
    exact absurd (cert.t_d10pos_zero_of_ann u v h hd h_w1 h_w2) (strassmann_two_diff_no_common_zero cert.hFA_d10pos cert.hFB_d10pos hdet _)
  | T17Disk11.d10Neg =>
    have hdet := not_dvd_p_det_of_congr cert.ha0_d10_congr cert.hb0_d10_congr cert.hdA_d10_congr cert.hdB_d10_congr t17_det_d10_int
    exact absurd (cert.t_d10neg_zero_of_ann u v h hd h_w1 h_w2) (strassmann_involution_symmetric cert.hFA_d10neg cert.hFB_d10neg hdet _)

theorem t17_no_pos_goormaghtigh_of_cert_p11 (cert : T17ColemanCertP11)
    (y : ℕ) (hy : 0 < y) (v : ℚ) (h : v ^ 2 = fCurveQ 16 (4 / (y : ℚ))) : False := by
  have hu0 : (4 / (y : ℚ)) = 0 := C17_affine_u_eq_zero_of_cert_p11 cert (4 / (y : ℚ)) v h
  have hy0 : (y : ℚ) ≠ 0 := Nat.cast_ne_zero.mpr hy.ne'
  have : (4 : ℚ) = 0 := (div_eq_zero_iff.mp hu0).resolve_right hy0
  norm_num at this


/-! ### Section for `t19b` (`C_19`, genus 18, rank 1, `p = 11`, GRH=1 (Stoll Thm 2.1 Gamma=<D0>: solve121_c19iso cond1=1 isoUsed=0 + stoll_q_c19 cond2=1 Branch B)) -/

def t19b_fcoeffs : List ℤ := [4, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1]
def t19bMod (u : ZMod 11) : ZMod 11 := evalMod 11 t19b_fcoeffs u
def t19bJCard11 : ℕ := 6570440226747364432
theorem t19b_orbit_orders_dvd_card : 821305028343420554 ∣ t19bJCard11 := by
  unfold t19bJCard11; norm_num

def t19bAffinePts11 : List (ZMod 11 × ZMod 11) := [(0, 2), (0, 9), (1, 3), (1, 8), (3, 5), (3, 6), (5, 4), (5, 7), (8, 3), (8, 8), (10, 4), (10, 7), (9, 0)]
theorem t19bAffinePts11_complete :
    t19bAffinePts11.length = 13 ∧
    ∀ u v : ZMod 11, v ^ 2 = t19bMod u ↔ (u, v) ∈ t19bAffinePts11 :=
  by
    have heq : ∀ u : ZMod 11, t19bMod u = evalMod 11 [4, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3] u + u ^ 19 * evalMod 11 [9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1] u := fun u => by
      unfold t19bMod t19b_fcoeffs
      exact evalMod_append 11 [4, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3] [9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1] u
    exact ⟨by decide, fun u v => by rw [heq u]; fin_cases u <;> fin_cases v <;> decide⟩

theorem t19b_known_reduction_11 :
    (68719476736 : ZMod 11) = 9 ∧ (-68719476736 : ZMod 11) = 2 ∧
    ((0 : ZMod 11), (9 : ZMod 11)) ∈ t19bAffinePts11 ∧
    ((0 : ZMod 11), (2 : ZMod 11)) ∈ t19bAffinePts11 := by decide

/-- Exact `1×1` minor of `L / 11` on 0-indexed cols `[0]` mod `11` has nonzero determinant. -/
def t19b_L1piv : Matrix (Fin 1) (Fin 1) (ZMod 11) :=
  !![10]
theorem t19b_L1piv_det_ne_zero : t19b_L1piv.det ≠ 0 := by
  simp [t19b_L1piv]; decide

def t19b_L0 : List ℤ := [9306, 4224, 12111, 12573, 8569, 825, 11561, 11, 13574, 11022, 12221, 1485, 10351, 10659, 14179, 13420, 6633, 7436]
def t19b_w1 : List ℤ := [10185, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
def t19b_w6 : List ℤ := [11457, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
def t19b_w7 : List ℤ := [3510, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
def t19b_w11 : List ℤ := [5338, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0]
def t19b_w15 : List ℤ := [9690, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0]
def t19b_w17 : List ℤ := [11566, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1]
theorem t19b_ortho_mod_11_4 :
    (11 : ℤ) ^ 4 ∣ dotList t19b_w1 t19b_L0 ∧
    (11 : ℤ) ^ 4 ∣ dotList t19b_w6 t19b_L0 ∧
    (11 : ℤ) ^ 4 ∣ dotList t19b_w7 t19b_L0 ∧
    (11 : ℤ) ^ 4 ∣ dotList t19b_w11 t19b_L0 ∧
    (11 : ℤ) ^ 4 ∣ dotList t19b_w15 t19b_L0 ∧
    (11 : ℤ) ^ 4 ∣ dotList t19b_w17 t19b_L0 := by
  refine ⟨by decide, by decide, by decide, by decide, by decide, by decide⟩

theorem t19b_unit_oo_int : ¬ ((11 : ℤ) ∣ (1 : ℤ)) := by norm_num
theorem t19b_unit_z0_int : ¬ ((11 : ℤ) ∣ (10 : ℤ)) := by norm_num
theorem t19b_unit_W9_int : ¬ ((11 : ℤ) ∣ (8 : ℤ)) := by norm_num
theorem t19b_unit_d1_int : ¬ ((11 : ℤ) ∣ (8 : ℤ)) := by norm_num
theorem t19b_unit_d3_int : ¬ ((11 : ℤ) ∣ (1 : ℤ)) := by norm_num
theorem t19b_unit_d5_int : ¬ ((11 : ℤ) ∣ (6 : ℤ)) := by norm_num
theorem t19b_unit_d8_int : ¬ ((11 : ℤ) ∣ (8 : ℤ)) := by norm_num
theorem t19b_unit_d10_int : ¬ ((11 : ℤ) ∣ (4 : ℤ)) := by norm_num

inductive T19BDisk11 | inf | zeroPos | zeroNeg | W9 | d1Pos | d1Neg | d3Pos | d3Neg | d5Pos | d5Neg | d8Pos | d8Neg | d10Pos | d10Neg deriving DecidableEq

/-- Minimal explicit obligations for `t19b` (`C_19`, genus 18, rank 1, `p = 11`, GRH=1 (Stoll Thm 2.1 Gamma=<D0>: solve121_c19iso cond1=1 isoUsed=0 + stoll_q_c19 cond2=1 Branch B)).
    Stoll Thm 2.1 `Γ = ⟨D_0⟩` endgame-disk closure: Branch B y≡4 mod 8 endgame disk. -/
structure T19BColemanCertP11 where
  J : Type*
  [instAddCommGroup : AddCommGroup J]
  D : Fin 1 → J
  L : J →+ (Fin 18 → ℚ_[11])
  endgame_sat : J → Prop
  finite_index_endgame : ∀ x : J, endgame_sat x → ∃ (n : ℕ) (c : Fin 1 → ℤ), n ≠ 0 ∧ n • x = ∑ i, c i • D i
  w1 : Fin 18 → ℤ_[11]
  ann1 : ∀ i : Fin 1, ∑ k : Fin 18, (w1 k : ℚ_[11]) * L (D i) k = 0
  w6 : Fin 18 → ℤ_[11]
  ann6 : ∀ i : Fin 1, ∑ k : Fin 18, (w6 k : ℚ_[11]) * L (D i) k = 0
  w7 : Fin 18 → ℤ_[11]
  ann7 : ∀ i : Fin 1, ∑ k : Fin 18, (w7 k : ℚ_[11]) * L (D i) k = 0
  w11 : Fin 18 → ℤ_[11]
  ann11 : ∀ i : Fin 1, ∑ k : Fin 18, (w11 k : ℚ_[11]) * L (D i) k = 0
  w15 : Fin 18 → ℤ_[11]
  ann15 : ∀ i : Fin 1, ∑ k : Fin 18, (w15 k : ℚ_[11]) * L (D i) k = 0
  w17 : Fin 18 → ℤ_[11]
  ann17 : ∀ i : Fin 1, ∑ k : Fin 18, (w17 k : ℚ_[11]) * L (D i) k = 0
  hw_z0_congr : (11 : ℤ_[11]) ∣ w1 0 - (10 : ℤ_[11])
  cW9 : ℤ_[11]
  hcW9_congr : (11 : ℤ_[11]) ∣ cW9 - (8 : ℤ_[11])
  ajAff : (u v : ℚ) → v ^ 2 = fCurveQ 18 u → J
  in_endgame : (u v : ℚ) → (h : v ^ 2 = fCurveQ 18 u) → endgame_sat (ajAff u v h)
  diskAff : (u v : ℚ) → v ^ 2 = fCurveQ 18 u → T19BDisk11
  not_inf_of_affine : ∀ (u v : ℚ) (h : v ^ 2 = fCurveQ 18 u), diskAff u v h ≠ T19BDisk11.inf
  F_zpos : ℤ_[11] → ℤ_[11]
  R_zpos : ℤ_[11] → ℤ_[11]
  hF_zpos_0 : F_zpos 0 = 0
  hF_zpos_eq : ∀ w, F_zpos w = w1 0 * w + R_zpos w
  hR_zpos_dvd : ∀ w, (11 : ℤ_[11]) * w ∣ R_zpos w
  t_zpos : (u v : ℚ) → v ^ 2 = fCurveQ 18 u → ℤ_[11]
  t_zpos_zero_of_ann : ∀ u v h, diskAff u v h = T19BDisk11.zeroPos →
    (∑ k : Fin 18, (w1 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_zpos (t_zpos u v h) = 0
  u_eq_zero_of_t_zpos : ∀ u v h, diskAff u v h = T19BDisk11.zeroPos → t_zpos u v h = 0 → u = 0
  F_zneg : ℤ_[11] → ℤ_[11]
  R_zneg : ℤ_[11] → ℤ_[11]
  hF_zneg_0 : F_zneg 0 = 0
  hF_zneg_eq : ∀ w, F_zneg w = (-w1 0) * w + R_zneg w
  hR_zneg_dvd : ∀ w, (11 : ℤ_[11]) * w ∣ R_zneg w
  t_zneg : (u v : ℚ) → v ^ 2 = fCurveQ 18 u → ℤ_[11]
  t_zneg_zero_of_ann : ∀ u v h, diskAff u v h = T19BDisk11.zeroNeg →
    (∑ k : Fin 18, (w1 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_zneg (t_zneg u v h) = 0
  u_eq_zero_of_t_zneg : ∀ u v h, diskAff u v h = T19BDisk11.zeroNeg → t_zneg u v h = 0 → u = 0
  F_W9 : ℤ_[11] → ℤ_[11]
  R_W9 : ℤ_[11] → ℤ_[11]
  hF_W9_0 : F_W9 0 = 0
  hF_W9_eq : ∀ w, F_W9 w = cW9 * w + R_W9 w
  hR_W9_dvd : ∀ w, (11 : ℤ_[11]) * w ∣ R_W9 w
  t_W9 : (u v : ℚ) → v ^ 2 = fCurveQ 18 u → ℤ_[11]
  t_W9_zero_of_ann : ∀ u v h, diskAff u v h = T19BDisk11.W9 →
    (∑ k : Fin 18, (w1 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_W9 (t_W9 u v h) = 0
  v_eq_zero_of_t_W9 : ∀ u v h, diskAff u v h = T19BDisk11.W9 → t_W9 u v h = 0 → v = 0
  u0_d1 : ℤ_[11]
  hu0_d1_congr : (11 : ℤ_[11]) ∣ u0_d1 - (8 : ℤ_[11])
  dv_d1 : ℤ_[11]
  hdv_d1_dvd : (11 : ℤ_[11]) ∣ dv_d1
  F_d1pos : ℤ_[11] → ℤ_[11]
  R_d1pos : ℤ_[11] → ℤ_[11]
  hF_d1pos : ∀ w, F_d1pos w = (11 : ℤ_[11]) * u0_d1 + (11 : ℤ_[11]) * dv_d1 * w + (11 : ℤ_[11]) ^ 2 * R_d1pos w
  t_d1pos : (u v : ℚ) → v ^ 2 = fCurveQ 18 u → ℤ_[11]
  t_d1pos_zero_of_ann : ∀ u v h, diskAff u v h = T19BDisk11.d1Pos →
    (∑ k : Fin 18, (w1 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_d1pos (t_d1pos u v h) = 0
  F_d1neg : ℤ_[11] → ℤ_[11]
  R_d1neg : ℤ_[11] → ℤ_[11]
  hF_d1neg : ∀ w, F_d1neg w = (11 : ℤ_[11]) * (-u0_d1) + (11 : ℤ_[11]) * dv_d1 * w + (11 : ℤ_[11]) ^ 2 * R_d1neg w
  t_d1neg : (u v : ℚ) → v ^ 2 = fCurveQ 18 u → ℤ_[11]
  t_d1neg_zero_of_ann : ∀ u v h, diskAff u v h = T19BDisk11.d1Neg →
    (∑ k : Fin 18, (w1 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_d1neg (t_d1neg u v h) = 0
  u0_d3 : ℤ_[11]
  hu0_d3_congr : (11 : ℤ_[11]) ∣ u0_d3 - (1 : ℤ_[11])
  dv_d3 : ℤ_[11]
  hdv_d3_dvd : (11 : ℤ_[11]) ∣ dv_d3
  F_d3pos : ℤ_[11] → ℤ_[11]
  R_d3pos : ℤ_[11] → ℤ_[11]
  hF_d3pos : ∀ w, F_d3pos w = (11 : ℤ_[11]) * u0_d3 + (11 : ℤ_[11]) * dv_d3 * w + (11 : ℤ_[11]) ^ 2 * R_d3pos w
  t_d3pos : (u v : ℚ) → v ^ 2 = fCurveQ 18 u → ℤ_[11]
  t_d3pos_zero_of_ann : ∀ u v h, diskAff u v h = T19BDisk11.d3Pos →
    (∑ k : Fin 18, (w15 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_d3pos (t_d3pos u v h) = 0
  F_d3neg : ℤ_[11] → ℤ_[11]
  R_d3neg : ℤ_[11] → ℤ_[11]
  hF_d3neg : ∀ w, F_d3neg w = (11 : ℤ_[11]) * (-u0_d3) + (11 : ℤ_[11]) * dv_d3 * w + (11 : ℤ_[11]) ^ 2 * R_d3neg w
  t_d3neg : (u v : ℚ) → v ^ 2 = fCurveQ 18 u → ℤ_[11]
  t_d3neg_zero_of_ann : ∀ u v h, diskAff u v h = T19BDisk11.d3Neg →
    (∑ k : Fin 18, (w15 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_d3neg (t_d3neg u v h) = 0
  u0_d5 : ℤ_[11]
  hu0_d5_congr : (11 : ℤ_[11]) ∣ u0_d5 - (6 : ℤ_[11])
  dv_d5 : ℤ_[11]
  hdv_d5_dvd : (11 : ℤ_[11]) ∣ dv_d5
  F_d5pos : ℤ_[11] → ℤ_[11]
  R_d5pos : ℤ_[11] → ℤ_[11]
  hF_d5pos : ∀ w, F_d5pos w = (11 : ℤ_[11]) * u0_d5 + (11 : ℤ_[11]) * dv_d5 * w + (11 : ℤ_[11]) ^ 2 * R_d5pos w
  t_d5pos : (u v : ℚ) → v ^ 2 = fCurveQ 18 u → ℤ_[11]
  t_d5pos_zero_of_ann : ∀ u v h, diskAff u v h = T19BDisk11.d5Pos →
    (∑ k : Fin 18, (w6 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_d5pos (t_d5pos u v h) = 0
  F_d5neg : ℤ_[11] → ℤ_[11]
  R_d5neg : ℤ_[11] → ℤ_[11]
  hF_d5neg : ∀ w, F_d5neg w = (11 : ℤ_[11]) * (-u0_d5) + (11 : ℤ_[11]) * dv_d5 * w + (11 : ℤ_[11]) ^ 2 * R_d5neg w
  t_d5neg : (u v : ℚ) → v ^ 2 = fCurveQ 18 u → ℤ_[11]
  t_d5neg_zero_of_ann : ∀ u v h, diskAff u v h = T19BDisk11.d5Neg →
    (∑ k : Fin 18, (w6 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_d5neg (t_d5neg u v h) = 0
  u0_d8 : ℤ_[11]
  hu0_d8_congr : (11 : ℤ_[11]) ∣ u0_d8 - (8 : ℤ_[11])
  dv_d8 : ℤ_[11]
  hdv_d8_dvd : (11 : ℤ_[11]) ∣ dv_d8
  F_d8pos : ℤ_[11] → ℤ_[11]
  R_d8pos : ℤ_[11] → ℤ_[11]
  hF_d8pos : ∀ w, F_d8pos w = (11 : ℤ_[11]) * u0_d8 + (11 : ℤ_[11]) * dv_d8 * w + (11 : ℤ_[11]) ^ 2 * R_d8pos w
  t_d8pos : (u v : ℚ) → v ^ 2 = fCurveQ 18 u → ℤ_[11]
  t_d8pos_zero_of_ann : ∀ u v h, diskAff u v h = T19BDisk11.d8Pos →
    (∑ k : Fin 18, (w11 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_d8pos (t_d8pos u v h) = 0
  F_d8neg : ℤ_[11] → ℤ_[11]
  R_d8neg : ℤ_[11] → ℤ_[11]
  hF_d8neg : ∀ w, F_d8neg w = (11 : ℤ_[11]) * (-u0_d8) + (11 : ℤ_[11]) * dv_d8 * w + (11 : ℤ_[11]) ^ 2 * R_d8neg w
  t_d8neg : (u v : ℚ) → v ^ 2 = fCurveQ 18 u → ℤ_[11]
  t_d8neg_zero_of_ann : ∀ u v h, diskAff u v h = T19BDisk11.d8Neg →
    (∑ k : Fin 18, (w11 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_d8neg (t_d8neg u v h) = 0
  u0_d10 : ℤ_[11]
  hu0_d10_congr : (11 : ℤ_[11]) ∣ u0_d10 - (4 : ℤ_[11])
  dv_d10 : ℤ_[11]
  hdv_d10_dvd : (11 : ℤ_[11]) ∣ dv_d10
  F_d10pos : ℤ_[11] → ℤ_[11]
  R_d10pos : ℤ_[11] → ℤ_[11]
  hF_d10pos : ∀ w, F_d10pos w = (11 : ℤ_[11]) * u0_d10 + (11 : ℤ_[11]) * dv_d10 * w + (11 : ℤ_[11]) ^ 2 * R_d10pos w
  t_d10pos : (u v : ℚ) → v ^ 2 = fCurveQ 18 u → ℤ_[11]
  t_d10pos_zero_of_ann : ∀ u v h, diskAff u v h = T19BDisk11.d10Pos →
    (∑ k : Fin 18, (w7 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_d10pos (t_d10pos u v h) = 0
  F_d10neg : ℤ_[11] → ℤ_[11]
  R_d10neg : ℤ_[11] → ℤ_[11]
  hF_d10neg : ∀ w, F_d10neg w = (11 : ℤ_[11]) * (-u0_d10) + (11 : ℤ_[11]) * dv_d10 * w + (11 : ℤ_[11]) ^ 2 * R_d10neg w
  t_d10neg : (u v : ℚ) → v ^ 2 = fCurveQ 18 u → ℤ_[11]
  t_d10neg_zero_of_ann : ∀ u v h, diskAff u v h = T19BDisk11.d10Neg →
    (∑ k : Fin 18, (w7 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_d10neg (t_d10neg u v h) = 0

attribute [instance] T19BColemanCertP11.instAddCommGroup

theorem C19_affine_u_eq_zero_of_cert_p11 (cert : T19BColemanCertP11)
    (u v : ℚ) (h : v ^ 2 = fCurveQ 18 u) : u = 0 := by
  have h_w1 : ∑ k : Fin 18, (cert.w1 k : ℚ_[11]) * cert.L (cert.ajAff u v h) k = 0 := by
    let ω : (Fin 18 → ℚ_[11]) →ₗ[ℚ_[11]] ℚ_[11] :=
      { toFun := fun z => ∑ k : Fin 18, (cert.w1 k : ℚ_[11]) * z k
        map_add' := fun z₁ z₂ => by simp [mul_add, Finset.sum_add_distrib]
        map_smul' := fun r z => by
          simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
          exact Finset.sum_congr rfl fun k _ => by ring }
    obtain ⟨n, c, hn, hnx⟩ := cert.finite_index_endgame (cert.ajAff u v h) (cert.in_endgame u v h)
    have hmap : ω (cert.L (n • cert.ajAff u v h)) = ω (cert.L (∑ i, c i • cert.D i)) := by rw [hnx]
    rw [map_nsmul, map_nsmul, map_sum, map_sum] at hmap
    have hrhs : ∑ i : Fin 1, ω (cert.L (c i • cert.D i)) = 0 :=
      Finset.sum_eq_zero fun i _ => by rw [map_zsmul, map_zsmul, show ω (cert.L (cert.D i)) = 0 from cert.ann1 i, smul_zero]
    rw [hrhs, nsmul_eq_mul] at hmap
    exact (mul_eq_zero.mp hmap).resolve_left (Nat.cast_ne_zero.mpr hn)
  have h_w6 : ∑ k : Fin 18, (cert.w6 k : ℚ_[11]) * cert.L (cert.ajAff u v h) k = 0 := by
    let ω : (Fin 18 → ℚ_[11]) →ₗ[ℚ_[11]] ℚ_[11] :=
      { toFun := fun z => ∑ k : Fin 18, (cert.w6 k : ℚ_[11]) * z k
        map_add' := fun z₁ z₂ => by simp [mul_add, Finset.sum_add_distrib]
        map_smul' := fun r z => by
          simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
          exact Finset.sum_congr rfl fun k _ => by ring }
    obtain ⟨n, c, hn, hnx⟩ := cert.finite_index_endgame (cert.ajAff u v h) (cert.in_endgame u v h)
    have hmap : ω (cert.L (n • cert.ajAff u v h)) = ω (cert.L (∑ i, c i • cert.D i)) := by rw [hnx]
    rw [map_nsmul, map_nsmul, map_sum, map_sum] at hmap
    have hrhs : ∑ i : Fin 1, ω (cert.L (c i • cert.D i)) = 0 :=
      Finset.sum_eq_zero fun i _ => by rw [map_zsmul, map_zsmul, show ω (cert.L (cert.D i)) = 0 from cert.ann6 i, smul_zero]
    rw [hrhs, nsmul_eq_mul] at hmap
    exact (mul_eq_zero.mp hmap).resolve_left (Nat.cast_ne_zero.mpr hn)
  have h_w7 : ∑ k : Fin 18, (cert.w7 k : ℚ_[11]) * cert.L (cert.ajAff u v h) k = 0 := by
    let ω : (Fin 18 → ℚ_[11]) →ₗ[ℚ_[11]] ℚ_[11] :=
      { toFun := fun z => ∑ k : Fin 18, (cert.w7 k : ℚ_[11]) * z k
        map_add' := fun z₁ z₂ => by simp [mul_add, Finset.sum_add_distrib]
        map_smul' := fun r z => by
          simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
          exact Finset.sum_congr rfl fun k _ => by ring }
    obtain ⟨n, c, hn, hnx⟩ := cert.finite_index_endgame (cert.ajAff u v h) (cert.in_endgame u v h)
    have hmap : ω (cert.L (n • cert.ajAff u v h)) = ω (cert.L (∑ i, c i • cert.D i)) := by rw [hnx]
    rw [map_nsmul, map_nsmul, map_sum, map_sum] at hmap
    have hrhs : ∑ i : Fin 1, ω (cert.L (c i • cert.D i)) = 0 :=
      Finset.sum_eq_zero fun i _ => by rw [map_zsmul, map_zsmul, show ω (cert.L (cert.D i)) = 0 from cert.ann7 i, smul_zero]
    rw [hrhs, nsmul_eq_mul] at hmap
    exact (mul_eq_zero.mp hmap).resolve_left (Nat.cast_ne_zero.mpr hn)
  have h_w11 : ∑ k : Fin 18, (cert.w11 k : ℚ_[11]) * cert.L (cert.ajAff u v h) k = 0 := by
    let ω : (Fin 18 → ℚ_[11]) →ₗ[ℚ_[11]] ℚ_[11] :=
      { toFun := fun z => ∑ k : Fin 18, (cert.w11 k : ℚ_[11]) * z k
        map_add' := fun z₁ z₂ => by simp [mul_add, Finset.sum_add_distrib]
        map_smul' := fun r z => by
          simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
          exact Finset.sum_congr rfl fun k _ => by ring }
    obtain ⟨n, c, hn, hnx⟩ := cert.finite_index_endgame (cert.ajAff u v h) (cert.in_endgame u v h)
    have hmap : ω (cert.L (n • cert.ajAff u v h)) = ω (cert.L (∑ i, c i • cert.D i)) := by rw [hnx]
    rw [map_nsmul, map_nsmul, map_sum, map_sum] at hmap
    have hrhs : ∑ i : Fin 1, ω (cert.L (c i • cert.D i)) = 0 :=
      Finset.sum_eq_zero fun i _ => by rw [map_zsmul, map_zsmul, show ω (cert.L (cert.D i)) = 0 from cert.ann11 i, smul_zero]
    rw [hrhs, nsmul_eq_mul] at hmap
    exact (mul_eq_zero.mp hmap).resolve_left (Nat.cast_ne_zero.mpr hn)
  have h_w15 : ∑ k : Fin 18, (cert.w15 k : ℚ_[11]) * cert.L (cert.ajAff u v h) k = 0 := by
    let ω : (Fin 18 → ℚ_[11]) →ₗ[ℚ_[11]] ℚ_[11] :=
      { toFun := fun z => ∑ k : Fin 18, (cert.w15 k : ℚ_[11]) * z k
        map_add' := fun z₁ z₂ => by simp [mul_add, Finset.sum_add_distrib]
        map_smul' := fun r z => by
          simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
          exact Finset.sum_congr rfl fun k _ => by ring }
    obtain ⟨n, c, hn, hnx⟩ := cert.finite_index_endgame (cert.ajAff u v h) (cert.in_endgame u v h)
    have hmap : ω (cert.L (n • cert.ajAff u v h)) = ω (cert.L (∑ i, c i • cert.D i)) := by rw [hnx]
    rw [map_nsmul, map_nsmul, map_sum, map_sum] at hmap
    have hrhs : ∑ i : Fin 1, ω (cert.L (c i • cert.D i)) = 0 :=
      Finset.sum_eq_zero fun i _ => by rw [map_zsmul, map_zsmul, show ω (cert.L (cert.D i)) = 0 from cert.ann15 i, smul_zero]
    rw [hrhs, nsmul_eq_mul] at hmap
    exact (mul_eq_zero.mp hmap).resolve_left (Nat.cast_ne_zero.mpr hn)
  have h_w17 : ∑ k : Fin 18, (cert.w17 k : ℚ_[11]) * cert.L (cert.ajAff u v h) k = 0 := by
    let ω : (Fin 18 → ℚ_[11]) →ₗ[ℚ_[11]] ℚ_[11] :=
      { toFun := fun z => ∑ k : Fin 18, (cert.w17 k : ℚ_[11]) * z k
        map_add' := fun z₁ z₂ => by simp [mul_add, Finset.sum_add_distrib]
        map_smul' := fun r z => by
          simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
          exact Finset.sum_congr rfl fun k _ => by ring }
    obtain ⟨n, c, hn, hnx⟩ := cert.finite_index_endgame (cert.ajAff u v h) (cert.in_endgame u v h)
    have hmap : ω (cert.L (n • cert.ajAff u v h)) = ω (cert.L (∑ i, c i • cert.D i)) := by rw [hnx]
    rw [map_nsmul, map_nsmul, map_sum, map_sum] at hmap
    have hrhs : ∑ i : Fin 1, ω (cert.L (c i • cert.D i)) = 0 :=
      Finset.sum_eq_zero fun i _ => by rw [map_zsmul, map_zsmul, show ω (cert.L (cert.D i)) = 0 from cert.ann17 i, smul_zero]
    rw [hrhs, nsmul_eq_mul] at hmap
    exact (mul_eq_zero.mp hmap).resolve_left (Nat.cast_ne_zero.mpr hn)
  have hz0_u := not_dvd_p_of_congr_int cert.hw_z0_congr t19b_unit_z0_int
  match hd : cert.diskAff u v h with
  | T19BDisk11.inf => exact absurd hd (cert.not_inf_of_affine u v h)
  | T19BDisk11.zeroPos =>
    exact cert.u_eq_zero_of_t_zpos u v h hd (strassmann_unique_zero_at_zero cert.hF_zpos_0 cert.hF_zpos_eq hz0_u cert.hR_zpos_dvd _ (cert.t_zpos_zero_of_ann u v h hd h_w1))
  | T19BDisk11.zeroNeg =>
    exact cert.u_eq_zero_of_t_zneg u v h hd (strassmann_unique_zero_at_zero cert.hF_zneg_0 cert.hF_zneg_eq (not_dvd_p_neg hz0_u) cert.hR_zneg_dvd _ (cert.t_zneg_zero_of_ann u v h hd h_w1))
  | T19BDisk11.W9 =>
    have hcu := not_dvd_p_of_congr_int cert.hcW9_congr t19b_unit_W9_int
    have hv0 := cert.v_eq_zero_of_t_W9 u v h hd (strassmann_unique_zero_at_zero cert.hF_W9_0 cert.hF_W9_eq hcu cert.hR_W9_dvd _ (cert.t_W9_zero_of_ann u v h hd h_w1))
    exfalso; apply fCurveQ_ne_zero 18 (by omega) u; rw [← h, hv0]; norm_num
  | T19BDisk11.d1Pos =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d1_congr t19b_unit_d1_int
    exact absurd (cert.t_d1pos_zero_of_ann u v h hd h_w1) (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d1pos hu cert.hdv_d1_dvd _)
  | T19BDisk11.d1Neg =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d1_congr t19b_unit_d1_int
    exact absurd (cert.t_d1neg_zero_of_ann u v h hd h_w1) (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d1neg (not_dvd_p_neg hu) cert.hdv_d1_dvd _)
  | T19BDisk11.d3Pos =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d3_congr t19b_unit_d3_int
    exact absurd (cert.t_d3pos_zero_of_ann u v h hd h_w15) (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d3pos hu cert.hdv_d3_dvd _)
  | T19BDisk11.d3Neg =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d3_congr t19b_unit_d3_int
    exact absurd (cert.t_d3neg_zero_of_ann u v h hd h_w15) (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d3neg (not_dvd_p_neg hu) cert.hdv_d3_dvd _)
  | T19BDisk11.d5Pos =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d5_congr t19b_unit_d5_int
    exact absurd (cert.t_d5pos_zero_of_ann u v h hd h_w6) (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d5pos hu cert.hdv_d5_dvd _)
  | T19BDisk11.d5Neg =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d5_congr t19b_unit_d5_int
    exact absurd (cert.t_d5neg_zero_of_ann u v h hd h_w6) (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d5neg (not_dvd_p_neg hu) cert.hdv_d5_dvd _)
  | T19BDisk11.d8Pos =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d8_congr t19b_unit_d8_int
    exact absurd (cert.t_d8pos_zero_of_ann u v h hd h_w11) (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d8pos hu cert.hdv_d8_dvd _)
  | T19BDisk11.d8Neg =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d8_congr t19b_unit_d8_int
    exact absurd (cert.t_d8neg_zero_of_ann u v h hd h_w11) (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d8neg (not_dvd_p_neg hu) cert.hdv_d8_dvd _)
  | T19BDisk11.d10Pos =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d10_congr t19b_unit_d10_int
    exact absurd (cert.t_d10pos_zero_of_ann u v h hd h_w7) (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d10pos hu cert.hdv_d10_dvd _)
  | T19BDisk11.d10Neg =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d10_congr t19b_unit_d10_int
    exact absurd (cert.t_d10neg_zero_of_ann u v h hd h_w7) (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d10neg (not_dvd_p_neg hu) cert.hdv_d10_dvd _)

theorem t19b_no_pos_goormaghtigh_of_cert_p11 (cert : T19BColemanCertP11)
    (y : ℕ) (hy : 0 < y) (v : ℚ) (h : v ^ 2 = fCurveQ 18 (4 / (y : ℚ))) : False := by
  have hu0 : (4 / (y : ℚ)) = 0 := C19_affine_u_eq_zero_of_cert_p11 cert (4 / (y : ℚ)) v h
  have hy0 : (y : ℚ) ≠ 0 := Nat.cast_ne_zero.mpr hy.ne'
  have : (4 : ℚ) = 0 := (div_eq_zero_iff.mp hu0).resolve_right hy0
  norm_num at this


/-! ### Axiom audit -/

#print axioms fCurveQ_ne_zero
#print axioms t15_orbit_orders_dvd_card
#print axioms t15AffinePts7_complete
#print axioms t15_known_reduction_7
#print axioms t15_L1piv_det_ne_zero
#print axioms t15_ortho_mod_7_4
#print axioms C15_affine_u_eq_zero_of_cert_p7
#print axioms t15_no_pos_goormaghtigh_of_cert_p7
#print axioms t17_orbit_orders_dvd_card
#print axioms t17AffinePts11_complete
#print axioms t17_known_reduction_11
#print axioms t17_L1piv_det_ne_zero
#print axioms t17_ortho_mod_11_4
#print axioms C17_affine_u_eq_zero_of_cert_p11
#print axioms t17_no_pos_goormaghtigh_of_cert_p11
#print axioms t19b_orbit_orders_dvd_card
#print axioms t19bAffinePts11_complete
#print axioms t19b_known_reduction_11
#print axioms t19b_L1piv_det_ne_zero
#print axioms t19b_ortho_mod_11_4
#print axioms C19_affine_u_eq_zero_of_cert_p11
#print axioms t19b_no_pos_goormaghtigh_of_cert_p11

end Wall2T15T17T19BColemanCert
