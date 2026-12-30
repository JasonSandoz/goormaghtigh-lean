/-
  Standalone Mathlib-only kernel-verified `ZMod 2` local Selmer matrix certificates
  and conditional `dim_{F_2} Sel^2(J_t) ≤ r_t` bounds for ALL 9 remaining curves:
  `t = 11, 12, 13 (Branch B), 14, 15, 16 (routeb + fast_v3), 17, 18, 19 (Branch B)`.

  Namespace: `Wall2T11T19SelmerCerts`.
  Zero `drafts.*` imports, zero `sorry`, zero `native_decide`, strictly standard axioms
  `{propext, Classical.choice, Quot.sound}`.

  **CRITICAL HONESTY — `GRH = 1` vs UNCONDITIONAL KERNEL ARITHMETIC**:
  - For every matrix `M_t` below, the `ZMod 2` rank/kernel certificate
    (`M * B = 0`, `L * B = I_r`, `B * L + P * M = I_n`, `B * d0Coords = d0`, `M * d0 = 0`,
    `d0 ≠ 0`, and `Module.finrank (ZMod 2) (LinearMap.ker M_t.mulVecLin) = r_t`) is
    **100% unconditional pure Lean kernel arithmetic** (pure `decide`, zero `native_decide`).
  - However, for `t = 11..18` (and the `c19_selmer_export.json` Selmer export), the
    `selEquiv` / `Cl_S(K_t)[2] = 0` hypothesis (`kerPsiDim = 0`) and `S`-unit ambient
    coordinates are currently **`GRH = 1`** (PARI `bnfinit` class group / unit group
    remain uncertified / GRH-conditional; `bnfcertify` is owed or timed out).
  - Additionally, note exporter caveats verbatim from the pinned JSONs:
    - `t = 13` (`c13_selmer_export.json`, Branch B): `omittedModelBadPrimes = [269]`
      (audit owed/deferred, omission not yet justified); `isoUsed = 0`.
    - `t = 16` (`t16_selmer_routeb_export.json`, primary `t16`): `isoUsed = 0`, `kerDim = 2`,
      `kerDimUpper = 2` (used by `drafts/wall2_t16_coleman_cert.lean`). The earlier pinned
      `drafts/t16_selmer_fast_v3.json` (`t16V3`, `kerDim = 3`, `isoUsed = 2`, `kerDimUpper = 5`)
      is also certified here for completeness.
    - `t = 17` (`t17_selmer_fast_v3.json`): `isoUsed = 2`, so the JSON's conservative upper
      bound with uncertified isotropic rows is `kerDimUpper = 7` (bare matrix `kerDim = 5`).
    - `t = 19` (`c19_selmer_export.json`, Branch B): `isoUsed = 1`, so `kerDimUpper = 7`
      (bare matrix `kerDim = 6`). Note that `t = 19` (both Branch A and Branch B) is
      independently being closed **`GRH = 0`** via spectral height bounds + pure-Lean
      wheel/QR sieves in `drafts/t19_branchA_agg_grh0.lean`,
      `drafts/t19_branchB_agg_grh0.lean`, and `drafts/t19_closed_bridge_grh0.lean`.

  | `tag`   | `t` (Br) | `dim(M)` | `kerDim` | `kerDimUpper` | `iso` | `kerPsi` | `GRH` | Source JSON |
  |---------|----------|----------|----------|---------------|-------|----------|-------|-------------|
  | `t11`   | 11 (A)   |  26 × 26 |    4     |       4       |   0   |    0     |   1   | `drafts/t11_selmer_fast_v3.json` |
  | `t12`   | 12 (A)   |  39 × 39 |    7     |       7       |   0   |    0     |   1   | `drafts/t12_selmer_fast_v3.json` |
  | `t13`   | 13 (B)   |  45 × 45 |    2     |       2       |   0   |    0     |   1   | `drafts/c13_selmer_export.json` |
  | `t14`   | 14 (A)   |  47 × 47 |    6     |       6       |   0   |    0     |   1   | `drafts/t14_selmer_fast_v3.json` |
  | `t15`   | 15 (A)   |  38 × 38 |    5     |       5       |   0   |    0     |   1   | `drafts/t15_selmer_fast_v3.json` |
  | `t16`   | 16 (A)   |  56 × 56 |    2     |       2       |   0   |    0     |   1   | `drafts/t16_selmer_routeb_export.json` |
  | `t16V3` | 16 (A)   |  56 × 56 |    3     |       5       |   2   |    0     |   1   | `drafts/t16_selmer_fast_v3.json` |
  | `t17`   | 17 (A)   |  31 × 31 |    5     |       7       |   2   |    0     |   1   | `drafts/t17_selmer_fast_v3.json` |
  | `t18`   | 18 (A)   |  48 × 48 |   11     |      11       |   0   |    0     |   1   | `drafts/t18_selmer_fast_v3.json` |
  | `t19B`  | 19 (B)   |  52 × 52 |    6     |       7       |   1   |    0     |  1*   | `drafts/c19_selmer_export.json` |

  `*` `c19_selmer_export.json` itself is `GRH = 1`; `t = 19` [A/B] is being eliminated `GRH = 0`
  via spectral + pure-Lean sieve (`drafts/t19_branch{A,B}_agg_grh0.lean`).

  Engine: exact copy of the compact `List ℕ` bitmask `SelmerCert m n r` engine from
  `drafts/wall2_grh0_t4_t10_selmer_certs.lean`. For every curve, `M.mulVec d0 = 0` is
  derived algebraically from `B.mulVec d0Coords = d0` and `M * B = 0` to keep kernel
  reduction lean and avoid `maxRecDepth` pressure.
-/

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Field.ZMod
import Mathlib.Algebra.Polynomial.BigOperators
import Mathlib.Algebra.Polynomial.Degree.Lemmas
import Mathlib.Algebra.Polynomial.Eval.Irreducible
import Mathlib.Data.Matrix.Basic
import Mathlib.Data.Nat.Bitwise
import Mathlib.Data.ZMod.Basic
import Mathlib.LinearAlgebra.Dimension.Finrank
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.LinearAlgebra.Matrix.ToLin
import Mathlib.NumberTheory.NumberField.ClassNumber
import Mathlib.RingTheory.AdjoinRoot
import Mathlib.RingTheory.DedekindDomain.SelmerGroup
import Mathlib.RingTheory.DedekindDomain.SInteger
import Mathlib.RingTheory.Polynomial.Basic
import Mathlib.RingTheory.Polynomial.GaussLemma
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring


namespace Wall2T11T19SelmerCerts

open scoped BigOperators nonZeroDivisors NumberField
open Polynomial

private instance instFactPrimeTwo : Fact (Nat.Prime 2) := ⟨Nat.prime_two⟩
private instance instFactPosTwo : Fact (0 < 2) := ⟨by decide⟩

