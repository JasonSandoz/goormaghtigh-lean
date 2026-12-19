import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.NumberTheory.LegendreSymbol.JacobiSymbol
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/- H2 Jacobi extensions, odd cyclotomic moduli (Round 8):
   x^2 + x + 1 = R_{2t}(y), y even.
   t = 1 mod 5 forces J(4y+1 | 205) != -1 via Phi_5(y) = R_5(y);
   t = 1 mod 7 forces J(4y+1 | 3277) != -1 via Phi_7(y) = R_7(y).
   In each case the modulus divides R_{2t-2}(y), so 4y+1 is a square
   modulo it, and a square multiplier transfers to the constant.
   Branch narrowing only: Jacobi thinning cannot close H2. -/

namespace GoormaghtighJacobi205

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

/-- Generalized Jacobi transfer: if `4y+1` is a square modulo odd `m`
    and `s^2 * m = c (mod 4y+1)` with `c` odd and `gcd(s, 4y+1) = 1`,
    then `J(4y+1 | c) != -1`.  (Tree version is the case s = 4.) -/
theorem jacobi_transfer_sq (y m c s : ℕ) (hm : Odd m) (hc : Odd c)
    (hs : Nat.Coprime s (4 * y + 1))
    (hmc : ((s ^ 2 * m : ℕ) : ℤ) % ((4 * y + 1 : ℕ) : ℤ)
      = (c : ℤ) % ((4 * y + 1 : ℕ) : ℤ))
    (hsq : IsSquare (((4 * y + 1 : ℕ) : ℤ) : ZMod m)) :
    jacobiSym (4 * y + 1) c ≠ -1 := by
  intro hJ
  have hodd2 : Odd (4 * y + 1) := ⟨2 * y, by ring⟩
  have hs2 : jacobiSym ((s : ℤ) ^ 2) (4 * y + 1) = 1 := by
    apply jacobiSym.sq_one'
    have h1 : Int.gcd (s : ℤ) ((4 * y + 1 : ℕ) : ℤ) = Nat.gcd s (4 * y + 1) := rfl
    rw [h1]
    exact hs
  have e1 : jacobiSym (m : ℤ) (4 * y + 1) = jacobiSym (c : ℤ) (4 * y + 1) := by
    calc jacobiSym (m : ℤ) (4 * y + 1)
        = jacobiSym ((s : ℤ) ^ 2) (4 * y + 1) * jacobiSym (m : ℤ) (4 * y + 1) := by
          rw [hs2, one_mul]
      _ = jacobiSym ((s : ℤ) ^ 2 * (m : ℤ)) (4 * y + 1) := by
          rw [jacobiSym.mul_left]
      _ = jacobiSym (c : ℤ) (4 * y + 1) := by
          apply jacobiSym.mod_left'
          push_cast
          push_cast at hmc
          convert hmc using 2
  have hJ' : jacobiSym (((4 * y + 1 : ℕ) : ℤ)) m = -1 := by
    rw [jacobiSym.quadratic_reciprocity_one_mod_four (by omega) hm, e1,
      ← jacobiSym.quadratic_reciprocity_one_mod_four (by omega) hc]
    push_cast
    exact hJ
  exact ZMod.nonsquare_of_jacobiSym_eq_neg_one hJ' hsq

/-- If `m` divides the tail `R_L(y)` and `x^2+x+1 = R_{L+2}(y)`,
    then `4y+1` is a square modulo `m`. -/
theorem square_mod_of_dvd {x y L m : ℕ}
    (h : x ^ 2 + x + 1 = repunit y (L + 2)) (hm : m ∣ repunit y L) :
    IsSquare (((4 * y + 1 : ℕ) : ℤ) : ZMod m) := by
  have hsplit : repunit y (L + 2) = repunit y 2 + y ^ 2 * repunit y L := by
    have e : L + 2 = 2 + L := by ring
    rw [e, repunit_add_length]
  have hN : ((x ^ 2 + x + 1 : ℕ) : ZMod m) = (y : ZMod m) + 1 := by
    rw [h, hsplit]
    push_cast
    have hzero : ((repunit y L : ℕ) : ZMod m) = 0 :=
      (ZMod.natCast_eq_zero_iff _ _).mpr hm
    rw [hzero]
    simp [repunit, Finset.sum_range_succ, add_comm]
  refine ⟨((2 * x + 1 : ℕ) : ZMod m), ?_⟩
  push_cast at hN ⊢
  linear_combination -4 * hN

theorem coprime_pow_two {y a : ℕ} : Nat.Coprime (2 ^ a) (4 * y + 1) := by
  have h1 : Nat.Coprime 2 (4 * y + 1) :=
    Nat.coprime_two_left.mpr ⟨2 * y, by ring⟩
  exact h1.pow_left a

/-- **Mod-205 Jacobi exclusion**: `t = 1 mod 5` case, modulus
    `Phi_5(y) = y^4+y^3+y^2+y+1`, square multiplier `16^2 = 256`. -/
