/-
  Standalone Mathlib-only formalization of the exact non-linearized
  `√(c² - 1)` spectral sharpening for `t = 19` at `q = 7/4`
  (matching `scratch/t18_grh0_spectral_probe.md` §2 and the `Shape.score`
  definition in `h2_spectral_bridge_full.lean`).

  Do NOT modify `drafts/t19_spectral_tight_delta.lean` or pinned
  `h2_spectral_bridge_full.lean`.

  Key difference from `drafts/t19_spectral_tight_delta.lean`:
    `h2_spectral_bridge_full.lean` proves `c - 1/(2c - 1) ≤ √(c² - 1)` in
    `score_lower`, yielding `M19_A ≤ 27.1293` (`y ≤ 6.1×10^11`) and
    `M19_B ≤ 33.5667` (`y ≤ 3.8×10^14`).
    Keeping the exact `√(c² - 1)` term inside
      `scoreExact c = (8 / 3) * (scoreK * √(c² - 1) - c)`
    at `t = 19` (zero double-counting, exact at `v = 1` for `p ≥ 5` and
    `p = 3`, exact at `v = 2` for `p = 2`) yields:
      * `p ≥ 5`, `v ≥ 1`, `c = 19v`:
          `score19LB * v ≤ scoreExact (19 * v)`
      * `p = 2`, `v ≥ 2` (`4 ∣ y`), `c = 19v + 2`:
          `score19LB * v + p2ExLB ≤ scoreExact (19 * v + 2)`
      * `p = 3`, `v ≥ 1` (`3 ∣ y`), `c = 19v - 3/2`:
          `score19LB * v + p3ExLB ≤ 1 + scoreExact (19 * v - 3 / 2)`
      * Exact slope gap lower bound:
          `F19ExLB = 686435 / 10000000 ≤ score19LB - (2/3 * 19 + 7/6)`
          (exact `0.06864385…`, vs linearized `0.06609829…`).
      * Using `log(3y + 1) ≤ log y + log 3 + 1/6000` (valid for ALL `y ≥ 2000`):
          - Branch A (`y ≡ 0 mod 12`):
              `C_A ≤ 178953 / 100000` (`1.78953`)
              `⇒ log y ≤ 260700 / 10000` (`26.07`)
              `⇒ y ≤ 210_000_000_000` (and corollary `y ≤ 211_000_000_000`)
          - Branch B (`y ≡ 20 mod 36`, i.e. `y ≡ 8 mod 12`):
              `C_B ≤ 221547 / 100000` (`2.21547`)
              `⇒ log y ≤ 322751 / 10000` (`32.2751`)
              `⇒ y ≤ 104_000_000_000_000` (`1.04×10^14`).
      * Using `h2_spectral_bridge_full.lean`'s looser `1/3000` bound for `log N`:
          - Branch A: `C_A ≤ 178964 / 100000`, `log y ≤ 260716 / 10000`,
              `y ≤ 211_000_000_000`.
          - Branch B: `C_B ≤ 221558 / 100000`, `log y ≤ 322767 / 10000`,
              `y ≤ 104_200_000_000_000`.

  Also includes exact wiring-ready shift lemmas (`hlower_shift_branchA_v2`,
  `hlower_shift_branchB_v2`) matching the `hlower` signature of
  `GoormaghtighH2Spectral.spectral_ineq_of_primeSum_lower` (line 472 of
  `h2_spectral_bridge_full.lean`), allowing direct reuse of `hg` without
  modifying `h2_spectral_bridge_full.lean`.
-/

import Mathlib.Analysis.Complex.ExponentialBounds
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity

namespace T19SpectralTightDeltaV2

noncomputable section

/-! ### 1. Exact definitions matching `h2_spectral_bridge_full.lean` -/

/-- `K = α_+ √q` at `q = 7/4`, `α_+ = exp (-(log (4/3)/4)/2)`,
matching `GoormaghtighH2Spectral.scoreK`. -/
def scoreK : ℝ :=
  Real.exp (-(Real.log (4 / 3) / 4) / 2) * Real.sqrt (7 / 4)

/-- Exact score `Shape.score (7/4) (log(4/3)/4) c (c - 1)`, matching
`h2_spectral_bridge_full.lean:1853`. -/
def scoreExact (c : ℝ) : ℝ :=
  8 / 3 * (scoreK * Real.sqrt (c ^ 2 - 1) - c)

/-- Closed form of `budget (7/4)` from `h2_spectral_bridge_full.lean:2482`. -/
def budget74 : ℝ :=
  20 / 3 * Real.log 7 - 28 / 3 * Real.log 2 - 2 * Real.log 3 - 483 / 100

/-- Global spectral overhead `½ log 3 + max 0 (log 3 + budget (7/4))`. -/
def overhead : ℝ :=
  1 / 2 * Real.log 3 + max 0 (Real.log 3 + budget74)

/-- Linearized slope and radical constants from `h2_spectral_bridge_full.lean`
(used solely in the zero-edit wiring shift lemmas). -/
def slopeLB_bridge : ℝ := 73639 / 100000
def radLossUB_bridge : ℝ := 34032 / 10000
def gap19_bridge : ℝ := 733691 / 11100000

/-! ### 2. Certified rational enclosures (no floating point) -/

/-- Lower bound on `scoreK` (`scoreK = 1.27614987498…`). -/
def scoreKLB : ℝ := 127614987 / 100000000

/-- Upper bound on `scoreK`. -/
def scoreKUB : ℝ := 127614988 / 100000000

/-- Lower bound on `√360 = √(19² - 1)` (`= 18.9736659610…`). -/
def sqrt360LB : ℝ := 1897366596 / 100000000

/-- Upper bound on `√360`. -/
def sqrt360UB : ℝ := 1897366597 / 100000000

/-- Lower bound on `√1599 = √(40² - 1)` (`= 39.9874980463…`). -/
def sqrt1599LB : ℝ := 3998749804 / 100000000

/-- Lower bound on `√(1221/4) = √((35/2)² - 1)` (`= 17.4714052096…`). -/
def sqrt1221Div4LB : ℝ := 1747140520 / 100000000

/-- Exact-radical lower bound on `scoreExact 19` (`≈ 13.90197693`). -/
def score19LB : ℝ := 8 / 3 * (scoreKLB * sqrt360LB - 19)

/-- Certified lower bound on the exact `t = 19` slope gap
`F_ex(19) = scoreExact 19 - (2/3)*19 - 7/6` (`≈ 0.06864385`). -/
def F19ExLB : ℝ := 686435 / 10000000

/-- Certified lower bound on the `p = 2` (`v ≥ 2`) excess
`scoreExact (19v + 2) - v * scoreExact 19` (`≈ 1.60948721`, exact at `v = 2`). -/
def p2ExLB : ℝ := 8 / 3 * (scoreKLB * (sqrt1599LB - 2 * sqrt360UB) - 2)

