/-
  Standalone Mathlib-only formalization of the concrete `t = 3` (`GRH=0`)
  defining polynomial `g6 : Polynomial ℤ`:
    g6(X) = X^5 + 4*X^4 + 4*X^3 + 4*X^2 + 4*X + 4
  which equals `Wall2PointXMinusT.gPoly 3` (the `t = 3` monic defining
  polynomial for the genus-2 curve with field discriminant `89424` and
  index `4` in `drafts/t3_selmer_fast_v3.json`: `disc(g6) = 4^2 * 89424`).

  Contents (`namespace Wall2T3SelmerTie`):
    1. Structural properties: `g6_monic`, `g6_natDegree`, `g6_coeff_zero`,
       `g6_coeff_lt_five`, `g6_coeff_five`, `g6_geom_identity`, `g6_eval_one`.
    2. Irreducibility over `ZMod 5`, `ℤ`, and `ℚ`:
       - `g6_irreducible_zmod5` (kernel proof: no linear or monic quadratic factor)
       - `g6_irreducible_int` (via `Polynomial.Monic.irreducible_of_irreducible_map`)
       - `g6_irreducible_rat` (via Gauss's lemma).
    3. `2`-adic Eisenstein / Newton-polygon slope facts:
       - `g6_coeff_padicValInt_lt_five` (`v_2(a_i) = 2` for `i < 5`)
       - `g6_coeff_padicValInt_five` (`v_2(a_5) = 0`)
       - `g6_root_val_pos`, `g6_root_val_mul_eq`, `g6_ramification_dvd`,
         `g6_root_val_eq_two` (`5 * v_π(z) = 2 * v_π(2)`, so totally ramified
         with `v_π(2) = 5` and `v_π(z) = 2`).
-/

import Mathlib.Algebra.Field.ZMod
import Mathlib.Algebra.Polynomial.BigOperators
import Mathlib.Algebra.Polynomial.Degree.Lemmas
import Mathlib.Algebra.Polynomial.Eval.Irreducible
import Mathlib.Data.ZMod.Basic
import Mathlib.NumberTheory.Padics.PadicVal.Basic
import Mathlib.RingTheory.Polynomial.Basic
import Mathlib.RingTheory.Polynomial.GaussLemma
import Mathlib.RingTheory.Valuation.Basic
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith

namespace Wall2T3SelmerTie

open Polynomial

local instance instFactPrimeFive : Fact (Nat.Prime 5) := ⟨by decide⟩
local instance instFactPrimeTwo : Fact (Nat.Prime 2) := ⟨Nat.prime_two⟩

/-! ### 1. Definition and structural identities -/

/-- The concrete `t = 3` defining polynomial `X^5 + 4*X^4 + 4*X^3 + 4*X^2 + 4*X + 4` over `ℤ`. -/
noncomputable def g6 : Polynomial ℤ :=
  X ^ 5 + 4 * X ^ 4 + 4 * X ^ 3 + 4 * X ^ 2 + 4 * X + 4

private theorem g6_eq_C :
    g6 = X ^ 5 + C 4 * X ^ 4 + C 4 * X ^ 3 + C 4 * X ^ 2 + C 4 * X + C 4 := by
  unfold g6
  simp [map_ofNat]

theorem g6_coeff_five : g6.coeff 5 = 1 := by
  rw [g6_eq_C]
  simp [coeff_X_pow, coeff_X]

theorem g6_coeff_lt_five {i : ℕ} (hi : i < 5) : g6.coeff i = 4 := by
  rw [g6_eq_C]
  interval_cases i <;> simp [coeff_X_pow, coeff_X]

theorem g6_coeff_gt_five {i : ℕ} (hi : 5 < i) : g6.coeff i = 0 := by
  rw [g6_eq_C]
  have h4 : (4 : Polynomial ℤ).coeff i = 0 := by
    rw [show (4 : Polynomial ℤ) = C 4 from (map_ofNat C 4).symm, coeff_C, ite_eq_right (by omega)]
  simp [coeff_X_pow, coeff_X, h4, show i ≠ 5 by omega, show i ≠ 4 by omega,
    show i ≠ 3 by omega, show i ≠ 2 by omega, show (1 : ℕ) ≠ i by omega]

theorem g6_coeff_zero : g6.coeff 0 = 4 :=
  g6_coeff_lt_five (by norm_num)

theorem g6_natDegree : g6.natDegree = 5 := by
  apply Polynomial.natDegree_eq_of_le_of_coeff_ne_zero
  · rw [Polynomial.natDegree_le_iff_coeff_eq_zero]
    intro i hi
    exact g6_coeff_gt_five hi
  · rw [g6_coeff_five]
    norm_num

theorem g6_monic : g6.Monic := by
  rw [Polynomial.Monic, Polynomial.leadingCoeff, g6_natDegree, g6_coeff_five]

theorem g6_geom_identity : (X - 1) * g6 = X ^ 6 + 3 * X ^ 5 - 4 := by
  unfold g6
  ring

theorem g6_eval_one : g6.eval 1 = 21 := by
  unfold g6
  norm_num

/-! ### 2. Irreducibility over `ZMod 5`, `ℤ`, and `ℚ` -/

private noncomputable def g6Mod5 : Polynomial (ZMod 5) :=
  g6.map (Int.castRingHom (ZMod 5))

private theorem g6Mod5_eq :
    g6Mod5 = X ^ 5 + C (4 : ZMod 5) * X ^ 4 + C (4 : ZMod 5) * X ^ 3
      + C (4 : ZMod 5) * X ^ 2 + C (4 : ZMod 5) * X + C (4 : ZMod 5) := by
  unfold g6Mod5 g6
  simp [Polynomial.map_add, Polynomial.map_mul, Polynomial.map_pow, map_ofNat]

private theorem g6Mod5_monic : g6Mod5.Monic :=
  g6_monic.map _

private theorem g6Mod5_natDegree : g6Mod5.natDegree = 5 := by
  rw [g6Mod5, g6_monic.natDegree_map, g6_natDegree]

private theorem g6Mod5_no_root : ∀ x : ZMod 5, g6Mod5.eval x ≠ 0 := by
  have h : ∀ x : ZMod 5, x ^ 5 + 4 * x ^ 4 + 4 * x ^ 3 + 4 * x ^ 2 + 4 * x + 4 ≠ 0 := by
    decide
  intro x
  rw [g6Mod5_eq]
  simpa using h x

private def rem1 (a b : ZMod 5) : ZMod 5 :=
  let c2 := 4 - a
  let c1 := 4 - b - a * c2
  let c0 := 4 - a * c1 - b * c2
  4 - b * c1 - a * c0

private def rem0 (a b : ZMod 5) : ZMod 5 :=
  let c2 := 4 - a
  let c1 := 4 - b - a * c2
  let c0 := 4 - a * c1 - b * c2
  4 - b * c0

private theorem g6Mod5_no_common_rem :
    ∀ a b : ZMod 5, ¬ (rem1 a b = 0 ∧ rem0 a b = 0) := by
  decide

private theorem g6Mod5_div_quad (a b : ZMod 5) :
    ∃ q : Polynomial (ZMod 5),
      g6Mod5 = (X ^ 2 + C a * X + C b) * q + (C (rem1 a b) * X + C (rem0 a b)) := by
  refine ⟨X ^ 3 + C (4 - a) * X ^ 2 + C (4 - b - a * (4 - a)) * X
      + C (4 - a * (4 - b - a * (4 - a)) - b * (4 - a)), ?_⟩
  rw [g6Mod5_eq]
  unfold rem1 rem0
  simp only [map_sub, map_mul, map_ofNat]
  ring

private theorem g6Mod5_no_monic_quad_dvd (a b : ZMod 5) :
    ¬ (X ^ 2 + C a * X + C b) ∣ g6Mod5 := by
  set p : Polynomial (ZMod 5) := X ^ 2 + C a * X + C b with hp_def
  intro hdvd
  obtain ⟨q, hq⟩ := g6Mod5_div_quad a b
  have hrem_dvd : p ∣ C (rem1 a b) * X + C (rem0 a b) := by
    have hsub : C (rem1 a b) * X + C (rem0 a b) = g6Mod5 - p * q := by
      rw [hq]
      ring
    rw [hsub]
    exact dvd_sub hdvd (dvd_mul_right p q)
  have hp_deg : p.natDegree = 2 := by
    rw [hp_def]
    compute_degree!
  have hr_deg : (C (rem1 a b) * X + C (rem0 a b)).natDegree < 2 := by
    calc (C (rem1 a b) * X + C (rem0 a b)).natDegree
        ≤ max (C (rem1 a b) * X).natDegree (C (rem0 a b)).natDegree := natDegree_add_le _ _
      _ ≤ max 1 0 := by
          gcongr
          · calc (C (rem1 a b) * X).natDegree
                ≤ (C (rem1 a b)).natDegree + X.natDegree := natDegree_mul_le
              _ ≤ 0 + 1 := by simp [natDegree_C]
          · simp [natDegree_C]
      _ < 2 := by norm_num
  have hr_zero : C (rem1 a b) * X + C (rem0 a b) = 0 := by
    by_contra hne
    have hle : p.natDegree ≤ (C (rem1 a b) * X + C (rem0 a b)).natDegree :=
      Polynomial.natDegree_le_of_dvd hrem_dvd hne
    omega
  have hr1 : rem1 a b = 0 := by
    have h := congrArg (fun f => f.coeff 1) hr_zero
    simpa [coeff_C_mul, coeff_X] using h
  have hr0 : rem0 a b = 0 := by
    have h := congrArg (fun f => f.coeff 0) hr_zero
    simpa [coeff_C_mul, coeff_X] using h
  exact g6Mod5_no_common_rem a b ⟨hr1, hr0⟩

private theorem no_monic_deg1_or_deg2_dvd_g6Mod5 (d : Polynomial (ZMod 5))
    (hmon : d.Monic) (hdvd : d ∣ g6Mod5) (hdeg : d.natDegree = 1 ∨ d.natDegree = 2) : False := by
  rcases hdeg with h1 | h2
  · have hd : d = X + C (d.coeff 0) := by
      ext n
      cases n with
      | zero => simp
      | succ n =>
        cases n with
        | zero =>
          have hl := hmon.leadingCoeff
          rw [leadingCoeff, h1] at hl
          simp [hl]
        | succ n =>
          have hgt : d.natDegree < n + 2 := by omega
          rw [coeff_eq_zero_of_natDegree_lt hgt]
          simp [coeff_X]
    have hroot : g6Mod5.eval (-d.coeff 0) = 0 := by
      rcases hdvd with ⟨q, hq⟩
      rw [hq, hd]
      simp
    exact g6Mod5_no_root (-d.coeff 0) hroot
  · have hd : d = X ^ 2 + C (d.coeff 1) * X + C (d.coeff 0) := by
      ext n
      cases n with
      | zero => simp
      | succ n =>
        cases n with
        | zero => simp
        | succ n =>
          cases n with
          | zero =>
            have hl := hmon.leadingCoeff
            rw [leadingCoeff, h2] at hl
            simp [hl]
          | succ n =>
            have hgt : d.natDegree < n + 3 := by omega
            rw [coeff_eq_zero_of_natDegree_lt hgt]
            simp [coeff_X_pow, show n + 3 ≠ 2 by omega]
    rw [hd] at hdvd
    exact g6Mod5_no_monic_quad_dvd (d.coeff 1) (d.coeff 0) hdvd

/-- `g6` is irreducible over `ZMod 5`. -/
theorem g6_irreducible_zmod5 : Irreducible (g6.map (Int.castRingHom (ZMod 5))) := by
  change Irreducible g6Mod5
  refine ⟨?_, ?_⟩
  · intro hu
    have hdeg := Polynomial.natDegree_eq_zero_of_isUnit hu
    rw [g6Mod5_natDegree] at hdeg
    norm_num at hdeg
  · intro f h hmul
    by_contra hcon
    push Not at hcon
    obtain ⟨hf_nu, hh_nu⟩ := hcon
    have hg_ne : g6Mod5 ≠ 0 := g6Mod5_monic.ne_zero
    have hf_ne : f ≠ 0 := by
      intro hf0; rw [hf0, zero_mul] at hmul; exact hg_ne hmul
    have hh_ne : h ≠ 0 := by
      intro hh0; rw [hh0, mul_zero] at hmul; exact hg_ne hmul
    have hf_pos : 0 < f.natDegree := by
      by_contra h0
      push Not at h0
      have hd0 : f.natDegree = 0 := by omega
      exact hf_nu (Polynomial.isUnit_iff_degree_eq_zero.mpr (by
        rw [Polynomial.degree_eq_natDegree hf_ne, hd0]; rfl))
    have hh_pos : 0 < h.natDegree := by
      by_contra h0
      push Not at h0
      have hd0 : h.natDegree = 0 := by omega
      exact hh_nu (Polynomial.isUnit_iff_degree_eq_zero.mpr (by
        rw [Polynomial.degree_eq_natDegree hh_ne, hd0]; rfl))
    have hsum : f.natDegree + h.natDegree = 5 := by
      rw [← Polynomial.natDegree_mul hf_ne hh_ne, ← hmul, g6Mod5_natDegree]
    have hchoose : (f.natDegree = 1 ∨ f.natDegree = 2) ∨ (h.natDegree = 1 ∨ h.natDegree = 2) := by
      omega
    rcases hchoose with hfdeg | hhdeg
    · let d := C f.leadingCoeff⁻¹ * f
      have hc : f.leadingCoeff ≠ 0 := Polynomial.leadingCoeff_ne_zero.mpr hf_ne
      have hd_mon : d.Monic := by
        rw [Polynomial.Monic, Polynomial.leadingCoeff_mul, Polynomial.leadingCoeff_C,
          inv_mul_cancel₀ hc]
      have hd_deg : d.natDegree = f.natDegree := by
        rw [Polynomial.natDegree_C_mul (inv_ne_zero hc)]
      have hd_dvd : d ∣ g6Mod5 := by
        refine ⟨C f.leadingCoeff * h, ?_⟩
        rw [hmul]
        dsimp [d]
        have : C f.leadingCoeff⁻¹ * C f.leadingCoeff = (1 : Polynomial (ZMod 5)) := by
          rw [← map_mul, inv_mul_cancel₀ hc, map_one]
        calc f * h = (C f.leadingCoeff⁻¹ * C f.leadingCoeff) * (f * h) := by
              rw [this, one_mul]
          _ = C f.leadingCoeff⁻¹ * f * (C f.leadingCoeff * h) := by ring
      exact no_monic_deg1_or_deg2_dvd_g6Mod5 d hd_mon hd_dvd (hd_deg ▸ hfdeg)
    · let d := C h.leadingCoeff⁻¹ * h
      have hc : h.leadingCoeff ≠ 0 := Polynomial.leadingCoeff_ne_zero.mpr hh_ne
      have hd_mon : d.Monic := by
        rw [Polynomial.Monic, Polynomial.leadingCoeff_mul, Polynomial.leadingCoeff_C,
          inv_mul_cancel₀ hc]
      have hd_deg : d.natDegree = h.natDegree := by
        rw [Polynomial.natDegree_C_mul (inv_ne_zero hc)]
      have hd_dvd : d ∣ g6Mod5 := by
        refine ⟨C h.leadingCoeff * f, ?_⟩
        rw [hmul]
        dsimp [d]
        have : C h.leadingCoeff⁻¹ * C h.leadingCoeff = (1 : Polynomial (ZMod 5)) := by
          rw [← map_mul, inv_mul_cancel₀ hc, map_one]
        calc f * h = (C h.leadingCoeff⁻¹ * C h.leadingCoeff) * (f * h) := by
              rw [this, one_mul]
          _ = C h.leadingCoeff⁻¹ * h * (C h.leadingCoeff * f) := by ring
      exact no_monic_deg1_or_deg2_dvd_g6Mod5 d hd_mon hd_dvd (hd_deg ▸ hhdeg)

/-- `g6` is irreducible over `ℤ` (monic polynomial irreducible mod 5). -/
theorem g6_irreducible_int : Irreducible g6 :=
  g6_monic.irreducible_of_irreducible_map (Int.castRingHom (ZMod 5)) g6 g6_irreducible_zmod5

/-- `g6` is irreducible over `ℚ` (by Gauss's lemma). -/
theorem g6_irreducible_rat : Irreducible (g6.map (Int.castRingHom ℚ)) :=
  (Polynomial.IsPrimitive.Int.irreducible_iff_irreducible_map_cast g6_monic.isPrimitive).mp
    g6_irreducible_int

/-! ### 3. `2`-adic Eisenstein / Newton-polygon slope facts -/

theorem g6_coeff_four_dvd {i : ℕ} (hi : i < 5) : (4 : ℤ) ∣ g6.coeff i := by
  rw [g6_coeff_lt_five hi]

theorem g6_coeff_not_eight_dvd {i : ℕ} (hi : i < 5) : ¬ (8 : ℤ) ∣ g6.coeff i := by
  rw [g6_coeff_lt_five hi]
  norm_num

theorem g6_coeff_padicValInt_five : padicValInt 2 (g6.coeff 5) = 0 := by
  rw [g6_coeff_five]
  exact padicValInt.one

theorem g6_coeff_padicValInt_lt_five {i : ℕ} (hi : i < 5) :
    padicValInt 2 (g6.coeff i) = 2 := by
  rw [g6_coeff_lt_five hi]
  have h4 : (4 : ℤ) = (2 : ℤ) * 2 := by norm_num
  have h2 : padicValInt 2 2 = 1 := padicValInt.self (p := 2) (by norm_num)
  rw [h4, padicValInt.mul (by norm_num : (2 : ℤ) ≠ 0) (by norm_num : (2 : ℤ) ≠ 0), h2]

/-- Expanded evaluation of `g6` at a root `z` in any field `K`. -/
theorem g6_eval₂_eq {K : Type*} [Field K] (z : K) :
    g6.eval₂ (Int.castRingHom K) z = z ^ 5 + 4 * (1 + z + z ^ 2 + z ^ 3 + z ^ 4) := by
  unfold g6
  simp [eval₂_add, eval₂_mul, eval₂_pow, eval₂_X, eval₂_ofNat]
  ring

private theorem nsmul_coe_withTop (j : ℕ) (a : ℤ) :
    j • (a : WithTop ℤ) = (((j : ℤ) * a : ℤ) : WithTop ℤ) := by
  induction j with
  | zero => simp
  | succ j ih =>
    rw [succ_nsmul, ih, ← WithTop.coe_add]
    congr 1
    push_cast
    ring

/-- Any root `z` of `g6` under an additive valuation `v` with `0 < v 2 < ⊤`
satisfies `0 < v z` (so `z` is integral over `ℤ_2` with strictly positive valuation). -/
theorem g6_root_val_pos {K : Type*} [Field K] (v : AddValuation K (WithTop ℤ))
    (z : K) (hroot : g6.eval₂ (Int.castRingHom K) z = 0)
    (he : ∃ e : ℤ, 0 < e ∧ v (2 : K) = (e : WithTop ℤ)) :
    0 < v z := by
  obtain ⟨e, he_pos, hv2⟩ := he
  have hz_eq : z ^ 5 = -(4 * (1 + z + z ^ 2 + z ^ 3 + z ^ 4)) := by
    rw [g6_eval₂_eq] at hroot
    linear_combination hroot
  have hv4 : v (4 : K) = ((2 * e : ℤ) : WithTop ℤ) := by
    have h4 : (4 : K) = (2 : K) * (2 : K) := by norm_num
    rw [h4, v.map_mul, hv2, ← WithTop.coe_add]
    congr 1
    ring
  have hv5 : v (z ^ 5) = (5 : ℕ) • v z := v.map_pow z 5
  by_contra hle
  push Not at hle
  have hz_ne : z ≠ 0 := by
    intro h0
    rw [h0, g6_eval₂_eq] at hroot
    have h4zero : (4 : K) = 0 := by linear_combination hroot
    have h4top : v (4 : K) = ⊤ := by rw [h4zero, v.map_zero]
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
  have hvz_le : vz ≤ 0 := by
    rw [← hvz] at hle
    exact_mod_cast hle
  have hterm_ge : ∀ j : ℕ, j ≤ 4 →
      ((4 * vz : ℤ) : WithTop ℤ) ≤ v (z ^ j) := by
    intro j hj
    rw [v.map_pow, ← hvz, nsmul_coe_withTop]
    exact_mod_cast (by nlinarith : 4 * vz ≤ (j : ℤ) * vz)
  have hsum_ge : ((4 * vz : ℤ) : WithTop ℤ) ≤ v (1 + z + z ^ 2 + z ^ 3 + z ^ 4) := by
    calc ((4 * vz : ℤ) : WithTop ℤ)
        ≤ min (min (min (min (v (z ^ 0)) (v (z ^ 1))) (v (z ^ 2))) (v (z ^ 3))) (v (z ^ 4)) := by
            simp only [le_min_iff]
            exact ⟨⟨⟨⟨hterm_ge 0 (by omega), hterm_ge 1 (by omega)⟩,
              hterm_ge 2 (by omega)⟩, hterm_ge 3 (by omega)⟩, hterm_ge 4 (by omega)⟩
      _ ≤ v (1 + z + z ^ 2 + z ^ 3 + z ^ 4) := by
            have := v.map_add (1 + z + z ^ 2 + z ^ 3) (z ^ 4)
            have h1 := v.map_add (1 + z + z ^ 2) (z ^ 3)
            have h2 := v.map_add (1 + z) (z ^ 2)
            have h3 := v.map_add (1 : K) z
            simpa [pow_zero, pow_one] using le_trans (min_le_min_right _ (le_trans
              (min_le_min_right _ (le_trans (min_le_min_right _ h3) h2)) h1)) this
  have hrhs_ge : ((2 * e + 4 * vz : ℤ) : WithTop ℤ)
      ≤ v (-(4 * (1 + z + z ^ 2 + z ^ 3 + z ^ 4))) := by
    rw [v.map_neg, v.map_mul, hv4, WithTop.coe_add]
    exact add_le_add_right hsum_ge _
  have hlhs_eq : v (z ^ 5) = ((5 * vz : ℤ) : WithTop ℤ) := by
    rw [hv5, ← hvz, nsmul_coe_withTop]
    norm_num
  rw [hz_eq] at hlhs_eq
  have hineq : ((2 * e + 4 * vz : ℤ) : WithTop ℤ) ≤ ((5 * vz : ℤ) : WithTop ℤ) :=
    hlhs_eq ▸ hrhs_ge
  have hineq' : 2 * e + 4 * vz ≤ 5 * vz := by exact_mod_cast hineq
  omega

/-- Exact valuation slope relation `5 * vz = 2 * e` and total-ramification divisibility
`5 ∣ e`, `2 ∣ vz` for any root `z` of `g6`. -/
theorem g6_ramification_dvd {K : Type*} [Field K] (v : AddValuation K (WithTop ℤ))
    (z : K) (hroot : g6.eval₂ (Int.castRingHom K) z = 0)
    {e vz : ℤ} (he_pos : 0 < e)
    (hv2 : v (2 : K) = (e : WithTop ℤ))
    (hvz : v z = (vz : WithTop ℤ)) :
    5 * vz = 2 * e ∧ 5 ∣ e ∧ 2 ∣ vz := by
  have hpos : 0 < v z := g6_root_val_pos v z hroot ⟨e, he_pos, hv2⟩
  have hvz_pos : 0 < vz := by
    rw [hvz] at hpos
    exact_mod_cast hpos
  have hz_eq : z ^ 5 = -(4 * (1 + z + z ^ 2 + z ^ 3 + z ^ 4)) := by
    rw [g6_eval₂_eq] at hroot
    linear_combination hroot
  have hv4 : v (4 : K) = ((2 * e : ℤ) : WithTop ℤ) := by
    have h4 : (4 : K) = (2 : K) * (2 : K) := by norm_num
    rw [h4, v.map_mul, hv2, ← WithTop.coe_add]
    congr 1
    ring
  have hpow_pos : ∀ j : ℕ, 1 ≤ j → (0 : WithTop ℤ) < v (z ^ j) := by
    intro j hj
    rw [v.map_pow, hvz, nsmul_coe_withTop]
    exact_mod_cast (by nlinarith : (0 : ℤ) < (j : ℤ) * vz)
  have htail_pos : (0 : WithTop ℤ) < v (z + z ^ 2 + z ^ 3 + z ^ 4) := by
    have hmin : (0 : WithTop ℤ)
        < min (min (min (v (z ^ 1)) (v (z ^ 2))) (v (z ^ 3))) (v (z ^ 4)) := by
      simp only [lt_min_iff]
      exact ⟨⟨⟨hpow_pos 1 (by omega), hpow_pos 2 (by omega)⟩,
        hpow_pos 3 (by omega)⟩, hpow_pos 4 (by omega)⟩
    have hle : min (min (min (v (z ^ 1)) (v (z ^ 2))) (v (z ^ 3))) (v (z ^ 4))
        ≤ v (z + z ^ 2 + z ^ 3 + z ^ 4) := by
      have h1 := v.map_add (z + z ^ 2 + z ^ 3) (z ^ 4)
      have h2 := v.map_add (z + z ^ 2) (z ^ 3)
      have h3 := v.map_add z (z ^ 2)
      simpa [pow_one] using le_trans (min_le_min_right _ (le_trans (min_le_min_right _ h3) h2)) h1
    exact lt_of_lt_of_le hmin hle
  have hsum_zero : v (1 + z + z ^ 2 + z ^ 3 + z ^ 4) = 0 := by
    have hrew : 1 + z + z ^ 2 + z ^ 3 + z ^ 4 = 1 + (z + z ^ 2 + z ^ 3 + z ^ 4) := by ring
    rw [hrew, v.map_add_eq_of_lt_left (by simpa [v.map_one] using htail_pos), v.map_one]
  have heq_top : ((5 * vz : ℤ) : WithTop ℤ) = ((2 * e : ℤ) : WithTop ℤ) := by
    have hlhs : v (z ^ 5) = ((5 * vz : ℤ) : WithTop ℤ) := by
      rw [v.map_pow, hvz, nsmul_coe_withTop]
      norm_num
    rw [← hlhs, hz_eq, v.map_neg, v.map_mul, hv4, hsum_zero, add_zero]
  have heq : 5 * vz = 2 * e := by exact_mod_cast heq_top
  refine ⟨heq, ?_, ?_⟩
  · omega
  · omega

/-- Under the totally ramified normalization `v_π(2) = 5`, every root `z` of `g6`
has `v_π(z) = 2`. -/
theorem g6_root_val_eq_two {K : Type*} [Field K] (v : AddValuation K (WithTop ℤ))
    (z : K) (hroot : g6.eval₂ (Int.castRingHom K) z = 0)
    {vz : ℤ} (hv2 : v (2 : K) = (5 : WithTop ℤ)) (hvz : v z = (vz : WithTop ℤ)) :
    vz = 2 := by
  have h := (g6_ramification_dvd v z hroot (e := 5) (by norm_num) hv2 hvz).1
  omega

#print axioms g6_monic
#print axioms g6_natDegree
#print axioms g6_coeff_zero
#print axioms g6_geom_identity
#print axioms g6_irreducible_zmod5
#print axioms g6_irreducible_int
#print axioms g6_irreducible_rat
#print axioms g6_coeff_padicValInt_lt_five
#print axioms g6_coeff_padicValInt_five
#print axioms g6_root_val_pos
#print axioms g6_ramification_dvd
#print axioms g6_root_val_eq_two

end Wall2T3SelmerTie
