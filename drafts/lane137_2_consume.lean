/- lane137_2_consume -- UNCHECKED (no local Lean run this lane;
   coordinator/GHA check owed). Copy of checked lane136_1_consume.lean
   plus section 7 only: L3/L5/L7a/L7b discharged as definitional
   normalisations (auxiliary maps localOfPoint, point-delta, repOf
   defined canonically; remaining fields restated, both conversions
   proved, so assumption content is unchanged): owed fields 10 -> 6
   (L1, L2, L4, L6, L8, L12). closes=0, delta_paid=t9 only,
   span 5/6, promotions=0, BridgeInputs=5, GRH=1.
   lane136_1 header: copy of checked lane135_3_consume.lean
   (itself lane134_2 + 3 core fixes) plus section 6 discharging
   L9/L10. Header below is lane134_2's, with the L9/L10 owed claim
   superseded by section 6: owed 12 -> 10.

   lane132_1 was abstract: Point/Jac free types, pin assumed as
   `pin_owed`, coset identification assumed as one bundled field.
   This file binds, in core Lean only (no imports; none needed):

   1. CONCRETE CURVE.  C19 is the affine model w^2 = f19(y),
      f19(y) = 1 + 4y + 4y^2 + ... + 4y^37 (degree 37, genus 18;
      export normalisation "odd-degree model X^2=f(y)",
      drafts/solve121_c19iso_export.json, t=19, branch B,
      kerDim=kerDimUpper=6, isoUsed=0, certifyMode=0, GRH=1).
      `C19Point` is that point type; `d0Point = (0,1)` is proved
      on-curve here, not assumed.  (Point at infinity is not in
      this affine type; see missing lemma L2 in the .md.)
   2. PIN DERIVED, NOT ASSUMED.  The five lane132_4 prime certs
      (17, 109, 7, 19, 41) are restated verbatim (tables checked
      byte-equal in value against lane132_4_fake.lean by
      lane134_2_consume.py) and `survivors_eq` / `survives_all_iff`
      are reproved here, so the conditional pin theorem below
      consumes an in-file finite certificate.  lane132_1's
      `pin_owed` field is gone.
   3. COSET STEP DECOMPOSED.  lane132_1's bundled `coset_rep_owed`
      is split into the exact atomic identifications that imply
      it: delta_point_compat, beta_rep (only c in {0,d0} needed),
      deltaJac_inj_mod_double (J(Q)/2J(Q) -> Selmer injectivity),
      rep_zero / rep_d0 / d0_class.  `point_mem_two_cosets_c19`
      is proved from those atoms + the derived pin.
   4. BRIDGE BINDING.  `RawSol` is restated verbatim from
      h2_spectral_bridge_full.lean:3020-3029 and the t=19 slice of
      `BridgeInputs.curve_B` (ibid. 3137-3139, y % 12 = 8,
      82/10 <= Real.log y, t in {7,13,19}) is targeted:
      `no_rawSol_t19_of_binding` proves the y > 4096 part of that
      slice from three named owed fields (toPoint, toPoint_y,
      large_y_excluded).  Real.log is deliberately not imported:
      y > 4096 -> 82/10 <= Real.log y is the already-checked
      `log_ge_of_gt_4096` (ibid. 3273), and y <= 4096 is already
      killed by `curve_B_small_of_rawSol` (ibid. 3317); the
      translation is coordinator glue, listed as L11 in the .md.

   WHAT IS STILL OWED (every field `_owed`, nothing discharged):
   beta_local / point_local_mem_mu / delta_local_compat per prime,
   GRH kernel identification (delta_class at C19; delta_paid is
   t9 only), the coset atoms above, RawSol->C19Point construction,
   and the executed large-y exclusion in the two pinned cosets.
   The pin alone does NOT exclude large y, does NOT give Coleman
   annihilation, and does NOT give Stoll cond2 (lane132_1
   counterexamples stand).  closes=0, delta_paid=t9 only,
   span 5/6, Coleman promotions=0, BridgeInputs=5 unchanged,
   GRH/delta conditional throughout.  No placeholder proof terms.
   Axiom check: the `#print axioms` lines at the end; expected
   "does not depend on any axioms" for every listed theorem
   (core only, decide/decide+kernel). -/

