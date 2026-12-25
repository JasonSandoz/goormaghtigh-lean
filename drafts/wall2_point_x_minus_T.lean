/-
  Wall 2: Point-level 2-descent map into K⟮S, 2⟯ and Legendre compatibility bridge
  to `FakeSelmerExactCerts` (`drafts/fake_selmer_exact_certs.lean`).

  Contents (`namespace Wall2PointXMinusT`):
  1. Polynomials & algebraic identities (`fPoly`, `gPoly`, `Fhom`):
     - `Fhom_one`, `Fhom_eq_gPoly`, `Fhom_mod_b`, `Fhom_mod_a`
     - `eval_fPoly_eq_sq_of_goormaghtigh`: `(y - 1) * (x^2 + x + 1) = y^(2*t) - 1`
       implies `(2*x + 1)^2 = eval y (fPoly t)`.
  2. Point-level 2-descent map into `K⟮S, 2⟯`:
     - `descentElem z a b := (-algebraMap R K z) * (b : K) * ((b : K) - (a : K) * algebraMap R K z)`
     - `norm_descentElem_eq_sq`: `Algebra.norm ℚ (descentElem z a b) = (2 * b^(t-1) * W)^2`
     - `valuation_descentElem_even`: even `v`-adic valuation for every good place `v ∉ S`
     - `descentElem_mem_selmerGroup`: `QuotientGroup.mk (Units.mk0 (descentElem z a b) _) ∈ K⟮S, 2⟯`
     - `integral_point_mem_selmerGroup` (`b = 1` from Goormaghtigh equation)
     - `neg_z_mem_selmerGroup` (`a = 0, b = 1`, the `d0` point).
  3. Finite-core Legendre compatibility bridge to `FakeSelmerExactCerts`:
     - Exact copy of `PrimeCert`, `lamMaskAux`, `lamMask`, `survivesCert`
     - `testBit_lamMaskAux_zmod2`: bit `k` equals `ZMod 2` dot product
     - `legendreBit_mul`, `legendreBit_sq`
     - `testBit_lamMask_eq_legendreBit_prod`
     - `survivesCert_of_prod_eq_delta_mul_sq`: local homomorphism theorem.
-/

import Mathlib.RingTheory.DedekindDomain.SelmerGroup
import Mathlib.RingTheory.Norm.Basic
import Mathlib.NumberTheory.LegendreSymbol.Basic
import Mathlib.NumberTheory.NumberField.Basic
import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith

namespace Wall2PointXMinusT

open scoped BigOperators WithZero
open Polynomial IsDedekindDomain

local notation:max K "⟮" S "," n "⟯" => @selmerGroup _ _ _ K _ _ _ S n

/-! ### Part 1: Polynomials and algebraic identities -/

section Polynomials

/-- `f_t(X) = 1 + 4 X + 4 X^2 + ... + 4 X^(2t-1)` over `ℤ`. -/
noncomputable def fPoly (t : ℕ) : Polynomial ℤ :=
  1 + 4 * ∑ j ∈ Finset.range (2 * t - 1), X ^ (j + 1)

/-- `g_t(X) = X^(2t-1) + 4 + 4 X + ... + 4 X^(2t-2)` over `ℤ` (monic of degree `2t-1`). -/
noncomputable def gPoly (t : ℕ) : Polynomial ℤ :=
  X ^ (2 * t - 1) + 4 * ∑ j ∈ Finset.range (2 * t - 1), X ^ j

/-- Homogenization `Fhom t a b = b^(2t-1) + 4 ∑_{j=0}^{2t-2} a^(j+1) b^(2t-2-j)`. -/
def Fhom (t : ℕ) (a b : ℤ) : ℤ :=
  b ^ (2 * t - 1) + 4 * ∑ j ∈ Finset.range (2 * t - 1), a ^ (j + 1) * b ^ (2 * t - 2 - j)

theorem eval_fPoly (t : ℕ) (y : ℤ) :
    eval y (fPoly t) = 1 + 4 * ∑ j ∈ Finset.range (2 * t - 1), y ^ (j + 1) := by
  simp [fPoly, eval_finsetSum]

theorem eval_gPoly (t : ℕ) (y : ℤ) :
    eval y (gPoly t) = y ^ (2 * t - 1) + 4 * ∑ j ∈ Finset.range (2 * t - 1), y ^ j := by
  simp [gPoly, eval_finsetSum]

