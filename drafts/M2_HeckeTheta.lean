/-
  M2_HeckeTheta.lean

  SKELETON PLUS PROVED ARITHMETIC.  Module M2 of the
  Poitou core for Goormaghtigh R1.H2: Hecke theta series
  and the functional equation of the completed Dedekind
  zeta function Lambda_L(s) for the putative unramified
  elementary 2-extension L / K_t of degree d = 2^(B+1),
  where K_t = Q[z] / (g_{2t}), g_{2t} of degree
  n = 2t - 1, signature (r1, r2) = (1, t - 1).

  Target identity, with Gamma_R(s) = pi^(-s/2) Gamma(s/2)
  and Gamma_C(s) = 2 (2 pi)^(-s) Gamma(s):
    Lambda_L(s) = |D_L|^(s/2) Gamma_R(s)^(r1_L)
                  Gamma_C(s)^(r2_L) zeta_L(s),
    Lambda_L(1 - s) = Lambda_L(s),
  plus order-1 growth of xi_L(s) = s (s - 1) Lambda_L(s)
  feeding M3 Hadamard, and the residue at s = 1 feeding
  the M4 explicit formula constants.

  Proof route priced in theories-h2.md at 2.2-3.0k LOC:
  lattice Poisson summation on L tensor R, theta series
  for each ideal class, unit-group fundamental domain,
  split Mellin integral at u = 1.  The same Poisson
  engine feeds M1 Hilbert reciprocity via Milgram-Hecke.

  Mathlib pin audit (Lean v4.34.1, Mathlib d13f23b7,
  grep-verified in the pinned tree):
  * Exists: NumberField.dedekindZeta as the Re s > 1
    ideal-counting L-series, dedekindZeta_residue with
    positivity and the class-number residue limit,
    mixedEmbedding / canonical embedding, Units.rank
    (Dirichlet), 1-D Poisson summation
    Real.tsum_eq_tsum_fourier and the Gaussian case
    Real.tsum_exp_neg_mul_int_sq, Complex.Gamma.
  * Missing: analytic continuation and functional
    equation of dedekindZeta for general L,
    multi-dimensional lattice Poisson summation on
    R^(r1) x C^(r2), theta series of an ideal lattice,
    unit fundamental domain measure, split Mellin
    continuation.  Those are the discharge fields
    below, each named, none discharged here.

  What is proved here, in core Lean with no imports:
  * Signature arithmetic: n = r1 + 2 r2, and for K_t
    r1 = 1, r2 = t - 1 gives n = 2t - 1.
  * Tower arithmetic: [L : Q] = d * n, r1_L = d,
    r2_L = d * (t - 1), unit rank of L is d * t - 1,
    gamma-factor counts r1_L + r2_L = d * t, and the
    discriminant exponent |D_L| = |D_K|^d recorded as
    exponent arithmetic d * (log |D_K|) shape.
  * Mellin split symmetry: the involution s |-> 1 - s
    on doubled integer coordinates is an involution,
    fixes the centre 1/2 shape, and swaps the two
    half-integrals index sets.
  * Instance table for t in 9, 10, 11, 12, 13, 14, 15,
    16 with B and d = 2^(B+1): degrees of L over Q.
  * Package projections: a filled M2 package yields
    each named conclusion field separately; no field
    is silently promoted to another.

  What is NOT discharged: lattice Poisson summation,
  theta inversion, fundamental domain, Mellin
  continuation, functional equation, growth bound,
  residue identification.  delta_paid = 0, closes = 0,
  GRH / certify labels attach at discharge and travel
  whole.  This file is the first-file skeleton only;
  the parent heavy-slot check decides compilation.

  Credit: Gemini (Google) Neon High theorem guidance.
-/

namespace M2HeckeTheta

/-! ## Signature arithmetic

A number field of degree n and signature (r1, r2)
satisfies n = r1 + 2 r2.  For K_t the signature is
(1, t - 1): one real root z0, t - 1 complex pairs.
The unramified tower L / K_t of degree d multiplies
every signature count by d, since L / K_t is Galois
with group (Z/2)^(B+1) and complex conjugation acts
trivially on the Kummer generators chosen positive
at the real place. -/

