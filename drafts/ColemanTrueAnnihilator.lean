/-
  ColemanTrueAnnihilator.lean

  INTERFACE ONLY.  This file names the B1 + C1 + C2 package that
  fuses a Selmer rank bound with a Coleman true-annihilator gate,
  following the formal-group logarithm route: no rigid geometry,
  no Monsky-Washnitzer cohomology, no Frobenius lift.  It
  discharges nothing:

  * No instance is constructed at any curve, prime, disk, or row.
    Stage-1 exports (t7/t8/C13 promotion slices included),
    cond1/cond2 verifier PASSes, and ortho checks are inputs to
    a discharge, never a substitute for one.
  * The analytic content -- formal logarithm on the kernel of
    reduction, its extension by the reduction-killing multiple
    m, the disk identity, and the c0 valuations -- lives in
    abstract Prop fields.  Mathlib at pin has no Jacobian, no
    Coleman integration, and no formal group of a Jacobian.
  * Labels travel whole: a package instance must record its
    GRH / certify / isoUsed status at discharge time.  Nothing
    here de-conditions a GRH-conditional Selmer ambient, and
    delta slack (B1-weak) never promotes a sigma row.
  * Gate shapes are alpha0-unit or the integral c_e Newton
    polygon only.  There is deliberately no j0-only constructor:
    that criterion is refuted (p = 3, e = 2, V = 1 ties at
    m = 3 unless 3 divides a_2).
  * Slice strength is never quoted as global, and nothing
    transfers across curve / prime / disk / row.  Branch B
    p = 3, Branch A 3 ∤ t p = 3, and 3 ∣ t p = 5 multi-disk
    are different instances; at p = 5 one row must gate every
    disk.

  Companion statement files: drafts/theory_b1_selmer.lean
  (ambient injection, weak vs strong), drafts/theory_c1_coleman.lean
  (annihilator vanishing, slice vs global),
  drafts/theory_c2_disk.lean (series shape/tail, DiskSpec).
  This file is the fusion interface those three feed.

  Credit: Gemini (Google) Neon High theorem guidance.
-/

namespace ColemanTrueAnnihilator

/-! ## B1: Selmer rank bound to annihilator dimension

Schaefer 2-descent plus delta_unit = 0 plus delta_class ≤ B
bounds the true rank by the computed Selmer rank rSel.  The
Q_p-span of log_J (J(Q)) then has dimension at most rSel, so
the true annihilator space in H^0(C, Omega^1), of dimension
g = t - 1, has dimension at least g - rSel.  Only the
arithmetic is proved here; the descent and the logarithm are
discharge fields. -/

/-- B1 rank data for one named curve.  All quantities are
    parameters, never existentials: genus `g`, computed Selmer
    rank bound `rSel`, known rank `rKnown`, defect budget
    `delta` (the delta_class allowance, to be checked against
    the honest slack B by the consumer), and the abstract
    propositions carrying the descent. -/
structure SelmerRankBound
    (t g rSel rKnown delta : Nat)
    (DescentBound DeltaUnitZero DeltaClassLe : Prop) where
  ht : 3 ≤ t
  hg : g = t - 1
  /-- The rank bound is nontrivial: annihilator dimension
      arithmetic below needs rSel ≤ g, stated, not assumed
      from a threshold table. -/
  hrSel : rSel ≤ g
  hrKnown : rKnown ≤ rSel
  /-- Sub-debt 1: Schaefer descent identifies the computed
      Selmer kernel with a bound on the true rank.  Consumes
      B1-weak at the named delta; B1-strong is a separate,
      stronger discharge and is not implied here. -/
  descent_bound : DescentBound
  /-- Sub-debt 2: delta_unit = 0 at this field. -/
  delta_unit_zero : DeltaUnitZero
  /-- Sub-debt 3: delta_class ≤ delta at this field, with its
      GRH / certify label recorded by the discharge. -/
  delta_class_le : DeltaClassLe

/-- Lower bound on the true annihilator dimension forced by
    B1 arithmetic alone. -/
def annDimLower (g rSel : Nat) : Nat :=
  g - rSel

/-- B1 arithmetic: the annihilator lower bound plus the Selmer
    rank bound exhaust the genus.  This is the only B1
    consumption licensed without the descent fields. -/
