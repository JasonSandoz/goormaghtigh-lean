import Mathlib.Algebra.BigOperators.Intervals
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Data.Nat.Factorization.Basic
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Tactic.GCongr
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/- Pure-natural-number abc chunk 1 (scratch, NOT yet Lean-checked;
   coordinator sequences checks).  Contents: the radical function and
   its API, the integer-exponent abc hypothesis, the standard real abc
   hypothesis, and the bridge from the latter to the former.  No gaps,
   no Real.rpow anywhere except inside the bridge, where it is
   eliminated once and for all.  This file then continues with the
   repunit API and case35 from chunk1.lean, and the conditional
   finiteness argument (Jay Cases 1 and 2, plus the elementary
   (3,4) case and assembly) consuming AbcNat 20. -/

namespace GoormaghtighAbc

open Finset

/-- The radical: product of the distinct prime factors.  Mathlib has no
    radical of a natural number (the name is taken by ideal and Lie
    radicals), but `Nat.primeFactors` and its API are complete enough
    that this definition needs almost no new API.  Note `rad 0 = 1` and
    `rad 1 = 1` by the empty product; every lemma below is stated to be
    true at 0 where possible, so applications never case-split. -/
def rad (n : ℕ) : ℕ := ∏ p ∈ n.primeFactors, p

theorem rad_one : rad 1 = 1 := by simp [rad]

theorem rad_zero : rad 0 = 1 := by simp [rad]

theorem rad_pos (n : ℕ) : 0 < rad n :=
  Finset.prod_pos fun p hp =>
    (Nat.prime_of_mem_primeFactors hp).pos

theorem rad_ne_zero (n : ℕ) : rad n ≠ 0 := (rad_pos n).ne'

/-- `rad n` divides `n`, including at `n = 0`. -/
theorem rad_dvd_self (n : ℕ) : rad n ∣ n :=
  Nat.prod_primeFactors_dvd n

theorem rad_le_self {n : ℕ} (hn : 0 < n) : rad n ≤ n :=
  Nat.le_of_dvd hn (rad_dvd_self n)

/-- Powers do not change the radical.  This is the lemma that makes
    `rad (x^m) = rad x ≤ x` and `rad (u^2) = rad u ≤ u` free in
    Jay Cases 1 and 2. -/
theorem rad_pow {n k : ℕ} (hk : k ≠ 0) : rad (n ^ k) = rad n := by
  simp [rad, Nat.primeFactors_pow n hk]

theorem rad_sq (n : ℕ) : rad (n ^ 2) = rad n := rad_pow (by norm_num)

/-- `rad 2 = 2` and `rad 4 = 2`: the only small values the applications
    need, for the factor 4 in `4 * x^m = (x-1) * u^2 + (3x+1)`. -/
theorem rad_two : rad 2 = 2 := by
  simp [rad, Nat.Prime.primeFactors Nat.prime_two]

theorem rad_four : rad 4 = 2 := by
  have h : (4 : ℕ) = 2 ^ 2 := by norm_num
  rw [h, rad_sq, rad_two]

/-- Monotonicity under divisibility, in the form applications use:
    if `a ∣ b` and `b` is positive then `rad a ≤ rad b`.  Proof via
    `Nat.primeFactors_mono` and `Finset.prod_dvd_prod_of_subset`. -/