structure Signature where
  n : Nat
  r1 : Nat
  r2 : Nat
  hn : n = r1 + 2 * r2

/-- Signature of K_t for t at least 2. -/
def sigK (t : Nat) (ht : 2 ≤ t) : Signature where
  n := 2 * t - 1
  r1 := 1
  r2 := t - 1
  hn := by omega

theorem sigK_n (t : Nat) (ht : 2 ≤ t) :
    (sigK t ht).n = 2 * t - 1 := rfl

theorem sigK_r1 (t : Nat) (ht : 2 ≤ t) :
    (sigK t ht).r1 = 1 := rfl

theorem sigK_r2 (t : Nat) (ht : 2 ≤ t) :
    (sigK t ht).r2 = t - 1 := rfl

/-- Unit rank r1 + r2 - 1 of K_t equals t - 1. -/
theorem sigK_unitRank (t : Nat) (ht : 2 ≤ t) :
    (sigK t ht).r1 + (sigK t ht).r2 - 1 = t - 1 := by
  show 1 + (t - 1) - 1 = t - 1
  omega

/-- Signature of the degree-d unramified tower L. -/
def sigTower (d : Nat) (s : Signature) : Signature where
  n := d * s.n
  r1 := d * s.r1
  r2 := d * s.r2
  hn := by
    have h1 : d * (2 * s.r2) = 2 * (d * s.r2) := by
      rw [← Nat.mul_assoc, ← Nat.mul_assoc, Nat.mul_comm d 2]
    calc d * s.n = d * (s.r1 + 2 * s.r2) := by rw [s.hn]
      _ = d * s.r1 + d * (2 * s.r2) := Nat.mul_add d s.r1 (2 * s.r2)
      _ = d * s.r1 + 2 * (d * s.r2) := by rw [h1]

theorem sigTower_n (d : Nat) (s : Signature) :
    (sigTower d s).n = d * s.n := rfl

theorem sigTower_r1 (d : Nat) (s : Signature) :
    (sigTower d s).r1 = d * s.r1 := rfl

theorem sigTower_r2 (d : Nat) (s : Signature) :
    (sigTower d s).r2 = d * s.r2 := rfl

/-- For K_t tower: r1_L = d and r2_L = d * (t - 1). -/
theorem tower_counts (t d : Nat) (ht : 2 ≤ t) :
    (sigTower d (sigK t ht)).r1 = d
      ∧ (sigTower d (sigK t ht)).r2 = d * (t - 1)
      ∧ (sigTower d (sigK t ht)).n = d * (2 * t - 1) := by
  refine ⟨?_, rfl, rfl⟩
  show d * 1 = d
  exact Nat.mul_one d

/-- Gamma-factor count r1_L + r2_L = d * t: the number
of archimedean factors in Lambda_L before splitting
Gamma_C = Gamma_R(s) Gamma_R(s + 1). -/
theorem gamma_count (t d : Nat) (ht : 2 ≤ t) :
    (sigTower d (sigK t ht)).r1
      + (sigTower d (sigK t ht)).r2 = d * t := by
  show d * 1 + d * (t - 1) = d * t
  have ht1 : t = (t - 1) + 1 := by omega
  calc d * 1 + d * (t - 1) = d * (t - 1) + d * 1 := Nat.add_comm _ _
    _ = d * ((t - 1) + 1) := (Nat.mul_add d (t - 1) 1).symm
    _ = d * t := by rw [← ht1]

/-- Unit rank of L is d * t - 1, provided d at least 1.
This is the dimension of the fundamental domain
F_L in the split Mellin integral; it is why a
specialised M2 for L saves nothing over general L. -/
theorem tower_unitRank (t d : Nat) (ht : 2 ≤ t)
    (hd : 1 ≤ d) :
    (sigTower d (sigK t ht)).r1
      + (sigTower d (sigK t ht)).r2 - 1 = d * t - 1 := by
  have h := gamma_count t d ht
  omega

/-! ## Discriminant exponent arithmetic

Unramified L / K gives |D_L| = |D_K|^d, so
log |D_L| = d * log |D_K| and the normalised
quantity (1/d) log |D_L| in the BDDF ceiling is
exactly log |D_K|.  Only the exponent arithmetic is
proved here; conductor-discriminant multiplicativity
itself is a discharge field in the package below. -/

