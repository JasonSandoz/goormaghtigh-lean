import drafts.PoitouBDDFCert
import Mathlib.Algebra.Group.Subgroup.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.LinearAlgebra.Dimension.Finrank
import Mathlib.MeasureTheory.Integral.SetIntegral
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import Mathlib.NumberTheory.Harmonic.EulerMascheroni
import Mathlib.NumberTheory.NumberField.Embeddings
import Mathlib.RingTheory.Ideal.Basic
import Mathlib.Tactic.Linarith

/-!
  PoitouLinkage.lean -- STATEMENT ONLY, Tier 1.

  Tier: Tier 1 named-theory-field layer (swarm110 consumption
  steps 4+5, design swarm112_poitou_linkage_draft). NOT
  LTS-submittable as-is; Tier-1-as-submission-basis is a Jason
  decision, not assumed here. Named theory fields owed, listed
  in the structure below: M1 explicit formula, F-domination,
  F-pole identity, L5, R4, plus pinning fields for every
  abstract parameter (ClS, classOf, Hknown, Sfin, fAnalytic,
  P, A, OK, absNorm, twoRank, discK, elemAb2, splits).
  WEAK ceiling only: conclusion shape is deltaClass <= B,
  never deltaClass = 0, never cond2 de-conditioning, never
  GRH removal. Labels unchanged: delta_paid=0 poitou_owed=1
  grh=1 at t10, t11, t12, C13, t14. No field flips a label.
  P1-P6 per swarm110_poitou_tier0, ratified 2026-12-21
  (swarm117 corrected line): separate PoitouLinkage with the
  frozen PoitouBDDFHyp untouched, cert.B = B,
  cert.d = 2^(B+1) chosen subextension, Sfin rational primes,
  ClS S-quotient, Hknown S-prime-only, cComp = 0, ordinary
  class group, witness semantics w.p = absNorm, route (b)
  plateau autocorrelation with fStep lower-bound only.
  Journal provenance: BDF08 author preprint 2005-12-05,
  journal spot-checked pp.1185-1187 only, waiver-vs-fetch
  pending Jason. Nothing here quotes a journal equation
  form; every journal-dependent item is a named owed field.
  Build note for main: import drafts.PoitouBDDFCert needs
  drafts/PoitouBDDFCert.olean pre-built on LEAN_PATH
  (workspace root) in the same slot before checking this
  file. Frozen PoitouBDDFCert.lean is not edited.
-/

namespace PoitouLinkageNs

open PoitouBDDF

/-- Archimedean kernel H(x) = n / sinh x + r1 / (1 + cosh x),
    pinned shape for M1/R4 (swarm118). Statement only. -/
noncomputable def Hfun (n r1 : ℕ) (x : ℝ) : ℝ :=
  (n : ℝ) / Real.sinh x + (r1 : ℝ) / (1 + Real.cosh x)

/-- Archimedean integral of (1 - f) * H over (0, ∞), Bochner
    integral w.r.t. Lebesgue volume restricted to Ioi 0.
    Definition only: integrability is NOT asserted here.
    If the integrand is not integrable the Bochner integral
    is 0 by Mathlib convention, so every use that needs the
    analytic value must carry an IntegrableOn hypothesis
    (swarm128 R3.3 hInt). Pinned as a function of f; f itself
    is pinned only by the F2 identification, still owed. -/
noncomputable def archIntegralOf (f : ℝ → ℝ) (n r1 : ℕ) : ℝ :=
  ∫ x in Set.Ioi (0 : ℝ), (1 - f x) * Hfun n r1 x

/-- Two-torsion subgroup of an abstract additive group.
    D1 pins deltaClass to its (ZMod 2)-rank via the twoRank
    parameter; identifying twoRank with that finrank is
    owed step 6 (module instance not built in this file). -/