namespace Lane134Consume

/-! ## 1. The concrete curve C19 -/

/-- geom n y = 1 + y + ... + y^n. -/
def geom : Nat -> Rat -> Rat
  | 0, _ => 1
  | n + 1, y => 1 + y * geom n y

/-- f19(y) = 1 + 4y + 4y^2 + ... + 4y^37. -/
def f19 (y : Rat) : Rat := 1 + 4 * y * geom 36 y

-- lane135_3 fix: `decide` on Rat equality does not reduce in core.
theorem f19_zero : f19 0 = 1 := by unfold f19; simp [Rat.add_zero]

/-- Affine rational points of C19 : w^2 = f19(y). -/
structure C19Point where
  y : Rat
  w : Rat
  hw : w * w = f19 y

/-- D0 = (0, 1), on-curve by `f19_zero`.  Its coord identification
    (d0Coords = [1,0,1,0,0,0], mask 5) is owed: L7 in the .md. -/
def d0Point : C19Point where
  y := 0
  w := 1
  hw := by simp [f19_zero]

theorem d0Point_y : d0Point.y = 0 := rfl

/-! ## 2. Finite certificate (lane132_4 tables, verbatim values) -/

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

/-- d0Coords = [1,0,1,0,0,0], mask 5. -/
def d0Coord : Coord6 := ⟨true, false, true, false, false, false⟩

theorem mask_zero : maskOf zeroCoord = 0 := by decide
theorem mask_d0 : maskOf d0Coord = 5 := by decide

structure PrimeCert where
  p : Nat
  degs : List Nat
  lamCols : List Nat
  mu : List Nat
  deriving DecidableEq, Repr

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

def certs : List PrimeCert := [cert17, cert109, cert7, cert19, cert41]

theorem cert_primes : certs.map PrimeCert.p = [17, 109, 7, 19, 41] := by
  decide

def survAfter (cs : List PrimeCert) : List Nat :=
  (List.range 64).filter (fun c => cs.all (fun cert => survivesB cert c))

/-- THE CERTIFICATE: 5-prime survivors are exactly {0, d0} masks.
    In particular p=7 alone kills the missing coset (b4 != b5),
    32/32; the other four primes pin the known coset to {0,5}. -/
theorem survivors_eq : survAfter certs = [0, 5] := by
  decide +kernel

theorem survives_all_iff (c : Coord6) :
    (∀ cert ∈ certs, survivesB cert (maskOf c) = true)
      ↔ c = zeroCoord ∨ c = d0Coord := by
  cases c with
  | mk b0 b1 b2 b3 b4 b5 =>
      cases b0 <;> cases b1 <;> cases b2 <;> cases b3 <;> cases b4
        <;> cases b5 <;> decide

/-! ## 3. Pin for actual C19 points (conditional on owed fields)

    Point is now the concrete `C19Point`.  Dropped vs lane132_4's
    SieveHypotheses: `usable_owed` and `d0_coord_owed` were unused
    in the pin implication; usable is a prerequisite for proving
    beta_local / point_local_mem_mu (L1-L3), d0_coord moves to the
    coset layer (L7).  Dropping unused hypotheses strengthens the
    conditional theorem; nothing is hidden. -/

