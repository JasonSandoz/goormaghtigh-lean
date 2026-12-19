import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.IntervalCases
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Ring.GeomSum
import Mathlib.Algebra.Ring.Parity
import Mathlib.Data.Int.Lemmas

/- Chunk 1 (scratch): Jay Case 3, R_5(x) = R_3(y) only solution x = 2, y = 5,
   by square-squeezing. Stretch: repunit API basics, closed form,
   even-length factorization, and the (3,7) no-solutions squeeze.
   Mathlib only; repunit defined locally exactly as upstream. -/

namespace GoormaghtighChunk1

/-- Repunit: sum of the first `digits` powers of `base`, as upstream. -/
def repunit (base digits : ℕ) : ℕ := ∑ i ∈ Finset.range digits, base ^ i

theorem repunit_succ (b n : ℕ) : repunit b (n + 1) = repunit b n + b ^ n :=
  Finset.sum_range_succ _ _

theorem repunit_succ' (b n : ℕ) : repunit b (n + 1) = b * repunit b n + 1 :=
  geom_sum_succ

theorem repunit_three (y : ℕ) : repunit y 3 = y ^ 2 + y + 1 := by
  simp only [repunit, Finset.sum_range_succ, Finset.sum_range_zero] <;> ring

theorem repunit_five (x : ℕ) : repunit x 5 = x ^ 4 + x ^ 3 + x ^ 2 + x + 1 := by
  simp only [repunit, Finset.sum_range_succ, Finset.sum_range_zero] <;> ring

theorem repunit_seven (x : ℕ) :
    repunit x 7 = x ^ 6 + x ^ 5 + x ^ 4 + x ^ 3 + x ^ 2 + x + 1 := by
  simp only [repunit, Finset.sum_range_succ, Finset.sum_range_zero] <;> ring

/-- Subtraction-safe closed form: `(b - 1) * R_n(b) + 1 = b ^ n`. -/
theorem sub_one_mul_repunit_add_one {b : ℕ} (hb : 1 ≤ b) (n : ℕ) :
    (b - 1) * repunit b n + 1 = b ^ n := by
  have h := geom_sum_mul_add (b - 1) n
  rw [Nat.sub_add_cancel hb] at h
  rw [mul_comm]
  exact h

theorem repunit_add_length (b m n : ℕ) :
    repunit b (m + n) = repunit b m + b ^ m * repunit b n := by
  induction n with
  | zero => simp [repunit]
  | succ n ih =>
    have hmn : m + (n + 1) = (m + n) + 1 := by ring
    rw [hmn, repunit_succ, ih, repunit_succ, pow_add]
    ring

/-- Even-length factorization: `R_{2k}(b) = R_k(b) * (b ^ k + 1)`. -/
theorem repunit_two_mul (b k : ℕ) :
    repunit b (2 * k) = repunit b k * (b ^ k + 1) := by
  have h : 2 * k = k + k := by ring
  rw [h, repunit_add_length]
  ring

/-- Nonnegative integers compare as their squares do. -/
theorem lt_of_sq_lt_sq_of_nonneg {a b : ℤ} (ha : 0 ≤ a) (hb : 0 ≤ b)
    (h : a ^ 2 < b ^ 2) : a < b := by
  by_contra hcon
  push_neg at hcon
  have hmul := mul_le_mul hcon hcon hb ha
  nlinarith [h, hmul]

/-- No square lies strictly between consecutive squares. -/
theorem no_square_between {a t : ℤ} (ha : 0 ≤ a) (ht : 0 ≤ t)
    (h1 : a ^ 2 < t ^ 2) (h2 : t ^ 2 < (a + 1) ^ 2) : False := by
  have hlt1 := lt_of_sq_lt_sq_of_nonneg ha ht h1
  have hlt2 := lt_of_sq_lt_sq_of_nonneg ht (by linarith) h2
  omega

