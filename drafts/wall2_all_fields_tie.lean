/-
  Standalone Mathlib-only formalization of irreducibility and universal 2-adic
  total ramification for the Goormaghtigh Wall-2 defining polynomial family
  for ALL `t ≥ 2`:
    gPoly t = X^(2*t - 1) + 4 * ∑ i ∈ Finset.range (2*t - 1), X^i  ∈ ℤ[X].

  Contents (`namespace Wall2AllFieldsTie`):
    1. Structural properties:
       - `gPoly_coeff_top`, `gPoly_coeff_lt`, `gPoly_coeff_gt`, `gPoly_coeff_zero`
       - `gPoly_natDegree`, `gPoly_monic`, `gPoly_geom_identity`
    2. Irreducibility over `ℤ` and `ℚ` for ALL `t ≥ 2` (elementary mod-2 / mod-4
       Newton-polygon argument, zero `decide` / `native_decide`):
       - `gPoly_irreducible_int`
       - `gPoly_irreducible_rat`
    3. Universal 2-adic total ramification for ALL `t ≥ 2`:
       - `gPoly_eval₂_eq`
       - `gPoly_ramification_dvd`
       - `gPoly_root_val_eq_two`
-/

import Mathlib.Algebra.Field.ZMod
import Mathlib.Algebra.Polynomial.BigOperators
import Mathlib.Algebra.Polynomial.Degree.Lemmas
import Mathlib.Algebra.Polynomial.Eval.Irreducible
import Mathlib.Data.ZMod.Basic
import Mathlib.RingTheory.Polynomial.Basic
import Mathlib.RingTheory.Polynomial.GaussLemma
import Mathlib.RingTheory.Valuation.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

namespace Wall2AllFieldsTie

open Polynomial

local instance instFactPrimeTwo : Fact (Nat.Prime 2) := ⟨Nat.prime_two⟩

/-! ### 1. Definition and structural identities -/

/-- The Wall-2 monic defining polynomial `X^(2t-1) + 4 ∑_{i=0}^{2t-2} X^i` over `ℤ`. -/
noncomputable def gPoly (t : ℕ) : Polynomial ℤ :=
  X ^ (2 * t - 1) + 4 * ∑ i ∈ Finset.range (2 * t - 1), X ^ i

private theorem gPoly_eq_C (t : ℕ) :
    gPoly t = X ^ (2 * t - 1) + C 4 * ∑ i ∈ Finset.range (2 * t - 1), X ^ i := by
  unfold gPoly
  rw [← map_ofNat C 4]

private theorem coeff_geom_sum {R : Type*} [Semiring R] (n i : ℕ) :
    (∑ j ∈ Finset.range n, (X : Polynomial R) ^ j).coeff i = if i < n then 1 else 0 := by
  rw [Polynomial.finsetSum_coeff]
  simp only [Polynomial.coeff_X_pow]
  by_cases hi : i < n
  · rw [ite_eq_left hi, Finset.sum_eq_single i]
    · simp
    · intro j _ hji
      exact ite_eq_right (Ne.symm hji)
    · intro h
      exact (h (Finset.mem_range.mpr hi)).elim
  · rw [ite_eq_right hi]
    apply Finset.sum_eq_zero
    intro j hj
    have hjn : j < n := Finset.mem_range.mp hj
    exact ite_eq_right (by omega)

theorem gPoly_coeff_lt {t : ℕ} (_ht : 2 ≤ t) {i : ℕ} (hi : i < 2 * t - 1) :
    (gPoly t).coeff i = 4 := by
  rw [gPoly_eq_C, Polynomial.coeff_add, Polynomial.coeff_X_pow, Polynomial.coeff_C_mul,
    coeff_geom_sum, ite_eq_right (by omega), ite_eq_left hi]
  ring

theorem gPoly_coeff_zero {t : ℕ} (ht : 2 ≤ t) : (gPoly t).coeff 0 = 4 :=
  gPoly_coeff_lt ht (by omega)

