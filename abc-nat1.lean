import Mathlib.Data.Nat.PrimeFin
import Mathlib.Data.Nat.Factorization.Basic
import Mathlib.Data.Nat.GCD.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.GCongr
import Mathlib.Tactic.Linarith

/- Pure-natural-number abc chunk 1 (scratch, NOT yet Lean-checked;
   coordinator sequences checks).  Contents: the radical function and
   its API, the integer-exponent abc hypothesis, the standard real abc
   hypothesis, and the bridge from the latter to the former.  No gaps,
   no Real.rpow anywhere except inside the bridge, where it is
   eliminated once and for all.  The conditional finiteness argument
   (Jay Cases 1 and 2) is designed in lab/round3-proof-architect.md and
   is NOT in this chunk; this chunk is the interface it consumes. -/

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

end GoormaghtighAbc
