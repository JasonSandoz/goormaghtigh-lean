/- lane131_3 -- MOONSHOT265 formalisation (C19 missing coset, p = 7).

   STATUS: finite core PROVED below (R1 factor product, R2 norm Legendre
   bits, R4 residue/disk/mu enumeration, 32/32 kill, coset arithmetic,
   calibration).  R3/R5 are STATEMENT-ONLY: they appear as labelled
   hypothesis fields (suffix _owed) of BridgeHypotheses /
   ConsumptionHypotheses, and the theorems after them are conditional
   implications only.  Nothing here discharges a BridgeInputs field,
   pays delta_class, or closes the C19 gap: closes = 0, delta_paid = 0,
   span stays 5/6, GRH = 1 throughout (kerDim = 6, s = 6,
   kerDimUpper = 6, isoUsed = 0 after solve121; certifyMode = 0).

   No placeholder proof terms are used anywhere in this file.
   Core Lean only, no imports (minimal-imports rule taken to its limit);
   the coordinator check is one GHA heavy slot after commit/push, see
   drafts/lane131_3_m265.md for the exact dispatch command.
   Indexing: coord bits b0..b5 are 0-indexed; the missing coset is
   b4 xor b5 = true, i.e. c5 + c6 = 1 in 1-indexed notation.
   Local vector components are ordered by the g mod 7 factor degrees
   [1, 2, 16, 18]; component 3 is the degree-18 factor. -/

namespace Lane131M265

/-- A kernel coordinate vector c in F2^6 (export basis, kerDim = 6). -/
structure Coord6 where
  b0 : Bool
  b1 : Bool
  b2 : Bool
  b3 : Bool
  b4 : Bool
  b5 : Bool
  deriving DecidableEq, Repr

/-- Lambda_7 columns: column j is the local image of beta_{e_j}, components
    ordered by factor degrees [1, 2, 16, 18].  Data provenance: lane129 /
    lane130_1, recomputed in drafts/lane131_3_m265.py (determinant norms).
    The tie from the exported beta_j to these columns is NOT proved here;
    it is the beta_local_owed field of BridgeHypotheses (R1+R2 debt). -/
def lamCols : List (List Bool) :=
  [[false, false, false, false],
   [false, true,  true,  false],
   [false, true,  true,  false],
   [false, true,  true,  false],
   [false, false, true,  true],
   [false, false, true,  true]]

def xorVec : List Bool -> List Bool -> List Bool
  | [], ys => ys
  | xs, [] => xs
  | x :: xs, y :: ys => Bool.xor x y :: xorVec xs ys

/-- Lambda_7(c): xor of the columns selected by the bits of c. -/
def lam (b0 b1 b2 b3 b4 b5 : Bool) : List Bool :=
  xorVec (if b0 then [false, false, false, false] else [false, false, false, false])
    (xorVec (if b1 then [false, true, true, false] else [false, false, false, false])
      (xorVec (if b2 then [false, true, true, false] else [false, false, false, false])
        (xorVec (if b3 then [false, true, true, false] else [false, false, false, false])
          (xorVec (if b4 then [false, false, true, true] else [false, false, false, false])
            (if b5 then [false, false, true, true] else [false, false, false, false])))))

def lamCoord (c : Coord6) : List Bool :=
  lam c.b0 c.b1 c.b2 c.b3 c.b4 c.b5

/-- mu_7 over-approximation: finite-disk vectors
    {(0,0,0,0), (0,1,1,0), (1,1,0,0)} plus the infinity-disk vector
    (1,0,0,0) (s * (deg mod 2) for s = 1; s = 0 gives (0,0,0,0)).
    Over-approximation only makes the kill harder.  Completeness of this
    list for C19(Q_7) points is NOT proved here; it is the
    point_local_mem_mu_owed field of BridgeHypotheses (R4 debt). -/
def muList : List (List Bool) :=
  [[false, false, false, false],
   [false, true,  true,  false],
   [true,  true,  false, false],
   [true,  false, false, false]]

/-! ## Finite core: separator, 32/32 kill, coset arithmetic -/

/-- Separator: the degree-18 component of Lambda_7(c) is exactly
    c5 + c6 (1-indexed), for every one of the 64 coords. -/
theorem lam_deg18_component :
    ∀ b0 b1 b2 b3 b4 b5 : Bool,
      (lam b0 b1 b2 b3 b4 b5).getD 3 false = Bool.xor b4 b5 := by
  intro b0 b1 b2 b3 b4 b5
  cases b0 <;> cases b1 <;> cases b2 <;> cases b3 <;> cases b4 <;> cases b5 <;> decide

