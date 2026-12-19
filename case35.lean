import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Order.GroupWithZero.Basic
import Mathlib.Tactic.GCongr
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/- Goormaghtigh Case (n,m) = (3,5): repunit x 5 = repunit y 3 with x ≥ 2
   forces x = 2, y = 5 (the solution 31). Elementary square-squeezing,
   no abc needed. repunit defined exactly as upstream formal-conjectures. -/

def repunit (base digits : ℕ) : ℕ :=
  ∑ i ∈ Finset.range digits, base ^ i

theorem repunit_five (x : ℕ) : repunit x 5 = x ^ 4 + x ^ 3 + x ^ 2 + x + 1 := by
  simp [repunit, Finset.sum_range_succ]
  ring

theorem repunit_three (y : ℕ) : repunit y 3 = y ^ 2 + y + 1 := by
  simp [repunit, Finset.sum_range_succ]
  ring

theorem goormaghtigh_case_3_5 {x y : ℕ} (hx : 2 ≤ x)
    (h : repunit x 5 = repunit y 3) : x = 2 ∧ y = 5 := by
  rw [repunit_five, repunit_three] at h
  -- Completing the square: (2y+1)^2 = 4x^4 + 4x^3 + 4x^2 + 4x + 1
  have key : (2 * y + 1) ^ 2 = 4 * x ^ 4 + 4 * x ^ 3 + 4 * x ^ 2 + 4 * x + 1 := by
    have hexp : (2 * y + 1) ^ 2 + 3 = 4 * (y ^ 2 + y + 1) := by ring
    omega
  by_cases hx3 : 3 ≤ x
  · -- Squeeze (2y+1)^2 strictly between consecutive squares.
    have hA : (2 * x ^ 2 + x) ^ 2 < (2 * y + 1) ^ 2 := by
      have hexp : (2 * x ^ 2 + x) ^ 2 = 4 * x ^ 4 + 4 * x ^ 3 + x ^ 2 := by ring
      omega
    have hsq : 2 * x + 1 ≤ x ^ 2 := by
      calc 2 * x + 1 ≤ 2 * x + x := by omega
        _ = 3 * x := by ring
        _ ≤ x * x := Nat.mul_le_mul_right x hx3
        _ = x ^ 2 := by ring
    have hB : (2 * y + 1) ^ 2 < (2 * x ^ 2 + x + 1) ^ 2 := by
      have hexp : (2 * x ^ 2 + x + 1) ^ 2
          = 4 * x ^ 4 + 4 * x ^ 3 + 5 * x ^ 2 + 2 * x + 1 := by ring
      omega
    have hlt1 : 2 * x ^ 2 + x < 2 * y + 1 := by
      by_contra hc
      exact absurd (Nat.pow_le_pow_left (by omega : 2 * y + 1 ≤ 2 * x ^ 2 + x) 2)
        (not_le.mpr hA)
    have hlt2 : 2 * y + 1 < 2 * x ^ 2 + x + 1 := by
      by_contra hc
      exact absurd (Nat.pow_le_pow_left (by omega : 2 * x ^ 2 + x + 1 ≤ 2 * y + 1) 2)
        (not_le.mpr hB)
    omega
  · -- x = 2: then y^2 + y + 1 = 31, so y = 5.
    have hx2 : x = 2 := by omega
    subst hx2
    norm_num at h
    have hy_le : y ≤ 5 := by
      by_contra hc
      have hge : 6 ^ 2 + 6 + 1 ≤ y ^ 2 + y + 1 := by
        gcongr <;> omega
      omega
    have hy_ge : 5 ≤ y := by
      by_contra hc
      have hle : y ^ 2 + y + 1 ≤ 4 ^ 2 + 4 + 1 := by
        gcongr <;> omega
      omega
    exact ⟨rfl, by omega⟩