/-- Case 3: `R_5(x) = R_3(y)` with `x, y ≥ 2` forces `x = 2, y = 5` (value 31).
    Completing the square, `(2y+1)^2 = 4x^4 + 4x^3 + 4x^2 + 4x + 1` lies above
    `(2x^2+x)^2` by `3x^2 + 4x + 1` and below `(2x^2+x+1)^2` by `x(x-2)`;
    for `x ≥ 3` it is strictly between consecutive squares. -/
theorem case35 : ∀ x y : ℕ, 2 ≤ x → 2 ≤ y →
    repunit x 5 = repunit y 3 → x = 2 ∧ y = 5 := by
  intro x y hx hy h
  rw [repunit_five, repunit_three] at h
  have hxZ : (2 : ℤ) ≤ x := by exact_mod_cast hx
  have hyZ : (2 : ℤ) ≤ y := by exact_mod_cast hy
  have hZ : (2 * (y : ℤ) + 1) ^ 2
      = 4 * (x : ℤ) ^ 4 + 4 * (x : ℤ) ^ 3 + 4 * (x : ℤ) ^ 2 + 4 * (x : ℤ) + 1 := by
    have h' := congrArg (fun n : ℕ => (n : ℤ)) h
    push_cast at h'
    linear_combination -4 * h'
  have hlow : (2 * (x : ℤ) ^ 2 + (x : ℤ)) ^ 2 < (2 * (y : ℤ) + 1) ^ 2 := by
    have hd : (2 * (y : ℤ) + 1) ^ 2 - (2 * (x : ℤ) ^ 2 + (x : ℤ)) ^ 2
        = 3 * (x : ℤ) ^ 2 + 4 * (x : ℤ) + 1 := by
      linear_combination hZ
    nlinarith [hd, sq_nonneg (x : ℤ), hxZ]
  have hupdiff : (2 * (x : ℤ) ^ 2 + (x : ℤ) + 1) ^ 2 - (2 * (y : ℤ) + 1) ^ 2
      = (x : ℤ) * ((x : ℤ) - 2) := by
    linear_combination -hZ
  by_cases hx2 : x = 2
  · subst hx2
    norm_num at hZ
    have hYeq : (y : ℤ) ^ 2 + (y : ℤ) = 30 := by
      have h4 : 4 * ((y : ℤ) ^ 2 + (y : ℤ)) = 120 := by
        linear_combination hZ
      omega
    have hYle : (y : ℤ) ≤ 5 := by
      by_contra hcon
      push_neg at hcon
      have hpos := mul_pos (sub_pos.mpr hcon)
        (show (0 : ℤ) < (y : ℤ) + 6 by linarith)
      nlinarith [hYeq, hpos]
    have hYge : (5 : ℤ) ≤ y := by
      by_contra hcon
      push_neg at hcon
      have hpos := mul_pos (sub_pos.mpr hcon)
        (show (0 : ℤ) < (y : ℤ) + 6 by linarith)
      nlinarith [hYeq, hpos]
    have hy5 : (y : ℤ) = 5 := le_antisymm hYle hYge
    exact ⟨rfl, by exact_mod_cast hy5⟩
  · exfalso
    have hx3 : 3 ≤ x := by omega
    have hx3Z : (3 : ℤ) ≤ x := by exact_mod_cast hx3
    have hup : (2 * (y : ℤ) + 1) ^ 2 < (2 * (x : ℤ) ^ 2 + (x : ℤ) + 1) ^ 2 := by
      have hpos : (0 : ℤ) < (x : ℤ) * ((x : ℤ) - 2) :=
        mul_pos (by linarith) (by linarith)
      linarith [hupdiff, hpos]
    exact no_square_between (by positivity) (by linarith) hlow hup

/-- Stretch: `R_7(x) = R_3(y)` with `x, y ≥ 2` has no solutions.
    For `x ≥ 6`, `64 * (4 * R_7(x) - 3) = (16y+8)^2` lies strictly between
    `P^2` and `(P+1)^2` for `P = 16x^3 + 8x^2 + 6x + 5`, since the gaps are
    `140x^2 + 196x + 39` and `32x^3 - 124x^2 - 184x - 28`; `x ≤ 5` is checked
    directly against consecutive squares. -/
