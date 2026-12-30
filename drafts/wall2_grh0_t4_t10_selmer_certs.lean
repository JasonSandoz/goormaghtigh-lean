/-
  Standalone Mathlib-only kernel-verified `ZMod 2` local Selmer matrix certificates
  and `dim_{F_2} Sel^2(J_t) ≤ r_t` bounds for ALL 7 remaining `GRH = 0` curves
  (`t = 4, 5, 6, 7, 8, 9, 10`).

  Namespace: `Wall2Grh0T4T10SelmerCerts`.
  Zero `drafts.*` imports, zero `sorry`, zero `native_decide`, strictly standard axioms.

  Together with `t = 3` (already kernel-verified in `drafts/wall2_t3_global_bridge_p13.lean`),
  this covers all 8/17 `GRH = 0` curves (`t = 3..10`):

  | `t` | `dim(M)` | `kerDim` (`r_t`) | `h_{K_t}` | `Cl_S[2]` | Source JSON |
  |-----|----------|------------------|-----------|-----------|-------------|
  |  3  |   8 × 8  |        1         |     1     |     0     | `drafts/t3_selmer_fast_v3.json` (in `wall2_t3_global_bridge_p13.lean`) |
  |  4  |  14 × 14 |        1         |     1     |     0     | `drafts/t4_selmer_fast_v3.json` |
  |  5  |  15 × 15 |        2         |     1     |     0     | `drafts/t5_selmer_fast_v3.json` |
  |  6  |  16 × 16 |        3         |     1     |     0     | `drafts/t6_selmer_fast_v3.json` |
  |  7  |  18 × 18 |        1         |     1     |     0     | `drafts/c7_selmer_export.json` (`C_7 = t_7`, Branch B) |
  |  8  |  28 × 28 |        3         |     1     |     0     | `drafts/t8_selmer_fast_v3.json` |
  |  9  |  32 × 32 |        4         |     2     |     0     | `drafts/t9_selmer_fast_v3.json` (`clgp=[2]`, `bnfcertify=1`!) |
  | 10  |  39 × 39 |        2         |     1     |     0     | `drafts/t10_selmer_fast_v3.json` (GHA Phase 1 `bnfcertify` 32/32) |

  Key design notes:
  1. **Universal `NumberField (Kt t)`**: reuses the elementary mod-2 / mod-4 irreducibility
     proof for `gPoly t = X^(2t-1) + 4 * ∑_{i=0}^{2t-2} X^i` from `wall2_all_fields_tie.lean`,
     giving genuine `NumberField (Kt t)` instances for every `t ≥ 2` without duplicating per-curve
     irreducibility proofs.
  2. **Diamond-free `ZMod 2`-modules**: `zmod2ModuleOfTwoNsmul`, `instZMod2Selmer2`, and
     `instZMod2SUnitQuot2` are parameterized cleanly over any `[Field K] [NumberField K]` and
     any `S : Set (HeightOneSpectrum (𝓞 K))`.
  3. **Zero-duplication bitmask certificate engine**: `SelmerCert m n r` is parameterized over
     matrix shape `m × n` and kernel dimension `r`. Every matrix is stored compactly as row
     bitmasks `List ℕ` and every identity (`M * B = 0`, `L * B = I_r`, `B * L + P * M = I_n`,
     `M * d0 = 0`, `B * d0Coords = d0`, `d0 ≠ 0`) is kernel-verified via pure `decide` using
     soundness lemmas bridging `Nat.xor` / `Nat.testBit` to `Matrix.mul` over `ZMod 2`
     (zero `native_decide`).
  4. **Special note on `t = 9`**: `K_9` has verified class group `C_2` (`h_{K_9} = 2`,
     `bnfcertify = 1` in `drafts/t9_certify_gha_50854840015_slot.log`), NOT `h_{K_9} = 1`.
     Its `selmerSTwoEquiv` hypothesis comes from `Odd (Nat.card (ClassGroup (S.integer (Kt 9))))`
     / `Cl_S(K_9)[2] = 0` (`kerPsiDim = 0`), matching `Wall2SelmerSExactSeq.selmerSTwoEquivOfOddSClassNumber`.
  5. **Special note on `t = 7` and `t = 10`**: `t = 7` is exported as `drafts/c7_selmer_export.json`
     (`C_7 = t_7`, Branch B, `h_{K_7} = 1`, `bnfcertify = 1`). `t = 10`'s JSON was exported prior to
     GHA Phase 1 `bnfcertify` (which closed `32/32`, `h_{K_10} = 1`).
  6. The `Sel2` upper bounds `t{t}_dim_selmer2_le` take the certified `S`-unit coordinate
     isomorphism `sunitCoords`, the `S`-class-group equivalence `selEquiv`, and the local-condition
     membership `hlocal` as explicit hypotheses (matching `t3_dim_selmer2_le_one` in
     `drafts/wall2_t3_global_bridge_p13.lean`).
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

namespace Wall2Grh0T4T10SelmerCerts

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

instance instFactTwoLe4 : Fact (2 ≤ 4) := ⟨by decide⟩
instance instFactTwoLe5 : Fact (2 ≤ 5) := ⟨by decide⟩
instance instFactTwoLe6 : Fact (2 ≤ 6) := ⟨by decide⟩
instance instFactTwoLe7 : Fact (2 ≤ 7) := ⟨by decide⟩
instance instFactTwoLe8 : Fact (2 ≤ 8) := ⟨by decide⟩
instance instFactTwoLe9 : Fact (2 ≤ 9) := ⟨by decide⟩
instance instFactTwoLe10 : Fact (2 ≤ 10) := ⟨by decide⟩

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

/-! ### Section 4: Kernel-verified `ZMod 2` Selmer certificates for `t = 4, 5, 6, 7, 8, 9, 10` -/

/-! #### `t = 4` (`n = 14`, `r = 1`, `S_fin = [2, 3, 23, 282809]`) -/
/-- Row masks of the `14 × 14` `ZMod 2` local Selmer matrix from `drafts/t4_selmer_fast_v3.json`
(`h_{K_4} = 1 (odd), bnfcertify=1 (drafts/pari_20261219_t4_certify2.log)`).
`rowLabels = ['norm_sign', 'norm_2', 'norm_3', 'norm_23', 'norm_282809', 'loc2_1', 'loc2_2', 'loc2_3', 'loc3_1', 'loc3_2', 'loc3_3', 'loc23_1', 'loc23_2', 'loc282809_1']`. -/
def t4MMasks : List ℕ :=
  [12419, 16, 32, 1536, 12288, 5440,
   6, 9994, 320, 384, 480, 1024,
   3584, 4096]

/-- Row masks of the `14 × 1` kernel basis matrix `B` from `drafts/t4_selmer_fast_v3.json`. -/
def t4BMasks : List ℕ :=
  [1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0,
   0, 0]

