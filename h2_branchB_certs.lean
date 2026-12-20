-- DRAFT, UNCHECKED, UNINSTANTIATED. No Lean run by swarm agent;
-- main agent checks serially (agents.md). Intended final name on
-- integration: h2_branchB_certs.lean
-- Imports copied verbatim from h2_c7_certs.lean (adapted source);
-- minimize only after a green serialized check.
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Polynomial.Degree.Defs
import Mathlib.Data.ZMod.Basic
import Mathlib.RingTheory.Polynomial.Resultant.Basic

/-!
General-t Branch B certificate structures, t in {7, 13, 19}
(UNINSTANTIATED)

STATUS: DRAFT, UNCHECKED, UNINSTANTIATED. Nothing in this file
closes C7, C13, C19, Branch B, or R1.H2. This generalizes
h2_c7_certs.lean from t = 7 to Branch B t in {7, 13, 19}:
curve C_t : x^2 + x + 1 = R_{2t}(y), genus g = t - 1,
descent field K_t = Q[z] / (g_{2t} z) of degree 2t - 1 with
g_{2t} z = z^(2t-1) + 4 * (z^(2t-2) + ... + z + 1),
Exact-3 threshold rank <= g - 2 = t - 3, i.e. 4, 10, 16
for t = 7, 13, 19.

Deliberate difference from the C7 template: NO classNumber = 1
and NO selmerDim = 1 is assumed. For C13/C19 that is Wall 1
(ker psi / Cl_K[2] data), which is not in this repo. Instead
the Selmer certificate carries fakeSelmerDim and kerPsiDim
with two labelled bridges: selmerDim = fake + ker (normalisation
to be pinned when external data is imported: D0/torsion counting,
unit-only versus full fake Selmer) and fake + ker <= t - 3.
Exact-3 therefore needs only a ker bound with slack, not
ker psi = 0. If brief fake dims 3 (C13) / 6 (C19) import as
stated, the needed bounds are ker <= 7 / ker <= 10; those numbers
are NOT repo facts and are not used below.

External data missing for every t in {7, 13, 19} at head 1c3418e:
discriminant value/factorisation, integral basis, signature,
fundamental units, class-group and 2-rank data, ambient Selmer
generators, local-condition matrices, ker psi bound, Jacobian
orders, Coleman annihilator/integral data. Bridge fields below
are obligations requiring that data plus Jacobian / 2-descent /
Coleman theory Mathlib does not have (Wall 2). They are labelled,
never absorbed. Basis maximality and unit generation are not
formalized as fields: this file has no integral-closure or
unit-group type to state them against without false
quantification (same decision as h2_c7_certs.lean).

Bridge quantification audit: every bridge hypothesis constrains
every variable its conclusion mentions; the only universally
quantified bridges are badPrimes_eq (p prime, p != 2, conclusion
about that p), irreducible_bridge (f != 0 dividing g, conclusion
about natDegree f; f = 0 excluded explicitly), torsion_dvd_bridge
(pair in jacOrderData, conclusion about pair.2), and row-length
consistency fields (row in the named list). No bare Prop fields.

Credit: Gemini (Google) Neon High, theorem guidance.
-/

namespace GoormaghtighH2BranchBCerts

/-- Local repunit, matching Goormaghtigh.repunit. -/
def repunit (a n : ℕ) : ℕ := ∑ i ∈ Finset.range n, a ^ i

/-- Right side of C_t : x^2 + x = hCurve t y, over any comm ring:
y + y^2 + ... + y^(2t-1). -/
def hCurve (t : ℕ) {R : Type*} [CommRing R] (y : R) : R :=
  ∑ i ∈ Finset.range (2 * t - 1), y ^ (i + 1)

/-- Nat form of hCurve. -/
def hCurveNat (t y : ℕ) : ℕ :=
  ∑ i ∈ Finset.range (2 * t - 1), y ^ (i + 1)

/-- Defining polynomial function g_{2t} for K_t, degree 2t - 1:
z^(2t-1) + 4 * (z^(2t-2) + ... + z + 1). -/
def gPoly (t : ℕ) {R : Type*} [CommRing R] (z : R) : R :=
  z ^ (2 * t - 1) + 4 * ∑ i ∈ Finset.range (2 * t - 1), z ^ i

