-- lane128_5_delta.lean -- gamma half standalone + arch/m1
-- quantification.  delta_paid = t9 only, closes = 0.
-- Gamma block copied verbatim from lane126_2_delta.lean
-- (itself unchecked/not on ref), isolated here WITHOUT the
-- log/pi half so a slot failure localises to gamma vs log
-- and imports drop Pi.Bounds:
--   gamma_ge : 577/1000 <= Real.eulerMascheroniConstant
-- Route: seq increments >= 1/(2(n+1)(n+2)) via
-- log((a+1)/a) <= 1/a - 1/(2a(a+1)) (quadratic exp bound,
-- exact identity), telescoped 20 -> 100000, seq 100000 <
-- gamma (Mathlib), seq 20 = H_20 - log 21 exact,
-- log 21 <= 304453/100000 via exp_one_gt_d9^3 * Taylor.
-- Exact slack 1.4181e-5 (mirror lane128_5_delta.py).
-- Arch/m1 part is new quantification (see below); it does
-- NOT discharge arch or m1, and does not decide the BDF08
-- journal waiver-vs-fetch (Jason's decision).
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.Complex.Exponential
import Mathlib.NumberTheory.Harmonic.EulerMascheroni
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

namespace Lane128Delta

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


/-! === lane128_5: arch / m1 quantification (new) ===

  lane120 ingredient (iii) is
    harch : archIntegralOf fAnalytic cert.n cert.r1
            <= archUpper cert.M cert.g cert.stepH cert.n cert.r1
  with archUpper = (1 - fRat M g 1) * (M1_upper n r1 / h
                    + M2_upper n r1 / h^2), h = cert.stepH.
  lane127_7 showed the quantified margin absorbs
  arch <= archUpper + eps for eps < m (slice margin).
  Exact values (lane128_5_delta.py, Fraction):
    t11 (M=251,g=plateau105,h=1/4,n=21): 1-fRat1 = 3/35281,
      archUpper = 6296523/44101250 = 0.142774252,
      m = 163114/1048576 = 0.155557632  (archUpper < m!)
    C13 (M=195,g=plateau65,h=1/2,n=25): 1-fRat1 = 1/7107,
      archUpper = 350017/4441875 = 0.078799381,
      m = 1051592/1048576 = 1.002876282 (12*archUpper < m)
    t14 (M=195,g=plateau65,h=1/2,n=27): 1-fRat1 = 1/7107,
      archUpper = 1508887/17767500 = 0.084923990,
      m = 726401/1048576 = 0.692749977  (8*archUpper < m)
  So a bound arch <= 2*archUpper (t11), 13*archUpper (C13),
  9*archUpper (t14) already suffices for consumption: the
  four moment constants inside M1_upper/M2_upper do NOT need
  their stated 1e-5..1e-7 accuracy; a uniform factor-2 loss
  in every moment constant is absorbed at every slice.
  What remains genuinely owed for (iii) is therefore only:
    (a) fAnalytic identification giving the pointwise bound
        1 - fAnalytic x <= (1-fRat M g 1)*(x/h + (x/h)^2)
        for x >= 0 (one_sub_fStep_le, lane120, once
        fAnalytic = fStep M g h is pinned; f2 alone does
        not give this), and
    (b) integrability + integral monotonicity turning (a)
        and Hfun >= 0 on Ioi 0 into
        arch <= a*M1 + b*M2 with a = (1-fRat1)/h,
        b = (1-fRat1)/h^2, M1 = int x*H, M2 = int x^2*H,
        plus ANY crude moment bounds M1 <= M1_upper + d1,
        M2 <= M2_upper + d2 with a*d1 + b*d2 < m.
  m1 (B < deltaClass -> P <= A) has no internal numeric
  content to quantify: it is the BDF08 explicit-formula
  statement, journal waiver-vs-fetch is Jason's decision,
  NOT decided here.  The only quantification available is
  the joint error budget below: if a candidate m1 arrives
  weakened as P <= A + epsM and arch only as
  A <= ceiling + epsA, consumption still closes iff
  epsM + epsA < m. -/

/-- Moment-error propagation: crude moment bounds suffice.
    `arch <= a*M1 + b*M2` is the owed output of (a)+(b)
    above with a = (1-fRat1)/h, b = (1-fRat1)/h^2. -/
theorem arch_le_of_moment_errors
    {arch a b M1 M2 M1up M2up d1 d2 : ℝ}
    (ha : 0 ≤ a) (hb : 0 ≤ b)
    (harch : arch ≤ a * M1 + b * M2)
    (hM1 : M1 ≤ M1up + d1) (hM2 : M2 ≤ M2up + d2) :
    arch ≤ (a * M1up + b * M2up) + (a * d1 + b * d2) := by
  have h1 := mul_le_mul_of_nonneg_left hM1 ha
  have h2 := mul_le_mul_of_nonneg_left hM2 hb
  linarith

/-- Joint m1/arch error budget against quantified margin.
    Labelled shapes: hm1 is linkage field m1 weakened by
    epsM (epsM = 0 is the field as stated); hr4 is r4
    weakened by epsA (arch error, lane127_7); hl5 is l5;
    hMargin is ceiling + m <= W (from hC spec / t14 bin
    certificate).  B < deltaClass is the common guard,
    already discharged by the caller. -/
theorem false_of_joint_budget
    {P A ceiling W m epsM epsA : ℝ}
    (hl5 : W ≤ P)
    (hm1 : P ≤ A + epsM)
    (hr4 : A ≤ ceiling + epsA)
    (hMargin : ceiling + m ≤ W)
    (hbudget : epsM + epsA < m) : False := by
  linarith

/-- t11: archUpper < margin, so arch <= 2*archUpper
    suffices (eps = archUpper < m). -/
theorem t11_archUpper_lt_margin :
    (6296523 / 44101250 : ℝ) < 163114 / 1048576 := by
  norm_num

/-- C13: 12*archUpper < margin, so arch <= 13*archUpper
    suffices. -/
theorem c13_twelve_archUpper_lt_margin :
    12 * (350017 / 4441875 : ℝ) < 1051592 / 1048576 := by
  norm_num

/-- t14: 8*archUpper < margin, so arch <= 9*archUpper
    suffices. -/
theorem t14_eight_archUpper_lt_margin :
    8 * (1508887 / 17767500 : ℝ) < 726401 / 1048576 := by
  norm_num

/-- Uniform factor-2 moment loss absorbed at t11, the
    binding slice: if arch <= 2*archUpper then the arch
    error eps = archUpper satisfies eps < m, so lane127_7
    quantified consumption applies.  Stated as the pure
    numeric implication consumed there. -/
theorem t11_factor_two_absorbed {arch : ℝ}
    (harch : arch ≤ 2 * (6296523 / 44101250 : ℝ)) :
    arch ≤ 6296523 / 44101250 + 163114 / 1048576 := by
  have h := t11_archUpper_lt_margin
  linarith

end Lane128Delta

#print axioms Lane128Delta.seq_succ_sub_ge
#print axioms Lane128Delta.seq_ge_of_ge20
#print axioms Lane128Delta.log_twentyone_le
#print axioms Lane128Delta.gamma_ge
#print axioms Lane128Delta.arch_le_of_moment_errors
#print axioms Lane128Delta.false_of_joint_budget
#print axioms Lane128Delta.t11_archUpper_lt_margin
#print axioms Lane128Delta.c13_twelve_archUpper_lt_margin
#print axioms Lane128Delta.t14_eight_archUpper_lt_margin
#print axioms Lane128Delta.t11_factor_two_absorbed