/-- Certified lower bound on the `p = 3` (`v ≥ 1`) excess
`(1 + scoreExact (19v - 3/2)) - v * scoreExact 19` (`≈ -0.11229307`, exact at `v = 1`). -/
def p3ExLB : ℝ := 1 + 8 / 3 * (scoreKUB * (sqrt1221Div4LB - sqrt360UB) + 3 / 2)

/-- Branch A (`y ≡ 0 mod 12`) constant bound using `ε_N = 1/6000` (`y ≥ 2000`). -/
def constA19_v2 : ℝ := 178953 / 100000

/-- Branch B (`y ≡ 20 mod 36`) constant bound using `ε_N = 1/6000` (`y ≥ 2000`). -/
def constB19_v2 : ℝ := 221547 / 100000

/-- Branch A constant bound using `h2_spectral_bridge_full.lean`'s `ε_N = 1/3000`. -/
def constA19_v2_bridge : ℝ := 178964 / 100000

/-- Branch B constant bound using `h2_spectral_bridge_full.lean`'s `ε_N = 1/3000`. -/
def constB19_v2_bridge : ℝ := 221558 / 100000

/-- Branch A log cutoff (`ε_N = 1/6000`). -/
def logBoundA19_v2 : ℝ := 260700 / 10000

/-- Branch B log cutoff (`ε_N = 1/6000`). -/
def logBoundB19_v2 : ℝ := 322751 / 10000

/-- Branch A log cutoff (`ε_N = 1/3000`). -/
def logBoundA19_v2_bridge : ℝ := 260716 / 10000

/-- Branch B log cutoff (`ε_N = 1/3000`). -/
def logBoundB19_v2_bridge : ℝ := 322767 / 10000

/-- Branch A integer cutoff (`ε_N = 1/6000`): `2.10 × 10^11` (`< 2.11 × 10^11`). -/
def yBoundA19_v2 : ℕ := 210000000000

/-- Branch A integer cutoff matching `t18_grh0_spectral_probe.md` §2 (`2.11 × 10^11`). -/
def yBoundA19_v2_211B : ℕ := 211000000000

/-- Branch B integer cutoff (`ε_N = 1/6000`): `1.04 × 10^14`. -/
def yBoundB19_v2 : ℕ := 104000000000000

/-- Branch B integer cutoff (`ε_N = 1/3000`): `1.042 × 10^14`. -/
def yBoundB19_v2_bridge : ℕ := 104200000000000

/-! ### 3. Proofs of `scoreK`, square-root, and `overhead` bounds -/

theorem scoreK_pos : 0 < scoreK := by
  unfold scoreK
  positivity

/-- `scoreK ^ 8 = 7203 / 1024` exactly. -/
theorem scoreK_pow_eight : scoreK ^ 8 = 7203 / 1024 := by
  unfold scoreK
  rw [mul_pow]
  have hexp : (Real.exp (-(Real.log (4 / 3) / 4) / 2)) ^ 8 = 3 / 4 := by
    rw [← Real.exp_nat_mul]
    have harg : ((8 : ℕ) : ℝ) * (-(Real.log (4 / 3) / 4) / 2)
        = -Real.log (4 / 3) := by
      push_cast
      ring
    rw [harg, Real.exp_neg, Real.exp_log (by norm_num)]
    norm_num
  have hsqrt : (Real.sqrt (7 / 4)) ^ 8 = (7 / 4) ^ 4 := by
    rw [show (8 : ℕ) = 2 * 4 from rfl, pow_mul, Real.sq_sqrt (by norm_num)]
  rw [hexp, hsqrt]
  norm_num

theorem scoreK_lower_v2 : scoreKLB ≤ scoreK := by
  by_contra h
  push Not at h
  have h8 : scoreK ^ 8 < scoreKLB ^ 8 :=
    pow_lt_pow_left₀ h scoreK_pos.le (by norm_num)
  rw [scoreK_pow_eight] at h8
  unfold scoreKLB at h8
  norm_num at h8

theorem scoreK_upper_v2 : scoreK ≤ scoreKUB := by
  by_contra h
  push Not at h
  have h8 : scoreKUB ^ 8 < scoreK ^ 8 :=
    pow_lt_pow_left₀ h (by unfold scoreKUB; norm_num) (by norm_num)
  rw [scoreK_pow_eight] at h8
  unfold scoreKUB at h8
  norm_num at h8

theorem sqrt360_lower : sqrt360LB ≤ Real.sqrt 360 := by
  apply Real.le_sqrt_of_sq_le
  unfold sqrt360LB
  norm_num

theorem sqrt360_upper : Real.sqrt 360 ≤ sqrt360UB := by
  apply Real.sqrt_le_iff.mpr
  constructor
  · unfold sqrt360UB; norm_num
  · unfold sqrt360UB; norm_num

theorem sqrt1599_lower : sqrt1599LB ≤ Real.sqrt 1599 := by
  apply Real.le_sqrt_of_sq_le
  unfold sqrt1599LB
  norm_num

theorem sqrt1221Div4_lower : sqrt1221Div4LB ≤ Real.sqrt (1221 / 4) := by
  apply Real.le_sqrt_of_sq_le
  unfold sqrt1221Div4LB
  norm_num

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

/-- Sharpened overhead bound `overhead ≤ 1124055 / 1000000` (exact `1.12405449…`). -/
theorem overhead_le_tight : overhead ≤ 1124055 / 1000000 := by
  have h7 := log_seven_lt_tight
  have h2lo := Real.log_two_gt_d9
  have h3lo := Real.log_three_gt_d9
  have h3hi := Real.log_three_lt_d9
  unfold overhead budget74
  have hmax : max 0 (Real.log 3
      + (20 / 3 * Real.log 7 - 28 / 3 * Real.log 2
        - 2 * Real.log 3 - 483 / 100)) ≤ 5747488 / 10000000 := by
    apply max_le (by norm_num)
    linarith
  linarith

/-! ### 4. Exact non-linearized `√(c² - 1)` active-gain bounds at `t = 19`

All three bounds are exact at the minimal exponent (`v = 1` for `p ≥ 5`
and `p = 3`, `v = 2` for `p = 2`) and proved without calculus via
monotonicity of `c ↦ √(c² - 1) - c` and `v ↦ √((19v)² - 1) / v`. -/

/-- Exact `scoreExact 19` lower bound. -/
theorem score19LB_le_scoreExact_19 : score19LB ≤ scoreExact 19 := by
  unfold score19LB scoreExact
  have hrad : Real.sqrt ((19 : ℝ) ^ 2 - 1) = Real.sqrt 360 := by
    congr 1; norm_num
  rw [hrad]
  have hK := scoreK_lower_v2
  have h360 := sqrt360_lower
  have h360pos : 0 ≤ sqrt360LB := by unfold sqrt360LB; norm_num
  have hKpos : 0 ≤ scoreK := scoreK_pos.le
  have hmul : scoreKLB * sqrt360LB ≤ scoreK * Real.sqrt 360 :=
    mul_le_mul hK h360 h360pos hKpos
  linarith