/-- g_{2t} as an integer polynomial, for the discriminant bridge. -/
noncomputable def gPolyInt (t : ℕ) : Polynomial ℤ :=
  Polynomial.X ^ (2 * t - 1)
    + 4 * ∑ i ∈ Finset.range (2 * t - 1), Polynomial.X ^ i

/-- g_{2t} as a rational polynomial, for irreducibility. -/
noncomputable def gPolyRat (t : ℕ) : Polynomial ℚ :=
  Polynomial.X ^ (2 * t - 1)
    + 4 * ∑ i ∈ Finset.range (2 * t - 1), Polynomial.X ^ i

/-- A putative Branch B endgame solution. The ht field restricts
every bridge quantified over CurveSol to t in {7, 13, 19};
y % 36 = 20 is the Branch B normalisation (R3 leaf H3 shape). -/
structure CurveSol (t : ℕ) where
  ht : t = 7 ∨ t = 13 ∨ t = 19
  x : ℕ
  y : ℕ
  hy : 2000 < y
  hmod : y % 36 = 20
  heq : x ^ 2 + x + 1 = repunit y (2 * t)

/-! ## Layer 1: finite/general facts needing no external data -/

/-- Genus and Exact-3 threshold values at the three Branch B t.
Genus g = t - 1; threshold g - 2 = t - 3. -/
theorem genus_threshold_values :
    (7 - 1 = 6 ∧ 7 - 3 = 4) ∧ (13 - 1 = 12 ∧ 13 - 3 = 10)
      ∧ (19 - 1 = 18 ∧ 19 - 3 = 16) := by
  norm_num

/-- Field degree values 2t - 1 = 13, 25, 37. -/
theorem degree_values :
    2 * 7 - 1 = 13 ∧ 2 * 13 - 1 = 25 ∧ 2 * 19 - 1 = 37 := by
  norm_num

