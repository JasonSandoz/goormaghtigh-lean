/-
  lane125_9 Coleman fusion Lean cert shard (t8 instance).
  UNCHECKED at emission: no local Lean run; coordinator dispatches
  the GHA heavy-slot after commit (exact command in
  drafts/lane125_9_fusion.md). No imports; kernel decision only.

  Source of exact data (recomputed by drafts/lane125_9_fusion.py
  before emission, which also binds every literal below to source):
  - drafts/coleman_t8_p3_logD0_export_v2.json, sha256
    3beb4c5723506620f5c45840b6d942197e48315f4bdc5e45d6969cb882a2c768
    (t=8, p=3, genus=7, prec=10, guard_prec=15, gate
    PASS_ALPHA0_UNIT, guard stable).
  - drafts/lane117_coleman_t8_promotion.lean (sigmaCols8,
    sigmaD0_8, qSet8, labelDigests8, lead coefficients), parsed
    as data only; nothing is imported from it.
  - Fusion scoring: drafts/lane124_4_coleman_fusion.md
    (arms L1/L2/L3/S1a/S1b/S1c per coleman_promotion_template.md
    section 3; that reading is an assumption recorded there).

  Ceiling: promotions=0, true_ann=0, t8 not closed, H2 open.
  This shard certifies only finite shadows: the alpha0-unit P0
  disjunct (c_e Newton polygon NOT computed, j0 unused), plain-dot
  orthogonality mod 3^10 with unique shadow, the L2 convention
  being load-bearing, the S1 finite cond2 intersection, and
  label presence 11/11 with L2 carrying no field/digest.
  Exact lift, S1a/S1b/S1c, and every label discharge remain
  labelled theory; presence is not promotion (proved below).
-/

namespace Lane125_9Fusion

/-- Modulus 3^10. -/
def mod8 : Int := 59049

/-- t8 alpha row (mod 3^10 shadow; last entry is c mod 3^10). -/
def alphaFull8 : List Int := [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 19980]

/-- Holomorphic length-7 prefix of `alphaFull8`. -/
def alphaHol8 : List Int := [1, 0, 0, 0, 0, 0, 0]

/-- t8 D0 log row mod 3^10 (scaling exponent 1, min valuation -1). -/
def d0LogRow8 : List Int :=
  [40554, 34263, 33471, 34884, 1944, 19251, 12744, 15300, 429, 25767,
   23790, 36143, 26870, 44465]

/-- basis_factor as (numerator, denominator) pairs, export order.
    Head 1/8192 and last 8192/1 are the entries the L2 shadows use;
    8192 is a unit mod 3, so clearing denominators mod 3^10 is
    legitimate finite arithmetic. -/
def basisFactor8 : List (Int × Int) :=
  [(1, 8192), (1, 2048), (1, 512), (1, 128), (1, 32), (1, 8), (1, 2),
   (2, 1), (8, 1), (32, 1), (128, 1), (512, 1), (2048, 1), (8192, 1)]

/-- The 13 kernel basis rows mod 3^10, export order. Row 0 is the
    named gate row `alphaFull8`. Kernel dim 13 here is the finite
    row count; it is not the Selmer kerDim (3, external datum). -/
def kernelRows8 : List (List Int) :=
  [[1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 19980],
   [0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 23328],
   [0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 36252],
   [0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 48087],
   [0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 486],
   [0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 58941],
   [0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 22869],
   [0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 56313],
   [0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 22524],
   [0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 27765],
   [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 57342],
   [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 23069],
   [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 26765]]

/-- alpha0 mod 3 per kernel basis row: row 0 only passes. -/
def alpha0Mod3PerRow8 : List Int :=
  [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]

/-- P0 gate disks (finite transcription of the export). -/
def p0GateDisks8 : List String := ["known_y0_W1", "known_y0_W-1"]

/-- Per-centre lead coefficients [c0, c1]; signs pinned. -/
def leadCoeffsZeroZero8 : List Int := [0, 1]
def leadCoeffsZeroNegOne8 : List Int := [0, -1]

