-- lane131_8_delta_v2.lean — Lean v4.34.1-compatible copy of
-- drafts/lane131_8_delta.lean (original left untouched; all
-- 27 theorem statements preserved verbatim).
-- Changes: added MeasureTheory.Integral.IntervalIntegral.{Basic,
-- FundThmCalculus} imports; removed unused push_cast at hlt;
-- fixed Nat.floor_eq_iff (div_nonneg hx0 hhR.le).
--
-- lane131_8_delta.lean -- delta hSum/hIdent fused shard.
-- H2 OPEN, closes = 0, delta_paid = t9 only (1/11).
-- Lean UNCHECKED (no local Lean/GHA/commit in lane);
-- coordinator commits this file first, then dispatches.
-- Fuses lane130_6_delta.lean + lane130_6_delta_assembly.lean
-- blocks verbatim (extracted by lane131_8_delta.py) with
-- lane129_3 exact constants, yielding UNCONDITIONAL
-- hAssembly_c13 and fPole_c13_of_hIdent_only (hIdent = pin/
-- F2 identification, see hIdent_of_pointwise and
-- c13_instantiation_bundle; m1 journal-gated, Jason decides
-- waiver-vs-fetch, not decided here).
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Deriv
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

open MeasureTheory

namespace Lane131Delta

def autocorr (M : ℕ) (g : Fin M → ℕ) (k : ℕ) : ℕ :=
  ∑ i : Fin M, if h : i.val + k < M then g i * g ⟨i.val + k, h⟩ else 0

def R0 (M : ℕ) (g : Fin M → ℕ) : ℕ :=
  ∑ i : Fin M, g i * g i

def fRat (M : ℕ) (g : Fin M → ℕ) (k : ℕ) : ℚ :=
  (autocorr M g k : ℚ) / (R0 M g : ℚ)

noncomputable def fStep (M : ℕ) (g : Fin M → ℕ) (h : ℚ) (x : ℝ) : ℝ :=
  let t : ℝ := max 0 x / (h : ℝ)
  let k : ℕ := Nat.floor t
  let theta : ℝ := t - (k : ℝ)
  (1 - theta) * (fRat M g k : ℝ) + theta * (fRat M g (k + 1) : ℝ)

def poleTerm (M : ℕ) (g : Fin M → ℕ) (h : ℚ) (d : ℕ) : ℚ :=
  (2 * h * ((∑ i : Fin M, g i : ℕ) : ℚ) ^ 2) / ((d : ℚ) * (R0 M g : ℚ))

def gC13 : Fin 195 → ℕ :=
  fun i => min (i.val + 1) (min (195 - i.val) 65)

theorem autocorr_zero (M : ℕ) (g : Fin M → ℕ) :
    autocorr M g 0 = R0 M g := by
  unfold autocorr R0
  apply Finset.sum_congr rfl
  intro i _
  simp [i.isLt]

theorem fRat_zero (M : ℕ) (g : Fin M → ℕ) (hR0 : R0 M g ≠ 0) :
    fRat M g 0 = 1 := by
  unfold fRat
  rw [autocorr_zero]
  exact div_self (by exact_mod_cast hR0)

theorem fRat_nonneg (M : ℕ) (g : Fin M → ℕ) (k : ℕ) :
    0 ≤ (fRat M g k : ℝ) := by
  unfold fRat
  positivity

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

theorem autocorr_eq_zero_of_le (M : ℕ) (g : Fin M → ℕ) {k : ℕ}
    (hk : M ≤ k) : autocorr M g k = 0 := by
  unfold autocorr
  apply Finset.sum_eq_zero
  intro i _
  have hnot : ¬ i.val + k < M := by omega
  simp [hnot]