theorem disc_exponent (d logDK : Nat) :
    d * logDK = logDK * d := Nat.mul_comm d logDK

theorem disc_normalised (d logDK : Nat) (hd : 0 < d) :
    d * logDK / d = logDK := by
  rw [Nat.mul_comm d logDK]
  exact Nat.mul_div_cancel logDK hd

/-! ## Mellin split symmetry

Write s in doubled coordinates: u = 2 s as an integer
lattice point of the critical strip bookkeeping.
The functional-equation involution s |-> 1 - s is
u |-> 2 - u.  It is an involution, fixes u = 1
(the centre s = 1/2), and swaps u = 0 with u = 2
(the poles s = 0 and s = 1 of xi_L).  The split
Mellin integral at height 1 pairs the u and 2 - u
halves; this is the index arithmetic of that pairing. -/

def feInvolution (u : Int) : Int := 2 - u

theorem feInvolution_involutive (u : Int) :
    feInvolution (feInvolution u) = u := by
  unfold feInvolution
  omega

theorem feInvolution_centre :
    feInvolution 1 = 1 := rfl

theorem feInvolution_poles :
    feInvolution 0 = 2 ∧ feInvolution 2 = 0 := ⟨rfl, rfl⟩

/-- Theta inversion exponent shape: theta_a(u) at
height u pairs with theta_{a*}(1/u) at reciprocal
height, covolume factor u^(-n_L/2).  In doubled
exponents the pairing is e |-> -e, an involution
fixing only e = 0. -/
def thetaExponentFlip (e : Int) : Int := -e

theorem thetaExponentFlip_involutive (e : Int) :
    thetaExponentFlip (thetaExponentFlip e) = e := by
  unfold thetaExponentFlip
  omega

theorem thetaExponentFlip_fixed (e : Int)
    (h : thetaExponentFlip e = e) : e = 0 := by
  unfold thetaExponentFlip at h
  omega

/-! ## Instance table: BDDF fields t = 9 .. 16

B is the honest slack (t - 3) - kerDimUpper and
d = 2^(B+1) is the degree of L over K_t.  The last
column is [L : Q] = d * (2t - 1), the dimension of
the Minkowski lattice in M2.  Values are proved by
decide; B itself is imported data, not derived. -/

structure InstanceRow where
  t : Nat
  B : Nat
  d : Nat
  degL : Nat
  hd : d = 2 ^ (B + 1)
  hdeg : degL = d * (2 * t - 1)

def row_t9 : InstanceRow :=
  ⟨9, 2, 8, 136, by decide, by decide⟩

def row_t10 : InstanceRow :=
  ⟨10, 5, 64, 1216, by decide, by decide⟩

def row_t11 : InstanceRow :=
  ⟨11, 4, 32, 672, by decide, by decide⟩

def row_t12 : InstanceRow :=
  ⟨12, 2, 8, 184, by decide, by decide⟩

def row_t13 : InstanceRow :=
  ⟨13, 8, 512, 12800, by decide, by decide⟩

def row_t14 : InstanceRow :=
  ⟨14, 5, 64, 1728, by decide, by decide⟩

def row_t15 : InstanceRow :=
  ⟨15, 7, 256, 7424, by decide, by decide⟩

def row_t16 : InstanceRow :=
  ⟨16, 8, 512, 15872, by decide, by decide⟩

/-- R6 fields, for scale comparison only: the same
M2 engine under the explicit GRH hypothesis. -/
def row_t17 : InstanceRow :=
  ⟨17, 7, 256, 8448, by decide, by decide⟩

def row_t18 : InstanceRow :=
  ⟨18, 4, 32, 1120, by decide, by decide⟩

def row_t19 : InstanceRow :=
  ⟨19, 9, 1024, 37888, by decide, by decide⟩

theorem instance_degrees :
    row_t9.degL = 136 ∧ row_t12.degL = 184
      ∧ row_t13.degL = 12800 ∧ row_t16.degL = 15872
      ∧ row_t17.degL = 8448 ∧ row_t18.degL = 1120
      ∧ row_t19.degL = 37888 := by decide

/-! ## Discharge package

