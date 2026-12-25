/-
  Wall 2: Fundamental short exact sequence for the Dedekind-domain Selmer group.

  Closes the main TODO in Mathlib's `RingTheory/DedekindDomain/SelmerGroup.lean`
  (identified in `drafts/wall2_selmer_bridge_design.md` §1) for `S = ∅` and `n ≥ 1`:

      1 → Rˣ / (Rˣ)ⁿ → K⟮∅, n⟯ → Cl(R)[n] → 1

  where `R` is a Dedekind domain with fraction field `K`, `K⟮∅, n⟯` is
  `IsDedekindDomain.selmerGroup`, and `Cl(R) = ClassGroup R`.

  Main definitions and theorems (`namespace Wall2SelmerExactSeq`):
  - `toClassGroup` : `K⟮∅, n⟯ →* ClassGroup R`
  - `toClassGroup_apply_of_pow_eq` : defining characterization when `J ^ n = toPrincipalIdeal R K x`
  - `toClassGroup_pow_eq_one` : image lies in `n`-torsion `Cl(R)[n]`
  - `toClassGroup_eq_one_iff` : exactness at `K⟮∅, n⟯` (`ker toClassGroup = range fromUnit`)
  - `toClassGroup_ker_eq_fromUnitLift_range` : `ker toClassGroup = range fromUnitLift`
  - `fromUnitLift_injective` : re-export of injectivity of `Rˣ / (Rˣ)ⁿ →* K⟮∅, n⟯`
  - `toClassGroup_surjective_torsion` : surjectivity onto `n`-torsion `Cl(R)[n]`
  - `selmerEmptyTwoEquivOfOddClassNumber` : for a number field `K` with odd class number,
      `(𝓞 K)ˣ ⧸ (powMonoidHom 2).range ≃* K⟮∅, 2⟯`
  - `selmerEmptyTwoEquivOfClassNumberOne` : specialization to `NumberField.classNumber K = 1`.
-/

import Mathlib.RingTheory.DedekindDomain.SelmerGroup
import Mathlib.RingTheory.DedekindDomain.Factorization
import Mathlib.RingTheory.ClassGroup.Basic
import Mathlib.NumberTheory.NumberField.ClassNumber

namespace Wall2SelmerExactSeq

open scoped nonZeroDivisors NumberField
open IsDedekindDomain IsDedekindDomain.selmerGroup FractionalIdeal

local notation K "⟮" S "," n "⟯" => @selmerGroup _ _ _ K _ _ _ S n

section ValuationAndCount

variable {R : Type*} [CommRing R] [IsDedekindDomain R]
  {K : Type*} [Field K] [Algebra R K] [IsFractionRing R K]

/-- The additive `v`-adic valuation on `Kˣ` is the negative of the fractional-ideal
    multiplicity `FractionalIdeal.count K v` of the principal fractional ideal `(x)`. -/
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

/-- Membership in `K⟮∅, n⟯` holds iff every height-one prime count of `(x)` is divisible by `n`. -/
theorem dvd_count_of_mem_selmerEmpty {n : ℕ} {x : Kˣ}
    (hx : (QuotientGroup.mk x : Kˣ ⧸ (powMonoidHom n : Kˣ →* Kˣ).range) ∈
      K⟮(∅ : Set (HeightOneSpectrum R)), n⟯)
    (v : HeightOneSpectrum R) :
    (n : ℤ) ∣ FractionalIdeal.count K v (spanSingleton R⁰ (x : K)) := by
  have hv := hx v (Set.notMem_empty v)
  have h1 : (Int.quotientZMultiplesNatEquivZMod n)
      (QuotientAddGroup.mk (Multiplicative.toAdd (v.valuationOfNeZero x))) = 0 := by
    have hv' : Multiplicative.toAdd (v.valuationOfNeZeroMod n (QuotientGroup.mk x)) = 0 := by
      rw [hv]; rfl
    exact hv'
  have h2 : (QuotientAddGroup.mk (Multiplicative.toAdd (v.valuationOfNeZero x)) :
      ℤ ⧸ AddSubgroup.zmultiples (n : ℤ)) = 0 :=
    (Int.quotientZMultiplesNatEquivZMod n).injective (by simpa using h1)
  rw [QuotientAddGroup.eq_zero_iff, AddSubgroup.mem_zmultiples_iff] at h2
  rcases h2 with ⟨k, hk⟩
  rw [toAdd_valuationOfNeZero_eq_neg_count, smul_eq_mul] at hk
  refine ⟨-k, ?_⟩
  linarith [hk]