/-! ### Section 1: Universal Wall-2 number fields `K_t` for all `t ≥ 2` -/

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
  have hPmap_eq : P.map φ = X ^ d := by
    have h := eq_X_pow_of_monic_dvd_X_pow n (hP.map φ) ⟨Q.map φ, hmap.symm⟩
    rwa [hP.natDegree_map φ] at h
  have hQmap_eq : Q.map φ = X ^ Q.natDegree := by
    have h := eq_X_pow_of_monic_dvd_X_pow n (hQ.map φ)
      ⟨P.map φ, by rw [mul_comm]; exact hmap.symm⟩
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
  have hPQ0 : P.coeff 0 * Q.coeff 0 = 4 := by
    have h := congrArg (fun f : Polynomial ℤ => f.coeff 0) hmul
    rw [gPoly_coeff_zero ht, Polynomial.mul_coeff_zero] at h
    exact h.symm
  obtain ⟨a, ha⟩ := hPdvd 0 hPpos
  obtain ⟨b, hb⟩ := hQdvd 0 hQdeg_pos
  have hab : a * b = 1 := by
    rw [ha, hb] at hPQ0
    linarith
  have hQ0_cases : Q.coeff 0 = 2 ∨ Q.coeff 0 = -2 := by
    rcases Int.eq_one_or_neg_one_of_mul_eq_one' hab with ⟨_, rfl⟩ | ⟨_, rfl⟩ <;> omega
  have hcoeff_d : (P * Q).coeff d = 4 := by
    rw [← hmul, gPoly_coeff_lt ht (by omega)]
  have hmem : (d, 0) ∈ Finset.antidiagonal d := by
    simp [Finset.mem_antidiagonal]
  have hdecomp : (P * Q).coeff d = P.coeff d * Q.coeff 0
      + ∑ ij ∈ (Finset.antidiagonal d).erase (d, 0), P.coeff ij.1 * Q.coeff ij.2 := by
    rw [Polynomial.coeff_mul, ← Finset.add_sum_erase _ _ hmem]
  have hrest_dvd : (4 : ℤ) ∣
      ∑ ij ∈ (Finset.antidiagonal d).erase (d, 0), P.coeff ij.1 * Q.coeff ij.2 := by
    apply Finset.dvd_sum
    intro ij hij
    have hne : ij ≠ (d, 0) := Finset.ne_of_mem_erase hij
    have hij_sum : ij.1 + ij.2 = d := Finset.mem_antidiagonal.mp (Finset.mem_of_mem_erase hij)
    have h1 : ij.1 < d := by
      by_contra hge
      exact hne (Prod.ext (by omega) (by omega))
    obtain ⟨u, hu⟩ := hPdvd ij.1 h1
    obtain ⟨v, hv⟩ := hQdvd ij.2 (by omega)
    exact ⟨u * v, by rw [hu, hv]; ring⟩
  obtain ⟨k, hk⟩ := hrest_dvd
  have hPd_one : P.coeff d = 1 := hP.coeff_natDegree
  rw [hdecomp, hPd_one, one_mul, hk] at hcoeff_d
  rcases hQ0_cases with h2 | hm2 <;> omega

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
      have hd0 : P'.natDegree = 0 := Nat.eq_zero_of_le_zero (Nat.le_of_not_lt h0)
      exact hP'_nu (Polynomial.eq_one_of_monic_natDegree_zero hP'_mon hd0 ▸ isUnit_one)
    have hQ'_pos : 0 < Q'.natDegree := by
      by_contra h0
      have hd0 : Q'.natDegree = 0 := Nat.eq_zero_of_le_zero (Nat.le_of_not_lt h0)
      exact hQ'_nu (Polynomial.eq_one_of_monic_natDegree_zero hQ'_mon hd0 ▸ isUnit_one)
    have hsum : P'.natDegree + Q'.natDegree = 2 * t - 1 := by
      rw [← Polynomial.natDegree_mul hP'_mon.ne_zero hQ'_mon.ne_zero, ← hmul', hg_deg]
    rcases lt_or_gt_of_ne (show P'.natDegree ≠ Q'.natDegree by omega) with hlt | hgt
    · exact gPoly_no_monic_factor_lt ht hP'_mon hQ'_mon hmul' hP'_pos hlt
    · exact gPoly_no_monic_factor_lt ht hQ'_mon hP'_mon (by rw [mul_comm]; exact hmul')
        hQ'_pos hgt

theorem gPoly_irreducible_rat {t : ℕ} (ht : 2 ≤ t) :
    Irreducible ((gPoly t).map (Int.castRingHom ℚ)) :=
  (Polynomial.IsPrimitive.Int.irreducible_iff_irreducible_map_cast
    (gPoly_monic ht).isPrimitive).mp (gPoly_irreducible_int ht)

/-- The degree-`(2t - 1)` Wall-2 number field `K_t = ℚ[X] / (gPoly t)`. -/
noncomputable abbrev gPolyQ (t : ℕ) : Polynomial ℚ :=
  (gPoly t).map (Int.castRingHom ℚ)

instance instFactIrredGPolyQ (t : ℕ) [ht : Fact (2 ≤ t)] : Fact (Irreducible (gPolyQ t)) :=
  ⟨gPoly_irreducible_rat ht.out⟩

abbrev Kt (t : ℕ) : Type := AdjoinRoot (gPolyQ t)

instance instFactTwoLe11 : Fact (2 ≤ 11) := ⟨by decide⟩
instance instFactTwoLe12 : Fact (2 ≤ 12) := ⟨by decide⟩
instance instFactTwoLe13 : Fact (2 ≤ 13) := ⟨by decide⟩
instance instFactTwoLe14 : Fact (2 ≤ 14) := ⟨by decide⟩
instance instFactTwoLe15 : Fact (2 ≤ 15) := ⟨by decide⟩
instance instFactTwoLe16 : Fact (2 ≤ 16) := ⟨by decide⟩
instance instFactTwoLe17 : Fact (2 ≤ 17) := ⟨by decide⟩
instance instFactTwoLe18 : Fact (2 ≤ 18) := ⟨by decide⟩
instance instFactTwoLe19 : Fact (2 ≤ 19) := ⟨by decide⟩


instance instNumberFieldKt (t : ℕ) [ht : Fact (2 ≤ t)] : NumberField (Kt t) :=
  { to_charZero := inferInstance
    to_finiteDimensional := by
      have hne : gPolyQ t ≠ 0 := (gPoly_irreducible_rat ht.out).ne_zero
      exact (AdjoinRoot.powerBasis hne).finite }

/-! ### Section 2: Diamond-free `ZMod 2`-modules on `K⟮S, 2⟯` and `S.unit K / (S.unit K)²` -/

/-- `ZMod 2`-module structure on any additive commutative monoid killed by `2`
(avoids `SubmonoidClass.toCommMonoid` diamonds on `Additive ↥selmerGroup`). -/
@[instance_reducible]
def zmod2ModuleOfTwoNsmul {A : Type*} [AddCommMonoid A] (h2 : ∀ x : A, (2 : ℕ) • x = 0) :
    Module (ZMod 2) A where
  smul a x := (a.val : ℕ) • x
  one_smul x := one_nsmul x
  mul_smul a b x := by
    change ((a * b).val : ℕ) • x = (a.val : ℕ) • ((b.val : ℕ) • x)
    rw [ZMod.val_mul, ← mul_nsmul']
    have hmod : a.val * b.val = a.val * b.val % 2 + (a.val * b.val / 2) * 2 :=
      (Nat.div_add_mod _ 2).symm.trans (by ring)
    conv_rhs => rw [hmod]
    rw [add_nsmul, mul_nsmul', h2, nsmul_zero, add_zero]
  smul_zero a := nsmul_zero _
  smul_add a x y := nsmul_add x y _
  add_smul a b x := by
    change ((a + b).val : ℕ) • x = (a.val : ℕ) • x + (b.val : ℕ) • x
    rw [ZMod.val_add, ← add_nsmul]
    have hmod : a.val + b.val = (a.val + b.val) % 2 + ((a.val + b.val) / 2) * 2 :=
      (Nat.div_add_mod _ 2).symm.trans (by ring)
    conv_rhs => rw [hmod]
    rw [add_nsmul, mul_nsmul', h2, nsmul_zero, add_zero]
  zero_smul x := zero_nsmul x

open IsDedekindDomain IsDedekindDomain.selmerGroup

local notation:max K "⟮" S "," n "⟯" => @selmerGroup _ _ _ K _ _ _ S n

section GenericSelmer2

variable {K : Type*} [Field K] [NumberField K]

theorem selmer2_sq_eq_one (S : Set (HeightOneSpectrum (𝓞 K))) (x : K⟮S, 2⟯) :
    x ^ 2 = 1 := by
  rcases x with ⟨q, _⟩
  obtain ⟨u, rfl⟩ := QuotientGroup.mk_surjective q
  apply Subtype.ext
  change (QuotientGroup.mk u : Kˣ ⧸ (powMonoidHom 2 : Kˣ →* Kˣ).range) ^ 2 = 1
  rw [← QuotientGroup.mk_pow, QuotientGroup.eq_one_iff]
  exact ⟨u, rfl⟩

theorem sunitQuot2_sq_eq_one (S : Set (HeightOneSpectrum (𝓞 K)))
    (x : S.unit K ⧸ (powMonoidHom 2 : S.unit K →* S.unit K).range) :
    x ^ 2 = 1 := by
  obtain ⟨u, rfl⟩ := QuotientGroup.mk_surjective x
  rw [← QuotientGroup.mk_pow, QuotientGroup.eq_one_iff]
  exact ⟨u, rfl⟩

theorem selmer2_two_nsmul_eq_zero (S : Set (HeightOneSpectrum (𝓞 K)))
    (x : Additive (K⟮S, 2⟯)) :
    (2 : ℕ) • x = 0 := by
  show Additive.ofMul (Additive.toMul x ^ 2) = Additive.ofMul 1
  rw [selmer2_sq_eq_one]

theorem sunitQuot2_two_nsmul_eq_zero (S : Set (HeightOneSpectrum (𝓞 K)))
    (x : Additive (S.unit K ⧸ (powMonoidHom 2 : S.unit K →* S.unit K).range)) :
    (2 : ℕ) • x = 0 := by
  show Additive.ofMul (Additive.toMul x ^ 2) = Additive.ofMul 1
  rw [sunitQuot2_sq_eq_one]

@[instance_reducible]
noncomputable def instZMod2Selmer2 (S : Set (HeightOneSpectrum (𝓞 K))) :
    Module (ZMod 2) (Additive (K⟮S, 2⟯)) :=
  zmod2ModuleOfTwoNsmul (selmer2_two_nsmul_eq_zero S)

@[instance_reducible]
noncomputable def instZMod2SUnitQuot2 (S : Set (HeightOneSpectrum (𝓞 K))) :
    Module (ZMod 2) (Additive (S.unit K ⧸ (powMonoidHom 2 : S.unit K →* S.unit K).range)) :=
  zmod2ModuleOfTwoNsmul (sunitQuot2_two_nsmul_eq_zero S)

end GenericSelmer2

/-! ### Section 3: Bitmask-backed `ZMod 2` matrix certificate engine (pure `decide`) -/

/-- Decode a natural number bitmask into a length-`n` vector over `ZMod 2`. -/
def bitVecZ2 (n : ℕ) (a : ℕ) : Fin n → ZMod 2 :=
  fun j => if a.testBit j.val then 1 else 0

/-- Decode a list of row bitmasks into an `m × n` matrix over `ZMod 2`. -/
def matOfRowMasks (m n : ℕ) (masks : List ℕ) : Matrix (Fin m) (Fin n) (ZMod 2) :=
  fun i j => if (masks.getD i.val 0).testBit j.val then 1 else 0

private theorem bitVecZ2_zero (n : ℕ) : bitVecZ2 n 0 = 0 := by
  ext j
  simp [bitVecZ2, Nat.zero_testBit]

private theorem bitVecZ2_xor (n a b : ℕ) :
    bitVecZ2 n (a ^^^ b) = bitVecZ2 n a + bitVecZ2 n b := by
  ext j
  simp only [bitVecZ2, Pi.add_apply, Nat.testBit_xor]
  cases a.testBit j.val <;> cases b.testBit j.val <;> decide

private theorem bitVecZ2_two_pow_apply {n : ℕ} (i j : Fin n) :
    bitVecZ2 n (2 ^ i.val) j = if i = j then 1 else 0 := by
  simp only [bitVecZ2, Nat.testBit_two_pow]
  by_cases h : i.val = j.val
  · rw [ite_eq_left (Fin.ext h)]
    simp [h]
  · rw [ite_eq_right (fun heq => h (congrArg Fin.val heq))]
    simp [h]

/-- Recursive XOR combination of rows of `bs` selected by bits of `rowA` starting at offset `k`. -/
def mulRowMaskAux (rowA : ℕ) (k : ℕ) : List ℕ → ℕ
  | [] => 0
  | b :: bs => (if rowA.testBit k then b else 0) ^^^ mulRowMaskAux rowA (k + 1) bs

private theorem bitVecZ2_mulRowMaskAux_apply {n : ℕ} (rowA k : ℕ) (bs : List ℕ) (j : Fin n) :
    bitVecZ2 n (mulRowMaskAux rowA k bs) j =
      ∑ idx : Fin bs.length,
        (if rowA.testBit (k + idx.val) then (1 : ZMod 2) else 0) *
        (if (bs.getD idx.val 0).testBit j.val then 1 else 0) := by
  induction bs generalizing k with
  | nil =>
    simp [mulRowMaskAux, bitVecZ2_zero]
  | cons b bs ih =>
    rw [mulRowMaskAux, bitVecZ2_xor, Pi.add_apply, ih (k + 1)]
    symm
    change ∑ idx : Fin (bs.length + 1),
      (if rowA.testBit (k + idx.val) then (1 : ZMod 2) else 0) *
      (if ((b :: bs).getD idx.val 0).testBit j.val then 1 else 0) = _
    rw [Fin.sum_univ_succ]
    symm
    congr 1
    · simp only [bitVecZ2, Fin.val_zero, add_zero, List.getD_cons_zero]
      cases rowA.testBit k <;> cases h2 : b.testBit j.val <;>
        simp [h2, Nat.zero_testBit]
    · refine Finset.sum_congr rfl fun idx _ => ?_
      have hidx : k + 1 + idx.val = k + (idx.val + 1) := by omega
      simp [Fin.val_succ, hidx]

private theorem matMul_apply_eq_bitVecZ2 {m k n : ℕ}
    (as bs : List ℕ) (hB : bs.length = k) (i : Fin m) (j : Fin n) :
    (matOfRowMasks m k as * matOfRowMasks k n bs) i j =
      bitVecZ2 n (mulRowMaskAux (as.getD i.val 0) 0 bs) j := by
  rw [bitVecZ2_mulRowMaskAux_apply, Matrix.mul_apply]
  let e : Fin bs.length ≃ Fin k := finCongr hB
  rw [← Equiv.sum_comp e]
  refine Finset.sum_congr rfl fun idx _ => ?_
  have hval : (e idx).val = idx.val := rfl
  simp [matOfRowMasks, hval]

/-- Parity (dot product mod 2) of bits of `a &&& b` over positions `0..k-1`. -/
def dotBitAux (a b : ℕ) : ℕ → Bool
  | 0 => false
  | k + 1 => xor (a.testBit k && b.testBit k) (dotBitAux a b k)

private theorem bool_xor_and_z2 (x y z : Bool) :
    (if xor (x && y) z then (1 : ZMod 2) else 0) =
      (if z then 1 else 0) + (if x then 1 else 0) * (if y then 1 else 0) := by
  cases x <;> cases y <;> cases z <;> decide

private theorem dotBitAux_spec (a b k : ℕ) :
    (if dotBitAux a b k then (1 : ZMod 2) else 0) =
      ∑ idx : Fin k,
        (if a.testBit idx.val then (1 : ZMod 2) else 0) *
        (if b.testBit idx.val then 1 else 0) := by
  induction k with
  | zero => simp [dotBitAux]
  | succ k ih =>
    rw [dotBitAux, Fin.sum_univ_castSucc]
    simp only [Fin.val_castSucc, Fin.val_last]
    rw [← ih]
    exact bool_xor_and_z2 (a.testBit k) (b.testBit k) (dotBitAux a b k)

/-- Check `A * B = 0` for `m × k` times `k × n` row-bitmask matrices. -/
def checkMatMulZero (as bs : List ℕ) (m k : ℕ) : Bool :=
  bs.length == k &&
    (List.range m).all fun i => mulRowMaskAux (as.getD i 0) 0 bs == 0

/-- Check `A * B = I_m` for `m × k` times `k × m` row-bitmask matrices. -/
def checkMatMulOne (as bs : List ℕ) (m k : ℕ) : Bool :=
  bs.length == k &&
    (List.range m).all fun i => mulRowMaskAux (as.getD i 0) 0 bs == 2 ^ i

/-- Check `B * L + P * M = I_n` for `n × r`, `r × n`, `n × m`, `m × n` row-bitmask matrices. -/
def checkBLAddPM (bs ls ps ms : List ℕ) (m n r : ℕ) : Bool :=
  ls.length == r && ms.length == m &&
    (List.range n).all fun i =>
      (mulRowMaskAux (bs.getD i 0) 0 ls ^^^ mulRowMaskAux (ps.getD i 0) 0 ms) == 2 ^ i

/-- Check `M.mulVec v = 0` for an `m × n` row-bitmask matrix `M` and bitmask vector `v`. -/
def checkMulVecZero (ms : List ℕ) (v m n : ℕ) : Bool :=
  (List.range m).all fun i => dotBitAux (ms.getD i 0) v n == false

/-- Check `A.mulVec v = w` for an `m × n` row-bitmask matrix `A` and bitmask vectors `v, w`. -/
def checkMulVecEq (as : List ℕ) (v w m n : ℕ) : Bool :=
  (List.range m).all fun i => dotBitAux (as.getD i 0) v n == w.testBit i

/-- Check that `bitVecZ2 n v ≠ 0` by finding a set bit below `n`. -/
def checkBitVecNeZero (v n : ℕ) : Bool :=
  (List.range n).any fun j => v.testBit j

theorem matMul_eq_zero_of_check {m k n : ℕ} (as bs : List ℕ)
    (h : checkMatMulZero as bs m k = true) :
    matOfRowMasks m k as * matOfRowMasks k n bs = 0 := by
  simp only [checkMatMulZero, Bool.and_eq_true, beq_iff_eq, List.all_eq_true,
    List.mem_range] at h
  ext i j
  rw [matMul_apply_eq_bitVecZ2 as bs h.1 i j, h.2 i.val i.isLt, bitVecZ2_zero]
  rfl

theorem matMul_eq_one_of_check {m k : ℕ} (as bs : List ℕ)
    (h : checkMatMulOne as bs m k = true) :
    matOfRowMasks m k as * matOfRowMasks k m bs = 1 := by
  simp only [checkMatMulOne, Bool.and_eq_true, beq_iff_eq, List.all_eq_true,
    List.mem_range] at h
  ext i j
  rw [matMul_apply_eq_bitVecZ2 as bs h.1 i j, h.2 i.val i.isLt, bitVecZ2_two_pow_apply,
    Matrix.one_apply]

theorem matBLAddPM_eq_one_of_check {m n r : ℕ} (bs ls ps ms : List ℕ)
    (h : checkBLAddPM bs ls ps ms m n r = true) :
    matOfRowMasks n r bs * matOfRowMasks r n ls +
      matOfRowMasks n m ps * matOfRowMasks m n ms = 1 := by
  simp only [checkBLAddPM, Bool.and_eq_true, beq_iff_eq, List.all_eq_true,
    List.mem_range] at h
  ext i j
  rw [Matrix.add_apply, matMul_apply_eq_bitVecZ2 bs ls h.1.1 i j,
    matMul_apply_eq_bitVecZ2 ps ms h.1.2 i j, ← Pi.add_apply, ← bitVecZ2_xor,
    h.2 i.val i.isLt, bitVecZ2_two_pow_apply, Matrix.one_apply]

theorem mulVec_eq_zero_of_check (m n : ℕ) (ms : List ℕ) (v : ℕ)
    (h : checkMulVecZero ms v m n = true) :
    (matOfRowMasks m n ms).mulVec (bitVecZ2 n v) = 0 := by
  simp only [checkMulVecZero, List.all_eq_true, List.mem_range, beq_iff_eq] at h
  ext i
  rw [Matrix.mulVec, dotProduct]
  change ∑ idx : Fin n,
    (if (ms.getD i.val 0).testBit idx.val then (1 : ZMod 2) else 0) *
    (if v.testBit idx.val then 1 else 0) = 0
  rw [← dotBitAux_spec, h i.val i.isLt]
  rfl

theorem mulVec_eq_of_check (m n : ℕ) (as : List ℕ) (v w : ℕ)
    (h : checkMulVecEq as v w m n = true) :
    (matOfRowMasks m n as).mulVec (bitVecZ2 n v) = bitVecZ2 m w := by
  simp only [checkMulVecEq, List.all_eq_true, List.mem_range, beq_iff_eq] at h
  ext i
  rw [Matrix.mulVec, dotProduct]
  change ∑ idx : Fin n,
    (if (as.getD i.val 0).testBit idx.val then (1 : ZMod 2) else 0) *
    (if v.testBit idx.val then 1 else 0) = if w.testBit i.val then 1 else 0
  rw [← dotBitAux_spec, h i.val i.isLt]

theorem bitVecZ2_ne_zero_of_check (n v : ℕ)
    (h : checkBitVecNeZero v n = true) :
    bitVecZ2 n v ≠ 0 := by
  simp only [checkBitVecNeZero, List.any_eq_true, List.mem_range] at h
  obtain ⟨j, hj, hbit⟩ := h
  intro hz
  have := congrFun hz ⟨j, hj⟩
  simp [bitVecZ2, hbit] at this

/-- Parameterized `ZMod 2` exact-kernel certificate for an `m × n` matrix `M`
with `r`-dimensional kernel spanned by the columns of `B`. -/
structure SelmerCert (m n r : ℕ) where
  M : Matrix (Fin m) (Fin n) (ZMod 2)
  B : Matrix (Fin n) (Fin r) (ZMod 2)
  L : Matrix (Fin r) (Fin n) (ZMod 2)
  P : Matrix (Fin n) (Fin m) (ZMod 2)
  hMB : M * B = 0
  hLB : L * B = 1
  hBLPM : B * L + P * M = 1

namespace SelmerCert

/-- Construct a `SelmerCert m n r` directly from bitmask rows and pure-`decide` checks. -/
def ofBitmasks {m n r : ℕ} (ms bs ls ps : List ℕ)
    (hMB : checkMatMulZero ms bs m n = true)
    (hLB : checkMatMulOne ls bs r n = true)
    (hBLPM : checkBLAddPM bs ls ps ms m n r = true) : SelmerCert m n r where
  M := matOfRowMasks m n ms
  B := matOfRowMasks n r bs
  L := matOfRowMasks r n ls
  P := matOfRowMasks n m ps
  hMB := matMul_eq_zero_of_check ms bs hMB
  hLB := matMul_eq_one_of_check ls bs hLB
  hBLPM := matBLAddPM_eq_one_of_check bs ls ps ms hBLPM

variable {m n r : ℕ} (c : SelmerCert m n r)

theorem M_mulVec_B (v : Fin r → ZMod 2) : c.M.mulVec (c.B.mulVec v) = 0 := by
  rw [Matrix.mulVec_mulVec, c.hMB, Matrix.zero_mulVec]

theorem L_mulVec_B (v : Fin r → ZMod 2) : c.L.mulVec (c.B.mulVec v) = v := by
  rw [Matrix.mulVec_mulVec, c.hLB, Matrix.one_mulVec]

theorem basis_injective : Function.Injective c.B.mulVecLin := by
  intro u v huv
  have h := congrArg c.L.mulVec huv
  simpa [c.L_mulVec_B] using h

theorem ker_eq_range :
    LinearMap.ker c.M.mulVecLin = LinearMap.range c.B.mulVecLin := by
  ext x
  rw [LinearMap.mem_ker, LinearMap.mem_range]
  constructor
  · intro hx
    refine ⟨c.L.mulVec x, ?_⟩
    have hmul : (c.B * c.L + c.P * c.M).mulVec x = x := by
      rw [c.hBLPM, Matrix.one_mulVec]
    rw [Matrix.add_mulVec, ← Matrix.mulVec_mulVec, ← Matrix.mulVec_mulVec,
      show c.M.mulVec x = 0 from hx, Matrix.mulVec_zero, add_zero] at hmul
    exact hmul
  · rintro ⟨v, rfl⟩
    exact c.M_mulVec_B v

/-- Linear equivalence `(Fin r → ZMod 2) ≃ₗ[ZMod 2] ker(M)`. -/
noncomputable def kerEquiv :
    (Fin r → ZMod 2) ≃ₗ[ZMod 2] LinearMap.ker c.M.mulVecLin :=
  LinearEquiv.ofBijective
    (c.B.mulVecLin.codRestrict (LinearMap.ker c.M.mulVecLin) (fun v => c.M_mulVec_B v))
    ⟨fun _ _ h => c.basis_injective (congrArg Subtype.val h),
     fun ⟨x, hx⟩ => by
       have hmem : x ∈ LinearMap.range c.B.mulVecLin := c.ker_eq_range ▸ hx
       obtain ⟨v, hv⟩ := hmem
       exact ⟨v, Subtype.ext hv⟩⟩

/-- **Unconditional kernel-verified `F_2`-dimension**: `dim_{F_2} ker(M) = r`. -/
theorem finrank_ker_eq :
    Module.finrank (ZMod 2) (LinearMap.ker c.M.mulVecLin) = r := by
  rw [← c.kerEquiv.finrank_eq, Module.finrank_fin_fun]

/-- When `r = 1`, any nonzero vector `d0 ∈ ker(M)` spans `ker(M)`. -/
theorem ker_eq_span_d0 (c : SelmerCert m n 1) (d0 : Fin n → ZMod 2)
    (hd0_ker : c.M.mulVec d0 = 0) (hd0_ne : d0 ≠ 0) :
    LinearMap.ker c.M.mulVecLin = Submodule.span (ZMod 2) {d0} := by
  symm
  apply Submodule.eq_of_le_of_finrank_eq
  · exact Submodule.span_le.mpr (Set.singleton_subset_iff.mpr hd0_ker)
  · rw [finrank_span_singleton hd0_ne, c.finrank_ker_eq]

section SelmerRankBound

variable {K : Type*} [Field K] [NumberField K]
attribute [local instance] instZMod2Selmer2 instZMod2SUnitQuot2

/-- General `dim_{F_2} Sel^2(J_t) ≤ r` bound from a `SelmerCert m n r`, a multiplicative
equivalence `S.unit K / (S.unit K)² ≃* K⟮S, 2⟯` (from `Odd |Cl_S(K)|`, i.e., `Cl_S(K)[2] = 0`),
and an `S`-unit mod-squares coordinate isomorphism. -/
theorem finrank_selmer2_le_of_selEquiv
    (S : Set (HeightOneSpectrum (𝓞 K)))
    (selEquiv : (S.unit K ⧸ (powMonoidHom 2 : S.unit K →* S.unit K).range) ≃* K⟮S, 2⟯)
    (sunitCoords :
      Additive (S.unit K ⧸ (powMonoidHom 2 : S.unit K →* S.unit K).range) ≃ₗ[ZMod 2] (Fin n → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive (K⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2,
      c.M.mulVec (sunitCoords (Additive.ofMul (selEquiv.symm (Additive.toMul x)))) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ r := by
  let selAddEquiv : Additive (K⟮S, 2⟯) ≃ₗ[ZMod 2]
      Additive (S.unit K ⧸ (powMonoidHom 2 : S.unit K →* S.unit K).range) :=
    { toFun := fun x => Additive.ofMul (selEquiv.symm (Additive.toMul x))
      invFun := fun y => Additive.ofMul (selEquiv (Additive.toMul y))
      left_inv := fun x => by simp
      right_inv := fun y => by simp
      map_add' := fun x y => by
        show Additive.ofMul (selEquiv.symm (Additive.toMul x * Additive.toMul y)) = _
        rw [map_mul]; rfl
      map_smul' := fun a x => by
        dsimp only [RingHom.id_apply]
        change Additive.ofMul (selEquiv.symm (Additive.toMul x ^ a.val)) =
          Additive.ofMul (selEquiv.symm (Additive.toMul x) ^ a.val)
        rw [map_pow] }
  let coords : Additive (K⟮S, 2⟯) ≃ₗ[ZMod 2] (Fin n → ZMod 2) := selAddEquiv.trans sunitCoords
  let Ksub : Submodule (ZMod 2) (Fin n → ZMod 2) := LinearMap.ker c.M.mulVecLin
  have hle : Sel2.map coords.toLinearMap ≤ Ksub := by
    rintro _ ⟨x, hx, rfl⟩
    exact hlocal x hx
  have hfin_map : Module.finrank (ZMod 2) (Sel2.map coords.toLinearMap) =
      Module.finrank (ZMod 2) Sel2 :=
    (Submodule.equivMapOfInjective coords.toLinearMap coords.injective Sel2).symm.finrank_eq
  calc Module.finrank (ZMod 2) Sel2
      = Module.finrank (ZMod 2) (Sel2.map coords.toLinearMap) := hfin_map.symm
    _ ≤ Module.finrank (ZMod 2) Ksub := Submodule.finrank_mono hle
    _ = r := c.finrank_ker_eq

/-- Direct `dim_{F_2} Sel^2(J_t) ≤ r` corollary given coordinates on `Additive K⟮S, 2⟯`. -/
theorem finrank_selmer2_le_of_coords
    (S : Set (HeightOneSpectrum (𝓞 K)))
    (coords : Additive (K⟮S, 2⟯) ≃ₗ[ZMod 2] (Fin n → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive (K⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2, c.M.mulVec (coords x) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ r := by
  let Ksub : Submodule (ZMod 2) (Fin n → ZMod 2) := LinearMap.ker c.M.mulVecLin
  have hle : Sel2.map coords.toLinearMap ≤ Ksub := by
    rintro _ ⟨x, hx, rfl⟩
    exact hlocal x hx
  have hfin_map : Module.finrank (ZMod 2) (Sel2.map coords.toLinearMap) =
      Module.finrank (ZMod 2) Sel2 :=
    (Submodule.equivMapOfInjective coords.toLinearMap coords.injective Sel2).symm.finrank_eq
  calc Module.finrank (ZMod 2) Sel2
      = Module.finrank (ZMod 2) (Sel2.map coords.toLinearMap) := hfin_map.symm
    _ ≤ Module.finrank (ZMod 2) Ksub := Submodule.finrank_mono hle
    _ = r := c.finrank_ker_eq

end SelmerRankBound

end SelmerCert

/-! ### Section 4: Kernel-verified `ZMod 2` Selmer certificates for `t = 11..19` -/

/-! #### `t11` (`t = 11`, Branch A, `26 × 26`, `r = 4`, `kerDimUpper = 4`, `isoUsed = 0`, `S_fin = [2, 3, 1933, 13128136722805800971319222468217]`) -/
/-- Row masks of the `26 × 26` `ZMod 2` local Selmer matrix from `drafts/t11_selmer_fast_v3.json`.
Status: **GRH = 1** — bnfinit clgp=[1,[],[]] (GRH-CONDITIONAL; certify owed, drafts/pari_20261219_t11_certify.log incomplete).
Caveat: isoUsed=0, kerDimUpper=4, omittedModelBadPrimes=[].
`rowLabels = ['norm_sign', 'norm_2', 'norm_3', 'norm_1933', 'norm_13128136722805800971319222468217', 'loc2_1', 'loc2_2', 'loc2_3', 'loc2_4', 'loc2_5', 'loc2_6', 'loc2_7', 'loc2_8', 'loc2_9', 'loc2_10', 'loc3_1', 'loc3_2', 'loc3_3', 'loc3_4', 'loc1933_1', 'loc1933_2', 'loc1933_3', 'loc1933_4', 'loc13128136722805800971319222468217_1', 'loc13128136722805800971319222468217_2', 'loc13128136722805800971319222468217_3']`. -/
def t11MMasks : List ℕ :=
  [21073099, 2048, 126976, 393216, 62914560, 3170304,
   17121650, 41231122, 6415328, 64406034, 3793280, 1909234,
   46293952, 28788690, 50881376, 24576, 110592, 36864,
   98304, 3145728, 2621440, 2752512, 917504, 20971520,
   50331648, 29360128]

/-- Row masks of the `26 × 4` kernel basis matrix `B` from `drafts/t11_selmer_fast_v3.json`. -/
def t11BMasks : List ℕ :=
  [14, 12, 1, 2, 4, 0, 8, 0, 0, 8,
   8, 0, 0, 0, 0, 0, 0, 0, 0, 0,
   0, 0, 0, 0, 0, 0]

/-- Row masks of the `4 × 26` left inverse matrix `L` from `drafts/t11_selmer_fast_v3.json`. -/
def t11LMasks : List ℕ :=
  [4, 3, 16, 18]

/-- Row masks of the `26 × 26` projection complement matrix `P` from `drafts/t11_selmer_fast_v3.json`. -/
def t11PMasks : List ℕ :=
  [0, 0, 0, 2124851, 0, 7396792,
   1528248, 2412496, 6343672, 5702192, 212728, 2,
   294916, 98308, 65540, 425988, 163844, 3145728,
   3145736, 4194312, 5275688, 5242888, 2099984, 3182272,
   3458992, 2376304]

/-- Bitmask of distinguished kernel vector `d0` (`d0Coords = [1, 0, 1, 0]`) for `t11`. -/
def t11D0Mask : ℕ := 23
def t11D0CoordsMask : ℕ := 5

def t11M : Matrix (Fin 26) (Fin 26) (ZMod 2) := matOfRowMasks 26 26 t11MMasks
def t11B : Matrix (Fin 26) (Fin 4) (ZMod 2) := matOfRowMasks 26 4 t11BMasks
def t11L : Matrix (Fin 4) (Fin 26) (ZMod 2) := matOfRowMasks 4 26 t11LMasks
def t11P : Matrix (Fin 26) (Fin 26) (ZMod 2) := matOfRowMasks 26 26 t11PMasks
def t11D0Vec : Fin 26 → ZMod 2 := bitVecZ2 26 t11D0Mask
def t11D0CoordsVec : Fin 4 → ZMod 2 := bitVecZ2 4 t11D0CoordsMask

/-- **Unconditional** kernel-verified `ZMod 2` Selmer matrix certificate for `t11`
(pure `decide`, zero `native_decide`). -/
def t11Cert : SelmerCert 26 26 4 :=
  SelmerCert.ofBitmasks t11MMasks t11BMasks t11LMasks t11PMasks
    (by decide) (by decide) (by decide)

theorem t11_M_mul_B : t11M * t11B = 0 := t11Cert.hMB
theorem t11_L_mul_B : t11L * t11B = 1 := t11Cert.hLB
theorem t11_BL_add_PM : t11B * t11L + t11P * t11M = 1 := t11Cert.hBLPM

theorem t11_B_mulVec_d0Coords : t11B.mulVec t11D0CoordsVec = t11D0Vec :=
  mulVec_eq_of_check 26 4 t11BMasks t11D0CoordsMask t11D0Mask (by decide)

theorem t11_M_mulVec_d0 : t11M.mulVec t11D0Vec = 0 := by
  rw [← t11_B_mulVec_d0Coords]
  exact t11Cert.M_mulVec_B t11D0CoordsVec

theorem t11_d0_ne_zero : t11D0Vec ≠ 0 :=
  bitVecZ2_ne_zero_of_check 26 t11D0Mask (by decide)

theorem t11_d0_mem_ker : t11D0Vec ∈ LinearMap.ker t11M.mulVecLin :=
  t11_M_mulVec_d0

theorem t11_ker_eq_range :
    LinearMap.ker t11M.mulVecLin = LinearMap.range t11B.mulVecLin :=
  t11Cert.ker_eq_range

/-- **Unconditional kernel-verified `F_2`-dimension**: `dim_{F_2} ker(t11M) = 4`.
(Pure `ZMod 2` matrix arithmetic; applying this to `Sel^2(J_11)` remains `GRH = 1`.) -/
theorem t11_finrank_ker_eq :
    Module.finrank (ZMod 2) (LinearMap.ker t11M.mulVecLin) = 4 :=
  t11Cert.finrank_ker_eq

section SelmerBoundt11
attribute [local instance] instZMod2Selmer2 instZMod2SUnitQuot2

/-- **Conditional composition theorem (`t11`, `t = 11`, Branch A, `GRH = 1`)**:
`selEquiv` (`Cl_S(K_11)[2] = 0`, `kerPsiDim = 0`), `sunitCoords`, and `hlocal` are
explicit hypotheses. Source: `drafts/t11_selmer_fast_v3.json`. bnfinit clgp=[1,[],[]] (GRH-CONDITIONAL; certify owed, drafts/pari_20261219_t11_certify.log incomplete). Caveat: isoUsed=0, kerDimUpper=4, omittedModelBadPrimes=[]. -/
theorem t11_dim_selmer2_le
    (S : Set (HeightOneSpectrum (𝓞 (Kt 11))))
    (selEquiv : (S.unit (Kt 11) ⧸ (powMonoidHom 2 : S.unit (Kt 11) →* S.unit (Kt 11)).range) ≃* (Kt 11)⟮S, 2⟯)
    (sunitCoords :
      Additive (S.unit (Kt 11) ⧸ (powMonoidHom 2 : S.unit (Kt 11) →* S.unit (Kt 11)).range) ≃ₗ[ZMod 2] (Fin 26 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 11)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2,
      t11M.mulVec (sunitCoords (Additive.ofMul (selEquiv.symm (Additive.toMul x)))) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 4 :=
  t11Cert.finrank_selmer2_le_of_selEquiv S selEquiv sunitCoords Sel2 hlocal

theorem t11_finrank_selmer2_le_of_coords
    (S : Set (HeightOneSpectrum (𝓞 (Kt 11))))
    (coords : Additive ((Kt 11)⟮S, 2⟯) ≃ₗ[ZMod 2] (Fin 26 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 11)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2, t11M.mulVec (coords x) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 4 :=
  t11Cert.finrank_selmer2_le_of_coords S coords Sel2 hlocal

end SelmerBoundt11


/-! #### `t12` (`t = 12`, Branch A, `39 × 39`, `r = 7`, `kerDimUpper = 7`, `isoUsed = 0`, `S_fin = [2, 3, 131, 1093, 1677323, 30156950740058633]`) -/
/-- Row masks of the `39 × 39` `ZMod 2` local Selmer matrix from `drafts/t12_selmer_fast_v3.json`.
Status: **GRH = 1** — bnfinit clgp=[1,[],[]] (GRH-CONDITIONAL; certify owed, drafts/pari_20261219_t12_certify.log incomplete).
Caveat: isoUsed=0, kerDimUpper=7, omittedModelBadPrimes=[].
`rowLabels = ['norm_sign', 'norm_2', 'norm_3', 'norm_131', 'norm_1093', 'norm_1677323', 'norm_30156950740058633', 'loc2_1', 'loc2_2', 'loc2_3', 'loc2_4', 'loc2_5', 'loc2_6', 'loc2_7', 'loc2_8', 'loc2_9', 'loc2_10', 'loc2_11', 'loc3_1', 'loc3_2', 'loc3_3', 'loc3_4', 'loc131_1', 'loc131_2', 'loc131_3', 'loc131_4', 'loc1093_1', 'loc1093_2', 'loc1093_3', 'loc1093_4', 'loc1093_5', 'loc1677323_1', 'loc1677323_2', 'loc30156950740058633_1', 'loc30156950740058633_2', 'loc30156950740058633_3', 'loc30156950740058633_4', 'loc30156950740058633_5', 'loc30156950740058633_6']`. -/
def t12MMasks : List ℕ :=
  [204280276683, 4096, 24576, 786432,
   226492416, 1610612736, 511101108224, 38676832256,
   452831322402, 107144905250, 24929996514, 421529235170,
   207574532386, 385772683264, 372325232224, 490499580450,
   286257152130, 94537351584, 106496, 8192,
   81920, 253952, 5242880, 2359296,
   4456448, 8126464, 16777216, 201326592,
   520093696, 92274688, 276824064, 3758096384,
   536870912, 38654705664, 373662154752, 502511173632,
   412316860416, 55834574848, 528280977408]

/-- Row masks of the `39 × 7` kernel basis matrix `B` from `drafts/t12_selmer_fast_v3.json`. -/
def t12BMasks : List ℕ :=
  [90, 8, 1, 2, 4, 24, 104, 8, 16, 16,
   32, 64, 0, 0, 0, 0, 0, 0, 0, 0,
   0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
   0, 0, 0, 0, 0, 0, 0, 0, 0]

/-- Row masks of the `7 × 39` left inverse matrix `L` from `drafts/t12_selmer_fast_v3.json`. -/
def t12LMasks : List ℕ :=
  [4, 8, 16, 2,
   34, 107, 41]

/-- Row masks of the `39 × 39` projection complement matrix `P` from `drafts/t12_selmer_fast_v3.json`. -/
def t12PMasks : List ℕ :=
  [0, 0, 0, 0,
   0, 0, 0, 4635707816,
   5180206624, 5087774344, 726361881, 5071477729,
   2, 524288, 524292, 1310724,
   1572868, 2883588, 46137352, 46137344,
   58720264, 37748744, 62914568, 201326608,
   67108864, 1342177296, 671088656, 536870928,
   1275068432, 4294967296, 4294967328, 2000957728,
   4743841856, 6262772800, 5662609024, 4807018688,
   1477197120, 193954624, 6132870336]

/-- Bitmask of distinguished kernel vector `d0` (`d0Coords = [0, 0, 0, 1, 0, 1, 0]`) for `t12`. -/
def t12D0Mask : ℕ := 1187
def t12D0CoordsMask : ℕ := 40

def t12M : Matrix (Fin 39) (Fin 39) (ZMod 2) := matOfRowMasks 39 39 t12MMasks
def t12B : Matrix (Fin 39) (Fin 7) (ZMod 2) := matOfRowMasks 39 7 t12BMasks
def t12L : Matrix (Fin 7) (Fin 39) (ZMod 2) := matOfRowMasks 7 39 t12LMasks
def t12P : Matrix (Fin 39) (Fin 39) (ZMod 2) := matOfRowMasks 39 39 t12PMasks
def t12D0Vec : Fin 39 → ZMod 2 := bitVecZ2 39 t12D0Mask
def t12D0CoordsVec : Fin 7 → ZMod 2 := bitVecZ2 7 t12D0CoordsMask

/-- **Unconditional** kernel-verified `ZMod 2` Selmer matrix certificate for `t12`
(pure `decide`, zero `native_decide`). -/
def t12Cert : SelmerCert 39 39 7 :=
  SelmerCert.ofBitmasks t12MMasks t12BMasks t12LMasks t12PMasks
    (by decide) (by decide) (by decide)

theorem t12_M_mul_B : t12M * t12B = 0 := t12Cert.hMB
theorem t12_L_mul_B : t12L * t12B = 1 := t12Cert.hLB
theorem t12_BL_add_PM : t12B * t12L + t12P * t12M = 1 := t12Cert.hBLPM

theorem t12_B_mulVec_d0Coords : t12B.mulVec t12D0CoordsVec = t12D0Vec :=
  mulVec_eq_of_check 39 7 t12BMasks t12D0CoordsMask t12D0Mask (by decide)

theorem t12_M_mulVec_d0 : t12M.mulVec t12D0Vec = 0 := by
  rw [← t12_B_mulVec_d0Coords]
  exact t12Cert.M_mulVec_B t12D0CoordsVec

theorem t12_d0_ne_zero : t12D0Vec ≠ 0 :=
  bitVecZ2_ne_zero_of_check 39 t12D0Mask (by decide)

theorem t12_d0_mem_ker : t12D0Vec ∈ LinearMap.ker t12M.mulVecLin :=
  t12_M_mulVec_d0

theorem t12_ker_eq_range :
    LinearMap.ker t12M.mulVecLin = LinearMap.range t12B.mulVecLin :=
  t12Cert.ker_eq_range

/-- **Unconditional kernel-verified `F_2`-dimension**: `dim_{F_2} ker(t12M) = 7`.
(Pure `ZMod 2` matrix arithmetic; applying this to `Sel^2(J_12)` remains `GRH = 1`.) -/
theorem t12_finrank_ker_eq :
    Module.finrank (ZMod 2) (LinearMap.ker t12M.mulVecLin) = 7 :=
  t12Cert.finrank_ker_eq

section SelmerBoundt12
attribute [local instance] instZMod2Selmer2 instZMod2SUnitQuot2

/-- **Conditional composition theorem (`t12`, `t = 12`, Branch A, `GRH = 1`)**:
`selEquiv` (`Cl_S(K_12)[2] = 0`, `kerPsiDim = 0`), `sunitCoords`, and `hlocal` are
explicit hypotheses. Source: `drafts/t12_selmer_fast_v3.json`. bnfinit clgp=[1,[],[]] (GRH-CONDITIONAL; certify owed, drafts/pari_20261219_t12_certify.log incomplete). Caveat: isoUsed=0, kerDimUpper=7, omittedModelBadPrimes=[]. -/
theorem t12_dim_selmer2_le
    (S : Set (HeightOneSpectrum (𝓞 (Kt 12))))
    (selEquiv : (S.unit (Kt 12) ⧸ (powMonoidHom 2 : S.unit (Kt 12) →* S.unit (Kt 12)).range) ≃* (Kt 12)⟮S, 2⟯)
    (sunitCoords :
      Additive (S.unit (Kt 12) ⧸ (powMonoidHom 2 : S.unit (Kt 12) →* S.unit (Kt 12)).range) ≃ₗ[ZMod 2] (Fin 39 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 12)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2,
      t12M.mulVec (sunitCoords (Additive.ofMul (selEquiv.symm (Additive.toMul x)))) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 7 :=
  t12Cert.finrank_selmer2_le_of_selEquiv S selEquiv sunitCoords Sel2 hlocal

theorem t12_finrank_selmer2_le_of_coords
    (S : Set (HeightOneSpectrum (𝓞 (Kt 12))))
    (coords : Additive ((Kt 12)⟮S, 2⟯) ≃ₗ[ZMod 2] (Fin 39 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 12)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2, t12M.mulVec (coords x) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 7 :=
  t12Cert.finrank_selmer2_le_of_coords S coords Sel2 hlocal

end SelmerBoundt12


/-! #### `t13` (`t = 13`, Branch B, `45 × 45`, `r = 2`, `kerDimUpper = 2`, `isoUsed = 0`, `S_fin = [2, 3, 538073, 1167482317, 3456875449, 140841385373621]`) -/
/-- Row masks of the `45 × 45` `ZMod 2` local Selmer matrix from `drafts/c13_selmer_export.json`.
Status: **GRH = 1** — bnfinit clgp=[1,[],[]] (GRH-CONDITIONAL; full & quotient bnfcertify EXIT:124 at 3600s).
Caveat: C_13 = t_13 Branch B; isoUsed=0, kerDimUpper=2; omittedModelBadPrimes=[269] (audit owed/deferred).
`rowLabels = ['norm_sign', 'norm_2', 'norm_3', 'norm_538073', 'norm_1167482317', 'norm_3456875449', 'norm_140841385373621', 'loc2_1', 'loc2_2', 'loc2_3', 'loc2_4', 'loc2_5', 'loc2_6', 'loc2_7', 'loc2_8', 'loc2_9', 'loc2_10', 'loc2_11', 'loc2_12', 'loc3_1', 'loc3_2', 'loc3_3', 'loc3_4', 'loc3_5', 'loc3_6', 'loc3_7', 'loc3_8', 'loc538073_1', 'loc538073_2', 'loc538073_3', 'loc538073_4', 'loc538073_5', 'loc1167482317_1', 'loc1167482317_2', 'loc1167482317_3', 'loc1167482317_4', 'loc1167482317_5', 'loc3456875449_1', 'loc3456875449_2', 'loc3456875449_3', 'loc140841385373621_1', 'loc140841385373621_2', 'loc140841385373621_3', 'loc140841385373621_4', 'loc140841385373621_5']`. -/
def t13MMasks : List ℕ :=
  [6712581470047, 8192, 8372224, 528482304,
   12348030976, 309237645312, 8246337208320, 22204301934592,
   4461871957842, 9718498987914, 31854898807328, 30921107903704,
   15654920589242, 16778905853114, 14462540847728, 12003732717826,
   8292270150298, 3999529895400, 15303099581512, 491520,
   1671168, 6881280, 5570560, 2785280,
   5996544, 1261568, 5488640, 394264576,
   427819008, 109051904, 201326592, 276824064,
   7516192768, 9126805504, 2684354560, 25769803776,
   32212254720, 206158430208, 412316860416, 34359738368,
   21990232555520, 25838523252736, 20890720927744, 10445360463872,
   19791209299968]

/-- Row masks of the `45 × 2` kernel basis matrix `B` from `drafts/c13_selmer_export.json`. -/
def t13BMasks : List ℕ :=
  [1, 0, 1, 0, 0, 0, 2, 0, 0, 0,
   2, 2, 0, 0, 0, 0, 0, 0, 0, 0,
   0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
   0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
   0, 0, 0, 0, 0]

/-- Row masks of the `2 × 45` left inverse matrix `L` from `drafts/c13_selmer_export.json`. -/
def t13LMasks : List ℕ :=
  [1, 64]

/-- Row masks of the `45 × 45` projection complement matrix `P` from `drafts/c13_selmer_export.json`. -/
def t13PMasks : List ℕ :=
  [0, 4707952710120, 26906030202359, 13458813645728,
   18454559643720, 4441553553920, 0, 5454193623000,
   9762140534188, 26430552985272, 5176590112620, 5183337247736,
   5327273839420, 2, 12582916, 87556100,
   76021764, 36175876, 59768836, 96468996,
   73400324, 38797316, 54001668, 805306376,
   2550136840, 1476395008, 1207959560, 134217736,
   2952790024, 133143986192, 107374182400, 115964117008,
   12884901904, 124554051600, 90194313232, 549755813888,
   962072674336, 824633720864, 549755813920, 4539915174080,
   21990232555520, 18105056289856, 371002631360, 26530147729600,
   512870245440]

/-- Bitmask of distinguished kernel vector `d0` (`d0Coords = [1, 1]`) for `t13`. -/
def t13D0Mask : ℕ := 3141
def t13D0CoordsMask : ℕ := 3

def t13M : Matrix (Fin 45) (Fin 45) (ZMod 2) := matOfRowMasks 45 45 t13MMasks
def t13B : Matrix (Fin 45) (Fin 2) (ZMod 2) := matOfRowMasks 45 2 t13BMasks
def t13L : Matrix (Fin 2) (Fin 45) (ZMod 2) := matOfRowMasks 2 45 t13LMasks
def t13P : Matrix (Fin 45) (Fin 45) (ZMod 2) := matOfRowMasks 45 45 t13PMasks
def t13D0Vec : Fin 45 → ZMod 2 := bitVecZ2 45 t13D0Mask
def t13D0CoordsVec : Fin 2 → ZMod 2 := bitVecZ2 2 t13D0CoordsMask

/-- **Unconditional** kernel-verified `ZMod 2` Selmer matrix certificate for `t13`
(pure `decide`, zero `native_decide`). -/
def t13Cert : SelmerCert 45 45 2 :=
  SelmerCert.ofBitmasks t13MMasks t13BMasks t13LMasks t13PMasks
    (by decide) (by decide) (by decide)

theorem t13_M_mul_B : t13M * t13B = 0 := t13Cert.hMB
theorem t13_L_mul_B : t13L * t13B = 1 := t13Cert.hLB
theorem t13_BL_add_PM : t13B * t13L + t13P * t13M = 1 := t13Cert.hBLPM

theorem t13_B_mulVec_d0Coords : t13B.mulVec t13D0CoordsVec = t13D0Vec :=
  mulVec_eq_of_check 45 2 t13BMasks t13D0CoordsMask t13D0Mask (by decide)

theorem t13_M_mulVec_d0 : t13M.mulVec t13D0Vec = 0 := by
  rw [← t13_B_mulVec_d0Coords]
  exact t13Cert.M_mulVec_B t13D0CoordsVec

theorem t13_d0_ne_zero : t13D0Vec ≠ 0 :=
  bitVecZ2_ne_zero_of_check 45 t13D0Mask (by decide)

theorem t13_d0_mem_ker : t13D0Vec ∈ LinearMap.ker t13M.mulVecLin :=
  t13_M_mulVec_d0

theorem t13_ker_eq_range :
    LinearMap.ker t13M.mulVecLin = LinearMap.range t13B.mulVecLin :=
  t13Cert.ker_eq_range

/-- **Unconditional kernel-verified `F_2`-dimension**: `dim_{F_2} ker(t13M) = 2`.
(Pure `ZMod 2` matrix arithmetic; applying this to `Sel^2(J_13)` remains `GRH = 1`.) -/
theorem t13_finrank_ker_eq :
    Module.finrank (ZMod 2) (LinearMap.ker t13M.mulVecLin) = 2 :=
  t13Cert.finrank_ker_eq

section SelmerBoundt13
attribute [local instance] instZMod2Selmer2 instZMod2SUnitQuot2

/-- **Conditional composition theorem (`t13`, `t = 13`, Branch B, `GRH = 1`)**:
`selEquiv` (`Cl_S(K_13)[2] = 0`, `kerPsiDim = 0`), `sunitCoords`, and `hlocal` are
explicit hypotheses. Source: `drafts/c13_selmer_export.json`. bnfinit clgp=[1,[],[]] (GRH-CONDITIONAL; full & quotient bnfcertify EXIT:124 at 3600s). Caveat: C_13 = t_13 Branch B; isoUsed=0, kerDimUpper=2; omittedModelBadPrimes=[269] (audit owed/deferred). -/
theorem t13_dim_selmer2_le
    (S : Set (HeightOneSpectrum (𝓞 (Kt 13))))
    (selEquiv : (S.unit (Kt 13) ⧸ (powMonoidHom 2 : S.unit (Kt 13) →* S.unit (Kt 13)).range) ≃* (Kt 13)⟮S, 2⟯)
    (sunitCoords :
      Additive (S.unit (Kt 13) ⧸ (powMonoidHom 2 : S.unit (Kt 13) →* S.unit (Kt 13)).range) ≃ₗ[ZMod 2] (Fin 45 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 13)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2,
      t13M.mulVec (sunitCoords (Additive.ofMul (selEquiv.symm (Additive.toMul x)))) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 2 :=
  t13Cert.finrank_selmer2_le_of_selEquiv S selEquiv sunitCoords Sel2 hlocal

theorem t13_finrank_selmer2_le_of_coords
    (S : Set (HeightOneSpectrum (𝓞 (Kt 13))))
    (coords : Additive ((Kt 13)⟮S, 2⟯) ≃ₗ[ZMod 2] (Fin 45 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 13)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2, t13M.mulVec (coords x) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 2 :=
  t13Cert.finrank_selmer2_le_of_coords S coords Sel2 hlocal

end SelmerBoundt13


/-! #### `t14` (`t = 14`, Branch A, `47 × 47`, `r = 6`, `kerDimUpper = 6`, `isoUsed = 0`, `S_fin = [2, 3, 487, 48779677, 172948729, 125247914016097, 1659235422904441]`) -/
/-- Row masks of the `47 × 47` `ZMod 2` local Selmer matrix from `drafts/t14_selmer_fast_v3.json`.
Status: **GRH = 1** — bnfinit clgp=[1,[],[]] (GRH-CONDITIONAL; certify owed).
Caveat: isoUsed=0, kerDimUpper=6, omittedModelBadPrimes=[].
`rowLabels = ['norm_sign', 'norm_2', 'norm_3', 'norm_487', 'norm_48779677', 'norm_172948729', 'norm_125247914016097', 'norm_1659235422904441', 'loc2_1', 'loc2_2', 'loc2_3', 'loc2_4', 'loc2_5', 'loc2_6', 'loc2_7', 'loc2_8', 'loc2_9', 'loc2_10', 'loc2_11', 'loc2_12', 'loc2_13', 'loc3_1', 'loc3_2', 'loc3_3', 'loc3_4', 'loc3_5', 'loc487_1', 'loc487_2', 'loc487_3', 'loc48779677_1', 'loc48779677_2', 'loc48779677_3', 'loc48779677_4', 'loc172948729_1', 'loc172948729_2', 'loc172948729_3', 'loc172948729_4', 'loc172948729_5', 'loc125247914016097_1', 'loc125247914016097_2', 'loc1659235422904441_1', 'loc1659235422904441_2', 'loc1659235422904441_3', 'loc1659235422904441_4', 'loc1659235422904441_5', 'loc1659235422904441_6', 'loc1659235422904441_7']`. -/
def t14MMasks : List ℕ :=
  [82302486349657, 16384, 32768, 6291456,
   503316480, 41875931136, 343597383680, 100605313941504,
   128046493335552, 39908390480292, 104723537594820, 14499134311680,
   139811423921444, 66472059742244, 29575268673572, 137874475328224,
   24736877774020, 13817692172996, 124520928132068, 91100945583360,
   136264106906276, 1277952, 884736, 98304,
   1310720, 983040, 29360128, 23068672,
   14680064, 603979776, 335544320, 436207616,
   402653184, 21474836480, 64424509440, 1073741824,
   62277025792, 33285996544, 481036337152, 412316860416,
   127543348822016, 38482906972160, 97306779058176, 63771674411008,
   75866302316544, 47828755808256, 122595546497024]

/-- Row masks of the `47 × 6` kernel basis matrix `B` from `drafts/t14_selmer_fast_v3.json`. -/
def t14BMasks : List ℕ :=
  [38, 1, 24, 2, 4, 8, 40, 56, 56, 56,
   8, 48, 16, 32, 0, 0, 0, 0, 0, 0,
   0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
   0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
   0, 0, 0, 0, 0, 0, 0]

/-- Row masks of the `6 × 47` left inverse matrix `L` from `drafts/t14_selmer_fast_v3.json`. -/
def t14LMasks : List ℕ :=
  [2, 8, 16, 32,
   36, 25]

/-- Row masks of the `47 × 47` projection complement matrix `P` from `drafts/t14_selmer_fast_v3.json`. -/
def t14PMasks : List ℕ :=
  [0, 0, 0, 0,
   0, 0, 2455166251305, 2448964033933,
   491658144221, 2280924522885, 2206618879496, 3270377442997,
   3052887269684, 2688773039521, 2, 4,
   8388612, 37748740, 65011716, 52428804,
   48234500, 469762056, 469762048, 268435464,
   134217736, 6442450944, 2147483664, 7516192784,
   3221225488, 2684354576, 34359738368, 206158430240,
   154618822688, 111669149728, 163208757280, 120259084320,
   824633720832, 274877907008, 824633720896, 2532152838016,
   1068307738368, 823370922624, 404197214336, 350712630912,
   2842999937152, 2504110724480, 887995565184]

/-- Bitmask of distinguished kernel vector `d0` (`d0Coords = [0, 1, 1, 0, 0, 0]`) for `t14`. -/
def t14D0Mask : ℕ := 24
def t14D0CoordsMask : ℕ := 6

def t14M : Matrix (Fin 47) (Fin 47) (ZMod 2) := matOfRowMasks 47 47 t14MMasks
def t14B : Matrix (Fin 47) (Fin 6) (ZMod 2) := matOfRowMasks 47 6 t14BMasks
def t14L : Matrix (Fin 6) (Fin 47) (ZMod 2) := matOfRowMasks 6 47 t14LMasks
def t14P : Matrix (Fin 47) (Fin 47) (ZMod 2) := matOfRowMasks 47 47 t14PMasks
def t14D0Vec : Fin 47 → ZMod 2 := bitVecZ2 47 t14D0Mask
def t14D0CoordsVec : Fin 6 → ZMod 2 := bitVecZ2 6 t14D0CoordsMask

/-- **Unconditional** kernel-verified `ZMod 2` Selmer matrix certificate for `t14`
(pure `decide`, zero `native_decide`). -/
def t14Cert : SelmerCert 47 47 6 :=
  SelmerCert.ofBitmasks t14MMasks t14BMasks t14LMasks t14PMasks
    (by decide) (by decide) (by decide)

theorem t14_M_mul_B : t14M * t14B = 0 := t14Cert.hMB
theorem t14_L_mul_B : t14L * t14B = 1 := t14Cert.hLB
theorem t14_BL_add_PM : t14B * t14L + t14P * t14M = 1 := t14Cert.hBLPM

theorem t14_B_mulVec_d0Coords : t14B.mulVec t14D0CoordsVec = t14D0Vec :=
  mulVec_eq_of_check 47 6 t14BMasks t14D0CoordsMask t14D0Mask (by decide)

theorem t14_M_mulVec_d0 : t14M.mulVec t14D0Vec = 0 := by
  rw [← t14_B_mulVec_d0Coords]
  exact t14Cert.M_mulVec_B t14D0CoordsVec

theorem t14_d0_ne_zero : t14D0Vec ≠ 0 :=
  bitVecZ2_ne_zero_of_check 47 t14D0Mask (by decide)

theorem t14_d0_mem_ker : t14D0Vec ∈ LinearMap.ker t14M.mulVecLin :=
  t14_M_mulVec_d0

theorem t14_ker_eq_range :
    LinearMap.ker t14M.mulVecLin = LinearMap.range t14B.mulVecLin :=
  t14Cert.ker_eq_range

/-- **Unconditional kernel-verified `F_2`-dimension**: `dim_{F_2} ker(t14M) = 6`.
(Pure `ZMod 2` matrix arithmetic; applying this to `Sel^2(J_14)` remains `GRH = 1`.) -/
theorem t14_finrank_ker_eq :
    Module.finrank (ZMod 2) (LinearMap.ker t14M.mulVecLin) = 6 :=
  t14Cert.finrank_ker_eq

section SelmerBoundt14
attribute [local instance] instZMod2Selmer2 instZMod2SUnitQuot2

/-- **Conditional composition theorem (`t14`, `t = 14`, Branch A, `GRH = 1`)**:
`selEquiv` (`Cl_S(K_14)[2] = 0`, `kerPsiDim = 0`), `sunitCoords`, and `hlocal` are
explicit hypotheses. Source: `drafts/t14_selmer_fast_v3.json`. bnfinit clgp=[1,[],[]] (GRH-CONDITIONAL; certify owed). Caveat: isoUsed=0, kerDimUpper=6, omittedModelBadPrimes=[]. -/
theorem t14_dim_selmer2_le
    (S : Set (HeightOneSpectrum (𝓞 (Kt 14))))
    (selEquiv : (S.unit (Kt 14) ⧸ (powMonoidHom 2 : S.unit (Kt 14) →* S.unit (Kt 14)).range) ≃* (Kt 14)⟮S, 2⟯)
    (sunitCoords :
      Additive (S.unit (Kt 14) ⧸ (powMonoidHom 2 : S.unit (Kt 14) →* S.unit (Kt 14)).range) ≃ₗ[ZMod 2] (Fin 47 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 14)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2,
      t14M.mulVec (sunitCoords (Additive.ofMul (selEquiv.symm (Additive.toMul x)))) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 6 :=
  t14Cert.finrank_selmer2_le_of_selEquiv S selEquiv sunitCoords Sel2 hlocal

theorem t14_finrank_selmer2_le_of_coords
    (S : Set (HeightOneSpectrum (𝓞 (Kt 14))))
    (coords : Additive ((Kt 14)⟮S, 2⟯) ≃ₗ[ZMod 2] (Fin 47 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 14)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2, t14M.mulVec (coords x) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 6 :=
  t14Cert.finrank_selmer2_le_of_coords S coords Sel2 hlocal

end SelmerBoundt14


/-! #### `t15` (`t = 15`, Branch A, `38 × 38`, `r = 5`, `kerDimUpper = 5`, `isoUsed = 0`, `S_fin = [2, 3, 3559559, 338336653, 43188611737, 3606249139079]`) -/
/-- Row masks of the `38 × 38` `ZMod 2` local Selmer matrix from `drafts/t15_selmer_fast_v3.json`.
Status: **GRH = 1** — bnfinit clgp=[1,[],[]] (GRH-CONDITIONAL; certify owed).
Caveat: isoUsed=0, kerDimUpper=5, omittedModelBadPrimes=[].
`rowLabels = ['norm_sign', 'norm_2', 'norm_3', 'norm_3559559', 'norm_338336653', 'norm_43188611737', 'norm_3606249139079', 'loc2_1', 'loc2_2', 'loc2_3', 'loc2_4', 'loc2_5', 'loc2_6', 'loc2_7', 'loc2_8', 'loc2_9', 'loc2_10', 'loc2_11', 'loc2_12', 'loc2_13', 'loc2_14', 'loc3_1', 'loc3_2', 'loc3_3', 'loc3559559_1', 'loc3559559_2', 'loc3559559_3', 'loc338336653_1', 'loc338336653_2', 'loc338336653_3', 'loc338336653_4', 'loc43188611737_1', 'loc43188611737_2', 'loc43188611737_3', 'loc43188611737_4', 'loc3606249139079_1', 'loc3606249139079_2', 'loc3606249139079_3']`. -/
def t15MMasks : List ℕ :=
  [171977473561, 32768, 196608, 15728640,
   385875968, 9126805504, 85899345920, 202491625472,
   73725455234, 257715885602, 70971848258, 256231175746,
   30661419584, 30931943424, 243397628576, 130653648386,
   80532735264, 118484912000, 267286310944, 208768365440,
   114336795264, 65536, 393216, 851968,
   7340032, 11534336, 1048576, 83886080,
   184549376, 285212672, 486539264, 13421772800,
   9663676416, 16106127360, 6979321856, 188978561024,
   206158430208, 223338299392]

/-- Row masks of the `38 × 5` kernel basis matrix `B` from `drafts/t15_selmer_fast_v3.json`. -/
def t15BMasks : List ℕ :=
  [6, 24, 1, 2, 4, 8, 0, 16, 16, 8,
   24, 24, 16, 8, 16, 0, 0, 0, 0, 0,
   0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
   0, 0, 0, 0, 0, 0, 0, 0]

/-- Row masks of the `5 × 38` left inverse matrix `L` from `drafts/t15_selmer_fast_v3.json`. -/
def t15LMasks : List ℕ :=
  [4, 8, 9, 32,
   34]

/-- Row masks of the `38 × 38` projection complement matrix `P` from `drafts/t15_selmer_fast_v3.json`. -/
def t15PMasks : List ℕ :=
  [0, 0, 0, 0,
   10340989171, 0, 14331043824, 12919394008,
   5521231272, 13021230768, 13221916096, 9985369064,
   856282760, 689068376, 673165096, 2,
   2097152, 2097156, 6291460, 12582916,
   67108864, 117440520, 33554440, 16777224,
   1342177296, 2013265920, 1476395024, 939524112,
   1879048208, 13525052928, 9230085664, 14159981728,
   1275079840, 13525052960, 369101952, 9077855680,
   369102016, 9902044480]

/-- Bitmask of distinguished kernel vector `d0` (`d0Coords = [0, 1, 1, 1, 1]`) for `t15`. -/
def t15D0Mask : ℕ := 29624
def t15D0CoordsMask : ℕ := 30

def t15M : Matrix (Fin 38) (Fin 38) (ZMod 2) := matOfRowMasks 38 38 t15MMasks
def t15B : Matrix (Fin 38) (Fin 5) (ZMod 2) := matOfRowMasks 38 5 t15BMasks
def t15L : Matrix (Fin 5) (Fin 38) (ZMod 2) := matOfRowMasks 5 38 t15LMasks
def t15P : Matrix (Fin 38) (Fin 38) (ZMod 2) := matOfRowMasks 38 38 t15PMasks
def t15D0Vec : Fin 38 → ZMod 2 := bitVecZ2 38 t15D0Mask
def t15D0CoordsVec : Fin 5 → ZMod 2 := bitVecZ2 5 t15D0CoordsMask

/-- **Unconditional** kernel-verified `ZMod 2` Selmer matrix certificate for `t15`
(pure `decide`, zero `native_decide`). -/
def t15Cert : SelmerCert 38 38 5 :=
  SelmerCert.ofBitmasks t15MMasks t15BMasks t15LMasks t15PMasks
    (by decide) (by decide) (by decide)

theorem t15_M_mul_B : t15M * t15B = 0 := t15Cert.hMB
theorem t15_L_mul_B : t15L * t15B = 1 := t15Cert.hLB
theorem t15_BL_add_PM : t15B * t15L + t15P * t15M = 1 := t15Cert.hBLPM

theorem t15_B_mulVec_d0Coords : t15B.mulVec t15D0CoordsVec = t15D0Vec :=
  mulVec_eq_of_check 38 5 t15BMasks t15D0CoordsMask t15D0Mask (by decide)

theorem t15_M_mulVec_d0 : t15M.mulVec t15D0Vec = 0 := by
  rw [← t15_B_mulVec_d0Coords]
  exact t15Cert.M_mulVec_B t15D0CoordsVec

theorem t15_d0_ne_zero : t15D0Vec ≠ 0 :=
  bitVecZ2_ne_zero_of_check 38 t15D0Mask (by decide)

theorem t15_d0_mem_ker : t15D0Vec ∈ LinearMap.ker t15M.mulVecLin :=
  t15_M_mulVec_d0

theorem t15_ker_eq_range :
    LinearMap.ker t15M.mulVecLin = LinearMap.range t15B.mulVecLin :=
  t15Cert.ker_eq_range

/-- **Unconditional kernel-verified `F_2`-dimension**: `dim_{F_2} ker(t15M) = 5`.
(Pure `ZMod 2` matrix arithmetic; applying this to `Sel^2(J_15)` remains `GRH = 1`.) -/
theorem t15_finrank_ker_eq :
    Module.finrank (ZMod 2) (LinearMap.ker t15M.mulVecLin) = 5 :=
  t15Cert.finrank_ker_eq

section SelmerBoundt15
attribute [local instance] instZMod2Selmer2 instZMod2SUnitQuot2

/-- **Conditional composition theorem (`t15`, `t = 15`, Branch A, `GRH = 1`)**:
`selEquiv` (`Cl_S(K_15)[2] = 0`, `kerPsiDim = 0`), `sunitCoords`, and `hlocal` are
explicit hypotheses. Source: `drafts/t15_selmer_fast_v3.json`. bnfinit clgp=[1,[],[]] (GRH-CONDITIONAL; certify owed). Caveat: isoUsed=0, kerDimUpper=5, omittedModelBadPrimes=[]. -/
theorem t15_dim_selmer2_le
    (S : Set (HeightOneSpectrum (𝓞 (Kt 15))))
    (selEquiv : (S.unit (Kt 15) ⧸ (powMonoidHom 2 : S.unit (Kt 15) →* S.unit (Kt 15)).range) ≃* (Kt 15)⟮S, 2⟯)
    (sunitCoords :
      Additive (S.unit (Kt 15) ⧸ (powMonoidHom 2 : S.unit (Kt 15) →* S.unit (Kt 15)).range) ≃ₗ[ZMod 2] (Fin 38 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 15)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2,
      t15M.mulVec (sunitCoords (Additive.ofMul (selEquiv.symm (Additive.toMul x)))) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 5 :=
  t15Cert.finrank_selmer2_le_of_selEquiv S selEquiv sunitCoords Sel2 hlocal

theorem t15_finrank_selmer2_le_of_coords
    (S : Set (HeightOneSpectrum (𝓞 (Kt 15))))
    (coords : Additive ((Kt 15)⟮S, 2⟯) ≃ₗ[ZMod 2] (Fin 38 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 15)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2, t15M.mulVec (coords x) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 5 :=
  t15Cert.finrank_selmer2_le_of_coords S coords Sel2 hlocal

end SelmerBoundt15


/-! #### `t16` (`t = 16`, Branch A, `56 × 56`, `r = 2`, `kerDimUpper = 2`, `isoUsed = 0`, `S_fin = [2, 3, 7, 101, 107, 8651143, 3093114177462977494686107993820441047204845537]`) -/
/-- Row masks of the `56 × 56` `ZMod 2` local Selmer matrix from `drafts/t16_selmer_routeb_export.json`.
Status: **GRH = 1** — bnfinit clgp=[1,[],[]] (GRH-CONDITIONAL; certify owed; route-B v4 export used by wall2_t16_coleman_cert.lean).
Caveat: isoUsed=0, kerDimUpper=2, omittedModelBadPrimes=[] (strictly tighter than t16_selmer_fast_v3.json).
`rowLabels = ['norm_sign', 'norm_2', 'norm_3', 'norm_7', 'norm_101', 'norm_107', 'norm_8651143', 'norm_3093114177462977494686107993820441047204845537', 'loc2_1', 'loc2_2', 'loc2_3', 'loc2_4', 'loc2_5', 'loc2_6', 'loc2_7', 'loc2_8', 'loc2_9', 'loc2_10', 'loc2_11', 'loc2_12', 'loc2_13', 'loc2_14', 'loc2_15', 'loc3_1', 'loc3_2', 'loc3_3', 'loc3_4', 'loc3_5', 'loc3_6', 'loc3_7', 'loc7_1', 'loc7_2', 'loc7_3', 'loc7_4', 'loc7_5', 'loc7_6', 'loc101_1', 'loc101_2', 'loc101_3', 'loc101_4', 'loc101_5', 'loc107_1', 'loc107_2', 'loc8651143_1', 'loc8651143_2', 'loc8651143_3', 'loc8651143_4', 'loc3093114177462977494686107993820441047204845537_1', 'loc3093114177462977494686107993820441047204845537_2', 'loc3093114177462977494686107993820441047204845537_3', 'loc3093114177462977494686107993820441047204845537_4', 'loc3093114177462977494686107993820441047204845537_5', 'loc3093114177462977494686107993820441047204845537_6', 'loc3093114177462977494686107993820441047204845537_7', 'loc3093114177462977494686107993820441047204845537_8', 'loc3093114177462977494686107993820441047204845537_9']`. -/
def t16MMasks : List ℕ :=
  [27017167845748107, 65536, 131072, 1308622848,
   64424509440, 1374389534720, 59373627899904, 17944029765304320,
   40578050503737344, 53653307553481174, 40036010997084502, 63691787448097290,
   43769752367175216, 65356869739499178, 43715650583033184, 1240756618591790,
   48665529862373700, 9765634337691056, 51683715584387384, 43217088323538696,
   5733706113254184, 3532294075750264, 10361113636024204, 32768000,
   20447232, 1966080, 7864320, 8257536,
   14942208, 29884416, 2617245696, 3892314112,
   3825205248, 436207616, 1006632960, 3858759680,
   21474836480, 133143986176, 103079215104, 266287972352,
   51539607552, 1649267441664, 274877906944, 43980465111040,
   15393162788864, 39582418599936, 68169720922112, 40532396646334464,
   15762598695796736, 10766417859182592, 22869841857740800, 47147058599034880,
   34762159623766016, 32299253577547776, 23221685578629120, 2111062325329920]

/-- Row masks of the `56 × 2` kernel basis matrix `B` from `drafts/t16_selmer_routeb_export.json`. -/
def t16BMasks : List ℕ :=
  [0, 1, 2, 0, 1, 2, 1, 2, 1, 1,
   0, 0, 0, 2, 0, 2, 0, 0, 0, 0,
   0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
   0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
   0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
   0, 0, 0, 0, 0, 0]

/-- Row masks of the `2 × 56` left inverse matrix `L` from `drafts/t16_selmer_routeb_export.json`. -/
def t16LMasks : List ℕ :=
  [2, 4]

/-- Row masks of the `56 × 56` projection complement matrix `P` from `drafts/t16_selmer_routeb_export.json`. -/
def t16PMasks : List ℕ :=
  [10482356779588753, 0, 0, 1711549192451924,
   29412672642776336, 364658746437048, 1993155822481928, 24506465746989200,
   25661637495510500, 8858864544404268, 22295373876231592, 33861801340608480,
   11289779127458400, 14418181507350440, 8581578665874312, 26290575019701464,
   2, 4, 201326596, 855638020,
   1023410180, 578813956, 679477252, 369098756,
   763363332, 38654705664, 59055800328, 52613349384,
   31138512904, 11811160072, 36507222024, 27917287432,
   1580547964944, 481036337152, 1511828488208, 412316860432,
   137438953488, 1992864825360, 4398046511104, 6597069766688,
   4398046511136, 61572651155456, 114349209288768, 70368744177728,
   26388279066688, 79164837199936, 14191557394131328, 29661753651062912,
   15773663613682048, 10977524091715712, 19421773393035392, 16432429745661952,
   29565937472504192, 23198756648872320, 29109731159796096, 29554872554619008]

/-- Bitmask of distinguished kernel vector `d0` (`d0Coords = [1, 0]`) for `t16`. -/
def t16D0Mask : ℕ := 850
def t16D0CoordsMask : ℕ := 1

def t16M : Matrix (Fin 56) (Fin 56) (ZMod 2) := matOfRowMasks 56 56 t16MMasks
def t16B : Matrix (Fin 56) (Fin 2) (ZMod 2) := matOfRowMasks 56 2 t16BMasks
def t16L : Matrix (Fin 2) (Fin 56) (ZMod 2) := matOfRowMasks 2 56 t16LMasks
def t16P : Matrix (Fin 56) (Fin 56) (ZMod 2) := matOfRowMasks 56 56 t16PMasks
def t16D0Vec : Fin 56 → ZMod 2 := bitVecZ2 56 t16D0Mask
def t16D0CoordsVec : Fin 2 → ZMod 2 := bitVecZ2 2 t16D0CoordsMask

/-- **Unconditional** kernel-verified `ZMod 2` Selmer matrix certificate for `t16`
(pure `decide`, zero `native_decide`). -/
def t16Cert : SelmerCert 56 56 2 :=
  SelmerCert.ofBitmasks t16MMasks t16BMasks t16LMasks t16PMasks
    (by decide) (by decide) (by decide)

theorem t16_M_mul_B : t16M * t16B = 0 := t16Cert.hMB
theorem t16_L_mul_B : t16L * t16B = 1 := t16Cert.hLB
theorem t16_BL_add_PM : t16B * t16L + t16P * t16M = 1 := t16Cert.hBLPM

theorem t16_B_mulVec_d0Coords : t16B.mulVec t16D0CoordsVec = t16D0Vec :=
  mulVec_eq_of_check 56 2 t16BMasks t16D0CoordsMask t16D0Mask (by decide)

theorem t16_M_mulVec_d0 : t16M.mulVec t16D0Vec = 0 := by
  rw [← t16_B_mulVec_d0Coords]
  exact t16Cert.M_mulVec_B t16D0CoordsVec

theorem t16_d0_ne_zero : t16D0Vec ≠ 0 :=
  bitVecZ2_ne_zero_of_check 56 t16D0Mask (by decide)

theorem t16_d0_mem_ker : t16D0Vec ∈ LinearMap.ker t16M.mulVecLin :=
  t16_M_mulVec_d0

theorem t16_ker_eq_range :
    LinearMap.ker t16M.mulVecLin = LinearMap.range t16B.mulVecLin :=
  t16Cert.ker_eq_range

/-- **Unconditional kernel-verified `F_2`-dimension**: `dim_{F_2} ker(t16M) = 2`.
(Pure `ZMod 2` matrix arithmetic; applying this to `Sel^2(J_16)` remains `GRH = 1`.) -/
theorem t16_finrank_ker_eq :
    Module.finrank (ZMod 2) (LinearMap.ker t16M.mulVecLin) = 2 :=
  t16Cert.finrank_ker_eq

section SelmerBoundt16
attribute [local instance] instZMod2Selmer2 instZMod2SUnitQuot2

/-- **Conditional composition theorem (`t16`, `t = 16`, Branch A, `GRH = 1`)**:
`selEquiv` (`Cl_S(K_16)[2] = 0`, `kerPsiDim = 0`), `sunitCoords`, and `hlocal` are
explicit hypotheses. Source: `drafts/t16_selmer_routeb_export.json`. bnfinit clgp=[1,[],[]] (GRH-CONDITIONAL; certify owed; route-B v4 export used by wall2_t16_coleman_cert.lean). Caveat: isoUsed=0, kerDimUpper=2, omittedModelBadPrimes=[] (strictly tighter than t16_selmer_fast_v3.json). -/
theorem t16_dim_selmer2_le
    (S : Set (HeightOneSpectrum (𝓞 (Kt 16))))
    (selEquiv : (S.unit (Kt 16) ⧸ (powMonoidHom 2 : S.unit (Kt 16) →* S.unit (Kt 16)).range) ≃* (Kt 16)⟮S, 2⟯)
    (sunitCoords :
      Additive (S.unit (Kt 16) ⧸ (powMonoidHom 2 : S.unit (Kt 16) →* S.unit (Kt 16)).range) ≃ₗ[ZMod 2] (Fin 56 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 16)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2,
      t16M.mulVec (sunitCoords (Additive.ofMul (selEquiv.symm (Additive.toMul x)))) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 2 :=
  t16Cert.finrank_selmer2_le_of_selEquiv S selEquiv sunitCoords Sel2 hlocal

theorem t16_finrank_selmer2_le_of_coords
    (S : Set (HeightOneSpectrum (𝓞 (Kt 16))))
    (coords : Additive ((Kt 16)⟮S, 2⟯) ≃ₗ[ZMod 2] (Fin 56 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 16)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2, t16M.mulVec (coords x) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 2 :=
  t16Cert.finrank_selmer2_le_of_coords S coords Sel2 hlocal

end SelmerBoundt16


/-! #### `t16V3` (`t = 16`, Branch A, `56 × 56`, `r = 3`, `kerDimUpper = 5`, `isoUsed = 2`, `S_fin = [2, 3, 7, 101, 107, 8651143, 3093114177462977494686107993820441047204845537]`) -/
/-- Row masks of the `56 × 56` `ZMod 2` local Selmer matrix from `drafts/t16_selmer_fast_v3.json`.
Status: **GRH = 1** — bnfinit clgp=[1,[],[]] (GRH-CONDITIONAL; certify owed; pinned fast_v3 export).
Caveat: isoUsed=2 so kerDimUpper=5 (not bare kerDim=3); superseded by t16_selmer_routeb_export.json.
`rowLabels = ['norm_sign', 'norm_2', 'norm_3', 'norm_7', 'norm_101', 'norm_107', 'norm_8651143', 'norm_3093114177462977494686107993820441047204845537', 'loc2_1', 'loc2_2', 'loc2_3', 'loc2_4', 'loc2_5', 'loc2_6', 'loc2_7', 'loc2_8', 'loc2_9', 'loc2_10', 'loc2_11', 'loc2_12', 'loc2_13', 'loc2_14', 'loc2_15', 'loc3_1', 'loc3_2', 'loc3_3', 'loc3_4', 'loc3_5', 'loc3_6', 'loc3_7', 'loc7_1', 'loc7_2', 'loc7_3', 'loc7_4', 'loc7_5', 'loc7_6', 'loc101_1', 'loc101_2', 'loc101_3', 'loc101_4', 'loc101_5', 'loc107_1', 'loc107_2', 'loc8651143_1', 'loc8651143_2', 'loc8651143_3', 'loc8651143_4', 'loc3093114177462977494686107993820441047204845537_1', 'loc3093114177462977494686107993820441047204845537_2', 'loc3093114177462977494686107993820441047204845537_3', 'loc3093114177462977494686107993820441047204845537_4', 'loc3093114177462977494686107993820441047204845537_5', 'loc3093114177462977494686107993820441047204845537_6', 'loc3093114177462977494686107993820441047204845537_7', 'loc3093114177462977494686107993820441047204845537_8', 'loc3093114177462977494686107993820441047204845537_9']`. -/
def t16V3MMasks : List ℕ :=
  [7955229834004921, 65536, 131072, 1308622848,
   64424509440, 1374389534720, 59373627899904, 17944029765304320,
   40578050503737344, 53653307553517942, 40036010997118774, 63691787448099978,
   43769752367144592, 65356869739534538, 43715650583062816, 1240756618558094,
   48665529862378788, 9765634337693008, 51683715584412440, 43217088323580296,
   5733706113232776, 3516193167376384, 36198219954257920, 32768000,
   20447232, 1966080, 7864320, 8257536,
   14942208, 29884416, 2617245696, 3892314112,
   201326592, 3858759680, 3221225472, 436207616,
   21474836480, 133143986176, 103079215104, 266287972352,
   51539607552, 1649267441664, 274877906944, 43980465111040,
   15393162788864, 39582418599936, 68169720922112, 40532396646334464,
   15762598695796736, 10766417859182592, 22869841857740800, 47147058599034880,
   34762159623766016, 32299253577547776, 23221685578629120, 2111062325329920]

/-- Row masks of the `56 × 3` kernel basis matrix `B` from `drafts/t16_selmer_fast_v3.json`. -/
def t16V3BMasks : List ℕ :=
  [0, 5, 4, 4, 7, 1, 2, 1, 1, 0,
   2, 4, 0, 2, 2, 4, 0, 0, 0, 0,
   0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
   0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
   0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
   0, 0, 0, 0, 0, 0]

/-- Row masks of the `3 × 56` left inverse matrix `L` from `drafts/t16_selmer_fast_v3.json`. -/
def t16V3LMasks : List ℕ :=
  [6, 18, 4]

/-- Row masks of the `56 × 56` projection complement matrix `P` from `drafts/t16_selmer_fast_v3.json`. -/
def t16V3PMasks : List ℕ :=
  [11082207426292485, 0, 0, 11275257359649916,
   0, 17272857546000664, 16166915361287368, 11100882764584084,
   13044368014201692, 14980682811307744, 4560269583377136, 364656598953400,
   633858876177576, 7604106255725280, 6856743502007784, 1690578558945608,
   2, 4, 201326596, 855638020,
   1023410180, 578813956, 679477252, 369098756,
   763363332, 15032385536, 56908316680, 52613349384,
   33285996552, 37580963848, 10737418248, 27917287432,
   1580547964944, 481036337152, 1511828488208, 412316860432,
   137438953488, 1992864825360, 4398046511104, 6597069766688,
   4398046511136, 61572651155456, 114349209288768, 70368744177728,
   26388279066688, 79164837199936, 14191602490671488, 10155932094824832,
   15773663613682048, 10977524091715712, 2381522944393600, 16432474842202112,
   10273749771223168, 8759622112379008, 11855846856196224, 10262822292291968]

/-- Bitmask of distinguished kernel vector `d0` (`d0Coords = [1, 0, 0]`) for `t16V3`. -/
def t16V3D0Mask : ℕ := 434
def t16V3D0CoordsMask : ℕ := 1

def t16V3M : Matrix (Fin 56) (Fin 56) (ZMod 2) := matOfRowMasks 56 56 t16V3MMasks
def t16V3B : Matrix (Fin 56) (Fin 3) (ZMod 2) := matOfRowMasks 56 3 t16V3BMasks
def t16V3L : Matrix (Fin 3) (Fin 56) (ZMod 2) := matOfRowMasks 3 56 t16V3LMasks
def t16V3P : Matrix (Fin 56) (Fin 56) (ZMod 2) := matOfRowMasks 56 56 t16V3PMasks
def t16V3D0Vec : Fin 56 → ZMod 2 := bitVecZ2 56 t16V3D0Mask
def t16V3D0CoordsVec : Fin 3 → ZMod 2 := bitVecZ2 3 t16V3D0CoordsMask

/-- **Unconditional** kernel-verified `ZMod 2` Selmer matrix certificate for `t16V3`
(pure `decide`, zero `native_decide`). -/
def t16V3Cert : SelmerCert 56 56 3 :=
  SelmerCert.ofBitmasks t16V3MMasks t16V3BMasks t16V3LMasks t16V3PMasks
    (by decide) (by decide) (by decide)

theorem t16V3_M_mul_B : t16V3M * t16V3B = 0 := t16V3Cert.hMB
theorem t16V3_L_mul_B : t16V3L * t16V3B = 1 := t16V3Cert.hLB
theorem t16V3_BL_add_PM : t16V3B * t16V3L + t16V3P * t16V3M = 1 := t16V3Cert.hBLPM

theorem t16V3_B_mulVec_d0Coords : t16V3B.mulVec t16V3D0CoordsVec = t16V3D0Vec :=
  mulVec_eq_of_check 56 3 t16V3BMasks t16V3D0CoordsMask t16V3D0Mask (by decide)

theorem t16V3_M_mulVec_d0 : t16V3M.mulVec t16V3D0Vec = 0 := by
  rw [← t16V3_B_mulVec_d0Coords]
  exact t16V3Cert.M_mulVec_B t16V3D0CoordsVec

theorem t16V3_d0_ne_zero : t16V3D0Vec ≠ 0 :=
  bitVecZ2_ne_zero_of_check 56 t16V3D0Mask (by decide)

theorem t16V3_d0_mem_ker : t16V3D0Vec ∈ LinearMap.ker t16V3M.mulVecLin :=
  t16V3_M_mulVec_d0

theorem t16V3_ker_eq_range :
    LinearMap.ker t16V3M.mulVecLin = LinearMap.range t16V3B.mulVecLin :=
  t16V3Cert.ker_eq_range

/-- **Unconditional kernel-verified `F_2`-dimension**: `dim_{F_2} ker(t16V3M) = 3`.
(Pure `ZMod 2` matrix arithmetic; applying this to `Sel^2(J_16)` remains `GRH = 1`.) -/
theorem t16V3_finrank_ker_eq :
    Module.finrank (ZMod 2) (LinearMap.ker t16V3M.mulVecLin) = 3 :=
  t16V3Cert.finrank_ker_eq

section SelmerBoundt16V3
attribute [local instance] instZMod2Selmer2 instZMod2SUnitQuot2

/-- **Conditional composition theorem (`t16V3`, `t = 16`, Branch A, `GRH = 1`)**:
`selEquiv` (`Cl_S(K_16)[2] = 0`, `kerPsiDim = 0`), `sunitCoords`, and `hlocal` are
explicit hypotheses. Source: `drafts/t16_selmer_fast_v3.json`. bnfinit clgp=[1,[],[]] (GRH-CONDITIONAL; certify owed; pinned fast_v3 export). Caveat: isoUsed=2 so kerDimUpper=5 (not bare kerDim=3); superseded by t16_selmer_routeb_export.json. -/
theorem t16V3_dim_selmer2_le
    (S : Set (HeightOneSpectrum (𝓞 (Kt 16))))
    (selEquiv : (S.unit (Kt 16) ⧸ (powMonoidHom 2 : S.unit (Kt 16) →* S.unit (Kt 16)).range) ≃* (Kt 16)⟮S, 2⟯)
    (sunitCoords :
      Additive (S.unit (Kt 16) ⧸ (powMonoidHom 2 : S.unit (Kt 16) →* S.unit (Kt 16)).range) ≃ₗ[ZMod 2] (Fin 56 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 16)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2,
      t16V3M.mulVec (sunitCoords (Additive.ofMul (selEquiv.symm (Additive.toMul x)))) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 3 :=
  t16V3Cert.finrank_selmer2_le_of_selEquiv S selEquiv sunitCoords Sel2 hlocal

theorem t16V3_finrank_selmer2_le_of_coords
    (S : Set (HeightOneSpectrum (𝓞 (Kt 16))))
    (coords : Additive ((Kt 16)⟮S, 2⟯) ≃ₗ[ZMod 2] (Fin 56 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 16)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2, t16V3M.mulVec (coords x) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 3 :=
  t16V3Cert.finrank_selmer2_le_of_coords S coords Sel2 hlocal

end SelmerBoundt16V3


/-! #### `t17` (`t = 17`, Branch A, `31 × 31`, `r = 5`, `kerDimUpper = 7`, `isoUsed = 2`, `S_fin = [2, 3, 3405562174779838581949267, 35742965420537345919218091786679028107]`) -/
/-- Row masks of the `31 × 31` `ZMod 2` local Selmer matrix from `drafts/t17_selmer_fast_v3.json`.
Status: **GRH = 1** — bnfinit clgp=[1,[],[]] (GRH-CONDITIONAL; certify owed).
Caveat: isoUsed=2 so kerDimUpper=7 (not bare kerDim=5).
`rowLabels = ['norm_sign', 'norm_2', 'norm_3', 'norm_3405562174779838581949267', 'norm_35742965420537345919218091786679028107', 'loc2_1', 'loc2_2', 'loc2_3', 'loc2_4', 'loc2_5', 'loc2_6', 'loc2_7', 'loc2_8', 'loc2_9', 'loc2_10', 'loc2_11', 'loc2_12', 'loc2_13', 'loc2_14', 'loc2_15', 'loc2_16', 'loc3_1', 'loc3_2', 'loc3405562174779838581949267_1', 'loc3405562174779838581949267_2', 'loc3405562174779838581949267_3', 'loc3405562174779838581949267_4', 'loc3405562174779838581949267_5', 'loc35742965420537345919218091786679028107_1', 'loc35742965420537345919218091786679028107_2', 'loc35742965420537345919218091786679028107_3']`. -/
def t17MMasks : List ℕ :=
  [1034334337, 131072, 262144, 132120576, 1207959552, 1019215872,
   1986529716, 966815616, 682115636, 1164026272, 1091055028, 1728138144,
   1317624308, 325693204, 1916877856, 373888852, 1335977440, 696314816,
   803823092, 1377828864, 926941184, 1310720, 786432, 79691776,
   69206016, 127926272, 35651584, 50331648, 939524096, 805306368,
   1744830464]

/-- Row masks of the `31 × 5` kernel basis matrix `B` from `drafts/t17_selmer_fast_v3.json`. -/
def t17BMasks : List ℕ :=
  [8, 1, 4, 2, 4, 16, 8, 24, 16, 16,
   0, 24, 24, 0, 0, 8, 16, 0, 0, 0,
   0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
   0]

/-- Row masks of the `5 × 31` left inverse matrix `L` from `drafts/t17_selmer_fast_v3.json`. -/
def t17LMasks : List ℕ :=
  [2, 8, 4, 1,
   32]

/-- Row masks of the `31 × 31` projection complement matrix `P` from `drafts/t17_selmer_fast_v3.json`. -/
def t17PMasks : List ℕ :=
  [0, 0, 0, 0, 39040308, 0,
   51740111, 18084647, 26111272, 34757328, 8845800, 10274607,
   35021783, 17568832, 1174392, 18573567, 1238272, 2,
   4, 4194308, 2097156, 26929640, 33554440, 35318240,
   8914312, 26405992, 10152424, 51380256, 51381680, 8390064,
   51380272]

/-- Bitmask of distinguished kernel vector `d0` (`d0Coords = [1, 0, 1, 0, 0]`) for `t17`. -/
def t17D0Mask : ℕ := 22
def t17D0CoordsMask : ℕ := 5

def t17M : Matrix (Fin 31) (Fin 31) (ZMod 2) := matOfRowMasks 31 31 t17MMasks
def t17B : Matrix (Fin 31) (Fin 5) (ZMod 2) := matOfRowMasks 31 5 t17BMasks
def t17L : Matrix (Fin 5) (Fin 31) (ZMod 2) := matOfRowMasks 5 31 t17LMasks
def t17P : Matrix (Fin 31) (Fin 31) (ZMod 2) := matOfRowMasks 31 31 t17PMasks
def t17D0Vec : Fin 31 → ZMod 2 := bitVecZ2 31 t17D0Mask
def t17D0CoordsVec : Fin 5 → ZMod 2 := bitVecZ2 5 t17D0CoordsMask

/-- **Unconditional** kernel-verified `ZMod 2` Selmer matrix certificate for `t17`
(pure `decide`, zero `native_decide`). -/
def t17Cert : SelmerCert 31 31 5 :=
  SelmerCert.ofBitmasks t17MMasks t17BMasks t17LMasks t17PMasks
    (by decide) (by decide) (by decide)

theorem t17_M_mul_B : t17M * t17B = 0 := t17Cert.hMB
theorem t17_L_mul_B : t17L * t17B = 1 := t17Cert.hLB
theorem t17_BL_add_PM : t17B * t17L + t17P * t17M = 1 := t17Cert.hBLPM

theorem t17_B_mulVec_d0Coords : t17B.mulVec t17D0CoordsVec = t17D0Vec :=
  mulVec_eq_of_check 31 5 t17BMasks t17D0CoordsMask t17D0Mask (by decide)

theorem t17_M_mulVec_d0 : t17M.mulVec t17D0Vec = 0 := by
  rw [← t17_B_mulVec_d0Coords]
  exact t17Cert.M_mulVec_B t17D0CoordsVec

theorem t17_d0_ne_zero : t17D0Vec ≠ 0 :=
  bitVecZ2_ne_zero_of_check 31 t17D0Mask (by decide)

theorem t17_d0_mem_ker : t17D0Vec ∈ LinearMap.ker t17M.mulVecLin :=
  t17_M_mulVec_d0

theorem t17_ker_eq_range :
    LinearMap.ker t17M.mulVecLin = LinearMap.range t17B.mulVecLin :=
  t17Cert.ker_eq_range

/-- **Unconditional kernel-verified `F_2`-dimension**: `dim_{F_2} ker(t17M) = 5`.
(Pure `ZMod 2` matrix arithmetic; applying this to `Sel^2(J_17)` remains `GRH = 1`.) -/
theorem t17_finrank_ker_eq :
    Module.finrank (ZMod 2) (LinearMap.ker t17M.mulVecLin) = 5 :=
  t17Cert.finrank_ker_eq

section SelmerBoundt17
attribute [local instance] instZMod2Selmer2 instZMod2SUnitQuot2

/-- **Conditional composition theorem (`t17`, `t = 17`, Branch A, `GRH = 1`)**:
`selEquiv` (`Cl_S(K_17)[2] = 0`, `kerPsiDim = 0`), `sunitCoords`, and `hlocal` are
explicit hypotheses. Source: `drafts/t17_selmer_fast_v3.json`. bnfinit clgp=[1,[],[]] (GRH-CONDITIONAL; certify owed). Caveat: isoUsed=2 so kerDimUpper=7 (not bare kerDim=5). -/
theorem t17_dim_selmer2_le
    (S : Set (HeightOneSpectrum (𝓞 (Kt 17))))
    (selEquiv : (S.unit (Kt 17) ⧸ (powMonoidHom 2 : S.unit (Kt 17) →* S.unit (Kt 17)).range) ≃* (Kt 17)⟮S, 2⟯)
    (sunitCoords :
      Additive (S.unit (Kt 17) ⧸ (powMonoidHom 2 : S.unit (Kt 17) →* S.unit (Kt 17)).range) ≃ₗ[ZMod 2] (Fin 31 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 17)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2,
      t17M.mulVec (sunitCoords (Additive.ofMul (selEquiv.symm (Additive.toMul x)))) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 5 :=
  t17Cert.finrank_selmer2_le_of_selEquiv S selEquiv sunitCoords Sel2 hlocal

theorem t17_finrank_selmer2_le_of_coords
    (S : Set (HeightOneSpectrum (𝓞 (Kt 17))))
    (coords : Additive ((Kt 17)⟮S, 2⟯) ≃ₗ[ZMod 2] (Fin 31 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 17)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2, t17M.mulVec (coords x) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 5 :=
  t17Cert.finrank_selmer2_le_of_coords S coords Sel2 hlocal

end SelmerBoundt17


/-! #### `t18` (`t = 18`, Branch A, `48 × 48`, `r = 11`, `kerDimUpper = 11`, `isoUsed = 0`, `S_fin = [2, 3, 179, 891571, 246392311046971547, 12692574480911494768673177]`) -/
/-- Row masks of the `48 × 48` `ZMod 2` local Selmer matrix from `drafts/t18_selmer_fast_v3.json`.
Status: **GRH = 1** — bnfinit clgp=[1,[],[]] (GRH-CONDITIONAL; certify owed).
Caveat: isoUsed=0, kerDimUpper=11, omittedModelBadPrimes=[].
`rowLabels = ['norm_sign', 'norm_2', 'norm_3', 'norm_179', 'norm_891571', 'norm_246392311046971547', 'norm_12692574480911494768673177', 'loc2_1', 'loc2_2', 'loc2_3', 'loc2_4', 'loc2_5', 'loc2_6', 'loc2_7', 'loc2_8', 'loc2_9', 'loc2_10', 'loc2_11', 'loc2_12', 'loc2_13', 'loc2_14', 'loc2_15', 'loc2_16', 'loc2_17', 'loc3_1', 'loc3_2', 'loc179_1', 'loc179_2', 'loc179_3', 'loc179_4', 'loc179_5', 'loc891571_1', 'loc891571_2', 'loc891571_3', 'loc891571_4', 'loc891571_5', 'loc891571_6', 'loc891571_7', 'loc891571_8', 'loc891571_9', 'loc246392311046971547_1', 'loc246392311046971547_2', 'loc246392311046971547_3', 'loc12692574480911494768673177_1', 'loc12692574480911494768673177_2', 'loc12692574480911494768673177_3', 'loc12692574480911494768673177_4', 'loc12692574480911494768673177_5']`. -/
def t18MMasks : List ℕ :=
  [65411525352511, 262144, 1572864, 62914560,
   42681237504, 824633720832, 65970697666560, 125214411718656,
   274391771116034, 268698073981442, 127625012456962, 8944630640130,
   187779070554626, 236582728630272, 147510144868352, 79475849060866,
   277027009752578, 114894531723264, 83190832242688, 38384802435072,
   79327794532352, 104183923533314, 194362806500866, 220516150058498,
   524288, 3145728, 8388608, 46137344,
   100663296, 83886080, 159383552, 144955146240,
   76235669504, 181462368256, 84020297728, 154618822656,
   129117454336, 192736657408, 38923141120, 30601641984,
   1924145348608, 274877906944, 3298534883328, 123145302310912,
   101155069755392, 193514046488576, 79164837199872, 13194139533312]

/-- Row masks of the `48 × 11` kernel basis matrix `B` from `drafts/t18_selmer_fast_v3.json`. -/
def t18BMasks : List ℕ :=
  [655, 1664, 1, 2, 4, 8, 16, 32, 64, 128,
   256, 1280, 1792, 512, 1024, 256, 512, 1024, 0, 0,
   0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
   0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
   0, 0, 0, 0, 0, 0, 0, 0]

/-- Row masks of the `11 × 48` left inverse matrix `L` from `drafts/t18_selmer_fast_v3.json`. -/
def t18LMasks : List ℕ :=
  [4, 8, 16, 32,
   64, 128, 256, 512,
   1024, 573, 63]

/-- Row masks of the `48 × 48` projection complement matrix `P` from `drafts/t18_selmer_fast_v3.json`. -/
def t18PMasks : List ℕ :=
  [0, 0, 0, 0,
   0, 0, 0, 0,
   0, 0, 0, 77172016785,
   104624941520, 52722676033, 83882351833, 26854991888,
   112806198385, 378483769, 2, 16777216,
   16777220, 50331652, 872415240, 67108864,
   134217736, 939524104, 671088648, 1275068424,
   41419364992, 32212254736, 115646192784, 111876488208,
   37187937936, 95726962192, 3385165328, 27599363216,
   39892387344, 37744903696, 62706612352, 62706612384,
   100547198624, 131940581024, 127788723008, 71887837504,
   95727073600, 116867156736, 114085071936, 122429104832]

/-- Bitmask of distinguished kernel vector `d0` (`d0Coords = [1, 1, 1, 1, 0, 0, 0, 1, 0, 0, 0]`) for `t18`. -/
def t18D0Mask : ℕ := 575
def t18D0CoordsMask : ℕ := 143

def t18M : Matrix (Fin 48) (Fin 48) (ZMod 2) := matOfRowMasks 48 48 t18MMasks
def t18B : Matrix (Fin 48) (Fin 11) (ZMod 2) := matOfRowMasks 48 11 t18BMasks
def t18L : Matrix (Fin 11) (Fin 48) (ZMod 2) := matOfRowMasks 11 48 t18LMasks
def t18P : Matrix (Fin 48) (Fin 48) (ZMod 2) := matOfRowMasks 48 48 t18PMasks
def t18D0Vec : Fin 48 → ZMod 2 := bitVecZ2 48 t18D0Mask
def t18D0CoordsVec : Fin 11 → ZMod 2 := bitVecZ2 11 t18D0CoordsMask

/-- **Unconditional** kernel-verified `ZMod 2` Selmer matrix certificate for `t18`
(pure `decide`, zero `native_decide`). -/
def t18Cert : SelmerCert 48 48 11 :=
  SelmerCert.ofBitmasks t18MMasks t18BMasks t18LMasks t18PMasks
    (by decide) (by decide) (by decide)

theorem t18_M_mul_B : t18M * t18B = 0 := t18Cert.hMB
theorem t18_L_mul_B : t18L * t18B = 1 := t18Cert.hLB
theorem t18_BL_add_PM : t18B * t18L + t18P * t18M = 1 := t18Cert.hBLPM

theorem t18_B_mulVec_d0Coords : t18B.mulVec t18D0CoordsVec = t18D0Vec :=
  mulVec_eq_of_check 48 11 t18BMasks t18D0CoordsMask t18D0Mask (by decide)

theorem t18_M_mulVec_d0 : t18M.mulVec t18D0Vec = 0 := by
  rw [← t18_B_mulVec_d0Coords]
  exact t18Cert.M_mulVec_B t18D0CoordsVec

theorem t18_d0_ne_zero : t18D0Vec ≠ 0 :=
  bitVecZ2_ne_zero_of_check 48 t18D0Mask (by decide)

theorem t18_d0_mem_ker : t18D0Vec ∈ LinearMap.ker t18M.mulVecLin :=
  t18_M_mulVec_d0

theorem t18_ker_eq_range :
    LinearMap.ker t18M.mulVecLin = LinearMap.range t18B.mulVecLin :=
  t18Cert.ker_eq_range

/-- **Unconditional kernel-verified `F_2`-dimension**: `dim_{F_2} ker(t18M) = 11`.
(Pure `ZMod 2` matrix arithmetic; applying this to `Sel^2(J_18)` remains `GRH = 1`.) -/
theorem t18_finrank_ker_eq :
    Module.finrank (ZMod 2) (LinearMap.ker t18M.mulVecLin) = 11 :=
  t18Cert.finrank_ker_eq

section SelmerBoundt18
attribute [local instance] instZMod2Selmer2 instZMod2SUnitQuot2

/-- **Conditional composition theorem (`t18`, `t = 18`, Branch A, `GRH = 1`)**:
`selEquiv` (`Cl_S(K_18)[2] = 0`, `kerPsiDim = 0`), `sunitCoords`, and `hlocal` are
explicit hypotheses. Source: `drafts/t18_selmer_fast_v3.json`. bnfinit clgp=[1,[],[]] (GRH-CONDITIONAL; certify owed). Caveat: isoUsed=0, kerDimUpper=11, omittedModelBadPrimes=[]. -/
theorem t18_dim_selmer2_le
    (S : Set (HeightOneSpectrum (𝓞 (Kt 18))))
    (selEquiv : (S.unit (Kt 18) ⧸ (powMonoidHom 2 : S.unit (Kt 18) →* S.unit (Kt 18)).range) ≃* (Kt 18)⟮S, 2⟯)
    (sunitCoords :
      Additive (S.unit (Kt 18) ⧸ (powMonoidHom 2 : S.unit (Kt 18) →* S.unit (Kt 18)).range) ≃ₗ[ZMod 2] (Fin 48 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 18)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2,
      t18M.mulVec (sunitCoords (Additive.ofMul (selEquiv.symm (Additive.toMul x)))) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 11 :=
  t18Cert.finrank_selmer2_le_of_selEquiv S selEquiv sunitCoords Sel2 hlocal

theorem t18_finrank_selmer2_le_of_coords
    (S : Set (HeightOneSpectrum (𝓞 (Kt 18))))
    (coords : Additive ((Kt 18)⟮S, 2⟯) ≃ₗ[ZMod 2] (Fin 48 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 18)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2, t18M.mulVec (coords x) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 11 :=
  t18Cert.finrank_selmer2_le_of_coords S coords Sel2 hlocal

end SelmerBoundt18


/-! #### `t19B` (`t = 19`, Branch B, `52 × 52`, `r = 6`, `kerDimUpper = 7`, `isoUsed = 1`, `S_fin = [2, 3, 433, 467, 22259, 393611657377, 362510470041896853815854444840444253302767198698173]`) -/
/-- Row masks of the `52 × 52` `ZMod 2` local Selmer matrix from `drafts/c19_selmer_export.json`.
Status: **GRH = 1 (Selmer); GRH = 0 via spectral+sieve** — bnfinit (GRH-CONDITIONAL; bnfcertify never run at deg 37); note t=19[A/B] is being closed GRH=0 in drafts/t19_branch{A,B}_agg_grh0.lean.
Caveat: C_19 = t_19 Branch B; isoUsed=1 so kerDimUpper=7 (not bare kerDim=6); omittedModelBadPrimes=[].
`rowLabels = ['norm_sign', 'norm_2', 'norm_3', 'norm_433', 'norm_467', 'norm_22259', 'norm_393611657377', 'norm_362510470041896853815854444840444253302767198698173', 'loc2_1', 'loc2_2', 'loc2_3', 'loc2_4', 'loc2_5', 'loc2_6', 'loc2_7', 'loc2_8', 'loc2_9', 'loc2_10', 'loc2_11', 'loc2_12', 'loc2_13', 'loc2_14', 'loc2_15', 'loc2_16', 'loc2_17', 'loc2_18', 'loc3_1', 'loc3_2', 'loc433_1', 'loc433_2', 'loc433_3', 'loc433_4', 'loc433_5', 'loc433_6', 'loc467_1', 'loc467_2', 'loc467_3', 'loc467_4', 'loc22259_1', 'loc22259_2', 'loc22259_3', 'loc22259_4', 'loc22259_5', 'loc393611657377_1', 'loc393611657377_2', 'loc393611657377_3', 'loc393611657377_4', 'loc393611657377_5', 'loc362510470041896853815854444840444253302767198698173_1', 'loc362510470041896853815854444840444253302767198698173_2', 'loc362510470041896853815854444840444253302767198698173_3', 'loc362510470041896853815854444840444253302767198698173_4']`. -/
def t19BMMasks : List ℕ :=
  [196421531428589, 524288, 1048576, 696254464,
   28991029248, 790273982464, 112150186033152, 422212465065984,
   1790203882635264, 1901814201030894, 1993860802706214, 4376293609432696,
   4461017459610944, 2722063884304338, 2690203609377488, 685545760160040,
   38340953111866, 4176876893388900, 2485848905891940, 1180814417430738,
   2271606131187512, 1245983583415910, 811731637426118, 2280664777177158,
   3472100767662006, 3507525550866432, 6291456, 5242880,
   310378496, 612368384, 159383552, 813694976,
   914358272, 58720256, 26843545600, 1073741824,
   20401094656, 21474836480, 171798691840, 1065151889408,
   824633720832, 309237645312, 2130303778816, 101155069755392,
   39582418599936, 103354093010944, 129742372077568, 76965813944320,
   1688849860263936, 2392537302040576, 4362862139015168, 1266637395197952]

/-- Row masks of the `52 × 6` kernel basis matrix `B` from `drafts/c19_selmer_export.json`. -/
def t19BBMasks : List ℕ :=
  [2, 63, 23, 63, 42, 32, 51, 63, 8, 55,
   29, 1, 2, 48, 4, 48, 8, 16, 32, 0,
   0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
   0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
   0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
   0, 0]

/-- Row masks of the `6 × 52` left inverse matrix `L` from `drafts/c19_selmer_export.json`. -/
def t19BLMasks : List ℕ :=
  [2048, 1, 100, 38,
   2145, 32]

/-- Row masks of the `52 × 52` projection complement matrix `P` from `drafts/c19_selmer_export.json`. -/
def t19BPMasks : List ℕ :=
  [0, 0, 0, 74139025354832,
   9702937442511, 0, 0, 72016469878160,
   5367709484832, 79366475837288, 72547176111079, 0,
   86529692558487, 12919588685959, 2716897060728, 1703530836351,
   91017681445584, 84060053310439, 101213325740152, 2,
   4, 201326596, 134217732, 5100273664,
   16642998280, 3489660936, 5637144584, 11005853704,
   8321499144, 1073741832, 34359738368, 17179869200,
   257698037776, 68719476752, 120259084304, 2748779069472,
   1924145348608, 3023656976416, 549755813920, 1649267441696,
   6597069766688, 9232837902592, 84333607011904, 31708715304768,
   70368744177728, 101925793056320, 26825023947072, 12430491263104,
   12430491262976, 94756375445888, 103809898070144, 34687264833664]

/-- Bitmask of distinguished kernel vector `d0` (`d0Coords = [1, 0, 1, 0, 0, 0]`) for `t19B`. -/
def t19BD0Mask : ℕ := 18496
def t19BD0CoordsMask : ℕ := 5

def t19BM : Matrix (Fin 52) (Fin 52) (ZMod 2) := matOfRowMasks 52 52 t19BMMasks
def t19BB : Matrix (Fin 52) (Fin 6) (ZMod 2) := matOfRowMasks 52 6 t19BBMasks
def t19BL : Matrix (Fin 6) (Fin 52) (ZMod 2) := matOfRowMasks 6 52 t19BLMasks
def t19BP : Matrix (Fin 52) (Fin 52) (ZMod 2) := matOfRowMasks 52 52 t19BPMasks
def t19BD0Vec : Fin 52 → ZMod 2 := bitVecZ2 52 t19BD0Mask
def t19BD0CoordsVec : Fin 6 → ZMod 2 := bitVecZ2 6 t19BD0CoordsMask

/-- **Unconditional** kernel-verified `ZMod 2` Selmer matrix certificate for `t19B`
(pure `decide`, zero `native_decide`). -/
def t19BCert : SelmerCert 52 52 6 :=
  SelmerCert.ofBitmasks t19BMMasks t19BBMasks t19BLMasks t19BPMasks
    (by decide) (by decide) (by decide)

theorem t19B_M_mul_B : t19BM * t19BB = 0 := t19BCert.hMB
theorem t19B_L_mul_B : t19BL * t19BB = 1 := t19BCert.hLB
theorem t19B_BL_add_PM : t19BB * t19BL + t19BP * t19BM = 1 := t19BCert.hBLPM

theorem t19B_B_mulVec_d0Coords : t19BB.mulVec t19BD0CoordsVec = t19BD0Vec :=
  mulVec_eq_of_check 52 6 t19BBMasks t19BD0CoordsMask t19BD0Mask (by decide)

theorem t19B_M_mulVec_d0 : t19BM.mulVec t19BD0Vec = 0 := by
  rw [← t19B_B_mulVec_d0Coords]
  exact t19BCert.M_mulVec_B t19BD0CoordsVec

theorem t19B_d0_ne_zero : t19BD0Vec ≠ 0 :=
  bitVecZ2_ne_zero_of_check 52 t19BD0Mask (by decide)

theorem t19B_d0_mem_ker : t19BD0Vec ∈ LinearMap.ker t19BM.mulVecLin :=
  t19B_M_mulVec_d0

theorem t19B_ker_eq_range :
    LinearMap.ker t19BM.mulVecLin = LinearMap.range t19BB.mulVecLin :=
  t19BCert.ker_eq_range

/-- **Unconditional kernel-verified `F_2`-dimension**: `dim_{F_2} ker(t19BM) = 6`.
(Pure `ZMod 2` matrix arithmetic; applying this to `Sel^2(J_19)` remains `GRH = 1 (Selmer); GRH = 0 via spectral+sieve`.) -/
theorem t19B_finrank_ker_eq :
    Module.finrank (ZMod 2) (LinearMap.ker t19BM.mulVecLin) = 6 :=
  t19BCert.finrank_ker_eq

section SelmerBoundt19B
attribute [local instance] instZMod2Selmer2 instZMod2SUnitQuot2

/-- **Conditional composition theorem (`t19B`, `t = 19`, Branch B, `GRH = 1 (Selmer); GRH = 0 via spectral+sieve`)**:
`selEquiv` (`Cl_S(K_19)[2] = 0`, `kerPsiDim = 0`), `sunitCoords`, and `hlocal` are
explicit hypotheses. Source: `drafts/c19_selmer_export.json`. bnfinit (GRH-CONDITIONAL; bnfcertify never run at deg 37); note t=19[A/B] is being closed GRH=0 in drafts/t19_branch{A,B}_agg_grh0.lean. Caveat: C_19 = t_19 Branch B; isoUsed=1 so kerDimUpper=7 (not bare kerDim=6); omittedModelBadPrimes=[]. -/
theorem t19B_dim_selmer2_le
    (S : Set (HeightOneSpectrum (𝓞 (Kt 19))))
    (selEquiv : (S.unit (Kt 19) ⧸ (powMonoidHom 2 : S.unit (Kt 19) →* S.unit (Kt 19)).range) ≃* (Kt 19)⟮S, 2⟯)
    (sunitCoords :
      Additive (S.unit (Kt 19) ⧸ (powMonoidHom 2 : S.unit (Kt 19) →* S.unit (Kt 19)).range) ≃ₗ[ZMod 2] (Fin 52 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 19)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2,
      t19BM.mulVec (sunitCoords (Additive.ofMul (selEquiv.symm (Additive.toMul x)))) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 6 :=
  t19BCert.finrank_selmer2_le_of_selEquiv S selEquiv sunitCoords Sel2 hlocal

theorem t19B_finrank_selmer2_le_of_coords
    (S : Set (HeightOneSpectrum (𝓞 (Kt 19))))
    (coords : Additive ((Kt 19)⟮S, 2⟯) ≃ₗ[ZMod 2] (Fin 52 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 19)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2, t19BM.mulVec (coords x) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 6 :=
  t19BCert.finrank_selmer2_le_of_coords S coords Sel2 hlocal

end SelmerBoundt19B

/-! ### Section 5: Axiom audit -/

#print axioms gPoly_irreducible_rat
#print axioms SelmerCert.finrank_ker_eq
#print axioms SelmerCert.finrank_selmer2_le_of_selEquiv

#print axioms t11_finrank_ker_eq
#print axioms t11_dim_selmer2_le
#print axioms t12_finrank_ker_eq
#print axioms t12_dim_selmer2_le
#print axioms t13_finrank_ker_eq
#print axioms t13_dim_selmer2_le
#print axioms t14_finrank_ker_eq
#print axioms t14_dim_selmer2_le
#print axioms t15_finrank_ker_eq
#print axioms t15_dim_selmer2_le
#print axioms t16_finrank_ker_eq
#print axioms t16_dim_selmer2_le
#print axioms t16V3_finrank_ker_eq
#print axioms t16V3_dim_selmer2_le
#print axioms t17_finrank_ker_eq
#print axioms t17_dim_selmer2_le
#print axioms t18_finrank_ker_eq
#print axioms t18_dim_selmer2_le
#print axioms t19B_finrank_ker_eq
#print axioms t19B_dim_selmer2_le

end Wall2T11T19SelmerCerts