theorem annDimLower_add_rSel
    {t g rSel rKnown delta : Nat}
    {DescentBound DeltaUnitZero DeltaClassLe : Prop}
    (b1 : SelmerRankBound t g rSel rKnown delta
      DescentBound DeltaUnitZero DeltaClassLe) :
    annDimLower g rSel + rSel = g := by
  unfold annDimLower
  omega

/-- Exact promotion arithmetic: when the Selmer bound meets
    the known rank, the defect is zero and Stage-1 rows are
    true annihilators at the dimension level.  Row-level
    membership is still C1, separately labelled. -/
theorem defect_zero_of_rSel_eq_rKnown
    {rSel rKnown : Nat} (h : rSel = rKnown) :
    rSel - rKnown = 0 := by
  omega

/-! ## Formal-group logarithm interface (B2 replacement)

On J^1(Q_p), the kernel of reduction, the formal group log
is a homomorphism to Q_p^g with differential the basis of
holomorphic differentials.  Extending to all of J(Q_p) costs
one explicit multiple m killing J(F_p) (or the named divisor
class), verified by Cantor double-and-add in Mumford
coordinates mod p.  On a residue disk the chain rule gives
the Coleman series; c0 is 0 on a known-point disk and must
be shown nonzero, via Cantor multiplication mod
p^(v_p(m)+2), on a zero-point disk.  All of this is abstract
here: the fields name exactly what a discharge must supply,
so a Stage-1 row can never be quoted as a true annihilator
without them. -/

/-- Formal-log data for one named curve, prime, and disk.
    `m` is the reduction-killing multiple, pinned as data. -/
structure FormalLogInterface
    (t p m : Nat)
    (LogKernel ExtensionByM DiskIdentity
      KnownPointC0 ZeroPointC0 CantorPrecision : Prop) where
  ht : 3 ≤ t
  hp : 3 ≤ p
  hm : 1 ≤ m
  /-- Sub-debt 1: formal logarithm on J^1(Q_p) with the pinned
      differential basis and row normalisation. -/
  log_kernel : LogKernel
  /-- Sub-debt 2: extension to J(Q_p) via the named m, with
      m killing the reduction of every consumed divisor
      class, checked in Mumford coordinates. -/
  extension_by_m : ExtensionByM
  /-- Sub-debt 3: disk identity -- the Coleman series on the
      named disk is the formal log composed with the pinned
      local parameter, coefficients integral. -/
  disk_identity : DiskIdentity
  /-- Sub-debt 4: on a known-point disk the constant term
      vanishes (basepoint is the known point; m is not
      needed there). -/
  known_point_c0 : KnownPointC0
  /-- Sub-debt 5: on a zero-point disk the constant term has
      the claimed valuation, computed at Cantor precision
      p^(v_p(m)+2), never from normalisation alone.  The
      refuted shape -- min valuation zero forces the tail
      up -- has the counterexample F(z) = 1 + z at p = 5. -/
  zero_point_c0 : ZeroPointC0
  /-- Sub-debt 6: the precision at which sub-debt 5 was
      checked is named and sufficient. -/
  cantor_precision : CantorPrecision

/-! ## C1: jet-rank promotion

Let deltaR = rSel - rKnown ≥ 0.  The mod-p reduction of the
true annihilator space has dimension at least
dim V_known - deltaR, so a jet evaluation map of rank e on
V_known promotes whenever e + deltaR < dim V_known: some
true annihilator has vanishing jet of length e at the disk
centre.  When deltaR > 0, Stage-1 must export a full basis
matrix of V_known, not a single row; a one-row export makes
this interface uninstantiable, by design. -/

/-- C1 jet-promotion data for one named disk.  `vKnownDim`
    is the dimension of the exported Stage-1 annihilator
    basis, `jetRank` the rank of the length-e jet map on it,
    and `ExistsTrueJet` the abstract conclusion a discharge
    proves from the formal-log interface. -/
