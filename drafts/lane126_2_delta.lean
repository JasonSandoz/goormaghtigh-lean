-- lane126_2_delta.lean -- r4 gamma ingredient (ii) discharged.
--
-- Context: delta_paid = t9 only; t10--t16 numeric margins,
-- Poitou Lean consumption = 0.  lane120 decomposed linkage
-- field r4 into four ingredients; ingredient (ii) is
--   gammaLog4piLower = 3108/1000
--     <= eulerMascheroniConstant + log (4 * pi),
-- split 577/1000 (gamma) + 2531/1000 (log).  lane125_5 proved
-- the log half (copied verbatim below, attributed).  This file
-- proves the gamma half
--   gamma_ge : 577/1000 <= Real.eulerMascheroniConstant
-- and hence the full ingredient (ii) unconditionally:
--   gammaLog4pi_ge : 3108/1000 <= gamma + log (4 * pi),
-- exactly the hgamma shape consumed by lane120
-- r4_of_ingredients (gammaLog4piLower cast = 3108/1000).
-- It does NOT discharge r1, arch, fPole, m1, l5, fDom or
-- witnessData; delta_paid stays t9 only, closes = 0.
--
-- Gamma route (no large harmonic literal): for a >= 1,
--   log ((a+1)/a) <= 1/a - 1/(2*a*(a+1)),
-- because exp of the RHS is >= 1 + y + y^2/2
-- (Real.quadratic_le_exp_of_nonneg) and
--   1 + y + y^2/2 = (a+1)/a + 1/(8*a^2*(a+1)^2)  exactly.
-- Hence eulerMascheroniSeq increments satisfy
--   seq (n+1) - seq n >= 1/(2*(n+1)*(n+2)),
-- telescoping from n = 20 to M = 100000 gives
--   seq 100000 >= seq 20 + (1/2)*(1/21 - 1/100001),
-- and seq 100000 < gamma (Mathlib).  seq 20 = H_20 - log 21
-- with H_20 = 55835135/15519504 exact and
-- log 21 <= 304453/100000 via exp(3 + 4453/100000)
-- = exp(1)^3 * exp(4453/100000) >= 21, using
-- Real.exp_one_gt_d9 and the degree-3 Taylor sum.
-- Exact slack of the final rational bound: 1.4181e-5
-- (lane126_2_delta.py, Fraction mirror + negative controls:
-- seq 20 alone and the weaker log bound 3.044549 both fail).
-- Standalone: Mathlib imports only, no repo_deps.
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.Complex.Exponential
import Mathlib.NumberTheory.Harmonic.EulerMascheroni
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

namespace Lane126Delta

/-- Increment lower bound for Mathlib's lower gamma sequence:
    `seq (n+1) - seq n >= 1 / (2*(n+1)*(n+2))`. -/
theorem seq_succ_sub_ge (n : ℕ) :
    1 / (2 * ((n : ℝ) + 1) * ((n : ℝ) + 2))
      ≤ Real.eulerMascheroniSeq (n + 1)
        - Real.eulerMascheroniSeq n := by
  set a : ℝ := (n : ℝ) + 1 with ha_def
  have ha : (1 : ℝ) ≤ a := by
    rw [ha_def]
    have : (0 : ℝ) ≤ n := Nat.cast_nonneg n
    linarith
  have ha0 : (0 : ℝ) < a := by linarith
  have ha1 : (0 : ℝ) < a + 1 := by linarith
  have ha0' : a ≠ 0 := ne_of_gt ha0
  have ha1' : a + 1 ≠ 0 := ne_of_gt ha1
  -- The logarithmic increment bound.
  have hy : (0 : ℝ) ≤ 1 / a - 1 / (2 * a * (a + 1)) := by
    have h : 1 / a - 1 / (2 * a * (a + 1))
        = (2 * a + 1) / (2 * a * (a + 1)) := by
      field_simp
      ring
    rw [h]
    positivity
  have hlog : Real.log ((a + 1) / a)
      ≤ 1 / a - 1 / (2 * a * (a + 1)) := by
    rw [Real.log_le_iff_le_exp (by positivity)]
    have hid : 1 + (1 / a - 1 / (2 * a * (a + 1)))
          + (1 / a - 1 / (2 * a * (a + 1))) ^ 2 / 2
        = (a + 1) / a + 1 / (8 * a ^ 2 * (a + 1) ^ 2) := by
      field_simp
      ring
    have hpos : (0 : ℝ) ≤ 1 / (8 * a ^ 2 * (a + 1) ^ 2) := by
      positivity
    calc (a + 1) / a
        ≤ 1 + (1 / a - 1 / (2 * a * (a + 1)))
            + (1 / a - 1 / (2 * a * (a + 1))) ^ 2 / 2 := by
          rw [hid]
          linarith
      _ ≤ Real.exp (1 / a - 1 / (2 * a * (a + 1))) :=
          Real.quadratic_le_exp_of_nonneg hy
  -- Rewrite the sequence difference.
  have hdiff : Real.eulerMascheroniSeq (n + 1)
        - Real.eulerMascheroniSeq n
      = 1 / a - Real.log ((a + 1) / a) := by
    rw [Real.eulerMascheroniSeq, Real.eulerMascheroniSeq,
      harmonic_succ]
    rw [Real.log_div (ne_of_gt ha1) (ne_of_gt ha0)]
    push_cast
    rw [ha_def]
    ring
  have hgoal : 1 / (2 * ((n : ℝ) + 1) * ((n : ℝ) + 2))
      = 1 / (2 * a * (a + 1)) := by
    have h2 : (n : ℝ) + 2 = ((n : ℝ) + 1) + 1 := by ring
    rw [ha_def, h2]
  rw [hgoal, hdiff]
  linarith [hlog]