/-- Row masks of the `1 × 14` left inverse matrix `L` from `drafts/t4_selmer_fast_v3.json`. -/
def t4LMasks : List ℕ :=
  [1]

/-- Row masks of the `14 × 14` projection complement matrix `P` from `drafts/t4_selmer_fast_v3.json`. -/
def t4PMasks : List ℕ :=
  [0, 1301, 1365, 2985, 2, 4,
   1540, 1284, 1796, 2056, 2048, 4104,
   2336, 2352]

/-- Bitmask of distinguished kernel vector `d0` (`d0Coords = [1]`) for `t = 4`. -/
def t4D0Mask : ℕ := 15
def t4D0CoordsMask : ℕ := 1

def t4M : Matrix (Fin 14) (Fin 14) (ZMod 2) := matOfRowMasks 14 14 t4MMasks
def t4B : Matrix (Fin 14) (Fin 1) (ZMod 2) := matOfRowMasks 14 1 t4BMasks
def t4L : Matrix (Fin 1) (Fin 14) (ZMod 2) := matOfRowMasks 1 14 t4LMasks
def t4P : Matrix (Fin 14) (Fin 14) (ZMod 2) := matOfRowMasks 14 14 t4PMasks
def t4D0Vec : Fin 14 → ZMod 2 := bitVecZ2 14 t4D0Mask
def t4D0CoordsVec : Fin 1 → ZMod 2 := bitVecZ2 1 t4D0CoordsMask

/-- Kernel-verified `ZMod 2` Selmer matrix certificate for `t = 4` (pure `decide`, zero `native_decide`). -/
def t4Cert : SelmerCert 14 14 1 :=
  SelmerCert.ofBitmasks t4MMasks t4BMasks t4LMasks t4PMasks
    (by decide) (by decide) (by decide)

theorem t4_M_mul_B : t4M * t4B = 0 := t4Cert.hMB
theorem t4_L_mul_B : t4L * t4B = 1 := t4Cert.hLB
theorem t4_BL_add_PM : t4B * t4L + t4P * t4M = 1 := t4Cert.hBLPM

theorem t4_M_mulVec_d0 : t4M.mulVec t4D0Vec = 0 :=
  mulVec_eq_zero_of_check 14 14 t4MMasks t4D0Mask (by decide)

theorem t4_B_mulVec_d0Coords : t4B.mulVec t4D0CoordsVec = t4D0Vec :=
  mulVec_eq_of_check 14 1 t4BMasks t4D0CoordsMask t4D0Mask (by decide)

theorem t4_d0_ne_zero : t4D0Vec ≠ 0 :=
  bitVecZ2_ne_zero_of_check 14 t4D0Mask (by decide)

theorem t4_d0_mem_ker : t4D0Vec ∈ LinearMap.ker t4M.mulVecLin :=
  t4_M_mulVec_d0

theorem t4_ker_eq_range :
    LinearMap.ker t4M.mulVecLin = LinearMap.range t4B.mulVecLin :=
  t4Cert.ker_eq_range

theorem t4_ker_eq_span_d0 :
    LinearMap.ker t4M.mulVecLin = Submodule.span (ZMod 2) {t4D0Vec} :=
  t4Cert.ker_eq_span_d0 t4D0Vec t4_M_mulVec_d0 t4_d0_ne_zero

/-- **Unconditional kernel-verified `F_2`-dimension**: `dim_{F_2} ker(t4M) = 1`. -/
theorem t4_finrank_ker_eq :
    Module.finrank (ZMod 2) (LinearMap.ker t4M.mulVecLin) = 1 :=
  t4Cert.finrank_ker_eq

section SelmerBoundT4
attribute [local instance] instZMod2Selmer2 instZMod2SUnitQuot2

