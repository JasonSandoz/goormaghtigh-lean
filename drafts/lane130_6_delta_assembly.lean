-- lane130_6_delta_assembly.lean -- hAssembly sum identity.
-- H2 OPEN, closes = 0, delta_paid = t9 only (1/11).
-- Lean UNCHECKED (no local Lean / commit / dispatch in lane).
--
-- Risk-isolated companion to lane130_6_delta.lean: this file
-- attempts the ONE named hypothesis hSum there,
--   integral over Ioi 0 of fStep M g h
--     = sum over k < M of piece interval integrals,
-- via adjacent-interval additivity (induction on pieces),
-- tail vanishing for x >= M*h, and Ioc/Ioi union splitting.
-- It is a SEPARATE dispatch target because it guesses more
-- measure-API names (IntervalIntegrable.congr,
-- intervalIntegrable_iff_integrableOn_Ioc_of_le,
-- Set.Ioc_union_Ioi_eq_Ioi, integral_union,
-- intervalIntegral.integral_of_le,
-- intervalIntegral.integral_add_adjacent_intervals,
-- intervalIntegrable_refl, integrableOn_zero) than the main
-- shard; a failure here localises to those names and does
-- not sink the per-piece trapezoid theorem.
-- On PASS: hSum at C13 is discharged, so with lane129_3's
-- trapNat/R0/sum_g values hAssembly and fPole modulo hIdent
-- only follow (lane130_6_delta.fPole_c13_of_hIdent).
-- Definitions shape-copied from lane129_3_delta.lean.
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Deriv
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

open MeasureTheory

namespace Lane130DeltaAssembly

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

/-- C13 plateau weights, lane129_3 shape. -/
def gC13 : Fin 195 → ℕ :=
  fun i => min (i.val + 1) (min (195 - i.val) 65)

/-- Autocorrelation vanishes at and beyond the support
    (lane129_3). -/
theorem autocorr_eq_zero_of_le (M : ℕ) (g : Fin M → ℕ) {k : ℕ}
    (hk : M ≤ k) : autocorr M g k = 0 := by
  unfold autocorr
  apply Finset.sum_eq_zero
  intro i _
  have hnot : ¬ i.val + k < M := by omega
  simp [hnot]

/-- fStep vanishes at and beyond M*h (lane129_3). -/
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

/-- Closed-piece affine formula (lane130_6_delta main shard;
    duplicated so this file is standalone). -/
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
  · have hx : x = ((k : ℝ) + 1) * (h : ℝ) := heq
    have hdiv : x / (h : ℝ) = (k : ℝ) + 1 := by
      rw [hx, mul_div_assoc, div_self hhR.ne', mul_one]
    have hfloor : Nat.floor (x / (h : ℝ)) = k + 1 := by
      rw [hdiv]
      have hcast : ((k : ℝ) + 1) = ((k + 1 : ℕ) : ℝ) := by
        push_cast
        ring
      rw [hcast, Nat.floor_natCast]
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

/-- fStep is interval-integrable on each closed piece:
    it agrees there with an affine (continuous) function. -/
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

/-- Adjacent pieces: interval integral over [0, N*h] is the
    sum of the first N piece integrals, and fStep is
    interval-integrable there.  Induction on N. -/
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
    · simpa using
        (intervalIntegrable_refl (fStep M g h) MeasureTheory.volume 0)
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

/-- The hSum identity, generic: Ioi-0 integral of fStep is
    the sum of its M piece integrals (tail beyond M*h is
    zero, endpoints null via Ioc/Ioi splitting). -/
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
        integral_union hdisj measurableSet_Ioi hintIoc hintTail
    _ = (∫ x in (0 : ℝ)..((M : ℝ) * (h : ℝ)), fStep M g h x)
          + 0 := by
        rw [← intervalIntegral.integral_of_le hMh, htail]
    _ = ∑ k ∈ Finset.range M,
          ∫ x in ((k : ℝ) * (h : ℝ))..(((k : ℝ) + 1) * (h : ℝ)),
            fStep M g h x := by
        rw [add_zero]
        exact hIntM

/-- hSum at C13, in exactly the shape consumed by
    lane130_6_delta.hAssembly_c13_of_sum / fPole_c13_of_hIdent. -/
theorem hSum_c13 :
    (∫ x in Set.Ioi (0 : ℝ), fStep 195 gC13 (1 / 2) x)
      = ∑ k ∈ Finset.range 195,
          ∫ x in ((k : ℝ) * ((1 / 2 : ℚ) : ℝ))
              ..(((k : ℝ) + 1) * ((1 / 2 : ℚ) : ℝ)),
            fStep 195 gC13 (1 / 2) x :=
  integral_fStep_Ioi_eq_sum 195 gC13 (by norm_num)

end Lane130DeltaAssembly

#print axioms Lane130DeltaAssembly.fStep_eq_zero_of_ge
#print axioms Lane130DeltaAssembly.fStep_eq_affine_on_closed_piece
#print axioms Lane130DeltaAssembly.intervalIntegrable_fStep_piece
#print axioms Lane130DeltaAssembly.integral_fStep_zero_to
#print axioms Lane130DeltaAssembly.integral_fStep_Ioi_eq_sum
#print axioms Lane130DeltaAssembly.hSum_c13
