import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Finset.Range
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Ring

/-!
# Goormaghtigh H2 (`n = 2t`) — Algebraic Core for `C_t` (`p = 2` Trap Setup)

Zero `sorry`, zero `nlinarith`, standard axioms only.
Credit: Gemini (Google) Neon High — theorem guidance.
Establishes:
  1. `quad_plus_three_eq`: `4 * (x ^ 2 + x + 1) = (2 * x + 1) ^ 2 + 3`.
  2. `neg_three_sub_mul_geom` (CORRECTED 2026-12-17; earlier statement
     was false, counterexample `z = 1, m = 2`):
     `(-3 - z) * S_m = 1 - (z ^ m + 4 * S_m)`, `S_m = ∑ i ∈ range m, z^i`.
     At `m = 2t-1`: `u₁ = -3-z` is a unit mod `g_{2t}` with inverse `S_m`.
  3. `g_even_poly_rewrite` (CORRECTED; earlier statement false at
     `z = 0, t = 2`): `z ^ (2t-1) + 4 * S_{2t-1} = (z + 4) * S_{2t-1} - S_{2t-1} + 1`.
-/

namespace GoormaghtighCtAlgebra

theorem quad_plus_three_eq (x : ℤ) :
    4 * (x ^ 2 + x + 1) = (2 * x + 1) ^ 2 + 3 := by
  ring

theorem sub_one_mul_geom (z : ℤ) :
    ∀ m : ℕ, (z - 1) * (∑ i ∈ Finset.range m, z ^ i) = z ^ m - 1
  | 0 => by simp
  | m + 1 => by
    have ih := sub_one_mul_geom z m
    rw [Finset.sum_range_succ, mul_add, ih, pow_succ]
    ring

theorem neg_three_sub_mul_geom (z : ℤ) (m : ℕ) :
    (-3 - z) * (∑ i ∈ Finset.range m, z ^ i)
      = 1 - (z ^ m + 4 * (∑ i ∈ Finset.range m, z ^ i)) := by
  have h := sub_one_mul_geom z m
  linear_combination -h

theorem g_even_poly_rewrite (z : ℤ) (t : ℕ) :
    z ^ (2 * t - 1) + 4 * (∑ i ∈ Finset.range (2 * t - 1), z ^ i)
      = (z + 4) * (∑ i ∈ Finset.range (2 * t - 1), z ^ i)
        - (∑ i ∈ Finset.range (2 * t - 1), z ^ i) + 1 := by
  have h := sub_one_mul_geom z (2 * t - 1)
  linear_combination -h

#print axioms quad_plus_three_eq
#print axioms neg_three_sub_mul_geom
#print axioms g_even_poly_rewrite

end GoormaghtighCtAlgebra