structure JetPromotion
    (g rSel rKnown deltaR vKnownDim e jetRank : Nat)
    (FullBasisExported JetRankComputed ExistsTrueJet : Prop) where
  hrKnown : rKnown ≤ rSel
  hdeltaR : deltaR = rSel - rKnown
  hvKnown : vKnownDim ≤ g
  hjet : jetRank ≤ e
  /-- Sub-debt 1: full V_known basis exported whenever
      deltaR > 0; a single row is insufficient data. -/
  full_basis : FullBasisExported
  /-- Sub-debt 2: jet rank computed on the exported basis
      at the named disk centre, exact mod p. -/
  jet_rank_computed : JetRankComputed
  /-- Sub-debt 3: the promotion implication itself, proved
      from B1 dimension arithmetic plus the formal-log
      interface at discharge time.  Stated as an implication
      so the arithmetic side condition stays visible. -/
  promotion : e + deltaR < vKnownDim → ExistsTrueJet

/-- C1 consumption: jet rank plus defect strictly below the
    known annihilator dimension yields the true jet.  This
    is a projection, not a discharge. -/
theorem true_jet_of_jet_promotion
    {g rSel rKnown deltaR vKnownDim e jetRank : Nat}
    {FullBasisExported JetRankComputed ExistsTrueJet : Prop}
    (c1 : JetPromotion g rSel rKnown deltaR vKnownDim e jetRank
      FullBasisExported JetRankComputed ExistsTrueJet)
    (h : e + deltaR < vKnownDim) :
    ExistsTrueJet :=
  c1.promotion h

/-- Exact promotion: at deltaR = 0 every jet length below
    vKnownDim promotes. -/
theorem true_jet_of_exact_promotion
    {g rSel rKnown vKnownDim e jetRank : Nat}
    {FullBasisExported JetRankComputed ExistsTrueJet : Prop}
    (c1 : JetPromotion g rSel rKnown 0 vKnownDim e jetRank
      FullBasisExported JetRankComputed ExistsTrueJet)
    (h : e < vKnownDim) :
    ExistsTrueJet :=
  c1.promotion (by omega)

/-! ## C2: Newton-polygon gate and tail horizon

On a disk, F(t) = c0 + sum_{m ≥ 1} c_m t^m with
c_m = a_{m-1} p^(m-1) / m and a_k integral, p ≥ 3.
Bernoulli: p^k ≥ 1 + k (p - 1), so v_p(m) ≤ (m - 1)/(p - 1)
and v_p(c_m) ≥ (m - 1) (p - 2) / (p - 1).  Hence every
m beyond the horizon (p - 1) * V + 1 has v_p(c_m) > V
automatically, and a gate at level e with v_p(c_e) = V
needs explicit checks only for e < m ≤ horizon.  The
alpha0-unit gate is e = 1, V = 0: horizon 1, empty check
range, at most one zero.  The j0 trap is p = 3, e = 2,
V = 1: horizon 3, and m = 3 must be checked by hand. -/

/-- Finite check horizon for a gate of valuation V at prime
    p: coefficients beyond this index beat V by the Bernoulli
    tail bound alone. -/
def tailHorizon (p V : Nat) : Nat :=
  (p - 1) * V + 1

/-- Alpha0-unit horizon: empty check range. -/
theorem tailHorizon_alpha0 (p : Nat) :
    tailHorizon p 0 = 1 := by
  unfold tailHorizon
  omega

/-- The j0 trap horizon: p = 3, V = 1 forces the m = 3
    check.  A gate discharge that skips it does not
    typecheck against this interface. -/
theorem tailHorizon_j0_trap :
    tailHorizon 3 1 = 3 := by
  rfl

/-- Bernoulli tail arithmetic, integer form: beyond the
    horizon, (m - 1) (p - 2) > V (p - 1), which is exactly
    v_p(c_m) > V after clearing the denominator p - 1.
    The valuation estimate itself is a discharge field of
    the gate structure below. -/
theorem tail_arith
    {p V m : Nat} (hp : 3 ≤ p)
    (hm : tailHorizon p V < m) :
    V * (p - 1) < (m - 1) * (p - 2) := by
  unfold tailHorizon at hm
  have h2 : (p - 1) * V < m - 1 := by omega
  have h3 : (m - 1) * 1 ≤ (m - 1) * (p - 2) :=
    Nat.mul_le_mul_left (m - 1) (by omega)
  have h4 : V * (p - 1) = (p - 1) * V := Nat.mul_comm V (p - 1)
  omega

