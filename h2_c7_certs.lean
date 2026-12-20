-- h2_c7_certs.lean — C7 certificate interfaces, UNINSTANTIATED.
-- Check status: see STATUS.md; do not claim green without its log.
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Polynomial.Degree.Defs
import Mathlib.Data.ZMod.Basic
import Mathlib.RingTheory.Polynomial.Resultant.Basic

/-!
C7 certificate structures, Branch B t = 7 (UNINSTANTIATED)

STATUS: UNINSTANTIATED interfaces plus finite Layer 1. Nothing in this file closes
C7, Branch B, or R1.H2. The five structures below are interfaces with
concrete data fields and named bridge fields. They have NOT been
instantiated: the external C7 data claimed in the task brief
(Selmer dimension 1, class number 1 via bnfcertify, root_data) is
NOT in this repo at commit 1c3418e, and plan.md still lists the
C7 Selmer dimension as a go/no-go reconnaissance item. Filling the
bridge fields requires importing that external data (discriminant
and factorisation, integral basis, fundamental units, class-group
certificate, Selmer local-condition matrices, Jacobian orders,
Coleman annihilator data) and, for the bridge implications
themselves, Jacobian / 2-descent / Coleman theory that Mathlib
does not currently have. That is Wall 2, stated here as labelled
fields, never absorbed.

Desk letters: x^2 + x + 1 = R_14(y), y small base, x large base.
Curve model C7 : x^2 + x = y^13 + y^12 + ... + y, genus 6.
Known affine rational points, in (x, y) order: (0, 0) and (-1, 0),
plus the point at infinity. In (y, x) order these are the Exact-3
disks at p = 2 named in ct_padic2_chabauty_exact3.lean.
Descent field K = Q[z] / (g14 z) with
g14 z = z^13 + 4 * (z^12 + z^11 + ... + z + 1),
the t = 7 case of g2t in ct_uniform_unit_selmer.lean.

Layer 1 below needs no external data: curve equation, known
points, g14 evaluations, smoothness at 2, and finite-field point
counts by enumeration. The counts were computed independently by
direct enumeration before writing: affine counts for p = 2, 3, 5, 7
are 2, 3, 4, 9, so with the point at infinity the totals are
3, 4, 5, 10. The p = 2 total 3 cross-checks the Exact-3 statement.

Credit: Gemini (Google) Neon High, theorem guidance.
-/

namespace GoormaghtighH2C7Certs

/-- Local repunit, matching Goormaghtigh.repunit. -/
def repunit (a n : ℕ) : ℕ := ∑ i ∈ Finset.range n, a ^ i

/-- Right side of C7 : x^2 + x = h7 y, over any commutative ring. -/
def h7 {R : Type*} [CommRing R] (y : R) : R :=
  y ^ 13 + y ^ 12 + y ^ 11 + y ^ 10 + y ^ 9 + y ^ 8 + y ^ 7
    + y ^ 6 + y ^ 5 + y ^ 4 + y ^ 3 + y ^ 2 + y

/-- Defining polynomial function g14 for K = Q[z] / (g14 z). -/
def g14 {R : Type*} [CommRing R] (z : R) : R :=
  z ^ 13 + 4 * z ^ 12 + 4 * z ^ 11 + 4 * z ^ 10 + 4 * z ^ 9
    + 4 * z ^ 8 + 4 * z ^ 7 + 4 * z ^ 6 + 4 * z ^ 5 + 4 * z ^ 4
    + 4 * z ^ 3 + 4 * z ^ 2 + 4 * z + 4

/-- A putative Branch B endgame solution at t = 7. -/
structure CurveSol7 where
  x : ℕ
  y : ℕ
  hy : 2000 < y
  h4 : 4 ∣ y
  hmod : y % 12 = 8
  heq : x ^ 2 + x + 1 = repunit y 14

/-! ## Layer 1: finite certificates needing no external data -/

