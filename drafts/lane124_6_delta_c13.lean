import Mathlib.Tactic.Linarith

/-!
  lane124_6_delta_c13.lean -- PREP, UNCHECKED (no local Lean;
  GHA dispatch blocked this lane, see lane124_6_delta_c13.md).

  Disjoint scope: delta C13 hC chunking + gamma/archimedean/m1
  components, against specs in drafts/PoitouLinkage.lean and
  drafts/PoitouBDDFCert.lean at head 03f0dea:
  - C13 row: n=25, r1=1, B=8, d=512, margin +8.647360 excl-S
    (provenance comment in PoitouLinkage.c13Row). hC :
    checkBDDFMargin cert = true is still OWED; nothing here
    claims it, and no C13 cert literal is guessed here.
  - aPin: A = log|D_K| - n*(gamma + log (4*pi)) - 1
      + archIntegralOf fAnalytic cert.n cert.r1
      + 4 * poleIntegral / cert.d,
    gamma = Real.eulerMascheroniConstant, pi = Real.pi.
  - m1 : B < deltaClass -> P <= A (named field, BDF08-gated;
    NOT proved here, only consumed as a hypothesis).
  - r4 : B < deltaClass -> A <= poitouCeilingUpper cert, where
    poitouCeilingUpper = logDKUpper + poleTerm + archUpper.
  - l5 : B < deltaClass -> certWeightLower cert <= P.

  This file isolates the three elementary glue steps so a GHA
  slot only has to supply: (i) chunk values for the C13
  witness foldl, (ii) archIntegral <= archUpper and
  0 <= gamma + log (4*pi) at n=25, (iii) the m1/l5 fields.
  delta_paid unchanged (t9 only); closes = 0.
-/

namespace Lane1246DeltaC13

/-- C13 row constants, transcribed from PoitouLinkage.c13Row.
    Sfin transcription still owed there; not guessed here. -/
structure C13Row where
  n : ℕ := 25
  r1 : ℕ := 1
  B : ℕ := 8
  d : ℕ := 512

/-- Chunking for hC: certWeightLower is a foldl of witness
    terms over cert.witnesses (PoitouBDDFCert.certWeightLower).
    Splitting the witness list into chunks evaluated in
    separate GHA slots composes exactly, with no reordering
    error, by List.foldl_append. Each chunk slot should emit
    its foldl value as a rational literal plus RESULT/EXIT;
    the assembly slot then only adds chunk literals. -/
theorem foldl_chunk_append {α : Type*} (f : α → ℚ)
    (init : ℚ) (l₁ l₂ : List α) :
    (l₁ ++ l₂).foldl (fun acc w => acc + f w) init =
      l₂.foldl (fun acc w => acc + f w)
        (l₁.foldl (fun acc w => acc + f w) init) :=
  List.foldl_append _ _ _

/-- Two-chunk margin shape: if the certified ceiling is below
    the sum of two chunk lower bounds (each chunk bound itself
    discharged in its own slot), the hC margin inequality
    poitouCeilingUpper cert < certWeightLower cert follows
    once certWeightLower is rewritten via foldl_chunk_append
    and each chunk foldl is bounded below. Three or more
    chunks iterate this. -/
theorem margin_of_two_chunks (ceiling chunk₁ chunk₂ weight : ℚ)
    (hweight : chunk₁ + chunk₂ ≤ weight)
    (hmargin : ceiling < chunk₁ + chunk₂) :
    ceiling < weight := by
  linarith

/-- Gamma/archimedean component of r4. Given the aPin shape
    for A, a log-discriminant bound logD <= logDKUpper (field
    r1), an archimedean bound arch <= archUpper (the owed
    archIntegralOf <= archUpper step, via one_sub_fStep_le and
    the M1_upper/M2_upper moment constants in PoitouBDDFCert),
    the pole identification pole = poleTerm (field fPole),
    and nonnegativity of gamma + log (4*pi), the r4 ceiling
    A <= logDKUpper + poleTerm + archUpper follows by dropping
    the nonpositive terms -n*(gamma + log (4*pi)) - 1.
    The gamma/log-pi nonnegativity is a hypothesis here, not
    asserted from Mathlib lemma names, so the GHA slot must
    discharge it explicitly (e.g. from bounds on
    Real.eulerMascheroniConstant and Real.log (4 * Real.pi))
    and record the exact lemma names used. -/
theorem r4_of_gamma_arch_components
    (A logD logDKUpper arch archUpper pole poleTerm : ℝ)
    (n : ℕ) (gammaLogPi : ℝ)
    (haPin : A = logD - (n : ℝ) * gammaLogPi - 1 + arch + pole)
    (hlog : logD ≤ logDKUpper)
    (harch : arch ≤ archUpper)
    (hpole : pole = poleTerm)
    (hgamma : 0 ≤ gammaLogPi) :
    A ≤ logDKUpper + poleTerm + archUpper := by
  have hn : (0 : ℝ) ≤ (n : ℝ) := Nat.cast_nonneg n
  have hdrop : (0 : ℝ) ≤ (n : ℝ) * gammaLogPi :=
    mul_nonneg hn hgamma
  linarith

/-- m1 component: m1 (P <= A, BDF08 explicit-formula field,
    journal waiver-vs-fetch still owed) composed with l5
    (weight <= P) and r4 (A <= ceiling) gives the linkage
    contradiction shape weight <= ceiling, contradicting the
    hC margin ceiling < weight. This is exactly the chain in
    PoitouLinkage.delta_class_le_of_linkage; stated here over
    abstract reals so the C13 slot can check the glue without
    the full linkage structure. m1 itself is NOT proved. -/
theorem weight_le_ceiling_of_m1_l5_r4
    (weight P A ceiling : ℝ)
    (hl5 : weight ≤ P) (hm1 : P ≤ A) (hr4 : A ≤ ceiling) :
    weight ≤ ceiling :=
  le_trans hl5 (le_trans hm1 hr4)

theorem delta_le_B_of_components
    (B deltaClass : ℕ) (weight ceiling : ℝ)
    (hchain : B < deltaClass → weight ≤ ceiling)
    (hmargin : ceiling < weight) :
    deltaClass ≤ B := by
  by_contra hgt
  have hlt : B < deltaClass := Nat.lt_of_not_ge hgt
  have hle := hchain hlt
  linarith

end Lane1246DeltaC13
