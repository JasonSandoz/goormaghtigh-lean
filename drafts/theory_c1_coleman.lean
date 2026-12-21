/-
  Theory field C1 -- Coleman annihilator vanishing (general spelling).

  STATEMENT ONLY.  This file formalises the *type* of the C1 debt
  (drafts/lts_fields_b1b2c1c2_next.md section 4) so that consumers
  can name it exactly.  It discharges nothing:

  * No instance is constructed here, at any curve, prime, disk, or
    row, at either strength (slice or global).
  * The four sub-debts -- exact lift, membership, value
    identification, row/gate compatibility -- are separate fields
    and fail independently.  A bare `vanishes` projection is NOT C1.
  * Stage-1 D0 rows (C7/C13/C19/t8), finite cond1/cond2 checks,
    and verifier PASSes are inputs to a discharge, never a
    substitute for one: cond2 PASS does not imply vanishing.
  * No GRH, B1, or B2a hypothesis appears in the type.  Membership
    discharge consumes B1-strong + B2a-rows by name; delta slack /
    B1-weak never de-conditions a sigma row.  GRH/iso flags are
    properties of a future discharge, recorded with it, not here.
  * Slice discharge is never quoted as global, and nothing
    transfers across curve / prime / disk / row combination.
    Branch B p = 3, Branch A 3 ∤ t two-disk p = 3, and 3 ∣ t
    p = 5 multi-disk are different instances.
  * Gate compatibility is alpha0-unit or the c_e Newton polygon,
    never the refuted j0-only criterion.  The truncated row
    [1, 0, ..., 0] is not the exact row; `ortho_mod` is a shadow.

  Naming: "C1" here is the general annihilator-vanishing spelling.
  It is not GateCert3 `shape` (series shape, C2 in that spelling)
  and not the p = 5 bridge field numbering.  C2/C3 (shape/tail,
  diskOf_spec) travel with C1 but discharge separately: a C1
  discharge with C2/C3 still labelled is progress, not closure.

  Credit: Gemini (Google) Neon High theorem guidance.
-/

namespace GoormaghtighH2TheoryC1

/-- A rational point of the H2 curve slice, kept abstract: the
    equation itself is owned by the assembly layer, not by C1.
    `t` is the curve parameter (genus `g = t - 1`), `x y` the
    putative solution coordinates. -/
structure CurvePoint (t : ℕ) where
  x : ℕ
  y : ℕ

/-- C1-slice: Coleman annihilator vanishing on a named endgame
    slice.  This is the consumed strength -- what the Stoll fused
    field would prove (`F_alpha(P) = 0` on the slice/disk).

    Parameters, never existentials: curve `t`, prime `p`,
    precision `prec`, the exact row `alpha` (full length `2g`),
    the `slice`, the integer `value` consumed downstream, and the
    abstract Coleman value `colemanValue` it must be identified
    with.  `ExactRow`, `SliceMembership`, and `GateCompatible`
    are abstract propositions supplied by the discharge: this file
    deliberately does not define Coleman integration, the Jacobian,
    or Stoll saturation, none of which exist in Mathlib at pin. -/