/-- Every mu_7 vector has degree-18 component 0. -/
theorem mu_deg18_zero :
    muList.all (fun v => !(v.getD 3 false)) = true := by decide

/-- The 32/32 kill, finite form: every missing-coset coord has
    Lambda_7(c) outside mu_7. -/
theorem kill32_missing_coset :
    ∀ b0 b1 b2 b3 b4 b5 : Bool,
      Bool.xor b4 b5 = true -> lam b0 b1 b2 b3 b4 b5 ∉ muList := by
  intro b0 b1 b2 b3 b4 b5
  cases b0 <;> cases b1 <;> cases b2 <;> cases b3 <;> cases b4 <;> cases b5 <;> decide

theorem kill_coord (c : Coord6) (h : Bool.xor c.b4 c.b5 = true) :
    lamCoord c ∉ muList :=
  kill32_missing_coset c.b0 c.b1 c.b2 c.b3 c.b4 c.b5 h

/-- Fake-Selmer membership excludes the missing coset (unconditional,
    finite): if Lambda_7(c) lies in mu_7 then c5 + c6 = 0. -/
theorem fakeSelmer_missing_excluded (c : Coord6) (h : lamCoord c ∈ muList) :
    Bool.xor c.b4 c.b5 = false := by
  cases hx : Bool.xor c.b4 c.b5 with
  | false => exact hx
  | true => exact absurd h (kill_coord c hx)

/-- Coset arithmetic: missing coset is exactly b4 != b5. -/
theorem missing_iff_ne :
    ∀ b4 b5 : Bool, (Bool.xor b4 b5 = true) ↔ b4 ≠ b5 := by
  intro b4 b5
  cases b4 <;> cases b5 <;> decide

/-- Bit decoding of a natural in [0, 64), for counting statements. -/
def decodeBit (c j : Nat) : Bool := ((c / 2 ^ j) % 2) == 1

def lamNat (c : Nat) : List Bool :=
  lam (decodeBit c 0) (decodeBit c 1) (decodeBit c 2)
      (decodeBit c 3) (decodeBit c 4) (decodeBit c 5)

def missingNat (c : Nat) : Bool :=
  Bool.xor (decodeBit c 4) (decodeBit c 5)

/-- Counts: 32 missing + 32 known = 64; 32/32 missing killed;
    0/32 known killed (mutation control: the known coset survives). -/
theorem missing_count :
    ((List.range 64).filter missingNat).length = 32 := by decide +kernel

theorem known_count :
    ((List.range 64).filter (fun c => !(missingNat c))).length = 32 := by
  decide +kernel

theorem killed_count :
    ((List.range 64).filter
      (fun c => missingNat c && !decide (lamNat c ∈ muList))).length = 32 := by
  decide +kernel

theorem known_killed_count :
    ((List.range 64).filter
      (fun c => !(missingNat c) && !decide (lamNat c ∈ muList))).length = 0 := by
  decide +kernel

/-- Robustness: flipping the Weierstrass-disk first bit (the (1,1,0,0)
    vector to (0,1,0,0)) still kills 32/32. -/
theorem kill32_weierstrass_flip :
    ∀ b0 b1 b2 b3 b4 b5 : Bool,
      Bool.xor b4 b5 = true ->
      lam b0 b1 b2 b3 b4 b5 ∉
        [[false, false, false, false],
         [false, true,  true,  false],
         [false, true,  false, false],
         [true,  false, false, false]] := by
  intro b0 b1 b2 b3 b4 b5
  cases b0 <;> cases b1 <;> cases b2 <;> cases b3 <;> cases b4 <;> cases b5 <;> decide

/-! ## Calibration and known span (finite checks only) -/

/-- d0Coords from the export. -/
def d0Coord : Coord6 := ⟨true, false, true, false, false, false⟩

/-- Calibration: Lambda_7(d0Coords) = mu_7(y = 0) = (0,1,1,0), and it
    lies in mu_7.  The identification of d0Coords with the point (0,1)
    is export provenance, recorded as d0_coord_owed below. -/
theorem calibration_d0 :
    lamCoord d0Coord = [false, true, true, false] ∧ lamCoord d0Coord ∈ muList := by
  decide

/-- Known generator coords (provenance crack33 via lane129/lane130_1;
    rank 5, span 5/6 -- rank and span equality are NOT proved here,
    they are the span5of6_eq_kerL_owed field below). -/
