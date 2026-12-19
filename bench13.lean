import Mathlib.Data.Finset.Range
import Mathlib.Order.Interval.Finset.Nat

/- Benchmark: m = 13 finite check by kernel decide over x only.
   R_13(x) = R_3(y) iff (2y+1)^2 = 4 * R_13(x) - 3.
   x = 2 is the 8191 solution; check no x in [3, 512] gives a square. -/

def repunit (base digits : ℕ) : ℕ :=
  ∑ i ∈ Finset.range digits, base ^ i

set_option maxRecDepth 10000 in
theorem bench13_no_square :
    ∀ x ∈ Finset.Icc 3 512, Nat.sqrt (4 * repunit x 13 - 3) ^ 2 ≠ 4 * repunit x 13 - 3 := by
  decide +kernel

theorem bench13_x2 : 4 * repunit 2 13 - 3 = 181 ^ 2 := by
  decide +kernel
