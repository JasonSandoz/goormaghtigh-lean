import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.IntervalCases
import Mathlib.Data.Nat.Choose.Central
import Mathlib.Data.Nat.Sqrt
import Mathlib.Data.Nat.Factorial.Basic
import Mathlib.RingTheory.Polynomial.Pochhammer
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.BigOperators.Intervals
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Finset.Range
import Mathlib.Algebra.BigOperators.NatAntidiagonal

namespace Goormaghtigh

def repunit (base digits : ℕ) : ℕ :=
  ∑ i ∈ Finset.range digits, base ^ i

end Goormaghtigh

namespace OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2

def H2 : Prop :=
  ∀ x y n : ℕ, 3 ≤ y → y < x → 5 ≤ n → Odd n → y ∣ x * (x + 1) →
    x ^ 2 + x + 1 = Goormaghtigh.repunit y n →
    x ^ 2 + x + 1 = 31 ∨ x ^ 2 + x + 1 = 8191

end OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2


-- Reduction Goormaghtigh.goormaghtigh_conjecture.R1.H1.R2.H2.R2
-- of step Goormaghtigh.goormaghtigh_conjecture.R1.H1.R2.H2
-- Credit: @JasonSandoz
-- Each H becomes its own step once this file is accepted. Proving all of them closes the problem.
--
-- Competing reduction of the general odd-exponent step. The lengths
-- n in {5, 7, 9, 11, 13} are discharged in main: (3,5) forces the
-- length-5 base to be 2, contradicting 3 at most y; (3,7), (3,9) and
-- (3,11) have no solutions; (3,13) forces the length-13 base to be 2,
-- again contradicting 3 at most y. The (3,9), (3,11), (3,13) cases use
-- a uniform Runge squeeze at length 3 (per-k ceiling x at most
-- 2^(2k-1) for length 2k+1; no bound uniform in k is asserted) plus
-- finite kernel checks. These fixed-length results are
-- literature-covered (Yuan 2005) and Lean-new here. The residue
-- n at least 15, where the difficulty lives, is split into the two
-- leaves by n mod 4. No leaf is closed by this file.

namespace OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2_H2_R2

/- Chunk 1 (scratch): Jay Case 3, R_5(x) = R_3(y) only solution x = 2, y = 5,
   by square-squeezing. Stretch: repunit API basics, closed form,
   even-length factorization, and the (3,7) no-solutions squeeze.
   Mathlib only; repunit defined locally exactly as upstream. -/

namespace GoormaghtighChunk1

/-- Repunit: sum of the first `digits` powers of `base`, as upstream. -/
private def repunit (base digits : ℕ) : ℕ := ∑ i ∈ Finset.range digits, base ^ i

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


end GoormaghtighChunk1

/- Runge chunks 1-2 (scratch; coordinator sequences checks).
   Chunk 1 contents below, then chunk 2 coefficient work.
   Contents: the central-binomial convolution identity
     sum over j in range (r+1) of C(2j,j) * C(2r-2j, r-j) = 4^r
   proved via Ring.choose at -1/2 and Chu-Vandermonde (Ring.add_choose_eq),
   the integer-scaled Runge approximant Q_k for the uniform odd-length
   squeeze at n = 3, m = 2k+1, its leading-term lower bound, the abstract
   consecutive-squares squeeze interface, and the Nat.sqrt finite-check
   interface.  Coefficient bounds for
   D_k(x) = L_k^2 * R_k(x) - Q_k(x)^2, the per-k ceiling, and
   m in {9, 11, 13} completeness are chunk 2, further below. -/

namespace GoormaghtighRunge

open Finset Polynomial

/-- Recurrence for the generalized binomial coefficient:
    `(j+1) * choose r (j+1) = (r - j) * choose r j`, from the
    descending Pochhammer characterization.  Risk point 1 of this chunk:
    the smeval simp set and the cast shape of the factorial factor. -/
theorem ringChoose_succ_mul (r : ℚ) (j : ℕ) :
    ((j : ℚ) + 1) * Ring.choose r (j + 1) = (r - j) * Ring.choose r j := by
  have h1 := Ring.descPochhammer_eq_factorial_smul_choose r (j + 1)
  have h0 := Ring.descPochhammer_eq_factorial_smul_choose r j
  rw [descPochhammer_succ_right, smeval_mul, smeval_sub, smeval_X,
    smeval_natCast, h0] at h1
  rw [Nat.factorial_succ] at h1
  simp only [nsmul_eq_mul, pow_zero, mul_one] at h1
  apply mul_left_cancel₀ (a := ((j.factorial : ℕ) : ℚ))
    (by exact_mod_cast Nat.factorial_ne_zero j)
  push_cast
  push_cast at h1
  linear_combination -h1

/-- Multiplied-out form of `Ring.choose (-1/2) j = (-1)^j * C(2j,j) / 4^j`,
    avoiding division.  Induction via `ringChoose_succ_mul` and
    `Nat.succ_mul_centralBinom_succ`. -/
theorem four_pow_mul_ringChoose_neg_half (j : ℕ) :
    (4 : ℚ) ^ j * Ring.choose (-1 / 2 : ℚ) j
      = (-1 : ℚ) ^ j * (Nat.centralBinom j : ℚ) := by
  induction j with
  | zero => simp [Ring.choose_zero_right]
  | succ j ih =>
    have hrec := ringChoose_succ_mul (-1 / 2 : ℚ) j
    have hC : ((j : ℚ) + 1) * (Nat.centralBinom (j + 1) : ℚ)
        = 2 * (2 * (j : ℚ) + 1) * (Nat.centralBinom j : ℚ) := by
      have h := Nat.succ_mul_centralBinom_succ j
      have h' : (((j + 1) * Nat.centralBinom (j + 1) : ℕ) : ℚ)
          = ((2 * (2 * j + 1) * Nat.centralBinom j : ℕ) : ℚ) := by
        exact_mod_cast h
      push_cast at h'
      linear_combination h'
    apply mul_left_cancel₀ (a := ((j : ℚ) + 1)) (by positivity)
    rw [pow_succ, pow_succ]
    linear_combination (4 : ℚ) ^ (j + 1) * hrec
      - (2 * (2 * (j : ℚ) + 1)) * ih + ((-1 : ℚ) ^ j) * hC

/-- `Ring.choose (-1) r = (-1)^r`, via `Ring.choose_neg` and
    `Ring.choose_natCast`.  Risk point 2: the `Int.negOnePow` simp normal
    form and the `1 + r - 1` reduction. -/
theorem ringChoose_neg_one (r : ℕ) :
    Ring.choose (-1 : ℚ) r = (-1 : ℚ) ^ r := by
  have h := Ring.choose_neg (1 : ℚ) r
  rw [show (-(1 : ℚ)) = -1 by ring] at h
  rw [h]
  have hchoose : Ring.choose (1 + (r : ℚ) - 1) r = 1 := by
    rw [show (1 : ℚ) + r - 1 = (r : ℚ) by ring, Ring.choose_natCast]
    simp
  rw [hchoose]
  simp [Units.smul_def, Int.cast_negOnePow]

/-- The key convolution identity, range form:
    `sum over j in range (r+1) of C(2j,j) * C(2(r-j), r-j) = 4^r`.
    Proof: Chu-Vandermonde at r = s = -1/2, multiplied by 4^r, using
    `four_pow_mul_ringChoose_neg_half` termwise on the antidiagonal. -/