theorem gPoly_coeff_top {t : ℕ} (_ht : 2 ≤ t) : (gPoly t).coeff (2 * t - 1) = 1 := by
  rw [gPoly_eq_C, Polynomial.coeff_add, Polynomial.coeff_X_pow, Polynomial.coeff_C_mul,
    coeff_geom_sum, ite_eq_left rfl, ite_eq_right (by omega)]
  ring

theorem gPoly_coeff_gt {t : ℕ} (_ht : 2 ≤ t) {i : ℕ} (hi : 2 * t - 1 < i) :
    (gPoly t).coeff i = 0 := by
  rw [gPoly_eq_C, Polynomial.coeff_add, Polynomial.coeff_X_pow, Polynomial.coeff_C_mul,
    coeff_geom_sum, ite_eq_right (by omega), ite_eq_right (by omega)]
  ring

theorem gPoly_natDegree {t : ℕ} (ht : 2 ≤ t) : (gPoly t).natDegree = 2 * t - 1 := by
  apply Polynomial.natDegree_eq_of_le_of_coeff_ne_zero
  · rw [Polynomial.natDegree_le_iff_coeff_eq_zero]
    intro i hi
    exact gPoly_coeff_gt ht hi
  · rw [gPoly_coeff_top ht]
    norm_num

theorem gPoly_monic {t : ℕ} (ht : 2 ≤ t) : (gPoly t).Monic := by
  rw [Polynomial.Monic, Polynomial.leadingCoeff, gPoly_natDegree ht, gPoly_coeff_top ht]

