/-
  Standalone Mathlib-only formalization of the exact `t = 19` spectral
  tightening constants, radical-loss savings, and Branch A / Branch B
  height cutoffs matching `h2_spectral_bridge_full.lean`.

  Constants matching `h2_spectral_bridge_full.lean`:
    slopeLB   = 73639 / 100000
    radLossUB = 34032 / 10000
    overhead  ≤ 113 / 100  (and sharpened here to ≤ 11241 / 10000)

  Results (`namespace T19SpectralTightDelta`):
    1. Tight `log 7` and `overhead` bounds (`overhead_le_tight`, `overhead_le_113`).
    2. Exact `p = 2` radical-loss saving at `t = 19` for all `v ≥ 2` (`4 ∣ y`):
         121 / 2923 ≤ v / 37 - 1 / (2 * (19 * v + 2) - 1)
       yielding saving `radLossUB * (121 / 2923) * Real.log 2`.
    3. Exact `p = 3` active-loss bound at `t = 19` for all `v ≥ 1` (`3 ∣ y`):
         (3 * slopeLB / 2 - 1) + radLossUB * (1 / 34 - 1 / 37)
           = 14177753 / 125800000 ≤ 113 / 1000
       replacing the generic `23 / 100` charge in `gain_active_lower_three`.
    4. Branch A (`y ≡ 0 mod 12`):
         C_A ≤ 17932 / 10000
           ⇒ Real.log y ≤ 271293 / 10000
           ⇒ y ≤ 610000000000 (covered by `drafts/t19_qr_sieve_branchA.log`).
    5. Branch B (`y ≡ 20 mod 36`):
         C_B ≤ 22187 / 10000
           ⇒ Real.log y ≤ 335667 / 10000
           ⇒ y ≤ 380000000000000 (covered by `drafts/t19_qr_sieve_branchB.log`).
    6. Exact `Real.exp` inequalities:
         Real.exp (271293 / 10000) < 610000000000
         Real.exp (335667 / 10000) < 380000000000000
-/

import Mathlib.Analysis.Complex.ExponentialBounds
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity

namespace T19SpectralTightDelta

noncomputable section

/-! ### 1. Constants matching `h2_spectral_bridge_full.lean` -/

/-- Rounded-down active slope `S_+(7/4)` matching `h2_spectral_bridge_full.lean`. -/
def slopeLB : ℝ := 73639 / 100000

/-- Rounded-up radical-loss coefficient matching `h2_spectral_bridge_full.lean`. -/
def radLossUB : ℝ := 34032 / 10000

/-- Closed form of `budget (7/4)` from `h2_spectral_bridge_full.lean:2482`. -/
noncomputable def budget74 : ℝ :=
  20 / 3 * Real.log 7 - 28 / 3 * Real.log 2 - 2 * Real.log 3 - 483 / 100

/-- Global spectral overhead `½ log 3 + max 0 (log 3 + budget (7/4))`. -/
noncomputable def overhead : ℝ :=
  1 / 2 * Real.log 3 + max 0 (Real.log 3 + budget74)

/-- Spectral slope gap at `t = 19`. -/
def gap19 : ℝ := 733691 / 11100000

/-- Exact `p = 2` radical-loss saving coefficient `2/37 - 1/79 = 121/2923`. -/
def p2RadSavingCoeff : ℝ := 121 / 2923

/-- Exact `p = 3` active-loss coefficient at `t = 19`. -/
def p3LossExact : ℝ := (3 * slopeLB / 2 - 1) + radLossUB * (1 / 34 - 1 / 37)

/-- Rounded-up `p = 3` active-loss coefficient at `t = 19`. -/
def p3LossUB19 : ℝ := 113 / 1000

/-- Assembled Branch A (`y ≡ 0 mod 12`) constant upper bound at `t = 19`. -/
def constA19 : ℝ := 17932 / 10000

/-- Assembled Branch B (`y ≡ 20 mod 36`) constant upper bound at `t = 19`. -/
def constB19 : ℝ := 22187 / 10000