theorem repunit_fourteen (y : ℕ) :
    repunit y 14
      = y ^ 13 + y ^ 12 + y ^ 11 + y ^ 10 + y ^ 9 + y ^ 8 + y ^ 7
        + y ^ 6 + y ^ 5 + y ^ 4 + y ^ 3 + y ^ 2 + y + 1 := by
  simp [repunit, Finset.sum_range_succ]
  ring

/-- A putative t = 7 solution lies on C7. -/
theorem curve_of_repunit_fourteen {x y : ℕ}
    (hsol : x ^ 2 + x + 1 = repunit y 14) :
    (x : ℤ) ^ 2 + x = h7 (y : ℤ) := by
  rw [repunit_fourteen] at hsol
  have hsolZ : (x : ℤ) ^ 2 + x + 1
      = (y : ℤ) ^ 13 + y ^ 12 + y ^ 11 + y ^ 10 + y ^ 9 + y ^ 8
        + y ^ 7 + y ^ 6 + y ^ 5 + y ^ 4 + y ^ 3 + y ^ 2 + y + 1 := by
    exact_mod_cast hsol
  unfold h7
  linarith

/-- The two known affine rational points, in (x, y) order. -/
theorem known_points_on_curve :
    (0 : ℤ) ^ 2 + 0 = h7 0 ∧ (-1 : ℤ) ^ 2 + (-1) = h7 0 := by
  norm_num [h7]

/-- Evaluations behind the norm claims for the elements -3 - z,
-1 - z, and z in K, if K is the field Q[z] / (g14 z). The norm
identification itself is a bridge field below, not proved here.
Values verified by direct arithmetic: 1, 3, 4. -/
theorem g14_evaluations :
    g14 (-3 : ℤ) = 1 ∧ g14 (-1 : ℤ) = 3 ∧ g14 (0 : ℤ) = 4 := by
  norm_num [g14]

/-- C7 is smooth at p = 2 in the x direction: 2x + 1 = 1 in ZMod 2.
This is the finite input behind the Exact-3 disk statement; the
disk zero-count itself is a Coleman bridge field below. -/
theorem smooth_at_two : ∀ x : ZMod 2, 2 * x + 1 = 1 := by
  decide

/-- Affine points of C7 over ZMod p, enumerated on representatives.
Pairs are (x, y) with x^2 + x = h7 y modulo p. -/
def affineCountFp (p : ℕ) : ℕ :=
  ((List.range p).product (List.range p)).countP fun q =>
    (q.1 ^ 2 + q.1) % p
      = (q.2 ^ 13 + q.2 ^ 12 + q.2 ^ 11 + q.2 ^ 10 + q.2 ^ 9
          + q.2 ^ 8 + q.2 ^ 7 + q.2 ^ 6 + q.2 ^ 5 + q.2 ^ 4
          + q.2 ^ 3 + q.2 ^ 2 + q.2) % p

/-- Totals include the one point at infinity. Values 3, 4, 5, 10
were computed by independent enumeration before writing. -/
theorem count_fp_two : affineCountFp 2 + 1 = 3 := by decide +kernel
theorem count_fp_three : affineCountFp 3 + 1 = 4 := by decide +kernel
theorem count_fp_five : affineCountFp 5 + 1 = 5 := by decide +kernel
theorem count_fp_seven : affineCountFp 7 + 1 = 10 := by decide +kernel

/-! ## Layer 2: the five certificate structures (uninstantiated)

Data fields are explicit numbers, lists, and matrices to be filled
from external computation. Bridge fields are named implications or
equalities between that concrete data and the mathematical claims;
each one is an obligation, not a proved fact. No field is a bare
proposition with no data content. -/

