import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
  lane127_7_poitou.lean -- Poitou ceiling / hC consumption wiring:
  the hMargin variant of `delta_class_le_of_linkage`, with the
  margin quantified so it absorbs a ceiling (arch) error budget.

  State (head 8ff14b7): PoitouBDDFCert + import-fix Lean PASS,
  standard axioms; subset margin +1.000858 (t10sub, 790 entries,
  FP scaled margin 1049078 at scale 2^20); hC kernel-discharged
  t10sub (51171411826), t11sub (51180694468), C13sub
  (51180700754); t14 literal hC is guard-dead (p < 2^20 margin
  -4802752, lane124_7) and its bin certificate gives quantified
  hMargin with scaled margin 726401 (lane124_7, EXIT:0
  51186168777).  Consumption = 0, delta_paid = t9 only,
  closes = 0.  The BDF08 journal waiver-vs-fetch decision is
  Jason's and is NOT decided here: m1 enters only as a named
  hypothesis.

  What is new here (not in lane120-126): lane124_7/125_7 left
  "hMargin-variant linkage consumption" owed, and every prior
  consumption theorem used the margin only as a strict
  inequality `ceiling < W`.  This file (a) proves the hMargin
  variant, (b) quantifies it: a margin `ceiling + m <= W`
  absorbs any ceiling-side error `eps < m` in r4, in
  particular an archimedean bound proved only up to
  `arch <= archUpper + eps`, and (c) plugs in the exact FP
  margins per slice, giving explicit arch error budgets:
  t10sub 1049078/1048576, t11sub 163114/1048576,
  C13sub 1051592/1048576, t14bin 726401/1048576.
  The gamma hypothesis shape `3108/1000 <= gl` is exactly
  lane126_2 `gammaLog4pi_ge` (gl = gamma + log (4*pi));
  that file is not imported (drafts are not importable in a
  slot), so it remains a hypothesis here with that exact
  shape.  Nothing here discharges m1, l5, arch, r1, fPole,
  witnessData or hTerm/hAgg; delta_paid does not move.
-/

namespace Lane127Poitou

/-- hMargin variant of `delta_class_le_of_linkage`: the checker
    hypothesis hC is replaced by its spec consequence
    `ceiling < W` (which is all the linkage proof ever used).
    This is the consumption form t14 needs, since no literal
    cert there can pass `checkBDDFMargin` (lane124_7 guard
    audit), while its bin certificate proves hMargin. -/
theorem delta_le_of_hMargin {B deltaClass : ℕ}
    {W P A ceiling : ℝ}
    (l5 : B < deltaClass → W ≤ P)
    (m1 : B < deltaClass → P ≤ A)
    (r4 : B < deltaClass → A ≤ ceiling)
    (hMargin : ceiling < W) :
    deltaClass ≤ B := by
  by_contra hgt
  have hlt : B < deltaClass := Nat.lt_of_not_ge hgt
  have hle : W ≤ ceiling :=
    le_trans (l5 hlt) (le_trans (m1 hlt) (r4 hlt))
  linarith

/-- Quantified-margin consumption: if the certified margin is
    `ceiling + m <= W`, then r4 only needs to hold up to an
    error `eps < m`.  The strictness is load-bearing: at
    `eps = m` the conclusion fails (verifier counterexample). -/
theorem delta_le_of_quantified_margin {B deltaClass : ℕ}
    {W P A ceiling m eps : ℝ}
    (l5 : B < deltaClass → W ≤ P)
    (m1 : B < deltaClass → P ≤ A)
    (r4eps : B < deltaClass → A ≤ ceiling + eps)
    (hMargin : ceiling + m ≤ W)
    (heps : eps < m) :
    deltaClass ≤ B := by
  by_contra hgt
  have hlt : B < deltaClass := Nat.lt_of_not_ge hgt
  have hle : W ≤ ceiling + eps :=
    le_trans (l5 hlt) (le_trans (m1 hlt) (r4eps hlt))
  linarith

/-- Ceiling wiring with an arch error budget.  `A` is the aPin
    shape, `ceiling` the certified `poitouCeilingUpper` shape,
    `gl` stands for `gamma + log (4 * pi)` and `hgamma` is
    exactly lane126_2 `gammaLog4pi_ge`.  Conclusion: r4 holds
    up to the arch error `eps` alone; r1, gamma and fPole
    contribute no error.  Identity behind it, exact:
    ceiling + eps - A = (logDKUpper - logDisc)
      + n * (gl - 3108/1000) + (archUpper + eps - arch)
      + (poleTerm - pole), every summand `>= 0`. -/
theorem ceiling_slack_of_ingredients
    {n logDisc logDKUpper gl r1 arch archUpper pole poleTerm
      eps A ceiling : ℝ}
    (hn : 0 ≤ n)
    (haPin : A = logDisc - n * gl - r1 + arch + pole)
    (hceil : ceiling =
      logDKUpper - n * (3108 / 1000) - r1 + poleTerm + archUpper)
    (hr1 : logDisc ≤ logDKUpper)
    (hgamma : (3108 / 1000 : ℝ) ≤ gl)
    (harch : arch ≤ archUpper + eps)
    (hfPole : pole = poleTerm) :
    A ≤ ceiling + eps := by
  have hmul : n * (3108 / 1000 : ℝ) ≤ n * gl :=
    mul_le_mul_of_nonneg_left hgamma hn
  linarith

