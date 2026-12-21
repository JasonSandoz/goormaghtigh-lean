/-
  Theory fields C2/C3 -- Coleman series shape/tail and disk
  specification (general spelling).

  STATEMENT ONLY, UNCHECKED in this slot.  This file formalises
  the types of the debts travelling with C1
  (`drafts/theory_c1_coleman.lean`): C2 is the shape of the
  Coleman power series on a named residue disk together with
  control of its tail beyond the computed truncation; C3 is the
  specification of the supplied disk assignment.  It discharges
  nothing:

  * No instance is constructed at any curve, prime, disk, row,
    centre, parameter, or precision.  Stage-1 exports, finite
    gate rows, disk tables, and verifier PASSes are inputs to a
    discharge, never a substitute for one.
  * Shape, tail, disk assignment, and gate are separate fields
    and fail independently.  A truncated coefficient list with
    a unit leading coefficient is not C2: without the tail
    bound the unseen coefficients can cancel the gate, and
    without C3 the series may be expanded on the wrong disk.
  * The gate is alpha0-unit or the integral-coefficient `c_e`
    Newton polygon, never the refuted j0-only criterion and
    never an alpha_j pattern alone.  Dominance must be checked
    against worst-case lower valuations (the m = 1 trap).
  * Coordinates are pinned per instance: model, centre,
    local parameter `u`, row normalisation, and the exact tail
    factor are parameters, never existentials to be chosen
    after the conclusion.  Affine disks and the infinity disk
    are distinct; "no rational centre" is not "empty Q_p disk".
  * Nothing transfers across curve / prime / disk / row:
    Branch B p = 3, Branch A 3 ∤ t p = 3, and 3 ∣ t p = 5
    multi-disk instances are different discharges.  At p = 5
    one row must gate every disk; a per-disk row choice is a
    different, stronger claim and must be named as such.
  * No GRH/B1/B2 hypothesis appears in these types.  Those
    debts belong to C1 membership; C2/C3 are p-adic analysis
    and reduction data.  Labels of a future discharge (GRH,
    isoUsed, Stage-1 vs true-annihilator) travel with it.

  Naming: "C2/C3" here is the general shape/tail + diskOf_spec
  spelling.  It is not GateCert3 `shape` alone and not the
  p = 2 Exact-3 bridge numbering, where C2 is only the
  `y^2 ∣ tail` field and C3 only the parity diskOf field.
  C1 (annihilator vanishing) discharges separately: C2/C3
  with C1 still labelled is progress, not closure, and C1
  vanishing without C2/C3 excludes no point.

  Credit: Gemini (Google) Neon High theorem guidance.
-/

import Mathlib.Tactic.Ring

namespace GoormaghtighH2TheoryC2Disk

/-- A rational point of the H2 curve slice, kept abstract as in
    the C1 file: the equation is owned by the assembly layer.
    `t` is the curve parameter (genus `g = t - 1`). -/
structure CurvePoint (t : ℕ) where
  x : ℕ
  y : ℕ

/-- Evaluate a truncated coefficient list at an integer local
    parameter: `coeffs[n]` is the coefficient of `u^n`, in the
    pinned row normalisation.  Recursive form makes the
    `c0 + c1 * u + u^2 * K` decomposition elementary. -/
def evalCoeffs : List ℤ → ℤ → ℤ
  | [], _ => 0
  | c :: cs, u => c + u * evalCoeffs cs u

/-- Series decomposition: a truncated series of length at
    least 2 is `c0 + c1 * u + u^2 * K` for an explicit integer
    `K`.  This is finite algebra only; it says nothing about
    the tail beyond the truncation, which is the C2 field. -/
theorem evalCoeffs_eq {cs : List ℤ} (hlen : 2 ≤ cs.length)
    (u : ℤ) :
    ∃ K : ℤ, evalCoeffs cs u
      = cs.getD 0 0 + cs.getD 1 0 * u + u ^ 2 * K := by
  rcases cs with _ | ⟨c0, cs⟩
  · simp at hlen
  rcases cs with _ | ⟨c1, rest⟩
  · simp at hlen
  refine ⟨evalCoeffs rest u, ?_⟩
  simp [evalCoeffs]
  ring

/-- The two licensed gate shapes.  There is deliberately no
    j0-only constructor: that criterion is refuted, and a
    discharge claiming it does not typecheck against C2. -/