structure SieveHypothesesC19 where
  SelmerClass : Type
  coordOf : C19Point -> Coord6
  delta : C19Point -> SelmerClass
  beta : Coord6 -> SelmerClass
  localOfSelmer : PrimeCert -> SelmerClass -> Nat
  localOfPoint : PrimeCert -> C19Point -> Nat
  /-- L1: Lambda_p table = localisation of exported beta_j. -/
  beta_local_owed :
    ∀ cert ∈ certs, ∀ c : Coord6,
      localOfSelmer cert (beta c) = lamMask cert.lamCols (maskOf c)
  /-- L2: mu_p completeness for C19(Q_p), incl. infinity disk
      (affine type here; infinity point handled inside L2). -/
  point_local_mem_mu_owed :
    ∀ cert ∈ certs, ∀ P : C19Point, localOfPoint cert P ∈ cert.mu
  /-- L3: localisation of delta(P) is the point's local image. -/
  delta_local_compat_owed :
    ∀ cert ∈ certs, ∀ P : C19Point,
      localOfSelmer cert (delta P) = localOfPoint cert P
  /-- L4: GRH kernel identification, delta_total = 0 at C19
      (delta_class owed; paid at t9 only).  No slack version
      licenses this: lane132_1 delta_slack_counterexample. -/
  grh_kernel_identification_owed :
    ∀ P : C19Point, ∃ c : Coord6, delta P = beta c ∧ coordOf P = c

/-- Conditional pin, derived from the in-file certificate. -/
theorem c19_coord_zero_or_d0 (H : SieveHypothesesC19) (P : C19Point) :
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

/-- delta(P) = beta(coordOf P), extracted from L4. -/
theorem delta_eq_beta_coord (H : SieveHypothesesC19) (P : C19Point) :
    H.delta P = H.beta (H.coordOf P) := by
  refine Exists.elim (H.grh_kernel_identification_owed P) ?_
  intro c hc
  rw [hc.1, hc.2]

/-! ## 4. Coset consumption, decomposed into atomic identifications -/

structure CosetBinding (H : SieveHypothesesC19) where
  Jac : Type
  add : Jac -> Jac -> Jac
  zero : Jac
  double : Jac -> Jac
  classOf : C19Point -> Jac
  repOf : Coord6 -> Jac
  deltaJac : Jac -> H.SelmerClass
  /-- L5: delta on points factors through J(Q): delta(P) =
      deltaJac([P - inf]). -/
  delta_point_compat_owed :
    ∀ P : C19Point, H.delta P = deltaJac (classOf P)
  /-- L6: beta(c) = deltaJac(repOf c), only c in {0, d0} needed.
      (Full beta homomorphism on F2^6 is NOT needed here; it is
      needed for known-span/saturation work, not for the pin.) -/
  beta_rep_owed :
    ∀ c : Coord6, c = zeroCoord ∨ c = d0Coord ->
      H.beta c = deltaJac (repOf c)
  /-- L7a: repOf zeroCoord = 0 in J(Q). -/
  rep_zero_owed : repOf zeroCoord = zero
  /-- L7b: repOf d0Coord = [d0Point - inf]; includes the
      d0_coord identification coordOf d0Point = d0Coord route. -/
  rep_d0_owed : repOf d0Coord = classOf d0Point
  /-- L8: J(Q)/2J(Q) -> Selmer injectivity, in the exact form
      consumed: equal deltaJac images differ by a double.
      Route owed: Kummer sequence + J(Q)[2] = 0. -/
  deltaJac_inj_mod_double_owed :
    ∀ a b : Jac, deltaJac a = deltaJac b ->
      ∃ Q : Jac, a = add b (double Q)

/-- Sieve-shaped consumption for C19: [P-inf] lies in
    {0, [d0Point-inf]} + 2J(Q).  No sixth generator, no saturation
    of Gamma_known, no Coleman/cond2 claim (both invalid from the
    pin alone, lane132_1). -/
