# Wall 2 (Selmer/descent side) — certificate bridge design

Date: 2026-12-19. Swarm draft, disjoint scope: this file only.
No Lean run (agents.md: main agent checks, serialized). Nothing
here is proved; this is a design for labelled interfaces plus the
smallest first Lean file. Leave uncommitted until both walls finish
(Jason decision recorded in STATUS.md).

Context: Branch B curves C_t, t in {7,13,19} (Branch A t in
{6..21} same shape), genus g = t-1, descent field K = K_{2t} of
degree 2t-1 defined by g_{2t}. Exact-3 Chabauty needs
`rank ≤ g-2 = t-3`, obtained from `rank ≤ selmerDim ≤ t-3`
(`drafts/finite_curves_skeleton.lean.txt:66-96`, OBLIGATIONS.md
rows 47-50). Wall 1 is the data (fake Selmer dims, ker psi /
Cl_K[2]); Wall 2 is formalising the bridge from that data to
`selmerDim` and the rank bound. This note covers only the
Selmer/descent half of Wall 2, not Coleman.

## 1. Mathlib inventory (pin d13f23b7, grep-verified paths)

### Exists and usable

- **K(S,n) Selmer group of a Dedekind domain** —
  `Mathlib/RingTheory/DedekindDomain/SelmerGroup.lean` (the only
  file in Mathlib mentioning `selmerGroup`):
  `IsDedekindDomain.selmerGroup`, notation `K⟮S,n⟯`, subgroup of
  `Kˣ ⧸ (powMonoidHom n).range` cut out by valuation conditions
  outside S (line 163); `valuation` map to `S → Multiplicative
  (ZMod n)` and its kernel (177-182); `fromUnit` / `fromUnitLift`
  with injectivity for S empty (193-233). Header TODOs are exactly
  our gap: maps in
  `1 → R_Sˣ/(R_Sˣ)ⁿ → K(S,n) → Cl_S(R)[n] → 0`, exactness, and
  finiteness for global fields are **not** proved.
- **Ring of integers** — `NumberField.RingOfIntegers`, notation
  `𝓞 K` (`Mathlib/NumberTheory/NumberField/Basic.lean:108`);
  integral basis and discriminant
  (`Mathlib/NumberTheory/NumberField/Discriminant/Defs.lean`:
  `discr`, `coe_discr`, `discr_ne_zero`, `discr_eq_discr` for any
  Z-basis of 𝓞 K, `Algebra.discr_eq_discr_of_toMatrix_coeff_isIntegral`).
- **Class group / class number** —
  `Mathlib/RingTheory/ClassGroup/Basic.lean` (`ClassGroup R`,
  `mk0`, `mk0_eq_one_iff`); finiteness and
  `NumberField.classNumber` with `classNumber_eq_one_iff`
  (class number 1 iff 𝓞 K is a PID) in
  `Mathlib/NumberTheory/NumberField/ClassNumber.lean:58-114`.
  No API for `Cl_K[2]` as an F2-vector space, its dimension, or
  2-rank; that must be built or bridged.
- **Units / Dirichlet** —
  `Mathlib/NumberTheory/NumberField/Units/DirichletTheorem.lean`:
  log embedding, torsion subgroup, `rank` = #infinite places - 1
  (line 359), finite generation of `(𝓞 K)ˣ` (431-440);
  `Units/Basic.lean`, `Units/Regulator.lean`. No fundamental-unit
  certificate API, no S-unit group API beyond S-integers below.
- **S-integers / S-units** —
  `Mathlib/RingTheory/DedekindDomain/SInteger.lean`:
  `S.unit K ≃* (S.integer K)ˣ` (line 124). No finite generation
  of S-units, no exact sequence to K(S,2).
- **Ideal factorisation** —
  `Mathlib/RingTheory/DedekindDomain/Factorization.lean`
  (`finprod_heightOneSpectrum_factorization` for ideals and
  fractional ideals, principal-ideal versions 269-289);
  `Mathlib/NumberTheory/NumberField/Ideal/KummerDedekind.lean`
  and `Mathlib/NumberTheory/KummerDedekind.lean` (factorisation
  of rational primes via polynomial factorisation mod p — the
  finite-checkable route to bad-prime splitting data).
