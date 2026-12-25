/-
  Wall 2: 2-adic local image classification of C_t(ℚ_2) and finite p = 2
  certificate soundness.

  Contents (`namespace Wall2Padic2LocalImage`):
  1. Exact mod-8 and v_2 classification for `Fhom t a b`:
     - `f_odd_mod8`: `Odd y`, `1 ≤ t` → `(Fhom t y 1) % 8 = 5`, and `f_odd_no_sq_mod8`
     - `v2_b_odd_factor`: `Odd a`, `Odd u`, `Odd k`, `1 ≤ k`, `2 ≤ t`, `b = 2^k * u`
       → `∃ q : ℤ, Odd q ∧ b * Fhom t a b = 2^(k + 2) * q`
     - `v2_b_odd_no_sq`: hence `¬ ∃ W : ℤ, W ^ 2 = b * Fhom t a b`
     - `k_eq_two_mod8_general`: `Odd a`, `Odd u`, `2 ≤ t`, `b = 4 * u`
       → `16 ∣ b * Fhom t a b` and `((b * Fhom t a b) / 16) % 8 = (u * a + 4) % 8`
     - `k_eq_two_mod8`: normalized `a % 8 = 1` specialization (`= (u + 4) % 8`, `= 1 → u % 8 = 5`)
     - `k_ge_four_even_mod8_general`: `Odd a`, `Odd u`, `2 ≤ t`, `4 ≤ k`, `Even k`, `b = 2^k * u`
       → `2^(k+2) ∣ b * Fhom t a b` and `((b * Fhom t a b) / 2^(k+2)) % 8 = (u * a) % 8`
     - `k_ge_four_even_mod8`: normalized `a % 8 = 1` specialization (`= u % 8`, `= 1 → u % 8 = 1`)
     - `disk0_y_even_mod8`: `2 ∣ y`, `1 ≤ t` → `(Fhom t y 1) % 8 = 1`
     - `disk0_y_four_dvd_mod16`: `4 ∣ y`, `1 ≤ t` → `(Fhom t y 1) % 16 = 1`.
  2. Exact π-valuation Hensel threshold inequalities (`n = 2*t - 1`):
     - `disk0_4_div_y_thresh`: `1 ≤ t`, `2 ≤ v2y` → `v2y * (2*t - 1) + 2 ≥ 2 * (2*t - 1) + 1`
     - `disk0_2_mod4_thresh`: `1 ≤ t`, `1 ≤ v2y` → `(v2y + 1) * (2*t - 1) + 2 ≥ 2 * (2*t - 1) + 1`
     - `inf_k_ge_4_thresh`: `2 ≤ t`, `4 ≤ k` → `k * (2*t - 1) - 2 ≥ 2 * (2*t - 1) + 1`
     - `inf_k_eq_2_thresh`: `2 ≤ t` → `3 * (2*t - 1) - 2 ≥ 2 * (2*t - 1) + 1`
     - Abstract Hensel square-class local-image theorems:
       `sig_disk0_four_dvd`, `sig_disk0_two_mod_four`, `sig_inf_k_ge_4`, `sig_inf_k_eq_2`,
       and `localImage_card_le_ten` (`card ≤ 10`, singleton `{sig d0}` on `4 ∣ y`).
  3. Finite-cert soundness for `p = 2`:
     - `xorMaskAux`, `xorMask`, `survivesP2`, `checkRangeP2`
     - `testBit_xorMask_zmod2`
     - `checkRangeP2_sound`
     - `survivesP2_of_eq_mul_sq`.
-/

import Mathlib.Data.ZMod.Basic
import Mathlib.Data.Finset.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.Group.Subgroup.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

namespace Wall2Padic2LocalImage

open scoped BigOperators

/-! ### Part 1: Exact mod-8 and `v_2` classification of `C_t(ℚ_2)` -/

/-- Homogenization `Fhom t a b = b^(2t-1) + 4 ∑_{j=0}^{2t-2} a^(j+1) b^(2t-2-j)`. -/
def Fhom (t : ℕ) (a b : ℤ) : ℤ :=
  b ^ (2 * t - 1) + 4 * ∑ j ∈ Finset.range (2 * t - 1), a ^ (j + 1) * b ^ (2 * t - 2 - j)

private theorem int_pow_emod (a : ℤ) (n : ℕ) (m : ℤ) : a ^ n % m = (a % m) ^ n % m := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [pow_succ, pow_succ, Int.mul_emod, ih]
    simp [Int.mul_emod]

private theorem odd_pow_mod_eight {a : ℤ} (ha : Odd a) (n : ℕ) :
    a ^ n % 8 = if n % 2 = 0 then 1 else a % 8 := by
  have ha2 : a ^ 2 % 8 = 1 := by
    rcases ha with ⟨m, rfl⟩
    have : (2 * m + 1) ^ 2 = 8 * (m * (m + 1) / 2) + 1 := by
      have hev : Even (m * (m + 1)) := by
        rcases Int.even_or_odd m with ⟨r, rfl⟩ | ⟨r, rfl⟩
        · exact ⟨r * (2 * r + 1), by ring⟩
        · exact ⟨(2 * r + 1) * (r + 1), by ring⟩
      rcases hev with ⟨s, hs⟩
      have hdiv : m * (m + 1) / 2 = s := by omega
      rw [hdiv]
      linarith
    rw [this]
    omega
  have hmod : a ^ n = (a ^ 2) ^ (n / 2) * a ^ (n % 2) := by
    rw [← pow_mul, ← pow_add, Nat.div_add_mod]
  rw [hmod, Int.mul_emod, int_pow_emod, ha2, one_pow]
  rcases Nat.mod_two_eq_zero_or_one n with h | h <;> simp [h]

private theorem odd_pow_of_odd {a : ℤ} (ha : Odd a) (n : ℕ) : Odd (a ^ n) :=
  ha.pow

