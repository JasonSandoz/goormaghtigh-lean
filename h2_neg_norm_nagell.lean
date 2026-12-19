import Mathlib.Data.Int.Basic
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Positivity
import h2_real_quad_theory1

/-!
# Goormaghtigh H2 (`n = 2t ≥ 4`) — Theorems T1-12 & T1-13: Quadratic & Sextic Negative-Norm Nagell Kills

Zero `sorry`, zero `nlinarith`, standard axioms only.

Main theorems:
  1. `neg_norm_nagell_descent` & `h2_neg_norm_small_unit_impossible` (**Theorem T1-12 — Quadratic `ℤ[√D]` Norm `-1` Kill**):
       For EVERY `y ≥ 21` and `t ≥ 1`, if `T1^2 - (y - 1) * W1^2 = -1` has `4 ≤ T1`, `5 * T1 ≤ y - 1`,
       and `1 ≤ W1`, then `x^2 + x + 1 ≠ repunit y (2 * t)` — ZERO exceptions!
       Since `T = 2 * T1^2 + 1`, this kills norm-`-1` bases up to `T ≤ (2/25) * D^2`.
  2. `ok_neg_norm_nagell_descent` & `h2_ok_sextic_neg_norm_impossible` (**Theorem T1-13 — Sextic `𝒪_K` Norm `-4` Kill**):
       For EVERY even `y ≥ 33` and `t ≥ 1`, if `T1^2 - (y - 1) * W1^2 = -4` has `4 ≤ T1`,
       `8 * T1 ≤ y - 1`, and `2 ≤ W1`, then `x^2 + x + 1 ≠ repunit y (2 * t)` — ZERO exceptions!
       When `W1` is odd, the `ℤ[√D]` norm-`+1` unit is `ε_K^6` with `T ≈ T1^6 / 2`,
       shattering the unconditional small-unit wall up to `T ≲ D^6 / (2 * 8^6)`.
-/

namespace GoormaghtighH2NegNorm

open GoormaghtighH2RealQuad

private theorem sq_lt_of_pos_local {a b : ℤ} (ha : 0 ≤ a) (hb : 0 ≤ b) (h : a ^ 2 < b ^ 2) :
    a < b := by
  by_contra hge
  have hle : b ≤ a := by omega
  have hsq : b ^ 2 ≤ a ^ 2 := by
    rw [sq, sq]; exact mul_le_mul hle hle hb ha
  omega

private theorem parity_same_of_odd_D_local {D a b c : ℤ} (hD : D % 2 = 1)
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

/-! ## 1. Theorem T1-12: Quadratic `ℤ[√D]` Norm-`-1` Symmetric Nagell Descent -/