/-- Telescoped increment bound from `seq 20`. -/
theorem seq_ge_of_ge20 (M : ℕ) (hM : 20 ≤ M) :
    Real.eulerMascheroniSeq 20
        + (1 / 2) * (1 / 21 - 1 / ((M : ℝ) + 1))
      ≤ Real.eulerMascheroniSeq M := by
  induction M, hM using Nat.le_induction with
  | base => norm_num
  | succ m hm ih =>
    have hinc := seq_succ_sub_ge m
    have h1 : ((m : ℝ) + 1) ≠ 0 := by
      have : (0 : ℝ) ≤ m := Nat.cast_nonneg m
      positivity
    have h2 : ((m : ℝ) + 2) ≠ 0 := by
      have : (0 : ℝ) ≤ m := Nat.cast_nonneg m
      positivity
    have hid : (1 / 2) * (1 / 21 - 1 / (((m + 1 : ℕ) : ℝ) + 1))
        = (1 / 2) * (1 / 21 - 1 / ((m : ℝ) + 1))
          + 1 / (2 * ((m : ℝ) + 1) * ((m : ℝ) + 2)) := by
      push_cast
      field_simp
      ring
    linarith [ih, hinc, hid]

/-- `log 21 <= 3.04453` (true value 3.0445224377...), via
    `exp (3 + 4453/100000) = exp 1 ^ 3 * exp (4453/100000)
    >= 21` from `Real.exp_one_gt_d9` and the degree-3 Taylor
    sum for the small factor. -/
theorem log_twentyone_le :
    Real.log 21 ≤ 304453 / 100000 := by
  rw [Real.log_le_iff_le_exp (by norm_num)]
  have hsmall : (1045536177027 / 1000000000000 : ℝ)
      ≤ Real.exp (4453 / 100000 : ℝ) := by
    refine le_trans ?_
      (Real.sum_le_exp_of_nonneg (by norm_num) 4)
    norm_num [Finset.sum_range_succ]
  have hprod : (21 : ℝ)
      ≤ (27182818283 / 10000000000 : ℝ) ^ 3
        * (1045536177027 / 1000000000000 : ℝ) := by
    norm_num
  -- exp_one_gt_d9 is stated with the decimal literal
  -- 2.7182818283, not defeq to the fraction; norm_num bridges.
  have hexp1 : (27182818283 / 10000000000 : ℝ)
      ≤ Real.exp 1 :=
    le_trans (by norm_num) (le_of_lt Real.exp_one_gt_d9)
  have hmul : (27182818283 / 10000000000 : ℝ) ^ 3
        * (1045536177027 / 1000000000000 : ℝ)
      ≤ Real.exp 1 ^ 3 * Real.exp (4453 / 100000 : ℝ) := by
    apply mul_le_mul _ hsmall (by norm_num) (by positivity)
    apply pow_le_pow_left₀ (by norm_num) hexp1
  have hsplit : Real.exp (304453 / 100000 : ℝ)
      = Real.exp 1 ^ 3 * Real.exp (4453 / 100000 : ℝ) := by
    have h : (304453 / 100000 : ℝ)
        = 1 + 1 + 1 + 4453 / 100000 := by norm_num
    rw [h, Real.exp_add, Real.exp_add, Real.exp_add]
    ring
  rw [hsplit]
  linarith [hprod, hmul]