theorem point_mem_two_cosets_c19 (H : SieveHypothesesC19)
    (B : CosetBinding H) (P : C19Point) :
    (∃ Q : B.Jac, B.classOf P = B.add B.zero (B.double Q))
      ∨ (∃ Q : B.Jac,
          B.classOf P = B.add (B.classOf d0Point) (B.double Q)) := by
  have hdelta : B.deltaJac (B.classOf P)
      = B.deltaJac (B.repOf (H.coordOf P)) := by
    rw [← B.delta_point_compat_owed P, delta_eq_beta_coord H P]
    exact B.beta_rep_owed (H.coordOf P) (c19_coord_zero_or_d0 H P)
  refine Exists.elim
    (B.deltaJac_inj_mod_double_owed _ _ hdelta) ?_
  intro Q hQ
  refine Or.elim (c19_coord_zero_or_d0 H P) ?_ ?_
  · intro h0
    refine Or.inl ⟨Q, ?_⟩
    rw [hQ, h0, B.rep_zero_owed]
  · intro h5
    refine Or.inr ⟨Q, ?_⟩
    rw [hQ, h5, B.rep_d0_owed]

/-! ## 5. Binding to BridgeInputs.curve_B, t=19 slice

    RawSol verbatim from h2_spectral_bridge_full.lean:3020-3029
    (Nat fields; heq multiplied form).  Target slice of
    BridgeInputs.curve_B (ibid. 3137-3139): y % 12 = 8,
    82/10 <= Real.log y, t = 19.  Here y > 4096 replaces the log
    bound (L11 glue: log_ge_of_gt_4096 + curve_B_small_of_rawSol
    already checked in the bridge file). -/