theorem eval_gPoly_zero {t : ℕ} (ht : 1 ≤ t) :
    eval 0 (gPoly t) = 4 := by
  rw [eval_gPoly]
  have hpos : 0 < 2 * t - 1 := by omega
  have hsum : ∑ j ∈ Finset.range (2 * t - 1), (0 : ℤ) ^ j = 1 := by
    rw [Finset.sum_eq_single 0]
    · simp
    · intro j _ hj; exact zero_pow hj
    · intro h; exact (h (Finset.mem_range.mpr hpos)).elim
  rw [zero_pow hpos.ne', hsum]
  norm_num

theorem Fhom_one (t : ℕ) (y : ℤ) :
    Fhom t y 1 = eval y (fPoly t) := by
  rw [Fhom, eval_fPoly]
  simp

theorem Fhom_zero_left {t : ℕ} (_ht : 1 ≤ t) (b : ℤ) :
    Fhom t 0 b = b ^ (2 * t - 1) := by
  rw [Fhom]
  have hsum : ∑ j ∈ Finset.range (2 * t - 1), (0 : ℤ) ^ (j + 1) * b ^ (2 * t - 2 - j) = 0 :=
    Finset.sum_eq_zero fun j _ => by simp [zero_pow (Nat.succ_ne_zero j)]
  rw [hsum, mul_zero, add_zero]

/-- Over any field `L`, `Fhom t a b = a^(2t-1) * eval (b / a) (gPoly.map)` for `a ≠ 0`. -/
theorem Fhom_eq_gPoly {L : Type*} [Field L] {t : ℕ} (ht : 1 ≤ t)
    {a b : ℤ} (ha : (a : L) ≠ 0) :
    (Fhom t a b : L) =
      (a : L) ^ (2 * t - 1) * eval ((b : L) / (a : L)) ((gPoly t).map (Int.castRingHom L)) := by
  have hg : eval ((b : L) / (a : L)) ((gPoly t).map (Int.castRingHom L)) =
      ((b : L) / (a : L)) ^ (2 * t - 1) +
        4 * ∑ j ∈ Finset.range (2 * t - 1), ((b : L) / (a : L)) ^ j := by
    simp [gPoly, eval_map, eval₂_finsetSum]
  rw [hg, mul_add, ← mul_pow, mul_div_cancel₀ _ ha]
  have hsum_eq :
      (a : L) ^ (2 * t - 1) * (4 * ∑ j ∈ Finset.range (2 * t - 1), ((b : L) / (a : L)) ^ j) =
        4 * ∑ j ∈ Finset.range (2 * t - 1), (a : L) ^ (j + 1) * (b : L) ^ (2 * t - 2 - j) := by
    rw [mul_left_comm, Finset.mul_sum]
    congr 1
    rw [← Finset.sum_range_reflect]
    refine Finset.sum_congr rfl fun j hj => ?_
    have hlt : j < 2 * t - 1 := Finset.mem_range.mp hj
    have hsub : 2 * t - 1 - 1 - j = 2 * t - 2 - j := by omega
    rw [hsub, div_pow]
    have hpow : (a : L) ^ (2 * t - 1) = (a : L) ^ (j + 1) * (a : L) ^ (2 * t - 2 - j) := by
      rw [← pow_add]
      congr 1
      omega
    rw [hpow, mul_assoc, mul_div_cancel₀ _ (pow_ne_zero _ ha)]
  rw [hsum_eq, Fhom]
  push_cast
  rfl

/-- `b ∣ Fhom t a b - 4 * a^(2t-1)` in `ℤ`. -/
theorem Fhom_mod_b {t : ℕ} (ht : 1 ≤ t) (a b : ℤ) :
    b ∣ Fhom t a b - 4 * a ^ (2 * t - 1) := by
  have hn : 2 * t - 1 = (2 * t - 2) + 1 := by omega
  have hsum :
      ∑ j ∈ Finset.range (2 * t - 1), a ^ (j + 1) * b ^ (2 * t - 2 - j) =
        (∑ j ∈ Finset.range (2 * t - 2), a ^ (j + 1) * b ^ (2 * t - 2 - j)) +
          a ^ (2 * t - 1) := by
    rw [hn, Finset.sum_range_succ]
    simp [show 2 * t - 2 + 1 = 2 * t - 1 by omega]
  have hdiff : Fhom t a b - 4 * a ^ (2 * t - 1) =
      b ^ (2 * t - 1) + 4 * ∑ j ∈ Finset.range (2 * t - 2), a ^ (j + 1) * b ^ (2 * t - 2 - j) := by
    rw [Fhom, hsum]
    ring
  rw [hdiff]
  refine dvd_add (dvd_pow_self b (by omega)) (dvd_mul_of_dvd_right ?_ 4)
  refine Finset.dvd_sum fun j hj => ?_
  have hlt : j < 2 * t - 2 := Finset.mem_range.mp hj
  exact dvd_mul_of_dvd_right (dvd_pow_self b (by omega)) _

/-- `a ∣ Fhom t a b - b^(2t-1)` in `ℤ`. -/
theorem Fhom_mod_a (t : ℕ) (a b : ℤ) :
    a ∣ Fhom t a b - b ^ (2 * t - 1) := by
  have hdiff : Fhom t a b - b ^ (2 * t - 1) =
      4 * ∑ j ∈ Finset.range (2 * t - 1), a ^ (j + 1) * b ^ (2 * t - 2 - j) := by
    rw [Fhom]; ring
  rw [hdiff]
  refine dvd_mul_of_dvd_right (Finset.dvd_sum fun j _ => ?_) 4
  exact dvd_mul_of_dvd_left (dvd_pow_self a (Nat.succ_ne_zero j)) _

/-- Integral Goormaghtigh equation bridge:
    `(y - 1) * (x^2 + x + 1) = y^(2*t) - 1` (`y ≥ 2`, `t ≥ 1`) implies
    `(2*x + 1)^2 = eval y (fPoly t)` in `ℤ`. -/
theorem eval_fPoly_eq_sq_of_goormaghtigh {t x y : ℕ} (ht : 1 ≤ t) (hy : 2 ≤ y)
    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1) :
    (2 * (x : ℤ) + 1) ^ 2 = eval (y : ℤ) (fPoly t) := by
  have heqZ : ((y : ℤ) - 1) * ((x : ℤ) ^ 2 + (x : ℤ) + 1) = (y : ℤ) ^ (2 * t) - 1 := by
    have h1 : 1 ≤ y := by omega
    have h2 : 1 ≤ y ^ (2 * t) := Nat.one_le_pow _ _ (by omega)
    have hz := congrArg (fun n : ℕ => (n : ℤ)) heq
    simp only [Nat.cast_mul, Nat.cast_add, Nat.cast_pow, Nat.cast_one, Nat.cast_sub h1,
      Nat.cast_sub h2] at hz
    exact hz
  have hgeom : ((y : ℤ) - 1) * ∑ j ∈ Finset.range (2 * t), (y : ℤ) ^ j =
      (y : ℤ) ^ (2 * t) - 1 := by
    rw [mul_comm]
    exact geom_sum_mul (y : ℤ) (2 * t)
  have hcancel : (x : ℤ) ^ 2 + (x : ℤ) + 1 = ∑ j ∈ Finset.range (2 * t), (y : ℤ) ^ j := by
    have hne : (y : ℤ) - 1 ≠ 0 := by omega
    exact mul_left_cancel₀ hne (heqZ.trans hgeom.symm)
  have hsplit : ∑ j ∈ Finset.range (2 * t), (y : ℤ) ^ j =
      1 + ∑ j ∈ Finset.range (2 * t - 1), (y : ℤ) ^ (j + 1) := by
    have h2t : 2 * t = (2 * t - 1) + 1 := by omega
    rw [h2t, Finset.sum_range_succ']
    simp [add_comm]
  rw [eval_fPoly]
  rw [hsplit] at hcancel
  linarith [hcancel]

end Polynomials

/-! ### Part 2: Point-level 2-descent map into `K⟮S, 2⟯` -/

section DescentMap

variable {R : Type*} [CommRing R] [IsDedekindDomain R]
  {K : Type*} [Field K] [Algebra R K] [IsFractionRing R K]

/-- The 2-descent element `(-z) * b * (b - a * z)` for a projective point `(a : b)`. -/
def descentElem (z : R) (a b : ℤ) : K :=
  (-algebraMap R K z) * (b : K) * ((b : K) - (a : K) * algebraMap R K z)

omit [IsDedekindDomain R] [IsFractionRing R K] in
theorem descentElem_ne_zero {z : R} {a b : ℤ}
    (hz : algebraMap R K z ≠ 0) (hb : (b : K) ≠ 0)
    (hbaz : (b : K) - (a : K) * algebraMap R K z ≠ 0) :
    descentElem (K := K) z a b ≠ 0 := by
  unfold descentElem
  exact mul_ne_zero (mul_ne_zero (neg_ne_zero.mpr hz) hb) hbaz

omit [IsDedekindDomain R] [IsFractionRing R K] in
/-- Norm identity over `ℚ`: for a field `K` of odd degree `2t - 1` with `N(z) = -4`,
    `N(b - a*z) = Fhom t a b`, and `W^2 = b * Fhom t a b`,
    `N(descentElem z a b) = (2 * b^(t-1) * W)^2`. -/
theorem norm_descentElem_eq_sq [NumberField K] {t : ℕ} (ht : 1 ≤ t)
    (hdeg : Module.finrank ℚ K = 2 * t - 1)
    {z : R} (hz_norm : Algebra.norm ℚ (algebraMap R K z) = -4)
    {a b W : ℤ} (hW : W ^ 2 = b * Fhom t a b)
    (hbaz_norm : Algebra.norm ℚ ((b : K) - (a : K) * algebraMap R K z) = (Fhom t a b : ℚ)) :
    Algebra.norm ℚ (descentElem (K := K) z a b) =
      ((2 * b ^ (t - 1) * W : ℤ) : ℚ) ^ 2 := by
  have hneg : Algebra.norm ℚ (-algebraMap R K z) = 4 := by
    rw [show -algebraMap R K z = algebraMap ℚ K (-1) * algebraMap R K z by simp,
        map_mul, Algebra.norm_algebraMap, hdeg, hz_norm]
    have hodd : Odd (2 * t - 1) := ⟨t - 1, by omega⟩
    rw [hodd.neg_one_pow]
    norm_num
  have hb_norm : Algebra.norm ℚ (b : K) = (b : ℚ) ^ (2 * t - 1) := by
    rw [show (b : K) = algebraMap ℚ K (b : ℚ) by simp, Algebra.norm_algebraMap, hdeg]
  have hW_q : (W : ℚ) ^ 2 = (b : ℚ) * (Fhom t a b : ℚ) := by
    have := congrArg (fun n : ℤ => (n : ℚ)) hW
    push_cast at this
    exact this
  unfold descentElem
  rw [map_mul, map_mul, hneg, hb_norm, hbaz_norm]
  have hbpow : (b : ℚ) ^ (2 * t - 1) = ((b : ℚ) ^ (t - 1)) ^ 2 * (b : ℚ) := by
    rw [← pow_mul, ← pow_succ]
    congr 1
    omega
  rw [hbpow]
  push_cast
  calc (4 : ℚ) * (((b : ℚ) ^ (t - 1)) ^ 2 * (b : ℚ)) * (Fhom t a b : ℚ)
      = 4 * ((b : ℚ) ^ (t - 1)) ^ 2 * ((b : ℚ) * (Fhom t a b : ℚ)) := by ring
    _ = 4 * ((b : ℚ) ^ (t - 1)) ^ 2 * (W : ℚ) ^ 2 := by rw [← hW_q]
    _ = (2 * (b : ℚ) ^ (t - 1) * (W : ℚ)) ^ 2 := by ring

/-- Helper: `v.valuation K (n : K) ≤ 1` for every integer `n : ℤ`. -/
theorem valuation_intCast_le_one (v : HeightOneSpectrum R) (n : ℤ) :
    v.valuation K (n : K) ≤ 1 := by
  rw [show (n : K) = algebraMap R K (n : R) by simp]
  exact v.valuation_le_one (n : R)

/-- Helper: for coprime integers `a, b`, if `v(b) < 1` then `v(a) = 1`. -/
theorem valuation_eq_one_of_isCoprime {v : HeightOneSpectrum R} {a b : ℤ}
    (hcop : IsCoprime a b) (hb : v.valuation K (b : K) < 1) :
    v.valuation K (a : K) = 1 := by
  rcases hcop with ⟨u, w, huw⟩
  by_contra hne
  have ha_lt : v.valuation K (a : K) < 1 := lt_of_le_of_ne (valuation_intCast_le_one v a) hne
  have h1_lt : v.valuation K (1 : K) < 1 := by
    have hsum : (1 : K) = (u : K) * (a : K) + (w : K) * (b : K) := by
      have := congrArg (fun n : ℤ => (n : K)) huw
      push_cast at this
      exact this.symm
    rw [hsum]
    refine lt_of_le_of_lt (Valuation.map_add _ _ _) (max_lt ?_ ?_)
    · rw [map_mul]
      calc v.valuation K (u : K) * v.valuation K (a : K)
          ≤ 1 * v.valuation K (a : K) := mul_le_mul' (valuation_intCast_le_one v u) le_rfl
        _ < 1 := by simpa using ha_lt
    · rw [map_mul]
      calc v.valuation K (w : K) * v.valuation K (b : K)
          ≤ 1 * v.valuation K (b : K) := mul_le_mul' (valuation_intCast_le_one v w) le_rfl
        _ < 1 := by simpa using hb
  rw [map_one] at h1_lt
  exact lt_irrefl 1 h1_lt

/-- Even-valuation theorem outside `S`: at any good place `v ∉ S` (where `v(2) = 1`, `v(z) = 1`,
    and the separation condition `v(b - a*z) < 1 → v(b - a*z) = v(Fhom t a b)` holds),
    `v.valuation K (descentElem z a b)` is a square in `ℤᵐ⁰`, hence has even additive valuation. -/
theorem valuation_descentElem_isSquare {t : ℕ} (ht : 1 ≤ t) {z : R} {a b W : ℤ}
    (hcop : IsCoprime a b) (hW : W ^ 2 = b * Fhom t a b)
    (v : HeightOneSpectrum R)
    (hv2 : v.valuation K (2 : K) = 1)
    (hvz : v.valuation K (algebraMap R K z) = 1)
    (hsep : v.valuation K ((b : K) - (a : K) * algebraMap R K z) < 1 →
      v.valuation K ((b : K) - (a : K) * algebraMap R K z) = v.valuation K (Fhom t a b : K)) :
    ∃ u : ℤᵐ⁰, v.valuation K (descentElem (K := K) z a b) = u ^ 2 := by
  have hvnegz : v.valuation K (-algebraMap R K z) = 1 := by
    rw [Valuation.map_neg, hvz]
  have hvWsq : v.valuation K (W : K) ^ 2 =
      v.valuation K (b : K) * v.valuation K (Fhom t a b : K) := by
    have hq : ((W : K) ^ 2) = (b : K) * (Fhom t a b : K) := by
      have := congrArg (fun n : ℤ => (n : K)) hW
      push_cast at this
      exact this
    rw [← map_pow, hq, map_mul]
  by_cases hb_lt : v.valuation K (b : K) < 1
  · have hva : v.valuation K (a : K) = 1 := valuation_eq_one_of_isCoprime hcop hb_lt
    have hv_baz : v.valuation K ((b : K) - (a : K) * algebraMap R K z) = 1 := by
      have hv_az : v.valuation K ((a : K) * algebraMap R K z) = 1 := by
        rw [map_mul, hva, hvz, mul_one]
      have hlt : v.valuation K (b : K) < v.valuation K (-((a : K) * algebraMap R K z)) := by
        rw [Valuation.map_neg, hv_az]
        exact hb_lt
      rw [sub_eq_add_neg, Valuation.map_add_eq_of_lt_right _ hlt, Valuation.map_neg, hv_az]
    have hv_F : v.valuation K (Fhom t a b : K) = 1 := by
      rcases Fhom_mod_b ht a b with ⟨k, hk⟩
      have hFeq : (Fhom t a b : K) = (4 : K) * (a : K) ^ (2 * t - 1) + (b : K) * (k : K) := by
        have := congrArg (fun n : ℤ => (n : K)) hk
        push_cast at this
        exact eq_add_of_sub_eq this |> fun h => h.trans (add_comm _ _)
      have hv4a : v.valuation K ((4 : K) * (a : K) ^ (2 * t - 1)) = 1 := by
        rw [show (4 : K) = (2 : K) ^ 2 by norm_num, map_mul, map_pow, map_pow, hv2, hva]
        simp
      have hvbk : v.valuation K ((b : K) * (k : K)) < 1 := by
        rw [map_mul]
        calc v.valuation K (b : K) * v.valuation K (k : K)
            ≤ v.valuation K (b : K) * 1 := mul_le_mul' le_rfl (valuation_intCast_le_one v k)
          _ < 1 := by simpa using hb_lt
      have hlt : v.valuation K ((b : K) * (k : K)) <
          v.valuation K ((4 : K) * (a : K) ^ (2 * t - 1)) := by
        rw [hv4a]
        exact hvbk
      rw [hFeq, Valuation.map_add_eq_of_lt_left _ hlt, hv4a]
    refine ⟨v.valuation K (W : K), ?_⟩
    unfold descentElem
    rw [map_mul, map_mul, hvnegz, hv_baz, one_mul, mul_one, hvWsq, hv_F, mul_one]
  · have hb1 : v.valuation K (b : K) = 1 :=
      le_antisymm (valuation_intCast_le_one v b) (le_of_not_gt hb_lt)
    have hbaz_le : v.valuation K ((b : K) - (a : K) * algebraMap R K z) ≤ 1 := by
      rw [sub_eq_add_neg]
      refine le_trans (Valuation.map_add _ _ _) (max_le hb1.le ?_)
      rw [Valuation.map_neg, map_mul, hvz, mul_one]
      exact valuation_intCast_le_one v a
    by_cases hbaz_lt : v.valuation K ((b : K) - (a : K) * algebraMap R K z) < 1
    · refine ⟨v.valuation K (W : K), ?_⟩
      unfold descentElem
      rw [map_mul, map_mul, hvnegz, hb1, one_mul, one_mul, hsep hbaz_lt, hvWsq, hb1, one_mul]
    · have hbaz1 : v.valuation K ((b : K) - (a : K) * algebraMap R K z) = 1 :=
        le_antisymm hbaz_le (le_of_not_gt hbaz_lt)
      refine ⟨1, ?_⟩
      unfold descentElem
      rw [map_mul, map_mul, hvnegz, hb1, hbaz1]
      simp

/-- Membership in `K⟮S, 2⟯` from `v.valuation K x` being a square at all `v ∉ S`. -/
theorem mem_selmerGroup_two_of_isSquare_valuation {S : Set (HeightOneSpectrum R)} {x : Kˣ}
    (h : ∀ v ∉ S, ∃ u : ℤᵐ⁰, v.valuation K x = u ^ 2) :
    (QuotientGroup.mk x : Kˣ ⧸ (powMonoidHom 2 : Kˣ →* Kˣ).range) ∈ K⟮S, 2⟯ := by
  intro v hv
  rcases h v hv with ⟨u, hu⟩
  have hu_ne : u ≠ 0 := by
    intro h0
    rw [h0, zero_pow (by decide : 2 ≠ 0)] at hu
    exact (v.valuation K).ne_zero_iff.mpr x.ne_zero hu
  let ug : Multiplicative ℤ := WithZero.unzero hu_ne
  have hcoe : ((v.valuationOfNeZero x : Multiplicative ℤ) : ℤᵐ⁰) = ((ug ^ 2 : Multiplicative ℤ) : ℤᵐ⁰) := by
    rw [v.valuationOfNeZero_eq, hu, WithZero.coe_pow, WithZero.coe_unzero]
  have heq : v.valuationOfNeZero x = ug ^ 2 := WithZero.coe_inj.mp hcoe
  have hmem : Multiplicative.toAdd (v.valuationOfNeZero x) ∈ AddSubgroup.zmultiples ((2 : ℕ) : ℤ) := by
    rw [heq, AddSubgroup.mem_zmultiples_iff]
    refine ⟨Multiplicative.toAdd ug, ?_⟩
    simp [toAdd_pow, mul_comm]
  have hq : (QuotientAddGroup.mk (Multiplicative.toAdd (v.valuationOfNeZero x)) :
      ℤ ⧸ AddSubgroup.zmultiples ((2 : ℕ) : ℤ)) = 0 :=
    (QuotientAddGroup.eq_zero_iff _).mpr hmem
  change Multiplicative.ofAdd ((Int.quotientZMultiplesNatEquivZMod 2)
      (QuotientAddGroup.mk (Multiplicative.toAdd (v.valuationOfNeZero x)))) = 1
  rw [hq, map_zero]
  rfl

/-- Main descent membership theorem: `descentElem z a b ∈ K⟮S, 2⟯` for any coprime `(a, b)`
    with `W^2 = b * Fhom t a b` and good-place hypotheses outside `S`. -/
theorem descentElem_mem_selmerGroup {S : Set (HeightOneSpectrum R)} {t : ℕ} (ht : 1 ≤ t)
    {z : R} {a b W : ℤ}
    (hz : algebraMap R K z ≠ 0) (hb : (b : K) ≠ 0)
    (hbaz : (b : K) - (a : K) * algebraMap R K z ≠ 0)
    (hcop : IsCoprime a b) (hW : W ^ 2 = b * Fhom t a b)
    (hv2 : ∀ v ∉ S, v.valuation K (2 : K) = 1)
    (hvz : ∀ v ∉ S, v.valuation K (algebraMap R K z) = 1)
    (hsep : ∀ v ∉ S,
      v.valuation K ((b : K) - (a : K) * algebraMap R K z) < 1 →
        v.valuation K ((b : K) - (a : K) * algebraMap R K z) = v.valuation K (Fhom t a b : K)) :
    (QuotientGroup.mk (Units.mk0 (descentElem (K := K) z a b)
      (descentElem_ne_zero hz hb hbaz)) : Kˣ ⧸ (powMonoidHom 2 : Kˣ →* Kˣ).range) ∈ K⟮S, 2⟯ :=
  mem_selmerGroup_two_of_isSquare_valuation (R := R) (K := K) fun v hv =>
    valuation_descentElem_isSquare ht hcop hW v (hv2 v hv) (hvz v hv) (hsep v hv)

/-- Integral-point specialization (`b = 1`): `(y - 1)*(x^2 + x + 1) = y^(2*t) - 1`
    gives `(-z) * (1 - y*z) ∈ K⟮S, 2⟯`. -/
theorem integral_point_mem_selmerGroup {S : Set (HeightOneSpectrum R)} {t x y : ℕ}
    (ht : 1 ≤ t) (hy : 2 ≤ y)
    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1)
    {z : R} (hz : algebraMap R K z ≠ 0)
    (h1yz : (1 : K) - (y : K) * algebraMap R K z ≠ 0)
    (hv2 : ∀ v ∉ S, v.valuation K (2 : K) = 1)
    (hvz : ∀ v ∉ S, v.valuation K (algebraMap R K z) = 1)
    (hsep : ∀ v ∉ S,
      v.valuation K ((1 : K) - (y : K) * algebraMap R K z) < 1 →
        v.valuation K ((1 : K) - (y : K) * algebraMap R K z) =
          v.valuation K ((eval (y : ℤ) (fPoly t) : ℤ) : K)) :
    (QuotientGroup.mk (Units.mk0 ((-algebraMap R K z) * ((1 : K) - (y : K) * algebraMap R K z))
      (mul_ne_zero (neg_ne_zero.mpr hz) h1yz)) :
        Kˣ ⧸ (powMonoidHom 2 : Kˣ →* Kˣ).range) ∈ K⟮S, 2⟯ := by
  have hW : (2 * (x : ℤ) + 1) ^ 2 = (1 : ℤ) * Fhom t (y : ℤ) 1 := by
    rw [one_mul, Fhom_one]
    exact eval_fPoly_eq_sq_of_goormaghtigh ht hy heq
  have hmem := descentElem_mem_selmerGroup (S := S) ht (z := z) (a := (y : ℤ)) (b := 1)
    (W := 2 * (x : ℤ) + 1) hz (by norm_num) (by simpa using h1yz)
    isCoprime_one_right hW hv2 hvz
    (fun v hv hlt => by
      have := hsep v hv (by simpa using hlt)
      simpa [Fhom_one] using this)
  have hval : descentElem (K := K) z (y : ℤ) 1 =
      (-algebraMap R K z) * ((1 : K) - (y : K) * algebraMap R K z) := by
    unfold descentElem
    simp
  have hu : Units.mk0 (descentElem (K := K) z (y : ℤ) 1)
      (descentElem_ne_zero hz (by norm_num) (by simpa using h1yz)) =
      Units.mk0 ((-algebraMap R K z) * ((1 : K) - (y : K) * algebraMap R K z))
        (mul_ne_zero (neg_ne_zero.mpr hz) h1yz) :=
    Units.ext hval
  rwa [← hu]

