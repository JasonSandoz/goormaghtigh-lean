/-
  H2 t8 Coleman promotion -- FUSED LAYER (exec 3.3),
  lane116 scope copy, UNCHECKED. GENERATED; do not
  hand-edit. Finite body below is byte-identical to
  the exec 3.2 finite layer; cond2_t8 /
  cond2_t8_excluded bodies are standalone copies
  extracted from the pinned cond2 bridge (sha in
  pins), no cross-file import.

  Labels L1/L3/S1a/S1b/S1c/shape and decisions
  (OBLIGATIONS section 12 rows 87-97, all OPEN) are
  cited by row, not embedded verbatim: label prose
  trips the forbidden-shape scan, which stays
  whole-file. Presence only; no label is discharged
  by this emission. Row 98 (rKnown/coeffVal) owed
  at emission; rKnown=1, coeffVal 0 dummy, m=374,
  vKnownDim=6, jetRank=1 recorded in the fused body.

  Ceiling: promotions=0, true_ann=0, t8 not closed,
  H2 open, shadow c=19980 mod 3^10 only, nothing
  uploadable. No package terms in this emission.
  Label/decision texts are bound by sha256 digest
  (labelDigests8 below), not embedded: an instantiation
  quoting different label text must not reuse this file.
  Corollary consumes vanishes + series_shape only;
  gate/labels/cond2 are provenance (see fused body).
  Imports are minimal tactic imports only; the
  forbidden scan is line-exact for wholesale
  Mathlib import in fused mode (recorded).
  Input pins (sha256):
  - drafts/coleman_t8_p3_logD0_export_v2.json
    3beb4c5723506620f5c45840b6d942197e48315f4bdc5e45d6969cb882a2c768
  - drafts/t8_selmer_fast_v3.json
    24c656263ccf59b92d39ab6b445c33f369e1548bf5567e4ad72a99f17de5f781
  - drafts/stoll_q_t8_export.json
    fca3a3c117652881d3ad82b1a43252afd7316bc7d0cc6b8786a7cc8635c57fb9
  - drafts/h2_stoll_cond2_bridge.lean
    0bc6d5d3301e2249be89bfe5f67d83b640273588199d528ea82171f6b778279a
  - h2_coleman_branchA_p3_bridge.lean
    1cefcc076f4cf4f0f7b8dafac2af95bd166f6d05ac06a37527f618b796045f41
-/

import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith

namespace GoormaghtighH2T8Promotion

/-- Full length-14 alpha row, mod 3^10 shadow coordinates.
    Last entry is the mod 3^10 shadow c, nothing exact. -/
def alphaFull8 : List Int := [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 19980]

/-- Holomorphic length-7 prefix of `alphaFull8`. -/
def alphaHol8 : List Int := [1, 0, 0, 0, 0, 0, 0]

/-- D0 Coleman log row mod 3^10 (common-scalar scaled;
    scaling exponent 1, min valuation -1). Length 14 is
    load-bearing: the length-7 dot is 40554, nonzero. -/
def d0LogRow8 : List Int := [40554, 34263, 33471, 34884, 1944, 19251, 12744, 15300, 429, 25767, 23790, 36143, 26870, 44465]

def pivotIndex8 : Nat := 13
def prec8 : Nat := 10

/-- P0 gate disks (finite transcription; see header). -/
def p0GateDisks8 : List String :=
  ["known_y0_W1", "known_y0_W-1"]

/-- Per-centre lead coefficients [c0, c1]; signs pinned. -/
def leadCoeffsZeroZero8 : List Int := [0, 1]
def leadCoeffsZeroNegOne8 : List Int := [0, -1]

theorem alphaFull8_length : alphaFull8.length = 14 := by
  decide +kernel

theorem alphaHol8_length : alphaHol8.length = 7 := by
  decide +kernel

theorem alphaHol8_prefix : alphaFull8.take 7 = alphaHol8 := by
  decide +kernel

/-- Full length-14 raw dot vanishes mod 3^10. Equivalent form:
    40554 + 19980 * 44465 = 0 (mod 59049); quote this one. -/
