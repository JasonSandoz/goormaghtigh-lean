import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.GCD.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Zify

/-!
# Goormaghtigh H2 (`n = 2t ≥ 4`) — Theory 2: Eisenstein UFD & CM Biquadratic Triple-Norm Identity

Zero `sorry`, zero `nlinarith`, standard axioms only.

Main theorems:
  1. `repunit_even_split` & `repunit_coprime_add_one`:
       For even `y ≥ 2` and `t ≥ 1`, `repunit y (2 * t) = repunit y t * (y ^ t + 1)`
       and `Nat.Coprime (y ^ t + 1) (repunit y t)`.
  2. `eisenMul_conj` & `eisenNorm_mul`:
       Exact norm-multiplicativity of `ℤ[ω]` (`ω^2 + ω + 1 = 0`).
  3. `cm_norm_real`, `cm_norm_imag`, `cm_norm_eisen`, `cm_Z_norm`:
       For `Ξ = α - s * γb` in any commutative ring `R` with `ω^2 + ω + 1 = 0` and `s^2 = y - 1`,
       the three subfield norms collapse to `2 * Yt - (2 * x + 1) * s`,
       `2 - (2 * ω + 1) * s`, and `Z = α^2 - (y - 1) * γb^2` with `Z * Zb = 3 * y + 1`.
  4. `cm_biquad_square_identity`:
       `(3 * y + 1) * Ξ^2 = (2 * Yt - (2 * x + 1) * s) * (2 - (2 * ω + 1) * s) * Z`.
  5. `cm_unit_isSquare` & `cm_split_prime_mod_isSquare`:
       Local CM 2-descent square condition at every completely split prime `p ≥ 3`, `p ∤ (3y + 1)`.
-/

namespace GoormaghtighH2CMBiquad

/-! ## 1. Repunit Factorization & Even-Base Coprimality -/

/-- Repunit `1 + y + y^2 + ... + y^(n - 1)`. -/
def repunit (y n : ℕ) : ℕ :=
  ∑ i ∈ Finset.range n, y ^ i

private theorem repunit_mul_sub_one {y : ℕ} (hy : 1 ≤ y) (n : ℕ) :
    (y - 1) * repunit y n + 1 = y ^ n := by
  induction n with
  | zero => simp [repunit]
  | succ n ih =>
    rw [repunit, Finset.sum_range_succ, ← repunit, mul_add, pow_succ]
    zify [hy] at ih ⊢
    linear_combination ih