/-- Certificate 1: field data for K = Q[z] / (g14 z).
Missing external data: discriminant value and factorisation, bad
primes, integral basis, index, signature. None is in the repo at
1c3418e; do not invent values. -/
structure C7FieldDataCert where
  /-- Claimed discriminant of g14 as an integer polynomial. -/
  discrValue : ℤ
  /-- Claimed prime factorisation of discrValue, as
  (prime, exponent) pairs. Finite check on integration: the
  product of p^e over this list equals discrValue.natAbs. -/
  discrFactorisation : List (ℕ × ℕ)
  /-- Claimed bad primes: prime divisors of discrValue other
  than the smooth prime 2. -/
  badPrimes : List ℕ
  /-- Denominators of the claimed integral basis rows, in the
  power basis 1, z, ..., z^12. The basis matrix itself is
  integralBasisCoeffs, rows of rational coefficients. -/
  integralBasisCoeffs : List (List ℚ)
  integralBasisDenominators : List ℕ
  /-- Claimed index of Z[z] in the ring of integers. -/
  indexValue : ℕ
  /-- Claimed signature: signatureR1 real embeddings,
  signatureR2 pairs of complex embeddings. -/
  signatureR1 : ℕ
  signatureR2 : ℕ
  /-- Claimed unit rank. -/
  unitRank : ℕ
  /-- Bridge: the claimed discriminant value is the actual
  polynomial discriminant. A 25 by 25 Sylvester determinant;
  not a kernel enumeration. External obligation. -/
  discr_eq : Polynomial.discr
      (Polynomial.X ^ 13 + 4 * Polynomial.X ^ 12
        + 4 * Polynomial.X ^ 11 + 4 * Polynomial.X ^ 10
        + 4 * Polynomial.X ^ 9 + 4 * Polynomial.X ^ 8
        + 4 * Polynomial.X ^ 7 + 4 * Polynomial.X ^ 6
        + 4 * Polynomial.X ^ 5 + 4 * Polynomial.X ^ 4
        + 4 * Polynomial.X ^ 3 + 4 * Polynomial.X ^ 2
        + 4 * Polynomial.X + 4 : Polynomial ℤ)
    = discrValue
  /-- Bridge: badPrimes is exactly the set of prime divisors of
  discrValue other than 2. -/
  badPrimes_eq : ∀ p : ℕ, p.Prime → p ≠ 2 →
    (p ∣ discrValue.natAbs ↔ p ∈ badPrimes)
  /-- Bridge: g14 is irreducible over Q, in divisor form, so K
  is a field of degree 13. -/
  irreducible_bridge : ∀ f : Polynomial ℚ,
    f ∣ (Polynomial.X ^ 13 + 4 * Polynomial.X ^ 12
        + 4 * Polynomial.X ^ 11 + 4 * Polynomial.X ^ 10
        + 4 * Polynomial.X ^ 9 + 4 * Polynomial.X ^ 8
        + 4 * Polynomial.X ^ 7 + 4 * Polynomial.X ^ 6
        + 4 * Polynomial.X ^ 5 + 4 * Polynomial.X ^ 4
        + 4 * Polynomial.X ^ 3 + 4 * Polynomial.X ^ 2
        + 4 * Polynomial.X + 4 : Polynomial ℚ) →
    f.natDegree = 0 ∨ f.natDegree = 13
  /-- Consistency: 13 basis rows, each of length 13. Maximality of
  the claimed basis is an external obligation not yet formalized
  as a field: this file has no integral-closure type to state it
  against without false quantification. See OBLIGATIONS.md. -/
  integralBasis_length : integralBasisCoeffs.length = 13
  integralBasis_rows : ∀ row ∈ integralBasisCoeffs, row.length = 13
  integralBasisDenominators_length :
    integralBasisDenominators.length = 13
  /-- Arithmetic consistency of the claimed signature. -/
  signature_eq : signatureR1 + 2 * signatureR2 = 13
  /-- Arithmetic consistency of the claimed unit rank. -/
  unitRank_eq : unitRank + 1 = signatureR1 + signatureR2
  index_pos : 0 < indexValue

