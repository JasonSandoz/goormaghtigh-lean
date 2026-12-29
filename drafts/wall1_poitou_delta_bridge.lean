import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Deriv
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import Mathlib.Topology.Algebra.InfiniteSum.Order
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-!
  wall1_poitou_delta_bridge.lean -- Standalone Mathlib-only bridge composing
  the verified `v2` Poitou delta-class lemmas:
    * `drafts/lane131_8_delta_v2.lean` (`fStep` integral, `hAssembly_c13`,
      `fPole_c13_of_hIdent_only`, `c13_m1_allowance`, `c13_instantiation_bundle`)
    * `drafts/lane136_2_delta_v2.lean` (`delta_le_of_three_eps`,
      `delta_le_of_m1_r4_eps`, `coeff_le_of_log_le`, `eps_budgets`,
      `t11_eps_headroom`)
    * `drafts/lane137_4_delta_v2.lean` (`hterm_instantiated`, `hdrop_terms_*`,
      `l5_of_hP_only`)

  Zero `OAI` / `drafts.*` imports.

  ## IMPORTANT SCOPE / WEAKNESS DISCLAIMER
  The conclusion `deltaClass ≤ B` proved by `delta_le_of_poitou_inputs` and
  `c13_delta_le_of_inputs` is a **WEAK** qualitative rank-bound discharge ONLY.
  It does **NOT** de-condition Stoll `σ` curves or establish `finite_index`,
  both of which require the stronger equality `deltaClass = 0`.
  In addition, `PoitouDeltaInputs` explicitly isolates the unproved external
  debts:
    1. `hm1`: the Poitou / BDF08 explicit-formula analytic inequality
       `B < deltaClass → P ≤ A + epsM` (journal-gated; not proved in Mathlib).
    2. `hr4`: the archimedean + pole identification bound
       `B < deltaClass → A ≤ (logDisc - archTerm + hIntegral + 4 * poleIntegral / d) + epsR`.
    3. `hIdent`: the pin/F2 identification
       `poleIntegral = ∫ x in Set.Ioi (0 : ℝ), fStep M g h x`
       (which can be supplied via `hIdent_of_pointwise`).
    4. `hP` and finite witness inputs (`hp`, `hlog`, `hfMin`, `hfDom`, `hp'`,
       `hfA'`): the verified prime witness sum decomposition splitting `P` into
       the witness analytic sum plus nonnegative dropped terms.
    5. `hmargin` and `heps`: the rational lower bound on the verified witness
       `foldl` sum beats the ceiling by `margin > epsM + epsR`.

  No `sorry`, `admit`, `native_decide`, or custom `axiom` is used.
-/

open MeasureTheory

namespace Wall1PoitouDeltaBridge

/-! ### 1. Autocorrelation test function and pole term (from `lane131_8_delta_v2`) -/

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

/-- Exact rational prime-witness term formula matching `PoitouBDDFCert.witnessTermLower`. -/
def witnessTermLower (mult p m : ℕ) (logLB fMin : ℚ) : ℚ :=
  (4 * (mult : ℚ) * logLB / ((p ^ m + 1 : ℕ) : ℚ)) * fMin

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
  · have hx : x = ((k : ℝ) + 1) * (h : ℝ) := heq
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

/-- Generic `hAssembly` shape, unconditional for every `M`, `g`, `h > 0`. -/
theorem integral_fStep_Ioi_eq_trap (M : ℕ) (g : Fin M → ℕ)
    {h : ℚ} (hh : 0 < h) :
    (∫ x in Set.Ioi (0 : ℝ), fStep M g h x)
      = (h : ℝ) * ∑ k ∈ Finset.range M,
          ((fRat M g k : ℝ) + (fRat M g (k + 1) : ℝ)) / 2 := by
  rw [integral_fStep_Ioi_eq_sum M g hh,
    sum_integral_fStep_piece M g hh]

theorem hIdent_of_pointwise (M : ℕ) (g : Fin M → ℕ) (h : ℚ)
    (poleIntegral : ℝ) (fAnalytic : ℝ → ℝ)
    (hpin : poleIntegral = ∫ x in Set.Ioi (0 : ℝ), fAnalytic x)
    (hF2 : ∀ x : ℝ, 0 < x → fAnalytic x = fStep M g h x) :
    poleIntegral = ∫ x in Set.Ioi (0 : ℝ), fStep M g h x := by
  rw [hpin]
  exact setIntegral_congr_fun measurableSet_Ioi (fun x hx => hF2 x hx)

