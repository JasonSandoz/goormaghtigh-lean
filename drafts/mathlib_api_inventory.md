# Mathlib API inventory — Wall 1/2 relevant (standing note)

Pin: Mathlib `d13f23b7`, Lean v4.34.1. Source tree
`~/workspace/mathlib4`. Method 2026-12-19: targeted grep in
`Mathlib/{RingTheory,NumberTheory,LinearAlgebra,FieldTheory}`
only (agents.md rule: no full-tree grep, blob clone). Absence
claims below are absence in those dirs, stated as such.
Update this file when a relevant module is found; cite it in
swarm briefs instead of re-grepping.

## Selmer group K(S,n) — EXISTS, exact sequence TODO

`Mathlib/RingTheory/DedekindDomain/SelmerGroup.lean`
- `IsDedekindDomain.selmerGroup` (line 163), notation `K⟮S, n⟯`:
  subgroup of `Kˣ/(Kˣ)^n` (written `K / n` type tag) with
  `ord_v ≡ 0 mod n` for `v ∉ S`, `S : Set (HeightOneSpectrum R)`.
- `selmerGroup.monotone` (174), `selmerGroup.valuation` (177,
  map to `S → Multiplicative (ZMod n)`), valuation kernel =
  `K⟮∅,n⟯` (183), `selmerGroup.fromUnit` (193, `Rˣ → K⟮∅,n⟯`),
  `selmerGroup.fromUnitLift` (229, injective lift
  `Rˣ/(Rˣ)^n → K⟮∅,n⟯`, needs `Fact (0 < n)`).
- Header TODOs (lines 36-41), exactly our gap: maps in
  `1 → R_Sˣ/(R_Sˣ)^n → K(S,n) → Cl_S(R)[n] → 0`, exactness,
  finiteness for global fields. No `Cl_S`, no `Cl_K[2]` 2-rank
  API anywhere in searched dirs.
- Imports: `Algebra.Group.Equiv.TypeTags`, `Data.ZMod.QuotientGroup`,
  `RingTheory.DedekindDomain.AdicValuation`,
  `Algebra.Group.Int.TypeTags` (module system, public import).

## Class group / class number — EXISTS

- `Mathlib/RingTheory/ClassGroup/Basic.lean`: `ClassGroup R`
  (90), `ClassGroup.mk` (105, from fractional-ideal units),
  `ClassGroup.mk0` (nonzero integral ideal to class),
  `ClassGroup.mk0_eq_mk0_iff`, `ClassGroup.mk_eq_one_of_coe_ideal`
  (150: class = 1 iff principal span).
- `Mathlib/NumberTheory/NumberField/ClassNumber.lean`:
  `instFintypeClassGroup` (58), `NumberField.classNumber` (64),
  `classNumber_ne_zero/pos`, `classNumber_eq_one_iff` (74:
  `= 1 ↔ IsPrincipalIdealRing (𝓞 K)`),
  `exists_ideal_in_class_of_norm_le` (77, Minkowski),
  `isPrincipalIdealRing_of_isPrincipal_of_norm_le` (108) and
  prime/bound variants (116, 144, 183, 200) — usable in
  principle for h=1 certificates, bounds far too large here.
- No S-class group, no n-torsion subgroup API for ClassGroup.

## Units / Dirichlet — EXISTS, noncomputable

`Mathlib/NumberTheory/NumberField/Units/DirichletTheorem.lean`
- `NumberField.Units.rank` (359) `= card (InfinitePlace K) - 1`.
- `NumberField.Units.fundSystem` (476): `Fin (rank K) → (𝓞 K)ˣ`,
  arbitrary lifts, noncomputable; `fundSystem_mk`,
  `logEmbedding_fundSystem`, `fun_eq_repr` (491: every unit =
  torsion × product of fundSystem powers, uniqueness form).
- `finrank_modTorsion` (457; alias `rank_modTorsion` deprecated
  2026-06-05 in this pin — note date, pin is futuristic),
  `logEmbedding`, `logEmbedding_ker` (127, kernel = torsion),
  `unitLattice`, `unitLattice_span_eq_top` (318).
- `Units/Basic.lean`: `torsion K`. `Units/Regulator.lean` exists.
- Nothing computational: no explicit fundamental units for a
  concrete field, no saturation, no unit index certificates.

## Ring of integers / discriminant / integral basis — EXISTS

- `Mathlib/NumberTheory/NumberField/Basic.lean`:
  `NumberField.RingOfIntegers` (104), scoped notation `𝓞` (108),
  `IsFractionRing (𝓞 K) K` (278), `IsIntegrallyClosed` (287),
  `integralBasis` (400, ℚ-basis from `RingOfIntegers.basis`),
  `integralBasis_apply`, `mem_span_integralBasis` (414).
  Basis is `Free.ChooseBasisIndex`-indexed, noncomputable:
  naming a concrete integral basis needs a Basis construction
  + maximality proof, no certificate API.