theorem case37 : ∀ x y : ℕ, 2 ≤ x → 2 ≤ y →
    repunit x 7 = repunit y 3 → False := by
  intro x y hx hy h
  rw [repunit_seven, repunit_three] at h
  have hxZ : (2 : ℤ) ≤ x := by exact_mod_cast hx
  have hyZ : (2 : ℤ) ≤ y := by exact_mod_cast hy
  have hZ : (2 * (y : ℤ) + 1) ^ 2
      = 4 * (x : ℤ) ^ 6 + 4 * (x : ℤ) ^ 5 + 4 * (x : ℤ) ^ 4 + 4 * (x : ℤ) ^ 3
        + 4 * (x : ℤ) ^ 2 + 4 * (x : ℤ) + 1 := by
    have h' := congrArg (fun n : ℕ => (n : ℤ)) h
    push_cast at h'
    linear_combination -4 * h'
  by_cases hx6 : 6 ≤ x
  · have hx6Z : (6 : ℤ) ≤ x := by exact_mod_cast hx6
    have hd1 : (16 * (y : ℤ) + 8) ^ 2
        - (16 * (x : ℤ) ^ 3 + 8 * (x : ℤ) ^ 2 + 6 * (x : ℤ) + 5) ^ 2
        = 140 * (x : ℤ) ^ 2 + 196 * (x : ℤ) + 39 := by
      linear_combination 64 * hZ
    have hd2 : (16 * (x : ℤ) ^ 3 + 8 * (x : ℤ) ^ 2 + 6 * (x : ℤ) + 5 + 1) ^ 2
        - (16 * (y : ℤ) + 8) ^ 2
        = 32 * (x : ℤ) ^ 3 - 124 * (x : ℤ) ^ 2 - 184 * (x : ℤ) - 28 := by
      linear_combination -64 * hZ
    have hpos2 : (0 : ℤ)
        < 32 * (x : ℤ) ^ 3 - 124 * (x : ℤ) ^ 2 - 184 * (x : ℤ) - 28 := by
      nlinarith [mul_nonneg (sub_nonneg.mpr hx6Z)
        (show (0 : ℤ) ≤ 32 * (x : ℤ) ^ 2 + 68 * (x : ℤ) + 224 by positivity)]
    exact no_square_between (a := 16 * (x : ℤ) ^ 3 + 8 * (x : ℤ) ^ 2 + 6 * (x : ℤ) + 5)
      (t := 16 * (y : ℤ) + 8) (by positivity) (by linarith)
      (by nlinarith [hd1, sq_nonneg (x : ℤ), hxZ])
      (by linarith [hd2, hpos2])
  · have hx5 : x ≤ 5 := by omega
    interval_cases x
    · have hsq : (2 * (y : ℤ) + 1) ^ 2 = 505 := by linear_combination hZ
      exact no_square_between (a := 22) (t := 2 * (y : ℤ) + 1) (by norm_num) (by linarith)
        (by rw [hsq]; norm_num) (by rw [hsq]; norm_num)
    · have hsq : (2 * (y : ℤ) + 1) ^ 2 = 4369 := by linear_combination hZ
      exact no_square_between (a := 66) (t := 2 * (y : ℤ) + 1) (by norm_num) (by linarith)
        (by rw [hsq]; norm_num) (by rw [hsq]; norm_num)
    · have hsq : (2 * (y : ℤ) + 1) ^ 2 = 21841 := by linear_combination hZ
      exact no_square_between (a := 147) (t := 2 * (y : ℤ) + 1) (by norm_num) (by linarith)
        (by rw [hsq]; norm_num) (by rw [hsq]; norm_num)
    · have hsq : (2 * (y : ℤ) + 1) ^ 2 = 78121 := by linear_combination hZ
      exact no_square_between (a := 279) (t := 2 * (y : ℤ) + 1) (by norm_num) (by linarith)
        (by rw [hsq]; norm_num) (by rw [hsq]; norm_num)

#print axioms case35
#print axioms case37

end GoormaghtighChunk1