/-- Provenance record only: the c_e Newton polygon arm was not
    computed and j0 was not used. This Bool proves nothing about
    any polygon; it stops the alpha0 disjunct being misquoted
    as the polygon gate. -/
def cePolygonComputed : Bool := false

theorem ce_polygon_not_computed : cePolygonComputed = false := rfl

/-- Plain dot mod 3^10 (L2/L3 finite shadow pairing). -/
def dotMod (a b : List Int) : Int :=
  (a.zip b).foldl (fun acc p => acc + p.1 * p.2) 0 % 59049

theorem shapes :
    alphaFull8.length = 14 /\ alphaHol8.length = 7
      /\ d0LogRow8.length = 14 /\ basisFactor8.length = 14
      /\ kernelRows8.length = 13
      /\ kernelRows8.all (fun r => r.length == 14) = true
      /\ alphaFull8.take 7 = alphaHol8
      /\ kernelRows8.head? = some alphaFull8 := by
  decide +kernel

/-- (i) P0 gate, alpha0-unit disjunct only, bound to the alpha
    row head; the pass row is unique among the 13 basis rows.
    Polygon arm not computed (above); alpha0-disjunct sufficiency
    is labelled theory, not certified here. -/
theorem p0_alpha0_disjunct_finite :
    alphaFull8.head? = some 1 /\ ¬ (3 : Int) ∣ 1
      /\ alpha0Mod3PerRow8 = [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
      /\ (alpha0Mod3PerRow8.filter (fun x => x % 3 != 0)).length = 1
      /\ p0GateDisks8 = ["known_y0_W1", "known_y0_W-1"]
      /\ leadCoeffsZeroZero8 = [0, 1]
      /\ leadCoeffsZeroNegOne8 = [0, -1] := by
  decide +kernel

/-- (ii) Plain-dot ortho shadow: full length-14 dot vanishes
    mod 3^10; holomorphic truncation is 40554, so the full row
    is load-bearing. -/
theorem plain_dot_zero_and_hol :
    dotMod alphaFull8 d0LogRow8 = 0
      /\ dotMod alphaHol8 (d0LogRow8.take 7) = 40554 := by
  decide +kernel

/-- All 13 kernel rows dot to 0 mod 3^10 against the log row. -/
theorem kernel_rows_dot_zero :
    kernelRows8.all (fun r => dotMod r d0LogRow8 == 0) = true := by
  decide +kernel

/-- Unit pivot with explicit inverse witness mod 3^10:
    44465 * 911 = 1 (mod 3^10), and the shadow is forced to
    -40554 * 911 = 19980 (mod 3^10). -/
theorem pivot_unit_inverse :
    ¬ (3 : Int) ∣ 44465 /\ 44465 % 3 = 2
      /\ (44465 * 911) % 59049 = 1
      /\ (-40554 * 911) % 59049 = 19980 := by
  decide +kernel

/-- Shadow uniqueness at consumed strength: any integer c
    solving the two-coordinate ortho equation is 19980 mod 3^10.
    Exact lift of c remains labelled; this is the finite shadow. -/
theorem shadow_unique (c : Int)
    (h : (40554 + c * 44465) % 59049 = 0) :
    c % 59049 = 19980 := by
  omega

/-- L2 arm, finite content. basis_factor head/last are 1/8192
    and 8192/1, and 8192 is a unit mod 3. The weighted shadow
    c = 49707 solves the cleared weighted equation
    L0 + c * 8192^2 * L13 = 0 (mod 3^10) -- i.e. basis_factor
    applied a second time -- but fails the plain dot (58239).
    The inverse-weighted shadow c = 11880 solves the cleared
    inverse equation 8192^2 * L0 + c * L13 = 0 (mod 3^10) but
    fails the plain dot (32400). Hence the exactly-once plain
    convention is load-bearing, and it is the one the export
    satisfies (plain_dot_zero_and_hol). -/
theorem l2_convention_load_bearing :
    basisFactor8.head? = some (1, 8192)
      /\ basisFactor8.getLast? = some (8192, 1)
      /\ ¬ (3 : Int) ∣ 8192
      /\ (40554 + 49707 * 8192 ^ 2 * 44465) % 59049 = 0
      /\ (40554 + 49707 * 44465) % 59049 = 58239
      /\ (8192 ^ 2 * 40554 + 11880 * 44465) % 59049 = 0
      /\ (40554 + 11880 * 44465) % 59049 = 32400 := by
  decide +kernel

/-- Mutation binding, finite: shadow c + 1 breaks ortho
    (dot 44465); alpha0 1 -> 3 breaks ortho (dot 22059) and
    the bound P0 gate; pivot + 1 is a non-unit. -/
theorem mutations_bind :
    (40554 + 19981 * 44465) % 59049 = 44465
      /\ (3 * 40554 + 19980 * 44465) % 59049 = 22059
      /\ (3 : Int) ∣ 44466 := by
  decide +kernel

/- (iii) S1 finite part: sigma columns, sigma D0, halving qSet,
   transcribed from lane117. Finite intersection only; S1a
   (sigma identification), S1b (qSet completeness) and S1c
   (Stoll Thm 2.1 + saturation) remain labelled. -/

def sigmaCols8 : List (List Bool) :=
  [[false, false, false, false, false, false, false, false, false,
    false, false, false, false, false, true, true, true],
   [false, false, false, false, false, false, false, false, false,
    false, true, true, true, true, false, true, true],
   [false, false, false, false, false, false, false, false, false,
    false, true, true, true, true, false, true, false]]

def sigmaD0_8 : List Bool :=
  [false, false, false, false, false, false, false, false, false,
   false, true, true, true, true, true, false, true]

def zeroVec17 : List Bool :=
  [false, false, false, false, false, false, false, false, false,
   false, false, false, false, false, false, false, false]

def qSet8 : List (List Bool) :=
  [zeroVec17,
   [false, false, false, false, false, false, false, false, false,
    false, true, true, true, true, true, false, true],
   [false, true, false, false, true, true, false, true, false,
    false, false, true, true, true, true, true, true],
   [false, true, false, false, true, true, false, true, false,
    false, true, false, false, false, false, true, false]]

/-- XOR of Bool vectors (coordinatewise `!=`). -/
def xorVec (a b : List Bool) : List Bool :=
  (a.zip b).map (fun p => p.1 != p.2)

/-- F2 combination of the sigma columns selected by `c`. -/
def combo8 (c : List Bool) : List Bool :=
  (c.zip sigmaCols8).foldl
    (fun acc p => if p.1 then xorVec acc p.2 else acc) zeroVec17

/-- Image of sigma on the 3 coefficient bits (8 combinations). -/
def sigmaImage8 : List (List Bool) :=
  [[false, false, false], [true, false, false],
   [false, true, false], [true, true, false],
   [false, false, true], [true, false, true],
   [false, true, true], [true, true, true]].map combo8

/-- Cond2 finite intersection is exactly {0, sigmaD0}, in qSet
    order; shapes pinned (3 columns, 4 qSet vectors, length 17). -/
theorem cond2_finite_intersection :
    sigmaCols8.length = 3 /\ qSet8.length = 4
      /\ sigmaD0_8.length = 17 /\ sigmaImage8.length = 8
      /\ qSet8.filter (fun y => sigmaImage8.contains y)
          = [zeroVec17, sigmaD0_8] := by
  decide +kernel

/- (iv) Labels: presence/digest only. L2 has NO field and NO
   digest (audited/cited at t8 only), so any fusion claim
   carrying L2 must carry it outside the cert fields. -/

def labelDigests8 : List (String × String) :=
  [("L1", "ae78a6297d82535699ef6849604f0f499e54c77ac3685eb1df23fe12ceccdf5a"),
   ("L3", "51b7ee0dbcaabf1845cfe53d5ba6201d435195c97cff0ff113408acda6812508"),
   ("S1a", "0ce6014a562b278318ade1dbfcf27268ea11a401305ea1b028d1cdcb60d247ee"),
   ("S1b", "43204501ae4800814f35845f5233794a299ec97d7ec7bb72563d542085623b74"),
   ("S1c", "601db9ee1beb1b4c3e651156235e3566a9348dff365c266bb22026f97e9562ae"),
   ("shape", "b0f221b411673c260acc5a85a54c2b0fdd02cbeab889d17780cc566409fc332d"),
   ("b1_b2_disposition", "21eb3c4c73d693ef44df50abcf0f7a9b80c4781bd7a2c2d215d9342936af00e2"),
   ("build_mechanism", "b5c7e974fe59c7b9f10a764b5d8566987cfd6ade3bec77ed6429398135dce87a"),
   ("fused_field_name_statement", "18f4fe2f82ca2a242a2a62b3ee37321eee3f3d8214d5dc07feb9319b8120a65d"),
   ("lead_spec_source", "3f923f60c551102103312de33a1383f916017a7176c3b1e97833c1188e2fe1af"),
   ("p0_gate_field_name", "ee43900d402bcac1067b4294b4217dfb53d7b3da6d2115cc73fd89f122d74a75")]

/-- 11/11 presence: exact key order, digests pairwise distinct
    (eraseDup length), S1 split three ways, L2 absent. -/
theorem label_presence_shape :
    labelDigests8.length = 11
      /\ labelDigests8.map Prod.fst
          = ["L1", "L3", "S1a", "S1b", "S1c", "shape",
             "b1_b2_disposition", "build_mechanism",
             "fused_field_name_statement", "lead_spec_source",
             "p0_gate_field_name"]
      /\ (labelDigests8.map Prod.snd).eraseDups.length = 11
      /\ "S1a" ∈ labelDigests8.map Prod.fst
      /\ "S1b" ∈ labelDigests8.map Prod.fst
      /\ "S1c" ∈ labelDigests8.map Prod.fst
      /\ "L2" ∉ labelDigests8.map Prod.fst := by
  decide +kernel

/-- Arm presence: proofs of the four arm propositions, nothing
    else. Instantiable with trivial propositions -- that is the
    point; presence carries no vanishing/shape content. -/
structure ArmPresence (L1 L2 L3 S1 : Prop) where
  l1 : L1
  l2 : L2
  l3 : L3
  s1 : S1

/-- Promotion obligations beyond presence, at consumed strength:
    exact vanishing plus a unit-lead shape witness. A promotion
    must supply these via labelled discharge; presence does not. -/
structure PromotionObligations (value : Nat -> Int) where
  vanishes : ∀ n : Nat, value n = 0
  shape_unit_lead : ∃ c1 : Int, c1 = 1 ∨ c1 = -1

/-- Presence does not imply promotion: trivial arm presence is
    inhabited while vanishing for the constant-1 value fails.
    Hence labels 11/11 presence-only cannot be counted as a
    promotion, for any choice of arm propositions.
    Promotions stay 0. -/
theorem presence_not_promotion :
    ¬ (∀ (L1 L2 L3 S1 : Prop), ArmPresence L1 L2 L3 S1 ->
        ∀ value : Nat -> Int, PromotionObligations value) := by
  intro h
  have hobl := h True True True True
    ⟨trivial, trivial, trivial, trivial⟩ (fun _ => 1)
  have h1 := hobl.vanishes 0
  exact ((by decide) : ¬ ((1 : Int) = 0)) h1

/-- The separation is inhabited, not vacuous. -/
theorem presence_without_vanishing :
    ∃ value : Nat -> Int,
      ArmPresence True True True True /\ ¬ (∀ n : Nat, value n = 0) := by
  refine ⟨fun _ => 1, ⟨trivial, trivial, trivial, trivial⟩, ?_⟩
  intro hvan
  exact ((by decide) : ¬ ((1 : Int) = 0)) (hvan 0)

#print axioms ce_polygon_not_computed
#print axioms shapes
#print axioms p0_alpha0_disjunct_finite
#print axioms plain_dot_zero_and_hol
#print axioms kernel_rows_dot_zero
#print axioms pivot_unit_inverse
#print axioms shadow_unique
#print axioms l2_convention_load_bearing
#print axioms mutations_bind
#print axioms cond2_finite_intersection
#print axioms label_presence_shape
#print axioms presence_not_promotion
#print axioms presence_without_vanishing

end Lane125_9Fusion
