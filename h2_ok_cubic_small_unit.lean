import Mathlib.Data.Int.Order.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Zify
import h2_real_quad_theory1

/-!
# Goormaghtigh H2 (`n = 2t ≥ 4`) — Maximal-Order `𝒪_K` Cubic Small-Unit & `m^2 - 3`, `m^2 + 5` Kills

Zero `sorry`, zero `nlinarith`, standard axioms only.

Main theorems:
  1. `ok_nagell_dual_number_descent`:
       Maximal-order `𝒪_K = ℤ[(1 + √D)/2]` Nagell descent + Dual-Number Sign Lock
       using any norm-`+1` unit `T2^2 - D * W2^2 = 4`, with an arbitrary step invariant `P`.
  2. `h2_ok_cubic_small_unit_impossible` (**Theorem T1-9 — Cubic Small-Unit Kill**):
       For EVERY even `y ≥ 8` (`y ≠ m^2 + 5`), if `T2^2 - (y - 1) * W2^2 = 4` has
       `3 ≤ T2`, `2 * T2 < y - 1`, `1 ≤ W2`, and `W2 ≠ 2`, then
       `x^2 + x + 1 ≠ repunit y (2 * t)` for ALL `t ≥ 1`.
       (On `y ≡ 6 (mod 8)` with odd `W2`, the `ℤ[√D]` unit is `T = (T2^3 - 3*T2)/2`,
       killing `T` up to `D^3 / 16`.)
  3. `h2_m2_sub_three_impossible` (**Theorem T1-10**):
       For EVERY odd `m ≥ 5` and `t ≥ 1`, `x^2 + x + 1 ≠ repunit (m^2 - 3) (2 * t)`.
  4. `h2_m2_add_five_mod9_impossible` (**Theorem T1-11**):
       For EVERY odd `m ≥ 7` with `m % 9 ∈ {1, 4, 5, 8}` (`3 ∥ m^2 + 5`) and `t ≥ 2`,
       `x^2 + x + 1 ≠ repunit (m^2 + 5) (2 * t)`.
-/

namespace GoormaghtighH2OKCubic

open GoormaghtighH2RealQuad

/-! ## 1. Elementary Helpers & `𝒪_K` Nagell Descent -/

private theorem sq_lt_of_pos {a b : ℤ} (ha : 0 ≤ a) (hb : 0 ≤ b) (h : a ^ 2 < b ^ 2) : a < b := by
  by_contra hge
  have hle : b ≤ a := by omega
  have hsq : b ^ 2 ≤ a ^ 2 := by
    rw [sq, sq]; exact mul_le_mul hle hle hb ha
  omega

private theorem parity_same_of_odd_D {D a b c : ℤ} (hD : D % 2 = 1)
    (heq : a ^ 2 - D * b ^ 2 = 4 * c) : (2 : ℤ) ∣ a - b := by
  have hDa : D = 2 * (D / 2) + 1 := by omega
  have ha : a = 2 * (a / 2) + a % 2 := (Int.mul_ediv_add_emod a 2).symm
  have hb : b = 2 * (b / 2) + b % 2 := (Int.mul_ediv_add_emod b 2).symm
  have hra : a % 2 = 0 ∨ a % 2 = 1 := by omega
  have hrb : b % 2 = 0 ∨ b % 2 = 1 := by omega
  rcases hra with ha0 | ha1 <;> rcases hrb with hb0 | hb1
  · exact ⟨a / 2 - b / 2, by omega⟩
  · rw [ha0, add_zero] at ha; rw [hb1] at hb
    have h2 : a ^ 2 - D * b ^ 2 =
        2 * (2 * (a / 2) ^ 2 - (D / 2) * b ^ 2 - 2 * (b / 2) ^ 2 - 2 * (b / 2)) - 1 := by
      linear_combination (a + 2 * (a / 2)) * ha - (b + 2 * (b / 2) + 1) * hb - b ^ 2 * hDa
    omega
  · rw [ha1] at ha; rw [hb0, add_zero] at hb
    have h2 : a ^ 2 - D * b ^ 2 =
        2 * (2 * (a / 2) ^ 2 + 2 * (a / 2) - 2 * D * (b / 2) ^ 2) + 1 := by
      linear_combination (a + 2 * (a / 2) + 1) * ha - D * (b + 2 * (b / 2)) * hb
    omega
  · exact ⟨a / 2 - b / 2, by omega⟩

/-- **Maximal-Order `𝒪_K` Nagell Descent + Dual-Number Sign Lock (with Invariant `P`)**:
    Given odd `D ≥ 3`, `N ≥ 1`, an `𝒪_K` norm-`+1` unit `T2^2 - D * W2^2 = 4` (`T2 ≥ 3`, `W2 ≥ 1`),
    and any positive solution `(U, V)` of `U^2 - D * V^2 = 4 * N` with `D ∣ U - 4 ∨ D ∣ U - 2 * T2`
    and `P U V`, descends to a minimal positive solution `(U₀, V₀)` satisfying:
    `U₀^2 ≤ N * (T2 + 2)`, `D ∣ U₀ - 4 ∨ D ∣ U₀ - 2 * T2`, and `P U₀ V₀`. -/
