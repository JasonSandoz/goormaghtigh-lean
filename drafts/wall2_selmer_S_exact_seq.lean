/-
  Wall 2: Fundamental short exact sequence for the S-Selmer group K⟮S, n⟯
  of a Dedekind domain, for arbitrary sets S : Set (HeightOneSpectrum R).

  Part 1 (unconditional: ANY Dedekind domain R, ANY fraction field K,
          ANY S : Set (HeightOneSpectrum R), ANY n ≥ 1):

      1 → (S.integer K)ˣ / ((S.integer K)ˣ)ⁿ → K⟮S, n⟯ → Cl_S(R)[n] → 1

  where `S.unit K ≃* (S.integer K)ˣ` (`Set.unitEquivUnitsInteger`) and
  `Cl_S(R) := ClassGroup R ⧸ sPrimeSubgroup R S`.

  Part 2 (torsion class group, including every number field K):
  - `sSubmonoid R S := R⁰ ⊓ ⨅ v ∉ S, v.asIdeal.primeCompl`
  - `isLocalization_integer_of_isTorsion`: `IsLocalization (sSubmonoid R S) (S.integer K)`
  - `isDedekindDomain_integer_of_isTorsion`: `IsDedekindDomain (S.integer K)`
  - `isFractionRing_integer_of_isTorsion`: `IsFractionRing (S.integer K) K`
  - `classGroupIntegerEquivSClassGroup`: `ClassGroup (S.integer K) ≃* SClassGroup R S`
    (via `ClassGroup.extendedHom R (S.integer K)`)
  - Exact sequence with `ClassGroup (S.integer K)[n]`:
      `1 → (S.integer K)ˣ / ((S.integer K)ˣ)ⁿ → K⟮S, n⟯ → ClassGroup (S.integer K)[n] → 1`

  Part 3 (number-field n = 2 corollaries for R = 𝓞 K):
  - `selmerSTwoEquivOfOddSClassNumber`: when `Odd (Nat.card (ClassGroup (S.integer K)))`,
      `S.unit K ⧸ (powMonoidHom 2).range ≃* K⟮S, 2⟯`
  - `selmerSTwoEquivUnitsIntegerOfOddSClassNumber`:
      `(S.integer K)ˣ ⧸ (powMonoidHom 2).range ≃* K⟮S, 2⟯`
  - `selmerSTwoEquivOfOddClassNumber`: for ANY S when `Odd (NumberField.classNumber K)`
  - `card_selmerSTwo_eq_pow_two_of_zmod2Equiv`: `Nat.card K⟮S, 2⟯ = 2 ^ k`
  - `finrank_selmerSTwo_le_of_generators`: `Module.finrank (ZMod 2) (Additive K⟮S, 2⟯) ≤ s.card`
  - `card_selmerSTwo_le_two_pow_of_generators`: `Nat.card K⟮S, 2⟯ ≤ 2 ^ s.card`.
-/

import Mathlib.RingTheory.DedekindDomain.SelmerGroup
import Mathlib.RingTheory.DedekindDomain.SInteger
import Mathlib.RingTheory.DedekindDomain.Factorization
import Mathlib.RingTheory.DedekindDomain.Dvr
import Mathlib.RingTheory.ClassGroup.Basic
import Mathlib.RingTheory.ClassGroup.ExtendedHom
import Mathlib.NumberTheory.NumberField.ClassNumber
import Mathlib.LinearAlgebra.Dimension.Finrank
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas

namespace Wall2SelmerSExactSeq

open scoped nonZeroDivisors NumberField
open IsDedekindDomain IsDedekindDomain.selmerGroup FractionalIdeal

local notation:max K "⟮" S "," n "⟯" => @selmerGroup _ _ _ K _ _ _ S n

section Part1General

variable {R : Type*} [CommRing R] [IsDedekindDomain R]
  {K : Type*} [Field K] [Algebra R K] [IsFractionRing R K]