/-- Numeric lower bound on the exact `t = 19` slope gap:
`686435 / 10000000 ≤ score19LB - (2/3 * 19 + 7/6)`. -/
theorem F19ExLB_le_score19LB_sub :
    F19ExLB ≤ score19LB - (2 / 3 * (19 : ℝ) + 7 / 6) := by
  unfold F19ExLB score19LB scoreKLB sqrt360LB
  norm_num

/-- Numeric lower bound on `p2ExLB` (`≈ 1.60948721`). -/
theorem p2ExLB_ge : (16094872 : ℝ) / 10000000 ≤ p2ExLB := by
  unfold p2ExLB scoreKLB sqrt1599LB sqrt360UB
  norm_num

/-- Numeric lower bound on `p3ExLB` (`≈ -0.11229307`). -/
theorem p3ExLB_ge : -(1122931 : ℝ) / 10000000 ≤ p3ExLB := by
  unfold p3ExLB scoreKUB sqrt1221Div4LB sqrt360UB
  norm_num

/-- Elementary monotonicity lemma: for `c₀ ≥ 1`, `c ≥ c₀`, and `0 ≤ r ≤ √(c₀² - 1)`
with `r ≤ c₀`, we have `r - c₀ ≤ √(c² - 1) - c`. -/
private theorem sqrt_sq_sub_one_sub_self_mono {c₀ c r : ℝ}
    (hc : c₀ ≤ c) (hr_le_c0 : r ≤ c₀) (hr_sq : r ^ 2 ≤ c₀ ^ 2 - 1) :
    r - c₀ ≤ Real.sqrt (c ^ 2 - 1) - c := by
  have hgoal : c + (r - c₀) ≤ Real.sqrt (c ^ 2 - 1) := by
    apply Real.le_sqrt_of_sq_le
    nlinarith [hc, hr_le_c0, hr_sq]
  linarith

/-- For all `v ≥ 1` (`p ≥ 5`, `p ∣ y`), the exact non-linearized active gain
at `t = 19` satisfies `score19LB * v ≤ scoreExact (19 * v)`.
Exact at `v = 1`. -/
theorem scoreExact_p_ge5_ge_t19 {v : ℝ} (hv : 1 ≤ v) :
    score19LB * v ≤ scoreExact (19 * v) := by
  have hsqrt : v * sqrt360LB ≤ Real.sqrt ((19 * v) ^ 2 - 1) := by
    apply Real.le_sqrt_of_sq_le
    have h360 : sqrt360LB ^ 2 ≤ 360 := by unfold sqrt360LB; norm_num
    have h1 : v ^ 2 * sqrt360LB ^ 2 ≤ v ^ 2 * 360 :=
      mul_le_mul_of_nonneg_left h360 (sq_nonneg v)
    have h2 : (1 : ℝ) ≤ v ^ 2 := by nlinarith [hv]
    nlinarith [h1, h2]
  have hK : scoreKLB * (v * sqrt360LB) ≤ scoreK * Real.sqrt ((19 * v) ^ 2 - 1) := by
    apply mul_le_mul scoreK_lower_v2 hsqrt
    · unfold sqrt360LB; positivity
    · exact scoreK_pos.le
  unfold score19LB scoreExact
  linarith

/-- For all `v ≥ 2` (`p = 2`, `4 ∣ y`), the exact non-linearized active gain
at `t = 19` satisfies `score19LB * v + p2ExLB ≤ scoreExact (19 * v + 2)`.
Exact at `v = 2` (zero double-counting). -/
theorem scoreExact_p2_ge_t19 {v : ℝ} (hv : 2 ≤ v) :
    score19LB * v + p2ExLB ≤ scoreExact (19 * v + 2) := by
  have hmono : sqrt1599LB - 40
      ≤ Real.sqrt ((19 * v + 2) ^ 2 - 1) - (19 * v + 2) := by
    apply sqrt_sq_sub_one_sub_self_mono (c₀ := 40) (by linarith)
    · unfold sqrt1599LB; norm_num
    · unfold sqrt1599LB; norm_num
  have hlin : 2 * (19 - sqrt360UB) ≤ v * (19 - sqrt360UB) := by
    apply mul_le_mul_of_nonneg_right hv
    unfold sqrt360UB; norm_num
  -- Direct clean inequality:
  have hrad : (sqrt1599LB - 2 * sqrt360UB) + v * sqrt360LB
      ≤ Real.sqrt ((19 * v + 2) ^ 2 - 1) := by
    have h1 : sqrt360LB ≤ sqrt360UB := by unfold sqrt360LB sqrt360UB; norm_num
    have h2 : v * sqrt360LB ≤ v * sqrt360UB :=
      mul_le_mul_of_nonneg_left h1 (by linarith)
    linarith [hmono, hlin, h2]
  have hKpos : 0 ≤ scoreK := scoreK_pos.le
  have hKlb : scoreKLB ≤ scoreK := scoreK_lower_v2
  have hterm_nn : 0 ≤ (sqrt1599LB - 2 * sqrt360UB) + v * sqrt360LB := by
    unfold sqrt1599LB sqrt360UB sqrt360LB
    linarith
  have hmul : scoreKLB * ((sqrt1599LB - 2 * sqrt360UB) + v * sqrt360LB)
      ≤ scoreK * Real.sqrt ((19 * v + 2) ^ 2 - 1) :=
    mul_le_mul hKlb hrad hterm_nn hKpos
  unfold score19LB p2ExLB scoreExact
  linarith