/-- Symmetric `±N` Nagell descent in `ℤ[√D]` using a norm-`-1` unit `T1^2 - D * W1^2 = -1`. -/
theorem neg_norm_nagell_descent {D N T1 W1 : ℤ} (hD : 5 ≤ D) (hN : 1 ≤ N)
    (hD_not_dvd : ¬ D ∣ N) (hT1 : 4 ≤ T1) (hW1 : 1 ≤ W1)
    (hunit : T1 ^ 2 - D * W1 ^ 2 = -1)
    {u v : ℤ} {s : Bool} (hu : 0 < u)
    (hnorm : u ^ 2 - D * v ^ 2 = if s then N else -N)
    (hcong : if s then (D ∣ u - 2 ∨ D ∣ u + 2) else (D ∣ u - 2 * T1 ∨ D ∣ u + 2 * T1)) :
    ∃ (u₀ v₀ : ℤ) (s₀ : Bool), 0 < u₀ ∧
      u₀ ^ 2 - D * v₀ ^ 2 = (if s₀ then N else -N) ∧
      2 * T1 * u₀ ^ 2 ≤ N * (T1 ^ 2 + 1) ∧
      (if s₀ then (D ∣ u₀ - 2 ∨ D ∣ u₀ + 2) else (D ∣ u₀ - 2 * T1 ∨ D ∣ u₀ + 2 * T1)) := by
  suffices h : ∀ n : ℕ, ∀ (u v : ℤ) (s : Bool), u.toNat = n → 0 < u →
      u ^ 2 - D * v ^ 2 = (if s then N else -N) →
      (if s then (D ∣ u - 2 ∨ D ∣ u + 2) else (D ∣ u - 2 * T1 ∨ D ∣ u + 2 * T1)) →
      ∃ (u₀ v₀ : ℤ) (s₀ : Bool), 0 < u₀ ∧
        u₀ ^ 2 - D * v₀ ^ 2 = (if s₀ then N else -N) ∧
        2 * T1 * u₀ ^ 2 ≤ N * (T1 ^ 2 + 1) ∧
        (if s₀ then (D ∣ u₀ - 2 ∨ D ∣ u₀ + 2) else (D ∣ u₀ - 2 * T1 ∨ D ∣ u₀ + 2 * T1)) from
    h u.toNat u v s rfl hu hnorm hcong
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro u v s hn hu hnorm hcong
    by_cases hbound : 2 * T1 * u ^ 2 ≤ N * (T1 ^ 2 + 1)
    · exact ⟨u, v, s, hu, hnorm, hbound, hcong⟩
    · have hgt : N * (T1 ^ 2 + 1) < 2 * T1 * u ^ 2 := by omega
      set va : ℤ := |v|
      have hva_nn : 0 ≤ va := abs_nonneg v
      have hnorm_va : u ^ 2 - D * va ^ 2 = if s then N else -N := by
        dsimp only [va]; rw [sq_abs]; exact hnorm
      set u1 : ℤ := T1 * u - D * W1 * va
      set v' : ℤ := T1 * va - W1 * u
      set u' : ℤ := |u1|
      have hnorm' : u' ^ 2 - D * v' ^ 2 = if !s then N else -N := by
        have h1 : u1 ^ 2 - D * v' ^ 2 = -(u ^ 2 - D * va ^ 2) := by
          dsimp only [u1, v']; linear_combination (u ^ 2 - D * va ^ 2) * hunit
        dsimp only [u']; rw [sq_abs, h1, hnorm_va]
        cases s <;> simp
      have hu'_pos : 0 < u' := by
        have hu1_ne : u1 ≠ 0 := by
          intro h0
          have hu'0 : u' = 0 := by dsimp [u']; rw [h0, abs_zero]
          rw [hu'0] at hnorm'
          cases s
          · simp at hnorm'
            have : 0 ≤ D * v' ^ 2 := mul_nonneg (by omega) (sq_nonneg v')
            omega
          · simp at hnorm'
            exact hD_not_dvd ⟨v' ^ 2, by linarith⟩
        exact abs_pos.mpr hu1_ne
      have hu'_lt : u' < u := by
        have hDW_nn : 0 ≤ D * W1 * va := mul_nonneg (mul_nonneg (by omega) (by omega)) hva_nn
        have hL_nn : 0 ≤ (T1 - 1) * u := mul_nonneg (by omega) hu.le
        have hR_nn : 0 ≤ (T1 + 1) * u := mul_nonneg (by omega) hu.le
        have hDW_sq : (D * W1 * va) ^ 2 = (T1 ^ 2 + 1) * (u ^ 2 - (if s then N else -N)) := by
          linear_combination -(T1 ^ 2 + 1) * hnorm_va - D * va ^ 2 * hunit
        have hlow : (T1 - 1) * u < D * W1 * va := by
          have hsq : ((T1 - 1) * u) ^ 2 < (D * W1 * va) ^ 2 := by
            rw [hDW_sq]
            cases s
            · simp
              have h1 : 0 < 2 * T1 * u ^ 2 := mul_pos (by omega) (sq_pos_of_pos hu)
              have h2 : 0 < N * (T1 ^ 2 + 1) := mul_pos hN (by positivity)
              have hid : (T1 ^ 2 + 1) * (u ^ 2 - -N) - ((T1 - 1) * u) ^ 2 =
                  2 * T1 * u ^ 2 + N * (T1 ^ 2 + 1) := by ring
              linarith
            · simp
              have hid : (T1 ^ 2 + 1) * (u ^ 2 - N) - ((T1 - 1) * u) ^ 2 =
                  2 * T1 * u ^ 2 - N * (T1 ^ 2 + 1) := by ring
              linarith
          exact sq_lt_of_pos_local hL_nn hDW_nn hsq
        have hhigh : D * W1 * va < (T1 + 1) * u := by
          have hsq : (D * W1 * va) ^ 2 < ((T1 + 1) * u) ^ 2 := by
            rw [hDW_sq]
            cases s
            · simp
              have hid : ((T1 + 1) * u) ^ 2 - (T1 ^ 2 + 1) * (u ^ 2 - -N) =
                  2 * T1 * u ^ 2 - N * (T1 ^ 2 + 1) := by ring
              linarith
            · simp
              have h1 : 0 < 2 * T1 * u ^ 2 := mul_pos (by omega) (sq_pos_of_pos hu)
              have h2 : 0 < N * (T1 ^ 2 + 1) := mul_pos hN (by positivity)
              have hid : ((T1 + 1) * u) ^ 2 - (T1 ^ 2 + 1) * (u ^ 2 - N) =
                  2 * T1 * u ^ 2 + N * (T1 ^ 2 + 1) := by ring
              linarith
          exact sq_lt_of_pos_local hDW_nn hR_nn hsq
        dsimp only [u', u1]
        rw [abs_lt]
        constructor <;> linarith
      have hcong' : if !s then (D ∣ u' - 2 ∨ D ∣ u' + 2)
          else (D ∣ u' - 2 * T1 ∨ D ∣ u' + 2 * T1) := by
        have hu'_eq : u' = u1 ∨ u' = -u1 := abs_choice u1
        cases s
        · simp only [Bool.not_false, ite_true, ite_false] at hcong ⊢
          rcases hu'_eq with heq | heq <;> rcases hcong with ⟨q, hq⟩ | ⟨q, hq⟩
          · right; refine ⟨T1 * q + 2 * W1 ^ 2 - W1 * va, ?_⟩
            rw [heq]; dsimp only [u1]; linear_combination T1 * hq + 2 * hunit
          · left; refine ⟨T1 * q - 2 * W1 ^ 2 - W1 * va, ?_⟩
            rw [heq]; dsimp only [u1]; linear_combination T1 * hq - 2 * hunit
          · left; refine ⟨-(T1 * q + 2 * W1 ^ 2 - W1 * va), ?_⟩
            rw [heq]; dsimp only [u1]; linear_combination -T1 * hq - 2 * hunit
          · right; refine ⟨-(T1 * q - 2 * W1 ^ 2 - W1 * va), ?_⟩
            rw [heq]; dsimp only [u1]; linear_combination -T1 * hq + 2 * hunit
        · simp only [Bool.not_true, ite_true, ite_false] at hcong ⊢
          rcases hu'_eq with heq | heq <;> rcases hcong with ⟨q, hq⟩ | ⟨q, hq⟩
          · left; refine ⟨T1 * q - W1 * va, ?_⟩
            rw [heq]; dsimp only [u1]; linear_combination T1 * hq
          · right; refine ⟨T1 * q - W1 * va, ?_⟩
            rw [heq]; dsimp only [u1]; linear_combination T1 * hq
          · right; refine ⟨-(T1 * q - W1 * va), ?_⟩
            rw [heq]; dsimp only [u1]; linear_combination -T1 * hq
          · left; refine ⟨-(T1 * q - W1 * va), ?_⟩
            rw [heq]; dsimp only [u1]; linear_combination -T1 * hq
      exact ih u'.toNat (by omega) u' v' (!s) rfl hu'_pos hnorm' hcong'

private theorem sq_eq_four_sq_add_three_impossible {v W1 : ℤ} (hW1 : 1 ≤ W1)
    (h : v ^ 2 = 4 * W1 ^ 2 + 3) : False := by
  set va : ℤ := |v|
  have hfac : (va - 2 * W1) * (va + 2 * W1) = 3 := by
    have : va ^ 2 = 4 * W1 ^ 2 + 3 := by dsimp [va]; rw [sq_abs]; exact h
    linear_combination this
  have hva_nn : 0 ≤ va := abs_nonneg v
  have hsum : 2 ≤ va + 2 * W1 := by omega
  by_cases hle0 : va - 2 * W1 ≤ 0
  · have := mul_nonpos_of_nonpos_of_nonneg hle0 (by omega : 0 ≤ va + 2 * W1); omega
  · by_cases hge2 : 2 ≤ va - 2 * W1
    · have := mul_le_mul_of_nonneg_right hge2 (by omega : 0 ≤ va + 2 * W1); linarith
    · have h1 : va - 2 * W1 = 1 := by omega
      rw [h1, one_mul] at hfac; omega

/-- **Theorem T1-12 (Quadratic `ℤ[√D]` Norm-`-1` Kill — Zero Exceptions)**:
    For EVERY `y ≥ 21` and `t ≥ 1`, if `T1^2 - (y - 1) * W1^2 = -1` admits a solution
    with `4 ≤ T1`, `5 * T1 ≤ y - 1`, and `1 ≤ W1`, then `x^2 + x + 1 ≠ repunit y (2 * t)`. -/
theorem h2_neg_norm_small_unit_impossible {x y t : ℕ} {T1 W1 : ℤ}
    (hy : 21 ≤ y) (hT1 : 4 ≤ T1) (hT1_small : 5 * T1 ≤ (y : ℤ) - 1) (hW1 : 1 ≤ W1)
    (hunit : T1 ^ 2 - ((y : ℤ) - 1) * W1 ^ 2 = -1)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : False := by
  set D : ℤ := (y : ℤ) - 1
  set N : ℤ := 3 * (y : ℤ) + 1
  have hD20 : 20 ≤ D := by omega
  have hN_eq : N = 3 * D + 4 := by dsimp [N, D]; ring
  have hD_not_dvd : ¬ D ∣ N := by
    rintro ⟨q, hq⟩
    have h4 : D ∣ 4 := ⟨q - 3, by linarith⟩
    have := Int.le_of_dvd (by norm_num) h4
    omega
  have hpell := pell_real_quad_eq (by omega) hsol
  have hcong : D ∣ 2 * (y : ℤ) ^ t - 2 := by
    have h1 : D ∣ (y : ℤ) ^ t - 1 := by
      dsimp [D]; simpa [one_pow] using sub_dvd_pow_sub_pow (y : ℤ) 1 t
    obtain ⟨q, hq⟩ := h1
    exact ⟨2 * q, by linear_combination 2 * hq⟩
  obtain ⟨u₀, v₀, s₀, hu₀_pos, hnorm₀, hnag, hcong₀⟩ :=
    neg_norm_nagell_descent (by omega) (by dsimp [N]; omega) hD_not_dvd hT1 hW1 hunit
      (u := 2 * (y : ℤ) ^ t) (v := 2 * (x : ℤ) + 1) (s := true)
      (by positivity) (by simpa using hpell) (by simpa using Or.inl hcong)
  -- Polynomial margin: `2 * T1 * (D - 2 * T1)^2 > (3 * D + 4) * (T1^2 + 1)`
  have hu₀_lt : u₀ < D - 2 * T1 := by
    set a : ℤ := T1 - 4
    set b : ℤ := D - 5 * T1
    have ha : 0 ≤ a := by omega
    have hb : 0 ≤ b := by omega
    have hdiff : 2 * T1 * (D - 2 * T1) ^ 2 - (3 * D + 4) * (T1 ^ 2 + 1) =
        3 * a ^ 3 + 9 * a ^ 2 * b + 32 * a ^ 2 + 2 * a * b ^ 2 + 72 * a * b +
        97 * a + 8 * b ^ 2 + 141 * b + 64 := by
      dsimp [a, b]; ring
    have hpos : 0 < 3 * a ^ 3 + 9 * a ^ 2 * b + 32 * a ^ 2 + 2 * a * b ^ 2 + 72 * a * b +
        97 * a + 8 * b ^ 2 + 141 * b + 64 := by positivity
    rw [hN_eq] at hnag
    have hsq : u₀ ^ 2 < (D - 2 * T1) ^ 2 := by
      have : 2 * T1 * u₀ ^ 2 < 2 * T1 * (D - 2 * T1) ^ 2 := by linarith
      exact lt_of_mul_lt_mul_left this (by omega)
    exact sq_lt_of_pos_local hu₀_pos.le (by omega) hsq
  cases s₀
  · simp only [Bool.false_eq_true, ↓reduceIte] at hnorm₀ hcong₀
    rcases hcong₀ with ⟨q, hq⟩ | ⟨q, hq⟩
    · have hq0 : q = 0 := by
        by_cases hq1 : 1 ≤ q
        · have : D * 1 ≤ D * q := mul_le_mul_of_nonneg_left hq1 (by omega : 0 ≤ D); omega
        · by_cases hqn : q ≤ -1
          · have := mul_le_mul_of_nonneg_left hqn (by omega : 0 ≤ D); omega
          · omega
      have hu2T : u₀ = 2 * T1 := by rw [hq0] at hq; omega
      rw [hu2T, hN_eq] at hnorm₀
      have hv_eq : D * v₀ ^ 2 = D * (4 * W1 ^ 2 + 3) := by
        linear_combination -hnorm₀ + 4 * hunit
      exact sq_eq_four_sq_add_three_impossible hW1 (mul_left_cancel₀ (by omega : D ≠ 0) hv_eq)
    · have hq_impossible : False := by
        by_cases hq1 : 1 ≤ q
        · have : D * 1 ≤ D * q := mul_le_mul_of_nonneg_left hq1 (by omega : 0 ≤ D); omega
        · have hq0 : q ≤ 0 := by omega
          have := mul_le_mul_of_nonneg_left hq0 (by omega : 0 ≤ D); omega
      exact hq_impossible
  · simp only [↓reduceIte] at hnorm₀ hcong₀
    rcases hcong₀ with ⟨q, hq⟩ | ⟨q, hq⟩
    · have hq0 : q = 0 := by
        by_cases hq1 : 1 ≤ q
        · have : D * 1 ≤ D * q := mul_le_mul_of_nonneg_left hq1 (by omega : 0 ≤ D); omega
        · by_cases hqn : q ≤ -1
          · have := mul_le_mul_of_nonneg_left hqn (by omega : 0 ≤ D); omega
          · omega
      have hu2 : u₀ = 2 := by rw [hq0] at hq; omega
      rw [hu2, hN_eq] at hnorm₀
      have hv_neg : D * v₀ ^ 2 = -3 * D := by linarith
      have hv_nn : 0 ≤ D * v₀ ^ 2 := mul_nonneg (by omega) (sq_nonneg v₀)
      omega
    · have hq_impossible : False := by
        by_cases hq1 : 1 ≤ q
        · have : D * 1 ≤ D * q := mul_le_mul_of_nonneg_left hq1 (by omega : 0 ≤ D); omega
        · have hq0 : q ≤ 0 := by omega
          have := mul_le_mul_of_nonneg_left hq0 (by omega : 0 ≤ D); omega
      exact hq_impossible

/-! ## 2. Theorem T1-13: Sextic `𝒪_K` Norm-`-4` Symmetric Nagell Descent -/

/-- Symmetric `±4N` Nagell descent in `𝒪_K` using a norm-`-4` unit `T1^2 - D * W1^2 = -4`. -/
theorem ok_neg_norm_nagell_descent {D N T1 W1 : ℤ} (hD : 5 ≤ D) (hD_odd : D % 2 = 1)
    (hN : 1 ≤ N) (hD_not_dvd : ¬ D ∣ 4 * N) (hT1 : 4 ≤ T1) (hW1 : 1 ≤ W1)
    (hunit : T1 ^ 2 - D * W1 ^ 2 = -4)
    {U V : ℤ} {s : Bool} (hU : 0 < U)
    (hnorm : U ^ 2 - D * V ^ 2 = if s then 4 * N else -(4 * N))
    (hcong : if s then (D ∣ U - 4 ∨ D ∣ U + 4) else (D ∣ U - 2 * T1 ∨ D ∣ U + 2 * T1)) :
    ∃ (U₀ V₀ : ℤ) (s₀ : Bool), 0 < U₀ ∧
      U₀ ^ 2 - D * V₀ ^ 2 = (if s₀ then 4 * N else -(4 * N)) ∧
      T1 * U₀ ^ 2 ≤ N * (T1 ^ 2 + 4) ∧
      (if s₀ then (D ∣ U₀ - 4 ∨ D ∣ U₀ + 4) else (D ∣ U₀ - 2 * T1 ∨ D ∣ U₀ + 2 * T1)) := by
  have hT1W1 : (2 : ℤ) ∣ T1 - W1 := parity_same_of_odd_D_local (c := -1) hD_odd (by linarith)
  have hcopD2 : IsCoprime D 2 := ⟨1, -(D / 2), by omega⟩
  suffices h : ∀ n : ℕ, ∀ (U V : ℤ) (s : Bool), U.toNat = n → 0 < U →
      U ^ 2 - D * V ^ 2 = (if s then 4 * N else -(4 * N)) →
      (if s then (D ∣ U - 4 ∨ D ∣ U + 4) else (D ∣ U - 2 * T1 ∨ D ∣ U + 2 * T1)) →
      ∃ (U₀ V₀ : ℤ) (s₀ : Bool), 0 < U₀ ∧
        U₀ ^ 2 - D * V₀ ^ 2 = (if s₀ then 4 * N else -(4 * N)) ∧
        T1 * U₀ ^ 2 ≤ N * (T1 ^ 2 + 4) ∧
        (if s₀ then (D ∣ U₀ - 4 ∨ D ∣ U₀ + 4) else (D ∣ U₀ - 2 * T1 ∨ D ∣ U₀ + 2 * T1)) from
    h U.toNat U V s rfl hU hnorm hcong
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro U V s hn hU hnorm hcong
    by_cases hbound : T1 * U ^ 2 ≤ N * (T1 ^ 2 + 4)
    · exact ⟨U, V, s, hU, hnorm, hbound, hcong⟩
    · have hgt : N * (T1 ^ 2 + 4) < T1 * U ^ 2 := by omega
      set Va : ℤ := |V|
      have hVa_nn : 0 ≤ Va := abs_nonneg V
      have hnorm_Va : U ^ 2 - D * Va ^ 2 = if s then 4 * N else -(4 * N) := by
        dsimp only [Va]; rw [sq_abs]; exact hnorm
      have hUVa : (2 : ℤ) ∣ U - Va := by
        cases s
        · simp only [Bool.false_eq_true, ↓reduceIte] at hnorm_Va
          exact parity_same_of_odd_D_local (c := -N) hD_odd (by linarith)
        · simp only [↓reduceIte] at hnorm_Va
          exact parity_same_of_odd_D_local (c := N) hD_odd hnorm_Va
      have h2U1 : (2 : ℤ) ∣ T1 * U - D * W1 * Va := by
        obtain ⟨a, ha⟩ := hT1W1
        obtain ⟨b, hb⟩ := hUVa
        refine ⟨a * U + W1 * b - (D / 2) * W1 * Va, ?_⟩
        have hD_eq : D = 2 * (D / 2) + 1 := by omega
        linear_combination U * ha + W1 * hb - W1 * Va * hD_eq
      have h2V' : (2 : ℤ) ∣ T1 * Va - W1 * U := by
        obtain ⟨a, ha⟩ := hT1W1
        obtain ⟨b, hb⟩ := hUVa
        refine ⟨a * Va - W1 * b, ?_⟩
        linear_combination Va * ha - W1 * hb
      obtain ⟨U1, hU1_eq⟩ := h2U1
      obtain ⟨V', hV'_eq⟩ := h2V'
      have h2U1_eq : 2 * U1 = T1 * U - D * W1 * Va := hU1_eq.symm
      have h2V'_eq : 2 * V' = T1 * Va - W1 * U := hV'_eq.symm
      set U' : ℤ := |U1|
      have hnorm' : U' ^ 2 - D * V' ^ 2 = if !s then 4 * N else -(4 * N) := by
        have h4 : 4 * (U1 ^ 2 - D * V' ^ 2) = -(4 * (U ^ 2 - D * Va ^ 2)) := by
          linear_combination
            (2 * U1 + T1 * U - D * W1 * Va) * h2U1_eq -
            D * (2 * V' + T1 * Va - W1 * U) * h2V'_eq +
            (U ^ 2 - D * Va ^ 2) * hunit
        have h1 : U1 ^ 2 - D * V' ^ 2 = -(U ^ 2 - D * Va ^ 2) := by omega
        dsimp only [U']; rw [sq_abs, h1, hnorm_Va]
        cases s <;> simp
      have hU'_pos : 0 < U' := by
        have hU1_ne : U1 ≠ 0 := by
          intro h0
          have hU'0 : U' = 0 := by dsimp [U']; rw [h0, abs_zero]
          rw [hU'0] at hnorm'
          cases s
          · simp at hnorm'
            have : 0 ≤ D * V' ^ 2 := mul_nonneg (by omega) (sq_nonneg V')
            omega
          · simp at hnorm'
            exact hD_not_dvd ⟨V' ^ 2, by linarith⟩
        exact abs_pos.mpr hU1_ne
      have hU'_lt : U' < U := by
        have hDW_nn : 0 ≤ D * W1 * Va := mul_nonneg (mul_nonneg (by omega) (by omega)) hVa_nn
        have hL_nn : 0 ≤ (T1 - 2) * U := mul_nonneg (by omega) hU.le
        have hR_nn : 0 ≤ (T1 + 2) * U := mul_nonneg (by omega) hU.le
        have hDW_sq : (D * W1 * Va) ^ 2 =
            (T1 ^ 2 + 4) * (U ^ 2 - (if s then 4 * N else -(4 * N))) := by
          linear_combination -(T1 ^ 2 + 4) * hnorm_Va - D * Va ^ 2 * hunit
        have hlow : (T1 - 2) * U < D * W1 * Va := by
          have hsq : ((T1 - 2) * U) ^ 2 < (D * W1 * Va) ^ 2 := by
            rw [hDW_sq]
            cases s
            · simp
              have h1 : 0 < 4 * T1 * U ^ 2 := mul_pos (by omega) (sq_pos_of_pos hU)
              have h2 : 0 < 4 * N * (T1 ^ 2 + 4) := mul_pos (by omega) (by positivity)
              have hid : (T1 ^ 2 + 4) * (U ^ 2 - -(4 * N)) - ((T1 - 2) * U) ^ 2 =
                  4 * T1 * U ^ 2 + 4 * N * (T1 ^ 2 + 4) := by ring
              linarith
            · simp
              have hid : (T1 ^ 2 + 4) * (U ^ 2 - 4 * N) - ((T1 - 2) * U) ^ 2 =
                  4 * (T1 * U ^ 2 - N * (T1 ^ 2 + 4)) := by ring
              linarith
          exact sq_lt_of_pos_local hL_nn hDW_nn hsq
        have hhigh : D * W1 * Va < (T1 + 2) * U := by
          have hsq : (D * W1 * Va) ^ 2 < ((T1 + 2) * U) ^ 2 := by
            rw [hDW_sq]
            cases s
            · simp
              have hid : ((T1 + 2) * U) ^ 2 - (T1 ^ 2 + 4) * (U ^ 2 - -(4 * N)) =
                  4 * (T1 * U ^ 2 - N * (T1 ^ 2 + 4)) := by ring
              linarith
            · simp
              have h1 : 0 < 4 * T1 * U ^ 2 := mul_pos (by omega) (sq_pos_of_pos hU)
              have h2 : 0 < 4 * N * (T1 ^ 2 + 4) := mul_pos (by omega) (by positivity)
              have hid : ((T1 + 2) * U) ^ 2 - (T1 ^ 2 + 4) * (U ^ 2 - 4 * N) =
                  4 * T1 * U ^ 2 + 4 * N * (T1 ^ 2 + 4) := by ring
              linarith
          exact sq_lt_of_pos_local hDW_nn hR_nn hsq
        dsimp only [U']
        rw [abs_lt]
        constructor <;> linarith
      have hcong' : if !s then (D ∣ U' - 4 ∨ D ∣ U' + 4)
          else (D ∣ U' - 2 * T1 ∨ D ∣ U' + 2 * T1) := by
        have hU'_eq : U' = U1 ∨ U' = -U1 := abs_choice U1
        cases s
        · simp only [Bool.not_false, ite_true, ite_false] at hcong ⊢
          rcases hU'_eq with heq | heq <;> rcases hcong with ⟨q, hq⟩ | ⟨q, hq⟩
          · right
            have h2d : D ∣ 2 * (U' + 4) :=
              ⟨T1 * q + 2 * W1 ^ 2 - W1 * Va, by rw [heq]; linear_combination h2U1_eq + T1 * hq + 2 * hunit⟩
            exact hcopD2.dvd_of_dvd_mul_left h2d
          · left
            have h2d : D ∣ 2 * (U' - 4) :=
              ⟨T1 * q - 2 * W1 ^ 2 - W1 * Va, by rw [heq]; linear_combination h2U1_eq + T1 * hq - 2 * hunit⟩
            exact hcopD2.dvd_of_dvd_mul_left h2d
          · left
            have h2d : D ∣ 2 * (U' - 4) :=
              ⟨-(T1 * q + 2 * W1 ^ 2 - W1 * Va), by rw [heq]; linear_combination -h2U1_eq - T1 * hq - 2 * hunit⟩
            exact hcopD2.dvd_of_dvd_mul_left h2d
          · right
            have h2d : D ∣ 2 * (U' + 4) :=
              ⟨-(T1 * q - 2 * W1 ^ 2 - W1 * Va), by rw [heq]; linear_combination -h2U1_eq - T1 * hq + 2 * hunit⟩
            exact hcopD2.dvd_of_dvd_mul_left h2d
        · simp only [Bool.not_true, ite_true, ite_false] at hcong ⊢
          rcases hU'_eq with heq | heq <;> rcases hcong with ⟨q, hq⟩ | ⟨q, hq⟩
          · left
            have h2d : D ∣ 2 * (U' - 2 * T1) :=
              ⟨T1 * q - W1 * Va, by rw [heq]; linear_combination h2U1_eq + T1 * hq⟩
            exact hcopD2.dvd_of_dvd_mul_left h2d
          · right
            have h2d : D ∣ 2 * (U' + 2 * T1) :=
              ⟨T1 * q - W1 * Va, by rw [heq]; linear_combination h2U1_eq + T1 * hq⟩
            exact hcopD2.dvd_of_dvd_mul_left h2d
          · right
            have h2d : D ∣ 2 * (U' + 2 * T1) :=
              ⟨-(T1 * q - W1 * Va), by rw [heq]; linear_combination -h2U1_eq - T1 * hq⟩
            exact hcopD2.dvd_of_dvd_mul_left h2d
          · left
            have h2d : D ∣ 2 * (U' - 2 * T1) :=
              ⟨-(T1 * q - W1 * Va), by rw [heq]; linear_combination -h2U1_eq - T1 * hq⟩
            exact hcopD2.dvd_of_dvd_mul_left h2d
      exact ih U'.toNat (by omega) U' V' (!s) rfl hU'_pos hnorm' hcong'

private theorem sq_eq_four_sq_add_twelve_impossible {V W1 : ℤ} (hW1 : 2 ≤ W1)
    (h : V ^ 2 = 4 * W1 ^ 2 + 12) : False := by
  set Va : ℤ := |V|
  have hfac : (Va - 2 * W1) * (Va + 2 * W1) = 12 := by
    have : Va ^ 2 = 4 * W1 ^ 2 + 12 := by dsimp [Va]; rw [sq_abs]; exact h
    linear_combination this
  have hVa_nn : 0 ≤ Va := abs_nonneg V
  have hsum : 4 ≤ Va + 2 * W1 := by omega
  by_cases hle0 : Va - 2 * W1 ≤ 0
  · have := mul_nonpos_of_nonpos_of_nonneg hle0 (by omega : 0 ≤ Va + 2 * W1); omega
  · by_cases hge3 : 3 ≤ Va - 2 * W1
    · have h4 : 4 < Va + 2 * W1 := by omega
      have := mul_le_mul_of_nonneg_right hge3 (by omega : 0 ≤ Va + 2 * W1)
      linarith
    · have h12 : Va - 2 * W1 = 1 ∨ Va - 2 * W1 = 2 := by omega
      rcases h12 with h1 | h2
      · rw [h1, one_mul] at hfac; omega
      · rw [h2] at hfac; omega

/-- **Theorem T1-13 (Sextic `𝒪_K` Norm-`-4` Kill — Zero Exceptions for `W1 ≥ 2`)**:
    For EVERY even `y ≥ 33` and `t ≥ 1`, if `T1^2 - (y - 1) * W1^2 = -4` admits a solution
    with `4 ≤ T1`, `8 * T1 ≤ y - 1`, and `2 ≤ W1`, then `x^2 + x + 1 ≠ repunit y (2 * t)`. -/
theorem h2_ok_sextic_neg_norm_impossible {x y t : ℕ} {T1 W1 : ℤ}
    (hy : 33 ≤ y) (heven : Even y) (hT1 : 4 ≤ T1) (hT1_small : 8 * T1 ≤ (y : ℤ) - 1)
    (hW1 : 2 ≤ W1) (hunit : T1 ^ 2 - ((y : ℤ) - 1) * W1 ^ 2 = -4)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : False := by
  set D : ℤ := (y : ℤ) - 1
  set N : ℤ := 3 * (y : ℤ) + 1
  have hD32 : 32 ≤ D := by omega
  have hD_odd : D % 2 = 1 := by obtain ⟨k, rfl⟩ := heven; dsimp [D]; omega
  have hN_eq : N = 3 * D + 4 := by dsimp [N, D]; ring
  have hD_not_dvd : ¬ D ∣ 4 * N := by
    rintro ⟨q, hq⟩
    have h16 : D ∣ 16 := ⟨q - 12, by linarith⟩
    have := Int.le_of_dvd (by norm_num) h16
    omega
  have hpell := pell_real_quad_eq (by omega) hsol
  have hnorm4 : (4 * (y : ℤ) ^ t) ^ 2 - D * (2 * (2 * (x : ℤ) + 1)) ^ 2 = 4 * N := by
    dsimp [D, N]; linear_combination 4 * hpell
  have hcong : D ∣ 4 * (y : ℤ) ^ t - 4 := by
    have h1 : D ∣ (y : ℤ) ^ t - 1 := by
      dsimp [D]; simpa [one_pow] using sub_dvd_pow_sub_pow (y : ℤ) 1 t
    obtain ⟨q, hq⟩ := h1
    exact ⟨4 * q, by linear_combination 4 * hq⟩
  obtain ⟨U₀, V₀, s₀, hU₀_pos, hnorm₀, hnag, hcong₀⟩ :=
    ok_neg_norm_nagell_descent (by omega) hD_odd (by dsimp [N]; omega) hD_not_dvd hT1 (by omega) hunit
      (U := 4 * (y : ℤ) ^ t) (V := 2 * (2 * (x : ℤ) + 1)) (s := true)
      (by positivity) (by simpa using hnorm4) (by simpa using Or.inl hcong)
  -- Polynomial margin: `T1 * (D - 2 * T1)^2 > (3 * D + 4) * (T1^2 + 4)`
  have hU₀_lt : U₀ < D - 2 * T1 := by
    set a : ℤ := T1 - 4
    set b : ℤ := D - 8 * T1
    have ha : 0 ≤ a := by omega
    have hb : 0 ≤ b := by omega
    have hdiff : T1 * (D - 2 * T1) ^ 2 - (3 * D + 4) * (T1 ^ 2 + 4) =
        12 * a ^ 3 + 9 * a ^ 2 * b + 140 * a ^ 2 + a * b ^ 2 + 72 * a * b +
        448 * a + 4 * b ^ 2 + 132 * b + 304 := by
      dsimp [a, b]; ring
    have hpos : 0 < 12 * a ^ 3 + 9 * a ^ 2 * b + 140 * a ^ 2 + a * b ^ 2 + 72 * a * b +
        448 * a + 4 * b ^ 2 + 132 * b + 304 := by positivity
    rw [hN_eq] at hnag
    have hsq : U₀ ^ 2 < (D - 2 * T1) ^ 2 := by
      have : T1 * U₀ ^ 2 < T1 * (D - 2 * T1) ^ 2 := by linarith
      exact lt_of_mul_lt_mul_left this (by omega)
    exact sq_lt_of_pos_local hU₀_pos.le (by omega) hsq
  cases s₀
  · simp only [Bool.false_eq_true, ↓reduceIte] at hnorm₀ hcong₀
    rcases hcong₀ with ⟨q, hq⟩ | ⟨q, hq⟩
    · have hq0 : q = 0 := by
        by_cases hq1 : 1 ≤ q
        · have : D * 1 ≤ D * q := mul_le_mul_of_nonneg_left hq1 (by omega : 0 ≤ D); omega
        · by_cases hqn : q ≤ -1
          · have := mul_le_mul_of_nonneg_left hqn (by omega : 0 ≤ D); omega
          · omega
      have hU2T : U₀ = 2 * T1 := by rw [hq0] at hq; omega
      rw [hU2T, hN_eq] at hnorm₀
      have hV_eq : D * V₀ ^ 2 = D * (4 * W1 ^ 2 + 12) := by
        linear_combination -hnorm₀ + 4 * hunit
      exact sq_eq_four_sq_add_twelve_impossible hW1 (mul_left_cancel₀ (by omega : D ≠ 0) hV_eq)
    · exfalso
      by_cases hq1 : 1 ≤ q
      · have : D * 1 ≤ D * q := mul_le_mul_of_nonneg_left hq1 (by omega : 0 ≤ D); omega
      · have hq0 : q ≤ 0 := by omega
        have := mul_le_mul_of_nonneg_left hq0 (by omega : 0 ≤ D); omega
  · simp only [↓reduceIte] at hnorm₀ hcong₀
    rcases hcong₀ with ⟨q, hq⟩ | ⟨q, hq⟩
    · have hq0 : q = 0 := by
        by_cases hq1 : 1 ≤ q
        · have : D * 1 ≤ D * q := mul_le_mul_of_nonneg_left hq1 (by omega : 0 ≤ D); omega
        · by_cases hqn : q ≤ -1
          · have := mul_le_mul_of_nonneg_left hqn (by omega : 0 ≤ D); omega
          · omega
      have hU4 : U₀ = 4 := by rw [hq0] at hq; omega
      rw [hU4, hN_eq] at hnorm₀
      have hV_neg : D * V₀ ^ 2 = -12 * D := by linarith
      have hV_nn : 0 ≤ D * V₀ ^ 2 := mul_nonneg (by omega) (sq_nonneg V₀)
      omega
    · exfalso
      by_cases hq1 : 1 ≤ q
      · have : D * 1 ≤ D * q := mul_le_mul_of_nonneg_left hq1 (by omega : 0 ≤ D); omega
      · have hq0 : q ≤ 0 := by omega
        have := mul_le_mul_of_nonneg_left hq0 (by omega : 0 ≤ D); omega

#print axioms neg_norm_nagell_descent
#print axioms h2_neg_norm_small_unit_impossible
#print axioms ok_neg_norm_nagell_descent
#print axioms h2_ok_sextic_neg_norm_impossible

end GoormaghtighH2NegNorm
