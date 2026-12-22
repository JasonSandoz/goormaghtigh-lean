/-
  lane124_4 Coleman label fusion, arms L1/L2/L3/S1, t8 instance.
  UNCHECKED at emission (no local Lean; GHA heavy-slot only, target
  must be on the pushed ref first -- see lane124_4_coleman_fusion.md).

  Arm definitions (coleman_promotion_template.md section 3; the
  brief named arms L1/L2/L3/S1 without defining them, so S1 is read
  as the conjunction S1a/S1b/S1c -- stated assumption):
  - L1: exported log row is the common-scalar-scaled reduction of
    Coleman log D0, D0 = Stoll Gamma generator.
  - L2: plain dot in omega-coordinates, basis_factor folded into
    the log row exactly once. Audited at t8 only; NO fused field
    and NO label digest carries L2 (checked below).
  - L3: pairing is the plain dot, no cup/residue matrix.
  - S1a: exported sigma is Stoll's sigma. S1b: halving qSet
    completeness. S1c: Stoll Thm 2.1 + saturation => vanishing.

  Ceiling: promotions=0, true_ann=0, t8 not closed, H2 open.
  Labels 11/11 are presence/digest only. The P0 gate is the
  alpha0-unit disjunct; the c_e Newton polygon is NOT computed
  and j0 is not used. This file proves finite shadows and the
  logical separation presence != promotion; it discharges no
  label and constructs no fused certificate instance.
-/

namespace Lane124_4ColemanFusion

/-- t8 alpha row (mod 3^10 shadow; last entry is c mod 3^10). -/
def alphaFull8 : List Int := [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 19980]

/-- t8 D0 log row mod 3^10 (scaling exponent 1, min valuation -1). -/
def d0LogRow8 : List Int :=
  [40554, 34263, 33471, 34884, 1944, 19251, 12744, 15300, 429, 25767,
   23790, 36143, 26870, 44465]

/-- Label/decision digest keys in lane117 emission order. -/
def labelKeys8 : List String :=
  ["L1", "L3", "S1a", "S1b", "S1c", "shape", "b1_b2_disposition",
   "build_mechanism", "fused_field_name_statement", "lead_spec_source",
   "p0_gate_field_name"]

/-- Provenance record only: the c_e polygon arm was not computed.
    This Bool proves nothing about any polygon; it exists so a
    reader cannot mistake the alpha0 disjunct for the polygon. -/
def cePolygonComputed : Bool := false

theorem ce_polygon_not_computed : cePolygonComputed = false := rfl

/-- (i) P0 gate, alpha0-unit disjunct, bound to the alpha row head
    (mutating alphaFull8[0] 1 -> 3 fails the first conjunct). -/
theorem p0_alpha0_disjunct_finite :
    alphaFull8.head? = some 1 /\ ¬ (3 : Int) ∣ 1 := by
  decide +kernel

/-- (ii) Plain-dot ortho shadow (L2/L3 finite shadow): full
    length-14 dot vanishes mod 3^10. -/
theorem plain_dot_zero :
    (alphaFull8.zip d0LogRow8).foldl
      (fun acc p => acc + p.1 * p.2) 0 % 59049 = 0 := by
  decide +kernel

/-- Holomorphic truncation does not vanish: full row load-bearing. -/
theorem hol_dot_ne_zero :
    (40554 : Int) % 59049 = 40554 /\ (40554 : Int) % 59049 ≠ 0 := by
  decide +kernel

/-- Unit pivot: shadow c is unique mod 3^10 (gcd check is in the
    companion verifier; here the unit fact itself). -/
theorem pivot_unit : ¬ (3 : Int) ∣ 44465 := by
  decide +kernel

/-- L2 arm, finite content: the weighted shadow c = 49707
    (basis_factor applied a second time) fails the plain dot. -/
theorem l2_weighted_shadow_fails_plain_dot :
    (40554 + 49707 * 44465) % 59049 = 58239 := by
  decide +kernel

/-- L2 arm, finite content: the inverse-weighted shadow
    c = 11880 (basis_factor removed) fails the plain dot. -/
theorem l2_inverse_shadow_fails_plain_dot :
    (40554 + 11880 * 44465) % 59049 = 32400 := by
  decide +kernel

/-- Mutation binding, finite: shadow c + 1 breaks ortho. -/
theorem mut_shadow_plus_one :
    (40554 + 19981 * 44465) % 59049 = 44465 := by
  decide +kernel

/-- Mutation binding, finite: alpha0 1 -> 3 breaks ortho
    (shift 22059) and the bound P0 gate above. -/
theorem mut_alpha0_three :
    (3 * 40554 + 19980 * 44465) % 59049 = 22059 := by
  decide +kernel

/-- Mutation binding, finite: pivot + 1 is a non-unit. -/
theorem mut_pivot_plus_one : (3 : Int) ∣ 44466 := by
  decide +kernel

/-- (iv) Presence record: 11 digest keys, S1 split three ways,
    and L2 absent -- the L2 arm is citation/audit only at t8,
    so any fusion claim must carry it outside the cert fields. -/
theorem label_presence_shape :
    labelKeys8.length = 11
      /\ "S1a" ∈ labelKeys8 /\ "S1b" ∈ labelKeys8
      /\ "S1c" ∈ labelKeys8 /\ "L2" ∉ labelKeys8 := by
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
    exact vanishing plus series shape for a value function.
    A promotion must supply these (via the labelled discharge);
    arm presence alone does not. -/
structure PromotionObligations (value : Nat -> Int) where
  vanishes : ∀ n : Nat, value n = 0
  shape_unit_lead : ∃ c1 : Int, c1 = 1 ∨ c1 = -1

/-- Presence does not imply promotion: trivial arm presence is
    inhabited while vanishing for the constant-1 value fails.
    Hence labels 11/11 presence-only cannot be counted as a
    promotion, for any choice of arm propositions. -/
theorem presence_not_promotion :
    ¬ (∀ (L1 L2 L3 S1 : Prop), ArmPresence L1 L2 L3 S1 ->
        ∀ value : Nat -> Int, PromotionObligations value) := by
  intro h
  have hobl := h True True True True
    ⟨trivial, trivial, trivial, trivial⟩ (fun _ => 1)
  have h1 := hobl.vanishes 0
  exact ((by decide) : ¬ ((1 : Int) = 0)) h1

/-- The separation is inhabited, not vacuous: there is a value
    function with full arm presence and no vanishing. -/
theorem presence_without_vanishing :
    ∃ value : Nat -> Int,
      ArmPresence True True True True /\ ¬ (∀ n : Nat, value n = 0) := by
  refine ⟨fun _ => 1, ⟨trivial, trivial, trivial, trivial⟩, ?_⟩
  intro hvan
  exact ((by decide) : ¬ ((1 : Int) = 0)) (hvan 0)

end Lane124_4ColemanFusion