/-- Certificate 2: class group and units of K.
Missing external data: fundamental units, inverses, relation
matrix, class-number certificate. The brief claim classNumber = 1
is a bridge field here, not a repo fact at 1c3418e. -/
structure C7ClassUnitCert (classNumber : ℕ) where
  /-- Claimed fundamental units, coefficient rows in the power
  basis, and claimed inverses and quotient polynomials witnessing
  u * uInverse = 1 + g14 * quotient as polynomial identities.
  Those identities are finite checks on integration. -/
  fundamentalUnitCoeffs : List (List ℚ)
  unitInverseCoeffs : List (List ℚ)
  unitQuotientCoeffs : List (List ℚ)
  /-- Claimed norms of the listed units. -/
  unitNorms : List ℤ
  /-- Relation / saturation matrix over the field with two
  elements, entries stored as natural numbers 0 or 1. Its rank
  is a finite check on integration. -/
  relationMatrixMod2 : List (List ℕ)
  /-- Claimed principal generators for primes above bad primes,
  coefficient rows. -/
  principalGeneratorCoeffs : List (List ℚ)
  /-- Consistency: one inverse and one quotient row per listed
  unit. Generation of the unit group modulo squares is an external
  obligation not yet formalized as a field, for the same reason as
  basis maximality above. See OBLIGATIONS.md. -/
  unitInverse_length :
    unitInverseCoeffs.length = fundamentalUnitCoeffs.length
  unitQuotient_length :
    unitQuotientCoeffs.length = fundamentalUnitCoeffs.length
  /-- Bridge: class number is 1. External obligation; analytic
  class-number values are not a proof of this field. -/
  class_number_eq : classNumber = 1
  /-- Consistency: one norm entry per listed unit. -/
  unitNorms_length : unitNorms.length = fundamentalUnitCoeffs.length

/-- Certificate 3: exact 2-Selmer data for the Jacobian of C7.
Missing external data: ambient generators, local-condition
matrices, kernel basis, local-kill witnesses. The conclusion
selmerDim = 1 is a bridge field, conditional on classNumber = 1
from Certificate 2, not a repo fact at 1c3418e. -/
structure C7SelmerCert (classNumber selmerDim : ℕ) where
  /-- Primes in the descent set S: bad primes together with 2. -/
  descentPrimes : List ℕ
  /-- Claimed ambient generator coefficient rows. -/
  ambientGeneratorCoeffs : List (List ℚ)
  /-- Local-condition matrices, one per descent prime, entries
  0 or 1. Kernel dimension of the stacked matrix is a finite
  check on integration. -/
  localConditionMatricesMod2 : List (List (List ℕ))
  /-- Claimed kernel basis rows, in ambient generator coordinates. -/
  kernelBasisMod2 : List (List ℕ)
  /-- Local-kill witnesses: (prime, root residue, nonsquare
  value) triples, finite checks on integration in the style of
  the t = 3 and t = 4 files. -/
  localKillWitnesses : List (ℕ × ℕ × ℕ)
  /-- Bridge: ambient generators are exhaustive and local
  conditions are the local images, so the matrix kernel is the
  true 2-Selmer group, of dimension selmerDim. This includes
  the fake-versus-true identification. External obligation. -/
  selmer_dim_eq_of_class : classNumber = 1 → selmerDim = 1
  /-- Consistency: one local matrix per descent prime. -/
  localMatrices_length :
    localConditionMatricesMod2.length = descentPrimes.length
  /-- Consistency: kernel basis has selmerDim rows. -/
  kernelBasis_length : kernelBasisMod2.length = selmerDim