structure RawSol where
  x : Nat
  y : Nat
  t : Nat
  hx : 2 ≤ x
  hy : 2 ≤ y
  ht : 3 ≤ t
  -- lane135_3 fix: `Even` is Mathlib, not core; this is its definition.
  hy_even : ∃ r : Nat, y = r + r
  heq : (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1

structure CurveBBinding (H : SieveHypothesesC19) where
  /-- L9: Branch-B t=19 solution gives a C19 rational point.
      Route owed: the descent normalisation producing
      w^2 = f19(y) from RawSol.heq at t=19 (export provenance). -/
  toPoint_owed :
    ∀ s : RawSol, s.t = 19 -> s.y % 12 = 8 -> C19Point
  /-- L10: the point's y-coordinate is the solution's y. -/
  toPoint_y_owed :
    ∀ s : RawSol, ∀ ht : s.t = 19, ∀ h8 : s.y % 12 = 8,
      (toPoint_owed s ht h8).y = s.y
  /-- L12: executed exclusion: pinned-coord points have y <= 4096.
      This is the real remaining computation (Mordell-Weil sieve /
      Coleman fusion on the two cosets, or rational-point
      determination); the pin alone does not imply it. -/
  large_y_excluded_owed :
    ∀ P : C19Point,
      H.coordOf P = zeroCoord ∨ H.coordOf P = d0Coord ->
      ∀ n : Nat, P.y = n -> n ≤ 4096

/-- The t=19, y > 4096 slice of curve_B, conditional on L1-L4,
    L9, L10, L12 (coset atoms L5-L8 are one route to L12, not
    needed if L12 is proved directly).  Discharges no
    BridgeInputs field as it stands. -/
theorem no_rawSol_t19_of_binding (H : SieveHypothesesC19)
    (C : CurveBBinding H) (s : RawSol)
    (ht : s.t = 19) (h8 : s.y % 12 = 8) (hy : 4096 < s.y) :
    False := by
  have hle : s.y ≤ 4096 :=
    C.large_y_excluded_owed (C.toPoint_owed s ht h8)
      (c19_coord_zero_or_d0 H (C.toPoint_owed s ht h8)) s.y
      (C.toPoint_y_owed s ht h8)
  omega

/-! ## 6. L9/L10 DISCHARGED (lane136_1): RawSol t=19 gives a C19 point

    Elementary algebra, no labels: f19(y) = 4*geom37(y) - 3 and
    RawSol.heq at t=19 gives (y-1)(x^2+x+1) = y^38-1 =
    (y-1)*geom37(y); y >= 2 cancels, so x^2+x+1 = geom37(y) and
    (2x+1)^2 = 4(x^2+x+1)-3 = f19(y).  Point is (y, 2x+1);
    y % 12 = 8 is NOT needed for the construction (it only selects
    the curve_B slice).  Remaining owed: L1-L8, L12 (10 fields);
    L11 glue unchanged.  closes=0, delta_paid=t9 only, span 5/6. -/

/-- Nat version of `geom`. -/
def geomNat : Nat -> Nat -> Nat
  | 0, _ => 1
  | n + 1, y => 1 + y * geomNat n y

theorem geom_cast (n y : Nat) : geom n (y : Rat) = (geomNat n y : Rat) := by
  induction n with
  | zero => rfl
  | succ n ih => simp [geom, geomNat, ih]

/-- y^(n+1) = (y-1) * geomNat n y + 1 for y >= 1 (additive form,
    avoiding Nat subtraction in the induction step). -/
theorem geomNat_factor (y : Nat) (hy : 1 ≤ y) (n : Nat) :
    y ^ (n + 1) = (y - 1) * geomNat n y + 1 := by
  induction n with
  | zero => show y ^ 1 = (y - 1) * 1 + 1; rw [Nat.pow_one]; omega
  | succ n ih =>
      have hcomm : (y - 1) * (y * geomNat n y)
          = ((y - 1) * geomNat n y) * y := by
        rw [Nat.mul_left_comm, Nat.mul_comm]
      show y ^ (n + 1 + 1) = (y - 1) * geomNat (n + 1) y + 1
      rw [Nat.pow_succ, ih]
      simp only [geomNat, Nat.mul_add, Nat.add_mul, Nat.mul_one, Nat.one_mul]
      rw [hcomm]
      omega

/-- From RawSol at t=19: x^2+x+1 = geom37(y).  Cancellation uses
    y >= 2 (at y=1 the equation is 0=0 and gives nothing). -/
theorem rawSol_geom37 (s : RawSol) (ht : s.t = 19) :
    s.x ^ 2 + s.x + 1 = geomNat 37 s.y := by
  have hy := s.hy
  have hfact : s.y ^ 38 = (s.y - 1) * geomNat 37 s.y + 1 :=
    geomNat_factor s.y (by omega) 37
  have heq := s.heq
  rw [ht] at heq
  have h38 : 2 * 19 = 38 := rfl
  rw [h38] at heq
  have hmul : (s.y - 1) * (s.x ^ 2 + s.x + 1)
      = (s.y - 1) * geomNat 37 s.y := by omega
  exact Nat.mul_left_cancel (by omega) hmul

/-- L9 discharged: the C19 point of a t=19 RawSol is (y, 2x+1). -/
def rawSolToPoint (s : RawSol) (ht : s.t = 19) : C19Point where
  y := s.y
  w := 2 * s.x + 1
  hw := by
    have hxg := rawSol_geom37 s ht
    have hnat : (2 * s.x + 1) * (2 * s.x + 1)
        = 1 + 4 * s.y * geomNat 36 s.y := by
      have h37 : geomNat 37 s.y = 1 + s.y * geomNat 36 s.y := rfl
      have hxx : (2 * s.x) * (2 * s.x) = 4 * (s.x * s.x) := by
        rw [Nat.mul_mul_mul_comm]
      have hpow : s.x ^ 2 = s.x * s.x := by
        rw [Nat.pow_succ, Nat.pow_one]
      rw [Nat.mul_assoc 4 s.y (geomNat 36 s.y)]
      simp only [Nat.add_mul, Nat.mul_add, Nat.mul_one, Nat.one_mul, hxx]
      omega
    have hcast : ((2 * s.x + 1 : Nat) : Rat) * ((2 * s.x + 1 : Nat) : Rat)
        = f19 (s.y : Rat) := by
      have hf : f19 (s.y : Rat)
          = ((1 + 4 * s.y * geomNat 36 s.y : Nat) : Rat) := by
        simp [f19, geom_cast 36 s.y]
      have h2 : (((2 * s.x + 1) * (2 * s.x + 1) : Nat) : Rat)
          = f19 (s.y : Rat) := by rw [hnat]; exact hf.symm
      simpa using h2
    simpa using hcast

/-- L10 discharged: the point's y-coordinate is the solution's y. -/
theorem rawSolToPoint_y (s : RawSol) (ht : s.t = 19) :
    (rawSolToPoint s ht).y = s.y := rfl

theorem rawSolToPoint_w (s : RawSol) (ht : s.t = 19) :
    (rawSolToPoint s ht).w = 2 * s.x + 1 := rfl

/-- Coset consumption applied to an actual RawSol point. -/
theorem rawSol_mem_two_cosets (H : SieveHypothesesC19)
    (B : CosetBinding H) (s : RawSol) (ht : s.t = 19) :
    (∃ Q : B.Jac, B.classOf (rawSolToPoint s ht)
        = B.add B.zero (B.double Q))
      ∨ (∃ Q : B.Jac, B.classOf (rawSolToPoint s ht)
          = B.add (B.classOf d0Point) (B.double Q)) :=
  point_mem_two_cosets_c19 H B (rawSolToPoint s ht)

/-- Only L12 remains on the bridge side (L9/L10 discharged above;
    CurveBBinding.toPoint_owed/toPoint_y_owed are superseded). -/
structure LargeYBinding (H : SieveHypothesesC19) where
  large_y_excluded_owed :
    ∀ P : C19Point,
      H.coordOf P = zeroCoord ∨ H.coordOf P = d0Coord ->
      ∀ n : Nat, P.y = n -> n ≤ 4096

/-- t=19, y > 4096 slice, conditional on L1-L4 + L12 only.
    No y % 12 = 8 hypothesis needed. -/
theorem no_rawSol_t19_of_largeY (H : SieveHypothesesC19)
    (L : LargeYBinding H) (s : RawSol)
    (ht : s.t = 19) (hy : 4096 < s.y) : False := by
  have hle : s.y ≤ 4096 :=
    L.large_y_excluded_owed (rawSolToPoint s ht)
      (c19_coord_zero_or_d0 H (rawSolToPoint s ht)) s.y
      (rawSolToPoint_y s ht)
  omega


/-! ## 7. L3/L5/L7a/L7b DISCHARGED as normalisations (lane137_2,
    UNCHECKED)

    The three auxiliary maps in sections 3-4 are not independent
    data for consumption:
    - point-delta is DEFINED as deltaJac (classOf P), making L5
      (delta_point_compat) `rfl`;
    - localOfPoint is DEFINED as localOfSelmer cert (delta P),
      making L3 (delta_local_compat) `rfl`;
    - repOf is DEFINED as repCanon (0 at zeroCoord, [d0Point-inf]
      at d0Coord), making L7a/L7b definitional.
    The content those fields carried moves into the restated
    L2/L4/L6 below; `normalizedOfOld` and `NormalizedBinding.to*`
    prove the two assumption packages equivalent, so nothing is
    hidden and nothing is strengthened.  This is bookkeeping, not
    new mathematics: L1 (beta_local), L2 (mu completeness), L4
    (GRH/delta_class), L6 (beta at the two reps), L8 (Kummer
    injectivity) and L12 (large-y exclusion) remain genuinely
    owed -- 6 fields, down from 10.  beta is NOT normalised away:
    it is primary exported data and L1 quantifies over all 64
    coords, while L6 only pins c in {0, d0}. -/