/-- Branch A log cutoff at `t = 19`. -/
def logBoundA19 : ℝ := 271293 / 10000

/-- Branch B log cutoff at `t = 19`. -/
def logBoundB19 : ℝ := 335667 / 10000

/-- Branch A integer cutoff covered by `drafts/t19_qr_sieve_branchA.log`. -/
def yBoundA19 : ℕ := 610000000000

/-- Branch B integer cutoff covered by `drafts/t19_qr_sieve_branchB.log`. -/
def yBoundB19 : ℕ := 380000000000000

/-- Tight `Real.log 7` upper bound from `7^4 = 2400 * (1 + 1/2400)`. -/
theorem log_seven_lt_tight : Real.log 7 ≤ 19459102 / 10000000 := by
  have h1 : Real.log ((7 : ℝ) ^ 4)
      = Real.log (2 ^ 5 * 3 * 5 ^ 2 : ℝ) + Real.log (1 + 1 / 2400 : ℝ) := by
    rw [← Real.log_mul (by norm_num) (by norm_num)]
    congr 1
    norm_num
  rw [Real.log_pow, Real.log_mul (by norm_num) (by norm_num),
    Real.log_mul (by norm_num) (by norm_num),
    Real.log_pow, Real.log_pow] at h1
  have hsub : Real.log (1 + 1 / 2400 : ℝ) ≤ 1 / 2400 := by
    have h := Real.log_le_sub_one_of_pos (show (0 : ℝ) < 1 + 1 / 2400 by norm_num)
    linarith
  have h2 := Real.log_two_lt_d9
  have h3 := Real.log_three_lt_d9
  have h5 := Real.log_five_lt_d9
  push_cast at h1
  linarith

/-- Sharpened overhead bound `overhead ≤ 11241 / 10000` (exact `1.124054…`). -/
theorem overhead_le_tight : overhead ≤ 11241 / 10000 := by
  have h7 := log_seven_lt_tight
  have h2lo := Real.log_two_gt_d9
  have h3lo := Real.log_three_gt_d9
  have h3hi := Real.log_three_lt_d9
  unfold overhead budget74
  have hmax : max 0 (Real.log 3
      + (20 / 3 * Real.log 7 - 28 / 3 * Real.log 2
        - 2 * Real.log 3 - 483 / 100)) ≤ 57479 / 100000 := by
    apply max_le (by norm_num)
    linarith
  linarith

/-- Coarse overhead bound matching `h2_spectral_bridge_full.lean:2471`. -/
theorem overhead_le_113 : overhead ≤ 113 / 100 := by
  linarith [overhead_le_tight]

/-! ### 2. Exact `p = 2` radical-loss saving at `t = 19` -/

theorem p2_rad_coeff_eq : (2 : ℝ) / 37 - 1 / 79 = 121 / 2923 := by
  norm_num

/-- For all `v ≥ 2` (`4 ∣ y`), the `p = 2` shift `m = 19 * v + 2` saves at least
`121 / 2923` of the `radLossUB` coefficient. -/
theorem p2_rad_coeff_saving {v : ℝ} (hv : 2 ≤ v) :
    121 / 2923 ≤ v / 37 - 1 / (2 * (19 * v + 2) - 1) := by
  have h1 : (2 : ℝ) / 37 ≤ v / 37 := by linarith
  have h2 : 1 / (2 * (19 * v + 2) - 1) ≤ (1 : ℝ) / 79 := by
    apply one_div_le_one_div_of_le (by norm_num)
    linarith
  linarith [p2_rad_coeff_eq]