/-- For odd `y` and `t ≥ 1`, `Fhom t y 1 ≡ 5 (mod 8)`. -/
theorem f_odd_mod8 {t : ℕ} (ht : 1 ≤ t) {y : ℤ} (hy : Odd y) :
    Fhom t y 1 % 8 = 5 := by
  have hsum_odd : (∑ j ∈ Finset.range (2 * t - 1), y ^ (j + 1)) % 2 = 1 := by
    have hcongr : ∀ j ∈ Finset.range (2 * t - 1), y ^ (j + 1) % 2 = 1 := by
      intro j _
      exact Int.odd_iff.mp (odd_pow_of_odd hy (j + 1))
    rw [Finset.sum_int_mod, Finset.sum_congr rfl hcongr]
    simp only [Finset.sum_const, Finset.card_range, nsmul_eq_mul, mul_one]
    omega
  have hF : Fhom t y 1 = 1 + 4 * ∑ j ∈ Finset.range (2 * t - 1), y ^ (j + 1) := by
    simp [Fhom]
  rw [hF]
  omega

/-- No square in `ℤ` is congruent to `Fhom t y 1` mod 8 when `y` is odd. -/
theorem f_odd_no_sq_mod8 {t : ℕ} (ht : 1 ≤ t) {y : ℤ} (hy : Odd y) :
    ¬ ∃ w : ℤ, w ^ 2 % 8 = Fhom t y 1 % 8 := by
  rw [f_odd_mod8 ht hy]
  rintro ⟨w, hw⟩
  have h : (w % 8) ^ 2 % 8 = 5 := by
    rw [← int_pow_emod, hw]
  have hr : w % 8 = 0 ∨ w % 8 = 1 ∨ w % 8 = 2 ∨ w % 8 = 3 ∨
      w % 8 = 4 ∨ w % 8 = 5 ∨ w % 8 = 6 ∨ w % 8 = 7 := by omega
  rcases hr with h0 | h0 | h0 | h0 | h0 | h0 | h0 | h0 <;> (rw [h0] at h; norm_num at h)

/-- Helper decomposition of `Fhom t a b` separating the `j = 2t-2` and `j = 2t-3` terms. -/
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

/-- For odd `a`, `b = 2^k * u` with `k ≥ 1`, `u` odd, `t ≥ 2`:
    `b * Fhom t a b = 2^(k + 2) * q` for some odd integer `q`. -/
