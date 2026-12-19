import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Zify
import h2_real_quad_theory1
import h2_small_unit_and_squares

/-!
# Goormaghtigh H2 (`n = 2t ≥ 4`) — Theorem T1-14: Arbitrary-Degree Conductor Descent

Zero `sorry`, zero `nlinarith`, standard axioms only.

When `D = y - 1 = f^2 * d0` (`f ≥ 2`) is non-squarefree, the `ℤ[√D]` unit `ε_D` can blow up to
`T_D ~ D^{f/2}`. Descending instead in the core order `ℤ[√d0]` on
`(2 * y^t)^2 - d0 * (f * (2 * x + 1))^2 = 3 * d0 * f^2 + 4` bypasses the conductor blowup
completely.

Main theorems:
  1. `h2_conductor_descent_impossible` (**Theorem T1-14**):
       If `y - 1 = f^2 * d0` (`d0 ≥ 3`, `f ≥ 1`), `T0^2 - d0 * W0^2 = 1` (`T0 ≥ 2`, `W0 ≥ 1`),
       `2 * T0 < d0`, `(3 * d0 * f^2 + 4) * (T0 + 1) < 2 * d0^2`, and `4 * W0^2 - 3 * f^2` is
       not a square in `ℤ`, then `x^2 + x + 1 ≠ repunit y (2 * t)` for ALL `t ≥ 1`.
  2. `h2_conductor_family_impossible` (**Explicit Arbitrary-Degree Family**):
       For EVERY `f ≥ 2`, `m ≥ 1` with `2 * m ≥ 3 * f^2 + 5`, and `t ≥ 1`,
       `x^2 + x + 1 ≠ repunit (f^2 * (m^2 - 1) + 1) (2 * t)`
       (even though `T_D ~ (2m)^f ~ D^{f/2}` grows to arbitrarily high degree in `D`).
-/

namespace GoormaghtighH2Conductor

open GoormaghtighH2RealQuad
open GoormaghtighH2SmallUnit

private theorem sq_lt_of_pos_local {a b : ℤ} (ha : 0 ≤ a) (hb : 0 ≤ b) (h : a ^ 2 < b ^ 2) :
    a < b := by
  by_contra hge
  have hle : b ≤ a := by omega
  have hsq : b ^ 2 ≤ a ^ 2 := by
    rw [sq, sq]; exact mul_le_mul hle hle hb ha
  omega

/-- **Theorem T1-14 (Conductor-Descent Kill)**:
    For EVERY `y ≥ 4` with `y - 1 = f^2 * d0` (`d0 ≥ 3`, `f ≥ 1`) and `t ≥ 1`,
    if `T0^2 - d0 * W0^2 = 1` (`2 ≤ T0`, `1 ≤ W0`, `2 * T0 < d0`),
    `(3 * d0 * f^2 + 4) * (T0 + 1) < 2 * d0^2`, and `4 * W0^2 - 3 * f^2` is not a square in `ℤ`,
    then `x^2 + x + 1 ≠ repunit y (2 * t)`. -/