/-- repunit y (2t) splits as 1 + hCurve t y, for t >= 1. -/
theorem repunit_two_mul_eq (t y : ℕ) (ht : 1 ≤ t) :
    repunit y (2 * t) = 1 + hCurveNat t y := by
  have hsplit : 2 * t = (2 * t - 1) + 1 := by omega
  unfold repunit hCurveNat
  conv_lhs => rw [hsplit]
  rw [Finset.sum_range_succ']
  simp only [pow_zero]
  exact add_comm _ _

/-- A putative solution lies on C_t : x^2 + x = hCurve t y. -/
theorem curve_of_sol {t : ℕ} (s : CurveSol t) :
    (s.x : ℤ) ^ 2 + s.x = hCurve t (s.y : ℤ) := by
  have ht1 : 1 ≤ t := by
    rcases s.ht with h | h | h <;> omega
  have hnat : s.x ^ 2 + s.x + 1 = 1 + hCurveNat t s.y := by
    rw [← repunit_two_mul_eq t s.y ht1]
    exact s.heq
  have hcast : ((s.x ^ 2 + s.x + 1 : ℕ) : ℤ)
      = ((1 + hCurveNat t s.y : ℕ) : ℤ) := by
    exact_mod_cast hnat
  unfold hCurveNat at hcast
  unfold hCurve
  push_cast at hcast
  linarith

/-- Known affine points (0, 0) and (-1, 0) in (x, y) order,
for every t: hCurve t 0 = 0 since every term has y^(i+1). -/
theorem known_points_on_curve (t : ℕ) :
    (0 : ℤ) ^ 2 + 0 = hCurve t 0
      ∧ (-1 : ℤ) ^ 2 + (-1) = hCurve t 0 := by
  simp [hCurve]

/-- g_{2t} at 0 is 4 for t >= 1: the z^(2t-1) term vanishes and
the sum contributes only its i = 0 term. Norm-side input only;
the norm identification in K_t is a bridge, not proved here. -/
theorem gPoly_zero (t : ℕ) (ht : 1 ≤ t) : gPoly t (0 : ℤ) = 4 := by
  have hdeg : 0 < 2 * t - 1 := by omega
  have hsum : ∑ i ∈ Finset.range (2 * t - 1), (0 : ℤ) ^ i = 1 := by
    rw [Finset.sum_eq_single 0]
    · simp
    · intro i _ hi
      exact zero_pow hi
    · intro hmem
      simp only [Finset.mem_range, not_lt] at hmem
      omega
  unfold gPoly
  rw [zero_pow (by omega : 2 * t - 1 ≠ 0), hsum]
  norm_num

/-- Smoothness at p = 2 in the x direction, every t:
2x + 1 = 1 in ZMod 2. Finite input behind Exact-3 disks;
disk zero-count is the Coleman bridge below. -/
theorem smooth_at_two : ∀ x : ZMod 2, 2 * x + 1 = 1 := by
  decide

/-- Affine points of C_t over ZMod p, enumerated on
representatives, pairs (x, y) with x^2 + x = hCurve t y mod p. -/
def affineCountFp (t p : ℕ) : ℕ :=
  ((List.range p).product (List.range p)).countP fun q =>
    (q.1 ^ 2 + q.1) % p = (hCurveNat t q.2) % p

-- Exact-3 count at p=2 not by decide here (stuck, EXIT:1
-- 2026-12-19); ct_mod2_exact_three proves it for all t.
-- count_fp_two general definition decide stuck all t; see ct_mod2_exact_three.
-- t = 13, 19 counts: kernel decide on general definition gets
-- stuck (checked 2026-12-19 EXIT:1); ct_mod2_exact_three in
-- ct_padic2_chabauty_exact3.lean proves #C_t(F2)=3 for all t.

/-! ## Layer 2: the five certificate structures (uninstantiated)

Data fields are explicit numbers, lists, and matrices to be
filled from external computation, coefficient rows in the power
basis 1, z, ..., z^(2t-2) of K_t (length 2t - 1). Bridge fields
are named implications/equalities between that concrete data and
the mathematical claims; each is an obligation, not a proved
fact. No field is a bare proposition with no data content. -/

/-- Certificate 1: field data for K_t = Q[z] / (g_{2t} z).
Missing external data: discriminant, factorisation, bad primes,
integral basis, index, signature. None is in the repo. -/
structure FieldDataCert (t : ℕ) where
  discrValue : ℤ
  discrFactorisation : List (ℕ × ℕ)
  badPrimes : List ℕ
  integralBasisCoeffs : List (List ℚ)
  integralBasisDenominators : List ℕ
  indexValue : ℕ
  signatureR1 : ℕ
  signatureR2 : ℕ
  unitRank : ℕ
  /-- Bridge: claimed discriminant is the polynomial discriminant
  of g_{2t}. External obligation; not a kernel enumeration. -/
  discr_eq : Polynomial.discr (gPolyInt t) = discrValue
  /-- Bridge: badPrimes is exactly the prime divisors of
  discrValue other than the smooth prime 2. -/
  badPrimes_eq : ∀ p : ℕ, p.Prime → p ≠ 2 →
    (p ∣ discrValue.natAbs ↔ p ∈ badPrimes)
  /-- Bridge: g_{2t} irreducible over Q, divisor form, so K_t is
  a field of degree 2t - 1. f = 0 excluded explicitly. -/
  irreducible_bridge : ∀ f : Polynomial ℚ, f ≠ 0 →
    f ∣ gPolyRat t → f.natDegree = 0 ∨ f.natDegree = 2 * t - 1
  /-- Consistency: 2t - 1 basis rows, each of length 2t - 1.
  Maximality is an external obligation, not a field (header). -/
  integralBasis_length : integralBasisCoeffs.length = 2 * t - 1
  integralBasis_rows :
    ∀ row ∈ integralBasisCoeffs, row.length = 2 * t - 1
  integralBasisDenominators_length :
    integralBasisDenominators.length = 2 * t - 1
  /-- Arithmetic consistency: signature sums to the degree. -/
  signature_eq : signatureR1 + 2 * signatureR2 = 2 * t - 1
  /-- Arithmetic consistency: Dirichlet unit rank. -/
  unitRank_eq : unitRank + 1 = signatureR1 + signatureR2
  index_pos : 0 < indexValue

/-- Certificate 2: class group and units of K_t. No class
number value is assumed: classNumber and classTwoRank are
parameters to be filled from external data. For C13/C19,
classTwoRank = 0 is Wall 1 and is NOT asserted here; the
assembly below never uses it. Missing: fundamental units,
inverses, relation matrix, class-group certificate. -/
structure ClassUnitCert (t classNumber classTwoRank : ℕ) where
  fundamentalUnitCoeffs : List (List ℚ)
  unitInverseCoeffs : List (List ℚ)
  unitQuotientCoeffs : List (List ℚ)
  unitNorms : List ℤ
  relationMatrixMod2 : List (List ℕ)
  principalGeneratorCoeffs : List (List ℚ)
  /-- Consistency: coefficient rows have length 2t - 1. Unit
  generation modulo squares is external, not a field (header). -/
  fundamentalUnit_rows :
    ∀ row ∈ fundamentalUnitCoeffs, row.length = 2 * t - 1
  principalGenerator_rows :
    ∀ row ∈ principalGeneratorCoeffs, row.length = 2 * t - 1
  unitInverse_length :
    unitInverseCoeffs.length = fundamentalUnitCoeffs.length
  unitQuotient_length :
    unitQuotientCoeffs.length = fundamentalUnitCoeffs.length
  unitNorms_length : unitNorms.length = fundamentalUnitCoeffs.length
  /-- Consistency: a class number is positive. This is the only
  class-number assertion in the file; any exact value or
  2-rank value is an external obligation on import. -/
  classNumber_pos : 0 < classNumber

/-- Certificate 3: 2-Selmer data for the Jacobian of C_t.
Missing: ambient generators, local-condition matrices, kernel
basis, local-kill witnesses, ker psi bound. The two bridges
below are the whole Wall 1 content, stated with slack. -/
structure SelmerCert (t selmerDim fakeSelmerDim kerPsiDim : ℕ)
    where
  descentPrimes : List ℕ
  ambientGeneratorCoeffs : List (List ℚ)
  localConditionMatricesMod2 : List (List (List ℕ))
  kernelBasisMod2 : List (List ℕ)
  localKillWitnesses : List (ℕ × ℕ × ℕ)
  /-- Bridge: true Selmer dim = fake dim + dim ker psi, in the
  normalisation of the imported data. Normalisation (D0/torsion
  counting, unit-only versus full) must be pinned on import;
  if the imported fake dim uses another normalisation this
  field is false as stated and must be restated, not discharged.
  Includes ambient exhaustiveness and local-image identification. -/
  selmer_dim_eq_fake_add_ker :
    selmerDim = fakeSelmerDim + kerPsiDim
  /-- Bridge: fake + ker meets the Exact-3 threshold t - 3.
  This is the ker bound with slack (ker <= 7 / 10 at t = 13 / 19
  IF brief fake dims import as stated); it does not assert
  ker psi = 0 or Cl_K[2] = 0. External obligation. -/
  fake_add_ker_le_threshold :
    fakeSelmerDim + kerPsiDim ≤ t - 3
  /-- Consistency: one local matrix per descent prime, ambient
  rows of length 2t - 1, kernel basis of selmerDim rows each in
  ambient coordinates. -/
  localMatrices_length :
    localConditionMatricesMod2.length = descentPrimes.length
  ambientGenerator_rows :
    ∀ row ∈ ambientGeneratorCoeffs, row.length = 2 * t - 1
  kernelBasis_length : kernelBasisMod2.length = selmerDim
  kernelBasis_rows :
    ∀ row ∈ kernelBasisMod2,
      row.length = ambientGeneratorCoeffs.length

/-- Certificate 4: rank data. Missing: Jacobian orders at good
primes, torsion bound. No rank lower bound is asserted: the
assembly needs only rank <= selmerDim, and a false lower-bound
field would make the cert uninstantiable for no gain. -/
structure RankCert (t rank selmerDim : ℕ) where
  jacOrderData : List (ℕ × ℕ)
  torsionBound : ℕ
  /-- Bridge: descent bound rank <= selmerDim. External. -/
  rank_le_selmer : rank ≤ selmerDim
  /-- Bridge: claimed torsion bound divides every listed
  Jacobian order. External obligation. -/
  torsion_dvd_bridge : ∀ pair ∈ jacOrderData,
    torsionBound ∣ pair.2
  /-- Consistency: listed primes are prime. Finite check on
  import; stated here so jacOrderData cannot be padded with
  composite moduli to fake the torsion gcd. -/
  jacOrder_primes : ∀ pair ∈ jacOrderData, pair.1.Prime

/-- Certificate 5: Exact-3 Coleman data at p = 2. Generic repo
material not redone: three residue disks, formal group, tail
inequalities, square-closure unit. Missing: annihilating
differentials, Coleman integral values. Mathlib has no Coleman
integration; the conclusion is the bridge field. -/
structure ColemanExact3Cert (t rank : ℕ) where
  annihilatorMatrix : List (List ℚ)
  colemanIntegralData : List (ℤ × ℕ)
  diskCount : ℕ
  diskCount_eq : diskCount = 3
  /-- Consistency: at least genus - rank = (t - 1) - rank
  annihilator rows when rank meets the threshold t - 3. -/
  annihilator_rows : rank ≤ t - 3 →
    (t - 1) - rank ≤ annihilatorMatrix.length
  /-- Bridge: Coleman integrals of the annihilators vanish on
  rational points and each of the three p = 2 disks contains
  only its known point, so no Branch B solution exists when
  rank <= t - 3 = g - 2. CurveSol restricts t to {7, 13, 19}.
  External obligation; the whole Coleman theory content. -/
  chabauty_bridge : rank ≤ t - 3 → CurveSol t → False

/-! ## Layer 3: assembly from the five certificates

Pure arithmetic from bridge fields: selmerDim = fake + ker and
fake + ker <= t - 3 give selmerDim <= t - 3; rank <= selmerDim
gives rank <= t - 3; the Coleman bridge closes. Field and
class-unit certs are inputs to the obligations above; this
assembly discharges none of them and uses no class-number
value. -/

theorem selmer_le_threshold_of_certs
    {t selmerDim fakeSelmerDim kerPsiDim : ℕ}
    (selmerCert : SelmerCert t selmerDim fakeSelmerDim kerPsiDim) :
    selmerDim ≤ t - 3 := by
  rw [selmerCert.selmer_dim_eq_fake_add_ker]
  exact selmerCert.fake_add_ker_le_threshold

theorem no_curve_sol_of_certs
    {t classNumber classTwoRank selmerDim fakeSelmerDim
      kerPsiDim rank : ℕ}
    (_fieldCert : FieldDataCert t)
    (_classCert : ClassUnitCert t classNumber classTwoRank)
    (selmerCert : SelmerCert t selmerDim fakeSelmerDim kerPsiDim)
    (rankCert : RankCert t rank selmerDim)
    (colemanCert : ColemanExact3Cert t rank)
    (s : CurveSol t) : False := by
  have hselmer : selmerDim ≤ t - 3 :=
    selmer_le_threshold_of_certs selmerCert
  have hrank : rank ≤ t - 3 := by
    have h1 : rank ≤ selmerDim := rankCert.rank_le_selmer
    omega
  exact colemanCert.chabauty_bridge hrank s

/-- Per-t specialisations, same caveats as the assembly.
Thresholds: rank <= 4 / 10 / 16 respectively, via the bridges. -/
theorem no_curve_sol_t7_of_certs
    {classNumber classTwoRank selmerDim fakeSelmerDim
      kerPsiDim rank : ℕ}
    (fieldCert : FieldDataCert 7)
    (classCert : ClassUnitCert 7 classNumber classTwoRank)
    (selmerCert : SelmerCert 7 selmerDim fakeSelmerDim kerPsiDim)
    (rankCert : RankCert 7 rank selmerDim)
    (colemanCert : ColemanExact3Cert 7 rank)
    (s : CurveSol 7) : False :=
  no_curve_sol_of_certs fieldCert classCert selmerCert rankCert
    colemanCert s

theorem no_curve_sol_t13_of_certs
    {classNumber classTwoRank selmerDim fakeSelmerDim
      kerPsiDim rank : ℕ}
    (fieldCert : FieldDataCert 13)
    (classCert : ClassUnitCert 13 classNumber classTwoRank)
    (selmerCert : SelmerCert 13 selmerDim fakeSelmerDim kerPsiDim)
    (rankCert : RankCert 13 rank selmerDim)
    (colemanCert : ColemanExact3Cert 13 rank)
    (s : CurveSol 13) : False :=
  no_curve_sol_of_certs fieldCert classCert selmerCert rankCert
    colemanCert s

theorem no_curve_sol_t19_of_certs
    {classNumber classTwoRank selmerDim fakeSelmerDim
      kerPsiDim rank : ℕ}
    (fieldCert : FieldDataCert 19)
    (classCert : ClassUnitCert 19 classNumber classTwoRank)
    (selmerCert : SelmerCert 19 selmerDim fakeSelmerDim kerPsiDim)
    (rankCert : RankCert 19 rank selmerDim)
    (colemanCert : ColemanExact3Cert 19 rank)
    (s : CurveSol 19) : False :=
  no_curve_sol_of_certs fieldCert classCert selmerCert rankCert
    colemanCert s

end GoormaghtighH2BranchBCerts