inductive GateKind
  /-- Leading coefficient `alpha0` is a p-adic unit after the
      pinned normalisation (`A(2) ≢ 0 mod 3` shape at p = 3
      Branch B; `alpha0_hol_mod3 = 1` shape at t8). -/
  | alpha0Unit
  /-- Newton polygon of the integral coefficients `c_e` has
      the required first slope / dominance gap, checked at
      m = 1 against worst-case lower valuations. -/
  | newtonPolygon
  deriving DecidableEq

/-- C3: disk specification.  `Disk` is the finite disk type of
    the instance (affine disks plus infinity, distinguished);
    `diskOf` is supplied data, and this structure is the
    specification it must satisfy on the named slice.

    Parameters, never existentials: curve `t`, prime `p`, the
    slice, the assignment `diskOf`, the local parameter
    `param` on each disk, and the abstract propositions
    `CentreMatches` (the assigned disk's centre/residue class
    is the point's reduction, with the `#C(F_p)` checksum
    behind it) and `NotInfinity` (endgame points are not
    assigned the infinity disk).  This file does not define
    reduction mod p; that is the discharge. -/
structure DiskSpec
    (t p : ℕ) (Disk : Type)
    (slice : CurvePoint t → Prop)
    (diskOf : CurvePoint t → Disk)
    (param : Disk → CurvePoint t → ℤ)
    (CentreMatches NotInfinity : CurvePoint t → Prop) where
  ht : 3 ≤ t
  /-- The prime is named and nontrivial; primality itself is
      part of the discharge's finite data. -/
  hp : 2 ≤ p
  /-- Every slice point reduces to the centre of its assigned
      disk.  A disk table without this field is a list of
      residue classes, not C3. -/
  centre_matches : ∀ s : CurvePoint t, slice s → CentreMatches s
  /-- Endgame slice points are affine: never the infinity
      disk.  Separate from `centre_matches` because the
      infinity disk has no affine centre to match. -/
  not_infinity : ∀ s : CurvePoint t, slice s → NotInfinity s
  /-- The local parameter vanishes mod p on the assigned
      disk: the point lies in the residue disk where the C2
      series is expanded.  The exact parameter (e.g. `y`,
      `y - y0`, `y - 2`) is pinned by the instance. -/
  param_dvd : ∀ s : CurvePoint t, slice s →
    (p : ℤ) ∣ param (diskOf s) s

/-- C2: series shape and tail on one named disk, for one named
    row.  Multi-disk instances (p = 5, 3 ∣ t) owe one such
    structure per disk with the *same* row; the row identity
    across disks is the consumer's `same_alpha` obligation,
    recorded here by keeping `alpha` a parameter.

    `coeffs` is the computed truncation, `tail` the supplied
    remainder function, `value` the integer the finite layer
    consumes.  `Shape` is the abstract integrality/normalisation
    proposition (scaled coefficients integral, basis and unit
    factor pinned); `Gate` is the abstract gate proposition at
    the named `GateKind`.  Neither is defined here: Coleman
    integration does not exist in Mathlib at pin. -/
structure SeriesShapeTail
    (t p prec truncLen tailExp : ℕ) (Disk : Type)
    (alpha : List ℤ)
    (slice : CurvePoint t → Prop)
    (diskOf : CurvePoint t → Disk)
    (param : Disk → CurvePoint t → ℤ)
    (coeffs : Disk → List ℤ)
    (tail : Disk → CurvePoint t → ℤ)
    (value : CurvePoint t → ℤ)
    (gateKind : GateKind)
    (Shape Gate : Prop) where
  ht : 3 ≤ t
  hp : 2 ≤ p
  /-- The row is the full `2g` row, not a truncation, matching
      the C1 row of the same name. -/
  alpha_length : alpha.length = 2 * (t - 1)
  /-- At least the constant and linear coefficients are
      computed; gates reading only `c0` must still name `c1`. -/
  truncLen_ge : 2 ≤ truncLen
  /-- Every disk's truncation has the pinned length. -/
  coeffs_length : ∀ d : Disk, (coeffs d).length = truncLen
  /-- Sub-debt 1: shape -- integral coefficients in the pinned
      model/coordinate order/normalisation at precision
      `prec`.  A coefficient list in an unnamed basis is not
      shape. -/
  shape : Shape
  /-- Sub-debt 2: gate at the named kind (alpha0-unit or
      `c_e` Newton polygon).  The kind is data, so a discharge
      cannot silently weaken from polygon to j0. -/
  gate : Gate
  /-- Sub-debt 3: value identification.  The consumed integer
      is the truncated series plus tail, on the assigned disk,
      at the pinned parameter -- pinned before discharge,
      never defined up to the conclusions. -/
  value_id : ∀ s : CurvePoint t, slice s →
    value s = evalCoeffs (coeffs (diskOf s)) (param (diskOf s) s)
      + tail (diskOf s) s
  /-- Sub-debt 4: tail bound.  The remainder beyond `truncLen`
      is divisible by `p ^ tailExp`, with the exact exponent
      named by the instance (e.g. the `5 * K` tail at p = 5,
      the `y^2 * K` tail in the p = 2 Exact-3 spelling).
      This is the field that stops unseen coefficients from
      cancelling the gate; a truncation without it is
      Stage-1 data, not C2. -/
  tail_bound : ∀ s : CurvePoint t, slice s →
    ∃ K : ℤ, tail (diskOf s) s = (p : ℤ) ^ tailExp * K