def knownCoords : List Coord6 :=
  [⟨true,  false, true,  false, false, false⟩,
   ⟨true,  true,  false, false, true,  true⟩,
   ⟨false, false, false, false, true,  true⟩,
   ⟨false, true,  true,  false, false, false⟩,
   ⟨true,  true,  false, true,  false, false⟩,
   ⟨true,  true,  true,  true,  true,  true⟩,
   ⟨true,  true,  true,  true,  false, false⟩]

theorem known_all_in_kerL :
    knownCoords.all (fun c => !(Bool.xor c.b4 c.b5)) = true := by decide

theorem known_length : knownCoords.length = 7 := by decide

/-! ## R1 finite part: g mod 7 factor product

    Polynomials are coefficient lists low-to-high, normalised mod 7.
    g(z) = z^37 + 4 * sum_{i<37} z^i.  Irreducibility of the factors
    and separability of g mod 7 are verified in python (Rabin / gcd);
    in Lean irreducibility is stated precisely below and carried as
    the g18_irreducible_owed field -- not proved here. -/

def paddMod7 : List Nat -> List Nat -> List Nat
  | [], ys => ys
  | xs, [] => xs
  | x :: xs, y :: ys => ((x + y) % 7) :: paddMod7 xs ys

def pmulMod7 : List Nat -> List Nat -> List Nat
  | [], _ => []
  | x :: xs, ys =>
      paddMod7 (ys.map (fun y => (x * y) % 7)) (0 :: pmulMod7 xs ys)

def factor1 : List Nat := [4, 1]
def factor2 : List Nat := [5, 5, 1]
def factor16 : List Nat := [3, 0, 3, 6, 2, 3, 2, 4, 4, 1, 2, 4, 1, 2, 3, 6, 1]
def factor18 : List Nat := [1, 5, 1, 6, 6, 1, 6, 4, 1, 4, 4, 2, 4, 1, 0, 4, 3, 3, 1]

def gMod7 : List Nat := List.replicate 37 4 ++ [1]

theorem factor_degrees :
    [factor1.length, factor2.length, factor16.length, factor18.length]
      = [2, 3, 17, 19] := by decide

/-- R1 product identity: (z+4)(z^2+5z+5)(deg16)(deg18) = g mod 7. -/
theorem g_mod7_factor_product :
    pmulMod7 (pmulMod7 (pmulMod7 factor1 factor2) factor16) factor18
      = gMod7 := by
  decide +kernel

/-- Precise irreducibility statement for a normalised monic polynomial
    over F7, in the coefficient-list representation.  Statement only:
    no instance is proved in this file. -/
def IrreducibleMod7 (f : List Nat) : Prop :=
  (∀ a ∈ f, a < 7) ∧
  2 ≤ f.length ∧
  f.getD (f.length - 1) 0 = 1 ∧
  ∀ a b : List Nat,
    (∀ x ∈ a, x < 7) -> (∀ x ∈ b, x < 7) ->
    pmulMod7 a b = f -> a.length ≤ 1 ∨ b.length ≤ 1

/-! ## R2 finite part: degree-18 norm Legendre bits

    Norms of beta_j from F7[z]/(factor18) are [4,1,4,1,5,5] (python:
    determinant-of-multiplication; lane130_1: resultant).  Here only
    their Legendre bits and agreement with the Lambda_7 columns are
    proved; the norm computation tie is beta_local_owed. -/

def legendreBit7 (n : Nat) : Bool :=
  match n % 7 with
  | 3 => true
  | 5 => true
  | 6 => true
  | _ => false

def normDeg18Values : List Nat := [4, 1, 4, 1, 5, 5]

theorem norm_deg18_legendre_bits :
    normDeg18Values.map legendreBit7
      = [false, false, false, false, true, true] := by decide

theorem lamCols_deg18_bits :
    lamCols.map (fun col => col.getD 3 false)
      = [false, false, false, false, true, true] := by decide

theorem norm_deg18_units :
    normDeg18Values.all (fun n => !(n % 7 == 0)) = true := by decide

/-! ## R4 finite part: f table, disk residues, infinity parity

    f(y) = 1 + 4y + ... + 4y^37.  Integral-y residues that can occur
    for a Q_7 point are those with f(y) a square or 0 mod 7:
    y in {0,1,2,5,6} (f = 2 at y = 1,2 is a square mod 7).
    The valuation case split (integral y / Weierstrass disk y = 5 /
    v7(y) < 0 infinity disk) and the norm formula for delta(P) are
    the analytic debt inside point_local_mem_mu_owed. -/

