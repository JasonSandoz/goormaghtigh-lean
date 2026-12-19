import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.LinearCombination
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.GCD.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Deriv
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import Mathlib.Data.Nat.Factorization.Basic
import «bgk1-jay» -- adjust to your lakefile module name for bgk1-jay.lean
import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Data.Nat.Factorial.Basic

/-!
# BGK d = 2 Engine — Module B: Padé Construction, Parity, Pfaff Bound & Integral Remainder

Locked to `floor`: `m1Of m0 = 59 * m0 / 200`, `m2Of m0 = m1Of m0 + m0`.
Zero `sorry`, zero `nlinarith`, zero `padicValNat`, zero `Gamma`/`Beta`,
zero power series; standard axioms only.

Exports for `bgk3.lean` / `bgk4.lean`:
  1. `v2Fact`, `Cm2`, `Cm2_le_half_four_pow` (`2 * Cm2 m2 ≤ 4 ^ m2` for `1 ≤ m2`)
  2. `Q1Int`, `tInt`, `C0P1Int`:
     - `odd_Q1Int`: `Odd (Q1Int a m1 m2)` unconditionally
     - `two_pow_dvd_tInt`, `four_dvd_tInt`: `4 ∣ tInt a m1 m2` for `m1 + 2 ≤ m2`
     - `pos_Q1Int`, `Q1Int_upper_bound`: all-positive Pfaff upper bound
  3. `delta_eq_integral` & `delta_abs_le_beta_bound`: exact integral representation
     and elementary Beta upper bound on `|C0P1Int - √((a-1)/a) * Q1Int|`
  4. `bgk_contradiction_of_bounds`: one-shot bridge into `q1_lower_bound_of_four_dvd`
     from `bgk1-jay.lean`.
-/

namespace GoormaghtighBGK2

open GoormaghtighBGK

/-- Locked `floor` schedule `m1 = ⌊59 * m0 / 200⌋`, `m2 = m1 + m0`. -/
def m1Of (m0 : ℕ) : ℕ := 59 * m0 / 200
def m2Of (m0 : ℕ) : ℕ := m1Of m0 + m0

/-! ## 1. Self-contained 2-adic factorial split (zero `padicValNat`) -/

def v2Nat : ℕ → ℕ
  | 0 => 0
  | n + 1 => if (n + 1) % 2 = 0 then v2Nat ((n + 1) / 2) + 1 else 0

def oddPart : ℕ → ℕ
  | 0 => 0
  | n + 1 => if (n + 1) % 2 = 0 then oddPart ((n + 1) / 2) else n + 1

theorem two_pow_v2Nat_mul_oddPart : ∀ n : ℕ, 2 ^ v2Nat n * oddPart n = n := by
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    cases n with
    | zero => simp [v2Nat, oddPart]
    | succ m =>
      unfold v2Nat oddPart
      by_cases h2 : (m + 1) % 2 = 0
      · simp only [if_pos h2]
        have hlt : (m + 1) / 2 < m + 1 := by omega
        have hih := ih ((m + 1) / 2) hlt
        calc 2 ^ (v2Nat ((m + 1) / 2) + 1) * oddPart ((m + 1) / 2)
            = 2 * (2 ^ v2Nat ((m + 1) / 2) * oddPart ((m + 1) / 2)) := by
              rw [pow_succ]; ring
          _ = 2 * ((m + 1) / 2) := by rw [hih]
          _ = m + 1 := by omega
      · simp only [if_neg h2, pow_zero, Nat.one_mul]

theorem odd_oddPart : ∀ n : ℕ, 1 ≤ n → Odd (oddPart n) := by
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro hn
    cases n with
    | zero => omega
    | succ m =>
      unfold oddPart
      by_cases h2 : (m + 1) % 2 = 0
      · simp only [if_pos h2]
        exact ih ((m + 1) / 2) (by omega) (by omega)
      · simp only [if_neg h2]
        exact ⟨m / 2, by omega⟩

theorem v2Nat_two_mul_succ (k : ℕ) : v2Nat (2 * k + 2) = v2Nat (k + 1) + 1 := by
  conv_lhs => unfold v2Nat
  have hmod : (2 * k + 2) % 2 = 0 := by omega
  have hdiv : (2 * k + 2) / 2 = k + 1 := by omega
  simp only [if_pos hmod, hdiv]

theorem v2Nat_odd_succ (k : ℕ) : v2Nat (2 * k + 1) = 0 := by
  conv_lhs => unfold v2Nat
  have hmod : (2 * k + 1) % 2 ≠ 0 := by omega
  simp only [if_neg hmod]

def v2Fact : ℕ → ℕ
  | 0 => 0
  | n + 1 => v2Fact n + v2Nat (n + 1)

def oddFact : ℕ → ℕ
  | 0 => 1
  | n + 1 => oddFact n * oddPart (n + 1)

theorem two_pow_v2Fact_mul_oddFact : ∀ n : ℕ, 2 ^ v2Fact n * oddFact n = n.factorial
  | 0 => by simp [v2Fact, oddFact]
  | n + 1 => by
    rw [v2Fact, oddFact, pow_add, Nat.factorial_succ]
    calc 2 ^ v2Fact n * 2 ^ v2Nat (n + 1) * (oddFact n * oddPart (n + 1))
        = (2 ^ v2Nat (n + 1) * oddPart (n + 1)) * (2 ^ v2Fact n * oddFact n) := by ring
      _ = (n + 1) * n.factorial := by
          rw [two_pow_v2Nat_mul_oddPart, two_pow_v2Fact_mul_oddFact n]

theorem odd_oddFact : ∀ n : ℕ, Odd (oddFact n)
  | 0 => ⟨0, by decide⟩
  | n + 1 => (odd_oddFact n).mul (odd_oddPart (n + 1) (by omega))

theorem oddFact_pos (n : ℕ) : 0 < oddFact n := by
  obtain ⟨k, hk⟩ := odd_oddFact n
  omega

theorem v2Fact_mono {a b : ℕ} (h : a ≤ b) : v2Fact a ≤ v2Fact b := by
  induction b with
  | zero =>
    have : a = 0 := by omega
    subst this; exact le_rfl
  | succ b ih =>
    rcases eq_or_lt_of_le h with rfl | hlt
    · exact le_rfl
    · have := ih (by omega)
      rw [v2Fact]; omega

theorem v2Fact_two_mul : ∀ k : ℕ, v2Fact (2 * k) = v2Fact k + k
  | 0 => by simp [v2Fact]
  | k + 1 => by
    have h1 : v2Fact (2 * (k + 1)) = v2Fact (2 * k + 1) + v2Nat (2 * k + 2) := rfl
    have h2 : v2Fact (2 * k + 1) = v2Fact (2 * k) + v2Nat (2 * k + 1) := rfl
    rw [h1, h2, v2Nat_odd_succ, v2Nat_two_mul_succ, v2Fact_two_mul k, v2Fact]
    omega