/-- Base-point `d0` (`a = 0, b = 1`): `-z ∈ K⟮S, 2⟯` whenever `v(z) = 1` for all `v ∉ S`. -/
theorem neg_z_mem_selmerGroup {S : Set (HeightOneSpectrum R)} {z : R}
    (hz : algebraMap R K z ≠ 0)
    (hvz : ∀ v ∉ S, v.valuation K (algebraMap R K z) = 1) :
    (QuotientGroup.mk (Units.mk0 (-algebraMap R K z) (neg_ne_zero.mpr hz)) :
      Kˣ ⧸ (powMonoidHom 2 : Kˣ →* Kˣ).range) ∈ K⟮S, 2⟯ :=
  mem_selmerGroup_two_of_isSquare_valuation (R := R) (K := K) fun v hv =>
    ⟨1, by simp [Units.val_mk0, Valuation.map_neg, hvz v hv]⟩

end DescentMap

/-! ### Part 3: Finite-core Legendre compatibility bridge to `FakeSelmerExactCerts` -/

section LegendreBridge

/-- Exact mirror of `FakeSelmerExactCerts.PrimeCert`. -/
structure PrimeCert where
  p : Nat
  lamCols : List Nat
  mu : List Nat
  deriving DecidableEq, Repr

/-- Exact mirror of `FakeSelmerExactCerts.lamMaskAux`. -/
def lamMaskAux : List Nat → Nat → Nat
  | [], _ => 0
  | col :: rest, c =>
    (if c % 2 == 1 then col else 0) ^^^ lamMaskAux rest (c / 2)