Each field is a named Prop obligation.  Filling the
package is the 2.2-3.0k LOC M2 work; this skeleton
only fixes the interfaces and their dependency order:

  lattice Poisson summation on L tensor R
    -> theta inversion for ideal lattices
      -> split Mellin continuation of Lambda_L
        -> functional equation Lambda_L(1-s)=Lambda_L(s)
        -> order-1 growth of xi_L (feeds M3)
        -> residue at s = 1 (feeds M4 constants)

The unit fundamental domain is a parallel input to
the Mellin split.  Conductor-discriminant
multiplicativity |D_L| = |D_K|^d is shared with M1.
No field implies another inside this file: the
projections below return fields separately so a
partial discharge can never be quoted as the whole. -/

structure M2Package
    (LatticePoisson ThetaInversion UnitDomain
     SplitMellin FunctionalEquation GrowthOrder1
     ResidueAtOne DiscMultiplicative : Prop) where
  /-- Sub-debt: Poisson summation for Schwartz
      functions on R^(r1_L) x C^(r2_L) over the
      Minkowski lattice of an ideal of L.  Mathlib
      has only the 1-D real case. -/
  lattice_poisson : LatticePoisson
  /-- Sub-debt: theta_a(u) inversion pairing an
      ideal a with its trace dual a* = a^(-1) d^(-1),
      covolume 2^(-r2_L) N(a) sqrt(|D_L|). -/
  theta_inversion : ThetaInversion
  /-- Sub-debt: compact fundamental domain for
      log |O_L^x| in the hyperplane sum d_v y_v = 0,
      volume the regulator R_L. -/
  unit_domain : UnitDomain
  /-- Sub-debt: split Mellin integral at u = 1 giving
      meromorphic continuation of Lambda_L with poles
      only at s = 0 and s = 1. -/
  split_mellin : SplitMellin
  /-- Sub-debt: Lambda_L(1 - s) = Lambda_L(s) from
      the split integral and a |-> a* symmetry. -/
  functional_equation : FunctionalEquation
  /-- Sub-debt: log |xi_L(s)| at most C |s| log |s|
      on large circles, xi_L = s (s - 1) Lambda_L.
      This is the exact input M3 Hadamard consumes. -/
  growth_order1 : GrowthOrder1
  /-- Sub-debt: residue of zeta_L at s = 1 identified
      with the class-number formula constant, matching
      Mathlib dedekindZeta_residue normalisation.
      Normalisation gate: check at Q and Q(sqrt 5)
      before any general-L use. -/
  residue_at_one : ResidueAtOne
  /-- Sub-debt: |D_L| = |D_K|^d for unramified L / K,
      shared with M1; exponent arithmetic above. -/
  disc_multiplicative : DiscMultiplicative

/-- Projection: functional equation field alone. -/
theorem package_functional_equation
    {P1 P2 P3 P4 P5 P6 P7 P8 : Prop}
    (pkg : M2Package P1 P2 P3 P4 P5 P6 P7 P8) : P5 :=
  pkg.functional_equation

/-- Projection: growth field alone, the M3 input. -/
theorem package_growth
    {P1 P2 P3 P4 P5 P6 P7 P8 : Prop}
    (pkg : M2Package P1 P2 P3 P4 P5 P6 P7 P8) : P6 :=
  pkg.growth_order1

/-- Projection: residue field alone, the M4 input. -/
theorem package_residue
    {P1 P2 P3 P4 P5 P6 P7 P8 : Prop}
    (pkg : M2Package P1 P2 P3 P4 P5 P6 P7 P8) : P7 :=
  pkg.residue_at_one

/-- Mutation control: signature arithmetic rejects a
wrong r2.  If r2 = t instead of t - 1 then
n = 1 + 2t, not 2t - 1, for every t. -/
theorem mutation_wrong_r2 (t : Nat) :
    1 + 2 * t ≠ 2 * t - 1 ∨ t = 0 := by omega

/-- Mutation control: tower degree is multiplicative,
not additive; d * n differs from d + n once both
exceed 2, e.g. at the t12 row d = 8, n = 23. -/
theorem mutation_additive_degree :
    8 * 23 ≠ 8 + 23 := by decide

end M2HeckeTheta