/-- **Composition theorem (`t = 4`, `h_{K_4} = 1`, `GRH = 0`)**:
`selEquiv` is supplied by `Wall2SelmerSExactSeq.selmerSTwoEquivOfOddClassNumber`
using `h_{K_4} = 1 (odd), bnfcertify=1 (drafts/pari_20261219_t4_certify2.log)`. -/
theorem t4_dim_selmer2_le
    (S : Set (HeightOneSpectrum (𝓞 (Kt 4))))
    (selEquiv : (S.unit (Kt 4) ⧸ (powMonoidHom 2 : S.unit (Kt 4) →* S.unit (Kt 4)).range) ≃* (Kt 4)⟮S, 2⟯)
    (sunitCoords :
      Additive (S.unit (Kt 4) ⧸ (powMonoidHom 2 : S.unit (Kt 4) →* S.unit (Kt 4)).range) ≃ₗ[ZMod 2] (Fin 14 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 4)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2,
      t4M.mulVec (sunitCoords (Additive.ofMul (selEquiv.symm (Additive.toMul x)))) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 1 :=
  t4Cert.finrank_selmer2_le_of_selEquiv S selEquiv sunitCoords Sel2 hlocal

theorem t4_finrank_selmer2_le_of_coords
    (S : Set (HeightOneSpectrum (𝓞 (Kt 4))))
    (coords : Additive ((Kt 4)⟮S, 2⟯) ≃ₗ[ZMod 2] (Fin 14 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 4)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2, t4M.mulVec (coords x) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 1 :=
  t4Cert.finrank_selmer2_le_of_coords S coords Sel2 hlocal

end SelmerBoundT4

/-! #### `t = 5` (`n = 15`, `r = 2`, `S_fin = [2, 3, 16739804569]`) -/
/-- Row masks of the `15 × 15` `ZMod 2` local Selmer matrix from `drafts/t5_selmer_fast_v3.json`
(`h_{K_5} = 1 (odd), bnfcertify=1 (drafts/pari_20261219_t5_certify.log)`).
`rowLabels = ['norm_sign', 'norm_2', 'norm_3', 'norm_16739804569', 'loc2_1', 'loc2_2', 'loc2_3', 'loc2_4', 'loc3_1', 'loc3_2', 'loc16739804569_1', 'loc16739804569_2', 'loc16739804569_3', 'loc16739804569_4', 'loc16739804569_5']`. -/
def t5MMasks : List ℕ :=
  [25577, 32, 64, 32256, 5120, 2578,
   11786, 29184, 192, 320, 5120, 15872,
   29696, 22528, 9216]

/-- Row masks of the `15 × 2` kernel basis matrix `B` from `drafts/t5_selmer_fast_v3.json`. -/
def t5BMasks : List ℕ :=
  [2, 2, 1, 2, 2, 0, 0, 0, 0, 0, 0, 0,
   0, 0, 0]

/-- Row masks of the `2 × 15` left inverse matrix `L` from `drafts/t5_selmer_fast_v3.json`. -/
def t5LMasks : List ℕ :=
  [4, 2]

/-- Row masks of the `15 × 15` projection complement matrix `P` from `drafts/t5_selmer_fast_v3.json`. -/
def t5PMasks : List ℕ :=
  [3015, 0, 0, 20552, 4136, 2,
   4, 260, 516, 18584, 22552, 22672,
   22536, 6168, 2056]

/-- Bitmask of distinguished kernel vector `d0` (`d0Coords = [0, 1]`) for `t = 5`. -/
def t5D0Mask : ℕ := 27
def t5D0CoordsMask : ℕ := 2

def t5M : Matrix (Fin 15) (Fin 15) (ZMod 2) := matOfRowMasks 15 15 t5MMasks
def t5B : Matrix (Fin 15) (Fin 2) (ZMod 2) := matOfRowMasks 15 2 t5BMasks
def t5L : Matrix (Fin 2) (Fin 15) (ZMod 2) := matOfRowMasks 2 15 t5LMasks
def t5P : Matrix (Fin 15) (Fin 15) (ZMod 2) := matOfRowMasks 15 15 t5PMasks
def t5D0Vec : Fin 15 → ZMod 2 := bitVecZ2 15 t5D0Mask
def t5D0CoordsVec : Fin 2 → ZMod 2 := bitVecZ2 2 t5D0CoordsMask

/-- Kernel-verified `ZMod 2` Selmer matrix certificate for `t = 5` (pure `decide`, zero `native_decide`). -/
def t5Cert : SelmerCert 15 15 2 :=
  SelmerCert.ofBitmasks t5MMasks t5BMasks t5LMasks t5PMasks
    (by decide) (by decide) (by decide)

theorem t5_M_mul_B : t5M * t5B = 0 := t5Cert.hMB
theorem t5_L_mul_B : t5L * t5B = 1 := t5Cert.hLB
theorem t5_BL_add_PM : t5B * t5L + t5P * t5M = 1 := t5Cert.hBLPM

theorem t5_M_mulVec_d0 : t5M.mulVec t5D0Vec = 0 :=
  mulVec_eq_zero_of_check 15 15 t5MMasks t5D0Mask (by decide)

theorem t5_B_mulVec_d0Coords : t5B.mulVec t5D0CoordsVec = t5D0Vec :=
  mulVec_eq_of_check 15 2 t5BMasks t5D0CoordsMask t5D0Mask (by decide)

theorem t5_d0_ne_zero : t5D0Vec ≠ 0 :=
  bitVecZ2_ne_zero_of_check 15 t5D0Mask (by decide)

theorem t5_d0_mem_ker : t5D0Vec ∈ LinearMap.ker t5M.mulVecLin :=
  t5_M_mulVec_d0

theorem t5_ker_eq_range :
    LinearMap.ker t5M.mulVecLin = LinearMap.range t5B.mulVecLin :=
  t5Cert.ker_eq_range

/-- **Unconditional kernel-verified `F_2`-dimension**: `dim_{F_2} ker(t5M) = 2`. -/
theorem t5_finrank_ker_eq :
    Module.finrank (ZMod 2) (LinearMap.ker t5M.mulVecLin) = 2 :=
  t5Cert.finrank_ker_eq

section SelmerBoundT5
attribute [local instance] instZMod2Selmer2 instZMod2SUnitQuot2

/-- **Composition theorem (`t = 5`, `h_{K_5} = 1`, `GRH = 0`)**:
`selEquiv` is supplied by `Wall2SelmerSExactSeq.selmerSTwoEquivOfOddClassNumber`
using `h_{K_5} = 1 (odd), bnfcertify=1 (drafts/pari_20261219_t5_certify.log)`. -/
theorem t5_dim_selmer2_le
    (S : Set (HeightOneSpectrum (𝓞 (Kt 5))))
    (selEquiv : (S.unit (Kt 5) ⧸ (powMonoidHom 2 : S.unit (Kt 5) →* S.unit (Kt 5)).range) ≃* (Kt 5)⟮S, 2⟯)
    (sunitCoords :
      Additive (S.unit (Kt 5) ⧸ (powMonoidHom 2 : S.unit (Kt 5) →* S.unit (Kt 5)).range) ≃ₗ[ZMod 2] (Fin 15 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 5)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2,
      t5M.mulVec (sunitCoords (Additive.ofMul (selEquiv.symm (Additive.toMul x)))) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 2 :=
  t5Cert.finrank_selmer2_le_of_selEquiv S selEquiv sunitCoords Sel2 hlocal

theorem t5_finrank_selmer2_le_of_coords
    (S : Set (HeightOneSpectrum (𝓞 (Kt 5))))
    (coords : Additive ((Kt 5)⟮S, 2⟯) ≃ₗ[ZMod 2] (Fin 15 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 5)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2, t5M.mulVec (coords x) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 2 :=
  t5Cert.finrank_selmer2_le_of_coords S coords Sel2 hlocal

end SelmerBoundT5

/-! #### `t = 6` (`n = 16`, `r = 3`, `S_fin = [2, 3, 47, 8995391]`) -/
/-- Row masks of the `16 × 16` `ZMod 2` local Selmer matrix from `drafts/t6_selmer_fast_v3.json`
(`h_{K_6} = 1 (odd), bnfcertify=1 (drafts/pari_20261219_t6_certify.log)`).
`rowLabels = ['norm_sign', 'norm_2', 'norm_3', 'norm_47', 'norm_8995391', 'loc2_1', 'loc2_2', 'loc2_3', 'loc2_4', 'loc2_5', 'loc3_1', 'loc3_2', 'loc47_1', 'loc47_2', 'loc8995391_1', 'loc8995391_2']`. -/
def t6MMasks : List ℕ :=
  [58931, 64, 128, 3072, 40960, 10240,
   46106, 34842, 12302, 22538, 47764, 640,
   2048, 7168, 8192, 57344]

/-- Row masks of the `16 × 3` kernel basis matrix `B` from `drafts/t6_selmer_fast_v3.json`. -/
def t6BMasks : List ℕ :=
  [3, 1, 0, 1, 0, 2, 0, 0, 4, 0, 0, 0,
   0, 0, 0, 0]

/-- Row masks of the `3 × 16` left inverse matrix `L` from `drafts/t6_selmer_fast_v3.json`. -/
def t6LMasks : List ℕ :=
  [2, 3,
   256]

/-- Row masks of the `16 × 16` projection complement matrix `P` from `drafts/t6_selmer_fast_v3.json`. -/
def t6PMasks : List ℕ :=
  [0, 0, 33584, 33528, 33352, 6085,
   2, 4, 0, 1412, 4104, 4096,
   4328, 4128, 32784, 4144]

/-- Bitmask of distinguished kernel vector `d0` (`d0Coords = [1, 1, 0]`) for `t = 6`. -/
def t6D0Mask : ℕ := 42
def t6D0CoordsMask : ℕ := 3

def t6M : Matrix (Fin 16) (Fin 16) (ZMod 2) := matOfRowMasks 16 16 t6MMasks
def t6B : Matrix (Fin 16) (Fin 3) (ZMod 2) := matOfRowMasks 16 3 t6BMasks
def t6L : Matrix (Fin 3) (Fin 16) (ZMod 2) := matOfRowMasks 3 16 t6LMasks
def t6P : Matrix (Fin 16) (Fin 16) (ZMod 2) := matOfRowMasks 16 16 t6PMasks
def t6D0Vec : Fin 16 → ZMod 2 := bitVecZ2 16 t6D0Mask
def t6D0CoordsVec : Fin 3 → ZMod 2 := bitVecZ2 3 t6D0CoordsMask

/-- Kernel-verified `ZMod 2` Selmer matrix certificate for `t = 6` (pure `decide`, zero `native_decide`). -/
def t6Cert : SelmerCert 16 16 3 :=
  SelmerCert.ofBitmasks t6MMasks t6BMasks t6LMasks t6PMasks
    (by decide) (by decide) (by decide)

theorem t6_M_mul_B : t6M * t6B = 0 := t6Cert.hMB
theorem t6_L_mul_B : t6L * t6B = 1 := t6Cert.hLB
theorem t6_BL_add_PM : t6B * t6L + t6P * t6M = 1 := t6Cert.hBLPM

theorem t6_M_mulVec_d0 : t6M.mulVec t6D0Vec = 0 :=
  mulVec_eq_zero_of_check 16 16 t6MMasks t6D0Mask (by decide)

theorem t6_B_mulVec_d0Coords : t6B.mulVec t6D0CoordsVec = t6D0Vec :=
  mulVec_eq_of_check 16 3 t6BMasks t6D0CoordsMask t6D0Mask (by decide)

theorem t6_d0_ne_zero : t6D0Vec ≠ 0 :=
  bitVecZ2_ne_zero_of_check 16 t6D0Mask (by decide)

theorem t6_d0_mem_ker : t6D0Vec ∈ LinearMap.ker t6M.mulVecLin :=
  t6_M_mulVec_d0

theorem t6_ker_eq_range :
    LinearMap.ker t6M.mulVecLin = LinearMap.range t6B.mulVecLin :=
  t6Cert.ker_eq_range

/-- **Unconditional kernel-verified `F_2`-dimension**: `dim_{F_2} ker(t6M) = 3`. -/
theorem t6_finrank_ker_eq :
    Module.finrank (ZMod 2) (LinearMap.ker t6M.mulVecLin) = 3 :=
  t6Cert.finrank_ker_eq

section SelmerBoundT6
attribute [local instance] instZMod2Selmer2 instZMod2SUnitQuot2

/-- **Composition theorem (`t = 6`, `h_{K_6} = 1`, `GRH = 0`)**:
`selEquiv` is supplied by `Wall2SelmerSExactSeq.selmerSTwoEquivOfOddClassNumber`
using `h_{K_6} = 1 (odd), bnfcertify=1 (drafts/pari_20261219_t6_certify.log)`. -/
theorem t6_dim_selmer2_le
    (S : Set (HeightOneSpectrum (𝓞 (Kt 6))))
    (selEquiv : (S.unit (Kt 6) ⧸ (powMonoidHom 2 : S.unit (Kt 6) →* S.unit (Kt 6)).range) ≃* (Kt 6)⟮S, 2⟯)
    (sunitCoords :
      Additive (S.unit (Kt 6) ⧸ (powMonoidHom 2 : S.unit (Kt 6) →* S.unit (Kt 6)).range) ≃ₗ[ZMod 2] (Fin 16 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 6)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2,
      t6M.mulVec (sunitCoords (Additive.ofMul (selEquiv.symm (Additive.toMul x)))) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 3 :=
  t6Cert.finrank_selmer2_le_of_selEquiv S selEquiv sunitCoords Sel2 hlocal

theorem t6_finrank_selmer2_le_of_coords
    (S : Set (HeightOneSpectrum (𝓞 (Kt 6))))
    (coords : Additive ((Kt 6)⟮S, 2⟯) ≃ₗ[ZMod 2] (Fin 16 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 6)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2, t6M.mulVec (coords x) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 3 :=
  t6Cert.finrank_selmer2_le_of_coords S coords Sel2 hlocal

end SelmerBoundT6

/-! #### `t = 7` (`n = 18`, `r = 1`, `S_fin = [2, 3, 17, 30337082355658157]`) -/
/-- Row masks of the `18 × 18` `ZMod 2` local Selmer matrix from `drafts/c7_selmer_export.json`
(`C_7 = t_7 (Branch B), h_{K_7} = 1 (odd), bnfcertify=1 (drafts/c7_selmer_export.gp)`).
`rowLabels = ['norm_sign', 'norm_2', 'norm_3', 'norm_17', 'norm_P', 'loc2_1', 'loc2_2', 'loc2_3', 'loc2_4', 'loc2_5', 'loc2_6', 'loc3_1', 'loc3_2', 'loc17_1', 'loc17_2', 'locP_1', 'locP_2', 'locP_3']`. -/
def t7MMasks : List ℕ :=
  [223935, 128, 256, 6144, 147456, 10240,
   35414, 67142, 42012, 3196, 74322, 1536,
   1280, 10240, 14336, 180224, 16384, 196608]

/-- Row masks of the `18 × 1` kernel basis matrix `B` from `drafts/c7_selmer_export.json`. -/
def t7BMasks : List ℕ :=
  [0, 1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0,
   0, 0, 0, 0, 0, 0]

/-- Row masks of the `1 × 18` left inverse matrix `L` from `drafts/c7_selmer_export.json`. -/
def t7LMasks : List ℕ :=
  [2]

/-- Row masks of the `18 × 18` projection complement matrix `P` from `drafts/c7_selmer_export.json`. -/
def t7PMasks : List ℕ :=
  [247547, 0, 230496, 34192, 250092, 4032,
   36080, 2, 4, 6148, 4100, 16424,
   16416, 16392, 65536, 32784, 196624, 65552]

/-- Bitmask of distinguished kernel vector `d0` (`d0Coords = [1]`) for `t = 7`. -/
def t7D0Mask : ℕ := 98
def t7D0CoordsMask : ℕ := 1

def t7M : Matrix (Fin 18) (Fin 18) (ZMod 2) := matOfRowMasks 18 18 t7MMasks
def t7B : Matrix (Fin 18) (Fin 1) (ZMod 2) := matOfRowMasks 18 1 t7BMasks
def t7L : Matrix (Fin 1) (Fin 18) (ZMod 2) := matOfRowMasks 1 18 t7LMasks
def t7P : Matrix (Fin 18) (Fin 18) (ZMod 2) := matOfRowMasks 18 18 t7PMasks
def t7D0Vec : Fin 18 → ZMod 2 := bitVecZ2 18 t7D0Mask
def t7D0CoordsVec : Fin 1 → ZMod 2 := bitVecZ2 1 t7D0CoordsMask

/-- Kernel-verified `ZMod 2` Selmer matrix certificate for `t = 7` (pure `decide`, zero `native_decide`). -/
def t7Cert : SelmerCert 18 18 1 :=
  SelmerCert.ofBitmasks t7MMasks t7BMasks t7LMasks t7PMasks
    (by decide) (by decide) (by decide)

theorem t7_M_mul_B : t7M * t7B = 0 := t7Cert.hMB
theorem t7_L_mul_B : t7L * t7B = 1 := t7Cert.hLB
theorem t7_BL_add_PM : t7B * t7L + t7P * t7M = 1 := t7Cert.hBLPM

theorem t7_M_mulVec_d0 : t7M.mulVec t7D0Vec = 0 :=
  mulVec_eq_zero_of_check 18 18 t7MMasks t7D0Mask (by decide)

theorem t7_B_mulVec_d0Coords : t7B.mulVec t7D0CoordsVec = t7D0Vec :=
  mulVec_eq_of_check 18 1 t7BMasks t7D0CoordsMask t7D0Mask (by decide)

theorem t7_d0_ne_zero : t7D0Vec ≠ 0 :=
  bitVecZ2_ne_zero_of_check 18 t7D0Mask (by decide)

theorem t7_d0_mem_ker : t7D0Vec ∈ LinearMap.ker t7M.mulVecLin :=
  t7_M_mulVec_d0

theorem t7_ker_eq_range :
    LinearMap.ker t7M.mulVecLin = LinearMap.range t7B.mulVecLin :=
  t7Cert.ker_eq_range

theorem t7_ker_eq_span_d0 :
    LinearMap.ker t7M.mulVecLin = Submodule.span (ZMod 2) {t7D0Vec} :=
  t7Cert.ker_eq_span_d0 t7D0Vec t7_M_mulVec_d0 t7_d0_ne_zero

/-- **Unconditional kernel-verified `F_2`-dimension**: `dim_{F_2} ker(t7M) = 1`. -/
theorem t7_finrank_ker_eq :
    Module.finrank (ZMod 2) (LinearMap.ker t7M.mulVecLin) = 1 :=
  t7Cert.finrank_ker_eq

section SelmerBoundT7
attribute [local instance] instZMod2Selmer2 instZMod2SUnitQuot2

/-- **Composition theorem (`t = 7`, `h_{K_7} = 1`, `GRH = 0`)**:
`selEquiv` is supplied by `Wall2SelmerSExactSeq.selmerSTwoEquivOfOddClassNumber`
using `C_7 = t_7 (Branch B), h_{K_7} = 1 (odd), bnfcertify=1 (drafts/c7_selmer_export.gp)`. -/
theorem t7_dim_selmer2_le
    (S : Set (HeightOneSpectrum (𝓞 (Kt 7))))
    (selEquiv : (S.unit (Kt 7) ⧸ (powMonoidHom 2 : S.unit (Kt 7) →* S.unit (Kt 7)).range) ≃* (Kt 7)⟮S, 2⟯)
    (sunitCoords :
      Additive (S.unit (Kt 7) ⧸ (powMonoidHom 2 : S.unit (Kt 7) →* S.unit (Kt 7)).range) ≃ₗ[ZMod 2] (Fin 18 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 7)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2,
      t7M.mulVec (sunitCoords (Additive.ofMul (selEquiv.symm (Additive.toMul x)))) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 1 :=
  t7Cert.finrank_selmer2_le_of_selEquiv S selEquiv sunitCoords Sel2 hlocal

theorem t7_finrank_selmer2_le_of_coords
    (S : Set (HeightOneSpectrum (𝓞 (Kt 7))))
    (coords : Additive ((Kt 7)⟮S, 2⟯) ≃ₗ[ZMod 2] (Fin 18 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 7)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2, t7M.mulVec (coords x) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 1 :=
  t7Cert.finrank_selmer2_le_of_coords S coords Sel2 hlocal

end SelmerBoundT7

/-! #### `t = 8` (`n = 28`, `r = 3`, `S_fin = [2, 3, 107, 6357811, 7446626992967]`) -/
/-- Row masks of the `28 × 28` `ZMod 2` local Selmer matrix from `drafts/t8_selmer_fast_v3.json`
(`h_{K_8} = 1 (odd), bnfcertify=1 (drafts/pari_20261219_t8_certify.log)`).
`rowLabels = ['norm_sign', 'norm_2', 'norm_3', 'norm_107', 'norm_6357811', 'norm_7446626992967', 'loc2_1', 'loc2_2', 'loc2_3', 'loc2_4', 'loc2_5', 'loc2_6', 'loc2_7', 'loc3_1', 'loc3_2', 'loc3_3', 'loc3_4', 'loc3_5', 'loc107_1', 'loc107_2', 'loc107_3', 'loc6357811_1', 'loc6357811_2', 'loc6357811_3', 'loc7446626992967_1', 'loc7446626992967_2', 'loc7446626992967_3', 'loc7446626992967_4']`. -/
def t8MMasks : List ℕ :=
  [39810671, 256, 512, 491520,
   1572864, 192937984, 166128640, 225346642,
   16123122, 236874912, 156068082, 163743858,
   102501568, 27648, 13824, 14848,
   7680, 30720, 425984, 32768,
   196608, 6291456, 5242880, 6815744,
   159383552, 201326592, 184549376, 218103808]

/-- Row masks of the `28 × 3` kernel basis matrix `B` from `drafts/t8_selmer_fast_v3.json`. -/
def t8BMasks : List ℕ :=
  [7, 4, 1, 2, 4, 0, 0, 0, 0, 0, 0, 0,
   0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
   0, 0, 0, 0]

/-- Row masks of the `3 × 28` left inverse matrix `L` from `drafts/t8_selmer_fast_v3.json`. -/
def t8LMasks : List ℕ :=
  [4, 7,
   2]

/-- Row masks of the `28 × 28` projection complement matrix `P` from `drafts/t8_selmer_fast_v3.json`. -/
def t8PMasks : List ℕ :=
  [0, 0, 0, 2765957,
   4185268, 108849944, 107756208, 72673640,
   2, 4, 253956, 204804,
   114692, 155652, 163844, 524288,
   262152, 1310728, 1572872, 5506368,
   5506384, 3409232, 1312080, 67108896,
   69206976, 2367584, 33825696, 271264]

/-- Bitmask of distinguished kernel vector `d0` (`d0Coords = [1, 0, 1]`) for `t = 8`. -/
def t8D0Mask : ℕ := 22
def t8D0CoordsMask : ℕ := 5

def t8M : Matrix (Fin 28) (Fin 28) (ZMod 2) := matOfRowMasks 28 28 t8MMasks
def t8B : Matrix (Fin 28) (Fin 3) (ZMod 2) := matOfRowMasks 28 3 t8BMasks
def t8L : Matrix (Fin 3) (Fin 28) (ZMod 2) := matOfRowMasks 3 28 t8LMasks
def t8P : Matrix (Fin 28) (Fin 28) (ZMod 2) := matOfRowMasks 28 28 t8PMasks
def t8D0Vec : Fin 28 → ZMod 2 := bitVecZ2 28 t8D0Mask
def t8D0CoordsVec : Fin 3 → ZMod 2 := bitVecZ2 3 t8D0CoordsMask

/-- Kernel-verified `ZMod 2` Selmer matrix certificate for `t = 8` (pure `decide`, zero `native_decide`). -/
def t8Cert : SelmerCert 28 28 3 :=
  SelmerCert.ofBitmasks t8MMasks t8BMasks t8LMasks t8PMasks
    (by decide) (by decide) (by decide)

theorem t8_M_mul_B : t8M * t8B = 0 := t8Cert.hMB
theorem t8_L_mul_B : t8L * t8B = 1 := t8Cert.hLB
theorem t8_BL_add_PM : t8B * t8L + t8P * t8M = 1 := t8Cert.hBLPM

theorem t8_M_mulVec_d0 : t8M.mulVec t8D0Vec = 0 :=
  mulVec_eq_zero_of_check 28 28 t8MMasks t8D0Mask (by decide)

theorem t8_B_mulVec_d0Coords : t8B.mulVec t8D0CoordsVec = t8D0Vec :=
  mulVec_eq_of_check 28 3 t8BMasks t8D0CoordsMask t8D0Mask (by decide)

theorem t8_d0_ne_zero : t8D0Vec ≠ 0 :=
  bitVecZ2_ne_zero_of_check 28 t8D0Mask (by decide)

theorem t8_d0_mem_ker : t8D0Vec ∈ LinearMap.ker t8M.mulVecLin :=
  t8_M_mulVec_d0

theorem t8_ker_eq_range :
    LinearMap.ker t8M.mulVecLin = LinearMap.range t8B.mulVecLin :=
  t8Cert.ker_eq_range

/-- **Unconditional kernel-verified `F_2`-dimension**: `dim_{F_2} ker(t8M) = 3`. -/
theorem t8_finrank_ker_eq :
    Module.finrank (ZMod 2) (LinearMap.ker t8M.mulVecLin) = 3 :=
  t8Cert.finrank_ker_eq

section SelmerBoundT8
attribute [local instance] instZMod2Selmer2 instZMod2SUnitQuot2

/-- **Composition theorem (`t = 8`, `h_{K_8} = 1`, `GRH = 0`)**:
`selEquiv` is supplied by `Wall2SelmerSExactSeq.selmerSTwoEquivOfOddClassNumber`
using `h_{K_8} = 1 (odd), bnfcertify=1 (drafts/pari_20261219_t8_certify.log)`. -/
theorem t8_dim_selmer2_le
    (S : Set (HeightOneSpectrum (𝓞 (Kt 8))))
    (selEquiv : (S.unit (Kt 8) ⧸ (powMonoidHom 2 : S.unit (Kt 8) →* S.unit (Kt 8)).range) ≃* (Kt 8)⟮S, 2⟯)
    (sunitCoords :
      Additive (S.unit (Kt 8) ⧸ (powMonoidHom 2 : S.unit (Kt 8) →* S.unit (Kt 8)).range) ≃ₗ[ZMod 2] (Fin 28 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 8)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2,
      t8M.mulVec (sunitCoords (Additive.ofMul (selEquiv.symm (Additive.toMul x)))) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 3 :=
  t8Cert.finrank_selmer2_le_of_selEquiv S selEquiv sunitCoords Sel2 hlocal

theorem t8_finrank_selmer2_le_of_coords
    (S : Set (HeightOneSpectrum (𝓞 (Kt 8))))
    (coords : Additive ((Kt 8)⟮S, 2⟯) ≃ₗ[ZMod 2] (Fin 28 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 8)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2, t8M.mulVec (coords x) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 3 :=
  t8Cert.finrank_selmer2_le_of_coords S coords Sel2 hlocal

end SelmerBoundT8

/-! #### `t = 9` (`n = 32`, `r = 4`, `S_fin = [2, 3, 71, 131, 9311, 32939, 548201]`) -/
/-- Row masks of the `32 × 32` `ZMod 2` local Selmer matrix from `drafts/t9_selmer_fast_v3.json`
(`h_{K_9} = 2 (clgp=[2]), bnfcertify=1 (drafts/t9_certify_gha_50854840015_slot.log), Cl_S(K_9)[2] = 0 (kerPsiDim = 0)`).
`rowLabels = ['norm_sign', 'norm_2', 'norm_3', 'norm_71', 'norm_131', 'norm_9311', 'norm_32939', 'norm_548201', 'loc2_1', 'loc2_2', 'loc2_3', 'loc2_4', 'loc2_5', 'loc2_6', 'loc2_7', 'loc2_8', 'loc3_1', 'loc71_1', 'loc71_2', 'loc71_3', 'loc131_1', 'loc131_2', 'loc131_3', 'loc131_4', 'loc131_5', 'loc9311_1', 'loc9311_2', 'loc9311_3', 'loc32939_1', 'loc548201_1', 'loc548201_2', 'loc548201_3']`. -/
def t9MMasks : List ℕ :=
  [2951071511, 512, 3072, 36864,
   2818048, 12582912, 201326592, 4026531840,
   2978787328, 2298770918, 1644971270, 356599046,
   3005202432, 2756485120, 3251119494, 320303392,
   1024, 53248, 45056, 28672,
   2621440, 3538944, 393216, 1376256,
   3080192, 4194304, 41943040, 25165824,
   67108864, 268435456, 1879048192, 3221225472]

/-- Row masks of the `32 × 4` kernel basis matrix `B` from `drafts/t9_selmer_fast_v3.json`. -/
def t9BMasks : List ℕ :=
  [4, 9, 1, 2, 4, 8, 8, 0, 8, 0, 0, 0,
   0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
   0, 0, 0, 0, 0, 0, 0, 0]

/-- Row masks of the `4 × 32` left inverse matrix `L` from `drafts/t9_selmer_fast_v3.json`. -/
def t9LMasks : List ℕ :=
  [4, 8,
   1, 6]

/-- Row masks of the `32 × 32` projection complement matrix `P` from `drafts/t9_selmer_fast_v3.json`. -/
def t9PMasks : List ℕ :=
  [0, 0, 0, 0,
   416421963, 273914168, 140237520, 442791216,
   56437032, 2, 65536, 65540,
   917504, 262152, 131080, 917512,
   22020096, 20971536, 16777232, 10485776,
   13631504, 11534352, 33554432, 33554464,
   167772192, 46666016, 268435456, 268435520,
   437133568, 160578944, 161743232, 439885184]

/-- Bitmask of distinguished kernel vector `d0` (`d0Coords = [1, 0, 0, 1]`) for `t = 9`. -/
def t9D0Mask : ℕ := 356
def t9D0CoordsMask : ℕ := 9

def t9M : Matrix (Fin 32) (Fin 32) (ZMod 2) := matOfRowMasks 32 32 t9MMasks
def t9B : Matrix (Fin 32) (Fin 4) (ZMod 2) := matOfRowMasks 32 4 t9BMasks
def t9L : Matrix (Fin 4) (Fin 32) (ZMod 2) := matOfRowMasks 4 32 t9LMasks
def t9P : Matrix (Fin 32) (Fin 32) (ZMod 2) := matOfRowMasks 32 32 t9PMasks
def t9D0Vec : Fin 32 → ZMod 2 := bitVecZ2 32 t9D0Mask
def t9D0CoordsVec : Fin 4 → ZMod 2 := bitVecZ2 4 t9D0CoordsMask

/-- Kernel-verified `ZMod 2` Selmer matrix certificate for `t = 9` (pure `decide`, zero `native_decide`). -/
def t9Cert : SelmerCert 32 32 4 :=
  SelmerCert.ofBitmasks t9MMasks t9BMasks t9LMasks t9PMasks
    (by decide) (by decide) (by decide)

theorem t9_M_mul_B : t9M * t9B = 0 := t9Cert.hMB
theorem t9_L_mul_B : t9L * t9B = 1 := t9Cert.hLB
theorem t9_BL_add_PM : t9B * t9L + t9P * t9M = 1 := t9Cert.hBLPM

theorem t9_M_mulVec_d0 : t9M.mulVec t9D0Vec = 0 :=
  mulVec_eq_zero_of_check 32 32 t9MMasks t9D0Mask (by decide)

theorem t9_B_mulVec_d0Coords : t9B.mulVec t9D0CoordsVec = t9D0Vec :=
  mulVec_eq_of_check 32 4 t9BMasks t9D0CoordsMask t9D0Mask (by decide)

theorem t9_d0_ne_zero : t9D0Vec ≠ 0 :=
  bitVecZ2_ne_zero_of_check 32 t9D0Mask (by decide)

theorem t9_d0_mem_ker : t9D0Vec ∈ LinearMap.ker t9M.mulVecLin :=
  t9_M_mulVec_d0

theorem t9_ker_eq_range :
    LinearMap.ker t9M.mulVecLin = LinearMap.range t9B.mulVecLin :=
  t9Cert.ker_eq_range

/-- **Unconditional kernel-verified `F_2`-dimension**: `dim_{F_2} ker(t9M) = 4`. -/
theorem t9_finrank_ker_eq :
    Module.finrank (ZMod 2) (LinearMap.ker t9M.mulVecLin) = 4 :=
  t9Cert.finrank_ker_eq

section SelmerBoundT9
attribute [local instance] instZMod2Selmer2 instZMod2SUnitQuot2

/-- **Composition theorem (`t = 9`, `h_{K_9} = 2`, `Cl_S(K_9)[2] = 0`, `GRH = 0`)**:
Note that `K_9` has class group `C_2` (`bnfcertify = 1` in
`drafts/t9_certify_gha_50854840015_slot.log`), so `selEquiv` comes from
`Odd (Nat.card (ClassGroup (S.integer (Kt 9))))` / `Cl_S(K_9)[2] = 0` (`kerPsiDim = 0`),
not from `Odd (NumberField.classNumber (Kt 9))`. -/
theorem t9_dim_selmer2_le
    (S : Set (HeightOneSpectrum (𝓞 (Kt 9))))
    (selEquiv : (S.unit (Kt 9) ⧸ (powMonoidHom 2 : S.unit (Kt 9) →* S.unit (Kt 9)).range) ≃* (Kt 9)⟮S, 2⟯)
    (sunitCoords :
      Additive (S.unit (Kt 9) ⧸ (powMonoidHom 2 : S.unit (Kt 9) →* S.unit (Kt 9)).range) ≃ₗ[ZMod 2] (Fin 32 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 9)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2,
      t9M.mulVec (sunitCoords (Additive.ofMul (selEquiv.symm (Additive.toMul x)))) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 4 :=
  t9Cert.finrank_selmer2_le_of_selEquiv S selEquiv sunitCoords Sel2 hlocal

theorem t9_finrank_selmer2_le_of_coords
    (S : Set (HeightOneSpectrum (𝓞 (Kt 9))))
    (coords : Additive ((Kt 9)⟮S, 2⟯) ≃ₗ[ZMod 2] (Fin 32 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 9)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2, t9M.mulVec (coords x) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 4 :=
  t9Cert.finrank_selmer2_le_of_coords S coords Sel2 hlocal

end SelmerBoundT9

/-! #### `t = 10` (`n = 39`, `r = 2`, `S_fin = [2, 3, 3253, 346501, 17594986063, 58665747109]`) -/
/-- Row masks of the `39 × 39` `ZMod 2` local Selmer matrix from `drafts/t10_selmer_fast_v3.json`
(`h_{K_10} = 1 (odd), GHA Phase 1 bnfcertify closed 32/32`).
`rowLabels = ['norm_sign', 'norm_2', 'norm_3', 'norm_3253', 'norm_346501', 'norm_17594986063', 'norm_58665747109', 'loc2_1', 'loc2_2', 'loc2_3', 'loc2_4', 'loc2_5', 'loc2_6', 'loc2_7', 'loc2_8', 'loc2_9', 'loc3_1', 'loc3_2', 'loc3_3', 'loc3_4', 'loc3_5', 'loc3253_1', 'loc3253_2', 'loc3253_3', 'loc346501_1', 'loc346501_2', 'loc346501_3', 'loc346501_4', 'loc346501_5', 'loc346501_6', 'loc346501_7', 'loc346501_8', 'loc17594986063_1', 'loc17594986063_2', 'loc17594986063_3', 'loc58665747109_1', 'loc58665747109_2', 'loc58665747109_3', 'loc58665747109_4']`. -/
def t10MMasks : List ℕ :=
  [297309372529, 1024, 2048, 1966080,
   937426944, 16106127360, 395136991232, 87619141632,
   381458448718, 193835860986, 15127552646, 210869289204,
   487592165930, 398028833490, 8094253224, 251685404782,
   110592, 88064, 47104, 92160,
   116736, 131072, 1572864, 1310720,
   645922816, 966787072, 421527552, 706740224,
   216006656, 629145600, 721420288, 65011712,
   1073741824, 12884901888, 7516192768, 85899345920,
   206158430208, 326417514496, 292057776128]

/-- Row masks of the `39 × 2` kernel basis matrix `B` from `drafts/t10_selmer_fast_v3.json`. -/
def t10BMasks : List ℕ :=
  [1, 3, 0, 0, 2, 1, 2, 1, 1, 2, 0, 0,
   0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
   0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
   0, 0, 0]

/-- Row masks of the `2 × 39` left inverse matrix `L` from `drafts/t10_selmer_fast_v3.json`. -/
def t10LMasks : List ℕ :=
  [1, 3]

/-- Row masks of the `39 × 39` projection complement matrix `P` from `drafts/t10_selmer_fast_v3.json`. -/
def t10PMasks : List ℕ :=
  [0, 0, 281641262048, 70478490736,
   346179745969, 23128686481, 82696800013, 73144833013,
   348823305765, 348063468593, 2, 4,
   1835012, 1441796, 1769476, 917508,
   327684, 2097152, 6291464, 10485768,
   14680072, 3271557136, 419430400, 2063597584,
   2332033040, 2852126736, 2902458384, 469762064,
   1342177296, 2097152016, 4294967296, 12884901920,
   25769803808, 17179869216, 74714763200, 345283022592,
   70405115712, 1685638976, 349592670144]

/-- Bitmask of distinguished kernel vector `d0` (`d0Coords = [1, 1]`) for `t = 10`. -/
def t10D0Mask : ℕ := 1009
def t10D0CoordsMask : ℕ := 3

def t10M : Matrix (Fin 39) (Fin 39) (ZMod 2) := matOfRowMasks 39 39 t10MMasks
def t10B : Matrix (Fin 39) (Fin 2) (ZMod 2) := matOfRowMasks 39 2 t10BMasks
def t10L : Matrix (Fin 2) (Fin 39) (ZMod 2) := matOfRowMasks 2 39 t10LMasks
def t10P : Matrix (Fin 39) (Fin 39) (ZMod 2) := matOfRowMasks 39 39 t10PMasks
def t10D0Vec : Fin 39 → ZMod 2 := bitVecZ2 39 t10D0Mask
def t10D0CoordsVec : Fin 2 → ZMod 2 := bitVecZ2 2 t10D0CoordsMask

/-- Kernel-verified `ZMod 2` Selmer matrix certificate for `t = 10` (pure `decide`, zero `native_decide`). -/
def t10Cert : SelmerCert 39 39 2 :=
  SelmerCert.ofBitmasks t10MMasks t10BMasks t10LMasks t10PMasks
    (by decide) (by decide) (by decide)

theorem t10_M_mul_B : t10M * t10B = 0 := t10Cert.hMB
theorem t10_L_mul_B : t10L * t10B = 1 := t10Cert.hLB
theorem t10_BL_add_PM : t10B * t10L + t10P * t10M = 1 := t10Cert.hBLPM

theorem t10_B_mulVec_d0Coords : t10B.mulVec t10D0CoordsVec = t10D0Vec :=
  mulVec_eq_of_check 39 2 t10BMasks t10D0CoordsMask t10D0Mask (by decide)

theorem t10_M_mulVec_d0 : t10M.mulVec t10D0Vec = 0 := by
  rw [← t10_B_mulVec_d0Coords]
  exact t10Cert.M_mulVec_B t10D0CoordsVec

theorem t10_d0_ne_zero : t10D0Vec ≠ 0 :=
  bitVecZ2_ne_zero_of_check 39 t10D0Mask (by decide)

theorem t10_d0_mem_ker : t10D0Vec ∈ LinearMap.ker t10M.mulVecLin :=
  t10_M_mulVec_d0

theorem t10_ker_eq_range :
    LinearMap.ker t10M.mulVecLin = LinearMap.range t10B.mulVecLin :=
  t10Cert.ker_eq_range

/-- **Unconditional kernel-verified `F_2`-dimension**: `dim_{F_2} ker(t10M) = 2`. -/
theorem t10_finrank_ker_eq :
    Module.finrank (ZMod 2) (LinearMap.ker t10M.mulVecLin) = 2 :=
  t10Cert.finrank_ker_eq

section SelmerBoundT10
attribute [local instance] instZMod2Selmer2 instZMod2SUnitQuot2

/-- **Composition theorem (`t = 10`, `h_{K_10} = 1`, `GRH = 0`)**:
`selEquiv` is supplied by `Wall2SelmerSExactSeq.selmerSTwoEquivOfOddClassNumber`
using `h_{K_10} = 1 (odd), GHA Phase 1 bnfcertify closed 32/32`. -/
theorem t10_dim_selmer2_le
    (S : Set (HeightOneSpectrum (𝓞 (Kt 10))))
    (selEquiv : (S.unit (Kt 10) ⧸ (powMonoidHom 2 : S.unit (Kt 10) →* S.unit (Kt 10)).range) ≃* (Kt 10)⟮S, 2⟯)
    (sunitCoords :
      Additive (S.unit (Kt 10) ⧸ (powMonoidHom 2 : S.unit (Kt 10) →* S.unit (Kt 10)).range) ≃ₗ[ZMod 2] (Fin 39 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 10)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2,
      t10M.mulVec (sunitCoords (Additive.ofMul (selEquiv.symm (Additive.toMul x)))) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 2 :=
  t10Cert.finrank_selmer2_le_of_selEquiv S selEquiv sunitCoords Sel2 hlocal

theorem t10_finrank_selmer2_le_of_coords
    (S : Set (HeightOneSpectrum (𝓞 (Kt 10))))
    (coords : Additive ((Kt 10)⟮S, 2⟯) ≃ₗ[ZMod 2] (Fin 39 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive ((Kt 10)⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2, t10M.mulVec (coords x) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 2 :=
  t10Cert.finrank_selmer2_le_of_coords S coords Sel2 hlocal

end SelmerBoundT10
/-! ### Section 5: Axiom audit -/

#print axioms gPoly_irreducible_rat
#print axioms SelmerCert.finrank_ker_eq
#print axioms SelmerCert.finrank_selmer2_le_of_selEquiv

#print axioms t4_finrank_ker_eq
#print axioms t4_ker_eq_span_d0
#print axioms t4_dim_selmer2_le
#print axioms t5_finrank_ker_eq
#print axioms t5_dim_selmer2_le
#print axioms t6_finrank_ker_eq
#print axioms t6_dim_selmer2_le
#print axioms t7_finrank_ker_eq
#print axioms t7_ker_eq_span_d0
#print axioms t7_dim_selmer2_le
#print axioms t8_finrank_ker_eq
#print axioms t8_dim_selmer2_le
#print axioms t9_finrank_ker_eq
#print axioms t9_dim_selmer2_le
#print axioms t10_finrank_ker_eq
#print axioms t10_dim_selmer2_le

end Wall2Grh0T4T10SelmerCerts