/-- Weighted `p = 2` radical-loss saving at `t = 19`:
`radLossUB * (121 / 2923) * Real.log 2`. -/
theorem p2_rad_saving_t19 {v : ℝ} (hv : 2 ≤ v) :
    radLossUB * (121 / 2923) * Real.log 2
      ≤ (radLossUB / 37 * v - radLossUB / (2 * (19 * v + 2) - 1)) * Real.log 2 := by
  have hcoeff := p2_rad_coeff_saving hv
  have hrad : 0 ≤ radLossUB := by unfold radLossUB; norm_num
  have hlog2 : 0 ≤ Real.log 2 := Real.log_nonneg (by norm_num)
  have hmul : radLossUB * (121 / 2923)
      ≤ radLossUB * (v / 37 - 1 / (2 * (19 * v + 2) - 1)) :=
    mul_le_mul_of_nonneg_left hcoeff hrad
  have heq : radLossUB * (v / 37 - 1 / (2 * (19 * v + 2) - 1))
      = radLossUB / 37 * v - radLossUB / (2 * (19 * v + 2) - 1) := by
    ring
  rw [heq] at hmul
  exact mul_le_mul_of_nonneg_right hmul hlog2

/-- Tightened per-prime `p = 2` active lower bound expression at `t = 19`. -/
theorem p2_active_bound_t19 {v : ℝ} (hv : 2 ≤ v) :
    slopeLB * (19 * v) - radLossUB / 37 * v
        + 2 * slopeLB + radLossUB * (121 / 2923)
      ≤ slopeLB * (19 * v + 2) - radLossUB / (2 * (19 * v + 2) - 1) := by
  have hcoeff := p2_rad_coeff_saving hv
  have hrad : 0 ≤ radLossUB := by unfold radLossUB; norm_num
  have hmul := mul_le_mul_of_nonneg_left hcoeff hrad
  have heq : radLossUB * (v / 37 - 1 / (2 * (19 * v + 2) - 1))
      = radLossUB / 37 * v - radLossUB / (2 * (19 * v + 2) - 1) := by
    ring
  rw [heq] at hmul
  linarith

/-! ### 3. Exact `p = 3` active-loss bound at `t = 19` -/

theorem p3_loss_exact_eq : p3LossExact = 14177753 / 125800000 := by
  unfold p3LossExact slopeLB radLossUB
  norm_num

/-- Exact `p = 3` active-loss bound at `t = 19` (`≈ 0.1127007 ≤ 0.113`),
replacing the generic `23 / 100` charge in `gain_active_lower_three`. -/
theorem p3_loss_exact_le_113 : p3LossExact ≤ 113 / 1000 := by
  rw [p3_loss_exact_eq]
  norm_num

/-- Saving relative to the generic `23 / 100` constant in `gain_active_lower_three`. -/
theorem p3_loss_saving_vs_generic :
    (117 : ℝ) / 1000 ≤ 23 / 100 - p3LossExact := by
  linarith [p3_loss_exact_le_113]

/-- Per-prime `p = 3` active lower bound expression at `t = 19` for all `v ≥ 1`. -/
theorem p3_active_bound_t19 {v : ℝ} (hv : 1 ≤ v) :
    -radLossUB / 37 * v - p3LossExact
      ≤ 1 - 3 / 2 * slopeLB - radLossUB / (2 * (19 * v - 3 / 2) - 1) := by
  have hrad : 0 ≤ radLossUB := by unfold radLossUB; norm_num
  have h1 : radLossUB / (2 * (19 * v - 3 / 2) - 1) ≤ radLossUB / 34 := by
    apply div_le_div_of_nonneg_left hrad (by norm_num)
    linarith
  have h2 : radLossUB / 37 ≤ radLossUB / 37 * v := by
    apply le_mul_of_one_le_right _ hv
    positivity
  unfold p3LossExact
  linarith

/-- Same `p = 3` active bound with the rounded `113 / 1000` constant. -/
theorem p3_active_bound_t19_113 {v : ℝ} (hv : 1 ≤ v) :
    -radLossUB / 37 * v - 113 / 1000
      ≤ 1 - 3 / 2 * slopeLB - radLossUB / (2 * (19 * v - 3 / 2) - 1) := by
  linarith [p3_active_bound_t19 hv, p3_loss_exact_le_113]