theorem v2Fact_lt : ∀ n : ℕ, 1 ≤ n → v2Fact n < n := by
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro hn
    rcases Nat.even_or_odd n with ⟨k, rfl⟩ | ⟨k, rfl⟩
    · have hk : 1 ≤ k := by omega
      have h2k : k + k = 2 * k := by omega
      rw [h2k, v2Fact_two_mul]
      have := ih k (by omega) hk
      omega
    · cases k with
      | zero => simp [v2Fact, v2Nat]
      | succ k' =>
        have h1 : v2Fact (2 * (k' + 1) + 1) = v2Fact (2 * (k' + 1)) + v2Nat (2 * (k' + 1) + 1) := rfl
        rw [h1, v2Nat_odd_succ, Nat.add_zero]
        have := ih (2 * (k' + 1)) (by omega) (by omega)
        omega

/-- Exact denominator clearing factor `C(m2, 2) = 2^(m2 + v2(m2!))`. -/
def Cm2 (m2 : ℕ) : ℕ := 2 ^ (m2 + v2Fact m2)

theorem Cm2_pos (m2 : ℕ) : 0 < Cm2 m2 := pow_pos (by omega : 0 < 2) _

/-- Uniform tail bound: `2 * C(m2, 2) ≤ 4 ^ m2` for all `m2 ≥ 1`. -/
theorem Cm2_le_half_four_pow {m2 : ℕ} (hm2 : 1 ≤ m2) : 2 * Cm2 m2 ≤ 4 ^ m2 := by
  have hv : v2Fact m2 + 1 ≤ m2 := v2Fact_lt m2 hm2
  have h1 : 2 * Cm2 m2 = 2 ^ (m2 + v2Fact m2 + 1) := by
    unfold Cm2; rw [pow_succ, mul_comm]
  have h2 : 4 ^ m2 = 2 ^ (2 * m2) := by
    rw [show (4 : ℕ) = 2 ^ 2 by norm_num, ← pow_mul]
  rw [h1, h2]
  exact Nat.pow_le_pow_right (by omega) (by omega)

/-! ## 2. Pascal integrality of `oddProd n j / oddFact j` -/

/-- Odd falling product `(2n - 1)(2n - 3)...(2n + 1 - 2j)`. -/
def oddProd (n j : ℕ) : ℤ :=
  ∏ i ∈ Finset.range j, (2 * (n : ℤ) - 1 - 2 * (i : ℤ))

theorem oddProd_zero (n : ℕ) : oddProd n 0 = 1 := rfl

theorem oddProd_succ (n j : ℕ) :
    oddProd n (j + 1) = oddProd n j * (2 * (n : ℤ) - 1 - 2 * (j : ℤ)) := by
  unfold oddProd
  rw [Finset.prod_range_succ]

theorem oddProd_succ_left (n j : ℕ) :
    oddProd (n + 1) (j + 1) = (2 * (n : ℤ) + 1) * oddProd n j := by
  unfold oddProd
  rw [Finset.prod_range_succ']
  have h0 : 2 * ((n + 1 : ℕ) : ℤ) - 1 - 2 * ((0 : ℕ) : ℤ) = 2 * (n : ℤ) + 1 := by
    push_cast; ring
  rw [h0, mul_comm]
  congr 1
  apply Finset.prod_congr rfl
  intro i _
  push_cast; ring

theorem odd_oddProd (n j : ℕ) : Odd (oddProd n j) := by
  induction j with
  | zero => exact ⟨0, by norm_num [oddProd]⟩
  | succ j ih =>
    rw [oddProd_succ]
    exact ih.mul ⟨(n : ℤ) - 1 - (j : ℤ), by ring⟩

theorem pos_oddProd {m2 j : ℕ} (hj : j ≤ m2) : 0 < oddProd (m2 + 1) j := by
  induction j with
  | zero => norm_num [oddProd]
  | succ j ih =>
    rw [oddProd_succ]
    have h1 := ih (by omega)
    have h2 : (0 : ℤ) < 2 * ((m2 + 1 : ℕ) : ℤ) - 1 - 2 * (j : ℤ) := by
      push_cast; omega
    exact mul_pos h1 h2

private theorem central_binom_succ (j : ℕ) :
    (j + 1) * Nat.choose (2 * (j + 1)) (j + 1) = 2 * (2 * j + 1) * Nat.choose (2 * j) j := by
  have h1 := Nat.choose_mul_factorial_mul_factorial (show j + 1 ≤ 2 * (j + 1) by omega)
  have h2 := Nat.choose_mul_factorial_mul_factorial (show j ≤ 2 * j by omega)
  have hsub1 : 2 * (j + 1) - (j + 1) = j + 1 := by omega
  have hsub2 : 2 * j - j = j := by omega
  rw [hsub1] at h1
  rw [hsub2] at h2
  have hfac : (2 * (j + 1)).factorial = 2 * (j + 1) * (2 * j + 1) * (2 * j).factorial := by
    rw [show 2 * (j + 1) = (2 * j + 1) + 1 by omega, Nat.factorial_succ, Nat.factorial_succ]
    ring
  have hlhs : ((j + 1) * Nat.choose (2 * (j + 1)) (j + 1)) * (j.factorial * j.factorial * (j + 1))
      = (2 * (2 * j + 1) * Nat.choose (2 * j) j) * (j.factorial * j.factorial * (j + 1)) := by
    calc ((j + 1) * Nat.choose (2 * (j + 1)) (j + 1)) * (j.factorial * j.factorial * (j + 1))
        = Nat.choose (2 * (j + 1)) (j + 1) * ((j + 1) * j.factorial) * ((j + 1) * j.factorial) := by
          ring
      _ = (2 * (j + 1)).factorial := by
          rw [← Nat.factorial_succ]; exact h1
      _ = 2 * (j + 1) * (2 * j + 1) * (2 * j).factorial := hfac
      _ = 2 * (j + 1) * (2 * j + 1) * (Nat.choose (2 * j) j * j.factorial * j.factorial) := by
          rw [← h2]
      _ = (2 * (2 * j + 1) * Nat.choose (2 * j) j) * (j.factorial * j.factorial * (j + 1)) := by
          ring
  have hpos : 0 < j.factorial * j.factorial * (j + 1) :=
    Nat.mul_pos (Nat.mul_pos (Nat.factorial_pos j) (Nat.factorial_pos j)) (by omega)
  exact Nat.eq_of_mul_eq_mul_right hpos hlhs

/-- Auxiliary Pascal integer table representing `4^j * binom(n - 1/2, j)`. -/
def HRec : ℕ → ℕ → ℤ
  | 0, j => (-1 : ℤ) ^ j * (Nat.choose (2 * j) j : ℤ)
  | _ + 1, 0 => 1
  | n + 1, j + 1 => HRec n (j + 1) + 4 * HRec n j

theorem fact_mul_HRec : ∀ n j : ℕ, (j.factorial : ℤ) * HRec n j = (2 : ℤ) ^ j * oddProd n j
  | 0, j => by
    induction j with
    | zero => simp [HRec, oddProd]
    | succ j ih =>
      rw [Nat.factorial_succ, oddProd_succ]
      have hcb : ((j + 1 : ℕ) : ℤ) * (Nat.choose (2 * (j + 1)) (j + 1) : ℤ)
          = 2 * (2 * (j : ℤ) + 1) * (Nat.choose (2 * j) j : ℤ) := by
        exact_mod_cast central_binom_succ j
      dsimp only [HRec] at ih ⊢
      push_cast
      calc ((j : ℤ) + 1) * (j.factorial : ℤ) * ((-1 : ℤ) ^ (j + 1) * (Nat.choose (2 * (j + 1)) (j + 1) : ℤ))
          = (j.factorial : ℤ) * (-1 : ℤ) ^ (j + 1) * (((j + 1 : ℕ) : ℤ) * (Nat.choose (2 * (j + 1)) (j + 1) : ℤ)) := by
            push_cast; ring
        _ = (j.factorial : ℤ) * (-1 : ℤ) ^ (j + 1) * (2 * (2 * (j : ℤ) + 1) * (Nat.choose (2 * j) j : ℤ)) := by
            rw [hcb]
        _ = ((j.factorial : ℤ) * ((-1 : ℤ) ^ j * (Nat.choose (2 * j) j : ℤ))) * (-2 * (2 * (j : ℤ) + 1)) := by
            rw [pow_succ]; ring
        _ = ((2 : ℤ) ^ j * oddProd 0 j) * (-2 * (2 * (j : ℤ) + 1)) := by rw [ih]
        _ = (2 : ℤ) ^ (j + 1) * (oddProd 0 j * (2 * (0 : ℤ) - 1 - 2 * (j : ℤ))) := by
            rw [pow_succ]; ring
  | n + 1, 0 => by simp [HRec, oddProd]
  | n + 1, j + 1 => by
    have ih1 := fact_mul_HRec n (j + 1)
    have ih2 := fact_mul_HRec n j
    dsimp only [HRec]
    rw [mul_add, ih1, Nat.factorial_succ]
    have hterm : (((j + 1) * j.factorial : ℕ) : ℤ) * (4 * HRec n j)
        = (2 : ℤ) ^ (j + 1) * (2 * ((j : ℤ) + 1) * oddProd n j) := by
      push_cast
      calc ((j : ℤ) + 1) * (j.factorial : ℤ) * (4 * HRec n j)
          = 4 * ((j : ℤ) + 1) * ((j.factorial : ℤ) * HRec n j) := by ring
        _ = 4 * ((j : ℤ) + 1) * ((2 : ℤ) ^ j * oddProd n j) := by rw [ih2]
        _ = (2 : ℤ) ^ (j + 1) * (2 * ((j : ℤ) + 1) * oddProd n j) := by rw [pow_succ]; ring
    rw [hterm, ← mul_add, oddProd_succ, oddProd_succ_left]
    ring

theorem oddFact_dvd_oddProd (n j : ℕ) : (oddFact j : ℤ) ∣ oddProd n j := by
  have h1 := fact_mul_HRec n j
  rw [← two_pow_v2Fact_mul_oddFact j] at h1
  push_cast at h1
  have hdvd : (oddFact j : ℤ) ∣ (2 : ℤ) ^ j * oddProd n j :=
    ⟨(2 : ℤ) ^ v2Fact j * HRec n j, by linear_combination -h1⟩
  have hcop : IsCoprime (oddFact j : ℤ) ((2 : ℤ) ^ j) := by
    obtain ⟨k, hk⟩ := odd_oddFact j
    have hcop2 : IsCoprime (oddFact j : ℤ) (2 : ℤ) :=
      ⟨1, -(k : ℤ), by
        have hkZ : (oddFact j : ℤ) = 2 * (k : ℤ) + 1 := by exact_mod_cast hk
        linarith⟩
    exact hcop2.pow_right
  obtain ⟨u, v, huv⟩ := hcop
  obtain ⟨q, hq⟩ := hdvd
  exact ⟨u * oddProd n j + v * q, by linear_combination -oddProd n j * huv + v * hq⟩

/-- Exact odd integer quotient `oddProd n j / oddFact j`. -/
def Ucoeff (n j : ℕ) : ℤ := oddProd n j / (oddFact j : ℤ)

theorem oddFact_mul_Ucoeff (n j : ℕ) : (oddFact j : ℤ) * Ucoeff n j = oddProd n j :=
  Int.mul_ediv_cancel' (oddFact_dvd_oddProd n j)

theorem odd_Ucoeff (n j : ℕ) : Odd (Ucoeff n j) := by
  have h := odd_oddProd n j
  rw [← oddFact_mul_Ucoeff n j] at h
  by_contra hnot
  rw [Int.not_odd_iff_even] at hnot
  obtain ⟨u, hu⟩ := hnot
  obtain ⟨v, hv⟩ := h
  have hthis : (oddFact j : ℤ) * (u + u) = 2 * v + 1 := by rw [← hu, hv]
  obtain ⟨w, hw⟩ : Even ((oddFact j : ℤ) * (u + u)) := ⟨(oddFact j : ℤ) * u, by ring⟩
  omega

theorem pos_Ucoeff {m2 j : ℕ} (hj : j ≤ m2) : 0 < Ucoeff (m2 + 1) j := by
  have hpos := pos_oddProd hj
  rw [← oddFact_mul_Ucoeff] at hpos
  have hof : (0 : ℤ) < (oddFact j : ℤ) := by exact_mod_cast oddFact_pos j
  exact pos_of_mul_pos_right hpos hof.le

theorem Ucoeff_eq_div_real (n j : ℕ) :
    (Ucoeff n j : ℝ) = (oddProd n j : ℝ) / (oddFact j : ℝ) := by
  have h : ((oddFact j : ℤ) : ℝ) * (Ucoeff n j : ℝ) = (oddProd n j : ℝ) := by
    exact_mod_cast oddFact_mul_Ucoeff n j
  have hne : (oddFact j : ℝ) ≠ 0 := by exact_mod_cast (oddFact_pos j).ne'
  exact eq_div_of_mul_eq hne (by simpa only [Int.cast_natCast, mul_comm] using h)

/-! ## 3. Exact integer approximants `Q1Int`, `tInt`, `C0P1Int`, parity & Pfaff bound -/

/-- Exact integer denominator `Q1 = C(m2, 2) * a^m2 * Q(1/a)` directly in all-positive Pfaff form. -/
def Q1Int (a m1 m2 : ℕ) : ℤ :=
  ∑ k ∈ Finset.range (m2 + 1),
    (2 : ℤ) ^ (k + (v2Fact m2 - v2Fact (m2 - k)))
    * (Nat.choose (m1 + k) m1 : ℤ)
    * Ucoeff (m2 + 1) (m2 - k)
    * ((a : ℤ) - 1) ^ k

/-- Exact integer quotient `t = C(m2, 2) * a^m1 * P(1/a)`. -/
def tInt (a m1 m2 : ℕ) : ℤ :=
  ∑ d ∈ Finset.range (m1 + 1),
    (-1 : ℤ) ^ d
    * (2 : ℤ) ^ ((m2 - d) + (v2Fact m2 - v2Fact d))
    * (Nat.choose (m1 + m2 - d) m2 : ℤ)
    * Ucoeff (m2 + 1) d
    * (a : ℤ) ^ (m1 - d)

/-- Exact integer numerator `C0P1 = a^(m2 - m1) * tInt`. -/
def C0P1Int (a m1 m2 : ℕ) : ℤ := (a : ℤ) ^ (m2 - m1) * tInt a m1 m2

/-- Unconditional parity: `Q1Int` is ALWAYS odd for every `a, m1, m2`. -/
theorem odd_Q1Int (a m1 m2 : ℕ) : Odd (Q1Int a m1 m2) := by
  unfold Q1Int
  rw [Finset.sum_range_succ']
  have hrest_even : (2 : ℤ) ∣ ∑ k ∈ Finset.range m2,
      (2 : ℤ) ^ ((k + 1) + (v2Fact m2 - v2Fact (m2 - (k + 1))))
      * (Nat.choose (m1 + (k + 1)) m1 : ℤ)
      * Ucoeff (m2 + 1) (m2 - (k + 1))
      * ((a : ℤ) - 1) ^ (k + 1) := by
    apply Finset.dvd_sum
    intro k _
    have h2 : (2 : ℤ) ∣ (2 : ℤ) ^ ((k + 1) + (v2Fact m2 - v2Fact (m2 - (k + 1)))) :=
      dvd_pow_self (2 : ℤ) (by omega)
    exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left (dvd_mul_of_dvd_left h2 _) _) _
  obtain ⟨r, hr⟩ := hrest_even
  have h0 : (2 : ℤ) ^ (0 + (v2Fact m2 - v2Fact (m2 - 0)))
      * (Nat.choose (m1 + 0) m1 : ℤ)
      * Ucoeff (m2 + 1) (m2 - 0)
      * ((a : ℤ) - 1) ^ 0 = Ucoeff (m2 + 1) m2 := by
    simp only [Nat.sub_zero, Nat.sub_self, Nat.add_zero, pow_zero, Nat.choose_self,
      Nat.cast_one, one_mul, mul_one]
  obtain ⟨u, hu⟩ := odd_Ucoeff (m2 + 1) m2
  rw [hr, h0, hu]
  exact ⟨r + u, by ring⟩

/-- Exact 2-power divisibility: `2^(m2 - m1) ∣ tInt a m1 m2`. -/
theorem two_pow_dvd_tInt (a : ℕ) {m1 m2 : ℕ} (h : m1 ≤ m2) :
    (2 : ℤ) ^ (m2 - m1) ∣ tInt a m1 m2 := by
  unfold tInt
  apply Finset.dvd_sum
  intro d hd
  have hd_le : d ≤ m1 := Nat.lt_succ_iff.mp (Finset.mem_range.mp hd)
  have hexp : m2 - m1 ≤ (m2 - d) + (v2Fact m2 - v2Fact d) := by omega
  have hpow : (2 : ℤ) ^ (m2 - m1) ∣ (2 : ℤ) ^ ((m2 - d) + (v2Fact m2 - v2Fact d)) :=
    pow_dvd_pow (2 : ℤ) hexp
  exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left (dvd_mul_of_dvd_left
    (dvd_mul_of_dvd_right hpow _) _) _) _

/-- Mod-4 contract for `bgk1-jay.lean`: `4 ∣ tInt a m1 m2` whenever `m1 + 2 ≤ m2`. -/
theorem four_dvd_tInt (a : ℕ) {m1 m2 : ℕ} (h : m1 + 2 ≤ m2) :
    (4 : ℤ) ∣ tInt a m1 m2 := by
  have h1 := two_pow_dvd_tInt a (by omega : m1 ≤ m2)
  have h4 : (4 : ℤ) ∣ (2 : ℤ) ^ (m2 - m1) := by
    simpa [show (4 : ℤ) = (2 : ℤ) ^ 2 by norm_num] using
      pow_dvd_pow (2 : ℤ) (by omega : 2 ≤ m2 - m1)
  exact dvd_trans h4 h1

/-- Strict positivity of `Q1Int` for all `a ≥ 2` (every Pfaff term is positive). -/
theorem pos_Q1Int {a : ℕ} (ha : 2 ≤ a) (m1 m2 : ℕ) : 0 < Q1Int a m1 m2 := by
  unfold Q1Int
  apply Finset.sum_pos
  · intro k hk
    have hk_le : k ≤ m2 := Nat.lt_succ_iff.mp (Finset.mem_range.mp hk)
    have h1 : (0 : ℤ) < (2 : ℤ) ^ (k + (v2Fact m2 - v2Fact (m2 - k))) :=
      pow_pos (by omega) _
    have h2 : (0 : ℤ) < (Nat.choose (m1 + k) m1 : ℤ) := by
      exact_mod_cast Nat.choose_pos (by omega : m1 ≤ m1 + k)
    have h3 : 0 < Ucoeff (m2 + 1) (m2 - k) := pos_Ucoeff (by omega)
    have h4 : (0 : ℤ) < ((a : ℤ) - 1) ^ k := pow_pos (by omega) k
    exact mul_pos (mul_pos (mul_pos h1 h2) h3) h4
  · exact ⟨0, Finset.mem_range.mpr (by omega)⟩

private theorem oddProd_le_two_pow_fact_choose (m2 : ℕ) :
    ∀ j : ℕ, j ≤ m2 →
      oddProd (m2 + 1) j ≤ (2 : ℤ) ^ j * (j.factorial : ℤ) * (Nat.choose (m2 + 1) j : ℤ) := by
  intro j
  induction j with
  | zero => intro _; simp [oddProd]
  | succ j ih =>
    intro hj
    rw [oddProd_succ]
    have h1 := ih (by omega)
    have hpos : 0 ≤ oddProd (m2 + 1) j := (pos_oddProd (by omega)).le
    have hfac_le : 2 * ((m2 + 1 : ℕ) : ℤ) - 1 - 2 * (j : ℤ)
        ≤ 2 * (((m2 + 1 - j : ℕ) : ℤ)) := by
      have : (j : ℤ) ≤ (m2 + 1 : ℤ) := by omega
      push_cast [Nat.cast_sub (by omega : j ≤ m2 + 1)]
      omega
    have hstep : oddProd (m2 + 1) j * (2 * ((m2 + 1 : ℕ) : ℤ) - 1 - 2 * (j : ℤ))
        ≤ ((2 : ℤ) ^ j * (j.factorial : ℤ) * (Nat.choose (m2 + 1) j : ℤ))
          * (2 * ((m2 + 1 - j : ℕ) : ℤ)) :=
      mul_le_mul h1 hfac_le (by push_cast; omega)
        (mul_nonneg (mul_nonneg (pow_nonneg (by omega) _) (Nat.cast_nonneg _)) (Nat.cast_nonneg _))
    have hch : Nat.choose (m2 + 1) (j + 1) * (j + 1) = Nat.choose (m2 + 1) j * (m2 + 1 - j) := by
      have ha := Nat.choose_mul_factorial_mul_factorial (show j + 1 ≤ m2 + 1 by omega)
      have hb := Nat.choose_mul_factorial_mul_factorial (show j ≤ m2 + 1 by omega)
      have hsub : m2 + 1 - j = (m2 + 1 - (j + 1)) + 1 := by omega
      have hpos_f : 0 < j.factorial * (m2 + 1 - (j + 1)).factorial :=
        Nat.mul_pos (Nat.factorial_pos _) (Nat.factorial_pos _)
      apply Nat.eq_of_mul_eq_mul_right hpos_f
      calc Nat.choose (m2 + 1) (j + 1) * (j + 1) * (j.factorial * (m2 + 1 - (j + 1)).factorial)
          = Nat.choose (m2 + 1) (j + 1) * ((j + 1) * j.factorial) * (m2 + 1 - (j + 1)).factorial := by
            ring
        _ = (m2 + 1).factorial := by rw [← Nat.factorial_succ]; exact ha
        _ = Nat.choose (m2 + 1) j * j.factorial * (m2 + 1 - j).factorial := hb.symm
        _ = Nat.choose (m2 + 1) j * j.factorial * ((m2 + 1 - j) * (m2 + 1 - (j + 1)).factorial) := by
            rw [hsub, Nat.factorial_succ]
        _ = Nat.choose (m2 + 1) j * (m2 + 1 - j) * (j.factorial * (m2 + 1 - (j + 1)).factorial) := by
            ring
    have hchZ : (Nat.choose (m2 + 1) (j + 1) : ℤ) * ((j : ℤ) + 1)
        = (Nat.choose (m2 + 1) j : ℤ) * ((m2 + 1 - j : ℕ) : ℤ) := by exact_mod_cast hch
    have hrhs : ((2 : ℤ) ^ j * (j.factorial : ℤ) * (Nat.choose (m2 + 1) j : ℤ))
          * (2 * ((m2 + 1 - j : ℕ) : ℤ))
        = (2 : ℤ) ^ (j + 1) * (((j + 1).factorial : ℕ) : ℤ) * (Nat.choose (m2 + 1) (j + 1) : ℤ) := by
      rw [pow_succ, Nat.factorial_succ]
      push_cast
      linear_combination (2 : ℤ) ^ j * 2 * (j.factorial : ℤ) * (-hchZ)
    linarith

/-- All-positive Pfaff upper bound: `Q1Int ≤ C(m2, 2) * a^m2 * (a/(a-1)) * C(m1+m2, m1)`. -/
theorem Q1Int_upper_bound {a : ℕ} (ha : 2 ≤ a) (m1 m2 : ℕ) :
    (Q1Int a m1 m2 : ℝ)
      ≤ (Cm2 m2 : ℝ) * (a : ℝ) ^ m2 * ((a : ℝ) / ((a : ℝ) - 1))
        * (Nat.choose (m1 + m2) m1 : ℝ) := by
  have ha1_pos : (0 : ℝ) < (a : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (a : ℝ) := by exact_mod_cast ha
    linarith
  -- Step 1: Bound each Pfaff term in ℤ via oddProd ≤ 2^j * j! * C(m2 + 1, j).
  have hsum_le : Q1Int a m1 m2
      ≤ (Cm2 m2 : ℤ) * (Nat.choose (m1 + m2) m1 : ℤ)
        * ∑ k ∈ Finset.range (m2 + 1),
            (Nat.choose (m2 + 1) (k + 1) : ℤ) * ((a : ℤ) - 1) ^ k := by
    unfold Q1Int
    rw [Finset.mul_sum]
    apply Finset.sum_le_sum
    intro k hk
    have hk_le : k ≤ m2 := Nat.lt_succ_iff.mp (Finset.mem_range.mp hk)
    set j := m2 - k
    have hj_le : j ≤ m2 := by omega
    have hch_symm : Nat.choose (m2 + 1) j = Nat.choose (m2 + 1) (k + 1) := by
      rw [show j = (m2 + 1) - (k + 1) by omega]
      exact Nat.choose_symm (by omega)
    have hU_le : (2 : ℤ) ^ (k + (v2Fact m2 - v2Fact j)) * Ucoeff (m2 + 1) j
        ≤ (Cm2 m2 : ℤ) * (Nat.choose (m2 + 1) (k + 1) : ℤ) := by
      have hof_pos : (0 : ℤ) < (oddFact j : ℤ) := by exact_mod_cast oddFact_pos j
      have hprod := oddProd_le_two_pow_fact_choose m2 j hj_le
      rw [← oddFact_mul_Ucoeff, ← two_pow_v2Fact_mul_oddFact j, hch_symm] at hprod
      have hv_le : v2Fact j ≤ v2Fact m2 := v2Fact_mono hj_le
      have hpow_eq : (2 : ℤ) ^ (k + (v2Fact m2 - v2Fact j)) * ((2 : ℤ) ^ j * (2 : ℤ) ^ v2Fact j)
          = (Cm2 m2 : ℤ) := by
        unfold Cm2; push_cast
        rw [← pow_add, ← pow_add]; congr 1; omega
      have h1 : (oddFact j : ℤ) * ((2 : ℤ) ^ (k + (v2Fact m2 - v2Fact j)) * Ucoeff (m2 + 1) j)
          ≤ (oddFact j : ℤ) * ((Cm2 m2 : ℤ) * (Nat.choose (m2 + 1) (k + 1) : ℤ)) := by
        have hmul := mul_le_mul_of_nonneg_left hprod
          (pow_nonneg (by omega : (0 : ℤ) ≤ 2) (k + (v2Fact m2 - v2Fact j)))
        push_cast at hmul
        calc (oddFact j : ℤ) * ((2 : ℤ) ^ (k + (v2Fact m2 - v2Fact j)) * Ucoeff (m2 + 1) j)
            = (2 : ℤ) ^ (k + (v2Fact m2 - v2Fact j)) * ((oddFact j : ℤ) * Ucoeff (m2 + 1) j) := by ring
          _ ≤ (2 : ℤ) ^ (k + (v2Fact m2 - v2Fact j)) *
              ((2 : ℤ) ^ j * ((2 : ℤ) ^ v2Fact j * (oddFact j : ℤ)) * (Nat.choose (m2 + 1) (k + 1) : ℤ)) := hmul
          _ = (oddFact j : ℤ) *
              (((2 : ℤ) ^ (k + (v2Fact m2 - v2Fact j)) * ((2 : ℤ) ^ j * (2 : ℤ) ^ v2Fact j))
                * (Nat.choose (m2 + 1) (k + 1) : ℤ)) := by ring
          _ = (oddFact j : ℤ) * ((Cm2 m2 : ℤ) * (Nat.choose (m2 + 1) (k + 1) : ℤ)) := by rw [hpow_eq]
      exact le_of_mul_le_mul_left h1 hof_pos
    have hch_mono : (Nat.choose (m1 + k) m1 : ℤ) ≤ (Nat.choose (m1 + m2) m1 : ℤ) := by
      exact_mod_cast Nat.choose_le_choose m1 (by omega : m1 + k ≤ m1 + m2)
    have hterm1 : (2 : ℤ) ^ (k + (v2Fact m2 - v2Fact j)) * Ucoeff (m2 + 1) j
        * (Nat.choose (m1 + k) m1 : ℤ)
        ≤ (Cm2 m2 : ℤ) * (Nat.choose (m2 + 1) (k + 1) : ℤ) * (Nat.choose (m1 + m2) m1 : ℤ) :=
      mul_le_mul hU_le hch_mono (Nat.cast_nonneg _)
        (mul_nonneg (Nat.cast_nonneg _) (Nat.cast_nonneg _))
    have ha_nn : (0 : ℤ) ≤ ((a : ℤ) - 1) ^ k := pow_nonneg (by omega) k
    calc (2 : ℤ) ^ (k + (v2Fact m2 - v2Fact j)) * (Nat.choose (m1 + k) m1 : ℤ)
          * Ucoeff (m2 + 1) j * ((a : ℤ) - 1) ^ k
        = ((2 : ℤ) ^ (k + (v2Fact m2 - v2Fact j)) * Ucoeff (m2 + 1) j
            * (Nat.choose (m1 + k) m1 : ℤ)) * ((a : ℤ) - 1) ^ k := by ring
      _ ≤ ((Cm2 m2 : ℤ) * (Nat.choose (m2 + 1) (k + 1) : ℤ) * (Nat.choose (m1 + m2) m1 : ℤ))
            * ((a : ℤ) - 1) ^ k := mul_le_mul_of_nonneg_right hterm1 ha_nn
      _ = (Cm2 m2 : ℤ) * (Nat.choose (m1 + m2) m1 : ℤ)
            * ((Nat.choose (m2 + 1) (k + 1) : ℤ) * ((a : ℤ) - 1) ^ k) := by ring
  -- Step 2: Binomial theorem gives (a - 1) * ∑ C(m2+1, k+1) (a-1)^k ≤ a^(m2+1).
  have hbinom : ((a : ℤ) - 1) * (∑ k ∈ Finset.range (m2 + 1),
        (Nat.choose (m2 + 1) (k + 1) : ℤ) * ((a : ℤ) - 1) ^ k) ≤ (a : ℤ) ^ (m2 + 1) := by
    have hadd := add_pow ((a : ℤ) - 1) 1 (m2 + 1)
    have hsimp : ((a : ℤ) - 1) + 1 = (a : ℤ) := by ring
    rw [hsimp, Finset.sum_range_succ'] at hadd
    simp only [one_pow, mul_one, Nat.choose_zero_right, Nat.cast_one, pow_zero] at hadd
    have hmul : ((a : ℤ) - 1) * (∑ k ∈ Finset.range (m2 + 1),
          (Nat.choose (m2 + 1) (k + 1) : ℤ) * ((a : ℤ) - 1) ^ k)
        = ∑ k ∈ Finset.range (m2 + 1),
          ((a : ℤ) - 1) ^ (k + 1) * (Nat.choose (m2 + 1) (k + 1) : ℤ) := by
      rw [Finset.mul_sum]
      apply Finset.sum_congr rfl
      intro k _
      rw [pow_succ]; ring
    linarith
  have hQ_mul : ((a : ℤ) - 1) * Q1Int a m1 m2
      ≤ (Cm2 m2 : ℤ) * (Nat.choose (m1 + m2) m1 : ℤ) * (a : ℤ) ^ (m2 + 1) := by
    have h1 := mul_le_mul_of_nonneg_left hsum_le (by omega : (0 : ℤ) ≤ (a : ℤ) - 1)
    have h2 := mul_le_mul_of_nonneg_left hbinom
      (mul_nonneg (Nat.cast_nonneg (Cm2 m2)) (Nat.cast_nonneg (Nat.choose (m1 + m2) m1)))
    linarith
  have hQ_mulR : ((a : ℝ) - 1) * (Q1Int a m1 m2 : ℝ)
      ≤ (Cm2 m2 : ℝ) * (Nat.choose (m1 + m2) m1 : ℝ) * (a : ℝ) ^ (m2 + 1) := by
    exact_mod_cast hQ_mul
  rw [show (Cm2 m2 : ℝ) * (a : ℝ) ^ m2 * ((a : ℝ) / ((a : ℝ) - 1)) * (Nat.choose (m1 + m2) m1 : ℝ)
      = ((Cm2 m2 : ℝ) * (Nat.choose (m1 + m2) m1 : ℝ) * (a : ℝ) ^ (m2 + 1)) / ((a : ℝ) - 1) by
    rw [pow_succ]; ring]
  exact (le_div_iff₀ ha1_pos).mpr (by linarith)

/-! ## 4. Exact IBP Master Theorem & Integral Remainder Identity -/

/-- Rising factorial `(α)_n = α (α + 1) ... (α + n - 1)`. -/
def rising (α : ℝ) : ℕ → ℝ
  | 0 => 1
  | n + 1 => rising α n * (α + (n : ℝ))

theorem rising_zero (α : ℝ) : rising α 0 = 1 := rfl

theorem rising_succ_left (α : ℝ) : ∀ n : ℕ, rising α (n + 1) = α * rising (α + 1) n
  | 0 => by simp [rising]
  | n + 1 => by
    rw [rising, rising_succ_left α n, rising]
    push_cast; ring

theorem rising_pos {α : ℝ} (hα : 0 < α) : ∀ n : ℕ, 0 < rising α n
  | 0 => by norm_num [rising]
  | n + 1 => mul_pos (rising_pos hα n) (by positivity)

/-- Half-integer `M + 1/2`, never an integer so `rising (halfInt M) n ≠ 0` always. -/
noncomputable def halfInt (M : ℤ) : ℝ := ((2 * M + 1 : ℤ) : ℝ) / 2

theorem halfInt_add_one (M : ℤ) : halfInt M + 1 = halfInt (M + 1) := by
  unfold halfInt; push_cast; ring

theorem halfInt_add_nat_ne_zero (M : ℤ) (k : ℕ) : halfInt M + (k : ℝ) ≠ 0 := by
  unfold halfInt
  intro h
  have h2 : ((2 * M + 1 + 2 * (k : ℤ) : ℤ) : ℝ) = 0 := by
    push_cast at h ⊢; linarith
  have hZ : 2 * M + 1 + 2 * (k : ℤ) = 0 := by exact_mod_cast h2
  omega

theorem rising_halfInt_ne_zero (M : ℤ) : ∀ n : ℕ, rising (halfInt M) n ≠ 0
  | 0 => by norm_num [rising]
  | n + 1 => mul_ne_zero (rising_halfInt_ne_zero M n) (halfInt_add_nat_ne_zero M n)

theorem rising_halfInt_split (m1 : ℕ) :
    ∀ r : ℕ, rising (halfInt (-(m1 : ℤ))) (m1 + r + 1)
      = (-1 : ℝ) ^ m1 * rising (1 / 2) m1 * rising (1 / 2) (r + 1) := by
  induction m1 with
  | zero =>
    intro r
    have h0 : halfInt 0 = (1 / 2 : ℝ) := by unfold halfInt; norm_num
    simp only [Nat.cast_zero, neg_zero, h0, Nat.zero_add, pow_zero, rising, one_mul]
  | succ m1 ih =>
    intro r
    rw [show (m1 + 1) + r + 1 = (m1 + r + 1) + 1 by omega, rising_succ_left]
    have hstep : halfInt (-((m1 + 1 : ℕ) : ℤ)) + 1 = halfInt (-(m1 : ℤ)) := by
      rw [halfInt_add_one]; congr 1; push_cast; omega
    have hneg : halfInt (-((m1 + 1 : ℕ) : ℤ)) = -((1 / 2 : ℝ) + (m1 : ℝ)) := by
      unfold halfInt; push_cast; ring
    rw [hstep, ih r, hneg, pow_succ]
    simp only [rising]
    push_cast; ring

theorem rising_half_mul_oddProd (m2 : ℕ) :
    ∀ j : ℕ, j ≤ m2 →
      rising (1 / 2) (m2 + 1)
        = rising (1 / 2) (m2 - j + 1) * (oddProd (m2 + 1) j : ℝ) / (2 : ℝ) ^ j := by
  intro j
  induction j with
  | zero => intro _; simp [oddProd]
  | succ j ih =>
    intro hj
    have h1 := ih (by omega)
    have hsub : m2 - j + 1 = (m2 - (j + 1) + 1) + 1 := by omega
    have hris : rising (1 / 2 : ℝ) (m2 - (j + 1) + 1 + 1)
        = rising (1 / 2) (m2 - (j + 1) + 1) * (1 / 2 + ((m2 - (j + 1) + 1 : ℕ) : ℝ)) := rfl
    rw [hsub, hris] at h1
    have hfac : ((1 / 2 : ℝ) + ((m2 - (j + 1) + 1 : ℕ) : ℝ))
        = (2 * ((m2 + 1 : ℕ) : ℝ) - 1 - 2 * (j : ℝ)) / 2 := by
      push_cast [Nat.cast_sub (by omega : j + 1 ≤ m2)]
      ring
    rw [hfac] at h1
    rw [h1, oddProd_succ, pow_succ]
    push_cast; ring

/-- `t = 0` boundary sum of `I(p, q, α, z)`. -/
noncomputable def ibpA (p q : ℕ) (α z : ℝ) : ℝ :=
  ∑ j ∈ Finset.range (p + 1),
    (-1 : ℝ) ^ j * (Nat.choose p j : ℝ) * ((q + j).factorial : ℝ)
    / (z ^ (q + j + 1) * rising (α + 1) (q + j + 1))

/-- `t = 1` boundary sum of `I(p, q, α, z)`. -/
noncomputable def ibpB (p q : ℕ) (α z : ℝ) : ℝ :=
  ∑ k ∈ Finset.range (q + 1),
    (Nat.choose q k : ℝ) * ((p + k).factorial : ℝ) * (1 - z) ^ (α + (p + k + 1 : ℝ))
    / (z ^ (p + k + 1) * rising (α + 1) (p + k + 1))

private theorem hasDerivAt_one_sub_mul_rpow {z t α : ℝ} (hu : 0 < 1 - z * t) :
    HasDerivAt (fun x : ℝ => (1 - z * x) ^ (α + 1))
      ((α + 1) * (1 - z * t) ^ α * (-z)) t := by
  have h1 : HasDerivAt (fun x : ℝ => 1 - z * x) (-z) t := by
    have h := ((hasDerivAt_id t).const_mul z).const_sub (1 : ℝ)
    simpa using h
  have h2 := (Real.hasDerivAt_rpow_const (p := α + 1) (Or.inl hu.ne')).comp t h1
  have h2' : HasDerivAt (fun x : ℝ => (1 - z * x) ^ (α + 1))
      ((α + 1) * (1 - z * t) ^ (α + 1 - 1) * (-z)) t := h2
  rwa [add_sub_cancel_right] at h2'

private theorem continuousOn_integrand {z α : ℝ} (hz0 : 0 < z) (hz1 : z < 1) (p q : ℕ) :
    ContinuousOn (fun t : ℝ => t ^ q * (1 - t) ^ p * (1 - z * t) ^ α) (Set.uIcc 0 1) := by
  rw [Set.uIcc_of_le (by norm_num : (0 : ℝ) ≤ 1)]
  have h1 : ContinuousOn (fun t : ℝ => t ^ q * (1 - t) ^ p) (Set.Icc 0 1) :=
    ((continuous_pow q).mul ((continuous_const.sub continuous_id).pow p)).continuousOn
  have h2 : ContinuousOn (fun t : ℝ => (1 - z * t) ^ α) (Set.Icc 0 1) := by
    refine ContinuousOn.rpow_const ((continuous_const.sub (continuous_const.mul continuous_id)).continuousOn) ?_
    intro t ht
    left
    have : z * t ≤ z := by
      simpa only [mul_one] using mul_le_mul_of_nonneg_left ht.2 hz0.le
    linarith
  exact h1.mul h2

private theorem choose_succ_mul_fact (n k : ℕ) :
    (k + 1) * Nat.choose (n + 1) (k + 1) = (n + 1) * Nat.choose n k := by
  rw [mul_comm]
  exact (Nat.add_one_mul_choose_eq n k).symm

private theorem ibpA_zero_succ (q : ℕ) {α z : ℝ} (hz : z ≠ 0) (hα : α + 1 ≠ 0) :
    ibpA 0 (q + 1) α z = ((q + 1 : ℝ) / (z * (α + 1))) * ibpA 0 q (α + 1) z := by
  unfold ibpA
  simp only [Nat.zero_add, Finset.sum_range_one, pow_zero, Nat.choose_self, Nat.cast_one, one_mul,
    Nat.add_zero]
  rw [Nat.factorial_succ, pow_succ, rising_succ_left (α + 1) (q + 1)]
  push_cast; field_simp

private theorem ibpB_zero_succ (q : ℕ) {α z : ℝ} (hz : z ≠ 0) (hα : α + 1 ≠ 0) :
    ibpB 0 (q + 1) α z
      = (1 - z) ^ (α + 1) / (z * (α + 1))
        + ((q + 1 : ℝ) / (z * (α + 1))) * ibpB 0 q (α + 1) z := by
  unfold ibpB
  rw [Finset.sum_range_succ', Finset.mul_sum]
  rw [add_comm]
  congr 1
  · simp only [Nat.choose_zero_right, Nat.cast_one, Nat.zero_add, Nat.factorial_zero, one_mul,
      pow_one, rising, Nat.cast_zero, add_zero, zero_add]
  · apply Finset.sum_congr rfl
    intro k _
    have hch : ((k + 1 : ℕ) : ℝ) * (Nat.choose (q + 1) (k + 1) : ℝ)
        = ((q + 1 : ℕ) : ℝ) * (Nat.choose q k : ℝ) := by
      exact_mod_cast choose_succ_mul_fact q k
    have hfac : ((0 + (k + 1)).factorial : ℝ) = ((k + 1 : ℕ) : ℝ) * ((0 + k).factorial : ℝ) := by
      simp only [Nat.zero_add, Nat.factorial_succ]; push_cast; ring
    have hexp : α + (((0 : ℕ) : ℝ) + ((k + 1 : ℕ) : ℝ) + 1)
        = (α + 1) + (((0 : ℕ) : ℝ) + (k : ℝ) + 1) := by
      push_cast; ring
    rw [hfac, hexp, show 0 + (k + 1) + 1 = (0 + k + 1) + 1 by omega,
        pow_succ, rising_succ_left (α + 1) (0 + k + 1)]
    have hnum : (Nat.choose (q + 1) (k + 1) : ℝ) * (((k + 1 : ℕ) : ℝ) * ((0 + k).factorial : ℝ))
        = ((q + 1 : ℕ) : ℝ) * (Nat.choose q k : ℝ) * ((0 + k).factorial : ℝ) := by
      linear_combination ((0 + k).factorial : ℝ) * hch
    rw [hnum]
    push_cast; field_simp

private theorem ibpA_succ_zero (p : ℕ) {α z : ℝ} (hz : z ≠ 0) (hα : α + 1 ≠ 0) :
    ibpA (p + 1) 0 α z
      = 1 / (z * (α + 1)) - ((p + 1 : ℝ) / (z * (α + 1))) * ibpA p 0 (α + 1) z := by
  unfold ibpA
  rw [Finset.sum_range_succ', Finset.mul_sum, sub_eq_add_neg, ← Finset.sum_neg_distrib, add_comm]
  congr 1
  · simp only [pow_zero, Nat.choose_zero_right, Nat.cast_one, Nat.zero_add, Nat.factorial_zero,
      one_mul, pow_one, rising, Nat.cast_zero, add_zero]
  · apply Finset.sum_congr rfl
    intro j _
    have hch : ((j + 1 : ℕ) : ℝ) * (Nat.choose (p + 1) (j + 1) : ℝ)
        = ((p + 1 : ℕ) : ℝ) * (Nat.choose p j : ℝ) := by
      exact_mod_cast choose_succ_mul_fact p j
    have hfac : ((0 + (j + 1)).factorial : ℝ) = ((j + 1 : ℕ) : ℝ) * ((0 + j).factorial : ℝ) := by
      simp only [Nat.zero_add, Nat.factorial_succ]; push_cast; ring
    rw [hfac, show 0 + (j + 1) + 1 = (0 + j + 1) + 1 by omega,
        pow_succ (-1 : ℝ) j, pow_succ z _, rising_succ_left (α + 1) (0 + j + 1)]
    have hnum : (Nat.choose (p + 1) (j + 1) : ℝ) * (((j + 1 : ℕ) : ℝ) * ((0 + j).factorial : ℝ))
        = ((p + 1 : ℕ) : ℝ) * (Nat.choose p j : ℝ) * ((0 + j).factorial : ℝ) := by
      linear_combination ((0 + j).factorial : ℝ) * hch
    calc (-1 : ℝ) ^ j * (-1) * (Nat.choose (p + 1) (j + 1) : ℝ)
          * (((j + 1 : ℕ) : ℝ) * ((0 + j).factorial : ℝ))
          / (z ^ (0 + j + 1) * z * ((α + 1) * rising (α + 1 + 1) (0 + j + 1)))
        = (-1 : ℝ) ^ j * (-1) * ((Nat.choose (p + 1) (j + 1) : ℝ)
          * (((j + 1 : ℕ) : ℝ) * ((0 + j).factorial : ℝ)))
          / (z ^ (0 + j + 1) * z * ((α + 1) * rising (α + 1 + 1) (0 + j + 1))) := by ring
      _ = (-1 : ℝ) ^ j * (-1) * (((p + 1 : ℕ) : ℝ) * (Nat.choose p j : ℝ) * ((0 + j).factorial : ℝ))
          / (z ^ (0 + j + 1) * z * ((α + 1) * rising (α + 1 + 1) (0 + j + 1))) := by rw [hnum]
      _ = -(((p + 1 : ℝ) / (z * (α + 1)))
          * ((-1 : ℝ) ^ j * (Nat.choose p j : ℝ) * ((0 + j).factorial : ℝ)
            / (z ^ (0 + j + 1) * rising (α + 1 + 1) (0 + j + 1)))) := by push_cast; field_simp

private theorem ibpB_succ_zero (p : ℕ) {α z : ℝ} (hz : z ≠ 0) (hα : α + 1 ≠ 0) :
    ibpB (p + 1) 0 α z = ((p + 1 : ℝ) / (z * (α + 1))) * ibpB p 0 (α + 1) z := by
  unfold ibpB
  simp only [Nat.zero_add, Finset.sum_range_one, Nat.choose_self, Nat.cast_one, one_mul, Nat.add_zero]
  have hexp : α + (((p + 1 : ℕ) : ℝ) + ((0 : ℕ) : ℝ) + 1)
      = (α + 1) + ((p : ℝ) + ((0 : ℕ) : ℝ) + 1) := by
    push_cast; ring
  rw [Nat.factorial_succ, hexp, pow_succ z _, rising_succ_left (α + 1) (p + 1)]
  push_cast; field_simp

private theorem ibpA_succ_succ (p q : ℕ) {α z : ℝ} (hz : z ≠ 0) (hα : α + 1 ≠ 0) :
    ibpA (p + 1) (q + 1) α z
      = ((q + 1 : ℝ) / (z * (α + 1))) * ibpA (p + 1) q (α + 1) z
        - ((p + 1 : ℝ) / (z * (α + 1))) * ibpA p (q + 1) (α + 1) z := by
  have h0 : (-1 : ℝ) ^ 0 * (Nat.choose (p + 1) 0 : ℝ) * ((q + 1 + 0).factorial : ℝ)
      / (z ^ (q + 1 + 0 + 1) * rising (α + 1) (q + 1 + 0 + 1))
      = ((q + 1 : ℝ) / (z * (α + 1))) *
        ((-1 : ℝ) ^ 0 * (Nat.choose (p + 1) 0 : ℝ) * ((q + 0).factorial : ℝ)
        / (z ^ (q + 0 + 1) * rising (α + 1 + 1) (q + 0 + 1))) := by
    simp only [pow_zero, Nat.choose_zero_right, Nat.cast_one, one_mul, Nat.add_zero]
    rw [Nat.factorial_succ, pow_succ z _, rising_succ_left (α + 1) (q + 1)]
    push_cast; field_simp
  have hrest : (∑ j ∈ Finset.range (p + 1),
        (-1 : ℝ) ^ (j + 1) * (Nat.choose (p + 1) (j + 1) : ℝ) * ((q + 1 + (j + 1)).factorial : ℝ)
        / (z ^ (q + 1 + (j + 1) + 1) * rising (α + 1) (q + 1 + (j + 1) + 1)))
      = (∑ j ∈ Finset.range (p + 1), ((q + 1 : ℝ) / (z * (α + 1))) *
          ((-1 : ℝ) ^ (j + 1) * (Nat.choose (p + 1) (j + 1) : ℝ) * ((q + (j + 1)).factorial : ℝ)
          / (z ^ (q + (j + 1) + 1) * rising (α + 1 + 1) (q + (j + 1) + 1))))
        - (∑ j ∈ Finset.range (p + 1), ((p + 1 : ℝ) / (z * (α + 1))) *
          ((-1 : ℝ) ^ j * (Nat.choose p j : ℝ) * ((q + 1 + j).factorial : ℝ)
          / (z ^ (q + 1 + j + 1) * rising (α + 1 + 1) (q + 1 + j + 1)))) := by
    rw [← Finset.sum_sub_distrib]
    apply Finset.sum_congr rfl
    intro j _
    have hch : ((j + 1 : ℕ) : ℝ) * (Nat.choose (p + 1) (j + 1) : ℝ)
        = ((p + 1 : ℕ) : ℝ) * (Nat.choose p j : ℝ) := by
      exact_mod_cast choose_succ_mul_fact p j
    have heq_idx : q + 1 + j = q + (j + 1) := by omega
    rw [show q + 1 + (j + 1) = (q + (j + 1)) + 1 by omega,
        Nat.factorial_succ, pow_succ z _, rising_succ_left (α + 1) (q + (j + 1) + 1),
        heq_idx, pow_succ (-1 : ℝ) j]
    push_cast
    have hnum : (Nat.choose (p + 1) (j + 1) : ℝ) * (((q : ℝ) + ((j : ℝ) + 1) + 1) * ((q + (j + 1)).factorial : ℝ))
        = ((q : ℝ) + 1) * (Nat.choose (p + 1) (j + 1) : ℝ) * ((q + (j + 1)).factorial : ℝ)
          + ((p : ℝ) + 1) * (Nat.choose p j : ℝ) * ((q + (j + 1)).factorial : ℝ) := by
      have hch' : ((j : ℝ) + 1) * (Nat.choose (p + 1) (j + 1) : ℝ)
          = ((p : ℝ) + 1) * (Nat.choose p j : ℝ) := by exact_mod_cast hch
      linear_combination ((q + (j + 1)).factorial : ℝ) * hch'
    calc (-1 : ℝ) ^ j * (-1) * (Nat.choose (p + 1) (j + 1) : ℝ)
          * (((q : ℝ) + ((j : ℝ) + 1) + 1) * ((q + (j + 1)).factorial : ℝ))
          / (z ^ (q + (j + 1) + 1) * z * ((α + 1) * rising (α + 1 + 1) (q + (j + 1) + 1)))
        = (-1 : ℝ) ^ j * (-1) * ((Nat.choose (p + 1) (j + 1) : ℝ)
          * (((q : ℝ) + ((j : ℝ) + 1) + 1) * ((q + (j + 1)).factorial : ℝ)))
          / (z ^ (q + (j + 1) + 1) * z * ((α + 1) * rising (α + 1 + 1) (q + (j + 1) + 1))) := by ring
      _ = (-1 : ℝ) ^ j * (-1) * (((q : ℝ) + 1) * (Nat.choose (p + 1) (j + 1) : ℝ) * ((q + (j + 1)).factorial : ℝ)
          + ((p : ℝ) + 1) * (Nat.choose p j : ℝ) * ((q + (j + 1)).factorial : ℝ))
          / (z ^ (q + (j + 1) + 1) * z * ((α + 1) * rising (α + 1 + 1) (q + (j + 1) + 1))) := by rw [hnum]
      _ = ((q : ℝ) + 1) / (z * (α + 1)) *
            ((-1 : ℝ) ^ j * (-1) * (Nat.choose (p + 1) (j + 1) : ℝ) * ((q + (j + 1)).factorial : ℝ)
            / (z ^ (q + (j + 1) + 1) * rising (α + 1 + 1) (q + (j + 1) + 1)))
          - ((p : ℝ) + 1) / (z * (α + 1)) *
            ((-1 : ℝ) ^ j * (Nat.choose p j : ℝ) * ((q + (j + 1)).factorial : ℝ)
            / (z ^ (q + (j + 1) + 1) * rising (α + 1 + 1) (q + (j + 1) + 1))) := by
            field_simp; ring
  have hL : ibpA (p + 1) (q + 1) α z
      = (-1 : ℝ) ^ 0 * (Nat.choose (p + 1) 0 : ℝ) * ((q + 1 + 0).factorial : ℝ)
          / (z ^ (q + 1 + 0 + 1) * rising (α + 1) (q + 1 + 0 + 1))
        + ∑ j ∈ Finset.range (p + 1),
            (-1 : ℝ) ^ (j + 1) * (Nat.choose (p + 1) (j + 1) : ℝ)
              * ((q + 1 + (j + 1)).factorial : ℝ)
            / (z ^ (q + 1 + (j + 1) + 1) * rising (α + 1) (q + 1 + (j + 1) + 1)) := by
    unfold ibpA
    rw [Finset.sum_range_succ' _ (p + 1)]
    ring
  have hRq : ibpA (p + 1) q (α + 1) z
      = (-1 : ℝ) ^ 0 * (Nat.choose (p + 1) 0 : ℝ) * ((q + 0).factorial : ℝ)
          / (z ^ (q + 0 + 1) * rising (α + 1 + 1) (q + 0 + 1))
        + ∑ j ∈ Finset.range (p + 1),
            (-1 : ℝ) ^ (j + 1) * (Nat.choose (p + 1) (j + 1) : ℝ)
              * ((q + (j + 1)).factorial : ℝ)
            / (z ^ (q + (j + 1) + 1) * rising (α + 1 + 1) (q + (j + 1) + 1)) := by
    unfold ibpA
    rw [Finset.sum_range_succ' _ (p + 1)]
    ring
  have hRp : ibpA p (q + 1) (α + 1) z
      = ∑ j ∈ Finset.range (p + 1),
          (-1 : ℝ) ^ j * (Nat.choose p j : ℝ) * ((q + 1 + j).factorial : ℝ)
          / (z ^ (q + 1 + j + 1) * rising (α + 1 + 1) (q + 1 + j + 1)) := rfl
  rw [hL, hRq, hRp, mul_add (((q : ℝ) + 1) / (z * (α + 1))), Finset.mul_sum, Finset.mul_sum]
  linear_combination h0 + hrest

private theorem ibpB_succ_succ (p q : ℕ) {α z : ℝ} (hz : z ≠ 0) (hα : α + 1 ≠ 0) :
    ibpB (p + 1) (q + 1) α z
      = ((q + 1 : ℝ) / (z * (α + 1))) * ibpB (p + 1) q (α + 1) z
        + ((p + 1 : ℝ) / (z * (α + 1))) * ibpB p (q + 1) (α + 1) z := by
  have h0 : (Nat.choose (q + 1) 0 : ℝ) * ((p + 1 + 0).factorial : ℝ)
        * (1 - z) ^ (α + ((p + 1 + 0 + 1 : ℕ) : ℝ))
      / (z ^ (p + 1 + 0 + 1) * rising (α + 1) (p + 1 + 0 + 1))
      = ((p + 1 : ℝ) / (z * (α + 1))) *
        ((Nat.choose (q + 1) 0 : ℝ) * ((p + 0).factorial : ℝ)
        * (1 - z) ^ (α + 1 + ((p + 0 + 1 : ℕ) : ℝ))
        / (z ^ (p + 0 + 1) * rising (α + 1 + 1) (p + 0 + 1))) := by
    simp only [Nat.choose_zero_right, Nat.cast_one, one_mul, Nat.add_zero]
    have hexp : α + ((p + 1 + 1 : ℕ) : ℝ) = α + 1 + ((p + 1 : ℕ) : ℝ) := by push_cast; ring
    rw [Nat.factorial_succ, hexp, pow_succ z _, rising_succ_left (α + 1) (p + 1)]
    push_cast; field_simp
  have hrest : (∑ k ∈ Finset.range (q + 1),
        (Nat.choose (q + 1) (k + 1) : ℝ) * ((p + 1 + (k + 1)).factorial : ℝ)
        * (1 - z) ^ (α + ((p + 1 + (k + 1) + 1 : ℕ) : ℝ))
        / (z ^ (p + 1 + (k + 1) + 1) * rising (α + 1) (p + 1 + (k + 1) + 1)))
      = (∑ k ∈ Finset.range (q + 1), ((q + 1 : ℝ) / (z * (α + 1))) *
          ((Nat.choose q k : ℝ) * ((p + 1 + k).factorial : ℝ)
          * (1 - z) ^ (α + 1 + ((p + 1 + k + 1 : ℕ) : ℝ))
          / (z ^ (p + 1 + k + 1) * rising (α + 1 + 1) (p + 1 + k + 1))))
        + (∑ k ∈ Finset.range (q + 1), ((p + 1 : ℝ) / (z * (α + 1))) *
          ((Nat.choose (q + 1) (k + 1) : ℝ) * ((p + (k + 1)).factorial : ℝ)
          * (1 - z) ^ (α + 1 + ((p + (k + 1) + 1 : ℕ) : ℝ))
          / (z ^ (p + (k + 1) + 1) * rising (α + 1 + 1) (p + (k + 1) + 1)))) := by
    rw [← Finset.sum_add_distrib]
    apply Finset.sum_congr rfl
    intro k _
    have hch : ((k + 1 : ℕ) : ℝ) * (Nat.choose (q + 1) (k + 1) : ℝ)
        = ((q + 1 : ℕ) : ℝ) * (Nat.choose q k : ℝ) := by
      exact_mod_cast choose_succ_mul_fact q k
    have heq_idx : p + 1 + k = p + (k + 1) := by omega
    have hexp : α + ((p + 1 + (k + 1) + 1 : ℕ) : ℝ) = α + 1 + ((p + (k + 1) + 1 : ℕ) : ℝ) := by
      push_cast; ring
    rw [hexp, heq_idx, show p + 1 + (k + 1) = (p + (k + 1)) + 1 by omega,
        Nat.factorial_succ, pow_succ z _, rising_succ_left (α + 1) (p + (k + 1) + 1)]
    push_cast
    have hnum : (Nat.choose (q + 1) (k + 1) : ℝ) * (((p : ℝ) + ((k : ℝ) + 1) + 1) * ((p + (k + 1)).factorial : ℝ))
        = ((q : ℝ) + 1) * (Nat.choose q k : ℝ) * ((p + (k + 1)).factorial : ℝ)
          + ((p : ℝ) + 1) * (Nat.choose (q + 1) (k + 1) : ℝ) * ((p + (k + 1)).factorial : ℝ) := by
      have hch' : ((k : ℝ) + 1) * (Nat.choose (q + 1) (k + 1) : ℝ)
          = ((q : ℝ) + 1) * (Nat.choose q k : ℝ) := by exact_mod_cast hch
      linear_combination ((p + (k + 1)).factorial : ℝ) * hch'
    set E := (1 - z) ^ (α + 1 + ((p : ℝ) + ((k : ℝ) + 1) + 1))
    calc (Nat.choose (q + 1) (k + 1) : ℝ)
          * (((p : ℝ) + ((k : ℝ) + 1) + 1) * ((p + (k + 1)).factorial : ℝ)) * E
          / (z ^ (p + (k + 1) + 1) * z * ((α + 1) * rising (α + 1 + 1) (p + (k + 1) + 1)))
        = (((q : ℝ) + 1) * (Nat.choose q k : ℝ) * ((p + (k + 1)).factorial : ℝ)
          + ((p : ℝ) + 1) * (Nat.choose (q + 1) (k + 1) : ℝ) * ((p + (k + 1)).factorial : ℝ)) * E
          / (z ^ (p + (k + 1) + 1) * z * ((α + 1) * rising (α + 1 + 1) (p + (k + 1) + 1))) := by
            rw [hnum]
      _ = ((q : ℝ) + 1) / (z * (α + 1)) *
            ((Nat.choose q k : ℝ) * ((p + (k + 1)).factorial : ℝ) * E
            / (z ^ (p + (k + 1) + 1) * rising (α + 1 + 1) (p + (k + 1) + 1)))
          + ((p : ℝ) + 1) / (z * (α + 1)) *
            ((Nat.choose (q + 1) (k + 1) : ℝ) * ((p + (k + 1)).factorial : ℝ) * E
            / (z ^ (p + (k + 1) + 1) * rising (α + 1 + 1) (p + (k + 1) + 1))) := by field_simp
  have hL : ibpB (p + 1) (q + 1) α z
      = (Nat.choose (q + 1) 0 : ℝ) * ((p + 1 + 0).factorial : ℝ)
          * (1 - z) ^ (α + (((p + 1 : ℕ) : ℝ) + ((0 : ℕ) : ℝ) + 1))
          / (z ^ (p + 1 + 0 + 1) * rising (α + 1) (p + 1 + 0 + 1))
        + ∑ k ∈ Finset.range (q + 1),
            (Nat.choose (q + 1) (k + 1) : ℝ) * ((p + 1 + (k + 1)).factorial : ℝ)
              * (1 - z) ^ (α + (((p + 1 : ℕ) : ℝ) + ((k + 1 : ℕ) : ℝ) + 1))
            / (z ^ (p + 1 + (k + 1) + 1) * rising (α + 1) (p + 1 + (k + 1) + 1)) := by
    unfold ibpB
    rw [Finset.sum_range_succ' _ (q + 1)]
    push_cast; ring
  have hRq : ibpB (p + 1) q (α + 1) z
      = ∑ k ∈ Finset.range (q + 1),
          (Nat.choose q k : ℝ) * ((p + 1 + k).factorial : ℝ)
            * (1 - z) ^ (α + 1 + (((p + 1 : ℕ) : ℝ) + (k : ℝ) + 1))
          / (z ^ (p + 1 + k + 1) * rising (α + 1 + 1) (p + 1 + k + 1)) := rfl
  have hRp : ibpB p (q + 1) (α + 1) z
      = (Nat.choose (q + 1) 0 : ℝ) * ((p + 0).factorial : ℝ)
          * (1 - z) ^ (α + 1 + ((p : ℝ) + ((0 : ℕ) : ℝ) + 1))
          / (z ^ (p + 0 + 1) * rising (α + 1 + 1) (p + 0 + 1))
        + ∑ k ∈ Finset.range (q + 1),
            (Nat.choose (q + 1) (k + 1) : ℝ) * ((p + (k + 1)).factorial : ℝ)
              * (1 - z) ^ (α + 1 + ((p : ℝ) + ((k + 1 : ℕ) : ℝ) + 1))
            / (z ^ (p + (k + 1) + 1) * rising (α + 1 + 1) (p + (k + 1) + 1)) := by
    unfold ibpB
    rw [Finset.sum_range_succ' _ (q + 1)]
    push_cast; ring
  rw [hL, hRq, hRp, mul_add (((p : ℝ) + 1) / (z * (α + 1))), Finset.mul_sum, Finset.mul_sum]
  simp only [Nat.cast_add, Nat.cast_one, Nat.cast_zero] at h0 hrest ⊢
  linear_combination h0 + hrest

/-- Master IBP Closed-Form Theorem for all `p, q : ℕ`, half-integer `α = halfInt M`, `0 < z < 1`. -/
theorem integral_ibp_closed {z : ℝ} (hz0 : 0 < z) (hz1 : z < 1) :
    ∀ n p q : ℕ, p + q = n → ∀ M : ℤ,
      ∫ t in (0 : ℝ)..1, t ^ q * (1 - t) ^ p * (1 - z * t) ^ (halfInt M)
        = ibpA p q (halfInt M) z - (-1 : ℝ) ^ p * ibpB p q (halfInt M) z := by
  intro n
  induction n with
  | zero =>
    intro p q hpq M
    have hp : p = 0 := by omega
    have hq : q = 0 := by omega
    subst hp; subst hq
    have hα : halfInt M + 1 ≠ 0 := by
      rw [halfInt_add_one]; exact halfInt_add_nat_ne_zero (M + 1) 0 |> (by simpa using ·)
    have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt
      (a := (0 : ℝ)) (b := 1)
      (f := fun t => (1 - z * t) ^ (halfInt M + 1))
      (f' := fun t => (halfInt M + 1) * (1 - z * t) ^ (halfInt M) * (-z))
      (fun t ht => by
        rw [Set.uIcc_of_le (by norm_num : (0 : ℝ) ≤ 1)] at ht
        have hu : 0 < 1 - z * t := by
          have : z * t ≤ z := by simpa only [mul_one] using mul_le_mul_of_nonneg_left ht.2 hz0.le
          linarith
        exact hasDerivAt_one_sub_mul_rpow hu)
      (by
        have hc := continuousOn_integrand hz0 hz1 0 0 (α := halfInt M)
        have hc' : ContinuousOn (fun t : ℝ => (halfInt M + 1) * (1 - z * t) ^ halfInt M * (-z))
            (Set.uIcc 0 1) := by
          have h0 : ContinuousOn (fun t : ℝ => (1 - z * t) ^ halfInt M) (Set.uIcc 0 1) := by
            simpa only [pow_zero, one_mul] using hc
          exact (continuousOn_const.mul h0).mul continuousOn_const
        exact hc'.intervalIntegrable)
    have hmul : ∫ t in (0 : ℝ)..1, (halfInt M + 1) * (1 - z * t) ^ halfInt M * (-z)
        = (-(z * (halfInt M + 1))) * ∫ t in (0 : ℝ)..1, (1 - z * t) ^ halfInt M := by
      rw [← intervalIntegral.integral_const_mul]
      congr 1; ext t; ring
    rw [hmul] at hftc
    simp only [mul_one, mul_zero, sub_zero, Real.one_rpow] at hftc
    have hI : ∫ t in (0 : ℝ)..1, (1 - z * t) ^ halfInt M
        = (1 - (1 - z) ^ (halfInt M + 1)) / (z * (halfInt M + 1)) := by
      have hne : z * (halfInt M + 1) ≠ 0 := mul_ne_zero hz0.ne' hα
      apply eq_div_of_mul_eq hne
      linarith
    have hA0 : ibpA 0 0 (halfInt M) z = 1 / (z * (halfInt M + 1)) := by
      simp [ibpA, rising]
    have hB0 : ibpB 0 0 (halfInt M) z
        = (1 - z) ^ (halfInt M + 1) / (z * (halfInt M + 1)) := by
      simp [ibpB, rising]
    simp only [pow_zero, one_mul]
    rw [hI, hA0, hB0]; field_simp
  | succ n ih =>
    intro p q hpq M
    have hα : halfInt M + 1 ≠ 0 := by
      rw [halfInt_add_one]; simpa using halfInt_add_nat_ne_zero (M + 1) 0
    have hne : z * (halfInt M + 1) ≠ 0 := mul_ne_zero hz0.ne' hα
    -- Common FTC on F(t) = t^q * (1 - t)^p * (1 - z * t)^(α + 1)
    cases p with
    | zero =>
      cases q with
      | zero => omega
      | succ q' =>
        have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt
          (a := (0 : ℝ)) (b := 1)
          (f := fun t => t ^ (q' + 1) * (1 - z * t) ^ (halfInt M + 1))
          (f' := fun t => ((q' + 1 : ℝ) * t ^ q') * (1 - z * t) ^ (halfInt M + 1)
              + t ^ (q' + 1) * ((halfInt M + 1) * (1 - z * t) ^ halfInt M * (-z)))
          (fun t ht => by
            rw [Set.uIcc_of_le (by norm_num : (0 : ℝ) ≤ 1)] at ht
            have hu : 0 < 1 - z * t := by
              have : z * t ≤ z := by simpa only [mul_one] using mul_le_mul_of_nonneg_left ht.2 hz0.le
              linarith
            have hd1 : HasDerivAt (fun x : ℝ => x ^ (q' + 1)) ((q' + 1 : ℝ) * t ^ q') t := by
              simpa using hasDerivAt_pow (q' + 1) t
            exact hd1.mul (hasDerivAt_one_sub_mul_rpow hu))
          (by
            have hc1 : ContinuousOn (fun t : ℝ => ((q' + 1 : ℝ) * t ^ q') * (1 - z * t) ^ (halfInt M + 1))
                (Set.uIcc 0 1) := by
              have h := continuousOn_integrand hz0 hz1 0 q' (α := halfInt M + 1)
              have h' : ContinuousOn (fun t : ℝ => t ^ q' * (1 - z * t) ^ (halfInt M + 1)) (Set.uIcc 0 1) := by
                simpa only [pow_zero, mul_one] using h
              refine ContinuousOn.congr ((continuousOn_const (c := ((q' : ℝ) + 1))).mul h') ?_
              intro t _
              simp only [Pi.mul_apply]; ring
            have hc2 : ContinuousOn (fun t : ℝ => t ^ (q' + 1) * ((halfInt M + 1) * (1 - z * t) ^ halfInt M * (-z)))
                (Set.uIcc 0 1) := by
              have h := continuousOn_integrand hz0 hz1 0 (q' + 1) (α := halfInt M)
              have h' : ContinuousOn (fun t : ℝ => t ^ (q' + 1) * (1 - z * t) ^ halfInt M) (Set.uIcc 0 1) := by
                simpa only [pow_zero, mul_one] using h
              have heq : (fun t : ℝ => t ^ (q' + 1) * ((halfInt M + 1) * (1 - z * t) ^ halfInt M * (-z)))
                  = (fun t : ℝ => ((halfInt M + 1) * (-z)) * (t ^ (q' + 1) * (1 - z * t) ^ halfInt M)) := by
                ext t; ring
              rw [heq]; exact continuousOn_const.mul h'
            exact (hc1.add hc2).intervalIntegrable)
        have hint1 : IntervalIntegrable (fun t : ℝ => ((q' + 1 : ℝ) * t ^ q') * (1 - z * t) ^ (halfInt M + 1))
            MeasureTheory.volume 0 1 := by
          have h := continuousOn_integrand hz0 hz1 0 q' (α := halfInt M + 1)
          have h' : ContinuousOn (fun t : ℝ => t ^ q' * (1 - z * t) ^ (halfInt M + 1)) (Set.uIcc 0 1) := by
            simpa only [pow_zero, mul_one] using h
          exact (ContinuousOn.congr ((continuousOn_const (c := ((q' : ℝ) + 1))).mul h')
            (fun t _ => by simp only [Pi.mul_apply]; ring)).intervalIntegrable
        have hint2 : IntervalIntegrable (fun t : ℝ => t ^ (q' + 1) * ((halfInt M + 1) * (1 - z * t) ^ halfInt M * (-z)))
            MeasureTheory.volume 0 1 := by
          have h := continuousOn_integrand hz0 hz1 0 (q' + 1) (α := halfInt M)
          have h' : ContinuousOn (fun t : ℝ => t ^ (q' + 1) * (1 - z * t) ^ halfInt M) (Set.uIcc 0 1) := by
            simpa only [pow_zero, mul_one] using h
          have heq : (fun t : ℝ => t ^ (q' + 1) * ((halfInt M + 1) * (1 - z * t) ^ halfInt M * (-z)))
              = (fun t : ℝ => ((halfInt M + 1) * (-z)) * (t ^ (q' + 1) * (1 - z * t) ^ halfInt M)) := by
            ext t; ring
          rw [heq]; exact (continuousOn_const.mul h').intervalIntegrable
        rw [intervalIntegral.integral_add hint1 hint2] at hftc
        have hI1 : ∫ t in (0 : ℝ)..1, ((q' + 1 : ℝ) * t ^ q') * (1 - z * t) ^ (halfInt M + 1)
            = (q' + 1 : ℝ) * ∫ t in (0 : ℝ)..1, t ^ q' * (1 - t) ^ 0 * (1 - z * t) ^ (halfInt (M + 1)) := by
          rw [← intervalIntegral.integral_const_mul]
          congr 1; ext t; rw [pow_zero, mul_one, halfInt_add_one]; ring
        have hI2 : ∫ t in (0 : ℝ)..1, t ^ (q' + 1) * ((halfInt M + 1) * (1 - z * t) ^ halfInt M * (-z))
            = (-(z * (halfInt M + 1))) * ∫ t in (0 : ℝ)..1, t ^ (q' + 1) * (1 - t) ^ 0 * (1 - z * t) ^ halfInt M := by
          rw [← intervalIntegral.integral_const_mul]
          congr 1; ext t; rw [pow_zero, mul_one]; ring
        rw [hI1, hI2] at hftc
        simp only [one_pow, one_mul, mul_one, zero_pow (Nat.succ_ne_zero q'), zero_mul, sub_zero] at hftc
        have hstep : ∫ t in (0 : ℝ)..1, t ^ (q' + 1) * (1 - t) ^ 0 * (1 - z * t) ^ halfInt M
            = -(1 - z) ^ (halfInt M + 1) / (z * (halfInt M + 1))
              + ((q' + 1 : ℝ) / (z * (halfInt M + 1)))
                * ∫ t in (0 : ℝ)..1, t ^ q' * (1 - t) ^ 0 * (1 - z * t) ^ halfInt (M + 1) := by
          apply mul_left_cancel₀ hne
          simp only [pow_zero, mul_one] at hftc ⊢
          field_simp; linarith
        rw [hstep, ih 0 q' (by omega) (M + 1), ← halfInt_add_one M,
            ibpA_zero_succ q' hz0.ne' hα, ibpB_zero_succ q' hz0.ne' hα]
        simp only [pow_zero, one_mul]; ring
    | succ p' =>
      cases q with
      | zero =>
        have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt
          (a := (0 : ℝ)) (b := 1)
          (f := fun t => (1 - t) ^ (p' + 1) * (1 - z * t) ^ (halfInt M + 1))
          (f' := fun t => (-(p' + 1 : ℝ) * (1 - t) ^ p') * (1 - z * t) ^ (halfInt M + 1)
              + (1 - t) ^ (p' + 1) * ((halfInt M + 1) * (1 - z * t) ^ halfInt M * (-z)))
          (fun t ht => by
            rw [Set.uIcc_of_le (by norm_num : (0 : ℝ) ≤ 1)] at ht
            have hu : 0 < 1 - z * t := by
              have : z * t ≤ z := by simpa only [mul_one] using mul_le_mul_of_nonneg_left ht.2 hz0.le
              linarith
            have hd1 : HasDerivAt (fun x : ℝ => (1 - x) ^ (p' + 1))
                (-(p' + 1 : ℝ) * (1 - t) ^ p') t := by
              have hsub : HasDerivAt (fun x : ℝ => 1 - x) (-1) t := by
                simpa using (hasDerivAt_id t).const_sub (1 : ℝ)
              have hc := (hasDerivAt_pow (p' + 1) (1 - t)).comp t hsub
              exact hc.congr_deriv (by push_cast; ring)
            exact hd1.mul (hasDerivAt_one_sub_mul_rpow hu))
          (by
            have hc1 : ContinuousOn (fun t : ℝ => (-(p' + 1 : ℝ) * (1 - t) ^ p') * (1 - z * t) ^ (halfInt M + 1))
                (Set.uIcc 0 1) := by
              have h := continuousOn_integrand hz0 hz1 p' 0 (α := halfInt M + 1)
              have h' : ContinuousOn (fun t : ℝ => (1 - t) ^ p' * (1 - z * t) ^ (halfInt M + 1)) (Set.uIcc 0 1) := by
                simpa only [pow_zero, one_mul] using h
              refine ContinuousOn.congr ((continuousOn_const (c := (-((p' : ℝ) + 1)))).mul h') ?_
              intro t _
              simp only [Pi.mul_apply]; ring
            have hc2 : ContinuousOn (fun t : ℝ => (1 - t) ^ (p' + 1) * ((halfInt M + 1) * (1 - z * t) ^ halfInt M * (-z)))
                (Set.uIcc 0 1) := by
              have h := continuousOn_integrand hz0 hz1 (p' + 1) 0 (α := halfInt M)
              have h' : ContinuousOn (fun t : ℝ => (1 - t) ^ (p' + 1) * (1 - z * t) ^ halfInt M) (Set.uIcc 0 1) := by
                simpa only [pow_zero, one_mul] using h
              have heq : (fun t : ℝ => (1 - t) ^ (p' + 1) * ((halfInt M + 1) * (1 - z * t) ^ halfInt M * (-z)))
                  = (fun t : ℝ => ((halfInt M + 1) * (-z)) * ((1 - t) ^ (p' + 1) * (1 - z * t) ^ halfInt M)) := by
                ext t; ring
              rw [heq]; exact continuousOn_const.mul h'
            exact (hc1.add hc2).intervalIntegrable)
        have hint1 : IntervalIntegrable (fun t : ℝ => (-(p' + 1 : ℝ) * (1 - t) ^ p') * (1 - z * t) ^ (halfInt M + 1))
            MeasureTheory.volume 0 1 := by
          have h := continuousOn_integrand hz0 hz1 p' 0 (α := halfInt M + 1)
          have h' : ContinuousOn (fun t : ℝ => (1 - t) ^ p' * (1 - z * t) ^ (halfInt M + 1)) (Set.uIcc 0 1) := by
            simpa only [pow_zero, one_mul] using h
          exact (ContinuousOn.congr ((continuousOn_const (c := (-((p' : ℝ) + 1)))).mul h')
            (fun t _ => by simp only [Pi.mul_apply]; ring)).intervalIntegrable
        have hint2 : IntervalIntegrable (fun t : ℝ => (1 - t) ^ (p' + 1) * ((halfInt M + 1) * (1 - z * t) ^ halfInt M * (-z)))
            MeasureTheory.volume 0 1 := by
          have h := continuousOn_integrand hz0 hz1 (p' + 1) 0 (α := halfInt M)
          have h' : ContinuousOn (fun t : ℝ => (1 - t) ^ (p' + 1) * (1 - z * t) ^ halfInt M) (Set.uIcc 0 1) := by
            simpa only [pow_zero, one_mul] using h
          have heq : (fun t : ℝ => (1 - t) ^ (p' + 1) * ((halfInt M + 1) * (1 - z * t) ^ halfInt M * (-z)))
              = (fun t : ℝ => ((halfInt M + 1) * (-z)) * ((1 - t) ^ (p' + 1) * (1 - z * t) ^ halfInt M)) := by
            ext t; ring
          rw [heq]; exact (continuousOn_const.mul h').intervalIntegrable
        rw [intervalIntegral.integral_add hint1 hint2] at hftc
        have hI1 : ∫ t in (0 : ℝ)..1, (-(p' + 1 : ℝ) * (1 - t) ^ p') * (1 - z * t) ^ (halfInt M + 1)
            = -(p' + 1 : ℝ) * ∫ t in (0 : ℝ)..1, t ^ 0 * (1 - t) ^ p' * (1 - z * t) ^ halfInt (M + 1) := by
          rw [← intervalIntegral.integral_const_mul]
          congr 1; ext t; rw [pow_zero, one_mul, halfInt_add_one]; ring
        have hI2 : ∫ t in (0 : ℝ)..1, (1 - t) ^ (p' + 1) * ((halfInt M + 1) * (1 - z * t) ^ halfInt M * (-z))
            = (-(z * (halfInt M + 1))) * ∫ t in (0 : ℝ)..1, t ^ 0 * (1 - t) ^ (p' + 1) * (1 - z * t) ^ halfInt M := by
          rw [← intervalIntegral.integral_const_mul]
          congr 1; ext t; rw [pow_zero, one_mul]; ring
        rw [hI1, hI2] at hftc
        simp only [sub_self, zero_pow (Nat.succ_ne_zero p'), zero_mul, sub_zero, one_pow, mul_zero,
          Real.one_rpow, one_mul, zero_sub] at hftc
        have hstep : ∫ t in (0 : ℝ)..1, t ^ 0 * (1 - t) ^ (p' + 1) * (1 - z * t) ^ halfInt M
            = 1 / (z * (halfInt M + 1))
              - ((p' + 1 : ℝ) / (z * (halfInt M + 1)))
                * ∫ t in (0 : ℝ)..1, t ^ 0 * (1 - t) ^ p' * (1 - z * t) ^ halfInt (M + 1) := by
          apply mul_left_cancel₀ hne
          simp only [pow_zero, one_mul] at hftc ⊢
          field_simp; linarith
        rw [hstep, ih p' 0 (by omega) (M + 1), ← halfInt_add_one M,
            ibpA_succ_zero p' hz0.ne' hα, ibpB_succ_zero p' hz0.ne' hα, pow_succ (-1 : ℝ) p']
        ring
      | succ q' =>
        have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt
          (a := (0 : ℝ)) (b := 1)
          (f := fun t => (t ^ (q' + 1) * (1 - t) ^ (p' + 1)) * (1 - z * t) ^ (halfInt M + 1))
          (f' := fun t => (((q' + 1 : ℝ) * t ^ q') * (1 - t) ^ (p' + 1)
                + t ^ (q' + 1) * (-(p' + 1 : ℝ) * (1 - t) ^ p')) * (1 - z * t) ^ (halfInt M + 1)
              + (t ^ (q' + 1) * (1 - t) ^ (p' + 1)) * ((halfInt M + 1) * (1 - z * t) ^ halfInt M * (-z)))
          (fun t ht => by
            rw [Set.uIcc_of_le (by norm_num : (0 : ℝ) ≤ 1)] at ht
            have hu : 0 < 1 - z * t := by
              have : z * t ≤ z := by simpa only [mul_one] using mul_le_mul_of_nonneg_left ht.2 hz0.le
              linarith
            have hdq : HasDerivAt (fun x : ℝ => x ^ (q' + 1)) ((q' + 1 : ℝ) * t ^ q') t := by
              simpa using hasDerivAt_pow (q' + 1) t
            have hdp : HasDerivAt (fun x : ℝ => (1 - x) ^ (p' + 1))
                (-(p' + 1 : ℝ) * (1 - t) ^ p') t := by
              have hsub : HasDerivAt (fun x : ℝ => 1 - x) (-1) t := by
                simpa using (hasDerivAt_id t).const_sub (1 : ℝ)
              have hc := (hasDerivAt_pow (p' + 1) (1 - t)).comp t hsub
              exact hc.congr_deriv (by push_cast; ring)
            exact (hdq.mul hdp).mul (hasDerivAt_one_sub_mul_rpow hu))
          (by
            have h1 := ((continuousOn_const (c := ((q' : ℝ) + 1))).mul (continuousOn_integrand hz0 hz1 (p' + 1) q' (α := halfInt M + 1)))
            have h2 := ((continuousOn_const (c := (-((p' : ℝ) + 1)))).mul (continuousOn_integrand hz0 hz1 p' (q' + 1) (α := halfInt M + 1)))
            have h3 := ((continuousOn_const (c := ((halfInt M + 1) * (-z)))).mul (continuousOn_integrand hz0 hz1 (p' + 1) (q' + 1) (α := halfInt M)))
            have hsum := ((h1.add h2).add h3)
            refine (ContinuousOn.congr hsum ?_).intervalIntegrable
            intro t _
            simp only [Pi.add_apply, Pi.mul_apply]; ring)
        have hintA : IntervalIntegrable (fun t : ℝ => (q' + 1 : ℝ) * (t ^ q' * (1 - t) ^ (p' + 1) * (1 - z * t) ^ (halfInt M + 1)))
            MeasureTheory.volume 0 1 :=
          (continuousOn_const.mul (continuousOn_integrand hz0 hz1 (p' + 1) q' (α := halfInt M + 1))).intervalIntegrable
        have hintB : IntervalIntegrable (fun t : ℝ => (-(p' + 1 : ℝ)) * (t ^ (q' + 1) * (1 - t) ^ p' * (1 - z * t) ^ (halfInt M + 1)))
            MeasureTheory.volume 0 1 :=
          (continuousOn_const.mul (continuousOn_integrand hz0 hz1 p' (q' + 1) (α := halfInt M + 1))).intervalIntegrable
        have hintC : IntervalIntegrable (fun t : ℝ => (-(z * (halfInt M + 1))) * (t ^ (q' + 1) * (1 - t) ^ (p' + 1) * (1 - z * t) ^ halfInt M))
            MeasureTheory.volume 0 1 :=
          (continuousOn_const.mul (continuousOn_integrand hz0 hz1 (p' + 1) (q' + 1) (α := halfInt M))).intervalIntegrable
        have hsplit : ∫ t in (0 : ℝ)..1,
            ((((q' + 1 : ℝ) * t ^ q') * (1 - t) ^ (p' + 1)
                + t ^ (q' + 1) * (-(p' + 1 : ℝ) * (1 - t) ^ p')) * (1 - z * t) ^ (halfInt M + 1)
              + (t ^ (q' + 1) * (1 - t) ^ (p' + 1)) * ((halfInt M + 1) * (1 - z * t) ^ halfInt M * (-z)))
            = (q' + 1 : ℝ) * (∫ t in (0 : ℝ)..1, t ^ q' * (1 - t) ^ (p' + 1) * (1 - z * t) ^ halfInt (M + 1))
              - (p' + 1 : ℝ) * (∫ t in (0 : ℝ)..1, t ^ (q' + 1) * (1 - t) ^ p' * (1 - z * t) ^ halfInt (M + 1))
              - (z * (halfInt M + 1)) * (∫ t in (0 : ℝ)..1, t ^ (q' + 1) * (1 - t) ^ (p' + 1) * (1 - z * t) ^ halfInt M) := by
          have hrew : (fun t : ℝ => ((((q' + 1 : ℝ) * t ^ q') * (1 - t) ^ (p' + 1)
                  + t ^ (q' + 1) * (-(p' + 1 : ℝ) * (1 - t) ^ p')) * (1 - z * t) ^ (halfInt M + 1)
                + (t ^ (q' + 1) * (1 - t) ^ (p' + 1)) * ((halfInt M + 1) * (1 - z * t) ^ halfInt M * (-z))))
              = fun t => ((q' + 1 : ℝ) * (t ^ q' * (1 - t) ^ (p' + 1) * (1 - z * t) ^ (halfInt M + 1))
                + (-(p' + 1 : ℝ)) * (t ^ (q' + 1) * (1 - t) ^ p' * (1 - z * t) ^ (halfInt M + 1)))
                + (-(z * (halfInt M + 1))) * (t ^ (q' + 1) * (1 - t) ^ (p' + 1) * (1 - z * t) ^ halfInt M) := by
            ext t; ring
          rw [hrew, intervalIntegral.integral_add (hintA.add hintB) hintC,
              intervalIntegral.integral_add hintA hintB,
              intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul,
              intervalIntegral.integral_const_mul, halfInt_add_one]
          ring
        rw [hsplit] at hftc
        simp only [sub_self, zero_pow (Nat.succ_ne_zero p'), zero_pow (Nat.succ_ne_zero q'),
          mul_zero, zero_mul, sub_zero] at hftc
        have hstep : ∫ t in (0 : ℝ)..1, t ^ (q' + 1) * (1 - t) ^ (p' + 1) * (1 - z * t) ^ halfInt M
            = ((q' + 1 : ℝ) / (z * (halfInt M + 1)))
                * (∫ t in (0 : ℝ)..1, t ^ q' * (1 - t) ^ (p' + 1) * (1 - z * t) ^ halfInt (M + 1))
              - ((p' + 1 : ℝ) / (z * (halfInt M + 1)))
                * (∫ t in (0 : ℝ)..1, t ^ (q' + 1) * (1 - t) ^ p' * (1 - z * t) ^ halfInt (M + 1)) := by
          apply mul_left_cancel₀ hne
          field_simp; linarith
        rw [hstep, ih (p' + 1) q' (by omega) (M + 1), ih p' (q' + 1) (by omega) (M + 1),
            ← halfInt_add_one M, ibpA_succ_succ p' q' hz0.ne' hα,
            ibpB_succ_succ p' q' hz0.ne' hα, pow_succ (-1 : ℝ) p']
        ring

/-- Exact prefactor `K(m1, m2) = ((1/2)_{m1} / m1!) * ((1/2)_{m2+1} / m2!)`. -/
noncomputable def Kconst (m1 m2 : ℕ) : ℝ :=
  (rising (1 / 2) m1 / (m1.factorial : ℝ)) * (rising (1 / 2) (m2 + 1) / (m2.factorial : ℝ))

theorem Kconst_pos (m1 m2 : ℕ) : 0 < Kconst m1 m2 := by
  unfold Kconst
  exact mul_pos
    (div_pos (rising_pos (by norm_num) m1) (by exact_mod_cast Nat.factorial_pos m1))
    (div_pos (rising_pos (by norm_num) (m2 + 1)) (by exact_mod_cast Nat.factorial_pos m2))

private theorem choose_fact_A (m1 m2 d : ℕ) (hd : d ≤ m1) :
    (Nat.choose m1 (m1 - d) : ℝ) * ((m1 + m2 - d).factorial : ℝ) * (d.factorial : ℝ)
      = (m1.factorial : ℝ) * (m2.factorial : ℝ) * (Nat.choose (m1 + m2 - d) m2 : ℝ) := by
  have h1 := Nat.choose_mul_factorial_mul_factorial (show m1 - d ≤ m1 by omega)
  have h2 := Nat.choose_mul_factorial_mul_factorial (show m2 ≤ m1 + m2 - d by omega)
  have hsub1 : m1 - (m1 - d) = d := by omega
  have hsub2 : m1 + m2 - d - m2 = m1 - d := by omega
  rw [hsub1] at h1
  rw [hsub2] at h2
  have hnat : Nat.choose m1 (m1 - d) * (m1 + m2 - d).factorial * d.factorial * (m1 - d).factorial
      = m1.factorial * m2.factorial * Nat.choose (m1 + m2 - d) m2 * (m1 - d).factorial := by
    calc Nat.choose m1 (m1 - d) * (m1 + m2 - d).factorial * d.factorial * (m1 - d).factorial
        = (Nat.choose m1 (m1 - d) * (m1 - d).factorial * d.factorial) * (m1 + m2 - d).factorial := by ring
      _ = m1.factorial * (Nat.choose (m1 + m2 - d) m2 * m2.factorial * (m1 - d).factorial) := by
          rw [h1, ← h2]
      _ = m1.factorial * m2.factorial * Nat.choose (m1 + m2 - d) m2 * (m1 - d).factorial := by ring
  exact_mod_cast Nat.eq_of_mul_eq_mul_right (Nat.factorial_pos (m1 - d)) hnat

private theorem choose_fact_B (m1 m2 k : ℕ) (hk : k ≤ m2) :
    (Nat.choose m2 k : ℝ) * ((m1 + k).factorial : ℝ) * ((m2 - k).factorial : ℝ)
      = (m1.factorial : ℝ) * (m2.factorial : ℝ) * (Nat.choose (m1 + k) m1 : ℝ) := by
  have h1 := Nat.choose_mul_factorial_mul_factorial hk
  have h2 := Nat.choose_mul_factorial_mul_factorial (show m1 ≤ m1 + k by omega)
  have hsub : m1 + k - m1 = k := by omega
  rw [hsub] at h2
  have hnat : Nat.choose m2 k * (m1 + k).factorial * (m2 - k).factorial * k.factorial
      = m1.factorial * m2.factorial * Nat.choose (m1 + k) m1 * k.factorial := by
    calc Nat.choose m2 k * (m1 + k).factorial * (m2 - k).factorial * k.factorial
        = (Nat.choose m2 k * k.factorial * (m2 - k).factorial) * (m1 + k).factorial := by ring
      _ = m2.factorial * (Nat.choose (m1 + k) m1 * m1.factorial * k.factorial) := by
          rw [h1, ← h2]
      _ = m1.factorial * m2.factorial * Nat.choose (m1 + k) m1 * k.factorial := by ring
  exact_mod_cast Nat.eq_of_mul_eq_mul_right (Nat.factorial_pos k) hnat

/-- Exact integral representation of the BGK remainder `δ = C0P1Int - √((a-1)/a) * Q1Int`. -/
theorem delta_eq_integral {a m1 m2 : ℕ} (ha : 2 ≤ a) (hm : m1 ≤ m2) :
    (C0P1Int a m1 m2 : ℝ) - Real.sqrt ((a - 1 : ℝ) / a) * (Q1Int a m1 m2 : ℝ)
      = (Cm2 m2 : ℝ) * Kconst m1 m2 / (a : ℝ) ^ (m1 + 1)
        * ∫ t in (0 : ℝ)..1,
            t ^ m2 * (1 - t) ^ m1 * (1 - t / (a : ℝ)) ^ (-(m1 : ℝ) - 1 / 2) := by
  have ha_pos : (0 : ℝ) < (a : ℝ) := by exact_mod_cast (by omega : 0 < a)
  have ha1_pos : (0 : ℝ) < (a : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (a : ℝ) := by exact_mod_cast ha
    linarith
  set z : ℝ := 1 / (a : ℝ)
  have hz0 : 0 < z := one_div_pos.mpr ha_pos
  have hz1 : z < 1 := by
    dsimp only [z]; rw [div_lt_one ha_pos]; exact_mod_cast (by omega : 1 < a)
  have hhalf_eq : halfInt (-(m1 : ℤ) - 1) = -(m1 : ℝ) - 1 / 2 := by
    unfold halfInt; push_cast; ring
  have hhalf_succ : halfInt (-(m1 : ℤ) - 1) + 1 = halfInt (-(m1 : ℤ)) := by
    rw [halfInt_add_one]; congr 1; omega
  have hibp := integral_ibp_closed hz0 hz1 (m1 + m2) m1 m2 rfl (-(m1 : ℤ) - 1)
  have hint_eq : (∫ t in (0 : ℝ)..1, t ^ m2 * (1 - t) ^ m1 * (1 - t / (a : ℝ)) ^ (-(m1 : ℝ) - 1 / 2))
      = ∫ t in (0 : ℝ)..1, t ^ m2 * (1 - t) ^ m1 * (1 - z * t) ^ halfInt (-(m1 : ℤ) - 1) := by
    congr 1; ext t; rw [hhalf_eq]; dsimp only [z]; rw [one_div_mul_eq_div]
  rw [hint_eq, hibp, mul_sub]
  -- Match A-term with C0P1Int:
  have hA_eq : ((Cm2 m2 : ℝ) * Kconst m1 m2 / (a : ℝ) ^ (m1 + 1)) * ibpA m1 m2 (halfInt (-(m1 : ℤ) - 1)) z
      = (C0P1Int a m1 m2 : ℝ) := by
    unfold C0P1Int tInt ibpA Kconst
    push_cast
    rw [Finset.mul_sum, Finset.mul_sum]
    rw [← Finset.sum_range_reflect]
    apply Finset.sum_congr rfl
    intro d hd
    have hd_le : d ≤ m1 := Nat.lt_succ_iff.mp (Finset.mem_range.mp hd)
    have hidx : m1 + 1 - 1 - d = m1 - d := by omega
    rw [hidx, hhalf_succ]
    have hm_idx : m2 + (m1 - d) + 1 = m1 + (m2 - d) + 1 := by omega
    have hm_idx2 : m2 + (m1 - d) = m1 + m2 - d := by omega
    rw [hm_idx, hm_idx2, rising_halfInt_split m1 (m2 - d),
        rising_half_mul_oddProd m2 d (by omega)]
    have hch := choose_fact_A m1 m2 d hd_le
    have hU := Ucoeff_eq_div_real (m2 + 1) d
    have hfac_d : (d.factorial : ℝ) = (2 : ℝ) ^ v2Fact d * (oddFact d : ℝ) := by
      exact_mod_cast (two_pow_v2Fact_mul_oddFact d).symm
    have hCm2 : (Cm2 m2 : ℝ) = (2 : ℝ) ^ ((m2 - d) + (v2Fact m2 - v2Fact d))
        * (2 : ℝ) ^ d * (2 : ℝ) ^ v2Fact d := by
      unfold Cm2; push_cast
      have hv := v2Fact_mono (show d ≤ m2 by omega)
      rw [← pow_add, ← pow_add]; congr 1; omega
    have hpow_z : z ^ (m1 + (m2 - d) + 1) = 1 / (a : ℝ) ^ (m1 + (m2 - d) + 1) := by
      dsimp only [z]; rw [one_div_pow]
    have hpow_a : (a : ℝ) ^ (m1 + (m2 - d) + 1)
        = (a : ℝ) ^ (m1 + 1) * (a : ℝ) ^ (m2 - m1) * (a : ℝ) ^ (m1 - d) := by
      rw [← pow_add, ← pow_add]; congr 1; omega
    have hsign : (-1 : ℝ) ^ (m1 - d) = (-1 : ℝ) ^ m1 * (-1 : ℝ) ^ d := by
      have : (-1 : ℝ) ^ d * (-1 : ℝ) ^ d = 1 := by rw [← mul_pow]; norm_num
      have h1 : (-1 : ℝ) ^ (m1 - d) * (-1 : ℝ) ^ d = (-1 : ℝ) ^ m1 := by
        rw [← pow_add, Nat.sub_add_cancel hd_le]
      linear_combination (-1 : ℝ) ^ d * h1 - (-1 : ℝ) ^ (m1 - d) * this
    have hr1 : rising (1 / 2) m1 ≠ 0 := (rising_pos (by norm_num) m1).ne'
    have hr2 : rising (1 / 2) (m2 - d + 1) ≠ 0 := (rising_pos (by norm_num) _).ne'
    have hf1 : (m1.factorial : ℝ) ≠ 0 := by exact_mod_cast (Nat.factorial_pos m1).ne'
    have hf2 : (m2.factorial : ℝ) ≠ 0 := by exact_mod_cast (Nat.factorial_pos m2).ne'
    have hfd : (d.factorial : ℝ) ≠ 0 := by exact_mod_cast (Nat.factorial_pos d).ne'
    have hof : (oddFact d : ℝ) ≠ 0 := by exact_mod_cast (oddFact_pos d).ne'
    have hpm1 : (-1 : ℝ) ^ m1 ≠ 0 := pow_ne_zero m1 (by norm_num)
    have hp2d : (2 : ℝ) ^ d ≠ 0 := pow_ne_zero d (by norm_num)
    have hp2v : (2 : ℝ) ^ v2Fact d ≠ 0 := pow_ne_zero _ (by norm_num)
    have hpa1 : (a : ℝ) ^ (m1 + 1) ≠ 0 := pow_ne_zero _ ha_pos.ne'
    rw [hpow_z, hpow_a, hsign, hU, hCm2]
    field_simp
    linear_combination
      (oddProd (m2 + 1) d : ℝ) * hch
      - ((oddProd (m2 + 1) d : ℝ)
        * (Nat.choose m1 (m1 - d) : ℝ) * ((m1 + m2 - d).factorial : ℝ)) * hfac_d
  -- Match B-term with √((a-1)/a) * Q1Int:
  have hB_eq : ((Cm2 m2 : ℝ) * Kconst m1 m2 / (a : ℝ) ^ (m1 + 1))
        * ((-1 : ℝ) ^ m1 * ibpB m1 m2 (halfInt (-(m1 : ℤ) - 1)) z)
      = Real.sqrt ((a - 1 : ℝ) / a) * (Q1Int a m1 m2 : ℝ) := by
    unfold Q1Int ibpB Kconst
    push_cast
    rw [Finset.mul_sum, Finset.mul_sum, Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro k hk
    have hk_le : k ≤ m2 := Nat.lt_succ_iff.mp (Finset.mem_range.mp hk)
    set j := m2 - k
    have hj_le : j ≤ m2 := by omega
    rw [hhalf_succ, rising_halfInt_split m1 k,
        show k = m2 - j by omega, rising_half_mul_oddProd m2 j hj_le]
    have hch := choose_fact_B m1 m2 k hk_le
    have hU := Ucoeff_eq_div_real (m2 + 1) j
    have hfac_j : (j.factorial : ℝ) = (2 : ℝ) ^ v2Fact j * (oddFact j : ℝ) := by
      exact_mod_cast (two_pow_v2Fact_mul_oddFact j).symm
    have hCm2 : (Cm2 m2 : ℝ) = (2 : ℝ) ^ (k + (v2Fact m2 - v2Fact j))
        * (2 : ℝ) ^ j * (2 : ℝ) ^ v2Fact j := by
      unfold Cm2; push_cast
      have hv := v2Fact_mono hj_le
      rw [← pow_add, ← pow_add]; congr 1; omega
    have h1mz : 1 - z = ((a : ℝ) - 1) / (a : ℝ) := by
      dsimp only [z]; field_simp
    have h1mz_pos : 0 < 1 - z := by rw [h1mz]; exact div_pos ha1_pos ha_pos
    have hrpow_k : (1 - z) ^ (halfInt (-(m1 : ℤ) - 1) + ((m1 : ℝ) + (k : ℝ) + 1))
        = Real.sqrt ((a - 1 : ℝ) / a) * (((a : ℝ) - 1) ^ k / (a : ℝ) ^ k) := by
      have hexp : halfInt (-(m1 : ℤ) - 1) + ((m1 : ℝ) + (k : ℝ) + 1) = (1 / 2 : ℝ) + (k : ℝ) := by
        rw [hhalf_eq]; push_cast; ring
      rw [hexp, Real.rpow_add h1mz_pos, Real.rpow_natCast, ← Real.sqrt_eq_rpow, h1mz, div_pow]
    have hpow_z : z ^ (m1 + k + 1) = 1 / (a : ℝ) ^ (m1 + k + 1) := by
      dsimp only [z]; rw [one_div_pow]
    have hpow_a : (a : ℝ) ^ (m1 + k + 1) = (a : ℝ) ^ (m1 + 1) * (a : ℝ) ^ k := by
      rw [← pow_add]; congr 1; omega
    have hr1 : rising (1 / 2) m1 ≠ 0 := (rising_pos (by norm_num) m1).ne'
    have hr2 : rising (1 / 2) (m2 - j + 1) ≠ 0 := (rising_pos (by norm_num) _).ne'
    have hf1 : (m1.factorial : ℝ) ≠ 0 := by exact_mod_cast (Nat.factorial_pos m1).ne'
    have hf2 : (m2.factorial : ℝ) ≠ 0 := by exact_mod_cast (Nat.factorial_pos m2).ne'
    have hfj : (j.factorial : ℝ) ≠ 0 := by exact_mod_cast (Nat.factorial_pos j).ne'
    have hof : (oddFact j : ℝ) ≠ 0 := by exact_mod_cast (oddFact_pos j).ne'
    have hpm1 : (-1 : ℝ) ^ m1 ≠ 0 := pow_ne_zero m1 (by norm_num)
    have hp2j : (2 : ℝ) ^ j ≠ 0 := pow_ne_zero j (by norm_num)
    have hp2v : (2 : ℝ) ^ v2Fact j ≠ 0 := pow_ne_zero _ (by norm_num)
    have hpa1 : (a : ℝ) ^ (m1 + 1) ≠ 0 := pow_ne_zero _ ha_pos.ne'
    have hpak : (a : ℝ) ^ k ≠ 0 := pow_ne_zero _ ha_pos.ne'
    rw [show m2 - j = k by omega] at hr2 ⊢
    rw [hrpow_k, hpow_z, hpow_a, hU, hCm2]
    have hch' : (Nat.choose m2 k : ℝ) * ((m1 + k).factorial : ℝ) * (j.factorial : ℝ)
        = (m1.factorial : ℝ) * (m2.factorial : ℝ) * (Nat.choose (m1 + k) m1 : ℝ) := hch
    have hkey : (Nat.choose m2 k : ℝ) * ((m1 + k).factorial : ℝ)
          * (2 : ℝ) ^ v2Fact j * (oddFact j : ℝ)
        = (m1.factorial : ℝ) * (m2.factorial : ℝ) * (Nat.choose (m1 + k) m1 : ℝ) := by
      linear_combination hch'
        - (Nat.choose m2 k : ℝ) * ((m1 + k).factorial : ℝ) * hfac_j
    linear_combination (norm := field_simp)
      (Real.sqrt (((a : ℝ) - 1) / (a : ℝ)) * (2 : ℝ) ^ (k + (v2Fact m2 - v2Fact j))
        * (oddProd (m2 + 1) j : ℝ) * ((a : ℝ) - 1) ^ k
        / ((m1.factorial : ℝ) * (m2.factorial : ℝ) * (oddFact j : ℝ))) * hkey
    ring
  rw [hA_eq, hB_eq]

/-! ## 5. Beta Integral Bound & One-Shot Bridge to `bgk1-jay.lean` -/

/-- Exact integer Beta integral via elementary FTC (zero `Gamma`/`Beta` imports). -/
theorem integral_beta_nat : ∀ p q : ℕ,
    ∫ t in (0 : ℝ)..1, t ^ q * (1 - t) ^ p
      = (p.factorial : ℝ) * (q.factorial : ℝ) / ((p + q + 1).factorial : ℝ)
  | 0, q => by
    have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt
      (a := (0 : ℝ)) (b := 1)
      (f := fun t => t ^ (q + 1) / (q + 1 : ℝ))
      (f' := fun t => t ^ q)
      (fun t _ => by
        have h := (hasDerivAt_pow (q + 1) t).div_const (q + 1 : ℝ)
        have hne : (q + 1 : ℝ) ≠ 0 := by positivity
        exact h.congr_deriv (by
          simp only [Nat.add_sub_cancel]
          push_cast
          exact mul_div_cancel_left₀ _ hne))
      ((continuous_pow q).continuousOn.intervalIntegrable)
    simp only [pow_zero, mul_one, hftc, one_pow, zero_pow (Nat.succ_ne_zero q), zero_div, sub_zero,
      Nat.zero_add, Nat.factorial_zero, Nat.cast_one, Nat.factorial_succ]
    push_cast
    have hq : (q.factorial : ℝ) ≠ 0 := by exact_mod_cast (Nat.factorial_pos q).ne'
    have hq1 : ((q : ℝ) + 1) ≠ 0 := by positivity
    field_simp
  | p + 1, q => by
    have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt
      (a := (0 : ℝ)) (b := 1)
      (f := fun t => t ^ (q + 1) * (1 - t) ^ (p + 1))
      (f' := fun t => (q + 1 : ℝ) * (t ^ q * (1 - t) ^ (p + 1))
          + (-(p + 1 : ℝ)) * (t ^ (q + 1) * (1 - t) ^ p))
      (fun t _ => by
        have hdq : HasDerivAt (fun x : ℝ => x ^ (q + 1)) ((q + 1 : ℝ) * t ^ q) t := by
          simpa using hasDerivAt_pow (q + 1) t
        have hdp : HasDerivAt (fun x : ℝ => (1 - x) ^ (p + 1)) (-(p + 1 : ℝ) * (1 - t) ^ p) t := by
          have hsub : HasDerivAt (fun x : ℝ => 1 - x) (-1) t := by
            simpa using (hasDerivAt_id t).const_sub (1 : ℝ)
          have hc := (hasDerivAt_pow (p + 1) (1 - t)).comp t hsub
          exact hc.congr_deriv (by push_cast; ring)
        exact (hdq.mul hdp).congr_deriv (by ring))
      (((continuous_const.mul ((continuous_pow q).mul ((continuous_const.sub continuous_id).pow (p + 1)))).add
        (continuous_const.mul ((continuous_pow (q + 1)).mul ((continuous_const.sub continuous_id).pow p)))).continuousOn.intervalIntegrable)
    have h1 : IntervalIntegrable (fun t : ℝ => (q + 1 : ℝ) * (t ^ q * (1 - t) ^ (p + 1)))
        MeasureTheory.volume 0 1 :=
      (continuous_const.mul ((continuous_pow q).mul ((continuous_const.sub continuous_id).pow (p + 1)))).continuousOn.intervalIntegrable
    have h2 : IntervalIntegrable (fun t : ℝ => (-(p + 1 : ℝ)) * (t ^ (q + 1) * (1 - t) ^ p))
        MeasureTheory.volume 0 1 :=
      (continuous_const.mul ((continuous_pow (q + 1)).mul ((continuous_const.sub continuous_id).pow p))).continuousOn.intervalIntegrable
    rw [intervalIntegral.integral_add h1 h2,
        intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul] at hftc
    simp only [sub_self, zero_pow (Nat.succ_ne_zero p), zero_pow (Nat.succ_ne_zero q),
      mul_zero, zero_mul, sub_zero] at hftc
    have hih := integral_beta_nat p (q + 1)
    rw [show p + (q + 1) + 1 = p + 1 + q + 1 by omega] at hih
    have hq1 : (q + 1 : ℝ) ≠ 0 := by positivity
    have hstep : ∫ t in (0 : ℝ)..1, t ^ q * (1 - t) ^ (p + 1)
        = ((p + 1 : ℝ) / (q + 1 : ℝ)) * ∫ t in (0 : ℝ)..1, t ^ (q + 1) * (1 - t) ^ p := by
      apply mul_left_cancel₀ hq1
      field_simp; linarith
    rw [hstep, hih, Nat.factorial_succ p, Nat.factorial_succ q]
    push_cast; field_simp

/-- Closed-form Beta upper bound on `|δ|` exported to `bgk3.lean` and `bgk4.lean`. -/
noncomputable def deltaBetaBound (a m1 m2 : ℕ) : ℝ :=
  (Cm2 m2 : ℝ) * Kconst m1 m2
    * ((m1.factorial : ℝ) * (m2.factorial : ℝ) / ((m1 + m2 + 1).factorial : ℝ))
    * ((a : ℝ) / ((a : ℝ) - 1)) ^ m1 * Real.sqrt ((a : ℝ) / ((a : ℝ) - 1))
    / (a : ℝ) ^ (m1 + 1)

theorem delta_abs_le_beta_bound {a m1 m2 : ℕ} (ha : 2 ≤ a) (hm : m1 ≤ m2) :
    |(C0P1Int a m1 m2 : ℝ) - Real.sqrt ((a - 1 : ℝ) / a) * (Q1Int a m1 m2 : ℝ)|
      ≤ deltaBetaBound a m1 m2 := by
  rw [delta_eq_integral ha hm]
  have ha_pos : (0 : ℝ) < (a : ℝ) := by exact_mod_cast (by omega : 0 < a)
  have ha1_pos : (0 : ℝ) < (a : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (a : ℝ) := by exact_mod_cast ha
    linarith
  have hz0 : (0 : ℝ) < 1 / (a : ℝ) := one_div_pos.mpr ha_pos
  have hz1 : (1 : ℝ) / (a : ℝ) < 1 := by
    rw [div_lt_one ha_pos]; exact_mod_cast (by omega : 1 < a)
  have hpref_pos : 0 < (Cm2 m2 : ℝ) * Kconst m1 m2 / (a : ℝ) ^ (m1 + 1) :=
    div_pos (mul_pos (by exact_mod_cast Cm2_pos m2) (Kconst_pos m1 m2)) (pow_pos ha_pos _)
  set M_bd : ℝ := ((a : ℝ) / ((a : ℝ) - 1)) ^ m1 * Real.sqrt ((a : ℝ) / ((a : ℝ) - 1))
  have hM_eq : (1 - 1 / (a : ℝ)) ^ (-(m1 : ℝ) - 1 / 2) = M_bd := by
    have hbase : 1 - 1 / (a : ℝ) = ((a : ℝ) - 1) / (a : ℝ) := by field_simp
    have hpos_b : 0 < ((a : ℝ) - 1) / (a : ℝ) := div_pos ha1_pos ha_pos
    rw [hbase, show -(m1 : ℝ) - 1 / 2 = -((m1 : ℝ) + 1 / 2) by ring,
        Real.rpow_neg hpos_b.le, Real.rpow_add hpos_b, Real.rpow_natCast, ← Real.sqrt_eq_rpow]
    have hinv : (((a : ℝ) - 1) / (a : ℝ))⁻¹ = (a : ℝ) / ((a : ℝ) - 1) := inv_div _ _
    rw [mul_inv, ← inv_pow, ← Real.sqrt_inv, hinv]
  have hint_nn : 0 ≤ ∫ t in (0 : ℝ)..1,
      t ^ m2 * (1 - t) ^ m1 * (1 - t / (a : ℝ)) ^ (-(m1 : ℝ) - 1 / 2) := by
    apply intervalIntegral.integral_nonneg (by norm_num : (0 : ℝ) ≤ 1)
    intro t ht
    have h1 : 0 ≤ t ^ m2 := pow_nonneg ht.1 m2
    have h2 : 0 ≤ (1 - t) ^ m1 := pow_nonneg (by linarith [ht.2]) m1
    have h3 : 0 ≤ (1 - t / (a : ℝ)) ^ (-(m1 : ℝ) - 1 / 2) := by
      apply Real.rpow_nonneg
      have : t / (a : ℝ) ≤ 1 / (a : ℝ) := div_le_div_of_nonneg_right ht.2 ha_pos.le
      linarith
    exact mul_nonneg (mul_nonneg h1 h2) h3
  have hint_le : (∫ t in (0 : ℝ)..1,
        t ^ m2 * (1 - t) ^ m1 * (1 - t / (a : ℝ)) ^ (-(m1 : ℝ) - 1 / 2))
      ≤ M_bd * ((m1.factorial : ℝ) * (m2.factorial : ℝ) / ((m1 + m2 + 1).factorial : ℝ)) := by
    rw [← integral_beta_nat m1 m2, ← intervalIntegral.integral_const_mul]
    apply intervalIntegral.integral_mono_on (by norm_num : (0 : ℝ) ≤ 1)
    · have hc := continuousOn_integrand hz0 hz1 m1 m2 (α := -(m1 : ℝ) - 1 / 2)
      have hc' : ContinuousOn (fun t : ℝ => t ^ m2 * (1 - t) ^ m1 * (1 - t / (a : ℝ)) ^ (-(m1 : ℝ) - 1 / 2))
          (Set.uIcc 0 1) := by
        refine hc.congr (fun t _ => ?_)
        show t ^ m2 * (1 - t) ^ m1 * (1 - t / (a : ℝ)) ^ (-(m1 : ℝ) - 1 / 2)
          = t ^ m2 * (1 - t) ^ m1 * (1 - 1 / (a : ℝ) * t) ^ (-(m1 : ℝ) - 1 / 2)
        rw [one_div_mul_eq_div]
      exact hc'.intervalIntegrable
    · exact (continuous_const.mul ((continuous_pow m2).mul ((continuous_const.sub continuous_id).pow m1))).continuousOn.intervalIntegrable
    · intro t ht
      have h1 : 0 ≤ t ^ m2 * (1 - t) ^ m1 :=
        mul_nonneg (pow_nonneg ht.1 m2) (pow_nonneg (by linarith [ht.2]) m1)
      have hsub_le : 1 - 1 / (a : ℝ) ≤ 1 - t / (a : ℝ) := by
        have : t / (a : ℝ) ≤ 1 / (a : ℝ) := div_le_div_of_nonneg_right ht.2 ha_pos.le
        linarith
      have hbase_pos : 0 < 1 - 1 / (a : ℝ) := by linarith
      have hrpow_le : (1 - t / (a : ℝ)) ^ (-(m1 : ℝ) - 1 / 2) ≤ M_bd := by
        rw [← hM_eq]
        exact Real.rpow_le_rpow_of_nonpos hbase_pos hsub_le
          (by have hnn : (0 : ℝ) ≤ (m1 : ℝ) := Nat.cast_nonneg m1; linarith)
      calc t ^ m2 * (1 - t) ^ m1 * (1 - t / (a : ℝ)) ^ (-(m1 : ℝ) - 1 / 2)
          ≤ t ^ m2 * (1 - t) ^ m1 * M_bd := mul_le_mul_of_nonneg_left hrpow_le h1
        _ = M_bd * (t ^ m2 * (1 - t) ^ m1) := by ring
  rw [abs_of_nonneg (mul_nonneg hpref_pos.le hint_nn)]
  unfold deltaBetaBound
  calc (Cm2 m2 : ℝ) * Kconst m1 m2 / (a : ℝ) ^ (m1 + 1)
        * ∫ t in (0 : ℝ)..1, t ^ m2 * (1 - t) ^ m1 * (1 - t / (a : ℝ)) ^ (-(m1 : ℝ) - 1 / 2)
      ≤ (Cm2 m2 : ℝ) * Kconst m1 m2 / (a : ℝ) ^ (m1 + 1)
        * (M_bd * ((m1.factorial : ℝ) * (m2.factorial : ℝ) / ((m1 + m2 + 1).factorial : ℝ))) :=
        mul_le_mul_of_nonneg_left hint_le hpref_pos.le
    _ = (Cm2 m2 : ℝ) * Kconst m1 m2
        * ((m1.factorial : ℝ) * (m2.factorial : ℝ) / ((m1 + m2 + 1).factorial : ℝ))
        * ((a : ℝ) / ((a : ℝ) - 1)) ^ m1 * Real.sqrt ((a : ℝ) / ((a : ℝ) - 1))
        / (a : ℝ) ^ (m1 + 1) := by dsimp only [M_bd]; ring

/-- One-shot bridge into `bgk1-jay.lean`: numeric `deltaBetaBound ≤ 1/6` and
    Pfaff `Q1` upper bound `< (1/2) * a^(2*m0)` immediately kill an H1 solution. -/
theorem bgk_contradiction_of_bounds {a b m0 : ℕ} (ha : 2 ≤ a) (hm0 : 2 ≤ m0)
    (hsol : repunit a (2 * m0 + 1) = repunit b 3)
    (hdelta_bd : deltaBetaBound a (m1Of m0) (m2Of m0) ≤ 1 / 6)
    (hQ_bd : (Cm2 (m2Of m0) : ℝ) * (a : ℝ) ^ (m2Of m0) * ((a : ℝ) / ((a : ℝ) - 1))
        * (Nat.choose (m1Of m0 + m2Of m0) (m1Of m0) : ℝ)
      < (1 / 2 : ℝ) * (a : ℝ) ^ (2 * m0)) :
    False := by
  set m1 := m1Of m0
  set m2 := m2Of m0
  have hm_diff : m2 - m1 = m0 := by dsimp only [m2, m2Of]; omega
  have hm_le : m1 ≤ m2 := by dsimp only [m2, m2Of]; omega
  have hlb := q1_lower_bound_of_four_dvd ha hsol (Q1Int a m1 m2) (C0P1Int a m1 m2)
    (odd_Q1Int a m1 m2)
    ⟨tInt a m1 m2, by unfold C0P1Int; rw [hm_diff], four_dvd_tInt a (by omega)⟩
    (le_trans (delta_abs_le_beta_bound ha hm_le) hdelta_bd)
  have hQpos : (0 : ℝ) < (Q1Int a m1 m2 : ℝ) := by exact_mod_cast pos_Q1Int ha m1 m2
  rw [abs_of_pos hQpos] at hlb
  have hub := Q1Int_upper_bound ha m1 m2
  linarith

#print axioms Cm2_le_half_four_pow
#print axioms odd_Q1Int
#print axioms four_dvd_tInt
#print axioms Q1Int_upper_bound
#print axioms delta_eq_integral
#print axioms delta_abs_le_beta_bound
#print axioms bgk_contradiction_of_bounds

end GoormaghtighBGK2