def twoTorsion (ClS : Type*) [AddCommGroup ClS] : AddSubgroup ClS where
  carrier := {x | x + x = 0}
  add_mem' := by
    intro a b ha hb
    have ha' : a + a = 0 := ha
    have hb' : b + b = 0 := hb
    show (a + b) + (a + b) = 0
    rw [add_add_add_comm, ha', hb', add_zero]
  zero_mem' := by simp
  neg_mem' := by
    intro a ha
    have ha' : a + a = 0 := ha
    show -a + -a = 0
    rw [← neg_add, ha', neg_zero]

/-- W1/W3/W4/W5 data bundle for one witness: the same
    w.mult prime ideals carry the norm identity and the
    kind identity (coherence, swarm112 section 3.3(1)).
    OK and absNorm are abstract parameters pinned by K3/W1
    comments: OK is the ring of integers of K and absNorm
    is Ideal.absNorm; spelling-level identification is
    owed step 6/11, not built here (swarm112 section 8). -/
structure WitnessData (OK ClS : Type*) [CommRing OK]
    [AddCommGroup ClS] (absNorm : Ideal OK → ℕ)
    (classOf : Ideal OK → ClS) (Hknown : AddSubgroup ClS)
    (w : BDDFWitness) where
  ideals : Finset (Ideal OK)
  card_eq : ideals.card = w.mult
  prime_norm : ∀ 𝔭 ∈ ideals, 𝔭.IsPrime ∧ absNorm 𝔭 = w.p
  principal_id : w.kind = WitnessKind.principal →
    ∀ 𝔭 ∈ ideals, ∃ α : OK, Ideal.span {α} = 𝔭
  sPaired_id : ∀ qN : ℕ, w.kind = WitnessKind.sPaired qN →
    ∀ 𝔭 ∈ ideals, ∃ (β : OK) (q : Ideal OK),
      absNorm q = qN ∧ Ideal.span {β} * q = 𝔭 ∧
        classOf q ∈ Hknown

/-- Tier 1 linkage structure. Parameters K B cert deltaClass
    ClS Sfin classOf Hknown fAnalytic are the pinned list;
    OK absNorm twoRank discK P A poleIntegral elemAb2 splits
    are abstract parameters with
    pinning fields or owed-step comments (never free:
    swarm112 section 5.2 banned shape 2). P is the prime
    sum and A the analytic ceiling, pinned by m2_pin and
    a_pin. The archimedean integral, Euler-Mascheroni
    constant and pi are NOT parameters: aPin writes
    archIntegralOf fAnalytic cert.n cert.r1,
    Real.eulerMascheroniConstant and Real.pi directly
    (swarm131 pinning). elemAb2 L is: L/K Galois,
    elementary abelian
    2-group, unramified at all finite and infinite places
    (owed step 7 unfolding); splits L 𝔭 is: every prime of
    L above 𝔭 has ramification index 1 and residue degree
    1, strength to be matched verbatim at M1 (owed step 7).
    Field count: K1-K3, D1-D5, R1-R2, W1-W6, F1-F4, F-dom,
    F-pole, M1, M2, L5, R4 = 26 named obligations. -/
structure PoitouLinkage (K : Type*) [Field K] [NumberField K]
    (B : ℕ) (cert : BDDFCertData) (deltaClass : ℕ)
    (ClS : Type*) [AddCommGroup ClS]
    (OK : Type*) [CommRing OK]
    (Sfin : Finset ℕ) (classOf : Ideal OK → ClS)
    (Hknown : AddSubgroup ClS) (fAnalytic : ℝ → ℝ)
    (absNorm : Ideal OK → ℕ)
    (twoRank : ℕ) (discK : ℤ) (P A poleIntegral : ℝ)
    (elemAb2 : Type → Prop)
    (splits : Type → Ideal OK → Prop) where
  /-- K1 (a): cert degree is the degree of K. Owed step 5/6. -/
  k1 : cert.n = Module.finrank ℚ K
  /-- K2 (a): cert.r1 is the number of real places, and 1.
      Owed step 5/6. -/
  k2 : cert.r1 = NumberField.nrRealPlaces K ∧ cert.r1 = 1
  /-- K3 (a): K is the intended K_t; ClS/classOf are its
      S-quotient/class map w.r.t. Sfin; Sfin is the model
      bad rational primes with 2 and 3 in Sfin; OK is the
      ring of integers of K and absNorm is Ideal.absNorm
      (identifications owed step 6). -/
  k3 : 2 ∈ Sfin ∧ 3 ∈ Sfin ∧
    ∀ p ∈ Sfin, Nat.Prime p
  /-- D1 (a): deltaClass is the two-torsion rank, equality
      only, never an inequality; Hknown is generated by
      S-prime classes only, cComp = 0 by definition.
      twoRank identification owed step 6. -/
  d1 : deltaClass = twoRank
  /-- D2 (a): cert.B = B (P2). Owed step 12 emission. -/
  d2 : cert.B = B
  /-- W1/W3/W4 data (b): same ideals per witness. Owed
      step 11 instantiation. -/
  witnessData : ∀ w ∈ cert.witnesses,
    WitnessData OK ClS absNorm classOf Hknown w
  /-- W5 (b): witness ideal sets are pairwise disjoint;
      no summand represented twice. Owed step 11. -/
  w5 : ∀ (w₁ : BDDFWitness) (h₁ : w₁ ∈ cert.witnesses)
      (w₂ : BDDFWitness) (h₂ : w₂ ∈ cert.witnesses),
    w₁ ≠ w₂ → Disjoint (witnessData w₁ h₁).ideals
      (witnessData w₂ h₂).ideals
  /-- D3+D5+W2 (b): conditional chosen-L bundle, same L
      throughout: elementary abelian 2-extension of degree
      cert.d, unramified, Sfin primes split, real places
      split (inside elemAb2), every witness ideal splits.
      Real-split and degree readings owed step 7. -/
  d3d5 : B < deltaClass → ∃ L : Type, elemAb2 L ∧
    (∀ p ∈ Sfin, ∃ 𝔭 : Ideal OK, absNorm 𝔭 = p ∧ splits L 𝔭) ∧
    ∀ (w : BDDFWitness) (hw : w ∈ cert.witnesses),
      ∀ 𝔭 ∈ (witnessData w hw).ideals, splits L 𝔭
  /-- D4 (a): cert.d = 2^(B+1) exactly (P3). Owed step 5. -/
  d4 : cert.d = 2 ^ (B + 1)
  /-- R1 (c): log |D_K| bound, discK the absolute
      discriminant of the same K as K3 (identification
      owed step 6), natural log. Owed step 9. -/
  r1 : Real.log |(discK : ℝ)| ≤ (cert.logDKUpper : ℝ)
  /-- R2 (a): normalisation pin: natural log of |D_K|,
      not log of the root discriminant; conversion shown
      explicitly in the discharge audit. Owed step 9. -/
  r2 : True
  /-- W6 (a)/(c): w.m is the explicit-formula exponent;
      summand shape 4 * mult * log p / (p^m + 1) times
      fAnalytic (m * log p). Differing candidate weight
      needs a named comparison lemma. Owed step 10/11. -/
  w6 : ∀ w ∈ cert.witnesses, 1 ≤ w.m
  /-- F1 (a): step height positive; fRat facts cited from
      PoitouBDDFCert, not re-assumed. Owed step 8. -/
  f1 : 0 < cert.stepH
  /-- F2 (a)/(b): fAnalytic is the plateau autocorrelation
      of the same (cert.M, cert.g, cert.stepH): f 0 = 1,
      f nonnegative, transform nonnegative, C1 piecewise
      quadratic, support/normalisation pinned. Transform
      clause owed step 8; pointwise clauses here. -/
  f2 : fAnalytic 0 = 1 ∧ ∀ x : ℝ, 0 ≤ fAnalytic x
  /-- F3 (a): regularity actually owned is C1 with
      transform nonnegative; strip positivity NOT owned.
      C2 or strip hypotheses in the candidate kill unless
      smoothing is priced. Owed step 10 matching. -/
  f3 : True
  /-- F4 (a): substitution pin: if the candidate is stated
      for F x = f x / cosh (x/2), every bridge term is
      converted; no mixed normalisations. Owed step 10. -/
  f4 : True
  /-- F-dom (c): fStep endpoint-min lower-bounds
      fAnalytic at each witness point (route (b), P6).
      Owed step 8/9 (needs L3 log soundness). -/
  fDom : ∀ w ∈ cert.witnesses,
    ((max 0 (min
      (fStepRat cert.M cert.g cert.stepH
        ((w.m : ℚ) * logNatLower w.p cert.logTerms))
      (fStepRat cert.M cert.g cert.stepH
        ((w.m : ℚ) * logNatUpper w.p cert.logTerms))) : ℚ) : ℝ) ≤
      fAnalytic ((w.m : ℝ) * Real.log (w.p : ℝ))
  /-- F-pole (c): pole identity 4 * integral f / d equals
      the certified poleTerm; poleIntegral pins the
      integral of fAnalytic, coefficient 4/d verbatim
      from the candidate at matching time. Owed step 8/9.
      Swarm121 form: 4 * int f / d = 2h (sum g)^2/(d R0),
      which is poleTerm by definition in the cert file. -/
  fPole : 4 * poleIntegral / (cert.d : ℝ) =
    (poleTerm cert.M cert.g cert.stepH cert.d : ℝ)
  /-- M1 (c): explicit-formula bound P <= A at (K, L,
      fAnalytic), c0 = r1 = 1, pole 4 * int f / d,
      H = Hfun cert.n cert.r1, hypotheses matched
      field-by-field. Hypothesis only; discharge is what
      the BDF08 journal waiver-vs-fetch decision gates.
      Owed step 10. Conditional on B < deltaClass because
      L exists only then. -/
  m1 : B < deltaClass → P ≤ A
  /-- M2 (a)/(c): P pinning ONLY: P is the same prime sum
      as in L5, same summands, fAnalytic and L.
      Identification lemma owed step 10. (Archimedean
      integral, gamma and pi were pinned by definition in
      aPin, swarm131; they are not fields and not part of
      this placeholder.) -/
  m2pin : True
  /-- A pinning (a): A is exactly
      log|D_K| - n (gamma + log 4pi) - 1
        + archIntegralOf fAnalytic cert.n cert.r1
        + 4 * poleIntegral / d
      with gamma = Real.eulerMascheroniConstant and
      pi = Real.pi written out (swarm131). Matching this
      shape against the M1 candidate is owed step 10; the
      terms themselves are no longer free parameters. -/
  aPin : A = Real.log |(discK : ℝ)| -
      (cert.n : ℝ) * (Real.eulerMascheroniConstant +
        Real.log (4 * Real.pi)) - 1 +
      archIntegralOf fAnalytic cert.n cert.r1 +
      4 * poleIntegral / (cert.d : ℝ)
  /-- L5 (c): certified weight lower-bounds P (foldl =
      sum, no double count via W5, dropped terms
      nonnegative or margin-charged). Owed step 8/9/11.
      Conditional on B < deltaClass via L. -/
  l5 : B < deltaClass → (certWeightLower cert : ℝ) ≤ P
  /-- R4 (c): analytic ceiling A is at most the certified
      ceiling (R1 + F-pole + archimedean moment bounds).
      Owed step 8/9. Conditional on B < deltaClass. -/
  r4 : B < deltaClass → A ≤ (poitouCeilingUpper cert : ℝ)

/-- Bridge lemma, statement with projection proof: the
    only unproved ingredients are the named fields above.
    Conclusion is WEAK deltaClass <= B and nothing more.
    Equivalent frozen route: assemble PoitouBDDFHyp and
    apply delta_class_le_of_bddf_cert; here the checker
    strict inequality is used directly via
    checkBDDFMargin_spec, same contradiction. -/
theorem delta_class_le_of_linkage (K : Type*) [Field K]
    [NumberField K] (B : ℕ) (cert : BDDFCertData)
    (deltaClass : ℕ) (ClS : Type*) [AddCommGroup ClS]
    (OK : Type*) [CommRing OK]
    (Sfin : Finset ℕ) (classOf : Ideal OK → ClS)
    (Hknown : AddSubgroup ClS) (fAnalytic : ℝ → ℝ)
    (absNorm : Ideal OK → ℕ)
    (twoRank : ℕ) (discK : ℤ)
    (P A poleIntegral : ℝ)
    (elemAb2 : Type → Prop)
    (splits : Type → Ideal OK → Prop)
    (link : PoitouLinkage K B cert deltaClass ClS OK Sfin
      classOf Hknown fAnalytic absNorm twoRank discK
      P A poleIntegral elemAb2 splits)
    (hC : checkBDDFMargin cert = true) :
    deltaClass ≤ B := by
  by_contra hgt
  have hlt : B < deltaClass := Nat.lt_of_not_ge hgt
  have hle : (certWeightLower cert : ℝ) ≤
      (poitouCeilingUpper cert : ℝ) :=
    le_trans (link.l5 hlt) (le_trans (link.m1 hlt) (link.r4 hlt))
  have hmargin : poitouCeilingUpper cert < certWeightLower cert :=
    checkBDDFMargin_spec cert hC
  have hmarginR : (poitouCeilingUpper cert : ℝ) <
      (certWeightLower cert : ℝ) := by exact_mod_cast hmargin
  linarith

/-- Per-field literal row record (step 5). Sfin stays a
    parameter owed transcription from model bad primes;
    no guessed literal. No checker claim, no witness data.
    cComp = 0 and Hknown S-prime-only at every row. -/
structure RowData where
  t : ℕ
  n : ℕ
  r1 : ℕ
  B : ℕ
  d : ℕ
  cComp : ℕ
  Sfin : Finset ℕ

/-- t10 row: n=19, B=5, d=64, margin +9.544615 excl-S
    (provenance comment only). Sfin owed transcribe. -/
def t10Row (Sfin : Finset ℕ) : RowData :=
  { t := 10, n := 19, r1 := 1, B := 5, d := 64, cComp := 0,
    Sfin := Sfin }

/-- t11 row: n=21, B=4, d=32, margin +3.777349 excl-S.
    Sfin owed transcribe. -/
def t11Row (Sfin : Finset ℕ) : RowData :=
  { t := 11, n := 21, r1 := 1, B := 4, d := 32, cComp := 0,
    Sfin := Sfin }

/-- t12 row: n=23, B=2, d=8, margin +2.183851 incl-S_lb
    (tightest). Sfin contains 1677323, counted once via
    W_S (Finset insert). Rest owed transcribe. -/
def t12Row (Sfin : Finset ℕ) : RowData :=
  { t := 12, n := 23, r1 := 1, B := 2, d := 8, cComp := 0,
    Sfin := insert 1677323 Sfin }

/-- C13 row: n=25, B=8, d=512, margin +8.647360 excl-S.
    Sfin owed transcribe. -/
def c13Row (Sfin : Finset ℕ) : RowData :=
  { t := 13, n := 25, r1 := 1, B := 8, d := 512, cComp := 0,
    Sfin := Sfin }

/-- t14 row: n=27, B=5, d=64, incl-S W_S margin +2.1440,
    excl-S -0.8646: incl-S accounting is load-bearing at
    t14 and must be labelled as such wherever quoted.
    Sfin owed transcribe. -/
def t14Row (Sfin : Finset ℕ) : RowData :=
  { t := 14, n := 27, r1 := 1, B := 5, d := 64, cComp := 0,
    Sfin := Sfin }

end PoitouLinkageNs