theorem fStep_eq_zero_of_ge (M : ℕ) (g : Fin M → ℕ) {h : ℚ}
    (hh : 0 < h) {x : ℝ} (hx : (M : ℝ) * (h : ℝ) ≤ x) :
    fStep M g h x = 0 := by
  have hhR : (0 : ℝ) < (h : ℝ) := by exact_mod_cast hh
  have hx0 : 0 ≤ x :=
    le_trans (mul_nonneg (Nat.cast_nonneg M) hhR.le) hx
  have htM : (M : ℝ) ≤ x / (h : ℝ) := by
    rw [le_div_iff₀ hhR]
    exact hx
  have hkM : M ≤ Nat.floor (x / (h : ℝ)) := Nat.le_floor htM
  have hf1 : fRat M g (Nat.floor (x / (h : ℝ))) = 0 := by
    unfold fRat
    rw [autocorr_eq_zero_of_le M g hkM]
    simp
  have hf2 : fRat M g (Nat.floor (x / (h : ℝ)) + 1) = 0 := by
    unfold fRat
    rw [autocorr_eq_zero_of_le M g
      (le_trans hkM (Nat.le_succ _))]
    simp
  show (1 - (max 0 x / (h : ℝ)
        - (Nat.floor (max 0 x / (h : ℝ)) : ℝ)))
      * (fRat M g (Nat.floor (max 0 x / (h : ℝ))) : ℝ)
    + (max 0 x / (h : ℝ)
        - (Nat.floor (max 0 x / (h : ℝ)) : ℝ))
      * (fRat M g (Nat.floor (max 0 x / (h : ℝ)) + 1) : ℝ)
    = 0
  rw [max_eq_right hx0, hf1, hf2]
  simp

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
      rw [Nat.floor_eq_iff (div_nonneg hx0 hhR.le)]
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
      simp only [Nat.cast_ofNat, Nat.reduceSub, pow_one, one_div]
      field_simp [hhR.ne']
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

theorem intervalIntegrable_fStep_piece (M : ℕ) (g : Fin M → ℕ)
    {h : ℚ} (hh : 0 < h) (k : ℕ) :
    IntervalIntegrable (fStep M g h) MeasureTheory.volume
      ((k : ℝ) * (h : ℝ)) (((k : ℝ) + 1) * (h : ℝ)) := by
  have hhR : (0 : ℝ) < (h : ℝ) := by exact_mod_cast hh
  have hle : (k : ℝ) * (h : ℝ) ≤ ((k : ℝ) + 1) * (h : ℝ) := by
    have hkk : (k : ℝ) ≤ (k : ℝ) + 1 := by linarith
    exact mul_le_mul_of_nonneg_right hkk hhR.le
  have hcont : Continuous
      (fun x : ℝ => (fRat M g k : ℝ)
        + ((fRat M g (k + 1) : ℝ) - (fRat M g k : ℝ))
          * (x / (h : ℝ) - (k : ℝ))) :=
    continuous_const.add
      (continuous_const.mul
        ((continuous_id.div_const (h : ℝ)).sub continuous_const))
  have hEq : Set.EqOn
      (fun x : ℝ => (fRat M g k : ℝ)
        + ((fRat M g (k + 1) : ℝ) - (fRat M g k : ℝ))
          * (x / (h : ℝ) - (k : ℝ)))
      (fStep M g h)
      (Set.uIoc ((k : ℝ) * (h : ℝ)) (((k : ℝ) + 1) * (h : ℝ))) := by
    intro x hx
    rw [Set.uIoc_of_le hle] at hx
    rw [fStep_eq_affine_on_closed_piece M g hh k hx.1.le hx.2]
    ring
  exact hcont.continuousOn.intervalIntegrable.congr hEq

theorem integral_fStep_zero_to (M : ℕ) (g : Fin M → ℕ)
    {h : ℚ} (hh : 0 < h) (N : ℕ) :
    IntervalIntegrable (fStep M g h) MeasureTheory.volume
        0 ((N : ℝ) * (h : ℝ))
      ∧ (∫ x in (0 : ℝ)..((N : ℝ) * (h : ℝ)), fStep M g h x)
        = ∑ k ∈ Finset.range N,
            ∫ x in ((k : ℝ) * (h : ℝ))..(((k : ℝ) + 1) * (h : ℝ)),
              fStep M g h x := by
  induction N with
  | zero =>
    constructor
    · simp
    · simp
  | succ N ih =>
    obtain ⟨hintN, hIntN⟩ := ih
    have hend : (((N + 1 : ℕ) : ℝ)) * (h : ℝ)
        = ((N : ℝ) + 1) * (h : ℝ) := by
      push_cast
      ring
    have hpiece := intervalIntegrable_fStep_piece M g hh N
    constructor
    · rw [hend]
      exact hintN.trans hpiece
    · rw [hend, Finset.sum_range_succ, ← hIntN,
        intervalIntegral.integral_add_adjacent_intervals hintN hpiece]

theorem integral_fStep_Ioi_eq_sum (M : ℕ) (g : Fin M → ℕ)
    {h : ℚ} (hh : 0 < h) :
    (∫ x in Set.Ioi (0 : ℝ), fStep M g h x)
      = ∑ k ∈ Finset.range M,
          ∫ x in ((k : ℝ) * (h : ℝ))..(((k : ℝ) + 1) * (h : ℝ)),
            fStep M g h x := by
  have hhR : (0 : ℝ) < (h : ℝ) := by exact_mod_cast hh
  have hMh : (0 : ℝ) ≤ (M : ℝ) * (h : ℝ) :=
    mul_nonneg (Nat.cast_nonneg M) hhR.le
  obtain ⟨hintM, hIntM⟩ := integral_fStep_zero_to M g hh M
  have hintIoc : IntegrableOn (fStep M g h)
      (Set.Ioc 0 ((M : ℝ) * (h : ℝ))) MeasureTheory.volume :=
    (intervalIntegrable_iff_integrableOn_Ioc_of_le hMh).mp hintM
  have hintTail : IntegrableOn (fStep M g h)
      (Set.Ioi ((M : ℝ) * (h : ℝ))) MeasureTheory.volume :=
    IntegrableOn.congr_fun integrableOn_zero
      (fun x hx => (fStep_eq_zero_of_ge M g hh hx.le).symm)
      measurableSet_Ioi
  have htail : (∫ x in Set.Ioi ((M : ℝ) * (h : ℝ)),
        fStep M g h x) = 0 := by
    rw [setIntegral_congr_fun measurableSet_Ioi
      (fun x hx => fStep_eq_zero_of_ge M g hh hx.le)]
    simp
  have hdisj : Disjoint (Set.Ioc (0 : ℝ) ((M : ℝ) * (h : ℝ)))
      (Set.Ioi ((M : ℝ) * (h : ℝ))) := by
    rw [Set.disjoint_left]
    intro x hx1 hx2
    simp only [Set.mem_Ioc] at hx1
    simp only [Set.mem_Ioi] at hx2
    linarith
  calc (∫ x in Set.Ioi (0 : ℝ), fStep M g h x)
      = ∫ x in Set.Ioc (0 : ℝ) ((M : ℝ) * (h : ℝ))
            ∪ Set.Ioi ((M : ℝ) * (h : ℝ)), fStep M g h x := by
        rw [Set.Ioc_union_Ioi_eq_Ioi hMh]
    _ = (∫ x in Set.Ioc (0 : ℝ) ((M : ℝ) * (h : ℝ)),
            fStep M g h x)
          + ∫ x in Set.Ioi ((M : ℝ) * (h : ℝ)),
            fStep M g h x :=
        setIntegral_union hdisj measurableSet_Ioi hintIoc hintTail
    _ = (∫ x in (0 : ℝ)..((M : ℝ) * (h : ℝ)), fStep M g h x)
          + 0 := by
        rw [← intervalIntegral.integral_of_le hMh, htail]
    _ = ∑ k ∈ Finset.range M,
          ∫ x in ((k : ℝ) * (h : ℝ))..(((k : ℝ) + 1) * (h : ℝ)),
            fStep M g h x := by
        rw [add_zero]
        exact hIntM

theorem hSum_c13 :
    (∫ x in Set.Ioi (0 : ℝ), fStep 195 gC13 (1 / 2) x)
      = ∑ k ∈ Finset.range 195,
          ∫ x in ((k : ℝ) * ((1 / 2 : ℚ) : ℝ))..(((k : ℝ) + 1) * ((1 / 2 : ℚ) : ℝ)),
            fStep 195 gC13 (1 / 2) x :=
  integral_fStep_Ioi_eq_sum 195 gC13 (by norm_num)

theorem hAssembly_c13_of_sum
    (hSum : (∫ x in Set.Ioi (0 : ℝ), fStep 195 gC13 (1 / 2) x)
      = ∑ k ∈ Finset.range 195,
          ∫ x in ((k : ℝ) * ((1 / 2 : ℚ) : ℝ))..(((k : ℝ) + 1) * ((1 / 2 : ℚ) : ℝ)),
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

theorem fPole_c13_of_hIdent (poleIntegral : ℝ)
    (hIdent : poleIntegral
      = ∫ x in Set.Ioi (0 : ℝ), fStep 195 gC13 (1 / 2) x)
    (hSum : (∫ x in Set.Ioi (0 : ℝ), fStep 195 gC13 (1 / 2) x)
      = ∑ k ∈ Finset.range 195,
          ∫ x in ((k : ℝ) * ((1 / 2 : ℚ) : ℝ))..(((k : ℝ) + 1) * ((1 / 2 : ℚ) : ℝ)),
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

theorem false_of_joint_budget
    {P A ceiling W m epsM epsA : ℝ}
    (hl5 : W ≤ P)
    (hm1 : P ≤ A + epsM)
    (hr4 : A ≤ ceiling + epsA)
    (hMargin : ceiling + m ≤ W)
    (hbudget : epsM + epsA < m) : False := by
  linarith

theorem c13_m1_allowance {epsM epsA : ℝ}
    (hA : epsA ≤ 12 * (350017 / 4441875 : ℝ))
    (hM : epsM < 11116962729 / 194068480000) :
    epsM + epsA < 1051592 / 1048576 := by
  have hnum : (12 : ℝ) * (350017 / 4441875)
      + 11116962729 / 194068480000 = 1051592 / 1048576 := by
    norm_num
  linarith

theorem c13_m1_allowance_exact_arch {epsM : ℝ}
    (hM : epsM < 1051592 / 1048576) :
    epsM + 0 < 1051592 / 1048576 := by
  linarith

/-- Generic hAssembly shape, unconditional: the Ioi-0 integral
    of fStep is its trapezoid sum, for every M/g/h>0.  Other
    slices need only their trapNat/R0 decide to numerify. -/
theorem integral_fStep_Ioi_eq_trap (M : ℕ) (g : Fin M → ℕ)
    {h : ℚ} (hh : 0 < h) :
    (∫ x in Set.Ioi (0 : ℝ), fStep M g h x)
      = (h : ℝ) * ∑ k ∈ Finset.range M,
          ((fRat M g k : ℝ) + (fRat M g (k + 1) : ℝ)) / 2 := by
  rw [integral_fStep_Ioi_eq_sum M g hh,
    sum_integral_fStep_piece M g hh]

/-- C13 exact constants (lane129_3, kernel decide). -/
theorem sum_gC13 : (∑ i : Fin 195, gC13 i) = 8515 := by
  decide +kernel

theorem R0_gC13 : R0 195 gC13 = 461955 := by
  decide +kernel

theorem trapNat_c13 :
    (∑ k ∈ Finset.range 195,
      (autocorr 195 gC13 k + autocorr 195 gC13 (k + 1)))
      = 72505225 := by
  decide +kernel

/-- hAssembly at C13, UNCONDITIONAL (hSum + exact constants
    discharged in this file). -/
theorem hAssembly_c13 :
    (∫ x in Set.Ioi (0 : ℝ), fStep 195 gC13 (1 / 2) x)
      = 1115465 / 28428 :=
  hAssembly_c13_of_sum hSum_c13 R0_gC13 trapNat_c13

/-- fPole at C13 modulo hIdent ONLY: no hSum, no hAssembly,
    no constant hypotheses remain.  hIdent is the pin/F2
    identification (hIdent_of_pointwise), not a theorem of
    the linkage fields; m1 stays journal-gated (Jason). -/
theorem fPole_c13_of_hIdent_only (poleIntegral : ℝ)
    (hIdent : poleIntegral
      = ∫ x in Set.Ioi (0 : ℝ), fStep 195 gC13 (1 / 2) x) :
    4 * poleIntegral / ((512 : ℕ) : ℝ)
      = (poleTerm 195 gC13 (1 / 2) 512 : ℝ) :=
  fPole_c13_of_hIdent poleIntegral hIdent hSum_c13 R0_gC13
    trapNat_c13 sum_gC13

/-- Instantiation bundle: under fAnalytic := fStep C13 and
    poleIntegral := its Ioi-0 integral, the f2 clauses hold
    and hIdent is rfl.  This is the exact sense in which
    hIdent is a pin, not an owed analytic theorem. -/
theorem c13_instantiation_bundle :
    (fStep 195 gC13 (1 / 2) 0 = 1
      ∧ ∀ x : ℝ, 0 ≤ fStep 195 gC13 (1 / 2) x)
    ∧ (∫ x in Set.Ioi (0 : ℝ), fStep 195 gC13 (1 / 2) x)
      = ∫ x in Set.Ioi (0 : ℝ), fStep 195 gC13 (1 / 2) x :=
  ⟨⟨fStep_zero_eq_one 195 gC13 (1 / 2)
      (by rw [R0_gC13]; norm_num),
    fun x => fStep_nonneg 195 gC13 (by norm_num) x⟩, rfl⟩

end Lane131Delta

#print axioms Lane131Delta.autocorr_zero
#print axioms Lane131Delta.fRat_zero
#print axioms Lane131Delta.fRat_nonneg
#print axioms Lane131Delta.fStep_zero_eq_one
#print axioms Lane131Delta.fStep_nonneg
#print axioms Lane131Delta.autocorr_eq_zero_of_le
#print axioms Lane131Delta.fStep_eq_zero_of_ge
#print axioms Lane131Delta.fStep_eq_affine_on_closed_piece
#print axioms Lane131Delta.integral_fStep_piece
#print axioms Lane131Delta.sum_integral_fStep_piece
#print axioms Lane131Delta.intervalIntegrable_fStep_piece
#print axioms Lane131Delta.integral_fStep_zero_to
#print axioms Lane131Delta.integral_fStep_Ioi_eq_sum
#print axioms Lane131Delta.hSum_c13
#print axioms Lane131Delta.hAssembly_c13_of_sum
#print axioms Lane131Delta.fPole_c13_of_hIdent
#print axioms Lane131Delta.hIdent_of_pointwise
#print axioms Lane131Delta.false_of_joint_budget
#print axioms Lane131Delta.c13_m1_allowance
#print axioms Lane131Delta.c13_m1_allowance_exact_arch
#print axioms Lane131Delta.integral_fStep_Ioi_eq_trap
#print axioms Lane131Delta.sum_gC13
#print axioms Lane131Delta.R0_gC13
#print axioms Lane131Delta.trapNat_c13
#print axioms Lane131Delta.hAssembly_c13
#print axioms Lane131Delta.fPole_c13_of_hIdent_only
#print axioms Lane131Delta.c13_instantiation_bundle