theorem rad_le_of_dvd {a b : ℕ} (hab : a ∣ b) (hb : 0 < b) :
    rad a ≤ rad b := by
  apply Nat.le_of_dvd (rad_pos b)
  exact Finset.prod_dvd_prod_of_subset _ _ id
    (Nat.primeFactors_mono hab hb.ne')

/-- The workhorse bound: `rad (a * b) ≤ rad a * rad b`, with no
    coprimality or positivity hypotheses.  Proof via Mathlib's identity
    `rad (gcd a b) * rad (a * b) = rad a * rad b`
    (`Nat.prod_primeFactors_gcd_mul_prod_primeFactors_mul` at `f = id`),
    so no case split on common factors is ever needed downstream.
    Risk point 1 of this chunk: the exact form of that identity after
    unfolding `rad`. -/
theorem rad_mul_le (a b : ℕ) : rad (a * b) ≤ rad a * rad b := by
  have h := Nat.prod_primeFactors_gcd_mul_prod_primeFactors_mul a b id
  simp only [id] at h
  apply Nat.le_of_dvd (Nat.mul_pos (rad_pos a) (rad_pos b))
  exact ⟨rad (Nat.gcd a b), by
    rw [mul_comm (rad (a * b))]; exact h.symm⟩

/-- Equality under coprimality, for the pairwise-coprime triples where
    the sharper form is wanted. -/
theorem rad_mul_of_coprime {a b : ℕ} (hab : Nat.Coprime a b) :
    rad (a * b) = rad a * rad b := by
  rcases eq_or_ne a 0 with rfl | ha
  · have hb : b = 1 := by simpa [Nat.Coprime] using hab
    simp [hb, rad]
  rcases eq_or_ne b 0 with rfl | hb
  · have ha' : a = 1 := by simpa [Nat.Coprime] using hab
    simp [ha', rad]
  unfold rad
  rw [Nat.primeFactors_mul ha hb,
    Finset.prod_union hab.disjoint_primeFactors]

/-- Triple form, as consumed by the abc hypothesis applied to
    `rad (a * b * c)`. -/
theorem rad_mul_mul_le (a b c : ℕ) :
    rad (a * b * c) ≤ rad a * rad b * rad c :=
  le_trans (rad_mul_le (a * b) c)
    (by gcongr; exact rad_mul_le a b)

/-- Bound by an explicit covering set of primes: if every prime factor
    of `n` lies in `s`, then `rad n ≤ ∏ p in s, p`.  This is the form
    Jay's `g ∣ 4` shortcut consumes, where the covering product is
    written down directly instead of factoring through `rad_mul_le`. -/
theorem rad_le_prod_of_primeFactors_subset {n : ℕ} {s : Finset ℕ}
    (hs : n.primeFactors ⊆ s) (hpos : ∀ p ∈ s, 0 < p) :
    rad n ≤ ∏ p ∈ s, p := by
  apply Nat.le_of_dvd (Finset.prod_pos hpos)
  exact Finset.prod_dvd_prod_of_subset _ _ id hs

/-- Integer-exponent abc, pure natural numbers.  The constant is a
    single existential natural `K` absorbing what Jay's sketch writes
    as `K^q`: downstream, `K` is just renamed, and no lemma ever needs
    to know it is a perfect q-th power.  Only coprimality of `a` and
    `b` is required; with `a + b = c` this implies pairwise
    coprimality, and it is the form both Jay triples are checked in.
    The cases Jay consumes are `q = 20` (Case 1, n at least 4) and
    `q = 12` (Case 2, n = 3, m at least 6); the hypothesis is stated
    for general `q` because the bridge proves all `q` at once. -/
def AbcNat (q : ℕ) : Prop :=
  ∃ K : ℕ, ∀ a b c : ℕ, 0 < a → 0 < b → a + b = c →
    Nat.Coprime a b → c ^ q ≤ K * rad (a * b * c) ^ (q + 1)

/-- Standard abc over the reals, with `Real.rpow`.  This is the form a
    vendored or future Mathlib abc would most plausibly take, and the
    only place rpow appears.  Note the triple `a = b = 1`, `c = 2` is
    included, which forces `K` positive in the bridge. -/
def AbcReal : Prop :=
  ∀ ε : ℝ, 0 < ε → ∃ K : ℝ, ∀ a b c : ℕ, 0 < a → 0 < b → a + b = c →
    Nat.Coprime a b →
    (c : ℝ) ≤ K * (rad (a * b * c) : ℝ) ^ (1 + ε)

/-- The bridge: standard abc implies integer-exponent abc at every
    positive `q`, by taking `ε = 1 / q`, raising to the q-th power, and
    rounding the real constant up to a natural.  About ten lines of
    mathematics; the formalization risk is concentrated in the rpow
    manipulation `hrpow` and in the name of the power-monotonicity
    lemma.  Risk point 2 of this chunk. -/
theorem abcNat_of_abcReal (h : AbcReal) {q : ℕ} (hq : 0 < q) :
    AbcNat q := by
  obtain ⟨K, hK⟩ := h (1 / (q : ℝ)) (by positivity)
  have hKpos : 0 ≤ K := by
    have h112 := hK 1 1 2 (by norm_num) (by norm_num) (by norm_num)
      (by norm_num)
    have hrad112 : rad (1 * 1 * 2) = 2 := by norm_num [rad_two]
    rw [hrad112] at h112
    push_cast at h112
    by_contra hneg
    push_neg at hneg
    have hpos : (0 : ℝ) < (2 : ℝ) ^ (1 + 1 / (q : ℝ)) :=
      Real.rpow_pos_of_pos (by norm_num) _
    nlinarith [mul_neg_of_neg_of_pos hneg hpos]
  obtain ⟨N, hN⟩ := exists_nat_ge (K ^ q)
  refine ⟨N, fun a b c ha hb hab hcop => ?_⟩
  have hc := hK a b c ha hb hab hcop
  have hrad : (0 : ℝ) ≤ (rad (a * b * c) : ℝ) := by positivity
  have hpow : (c : ℝ) ^ q
      ≤ (K * (rad (a * b * c) : ℝ) ^ (1 + 1 / (q : ℝ))) ^ q :=
    pow_le_pow_left₀ (by positivity) hc q
  rw [mul_pow] at hpow
  have hq' : (q : ℝ) ≠ 0 := by exact_mod_cast hq.ne'
  have hexp : (1 + 1 / (q : ℝ)) * (q : ℝ) = ((q + 1 : ℕ) : ℝ) := by
    push_cast
    rw [add_mul, one_mul, one_div, inv_mul_cancel₀ hq']
  have hrpow : ((rad (a * b * c) : ℝ) ^ (1 + 1 / (q : ℝ))) ^ q
      = (rad (a * b * c) : ℝ) ^ (q + 1) := by
    calc ((rad (a * b * c) : ℝ) ^ (1 + 1 / (q : ℝ))) ^ q
        = (rad (a * b * c) : ℝ) ^ ((1 + 1 / (q : ℝ)) * (q : ℝ)) := by
          rw [← Real.rpow_natCast, ← Real.rpow_mul hrad]
      _ = (rad (a * b * c) : ℝ) ^ (q + 1) := by
          rw [hexp, Real.rpow_natCast]
  rw [hrpow] at hpow
  have hcast : ((c ^ q : ℕ) : ℝ)
      ≤ ((N * rad (a * b * c) ^ (q + 1) : ℕ) : ℝ) := by
    push_cast
    refine le_trans hpow ?_
    exact mul_le_mul_of_nonneg_right hN (pow_nonneg hrad _)
  exact_mod_cast hcast

#print axioms abcNat_of_abcReal
#print axioms rad_mul_le

/-- Repunit: sum of the first `digits` powers of `base`, as upstream. -/
def repunit (base digits : ℕ) : ℕ := ∑ i ∈ Finset.range digits, base ^ i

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


/- Cases 1 and 2 of Jay conditional finiteness argument, in pure
   natural numbers, consuming AbcNat 20 only.  Case 2 also runs at
   q = 20 directly, so no q = 12 hypothesis and no implication
   between integer-exponent abc statements is needed.  Constants are
   recomputed under the single-K convention c^20 <= K * rad^21:
   Case 1 gives y^2 <= 2^22 * K^4 at n = 4 and y^(20*n-85) <= K at
   n >= 5 (the x <= y step makes the raise-to-n step unnecessary
   there); Case 2 gives (2*y+1)^19 <= 6 * 8^20 * K * x^43 and then
   3^19 * x^(19*t+9) <= 36 * 8^40 * K^2 for m = t+6.  The triple is
   always formed by dividing by g = gcd of the two numerators on
   the left of A + B = C; g divides C automatically, and AbcNat
   needs only Coprime a b.  The radical crux is that the b factor
   carries the division by g: g * rad <= x*(x-1)*y*(y-1)*(y-x) in
   Case 1, and rad * (2*y+1) <= 8 * x^2 * c in Case 2.  No general
   radical-of-quotient lemma is used (it is false). -/

theorem repunit_four (x : ℕ) :
    repunit x 4 = x ^ 3 + x ^ 2 + x + 1 := by
  simp only [repunit, Finset.sum_range_succ, Finset.sum_range_zero] <;> ring

theorem repunit_pos_of_pos {b d : ℕ} (hd : 0 < d) : 0 < repunit b d := by
  obtain ⟨e, rfl⟩ : ∃ e, d = e + 1 := ⟨d - 1, by omega⟩
  rw [repunit_succ']
  omega

theorem repunit_mono_base {a b d : ℕ} (h : a ≤ b) :
    repunit a d ≤ repunit b d := by
  unfold repunit
  exact Finset.sum_le_sum fun i _ => pow_le_pow_left₀ (Nat.zero_le a) h i

theorem repunit_lt_base {x y d : ℕ} (hxy : x < y) (hd : 2 ≤ d) :
    repunit x d < repunit y d := by
  unfold repunit
  apply Finset.sum_lt_sum
  · intro i _
    exact pow_le_pow_left₀ (Nat.zero_le x) hxy.le i
  · exact ⟨1, Finset.mem_range.mpr (by omega), by simpa using hxy⟩

theorem repunit_lt_two_pow {y n : ℕ} (hy : 2 ≤ y) (hn : 1 ≤ n) :
    repunit y n < 2 * y ^ (n - 1) := by
  obtain ⟨k, rfl⟩ : ∃ k, n = k + 1 := ⟨n - 1, by omega⟩
  rw [Nat.add_sub_cancel]
  induction k with
  | zero => simp [repunit]
  | succ k ih =>
    calc repunit y (k + 1 + 1) = repunit y (k + 1) + y ^ (k + 1) :=
          repunit_succ y (k + 1)
      _ < 2 * y ^ k + y ^ (k + 1) := add_lt_add_left (ih (by omega)) _
      _ ≤ y ^ (k + 1) + y ^ (k + 1) := by
          have h2 : 2 * y ^ k ≤ y ^ (k + 1) := by
            calc 2 * y ^ k ≤ y * y ^ k := Nat.mul_le_mul_right _ hy
              _ = y ^ (k + 1) := (pow_succ' y k).symm
          omega
      _ = 2 * y ^ (k + 1) := by ring

/-- The longer length is bounded in terms of a bound for the shorter
    base and length, via 2^(m-1) <= x^(m-1) < R_m(x) = R_n(y)
    < 2 * y^(n-1). -/
theorem length_le_of_repunit_eq {x y m n B0 : ℕ} (hx : 2 ≤ x) (hy : 2 ≤ y)
    (hn : 1 ≤ n) (h : repunit x m = repunit y n) (hyB : y ≤ B0)
    (hnB : n ≤ B0) (hB0 : 1 ≤ B0) : m ≤ 2 * B0 ^ B0 + B0 := by
  have hpow : 1 ≤ B0 ^ B0 := one_le_pow₀ hB0
  rcases m with _ | _ | s
  · omega
  · omega
  · have h1 : s + 1 < 2 ^ (s + 1) := Nat.lt_two_pow_self
    have h2 : 2 ^ (s + 1) ≤ x ^ (s + 1) :=
      pow_le_pow_left₀ (by norm_num) hx _
    have h3 : x ^ (s + 1) < repunit x (s + 2) := by
      have hpos := repunit_pos_of_pos (b := x) (d := s + 1) (by omega)
      calc x ^ (s + 1) < repunit x (s + 1) + x ^ (s + 1) := by omega
        _ = repunit x (s + 2) := (repunit_succ x (s + 1)).symm
    have h4 : repunit y n < 2 * y ^ (n - 1) := repunit_lt_two_pow hy hn
    have h5 : y ^ (n - 1) ≤ B0 ^ B0 :=
      le_trans (pow_le_pow_left₀ (Nat.zero_le y) hyB _)
        (pow_le_pow_right₀ hB0 (by omega))
    have h' : repunit x (s + 2) = repunit y n := h
    omega

/-- AbcNat with a positive constant, by replacing K with K + 1. -/
theorem abcNat_exists_pos {q : ℕ} (h : AbcNat q) :
    ∃ K : ℕ, 0 < K ∧ ∀ a b c : ℕ, 0 < a → 0 < b → a + b = c →
      Nat.Coprime a b → c ^ q ≤ K * rad (a * b * c) ^ (q + 1) := by
  obtain ⟨K, hK⟩ := h
  refine ⟨K + 1, by omega, fun a b c ha hb hab hcop =>
    le_trans (hK a b c ha hb hab hcop) ?_⟩
  exact Nat.mul_le_mul_right _ (by omega)

/-- The coprime triple obtained by dividing A + B = C by
    g = gcd A B.  Only the two left numerators enter the gcd;
    g divides C because it divides A + B. -/
theorem triple_of_add {A B C : ℕ} (hA : 0 < A) (hB : 0 < B)
    (hAB : A + B = C) :
    ∃ a b c g : ℕ, 0 < g ∧ g * a = A ∧ g * b = B ∧ g * c = C ∧
      0 < a ∧ 0 < b ∧ a + b = c ∧ Nat.Coprime a b := by
  have hgpos : 0 < Nat.gcd A B := Nat.gcd_pos_of_pos_left B hA
  have hgA : Nat.gcd A B ∣ A := Nat.gcd_dvd_left A B
  have hgB : Nat.gcd A B ∣ B := Nat.gcd_dvd_right A B
  have hgC : Nat.gcd A B ∣ C := by
    rw [← hAB]
    exact dvd_add hgA hgB
  refine ⟨A / Nat.gcd A B, B / Nat.gcd A B, C / Nat.gcd A B, Nat.gcd A B,
    hgpos, Nat.mul_div_cancel' hgA, Nat.mul_div_cancel' hgB,
    Nat.mul_div_cancel' hgC,
    Nat.div_pos (Nat.le_of_dvd hA hgA) hgpos,
    Nat.div_pos (Nat.le_of_dvd hB hgB) hgpos, ?_,
    Nat.coprime_div_gcd_div_gcd hgpos⟩
  apply Nat.eq_of_mul_eq_mul_left hgpos
  rw [mul_add, Nat.mul_div_cancel' hgA, Nat.mul_div_cancel' hgB,
    Nat.mul_div_cancel' hgC, hAB]

theorem rad_le_of_mul_eq {a A g : ℕ} (h : g * a = A) (hA : 0 < A) :
    rad a ≤ rad A :=
  rad_le_of_dvd ⟨g, by rw [mul_comm, h]⟩ hA

theorem sub_one_mul_three_add {x X : ℕ} (hx : 1 ≤ x) :
    (x - 1) * (3 * X) + 3 * X = 3 * (x * X) := by
  obtain ⟨a, rfl⟩ : ∃ a, x = a + 1 := ⟨x - 1, by omega⟩
  rw [Nat.add_sub_cancel]
  ring

/-- Case 1 key identity: (x-1) * y^n + (y - x) = (y-1) * x^m. -/
theorem case1_key {x y m n : ℕ} (hx : 2 ≤ x) (hxy : x < y)
    (h : repunit x m = repunit y n) :
    (x - 1) * y ^ n + (y - x) = (y - 1) * x ^ m := by
  have h1 := sub_one_mul_repunit_add_one (b := x) (by omega) m
  rw [h] at h1
  have h2 := sub_one_mul_repunit_add_one (b := y) (by omega) n
  have hi : (y - 1) * x ^ m
      = (x - 1) * (y - 1) * repunit y n + (y - 1) := by
    calc (y - 1) * x ^ m = (y - 1) * ((x - 1) * repunit y n + 1) := by
          rw [← h1]
      _ = (x - 1) * (y - 1) * repunit y n + (y - 1) := by ring
  have hii : (x - 1) * y ^ n
      = (x - 1) * (y - 1) * repunit y n + (x - 1) := by
    calc (x - 1) * y ^ n = (x - 1) * ((y - 1) * repunit y n + 1) := by
          rw [← h2]
      _ = (x - 1) * (y - 1) * repunit y n + (x - 1) := by ring
  omega

/-- Case 2 key identity: (x-1) * (2*y+1)^2 + (3*x+1) = 4 * x^m. -/
theorem case2_key {x y m : ℕ} (hx : 2 ≤ x)
    (h : repunit x m = repunit y 3) :
    (x - 1) * (2 * y + 1) ^ 2 + (3 * x + 1) = 4 * x ^ m := by
  have h1 := sub_one_mul_repunit_add_one (b := x) (by omega) m
  have hR : repunit x m = y ^ 2 + y + 1 := by rw [h, repunit_three]
  rw [hR] at h1
  have hid : (2 * y + 1) ^ 2 + 3 = 4 * (y ^ 2 + y + 1) := by ring
  have hA : (x - 1) * (2 * y + 1) ^ 2 + 3 * (x - 1)
      = 4 * ((x - 1) * (y ^ 2 + y + 1)) := by
    calc (x - 1) * (2 * y + 1) ^ 2 + 3 * (x - 1)
        = (x - 1) * ((2 * y + 1) ^ 2 + 3) := by ring
      _ = (x - 1) * (4 * (y ^ 2 + y + 1)) := by rw [hid]
      _ = 4 * ((x - 1) * (y ^ 2 + y + 1)) := by ring
  omega

/-- The (3,4) case, elementarily: R_4(x) = R_3(y) has no solutions
    with x, y >= 2.  Difference of pronics: (y - x) * (y + x + 1)
    = x^3 with coprime factors, so both factors are cubes,
    y - x = a^3 and y + x + 1 = b^3 with x = a * b, and then
    (b - a) * (b^2 + a*b + a^2) = 2 * a * b + 1, impossible since
    the left side is at least b^2 + a*b + a^2 > 2 * a * b + 1. -/
theorem case34 {x y : ℕ} (hx : 2 ≤ x) (hy : 2 ≤ y)
    (h : repunit x 4 = repunit y 3) : False := by
  rw [repunit_four, repunit_three] at h
  have hEq : x ^ 3 + x ^ 2 + x = y ^ 2 + y := by omega
  have hxy : x < y := by
    by_contra hcon
    push_neg at hcon
    have hle : y ^ 2 + y ≤ x ^ 2 + x :=
      add_le_add (pow_le_pow_left₀ (Nat.zero_le y) hcon 2) hcon
    have hpos : 0 < x ^ 3 := pow_pos (by omega) 3
    omega
  have hprod : (y - x) * (y + x + 1) = x ^ 3 := by
    have hid : (y - x) * (y + x + 1) + (x ^ 2 + x) = y ^ 2 + y := by
      obtain ⟨a, rfl⟩ : ∃ a, y = x + a := ⟨y - x, by omega⟩
      rw [Nat.add_sub_cancel_left]
      ring
    omega
  have hcop : Nat.Coprime (y - x) (y + x + 1) := by
    apply Nat.coprime_of_dvd'
    intro p hp hpA hpB
    have hp2x : p ∣ 2 * x + 1 := by
      have hsub := Nat.dvd_sub hpB hpA
      have heq : y + x + 1 - (y - x) = 2 * x + 1 := by omega
      rwa [heq] at hsub
    have hpx3 : p ∣ x ^ 3 := hprod ▸ dvd_mul_of_dvd_left hpA _
    have hpx : p ∣ x := hp.dvd_of_dvd_pow hpx3
    have h1 : p ∣ (2 * x + 1) - 2 * x :=
      Nat.dvd_sub hp2x (dvd_mul_of_dvd_right hpx 2)
    have heq : 2 * x + 1 - 2 * x = 1 := by omega
    rwa [heq] at h1
  have hcop_eq : Nat.gcd (y - x) (y + x + 1) = 1 := hcop
  have hunit : IsUnit (gcd (y - x) (y + x + 1)) := by
    rw [gcd_eq_nat_gcd, hcop_eq]
    exact isUnit_one
  have hunit' : IsUnit (gcd (y + x + 1) (y - x)) := by
    rw [gcd_eq_nat_gcd, Nat.gcd_comm, hcop_eq]
    exact isUnit_one
  obtain ⟨a, ha⟩ := exists_eq_pow_of_mul_eq_pow hunit hprod
  obtain ⟨b, hb⟩ := exists_eq_pow_of_mul_eq_pow hunit'
    (by rw [mul_comm]; exact hprod)
  have hab : a < b := by
    by_contra hcon
    push_neg at hcon
    have hle : b ^ 3 ≤ a ^ 3 := pow_le_pow_left₀ (Nat.zero_le b) hcon 3
    omega
  have ha1 : 1 ≤ a := by
    by_contra hcon
    push_neg at hcon
    have ha0 : a = 0 := by omega
    subst ha0
    simp at ha
    omega
  have hxab : x = a * b := by
    have hcube : (a * b) ^ 3 = x ^ 3 := by
      rw [mul_pow, ← ha, ← hb, hprod]
    exact le_antisymm
      (le_of_pow_le_pow_left₀ (by norm_num) (Nat.zero_le _) hcube.ge)
      (le_of_pow_le_pow_left₀ (by norm_num) (Nat.zero_le x) hcube.le)
  have hdiff : b ^ 3 = a ^ 3 + (2 * (a * b) + 1) := by omega
  have hfact : (b - a) * (b ^ 2 + a * b + a ^ 2) = 2 * (a * b) + 1 := by
    obtain ⟨c, rfl⟩ : ∃ c, b = a + 1 + c := ⟨b - (a + 1), by omega⟩
    have hsub : a + 1 + c - a = 1 + c := by omega
    rw [hsub]
    have hid : (a + 1 + c) ^ 3
        = a ^ 3 + (1 + c) * ((a + 1 + c) ^ 2 + a * (a + 1 + c) + a ^ 2) := by
      ring
    omega
  have h1 : a * b < b ^ 2 := by
    calc a * b < b * b := mul_lt_mul_of_pos_right hab (by omega)
      _ = b ^ 2 := by ring
  have h2 : 1 ≤ a ^ 2 := one_le_pow₀ ha1
  have h3 : 2 * (a * b) + 1 < (b - a) * (b ^ 2 + a * b + a ^ 2) := by
    calc 2 * (a * b) + 1 < b ^ 2 + a * b + a ^ 2 := by omega
      _ = 1 * (b ^ 2 + a * b + a ^ 2) := by ring
      _ ≤ (b - a) * (b ^ 2 + a * b + a ^ 2) :=
          Nat.mul_le_mul_right _ (by omega)
  omega

/-- Case 1: assuming AbcNat 20, solutions with shorter length
    n >= 4 are bounded.  The bound B depends only on the abc
    constant. -/
theorem case1_bound (h20 : AbcNat 20) :
    ∃ B : ℕ, ∀ x y m n : ℕ, 2 ≤ x → 2 ≤ y → 4 ≤ n → n < m →
      repunit x m = repunit y n → x ≤ B ∧ y ≤ B ∧ m ≤ B ∧ n ≤ B := by
  obtain ⟨K, hKpos, hK⟩ := abcNat_exists_pos h20
  refine ⟨2 * (2048 * (K + 1) ^ 2 + 5) ^ (2048 * (K + 1) ^ 2 + 5)
    + (2048 * (K + 1) ^ 2 + 5), ?_⟩
  intro x y m n hx hy hn hnm h
  set B0 := 2048 * (K + 1) ^ 2 + 5 with hB0def
  have hB0 : 1 ≤ B0 := by omega
  have hxy : x < y := by
    by_contra hcon
    push_neg at hcon
    have hlt : repunit y n < repunit y m := by
      obtain ⟨t, rfl⟩ : ∃ t, m = n + 1 + t := ⟨m - (n + 1), by omega⟩
      have heq : n + 1 + t = n + (1 + t) := by ring
      rw [heq, repunit_add_length]
      have hpos : 0 < y ^ n * repunit y (1 + t) :=
        mul_pos (pow_pos (by omega) n)
          (repunit_pos_of_pos (by omega))
      omega
    have hle : repunit y m ≤ repunit x m := repunit_mono_base hcon
    omega
  obtain ⟨k, rfl⟩ : ∃ k, n = k + 4 := ⟨n - 4, by omega⟩
  obtain ⟨a, b, c, g, hgpos, hga, hgb, hgc, ha, hb, habc, hcop⟩ :=
    triple_of_add
      (show 0 < (x - 1) * y ^ (k + 4) from
        mul_pos (by omega) (pow_pos (by omega) _))
      (show 0 < y - x from by omega)
      (case1_key hx hxy h)
  have habc20 : c ^ 20 ≤ K * rad (a * b * c) ^ 21 :=
    hK a b c ha hb habc hcop
  have hra : rad a ≤ (x - 1) * y := by
    calc rad a ≤ rad ((x - 1) * y ^ (k + 4)) :=
          rad_le_of_mul_eq hga
            (mul_pos (by omega) (pow_pos (by omega) _))
      _ ≤ rad (x - 1) * rad (y ^ (k + 4)) := rad_mul_le _ _
      _ = rad (x - 1) * rad y := by rw [rad_pow (by omega)]
      _ ≤ (x - 1) * y :=
          mul_le_mul (rad_le_self (by omega)) (rad_le_self (by omega))
            (Nat.zero_le _) (Nat.zero_le _)
  have hrc : rad c ≤ (y - 1) * x := by
    calc rad c ≤ rad ((y - 1) * x ^ m) :=
          rad_le_of_mul_eq hgc
            (mul_pos (by omega) (pow_pos (by omega) _))
      _ ≤ rad (y - 1) * rad (x ^ m) := rad_mul_le _ _
      _ = rad (y - 1) * rad x := by rw [rad_pow (by omega)]
      _ ≤ (y - 1) * x :=
          mul_le_mul (rad_le_self (by omega)) (rad_le_self (by omega))
            (Nat.zero_le _) (Nat.zero_le _)
  have hrb : rad b ≤ b := rad_le_self hb
  have hradprod : rad (a * b * c) ≤ ((x - 1) * y) * b * ((y - 1) * x) :=
    le_trans (rad_mul_mul_le a b c)
      (mul_le_mul (mul_le_mul hra hrb (Nat.zero_le _) (Nat.zero_le _))
        hrc (Nat.zero_le _) (Nat.zero_le _))
  have hgrad : g * rad (a * b * c)
      ≤ x * (x - 1) * y * (y - 1) * (y - x) := by
    calc g * rad (a * b * c) ≤ g * (((x - 1) * y) * b * ((y - 1) * x)) :=
          Nat.mul_le_mul_left g hradprod
      _ = (x * (x - 1) * y * (y - 1)) * (g * b) := by ring
      _ = x * (x - 1) * y * (y - 1) * (y - x) := by rw [hgb]
  have hrad_le : rad (a * b * c) ≤ x ^ 2 * y ^ 3 := by
    calc rad (a * b * c) ≤ g * rad (a * b * c) :=
          Nat.le_mul_of_pos_left _ hgpos
      _ ≤ x * (x - 1) * y * (y - 1) * (y - x) := hgrad
      _ ≤ x * x * y * y * y :=
          mul_le_mul
            (mul_le_mul
              (mul_le_mul
                (mul_le_mul le_rfl (by omega) (Nat.zero_le _)
                  (Nat.zero_le _))
                le_rfl (Nat.zero_le _) (Nat.zero_le _))
              (by omega) (Nat.zero_le _) (Nat.zero_le _))
            (by omega) (Nat.zero_le _) (Nat.zero_le _)
      _ = x ^ 2 * y ^ 3 := by ring
  have hyexp2 : y ^ (k + 2) = y * y ^ (k + 1) := pow_succ' y (k + 1)
  have hyexp3 : y ^ (k + 3) = y * y ^ (k + 2) := pow_succ' y (k + 2)
  have hsub : (x - 1) * (y - x) * y ^ (k + 2) ≤ x ^ m := by
    have hlt : (x - 1) * y ^ (k + 3) < x ^ m := by
      have h1 := sub_one_mul_repunit_add_one (b := x) (by omega) m
      rw [h] at h1
      have h2 : y ^ (k + 3) < repunit y (k + 4) := by
        have hpos := repunit_pos_of_pos (b := y) (d := k + 3) (by omega)
        calc y ^ (k + 3) < repunit y (k + 3) + y ^ (k + 3) := by omega
          _ = repunit y (k + 4) := (repunit_succ y (k + 3)).symm
      have h3 : (x - 1) * y ^ (k + 3) < (x - 1) * repunit y (k + 4) :=
        mul_lt_mul_of_pos_left h2 (by omega)
      omega
    calc (x - 1) * (y - x) * y ^ (k + 2)
        ≤ (x - 1) * y * y ^ (k + 2) :=
          Nat.mul_le_mul_right _ (Nat.mul_le_mul_left _ (by omega))
      _ = (x - 1) * y ^ (k + 3) := by rw [hyexp3]; ring
      _ ≤ x ^ m := hlt.le
  have hkey : rad (a * b * c) * y ^ (k + 1) ≤ c * x := by
    apply Nat.le_of_mul_le_mul_left _ hgpos
    calc g * (rad (a * b * c) * y ^ (k + 1))
        = (g * rad (a * b * c)) * y ^ (k + 1) := by ring
      _ ≤ (x * (x - 1) * y * (y - 1) * (y - x)) * y ^ (k + 1) :=
          Nat.mul_le_mul_right _ hgrad
      _ = (y - 1) * (x * ((x - 1) * (y - x) * y ^ (k + 2))) := by
          rw [hyexp2]; ring
      _ ≤ (y - 1) * (x * x ^ m) :=
          Nat.mul_le_mul_left _ (Nat.mul_le_mul_left x hsub)
      _ = ((y - 1) * x ^ m) * x := by ring
      _ = (g * c) * x := by rw [← hgc]
      _ = g * (c * x) := by ring
  have hI : y ^ (20 * k + 17) ≤ K * x ^ 22 := by
    have hraise : (rad (a * b * c) * y ^ (k + 1)) ^ 20 ≤ (c * x) ^ 20 :=
      pow_le_pow_left₀ (Nat.zero_le _) hkey 20
    have hexp1 : (k + 1) * 20 = 20 * k + 20 := by ring
    have hstep : rad (a * b * c) ^ 20 * y ^ (20 * k + 20)
        ≤ K * rad (a * b * c) ^ 21 * x ^ 20 := by
      calc rad (a * b * c) ^ 20 * y ^ (20 * k + 20)
          = (rad (a * b * c) * y ^ (k + 1)) ^ 20 := by
            rw [mul_pow, ← pow_mul, hexp1]
        _ ≤ (c * x) ^ 20 := hraise
        _ = c ^ 20 * x ^ 20 := mul_pow c x 20
        _ ≤ (K * rad (a * b * c) ^ 21) * x ^ 20 :=
            Nat.mul_le_mul_right _ habc20
        _ = K * rad (a * b * c) ^ 21 * x ^ 20 := by ring
    have hcancel : y ^ (20 * k + 20) ≤ K * rad (a * b * c) * x ^ 20 := by
      apply Nat.le_of_mul_le_mul_left _ (pow_pos (rad_pos (a * b * c)) 20)
      calc rad (a * b * c) ^ 20 * y ^ (20 * k + 20)
          ≤ K * rad (a * b * c) ^ 21 * x ^ 20 := hstep
        _ = rad (a * b * c) ^ 20 * (K * rad (a * b * c) * x ^ 20) := by
            ring
    have hstep2 : y ^ (20 * k + 20) ≤ y ^ 3 * (K * x ^ 22) :=
      le_trans hcancel (by
        calc K * rad (a * b * c) * x ^ 20 ≤ K * (x ^ 2 * y ^ 3) * x ^ 20 :=
              Nat.mul_le_mul_right _
                (Nat.mul_le_mul_left K hrad_le)
          _ = y ^ 3 * (K * x ^ 22) := by ring)
    have hexp2 : y ^ (20 * k + 20) = y ^ 3 * y ^ (20 * k + 17) := by
      rw [← pow_add]
      congr 1
      ring
    rw [hexp2] at hstep2
    exact Nat.le_of_mul_le_mul_left hstep2 (pow_pos (by omega) 3)
  have hxpow : x ^ (k + 4) ≤ 2 * y ^ (k + 3) := by
    obtain ⟨s, rfl⟩ : ∃ s, m = s + 1 := ⟨m - 1, by omega⟩
    have h1 : x ^ (k + 4) ≤ x ^ s :=
      pow_le_pow_right₀ (by omega) (by omega)
    have h2 : x ^ s < repunit x (s + 1) := by
      have hpos := repunit_pos_of_pos (b := x) (d := s) (by omega)
      calc x ^ s < repunit x s + x ^ s := by omega
        _ = repunit x (s + 1) := (repunit_succ x s).symm
    have h3 : repunit y (k + 4) < 2 * y ^ (k + 3) :=
      repunit_lt_two_pow hy (by omega)
    omega
  have hKB : K ≤ B0 := by
    calc K ≤ K + 1 := by omega
      _ ≤ (K + 1) ^ 2 := le_self_pow₀ (by omega) (by norm_num)
      _ ≤ 2048 * (K + 1) ^ 2 := Nat.le_mul_of_pos_left _ (by norm_num)
      _ ≤ B0 := by omega
  have hyB : y ≤ B0 ∧ k + 4 ≤ B0 := by
    rcases k with _ | j
    · have hI0 : y ^ 17 ≤ K * x ^ 22 := hI
      have hx4 : x ^ 4 ≤ 2 * y ^ 3 := hxpow
      have hy2 : y ^ 2 ≤ 2 ^ 22 * K ^ 4 := by
        have hraise : (y ^ 17) ^ 4 ≤ (K * x ^ 22) ^ 4 :=
          pow_le_pow_left₀ (Nat.zero_le _) hI0 4
        have hstep : y ^ 68 ≤ 2 ^ 22 * K ^ 4 * y ^ 66 := by
          calc y ^ 68 = (y ^ 17) ^ 4 := by
                have hexp17 : 17 * 4 = 68 := by norm_num
                rw [← pow_mul, hexp17]
            _ ≤ (K * x ^ 22) ^ 4 := hraise
            _ = K ^ 4 * (x ^ 4) ^ 22 := by ring
            _ ≤ K ^ 4 * (2 * y ^ 3) ^ 22 :=
                Nat.mul_le_mul_left _
                  (pow_le_pow_left₀ (Nat.zero_le _) hx4 22)
            _ = 2 ^ 22 * K ^ 4 * y ^ 66 := by
                rw [mul_pow, ← pow_mul]
                ring
        have hexp : y ^ 68 = y ^ 66 * y ^ 2 := pow_add y 66 2
        rw [hexp] at hstep
        have hstep' : y ^ 66 * y ^ 2 ≤ y ^ 66 * (2 ^ 22 * K ^ 4) := by
          calc y ^ 66 * y ^ 2 ≤ 2 ^ 22 * K ^ 4 * y ^ 66 := hstep
            _ = y ^ 66 * (2 ^ 22 * K ^ 4) := by ring
        by_contra hcon
        push_neg at hcon
        have hlt := mul_lt_mul_of_pos_left hcon (pow_pos (show 0 < y by omega) 66)
        linarith [hstep', hlt]
      have hy_le : y ≤ 2048 * K ^ 2 :=
        le_of_pow_le_pow_left₀ (show (2 : ℕ) ≠ 0 by norm_num) (Nat.zero_le _)
          (by calc y ^ 2 ≤ 2 ^ 22 * K ^ 4 := hy2
            _ = (2048 * K ^ 2) ^ 2 := by ring)
      constructor
      · calc y ≤ 2048 * K ^ 2 := hy_le
          _ ≤ 2048 * (K + 1) ^ 2 :=
              Nat.mul_le_mul_left _
                (pow_le_pow_left₀ (Nat.zero_le K) (by omega) 2)
          _ ≤ B0 := by omega
      · omega
    · have hI' : y ^ 22 * y ^ (20 * j + 15) ≤ K * y ^ 22 := by
        calc y ^ 22 * y ^ (20 * j + 15) = y ^ (20 * (j + 1) + 17) := by
              rw [← pow_add]
              congr 1
              ring
          _ ≤ K * x ^ 22 := hI
          _ ≤ K * y ^ 22 :=
              Nat.mul_le_mul_left K
                (pow_le_pow_left₀ (Nat.zero_le x) hxy.le 22)
      have hmain : y ^ (20 * j + 15) ≤ K := by
        apply Nat.le_of_mul_le_mul_left _ (pow_pos (show 0 < y by omega) 22)
        calc y ^ 22 * y ^ (20 * j + 15) ≤ K * y ^ 22 := hI'
          _ = y ^ 22 * K := by ring
      constructor
      · calc y ≤ y ^ (20 * j + 15) :=
              le_self_pow₀ (by omega) (by omega)
          _ ≤ K := hmain
          _ ≤ B0 := hKB
      · calc j + 1 + 4 ≤ 20 * j + 15 := by omega
          _ ≤ 2 ^ (20 * j + 15) := Nat.lt_two_pow_self.le
          _ ≤ y ^ (20 * j + 15) :=
              pow_le_pow_left₀ (by norm_num) (by omega) _
          _ ≤ K := hmain
          _ ≤ B0 := hKB
  have hmB : m ≤ 2 * B0 ^ B0 + B0 :=
    length_le_of_repunit_eq hx hy (by omega) h hyB.1 hyB.2 hB0
  refine ⟨by omega, by omega, hmB, by omega⟩

/-- Case 2: assuming AbcNat 20 (used directly at q = 20),
    solutions with shorter length 3 and longer length m >= 6 are
    bounded.  The bound B depends only on the abc constant. -/
theorem case2_bound (h20 : AbcNat 20) :
    ∃ B : ℕ, ∀ x y m : ℕ, 2 ≤ x → 2 ≤ y → 6 ≤ m →
      repunit x m = repunit y 3 → x ≤ B ∧ y ≤ B ∧ m ≤ B := by
  obtain ⟨K, hKpos, hK⟩ := abcNat_exists_pos h20
  refine ⟨6 * 8 ^ 20 * (K + 1)
    * (36 * 8 ^ 40 * (K + 1) ^ 2 + 10) ^ 43
    + (36 * 8 ^ 40 * (K + 1) ^ 2 + 10), ?_⟩
  intro x y m hx hy hm h
  set B0 := 36 * 8 ^ 40 * (K + 1) ^ 2 + 10 with hB0def
  obtain ⟨t, rfl⟩ : ∃ t, m = t + 6 := ⟨m - 6, by omega⟩
  obtain ⟨a, b, c, g, hgpos, hga, hgb, hgc, ha, hb, habc, hcop⟩ :=
    triple_of_add
      (show 0 < (x - 1) * (2 * y + 1) ^ 2 from
        mul_pos (by omega) (pow_pos (by omega) _))
      (show 0 < 3 * x + 1 from by omega)
      (case2_key hx h)
  have habc20 : c ^ 20 ≤ K * rad (a * b * c) ^ 21 :=
    hK a b c ha hb habc hcop
  have hra : rad a ≤ (x - 1) * (2 * y + 1) := by
    calc rad a ≤ rad ((x - 1) * (2 * y + 1) ^ 2) :=
          rad_le_of_mul_eq hga
            (mul_pos (by omega) (pow_pos (by omega) _))
      _ ≤ rad (x - 1) * rad ((2 * y + 1) ^ 2) := rad_mul_le _ _
      _ = rad (x - 1) * rad (2 * y + 1) := by rw [rad_sq]
      _ ≤ (x - 1) * (2 * y + 1) :=
          mul_le_mul (rad_le_self (by omega)) (rad_le_self (by omega))
            (Nat.zero_le _) (Nat.zero_le _)
  have hrc : rad c ≤ 2 * x := by
    calc rad c ≤ rad (4 * x ^ (t + 6)) :=
          rad_le_of_mul_eq hgc
            (mul_pos (by norm_num) (pow_pos (by omega) _))
      _ ≤ rad 4 * rad (x ^ (t + 6)) := rad_mul_le _ _
      _ = 2 * rad x := by rw [rad_four, rad_pow (by omega)]
      _ ≤ 2 * x :=
          Nat.mul_le_mul_left 2 (rad_le_self (by omega))
  have hrb : rad b ≤ b := rad_le_self hb
  have hradprod : rad (a * b * c)
      ≤ ((x - 1) * (2 * y + 1)) * b * (2 * x) :=
    le_trans (rad_mul_mul_le a b c)
      (mul_le_mul (mul_le_mul hra hrb (Nat.zero_le _) (Nat.zero_le _))
        hrc (Nat.zero_le _) (Nat.zero_le _))
  have hb_le : b ≤ 3 * x + 1 := by
    calc b ≤ g * b := Nat.le_mul_of_pos_left b hgpos
      _ = 3 * x + 1 := hgb
  have hpoly : 2 * x * (x - 1) * (3 * x + 1) ≤ 6 * x ^ 3 := by
    have hid : 2 * x * (x - 1) * (3 * x + 1) + (4 * x ^ 2 + 2 * x)
        = 6 * x ^ 3 := by
      obtain ⟨a, rfl⟩ : ∃ a, x = a + 1 := ⟨x - 1, by omega⟩
      rw [Nat.add_sub_cancel]
      ring
    omega
  have hrad_le : rad (a * b * c) ≤ 6 * x ^ 3 * (2 * y + 1) := by
    calc rad (a * b * c) ≤ ((x - 1) * (2 * y + 1)) * b * (2 * x) :=
          hradprod
      _ ≤ ((x - 1) * (2 * y + 1)) * (3 * x + 1) * (2 * x) :=
          mul_le_mul
            (mul_le_mul le_rfl hb_le (Nat.zero_le _) (Nat.zero_le _))
            le_rfl (Nat.zero_le _) (Nat.zero_le _)
      _ = (2 * x * (x - 1) * (3 * x + 1)) * (2 * y + 1) := by ring
      _ ≤ (6 * x ^ 3) * (2 * y + 1) := Nat.mul_le_mul_right _ hpoly
      _ = 6 * x ^ 3 * (2 * y + 1) := by ring
  have hkey : rad (a * b * c) * (2 * y + 1) ≤ 8 * x ^ 2 * c := by
    have hpoly2 : 2 * x * (3 * x + 1) ≤ 8 * x ^ 2 := by
      have hx2 : x ≤ x ^ 2 := le_self_pow₀ (by omega) (by norm_num)
      have hid : 2 * x * (3 * x + 1) = 6 * x ^ 2 + 2 * x := by ring
      omega
    have hA_le : (x - 1) * (2 * y + 1) ^ 2 ≤ 4 * x ^ (t + 6) := by
      have hkeyeq := case2_key hx h
      omega
    apply Nat.le_of_mul_le_mul_left _ hgpos
    calc g * (rad (a * b * c) * (2 * y + 1))
        ≤ g * ((((x - 1) * (2 * y + 1)) * b * (2 * x)) * (2 * y + 1)) :=
          Nat.mul_le_mul_left g (Nat.mul_le_mul_right _ hradprod)
      _ = (2 * x) * (g * b) * ((x - 1) * (2 * y + 1) ^ 2) := by ring
      _ = (2 * x * (3 * x + 1)) * ((x - 1) * (2 * y + 1) ^ 2) := by
          rw [hgb]
      _ ≤ (8 * x ^ 2) * (4 * x ^ (t + 6)) :=
          mul_le_mul hpoly2 hA_le (Nat.zero_le _) (Nat.zero_le _)
      _ = 8 * x ^ 2 * (g * c) := by rw [hgc]
      _ = g * (8 * x ^ 2 * c) := by ring
  have hu19 : (2 * y + 1) ^ 19 ≤ 6 * 8 ^ 20 * K * x ^ 43 := by
    have hraise : (rad (a * b * c) * (2 * y + 1)) ^ 20
        ≤ (8 * x ^ 2 * c) ^ 20 :=
      pow_le_pow_left₀ (Nat.zero_le _) hkey 20
    have hstep : rad (a * b * c) ^ 20 * (2 * y + 1) ^ 20
        ≤ 8 ^ 20 * x ^ 40 * (K * rad (a * b * c) ^ 21) := by
      calc rad (a * b * c) ^ 20 * (2 * y + 1) ^ 20
          = (rad (a * b * c) * (2 * y + 1)) ^ 20 := by rw [mul_pow]
        _ ≤ (8 * x ^ 2 * c) ^ 20 := hraise
        _ = 8 ^ 20 * x ^ 40 * c ^ 20 := by ring
        _ ≤ 8 ^ 20 * x ^ 40 * (K * rad (a * b * c) ^ 21) :=
            Nat.mul_le_mul_left _ habc20
    have hcancel : (2 * y + 1) ^ 20
        ≤ 8 ^ 20 * x ^ 40 * (K * rad (a * b * c)) := by
      apply Nat.le_of_mul_le_mul_left _ (pow_pos (rad_pos (a * b * c)) 20)
      calc rad (a * b * c) ^ 20 * (2 * y + 1) ^ 20
          ≤ 8 ^ 20 * x ^ 40 * (K * rad (a * b * c) ^ 21) := hstep
        _ = rad (a * b * c) ^ 20
            * (8 ^ 20 * x ^ 40 * (K * rad (a * b * c))) := by ring
    have hstep2 : (2 * y + 1) ^ 20
        ≤ (2 * y + 1) * (6 * 8 ^ 20 * K * x ^ 43) :=
      le_trans hcancel (by
        calc 8 ^ 20 * x ^ 40 * (K * rad (a * b * c))
            ≤ 8 ^ 20 * x ^ 40 * (K * (6 * x ^ 3 * (2 * y + 1))) :=
              Nat.mul_le_mul_left _
                (Nat.mul_le_mul_left K hrad_le)
          _ = (2 * y + 1) * (6 * 8 ^ 20 * K * x ^ 43) := by ring)
    have hpow : (2 * y + 1) ^ 20 = (2 * y + 1) * (2 * y + 1) ^ 19 :=
      pow_succ' (2 * y + 1) 19
    rw [hpow] at hstep2
    exact Nat.le_of_mul_le_mul_left hstep2 (by omega)
  have hlow : 3 * x ^ (t + 5) ≤ (2 * y + 1) ^ 2 := by
    have hX : 32 ≤ x ^ (t + 5) := by
      calc (32 : ℕ) = 2 ^ 5 := by norm_num
        _ ≤ x ^ 5 := pow_le_pow_left₀ (by norm_num) hx 5
        _ ≤ x ^ (t + 5) := pow_le_pow_right₀ (by omega) (by omega)
    have hxX : 3 * x + 1 ≤ x * x ^ (t + 5) := by
      calc 3 * x + 1 ≤ 32 * x := by omega
        _ ≤ x ^ (t + 5) * x := Nat.mul_le_mul_right x hX
        _ = x * x ^ (t + 5) := by ring
    have hid := sub_one_mul_three_add (x := x) (X := x ^ (t + 5))
      (by omega)
    have hx6 : x ^ (t + 6) = x * x ^ (t + 5) := pow_succ' x (t + 5)
    have hmul : (x - 1) * (3 * x ^ (t + 5))
        ≤ (x - 1) * (2 * y + 1) ^ 2 := by
      have hkeyeq := case2_key hx h
      omega
    exact Nat.le_of_mul_le_mul_left hmul (by omega)
  have hfinal : 3 ^ 19 * x ^ (19 * t + 9) ≤ 36 * 8 ^ 40 * K ^ 2 := by
    have hsq : ((2 * y + 1) ^ 19) ^ 2 ≤ (6 * 8 ^ 20 * K * x ^ 43) ^ 2 :=
      pow_le_pow_left₀ (Nat.zero_le _) hu19 2
    have hlow19 : (3 * x ^ (t + 5)) ^ 19 ≤ ((2 * y + 1) ^ 2) ^ 19 :=
      pow_le_pow_left₀ (Nat.zero_le _) hlow 19
    have hexp1 : (t + 5) * 19 = 19 * t + 95 := by ring
    have hstep : 3 ^ 19 * x ^ (19 * t + 95)
        ≤ 36 * 8 ^ 40 * K ^ 2 * x ^ 86 := by
      calc 3 ^ 19 * x ^ (19 * t + 95) = (3 * x ^ (t + 5)) ^ 19 := by
            rw [mul_pow, ← pow_mul, hexp1]
        _ ≤ ((2 * y + 1) ^ 2) ^ 19 := hlow19
        _ = ((2 * y + 1) ^ 19) ^ 2 := by
            have hexp19 : 2 * 19 = 19 * 2 := by norm_num
            rw [← pow_mul, ← pow_mul, hexp19]
        _ ≤ (6 * 8 ^ 20 * K * x ^ 43) ^ 2 := hsq
        _ = 36 * 8 ^ 40 * K ^ 2 * x ^ 86 := by ring
    have hexp2 : 19 * t + 95 = 86 + (19 * t + 9) := by ring
    apply Nat.le_of_mul_le_mul_left _ (pow_pos (show 0 < x by omega) 86)
    calc x ^ 86 * (3 ^ 19 * x ^ (19 * t + 9))
        = 3 ^ 19 * x ^ (19 * t + 95) := by
          rw [hexp2, pow_add]; ring
      _ ≤ 36 * 8 ^ 40 * K ^ 2 * x ^ 86 := hstep
      _ = x ^ 86 * (36 * 8 ^ 40 * K ^ 2) := by ring
  have hKB : 36 * 8 ^ 40 * K ^ 2 ≤ B0 := by
    calc 36 * 8 ^ 40 * K ^ 2 ≤ 36 * 8 ^ 40 * (K + 1) ^ 2 :=
          Nat.mul_le_mul_left _
            (pow_le_pow_left₀ (Nat.zero_le K) (by omega) 2)
      _ ≤ B0 := by omega
  have hxB : x ≤ B0 := by
    calc x ≤ x ^ (19 * t + 9) := le_self_pow₀ (by omega) (by omega)
      _ ≤ 3 ^ 19 * x ^ (19 * t + 9) :=
          Nat.le_mul_of_pos_left _ (by positivity)
      _ ≤ 36 * 8 ^ 40 * K ^ 2 := hfinal
      _ ≤ B0 := hKB
  have hmB : t + 6 ≤ B0 := by
    calc t + 6 ≤ 19 * t + 9 := by omega
      _ ≤ 2 ^ (19 * t + 9) := Nat.lt_two_pow_self.le
      _ ≤ x ^ (19 * t + 9) :=
          pow_le_pow_left₀ (by norm_num) hx _
      _ ≤ 3 ^ 19 * x ^ (19 * t + 9) :=
          Nat.le_mul_of_pos_left _ (by positivity)
      _ ≤ 36 * 8 ^ 40 * K ^ 2 := hfinal
      _ ≤ B0 := hKB
  have hyB : y ≤ 6 * 8 ^ 20 * (K + 1) * B0 ^ 43 + B0 := by
    calc y ≤ 2 * y + 1 := by omega
      _ ≤ (2 * y + 1) ^ 19 := le_self_pow₀ (by omega) (by norm_num)
      _ ≤ 6 * 8 ^ 20 * K * x ^ 43 := hu19
      _ ≤ 6 * 8 ^ 20 * (K + 1) * B0 ^ 43 :=
          mul_le_mul
            (Nat.mul_le_mul_left _ (by omega))
            (pow_le_pow_left₀ (Nat.zero_le x) hxB 43)
            (Nat.zero_le _) (Nat.zero_le _)
      _ ≤ 6 * 8 ^ 20 * (K + 1) * B0 ^ 43 + B0 :=
          Nat.le_add_right _ _
  exact ⟨hxB.trans (Nat.le_add_left _ _), hyB,
    hmB.trans (Nat.le_add_left _ _)⟩

/-- Conditional finiteness, boundedness form: assuming AbcNat 20,
    every solution of R_m(x) = R_n(y) with x, y >= 2, m, n >= 3 and
    x ≠ y (the distinctness excludes the trivial diagonal family
    x = y, m = n, which is unbounded) has x, y, m, n bounded by a
    constant depending only on the abc constant.  The proof
    normalizes to shorter length n < m and then swaps, so all
    solutions are covered, not only those with n < m.  Boundary
    lengths (3,4) and (3,5) are the unconditional case34 and
    case35 above. -/
theorem conditional_bound (h20 : AbcNat 20) :
    ∃ B : ℕ, ∀ x y m n : ℕ, 2 ≤ x → 2 ≤ y → 3 ≤ m → 3 ≤ n →
      x ≠ y → repunit x m = repunit y n →
      x ≤ B ∧ y ≤ B ∧ m ≤ B ∧ n ≤ B := by
  obtain ⟨B1, hB1⟩ := case1_bound h20
  obtain ⟨B2, hB2⟩ := case2_bound h20
  refine ⟨B1 + B2 + 5, ?_⟩
  have key : ∀ x y m n : ℕ, 2 ≤ x → 2 ≤ y → 3 ≤ n → n < m →
      repunit x m = repunit y n →
      x ≤ B1 + B2 + 5 ∧ y ≤ B1 + B2 + 5 ∧ m ≤ B1 + B2 + 5 ∧
        n ≤ B1 + B2 + 5 := by
    intro x y m n hx hy hn hnm h
    rcases le_or_gt 4 n with hn4 | hn3
    · obtain ⟨h1, h2, h3, h4⟩ := hB1 x y m n hx hy hn4 hnm h
      refine ⟨by omega, by omega, by omega, by omega⟩
    · have hn_eq : n = 3 := by omega
      subst hn_eq
      rcases lt_or_ge m 6 with hm6 | hm6
      · have hm45 : m = 4 ∨ m = 5 := by omega
        rcases hm45 with rfl | rfl
        · exact (case34 hx hy h).elim
        · obtain ⟨rfl, rfl⟩ := case35 x y hx hy h
          refine ⟨by omega, by omega, by omega, by omega⟩
      · obtain ⟨h1, h2, h3⟩ := hB2 x y m hx hy hm6 h
        refine ⟨by omega, by omega, by omega, by omega⟩
  intro x y m n hx hy hm hn hxy h
  rcases lt_trichotomy m n with hlt | heq | hgt
  · obtain ⟨h1, h2, h3, h4⟩ := key y x n m hy hx hm hlt h.symm
    exact ⟨h2, h1, h4, h3⟩
  · subst heq
    exfalso
    apply hxy
    rcases lt_trichotomy x y with hlt | heq | hgt
    · have hlt' := repunit_lt_base hlt (d := m) (by omega)
      omega
    · exact heq
    · have hlt' := repunit_lt_base hgt (d := m) (by omega)
      omega
  · exact key x y m n hx hy hn hgt h

/-- Same conclusion from standard real abc, via the bridge.  The
    abc hypothesis is in the statement; this is conditional
    finiteness, not a classification. -/
theorem conditional_bound_of_abcReal (h : AbcReal) :
    ∃ B : ℕ, ∀ x y m n : ℕ, 2 ≤ x → 2 ≤ y → 3 ≤ m → 3 ≤ n →
      x ≠ y → repunit x m = repunit y n →
      x ≤ B ∧ y ≤ B ∧ m ≤ B ∧ n ≤ B :=
  conditional_bound (abcNat_of_abcReal h (by norm_num))

#print axioms case34
#print axioms case1_bound
#print axioms case2_bound
#print axioms conditional_bound
#print axioms conditional_bound_of_abcReal

end GoormaghtighAbc