/-- The gamma half of r4 ingredient (ii), discharged:
    `577/1000 <= eulerMascheroniConstant`
    (true value 0.5772156649..., slack 2.1566e-4). -/
theorem gamma_ge :
    (577 / 1000 : ℝ) ≤ Real.eulerMascheroniConstant := by
  have h20 : Real.eulerMascheroniSeq 20
      = 55835135 / 15519504 - Real.log 21 := by
    rw [Real.eulerMascheroniSeq]
    norm_num [harmonic, Finset.sum_range_succ]
  have htele := seq_ge_of_ge20 100000 (by norm_num)
  have hlt := Real.eulerMascheroniSeq_lt_eulerMascheroniConstant
    100000
  have hlog := log_twentyone_le
  rw [h20] at htele
  norm_num at htele
  linarith [htele, hlt, hlog]

/-- Taylor bound n = 8: exp(1) <= 2.718282.
    (lane125_5_delta, copied verbatim.) -/
theorem exp_one_le : Real.exp 1 ≤ 2718282 / 1000000 :=
  le_trans
    (Real.exp_bound' (x := (1 : ℝ)) (n := 8) (by norm_num)
      (by norm_num) (by norm_num))
    (by norm_num [Finset.sum_range_succ])

/-- Taylor bound n = 7: exp(531/1000) <= 1.700633.
    (lane125_5_delta, copied verbatim.) -/
theorem exp_531_le :
    Real.exp (531 / 1000 : ℝ) ≤ 1700633 / 1000000 :=
  le_trans
    (Real.exp_bound' (x := (531 / 1000 : ℝ)) (n := 7)
      (by norm_num) (by norm_num) (by norm_num))
    (by norm_num [Finset.sum_range_succ])

/-- The log half of r4 ingredient (ii):
    `2531/1000 <= log (4 * pi)`.
    (lane125_5_delta, copied verbatim.) -/
theorem log_four_pi_ge :
    (2531 / 1000 : ℝ) ≤ Real.log (4 * Real.pi) := by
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
  have hprod : Real.exp 1 * Real.exp 1
        * Real.exp (531 / 1000 : ℝ)
      ≤ (2718282 / 1000000 : ℝ) * (2718282 / 1000000)
        * (1700633 / 1000000) :=
    mul_le_mul
      (mul_le_mul exp_one_le exp_one_le (Real.exp_pos 1).le
        (by norm_num))
      exp_531_le (Real.exp_pos _).le
      (mul_nonneg (by norm_num) (by norm_num))
  have hnum : (2718282 / 1000000 : ℝ) * (2718282 / 1000000)
        * (1700633 / 1000000)
      ≤ 4 * (3141592 / 1000000 : ℝ) := by
    norm_num
  rw [hsplit]
  linarith

/-- r4 ingredient (ii) discharged unconditionally:
    `3108/1000 <= gamma + log (4 * pi)`.  This is exactly the
    `hgamma` hypothesis shape of lane120 `r4_of_ingredients`
    (`gammaLog4piLower` cast = 3108/1000), at every slice. -/
theorem gammaLog4pi_ge :
    (3108 / 1000 : ℝ) ≤ Real.eulerMascheroniConstant
      + Real.log (4 * Real.pi) := by
  have h1 := gamma_ge
  have h2 := log_four_pi_ge
  linarith

/-- t11 multiplied form (n = 21), as consumed in `aPin` /
    `poitouCeilingUpper` at certT11sub. -/
theorem t11_gamma_term_ge :
    21 * (3108 / 1000 : ℝ)
      ≤ 21 * (Real.eulerMascheroniConstant
        + Real.log (4 * Real.pi)) := by
  have h := gammaLog4pi_ge
  linarith

/-- t14 multiplied form (n = 27). -/
theorem t14_gamma_term_ge :
    27 * (3108 / 1000 : ℝ)
      ≤ 27 * (Real.eulerMascheroniConstant
        + Real.log (4 * Real.pi)) := by
  have h := gammaLog4pi_ge
  linarith

end Lane126Delta

#print axioms Lane126Delta.seq_succ_sub_ge
#print axioms Lane126Delta.seq_ge_of_ge20
#print axioms Lane126Delta.log_twentyone_le
#print axioms Lane126Delta.gamma_ge
#print axioms Lane126Delta.log_four_pi_ge
#print axioms Lane126Delta.gammaLog4pi_ge
#print axioms Lane126Delta.t11_gamma_term_ge
#print axioms Lane126Delta.t14_gamma_term_ge