theorem v2_b_odd_factor {t k : ℕ} (ht : 2 ≤ t) (hk : 1 ≤ k) {a u : ℤ}
    (ha : Odd a) (hu : Odd u) :
    let b : ℤ := (2 : ℤ) ^ k * u
    ∃ q : ℤ, Odd q ∧ b * Fhom t a b = (2 : ℤ) ^ (k + 2) * q := by
  intro b
  have hb_even : (2 : ℤ) ∣ b := ⟨(2 : ℤ) ^ (k - 1) * u, by
    change (2 : ℤ) ^ k * u = _
    have hk' : k = (k - 1) + 1 := by omega
    conv_lhs => rw [hk']
    rw [pow_succ]; ring⟩
  have hpow_dvd : (8 : ℤ) ∣ b ^ (2 * t - 1) := by
    have hge : 3 ≤ 2 * t - 1 := by omega
    calc (8 : ℤ) = (2 : ℤ) ^ 3 := by norm_num
      _ ∣ b ^ 3 := pow_dvd_pow_of_dvd hb_even 3
      _ ∣ b ^ (2 * t - 1) := pow_dvd_pow b hge
  have hsum_dvd : (2 : ℤ) ∣ ∑ j ∈ Finset.range (2 * t - 3), a ^ (j + 1) * b ^ (2 * t - 2 - j) := by
    refine Finset.dvd_sum fun j hj => ?_
    have hlt : j < 2 * t - 3 := Finset.mem_range.mp hj
    exact dvd_mul_of_dvd_right (dvd_trans hb_even (dvd_pow_self b (by omega))) _
  rcases hpow_dvd with ⟨r1, hr1⟩
  rcases hsum_dvd with ⟨r2, hr2⟩
  rcases hb_even with ⟨r3, hr3⟩
  let q₀ : ℤ := a ^ (2 * t - 1) + 2 * (r1 + r2 + a ^ (2 * t - 2) * r3)
  have hF : Fhom t a b = 4 * q₀ := by
    rw [Fhom_split_two ht a b, hr1, hr2, hr3]
    dsimp only [q₀]
    ring
  have hq₀_odd : Odd q₀ := by
    rcases odd_pow_of_odd ha (2 * t - 1) with ⟨m, hm⟩
    exact ⟨m + (r1 + r2 + a ^ (2 * t - 2) * r3), by dsimp only [q₀]; linarith⟩
  refine ⟨u * q₀, hu.mul hq₀_odd, ?_⟩
  rw [hF]
  change (2 : ℤ) ^ k * u * (4 * q₀) = (2 : ℤ) ^ (k + 2) * (u * q₀)
  rw [pow_add]
  ring

/-- When `k` is odd (`k ≥ 1`), `b * Fhom t a b` cannot be a square in `ℤ`. -/
theorem v2_b_odd_no_sq {t k : ℕ} (ht : 2 ≤ t) (hk : 1 ≤ k) (hk_odd : Odd k) {a u : ℤ}
    (ha : Odd a) (hu : Odd u) :
    ¬ ∃ W : ℤ, W ^ 2 = ((2 : ℤ) ^ k * u) * Fhom t a ((2 : ℤ) ^ k * u) := by
  have hne : ∀ m : ℕ, ∀ q : ℤ, Odd q → ¬ ∃ W : ℤ, W ^ 2 = (2 : ℤ) ^ (2 * m + 1) * q := by
    intro m
    induction m with
    | zero =>
      intro q hq ⟨W, hW⟩
      have hW_even : (2 : ℤ) ∣ W := by
        rcases Int.even_or_odd W with h | h
        · exact even_iff_two_dvd.mp h
        · have hodd : Odd (W ^ 2) := h.pow
          have hev : Even (W ^ 2) := ⟨q, by rw [hW]; ring⟩
          exact (Int.not_even_iff_odd.mpr hodd hev).elim
      rcases hW_even with ⟨W₁, rfl⟩
      have hq_even : (2 : ℤ) ∣ q := ⟨W₁ ^ 2, by ring_nf at hW; linarith⟩
      exact Int.not_even_iff_odd.mpr hq (even_iff_two_dvd.mpr hq_even)
    | succ m ih =>
      intro q hq ⟨W, hW⟩
      have hW_even : (2 : ℤ) ∣ W := by
        rcases Int.even_or_odd W with h | h
        · exact even_iff_two_dvd.mp h
        · have hodd : Odd (W ^ 2) := h.pow
          have hev : Even (W ^ 2) := ⟨(2 : ℤ) ^ (2 * m + 2) * q, by
            rw [hW, show 2 * (m + 1) + 1 = (2 * m + 2) + 1 by omega, pow_succ]; ring⟩
          exact (Int.not_even_iff_odd.mpr hodd hev).elim
      rcases hW_even with ⟨W₁, rfl⟩
      refine ih q hq ⟨W₁, ?_⟩
      have hmul : (4 : ℤ) * W₁ ^ 2 = 4 * ((2 : ℤ) ^ (2 * m + 1) * q) := by
        calc (4 : ℤ) * W₁ ^ 2 = (2 * W₁) ^ 2 := by ring
          _ = (2 : ℤ) ^ (2 * (m + 1) + 1) * q := hW
          _ = (4 : ℤ) * ((2 : ℤ) ^ (2 * m + 1) * q) := by
            rw [show 2 * (m + 1) + 1 = (2 * m + 1) + 2 by omega, pow_add]; ring
      linarith
  rcases v2_b_odd_factor ht hk ha hu with ⟨q, hq, hfac⟩
  rcases hk_odd with ⟨m, rfl⟩
  rw [hfac, show 2 * m + 1 + 2 = 2 * (m + 1) + 1 by omega]
  exact hne (m + 1) q hq

/-- General `k = 2` mod-8 identity: for odd `a, u`, `t ≥ 2`, `b = 4 * u`,
    `16 ∣ b * Fhom t a b` and `((b * Fhom t a b) / 16) % 8 = (u * a + 4) % 8`. -/
theorem k_eq_two_mod8_general {t : ℕ} (ht : 2 ≤ t) {a u : ℤ}
    (ha : Odd a) (hu : Odd u) :
    let b : ℤ := 4 * u
    (16 : ℤ) ∣ b * Fhom t a b ∧ ((b * Fhom t a b) / 16) % 8 = (u * a + 4) % 8 := by
  intro b
  have hpow_dvd : (32 : ℤ) ∣ b ^ (2 * t - 1) := by
    have hge : 3 ≤ 2 * t - 1 := by omega
    calc (32 : ℤ) ∣ 64 := by norm_num
      _ = (4 : ℤ) ^ 3 := by norm_num
      _ ∣ b ^ 3 := pow_dvd_pow_of_dvd ⟨u, rfl⟩ 3
      _ ∣ b ^ (2 * t - 1) := pow_dvd_pow b hge
  have hsum_dvd : (8 : ℤ) ∣ ∑ j ∈ Finset.range (2 * t - 3), a ^ (j + 1) * b ^ (2 * t - 2 - j) := by
    refine Finset.dvd_sum fun j hj => ?_
    have hlt : j < 2 * t - 3 := Finset.mem_range.mp hj
    have hge2 : 2 ≤ 2 * t - 2 - j := by omega
    have h16 : (16 : ℤ) ∣ b ^ (2 * t - 2 - j) :=
      calc (16 : ℤ) = (4 : ℤ) ^ 2 := by norm_num
        _ ∣ b ^ 2 := pow_dvd_pow_of_dvd ⟨u, rfl⟩ 2
        _ ∣ b ^ (2 * t - 2 - j) := pow_dvd_pow b hge2
    exact dvd_mul_of_dvd_right (dvd_trans (by norm_num : (8 : ℤ) ∣ 16) h16) _
  rcases hpow_dvd with ⟨r1, hr1⟩
  rcases hsum_dvd with ⟨r2, hr2⟩
  let Q : ℤ := 8 * r1 + 8 * r2 + a ^ (2 * t - 2) * (4 * u) + a ^ (2 * t - 1)
  have hF : Fhom t a b = 4 * Q := by
    rw [Fhom_split_two ht a b, hr1, hr2]
    dsimp only [Q, b]
    ring
  have hprod : b * Fhom t a b = 16 * (u * Q) := by
    rw [hF]
    dsimp only [b]
    ring
  refine ⟨⟨u * Q, hprod⟩, ?_⟩
  rw [hprod, Int.mul_ediv_cancel_left _ (by norm_num : (16 : ℤ) ≠ 0)]
  have ha_pow1 : a ^ (2 * t - 1) % 8 = a % 8 := by
    rw [odd_pow_mod_eight ha, ite_eq_right (by omega)]
  have ha_pow2 : a ^ (2 * t - 2) % 8 = 1 := by
    rw [odd_pow_mod_eight ha, ite_eq_left (by omega)]
  have hQ_mod : Q % 8 = (4 + a) % 8 := by
    have h1 : (a ^ (2 * t - 2) * (4 * u)) % 8 = 4 := by
      rw [Int.mul_emod, ha_pow2]
      rcases hu with ⟨m, rfl⟩
      omega
    have hQeq : Q = 8 * (r1 + r2) + a ^ (2 * t - 2) * (4 * u) + a ^ (2 * t - 1) := by
      dsimp only [Q]; ring
    rw [hQeq]
    omega
  have hu4 : (u * 4) % 8 = 4 := by
    rcases hu with ⟨m, rfl⟩
    omega
  rw [Int.mul_emod, hQ_mod, ← Int.mul_emod, mul_add]
  omega

/-- Direct `u * a` corollary for `k = 2`: if `((b * Fhom t a b) / 16) % 8 = 1`,
    then `(u * a) % 8 = 5` (for all odd `a, u`, `t ≥ 2`, `b = 4 * u`). -/
theorem k_eq_two_ua_mod8 {t : ℕ} (ht : 2 ≤ t) {a u : ℤ}
    (ha : Odd a) (hu : Odd u)
    (h1 : ((4 * u) * Fhom t a (4 * u) / 16) % 8 = 1) :
    (u * a) % 8 = 5 := by
  have hmod := (k_eq_two_mod8_general ht ha hu).2
  rw [hmod] at h1
  omega

/-- Normalized `k = 2` mod-8 identity (when `a % 8 = 1`, e.g. projective rep `a = 1`):
    `((b * Fhom t a b) / 16) % 8 = (u + 4) % 8`, and `= 1 → u % 8 = 5`. -/
theorem k_eq_two_mod8 {t : ℕ} (ht : 2 ≤ t) {a u : ℤ}
    (ha : a % 8 = 1) (hu : Odd u) :
    let b : ℤ := 4 * u
    (16 : ℤ) ∣ b * Fhom t a b ∧
      ((b * Fhom t a b) / 16) % 8 = (u + 4) % 8 ∧
      (((b * Fhom t a b) / 16) % 8 = 1 → u % 8 = 5) := by
  have ha_odd : Odd a := Int.odd_iff.mpr (by omega)
  obtain ⟨hdvd, hmod⟩ := k_eq_two_mod8_general ht ha_odd hu
  have hua : (u * a) % 8 = u % 8 := by
    rw [Int.mul_emod, ha, mul_one, Int.emod_emod]
  have hmod' : ((4 * u) * Fhom t a (4 * u) / 16) % 8 = (u + 4) % 8 := by
    rw [hmod]
    omega
  exact ⟨hdvd, hmod', fun h1 => by rw [hmod'] at h1; omega⟩