/-- Full ceiling/hMargin consumption: quantified margin plus
    the ingredient decomposition.  Remaining named debts are
    exactly l5, m1 (BDF08 journal gate, not decided here),
    hr1, hgamma (lane126_2 shape), harch up to `eps < m`,
    hfPole, and the quantified margin itself (hC spec at
    t10/t11/C13, bin certificate at t14). -/
theorem delta_le_of_ceiling_ingredients {B deltaClass : ℕ}
    {W P A ceiling m eps n logDisc logDKUpper gl r1 arch
      archUpper pole poleTerm : ℝ}
    (l5 : B < deltaClass → W ≤ P)
    (m1 : B < deltaClass → P ≤ A)
    (hn : 0 ≤ n)
    (haPin : A = logDisc - n * gl - r1 + arch + pole)
    (hceil : ceiling =
      logDKUpper - n * (3108 / 1000) - r1 + poleTerm + archUpper)
    (hr1 : logDisc ≤ logDKUpper)
    (hgamma : (3108 / 1000 : ℝ) ≤ gl)
    (harch : arch ≤ archUpper + eps)
    (hfPole : pole = poleTerm)
    (hMargin : ceiling + m ≤ W)
    (heps : eps < m) :
    deltaClass ≤ B :=
  delta_le_of_quantified_margin l5 m1
    (fun _ => ceiling_slack_of_ingredients hn haPin hceil hr1
      hgamma harch hfPole)
    hMargin heps

/-! ### Per-slice quantified margins (exact FP arithmetic)

  Scale 2^20 = 1048576.  Scaled margins recomputed exactly in
  lane127_7_poitou.py from the banked FP integers:
  t10sub W_fp 25549730 - C_fp 24500652 = 1049078 (lane118);
  t11sub W_fp 31590426 - C_fp 31427312 = 163114 (lane124_5);
  C13sub W_fp 29297118 - C_fp 28245526 = 1051592 (lane122_delta2);
  t14bin binAgg 46647789 + S_fp 2322740 - C_fp 48244128
    = 726401 (lane124_7).
  In each case `ceiling + scaled/1048576 <= W` is the quantified
  margin: W >= W_fp/scale and ceiling <= C_fp/scale by the
  floor/ceil definitions, so no length loss is charged. -/

/-- t10sub arch error budget: any `eps < 1049078/1048576`
    (in particular `eps = 1`) is absorbed. -/
theorem margin_t10sub : (1 : ℝ) < 1049078 / 1048576 := by
  norm_num

/-- t11sub arch error budget is the tight one:
    `163114/1048576 < 1/6`, so an `eps = 1/2` arch bound
    would NOT be absorbed at t11. -/
theorem margin_t11sub : (163114 : ℝ) / 1048576 < 1 / 6 := by
  norm_num

/-- C13sub arch error budget exceeds 1. -/
theorem margin_c13sub : (1 : ℝ) < 1051592 / 1048576 := by
  norm_num

/-- t14 bin arch error budget: `1/2 < 726401/1048576 < 3/4`. -/
theorem margin_t14bin :
    (1 / 2 : ℝ) < 726401 / 1048576 ∧
      (726401 : ℝ) / 1048576 < 3 / 4 := by
  constructor <;> norm_num

/-- t14 consumption corollary at B = 5 with the bin margin
    plugged in: deltaClass <= 5 from l5, m1, r4-up-to-eps with
    `eps < 726401/1048576`, and the quantified bin margin.
    Hypotheses are the owed fields; this discharges none. -/
theorem delta_le_5_t14_of_quantified
    {deltaClass : ℕ} {W P A ceiling eps : ℝ}
    (l5 : 5 < deltaClass → W ≤ P)
    (m1 : 5 < deltaClass → P ≤ A)
    (r4eps : 5 < deltaClass → A ≤ ceiling + eps)
    (hMargin : ceiling + 726401 / 1048576 ≤ W)
    (heps : eps < 726401 / 1048576) :
    deltaClass ≤ 5 :=
  delta_le_of_quantified_margin l5 m1 r4eps hMargin heps

/-- t11 consumption corollary at B = 4, tight budget. -/
theorem delta_le_4_t11_of_quantified
    {deltaClass : ℕ} {W P A ceiling eps : ℝ}
    (l5 : 4 < deltaClass → W ≤ P)
    (m1 : 4 < deltaClass → P ≤ A)
    (r4eps : 4 < deltaClass → A ≤ ceiling + eps)
    (hMargin : ceiling + 163114 / 1048576 ≤ W)
    (heps : eps < 163114 / 1048576) :
    deltaClass ≤ 4 :=
  delta_le_of_quantified_margin l5 m1 r4eps hMargin heps

end Lane127Poitou

#print axioms Lane127Poitou.delta_le_of_hMargin
#print axioms Lane127Poitou.delta_le_of_quantified_margin
#print axioms Lane127Poitou.ceiling_slack_of_ingredients
#print axioms Lane127Poitou.delta_le_of_ceiling_ingredients
#print axioms Lane127Poitou.margin_t10sub
#print axioms Lane127Poitou.margin_t11sub
#print axioms Lane127Poitou.margin_c13sub
#print axioms Lane127Poitou.margin_t14bin
#print axioms Lane127Poitou.delta_le_5_t14_of_quantified
#print axioms Lane127Poitou.delta_le_4_t11_of_quantified