/-- `repunit y (2 * t) = repunit y t * (y ^ t + 1)` for every `y ≥ 2`. -/
theorem repunit_even_split {y t : ℕ} (hy : 2 ≤ y) :
    repunit y (2 * t) = repunit y t * (y ^ t + 1) := by
  have h1 := repunit_mul_sub_one (by omega : 1 ≤ y) (2 * t)
  have h2 := repunit_mul_sub_one (by omega : 1 ≤ y) t
  have hmul : (y - 1) * repunit y (2 * t) = (y - 1) * (repunit y t * (y ^ t + 1)) := by
    have hz1 : ((y : ℤ) - 1) * (repunit y (2 * t) : ℤ) + 1 = (y : ℤ) ^ (2 * t) := by
      zify [show 1 ≤ y by omega] at h1; exact h1
    have hz2 : ((y : ℤ) - 1) * (repunit y t : ℤ) + 1 = (y : ℤ) ^ t := by
      zify [show 1 ≤ y by omega] at h2; exact h2
    have hpow : (y : ℤ) ^ (2 * t) = ((y : ℤ) ^ t) ^ 2 := by rw [pow_mul', sq]
    have hzeq : ((y : ℤ) - 1) * (repunit y (2 * t) : ℤ) =
        ((y : ℤ) - 1) * ((repunit y t : ℤ) * ((y : ℤ) ^ t + 1)) := by
      linear_combination hz1 - hpow - ((y : ℤ) ^ t + 1) * hz2
    zify [show 1 ≤ y by omega]
    exact hzeq
  exact Nat.eq_of_mul_eq_mul_left (by omega : 0 < y - 1) hmul

/-- For even `y ≥ 2` and `t ≥ 1`, `y ^ t + 1` and `repunit y t` are coprime. -/
theorem repunit_coprime_add_one {y t : ℕ} (hy : 2 ≤ y) (heven : Even y) (ht : 1 ≤ t) :
    Nat.Coprime (y ^ t + 1) (repunit y t) := by
  rw [Nat.coprime_iff_gcd_eq_one]
  set d := Nat.gcd (y ^ t + 1) (repunit y t)
  have hd1 : d ∣ y ^ t + 1 := Nat.gcd_dvd_left _ _
  have hd2 : d ∣ repunit y t := Nat.gcd_dvd_right _ _
  have hrep := repunit_mul_sub_one (by omega : 1 ≤ y) t
  have hd_two : (d : ℤ) ∣ 2 := by
    have h1 : (d : ℤ) ∣ (y : ℤ) ^ t + 1 := Int.natCast_dvd_natCast.mpr hd1
    have h2 : (d : ℤ) ∣ ((y : ℤ) - 1) * (repunit y t : ℤ) :=
      dvd_mul_of_dvd_right (Int.natCast_dvd_natCast.mpr hd2) _
    have hsub := dvd_sub h1 h2
    have hz : ((y : ℤ) - 1) * (repunit y t : ℤ) + 1 = (y : ℤ) ^ t := by
      zify [show 1 ≤ y by omega] at hrep; exact hrep
    have htwo : ((y : ℤ) ^ t + 1) - ((y : ℤ) - 1) * (repunit y t : ℤ) = 2 := by
      linear_combination -hz
    rwa [htwo] at hsub
  have hd_two_nat : d ∣ 2 := Int.natCast_dvd_natCast.mp hd_two
  have hd_le : d ≤ 2 := Nat.le_of_dvd (by omega) hd_two_nat
  have hd_pos : 1 ≤ d := Nat.gcd_pos_of_pos_left _ (by positivity)
  by_cases hd2_eq : d = 2
  · exfalso
    rw [hd2_eq] at hd1
    obtain ⟨k, rfl⟩ := heven
    have hpow_even : 2 ∣ (k + k) ^ t := by
      obtain ⟨t', rfl⟩ : ∃ t', t = t' + 1 := ⟨t - 1, by omega⟩
      rw [pow_succ']
      exact dvd_mul_of_dvd_left ⟨k, by ring⟩ _
    obtain ⟨a, ha⟩ := hd1
    obtain ⟨b, hb⟩ := hpow_even
    omega
  · omega

/-! ## 2. Concrete Eisenstein Ring `ℤ[ω]` (`ω^2 + ω + 1 = 0`) -/

/-- Multiplication in `ℤ[ω]` represented as `(u, v)` for `u + v * ω` with `ω^2 = -1 - ω`. -/
def eisenMul (a b : ℤ × ℤ) : ℤ × ℤ :=
  (a.1 * b.1 - a.2 * b.2, a.1 * b.2 + a.2 * b.1 - a.2 * b.2)

/-- Complex conjugation `conj(u + v * ω) = (u - v) - v * ω` in `ℤ[ω]`. -/
def eisenConj (a : ℤ × ℤ) : ℤ × ℤ :=
  (a.1 - a.2, -a.2)

/-- Eisenstein norm `N(u + v * ω) = u^2 - u * v + v^2`. -/
def eisenNorm (a : ℤ × ℤ) : ℤ :=
  a.1 ^ 2 - a.1 * a.2 + a.2 ^ 2

theorem eisenMul_conj (a : ℤ × ℤ) : eisenMul a (eisenConj a) = (eisenNorm a, 0) := by
  ext <;> dsimp [eisenMul, eisenConj, eisenNorm] <;> ring

theorem eisenNorm_mul (a b : ℤ × ℤ) : eisenNorm (eisenMul a b) = eisenNorm a * eisenNorm b := by
  dsimp [eisenMul, eisenNorm]; ring

/-! ## 3. CM Biquadratic Triple-Norm & Exact Square Identity (Any `CommRing R`) -/

section BiquadraticIdentities

variable {R : Type*} [CommRing R]

/-- **Norm to real quadratic `K^+ = ℚ(√(y - 1))`**:
    `(α - s * γb) * (αb - s * γ) = 2 * Yt - (2 * x + 1) * s`. -/
theorem cm_norm_real {x y Yt ω s α αb γ γb : R}
    (hs : s ^ 2 = y - 1)
    (hα : α * αb = Yt + 1)
    (hγ : (y - 1) * (γ * γb) = Yt - 1)
    (hαγ : α * γ = x - ω)
    (hαγb : αb * γb = x + 1 + ω) :
    (α - s * γb) * (αb - s * γ) = 2 * Yt - (2 * x + 1) * s := by
  linear_combination hα + γ * γb * hs + hγ - s * hαγ - s * hαγb

/-- Conjugate real-quadratic norm:
    `(α + s * γb) * (αb + s * γ) = 2 * Yt + (2 * x + 1) * s`. -/
theorem cm_norm_real_conj {x y Yt ω s α αb γ γb : R}
    (hs : s ^ 2 = y - 1)
    (hα : α * αb = Yt + 1)
    (hγ : (y - 1) * (γ * γb) = Yt - 1)
    (hαγ : α * γ = x - ω)
    (hαγb : αb * γb = x + 1 + ω) :
    (α + s * γb) * (αb + s * γ) = 2 * Yt + (2 * x + 1) * s := by
  linear_combination hα + γ * γb * hs + hγ + s * hαγ + s * hαγb

/-- **Norm to imaginary quadratic `K^- = ℚ(√(-3(y - 1)))`** (constant in `x` and `t`):
    `(α - s * γb) * (αb + s * γ) = 2 - (2 * ω + 1) * s`. -/
theorem cm_norm_imag {x y Yt ω s α αb γ γb : R}
    (hs : s ^ 2 = y - 1)
    (hα : α * αb = Yt + 1)
    (hγ : (y - 1) * (γ * γb) = Yt - 1)
    (hαγ : α * γ = x - ω)
    (hαγb : αb * γb = x + 1 + ω) :
    (α - s * γb) * (αb + s * γ) = 2 - (2 * ω + 1) * s := by
  linear_combination hα - γ * γb * hs - hγ + s * hαγ - s * hαγb

/-- Norm of `μ_y = 2 - √(-3(y - 1))` down to `ℚ`:
    `(2 - (2 * ω + 1) * s) * (2 + (2 * ω + 1) * s) = 3 * y + 1`. -/
theorem cm_norm_imag_normQ {y ω s : R}
    (hω : ω ^ 2 + ω + 1 = 0) (hs : s ^ 2 = y - 1) :
    (2 - (2 * ω + 1) * s) * (2 + (2 * ω + 1) * s) = 3 * y + 1 := by
  linear_combination -(2 * ω + 1) ^ 2 * hs - 4 * (y - 1) * hω

/-- **Norm to Eisenstein `K_0 = ℚ(ω)`**:
    `Ξ * Ξ_σ = α^2 - (y - 1) * γb^2` and `Ξ_τ * Ξ_{στ} = αb^2 - (y - 1) * γ^2`. -/
theorem cm_norm_eisen {y s α αb γ γb : R} (hs : s ^ 2 = y - 1) :
    (α - s * γb) * (α + s * γb) = α ^ 2 - (y - 1) * γb ^ 2 ∧
    (αb - s * γ) * (αb + s * γ) = αb ^ 2 - (y - 1) * γ ^ 2 := by
  constructor
  · linear_combination -γb ^ 2 * hs
  · linear_combination -γ ^ 2 * hs

/-- Goormaghtigh equation `(y - 1) * (x^2 + x + 1) = Yt^2 - 1` deduced directly from the
    Eisenstein factorization. -/
theorem cm_goormaghtigh_of_eisen {x y Yt ω α αb γ γb : R}
    (hω : ω ^ 2 + ω + 1 = 0)
    (hα : α * αb = Yt + 1)
    (hγ : (y - 1) * (γ * γb) = Yt - 1)
    (hαγ : α * γ = x - ω)
    (hαγb : αb * γb = x + 1 + ω) :
    (y - 1) * (x ^ 2 + x + 1) = Yt ^ 2 - 1 := by
  linear_combination
    (y - 1) * hω
    - (y - 1) * (x + 1 + ω) * hαγ
    - (y - 1) * α * γ * hαγb
    + α * αb * hγ
    + (Yt - 1) * hα

/-- **Exact Eisenstein norm of `Z = α^2 - (y - 1) * γb^2`**:
    `Z * Zb = 3 * y + 1`. -/
theorem cm_Z_norm {x y Yt ω s α αb γ γb : R}
    (hω : ω ^ 2 + ω + 1 = 0)
    (hs : s ^ 2 = y - 1)
    (hα : α * αb = Yt + 1)
    (hγ : (y - 1) * (γ * γb) = Yt - 1)
    (hαγ : α * γ = x - ω)
    (hαγb : αb * γb = x + 1 + ω) :
    (α ^ 2 - (y - 1) * γb ^ 2) * (αb ^ 2 - (y - 1) * γ ^ 2) = 3 * y + 1 := by
  have h1 := cm_norm_real hs hα hγ hαγ hαγb
  have h2 := cm_norm_real_conj hs hα hγ hαγ hαγb
  have ⟨hZ, hZb⟩ := cm_norm_eisen (α := α) (αb := αb) (γ := γ) (γb := γb) hs
  have hgoorm := cm_goormaghtigh_of_eisen hω hα hγ hαγ hαγb
  have hprod :
      (α ^ 2 - (y - 1) * γb ^ 2) * (αb ^ 2 - (y - 1) * γ ^ 2)
      = (2 * Yt - (2 * x + 1) * s) * (2 * Yt + (2 * x + 1) * s) := by
    rw [← hZ, ← hZb, ← h1, ← h2]; ring
  rw [hprod]
  linear_combination -(2 * x + 1) ^ 2 * hs - 4 * hgoorm

/-- **Theorem T2 (Exact CM Biquadratic Square Identity)**:
    `(3 * y + 1) * Ξ^2 = (2 * Yt - (2 * x + 1) * s) * (2 - (2 * ω + 1) * s) * Z`. -/
theorem cm_biquad_square_identity {x y Yt ω s α αb γ γb : R}
    (hω : ω ^ 2 + ω + 1 = 0)
    (hs : s ^ 2 = y - 1)
    (hα : α * αb = Yt + 1)
    (hγ : (y - 1) * (γ * γb) = Yt - 1)
    (hαγ : α * γ = x - ω)
    (hαγb : αb * γb = x + 1 + ω) :
    (3 * y + 1) * (α - s * γb) ^ 2 =
      (2 * Yt - (2 * x + 1) * s) * (2 - (2 * ω + 1) * s) * (α ^ 2 - (y - 1) * γb ^ 2) := by
  have hreal := cm_norm_real hs hα hγ hαγ hαγb
  have himag := cm_norm_imag hs hα hγ hαγ hαγb
  have ⟨hZ, hZb⟩ := cm_norm_eisen (α := α) (αb := αb) (γ := γ) (γb := γb) hs
  have hZN := cm_Z_norm hω hs hα hγ hαγ hαγb
  rw [← hZN, ← hreal, ← himag, ← hZ, ← hZb]
  ring

/-- Unit-level square obstruction over any commutative ring `R`: whenever `3 * y + 1` is a unit `u`,
    `(2 * Yt - (2 * x + 1) * s) * (2 - (2 * ω + 1) * s) * Z * u⁻¹` is an exact square (`Ξ^2`). -/
theorem cm_unit_isSquare {x y Yt ω s α αb γ γb : R} (u : Rˣ) (hu : (u : R) = 3 * y + 1)
    (hω : ω ^ 2 + ω + 1 = 0)
    (hs : s ^ 2 = y - 1)
    (hα : α * αb = Yt + 1)
    (hγ : (y - 1) * (γ * γb) = Yt - 1)
    (hαγ : α * γ = x - ω)
    (hαγb : αb * γb = x + 1 + ω) :
    IsSquare ((2 * Yt - (2 * x + 1) * s) * (2 - (2 * ω + 1) * s) *
      (α ^ 2 - (y - 1) * γb ^ 2) * (u⁻¹ : Rˣ)) := by
  refine ⟨α - s * γb, ?_⟩
  have hsq := cm_biquad_square_identity hω hs hα hγ hαγ hαγb
  rw [← hu] at hsq
  have hinv : (u : R) * (u⁻¹ : Rˣ) = 1 := u.mul_inv
  calc (2 * Yt - (2 * x + 1) * s) * (2 - (2 * ω + 1) * s) *
        (α ^ 2 - (y - 1) * γb ^ 2) * (u⁻¹ : Rˣ)
      = ((u : R) * (α - s * γb) ^ 2) * (u⁻¹ : Rˣ) := by rw [← hsq]
    _ = ((u : R) * (u⁻¹ : Rˣ)) * ((α - s * γb) * (α - s * γb)) := by ring
    _ = (α - s * γb) * (α - s * γb) := by rw [hinv, one_mul]

end BiquadraticIdentities

/-! ## 4. Local Split-Prime CM 2-Descent Obstruction in `ZMod p` -/

/-- For every odd prime `p` (`p ≥ 3`, `p ∤ (3y + 1)`) splitting completely in `L = ℚ(ω, √(y - 1))`
    with `r3^2 = -3` and `rD^2 = y - 1` in `ZMod p`, setting `ω = (-1 + r3) * 2⁻¹` forces
    `((2 * Yt - (2 * x + 1) * rD) * (2 - r3 * rD) * Z) * (3 * y + 1)⁻¹` to be a square in `ZMod p`. -/
theorem cm_split_prime_mod_isSquare {p : ℕ} [Fact (Nat.Prime p)] (hp3 : 3 ≤ p)
    {x y Yt r3 rD α αb γ γb : ZMod p}
    (hN : 3 * y + 1 ≠ 0)
    (hr3 : r3 ^ 2 = -3)
    (hrD : rD ^ 2 = y - 1)
    (hα : α * αb = Yt + 1)
    (hγ : (y - 1) * (γ * γb) = Yt - 1)
    (hαγ : α * γ = x - (-1 + r3) * (2 : ZMod p)⁻¹)
    (hαγb : αb * γb = x + 1 + (-1 + r3) * (2 : ZMod p)⁻¹) :
    IsSquare ((2 * Yt - (2 * x + 1) * rD) * (2 - r3 * rD) *
      (α ^ 2 - (y - 1) * γb ^ 2) * (3 * y + 1)⁻¹) := by
  have h2ne : (2 : ZMod p) ≠ 0 := by
    intro h0
    have h2p : p ∣ 2 := (ZMod.natCast_eq_zero_iff 2 p).mp (by simpa using h0)
    have := Nat.le_of_dvd (by omega) h2p
    omega
  set ω : ZMod p := (-1 + r3) * (2 : ZMod p)⁻¹
  have h2ω : 2 * ω + 1 = r3 := by
    dsimp only [ω]
    have hmul : (2 : ZMod p) * (2 : ZMod p)⁻¹ = 1 := mul_inv_cancel₀ h2ne
    linear_combination (-1 + r3) * hmul
  have hω : ω ^ 2 + ω + 1 = 0 := by
    have h4 : (2 * 2 : ZMod p) * (ω ^ 2 + ω + 1) = 0 := by
      have hsq : (2 * ω + 1) ^ 2 + 3 = 0 := by rw [h2ω, hr3]; ring
      linear_combination hsq
    rcases mul_eq_zero.mp h4 with h40 | h0
    · exact absurd h40 (mul_ne_zero h2ne h2ne)
    · exact h0
  have hsq := cm_biquad_square_identity hω hrD hα hγ hαγ hαγb
  rw [h2ω] at hsq
  refine ⟨α - rD * γb, ?_⟩
  have hinv : (3 * y + 1) * (3 * y + 1)⁻¹ = 1 := mul_inv_cancel₀ hN
  calc (2 * Yt - (2 * x + 1) * rD) * (2 - r3 * rD) *
        (α ^ 2 - (y - 1) * γb ^ 2) * (3 * y + 1)⁻¹
      = ((3 * y + 1) * (α - rD * γb) ^ 2) * (3 * y + 1)⁻¹ := by rw [← hsq]
    _ = ((3 * y + 1) * (3 * y + 1)⁻¹) * ((α - rD * γb) * (α - rD * γb)) := by ring
    _ = (α - rD * γb) * (α - rD * γb) := by rw [hinv, one_mul]

#print axioms repunit_even_split
#print axioms repunit_coprime_add_one
#print axioms eisenMul_conj
#print axioms eisenNorm_mul
#print axioms cm_norm_real
#print axioms cm_norm_imag
#print axioms cm_norm_imag_normQ
#print axioms cm_norm_eisen
#print axioms cm_goormaghtigh_of_eisen
#print axioms cm_Z_norm
#print axioms cm_biquad_square_identity
#print axioms cm_unit_isSquare
#print axioms cm_split_prime_mod_isSquare

end GoormaghtighH2CMBiquad
