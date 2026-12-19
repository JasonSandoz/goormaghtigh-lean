import Mathlib.Data.Real.Sqrt
import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Data.Nat.Factorial.Basic
import Mathlib.Algebra.BigOperators.Group.List.Basic
import Mathlib.Algebra.BigOperators.Intervals
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Push
import «bgk1-jay»
import bgk2

/-!
# BGK d = 2 Engine — Module D/E (Analytic Bounds & Step-17 Tail Reduction)

Zero `sorry`, zero `nlinarith`, zero `Real.log`/`Real.exp`, standard axioms only.

Proves:
  1. `Q_bound_all`: `hQ_bd` for ALL `a ≥ 40` and ALL `m0 ≥ 7` (no finite table).
  2. `deltaCoarse`, `deltaBetaBound_le_coarse`: `a ≥ 40` monotonicity + `Cm2 ≤ 4^m2 / 2`.
  3. `deltaCoarse_step_1_1` & `deltaCoarse_step_17`: exact 27-slot rational contraction
     `deltaCoarse (m1Of (m0 + 17)) (m2Of (m0 + 17)) ≤ deltaCoarse (m1Of m0) (m2Of m0)`
     for ALL `m0 ≥ 24`.
  4. `deltaCoarse_le_one_sixth_of_nat_check` & `delta_bound_of_table`: reduces
     `deltaBetaBound a (m1Of m0) (m2Of m0) ≤ 1/6` for ALL `a ≥ 40, m0 ≥ 7` to a
     34-integer pure `ℕ` check (`m0 ∈ [7, 40]`) discharged in `bgk4.lean`.
-/

namespace GoormaghtighBGK3

open GoormaghtighBGK
open GoormaghtighBGK2

/-! ## 1. Universal `Q1` upper bound (`a ≥ 40`, `m0 ≥ 7`, zero table) -/

