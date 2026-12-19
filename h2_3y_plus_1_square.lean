import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring.Basic
import Mathlib.Tactic.Zify
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.ByContra
import Mathlib.RingTheory.Coprime.Basic
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.GCD.Basic
import Mathlib.Algebra.Ring.Parity
import h2_real_quad_theory1

/-!
# Goormaghtigh H2 (`n = 2t ≥ 4`) — Theorem T1-8: The `3y + 1 = m^2` Family (`y = 4k(3k ± 1)`)

Zero `sorry`, zero `nlinarith`, standard axioms only.

Proves unconditionally for ALL `t ≥ 1`:
  1. `h2_3y_add_one_sq_minus_impossible`:
       For EVERY `k ≥ 1`, `x^2 + x + 1 ≠ repunit (4 * k * (3 * k - 1)) (2 * t)` (mod-4 kill).
  2. `h2_3y_add_one_sq_plus_odd_impossible`:
       For EVERY odd `k ≥ 1`, `x^2 + x + 1 ≠ repunit (4 * k * (3 * k + 1)) (2 * t)` (mod-8 kill).
  3. `h2_3y_add_one_sq_even_qr_filters`:
       For EVERY `r ≥ 1`, any solution on `y = 8 * r * (6 * r + 1)` forces coprime odd `(u, v)`
       with `2 * y^t - (12 * r + 1) = (12 * r - 1) * u^2` and
       `2 * y^t + (12 * r + 1) = (4 * r + 1) * v^2`, hence:
       * `(4 * r + 1) ∣ u^2 + 1` (every prime `p ∣ 4r + 1` is `≡ 1 (mod 4)`),
       * `(12 * r - 1) ∣ v^2 - 3` (every prime `p ∣ 12r - 1` is `≡ ±1 (mod 12)`),
       * `(6 * r + 1) ∣ v^2 + 3` (every prime `p ∣ 6r + 1` is `≡ 1 (mod 3)`).
-/

namespace GoormaghtighH2ThreeYPlusOneSq

open GoormaghtighH2RealQuad

/-! ## 1. Elementary Coprime Square Factorization & Odd-Square Mod 8 -/

