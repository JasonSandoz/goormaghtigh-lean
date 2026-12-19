import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.IntervalCases
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.GCD.Basic
import Mathlib.Algebra.Polynomial.Basic
import Mathlib.Algebra.BigOperators.Intervals
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Nat.Choose.Central
import Mathlib.Data.Nat.Sqrt
import Mathlib.RingTheory.Binomial

/- Runge chunk 1 (scratch, NOT yet Lean-checked; coordinator sequences checks).
   Contents: the central-binomial convolution identity
     sum over j in range (r+1) of C(2j,j) * C(2r-2j, r-j) = 4^r
   proved via Ring.choose at -1/2 and Chu-Vandermonde (Ring.add_choose_eq),
   the integer-scaled Runge approximant Q_k for the uniform odd-length
   squeeze at n = 3, m = 2k+1, its leading-term lower bound, the abstract
   consecutive-squares squeeze interface, and the Nat.sqrt finite-check
   interface.  No gaps.  Coefficient bounds for
   D_k(x) = L_k^2 * R_k(x) - Q_k(x)^2 are designed in
   lab/round3-proof-architect.md and are NOT in this chunk. -/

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
def rungeL (k : ℕ) : ℕ := 2 ^ (2 * k - 1)

def rungeQ (k x : ℕ) : ℕ :=
  ∑ j ∈ Finset.range (k + 1),
    2 ^ (2 * (k - j)) * Nat.centralBinom j * x ^ (k - j)

/-- The discriminant polynomial value `R_k(x) = 4 * R_{2k+1}(x) - 3`,
    so that `R_{2k+1}(x) = R_3(y)` gives `(2y+1)^2 = R_k(x)`.
    Stated over the integers to keep the `-3` honest. -/
def rungeR (k : ℕ) (x : ℤ) : ℤ :=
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
def discrOdd (k x : ℕ) : ℕ :=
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

#print axioms centralBinom_convolution
#print axioms no_solution_m13_of_check

end GoormaghtighRunge