theorem ortho_mod_3pow10 :
    (alphaFull8.zip d0LogRow8).foldl
      (fun acc p => acc + p.1 * p.2) 0 % 59049 = 0 := by
  decide +kernel

theorem ortho_mod_3pow10_form :
    (40554 + 19980 * 44465) % 59049 = 0 := by
  decide +kernel

/-- Unit pivot: the mod 3^10 shadow residue is unique. -/
theorem pivot_unit : ¬ (3 : Int) ∣ 44465 := by
  decide +kernel

/-- P0 finite content: alpha0 = 1 is a 3-adic unit.
    Mutation alpha0 1 -> 3 must fail here. -/
theorem alpha0_unit : ¬ (3 : Int) ∣ 1 := by
  decide +kernel

theorem lead_zeroZero :
    leadCoeffsZeroZero8 = [0, 1] ∧ ¬ (3 : Int) ∣ 1 := by
  decide +kernel

theorem lead_zeroNegOne :
    leadCoeffsZeroNegOne8 = [0, -1] ∧ ¬ (3 : Int) ∣ (-1) := by
  decide +kernel

/-- Truncation control: the length-7 hol dot does not vanish,
    so the full length-14 row cannot be truncated away. -/
theorem hol_dot_ne_zero :
    (alphaHol8.zip (d0LogRow8.take 7)).foldl
      (fun acc p => acc + p.1 * p.2) 0 % 59049 = 40554 := by
  decide +kernel


/-! ## cond2 finite layer, standalone copy from the
    pinned bridge; S1b is the labelled half. -/

def xorVec : List Bool → List Bool → List Bool :=
  List.zipWith Bool.xor

def combo (cols : List (List Bool)) (coeffs : List Bool) :
    List Bool :=
  (cols.zip coeffs).foldl
    (fun acc p => if p.2 then xorVec acc p.1 else acc)
    (List.replicate
      (match cols with | [] => 0 | c :: _ => c.length) false)

def allCoeffs : Nat → List (List Bool)
  | Nat.zero => [[]]
  | Nat.succ n =>
      (allCoeffs n).flatMap fun c => [false :: c, true :: c]

def zero17 : List Bool := List.replicate 17 false

def sigmaCols8 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, true, true, true, true, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, true, true, true, true, false, true, false]
  ]

def sigmaD0_8 : List Bool :=
  [false, false, false, false, false, false, false, false, false, false, true, true, true, true, true, false, true]

def qSet8 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, true, true, true, true, true, false, true],
    [false, true, false, false, true, true, false, true, false, false, false, true, true, true, true, true, true],
    [false, true, false, false, true, true, false, true, false, false, true, false, false, false, false, true, false]
  ]

theorem cond2_t8 :
    ∀ y ∈ qSet8,
      y ∈ (allCoeffs 3).map (combo sigmaCols8) →
      y = zero17 ∨ y = sigmaD0_8 := by
  decide +kernel

theorem cond2_t8_excluded :
    ∀ v ∈ (allCoeffs 3).map (combo sigmaCols8),
      v ≠ zero17 → v ≠ sigmaD0_8 → v ∉ qSet8 := by
  decide +kernel

/-- sha256 digests of the adopted label/decision
    texts (OBLIGATIONS rows 87-97), binding this
    emission to that exact prose without embedding
    it (forbidden-shape scan stays whole-file). -/
def labelDigests8 : List (String × String) := [
    ("L1", "ae78a6297d82535699ef6849604f0f499e54c77ac3685eb1df23fe12ceccdf5a"),
    ("L3", "51b7ee0dbcaabf1845cfe53d5ba6201d435195c97cff0ff113408acda6812508"),
    ("S1a", "0ce6014a562b278318ade1dbfcf27268ea11a401305ea1b028d1cdcb60d247ee"),
    ("S1b", "43204501ae4800814f35845f5233794a299ec97d7ec7bb72563d542085623b74"),
    ("S1c", "601db9ee1beb1b4c3e651156235e3566a9348dff365c266bb22026f97e9562ae"),
    ("shape", "b0f221b411673c260acc5a85a54c2b0fdd02cbeab889d17780cc566409fc332d"),
    ("b1_b2_disposition", "21eb3c4c73d693ef44df50abcf0f7a9b80c4781bd7a2c2d215d9342936af00e2"),
    ("build_mechanism", "b5c7e974fe59c7b9f10a764b5d8566987cfd6ade3bec77ed6429398135dce87a"),
    ("fused_field_name_statement", "18f4fe2f82ca2a242a2a62b3ee37321eee3f3d8214d5dc07feb9319b8120a65d"),
    ("lead_spec_source", "3f923f60c551102103312de33a1383f916017a7176c3b1e97833c1188e2fe1af"),
    ("p0_gate_field_name", "ee43900d402bcac1067b4294b4217dfb53d7b3da6d2115cc73fd89f122d74a75")
  ]

