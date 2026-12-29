import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-!
  lane136_2_delta_v2.lean — Lean v4.34.1-compatible copy of
  drafts/lane136_2_delta.lean (original left untouched; all
  theorem statements preserved verbatim).
  Changes: added Mathlib.Data.Real.Basic, Mathlib.Tactic.Positivity,
  Mathlib.Tactic.Ring imports; fixed div_le_div_right ->
  div_le_div_of_nonneg_right.

  lane136_2 delta Poitou m1/l5/r4: l5 decomposition +
  three-eps joint budget. Standalone (no drafts.* import),
  Lean UNCHECKED pending slot dispatch by coordinator.

  l5 (certWeightLower <= P) is decomposed into exactly:
  termwise witness bound + P = sum(analytic terms)+dropped
  + dropped >= 0. The foldl bookkeeping is proved here;
  termwise reduces to fDom + logNatLower soundness
  (PoitouLogSound L3.4, lint-clean, slot owed) via
  witness_term_le; the P decomposition is m2pin/witnessData/
  w5 content (no double count), still owed. m1 remains
  BDF08 journal-gated (Jason waiver-vs-fetch, not decided);
  r4 remains r1+gamma+arch+fPole. Nothing here pays delta:
  delta_paid=t9 only, closes=0, GRH=1. WEAK deltaClass<=B
  only, never deltaClass=0.
-/

namespace Lane136Delta2

/-- foldl of additions is acc + list sum (certWeightLower
    shape: foldl (fun acc w => acc + term w) 0 witnesses). -/
theorem foldl_add_eq {ι : Type*} (term : ι → ℝ) :
    ∀ (l : List ι) (acc : ℝ),
      l.foldl (fun a w => a + term w) acc = acc + (l.map term).sum
  | [], acc => by simp
  | w :: l, acc => by
      simp only [List.foldl_cons, List.map_cons, List.sum_cons]
      rw [foldl_add_eq term l (acc + term w)]
      ring

/-- Rational cast commutes with the cert foldl, so the
    real l5 statement is about the same number as
    (certWeightLower cert : ℝ) once term := witnessTermLower
    cast pointwise. -/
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

/-- Termwise bounds sum over a list (duplicates counted
    as listed: w5/no-double-count is NOT discharged here,
    it is what makes the P decomposition below true). -/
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

/-- l5 from its three named ingredients. Hypotheses are
    exactly the owed content: hterm (fDom + L3.4, via
    witness_term_le below), hP (m2pin + witnessData + w5:
    P is the analytic sum over the same list plus dropped
    terms), hdrop (dropped analytic terms nonnegative:
    coeff >= 0 and fAnalytic >= 0 pointwise). -/
theorem l5_of_termwise {ι : Type*} (l : List ι)
    (lower analytic : ι → ℝ) (P dropped : ℝ)
    (hterm : ∀ w ∈ l, lower w ≤ analytic w)
    (hP : P = (l.map analytic).sum + dropped)
    (hdrop : 0 ≤ dropped) :
    l.foldl (fun a w => a + lower w) 0 ≤ P := by
  rw [foldl_add_eq, zero_add, hP]
  exact le_trans (sum_le_sum_of_termwise lower analytic l hterm)
    (le_add_of_nonneg_right hdrop)

/-- Coefficient monotonicity in the log bound:
    4*mult*logLB/(p^m+1) <= 4*mult*logp/(p^m+1).
    Input logLB <= log p is PoitouLogSound L3.4
    (logNatLower_le_log, slot owed); denominator > 0. -/
theorem coeff_le_of_log_le (mult p m : ℕ) (logLB logp : ℝ)
    (hlog : logLB ≤ logp) :
    4 * (mult : ℝ) * logLB / ((p : ℝ) ^ m + 1)
      ≤ 4 * (mult : ℝ) * logp / ((p : ℝ) ^ m + 1) :=
  div_le_div_of_nonneg_right
    (mul_le_mul_of_nonneg_left hlog (by positivity)) (by positivity)

/-- One witness term: coeffLower * fMin <= coeffTrue * fA
    from coeff monotonicity + fDom (fMin <= fA) + signs
    (fMin = max 0 (min ..) >= 0 by construction;
    coeffTrue >= 0 needs log p >= 0, i.e. p >= 1). -/
theorem witness_term_le (mult p m : ℕ) (logLB logp fMin fA : ℝ)
    (hlog : logLB ≤ logp) (hlogp : 0 ≤ logp)
    (hfMin : 0 ≤ fMin) (hfDom : fMin ≤ fA) :
    (4 * (mult : ℝ) * logLB / ((p : ℝ) ^ m + 1)) * fMin
      ≤ (4 * (mult : ℝ) * logp / ((p : ℝ) ^ m + 1)) * fA :=
  mul_le_mul (coeff_le_of_log_le mult p m logLB logp hlog) hfDom
    hfMin (by positivity)

/-- Three-eps joint budget: l5, m1, r4 may ALL arrive
    weakened (epsL/epsM/epsR) provided epsL+epsM+epsR is
    strictly below the slice margin. Extends lane128_5
    false_of_joint_budget (epsM+epsA, l5 exact) by pricing
    l5 weakening too. Strictness is load-bearing: at
    eps sum = margin the chain is consistent (mirror). -/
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

/-- Exact l5 (epsL = 0) recovers the banked shape. -/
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

/-- Slice eps budgets (banked FP margins, provenance:
    t10 1049078/2^20 lane134_3, t11 163114/2^20
    lane124_5/idea135_5, C13 1051592/2^20 lane131_8,
    t14 bin 726401/2^20 lane124). Equal split per field:
    t10/C13 absorb 1/3 each, t14 absorbs 1/5 each, t11
    (binding) absorbs 1/20 each. In particular a weakened
    m1 with epsM < margin - epsL - epsR is consumable at
    every slice; exact m1 is not needed for WEAK. -/
theorem eps_budgets :
    (1 : ℝ) / 3 + 1 / 3 + 1 / 3 < 1049078 / 1048576
      ∧ (1 : ℝ) / 20 + 1 / 20 + 1 / 20 < 163114 / 1048576
      ∧ (1 : ℝ) / 3 + 1 / 3 + 1 / 3 < 1051592 / 1048576
      ∧ (1 : ℝ) / 5 + 1 / 5 + 1 / 5 < 726401 / 1048576 := by
  norm_num

/-- t11 headroom after equal 1/20 split, exact:
    margin - 3/20 = 14569/2621440 > 0 (binding slice). -/
theorem t11_eps_headroom :
    (163114 : ℝ) / 1048576 - 3 / 20 = 14569 / 2621440 := by
  norm_num

end Lane136Delta2

#print axioms Lane136Delta2.foldl_add_eq
#print axioms Lane136Delta2.cast_foldl_add
#print axioms Lane136Delta2.sum_le_sum_of_termwise
#print axioms Lane136Delta2.l5_of_termwise
#print axioms Lane136Delta2.coeff_le_of_log_le
#print axioms Lane136Delta2.witness_term_le
#print axioms Lane136Delta2.delta_le_of_three_eps
#print axioms Lane136Delta2.delta_le_of_m1_r4_eps
#print axioms Lane136Delta2.eps_budgets
#print axioms Lane136Delta2.t11_eps_headroom