theorem centralBinom_convolution (r : ℕ) :
    ∑ j ∈ Finset.range (r + 1),
        Nat.centralBinom j * Nat.centralBinom (r - j) = 4 ^ r := by
  have hvand := Ring.add_choose_eq (r := (-1 / 2 : ℚ)) (s := (-1 / 2 : ℚ)) r
    (Commute.all _ _)
  rw [show (-1 / 2 : ℚ) + (-1 / 2) = -1 by ring, ringChoose_neg_one] at hvand
  have hterm : ∀ ij : ℕ × ℕ, ij ∈ antidiagonal r →
      (4 : ℚ) ^ r * (Ring.choose (-1 / 2 : ℚ) ij.1
          * Ring.choose (-1 / 2 : ℚ) ij.2)
        = (-1 : ℚ) ^ r
          * ((Nat.centralBinom ij.1 : ℚ) * (Nat.centralBinom ij.2 : ℚ)) := by
    intro ij hij
    have hijr : ij.1 + ij.2 = r := mem_antidiagonal.mp hij
    have h1 := four_pow_mul_ringChoose_neg_half ij.1
    have h2 := four_pow_mul_ringChoose_neg_half ij.2
    calc (4 : ℚ) ^ r * (Ring.choose (-1 / 2 : ℚ) ij.1
            * Ring.choose (-1 / 2 : ℚ) ij.2)
        = ((4 : ℚ) ^ ij.1 * Ring.choose (-1 / 2 : ℚ) ij.1)
            * ((4 : ℚ) ^ ij.2 * Ring.choose (-1 / 2 : ℚ) ij.2) := by
          rw [← hijr, pow_add]; ring
      _ = ((-1 : ℚ) ^ ij.1 * (Nat.centralBinom ij.1 : ℚ))
            * ((-1 : ℚ) ^ ij.2 * (Nat.centralBinom ij.2 : ℚ)) := by
          rw [h1, h2]
      _ = (-1 : ℚ) ^ r
            * ((Nat.centralBinom ij.1 : ℚ)
              * (Nat.centralBinom ij.2 : ℚ)) := by
          rw [← hijr, pow_add]; ring
  have hscaled : (4 : ℚ) ^ r * (-1 : ℚ) ^ r
      = (-1 : ℚ) ^ r
        * ∑ ij ∈ antidiagonal r,
            (Nat.centralBinom ij.1 : ℚ) * (Nat.centralBinom ij.2 : ℚ) := by
    conv_lhs => rw [hvand, Finset.mul_sum]
    rw [Finset.mul_sum]
    exact Finset.sum_congr rfl hterm
  have hcancel : (4 : ℚ) ^ r
      = ∑ ij ∈ antidiagonal r,
          (Nat.centralBinom ij.1 : ℚ) * (Nat.centralBinom ij.2 : ℚ) := by
    apply mul_left_cancel₀ (a := (-1 : ℚ) ^ r)
      (pow_ne_zero r (by norm_num))
    rw [mul_comm ((-1 : ℚ) ^ r) ((4 : ℚ) ^ r)]
    exact hscaled
  have hnat : (4 : ℚ) ^ r
      = ((∑ j ∈ Finset.range (r + 1),
            Nat.centralBinom j * Nat.centralBinom (r - j) : ℕ) : ℚ) := by
    rw [hcancel, Finset.Nat.sum_antidiagonal_eq_sum_range_succ
      (fun i j => (Nat.centralBinom i : ℚ) * (Nat.centralBinom j : ℚ)) r]
    push_cast
    rfl
  have hfin : 4 ^ r
      = ∑ j ∈ Finset.range (r + 1),
          Nat.centralBinom j * Nat.centralBinom (r - j) := by
    exact_mod_cast hnat
  exact hfin.symm

/-- Uniform integer scaling.  For k at least 1, `rungeL k = 2^(2k-1)` and
    `rungeQ k x = rungeL k * (c_0 x^k + ... + c_k)` where
    `c_j = 2 * C(2j,j) / 4^j`; the coefficient of `x^(k-j)` is the integer
    `2^(2(k-j)) * C(2j,j)`.  This trades Jay's sharper popcount scaling
    `M_k = 2^(2k-3-s2(k-1))` (with its fractional last term) for a uniform
    formula with no floor, no theta, and no popcount; the resulting
    squeeze threshold is `x > 2^(2k-1)` instead of `x > 2^(2k-1-s2(k))`. -/
private def rungeL (k : ℕ) : ℕ := 2 ^ (2 * k - 1)

private def rungeQ (k x : ℕ) : ℕ :=
  ∑ j ∈ Finset.range (k + 1),
    2 ^ (2 * (k - j)) * Nat.centralBinom j * x ^ (k - j)

/-- The discriminant polynomial value `R_k(x) = 4 * R_{2k+1}(x) - 3`,
    so that `R_{2k+1}(x) = R_3(y)` gives `(2y+1)^2 = R_k(x)`.
    Stated over the integers to keep the `-3` honest. -/
private def rungeR (k : ℕ) (x : ℤ) : ℤ :=
  4 * (∑ i ∈ Finset.range (2 * k + 1), x ^ i) - 3

/-- Leading-term lower bound: `2^(2k) * x^k ≤ rungeQ k x`, i.e.
    `2 * rungeL k * x^k ≤ rungeQ k x` for k at least 1.  This is the
    bound the upper squeeze consumes. -/
theorem rungeQ_lower (k x : ℕ) :
    2 ^ (2 * k) * x ^ k ≤ rungeQ k x := by
  have h := Finset.single_le_sum
    (f := fun j => 2 ^ (2 * (k - j)) * Nat.centralBinom j * x ^ (k - j))
    (fun j _ => Nat.zero_le _) (Finset.mem_range.mpr (Nat.succ_pos k))
  simpa [rungeQ] using h

/-- No square strictly between consecutive squares, integer form.
    (Same helper as chunk1; duplicated so this file is self-contained.) -/
theorem no_square_between {a t : ℤ} (ha : 0 ≤ a) (ht : 0 ≤ t)
    (h1 : a ^ 2 < t ^ 2) (h2 : t ^ 2 < (a + 1) ^ 2) : False := by
  have hlt1 : a < t := by
    by_contra hcon
    push_neg at hcon
    nlinarith [mul_le_mul hcon hcon ht ha]
  have hlt2 : t < a + 1 := by
    by_contra hcon
    push_neg at hcon
    nlinarith [mul_le_mul hcon hcon (by linarith) ht]
  omega

/-- Abstract squeeze interface.  The coefficient work (next chunk) must
    supply, for the given k and all sufficiently large x, the two bounds
    `hlo` and `hhi` with `a = rungeQ k x` and `t = rungeL k * (2y+1)`;
    this lemma is then the whole finish.  Keeping the interface abstract
    means the coefficient chunk and the finite-check chunk can be
    developed and checked independently. -/
theorem squeeze_false {a t : ℤ} (ha : 0 ≤ a) (ht : 0 ≤ t)
    (hlo : a ^ 2 < t ^ 2) (hhi : t ^ 2 < (a + 1) ^ 2) : False :=
  no_square_between ha ht hlo hhi

/-- Finite-check interface, square test: a natural number whose
    `Nat.sqrt` does not square back to it is not a square.  For concrete
    numerals the hypothesis is `decide`-checkable with kernel Nat literal
    arithmetic; whether a whole `List.range` of such tests is feasible in
    one `decide` is a benchmark question for the check budget, not
    assumed here. -/