/-- Generic pole-term identification from `hIdent` and the trapezoid identity
    `∑_{k < M} (autocorr k + autocorr (k + 1)) = (∑ g)^2`. -/
theorem fPole_of_hIdent_and_trap (M : ℕ) (g : Fin M → ℕ)
    {h : ℚ} (hh : 0 < h) (d : ℕ) (poleIntegral : ℝ)
    (hR0 : R0 M g ≠ 0)
    (htrap : (∑ k ∈ Finset.range M,
        (autocorr M g k + autocorr M g (k + 1)))
        = (∑ i : Fin M, g i) ^ 2)
    (hIdent : poleIntegral = ∫ x in Set.Ioi (0 : ℝ), fStep M g h x) :
    4 * poleIntegral / (d : ℝ) = (poleTerm M g h d : ℝ) := by
  rw [hIdent, integral_fStep_Ioi_eq_trap M g hh]
  have hterm : ∀ k ∈ Finset.range M,
      ((fRat M g k : ℝ) + (fRat M g (k + 1) : ℝ)) / 2
        = ((autocorr M g k + autocorr M g (k + 1) : ℕ) : ℝ)
          / (2 * (R0 M g : ℝ)) := by
    intro k _
    unfold fRat
    push_cast
    ring
  rw [Finset.sum_congr rfl hterm, ← Finset.sum_div, ← Nat.cast_sum, htrap]
  unfold poleTerm
  have hR0R : (R0 M g : ℝ) ≠ 0 := by exact_mod_cast hR0
  push_cast
  ring

/-! ### 2. Witness sum, dropped terms, and three-eps budget (from `lane136_2` & `lane137_4`) -/

theorem foldl_add_eq {ι : Type*} (term : ι → ℝ) :
    ∀ (l : List ι) (acc : ℝ),
      l.foldl (fun a w => a + term w) acc = acc + (l.map term).sum
  | [], acc => by simp
  | w :: l, acc => by
      simp only [List.foldl_cons, List.map_cons, List.sum_cons]
      rw [foldl_add_eq term l (acc + term w)]
      ring

theorem cast_foldl_add {ι : Type*} (term : ι → ℚ) :
    ∀ (l : List ι) (acc : ℚ),
      ((l.foldl (fun a w => a + term w) acc : ℚ) : ℝ)
        = l.foldl (fun a w => a + (term w : ℝ)) (acc : ℝ)
  | [], acc => by simp
  | w :: l, acc => by
      simp only [List.foldl_cons]
      rw [cast_foldl_add term l (acc + term w)]
      push_cast
      rfl

theorem sum_le_sum_of_termwise {ι : Type*}
    (lower analytic : ι → ℝ) :
    ∀ l : List ι, (∀ w ∈ l, lower w ≤ analytic w) →
      (l.map lower).sum ≤ (l.map analytic).sum
  | [], _ => by simp
  | w :: l, h => by
      simp only [List.map_cons, List.sum_cons]
      exact add_le_add (h w (by simp))
        (sum_le_sum_of_termwise lower analytic l
          (fun u hu => h u (List.mem_cons_of_mem w hu)))

theorem coeff_le_of_log_le (mult p m : ℕ) (logLB logp : ℝ)
    (hlog : logLB ≤ logp) :
    4 * (mult : ℝ) * logLB / ((p : ℝ) ^ m + 1)
      ≤ 4 * (mult : ℝ) * logp / ((p : ℝ) ^ m + 1) :=
  div_le_div_of_nonneg_right
    (mul_le_mul_of_nonneg_left hlog (by positivity)) (by positivity)

theorem coeffTrue_nonneg (mult p m : ℕ) (hp : 1 ≤ p) :
    0 ≤ 4 * (mult : ℝ) * Real.log (p : ℝ) / ((p : ℝ) ^ m + 1) := by
  apply div_nonneg _ (by positivity)
  apply mul_nonneg (by positivity)
  exact Real.log_nonneg (by exact_mod_cast hp)

theorem analytic_term_nonneg (mult p m : ℕ) (fA : ℝ)
    (hp : 1 ≤ p) (hfA : 0 ≤ fA) :
    0 ≤ (4 * (mult : ℝ) * Real.log (p : ℝ) / ((p : ℝ) ^ m + 1)) * fA :=
  mul_nonneg (coeffTrue_nonneg mult p m hp) hfA