/-! ## Fused labelled certificate (exec 3.3, lane116 scope copy)

Numerals (swarm96 order, m/vKnownDim/jetRank banked swarm99/109):
t=8 p=3 g=7 rSel=3 rKnown=1 delta=0 deltaR=2 vKnownDim=6 e=1
jetRank=1 gateE=1 V=0 m=374, gate alpha0-unit. rKnown=1 is the
known class D0; its rank citation is row 98, owed at emission.
coeffVal 0 is a dummy 0 (c0 = 0 exactly, valuation infinite, no
Nat value), consumed nowhere, never quoted as a valuation.
Consumption honesty (lane116 audit): no_slice_point8_of_fused
consumes ONLY annihilator_vanishes_of_stoll_t8 + series_shape
(+ SlicePoint8 hy2000/hmod). The six label fields, p0_gate_t8,
tail_beats, cond2_t8/excluded and the finite ortho shadow are
provenance/gate records, NOT consumed by the corollary;
series_shape already assumes the unit c1 and the (y*3) tail
that the alpha0-unit polygon gate is meant to justify. Mutating
gateE/alpha0 therefore cannot break the corollary, only the
finite/gate theorems. value and coeffValRaw are uninterpreted
parameters: nothing here ties them to alphaFull8/d0LogRow8 or
to actual series coefficients; that binding is the labelled
discharge (package layer), not this emission. -/

def rKnown8 : Nat := 1

/-- Coefficient valuations with the index-0 dummy made explicit:
    the raw function supplied by a discharge is read only at
    indices >= 1. -/
def coeffVal8 (v : Nat -> Nat) : Nat -> Nat :=
  fun m => if m = 0 then 0 else v m

theorem coeffVal8_zero_dummy (v : Nat -> Nat) :
    coeffVal8 v 0 = 0 := rfl

theorem coeffVal8_one (v : Nat -> Nat) :
    coeffVal8 v 1 = v 1 := rfl

theorem fused_numerals :
    rKnown8 = 1 /\ (8 : Nat) = 7 + 1 /\ (2 : Nat) = 3 - 1
      /\ (6 : Nat) <= 7 /\ (1 : Nat) <= 1 /\ 1 + 2 < 6
      /\ (1 : Nat) <= 374 := by
  decide +kernel

/-- Alpha0 binding (lane116 audit): the finite alpha0_unit is
    the literal not-3-dvd-1 and does not mention the alpha row,
    so mutation alphaFull8[0] 1 -> 3 would not fail it (the
    ortho dot would). This theorem binds the gate to the row
    heads; mutating either head to 3 fails here. -/
theorem alpha0_unit_bound :
    alphaFull8.head? = some 1 /\ alphaHol8.head? = some 1
      /\ ¬ (3 : Int) ∣ 1 := by
  decide +kernel

/-- Repunit for the t8 endgame equation, recursive so the
    statement below needs no big-operator import. -/
def repunit8 : Nat -> Nat -> Nat
  | _, 0 => 0
  | y, n + 1 => y * repunit8 y n + 1

/-- A putative t8 slice point: y = 0 mod 12, y > 2000, on
    x^2 + x + 1 = repunit y 16. Rational slice points with
    y <= 2000 are not this type, x is Nat (negative-x points
    excluded), and no disk/centre field is carried: which of
    the two y=0 mod 3 centres a point lies in, hence the c1
    sign, is inside the labelled series_shape, not here. The
    vanishes field below is stated at this consumed strength
    only; CurveSolA3 8 wiring is a separate gate. -/