/-! ### 4. Assembled Branch A and Branch B constants at `t = 19` -/

/-- Branch A (`y ≡ 0 mod 12`) assembled constant using the exact `p = 3` loss
and `p = 2` radical-loss saving. -/
noncomputable def constARaw : ℝ :=
  2 / 3 * Real.log 4 + 1 / 1000 + overhead
    - 2 * slopeLB * Real.log 2
    - radLossUB * (121 / 2923) * Real.log 2
    + (2 / 3 + p3LossExact) * Real.log 3
    + 1 / 4500

/-- Branch A constant with rounded `p3LossUB19 = 113 / 1000`. -/
noncomputable def constARawRounded : ℝ :=
  2 / 3 * Real.log 4 + 1 / 1000 + overhead
    - 2 * slopeLB * Real.log 2
    - radLossUB * (121 / 2923) * Real.log 2
    + (2 / 3 + p3LossUB19) * Real.log 3
    + 1 / 4500

/-- Branch B (`y ≡ 20 mod 36`, so `3 ∤ y`) assembled constant using the
`p = 2` radical-loss saving and the off-class `(1/2) log 3` charge. -/
noncomputable def constBRaw : ℝ :=
  2 / 3 * Real.log 4 + 1 / 1000 + overhead
    - 2 * slopeLB * Real.log 2
    - radLossUB * (121 / 2923) * Real.log 2
    + 7 / 6 * Real.log 3
    + 1 / 4500

private theorem log_four_eq : Real.log (4 : ℝ) = 2 * Real.log 2 := by
  rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.log_pow]
  norm_num

/-- Branch A constant bound from `overhead ≤ 113 / 100` and exact `p = 3` loss. -/
theorem constARaw_le_of_oh113 {oh : ℝ} (hoh : oh ≤ 113 / 100) :
    2 / 3 * Real.log 4 + 1 / 1000 + oh
        - 2 * slopeLB * Real.log 2
        - radLossUB * (121 / 2923) * Real.log 2
        + (2 / 3 + p3LossExact) * Real.log 3
        + 1 / 4500
      ≤ constA19 := by
  rw [log_four_eq, p3_loss_exact_eq]
  unfold slopeLB radLossUB constA19
  have h2lo := Real.log_two_gt_d9
  have h3hi := Real.log_three_lt_d9
  linarith

/-- Branch A constant bound: `constARaw ≤ 17932 / 10000`. -/
theorem constARaw_le : constARaw ≤ constA19 := by
  unfold constARaw
  exact constARaw_le_of_oh113 overhead_le_113

/-- Branch A constant bound holds even with the rounded `p3LossUB19 = 113 / 1000`
using `overhead_le_tight : overhead ≤ 11241 / 10000`. -/
theorem constARawRounded_le : constARawRounded ≤ constA19 := by
  unfold constARawRounded
  rw [log_four_eq]
  unfold slopeLB radLossUB p3LossUB19 constA19
  have hoh := overhead_le_tight
  have h2lo := Real.log_two_gt_d9
  have h3hi := Real.log_three_lt_d9
  linarith

/-- Branch B constant bound from `overhead ≤ 113 / 100`. -/
theorem constBRaw_le_of_oh113 {oh : ℝ} (hoh : oh ≤ 113 / 100) :
    2 / 3 * Real.log 4 + 1 / 1000 + oh
        - 2 * slopeLB * Real.log 2
        - radLossUB * (121 / 2923) * Real.log 2
        + 7 / 6 * Real.log 3
        + 1 / 4500
      ≤ constB19 := by
  rw [log_four_eq]
  unfold slopeLB radLossUB constB19
  have h2lo := Real.log_two_gt_d9
  have h3hi := Real.log_three_lt_d9
  linarith

/-- Branch B constant bound: `constBRaw ≤ 22187 / 10000`. -/
theorem constBRaw_le : constBRaw ≤ constB19 := by
  unfold constBRaw
  exact constBRaw_le_of_oh113 overhead_le_113