/-- The additive `v`-adic valuation on `Kˣ` equals `-FractionalIdeal.count K v (x)`. -/
theorem toAdd_valuationOfNeZero_eq_neg_count (v : HeightOneSpectrum R) (x : Kˣ) :
    Multiplicative.toAdd (v.valuationOfNeZero x) =
      -FractionalIdeal.count K v (spanSingleton R⁰ (x : K)) := by
  have hx_eq :
      spanSingleton R⁰ (x : K) =
        spanSingleton R⁰ (algebraMap R K (IsLocalization.sec R⁰ (x : K)).snd)⁻¹ *
          ↑(Ideal.span {(IsLocalization.sec R⁰ (x : K)).fst} : Ideal R) := by
    rw [coeIdeal_span_singleton, spanSingleton_mul_spanSingleton]
    congr 1
    have hsec := IsLocalization.mk'_sec (M := R⁰) K (x : K)
    conv_lhs => rw [← hsec]
    rw [IsFractionRing.mk'_eq_div, div_eq_mul_inv, mul_comm]
  have hne : spanSingleton R⁰ (x : K) ≠ 0 :=
    spanSingleton_ne_zero_iff.mpr x.ne_zero
  rw [FractionalIdeal.count_well_defined K v hne hx_eq]
  change (-(Associates.mk v.asIdeal).count
        (Associates.mk <| Ideal.span {(IsLocalization.sec R⁰ (x : K)).fst}).factors : ℤ) -
      (-(Associates.mk v.asIdeal).count
        (Associates.mk <| Ideal.span {((IsLocalization.sec R⁰ (x : K)).snd : R)}).factors : ℤ) = _
  ring

/-- `v.valuation K x = 1` iff `FractionalIdeal.count K v (spanSingleton R⁰ x) = 0`. -/
theorem valuation_eq_one_iff_count_eq_zero (v : HeightOneSpectrum R) (x : Kˣ) :
    v.valuation K x = 1 ↔ FractionalIdeal.count K v (spanSingleton R⁰ (x : K)) = 0 := by
  rw [← v.valuationOfNeZero_eq x, ← WithZero.coe_one, WithZero.coe_inj]
  have h : v.valuationOfNeZero x = 1 ↔ Multiplicative.toAdd (v.valuationOfNeZero x) = 0 := by
    constructor
    · intro h1; rw [h1]; rfl
    · intro h0; exact Multiplicative.toAdd.injective (by simpa using h0)
  rw [h, toAdd_valuationOfNeZero_eq_neg_count, neg_eq_zero]

/-- `v.valuation K x ≤ 1` iff `0 ≤ FractionalIdeal.count K v (spanSingleton R⁰ x)`. -/
theorem valuation_le_one_iff_count_nonneg (v : HeightOneSpectrum R) (x : Kˣ) :
    v.valuation K x ≤ 1 ↔ 0 ≤ FractionalIdeal.count K v (spanSingleton R⁰ (x : K)) := by
  rw [← v.valuationOfNeZero_eq x, ← WithZero.coe_one, WithZero.coe_le_coe]
  change Multiplicative.toAdd (v.valuationOfNeZero x) ≤ 0 ↔ _
  rw [toAdd_valuationOfNeZero_eq_neg_count]
  omega

/-- Membership in `K⟮S, n⟯` implies `n ∣ count K v (x)` for all `v ∉ S`. -/
theorem dvd_count_of_mem_selmerGroup {S : Set (HeightOneSpectrum R)} {n : ℕ} {x : Kˣ}
    (hx : (QuotientGroup.mk x : Kˣ ⧸ (powMonoidHom n : Kˣ →* Kˣ).range) ∈ K⟮S, n⟯)
    {v : HeightOneSpectrum R} (hv : v ∉ S) :
    (n : ℤ) ∣ FractionalIdeal.count K v (spanSingleton R⁰ (x : K)) := by
  have hval := hx v hv
  have h1 : (Int.quotientZMultiplesNatEquivZMod n)
      (QuotientAddGroup.mk (Multiplicative.toAdd (v.valuationOfNeZero x))) = 0 := by
    have hv' : Multiplicative.toAdd (v.valuationOfNeZeroMod n (QuotientGroup.mk x)) = 0 := by
      rw [hval]; rfl
    exact hv'
  have h2 : (QuotientAddGroup.mk (Multiplicative.toAdd (v.valuationOfNeZero x)) :
      ℤ ⧸ AddSubgroup.zmultiples (n : ℤ)) = 0 :=
    (Int.quotientZMultiplesNatEquivZMod n).injective (by simpa using h1)
  rw [QuotientAddGroup.eq_zero_iff, AddSubgroup.mem_zmultiples_iff] at h2
  rcases h2 with ⟨k, hk⟩
  rw [toAdd_valuationOfNeZero_eq_neg_count, smul_eq_mul] at hk
  refine ⟨-k, ?_⟩
  linarith [hk]

/-- Converse: if `n ∣ count K v (x)` for all `v ∉ S`, then `[x] ∈ K⟮S, n⟯`. -/
theorem mem_selmerGroup_of_dvd_count {S : Set (HeightOneSpectrum R)} {n : ℕ} {x : Kˣ}
    (h : ∀ v ∉ S, (n : ℤ) ∣ FractionalIdeal.count K v (spanSingleton R⁰ (x : K))) :
    (QuotientGroup.mk x : Kˣ ⧸ (powMonoidHom n : Kˣ →* Kˣ).range) ∈ K⟮S, n⟯ := by
  intro v hv
  rcases h v hv with ⟨k, hk⟩
  have hmem : Multiplicative.toAdd (v.valuationOfNeZero x) ∈
      AddSubgroup.zmultiples (n : ℤ) := by
    rw [AddSubgroup.mem_zmultiples_iff]
    refine ⟨-k, ?_⟩
    rw [toAdd_valuationOfNeZero_eq_neg_count, hk]
    ring
  have hq : (QuotientAddGroup.mk (Multiplicative.toAdd (v.valuationOfNeZero x)) :
      ℤ ⧸ AddSubgroup.zmultiples (n : ℤ)) = 0 :=
    (QuotientAddGroup.eq_zero_iff _).mpr hmem
  change Multiplicative.ofAdd ((Int.quotientZMultiplesNatEquivZMod n)
      (QuotientAddGroup.mk (Multiplicative.toAdd (v.valuationOfNeZero x)))) = 1
  rw [hq, map_zero]
  rfl

/-- Two invertible fractional ideals with the same count at every height-one prime are equal. -/
theorem fractionalIdeal_unit_ext_count {I J : (FractionalIdeal R⁰ K)ˣ}
    (h : ∀ v : HeightOneSpectrum R,
      FractionalIdeal.count K v (I : FractionalIdeal R⁰ K) =
        FractionalIdeal.count K v (J : FractionalIdeal R⁰ K)) :
    I = J := by
  apply Units.ext
  rw [← FractionalIdeal.finprod_heightOneSpectrum_factorization' K (I := (I : FractionalIdeal R⁰ K))
        I.ne_zero,
      ← FractionalIdeal.finprod_heightOneSpectrum_factorization' K (I := (J : FractionalIdeal R⁰ K))
        J.ne_zero]
  apply finprod_congr
  intro v
  rw [h v]

/-- Construct an invertible fractional ideal from a cofinitely zero exponent function. -/
noncomputable def fracIdealOfExps (exps : HeightOneSpectrum R → ℤ)
    (hfin : ∀ᶠ v : HeightOneSpectrum R in Filter.cofinite, exps v = 0) :
    (FractionalIdeal R⁰ K)ˣ :=
  Units.mk0 (∏ᶠ v : HeightOneSpectrum R, (v.asIdeal : FractionalIdeal R⁰ K) ^ exps v) <| by
    classical
    have hsup : (Function.mulSupport fun v : HeightOneSpectrum R =>
        (v.asIdeal : FractionalIdeal R⁰ K) ^ exps v).Finite := by
      refine hfin.subset ?_
      intro v hv h0
      have hv0 : exps v = 0 := h0
      exact hv (by simp [hv0])
    rw [finprod_eq_finsetProd_of_mulSupport_subset
        (fun v : HeightOneSpectrum R => (v.asIdeal : FractionalIdeal R⁰ K) ^ exps v)
        (s := hsup.toFinset)
        (fun v hv => hsup.mem_toFinset.mpr hv)]
    exact Finset.prod_ne_zero_iff.mpr fun v _ =>
      zpow_ne_zero _ (coeIdeal_ne_zero.mpr v.ne_bot)

@[simp]
theorem count_fracIdealOfExps (exps : HeightOneSpectrum R → ℤ)
    (hfin : ∀ᶠ v : HeightOneSpectrum R in Filter.cofinite, exps v = 0)
    (v : HeightOneSpectrum R) :
    FractionalIdeal.count K v (fracIdealOfExps (K := K) exps hfin : FractionalIdeal R⁰ K) =
      exps v :=
  FractionalIdeal.count_finprod K v exps hfin

/-- The subgroup of `ClassGroup R` generated by the classes of primes in `S`. -/
noncomputable def sPrimeSubgroup (R : Type*) [CommRing R] [IsDedekindDomain R]
    (S : Set (HeightOneSpectrum R)) : Subgroup (ClassGroup R) :=
  Subgroup.closure
    {c : ClassGroup R | ∃ v ∈ S,
      c = ClassGroup.mk0 ⟨v.asIdeal, mem_nonZeroDivisors_iff_ne_zero.mpr v.ne_bot⟩}

/-- The `S`-class group `Cl_S(R) := Cl(R) ⧸ ⟨S⟩`. -/
abbrev SClassGroup (R : Type*) [CommRing R] [IsDedekindDomain R]
    (S : Set (HeightOneSpectrum R)) :=
  ClassGroup R ⧸ sPrimeSubgroup R S

/-- A fractional ideal supported strictly inside `S` has class in `sPrimeSubgroup R S`. -/
theorem classGroup_mk_mem_sPrimeSubgroup_of_support_subset
    {S : Set (HeightOneSpectrum R)} {I : (FractionalIdeal R⁰ K)ˣ}
    (hI : ∀ v ∉ S, FractionalIdeal.count K v (I : FractionalIdeal R⁰ K) = 0) :
    ClassGroup.mk K I ∈ sPrimeSubgroup R S := by
  classical
  have hfin : ∀ᶠ v : HeightOneSpectrum R in Filter.cofinite,
      FractionalIdeal.count K v (I : FractionalIdeal R⁰ K) = 0 :=
    FractionalIdeal.finite_factors (I : FractionalIdeal R⁰ K)
  have hsup : (Function.mulSupport fun v : HeightOneSpectrum R =>
      (v.asIdeal : FractionalIdeal R⁰ K) ^
        FractionalIdeal.count K v (I : FractionalIdeal R⁰ K)).Finite := by
    refine hfin.subset ?_
    intro v hv h0
    have hv0 : FractionalIdeal.count K v (I : FractionalIdeal R⁰ K) = 0 := h0
    exact hv (by simp [hv0])
  let vu (v : HeightOneSpectrum R) : (FractionalIdeal R⁰ K)ˣ :=
    FractionalIdeal.mk0 K ⟨v.asIdeal, mem_nonZeroDivisors_iff_ne_zero.mpr v.ne_bot⟩
  have hIeq : I = ∏ v ∈ hsup.toFinset,
      (vu v) ^ FractionalIdeal.count K v (I : FractionalIdeal R⁰ K) := by
    apply Units.ext
    calc (I : FractionalIdeal R⁰ K)
        = ∏ᶠ v : HeightOneSpectrum R,
            (v.asIdeal : FractionalIdeal R⁰ K) ^
              FractionalIdeal.count K v (I : FractionalIdeal R⁰ K) :=
          (FractionalIdeal.finprod_heightOneSpectrum_factorization' K
            (I := (I : FractionalIdeal R⁰ K)) I.ne_zero).symm
      _ = ∏ v ∈ hsup.toFinset,
            (v.asIdeal : FractionalIdeal R⁰ K) ^
              FractionalIdeal.count K v (I : FractionalIdeal R⁰ K) :=
          finprod_eq_finsetProd_of_mulSupport_subset
            (fun v : HeightOneSpectrum R =>
              (v.asIdeal : FractionalIdeal R⁰ K) ^
                FractionalIdeal.count K v (I : FractionalIdeal R⁰ K))
            (s := hsup.toFinset)
            (fun v hv => hsup.mem_toFinset.mpr hv)
      _ = ((∏ v ∈ hsup.toFinset,
            (vu v) ^ FractionalIdeal.count K v (I : FractionalIdeal R⁰ K) :
              (FractionalIdeal R⁰ K)ˣ) : FractionalIdeal R⁰ K) := by
          change _ = (Units.coeHom (FractionalIdeal R⁰ K)) (∏ v ∈ hsup.toFinset,
            (vu v) ^ FractionalIdeal.count K v (I : FractionalIdeal R⁰ K))
          rw [map_prod]
          refine Finset.prod_congr rfl fun v _ => ?_
          simp [vu, Units.coeHom_apply, map_zpow]
  rw [hIeq, map_prod]
  refine Subgroup.prod_mem _ fun v hv => ?_
  have hvS : v ∈ S := by
    by_contra hvnot
    have hmem := hsup.mem_toFinset.mp hv
    exact hmem (by simp [hI v hvnot])
  rw [map_zpow]
  refine Subgroup.zpow_mem _ ?_ _
  refine Subgroup.subset_closure ?_
  refine ⟨v, hvS, ?_⟩
  exact ClassGroup.mk_mk0 K ⟨v.asIdeal, mem_nonZeroDivisors_iff_ne_zero.mpr v.ne_bot⟩

/-- Every element of `sPrimeSubgroup R S` is represented by a fractional ideal supported in `S`. -/
theorem exists_rep_of_mem_sPrimeSubgroup {S : Set (HeightOneSpectrum R)} {c : ClassGroup R}
    (hc : c ∈ sPrimeSubgroup R S) :
    ∃ I : (FractionalIdeal R⁰ K)ˣ,
      (∀ v ∉ S, FractionalIdeal.count K v (I : FractionalIdeal R⁰ K) = 0) ∧
        ClassGroup.mk K I = c := by
  refine Subgroup.closure_induction ?_ ?_ ?_ ?_ hc
  · rintro _ ⟨v, hvS, rfl⟩
    refine ⟨FractionalIdeal.mk0 K ⟨v.asIdeal, mem_nonZeroDivisors_iff_ne_zero.mpr v.ne_bot⟩,
      ?_, ClassGroup.mk_mk0 K _⟩
    intro w hw
    have hwv : v ≠ w := fun h => hw (h ▸ hvS)
    exact FractionalIdeal.count_maximal_coprime K w hwv
  · refine ⟨1, fun v _ => FractionalIdeal.count_one K v, map_one _⟩
  · rintro _ _ _ _ ⟨I, hI, rfl⟩ ⟨J, hJ, rfl⟩
    refine ⟨I * J, fun v hv => ?_, map_mul _ _ _⟩
    rw [Units.val_mul, FractionalIdeal.count_mul K v I.ne_zero J.ne_zero, hI v hv, hJ v hv, add_zero]
  · rintro _ _ ⟨I, hI, rfl⟩
    refine ⟨I⁻¹, fun v hv => ?_, map_inv _ _⟩
    rw [Units.val_inv_eq_inv_val, FractionalIdeal.count_inv K v, hI v hv, neg_zero]

/-- A fractional ideal has trivial class in `Cl_S(R)` iff its counts outside `S` agree with
    those of a principal fractional ideal `(y)`. -/
theorem mk_eq_one_in_sClassGroup_iff {S : Set (HeightOneSpectrum R)}
    {J : (FractionalIdeal R⁰ K)ˣ} :
    (QuotientGroup.mk (ClassGroup.mk K J) : SClassGroup R S) = 1 ↔
      ∃ y : Kˣ, ∀ v ∉ S,
        FractionalIdeal.count K v (J : FractionalIdeal R⁰ K) =
          FractionalIdeal.count K v (spanSingleton R⁰ (y : K)) := by
  rw [QuotientGroup.eq_one_iff]
  constructor
  · intro hJ
    obtain ⟨I, hIsup, hIeq⟩ := exists_rep_of_mem_sPrimeSubgroup (K := K) hJ
    have h1 : ClassGroup.mk K (J * I⁻¹) = 1 := by
      rw [map_mul, map_inv, hIeq, mul_inv_cancel]
    rw [ClassGroup.mk_eq_one_iff] at h1
    obtain ⟨y, hy⟩ := @Submodule.IsPrincipal.principal _ _ _ _ _ _ h1
    have hspan : ((J * I⁻¹ : (FractionalIdeal R⁰ K)ˣ) : FractionalIdeal R⁰ K) =
        spanSingleton R⁰ y := by
      apply Subtype.coe_injective
      simp only [val_eq_coe, hy, coe_spanSingleton]
    have hy0 : y ≠ 0 := by
      intro h0
      apply (J * I⁻¹).ne_zero
      simp [hspan, h0]
    refine ⟨Units.mk0 y hy0, fun v hv => ?_⟩
    have hc := congrArg (FractionalIdeal.count K v) hspan
    rw [Units.val_mul, FractionalIdeal.count_mul K v J.ne_zero I⁻¹.ne_zero,
        Units.val_inv_eq_inv_val, FractionalIdeal.count_inv K v, hIsup v hv, neg_zero,
        add_zero] at hc
    exact hc
  · rintro ⟨y, hy⟩
    let I := J * (toPrincipalIdeal R K y)⁻¹
    have hIsup : ∀ v ∉ S, FractionalIdeal.count K v (I : FractionalIdeal R⁰ K) = 0 := by
      intro v hv
      change FractionalIdeal.count K v ((J * (toPrincipalIdeal R K y)⁻¹ :
        (FractionalIdeal R⁰ K)ˣ) : FractionalIdeal R⁰ K) = 0
      rw [Units.val_mul, FractionalIdeal.count_mul K v J.ne_zero (toPrincipalIdeal R K y)⁻¹.ne_zero,
          Units.val_inv_eq_inv_val, FractionalIdeal.count_inv K v, coe_toPrincipalIdeal,
          hy v hv, add_neg_cancel]
    have hmem := classGroup_mk_mem_sPrimeSubgroup_of_support_subset hIsup
    have hJI : ClassGroup.mk K I = ClassGroup.mk K J := by
      dsimp only [I]
      rw [map_mul, map_inv,
          show ClassGroup.mk K (toPrincipalIdeal R K y) = 1 from
            ClassGroup.mk_eq_one_iff.mpr ⟨⟨(y : K), by simp⟩⟩,
          inv_one, mul_one]
    rwa [← hJI]

/-- The natural homomorphism from `S`-units `S.unit K` to `K⟮S, n⟯`. -/
def fromSUnit {S : Set (HeightOneSpectrum R)} {n : ℕ} :
    S.unit K →* K⟮S, n⟯ where
  toFun u :=
    ⟨QuotientGroup.mk u.1, mem_selmerGroup_of_dvd_count fun v hv => by
      rw [(valuation_eq_one_iff_count_eq_zero v u.1).mp (u.2 v hv)]
      exact dvd_zero _⟩
  map_one' := rfl
  map_mul' _ _ := rfl

/-- The kernel of `fromSUnit : S.unit K →* K⟮S, n⟯` is `(S.unit K)ⁿ`. -/
theorem fromSUnit_ker {S : Set (HeightOneSpectrum R)} {n : ℕ} [hn : Fact (0 < n)] :
    (fromSUnit (R := R) (K := K) (S := S) (n := n)).ker =
      (powMonoidHom n : S.unit K →* S.unit K).range := by
  ext ⟨u, hu⟩
  constructor
  · intro hker
    have hq1 : (QuotientGroup.mk u : Kˣ ⧸ (powMonoidHom n : Kˣ →* Kˣ).range) = 1 :=
      congrArg Subtype.val hker
    rw [QuotientGroup.eq_one_iff] at hq1
    rcases hq1 with ⟨y, hy⟩
    change y ^ n = u at hy
    have hyS : y ∈ S.unit K := by
      intro v hv
      rw [valuation_eq_one_iff_count_eq_zero]
      have h0 : FractionalIdeal.count K v (spanSingleton R⁰ (u : K)) = 0 :=
        (valuation_eq_one_iff_count_eq_zero v u).mp (hu v hv)
      have hpow : (n : ℤ) * FractionalIdeal.count K v (spanSingleton R⁰ (y : K)) = 0 := by
        rw [← FractionalIdeal.count_pow K v n, spanSingleton_pow, ← Units.val_pow_eq_pow_val,
            hy, h0]
      exact (mul_eq_zero.mp hpow).resolve_left (Nat.cast_ne_zero.mpr hn.out.ne')
    exact ⟨⟨y, hyS⟩, Subtype.ext hy⟩
  · rintro ⟨⟨y, hy⟩, hpow⟩
    have hyeq : y ^ n = u := congrArg Subtype.val hpow
    apply Subtype.ext
    change (QuotientGroup.mk u : Kˣ ⧸ (powMonoidHom n : Kˣ →* Kˣ).range) = 1
    rw [QuotientGroup.eq_one_iff]
    exact ⟨y, hyeq⟩

/-- The injection `(S.unit K) / (S.unit K)ⁿ →* K⟮S, n⟯`. -/
noncomputable def fromSUnitLift {S : Set (HeightOneSpectrum R)} {n : ℕ} [Fact (0 < n)] :
    S.unit K ⧸ (powMonoidHom n : S.unit K →* S.unit K).range →* K⟮S, n⟯ :=
  QuotientGroup.lift (powMonoidHom n : S.unit K →* S.unit K).range
    (fromSUnit (R := R) (K := K) (S := S) (n := n))
    (by rw [← fromSUnit_ker (R := R) (K := K) (S := S) (n := n)])

theorem fromSUnitLift_injective {S : Set (HeightOneSpectrum R)} {n : ℕ} [Fact (0 < n)] :
    Function.Injective (fromSUnitLift (R := R) (K := K) (S := S) (n := n)) := by
  rw [← MonoidHom.ker_eq_bot_iff, eq_bot_iff]
  intro q hq
  obtain ⟨u, rfl⟩ := QuotientGroup.mk_surjective q
  change fromSUnit u = 1 at hq
  have hu : u ∈ (powMonoidHom n : S.unit K →* S.unit K).range := by
    rw [← fromSUnit_ker (R := R) (K := K) (S := S) (n := n)]
    exact hq
  rw [Subgroup.mem_bot]
  exact (QuotientGroup.eq_one_iff u).mpr hu

/-- Canonical equivalence `(S.integer K)ˣ / ((S.integer K)ˣ)ⁿ ≃* S.unit K / (S.unit K)ⁿ`. -/
noncomputable def unitsIntegerQuotEquivSUnitQuot
    (S : Set (HeightOneSpectrum R)) (n : ℕ) :
    (S.integer K)ˣ ⧸ (powMonoidHom n : (S.integer K)ˣ →* (S.integer K)ˣ).range ≃*
      S.unit K ⧸ (powMonoidHom n : S.unit K →* S.unit K).range :=
  QuotientGroup.congr
    (powMonoidHom n : (S.integer K)ˣ →* (S.integer K)ˣ).range
    (powMonoidHom n : S.unit K →* S.unit K).range
    (S.unitEquivUnitsInteger K).symm
    (by
      ext u
      constructor
      · rintro ⟨_, ⟨w, rfl⟩, rfl⟩
        exact ⟨(S.unitEquivUnitsInteger K).symm w, by
          change ((S.unitEquivUnitsInteger K).symm w) ^ n = (S.unitEquivUnitsInteger K).symm (w ^ n)
          exact (map_pow _ _ _).symm⟩
      · rintro ⟨w, rfl⟩
        refine ⟨(S.unitEquivUnitsInteger K w) ^ n, ⟨S.unitEquivUnitsInteger K w, rfl⟩, ?_⟩
        change (S.unitEquivUnitsInteger K).symm ((S.unitEquivUnitsInteger K w) ^ n) = w ^ n
        rw [map_pow, MulEquiv.symm_apply_apply])

/-- The induced injection `(S.integer K)ˣ / ((S.integer K)ˣ)ⁿ →* K⟮S, n⟯`. -/
noncomputable def fromUnitsIntegerLift {S : Set (HeightOneSpectrum R)} {n : ℕ} [Fact (0 < n)] :
    (S.integer K)ˣ ⧸ (powMonoidHom n : (S.integer K)ˣ →* (S.integer K)ˣ).range →* K⟮S, n⟯ :=
  (fromSUnitLift (R := R) (K := K) (S := S) (n := n)).comp
    (unitsIntegerQuotEquivSUnitQuot (R := R) (K := K) S n).toMonoidHom

theorem fromUnitsIntegerLift_injective {S : Set (HeightOneSpectrum R)} {n : ℕ} [Fact (0 < n)] :
    Function.Injective (fromUnitsIntegerLift (R := R) (K := K) (S := S) (n := n)) :=
  fromSUnitLift_injective.comp (MulEquiv.injective _)

/-- The subgroup of `Kˣ` mapping into `K⟮S, n⟯`. -/
def sSelmerPreimage (S : Set (HeightOneSpectrum R)) (n : ℕ) : Subgroup Kˣ :=
  K⟮S, n⟯.comap (QuotientGroup.mk' (powMonoidHom n : Kˣ →* Kˣ).range)

/-- The canonical fractional ideal `∏_{v ∉ S} v ^ (count K v (x) / n)`. -/
noncomputable def sRootIdeal (S : Set (HeightOneSpectrum R)) (n : ℕ) (x : Kˣ) :
    (FractionalIdeal R⁰ K)ˣ :=
  letI := Classical.propDecidable
  fracIdealOfExps
    (fun v => if v ∈ S then 0 else FractionalIdeal.count K v (spanSingleton R⁰ (x : K)) / (n : ℤ))
    (by
      filter_upwards [FractionalIdeal.finite_factors (spanSingleton R⁰ (x : K))] with v hv
      simp [hv])

theorem count_sRootIdeal (S : Set (HeightOneSpectrum R)) (n : ℕ) (x : Kˣ)
    (v : HeightOneSpectrum R) [Decidable (v ∈ S)] :
    FractionalIdeal.count K v (sRootIdeal (R := R) (K := K) S n x : FractionalIdeal R⁰ K) =
      if v ∈ S then 0 else FractionalIdeal.count K v (spanSingleton R⁰ (x : K)) / (n : ℤ) := by
  letI := Classical.propDecidable
  have h := count_fracIdealOfExps (R := R) (K := K)
    (fun w => if w ∈ S then 0 else FractionalIdeal.count K w (spanSingleton R⁰ (x : K)) / (n : ℤ))
    (by
      filter_upwards [FractionalIdeal.finite_factors (spanSingleton R⁰ (x : K))] with w hw
      simp [hw]) v
  have heq : FractionalIdeal.count K v
      (sRootIdeal (R := R) (K := K) S n x : FractionalIdeal R⁰ K) =
      if v ∈ S then 0 else FractionalIdeal.count K v (spanSingleton R⁰ (x : K)) / (n : ℤ) := by
    exact h
  rw [heq]
  by_cases hv : v ∈ S <;> simp [hv]

/-- The homomorphism `sSelmerPreimage S n →* SClassGroup R S`. -/
noncomputable def toSClassGroupPre (S : Set (HeightOneSpectrum R)) {n : ℕ} (hn : 0 < n) :
    sSelmerPreimage (R := R) (K := K) S n →* SClassGroup R S where
  toFun x := QuotientGroup.mk (ClassGroup.mk K (sRootIdeal (R := R) (K := K) S n x.1))
  map_one' := by
    have h1 : sRootIdeal (R := R) (K := K) S n 1 = 1 := by
      apply fractionalIdeal_unit_ext_count
      intro v
      classical
      rw [count_sRootIdeal, Units.val_one, spanSingleton_one, FractionalIdeal.count_one,
          Units.val_one, FractionalIdeal.count_one]
      simp
    change (QuotientGroup.mk (ClassGroup.mk K (sRootIdeal (R := R) (K := K) S n 1)) :
      SClassGroup R S) = 1
    rw [h1, map_one, QuotientGroup.mk_one]
  map_mul' x y := by
    have hmul : sRootIdeal (R := R) (K := K) S n (x.1 * y.1) =
        sRootIdeal (R := R) (K := K) S n x.1 * sRootIdeal (R := R) (K := K) S n y.1 := by
      apply fractionalIdeal_unit_ext_count
      intro v
      classical
      rw [Units.val_mul, FractionalIdeal.count_mul K v (sRootIdeal S n x.1).ne_zero
            (sRootIdeal S n y.1).ne_zero,
          count_sRootIdeal, count_sRootIdeal, count_sRootIdeal]
      by_cases hv : v ∈ S
      · simp [hv]
      · simp only [hv, ite_false]
        have hx := dvd_count_of_mem_selmerGroup x.2 hv
        have hy := dvd_count_of_mem_selmerGroup y.2 hv
        rw [Units.val_mul, ← spanSingleton_mul_spanSingleton,
            FractionalIdeal.count_mul K v
              (spanSingleton_ne_zero_iff.mpr x.1.ne_zero)
              (spanSingleton_ne_zero_iff.mpr y.1.ne_zero)]
        rcases hx with ⟨a, ha⟩
        rcases hy with ⟨b, hb⟩
        have hn0 : (n : ℤ) ≠ 0 := Nat.cast_ne_zero.mpr hn.ne'
        rw [ha, hb, ← mul_add, Int.mul_ediv_cancel_left _ hn0,
            Int.mul_ediv_cancel_left _ hn0, Int.mul_ediv_cancel_left _ hn0]
    change QuotientGroup.mk (ClassGroup.mk K (sRootIdeal S n (x.1 * y.1))) = _
    rw [hmul, map_mul, QuotientGroup.mk_mul]

private def sSelmerProj (S : Set (HeightOneSpectrum R)) (n : ℕ) :
    sSelmerPreimage (R := R) (K := K) S n →* K⟮S, n⟯ where
  toFun x := ⟨QuotientGroup.mk x.1, x.2⟩
  map_one' := rfl
  map_mul' _ _ := rfl

private theorem sSelmerProj_surjective (S : Set (HeightOneSpectrum R)) (n : ℕ) :
    Function.Surjective (sSelmerProj (R := R) (K := K) S n) := by
  rintro ⟨q, hq⟩
  obtain ⟨x, rfl⟩ := QuotientGroup.mk_surjective q
  exact ⟨⟨x, hq⟩, rfl⟩

private theorem sSelmerProj_ker_le (S : Set (HeightOneSpectrum R)) {n : ℕ} (hn : 0 < n) :
    (sSelmerProj (R := R) (K := K) S n).ker ≤ (toSClassGroupPre (R := R) (K := K) S hn).ker := by
  intro ⟨x, hx⟩ hxk
  have hq1 : (QuotientGroup.mk x : Kˣ ⧸ (powMonoidHom n : Kˣ →* Kˣ).range) = 1 :=
    congrArg Subtype.val hxk
  rw [QuotientGroup.eq_one_iff] at hq1
  rcases hq1 with ⟨y, hy⟩
  change y ^ n = x at hy
  change (QuotientGroup.mk (ClassGroup.mk K (sRootIdeal (R := R) (K := K) S n x)) :
    SClassGroup R S) = 1
  rw [mk_eq_one_in_sClassGroup_iff]
  refine ⟨y, fun v hv => ?_⟩
  classical
  rw [count_sRootIdeal, if_neg hv, ← hy, Units.val_pow_eq_pow_val, ← spanSingleton_pow,
      FractionalIdeal.count_pow]
  exact Int.mul_ediv_cancel_left _ (Nat.cast_ne_zero.mpr hn.ne')

/-- The connecting homomorphism `K⟮S, n⟯ →* Cl_S(R)` in the fundamental
    exact sequence `1 → (S.integer K)ˣ / ((S.integer K)ˣ)ⁿ → K⟮S, n⟯ → Cl_S(R)[n] → 1`. -/
noncomputable def toSClassGroup {S : Set (HeightOneSpectrum R)} {n : ℕ} [hn : Fact (0 < n)] :
    K⟮S, n⟯ →* SClassGroup R S :=
  (QuotientGroup.lift (sSelmerProj (R := R) (K := K) S n).ker
    (toSClassGroupPre (R := R) (K := K) S hn.out)
    (sSelmerProj_ker_le S hn.out)).comp
    (QuotientGroup.quotientKerEquivOfSurjective
      (sSelmerProj (R := R) (K := K) S n)
      (sSelmerProj_surjective S n)).symm.toMonoidHom

theorem toSClassGroup_mk {S : Set (HeightOneSpectrum R)} {n : ℕ} [hn : Fact (0 < n)]
    {x : Kˣ} (hx : (QuotientGroup.mk x : Kˣ ⧸ (powMonoidHom n : Kˣ →* Kˣ).range) ∈ K⟮S, n⟯) :
    toSClassGroup (R := R) (K := K) (S := S) (n := n) ⟨QuotientGroup.mk x, hx⟩ =
      QuotientGroup.mk (ClassGroup.mk K (sRootIdeal (R := R) (K := K) S n x)) := by
  unfold toSClassGroup
  have heq :
      (QuotientGroup.quotientKerEquivOfSurjective
        (sSelmerProj (R := R) (K := K) S n) (sSelmerProj_surjective S n)).symm
        ⟨QuotientGroup.mk x, hx⟩ = QuotientGroup.mk ⟨x, hx⟩ := by
    apply (QuotientGroup.quotientKerEquivOfSurjective
      (sSelmerProj (R := R) (K := K) S n) (sSelmerProj_surjective S n)).injective
    rw [MulEquiv.apply_symm_apply]
    rfl
  rw [MonoidHom.comp_apply, MulEquiv.coe_toMonoidHom, heq, QuotientGroup.lift_mk]
  rfl

/-- The image of `toSClassGroup` lands in the `n`-torsion subgroup `Cl_S(R)[n]`. -/
theorem toSClassGroup_pow_eq_one {S : Set (HeightOneSpectrum R)} {n : ℕ} [Fact (0 < n)]
    (x : K⟮S, n⟯) :
    (toSClassGroup (R := R) (K := K) (S := S) (n := n) x) ^ n = 1 := by
  rcases x with ⟨q, hq⟩
  obtain ⟨k, rfl⟩ := QuotientGroup.mk_surjective q
  rw [toSClassGroup_mk hq, ← QuotientGroup.mk_pow, ← map_pow, mk_eq_one_in_sClassGroup_iff]
  refine ⟨k, fun v hv => ?_⟩
  classical
  rw [Units.val_pow_eq_pow_val, FractionalIdeal.count_pow, count_sRootIdeal, if_neg hv]
  exact Int.mul_ediv_cancel' (dvd_count_of_mem_selmerGroup hq hv)

/-- Exactness at `K⟮S, n⟯`: `toSClassGroup x = 1 ↔ x ∈ fromSUnit.range`. -/
theorem toSClassGroup_eq_one_iff {S : Set (HeightOneSpectrum R)} {n : ℕ} [hn : Fact (0 < n)]
    (x : K⟮S, n⟯) :
    toSClassGroup (R := R) (K := K) (S := S) (n := n) x = 1 ↔
      x ∈ (fromSUnit (R := R) (K := K) (S := S) (n := n)).range := by
  constructor
  · intro hx1
    rcases x with ⟨q, hq⟩
    obtain ⟨k, rfl⟩ := QuotientGroup.mk_surjective q
    rw [toSClassGroup_mk hq, mk_eq_one_in_sClassGroup_iff] at hx1
    rcases hx1 with ⟨y, hy⟩
    let u : Kˣ := k * (y ^ n)⁻¹
    have huS : u ∈ S.unit K := by
      intro v hv
      rw [valuation_eq_one_iff_count_eq_zero]
      have hyv := hy v hv
      classical
      rw [count_sRootIdeal, if_neg hv] at hyv
      have hk_eq : FractionalIdeal.count K v (spanSingleton R⁰ (k : K)) =
          (n : ℤ) * FractionalIdeal.count K v (spanSingleton R⁰ (y : K)) := by
        rw [← hyv]
        exact (Int.mul_ediv_cancel' (dvd_count_of_mem_selmerGroup hq hv)).symm
      dsimp only [u]
      rw [Units.val_mul, ← spanSingleton_mul_spanSingleton,
          FractionalIdeal.count_mul K v
            (spanSingleton_ne_zero_iff.mpr k.ne_zero)
            (spanSingleton_ne_zero_iff.mpr (y ^ n)⁻¹.ne_zero),
          Units.val_inv_eq_inv_val, ← spanSingleton_inv, FractionalIdeal.count_inv K v,
          Units.val_pow_eq_pow_val, ← spanSingleton_pow, FractionalIdeal.count_pow, hk_eq,
          add_neg_cancel]
    refine ⟨⟨u, huS⟩, Subtype.ext ?_⟩
    change (QuotientGroup.mk u : Kˣ ⧸ (powMonoidHom n : Kˣ →* Kˣ).range) = QuotientGroup.mk k
    rw [QuotientGroup.eq]
    refine ⟨y, ?_⟩
    change y ^ n = u⁻¹ * k
    dsimp only [u]
    rw [mul_inv_rev, inv_inv, mul_assoc, inv_mul_cancel, mul_one]
  · rintro ⟨⟨u, huS⟩, rfl⟩
    have hmem := (fromSUnit (R := R) (K := K) (S := S) (n := n) ⟨u, huS⟩).2
    rw [show fromSUnit ⟨u, huS⟩ = ⟨QuotientGroup.mk u, hmem⟩ from rfl,
        toSClassGroup_mk hmem, mk_eq_one_in_sClassGroup_iff]
    refine ⟨1, fun v hv => ?_⟩
    classical
    rw [count_sRootIdeal, if_neg hv,
        (valuation_eq_one_iff_count_eq_zero v u).mp (huS v hv),
        Int.zero_ediv, Units.val_one, spanSingleton_one, FractionalIdeal.count_one]

/-- `toSClassGroup.ker = fromSUnitLift.range`. -/
theorem toSClassGroup_ker_eq_fromSUnitLift_range {S : Set (HeightOneSpectrum R)} {n : ℕ}
    [Fact (0 < n)] :
    (toSClassGroup (R := R) (K := K) (S := S) (n := n)).ker =
      (fromSUnitLift (R := R) (K := K) (S := S) (n := n)).range := by
  ext x
  rw [MonoidHom.mem_ker, toSClassGroup_eq_one_iff]
  constructor
  · rintro ⟨u, rfl⟩
    exact ⟨QuotientGroup.mk u, rfl⟩
  · rintro ⟨q, rfl⟩
    obtain ⟨u, rfl⟩ := QuotientGroup.mk_surjective q
    exact ⟨u, rfl⟩

/-- `toSClassGroup.ker = fromUnitsIntegerLift.range`. -/
theorem toSClassGroup_ker_eq_fromUnitsIntegerLift_range {S : Set (HeightOneSpectrum R)} {n : ℕ}
    [Fact (0 < n)] :
    (toSClassGroup (R := R) (K := K) (S := S) (n := n)).ker =
      (fromUnitsIntegerLift (R := R) (K := K) (S := S) (n := n)).range := by
  rw [toSClassGroup_ker_eq_fromSUnitLift_range]
  ext x
  constructor
  · rintro ⟨q, rfl⟩
    refine ⟨(unitsIntegerQuotEquivSUnitQuot (R := R) (K := K) S n).symm q, ?_⟩
    change fromSUnitLift (unitsIntegerQuotEquivSUnitQuot S n
      ((unitsIntegerQuotEquivSUnitQuot S n).symm q)) = fromSUnitLift q
    rw [MulEquiv.apply_symm_apply]
  · rintro ⟨q, rfl⟩
    exact ⟨unitsIntegerQuotEquivSUnitQuot S n q, rfl⟩

/-- Surjectivity onto the `n`-torsion subgroup `Cl_S(R)[n]`. -/
theorem toSClassGroup_surjective_torsion {S : Set (HeightOneSpectrum R)} {n : ℕ} [hn : Fact (0 < n)]
    (c : SClassGroup R S) (hc : c ^ n = 1) :
    ∃ x : K⟮S, n⟯, toSClassGroup (R := R) (K := K) (S := S) (n := n) x = c := by
  obtain ⟨c₀, rfl⟩ := QuotientGroup.mk_surjective c
  revert hc
  refine ClassGroup.induction (R := R) K (fun J hc => ?_) c₀
  rw [← QuotientGroup.mk_pow, ← map_pow, mk_eq_one_in_sClassGroup_iff] at hc
  rcases hc with ⟨k, hk⟩
  have hdvd : ∀ v ∉ S, (n : ℤ) ∣ FractionalIdeal.count K v (spanSingleton R⁰ (k : K)) := by
    intro v hv
    refine ⟨FractionalIdeal.count K v (J : FractionalIdeal R⁰ K), ?_⟩
    rw [← hk v hv, Units.val_pow_eq_pow_val, FractionalIdeal.count_pow]
  have hmem : (QuotientGroup.mk k : Kˣ ⧸ (powMonoidHom n : Kˣ →* Kˣ).range) ∈ K⟮S, n⟯ :=
    mem_selmerGroup_of_dvd_count hdvd
  refine ⟨⟨QuotientGroup.mk k, hmem⟩, ?_⟩
  rw [toSClassGroup_mk hmem]
  have hdiff : (QuotientGroup.mk (ClassGroup.mk K (sRootIdeal S n k * J⁻¹)) : SClassGroup R S) = 1 := by
    rw [mk_eq_one_in_sClassGroup_iff]
    refine ⟨1, fun v hv => ?_⟩
    classical
    rw [Units.val_mul,
        FractionalIdeal.count_mul K v (sRootIdeal S n k).ne_zero J⁻¹.ne_zero,
        Units.val_inv_eq_inv_val, FractionalIdeal.count_inv K v,
        count_sRootIdeal, if_neg hv, ← hk v hv, Units.val_pow_eq_pow_val,
        FractionalIdeal.count_pow, Int.mul_ediv_cancel_left _ (Nat.cast_ne_zero.mpr hn.out.ne'),
        add_neg_cancel, Units.val_one, spanSingleton_one, FractionalIdeal.count_one]
  rw [map_mul, map_inv, QuotientGroup.mk_mul, QuotientGroup.mk_inv, mul_inv_eq_one] at hdiff
  exact hdiff

/-- `toSClassGroup` bundled with target `Cl_S(R)[n] = (powMonoidHom n).ker`. -/
noncomputable def toSClassGroupTorsion {S : Set (HeightOneSpectrum R)} {n : ℕ} [Fact (0 < n)] :
    K⟮S, n⟯ →* (powMonoidHom n : SClassGroup R S →* SClassGroup R S).ker :=
  (toSClassGroup (R := R) (K := K) (S := S) (n := n)).codRestrict
    (powMonoidHom n : SClassGroup R S →* SClassGroup R S).ker
    (fun x => by
      change (toSClassGroup (R := R) (K := K) (S := S) (n := n) x) ^ n = 1
      exact toSClassGroup_pow_eq_one x)

theorem toSClassGroupTorsion_surjective {S : Set (HeightOneSpectrum R)} {n : ℕ} [Fact (0 < n)] :
    Function.Surjective (toSClassGroupTorsion (R := R) (K := K) (S := S) (n := n)) := by
  rintro ⟨c, hc⟩
  obtain ⟨x, hx⟩ := toSClassGroup_surjective_torsion (R := R) (K := K) (S := S) c hc
  exact ⟨x, Subtype.ext hx⟩

end Part1General

section Part2Localization

variable {R : Type*} [CommRing R] [IsDedekindDomain R]
  {K : Type*} [Field K] [Algebra R K] [IsFractionRing R K]

/-- The multiplicative submonoid of nonzero elements of `R` avoiding all primes outside `S`. -/
def sSubmonoid (R : Type*) [CommRing R] [IsDedekindDomain R]
    (S : Set (HeightOneSpectrum R)) : Submonoid R :=
  R⁰ ⊓ ⨅ (v : HeightOneSpectrum R) (_ : v ∉ S), v.asIdeal.primeCompl

theorem sSubmonoid_le_nonZeroDivisors (S : Set (HeightOneSpectrum R)) :
    sSubmonoid R S ≤ R⁰ :=
  inf_le_left

/-- When `ClassGroup R` is torsion, `S.integer K` is the localization of `R` at `sSubmonoid R S`. -/
theorem isLocalization_integer_of_isTorsion (S : Set (HeightOneSpectrum R))
    (hTors : ∀ c : ClassGroup R, IsOfFinOrder c) :
    IsLocalization (sSubmonoid R S) (S.integer K) where
  map_units := by
    rintro ⟨r, hr0, hr⟩
    have hrK : algebraMap R K r ≠ 0 :=
      IsFractionRing.to_map_ne_zero_of_mem_nonZeroDivisors hr0
    let u : Kˣ := Units.mk0 (algebraMap R K r) hrK
    have huS : u ∈ S.unit K := by
      intro v hv
      have hrv : r ∉ v.asIdeal := by
        have := Submonoid.mem_iInf.mp hr v
        exact Submonoid.mem_iInf.mp this hv
      change v.valuation K (algebraMap R K r) = 1
      rw [v.valuation_of_algebraMap]
      have hnotlt : ¬ v.intValuation r < 1 := mt (v.intValuation_lt_one_iff_mem r).mp hrv
      exact le_antisymm (v.intValuation_le_one r) (le_of_not_gt hnotlt)
    let hval : (S.integer K)ˣ := S.unitEquivUnitsInteger K ⟨u, huS⟩
    have heq : (hval : S.integer K) = algebraMap R (S.integer K) r :=
      Subtype.ext rfl
    exact heq ▸ hval.isUnit
  surj x := by
    classical
    by_cases hx0 : (x : K) = 0
    · refine ⟨⟨0, 1⟩, ?_⟩
      apply Subtype.ext
      simp [hx0]
    · let xu : Kˣ := Units.mk0 (x : K) hx0
      have hfin := FractionalIdeal.finite_factors (spanSingleton R⁰ (x : K))
      let negSup : Finset (HeightOneSpectrum R) :=
        hfin.toFinset.filter fun v =>
          v ∈ S ∧ FractionalIdeal.count K v (spanSingleton R⁰ (x : K)) < 0
      let A : Ideal R :=
        ∏ v ∈ negSup,
          v.asIdeal ^ (-FractionalIdeal.count K v (spanSingleton R⁰ (x : K))).toNat
      have hA_ne : A ≠ 0 := by
        rw [Finset.prod_ne_zero_iff]
        intro v _
        exact pow_ne_zero _ v.ne_bot
      have hord : IsOfFinOrder (ClassGroup.mk0 ⟨A, mem_nonZeroDivisors_iff_ne_zero.mpr hA_ne⟩) :=
        hTors _
      obtain ⟨m, hmpos, hm1⟩ := isOfFinOrder_iff_pow_eq_one.mp hord
      rw [← map_pow, ClassGroup.mk0_eq_one_iff] at hm1
      obtain ⟨r, hr_span⟩ := @Submodule.IsPrincipal.principal _ _ _ _ _ _ hm1
      have hAm_eq : A ^ m = Ideal.span {r} := hr_span
      have hr0 : r ≠ 0 := by
        intro h0
        have : A ^ m = 0 := by simp [hAm_eq, h0]
        exact pow_ne_zero m hA_ne this
      have hcount_A : ∀ v : HeightOneSpectrum R,
          FractionalIdeal.count K v (A : FractionalIdeal R⁰ K) =
            if v ∈ S ∧ FractionalIdeal.count K v (spanSingleton R⁰ (x : K)) < 0
            then -FractionalIdeal.count K v (spanSingleton R⁰ (x : K))
            else 0 := by
        intro v
        have hcoe : (A : FractionalIdeal R⁰ K) =
            ∏ w ∈ negSup,
              ((w.asIdeal : FractionalIdeal R⁰ K) ^
                (-FractionalIdeal.count K w (spanSingleton R⁰ (x : K))).toNat) := by
          change (FractionalIdeal.coeIdealHom R⁰ K)
              (∏ w ∈ negSup,
                w.asIdeal ^ (-FractionalIdeal.count K w (spanSingleton R⁰ (x : K))).toNat) = _
          rw [map_prod]
          refine Finset.prod_congr rfl fun w _ => ?_
          exact map_pow (FractionalIdeal.coeIdealHom R⁰ K) _ _
        rw [hcoe, FractionalIdeal.count_prod K v negSup _ (fun w _ =>
          pow_ne_zero _ (coeIdeal_ne_zero.mpr w.ne_bot))]
        simp_rw [FractionalIdeal.count_pow, FractionalIdeal.count_maximal]
        have hsum :
            ∑ w ∈ negSup,
              ((-FractionalIdeal.count K w (spanSingleton R⁰ (x : K))).toNat : ℤ) *
                (if w = v then (1 : ℤ) else 0) =
            if v ∈ negSup then
              ((-FractionalIdeal.count K v (spanSingleton R⁰ (x : K))).toNat : ℤ)
            else 0 := by
          simp [mul_ite]
        rw [hsum]
        by_cases hneg : v ∈ S ∧ FractionalIdeal.count K v (spanSingleton R⁰ (x : K)) < 0
        · have hvmem : v ∈ negSup :=
            Finset.mem_filter.mpr ⟨hfin.mem_toFinset.mpr (by
              show ¬ FractionalIdeal.count K v (spanSingleton R⁰ (x : K)) = 0
              omega), hneg⟩
          rw [ite_eq_left hvmem, ite_eq_left hneg]
          omega
        · have hvnot : v ∉ negSup := by
            simp only [negSup, Finset.mem_filter]
            tauto
          rw [ite_eq_right hvnot, ite_eq_right hneg]
      have hcount_r : ∀ v : HeightOneSpectrum R,
          FractionalIdeal.count K v (spanSingleton R⁰ (algebraMap R K r)) =
            (m : ℤ) * FractionalIdeal.count K v (A : FractionalIdeal R⁰ K) := by
        intro v
        rw [← coeIdeal_span_singleton, ← hAm_eq, coeIdeal_pow, FractionalIdeal.count_pow]
      have hrM : r ∈ sSubmonoid R S := by
        refine ⟨mem_nonZeroDivisors_iff_ne_zero.mpr hr0, ?_⟩
        refine Submonoid.mem_iInf.mpr fun v => Submonoid.mem_iInf.mpr fun hv => ?_
        have hcr : FractionalIdeal.count K v (spanSingleton R⁰ (algebraMap R K r)) = 0 := by
          rw [hcount_r, hcount_A, ite_eq_right (fun h => hv h.1), mul_zero]
        have hval := (valuation_eq_one_iff_count_eq_zero v
          (Units.mk0 (algebraMap R K r)
            (IsFractionRing.to_map_ne_zero_of_mem_nonZeroDivisors
              (mem_nonZeroDivisors_iff_ne_zero.mpr hr0)))).mpr hcr
        change r ∉ v.asIdeal
        rw [← v.intValuation_lt_one_iff_mem, ← v.valuation_of_algebraMap (K := K)]
        exact not_lt_of_ge hval.ge
      have hrx_le : ∀ v : HeightOneSpectrum R, v.valuation K ((x : K) * algebraMap R K r) ≤ 1 := by
        intro v
        have hmul_ne : (x : K) * algebraMap R K r ≠ 0 :=
          mul_ne_zero hx0 (IsFractionRing.to_map_ne_zero_of_mem_nonZeroDivisors hrM.1)
        let rxu : Kˣ := Units.mk0 ((x : K) * algebraMap R K r) hmul_ne
        rw [show (x : K) * algebraMap R K r = (rxu : K) from rfl,
            valuation_le_one_iff_count_nonneg]
        have hadd : FractionalIdeal.count K v (spanSingleton R⁰ (rxu : K)) =
            FractionalIdeal.count K v (spanSingleton R⁰ (x : K)) +
              FractionalIdeal.count K v (spanSingleton R⁰ (algebraMap R K r)) := by
          change FractionalIdeal.count K v (spanSingleton R⁰ ((x : K) * algebraMap R K r)) = _
          rw [← spanSingleton_mul_spanSingleton,
              FractionalIdeal.count_mul K v (spanSingleton_ne_zero_iff.mpr hx0)
                (spanSingleton_ne_zero_iff.mpr
                  (IsFractionRing.to_map_ne_zero_of_mem_nonZeroDivisors hrM.1))]
        rw [hadd, hcount_r, hcount_A]
        by_cases hvS : v ∈ S
        · by_cases hlt : FractionalIdeal.count K v (spanSingleton R⁰ (x : K)) < 0
          · have hpair : v ∈ S ∧ FractionalIdeal.count K v (spanSingleton R⁰ (x : K)) < 0 := ⟨hvS, hlt⟩
            rw [ite_eq_left hpair]
            have hm1z : (1 : ℤ) ≤ (m : ℤ) := by exact_mod_cast hmpos
            nlinarith
          · rw [ite_eq_right (fun h => hlt h.2), mul_zero, add_zero]
            omega
        · rw [ite_eq_right (fun h => hvS h.1), mul_zero, add_zero]
          exact (valuation_le_one_iff_count_nonneg v xu).mp (x.property v hvS)
      obtain ⟨c, hc⟩ := HeightOneSpectrum.mem_integers_of_valuation_le_one K _ hrx_le
      refine ⟨⟨c, ⟨r, hrM⟩⟩, Subtype.ext ?_⟩
      exact hc.symm
  exists_of_eq := fun {x y} h => by
    refine ⟨1, ?_⟩
    have hK : algebraMap R K x = algebraMap R K y := congrArg Subtype.val h
    simp [IsFractionRing.injective R K hK]

/-- When `ClassGroup R` is torsion, `S.integer K` is a Dedekind domain. -/
theorem isDedekindDomain_integer_of_isTorsion (S : Set (HeightOneSpectrum R))
    (hTors : ∀ c : ClassGroup R, IsOfFinOrder c) :
    IsDedekindDomain (S.integer K) :=
  letI := isLocalization_integer_of_isTorsion (K := K) S hTors
  IsLocalization.isDedekindDomain R (sSubmonoid_le_nonZeroDivisors S) (S.integer K)

/-- When `ClassGroup R` is torsion, `K` is a fraction field of `S.integer K`. -/
theorem isFractionRing_integer_of_isTorsion (S : Set (HeightOneSpectrum R))
    (hTors : ∀ c : ClassGroup R, IsOfFinOrder c) :
    IsFractionRing (S.integer K) K :=
  letI := isLocalization_integer_of_isTorsion (K := K) S hTors
  IsFractionRing.isFractionRing_of_isDomain_of_isLocalization
    (sSubmonoid R S) (S.integer K) K

/-- When `ClassGroup R` is torsion, `sPrimeSubgroup R S` is the kernel of
    `ClassGroup.extendedHom R (S.integer K)`. -/
theorem extendedHom_ker_eq_sPrimeSubgroup (S : Set (HeightOneSpectrum R))
    (hTors : ∀ c : ClassGroup R, IsOfFinOrder c) :
    (ClassGroup.extendedHom R (S.integer K)).ker = sPrimeSubgroup R S := by
  letI : IsLocalization (sSubmonoid R S) (S.integer K) :=
    isLocalization_integer_of_isTorsion (K := K) S hTors
  letI : IsDedekindDomain (S.integer K) :=
    isDedekindDomain_integer_of_isTorsion (K := K) S hTors
  letI : IsFractionRing (S.integer K) K :=
    isFractionRing_integer_of_isTorsion (K := K) S hTors
  ext c
  constructor
  · intro hc
    obtain ⟨I, rfl⟩ := ClassGroup.mk0_surjective c
    rw [MonoidHom.mem_ker, ClassGroup.extendedHom_mk0, ClassGroup.mk0_eq_one_iff] at hc
    obtain ⟨z, hz⟩ := @Submodule.IsPrincipal.principal _ _ _ _ _ _ hc
    have hmap_eq : I.1.map (algebraMap R (S.integer K)) = Ideal.span {z} := hz
    have hz0 : z ≠ 0 := by
      intro h0
      have : I.1.map (algebraMap R (S.integer K)) = ⊥ := by simp [hmap_eq, h0]
      exact (nonZeroDivisors.coe_ne_zero I)
        ((Ideal.map_eq_bot_iff_of_injective (FaithfulSMul.algebraMap_injective R (S.integer K))).mp this)
    obtain ⟨⟨a, ⟨s, hsM⟩⟩, hs_eq⟩ := IsLocalization.surj (sSubmonoid R S) z
    have ha0 : a ≠ 0 := by
      intro h0
      rw [h0, map_zero] at hs_eq
      have hs0 : (s : R) ≠ 0 := nonZeroDivisors.ne_zero hsM.1
      have : algebraMap R (S.integer K) s = 0 := by
        exact (mul_eq_zero.mp hs_eq).resolve_left hz0
      exact hs0 ((FaithfulSMul.algebraMap_injective R (S.integer K)) (by simpa using this))
    have hmap_span : I.1.map (algebraMap R (S.integer K)) =
        (Ideal.span {a} : Ideal R).map (algebraMap R (S.integer K)) := by
      rw [hmap_eq, Ideal.map_span, Set.image_singleton, ← hs_eq,
          Ideal.span_singleton_mul_right_unit (IsLocalization.map_units (S.integer K) ⟨s, hsM⟩)]
    have hunder : Ideal.under R (I.1.map (algebraMap R (S.integer K))) =
        Ideal.under R ((Ideal.span {a} : Ideal R).map (algebraMap R (S.integer K))) :=
      congrArg (Ideal.under R) hmap_span
    have hcount_eq : ∀ v ∉ S,
        FractionalIdeal.count K v (I.1 : FractionalIdeal R⁰ K) =
          FractionalIdeal.count K v (spanSingleton R⁰ (algebraMap R K a)) := by
      intro v hv
      have hge_of_under : ∀ (J : Ideal R), J ≠ 0 →
          FractionalIdeal.count K v (J : FractionalIdeal R⁰ K) ≤
            FractionalIdeal.count K v (Ideal.under R (J.map (algebraMap R (S.integer K))) :
              FractionalIdeal R⁰ K) := by
        intro J hJ
        have hsub : J ≤ Ideal.under R (J.map (algebraMap R (S.integer K))) := Ideal.le_comap_map
        have hu_ne : Ideal.under R (J.map (algebraMap R (S.integer K))) ≠ 0 :=
          ne_bot_of_le_ne_bot hJ hsub
        rw [FractionalIdeal.count_coe K v hJ, FractionalIdeal.count_coe K v hu_ne]
        refine Nat.cast_le.mpr ?_
        set k := (Associates.mk v.asIdeal).count (Associates.mk J).factors
        have hJ_le : J ≤ v.asIdeal ^ k := by
          rw [← Ideal.dvd_iff_le]
          exact Associates.mk_dvd_mk.mp (by
            rw [Associates.mk_pow]
            exact (Associates.prime_pow_dvd_iff_le (Associates.mk_ne_zero.mpr hJ)
              v.associates_irreducible).mpr le_rfl)
        have hU_le : Ideal.under R (J.map (algebraMap R (S.integer K))) ≤ v.asIdeal ^ k := by
          intro b hb
          rw [Ideal.under_def, Ideal.mem_comap,
              IsLocalization.mem_map_algebraMap_iff (sSubmonoid R S) (S.integer K)] at hb
          rcases hb with ⟨⟨⟨j, hj⟩, ⟨t, htM⟩⟩, hbt⟩
          have hbt' : (t : R) * b = j := by
            apply IsFractionRing.injective R K
            have := congrArg Subtype.val hbt
            simpa [mul_comm] using this
          have htb_mem : (t : R) * b ∈ v.asIdeal ^ k := hbt' ▸ hJ_le hj
          have ht_not : (t : R) ∉ v.asIdeal := by
            have := Submonoid.mem_iInf.mp htM.2 v
            exact Submonoid.mem_iInf.mp this hv
          have hv_cop : IsCoprime (Ideal.span {(t : R)}) (v.asIdeal ^ k) := by
            refine IsCoprime.pow_right ?_
            rw [Ideal.isCoprime_iff_add, Ideal.one_eq_top]
            by_contra hne
            have hmax : v.asIdeal.IsMaximal := v.isMaximal
            have hle : v.asIdeal ≤ Ideal.span {(t : R)} + v.asIdeal := le_sup_right
            have heq := hmax.eq_of_le hne hle
            have htmem : (t : R) ∈ v.asIdeal := by
              rw [heq]
              exact Ideal.mem_sup_left (Ideal.mem_span_singleton_self _)
            exact ht_not htmem
          have hdvd_mul : v.asIdeal ^ k ∣ Ideal.span {(t : R)} * Ideal.span {b} := by
            rw [Ideal.span_singleton_mul_span_singleton, Ideal.dvd_iff_le,
                Ideal.span_singleton_le_iff_mem]
            exact htb_mem
          have hdvd_b : v.asIdeal ^ k ∣ Ideal.span {b} :=
            Ideal.isCoprime_iff_sup_eq.mp hv_cop.symm |> fun hsup => by
              have hmul : v.asIdeal ^ k ∣ Ideal.span {(t : R)} * Ideal.span {b} := hdvd_mul
              have h1 : Ideal.span {b} =
                  (v.asIdeal ^ k + Ideal.span {(t : R)}) * Ideal.span {b} := by
                rw [Ideal.add_eq_sup, hsup, Ideal.top_mul]
              rw [h1, add_mul]
              exact dvd_add (dvd_mul_right _ _) hmul
          exact (Ideal.dvd_iff_le.mp hdvd_b) (Ideal.mem_span_singleton_self b)
        have hU_dvd : v.asIdeal ^ k ∣ Ideal.under R (J.map (algebraMap R (S.integer K))) :=
          Ideal.dvd_iff_le.mpr hU_le
        exact (Associates.prime_pow_dvd_iff_le (Associates.mk_ne_zero.mpr hu_ne)
          v.associates_irreducible).mp (by
            rw [← Associates.mk_pow]
            exact Associates.mk_dvd_mk.mpr hU_dvd)
      have h1 := le_antisymm
        (hge_of_under I.1 (nonZeroDivisors.coe_ne_zero I))
        (FractionalIdeal.count_mono K v (coeIdeal_ne_zero.mpr (nonZeroDivisors.coe_ne_zero I))
          ((coeIdeal_le_coeIdeal K).mpr Ideal.le_comap_map))
      have ha_ideal_ne : (Ideal.span {a} : Ideal R) ≠ 0 := by simpa using ha0
      have h2 := le_antisymm
        (hge_of_under (Ideal.span {a}) ha_ideal_ne)
        (FractionalIdeal.count_mono K v (coeIdeal_ne_zero.mpr ha_ideal_ne)
          ((coeIdeal_le_coeIdeal K).mpr Ideal.le_comap_map))
      rw [← coeIdeal_span_singleton, h2, ← hunder, ← h1]
    have hmk : (QuotientGroup.mk (ClassGroup.mk K (FractionalIdeal.mk0 K I)) :
        SClassGroup R S) = 1 := by
      rw [mk_eq_one_in_sClassGroup_iff]
      exact ⟨Units.mk0 (algebraMap R K a)
        (IsFractionRing.to_map_ne_zero_of_mem_nonZeroDivisors (mem_nonZeroDivisors_iff_ne_zero.mpr ha0)),
        hcount_eq⟩
    rw [ClassGroup.mk_mk0] at hmk
    exact (QuotientGroup.eq_one_iff _).mp hmk
  · intro hc
    change ClassGroup.extendedHom R (S.integer K) c = 1
    have hle : sPrimeSubgroup R S ≤ (ClassGroup.extendedHom R (S.integer K)).ker := by
      rw [sPrimeSubgroup, Subgroup.closure_le]
      rintro _ ⟨v, hvS, rfl⟩
      change ClassGroup.extendedHom R (S.integer K)
        (ClassGroup.mk0 ⟨v.asIdeal, mem_nonZeroDivisors_iff_ne_zero.mpr v.ne_bot⟩) = 1
      rw [ClassGroup.extendedHom_mk0, ClassGroup.mk0_eq_one_iff]
      have hord := hTors (ClassGroup.mk0 ⟨v.asIdeal, mem_nonZeroDivisors_iff_ne_zero.mpr v.ne_bot⟩)
      obtain ⟨m, hmpos, hm1⟩ := isOfFinOrder_iff_pow_eq_one.mp hord
      rw [← map_pow, ClassGroup.mk0_eq_one_iff] at hm1
      obtain ⟨r, hr_span⟩ := @Submodule.IsPrincipal.principal _ _ _ _ _ _ hm1
      have hvm : v.asIdeal ^ m = Ideal.span {r} := hr_span
      have hr0 : r ≠ 0 := by
        intro h0
        have : v.asIdeal ^ m = 0 := by simp [hvm, h0]
        exact pow_ne_zero m v.ne_bot this
      have hr_mem : r ∈ v.asIdeal := by
        have hle' : v.asIdeal ^ m ≤ v.asIdeal := Ideal.pow_le_self hmpos.ne'
        exact hle' (hvm.symm ▸ Ideal.mem_span_singleton_self r)
      have hrM : r ∈ sSubmonoid R S := by
        refine ⟨mem_nonZeroDivisors_iff_ne_zero.mpr hr0, ?_⟩
        refine Submonoid.mem_iInf.mpr fun w => Submonoid.mem_iInf.mpr fun hw => ?_
        have hwv : v ≠ w := fun h => hw (h ▸ hvS)
        have hcr : FractionalIdeal.count K w (spanSingleton R⁰ (algebraMap R K r)) = 0 := by
          rw [← coeIdeal_span_singleton, ← hvm, coeIdeal_pow, FractionalIdeal.count_pow,
              FractionalIdeal.count_maximal_coprime K w hwv, mul_zero]
        have hval := (valuation_eq_one_iff_count_eq_zero w
          (Units.mk0 (algebraMap R K r)
            (IsFractionRing.to_map_ne_zero_of_mem_nonZeroDivisors
              (mem_nonZeroDivisors_iff_ne_zero.mpr hr0)))).mpr hcr
        change r ∉ w.asIdeal
        rw [← w.intValuation_lt_one_iff_mem, ← w.valuation_of_algebraMap (K := K)]
        exact not_lt_of_ge hval.ge
      have htop : v.asIdeal.map (algebraMap R (S.integer K)) = ⊤ :=
        IsLocalization.map_eq_top_of_not_subset (sSubmonoid R S) (S.integer K)
          (fun hsub => hsub hr_mem hrM)
      rw [htop]
      exact top_isPrincipal
    exact hle hc

/-- When `ClassGroup R` is torsion, `ClassGroup.extendedHom` is surjective. -/
theorem extendedHom_surjective (S : Set (HeightOneSpectrum R))
    (hTors : ∀ c : ClassGroup R, IsOfFinOrder c) :
    Function.Surjective (ClassGroup.extendedHom R (S.integer K)) := by
  let _ : IsLocalization (sSubmonoid R S) (S.integer K) :=
    isLocalization_integer_of_isTorsion (K := K) S hTors
  let _ : IsDedekindDomain (S.integer K) :=
    isDedekindDomain_integer_of_isTorsion (K := K) S hTors
  intro c
  obtain ⟨J, rfl⟩ := ClassGroup.mk0_surjective c
  have hne : Ideal.under R J.1 ≠ 0 := by
    intro h0
    have hmap : (Ideal.under R J.1).map (algebraMap R (S.integer K)) = J.1 :=
      IsLocalization.map_under (sSubmonoid R S) (S.integer K) J.1
    rw [h0, Ideal.zero_eq_bot, Ideal.map_bot] at hmap
    exact nonZeroDivisors.coe_ne_zero J hmap.symm
  refine ⟨ClassGroup.mk0 ⟨Ideal.under R J.1, mem_nonZeroDivisors_iff_ne_zero.mpr hne⟩, ?_⟩
  rw [ClassGroup.extendedHom_mk0]
  congr 1
  exact Subtype.ext (IsLocalization.map_under (sSubmonoid R S) (S.integer K) J.1)

/-- Canonical isomorphism `Cl_S(R) ≃* ClassGroup (S.integer K)` when `ClassGroup R` is torsion. -/
noncomputable def sClassGroupEquivClassGroupInteger (S : Set (HeightOneSpectrum R))
    (hTors : ∀ c : ClassGroup R, IsOfFinOrder c) :
    SClassGroup R S ≃* ClassGroup (S.integer K) :=
  (QuotientGroup.quotientMulEquivOfEq (extendedHom_ker_eq_sPrimeSubgroup (K := K) S hTors)).symm.trans
    (QuotientGroup.quotientKerEquivOfSurjective
      (ClassGroup.extendedHom R (S.integer K))
      (extendedHom_surjective (K := K) S hTors))

/-- The connecting homomorphism `K⟮S, n⟯ →* ClassGroup (S.integer K)` when `Cl(R)` is torsion. -/
noncomputable def toClassGroupInteger {S : Set (HeightOneSpectrum R)} {n : ℕ} [Fact (0 < n)]
    (hTors : ∀ c : ClassGroup R, IsOfFinOrder c) :
    K⟮S, n⟯ →* ClassGroup (S.integer K) :=
  (sClassGroupEquivClassGroupInteger (K := K) S hTors).toMonoidHom.comp
    (toSClassGroup (R := R) (K := K) (S := S) (n := n))

theorem toClassGroupInteger_pow_eq_one {S : Set (HeightOneSpectrum R)} {n : ℕ} [Fact (0 < n)]
    (hTors : ∀ c : ClassGroup R, IsOfFinOrder c) (x : K⟮S, n⟯) :
    (toClassGroupInteger (R := R) (K := K) (S := S) (n := n) hTors x) ^ n = 1 := by
  rw [toClassGroupInteger, MonoidHom.comp_apply, MulEquiv.coe_toMonoidHom, ← map_pow,
      toSClassGroup_pow_eq_one, map_one]

theorem toClassGroupInteger_ker_eq_fromUnitsIntegerLift_range
    {S : Set (HeightOneSpectrum R)} {n : ℕ} [Fact (0 < n)]
    (hTors : ∀ c : ClassGroup R, IsOfFinOrder c) :
    (toClassGroupInteger (R := R) (K := K) (S := S) (n := n) hTors).ker =
      (fromUnitsIntegerLift (R := R) (K := K) (S := S) (n := n)).range := by
  rw [← toSClassGroup_ker_eq_fromUnitsIntegerLift_range]
  ext x
  simp [toClassGroupInteger]

theorem toClassGroupInteger_surjective_torsion
    {S : Set (HeightOneSpectrum R)} {n : ℕ} [Fact (0 < n)]
    (hTors : ∀ c : ClassGroup R, IsOfFinOrder c)
    (c : ClassGroup (S.integer K)) (hc : c ^ n = 1) :
    ∃ x : K⟮S, n⟯, toClassGroupInteger (R := R) (K := K) (S := S) (n := n) hTors x = c := by
  let e := sClassGroupEquivClassGroupInteger (K := K) S hTors
  have hpow : (e.symm c) ^ n = 1 := by rw [← map_pow, hc, map_one]
  obtain ⟨x, hx⟩ := toSClassGroup_surjective_torsion (R := R) (K := K) (S := S) (e.symm c) hpow
  refine ⟨x, ?_⟩
  simp [toClassGroupInteger, e, hx]

end Part2Localization

section Part3NumberField

variable (K : Type*) [Field K] [NumberField K]

private instance : Fact (0 < 2) := ⟨by decide⟩

/-- The class group of a number field is finite, hence torsion. -/
theorem isTorsion_classGroup_numberField (c : ClassGroup (𝓞 K)) : IsOfFinOrder c :=
  isOfFinOrder_of_finite c

/-- `ZMod 2`-module structure on the additive group of any commutative group of exponent `2`. -/
@[instance_reducible]
def zmod2ModuleOfSqEqOne {G : Type*} [CommGroup G] (hsq : ∀ x : G, x ^ 2 = 1) :
    Module (ZMod 2) (Additive G) where
  smul a x := (a.val : ℕ) • x
  one_smul x := one_nsmul x
  mul_smul a b x := by
    have h2 : (2 : ℕ) • x = 0 := by
      show Additive.ofMul (Additive.toMul x ^ 2) = Additive.ofMul 1
      rw [hsq]
    change ((a * b).val : ℕ) • x = (a.val : ℕ) • ((b.val : ℕ) • x)
    rw [ZMod.val_mul, ← mul_nsmul']
    have hmod : a.val * b.val = a.val * b.val % 2 + (a.val * b.val / 2) * 2 :=
      (Nat.div_add_mod _ 2).symm.trans (by ring)
    conv_rhs => rw [hmod]
    rw [add_nsmul, mul_nsmul', h2, nsmul_zero, add_zero]
  smul_zero a := nsmul_zero _
  smul_add a x y := nsmul_add x y _
  add_smul a b x := by
    have h2 : (2 : ℕ) • x = 0 := by
      show Additive.ofMul (Additive.toMul x ^ 2) = Additive.ofMul 1
      rw [hsq]
    change ((a + b).val : ℕ) • x = (a.val : ℕ) • x + (b.val : ℕ) • x
    rw [ZMod.val_add, ← add_nsmul]
    have hmod : a.val + b.val = (a.val + b.val) % 2 + ((a.val + b.val) / 2) * 2 :=
      (Nat.div_add_mod _ 2).symm.trans (by ring)
    conv_rhs => rw [hmod]
    rw [add_nsmul, mul_nsmul', h2, nsmul_zero, add_zero]
  zero_smul x := zero_nsmul x

/-- For a number field `K` and any `S`, when `Odd (Nat.card (ClassGroup (S.integer K)))`,
    `fromSUnitLift` is a multiplicative equivalence `S.unit K / (S.unit K)² ≃* K⟮S, 2⟯`. -/
noncomputable def selmerSTwoEquivOfOddSClassNumber
    (S : Set (HeightOneSpectrum (𝓞 K)))
    (hodd : Odd (Nat.card (ClassGroup (S.integer K)))) :
    S.unit K ⧸ (powMonoidHom 2 : S.unit K →* S.unit K).range ≃* K⟮S, 2⟯ := by
  let e := sClassGroupEquivClassGroupInteger (R := 𝓞 K) (K := K) S (isTorsion_classGroup_numberField K)
  have hcard : Nat.card (SClassGroup (𝓞 K) S) = Nat.card (ClassGroup (S.integer K)) :=
    Nat.card_congr e.toEquiv
  have hoddS : Odd (Nat.card (SClassGroup (𝓞 K) S)) := hcard ▸ hodd
  haveI : Finite (SClassGroup (𝓞 K) S) := Finite.of_surjective _ QuotientGroup.mk_surjective
  haveI : Fintype (SClassGroup (𝓞 K) S) := Fintype.ofFinite _
  apply MulEquiv.ofBijective (fromSUnitLift (R := 𝓞 K) (K := K) (S := S) (n := 2))
  refine ⟨fromSUnitLift_injective, ?_⟩
  intro x
  have hsq : (toSClassGroup (R := 𝓞 K) (K := K) (S := S) (n := 2) x) ^ 2 = 1 :=
    toSClassGroup_pow_eq_one x
  have hcop : Nat.Coprime 2 (Fintype.card (SClassGroup (𝓞 K) S)) := by
    rw [← Nat.card_eq_fintype_card]
    exact hoddS.coprime_two_left
  have hc1 : toSClassGroup (R := 𝓞 K) (K := K) (S := S) (n := 2) x = 1 := by
    rw [← orderOf_eq_one_iff, ← Nat.dvd_one, ← hcop, Nat.dvd_gcd_iff]
    exact ⟨orderOf_dvd_of_pow_eq_one hsq, orderOf_dvd_card⟩
  have hxrange : x ∈ (fromSUnitLift (R := 𝓞 K) (K := K) (S := S) (n := 2)).range := by
    rw [← toSClassGroup_ker_eq_fromSUnitLift_range]
    exact hc1
  exact hxrange

/-- Equivalent form in terms of `(S.integer K)ˣ / ((S.integer K)ˣ)²`. -/
noncomputable def selmerSTwoEquivUnitsIntegerOfOddSClassNumber
    (S : Set (HeightOneSpectrum (𝓞 K)))
    (hodd : Odd (Nat.card (ClassGroup (S.integer K)))) :
    (S.integer K)ˣ ⧸ (powMonoidHom 2 : (S.integer K)ˣ →* (S.integer K)ˣ).range ≃* K⟮S, 2⟯ :=
  (unitsIntegerQuotEquivSUnitQuot (R := 𝓞 K) (K := K) S 2).trans
    (selmerSTwoEquivOfOddSClassNumber K S hodd)

/-- When `Odd (NumberField.classNumber K)`, `Odd (Nat.card (ClassGroup (S.integer K)))` holds
    for EVERY set `S`, giving `S.unit K / (S.unit K)² ≃* K⟮S, 2⟯`. -/
noncomputable def selmerSTwoEquivOfOddClassNumber
    (S : Set (HeightOneSpectrum (𝓞 K)))
    (hodd : Odd (NumberField.classNumber K)) :
    S.unit K ⧸ (powMonoidHom 2 : S.unit K →* S.unit K).range ≃* K⟮S, 2⟯ := by
  let e := sClassGroupEquivClassGroupInteger (R := 𝓞 K) (K := K) S (isTorsion_classGroup_numberField K)
  have hdvd : Nat.card (SClassGroup (𝓞 K) S) ∣ NumberField.classNumber K := by
    have hlag := Subgroup.card_eq_card_quotient_mul_card_subgroup (sPrimeSubgroup (𝓞 K) S)
    refine ⟨Nat.card (sPrimeSubgroup (𝓞 K) S), ?_⟩
    rw [show NumberField.classNumber K = Nat.card (ClassGroup (𝓞 K)) from
      (Nat.card_eq_fintype_card (α := ClassGroup (𝓞 K))).symm]
    exact hlag
  have hoddS : Odd (Nat.card (ClassGroup (S.integer K))) := by
    rw [← Nat.card_congr e.toEquiv]
    exact hodd.of_dvd_nat hdvd
  exact selmerSTwoEquivOfOddSClassNumber K S hoddS

/-- If `S.unit K / (S.unit K)²` has cardinality `2 ^ k` (e.g. from a `ZMod 2`-basis of size `k`)
    and `Odd (Nat.card (ClassGroup (S.integer K)))`, then `Nat.card K⟮S, 2⟯ = 2 ^ k`. -/
theorem card_selmerSTwo_eq_pow_two_of_zmod2Equiv
    (S : Set (HeightOneSpectrum (𝓞 K))) {k : ℕ}
    (hodd : Odd (Nat.card (ClassGroup (S.integer K))))
    (hbasis : (S.unit K ⧸ (powMonoidHom 2 : S.unit K →* S.unit K).range) ≃ (Fin k → ZMod 2)) :
    Nat.card K⟮S, 2⟯ = 2 ^ k := by
  let e := selmerSTwoEquivOfOddSClassNumber K S hodd
  rw [Nat.card_congr (e.symm.toEquiv.trans hbasis)]
  simp [Nat.card_eq_fintype_card]

private theorem exists_surj_from_generators
    (S : Set (HeightOneSpectrum (𝓞 K))) (s : Finset (S.unit K))
    (hgen : Subgroup.closure
      ((QuotientGroup.mk' (powMonoidHom 2 : S.unit K →* S.unit K).range) '' (s : Set (S.unit K))) = ⊤) :
    ∃ φ : (s → ZMod 2) → (S.unit K ⧸ (powMonoidHom 2 : S.unit K →* S.unit K).range),
      Function.Surjective φ := by
  let Q := S.unit K ⧸ (powMonoidHom 2 : S.unit K →* S.unit K).range
  have hsq : ∀ x : Q, x ^ 2 = 1 := by
    intro x
    obtain ⟨u, rfl⟩ := QuotientGroup.mk_surjective x
    rw [← QuotientGroup.mk_pow, QuotientGroup.eq_one_iff]
    exact ⟨u, rfl⟩
  let φ : (s → ZMod 2) → Q := fun f => ∏ u : s, (QuotientGroup.mk (u : S.unit K)) ^ (f u).val
  refine ⟨φ, ?_⟩
  let H : Subgroup Q :=
    { carrier := Set.range φ
      one_mem' := ⟨0, by simp [φ]⟩
      mul_mem' := by
        rintro _ _ ⟨f, rfl⟩ ⟨g, rfl⟩
        refine ⟨f + g, ?_⟩
        dsimp only [φ]
        rw [← Finset.prod_mul_distrib]
        refine Finset.prod_congr rfl fun u _ => ?_
        rw [← pow_add, Pi.add_apply, ZMod.val_add]
        have hmod : (f u).val + (g u).val =
            ((f u).val + (g u).val) % 2 + 2 * (((f u).val + (g u).val) / 2) :=
          (Nat.div_add_mod _ 2).symm.trans (by ring)
        conv_rhs => rw [hmod]
        rw [pow_add, pow_mul, hsq, one_pow, mul_one]
      inv_mem' := by
        rintro _ ⟨f, rfl⟩
        exact ⟨f, eq_inv_of_mul_eq_one_left (by rw [← sq]; exact hsq (φ f))⟩ }
  have htop : H = ⊤ := by
    rw [eq_top_iff, ← hgen, Subgroup.closure_le]
    rintro _ ⟨u, hu, rfl⟩
    classical
    refine ⟨fun w => if (w : S.unit K) = u then 1 else 0, ?_⟩
    dsimp only [φ]
    rw [Finset.prod_eq_single ⟨u, hu⟩]
    · rw [if_pos rfl, show (1 : ZMod 2).val = 1 by decide, pow_one]; rfl
    · intro w _ hne
      simp [show (w : S.unit K) ≠ u from fun h => hne (Subtype.ext h)]
    · intro h; exact (h (Finset.mem_univ _)).elim
  intro x
  have hx : x ∈ H := by rw [htop]; trivial
  exact hx

/-- If `s : Finset (S.unit K)` generates `S.unit K / (S.unit K)²` and
    `Odd (Nat.card (ClassGroup (S.integer K)))`, then `Nat.card K⟮S, 2⟯ ≤ 2 ^ s.card`. -/
theorem card_selmerSTwo_le_two_pow_of_generators
    (S : Set (HeightOneSpectrum (𝓞 K)))
    (hodd : Odd (Nat.card (ClassGroup (S.integer K))))
    (s : Finset (S.unit K))
    (hgen : Subgroup.closure
      ((QuotientGroup.mk' (powMonoidHom 2 : S.unit K →* S.unit K).range) '' (s : Set (S.unit K))) = ⊤) :
    Nat.card K⟮S, 2⟯ ≤ 2 ^ s.card := by
  classical
  obtain ⟨φ, hφ_surj⟩ := exists_surj_from_generators K S s hgen
  let e := selmerSTwoEquivOfOddSClassNumber K S hodd
  rw [Nat.card_congr e.symm.toEquiv]
  refine (Nat.card_le_card_of_surjective φ hφ_surj).trans ?_
  rw [Nat.card_eq_fintype_card]
  simp

/-- `ZMod 2`-dimension bound: if `s : Finset (S.unit K)` generates `S.unit K / (S.unit K)²`
    and `Odd (Nat.card (ClassGroup (S.integer K)))`, then
    `Module.finrank (ZMod 2) (Additive K⟮S, 2⟯) ≤ s.card`. -/
theorem finrank_selmerSTwo_le_of_generators
    (S : Set (HeightOneSpectrum (𝓞 K)))
    (hodd : Odd (Nat.card (ClassGroup (S.integer K))))
    (s : Finset (S.unit K))
    (hgen : Subgroup.closure
      ((QuotientGroup.mk' (powMonoidHom 2 : S.unit K →* S.unit K).range) '' (s : Set (S.unit K))) = ⊤) :
    letI : Module (ZMod 2) (Additive (K⟮S, 2⟯)) :=
      zmod2ModuleOfSqEqOne (G := K⟮S, 2⟯) fun x => by
        rcases x with ⟨q, hq⟩
        obtain ⟨u, rfl⟩ := QuotientGroup.mk_surjective q
        apply Subtype.ext
        change (QuotientGroup.mk u : Kˣ ⧸ (powMonoidHom 2 : Kˣ →* Kˣ).range) ^ 2 = 1
        rw [← QuotientGroup.mk_pow, QuotientGroup.eq_one_iff]
        exact ⟨u, rfl⟩
    Module.finrank (ZMod 2) (Additive (K⟮S, 2⟯)) ≤ s.card := by
  letI : Module (ZMod 2) (Additive (K⟮S, 2⟯)) :=
    zmod2ModuleOfSqEqOne (G := K⟮S, 2⟯) fun x => by
      rcases x with ⟨q, hq⟩
      obtain ⟨u, rfl⟩ := QuotientGroup.mk_surjective q
      apply Subtype.ext
      change (QuotientGroup.mk u : Kˣ ⧸ (powMonoidHom 2 : Kˣ →* Kˣ).range) ^ 2 = 1
      rw [← QuotientGroup.mk_pow, QuotientGroup.eq_one_iff]
      exact ⟨u, rfl⟩
  have hcard : Nat.card K⟮S, 2⟯ ≤ 2 ^ s.card :=
    card_selmerSTwo_le_two_pow_of_generators K S hodd s hgen
  obtain ⟨φ, hφ_surj⟩ := exists_surj_from_generators K S s hgen
  haveI : Finite (S.unit K ⧸ (powMonoidHom 2 : S.unit K →* S.unit K).range) :=
    Finite.of_surjective φ hφ_surj
  haveI : Finite K⟮S, 2⟯ :=
    Finite.of_equiv _ (selmerSTwoEquivOfOddSClassNumber K S hodd).toEquiv
  haveI : Finite (Additive (K⟮S, 2⟯)) := Finite.of_equiv _ Additive.ofMul
  have hpow : Nat.card (Additive (K⟮S, 2⟯)) =
      2 ^ Module.finrank (ZMod 2) (Additive (K⟮S, 2⟯)) := by
    rw [Module.natCard_eq_pow_finrank (K := ZMod 2), Nat.card_eq_fintype_card, ZMod.card]
  have hle : 2 ^ Module.finrank (ZMod 2) (Additive K⟮S, 2⟯) ≤ 2 ^ s.card := by
    rw [← hpow]
    exact hcard
  exact (Nat.pow_le_pow_iff_right (by decide : 1 < 2)).mp hle

end Part3NumberField

#print axioms toAdd_valuationOfNeZero_eq_neg_count
#print axioms dvd_count_of_mem_selmerGroup
#print axioms mem_selmerGroup_of_dvd_count
#print axioms fromSUnit_ker
#print axioms fromSUnitLift_injective
#print axioms fromUnitsIntegerLift_injective
#print axioms toSClassGroup
#print axioms toSClassGroup_pow_eq_one
#print axioms toSClassGroup_eq_one_iff
#print axioms toSClassGroup_ker_eq_fromSUnitLift_range
#print axioms toSClassGroup_ker_eq_fromUnitsIntegerLift_range
#print axioms toSClassGroup_surjective_torsion
#print axioms toSClassGroupTorsion_surjective
#print axioms isLocalization_integer_of_isTorsion
#print axioms isDedekindDomain_integer_of_isTorsion
#print axioms isFractionRing_integer_of_isTorsion
#print axioms extendedHom_ker_eq_sPrimeSubgroup
#print axioms extendedHom_surjective
#print axioms sClassGroupEquivClassGroupInteger
#print axioms toClassGroupInteger
#print axioms toClassGroupInteger_pow_eq_one
#print axioms toClassGroupInteger_ker_eq_fromUnitsIntegerLift_range
#print axioms toClassGroupInteger_surjective_torsion
#print axioms selmerSTwoEquivOfOddSClassNumber
#print axioms selmerSTwoEquivUnitsIntegerOfOddSClassNumber
#print axioms selmerSTwoEquivOfOddClassNumber
#print axioms card_selmerSTwo_eq_pow_two_of_zmod2Equiv
#print axioms card_selmerSTwo_le_two_pow_of_generators
#print axioms finrank_selmerSTwo_le_of_generators

end Wall2SelmerSExactSeq
