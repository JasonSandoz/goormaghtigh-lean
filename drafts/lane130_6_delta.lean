-- lane130_6_delta.lean -- delta hIdent/hAssembly/m1 advance.
-- H2 OPEN, closes = 0, delta_paid = t9 only (1/11).
-- Lean UNCHECKED (no local Lean / commit / dispatch in lane).
--
-- Owed statements (lane129_3_delta.lean:206-215):
--   hIdent    : poleIntegral
--                 = integral over Ioi 0 of fStep 195 gC13 (1/2)
--   hAssembly : that integral = 1115465 / 28428
--   m1        : B < deltaClass -> P <= A
--               (PoitouLinkage.lean:230, BDF08 journal-gated;
--               waiver-vs-fetch is Jason's decision, not here)
--
-- What this shard proves (standalone, shape-copied defs):
-- 1. fStep_eq_affine_on_closed_piece: affine formula on the
--    CLOSED piece [k*h, (k+1)*h] (right endpoint included:
--    both sides equal fRat (k+1) there).  lane129_3 had the
--    half-open version only.
-- 2. integral_fStep_piece: interval integral over one piece
--    is exactly h * (fRat k + fRat (k+1)) / 2, via FTC with
--    explicit antiderivative.  This is the computational
--    content of hAssembly, piece by piece.
-- 3. sum_integral_fStep_piece + hAssembly_c13_of_sum:
--    hAssembly at C13 follows from the single named sum
--    identity hSum (Ioi integral = sum of piece integrals)
--    plus lane129_3's exact trapNat/R0 values as hypotheses.
--    The adjacent-interval/tail assembly proving hSum is
--    attempted in the separate risk-isolated file
--    lane130_6_delta_assembly.lean.
-- 4. f2 facts for the instantiation fAnalytic := fStep:
--    fStep_zero_eq_one, fStep_nonneg.  Together with
--    hIdent_of_pointwise this pins hIdent exactly: it is
--    instantiation choice + F2 identification, NOT a theorem
--    derivable from PoitouLinkage fields (poleIntegral and
--    fAnalytic are abstract there, no pin field, f2 is only
--    f 0 = 1 and nonnegativity).
-- 5. m1 budget at C13: exact weakened-m1 allowance
--    epsM < 11116962729/194068480000 (= margin - 12*archUpper)
--    still closes joint consumption; m1 itself untouched.
-- Definitions autocorr/R0/fRat/fStep/poleTerm/gC13 copied in
-- shape from lane129_3_delta.lean; identification by shape.
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Deriv
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

open MeasureTheory

namespace Lane130Delta

/-- Discrete unnormalized autocorrelation, lane129_3 shape. -/
def autocorr (M : ℕ) (g : Fin M → ℕ) (k : ℕ) : ℕ :=
  ∑ i : Fin M, if h : i.val + k < M then g i * g ⟨i.val + k, h⟩ else 0

/-- Energy term R_0, lane129_3 shape. -/
def R0 (M : ℕ) (g : Fin M → ℕ) : ℕ :=
  ∑ i : Fin M, g i * g i

/-- Normalized discrete autocorrelation, lane129_3 shape. -/
def fRat (M : ℕ) (g : Fin M → ℕ) (k : ℕ) : ℚ :=
  (autocorr M g k : ℚ) / (R0 M g : ℚ)

/-- Piecewise-linear interpolation, lane129_3 shape. -/
noncomputable def fStep (M : ℕ) (g : Fin M → ℕ) (h : ℚ) (x : ℝ) : ℝ :=
  let t : ℝ := max 0 x / (h : ℝ)
  let k : ℕ := Nat.floor t
  let theta : ℝ := t - (k : ℝ)
  (1 - theta) * (fRat M g k : ℝ) + theta * (fRat M g (k + 1) : ℝ)

/-- Exact closed-form pole term, lane129_3 shape. -/
def poleTerm (M : ℕ) (g : Fin M → ℕ) (h : ℚ) (d : ℕ) : ℚ :=
  (2 * h * ((∑ i : Fin M, g i : ℕ) : ℚ) ^ 2) / ((d : ℚ) * (R0 M g : ℚ))

/-- C13 plateau weights, lane129_3 shape. -/
def gC13 : Fin 195 → ℕ :=
  fun i => min (i.val + 1) (min (195 - i.val) 65)

/-- Autocorrelation at 0 is the energy R0. -/
theorem autocorr_zero (M : ℕ) (g : Fin M → ℕ) :
    autocorr M g 0 = R0 M g := by
  unfold autocorr R0
  apply Finset.sum_congr rfl
  intro i _
  simp [i.isLt]

/-- fRat at 0 is 1 when R0 is nonzero (f2 normalisation). -/
theorem fRat_zero (M : ℕ) (g : Fin M → ℕ) (hR0 : R0 M g ≠ 0) :
    fRat M g 0 = 1 := by
  unfold fRat
  rw [autocorr_zero]
  exact div_self (by exact_mod_cast hR0)

/-- fRat values are nonnegative as reals. -/
theorem fRat_nonneg (M : ℕ) (g : Fin M → ℕ) (k : ℕ) :
    0 ≤ (fRat M g k : ℝ) := by
  unfold fRat
  positivity

/-- fStep at 0 is 1 when R0 is nonzero: the f2 clause
    `fAnalytic 0 = 1` under fAnalytic := fStep. -/
theorem fStep_zero_eq_one (M : ℕ) (g : Fin M → ℕ) (h : ℚ)
    (hR0 : R0 M g ≠ 0) : fStep M g h 0 = 1 := by
  have h1 : (fRat M g 0 : ℝ) = 1 := by
    rw [fRat_zero M g hR0]
    norm_num
  show (1 - (max 0 (0 : ℝ) / (h : ℝ)
        - (Nat.floor (max 0 (0 : ℝ) / (h : ℝ)) : ℝ)))
      * (fRat M g (Nat.floor (max 0 (0 : ℝ) / (h : ℝ))) : ℝ)
    + (max 0 (0 : ℝ) / (h : ℝ)
        - (Nat.floor (max 0 (0 : ℝ) / (h : ℝ)) : ℝ))
      * (fRat M g (Nat.floor (max 0 (0 : ℝ) / (h : ℝ)) + 1) : ℝ)
    = 1
  simp [h1]

/-- fStep is nonnegative everywhere (h > 0): convex
    combination of nonnegative fRat values.  The f2 clause
    `forall x, 0 <= fAnalytic x` under fAnalytic := fStep. -/
theorem fStep_nonneg (M : ℕ) (g : Fin M → ℕ) {h : ℚ}
    (hh : 0 < h) (x : ℝ) : 0 ≤ fStep M g h x := by
  have hhR : (0 : ℝ) < (h : ℝ) := by exact_mod_cast hh
  have ht : 0 ≤ max 0 x / (h : ℝ) :=
    div_nonneg (le_max_left 0 x) hhR.le
  have htheta0 : (0 : ℝ)
      ≤ max 0 x / (h : ℝ)
        - (Nat.floor (max 0 x / (h : ℝ)) : ℝ) :=
    sub_nonneg.mpr (Nat.floor_le ht)
  have htheta1 : max 0 x / (h : ℝ)
        - (Nat.floor (max 0 x / (h : ℝ)) : ℝ) < 1 := by
    have hlt := Nat.lt_floor_add_one (max 0 x / (h : ℝ))
    push_cast at hlt
    linarith
  show 0 ≤ (1 - (max 0 x / (h : ℝ)
        - (Nat.floor (max 0 x / (h : ℝ)) : ℝ)))
      * (fRat M g (Nat.floor (max 0 x / (h : ℝ))) : ℝ)
    + (max 0 x / (h : ℝ)
        - (Nat.floor (max 0 x / (h : ℝ)) : ℝ))
      * (fRat M g (Nat.floor (max 0 x / (h : ℝ)) + 1) : ℝ)
  exact add_nonneg
    (mul_nonneg (by linarith) (fRat_nonneg M g _))
    (mul_nonneg htheta0 (fRat_nonneg M g _))

/-- On the CLOSED k-th piece [k*h, (k+1)*h], fStep is the
    affine interpolation between fRat k and fRat (k+1).
    Extends lane129_3's half-open version: at the right
    endpoint floor jumps to k+1 with theta = 0, giving
    fRat (k+1), which is also the affine value there. -/
theorem fStep_eq_affine_on_closed_piece (M : ℕ) (g : Fin M → ℕ)
    {h : ℚ} (hh : 0 < h) (k : ℕ) {x : ℝ}
    (hlo : (k : ℝ) * (h : ℝ) ≤ x)
    (hhi : x ≤ ((k : ℝ) + 1) * (h : ℝ)) :
    fStep M g h x =
      (1 - (x / (h : ℝ) - (k : ℝ))) * (fRat M g k : ℝ)
        + (x / (h : ℝ) - (k : ℝ)) * (fRat M g (k + 1) : ℝ) := by
  have hhR : (0 : ℝ) < (h : ℝ) := by exact_mod_cast hh
  have hx0 : 0 ≤ x :=
    le_trans (mul_nonneg (Nat.cast_nonneg k) hhR.le) hlo
  rcases lt_or_eq_of_le hhi with hlt | heq
  · have hfloor : Nat.floor (x / (h : ℝ)) = k := by
      rw [Nat.floor_eq_iff (Nat.cast_nonneg k)]
      constructor
      · rw [le_div_iff₀ hhR]
        exact hlo
      · rw [div_lt_iff₀ hhR]
        exact hlt
    show (1 - (max 0 x / (h : ℝ)
          - (Nat.floor (max 0 x / (h : ℝ)) : ℝ)))
        * (fRat M g (Nat.floor (max 0 x / (h : ℝ))) : ℝ)
      + (max 0 x / (h : ℝ)
          - (Nat.floor (max 0 x / (h : ℝ)) : ℝ))
        * (fRat M g (Nat.floor (max 0 x / (h : ℝ)) + 1) : ℝ)
      = _
    rw [max_eq_right hx0, hfloor]
  · -- x = ((k:ℝ)+1) * h: both sides are fRat (k+1).
    have hx : x = ((k : ℝ) + 1) * (h : ℝ) := heq
    have hdiv : x / (h : ℝ) = (k : ℝ) + 1 := by
      rw [hx, mul_div_assoc, div_self hhR.ne', mul_one]
    have hfloor : Nat.floor (x / (h : ℝ)) = k + 1 := by
      rw [hdiv]
      have : ((k : ℝ) + 1) = ((k + 1 : ℕ) : ℝ) := by push_cast; ring
      rw [this, Nat.floor_natCast]
    show (1 - (max 0 x / (h : ℝ)
          - (Nat.floor (max 0 x / (h : ℝ)) : ℝ)))
        * (fRat M g (Nat.floor (max 0 x / (h : ℝ))) : ℝ)
      + (max 0 x / (h : ℝ)
          - (Nat.floor (max 0 x / (h : ℝ)) : ℝ))
        * (fRat M g (Nat.floor (max 0 x / (h : ℝ)) + 1) : ℝ)
      = _
    rw [max_eq_right hx0, hfloor, hdiv]
    push_cast
    ring

/-- Per-piece trapezoid integral: the interval integral of
    fStep over [k*h, (k+1)*h] is h*(fRat k + fRat (k+1))/2.
    FTC with antiderivative
    F x = a*x + (b-a) * ((x/h - k)^2 * (h/2)),
    a = fRat k, b = fRat (k+1). -/
theorem integral_fStep_piece (M : ℕ) (g : Fin M → ℕ)
    {h : ℚ} (hh : 0 < h) (k : ℕ) :
    (∫ x in ((k : ℝ) * (h : ℝ))..(((k : ℝ) + 1) * (h : ℝ)),
        fStep M g h x)
      = (h : ℝ) * ((fRat M g k : ℝ) + (fRat M g (k + 1) : ℝ)) / 2 := by
  have hhR : (0 : ℝ) < (h : ℝ) := by exact_mod_cast hh
  set a : ℝ := (fRat M g k : ℝ) with ha
  set b : ℝ := (fRat M g (k + 1) : ℝ) with hb
  have hle : (k : ℝ) * (h : ℝ) ≤ ((k : ℝ) + 1) * (h : ℝ) := by
    have : (k : ℝ) ≤ (k : ℝ) + 1 := by linarith
    exact mul_le_mul_of_nonneg_right this hhR.le
  -- Rewrite integrand as a + (b - a) * (x/h - k) on uIcc.
  have hcongr : (∫ x in ((k : ℝ) * (h : ℝ))..(((k : ℝ) + 1) * (h : ℝ)),
        fStep M g h x)
      = ∫ x in ((k : ℝ) * (h : ℝ))..(((k : ℝ) + 1) * (h : ℝ)),
        (a + (b - a) * (x / (h : ℝ) - (k : ℝ))) := by
    apply intervalIntegral.integral_congr
    intro x hx
    rw [Set.uIcc_of_le hle] at hx
    rw [fStep_eq_affine_on_closed_piece M g hh k hx.1 hx.2]
    ring
  rw [hcongr]
  -- FTC.
  have hderiv : ∀ x : ℝ, HasDerivAt
      (fun y : ℝ => a * y
        + (b - a) * ((y / (h : ℝ) - (k : ℝ)) ^ 2 * ((h : ℝ) / 2)))
      (a + (b - a) * (x / (h : ℝ) - (k : ℝ))) x := by
    intro x
    have h1 : HasDerivAt (fun y : ℝ => a * y) a x := by
      simpa using (hasDerivAt_id x).const_mul a
    have hu : HasDerivAt (fun y : ℝ => y / (h : ℝ) - (k : ℝ))
        (1 / (h : ℝ)) x := by
      simpa using ((hasDerivAt_id x).div_const (h : ℝ)).sub_const (k : ℝ)
    have hu2 : HasDerivAt
        (fun y : ℝ => (y / (h : ℝ) - (k : ℝ)) ^ 2 * ((h : ℝ) / 2))
        (x / (h : ℝ) - (k : ℝ)) x := by
      have hpow := (hu.pow 2).mul_const ((h : ℝ) / 2)
      refine hpow.congr_deriv ?_
      field_simp [hhR.ne']
      ring
    exact h1.add (hu2.const_mul (b - a))
  have hint : IntervalIntegrable
      (fun x : ℝ => a + (b - a) * (x / (h : ℝ) - (k : ℝ)))
      MeasureTheory.volume
      ((k : ℝ) * (h : ℝ)) (((k : ℝ) + 1) * (h : ℝ)) := by
    have hcont : Continuous
        (fun x : ℝ => a + (b - a) * (x / (h : ℝ) - (k : ℝ))) :=
      continuous_const.add
        (continuous_const.mul
          ((continuous_id.div_const (h : ℝ)).sub continuous_const))
    exact hcont.continuousOn.intervalIntegrable
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt
    (fun x _ => hderiv x) hint]
  have hend : (((k : ℝ) + 1) * (h : ℝ)) / (h : ℝ) - (k : ℝ) = 1 := by
    rw [mul_div_assoc, div_self hhR.ne', mul_one]
    ring
  have hstart : ((k : ℝ) * (h : ℝ)) / (h : ℝ) - (k : ℝ) = 0 := by
    rw [mul_div_assoc, div_self hhR.ne', mul_one, sub_self]
  rw [hend, hstart]
  ring

/-- Sum of piece integrals is the trapezoid sum. -/
theorem sum_integral_fStep_piece (M : ℕ) (g : Fin M → ℕ)
    {h : ℚ} (hh : 0 < h) :
    (∑ k ∈ Finset.range M,
      ∫ x in ((k : ℝ) * (h : ℝ))..(((k : ℝ) + 1) * (h : ℝ)),
        fStep M g h x)
      = (h : ℝ) * ∑ k ∈ Finset.range M,
          ((fRat M g k : ℝ) + (fRat M g (k + 1) : ℝ)) / 2 := by
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro k _
  rw [integral_fStep_piece M g hh k]
  ring

/-- hAssembly at C13 from the single named sum identity hSum
    plus lane129_3's exact R0/trapNat values (hypotheses here,
    kernel-decided there; same def shapes). -/
theorem hAssembly_c13_of_sum
    (hSum : (∫ x in Set.Ioi (0 : ℝ), fStep 195 gC13 (1 / 2) x)
      = ∑ k ∈ Finset.range 195,
          ∫ x in ((k : ℝ) * ((1 / 2 : ℚ) : ℝ))
              ..(((k : ℝ) + 1) * ((1 / 2 : ℚ) : ℝ)),
            fStep 195 gC13 (1 / 2) x)
    (hR0 : R0 195 gC13 = 461955)
    (htrap : (∑ k ∈ Finset.range 195,
        (autocorr 195 gC13 k + autocorr 195 gC13 (k + 1)))
        = 72505225) :
    (∫ x in Set.Ioi (0 : ℝ), fStep 195 gC13 (1 / 2) x)
      = 1115465 / 28428 := by
  rw [hSum, sum_integral_fStep_piece 195 gC13 (by norm_num)]
  have hterm : ∀ k ∈ Finset.range 195,
      ((fRat 195 gC13 k : ℝ) + (fRat 195 gC13 (k + 1) : ℝ)) / 2
        = ((autocorr 195 gC13 k
            + autocorr 195 gC13 (k + 1) : ℕ) : ℝ)
          / (2 * 461955) := by
    intro k _
    unfold fRat
    rw [hR0]
    push_cast
    ring
  rw [Finset.sum_congr rfl hterm, ← Finset.sum_div,
    ← Nat.cast_sum, htrap]
  norm_num

/-- fPole at C13 modulo hIdent only, given hSum and the
    exact lane129_3 constants.  Compare lane129_3's
    fPole_c13_of_integral_eq (modulo hIdent + hAssembly). -/
theorem fPole_c13_of_hIdent (poleIntegral : ℝ)
    (hIdent : poleIntegral
      = ∫ x in Set.Ioi (0 : ℝ), fStep 195 gC13 (1 / 2) x)
    (hSum : (∫ x in Set.Ioi (0 : ℝ), fStep 195 gC13 (1 / 2) x)
      = ∑ k ∈ Finset.range 195,
          ∫ x in ((k : ℝ) * ((1 / 2 : ℚ) : ℝ))
              ..(((k : ℝ) + 1) * ((1 / 2 : ℚ) : ℝ)),
            fStep 195 gC13 (1 / 2) x)
    (hR0 : R0 195 gC13 = 461955)
    (htrap : (∑ k ∈ Finset.range 195,
        (autocorr 195 gC13 k + autocorr 195 gC13 (k + 1)))
        = 72505225)
    (hsumg : (∑ i : Fin 195, gC13 i) = 8515) :
    4 * poleIntegral / ((512 : ℕ) : ℝ)
      = (poleTerm 195 gC13 (1 / 2) 512 : ℝ) := by
  have hpole : poleTerm 195 gC13 (1 / 2) 512
      = 1115465 / 3638784 := by
    unfold poleTerm
    rw [hsumg, hR0]
    norm_num
  rw [hIdent, hAssembly_c13_of_sum hSum hR0 htrap, hpole]
  norm_num

/-- hIdent reduction, exact: hIdent follows from the pin
    poleIntegral = integral of fAnalytic over Ioi 0 plus the
    F2 identification fAnalytic = fStep on Ioi 0.  Neither is
    a PoitouLinkage field today (see header); this is the
    precise remaining content of hIdent. -/
theorem hIdent_of_pointwise (poleIntegral : ℝ)
    (fAnalytic : ℝ → ℝ)
    (hpin : poleIntegral
      = ∫ x in Set.Ioi (0 : ℝ), fAnalytic x)
    (hF2 : ∀ x : ℝ, 0 < x → fAnalytic x = fStep 195 gC13 (1 / 2) x) :
    poleIntegral
      = ∫ x in Set.Ioi (0 : ℝ), fStep 195 gC13 (1 / 2) x := by
  rw [hpin]
  exact setIntegral_congr_fun measurableSet_Ioi
    (fun x hx => hF2 x hx)

/-- Joint m1/arch error budget (labelled shapes as lane128_5):
    hm1 is m1 weakened by epsM, hr4 is r4 weakened by epsA. -/
theorem false_of_joint_budget
    {P A ceiling W m epsM epsA : ℝ}
    (hl5 : W ≤ P)
    (hm1 : P ≤ A + epsM)
    (hr4 : A ≤ ceiling + epsA)
    (hMargin : ceiling + m ≤ W)
    (hbudget : epsM + epsA < m) : False := by
  linarith

/-- C13 m1 allowance: with arch error at most
    12 * archUpper (archUpper = 350017/4441875, lane128_5),
    a weakened m1 with epsM below the exact residual
    margin - 12*archUpper = 11116962729/194068480000
    (margin = 1051592/1048576) still closes consumption.
    m1 itself (epsM = 0) is journal-gated, untouched. -/
theorem c13_m1_allowance {epsM epsA : ℝ}
    (hA : epsA ≤ 12 * (350017 / 4441875 : ℝ))
    (hM : epsM < 11116962729 / 194068480000) :
    epsM + epsA < 1051592 / 1048576 := by
  have hnum : (12 : ℝ) * (350017 / 4441875)
      + 11116962729 / 194068480000 = 1051592 / 1048576 := by
    norm_num
  linarith

/-- C13 m1 allowance with exact arch (epsA = 0): any
    epsM below the full margin 1051592/1048576 closes. -/
theorem c13_m1_allowance_exact_arch {epsM : ℝ}
    (hM : epsM < 1051592 / 1048576) :
    epsM + 0 < 1051592 / 1048576 := by
  linarith

end Lane130Delta

#print axioms Lane130Delta.autocorr_zero
#print axioms Lane130Delta.fRat_zero
#print axioms Lane130Delta.fStep_zero_eq_one
#print axioms Lane130Delta.fStep_nonneg
#print axioms Lane130Delta.fStep_eq_affine_on_closed_piece
#print axioms Lane130Delta.integral_fStep_piece
#print axioms Lane130Delta.sum_integral_fStep_piece
#print axioms Lane130Delta.hAssembly_c13_of_sum
#print axioms Lane130Delta.fPole_c13_of_hIdent
#print axioms Lane130Delta.hIdent_of_pointwise
#print axioms Lane130Delta.false_of_joint_budget
#print axioms Lane130Delta.c13_m1_allowance
#print axioms Lane130Delta.c13_m1_allowance_exact_arch