theorem h2_conductor_descent_impossible {x y t : ℕ} {d0 f T0 W0 : ℤ}
    (hy : 4 ≤ y) (hd0 : 3 ≤ d0) (hf : 1 ≤ f) (hD_fac : (y : ℤ) - 1 = f ^ 2 * d0)
    (hT0 : 2 ≤ T0) (hW0 : 1 ≤ W0) (hT0_small : 2 * T0 < d0)
    (hunit : T0 ^ 2 - d0 * W0 ^ 2 = 1)
    (hbox : (3 * d0 * f ^ 2 + 4) * (T0 + 1) < 2 * d0 ^ 2)
    (hnot_sq : ∀ v : ℤ, v ^ 2 ≠ 4 * W0 ^ 2 - 3 * f ^ 2)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : False := by
  set N : ℤ := 3 * d0 * f ^ 2 + 4
  have hN1 : 1 ≤ N := by
    have : 0 ≤ 3 * d0 * f ^ 2 := mul_nonneg (mul_nonneg (by omega) (by omega)) (sq_nonneg f)
    dsimp [N]; linarith
  have hpell := pell_real_quad_eq (by omega) hsol
  have hnorm : (2 * (y : ℤ) ^ t) ^ 2 - d0 * (f * (2 * (x : ℤ) + 1)) ^ 2 = N := by
    dsimp [N]
    linear_combination hpell + ((2 * (x : ℤ) + 1) ^ 2 + 3) * hD_fac
  have hcong : d0 ∣ 2 * (y : ℤ) ^ t - 2 := by
    have h1 : ((y : ℤ) - 1) ∣ (y : ℤ) ^ t - 1 := by
      simpa [one_pow] using sub_dvd_pow_sub_pow (y : ℤ) 1 t
    have h2 : d0 ∣ (y : ℤ) - 1 := ⟨f ^ 2, by linarith⟩
    obtain ⟨q, hq⟩ := dvd_trans h2 h1
    exact ⟨2 * q, by linear_combination 2 * hq⟩
  obtain ⟨u₀, v₀, hu₀_pos, hnorm₀, hnag, hcong₀⟩ :=
    nagell_dual_number_descent hd0 hN1 hT0 hW0 hunit (by positivity) hnorm (Or.inl hcong)
  have hu₀_lt_d0 : u₀ < d0 := by
    have hsq : u₀ ^ 2 < d0 ^ 2 := by dsimp [N] at hnag; linarith
    exact sq_lt_of_pos_local hu₀_pos.le (by omega) hsq
  rcases hcong₀ with ⟨q, hq⟩ | ⟨q, hq⟩
  · have hq0 : q = 0 := by
      by_cases hq1 : 1 ≤ q
      · have : d0 * 1 ≤ d0 * q := mul_le_mul_of_nonneg_left hq1 (by omega : 0 ≤ d0); omega
      · by_cases hqn : q ≤ -1
        · have := mul_le_mul_of_nonneg_left hqn (by omega : 0 ≤ d0); omega
        · omega
    have hu2 : u₀ = 2 := by rw [hq0] at hq; omega
    rw [hu2] at hnorm₀
    have hv_neg : d0 * v₀ ^ 2 = -(3 * d0 * f ^ 2) := by dsimp [N] at hnorm₀; linarith
    have hpos : 0 < 3 * d0 * f ^ 2 := mul_pos (mul_pos (by omega) (by omega)) (by positivity)
    have hnn : 0 ≤ d0 * v₀ ^ 2 := mul_nonneg (by omega) (sq_nonneg v₀)
    linarith
  · have hq0 : q = 0 := by
      by_cases hq1 : 1 ≤ q
      · have : d0 * 1 ≤ d0 * q := mul_le_mul_of_nonneg_left hq1 (by omega : 0 ≤ d0); omega
      · by_cases hqn : q ≤ -1
        · have := mul_le_mul_of_nonneg_left hqn (by omega : 0 ≤ d0); omega
        · omega
    have hu2T : u₀ = 2 * T0 := by rw [hq0] at hq; omega
    rw [hu2T] at hnorm₀
    have hv_eq : d0 * v₀ ^ 2 = d0 * (4 * W0 ^ 2 - 3 * f ^ 2) := by
      dsimp [N] at hnorm₀; linear_combination -hnorm₀ + 4 * hunit
    have hvsq : v₀ ^ 2 = 4 * W0 ^ 2 - 3 * f ^ 2 := mul_left_cancel₀ (by omega : d0 ≠ 0) hv_eq
    exact hnot_sq v₀ hvsq

/-- **Explicit Arbitrary-Degree Conductor Family (`T_D ~ D^{f/2}`)**:
    For EVERY `f ≥ 2`, `m ≥ 1` with `2 * m ≥ 3 * f^2 + 5`, and `t ≥ 1`,
    `x^2 + x + 1 ≠ repunit (f^2 * (m^2 - 1) + 1) (2 * t)`. -/