private theorem choose_le_inv_pow {x : ℝ} (hx0 : 0 < x) (hx1 : x < 1) (p q : ℕ) :
    (Nat.choose (p + q) p : ℝ) ≤ (1 / x) ^ p * (1 / (1 - x)) ^ q := by
  have h1x : 0 < 1 - x := by linarith
  have hbin := add_pow x (1 - x) (p + q)
  have hsum_eq : (x + (1 - x)) ^ (p + q) = 1 := by ring_nf
  rw [hsum_eq] at hbin
  have hterm_le : x ^ p * (1 - x) ^ q * (Nat.choose (p + q) p : ℝ) ≤ 1 := by
    have hmem : p ∈ Finset.range (p + q + 1) := Finset.mem_range.mpr (by omega)
    have hsub := Finset.single_le_sum
      (f := fun m => x ^ m * (1 - x) ^ (p + q - m) * (Nat.choose (p + q) m : ℝ))
      (fun m _ => mul_nonneg (mul_nonneg (pow_nonneg hx0.le m) (pow_nonneg h1x.le _))
        (Nat.cast_nonneg _))
      hmem
    rw [Nat.add_sub_cancel_left] at hsub
    exact hsub.trans (le_of_eq hbin.symm)
  have hpos : 0 < x ^ p * (1 - x) ^ q := mul_pos (pow_pos hx0 p) (pow_pos h1x q)
  have hdiv := (le_div_iff₀' hpos).mpr (by linarith : (x ^ p * (1 - x) ^ q) * (Nat.choose (p + q) p : ℝ) ≤ 1)
  have hrhs : 1 / (x ^ p * (1 - x) ^ q) = (1 / x) ^ p * (1 / (1 - x)) ^ q := by
    rw [one_div_pow, one_div_pow]; ring
  rwa [hrhs] at hdiv

private theorem div_sub_one_antitone {a : ℕ} (ha : 40 ≤ a) :
    (a : ℝ) / ((a : ℝ) - 1) ≤ 40 / 39 := by
  have haR : (40 : ℝ) ≤ (a : ℝ) := by exact_mod_cast ha
  have ha1 : (0 : ℝ) < (a : ℝ) - 1 := by linarith
  rw [div_le_div_iff₀ ha1 (by norm_num : (0 : ℝ) < 39)]
  linarith

/-- Unconditional `Q1` upper bound for ALL `a ≥ 40` and ALL `m0 ≥ 7`. -/
theorem Q_bound_all {a m0 : ℕ} (ha : 40 ≤ a) (hm0 : 7 ≤ m0) :
    (Cm2 (m2Of m0) : ℝ) * (a : ℝ) ^ (m2Of m0) * ((a : ℝ) / ((a : ℝ) - 1))
        * (Nat.choose (m1Of m0 + m2Of m0) (m1Of m0) : ℝ)
      < (1 / 2 : ℝ) * (a : ℝ) ^ (2 * m0) := by
  set m1 := m1Of m0
  set m2 := m2Of m0
  have hm2_eq : m2 = m1 + m0 := rfl
  have h10m1 : 10 * m1 ≤ 3 * m0 := by dsimp only [m1, m1Of]; omega
  have hm1_lt : m1 < m0 := by omega
  have haR : (40 : ℝ) ≤ (a : ℝ) := by exact_mod_cast ha
  have ha_pos : (0 : ℝ) < (a : ℝ) := by linarith
  have hCm2 : 2 * (Cm2 m2 : ℝ) ≤ (4 : ℝ) ^ m2 := by
    exact_mod_cast Cm2_le_half_four_pow (by omega : 1 ≤ m2)
  have hchoose := choose_le_inv_pow (x := (3 / 16 : ℝ)) (by norm_num) (by norm_num) m1 m2
  have hinv1 : (1 / (3 / 16 : ℝ)) = 16 / 3 := by norm_num
  have hinv2 : (1 / (1 - (3 / 16 : ℝ))) = 16 / 13 := by norm_num
  rw [hinv1, hinv2] at hchoose
  -- Reduce to showing (40/39) * (8/65)^m0 * (40960/39)^m1 < 1.
  set b0 : ℝ := 8 / 65
  set b1 : ℝ := 40960 / 39
  have hratio_lt : (40 / 39 : ℝ) * b0 ^ m0 * b1 ^ m1 < 1 := by
    have hpow10 : ((40 / 39 : ℝ) * b0 ^ m0 * b1 ^ m1) ^ 10 < 1 ^ 10 := by
      have hrew : ((40 / 39 : ℝ) * b0 ^ m0 * b1 ^ m1) ^ 10
          = (40 / 39 : ℝ) ^ 10 * (b0 ^ 10) ^ m0 * b1 ^ (10 * m1) := by
        rw [mul_pow, mul_pow, ← pow_mul, ← pow_mul, mul_comm m0 10, pow_mul, mul_comm m1 10]
      rw [hrew, one_pow]
      have hb1_le : b1 ^ (10 * m1) ≤ (b1 ^ 3) ^ m0 := by
        rw [← pow_mul]
        exact pow_le_pow_right₀ (by dsimp only [b1]; norm_num) h10m1
      have hrho_eq : (b0 ^ 10) ^ m0 * (b1 ^ 3) ^ m0 = (b0 ^ 10 * b1 ^ 3) ^ m0 := by
        rw [← mul_pow]
      have hrho_lt1 : b0 ^ 10 * b1 ^ 3 ≤ 1 := by dsimp only [b0, b1]; norm_num
      have hrho_nn : 0 ≤ b0 ^ 10 * b1 ^ 3 := by dsimp only [b0, b1]; positivity
      have hpow_mono : (b0 ^ 10 * b1 ^ 3) ^ m0 ≤ (b0 ^ 10 * b1 ^ 3) ^ 4 :=
        pow_le_pow_of_le_one hrho_nn hrho_lt1 (by omega : 4 ≤ m0)
      have hnum : (40 / 39 : ℝ) ^ 10 * (b0 ^ 10 * b1 ^ 3) ^ 4 < 1 := by
        dsimp only [b0, b1]; norm_num
      have hstep1 : (40 / 39 : ℝ) ^ 10 * (b0 ^ 10) ^ m0 * b1 ^ (10 * m1)
          ≤ (40 / 39 : ℝ) ^ 10 * ((b0 ^ 10) ^ m0 * (b1 ^ 3) ^ m0) := by
        have hnn : 0 ≤ (40 / 39 : ℝ) ^ 10 * (b0 ^ 10) ^ m0 := by dsimp only [b0]; positivity
        rw [mul_assoc]
        exact mul_le_mul_of_nonneg_left
          (mul_le_mul_of_nonneg_left hb1_le (by dsimp only [b0]; positivity))
          (by positivity)
      rw [hrho_eq] at hstep1
      have hstep2 : (40 / 39 : ℝ) ^ 10 * (b0 ^ 10 * b1 ^ 3) ^ m0
          ≤ (40 / 39 : ℝ) ^ 10 * (b0 ^ 10 * b1 ^ 3) ^ 4 :=
        mul_le_mul_of_nonneg_left hpow_mono (by positivity)
      linarith
    have hnn : 0 ≤ (40 / 39 : ℝ) * b0 ^ m0 * b1 ^ m1 := by dsimp only [b0, b1]; positivity
    by_contra hge
    push Not at hge
    have h1 : (1 : ℝ) ^ 10 ≤ ((40 / 39 : ℝ) * b0 ^ m0 * b1 ^ m1) ^ 10 :=
      pow_le_pow_left₀ (by norm_num) hge 10
    linarith
  have h40_le_a : (40 : ℝ) ^ (m0 - m1) ≤ (a : ℝ) ^ (m0 - m1) :=
    pow_le_pow_left₀ (by norm_num) haR _
  have hprod_lt : 2 * (Cm2 m2 : ℝ) * ((a : ℝ) / ((a : ℝ) - 1)) * (Nat.choose (m1 + m2) m1 : ℝ)
      < (a : ℝ) ^ (m0 - m1) := by
    have h1 : 2 * (Cm2 m2 : ℝ) * ((a : ℝ) / ((a : ℝ) - 1)) * (Nat.choose (m1 + m2) m1 : ℝ)
        ≤ (4 : ℝ) ^ m2 * (40 / 39 : ℝ) * ((16 / 3 : ℝ) ^ m1 * (16 / 13 : ℝ) ^ m2) := by
      have ha_frac := div_sub_one_antitone ha
      have h1a : 2 * (Cm2 m2 : ℝ) * ((a : ℝ) / ((a : ℝ) - 1)) ≤ (4 : ℝ) ^ m2 * (40 / 39 : ℝ) :=
        mul_le_mul hCm2 ha_frac (div_nonneg (Nat.cast_nonneg a) (by linarith)) (by positivity)
      exact mul_le_mul h1a hchoose (Nat.cast_nonneg _) (by positivity)
    have h2 : (4 : ℝ) ^ m2 * (40 / 39 : ℝ) * ((16 / 3 : ℝ) ^ m1 * (16 / 13 : ℝ) ^ m2)
        = (40 : ℝ) ^ (m0 - m1) * ((40 / 39 : ℝ) * b0 ^ m0 * b1 ^ m1) := by
      rw [hm2_eq, pow_add (4 : ℝ), pow_add (16 / 13 : ℝ)]
      have h40_split : (40 : ℝ) ^ m0 = (40 : ℝ) ^ (m0 - m1) * (40 : ℝ) ^ m1 := by
        rw [← pow_add, Nat.sub_add_cancel (by omega)]
      have hne40 : (40 : ℝ) ^ m1 ≠ 0 := pow_ne_zero m1 (by norm_num)
      have hb0_pow : b0 ^ m0 = (4 : ℝ) ^ m0 * (16 / 13 : ℝ) ^ m0 / (40 : ℝ) ^ m0 := by
        dsimp only [b0]; rw [← mul_pow, ← div_pow]; congr 1; norm_num
      have hb1_pow : b1 ^ m1 = (4 : ℝ) ^ m1 * (16 / 3 : ℝ) ^ m1 * (16 / 13 : ℝ) ^ m1 * (40 : ℝ) ^ m1 := by
        dsimp only [b1]; rw [← mul_pow, ← mul_pow, ← mul_pow]; congr 1; norm_num
      rw [hb0_pow, hb1_pow, h40_split]
      field_simp
    have h3 : (40 : ℝ) ^ (m0 - m1) * ((40 / 39 : ℝ) * b0 ^ m0 * b1 ^ m1)
        < (40 : ℝ) ^ (m0 - m1) * 1 :=
      mul_lt_mul_of_pos_left hratio_lt (by positivity)
    linarith
  have ha_pow_eq : (a : ℝ) ^ (2 * m0) = (a : ℝ) ^ m2 * (a : ℝ) ^ (m0 - m1) := by
    rw [← pow_add]; congr 1; omega
  have hmul := mul_lt_mul_of_pos_left hprod_lt (pow_pos ha_pos m2)
  rw [← ha_pow_eq] at hmul
  linarith

/-! ## 2. Coarse `δ` upper bound, `a ≥ 40` monotonicity, and step-(1,1) contraction -/

/-- Coarse `δ` upper bound at `a = 40` (replaces `Cm2 m2` by `4^m2 / 2`). -/
noncomputable def deltaCoarse (m1 m2 : ℕ) : ℝ :=
  (1 / 2 : ℝ) * (4 : ℝ) ^ m2
    * rising (1 / 2) m1 * rising (1 / 2) (m2 + 1)
    / ((m1 + m2 + 1).factorial : ℝ)
    * (40 / 39 : ℝ) ^ m1 * Real.sqrt (40 / 39)
    / (40 : ℝ) ^ (m1 + 1)

theorem deltaCoarse_pos (m1 m2 : ℕ) : 0 < deltaCoarse m1 m2 := by
  unfold deltaCoarse
  have h1 : 0 < rising (1 / 2) m1 := rising_pos (by norm_num) m1
  have h2 : 0 < rising (1 / 2) (m2 + 1) := rising_pos (by norm_num) (m2 + 1)
  have h3 : (0 : ℝ) < ((m1 + m2 + 1).factorial : ℝ) := by exact_mod_cast Nat.factorial_pos _
  positivity

theorem deltaBetaBound_le_coarse {a m1 m2 : ℕ} (ha : 40 ≤ a) (hm2 : 1 ≤ m2) :
    deltaBetaBound a m1 m2 ≤ deltaCoarse m1 m2 := by
  unfold deltaBetaBound deltaCoarse Kconst
  have haR : (40 : ℝ) ≤ (a : ℝ) := by exact_mod_cast ha
  have ha_pos : (0 : ℝ) < (a : ℝ) := by linarith
  have ha1_pos : (0 : ℝ) < (a : ℝ) - 1 := by linarith
  have hfrac : (a : ℝ) / ((a : ℝ) - 1) ≤ 40 / 39 := div_sub_one_antitone ha
  have hpow_frac : ((a : ℝ) / ((a : ℝ) - 1)) ^ m1 ≤ (40 / 39 : ℝ) ^ m1 :=
    pow_le_pow_left₀ (div_pos ha_pos ha1_pos).le hfrac m1
  have hsqrt_frac : Real.sqrt ((a : ℝ) / ((a : ℝ) - 1)) ≤ Real.sqrt (40 / 39) :=
    Real.sqrt_le_sqrt hfrac
  have hinv_a : 1 / (a : ℝ) ^ (m1 + 1) ≤ 1 / (40 : ℝ) ^ (m1 + 1) :=
    one_div_le_one_div_of_le (by positivity) (pow_le_pow_left₀ (by norm_num) haR (m1 + 1))
  have hCm2 : (Cm2 m2 : ℝ) ≤ (1 / 2 : ℝ) * (4 : ℝ) ^ m2 := by
    have h : 2 * (Cm2 m2 : ℝ) ≤ (4 : ℝ) ^ m2 := by exact_mod_cast Cm2_le_half_four_pow hm2
    linarith
  have hcancel : (rising (1 / 2) m1 / (m1.factorial : ℝ)
        * (rising (1 / 2) (m2 + 1) / (m2.factorial : ℝ)))
        * ((m1.factorial : ℝ) * (m2.factorial : ℝ) / ((m1 + m2 + 1).factorial : ℝ))
      = rising (1 / 2) m1 * rising (1 / 2) (m2 + 1) / ((m1 + m2 + 1).factorial : ℝ) := by
    have hf1 : (m1.factorial : ℝ) ≠ 0 := by exact_mod_cast (Nat.factorial_pos m1).ne'
    have hf2 : (m2.factorial : ℝ) ≠ 0 := by exact_mod_cast (Nat.factorial_pos m2).ne'
    field_simp
  rw [mul_assoc (Cm2 m2 : ℝ), hcancel]
  have hC_nn : 0 ≤ rising (1 / 2) m1 * rising (1 / 2) (m2 + 1) / ((m1 + m2 + 1).factorial : ℝ) :=
    div_nonneg (mul_nonneg (rising_pos (by norm_num) _).le (rising_pos (by norm_num) _).le)
      (Nat.cast_nonneg _)
  have h1 : (Cm2 m2 : ℝ) * (rising (1 / 2) m1 * rising (1 / 2) (m2 + 1) / ((m1 + m2 + 1).factorial : ℝ))
      ≤ ((1 / 2 : ℝ) * (4 : ℝ) ^ m2) * (rising (1 / 2) m1 * rising (1 / 2) (m2 + 1) / ((m1 + m2 + 1).factorial : ℝ)) :=
    mul_le_mul_of_nonneg_right hCm2 hC_nn
  have h2 : ((a : ℝ) / ((a : ℝ) - 1)) ^ m1 * Real.sqrt ((a : ℝ) / ((a : ℝ) - 1))
      ≤ (40 / 39 : ℝ) ^ m1 * Real.sqrt (40 / 39) :=
    mul_le_mul hpow_frac hsqrt_frac (Real.sqrt_nonneg _) (by positivity)
  have h3 : (Cm2 m2 : ℝ) * (rising (1 / 2) m1 * rising (1 / 2) (m2 + 1) / ((m1 + m2 + 1).factorial : ℝ))
        * (((a : ℝ) / ((a : ℝ) - 1)) ^ m1 * Real.sqrt ((a : ℝ) / ((a : ℝ) - 1)))
      ≤ ((1 / 2 : ℝ) * (4 : ℝ) ^ m2) * (rising (1 / 2) m1 * rising (1 / 2) (m2 + 1) / ((m1 + m2 + 1).factorial : ℝ))
        * ((40 / 39 : ℝ) ^ m1 * Real.sqrt (40 / 39)) :=
    mul_le_mul h1 h2 (by positivity) (by positivity)
  have h4 := mul_le_mul h3 hinv_a (by positivity) (by positivity)
  have hlhs : (Cm2 m2 : ℝ) * (rising (1 / 2) m1 * rising (1 / 2) (m2 + 1) / ((m1 + m2 + 1).factorial : ℝ))
        * (((a : ℝ) / ((a : ℝ) - 1)) ^ m1 * Real.sqrt ((a : ℝ) / ((a : ℝ) - 1)))
        * (1 / (a : ℝ) ^ (m1 + 1))
      = (Cm2 m2 : ℝ) * (rising (1 / 2) m1 * rising (1 / 2) (m2 + 1) / ((m1 + m2 + 1).factorial : ℝ))
        * ((a : ℝ) / ((a : ℝ) - 1)) ^ m1 * Real.sqrt ((a : ℝ) / ((a : ℝ) - 1))
        / (a : ℝ) ^ (m1 + 1) := by ring
  have hrhs : ((1 / 2 : ℝ) * (4 : ℝ) ^ m2) * (rising (1 / 2) m1 * rising (1 / 2) (m2 + 1) / ((m1 + m2 + 1).factorial : ℝ))
        * ((40 / 39 : ℝ) ^ m1 * Real.sqrt (40 / 39)) * (1 / (40 : ℝ) ^ (m1 + 1))
      = (1 / 2 : ℝ) * (4 : ℝ) ^ m2 * rising (1 / 2) m1 * rising (1 / 2) (m2 + 1)
        / ((m1 + m2 + 1).factorial : ℝ) * (40 / 39 : ℝ) ^ m1 * Real.sqrt (40 / 39)
        / (40 : ℝ) ^ (m1 + 1) := by ring
  linarith

/-- Unconditional step-(1,1) contraction: `deltaCoarse (m1 + 1) (m2 + 1) ≤ deltaCoarse m1 m2`. -/
theorem deltaCoarse_step_1_1 (m1 m2 : ℕ) :
    deltaCoarse (m1 + 1) (m2 + 1) ≤ deltaCoarse m1 m2 := by
  have hratio : deltaCoarse (m1 + 1) (m2 + 1)
      = deltaCoarse m1 m2
        * ((4 / 39 : ℝ) * (((1 / 2 : ℝ) + (m1 : ℝ)) / ((m1 + m2 + 2 : ℕ) : ℝ))
          * (((1 / 2 : ℝ) + ((m2 + 1 : ℕ) : ℝ)) / ((m1 + m2 + 3 : ℕ) : ℝ))) := by
    unfold deltaCoarse
    have hr1 : rising (1 / 2) (m1 + 1)
        = rising (1 / 2) m1 * ((1 / 2 : ℝ) + (m1 : ℝ)) := rfl
    have hr2 : rising (1 / 2) ((m2 + 1) + 1)
        = rising (1 / 2) (m2 + 1) * ((1 / 2 : ℝ) + ((m2 + 1 : ℕ) : ℝ)) := rfl
    rw [show (m1 + 1) + (m2 + 1) + 1 = ((m1 + m2 + 1) + 1) + 1 by omega,
        Nat.factorial_succ, Nat.factorial_succ,
        pow_succ (4 : ℝ), pow_succ (40 / 39 : ℝ), pow_succ (40 : ℝ) (m1 + 1),
        hr1, hr2]
    have hf : ((m1 + m2 + 1).factorial : ℝ) ≠ 0 := by exact_mod_cast (Nat.factorial_pos _).ne'
    have h2 : ((m1 + m2 + 2 : ℕ) : ℝ) ≠ 0 := by positivity
    have h3 : ((m1 + m2 + 3 : ℕ) : ℝ) ≠ 0 := by positivity
    have h40 : (40 : ℝ) ^ (m1 + 1) ≠ 0 := pow_ne_zero _ (by norm_num)
    push_cast; field_simp; ring
  rw [hratio]
  have hf1 : ((1 / 2 : ℝ) + (m1 : ℝ)) / ((m1 + m2 + 2 : ℕ) : ℝ) ≤ 1 := by
    rw [div_le_one (by positivity)]; push_cast; linarith
  have hf2 : ((1 / 2 : ℝ) + ((m2 + 1 : ℕ) : ℝ)) / ((m1 + m2 + 3 : ℕ) : ℝ) ≤ 1 := by
    rw [div_le_one (by positivity)]; push_cast; linarith
  have hprod_le : (4 / 39 : ℝ) * (((1 / 2 : ℝ) + (m1 : ℝ)) / ((m1 + m2 + 2 : ℕ) : ℝ))
      * (((1 / 2 : ℝ) + ((m2 + 1 : ℕ) : ℝ)) / ((m1 + m2 + 3 : ℕ) : ℝ)) ≤ 1 := by
    have h1 : (4 / 39 : ℝ) * (((1 / 2 : ℝ) + (m1 : ℝ)) / ((m1 + m2 + 2 : ℕ) : ℝ)) ≤ 4 / 39 := by
      simpa only [mul_one] using mul_le_mul_of_nonneg_left hf1 (by norm_num : (0 : ℝ) ≤ 4 / 39)
    have h2 : (4 / 39 : ℝ) * (((1 / 2 : ℝ) + (m1 : ℝ)) / ((m1 + m2 + 2 : ℕ) : ℝ))
        * (((1 / 2 : ℝ) + ((m2 + 1 : ℕ) : ℝ)) / ((m1 + m2 + 3 : ℕ) : ℝ)) ≤ 4 / 39 := by
      simpa only [mul_one] using mul_le_mul h1 hf2 (by positivity) (by norm_num)
    linarith
  simpa only [mul_one] using mul_le_mul_of_nonneg_left hprod_le (deltaCoarse_pos m1 m2).le

/-! ## 3. Exact 27-slot step-17 contraction (`m0 ≥ 24`) -/

private theorem rising_add (α : ℝ) (n : ℕ) :
    ∀ k : ℕ, rising α (n + k) = rising α n * ∏ i ∈ Finset.range k, (α + (n : ℝ) + (i : ℝ))
  | 0 => by simp
  | k + 1 => by
    rw [← Nat.add_assoc, rising, rising_add α n k, Finset.prod_range_succ]
    push_cast; ring

private theorem factorial_add (n : ℕ) :
    ∀ k : ℕ, ((n + k).factorial : ℝ)
      = (n.factorial : ℝ) * ∏ i ∈ Finset.range k, ((n : ℝ) + 1 + (i : ℝ))
  | 0 => by simp
  | k + 1 => by
    rw [← Nat.add_assoc, Nat.factorial_succ, Finset.prod_range_succ]
    push_cast
    rw [factorial_add n k]
    ring

private theorem list_prod_le_const_mul {l : List (ℕ × ℕ)} {f g : ℕ → ℝ} {c : ℝ}
    (hc : 0 ≤ c) (h : ∀ p ∈ l, 0 ≤ f p.1 ∧ f p.1 ≤ c * g p.2) :
    (l.map (fun p => f p.1)).prod ≤ c ^ l.length * (l.map (fun p => g p.2)).prod := by
  induction l with
  | nil => simp
  | cons p t ih =>
    have hp := h p (by simp)
    have ht := ih (fun q hq => h q (by simp [hq]))
    have hnn : 0 ≤ (t.map (fun q => f q.1)).prod := by
      apply List.prod_nonneg
      intro x hx
      rw [List.mem_map] at hx
      obtain ⟨q, hq, rfl⟩ := hx
      exact (h q (by simp [hq])).1
    simp only [List.map_cons, List.prod_cons, List.length_cons]
    rw [pow_succ']
    calc f p.1 * (t.map (fun q => f q.1)).prod
        ≤ (c * g p.2) * (c ^ t.length * (t.map (fun q => g q.2)).prod) :=
          mul_le_mul hp.2 ht hnn (le_trans hp.1 hp.2)
      _ = c * c ^ t.length * (g p.2 * (t.map (fun q => g q.2)).prod) := by ring

private def pairsA : List (ℕ × ℕ) := [(0, 4), (1, 9), (2, 15), (3, 20), (4, 25)]

private def pairsB : List (ℕ × ℕ) :=
  [(0, 0), (1, 1), (2, 2), (3, 3), (4, 5), (5, 6), (6, 7), (7, 8),
   (8, 10), (9, 11), (10, 12), (11, 13), (12, 14), (13, 16), (14, 17),
   (15, 18), (16, 19), (17, 21), (18, 22), (19, 23), (20, 24), (21, 26)]

private theorem pairsA_bound : ∀ p ∈ pairsA, 318 * p.1 + 41 ≤ 59 * p.2 := by decide
private theorem pairsB_bound : ∀ p ∈ pairsB, 318 * p.1 ≤ 259 * p.2 + 190 := by decide

private theorem prod_range_5_eq (f : ℕ → ℝ) :
    ∏ i ∈ Finset.range 5, f i = (pairsA.map (fun p => f p.1)).prod := by
  simp only [pairsA, Finset.prod_range_succ, Finset.prod_range_zero, List.map_cons, List.map_nil,
    List.prod_cons, List.prod_nil]
  ring

private theorem prod_range_22_eq (f : ℕ → ℝ) :
    ∏ j ∈ Finset.range 22, f j = (pairsB.map (fun p => f p.1)).prod := by
  simp only [pairsB, Finset.prod_range_succ, Finset.prod_range_zero, List.map_cons, List.map_nil,
    List.prod_cons, List.prod_nil]
  ring

private theorem prod_range_27_split (g : ℕ → ℝ) :
    (pairsA.map (fun p => g p.2)).prod * (pairsB.map (fun p => g p.2)).prod
      = ∏ k ∈ Finset.range 27, g k := by
  simp only [pairsA, pairsB, Finset.prod_range_succ, Finset.prod_range_zero, List.map_cons,
    List.map_nil, List.prod_cons, List.prod_nil]
  ring

/-- 27-slot rational contraction: `deltaCoarse (m1 + 5) (m2 + 22) ≤ deltaCoarse m1 m2` for `m0 ≥ 24`. -/
theorem deltaCoarse_step_17 {m0 : ℕ} (hm0 : 24 ≤ m0) :
    deltaCoarse (m1Of m0 + 5) (m2Of m0 + 22) ≤ deltaCoarse (m1Of m0) (m2Of m0) := by
  set m1 := m1Of m0
  set m2 := m2Of m0
  have hm2_eq : m2 = m1 + m0 := rfl
  have hm1_le : 200 * m1 ≤ 59 * m0 := by dsimp only [m1, m1Of]; omega
  have hm1_ge : 59 * m0 ≤ 200 * m1 + 199 := by dsimp only [m1, m1Of]; omega
  have hN_ge : 39 ≤ m1 + m2 + 2 := by dsimp only [m1, m2, m1Of, m2Of]; omega
  set fA : ℕ → ℝ := fun i => (1 / 2 : ℝ) + (m1 : ℝ) + (i : ℝ)
  set fB : ℕ → ℝ := fun j => (1 / 2 : ℝ) + ((m2 + 1 : ℕ) : ℝ) + (j : ℝ)
  set gD : ℕ → ℝ := fun k => ((m1 + m2 + 1 : ℕ) : ℝ) + 1 + (k : ℝ)
  have hA := list_prod_le_const_mul (l := pairsA) (f := fA) (g := gD) (c := (59 / 318 : ℝ))
    (by norm_num) (fun p hp => by
      have hslot : (318 * (p.1 : ℝ) + 41) ≤ 59 * (p.2 : ℝ) := by
        exact_mod_cast pairsA_bound p hp
      have hm1R : 200 * (m1 : ℝ) ≤ 59 * (m0 : ℝ) := by exact_mod_cast hm1_le
      have hm2R : (m2 : ℝ) = (m1 : ℝ) + (m0 : ℝ) := by exact_mod_cast hm2_eq
      refine ⟨by dsimp only [fA]; positivity, ?_⟩
      dsimp only [fA, gD]; push_cast; linarith)
  have hB := list_prod_le_const_mul (l := pairsB) (f := fB) (g := gD) (c := (268 / 318 : ℝ))
    (by norm_num) (fun p hp => by
      have hslot : 318 * (p.1 : ℝ) ≤ 259 * (p.2 : ℝ) + 190 := by
        exact_mod_cast pairsB_bound p hp
      have hm1R : 59 * (m0 : ℝ) ≤ 200 * (m1 : ℝ) + 199 := by exact_mod_cast hm1_ge
      have hm2R : (m2 : ℝ) = (m1 : ℝ) + (m0 : ℝ) := by exact_mod_cast hm2_eq
      have hNR : (39 : ℝ) ≤ (m1 : ℝ) + (m2 : ℝ) + 2 := by exact_mod_cast hN_ge
      refine ⟨by dsimp only [fB]; positivity, ?_⟩
      dsimp only [fB, gD]; push_cast; linarith)
  have hA_nn : 0 ≤ (pairsA.map (fun p => fA p.1)).prod := by
    rw [← prod_range_5_eq]; exact Finset.prod_nonneg (fun i _ => by dsimp only [fA]; positivity)
  have hB_nn : 0 ≤ (pairsB.map (fun p => fB p.1)).prod := by
    rw [← prod_range_22_eq]; exact Finset.prod_nonneg (fun j _ => by dsimp only [fB]; positivity)
  have hprod_le : (∏ i ∈ Finset.range 5, fA i) * (∏ j ∈ Finset.range 22, fB j)
      ≤ (59 / 318 : ℝ) ^ 5 * (268 / 318 : ℝ) ^ 22 * (∏ k ∈ Finset.range 27, gD k) := by
    rw [prod_range_5_eq, prod_range_22_eq, ← prod_range_27_split]
    have hmul := mul_le_mul hA hB hB_nn (le_trans hA_nn hA)
    have hlenA : pairsA.length = 5 := rfl
    have hlenB : pairsB.length = 22 := rfl
    rw [hlenA, hlenB] at hmul
    linarith
  have hconst_le : ((4 : ℝ) ^ 22 / (39 : ℝ) ^ 5) * ((59 / 318 : ℝ) ^ 5 * (268 / 318 : ℝ) ^ 22) ≤ 1 := by
    norm_num
  have hD_pos : 0 < ∏ k ∈ Finset.range 27, gD k :=
    Finset.prod_pos (fun k _ => by dsimp only [gD]; positivity)
  have hratio_eq : deltaCoarse (m1 + 5) (m2 + 22)
      = deltaCoarse m1 m2
        * (((4 : ℝ) ^ 22 / (39 : ℝ) ^ 5)
          * ((∏ i ∈ Finset.range 5, fA i) * (∏ j ∈ Finset.range 22, fB j)
            / (∏ k ∈ Finset.range 27, gD k))) := by
    unfold deltaCoarse
    rw [show (m1 + 5) + (m2 + 22) + 1 = (m1 + m2 + 1) + 27 by omega,
        show (m2 + 22) + 1 = (m2 + 1) + 22 by omega,
        show (m1 + 5) + 1 = (m1 + 1) + 5 by omega,
        rising_add (1 / 2) m1 5, rising_add (1 / 2) (m2 + 1) 22,
        factorial_add (m1 + m2 + 1) 27,
        pow_add (4 : ℝ) m2 22, pow_add (40 / 39 : ℝ) m1 5, pow_add (40 : ℝ) (m1 + 1) 5]
    have hf : ((m1 + m2 + 1).factorial : ℝ) ≠ 0 := by exact_mod_cast (Nat.factorial_pos _).ne'
    have hD_ne : (∏ k ∈ Finset.range 27, gD k) ≠ 0 := hD_pos.ne'
    have h40 : (40 : ℝ) ^ (m1 + 1) ≠ 0 := pow_ne_zero _ (by norm_num)
    dsimp only [fA, fB, gD]
    field_simp <;> ring
  rw [hratio_eq]
  have hdiv_le : (∏ i ∈ Finset.range 5, fA i) * (∏ j ∈ Finset.range 22, fB j)
      / (∏ k ∈ Finset.range 27, gD k)
      ≤ (59 / 318 : ℝ) ^ 5 * (268 / 318 : ℝ) ^ 22 :=
    (div_le_iff₀ hD_pos).mpr hprod_le
  have hfac_le : ((4 : ℝ) ^ 22 / (39 : ℝ) ^ 5)
      * ((∏ i ∈ Finset.range 5, fA i) * (∏ j ∈ Finset.range 22, fB j)
        / (∏ k ∈ Finset.range 27, gD k)) ≤ 1 :=
    le_trans (mul_le_mul_of_nonneg_left hdiv_le (by positivity)) hconst_le
  simpa only [mul_one] using mul_le_mul_of_nonneg_left hfac_le (deltaCoarse_pos m1 m2).le

/-- Combined `m0 ↦ m0 + 17` contraction for ALL `m0 ≥ 24`. -/
theorem deltaCoarse_step_m0_17 {m0 : ℕ} (hm0 : 24 ≤ m0) :
    deltaCoarse (m1Of (m0 + 17)) (m2Of (m0 + 17)) ≤ deltaCoarse (m1Of m0) (m2Of m0) := by
  have hcases : m1Of (m0 + 17) = m1Of m0 + 5 ∨ m1Of (m0 + 17) = m1Of m0 + 6 := by
    unfold m1Of; omega
  rcases hcases with h5 | h6
  · have hm2 : m2Of (m0 + 17) = m2Of m0 + 22 := by unfold m2Of; omega
    rw [h5, hm2]
    exact deltaCoarse_step_17 hm0
  · have hm2 : m2Of (m0 + 17) = (m2Of m0 + 22) + 1 := by unfold m2Of; omega
    rw [h6, hm2, show m1Of m0 + 6 = (m1Of m0 + 5) + 1 by omega]
    exact le_trans (deltaCoarse_step_1_1 _ _) (deltaCoarse_step_17 hm0)

/-! ## 4. Exact `ℕ` check reduction for `m0 ∈ [7, 40]` & tail induction -/

/-- Odd double factorial `(2n - 1)!!` in `ℕ`. -/
def oddDoubleFact : ℕ → ℕ
  | 0 => 1
  | n + 1 => oddDoubleFact n * (2 * n + 1)

theorem rising_half_eq_oddDoubleFact :
    ∀ n : ℕ, rising (1 / 2) n = (oddDoubleFact n : ℝ) / (2 : ℝ) ^ n
  | 0 => by simp [rising, oddDoubleFact]
  | n + 1 => by
    rw [rising, oddDoubleFact, rising_half_eq_oddDoubleFact n, pow_succ]
    push_cast; ring

/-- Pure `ℕ` predicate implying `deltaCoarse (m1Of m0) (m2Of m0) ≤ 1 / 6`. -/
def deltaNatCheck (m0 : ℕ) : Bool :=
  let m1 := m1Of m0
  let m2 := m2Of m0
  decide (9 * (2 ^ (m0 - 1) * oddDoubleFact m1 * oddDoubleFact (m2 + 1)) ^ 2
    ≤ 39 * 40 * ((m1 + m2 + 1).factorial * 39 ^ m1) ^ 2)

theorem deltaCoarse_le_one_sixth_of_nat_check {m0 : ℕ} (hm0 : 2 ≤ m0)
    (hchk : deltaNatCheck m0 = true) :
    deltaCoarse (m1Of m0) (m2Of m0) ≤ 1 / 6 := by
  set m1 := m1Of m0
  set m2 := m2Of m0
  have hm2_eq : m2 = m1 + m0 := rfl
  have hnat : 9 * (2 ^ (m0 - 1) * oddDoubleFact m1 * oddDoubleFact (m2 + 1)) ^ 2
      ≤ 39 * 40 * ((m1 + m2 + 1).factorial * 39 ^ m1) ^ 2 :=
    of_decide_eq_true hchk
  have hnatR : (9 : ℝ) * ((2 : ℝ) ^ (m0 - 1) * (oddDoubleFact m1 : ℝ) * (oddDoubleFact (m2 + 1) : ℝ)) ^ 2
      ≤ 39 * 40 * (((m1 + m2 + 1).factorial : ℝ) * (39 : ℝ) ^ m1) ^ 2 := by
    exact_mod_cast hnat
  have hsq : (6 * deltaCoarse m1 m2) ^ 2 ≤ 1 := by
    have hrew : (6 * deltaCoarse m1 m2) ^ 2
        = (9 * ((2 : ℝ) ^ (m0 - 1) * (oddDoubleFact m1 : ℝ) * (oddDoubleFact (m2 + 1) : ℝ)) ^ 2)
          / (39 * 40 * (((m1 + m2 + 1).factorial : ℝ) * (39 : ℝ) ^ m1) ^ 2) := by
      unfold deltaCoarse
      rw [rising_half_eq_oddDoubleFact m1, rising_half_eq_oddDoubleFact (m2 + 1)]
      have h4_eq : (4 : ℝ) ^ m2 = (2 : ℝ) ^ (2 * m2) := by
        rw [show (4 : ℝ) = (2 : ℝ) ^ 2 by norm_num, ← pow_mul]
      have h2_split : (2 : ℝ) ^ (2 * m2)
          = (2 : ℝ) ^ (m0 - 1) * (2 : ℝ) ^ m1 * (2 : ℝ) ^ (m2 + 1) := by
        rw [← pow_add, ← pow_add]; congr 1; omega
      have h40_split : (40 : ℝ) ^ (m1 + 1) = (40 : ℝ) ^ m1 * 40 := by rw [pow_succ]
      have hsqrt_sq : (Real.sqrt (40 / 39)) ^ 2 = 40 / 39 := Real.sq_sqrt (by norm_num)
      have hf : ((m1 + m2 + 1).factorial : ℝ) ≠ 0 := by exact_mod_cast (Nat.factorial_pos _).ne'
      have hp2a : (2 : ℝ) ^ m1 ≠ 0 := pow_ne_zero _ (by norm_num)
      have hp2b : (2 : ℝ) ^ (m2 + 1) ≠ 0 := pow_ne_zero _ (by norm_num)
      have hp39 : (39 : ℝ) ^ m1 ≠ 0 := pow_ne_zero _ (by norm_num)
      have hp40 : (40 : ℝ) ^ m1 ≠ 0 := pow_ne_zero _ (by norm_num)
      rw [h4_eq, h2_split, h40_split, div_pow]
      have hsq_expand : (6 * ((1 / 2 : ℝ)
            * ((2 : ℝ) ^ (m0 - 1) * (2 : ℝ) ^ m1 * (2 : ℝ) ^ (m2 + 1))
            * ((oddDoubleFact m1 : ℝ) / (2 : ℝ) ^ m1)
            * ((oddDoubleFact (m2 + 1) : ℝ) / (2 : ℝ) ^ (m2 + 1))
            / ((m1 + m2 + 1).factorial : ℝ)
            * ((40 : ℝ) ^ m1 / (39 : ℝ) ^ m1) * Real.sqrt (40 / 39)
            / ((40 : ℝ) ^ m1 * 40))) ^ 2
          = (6 * ((1 / 2 : ℝ)
            * ((2 : ℝ) ^ (m0 - 1) * (2 : ℝ) ^ m1 * (2 : ℝ) ^ (m2 + 1))
            * ((oddDoubleFact m1 : ℝ) / (2 : ℝ) ^ m1)
            * ((oddDoubleFact (m2 + 1) : ℝ) / (2 : ℝ) ^ (m2 + 1))
            / ((m1 + m2 + 1).factorial : ℝ)
            * ((40 : ℝ) ^ m1 / (39 : ℝ) ^ m1)
            / ((40 : ℝ) ^ m1 * 40))) ^ 2 * (Real.sqrt (40 / 39)) ^ 2 := by ring
      rw [hsq_expand, hsqrt_sq]
      field_simp; ring
    rw [hrew, div_le_one (by positivity)]
    exact hnatR
  have hpos : 0 < deltaCoarse m1 m2 := deltaCoarse_pos m1 m2
  by_contra hgt
  push Not at hgt
  have h1 : (1 : ℝ) < 6 * deltaCoarse m1 m2 := by linarith
  have h2 : (1 : ℝ) * 1 < (6 * deltaCoarse m1 m2) * (6 * deltaCoarse m1 m2) :=
    mul_lt_mul'' h1 h1 (by norm_num) (by norm_num)
  have hsq_eq : (6 * deltaCoarse m1 m2) ^ 2 = (6 * deltaCoarse m1 m2) * (6 * deltaCoarse m1 m2) := by
    ring
  linarith

/-- Master tail induction: checking `deltaNatCheck m0 = true` on `m0 ∈ [7, 40]`
    proves `deltaBetaBound a (m1Of m0) (m2Of m0) ≤ 1 / 6` for ALL `a ≥ 40, m0 ≥ 7`. -/
theorem delta_bound_of_table
    (htable : ∀ m0 : ℕ, 7 ≤ m0 → m0 ≤ 40 → deltaNatCheck m0 = true)
    {a m0 : ℕ} (ha : 40 ≤ a) (hm0 : 7 ≤ m0) :
    deltaBetaBound a (m1Of m0) (m2Of m0) ≤ 1 / 6 := by
  have hcoarse : ∀ n : ℕ, 7 ≤ n → deltaCoarse (m1Of n) (m2Of n) ≤ 1 / 6 := by
    intro n
    induction n using Nat.strong_induction_on with
    | h n ih =>
      intro hn
      by_cases hle : n ≤ 40
      · exact deltaCoarse_le_one_sixth_of_nat_check (by omega) (htable n hn hle)
      · have hprev_ge : 24 ≤ n - 17 := by omega
        have hstep := deltaCoarse_step_m0_17 hprev_ge
        rw [Nat.sub_add_cancel (by omega : 17 ≤ n)] at hstep
        exact le_trans hstep (ih (n - 17) (by omega) (by omega))
  exact le_trans (deltaBetaBound_le_coarse ha (by unfold m2Of; omega)) (hcoarse m0 hm0)

#print axioms Q_bound_all
#print axioms deltaCoarse_step_m0_17
#print axioms deltaCoarse_le_one_sixth_of_nat_check
#print axioms delta_bound_of_table

end GoormaghtighBGK3