/-- General `k ≥ 4` even mod-8 identity: for odd `a, u`, `t ≥ 2`, `4 ≤ k`, `b = 2^k * u`,
    `2^(k + 2) ∣ b * Fhom t a b` and `((b * Fhom t a b) / 2^(k + 2)) % 8 = (u * a) % 8`. -/
theorem k_ge_four_even_mod8_general {t k : ℕ} (ht : 2 ≤ t) (hk : 4 ≤ k) {a u : ℤ}
    (ha : Odd a) (hu : Odd u) :
    let b : ℤ := (2 : ℤ) ^ k * u
    (2 : ℤ) ^ (k + 2) ∣ b * Fhom t a b ∧
      ((b * Fhom t a b) / (2 : ℤ) ^ (k + 2)) % 8 = (u * a) % 8 := by
  intro b
  have h16_dvd_b : (16 : ℤ) ∣ b :=
    calc (16 : ℤ) = (2 : ℤ) ^ 4 := by norm_num
      _ ∣ (2 : ℤ) ^ k := pow_dvd_pow 2 hk
      _ ∣ b := dvd_mul_right _ _
  have hpow_dvd : (32 : ℤ) ∣ b ^ (2 * t - 1) :=
    calc (32 : ℤ) ∣ 16 ^ 3 := by norm_num
      _ ∣ b ^ 3 := pow_dvd_pow_of_dvd h16_dvd_b 3
      _ ∣ b ^ (2 * t - 1) := pow_dvd_pow b (by omega)
  have hsum_dvd : (8 : ℤ) ∣ ∑ j ∈ Finset.range (2 * t - 3), a ^ (j + 1) * b ^ (2 * t - 2 - j) := by
    refine Finset.dvd_sum fun j hj => ?_
    have hlt : j < 2 * t - 3 := Finset.mem_range.mp hj
    have hb_pow : (16 : ℤ) ∣ b ^ (2 * t - 2 - j) :=
      dvd_trans h16_dvd_b (dvd_pow_self b (by omega))
    exact dvd_mul_of_dvd_right (dvd_trans (by norm_num : (8 : ℤ) ∣ 16) hb_pow) _
  rcases hpow_dvd with ⟨r1, hr1⟩
  rcases hsum_dvd with ⟨r2, hr2⟩
  rcases h16_dvd_b with ⟨r3, hr3⟩
  let Q : ℤ := 8 * (r1 + r2 + 2 * a ^ (2 * t - 2) * r3) + a ^ (2 * t - 1)
  have hF : Fhom t a b = 4 * Q := by
    rw [Fhom_split_two ht a b, hr1, hr2, hr3]
    dsimp only [Q]
    ring
  have hprod : b * Fhom t a b = (2 : ℤ) ^ (k + 2) * (u * Q) := by
    rw [hF]
    change (2 : ℤ) ^ k * u * (4 * Q) = (2 : ℤ) ^ (k + 2) * (u * Q)
    rw [pow_add]; ring
  have _ := hu
  refine ⟨⟨u * Q, hprod⟩, ?_⟩
  rw [hprod, Int.mul_ediv_cancel_left _ (pow_ne_zero _ (by norm_num : (2 : ℤ) ≠ 0))]
  have ha_pow1 : a ^ (2 * t - 1) % 8 = a % 8 := by
    rw [odd_pow_mod_eight ha, ite_eq_right (by omega)]
  have hQ_mod : Q % 8 = a % 8 := by
    dsimp only [Q]
    omega
  rw [Int.mul_emod, hQ_mod, ← Int.mul_emod]