theorem ok_nagell_dual_number_descent {D N T2 W2 : ℤ} (hD : 3 ≤ D) (hD_odd : D % 2 = 1)
    (hN : 1 ≤ N) (hT2 : 3 ≤ T2) (hW2 : 1 ≤ W2) (hunit : T2 ^ 2 - D * W2 ^ 2 = 4)
    (P : ℤ → ℤ → Prop)
    (hP_step : ∀ U V U' V' : ℤ,
      2 * U' = T2 * U - D * W2 * |V| → 2 * V' = T2 * |V| - W2 * U → P U V → P U' V')
    {U V : ℤ} (hU : 0 < U) (hnorm : U ^ 2 - D * V ^ 2 = 4 * N)
    (hcong : D ∣ U - 4 ∨ D ∣ U - 2 * T2) (hP : P U V) :
    ∃ U₀ V₀ : ℤ, 0 < U₀ ∧ U₀ ^ 2 - D * V₀ ^ 2 = 4 * N ∧
      U₀ ^ 2 ≤ N * (T2 + 2) ∧ (D ∣ U₀ - 4 ∨ D ∣ U₀ - 2 * T2) ∧ P U₀ V₀ := by
  have hT2W2 : (2 : ℤ) ∣ T2 - W2 := parity_same_of_odd_D (c := 1) hD_odd (by linarith)
  have hcopD2 : IsCoprime D 2 := ⟨1, -(D / 2), by omega⟩
  suffices h : ∀ n : ℕ, ∀ U V : ℤ, U.toNat = n → 0 < U → U ^ 2 - D * V ^ 2 = 4 * N →
      (D ∣ U - 4 ∨ D ∣ U - 2 * T2) → P U V →
      ∃ U₀ V₀ : ℤ, 0 < U₀ ∧ U₀ ^ 2 - D * V₀ ^ 2 = 4 * N ∧
        U₀ ^ 2 ≤ N * (T2 + 2) ∧ (D ∣ U₀ - 4 ∨ D ∣ U₀ - 2 * T2) ∧ P U₀ V₀ from
    h U.toNat U V rfl hU hnorm hcong hP
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro U V hn hU hnorm hcong hP
    by_cases hbound : U ^ 2 ≤ N * (T2 + 2)
    · exact ⟨U, V, hU, hnorm, hbound, hcong, hP⟩
    · have hgt : N * (T2 + 2) < U ^ 2 := by omega
      set Va : ℤ := |V|
      have hVa_nn : 0 ≤ Va := abs_nonneg V
      have hnorm_Va : U ^ 2 - D * Va ^ 2 = 4 * N := by
        dsimp only [Va]; rw [sq_abs]; exact hnorm
      have hUVa : (2 : ℤ) ∣ U - Va := parity_same_of_odd_D hD_odd hnorm_Va
      have h2U' : (2 : ℤ) ∣ T2 * U - D * W2 * Va := by
        obtain ⟨a, ha⟩ := hT2W2
        obtain ⟨b, hb⟩ := hUVa
        refine ⟨a * U + W2 * b - (D / 2) * W2 * Va, ?_⟩
        have hD_eq : D = 2 * (D / 2) + 1 := by omega
        linear_combination U * ha + W2 * hb - W2 * Va * hD_eq
      have h2V' : (2 : ℤ) ∣ T2 * Va - W2 * U := by
        obtain ⟨a, ha⟩ := hT2W2
        obtain ⟨b, hb⟩ := hUVa
        refine ⟨a * Va - W2 * b, ?_⟩
        linear_combination Va * ha - W2 * hb
      obtain ⟨U', hU'_eq⟩ := h2U'
      obtain ⟨V', hV'_eq⟩ := h2V'
      have h2U'_eq : 2 * U' = T2 * U - D * W2 * Va := hU'_eq.symm
      have h2V'_eq : 2 * V' = T2 * Va - W2 * U := hV'_eq.symm
      have hnorm' : U' ^ 2 - D * V' ^ 2 = 4 * N := by
        have h4 : 4 * (U' ^ 2 - D * V' ^ 2) = 4 * (4 * N) := by
          linear_combination
            (2 * U' + T2 * U - D * W2 * Va) * h2U'_eq -
            D * (2 * V' + T2 * Va - W2 * U) * h2V'_eq +
            (U ^ 2 - D * Va ^ 2) * hunit + 4 * hnorm_Va
        omega
      have hU'_pos : 0 < U' := by
        have hL_nn : 0 ≤ D * W2 * Va := mul_nonneg (mul_nonneg (by omega) (by omega)) hVa_nn
        have hR_pos : 0 < T2 * U := mul_pos (by omega) hU
        have hsq : (D * W2 * Va) ^ 2 < (T2 * U) ^ 2 := by
          have hid : (T2 * U) ^ 2 - (D * W2 * Va) ^ 2 = T2 ^ 2 * (4 * N) + 4 * D * Va ^ 2 := by
            linear_combination T2 ^ 2 * hnorm_Va + D * Va ^ 2 * hunit
          have h1 : 0 < T2 ^ 2 * (4 * N) := mul_pos (by positivity) (by omega)
          have h2 : 0 ≤ 4 * D * Va ^ 2 := mul_nonneg (by omega) (sq_nonneg Va)
          linarith
        have hlt := sq_lt_of_pos hL_nn hR_pos.le hsq
        omega
      have hU'_lt : U' < U := by
        have hL_nn : 0 ≤ (T2 - 2) * U := mul_nonneg (by omega) hU.le
        have hR_nn : 0 ≤ D * W2 * Va := mul_nonneg (mul_nonneg (by omega) (by omega)) hVa_nn
        have hsq : ((T2 - 2) * U) ^ 2 < (D * W2 * Va) ^ 2 := by
          have hid : (D * W2 * Va) ^ 2 - ((T2 - 2) * U) ^ 2 =
              4 * (T2 - 2) * (U ^ 2 - N * (T2 + 2)) := by
            linear_combination -(T2 ^ 2 - 4) * hnorm_Va - D * Va ^ 2 * hunit
          have hpos : 0 < 4 * (T2 - 2) * (U ^ 2 - N * (T2 + 2)) :=
            mul_pos (by omega) (by omega)
          linarith
        have hlt := sq_lt_of_pos hL_nn hR_nn hsq
        linarith
      have hcong' : D ∣ U' - 4 ∨ D ∣ U' - 2 * T2 := by
        rcases hcong with ⟨q, hq⟩ | ⟨q, hq⟩
        · right
          have h2d : D ∣ 2 * (U' - 2 * T2) :=
            ⟨T2 * q - W2 * Va, by linear_combination h2U'_eq + T2 * hq⟩
          exact hcopD2.dvd_of_dvd_mul_left h2d
        · left
          have h2d : D ∣ 2 * (U' - 4) :=
            ⟨T2 * q + 2 * W2 ^ 2 - W2 * Va, by linear_combination h2U'_eq + T2 * hq + 2 * hunit⟩
          exact hcopD2.dvd_of_dvd_mul_left h2d
      have hP' : P U' V' := hP_step U V U' V' h2U'_eq h2V'_eq hP
      exact ih U'.toNat (by omega) U' V' rfl hU'_pos hnorm' hcong' hP'

private theorem four_mul_pow_sub_four_dvd {y t : ℕ} (hy : 2 ≤ y) :
    ((y : ℤ) - 1) ∣ 4 * (y : ℤ) ^ t - 4 := by
  have h1 : ((y : ℤ) - 1) ∣ (y : ℤ) ^ t - 1 := by
    simpa [one_pow] using sub_dvd_pow_sub_pow (y : ℤ) 1 t
  obtain ⟨q, hq⟩ := h1
  exact ⟨4 * q, by linear_combination 4 * hq⟩

/-! ## 2. Theorem T1-9: Cubic `𝒪_K` Small-Unit Annihilation (`T2 < (y - 1) / 2`) -/

private theorem sq_eq_four_mul_sq_sub_three_impossible {V W2 : ℤ} (hW2 : 1 ≤ W2) (hW2_ne : W2 ≠ 2)
    (h : V ^ 2 = 4 * W2 ^ 2 - 12) : False := by
  set Va : ℤ := |V|
  have hfac : (2 * W2 - Va) * (2 * W2 + Va) = 12 := by
    have : Va ^ 2 = 4 * W2 ^ 2 - 12 := by dsimp [Va]; rw [sq_abs]; exact h
    linear_combination -this
  have hVa_nn : 0 ≤ Va := abs_nonneg V
  by_cases hW1 : W2 = 1
  · subst hW1; have : 0 ≤ V ^ 2 := sq_nonneg V; omega
  · have hW3 : 3 ≤ W2 := by omega
    have hsum : 6 ≤ 2 * W2 + Va := by omega
    by_cases hle0 : 2 * W2 - Va ≤ 0
    · have := mul_nonpos_of_nonpos_of_nonneg hle0 (by omega : 0 ≤ 2 * W2 + Va); omega
    · by_cases hge3 : 3 ≤ 2 * W2 - Va
      · have := mul_le_mul_of_nonneg_right hge3 (by omega : 0 ≤ 2 * W2 + Va); linarith
      · have h12 : 2 * W2 - Va = 1 ∨ 2 * W2 - Va = 2 := by omega
        rcases h12 with h1 | h2
        · rw [h1, one_mul] at hfac; omega
        · rw [h2] at hfac; omega

/-- **Theorem T1-9 (Cubic `𝒪_K` Small-Unit Annihilation)**:
    For EVERY even `y ≥ 8` (`y ≠ m^2 + 5`) and `t ≥ 1`, if `T2^2 - (y - 1) * W2^2 = 4`
    admits a solution with `3 ≤ T2`, `2 * T2 < y - 1`, `1 ≤ W2`, and `W2 ≠ 2`,
    then `x^2 + x + 1 ≠ repunit y (2 * t)`. -/
theorem h2_ok_cubic_small_unit_impossible {x y t : ℕ} {T2 W2 : ℤ} (hy : 8 ≤ y) (heven : Even y)
    (ht : 1 ≤ t) (hnot_m5 : ∀ m : ℕ, y ≠ m ^ 2 + 5)
    (hT2 : 3 ≤ T2) (hT2_small : 2 * T2 < (y : ℤ) - 1) (hW2 : 1 ≤ W2) (hW2_ne2 : W2 ≠ 2)
    (hunit : T2 ^ 2 - ((y : ℤ) - 1) * W2 ^ 2 = 4)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : False := by
  set D : ℤ := (y : ℤ) - 1
  set N : ℤ := 3 * (y : ℤ) + 1
  have hD7 : 7 ≤ D := by omega
  have hD_odd : D % 2 = 1 := by obtain ⟨k, rfl⟩ := heven; dsimp [D]; omega
  have hpell := pell_real_quad_eq (by omega) hsol
  have hnorm4 : (4 * (y : ℤ) ^ t) ^ 2 - D * (2 * (2 * (x : ℤ) + 1)) ^ 2 = 4 * N := by
    dsimp [D, N]; linear_combination 4 * hpell
  have hcong : D ∣ 4 * (y : ℤ) ^ t - 4 := four_mul_pow_sub_four_dvd (by omega)
  obtain ⟨U₀, V₀, hU₀_pos, hnorm₀, hnag, hcong₀, _⟩ :=
    ok_nagell_dual_number_descent (by omega) hD_odd (by omega) hT2 hW2 hunit
      (fun _ _ => True) (fun _ _ _ _ _ _ _ => trivial)
      (by positivity) hnorm4 (Or.inl hcong) trivial
  have hN_eq : N = 3 * D + 4 := by dsimp [N, D]; ring
  -- Bound 1: `U₀ < 2 * D + 4`
  have hU₀_lt_2D4 : U₀ < 2 * D + 4 := by
    have h2T2 : 2 * (T2 + 2) ≤ D + 3 := by omega
    have h1 : 2 * U₀ ^ 2 ≤ (3 * D + 4) * (D + 3) := by
      calc 2 * U₀ ^ 2 ≤ 2 * (N * (T2 + 2)) := by linarith
        _ = (3 * D + 4) * (2 * (T2 + 2)) := by rw [hN_eq]; ring
        _ ≤ (3 * D + 4) * (D + 3) := mul_le_mul_of_nonneg_left h2T2 (by omega)
    have hdiff : 2 * (2 * D + 4) ^ 2 - (3 * D + 4) * (D + 3) = 5 * D ^ 2 + 19 * D + 20 := by ring
    have hpos : 0 < 5 * D ^ 2 + 19 * D + 20 := by positivity
    exact sq_lt_of_pos hU₀_pos.le (by omega) (by linarith)
  -- Bound 2: `U₀ < 2 * T2 + D`
  have hU₀_lt_2T2D : U₀ < 2 * T2 + D := by
    set a : ℤ := T2 - 3
    set b : ℤ := D - 7
    have ha : 0 ≤ a := by omega
    have hb : 0 ≤ b := by omega
    have hdiff : (2 * T2 + D) ^ 2 - (3 * D + 4) * (T2 + 2) =
        4 * a ^ 2 + a * b + 27 * a + b ^ 2 + 11 * b + 44 := by
      dsimp [a, b]; ring
    have hpos : 0 < 4 * a ^ 2 + a * b + 27 * a + b ^ 2 + 11 * b + 44 := by positivity
    rw [hN_eq] at hnag
    exact sq_lt_of_pos hU₀_pos.le (by omega) (by linarith)
  rcases hcong₀ with ⟨q, hq⟩ | ⟨q, hq⟩
  · have hq01 : q = 0 ∨ q = 1 := by
      by_cases hq2 : 2 ≤ q
      · have : D * 2 ≤ D * q := mul_le_mul_of_nonneg_left hq2 (by omega : 0 ≤ D); omega
      · by_cases hqn : q ≤ -1
        · have := mul_le_mul_of_nonneg_left hqn (by omega : 0 ≤ D); omega
        · omega
    rcases hq01 with rfl | rfl
    · have hU4 : U₀ = 4 := by omega
      rw [hU4] at hnorm₀
      have hV_neg : D * V₀ ^ 2 = -12 * D := by rw [hN_eq] at hnorm₀; linarith
      have hV_nn : 0 ≤ D * V₀ ^ 2 := mul_nonneg (by omega) (sq_nonneg V₀)
      omega
    · have hUD4 : U₀ = D + 4 := by omega
      rw [hUD4, hN_eq] at hnorm₀
      have hV_eq : D * V₀ ^ 2 = D * (D - 4) := by linear_combination -hnorm₀
      have hVsq : V₀ ^ 2 = D - 4 := mul_left_cancel₀ (by omega : D ≠ 0) hV_eq
      have hy_eq : y = V₀.natAbs ^ 2 + 5 := by
        have hz : ((V₀.natAbs : ℤ) ^ 2) + 5 = (y : ℤ) := by
          rw [Int.natAbs_sq V₀]; dsimp [D] at hVsq; linarith
        exact_mod_cast hz.symm
      exact hnot_m5 V₀.natAbs hy_eq
  · have hq0 : q = 0 := by
      by_cases hq1 : 1 ≤ q
      · have : D ≤ D * q := by simpa using mul_le_mul_of_nonneg_left hq1 (by omega : 0 ≤ D)
        omega
      · by_cases hqn : q ≤ -1
        · have := mul_le_mul_of_nonneg_left hqn (by omega : 0 ≤ D); omega
        · omega
    have hU2T2 : U₀ = 2 * T2 := by rw [hq0] at hq; omega
    rw [hU2T2, hN_eq] at hnorm₀
    have hV_eq : D * V₀ ^ 2 = D * (4 * W2 ^ 2 - 12) := by
      linear_combination -hnorm₀ + 4 * hunit
    exact sq_eq_four_mul_sq_sub_three_impossible hW2 hW2_ne2
      (mul_left_cancel₀ (by omega : D ≠ 0) hV_eq)

/-! ## 3. Theorem T1-10: Complete Infinite Family Kill `y = m^2 - 3` (`m ≥ 5` Odd) -/

/-- **Theorem T1-10**: For EVERY odd `m ≥ 5` and `t ≥ 1`,
    `x^2 + x + 1 ≠ repunit (m^2 - 3) (2 * t)`. -/
theorem h2_m2_sub_three_impossible {x m t : ℕ} (hm : 5 ≤ m) (hodd : Odd m) (ht : 1 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit (m ^ 2 - 3) (2 * t)) : False := by
  set y := m ^ 2 - 3
  have hm2 : 25 ≤ m ^ 2 := by
    calc 25 = 5 * 5 := by norm_num
      _ ≤ m * m := Nat.mul_le_mul hm hm
      _ = m ^ 2 := by ring
  have hy8 : 8 ≤ y := by omega
  have heven : Even y := by
    obtain ⟨j, rfl⟩ := hodd
    refine ⟨2 * j ^ 2 + 2 * j - 1, ?_⟩
    have hsq : (2 * j + 1) ^ 2 = 4 * j ^ 2 + 4 * j + 1 := by ring
    have hj1 : 1 ≤ j ^ 2 + j := by
      have h2j : 2 ≤ j := by omega
      have h4j : 4 ≤ j * j := Nat.mul_le_mul h2j h2j
      rw [sq]; omega
    dsimp [y]; rw [hsq]; omega
  have hnot_m5 : ∀ n : ℕ, y ≠ n ^ 2 + 5 := by
    intro n heq
    have hdiff : (m : ℤ) ^ 2 - (n : ℤ) ^ 2 = 8 := by
      have hm_eq : m ^ 2 = n ^ 2 + 8 := by dsimp [y] at heq; omega
      have hcast : ((m ^ 2 : ℕ) : ℤ) = ((n ^ 2 + 8 : ℕ) : ℤ) := by exact_mod_cast hm_eq
      push_cast at hcast; linarith
    have hfac : ((m : ℤ) - (n : ℤ)) * ((m : ℤ) + (n : ℤ)) = 8 := by linear_combination hdiff
    have hsum : 5 ≤ (m : ℤ) + (n : ℤ) := by omega
    by_cases hle0 : (m : ℤ) - (n : ℤ) ≤ 0
    · have := mul_nonpos_of_nonpos_of_nonneg hle0 (by omega : 0 ≤ (m : ℤ) + (n : ℤ)); omega
    · by_cases hge2 : 2 ≤ (m : ℤ) - (n : ℤ)
      · have := mul_le_mul_of_nonneg_right hge2 (by omega : 0 ≤ (m : ℤ) + (n : ℤ)); linarith
      · have h1 : (m : ℤ) - (n : ℤ) = 1 := by omega
        rw [h1, one_mul] at hfac; omega
  have hT2_small : 2 * (m : ℤ) < (y : ℤ) - 1 := by
    set k : ℤ := (m : ℤ) - 5
    have hk : 0 ≤ k := by omega
    have hDy : (y : ℤ) - 1 = (m : ℤ) ^ 2 - 4 := by dsimp [y]; zify [show 3 ≤ m ^ 2 by omega]; ring
    rw [hDy]
    have : (m : ℤ) ^ 2 - 4 - 2 * (m : ℤ) = k ^ 2 + 8 * k + 11 := by dsimp [k]; ring
    have : 0 < k ^ 2 + 8 * k + 11 := by positivity
    linarith
  have hunit : (m : ℤ) ^ 2 - ((y : ℤ) - 1) * 1 ^ 2 = 4 := by
    have hDy : (y : ℤ) - 1 = (m : ℤ) ^ 2 - 4 := by dsimp [y]; zify [show 3 ≤ m ^ 2 by omega]; ring
    rw [hDy]; ring
  exact h2_ok_cubic_small_unit_impossible hy8 heven ht hnot_m5 (by omega) hT2_small
    (by norm_num) (by norm_num) hunit hsol

/-! ## 4. Theorem T1-11: `y = m^2 + 5` (`m ≥ 7` Odd, `3 ∥ y`, All `t ≥ 2`) -/

/-- Multiplication in `(ZMod 18)[w]` where `w^2 = w + s` (representing `ℤ[(1 + √D)/2] / 18`). -/
def wMul18 (s : ZMod 18) (a b : ZMod 18 × ZMod 18) : ZMod 18 × ZMod 18 :=
  (a.1 * b.1 + a.2 * b.2 * s, a.1 * b.2 + a.2 * b.1 + a.2 * b.2)

def wConj18 (a : ZMod 18 × ZMod 18) : ZMod 18 × ZMod 18 :=
  (a.1 + a.2, -a.2)

def wPow18 (s : ZMod 18) (a : ZMod 18 × ZMod 18) : ℕ → ZMod 18 × ZMod 18
  | 0 => (1, 0)
  | n + 1 => wMul18 s (wPow18 s a n) a

def toW18 (U V : ℤ) : ZMod 18 × ZMod 18 :=
  ((((U - V) / 2 : ℤ) : ZMod 18), (V : ZMod 18))

def wU18 (a : ZMod 18 × ZMod 18) : ZMod 18 := 2 * a.1 + a.2

private theorem wMul18_assoc (s : ZMod 18) (a b c : ZMod 18 × ZMod 18) :
    wMul18 s (wMul18 s a b) c = wMul18 s a (wMul18 s b c) := by
  ext <;> dsimp [wMul18] <;> ring

private theorem wMul18_one_right (s : ZMod 18) (a : ZMod 18 × ZMod 18) :
    wMul18 s a (1, 0) = a := by
  ext <;> dsimp [wMul18] <;> ring

private theorem wConj18_mul (s : ZMod 18) (a b : ZMod 18 × ZMod 18) :
    wConj18 (wMul18 s a b) = wMul18 s (wConj18 a) (wConj18 b) := by
  ext <;> dsimp [wConj18, wMul18] <;> ring

private theorem wPow18_add (s : ZMod 18) (a : ZMod 18 × ZMod 18) (m : ℕ) :
    ∀ n : ℕ, wPow18 s a (m + n) = wMul18 s (wPow18 s a m) (wPow18 s a n)
  | 0 => by simp [wPow18, wMul18_one_right]
  | n + 1 => by rw [← Nat.add_assoc, wPow18, wPow18_add s a m n, wPow18, wMul18_assoc]

/-- Exact finite verification over all `m_r : Fin 72` with `m_r` odd and `m_r % 9 ∈ {1, 4, 5, 8}`:
    (1) `ε_2^{12} = (1, 0)` in `(ZMod 18)[w]`,
    (2) `ε_2 * conj(ε_2) = (1, 0)` in `(ZMod 18)[w]`,
    (3) Neither `α₀ * ε_2^k` nor `conj(α₀) * ε_2^k` EVER satisfies `wU18 = 0` for any `k < 12`. -/
private theorem m2_add_five_mod18_decide :
    ∀ mr : Fin 72,
      mr.val % 2 = 1 →
      (mr.val % 9 = 1 ∨ mr.val % 9 = 4 ∨ mr.val % 9 = 5 ∨ mr.val % 9 = 8) →
      let s : ZMod 18 := (((mr.val ^ 2 + 3) / 4 : ℕ) : ZMod 18)
      let eps : ZMod 18 × ZMod 18 := ((((mr.val ^ 2 + 2 - mr.val) / 2 : ℕ) : ZMod 18), (mr.val : ZMod 18))
      let aPos : ZMod 18 × ZMod 18 := ((((mr.val ^ 2 + 8 - mr.val) / 2 : ℕ) : ZMod 18), (mr.val : ZMod 18))
      let aNeg : ZMod 18 × ZMod 18 := ((((mr.val ^ 2 + 8 + mr.val) / 2 : ℕ) : ZMod 18), (-(mr.val : ZMod 18)))
      wPow18 s eps 12 = (1, 0) ∧
      wMul18 s eps (wConj18 eps) = (1, 0) ∧
      (∀ k : Fin 12, wU18 (wMul18 s aPos (wPow18 s eps k.val)) ≠ 0) ∧
      (∀ k : Fin 12, wU18 (wMul18 s aNeg (wPow18 s eps k.val)) ≠ 0) := by
  decide

private theorem toW18_step_mul {m : ℕ} (hodd : Odd m) {U V U' V' : ℤ}
    (hUV : (2 : ℤ) ∣ U - V)
    (hU' : 2 * U' = ((m : ℤ) ^ 2 + 2) * U - ((m : ℤ) ^ 2 + 4) * (m : ℤ) * V)
    (hV' : 2 * V' = ((m : ℤ) ^ 2 + 2) * V - (m : ℤ) * U) :
    let s : ZMod 18 := (((m ^ 2 + 3) / 4 : ℕ) : ZMod 18)
    let eps : ZMod 18 × ZMod 18 := ((((m ^ 2 + 2 - m) / 2 : ℕ) : ZMod 18), (m : ZMod 18))
    toW18 U' V' = wMul18 s (toW18 U V) (wConj18 eps) := by
  intro s eps
  obtain ⟨j, hj⟩ := hodd
  have hs_z : (4 : ℤ) * (((m ^ 2 + 3) / 4 : ℕ) : ℤ) = (m : ℤ) ^ 2 + 3 := by
    have : 4 ∣ m ^ 2 + 3 := ⟨j ^ 2 + j + 1, by rw [hj]; ring⟩
    exact_mod_cast Nat.mul_div_cancel' this
  have he_z : (2 : ℤ) * (((m ^ 2 + 2 - m) / 2 : ℕ) : ℤ) = (m : ℤ) ^ 2 + 2 - (m : ℤ) := by
    have hle : m ≤ m ^ 2 + 2 := by
      have : m ≤ m * m := Nat.le_mul_self m
      rw [sq]; omega
    have h2 : 2 ∣ m ^ 2 + 2 - m := ⟨2 * j ^ 2 + j + 1, by
      rw [hj]
      have hsq : (2 * j + 1) ^ 2 + 2 = 4 * j ^ 2 + 4 * j + 3 := by ring
      omega⟩
    have hnat := Nat.mul_div_cancel' h2
    have hz : ((2 * ((m ^ 2 + 2 - m) / 2) : ℕ) : ℤ) = ((m ^ 2 + 2 - m : ℕ) : ℤ) := by exact_mod_cast hnat
    rw [Nat.cast_mul, Nat.cast_ofNat] at hz
    rw [hz]; zify [hle]
  obtain ⟨a, ha⟩ := hUV
  have hUV_eq : U = 2 * a + V := by linarith
  have ha_div : (U - V) / 2 = a := by omega
  set sN : ℤ := (((m ^ 2 + 3) / 4 : ℕ) : ℤ)
  set eN : ℤ := (((m ^ 2 + 2 - m) / 2 : ℕ) : ℤ)
  have hV'_exact : V' = a * (-(m : ℤ)) + V * (eN + (m : ℤ)) + V * (-(m : ℤ)) := by
    have h2 : 2 * V' = 2 * (a * (-(m : ℤ)) + V * (eN + (m : ℤ)) + V * (-(m : ℤ))) := by
      linear_combination hV' - (m : ℤ) * hUV_eq - V * he_z
    omega
  have hU'V'_exact : (U' - V') / 2 = a * (eN + (m : ℤ)) + V * (-(m : ℤ)) * sN := by
    have h2 : 2 * (U' - V') = 4 * (a * (eN + (m : ℤ)) + V * (-(m : ℤ)) * sN) := by
      linear_combination hU' - hV' + ((m : ℤ) ^ 2 + 2 + (m : ℤ)) * hUV_eq -
        2 * a * he_z + (m : ℤ) * V * hs_z
    omega
  ext
  · dsimp only [toW18, wMul18, wConj18, s, eps]
    rw [ha_div, hU'V'_exact]
    simp only [sN, eN, Int.cast_add, Int.cast_mul, Int.cast_neg, Int.cast_natCast]
  · dsimp only [toW18, wMul18, wConj18, s, eps]
    rw [ha_div, hV'_exact]
    simp only [eN, Int.cast_add, Int.cast_mul, Int.cast_neg, Int.cast_natCast]

private theorem toW18_neg_snd {U V : ℤ} (hUV : (2 : ℤ) ∣ U - V) :
    toW18 U (-V) = wConj18 (toW18 U V) := by
  obtain ⟨a, ha⟩ := hUV
  have h1 : (U - V) / 2 = a := by omega
  have h2 : (U - (-V)) / 2 = a + V := by omega
  ext <;> dsimp [toW18, wConj18] <;> [rw [h1, h2]; skip] <;> push_cast <;> ring

private theorem m_mod72_congr (m : ℕ) (hodd : Odd m) :
    let mr : Fin 72 := ⟨m % 72, Nat.mod_lt m (by norm_num)⟩
    ((((m ^ 2 + 3) / 4 : ℕ) : ZMod 18) = (((mr.val ^ 2 + 3) / 4 : ℕ) : ZMod 18)) ∧
    ((((m ^ 2 + 2 - m) / 2 : ℕ) : ZMod 18) = (((mr.val ^ 2 + 2 - mr.val) / 2 : ℕ) : ZMod 18)) ∧
    ((((m ^ 2 + 8 - m) / 2 : ℕ) : ZMod 18) = (((mr.val ^ 2 + 8 - mr.val) / 2 : ℕ) : ZMod 18)) ∧
    ((((m ^ 2 + 8 + m) / 2 : ℕ) : ZMod 18) = (((mr.val ^ 2 + 8 + mr.val) / 2 : ℕ) : ZMod 18)) ∧
    ((m : ZMod 18) = (mr.val : ZMod 18)) := by
  intro mr
  set q := m / 72
  have hmq : m = 72 * q + mr.val := (Nat.div_add_mod m 72).symm
  have hmr_le2 : mr.val ≤ mr.val ^ 2 + 2 := by rw [sq]; have := Nat.le_mul_self mr.val; omega
  have hmr_le8 : mr.val ≤ mr.val ^ 2 + 8 := by omega
  have hm_le2 : m ≤ m ^ 2 + 2 := by rw [sq]; have := Nat.le_mul_self m; omega
  have hm_le8 : m ≤ m ^ 2 + 8 := by omega
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · have hdiv : (m ^ 2 + 3) / 4 = (mr.val ^ 2 + 3) / 4 + 18 * (72 * q ^ 2 + 2 * q * mr.val) := by
      have : m ^ 2 + 3 = (mr.val ^ 2 + 3) + 4 * (18 * (72 * q ^ 2 + 2 * q * mr.val)) := by
        rw [hmq]; ring
      rw [this, Nat.add_mul_div_left _ _ (by norm_num)]
    rw [hdiv]; push_cast
    have h18 : (18 : ZMod 18) = 0 := by decide
    rw [h18]; ring
  · have hdiv : (m ^ 2 + 2 - m) / 2 =
        (mr.val ^ 2 + 2 - mr.val) / 2 + 18 * (144 * q ^ 2 + 4 * q * mr.val - 2 * q) := by
      have h1 : m ^ 2 + 2 - m = (mr.val ^ 2 + 2 - mr.val) + 2 * (18 * (144 * q ^ 2 + 4 * q * mr.val - 2 * q)) := by
        zify [hm_le2, hmr_le2, show 2 * q ≤ 144 * q ^ 2 + 4 * q * mr.val by
          rcases Nat.eq_zero_or_pos q with hq0 | hq
          · simp [hq0]
          · have : q ≤ q ^ 2 := by rw [sq]; exact Nat.le_mul_self q
            omega]
        rw [hmq]; push_cast; ring
      rw [h1, Nat.add_mul_div_left _ _ (by norm_num)]
    rw [hdiv]; push_cast
    have h18 : (18 : ZMod 18) = 0 := by decide
    rw [h18]; ring
  · have hdiv : (m ^ 2 + 8 - m) / 2 =
        (mr.val ^ 2 + 8 - mr.val) / 2 + 18 * (144 * q ^ 2 + 4 * q * mr.val - 2 * q) := by
      have h1 : m ^ 2 + 8 - m = (mr.val ^ 2 + 8 - mr.val) + 2 * (18 * (144 * q ^ 2 + 4 * q * mr.val - 2 * q)) := by
        zify [hm_le8, hmr_le8, show 2 * q ≤ 144 * q ^ 2 + 4 * q * mr.val by
          rcases Nat.eq_zero_or_pos q with hq0 | hq
          · simp [hq0]
          · have : q ≤ q ^ 2 := by rw [sq]; exact Nat.le_mul_self q
            omega]
        rw [hmq]; push_cast; ring
      rw [h1, Nat.add_mul_div_left _ _ (by norm_num)]
    rw [hdiv]; push_cast
    have h18 : (18 : ZMod 18) = 0 := by decide
    rw [h18]; ring
  · have hdiv : (m ^ 2 + 8 + m) / 2 =
        (mr.val ^ 2 + 8 + mr.val) / 2 + 18 * (144 * q ^ 2 + 4 * q * mr.val + 2 * q) := by
      have h1 : m ^ 2 + 8 + m = (mr.val ^ 2 + 8 + mr.val) + 2 * (18 * (144 * q ^ 2 + 4 * q * mr.val + 2 * q)) := by
        rw [hmq]; ring
      rw [h1, Nat.add_mul_div_left _ _ (by norm_num)]
    rw [hdiv]; push_cast
    have h18 : (18 : ZMod 18) = 0 := by decide
    rw [h18]; ring
  · rw [hmq]; push_cast
    have h72 : (72 : ZMod 18) = 0 := by decide
    rw [h72]; ring

/-- **Theorem T1-11**: For EVERY odd `m ≥ 7` with `m % 9 ∈ {1, 4, 5, 8}` (`3 ∥ m^2 + 5`)
    and `t ≥ 2`, `x^2 + x + 1 ≠ repunit (m^2 + 5) (2 * t)`. -/
theorem h2_m2_add_five_mod9_impossible {x m t : ℕ} (hm : 7 ≤ m) (hodd : Odd m)
    (hm9 : m % 9 = 1 ∨ m % 9 = 4 ∨ m % 9 = 5 ∨ m % 9 = 8) (ht : 2 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit (m ^ 2 + 5) (2 * t)) : False := by
  set y := m ^ 2 + 5
  have hm2 : 49 ≤ m ^ 2 := by
    calc 49 = 7 * 7 := by norm_num
      _ ≤ m * m := Nat.mul_le_mul hm hm
      _ = m ^ 2 := by ring
  have hm2_z : (49 : ℤ) ≤ (m : ℤ) ^ 2 := by exact_mod_cast hm2
  set D : ℤ := (m : ℤ) ^ 2 + 4
  set N : ℤ := 3 * (m : ℤ) ^ 2 + 16
  set T2 : ℤ := (m : ℤ) ^ 2 + 2
  set W2 : ℤ := (m : ℤ)
  have hD53 : 53 ≤ D := by dsimp [D]; linarith [hm2_z]
  have hN1 : 1 ≤ N := by dsimp [N]; linarith [hm2_z]
  have hT2_3 : 3 ≤ T2 := by dsimp [T2]; linarith [hm2_z]
  have hD_odd : D % 2 = 1 := by
    obtain ⟨j, rfl⟩ := hodd; dsimp [D]; push_cast
    rw [show (2 * (j : ℤ) + 1) ^ 2 + 4 = 2 * (2 * (j : ℤ) ^ 2 + 2 * (j : ℤ) + 2) + 1 by ring]
    omega
  have hunit : T2 ^ 2 - D * W2 ^ 2 = 4 := by dsimp [T2, D, W2]; ring
  have hpell := pell_real_quad_eq (by omega) hsol
  have hnorm4 : (4 * (y : ℤ) ^ t) ^ 2 - D * (2 * (2 * (x : ℤ) + 1)) ^ 2 = 4 * N := by
    have hy_z : (y : ℤ) = (m : ℤ) ^ 2 + 5 := by dsimp [y]
    dsimp [D, N]; linear_combination 4 * hpell + (4 * (2 * (x : ℤ) + 1) ^ 2 + 12) * hy_z
  have hcong : D ∣ 4 * (y : ℤ) ^ t - 4 := by
    have hDy : (y : ℤ) - 1 = D := by dsimp [y, D]; push_cast; ring
    rw [← hDy]; exact four_mul_pow_sub_four_dvd (by omega)
  set mr : Fin 72 := ⟨m % 72, Nat.mod_lt m (by norm_num)⟩
  have hmr_odd : mr.val % 2 = 1 := by obtain ⟨j, rfl⟩ := hodd; dsimp [mr]; omega
  have hmr_9 : mr.val % 9 = 1 ∨ mr.val % 9 = 4 ∨ mr.val % 9 = 5 ∨ mr.val % 9 = 8 := by
    dsimp [mr]; omega
  have ⟨hs_eq, he_eq, hap_eq, han_eq, hm_eq⟩ := m_mod72_congr m hodd
  have ⟨hpow12, hinv_eps, hno_pos, hno_neg⟩ :=
    m2_add_five_mod18_decide mr hmr_odd hmr_9
  set s : ZMod 18 := (((m ^ 2 + 3) / 4 : ℕ) : ZMod 18)
  set eps : ZMod 18 × ZMod 18 := ((((m ^ 2 + 2 - m) / 2 : ℕ) : ZMod 18), (m : ZMod 18))
  have hpow12' : wPow18 s eps 12 = (1, 0) := by
    rw [hs_eq]; dsimp [eps]; rw [he_eq, hm_eq]; exact hpow12
  have hinv_eps' : wMul18 s eps (wConj18 eps) = (1, 0) := by
    rw [hs_eq]; dsimp [eps]; rw [he_eq, hm_eq]; exact hinv_eps
  have hinv_eps_l : wMul18 s (wConj18 eps) eps = (1, 0) := by
    have : wMul18 s (wConj18 eps) eps = wMul18 s eps (wConj18 eps) := by
      ext <;> dsimp [wMul18] <;> ring
    rw [this, hinv_eps']
  -- Invariant `P U V`: `(2 ∣ U - V)` and `∃ k < 12`, `toW18 U V * eps^k` or `toW18 U (-V) * eps^k` has `wU18 = 0`.
  let P : ℤ → ℤ → Prop := fun U V =>
    (2 : ℤ) ∣ U - V ∧
    ∃ k : Fin 12,
      wU18 (wMul18 s (toW18 U V) (wPow18 s eps k.val)) = 0 ∨
      wU18 (wMul18 s (toW18 U (-V)) (wPow18 s eps k.val)) = 0
  have hP_init : P (4 * (y : ℤ) ^ t) (2 * (2 * (x : ℤ) + 1)) := by
    refine ⟨⟨2 * (y : ℤ) ^ t - (2 * (x : ℤ) + 1), by ring⟩, ⟨0, by omega⟩, Or.inl ?_⟩
    rw [wPow18, wMul18_one_right]
    have hdiv : (4 * (y : ℤ) ^ t - 2 * (2 * (x : ℤ) + 1)) / 2 = 2 * (y : ℤ) ^ t - (2 * (x : ℤ) + 1) := by
      omega
    dsimp [wU18, toW18]; rw [hdiv]; push_cast
    have h3y : 3 ∣ y := by
      dsimp [y]
      have hsq : m ^ 2 % 3 = 1 := by
        have hm3 : m % 3 = 1 ∨ m % 3 = 2 := by omega
        rcases hm3 with h1 | h2
        · have : m = 3 * (m / 3) + 1 := by omega
          rw [this]; ring_nf; omega
        · have : m = 3 * (m / 3) + 2 := by omega
          rw [this]; ring_nf; omega
      omega
    have h18_dvd : (18 : ℤ) ∣ 4 * (y : ℤ) ^ t := by
      obtain ⟨q, hq⟩ := h3y
      have h9 : (9 : ℤ) ∣ (y : ℤ) ^ t := by
        have h9_y2 : (9 : ℤ) ∣ (y : ℤ) ^ 2 := ⟨(q : ℤ) ^ 2, by rw [hq]; push_cast; ring⟩
        exact dvd_trans h9_y2 (pow_dvd_pow (y : ℤ) ht)
      obtain ⟨r, hr⟩ := h9
      exact ⟨2 * r, by linear_combination 4 * hr⟩
    have h0 : ((4 * (y : ℤ) ^ t : ℤ) : ZMod 18) = 0 :=
      (ZMod.intCast_zmod_eq_zero_iff_dvd _ 18).mpr h18_dvd
    push_cast at h0
    linear_combination h0
  have hP_step : ∀ U V U' V' : ℤ,
      2 * U' = T2 * U - D * W2 * |V| → 2 * V' = T2 * |V| - W2 * U → P U V → P U' V' := by
    intro U V U' V' hU' hV' ⟨hUV, k, hk⟩
    have hUVa : (2 : ℤ) ∣ U - |V| := by
      rcases le_or_gt 0 V with hge | hlt
      · rwa [abs_of_nonneg hge]
      · rw [abs_of_neg hlt]; obtain ⟨a, ha⟩ := hUV; exact ⟨a + V, by linarith⟩
    have hstep_w : toW18 U' V' = wMul18 s (toW18 U |V|) (wConj18 eps) :=
      toW18_step_mul hodd hUVa hU' hV'
    have hU'V' : (2 : ℤ) ∣ U' - V' := by
      obtain ⟨a, ha⟩ := hUVa
      obtain ⟨j, hj⟩ := hodd
      have hm_z : (m : ℤ) = 2 * (j : ℤ) + 1 := by exact_mod_cast hj
      have hUVa_eq : U = 2 * a + |V| := by linarith
      dsimp [T2, D, W2] at hU' hV'
      refine ⟨a * (2 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 2) -
          |V| * (2 * (j : ℤ) ^ 3 + 3 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 1), ?_⟩
      have h4 : 2 * (U' - V') =
          4 * (a * (2 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 2) -
            |V| * (2 * (j : ℤ) ^ 3 + 3 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 1)) := by
        linear_combination hU' - hV' + ((m : ℤ) ^ 2 + 2 + (m : ℤ)) * hUVa_eq +
          (by rw [hm_z]; ring :
            ((m : ℤ) ^ 2 + 2 + (m : ℤ)) * (2 * a + |V|) -
            ((m : ℤ) ^ 2 + 4) * (m : ℤ) * |V| - ((m : ℤ) ^ 2 + 2) * |V| =
            4 * (a * (2 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 2) -
              |V| * (2 * (j : ℤ) ^ 3 + 3 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 1)))
      omega
    have hk_abs :
        wU18 (wMul18 s (toW18 U |V|) (wPow18 s eps k.val)) = 0 ∨
        wU18 (wMul18 s (toW18 U (-|V|)) (wPow18 s eps k.val)) = 0 := by
      rcases le_or_gt 0 V with hge | hlt
      · rwa [abs_of_nonneg hge]
      · rw [abs_of_neg hlt, neg_neg]; exact hk.symm
    refine ⟨hU'V', ?_⟩
    rcases hk_abs with hpos_k | hneg_k
    · refine ⟨⟨(k.val + 1) % 12, Nat.mod_lt _ (by norm_num)⟩, Or.inl ?_⟩
      have hpow_shift : wMul18 s (wConj18 eps) (wPow18 s eps ((k.val + 1) % 12)) = wPow18 s eps k.val := by
        by_cases hk11 : k.val = 11
        · rw [hk11, show (11 + 1) % 12 = 0 by decide, wPow18, wMul18_one_right]
          have h1 : wPow18 s eps 1 = eps := by
            rw [wPow18, wPow18]; ext <;> dsimp [wMul18] <;> ring
          have h12 : wPow18 s eps 12 = wMul18 s eps (wPow18 s eps 11) := by
            rw [show (12 : ℕ) = 1 + 11 by decide, wPow18_add, h1]
          calc wConj18 eps = wMul18 s (wConj18 eps) (1, 0) := (wMul18_one_right s _).symm
            _ = wMul18 s (wConj18 eps) (wMul18 s eps (wPow18 s eps 11)) := by rw [← hpow12', h12]
            _ = wMul18 s (wMul18 s (wConj18 eps) eps) (wPow18 s eps 11) := (wMul18_assoc s _ _ _).symm
            _ = wPow18 s eps 11 := by rw [hinv_eps_l]; ext <;> dsimp [wMul18] <;> ring
        · have hmod : (k.val + 1) % 12 = k.val + 1 := Nat.mod_eq_of_lt (by omega)
          rw [hmod, show k.val + 1 = 1 + k.val by omega, wPow18_add]
          have h1 : wPow18 s eps 1 = eps := by ext <;> dsimp [wPow18, wMul18] <;> ring
          rw [h1, ← wMul18_assoc, hinv_eps_l]
          ext <;> dsimp [wMul18] <;> ring
      rw [hstep_w, wMul18_assoc, hpow_shift]
      exact hpos_k
    · refine ⟨⟨(k.val + 11) % 12, Nat.mod_lt _ (by norm_num)⟩, Or.inr ?_⟩
      have hconj_step : toW18 U' (-V') = wMul18 s (toW18 U (-|V|)) eps := by
        rw [toW18_neg_snd hU'V', hstep_w, wConj18_mul, ← toW18_neg_snd hUVa]
        have hcc : wConj18 (wConj18 eps) = eps := by ext <;> dsimp [wConj18] <;> ring
        rw [hcc]
      have hpow_shift : wMul18 s eps (wPow18 s eps ((k.val + 11) % 12)) = wPow18 s eps k.val := by
        by_cases hk0 : k.val = 0
        · rw [hk0, show (0 + 11) % 12 = 11 by decide, wPow18]
          have h1 : wPow18 s eps 1 = eps := by
            rw [wPow18, wPow18]; ext <;> dsimp [wMul18] <;> ring
          have h12 : wMul18 s eps (wPow18 s eps 11) = wPow18 s eps 12 := by
            rw [show (12 : ℕ) = 1 + 11 by decide, wPow18_add, h1]
          rw [h12, hpow12']
        · have hmod : (k.val + 11) % 12 = k.val - 1 := by omega
          rw [hmod]
          have h1 : wPow18 s eps 1 = eps := by
            rw [wPow18, wPow18]; ext <;> dsimp [wMul18] <;> ring
          calc wMul18 s eps (wPow18 s eps (k.val - 1))
              = wMul18 s (wPow18 s eps 1) (wPow18 s eps (k.val - 1)) := by rw [h1]
            _ = wPow18 s eps (1 + (k.val - 1)) := (wPow18_add s eps 1 (k.val - 1)).symm
            _ = wPow18 s eps k.val := by rw [show 1 + (k.val - 1) = k.val by omega]
      rw [hconj_step, wMul18_assoc, hpow_shift]
      exact hneg_k
  obtain ⟨U₀, V₀, hU₀_pos, hnorm₀, hnag, hcong₀, hP₀⟩ :=
    ok_nagell_dual_number_descent (by omega) hD_odd hN1
      hT2_3 (by dsimp [W2]; omega) hunit P hP_step
      (by positivity) hnorm4 (Or.inl hcong) hP_init
  have hpm : D ∣ U₀ - 4 ∨ D ∣ U₀ + 4 := by
    rcases hcong₀ with h | ⟨q, hq⟩
    · exact Or.inl h
    · right; refine ⟨q + 2, ?_⟩; dsimp [T2, D] at hq ⊢; linarith
  have hU₀_lt : U₀ < 2 * D - 4 := by
    set k : ℤ := (m : ℤ) - 5
    have hk : 0 ≤ k := by omega
    have hdiff : (2 * D - 4) ^ 2 - N * (T2 + 2) =
        k ^ 4 + 20 * k ^ 3 + 138 * k ^ 2 + 380 * k + 277 := by
      dsimp [k, D, N, T2]; ring
    have hpos : 0 < k ^ 4 + 20 * k ^ 3 + 138 * k ^ 2 + 380 * k + 277 := by positivity
    exact sq_lt_of_pos hU₀_pos.le (by omega) (by linarith)
  have hU₀V₀ : U₀ = (m : ℤ) ^ 2 + 8 ∧ (V₀ = (m : ℤ) ∨ V₀ = -(m : ℤ)) := by
    rcases hpm with ⟨q, hq⟩ | ⟨q, hq⟩
    · have hq01 : q = 0 ∨ q = 1 := by
        by_cases hq2 : 2 ≤ q
        · have : D * 2 ≤ D * q := mul_le_mul_of_nonneg_left hq2 (by omega : 0 ≤ D); omega
        · by_cases hqn : q ≤ -1
          · have := mul_le_mul_of_nonneg_left hqn (by omega : 0 ≤ D); omega
          · omega
      rcases hq01 with rfl | rfl
      · have hU4 : U₀ = 4 := by omega
        rw [hU4] at hnorm₀
        have hV_neg : D * V₀ ^ 2 = -12 * D := by dsimp [D, N] at hnorm₀ ⊢; linarith
        have hV_nn : 0 ≤ D * V₀ ^ 2 := mul_nonneg (by dsimp [D]; omega) (sq_nonneg V₀)
        omega
      · have hUD4 : U₀ = (m : ℤ) ^ 2 + 8 := by dsimp [D] at hq ⊢; linarith
        rw [hUD4] at hnorm₀
        have hV_eq : D * V₀ ^ 2 = D * (m : ℤ) ^ 2 := by dsimp [D, N] at hnorm₀ ⊢; linear_combination -hnorm₀
        have hVsq : V₀ ^ 2 = (m : ℤ) ^ 2 := mul_left_cancel₀ (by dsimp [D]; omega) hV_eq
        have hVm : V₀ = (m : ℤ) ∨ V₀ = -(m : ℤ) := by
          have : (V₀ - (m : ℤ)) * (V₀ + (m : ℤ)) = 0 := by linear_combination hVsq
          rcases mul_eq_zero.mp this with h1 | h2 <;> [left; right] <;> linarith
        exact ⟨hUD4, hVm⟩
    · exfalso
      have hq1 : q = 1 := by
        by_cases hq2 : 2 ≤ q
        · have : D * 2 ≤ D * q := mul_le_mul_of_nonneg_left hq2 (by omega : 0 ≤ D); omega
        · by_cases hq0 : q ≤ 0
          · have := mul_le_mul_of_nonneg_left hq0 (by omega : 0 ≤ D); omega
          · omega
      have hUDm4 : U₀ = (m : ℤ) ^ 2 := by rw [hq1] at hq; dsimp [D] at hq; linarith
      rw [hUDm4] at hnorm₀
      have hV_eq : D * V₀ ^ 2 = D * ((m : ℤ) ^ 2 - 16) := by dsimp [D, N] at hnorm₀ ⊢; linear_combination -hnorm₀
      have hVsq : V₀ ^ 2 = (m : ℤ) ^ 2 - 16 := mul_left_cancel₀ (by dsimp [D]; omega) hV_eq
      set Va : ℤ := |V₀|
      have hfac : ((m : ℤ) - Va) * ((m : ℤ) + Va) = 16 := by
        have : Va ^ 2 = (m : ℤ) ^ 2 - 16 := by dsimp [Va]; rw [sq_abs]; exact hVsq
        linear_combination -this
      have hsum : 7 ≤ (m : ℤ) + Va := by have := abs_nonneg V₀; omega
      by_cases hle0 : (m : ℤ) - Va ≤ 0
      · have := mul_nonpos_of_nonpos_of_nonneg hle0 (by omega : 0 ≤ (m : ℤ) + Va); omega
      · by_cases hge3 : 3 ≤ (m : ℤ) - Va
        · have := mul_le_mul_of_nonneg_right hge3 (by omega : 0 ≤ (m : ℤ) + Va); linarith
        · have h12 : (m : ℤ) - Va = 1 ∨ (m : ℤ) - Va = 2 := by omega
          rcases h12 with h1 | h2
          · rw [h1, one_mul] at hfac; omega
          · rw [h2] at hfac; omega
  obtain ⟨hU₀_eq, hV₀_eq⟩ := hU₀V₀
  obtain ⟨_, k, hk⟩ := hP₀
  have htoW_pos : toW18 ((m : ℤ) ^ 2 + 8) (m : ℤ) =
      ((((mr.val ^ 2 + 8 - mr.val) / 2 : ℕ) : ZMod 18), (mr.val : ZMod 18)) := by
    have hle : m ≤ m ^ 2 + 8 := by rw [sq]; have := Nat.le_mul_self m; omega
    have hdiv : (((m : ℤ) ^ 2 + 8 - (m : ℤ)) / 2) = (((m ^ 2 + 8 - m) / 2 : ℕ) : ℤ) := by
      have hsub : (m : ℤ) ^ 2 + 8 - (m : ℤ) = ((m ^ 2 + 8 - m : ℕ) : ℤ) := by
        zify [hle]
      rw [hsub]; exact_mod_cast (rfl : ((m ^ 2 + 8 - m) / 2 : ℕ) = (m ^ 2 + 8 - m) / 2)
    ext <;> dsimp [toW18]
    · rw [hdiv]; push_cast; exact hap_eq
    · exact hm_eq
  have htoW_neg : toW18 ((m : ℤ) ^ 2 + 8) (-(m : ℤ)) =
      ((((mr.val ^ 2 + 8 + mr.val) / 2 : ℕ) : ZMod 18), -(mr.val : ZMod 18)) := by
    have hdiv : (((m : ℤ) ^ 2 + 8 - (-(m : ℤ))) / 2) = (((m ^ 2 + 8 + m) / 2 : ℕ) : ℤ) := by
      have hadd : (m : ℤ) ^ 2 + 8 - (-(m : ℤ)) = ((m ^ 2 + 8 + m : ℕ) : ℤ) := by push_cast; ring
      rw [hadd]; exact_mod_cast (rfl : ((m ^ 2 + 8 + m) / 2 : ℕ) = (m ^ 2 + 8 + m) / 2)
    ext <;> dsimp [toW18]
    · rw [hdiv]; push_cast; exact han_eq
    · push_cast; rw [hm_eq]
  rw [hU₀_eq] at hk
  have hne_pos : wU18 (wMul18 s (toW18 ((m : ℤ) ^ 2 + 8) (m : ℤ)) (wPow18 s eps k.val)) ≠ 0 := by
    rw [htoW_pos, hs_eq]; dsimp [eps]; rw [he_eq, hm_eq]; exact hno_pos k
  have hne_neg : wU18 (wMul18 s (toW18 ((m : ℤ) ^ 2 + 8) (-(m : ℤ))) (wPow18 s eps k.val)) ≠ 0 := by
    rw [htoW_neg, hs_eq]; dsimp [eps]; rw [he_eq, hm_eq]; exact hno_neg k
  rcases hV₀_eq with rfl | rfl
  · rcases hk with h1 | h2
    · exact hne_pos h1
    · exact hne_neg h2
  · rw [neg_neg] at hk
    rcases hk with h1 | h2
    · exact hne_neg h1
    · exact hne_pos h2

#print axioms ok_nagell_dual_number_descent
#print axioms h2_ok_cubic_small_unit_impossible
#print axioms h2_m2_sub_three_impossible
#print axioms h2_m2_add_five_mod9_impossible

end GoormaghtighH2OKCubic
