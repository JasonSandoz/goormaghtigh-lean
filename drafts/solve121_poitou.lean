import drafts.PoitouBDDFCert
import Mathlib.Analysis.Complex.Trigonometric
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Analysis.SpecialFunctions.Gamma.Basic
import Mathlib.Analysis.SpecialFunctions.Gamma.BohrMollerup
import Mathlib.Analysis.SpecialFunctions.Gaussian.GaussianIntegral
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.NumberTheory.ZetaValues
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity

/-!
  solve121 lane8 -- Poitou core M1/M2, one real field discharged.

  R3.1 first kernel moment (swarm128_poitou_r3): the n-coefficient
  of `PoitouBDDF.M1_upper` inside `archUpper` / the r4 ingredient
  decomposition (lane120) was the unproved rational assertion
  `c_x_sinh_upper = 24675/10000` bounding `∫ x in Ioi 0, x / sinh x`.
  This file proves the exact value `π^2/4` and the frozen bound.

  Route (odd lattice / Hecke-Gamma): for x > 0,
  `x / sinh x = ∑' k, 2 * x * exp (-((2k+1) * x))` (geometric
  series in `exp (-2x)`); termwise Gamma integral
  `∫ x in Ioi 0, 2 * x * exp (-(a * x)) = 2 / a^2`; interchange by
  summable integral norms; odd zeta-two sum
  `∑' k, 2 / (2k+1)^2 = π^2/4` from `hasSum_zeta_two` split
  even/odd; frozen constant from `Real.pi_lt_d4`.

  This discharges ONE of the four R3.1 kernel moments. It does not
  discharge the other three moments, the arch assembly
  `archIntegralOf ≤ archUpper`, gamma bound, fPole, m1, l5, fDom
  or witness fields. Labels unchanged: delta_paid=0 (t10 row;
  t9 only paid) poitou_owed=1 grh=1 closes=0.

  Slot: heavy-slot kind=lean target=drafts/solve121_poitou.lean
  repo_deps=drafts/PoitouBDDFCert.lean, ref
  Goormaghtigh.goormaghtigh_conjecture.R1.H2.
-/

namespace Solve121Poitou

open MeasureTheory Set

/-- Odd-lattice term of the `x / sinh x` expansion. -/
noncomputable def term (k : ℕ) (x : ℝ) : ℝ :=
  2 * (x * Real.exp (-((2 * (k : ℝ) + 1) * x)))

theorem term_nonneg (k : ℕ) {x : ℝ} (hx : 0 ≤ x) : 0 ≤ term k x := by
  unfold term
  positivity

theorem term_integrable (k : ℕ) :
    IntegrableOn (term k) (Set.Ioi 0) := by
  have ha : (0 : ℝ) < 2 * (k : ℝ) + 1 := by positivity
  have h := integrableOn_rpow_mul_exp_neg_mul_rpow
    (p := (1 : ℝ)) (s := (1 : ℝ)) (b := 2 * (k : ℝ) + 1)
    (by norm_num) (by norm_num) ha
  have h2 := h.const_mul (2 : ℝ)
  refine IntegrableOn.congr_fun h2 (fun x _hx => ?_) measurableSet_Ioi
  unfold term
  simp only [Real.rpow_one]
  have hexp : -(2 * (k : ℝ) + 1) * x = -((2 * (k : ℝ) + 1) * x) := by ring
  rw [hexp]

