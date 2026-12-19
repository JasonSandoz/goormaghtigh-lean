import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Divisibility.Basic
import Mathlib.Algebra.Order.GroupWithZero.Basic
import Mathlib.Algebra.Ring.Parity
import Mathlib.Data.Nat.ModEq
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.Prime.Int
import Mathlib.Logic.Function.Iterate
import Mathlib.RingTheory.Multiplicity
import Mathlib.Tactic.IntervalCases
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Ring

/- Gap-two odd-odd exclusion (Round 9, Phase A).
   For odd smaller base y = 2u+1 (u >= 1), larger base x = y+2 = 2u+3,
   and odd lengths 2r+1, 2s+1 (r, s >= 1), R_{2r+1}(x) != R_{2s+1}(y).
   Equality would give the Pell-type equation T*X^2 - (T+1)*Y^2 = -1
   for T = u*(2u+3), X = x^r, Y = y^s.  Classification puts
   (X, Y) = pellPair T k, so Y = W_l for l = 2k+1, with y ∣ l and
   l <= s by growth.  A ramified-prime LTE for the sequence W
   (upper bound only, dvd-not-dvd form) then contradicts the size
   of the p-part of Y = y^s, splitting on whether 3 ∣ y.
   The even-even case is in gap2.lean (gap_two_even_even); parity
   companions and a wrapper modulo that case are at the end.
   Scratch file: coordinator owns checks; no check run by author. -/

namespace GoormaghtighGapTwoOdd

def repunit (base digits : ℕ) : ℕ := ∑ i ∈ Finset.range digits, base ^ i

theorem sub_one_mul_repunit_add_one {b : ℕ} (hb : 1 ≤ b) (n : ℕ) :
    (b - 1) * repunit b n + 1 = b ^ n := by
  have h := geom_sum_mul_add (b - 1) n
  rw [Nat.sub_add_cancel hb] at h
  rw [mul_comm]
  exact h

theorem repunit_succ' (b n : ℕ) :
    repunit b (n + 1) = repunit b n + b ^ n := by
  simp [repunit, Finset.sum_range_succ]