- `Mathlib/NumberTheory/NumberField/Discriminant/Defs.lean`:
  `NumberField.discr` (36, abbrev via `RingOfIntegers.basis`),
  `coe_discr`, `discr_ne_zero`, `discr_eq_discr` (45: any ℤ-basis
  gives discr — the usable direction for certificates),
  `discr_eq_discr_of_algEquiv/ringEquiv`. TODO line 28: FLT
  discriminant results not yet ported. `Discriminant/Basic.lean`,
  `Different.lean` also present.

## Ideal factorisation / Kummer–Dedekind — EXISTS

- `Mathlib/RingTheory/DedekindDomain/Factorization.lean`:
  `Ideal.finprod_heightOneSpectrum_factorization`,
  `FractionalIdeal.finprod_heightOneSpectrum_factorization(_principal)`,
  `Ideal.finite_factors` (85), multiplicity `val_v`.
- `Mathlib/NumberTheory/NumberField/Ideal/KummerDedekind.lean`:
  `NumberField.Ideal.primesOverSpanEquivMonicFactorsMod` (169,
  needs `¬ p ∣ exponent θ`), inertia degree = factor degree,
  ramification index = multiplicity; `exponent` (65, conductor
  norm), `exponent_eq_one_iff` (69: adjoin θ = ⊤),
  `not_dvd_exponent_iff` (72). Index/conductor is the bridge
  between Z[z] data and 𝓞 K data — relevant at p=2,269 etc.
- `Mathlib/RingTheory/DedekindDomain/AdicValuation.lean`:
  `HeightOneSpectrum.intValuation`, `.valuation` (322,
  `Valuation K ℤᵐ⁰`), uniformizer existence.

## S-integers / S-units — EXISTS, finite generation TODO

`Mathlib/RingTheory/DedekindDomain/SInteger.lean`
- `Set.integer` (65, S-integer subalgebra), `Set.unit` (108,
  S-unit subgroup of Kˣ), `unit_valuation_eq_one` (118),
  `unitEquivUnitsInteger` (124).
- Header TODOs (31-32): S-units as kernel of product map;
  finite generation + Dirichlet S-unit theorem. So ambient
  dimension `r1+r2+|S_K|` is NOT in Mathlib.

## finrank / F2 matrices — EXISTS, generic

- `Mathlib/LinearAlgebra/FiniteDimensional/Lemmas.lean`:
  `LinearMap.finrank_range_add_finrank_ker` (173).
- `Mathlib/LinearAlgebra/Matrix/Rank.lean`: `Matrix.rank`,
  `rank_eq_finrank_range_toLin`, `rank_eq_finrank_span_cols/row`,
  `rank_transpose`, `rank_mul_le`. TODO 487 on transpose lemmas.
- `Mathlib/LinearAlgebra/Matrix/Echelon/` exists (row echelon).
- No F2-specific API found in LinearAlgebra; ZMod 2 matrices are
  generic `Matrix m n (ZMod 2)`, kernel certs by decide+kernel
  on matrix identities (see drafts/wall2_selmer_bridge_design.md
  F2KernelCert). `Module.finrank` is the dimension notion.

## p-adic valuation — EXISTS; Strassman/Coleman ABSENT

- `Mathlib/NumberTheory/Padics/PadicVal/{Defs,Basic}.lean`:
  `padicValNat`, `padicValRat` (Defs, `padicValRat_def`),
  Legendre/Kummer factorial valuations. Name `padicValRat`
  confirmed present in this pin.
- No Strassman theorem, no Coleman integration, no p-adic
  Chabauty in searched dirs (grep strassman|coleman: no hits
  in NumberTheory/RingTheory/FieldTheory). Confined to
  labelled fields C1-C3 per wall2 Coleman design.

## Jacobian / Mordell–Weil / descent — ABSENT (searched dirs)

- No genus ≥2 Jacobian, no Mordell–Weil rank, no 2-descent
  sequence, no Galois cohomology descent bridge in searched
  dirs. `Jacobian` hits are Jacobian criterion for smoothness
  (`RingTheory/Smooth/Local.lean:26`, Etale/Cotangent files).
- Elliptic curves: only `NumberTheory/Height/EllipticCurve.lean`
  and `EllipticDivisibilitySequence.lean` in NumberTheory;
  no rank/Selmer API for curves found there.
- Consequence unchanged: bridges B1/B2a/B2b/B3 and C1-C3 are
  labelled obligations, not formalisation targets for H2.

## Friction footer

- Slowed: ClassGroup moved to `RingTheory/ClassGroup/Basic.lean`
  (top-level ClassGroup.lean grep empty); deprecated alias date
  2026-06-05 in pin confused currency check.
- Guessed: nothing; absence claims scoped to searched dirs.
- Rule that would help: briefs cite this inventory + date; agents
  append new finds here in their own draft, main agent merges —
  single-writer rule prevents inventory edit conflicts.