def fEvalMod7 (y : Nat) : Nat :=
  ((List.range 38).foldl
    (fun acc i => acc + (if i = 0 then 1 else 4 * y ^ i)) 0) % 7

theorem f_table_mod7 :
    (List.range 7).map fEvalMod7 = [1, 2, 2, 6, 3, 0, 4] := by
  decide +kernel

def isSquareMod7 (n : Nat) : Bool := [0, 1, 2, 4].contains (n % 7)

theorem disk_residues :
    (List.range 7).filter (fun y => isSquareMod7 (fEvalMod7 y))
      = [0, 1, 2, 5, 6] := by
  decide +kernel

/-- Per-disk mu vectors (python determinant norms of z*(y*z-1);
    y = 5 uses the Weierstrass bit Legendre f'(5) on the linear
    factor).  Finite data check: each lies in muList. -/
theorem disk_mu_vectors_in_mu :
    ([[false, true,  true,  false],   -- y = 0
      [true,  true,  false, false],   -- y = 1
      [false, false, false, false],   -- y = 2
      [false, true,  true,  false],   -- y = 5 (Weierstrass)
      [false, true,  true,  false]]   -- y = 6
     ).all (fun v => decide (v ∈ muList)) = true := by decide

/-- Infinity disk parity: factor degrees [1,2,16,18] mod 2, so the
    degree-18 component at infinity is 0 for either s in {0,1}. -/
theorem infinity_parity :
    [1, 2, 16, 18].map (fun d => d % 2) = [1, 0, 0, 0] := by decide

/-! ## R3 bridge design (statement-only hypotheses)

    Every field below is an OWED identification, labelled _owed.
    The conditional theorems after the structure are formal
    implications from these fields plus the finite kill; they
    discharge nothing until each field is proved for the real
    curve C19, its Jacobian, and the exported kernel basis.
    In particular grh_kernel_identification_owed presupposes the
    GRH-conditional kernel identification (ambient S-unit
    completeness / delta_class at C19, still owed; paid at t9 only)
    and span5of6_eq_kerL_owed presupposes the known span being
    exactly ker L at 5/6 (no sixth generator is produced). -/

structure BridgeHypotheses where
  /-- Rational points of C19 (abstract until instantiated). -/
  Point : Type
  /-- Fake-Selmer / ambient class group receiving delta(P) and beta_c. -/
  SelmerClass : Type
  /-- Coordinate of a point in the exported kernel basis. -/
  coordOf : Point -> Coord6
  /-- Descent map P |-> class of y - theta. -/
  delta : Point -> SelmerClass
  /-- Explicit representative beta_c from the ambient generators. -/
  beta : Coord6 -> SelmerClass
  /-- Localisation at 7 of a Selmer class, in the factor-component
      basis of lamCols / muList. -/
  localOfSelmer : SelmerClass -> List Bool
  /-- Local image of a point at 7 (mu_7 side). -/
  localOfPoint : Point -> List Bool
  /-- The known span (Gamma coords), as a predicate on coords. -/
  knownSpan : Coord6 -> Prop
  /-- R1 debt: degree-18 factor irreducible over F7 (python Rabin;
      Lean proof owed). -/
  g18_irreducible_owed : IrreducibleMod7 factor18
  /-- R1+R2 debt: localisation of beta_c is Lambda_7(c).  Discharge
      route: factorisation of g mod 7 (product proved above) +
      irreducibility + norm computations for beta_j (degree-18
      norms [4,1,4,1,5,5], bits proved above) in all four factors,
      tied to the exported ambient generators / kernel basis. -/
  beta_local_owed : ∀ c : Coord6, localOfSelmer (beta c) = lamCoord c
  /-- R4 debt: every rational point has local image in mu_7.
      Discharge route: Q_7 valuation cases -- integral y with
      residue in {0,1,2,5,6} (finite part proved above), Weierstrass
      disk y = 5, infinity disk v7(y) < 0 with v7(y) even since
      beta_c is a unit above 7 -- plus the delta norm formula. -/
  point_local_mem_mu_owed : ∀ P : Point, localOfPoint P ∈ muList
  /-- Functoriality debt: localisation of delta(P) is the local
      image of P. -/
  delta_local_compat_owed :
    ∀ P : Point, localOfSelmer (delta P) = localOfPoint P
  /-- R3 / GRH debt: delta(P) equals beta_c for c = coordOf P.
      This presupposes the GRH-conditional kernel identification
      (kerDim = 6 = kerDimUpper, s = 6, isoUsed = 0, certifyMode = 0;
      ambient completeness / delta_class at C19 still owed).  A point
      whose true Selmer class had a component outside the exported
      kernel is not addressed until this field is proved. -/
  grh_kernel_identification_owed :
    ∀ P : Point, ∃ c : Coord6, delta P = beta c ∧ coordOf P = c
  /-- Span debt: known span is exactly ker L, at 5/6.  Finite checks
      above show the listed known coords lie in ker L; rank 5 and
      equality (generator-coord provenance) are owed here. -/
  span5of6_eq_kerL_owed :
    ∀ c : Coord6, knownSpan c ↔ Bool.xor c.b4 c.b5 = false
  /-- Calibration identification debt: the point (0,1) has coords
      d0Coords.  (Finite calibration Lambda_7(d0) = mu_7(0) is
      proved above as calibration_d0.) -/
  d0Point : Point
  d0_coord_owed : coordOf d0Point = d0Coord