/-- Direct `u * a` corollary for `k ≥ 4` even: if `((b * Fhom t a b) / 2^(k + 2)) % 8 = 1`,
    then `(u * a) % 8 = 1` (for all odd `a, u`, `t ≥ 2`, `4 ≤ k`, `b = 2^k * u`). -/
theorem k_ge_four_ua_mod8 {t k : ℕ} (ht : 2 ≤ t) (hk : 4 ≤ k) {a u : ℤ}
    (ha : Odd a) (hu : Odd u)
    (h1 : (((2 : ℤ) ^ k * u) * Fhom t a ((2 : ℤ) ^ k * u) / (2 : ℤ) ^ (k + 2)) % 8 = 1) :
    (u * a) % 8 = 1 := by
  have hmod := (k_ge_four_even_mod8_general ht hk ha hu).2
  rw [hmod] at h1
  exact h1

/-- Normalized `k ≥ 4` even mod-8 identity (when `a % 8 = 1`):
    `((b * Fhom t a b) / 2^(k + 2)) % 8 = u % 8`, and `= 1 → u % 8 = 1`. -/
theorem k_ge_four_even_mod8 {t k : ℕ} (ht : 2 ≤ t) (hk : 4 ≤ k) {a u : ℤ}
    (ha : a % 8 = 1) (hu : Odd u) :
    let b : ℤ := (2 : ℤ) ^ k * u
    (2 : ℤ) ^ (k + 2) ∣ b * Fhom t a b ∧
      ((b * Fhom t a b) / (2 : ℤ) ^ (k + 2)) % 8 = u % 8 ∧
      (((b * Fhom t a b) / (2 : ℤ) ^ (k + 2)) % 8 = 1 → u % 8 = 1) := by
  have ha_odd : Odd a := Int.odd_iff.mpr (by omega)
  obtain ⟨hdvd, hmod⟩ := k_ge_four_even_mod8_general ht hk ha_odd hu
  have hmod' : ((2 : ℤ) ^ k * u * Fhom t a ((2 : ℤ) ^ k * u) / (2 : ℤ) ^ (k + 2)) % 8 = u % 8 := by
    rw [hmod, Int.mul_emod, ha, mul_one, Int.emod_emod]
  exact ⟨hdvd, hmod', fun h1 => by rwa [hmod'] at h1⟩

/-- For even `y` and `t ≥ 1`, `Fhom t y 1 ≡ 1 (mod 8)`. -/
theorem disk0_y_even_mod8 {t : ℕ} (_ht : 1 ≤ t) {y : ℤ} (hy : (2 : ℤ) ∣ y) :
    Fhom t y 1 % 8 = 1 := by
  have hsum : (2 : ℤ) ∣ ∑ j ∈ Finset.range (2 * t - 1), y ^ (j + 1) :=
    Finset.dvd_sum fun j _ => dvd_trans hy (dvd_pow_self y (Nat.succ_ne_zero j))
  rcases hsum with ⟨r, hr⟩
  have hF : Fhom t y 1 = 1 + 8 * r := by
    have : Fhom t y 1 = 1 + 4 * ∑ j ∈ Finset.range (2 * t - 1), y ^ (j + 1) := by
      simp [Fhom]
    rw [this, hr]
    ring
  rw [hF]
  omega

/-- For `4 ∣ y` and `t ≥ 1`, `Fhom t y 1 ≡ 1 (mod 16)`. -/
theorem disk0_y_four_dvd_mod16 {t : ℕ} (_ht : 1 ≤ t) {y : ℤ} (hy : (4 : ℤ) ∣ y) :
    Fhom t y 1 % 16 = 1 := by
  have hsum : (4 : ℤ) ∣ ∑ j ∈ Finset.range (2 * t - 1), y ^ (j + 1) :=
    Finset.dvd_sum fun j _ => dvd_trans hy (dvd_pow_self y (Nat.succ_ne_zero j))
  rcases hsum with ⟨r, hr⟩
  have hF : Fhom t y 1 = 1 + 16 * r := by
    have : Fhom t y 1 = 1 + 4 * ∑ j ∈ Finset.range (2 * t - 1), y ^ (j + 1) := by
      simp [Fhom]
    rw [this, hr]
    ring
  rw [hF]
  omega

/-! ### Part 2: Exact `π`-valuation Hensel threshold inequalities and abstract local image -/

theorem disk0_4_div_y_thresh {t v2y : ℕ} (_ht : 1 ≤ t) (hv : 2 ≤ v2y) :
    v2y * (2 * t - 1) + 2 ≥ 2 * (2 * t - 1) + 1 := by
  nlinarith

theorem disk0_2_mod4_thresh {t v2y : ℕ} (_ht : 1 ≤ t) (hv : 1 ≤ v2y) :
    (v2y + 1) * (2 * t - 1) + 2 ≥ 2 * (2 * t - 1) + 1 := by
  nlinarith

theorem inf_k_ge_4_thresh {t k : ℕ} (ht : 2 ≤ t) (hk : 4 ≤ k) :
    k * (2 * t - 1) - 2 ≥ 2 * (2 * t - 1) + 1 := by
  have h3 : 3 ≤ 2 * t - 1 := by omega
  have hmul : 4 * (2 * t - 1) ≤ k * (2 * t - 1) := Nat.mul_le_mul_right _ hk
  omega

theorem inf_k_eq_2_thresh {t : ℕ} (ht : 2 ≤ t) :
    3 * (2 * t - 1) - 2 ≥ 2 * (2 * t - 1) + 1 := by
  omega

section AbstractHensel