theorem h2_conductor_family_impossible {x f m t : ℕ} (hf : 2 ≤ f) (hm : 3 * f ^ 2 + 5 ≤ 2 * m)
    (hsol : x ^ 2 + x + 1 = repunit (f ^ 2 * (m ^ 2 - 1) + 1) (2 * t)) : False := by
  have hf2 : 4 ≤ f ^ 2 := by
    calc 4 = 2 * 2 := by norm_num
      _ ≤ f * f := Nat.mul_le_mul hf hf
      _ = f ^ 2 := by ring
  have hm9 : 9 ≤ m := by omega
  have hm2 : 81 ≤ m ^ 2 := by
    calc 81 = 9 * 9 := by norm_num
      _ ≤ m * m := Nat.mul_le_mul hm9 hm9
      _ = m ^ 2 := by ring
  have hy4 : 4 ≤ f ^ 2 * (m ^ 2 - 1) + 1 := by
    have : 4 * 80 ≤ f ^ 2 * (m ^ 2 - 1) := Nat.mul_le_mul hf2 (by omega)
    omega
  set d0 : ℤ := (m : ℤ) ^ 2 - 1
  have hm_z : (9 : ℤ) ≤ (m : ℤ) := by exact_mod_cast hm9
  have hm2_z : (81 : ℤ) ≤ (m : ℤ) ^ 2 := by exact_mod_cast hm2
  have hf_z : (2 : ℤ) ≤ (f : ℤ) := by exact_mod_cast hf
  have hf2_z : (4 : ℤ) ≤ (f : ℤ) ^ 2 := by exact_mod_cast hf2
  have hmf_z : 3 * (f : ℤ) ^ 2 + 5 ≤ 2 * (m : ℤ) := by exact_mod_cast hm
  have hd0 : 3 ≤ d0 := by dsimp [d0]; linarith
  have hD_fac : ((f ^ 2 * (m ^ 2 - 1) + 1 : ℕ) : ℤ) - 1 = (f : ℤ) ^ 2 * d0 := by
    dsimp [d0]; zify [show 1 ≤ m ^ 2 by omega]; ring
  have hT0_small : 2 * (m : ℤ) < d0 := by
    set k : ℤ := (m : ℤ) - 9
    have hk : 0 ≤ k := by omega
    have hdiff : d0 - 2 * (m : ℤ) = k ^ 2 + 16 * k + 62 := by dsimp [d0, k]; ring
    have hpos : 0 < k ^ 2 + 16 * k + 62 := by positivity
    linarith
  have hunit : (m : ℤ) ^ 2 - d0 * 1 ^ 2 = 1 := by dsimp [d0]; ring
  have hbox : (3 * d0 * (f : ℤ) ^ 2 + 4) * ((m : ℤ) + 1) < 2 * d0 ^ 2 := by
    have hfac : 2 * d0 ^ 2 - (3 * d0 * (f : ℤ) ^ 2 + 4) * ((m : ℤ) + 1) =
        ((m : ℤ) + 1) * (d0 * (2 * (m : ℤ) - 2 - 3 * (f : ℤ) ^ 2) - 4) := by
      dsimp [d0]; ring
    have h1 : 3 ≤ 2 * (m : ℤ) - 2 - 3 * (f : ℤ) ^ 2 := by linarith
    have h2 : 80 ≤ d0 := by dsimp [d0]; linarith
    have h3 : 80 * 3 ≤ d0 * (2 * (m : ℤ) - 2 - 3 * (f : ℤ) ^ 2) :=
      mul_le_mul h2 h1 (by omega) (by omega)
    have hpos : 0 < ((m : ℤ) + 1) * (d0 * (2 * (m : ℤ) - 2 - 3 * (f : ℤ) ^ 2) - 4) :=
      mul_pos (by omega) (by linarith)
    linarith
  have hnot_sq : ∀ v : ℤ, v ^ 2 ≠ 4 * 1 ^ 2 - 3 * (f : ℤ) ^ 2 := by
    intro v hv
    have : 0 ≤ v ^ 2 := sq_nonneg v
    linarith
  exact h2_conductor_descent_impossible hy4 hd0 (by omega) hD_fac (by omega) (by norm_num)
    hT0_small hunit hbox hnot_sq hsol

#print axioms h2_conductor_descent_impossible
#print axioms h2_conductor_family_impossible

end GoormaghtighH2Conductor