/-- The only consumption licensed by C2 alone: the consumed
    value decomposes as `c0 + c1 * u + u^2 * K + p^e * K'`
    on the assigned disk.  A projection, not a discharge:
    excluding the point additionally needs C1 vanishing
    (`value s = 0`), C3 (`p ∣ u`, centre match), and the gate
    arithmetic, each separately labelled. -/
theorem value_decomposition
    {t p prec truncLen tailExp : ℕ} {Disk : Type}
    {alpha : List ℤ}
    {slice : CurvePoint t → Prop}
    {diskOf : CurvePoint t → Disk}
    {param : Disk → CurvePoint t → ℤ}
    {coeffs : Disk → List ℤ}
    {tail : Disk → CurvePoint t → ℤ}
    {value : CurvePoint t → ℤ}
    {gateKind : GateKind} {Shape Gate : Prop}
    (c2 : SeriesShapeTail t p prec truncLen tailExp Disk alpha
      slice diskOf param coeffs tail value gateKind Shape Gate)
    (s : CurvePoint t) (hs : slice s) :
    ∃ K K' : ℤ,
      value s
        = (coeffs (diskOf s)).getD 0 0
          + (coeffs (diskOf s)).getD 1 0 * param (diskOf s) s
          + param (diskOf s) s ^ 2 * K
          + (p : ℤ) ^ tailExp * K' := by
  obtain ⟨K, hK⟩ := evalCoeffs_eq
    (cs := coeffs (diskOf s))
    (by rw [c2.coeffs_length]; exact c2.truncLen_ge)
    (param (diskOf s) s)
  obtain ⟨K', hK'⟩ := c2.tail_bound s hs
  refine ⟨K, K', ?_⟩
  rw [c2.value_id s hs, hK, hK']
  ring

/-- C3 consumption: on the slice, the pinned parameter is
    divisible by `p`.  Together with `value_decomposition`
    this is the input shape of every gate zero-count; alone
    it excludes nothing. -/
theorem param_dvd_on_slice
    {t p : ℕ} {Disk : Type}
    {slice : CurvePoint t → Prop}
    {diskOf : CurvePoint t → Disk}
    {param : Disk → CurvePoint t → ℤ}
    {CentreMatches NotInfinity : CurvePoint t → Prop}
    (c3 : DiskSpec t p Disk slice diskOf param
      CentreMatches NotInfinity)
    (s : CurvePoint t) (hs : slice s) :
    (p : ℤ) ∣ param (diskOf s) s :=
  c3.param_dvd s hs

end GoormaghtighH2TheoryC2Disk

-- Friction footer:
-- Trouble: "C2" names shape+tail in the general spelling but
-- only `y^2 ∣ tail` in the Exact-3 spelling, and truncated
-- coefficient lists with a unit lead invite quoting Stage-1
-- exports as a discharge while the tail and disk assignment
-- are still unlabelled.
-- Rule: every C2/C3 statement names its spelling, curve/prime/
-- precision/truncation/tail-exponent/disk/parameter/row, keeps
-- shape, gate (kind as data, no j0 constructor), value_id, and
-- tail_bound as separate fields, and pairs with a DiskSpec
-- whose centre_matches/not_infinity/param_dvd are separate;
-- measure by whether any consumer can cite a gate without
-- naming the tail factor and the assigned disk.
-- Status: statement only, UNCHECKED (no Lean run in this slot);
-- first instances owed are the t8 promotion C2/C3 pair and the
-- p = 5 multi-disk same-row family.