/-- R3 conditional theorem: under BridgeHypotheses, no rational point
    lies in the missing coset c5 + c6 = 1. -/
theorem point_not_missing_coset (H : BridgeHypotheses) (P : H.Point) :
    Bool.xor (H.coordOf P).b4 (H.coordOf P).b5 = false := by
  refine Exists.elim (H.grh_kernel_identification_owed P) ?_
  intro c hc
  have hlam : lamCoord c ∈ muList := by
    have hmu := H.point_local_mem_mu_owed P
    rw [← H.delta_local_compat_owed P, hc.1, H.beta_local_owed c] at hmu
    exact hmu
  rw [hc.2]
  exact fakeSelmer_missing_excluded c hlam

/-- R3 conditional corollary: point coords lie in the known span
    (5/6), i.e. [P - infinity] in Gamma + 2J(Q) once R5 identification
    fields are supplied. -/
theorem point_in_known_span (H : BridgeHypotheses) (P : H.Point) :
    H.knownSpan (H.coordOf P) :=
  (H.span5of6_eq_kerL_owed (H.coordOf P)).mpr (point_not_missing_coset H P)

/-! ## R5 consumption design (statement-only hypotheses)

    Re-pointing cond2 / the Mordell-Weil sieve at Gamma + 2J(Q)
    cosets instead of cond1-at-Gamma (which fails by dimension
    5 < 6 at C19) is a theory audit owed; the fields below name
    exactly what it must supply.  No existing BridgeInputs field
    is discharged by this design. -/

structure ConsumptionHypotheses (H : BridgeHypotheses) where
  /-- Jacobian classes [P - infinity] (abstract). -/
  JacClass : Type
  /-- Sieve disks / residue classes to be excluded (abstract). -/
  Disk : Type
  classOfPoint : H.Point -> JacClass
  inDisk : H.Point -> Disk -> Prop
  /-- Membership in Gamma + 2J(Q), as a predicate on Jacobian classes. -/
  gammaPlus2J : JacClass -> Prop
  /-- R5 identification debt: known-span coords give
      [P - infinity] in Gamma + 2J(Q).  Discharge route: injectivity
      of J(Q)/2J(Q) into the (fake) Selmer group plus identification
      of the known span with Gamma modulo 2J(Q), under the same
      GRH kernel identification as R3. -/
  gamma_identification_owed :
    ∀ P : H.Point, H.knownSpan (H.coordOf P) ->
      gammaPlus2J (classOfPoint P)
  /-- R5 sieve debt: the re-pointed sieve (image Gamma_l + 2J(F_l),
      computable without the sixth generator) excludes every
      Gamma + 2J(Q) class from each sieved disk. -/
  sieve_excludes_owed :
    ∀ (P : H.Point) (d : Disk),
      inDisk P d -> gammaPlus2J (classOfPoint P) -> False

/-- R5 conditional theorem: under R3+R5 hypotheses, no rational
    point lies in a sieved disk.  Formal implication only. -/
theorem no_point_in_sieved_disk (H : BridgeHypotheses)
    (R : ConsumptionHypotheses H) (P : H.Point) (d : R.Disk) :
    R.inDisk P d -> False :=
  fun hd =>
    R.sieve_excludes_owed P d hd
      (R.gamma_identification_owed P (point_in_known_span H P))

end Lane131M265