/-! ### 5. Spectral cutoffs and exact `Real.exp` inequalities at `t = 19` -/

theorem gap19_eq :
    (slopeLB - 2 / 3) * (19 : ℝ) - (7 / 6 + radLossUB / (2 * (19 : ℝ) - 1))
      = gap19 := by
  unfold slopeLB radLossUB gap19
  norm_num

/-- Branch A pure-arithmetic cutoff at `t = 19`: `L ≤ 271293 / 10000`. -/
theorem cutoff_19_branchA {L : ℝ}
    (h : (slopeLB - 2 / 3) * (19 : ℝ) * L
      ≤ (7 / 6 + radLossUB / (2 * (19 : ℝ) - 1)) * L + constA19) :
    L ≤ logBoundA19 := by
  have heq : (slopeLB - 2 / 3) * (19 : ℝ) * L
      - ((7 / 6 + radLossUB / (2 * (19 : ℝ) - 1)) * L + constA19)
      = gap19 * L - constA19 := by
    rw [← gap19_eq]
    ring
  unfold gap19 at heq
  unfold constA19 at heq h
  unfold logBoundA19
  linarith

/-- Branch B pure-arithmetic cutoff at `t = 19`: `L ≤ 335667 / 10000`. -/
theorem cutoff_19_branchB {L : ℝ}
    (h : (slopeLB - 2 / 3) * (19 : ℝ) * L
      ≤ (7 / 6 + radLossUB / (2 * (19 : ℝ) - 1)) * L + constB19) :
    L ≤ logBoundB19 := by
  have heq : (slopeLB - 2 / 3) * (19 : ℝ) * L
      - ((7 / 6 + radLossUB / (2 * (19 : ℝ) - 1)) * L + constB19)
      = gap19 * L - constB19 := by
    rw [← gap19_eq]
    ring
  unfold gap19 at heq
  unfold constB19 at heq h
  unfold logBoundB19
  linarith

/-- Exact numeric bound: `exp (271293 / 10000) < 610000000000` (`6.1 × 10^11`). -/
theorem exp_bound_branchA : Real.exp (271293 / 10000) < 610000000000 := by
  rw [← Real.exp_log (show (0 : ℝ) < 610000000000 by norm_num)]
  apply Real.exp_lt_exp.mpr
  have hfact : Real.log (610000000000 : ℝ)
      = 12 * Real.log 2 + Real.log 3 + 11 * Real.log 5 + Real.log (61 / 60 : ℝ) := by
    rw [show (610000000000 : ℝ) = 2 ^ 12 * 3 * 5 ^ 11 * (61 / 60) by norm_num,
      Real.log_mul (by norm_num) (by norm_num),
      Real.log_mul (by norm_num) (by norm_num),
      Real.log_mul (by norm_num) (by norm_num),
      Real.log_pow, Real.log_pow]
    norm_num
  have hrem : (1 : ℝ) / 61 ≤ Real.log (61 / 60 : ℝ) := by
    have hinv : Real.log (60 / 61 : ℝ) ≤ 60 / 61 - 1 :=
      Real.log_le_sub_one_of_pos (by norm_num)
    have hneg : Real.log (61 / 60 : ℝ) = -Real.log (60 / 61 : ℝ) := by
      rw [← Real.log_inv]
      norm_num
    linarith
  have h2 := Real.log_two_gt_d9
  have h3 := Real.log_three_gt_d9
  have h5 := Real.log_five_gt_d9
  linarith