/-- Converse: if `n` divides every height-one prime count of `(x)`, then `[x] ∈ K⟮∅, n⟯`. -/
theorem mem_selmerEmpty_of_dvd_count {n : ℕ} {x : Kˣ}
    (h : ∀ v : HeightOneSpectrum R,
      (n : ℤ) ∣ FractionalIdeal.count K v (spanSingleton R⁰ (x : K))) :
    (QuotientGroup.mk x : Kˣ ⧸ (powMonoidHom n : Kˣ →* Kˣ).range) ∈
      K⟮(∅ : Set (HeightOneSpectrum R)), n⟯ := by
  intro v _
  rcases h v with ⟨k, hk⟩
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

/-- Taking `n`-th powers on `(FractionalIdeal R⁰ K)ˣ` is injective for `n > 0`. -/
theorem fractionalIdeal_unit_pow_injective {n : ℕ} (hn : 0 < n)
    {I J : (FractionalIdeal R⁰ K)ˣ} (h : I ^ n = J ^ n) : I = J := by
  apply fractionalIdeal_unit_ext_count
  intro v
  have hc := congrArg (fun U : (FractionalIdeal R⁰ K)ˣ =>
    FractionalIdeal.count K v (U : FractionalIdeal R⁰ K)) h
  simp only [Units.val_pow_eq_pow_val, FractionalIdeal.count_pow] at hc
  have hn0 : (n : ℤ) ≠ 0 := Nat.cast_ne_zero.mpr hn.ne'
  exact mul_left_cancel₀ hn0 hc

/-- A principal fractional ideal `(z)` equals `1` iff `z` comes from a unit of `R`. -/
theorem spanSingleton_eq_one_iff_exists_unit {z : Kˣ} :
    spanSingleton R⁰ (z : K) = 1 ↔
      ∃ u : Rˣ, Units.map (algebraMap R K).toMonoidHom u = z := by
  constructor
  · intro hz
    have hle : spanSingleton R⁰ (z : K) ≤ (1 : FractionalIdeal R⁰ K) := hz.le
    have hle_inv : spanSingleton R⁰ ((z⁻¹ : Kˣ) : K) ≤ (1 : FractionalIdeal R⁰ K) := by
      have : spanSingleton R⁰ ((z⁻¹ : Kˣ) : K) = (spanSingleton R⁰ (z : K))⁻¹ := by
        rw [Units.val_inv_eq_inv_val, spanSingleton_inv]
      rw [this, hz, inv_one]
    have hz_mem : (z : K) ∈ (1 : FractionalIdeal R⁰ K) :=
      hle (mem_spanSingleton_self R⁰ (z : K))
    have hzi_mem : ((z⁻¹ : Kˣ) : K) ∈ (1 : FractionalIdeal R⁰ K) :=
      hle_inv (mem_spanSingleton_self R⁰ ((z⁻¹ : Kˣ) : K))
    rw [FractionalIdeal.mem_one_iff] at hz_mem hzi_mem
    rcases hz_mem with ⟨r, hr⟩
    rcases hzi_mem with ⟨s, hs⟩
    have hrs : r * s = 1 := by
      apply IsFractionRing.injective R K
      rw [map_mul, map_one, hr, hs, Units.val_inv_eq_inv_val, mul_inv_cancel₀ z.ne_zero]
    have hsr : s * r = 1 := by rw [mul_comm, hrs]
    refine ⟨⟨r, s, hrs, hsr⟩, Units.ext ?_⟩
    exact hr
  · rintro ⟨u, rfl⟩
    have hle : spanSingleton R⁰ (algebraMap R K u) ≤ (1 : FractionalIdeal R⁰ K) := by
      intro x hx
      rw [mem_spanSingleton] at hx
      rcases hx with ⟨a, rfl⟩
      rw [FractionalIdeal.mem_one_iff]
      exact ⟨a * u, by rw [Algebra.smul_def, map_mul]⟩
    have hle_inv : spanSingleton R⁰ (algebraMap R K (u⁻¹ : Rˣ)) ≤ (1 : FractionalIdeal R⁰ K) := by
      intro x hx
      rw [mem_spanSingleton] at hx
      rcases hx with ⟨a, rfl⟩
      rw [FractionalIdeal.mem_one_iff]
      exact ⟨a * (u⁻¹ : Rˣ), by rw [Algebra.smul_def, map_mul]⟩
    apply le_antisymm hle
    intro x hx
    rw [mem_spanSingleton]
    have hmul : spanSingleton R⁰ (algebraMap R K (u⁻¹ : Rˣ)) *
        spanSingleton R⁰ (algebraMap R K u) = 1 := by
      rw [spanSingleton_mul_spanSingleton, ← map_mul, Units.inv_mul, map_one, spanSingleton_one]
    have hx' : x * algebraMap R K (u⁻¹ : Rˣ) ∈ (1 : FractionalIdeal R⁰ K) := by
      rw [FractionalIdeal.mem_one_iff] at hx ⊢
      rcases hx with ⟨a, rfl⟩
      exact ⟨a * (u⁻¹ : Rˣ), by rw [map_mul]⟩
    rw [FractionalIdeal.mem_one_iff] at hx'
    rcases hx' with ⟨a, ha⟩
    refine ⟨a, ?_⟩
    rw [Algebra.smul_def, ha, mul_assoc, ← map_mul, Units.inv_mul, map_one, mul_one]