theorem fMin_nonneg (fLo fHi : ℚ) :
    0 ≤ max 0 (min fLo fHi) :=
  le_max_left 0 _

theorem hterm_instantiated (mult p m : ℕ) (logLB fMin : ℚ)
    (fA : ℝ) (hp : 1 ≤ p)
    (hlog : (logLB : ℝ) ≤ Real.log (p : ℝ))
    (hfMin : 0 ≤ fMin) (hfDom : (fMin : ℝ) ≤ fA) :
    (witnessTermLower mult p m logLB fMin : ℝ)
      ≤ (4 * (mult : ℝ) * Real.log (p : ℝ) / ((p : ℝ) ^ m + 1)) * fA := by
  unfold witnessTermLower
  have hcast :
      (((4 * (mult : ℚ) * logLB / ((p ^ m + 1 : ℕ) : ℚ)) * fMin : ℚ) : ℝ)
        = (4 * (mult : ℝ) * (logLB : ℝ) / ((p : ℝ) ^ m + 1))
            * (fMin : ℝ) := by
    push_cast
    ring
  rw [hcast]
  exact mul_le_mul (coeff_le_of_log_le mult p m (logLB : ℝ) (Real.log (p : ℝ)) hlog)
    hfDom (by exact_mod_cast hfMin) (coeffTrue_nonneg mult p m hp)

theorem hdrop_list {ι : Type*} (analytic : ι → ℝ) :
    ∀ l : List ι, (∀ w ∈ l, 0 ≤ analytic w) →
      0 ≤ (l.map analytic).sum
  | [], _ => by simp
  | w :: l, h => by
      simp only [List.map_cons, List.sum_cons]
      exact add_nonneg (h w (by simp))
        (hdrop_list analytic l
          (fun u hu => h u (List.mem_cons_of_mem w hu)))

theorem hdrop_terms_list {ι : Type*} (l : List ι)
    (mult p m : ι → ℕ) (fA : ι → ℝ)
    (hp : ∀ w ∈ l, 1 ≤ p w) (hfA : ∀ w ∈ l, 0 ≤ fA w) :
    0 ≤ (l.map (fun w =>
      (4 * (mult w : ℝ) * Real.log (p w : ℝ)
        / ((p w : ℝ) ^ (m w) + 1)) * fA w)).sum :=
  hdrop_list _ l (fun w hw =>
    analytic_term_nonneg (mult w) (p w) (m w) (fA w)
      (hp w hw) (hfA w hw))

theorem hdrop_terms_finset {ι : Type*} (s : Finset ι)
    (mult p m : ι → ℕ) (fA : ι → ℝ)
    (hp : ∀ w ∈ s, 1 ≤ p w) (hfA : ∀ w ∈ s, 0 ≤ fA w) :
    0 ≤ ∑ w ∈ s,
      (4 * (mult w : ℝ) * Real.log (p w : ℝ)
        / ((p w : ℝ) ^ (m w) + 1)) * fA w :=
  Finset.sum_nonneg (fun w hw =>
    analytic_term_nonneg (mult w) (p w) (m w) (fA w)
      (hp w hw) (hfA w hw))

theorem hdrop_terms_tsum {ι : Type*}
    (mult p m : ι → ℕ) (fA : ι → ℝ)
    (hp : ∀ i, 1 ≤ p i) (hfA : ∀ i, 0 ≤ fA i) :
    0 ≤ ∑' i,
      (4 * (mult i : ℝ) * Real.log (p i : ℝ)
        / ((p i : ℝ) ^ (m i) + 1)) * fA i :=
  tsum_nonneg (fun i =>
    analytic_term_nonneg (mult i) (p i) (m i) (fA i)
      (hp i) (hfA i))