/-- Exact numeric bound: `exp (335667 / 10000) < 380000000000000` (`3.8 × 10^14`). -/
theorem exp_bound_branchB : Real.exp (335667 / 10000) < 380000000000000 := by
  rw [← Real.exp_log (show (0 : ℝ) < 380000000000000 by norm_num)]
  apply Real.exp_lt_exp.mpr
  have hfact : Real.log (380000000000000 : ℝ)
      = 12 * Real.log 2 + Real.log 3 + 15 * Real.log 5 + Real.log (76 / 75 : ℝ) := by
    rw [show (380000000000000 : ℝ) = 2 ^ 12 * 3 * 5 ^ 15 * (76 / 75) by norm_num,
      Real.log_mul (by norm_num) (by norm_num),
      Real.log_mul (by norm_num) (by norm_num),
      Real.log_mul (by norm_num) (by norm_num),
      Real.log_pow, Real.log_pow]
    norm_num
  have hrem : (1 : ℝ) / 76 ≤ Real.log (76 / 75 : ℝ) := by
    have hinv : Real.log (75 / 76 : ℝ) ≤ 75 / 76 - 1 :=
      Real.log_le_sub_one_of_pos (by norm_num)
    have hneg : Real.log (76 / 75 : ℝ) = -Real.log (75 / 76 : ℝ) := by
      rw [← Real.log_inv]
      norm_num
    linarith
  have h2 := Real.log_two_gt_d9
  have h3 := Real.log_three_gt_d9
  have h5 := Real.log_five_gt_d9
  linarith

/-- Branch A height bound at `t = 19`: `y ≤ 610000000000` (in fact `<`). -/
theorem y_le_branchA_of_ineq {y : ℕ} (hy : 0 < y)
    (h : (slopeLB - 2 / 3) * (19 : ℝ) * Real.log y
      ≤ (7 / 6 + radLossUB / (2 * (19 : ℝ) - 1)) * Real.log y + constARaw) :
    y ≤ yBoundA19 := by
  have hlog : Real.log (y : ℝ) ≤ logBoundA19 :=
    cutoff_19_branchA (by linarith [constARaw_le])
  have hypos : (0 : ℝ) < y := by exact_mod_cast hy
  have hlt : (y : ℝ) < 610000000000 := by
    calc (y : ℝ) = Real.exp (Real.log y) := (Real.exp_log hypos).symm
      _ ≤ Real.exp (271293 / 10000) := Real.exp_le_exp.mpr hlog
      _ < 610000000000 := exp_bound_branchA
  have hnat : y < yBoundA19 := by
    unfold yBoundA19
    exact_mod_cast hlt
  exact hnat.le

/-- Branch B height bound at `t = 19`: `y ≤ 380000000000000` (in fact `<`). -/
theorem y_le_branchB_of_ineq {y : ℕ} (hy : 0 < y)
    (h : (slopeLB - 2 / 3) * (19 : ℝ) * Real.log y
      ≤ (7 / 6 + radLossUB / (2 * (19 : ℝ) - 1)) * Real.log y + constBRaw) :
    y ≤ yBoundB19 := by
  have hlog : Real.log (y : ℝ) ≤ logBoundB19 :=
    cutoff_19_branchB (by linarith [constBRaw_le])
  have hypos : (0 : ℝ) < y := by exact_mod_cast hy
  have hlt : (y : ℝ) < 380000000000000 := by
    calc (y : ℝ) = Real.exp (Real.log y) := (Real.exp_log hypos).symm
      _ ≤ Real.exp (335667 / 10000) := Real.exp_le_exp.mpr hlog
      _ < 380000000000000 := exp_bound_branchB
  have hnat : y < yBoundB19 := by
    unfold yBoundB19
    exact_mod_cast hlt
  exact hnat.le

#print axioms overhead_le_tight
#print axioms p2_rad_saving_t19
#print axioms p3_loss_exact_le_113
#print axioms p3_active_bound_t19
#print axioms constARaw_le
#print axioms constARawRounded_le
#print axioms constBRaw_le
#print axioms cutoff_19_branchA
#print axioms cutoff_19_branchB
#print axioms exp_bound_branchA
#print axioms exp_bound_branchB
#print axioms y_le_branchA_of_ineq
#print axioms y_le_branchB_of_ineq

end

end T19SpectralTightDelta