theorem jacobi_205 {x y t : ℕ} (hy : y % 2 = 0) (ht : t % 5 = 1)
    (h : x ^ 2 + x + 1 = repunit y (t + t)) :
    jacobiSym (4 * y + 1) 205 ≠ -1 := by
  obtain ⟨s, hs⟩ : ∃ s, t = 5 * s + 1 := ⟨t / 5, by
    have hdm := Nat.div_add_mod t 5
    omega⟩
  have hlen : t + t = 10 * s + 2 := by rw [hs]; ring
  rw [hlen] at h
  have hm5 : repunit y 5 = y ^ 4 + y ^ 3 + y ^ 2 + y + 1 := by
    simp [repunit, Finset.sum_range_succ]
    ring
  have hdvd : (y ^ 4 + y ^ 3 + y ^ 2 + y + 1) ∣ repunit y (10 * s) := by
    rw [← hm5]
    exact repunit_dvd_of_dvd ⟨2 * s, by ring⟩
  have hsq := square_mod_of_dvd h hdvd
  have hodd : Odd (y ^ 4 + y ^ 3 + y ^ 2 + y + 1) := by
    obtain ⟨k, hk⟩ : ∃ k, y = 2 * k := ⟨y / 2, by omega⟩
    exact ⟨8 * k ^ 4 + 4 * k ^ 3 + 2 * k ^ 2 + k, by rw [hk]; ring⟩
  have hcop : Nat.Coprime 16 (4 * y + 1) := by
    have h1 := coprime_pow_two (y := y) (a := 4)
    norm_num at h1
    exact h1
  apply jacobi_transfer_sq y (y ^ 4 + y ^ 3 + y ^ 2 + y + 1) 205 16
    hodd (by decide) hcop _ hsq
  rw [Int.emod_eq_emod_iff_emod_sub_eq_zero]
  apply Int.emod_eq_zero_of_dvd
  refine ⟨64 * (y : ℤ) ^ 3 + 48 * (y : ℤ) ^ 2 + 52 * (y : ℤ) + 51, ?_⟩
  push_cast
  ring

/-- **Mod-3277 Jacobi exclusion**: `t = 1 mod 7` case, modulus
    `Phi_7(y) = R_7(y)`, square multiplier `64^2 = 4096`. -/
theorem jacobi_3277 {x y t : ℕ} (hy : y % 2 = 0) (ht : t % 7 = 1)
    (h : x ^ 2 + x + 1 = repunit y (t + t)) :
    jacobiSym (4 * y + 1) 3277 ≠ -1 := by
  obtain ⟨s, hs⟩ : ∃ s, t = 7 * s + 1 := ⟨t / 7, by
    have hdm := Nat.div_add_mod t 7
    omega⟩
  have hlen : t + t = 14 * s + 2 := by rw [hs]; ring
  rw [hlen] at h
  have hm7 : repunit y 7
      = y ^ 6 + y ^ 5 + y ^ 4 + y ^ 3 + y ^ 2 + y + 1 := by
    simp [repunit, Finset.sum_range_succ]
    ring
  have hdvd : (y ^ 6 + y ^ 5 + y ^ 4 + y ^ 3 + y ^ 2 + y + 1)
      ∣ repunit y (14 * s) := by
    rw [← hm7]
    exact repunit_dvd_of_dvd ⟨2 * s, by ring⟩
  have hsq := square_mod_of_dvd h hdvd
  have hodd : Odd (y ^ 6 + y ^ 5 + y ^ 4 + y ^ 3 + y ^ 2 + y + 1) := by
    obtain ⟨k, hk⟩ : ∃ k, y = 2 * k := ⟨y / 2, by omega⟩
    exact ⟨32 * k ^ 6 + 16 * k ^ 5 + 8 * k ^ 4 + 4 * k ^ 3 + 2 * k ^ 2 + k,
      by rw [hk]; ring⟩
  have hcop : Nat.Coprime 64 (4 * y + 1) := by
    have h1 := coprime_pow_two (y := y) (a := 6)
    norm_num at h1
    exact h1
  apply jacobi_transfer_sq y
    (y ^ 6 + y ^ 5 + y ^ 4 + y ^ 3 + y ^ 2 + y + 1) 3277 64
    hodd (by decide) hcop _ hsq
  rw [Int.emod_eq_emod_iff_emod_sub_eq_zero]
  apply Int.emod_eq_zero_of_dvd
  refine ⟨1024 * (y : ℤ) ^ 5 + 768 * (y : ℤ) ^ 4 + 832 * (y : ℤ) ^ 3
    + 816 * (y : ℤ) ^ 2 + 820 * (y : ℤ) + 819, ?_⟩
  push_cast
  ring

#print axioms jacobi_205
#print axioms jacobi_3277

end GoormaghtighJacobi205