theorem gPoly_geom_identity {t : ℕ} (ht : 2 ≤ t) :
    (X - 1) * gPoly t = X ^ (2 * t) + 3 * X ^ (2 * t - 1) - 4 := by
  have hgeom : (X - 1 : Polynomial ℤ) * ∑ i ∈ Finset.range (2 * t - 1), (X : Polynomial ℤ) ^ i
      = (X : Polynomial ℤ) ^ (2 * t - 1) - 1 := by
    rw [mul_comm]
    exact geom_sum_mul (X : Polynomial ℤ) (2 * t - 1)
  have hpow : (X : Polynomial ℤ) * (X : Polynomial ℤ) ^ (2 * t - 1)
      = (X : Polynomial ℤ) ^ (2 * t) := by
    rw [← pow_succ', show (2 * t - 1) + 1 = 2 * t by omega]
  unfold gPoly
  calc (X - 1 : Polynomial ℤ) * (X ^ (2 * t - 1) + 4 * ∑ i ∈ Finset.range (2 * t - 1), X ^ i)
      = (X - 1) * X ^ (2 * t - 1)
          + 4 * ((X - 1) * ∑ i ∈ Finset.range (2 * t - 1), X ^ i) := by ring
    _ = (X - 1) * X ^ (2 * t - 1) + 4 * (X ^ (2 * t - 1) - 1) := by rw [hgeom]
    _ = X * X ^ (2 * t - 1) + 3 * X ^ (2 * t - 1) - 4 := by ring
    _ = X ^ (2 * t) + 3 * X ^ (2 * t - 1) - 4 := by rw [hpow]

/-! ### 2. Irreducibility over `ℤ` and `ℚ` for all `t ≥ 2` -/

/-- Over any integral domain, every monic factor of `X ^ n` is `X ^ d` where `d` is its degree. -/
private theorem eq_X_pow_of_monic_dvd_X_pow {F : Type*} [CommRing F] [IsDomain F] :
    ∀ (n : ℕ) {P : Polynomial F}, P.Monic → P ∣ X ^ n → P = X ^ P.natDegree
  | 0, P, hmon, hdvd => by
    have hd : P.natDegree ≤ 0 := by
      simpa using Polynomial.natDegree_le_of_dvd hdvd one_ne_zero
    have h0 : P.natDegree = 0 := Nat.eq_zero_of_le_zero hd
    rw [h0, pow_zero]
    exact Polynomial.eq_one_of_monic_natDegree_zero hmon h0
  | n + 1, P, hmon, ⟨Q, hQ⟩ => by
    by_cases hP0 : P.coeff 0 = 0
    · obtain ⟨P', hP'⟩ := Polynomial.X_dvd_iff.mpr hP0
      have hmul : (X : Polynomial F) * (P' * Q) = X * X ^ n := by
        calc X * (P' * Q) = (X * P') * Q := by ring
          _ = P * Q := by rw [hP']
          _ = X ^ (n + 1) := hQ.symm
          _ = X * X ^ n := pow_succ' X n
      have hPQ' : P' * Q = X ^ n := mul_left_cancel₀ Polynomial.X_ne_zero hmul
      have hP'_mon : P'.Monic := by
        have hl : P.leadingCoeff = 1 := hmon.leadingCoeff
        rw [hP', Polynomial.leadingCoeff_mul, Polynomial.leadingCoeff_X, one_mul] at hl
        exact hl
      have hP'_eq : P' = X ^ P'.natDegree :=
        eq_X_pow_of_monic_dvd_X_pow n hP'_mon ⟨Q, hPQ'.symm⟩
      have hP_eq : P = X ^ (P'.natDegree + 1) := by
        set d := P'.natDegree
        rw [hP', hP'_eq, ← pow_succ']
      have hP_deg : P.natDegree = P'.natDegree + 1 := by
        rw [hP_eq, Polynomial.natDegree_X_pow]
      rw [hP_deg]
      exact hP_eq
    · have heval0 : P.coeff 0 * Q.coeff 0 = 0 := by
        have h := congrArg (fun f : Polynomial F => f.coeff 0) hQ
        rw [Polynomial.coeff_X_pow, ite_eq_right (by omega), Polynomial.mul_coeff_zero] at h
        exact h.symm
      have hQ0 : Q.coeff 0 = 0 := (mul_eq_zero.mp heval0).resolve_left hP0
      obtain ⟨Q', hQ'⟩ := Polynomial.X_dvd_iff.mpr hQ0
      have hmul : (X : Polynomial F) * (P * Q') = X * X ^ n := by
        calc X * (P * Q') = P * (X * Q') := by ring
          _ = P * Q := by rw [hQ']
          _ = X ^ (n + 1) := hQ.symm
          _ = X * X ^ n := pow_succ' X n
      have hPQ' : P * Q' = X ^ n := mul_left_cancel₀ Polynomial.X_ne_zero hmul
      exact eq_X_pow_of_monic_dvd_X_pow n hmon ⟨Q', hPQ'.symm⟩

private theorem gPoly_map_zmod2 {t : ℕ} :
    (gPoly t).map (Int.castRingHom (ZMod 2)) = X ^ (2 * t - 1) := by
  rw [gPoly_eq_C]
  simp only [Polynomial.map_add, Polynomial.map_pow, Polynomial.map_X, Polynomial.map_mul,
    Polynomial.map_C]
  have h4 : (Int.castRingHom (ZMod 2)) (4 : ℤ) = 0 :=
    (ZMod.intCast_zmod_eq_zero_iff_dvd (4 : ℤ) 2).mpr (by norm_num)
  rw [h4, map_zero, zero_mul, add_zero]

/-- Elementary mod-2 / mod-4 contradiction excluding any nontrivial monic factorization
`gPoly t = P * Q` with `0 < P.natDegree < Q.natDegree`. -/
private theorem gPoly_no_monic_factor_lt {t : ℕ} (ht : 2 ≤ t)
    {P Q : Polynomial ℤ} (hP : P.Monic) (hQ : Q.Monic)
    (hmul : gPoly t = P * Q) (hPpos : 0 < P.natDegree) (hlt : P.natDegree < Q.natDegree) :
    False := by
  set n := 2 * t - 1 with hn_def
  set d := P.natDegree with hd_def
  have hsum : d + Q.natDegree = n := by
    rw [hd_def, ← Polynomial.natDegree_mul hP.ne_zero hQ.ne_zero, ← hmul, gPoly_natDegree ht]
  have hQdeg_pos : 0 < Q.natDegree := lt_trans hPpos hlt
  let φ : ℤ →+* ZMod 2 := Int.castRingHom (ZMod 2)
  have hmap : P.map φ * Q.map φ = X ^ n := by
    rw [← Polynomial.map_mul, ← hmul, gPoly_map_zmod2]
  have hPmap_mon : (P.map φ).Monic := hP.map φ
  have hQmap_mon : (Q.map φ).Monic := hQ.map φ
  have hPmap_eq : P.map φ = X ^ d := by
    have h := eq_X_pow_of_monic_dvd_X_pow n hPmap_mon ⟨Q.map φ, hmap.symm⟩
    rwa [hP.natDegree_map φ] at h
  have hQmap_eq : Q.map φ = X ^ Q.natDegree := by
    have h := eq_X_pow_of_monic_dvd_X_pow n hQmap_mon ⟨P.map φ, by rw [mul_comm]; exact hmap.symm⟩
    rwa [hQ.natDegree_map φ] at h
  have hPdvd : ∀ i : ℕ, i < d → (2 : ℤ) ∣ P.coeff i := by
    intro i hi
    have h := congrArg (fun f : Polynomial (ZMod 2) => f.coeff i) hPmap_eq
    rw [Polynomial.coeff_map, Polynomial.coeff_X_pow, ite_eq_right (by omega)] at h
    exact (ZMod.intCast_zmod_eq_zero_iff_dvd (P.coeff i) 2).mp h
  have hQdvd : ∀ j : ℕ, j < Q.natDegree → (2 : ℤ) ∣ Q.coeff j := by
    intro j hj
    have h := congrArg (fun f : Polynomial (ZMod 2) => f.coeff j) hQmap_eq
    rw [Polynomial.coeff_map, Polynomial.coeff_X_pow, ite_eq_right (by omega)] at h
    exact (ZMod.intCast_zmod_eq_zero_iff_dvd (Q.coeff j) 2).mp h
  have hP0_dvd : (2 : ℤ) ∣ P.coeff 0 := hPdvd 0 hPpos
  have hQ0_dvd : (2 : ℤ) ∣ Q.coeff 0 := hQdvd 0 hQdeg_pos
  have hPQ0 : P.coeff 0 * Q.coeff 0 = 4 := by
    have h := congrArg (fun f : Polynomial ℤ => f.coeff 0) hmul
    rw [gPoly_coeff_zero ht, Polynomial.mul_coeff_zero] at h
    exact h.symm
  obtain ⟨a, ha⟩ := hP0_dvd
  obtain ⟨b, hb⟩ := hQ0_dvd
  have hab : a * b = 1 := by
    rw [ha, hb] at hPQ0
    linarith
  have hQ0_cases : Q.coeff 0 = 2 ∨ Q.coeff 0 = -2 := by
    rcases Int.eq_one_or_neg_one_of_mul_eq_one' hab with ⟨_, rfl⟩ | ⟨_, rfl⟩ <;> omega
  have hd_lt_n : d < n := by omega
  have hcoeff_d : (P * Q).coeff d = 4 := by
    rw [← hmul, gPoly_coeff_lt ht hd_lt_n]
  have hmem : (d, 0) ∈ Finset.antidiagonal d := by
    simp [Finset.mem_antidiagonal]
  have hdecomp : (P * Q).coeff d = P.coeff d * Q.coeff 0
      + ∑ ij ∈ (Finset.antidiagonal d).erase (d, 0), P.coeff ij.1 * Q.coeff ij.2 := by
    rw [Polynomial.coeff_mul, ← Finset.add_sum_erase _ _ hmem]
  have hPd_one : P.coeff d = 1 := hP.leadingCoeff
  have hrest_dvd : (4 : ℤ) ∣
      ∑ ij ∈ (Finset.antidiagonal d).erase (d, 0), P.coeff ij.1 * Q.coeff ij.2 := by
    apply Finset.dvd_sum
    intro ij hij
    have hne : ij ≠ (d, 0) := Finset.ne_of_mem_erase hij
    have hij_sum : ij.1 + ij.2 = d := Finset.mem_antidiagonal.mp (Finset.mem_of_mem_erase hij)
    have h1 : ij.1 < d := by
      by_contra hge
      have heq1 : ij.1 = d := by omega
      have heq2 : ij.2 = 0 := by omega
      exact hne (Prod.ext heq1 heq2)
    have h2 : ij.2 < Q.natDegree := by omega
    obtain ⟨u, hu⟩ := hPdvd ij.1 h1
    obtain ⟨v, hv⟩ := hQdvd ij.2 h2
    exact ⟨u * v, by rw [hu, hv]; ring⟩
  obtain ⟨k, hk⟩ := hrest_dvd
  rw [hdecomp, hPd_one, one_mul, hk] at hcoeff_d
  rcases hQ0_cases with h2 | hm2 <;> omega

/-- `gPoly t` is irreducible over `ℤ` for all `t ≥ 2`. -/
theorem gPoly_irreducible_int {t : ℕ} (ht : 2 ≤ t) : Irreducible (gPoly t) := by
  have hg_mon : (gPoly t).Monic := gPoly_monic ht
  have hg_deg : (gPoly t).natDegree = 2 * t - 1 := gPoly_natDegree ht
  refine ⟨?_, ?_⟩
  · intro hu
    have h0 := Polynomial.natDegree_eq_zero_of_isUnit hu
    omega
  · intro P Q hmul
    by_contra hcon
    push Not at hcon
    obtain ⟨hP_nu, hQ_nu⟩ := hcon
    have hlc_mul : P.leadingCoeff * Q.leadingCoeff = 1 := by
      rw [← Polynomial.leadingCoeff_mul, ← hmul]
      exact hg_mon.leadingCoeff
    have ⟨P', Q', hP'_mon, hQ'_mon, hmul', hP'_nu, hQ'_nu⟩ :
        ∃ P' Q' : Polynomial ℤ, P'.Monic ∧ Q'.Monic ∧ gPoly t = P' * Q'
          ∧ ¬ IsUnit P' ∧ ¬ IsUnit Q' := by
      rcases Int.eq_one_or_neg_one_of_mul_eq_one' hlc_mul with ⟨hP1, hQ1⟩ | ⟨hPm1, hQm1⟩
      · exact ⟨P, Q, hP1, hQ1, hmul, hP_nu, hQ_nu⟩
      · refine ⟨-P, -Q, ?_, ?_, ?_, ?_, ?_⟩
        · rw [Polynomial.Monic, Polynomial.leadingCoeff_neg, hPm1]; norm_num
        · rw [Polynomial.Monic, Polynomial.leadingCoeff_neg, hQm1]; norm_num
        · rw [hmul]; ring
        · intro hu; exact hP_nu (by simpa using hu.neg)
        · intro hu; exact hQ_nu (by simpa using hu.neg)
    have hP'_pos : 0 < P'.natDegree := by
      by_contra h0
      push Not at h0
      have hd0 : P'.natDegree = 0 := Nat.eq_zero_of_le_zero h0
      have hP'1 : P' = 1 := Polynomial.eq_one_of_monic_natDegree_zero hP'_mon hd0
      exact hP'_nu (hP'1 ▸ isUnit_one)
    have hQ'_pos : 0 < Q'.natDegree := by
      by_contra h0
      push Not at h0
      have hd0 : Q'.natDegree = 0 := Nat.eq_zero_of_le_zero h0
      have hQ'1 : Q' = 1 := Polynomial.eq_one_of_monic_natDegree_zero hQ'_mon hd0
      exact hQ'_nu (hQ'1 ▸ isUnit_one)
    have hsum : P'.natDegree + Q'.natDegree = 2 * t - 1 := by
      rw [← Polynomial.natDegree_mul hP'_mon.ne_zero hQ'_mon.ne_zero, ← hmul', hg_deg]
    have hne : P'.natDegree ≠ Q'.natDegree := by omega
    rcases lt_or_gt_of_ne hne with hlt | hgt
    · exact gPoly_no_monic_factor_lt ht hP'_mon hQ'_mon hmul' hP'_pos hlt
    · exact gPoly_no_monic_factor_lt ht hQ'_mon hP'_mon (by rw [mul_comm]; exact hmul')
        hQ'_pos hgt

/-- `gPoly t` is irreducible over `ℚ` for all `t ≥ 2` (by Gauss's lemma). -/
theorem gPoly_irreducible_rat {t : ℕ} (ht : 2 ≤ t) :
    Irreducible ((gPoly t).map (Int.castRingHom ℚ)) :=
  (Polynomial.IsPrimitive.Int.irreducible_iff_irreducible_map_cast
    (gPoly_monic ht).isPrimitive).mp (gPoly_irreducible_int ht)

/-! ### 3. Universal 2-adic total ramification for all `t ≥ 2` -/

/-- Expanded evaluation of `gPoly t` at a point `z` in any field `K`. -/
theorem gPoly_eval₂_eq {K : Type*} [Field K] (t : ℕ) (z : K) :
    (gPoly t).eval₂ (Int.castRingHom K) z
      = z ^ (2 * t - 1) + 4 * ∑ i ∈ Finset.range (2 * t - 1), z ^ i := by
  unfold gPoly
  simp [Polynomial.eval₂_add, Polynomial.eval₂_mul, Polynomial.eval₂_pow,
    Polynomial.eval₂_X, Polynomial.eval₂_finsetSum, Polynomial.eval₂_ofNat]

private theorem nsmul_coe_withTop (j : ℕ) (a : ℤ) :
    j • (a : WithTop ℤ) = (((j : ℤ) * a : ℤ) : WithTop ℤ) := by
  induction j with
  | zero => simp
  | succ j ih =>
    rw [succ_nsmul, ih, ← WithTop.coe_add]
    congr 1
    push_cast
    ring

private theorem le_addValuation_finset_sum {K ι : Type*} [Field K]
    (v : AddValuation K (WithTop ℤ)) (s : Finset ι) (f : ι → K) (c : WithTop ℤ)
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

private theorem addValuation_finset_sum_pos {K ι : Type*} [Field K]
    (v : AddValuation K (WithTop ℤ)) (s : Finset ι) (f : ι → K)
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

private theorem addValuation_four {K : Type*} [Field K]
    (v : AddValuation K (WithTop ℤ)) {e : ℤ} (hv2 : v (2 : K) = (e : WithTop ℤ)) :
    v (4 : K) = ((2 * e : ℤ) : WithTop ℤ) := by
  have h4 : (4 : K) = (2 : K) * (2 : K) := by norm_num
  rw [h4, v.map_mul, hv2, ← WithTop.coe_add]
  congr 1
  ring

/-- Universal 2-adic total ramification for all `t ≥ 2`: for any field `K` with an
additive valuation `v : AddValuation K (WithTop ℤ)` satisfying `v 2 = e > 0`, every root
`z` of `gPoly t` has finite valuation `vz` satisfying `(2t - 1) * vz = 2 * e`, hence
`(2t - 1) ∣ e` and `2 ∣ vz`. -/
theorem gPoly_ramification_dvd {t : ℕ} (ht : 2 ≤ t)
    {K : Type*} [Field K] (v : AddValuation K (WithTop ℤ))
    {e : ℤ} (he_pos : 0 < e) (hv2 : v (2 : K) = (e : WithTop ℤ))
    (z : K) (hroot : (gPoly t).eval₂ (Int.castRingHom K) z = 0) :
    ∃ vz : ℤ, v z = (vz : WithTop ℤ)
      ∧ (2 * t - 1 : ℤ) * vz = 2 * e
      ∧ (2 * t - 1 : ℤ) ∣ e
      ∧ (2 : ℤ) ∣ vz := by
  set n := 2 * t - 1 with hn_def
  have hn_pos : 1 ≤ n := by omega
  have hroot' : z ^ n + 4 * ∑ i ∈ Finset.range n, z ^ i = 0 := by
    rwa [gPoly_eval₂_eq] at hroot
  have hz_eq : z ^ n = -(4 * ∑ i ∈ Finset.range n, z ^ i) := by
    linear_combination hroot'
  have hv4 : v (4 : K) = ((2 * e : ℤ) : WithTop ℤ) := addValuation_four v hv2
  have hz_ne : z ≠ 0 := by
    intro h0
    rw [h0, zero_pow (by omega : n ≠ 0), zero_add] at hroot'
    have hsum0 : ∑ i ∈ Finset.range n, (0 : K) ^ i = 1 := by
      rw [Finset.sum_eq_single 0]
      · simp
      · intro i _ hi; exact zero_pow hi
      · intro h; exact (h (Finset.mem_range.mpr (by omega))).elim
    rw [hsum0, mul_one] at hroot'
    have h4top : v (4 : K) = ⊤ := by rw [hroot', v.map_zero]
    rw [hv4] at h4top
    exact WithTop.coe_ne_top h4top
  have hvz_ne_top : v z ≠ ⊤ := by
    intro htop
    have h1 : (0 : WithTop ℤ) = ⊤ := by
      calc (0 : WithTop ℤ) = v 1 := v.map_one.symm
        _ = v (z * z⁻¹) := by rw [mul_inv_cancel₀ hz_ne]
        _ = v z + v z⁻¹ := v.map_mul z z⁻¹
        _ = ⊤ + v z⁻¹ := by rw [htop]
        _ = ⊤ := WithTop.top_add _
    exact WithTop.zero_ne_top h1
  obtain ⟨vz, hvz⟩ := WithTop.ne_top_iff_exists.mp hvz_ne_top
  have hvz_pos : 0 < vz := by
    by_contra hle
    push Not at hle
    have hsum_ge : (((n - 1 : ℤ) * vz : ℤ) : WithTop ℤ)
        ≤ v (∑ i ∈ Finset.range n, z ^ i) := by
      apply le_addValuation_finset_sum
      intro i hi
      have hi_lt : i < n := Finset.mem_range.mp hi
      rw [v.map_pow, ← hvz, nsmul_coe_withTop]
      exact_mod_cast (by nlinarith : (n - 1 : ℤ) * vz ≤ (i : ℤ) * vz)
    have hrhs_ge : ((2 * e + (n - 1 : ℤ) * vz : ℤ) : WithTop ℤ)
        ≤ v (-(4 * ∑ i ∈ Finset.range n, z ^ i)) := by
      rw [v.map_neg, v.map_mul, hv4, WithTop.coe_add]
      exact add_le_add_right hsum_ge _
    have hlhs_eq : v (z ^ n) = (((n : ℤ) * vz : ℤ) : WithTop ℤ) := by
      rw [v.map_pow, ← hvz, nsmul_coe_withTop]
    rw [hz_eq] at hlhs_eq
    have hineq : ((2 * e + (n - 1 : ℤ) * vz : ℤ) : WithTop ℤ)
        ≤ (((n : ℤ) * vz : ℤ) : WithTop ℤ) := hlhs_eq ▸ hrhs_ge
    have hineq' : 2 * e + (n - 1 : ℤ) * vz ≤ (n : ℤ) * vz := by exact_mod_cast hineq
    nlinarith
  have hsum_eq : ∑ i ∈ Finset.range n, z ^ i
      = 1 + ∑ i ∈ Finset.range (n - 1), z ^ (i + 1) := by
    have hn_succ : n = (n - 1) + 1 := by omega
    rw [hn_succ, Finset.sum_range_succ']
    simp [add_comm]
  have htail_pos : (0 : WithTop ℤ) < v (∑ i ∈ Finset.range (n - 1), z ^ (i + 1)) := by
    apply addValuation_finset_sum_pos
    intro i _
    rw [v.map_pow, ← hvz, nsmul_coe_withTop]
    exact_mod_cast (mul_pos (by omega : (0 : ℤ) < ((i + 1 : ℕ) : ℤ)) hvz_pos)
  have hsum_val : v (∑ i ∈ Finset.range n, z ^ i) = 0 := by
    rw [hsum_eq, v.map_add_eq_of_lt_left (by simpa [v.map_one] using htail_pos), v.map_one]
  have heq_top : (((n : ℤ) * vz : ℤ) : WithTop ℤ) = ((2 * e : ℤ) : WithTop ℤ) := by
    have hlhs : v (z ^ n) = (((n : ℤ) * vz : ℤ) : WithTop ℤ) := by
      rw [v.map_pow, ← hvz, nsmul_coe_withTop]
    rw [← hlhs, hz_eq, v.map_neg, v.map_mul, hv4, hsum_val, add_zero]
  have hnat_cast : (n : ℤ) = (2 * t - 1 : ℤ) := by
    rw [hn_def]
    omega
  have heq : (2 * t - 1 : ℤ) * vz = 2 * e := by
    rw [← hnat_cast]
    exact_mod_cast heq_top
  have hcop : IsCoprime (2 * t - 1 : ℤ) (2 : ℤ) :=
    ⟨-1, (t : ℤ), by ring⟩
  refine ⟨vz, hvz.symm, heq, ?_, ?_⟩
  · exact hcop.dvd_of_dvd_mul_left ⟨vz, heq.symm⟩
  · exact hcop.symm.dvd_of_dvd_mul_left ⟨e, by linarith⟩

/-- Under the totally ramified normalization `v 2 = 2t - 1`, every root `z` of `gPoly t`
has valuation `v z = 2`. -/
theorem gPoly_root_val_eq_two {t : ℕ} (ht : 2 ≤ t)
    {K : Type*} [Field K] (v : AddValuation K (WithTop ℤ))
    {e : ℤ} (he_pos : 0 < e) (hv2 : v (2 : K) = (e : WithTop ℤ))
    (z : K) (hroot : (gPoly t).eval₂ (Int.castRingHom K) z = 0)
    (he_eq : e = (2 * t - 1 : ℤ)) :
    v z = (2 : WithTop ℤ) := by
  obtain ⟨vz, hvz, hslope, _, _⟩ := gPoly_ramification_dvd ht v he_pos hv2 z hroot
  have hne : (2 * t - 1 : ℤ) ≠ 0 := by omega
  have hvz2 : vz = 2 := by
    apply mul_left_cancel₀ hne
    rw [hslope, he_eq]
    ring
  rw [hvz, hvz2]
  rfl

#print axioms gPoly_monic
#print axioms gPoly_natDegree
#print axioms gPoly_coeff_zero
#print axioms gPoly_coeff_lt
#print axioms gPoly_geom_identity
#print axioms gPoly_irreducible_int
#print axioms gPoly_irreducible_rat
#print axioms gPoly_ramification_dvd
#print axioms gPoly_root_val_eq_two

end Wall2AllFieldsTie
