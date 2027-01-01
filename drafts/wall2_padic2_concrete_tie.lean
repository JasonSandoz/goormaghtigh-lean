/-
  Wall 2: Concrete 2-adic `ℚ_2(z)` arithmetic, contraction Hensel square theorem,
  exact `U_1 / U_1^2 ≅ (ZMod 2)^(2t)` basis equivalence, 4-class `C_t(ℚ_2)` image
  theorem, and concrete `P2LocalTie` instantiation (`namespace Wall2Padic2ConcreteTie`).

  Standalone Mathlib-only Lean 4 (zero `drafts.*` imports, zero `OAI` imports,
  zero `sorry`, zero `native_decide`, standard axioms only).

  Scope / honesty note:
  - Fully proved here for ALL `t ≥ 2` (`n = 2t - 1`):
    1. Totally ramified `2`-adic arithmetic for any root `z` of
       `g_{2t}(X) = X^{2t-1} + 4 ∑_{i=0}^{2t-2} X^i` (`v(2) = 2t-1`, `v(z) = 2`,
       uniformizer `π = 2 / z^{t-1}` with `v(π) = 1`, `π^{2t-1} = 2 * u_π` with
       `v(u_π) = 0`, exact valuations of `d0`, `1 - 2z`, `5 * (1 - 4/z)`).
    2. Contraction Hensel square theorem in any complete ultrametric normed
       commutative ring (`‖y‖ ≤ r < 1 ⇒ ∃ s, (1 + 2s)^2 = 1 + 4y`), plus the
       concrete `PadicInt 2` corollary `1 + 8 * ℤ_[2] ⊆ (ℤ_[2]ˣ)^2` and the
       exact `v(u - 1) ≥ 4t - 1` valuation threshold (`henselSubgroup ≤ U_1^2`).
    3. Exact basis isomorphism `U_1 / U_1^2 ≃* Multiplicative (Fin (2t) → ZMod 2)`
       for basis `{1 + π, 1 + π^3, ..., 1 + π^{2n-1}, 5}`, giving a concrete
       square-killing homomorphism `sig2Concrete : Lˣ →* Multiplicative (Fin (2t) → ZMod 2)`.
    4. Exact 4-class `C_t(ℚ_2)` local image theorem:
       - `disk 0`, `4 ∣ y` ⇒ class of `d0`
       - `disk 0`, `y ≡ 2 mod 4` ⇒ class of `d0 * (1 - 2z)`
       - `∞`, `k ≥ 4` even (`v_2(y) = -k`) ⇒ class of `1`
       - `∞`, `k = 2` (`v_2(y) = -2`) ⇒ class of `5 * (1 - 4/z)`
       plus `mkP2LocalTie_of_q2_basis` and `mkP2LocalTie_concrete` constructing
       `P2LocalTie` (mirrored verbatim from `drafts/wall2_descent_pipeline.lean`).
  - Remaining global obligations NOT proved in this file (for slices `t = 3..19`):
    verifying the concrete global `β_j` coordinates of `K_t` embedded into
    `ℚ_2(z)` match each `colSigs` table in `drafts/fake_selmer_p2_certs.lean`,
    and removing `GRH = 1` on `t = 12, 14..18`.
-/

import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Field.ZMod
import Mathlib.Algebra.Group.Subgroup.Basic
import Mathlib.Algebra.Polynomial.BigOperators
import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Analysis.Normed.Group.Ultra
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Data.Finset.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.ZMod.Basic
import Mathlib.NumberTheory.Padics.PadicIntegers
import Mathlib.RingTheory.Valuation.Basic
import Mathlib.Tactic.Group
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

namespace Wall2Padic2ConcreteTie

open scoped BigOperators
open Polynomial

/-! ### Part 1: Concrete totally ramified `2`-adic arithmetic -/

/-- The Wall-2 defining polynomial `g_{2t}(X) = X^{2t-1} + 4 ∑_{i=0}^{2t-2} X^i ∈ ℤ[X]`. -/
noncomputable def gPoly (t : ℕ) : Polynomial ℤ :=
  X ^ (2 * t - 1) + 4 * ∑ i ∈ Finset.range (2 * t - 1), X ^ i

/-- Expanded evaluation of `gPoly t` in any field `L`. -/
theorem gPoly_eval₂_eq {L : Type*} [Field L] (t : ℕ) (z : L) :
    (gPoly t).eval₂ (Int.castRingHom L) z =
      z ^ (2 * t - 1) + 4 * ∑ i ∈ Finset.range (2 * t - 1), z ^ i := by
  unfold gPoly
  simp [Polynomial.eval₂_add, Polynomial.eval₂_mul, Polynomial.eval₂_pow,
    Polynomial.eval₂_X, Polynomial.eval₂_finsetSum, Polynomial.eval₂_ofNat]

/-- The geometric sum `∑_{i=0}^{2t-2} z^i`. -/
def geom {L : Type*} [Field L] (t : ℕ) (z : L) : L :=
  ∑ i ∈ Finset.range (2 * t - 1), z ^ i

/-- The totally ramified uniformizer `π = 2 / z^{t-1}`. -/
def pi {L : Type*} [Field L] (t : ℕ) (z : L) : L :=
  (2 : L) / z ^ (t - 1)

/-- The unit ratio `u_π = 2^{2t-2} / z^{(t-1)(2t-1)}` satisfying `π^{2t-1} = 2 * u_π`. -/
def piUnit {L : Type*} [Field L] (t : ℕ) (z : L) : L :=
  (2 : L) ^ (2 * t - 2) / z ^ ((t - 1) * (2 * t - 1))

/-- Base-point representative `d0 = (∑_{i=0}^{2t-2} z^i)⁻¹`. -/
def d0El {L : Type*} [Field L] (t : ℕ) (z : L) : L :=
  (geom t z)⁻¹

/-- Point-level descent element `δ(a, b) = (-z) * b * (b - a * z)`. -/
def descentElem {L : Type*} [Field L] (z a b : L) : L :=
  (-z) * b * (b - a * z)

/-- `z^{2t-1} = -4 ∑_{i=0}^{2t-2} z^i`. -/
theorem z_pow_eq_neg_four_geom {L : Type*} [Field L] {t : ℕ} {z : L}
    (hroot : (gPoly t).eval₂ (Int.castRingHom L) z = 0) :
    z ^ (2 * t - 1) = -(4 * geom t z) := by
  rw [gPoly_eval₂_eq] at hroot
  change z ^ (2 * t - 1) + 4 * geom t z = 0 at hroot
  linear_combination hroot

/-- `(z - 1) * z^{2t-1} = -4 * (z^{2t-1} - 1)`. -/
theorem z_geom_identity {L : Type*} [Field L] {t : ℕ} {z : L}
    (hroot : (gPoly t).eval₂ (Int.castRingHom L) z = 0) :
    (z - 1) * z ^ (2 * t - 1) = -4 * (z ^ (2 * t - 1) - 1) := by
  have hz : z ^ (2 * t - 1) = -(4 * geom t z) := z_pow_eq_neg_four_geom hroot
  have hgs : (z - 1) * geom t z = z ^ (2 * t - 1) - 1 := by
    unfold geom
    rw [mul_comm]
    exact geom_sum_mul z (2 * t - 1)
  calc (z - 1) * z ^ (2 * t - 1)
      = (z - 1) * (-(4 * geom t z)) := by rw [hz]
    _ = -4 * ((z - 1) * geom t z) := by ring
    _ = -4 * (z ^ (2 * t - 1) - 1) := by rw [hgs]

/-- Equivalent form `z^{2t-1} * (z + 3) = 4`. -/
theorem z_pow_mul_z_add_three {L : Type*} [Field L] {t : ℕ} {z : L}
    (hroot : (gPoly t).eval₂ (Int.castRingHom L) z = 0) :
    z ^ (2 * t - 1) * (z + 3) = 4 := by
  have h := z_geom_identity hroot
  linear_combination h

/-- `1 - 4 / z = 5 + 4 * ∑_{i=1}^{2t-3} z^i + z^{2t-2}` (explaining why the constant
    term of `5 * (1 - 4 / z)` is `25 ≡ 1 mod 8`). -/