theorem zeroCoord_ne_d0Coord : zeroCoord ≠ d0Coord := by
  intro h
  have hb : Coord6.b0 zeroCoord = Coord6.b0 d0Coord :=
    congrArg Coord6.b0 h
  cases hb

/-- Canonical representative choice: d0Class at d0Coord, zero
    elsewhere (only the values at zeroCoord/d0Coord are consumed). -/
def repCanon {Jac : Type} (zero d0Class : Jac) (c : Coord6) : Jac :=
  if c = d0Coord then d0Class else zero

/-- L7a, definitional under repCanon. -/
theorem repCanon_zero {Jac : Type} (zero d0Class : Jac) :
    repCanon zero d0Class zeroCoord = zero := by
  unfold repCanon
  rw [if_neg zeroCoord_ne_d0Coord]

/-- L7b, definitional under repCanon. -/
theorem repCanon_d0 {Jac : Type} (zero d0Class : Jac) :
    repCanon zero d0Class d0Coord = d0Class := by
  unfold repCanon
  rw [if_pos rfl]

/-- The normalised assumption package: 6 owed fields
    (L1, L2, L4, L6, L8, L12).  No delta, localOfPoint or repOf
    fields: those are the definitions above. -/
structure NormalizedBinding where
  SelmerClass : Type
  coordOf : C19Point -> Coord6
  beta : Coord6 -> SelmerClass
  localOfSelmer : PrimeCert -> SelmerClass -> Nat
  Jac : Type
  add : Jac -> Jac -> Jac
  zero : Jac
  double : Jac -> Jac
  classOf : C19Point -> Jac
  deltaJac : Jac -> SelmerClass
  /-- L1: Lambda_p table = localisation of exported beta_j. -/
  beta_local_owed :
    ∀ cert ∈ certs, ∀ c : Coord6,
      localOfSelmer cert (beta c) = lamMask cert.lamCols (maskOf c)
  /-- L2 restated (L3+L5 definitional): local image of
      deltaJac [P-inf] lies in mu_p. -/
  point_local_mem_mu_owed :
    ∀ cert ∈ certs, ∀ P : C19Point,
      localOfSelmer cert (deltaJac (classOf P)) ∈ cert.mu
  /-- L4 restated (L5 definitional): GRH kernel identification. -/
  grh_kernel_identification_owed :
    ∀ P : C19Point, ∃ c : Coord6,
      deltaJac (classOf P) = beta c ∧ coordOf P = c
  /-- L6 restated (L7a/L7b definitional): beta at the two reps. -/
  beta_rep_owed :
    ∀ c : Coord6, c = zeroCoord ∨ c = d0Coord ->
      beta c = deltaJac (repCanon zero (classOf d0Point) c)
  /-- L8: J(Q)/2J(Q) -> Selmer injectivity, consumed form. -/
  deltaJac_inj_mod_double_owed :
    ∀ a b : Jac, deltaJac a = deltaJac b ->
      ∃ Q : Jac, a = add b (double Q)
  /-- L12: executed large-y exclusion in the pinned cosets. -/
  large_y_excluded_owed :
    ∀ P : C19Point,
      coordOf P = zeroCoord ∨ coordOf P = d0Coord ->
      ∀ n : Nat, P.y = n -> n ≤ 4096