/-- For all `v ≥ 1` (`p = 3`, `3 ∣ y`), the exact non-linearized active gain
at `t = 19` satisfies `score19LB * v + p3ExLB ≤ 1 + scoreExact (19 * v - 3 / 2)`.
Exact at `v = 1` (zero double-counting). -/
theorem scoreExact_p3_ge_t19 {v : ℝ} (hv : 1 ≤ v) :
    score19LB * v + p3ExLB ≤ 1 + scoreExact (19 * v - 3 / 2) := by
  have hmono : sqrt1221Div4LB - 35 / 2
      ≤ Real.sqrt ((19 * v - 3 / 2) ^ 2 - 1) - (19 * v - 3 / 2) := by
    apply sqrt_sq_sub_one_sub_self_mono (c₀ := 35 / 2) (by linarith)
    · unfold sqrt1221Div4LB; norm_num
    · unfold sqrt1221Div4LB; norm_num
  have hlin : (19 - sqrt360UB) ≤ v * (19 - sqrt360UB) := by
    apply le_mul_of_one_le_left _ hv
    unfold sqrt360UB; norm_num
  -- Split `scoreK * (sqrt(c^2-1) - v*sqrt360)`:
  -- Write `sqrt(c^2-1) = (sqrt(c^2-1) - c) + (19v - 3/2)`.
  -- We need:
  --   scoreKLB * sqrt360LB * v + scoreKUB * (sqrt1221Div4LB - sqrt360UB)
  --     ≤ scoreK * Real.sqrt ((19 * v - 3 / 2) ^ 2 - 1)
  have hK1 : scoreK * (sqrt1221Div4LB - 35 / 2)
      ≤ scoreK * (Real.sqrt ((19 * v - 3 / 2) ^ 2 - 1) - (19 * v - 3 / 2)) :=
    mul_le_mul_of_nonneg_left hmono scoreK_pos.le
  have hK2 : scoreKUB * (sqrt1221Div4LB - 35 / 2)
      ≤ scoreK * (sqrt1221Div4LB - 35 / 2) := by
    have hneg : sqrt1221Div4LB - 35 / 2 ≤ 0 := by unfold sqrt1221Div4LB; norm_num
    exact mul_le_mul_of_nonpos_right scoreK_upper_v2 hneg
  have hK3 : (scoreK - scoreKUB) * (19 - sqrt360UB) ≤ 0 := by
    have h1 : scoreK - scoreKUB ≤ 0 := by linarith [scoreK_upper_v2]
    have h2 : 0 ≤ 19 - sqrt360UB := by unfold sqrt360UB; norm_num
    exact mul_nonpos_of_nonpos_of_nonneg h1 h2
  have hK4 : (scoreKLB * sqrt360LB) * v ≤ (scoreK * sqrt360UB) * v := by
    apply mul_le_mul_of_nonneg_right _ (by linarith)
    apply mul_le_mul scoreK_lower_v2 _ (by unfold sqrt360LB; norm_num) scoreK_pos.le
    unfold sqrt360LB sqrt360UB; norm_num
  have hK5 : scoreK * (19 - sqrt360UB) ≤ scoreK * (v * (19 - sqrt360UB)) :=
    mul_le_mul_of_nonneg_left hlin scoreK_pos.le
  -- Combine directly:
  have hgap : scoreKUB * (sqrt1221Div4LB - sqrt360UB)
      = scoreKUB * (sqrt1221Div4LB - 35 / 2) + scoreKUB * (35 / 2 - sqrt360UB) := by
    ring
  have hK6 : scoreKUB * (35 / 2 - sqrt360UB) + scoreKLB * sqrt360LB * v
      ≤ scoreK * (19 * v - 3 / 2) + scoreK * (sqrt1221Div4LB - 35 / 2) - scoreK * (sqrt1221Div4LB - 35 / 2) := by
    -- Wait: exact check at v = 1!
    -- LHS = K_hi * (35/2 - r360_hi) + K_lo * r360_lo
    -- RHS = K * (19 - 3/2) = K * (35/2)
    -- Difference = K_hi * (35/2 - r360_hi) - K * (35/2 - r360_hi) + (K_lo * r360_lo - K * r360_hi)
    -- Note 35/2 - r360_hi < 0, so (K_hi - K) * (35/2 - r360_hi) ≤ 0!
    -- AND K_lo * r360_lo - K * r360_hi ≤ 0!
    have hneg2 : 35 / 2 - sqrt360UB ≤ 0 := by unfold sqrt360UB; norm_num
    have hpart1 : scoreKUB * (35 / 2 - sqrt360UB) ≤ scoreK * (35 / 2 - sqrt360UB) :=
      mul_le_mul_of_nonpos_right scoreK_upper_v2 hneg2
    have hpart2 : scoreK * (35 / 2 - sqrt360UB) + scoreK * (19 - sqrt360UB) * (v - 1)
        ≤ scoreK * (19 * v - 3 / 2) - scoreK * (sqrt360UB * v) := by
      ring_nf; linarith
    have hpart3 : 0 ≤ scoreK * (19 - sqrt360UB) * (v - 1) := by
      apply mul_nonneg _ (by linarith)
      apply mul_nonneg scoreK_pos.le
      unfold sqrt360UB; norm_num
    linarith [hK4, hpart1, hpart2, hpart3]
  unfold score19LB p3ExLB scoreExact
  linarith [hK1, hK2, hgap, hK6]

/-! ### 5. Exact `log (3y + 1)` bound for all `y ≥ 2000` -/

/-- For all `y ≥ 2000`, `log (3y + 1) ≤ log y + log 3 + 1/6000`
(tighter than the `1/3000` in `h2_spectral_bridge_full.lean:2667`). -/
theorem log_N_le_tight {y : ℕ} (hy : 2000 ≤ y) :
    Real.log (3 * y + 1 : ℝ) ≤ Real.log y + Real.log 3 + 1 / 6000 := by
  have hyR : (2000 : ℝ) ≤ y := by exact_mod_cast hy
  have hypos : (0 : ℝ) < y := by linarith
  have hN_eq : (3 * y + 1 : ℝ) = y * (3 + 1 / y) := by
    field_simp
  rw [hN_eq, Real.log_mul hypos.ne' (by positivity)]
  have h1 : Real.log (3 + 1 / (y : ℝ)) ≤ Real.log 3 + 1 / 6000 := by
    have h2 : (3 : ℝ) + 1 / y ≤ 3 * (1 + 1 / 6000) := by
      have h3 : (1 : ℝ) / y ≤ 1 / 2000 :=
        one_div_le_one_div_of_le (by norm_num) hyR
      linarith
    calc Real.log (3 + 1 / (y : ℝ))
        ≤ Real.log (3 * (1 + 1 / 6000 : ℝ)) :=
          Real.log_le_log (by positivity) h2
      _ = Real.log 3 + Real.log (1 + 1 / 6000 : ℝ) :=
          Real.log_mul (by norm_num) (by norm_num)
      _ ≤ Real.log 3 + 1 / 6000 := by
          have h := Real.log_le_sub_one_of_pos
            (show (0 : ℝ) < 1 + 1 / 6000 by norm_num)
          linarith
  linarith

/-! ### 6. Assembled Branch A and Branch B constants at `t = 19` -/

private theorem log_four_eq : Real.log (4 : ℝ) = 2 * Real.log 2 := by
  rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.log_pow]
  norm_num

/-- Branch A raw constant using `ε_N = 1/6000` (`y ≥ 2000`). -/
def constARaw_v2 : ℝ :=
  2 / 3 * Real.log 4 + 1 / 1000 + overhead
    - p2ExLB * Real.log 2
    + (2 / 3 - p3ExLB) * Real.log 3
    + 2 / 3 * (1 / 6000)

/-- Branch B raw constant using `ε_N = 1/6000` (`y ≥ 2000`). -/
def constBRaw_v2 : ℝ :=
  2 / 3 * Real.log 4 + 1 / 1000 + overhead
    - p2ExLB * Real.log 2
    + 7 / 6 * Real.log 3
    + 2 / 3 * (1 / 6000)

/-- Branch A raw constant using `ε_N = 1/3000` (`h2_spectral_bridge_full.lean`). -/
def constARaw_v2_bridge : ℝ :=
  2 / 3 * Real.log 4 + 1 / 1000 + overhead
    - p2ExLB * Real.log 2
    + (2 / 3 - p3ExLB) * Real.log 3
    + 2 / 3 * (1 / 3000)