theorem one_sub_four_div_z_eq {L : Type*} [Field L] {t : ℕ} (ht : 2 ≤ t) {z : L}
    (hz : z ≠ 0) (hroot : (gPoly t).eval₂ (Int.castRingHom L) z = 0) :
    1 - (4 : L) / z = 5 + 4 * (∑ i ∈ Finset.range (2 * t - 3), z ^ (i + 1)) + z ^ (2 * t - 2) := by
  have hpow := z_pow_eq_neg_four_geom hroot
  have h1 : 2 * t - 1 = (2 * t - 2) + 1 := by omega
  have h2 : 2 * t - 2 = (2 * t - 3) + 1 := by omega
  have hgeom_split : geom t z = 1 + z * (1 + ∑ i ∈ Finset.range (2 * t - 3), z ^ (i + 1)) := by
    unfold geom
    rw [h1, Finset.sum_range_succ', h2, Finset.sum_range_succ', pow_zero, pow_one, mul_add, mul_one,
        Finset.mul_sum]
    have hsum : ∑ i ∈ Finset.range (2 * t - 3), z ^ (i + 1 + 1) =
        ∑ i ∈ Finset.range (2 * t - 3), z * z ^ (i + 1) :=
      Finset.sum_congr rfl fun i _ => pow_succ' z (i + 1)
    rw [hsum]
    ring
  rw [h1, pow_succ', hgeom_split] at hpow
  field_simp [hz]
  linear_combination -hpow

/-! #### Valuation helpers for `AddValuation L (WithTop ℤ)` -/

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
    intro h0
    rw [h0, v.map_zero] at hx
    exact WithTop.coe_ne_top hx.symm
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

private theorem addValuation_four {L : Type*} [Field L]
    (v : AddValuation L (WithTop ℤ)) {e : ℤ} (hv2 : v (2 : L) = (e : WithTop ℤ)) :
    v (4 : L) = ((2 * e : ℤ) : WithTop ℤ) := by
  have h4 : (4 : L) = (2 : L) * (2 : L) := by norm_num
  rw [h4, v.map_mul, hv2, ← WithTop.coe_add]
  congr 1
  ring

private theorem addValuation_eight {L : Type*} [Field L]
    (v : AddValuation L (WithTop ℤ)) {e : ℤ} (hv2 : v (2 : L) = (e : WithTop ℤ)) :
    v (8 : L) = ((3 * e : ℤ) : WithTop ℤ) := by
  have h8 : (8 : L) = (2 : L) * (4 : L) := by norm_num
  rw [h8, v.map_mul, hv2, addValuation_four v hv2, ← WithTop.coe_add]
  congr 1
  ring

private theorem addValuation_eq_zero_of_sub_one_pos {L : Type*} [Field L]
    (v : AddValuation L (WithTop ℤ)) {x : L} (h : (0 : WithTop ℤ) < v (x - 1)) :
    v x = 0 := by
  have h1 : x = 1 + (x - 1) := by ring
  rw [h1, v.map_add_eq_of_lt_left (by simpa [v.map_one] using h), v.map_one]

private theorem addValuation_sub_eq_left {L : Type*} [Field L]
    (v : AddValuation L (WithTop ℤ)) {a b : L} (h : v a < v b) :
    v (a - b) = v a := by
  rw [sub_eq_add_neg, v.map_add_eq_of_lt_left (by rwa [v.map_neg])]

private theorem addValuation_sub_eq_right {L : Type*} [Field L]
    (v : AddValuation L (WithTop ℤ)) {a b : L} (h : v b < v a) :
    v (a - b) = v b := by
  rw [sub_eq_add_neg, add_comm, v.map_add_eq_of_lt_left (by rwa [v.map_neg]), v.map_neg]

private theorem ne_zero_of_addValuation_coe {L : Type*} [Field L]
    (v : AddValuation L (WithTop ℤ)) {x : L} {k : ℤ} (h : v x = (k : WithTop ℤ)) :
    x ≠ 0 := by
  intro h0
  rw [h0, v.map_zero] at h
  exact WithTop.coe_ne_top h.symm

/-- For `t ≥ 2` and `v(2) = 2t - 1`, every root `z` of `gPoly t` has `v(z) = 2`. -/
theorem root_val_eq_two {L : Type*} [Field L] {t : ℕ} (ht : 2 ≤ t)
    (v : AddValuation L (WithTop ℤ))
    (hv2 : v (2 : L) = ((2 * t - 1 : ℤ) : WithTop ℤ))
    {z : L} (hroot : (gPoly t).eval₂ (Int.castRingHom L) z = 0) :
    v z = (2 : WithTop ℤ) := by
  set n := 2 * t - 1 with hn_def
  set e : ℤ := (2 * t - 1 : ℤ) with he_def
  have he_pos : 0 < e := by omega
  have hz_eq : z ^ n = -(4 * geom t z) := z_pow_eq_neg_four_geom hroot
  have hv4 : v (4 : L) = ((2 * e : ℤ) : WithTop ℤ) := addValuation_four v hv2
  have hz_ne : z ≠ 0 := by
    intro h0
    have hsum0 : geom t (0 : L) = 1 := by
      unfold geom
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
  have hvz_pos : 0 < vz := by
    by_contra hle
    push Not at hle
    have hsum_ge : (((n - 1 : ℤ) * vz : ℤ) : WithTop ℤ) ≤ v (geom t z) := by
      apply le_addValuation_finset_sum
      intro i hi
      have hi_lt : i < n := Finset.mem_range.mp hi
      rw [v.map_pow, ← hvz, nsmul_coe_withTop]
      exact_mod_cast (by nlinarith : (n - 1 : ℤ) * vz ≤ (i : ℤ) * vz)
    have hrhs_ge : ((2 * e + (n - 1 : ℤ) * vz : ℤ) : WithTop ℤ) ≤ v (-(4 * geom t z)) := by
      rw [v.map_neg, v.map_mul, hv4, WithTop.coe_add]
      exact add_le_add_right hsum_ge _
    have hlhs_eq : v (z ^ n) = (((n : ℤ) * vz : ℤ) : WithTop ℤ) := by
      rw [v.map_pow, ← hvz, nsmul_coe_withTop]
    rw [hz_eq] at hlhs_eq
    have hineq : ((2 * e + (n - 1 : ℤ) * vz : ℤ) : WithTop ℤ) ≤ (((n : ℤ) * vz : ℤ) : WithTop ℤ) :=
      hlhs_eq ▸ hrhs_ge
    have hineq' : 2 * e + (n - 1 : ℤ) * vz ≤ (n : ℤ) * vz := by exact_mod_cast hineq
    nlinarith
  have hsum_eq : geom t z = 1 + ∑ i ∈ Finset.range (n - 1), z ^ (i + 1) := by
    have hs := Finset.sum_range_succ' (fun i => z ^ i) (n - 1)
    rw [show n - 1 + 1 = n by omega] at hs
    simpa [geom, add_comm] using hs
  have htail_pos : (0 : WithTop ℤ) < v (∑ i ∈ Finset.range (n - 1), z ^ (i + 1)) := by
    apply addValuation_finset_sum_pos
    intro i _
    rw [v.map_pow, ← hvz, nsmul_coe_withTop]
    exact_mod_cast (mul_pos (by omega : (0 : ℤ) < ((i + 1 : ℕ) : ℤ)) hvz_pos)
  have hsum_val : v (geom t z) = 0 := by
    rw [hsum_eq, v.map_add_eq_of_lt_left (by simpa [v.map_one] using htail_pos), v.map_one]
  have heq_top : (((n : ℤ) * vz : ℤ) : WithTop ℤ) = ((2 * e : ℤ) : WithTop ℤ) := by
    have hlhs : v (z ^ n) = (((n : ℤ) * vz : ℤ) : WithTop ℤ) := by
      rw [v.map_pow, ← hvz, nsmul_coe_withTop]
    rw [← hlhs, hz_eq, v.map_neg, v.map_mul, hv4, hsum_val, add_zero]
  have hnat_cast : (n : ℤ) = e := by rw [hn_def, he_def]; omega
  have hmul_eq : e * vz = 2 * e := by
    have hmul' : (n : ℤ) * vz = 2 * e := WithTop.coe_inj.mp heq_top
    rw [hnat_cast] at hmul'
    exact hmul'
  have hvz2 : vz = 2 := by nlinarith
  rw [← hvz, hvz2]
  rfl

/-- `v(geom t z - 1) ≥ 2`. -/
theorem geom_sub_one_val_ge_two {L : Type*} [Field L] {t : ℕ} (ht : 2 ≤ t)
    (v : AddValuation L (WithTop ℤ))
    (hv2 : v (2 : L) = ((2 * t - 1 : ℤ) : WithTop ℤ))
    {z : L} (hroot : (gPoly t).eval₂ (Int.castRingHom L) z = 0) :
    (2 : WithTop ℤ) ≤ v (geom t z - 1) := by
  have hvz : v z = (2 : WithTop ℤ) := root_val_eq_two ht v hv2 hroot
  have hsub : geom t z - 1 = ∑ i ∈ Finset.range (2 * t - 2), z ^ (i + 1) := by
    unfold geom
    have h1 : 2 * t - 1 = (2 * t - 2) + 1 := by omega
    rw [h1, Finset.sum_range_succ']
    simp
  rw [hsub]
  apply le_addValuation_finset_sum
  intro i _
  rw [v.map_pow, hvz, show (2 : WithTop ℤ) = ((2 : ℤ) : WithTop ℤ) from rfl, nsmul_coe_withTop]
  exact_mod_cast (by omega : (2 : ℤ) ≤ ((i + 1 : ℕ) : ℤ) * 2)

/-- `v(geom t z) = 0`. -/
theorem geom_val_eq_zero {L : Type*} [Field L] {t : ℕ} (ht : 2 ≤ t)
    (v : AddValuation L (WithTop ℤ))
    (hv2 : v (2 : L) = ((2 * t - 1 : ℤ) : WithTop ℤ))
    {z : L} (hroot : (gPoly t).eval₂ (Int.castRingHom L) z = 0) :
    v (geom t z) = 0 :=
  addValuation_eq_zero_of_sub_one_pos v
    (lt_of_lt_of_le (by decide : (0 : WithTop ℤ) < 2) (geom_sub_one_val_ge_two ht v hv2 hroot))

/-- `v(π) = 1` for `π = 2 / z^{t-1}`. -/
theorem pi_val_eq_one {L : Type*} [Field L] {t : ℕ} (ht : 2 ≤ t)
    (v : AddValuation L (WithTop ℤ))
    (hv2 : v (2 : L) = ((2 * t - 1 : ℤ) : WithTop ℤ))
    {z : L} (hroot : (gPoly t).eval₂ (Int.castRingHom L) z = 0) :
    v (pi t z) = (1 : WithTop ℤ) := by
  have hvz : v z = ((2 : ℤ) : WithTop ℤ) := root_val_eq_two ht v hv2 hroot
  have hvzpow : v (z ^ (t - 1)) = ((((t - 1 : ℕ) : ℤ) * 2 : ℤ) : WithTop ℤ) := by
    rw [v.map_pow, hvz, nsmul_coe_withTop]
  unfold pi
  rw [addValuation_div_coe v hv2 hvzpow]
  congr 1
  omega

/-- `π^{2t-1} = 2 * u_π`. -/
theorem pi_pow_eq_two_mul_unit {L : Type*} [Field L] {t : ℕ} (ht : 2 ≤ t) (z : L) :
    (pi t z) ^ (2 * t - 1) = (2 : L) * piUnit t z := by
  unfold pi piUnit
  rw [div_pow, ← pow_mul, mul_div_assoc', ← pow_succ']
  congr 1
  rw [show (2 * t - 2) + 1 = 2 * t - 1 by omega]

/-- `v(u_π) = 0`. -/
theorem piUnit_val_eq_zero {L : Type*} [Field L] {t : ℕ} (ht : 2 ≤ t)
    (v : AddValuation L (WithTop ℤ))
    (hv2 : v (2 : L) = ((2 * t - 1 : ℤ) : WithTop ℤ))
    {z : L} (hroot : (gPoly t).eval₂ (Int.castRingHom L) z = 0) :
    v (piUnit t z) = 0 := by
  have hpow := pi_pow_eq_two_mul_unit ht z
  have hvpi : v (pi t z) = ((1 : ℤ) : WithTop ℤ) := pi_val_eq_one ht v hv2 hroot
  have hlhs : v ((pi t z) ^ (2 * t - 1)) = ((2 * t - 1 : ℤ) : WithTop ℤ) := by
    rw [v.map_pow, hvpi, nsmul_coe_withTop]
    congr 1
    omega
  rw [hpow, v.map_mul, hv2] at hlhs
  have hne : v (piUnit t z) ≠ ⊤ := by
    intro htop
    rw [htop, WithTop.add_top] at hlhs
    exact WithTop.coe_ne_top hlhs.symm
  obtain ⟨m, hm⟩ := WithTop.ne_top_iff_exists.mp hne
  rw [← hm, ← WithTop.coe_add] at hlhs
  have hm0 : (2 * t - 1 : ℤ) + m = 2 * t - 1 := by exact_mod_cast hlhs
  rw [← hm]
  have : m = 0 := by omega
  simp [this]

/-- `π^2 = -z / geom t z`. -/
theorem pi_sq_eq_neg_z_div_geom {L : Type*} [Field L] {t : ℕ} (ht : 2 ≤ t)
    {z : L} (hz : z ≠ 0) (hg : geom t z ≠ 0)
    (hroot : (gPoly t).eval₂ (Int.castRingHom L) z = 0) :
    (pi t z) ^ 2 = (-z) / geom t z := by
  have hpow := z_pow_eq_neg_four_geom hroot
  have h2t : 2 * t - 1 = 2 * (t - 1) + 1 := by omega
  rw [h2t, pow_succ] at hpow
  have hzpow : z ^ (2 * (t - 1)) ≠ 0 := pow_ne_zero _ hz
  unfold pi
  field_simp [hz, hg, hzpow]
  rw [show (2 : L) ^ 2 = 4 by norm_num, ← pow_mul, mul_comm (t - 1) 2]
  linear_combination hpow

/-- `-z = π^2 * geom t z`. -/
theorem neg_z_eq_pi_sq_mul_geom {L : Type*} [Field L] {t : ℕ} (ht : 2 ≤ t)
    {z : L} (hz : z ≠ 0) (hg : geom t z ≠ 0)
    (hroot : (gPoly t).eval₂ (Int.castRingHom L) z = 0) :
    -z = (pi t z) ^ 2 * geom t z := by
  rw [pi_sq_eq_neg_z_div_geom ht hz hg hroot, div_mul_cancel₀ _ hg]

/-- `-z = (π * geom t z)^2 * d0El t z`. -/
theorem neg_z_eq_sq_mul_d0 {L : Type*} [Field L] {t : ℕ} (ht : 2 ≤ t)
    {z : L} (hz : z ≠ 0) (hg : geom t z ≠ 0)
    (hroot : (gPoly t).eval₂ (Int.castRingHom L) z = 0) :
    -z = (pi t z * geom t z) ^ 2 * d0El t z := by
  rw [neg_z_eq_pi_sq_mul_geom ht hz hg hroot]
  unfold d0El
  field_simp [hg]

/-- `v(d0) = 0`. -/
theorem d0El_val_eq_zero {L : Type*} [Field L] {t : ℕ} (ht : 2 ≤ t)
    (v : AddValuation L (WithTop ℤ))
    (hv2 : v (2 : L) = ((2 * t - 1 : ℤ) : WithTop ℤ))
    {z : L} (hroot : (gPoly t).eval₂ (Int.castRingHom L) z = 0) :
    v (d0El t z) = 0 := by
  unfold d0El
  simpa using addValuation_inv_coe v (geom_val_eq_zero ht v hv2 hroot)

/-- `v(d0 - 1) ≥ 2`. -/
theorem d0El_sub_one_val_ge_two {L : Type*} [Field L] {t : ℕ} (ht : 2 ≤ t)
    (v : AddValuation L (WithTop ℤ))
    (hv2 : v (2 : L) = ((2 * t - 1 : ℤ) : WithTop ℤ))
    {z : L} (hroot : (gPoly t).eval₂ (Int.castRingHom L) z = 0) :
    (2 : WithTop ℤ) ≤ v (d0El t z - 1) := by
  have hg_val : v (geom t z) = 0 := geom_val_eq_zero ht v hv2 hroot
  have hg_ne : geom t z ≠ 0 := ne_zero_of_addValuation_coe v hg_val
  have hd_val : v (d0El t z) = 0 := d0El_val_eq_zero ht v hv2 hroot
  have heq : d0El t z - 1 = -(geom t z - 1) * d0El t z := by
    unfold d0El
    field_simp [hg_ne]
    ring
  rw [heq, v.map_mul, v.map_neg, hd_val, add_zero]
  exact geom_sub_one_val_ge_two ht v hv2 hroot

/-- `v((1 - 2z) - 1) = 2t + 1`. -/
theorem one_sub_two_z_sub_one_val {L : Type*} [Field L] {t : ℕ} (ht : 2 ≤ t)
    (v : AddValuation L (WithTop ℤ))
    (hv2 : v (2 : L) = ((2 * t - 1 : ℤ) : WithTop ℤ))
    {z : L} (hroot : (gPoly t).eval₂ (Int.castRingHom L) z = 0) :
    v ((1 - 2 * z) - 1) = ((2 * t + 1 : ℤ) : WithTop ℤ) := by
  have hvz : v z = ((2 : ℤ) : WithTop ℤ) := root_val_eq_two ht v hv2 hroot
  rw [show (1 - 2 * z) - 1 = -(2 * z) by ring, v.map_neg, v.map_mul, hv2, hvz, ← WithTop.coe_add]
  congr 1
  omega

/-- `v(1 - 2z) = 0`. -/
theorem one_sub_two_z_val {L : Type*} [Field L] {t : ℕ} (ht : 2 ≤ t)
    (v : AddValuation L (WithTop ℤ))
    (hv2 : v (2 : L) = ((2 * t - 1 : ℤ) : WithTop ℤ))
    {z : L} (hroot : (gPoly t).eval₂ (Int.castRingHom L) z = 0) :
    v (1 - 2 * z) = 0 :=
  addValuation_eq_zero_of_sub_one_pos v (by
    rw [one_sub_two_z_sub_one_val ht v hv2 hroot]
    exact_mod_cast (by omega : (0 : ℤ) < 2 * t + 1))

/-- `v(4 / z) = 4t - 4`. -/
theorem four_div_z_val {L : Type*} [Field L] {t : ℕ} (ht : 2 ≤ t)
    (v : AddValuation L (WithTop ℤ))
    (hv2 : v (2 : L) = ((2 * t - 1 : ℤ) : WithTop ℤ))
    {z : L} (hroot : (gPoly t).eval₂ (Int.castRingHom L) z = 0) :
    v ((4 : L) / z) = ((4 * t - 4 : ℤ) : WithTop ℤ) := by
  have hv4 := addValuation_four v hv2
  have hvz : v z = ((2 : ℤ) : WithTop ℤ) := root_val_eq_two ht v hv2 hroot
  rw [addValuation_div_coe v hv4 hvz]
  congr 1
  ring

/-- `v(5) = 0`. -/
theorem five_val_eq_zero {L : Type*} [Field L] {t : ℕ} (ht : 2 ≤ t)
    (v : AddValuation L (WithTop ℤ))
    (hv2 : v (2 : L) = ((2 * t - 1 : ℤ) : WithTop ℤ)) :
    v (5 : L) = 0 :=
  addValuation_eq_zero_of_sub_one_pos v (by
    rw [show (5 : L) - 1 = 4 by norm_num, addValuation_four v hv2]
    exact_mod_cast (by omega : (0 : ℤ) < 2 * (2 * t - 1)))

/-- `v(1 - 4 / z) = 0`. -/
theorem one_sub_four_div_z_val {L : Type*} [Field L] {t : ℕ} (ht : 2 ≤ t)
    (v : AddValuation L (WithTop ℤ))
    (hv2 : v (2 : L) = ((2 * t - 1 : ℤ) : WithTop ℤ))
    {z : L} (hroot : (gPoly t).eval₂ (Int.castRingHom L) z = 0) :
    v (1 - (4 : L) / z) = 0 :=
  addValuation_eq_zero_of_sub_one_pos v (by
    rw [show (1 - (4 : L) / z) - 1 = -((4 : L) / z) by ring, v.map_neg, four_div_z_val ht v hv2 hroot]
    exact_mod_cast (by omega : (0 : ℤ) < 4 * t - 4))

/-- `v(5 * (1 - 4 / z)) = 0`. -/
theorem five_mul_one_sub_four_div_z_val {L : Type*} [Field L] {t : ℕ} (ht : 2 ≤ t)
    (v : AddValuation L (WithTop ℤ))
    (hv2 : v (2 : L) = ((2 * t - 1 : ℤ) : WithTop ℤ))
    {z : L} (hroot : (gPoly t).eval₂ (Int.castRingHom L) z = 0) :
    v ((5 : L) * (1 - (4 : L) / z)) = 0 := by
  rw [v.map_mul, five_val_eq_zero ht v hv2, one_sub_four_div_z_val ht v hv2 hroot, add_zero]

/-- `v(5 * (1 - 4 / z) - 1) = 4t - 4`. -/
theorem five_mul_one_sub_four_div_z_sub_one_val {L : Type*} [Field L] {t : ℕ} (ht : 2 ≤ t)
    (v : AddValuation L (WithTop ℤ))
    (hv2 : v (2 : L) = ((2 * t - 1 : ℤ) : WithTop ℤ))
    {z : L} (hroot : (gPoly t).eval₂ (Int.castRingHom L) z = 0) :
    v ((5 : L) * (1 - (4 : L) / z) - 1) = ((4 * t - 4 : ℤ) : WithTop ℤ) := by
  have heq : (5 : L) * (1 - (4 : L) / z) - 1 = (4 : L) - (5 : L) * ((4 : L) / z) := by ring
  rw [heq]
  have hv4 : v (4 : L) = ((4 * t - 2 : ℤ) : WithTop ℤ) := by
    rw [addValuation_four v hv2]; congr 1; ring
  have hv54z : v ((5 : L) * ((4 : L) / z)) = ((4 * t - 4 : ℤ) : WithTop ℤ) := by
    rw [v.map_mul, five_val_eq_zero ht v hv2, zero_add, four_div_z_val ht v hv2 hroot]
  rw [addValuation_sub_eq_right v (by rw [hv4, hv54z]; exact_mod_cast (by omega : (4 * t - 4 : ℤ) < 4 * t - 2)),
      hv54z]

/-! ### Part 2: Concrete contraction Hensel square theorem -/

/-- Contraction map `s ↦ y - s^2` solving `(1 + 2s)^2 = 1 + 4y` (`s + s^2 = y`). -/
def henselSeq {R : Type*} [CommRing R] (y : R) : ℕ → R
  | 0 => 0
  | n + 1 => y - (henselSeq y n) ^ 2

private theorem ultrametric_norm_add_le_max {R : Type*} [NormedRing R] [IsUltrametricDist R]
    (a b : R) : ‖a + b‖ ≤ max ‖a‖ ‖b‖ := by
  simpa [dist_eq_norm, sub_zero, add_sub_cancel_right] using
    (IsUltrametricDist.dist_triangle_max (a + b) b 0)

private theorem ultrametric_norm_sub_le_max {R : Type*} [NormedRing R] [IsUltrametricDist R]
    (a b : R) : ‖a - b‖ ≤ max ‖a‖ ‖b‖ := by
  rw [sub_eq_add_neg]
  simpa [norm_neg] using ultrametric_norm_add_le_max a (-b)

private theorem ultrametric_norm_add_eq_left_of_lt {R : Type*} [NormedRing R] [IsUltrametricDist R]
    {a b : R} (h : ‖b‖ < ‖a‖) : ‖a + b‖ = ‖a‖ := by
  apply le_antisymm
  · exact (ultrametric_norm_add_le_max a b).trans (max_le le_rfl h.le)
  · have h1 : ‖a‖ ≤ max ‖a + b‖ ‖b‖ := by
      simpa [add_sub_cancel_right] using ultrametric_norm_sub_le_max (a + b) b
    rcases le_max_iff.mp h1 with hle | hle
    · exact hle
    · linarith

private theorem henselSeq_norm_le {R : Type*} [NormedCommRing R] [IsUltrametricDist R]
    {y : R} {r : ℝ} (hr0 : 0 ≤ r) (hr1 : r < 1) (hy : ‖y‖ ≤ r) :
    ∀ n : ℕ, ‖henselSeq y n‖ ≤ r
  | 0 => by simpa [henselSeq] using hr0
  | n + 1 => by
    have ih := henselSeq_norm_le hr0 hr1 hy n
    rw [henselSeq]
    refine (ultrametric_norm_sub_le_max y ((henselSeq y n) ^ 2)).trans (max_le hy ?_)
    have hsq : ‖(henselSeq y n) ^ 2‖ ≤ ‖henselSeq y n‖ * ‖henselSeq y n‖ := by
      rw [sq]; exact norm_mul_le _ _
    have hrr : r * r ≤ r := by nlinarith
    exact hsq.trans ((mul_le_mul ih ih (norm_nonneg _) hr0).trans hrr)

private theorem henselSeq_diff_norm_le {R : Type*} [NormedCommRing R] [IsUltrametricDist R]
    {y : R} {r : ℝ} (hr0 : 0 ≤ r) (hr1 : r < 1) (hy : ‖y‖ ≤ r) :
    ∀ n : ℕ, ‖henselSeq y (n + 1) - henselSeq y n‖ ≤ r ^ (n + 1)
  | 0 => by simpa [henselSeq] using hy
  | n + 1 => by
    have ih := henselSeq_diff_norm_le hr0 hr1 hy n
    have h1 := henselSeq_norm_le hr0 hr1 hy (n + 1)
    have h0 := henselSeq_norm_le hr0 hr1 hy n
    have hfac : henselSeq y (n + 2) - henselSeq y (n + 1) =
        -(henselSeq y (n + 1) + henselSeq y n) * (henselSeq y (n + 1) - henselSeq y n) := by
      simp only [henselSeq]
      ring
    rw [hfac]
    calc ‖-(henselSeq y (n + 1) + henselSeq y n) * (henselSeq y (n + 1) - henselSeq y n)‖
        ≤ ‖-(henselSeq y (n + 1) + henselSeq y n)‖ * ‖henselSeq y (n + 1) - henselSeq y n‖ :=
          norm_mul_le _ _
      _ = ‖henselSeq y (n + 1) + henselSeq y n‖ * ‖henselSeq y (n + 1) - henselSeq y n‖ := by
          rw [norm_neg]
      _ ≤ r * r ^ (n + 1) := by
          have hsum : ‖henselSeq y (n + 1) + henselSeq y n‖ ≤ r :=
            (ultrametric_norm_add_le_max _ _).trans (max_le h1 h0)
          exact mul_le_mul hsum ih (norm_nonneg _) hr0
      _ = r ^ (n + 2) := by rw [← pow_succ']

/-- **Contraction Hensel square theorem**: in any complete ultrametric normed commutative
    ring `R`, if `‖y‖ ≤ r < 1` then `1 + 4 * y` has a square root `1 + 2 * s` with `‖s‖ ≤ r`. -/
theorem isSquare_one_add_four_mul {R : Type*} [NormedCommRing R] [IsUltrametricDist R]
    [CompleteSpace R] {y : R} {r : ℝ} (hr0 : 0 ≤ r) (hr1 : r < 1) (hy : ‖y‖ ≤ r) :
    ∃ s : R, ‖s‖ ≤ r ∧ s + s ^ 2 = y ∧ (1 + 2 * s) ^ 2 = 1 + 4 * y := by
  have hcauchy : CauchySeq (henselSeq y) := by
    refine cauchySeq_of_le_geometric r r hr1 fun n => ?_
    rw [dist_comm, dist_eq_norm]
    simpa [pow_succ'] using henselSeq_diff_norm_le hr0 hr1 hy n
  obtain ⟨s, hs⟩ := cauchySeq_tendsto_of_complete hcauchy
  have hnorm_s : ‖s‖ ≤ r :=
    le_of_tendsto hs.norm (Filter.Eventually.of_forall (henselSeq_norm_le hr0 hr1 hy))
  have hs_succ : Filter.Tendsto (fun n => henselSeq y (n + 1)) Filter.atTop (nhds s) :=
    hs.comp (Filter.tendsto_add_atTop_nat 1)
  have hrhs_tend : Filter.Tendsto (fun n => y - (henselSeq y n) ^ 2) Filter.atTop (nhds (y - s ^ 2)) :=
    tendsto_const_nhds.sub (hs.pow 2)
  have hfix : s = y - s ^ 2 := tendsto_nhds_unique hs_succ hrhs_tend
  have hquad : s + s ^ 2 = y := by linear_combination hfix
  refine ⟨s, hnorm_s, hquad, ?_⟩
  calc (1 + 2 * s) ^ 2 = 1 + 4 * (s + s ^ 2) := by ring
    _ = 1 + 4 * y := by rw [hquad]

/-- Unit form in a complete ultrametric normed field (when `‖(2 : L)‖ ≤ 1`). -/
theorem isSquare_unit_one_add_four_mul {L : Type*} [NormedField L] [IsUltrametricDist L]
    [CompleteSpace L] {y : L} {r : ℝ} (hr0 : 0 ≤ r) (hr1 : r < 1) (h2 : ‖(2 : L)‖ ≤ 1)
    (hy : ‖y‖ ≤ r) :
    ∃ u : Lˣ, (u : L) ^ 2 = 1 + 4 * y ∧ ‖(u : L) - 1‖ ≤ r := by
  obtain ⟨s, hs_norm, _, hsq⟩ := isSquare_one_add_four_mul hr0 hr1 hy
  have h2s : ‖(2 : L) * s‖ ≤ r := by
    calc ‖(2 : L) * s‖ ≤ ‖(2 : L)‖ * ‖s‖ := norm_mul_le _ _
      _ ≤ 1 * r := mul_le_mul h2 hs_norm (norm_nonneg _) zero_le_one
      _ = r := one_mul r
  have hlt1 : ‖(2 : L) * s‖ < ‖(1 : L)‖ := by
    rw [norm_one]; exact lt_of_le_of_lt h2s hr1
  have hnorm1 : ‖(1 : L) + 2 * s‖ = 1 := by
    simpa [norm_one] using ultrametric_norm_add_eq_left_of_lt hlt1
  have hne : (1 : L) + 2 * s ≠ 0 := by
    intro h0
    rw [h0, norm_zero] at hnorm1
    norm_num at hnorm1
  refine ⟨Units.mk0 (1 + 2 * s) hne, hsq, ?_⟩
  simpa using h2s

/-- Concrete instantiation for `ℤ_[2]`: every `1 + 8 * w` is a square in `ℤ_[2]`. -/
theorem padicInt_isSquare_one_add_eight_mul (w : ℤ_[2]) :
    ∃ s : ℤ_[2], s ^ 2 = 1 + 8 * w := by
  have : Fact (Nat.Prime 2) := ⟨Nat.prime_two⟩
  have hnorm_2w : ‖(2 : ℤ_[2]) * w‖ ≤ (2 : ℝ)⁻¹ := by
    have h2 : ‖(2 : ℤ_[2])‖ = (2 : ℝ)⁻¹ := by
      simpa using (PadicInt.norm_p (p := 2))
    have hw : ‖w‖ ≤ 1 := PadicInt.norm_le_one w
    calc ‖(2 : ℤ_[2]) * w‖ ≤ ‖(2 : ℤ_[2])‖ * ‖w‖ := norm_mul_le _ _
      _ = (2 : ℝ)⁻¹ * ‖w‖ := by rw [h2]
      _ ≤ (2 : ℝ)⁻¹ * 1 := mul_le_mul_of_nonneg_left hw (by norm_num)
      _ = (2 : ℝ)⁻¹ := mul_one _
  obtain ⟨t, _, _, hsq⟩ := isSquare_one_add_four_mul
    (r := (2 : ℝ)⁻¹) (by norm_num) (by norm_num) hnorm_2w
  exact ⟨1 + 2 * t, by linear_combination hsq⟩

/-- Concrete unit instantiation for `ℤ_[2]`: `1 + 8 * w` is a square of a unit in `ℤ_[2]ˣ`. -/
theorem padicInt_exists_unit_sq_one_add_eight_mul (w : ℤ_[2]) :
    ∃ u : ℤ_[2]ˣ, (u : ℤ_[2]) ^ 2 = 1 + 8 * w := by
  have : Fact (Nat.Prime 2) := ⟨Nat.prime_two⟩
  obtain ⟨s, hs⟩ := padicInt_isSquare_one_add_eight_mul w
  have hs_norm : ‖s‖ = 1 := by
    have h8 : ‖(8 : ℤ_[2]) * w‖ < 1 := by
      have h2 : ‖(2 : ℤ_[2])‖ = (2 : ℝ)⁻¹ := by simpa using (PadicInt.norm_p (p := 2))
      have h8_eq : (8 : ℤ_[2]) = (2 : ℤ_[2]) ^ 3 := by norm_num
      have h8n : ‖(8 : ℤ_[2])‖ = ((2 : ℝ)⁻¹) ^ 3 := by
        rw [h8_eq, norm_pow, h2]
      have hw : ‖w‖ ≤ 1 := PadicInt.norm_le_one w
      calc ‖(8 : ℤ_[2]) * w‖ ≤ ‖(8 : ℤ_[2])‖ * ‖w‖ := norm_mul_le _ _
        _ ≤ ((2 : ℝ)⁻¹) ^ 3 * 1 := by rw [h8n]; exact mul_le_mul_of_nonneg_left hw (by positivity)
        _ < 1 := by norm_num
    have hlt1 : ‖(8 : ℤ_[2]) * w‖ < ‖(1 : ℤ_[2])‖ := by simpa [norm_one] using h8
    have h18 : ‖(1 : ℤ_[2]) + 8 * w‖ = 1 := by
      simpa [norm_one] using ultrametric_norm_add_eq_left_of_lt hlt1
    have hsq_norm : ‖s‖ ^ 2 = 1 := by
      rw [← norm_pow, hs, h18]
    have hnonneg : 0 ≤ ‖s‖ := norm_nonneg s
    nlinarith
  have hunit : IsUnit s := PadicInt.isUnit_iff.mpr hs_norm
  exact ⟨hunit.unit, by simpa using hs⟩

/-! ### Part 3: Complete totally ramified `ℚ_2(z)` context, `U_1 / U_1^2`, 4-class image, and `P2LocalTie` -/

/-- A complete ultrametric field `L` realizing `ℚ_2(z)` for `g_{2t}(z) = 0`,
    with integer valuation `v(2) = 2t - 1`, residue field `𝔽_2`, and norm
    compatible with `v` on the maximal ideal (`v(x) ≥ 1 ⇒ ‖x‖ ≤ r < 1`). -/
structure RamifiedQ2Ctx (t : ℕ) (L : Type*) [NormedField L] [IsUltrametricDist L]
    [CompleteSpace L] where
  ht : 2 ≤ t
  v : AddValuation L (WithTop ℤ)
  hv2 : v (2 : L) = ((2 * t - 1 : ℤ) : WithTop ℤ)
  z : L
  hroot : (gPoly t).eval₂ (Int.castRingHom L) z = 0
  r : ℝ
  hr0 : 0 ≤ r
  hr1 : r < 1
  hv_norm : ∀ x : L, (1 : WithTop ℤ) ≤ v x → ‖x‖ ≤ r
  hres_f2 : ∀ x : L, v x = 0 → (1 : WithTop ℤ) ≤ v (x - 1)

namespace RamifiedQ2Ctx

variable {t : ℕ} {L : Type*} [NormedField L] [IsUltrametricDist L] [CompleteSpace L]
variable (ctx : RamifiedQ2Ctx t L)
include ctx

lemma n_def_pos : 3 ≤ 2 * t - 1 := by have := ctx.ht; omega

lemma norm_two_le_one : ‖(2 : L)‖ ≤ 1 := by
  have h1 : (1 : WithTop ℤ) ≤ ctx.v (2 : L) := by
    rw [ctx.hv2]
    exact_mod_cast (by have := ctx.ht; omega : (1 : ℤ) ≤ 2 * t - 1)
  exact (ctx.hv_norm (2 : L) h1).trans ctx.hr1.le

lemma two_ne_zero : (2 : L) ≠ 0 :=
  ne_zero_of_addValuation_coe ctx.v ctx.hv2

lemma four_ne_zero : (4 : L) ≠ 0 :=
  ne_zero_of_addValuation_coe ctx.v (addValuation_four ctx.v ctx.hv2)

lemma z_val : ctx.v ctx.z = ((2 : ℤ) : WithTop ℤ) :=
  root_val_eq_two ctx.ht ctx.v ctx.hv2 ctx.hroot

lemma z_ne_zero : ctx.z ≠ 0 :=
  ne_zero_of_addValuation_coe ctx.v ctx.z_val

lemma geom_val : ctx.v (geom t ctx.z) = 0 :=
  geom_val_eq_zero ctx.ht ctx.v ctx.hv2 ctx.hroot

lemma geom_ne_zero : geom t ctx.z ≠ 0 :=
  ne_zero_of_addValuation_coe ctx.v ctx.geom_val

lemma pi_val : ctx.v (pi t ctx.z) = ((1 : ℤ) : WithTop ℤ) :=
  pi_val_eq_one ctx.ht ctx.v ctx.hv2 ctx.hroot

lemma pi_ne_zero : pi t ctx.z ≠ 0 :=
  ne_zero_of_addValuation_coe ctx.v ctx.pi_val

lemma piUnit_val : ctx.v (piUnit t ctx.z) = 0 :=
  piUnit_val_eq_zero ctx.ht ctx.v ctx.hv2 ctx.hroot

lemma d0_val : ctx.v (d0El t ctx.z) = 0 :=
  d0El_val_eq_zero ctx.ht ctx.v ctx.hv2 ctx.hroot

lemma d0_ne_zero : d0El t ctx.z ≠ 0 :=
  ne_zero_of_addValuation_coe ctx.v ctx.d0_val

lemma oneSubTwoZ_val : ctx.v (1 - 2 * ctx.z) = 0 :=
  one_sub_two_z_val ctx.ht ctx.v ctx.hv2 ctx.hroot

lemma oneSubTwoZ_ne_zero : 1 - 2 * ctx.z ≠ 0 :=
  ne_zero_of_addValuation_coe ctx.v ctx.oneSubTwoZ_val

lemma five_val : ctx.v (5 : L) = 0 :=
  five_val_eq_zero ctx.ht ctx.v ctx.hv2

lemma five_ne_zero : (5 : L) ≠ 0 :=
  ne_zero_of_addValuation_coe ctx.v ctx.five_val

lemma oneSubFourDivZ_val : ctx.v (1 - (4 : L) / ctx.z) = 0 :=
  one_sub_four_div_z_val ctx.ht ctx.v ctx.hv2 ctx.hroot

lemma oneSubFourDivZ_ne_zero : 1 - (4 : L) / ctx.z ≠ 0 :=
  ne_zero_of_addValuation_coe ctx.v ctx.oneSubFourDivZ_val

/-- Distinguished elements in `Lˣ`. -/
def piU : Lˣ := Units.mk0 (pi t ctx.z) ctx.pi_ne_zero
def d0U : Lˣ := Units.mk0 (d0El t ctx.z) ctx.d0_ne_zero
def oneSubTwoZU : Lˣ := Units.mk0 (1 - 2 * ctx.z) ctx.oneSubTwoZ_ne_zero
def fiveU : Lˣ := Units.mk0 (5 : L) ctx.five_ne_zero
def fiveOneSubFourDivZU : Lˣ :=
  Units.mk0 ((5 : L) * (1 - (4 : L) / ctx.z)) (mul_ne_zero ctx.five_ne_zero ctx.oneSubFourDivZ_ne_zero)

/-- Exact valuation Hensel square criterion: `v(x - 1) ≥ 4t - 1 (= 2n + 1)` implies
    `x = u^2` for a unit `u ∈ Lˣ` with `v(u) = 0`. -/
theorem isSquare_of_val_sub_one_ge {x : L}
    (hx : ((4 * t - 1 : ℤ) : WithTop ℤ) ≤ ctx.v (x - 1)) :
    ∃ u : Lˣ, (u : L) ^ 2 = x ∧ ctx.v (u : L) = 0 := by
  let y : L := (x - 1) / 4
  have hv4 : ctx.v (4 : L) = ((4 * t - 2 : ℤ) : WithTop ℤ) := by
    rw [addValuation_four ctx.v ctx.hv2]; congr 1; ring
  have hvy : (1 : WithTop ℤ) ≤ ctx.v y := by
    show (1 : WithTop ℤ) ≤ ctx.v ((x - 1) / 4)
    rw [div_eq_mul_inv, ctx.v.map_mul, addValuation_inv_coe ctx.v hv4]
    have hadd := add_le_add_left hx ((-(4 * t - 2) : ℤ) : WithTop ℤ)
    refine le_trans ?_ hadd
    rw [← WithTop.coe_add]
    exact_mod_cast (by omega : (1 : ℤ) ≤ (4 * t - 1) + -(4 * t - 2))
  have hy_norm : ‖y‖ ≤ ctx.r := ctx.hv_norm y hvy
  obtain ⟨u, hu_sq, _⟩ := isSquare_unit_one_add_four_mul ctx.hr0 ctx.hr1 ctx.norm_two_le_one hy_norm
  have hxy : 1 + 4 * y = x := by
    dsimp only [y]
    field_simp [ctx.four_ne_zero]
    ring
  have hsq : (u : L) ^ 2 = x := hu_sq.trans hxy
  have hvx : ctx.v x = 0 :=
    addValuation_eq_zero_of_sub_one_pos ctx.v
      (lt_of_lt_of_le (by exact_mod_cast (by have := ctx.ht; omega : (0 : ℤ) < 4 * t - 1)) hx)
  have hvu : ctx.v (u : L) = 0 := by
    obtain ⟨k, hk⟩ := WithTop.ne_top_iff_exists.mp (addValuation_ne_top_of_ne_zero ctx.v u.ne_zero)
    have h2k : ((2 * k : ℤ) : WithTop ℤ) = (0 : WithTop ℤ) := by
      have h := congrArg ctx.v hsq
      rw [ctx.v.map_pow, ← hk, nsmul_coe_withTop, hvx] at h
      simpa using h
    have hk0 : k = 0 := by
      have : 2 * k = 0 := by exact_mod_cast h2k
      omega
    rw [← hk, hk0]; rfl
  exact ⟨u, hsq, hvu⟩

/-- The Hensel square subgroup `U_{2n+1} = {u ∈ Lˣ | v(u - 1) ≥ 4t - 1}`. -/
def henselSubgroup : Subgroup Lˣ where
  carrier := {u : Lˣ | ((4 * t - 1 : ℤ) : WithTop ℤ) ≤ ctx.v ((u : L) - 1)}
  one_mem' := by simp [ctx.v.map_zero]
  mul_mem' := by
    intro a b ha hb
    change ((4 * t - 1 : ℤ) : WithTop ℤ) ≤ ctx.v (((a * b : Lˣ) : L) - 1)
    have hpos : (0 : WithTop ℤ) < ((4 * t - 1 : ℤ) : WithTop ℤ) := by
      exact_mod_cast (by have := ctx.ht; omega : (0 : ℤ) < 4 * t - 1)
    have hva : ctx.v (a : L) = 0 :=
      addValuation_eq_zero_of_sub_one_pos ctx.v (lt_of_lt_of_le hpos ha)
    have heq : ((a * b : Lˣ) : L) - 1 = (a : L) * ((b : L) - 1) + ((a : L) - 1) := by
      push_cast; ring
    rw [heq]
    have h1 : ((4 * t - 1 : ℤ) : WithTop ℤ) ≤ ctx.v ((a : L) * ((b : L) - 1)) := by
      rw [ctx.v.map_mul, hva, zero_add]; exact hb
    exact (le_min h1 ha).trans (ctx.v.map_add _ _)
  inv_mem' := by
    intro a ha
    change ((4 * t - 1 : ℤ) : WithTop ℤ) ≤ ctx.v (((a⁻¹ : Lˣ) : L) - 1)
    have hpos : (0 : WithTop ℤ) < ((4 * t - 1 : ℤ) : WithTop ℤ) := by
      exact_mod_cast (by have := ctx.ht; omega : (0 : ℤ) < 4 * t - 1)
    have hva : ctx.v (a : L) = 0 :=
      addValuation_eq_zero_of_sub_one_pos ctx.v (lt_of_lt_of_le hpos ha)
    have hvainv : ctx.v ((a : L)⁻¹) = 0 := by
      simpa using addValuation_inv_coe ctx.v hva
    have heq : ((a⁻¹ : Lˣ) : L) - 1 = -(a : L)⁻¹ * ((a : L) - 1) := by
      push_cast
      field_simp [a.ne_zero]
      ring
    rw [heq, ctx.v.map_mul, ctx.v.map_neg, hvainv, zero_add]
    exact ha

/-- Every element of `U_{2n+1}` is a square in `Lˣ`. -/
theorem henselSubgroup_le_sq :
    ctx.henselSubgroup ≤ (powMonoidHom 2 : Lˣ →* Lˣ).range := by
  intro u hu
  obtain ⟨s, hs, _⟩ := ctx.isSquare_of_val_sub_one_ge hu
  refine ⟨s, ?_⟩
  apply Units.ext
  simpa [powMonoidHom_apply] using hs

/-- The principal unit group `U_1` (= `O_Lˣ` since residue field is `𝔽_2`). -/
def U1 : Subgroup Lˣ where
  carrier := {u : Lˣ | ctx.v (u : L) = 0}
  one_mem' := by simp [ctx.v.map_one]
  mul_mem' := by
    intro a b ha hb
    change ctx.v ((a : L) * (b : L)) = 0
    rw [ctx.v.map_mul, ha, hb, add_zero]
  inv_mem' := by
    intro a ha
    change ctx.v (((a⁻¹ : Lˣ) : L)) = 0
    rw [Units.val_inv_eq_inv_val]
    simpa using addValuation_inv_coe ctx.v ha

private instance instCoeOutU1L : CoeOut ctx.U1 L := ⟨fun u => (u.1 : L)⟩

lemma mem_U1_iff_val_sub_one_pos (u : Lˣ) :
    u ∈ ctx.U1 ↔ (1 : WithTop ℤ) ≤ ctx.v ((u : L) - 1) := by
  constructor
  · intro hu; exact ctx.hres_f2 (u : L) hu
  · intro h1
    exact addValuation_eq_zero_of_sub_one_pos ctx.v
      (lt_of_lt_of_le (by decide : (0 : WithTop ℤ) < 1) h1)

lemma henselSubgroup_mem_U1_sq {u : Lˣ} (hu : u ∈ ctx.henselSubgroup) :
    ∃ s : ctx.U1, (s : Lˣ) ^ 2 = u := by
  obtain ⟨s, hs, hvs⟩ := ctx.isSquare_of_val_sub_one_ge hu
  refine ⟨⟨s, hvs⟩, ?_⟩
  apply Units.ext
  exact hs

/-- Helper: `1 + π^m` has `v(1 + π^m - 1) = m` and lies in `U_1` for `m ≥ 1`. -/
lemma pi_pow_val (m : ℕ) : ctx.v ((pi t ctx.z) ^ m) = ((m : ℤ) : WithTop ℤ) := by
  rw [ctx.v.map_pow, ctx.pi_val, nsmul_coe_withTop]
  congr 1; omega

lemma one_add_pi_pow_val {m : ℕ} (hm : 1 ≤ m) :
    ctx.v (1 + (pi t ctx.z) ^ m) = 0 :=
  addValuation_eq_zero_of_sub_one_pos ctx.v (by
    rw [add_sub_cancel_left, ctx.pi_pow_val]
    exact_mod_cast (by omega : (0 : ℤ) < m))

/-- Explicit unit `1 + π^m ∈ U_1` for `m ≥ 1`. -/
def gUnit (m : ℕ) (hm : 1 ≤ m) : ctx.U1 :=
  ⟨Units.mk0 (1 + (pi t ctx.z) ^ m) (ne_zero_of_addValuation_coe ctx.v (ctx.one_add_pi_pow_val hm)),
   ctx.one_add_pi_pow_val hm⟩

/-- `5 ∈ U_1`. -/
def fiveU1 : ctx.U1 := ⟨ctx.fiveU, ctx.five_val⟩

/-- The `2t` explicit `𝔽_2`-basis elements of `U_1 / U_1^2`:
    `g_1, g_3, ..., g_{2n-1}, 5` where `n = 2t - 1`. -/
def u1Basis (i : Fin (2 * t)) : ctx.U1 :=
  if h : i.val < 2 * t - 1 then
    ctx.gUnit (2 * i.val + 1) (by omega)
  else
    ctx.fiveU1

/-- Helper: for any `u ∈ U_1` with `v(u - 1) = m ≥ 1`, there exists `u' ∈ U_1` with
    `v(u' - 1) ≥ m + 1` matching the exact step at `m`. -/
private lemma reduce_odd_step {u : ctx.U1} {m : ℕ} (hm : 1 ≤ m)
    (hvm : ctx.v ((u : L) - 1) = ((m : ℤ) : WithTop ℤ)) :
    ((m + 1 : ℤ) : WithTop ℤ) ≤ ctx.v (((u * (ctx.gUnit m hm)⁻¹ : ctx.U1) : L) - 1) := by
  have hpi_ne : (pi t ctx.z) ^ m ≠ 0 := pow_ne_zero m ctx.pi_ne_zero
  have hg_val : ctx.v (1 + (pi t ctx.z) ^ m) = 0 := ctx.one_add_pi_pow_val hm
  have hg_ne : 1 + (pi t ctx.z) ^ m ≠ 0 := ne_zero_of_addValuation_coe ctx.v hg_val
  have hq_val : ctx.v (((u : L) - 1) / (pi t ctx.z) ^ m) = 0 := by
    have := addValuation_div_coe ctx.v hvm (ctx.pi_pow_val m)
    simpa using this
  have hq_sub : (1 : WithTop ℤ) ≤ ctx.v (((u : L) - 1) / (pi t ctx.z) ^ m - 1) :=
    ctx.hres_f2 _ hq_val
  have hdiff_val : ((m + 1 : ℤ) : WithTop ℤ) ≤ ctx.v (((u : L) - 1) - (pi t ctx.z) ^ m) := by
    have hfac : ((u : L) - 1) - (pi t ctx.z) ^ m =
        (pi t ctx.z) ^ m * (((u : L) - 1) / (pi t ctx.z) ^ m - 1) := by
      field_simp [hpi_ne]
    rw [hfac, ctx.v.map_mul, ctx.pi_pow_val]
    have h := add_le_add_right hq_sub ((m : ℤ) : WithTop ℤ)
    rw [show (1 : WithTop ℤ) = ((1 : ℤ) : WithTop ℤ) from rfl, ← WithTop.coe_add] at h
    exact (WithTop.coe_le_coe.mpr (by omega : (m + 1 : ℤ) ≤ (m : ℤ) + 1)).trans h
  have hinv_val : ctx.v ((1 + (pi t ctx.z) ^ m)⁻¹) = 0 := by
    simpa using addValuation_inv_coe ctx.v hg_val
  have hident : (((u * (ctx.gUnit m hm)⁻¹ : ctx.U1) : L) - 1) =
      (((u : L) - 1) - (pi t ctx.z) ^ m) * (1 + (pi t ctx.z) ^ m)⁻¹ := by
    change (u : L) * (1 + (pi t ctx.z) ^ m)⁻¹ - 1 = _
    field_simp [hg_ne]
    ring
  rw [hident, ctx.v.map_mul, hinv_val, add_zero]
  exact hdiff_val

private lemma reduce_even_step {u : ctx.U1} {j : ℕ} (hj1 : 1 ≤ j) (hj2 : j < 2 * t - 1)
    (hvm : ctx.v ((u : L) - 1) = ((2 * j : ℤ) : WithTop ℤ)) :
    ((2 * j + 1 : ℤ) : WithTop ℤ) ≤ ctx.v (((u * (ctx.gUnit j hj1)⁻¹ ^ 2 : ctx.U1) : L) - 1) := by
  have hg_val : ctx.v (1 + (pi t ctx.z) ^ j) = 0 := ctx.one_add_pi_pow_val hj1
  have hg_ne : 1 + (pi t ctx.z) ^ j ≠ 0 := ne_zero_of_addValuation_coe ctx.v hg_val
  have hsq_eq : (1 + (pi t ctx.z) ^ j) ^ 2 - 1 = (pi t ctx.z) ^ (2 * j) + 2 * (pi t ctx.z) ^ j := by
    rw [show 2 * j = j + j by omega, pow_add]; ring
  have h2pj_ge : ((2 * j + 1 : ℤ) : WithTop ℤ) ≤ ctx.v (2 * (pi t ctx.z) ^ j) := by
    rw [ctx.v.map_mul, ctx.hv2, ctx.pi_pow_val, ← WithTop.coe_add]
    exact_mod_cast (by omega : (2 * j + 1 : ℤ) ≤ (2 * t - 1) + j)
  have hpi_ne : (pi t ctx.z) ^ (2 * j) ≠ 0 := pow_ne_zero _ ctx.pi_ne_zero
  have hq_val : ctx.v (((u : L) - 1) / (pi t ctx.z) ^ (2 * j)) = 0 := by
    have := addValuation_div_coe ctx.v hvm (by simpa using ctx.pi_pow_val (2 * j) : ctx.v ((pi t ctx.z) ^ (2 * j)) = ((2 * j : ℤ) : WithTop ℤ))
    simpa using this
  have hq_sub : (1 : WithTop ℤ) ≤ ctx.v (((u : L) - 1) / (pi t ctx.z) ^ (2 * j) - 1) :=
    ctx.hres_f2 _ hq_val
  have hdiff1 : ((2 * j + 1 : ℤ) : WithTop ℤ) ≤ ctx.v (((u : L) - 1) - (pi t ctx.z) ^ (2 * j)) := by
    have hfac : ((u : L) - 1) - (pi t ctx.z) ^ (2 * j) =
        (pi t ctx.z) ^ (2 * j) * (((u : L) - 1) / (pi t ctx.z) ^ (2 * j) - 1) := by
      field_simp [hpi_ne]
    rw [hfac, ctx.v.map_mul, show ctx.v ((pi t ctx.z) ^ (2 * j)) = ((2 * j : ℤ) : WithTop ℤ) by simpa using ctx.pi_pow_val (2 * j)]
    have h := add_le_add_right hq_sub ((2 * j : ℤ) : WithTop ℤ)
    rw [show (1 : WithTop ℤ) = ((1 : ℤ) : WithTop ℤ) from rfl, ← WithTop.coe_add] at h
    exact (WithTop.coe_le_coe.mpr (by omega : (2 * j + 1 : ℤ) ≤ (2 * j) + 1)).trans h
  have hdiff2 : ((2 * j + 1 : ℤ) : WithTop ℤ) ≤ ctx.v ((u : L) - (1 + (pi t ctx.z) ^ j) ^ 2) := by
    have hfac : (u : L) - (1 + (pi t ctx.z) ^ j) ^ 2 =
        (((u : L) - 1) - (pi t ctx.z) ^ (2 * j)) + (-(2 * (pi t ctx.z) ^ j)) := by
      linear_combination -hsq_eq
    rw [hfac]
    exact (le_min hdiff1 (by rw [ctx.v.map_neg]; exact h2pj_ge)).trans (ctx.v.map_add _ _)
  have hinv_val : ctx.v (((1 + (pi t ctx.z) ^ j) ^ 2)⁻¹) = 0 := by
    have hsqv : ctx.v ((1 + (pi t ctx.z) ^ j) ^ 2) = 0 := by rw [ctx.v.map_pow, hg_val, smul_zero]
    simpa using addValuation_inv_coe ctx.v hsqv
  have hident : (((u * (ctx.gUnit j hj1)⁻¹ ^ 2 : ctx.U1) : L) - 1) =
      ((u : L) - (1 + (pi t ctx.z) ^ j) ^ 2) * ((1 + (pi t ctx.z) ^ j) ^ 2)⁻¹ := by
    change (u : L) * ((1 + (pi t ctx.z) ^ j)⁻¹) ^ 2 - 1 = _
    rw [inv_pow]
    field_simp [pow_ne_zero 2 hg_ne]
  rw [hident, ctx.v.map_mul, hinv_val, add_zero]
  exact hdiff2

private lemma reduce_five_step {u : ctx.U1}
    (hvm : ctx.v ((u : L) - 1) = ((4 * t - 2 : ℤ) : WithTop ℤ)) :
    u * ctx.fiveU1⁻¹ ∈ ctx.henselSubgroup.comap ctx.U1.subtype := by
  change ((4 * t - 1 : ℤ) : WithTop ℤ) ≤ ctx.v ((u : L) * (5 : L)⁻¹ - 1)
  have hv4 : ctx.v (4 : L) = ((4 * t - 2 : ℤ) : WithTop ℤ) := by
    rw [addValuation_four ctx.v ctx.hv2]; congr 1; ring
  have hq_val : ctx.v (((u : L) - 1) / 4) = 0 := by
    have := addValuation_div_coe ctx.v hvm hv4
    simpa using this
  have hq_sub : (1 : WithTop ℤ) ≤ ctx.v (((u : L) - 1) / 4 - 1) := ctx.hres_f2 _ hq_val
  have hdiff : ((4 * t - 1 : ℤ) : WithTop ℤ) ≤ ctx.v ((u : L) - 5) := by
    have hfac : (u : L) - 5 = 4 * (((u : L) - 1) / 4 - 1) := by
      field_simp [ctx.four_ne_zero]; ring
    rw [hfac, ctx.v.map_mul, hv4]
    have h := add_le_add_right hq_sub ((4 * t - 2 : ℤ) : WithTop ℤ)
    refine le_trans ?_ h
    rw [show (1 : WithTop ℤ) = ((1 : ℤ) : WithTop ℤ) from rfl, ← WithTop.coe_add]
    exact WithTop.coe_le_coe.mpr (by omega)
  have hinv5 : ctx.v ((5 : L)⁻¹) = 0 := by simpa using addValuation_inv_coe ctx.v ctx.five_val
  have hident : (u : L) * (5 : L)⁻¹ - 1 = ((u : L) - 5) * (5 : L)⁻¹ := by
    field_simp [ctx.five_ne_zero]
  rw [hident, ctx.v.map_mul, hinv5, add_zero]
  exact hdiff

/-- Spanning of `U_1 / U_1^2` by `u1Basis`: `g_1, g_3, ..., g_{2n-1}, 5` generate `U_1 / U_1^2`. -/
theorem u1Basis_spans (u : ctx.U1) :
    ∃ (e : Fin (2 * t) → ZMod 2) (s : ctx.U1),
      u = (∏ i : Fin (2 * t), (ctx.u1Basis i) ^ (e i).val) * s ^ 2 := by
  -- Prove by descending induction on `m` (equivalently ascending on `d = (4t - 1) - m`)
  have hstep : ∀ d : ℕ, ∀ w : ctx.U1,
      (((4 * t - 1 - d : ℤ)) : WithTop ℤ) ≤ ctx.v ((w : L) - 1) →
      ∃ (e : Fin (2 * t) → ZMod 2) (s : ctx.U1),
        w = (∏ i : Fin (2 * t), (ctx.u1Basis i) ^ (e i).val) * s ^ 2 := by
    intro d
    induction d with
    | zero =>
      intro w hw
      have hmem : (w : Lˣ) ∈ ctx.henselSubgroup := by
        change ((4 * t - 1 : ℤ) : WithTop ℤ) ≤ ctx.v ((w : L) - 1)
        simpa using hw
      obtain ⟨s, hs⟩ := ctx.henselSubgroup_mem_U1_sq hmem
      refine ⟨0, s, ?_⟩
      apply Subtype.ext
      simpa using hs.symm
    | succ d ih =>
      intro w hw
      by_cases hgt : (((4 * t - 1 - d : ℤ)) : WithTop ℤ) ≤ ctx.v ((w : L) - 1)
      · exact ih w hgt
      · -- Then v(w - 1) = m = 4t - 1 - (d + 1)
        have hlt : ctx.v ((w : L) - 1) < (((4 * t - 1 - d : ℤ)) : WithTop ℤ) := lt_of_not_ge hgt
        have hne_top : ctx.v ((w : L) - 1) ≠ ⊤ := ne_top_of_lt hlt
        obtain ⟨mv, hmv⟩ := WithTop.ne_top_iff_exists.mp hne_top
        have hmv_eq : mv = 4 * t - 1 - (d + 1 : ℤ) := by
          have h1 : 4 * t - 1 - (d + 1 : ℤ) ≤ mv := by
            have : (((4 * t - 1 - (d + 1 : ℤ) : ℤ)) : WithTop ℤ) ≤ (mv : WithTop ℤ) := by
              rw [hmv]; simpa using hw
            exact_mod_cast this
          have h2 : mv < 4 * t - 1 - d := by
            have : (mv : WithTop ℤ) < (((4 * t - 1 - d : ℤ)) : WithTop ℤ) := by rwa [hmv]
            exact_mod_cast this
          omega
        by_cases hpos : (1 : ℤ) ≤ mv
        · let m : ℕ := mv.toNat
          have hm_cast : (m : ℤ) = mv := Int.toNat_of_nonneg (by omega)
          have hm_pos : 1 ≤ m := by omega
          have hm_le : m ≤ 4 * t - 2 := by omega
          have hvm : ctx.v ((w : L) - 1) = ((m : ℤ) : WithTop ℤ) := by
            rw [← hmv, hm_cast]
          by_cases hm_eq : m = 4 * t - 2
          · -- `m = 2n`: multiply by `5⁻¹`
            have hvm4 : ctx.v ((w : L) - 1) = ((4 * t - 2 : ℤ) : WithTop ℤ) := by
              rw [hvm, hm_eq]; exact congrArg (fun k : ℤ => (k : WithTop ℤ)) (by have := ctx.ht; omega)
            have hmem : ((w * ctx.fiveU1⁻¹ : ctx.U1) : Lˣ) ∈ ctx.henselSubgroup :=
              ctx.reduce_five_step hvm4
            obtain ⟨s, hs⟩ := ctx.henselSubgroup_mem_U1_sq hmem
            let idx : Fin (2 * t) := ⟨2 * t - 1, by have := ctx.ht; omega⟩
            refine ⟨Pi.single idx 1, s, ?_⟩
            have hprod : (∏ i : Fin (2 * t),
                (ctx.u1Basis i) ^ (Pi.single (M := fun _ => ZMod 2) idx (1 : ZMod 2) i).val) =
                ctx.fiveU1 := by
              rw [Finset.prod_eq_single idx]
              · simp [u1Basis, idx, show (1 : ZMod 2).val = 1 by decide]
              · intro i _ hi; simp [Pi.single_eq_of_ne hi]
              · intro h; exact (h (Finset.mem_univ idx)).elim
            rw [hprod]
            apply Subtype.ext
            calc (w : Lˣ) = (ctx.fiveU1 : Lˣ) * ((w * ctx.fiveU1⁻¹ : ctx.U1) : Lˣ) := by
                    simp only [Subgroup.coe_mul, Subgroup.coe_inv]
                    rw [mul_comm (ctx.fiveU1 : Lˣ), mul_assoc, inv_mul_cancel, mul_one]
              _ = (ctx.fiveU1 : Lˣ) * (s : Lˣ) ^ 2 := by rw [← hs]
          · -- `m < 2n`
            have hm_lt : m < 4 * t - 2 := by omega
            by_cases hodd : m % 2 = 1
            · -- Odd `m = 2*k + 1` with `k < 2t - 1`: multiply by `g_m⁻¹`
              have hred : (((4 * t - 1 - d : ℤ)) : WithTop ℤ) ≤
                  ctx.v (((w * (ctx.gUnit m hm_pos)⁻¹ : ctx.U1) : L) - 1) := by
                have := ctx.reduce_odd_step hm_pos hvm
                refine le_trans ?_ this
                exact_mod_cast (by omega : (4 * t - 1 - d : ℤ) ≤ m + 1)
              obtain ⟨e', s, hs⟩ := ih (w * (ctx.gUnit m hm_pos)⁻¹) hred
              let idx : Fin (2 * t) := ⟨m / 2, by have := ctx.ht; omega⟩
              have hidx_lt : idx.val < 2 * t - 1 := by dsimp [idx]; omega
              have hidx_eq : 2 * idx.val + 1 = m := by dsimp [idx]; omega
              have hbasis_idx : ctx.u1Basis idx = ctx.gUnit m hm_pos := by
                simp only [u1Basis, dite_eq_left hidx_lt]
                apply Subtype.ext; apply Units.ext
                simp [gUnit, hidx_eq]
              -- Wait: combine `e'` with `idx` modulo 2!
              let e : Fin (2 * t) → ZMod 2 := fun i => if i = idx then e' i + 1 else e' i
              -- The extra factor `(ctx.u1Basis idx)^2` is absorbed into `s`!
              let s' : ctx.U1 := if (e' idx).val = 1 then s * ctx.u1Basis idx else s
              refine ⟨e, s', ?_⟩
              have hmul : w = ctx.u1Basis idx * (w * (ctx.gUnit m hm_pos)⁻¹) := by
                rw [hbasis_idx, mul_comm (ctx.gUnit m hm_pos), mul_assoc, inv_mul_cancel, mul_one]
              rw [hmul, hs]
              have hterm :
                  ctx.u1Basis idx * (∏ i : Fin (2 * t), (ctx.u1Basis i) ^ (e' i).val) * s ^ 2 =
                  (∏ i : Fin (2 * t), (ctx.u1Basis i) ^ (e i).val) * s' ^ 2 := by
                have hz2 : ∀ x : ZMod 2, x = 0 ∨ x = 1 := by decide
                have hsplit_e' := (Finset.mul_prod_erase Finset.univ (fun i => (ctx.u1Basis i) ^ (e' i).val) (Finset.mem_univ idx)).symm
                have hsplit_e := (Finset.mul_prod_erase Finset.univ (fun i => (ctx.u1Basis i) ^ (e i).val) (Finset.mem_univ idx)).symm
                have hrest :
                    ∏ i ∈ Finset.univ.erase idx, (ctx.u1Basis i) ^ (e' i).val =
                    ∏ i ∈ Finset.univ.erase idx, (ctx.u1Basis i) ^ (e i).val := by
                  refine Finset.prod_congr rfl fun i hi => ?_
                  simp [e, Finset.ne_of_mem_erase hi]
                rw [hsplit_e', hsplit_e, ← hrest]
                rcases hz2 (e' idx) with h0 | h1
                · simp only [e, s', h0, ite_true, zero_add, show (0 : ZMod 2).val = 0 by decide,
                    show (1 : ZMod 2).val = 1 by decide, pow_zero, pow_one, one_mul]
                  norm_num
                · simp only [e, s', h1, ite_true, show (1 : ZMod 2) + 1 = 0 by decide,
                    show (0 : ZMod 2).val = 0 by decide, show (1 : ZMod 2).val = 1 by decide,
                    pow_zero, pow_one, one_mul]
                  simp only [sq, mul_assoc, mul_left_comm, mul_comm]
              rw [← mul_assoc]
              exact hterm
            · -- Even `m = 2*j` with `1 ≤ j < 2t - 1`: multiply by `g_j⁻²`
              let j : ℕ := m / 2
              have hj1 : 1 ≤ j := by omega
              have hj2 : j < 2 * t - 1 := by omega
              have hmj : m = 2 * j := by omega
              have hvm_j : ctx.v ((w : L) - 1) = ((2 * j : ℤ) : WithTop ℤ) := by
                rw [hvm, hmj]; push_cast; rfl
              have hred : (((4 * t - 1 - d : ℤ)) : WithTop ℤ) ≤
                  ctx.v (((w * (ctx.gUnit j hj1)⁻¹ ^ 2 : ctx.U1) : L) - 1) := by
                have := ctx.reduce_even_step hj1 hj2 hvm_j
                refine le_trans ?_ this
                exact_mod_cast (by omega : (4 * t - 1 - d : ℤ) ≤ 2 * j + 1)
              obtain ⟨e, s, hs⟩ := ih (w * (ctx.gUnit j hj1)⁻¹ ^ 2) hred
              refine ⟨e, s * ctx.gUnit j hj1, ?_⟩
              calc w = (w * (ctx.gUnit j hj1)⁻¹ ^ 2) * (ctx.gUnit j hj1) ^ 2 := by
                        rw [mul_assoc, inv_pow, inv_mul_cancel, mul_one]
                _ = (∏ i : Fin (2 * t), (ctx.u1Basis i) ^ (e i).val) * s ^ 2 * (ctx.gUnit j hj1) ^ 2 := by rw [hs]
                _ = (∏ i : Fin (2 * t), (ctx.u1Basis i) ^ (e i).val) * (s * ctx.gUnit j hj1) ^ 2 := by
                        rw [mul_pow, mul_assoc]
        · -- `mv ≤ 0`: impossible since `w ∈ U_1` has `v(w - 1) ≥ 1`
          exfalso
          have h1 : (1 : WithTop ℤ) ≤ ctx.v ((w : L) - 1) := (ctx.mem_U1_iff_val_sub_one_pos w).mp w.2
          rw [← hmv] at h1
          have : (1 : ℤ) ≤ mv := by exact_mod_cast h1
          omega
  exact hstep (4 * t - 2) u (by
    have h1 := (ctx.mem_U1_iff_val_sub_one_pos u).mp u.2
    refine le_trans ?_ h1
    have := ctx.ht
    exact_mod_cast (by omega : (4 * t - 1 - (4 * t - 2 : ℕ) : ℤ) ≤ 1))

/-- Every square `s^2` of an element `s ∈ U_1` satisfies either `v(s^2 - 1) ≥ 4t - 1`
    or `v(s^2 - 1) = 2j` for some `1 ≤ j < 2t - 1`. In particular, `v(s^2 - 1)` is NEVER
    odd `< 2n` and NEVER equal to `2n = 4t - 2`. -/
theorem u1_sq_val_sub_one (s : ctx.U1) :
    ((4 * t - 1 : ℤ) : WithTop ℤ) ≤ ctx.v (((s ^ 2 : ctx.U1) : L) - 1) ∨
      ∃ j : ℕ, 1 ≤ j ∧ j < 2 * t - 1 ∧
        ctx.v (((s ^ 2 : ctx.U1) : L) - 1) = ((2 * j : ℤ) : WithTop ℤ) := by
  set x : L := (s : L) - 1 with hx_def
  have hsq : (((s ^ 2 : ctx.U1) : L) - 1) = 2 * x + x ^ 2 := by
    change (s : L) ^ 2 - 1 = 2 * ((s : L) - 1) + ((s : L) - 1) ^ 2
    ring
  rw [hsq]
  by_cases hx0 : x = 0
  · left; simp [hx0, ctx.v.map_zero]
  obtain ⟨vx, hvx⟩ := WithTop.ne_top_iff_exists.mp (addValuation_ne_top_of_ne_zero ctx.v hx0)
  have hvx_ge1 : (1 : ℤ) ≤ vx := by
    have h1 := (ctx.mem_U1_iff_val_sub_one_pos s).mp s.2
    rw [← hx_def, ← hvx] at h1
    exact_mod_cast h1
  have hv2x : ctx.v (2 * x) = ((2 * t - 1 + vx : ℤ) : WithTop ℤ) := by
    rw [ctx.v.map_mul, ctx.hv2, ← hvx, ← WithTop.coe_add]
  have hvx2 : ctx.v (x ^ 2) = ((2 * vx : ℤ) : WithTop ℤ) := by
    rw [ctx.v.map_pow, ← hvx, nsmul_coe_withTop]
    rfl
  by_cases hlt : vx < 2 * t - 1
  · right
    refine ⟨vx.toNat, by omega, by omega, ?_⟩
    have hlt_v : ctx.v (x ^ 2) < ctx.v (2 * x) := by
      rw [hvx2, hv2x]; exact_mod_cast (by omega : 2 * vx < 2 * t - 1 + vx)
    rw [add_comm, ctx.v.map_add_eq_of_lt_left hlt_v, hvx2]
    congr 1; omega
  · by_cases hgt : 2 * t - 1 < vx
    · left
      have h1 : ((4 * t - 1 : ℤ) : WithTop ℤ) ≤ ctx.v (2 * x) := by
        rw [hv2x]; exact_mod_cast (by omega : (4 * t - 1 : ℤ) ≤ 2 * t - 1 + vx)
      have h2 : ((4 * t - 1 : ℤ) : WithTop ℤ) ≤ ctx.v (x ^ 2) := by
        rw [hvx2]; exact_mod_cast (by omega : (4 * t - 1 : ℤ) ≤ 2 * vx)
      exact (le_min h1 h2).trans (ctx.v.map_add _ _)
    · -- Critical case `vx = 2t - 1`: `2x + x^2 = 4 * u_π * w * (1 + u_π * w)` with `1 + u_π * w ≡ 0 mod π`!
      left
      have hvx_eq : vx = 2 * t - 1 := by omega
      let n : ℕ := 2 * t - 1
      have hpin_val : ctx.v ((pi t ctx.z) ^ n) = ((2 * t - 1 : ℤ) : WithTop ℤ) := by
        rw [ctx.pi_pow_val]; congr 1; omega
      have hpin_ne : (pi t ctx.z) ^ n ≠ 0 := pow_ne_zero n ctx.pi_ne_zero
      let w : L := x / (pi t ctx.z) ^ n
      have hvw : ctx.v w = 0 := by
        have h := addValuation_div_coe ctx.v
          (by rw [← hvx, hvx_eq] : ctx.v x = ((2 * t - 1 : ℤ) : WithTop ℤ)) hpin_val
        simpa [w] using h
      have hpi_unit_eq : (pi t ctx.z) ^ n = 2 * piUnit t ctx.z := pi_pow_eq_two_mul_unit ctx.ht ctx.z
      have hfac : 2 * x + x ^ 2 = 4 * piUnit t ctx.z * w * (1 + piUnit t ctx.z * w) := by
        have hx_eq : x = (pi t ctx.z) ^ n * w := by dsimp only [w]; field_simp [hpin_ne]
        rw [hx_eq, hpi_unit_eq]; ring
      have huw_val : ctx.v (piUnit t ctx.z * w) = 0 := by
        rw [ctx.v.map_mul, ctx.piUnit_val, hvw, add_zero]
      have huw_sub : (1 : WithTop ℤ) ≤ ctx.v (piUnit t ctx.z * w - 1) := ctx.hres_f2 _ huw_val
      have hone_add : (1 : WithTop ℤ) ≤ ctx.v (1 + piUnit t ctx.z * w) := by
        rw [show 1 + piUnit t ctx.z * w = (piUnit t ctx.z * w - 1) + 2 by ring]
        have hv2_ge1 : (1 : WithTop ℤ) ≤ ctx.v (2 : L) := by
          rw [ctx.hv2]; exact_mod_cast (by have := ctx.ht; omega : (1 : ℤ) ≤ 2 * t - 1)
        exact (le_min huw_sub hv2_ge1).trans (ctx.v.map_add _ _)
      rw [hfac, ctx.v.map_mul, ctx.v.map_mul, ctx.v.map_mul,
          addValuation_four ctx.v ctx.hv2, ctx.piUnit_val, hvw, add_zero, add_zero]
      have h := add_le_add_right hone_add ((2 * (2 * (t : ℤ) - 1) : ℤ) : WithTop ℤ)
      refine le_trans ?_ h
      rw [show (1 : WithTop ℤ) = ((1 : ℤ) : WithTop ℤ) from rfl, ← WithTop.coe_add]
      exact WithTop.coe_le_coe.mpr (by omega)

/-- Valuation of a product of basis elements starting at minimal index `i₀`. -/
private lemma u1Basis_prod_val {e : Fin (2 * t) → ZMod 2} {i₀ : Fin (2 * t)}
    (hi0 : e i₀ = 1) (hmin : ∀ i : Fin (2 * t), i < i₀ → e i = 0) :
    ctx.v (((∏ i : Fin (2 * t), (ctx.u1Basis i) ^ (e i).val : ctx.U1) : L) - 1) =
      if i₀.val < 2 * t - 1 then (((2 * i₀.val + 1 : ℕ) : ℤ) : WithTop ℤ)
      else ((4 * t - 2 : ℤ) : WithTop ℤ) := by
  have hval_basis : ∀ i : Fin (2 * t),
      ctx.v (((ctx.u1Basis i : ctx.U1) : L) - 1) =
        if i.val < 2 * t - 1 then (((2 * i.val + 1 : ℕ) : ℤ) : WithTop ℤ)
        else ((4 * t - 2 : ℤ) : WithTop ℤ) := by
    intro i
    unfold u1Basis
    by_cases h : i.val < 2 * t - 1
    · simp only [dite_eq_left h]
      change ctx.v (1 + (pi t ctx.z) ^ (2 * i.val + 1) - 1) = _
      rw [add_sub_cancel_left, ctx.pi_pow_val]
      simp [h]
    · simp only [dite_eq_right h]
      change ctx.v ((5 : L) - 1) = _
      rw [show (5 : L) - 1 = 4 by norm_num, addValuation_four ctx.v ctx.hv2]
      simp only [ite_eq_right h]
      exact congrArg (fun k : ℤ => (k : WithTop ℤ)) (by have := ctx.ht; omega)
  have htail_ge : ∀ S : Finset (Fin (2 * t)),
      (∀ i ∈ S, i₀ < i) →
      ctx.v (((ctx.u1Basis i₀ : ctx.U1) : L) - 1) <
        ctx.v (((∏ i ∈ S, (ctx.u1Basis i) ^ (e i).val : ctx.U1) : L) - 1) := by
    intro S hS
    classical
    induction S using Finset.induction_on with
    | empty =>
      rw [hval_basis i₀]
      simp only [Finset.prod_empty]
      change _ < ctx.v ((1 : L) - 1)
      rw [sub_self, ctx.v.map_zero]
      split_ifs <;> exact WithTop.coe_lt_top _
    | @insert a S ha ih =>
      have ha_gt : i₀ < a := hS a (Finset.mem_insert_self a S)
      have hS_gt : ∀ i ∈ S, i₀ < i := fun i hi => hS i (Finset.mem_insert_of_mem hi)
      have hih := ih hS_gt
      have hprod_mul : ((∏ i ∈ insert a S, (ctx.u1Basis i) ^ (e i).val : ctx.U1) : L) =
          (((ctx.u1Basis a) ^ (e a).val : ctx.U1) : L) *
          ((∏ i ∈ S, (ctx.u1Basis i) ^ (e i).val : ctx.U1) : L) := by
        rw [Finset.prod_insert ha]; rfl
      rw [hprod_mul]
      have hfac_lt : ctx.v (((ctx.u1Basis i₀ : ctx.U1) : L) - 1) <
          ctx.v ((((ctx.u1Basis a) ^ (e a).val : ctx.U1) : L) - 1) := by
        have hz2 : ∀ x : ZMod 2, x = 0 ∨ x = 1 := by decide
        rcases hz2 (e a) with h0 | h1
        · rw [h0, show (0 : ZMod 2).val = 0 by decide, pow_zero, hval_basis i₀]
          change _ < ctx.v ((1 : L) - 1)
          rw [sub_self, ctx.v.map_zero]
          split_ifs <;> exact WithTop.coe_lt_top _
        · rw [h1, show (1 : ZMod 2).val = 1 by decide, pow_one, hval_basis i₀, hval_basis a]
          have hlt_val : i₀.val < a.val := ha_gt
          by_cases h1lt : i₀.val < 2 * t - 1 <;> by_cases h2lt : a.val < 2 * t - 1
          · simp only [ite_eq_left h1lt, ite_eq_left h2lt]
            exact WithTop.coe_lt_coe.mpr (by omega)
          · simp only [ite_eq_left h1lt, ite_eq_right h2lt]
            exact WithTop.coe_lt_coe.mpr (by omega)
          · omega
          · omega
      set A : L := (((ctx.u1Basis a) ^ (e a).val : ctx.U1) : L)
      set B : L := ((∏ i ∈ S, (ctx.u1Basis i) ^ (e i).val : ctx.U1) : L)
      have hA_val : ctx.v A = 0 := ((ctx.u1Basis a) ^ (e a).val).2
      have hident : A * B - 1 = A * (B - 1) + (A - 1) := by ring
      rw [hident]
      have hAB : ctx.v (((ctx.u1Basis i₀ : ctx.U1) : L) - 1) < ctx.v (A * (B - 1)) := by
        rw [ctx.v.map_mul, hA_val, zero_add]; exact hih
      exact lt_of_lt_of_le (lt_min hAB hfac_lt) (ctx.v.map_add _ _)
  let S_gt : Finset (Fin (2 * t)) := Finset.univ.filter (fun i => i₀ < i)
  have hprod_eq : (∏ i : Fin (2 * t), (ctx.u1Basis i) ^ (e i).val) =
      ctx.u1Basis i₀ * ∏ i ∈ S_gt, (ctx.u1Basis i) ^ (e i).val := by
    have hsplit : (∏ i : Fin (2 * t), (ctx.u1Basis i) ^ (e i).val) =
        (∏ i ∈ Finset.univ.filter (fun i => i < i₀), (ctx.u1Basis i) ^ (e i).val) *
        (ctx.u1Basis i₀) ^ (e i₀).val *
        (∏ i ∈ S_gt, (ctx.u1Basis i) ^ (e i).val) := by
      have hdisj1 : Disjoint (Finset.univ.filter (fun i => i < i₀)) {i₀} := by
        simp [Finset.disjoint_singleton_right]
      have hdisj2 : Disjoint (Finset.univ.filter (fun i => i < i₀) ∪ {i₀}) S_gt := by
        rw [Finset.disjoint_left]
        intro x hx1 hx2
        simp only [Finset.mem_union, Finset.mem_filter, Finset.mem_univ, true_and,
          Finset.mem_singleton, S_gt] at hx1 hx2
        rcases hx1 with hlt | rfl
        · exact lt_asymm hlt hx2
        · exact lt_irrefl _ hx2
      have huniv : Finset.univ = (Finset.univ.filter (fun i => i < i₀) ∪ {i₀}) ∪ S_gt := by
        ext x
        simp only [Finset.mem_univ, Finset.mem_union, Finset.mem_filter, true_and,
          Finset.mem_singleton, S_gt, true_iff]
        rcases lt_trichotomy x i₀ with h | rfl | h
        · exact Or.inl (Or.inl h)
        · exact Or.inl (Or.inr rfl)
        · exact Or.inr h
      conv_lhs => rw [huniv]
      rw [Finset.prod_union hdisj2, Finset.prod_union hdisj1, Finset.prod_singleton]
    have hpre : (∏ i ∈ Finset.univ.filter (fun i => i < i₀), (ctx.u1Basis i) ^ (e i).val) = 1 := by
      refine Finset.prod_eq_one fun i hi => ?_
      have hlt : i < i₀ := (Finset.mem_filter.mp hi).2
      simp [hmin i hlt]
    rw [hsplit, hpre, one_mul, hi0, show (1 : ZMod 2).val = 1 by decide, pow_one]
  rw [hprod_eq]
  set A : L := ((ctx.u1Basis i₀ : ctx.U1) : L)
  set B : L := ((∏ i ∈ S_gt, (ctx.u1Basis i) ^ (e i).val : ctx.U1) : L)
  have hB_val : ctx.v B = 0 := (∏ i ∈ S_gt, (ctx.u1Basis i) ^ (e i).val).2
  have hlt : ctx.v (A - 1) < ctx.v (B - 1) :=
    htail_ge S_gt (fun i hi => (Finset.mem_filter.mp hi).2)
  have hident : A * B - 1 = (A - 1) + A * (B - 1) := by ring
  have hA_val : ctx.v A = 0 := (ctx.u1Basis i₀).2
  change ctx.v (A * B - 1) = _
  rw [hident, ctx.v.map_add_eq_of_lt_left (by rw [ctx.v.map_mul, hA_val, zero_add]; exact hlt)]
  exact hval_basis i₀

/-- Linear independence of `u1Basis` in `U_1 / U_1^2`. -/
theorem u1Basis_lin_indep {e : Fin (2 * t) → ZMod 2}
    (hsq : ∃ s : ctx.U1, (∏ i : Fin (2 * t), (ctx.u1Basis i) ^ (e i).val) = s ^ 2) :
    e = 0 := by
  by_contra hne
  have hex : ∃ i : Fin (2 * t), e i ≠ 0 := by
    by_contra h; push Not at h; exact hne (funext h)
  classical
  let S : Finset (Fin (2 * t)) := Finset.univ.filter (fun i => e i ≠ 0)
  have hS_ne : S.Nonempty := by
    obtain ⟨i, hi⟩ := hex; exact ⟨i, Finset.mem_filter.mpr ⟨Finset.mem_univ i, hi⟩⟩
  let i₀ : Fin (2 * t) := S.min' hS_ne
  have hi0_ne : e i₀ ≠ 0 := (Finset.mem_filter.mp (Finset.min'_mem S hS_ne)).2
  have hi0 : e i₀ = 1 := by
    have : ∀ x : ZMod 2, x = 0 ∨ x = 1 := by decide
    exact (this (e i₀)).resolve_left hi0_ne
  have hmin : ∀ i : Fin (2 * t), i < i₀ → e i = 0 := by
    intro i hi
    by_contra h
    have hmem : i ∈ S := Finset.mem_filter.mpr ⟨Finset.mem_univ i, h⟩
    exact not_le_of_gt hi (Finset.min'_le S i hmem)
  have hvp := ctx.u1Basis_prod_val hi0 hmin
  obtain ⟨s, hs⟩ := hsq
  have hvs := ctx.u1_sq_val_sub_one s
  rw [← hs, hvp] at hvs
  by_cases hlt : i₀.val < 2 * t - 1
  · simp only [ite_eq_left hlt] at hvs
    rcases hvs with hge | ⟨j, _, _, heq⟩
    · have : (4 * t - 1 : ℤ) ≤ (2 * i₀.val + 1 : ℕ) := by exact_mod_cast hge
      omega
    · have : ((2 * i₀.val + 1 : ℕ) : ℤ) = (2 * j : ℤ) := by exact_mod_cast heq
      omega
  · simp only [ite_eq_right hlt] at hvs
    rcases hvs with hge | ⟨j, _, hj2, heq⟩
    · have : (4 * t - 1 : ℤ) ≤ 4 * t - 2 := by exact_mod_cast hge
      omega
    · have : (4 * t - 2 : ℤ) = (2 * j : ℤ) := by exact_mod_cast heq
      omega

/-- The explicit group homomorphism `Multiplicative (Fin (2t) → ZMod 2) →* U_1 ⧸ U_1^2`. -/
def u1BasisHom :
    Multiplicative (Fin (2 * t) → ZMod 2) →*
      (ctx.U1 ⧸ (powMonoidHom 2 : ctx.U1 →* ctx.U1).range) where
  toFun e := QuotientGroup.mk (∏ i : Fin (2 * t), (ctx.u1Basis i) ^ (Multiplicative.toAdd e i).val)
  map_one' := by simp
  map_mul' a b := by
    rw [← QuotientGroup.mk_mul, ← Finset.prod_mul_distrib]
    refine QuotientGroup.eq.mpr ?_
    -- Each coordinate difference `(a_i).val + (b_i).val - ((a_i + b_i).val)` is `0` or `2`.
    have hcoord : ∀ i : Fin (2 * t),
        ∃ w : ctx.U1,
          ((ctx.u1Basis i) ^ (Multiplicative.toAdd (a * b) i).val)⁻¹ *
          ((ctx.u1Basis i) ^ (Multiplicative.toAdd a i).val *
           (ctx.u1Basis i) ^ (Multiplicative.toAdd b i).val) = w ^ 2 := by
      intro i
      have hz2 : ∀ x : ZMod 2, x = 0 ∨ x = 1 := by decide
      rcases hz2 (Multiplicative.toAdd a i) with ha | ha <;>
        rcases hz2 (Multiplicative.toAdd b i) with hb | hb
      · exact ⟨1, by simp [toAdd_mul, Pi.add_apply, ha, hb]⟩
      · exact ⟨1, by simp [toAdd_mul, Pi.add_apply, ha, hb]⟩
      · exact ⟨1, by simp [toAdd_mul, Pi.add_apply, ha, hb]⟩
      · refine ⟨ctx.u1Basis i, ?_⟩
        simp [toAdd_mul, Pi.add_apply, ha, hb, show (1 : ZMod 2) + 1 = 0 by decide,
          show (1 : ZMod 2).val = 1 by decide, sq]
    choose w hw using hcoord
    refine ⟨∏ i : Fin (2 * t), w i, ?_⟩
    simp only [powMonoidHom_apply]
    rw [← Finset.prod_pow, ← Finset.prod_inv_distrib, ← Finset.prod_mul_distrib]
    exact Finset.prod_congr rfl fun i _ => (hw i).symm

/-- Exact isomorphism `U_1 ⧸ U_1^2 ≃* Multiplicative (Fin (2t) → ZMod 2)`. -/
noncomputable def u1ModSqEquiv :
    (ctx.U1 ⧸ (powMonoidHom 2 : ctx.U1 →* ctx.U1).range) ≃*
      Multiplicative (Fin (2 * t) → ZMod 2) :=
  (MulEquiv.ofBijective ctx.u1BasisHom ⟨by
    intro a b hab
    have hmem : (∏ i : Fin (2 * t), (ctx.u1Basis i) ^ (Multiplicative.toAdd (a * b⁻¹) i).val) ∈
        (powMonoidHom 2 : ctx.U1 →* ctx.U1).range := by
      have h1 : ctx.u1BasisHom (a * b⁻¹) = 1 := by
        rw [map_mul, map_inv, hab, mul_inv_cancel]
      exact (QuotientGroup.eq_one_iff _).mp h1
    rcases hmem with ⟨s, hs⟩
    have h0 : Multiplicative.toAdd (a * b⁻¹) = 0 :=
      ctx.u1Basis_lin_indep ⟨s, by simpa [powMonoidHom_apply] using hs.symm⟩
    have hab1 : a * b⁻¹ = 1 := Multiplicative.toAdd.injective h0
    exact eq_of_mul_inv_eq_one hab1,
  by
    intro q
    induction q using QuotientGroup.induction_on with
    | H u =>
      obtain ⟨e, s, hs⟩ := ctx.u1Basis_spans u
      refine ⟨Multiplicative.ofAdd e, ?_⟩
      change QuotientGroup.mk (∏ i : Fin (2 * t), (ctx.u1Basis i) ^ (e i).val) =
        QuotientGroup.mk u
      rw [QuotientGroup.eq]
      refine ⟨s, ?_⟩
      simp only [powMonoidHom_apply]
      calc s ^ 2 = (∏ i : Fin (2 * t), (ctx.u1Basis i) ^ (e i).val)⁻¹ *
            ((∏ i : Fin (2 * t), (ctx.u1Basis i) ^ (e i).val) * s ^ 2) := by group
        _ = (∏ i : Fin (2 * t), (ctx.u1Basis i) ^ (e i).val)⁻¹ * u := by rw [← hs]⟩).symm

/-- Integer valuation of a unit `x ∈ Lˣ`. -/
noncomputable def valInt (x : Lˣ) : ℤ :=
  (WithTop.ne_top_iff_exists.mp (addValuation_ne_top_of_ne_zero ctx.v x.ne_zero)).choose

lemma valInt_spec (x : Lˣ) : ctx.v (x : L) = ((ctx.valInt x : ℤ) : WithTop ℤ) :=
  (WithTop.ne_top_iff_exists.mp (addValuation_ne_top_of_ne_zero ctx.v x.ne_zero)).choose_spec.symm

lemma valInt_one : ctx.valInt 1 = 0 := by
  have h := ctx.valInt_spec 1
  simp only [Units.val_one, ctx.v.map_one] at h
  exact_mod_cast h.symm

lemma valInt_mul (x y : Lˣ) : ctx.valInt (x * y) = ctx.valInt x + ctx.valInt y := by
  have h := ctx.valInt_spec (x * y)
  simp only [Units.val_mul, ctx.v.map_mul, ctx.valInt_spec x, ctx.valInt_spec y,
    ← WithTop.coe_add] at h
  exact_mod_cast h.symm

/-- Unit-part homomorphism `Lˣ →* U_1`, `x ↦ x * π^{-v(x)}`. -/
noncomputable def unitPart : Lˣ →* ctx.U1 where
  toFun x := ⟨x * ctx.piU ^ (-(ctx.valInt x)), by
    change ctx.v (((x * ctx.piU ^ (-(ctx.valInt x)) : Lˣ) : L)) = 0
    rw [Units.val_mul, Units.val_zpow_eq_zpow_val, ctx.v.map_mul, ctx.valInt_spec x]
    have hpow : ctx.v (((ctx.piU : L)) ^ (-(ctx.valInt x))) = ((-(ctx.valInt x) : ℤ) : WithTop ℤ) := by
      cases h : -(ctx.valInt x) with
      | ofNat n =>
        change ctx.v (((ctx.piU : L)) ^ (n : ℤ)) = ((n : ℤ) : WithTop ℤ)
        rw [zpow_natCast]
        exact ctx.pi_pow_val n
      | negSucc n =>
        rw [zpow_negSucc]
        change ctx.v ((pi t ctx.z ^ (n + 1))⁻¹) = ((Int.negSucc n : ℤ) : WithTop ℤ)
        rw [addValuation_inv_coe ctx.v (ctx.pi_pow_val (n + 1))]
        rfl
    rw [hpow, ← WithTop.coe_add]
    simp⟩
  map_one' := by
    apply Subtype.ext
    simp [ctx.valInt_one]
  map_mul' x y := by
    apply Subtype.ext
    change x * y * ctx.piU ^ (-(ctx.valInt (x * y))) =
      (x * ctx.piU ^ (-(ctx.valInt x))) * (y * ctx.piU ^ (-(ctx.valInt y)))
    rw [ctx.valInt_mul, neg_add, zpow_add]
    simp only [mul_assoc, mul_left_comm]

/-- **Concrete `2`-adic signature homomorphism** `sig2Concrete : Lˣ →* Multiplicative (Fin (2t) → ZMod 2)`,
    projecting onto `unitPart` and applying the exact basis isomorphism `u1ModSqEquiv`. -/
noncomputable def sig2Concrete : Lˣ →* Multiplicative (Fin (2 * t) → ZMod 2) :=
  ctx.u1ModSqEquiv.toMonoidHom.comp
    ((QuotientGroup.mk' (powMonoidHom 2 : ctx.U1 →* ctx.U1).range).comp ctx.unitPart)

/-- `sig2Concrete` kills all squares in `Lˣ`. -/
theorem sig2Concrete_sq (u : Lˣ) : ctx.sig2Concrete (u ^ 2) = 1 := by
  unfold sig2Concrete
  simp only [MonoidHom.comp_apply]
  have h1 : QuotientGroup.mk' (powMonoidHom 2 : ctx.U1 →* ctx.U1).range (ctx.unitPart (u ^ 2)) = 1 := by
    rw [map_pow]
    change QuotientGroup.mk ((ctx.unitPart u) ^ 2) = 1
    exact (QuotientGroup.eq_one_iff _).mpr ⟨ctx.unitPart u, rfl⟩
  rw [h1, map_one]

/-- `sig2Concrete` kills the entire Hensel ball `U_{2n+1}`. -/
theorem sig2Concrete_eq_one_of_hensel {u : Lˣ} (hu : u ∈ ctx.henselSubgroup) :
    ctx.sig2Concrete u = 1 := by
  obtain ⟨s, hs⟩ := ctx.henselSubgroup_le_sq hu
  rw [← hs]
  simpa [powMonoidHom_apply] using ctx.sig2Concrete_sq s

/-- `sig2Concrete` maps each basis element `u1Basis i` to the `i`-th standard basis vector. -/
theorem sig2Concrete_basis (i : Fin (2 * t)) :
    Multiplicative.toAdd (ctx.sig2Concrete (ctx.u1Basis i : Lˣ)) = Pi.single i 1 := by
  have hup : ctx.unitPart (ctx.u1Basis i : Lˣ) = ctx.u1Basis i := by
    apply Subtype.ext
    have hv : ctx.valInt (ctx.u1Basis i : Lˣ) = 0 := by
      have h := ctx.valInt_spec (ctx.u1Basis i : Lˣ)
      rw [(ctx.u1Basis i).2] at h
      exact_mod_cast h.symm
    change (ctx.u1Basis i : Lˣ) * ctx.piU ^ (-(ctx.valInt (ctx.u1Basis i : Lˣ))) = (ctx.u1Basis i : Lˣ)
    simp [hv]
  have hhom : ctx.u1BasisHom (Multiplicative.ofAdd (Pi.single i (1 : ZMod 2))) =
      QuotientGroup.mk (ctx.u1Basis i) := by
    change QuotientGroup.mk (∏ j : Fin (2 * t),
      (ctx.u1Basis j) ^ (Pi.single (M := fun _ => ZMod 2) i (1 : ZMod 2) j).val) =
      QuotientGroup.mk (ctx.u1Basis i)
    congr 1
    rw [Finset.prod_eq_single i]
    · simp [Pi.single_eq_same, show (1 : ZMod 2).val = 1 by decide]
    · intro j _ hj; simp [Pi.single_eq_of_ne hj]
    · intro h; exact (h (Finset.mem_univ i)).elim
  have heq : ctx.sig2Concrete (ctx.u1Basis i : Lˣ) = Multiplicative.ofAdd (Pi.single i (1 : ZMod 2)) := by
    unfold sig2Concrete
    simp only [MonoidHom.comp_apply, hup]
    change ctx.u1ModSqEquiv (QuotientGroup.mk (ctx.u1Basis i)) = _
    rw [← hhom]
    exact ctx.u1ModSqEquiv.apply_symm_apply _
  simpa using congrArg Multiplicative.toAdd heq

/-- `sig2Concrete 5` is the `(2t - 1)`-th standard basis vector (bit `n = 2t - 1`). -/
theorem sig2Concrete_fiveU :
    Multiplicative.toAdd (ctx.sig2Concrete ctx.fiveU) =
      Pi.single ⟨2 * t - 1, by have := ctx.ht; omega⟩ 1 := by
  have h := ctx.sig2Concrete_basis ⟨2 * t - 1, by have := ctx.ht; omega⟩
  have h5 : ((ctx.u1Basis ⟨2 * t - 1, by have := ctx.ht; omega⟩ : ctx.U1) : Lˣ) = ctx.fiveU := by
    simp [u1Basis, fiveU1]
  rwa [h5] at h

/-! ### Part 3b: Exact 4-class `C_t(ℚ_2)` local image theorems -/

/-- **Disk 0, `4 ∣ y`**: if `y = 4 * w` with `0 ≤ v(w)`, then `δ(y, 1) = d0 * s^2`. -/
theorem disk0_four_dvd_sq_class {w : L} (hw : (0 : WithTop ℤ) ≤ ctx.v w) :
    ∃ s : Lˣ, descentElem ctx.z (4 * w) 1 = (ctx.d0U : L) * (s : L) ^ 2 := by
  have h1 : ((4 * t - 1 : ℤ) : WithTop ℤ) ≤ ctx.v ((1 - 4 * w * ctx.z) - 1) := by
    rw [show (1 - 4 * w * ctx.z) - 1 = -(4 * w * ctx.z) by ring,
        ctx.v.map_neg, ctx.v.map_mul, ctx.v.map_mul, addValuation_four ctx.v ctx.hv2, ctx.z_val]
    have h4z : ((4 * t - 1 : ℤ) : WithTop ℤ) ≤ ((2 * (2 * t - 1) : ℤ) : WithTop ℤ) + (2 : WithTop ℤ) := by
      rw [show (2 : WithTop ℤ) = ((2 : ℤ) : WithTop ℤ) from rfl, ← WithTop.coe_add]
      exact WithTop.coe_le_coe.mpr (by have := ctx.ht; omega)
    have hadd : ((2 * (2 * t - 1) : ℤ) : WithTop ℤ) + (2 : WithTop ℤ) ≤
        ((2 * (2 * t - 1) : ℤ) : WithTop ℤ) + (ctx.v w + (2 : WithTop ℤ)) :=
      add_le_add_right (by simpa using add_le_add_left hw (2 : WithTop ℤ)) _
    simpa [add_assoc] using h4z.trans hadd
  obtain ⟨u, hu_sq, _⟩ := ctx.isSquare_of_val_sub_one_ge h1
  have hpg : pi t ctx.z * geom t ctx.z ≠ 0 := mul_ne_zero ctx.pi_ne_zero ctx.geom_ne_zero
  refine ⟨Units.mk0 (pi t ctx.z * geom t ctx.z) hpg * u, ?_⟩
  unfold descentElem
  rw [mul_one, neg_z_eq_sq_mul_d0 ctx.ht ctx.z_ne_zero ctx.geom_ne_zero ctx.hroot]
  change (pi t ctx.z * geom t ctx.z) ^ 2 * d0El t ctx.z * (1 - 4 * w * ctx.z) =
    d0El t ctx.z * (pi t ctx.z * geom t ctx.z * (u : L)) ^ 2
  rw [← hu_sq]
  ring

/-- **Disk 0, `y ≡ 2 mod 4`**: if `y = 2 + 4 * w` with `0 ≤ v(w)`, then
    `δ(y, 1) = d0 * (1 - 2z) * s^2`. -/
theorem disk0_two_mod_four_sq_class {w : L} (hw : (0 : WithTop ℤ) ≤ ctx.v w) :
    ∃ s : Lˣ, descentElem ctx.z (2 + 4 * w) 1 = ((ctx.d0U * ctx.oneSubTwoZU : Lˣ) : L) * (s : L) ^ 2 := by
  let eps : L := 1 - 4 * w * ctx.z / (1 - 2 * ctx.z)
  have hinv_val : ctx.v ((1 - 2 * ctx.z)⁻¹) = 0 := by
    simpa using addValuation_inv_coe ctx.v ctx.oneSubTwoZ_val
  have heps : ((4 * t - 1 : ℤ) : WithTop ℤ) ≤ ctx.v (eps - 1) := by
    dsimp only [eps]
    rw [show (1 - 4 * w * ctx.z / (1 - 2 * ctx.z)) - 1 =
          -(4 * w * ctx.z * (1 - 2 * ctx.z)⁻¹) by rw [div_eq_mul_inv]; ring,
        ctx.v.map_neg, ctx.v.map_mul, ctx.v.map_mul, ctx.v.map_mul,
        addValuation_four ctx.v ctx.hv2, ctx.z_val, hinv_val, add_zero]
    have h4z : ((4 * t - 1 : ℤ) : WithTop ℤ) ≤ ((2 * (2 * t - 1) : ℤ) : WithTop ℤ) + (2 : WithTop ℤ) := by
      rw [show (2 : WithTop ℤ) = ((2 : ℤ) : WithTop ℤ) from rfl, ← WithTop.coe_add]
      exact WithTop.coe_le_coe.mpr (by have := ctx.ht; omega)
    have hadd : ((2 * (2 * t - 1) : ℤ) : WithTop ℤ) + (2 : WithTop ℤ) ≤
        ((2 * (2 * t - 1) : ℤ) : WithTop ℤ) + (ctx.v w + (2 : WithTop ℤ)) :=
      add_le_add_right (by simpa using add_le_add_left hw (2 : WithTop ℤ)) _
    simpa [add_assoc] using h4z.trans hadd
  obtain ⟨u, hu_sq, _⟩ := ctx.isSquare_of_val_sub_one_ge heps
  have hfac : 1 - (2 + 4 * w) * ctx.z = (1 - 2 * ctx.z) * eps := by
    dsimp only [eps]; field_simp [ctx.oneSubTwoZ_ne_zero]; ring
  have hpg : pi t ctx.z * geom t ctx.z ≠ 0 := mul_ne_zero ctx.pi_ne_zero ctx.geom_ne_zero
  refine ⟨Units.mk0 (pi t ctx.z * geom t ctx.z) hpg * u, ?_⟩
  unfold descentElem
  rw [mul_one, hfac, neg_z_eq_sq_mul_d0 ctx.ht ctx.z_ne_zero ctx.geom_ne_zero ctx.hroot]
  change (pi t ctx.z * geom t ctx.z) ^ 2 * d0El t ctx.z * ((1 - 2 * ctx.z) * eps) =
    (d0El t ctx.z * (1 - 2 * ctx.z)) * (pi t ctx.z * geom t ctx.z * (u : L)) ^ 2
  rw [← hu_sq]
  ring

/-- **∞, `k = 2r ≥ 4` even**: if `b = 2^{2r} * u` (`r ≥ 2`), `v(a) = 0`, `v(u) = 0`,
    and `u * a = 1 + 8 * m` with `0 ≤ v(m)`, then `δ(a, b) = 1 * s^2`. -/
theorem inf_k_ge_four_sq_class {r : ℕ} (hr : 2 ≤ r) {a u m : L}
    (ha : ctx.v a = 0) (hm : (0 : WithTop ℤ) ≤ ctx.v m)
    (hua : u * a = 1 + 8 * m) :
    ∃ s : Lˣ, descentElem ctx.z a ((2 : L) ^ (2 * r) * u) = (1 : L) * (s : L) ^ 2 := by
  have ha_ne : a ≠ 0 := ne_zero_of_addValuation_coe ctx.v ha
  have hu_val : ctx.v u = 0 := by
    have hua_val : ctx.v (u * a) = 0 :=
      addValuation_eq_zero_of_sub_one_pos ctx.v (by
        rw [hua, add_sub_cancel_left, ctx.v.map_mul, addValuation_eight ctx.v ctx.hv2]
        have hpos : (0 : WithTop ℤ) < ((3 * (2 * (t : ℤ) - 1) : ℤ) : WithTop ℤ) :=
          WithTop.coe_lt_coe.mpr (by have := ctx.ht; omega)
        have hle : ((3 * (2 * (t : ℤ) - 1) : ℤ) : WithTop ℤ) ≤
            ((3 * (2 * (t : ℤ) - 1) : ℤ) : WithTop ℤ) + ctx.v m := by
          simpa using add_le_add_right hm ((3 * (2 * (t : ℤ) - 1) : ℤ) : WithTop ℤ)
        exact lt_of_lt_of_le hpos hle)
    rw [ctx.v.map_mul, ha, add_zero] at hua_val
    exact hua_val
  have hu_ne : u ≠ 0 := ne_zero_of_addValuation_coe ctx.v hu_val
  -- `u * a` is a square since `v(u*a - 1) ≥ 3(2t-1) ≥ 4t - 1`.
  have hua_hensel : ((4 * t - 1 : ℤ) : WithTop ℤ) ≤ ctx.v (u * a - 1) := by
    rw [hua, add_sub_cancel_left, ctx.v.map_mul, addValuation_eight ctx.v ctx.hv2]
    have h1 : ((4 * (t : ℤ) - 1 : ℤ) : WithTop ℤ) ≤ ((3 * (2 * (t : ℤ) - 1) : ℤ) : WithTop ℤ) :=
      WithTop.coe_le_coe.mpr (by have := ctx.ht; omega)
    have h2 : ((3 * (2 * (t : ℤ) - 1) : ℤ) : WithTop ℤ) ≤
        ((3 * (2 * (t : ℤ) - 1) : ℤ) : WithTop ℤ) + ctx.v m := by
      simpa using add_le_add_right hm ((3 * (2 * (t : ℤ) - 1) : ℤ) : WithTop ℤ)
    exact h1.trans h2
  obtain ⟨s1, hs1, _⟩ := ctx.isSquare_of_val_sub_one_ge hua_hensel
  -- `1 - b/(a*z)` is a square since `v(b/(a*z)) = 2r*(2t-1) - 2 ≥ 4*(2t-1) - 2 ≥ 4t - 1`.
  let b : L := (2 : L) ^ (2 * r) * u
  let eps : L := 1 - b / (a * ctx.z)
  have heps_hensel : ((4 * t - 1 : ℤ) : WithTop ℤ) ≤ ctx.v (eps - 1) := by
    dsimp only [eps, b]
    rw [show 1 - (2 : L) ^ (2 * r) * u / (a * ctx.z) - 1 =
          -((2 : L) ^ (2 * r) * u * (a * ctx.z)⁻¹) by rw [div_eq_mul_inv]; ring,
        ctx.v.map_neg, ctx.v.map_mul, ctx.v.map_mul, ctx.v.map_pow, ctx.hv2, hu_val, add_zero,
        addValuation_inv_coe ctx.v (by rw [ctx.v.map_mul, ha, zero_add, ctx.z_val] : ctx.v (a * ctx.z) = ((2 : ℤ) : WithTop ℤ)),
        nsmul_coe_withTop, ← WithTop.coe_add]
    have hcast : ((2 * r : ℕ) : ℤ) = 2 * (r : ℤ) := by push_cast; ring
    exact WithTop.coe_le_coe.mpr (by rw [hcast]; have := ctx.ht; nlinarith)
  obtain ⟨s2, hs2, _⟩ := ctx.isSquare_of_val_sub_one_ge heps_hensel
  have h2rz_ne : (2 : L) ^ r * ctx.z ≠ 0 := mul_ne_zero (pow_ne_zero r ctx.two_ne_zero) ctx.z_ne_zero
  refine ⟨Units.mk0 ((2 : L) ^ r * ctx.z) h2rz_ne * s1 * s2, ?_⟩
  have hfac : descentElem ctx.z a b = ((2 : L) ^ r * ctx.z) ^ 2 * (u * a) * eps := by
    unfold descentElem
    dsimp only [eps, b]
    rw [mul_pow, ← pow_mul, mul_comm r 2]
    field_simp [ha_ne, ctx.z_ne_zero]
    ring
  rw [hfac, one_mul]
  change ((2 : L) ^ r * ctx.z) ^ 2 * (u * a) * eps = ((2 : L) ^ r * ctx.z * (s1 : L) * (s2 : L)) ^ 2
  rw [← hs1, ← hs2]
  ring

/-- **∞, `k = 2`**: if `b = 4 * u`, `v(a) = 0`, `u * a = 5 + 8 * m` with `0 ≤ v(m)`,
    and `a - u = 4 * q` with `0 ≤ v(q)`, then `δ(a, b) = 5 * (1 - 4 / z) * s^2`. -/
theorem inf_k_eq_two_sq_class {a u m q : L}
    (ha : ctx.v a = 0) (hm : (0 : WithTop ℤ) ≤ ctx.v m) (hq : (0 : WithTop ℤ) ≤ ctx.v q)
    (hua : u * a = 5 + 8 * m) (hau : a - u = 4 * q) :
    ∃ s : Lˣ, descentElem ctx.z a (4 * u) = (ctx.fiveOneSubFourDivZU : L) * (s : L) ^ 2 := by
  have ha_ne : a ≠ 0 := ne_zero_of_addValuation_coe ctx.v ha
  -- `(u * a) / 5 = 1 + 8 * m / 5` is a square.
  let ua5 : L := u * a / 5
  have hinv5 : ctx.v ((5 : L)⁻¹) = 0 := by simpa using addValuation_inv_coe ctx.v ctx.five_val
  have hua5_hensel : ((4 * t - 1 : ℤ) : WithTop ℤ) ≤ ctx.v (ua5 - 1) := by
    dsimp only [ua5]
    rw [hua, show (5 + 8 * m) / 5 - 1 = 8 * m * (5 : L)⁻¹ by field_simp [ctx.five_ne_zero]; ring,
        ctx.v.map_mul, ctx.v.map_mul, addValuation_eight ctx.v ctx.hv2, hinv5, add_zero]
    have h1 : ((4 * (t : ℤ) - 1 : ℤ) : WithTop ℤ) ≤ ((3 * (2 * (t : ℤ) - 1) : ℤ) : WithTop ℤ) :=
      WithTop.coe_le_coe.mpr (by have := ctx.ht; omega)
    have h2 : ((3 * (2 * (t : ℤ) - 1) : ℤ) : WithTop ℤ) ≤
        ((3 * (2 * (t : ℤ) - 1) : ℤ) : WithTop ℤ) + ctx.v m := by
      simpa using add_le_add_right hm ((3 * (2 * (t : ℤ) - 1) : ℤ) : WithTop ℤ)
    exact h1.trans h2
  obtain ⟨s1, hs1, _⟩ := ctx.isSquare_of_val_sub_one_ge hua5_hensel
  -- `(1 - 4u/(az)) / (1 - 4/z) = 1 + 16*q / (a*z*(1 - 4/z))` is a square!
  let eps : L := (1 - 4 * u / (a * ctx.z)) / (1 - (4 : L) / ctx.z)
  have hden_val : ctx.v (a * ctx.z * (1 - (4 : L) / ctx.z)) = ((2 : ℤ) : WithTop ℤ) := by
    rw [ctx.v.map_mul, ctx.v.map_mul, ha, zero_add, ctx.z_val, ctx.oneSubFourDivZ_val, add_zero]
  have h16_val : ctx.v (16 : L) = ((4 * (2 * t - 1) : ℤ) : WithTop ℤ) := by
    rw [show (16 : L) = 4 * 4 by norm_num, ctx.v.map_mul, addValuation_four ctx.v ctx.hv2,
        ← WithTop.coe_add]
    congr 1; ring
  have heps_hensel : ((4 * t - 1 : ℤ) : WithTop ℤ) ≤ ctx.v (eps - 1) := by
    have heq : eps - 1 = 16 * q * (a * ctx.z * (1 - (4 : L) / ctx.z))⁻¹ := by
      dsimp only [eps]
      have hnum : (1 - 4 * u / (a * ctx.z)) - (1 - (4 : L) / ctx.z) = 4 * (a - u) / (a * ctx.z) := by
        field_simp [ha_ne, ctx.z_ne_zero]; ring
      rw [div_sub_one ctx.oneSubFourDivZ_ne_zero, hnum, hau]
      field_simp [ha_ne, ctx.z_ne_zero, ctx.oneSubFourDivZ_ne_zero]
      ring
    rw [heq, ctx.v.map_mul, ctx.v.map_mul, h16_val, addValuation_inv_coe ctx.v hden_val]
    have h1 : ((4 * (t : ℤ) - 1 : ℤ) : WithTop ℤ) ≤
        ((4 * (2 * (t : ℤ) - 1) : ℤ) : WithTop ℤ) + ((-2 : ℤ) : WithTop ℤ) := by
      rw [← WithTop.coe_add]
      exact WithTop.coe_le_coe.mpr (by have := ctx.ht; omega)
    have h2 : ((4 * (2 * (t : ℤ) - 1) : ℤ) : WithTop ℤ) + ((-2 : ℤ) : WithTop ℤ) ≤
        ((4 * (2 * (t : ℤ) - 1) : ℤ) : WithTop ℤ) + (ctx.v q + ((-2 : ℤ) : WithTop ℤ)) :=
      add_le_add_right (by simpa using add_le_add_left hq ((-2 : ℤ) : WithTop ℤ)) _
    simpa [add_assoc] using h1.trans h2
  obtain ⟨s2, hs2, _⟩ := ctx.isSquare_of_val_sub_one_ge heps_hensel
  have h2z_ne : (2 : L) * ctx.z ≠ 0 := mul_ne_zero ctx.two_ne_zero ctx.z_ne_zero
  refine ⟨Units.mk0 ((2 : L) * ctx.z) h2z_ne * s1 * s2, ?_⟩
  have hfac : descentElem ctx.z a (4 * u) =
      ((5 : L) * (1 - (4 : L) / ctx.z)) * (((2 : L) * ctx.z) ^ 2 * ua5 * eps) := by
    have hcancel : ((5 : L) * (1 - (4 : L) / ctx.z)) * (((2 : L) * ctx.z) ^ 2 * ua5 * eps) =
        ((2 : L) * ctx.z) ^ 2 * (u * a) * (1 - 4 * u / (a * ctx.z)) := by
      dsimp only [ua5, eps]
      calc ((5 : L) * (1 - (4 : L) / ctx.z)) * (((2 : L) * ctx.z) ^ 2 * (u * a / 5) *
              ((1 - 4 * u / (a * ctx.z)) / (1 - (4 : L) / ctx.z)))
          = ((2 : L) * ctx.z) ^ 2 * (5 * (u * a / 5)) *
              ((1 - (4 : L) / ctx.z) * ((1 - 4 * u / (a * ctx.z)) / (1 - (4 : L) / ctx.z))) := by ring
        _ = ((2 : L) * ctx.z) ^ 2 * (u * a) * (1 - 4 * u / (a * ctx.z)) := by
              rw [mul_div_cancel₀ _ ctx.five_ne_zero, mul_div_cancel₀ _ ctx.oneSubFourDivZ_ne_zero]
    rw [hcancel]
    unfold descentElem
    field_simp [ha_ne, ctx.z_ne_zero]
    ring
  rw [hfac]
  change (5 : L) * (1 - (4 : L) / ctx.z) * (((2 : L) * ctx.z) ^ 2 * ua5 * eps) =
    (5 : L) * (1 - (4 : L) / ctx.z) * ((2 : L) * ctx.z * (s1 : L) * (s2 : L)) ^ 2
  rw [← hs1, ← hs2]
  ring

/-- **Unified 4-class `C_t(ℚ_2)` image theorem**: under ANY square-killing homomorphism
    `sig : Lˣ →* A`, every point in the 4 `C_t(ℚ_2)` families lands in the 4-element set
    `{sig d0U, sig (d0U * oneSubTwoZU), sig 1, sig fiveOneSubFourDivZU}`. -/
inductive CtQ2Point : Type _
  | disk0FourDvd (w : L) (hw : (0 : WithTop ℤ) ≤ ctx.v w)
  | disk0TwoModFour (w : L) (hw : (0 : WithTop ℤ) ≤ ctx.v w)
  | infGeFour (r : ℕ) (hr : 2 ≤ r) (a u m : L)
      (ha : ctx.v a = 0) (hm : (0 : WithTop ℤ) ≤ ctx.v m) (hua : u * a = 1 + 8 * m)
  | infEqTwo (a u m q : L)
      (ha : ctx.v a = 0) (hm : (0 : WithTop ℤ) ≤ ctx.v m) (hq : (0 : WithTop ℤ) ≤ ctx.v q)
      (hua : u * a = 5 + 8 * m) (hau : a - u = 4 * q)

/-- The descent element `δ ∈ Lˣ` associated to a `CtQ2Point`. -/
noncomputable def CtQ2Point.delta : ctx.CtQ2Point → Lˣ
  | .disk0FourDvd w hw =>
      Units.mk0 (descentElem ctx.z (4 * w) 1) (by
        obtain ⟨s, hs⟩ := ctx.disk0_four_dvd_sq_class hw
        rw [hs]; exact mul_ne_zero ctx.d0_ne_zero (pow_ne_zero 2 s.ne_zero))
  | .disk0TwoModFour w hw =>
      Units.mk0 (descentElem ctx.z (2 + 4 * w) 1) (by
        obtain ⟨s, hs⟩ := ctx.disk0_two_mod_four_sq_class hw
        rw [hs]; exact mul_ne_zero (ctx.d0U * ctx.oneSubTwoZU).ne_zero (pow_ne_zero 2 s.ne_zero))
  | .infGeFour r hr a u m ha hm hua =>
      Units.mk0 (descentElem ctx.z a ((2 : L) ^ (2 * r) * u)) (by
        obtain ⟨s, hs⟩ := ctx.inf_k_ge_four_sq_class hr ha hm hua
        rw [hs]; exact mul_ne_zero one_ne_zero (pow_ne_zero 2 s.ne_zero))
  | .infEqTwo a u m q ha hm hq hua hau =>
      Units.mk0 (descentElem ctx.z a (4 * u)) (by
        obtain ⟨s, hs⟩ := ctx.inf_k_eq_two_sq_class ha hm hq hua hau
        rw [hs]; exact mul_ne_zero ctx.fiveOneSubFourDivZU.ne_zero (pow_ne_zero 2 s.ne_zero))

/-- Every `CtQ2Point` has `sig δ` inside the 4-element local image set. -/
theorem ct_q2_four_class_cover {A : Type*} [CommGroup A] [DecidableEq A]
    (sig : Lˣ →* A) (hsq : ∀ u : Lˣ, sig (u ^ 2) = 1) (P : ctx.CtQ2Point) :
    sig (P.delta) ∈
      ({sig ctx.d0U, sig (ctx.d0U * ctx.oneSubTwoZU), sig 1, sig ctx.fiveOneSubFourDivZU} : Finset A) := by
  have hkill : ∀ x s : Lˣ, sig (x * s ^ 2) = sig x := fun x s => by
    rw [map_mul, hsq s, mul_one]
  cases P with
  | disk0FourDvd w hw =>
    obtain ⟨s, hs⟩ := ctx.disk0_four_dvd_sq_class hw
    have hu : CtQ2Point.delta ctx (.disk0FourDvd w hw) = ctx.d0U * s ^ 2 := by
      apply Units.ext; simpa [CtQ2Point.delta] using hs
    rw [hu, hkill]; simp
  | disk0TwoModFour w hw =>
    obtain ⟨s, hs⟩ := ctx.disk0_two_mod_four_sq_class hw
    have hu : CtQ2Point.delta ctx (.disk0TwoModFour w hw) = (ctx.d0U * ctx.oneSubTwoZU) * s ^ 2 := by
      apply Units.ext; simpa [CtQ2Point.delta] using hs
    rw [hu, hkill]; simp
  | infGeFour r hr a u m ha hm hua =>
    obtain ⟨s, hs⟩ := ctx.inf_k_ge_four_sq_class hr ha hm hua
    have hu : CtQ2Point.delta ctx (.infGeFour r hr a u m ha hm hua) = 1 * s ^ 2 := by
      apply Units.ext; simpa [CtQ2Point.delta] using hs
    rw [hu, hkill]; simp
  | infEqTwo a u m q ha hm hq hua hau =>
    obtain ⟨s, hs⟩ := ctx.inf_k_eq_two_sq_class ha hm hq hua hau
    have hu : CtQ2Point.delta ctx (.infEqTwo a u m q ha hm hq hua hau) = ctx.fiveOneSubFourDivZU * s ^ 2 := by
      apply Units.ext; simpa [CtQ2Point.delta] using hs
    rw [hu, hkill]; simp

end RamifiedQ2Ctx

/-! ### Part 3c: Self-contained `Fhom` mod-8 classification for `∞`-points of `C_t(ℚ_2)` -/

/-- Homogenization `Fhom t a b = b^{2t-1} + 4 ∑_{j=0}^{2t-2} a^{j+1} b^{2t-2-j}`. -/
def Fhom (t : ℕ) (a b : ℤ) : ℤ :=
  b ^ (2 * t - 1) + 4 * ∑ j ∈ Finset.range (2 * t - 1), a ^ (j + 1) * b ^ (2 * t - 2 - j)

private theorem int_pow_emod (a : ℤ) (n : ℕ) (m : ℤ) : a ^ n % m = (a % m) ^ n % m := by
  induction n with
  | zero => simp
  | succ n ih => rw [pow_succ, pow_succ, Int.mul_emod, ih]; simp [Int.mul_emod]

private theorem odd_pow_mod_eight {a : ℤ} (ha : Odd a) (n : ℕ) :
    a ^ n % 8 = if n % 2 = 0 then 1 else a % 8 := by
  have ha2 : a ^ 2 % 8 = 1 := by
    rcases ha with ⟨m, rfl⟩
    have hev : Even (m * (m + 1)) := by
      rcases Int.even_or_odd m with ⟨r, rfl⟩ | ⟨r, rfl⟩
      · exact ⟨r * (2 * r + 1), by ring⟩
      · exact ⟨(2 * r + 1) * (r + 1), by ring⟩
    rcases hev with ⟨s, hs⟩
    have : (2 * m + 1) ^ 2 = 8 * s + 1 := by linarith
    rw [this]; omega
  have hmod : a ^ n = (a ^ 2) ^ (n / 2) * a ^ (n % 2) := by
    rw [← pow_mul, ← pow_add, Nat.div_add_mod]
  rw [hmod, Int.mul_emod, int_pow_emod, ha2, one_pow]
  rcases Nat.mod_two_eq_zero_or_one n with h | h <;> simp [h]

private theorem Fhom_split_two {t : ℕ} (ht : 2 ≤ t) (a b : ℤ) :
    Fhom t a b =
      b ^ (2 * t - 1) +
      4 * (∑ j ∈ Finset.range (2 * t - 3), a ^ (j + 1) * b ^ (2 * t - 2 - j)) +
      4 * a ^ (2 * t - 2) * b +
      4 * a ^ (2 * t - 1) := by
  unfold Fhom
  have h1 : 2 * t - 1 = (2 * t - 2) + 1 := by omega
  have h2 : 2 * t - 2 = (2 * t - 3) + 1 := by omega
  rw [h1, Finset.sum_range_succ, h2, Finset.sum_range_succ]
  simp only [show 2 * t - 3 + 1 - (2 * t - 3 + 1) = 0 by omega,
             show 2 * t - 3 + 1 - (2 * t - 3) = 1 by omega,
             pow_zero, pow_one, mul_one]
  ring

private theorem odd_sq_mod_eight {W : ℤ} (hW : Odd W) : W ^ 2 % 8 = 1 := by
  rw [odd_pow_mod_eight hW]; simp

/-- Complete `∞`-point classification for integer coordinates `(a, b = 2^k * u)` satisfying
    `W^2 = b * Fhom t a b`: `k` is even, and either (`k ≥ 4 ∧ (u * a) % 8 = 1`) or
    (`k = 2 ∧ (u * a) % 8 = 5 ∧ 4 ∣ a - u`). -/
theorem ct_q2_inf_classification_int {t k : ℕ} (ht : 2 ≤ t) (hk : 1 ≤ k) {a u : ℤ}
    (ha : Odd a) (hu : Odd u)
    (hsq : ∃ W : ℤ, W ^ 2 = ((2 : ℤ) ^ k * u) * Fhom t a ((2 : ℤ) ^ k * u)) :
    Even k ∧
      ((4 ≤ k ∧ (u * a) % 8 = 1) ∨ (k = 2 ∧ (u * a) % 8 = 5 ∧ (4 : ℤ) ∣ a - u)) := by
  set b : ℤ := (2 : ℤ) ^ k * u with hb_def
  -- Helper: no square equals `2^(2m+1) * q` for odd `q`.
  have hne_odd : ∀ m : ℕ, ∀ q : ℤ, Odd q → ¬ ∃ W : ℤ, W ^ 2 = (2 : ℤ) ^ (2 * m + 1) * q := by
    intro m
    induction m with
    | zero =>
      intro q hq ⟨W, hW⟩
      have hWe : (2 : ℤ) ∣ W := by
        rcases Int.even_or_odd W with h | h
        · exact even_iff_two_dvd.mp h
        · exfalso; exact Int.not_even_iff_odd.mpr h.pow ⟨q, by rw [hW]; ring⟩
      rcases hWe with ⟨W₁, rfl⟩
      exact Int.not_even_iff_odd.mpr hq (even_iff_two_dvd.mpr ⟨W₁ ^ 2, by ring_nf at hW; linarith⟩)
    | succ m ih =>
      intro q hq ⟨W, hW⟩
      have hWe : (2 : ℤ) ∣ W := by
        rcases Int.even_or_odd W with h | h
        · exact even_iff_two_dvd.mp h
        · exfalso
          exact Int.not_even_iff_odd.mpr h.pow
            ⟨(2 : ℤ) ^ (2 * m + 2) * q, by
              rw [hW, show 2 * (m + 1) + 1 = (2 * m + 2) + 1 by omega, pow_succ]; ring⟩
      rcases hWe with ⟨W₁, rfl⟩
      refine ih q hq ⟨W₁, ?_⟩
      have hmul : (4 : ℤ) * W₁ ^ 2 = 4 * ((2 : ℤ) ^ (2 * m + 1) * q) := by
        calc (4 : ℤ) * W₁ ^ 2 = (2 * W₁) ^ 2 := by ring
          _ = (2 : ℤ) ^ (2 * (m + 1) + 1) * q := hW
          _ = 4 * ((2 : ℤ) ^ (2 * m + 1) * q) := by
            rw [show 2 * (m + 1) + 1 = (2 * m + 1) + 2 by omega, pow_add]; ring
      linarith
  -- Helper: if `W^2 = 2^(2r) * Q` with `Q` odd, then `Q % 8 = 1`.
  have hodd_of_even_sq : ∀ r : ℕ, ∀ Q : ℤ, Odd Q →
      (∃ W : ℤ, W ^ 2 = (2 : ℤ) ^ (2 * r) * Q) → Q % 8 = 1 := by
    intro r
    induction r with
    | zero =>
      intro Q hQ ⟨W, hW⟩
      simp only [Nat.mul_zero, pow_zero, one_mul] at hW
      have hWo : Odd W := by
        rcases Int.even_or_odd W with h | h
        · exfalso; exact Int.not_even_iff_odd.mpr hQ (by rw [← hW]; exact h.pow_of_ne_zero (by decide))
        · exact h
      rw [← hW]; exact odd_sq_mod_eight hWo
    | succ r ih =>
      intro Q hQ ⟨W, hW⟩
      have hWe : (2 : ℤ) ∣ W := by
        rcases Int.even_or_odd W with h | h
        · exact even_iff_two_dvd.mp h
        · exfalso
          exact Int.not_even_iff_odd.mpr h.pow
            ⟨(2 : ℤ) ^ (2 * r + 1) * Q, by
              rw [hW, show 2 * (r + 1) = (2 * r + 1) + 1 by omega, pow_succ]; ring⟩
      rcases hWe with ⟨W₁, rfl⟩
      refine ih Q hQ ⟨W₁, ?_⟩
      have hmul : (4 : ℤ) * W₁ ^ 2 = 4 * ((2 : ℤ) ^ (2 * r) * Q) := by
        calc (4 : ℤ) * W₁ ^ 2 = (2 * W₁) ^ 2 := by ring
          _ = (2 : ℤ) ^ (2 * (r + 1)) * Q := hW
          _ = 4 * ((2 : ℤ) ^ (2 * r) * Q) := by
            rw [show 2 * (r + 1) = 2 * r + 2 by omega, pow_add]; ring
      linarith
  -- Step 1: `k` must be even.
  have hk_even : Even k := by
    rcases Nat.even_or_odd k with hev | ⟨m, hm⟩
    · exact hev
    · exfalso
      have hb_even : (2 : ℤ) ∣ b := ⟨(2 : ℤ) ^ (k - 1) * u, by
        have hkpow : (2 : ℤ) ^ k = (2 : ℤ) ^ (k - 1) * 2 := by
          conv_lhs => rw [show k = (k - 1) + 1 by omega]
          rw [pow_succ]
        rw [hb_def, hkpow]; ring⟩
      have hpow_dvd : (8 : ℤ) ∣ b ^ (2 * t - 1) :=
        calc (8 : ℤ) = (2 : ℤ) ^ 3 := by norm_num
          _ ∣ b ^ 3 := pow_dvd_pow_of_dvd hb_even 3
          _ ∣ b ^ (2 * t - 1) := pow_dvd_pow b (by omega)
      have hsum_dvd : (2 : ℤ) ∣ ∑ j ∈ Finset.range (2 * t - 3), a ^ (j + 1) * b ^ (2 * t - 2 - j) :=
        Finset.dvd_sum fun j hj => by
          have := Finset.mem_range.mp hj
          exact dvd_mul_of_dvd_right (dvd_trans hb_even (dvd_pow_self b (by omega))) _
      rcases hpow_dvd with ⟨r1, hr1⟩
      rcases hsum_dvd with ⟨r2, hr2⟩
      rcases hb_even with ⟨r3, hr3⟩
      let q0 : ℤ := a ^ (2 * t - 1) + 2 * (r1 + r2 + a ^ (2 * t - 2) * r3)
      have hF : Fhom t a b = 4 * q0 := by
        rw [Fhom_split_two ht a b, hr1, hr2, hr3]; dsimp only [q0]; ring
      have hq0 : Odd q0 := by
        rcases ha.pow (n := 2 * t - 1) with ⟨s, hs⟩
        exact ⟨s + (r1 + r2 + a ^ (2 * t - 2) * r3), by dsimp only [q0]; linarith⟩
      have hfac : b * Fhom t a b = (2 : ℤ) ^ (2 * (m + 1) + 1) * (u * q0) := by
        rw [hF, hb_def, hm, show 2 * (m + 1) + 1 = (2 * m + 1) + 2 by omega, pow_add]; ring
      rw [hfac] at hsq
      exact hne_odd (m + 1) (u * q0) (hu.mul hq0) hsq
  refine ⟨hk_even, ?_⟩
  rcases hk_even with ⟨r, hr⟩
  have hr1 : 1 ≤ r := by omega
  by_cases hgeq4 : 4 ≤ k
  · -- Case `k ≥ 4` even: `(u * a) % 8 = 1`
    left
    refine ⟨hgeq4, ?_⟩
    have h16 : (16 : ℤ) ∣ b :=
      calc (16 : ℤ) = (2 : ℤ) ^ 4 := by norm_num
        _ ∣ (2 : ℤ) ^ k := pow_dvd_pow 2 hgeq4
        _ ∣ b := dvd_mul_right _ _
    have hpow_dvd : (32 : ℤ) ∣ b ^ (2 * t - 1) :=
      calc (32 : ℤ) ∣ 16 ^ 3 := by norm_num
        _ ∣ b ^ 3 := pow_dvd_pow_of_dvd h16 3
        _ ∣ b ^ (2 * t - 1) := pow_dvd_pow b (by omega)
    have hsum_dvd : (8 : ℤ) ∣ ∑ j ∈ Finset.range (2 * t - 3), a ^ (j + 1) * b ^ (2 * t - 2 - j) :=
      Finset.dvd_sum fun j hj => by
        have := Finset.mem_range.mp hj
        exact dvd_mul_of_dvd_right (dvd_trans (by norm_num : (8 : ℤ) ∣ 16) (dvd_trans h16 (dvd_pow_self b (by omega)))) _
    rcases hpow_dvd with ⟨r1, hr1'⟩
    rcases hsum_dvd with ⟨r2, hr2'⟩
    rcases h16 with ⟨r3, hr3'⟩
    let Q : ℤ := 8 * (r1 + r2 + 2 * a ^ (2 * t - 2) * r3) + a ^ (2 * t - 1)
    have hF : Fhom t a b = 4 * Q := by rw [Fhom_split_two ht a b, hr1', hr2', hr3']; dsimp only [Q]; ring
    have hfac : b * Fhom t a b = (2 : ℤ) ^ (2 * (r + 1)) * (u * Q) := by
      rw [hF, hb_def, hr, show 2 * (r + 1) = (r + r) + 2 by omega, pow_add]; ring
    have hQ_odd : Odd Q := by
      rcases ha.pow (n := 2 * t - 1) with ⟨s, hs⟩
      exact ⟨4 * (r1 + r2 + 2 * a ^ (2 * t - 2) * r3) + s, by dsimp only [Q]; linarith⟩
    have hmod1 : (u * Q) % 8 = 1 := hodd_of_even_sq (r + 1) (u * Q) (hu.mul hQ_odd) (by rwa [← hfac])
    have ha_pow1 : a ^ (2 * t - 1) % 8 = a % 8 := by rw [odd_pow_mod_eight ha, ite_eq_right (by omega)]
    have hQ_mod : Q % 8 = a % 8 := by dsimp only [Q]; omega
    rw [Int.mul_emod, hQ_mod, ← Int.mul_emod] at hmod1
    exact hmod1
  · -- Case `k = 2`: `(u * a) % 8 = 5` and `4 ∣ a - u`
    right
    have hk2 : k = 2 := by omega
    have hb4 : b = 4 * u := by rw [hb_def, hk2]; norm_num
    have hpow_dvd : (32 : ℤ) ∣ b ^ (2 * t - 1) :=
      calc (32 : ℤ) ∣ 64 := by norm_num
        _ = (4 : ℤ) ^ 3 := by norm_num
        _ ∣ b ^ 3 := pow_dvd_pow_of_dvd ⟨u, hb4⟩ 3
        _ ∣ b ^ (2 * t - 1) := pow_dvd_pow b (by omega)
    have hsum_dvd : (8 : ℤ) ∣ ∑ j ∈ Finset.range (2 * t - 3), a ^ (j + 1) * b ^ (2 * t - 2 - j) :=
      Finset.dvd_sum fun j hj => by
        have := Finset.mem_range.mp hj
        have h16 : (16 : ℤ) ∣ b ^ (2 * t - 2 - j) :=
          calc (16 : ℤ) = (4 : ℤ) ^ 2 := by norm_num
            _ ∣ b ^ 2 := pow_dvd_pow_of_dvd ⟨u, hb4⟩ 2
            _ ∣ b ^ (2 * t - 2 - j) := pow_dvd_pow b (by omega)
        exact dvd_mul_of_dvd_right (dvd_trans (by norm_num : (8 : ℤ) ∣ 16) h16) _
    rcases hpow_dvd with ⟨r1, hr1'⟩
    rcases hsum_dvd with ⟨r2, hr2'⟩
    let Q : ℤ := 8 * r1 + 8 * r2 + a ^ (2 * t - 2) * (4 * u) + a ^ (2 * t - 1)
    have hF : Fhom t a b = 4 * Q := by rw [Fhom_split_two ht a b, hr1', hr2', hb4]; dsimp only [Q]; ring
    have hfac : b * Fhom t a b = (2 : ℤ) ^ (2 * 2) * (u * Q) := by
      rw [hF, hb4]; ring
    have hQ_odd : Odd Q := by
      rcases ha.pow (n := 2 * t - 1) with ⟨s, hs⟩
      exact ⟨4 * r1 + 4 * r2 + a ^ (2 * t - 2) * (2 * u) + s, by dsimp only [Q]; linarith⟩
    have hmod1 : (u * Q) % 8 = 1 := hodd_of_even_sq 2 (u * Q) (hu.mul hQ_odd) (by rwa [← hfac])
    have ha_pow1 : a ^ (2 * t - 1) % 8 = a % 8 := by rw [odd_pow_mod_eight ha, ite_eq_right (by omega)]
    have ha_pow2 : a ^ (2 * t - 2) % 8 = 1 := by rw [odd_pow_mod_eight ha, ite_eq_left (by omega)]
    have hQ_mod : Q % 8 = (4 + a) % 8 := by
      have h1 : (a ^ (2 * t - 2) * (4 * u)) % 8 = 4 := by
        rw [Int.mul_emod, ha_pow2]; rcases hu with ⟨m, rfl⟩; omega
      have hQeq : Q = 8 * (r1 + r2) + a ^ (2 * t - 2) * (4 * u) + a ^ (2 * t - 1) := by
        dsimp only [Q]; ring
      rw [hQeq]; omega
    have hu4 : (u * 4) % 8 = 4 := by rcases hu with ⟨m, rfl⟩; omega
    have hua5 : (u * a) % 8 = 5 := by
      rw [Int.mul_emod, hQ_mod, ← Int.mul_emod, mul_add] at hmod1
      omega
    have h4dvd : (4 : ℤ) ∣ a - u := by
      have ha4 : a % 4 = 1 ∨ a % 4 = 3 := by rcases ha with ⟨m, rfl⟩; omega
      have hu4' : u % 4 = 1 ∨ u % 4 = 3 := by rcases hu with ⟨m, rfl⟩; omega
      have hprod4 : (u * a) % 4 = 1 := by omega
      rcases ha4 with h1 | h1 <;> rcases hu4' with h2 | h2
      · omega
      · rw [Int.mul_emod, h1, h2] at hprod4; norm_num at hprod4
      · rw [Int.mul_emod, h1, h2] at hprod4; norm_num at hprod4
      · omega
    exact ⟨hk2, hua5, h4dvd⟩

/-! ### Part 4: Mirror of `P2Cert` / `P2LocalTie` and concrete instantiation -/

/-- `p = 2` local-image certificate (mirrored verbatim from `drafts/wall2_descent_pipeline.lean`). -/
structure P2Cert where
  s : Nat
  m : Nat
  colSigs : List Nat
  allowed : List Nat
  deriving Repr

/-- Explicitly named `p = 2` local-image obligation tying `P2Cert` to a square-killing
    local homomorphism `sig2 : Kˣ →* Multiplicative (Fin m → ZMod 2)`
    (mirrored verbatim from `drafts/wall2_descent_pipeline.lean`). -/
structure P2LocalTie {K : Type*} [Field K] {s : Nat} (β : Fin s → Kˣ) (cert : P2Cert) where
  hs : cert.colSigs.length = s
  hcols_lt : ∀ col ∈ cert.colSigs, col < 2 ^ cert.m
  sig2 : Kˣ →* Multiplicative (Fin cert.m → ZMod 2)
  hsig_sq : ∀ u : Kˣ, sig2 (u ^ 2) = 1
  hcol_bit : ∀ (k : Fin cert.m) (j : Fin cert.colSigs.length),
    (if (cert.colSigs[j]).testBit k.val then (1 : ZMod 2) else 0) =
      Multiplicative.toAdd (sig2 (β (Fin.cast hs j))) k
  h_allowed : ∀ (δ : Kˣ) (d : Nat),
    (∀ k : Nat, d.testBit k =
      if hk : k < cert.m then
        decide (Multiplicative.toAdd (sig2 δ) ⟨k, hk⟩ = 1)
      else false) →
    d ∈ cert.allowed

/-- XOR combination of column bitmasks selected by `c`. -/
def xorMaskAux : List Nat → Nat → Nat
  | [], _ => 0
  | col :: rest, c =>
    (if c % 2 == 1 then col else 0) ^^^ xorMaskAux rest (c / 2)

def xorMask (cols : List Nat) (c : Nat) : Nat :=
  xorMaskAux cols c

def survivesP2 (cert : P2Cert) (c : Nat) : Bool :=
  decide (xorMask cert.colSigs c ∈ cert.allowed)

/-- Concrete `P2LocalTie` constructor from a square-killing `sig2` homomorphism on `Lˣ`
    whose 4-class `C_t(ℚ_2)` image is verified to lie in `cert.allowed`. -/
def mkP2LocalTie_of_q2_basis {L : Type*} [Field L] {s : Nat}
    (β : Fin s → Lˣ) (cert : P2Cert)
    (hs : cert.colSigs.length = s)
    (hcols_lt : ∀ col ∈ cert.colSigs, col < 2 ^ cert.m)
    (sig2 : Lˣ →* Multiplicative (Fin cert.m → ZMod 2))
    (hsig_sq : ∀ u : Lˣ, sig2 (u ^ 2) = 1)
    (hcol_bit : ∀ (k : Fin cert.m) (j : Fin cert.colSigs.length),
      (if (cert.colSigs[j]).testBit k.val then (1 : ZMod 2) else 0) =
        Multiplicative.toAdd (sig2 (β (Fin.cast hs j))) k)
    (h_allowed_sig : ∀ δ : Lˣ,
      ∀ d : Nat,
        (∀ k : Nat, d.testBit k =
          if hk : k < cert.m then
            decide (Multiplicative.toAdd (sig2 δ) ⟨k, hk⟩ = 1)
          else false) →
        d ∈ cert.allowed) :
    P2LocalTie β cert :=
  ⟨hs, hcols_lt, sig2, hsig_sq, hcol_bit, h_allowed_sig⟩

/-- Canonical `Nat` bitmask encoding of a `Fin m → ZMod 2` signature vector. -/
def sigToNat {m : Nat} (v : Fin m → ZMod 2) : Nat :=
  ∑ k : Fin m, if v k = 1 then 2 ^ k.val else 0

private theorem testBit_add_of_and_eq_zero : ∀ a b : Nat, a &&& b = 0 →
    ∀ k : Nat, (a + b).testBit k = (a.testBit k || b.testBit k) := by
  intro a b
  induction a using Nat.strongRecOn generalizing b with
  | ind a ih =>
    intro hand k
    by_cases ha0 : a = 0
    · subst ha0; simp
    · by_cases hb0 : b = 0
      · subst hb0; simp
      · have hmod_and : (a % 2) &&& (b % 2) = 0 := by
          have h0 := congrArg (fun x => x.testBit 0) hand
          rw [Nat.testBit_and, Nat.zero_testBit, Nat.testBit_zero, Nat.testBit_zero] at h0
          have h1 : a % 2 < 2 := Nat.mod_lt _ (by decide)
          have h2 : b % 2 < 2 := Nat.mod_lt _ (by decide)
          interval_cases (a % 2) <;> interval_cases (b % 2) <;> simp_all
        have hcarry : a % 2 + b % 2 < 2 := by
          have h1 : a % 2 < 2 := Nat.mod_lt _ (by decide)
          have h2 : b % 2 < 2 := Nat.mod_lt _ (by decide)
          interval_cases (a % 2) <;> interval_cases (b % 2) <;> simp_all
        have hdiv_and : (a / 2) &&& (b / 2) = 0 := by
          apply Nat.eq_of_testBit_eq
          intro j
          have hj := congrArg (fun x => x.testBit (j + 1)) hand
          rw [Nat.testBit_and, Nat.zero_testBit, Nat.testBit_succ, Nat.testBit_succ] at hj
          rw [Nat.testBit_and, Nat.zero_testBit]
          exact hj
        have hsum_eq : a + b = 2 * (a / 2 + b / 2) + (a % 2 + b % 2) := by omega
        have hlt : a / 2 < a := Nat.div_lt_self (Nat.pos_of_ne_zero ha0) (by decide)
        cases k with
        | zero =>
          rw [Nat.testBit_zero, Nat.testBit_zero, Nat.testBit_zero]
          have h1 : a % 2 < 2 := Nat.mod_lt _ (by decide)
          have h2 : b % 2 < 2 := Nat.mod_lt _ (by decide)
          have hmod_sum : (a + b) % 2 = a % 2 + b % 2 := by omega
          rw [hmod_sum]
          interval_cases (a % 2) <;> interval_cases (b % 2) <;> simp_all
        | succ k =>
          rw [Nat.testBit_succ, Nat.testBit_succ, Nat.testBit_succ]
          have hdiv_sum : (a + b) / 2 = a / 2 + b / 2 := by omega
          rw [hdiv_sum]
          exact ih (a / 2) hlt (b / 2) hdiv_and k

private theorem testBit_sigToNat_aux {m : Nat} (S : Finset (Fin m)) (v : Fin m → ZMod 2) (k : Nat) :
    (∑ i ∈ S, if v i = 1 then 2 ^ i.val else 0).testBit k =
      if hk : k < m then (decide (⟨k, hk⟩ ∈ S) && decide (v ⟨k, hk⟩ = 1)) else false := by
  classical
  have hdisj : ∀ (a : Nat) (s : Finset (Fin m)),
      (∀ i ∈ s, i.val ≠ a) →
      (∑ i ∈ s, if v i = 1 then 2 ^ i.val else 0).testBit a = false := by
    intro a s hs
    induction s using Finset.induction_on generalizing a with
    | empty => simp
    | @insert i s hi ih =>
      have hi_ne : i.val ≠ a := hs i (Finset.mem_insert_self i s)
      have hs_ne : ∀ j ∈ s, j.val ≠ a := fun j hj => hs j (Finset.mem_insert_of_mem hj)
      rw [Finset.sum_insert hi]
      have hterm : (if v i = 1 then 2 ^ i.val else 0).testBit a = false := by
        split_ifs
        · rw [Nat.testBit_two_pow]; exact decide_eq_false hi_ne
        · simp
      have hadd_and : (if v i = 1 then 2 ^ i.val else 0) &&&
          (∑ j ∈ s, if v j = 1 then 2 ^ j.val else 0) = 0 := by
        apply Nat.eq_of_testBit_eq
        intro b
        rw [Nat.testBit_and, Nat.zero_testBit]
        by_cases hbi : b = i.val
        · subst hbi
          have hf := ih i.val (fun j hj heq => hi ((Fin.ext heq) ▸ hj))
          rw [hf, Bool.and_false]
        · have hf : (if v i = 1 then 2 ^ i.val else 0).testBit b = false := by
            split_ifs
            · rw [Nat.testBit_two_pow]; exact decide_eq_false (Ne.symm hbi)
            · simp
          rw [hf, Bool.false_and]
      rw [testBit_add_of_and_eq_zero _ _ hadd_and a, hterm, ih a hs_ne]; rfl
  by_cases hk : k < m
  · rw [dite_eq_left hk]
    by_cases hmem : (⟨k, hk⟩ : Fin m) ∈ S
    · rw [← Finset.add_sum_erase S _ hmem]
      have hrest : (∑ i ∈ S.erase ⟨k, hk⟩, if v i = 1 then 2 ^ i.val else 0).testBit k = false :=
        hdisj k _ (fun i hi heq => (Finset.ne_of_mem_erase hi) (Fin.ext heq))
      have hadd_and : (if v ⟨k, hk⟩ = 1 then 2 ^ k else 0) &&&
          (∑ i ∈ S.erase ⟨k, hk⟩, if v i = 1 then 2 ^ i.val else 0) = 0 := by
        apply Nat.eq_of_testBit_eq
        intro b
        rw [Nat.testBit_and, Nat.zero_testBit]
        by_cases hbk : b = k
        · subst hbk; rw [hrest, Bool.and_false]
        · have hf : (if v ⟨k, hk⟩ = 1 then 2 ^ k else 0).testBit b = false := by
            split_ifs
            · rw [Nat.testBit_two_pow]; exact decide_eq_false (Ne.symm hbk)
            · simp
          rw [hf, Bool.false_and]
      rw [testBit_add_of_and_eq_zero _ _ hadd_and k, hrest, Bool.or_false]
      simp only [hmem, decide_true, Bool.true_and]
      split_ifs with hv
      · rw [Nat.testBit_two_pow]; simp [hv]
      · simp [hv]
    · simp only [decide_eq_false hmem, Bool.false_and]
      exact hdisj k S (fun i hi heq => hmem (by
        have hEq : i = ⟨k, hk⟩ := Fin.ext heq
        exact hEq ▸ hi))
  · rw [dite_eq_right hk]
    exact hdisj k S (fun i _ heq => hk (heq ▸ i.isLt))

theorem testBit_sigToNat {m : Nat} (v : Fin m → ZMod 2) (k : Nat) :
    (sigToNat v).testBit k = if hk : k < m then decide (v ⟨k, hk⟩ = 1) else false := by
  simpa [sigToNat] using testBit_sigToNat_aux Finset.univ v k

/-- **Concrete `P2LocalTie` instantiation** using `RamifiedQ2Ctx.sig2Concrete`:
    if the 4 local image bitmasks `{sig d0, sig (d0 * (1 - 2z)), sig 1, sig (5 * (1 - 4/z))}`
    are in `cert.allowed`, then every `C_t(ℚ_2)` descent element has its bitmask in `cert.allowed`.
    Note: global verification that the concrete `β_j` of `K_t` in `ℚ_2(z)` match `cert.colSigs`
    (and GRH-free kernel identification for `t = 12, 14..18`) remain global obligations outside
    this local file. -/
noncomputable def mkP2LocalTie_concrete {t : ℕ} {L : Type*}
    [NormedField L] [IsUltrametricDist L] [CompleteSpace L]
    (ctx : RamifiedQ2Ctx t L) {s : Nat}
    (β : Fin s → Lˣ) (cert : P2Cert)
    (hm : cert.m = 2 * t)
    (hs : cert.colSigs.length = s)
    (hcols_lt : ∀ col ∈ cert.colSigs, col < 2 ^ cert.m)
    (hcol_bit : ∀ (k : Fin (2 * t)) (j : Fin cert.colSigs.length),
      (if (cert.colSigs[j]).testBit k.val then (1 : ZMod 2) else 0) =
        Multiplicative.toAdd (ctx.sig2Concrete (β (Fin.cast hs j))) k)
    (h4 : ∀ P : ctx.CtQ2Point,
      sigToNat (Multiplicative.toAdd (ctx.sig2Concrete P.delta)) ∈ cert.allowed)
    (h_global_q2_point : ∀ δ : Lˣ, ∃ P : ctx.CtQ2Point,
      ctx.sig2Concrete δ = ctx.sig2Concrete P.delta) :
    P2LocalTie β cert :=
  let sigCast : Lˣ →* Multiplicative (Fin cert.m → ZMod 2) :=
    { toFun := fun u =>
        Multiplicative.ofAdd (fun k : Fin cert.m =>
          Multiplicative.toAdd (ctx.sig2Concrete u) (Fin.cast hm k))
      map_one' := by
        apply Multiplicative.toAdd.injective
        funext k; simp
      map_mul' := fun x y => by
        apply Multiplicative.toAdd.injective
        funext k; simp [toAdd_mul, Pi.add_apply] }
  { hs := hs
    hcols_lt := hcols_lt
    sig2 := sigCast
    hsig_sq := fun u => by
      apply Multiplicative.toAdd.injective
      funext k
      simp [sigCast, ctx.sig2Concrete_sq]
    hcol_bit := fun k j => by
      simpa [sigCast] using hcol_bit (Fin.cast hm k) j
    h_allowed := fun δ d hd => by
      obtain ⟨P, hP⟩ := h_global_q2_point δ
      have hdeq : d = sigToNat (Multiplicative.toAdd (ctx.sig2Concrete P.delta)) := by
        apply Nat.eq_of_testBit_eq
        intro k
        rw [hd k, testBit_sigToNat]
        by_cases hk : k < cert.m
        · have hk' : k < 2 * t := hm ▸ hk
          simp [hk, hk', sigCast, hP]
        · have hk' : ¬ k < 2 * t := hm ▸ hk
          simp [hk, hk']
      rw [hdeq]
      exact h4 P }

/-- Four-class `allowed` check implies `h4` for `mkP2LocalTie_concrete`. -/
theorem four_class_allowed_implies_h4 {t : ℕ} {L : Type*}
    [NormedField L] [IsUltrametricDist L] [CompleteSpace L]
    (ctx : RamifiedQ2Ctx t L) (allowed : List Nat)
    (hd0 : sigToNat (Multiplicative.toAdd (ctx.sig2Concrete ctx.d0U)) ∈ allowed)
    (hd1 : sigToNat (Multiplicative.toAdd (ctx.sig2Concrete (ctx.d0U * ctx.oneSubTwoZU))) ∈ allowed)
    (h0 : sigToNat (Multiplicative.toAdd (ctx.sig2Concrete 1)) ∈ allowed)
    (hinf : sigToNat (Multiplicative.toAdd (ctx.sig2Concrete ctx.fiveOneSubFourDivZU)) ∈ allowed)
    (P : ctx.CtQ2Point) :
    sigToNat (Multiplicative.toAdd (ctx.sig2Concrete P.delta)) ∈ allowed := by
  have hcov := ctx.ct_q2_four_class_cover ctx.sig2Concrete ctx.sig2Concrete_sq P
  simp only [Finset.mem_insert, Finset.mem_singleton] at hcov
  rcases hcov with h | h | h | h <;> rw [h]
  · exact hd0
  · exact hd1
  · exact h0
  · exact hinf

#print axioms gPoly_eval₂_eq
#print axioms z_pow_eq_neg_four_geom
#print axioms z_geom_identity
#print axioms z_pow_mul_z_add_three
#print axioms one_sub_four_div_z_eq
#print axioms root_val_eq_two
#print axioms geom_val_eq_zero
#print axioms geom_sub_one_val_ge_two
#print axioms pi_val_eq_one
#print axioms pi_pow_eq_two_mul_unit
#print axioms piUnit_val_eq_zero
#print axioms pi_sq_eq_neg_z_div_geom
#print axioms neg_z_eq_pi_sq_mul_geom
#print axioms neg_z_eq_sq_mul_d0
#print axioms d0El_val_eq_zero
#print axioms d0El_sub_one_val_ge_two
#print axioms one_sub_two_z_sub_one_val
#print axioms one_sub_two_z_val
#print axioms four_div_z_val
#print axioms five_val_eq_zero
#print axioms one_sub_four_div_z_val
#print axioms five_mul_one_sub_four_div_z_val
#print axioms five_mul_one_sub_four_div_z_sub_one_val
#print axioms isSquare_one_add_four_mul
#print axioms isSquare_unit_one_add_four_mul
#print axioms padicInt_isSquare_one_add_eight_mul
#print axioms padicInt_exists_unit_sq_one_add_eight_mul
#print axioms RamifiedQ2Ctx.isSquare_of_val_sub_one_ge
#print axioms RamifiedQ2Ctx.henselSubgroup_le_sq
#print axioms RamifiedQ2Ctx.henselSubgroup_mem_U1_sq
#print axioms RamifiedQ2Ctx.u1Basis_spans
#print axioms RamifiedQ2Ctx.u1_sq_val_sub_one
#print axioms RamifiedQ2Ctx.u1Basis_lin_indep
#print axioms RamifiedQ2Ctx.u1ModSqEquiv
#print axioms RamifiedQ2Ctx.sig2Concrete_sq
#print axioms RamifiedQ2Ctx.sig2Concrete_eq_one_of_hensel
#print axioms RamifiedQ2Ctx.sig2Concrete_basis
#print axioms RamifiedQ2Ctx.sig2Concrete_fiveU
#print axioms RamifiedQ2Ctx.disk0_four_dvd_sq_class
#print axioms RamifiedQ2Ctx.disk0_two_mod_four_sq_class
#print axioms RamifiedQ2Ctx.inf_k_ge_four_sq_class
#print axioms RamifiedQ2Ctx.inf_k_eq_two_sq_class
#print axioms RamifiedQ2Ctx.ct_q2_four_class_cover
#print axioms ct_q2_inf_classification_int
#print axioms testBit_sigToNat
#print axioms mkP2LocalTie_of_q2_basis
#print axioms mkP2LocalTie_concrete
#print axioms four_class_allowed_implies_h4

end Wall2Padic2ConcreteTie