theorem term_integral (k : ℕ) :
    ∫ x in Set.Ioi 0, term k x = 2 / (2 * (k : ℝ) + 1) ^ 2 := by
  have ha : (0 : ℝ) < 2 * (k : ℝ) + 1 := by positivity
  have h := Real.integral_rpow_mul_exp_neg_mul_Ioi
    (a := (2 : ℝ)) (r := 2 * (k : ℝ) + 1) (by norm_num) ha
  have hcongr : ∫ x in Set.Ioi 0, term k x
      = 2 * ∫ x in Set.Ioi 0,
          x ^ ((2 : ℝ) - 1) * Real.exp (-((2 * (k : ℝ) + 1) * x)) := by
    rw [← integral_const_mul]
    refine setIntegral_congr_fun measurableSet_Ioi (fun x _hx => ?_)
    unfold term
    simp only [show ((2 : ℝ) - 1) = 1 by norm_num, Real.rpow_one] <;> ring
  rw [hcongr, h, Real.Gamma_two]
  have hne : (2 * (k : ℝ) + 1) ≠ 0 := ne_of_gt ha
  rw [show ((2 : ℝ)) = ((2 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]
  field_simp <;> ring

theorem summable_integral_norm_term :
    Summable fun k => ∫ x in Set.Ioi 0, ‖term k x‖ := by
  have heq : (fun k => ∫ x in Set.Ioi 0, ‖term k x‖)
      = fun k : ℕ => 2 / (2 * (k : ℝ) + 1) ^ 2 := by
    funext k
    rw [← term_integral k]
    refine setIntegral_congr_fun measurableSet_Ioi (fun x hx => ?_)
    rw [Real.norm_eq_abs, abs_of_nonneg (term_nonneg k hx.le)]
  rw [heq]
  have hshift : Summable fun k : ℕ => 1 / (((k + 1 : ℕ) : ℝ)) ^ 2 := by
    have h := (summable_nat_add_iff (f := fun n : ℕ => 1 / (n : ℝ) ^ 2) 1).mpr
      hasSum_zeta_two.summable
    simpa using h
  refine Summable.of_nonneg_of_le (fun k => by positivity) (fun k => ?_)
    (hshift.mul_left 2)
  have hk : (0 : ℝ) ≤ (k : ℝ) := Nat.cast_nonneg k
  have hden : (((k + 1 : ℕ) : ℝ)) ^ 2 ≤ (2 * (k : ℝ) + 1) ^ 2 := by
    push_cast
    nlinarith
  have hpos : (0 : ℝ) < (((k + 1 : ℕ) : ℝ)) ^ 2 := by positivity
  calc 2 / (2 * (k : ℝ) + 1) ^ 2
      = 2 * (1 / (2 * (k : ℝ) + 1) ^ 2) := by ring
    _ ≤ 2 * (1 / (((k + 1 : ℕ) : ℝ)) ^ 2) := by
        apply mul_le_mul_of_nonneg_left _ (by norm_num)
        exact one_div_le_one_div_of_le hpos hden

theorem tsum_term_eq (x : ℝ) (hx : 0 < x) :
    (∑' k, term k x) = x / Real.sinh x := by
  have hr0 : (0 : ℝ) ≤ Real.exp (-(2 * x)) := (Real.exp_pos _).le
  have hr1 : Real.exp (-(2 * x)) < 1 := by
    rw [Real.exp_lt_one_iff]
    linarith
  have hterm : ∀ k : ℕ, term k x
      = (2 * x * Real.exp (-x)) * (Real.exp (-(2 * x))) ^ k := by
    intro k
    unfold term
    have hexp : Real.exp (-((2 * (k : ℝ) + 1) * x))
        = Real.exp (-x) * (Real.exp (-(2 * x))) ^ k := by
      rw [← Real.exp_nat_mul]
      rw [← Real.exp_add]
      congr 1
      ring
    rw [hexp]
    ring
  rw [tsum_congr hterm, tsum_mul_left,
    (hasSum_geometric_of_lt_one hr0 hr1).tsum_eq]
  have he : (0 : ℝ) < Real.exp x := Real.exp_pos x
  have he1 : (1 : ℝ) < Real.exp x := Real.one_lt_exp_iff.mpr hx
  rw [Real.sinh_eq]
  have hneg : Real.exp (-x) = (Real.exp x)⁻¹ := Real.exp_neg x
  have hneg2 : Real.exp (-(2 * x)) = ((Real.exp x)⁻¹) ^ 2 := by
    rw [show (-(2 * x)) = (-x) + (-x) by ring, Real.exp_add, hneg]
    ring
  rw [hneg, hneg2]
  have hu : (0 : ℝ) < (Real.exp x)⁻¹ := by positivity
  have hu1 : (Real.exp x)⁻¹ < 1 := inv_lt_one_of_one_lt₀ he1
  have hne2 : (1 : ℝ) - ((Real.exp x)⁻¹) ^ 2 ≠ 0 := by
    have hsq : ((Real.exp x)⁻¹) ^ 2 < 1 := by
      nlinarith [hu, hu1]
    exact ne_of_gt (by linarith)
  have hne3 : Real.exp x - (Real.exp x)⁻¹ ≠ 0 :=
    ne_of_gt (by linarith)
  field_simp [hne2, hne3, he.ne'] <;> ring

theorem odd_zeta_two :
    (∑' k : ℕ, 2 / (2 * (k : ℝ) + 1) ^ 2) = Real.pi ^ 2 / 4 := by
  set f : ℕ → ℝ := fun n => 1 / (n : ℝ) ^ 2 with hf
  have hz : HasSum f (Real.pi ^ 2 / 6) := hasSum_zeta_two
  have hev : HasSum (fun k => f (2 * k)) (Real.pi ^ 2 / 24) := by
    have h := hz.mul_left (1 / 4 : ℝ)
    have hfun : (fun k => (1 / 4 : ℝ) * f k) = (fun k => f (2 * k)) := by
      funext k
      by_cases hk : k = 0
      · simp [hf, hk]
      · have hk' : (k : ℝ) ≠ 0 := by exact_mod_cast hk
        simp only [hf]
        push_cast
        field_simp [hk'] <;> ring
    rw [hfun] at h
    convert h using 1
    ring
  have hodd_summ : Summable (fun k => f (2 * k + 1)) := by
    have hinj : Function.Injective (fun k : ℕ => 2 * k + 1) := by
      intro a b hab
      simp only at hab
      omega
    have h := hz.summable.comp_injective hinj
    simpa [Function.comp_def] using h
  have htot := hev.even_add_odd hodd_summ.hasSum
  have hEq : Real.pi ^ 2 / 24 + (∑' k, f (2 * k + 1))
      = Real.pi ^ 2 / 6 := htot.unique hz
  have hcongr : (∑' k : ℕ, 2 / (2 * (k : ℝ) + 1) ^ 2)
      = 2 * (∑' k, f (2 * k + 1)) := by
    rw [← tsum_mul_left]
    refine tsum_congr (fun k => ?_)
    simp only [hf]
    push_cast
    ring
  rw [hcongr]
  linarith

/-- Exact first archimedean kernel moment: `∫₀^∞ x / sinh x = π²/4`. -/
theorem moment_x_sinh_eq :
    ∫ x in Set.Ioi 0, x / Real.sinh x = Real.pi ^ 2 / 4 := by
  calc ∫ x in Set.Ioi 0, x / Real.sinh x
      = ∫ x in Set.Ioi 0, ∑' k, term k x := by
        refine setIntegral_congr_fun measurableSet_Ioi (fun x hx => ?_)
        exact (tsum_term_eq x hx).symm
    _ = ∑' k, ∫ x in Set.Ioi 0, term k x :=
        (integral_tsum_of_summable_integral_norm
          (fun k => term_integrable k)
          summable_integral_norm_term).symm
    _ = ∑' k : ℕ, 2 / (2 * (k : ℝ) + 1) ^ 2 :=
        tsum_congr (fun k => term_integral k)
    _ = Real.pi ^ 2 / 4 := odd_zeta_two

/-- R3.1 first line, frozen constant: the `c_x_sinh_upper`
    ingredient of `M1_upper` is now a theorem, not an assertion. -/
theorem moment_x_sinh_le :
    ∫ x in Set.Ioi 0, x / Real.sinh x
      ≤ (PoitouBDDF.c_x_sinh_upper : ℝ) := by
  rw [moment_x_sinh_eq]
  have hpi : Real.pi < 31416 / 10000 := by
    have h := Real.pi_lt_d4
    norm_num at h
    linarith
  have hbound : Real.pi ^ 2 / 4 ≤ 24675 / 10000 := by
    have hprod : (0 : ℝ) < (31416 / 10000 - Real.pi)
        * (31416 / 10000 + Real.pi) :=
      mul_pos (by linarith) (by linarith [Real.pi_pos])
    nlinarith
  have hcast : (PoitouBDDF.c_x_sinh_upper : ℝ) = 24675 / 10000 := by
    unfold PoitouBDDF.c_x_sinh_upper
    norm_num
  rw [hcast]
  exact hbound

#print axioms moment_x_sinh_eq
#print axioms moment_x_sinh_le

end Solve121Poitou