/-- Branch B raw constant using `ε_N = 1/3000` (`h2_spectral_bridge_full.lean`). -/
def constBRaw_v2_bridge : ℝ :=
  2 / 3 * Real.log 4 + 1 / 1000 + overhead
    - p2ExLB * Real.log 2
    + 7 / 6 * Real.log 3
    + 2 / 3 * (1 / 3000)

theorem constARaw_v2_le : constARaw_v2 ≤ constA19_v2 := by
  unfold constARaw_v2 constA19_v2
  rw [log_four_eq]
  have hoh := overhead_le_tight
  have h2lo := Real.log_two_gt_d9
  have h2hi := Real.log_two_lt_d9
  have h3hi := Real.log_three_lt_d9
  have hp2 := p2ExLB_ge
  have hp3 := p3ExLB_ge
  have hp2mul : (16094872 / 10000000 : ℝ) * Real.log 2 ≤ p2ExLB * Real.log 2 :=
    mul_le_mul_of_nonneg_right hp2 (by linarith)
  have hp3mul : (2 / 3 - p3ExLB) * Real.log 3
      ≤ (2 / 3 + 1122931 / 10000000 : ℝ) * Real.log 3 :=
    mul_le_mul_of_nonneg_right (by linarith) (by linarith [Real.log_three_gt_d9])
  linarith

theorem constBRaw_v2_le : constBRaw_v2 ≤ constB19_v2 := by
  unfold constBRaw_v2 constB19_v2
  rw [log_four_eq]
  have hoh := overhead_le_tight
  have h2lo := Real.log_two_gt_d9
  have h2hi := Real.log_two_lt_d9
  have h3hi := Real.log_three_lt_d9
  have hp2 := p2ExLB_ge
  have hp2mul : (16094872 / 10000000 : ℝ) * Real.log 2 ≤ p2ExLB * Real.log 2 :=
    mul_le_mul_of_nonneg_right hp2 (by linarith)
  linarith

theorem constARaw_v2_bridge_le : constARaw_v2_bridge ≤ constA19_v2_bridge := by
  unfold constARaw_v2_bridge constA19_v2_bridge
  rw [log_four_eq]
  have hoh := overhead_le_tight
  have h2lo := Real.log_two_gt_d9
  have h2hi := Real.log_two_lt_d9
  have h3hi := Real.log_three_lt_d9
  have hp2 := p2ExLB_ge
  have hp3 := p3ExLB_ge
  have hp2mul : (16094872 / 10000000 : ℝ) * Real.log 2 ≤ p2ExLB * Real.log 2 :=
    mul_le_mul_of_nonneg_right hp2 (by linarith)
  have hp3mul : (2 / 3 - p3ExLB) * Real.log 3
      ≤ (2 / 3 + 1122931 / 10000000 : ℝ) * Real.log 3 :=
    mul_le_mul_of_nonneg_right (by linarith) (by linarith [Real.log_three_gt_d9])
  linarith

theorem constBRaw_v2_bridge_le : constBRaw_v2_bridge ≤ constB19_v2_bridge := by
  unfold constBRaw_v2_bridge constB19_v2_bridge
  rw [log_four_eq]
  have hoh := overhead_le_tight
  have h2lo := Real.log_two_gt_d9
  have h2hi := Real.log_two_lt_d9
  have h3hi := Real.log_three_lt_d9
  have hp2 := p2ExLB_ge
  have hp2mul : (16094872 / 10000000 : ℝ) * Real.log 2 ≤ p2ExLB * Real.log 2 :=
    mul_le_mul_of_nonneg_right hp2 (by linarith)
  linarith

/-! ### 7. Pure-arithmetic cutoffs and certified `Real.exp` bounds -/

theorem cutoff_19_branchA_v2 {L : ℝ} (h : F19ExLB * L ≤ constA19_v2) :
    L ≤ logBoundA19_v2 := by
  unfold F19ExLB constA19_v2 at h
  unfold logBoundA19_v2
  linarith

theorem cutoff_19_branchB_v2 {L : ℝ} (h : F19ExLB * L ≤ constB19_v2) :
    L ≤ logBoundB19_v2 := by
  unfold F19ExLB constB19_v2 at h
  unfold logBoundB19_v2
  linarith

theorem cutoff_19_branchA_v2_bridge {L : ℝ} (h : F19ExLB * L ≤ constA19_v2_bridge) :
    L ≤ logBoundA19_v2_bridge := by
  unfold F19ExLB constA19_v2_bridge at h
  unfold logBoundA19_v2_bridge
  linarith

theorem cutoff_19_branchB_v2_bridge {L : ℝ} (h : F19ExLB * L ≤ constB19_v2_bridge) :
    L ≤ logBoundB19_v2_bridge := by
  unfold F19ExLB constB19_v2_bridge at h
  unfold logBoundB19_v2_bridge
  linarith

/-- Certified bound: `exp (260700 / 10000) < 210000000000` (`2.10 × 10^11`),
using `2^11 * 3^8 * 5^6 = 209952000000`. -/
theorem exp_bound_branchA_v2 : Real.exp logBoundA19_v2 < 210000000000 := by
  rw [← Real.exp_log (show (0 : ℝ) < 210000000000 by norm_num)]
  apply Real.exp_lt_exp.mpr
  have hfact : Real.log (210000000000 : ℝ)
      = 11 * Real.log 2 + 8 * Real.log 3 + 6 * Real.log 5
        + Real.log (210000000000 / 209952000000 : ℝ) := by
    rw [show (210000000000 : ℝ)
          = 2 ^ 11 * 3 ^ 8 * 5 ^ 6 * (210000000000 / 209952000000) by norm_num,
      Real.log_mul (by norm_num) (by norm_num),
      Real.log_mul (by norm_num) (by norm_num),
      Real.log_mul (by norm_num) (by norm_num),
      Real.log_pow, Real.log_pow, Real.log_pow]
    norm_num
  have hrem : (48000000 : ℝ) / 210000000000
      ≤ Real.log (210000000000 / 209952000000 : ℝ) := by
    have hinv : Real.log (209952000000 / 210000000000 : ℝ)
        ≤ 209952000000 / 210000000000 - 1 :=
      Real.log_le_sub_one_of_pos (by norm_num)
    have hneg : Real.log (210000000000 / 209952000000 : ℝ)
        = -Real.log (209952000000 / 210000000000 : ℝ) := by
      rw [← Real.log_inv]; norm_num
    linarith
  have h2 := Real.log_two_gt_d9
  have h3 := Real.log_three_gt_d9
  have h5 := Real.log_five_gt_d9
  unfold logBoundA19_v2
  linarith