structure AnnihilatorVanishes
    (t p prec : ℕ)
    (alpha : List ℤ)
    (slice : CurvePoint t → Prop)
    (value colemanValue : CurvePoint t → ℤ)
    (ExactRow SliceMembership GateCompatible : Prop) where
  /-- Curve range in which the genus formula `g = t - 1` and the
      row length below are the intended ones. -/
  ht : 3 ≤ t
  /-- The row is the full `2g` row, not a truncation. -/
  alpha_length : alpha.length = 2 * (t - 1)
  /-- Sub-debt 1: exact lift of the computed row (basis/unit
      factor pinned, pivot a unit) at precision `prec`. -/
  exact_lift : ExactRow
  /-- Sub-debt 2: membership -- Stoll S1a+S1b+S1c saturation
      conclusion for `Gamma = <D0>`, or Route-B span status.
      Consumes B1-strong + B2a-rows at discharge time. -/
  membership : SliceMembership
  /-- Sub-debt 3: value identification (Obligation 0).  The
      abstract integer `value` consumed by the finite layer is
      the Coleman value on the slice -- pinned before discharge,
      never defined up to the conclusions. -/
  value_id : ∀ s : CurvePoint t, slice s → value s = colemanValue s
  /-- Sub-debt 4: row/gate compatibility (`same_alpha`): the row
      that vanishes is the row whose gate was checked
      (alpha0-unit or c_e Newton polygon, never j0-only). -/
  gate_compatible : GateCompatible
  /-- The vanishing conclusion on the slice.  Present as a field
      because its proof is the theory debt; quoting this field
      alone, without the four provenance fields above, reverts
      the claim to Stage-1 on sight. -/
  vanishes : ∀ s : CurvePoint t, slice s → value s = 0

/-- C1-global: `alpha ∈ Ann`, vanishing on all of `J(ℚ)`.
    Owed only by Route-B / multi-row / rank-Ann consumers.
    Stated separately so a slice instance can never be read at
    global strength.  `GlobalMembership` is abstract for the
    same reason as in `AnnihilatorVanishes`. -/
structure AnnihilatorVanishesGlobal
    (t p prec : ℕ)
    (alpha : List ℤ)
    (colemanValue : CurvePoint t → ℤ)
    (ExactRow GlobalMembership GateCompatible : Prop) where
  ht : 3 ≤ t
  alpha_length : alpha.length = 2 * (t - 1)
  exact_lift : ExactRow
  membership : GlobalMembership
  gate_compatible : GateCompatible
  vanishes : ∀ s : CurvePoint t, colemanValue s = 0

/-- The only consumption licensed by C1-slice alone: vanishing of
    the identified value on the named slice.  This is a
    projection, not a discharge, and closes no curve: shape/tail
    (C2), disk specification (C3), and assembly wiring are
    separate debts. -/
theorem vanishes_on_slice
    {t p prec : ℕ} {alpha : List ℤ}
    {slice : CurvePoint t → Prop}
    {value colemanValue : CurvePoint t → ℤ}
    {ExactRow SliceMembership GateCompatible : Prop}
    (c1 : AnnihilatorVanishes t p prec alpha slice value
      colemanValue ExactRow SliceMembership GateCompatible)
    (s : CurvePoint t) (hs : slice s) :
    value s = 0 :=
  c1.vanishes s hs

/-- Global vanishing restricts to any slice, with the value
    identified.  The converse is false and is not stated: slice
    instances must never be promoted to global. -/
theorem vanishes_on_slice_of_global
    {t p prec : ℕ} {alpha : List ℤ}
    {slice : CurvePoint t → Prop}
    {value colemanValue : CurvePoint t → ℤ}
    {ExactRow GlobalMembership GateCompatible : Prop}
    (c1 : AnnihilatorVanishesGlobal t p prec alpha colemanValue
      ExactRow GlobalMembership GateCompatible)
    (value_id : ∀ s : CurvePoint t, slice s →
      value s = colemanValue s)
    (s : CurvePoint t) (hs : slice s) :
    value s = 0 := by
  rw [value_id s hs]
  exact c1.vanishes s

end GoormaghtighH2TheoryC1

-- Friction footer:
-- Trouble: "C1" names three different fields across the GateCert3,
-- p = 5 bridge, and general spellings, and bare `vanishes` fields
-- invite quoting Stage-1 data as a discharge.
-- Rule: every C1 statement names its spelling, strength (slice vs
-- global), curve/prime/precision/row/slice parameters, and keeps
-- the four provenance fields separate in the type; measure by
-- whether any consumer can cite vanishing without naming them.
-- Status: statement only, UNCHECKED (no Lean run in this slot);
-- first instance owed is the t8 promotion fused C1-slice.