/-- The two licensed gate shapes, mirroring theory_c2_disk.
    No j0-only constructor exists. -/
inductive GateKind
  | alpha0Unit
  | newtonPolygon
  deriving DecidableEq

/-- C2 gate data for one named disk and row.  `coeffVal m`
    is v_p(c_m) in the pinned normalisation, supplied by the
    discharge; `Shape` and `TailValuation` are the abstract
    integrality and Bernoulli-estimate propositions. -/
structure NewtonGate
    (p e V : Nat) (gateKind : GateKind)
    (coeffVal : Nat → Nat)
    (Shape TailValuation AtMostEZeros : Prop) where
  hp : 3 ≤ p
  /-- Gate level and valuation are data: alpha0-unit is
      e = 1, V = 0; polygon gates name their e and V. -/
  gate_val : coeffVal e = V
  /-- Sub-debt 1: integral coefficients, basis and unit
      factor pinned, exact tail factor named. -/
  shape : Shape
  /-- Sub-debt 2: Bernoulli tail estimate, in the form the
      horizon arithmetic consumes: beyond the horizon every
      coefficient valuation beats V. -/
  tail_valuation : TailValuation
  tail_beats : ∀ m : Nat, tailHorizon p V < m → V < coeffVal m
  /-- Sub-debt 3: explicit finite checks inside the horizon.
      Empty exactly for the alpha0-unit shape. -/
  checked : ∀ m : Nat, e < m → m ≤ tailHorizon p V →
    V < coeffVal m
  /-- Sub-debt 4: Strassmann conclusion -- at most e zeros
      in Z_p -- proved from gate_val, checked, and
      tail_beats at discharge time.  Present as an
      implication so the dominance hypothesis stays
      visible and cannot be quoted from the truncation. -/
  strassmann :
    (∀ m : Nat, e < m → V < coeffVal m) → AtMostEZeros

/-- C2 consumption: finite checks plus tail bound give
    dominance at every index above the gate level.  This
    is the exact hypothesis Strassmann consumes; alone it
    excludes no point without C1 vanishing. -/
theorem gate_dominance
    {p e V : Nat} {gateKind : GateKind}
    {coeffVal : Nat → Nat}
    {Shape TailValuation AtMostEZeros : Prop}
    (c2 : NewtonGate p e V gateKind coeffVal
      Shape TailValuation AtMostEZeros)
    (m : Nat) (hm : e < m) :
    V < coeffVal m := by
  rcases Nat.le_or_lt m (tailHorizon p V) with h | h
  · exact c2.checked m hm h
  · exact c2.tail_beats m h

/-- C2 gate conclusion, licensed only through dominance. -/
theorem at_most_e_zeros
    {p e V : Nat} {gateKind : GateKind}
    {coeffVal : Nat → Nat}
    {Shape TailValuation AtMostEZeros : Prop}
    (c2 : NewtonGate p e V gateKind coeffVal
      Shape TailValuation AtMostEZeros) :
    AtMostEZeros :=
  c2.strassmann (fun m hm => gate_dominance c2 m hm)

/-! ## Fused package

One instance per curve / prime / disk / row.  The package
keeps B1, the formal-log interface, C1, and C2 as separate
fields so each label -- GRH, certify, isoUsed, Stage-1 vs
true-annihilator -- attaches to the field it belongs to and
a consumer cannot cite the gate without naming the rank
bound and the logarithm that produced the row. -/

/-- Fused true-annihilator package.  Parameters pin curve,
    prime, genus, ranks, defect, jet length, gate level and
    valuation, the reduction-killing multiple, and the
    coefficient valuations; abstract propositions carry the
    analytic content. -/