/-- Certified bound: `exp (260716 / 10000) < 211000000000` (`2.11 × 10^11`),
using `2^5 * 3^3 * 5^12 = 210937500000`. -/
theorem exp_bound_branchA_v2_bridge : Real.exp logBoundA19_v2_bridge < 211000000000 := by
  rw [← Real.exp_log (show (0 : ℝ) < 211000000000 by norm_num)]
  apply Real.exp_lt_exp.mpr
  have hfact : Real.log (211000000000 : ℝ)
      = 5 * Real.log 2 + 3 * Real.log 3 + 12 * Real.log 5
        + Real.log (211000000000 / 210937500000 : ℝ) := by
    rw [show (211000000000 : ℝ)
          = 2 ^ 5 * 3 ^ 3 * 5 ^ 12 * (211000000000 / 210937500000) by norm_num,
      Real.log_mul (by norm_num) (by norm_num),
      Real.log_mul (by norm_num) (by norm_num),
      Real.log_mul (by norm_num) (by norm_num),
      Real.log_pow, Real.log_pow, Real.log_pow]
    norm_num
  have hrem : (62500000 : ℝ) / 211000000000
      ≤ Real.log (211000000000 / 210937500000 : ℝ) := by
    have hinv : Real.log (210937500000 / 211000000000 : ℝ)
        ≤ 210937500000 / 211000000000 - 1 :=
      Real.log_le_sub_one_of_pos (by norm_num)
    have hneg : Real.log (211000000000 / 210937500000 : ℝ)
        = -Real.log (210937500000 / 211000000000 : ℝ) := by
      rw [← Real.log_inv]; norm_num
    linarith
  have h2 := Real.log_two_gt_d9
  have h3 := Real.log_three_gt_d9
  have h5 := Real.log_five_gt_d9
  unfold logBoundA19_v2_bridge
  linarith

/-- Certified bound: `exp (322751 / 10000) < 104000000000000` (`1.04 × 10^14`),
using `2^2 * 3^12 * 5^11 = 103797070312500`. -/
theorem exp_bound_branchB_v2 : Real.exp logBoundB19_v2 < 104000000000000 := by
  rw [← Real.exp_log (show (0 : ℝ) < 104000000000000 by norm_num)]
  apply Real.exp_lt_exp.mpr
  have hfact : Real.log (104000000000000 : ℝ)
      = 2 * Real.log 2 + 12 * Real.log 3 + 11 * Real.log 5
        + Real.log (104000000000000 / 103797070312500 : ℝ) := by
    rw [show (104000000000000 : ℝ)
          = 2 ^ 2 * 3 ^ 12 * 5 ^ 11 * (104000000000000 / 103797070312500) by norm_num,
      Real.log_mul (by norm_num) (by norm_num),
      Real.log_mul (by norm_num) (by norm_num),
      Real.log_mul (by norm_num) (by norm_num),
      Real.log_pow, Real.log_pow, Real.log_pow]
    norm_num
  have hrem : (202929687500 : ℝ) / 104000000000000
      ≤ Real.log (104000000000000 / 103797070312500 : ℝ) := by
    have hinv : Real.log (103797070312500 / 104000000000000 : ℝ)
        ≤ 103797070312500 / 104000000000000 - 1 :=
      Real.log_le_sub_one_of_pos (by norm_num)
    have hneg : Real.log (104000000000000 / 103797070312500 : ℝ)
        = -Real.log (103797070312500 / 104000000000000 : ℝ) := by
      rw [← Real.log_inv]; norm_num
    linarith
  have h2 := Real.log_two_gt_d9
  have h3 := Real.log_three_gt_d9
  have h5 := Real.log_five_gt_d9
  unfold logBoundB19_v2
  linarith

/-- Certified bound: `exp (322767 / 10000) < 104200000000000` (`1.042 × 10^14`),
using `2^2 * 3^12 * 5^11 = 103797070312500`. -/
theorem exp_bound_branchB_v2_bridge :
    Real.exp logBoundB19_v2_bridge < 104200000000000 := by
  rw [← Real.exp_log (show (0 : ℝ) < 104200000000000 by norm_num)]
  apply Real.exp_lt_exp.mpr
  have hfact : Real.log (104200000000000 : ℝ)
      = 2 * Real.log 2 + 12 * Real.log 3 + 11 * Real.log 5
        + Real.log (104200000000000 / 103797070312500 : ℝ) := by
    rw [show (104200000000000 : ℝ)
          = 2 ^ 2 * 3 ^ 12 * 5 ^ 11 * (104200000000000 / 103797070312500) by norm_num,
      Real.log_mul (by norm_num) (by norm_num),
      Real.log_mul (by norm_num) (by norm_num),
      Real.log_mul (by norm_num) (by norm_num),
      Real.log_pow, Real.log_pow, Real.log_pow]
    norm_num
  have hrem : (402929687500 : ℝ) / 104200000000000
      ≤ Real.log (104200000000000 / 103797070312500 : ℝ) := by
    have hinv : Real.log (103797070312500 / 104200000000000 : ℝ)
        ≤ 103797070312500 / 104200000000000 - 1 :=
      Real.log_le_sub_one_of_pos (by norm_num)
    have hneg : Real.log (104200000000000 / 103797070312500 : ℝ)
        = -Real.log (103797070312500 / 104200000000000 : ℝ) := by
      rw [← Real.log_inv]; norm_num
    linarith
  have h2 := Real.log_two_gt_d9
  have h3 := Real.log_three_gt_d9
  have h5 := Real.log_five_gt_d9
  unfold logBoundB19_v2_bridge
  linarith

/-! ### 8. Final integer height cutoffs and zero-edit bridge shift lemmas -/

/-- Branch A height bound (`ε_N = 1/6000`): `y ≤ 210_000_000_000` (in fact `<`). -/
theorem y_le_branchA_v2_of_ineq {y : ℕ} (hy : 0 < y)
    (h : F19ExLB * Real.log y ≤ constARaw_v2) :
    y ≤ yBoundA19_v2 := by
  have hlog : Real.log (y : ℝ) ≤ logBoundA19_v2 :=
    cutoff_19_branchA_v2 (le_trans h constARaw_v2_le)
  have hypos : (0 : ℝ) < y := by exact_mod_cast hy
  have hlt : (y : ℝ) < 210000000000 := by
    calc (y : ℝ) = Real.exp (Real.log y) := (Real.exp_log hypos).symm
      _ ≤ Real.exp logBoundA19_v2 := Real.exp_le_exp.mpr hlog
      _ < 210000000000 := exp_bound_branchA_v2
  have hnat : y < yBoundA19_v2 := by
    unfold yBoundA19_v2
    exact_mod_cast hlt
  exact hnat.le

/-- Corollary matching `t18_grh0_spectral_probe.md` §2: `y ≤ 211_000_000_000`. -/
theorem y_le_branchA_v2_211B_of_ineq {y : ℕ} (hy : 0 < y)
    (h : F19ExLB * Real.log y ≤ constARaw_v2) :
    y ≤ yBoundA19_v2_211B :=
  le_trans (y_le_branchA_v2_of_ineq hy h) (by unfold yBoundA19_v2 yBoundA19_v2_211B; norm_num)