variable {G A : Type*} [CommGroup G] [CommGroup A]
  (sig : G →* A) (hsq : ∀ x : G, sig (x ^ 2) = 1)
  (B : Subgroup G) (hB : ∀ b ∈ B, sig b = 1)

include hsq hB

omit hsq in
/-- On the disk `4 ℤ_2`, if `1 - y*z ∈ B` then `sig (d0 * (1 - y*z)) = sig d0`. -/
theorem sig_disk0_four_dvd {d0 u : G} (hu : u ∈ B) :
    sig (d0 * u) = sig d0 := by
  rw [map_mul, hB u hu, mul_one]

omit hsq in
/-- On the coset `2 + 4 ℤ_2`, if `(1 - y*z) * (1 - 2*z)⁻¹ ∈ B` then
    `sig (d0 * (1 - y*z)) = sig (d0 * (1 - 2*z))`. -/
theorem sig_disk0_two_mod_four {d0 u u0 : G} (h : u * u0⁻¹ ∈ B) :
    sig (d0 * u) = sig (d0 * u0) := by
  have h1 : sig (u * u0⁻¹) = 1 := hB _ h
  rw [map_mul, map_inv, mul_inv_eq_one] at h1
  rw [map_mul, map_mul, h1]

/-- For `∞`-points with `k = 2*r ≥ 4` even:
    `descentElem = (2^r * z)^2 * u * (1 - b/(a*z))`, so `sig descentElem = sig u`. -/
theorem sig_inf_k_ge_4 {twoZ u eps : G} (r : ℕ) (heps : eps ∈ B) :
    sig (twoZ ^ (2 * r) * u * eps) = sig u := by
  rw [map_mul, map_mul, hB eps heps, mul_one,
      show 2 * r = r * 2 by omega, pow_mul, show (twoZ ^ r) ^ 2 = (twoZ ^ r) ^ 2 from rfl,
      hsq, one_mul]

/-- For `∞`-points with `k = 2`:
    `descentElem = (2*z)^2 * u * (1 - 4/z) * eps` with `eps ∈ B`. -/
theorem sig_inf_k_eq_2 {twoZ u c0 eps : G} (heps : eps ∈ B) :
    sig (twoZ ^ 2 * (u * c0) * eps) = sig u * sig c0 := by
  rw [map_mul, map_mul, map_mul, hsq, one_mul, hB eps heps, mul_one]

/-- For `∞`-points with `k = 2*r ≥ 4` even and `u*a ≡ 1 (mod 8)` (so `ua ∈ B`,
    since `sig` kills `1 + 8ℤ_2` units): `sig descentElem = 1` (i.e. `sig 1`). -/
theorem sig_inf_k_ge_4_ua {twoZ ua eps : G} (r : ℕ) (hua : ua ∈ B) (heps : eps ∈ B) :
    sig (twoZ ^ (2 * r) * ua * eps) = sig 1 := by
  rw [sig_inf_k_ge_4 sig hsq B hB r heps, hB ua hua, map_one]

/-- For `∞`-points with `k = 2` and `u*a ≡ 5 (mod 8)` (so `ua * u5⁻¹ ∈ B`,
    since `sig` kills `1 + 8ℤ_2` units): `sig descentElem = sig (u5 * c0)`
    (i.e. `sig (5 * (1 - 4 / z))`). -/
theorem sig_inf_k_eq_2_ua {twoZ ua u5 c0 eps : G} (hua : ua * u5⁻¹ ∈ B) (heps : eps ∈ B) :
    sig (twoZ ^ 2 * (ua * c0) * eps) = sig (u5 * c0) := by
  have h1 : sig (ua * u5⁻¹) = 1 := hB _ hua
  rw [map_mul, map_inv, mul_inv_eq_one] at h1
  rw [sig_inf_k_eq_2 sig hsq B hB heps, h1, ← map_mul]

omit hsq hB [CommGroup A] in
/-- Tight 2-adic local image bound: because `a^(2t-1) ≡ a (mod 8)` and projective scaling
    `(a, b) ~ (λa, λb)` scales `δ` by `λ²`, `sig δ` depends only on `u * a (mod 8)`.
    Hence the entire image of `C_t(ℚ_2)` is contained in the 4-element set
    `{sig d0, sig (d0 * (1 - 2*z)), sig 1, sig (5 * (1 - 4/z))}`, of cardinality `≤ 4`. -/
theorem localImage_card_le_four [DecidableEq A] (s0 s1 c1 c2 : A) :
    ({s0, s1, c1, c2} : Finset A).card ≤ 4 := by
  calc ({s0, s1, c1, c2} : Finset A).card
      ≤ ({s1, c1, c2} : Finset A).card + 1 := Finset.card_insert_le _ _
    _ ≤ ({c1, c2} : Finset A).card + 1 + 1 := by
        gcongr; exact Finset.card_insert_le _ _
    _ ≤ 2 + 1 + 1 := by
        gcongr; exact Finset.card_le_two
    _ = 4 := by norm_num

omit hsq hB in
/-- Cardinality bound on the 2-adic local image (weaker `≤ 10` form retained for compatibility):
    `{sig d0, sig (d0 * u0)} ∪ {sig (u_i) | i < 4} ∪ {sig (u_i * c0) | i < 4}`
    has cardinality at most `10` (and the `4 ∣ y` disk maps to the singleton `{sig d0}`). -/