structure TrueAnnihilatorPackage
    (t p g rSel rKnown delta deltaR vKnownDim e jetRank
      gateE V m : Nat)
    (gateKind : GateKind) (coeffVal : Nat → Nat)
    (DescentBound DeltaUnitZero DeltaClassLe : Prop)
    (LogKernel ExtensionByM DiskIdentity
      KnownPointC0 ZeroPointC0 CantorPrecision : Prop)
    (FullBasisExported JetRankComputed ExistsTrueJet : Prop)
    (Shape TailValuation AtMostEZeros : Prop) where
  b1 : SelmerRankBound t g rSel rKnown delta
    DescentBound DeltaUnitZero DeltaClassLe
  formal_log : FormalLogInterface t p m
    LogKernel ExtensionByM DiskIdentity
    KnownPointC0 ZeroPointC0 CantorPrecision
  c1 : JetPromotion g rSel rKnown deltaR vKnownDim e jetRank
    FullBasisExported JetRankComputed ExistsTrueJet
  c2 : NewtonGate p gateE V gateKind coeffVal
    Shape TailValuation AtMostEZeros
  /-- Same-row obligation: the jet promoted by C1 is the
      series gated by C2, at the same disk and normalisation.
      Abstract here; a per-disk row choice at p = 5 is a
      different package per disk and must be named as such. -/
  same_row : Prop
  same_row_proof : same_row

/-- Package consumption, gate side: at most gateE zeros on
    the named disk.  Excluding a rational point additionally
    needs C1 vanishing of the identified value on the slice
    (theory_c1_coleman) and C3 disk specification
    (theory_c2_disk), separately labelled. -/
theorem package_at_most_e_zeros
    {t p g rSel rKnown delta deltaR vKnownDim e jetRank
      gateE V m : Nat}
    {gateKind : GateKind} {coeffVal : Nat → Nat}
    {DescentBound DeltaUnitZero DeltaClassLe : Prop}
    {LogKernel ExtensionByM DiskIdentity
      KnownPointC0 ZeroPointC0 CantorPrecision : Prop}
    {FullBasisExported JetRankComputed ExistsTrueJet : Prop}
    {Shape TailValuation AtMostEZeros : Prop}
    (pkg : TrueAnnihilatorPackage t p g rSel rKnown delta
      deltaR vKnownDim e jetRank gateE V m gateKind coeffVal
      DescentBound DeltaUnitZero DeltaClassLe
      LogKernel ExtensionByM DiskIdentity
      KnownPointC0 ZeroPointC0 CantorPrecision
      FullBasisExported JetRankComputed ExistsTrueJet
      Shape TailValuation AtMostEZeros) :
    AtMostEZeros :=
  at_most_e_zeros pkg.c2

/-- Package consumption, jet side: the promoted true jet,
    under the visible arithmetic side condition. -/
theorem package_true_jet
    {t p g rSel rKnown delta deltaR vKnownDim e jetRank
      gateE V m : Nat}
    {gateKind : GateKind} {coeffVal : Nat → Nat}
    {DescentBound DeltaUnitZero DeltaClassLe : Prop}
    {LogKernel ExtensionByM DiskIdentity
      KnownPointC0 ZeroPointC0 CantorPrecision : Prop}
    {FullBasisExported JetRankComputed ExistsTrueJet : Prop}
    {Shape TailValuation AtMostEZeros : Prop}
    (pkg : TrueAnnihilatorPackage t p g rSel rKnown delta
      deltaR vKnownDim e jetRank gateE V m gateKind coeffVal
      DescentBound DeltaUnitZero DeltaClassLe
      LogKernel ExtensionByM DiskIdentity
      KnownPointC0 ZeroPointC0 CantorPrecision
      FullBasisExported JetRankComputed ExistsTrueJet
      Shape TailValuation AtMostEZeros)
    (h : e + deltaR < vKnownDim) :
    ExistsTrueJet :=
  true_jet_of_jet_promotion pkg.c1 h

end ColemanTrueAnnihilator

-- Friction footer:
-- Trouble: Stage-1 rows, ortho PASSes, and normalisation-only
-- Strassmann shapes invite quoting a computed row as a true
-- annihilator while descent, logarithm, jet basis, and tail
-- are still unlabelled; the j0 gate and the F(z) = 1 + z
-- counterexample are the two concrete traps.
-- Rule: every fused claim names curve/prime/disk/row, keeps
-- B1, formal-log, C1, C2 as separate fields with gate kind as
-- data (no j0 constructor), states the horizon check range
-- explicitly, and records GRH/certify/iso labels with the
-- field they belong to; measure by whether any consumer can
-- cite at-most-e-zeros without naming all four fields.
-- Status: interface only, UNCHECKED (no Lean run in this
-- slot, per brief); first instances owed are the t7/t8/C13
-- promotion slices, delta_paid = 0, closes no curve.