/-- Certificate 4: rank data. Missing external data: Jacobian
orders at good primes and torsion bound. Rank arithmetic itself
is elementary once Certificates 3 and 5 supply their bridges. -/
structure C7RankCert (rank selmerDim : ℕ) where
  /-- Claimed Jacobian orders at good primes, as (prime, order)
  pairs. The gcd of the orders is a finite check on integration. -/
  jacOrderData : List (ℕ × ℕ)
  /-- Claimed torsion order bound. -/
  torsionBound : ℕ
  /-- Bridge: the known divisor class D0 is non-torsion, so
  rank is at least 1. External obligation. -/
  rank_ge_one : 1 ≤ rank
  /-- Bridge: standard descent bound rank at most selmerDim.
  External obligation. -/
  rank_le_selmer : rank ≤ selmerDim
  /-- Bridge: torsion order divides every listed Jacobian order,
  stated against the claimed bound. External obligation. -/
  torsion_dvd_bridge : ∀ pair ∈ jacOrderData,
    torsionBound ∣ pair.2

/-- Certificate 5: Exact-3 Coleman data at p = 2.
Already available generically in the repo, not redone here:
the three residue disks, formal-group law, tail inequalities,
and square-closure unit. Missing: annihilating differentials
and Coleman integral values. The Chabauty conclusion is a
bridge field; Mathlib has no Coleman integration. -/
structure C7ColemanExact3Cert (rank : ℕ) where
  /-- Claimed annihilating-differential coefficient matrix,
  rational entries. Linear algebra of a supplied matrix is a
  finite check on integration. -/
  annihilatorMatrix : List (List ℚ)
  /-- Claimed Coleman integral values on the known points,
  rational approximations stored as numerator-denominator pairs. -/
  colemanIntegralData : List (ℤ × ℕ)
  /-- Number of residue disks at p = 2. Layer 1 gives the total
  point count 3 over the field with two elements. -/
  diskCount : ℕ
  diskCount_eq : diskCount = 3
  /-- Consistency: at least genus minus rank annihilators are
  listed when rank is at most 4, stated as a row-count bound. -/
  annihilator_rows : rank ≤ 4 →
    6 - rank ≤ annihilatorMatrix.length
  /-- Bridge: Coleman integrals of the annihilating
  differentials vanish on rational points and each of the three
  disks contains only its known point, so no endgame solution
  exists when rank is at most 4, which is genus minus 2.
  External obligation; the whole Coleman theory content. -/
  chabauty_bridge : rank ≤ 4 → CurveSol7 → False

/-! ## Layer 3: assembly from the five certificates

Pure arithmetic from bridge fields: classNumber = 1 gives
selmerDim = 1, rank at most selmerDim gives rank at most 1,
hence rank at most 4, and the Coleman bridge closes. The field
and class-unit data fields are inputs to the obligations above;
this assembly does not discharge any of them. -/

theorem no_curve_sol7_of_certs
    {classNumber selmerDim rank : ℕ}
    (_fieldCert : C7FieldDataCert)
    (classCert : C7ClassUnitCert classNumber)
    (selmerCert : C7SelmerCert classNumber selmerDim)
    (rankCert : C7RankCert rank selmerDim)
    (colemanCert : C7ColemanExact3Cert rank)
    (s : CurveSol7) : False := by
  have hclass : classNumber = 1 := classCert.class_number_eq
  have hselmer : selmerDim = 1 :=
    selmerCert.selmer_dim_eq_of_class hclass
  have hrank : rank ≤ 4 := by
    have h1 : rank ≤ selmerDim := rankCert.rank_le_selmer
    omega
  exact colemanCert.chabauty_bridge hrank s

/-- Rank is exactly 1 under the same certificate inputs.
Elementary consequence, same caveats as the assembly. -/
theorem rank_eq_one_of_certs
    {classNumber selmerDim rank : ℕ}
    (classCert : C7ClassUnitCert classNumber)
    (selmerCert : C7SelmerCert classNumber selmerDim)
    (rankCert : C7RankCert rank selmerDim) :
    rank = 1 := by
  have hselmer : selmerDim = 1 :=
    selmerCert.selmer_dim_eq_of_class classCert.class_number_eq
  have h1 : 1 ≤ rank := rankCert.rank_ge_one
  have h2 : rank ≤ selmerDim := rankCert.rank_le_selmer
  omega

end GoormaghtighH2C7Certs