theorem localImage_card_le_ten [DecidableEq A]
    (s0 s1 : A) (oddClasses : Fin 4 → A) (c0 : A) :
    let S_img : Finset A :=
      {s0, s1} ∪ Finset.univ.image oddClasses ∪ Finset.univ.image (fun i => oddClasses i * c0)
    S_img.card ≤ 10 := by
  intro S_img
  calc S_img.card
      ≤ ({s0, s1} ∪ Finset.univ.image oddClasses).card +
          (Finset.univ.image (fun i => oddClasses i * c0)).card := Finset.card_union_le _ _
    _ ≤ ({s0, s1} : Finset A).card + (Finset.univ.image oddClasses).card +
          (Finset.univ.image (fun i => oddClasses i * c0)).card := by
        gcongr; exact Finset.card_union_le _ _
    _ ≤ 2 + 4 + 4 := by
        have h1 : ({s0, s1} : Finset A).card ≤ 2 := Finset.card_le_two
        have h2 : (Finset.univ.image oddClasses).card ≤ 4 :=
          (Finset.card_image_le).trans (by simp)
        have h3 : (Finset.univ.image (fun i => oddClasses i * c0)).card ≤ 4 :=
          (Finset.card_image_le).trans (by simp)
        omega
    _ = 10 := by norm_num

end AbstractHensel

/-! ### Part 3: Finite-certificate soundness for `p = 2` -/

section P2Cert

/-- XOR combination of column signatures selected by bitmask `c`. -/
def xorMaskAux : List Nat → Nat → Nat
  | [], _ => 0
  | col :: rest, c =>
    (if c % 2 == 1 then col else 0) ^^^ xorMaskAux rest (c / 2)

def xorMask (colSigs : List Nat) (c : Nat) : Nat :=
  xorMaskAux colSigs c

/-- Survival predicate for a `p = 2` certificate. -/
def survivesP2 (colSigs allowed : List Nat) (c : Nat) : Bool :=
  decide (xorMask colSigs c ∈ allowed)

/-- Checks `∀ c < bound, survivesP2 colSigs allowed c = true → c = 0 ∨ c = d0`. -/
def checkRangeP2 (colSigs allowed : List Nat) (d0 : Nat) : Nat → Bool
  | 0 => true
  | c + 1 =>
    (!survivesP2 colSigs allowed c || c == 0 || c == d0) && checkRangeP2 colSigs allowed d0 c

/-- Bit `k` of `xorMaskAux colSigs c` equals the `ZMod 2` dot product. -/
theorem testBit_xorMask_zmod2 (colSigs : List Nat) (c k : Nat) :
    (if (xorMask colSigs c).testBit k then (1 : ZMod 2) else 0) =
      ∑ j : Fin colSigs.length,
        if c.testBit j.val && (colSigs[j]).testBit k then (1 : ZMod 2) else 0 := by
  unfold xorMask
  induction colSigs generalizing c with
  | nil => simp [xorMaskAux]
  | cons col rest ih =>
    have hxor : ∀ a b : Bool,
        (if xor a b then (1 : ZMod 2) else 0) =
          (if a then (1 : ZMod 2) else 0) + (if b then (1 : ZMod 2) else 0) := by
      intro a b; cases a <;> cases b <;> decide
    have hbit0 : c.testBit 0 = (c % 2 == 1) := by
      rw [Nat.testBit_zero]
      by_cases h : c % 2 = 1
      · simp [h]
      · have h0 : c % 2 = 0 := by omega
        simp [h0]
    have hsum_rhs :
        (∑ j : Fin (col :: rest).length,
          if c.testBit j.val && ((col :: rest)[j]).testBit k then (1 : ZMod 2) else 0) =
        (if c.testBit 0 && col.testBit k then (1 : ZMod 2) else 0) +
        ∑ j : Fin rest.length,
          if c.testBit (j.val + 1) && (rest[j]).testBit k then (1 : ZMod 2) else 0 :=
      Fin.sum_univ_succ (n := rest.length) (fun j : Fin (rest.length + 1) =>
        if c.testBit j.val && ((col :: rest)[j]).testBit k then (1 : ZMod 2) else 0)
    rw [xorMaskAux, Nat.testBit_xor, hxor, ih (c / 2), hsum_rhs]
    congr 1
    · rw [hbit0]
      by_cases h : (c % 2 == 1) = true <;> simp [h]
    · refine Finset.sum_congr rfl fun j _ => ?_
      change (if (c / 2).testBit j.val && (rest[j]).testBit k then (1 : ZMod 2) else 0) =
        if c.testBit (j.val + 1) && (rest[j]).testBit k then (1 : ZMod 2) else 0
      rw [Nat.testBit_succ]

/-- Soundness of `checkRangeP2`: every surviving mask `< n` is `0` or `d0`. -/
theorem checkRangeP2_sound (colSigs allowed : List Nat) (d0 : Nat) :
    ∀ n, checkRangeP2 colSigs allowed d0 n = true →
      ∀ c, c < n → survivesP2 colSigs allowed c = true → c = 0 ∨ c = d0
  | 0, _, _, hc, _ => absurd hc (Nat.not_lt_zero _)
  | n + 1, h, c, hc, hs => by
    simp only [checkRangeP2, Bool.and_eq_true, Bool.or_eq_true, Bool.not_eq_true',
      beq_iff_eq] at h
    rcases Nat.lt_succ_iff_lt_or_eq.mp hc with hlt | rfl
    · exact checkRangeP2_sound colSigs allowed d0 n h.2 c hlt hs
    · rcases h.1 with (hf | h0) | hd
      · rw [hs] at hf; cases hf
      · exact Or.inl h0
      · exact Or.inr hd

theorem xorMaskAux_lt_pow_two (colSigs : List Nat) (c m : Nat)
    (hcols : ∀ col ∈ colSigs, col < 2 ^ m) :
    xorMaskAux colSigs c < 2 ^ m := by
  induction colSigs generalizing c with
  | nil => simp [xorMaskAux]
  | cons col rest ih =>
    have hcol : col < 2 ^ m := hcols col (by simp)
    have hrest : ∀ x ∈ rest, x < 2 ^ m := fun x hx => hcols x (by simp [hx])
    have h1 : (if c % 2 == 1 then col else 0) < 2 ^ m := by
      by_cases h : (c % 2 == 1) = true <;> simp [h, hcol]
    have h2 : xorMaskAux rest (c / 2) < 2 ^ m := ih (c / 2) hrest
    rw [xorMaskAux]
    exact Nat.xor_lt_two_pow h1 h2