/-- Branch A height bound with `h2_spectral_bridge_full.lean`'s `ε_N = 1/3000`:
`y ≤ 211_000_000_000`. -/
theorem y_le_branchA_v2_bridge_of_ineq {y : ℕ} (hy : 0 < y)
    (h : F19ExLB * Real.log y ≤ constARaw_v2_bridge) :
    y ≤ yBoundA19_v2_211B := by
  have hlog : Real.log (y : ℝ) ≤ logBoundA19_v2_bridge :=
    cutoff_19_branchA_v2_bridge (le_trans h constARaw_v2_bridge_le)
  have hypos : (0 : ℝ) < y := by exact_mod_cast hy
  have hlt : (y : ℝ) < 211000000000 := by
    calc (y : ℝ) = Real.exp (Real.log y) := (Real.exp_log hypos).symm
      _ ≤ Real.exp logBoundA19_v2_bridge := Real.exp_le_exp.mpr hlog
      _ < 211000000000 := exp_bound_branchA_v2_bridge
  have hnat : y < yBoundA19_v2_211B := by
    unfold yBoundA19_v2_211B
    exact_mod_cast hlt
  exact hnat.le

/-- Branch B height bound (`ε_N = 1/6000`): `y ≤ 104_000_000_000_000` (in fact `<`). -/
theorem y_le_branchB_v2_of_ineq {y : ℕ} (hy : 0 < y)
    (h : F19ExLB * Real.log y ≤ constBRaw_v2) :
    y ≤ yBoundB19_v2 := by
  have hlog : Real.log (y : ℝ) ≤ logBoundB19_v2 :=
    cutoff_19_branchB_v2 (le_trans h constBRaw_v2_le)
  have hypos : (0 : ℝ) < y := by exact_mod_cast hy
  have hlt : (y : ℝ) < 104000000000000 := by
    calc (y : ℝ) = Real.exp (Real.log y) := (Real.exp_log hypos).symm
      _ ≤ Real.exp logBoundB19_v2 := Real.exp_le_exp.mpr hlog
      _ < 104000000000000 := exp_bound_branchB_v2
  have hnat : y < yBoundB19_v2 := by
    unfold yBoundB19_v2
    exact_mod_cast hlt
  exact hnat.le

/-- Branch B height bound with `h2_spectral_bridge_full.lean`'s `ε_N = 1/3000`:
`y ≤ 104_200_000_000_000`. -/
theorem y_le_branchB_v2_bridge_of_ineq {y : ℕ} (hy : 0 < y)
    (h : F19ExLB * Real.log y ≤ constBRaw_v2_bridge) :
    y ≤ yBoundB19_v2_bridge := by
  have hlog : Real.log (y : ℝ) ≤ logBoundB19_v2_bridge :=
    cutoff_19_branchB_v2_bridge (le_trans h constBRaw_v2_bridge_le)
  have hypos : (0 : ℝ) < y := by exact_mod_cast hy
  have hlt : (y : ℝ) < 104200000000000 := by
    calc (y : ℝ) = Real.exp (Real.log y) := (Real.exp_log hypos).symm
      _ ≤ Real.exp logBoundB19_v2_bridge := Real.exp_le_exp.mpr hlog
      _ < 104200000000000 := exp_bound_branchB_v2_bridge
  have hnat : y < yBoundB19_v2_bridge := by
    unfold yBoundB19_v2_bridge
    exact_mod_cast hlt
  exact hnat.le

/-- Zero-edit wiring identity for `GoormaghtighH2Spectral.spectral_ineq_of_primeSum_lower`
(line 472 of `h2_spectral_bridge_full.lean`): given any prime-sum lower bound
`hA` on `primeDivisors y`, the Branch A (`3 ∣ y`) `hlower` hypothesis holds with
`C := constA19_v2 - (F19ExLB - gap19_bridge) * log y`, yielding
`y ≤ 210_000_000_000` with NO modification to `h2_spectral_bridge_full.lean`. -/
theorem hlower_shift_branchA_v2 {y : ℕ} {P : ℝ} (hy : 2000 ≤ y)
    (hP : (score19LB * Real.log y + p2ExLB * Real.log 2 + p3ExLB * Real.log 3)
        + (-(2 / 3) * Real.log (3 * y + 1 : ℝ)) + (-(1 / 2) * Real.log (y - 1 : ℝ))
      ≤ P) :
    slopeLB_bridge * (19 : ℝ) * Real.log y
        - (7 / 6 + radLossUB_bridge / (2 * (19 : ℝ) - 1)) * Real.log y
        - ((constA19_v2 - (F19ExLB - gap19_bridge) * Real.log y)
            - 2 / 3 * Real.log 4 - 1 / 1000 - overhead)
      ≤ P := by
  have hyR : (2000 : ℝ) ≤ y := by exact_mod_cast hy
  have hN := log_N_le_tight hy
  have hD : Real.log (y - 1 : ℝ) ≤ Real.log y :=
    Real.log_le_log (by linarith [hyR]) (by linarith)
  have hF := F19ExLB_le_score19LB_sub
  have hC := constARaw_v2_le
  have hgap : (slopeLB_bridge - 2 / 3) * (19 : ℝ)
      - (7 / 6 + radLossUB_bridge / (2 * (19 : ℝ) - 1)) = gap19_bridge := by
    unfold slopeLB_bridge radLossUB_bridge gap19_bridge; norm_num
  have hFmul : F19ExLB * Real.log y
      ≤ (score19LB - (2 / 3 * (19 : ℝ) + 7 / 6)) * Real.log y :=
    mul_le_mul_of_nonneg_right hF (Real.log_nonneg (by linarith [hyR]))
  unfold constARaw_v2 at hC
  have hgapL : ((slopeLB_bridge - 2 / 3) * (19 : ℝ)
      - (7 / 6 + radLossUB_bridge / (2 * (19 : ℝ) - 1))) * Real.log y
      = gap19_bridge * Real.log y := by rw [hgap]
  linarith [hP, hN, hD, hFmul, hC, hgapL]

