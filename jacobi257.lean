import Mathlib.Tactic.NormNum
import Mathlib.Tactic.LinearCombination
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Ring.Parity
import Mathlib.Data.Int.Lemmas
import Mathlib.Data.ZMod.Basic
import Mathlib.NumberTheory.LegendreSymbol.JacobiSymbol
import Mathlib.NumberTheory.LegendreSymbol.QuadraticReciprocity
import Mathlib.RingTheory.Coprime.Basic

/- H2 Jacobi extensions (Round 8): in H2 orientation
   x^2 + x + 1 = R_{2t}(y), y even, a even positive, t = 1 mod a, one has
   J(4y+1 | 4^a+1) != -1.  Modulus m = y^a+1 divides R_{2t-2}(y), so
   4y+1 is a square mod m; reciprocity plus the square multiplier
   (2^a)^2 = 4^a with 4^a * m = 4^a+1 (mod 4y+1) transfers the modulus.
   Cases: a = 2 recovers the tree modulus 17; a = 4 gives 257;
   a = 8 gives 65537.  Branch narrowing only: congruence/Jacobi
   thinning cannot close H2. -/

namespace GoormaghtighJacobi257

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

/-- Modulo `y^k + 1`, `R_{2ks+2}(y) = y + 1`: the tail is a multiple
    of `R_{2k}(y)`, which is divisible by `R_2(y^k) = y^k + 1`. -/
theorem repunit_mod_pow_add_one (y k s : ℕ) :
    ((repunit y (2 * k * s + 2) : ℕ) : ZMod (y ^ k + 1))
      = (y : ZMod (y ^ k + 1)) + 1 := by
  have hsplit : repunit y (2 * k * s + 2)
      = repunit y 2 + y ^ 2 * repunit y (2 * k * s) := by
    have e : 2 * k * s + 2 = 2 + 2 * k * s := by ring
    rw [e, repunit_add_length]
  have hdvd : (y ^ k + 1) ∣ repunit y (2 * k * s) := by
    have h1 : repunit y (2 * k) ∣ repunit y (2 * k * s) :=
      repunit_dvd_of_dvd ⟨s, by ring⟩
    have h2 : (y ^ k + 1) ∣ repunit y (2 * k) := by
      have e : repunit y (2 * k) = repunit y k * (y ^ k + 1) := by
        have e1 : 2 * k = k * 2 := by ring
        rw [e1, repunit_mul_length]
        congr 1
        simp [repunit, Finset.sum_range_succ, add_comm]
      rw [e]
      exact ⟨repunit y k, by ring⟩
    exact h2.trans h1
  rw [hsplit]
  push_cast
  have hzero : ((repunit y (2 * k * s) : ℕ) : ZMod (y ^ k + 1)) = 0 :=
    (ZMod.natCast_eq_zero_iff _ _).mpr hdvd
  rw [hzero]
  simp [repunit, Finset.sum_range_succ, add_comm]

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

/-- **Even-exponent Jacobi exclusion (generic)**: `x^2+x+1 = R_{2t}(y)`,
    `y` even, `a` even and positive, `t = 1 mod a` forces
    `J(4y+1 | 4^a+1) != -1`. -/
theorem jacobi_pow_add_one {x y t a : ℕ} (hy : y % 2 = 0)
    (ha : Even a) (ha0 : a ≠ 0) (ht : t % a = 1)
    (h : x ^ 2 + x + 1 = repunit y (t + t)) :
    jacobiSym (4 * y + 1) (4 ^ a + 1) ≠ -1 := by
  obtain ⟨s, hs⟩ : ∃ s, t = a * s + 1 := ⟨t / a, by
    have hdm := Nat.div_add_mod t a
    omega⟩
  have hlen : t + t = 2 * a * s + 2 := by rw [hs]; ring
  have hN := repunit_mod_pow_add_one y a s
  rw [← hlen, ← h] at hN
  have hsq : IsSquare (((4 * y + 1 : ℕ) : ℤ) : ZMod (y ^ a + 1)) := by
    refine ⟨((2 * x + 1 : ℕ) : ZMod (y ^ a + 1)), ?_⟩
    push_cast at hN ⊢
    linear_combination -4 * hN
  have hyeven : Even y := ⟨y / 2, by omega⟩
  have hodd : Odd (y ^ a + 1) := (hyeven.pow_of_ne_zero ha0).add_one
  have hodd_c : Odd (4 ^ a + 1) := by
    have h4 : Even (4 : ℕ) := ⟨2, rfl⟩
    exact (h4.pow_of_ne_zero ha0).add_one
  have hcop : Nat.Coprime (2 ^ a) (4 * y + 1) := by
    have h1 : Nat.Coprime 2 (4 * y + 1) :=
      Nat.coprime_two_left.mpr ⟨2 * y, by ring⟩
    exact h1.pow_left a
  apply jacobi_transfer_sq y (y ^ a + 1) (4 ^ a + 1) (2 ^ a)
    hodd hodd_c hcop _ hsq
  rw [Int.emod_eq_emod_iff_emod_sub_eq_zero]
  apply Int.emod_eq_zero_of_dvd
  have hpow : ((2 : ℤ) ^ a) ^ 2 = (4 : ℤ) ^ a := by
    calc ((2 : ℤ) ^ a) ^ 2 = (2 : ℤ) ^ (a * 2) := (pow_mul 2 a 2).symm
      _ = (2 : ℤ) ^ (2 * a) := by rw [mul_comm]
      _ = ((2 : ℤ) ^ 2) ^ a := pow_mul 2 2 a
      _ = (4 : ℤ) ^ a := by norm_num
  have heq : (((2 ^ a) ^ 2 * (y ^ a + 1) : ℕ) : ℤ) - ((4 ^ a + 1 : ℕ) : ℤ)
      = (4 * (y : ℤ)) ^ a - 1 := by
    push_cast
    rw [mul_pow, hpow]
    ring
  rw [heq]
  have h1 : (4 * (y : ℤ) - (-1)) ∣ (4 * (y : ℤ)) ^ a - (-1) ^ a :=
    sub_dvd_pow_sub_pow _ _ _
  have h2 : (-1 : ℤ) ^ a = 1 := ha.neg_one_pow
  rw [h2] at h1
  convert h1 using 1
  push_cast
  ring

/-- **Mod-257 Jacobi exclusion**: `t = 1 mod 4` case. -/
theorem jacobi_257 {x y t : ℕ} (hy : y % 2 = 0) (ht : t % 4 = 1)
    (h : x ^ 2 + x + 1 = repunit y (t + t)) :
    jacobiSym (4 * y + 1) 257 ≠ -1 := by
  have hgen := jacobi_pow_add_one (a := 4) hy (by decide) (by decide) ht h
  norm_num at hgen
  exact hgen

/-- **Mod-65537 Jacobi exclusion**: `t = 1 mod 8` case. -/
theorem jacobi_65537 {x y t : ℕ} (hy : y % 2 = 0) (ht : t % 8 = 1)
    (h : x ^ 2 + x + 1 = repunit y (t + t)) :
    jacobiSym (4 * y + 1) 65537 ≠ -1 := by
  have hgen := jacobi_pow_add_one (a := 8) hy (by decide) (by decide) ht h
  norm_num at hgen
  exact hgen

#print axioms jacobi_transfer_sq
#print axioms jacobi_pow_add_one
#print axioms jacobi_257
#print axioms jacobi_65537

end GoormaghtighJacobi257