- **F2 linear algebra** — `ZMod 2` (`Mathlib/Data/ZMod/Basic.lean`),
  matrices (`Mathlib/Data/Matrix/Basic.lean`, `Mul.lean`),
  `Matrix.rank` (`Mathlib/LinearAlgebra/Matrix/Rank.lean:134`),
  rank-nullity `LinearMap.finrank_range_add_finrank_ker`
  (`Mathlib/LinearAlgebra/FiniteDimensional/Lemmas.lean:173`).
  Enough for the kernel certificate in section 3; no Gaussian
  elimination / echelon decision procedure needs importing if we
  use the projection-identity certificate instead.

### Exists but not the needed theory

- **Group cohomology** —
  `Mathlib/RepresentationTheory/Homological/GroupCohomology/`
  (`Basic`, `Hilbert90`, `LongExactSequence`, `LowDegree`,
  `Shapiro`, `FiniteCyclic`): cohomology of a finite/discrete
  group acting on a representation. No profinite/Galois
  cohomology, no local conditions, no Tate duality, no
  H^1(K, mu_2) = Kˣ/(Kˣ)² Kummer identification for number
  fields. Hilbert 90 here is group-cohomological, not a descent
  bridge.
- **Kummer extensions** — `Mathlib/FieldTheory/KummerExtension.lean`:
  cyclic extensions from Xⁿ - a when roots of unity are present.
  Classification of extensions, not Selmer local conditions.
- **Jacobian** — only elliptic-curve Jacobian
  (`Mathlib/AlgebraicGeometry/EllipticCurve/Jacobian/{Basic,Formula,Point}.lean`,
  `IsomOfJ.lean`). No Jacobian of a genus ≥ 2 curve, no
  Mordell-Weil group/rank API for C_t, no 2-descent exact
  sequence `0 → J(Q)/2J(Q) → Sel⁽²⁾ → Sha[2] → 0`, no Coleman
  integration. This matches STATUS.md / OBLIGATIONS.md rows
  33, 49: `rank_le_selmer` has no Mathlib discharge route today.

### Conclusion of inventory

Mathlib gives the *ambient* objects (𝓞 K, Cl_K, units, K(S,2) as
a subgroup of Kˣ/(Kˣ)², ideal factorisation, F2 linear algebra)
but none of the three bridges we need:

  B1. ambient generators exhaust K(S,2) modulo squares
      (needs S-unit finite generation + Cl_K[2] control =
      the exact sequence SelmerGroup.lean leaves as TODO);
  B2. local-condition matrix kernel = fake Selmer, and
      true Selmer dim = fake dim + dim ker psi (Wall 1 data
      enters here; psi itself has no Mathlib counterpart);
  B3. rank J(Q) ≤ dim Sel⁽²⁾ (needs Jacobian + descent sequence).

So Wall 2 Selmer side = a labelled certificate interface where
everything finite is decided by kernel computation, and B1-B3 are
named bridge fields tied to concrete data. Do not attempt to
formalise B1-B3 in Mathlib as part of H2; that is a library-scale
project, not a leaf.

## 2. Design principles (from agents.md trouble log)

- No false-quantified fields: no `∀ coeffs, ...` bridge whose
  hypotheses do not constrain every variable in the conclusion
  (the C7 draft failure). Every bridge is an equality/inequality
  between named natural-number parameters and concrete data in
  the same structure, or an implication whose hypothesis is such
  an equality. If a statement needs an integral-closure or
  Jacobian type we do not have, it is recorded as an external
  obligation in OBLIGATIONS.md, not faked as a field.
- No bare `Prop` fields, no fields concluding `True`
  (OBLIGATIONS.md vacuous-field hazard).
- Data first: matrices, generator coefficient rows, prime lists,
  witness triples are explicit fields; bridges mention them.
- Finite parts must be `decide +kernel`-checkable on concrete
  instantiation: matrix identities over ZMod 2, evaluations
  mod p, norm/Legendre computations. Generic lemmas about the
  certificate shape are proved once, abstractly.