theorem no_sq_of_sqrt_sq_ne {N : ℕ} (h : Nat.sqrt N ^ 2 ≠ N) :
    ¬ ∃ t : ℕ, t ^ 2 = N := by
  rintro ⟨t, ht⟩
  apply h
  rw [← ht, Nat.sqrt_eq']

/-- Finite-check interface, range form: if every discriminant value
    `discr x` for `x` below the bound `B` fails the square test, then no
    solution with `x < B` exists.  The hypothesis is stated over
    `List.range B` so that, for concrete `B` and `discr`, it is a single
    decidable proposition; the alternative is `interval_cases` plus one
    square test per case. -/
theorem no_solution_below {discr : ℕ → ℕ} {B : ℕ}
    (hcheck : ∀ x ∈ List.range B, Nat.sqrt (discr x) ^ 2 ≠ discr x)
    {x y : ℕ} (hx : x < B) (h : (2 * y + 1) ^ 2 = discr x) : False :=
  no_sq_of_sqrt_sq_ne (hcheck x (List.mem_range.mpr hx)) ⟨2 * y + 1, h⟩

/-- Recovery of the k = 2 approximant in the uniform scaling:
    `rungeQ 2 x = 16 x^2 + 8 x + 6`, `rungeL 2 = 8`.  Compare Jay's
    scaling at k = 2: M = 1, P = 2x^2 + x, theta = 3/4, threshold x ≤ 4.
    The uniform scaling gives threshold x > 8 from the crude coefficient
    bound, x ≥ 5 from the exact gap `D = 160x + 28 < 2Q + 1`; either way
    chunk1's direct squeeze is sharper for k = 2, and this file does not
    reprove case35. -/
theorem rungeQ_two (x : ℕ) : rungeQ 2 x = 16 * x ^ 2 + 8 * x + 6 := by
  have h42 : Nat.choose 4 2 = 6 := by decide
  simp [rungeQ, Finset.sum_range_succ, Nat.centralBinom, h42]

theorem rungeL_two : rungeL 2 = 8 := by norm_num [rungeL]

/-- Recovery at k = 3: `rungeQ 3 x = 64 x^3 + 32 x^2 + 24 x + 20`,
    `rungeL 3 = 32`.  Jay's scaling: M = 4, P = 16x^3 + 8x^2 + 6x + 5
    (exactly chunk1's case37 polynomial, which is `rungeQ 3 x / 4`),
    theta = 1/2, threshold x ≤ 8. -/
theorem rungeQ_three (x : ℕ) :
    rungeQ 3 x = 64 * x ^ 3 + 32 * x ^ 2 + 24 * x + 20 := by
  have h42 : Nat.choose 4 2 = 6 := by decide
  have h63 : Nat.choose 6 3 = 20 := by decide
  simp [rungeQ, Finset.sum_range_succ, Nat.centralBinom, h42, h63]

theorem rungeL_three : rungeL 3 = 32 := by norm_num [rungeL]

/-- Natural-number discriminant `4 * R_{2k+1}(x) - 3` (truncated
    subtraction is harmless: the sum is at least 1).  This is the
    quantity the finite check square-tests. -/
private def discrOdd (k x : ℕ) : ℕ :=
  4 * (∑ i ∈ Finset.range (2 * k + 1), x ^ i) - 3

/-- The m = 13 finite check, exactly as benchmarked by the coordinator:
    `x` ranges over `[3, 512]` only.  The endpoint x = 2 is excluded
    because it is the genuine solution 8191 (`discrOdd 6 2 = 181^2`);
    x above 512 is excluded by Jay's squeeze threshold
    `x < 1 + M_6 / (1 - theta_6) = 513`.  The hypothesis is one decidable
    proposition over `List.Ico 3 513`, to be discharged by a single
    kernel `decide` if the benchmark allows, or by the modular
    prefilter interface below if it does not. -/
theorem no_solution_m13_of_check
    (hcheck : ∀ x ∈ Finset.Icc 3 512,
      Nat.sqrt (discrOdd 6 x) ^ 2 ≠ discrOdd 6 x)
    {x y : ℕ} (hx3 : 3 ≤ x) (hx512 : x ≤ 512)
    (h : (2 * y + 1) ^ 2 = discrOdd 6 x) : False :=
  no_sq_of_sqrt_sq_ne
    (hcheck x (Finset.mem_Icc.mpr ⟨hx3, hx512⟩)) ⟨2 * y + 1, h⟩

/-- Modular prefilter interface: if `N mod m` avoids every quadratic
    residue mod `m` (the list `S`, whose completeness for concrete `m`
    is itself a small `decide`), then `N` is not a square.  Note, from
    direct computation: moduli 3, 5, 7, 11, 13 and every power of 2
    filter out nothing for `discrOdd 6 x` (the discriminant is
    1 mod 8, hence a square mod 2^n, and a residue mod p for p ≤ 13);
    moduli 17, 19, 23, 29 together cut the 510 values of x in [3, 512]
    down to 80 survivors needing the square test.  Whether the
    prefilter is worth its extraction lemmas depends on the plain
    `decide` benchmark. -/
theorem no_sq_of_mod_not_mem {N m : ℕ} {S : List ℕ} (hm : 0 < m)
    (hqr : ∀ s : ℕ, s < m → (s ^ 2) % m ∈ S) (hN : N % m ∉ S) :
    ¬ ∃ t : ℕ, t ^ 2 = N := by
  rintro ⟨t, ht⟩
  apply hN
  rw [← ht, Nat.pow_mod]
  exact hqr (t % m) (Nat.mod_lt t hm)


/- Runge chunk 2: coefficient trichotomy for the defect
     D_k(x) = L_k^2 * R_k(x) - Q_k(x)^2
   in the uniform scaling of chunk 1, the per-k ceiling
   x at most L_k = 2^(2k-1) for solutions of R_{2k+1}(x) = R_3(y)
   with k at least 2 and x at least 2, and completeness for
   m in {9, 11, 13} by finite square tests.  The ceiling is per
   fixed k only; no bound uniform in k is claimed or implied.
   The hypothesis 2 at most k is load-bearing throughout: at
   k = 1 the defect is identically zero and the ceiling is false,
   and at k = 0 the exponent 2k-1 truncates. -/

theorem rungeL_pos (k : ℕ) : 0 < rungeL k := by
  unfold rungeL
  positivity

/-- `4 * L_k^2 = 2^(4k)` for k at least 1. -/
theorem four_mul_rungeL_sq {k : ℕ} (hk : 1 ≤ k) :
    4 * rungeL k ^ 2 = 2 ^ (4 * k) := by
  unfold rungeL
  calc 4 * (2 ^ (2 * k - 1)) ^ 2 = 2 ^ (2 + (2 * k - 1) * 2) := by
        rw [show (4 : ℕ) = 2 ^ 2 by norm_num, ← pow_mul, ← pow_add]
    _ = 2 ^ (4 * k) := by
        rw [show 2 + (2 * k - 1) * 2 = 4 * k by omega]

/-- `2^(2k) = 2 * L_k` for k at least 1: the leading coefficient of
    `rungeQ k x` is `2 * L_k`. -/
theorem two_pow_two_mul_eq {k : ℕ} (hk : 1 ≤ k) :
    2 ^ (2 * k) = 2 * rungeL k := by
  have h : (2 : ℕ) ^ ((2 * k - 1) + 1) = 2 * 2 ^ (2 * k - 1) :=
    pow_succ' 2 (2 * k - 1)
  rw [show (2 * k - 1) + 1 = 2 * k by omega] at h
  unfold rungeL
  exact h

/-- `C(2k,k) < L_k = 2^(2k-1)` for k at least 2, by induction from
    `Nat.succ_mul_centralBinom_succ`.  This is the positivity of the
    constant defect coefficient `e_0 = L_k^2 - C(2k,k)^2`. -/
theorem centralBinom_lt_rungeL {k : ℕ} (hk : 2 ≤ k) :
    Nat.centralBinom k < rungeL k := by
  induction k, hk using Nat.le_induction with
  | base => decide +kernel
  | succ k hk ih =>
    have hLsucc : rungeL (k + 1) = 4 * rungeL k := by
      unfold rungeL
      rw [show 2 * (k + 1) - 1 = (2 * k - 1) + 2 by omega, pow_add]
      ring
    have hrec := Nat.succ_mul_centralBinom_succ k
    have hLpos : (0 : ℤ) < rungeL k := by exact_mod_cast rungeL_pos k
    have ihZ : (Nat.centralBinom k : ℤ) < rungeL k := by exact_mod_cast ih
    have hrecZ : ((k : ℤ) + 1) * (Nat.centralBinom (k + 1) : ℤ)
        = 2 * (2 * (k : ℤ) + 1) * (Nat.centralBinom k : ℤ) := by
      have h := congrArg (fun n : ℕ => (n : ℤ)) hrec
      push_cast at h
      linear_combination h
    have hmul : ((k : ℤ) + 1) * (Nat.centralBinom (k + 1) : ℤ)
        < ((k : ℤ) + 1) * (4 * (rungeL k : ℤ)) := by
      have hgap : (0 : ℤ) < (4 * (k : ℤ) + 2)
          * ((rungeL k : ℤ) - (Nat.centralBinom k : ℤ)) :=
        mul_pos (by positivity) (by linarith)
      nlinarith [hrecZ, hgap, hLpos]
    have hlt : (Nat.centralBinom (k + 1) : ℤ) < 4 * (rungeL k : ℤ) :=
      lt_of_mul_lt_mul_left hmul (by positivity)
    rw [hLsucc]
    exact_mod_cast hlt

/-- Truncated central-binomial convolution: the sub-sum of
    `sum over u of C_u * C_{r-u}` keeping only terms with both
    indices at most k.  For r at most k nothing is truncated and
    the sum is `4^r` by `centralBinom_convolution`; for r above k
    the u = 0 term is missing, so the sum is strictly below `4^r`,
    and for r at most 2k the u = k term survives, so it is
    positive.  This trichotomy is the whole coefficient argument. -/
private def truncConv (k r : ℕ) : ℕ :=
  ∑ u ∈ Finset.range (r + 1),
    if u ≤ k ∧ r - u ≤ k then Nat.centralBinom u * Nat.centralBinom (r - u)
    else 0

theorem truncConv_eq_of_le {k r : ℕ} (hr : r ≤ k) :
    truncConv k r = 4 ^ r := by
  unfold truncConv
  rw [← centralBinom_convolution r]
  apply Finset.sum_congr rfl
  intro u hu
  rw [Finset.mem_range] at hu
  rw [if_pos ⟨by omega, by omega⟩]

theorem truncConv_lt_of_lt {k r : ℕ} (hr : k < r) :
    truncConv k r < 4 ^ r := by
  unfold truncConv
  rw [← centralBinom_convolution r]
  apply Finset.sum_lt_sum
  · intro u _
    split_ifs with h
    · exact le_rfl
    · exact Nat.zero_le _
  · refine ⟨0, Finset.mem_range.mpr (Nat.succ_pos r), ?_⟩
    rw [if_neg (by omega : ¬ ((0 : ℕ) ≤ k ∧ r - 0 ≤ k))]
    have hpos : 0 < Nat.centralBinom 0 * Nat.centralBinom (r - 0) :=
      mul_pos (Nat.centralBinom_pos 0) (Nat.centralBinom_pos (r - 0))
    exact hpos

theorem truncConv_pos {k r : ℕ} (h1 : k < r) (h2 : r ≤ 2 * k) :
    0 < truncConv k r := by
  unfold truncConv
  have hterm : (if k ≤ k ∧ r - k ≤ k
        then Nat.centralBinom k * Nat.centralBinom (r - k) else 0)
      ≤ ∑ u ∈ Finset.range (r + 1),
        if u ≤ k ∧ r - u ≤ k
        then Nat.centralBinom u * Nat.centralBinom (r - u) else 0 :=
    Finset.single_le_sum
      (f := fun u => if u ≤ k ∧ r - u ≤ k
        then Nat.centralBinom u * Nat.centralBinom (r - u) else 0)
      (s := Finset.range (r + 1))
      (fun u _ => Nat.zero_le _)
      (Finset.mem_range.mpr (show k < r + 1 by omega))
  rw [if_pos ⟨le_rfl, by omega⟩] at hterm
  exact lt_of_lt_of_le
    (mul_pos (Nat.centralBinom_pos k) (Nat.centralBinom_pos (r - k))) hterm

/-- The truncated convolution as a sum over its effective index
    interval, with the truncation condition discharged. -/
theorem truncConv_eq_Icc (k r : ℕ) :
    truncConv k r
      = ∑ u ∈ Finset.Icc (r - k) (min k r),
          Nat.centralBinom u * Nat.centralBinom (r - u) := by
  unfold truncConv
  symm
  calc ∑ u ∈ Finset.Icc (r - k) (min k r),
          Nat.centralBinom u * Nat.centralBinom (r - u)
      = ∑ u ∈ Finset.Icc (r - k) (min k r),
          if u ≤ k ∧ r - u ≤ k
          then Nat.centralBinom u * Nat.centralBinom (r - u) else 0 := by
        apply Finset.sum_congr rfl
        intro u hu
        rw [Finset.mem_Icc] at hu
        rw [if_pos ⟨by omega, by omega⟩]
    _ = ∑ u ∈ Finset.range (r + 1),
          if u ≤ k ∧ r - u ≤ k
          then Nat.centralBinom u * Nat.centralBinom (r - u) else 0 := by
        apply Finset.sum_subset
        · intro u hu
          rw [Finset.mem_Icc] at hu
          exact Finset.mem_range.mpr (by omega)
        · intro u hu hnot
          rw [Finset.mem_range] at hu
          rw [Finset.mem_Icc] at hnot
          rw [if_neg]
          rintro ⟨h1, h2⟩
          exact hnot ⟨by omega, by omega⟩

/-- At r = 2k only the u = k term survives truncation. -/
theorem truncConv_two_mul (k : ℕ) :
    truncConv k (2 * k) = Nat.centralBinom k ^ 2 := by
  rw [truncConv_eq_Icc, show 2 * k - k = k by omega,
    show min k (2 * k) = k by omega, Finset.Icc_self, Finset.sum_singleton,
    show 2 * k - k = k by omega, pow_two]

/-- The coefficient of `x^a` in `rungeQ k x`, ascending form:
    `2^(2a) * C(2(k-a), k-a)` for a at most k, else 0. -/
private def qcoeff (k a : ℕ) : ℕ :=
  if a ≤ k then 2 ^ (2 * a) * Nat.centralBinom (k - a) else 0

/-- The Runge approximant as a polynomial over the integers. -/
private noncomputable def Qpoly (k : ℕ) : ℤ[X] :=
  ∑ a ∈ Finset.range (k + 1), monomial a (qcoeff k a : ℤ)

/-- The discriminant polynomial `R_k = 4 * sum_{i at most 2k} X^i - 3`. -/
private noncomputable def Rpoly (k : ℕ) : ℤ[X] :=
  C 4 * (∑ i ∈ Finset.range (2 * k + 1), monomial i (1 : ℤ)) - C 3

/-- The defect polynomial `L_k^2 * R_k - Q_k^2`. -/
private noncomputable def Dpoly (k : ℕ) : ℤ[X] :=
  C ((rungeL k : ℤ) ^ 2) * Rpoly k - Qpoly k ^ 2

theorem coeff_Qpoly (k a : ℕ) :
    (Qpoly k).coeff a = (qcoeff k a : ℤ) := by
  unfold Qpoly
  rw [finsetSum_coeff]
  simp only [coeff_monomial, Finset.sum_ite_eq', Finset.mem_range]
  by_cases ha : a ≤ k
  · rw [if_pos (by omega : a < k + 1)]
  · rw [if_neg (by omega : ¬ a < k + 1)]
    unfold qcoeff
    rw [if_neg ha]
    simp

theorem coeff_Rpoly (k n : ℕ) :
    (Rpoly k).coeff n
      = if n = 0 then 1 else if n ≤ 2 * k then 4 else 0 := by
  unfold Rpoly
  rw [coeff_sub, coeff_C_mul, finsetSum_coeff]
  simp only [coeff_monomial, Finset.sum_ite_eq', Finset.mem_range,
    coeff_C]
  split_ifs <;> omega

/-- Reindexing step: the a-indexed convolution appearing in the
    square of `Qpoly` equals the u-indexed truncated convolution
    with r = 2k - i, via u = k - a on the effective interval.
    This is the one bijection in the coefficient argument. -/
theorem conv_reindex {k i : ℕ} (hi : i ≤ 2 * k) :
    (∑ a ∈ Finset.range (i + 1),
        if a ≤ k ∧ i - a ≤ k
        then Nat.centralBinom (k - a) * Nat.centralBinom (k - (i - a))
        else 0)
      = truncConv k (2 * k - i) := by
  set r := 2 * k - i with hr
  have hLHS : (∑ a ∈ Finset.range (i + 1),
        if a ≤ k ∧ i - a ≤ k
        then Nat.centralBinom (k - a) * Nat.centralBinom (k - (i - a))
        else 0)
      = ∑ a ∈ Finset.Icc (i - k) (min i k),
          Nat.centralBinom (k - a) * Nat.centralBinom (k - (i - a)) := by
    symm
    calc ∑ a ∈ Finset.Icc (i - k) (min i k),
            Nat.centralBinom (k - a) * Nat.centralBinom (k - (i - a))
        = ∑ a ∈ Finset.Icc (i - k) (min i k),
            if a ≤ k ∧ i - a ≤ k
            then Nat.centralBinom (k - a) * Nat.centralBinom (k - (i - a))
            else 0 := by
          apply Finset.sum_congr rfl
          intro a ha
          rw [Finset.mem_Icc] at ha
          rw [if_pos ⟨by omega, by omega⟩]
      _ = ∑ a ∈ Finset.range (i + 1),
            if a ≤ k ∧ i - a ≤ k
            then Nat.centralBinom (k - a) * Nat.centralBinom (k - (i - a))
            else 0 := by
          apply Finset.sum_subset
          · intro a ha
            rw [Finset.mem_Icc] at ha
            exact Finset.mem_range.mpr (by omega)
          · intro a ha hnot
            rw [Finset.mem_range] at ha
            rw [Finset.mem_Icc] at hnot
            rw [if_neg]
            rintro ⟨h1, h2⟩
            exact hnot ⟨by omega, by omega⟩
  rw [hLHS, truncConv_eq_Icc]
  have himage : (Finset.Icc (i - k) (min i k)).image (fun a => k - a)
      = Finset.Icc (r - k) (min k r) := by
    ext u
    simp only [Finset.mem_image, Finset.mem_Icc]
    constructor
    · rintro ⟨a, ⟨ha1, ha2⟩, rfl⟩
      constructor <;> omega
    · rintro ⟨hu1, hu2⟩
      exact ⟨k - u, ⟨by omega, by omega⟩, by omega⟩
  have hinj : ∀ a ∈ Finset.Icc (i - k) (min i k),
      ∀ b ∈ Finset.Icc (i - k) (min i k), k - a = k - b → a = b := by
    intro a ha b hb hab
    rw [Finset.mem_Icc] at ha hb
    omega
  calc ∑ a ∈ Finset.Icc (i - k) (min i k),
          Nat.centralBinom (k - a) * Nat.centralBinom (k - (i - a))
      = ∑ a ∈ Finset.Icc (i - k) (min i k),
          Nat.centralBinom (k - a) * Nat.centralBinom (r - (k - a)) := by
        apply Finset.sum_congr rfl
        intro a ha
        rw [Finset.mem_Icc] at ha
        rw [show k - (i - a) = r - (k - a) by omega]
    _ = ∑ u ∈ (Finset.Icc (i - k) (min i k)).image (fun a => k - a),
          Nat.centralBinom u * Nat.centralBinom (r - u) :=
        (Finset.sum_image (g := fun a => k - a)
          (f := fun u => Nat.centralBinom u * Nat.centralBinom (r - u))
          (s := Finset.Icc (i - k) (min i k))
          (fun a ha b hb hab => hinj a (by simpa using ha) b (by simpa using hb) hab)).symm
    _ = ∑ u ∈ Finset.Icc (r - k) (min k r),
          Nat.centralBinom u * Nat.centralBinom (r - u) := by
        rw [himage]

/-- Coefficient of `Q_k^2` at i at most 2k: `2^(2i)` times the
    truncated convolution at r = 2k - i. -/
theorem coeff_Qpoly_sq {k i : ℕ} (hi : i ≤ 2 * k) :
    (Qpoly k ^ 2).coeff i
      = (2 : ℤ) ^ (2 * i) * (truncConv k (2 * k - i) : ℤ) := by
  have h1 : (Qpoly k ^ 2).coeff i
      = ∑ a ∈ Finset.range (i + 1),
          (Qpoly k).coeff a * (Qpoly k).coeff (i - a) := by
    rw [pow_two, coeff_mul,
      Finset.Nat.sum_antidiagonal_eq_sum_range_succ
        (fun a b => (Qpoly k).coeff a * (Qpoly k).coeff b) i]
  rw [h1, ← conv_reindex hi, Nat.cast_sum, Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro a ha
  rw [Finset.mem_range] at ha
  rw [coeff_Qpoly, coeff_Qpoly]
  by_cases hcond : a ≤ k ∧ i - a ≤ k
  · rw [if_pos hcond]
    unfold qcoeff
    rw [if_pos hcond.1, if_pos hcond.2]
    push_cast
    have hexp : (2 : ℤ) ^ (2 * a) * (2 : ℤ) ^ (2 * (i - a))
        = (2 : ℤ) ^ (2 * i) := by
      rw [← pow_add]
      congr 1
      omega
    linear_combination
      (Nat.centralBinom (k - a) : ℤ)
        * (Nat.centralBinom (k - (i - a)) : ℤ) * hexp
  · simp only [if_neg hcond, Nat.cast_zero, mul_zero]
    unfold qcoeff
    by_cases ha1 : a ≤ k
    · rw [if_pos ha1, if_neg (fun h2 => hcond ⟨ha1, h2⟩)]
      simp
    · rw [if_neg ha1]
      simp

/-- Coefficient of `Q_k^2` above degree 2k vanishes. -/
theorem coeff_Qpoly_sq_eq_zero {k i : ℕ} (hi : 2 * k < i) :
    (Qpoly k ^ 2).coeff i = 0 := by
  rw [pow_two, coeff_mul]
  apply Finset.sum_eq_zero
  intro ab hab
  have hab : ab.1 + ab.2 = i := mem_antidiagonal.mp hab
  rw [coeff_Qpoly, coeff_Qpoly]
  unfold qcoeff
  by_cases h1 : ab.1 ≤ k
  · rw [if_pos h1, if_neg (by omega : ¬ ab.2 ≤ k)]
    simp
  · rw [if_neg h1]
    simp

/-- Defect coefficients: `e_0 = L_k^2 - C(2k,k)^2` and, for i at
    least 1, `e_i = 2^(4k) - 2^(2i) * truncConv k (2k-i)`, the
    latter being `4 * L_k^2` minus the `Q_k^2` coefficient. -/
private def rungeE (k i : ℕ) : ℕ :=
  if i = 0 then rungeL k ^ 2 - Nat.centralBinom k ^ 2
  else 2 ^ (4 * k) - 2 ^ (2 * i) * truncConv k (2 * k - i)

/-- For i below k the `Q_k^2` coefficient is strictly below
    `2^(4k) = 4 * L_k^2`: truncation at r = 2k - i above k loses
    the u = 0 term. -/
theorem two_pow_mul_truncConv_lt {k i : ℕ} (hi : i < k) :
    2 ^ (2 * i) * truncConv k (2 * k - i) < 2 ^ (4 * k) := by
  have htrunc : truncConv k (2 * k - i) < 4 ^ (2 * k - i) :=
    truncConv_lt_of_lt (by omega)
  have hmul : 2 ^ (2 * i) * truncConv k (2 * k - i)
      < 2 ^ (2 * i) * 4 ^ (2 * k - i) :=
    mul_lt_mul_of_pos_left htrunc (by positivity)
  refine lt_of_lt_of_eq hmul ?_
  rw [show (4 : ℕ) ^ (2 * k - i) = 2 ^ (2 * (2 * k - i)) by
    rw [pow_mul]; norm_num, ← pow_add]
  congr 1
  omega

/-- Trichotomy, lower part: every defect coefficient below degree
    k is positive, for k at least 2.  At i = 0 this is
    `C(2k,k) < L_k`; for 1 at most i below k it is the strict
    truncation inequality. -/
theorem rungeE_pos {k i : ℕ} (hk : 2 ≤ k) (hi : i < k) :
    0 < rungeE k i := by
  unfold rungeE
  by_cases hi0 : i = 0
  · rw [if_pos hi0]
    apply Nat.sub_pos_of_lt
    exact pow_lt_pow_left₀ (centralBinom_lt_rungeL hk) (Nat.zero_le _) (by norm_num)
  · rw [if_neg hi0]
    exact Nat.sub_pos_of_lt (two_pow_mul_truncConv_lt hi)

/-- Trichotomy, upper part: every defect coefficient below degree
    k is strictly below `4 * L_k^2`, for k at least 2.  At i = 0
    the coefficient is below `L_k^2`; for i at least 1 the
    subtracted convolution term is positive. -/
theorem rungeE_lt {k i : ℕ} (hk : 2 ≤ k) (hi : i < k) :
    rungeE k i < 4 * rungeL k ^ 2 := by
  have hLpos := rungeL_pos k
  unfold rungeE
  by_cases hi0 : i = 0
  · rw [if_pos hi0]
    have h1 : rungeL k ^ 2 - Nat.centralBinom k ^ 2 < rungeL k ^ 2 :=
      Nat.sub_lt (pow_pos hLpos 2)
        (pow_pos (Nat.centralBinom_pos k) 2)
    have h2 : rungeL k ^ 2 < 4 * rungeL k ^ 2 := by
      have hpos : 0 < rungeL k ^ 2 := pow_pos hLpos 2
      omega
    exact lt_trans h1 h2
  · rw [if_neg hi0, four_mul_rungeL_sq (by omega : 1 ≤ k)]
    apply Nat.sub_lt (by positivity)
    apply mul_pos (by positivity)
    exact truncConv_pos (by omega) (by omega)

/-- Coefficient trichotomy assembled: for k at least 2 the defect
    polynomial is exactly the sum of its below-degree-k terms.
    Coefficients at i in [k, 2k] vanish because the convolution
    there is untruncated and equals `4^(2k-i)`, making the
    `Q_k^2` coefficient exactly `2^(4k) = 4 * L_k^2`; coefficients
    above 2k vanish by degree. -/
theorem Dpoly_eq_sum {k : ℕ} (hk : 2 ≤ k) :
    Dpoly k = ∑ i ∈ Finset.range k, monomial i (rungeE k i : ℤ) := by
  ext n
  have hcoeffD : (Dpoly k).coeff n
      = (rungeL k : ℤ) ^ 2 * (Rpoly k).coeff n - (Qpoly k ^ 2).coeff n := by
    unfold Dpoly
    rw [coeff_sub, coeff_C_mul]
  have hcoeffRHS : (∑ i ∈ Finset.range k, monomial i (rungeE k i : ℤ)).coeff n
      = if n < k then (rungeE k n : ℤ) else 0 := by
    rw [finsetSum_coeff]
    simp only [coeff_monomial, Finset.sum_ite_eq', Finset.mem_range]
  rw [hcoeffD, hcoeffRHS, coeff_Rpoly]
  by_cases hn : n < k
  · rw [if_pos hn]
    by_cases hn0 : n = 0
    · subst hn0
      rw [if_pos rfl, coeff_Qpoly_sq (by omega : 0 ≤ 2 * k)]
      simp only [mul_one, mul_zero, pow_zero, one_mul, Nat.sub_zero]
      rw [truncConv_two_mul]
      unfold rungeE
      rw [if_pos rfl]
      have hle : Nat.centralBinom k ^ 2 ≤ rungeL k ^ 2 :=
        le_of_lt (pow_lt_pow_left₀ (centralBinom_lt_rungeL hk)
          (Nat.zero_le _) (by norm_num))
      rw [Nat.cast_sub hle]
      push_cast
      ring
    · rw [if_neg hn0, if_pos (by omega : n ≤ 2 * k),
        coeff_Qpoly_sq (by omega : n ≤ 2 * k)]
      unfold rungeE
      rw [if_neg hn0]
      have hle : 2 ^ (2 * n) * truncConv k (2 * k - n) ≤ 2 ^ (4 * k) :=
        le_of_lt (two_pow_mul_truncConv_lt hn)
      rw [Nat.cast_sub hle]
      push_cast
      have h4 : (4 : ℤ) * (rungeL k : ℤ) ^ 2 = (2 : ℤ) ^ (4 * k) := by
        have h := four_mul_rungeL_sq (show 1 ≤ k by omega)
        have h' := congrArg (fun m : ℕ => (m : ℤ)) h
        push_cast at h'
        linear_combination h'
      linarith [h4]
  · rw [if_neg hn]
    by_cases hn2 : n ≤ 2 * k
    · have hn0 : n ≠ 0 := by omega
      rw [if_neg hn0, if_pos hn2, coeff_Qpoly_sq hn2,
        truncConv_eq_of_le (by omega : 2 * k - n ≤ k)]
      have hpow : (2 : ℤ) ^ (2 * n) * ((4 ^ (2 * k - n) : ℕ) : ℤ)
          = (2 : ℤ) ^ (4 * k) := by
        push_cast
        rw [show (4 : ℤ) ^ (2 * k - n) = (2 : ℤ) ^ (2 * (2 * k - n)) by
          rw [pow_mul]; norm_num, ← pow_add]
        congr 1
        omega
      have h4 : (4 : ℤ) * (rungeL k : ℤ) ^ 2 = (2 : ℤ) ^ (4 * k) := by
        have h := four_mul_rungeL_sq (show 1 ≤ k by omega)
        have h' := congrArg (fun m : ℕ => (m : ℤ)) h
        push_cast at h'
        linear_combination h'
      rw [hpow]
      linarith [h4]
    · have hn0 : n ≠ 0 := by omega
      rw [if_neg hn0, if_neg hn2, coeff_Qpoly_sq_eq_zero (by omega)]
      simp

/-- Evaluation of `Qpoly` recovers `rungeQ`, by reflecting the
    ascending sum to the descending definition of chunk 1. -/
theorem eval_Qpoly (k x : ℕ) :
    (Qpoly k).eval (x : ℤ) = (rungeQ k x : ℤ) := by
  have hnat : rungeQ k x
      = ∑ a ∈ Finset.range (k + 1),
          2 ^ (2 * a) * Nat.centralBinom (k - a) * x ^ a := by
    unfold rungeQ
    rw [← Finset.sum_range_reflect
      (fun a => 2 ^ (2 * a) * Nat.centralBinom (k - a) * x ^ a) (k + 1)]
    apply Finset.sum_congr rfl
    intro j hj
    rw [Finset.mem_range] at hj
    rw [show k + 1 - 1 - j = k - j by omega, show k - (k - j) = j by omega]
  unfold Qpoly
  rw [hnat]
  push_cast
  rw [eval_finsetSum]
  apply Finset.sum_congr rfl
  intro a ha
  rw [Finset.mem_range] at ha
  unfold qcoeff
  rw [if_pos (by omega : a ≤ k)]
  simp only [eval_monomial]
  push_cast
  ring

theorem eval_Rpoly (k x : ℕ) :
    (Rpoly k).eval (x : ℤ) = rungeR k (x : ℤ) := by
  unfold Rpoly rungeR
  simp [eval_finsetSum, eval_monomial]

/-- The defect value `D_k(x) = L_k^2 * R_k(x) - Q_k(x)^2`. -/
private def rungeD (k x : ℕ) : ℤ :=
  (rungeL k : ℤ) ^ 2 * rungeR k (x : ℤ) - (rungeQ k x : ℤ) ^ 2

theorem rungeD_eq_sum {k : ℕ} (hk : 2 ≤ k) (x : ℕ) :
    rungeD k x
      = ∑ i ∈ Finset.range k, (rungeE k i : ℤ) * (x : ℤ) ^ i := by
  have h := congrArg (fun p : ℤ[X] => p.eval (x : ℤ)) (Dpoly_eq_sum hk)
  simp only [Dpoly, eval_sub, eval_mul, eval_pow, eval_C, eval_Rpoly,
    eval_Qpoly, eval_finsetSum, eval_monomial] at h
  unfold rungeD
  exact h

/-- Lower squeeze: `Q_k(x)^2 < L_k^2 * R_k(x)` for k at least 2
    and x at least 1, since every defect coefficient below degree
    k is positive and the i = 1 term is present. -/
theorem rungeD_pos {k x : ℕ} (hk : 2 ≤ k) (hx : 1 ≤ x) :
    0 < rungeD k x := by
  rw [rungeD_eq_sum hk]
  have hterm : (rungeE k 1 : ℤ) * (x : ℤ) ^ 1
      ≤ ∑ i ∈ Finset.range k, (rungeE k i : ℤ) * (x : ℤ) ^ i :=
    Finset.single_le_sum
      (f := fun i => (rungeE k i : ℤ) * (x : ℤ) ^ i)
      (s := Finset.range k)
      (fun i _ => mul_nonneg (by exact_mod_cast Nat.zero_le _)
        (by positivity))
      (Finset.mem_range.mpr (show 1 < k by omega))
  have hpos : (0 : ℤ) < (rungeE k 1 : ℤ) * (x : ℤ) ^ 1 := by
    apply mul_pos
    · exact_mod_cast rungeE_pos hk (by omega)
    · simp only [pow_one]
      exact_mod_cast hx
  exact lt_of_lt_of_le hpos hterm

/-- Upper squeeze: `D_k(x) < 2 * Q_k(x) + 1` once x exceeds the
    uniform threshold `L_k = 2^(2k-1)`, for k at least 2.  Proof:
    each defect coefficient is below `4 * L_k^2`, so
    `D_k(x) < 4 * L_k^2 * sum_{i below k} x^i`; with `L_k` at most
    `x - 1` the geometric sum bound gives at most
    `4 * L_k * (x^k - 1)`, below `4 * L_k * x^k`, which is at most
    `2 * Q_k(x)` by the leading-term bound.  One strict step is
    kept at each end; in fact there is slack, but the threshold
    stated is exactly what this coefficient bound gives. -/
theorem rungeD_lt {k x : ℕ} (hk : 2 ≤ k) (hx : rungeL k < x) :
    rungeD k x < 2 * (rungeQ k x : ℤ) + 1 := by
  have hLpos : (0 : ℤ) < rungeL k := by exact_mod_cast rungeL_pos k
  have hxZ : (rungeL k : ℤ) < x := by exact_mod_cast hx
  rw [rungeD_eq_sum hk]
  have hDlt : (∑ i ∈ Finset.range k, (rungeE k i : ℤ) * (x : ℤ) ^ i)
      < 4 * (rungeL k : ℤ) ^ 2 * ∑ i ∈ Finset.range k, (x : ℤ) ^ i := by
    rw [Finset.mul_sum]
    apply Finset.sum_lt_sum
    · intro i hi
      rw [Finset.mem_range] at hi
      have hei : (rungeE k i : ℤ) ≤ 4 * (rungeL k : ℤ) ^ 2 := by
        have h := le_of_lt (rungeE_lt hk hi)
        have h' : ((rungeE k i : ℕ) : ℤ) ≤ ((4 * rungeL k ^ 2 : ℕ) : ℤ) := by
          exact_mod_cast h
        push_cast at h'
        linarith [h']
      exact mul_le_mul_of_nonneg_right hei (by positivity)
    · refine ⟨0, Finset.mem_range.mpr (by omega), ?_⟩
      simp only [pow_zero, mul_one]
      have h := rungeE_lt hk (show 0 < k by omega)
      have h' : ((rungeE k 0 : ℕ) : ℤ) < ((4 * rungeL k ^ 2 : ℕ) : ℤ) := by
        exact_mod_cast h
      push_cast at h'
      linarith [h']
  have hSnn : (0 : ℤ) ≤ ∑ i ∈ Finset.range k, (x : ℤ) ^ i :=
    Finset.sum_nonneg (fun i _ => by positivity)
  have hgeom : (∑ i ∈ Finset.range k, (x : ℤ) ^ i) * ((x : ℤ) - 1)
      = (x : ℤ) ^ k - 1 := geom_sum_mul (x : ℤ) k
  have hLS : (rungeL k : ℤ) * ∑ i ∈ Finset.range k, (x : ℤ) ^ i
      ≤ (x : ℤ) ^ k - 1 := by
    calc (rungeL k : ℤ) * ∑ i ∈ Finset.range k, (x : ℤ) ^ i
        ≤ ((x : ℤ) - 1) * ∑ i ∈ Finset.range k, (x : ℤ) ^ i :=
          mul_le_mul_of_nonneg_right (by linarith) hSnn
      _ = (x : ℤ) ^ k - 1 := by
          rw [mul_comm]; exact hgeom
  have hQ : 2 * (rungeL k : ℤ) * (x : ℤ) ^ k ≤ (rungeQ k x : ℤ) := by
    have h := rungeQ_lower k x
    rw [two_pow_two_mul_eq (by omega : 1 ≤ k)] at h
    have h' : (((2 * rungeL k) * x ^ k : ℕ) : ℤ) ≤ (rungeQ k x : ℤ) := by
      exact_mod_cast h
    push_cast at h'
    linarith [h']
  have hstep : 4 * (rungeL k : ℤ) ^ 2 * ∑ i ∈ Finset.range k, (x : ℤ) ^ i
      ≤ 4 * (rungeL k : ℤ) * ((x : ℤ) ^ k - 1) := by
    have h := mul_le_mul_of_nonneg_left hLS
      (show (0 : ℤ) ≤ 4 * (rungeL k : ℤ) by linarith)
    linarith [h]
  linarith [hDlt, hstep, hQ, hLpos]

/-- Repunit, as in chunk 1 and upstream: sum of the first
    `digits` powers of `base`. -/
private def repunit (base digits : ℕ) : ℕ :=
  ∑ i ∈ Finset.range digits, base ^ i

theorem repunit_three (y : ℕ) : repunit y 3 = y ^ 2 + y + 1 := by
  simp only [repunit, Finset.sum_range_succ, Finset.sum_range_zero]
  ring

/-- Completing the square over the integers:
    `R_{2k+1}(x) = R_3(y)` gives `(2y+1)^2 = R_k(x)`. -/
theorem sq_eq_rungeR_of_repunit {k x y : ℕ}
    (h : repunit x (2 * k + 1) = repunit y 3) :
    (2 * (y : ℤ) + 1) ^ 2 = rungeR k (x : ℤ) := by
  have hsum : (∑ i ∈ Finset.range (2 * k + 1), (x : ℤ) ^ i)
      = (y : ℤ) ^ 2 + (y : ℤ) + 1 := by
    have h' := congrArg (fun n : ℕ => (n : ℤ)) h
    rw [repunit_three] at h'
    unfold repunit at h'
    push_cast at h'
    linear_combination h'
  unfold rungeR
  linear_combination -4 * hsum

/-- Completing the square over the naturals:
    `R_{2k+1}(x) = R_3(y)` gives `(2y+1)^2 = discrOdd k x`, the
    form the finite square test consumes. -/
theorem sq_eq_discrOdd_of_repunit {k x y : ℕ}
    (h : repunit x (2 * k + 1) = repunit y 3) :
    (2 * y + 1) ^ 2 = discrOdd k x := by
  have hsum : (∑ i ∈ Finset.range (2 * k + 1), x ^ i)
      = y ^ 2 + y + 1 := by
    have h' := h
    rw [repunit_three] at h'
    unfold repunit at h'
    exact h'
  have h4 : 4 * (∑ i ∈ Finset.range (2 * k + 1), x ^ i)
      = (2 * y + 1) ^ 2 + 3 := by
    rw [hsum]; ring
  unfold discrOdd
  omega

/-- Per-k ceiling, uniform scaling: for k at least 2, a solution
    of `R_{2k+1}(x) = R_3(y)` with x at least 2 has
    `x at most L_k = 2^(2k-1)`.  Above the threshold the integer
    `L_k * (2y+1)` would lie strictly between the consecutive
    integers `Q_k(x)` and `Q_k(x) + 1` after squaring.  No bound
    uniform in k is asserted. -/
theorem runge_ceiling {k x y : ℕ} (hk : 2 ≤ k) (hx : 2 ≤ x)
    (h : repunit x (2 * k + 1) = repunit y 3) :
    x ≤ rungeL k := by
  by_contra hcon
  have hxL : rungeL k < x := lt_of_not_ge hcon
  have hsq := sq_eq_rungeR_of_repunit h
  have ht2 : ((rungeL k : ℤ) * (2 * (y : ℤ) + 1)) ^ 2
      = (rungeL k : ℤ) ^ 2 * rungeR k (x : ℤ) := by
    rw [← hsq]; ring
  have hDpos := rungeD_pos hk (by omega : 1 ≤ x)
  have hDlt := rungeD_lt hk hxL
  unfold rungeD at hDpos hDlt
  apply squeeze_false (a := (rungeQ k x : ℤ))
    (t := (rungeL k : ℤ) * (2 * (y : ℤ) + 1))
  · positivity
  · have hLpos : (0 : ℤ) ≤ rungeL k := by exact_mod_cast Nat.zero_le _
    have hypos : (0 : ℤ) ≤ 2 * (y : ℤ) + 1 := by positivity
    exact mul_nonneg hLpos hypos
  · linarith [ht2, hDpos]
  · have hexpand : ((rungeQ k x : ℤ) + 1) ^ 2
        = (rungeQ k x : ℤ) ^ 2 + 2 * (rungeQ k x : ℤ) + 1 := by ring
    linarith [ht2, hDlt, hexpand]

/-- Finite-check interface at fixed k: ceiling plus a square test
    over x in [2, B], where B is any bound at least `L_k`, rules
    out all solutions with x at least 2. -/
theorem no_solution_of_check {k B : ℕ} (hk : 2 ≤ k) (hB : rungeL k ≤ B)
    (hcheck : ∀ x ∈ Finset.Icc 2 B,
      Nat.sqrt (discrOdd k x) ^ 2 ≠ discrOdd k x)
    {x y : ℕ} (hx : 2 ≤ x)
    (h : repunit x (2 * k + 1) = repunit y 3) : False := by
  have hxB : x ≤ B := le_trans (runge_ceiling hk hx h) hB
  exact no_sq_of_sqrt_sq_ne
    (hcheck x (Finset.mem_Icc.mpr ⟨hx, hxB⟩))
    ⟨2 * y + 1, sq_eq_discrOdd_of_repunit h⟩

/-- The m = 13 interface in uniform scaling: ceiling
    `x at most L_6 = 2048`, square test over [3, 2048], and the
    surviving x = 2 case is the classification `x = 2, y = 90`
    (the number 8191), not a no-solution statement.  This replaces
    the chunk 1 interface, whose range [3, 512] came from the
    sharper popcount scaling and is not available here. -/
theorem case313_of_check
    (hcheck : ∀ x ∈ Finset.Icc 3 2048,
      Nat.sqrt (discrOdd 6 x) ^ 2 ≠ discrOdd 6 x)
    {x y : ℕ} (hx : 2 ≤ x) (hy : 2 ≤ y)
    (h : repunit x 13 = repunit y 3) : x = 2 ∧ y = 90 := by
  have h13 : (13 : ℕ) = 2 * 6 + 1 := by norm_num
  rw [h13] at h
  have hxle : x ≤ 2048 := by
    have hceil := runge_ceiling (k := 6) (by norm_num) hx h
    have hL : rungeL 6 = 2048 := by norm_num [rungeL]
    omega
  by_cases hx2 : x = 2
  · subst hx2
    have hdisc : (2 * y + 1) ^ 2 = discrOdd 6 2 :=
      sq_eq_discrOdd_of_repunit h
    have hval : discrOdd 6 2 = 181 ^ 2 := by decide +kernel
    have hsqrt := congrArg Nat.sqrt (hdisc.trans hval)
    rw [Nat.sqrt_eq', Nat.sqrt_eq'] at hsqrt
    exact ⟨rfl, by omega⟩
  · exfalso
    exact no_sq_of_sqrt_sq_ne
      (hcheck x (Finset.mem_Icc.mpr ⟨by omega, hxle⟩))
      ⟨2 * y + 1, sq_eq_discrOdd_of_repunit h⟩

/- Finite square tests, isolated at the end of the file so that
   the kernel computation is easy to split out if it proves slow.
   Ranges are exactly the uniform ceilings: m = 9 (k = 4) needs
   x in [2, 128], m = 11 (k = 5) needs x in [2, 512], and
   m = 13 (k = 6) needs x in [3, 2048] with x = 2 the genuine
   solution.  Kernel decision over x only, as benchmarked for the
   smaller m = 13 range in bench13.lean. -/

set_option maxRecDepth 10000 in
theorem check_m9 :
    ∀ x ∈ Finset.Icc 2 128,
      Nat.sqrt (discrOdd 4 x) ^ 2 ≠ discrOdd 4 x := by
  decide +kernel

set_option maxRecDepth 10000 in
theorem check_m11 :
    ∀ x ∈ Finset.Icc 2 512,
      Nat.sqrt (discrOdd 5 x) ^ 2 ≠ discrOdd 5 x := by
  decide +kernel

set_option maxRecDepth 10000 in
theorem check_m13 :
    ∀ x ∈ Finset.Icc 3 2048,
      Nat.sqrt (discrOdd 6 x) ^ 2 ≠ discrOdd 6 x := by
  decide +kernel

/-- m = 9 completeness: `R_9(x) = R_3(y)` has no solutions with
    x, y at least 2. -/
theorem case39 : ∀ x y : ℕ, 2 ≤ x → 2 ≤ y →
    repunit x 9 = repunit y 3 → False := by
  intro x y hx hy h
  have h9 : (9 : ℕ) = 2 * 4 + 1 := by norm_num
  rw [h9] at h
  exact no_solution_of_check (k := 4) (B := 128) (by norm_num)
    (by norm_num [rungeL]) check_m9 hx h

/-- m = 11 completeness: `R_11(x) = R_3(y)` has no solutions with
    x, y at least 2. -/
theorem case311 : ∀ x y : ℕ, 2 ≤ x → 2 ≤ y →
    repunit x 11 = repunit y 3 → False := by
  intro x y hx hy h
  have h11 : (11 : ℕ) = 2 * 5 + 1 := by norm_num
  rw [h11] at h
  exact no_solution_of_check (k := 5) (B := 512) (by norm_num)
    (by norm_num [rungeL]) check_m11 hx h

/-- m = 13 completeness: `R_13(x) = R_3(y)` with x, y at least 2
    forces `x = 2, y = 90`, the number 8191. -/
theorem case313 : ∀ x y : ℕ, 2 ≤ x → 2 ≤ y →
    repunit x 13 = repunit y 3 → x = 2 ∧ y = 90 :=
  fun x y hx hy h => case313_of_check check_m13 hx hy h


end GoormaghtighRunge

/-- Residue `n ≥ 15`, `n % 4 = 1`, of the general odd-exponent case. -/
def H1 : Prop :=
  ∀ x y n : ℕ, 3 ≤ y → y < x → 15 ≤ n → Odd n → n % 4 = 1 →
    y ∣ x * (x + 1) →
    x ^ 2 + x + 1 = Goormaghtigh.repunit y n →
    x ^ 2 + x + 1 = 31 ∨ x ^ 2 + x + 1 = 8191

/-- Residue `n ≥ 15`, `n % 4 = 3`, of the general odd-exponent case. -/
def H2 : Prop :=
  ∀ x y n : ℕ, 3 ≤ y → y < x → 15 ≤ n → Odd n → n % 4 = 3 →
    y ∣ x * (x + 1) →
    x ^ 2 + x + 1 = Goormaghtigh.repunit y n →
    x ^ 2 + x + 1 = 31 ∨ x ^ 2 + x + 1 = 8191

theorem main : H1 → H2 →
    OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2.H2 := by
  intro h1 h2 x y n hy hyx hn hodd hdvd heq
  by_cases hn15 : 15 ≤ n
  · have hmod : n % 4 = 1 ∨ n % 4 = 3 := by
      obtain ⟨k, hk⟩ := hodd
      omega
    rcases hmod with h | h
    · exact h1 x y n hy hyx hn15 hodd h hdvd heq
    · exact h2 x y n hy hyx hn15 hodd h hdvd heq
  · exfalso
    have hx : 2 ≤ x := by omega
    have hy2 : 2 ≤ y := by omega
    have hcases : n = 5 ∨ n = 7 ∨ n = 9 ∨ n = 11 ∨ n = 13 := by
      obtain ⟨k, hk⟩ := hodd
      omega
    rcases hcases with rfl | rfl | rfl | rfl | rfl
    · have heq' : GoormaghtighChunk1.repunit y 5
          = GoormaghtighChunk1.repunit x 3 := by
        have e1 : GoormaghtighChunk1.repunit x 3 = x ^ 2 + x + 1 := by
          simp [GoormaghtighChunk1.repunit, Finset.sum_range_succ]
          ring
        have e2 : GoormaghtighChunk1.repunit y 5
            = Goormaghtigh.repunit y 5 := rfl
        rw [e1, e2]
        exact heq.symm
      have h := GoormaghtighChunk1.case35 y x hy2 hx heq'
      omega
    · have heq' : GoormaghtighChunk1.repunit y 7
          = GoormaghtighChunk1.repunit x 3 := by
        have e1 : GoormaghtighChunk1.repunit x 3 = x ^ 2 + x + 1 := by
          simp [GoormaghtighChunk1.repunit, Finset.sum_range_succ]
          ring
        have e2 : GoormaghtighChunk1.repunit y 7
            = Goormaghtigh.repunit y 7 := rfl
        rw [e1, e2]
        exact heq.symm
      exact GoormaghtighChunk1.case37 y x hy2 hx heq'
    · have heq' : GoormaghtighRunge.repunit y 9
          = GoormaghtighRunge.repunit x 3 := by
        have e1 : GoormaghtighRunge.repunit x 3 = x ^ 2 + x + 1 := by
          simp [GoormaghtighRunge.repunit, Finset.sum_range_succ]
          ring
        have e2 : GoormaghtighRunge.repunit y 9
            = Goormaghtigh.repunit y 9 := rfl
        rw [e1, e2]
        exact heq.symm
      exact GoormaghtighRunge.case39 y x hy2 hx heq'
    · have heq' : GoormaghtighRunge.repunit y 11
          = GoormaghtighRunge.repunit x 3 := by
        have e1 : GoormaghtighRunge.repunit x 3 = x ^ 2 + x + 1 := by
          simp [GoormaghtighRunge.repunit, Finset.sum_range_succ]
          ring
        have e2 : GoormaghtighRunge.repunit y 11
            = Goormaghtigh.repunit y 11 := rfl
        rw [e1, e2]
        exact heq.symm
      exact GoormaghtighRunge.case311 y x hy2 hx heq'
    · have heq' : GoormaghtighRunge.repunit y 13
          = GoormaghtighRunge.repunit x 3 := by
        have e1 : GoormaghtighRunge.repunit x 3 = x ^ 2 + x + 1 := by
          simp [GoormaghtighRunge.repunit, Finset.sum_range_succ]
          ring
        have e2 : GoormaghtighRunge.repunit y 13
            = Goormaghtigh.repunit y 13 := rfl
        rw [e1, e2]
        exact heq.symm
      have h := GoormaghtighRunge.case313 y x hy2 hx heq'
      omega

end OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2_H2_R2
#print axioms OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2_H2_R2.main
