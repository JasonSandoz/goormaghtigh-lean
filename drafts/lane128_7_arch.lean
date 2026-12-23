-- lane128_7_arch.lean -- Poitou arch consumption, integral
-- monotonicity wiring (step (b) of lane128_5's arch debt list).
-- H2 OPEN, closes = 0, delta_paid = t9 only.  Lean UNCHECKED
-- (no local Lean / commit / dispatch in this lane).
--
-- State: lane120 decomposed r4 into r1 + gamma + arch + fPole
-- with arch : archIntegralOf fAnalytic cert.n cert.r1
--   <= archUpper cert.M cert.g cert.stepH cert.n cert.r1,
-- archUpper = (1 - fRat M g 1) * (M1_upper n r1 / h
--   + M2_upper n r1 / h^2)  (rational).
-- lane127_7 quantified the margin as an arch error budget
-- eps < m; lane128_5 showed a factor-k loss in the moment
-- constants is absorbed (k = 2 t11 binding, 13 C13, 9 t14),
-- and listed what arch still owes:
--   (a) fAnalytic identification => pointwise Hughes bound
--       1 - fAnalytic x <= (1 - fRat M g 1) * (x/h + (x/h)^2)
--       (lane120 one_sub_fStep_le once fAnalytic = fStep
--       pinned; linkage f2 alone is insufficient);
--   (b) IntegrableOn + integral monotonicity with
--       Hfun n 1 >= 0 on Ioi 0 => archIntegralOf
--       <= a * M1 + b * M2, M1 = int x * H, M2 = int x^2 * H;
--   (c) crude moment bounds M_i <= k * M_i,upper.
-- This file discharges (b) outright: Hfun_nonneg_of_pos is
-- proved, and arch_le_of_moments derives
--   archIntegralOf f n r1 <= (d/h) * M1up + (d/h^2) * M2up
-- from (a) in pointwise form, the three IntegrableOn facts,
-- and moment bounds int x * H <= M1up, int x^2 * H <= M2up.
-- arch_le_factor_of_moments is the factor-k form lane128_5
-- priced; the three slice corollaries plug in the exact
-- cert scalars (d = 1 - fRat M g 1, h, n, r1 = 1) and the
-- lane127_7 margins, concluding arch <= archUpper + m, i.e.
-- the eps = archUpper * (k - 1) < m consumption shape.
-- Nothing here proves (a), (c), integrability, l5, m1
-- (BDF08 journal gate, Jason's, not decided), hr1, hfPole
-- or witnessData; delta_paid does not move.
-- Definitions Hfun / archIntegralOf are copied verbatim in
-- shape from lane120_poitou.lean (PoitouLinkageNs); drafts
-- are not importable in a slot, so identification at
-- assembly is by shape, as with lane126_2 / lane127_7.
import Mathlib.MeasureTheory.Integral.Bochner.Set
-- Lebesgue.Basic provides the MeasureSpace ℝ instance;
-- without it IntegrableOn/∫ μ autoparam synthesis fails.
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.DerivHyp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

open MeasureTheory

namespace Lane128Arch

/-- Archimedean kernel, lane120 pinned shape. -/
noncomputable def Hfun (n r1 : ℕ) (x : ℝ) : ℝ :=
  (n : ℝ) / Real.sinh x + (r1 : ℝ) / (1 + Real.cosh x)

/-- Archimedean integral, lane120 pinned shape: Bochner
    integral over Ioi 0.  Integrability is NOT asserted by
    the definition (non-integrable integrand integrates to
    0 by convention), so every theorem below carries its
    IntegrableOn hypotheses explicitly. -/
noncomputable def archIntegralOf (f : ℝ → ℝ) (n r1 : ℕ) : ℝ :=
  ∫ x in Set.Ioi (0 : ℝ), (1 - f x) * Hfun n r1 x

/-- Hfun is nonnegative on Ioi 0: sinh x > 0 there and
    1 + cosh x >= 2.  This is the sign fact integral
    monotonicity needs; near x = 0, H ~ n / x, so the
    O(x) Hughes bound on 1 - f is essential and
    1 - f <= 1 alone would not even be integrable. -/
theorem Hfun_nonneg_of_pos (n r1 : ℕ) {x : ℝ} (hx : 0 < x) :
    0 ≤ Hfun n r1 x := by
  unfold Hfun
  apply add_nonneg
  · exact div_nonneg (Nat.cast_nonneg n)
      (le_of_lt (Real.sinh_pos_iff.mpr hx))
  · apply div_nonneg (Nat.cast_nonneg r1)
    have h := Real.one_le_cosh x
    linarith

/-- Pointwise integrand bound from the Hughes bound (a):
    (1 - f x) * H x <= (d/h) * (x * H x)
      + (d/h^2) * (x^2 * H x)  for x > 0,
    where d = 1 - fRat M g 1 >= 0 and h = stepH > 0.
    Pure algebra once H x >= 0 is known; no sign condition
    on 1 - f x is needed. -/
theorem integrand_le_of_hughes {f : ℝ → ℝ} {d h : ℝ}
    {n r1 : ℕ} (hh : 0 < h)
    (hHughes : ∀ x : ℝ, 0 ≤ x →
      1 - f x ≤ d * (x / h + (x / h) ^ 2))
    {x : ℝ} (hx : 0 < x) :
    (1 - f x) * Hfun n r1 x ≤
      (d / h) * (x * Hfun n r1 x) +
        (d / h ^ 2) * (x ^ 2 * Hfun n r1 x) := by
  have hH : 0 ≤ Hfun n r1 x := Hfun_nonneg_of_pos n r1 hx
  have hle : (1 - f x) * Hfun n r1 x ≤
      (d * (x / h + (x / h) ^ 2)) * Hfun n r1 x :=
    mul_le_mul_of_nonneg_right (hHughes x (le_of_lt hx)) hH
  have heq : (d * (x / h + (x / h) ^ 2)) * Hfun n r1 x =
      (d / h) * (x * Hfun n r1 x) +
        (d / h ^ 2) * (x ^ 2 * Hfun n r1 x) := by
    have hhne : h ≠ 0 := ne_of_gt hh
    field_simp
    ring
  rw [heq] at hle
  exact hle

/-- Arch consumption step (b), discharged: pointwise Hughes
    (a) + integrability + moment bounds (c) at whatever
    accuracy M1up / M2up carry give
      archIntegralOf f n r1
        <= (d/h) * M1up + (d/h^2) * M2up.
    With M_iup = M_i,upper this is arch <= archUpper
    (the archUpper form is (d/h) * M1_upper
    + (d/h^2) * M2_upper by ring); with the factor-k
    bounds of lane128_5 it is arch <= k * archUpper,
    see arch_le_factor_of_moments.  Remaining debts are
    exactly the hypotheses: hHughes (fAnalytic = fStep
    identification), the three IntegrableOn facts, and
    the two moment bounds. -/
theorem arch_le_of_moments {f : ℝ → ℝ} {d h M1up M2up : ℝ}
    {n r1 : ℕ} (hd : 0 ≤ d) (hh : 0 < h)
    (hHughes : ∀ x : ℝ, 0 ≤ x →
      1 - f x ≤ d * (x / h + (x / h) ^ 2))
    (hIntArch : IntegrableOn
      (fun x => (1 - f x) * Hfun n r1 x) (Set.Ioi (0 : ℝ)))
    (hInt1 : IntegrableOn
      (fun x => x * Hfun n r1 x) (Set.Ioi (0 : ℝ)))
    (hInt2 : IntegrableOn
      (fun x => x ^ 2 * Hfun n r1 x) (Set.Ioi (0 : ℝ)))
    (hM1 : (∫ x in Set.Ioi (0 : ℝ), x * Hfun n r1 x) ≤ M1up)
    (hM2 : (∫ x in Set.Ioi (0 : ℝ), x ^ 2 * Hfun n r1 x)
      ≤ M2up) :
    archIntegralOf f n r1 ≤
      (d / h) * M1up + (d / h ^ 2) * M2up := by
  have ha : (0 : ℝ) ≤ d / h := div_nonneg hd (le_of_lt hh)
  have hb : (0 : ℝ) ≤ d / h ^ 2 :=
    div_nonneg hd (le_of_lt (pow_pos hh 2))
  have hIntRhs : IntegrableOn
      (fun x => (d / h) * (x * Hfun n r1 x) +
        (d / h ^ 2) * (x ^ 2 * Hfun n r1 x))
      (Set.Ioi (0 : ℝ)) :=
    (hInt1.const_mul (d / h)).add (hInt2.const_mul (d / h ^ 2))
  have hmono : archIntegralOf f n r1 ≤
      ∫ x in Set.Ioi (0 : ℝ),
        ((d / h) * (x * Hfun n r1 x) +
          (d / h ^ 2) * (x ^ 2 * Hfun n r1 x)) := by
    unfold archIntegralOf
    exact setIntegral_mono_on hIntArch hIntRhs
      measurableSet_Ioi
      (fun x hx => integrand_le_of_hughes hh hHughes hx)
  have hsplit :
      (∫ x in Set.Ioi (0 : ℝ),
        ((d / h) * (x * Hfun n r1 x) +
          (d / h ^ 2) * (x ^ 2 * Hfun n r1 x))) =
      (d / h) * (∫ x in Set.Ioi (0 : ℝ), x * Hfun n r1 x) +
        (d / h ^ 2) *
          (∫ x in Set.Ioi (0 : ℝ), x ^ 2 * Hfun n r1 x) := by
    rw [integral_add (hInt1.const_mul (d / h))
      (hInt2.const_mul (d / h ^ 2)),
      integral_const_mul, integral_const_mul]
  rw [hsplit] at hmono
  have h1 : (d / h) *
        (∫ x in Set.Ioi (0 : ℝ), x * Hfun n r1 x) ≤
      (d / h) * M1up := mul_le_mul_of_nonneg_left hM1 ha
  have h2 : (d / h ^ 2) *
        (∫ x in Set.Ioi (0 : ℝ), x ^ 2 * Hfun n r1 x) ≤
      (d / h ^ 2) * M2up := mul_le_mul_of_nonneg_left hM2 hb
  linarith

/-- Factor-k form priced by lane128_5: moment bounds only
    up to k times the certified upper constants still give
    arch <= k * ((d/h) * M1up + (d/h^2) * M2up), i.e.
    arch <= k * archUpper in form.  k = 2 suffices at t11
    (binding), k = 13 at C13, k = 9 at t14, so the four
    moment constants never need their stated accuracy
    (true slacks ~1e-4..1e-6, lane128_5 pricing). -/
theorem arch_le_factor_of_moments {f : ℝ → ℝ}
    {d h k M1up M2up : ℝ} {n r1 : ℕ}
    (hd : 0 ≤ d) (hh : 0 < h)
    (hHughes : ∀ x : ℝ, 0 ≤ x →
      1 - f x ≤ d * (x / h + (x / h) ^ 2))
    (hIntArch : IntegrableOn
      (fun x => (1 - f x) * Hfun n r1 x) (Set.Ioi (0 : ℝ)))
    (hInt1 : IntegrableOn
      (fun x => x * Hfun n r1 x) (Set.Ioi (0 : ℝ)))
    (hInt2 : IntegrableOn
      (fun x => x ^ 2 * Hfun n r1 x) (Set.Ioi (0 : ℝ)))
    (hM1 : (∫ x in Set.Ioi (0 : ℝ), x * Hfun n r1 x)
      ≤ k * M1up)
    (hM2 : (∫ x in Set.Ioi (0 : ℝ), x ^ 2 * Hfun n r1 x)
      ≤ k * M2up) :
    archIntegralOf f n r1 ≤
      k * ((d / h) * M1up + (d / h ^ 2) * M2up) := by
  have h := arch_le_of_moments hd hh hHughes hIntArch
    hInt1 hInt2 hM1 hM2
  have heq : (d / h) * (k * M1up) + (d / h ^ 2) * (k * M2up) =
      k * ((d / h) * M1up + (d / h ^ 2) * M2up) := by ring
  rw [heq] at h
  exact h

/-! ### Slice corollaries (exact cert scalars, r1 = 1)

  M1up = n * 24675/10000 + 13863/10000 and
  M2up = n * 42072/10000 + 32899/10000 are lane120
  M1_upper / M2_upper at r1 = 1; (d/h) * M1up
  + (d/h^2) * M2up is archUpper in form.  Exact values
  (verifier lane128_7_arch.py):
  t11: d = 3/35281, h = 1/4, n = 21,
    form = 6296523/44101250, margin m = 163114/1048576,
    k = 2, (k-1) * form < m, k * form > m (tight).
  C13: d = 1/7107, h = 1/2, n = 25,
    form = 350017/4441875, m = 1051592/1048576, k = 13.
  t14: d = 1/7107, h = 1/2, n = 27,
    form = 1508887/17767500, m = 726401/1048576, k = 9.
  Conclusion arch <= form + m is the lane127_7 quantified
  consumption input with eps = (k-1) * form < m absorbed;
  hypotheses hHughes / integrability / factor-k moments
  remain owed, so delta_paid does not move. -/

/-- t11 (binding slice): factor-2 moments suffice. -/
theorem arch_t11_le_form_add_margin {f : ℝ → ℝ}
    (hHughes : ∀ x : ℝ, 0 ≤ x →
      1 - f x ≤ (3 / 35281 : ℝ) * (x / (1 / 4) +
        (x / (1 / 4)) ^ 2))
    (hIntArch : IntegrableOn
      (fun x => (1 - f x) * Hfun 21 1 x) (Set.Ioi (0 : ℝ)))
    (hInt1 : IntegrableOn
      (fun x => x * Hfun 21 1 x) (Set.Ioi (0 : ℝ)))
    (hInt2 : IntegrableOn
      (fun x => x ^ 2 * Hfun 21 1 x) (Set.Ioi (0 : ℝ)))
    (hM1 : (∫ x in Set.Ioi (0 : ℝ), x * Hfun 21 1 x) ≤
      2 * (21 * (24675 / 10000 : ℝ) + 13863 / 10000))
    (hM2 : (∫ x in Set.Ioi (0 : ℝ), x ^ 2 * Hfun 21 1 x) ≤
      2 * (21 * (42072 / 10000 : ℝ) + 32899 / 10000)) :
    archIntegralOf f 21 1 ≤
      6296523 / 44101250 + 163114 / 1048576 := by
  have h := arch_le_factor_of_moments
    (d := (3 / 35281 : ℝ)) (h := (1 / 4 : ℝ)) (k := (2 : ℝ))
    (M1up := 21 * (24675 / 10000 : ℝ) + 13863 / 10000)
    (M2up := 21 * (42072 / 10000 : ℝ) + 32899 / 10000)
    (n := 21) (r1 := 1)
    (by norm_num) (by norm_num) hHughes hIntArch hInt1
    hInt2 hM1 hM2
  have hform : (2 : ℝ) * ((3 / 35281 / (1 / 4)) *
        (21 * (24675 / 10000 : ℝ) + 13863 / 10000) +
      (3 / 35281 / (1 / 4) ^ 2) *
        (21 * (42072 / 10000 : ℝ) + 32899 / 10000)) =
      2 * (6296523 / 44101250 : ℝ) := by norm_num
  have hmargin : (6296523 / 44101250 : ℝ) <
      163114 / 1048576 := by norm_num
  linarith

/-- C13: factor-13 moments suffice. -/
theorem arch_c13_le_form_add_margin {f : ℝ → ℝ}
    (hHughes : ∀ x : ℝ, 0 ≤ x →
      1 - f x ≤ (1 / 7107 : ℝ) * (x / (1 / 2) +
        (x / (1 / 2)) ^ 2))
    (hIntArch : IntegrableOn
      (fun x => (1 - f x) * Hfun 25 1 x) (Set.Ioi (0 : ℝ)))
    (hInt1 : IntegrableOn
      (fun x => x * Hfun 25 1 x) (Set.Ioi (0 : ℝ)))
    (hInt2 : IntegrableOn
      (fun x => x ^ 2 * Hfun 25 1 x) (Set.Ioi (0 : ℝ)))
    (hM1 : (∫ x in Set.Ioi (0 : ℝ), x * Hfun 25 1 x) ≤
      13 * (25 * (24675 / 10000 : ℝ) + 13863 / 10000))
    (hM2 : (∫ x in Set.Ioi (0 : ℝ), x ^ 2 * Hfun 25 1 x) ≤
      13 * (25 * (42072 / 10000 : ℝ) + 32899 / 10000)) :
    archIntegralOf f 25 1 ≤
      350017 / 4441875 + 1051592 / 1048576 := by
  have h := arch_le_factor_of_moments
    (d := (1 / 7107 : ℝ)) (h := (1 / 2 : ℝ)) (k := (13 : ℝ))
    (M1up := 25 * (24675 / 10000 : ℝ) + 13863 / 10000)
    (M2up := 25 * (42072 / 10000 : ℝ) + 32899 / 10000)
    (n := 25) (r1 := 1)
    (by norm_num) (by norm_num) hHughes hIntArch hInt1
    hInt2 hM1 hM2
  have hform : (13 : ℝ) * ((1 / 7107 / (1 / 2)) *
        (25 * (24675 / 10000 : ℝ) + 13863 / 10000) +
      (1 / 7107 / (1 / 2) ^ 2) *
        (25 * (42072 / 10000 : ℝ) + 32899 / 10000)) =
      13 * (350017 / 4441875 : ℝ) := by norm_num
  have hmargin : 12 * (350017 / 4441875 : ℝ) <
      1051592 / 1048576 := by norm_num
  linarith

/-- t14: factor-9 moments suffice. -/
theorem arch_t14_le_form_add_margin {f : ℝ → ℝ}
    (hHughes : ∀ x : ℝ, 0 ≤ x →
      1 - f x ≤ (1 / 7107 : ℝ) * (x / (1 / 2) +
        (x / (1 / 2)) ^ 2))
    (hIntArch : IntegrableOn
      (fun x => (1 - f x) * Hfun 27 1 x) (Set.Ioi (0 : ℝ)))
    (hInt1 : IntegrableOn
      (fun x => x * Hfun 27 1 x) (Set.Ioi (0 : ℝ)))
    (hInt2 : IntegrableOn
      (fun x => x ^ 2 * Hfun 27 1 x) (Set.Ioi (0 : ℝ)))
    (hM1 : (∫ x in Set.Ioi (0 : ℝ), x * Hfun 27 1 x) ≤
      9 * (27 * (24675 / 10000 : ℝ) + 13863 / 10000))
    (hM2 : (∫ x in Set.Ioi (0 : ℝ), x ^ 2 * Hfun 27 1 x) ≤
      9 * (27 * (42072 / 10000 : ℝ) + 32899 / 10000)) :
    archIntegralOf f 27 1 ≤
      1508887 / 17767500 + 726401 / 1048576 := by
  have h := arch_le_factor_of_moments
    (d := (1 / 7107 : ℝ)) (h := (1 / 2 : ℝ)) (k := (9 : ℝ))
    (M1up := 27 * (24675 / 10000 : ℝ) + 13863 / 10000)
    (M2up := 27 * (42072 / 10000 : ℝ) + 32899 / 10000)
    (n := 27) (r1 := 1)
    (by norm_num) (by norm_num) hHughes hIntArch hInt1
    hInt2 hM1 hM2
  have hform : (9 : ℝ) * ((1 / 7107 / (1 / 2)) *
        (27 * (24675 / 10000 : ℝ) + 13863 / 10000) +
      (1 / 7107 / (1 / 2) ^ 2) *
        (27 * (42072 / 10000 : ℝ) + 32899 / 10000)) =
      9 * (1508887 / 17767500 : ℝ) := by norm_num
  have hmargin : 8 * (1508887 / 17767500 : ℝ) <
      726401 / 1048576 := by norm_num
  linarith

end Lane128Arch

#print axioms Lane128Arch.Hfun_nonneg_of_pos
#print axioms Lane128Arch.integrand_le_of_hughes
#print axioms Lane128Arch.arch_le_of_moments
#print axioms Lane128Arch.arch_le_factor_of_moments
#print axioms Lane128Arch.arch_t11_le_form_add_margin
#print axioms Lane128Arch.arch_c13_le_form_add_margin
#print axioms Lane128Arch.arch_t14_le_form_add_margin