- Minimal imports (agents.md): the first file imports only
  ZMod/Matrix/tactic modules it uses; number-field imports enter
  only in the later file that names 𝓞 K / K(S,2).

## 3. Finite core: kernel-dimension certificate over F2

The one piece of real mathematics we can fully formalise now,
independent of all number theory:

```lean
-- ambientDim = number of ambient generators (columns)
-- localRows  = number of local conditions (rows)
-- kernelDim  = claimed dim of ker (local matrix)
structure F2KernelCert (ambientDim localRows kernelDim : ℕ) where
  localMatrix : Matrix (Fin localRows) (Fin ambientDim) (ZMod 2)
  kernelBasis : Matrix (Fin ambientDim) (Fin kernelDim) (ZMod 2)
  -- left inverse of kernelBasis: basis is injective
  basisLeftInv : Matrix (Fin kernelDim) (Fin ambientDim) (ZMod 2)
  -- projection data: every vector splits as kernel + local image part
  projComplement : Matrix (Fin ambientDim) (Fin localRows) (ZMod 2)
  basis_in_kernel : localMatrix * kernelBasis = 0
  leftInv_basis : basisLeftInv * kernelBasis = 1
  proj_identity :
    kernelBasis * basisLeftInv + projComplement * localMatrix = 1
```

Generic theorem (proved once, abstract matrices over ZMod 2 —
in fact over any ring): `ker (localMatrix.mulVecLin)` has
finrank exactly `kernelDim`. Proof sketch: `basis_in_kernel`
gives range(kernelBasis) ≤ ker; `proj_identity` gives, for
`x ∈ ker`, `x = kernelBasis * (basisLeftInv * x)`, so
ker ≤ range(kernelBasis); `leftInv_basis` gives kernelBasis
injective, so finrank range = kernelDim. All steps are
`Matrix.mulVec`/`mul_assoc` rewriting plus
`LinearMap.finrank_range_add_finrank_ker`-free elementary
submodule arguments (finrank of range of an injective map from
`Fin kernelDim → ZMod 2`).

Why this shape: on concrete data every field is a matrix
identity over ZMod 2, discharged by `decide +kernel` with no
Gaussian elimination formalisation and no rank computation in
Lean — the external computation (PARI/Sage/Magma) supplies
`kernelBasis`, `basisLeftInv`, `projComplement`, and Lean only
verifies three identities. Certificate size is
O(ambientDim * (localRows + kernelDim)) bits, trivial at our
sizes (ambientDim expected ≤ ~30).

This replaces the weaker `kernelBasisMod2` + length fields in
`h2_c7_certs.lean:253-269`, which assert a basis exists but
cannot prove the kernel is no bigger — the direction that
matters for an upper bound on selmerDim.

## 4. Selmer certificate interface (per curve t)

Extends/replaces `C7SelmerCert` (`h2_c7_certs.lean:245`) and
supplies `CurveHypotheses.selmer_dim_le` / `rank_le_selmer`.
Parameters are the numbers the assembly consumes; nothing is
quantified over coefficient vectors.