/-- Exact mirror of `FakeSelmerExactCerts.lamMask`. -/
def lamMask (cols : List Nat) (c : Nat) : Nat :=
  lamMaskAux cols c

/-- Exact mirror of `FakeSelmerExactCerts.survivesCert`. -/
def survivesCert (cert : PrimeCert) (c : Nat) : Bool :=
  decide (lamMask cert.lamCols c ∈ cert.mu)

/-- Bit `k` of `lamMaskAux cols c` equals the `ZMod 2` dot product of bits of `c` and column `k`. -/
theorem testBit_lamMaskAux_zmod2 (cols : List Nat) (c k : Nat) :
    (if (lamMaskAux cols c).testBit k then (1 : ZMod 2) else 0) =
      ∑ j : Fin cols.length,
        if c.testBit j.val && (cols[j]).testBit k then (1 : ZMod 2) else 0 := by
  induction cols generalizing c with
  | nil => simp [lamMaskAux]
  | cons col rest ih =>
    have hxor : ∀ a b : Bool,
        (if xor a b then (1 : ZMod 2) else 0) =
          (if a then (1 : ZMod 2) else 0) + (if b then (1 : ZMod 2) else 0) := by
      intro a b
      cases a <;> cases b <;> decide
    have hbit0 : c.testBit 0 = (c % 2 == 1) := by
      rw [Nat.testBit_zero]
      by_cases h : c % 2 = 1
      · simp [h]
      · have h0 : c % 2 = 0 := by omega
        simp [h0]
    have hbitsucc : ∀ j : Nat, c.testBit (j + 1) = (c / 2).testBit j := by
      intro j
      rw [Nat.testBit_succ]
    have hsum_rhs :
        (∑ j : Fin (col :: rest).length,
          if c.testBit j.val && ((col :: rest)[j]).testBit k then (1 : ZMod 2) else 0) =
        (if c.testBit 0 && col.testBit k then (1 : ZMod 2) else 0) +
        ∑ j : Fin rest.length,
          if c.testBit (j.val + 1) && (rest[j]).testBit k then (1 : ZMod 2) else 0 := by
      exact Fin.sum_univ_succ (n := rest.length) (fun j : Fin (rest.length + 1) =>
        if c.testBit j.val && ((col :: rest)[j]).testBit k then (1 : ZMod 2) else 0)
    rw [lamMaskAux, Nat.testBit_xor, hxor, ih (c / 2), hsum_rhs]
    congr 1
    · rw [hbit0]
      by_cases h : (c % 2 == 1) = true <;> simp [h]
    · refine Finset.sum_congr rfl fun j _ => ?_
      change (if (c / 2).testBit j.val && (rest[j]).testBit k then (1 : ZMod 2) else 0) =
        if c.testBit (j.val + 1) && (rest[j]).testBit k then (1 : ZMod 2) else 0
      rw [hbitsucc]

