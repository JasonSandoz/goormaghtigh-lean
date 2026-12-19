import Mathlib.Algebra.Order.GroupWithZero.Basic
import Mathlib.RingTheory.Coprime.Basic
import Mathlib.Tactic.Ring
import h2_real_quad_theory1

/-!
# Goormaghtigh H2 (`n = 2t ≥ 4`) — Universal Half-Period Norm-`±R` Descent on `4 ∣ y` (Theorems T1-15a/b/c)

Zero `sorry`, zero `nlinarith`, standard axioms only.

Breaks the linear `T < D/2` small-unit ceiling on the `4 ∣ y` (`D = y - 1 ≡ 3 (mod 4)`) slice
all the way to quadratic `T ≲ D^2` via two-state Nagell descent with a half-period convergent
`T_h^2 - D * W_h^2 = σ * R` (`R = ε₂ * r`, `ε₂ ∈ {1, 2}`, `r ∣ D` odd, `D = r * D'`, `T_h = r * t_h`):

  1. `half_period_two_state_descent`:
       Symmetric two-state Nagell descent on `E₀ = ε₂ * u^2` (State 0: `u^2 - D * v^2 = N`,
       `D' ∣ u - 2 ∨ D' ∣ u + 2`) and `E₁ = r * ut^2` (State 1: `r * ut^2 - D' * V^2 = σ * ε₂ * N`,
       `D' ∣ ut - 2 * t_h ∨ D' ∣ ut + 2 * t_h`), using a rational step ratio `p_c / q_c < √R`.
  2. `h2_half_period_general_impossible` (**Theorem T1-15c**):
       Whenever the State 0 and State 1 Nagell bounds force `u₀ < D' - 2` and `ut₀ < D' - 2 * t_h`,
       and either `ε₂ = 2` (any odd `r ∣ D`, `σ = ±1`, yielding `V^2 = 4 * W_h^2 - 6 * σ * r ≡ 2 (mod 4)`)
       or `ε₂ = 1` with `(σ * r) % 4 = 3` (yielding `V^2 = 4 * W_h^2 - 3 * σ * r ≡ 3 (mod 4)`),
       `x^2 + x + 1 ≠ repunit y (2 * t)` for ALL `t ≥ 1`.
  3. `h2_half_period_norm_pos2_impossible` (**Theorem T1-15a**, norm `+2`) and
     `h2_half_period_norm_neg2_impossible` (**Theorem T1-15b**, norm `-2`):
       Zero-exception quadratic kills (`T ≤ D^2 / 49`) for every even `y ≥ 4` with
       `T₂^2 - (y - 1) * W₂^2 = ±2`, `3 ≤ T₂`, and `7 * T₂ ≤ y - 1`, proved via strictly
       positive-coefficient polynomial margins (`positivity`, zero `nlinarith`).
  4. Explicit infinite `4 ∣ y` families (`T ≈ 9 * D` and `T ≈ 49 * D`):
       - `h2_family_9k2_plus_10k_add_4_impossible`: `y = 9 * k^2 + 10 * k + 4` (`k ≥ 8` even).
       - `h2_family_49k2_plus_20k_add_3_impossible`: `y = 49 * k^2 + 20 * k + 3` (`k ≥ 9` odd).
-/

namespace GoormaghtighH2HalfPeriod

open GoormaghtighH2RealQuad

private theorem sq_lt_of_nonneg {a b : ℤ} (ha : 0 ≤ a) (hb : 0 ≤ b) (h : a ^ 2 < b ^ 2) :
    a < b := by
  by_contra hge
  have hle : b ≤ a := by omega
  have hsq : b ^ 2 ≤ a ^ 2 := by rw [sq, sq]; exact mul_le_mul hle hle hb ha
  omega

private theorem abs_lt_of_sq_lt {a b : ℤ} (hb : 0 ≤ b) (h : a ^ 2 < b ^ 2) :
    |a| < b :=
  sq_lt_of_nonneg (abs_nonneg a) hb (by rwa [sq_abs])

private theorem two_mul_pow_sub_two_dvd_local {y t : ℕ} (hy : 2 ≤ y) :
    ((y : ℤ) - 1) ∣ 2 * (y : ℤ) ^ t - 2 := by
  have h1 : ((y : ℤ) - 1) ∣ (y : ℤ) ^ t - 1 := by
    simpa [one_pow] using sub_dvd_pow_sub_pow (y : ℤ) 1 t
  obtain ⟨q, hq⟩ := h1
  exact ⟨2 * q, by linear_combination 2 * hq⟩

/-! ## 1. Two-State Half-Period Nagell Descent (`T_h^2 - D * W_h^2 = σ * ε₂ * r`) -/

/-- Unified two-state half-period Nagell descent.
    Starting from any State 0 solution `(u, v)` of `u^2 - D * v^2 = N` with `D' ∣ u - 2 ∨ D' ∣ u + 2`,
    alternating State 0 ↔ State 1 with `(T_h, W_h)` strictly decreases the symmetric integer measure
    `E₀ = ε₂ * u^2` / `E₁ = r * ut^2` until terminating at either:
    - State 0: `0 < u₀`, `u₀^2 - D * v₀^2 = N`, `(2*p_c*q_c*T_h - p_c^2 - σ*R*q_c^2) * u₀^2 ≤ q_c^2 * (T_h^2 - σ*R) * N`,
      and `D' ∣ u₀ - 2 ∨ D' ∣ u₀ + 2`, OR
    - State 1: `0 < ut₀`, `r * ut₀^2 - D' * V₀^2 = σ * ε₂ * N`,
      `r * (2*p_c*q_c*T_h - σ*p_c^2 - R*q_c^2) * ut₀^2 ≤ q_c^2 * (T_h^2 - σ*R) * ε₂ * N`,
      and `D' ∣ ut₀ - 2 * t_h ∨ D' ∣ ut₀ + 2 * t_h`. -/