/-- Normalised -> old sieve package.  L3 is `rfl` by the
    definitions of delta and localOfPoint. -/
def NormalizedBinding.toSieve (N : NormalizedBinding) :
    SieveHypothesesC19 where
  SelmerClass := N.SelmerClass
  coordOf := N.coordOf
  delta := fun P => N.deltaJac (N.classOf P)
  beta := N.beta
  localOfSelmer := N.localOfSelmer
  localOfPoint :=
    fun cert P => N.localOfSelmer cert (N.deltaJac (N.classOf P))
  beta_local_owed := N.beta_local_owed
  point_local_mem_mu_owed := N.point_local_mem_mu_owed
  delta_local_compat_owed := fun cert _ P => rfl
  grh_kernel_identification_owed :=
    N.grh_kernel_identification_owed

/-- Normalised -> old coset package.  L5 is `rfl`, L7a/L7b are
    repCanon_zero/repCanon_d0. -/
def NormalizedBinding.toCoset (N : NormalizedBinding) :
    CosetBinding N.toSieve where
  Jac := N.Jac
  add := N.add
  zero := N.zero
  double := N.double
  classOf := N.classOf
  repOf := repCanon N.zero (N.classOf d0Point)
  deltaJac := N.deltaJac
  delta_point_compat_owed := fun P => rfl
  beta_rep_owed := N.beta_rep_owed
  rep_zero_owed := repCanon_zero N.zero (N.classOf d0Point)
  rep_d0_owed := repCanon_d0 N.zero (N.classOf d0Point)
  deltaJac_inj_mod_double_owed := N.deltaJac_inj_mod_double_owed