/-- Legendre non-residue bit (`true` iff `legendreSym p a = -1`). -/
def legendreBit {p : ℕ} [Fact p.Prime] (a : ZMod p) : Bool :=
  decide (legendreSym p (a.val : ℤ) = -1)

theorem legendreBit_one {p : ℕ} [Fact p.Prime] : legendreBit (1 : ZMod p) = false := by
  unfold legendreBit
  have h1 : (1 : ZMod p).val = 1 := ZMod.val_one p
  rw [h1, Nat.cast_one, legendreSym.at_one]
  decide

theorem legendreBit_mul {p : ℕ} [Fact p.Prime] {a b : ZMod p}
    (ha : a ≠ 0) (hb : b ≠ 0) :
    legendreBit (a * b) = xor (legendreBit a) (legendreBit b) := by
  have ha_z : ((a.val : ℤ) : ZMod p) ≠ 0 := by simpa using ha
  have hb_z : ((b.val : ℤ) : ZMod p) ≠ 0 := by simpa using hb
  have hab_val : legendreSym p ((a * b).val : ℤ) =
      legendreSym p (a.val : ℤ) * legendreSym p (b.val : ℤ) := by
    rw [← legendreSym.mul, ZMod.val_mul, Int.natCast_emod, Int.natCast_mul]
    exact (legendreSym.mod p ((a.val : ℤ) * (b.val : ℤ))).symm
  have ha_pm := legendreSym.eq_one_or_neg_one p ha_z
  have hb_pm := legendreSym.eq_one_or_neg_one p hb_z
  unfold legendreBit
  rw [hab_val]
  rcases ha_pm with h1 | h1 <;> rcases hb_pm with h2 | h2 <;>
    rw [h1, h2] <;> decide

