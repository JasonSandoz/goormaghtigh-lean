/-
  Wall 2: Unconditional irreducibility of the defining polynomial
    g_{2t}(X) = X^{2t-1} + 4 * ∑_{i=0}^{2t-2} X^i ∈ ℤ[X]
  over ℤ and ℚ for ALL t ≥ 2, construction of the concrete degree-(2t-1)
  number field K_t = ℚ[X] / (g_{2t}(X)), and total 2-adic ramification
  for ALL t ≥ 2 (`namespace Wall2GPolyIrreducible`).

  Standalone Mathlib-only Lean 4 (zero `drafts.*` imports, zero `OAI` imports,
  zero `sorry`, zero `native_decide`, standard axioms only).

  Honesty / status note:
  - `R1.H2` remains OPEN.
  - This file proves unconditionally for ALL `t ≥ 2`:
    1. Structural identities for `gPoly t` (matching `Wall2Padic2ConcreteTie.gPoly`
       verbatim): explicit piecewise coefficients, `natDegree = 2*t - 1`, `Monic`,
       `coeff 0 = 4`, `(X - 1) * gPoly t = X^{2t} + 3 * X^{2t-1} - 4`, and
       `(gPoly t).eval 1 = 8*t - 3`.
    2. Elementary irreducibility of `gPoly t` over `ℤ` (via mod-2 factorization
       of monic divisors of `X^{2t-1}` and 4-adic contradiction at the middle
       degree `min(d, e)`) and over `ℚ` (via Gauss's lemma).
    3. The concrete number field `Kt t := AdjoinRoot (gPolyRat t)` with
       `Field (Kt t)` (for `[Fact (2 ≤ t)]`), `Module.finrank ℚ (Kt t) = 2*t - 1`,
       root `zRoot t`, geometric sum `geomKt t`, base-point element `d0Kt t`,
       and nonvanishing / algebraic identities.
    4. Total `2`-adic ramification for ANY field `L` with an additive valuation
       `v : AddValuation L (WithTop ℤ)`, `v(2) = e > 0`, and a root `z` of
       `gPoly t`: `0 < v z`, `(2*t - 1) * vz = 2 * e`, `(2*t - 1) ∣ e`,
       `2 ∣ vz`, and under `v(2) = 2*t - 1`: `v z = 2` and `v (2 / z^{t-1}) = 1`.
  - This does NOT resolve `R1.H2`: it supplies the unconditional all-`t ≥ 2`
    defining-polynomial irreducibility, field construction, and ramification
    facts used in the Wall-2 descent pipeline.
-/

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Field.ZMod
import Mathlib.Algebra.Polynomial.BigOperators
import Mathlib.Algebra.Polynomial.Degree.Lemmas
import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Algebra.Polynomial.FieldDivision
import Mathlib.Data.Finset.Basic
import Mathlib.Data.Nat.GCD.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.RingTheory.AdjoinRoot
import Mathlib.LinearAlgebra.Dimension.Finrank
import Mathlib.RingTheory.Polynomial.Basic
import Mathlib.RingTheory.Polynomial.GaussLemma
import Mathlib.RingTheory.UniqueFactorizationDomain.Basic
import Mathlib.RingTheory.Valuation.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

namespace Wall2GPolyIrreducible

open scoped BigOperators
open Polynomial

/-! ### 1. Definition and basic structural properties -/

/-- The Wall-2 defining polynomial `g_{2t}(X) = X^{2t-1} + 4 ∑_{i=0}^{2t-2} X^i ∈ ℤ[X]`.
Matches `Wall2Padic2ConcreteTie.gPoly` verbatim. -/
noncomputable def gPoly (t : ℕ) : Polynomial ℤ :=
  X ^ (2 * t - 1) + 4 * ∑ i ∈ Finset.range (2 * t - 1), X ^ i

/-- Explicit piecewise formula for the coefficients of `gPoly t`. -/
theorem gPoly_coeff (t : ℕ) (i : ℕ) :
    (gPoly t).coeff i =
      if i = 2 * t - 1 then 1
      else if i < 2 * t - 1 then 4
      else 0 := by
  unfold gPoly
  rw [coeff_add, coeff_X_pow]
  have h4 : (4 : Polynomial ℤ) = C 4 := (map_ofNat C 4).symm
  rw [h4, coeff_C_mul, finsetSum_coeff]
  have hsum : ∑ j ∈ Finset.range (2 * t - 1), (X ^ j : Polynomial ℤ).coeff i =
      if i < 2 * t - 1 then 1 else 0 := by
    simp only [coeff_X_pow]
    by_cases hi : i < 2 * t - 1
    · rw [ite_eq_left hi, Finset.sum_eq_single i]
      · simp
      · intro j _ hj; simp [hj.symm]
      · intro h; exact (h (Finset.mem_range.mpr hi)).elim
    · rw [ite_eq_right hi]
      apply Finset.sum_eq_zero
      intro j hj
      have hjlt : j < 2 * t - 1 := Finset.mem_range.mp hj
      simp [show i ≠ j by omega]
  rw [hsum]
  by_cases h1 : i = 2 * t - 1
  · subst h1; simp
  · by_cases h2 : i < 2 * t - 1
    · simp [h1, h2]
    · simp [h1, h2]

theorem gPoly_coeff_top (t : ℕ) : (gPoly t).coeff (2 * t - 1) = 1 := by
  simp [gPoly_coeff]

theorem gPoly_coeff_lt (t : ℕ) {i : ℕ} (hi : i < 2 * t - 1) : (gPoly t).coeff i = 4 := by
  simp [gPoly_coeff, hi, show i ≠ 2 * t - 1 by omega]

theorem gPoly_coeff_gt (t : ℕ) {i : ℕ} (hi : 2 * t - 1 < i) : (gPoly t).coeff i = 0 := by
  simp [gPoly_coeff, show i ≠ 2 * t - 1 by omega, show ¬ i < 2 * t - 1 by omega]

theorem gPoly_coeff_zero (t : ℕ) (ht : 2 ≤ t) : (gPoly t).coeff 0 = 4 :=
  gPoly_coeff_lt t (by omega)

theorem gPoly_natDegree (t : ℕ) (ht : 2 ≤ t) : (gPoly t).natDegree = 2 * t - 1 := by
  let _ := ht
  apply Polynomial.natDegree_eq_of_le_of_coeff_ne_zero
  · rw [Polynomial.natDegree_le_iff_coeff_eq_zero]
    intro i hi
    exact gPoly_coeff_gt t hi
  · rw [gPoly_coeff_top]
    norm_num

theorem gPoly_monic (t : ℕ) (ht : 2 ≤ t) : (gPoly t).Monic := by
  rw [Polynomial.Monic, Polynomial.leadingCoeff, gPoly_natDegree t ht, gPoly_coeff_top]

theorem gPoly_geom_identity (t : ℕ) (ht : 2 ≤ t) :
    (X - 1) * gPoly t = X ^ (2 * t) + 3 * X ^ (2 * t - 1) - 4 := by
  unfold gPoly
  have hgs : (X - 1 : Polynomial ℤ) * ∑ i ∈ Finset.range (2 * t - 1), X ^ i =
      X ^ (2 * t - 1) - 1 := by
    rw [mul_comm]
    exact geom_sum_mul (X : Polynomial ℤ) (2 * t - 1)
  have hpow : (X : Polynomial ℤ) * X ^ (2 * t - 1) = X ^ (2 * t) := by
    rw [← pow_succ', show 2 * t - 1 + 1 = 2 * t by omega]
  calc (X - 1 : Polynomial ℤ) * (X ^ (2 * t - 1) + 4 * ∑ i ∈ Finset.range (2 * t - 1), X ^ i)
      = X * X ^ (2 * t - 1) - X ^ (2 * t - 1)
        + 4 * ((X - 1) * ∑ i ∈ Finset.range (2 * t - 1), X ^ i) := by ring
    _ = X ^ (2 * t) - X ^ (2 * t - 1) + 4 * (X ^ (2 * t - 1) - 1) := by rw [hpow, hgs]
    _ = X ^ (2 * t) + 3 * X ^ (2 * t - 1) - 4 := by ring

theorem gPoly_eval_one (t : ℕ) (ht : 2 ≤ t) : (gPoly t).eval 1 = 8 * (t : ℤ) - 3 := by
  unfold gPoly
  simp [Polynomial.eval_add, Polynomial.eval_mul, Polynomial.eval_pow,
    Polynomial.eval_X, Polynomial.eval_finsetSum]
  omega

/-! ### 2. Elementary irreducibility over `ℤ` and `ℚ` for all `t ≥ 2` -/

private theorem monic_eq_X_pow_of_dvd_X_pow {K : Type*} [Field K] {p : Polynomial K} {n : ℕ}
    (hp : p.Monic) (hdvd : p ∣ X ^ n) :
    p = X ^ p.natDegree := by
  obtain ⟨k, _, hassoc⟩ := (dvd_prime_pow Polynomial.prime_X n).mp hdvd
  have heq : p = X ^ k :=
    Polynomial.eq_of_monic_of_associated hp (Polynomial.monic_X_pow k) hassoc
  have hk : p.natDegree = k := by
    rw [heq, Polynomial.natDegree_X_pow]
  rw [hk]
  exact heq

private theorem two_dvd_coeff_of_map_zmod2_eq_X_pow {f : Polynomial ℤ} {d i : ℕ}
    (hmap : f.map (Int.castRingHom (ZMod 2)) = X ^ d) (hi : i < d) :
    (2 : ℤ) ∣ f.coeff i := by
  have hc := congrArg (fun p => p.coeff i) hmap
  rw [Polynomial.coeff_map, Polynomial.coeff_X_pow, ite_eq_right (by omega)] at hc
  exact (ZMod.intCast_zmod_eq_zero_iff_dvd (f.coeff i) 2).mp hc

private theorem not_four_dvd_of_mul_eq_four_of_even {a b : ℤ}
    (hmul : a * b = 4) (ha : (2 : ℤ) ∣ a) (hb : (2 : ℤ) ∣ b) :
    ¬ (4 : ℤ) ∣ b := by
  rcases ha with ⟨a', rfl⟩
  rcases hb with ⟨b', rfl⟩
  intro h4
  rcases h4 with ⟨c, hc⟩
  have hab : a' * b' = 1 := by linarith
  have hb'_eq : b' = 2 * c := by omega
  have h2dvd1 : (2 : ℤ) ∣ 1 := ⟨a' * c, by rw [hb'_eq] at hab; linarith⟩
  norm_num at h2dvd1

private theorem gPoly_no_monic_factor (t : ℕ) (ht : 2 ≤ t)
    {f h : Polynomial ℤ} (hf_mon : f.Monic) (hh_mon : h.Monic)
    (hmul : f * h = gPoly t) (hf_pos : 0 < f.natDegree) (hh_pos : 0 < h.natDegree)
    (hle : f.natDegree < h.natDegree) : False := by
  have hsum_deg : f.natDegree + h.natDegree = 2 * t - 1 := by
    rw [← Polynomial.natDegree_mul hf_mon.ne_zero hh_mon.ne_zero, hmul, gPoly_natDegree t ht]
  let φ : ℤ →+* ZMod 2 := Int.castRingHom (ZMod 2)
  have h4_zero : (4 : Polynomial ℤ).map φ = 0 := by
    have hφ4 : φ 4 = 0 := by
      change ((4 : ℤ) : ZMod 2) = 0
      decide
    rw [← map_ofNat (C : ℤ →+* Polynomial ℤ) 4, Polynomial.map_C, hφ4, map_zero]
  have hmap_g : (gPoly t).map φ = X ^ (2 * t - 1) := by
    unfold gPoly
    rw [Polynomial.map_add, Polynomial.map_pow, Polynomial.map_X,
      Polynomial.map_mul, h4_zero, zero_mul, add_zero]
  have hmap_mul : f.map φ * h.map φ = X ^ (2 * t - 1) := by
    rw [← Polynomial.map_mul, hmul, hmap_g]
  have hf_map_mon : (f.map φ).Monic := hf_mon.map φ
  have hh_map_mon : (h.map φ).Monic := hh_mon.map φ
  have hf_map_eq : f.map φ = X ^ f.natDegree := by
    have h1 := monic_eq_X_pow_of_dvd_X_pow hf_map_mon ⟨h.map φ, hmap_mul.symm⟩
    rwa [hf_mon.natDegree_map] at h1
  have hh_map_eq : h.map φ = X ^ h.natDegree := by
    have h1 := monic_eq_X_pow_of_dvd_X_pow hh_map_mon ⟨f.map φ, by rw [mul_comm]; exact hmap_mul.symm⟩
    rwa [hh_mon.natDegree_map] at h1
  have hf_even : ∀ i < f.natDegree, (2 : ℤ) ∣ f.coeff i :=
    fun i hi => two_dvd_coeff_of_map_zmod2_eq_X_pow hf_map_eq hi
  have hh_even : ∀ j < h.natDegree, (2 : ℤ) ∣ h.coeff j :=
    fun j hj => two_dvd_coeff_of_map_zmod2_eq_X_pow hh_map_eq hj
  have hconst_mul : f.coeff 0 * h.coeff 0 = 4 := by
    have hc := congrArg (fun p => p.coeff 0) hmul
    rw [Polynomial.coeff_mul, Finset.Nat.sum_antidiagonal_eq_sum_range_succ (fun i j => f.coeff i * h.coeff j)] at hc
    simpa [gPoly_coeff_zero t ht] using hc
  have hnot4_h0 : ¬ (4 : ℤ) ∣ h.coeff 0 :=
    not_four_dvd_of_mul_eq_four_of_even hconst_mul (hf_even 0 hf_pos) (hh_even 0 hh_pos)
  set d := f.natDegree
  have hcoeff_d : (f * h).coeff d = 4 := by
    rw [hmul, gPoly_coeff_lt t (by omega)]
  have hexpand : (f * h).coeff d =
      (∑ i ∈ Finset.range d, f.coeff i * h.coeff (d - i)) + f.coeff d * h.coeff 0 := by
    rw [Polynomial.coeff_mul,
      Finset.Nat.sum_antidiagonal_eq_sum_range_succ (fun i j => f.coeff i * h.coeff j),
      Finset.sum_range_succ, Nat.sub_self]
  have hsum_dvd4 : (4 : ℤ) ∣ ∑ i ∈ Finset.range d, f.coeff i * h.coeff (d - i) := by
    apply Finset.dvd_sum
    intro i hi
    have hi_lt : i < d := Finset.mem_range.mp hi
    have h1 : (2 : ℤ) ∣ f.coeff i := hf_even i hi_lt
    have h2 : (2 : ℤ) ∣ h.coeff (d - i) := hh_even (d - i) (by omega)
    rcases h1 with ⟨a, ha⟩
    rcases h2 with ⟨b, hb⟩
    refine ⟨a * b, ?_⟩
    rw [ha, hb]
    ring
  have hfd : f.coeff d = 1 := hf_mon.leadingCoeff
  rw [hexpand, hfd, one_mul] at hcoeff_d
  have h4_h0 : (4 : ℤ) ∣ h.coeff 0 := by
    have h4_rhs : (4 : ℤ) ∣ (∑ i ∈ Finset.range d, f.coeff i * h.coeff (d - i)) + h.coeff 0 := by
      rw [hcoeff_d]
    exact (dvd_add_right hsum_dvd4).mp h4_rhs
  exact hnot4_h0 h4_h0

/-- `gPoly t` is irreducible over `ℤ` for ALL `t ≥ 2`. -/
theorem gPoly_irreducible_int (t : ℕ) (ht : 2 ≤ t) : Irreducible (gPoly t) := by
  have hg_mon : (gPoly t).Monic := gPoly_monic t ht
  have hg_deg : (gPoly t).natDegree = 2 * t - 1 := gPoly_natDegree t ht
  refine ⟨?_, ?_⟩
  · intro hu
    have h0 := Polynomial.natDegree_eq_zero_of_isUnit hu
    omega
  · intro f h hmul
    by_contra hcon
    push Not at hcon
    obtain ⟨hf_nu, hh_nu⟩ := hcon
    have hlead_mul : f.leadingCoeff * h.leadingCoeff = 1 := by
      have h1 := congrArg Polynomial.leadingCoeff hmul
      rw [hg_mon.leadingCoeff, Polynomial.leadingCoeff_mul] at h1
      exact h1.symm
    have hcf_unit : IsUnit f.leadingCoeff :=
      ⟨⟨f.leadingCoeff, h.leadingCoeff, hlead_mul, by rwa [mul_comm]⟩, rfl⟩
    have hch_unit : IsUnit h.leadingCoeff :=
      ⟨⟨h.leadingCoeff, f.leadingCoeff, by rwa [mul_comm], hlead_mul⟩, rfl⟩
    have hcf_sign : f.leadingCoeff = 1 ∨ f.leadingCoeff = -1 :=
      Int.isUnit_iff.mp hcf_unit
    have hf_ne : f ≠ 0 := by
      intro hf0; rw [hf0, zero_mul] at hmul; exact hg_mon.ne_zero hmul
    have hh_ne : h ≠ 0 := by
      intro hh0; rw [hh0, mul_zero] at hmul; exact hg_mon.ne_zero hmul
    have hdeg_sum : f.natDegree + h.natDegree = 2 * t - 1 := by
      rw [← Polynomial.natDegree_mul hf_ne hh_ne, ← hmul, hg_deg]
    have hf_pos : 0 < f.natDegree := by
      by_contra h0
      push Not at h0
      have hd0 : f.natDegree = 0 := by omega
      have hfeq : f = C f.leadingCoeff := by
        rw [Polynomial.leadingCoeff, hd0]
        exact Polynomial.eq_C_of_natDegree_eq_zero hd0
      rw [hfeq] at hf_nu
      exact hf_nu (hcf_unit.map C)
    have hh_pos : 0 < h.natDegree := by
      by_contra h0
      push Not at h0
      have hd0 : h.natDegree = 0 := by omega
      have hheq : h = C h.leadingCoeff := by
        rw [Polynomial.leadingCoeff, hd0]
        exact Polynomial.eq_C_of_natDegree_eq_zero hd0
      rw [hheq] at hh_nu
      exact hh_nu (hch_unit.map C)
    -- Normalize signs so both factors are monic.
    have ⟨f', h', hf'_mon, hh'_mon, hmul', hf'_deg, hh'_deg⟩ :
        ∃ f' h' : Polynomial ℤ, f'.Monic ∧ h'.Monic ∧ f' * h' = gPoly t ∧
          f'.natDegree = f.natDegree ∧ h'.natDegree = h.natDegree := by
      rcases hcf_sign with hf1 | hfn1
      · refine ⟨f, h, hf1, ?_, hmul.symm, rfl, rfl⟩
        rw [hf1, one_mul] at hlead_mul
        exact hlead_mul
      · refine ⟨-f, -h, ?_, ?_, ?_, Polynomial.natDegree_neg f, Polynomial.natDegree_neg h⟩
        · rw [Polynomial.Monic, Polynomial.leadingCoeff_neg, hfn1]; norm_num
        · rw [hfn1] at hlead_mul
          rw [Polynomial.Monic, Polynomial.leadingCoeff_neg, show h.leadingCoeff = -1 by linarith]
          norm_num
        · rw [neg_mul_neg, hmul]
    have hdeg_sum' : f'.natDegree + h'.natDegree = 2 * t - 1 := by
      rw [hf'_deg, hh'_deg]; exact hdeg_sum
    have hne : f'.natDegree ≠ h'.natDegree := by omega
    rcases lt_or_gt_of_ne hne with hlt | hgt
    · exact gPoly_no_monic_factor t ht hf'_mon hh'_mon hmul'
        (hf'_deg ▸ hf_pos) (hh'_deg ▸ hh_pos) hlt
    · exact gPoly_no_monic_factor t ht hh'_mon hf'_mon (by rw [mul_comm]; exact hmul')
        (hh'_deg ▸ hh_pos) (hf'_deg ▸ hf_pos) hgt

/-- `gPoly t` mapped into `ℚ[X]`. -/
noncomputable abbrev gPolyRat (t : ℕ) : Polynomial ℚ :=
  (gPoly t).map (Int.castRingHom ℚ)

theorem gPolyRat_monic (t : ℕ) (ht : 2 ≤ t) : (gPolyRat t).Monic :=
  (gPoly_monic t ht).map _

theorem gPolyRat_natDegree (t : ℕ) (ht : 2 ≤ t) : (gPolyRat t).natDegree = 2 * t - 1 := by
  rw [gPolyRat, (gPoly_monic t ht).natDegree_map, gPoly_natDegree t ht]

/-- `gPoly t` is irreducible over `ℚ` for ALL `t ≥ 2` (by Gauss's lemma). -/
theorem gPoly_irreducible_rat (t : ℕ) (ht : 2 ≤ t) : Irreducible (gPolyRat t) :=
  (Polynomial.IsPrimitive.Int.irreducible_iff_irreducible_map_cast
    (gPoly_monic t ht).isPrimitive).mp (gPoly_irreducible_int t ht)

/-! ### 3. Concrete number field `K_t = ℚ[X] / (g_{2t}(X))` -/

/-- The concrete degree-`(2t - 1)` number field `K_t = ℚ[X] / (g_{2t}(X))`. -/
abbrev Kt (t : ℕ) := AdjoinRoot (gPolyRat t)

/-- `gPolyRat t` is irreducible as a `Fact` whenever `Fact (2 ≤ t)`. -/
instance instFactIrreducibleGPolyRat (t : ℕ) [ht : Fact (2 ≤ t)] :
    Fact (Irreducible (gPolyRat t)) :=
  ⟨gPoly_irreducible_rat t ht.out⟩

/-- `Kt t` is a field for every `t ≥ 2` (supplied via `[Fact (2 ≤ t)]`). -/
@[instance_reducible]
noncomputable def fieldKt (t : ℕ) (ht : 2 ≤ t) : Field (Kt t) := by
  letI : Fact (2 ≤ t) := ⟨ht⟩
  exact inferInstance

/-- `[K_t : ℚ] = 2t - 1` for every `t ≥ 2`. -/
theorem kt_finrank (t : ℕ) (ht : 2 ≤ t) : Module.finrank ℚ (Kt t) = 2 * t - 1 := by
  let : Fact (2 ≤ t) := ⟨ht⟩
  have hne : gPolyRat t ≠ 0 := (gPolyRat_monic t ht).ne_zero
  calc Module.finrank ℚ (Kt t)
      = (gPolyRat t).natDegree := (AdjoinRoot.powerBasis hne).finrank
    _ = 2 * t - 1 := gPolyRat_natDegree t ht

/-- The distinguished root `z` of `gPolyRat t` in `Kt t`. -/
noncomputable def zRoot (t : ℕ) : Kt t :=
  AdjoinRoot.root (gPolyRat t)

/-- The geometric sum `∑_{i=0}^{2t-2} z^i` in `Kt t`. -/
noncomputable def geomKt (t : ℕ) : Kt t :=
  ∑ i ∈ Finset.range (2 * t - 1), (zRoot t) ^ i

/-- The base-point descent representative `d0 = (geomKt t)⁻¹` in `Kt t`. -/
noncomputable def d0Kt (t : ℕ) [Fact (2 ≤ t)] : Kt t :=
  (geomKt t)⁻¹

/-- `zRoot t` is a root of `gPoly t` in `Kt t`. -/
theorem zRoot_eval_gPoly (t : ℕ) :
    (gPoly t).eval₂ (Int.castRingHom (Kt t)) (zRoot t) = 0 := by
  have h : ((gPoly t).map (Int.castRingHom ℚ)).eval₂ (algebraMap ℚ (Kt t)) (zRoot t) = 0 := by
    simp [zRoot, gPolyRat, AdjoinRoot.eval₂_root]
  rw [Polynomial.eval₂_map] at h
  have hcomp : (algebraMap ℚ (Kt t)).comp (Int.castRingHom ℚ) = Int.castRingHom (Kt t) := by
    ext x
    simp
  rwa [hcomp] at h

/-- Expanded relation `(zRoot t)^{2t-1} + 4 * geomKt t = 0`. -/
theorem zRoot_pow_add_four_geom (t : ℕ) :
    (zRoot t) ^ (2 * t - 1) + 4 * geomKt t = 0 := by
  have h := zRoot_eval_gPoly t
  unfold gPoly at h
  simpa [geomKt, Polynomial.eval₂_add, Polynomial.eval₂_mul, Polynomial.eval₂_pow,
    Polynomial.eval₂_X, Polynomial.eval₂_finsetSum, Polynomial.eval₂_ofNat] using h

/-- Equivalent algebraic identity `(zRoot t)^{2t-1} * (zRoot t + 3) = 4`. -/
theorem zRoot_pow_mul_add_three (t : ℕ) (ht : 2 ≤ t) :
    (zRoot t) ^ (2 * t - 1) * (zRoot t + 3) = 4 := by
  have hz : (zRoot t) ^ (2 * t - 1) = -(4 * geomKt t) := by
    linear_combination zRoot_pow_add_four_geom t
  have hgs : (zRoot t - 1) * geomKt t = (zRoot t) ^ (2 * t - 1) - 1 := by
    unfold geomKt
    rw [mul_comm]
    exact geom_sum_mul (zRoot t) (2 * t - 1)
  have _ := ht
  calc (zRoot t) ^ (2 * t - 1) * (zRoot t + 3)
      = (zRoot t - 1) * (zRoot t) ^ (2 * t - 1) + 4 * (zRoot t) ^ (2 * t - 1) := by ring
    _ = (zRoot t - 1) * (-(4 * geomKt t)) + 4 * (zRoot t) ^ (2 * t - 1) := by rw [hz]
    _ = -4 * ((zRoot t - 1) * geomKt t) + 4 * (zRoot t) ^ (2 * t - 1) := by ring
    _ = -4 * ((zRoot t) ^ (2 * t - 1) - 1) + 4 * (zRoot t) ^ (2 * t - 1) := by rw [hgs]
    _ = 4 := by ring

private theorem four_ne_zero_in_kt (t : ℕ) (ht : 2 ≤ t) : (4 : Kt t) ≠ 0 := by
  let : Fact (2 ≤ t) := ⟨ht⟩
  have h := (algebraMap ℚ (Kt t)).injective
  intro h4
  have : (4 : ℚ) = 0 := h (by simpa [map_ofNat] using h4)
  norm_num at this

/-- `zRoot t ≠ 0` in `Kt t` for all `t ≥ 2`. -/
theorem zRoot_ne_zero (t : ℕ) (ht : 2 ≤ t) : zRoot t ≠ 0 := by
  intro hz
  have h := zRoot_pow_mul_add_three t ht
  rw [hz, zero_pow (by omega : 2 * t - 1 ≠ 0), zero_mul] at h
  exact four_ne_zero_in_kt t ht h.symm

/-- `geomKt t ≠ 0` in `Kt t` for all `t ≥ 2`. -/
theorem geomKt_ne_zero (t : ℕ) (ht : 2 ≤ t) : geomKt t ≠ 0 := by
  intro hg
  have h := zRoot_pow_add_four_geom t
  rw [hg, mul_zero, add_zero] at h
  let : Fact (2 ≤ t) := ⟨ht⟩
  exact pow_ne_zero (2 * t - 1) (zRoot_ne_zero t ht) h

/-- `d0Kt t ≠ 0` in `Kt t` for all `t ≥ 2`. -/
theorem d0Kt_ne_zero (t : ℕ) [ht : Fact (2 ≤ t)] : d0Kt t ≠ 0 :=
  inv_ne_zero (geomKt_ne_zero t ht.out)

/-! ### 4. Total `2`-adic ramification for all `t ≥ 2` -/

private theorem nsmul_coe_withTop (j : ℕ) (a : ℤ) :
    j • (a : WithTop ℤ) = (((j : ℤ) * a : ℤ) : WithTop ℤ) := by
  induction j with
  | zero => simp
  | succ j ih =>
    rw [succ_nsmul, ih, ← WithTop.coe_add]
    congr 1
    push_cast
    ring

private theorem le_addValuation_finset_sum {L ι : Type*} [Field L]
    (v : AddValuation L (WithTop ℤ)) (s : Finset ι) (f : ι → L) (c : WithTop ℤ)
    (hf : ∀ i ∈ s, c ≤ v (f i)) :
    c ≤ v (∑ i ∈ s, f i) := by
  classical
  induction s using Finset.induction_on with
  | empty =>
    rw [Finset.sum_empty, v.map_zero]
    exact le_top
  | @insert a s ha ih =>
    rw [Finset.sum_insert ha]
    refine le_trans (le_min (hf a (Finset.mem_insert_self a s)) ?_) (v.map_add _ _)
    exact ih (fun i hi => hf i (Finset.mem_insert_of_mem hi))

private theorem addValuation_finset_sum_pos {L ι : Type*} [Field L]
    (v : AddValuation L (WithTop ℤ)) (s : Finset ι) (f : ι → L)
    (hf : ∀ i ∈ s, (0 : WithTop ℤ) < v (f i)) :
    (0 : WithTop ℤ) < v (∑ i ∈ s, f i) := by
  classical
  induction s using Finset.induction_on with
  | empty =>
    rw [Finset.sum_empty, v.map_zero]
    exact WithTop.coe_lt_top 0
  | @insert a s ha ih =>
    rw [Finset.sum_insert ha]
    refine lt_of_lt_of_le (lt_min (hf a (Finset.mem_insert_self a s)) ?_) (v.map_add _ _)
    exact ih (fun i hi => hf i (Finset.mem_insert_of_mem hi))

private theorem addValuation_ne_top_of_ne_zero {L : Type*} [Field L]
    (v : AddValuation L (WithTop ℤ)) {x : L} (hx : x ≠ 0) :
    v x ≠ ⊤ := by
  intro htop
  have h1 : (0 : WithTop ℤ) = ⊤ := by
    calc (0 : WithTop ℤ) = v 1 := v.map_one.symm
      _ = v (x * x⁻¹) := by rw [mul_inv_cancel₀ hx]
      _ = v x + v x⁻¹ := v.map_mul x x⁻¹
      _ = ⊤ + v x⁻¹ := by rw [htop]
      _ = ⊤ := WithTop.top_add _
  exact WithTop.zero_ne_top h1

private theorem addValuation_inv_coe {L : Type*} [Field L]
    (v : AddValuation L (WithTop ℤ)) {x : L} {k : ℤ} (hx : v x = (k : WithTop ℤ)) :
    v x⁻¹ = ((-k : ℤ) : WithTop ℤ) := by
  have hx_ne : x ≠ 0 := by
    intro h0; rw [h0, v.map_zero] at hx; exact WithTop.coe_ne_top hx.symm
  obtain ⟨m, hm⟩ := WithTop.ne_top_iff_exists.mp (addValuation_ne_top_of_ne_zero v (inv_ne_zero hx_ne))
  have hsum : (k : WithTop ℤ) + (m : WithTop ℤ) = (0 : WithTop ℤ) := by
    calc (k : WithTop ℤ) + (m : WithTop ℤ) = v x + v x⁻¹ := by rw [hx, hm]
      _ = v (x * x⁻¹) := (v.map_mul x x⁻¹).symm
      _ = v 1 := by rw [mul_inv_cancel₀ hx_ne]
      _ = 0 := v.map_one
  have hkm : k + m = 0 := by exact_mod_cast hsum
  rw [← hm]
  congr 1
  omega

private theorem addValuation_div_coe {L : Type*} [Field L]
    (v : AddValuation L (WithTop ℤ)) {a b : L} {ka kb : ℤ}
    (ha : v a = (ka : WithTop ℤ)) (hb : v b = (kb : WithTop ℤ)) :
    v (a / b) = ((ka - kb : ℤ) : WithTop ℤ) := by
  rw [div_eq_mul_inv, v.map_mul, ha, addValuation_inv_coe v hb, ← WithTop.coe_add]
  rfl

private theorem gPoly_eval₂_eq {L : Type*} [Field L] (t : ℕ) (z : L) :
    (gPoly t).eval₂ (Int.castRingHom L) z =
      z ^ (2 * t - 1) + 4 * ∑ i ∈ Finset.range (2 * t - 1), z ^ i := by
  unfold gPoly
  simp [Polynomial.eval₂_add, Polynomial.eval₂_mul, Polynomial.eval₂_pow,
    Polynomial.eval₂_X, Polynomial.eval₂_finsetSum, Polynomial.eval₂_ofNat]

/-- Any root `z` of `gPoly t` in a field `L` with an additive valuation `v`
satisfying `v(2) = e > 0` has strictly positive valuation `v(z) > 0`. -/
theorem gPoly_root_val_pos {L : Type*} [Field L] {t : ℕ} (ht : 2 ≤ t)
    (v : AddValuation L (WithTop ℤ)) {z : L}
    (hroot : (gPoly t).eval₂ (Int.castRingHom L) z = 0)
    {e : ℤ} (he_pos : 0 < e) (hv2 : v (2 : L) = (e : WithTop ℤ)) :
    (0 : WithTop ℤ) < v z := by
  set n := 2 * t - 1
  have hz_eq : z ^ n = -(4 * ∑ i ∈ Finset.range n, z ^ i) := by
    rw [gPoly_eval₂_eq] at hroot
    linear_combination hroot
  have hv4 : v (4 : L) = ((2 * e : ℤ) : WithTop ℤ) := by
    have h4 : (4 : L) = (2 : L) * (2 : L) := by norm_num
    rw [h4, v.map_mul, hv2, ← WithTop.coe_add]
    congr 1; ring
  have hz_ne : z ≠ 0 := by
    intro h0
    have hsum0 : ∑ i ∈ Finset.range n, (0 : L) ^ i = 1 := by
      rw [Finset.sum_eq_single 0]
      · simp
      · intro i _ hi; exact zero_pow hi
      · intro h; exact (h (Finset.mem_range.mpr (by omega))).elim
    rw [h0, zero_pow (by omega : n ≠ 0), hsum0, mul_one] at hz_eq
    have h4top : v (4 : L) = ⊤ := by
      have : (4 : L) = 0 := by linear_combination hz_eq
      rw [this, v.map_zero]
    rw [hv4] at h4top
    exact WithTop.coe_ne_top h4top
  obtain ⟨vz, hvz⟩ := WithTop.ne_top_iff_exists.mp (addValuation_ne_top_of_ne_zero v hz_ne)
  by_contra hle
  push Not at hle
  have hvz_le : vz ≤ 0 := by
    rw [← hvz] at hle
    exact_mod_cast hle
  have hsum_ge : (((n - 1 : ℤ) * vz : ℤ) : WithTop ℤ) ≤ v (∑ i ∈ Finset.range n, z ^ i) := by
    apply le_addValuation_finset_sum
    intro i hi
    have hi_lt : i < n := Finset.mem_range.mp hi
    rw [v.map_pow, ← hvz, nsmul_coe_withTop]
    exact_mod_cast (by nlinarith : (n - 1 : ℤ) * vz ≤ (i : ℤ) * vz)
  have hrhs_ge : ((2 * e + (n - 1 : ℤ) * vz : ℤ) : WithTop ℤ) ≤
      v (-(4 * ∑ i ∈ Finset.range n, z ^ i)) := by
    rw [v.map_neg, v.map_mul, hv4, WithTop.coe_add]
    exact add_le_add_right hsum_ge _
  have hlhs_eq : v (z ^ n) = (((n : ℤ) * vz : ℤ) : WithTop ℤ) := by
    rw [v.map_pow, ← hvz, nsmul_coe_withTop]
  rw [hz_eq] at hlhs_eq
  have hineq : ((2 * e + (n - 1 : ℤ) * vz : ℤ) : WithTop ℤ) ≤ (((n : ℤ) * vz : ℤ) : WithTop ℤ) :=
    hlhs_eq ▸ hrhs_ge
  have hineq' : 2 * e + (n - 1 : ℤ) * vz ≤ (n : ℤ) * vz := by exact_mod_cast hineq
  nlinarith

/-- Total `2`-adic ramification for ALL `t ≥ 2`: for any field `L`, additive
valuation `v : AddValuation L (WithTop ℤ)`, root `z` of `gPoly t`, and
`v(2) = e > 0`, `v(z) = vz` satisfies `(2t - 1) * vz = 2 * e`, hence
`(2t - 1) ∣ e` and `2 ∣ vz`. -/
theorem gPoly_ramification_eq {L : Type*} [Field L] {t : ℕ} (ht : 2 ≤ t)
    (v : AddValuation L (WithTop ℤ)) {z : L}
    (hroot : (gPoly t).eval₂ (Int.castRingHom L) z = 0)
    {e vz : ℤ} (he_pos : 0 < e)
    (hv2 : v (2 : L) = (e : WithTop ℤ))
    (hvz : v z = (vz : WithTop ℤ)) :
    ((2 * t - 1 : ℤ) * vz = 2 * e) ∧ (2 * t - 1 : ℤ) ∣ e ∧ (2 : ℤ) ∣ vz := by
  set n := 2 * t - 1
  have hpos : (0 : WithTop ℤ) < v z := gPoly_root_val_pos ht v hroot he_pos hv2
  have hvz_pos : 0 < vz := by
    rw [hvz] at hpos
    exact_mod_cast hpos
  have hz_eq : z ^ n = -(4 * ∑ i ∈ Finset.range n, z ^ i) := by
    rw [gPoly_eval₂_eq] at hroot
    linear_combination hroot
  have hv4 : v (4 : L) = ((2 * e : ℤ) : WithTop ℤ) := by
    have h4 : (4 : L) = (2 : L) * (2 : L) := by norm_num
    rw [h4, v.map_mul, hv2, ← WithTop.coe_add]
    congr 1; ring
  have hsum_eq : ∑ i ∈ Finset.range n, z ^ i = 1 + ∑ i ∈ Finset.range (n - 1), z ^ (i + 1) := by
    have hs := Finset.sum_range_succ' (fun i => z ^ i) (n - 1)
    rw [show n - 1 + 1 = n by omega] at hs
    simpa [add_comm] using hs
  have htail_pos : (0 : WithTop ℤ) < v (∑ i ∈ Finset.range (n - 1), z ^ (i + 1)) := by
    apply addValuation_finset_sum_pos
    intro i _
    rw [v.map_pow, hvz, nsmul_coe_withTop]
    exact_mod_cast (mul_pos (by omega : (0 : ℤ) < ((i + 1 : ℕ) : ℤ)) hvz_pos)
  have hsum_zero : v (∑ i ∈ Finset.range n, z ^ i) = 0 := by
    rw [hsum_eq, v.map_add_eq_of_lt_left (by simpa [v.map_one] using htail_pos), v.map_one]
  have heq_top : (((n : ℤ) * vz : ℤ) : WithTop ℤ) = ((2 * e : ℤ) : WithTop ℤ) := by
    have hlhs : v (z ^ n) = (((n : ℤ) * vz : ℤ) : WithTop ℤ) := by
      rw [v.map_pow, hvz, nsmul_coe_withTop]
    rw [← hlhs, hz_eq, v.map_neg, v.map_mul, hv4, hsum_zero, add_zero]
  have hnat_cast : (n : ℤ) = (2 * t - 1 : ℤ) := by omega
  have heq : (2 * t - 1 : ℤ) * vz = 2 * e := by
    have hmul' : (n : ℤ) * vz = 2 * e := WithTop.coe_inj.mp heq_top
    rwa [hnat_cast] at hmul'
  have hcop : IsCoprime (2 * t - 1 : ℤ) 2 := ⟨-1, (t : ℤ), by ring⟩
  have hdvd_e : (2 * t - 1 : ℤ) ∣ e :=
    hcop.dvd_of_dvd_mul_left ⟨vz, by linarith⟩
  have hdvd_vz : (2 : ℤ) ∣ vz :=
    hcop.symm.dvd_of_dvd_mul_left ⟨e, by linarith⟩
  exact ⟨heq, hdvd_e, hdvd_vz⟩

/-- Normalized total ramification: if `v(2) = 2t - 1`, then `v(z) = 2`. -/
theorem gPoly_root_val_eq_two {L : Type*} [Field L] {t : ℕ} (ht : 2 ≤ t)
    (v : AddValuation L (WithTop ℤ)) {z : L}
    (hroot : (gPoly t).eval₂ (Int.castRingHom L) z = 0)
    (hv2 : v (2 : L) = ((2 * t - 1 : ℤ) : WithTop ℤ)) :
    v z = (2 : WithTop ℤ) := by
  have hz_ne : z ≠ 0 := by
    intro h0
    have hsum0 : ∑ i ∈ Finset.range (2 * t - 1), (0 : L) ^ i = 1 := by
      rw [Finset.sum_eq_single 0]
      · simp
      · intro i _ hi; exact zero_pow hi
      · intro h; exact (h (Finset.mem_range.mpr (by omega))).elim
    rw [gPoly_eval₂_eq, h0, zero_pow (by omega : 2 * t - 1 ≠ 0), hsum0, mul_one, zero_add] at hroot
    have h2 : (2 : L) * 2 = 0 := by linear_combination hroot
    have htop : v ((2 : L) * 2) = ⊤ := by rw [h2, v.map_zero]
    rw [v.map_mul, hv2, ← WithTop.coe_add] at htop
    exact WithTop.coe_ne_top htop
  obtain ⟨vz, hvz⟩ := WithTop.ne_top_iff_exists.mp (addValuation_ne_top_of_ne_zero v hz_ne)
  have heq := (gPoly_ramification_eq ht v hroot (by omega : (0 : ℤ) < 2 * t - 1) hv2 hvz.symm).1
  have hvz2 : vz = 2 := by nlinarith
  rw [← hvz, hvz2]
  rfl

/-- Normalized uniformizer valuation: if `v(2) = 2t - 1`, then `v(2 / z^{t-1}) = 1`. -/
theorem gPoly_pi_val_eq_one {L : Type*} [Field L] {t : ℕ} (ht : 2 ≤ t)
    (v : AddValuation L (WithTop ℤ)) {z : L}
    (hroot : (gPoly t).eval₂ (Int.castRingHom L) z = 0)
    (hv2 : v (2 : L) = ((2 * t - 1 : ℤ) : WithTop ℤ)) :
    v ((2 : L) / z ^ (t - 1)) = (1 : WithTop ℤ) := by
  have hvz : v z = ((2 : ℤ) : WithTop ℤ) := gPoly_root_val_eq_two ht v hroot hv2
  have hvzpow : v (z ^ (t - 1)) = ((((t - 1 : ℕ) : ℤ) * 2 : ℤ) : WithTop ℤ) := by
    rw [v.map_pow, hvz, nsmul_coe_withTop]
  rw [addValuation_div_coe v hv2 hvzpow]
  congr 1
  omega

/-- Specialization of total ramification to `Kt t` and `zRoot t`. -/
theorem kt_ramification_eq (t : ℕ) [ht : Fact (2 ≤ t)]
    (v : AddValuation (Kt t) (WithTop ℤ))
    {e vz : ℤ} (he_pos : 0 < e)
    (hv2 : v (2 : Kt t) = (e : WithTop ℤ))
    (hvz : v (zRoot t) = (vz : WithTop ℤ)) :
    ((2 * t - 1 : ℤ) * vz = 2 * e) ∧ (2 * t - 1 : ℤ) ∣ e ∧ (2 : ℤ) ∣ vz :=
  gPoly_ramification_eq ht.out v (zRoot_eval_gPoly t) he_pos hv2 hvz

/-- Specialization of the uniformizer valuation to `Kt t` and `zRoot t`. -/
theorem kt_pi_val_eq_one (t : ℕ) [ht : Fact (2 ≤ t)]
    (v : AddValuation (Kt t) (WithTop ℤ))
    (hv2 : v (2 : Kt t) = ((2 * t - 1 : ℤ) : WithTop ℤ)) :
    v ((2 : Kt t) / (zRoot t) ^ (t - 1)) = (1 : WithTop ℤ) :=
  gPoly_pi_val_eq_one ht.out v (zRoot_eval_gPoly t) hv2

/-! ### 5. Axiom audit -/

#print axioms gPoly_coeff
#print axioms gPoly_natDegree
#print axioms gPoly_monic
#print axioms gPoly_coeff_zero
#print axioms gPoly_geom_identity
#print axioms gPoly_eval_one
#print axioms gPoly_irreducible_int
#print axioms gPoly_irreducible_rat
#print axioms fieldKt
#print axioms kt_finrank
#print axioms zRoot_eval_gPoly
#print axioms zRoot_pow_add_four_geom
#print axioms zRoot_pow_mul_add_three
#print axioms zRoot_ne_zero
#print axioms geomKt_ne_zero
#print axioms d0Kt_ne_zero
#print axioms gPoly_root_val_pos
#print axioms gPoly_ramification_eq
#print axioms gPoly_root_val_eq_two
#print axioms gPoly_pi_val_eq_one
#print axioms kt_ramification_eq
#print axioms kt_pi_val_eq_one

end Wall2GPolyIrreducible