theorem half_period_two_state_descent
    {r D' t_h W_h σ ε₂ N p_c q_c : ℤ}
    (hr : 1 ≤ r) (hD' : 3 ≤ D') (hr_odd : r % 2 = 1) (hD'_odd : D' % 2 = 1)
    (hε₂ : ε₂ = 1 ∨ ε₂ = 2) (hσ : σ = 1 ∨ σ = -1)
    (ht_h : 1 ≤ t_h) (hW_h : 1 ≤ W_h)
    (hN : 1 ≤ N) (hN_mod : N = 3 * (r * D') + 4)
    (hp_c : 1 ≤ p_c) (hq_c : 1 ≤ q_c)
    (hstep : p_c ^ 2 < ε₂ * r * q_c ^ 2)
    (hTh_gt : p_c < q_c * (r * t_h))
    (hTh_pos : ε₂ * r * q_c ^ 2 < 2 * p_c * q_c * (r * t_h))
    (hhalf : r * t_h ^ 2 - D' * W_h ^ 2 = σ * ε₂)
    {u_init v_init : ℤ} (hu_init : 0 < u_init)
    (hnorm_init : u_init ^ 2 - (r * D') * v_init ^ 2 = N)
    (hcong_init : D' ∣ u_init - 2 ∨ D' ∣ u_init + 2) :
    (∃ u₀ v₀ : ℤ, 0 < u₀ ∧ u₀ ^ 2 - (r * D') * v₀ ^ 2 = N ∧
      (2 * p_c * q_c * (r * t_h) - p_c ^ 2 - σ * (ε₂ * r) * q_c ^ 2) * u₀ ^ 2 ≤
        q_c ^ 2 * ((r * t_h) ^ 2 - σ * (ε₂ * r)) * N ∧
      (D' ∣ u₀ - 2 ∨ D' ∣ u₀ + 2)) ∨
    (∃ ut₀ V₀ : ℤ, 0 < ut₀ ∧ r * ut₀ ^ 2 - D' * V₀ ^ 2 = σ * ε₂ * N ∧
      r * (2 * p_c * q_c * (r * t_h) - σ * p_c ^ 2 - (ε₂ * r) * q_c ^ 2) * ut₀ ^ 2 ≤
        q_c ^ 2 * ((r * t_h) ^ 2 - σ * (ε₂ * r)) * ε₂ * N ∧
      (D' ∣ ut₀ - 2 * t_h ∨ D' ∣ ut₀ + 2 * t_h)) := by
  set D : ℤ := r * D'
  set T_h : ℤ := r * t_h
  set R : ℤ := ε₂ * r
  have hε₂_pos : 0 < ε₂ := by rcases hε₂ with rfl | rfl <;> omega
  have hσ2 : σ ^ 2 = 1 := by rcases hσ with rfl | rfl <;> norm_num
  have hTh_norm : T_h ^ 2 - D * W_h ^ 2 = σ * R := by
    dsimp [T_h, D, R]; linear_combination r * hhalf
  have hDW2 : D * W_h ^ 2 = T_h ^ 2 - σ * R := by linarith
  have hDW2_pos : 0 < T_h ^ 2 - σ * R := by
    rw [← hDW2]; exact mul_pos (mul_pos (by omega) (by omega)) (by positivity)
  suffices hmain : ∀ E : ℕ,
      (∀ u v : ℤ, (ε₂ * u ^ 2).toNat = E → 0 < u → u ^ 2 - D * v ^ 2 = N →
        (D' ∣ u - 2 ∨ D' ∣ u + 2) →
        (∃ u₀ v₀ : ℤ, 0 < u₀ ∧ u₀ ^ 2 - D * v₀ ^ 2 = N ∧
          (2 * p_c * q_c * T_h - p_c ^ 2 - σ * R * q_c ^ 2) * u₀ ^ 2 ≤
            q_c ^ 2 * (T_h ^ 2 - σ * R) * N ∧
          (D' ∣ u₀ - 2 ∨ D' ∣ u₀ + 2)) ∨
        (∃ ut₀ V₀ : ℤ, 0 < ut₀ ∧ r * ut₀ ^ 2 - D' * V₀ ^ 2 = σ * ε₂ * N ∧
          r * (2 * p_c * q_c * T_h - σ * p_c ^ 2 - R * q_c ^ 2) * ut₀ ^ 2 ≤
            q_c ^ 2 * (T_h ^ 2 - σ * R) * ε₂ * N ∧
          (D' ∣ ut₀ - 2 * t_h ∨ D' ∣ ut₀ + 2 * t_h))) ∧
      (∀ ut V : ℤ, (r * ut ^ 2).toNat = E → 0 < ut → r * ut ^ 2 - D' * V ^ 2 = σ * ε₂ * N →
        (D' ∣ ut - 2 * t_h ∨ D' ∣ ut + 2 * t_h) →
        (∃ u₀ v₀ : ℤ, 0 < u₀ ∧ u₀ ^ 2 - D * v₀ ^ 2 = N ∧
          (2 * p_c * q_c * T_h - p_c ^ 2 - σ * R * q_c ^ 2) * u₀ ^ 2 ≤
            q_c ^ 2 * (T_h ^ 2 - σ * R) * N ∧
          (D' ∣ u₀ - 2 ∨ D' ∣ u₀ + 2)) ∨
        (∃ ut₀ V₀ : ℤ, 0 < ut₀ ∧ r * ut₀ ^ 2 - D' * V₀ ^ 2 = σ * ε₂ * N ∧
          r * (2 * p_c * q_c * T_h - σ * p_c ^ 2 - R * q_c ^ 2) * ut₀ ^ 2 ≤
            q_c ^ 2 * (T_h ^ 2 - σ * R) * ε₂ * N ∧
          (D' ∣ ut₀ - 2 * t_h ∨ D' ∣ ut₀ + 2 * t_h))) from
    (hmain (ε₂ * u_init ^ 2).toNat).1 u_init v_init rfl hu_init hnorm_init hcong_init
  intro E
  induction E using Nat.strong_induction_on with
  | h E ih =>
    constructor
    · -- State 0 → State 1
      intro u v hE hu hnorm hcong
      by_cases hterm :
          (2 * p_c * q_c * T_h - p_c ^ 2 - σ * R * q_c ^ 2) * u ^ 2 ≤
            q_c ^ 2 * (T_h ^ 2 - σ * R) * N
      · exact Or.inl ⟨u, v, hu, hnorm, hterm, hcong⟩
      · set va : ℤ := |v|
        have hva_nn : 0 ≤ va := abs_nonneg v
        have hnorm_va : u ^ 2 - D * va ^ 2 = N := by dsimp [va]; rw [sq_abs]; exact hnorm
        set ut_raw : ℤ := t_h * u - D' * W_h * va
        set V : ℤ := T_h * va - W_h * u
        have hnorm1 : r * ut_raw ^ 2 - D' * V ^ 2 = σ * ε₂ * N := by
          dsimp only [ut_raw, V]
          have h1 : r * (r * (t_h * u - D' * W_h * va) ^ 2 - D' * (T_h * va - W_h * u) ^ 2) =
              r * (σ * ε₂ * N) := by
            dsimp [T_h, D, R] at hnorm_va hTh_norm ⊢
            linear_combination (u ^ 2 - r * D' * va ^ 2) * hTh_norm + (σ * ε₂ * r) * hnorm_va
          exact mul_left_cancel₀ (by omega) h1
        have hcong1_raw : D' ∣ ut_raw - 2 * t_h ∨ D' ∣ ut_raw + 2 * t_h := by
          rcases hcong with ⟨q, hq⟩ | ⟨q, hq⟩
          · left; exact ⟨t_h * q - W_h * va, by dsimp [ut_raw]; linear_combination t_h * hq⟩
          · right; exact ⟨t_h * q - W_h * va, by dsimp [ut_raw]; linear_combination t_h * hq⟩
        have hut_ne0 : ut_raw ≠ 0 := by
          intro h0
          rw [h0, zero_pow (by omega), mul_zero, zero_sub] at hnorm1
          rcases hσ with rfl | rfl
          · have : 0 ≤ D' * V ^ 2 := mul_nonneg (by omega) (sq_nonneg V)
            have : 0 < 1 * ε₂ * N := by positivity
            linarith
          · have hdv : D' ∣ 4 * ε₂ := by
              refine ⟨V ^ 2 - 3 * r * ε₂, ?_⟩
              dsimp [D] at hN_mod
              linear_combination hnorm1 - ε₂ * hN_mod
            have hle : D' ≤ 4 * ε₂ := Int.le_of_dvd (by positivity) hdv
            rcases hε₂ with rfl | rfl
            · have h3 : D' = 3 := by omega
              rw [h3] at hdv; obtain ⟨k, hk⟩ := hdv; omega
            · have h357 : D' = 3 ∨ D' = 5 ∨ D' = 7 := by omega
              rcases h357 with h3 | h5 | h7
              · rw [h3] at hdv; obtain ⟨k, hk⟩ := hdv; omega
              · rw [h5] at hdv; obtain ⟨k, hk⟩ := hdv; omega
              · rw [h7] at hdv; obtain ⟨k, hk⟩ := hdv; omega
        set ut : ℤ := |ut_raw|
        have hut_pos : 0 < ut := abs_pos.mpr hut_ne0
        have hnorm1' : r * ut ^ 2 - D' * V ^ 2 = σ * ε₂ * N := by
          dsimp [ut]; rw [sq_abs]; exact hnorm1
        have hcong1 : D' ∣ ut - 2 * t_h ∨ D' ∣ ut + 2 * t_h := by
          rcases abs_choice ut_raw with hpos | hneg
          · rw [show ut = ut_raw from hpos]; exact hcong1_raw
          · rw [show ut = -ut_raw from hneg]
            rcases hcong1_raw with ⟨q, hq⟩ | ⟨q, hq⟩
            · right; exact ⟨-q, by linarith⟩
            · left; exact ⟨-q, by linarith⟩
        -- Strict decrease: `r * ut^2 < ε₂ * u^2` via `|q_c * r * ut_raw| < p_c * u`
        have hleft : (q_c * T_h - p_c) * u < q_c * D * W_h * va := by
          have hL_nn : 0 ≤ (q_c * T_h - p_c) * u := mul_nonneg (by omega) hu.le
          have hR_nn : 0 ≤ q_c * D * W_h * va :=
            mul_nonneg (mul_nonneg (mul_nonneg (by omega) (mul_nonneg (by omega) (by omega))) (by omega)) hva_nn
          have hsq : ((q_c * T_h - p_c) * u) ^ 2 < (q_c * D * W_h * va) ^ 2 := by
            have hid : (q_c * D * W_h * va) ^ 2 - ((q_c * T_h - p_c) * u) ^ 2 =
                (2 * p_c * q_c * T_h - p_c ^ 2 - σ * R * q_c ^ 2) * u ^ 2 -
                  q_c ^ 2 * (T_h ^ 2 - σ * R) * N := by
              linear_combination -q_c ^ 2 * (T_h ^ 2 - σ * R) * hnorm_va - q_c ^ 2 * D * va ^ 2 * hTh_norm
            linarith
          exact sq_lt_of_nonneg hL_nn hR_nn hsq
        have hright : q_c * D * W_h * va < (q_c * T_h + p_c) * u := by
          have hL_nn : 0 ≤ q_c * D * W_h * va :=
            mul_nonneg (mul_nonneg (mul_nonneg (by omega) (mul_nonneg (by omega) (by omega))) (by omega)) hva_nn
          have hR_nn : 0 ≤ (q_c * T_h + p_c) * u := mul_nonneg (by omega) hu.le
          have hsq : (q_c * D * W_h * va) ^ 2 < ((q_c * T_h + p_c) * u) ^ 2 := by
            have hid : ((q_c * T_h + p_c) * u) ^ 2 - (q_c * D * W_h * va) ^ 2 =
                (2 * p_c * q_c * T_h + p_c ^ 2 + σ * R * q_c ^ 2) * u ^ 2 +
                  q_c ^ 2 * (T_h ^ 2 - σ * R) * N := by
              linear_combination q_c ^ 2 * (T_h ^ 2 - σ * R) * hnorm_va + q_c ^ 2 * D * va ^ 2 * hTh_norm
            have hc_pos : 0 < 2 * p_c * q_c * T_h + p_c ^ 2 + σ * R * q_c ^ 2 := by
              rcases hσ with rfl | rfl
              · have : 0 < R * q_c ^ 2 := by positivity
                have : 0 < p_c ^ 2 := by positivity
                linarith
              · have : 0 < p_c ^ 2 := by positivity
                linarith
            have h1 : 0 < (2 * p_c * q_c * T_h + p_c ^ 2 + σ * R * q_c ^ 2) * u ^ 2 :=
              mul_pos hc_pos (by positivity)
            have h2 : 0 < q_c ^ 2 * (T_h ^ 2 - σ * R) * N := by positivity
            linarith
          exact sq_lt_of_nonneg hL_nn hR_nn hsq
        have hdec : r * ut ^ 2 < ε₂ * u ^ 2 := by
          have hr_ut : q_c * (r * ut_raw) = q_c * T_h * u - q_c * D * W_h * va := by
            dsimp [ut_raw, T_h, D]; ring
          have habs : |q_c * (r * ut_raw)| < p_c * u := abs_lt.mpr ⟨by linarith, by linarith⟩
          have hsq1 : (q_c * (r * ut_raw)) ^ 2 < (p_c * u) ^ 2 := by
            have h1 := mul_lt_mul'' habs habs (abs_nonneg _) (abs_nonneg _)
            rw [← sq, sq_abs, ← sq] at h1; exact h1
          have hsq2 : (p_c * u) ^ 2 < R * q_c ^ 2 * u ^ 2 := by
            have : (p_c * u) ^ 2 = p_c ^ 2 * u ^ 2 := by ring
            rw [this]
            exact mul_lt_mul_of_pos_right hstep (by positivity)
          have hsq3 : (r * q_c ^ 2) * (r * ut ^ 2) < (r * q_c ^ 2) * (ε₂ * u ^ 2) := by
            have hL : (r * q_c ^ 2) * (r * ut ^ 2) = (q_c * (r * ut_raw)) ^ 2 := by
              dsimp [ut]; rw [sq_abs]; ring
            have hR : (r * q_c ^ 2) * (ε₂ * u ^ 2) = R * q_c ^ 2 * u ^ 2 := by
              dsimp [R]; ring
            linarith
          exact lt_of_mul_lt_mul_left hsq3 (by positivity)
        have hE_lt : (r * ut ^ 2).toNat < E := by
          have hnn1 : 0 ≤ r * ut ^ 2 := by positivity
          have hnn2 : 0 ≤ ε₂ * u ^ 2 := by positivity
          omega
        exact (ih (r * ut ^ 2).toNat hE_lt).2 ut V rfl hut_pos hnorm1' hcong1
    · -- State 1 → State 0
      intro ut V hE hut hnorm1 hcong1
      by_cases hterm :
          r * (2 * p_c * q_c * T_h - σ * p_c ^ 2 - R * q_c ^ 2) * ut ^ 2 ≤
            q_c ^ 2 * (T_h ^ 2 - σ * R) * ε₂ * N
      · exact Or.inr ⟨ut, V, hut, hnorm1, hterm, hcong1⟩
      · set Va : ℤ := |V|
        have hVa_nn : 0 ≤ Va := abs_nonneg V
        have hnorm1_Va : r * ut ^ 2 - D' * Va ^ 2 = σ * ε₂ * N := by
          dsimp [Va]; rw [sq_abs]; exact hnorm1
        -- Exact divisibility by `ε₂` in `ℤ`
        have hdiv_u : ε₂ ∣ T_h * ut - D' * W_h * Va := by
          rcases hε₂ with rfl | rfl
          · exact one_dvd _
          · have hth_Wh : (t_h - W_h) % 2 = 0 := by
              have h1 : t_h ^ 2 % 2 = t_h % 2 := by
                rcases Int.emod_two_eq_zero_or_one t_h with h | h
                · have : t_h = 2 * (t_h / 2) := by omega
                  rw [this]; ring_nf; omega
                · have : t_h = 2 * (t_h / 2) + 1 := by omega
                  rw [this]; ring_nf; omega
              have h2 : W_h ^ 2 % 2 = W_h % 2 := by
                rcases Int.emod_two_eq_zero_or_one W_h with h | h
                · have : W_h = 2 * (W_h / 2) := by omega
                  rw [this]; ring_nf; omega
                · have : W_h = 2 * (W_h / 2) + 1 := by omega
                  rw [this]; ring_nf; omega
              have hr1 : r = 2 * (r / 2) + 1 := by omega
              have hD1 : D' = 2 * (D' / 2) + 1 := by omega
              rw [hr1, hD1] at hhalf
              have hmod : (t_h ^ 2 - W_h ^ 2) % 2 = 0 := by
                have : (2 * (r / 2) + 1) * t_h ^ 2 - (2 * (D' / 2) + 1) * W_h ^ 2 =
                    2 * ((r / 2) * t_h ^ 2 - (D' / 2) * W_h ^ 2) + (t_h ^ 2 - W_h ^ 2) := by ring
                rw [this] at hhalf; rcases hσ with rfl | rfl <;> omega
              omega
            have hut_Va : (ut - Va) % 2 = 0 := by
              have h1 : ut ^ 2 % 2 = ut % 2 := by
                rcases Int.emod_two_eq_zero_or_one ut with h | h
                · have : ut = 2 * (ut / 2) := by omega
                  rw [this]; ring_nf; omega
                · have : ut = 2 * (ut / 2) + 1 := by omega
                  rw [this]; ring_nf; omega
              have h2 : Va ^ 2 % 2 = Va % 2 := by
                rcases Int.emod_two_eq_zero_or_one Va with h | h
                · have : Va = 2 * (Va / 2) := by omega
                  rw [this]; ring_nf; omega
                · have : Va = 2 * (Va / 2) + 1 := by omega
                  rw [this]; ring_nf; omega
              have hr1 : r = 2 * (r / 2) + 1 := by omega
              have hD1 : D' = 2 * (D' / 2) + 1 := by omega
              rw [hr1, hD1] at hnorm1_Va
              have hmod : (ut ^ 2 - Va ^ 2) % 2 = 0 := by
                have : (2 * (r / 2) + 1) * ut ^ 2 - (2 * (D' / 2) + 1) * Va ^ 2 =
                    2 * ((r / 2) * ut ^ 2 - (D' / 2) * Va ^ 2) + (ut ^ 2 - Va ^ 2) := by ring
                rw [this] at hnorm1_Va; rcases hσ with rfl | rfl <;> omega
              omega
            have hr1 : r = 2 * (r / 2) + 1 := by omega
            have hD1 : D' = 2 * (D' / 2) + 1 := by omega
            have htw : t_h = W_h + 2 * ((t_h - W_h) / 2) := by omega
            have huv : ut = Va + 2 * ((ut - Va) / 2) := by omega
            refine ⟨(r / 2) * t_h * ut - (D' / 2) * W_h * Va +
                ((t_h - W_h) / 2) * ut + W_h * ((ut - Va) / 2), ?_⟩
            dsimp [T_h]
            linear_combination t_h * ut * hr1 - W_h * Va * hD1 + ut * htw + W_h * huv
        have hdiv_v : ε₂ ∣ t_h * Va - W_h * ut := by
          rcases hε₂ with rfl | rfl
          · exact one_dvd _
          · have hth_Wh : (t_h - W_h) % 2 = 0 := by
              have h1 : t_h ^ 2 % 2 = t_h % 2 := by
                rcases Int.emod_two_eq_zero_or_one t_h with h | h
                · have : t_h = 2 * (t_h / 2) := by omega
                  rw [this]; ring_nf; omega
                · have : t_h = 2 * (t_h / 2) + 1 := by omega
                  rw [this]; ring_nf; omega
              have h2 : W_h ^ 2 % 2 = W_h % 2 := by
                rcases Int.emod_two_eq_zero_or_one W_h with h | h
                · have : W_h = 2 * (W_h / 2) := by omega
                  rw [this]; ring_nf; omega
                · have : W_h = 2 * (W_h / 2) + 1 := by omega
                  rw [this]; ring_nf; omega
              have hr1 : r = 2 * (r / 2) + 1 := by omega
              have hD1 : D' = 2 * (D' / 2) + 1 := by omega
              rw [hr1, hD1] at hhalf
              have hmod : (t_h ^ 2 - W_h ^ 2) % 2 = 0 := by
                have : (2 * (r / 2) + 1) * t_h ^ 2 - (2 * (D' / 2) + 1) * W_h ^ 2 =
                    2 * ((r / 2) * t_h ^ 2 - (D' / 2) * W_h ^ 2) + (t_h ^ 2 - W_h ^ 2) := by ring
                rw [this] at hhalf; rcases hσ with rfl | rfl <;> omega
              omega
            have hut_Va : (ut - Va) % 2 = 0 := by
              have h1 : ut ^ 2 % 2 = ut % 2 := by
                rcases Int.emod_two_eq_zero_or_one ut with h | h
                · have : ut = 2 * (ut / 2) := by omega
                  rw [this]; ring_nf; omega
                · have : ut = 2 * (ut / 2) + 1 := by omega
                  rw [this]; ring_nf; omega
              have h2 : Va ^ 2 % 2 = Va % 2 := by
                rcases Int.emod_two_eq_zero_or_one Va with h | h
                · have : Va = 2 * (Va / 2) := by omega
                  rw [this]; ring_nf; omega
                · have : Va = 2 * (Va / 2) + 1 := by omega
                  rw [this]; ring_nf; omega
              have hr1 : r = 2 * (r / 2) + 1 := by omega
              have hD1 : D' = 2 * (D' / 2) + 1 := by omega
              rw [hr1, hD1] at hnorm1_Va
              have hmod : (ut ^ 2 - Va ^ 2) % 2 = 0 := by
                have : (2 * (r / 2) + 1) * ut ^ 2 - (2 * (D' / 2) + 1) * Va ^ 2 =
                    2 * ((r / 2) * ut ^ 2 - (D' / 2) * Va ^ 2) + (ut ^ 2 - Va ^ 2) := by ring
                rw [this] at hnorm1_Va; rcases hσ with rfl | rfl <;> omega
              omega
            have htw : t_h = W_h + 2 * ((t_h - W_h) / 2) := by omega
            have huv : ut = Va + 2 * ((ut - Va) / 2) := by omega
            refine ⟨((t_h - W_h) / 2) * Va - W_h * ((ut - Va) / 2), ?_⟩
            linear_combination Va * htw - W_h * huv
        obtain ⟨u'_raw, hu'_raw⟩ := hdiv_u
        obtain ⟨v', hv'⟩ := hdiv_v
        have hnorm0 : u'_raw ^ 2 - D * v' ^ 2 = N := by
          have h1 : ε₂ ^ 2 * (u'_raw ^ 2 - D * v' ^ 2) = ε₂ ^ 2 * N := by
            have h2 : (ε₂ * u'_raw) ^ 2 - D * (ε₂ * v') ^ 2 =
                (r * t_h ^ 2 - D' * W_h ^ 2) * (r * ut ^ 2 - D' * Va ^ 2) := by
              rw [← hu'_raw, ← hv']; dsimp [T_h, D]; ring
            rw [hhalf, hnorm1_Va] at h2
            linear_combination h2 + ε₂ ^ 2 * N * hσ2
          exact mul_left_cancel₀ (by positivity) h1
        have hu'_ne0 : u'_raw ≠ 0 := by
          intro h0; rw [h0, zero_pow (by omega), zero_sub] at hnorm0
          have : 0 ≤ D * v' ^ 2 := mul_nonneg (mul_nonneg (by omega) (by omega)) (sq_nonneg v')
          linarith
        have hcong0_raw : D' ∣ u'_raw - 2 ∨ D' ∣ u'_raw + 2 := by
          have hcop : IsCoprime D' ε₂ := by
            rcases hε₂ with rfl | rfl
            · exact isCoprime_one_right
            · exact ⟨1, -(D' / 2), by omega⟩
          rcases hcong1 with ⟨q, hq⟩ | ⟨q, hq⟩
          · have hd : D' ∣ ε₂ * (u'_raw - 2 * σ) := by
              refine ⟨T_h * q + 2 * W_h ^ 2 - W_h * Va, ?_⟩
              dsimp [T_h]
              linear_combination -hu'_raw + (r * t_h) * hq + 2 * hhalf
            have hd' := hcop.dvd_of_dvd_mul_left hd
            rcases hσ with rfl | rfl
            · left; simpa using hd'
            · right; simpa [sub_neg_eq_add] using hd'
          · have hd : D' ∣ ε₂ * (u'_raw + 2 * σ) := by
              refine ⟨T_h * q - 2 * W_h ^ 2 - W_h * Va, ?_⟩
              dsimp [T_h]
              linear_combination -hu'_raw + (r * t_h) * hq - 2 * hhalf
            have hd' := hcop.dvd_of_dvd_mul_left hd
            rcases hσ with rfl | rfl
            · right; simpa using hd'
            · left; simpa [← sub_eq_add_neg] using hd'
        set u' : ℤ := |u'_raw|
        have hu'_pos : 0 < u' := abs_pos.mpr hu'_ne0
        have hnorm0' : u' ^ 2 - D * v' ^ 2 = N := by dsimp [u']; rw [sq_abs]; exact hnorm0
        have hcong0 : D' ∣ u' - 2 ∨ D' ∣ u' + 2 := by
          rcases abs_choice u'_raw with hpos | hneg
          · rw [show u' = u'_raw from hpos]; exact hcong0_raw
          · rw [show u' = -u'_raw from hneg]
            rcases hcong0_raw with ⟨q, hq⟩ | ⟨q, hq⟩
            · right; exact ⟨-q, by linarith⟩
            · left; exact ⟨-q, by linarith⟩
        -- Strict decrease: `ε₂ * u'^2 < r * ut^2` via `|q_c * ε₂ * u'_raw| < p_c * ut`
        have hleft : (q_c * T_h - p_c) * ut < q_c * D' * W_h * Va := by
          have hL_nn : 0 ≤ (q_c * T_h - p_c) * ut := mul_nonneg (by omega) hut.le
          have hR_nn : 0 ≤ q_c * D' * W_h * Va :=
            mul_nonneg (mul_nonneg (mul_nonneg (by omega) (by omega)) (by omega)) hVa_nn
          have hsq : ((q_c * T_h - p_c) * ut) ^ 2 < (q_c * D' * W_h * Va) ^ 2 := by
            have hid : r * ((q_c * D' * W_h * Va) ^ 2 - ((q_c * T_h - p_c) * ut) ^ 2) =
                r * (2 * p_c * q_c * T_h - p_c ^ 2 - σ * R * q_c ^ 2) * ut ^ 2 -
                  σ * q_c ^ 2 * (T_h ^ 2 - σ * R) * ε₂ * N := by
              dsimp [T_h, R] at hhalf hnorm1_Va ⊢
              linear_combination -q_c ^ 2 * (r ^ 2 * t_h ^ 2 - σ * (ε₂ * r)) * hnorm1_Va -
                q_c ^ 2 * D' * Va ^ 2 * r * hhalf
            have hpos : 0 < r * ((q_c * D' * W_h * Va) ^ 2 - ((q_c * T_h - p_c) * ut) ^ 2) := by
              rcases hσ with rfl | rfl
              · rw [hid]; linarith
              · rw [hid]
                have hc : 0 < 2 * p_c * q_c * T_h - p_c ^ 2 - (-1) * R * q_c ^ 2 := by
                  have : p_c ^ 2 < R * q_c ^ 2 := hstep
                  have : 0 < 2 * p_c * q_c * T_h := by positivity
                  linarith
                have h1 : 0 < r * (2 * p_c * q_c * T_h - p_c ^ 2 - (-1) * R * q_c ^ 2) * ut ^ 2 := by
                  positivity
                have h2 : 0 < q_c ^ 2 * (T_h ^ 2 - (-1) * R) * ε₂ * N := by positivity
                linarith
            have := lt_of_mul_lt_mul_left (show r * 0 < r * ((q_c * D' * W_h * Va) ^ 2 - ((q_c * T_h - p_c) * ut) ^ 2) by linarith) (by omega)
            linarith
          exact sq_lt_of_nonneg hL_nn hR_nn hsq
        have hright : q_c * D' * W_h * Va < (q_c * T_h + p_c) * ut := by
          have hL_nn : 0 ≤ q_c * D' * W_h * Va :=
            mul_nonneg (mul_nonneg (mul_nonneg (by omega) (by omega)) (by omega)) hVa_nn
          have hR_nn : 0 ≤ (q_c * T_h + p_c) * ut := mul_nonneg (by omega) hut.le
          have hsq : (q_c * D' * W_h * Va) ^ 2 < ((q_c * T_h + p_c) * ut) ^ 2 := by
            have hid : r * (((q_c * T_h + p_c) * ut) ^ 2 - (q_c * D' * W_h * Va) ^ 2) =
                r * (2 * p_c * q_c * T_h + p_c ^ 2 + σ * R * q_c ^ 2) * ut ^ 2 +
                  σ * q_c ^ 2 * (T_h ^ 2 - σ * R) * ε₂ * N := by
              dsimp [T_h, R] at hhalf hnorm1_Va ⊢
              linear_combination q_c ^ 2 * (r ^ 2 * t_h ^ 2 - σ * (ε₂ * r)) * hnorm1_Va +
                q_c ^ 2 * D' * Va ^ 2 * r * hhalf
            have hpos : 0 < r * (((q_c * T_h + p_c) * ut) ^ 2 - (q_c * D' * W_h * Va) ^ 2) := by
              rcases hσ with rfl | rfl
              · rw [hid]
                have hc : 0 < 2 * p_c * q_c * T_h + p_c ^ 2 + 1 * R * q_c ^ 2 := by positivity
                have h1 : 0 < r * (2 * p_c * q_c * T_h + p_c ^ 2 + 1 * R * q_c ^ 2) * ut ^ 2 := by positivity
                have h2 : 0 < q_c ^ 2 * (T_h ^ 2 - 1 * R) * ε₂ * N := by positivity
                linarith
              · rw [hid]; linarith
            have := lt_of_mul_lt_mul_left (show r * 0 < r * (((q_c * T_h + p_c) * ut) ^ 2 - (q_c * D' * W_h * Va) ^ 2) by linarith) (by omega)
            linarith
          exact sq_lt_of_nonneg hL_nn hR_nn hsq
        have hdec : ε₂ * u' ^ 2 < r * ut ^ 2 := by
          have hε_u : q_c * (ε₂ * u'_raw) = q_c * T_h * ut - q_c * D' * W_h * Va := by
            rw [← hu'_raw]; ring
          have habs : |q_c * (ε₂ * u'_raw)| < p_c * ut := abs_lt.mpr ⟨by linarith, by linarith⟩
          have hsq1 : (q_c * (ε₂ * u'_raw)) ^ 2 < (p_c * ut) ^ 2 := by
            have h1 := mul_lt_mul'' habs habs (abs_nonneg _) (abs_nonneg _)
            rw [← sq, sq_abs, ← sq] at h1; exact h1
          have hsq2 : (p_c * ut) ^ 2 < R * q_c ^ 2 * ut ^ 2 := by
            have : (p_c * ut) ^ 2 = p_c ^ 2 * ut ^ 2 := by ring
            rw [this]
            exact mul_lt_mul_of_pos_right hstep (by positivity)
          have hsq3 : (ε₂ * q_c ^ 2) * (ε₂ * u' ^ 2) < (ε₂ * q_c ^ 2) * (r * ut ^ 2) := by
            have hL : (ε₂ * q_c ^ 2) * (ε₂ * u' ^ 2) = (q_c * (ε₂ * u'_raw)) ^ 2 := by
              dsimp [u']; rw [sq_abs]; ring
            have hR : (ε₂ * q_c ^ 2) * (r * ut ^ 2) = R * q_c ^ 2 * ut ^ 2 := by
              dsimp [R]; ring
            linarith
          exact lt_of_mul_lt_mul_left hsq3 (by positivity)
        have hE_lt : (ε₂ * u' ^ 2).toNat < E := by
          have hnn1 : 0 ≤ ε₂ * u' ^ 2 := by positivity
          have hnn2 : 0 ≤ r * ut ^ 2 := by positivity
          omega
        exact (ih (ε₂ * u' ^ 2).toNat hE_lt).1 u' v' rfl hu'_pos hnorm0' hcong0

/-! ## 2. Theorem T1-15c: General Half-Period Norm-`±R` Annihilation -/

/-- **Theorem T1-15c (General Half-Period Norm-`±R` Annihilation)**:
    For EVERY even `y ≥ 4` and `t ≥ 1`, if `D = y - 1 = r * D'` (`r, D'` odd, `D' ≥ 3`) admits a
    half-period convergent `T_h = r * t_h`, `r * t_h^2 - D' * W_h^2 = σ * ε₂` (`ε₂ ∈ {1, 2}`,
    `σ ∈ {+1, -1}`), with either `ε₂ = 2` (any odd `r`, both `σ = ±1`) OR `(ε₂ = 1 ∧ (σ * r) % 4 = 3)`,
    and a rational step `p_c / q_c < √(ε₂ * r)` whose State 0 and State 1 Nagell bounds fall
    strictly below `D' - 2` and `D' - 2 * t_h`, then `x^2 + x + 1 ≠ repunit y (2 * t)`. -/
theorem h2_half_period_general_impossible {x y t : ℕ} {r D' t_h W_h σ ε₂ p_c q_c : ℤ}
    (hy : 4 ≤ y) (ht : 1 ≤ t)
    (hr : 1 ≤ r) (hD' : 3 ≤ D') (hr_odd : r % 2 = 1) (hD'_odd : D' % 2 = 1)
    (hD_eq : (y : ℤ) - 1 = r * D')
    (hε₂ : ε₂ = 1 ∨ ε₂ = 2) (hσ : σ = 1 ∨ σ = -1)
    (hmod4 : ε₂ = 2 ∨ (ε₂ = 1 ∧ (σ * r) % 4 = 3))
    (ht_h : 1 ≤ t_h) (hW_h : 1 ≤ W_h) (h2th_lt : 2 * t_h < D')
    (hp_c : 1 ≤ p_c) (hq_c : 1 ≤ q_c)
    (hstep : p_c ^ 2 < ε₂ * r * q_c ^ 2)
    (hTh_gt : p_c < q_c * (r * t_h))
    (hTh_pos : ε₂ * r * q_c ^ 2 < 2 * p_c * q_c * (r * t_h))
    (hhalf : r * t_h ^ 2 - D' * W_h ^ 2 = σ * ε₂)
    (hB0 : q_c ^ 2 * ((r * t_h) ^ 2 - σ * (ε₂ * r)) * (3 * (r * D') + 4) <
      (2 * p_c * q_c * (r * t_h) - p_c ^ 2 - σ * (ε₂ * r) * q_c ^ 2) * (D' - 2) ^ 2)
    (hB1 : q_c ^ 2 * ((r * t_h) ^ 2 - σ * (ε₂ * r)) * ε₂ * (3 * (r * D') + 4) <
      r * (2 * p_c * q_c * (r * t_h) - σ * p_c ^ 2 - (ε₂ * r) * q_c ^ 2) * (D' - 2 * t_h) ^ 2)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : False := by
  set N : ℤ := 3 * (r * D') + 4
  have hN_eq : 3 * (y : ℤ) + 1 = N := by dsimp [N]; linarith
  have hpell := pell_real_quad_eq (by omega) hsol
  rw [hD_eq, hN_eq] at hpell
  have hcong_D : (r * D') ∣ 2 * (y : ℤ) ^ t - 2 := by
    rw [← hD_eq]; exact two_mul_pow_sub_two_dvd_local (by omega)
  have hcong_D' : D' ∣ 2 * (y : ℤ) ^ t - 2 := dvd_trans (dvd_mul_left D' r) hcong_D
  have hN1 : 1 ≤ N := by
    dsimp [N]
    have : 1 * 3 ≤ r * D' := mul_le_mul hr hD' (by omega) (by omega)
    omega
  have hdesc := half_period_two_state_descent hr hD' hr_odd hD'_odd hε₂ hσ ht_h hW_h
    hN1 rfl hp_c hq_c hstep hTh_gt hTh_pos hhalf (by positivity) hpell (Or.inl hcong_D')
  rcases hdesc with ⟨u₀, v₀, hu₀_pos, hnorm₀, hnag₀, hcong₀⟩ | ⟨ut₀, V₀, hut₀_pos, hnorm₁, hnag₁, hcong₁⟩
  · -- State 0: `u₀ < D' - 2` forces `u₀ = 2` → `D * v₀^2 = -3 * D < 0`
    have hc0_pos : 0 < 2 * p_c * q_c * (r * t_h) - p_c ^ 2 - σ * (ε₂ * r) * q_c ^ 2 := by
      have hR : 0 < q_c ^ 2 * ((r * t_h) ^ 2 - σ * (ε₂ * r)) * N := by
        have hDW : (r * t_h) ^ 2 - σ * (ε₂ * r) = r * D' * W_h ^ 2 := by linear_combination r * hhalf
        rw [hDW]; positivity
      have hlt : 0 < (2 * p_c * q_c * (r * t_h) - p_c ^ 2 - σ * (ε₂ * r) * q_c ^ 2) * (D' - 2) ^ 2 :=
        lt_trans hR hB0
      by_contra hle
      have := mul_nonpos_of_nonpos_of_nonneg (show 2 * p_c * q_c * (r * t_h) - p_c ^ 2 - σ * (ε₂ * r) * q_c ^ 2 ≤ 0 by linarith) (sq_nonneg (D' - 2))
      linarith
    have hu₀_lt : u₀ < D' - 2 := by
      have hsq : u₀ ^ 2 < (D' - 2) ^ 2 := by
        have := lt_of_le_of_lt hnag₀ hB0
        exact lt_of_mul_lt_mul_left this hc0_pos.le
      exact sq_lt_of_nonneg hu₀_pos.le (by omega) hsq
    rcases hcong₀ with ⟨q, hq⟩ | ⟨q, hq⟩
    · have hq0 : q = 0 := by
        by_cases h1 : 1 ≤ q
        · have := mul_le_mul_of_nonneg_left h1 (by omega : 0 ≤ D'); omega
        · by_cases h2 : q ≤ -1
          · have := mul_le_mul_of_nonneg_left h2 (by omega : 0 ≤ D'); omega
          · omega
      have hu2 : u₀ = 2 := by rw [hq0] at hq; omega
      rw [hu2] at hnorm₀
      have hv_nn : 0 ≤ (r * D') * v₀ ^ 2 := mul_nonneg (mul_nonneg (by omega) (by omega)) (sq_nonneg v₀)
      have hD_pos : 0 < r * D' := mul_pos (by omega) (by omega)
      dsimp [N] at hnorm₀; linarith
    · have hq1 : q ≤ 0 := by
        by_contra hgt
        have := mul_le_mul_of_nonneg_left (by omega : 1 ≤ q) (by omega : 0 ≤ D')
        omega
      have := mul_le_mul_of_nonneg_left hq1 (by omega : 0 ≤ D')
      omega
  · -- State 1: `ut₀ < D' - 2 * t_h` forces `ut₀ = 2 * t_h` → Master Identity `V₀^2 = 4 * W_h^2 - 3 * σ * ε₂ * r`
    have hc1_pos : 0 < r * (2 * p_c * q_c * (r * t_h) - σ * p_c ^ 2 - (ε₂ * r) * q_c ^ 2) := by
      have hR : 0 < q_c ^ 2 * ((r * t_h) ^ 2 - σ * (ε₂ * r)) * ε₂ * N := by
        have hDW : (r * t_h) ^ 2 - σ * (ε₂ * r) = r * D' * W_h ^ 2 := by linear_combination r * hhalf
        have hε_pos : 0 < ε₂ := by rcases hε₂ with rfl | rfl <;> omega
        rw [hDW]; positivity
      have hlt : 0 < r * (2 * p_c * q_c * (r * t_h) - σ * p_c ^ 2 - (ε₂ * r) * q_c ^ 2) * (D' - 2 * t_h) ^ 2 :=
        lt_trans hR hB1
      by_contra hle
      have := mul_nonpos_of_nonpos_of_nonneg (show r * (2 * p_c * q_c * (r * t_h) - σ * p_c ^ 2 - (ε₂ * r) * q_c ^ 2) ≤ 0 by linarith) (sq_nonneg (D' - 2 * t_h))
      linarith
    have hut₀_lt : ut₀ < D' - 2 * t_h := by
      have hsq : ut₀ ^ 2 < (D' - 2 * t_h) ^ 2 := by
        have := lt_of_le_of_lt hnag₁ hB1
        exact lt_of_mul_lt_mul_left this hc1_pos.le
      exact sq_lt_of_nonneg hut₀_pos.le (by omega) hsq
    rcases hcong₁ with ⟨q, hq⟩ | ⟨q, hq⟩
    · have hq0 : q = 0 := by
        by_cases h1 : 1 ≤ q
        · have := mul_le_mul_of_nonneg_left h1 (by omega : 0 ≤ D'); omega
        · by_cases h2 : q ≤ -1
          · have := mul_le_mul_of_nonneg_left h2 (by omega : 0 ≤ D'); omega
          · omega
      have hut_eq : ut₀ = 2 * t_h := by rw [hq0] at hq; omega
      rw [hut_eq] at hnorm₁
      -- Universal Half-Period Master Identity: `D' * V₀^2 = D' * (4 * W_h^2 - 3 * σ * ε₂ * r)`
      have hV_mul : D' * V₀ ^ 2 = D' * (4 * W_h ^ 2 - 3 * σ * ε₂ * r) := by
        dsimp [N] at hnorm₁
        linear_combination -hnorm₁ + 4 * hhalf
      have hV_sq : V₀ ^ 2 = 4 * W_h ^ 2 - 3 * σ * ε₂ * r := mul_left_cancel₀ (by omega) hV_mul
      -- Mod 4 contradiction: `V₀^2 % 4 ∈ {0, 1}` vs `2` (`ε₂ = 2`) or `3` (`ε₂ = 1, σ*r ≡ 3 mod 4`)
      have hsq4 : V₀ ^ 2 % 4 = 0 ∨ V₀ ^ 2 % 4 = 1 := by
        rcases Int.emod_two_eq_zero_or_one V₀ with h0 | h1
        · left
          have hv : V₀ = 2 * (V₀ / 2) := by omega
          have : V₀ ^ 2 = 4 * ((V₀ / 2) ^ 2) := by linear_combination (V₀ + 2 * (V₀ / 2)) * hv
          omega
        · right
          have hv : V₀ = 2 * (V₀ / 2) + 1 := by omega
          have : V₀ ^ 2 = 4 * ((V₀ / 2) ^ 2 + (V₀ / 2)) + 1 := by linear_combination (V₀ + 2 * (V₀ / 2) + 1) * hv
          omega
      rcases hmod4 with rfl | ⟨rfl, hsr3⟩
      · have : 4 * W_h ^ 2 - 3 * σ * 2 * r = 4 * (W_h ^ 2) - 6 * (σ * r) := by ring
        rw [this] at hV_sq
        rcases hσ with rfl | rfl <;> omega
      · have : 4 * W_h ^ 2 - 3 * σ * 1 * r = 4 * (W_h ^ 2) - 3 * (σ * r) := by ring
        rw [this] at hV_sq
        omega
    · have hq0 : q ≤ 0 := by
        by_contra hgt
        have := mul_le_mul_of_nonneg_left (by omega : 1 ≤ q) (by omega : 0 ≤ D')
        omega
      have := mul_le_mul_of_nonneg_left hq0 (by omega : 0 ≤ D')
      omega

/-! ## 3. Theorems T1-15a & T1-15b: Zero-Exception Quadratic Norm-`±2` Kills (`7 * T₂ ≤ y - 1`) -/

/-- **Theorem T1-15a (Norm `+2` Half-Period Kill — Zero Exceptions)**:
    For EVERY even `y ≥ 4` and `t ≥ 1`, if `T₂^2 - (y - 1) * W₂^2 = 2` with `3 ≤ T₂`, `1 ≤ W₂`,
    and `7 * T₂ ≤ y - 1` (covering fundamental units up to `T ≤ D^2 / 49`),
    then `x^2 + x + 1 ≠ repunit y (2 * t)`. -/
theorem h2_half_period_norm_pos2_impossible {x y t : ℕ} {T₂ W₂ : ℤ}
    (hy : 4 ≤ y) (heven : Even y) (ht : 1 ≤ t)
    (hT₂ : 3 ≤ T₂) (hW₂ : 1 ≤ W₂) (h7T : 7 * T₂ ≤ (y : ℤ) - 1)
    (hhalf : T₂ ^ 2 - ((y : ℤ) - 1) * W₂ ^ 2 = 2)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : False := by
  set D : ℤ := (y : ℤ) - 1
  have hD_odd : D % 2 = 1 := by obtain ⟨k, rfl⟩ := heven; dsimp [D]; omega
  set a : ℤ := T₂ - 3
  set b : ℤ := D - 7 * T₂
  have ha : 0 ≤ a := by dsimp [a]; omega
  have hb : 0 ≤ b := by dsimp [b]; omega
  have hT_ab : T₂ = a + 3 := by dsimp [a]; ring
  have hD_ab : D = 7 * a + b + 21 := by dsimp [a, b]; ring
  have hB0 : 5 ^ 2 * ((1 * T₂) ^ 2 - 1 * (2 * 1)) * (3 * (1 * D) + 4) <
      (2 * 7 * 5 * (1 * T₂) - 7 ^ 2 - 1 * (2 * 1) * 5 ^ 2) * (D - 2) ^ 2 := by
    have hdiff : (2 * 7 * 5 * (1 * T₂) - 7 ^ 2 - 1 * (2 * 1) * 5 ^ 2) * (D - 2) ^ 2 -
        5 ^ 2 * ((1 * T₂) ^ 2 - 1 * (2 * 1)) * (3 * (1 * D) + 4) =
        2905 * a ^ 3 + 905 * a ^ 2 * b + 19234 * a ^ 2 + 70 * a * b ^ 2 +
          3764 * a * b + 41071 * a + 111 * b ^ 2 + 3693 * b + 28346 := by
      rw [hT_ab, hD_ab]; ring
    have hpos : 0 < 2905 * a ^ 3 + 905 * a ^ 2 * b + 19234 * a ^ 2 + 70 * a * b ^ 2 +
        3764 * a * b + 41071 * a + 111 * b ^ 2 + 3693 * b + 28346 := by positivity
    linarith
  have hB1 : 5 ^ 2 * ((1 * T₂) ^ 2 - 1 * (2 * 1)) * 2 * (3 * (1 * D) + 4) <
      1 * (2 * 7 * 5 * (1 * T₂) - 1 * 7 ^ 2 - (2 * 1) * 5 ^ 2) * (D - 2 * T₂) ^ 2 := by
    have hdiff : 1 * (2 * 7 * 5 * (1 * T₂) - 1 * 7 ^ 2 - (2 * 1) * 5 ^ 2) * (D - 2 * T₂) ^ 2 -
        5 ^ 2 * ((1 * T₂) ^ 2 - 1 * (2 * 1)) * 2 * (3 * (1 * D) + 4) =
        700 * a ^ 3 + 550 * a ^ 2 * b + 3625 * a ^ 2 + 70 * a * b ^ 2 +
          2310 * a * b + 4950 * a + 111 * b ^ 2 + 2280 * b + 1525 := by
      rw [hT_ab, hD_ab]; ring
    have hpos : 0 < 700 * a ^ 3 + 550 * a ^ 2 * b + 3625 * a ^ 2 + 70 * a * b ^ 2 +
        2310 * a * b + 4950 * a + 111 * b ^ 2 + 2280 * b + 1525 := by positivity
    linarith
  exact h2_half_period_general_impossible (r := 1) (D' := D) (t_h := T₂) (W_h := W₂)
    (σ := 1) (ε₂ := 2) (p_c := 7) (q_c := 5)
    hy ht (by omega) (by omega) (by decide) hD_odd (by ring)
    (Or.inr rfl) (Or.inl rfl) (Or.inl rfl)
    (by omega) hW₂ (by omega) (by omega) (by omega) (by norm_num) (by omega) (by omega)
    (by linear_combination hhalf) hB0 hB1 hsol

/-- **Theorem T1-15b (Norm `-2` Half-Period Kill — Zero Exceptions)**:
    For EVERY even `y ≥ 4` and `t ≥ 1`, if `T₂^2 - (y - 1) * W₂^2 = -2` with `3 ≤ T₂`, `1 ≤ W₂`,
    and `7 * T₂ ≤ y - 1` (covering fundamental units up to `T ≤ D^2 / 49`),
    then `x^2 + x + 1 ≠ repunit y (2 * t)`. -/
theorem h2_half_period_norm_neg2_impossible {x y t : ℕ} {T₂ W₂ : ℤ}
    (hy : 4 ≤ y) (heven : Even y) (ht : 1 ≤ t)
    (hT₂ : 3 ≤ T₂) (hW₂ : 1 ≤ W₂) (h7T : 7 * T₂ ≤ (y : ℤ) - 1)
    (hhalf : T₂ ^ 2 - ((y : ℤ) - 1) * W₂ ^ 2 = -2)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : False := by
  set D : ℤ := (y : ℤ) - 1
  have hD_odd : D % 2 = 1 := by obtain ⟨k, rfl⟩ := heven; dsimp [D]; omega
  set a : ℤ := T₂ - 3
  set b : ℤ := D - 7 * T₂
  have ha : 0 ≤ a := by dsimp [a]; omega
  have hb : 0 ≤ b := by dsimp [b]; omega
  have hT_ab : T₂ = a + 3 := by dsimp [a]; ring
  have hD_ab : D = 7 * a + b + 21 := by dsimp [a, b]; ring
  have hB0 : 5 ^ 2 * ((1 * T₂) ^ 2 - (-1) * (2 * 1)) * (3 * (1 * D) + 4) <
      (2 * 7 * 5 * (1 * T₂) - 7 ^ 2 - (-1) * (2 * 1) * 5 ^ 2) * (D - 2) ^ 2 := by
    have hdiff : (2 * 7 * 5 * (1 * T₂) - 7 ^ 2 - (-1) * (2 * 1) * 5 ^ 2) * (D - 2) ^ 2 -
        5 ^ 2 * ((1 * T₂) ^ 2 - (-1) * (2 * 1)) * (3 * (1 * D) + 4) =
        2905 * a ^ 3 + 905 * a ^ 2 * b + 24134 * a ^ 2 + 70 * a * b ^ 2 + 5164 * a * b + 65571 * a + 211 * b ^ 2 + 7193 * b + 57746 := by
      rw [hT_ab, hD_ab]; ring
    have hpos : 0 < 2905 * a ^ 3 + 905 * a ^ 2 * b + 24134 * a ^ 2 + 70 * a * b ^ 2 + 5164 * a * b + 65571 * a + 211 * b ^ 2 + 7193 * b + 57746 := by positivity
    linarith
  have hB1 : 5 ^ 2 * ((1 * T₂) ^ 2 - (-1) * (2 * 1)) * 2 * (3 * (1 * D) + 4) <
      1 * (2 * 7 * 5 * (1 * T₂) - (-1) * 7 ^ 2 - (2 * 1) * 5 ^ 2) * (D - 2 * T₂) ^ 2 := by
    have hdiff : 1 * (2 * 7 * 5 * (1 * T₂) - (-1) * 7 ^ 2 - (2 * 1) * 5 ^ 2) * (D - 2 * T₂) ^ 2 -
        5 ^ 2 * ((1 * T₂) ^ 2 - (-1) * (2 * 1)) * 2 * (3 * (1 * D) + 4) =
        700 * a ^ 3 + 550 * a ^ 2 * b + 6075 * a ^ 2 + 70 * a * b ^ 2 +
          3290 * a * b + 15450 * a + 209 * b ^ 2 + 4620 * b + 10175 := by
      rw [hT_ab, hD_ab]; ring
    have hpos : 0 < 700 * a ^ 3 + 550 * a ^ 2 * b + 6075 * a ^ 2 + 70 * a * b ^ 2 +
        3290 * a * b + 15450 * a + 209 * b ^ 2 + 4620 * b + 10175 := by positivity
    linarith
  exact h2_half_period_general_impossible (r := 1) (D' := D) (t_h := T₂) (W_h := W₂)
    (σ := -1) (ε₂ := 2) (p_c := 7) (q_c := 5)
    hy ht (by omega) (by omega) (by decide) hD_odd (by ring)
    (Or.inr rfl) (Or.inr rfl) (Or.inl rfl)
    (by omega) hW₂ (by omega) (by omega) (by omega) (by norm_num) (by omega) (by omega)
    (by linear_combination hhalf) hB0 hB1 hsol

/-! ## 4. Explicit Infinite `4 ∣ y` Families Closed Immediately by T1-15a & T1-15b -/

/-- **Infinite `4 ∣ y` Family (`T ≈ 9 * D`, norm `-2`)**:
    For EVERY even `k ≥ 8` and EVERY `t ≥ 1`,
    `x^2 + x + 1 ≠ repunit (9 * k^2 + 10 * k + 4) (2 * t)`. -/
theorem h2_family_9k2_plus_10k_add_4_impossible {x k t : ℕ} (hk : 8 ≤ k) (heven_k : Even k)
    (ht : 1 ≤ t) (hsol : x ^ 2 + x + 1 = repunit (9 * k ^ 2 + 10 * k + 4) (2 * t)) : False := by
  have heven_y : Even (9 * k ^ 2 + 10 * k + 4) := by
    obtain ⟨m, rfl⟩ := heven_k
    exact ⟨18 * m ^ 2 + 10 * m + 2, by ring⟩
  have h7T : 7 * (9 * (k : ℤ) + 5) ≤ ((9 * k ^ 2 + 10 * k + 4 : ℕ) : ℤ) - 1 := by
    push_cast
    set c : ℤ := (k : ℤ) - 8
    have hc : 0 ≤ c := by dsimp [c]; omega
    have hk_eq : (k : ℤ) = c + 8 := by dsimp [c]; ring
    have hdiff : 9 * (k : ℤ) ^ 2 + 10 * (k : ℤ) + 4 - 1 - 7 * (9 * (k : ℤ) + 5) =
        9 * c ^ 2 + 91 * c + 120 := by rw [hk_eq]; ring
    have hpos : 0 ≤ 9 * c ^ 2 + 91 * c + 120 := by positivity
    linarith
  exact h2_half_period_norm_neg2_impossible (T₂ := 9 * (k : ℤ) + 5) (W₂ := 3)
    (by omega) heven_y ht (by omega) (by omega) h7T (by push_cast; ring) hsol

/-- **Infinite `4 ∣ y` Family (`T ≈ 49 * D`, norm `+2`)**:
    For EVERY odd `k ≥ 9` and EVERY `t ≥ 1`,
    `x^2 + x + 1 ≠ repunit (49 * k^2 + 20 * k + 3) (2 * t)`. -/
theorem h2_family_49k2_plus_20k_add_3_impossible {x k t : ℕ} (hk : 9 ≤ k) (hodd_k : Odd k)
    (ht : 1 ≤ t) (hsol : x ^ 2 + x + 1 = repunit (49 * k ^ 2 + 20 * k + 3) (2 * t)) : False := by
  have heven_y : Even (49 * k ^ 2 + 20 * k + 3) := by
    obtain ⟨m, rfl⟩ := hodd_k
    exact ⟨98 * m ^ 2 + 118 * m + 36, by ring⟩
  have h7T : 7 * (49 * (k : ℤ) + 10) ≤ ((49 * k ^ 2 + 20 * k + 3 : ℕ) : ℤ) - 1 := by
    push_cast
    set c : ℤ := (k : ℤ) - 9
    have hc : 0 ≤ c := by dsimp [c]; omega
    have hk_eq : (k : ℤ) = c + 9 := by dsimp [c]; ring
    have hdiff : 49 * (k : ℤ) ^ 2 + 20 * (k : ℤ) + 3 - 1 - 7 * (49 * (k : ℤ) + 10) =
        49 * c ^ 2 + 559 * c + 994 := by rw [hk_eq]; ring
    have hpos : 0 ≤ 49 * c ^ 2 + 559 * c + 994 := by positivity
    linarith
  exact h2_half_period_norm_pos2_impossible (T₂ := 49 * (k : ℤ) + 10) (W₂ := 7)
    (by omega) heven_y ht (by omega) (by omega) h7T (by push_cast; ring) hsol

#print axioms half_period_two_state_descent
#print axioms h2_half_period_general_impossible
#print axioms h2_half_period_norm_pos2_impossible
#print axioms h2_half_period_norm_neg2_impossible
#print axioms h2_family_9k2_plus_10k_add_4_impossible
#print axioms h2_family_49k2_plus_20k_add_3_impossible

end GoormaghtighH2HalfPeriod