theorem l5_of_hP_only {ι κ : Type*} (l : List ι) (l' : List κ)
    (mult p m : ι → ℕ) (logLB fMin : ι → ℚ) (fA : ι → ℝ)
    (mult' p' m' : κ → ℕ) (fA' : κ → ℝ) (P : ℝ)
    (hp : ∀ w ∈ l, 1 ≤ p w)
    (hlog : ∀ w ∈ l, (logLB w : ℝ) ≤ Real.log (p w : ℝ))
    (hfMin : ∀ w ∈ l, 0 ≤ fMin w)
    (hfDom : ∀ w ∈ l, (fMin w : ℝ) ≤ fA w)
    (hp' : ∀ w ∈ l', 1 ≤ p' w)
    (hfA' : ∀ w ∈ l', 0 ≤ fA' w)
    (hP : P = (l.map (fun w =>
        (4 * (mult w : ℝ) * Real.log (p w : ℝ)
          / ((p w : ℝ) ^ (m w) + 1)) * fA w)).sum
      + (l'.map (fun w =>
        (4 * (mult' w : ℝ) * Real.log (p' w : ℝ)
          / ((p' w : ℝ) ^ (m' w) + 1)) * fA' w)).sum) :
    l.foldl (fun a w => a + (witnessTermLower (mult w) (p w) (m w) (logLB w) (fMin w) : ℝ)) 0
      ≤ P := by
  rw [foldl_add_eq, zero_add, hP]
  exact le_trans
    (sum_le_sum_of_termwise _ _ l (fun w hw =>
      hterm_instantiated (mult w) (p w) (m w) (logLB w)
        (fMin w) (fA w) (hp w hw) (hlog w hw) (hfMin w hw)
        (hfDom w hw)))
    (le_add_of_nonneg_right
      (hdrop_terms_list l' mult' p' m' fA' hp' hfA'))

theorem delta_le_of_three_eps {B deltaClass : ℕ}
    {W P A C margin epsL epsM epsR : ℝ}
    (hl5 : B < deltaClass → W ≤ P + epsL)
    (hm1 : B < deltaClass → P ≤ A + epsM)
    (hr4 : B < deltaClass → A ≤ C + epsR)
    (hmargin : C + margin ≤ W)
    (heps : epsL + epsM + epsR < margin) :
    deltaClass ≤ B := by
  by_contra hgt
  have hlt : B < deltaClass := Nat.lt_of_not_ge hgt
  have h1 := hl5 hlt
  have h2 := hm1 hlt
  have h3 := hr4 hlt
  linarith

theorem delta_le_of_m1_r4_eps {B deltaClass : ℕ}
    {W P A C margin epsM epsR : ℝ}
    (hl5 : B < deltaClass → W ≤ P)
    (hm1 : B < deltaClass → P ≤ A + epsM)
    (hr4 : B < deltaClass → A ≤ C + epsR)
    (hmargin : C + margin ≤ W)
    (heps : epsM + epsR < margin) :
    deltaClass ≤ B :=
  delta_le_of_three_eps (epsL := 0)
    (fun h => by have := hl5 h; linarith) hm1 hr4 hmargin
    (by linarith)

theorem eps_budgets :
    (1 : ℝ) / 3 + 1 / 3 + 1 / 3 < 1049078 / 1048576
      ∧ (1 : ℝ) / 20 + 1 / 20 + 1 / 20 < 163114 / 1048576
      ∧ (1 : ℝ) / 3 + 1 / 3 + 1 / 3 < 1051592 / 1048576
      ∧ (1 : ℝ) / 5 + 1 / 5 + 1 / 5 < 726401 / 1048576 := by
  norm_num

theorem t11_eps_headroom :
    (163114 : ℝ) / 1048576 - 3 / 20 = 14569 / 2621440 := by
  norm_num

/-! ### 3. Unified `PoitouDeltaInputs` bridge (WEAK `deltaClass ≤ B` ONLY) -/

/-- Explicit bundle of all remaining inputs required to conclude the WEAK
    qualitative bound `deltaClass ≤ B` via the Poitou / BDF08 explicit formula.

    This does NOT imply `deltaClass = 0`, does NOT de-condition Stoll `σ`
    curves, and does NOT establish `finite_index`. -/
structure PoitouDeltaInputs
    (B deltaClass M : ℕ) (g : Fin M → ℕ) (h : ℚ) (ι κ : Type*) where
  /-- Positive step width of the autocorrelation test function `fStep`. -/
  hh : 0 < h
  /-- Nonzero autocorrelation energy `R0`. -/
  hR0 : R0 M g ≠ 0
  /-- Trapezoid autocorrelation identity `(∑ g)^2`. -/
  htrap : (∑ k ∈ Finset.range M,
      (autocorr M g k + autocorr M g (k + 1)))
      = (∑ i : Fin M, g i) ^ 2
  /-- Certified witness list and dropped prime-term list. -/
  witnesses : List ι
  dropped : List κ
  mult : ι → ℕ
  p : ι → ℕ
  m : ι → ℕ
  logLB : ι → ℚ
  fMin : ι → ℚ
  fA : ι → ℝ
  mult' : κ → ℕ
  p' : κ → ℕ
  m' : κ → ℕ
  fA' : κ → ℝ
  /-- Analytic explicit-formula quantities and tolerances. -/
  P : ℝ
  A : ℝ
  logDisc : ℝ
  archTerm : ℝ
  hIntegral : ℝ
  poleIntegral : ℝ
  margin : ℝ
  epsM : ℝ
  epsR : ℝ
  /-- Pin/F2 identification relating the analytic pole integral to `fStep`. -/
  hIdent : poleIntegral = ∫ x in Set.Ioi (0 : ℝ), fStep M g h x
  /-- Witness-level soundness inputs (L3.4 log lower bound + `fDom` + signs). -/
  hp : ∀ w ∈ witnesses, 1 ≤ p w
  hlog : ∀ w ∈ witnesses, (logLB w : ℝ) ≤ Real.log (p w : ℝ)
  hfMin : ∀ w ∈ witnesses, 0 ≤ fMin w
  hfDom : ∀ w ∈ witnesses, (fMin w : ℝ) ≤ fA w
  /-- Dropped-term nonnegativity inputs (`p' ≥ 1` and `f2.2`). -/
  hp' : ∀ w ∈ dropped, 1 ≤ p' w
  hfA' : ∀ w ∈ dropped, 0 ≤ fA' w
  /-- Prime-sum decomposition (`m2pin` / `witnessData` / `w5`): owed debt. -/
  hP : B < deltaClass →
    P = (witnesses.map (fun w =>
        (4 * (mult w : ℝ) * Real.log (p w : ℝ)
          / ((p w : ℝ) ^ (m w) + 1)) * fA w)).sum
      + (dropped.map (fun w =>
        (4 * (mult' w : ℝ) * Real.log (p' w : ℝ)
          / ((p' w : ℝ) ^ (m' w) + 1)) * fA' w)).sum
  /-- Poitou / BDF08 explicit-formula analytic inequality (journal-gated debt). -/
  hm1 : B < deltaClass → P ≤ A + epsM
  /-- Archimedean + pole upper bound with tolerance `epsR`. -/
  hr4 : B < deltaClass →
    A ≤ (logDisc - archTerm + hIntegral
      + 4 * poleIntegral / ((2 ^ (B + 1) : ℕ) : ℝ)) + epsR
  /-- Certified rational witness lower sum beats the exact pole-term ceiling by `margin`. -/
  hmargin :
    (logDisc - archTerm + hIntegral + (poleTerm M g h (2 ^ (B + 1)) : ℝ)) + margin
      ≤ ((witnesses.foldl (fun a w =>
          a + witnessTermLower (mult w) (p w) (m w) (logLB w) (fMin w)) 0 : ℚ) : ℝ)
  /-- Joint tolerance budget strictly below the margin. -/
  heps : epsM + epsR < margin

/-- Single unified bridge theorem reducing the WEAK bound `deltaClass ≤ B` to
    `PoitouDeltaInputs`. Combines `fPole_of_hIdent_and_trap`, `cast_foldl_add`,
    `l5_of_hP_only`, and `delta_le_of_m1_r4_eps`.

    Reminder: `deltaClass ≤ B` is a WEAK rank bound only and does NOT establish
    `deltaClass = 0`, de-condition Stoll `σ` curves, or yield `finite_index`. -/
theorem delta_le_of_poitou_inputs
    {B deltaClass M : ℕ} {g : Fin M → ℕ} {h : ℚ} {ι κ : Type*}
    (inp : PoitouDeltaInputs B deltaClass M g h ι κ) :
    deltaClass ≤ B := by
  have hpole :
      4 * inp.poleIntegral / ((2 ^ (B + 1) : ℕ) : ℝ)
        = (poleTerm M g h (2 ^ (B + 1)) : ℝ) :=
    fPole_of_hIdent_and_trap M g inp.hh (2 ^ (B + 1)) inp.poleIntegral
      inp.hR0 inp.htrap inp.hIdent
  have hl5 : B < deltaClass →
      ((inp.witnesses.foldl (fun a w =>
          a + witnessTermLower (inp.mult w) (inp.p w) (inp.m w)
            (inp.logLB w) (inp.fMin w)) 0 : ℚ) : ℝ) ≤ inp.P := by
    intro hlt
    rw [cast_foldl_add, Rat.cast_zero]
    exact l5_of_hP_only inp.witnesses inp.dropped
      inp.mult inp.p inp.m inp.logLB inp.fMin inp.fA
      inp.mult' inp.p' inp.m' inp.fA' inp.P
      inp.hp inp.hlog inp.hfMin inp.hfDom inp.hp' inp.hfA' (inp.hP hlt)
  have hr4' : B < deltaClass →
      inp.A ≤ (inp.logDisc - inp.archTerm + inp.hIntegral
        + (poleTerm M g h (2 ^ (B + 1)) : ℝ)) + inp.epsR := by
    intro hlt
    have := inp.hr4 hlt
    rwa [hpole] at this
  exact delta_le_of_m1_r4_eps hl5 inp.hm1 hr4' inp.hmargin inp.heps

/-! ### 4. Exact C13 numerical bundle (from `lane131_8_delta_v2`) -/

theorem hSum_c13 :
    (∫ x in Set.Ioi (0 : ℝ), fStep 195 gC13 (1 / 2) x)
      = ∑ k ∈ Finset.range 195,
          ∫ x in ((k : ℝ) * ((1 / 2 : ℚ) : ℝ))..(((k : ℝ) + 1) * ((1 / 2 : ℚ) : ℝ)),
            fStep 195 gC13 (1 / 2) x :=
  integral_fStep_Ioi_eq_sum 195 gC13 (by norm_num)

theorem sum_gC13 : (∑ i : Fin 195, gC13 i) = 8515 := by
  decide +kernel

theorem R0_gC13 : R0 195 gC13 = 461955 := by
  decide +kernel

theorem trapNat_c13 :
    (∑ k ∈ Finset.range 195,
      (autocorr 195 gC13 k + autocorr 195 gC13 (k + 1)))
      = 72505225 := by
  decide +kernel

theorem trap_eq_sum_sq_c13 :
    (∑ k ∈ Finset.range 195,
      (autocorr 195 gC13 k + autocorr 195 gC13 (k + 1)))
      = (∑ i : Fin 195, gC13 i) ^ 2 := by
  rw [trapNat_c13, sum_gC13]
  norm_num

theorem hAssembly_c13 :
    (∫ x in Set.Ioi (0 : ℝ), fStep 195 gC13 (1 / 2) x)
      = 1115465 / 28428 := by
  rw [integral_fStep_Ioi_eq_trap 195 gC13 (by norm_num)]
  have hterm : ∀ k ∈ Finset.range 195,
      ((fRat 195 gC13 k : ℝ) + (fRat 195 gC13 (k + 1) : ℝ)) / 2
        = ((autocorr 195 gC13 k
            + autocorr 195 gC13 (k + 1) : ℕ) : ℝ)
          / (2 * 461955) := by
    intro k _
    unfold fRat
    rw [R0_gC13]
    push_cast
    ring
  rw [Finset.sum_congr rfl hterm, ← Finset.sum_div,
    ← Nat.cast_sum, trapNat_c13]
  norm_num

theorem poleTerm_c13 :
    poleTerm 195 gC13 (1 / 2) 512 = 1115465 / 3638784 := by
  unfold poleTerm
  rw [sum_gC13, R0_gC13]
  norm_num

theorem fPole_c13_of_hIdent_only (poleIntegral : ℝ)
    (hIdent : poleIntegral
      = ∫ x in Set.Ioi (0 : ℝ), fStep 195 gC13 (1 / 2) x) :
    4 * poleIntegral / ((512 : ℕ) : ℝ)
      = (poleTerm 195 gC13 (1 / 2) 512 : ℝ) :=
  fPole_of_hIdent_and_trap 195 gC13 (by norm_num) 512 poleIntegral
    (by rw [R0_gC13]; norm_num) trap_eq_sum_sq_c13 hIdent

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

theorem c13_instantiation_bundle :
    (fStep 195 gC13 (1 / 2) 0 = 1
      ∧ ∀ x : ℝ, 0 ≤ fStep 195 gC13 (1 / 2) x)
    ∧ (∫ x in Set.Ioi (0 : ℝ), fStep 195 gC13 (1 / 2) x)
      = ∫ x in Set.Ioi (0 : ℝ), fStep 195 gC13 (1 / 2) x :=
  ⟨⟨fStep_zero_eq_one 195 gC13 (1 / 2)
      (by rw [R0_gC13]; norm_num),
    fun x => fStep_nonneg 195 gC13 (by norm_num) x⟩, rfl⟩

/-- Combined exact C13 numerical bundle: unconditional `fStep` integral,
    exact `poleTerm`, conditional `fPole` modulo `hIdent` alone, exact `m1`
    allowances against margin `1051592 / 1048576`, and `f2` instantiation. -/
theorem c13_poitou_numerical_bundle :
    (∑ i : Fin 195, gC13 i) = 8515
      ∧ R0 195 gC13 = 461955
      ∧ (∑ k ∈ Finset.range 195,
          (autocorr 195 gC13 k + autocorr 195 gC13 (k + 1))) = 72505225
      ∧ (∫ x in Set.Ioi (0 : ℝ), fStep 195 gC13 (1 / 2) x) = 1115465 / 28428
      ∧ poleTerm 195 gC13 (1 / 2) 512 = 1115465 / 3638784
      ∧ (∀ poleIntegral : ℝ,
          poleIntegral = ∫ x in Set.Ioi (0 : ℝ), fStep 195 gC13 (1 / 2) x →
          4 * poleIntegral / ((512 : ℕ) : ℝ)
            = (poleTerm 195 gC13 (1 / 2) 512 : ℝ))
      ∧ (∀ epsM epsA : ℝ,
          epsA ≤ 12 * (350017 / 4441875 : ℝ) →
          epsM < 11116962729 / 194068480000 →
          epsM + epsA < 1051592 / 1048576)
      ∧ (fStep 195 gC13 (1 / 2) 0 = 1
          ∧ ∀ x : ℝ, 0 ≤ fStep 195 gC13 (1 / 2) x) :=
  ⟨sum_gC13, R0_gC13, trapNat_c13, hAssembly_c13, poleTerm_c13,
   fPole_c13_of_hIdent_only,
   fun _ _ hA hM => c13_m1_allowance hA hM,
   c13_instantiation_bundle.1⟩

/-- C13 specialization of `delta_le_of_poitou_inputs` at `B = 8` (`d = 2^9 = 512`),
    discharging `hh`, `hR0`, `htrap`, and the exact margin allowance
    (`1051592 / 1048576`) unconditionally. WEAK bound `deltaClass ≤ 8` ONLY. -/
theorem c13_delta_le_of_inputs {deltaClass : ℕ} {ι κ : Type*}
    (witnesses : List ι) (dropped : List κ)
    (mult p m : ι → ℕ) (logLB fMin : ι → ℚ) (fA : ι → ℝ)
    (mult' p' m' : κ → ℕ) (fA' : κ → ℝ)
    (P A logDisc archTerm hIntegral poleIntegral epsM epsR : ℝ)
    (hIdent : poleIntegral = ∫ x in Set.Ioi (0 : ℝ), fStep 195 gC13 (1 / 2) x)
    (hp : ∀ w ∈ witnesses, 1 ≤ p w)
    (hlog : ∀ w ∈ witnesses, (logLB w : ℝ) ≤ Real.log (p w : ℝ))
    (hfMin : ∀ w ∈ witnesses, 0 ≤ fMin w)
    (hfDom : ∀ w ∈ witnesses, (fMin w : ℝ) ≤ fA w)
    (hp' : ∀ w ∈ dropped, 1 ≤ p' w)
    (hfA' : ∀ w ∈ dropped, 0 ≤ fA' w)
    (hP : 8 < deltaClass →
      P = (witnesses.map (fun w =>
          (4 * (mult w : ℝ) * Real.log (p w : ℝ)
            / ((p w : ℝ) ^ (m w) + 1)) * fA w)).sum
        + (dropped.map (fun w =>
          (4 * (mult' w : ℝ) * Real.log (p' w : ℝ)
            / ((p' w : ℝ) ^ (m' w) + 1)) * fA' w)).sum)
    (hm1 : 8 < deltaClass → P ≤ A + epsM)
    (hr4 : 8 < deltaClass →
      A ≤ (logDisc - archTerm + hIntegral
        + 4 * poleIntegral / ((512 : ℕ) : ℝ)) + epsR)
    (hmargin :
      (logDisc - archTerm + hIntegral + (1115465 / 3638784 : ℝ))
          + (1051592 / 1048576 : ℝ)
        ≤ ((witnesses.foldl (fun a w =>
            a + witnessTermLower (mult w) (p w) (m w) (logLB w) (fMin w)) 0 : ℚ) : ℝ))
    (hEpsR : epsR ≤ 12 * (350017 / 4441875 : ℝ))
    (hEpsM : epsM < 11116962729 / 194068480000) :
    deltaClass ≤ 8 := by
  have inp : PoitouDeltaInputs 8 deltaClass 195 gC13 (1 / 2) ι κ := {
    hh := by norm_num
    hR0 := by rw [R0_gC13]; norm_num
    htrap := trap_eq_sum_sq_c13
    witnesses := witnesses
    dropped := dropped
    mult := mult
    p := p
    m := m
    logLB := logLB
    fMin := fMin
    fA := fA
    mult' := mult'
    p' := p'
    m' := m'
    fA' := fA'
    P := P
    A := A
    logDisc := logDisc
    archTerm := archTerm
    hIntegral := hIntegral
    poleIntegral := poleIntegral
    margin := 1051592 / 1048576
    epsM := epsM
    epsR := epsR
    hIdent := hIdent
    hp := hp
    hlog := hlog
    hfMin := hfMin
    hfDom := hfDom
    hp' := hp'
    hfA' := hfA'
    hP := hP
    hm1 := hm1
    hr4 := by
      intro hlt
      simpa using hr4 hlt
    hmargin := by
      have hpoleEq : (poleTerm 195 gC13 (1 / 2) (2 ^ (8 + 1)) : ℝ)
          = 1115465 / 3638784 := by
        have h512 : (2 ^ (8 + 1) : ℕ) = 512 := by norm_num
        rw [h512, poleTerm_c13]
        norm_num
      rwa [hpoleEq]
    heps := c13_m1_allowance hEpsR hEpsM
  }
  exact delta_le_of_poitou_inputs inp

end Wall1PoitouDeltaBridge

#print axioms Wall1PoitouDeltaBridge.integral_fStep_Ioi_eq_trap
#print axioms Wall1PoitouDeltaBridge.hIdent_of_pointwise
#print axioms Wall1PoitouDeltaBridge.fPole_of_hIdent_and_trap
#print axioms Wall1PoitouDeltaBridge.coeff_le_of_log_le
#print axioms Wall1PoitouDeltaBridge.hterm_instantiated
#print axioms Wall1PoitouDeltaBridge.hdrop_terms_list
#print axioms Wall1PoitouDeltaBridge.hdrop_terms_finset
#print axioms Wall1PoitouDeltaBridge.hdrop_terms_tsum
#print axioms Wall1PoitouDeltaBridge.l5_of_hP_only
#print axioms Wall1PoitouDeltaBridge.delta_le_of_three_eps
#print axioms Wall1PoitouDeltaBridge.delta_le_of_m1_r4_eps
#print axioms Wall1PoitouDeltaBridge.eps_budgets
#print axioms Wall1PoitouDeltaBridge.t11_eps_headroom
#print axioms Wall1PoitouDeltaBridge.delta_le_of_poitou_inputs
#print axioms Wall1PoitouDeltaBridge.hSum_c13
#print axioms Wall1PoitouDeltaBridge.sum_gC13
#print axioms Wall1PoitouDeltaBridge.R0_gC13
#print axioms Wall1PoitouDeltaBridge.trapNat_c13
#print axioms Wall1PoitouDeltaBridge.trap_eq_sum_sq_c13
#print axioms Wall1PoitouDeltaBridge.hAssembly_c13
#print axioms Wall1PoitouDeltaBridge.poleTerm_c13
#print axioms Wall1PoitouDeltaBridge.fPole_c13_of_hIdent_only
#print axioms Wall1PoitouDeltaBridge.c13_m1_allowance
#print axioms Wall1PoitouDeltaBridge.c13_m1_allowance_exact_arch
#print axioms Wall1PoitouDeltaBridge.c13_instantiation_bundle
#print axioms Wall1PoitouDeltaBridge.c13_poitou_numerical_bundle
#print axioms Wall1PoitouDeltaBridge.c13_delta_le_of_inputs