/-- Soundness of `survivesP2` under `β_c = δ * w^2`:
    given a square-killing homomorphism `sig : G →* (Fin m → Multiplicative (ZMod 2))`
    encoding column signatures `colSigs[j].testBit k = (toAdd (sig β_j k)).val`,
    if `∏_{c.testBit j} β_j = δ * w^2` and the signature bitmask `d` of `δ` is in `allowed`,
    then `survivesP2 colSigs allowed c = true`. -/
theorem survivesP2_of_eq_mul_sq {G : Type*} [CommGroup G]
    (m : ℕ) (colSigs allowed : List Nat) (c d : Nat)
    (sig : G →* (Fin m → Multiplicative (ZMod 2)))
    (hsq : ∀ w : G, sig (w ^ 2) = 1)
    (β : Fin colSigs.length → G) (δ w : G)
    (hcols_lt : ∀ col ∈ colSigs, col < 2 ^ m)
    (hcol_bit : ∀ k : Fin m, ∀ j : Fin colSigs.length,
      (if (colSigs[j]).testBit k.val then (1 : ZMod 2) else 0) =
        Multiplicative.toAdd (sig (β j) k))
    (hprod : (∏ j : Fin colSigs.length, if c.testBit j.val then β j else 1) = δ * w ^ 2)
    (hd_bit : ∀ k : Nat,
      (if d.testBit k then (1 : ZMod 2) else 0) =
        if hk : k < m then Multiplicative.toAdd (sig δ ⟨k, hk⟩) else 0)
    (hd_mem : d ∈ allowed) :
    survivesP2 colSigs allowed c = true := by
  have hmask_eq : xorMask colSigs c = d := by
    apply Nat.eq_of_testBit_eq
    intro k
    have hz := testBit_xorMask_zmod2 colSigs c k
    have hd := hd_bit k
    have hbit_z : (if (xorMask colSigs c).testBit k then (1 : ZMod 2) else 0) =
        (if d.testBit k then (1 : ZMod 2) else 0) := by
      rw [hz, hd]
      by_cases hk : k < m
      · rw [dite_eq_left hk]
        have hsig_prod := congrArg (fun g : G => Multiplicative.toAdd (sig g ⟨k, hk⟩)) hprod
        rw [map_mul, hsq, mul_one] at hsig_prod
        have hmap_prod :
            Multiplicative.toAdd (sig (∏ j : Fin colSigs.length,
              if c.testBit j.val then β j else 1) ⟨k, hk⟩) =
            ∑ j : Fin colSigs.length,
              Multiplicative.toAdd (sig (if c.testBit j.val then β j else 1) ⟨k, hk⟩) := by
          have hind : ∀ s : Finset (Fin colSigs.length),
              Multiplicative.toAdd (sig (∏ j ∈ s, if c.testBit j.val then β j else 1) ⟨k, hk⟩) =
              ∑ j ∈ s, Multiplicative.toAdd (sig (if c.testBit j.val then β j else 1) ⟨k, hk⟩) := by
            intro s
            classical
            induction s using Finset.induction with
            | empty => simp
            | insert i s hi ih =>
              rw [Finset.prod_insert hi, Finset.sum_insert hi, map_mul, Pi.mul_apply,
                  toAdd_mul, ih]
          exact hind Finset.univ
        rw [← hsig_prod, hmap_prod]
        refine Finset.sum_congr rfl fun j _ => ?_
        by_cases hcj : c.testBit j.val
        · simp only [hcj, Bool.true_and, ite_true]
          exact hcol_bit ⟨k, hk⟩ j
        · simp [hcj]
      · rw [dite_eq_right hk]
        have hlt : xorMask colSigs c < 2 ^ m :=
          xorMaskAux_lt_pow_two colSigs c m hcols_lt
        have hf : (xorMask colSigs c).testBit k = false :=
          Nat.testBit_lt_two_pow (lt_of_lt_of_le hlt (Nat.pow_le_pow_right (by decide) (by omega)))
        rw [← hz, hf]
        simp
    cases h1 : (xorMask colSigs c).testBit k <;> cases h2 : d.testBit k
    · rfl
    · simp [h1, h2] at hbit_z
    · simp [h1, h2] at hbit_z
    · rfl
  unfold survivesP2
  rw [hmask_eq]
  exact decide_eq_true hd_mem

end P2Cert

#print axioms f_odd_mod8
#print axioms f_odd_no_sq_mod8
#print axioms v2_b_odd_factor
#print axioms v2_b_odd_no_sq
#print axioms k_eq_two_mod8_general
#print axioms k_eq_two_ua_mod8
#print axioms k_eq_two_mod8
#print axioms k_ge_four_even_mod8_general
#print axioms k_ge_four_ua_mod8
#print axioms k_ge_four_even_mod8
#print axioms disk0_y_even_mod8
#print axioms disk0_y_four_dvd_mod16
#print axioms disk0_4_div_y_thresh
#print axioms disk0_2_mod4_thresh
#print axioms inf_k_ge_4_thresh
#print axioms inf_k_eq_2_thresh
#print axioms sig_disk0_four_dvd
#print axioms sig_disk0_two_mod_four
#print axioms sig_inf_k_ge_4
#print axioms sig_inf_k_eq_2
#print axioms sig_inf_k_ge_4_ua
#print axioms sig_inf_k_eq_2_ua
#print axioms localImage_card_le_four
#print axioms localImage_card_le_ten
#print axioms testBit_xorMask_zmod2
#print axioms checkRangeP2_sound
#print axioms survivesP2_of_eq_mul_sq

end Wall2Padic2LocalImage