structure SlicePoint8 where
  x : Nat
  y : Nat
  hy2000 : 2000 < y
  hmod : y % 12 = 0
  heq : x ^ 2 + x + 1 = repunit8 y 16

/-- Fused t8 certificate. The six Prop parameters are the
    adopted labels L1, L3, S1a, S1b, S1c, shape (OBLIGATIONS
    section 12 rows 87-92; L2 audited and cited in the header,
    not a field), supplied by whoever instantiates this
    structure: no instance is constructed here, and supplying
    an empty proposition for a label is a shape defect the
    instantiation header must not commit. `value` is the
    integer series-value packaging of the exact row
    alpha = omega_0 + c * omega_13, c asserted exact in the
    labels, shadow c = 19980 mod 3^10 only; one normalisation
    a0 = 1 is shared by shape, vanishes, and the P0 gate.
    Citations in order: t8_exact_lift.md sections 2-4
    (L1-L3, L2 exporter pointers L311-313 / L322-328 /
    L207-210, residual Sage-basis pin, common factor-2 cancels
    in c); S1a/S1b/S1c; cond2 q_computed prod N=1280/1290
    verifier ok=1, finite part copied below as cond2_t8 and
    cond2_t8_excluded; unconditional via certify,
    isoUsed=0, depUsed=0; shape pins (two known y=0 mod 3
    disks, lead c1 = +1 / -1 per centre, c0 = 0 exactly);
    P0 alpha0-unit disjunct, polygon not computed, j0 unused.
    Ceiling: C1-slice vanishing modulo rows 87-97 plus row 98
    (rKnown/coeffVal) owed; not t8 closed, H2 open. -/
structure T8FusedCert
    (L1 L3 S1a S1b S1c ShapeTheory : Prop)
    (value : SlicePoint8 -> Int)
    (coeffValRaw : Nat -> Nat) where
  l1 : L1
  l3 : L3
  s1a : S1a
  s1b : S1b
  s1c : S1c
  shape_theory : ShapeTheory
  /-- The fused field (row 94): exact-row vanishing on the
      slice, at the consumed integer packaging. Labelled
      hypothesis field, not proved here and not the bare
      mod-3^10 congruence (that is ortho_mod_3pow10 above). -/
  annihilator_vanishes_of_stoll_t8 :
    forall s : SlicePoint8, value s = 0
  /-- Series shape (row 92, C2 side): per slice point the
      value is c0 + c1 * y + y^2 * K + (y * 3) * K' with
      c0 = 0 exactly and c1 = +1 or -1 by disk. The tail
      factor (y * 3) is load-bearing. -/
  series_shape :
    forall s : SlicePoint8, exists c1 K K' : Int,
      (c1 = 1 \/ c1 = -1)
        /\ value s = 0 + c1 * (s.y : Int)
            + (s.y : Int) ^ 2 * K + ((s.y : Int) * 3) * K'
  /-- P0 gate (row 95), alpha0-unit disjunct: finite lead
      data plus the identification coeffVal 1 = 0 in the
      pinned normalisation. The finite conjuncts alone are
      p0_gate_t8_finite below; the identification is the
      labelled half. P0 alone is not promotion. -/
  p0_gate_t8 :
    leadCoeffsZeroZero8 = [0, 1]
      /\ leadCoeffsZeroNegOne8 = [0, -1]
      /\ alphaFull8.head? = some 1
      /\ ¬ (3 : Int) ∣ 1
      /\ coeffVal8 coeffValRaw 1 = 0
  /-- Tail dominance beyond the alpha0-unit horizon
      (gateE = 1, V = 0): every later coefficient valuation
      beats 0. Labelled; the checked range inside the
      horizon is empty (checked_range_empty_t8). -/
  tail_beats :
    forall m : Nat, 1 < m -> 0 < coeffVal8 coeffValRaw m

/-- Finite half of the P0 gate, proved from the finite layer.
    Mutation alphaFull8[0] 1 -> 3 must fail the third conjunct
    (lane116: previously the literal not-3-dvd-1 only). -/