theorem repunit_add (b m n : ℕ) :
    repunit b (m + n) = repunit b m + b ^ m * repunit b n := by
  induction n with
  | zero => simp [repunit]
  | succ n ih =>
    rw [show m + (n + 1) = (m + n) + 1 by omega, repunit_succ', ih,
      repunit_succ', pow_add]
    ring

/- ============================================================
   Segment 1: Pell pair definitions, invariant, positivity,
   pair congruence modulo T+1.
   ============================================================ -/

/-- One ascent step for the Pell-type equation `T*U^2 + 1 = (T+1)*V^2`. -/
def pellStep (T : ℤ) (p : ℤ × ℤ) : ℤ × ℤ :=
  ((2 * T + 1) * p.1 + 2 * (T + 1) * p.2, 2 * T * p.1 + (2 * T + 1) * p.2)

/-- The pair sequence `(U_k, V_k) = pellStep T^[k] (1, 1)`. -/
def pellPair (T : ℤ) (k : ℕ) : ℤ × ℤ := (pellStep T)^[k] (1, 1)

/-- For odd `m = 2k+1`, `pellA T m = U_k`. -/
def pellA (T : ℤ) (m : ℕ) : ℤ := (pellPair T ((m - 1) / 2)).1

/-- For odd `m = 2k+1`, `pellW T m = V_k`. -/
def pellW (T : ℤ) (m : ℕ) : ℤ := (pellPair T ((m - 1) / 2)).2

theorem pellPair_zero (T : ℤ) : pellPair T 0 = (1, 1) := rfl

theorem pellPair_zero_fst (T : ℤ) : (pellPair T 0).1 = 1 := rfl

theorem pellPair_zero_snd (T : ℤ) : (pellPair T 0).2 = 1 := rfl

theorem pellPair_succ (T : ℤ) (k : ℕ) :
    pellPair T (k + 1) = pellStep T (pellPair T k) :=
  Function.iterate_succ_apply' (pellStep T) k (1, 1)

theorem pellPair_add (T : ℤ) (n m : ℕ) :
    pellPair T (n + m) = (pellStep T)^[m] (pellPair T n) := by
  rw [add_comm n m]
  exact Function.iterate_add_apply (pellStep T) m n (1, 1)

theorem pellPair_succ_fst (T : ℤ) (k : ℕ) :
    (pellPair T (k + 1)).1
      = (2 * T + 1) * (pellPair T k).1 + 2 * (T + 1) * (pellPair T k).2 :=
  congrArg Prod.fst (pellPair_succ T k)

theorem pellPair_succ_snd (T : ℤ) (k : ℕ) :
    (pellPair T (k + 1)).2
      = 2 * T * (pellPair T k).1 + (2 * T + 1) * (pellPair T k).2 :=
  congrArg Prod.snd (pellPair_succ T k)

theorem pellA_two_mul_add_one (T : ℤ) (k : ℕ) :
    pellA T (2 * k + 1) = (pellPair T k).1 := by
  unfold pellA
  rw [show (2 * k + 1 - 1) / 2 = k by omega]

theorem pellW_two_mul_add_one (T : ℤ) (k : ℕ) :
    pellW T (2 * k + 1) = (pellPair T k).2 := by
  unfold pellW
  rw [show (2 * k + 1 - 1) / 2 = k by omega]

theorem pellW_three (T : ℤ) : pellW T 3 = 4 * T + 1 := by
  have h : pellW T 3 = (pellPair T 1).2 := rfl
  rw [h, show (1 : ℕ) = 0 + 1 from rfl, pellPair_succ_snd,
    pellPair_zero_fst, pellPair_zero_snd]
  ring

theorem pellPair_invariant (T : ℤ) (k : ℕ) :
    T * (pellPair T k).1 ^ 2 + 1 = (T + 1) * (pellPair T k).2 ^ 2 := by
  induction k with
  | zero => simp [pellPair_zero]
  | succ k ih =>
    rw [pellPair_succ_fst, pellPair_succ_snd]
    linear_combination ih

theorem pellPair_pos {T : ℤ} (hT : 0 ≤ T) (k : ℕ) :
    0 < (pellPair T k).1 ∧ 0 < (pellPair T k).2 := by
  induction k with
  | zero => simp [pellPair_zero]
  | succ k ih =>
    rw [pellPair_succ_fst, pellPair_succ_snd]
    constructor
    · have h1 : 0 < (2 * T + 1) * (pellPair T k).1 :=
        mul_pos (by linarith) ih.1
      have h2 : 0 < 2 * (T + 1) * (pellPair T k).2 :=
        mul_pos (by linarith) ih.2
      linarith
    · have h1 : 0 ≤ 2 * T * (pellPair T k).1 :=
        mul_nonneg (by linarith) ih.1.le
      have h2 : 0 < (2 * T + 1) * (pellPair T k).2 :=
        mul_pos (by linarith) ih.2
      linarith

theorem pellW_pos {T : ℤ} (hT : 0 ≤ T) (m : ℕ) : 0 < pellW T m :=
  (pellPair_pos hT ((m - 1) / 2)).2

/-- Pair congruence modulo `T + 1`, in existential form:
    `U_k = (-1)^k + (T+1)*a`, `V_k = (-1)^k*(2k+1) + (T+1)*b`. -/
theorem pellPair_congr (T : ℤ) (k : ℕ) :
    ∃ a b : ℤ, (pellPair T k).1 = (-1) ^ k + (T + 1) * a ∧
      (pellPair T k).2 = (-1) ^ k * (2 * (k : ℤ) + 1) + (T + 1) * b := by
  induction k with
  | zero =>
    refine ⟨0, 0, by simp [pellPair_zero], by simp [pellPair_zero]⟩
  | succ k ih =>
    obtain ⟨a, b, ha, hb⟩ := ih
    have hpow : (-1 : ℤ) ^ (k + 1) = -(-1) ^ k := by
      rw [pow_succ]
      ring
    have hcast : ((k + 1 : ℕ) : ℤ) = (k : ℤ) + 1 := by
      push_cast
      ring
    refine ⟨(2 * T + 1) * a + 2 * (pellPair T k).2 + 2 * (-1) ^ k,
      2 * T * a + (2 * T + 1) * b + 4 * (-1) ^ k * ((k : ℤ) + 1), ?_, ?_⟩
    · rw [pellPair_succ_fst, hpow]
      linear_combination (2 * T + 1) * ha
    · rw [pellPair_succ_snd, hpow, hcast]
      linear_combination 2 * T * ha + (2 * T + 1) * hb

end GoormaghtighGapTwoOdd

namespace GoormaghtighGapTwoOdd

/- ============================================================
   Segment 2: odd-step transformation formula and the quotient
   identity.  The quotient sequence is itself a Pell pair with
   parameter s = T * (pellA T m)^2.
   ============================================================ -/

theorem pellStep_iterate_one (T : ℤ) (z : ℤ × ℤ) :
    (pellStep T)^[1] z = pellStep T z := by
  simp [Function.iterate_succ_apply']

theorem pellStep_iterate_two (T : ℤ) (z : ℤ × ℤ) :
    (pellStep T)^[2] z = pellStep T (pellStep T z) := by
  simp [Function.iterate_succ_apply']

/-- Odd-step transformation: `pellStep T^[2k+1]` is the matrix
    `[[2*T*A^2+1, 2*(T+1)*A*W], [2*T*A*W, 2*T*A^2+1]]`
    where `(A, W) = pellPair T k`. -/
theorem pellStep_iterate_odd (T : ℤ) (k : ℕ) (U V : ℤ) :
    (pellStep T)^[2 * k + 1] (U, V) =
      ((2 * T * (pellPair T k).1 ^ 2 + 1) * U
          + 2 * (T + 1) * (pellPair T k).1 * (pellPair T k).2 * V,
        2 * T * (pellPair T k).1 * (pellPair T k).2 * U
          + (2 * T * (pellPair T k).1 ^ 2 + 1) * V) := by
  induction k with
  | zero =>
    rw [show 2 * 0 + 1 = 1 from rfl, pellStep_iterate_one, Prod.ext_iff]
    constructor
    · rw [pellPair_zero_fst, pellPair_zero_snd]
      show (2 * T + 1) * U + 2 * (T + 1) * V
          = (2 * T * 1 ^ 2 + 1) * U + 2 * (T + 1) * 1 * 1 * V
      ring
    · rw [pellPair_zero_fst, pellPair_zero_snd]
      show 2 * T * U + (2 * T + 1) * V
          = 2 * T * 1 * 1 * U + (2 * T * 1 ^ 2 + 1) * V
      ring
  | succ k ih =>
    have hinv := pellPair_invariant T k
    rw [show 2 * (k + 1) + 1 = 2 + (2 * k + 1) by omega,
      Function.iterate_add_apply, ih, pellStep_iterate_two, Prod.ext_iff]
    constructor
    · rw [pellPair_succ_fst, pellPair_succ_snd]
      show (2 * T + 1)
            * ((2 * T + 1)
                * ((2 * T * (pellPair T k).1 ^ 2 + 1) * U
                    + 2 * (T + 1) * (pellPair T k).1 * (pellPair T k).2 * V)
              + 2 * (T + 1)
                * (2 * T * (pellPair T k).1 * (pellPair T k).2 * U
                    + (2 * T * (pellPair T k).1 ^ 2 + 1) * V))
          + 2 * (T + 1)
            * (2 * T
                * ((2 * T * (pellPair T k).1 ^ 2 + 1) * U
                    + 2 * (T + 1) * (pellPair T k).1 * (pellPair T k).2 * V)
              + (2 * T + 1)
                * (2 * T * (pellPair T k).1 * (pellPair T k).2 * U
                    + (2 * T * (pellPair T k).1 ^ 2 + 1) * V))
        = (2 * T
              * ((2 * T + 1) * (pellPair T k).1
                  + 2 * (T + 1) * (pellPair T k).2) ^ 2 + 1) * U
            + 2 * (T + 1)
              * ((2 * T + 1) * (pellPair T k).1
                  + 2 * (T + 1) * (pellPair T k).2)
              * (2 * T * (pellPair T k).1 + (2 * T + 1) * (pellPair T k).2)
              * V
      linear_combination
        (4 * (T + 1) * (2 * T * U + 2 * T * V + V)) * hinv
    · rw [pellPair_succ_fst, pellPair_succ_snd]
      show 2 * T
            * ((2 * T + 1)
                * ((2 * T * (pellPair T k).1 ^ 2 + 1) * U
                    + 2 * (T + 1) * (pellPair T k).1 * (pellPair T k).2 * V)
              + 2 * (T + 1)
                * (2 * T * (pellPair T k).1 * (pellPair T k).2 * U
                    + (2 * T * (pellPair T k).1 ^ 2 + 1) * V))
          + (2 * T + 1)
            * (2 * T
                * ((2 * T * (pellPair T k).1 ^ 2 + 1) * U
                    + 2 * (T + 1) * (pellPair T k).1 * (pellPair T k).2 * V)
              + (2 * T + 1)
                * (2 * T * (pellPair T k).1 * (pellPair T k).2 * U
                    + (2 * T * (pellPair T k).1 ^ 2 + 1) * V))
        = 2 * T
              * ((2 * T + 1) * (pellPair T k).1
                  + 2 * (T + 1) * (pellPair T k).2)
              * (2 * T * (pellPair T k).1 + (2 * T + 1) * (pellPair T k).2)
              * U
            + (2 * T
                * ((2 * T + 1) * (pellPair T k).1
                    + 2 * (T + 1) * (pellPair T k).2) ^ 2 + 1) * V
      linear_combination (4 * T * (2 * T * U + 2 * T * V + U + 2 * V)) * hinv

/-- Quotient identity: for odd `m`, the pair at index `j*m + (m-1)/2`
    is `(pellA T m * U_j(s), pellW T m * V_j(s))` with
    `s = T * (pellA T m)^2`. -/
theorem pellPair_mul_odd (T : ℤ) {m : ℕ} (hm : Odd m) (j : ℕ) :
    pellPair T (j * m + (m - 1) / 2) =
      (pellA T m * (pellPair (T * (pellA T m) ^ 2) j).1,
        pellW T m * (pellPair (T * (pellA T m) ^ 2) j).2) := by
  obtain ⟨k, rfl⟩ := hm
  rw [pellA_two_mul_add_one, pellW_two_mul_add_one,
    show (2 * k + 1 - 1) / 2 = k by omega]
  induction j with
  | zero =>
    rw [Prod.ext_iff]
    constructor <;> simp [pellPair_zero]
  | succ j ih =>
    have hinv := pellPair_invariant T k
    rw [show (j + 1) * (2 * k + 1) + k = (j * (2 * k + 1) + k) + (2 * k + 1)
        by ring,
      pellPair_add, ih, pellStep_iterate_odd, Prod.ext_iff]
    constructor
    · rw [pellPair_succ_fst]
      show (2 * T * (pellPair T k).1 ^ 2 + 1)
            * ((pellPair T k).1
                * (pellPair (T * (pellPair T k).1 ^ 2) j).1)
          + 2 * (T + 1) * (pellPair T k).1 * (pellPair T k).2
            * ((pellPair T k).2
                * (pellPair (T * (pellPair T k).1 ^ 2) j).2)
        = (pellPair T k).1
            * ((2 * (T * (pellPair T k).1 ^ 2) + 1)
                * (pellPair (T * (pellPair T k).1 ^ 2) j).1
              + 2 * (T * (pellPair T k).1 ^ 2 + 1)
                * (pellPair (T * (pellPair T k).1 ^ 2) j).2)
      linear_combination
        (-2 * (pellPair T k).1
          * (pellPair (T * (pellPair T k).1 ^ 2) j).2) * hinv
    · rw [pellPair_succ_snd]
      show 2 * T * (pellPair T k).1 * (pellPair T k).2
            * ((pellPair T k).1
                * (pellPair (T * (pellPair T k).1 ^ 2) j).1)
          + (2 * T * (pellPair T k).1 ^ 2 + 1)
            * ((pellPair T k).2
                * (pellPair (T * (pellPair T k).1 ^ 2) j).2)
        = (pellPair T k).2
            * (2 * (T * (pellPair T k).1 ^ 2)
                * (pellPair (T * (pellPair T k).1 ^ 2) j).1
              + (2 * (T * (pellPair T k).1 ^ 2) + 1)
                * (pellPair (T * (pellPair T k).1 ^ 2) j).2)
      ring

/-- Corollary used downstream: for odd `p` and `m`,
    `pellW T (p*m) = pellW T m * quotient`, where the quotient is the
    second coordinate of `pellPair (T * (pellA T m)^2) ((p-1)/2)`. -/
theorem pellW_mul_odd (T : ℤ) {p m : ℕ} (hp : Odd p) (hm : Odd m) :
    pellW T (p * m)
      = pellW T m * (pellPair (T * (pellA T m) ^ 2) ((p - 1) / 2)).2 := by
  obtain ⟨j, rfl⟩ := hp
  obtain ⟨k, rfl⟩ := hm
  have hidx : (2 * j + 1) * (2 * k + 1)
      = 2 * (j * (2 * k + 1) + k) + 1 := by ring
  have h1 := congrArg Prod.snd
    (pellPair_mul_odd T (m := 2 * k + 1) ⟨k, rfl⟩ j)
  rw [show (2 * k + 1 - 1) / 2 = k by omega] at h1
  rw [show (2 * j + 1 - 1) / 2 = j by omega, hidx,
    pellW_two_mul_add_one T (j * (2 * k + 1) + k)]
  exact h1

end GoormaghtighGapTwoOdd

namespace GoormaghtighGapTwoOdd

/- ============================================================
   Segment 3: Taylor expansion in the parameter at s = -1,
   existential form.  Corrected coefficient (Round 9 audit):
   3*hV = 2*(-1)^(j+1)*(2j+1)*j*(j+1).
   Witnesses derived algebraically (sympy) before writing:
   hV' = (-1)^j*(4j^2+8j+4) - hV,
   rU' = 2*hU + 2*hV - rU + (s+1)*(2*rU + 2*rV),
   rV' = 2*hU + 2*hV - 2*rU - rV + (s+1)*(2*rU + 2*rV),
   where hU = (-1)^(j+1) * (2j(j+1)).
   ============================================================ -/

theorem pellPair_taylor (s : ℤ) (j : ℕ) :
    ∃ hV rU rV : ℤ,
      (pellPair s j).1
          = (-1) ^ j
            + (-1) ^ (j + 1) * (2 * (j : ℤ) * ((j : ℤ) + 1)) * (s + 1)
            + (s + 1) ^ 2 * rU ∧
        (pellPair s j).2
          = (-1) ^ j * (2 * (j : ℤ) + 1) + hV * (s + 1)
            + (s + 1) ^ 2 * rV ∧
        3 * hV
          = 2 * (-1) ^ (j + 1) * (2 * (j : ℤ) + 1) * (j : ℤ) * ((j : ℤ) + 1) := by
  induction j with
  | zero =>
    refine ⟨0, 0, 0, by simp [pellPair_zero], by simp [pellPair_zero],
      by simp⟩
  | succ j ih =>
    obtain ⟨hV, rU, rV, hUeq, hVeq, h3⟩ := ih
    have hpow : (-1 : ℤ) ^ (j + 1) = -(-1) ^ j := by
      rw [pow_succ]
      ring
    have hpow2 : (-1 : ℤ) ^ (j + 1 + 1) = (-1) ^ j := by
      rw [pow_succ, pow_succ]
      ring
    have hcast : ((j + 1 : ℕ) : ℤ) = (j : ℤ) + 1 := by
      push_cast
      ring
    rw [hpow] at hUeq h3
    refine ⟨(-1) ^ j * (4 * (j : ℤ) ^ 2 + 8 * (j : ℤ) + 4) - hV,
      2 * ((-1) ^ (j + 1) * (2 * (j : ℤ) * ((j : ℤ) + 1))) + 2 * hV - rU
        + (s + 1) * (2 * rU + 2 * rV),
      2 * ((-1) ^ (j + 1) * (2 * (j : ℤ) * ((j : ℤ) + 1))) + 2 * hV
        - 2 * rU - rV + (s + 1) * (2 * rU + 2 * rV), ?_, ?_, ?_⟩
    · rw [pellPair_succ_fst, hpow, hpow2, hcast]
      linear_combination (2 * s + 1) * hUeq + 2 * (s + 1) * hVeq
    · rw [pellPair_succ_snd, hpow, hcast]
      linear_combination 2 * s * hUeq + (2 * s + 1) * hVeq
    · rw [hpow2, hcast]
      linear_combination -h3

end GoormaghtighGapTwoOdd

namespace GoormaghtighGapTwoOdd

/- ============================================================
   Segment 4: quotient bounds, cancellation, iteration, LTE
   corollaries (upper bound, dvd-not-dvd form).  Valuation API:
   multiplicity (present with identical names in the v4.33.1
   submission pin and in newer Mathlib); padicValNat avoided.
   ============================================================ -/

/-- Cancellation: if `p^(b+a) ∣ x * Q` but `¬ p^(b+1) ∣ Q`, then
    `p^a ∣ x`.  Proved once via multiplicity, used at every
    iteration step. -/
theorem pow_dvd_of_mul_not_pow_dvd {p : ℕ} (hp : p.Prime) {b a x Q : ℕ}
    (hx : x ≠ 0) (hQ : Q ≠ 0) (hnot : ¬ p ^ (b + 1) ∣ Q)
    (hdvd : p ^ (b + a) ∣ x * Q) : p ^ a ∣ x := by
  have hfin : FiniteMultiplicity p (x * Q) :=
    Nat.finiteMultiplicity_iff.mpr
      ⟨hp.one_lt.ne', Nat.pos_of_ne_zero (mul_ne_zero hx hQ)⟩
  have hle : b + a ≤ multiplicity p (x * Q) :=
    hfin.le_multiplicity_of_pow_dvd hdvd
  rw [multiplicity_mul hp.prime hfin] at hle
  have hQle : multiplicity p Q ≤ b := by
    by_contra h
    push Not at h
    exact hnot (pow_dvd_of_le_multiplicity h)
  exact pow_dvd_of_le_multiplicity (by omega)

/-- If `p ∣ T + 1` and `p ∤ m` (m odd), then `p ∤ pellW T m`,
    from the pair congruence. -/
theorem not_dvd_pellW_of_not_dvd {T : ℤ} {p m : ℕ} (hpT : (p : ℤ) ∣ T + 1)
    (hm : Odd m) (hpm : ¬ p ∣ m) : ¬ (p : ℤ) ∣ pellW T m := by
  obtain ⟨k, rfl⟩ := hm
  rw [pellW_two_mul_add_one]
  obtain ⟨a, b, ha, hb⟩ := pellPair_congr T k
  intro hdvd
  have h1 : (p : ℤ) ∣ (-1) ^ k * (2 * (k : ℤ) + 1) := by
    have heq : (-1) ^ k * (2 * (k : ℤ) + 1)
        = (pellPair T k).2 - (T + 1) * b := by linarith [hb]
    rw [heq]
    exact dvd_sub hdvd (hpT.mul_right b)
  obtain ⟨c, hc⟩ := h1
  have he : ((-1 : ℤ) ^ k) ^ 2 = 1 := by
    rw [pow_right_comm]
    norm_num
  have h2 : (p : ℤ) ∣ (2 * (k : ℤ) + 1) := by
    refine ⟨(-1) ^ k * c, ?_⟩
    linear_combination (-1) ^ k * hc - (2 * (k : ℤ) + 1) * he
  have h3 : p ∣ 2 * k + 1 := by
    have hcast : ((2 * k + 1 : ℕ) : ℤ) = 2 * (k : ℤ) + 1 := by
      push_cast
      ring
    rw [← hcast] at h2
    exact_mod_cast h2
  exact hpm h3

/-- Quotient bound for `p >= 5`: `¬ p^2 ∣ Q_m` for every odd `m`,
    where `Q_m` is the quotient in `pellW_mul_odd`.  Taylor at
    `s = -1`: `Q_m = (-1)^j * p + hV * (s+1) + (s+1)^2 * rV` with
    `p ∣ hV` (corrected coefficient) and `p ∣ s + 1`. -/
theorem not_pow_sq_dvd_quotient_ge_five {T : ℤ} {p m : ℕ}
    (hp : p.Prime) (hp5 : 5 ≤ p) (hm : Odd m) (hpT : (p : ℤ) ∣ T + 1) :
    ¬ p ^ 2 ∣ ((pellPair (T * (pellA T m) ^ 2) ((p - 1) / 2)).2).natAbs := by
  have hpodd : Odd p := hp.odd_of_ne_two (by omega)
  obtain ⟨j, hj⟩ := hpodd
  rw [show (p - 1) / 2 = j by omega]
  have hpj : (p : ℤ) = 2 * (j : ℤ) + 1 := by
    rw [hj]
    push_cast
    ring
  have hinv : T * (pellA T m) ^ 2 + 1 = (T + 1) * (pellW T m) ^ 2 :=
    pellPair_invariant T ((m - 1) / 2)
  have hδ : (p : ℤ) ∣ T * (pellA T m) ^ 2 + 1 := by
    rw [hinv]
    exact hpT.mul_right _
  obtain ⟨hV, rU, rV, hUeq, hVeq, h3⟩ :=
    pellPair_taylor (T * (pellA T m) ^ 2) j
  rw [← hpj] at hVeq h3
  have hp_dvd_hV : (p : ℤ) ∣ hV := by
    have hpZ : Prime (p : ℤ) := Nat.prime_iff_prime_int.mp hp
    have h3dvd : (p : ℤ) ∣ 3 * hV := by
      rw [h3]
      exact ⟨2 * (-1) ^ (j + 1) * (j : ℤ) * ((j : ℤ) + 1), by ring⟩
    rcases hpZ.dvd_or_dvd h3dvd with h | h
    · have hle := Int.le_of_dvd (by norm_num : (0 : ℤ) < 3) h
      have hp5Z : (5 : ℤ) ≤ (p : ℤ) := by exact_mod_cast hp5
      linarith
    · exact h
  intro hdvd
  have hdvdZ : (p : ℤ) ^ 2
      ∣ (pellPair (T * (pellA T m) ^ 2) j).2 := by
    exact_mod_cast Int.natCast_dvd.mpr hdvd
  have hterm1 : (p : ℤ) ^ 2
      ∣ hV * (T * (pellA T m) ^ 2 + 1) := by
    rw [pow_two]
    exact mul_dvd_mul hp_dvd_hV hδ
  have hterm2 : (p : ℤ) ^ 2
      ∣ (T * (pellA T m) ^ 2 + 1) ^ 2 * rV :=
    Dvd.dvd.mul_right (pow_dvd_pow_of_dvd hδ 2) rV
  have hmain : (p : ℤ) ^ 2 ∣ (-1) ^ j * (p : ℤ) := by
    have heq : (-1) ^ j * (p : ℤ)
        = (pellPair (T * (pellA T m) ^ 2) j).2
          - hV * (T * (pellA T m) ^ 2 + 1)
          - (T * (pellA T m) ^ 2 + 1) ^ 2 * rV := by
      linarith [hVeq]
    rw [heq]
    exact dvd_sub (dvd_sub hdvdZ hterm1) hterm2
  obtain ⟨c, hc⟩ := hmain
  have he : ((-1 : ℤ) ^ j) ^ 2 = 1 := by
    rw [pow_right_comm]
    norm_num
  have hpp : (p : ℤ) ^ 2 ∣ (p : ℤ) := by
    refine ⟨(-1) ^ j * c, ?_⟩
    linear_combination (-1) ^ j * hc - (p : ℤ) * he
  have hppos : (0 : ℤ) < (p : ℤ) := by exact_mod_cast hp.pos
  have hle := Int.le_of_dvd hppos hpp
  have hp5Z : (5 : ℤ) ≤ (p : ℤ) := by exact_mod_cast hp5
  nlinarith [hle, hp5Z, hppos]

end GoormaghtighGapTwoOdd

namespace GoormaghtighGapTwoOdd

/- Segment 4b: the prime 3.  Period argument modulo 4*T+1
   (do not simplify: W_3 ∣ W_m^2 - 1 is load-bearing, it carries
   the possibly large v_3(W_3) through the first quotient step). -/

theorem pellPair_snd_recurrence (T : ℤ) (k : ℕ) :
    (pellPair T (k + 2)).2
      = (4 * T + 2) * (pellPair T (k + 1)).2 - (pellPair T k).2 := by
  rw [show k + 2 = (k + 1) + 1 by omega, pellPair_succ_snd,
    pellPair_succ_fst, pellPair_succ_snd]
  ring

theorem pellPair_snd_add_three_dvd (T : ℤ) (k : ℕ) :
    (4 * T + 1) ∣ (pellPair T (k + 3)).2 + (pellPair T k).2 := by
  have h1 : (pellPair T (k + 3)).2
      = (4 * T + 2) * (pellPair T (k + 2)).2 - (pellPair T (k + 1)).2 :=
    pellPair_snd_recurrence T (k + 1)
  have h2 := pellPair_snd_recurrence T k
  refine ⟨(pellPair T (k + 2)).2 + (pellPair T (k + 1)).2, ?_⟩
  linear_combination h1 + h2

theorem dvd_pellPair_snd_sq_sub_one {T : ℤ} {k : ℕ} (hk : k % 3 ≠ 1) :
    (4 * T + 1) ∣ (pellPair T k).2 ^ 2 - 1 := by
  revert hk
  induction k using Nat.strong_induction_on with
  | _ k ih =>
    intro hk
    by_cases hk3 : k < 3
    · have hk02 : k = 0 ∨ k = 2 := by omega
      rcases hk02 with rfl | rfl
      · simp [pellPair_zero]
      · have hV2 : (pellPair T 2).2 = 16 * T ^ 2 + 12 * T + 1 := by
          rw [show (2 : ℕ) = 1 + 1 from rfl, pellPair_succ_snd,
            show (1 : ℕ) = 0 + 1 from rfl, pellPair_succ_fst,
            pellPair_succ_snd, pellPair_zero_fst, pellPair_zero_snd]
          ring
        refine ⟨64 * T ^ 3 + 80 * T ^ 2 + 24 * T, ?_⟩
        rw [hV2]
        ring
    · have hk3' : 3 ≤ k := by omega
      obtain ⟨a, ha⟩ := ih (k - 3) (by omega) (by omega)
      obtain ⟨b, hb⟩ := pellPair_snd_add_three_dvd T (k - 3)
      rw [show k - 3 + 3 = k by omega] at hb
      refine ⟨a + ((pellPair T k).2 - (pellPair T (k - 3)).2) * b, ?_⟩
      linear_combination
        ha + ((pellPair T k).2 - (pellPair T (k - 3)).2) * hb

/-- Quotient bound for `p = 3`, first step (`3 ∤ m`):
    `¬ 3^(v+1) ∣ Q_m` where `v = multiplicity 3 (pellW T 3).natAbs`.
    Via `Q_m = (4*T+1) * (1 + 4*(T+1)*z)` with bracket `≡ 1 mod 3`. -/
theorem not_pow_dvd_quotient_three {T : ℤ} (hT : 0 ≤ T) {m : ℕ}
    (hm : Odd m) (h3T : (3 : ℤ) ∣ T + 1) (h3m : ¬ 3 ∣ m) :
    ¬ 3 ^ (multiplicity 3 (pellW T 3).natAbs + 1)
      ∣ ((pellPair (T * (pellA T m) ^ 2) 1).2).natAbs := by
  obtain ⟨k, rfl⟩ := hm
  have hk3 : k % 3 ≠ 1 := by omega
  obtain ⟨z, hz⟩ := dvd_pellPair_snd_sq_sub_one (T := T) hk3
  have hinv : T * (pellA T (2 * k + 1)) ^ 2 + 1
      = (T + 1) * (pellW T (2 * k + 1)) ^ 2 :=
    pellPair_invariant T ((2 * k + 1 - 1) / 2)
  rw [pellW_two_mul_add_one] at hinv
  have hQ : (pellPair (T * (pellA T (2 * k + 1)) ^ 2) 1).2
      = 4 * (T * (pellA T (2 * k + 1)) ^ 2) + 1 := by
    rw [show (1 : ℕ) = 0 + 1 from rfl, pellPair_succ_snd,
      pellPair_zero_fst, pellPair_zero_snd]
    ring
  have hQform : (pellPair (T * (pellA T (2 * k + 1)) ^ 2) 1).2
      = (4 * T + 1) * (1 + 4 * (T + 1) * z) := by
    rw [hQ]
    linear_combination 4 * hinv + 4 * (T + 1) * hz
  set B : ℤ := 1 + 4 * (T + 1) * z with hBdef
  have hB3 : ¬ (3 : ℤ) ∣ B := by
    intro hdvd
    have h1 : (3 : ℤ) ∣ (1 : ℤ) := by
      have heq : (1 : ℤ) = B - 4 * (T + 1) * z := by
        rw [hBdef]
        ring
      rw [heq]
      refine dvd_sub hdvd ?_
      obtain ⟨c, hc⟩ := h3T
      exact ⟨4 * c * z, by rw [hc]; ring⟩
    have hle := Int.le_of_dvd (by norm_num : (0 : ℤ) < 1) h1
    norm_num at hle
  have hBnat : ¬ 3 ∣ B.natAbs := by
    intro hdvd
    apply hB3
    exact_mod_cast Int.natCast_dvd.mpr hdvd
  have hBne : B.natAbs ≠ 0 := by
    intro h0
    apply hBnat
    rw [h0]
    exact dvd_zero 3
  have hW3 : pellW T 3 = 4 * T + 1 := pellW_three T
  have hW3ne : (4 * T + 1).natAbs ≠ 0 := by
    rw [ne_eq, Int.natAbs_eq_zero]
    omega
  intro hdvd
  rw [hW3, hQform, Int.natAbs_mul] at hdvd
  have hnot : ¬ 3 ^ (multiplicity 3 (4 * T + 1).natAbs + 1)
      ∣ (4 * T + 1).natAbs := by
    intro h
    have hfin : FiniteMultiplicity 3 (4 * T + 1).natAbs :=
      Nat.finiteMultiplicity_iff.mpr
        ⟨by norm_num, Nat.pos_of_ne_zero hW3ne⟩
    have hle := hfin.le_multiplicity_of_pow_dvd h
    omega
  have h3dvd : 3 ^ 1 ∣ B.natAbs :=
    pow_dvd_of_mul_not_pow_dvd (by norm_num) hBne hW3ne hnot
      (by rwa [mul_comm ((4 * T + 1).natAbs) B.natAbs] at hdvd)
  rw [pow_one] at h3dvd
  exact hBnat h3dvd

/-- Quotient bound for `p = 3`, later steps (`3 ∣ m`):
    `¬ 9 ∣ Q_m`, since `Q_m = 4*(T+1)*W_m^2 - 3` with `3 ∣ W_m`
    and `3 ∣ T + 1`, so `Q_m ≡ -3 [ZMOD 9]`. -/
theorem not_nine_dvd_quotient_three {T : ℤ} {m : ℕ} (hm : Odd m)
    (h3T : (3 : ℤ) ∣ T + 1) (h3m : 3 ∣ m) :
    ¬ 9 ∣ ((pellPair (T * (pellA T m) ^ 2) 1).2).natAbs := by
  obtain ⟨k, rfl⟩ := hm
  have hinv : T * (pellA T (2 * k + 1)) ^ 2 + 1
      = (T + 1) * (pellW T (2 * k + 1)) ^ 2 :=
    pellPair_invariant T ((2 * k + 1 - 1) / 2)
  rw [pellW_two_mul_add_one] at hinv
  have hQ : (pellPair (T * (pellA T (2 * k + 1)) ^ 2) 1).2
      = 4 * (T * (pellA T (2 * k + 1)) ^ 2) + 1 := by
    rw [show (1 : ℕ) = 0 + 1 from rfl, pellPair_succ_snd,
      pellPair_zero_fst, pellPair_zero_snd]
    ring
  have hQform : (pellPair (T * (pellA T (2 * k + 1)) ^ 2) 1).2
      = 4 * (T + 1) * (pellPair T k).2 ^ 2 - 3 := by
    rw [hQ]
    linear_combination 4 * hinv
  have h3W : (3 : ℤ) ∣ (pellPair T k).2 := by
    obtain ⟨a, b, ha, hb⟩ := pellPair_congr T k
    have h3mZ : (3 : ℤ) ∣ (2 * (k : ℤ) + 1) := by
      have hcast : ((2 * k + 1 : ℕ) : ℤ) = 2 * (k : ℤ) + 1 := by
        push_cast
        ring
      rw [← hcast]
      exact_mod_cast h3m
    rw [hb]
    exact dvd_add (Dvd.dvd.mul_left h3mZ _) (h3T.mul_right b)
  have h27 : (27 : ℤ) ∣ 4 * (T + 1) * (pellPair T k).2 ^ 2 := by
    have h9 : (9 : ℤ) ∣ (pellPair T k).2 ^ 2 := by
      rw [pow_two]
      exact mul_dvd_mul h3W h3W
    have h := mul_dvd_mul h3T h9
    have heq : (3 : ℤ) * 9 = 27 := by norm_num
    rw [heq] at h
    have h' := Dvd.dvd.mul_left h 4
    rwa [← mul_assoc] at h'
  intro hdvd
  have hdvdZ : (9 : ℤ)
      ∣ (pellPair (T * (pellA T (2 * k + 1)) ^ 2) 1).2 := by
    exact_mod_cast Int.natCast_dvd.mpr hdvd
  have h9term : (9 : ℤ) ∣ 4 * (T + 1) * (pellPair T k).2 ^ 2 :=
    dvd_trans ⟨3, by norm_num⟩ h27
  have h93 : (9 : ℤ) ∣ (3 : ℤ) := by
    have heq : (3 : ℤ)
        = 4 * (T + 1) * (pellPair T k).2 ^ 2
          - (pellPair (T * (pellA T (2 * k + 1)) ^ 2) 1).2 := by
      rw [hQform]
      ring
    rw [heq]
    exact dvd_sub h9term hdvdZ
  have hle := Int.le_of_dvd (by norm_num : (0 : ℤ) < 3) h93
  norm_num at hle

end GoormaghtighGapTwoOdd

namespace GoormaghtighGapTwoOdd

/- Segment 4c: abstract iteration and the two LTE corollaries.
   First step carries the bound b (b = 1 for p >= 5,
   b = v_3(W_3) for p = 3); later steps add exactly one. -/

theorem not_pow_dvd_pellW_pow_mul {T : ℤ} (hT : 0 ≤ T)
    {p b m₀ : ℕ} (hp : p.Prime) (hpodd : Odd p) (hpT : (p : ℤ) ∣ T + 1)
    (hm₀ : Odd m₀) (hpm₀ : ¬ p ∣ m₀)
    (Q : ℕ → ℕ)
    (hquot : ∀ m, Odd m → (pellW T (p * m)).natAbs
      = (pellW T m).natAbs * Q m)
    (hQpos : ∀ m, Odd m → Q m ≠ 0)
    (hfirst : ¬ p ^ (b + 1) ∣ Q m₀)
    (hlater : ∀ m, Odd m → p ∣ m → ¬ p ^ 2 ∣ Q m) :
    ∀ a, 1 ≤ a → ¬ p ^ (b + a) ∣ (pellW T (p ^ a * m₀)).natAbs := by
  intro a
  induction a with
  | zero =>
    intro h
    omega
  | succ a ih =>
    intro ha
    by_cases ha0 : a = 0
    · subst ha0
      rw [show b + (0 + 1) = b + 1 from rfl,
        show p ^ (0 + 1) * m₀ = p * m₀ by simp]
      intro hdvd
      rw [hquot m₀ hm₀] at hdvd
      have hWne : (pellW T m₀).natAbs ≠ 0 := by
        rw [ne_eq, Int.natAbs_eq_zero]
        exact ne_of_gt (pellW_pos hT m₀)
      have hpdvd : p ^ 1 ∣ (pellW T m₀).natAbs :=
        pow_dvd_of_mul_not_pow_dvd hp hWne (hQpos m₀ hm₀) hfirst hdvd
      rw [pow_one] at hpdvd
      have hpdvdZ : (p : ℤ) ∣ pellW T m₀ :=
        Int.natCast_dvd.mpr hpdvd
      exact not_dvd_pellW_of_not_dvd hpT hm₀ hpm₀ hpdvdZ
    · have ih' := ih (by omega)
      intro hdvd
      have hmodd : Odd (p ^ a * m₀) := (hpodd.pow).mul hm₀
      have hpdm : p ∣ p ^ a * m₀ :=
        Dvd.dvd.mul_right (dvd_pow_self p ha0) m₀
      have hidx : p ^ (a + 1) * m₀ = p * (p ^ a * m₀) := by
        rw [pow_succ]
        ring
      rw [hidx, hquot (p ^ a * m₀) hmodd,
        show b + (a + 1) = 1 + (b + a) by omega] at hdvd
      have hWne : (pellW T (p ^ a * m₀)).natAbs ≠ 0 := by
        rw [ne_eq, Int.natAbs_eq_zero]
        exact ne_of_gt (pellW_pos hT _)
      have hcontra : p ^ (b + a) ∣ (pellW T (p ^ a * m₀)).natAbs :=
        pow_dvd_of_mul_not_pow_dvd hp hWne (hQpos _ hmodd)
          (hlater _ hmodd hpdm) hdvd
      exact ih' hcontra

/-- LTE upper bound, `p >= 5`: `¬ p^(a+1) ∣ W_{p^a * m₀}`. -/
theorem not_pow_dvd_pellW_ge_five {T : ℤ} (hT : 0 ≤ T)
    {p m₀ : ℕ} (hp : p.Prime) (hp5 : 5 ≤ p) (hpT : (p : ℤ) ∣ T + 1)
    (hm₀ : Odd m₀) (hpm₀ : ¬ p ∣ m₀) :
    ∀ a, 1 ≤ a → ¬ p ^ (a + 1) ∣ (pellW T (p ^ a * m₀)).natAbs := by
  have hpodd : Odd p := hp.odd_of_ne_two (by omega)
  intro a ha
  have h := not_pow_dvd_pellW_pow_mul hT hp hpodd hpT hm₀ hpm₀
    (fun m => ((pellPair (T * (pellA T m) ^ 2) ((p - 1) / 2)).2).natAbs)
    (by
      intro m hm
      rw [pellW_mul_odd T hpodd hm, Int.natAbs_mul])
    (by
      intro m hm
      rw [ne_eq, Int.natAbs_eq_zero]
      exact ne_of_gt
        ((pellPair_pos (mul_nonneg hT (sq_nonneg (pellA T m))) _).2))
    (not_pow_sq_dvd_quotient_ge_five hp hp5 hm₀ hpT)
    (by
      intro m hm hpm
      exact not_pow_sq_dvd_quotient_ge_five hp hp5 hm hpT)
    a ha
  rwa [show 1 + a = a + 1 by omega] at h

/-- LTE upper bound, `p = 3`:
    `¬ 3^(v + a) ∣ W_{3^a * m₀}` with `v = v_3(W_3)`. -/
theorem not_pow_dvd_pellW_three {T : ℤ} (hT : 0 ≤ T)
    {m₀ : ℕ} (h3T : (3 : ℤ) ∣ T + 1)
    (hm₀ : Odd m₀) (h3m₀ : ¬ 3 ∣ m₀) :
    ∀ a, 1 ≤ a
      → ¬ 3 ^ (multiplicity 3 (pellW T 3).natAbs + a)
          ∣ (pellW T (3 ^ a * m₀)).natAbs := by
  intro a ha
  exact not_pow_dvd_pellW_pow_mul (p := 3) hT (by norm_num) ⟨1, rfl⟩ h3T hm₀ h3m₀
    (fun m => ((pellPair (T * (pellA T m) ^ 2) 1).2).natAbs)
    (by
      intro m hm
      have h := pellW_mul_odd T (p := 3) ⟨1, rfl⟩ hm
      rw [show (3 - 1) / 2 = 1 from rfl] at h
      rw [h, Int.natAbs_mul])
    (by
      intro m hm
      rw [ne_eq, Int.natAbs_eq_zero]
      exact ne_of_gt
        ((pellPair_pos (mul_nonneg hT (sq_nonneg (pellA T m))) _).2))
    (not_pow_dvd_quotient_three hT hm₀ h3T h3m₀)
    (by
      intro m hm h3m
      show ¬ 9 ∣ ((pellPair (T * (pellA T m) ^ 2) 1).2).natAbs
      exact not_nine_dvd_quotient_three hm h3T h3m)
    a ha

end GoormaghtighGapTwoOdd

namespace GoormaghtighGapTwoOdd

/- ============================================================
   Segment 5: descent step (ingredients copied from gap2.lean,
   parameter renamed T), classification, growth, size lemma.
   ============================================================ -/

/-- Descent step: a positive solution with `V >= 2` descends to a
    positive solution with smaller `V`, and ascent recovers it. -/
theorem pell_descent_step {T : ℤ} (hT : 1 ≤ T) {U V : ℤ}
    (hU : 1 ≤ U) (hV : 2 ≤ V) (h : T * U ^ 2 - (T + 1) * V ^ 2 = -1) :
    ∃ U' V', 1 ≤ U' ∧ 1 ≤ V' ∧ V' < V
      ∧ T * U' ^ 2 - (T + 1) * V' ^ 2 = -1
      ∧ U = (2 * T + 1) * U' + 2 * (T + 1) * V'
      ∧ V = 2 * T * U' + (2 * T + 1) * V' := by
  have hUV : V < U := by
    by_contra hle
    push Not at hle
    have hsq : U ^ 2 ≤ V ^ 2 := pow_le_pow_left₀ (by linarith) hle 2
    nlinarith [h, hT, hV, hsq, sq_nonneg V]
  set U' : ℤ := (2 * T + 1) * U - 2 * (T + 1) * V with hU'def
  set V' : ℤ := (2 * T + 1) * V - 2 * T * U with hV'def
  have hV'lt : V' < V := by
    rw [hV'def]
    nlinarith [hUV, hT]
  have hV'pos : 0 < V' := by
    have hprod : V' * ((2 * T + 1) * V + 2 * T * U) = V ^ 2 + 4 * T := by
      rw [hV'def]
      linear_combination -4 * T * h
    have hsum : 0 < (2 * T + 1) * V + 2 * T * U := by
      nlinarith [hT, hU, hV]
    by_contra hle
    push Not at hle
    have hnonpos : V' * ((2 * T + 1) * V + 2 * T * U) ≤ 0 :=
      mul_nonpos_of_nonpos_of_nonneg hle hsum.le
    nlinarith [hprod, hnonpos, hT, sq_nonneg V]
  have hU'pos : 0 < U' := by
    by_contra hle
    push Not at hle
    set Δ : ℤ := 2 * (T + 1) * V - (2 * T + 1) * U with hΔdef
    have hΔ : 0 ≤ Δ := by
      rw [hΔdef]
      rw [hU'def] at hle
      linarith
    have hident : Δ * (2 * (T + 1) * V + (2 * T + 1) * U)
        = 4 * (T + 1) - U ^ 2 := by
      rw [hΔdef]
      linear_combination -4 * (T + 1) * h
    have hsum : 0 < 2 * (T + 1) * V + (2 * T + 1) * U := by
      nlinarith [hT, hU, hV]
    rcases eq_or_lt_of_le hΔ with hΔ0 | hΔpos
    · have hU2 : U ^ 2 = 4 * (T + 1) := by
        have htmp := hident
        rw [← hΔ0] at htmp
        simp at htmp
        linarith
      have hdvd : (T + 1) ∣ (1 : ℤ) := by
        refine ⟨V ^ 2 - 4 * T, ?_⟩
        linear_combination h - T * hU2
      have hle2 := Int.le_of_dvd (by norm_num) hdvd
      linarith
    · have hΔ1 : 1 ≤ Δ := hΔpos
      have hge : 2 * (T + 1) * V + (2 * T + 1) * U
          ≤ Δ * (2 * (T + 1) * V + (2 * T + 1) * U) :=
        le_mul_of_one_le_left hsum.le hΔ1
      nlinarith [hident, hge, hT, hV, hU, sq_nonneg U]
  have heq' : T * U' ^ 2 - (T + 1) * V' ^ 2 = -1 := by
    rw [hU'def, hV'def]
    linear_combination h
  refine ⟨U', V', hU'pos, hV'pos, hV'lt, heq', ?_, ?_⟩ <;>
    rw [hU'def, hV'def] <;> ring

/-- Classification: every positive solution of
    `T*U^2 - (T+1)*V^2 = -1` (T >= 1) is a Pell pair. -/
theorem pell_classification {T : ℤ} (hT : 1 ≤ T) :
    ∀ U V : ℤ, 1 ≤ U → 1 ≤ V → T * U ^ 2 - (T + 1) * V ^ 2 = -1 →
      ∃ k, U = (pellPair T k).1 ∧ V = (pellPair T k).2 := by
  have key : ∀ n : ℕ, ∀ U V : ℤ, V = n + 1 → 1 ≤ U → 1 ≤ V →
      T * U ^ 2 - (T + 1) * V ^ 2 = -1 →
      ∃ k, U = (pellPair T k).1 ∧ V = (pellPair T k).2 := by
    intro n
    induction n using Nat.strong_induction_on with
    | _ n ih =>
      intro U V hVn hU hV h
      by_cases hV1 : V = 1
      · subst hV1
        have hU2 : U ^ 2 = 1 := by
          have hfact : T * (U ^ 2 - 1) = 0 := by linarith
          rcases mul_eq_zero.mp hfact with hT0 | h1
          · linarith
          · linarith
        have hU1 : U = 1 := by nlinarith [hU, hU2, sq_nonneg (U - 1)]
        exact ⟨0, by rw [hU1, pellPair_zero_fst],
          by rw [pellPair_zero_snd]⟩
      · have hV2 : 2 ≤ V := by omega
        obtain ⟨U', V', hU', hV', hV'lt, heq', hUasc, hVasc⟩ :=
          pell_descent_step hT hU hV2 h
        have hn' : V'.toNat - 1 < n := by
          have h1 : V'.toNat < V.toNat := by omega
          have h2 : V.toNat = n + 1 := by
            rw [hVn]
            simp
          omega
        obtain ⟨k', hk'U, hk'V⟩ := ih (V'.toNat - 1) hn' U' V' (by
          have h1 : (1 : ℤ) ≤ V' := hV'
          have h2 : V' = (V'.toNat : ℤ) :=
            (Int.toNat_of_nonneg (by linarith)).symm
          omega) hU' hV' heq'
        refine ⟨k' + 1, ?_, ?_⟩
        · rw [pellPair_succ_fst, ← hk'U, ← hk'V]
          exact hUasc
        · rw [pellPair_succ_snd, ← hk'U, ← hk'V]
          exact hVasc
  intro U V hU hV h
  exact key (V.toNat - 1) U V (by
    have h2 : V = (V.toNat : ℤ) :=
      (Int.toNat_of_nonneg (by linarith)).symm
    omega) hU hV h

/-- Growth: if `y^2 < 2*T + 1` then `y^(2k) < V_k` for `k >= 1`. -/
theorem pow_lt_pellPair_snd {T y : ℤ} (hT : 0 ≤ T) (hy : 0 ≤ y)
    (hgrow : y ^ 2 < 2 * T + 1) {k : ℕ} (hk : 1 ≤ k) :
    y ^ (2 * k) < (pellPair T k).2 := by
  induction k with
  | zero => omega
  | succ k ih =>
    by_cases hk0 : k = 0
    · subst hk0
      have hV1 : (pellPair T 1).2 = 4 * T + 1 := by
        rw [show (1 : ℕ) = 0 + 1 from rfl, pellPair_succ_snd,
          pellPair_zero_fst, pellPair_zero_snd]
        ring
      show y ^ 2 < (pellPair T 1).2
      rw [hV1]
      nlinarith [hgrow, hT]
    · have ih' := ih (by omega)
      have h1 : y ^ 2 * y ^ (2 * k) < (2 * T + 1) * (pellPair T k).2 :=
        mul_lt_mul'' hgrow ih' (pow_nonneg hy 2) (pow_nonneg hy (2 * k))
      rw [show 2 * (k + 1) = 2 + 2 * k by omega, pow_add,
        pellPair_succ_snd]
      have h2 : 0 ≤ 2 * T * (pellPair T k).1 :=
        mul_nonneg (by linarith) (pellPair_pos hT k).1.le
      linarith [h1, h2]

/-- Tight size inequality, division-free form:
    `(2*y^2 + 2*y) * s < 3 * 3^s` for `3 <= y <= s`.
    Tight near y = s = 4 in the weaker form; proved by reducing
    to y = s and induction on s >= 3. -/
theorem three_pow_size {y s : ℕ} (hy : 3 ≤ y) (hys : y ≤ s) :
    (2 * y ^ 2 + 2 * y) * s < 3 * 3 ^ s := by
  have hmono : 2 * y ^ 2 + 2 * y ≤ 2 * s ^ 2 + 2 * s :=
    Nat.add_le_add
      (Nat.mul_le_mul_left 2 (pow_le_pow_left₀ (Nat.zero_le y) hys 2))
      (Nat.mul_le_mul_left 2 hys)
  have hmain : ∀ s : ℕ, 3 ≤ s → (2 * s ^ 2 + 2 * s) * s < 3 * 3 ^ s := by
    intro s hs
    induction s, hs using Nat.le_induction with
    | base => norm_num
    | succ s hs ih =>
      have hsZ : (3 : ℤ) ≤ (s : ℤ) := by exact_mod_cast hs
      have hpoly : (2 * (s + 1) ^ 2 + 2 * (s + 1)) * (s + 1)
          ≤ 3 * ((2 * s ^ 2 + 2 * s) * s) := by
        have hpolyZ : (2 * ((s : ℤ) + 1) ^ 2 + 2 * ((s : ℤ) + 1))
              * ((s : ℤ) + 1)
            ≤ 3 * ((2 * (s : ℤ) ^ 2 + 2 * (s : ℤ)) * (s : ℤ)) := by
          nlinarith [mul_nonneg (show (0 : ℤ) ≤ (s : ℤ) - 3 by linarith)
              (sq_nonneg ((s : ℤ) - 3)),
            sq_nonneg ((s : ℤ) - 3), hsZ]
        exact_mod_cast hpolyZ
      rw [pow_succ]
      have h3ih : 3 * ((2 * s ^ 2 + 2 * s) * s) < 3 * (3 ^ s * 3) := by
        omega
      exact lt_of_le_of_lt hpoly h3ih
  exact lt_of_le_of_lt (Nat.mul_le_mul_right s hmono)
    (hmain s (le_trans hy hys))

end GoormaghtighGapTwoOdd

namespace GoormaghtighGapTwoOdd

/- Segment 6: headline assembly. -/

theorem exists_pow_mul_not_dvd {p ℓ : ℕ} (hp : p.Prime) (hℓ : ℓ ≠ 0) :
    ∃ a m₀, ℓ = p ^ a * m₀ ∧ ¬ p ∣ m₀ ∧ a = multiplicity p ℓ := by
  have hfin : FiniteMultiplicity p ℓ :=
    Nat.finiteMultiplicity_iff.mpr
      ⟨hp.one_lt.ne', Nat.pos_of_ne_zero hℓ⟩
  obtain ⟨m₀, hm₀, hpm₀⟩ := hfin.exists_eq_pow_mul_and_not_dvd
  exact ⟨multiplicity p ℓ, m₀, hm₀, hpm₀, rfl⟩

theorem multiplicity_pos_of_dvd {p n : ℕ} (hp : p.Prime)
    (hdvd : p ∣ n) (hn : n ≠ 0) : 1 ≤ multiplicity p n := by
  have hfin : FiniteMultiplicity p n :=
    Nat.finiteMultiplicity_iff.mpr
      ⟨hp.one_lt.ne', Nat.pos_of_ne_zero hn⟩
  have h := hfin.le_multiplicity_of_pow_dvd (k := 1)
    (by rwa [pow_one])
  exact h

theorem pow_mul_multiplicity_dvd_pow (p y s : ℕ) :
    p ^ (s * multiplicity p y) ∣ y ^ s := by
  have h := pow_dvd_pow_of_dvd (pow_multiplicity_dvd p y) s
  rwa [← pow_mul, mul_comm] at h

end GoormaghtighGapTwoOdd

namespace GoormaghtighGapTwoOdd

/-- **Gap-two odd-odd exclusion**: for odd smaller base `y = 2u+1`
    (`u >= 1`), larger base `x = y + 2`, and odd lengths `2r+1`,
    `2s+1` (`r, s >= 1`), `R_{2r+1}(x) != R_{2s+1}(y)`. -/
theorem gap_two_odd_odd {u r s : ℕ} (hu : 1 ≤ u) (hr : 1 ≤ r)
    (hs : 1 ≤ s) :
    repunit (2 * u + 3) (2 * r + 1) ≠ repunit (2 * u + 1) (2 * s + 1) := by
  intro hrep
  have hxgeom : (2 * u + 2) * repunit (2 * u + 3) (2 * r + 1) + 1
      = (2 * u + 3) ^ (2 * r + 1) := by
    have h1 := sub_one_mul_repunit_add_one (b := 2 * u + 3) (by omega)
      (2 * r + 1)
    have h2 : 2 * u + 3 - 1 = 2 * u + 2 := by omega
    rwa [h2] at h1
  have hygeom : (2 * u) * repunit (2 * u + 1) (2 * s + 1) + 1
      = (2 * u + 1) ^ (2 * s + 1) := by
    have h1 := sub_one_mul_repunit_add_one (b := 2 * u + 1) (by omega)
      (2 * s + 1)
    have h2 : 2 * u + 1 - 1 = 2 * u := by omega
    rwa [h2] at h1
  set T : ℤ := (u : ℤ) * (2 * (u : ℤ) + 3) with hTdef
  have huZ : (1 : ℤ) ≤ (u : ℤ) := by exact_mod_cast hu
  have hT1 : T + 1 = ((u : ℤ) + 1) * (2 * (u : ℤ) + 1) := by
    rw [hTdef]
    ring
  have hTge : 1 ≤ T := by
    rw [hTdef]
    nlinarith [huZ]
  have hTnn : 0 ≤ T := by linarith
  have epow : ∀ z : ℤ, ∀ n : ℕ, z ^ (2 * n + 1) = z * (z ^ n) ^ 2 := by
    intro z n
    rw [pow_succ', show 2 * n = n * 2 from mul_comm 2 n, pow_mul]
  have hxZ : (2 * (u : ℤ) + 2) * (repunit (2 * u + 3) (2 * r + 1) : ℤ) + 1
      = (2 * (u : ℤ) + 3) * ((2 * (u : ℤ) + 3) ^ r) ^ 2 := by
    have hcast := congrArg (fun m : ℕ => (m : ℤ)) hxgeom
    push_cast at hcast
    rw [epow] at hcast
    linear_combination hcast
  have hyZ : (2 * (u : ℤ)) * (repunit (2 * u + 1) (2 * s + 1) : ℤ) + 1
      = (2 * (u : ℤ) + 1) * ((2 * (u : ℤ) + 1) ^ s) ^ 2 := by
    have hcast := congrArg (fun m : ℕ => (m : ℤ)) hygeom
    push_cast at hcast
    rw [epow] at hcast
    linear_combination hcast
  have hRZ : (repunit (2 * u + 3) (2 * r + 1) : ℤ)
      = (repunit (2 * u + 1) (2 * s + 1) : ℤ) := by
    exact_mod_cast hrep
  have hpell : T * ((2 * (u : ℤ) + 3) ^ r) ^ 2
      - (T + 1) * ((2 * (u : ℤ) + 1) ^ s) ^ 2 = -1 := by
    linear_combination
      -(u : ℤ) * hxZ + ((u : ℤ) + 1) * hyZ
        + 2 * (u : ℤ) * ((u : ℤ) + 1) * hRZ
        + (((2 * (u : ℤ) + 3) ^ r) ^ 2 - ((2 * (u : ℤ) + 1) ^ s) ^ 2)
          * hTdef
  have hXge : (1 : ℤ) ≤ (2 * (u : ℤ) + 3) ^ r :=
    one_le_pow₀ (by linarith)
  have hYge : (1 : ℤ) ≤ (2 * (u : ℤ) + 1) ^ s :=
    one_le_pow₀ (by linarith)
  obtain ⟨k, hX, hY⟩ := pell_classification hTge _ _ hXge hYge hpell
  have hY3 : (3 : ℤ) ≤ (2 * (u : ℤ) + 1) ^ s := by
    calc (3 : ℤ) ≤ 2 * (u : ℤ) + 1 := by linarith
      _ = (2 * (u : ℤ) + 1) ^ 1 := by ring
      _ ≤ (2 * (u : ℤ) + 1) ^ s :=
        pow_le_pow_right₀ (by linarith) hs
  have hk1 : 1 ≤ k := by
    by_contra h
    push Not at h
    interval_cases k
    rw [pellPair_zero_snd] at hY
    linarith [hY3, hY]
  have hWℓ : pellW T (2 * k + 1) = (2 * (u : ℤ) + 1) ^ s := by
    rw [pellW_two_mul_add_one, ← hY]
  have hWnat : (pellW T (2 * k + 1)).natAbs = (2 * u + 1) ^ s := by
    have hcast : (((2 * u + 1) ^ s : ℕ) : ℤ) = (2 * (u : ℤ) + 1) ^ s := by
      push_cast
      ring
    rw [hWℓ, ← hcast, Int.natAbs_natCast]
  have hydvdℓ : (2 * u + 1) ∣ 2 * k + 1 := by
    obtain ⟨a, b, ha, hb⟩ := pellPair_congr T k
    have hyT : (2 * (u : ℤ) + 1) ∣ T + 1 := by
      rw [hT1]
      exact Dvd.dvd.mul_left (dvd_refl _) _
    have hyV : (2 * (u : ℤ) + 1) ∣ (pellPair T k).2 := by
      rw [← hY]
      exact dvd_pow_self _ (by omega)
    have h1 : (2 * (u : ℤ) + 1) ∣ (-1) ^ k * (2 * (k : ℤ) + 1) := by
      have heq : (-1) ^ k * (2 * (k : ℤ) + 1)
          = (pellPair T k).2 - (T + 1) * b := by linarith [hb]
      rw [heq]
      exact dvd_sub hyV (hyT.mul_right b)
    obtain ⟨c, hc⟩ := h1
    have he : ((-1 : ℤ) ^ k) ^ 2 = 1 := by
      rw [pow_right_comm]
      norm_num
    have h2 : (2 * (u : ℤ) + 1) ∣ (2 * (k : ℤ) + 1) :=
      ⟨(-1) ^ k * c, by
        linear_combination (-1) ^ k * hc - (2 * (k : ℤ) + 1) * he⟩
    have hcast : ((2 * k + 1 : ℕ) : ℤ) = 2 * (k : ℤ) + 1 := by
      push_cast
      ring
    have hcasty : ((2 * u + 1 : ℕ) : ℤ) = 2 * (u : ℤ) + 1 := by
      push_cast
      ring
    rw [← hcast, ← hcasty] at h2
    exact_mod_cast h2
  have hℓs : 2 * k + 1 ≤ s := by
    have hgrow : (2 * (u : ℤ) + 1) ^ 2 < 2 * T + 1 := by
      rw [hTdef]
      nlinarith [huZ]
    have hlt := pow_lt_pellPair_snd hTnn (by linarith) hgrow hk1
    rw [← hY] at hlt
    have h2k := (pow_lt_pow_iff_right₀
      (show (1 : ℤ) < 2 * (u : ℤ) + 1 by linarith)).mp hlt
    omega
  have hys : 2 * u + 1 ≤ s :=
    le_trans (Nat.le_of_dvd (by omega) hydvdℓ) hℓs
  -- Valuation finish, cheap split on whether 3 divides y.
  by_cases h3y : 3 ∣ 2 * u + 1
  · -- Case 3 ∣ y: use p = 3.
    obtain ⟨a, m₀, hℓeq, h3m₀, haeq⟩ :=
      exists_pow_mul_not_dvd (p := 3) (ℓ := 2 * k + 1) (by norm_num)
        (by omega)
    have hm₀odd : Odd m₀ := by
      have hodd : Odd (2 * k + 1) := ⟨k, rfl⟩
      rw [hℓeq] at hodd
      exact (Nat.odd_mul.mp hodd).2
    have ha1 : 1 ≤ a := by
      rw [haeq]
      exact multiplicity_pos_of_dvd (by norm_num)
        (dvd_trans h3y hydvdℓ) (by omega)
    set e := multiplicity 3 (2 * u + 1) with hedef
    have he1 : 1 ≤ e :=
      multiplicity_pos_of_dvd (by norm_num) h3y (by omega)
    have h3T : (3 : ℤ) ∣ T + 1 := by
      rw [hT1]
      obtain ⟨c, hc⟩ := h3y
      refine ⟨((u : ℤ) + 1) * (c : ℤ), ?_⟩
      have hcast : ((2 * u + 1 : ℕ) : ℤ) = 2 * (u : ℤ) + 1 := by
        push_cast
        ring
      have hcZ : (2 * (u : ℤ) + 1) = 3 * (c : ℤ) := by
        rw [← hcast, hc]
        push_cast
        ring
      rw [hcZ]
      ring
    have hLTE := not_pow_dvd_pellW_three hTnn h3T hm₀odd h3m₀ a ha1
    rw [← hℓeq, hWnat] at hLTE
    have hdvd : 3 ^ (s * e) ∣ (2 * u + 1) ^ s :=
      pow_mul_multiplicity_dvd_pow 3 (2 * u + 1) s
    have hse : s * e + 1
        ≤ multiplicity 3 (pellW T 3).natAbs + a := by
      by_contra h
      push Not at h
      apply hLTE
      refine dvd_trans ?_ hdvd
      refine ⟨3 ^ (s * e - (multiplicity 3 (pellW T 3).natAbs + a)), ?_⟩
      rw [← pow_add]
      congr 1
      omega
    have hW3nat : (pellW T 3).natAbs = 8 * u ^ 2 + 12 * u + 1 := by
      rw [pellW_three, hTdef,
        show 4 * ((u : ℤ) * (2 * (u : ℤ) + 3)) + 1
            = ((8 * u ^ 2 + 12 * u + 1 : ℕ) : ℤ) by
          push_cast
          ring,
        Int.natAbs_natCast]
    have h3v : 3 ^ (multiplicity 3 (pellW T 3).natAbs)
        ≤ (pellW T 3).natAbs :=
      Nat.le_of_dvd (by rw [hW3nat]; omega) (pow_multiplicity_dvd 3 _)
    have h3a : 3 ^ a ≤ 2 * k + 1 := by
      rw [haeq]
      exact Nat.le_of_dvd (by omega) (pow_multiplicity_dvd 3 _)
    have hsize : 3 * 3 ^ (s * e) ≤ (pellW T 3).natAbs * (2 * k + 1) := by
      have h1 : 3 ^ (s * e + 1)
          ≤ 3 ^ (multiplicity 3 (pellW T 3).natAbs + a) :=
        pow_le_pow_right₀ (by norm_num) hse
      rw [pow_add] at h1
      have h2 : 3 ^ (multiplicity 3 (pellW T 3).natAbs) * 3 ^ a
          ≤ (pellW T 3).natAbs * (2 * k + 1) :=
        Nat.mul_le_mul h3v h3a
      have h3 : 3 * 3 ^ (s * e) = 3 ^ (s * e + 1) :=
        (pow_succ' 3 (s * e)).symm
      omega
    have h3s : 3 ^ s ≤ 3 ^ (s * e) :=
      pow_le_pow_right₀ (by norm_num) (by
        calc s = s * 1 := by ring
          _ ≤ s * e := Nat.mul_le_mul_left s he1)
    have hcoeff : (pellW T 3).natAbs
        ≤ 2 * (2 * u + 1) ^ 2 + 2 * (2 * u + 1) := by
      rw [hW3nat]
      have hexp : (2 * u + 1) ^ 2 = 4 * u ^ 2 + 4 * u + 1 := by ring
      omega
    have hfinal : 3 * 3 ^ s ≤ (2 * (2 * u + 1) ^ 2 + 2 * (2 * u + 1)) * s :=
      calc 3 * 3 ^ s ≤ 3 * 3 ^ (s * e) := Nat.mul_le_mul_left 3 h3s
        _ ≤ (pellW T 3).natAbs * (2 * k + 1) := hsize
        _ ≤ (2 * (2 * u + 1) ^ 2 + 2 * (2 * u + 1)) * s :=
          Nat.mul_le_mul hcoeff hℓs
    have hcontra := three_pow_size (y := 2 * u + 1) (by omega) hys
    exact (not_le_of_gt hcontra) hfinal
  · -- Case 3 ∤ y: any prime p ∣ y has p >= 5.
    obtain ⟨p, hpPrime, hpy⟩ :=
      Nat.exists_prime_and_dvd (show 2 * u + 1 ≠ 1 by omega)
    have hp : p.Prime := hpPrime
    have hpne2 : p ≠ 2 := by
      rintro rfl
      obtain ⟨c, hc⟩ := hpy
      omega
    have hpodd : Odd p := hp.odd_of_ne_two hpne2
    obtain ⟨j, hj⟩ := hpodd
    have hpne3 : p ≠ 3 := by
      rintro rfl
      exact h3y hpy
    have hp2le := hp.two_le
    have hp5 : 5 ≤ p := by omega
    have hpT : (p : ℤ) ∣ T + 1 := by
      rw [hT1]
      obtain ⟨c, hc⟩ := hpy
      refine ⟨((u : ℤ) + 1) * (c : ℤ), ?_⟩
      have hcast : ((2 * u + 1 : ℕ) : ℤ) = 2 * (u : ℤ) + 1 := by
        push_cast
        ring
      have hcZ : (2 * (u : ℤ) + 1) = (p : ℤ) * (c : ℤ) := by
        rw [← hcast, hc]
        push_cast
        ring
      rw [hcZ]
      ring
    obtain ⟨a, m₀, hℓeq, hpm₀, haeq⟩ :=
      exists_pow_mul_not_dvd hp (show 2 * k + 1 ≠ 0 by omega)
    have hm₀odd : Odd m₀ := by
      have hodd : Odd (2 * k + 1) := ⟨k, rfl⟩
      rw [hℓeq] at hodd
      exact (Nat.odd_mul.mp hodd).2
    have ha1 : 1 ≤ a := by
      rw [haeq]
      exact multiplicity_pos_of_dvd hp (dvd_trans hpy hydvdℓ) (by omega)
    set e := multiplicity p (2 * u + 1) with hedef
    have he1 : 1 ≤ e := multiplicity_pos_of_dvd hp hpy (by omega)
    have hLTE := not_pow_dvd_pellW_ge_five hTnn hp hp5 hpT hm₀odd hpm₀
      a ha1
    rw [← hℓeq, hWnat] at hLTE
    have hdvd : p ^ (s * e) ∣ (2 * u + 1) ^ s :=
      pow_mul_multiplicity_dvd_pow p (2 * u + 1) s
    have hse : s * e ≤ a := by
      by_contra h
      push Not at h
      apply hLTE
      refine dvd_trans ?_ hdvd
      refine ⟨p ^ (s * e - (a + 1)), ?_⟩
      rw [← pow_add]
      congr 1
      omega
    have hpa : p ^ a ≤ 2 * k + 1 := by
      rw [haeq]
      exact Nat.le_of_dvd (by omega) (pow_multiplicity_dvd p _)
    have hple : p ^ (s * e) ≤ s :=
      le_trans (pow_le_pow_right₀ hp.one_lt.le hse)
        (le_trans hpa hℓs)
    have hgt : s < p ^ (s * e) := by
      calc s < 2 ^ s := Nat.lt_two_pow_self
        _ ≤ 5 ^ s := pow_le_pow_left₀ (by norm_num) (by norm_num) s
        _ ≤ p ^ s := pow_le_pow_left₀ (by norm_num) hp5 s
        _ ≤ p ^ (s * e) := pow_le_pow_right₀ hp.one_lt.le (by
            calc s = s * 1 := by ring
              _ ≤ s * e := Nat.mul_le_mul_left s he1)
    omega

end GoormaghtighGapTwoOdd

namespace GoormaghtighGapTwoOdd

/- ============================================================
   Segment 7: parity companions and wrapper.  Together with
   gap_two_even_even in gap2.lean (odd bases, even lengths,
   not copied here; coordinator dedupes in packaging) this
   gives gap-two for odd smaller base, any lengths >= 2.
   ============================================================ -/

theorem repunit_mod_two_of_odd {b : ℕ} (hb : Odd b) (n : ℕ) :
    repunit b n ≡ n [MOD 2] := by
  obtain ⟨t, rfl⟩ := hb
  have hb1 : 2 * t + 1 ≡ 1 [MOD 2] := by
    show (2 * t + 1) % 2 = 1 % 2
    omega
  induction n with
  | zero =>
    have h0 : repunit (2 * t + 1) 0 = 0 := by simp [repunit]
    rw [h0]
    exact Nat.ModEq.refl 0
  | succ n ih =>
    rw [repunit_succ']
    have hpow : (2 * t + 1) ^ n ≡ 1 [MOD 2] := by
      have h := Nat.ModEq.pow n hb1
      simpa using h
    exact ih.add hpow

theorem repunit_mod_four_of_even {b : ℕ} (hb : Even b) {n : ℕ}
    (hn : 2 ≤ n) : repunit b n ≡ 1 + b [MOD 4] := by
  obtain ⟨m, rfl⟩ : ∃ m, n = 2 + m := ⟨n - 2, by omega⟩
  obtain ⟨t, ht⟩ := hb
  have hb2 : b = 2 * t := by omega
  have hrep2 : repunit b 2 = 1 + b := by
    simp [repunit, Finset.sum_range_succ, add_comm]
  have hterm : b ^ 2 * repunit b m ≡ 0 [MOD 4] := by
    apply Nat.modEq_zero_iff_dvd.mpr
    refine ⟨t ^ 2 * repunit b m, ?_⟩
    rw [hb2]
    ring
  rw [repunit_add, hrep2]
  simpa using (Nat.ModEq.refl (1 + b)).add hterm

/-- Mixed length parity, odd smaller base: impossible mod 2. -/
theorem gap_two_odd_base_mixed {y M N : ℕ} (hy : Odd y)
    (hM : 2 ≤ M) (hN : 2 ≤ N) (hpar : M % 2 ≠ N % 2) :
    repunit (y + 2) M ≠ repunit y N := by
  intro h
  have hy2 : Odd (y + 2) := by
    obtain ⟨t, ht⟩ := hy
    exact ⟨t + 1, by omega⟩
  have h1 := repunit_mod_two_of_odd hy2 M
  have h2 := repunit_mod_two_of_odd hy N
  rw [h] at h1
  exact hpar (h1.symm.trans h2)

/-- Even smaller base, any lengths >= 2: impossible mod 4. -/
theorem gap_two_even_base {y M N : ℕ} (hy : Even y)
    (hM : 2 ≤ M) (hN : 2 ≤ N) :
    repunit (y + 2) M ≠ repunit y N := by
  intro h
  have hy2 : Even (y + 2) := by
    obtain ⟨t, ht⟩ := hy
    exact ⟨t + 1, by omega⟩
  have h1 := repunit_mod_four_of_even hy2 hM
  have h2 := repunit_mod_four_of_even hy hN
  rw [h] at h1
  have hmod : 1 + (y + 2) ≡ 1 + y [MOD 4] := h1.symm.trans h2
  have hmod' : (1 + (y + 2)) % 4 = (1 + y) % 4 := hmod
  omega

/-- Odd smaller base, lengths >= 2, excluding the even-even case
    (which is gap_two_even_even in gap2.lean). -/
theorem gap_two_odd_base_of_not_even_even {y M N : ℕ} (hy : Odd y)
    (hy3 : 3 ≤ y) (hM : 2 ≤ M) (hN : 2 ≤ N)
    (hnot : ¬ (Even M ∧ Even N)) :
    repunit (y + 2) M ≠ repunit y N := by
  rcases Nat.even_or_odd M with hMe | hMo <;>
    rcases Nat.even_or_odd N with hNe | hNo
  · exact absurd ⟨hMe, hNe⟩ hnot
  · apply gap_two_odd_base_mixed hy hM hN
    obtain ⟨a, ha⟩ := hMe
    obtain ⟨b, hb⟩ := hNo
    omega
  · apply gap_two_odd_base_mixed hy hM hN
    obtain ⟨a, ha⟩ := hMo
    obtain ⟨b, hb⟩ := hNe
    omega
  · obtain ⟨u, hu⟩ := hy
    obtain ⟨r, hr⟩ := hMo
    obtain ⟨s, hs⟩ := hNo
    rw [hu, hr, hs, show 2 * u + 1 + 2 = 2 * u + 3 by ring]
    exact gap_two_odd_odd (by omega) (by omega) (by omega)

#print axioms gap_two_odd_odd
#print axioms gap_two_odd_base_of_not_even_even
#print axioms gap_two_even_base

end GoormaghtighGapTwoOdd