theorem legendreBit_sq {p : ℕ} [Fact p.Prime] {a : ZMod p} (ha : a ≠ 0) :
    legendreBit (a * a) = false := by
  rw [legendreBit_mul ha ha, Bool.xor_self]

/-- Helper: `ZMod 2` sum of Legendre bits matches the Legendre bit of the product. -/
theorem legendreBit_prod_zmod2 {p : ℕ} [Fact p.Prime] {ι : Type*} (s : Finset ι)
    (f : ι → ZMod p) (hf : ∀ i ∈ s, f i ≠ 0) :
    (if legendreBit (∏ i ∈ s, f i) then (1 : ZMod 2) else 0) =
      ∑ i ∈ s, if legendreBit (f i) then (1 : ZMod 2) else 0 := by
  classical
  induction s using Finset.induction with
  | empty => simp [legendreBit_one]
  | insert i s hi ih =>
    have hfi : f i ≠ 0 := hf i (Finset.mem_insert_self i s)
    have hfs : ∀ j ∈ s, f j ≠ 0 := fun j hj => hf j (Finset.mem_insert_of_mem hj)
    have hprod_ne : ∏ j ∈ s, f j ≠ 0 := Finset.prod_ne_zero_iff.mpr hfs
    rw [Finset.prod_insert hi, Finset.sum_insert hi, legendreBit_mul hfi hprod_ne, ← ih hfs]
    cases legendreBit (f i) <;> cases legendreBit (∏ j ∈ s, f j) <;> decide