```lean
structure SelmerBridgeCert (t fakeDim kerPsiDim selmerDim rank : ℕ)
    (ambientDim localRows : ℕ) where
  -- Descent set S: bad primes together with 2, as rational primes.
  descentPrimes : List ℕ
  descentPrimes_prime : ∀ p ∈ descentPrimes, p.Prime
  -- Ambient generators of K(S,2) modulo squares, coefficient rows
  -- in the power basis of g_{2t}; length must equal ambientDim.
  ambientGeneratorCoeffs : List (List ℚ)
  ambient_length : ambientGeneratorCoeffs.length = ambientDim
  ambient_rows : ∀ row ∈ ambientGeneratorCoeffs,
    row.length = 2 * t - 1
  -- Local conditions as an F2 kernel certificate (section 3).
  kernelCert : F2KernelCert ambientDim localRows fakeDim
  -- Local-evaluation witnesses: one entry per (prime, generator)
  -- local condition row, recording how that matrix entry was
  -- obtained. Shape: (prime, generator index, residue value,
  -- claimed Legendre/norm-square outcome 0 or 1).
  localWitnesses : List (ℕ × ℕ × ℕ × ℕ)
  localWitnesses_length : localWitnesses.length = localRows
  -- Bridge B2a (local conditions are exact): the rows of
  -- kernelCert.localMatrix are exactly the local conditions at
  -- descentPrimes on the ambient generators, so fakeDim is the
  -- fake Selmer dimension. Stated as the dimension equality the
  -- assembly needs, tied to the named data above; the
  -- entry-by-entry identification is the external obligation
  -- recorded against localWitnesses in OBLIGATIONS.md.
  fake_dim_eq : fakeDim = fakeDim  -- placeholder shape, see note
  -- Bridge B2b (fake to true, Wall 1 enters): true Selmer
  -- dimension is fake plus ker psi dimension. kerPsiDim is
  -- supplied by Wall 1 data (Cl_K[2] / Mode B injectivity
  -- bound); for C7 the claim is kerPsiDim = 0 via class
  -- number 1, for C13/C19 only a bound is needed
  -- (kerPsiDim ≤ 7 / ≤ 10 if brief fake dims import).
  selmer_dim_eq : selmerDim = fakeDim + kerPsiDim
  -- Bridge B1 (ambient exhaustiveness): ambientGeneratorCoeffs
  -- generate K(S,2) modulo squares. No honest field type exists
  -- without the S-unit/class-group exact sequence; recorded as
  -- the dimension consequence actually used, with the
  -- generation statement itself an OBLIGATIONS.md row.
  ambient_dim_eq : ambientDim = ambientDim  -- placeholder, see note
  -- Bridge B3 (descent): rank bound from Selmer dimension.
  rank_le_selmer : rank ≤ selmerDim
```

Note on the two placeholder equalities: they are shown to mark
where B1/B2a attach, and must **not** land in Lean in that form
(they are vacuous). The honest landing form, following the C7
certs precedent, is: omit B1/B2a as fields, keep the data fields
they would constrain (`descentPrimes`, `ambientGeneratorCoeffs`,
`localWitnesses`, `kernelCert`), and carry B1/B2a as named
OBLIGATIONS.md rows whose discharge evidence is the external
computation output. The fields that do land are exactly those
with mathematical content checkable or consumable in Lean:
consistency lengths, `kernelCert` identities, `selmer_dim_eq`,
`rank_le_selmer`, plus the assembly inequality below. When/if
the SelmerGroup exact sequence is formalised upstream, B1
becomes a real field quantifying over `K⟮S,2⟯` elements — that
type exists, so the upgrade path is concrete.

Assembly (pure arithmetic, proved in the same file):

```lean
theorem selmer_dim_le_of_cert {t fakeDim kerPsiDim selmerDim rank
    ambientDim localRows : ℕ}
    (cert : SelmerBridgeCert t fakeDim kerPsiDim selmerDim rank
      ambientDim localRows)
    (hfake : fakeDim + kerPsiDim ≤ t - 3) :
    selmerDim ≤ t - 3 ∧ rank ≤ t - 3
```

i.e. the only per-curve numerical input needed is
`fakeDim + kerPsiDim ≤ t - 3`: t=7 needs ≤ 4 (brief: fake 1,
ker 0), t=13 needs ≤ 10 (brief fake 3, ker ≤ 7), t=19 needs
≤ 16 (brief fake 6, ker ≤ 10). This is the Exact-3 slack
already noted in STATUS.md; the interface deliberately does not
require kerPsiDim = 0.

## 5. Finite-checkable vs theory bridge, field by field

Finite-checkable on instantiation (`decide +kernel` / `norm_num`):

- `descentPrimes_prime`, all length/row consistency fields.
- `kernelCert.basis_in_kernel`, `leftInv_basis`, `proj_identity`
  (matrix identities over ZMod 2).
- Local evaluations behind `localWitnesses`: g_{2t} root
  residues mod p, norm of a generator being a square/non-square
  mod p (Legendre symbol by enumeration), valuation parity of
  generator ideals at primes above p via Kummer-Dedekind
  factorisation data. Each witness entry should be paired with
  a stated equation (e.g. `legendreSym p value = -1`) in the
  per-curve file, in the style of h2_n6/n8 layer 1.