/-- Existence and uniqueness of the fractional-ideal `n`-th root of `(x)` when `n` divides
    all height-one valuations of `x`. -/
theorem existsUnique_nthRootIdeal {n : ℕ} (hn : 0 < n) {x : Kˣ}
    (hx : ∀ v : HeightOneSpectrum R,
      (n : ℤ) ∣ FractionalIdeal.count K v (spanSingleton R⁰ (x : K))) :
    ∃! J : (FractionalIdeal R⁰ K)ˣ, J ^ n = toPrincipalIdeal R K x := by
  let exps : HeightOneSpectrum R → ℤ := fun v =>
    FractionalIdeal.count K v (spanSingleton R⁰ (x : K)) / (n : ℤ)
  have hfin : ∀ᶠ v : HeightOneSpectrum R in Filter.cofinite, exps v = 0 := by
    filter_upwards [FractionalIdeal.finite_factors (spanSingleton R⁰ (x : K))] with v hv
    simp [exps, hv]
  let J₀ : FractionalIdeal R⁰ K :=
    ∏ᶠ v : HeightOneSpectrum R, (v.asIdeal : FractionalIdeal R⁰ K) ^ exps v
  have hJ₀_ne : J₀ ≠ 0 := by
    classical
    change (∏ᶠ v : HeightOneSpectrum R, (v.asIdeal : FractionalIdeal R⁰ K) ^ exps v) ≠ 0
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
  let J : (FractionalIdeal R⁰ K)ˣ := Units.mk0 J₀ hJ₀_ne
  have hJpow : J ^ n = toPrincipalIdeal R K x := by
    apply fractionalIdeal_unit_ext_count
    intro v
    rw [Units.val_pow_eq_pow_val, FractionalIdeal.count_pow, coe_toPrincipalIdeal]
    change (n : ℤ) * FractionalIdeal.count K v J₀ = _
    rw [FractionalIdeal.count_finprod K v exps hfin]
    exact Int.mul_ediv_cancel' (hx v)
  refine ⟨J, hJpow, fun J' hJ' => ?_⟩
  exact fractionalIdeal_unit_pow_injective hn (hJ'.trans hJpow.symm)

/-- The canonical fractional ideal `J` with `J ^ n = toPrincipalIdeal R K x`. -/
noncomputable def nthRootIdeal {n : ℕ} (hn : 0 < n) (x : Kˣ)
    (hx : ∀ v : HeightOneSpectrum R,
      (n : ℤ) ∣ FractionalIdeal.count K v (spanSingleton R⁰ (x : K))) :
    (FractionalIdeal R⁰ K)ˣ :=
  (existsUnique_nthRootIdeal hn hx).choose

theorem nthRootIdeal_pow {n : ℕ} (hn : 0 < n) (x : Kˣ)
    (hx : ∀ v : HeightOneSpectrum R,
      (n : ℤ) ∣ FractionalIdeal.count K v (spanSingleton R⁰ (x : K))) :
    (nthRootIdeal hn x hx) ^ n = toPrincipalIdeal R K x :=
  (existsUnique_nthRootIdeal hn hx).choose_spec.1

theorem eq_nthRootIdeal_of_pow_eq {n : ℕ} (hn : 0 < n) (x : Kˣ)
    (hx : ∀ v : HeightOneSpectrum R,
      (n : ℤ) ∣ FractionalIdeal.count K v (spanSingleton R⁰ (x : K)))
    {J : (FractionalIdeal R⁰ K)ˣ} (hJ : J ^ n = toPrincipalIdeal R K x) :
    J = nthRootIdeal hn x hx :=
  (existsUnique_nthRootIdeal hn hx).choose_spec.2 J hJ

/-- The underlying subgroup of `Kˣ` consisting of elements whose valuation at every
    height-one prime is divisible by `n`. -/
def selmerPreimage (n : ℕ) : Subgroup Kˣ :=
  K⟮(∅ : Set (HeightOneSpectrum R)), n⟯.comap
    (QuotientGroup.mk' (powMonoidHom n : Kˣ →* Kˣ).range)

theorem dvd_count_of_mem_selmerPreimage {n : ℕ} {x : Kˣ} (hx : x ∈ selmerPreimage (R := R) n) :
    ∀ v : HeightOneSpectrum R,
      (n : ℤ) ∣ FractionalIdeal.count K v (spanSingleton R⁰ (x : K)) :=
  dvd_count_of_mem_selmerEmpty hx

/-- The homomorphism `selmerPreimage n →* ClassGroup R` sending `x` to `[J]` with `J^n = (x)`. -/
noncomputable def toClassGroupPre {n : ℕ} (hn : 0 < n) :
    selmerPreimage (R := R) (K := K) n →* ClassGroup R where
  toFun x := ClassGroup.mk K (nthRootIdeal hn x.1 (dvd_count_of_mem_selmerPreimage x.2))
  map_one' := by
    have h1 : (1 : (FractionalIdeal R⁰ K)ˣ) =
        nthRootIdeal hn 1 (dvd_count_of_mem_selmerPreimage (1 : selmerPreimage (R := R) (K := K) n).2) :=
      eq_nthRootIdeal_of_pow_eq hn 1 _ (by rw [one_pow, map_one])
    change ClassGroup.mk K (nthRootIdeal hn 1 _) = 1
    rw [← h1, map_one]
  map_mul' x y := by
    have hmul :
        nthRootIdeal hn x.1 (dvd_count_of_mem_selmerPreimage x.2) *
          nthRootIdeal hn y.1 (dvd_count_of_mem_selmerPreimage y.2) =
        nthRootIdeal hn (x.1 * y.1) (dvd_count_of_mem_selmerPreimage (x * y).2) :=
      eq_nthRootIdeal_of_pow_eq hn (x.1 * y.1) _ (by
        rw [mul_pow, nthRootIdeal_pow, nthRootIdeal_pow, map_mul])
    change ClassGroup.mk K (nthRootIdeal hn (x.1 * y.1) _) = _
    rw [← hmul, map_mul]

private def selmerProj (n : ℕ) :
    selmerPreimage (R := R) (K := K) n →* K⟮(∅ : Set (HeightOneSpectrum R)), n⟯ where
  toFun x := ⟨QuotientGroup.mk x.1, x.2⟩
  map_one' := rfl
  map_mul' _ _ := rfl

private theorem selmerProj_surjective (n : ℕ) :
    Function.Surjective (selmerProj (R := R) (K := K) n) := by
  rintro ⟨q, hq⟩
  obtain ⟨x, rfl⟩ := QuotientGroup.mk_surjective q
  exact ⟨⟨x, hq⟩, rfl⟩

private theorem selmerProj_ker_le {n : ℕ} (hn : 0 < n) :
    (selmerProj (R := R) (K := K) n).ker ≤ (toClassGroupPre (R := R) (K := K) hn).ker := by
  intro ⟨x, hx⟩ hxk
  have hq1 : (QuotientGroup.mk x : Kˣ ⧸ (powMonoidHom n : Kˣ →* Kˣ).range) = 1 :=
    congrArg Subtype.val hxk
  rw [QuotientGroup.eq_one_iff] at hq1
  rcases hq1 with ⟨y, hy⟩
  have hmem : y ^ n ∈ selmerPreimage (R := R) (K := K) n := by
    rw [show y ^ n = (powMonoidHom n : Kˣ →* Kˣ) y from rfl, hy]
    exact hx
  have hdvd : ∀ v : HeightOneSpectrum R,
      (n : ℤ) ∣ FractionalIdeal.count K v (spanSingleton R⁰ ((y ^ n : Kˣ) : K)) :=
    dvd_count_of_mem_selmerPreimage hmem
  have hroot : toPrincipalIdeal R K y = nthRootIdeal hn (y ^ n) hdvd :=
    eq_nthRootIdeal_of_pow_eq hn (y ^ n) hdvd (by rw [← map_pow])
  change ClassGroup.mk K (nthRootIdeal hn x (dvd_count_of_mem_selmerPreimage hx)) = 1
  have hx_eq : x = y ^ n := hy.symm
  subst hx_eq
  rw [← hroot]
  exact ClassGroup.mk_eq_one_iff.mpr ⟨⟨(y : K), by simp⟩⟩

/-- The connecting homomorphism `K⟮∅, n⟯ →* ClassGroup R` in the fundamental
    Selmer exact sequence `1 → Rˣ/(Rˣ)ⁿ → K⟮∅, n⟯ → Cl(R)[n] → 1`. -/
noncomputable def toClassGroup {n : ℕ} [hn : Fact (0 < n)] :
    K⟮(∅ : Set (HeightOneSpectrum R)), n⟯ →* ClassGroup R :=
  (QuotientGroup.lift (selmerProj (R := R) (K := K) n).ker
    (toClassGroupPre (R := R) (K := K) hn.out)
    (selmerProj_ker_le hn.out)).comp
    (QuotientGroup.quotientKerEquivOfSurjective
      (selmerProj (R := R) (K := K) n)
      (selmerProj_surjective n)).symm.toMonoidHom

/-- Characterization of `toClassGroup`: if `J ^ n = (x)`, then `toClassGroup [x] = [J]`. -/
theorem toClassGroup_apply_of_pow_eq {n : ℕ} [hn : Fact (0 < n)] {x : Kˣ}
    (hx : (QuotientGroup.mk x : Kˣ ⧸ (powMonoidHom n : Kˣ →* Kˣ).range) ∈
      K⟮(∅ : Set (HeightOneSpectrum R)), n⟯)
    {J : (FractionalIdeal R⁰ K)ˣ} (hJ : J ^ n = toPrincipalIdeal R K x) :
    toClassGroup (R := R) (K := K) (n := n) ⟨QuotientGroup.mk x, hx⟩ = ClassGroup.mk K J := by
  unfold toClassGroup
  have heq :
      (QuotientGroup.quotientKerEquivOfSurjective
        (selmerProj (R := R) (K := K) n) (selmerProj_surjective n)).symm
        ⟨QuotientGroup.mk x, hx⟩ = QuotientGroup.mk ⟨x, hx⟩ := by
    apply (QuotientGroup.quotientKerEquivOfSurjective
      (selmerProj (R := R) (K := K) n) (selmerProj_surjective n)).injective
    rw [MulEquiv.apply_symm_apply]
    rfl
  rw [MonoidHom.comp_apply, MulEquiv.coe_toMonoidHom, heq, QuotientGroup.lift_mk]
  change ClassGroup.mk K (nthRootIdeal hn.out x (dvd_count_of_mem_selmerPreimage hx)) =
    ClassGroup.mk K J
  rw [← eq_nthRootIdeal_of_pow_eq hn.out x (dvd_count_of_mem_selmerPreimage hx) hJ]

/-- The image of `toClassGroup` lands in the `n`-torsion subgroup `Cl(R)[n]`. -/
theorem toClassGroup_pow_eq_one {n : ℕ} [hn : Fact (0 < n)]
    (x : K⟮(∅ : Set (HeightOneSpectrum R)), n⟯) :
    (toClassGroup (R := R) (K := K) (n := n) x) ^ n = 1 := by
  rcases x with ⟨q, hq⟩
  obtain ⟨k, rfl⟩ := QuotientGroup.mk_surjective q
  have hpow := nthRootIdeal_pow hn.out k (dvd_count_of_mem_selmerEmpty hq)
  rw [toClassGroup_apply_of_pow_eq hq hpow, ← map_pow, hpow]
  exact ClassGroup.mk_eq_one_iff.mpr ⟨⟨(k : K), by simp⟩⟩

/-- Exactness at `K⟮∅, n⟯`: `toClassGroup x = 1 ↔ x ∈ (fromUnit).range`. -/
theorem toClassGroup_eq_one_iff {n : ℕ} [hn : Fact (0 < n)]
    (x : K⟮(∅ : Set (HeightOneSpectrum R)), n⟯) :
    toClassGroup (R := R) (K := K) (n := n) x = 1 ↔
      x ∈ (fromUnit (R := R) (K := K) (n := n)).range := by
  constructor
  · intro hx1
    rcases x with ⟨q, hq⟩
    obtain ⟨k, rfl⟩ := QuotientGroup.mk_surjective q
    let J := nthRootIdeal hn.out k (dvd_count_of_mem_selmerEmpty hq)
    have hJpow : J ^ n = toPrincipalIdeal R K k :=
      nthRootIdeal_pow hn.out k (dvd_count_of_mem_selmerEmpty hq)
    rw [toClassGroup_apply_of_pow_eq hq hJpow, ClassGroup.mk_eq_one_iff] at hx1
    obtain ⟨y, hy⟩ := @Submodule.IsPrincipal.principal _ _ _ _ _ _ hx1
    have hJspan : (J : FractionalIdeal R⁰ K) = spanSingleton R⁰ y := by
      apply Subtype.coe_injective
      simp only [val_eq_coe, hy, coe_spanSingleton]
    have hy0 : y ≠ 0 := by
      intro hy0
      apply J.ne_zero
      simp [hJspan, hy0]
    let yu : Kˣ := Units.mk0 y hy0
    have hJeq : J = toPrincipalIdeal R K yu :=
      Units.ext (by rw [hJspan, coe_toPrincipalIdeal]; rfl)
    have hpeq : toPrincipalIdeal R K (yu ^ n) = toPrincipalIdeal R K k := by
      rw [map_pow, ← hJeq, hJpow]
    have h1 : spanSingleton R⁰ ((k * (yu ^ n)⁻¹ : Kˣ) : K) = 1 := by
      change spanSingleton R⁰ ((k * (yu ^ n)⁻¹ : Kˣ) : K) =
        ((1 : (FractionalIdeal R⁰ K)ˣ) : FractionalIdeal R⁰ K)
      rw [← toPrincipalIdeal_eq_iff, map_mul, map_inv, hpeq, mul_inv_cancel]
    obtain ⟨u, hu⟩ := spanSingleton_eq_one_iff_exists_unit.mp h1
    refine ⟨u, ?_⟩
    apply Subtype.ext
    change QuotientGroup.mk (Units.map (algebraMap R K).toMonoidHom u) = QuotientGroup.mk k
    rw [hu, QuotientGroup.eq]
    have hinv : (k * (yu ^ n)⁻¹)⁻¹ * k = yu ^ n := by
      rw [mul_inv_rev, inv_inv, mul_assoc, inv_mul_cancel, mul_one]
    rw [hinv]
    exact ⟨yu, rfl⟩
  · rintro ⟨u, rfl⟩
    have hu1 : (1 : (FractionalIdeal R⁰ K)ˣ) ^ n =
        toPrincipalIdeal R K (Units.map (algebraMap R K).toMonoidHom u) := by
      rw [one_pow, eq_comm, toPrincipalIdeal_eq_iff]
      exact spanSingleton_eq_one_iff_exists_unit.mpr ⟨u, rfl⟩
    let hmem : (QuotientGroup.mk (Units.map (algebraMap R K).toMonoidHom u) :
        Kˣ ⧸ (powMonoidHom n : Kˣ →* Kˣ).range) ∈
        K⟮(∅ : Set (HeightOneSpectrum R)), n⟯ :=
      fun v _ => v.valuation_of_unit_mod_eq n u
    exact (toClassGroup_apply_of_pow_eq (R := R) (K := K) (n := n) hmem hu1).trans (map_one _)

/-- The kernel of `toClassGroup` equals the range of `fromUnitLift`. -/
theorem toClassGroup_ker_eq_fromUnitLift_range {n : ℕ} [Fact (0 < n)] :
    (toClassGroup (R := R) (K := K) (n := n)).ker =
      (fromUnitLift (R := R) (K := K) (n := n)).range := by
  ext x
  rw [MonoidHom.mem_ker, toClassGroup_eq_one_iff]
  constructor
  · rintro ⟨u, rfl⟩
    refine ⟨QuotientGroup.mk u, ?_⟩
    change QuotientGroup.kerLift (fromUnit (R := R) (K := K) (n := n))
        ((QuotientGroup.quotientMulEquivOfEq (fromUnit_ker (R := R) (K := K) (n := n))).symm
          (QuotientGroup.mk u)) = fromUnit u
    rfl
  · rintro ⟨q, rfl⟩
    obtain ⟨u, rfl⟩ := QuotientGroup.mk_surjective q
    refine ⟨u, ?_⟩
    change fromUnit u = QuotientGroup.kerLift (fromUnit (R := R) (K := K) (n := n))
        ((QuotientGroup.quotientMulEquivOfEq (fromUnit_ker (R := R) (K := K) (n := n))).symm
          (QuotientGroup.mk u))
    rfl

/-- Re-export of injectivity of `Rˣ / (Rˣ)ⁿ →* K⟮∅, n⟯`. -/
theorem fromUnitLift_injective {n : ℕ} [Fact (0 < n)] :
    Function.Injective (selmerGroup.fromUnitLift (R := R) (K := K) (n := n)) :=
  selmerGroup.fromUnitLift_injective

/-- Surjectivity onto the `n`-torsion subgroup `Cl(R)[n]`. -/
theorem toClassGroup_surjective_torsion {n : ℕ} [Fact (0 < n)]
    (c : ClassGroup R) (hc : c ^ n = 1) :
    ∃ x : K⟮(∅ : Set (HeightOneSpectrum R)), n⟯,
      toClassGroup (R := R) (K := K) (n := n) x = c := by
  revert hc
  refine ClassGroup.induction (R := R) K (fun J hc => ?_) c
  have hpow1 : ClassGroup.mk (R := R) K (J ^ n) = 1 := by
    rwa [map_pow]
  rw [ClassGroup.mk_eq_one_iff] at hpow1
  obtain ⟨k, hk⟩ := @Submodule.IsPrincipal.principal _ _ _ _ _ _ hpow1
  have hspan : ((J ^ n : (FractionalIdeal R⁰ K)ˣ) : FractionalIdeal R⁰ K) =
      spanSingleton R⁰ k := by
    apply Subtype.coe_injective
    simp only [val_eq_coe, hk, coe_spanSingleton]
  have hk0 : k ≠ 0 := by
    intro h0
    apply (J ^ n).ne_zero
    simp [hspan, h0]
  let ku : Kˣ := Units.mk0 k hk0
  have hJpow : J ^ n = toPrincipalIdeal R K ku :=
    Units.ext (by rw [hspan, coe_toPrincipalIdeal]; rfl)
  have hdvd : ∀ v : HeightOneSpectrum R,
      (n : ℤ) ∣ FractionalIdeal.count K v (spanSingleton R⁰ (ku : K)) := by
    intro v
    refine ⟨FractionalIdeal.count K v (J : FractionalIdeal R⁰ K), ?_⟩
    have hcount := congrArg (fun U : (FractionalIdeal R⁰ K)ˣ =>
      FractionalIdeal.count K v (U : FractionalIdeal R⁰ K)) hJpow
    rw [Units.val_pow_eq_pow_val, FractionalIdeal.count_pow, coe_toPrincipalIdeal] at hcount
    exact hcount.symm
  have hmem : (QuotientGroup.mk ku : Kˣ ⧸ (powMonoidHom n : Kˣ →* Kˣ).range) ∈
      K⟮(∅ : Set (HeightOneSpectrum R)), n⟯ :=
    mem_selmerEmpty_of_dvd_count hdvd
  exact ⟨⟨QuotientGroup.mk ku, hmem⟩, toClassGroup_apply_of_pow_eq hmem hJpow⟩

/-- `toClassGroup` bundled with target `Cl(R)[n] = (powMonoidHom n).ker`. -/
noncomputable def toClassGroupTorsion {n : ℕ} [Fact (0 < n)] :
    K⟮(∅ : Set (HeightOneSpectrum R)), n⟯ →*
      (powMonoidHom n : ClassGroup R →* ClassGroup R).ker :=
  (toClassGroup (R := R) (K := K) (n := n)).codRestrict
    (powMonoidHom n : ClassGroup R →* ClassGroup R).ker
    (fun x => by
      change (toClassGroup (R := R) (K := K) (n := n) x) ^ n = 1
      exact toClassGroup_pow_eq_one x)

theorem toClassGroupTorsion_surjective {n : ℕ} [Fact (0 < n)] :
    Function.Surjective (toClassGroupTorsion (R := R) (K := K) (n := n)) := by
  rintro ⟨c, hc⟩
  obtain ⟨x, hx⟩ := toClassGroup_surjective_torsion (R := R) (K := K) c hc
  exact ⟨x, Subtype.ext hx⟩

end ValuationAndCount

section NumberFieldTwo

variable (K : Type*) [Field K] [NumberField K]

private instance : Fact (0 < 2) := ⟨by decide⟩

/-- For a number field `K` with odd class number, `fromUnitLift` is a multiplicative
    equivalence `(𝓞 K)ˣ ⧸ (powMonoidHom 2).range ≃* K⟮∅, 2⟯`. -/
noncomputable def selmerEmptyTwoEquivOfOddClassNumber
    (hodd : Odd (NumberField.classNumber K)) :
    (𝓞 K)ˣ ⧸ (powMonoidHom 2 : (𝓞 K)ˣ →* (𝓞 K)ˣ).range ≃*
      K⟮(∅ : Set (HeightOneSpectrum (𝓞 K))), 2⟯ := by
  apply MulEquiv.ofBijective (selmerGroup.fromUnitLift (R := 𝓞 K) (K := K) (n := 2))
  refine ⟨fromUnitLift_injective, ?_⟩
  intro x
  have hsq : (toClassGroup (R := 𝓞 K) (K := K) (n := 2) x) ^ 2 = 1 :=
    toClassGroup_pow_eq_one x
  have hcop : Nat.Coprime 2 (Fintype.card (ClassGroup (𝓞 K))) := by
    rw [show Fintype.card (ClassGroup (𝓞 K)) = NumberField.classNumber K from rfl]
    exact hodd.coprime_two_left
  have hc1 : toClassGroup (R := 𝓞 K) (K := K) (n := 2) x = 1 := by
    rw [← orderOf_eq_one_iff, ← Nat.dvd_one, ← hcop, Nat.dvd_gcd_iff]
    exact ⟨orderOf_dvd_of_pow_eq_one hsq, orderOf_dvd_card⟩
  have hxrange : x ∈ (selmerGroup.fromUnitLift (R := 𝓞 K) (K := K) (n := 2)).range := by
    rw [← toClassGroup_ker_eq_fromUnitLift_range]
    exact hc1
  exact hxrange

/-- Specialization to class number `1`: `(𝓞 K)ˣ ⧸ (powMonoidHom 2).range ≃* K⟮∅, 2⟯`. -/
noncomputable def selmerEmptyTwoEquivOfClassNumberOne
    (h1 : NumberField.classNumber K = 1) :
    (𝓞 K)ˣ ⧸ (powMonoidHom 2 : (𝓞 K)ˣ →* (𝓞 K)ˣ).range ≃*
      K⟮(∅ : Set (HeightOneSpectrum (𝓞 K))), 2⟯ :=
  selmerEmptyTwoEquivOfOddClassNumber K (by rw [h1]; exact odd_one)

end NumberFieldTwo

#print axioms toAdd_valuationOfNeZero_eq_neg_count
#print axioms dvd_count_of_mem_selmerEmpty
#print axioms mem_selmerEmpty_of_dvd_count
#print axioms existsUnique_nthRootIdeal
#print axioms toClassGroup
#print axioms toClassGroup_apply_of_pow_eq
#print axioms toClassGroup_pow_eq_one
#print axioms toClassGroup_eq_one_iff
#print axioms toClassGroup_ker_eq_fromUnitLift_range
#print axioms fromUnitLift_injective
#print axioms toClassGroup_surjective_torsion
#print axioms toClassGroupTorsion_surjective
#print axioms selmerEmptyTwoEquivOfOddClassNumber
#print axioms selmerEmptyTwoEquivOfClassNumberOne

end Wall2SelmerExactSeq
