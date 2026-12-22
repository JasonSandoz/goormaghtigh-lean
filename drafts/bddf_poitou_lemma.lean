import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith

/-
  BDDF / Miller / Hughes explicit-formula ceiling -- STATEMENT ONLY.

  Delta-class lane only.  This file names the single analytic debt
  that a Belabas--Diaz y Diaz--Friedman section 5 explicit-formula
  argument would consume.  It discharges nothing:

  * No instance is constructed at any t.  Exact constants, the
    archimedean integral, the pole term, and the prime-sum lower
    bound are parameters supplied by a future discharge, never
    values asserted here.  Heuristic Step-0 numbers (bddf_step0.py)
    are not instances.
  * GRH labelling is per-theorem, not blanket: the BDF08
    small-generators results are GRH-conditional, while the
    section 5 explicit-formula route (Thm 5.1 label) is the
    unconditional Miller / Hughes route: apply the explicit
    formula to a putative unramified extension L/K of degree
    d = 2^(B+1), in which every certified prime ideal splits
    completely, and derive a contradiction from the ceiling below.
    Quoting either label for the other theorem is an error.
    Journal provenance: BDF08 author preprint 2005-12-05,
    journal spot-checked pp.1185-1187 only, waiver-vs-fetch
    for pp.1188-1197 pending Jason.
  * Honest slack B uses kerDimUpper, never kerDim: t9 B=2, t12 B=2
    (tightest, d=8), t16 B=8 (d=512), t17 B=7 (d=256).  Root
    discriminants are large (t9 rd=63.5, t12 rd=94.7, C19 rd=171.3);
    feasibility at any t is unproved until exact constants land.
  * The ceiling shape, after Hughes 2612.01388 Lemma (BDDF sec.5
    eqs. 18/20/21; zero-discard citation is eq.(18), not
    eq.(19)): for split prime ideals of norm Q,
      W = sum_p sum_m 4 log Q / (Q^m + 1) * f(m log Q)
        <= log |D_K| - n (gamma + log 4pi) - c0
           + integral_0^inf (1 - f(x)) H(x) dx + pole / d,
      H(x) = n / sinh x + r1 / (1 + cosh x),
    f an autocorrelation test function, f(0)=1, compact support.
    Pin: c0 = r1 = 1 at our rows (swarm118), pole term
    4 * integral f / d.  Every normalisation must still be
    transcribed from the primary source at discharge time;
    the Hughes value is for signature (2,11) and does not
    transfer unchecked to signature (1, t-1).  Here c0 is
    folded into archTerm.
  * Poitou explicit formula is absent from Mathlib at pin.
    Discharging the ceiling field is either a formalisation of
    that formula or one isolated named analytic lemma; until
    then this file is not LTS-submittable and pays no delta.
  * Prime reduction witnesses ([p] in G_S + 2 Cl_S(K)), factor-base
    2-rank, and the class-field-theory step from no degree-d
    unramified extension to delta_class <= B are separate fields
    below, failing independently.  None is proved here.

  Credit: Gemini (Google) Neon High theorem guidance.
-/

namespace GoormaghtighH2BddfPoitou

/-- The analytic ceiling debt, isolated.  All quantities are
    parameters: `W` the split-prime sum, `logDisc` = log |D_K|,
    `archTerm` = n (gamma + log 4pi) + c0 with c0 to be pinned
    from the primary source, `hIntegral` the (1-f) H integral,
    `poleTerm` = pole / d.  A discharge must identify each with
    its analytic definition; this structure only fixes the
    inequality shape consumers may cite. -/
structure PoitouCeiling
    (n r1 d : ℕ)
    (W logDisc archTerm hIntegral poleTerm : ℝ) where
  hn : 1 ≤ n
  hr1 : r1 ≤ n
  hd : 1 ≤ d
  /-- The explicit-formula ceiling.  This field is the debt:
      zero contribution of nontrivial zeros is discarded using
      nonnegativity of the test-function transform on the strip,
      unconditionally.  No GRH hypothesis appears in the type. -/
  ceiling : W ≤ logDisc - archTerm + hIntegral + poleTerm

/-- BDDF exclusion package at one curve.  `B` is honest slack
    (threshold - kerDimUpper), `d = 2^(B+1)` the forbidden
    unramified degree, `deltaClass` the ambient class defect.
    Abstract propositions keep class field theory, prime
    reduction, and factor-base rank as named separate debts. -/
structure BddfExclusion
    (t B deltaClass : ℕ)
    (W logDisc archTerm hIntegral poleTerm : ℝ)
    (UnramifiedDegreeExists PrimeReduction FactorBaseRank
      ClassFieldStep : Prop) where
  ht : 9 ≤ t
  /-- Forbidden degree is exactly one binary digit past slack. -/
  hd : ∃ d : ℕ, d = 2 ^ (B + 1) ∧ 1 ≤ d
  /-- Certified split primes force the prime sum above ceiling.
      Finite arithmetic at discharge: rational lower bound on W
      from explicit prime ideals and reduction witnesses. -/
  prime_sum_lower : UnramifiedDegreeExists →
    logDisc - archTerm + hIntegral + poleTerm < W
  /-- The analytic debt, at degree d = 2^(B+1), signature
      (1, t-1) so n = 2t-1 and r1 = 1 at discharge. -/
  poitou : PoitouCeiling (2 * t - 1) 1 (2 ^ (B + 1))
    W logDisc archTerm hIntegral poleTerm
  /-- Every certified prime ideal reduces into G_S + 2 Cl_S(K),
      hence splits in any putative degree-d unramified extension
      trivial on the factor base.  Skip-safe: dropped primes only
      lower W, they never invalidate the ceiling. -/
  prime_reduction : PrimeReduction
  /-- Factor-base 2-rank already accounted in kerDimUpper;
      odd-order factor base contributes zero unconditionally. -/
  factor_base_rank : FactorBaseRank
  /-- Class-field step: no unramified (Z/2)^(B+1) extension
      trivial on factor base and S implies delta_class <= B.
      Ordinary versus narrow class group (r1 = 1, N(-1) = -1)
      must be pinned here at discharge. -/
  class_field_step : ClassFieldStep
  /-- Conclusion shape only.  Present as a field because its
      proof is the assembled debt; quoting it without the fields
      above is a labelling error. -/
  delta_le : deltaClass ≤ B

/-- The finite contradiction licensed by ceiling plus prime-sum
    lower bound alone: they cannot both hold.  This is arithmetic
    projection, not a discharge of either field, and it closes
    no curve: prime reduction, factor-base rank, class-field
    step, and the ceiling itself remain owed. -/
theorem no_unramified_degree
    {t B deltaClass : ℕ}
    {W logDisc archTerm hIntegral poleTerm : ℝ}
    {U P F C : Prop}
    (e : BddfExclusion t B deltaClass W logDisc archTerm
      hIntegral poleTerm U P F C) : ¬ U := by
  intro hU
  have h1 := e.poitou.ceiling
  have h2 := e.prime_sum_lower hU
  linarith

/-- Consumption shape: delta_class <= B, hence Selmer dimension
    at most kerDimUpper + B = t - 3 once the caller supplies the
    honest slack identity.  Projection only; see header. -/
theorem delta_le_of_exclusion
    {t B deltaClass : ℕ}
    {W logDisc archTerm hIntegral poleTerm : ℝ}
    {U P F C : Prop}
    (e : BddfExclusion t B deltaClass W logDisc archTerm
      hIntegral poleTerm U P F C) : deltaClass ≤ B :=
  e.delta_le

end GoormaghtighH2BddfPoitou