- `selmer_dim_eq` arithmetic once fakeDim/kerPsiDim are numerals.

Theory bridges (labelled, external obligation, no Mathlib route):

- B1 ambient exhaustiveness (S-units + Cl_K[2]; SelmerGroup.lean
  exact-sequence TODO).
- B2a local matrix rows = true local conditions (local
  Tate/Kummer identification at bad primes and at 2, including
  the p=2 square-closure trap in ct_uniform_unit_selmer.lean).
- B2b `selmer_dim_eq` content: fake-to-true via ker psi
  (Wall 1; psi has no definition in repo or Mathlib).
- B3 `rank_le_selmer` (Jacobian 2-descent sequence).

## 6. Smallest first Lean file

`h2_selmer_kernel_cert.lean`, target ~150-200 lines, no number
theory at all:

- Imports (minimal, verify at check time, trim after green):
  `Mathlib.Data.ZMod.Basic`, `Mathlib.Data.Matrix.Basic`,
  `Mathlib.Data.Matrix.Mul`, `Mathlib.LinearAlgebra.FiniteDimensional.Lemmas`
  (only if finrank route needs it; elementary range argument may
  need only `Mathlib.LinearAlgebra.Dimension.Finrank` — main
  agent to confirm by grep at writing time, per minimal-imports
  rule), `Mathlib.Tactic.Linarith` for assembly arithmetic.
- Contents: `F2KernelCert` structure (section 3), generic
  theorem `finrank_ker_eq_kernelDim`, a toy concrete instance
  (e.g. ambientDim 3, localRows 2, kernelDim 1) discharged by
  `decide +kernel` to prove the certificate shape is
  instantiable, `SelmerBridgeCert` structure (section 4, minus
  placeholder fields), assembly theorem above.
- Header: uninstantiated interface; B1/B2/B3 labelled; external
  Selmer data not in repo at 1c3418e; nothing closes any curve.
- No double-quote character, no hash-commands, no forbidden
  tokens (LTS hygiene even though not submission-bound).
- Check: main agent, serialized, via h2_check.sh; axiom scratch
  for `finrank_ker_eq_kernelDim` and assembly theorem.
  Expected check time: seconds (small imports, decide on toy
  matrices only). Most likely failure points: Matrix.mulVec
  lemma names at this pin, finrank-of-range argument shape.

Second file (only when external data lands):
`h2_c7_selmer_cert.lean` instantiating the interface for t=7
from imported data, replacing the Selmer part of
h2_c7_certs.lean; same pattern then for C13, C19. Number-field
imports (`Mathlib.RingTheory.DedekindDomain.SelmerGroup`,
`Mathlib.NumberTheory.NumberField.ClassNumber`) enter only if a
bridge field is upgraded to quantify over `K⟮S,2⟯` / `ClassGroup
(𝓞 K)`; until then they are dead weight and stay out.

## 7. Obligations rows proposed for main agent

- B1 ambient exhaustiveness per t in {7,13,19}: OPEN, external
  computation + SelmerGroup exact sequence absent in Mathlib.
- B2a local-condition identification per t: OPEN, witnesses
  finite-checkable, identification theory.
- B2b fake-to-true `selmer_dim_eq` per t: OPEN, Wall 1 data.
- B3 `rank_le_selmer` per t: OPEN, no Jacobian/descent API.
- F2 kernel certificate generic theorem: formalisable now,
  smallest first file above.

## Friction footer

- Slowed down: Mathlib grep over the full tree backgrounded
  twice (blob-filtered clone); targeted directory listings and
  single-file greps were fast. Rule candidate: swarm briefs for
  Mathlib inventory should name candidate directories, and
  agents should grep files, not the tree.
- Guessed: exact finrank import module for the generic theorem;
  flagged in section 6 for main-agent grep at writing time
  rather than asserted.
- Rule that would have helped: a standing inventory note of
  which Mathlib areas have been checked for H2-relevant API
  (SelmerGroup.lean existence was a surprise vs STATUS.md
  wording "no Mathlib Jacobian/Coleman/2-descent" — true, but
  K(S,n) itself exists and STATUS could say so).
