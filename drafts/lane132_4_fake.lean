/- lane132_4 -- fake-Selmer sieve STATEMENT + CERTIFICATE for C19:
   the 5-prime cover pinning point coords to {0, d0}.

   WHAT IS PROVED HERE (finite core, core Lean only, no imports):
   for the five prime certificates below (p = 17, 109, 7, 19, 41, in
   lane131_9 greedy order), a kernel coord c in F2^6 survives all five
   local-image tests Lambda_p(c) in mu_p iff c = 0 or c = d0Coords
   (mask 5).  Stepwise survivor counts 64 -> 24 -> 9 -> 6 -> 4 -> 2,
   and every prime is necessary (drop-one survivors 5,4,4,4,4).
   This strictly strengthens lane131_3_m265 (p = 7 alone: missing
   coset c5+c6=1 excluded, 32 coords left) to a 2-coord pin.

   WHAT IS NOT PROVED (statement-only, `_owed` fields below):
   the tie of each Lambda_p / mu_p table to the exported beta_j and
   to C19(Q_p) points, and the GRH-conditional kernel identification.
   closes = 0, delta_paid = 0, span stays 5/6, Coleman promotions = 0,
   GRH = 1 throughout (kerDim = 6, s = 6, kerDimUpper = 6,
   isoUsed = 0, certifyMode = 0).  No BridgeInputs field discharged.
   POINT coords only: this sieve must never filter divisor/producer
   candidates (lane131_9 D: known-span divisor coords are killed at
   some p; a raising divisor would be killed at p = 7 by design).

   DATA PROVENANCE: Lambda_p columns and mu_p (infinity over-approx
   {0, parity} included, so the kill is conservative) recomputed
   2026-12-22 from drafts/solve121_c19iso_export.json by the
   lane131_9_c19.py machinery (beta_j mod p, norms Res(fac, beta mod
   fac), mu via Norm(z(yz-1)) = fac(0)*rev_fac(y), Weierstrass disks
   via Legendre f'(y)); p = 7 table agrees with lane130_1/lane131_3
   (lamCols masks [0,6,6,6,12,12], mu masks [0,1,3,6]).
   ENCODING: coord mask c = sum b_j 2^j (b0..b5, export basis);
   local vector = mask over g mod p factor components in the order
   of `degs`; lamCols[j] = Lambda_p(e_j) as a mask; Lambda_p(c) is
   the xor of the selected columns; mu = list of mu_p masks.
   No placeholder proof terms anywhere in this file. -/

namespace Lane132Fake

/-- Kernel coord in F2^6 (export basis, kerDim = 6). -/
structure Coord6 where
  b0 : Bool
  b1 : Bool
  b2 : Bool
  b3 : Bool
  b4 : Bool
  b5 : Bool
  deriving DecidableEq, Repr

def maskOf (c : Coord6) : Nat :=
  (if c.b0 then 1 else 0) + (if c.b1 then 2 else 0)
    + (if c.b2 then 4 else 0) + (if c.b3 then 8 else 0)
    + (if c.b4 then 16 else 0) + (if c.b5 then 32 else 0)

def zeroCoord : Coord6 := ⟨false, false, false, false, false, false⟩

/-- d0Coords = [1,0,1,0,0,0], mask 5 (point (0,1); identification
    with that point is d0_coord_owed below). -/
def d0Coord : Coord6 := ⟨true, false, true, false, false, false⟩

theorem mask_zero : maskOf zeroCoord = 0 := by decide
theorem mask_d0 : maskOf d0Coord = 5 := by decide

/-- One prime's fake-Selmer local-image certificate. -/
structure PrimeCert where
  p : Nat
  /-- Degrees of the factors of g mod p, in component order. -/
  degs : List Nat
  /-- Lambda_p(e_j) masks, j = 0..5. -/
  lamCols : List Nat
  /-- mu_p masks (finite disks + infinity over-approx). -/
  mu : List Nat
  deriving DecidableEq, Repr

/-- Lambda_p(c): xor of columns selected by the bits of mask c. -/
def lamMask : List Nat -> Nat -> Nat
  | [], _ => 0
  | col :: cols, c =>
      Nat.xor (if c % 2 = 1 then col else 0) (lamMask cols (c / 2))

def survivesB (cert : PrimeCert) (c : Nat) : Bool :=
  decide (lamMask cert.lamCols c ∈ cert.mu)

def cert17 : PrimeCert where
  p := 17
  degs := [1, 1, 2, 6, 11, 16]
  lamCols := [48, 48, 34, 6, 18, 40]
  mu := [0, 12, 17, 18, 19, 23, 29, 30, 40, 53, 58]

def cert109 : PrimeCert where
  p := 109
  degs := [1, 1, 1, 4, 4, 6, 20]
  lamCols := [126, 57, 116, 48, 119, 95]
  mu := [0, 5, 7, 10, 15, 17, 20, 23, 24, 34, 36, 43, 46, 53, 54, 57, 60, 63, 66, 68, 75, 78, 80, 89, 90, 92, 99, 101, 106, 111, 113, 114, 116, 120, 123, 126]

def cert7 : PrimeCert where
  p := 7
  degs := [1, 2, 16, 18]
  lamCols := [0, 6, 6, 6, 12, 12]
  mu := [0, 1, 3, 6]

def cert19 : PrimeCert where
  p := 19
  degs := [1, 2, 10, 24]
  lamCols := [3, 12, 3, 0, 5, 3]
  mu := [0, 1, 3, 6, 10, 12]

def cert41 : PrimeCert where
  p := 41
  degs := [1, 1, 35]
  lamCols := [3, 5, 6, 5, 0, 6]
  mu := [0, 5, 6, 7]

/-- The 5-prime cover, lane131_9 greedy order. -/
def certs : List PrimeCert := [cert17, cert109, cert7, cert19, cert41]

theorem cert_primes : certs.map PrimeCert.p = [17, 109, 7, 19, 41] := by
  decide

/-- Certificate shape: 6 columns, factor degrees sum to N = 37,
    0 in mu_p (infinity), calibration Lambda_p(d0) in mu_p. -/
theorem cert_shape :
    certs.all (fun cert =>
      cert.lamCols.length == 6
        && cert.degs.foldl (· + ·) 0 == 37
        && survivesB cert 0
        && survivesB cert 5) = true := by
  decide +kernel

/-- Calibration values Lambda_p(d0), in cover order. -/
theorem lam_d0_values :
    certs.map (fun cert => lamMask cert.lamCols 5) = [18, 10, 6, 0, 5] := by
  decide +kernel

def survAfter (cs : List PrimeCert) : List Nat :=
  (List.range 64).filter (fun c => cs.all (fun cert => survivesB cert c))

/-- Stepwise pin: 64 -> 24 (p17) -> 9 (+p109) -> 6 (+p7)
    -> 4 (+p19) -> 2 (+p41). -/
theorem stepwise_counts :
    [ (survAfter [cert17]).length,
      (survAfter [cert17, cert109]).length,
      (survAfter [cert17, cert109, cert7]).length,
      (survAfter [cert17, cert109, cert7, cert19]).length,
      (survAfter certs).length ] = [24, 9, 6, 4, 2] := by
  decide +kernel

/-- THE CERTIFICATE: survivors of all five primes are exactly
    {0, d0} as masks. -/
theorem survivors_eq : survAfter certs = [0, 5] := by
  decide +kernel

/-- Every prime is necessary: dropping any one leaves > 2 survivors
    (exact drop-one survivor lists, in cover order). -/
theorem drop_one_survivors :
    [ survAfter [cert109, cert7, cert19, cert41],
      survAfter [cert17, cert7, cert19, cert41],
      survAfter [cert17, cert109, cert19, cert41],
      survAfter [cert17, cert109, cert7, cert41],
      survAfter [cert17, cert109, cert7, cert19] ]
    = [ [0, 2, 4, 5, 9], [0, 5, 48, 58], [0, 5, 35, 41],
        [0, 5, 51, 54], [0, 5, 53, 63] ] := by
  decide +kernel

/-- Coord form of the certificate (unconditional, finite). -/
theorem survives_all_iff (c : Coord6) :
    (∀ cert ∈ certs, survivesB cert (maskOf c) = true)
      ↔ c = zeroCoord ∨ c = d0Coord := by
  cases c with
  | mk b0 b1 b2 b3 b4 b5 =>
      cases b0 <;> cases b1 <;> cases b2 <;> cases b3 <;> cases b4
        <;> cases b5 <;> decide

/-- Missing-coset corollary (the lane131_3 p = 7 statement, now a
    corollary of the 5-prime pin): survivors lie in ker L. -/
theorem survives_all_kerL (c : Coord6)
    (h : ∀ cert ∈ certs, survivesB cert (maskOf c) = true) :
    Bool.xor c.b4 c.b5 = false := by
  refine Or.elim ((survives_all_iff c).mp h) ?_ ?_
  · intro h0; rw [h0]; decide
  · intro h5; rw [h5]; decide

/-! ## Bridge statement (hypotheses owed; conditional theorem only)

    Each `_owed` field is an identification still to be proved for
    the real curve C19 at each of the five primes.  Discharge route
    per prime p: g mod p factorisation with degrees `cert.degs`
    (separable, p not in S, beta_j units above p), norm computations
    giving `cert.lamCols`, Q_p valuation/disk enumeration giving
    `cert.mu` (integral-y disks, Weierstrass disks, infinity disk
    with even valuation), tied to the exported ambient generators /
    kernel basis.  grh_kernel_identification_owed presupposes the
    GRH-conditional kernel identification (delta_class at C19 owed,
    paid at t9 only); a point outside the exported kernel is
    unaddressed until it is proved. -/

structure SieveHypotheses where
  Point : Type
  SelmerClass : Type
  coordOf : Point -> Coord6
  delta : Point -> SelmerClass
  beta : Coord6 -> SelmerClass
  /-- Localisation at cert.p, in cert's factor-component mask basis. -/
  localOfSelmer : PrimeCert -> SelmerClass -> Nat
  localOfPoint : PrimeCert -> Point -> Nat
  /-- p usable: p odd, p ∉ S, g separable mod p, beta_j units above p. -/
  usable : PrimeCert -> Prop
  usable_owed : ∀ cert ∈ certs, usable cert
  beta_local_owed :
    ∀ cert ∈ certs, ∀ c : Coord6,
      localOfSelmer cert (beta c) = lamMask cert.lamCols (maskOf c)
  point_local_mem_mu_owed :
    ∀ cert ∈ certs, ∀ P : Point, localOfPoint cert P ∈ cert.mu
  delta_local_compat_owed :
    ∀ cert ∈ certs, ∀ P : Point,
      localOfSelmer cert (delta P) = localOfPoint cert P
  grh_kernel_identification_owed :
    ∀ P : Point, ∃ c : Coord6, delta P = beta c ∧ coordOf P = c
  d0Point : Point
  d0_coord_owed : coordOf d0Point = d0Coord

/-- Conditional pin: under SieveHypotheses, every rational point has
    coords 0 or d0Coords.  Formal implication only; discharges
    nothing until every `_owed` field is proved.  Consumption
    (re-pointed Mordell-Weil sieve / Coleman fusion on the pinned
    cosets) is a further owed step, not stated here. -/
theorem point_coord_zero_or_d0 (H : SieveHypotheses) (P : H.Point) :
    H.coordOf P = zeroCoord ∨ H.coordOf P = d0Coord := by
  refine Exists.elim (H.grh_kernel_identification_owed P) ?_
  intro c hc
  have hsurv : ∀ cert ∈ certs, survivesB cert (maskOf c) = true := by
    intro cert hcert
    have hmu := H.point_local_mem_mu_owed cert hcert P
    rw [← H.delta_local_compat_owed cert hcert P, hc.1,
      H.beta_local_owed cert hcert c] at hmu
    show decide (lamMask cert.lamCols (maskOf c) ∈ cert.mu) = true
    rw [decide_eq_true_eq]
    exact hmu
  rw [hc.2]
  exact (survives_all_iff c).mp hsurv

end Lane132Fake