/-- Local homomorphism theorem for a single bit `k`:
    if column `j`'s bit `k` is `legendreBit (normB j)`, then
    `(lamMask cols c).testBit k = legendreBit (∏_{c.testBit j} normB j)`. -/
theorem testBit_lamMask_eq_legendreBit_prod {p : ℕ} [Fact p.Prime]
    (cols : List Nat) (c k : Nat)
    (normB : Fin cols.length → ZMod p)
    (hne : ∀ j : Fin cols.length, normB j ≠ 0)
    (hcol : ∀ j : Fin cols.length, (cols[j]).testBit k = legendreBit (normB j)) :
    (lamMask cols c).testBit k =
      legendreBit (∏ j : Fin cols.length, if c.testBit j.val then normB j else 1) := by
  have hz := testBit_lamMaskAux_zmod2 cols c k
  have hp := legendreBit_prod_zmod2 Finset.univ
    (fun j : Fin cols.length => if c.testBit j.val then normB j else 1)
    (fun j _ => by by_cases h : c.testBit j.val <;> simp [h, hne j])
  have hsum_eq :
      (∑ j : Fin cols.length, if c.testBit j.val && (cols[j]).testBit k then (1 : ZMod 2) else 0) =
        ∑ j : Fin cols.length,
          if legendreBit (if c.testBit j.val then normB j else 1) then (1 : ZMod 2) else 0 := by
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [hcol j]
    by_cases h : c.testBit j.val
    · simp [h]
    · simp [h, legendreBit_one]
  have hbit_z :
      (if (lamMask cols c).testBit k then (1 : ZMod 2) else 0) =
        if legendreBit (∏ j : Fin cols.length, if c.testBit j.val then normB j else 1)
        then (1 : ZMod 2) else 0 := by
    rw [lamMask, hz, hsum_eq, ← hp]
  cases h1 : (lamMask cols c).testBit k <;>
    cases h2 : legendreBit (∏ j : Fin cols.length, if c.testBit j.val then normB j else 1)
  · rfl
  · simp [h1, h2] at hbit_z
  · simp [h1, h2] at hbit_z
  · rfl