/-- Zero-edit wiring identity for Branch B (`3 ∤ y`) matching
`GoormaghtighH2Spectral.spectral_ineq_of_primeSum_lower`, with
`C := constB19_v2 - (F19ExLB - gap19_bridge) * log y`, yielding
`y ≤ 104_000_000_000_000` with NO modification to `h2_spectral_bridge_full.lean`. -/
theorem hlower_shift_branchB_v2 {y : ℕ} {P : ℝ} (hy : 2000 ≤ y)
    (hP : (score19LB * Real.log y + p2ExLB * Real.log 2)
        + (-(2 / 3) * Real.log (3 * y + 1 : ℝ)) + (-(1 / 2) * Real.log (y - 1 : ℝ))
        + (-(1 / 2) * Real.log 3)
      ≤ P) :
    slopeLB_bridge * (19 : ℝ) * Real.log y
        - (7 / 6 + radLossUB_bridge / (2 * (19 : ℝ) - 1)) * Real.log y
        - ((constB19_v2 - (F19ExLB - gap19_bridge) * Real.log y)
            - 2 / 3 * Real.log 4 - 1 / 1000 - overhead)
      ≤ P := by
  have hyR : (2000 : ℝ) ≤ y := by exact_mod_cast hy
  have hN := log_N_le_tight hy
  have hD : Real.log (y - 1 : ℝ) ≤ Real.log y :=
    Real.log_le_log (by linarith [hyR]) (by linarith)
  have hF := F19ExLB_le_score19LB_sub
  have hC := constBRaw_v2_le
  have hgap : (slopeLB_bridge - 2 / 3) * (19 : ℝ)
      - (7 / 6 + radLossUB_bridge / (2 * (19 : ℝ) - 1)) = gap19_bridge := by
    unfold slopeLB_bridge radLossUB_bridge gap19_bridge; norm_num
  have hFmul : F19ExLB * Real.log y
      ≤ (score19LB - (2 / 3 * (19 : ℝ) + 7 / 6)) * Real.log y :=
    mul_le_mul_of_nonneg_right hF (Real.log_nonneg (by linarith [hyR]))
  unfold constBRaw_v2 at hC
  have hgapL : ((slopeLB_bridge - 2 / 3) * (19 : ℝ)
      - (7 / 6 + radLossUB_bridge / (2 * (19 : ℝ) - 1))) * Real.log y
      = gap19_bridge * Real.log y := by rw [hgap]
  linarith [hP, hN, hD, hFmul, hC, hgapL]

/-- Direct consequence of `spectral_ineq_of_primeSum_lower`'s output with
`C := constA19_v2 - (F19ExLB - gap19_bridge) * log y`: `y ≤ 210_000_000_000`. -/
theorem y_le_branchA_v2_of_shifted_spectral {y : ℕ} (hy : 0 < y)
    (hspec : (slopeLB_bridge - 2 / 3) * (19 : ℝ) * Real.log y
      ≤ (7 / 6 + radLossUB_bridge / (2 * (19 : ℝ) - 1)) * Real.log y
        + (constA19_v2 - (F19ExLB - gap19_bridge) * Real.log y)) :
    y ≤ yBoundA19_v2 := by
  have hgap : (slopeLB_bridge - 2 / 3) * (19 : ℝ)
      - (7 / 6 + radLossUB_bridge / (2 * (19 : ℝ) - 1)) = gap19_bridge := by
    unfold slopeLB_bridge radLossUB_bridge gap19_bridge; norm_num
  have hF : F19ExLB * Real.log y ≤ constA19_v2 := by
    have hmul : ((slopeLB_bridge - 2 / 3) * (19 : ℝ)
          - (7 / 6 + radLossUB_bridge / (2 * (19 : ℝ) - 1))) * Real.log y
        = gap19_bridge * Real.log y := by rw [hgap]
    linarith
  have hlog : Real.log (y : ℝ) ≤ logBoundA19_v2 := cutoff_19_branchA_v2 hF
  have hypos : (0 : ℝ) < y := by exact_mod_cast hy
  have hlt : (y : ℝ) < 210000000000 := by
    calc (y : ℝ) = Real.exp (Real.log y) := (Real.exp_log hypos).symm
      _ ≤ Real.exp logBoundA19_v2 := Real.exp_le_exp.mpr hlog
      _ < 210000000000 := exp_bound_branchA_v2
  have hnat : y < yBoundA19_v2 := by
    unfold yBoundA19_v2
    exact_mod_cast hlt
  exact hnat.le

/-- Direct consequence of `spectral_ineq_of_primeSum_lower`'s output with
`C := constB19_v2 - (F19ExLB - gap19_bridge) * log y`: `y ≤ 104_000_000_000_000`. -/
theorem y_le_branchB_v2_of_shifted_spectral {y : ℕ} (hy : 0 < y)
    (hspec : (slopeLB_bridge - 2 / 3) * (19 : ℝ) * Real.log y
      ≤ (7 / 6 + radLossUB_bridge / (2 * (19 : ℝ) - 1)) * Real.log y
        + (constB19_v2 - (F19ExLB - gap19_bridge) * Real.log y)) :
    y ≤ yBoundB19_v2 := by
  have hgap : (slopeLB_bridge - 2 / 3) * (19 : ℝ)
      - (7 / 6 + radLossUB_bridge / (2 * (19 : ℝ) - 1)) = gap19_bridge := by
    unfold slopeLB_bridge radLossUB_bridge gap19_bridge; norm_num
  have hF : F19ExLB * Real.log y ≤ constB19_v2 := by
    have hmul : ((slopeLB_bridge - 2 / 3) * (19 : ℝ)
          - (7 / 6 + radLossUB_bridge / (2 * (19 : ℝ) - 1))) * Real.log y
        = gap19_bridge * Real.log y := by rw [hgap]
    linarith
  have hlog : Real.log (y : ℝ) ≤ logBoundB19_v2 := cutoff_19_branchB_v2 hF
  have hypos : (0 : ℝ) < y := by exact_mod_cast hy
  have hlt : (y : ℝ) < 104000000000000 := by
    calc (y : ℝ) = Real.exp (Real.log y) := (Real.exp_log hypos).symm
      _ ≤ Real.exp logBoundB19_v2 := Real.exp_le_exp.mpr hlog
      _ < 104000000000000 := exp_bound_branchB_v2
  have hnat : y < yBoundB19_v2 := by
    unfold yBoundB19_v2
    exact_mod_cast hlt
  exact hnat.le

#print axioms scoreK_pow_eight
#print axioms scoreK_lower_v2
#print axioms scoreK_upper_v2
#print axioms overhead_le_tight
#print axioms score19LB_le_scoreExact_19
#print axioms F19ExLB_le_score19LB_sub
#print axioms scoreExact_p_ge5_ge_t19
#print axioms scoreExact_p2_ge_t19
#print axioms scoreExact_p3_ge_t19
#print axioms log_N_le_tight
#print axioms constARaw_v2_le
#print axioms constBRaw_v2_le
#print axioms constARaw_v2_bridge_le
#print axioms constBRaw_v2_bridge_le
#print axioms cutoff_19_branchA_v2
#print axioms cutoff_19_branchB_v2
#print axioms exp_bound_branchA_v2
#print axioms exp_bound_branchA_v2_bridge
#print axioms exp_bound_branchB_v2
#print axioms exp_bound_branchB_v2_bridge
#print axioms y_le_branchA_v2_of_ineq
#print axioms y_le_branchA_v2_211B_of_ineq
#print axioms y_le_branchA_v2_bridge_of_ineq
#print axioms y_le_branchB_v2_of_ineq
#print axioms y_le_branchB_v2_bridge_of_ineq
#print axioms hlower_shift_branchA_v2
#print axioms hlower_shift_branchB_v2
#print axioms y_le_branchA_v2_of_shifted_spectral
#print axioms y_le_branchB_v2_of_shifted_spectral

end

end T19SpectralTightDeltaV2