private theorem coprime_mul_eq_sq_left {a b c : ℕ} (ha : 0 < a) (hcop : Nat.Coprime a b)
    (heq : a * b = c ^ 2) : ∃ v : ℕ, a = v ^ 2 := by
  set v := Nat.gcd a c
  have hv_pos : 0 < v := Nat.gcd_pos_of_pos_left c ha
  obtain ⟨a', ha'⟩ := Nat.gcd_dvd_left a c
  obtain ⟨c', hc'⟩ := Nat.gcd_dvd_right a c
  have hcop_ac : Nat.Coprime a' c' := by
    have h1 : Nat.gcd (v * a') (v * c') = v := by rw [← ha', ← hc']
    rw [Nat.gcd_mul_left] at h1
    have h2 : Nat.gcd a' c' = 1 := Nat.eq_of_mul_eq_mul_left hv_pos (by simpa using h1)
    exact h2
  have hmul : v * (a' * b) = v * (v * c' ^ 2) := by
    calc v * (a' * b) = (v * a') * b := by ring
      _ = a * b := by rw [← ha']
      _ = c ^ 2 := heq
      _ = (v * c') ^ 2 := by rw [hc']
      _ = v * (v * c' ^ 2) := by ring
  have hred : a' * b = v * c' ^ 2 := Nat.eq_of_mul_eq_mul_left hv_pos hmul
  have ha'_dvd_v : a' ∣ v := by
    have hd : a' ∣ v * c' ^ 2 := ⟨b, hred.symm⟩
    exact (hcop_ac.pow_right 2).dvd_of_dvd_mul_right hd
  have hv_dvd_a' : v ∣ a' := by
    have hd : v ∣ a' * b := ⟨c' ^ 2, hred⟩
    have hvb : Nat.Coprime v b := hcop.coprime_dvd_left (Nat.gcd_dvd_left a c)
    exact hvb.dvd_of_dvd_mul_right hd
  have hveq : a' = v := Nat.dvd_antisymm ha'_dvd_v hv_dvd_a'
  exact ⟨v, by rw [ha', hveq, sq]⟩

private theorem odd_sq_mod8 {v : ℕ} (hodd : Odd v) : v ^ 2 % 8 = 1 := by
  obtain ⟨j, rfl⟩ := hodd
  have heven : 2 ∣ j * (j + 1) := by
    rcases Nat.even_or_odd j with ⟨m, hm⟩ | ⟨m, hm⟩
    · exact ⟨m * (j + 1), by rw [hm]; ring⟩
    · exact ⟨j * (m + 1), by rw [hm]; ring⟩
  obtain ⟨q, hq⟩ := heven
  have hsq : (2 * j + 1) ^ 2 = 8 * q + 1 := by
    calc (2 * j + 1) ^ 2 = 4 * (j * (j + 1)) + 1 := by ring
      _ = 4 * (2 * q) + 1 := by rw [hq]
      _ = 8 * q + 1 := by ring
  omega

private theorem pell_split_coprime {y t m : ℕ} (hy : 2 ≤ y) (ht : 1 ≤ t) (hm_odd : Odd m)
    (hm_sq : 3 * y + 1 = m ^ 2) (hm_lt : m < 2 * y ^ t) :
    Nat.Coprime (2 * y ^ t - m) (2 * y ^ t + m) := by
  rw [Nat.coprime_iff_gcd_eq_one]
  set g := Nat.gcd (2 * y ^ t - m) (2 * y ^ t + m)
  have hgl : g ∣ 2 * y ^ t - m := Nat.gcd_dvd_left _ _
  have hgr : g ∣ 2 * y ^ t + m := Nat.gcd_dvd_right _ _
  have hadd : (2 * y ^ t - m) + (2 * y ^ t + m) = 4 * y ^ t := by omega
  have hsub : (2 * y ^ t + m) - (2 * y ^ t - m) = 2 * m := by omega
  have hg_4yt : g ∣ 4 * y ^ t := hadd ▸ dvd_add hgl hgr
  have hg_2m : g ∣ 2 * m := hsub ▸ Nat.dvd_sub hgr hgl
  have hg_odd : ¬ 2 ∣ g := by
    intro h2
    have h2r : 2 ∣ 2 * y ^ t + m := dvd_trans h2 hgr
    obtain ⟨a, ha⟩ := h2r
    obtain ⟨b, rfl⟩ := hm_odd
    omega
  have hg_cop2 : Nat.Coprime g 2 :=
    (by decide : Nat.Prime 2).coprime_iff_not_dvd.mpr hg_odd |>.symm
  have hg_m : g ∣ m := hg_cop2.dvd_of_dvd_mul_left hg_2m
  have hg_yt : g ∣ y ^ t := (hg_cop2.pow_right 2).dvd_of_dvd_mul_left (by simpa [show 4 = 2 ^ 2 by norm_num] using hg_4yt)
  have hg_cop_m_y : Nat.Coprime m y := by
    rw [Nat.coprime_iff_gcd_eq_one]
    set d := Nat.gcd m y
    have hd_m2 : d ∣ m ^ 2 := dvd_trans (Nat.gcd_dvd_left m y) (dvd_pow_self m (by omega))
    have hd_3y : d ∣ 3 * y := dvd_mul_of_dvd_right (Nat.gcd_dvd_right m y) 3
    have hd_1 : d ∣ 1 := by
      have : 3 * y + 1 - 3 * y = 1 := by omega
      rw [← this]
      exact Nat.dvd_sub (hm_sq ▸ hd_m2) hd_3y
    exact Nat.eq_one_of_dvd_one hd_1
  have hg_cop_yt : Nat.Coprime g (y ^ t) := (hg_cop_m_y.coprime_dvd_left hg_m).pow_right t
  exact Nat.eq_one_of_dvd_one (hg_cop_yt.dvd_of_dvd_mul_right (by simpa using hg_yt))

private theorem pow_sub_one_dvd {y t d : ℕ} (hd : d ∣ y - 1) (hy : 1 ≤ y) :
    d ∣ y ^ t - 1 := by
  have hz : (d : ℤ) ∣ (y : ℤ) ^ t - 1 := by
    have h1 : (d : ℤ) ∣ (y : ℤ) - 1 := by
      have := Int.natCast_dvd_natCast.mpr hd
      zify [hy] at this; exact this
    exact dvd_trans h1 (by simpa [one_pow] using sub_dvd_pow_sub_pow (y : ℤ) 1 t)
  have h1le : 1 ≤ y ^ t := Nat.one_le_pow t y (by omega)
  zify [h1le]
  exact hz

private theorem eight_dvd_two_mul_pow {y t : ℕ} (h4 : 4 ∣ y) (ht : 1 ≤ t) :
    8 ∣ 2 * y ^ t := by
  obtain ⟨t', rfl⟩ : ∃ t', t = t' + 1 := ⟨t - 1, by omega⟩
  obtain ⟨q, rfl⟩ := h4
  rw [pow_succ']
  exact ⟨q * (4 * q) ^ t', by ring⟩

/-! ## 2. Theorem T1-8a: Case `-` (`y = 4 * k * (3 * k - 1)`, 50% of `3y + 1 = m^2`) -/

/-- **Theorem T1-8a**: For EVERY `k ≥ 1` and `t ≥ 1`,
    `x^2 + x + 1 ≠ repunit (4 * k * (3 * k - 1)) (2 * t)`. -/
theorem h2_3y_add_one_sq_minus_impossible {x k t : ℕ} (hk : 1 ≤ k) (ht : 1 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit (4 * k * (3 * k - 1)) (2 * t)) : False := by
  have hy_sub0 : 4 * k * (3 * k - 1) - 1 = (2 * k - 1) * (6 * k + 1) := by
    obtain ⟨j, rfl⟩ : ∃ j, k = j + 1 := ⟨k - 1, by omega⟩
    rw [show 3 * (j + 1) - 1 = 3 * j + 2 by omega, show 2 * (j + 1) - 1 = 2 * j + 1 by omega]
    have : 4 * (j + 1) * (3 * j + 2) = (2 * j + 1) * (6 * (j + 1) + 1) + 1 := by ring
    omega
  set y := 4 * k * (3 * k - 1)
  set m := 6 * k - 1
  set d1 := 2 * k - 1
  set d2 := 6 * k + 1
  have hy8 : 8 ≤ y := by
    have : 2 ≤ 3 * k - 1 := by omega
    have := Nat.mul_le_mul (show 4 ≤ 4 * k by omega) this
    omega
  have hm_sq : 3 * y + 1 = m ^ 2 := by
    dsimp [y, m]; zify [show 1 ≤ 3 * k by omega, show 1 ≤ 6 * k by omega]; ring
  have hy_sub : y - 1 = d1 * d2 := by
    exact hy_sub0
  have hm_lt : m < 2 * y ^ t := by
    have hpow : y ≤ y ^ t := Nat.le_self_pow (by omega) y
    have hy_ge : 8 * k ≤ y := by
      have := Nat.mul_le_mul_left (4 * k) (show 2 ≤ 3 * k - 1 by omega); omega
    omega
  have hpell_z := pell_real_quad_eq (by omega) hsol
  have hprod : (2 * y ^ t - m) * (2 * y ^ t + m) = (y - 1) * (2 * x + 1) ^ 2 := by
    zify [show m ≤ 2 * y ^ t by omega, show 1 ≤ y by omega]
    have hm_sq_z : 3 * (y : ℤ) + 1 = (m : ℤ) ^ 2 := by exact_mod_cast hm_sq
    linear_combination hpell_z + hm_sq_z
  have hcop := pell_split_coprime (by omega) ht ⟨3 * k - 1, by dsimp [m]; omega⟩ hm_sq hm_lt
  have hd2_dvd : d2 ∣ 2 * y ^ t + m := by
    have h1 : d2 ∣ y ^ t - 1 := pow_sub_one_dvd (hy_sub ▸ dvd_mul_left d2 d1) (by omega)
    have h2 : d2 ∣ 2 * (y ^ t - 1) := dvd_mul_of_dvd_right h1 2
    have h3 : 2 * y ^ t + m = 2 * (y ^ t - 1) + d2 := by
      have : 1 ≤ y ^ t := Nat.one_le_pow t y (by omega)
      dsimp [m, d2]; omega
    rw [h3]; exact dvd_add h2 (dvd_refl d2)
  have hd1_dvd : d1 ∣ 2 * y ^ t - m := by
    have h1 : d1 ∣ y ^ t - 1 := pow_sub_one_dvd (hy_sub ▸ dvd_mul_right d1 d2) (by omega)
    have h2 : d1 ∣ 2 * (y ^ t - 1) := dvd_mul_of_dvd_right h1 2
    have h3 : (2 * y ^ t - m) + 3 * d1 = 2 * (y ^ t - 1) := by
      have : 1 ≤ y ^ t := Nat.one_le_pow t y (by omega)
      dsimp [m, d1]; omega
    have h4 : 2 * y ^ t - m = 2 * (y ^ t - 1) - 3 * d1 := by omega
    rw [h4]; exact Nat.dvd_sub h2 (dvd_mul_left d1 3)
  obtain ⟨A, hA⟩ := hd2_dvd
  obtain ⟨B, hB⟩ := hd1_dvd
  have hAB : B * A = (2 * x + 1) ^ 2 := by
    rw [hA, hB, hy_sub] at hprod
    have hrew : (d1 * B) * (d2 * A) = (d1 * d2) * (B * A) := by ring
    rw [hrew] at hprod
    have hd_pos : 0 < d1 * d2 := Nat.mul_pos (by dsimp [d1]; omega) (by dsimp [d2]; omega)
    exact Nat.eq_of_mul_eq_mul_left hd_pos hprod
  have hcop_AB : Nat.Coprime A B :=
    (hcop.symm.coprime_dvd_left ⟨d2, by rw [hA]; ring⟩).coprime_dvd_right ⟨d1, by rw [hB]; ring⟩
  have hA_pos : 0 < A := by
    rcases Nat.eq_zero_or_pos A with rfl | h
    · simp at hA; omega
    · exact h
  obtain ⟨v, hv⟩ := coprime_mul_eq_sq_left hA_pos hcop_AB (by rw [Nat.mul_comm]; exact hAB)
  have hv_odd : Odd v := by
    by_contra hnot
    obtain ⟨j, rfl⟩ := Nat.not_odd_iff_even.mp hnot
    have h2A : 2 ∣ 2 * y ^ t + m := by
      rw [hA, hv]; exact ⟨d2 * (2 * j ^ 2), by ring⟩
    obtain ⟨q, hq⟩ := h2A
    dsimp [m] at hq; omega
  have hv8 : v ^ 2 % 8 = 1 := odd_sq_mod8 hv_odd
  have h8 : 8 ∣ 2 * y ^ t := eight_dvd_two_mul_pow ⟨k * (3 * k - 1), by dsimp [y]; ring⟩ ht
  rw [hv] at hA
  obtain ⟨q8, hq8⟩ := h8
  have hv4 : v ^ 2 = 4 * (v ^ 2 / 4) + 1 := by omega
  have hmod4 : (2 * y ^ t + m) % 4 = (d2 * v ^ 2) % 4 := by rw [hA]
  rw [hq8, hv4] at hmod4
  dsimp [m, d2] at hmod4
  rw [show (6 * k + 1) * (4 * (v ^ 2 / 4) + 1) = 4 * ((6 * k + 1) * (v ^ 2 / 4)) + (6 * k + 1) by ring] at hmod4
  omega

/-! ## 3. Theorem T1-8b: Case `+` Odd `k` (`y = 4 * k * (3 * k + 1)`, 25% of `3y + 1 = m^2`) -/

/-- Exact coprime factorization for Case `+` (`y = 4 * k * (3 * k + 1)`, `m = 6 * k + 1`). -/
theorem h2_3y_add_one_sq_plus_factor {x k t : ℕ} (hk : 1 ≤ k) (ht : 1 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit (4 * k * (3 * k + 1)) (2 * t)) :
    ∃ u v : ℕ, Odd u ∧ Odd v ∧
      2 * (4 * k * (3 * k + 1)) ^ t - (6 * k + 1) = (6 * k - 1) * u ^ 2 ∧
      2 * (4 * k * (3 * k + 1)) ^ t + (6 * k + 1) = (2 * k + 1) * v ^ 2 := by
  have hy_sub0 : 4 * k * (3 * k + 1) - 1 = (6 * k - 1) * (2 * k + 1) := by
    obtain ⟨j, rfl⟩ : ∃ j, k = j + 1 := ⟨k - 1, by omega⟩
    rw [show 6 * (j + 1) - 1 = 6 * j + 5 by omega]
    have : 4 * (j + 1) * (3 * (j + 1) + 1) = (6 * j + 5) * (2 * (j + 1) + 1) + 1 := by ring
    omega
  set y := 4 * k * (3 * k + 1)
  set m := 6 * k + 1
  set d1 := 6 * k - 1
  set d2 := 2 * k + 1
  have hy16 : 16 ≤ y := by
    have := Nat.mul_le_mul (show 4 ≤ 4 * k by omega) (show 4 ≤ 3 * k + 1 by omega)
    omega
  have hm_sq : 3 * y + 1 = m ^ 2 := by dsimp [y, m]; ring
  have hy_sub : y - 1 = d1 * d2 := by
    exact hy_sub0
  have hm_lt : m < 2 * y ^ t := by
    have hpow : y ≤ y ^ t := Nat.le_self_pow (by omega) y
    have hy_ge : 16 * k ≤ y := by
      have := Nat.mul_le_mul_left (4 * k) (show 4 ≤ 3 * k + 1 by omega); omega
    omega
  have hpell_z := pell_real_quad_eq (by omega) hsol
  have hprod : (2 * y ^ t - m) * (2 * y ^ t + m) = (y - 1) * (2 * x + 1) ^ 2 := by
    zify [show m ≤ 2 * y ^ t by omega, show 1 ≤ y by omega]
    have hm_sq_z : 3 * (y : ℤ) + 1 = (m : ℤ) ^ 2 := by exact_mod_cast hm_sq
    linear_combination hpell_z + hm_sq_z
  have hcop := pell_split_coprime (by omega) ht ⟨3 * k, by dsimp [m]; omega⟩ hm_sq hm_lt
  have hd2_dvd : d2 ∣ 2 * y ^ t + m := by
    have h1 : d2 ∣ y ^ t - 1 := pow_sub_one_dvd (hy_sub ▸ dvd_mul_left d2 d1) (by omega)
    have h2 : d2 ∣ 2 * (y ^ t - 1) := dvd_mul_of_dvd_right h1 2
    have h3 : 2 * y ^ t + m = 2 * (y ^ t - 1) + 3 * d2 := by
      have : 1 ≤ y ^ t := Nat.one_le_pow t y (by omega)
      dsimp [m, d2]; omega
    rw [h3]; exact dvd_add h2 (dvd_mul_left d2 3)
  have hd1_dvd : d1 ∣ 2 * y ^ t - m := by
    have h1 : d1 ∣ y ^ t - 1 := pow_sub_one_dvd (hy_sub ▸ dvd_mul_right d1 d2) (by omega)
    have h2 : d1 ∣ 2 * (y ^ t - 1) := dvd_mul_of_dvd_right h1 2
    have h3 : 2 * y ^ t - m = 2 * (y ^ t - 1) - d1 := by
      have : 1 ≤ y ^ t := Nat.one_le_pow t y (by omega)
      dsimp [m, d1]; omega
    rw [h3]; exact Nat.dvd_sub h2 (dvd_refl d1)
  obtain ⟨A, hA⟩ := hd2_dvd
  obtain ⟨B, hB⟩ := hd1_dvd
  have hAB : B * A = (2 * x + 1) ^ 2 := by
    rw [hA, hB, hy_sub] at hprod
    have hrew : (d1 * B) * (d2 * A) = (d1 * d2) * (B * A) := by ring
    rw [hrew] at hprod
    have hd_pos : 0 < d1 * d2 := Nat.mul_pos (by dsimp [d1]; omega) (by dsimp [d2]; omega)
    exact Nat.eq_of_mul_eq_mul_left hd_pos hprod
  have hcop_AB : Nat.Coprime A B :=
    (hcop.symm.coprime_dvd_left ⟨d2, by rw [hA]; ring⟩).coprime_dvd_right ⟨d1, by rw [hB]; ring⟩
  have hA_pos : 0 < A := by
    rcases Nat.eq_zero_or_pos A with rfl | h
    · simp at hA <;> omega
    · exact h
  have hB_pos : 0 < B := by
    rcases Nat.eq_zero_or_pos B with rfl | h
    · simp at hB <;> omega
    · exact h
  obtain ⟨v, hv⟩ := coprime_mul_eq_sq_left hA_pos hcop_AB (by rw [Nat.mul_comm]; exact hAB)
  obtain ⟨u, hu⟩ := coprime_mul_eq_sq_left hB_pos hcop_AB.symm hAB
  have hv_odd : Odd v := by
    by_contra hnot
    obtain ⟨j, rfl⟩ := Nat.not_odd_iff_even.mp hnot
    have h2A : 2 ∣ 2 * y ^ t + m := by rw [hA, hv]; exact ⟨d2 * (2 * j ^ 2), by ring⟩
    obtain ⟨q, hq⟩ := h2A; dsimp [m] at hq; omega
  have hu_odd : Odd u := by
    by_contra hnot
    obtain ⟨j, rfl⟩ := Nat.not_odd_iff_even.mp hnot
    have h2B : 2 ∣ 2 * y ^ t - m := by rw [hB, hu]; exact ⟨d1 * (2 * j ^ 2), by ring⟩
    obtain ⟨q, hq⟩ := h2B; dsimp [m] at hq; omega
  exact ⟨u, v, hu_odd, hv_odd, hu ▸ hB, hv ▸ hA⟩

/-- **Theorem T1-8b**: For EVERY odd `k ≥ 1` and `t ≥ 1`,
    `x^2 + x + 1 ≠ repunit (4 * k * (3 * k + 1)) (2 * t)`. -/
theorem h2_3y_add_one_sq_plus_odd_impossible {x k t : ℕ} (hk : 1 ≤ k) (hodd : Odd k) (ht : 1 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit (4 * k * (3 * k + 1)) (2 * t)) : False := by
  obtain ⟨_, v, _, hv_odd, _, hv_eq⟩ := h2_3y_add_one_sq_plus_factor hk ht hsol
  have hv8 : v ^ 2 % 8 = 1 := odd_sq_mod8 hv_odd
  have h8 : 8 ∣ 2 * (4 * k * (3 * k + 1)) ^ t :=
    eight_dvd_two_mul_pow ⟨k * (3 * k + 1), by ring⟩ ht
  obtain ⟨q8, hq8⟩ := h8
  obtain ⟨r, rfl⟩ := hodd
  have hv_form : v ^ 2 = 8 * (v ^ 2 / 8) + 1 := by omega
  rw [hq8, hv_form] at hv_eq
  rw [show (2 * (2 * r + 1) + 1) * (8 * (v ^ 2 / 8) + 1) = 8 * ((2 * (2 * r + 1) + 1) * (v ^ 2 / 8)) + (2 * (2 * r + 1) + 1) by ring] at hv_eq
  omega

/-! ## 4. Theorem T1-8c: Quadratic-Residue Filters on Remaining 25% (`y = 8 * r * (6 * r + 1)`) -/

/-- **Theorem T1-8c**: For EVERY `r ≥ 1` and `t ≥ 1`, any solution on `y = 8 * r * (6 * r + 1)`
    forces odd `(u, v)` satisfying the three exact quadratic-residue divisibilities:
    `(4r + 1) ∣ u^2 + 1`, `(12r - 1) ∣ v^2 - 3`, and `(6r + 1) ∣ v^2 + 3`. -/
theorem h2_3y_add_one_sq_even_qr_filters {x r t : ℕ} (hr : 1 ≤ r) (ht : 1 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit (8 * r * (6 * r + 1)) (2 * t)) :
    ∃ u v : ℕ, Odd u ∧ Odd v ∧
      ((4 * (r : ℤ) + 1) ∣ (u : ℤ) ^ 2 + 1) ∧
      ((12 * (r : ℤ) - 1) ∣ (v : ℤ) ^ 2 - 3) ∧
      ((6 * (r : ℤ) + 1) ∣ (v : ℤ) ^ 2 + 3) := by
  have hy_eq : 8 * r * (6 * r + 1) = 4 * (2 * r) * (3 * (2 * r) + 1) := by ring
  rw [hy_eq] at hsol
  obtain ⟨u, v, hu_odd, hv_odd, hu_eq, hv_eq⟩ := h2_3y_add_one_sq_plus_factor (k := 2 * r) (by omega) ht hsol
  rw [← hy_eq] at hu_eq hv_eq
  have hu_z : 2 * ((8 * r * (6 * r + 1) : ℕ) : ℤ) ^ t - (12 * (r : ℤ) + 1) =
      (12 * (r : ℤ) - 1) * (u : ℤ) ^ 2 := by
    have hm_le : 12 * r + 1 ≤ 2 * (8 * r * (6 * r + 1)) ^ t := by
      have h1 : 8 * r * (6 * r + 1) ≤ (8 * r * (6 * r + 1)) ^ t := Nat.le_self_pow (by omega) _
      have h2 : 8 * r * 7 ≤ 8 * r * (6 * r + 1) := Nat.mul_le_mul_left _ (by omega)
      omega
    have hcast : ((2 * (8 * r * (6 * r + 1)) ^ t - (6 * (2 * r) + 1) : ℕ) : ℤ) =
        (((6 * (2 * r) - 1) * u ^ 2 : ℕ) : ℤ) := by exact_mod_cast hu_eq
    zify [show 6 * (2 * r) + 1 ≤ 2 * (8 * r * (6 * r + 1)) ^ t by omega, show 1 ≤ 6 * (2 * r) by omega] at hcast
    push_cast at hcast ⊢
    linear_combination hcast
  have hv_z : 2 * ((8 * r * (6 * r + 1) : ℕ) : ℤ) ^ t + (12 * (r : ℤ) + 1) =
      (4 * (r : ℤ) + 1) * (v : ℤ) ^ 2 := by
    have hcast : ((2 * (8 * r * (6 * r + 1)) ^ t + (6 * (2 * r) + 1) : ℕ) : ℤ) =
        (((2 * (2 * r) + 1) * v ^ 2 : ℕ) : ℤ) := by exact_mod_cast hv_eq
    push_cast at hcast ⊢
    linear_combination hcast
  have hdiff : (4 * (r : ℤ) + 1) * (v : ℤ) ^ 2 - (12 * (r : ℤ) - 1) * (u : ℤ) ^ 2 =
      24 * (r : ℤ) + 2 := by
    linear_combination hu_z - hv_z
  -- 1. `(4r + 1) ∣ u^2 + 1`
  have hd1 : (4 * (r : ℤ) + 1) ∣ (u : ℤ) ^ 2 + 1 := by
    have h4 : (4 * (r : ℤ) + 1) ∣ 4 * ((u : ℤ) ^ 2 + 1) :=
      ⟨3 * (u : ℤ) ^ 2 - (v : ℤ) ^ 2 + 6, by linear_combination hdiff⟩
    have hcop4 : IsCoprime (4 * (r : ℤ) + 1) 4 := ⟨1, -(r : ℤ), by ring⟩
    exact hcop4.dvd_of_dvd_mul_left h4
  -- 2. `(12r - 1) ∣ v^2 - 3`
  have hd2 : (12 * (r : ℤ) - 1) ∣ (v : ℤ) ^ 2 - 3 := by
    have h4 : (12 * (r : ℤ) - 1) ∣ 4 * ((v : ℤ) ^ 2 - 3) :=
      ⟨3 * (u : ℤ) ^ 2 - (v : ℤ) ^ 2 + 6, by linear_combination 3 * hdiff⟩
    have hcop4 : IsCoprime (12 * (r : ℤ) - 1) 4 := ⟨-1, 3 * (r : ℤ), by ring⟩
    exact hcop4.dvd_of_dvd_mul_left h4
  -- 3. `(6r + 1) ∣ v^2 + 3`
  have hd3 : (6 * (r : ℤ) + 1) ∣ (v : ℤ) ^ 2 + 3 := by
    have hyt : (6 * (r : ℤ) + 1) ∣ ((8 * r * (6 * r + 1) : ℕ) : ℤ) ^ t := by
      obtain ⟨t', rfl⟩ : ∃ t', t = t' + 1 := ⟨t - 1, by omega⟩
      rw [pow_succ']
      exact ⟨(8 * (r : ℤ)) * ((8 * r * (6 * r + 1) : ℕ) : ℤ) ^ t', by push_cast; ring⟩
    obtain ⟨q, hq⟩ := hyt
    exact ⟨6 * q - 2 * (v : ℤ) ^ 2 + 6, by linear_combination -3 * hv_z + 6 * hq⟩
  exact ⟨u, v, hu_odd, hv_odd, hd1, hd2, hd3⟩

#print axioms h2_3y_add_one_sq_minus_impossible
#print axioms h2_3y_add_one_sq_plus_factor
#print axioms h2_3y_add_one_sq_plus_odd_impossible
#print axioms h2_3y_add_one_sq_even_qr_filters

end GoormaghtighH2ThreeYPlusOneSq