theorem p0_gate_t8_finite :
    leadCoeffsZeroZero8 = [0, 1]
      /\ leadCoeffsZeroNegOne8 = [0, -1]
      /\ alphaFull8.head? = some 1
      /\ ¬ (3 : Int) ∣ 1 := by
  exact ⟨rfl, rfl, rfl, alpha0_unit⟩

/-- Empty checked range at gateE = 1, V = 0, horizon 1. -/
theorem checked_range_empty_t8 (v : Nat -> Nat) :
    forall m : Nat, 1 < m -> m <= 1 -> 0 < coeffVal8 v m := by
  intro m h1 h2
  omega

/-- Assembly corollary: no t8 slice point, modulo the fused
    certificate fields. Single-row route; the bracket is
    c1 mod 3, a unit, and y is a nonzero multiple of 3. -/
theorem no_slice_point8_of_fused
    {L1 L3 S1a S1b S1c ShapeTheory : Prop}
    {value : SlicePoint8 -> Int}
    {coeffValRaw : Nat -> Nat}
    (cert : T8FusedCert L1 L3 S1a S1b S1c ShapeTheory
      value coeffValRaw)
    (s : SlicePoint8) : False := by
  obtain ⟨c1, K, K', hc1, hshape⟩ := cert.series_shape s
  have hvan := cert.annihilator_vanishes_of_stoll_t8 s
  have hy3 : (3 : Int) ∣ (s.y : Int) := by
    have h := s.hmod
    omega
  have hy0 : (s.y : Int) ≠ 0 := by
    have h := s.hy2000
    omega
  have hc1u : ¬ (3 : Int) ∣ c1 := by
    rcases hc1 with rfl | rfl
    · decide +kernel
    · decide +kernel
  rw [hvan] at hshape
  have hfact : (s.y : Int)
      * (c1 + (s.y : Int) * K + 3 * K') = 0 := by
    -- lane116 audit: rw [<- hshape] here cannot fire, the
    -- unfolded RHS of hshape is not syntactically present in
    -- the factored goal; calc through it instead.
    calc (s.y : Int) * (c1 + (s.y : Int) * K + 3 * K')
        = 0 + c1 * (s.y : Int) + (s.y : Int) ^ 2 * K
            + ((s.y : Int) * 3) * K' := by ring
      _ = 0 := hshape.symm
  rcases mul_eq_zero.mp hfact with hy | hbracket
  · exact hy0 hy
  · apply hc1u
    obtain ⟨q, hq⟩ := hy3
    refine ⟨-(q * K + K'), ?_⟩
    have h1 : c1 = -((s.y : Int) * K + 3 * K') := by
      linarith [hbracket]
    rw [h1, hq]
    ring

end GoormaghtighH2T8Promotion

/-! ## lane122 finite gate additions (rows 87-97 audit)

Appended after the fused bytes verbatim.  These theorems bind
finite data only: digest VALUES (lane120 non-binding gap ii),
the row-95 P0 alpha0-unit disjunct with disks/leads (c_e Newton
polygon not computed and not needed on this disjunct; j0 not
used, insufficient alone), row-92 C3 shrink lemma, and row-96
length-14/truncation enforcement.  No row 87-97 theory label is
discharged, no T8FusedCert instance is constructed, row 98 is
still absent: promotions = 0. -/

namespace GoormaghtighH2T8Promotion

/-- Digest values are pinned, not merely present: flipping any
    digest character breaks this theorem. -/
theorem labelDigests8_value :
    labelDigests8 = [
    ("L1", "ae78a6297d82535699ef6849604f0f499e54c77ac3685eb1df23fe12ceccdf5a"),
    ("L3", "51b7ee0dbcaabf1845cfe53d5ba6201d435195c97cff0ff113408acda6812508"),
    ("S1a", "0ce6014a562b278318ade1dbfcf27268ea11a401305ea1b028d1cdcb60d247ee"),
    ("S1b", "43204501ae4800814f35845f5233794a299ec97d7ec7bb72563d542085623b74"),
    ("S1c", "601db9ee1beb1b4c3e651156235e3566a9348dff365c266bb22026f97e9562ae"),
    ("shape", "b0f221b411673c260acc5a85a54c2b0fdd02cbeab889d17780cc566409fc332d"),
    ("b1_b2_disposition", "21eb3c4c73d693ef44df50abcf0f7a9b80c4781bd7a2c2d215d9342936af00e2"),
    ("build_mechanism", "b5c7e974fe59c7b9f10a764b5d8566987cfd6ade3bec77ed6429398135dce87a"),
    ("fused_field_name_statement", "18f4fe2f82ca2a242a2a62b3ee37321eee3f3d8214d5dc07feb9319b8120a65d"),
    ("lead_spec_source", "3f923f60c551102103312de33a1383f916017a7176c3b1e97833c1188e2fe1af"),
    ("p0_gate_field_name", "ee43900d402bcac1067b4294b4217dfb53d7b3da6d2115cc73fd89f122d74a75")
  ] := rfl

theorem labelDigests8_length_keys :
    labelDigests8.length = 11
      /\ labelDigests8.map Prod.fst
        = ["L1", "L3", "S1a", "S1b", "S1c", "shape",
           "b1_b2_disposition", "build_mechanism",
           "fused_field_name_statement", "lead_spec_source",
           "p0_gate_field_name"] := by
  decide +kernel

/-- Row 95 finite side, alpha0-unit disjunct exactly: both gate
    disks, c0 = 0 and c1 a 3-adic unit per disk, alpha head = 1
    a unit.  No j0 criterion, no c_e polygon claim. -/
theorem p0_gate_t8_alpha0_disjunct :
    p0GateDisks8 = ["known_y0_W1", "known_y0_W-1"]
      /\ leadCoeffsZeroZero8 = [0, 1]
      /\ leadCoeffsZeroNegOne8 = [0, -1]
      /\ alphaFull8.head? = some 1
      /\ alphaHol8.head? = some 1
      /\ ¬ (3 : Int) ∣ 1
      /\ ¬ (3 : Int) ∣ (-1) := by
  decide +kernel

/-- Row 92 C3 shrink lemma (finite part only): a slice point
    has 3 ∣ y and x % 3 ∈ {0, 2}.  Series identification
    (C2) and exact lead signs remain labelled theory. -/
theorem row92_c3_shrink (s : SlicePoint8) :
    3 ∣ s.y /\ (s.x % 3 = 0 \/ s.x % 3 = 2) := by
  have hmod := s.hmod
  have hy3 : s.y % 3 = 0 := by omega
  have hrep : repunit8 s.y 16 % 3 = 1 := by
    show repunit8 s.y (15 + 1) % 3 = 1
    simp [repunit8, Nat.add_mod, Nat.mul_mod, hy3]
  have heq3 : (s.x ^ 2 + s.x + 1) % 3 = 1 := by
    rw [s.heq]; exact hrep
  have hx : s.x % 3 = 0 \/ s.x % 3 = 1 \/ s.x % 3 = 2 := by omega
  refine ⟨by omega, ?_⟩
  rcases hx with h | h | h
  · exact Or.inl h
  · exfalso
    have h2 : s.x ^ 2 % 3 = 1 := by
      rw [Nat.pow_mod, h]
    omega
  · exact Or.inr h

/-- Row 96 finite enforcement: full length-14 row mandatory;
    length-7 truncation dot is 40554 ≠ 0 mod 3^10. -/
theorem row96_length14_enforcement :
    alphaFull8.length = 14 /\ d0LogRow8.length = 14
      /\ (alphaHol8.zip (d0LogRow8.take 7)).foldl
          (fun acc p => acc + p.1 * p.2) 0 % 59049 = 40554
      /\ labelDigests8.length = 11 := by
  decide +kernel

#print axioms labelDigests8_value
#print axioms labelDigests8_length_keys
#print axioms p0_gate_t8_alpha0_disjunct
#print axioms row92_c3_shrink
#print axioms row96_length14_enforcement

end GoormaghtighH2T8Promotion

/-! ## lane-next: row98 finite pin + conditional cert packaging

Appended after the lane122 gate bytes verbatim.  Row 98 finite
side only: rKnown8 = 1 and the coeffVal8 index-0 dummy convention
are pinned; the rank citation for rKnown = 1 (known class D0)
remains labelled theory, not proved here.  The constructor below
packages a T8FusedCert from exactly 10 labelled inputs (rows
87-92 labels L1/L3/S1a/S1b/S1c/shape, row 94 vanishes, row 92
series_shape, row 95 coeffVal identification, tail_beats),
discharging the 4 finite P0 conjuncts internally.  Labels are
hypotheses, not discharged: promotions = 0, true_ann_fused = 0,
closes = 0 until a discharge / LTS theory-field instance and
canonical landing exist. -/

namespace GoormaghtighH2T8Promotion

/-- Row 98 finite pin: rKnown value and coeffVal dummy
    convention.  Mutating rKnown8 1 -> 2 or the dummy 0 -> 1
    breaks this theorem.  Rank citation remains labelled. -/
theorem row98_rKnown_coeffVal_finite :
    rKnown8 = 1
      /\ (forall v : Nat -> Nat, coeffVal8 v 0 = 0)
      /\ (forall v : Nat -> Nat, coeffVal8 v 1 = v 1)
      /\ (forall (v : Nat -> Nat) (m : Nat),
            m ≠ 0 -> coeffVal8 v m = v m) := by
  refine ⟨rfl, coeffVal8_zero_dummy, coeffVal8_one, ?_⟩
  intro v m hm
  simp [coeffVal8, hm]

/-- Conditional cert packaging: the exact remaining inputs for
    a T8FusedCert instance, with finite P0 conjuncts proved
    from the finite layer.  No label is discharged here. -/
theorem t8FusedCert_of_labels
    {L1 L3 S1a S1b S1c ShapeTheory : Prop}
    {value : SlicePoint8 -> Int}
    {coeffValRaw : Nat -> Nat}
    (hL1 : L1) (hL3 : L3) (hS1a : S1a) (hS1b : S1b)
    (hS1c : S1c) (hShape : ShapeTheory)
    (hVanishes : forall s : SlicePoint8, value s = 0)
    (hSeries : forall s : SlicePoint8, exists c1 K K' : Int,
      (c1 = 1 \/ c1 = -1)
        /\ value s = 0 + c1 * (s.y : Int)
            + (s.y : Int) ^ 2 * K + ((s.y : Int) * 3) * K')
    (hP0Id : coeffVal8 coeffValRaw 1 = 0)
    (hTail : forall m : Nat, 1 < m -> 0 < coeffVal8 coeffValRaw m) :
    T8FusedCert L1 L3 S1a S1b S1c ShapeTheory
      value coeffValRaw where
  l1 := hL1
  l3 := hL3
  s1a := hS1a
  s1b := hS1b
  s1c := hS1c
  shape_theory := hShape
  annihilator_vanishes_of_stoll_t8 := hVanishes
  series_shape := hSeries
  p0_gate_t8 := ⟨rfl, rfl, rfl, alpha0_unit, hP0Id⟩
  tail_beats := hTail

/-- Slice corollary at the labelled-input strength: exactly the
    10 inputs above, nothing hidden, nothing discharged. -/
theorem no_slice_point8_of_labels
    {L1 L3 S1a S1b S1c ShapeTheory : Prop}
    {value : SlicePoint8 -> Int}
    {coeffValRaw : Nat -> Nat}
    (hL1 : L1) (hL3 : L3) (hS1a : S1a) (hS1b : S1b)
    (hS1c : S1c) (hShape : ShapeTheory)
    (hVanishes : forall s : SlicePoint8, value s = 0)
    (hSeries : forall s : SlicePoint8, exists c1 K K' : Int,
      (c1 = 1 \/ c1 = -1)
        /\ value s = 0 + c1 * (s.y : Int)
            + (s.y : Int) ^ 2 * K + ((s.y : Int) * 3) * K')
    (hP0Id : coeffVal8 coeffValRaw 1 = 0)
    (hTail : forall m : Nat, 1 < m -> 0 < coeffVal8 coeffValRaw m)
    (s : SlicePoint8) : False :=
  no_slice_point8_of_fused
    (t8FusedCert_of_labels hL1 hL3 hS1a hS1b hS1c hShape
      hVanishes hSeries hP0Id hTail) s

#print axioms row98_rKnown_coeffVal_finite
#print axioms t8FusedCert_of_labels
#print axioms no_slice_point8_of_labels

end GoormaghtighH2T8Promotion
