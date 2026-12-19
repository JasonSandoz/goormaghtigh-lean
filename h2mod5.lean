import Mathlib.Algebra.BigOperators.Group.Finset.Interval
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/- H2 exclusions + repunit API (Round 7).
   Mod-5 exclusion (Pure Mathematician): R_3(x) = x^2+x+1 is never 0 mod 5,
   but R_n(y) is 0 mod 5 when n is even and y = -1 mod 5, or when 10 | n
   and y = 1 mod 5.  So neither case can occur in H2 (R_3(x) = R_n(y), n even).
   repunit defined exactly as upstream formal-conjectures. -/

namespace GoormaghtighH2

def repunit (base digits : ℕ) : ℕ := ∑ i ∈ Finset.range digits, base ^ i

theorem repunit_add_length (b m d : ℕ) :
    repunit b (m + d) = repunit b m + b ^ m * repunit b d := by
  unfold repunit
  rw [Finset.sum_range_add, Finset.mul_sum]
  congr 1
  apply Finset.sum_congr rfl
  intro i _
  rw [pow_add]

theorem repunit_mul_length (b d k : ℕ) :
    repunit b (d * k) = repunit b d * repunit (b ^ d) k := by
  induction k with
  | zero => simp [repunit]
  | succ k ih =>
    have e : d * (k + 1) = d * k + d := by ring
    rw [e, repunit_add_length, ih]
    have e2 : repunit (b ^ d) (k + 1) = repunit (b ^ d) k + (b ^ d) ^ k := by
      unfold repunit
      rw [Finset.sum_range_succ]
    rw [e2]
    have e3 : b ^ (d * k) = (b ^ d) ^ k := by rw [pow_mul]
    rw [e3]
    ring

theorem repunit_dvd_of_dvd {b d n : ℕ} (h : d ∣ n) :
    repunit b d ∣ repunit b n := by
  obtain ⟨k, rfl⟩ := h
  rw [repunit_mul_length]
  exact Dvd.intro _ rfl

/-- In H2 orientation `R_3(x) = R_n(y)` with `n` even: `y + 1 ∣ R_3(x)`. -/
theorem succ_dvd_repunit_three {x y n : ℕ} (hn : 2 ∣ n)
    (h : repunit x 3 = repunit y n) : y + 1 ∣ repunit x 3 := by
  have h2 : repunit y 2 = y + 1 := by
    unfold repunit
    norm_num [Finset.sum_range_succ, add_comm]
  rw [h, ← h2]
  exact repunit_dvd_of_dvd hn

/-- If `3 ∣ n` then `R_3(y) ∣ R_3(x)` in H2 orientation. -/
theorem repunit_three_dvd {x y n : ℕ} (hn : 3 ∣ n)
    (h : repunit x 3 = repunit y n) : repunit y 3 ∣ repunit x 3 := by
  rw [h]
  exact repunit_dvd_of_dvd hn

theorem repunit_cast_zmod (b k : ℕ) :
    (repunit b k : ZMod 5) = ∑ i ∈ Finset.range k, (b : ZMod 5) ^ i := by
  unfold repunit
  push_cast
  rfl

theorem repunit_three_ne_zero_zmod (x : ℕ) :
    (repunit x 3 : ZMod 5) ≠ 0 := by
  rw [repunit_cast_zmod]
  norm_num [Finset.sum_range_succ]
  intro hcon
  have h : ∀ a : ZMod 5, a ^ 2 + a + 1 ≠ 0 := by decide
  exact h _ (by linear_combination hcon)

/-- **Mod-5 exclusion, part 1**: `R_3(x) = R_n(y)` with `n` even and
    `y ≡ -1 (mod 5)` is impossible. -/
theorem h2_mod5_neg_one {x y n : ℕ} (hn : Even n) (hy : y % 5 = 4) :
    repunit x 3 ≠ repunit y n := by
  intro h
  apply repunit_three_ne_zero_zmod x
  have hcast := congrArg (fun m : ℕ => (m : ZMod 5)) h
  rw [repunit_cast_zmod, repunit_cast_zmod] at hcast
  have hy5 : (y : ZMod 5) = -1 := by
    have : (y : ZMod 5) = ((y % 5 : ℕ) : ZMod 5) := by
      rw [ZMod.natCast_mod]
    rw [this, hy]
    decide
  rw [hy5] at hcast
  obtain ⟨t, rfl⟩ := hn
  have haux : ∀ t : ℕ, ∑ i ∈ Finset.range (t + t), (-1 : ZMod 5) ^ i = 0 := by
    intro t
    induction t with
    | zero => simp
    | succ t ih =>
      have e : t + 1 + (t + 1) = (t + t) + 2 := by omega
      rw [e, Finset.sum_range_succ, Finset.sum_range_succ, ih]
      simp [pow_add, pow_mul]
  rw [repunit_cast_zmod, hcast]
  exact haux t

/-- **Mod-5 exclusion, part 2**: `R_3(x) = R_n(y)` with `10 ∣ n` and
    `y ≡ 1 (mod 5)` is impossible. -/
theorem h2_mod5_one {x y n : ℕ} (hn : 10 ∣ n) (hy : y % 5 = 1) :
    repunit x 3 ≠ repunit y n := by
  intro h
  apply repunit_three_ne_zero_zmod x
  have hcast := congrArg (fun m : ℕ => (m : ZMod 5)) h
  rw [repunit_cast_zmod, repunit_cast_zmod] at hcast
  have hy5 : (y : ZMod 5) = 1 := by
    have : (y : ZMod 5) = ((y % 5 : ℕ) : ZMod 5) := by
      rw [ZMod.natCast_mod]
    rw [this, hy]
    norm_num
  rw [hy5] at hcast
  simp only [one_pow, Finset.sum_const, Finset.card_range, nsmul_eq_mul,
    mul_one] at hcast
  have hn5 : (n : ZMod 5) = 0 := by
    obtain ⟨k, rfl⟩ := hn
    have h10 : ((10 : ℕ) : ZMod 5) = 0 := by decide
    rw [Nat.cast_mul, h10, zero_mul]
  rw [hn5] at hcast
  rw [repunit_cast_zmod]
  exact hcast

#print axioms repunit_mul_length
#print axioms h2_mod5_neg_one
#print axioms h2_mod5_one

end GoormaghtighH2