/-- If every column of `cols` is `< 2^m`, then `lamMaskAux cols c < 2^m`. -/
theorem lamMaskAux_lt_pow_two (cols : List Nat) (c m : Nat)
    (hcols : ∀ col ∈ cols, col < 2 ^ m) :
    lamMaskAux cols c < 2 ^ m := by
  induction cols generalizing c with
  | nil =>
    simp [lamMaskAux]
  | cons col rest ih =>
    have hcol : col < 2 ^ m := hcols col (by simp)
    have hrest : ∀ x ∈ rest, x < 2 ^ m := fun x hx => hcols x (by simp [hx])
    have h1 : (if c % 2 == 1 then col else 0) < 2 ^ m := by
      by_cases h : (c % 2 == 1) = true <;> simp [h, hcol]
    have h2 : lamMaskAux rest (c / 2) < 2 ^ m := ih (c / 2) hrest
    rw [lamMaskAux]
    exact Nat.xor_lt_two_pow h1 h2

/-- Full certificate survival theorem: if for every factor `k < m`, the local norm of `β_c`
    equals `deltaB k * (uB k)^2` with `deltaB k, uB k ≠ 0`, and the Legendre bitmask `d` of
    `deltaB` lies in `cert.mu`, then `survivesCert cert c = true`. -/
theorem survivesCert_of_prod_eq_delta_mul_sq {p : ℕ} [Fact p.Prime]
    (cert : PrimeCert) (hp : cert.p = p) (m c d : Nat)
    (normB : Fin m → Fin cert.lamCols.length → ZMod p)
    (deltaB uB : Fin m → ZMod p)
    (hcols_lt : ∀ col ∈ cert.lamCols, col < 2 ^ m)
    (hnorm_ne : ∀ k j, normB k j ≠ 0)
    (hcol_bit : ∀ k j, (cert.lamCols[j]).testBit k.val = legendreBit (normB k j))
    (hdelta_ne : ∀ k, deltaB k ≠ 0)
    (hu_ne : ∀ k, uB k ≠ 0)
    (hprod : ∀ k : Fin m,
      (∏ j : Fin cert.lamCols.length, if c.testBit j.val then normB k j else 1) =
        deltaB k * (uB k * uB k))
    (hd_bit : ∀ k : Nat, d.testBit k =
      if hk : k < m then legendreBit (deltaB ⟨k, hk⟩) else false)
    (hd_mem : d ∈ cert.mu) :
    survivesCert cert c = true := by
  have _ := hp
  have hmask_eq : lamMask cert.lamCols c = d := by
    apply Nat.eq_of_testBit_eq
    intro k
    rw [hd_bit k]
    by_cases hk : k < m
    · rw [dite_eq_left hk, testBit_lamMask_eq_legendreBit_prod cert.lamCols c k (normB ⟨k, hk⟩)
            (hnorm_ne ⟨k, hk⟩) (hcol_bit ⟨k, hk⟩),
          hprod ⟨k, hk⟩,
          legendreBit_mul (hdelta_ne ⟨k, hk⟩) (mul_ne_zero (hu_ne ⟨k, hk⟩) (hu_ne ⟨k, hk⟩)),
          legendreBit_sq (hu_ne ⟨k, hk⟩), Bool.xor_false]
    · rw [dite_eq_right hk]
      have hlt : lamMask cert.lamCols c < 2 ^ m :=
        lamMaskAux_lt_pow_two cert.lamCols c m hcols_lt
      exact Nat.testBit_lt_two_pow (lt_of_lt_of_le hlt (Nat.pow_le_pow_right (by decide) (by omega)))
  unfold survivesCert
  rw [hmask_eq]
  exact decide_eq_true hd_mem

end LegendreBridge

#print axioms Fhom_one
#print axioms Fhom_eq_gPoly
#print axioms Fhom_mod_b
#print axioms Fhom_mod_a
#print axioms eval_fPoly_eq_sq_of_goormaghtigh
#print axioms norm_descentElem_eq_sq
#print axioms valuation_descentElem_isSquare
#print axioms mem_selmerGroup_two_of_isSquare_valuation
#print axioms descentElem_mem_selmerGroup
#print axioms integral_point_mem_selmerGroup
#print axioms neg_z_mem_selmerGroup
#print axioms testBit_lamMaskAux_zmod2
#print axioms legendreBit_mul
#print axioms legendreBit_sq
#print axioms testBit_lamMask_eq_legendreBit_prod
#print axioms survivesCert_of_prod_eq_delta_mul_sq

end Wall2PointXMinusT