/-- Normalised -> old large-y package (L12 verbatim). -/
def NormalizedBinding.toLargeY (N : NormalizedBinding) :
    LargeYBinding N.toSieve where
  large_y_excluded_owed := N.large_y_excluded_owed

/-- Old -> normalised: the restated L2/L4/L6 follow from
    L2+L3+L5, L4+L5, L6+L7a/L7b respectively.  Together with
    toSieve/toCoset/toLargeY this shows the 6-field package is
    equivalent to the 10-field package, not stronger. -/
def normalizedOfOld (H : SieveHypothesesC19) (B : CosetBinding H)
    (L : LargeYBinding H) : NormalizedBinding where
  SelmerClass := H.SelmerClass
  coordOf := H.coordOf
  beta := H.beta
  localOfSelmer := H.localOfSelmer
  Jac := B.Jac
  add := B.add
  zero := B.zero
  double := B.double
  classOf := B.classOf
  deltaJac := B.deltaJac
  beta_local_owed := H.beta_local_owed
  point_local_mem_mu_owed := by
    intro cert hcert P
    have h := H.point_local_mem_mu_owed cert hcert P
    rw [← H.delta_local_compat_owed cert hcert P,
      B.delta_point_compat_owed P] at h
    exact h
  grh_kernel_identification_owed := by
    intro P
    refine Exists.elim (H.grh_kernel_identification_owed P) ?_
    intro c hc
    exact ⟨c, by rw [← B.delta_point_compat_owed P]; exact hc.1,
      hc.2⟩
  beta_rep_owed := by
    intro c hc
    rw [B.beta_rep_owed c hc]
    refine Or.elim hc ?_ ?_
    · intro h0
      rw [h0, B.rep_zero_owed, repCanon_zero]
    · intro h5
      rw [h5, B.rep_d0_owed, repCanon_d0]
  deltaJac_inj_mod_double_owed := B.deltaJac_inj_mod_double_owed
  large_y_excluded_owed := L.large_y_excluded_owed

/-- Coset consumption from the 6-field package alone. -/
theorem point_mem_two_cosets_normalized (N : NormalizedBinding)
    (P : C19Point) :
    (∃ Q : N.Jac, N.classOf P = N.add N.zero (N.double Q))
      ∨ (∃ Q : N.Jac,
          N.classOf P = N.add (N.classOf d0Point) (N.double Q)) :=
  point_mem_two_cosets_c19 N.toSieve N.toCoset P

/-- t=19, y > 4096 slice from the 6-field package alone
    (in fact only L1, L2, L4, L12 of it are consumed). -/
theorem no_rawSol_t19_normalized (N : NormalizedBinding)
    (s : RawSol) (ht : s.t = 19) (hy : 4096 < s.y) : False :=
  no_rawSol_t19_of_largeY N.toSieve N.toLargeY s ht hy

end Lane134Consume

#print axioms Lane134Consume.survivors_eq
#print axioms Lane134Consume.c19_coord_zero_or_d0
#print axioms Lane134Consume.point_mem_two_cosets_c19
#print axioms Lane134Consume.no_rawSol_t19_of_binding
#print axioms Lane134Consume.geomNat_factor
#print axioms Lane134Consume.rawSol_geom37
#print axioms Lane134Consume.rawSolToPoint_y
#print axioms Lane134Consume.rawSol_mem_two_cosets
#print axioms Lane134Consume.no_rawSol_t19_of_largeY
#print axioms Lane134Consume.repCanon_zero
#print axioms Lane134Consume.repCanon_d0
#print axioms Lane134Consume.point_mem_two_cosets_normalized
#print axioms Lane134Consume.no_rawSol_t19_normalized
