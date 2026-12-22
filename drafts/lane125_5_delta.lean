-- lane125_5_delta.lean -- gamma/log ingredient of r4 (t11/t14 linkage).
--
-- Context: delta_paid = t9 only. t11 hC kernel-discharged
-- (lane124_5, slot 51180694468 EXIT:0); t14 hC + linkage owed.
-- lane120 decomposed linkage field r4 into four ingredients;
-- ingredient (ii) is gammaLog4piLower = 3108/1000 <=
-- eulerMascheroniConstant + log (4 * pi), split there as
-- 577/1000 (gamma part, still owed) + 2531/1000 (log part).
-- This file DISCHARGES the log part unconditionally:
--   log_four_pi_ge : 2531/1000 <= Real.log (4 * Real.pi)
-- so lane120's gammaLog4piLower_le_of_split now needs only the
-- single gamma hypothesis 577/1000 <= eulerMascheroniConstant
-- (corollaries below, incl. the t11 n = 21 multiplied form).
-- It does NOT discharge gamma, arch, m1, l5, fDom or witnessData;
-- delta_paid stays t9 only, closes = 0.
--
-- Route: exp(2531/1000) = exp(1)^2 * exp(531/1000), each factor
-- bounded by Real.exp_bound' (Taylor n = 8 resp. n = 7) and exact
-- rational arithmetic; product < 4 * 3.141592 < 4 * pi by
-- Real.pi_gt_d6. Note pi_gt_d4 (3.1415) would NOT suffice:
-- exp(2531/1000) = 12.5660659... > 4 * 3.1415 = 12.566 exactly
-- (negative control in lane125_5_delta.py, exact Fraction).
-- Standalone: Mathlib imports only, no repo_deps.
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.Complex.Exponential
import Mathlib.NumberTheory.Harmonic.EulerMascheroni
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

namespace Lane125Delta

/-- Taylor bound n = 8: exp(1) <= 2.718282
    (exact bound 876809/322560 = 2.7182818700...). -/
theorem exp_one_le : Real.exp 1 <= 2718282 / 1000000 :=
  le_trans
    (Real.exp_bound' (x := (1 : ℝ)) (n := 8) (by norm_num)
      (by norm_num) (by norm_num))
    (by norm_num [Finset.sum_range_succ])

/-- Taylor bound n = 7: exp(531/1000) <= 1.700633
    (exact bound 1.7006322615...). -/
theorem exp_531_le : Real.exp (531 / 1000 : ℝ) <= 1700633 / 1000000 :=
  le_trans
    (Real.exp_bound' (x := (531 / 1000 : ℝ)) (n := 7) (by norm_num)
      (by norm_num) (by norm_num))
    (by norm_num [Finset.sum_range_succ])

/-- The log component of the r4 gamma ingredient, discharged:
    2531/1000 <= log (4 * pi). True value 2.5310242469...,
    slack 0.0000242469...; the exp-side product bound leaves
    slack 0.00029... against 4 * 3.141592. -/
theorem log_four_pi_ge :
    (2531 / 1000 : ℝ) <= Real.log (4 * Real.pi) := by
  rw [Real.le_log_iff_exp_le (mul_pos (by norm_num) Real.pi_pos)]
  have hsplit : Real.exp (2531 / 1000 : ℝ)
      = Real.exp 1 * Real.exp 1 * Real.exp (531 / 1000 : ℝ) := by
    rw [← Real.exp_add, ← Real.exp_add]
    congr 1
    norm_num
  have hpi : (3141592 / 1000000 : ℝ) < Real.pi := by
    have h := Real.pi_gt_d6
    norm_num at h
    linarith
  have hprod : Real.exp 1 * Real.exp 1 * Real.exp (531 / 1000 : ℝ)
      <= (2718282 / 1000000 : ℝ) * (2718282 / 1000000)
        * (1700633 / 1000000) :=
    mul_le_mul
      (mul_le_mul exp_one_le exp_one_le (Real.exp_pos 1).le
        (by norm_num))
      exp_531_le (Real.exp_pos _).le
      (mul_nonneg (by norm_num) (by norm_num))
  have hnum : (2718282 / 1000000 : ℝ) * (2718282 / 1000000)
        * (1700633 / 1000000) <= 4 * (3141592 / 1000000 : ℝ) := by
    norm_num
  rw [hsplit]
  linarith

/-- r4 gamma ingredient reduced to the single gamma bound:
    given 577/1000 <= eulerMascheroniConstant (still owed),
    3108/1000 <= gamma + log (4 * pi). This is exactly the
    hgamma hypothesis shape consumed by lane120
    r4_of_ingredients (gammaLog4piLower cast = 3108/1000),
    via lane120 gammaLog4piLower_le_of_split hgamma
    log_four_pi_ge. -/
theorem gammaLog4pi_ge_of_gamma
    (hgamma : (577 / 1000 : ℝ)
      <= Real.eulerMascheroniConstant) :
    (3108 / 1000 : ℝ) <= Real.eulerMascheroniConstant
      + Real.log (4 * Real.pi) := by
  have hlog := log_four_pi_ge
  linarith

/-- t11 form (n = 21): the multiplied gamma term appearing in
    aPin / poitouCeilingUpper at certT11sub, reduced to the
    same single gamma hypothesis. t14 is identical with 27. -/
theorem t11_gamma_term_ge_of_gamma
    (hgamma : (577 / 1000 : ℝ)
      <= Real.eulerMascheroniConstant) :
    21 * (3108 / 1000 : ℝ) <= 21 * (Real.eulerMascheroniConstant
      + Real.log (4 * Real.pi)) := by
  have h := gammaLog4pi_ge_of_gamma hgamma
  linarith

end Lane125Delta

#print axioms Lane125Delta.exp_one_le
#print axioms Lane125Delta.exp_531_le
#print axioms Lane125Delta.log_four_pi_ge
#print axioms Lane125Delta.gammaLog4pi_ge_of_gamma
#print axioms Lane125Delta.t11_gamma_term_ge_of_gamma
