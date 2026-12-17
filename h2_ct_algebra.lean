import Mathlib

/-!
# Goormaghtigh H2 (`n = 2t`) — Algebraic Core for `C_t` (`p = 2` Trap Setup)

Zero `sorry`, zero `nlinarith`, standard axioms only.
Establishes:
  1. `quad_plus_three_eq`: `4 * (x ^ 2 + x + 1) = (2 * x + 1) ^ 2 + 3`.
  2. `neg_three_sub_mul_geom`: `(-3 - z) * (∑ i ∈ Finset.range m, z ^ i) = 1 - (z + 4) * (∑ i ∈ Finset.range m, z ^ i)`.
  3. `g_even_poly_rewrite`: `z ^ (2 * t - 1) + 4 * (∑ i ∈ Finset.range (2 * t - 1), z ^ i)`
     equals `(z + 4) * (∑ i ∈ Finset.range (2 * t - 1), z ^ i) - 3` for `1 ≤ t`.
-/

namespace GoormaghtighCtAlgebra

theorem quad_plus_three_eq (x : ℤ) :
    4 * (x ^ 2 + x + 1) = (2 * x + 1) ^ 2 + 3 := by
  ring

theorem neg_three_sub_mul_geom (z : ℤ) :
    ∀ m : ℕ, (-3 - z) * (∑ i ∈ Finset.range m, z ^ i)
      = 1 - (z + 4) * (∑ i ∈ Finset.range m, z ^ i)
  | 0 => by simp
  | m + 1 => by
    have ih := neg_three_sub_mul_geom z m
    rw [Finset.sum_range_succ]
    linear_combination ih

theorem g_even_poly_rewrite (z : ℤ) {t : ℕ} (ht : 1 ≤ t) :
    z ^ (2 * t - 1) + 4 * (∑ i ∈ Finset.range (2 * t - 1), z ^ i)
      = (z + 4) * (∑ i ∈ Finset.range (2 * t - 1), z ^ i) - 3 := by
  have htel : (z - 1) * (∑ i ∈ Finset.range (2 * t - 1), z ^ i) = z ^ (2 * t - 1) - 1 := by
    obtain ⟨k, rfl⟩ : ∃ k, 2 * t - 1 = k + 1 := ⟨2 * t - 2, by omega⟩
    induction k with
    | zero => simp; ring
    | succ k ih =>
      rw [Finset.sum_range_succ, mul_add, ih, pow_succ]
      ring
  linear_combination htel

#print axioms quad_plus_three_eq
#print axioms neg_three_sub_mul_geom
#print axioms g_even_poly_rewrite

end GoormaghtighCtAlgebra
