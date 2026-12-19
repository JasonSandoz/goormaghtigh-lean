import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.Sqrt
import Mathlib.Data.ZMod.Basic
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Finset.Range
import Mathlib.Algebra.Ring.Parity
import h2_real_quad_theory1
import h2_small_unit_and_squares

/-!
# Goormaghtigh H2 (`n = 2t ≥ 4`) — Zone 5 Cuts (Z5-1, Z5-2), T1-6 & Decidable Nagell-Box Certifier

Zero `sorry`, zero `nlinarith`, standard axioms only.

Main theorems:
  1. `h2_kill_y_add_one_prime` & `h2_kill_y_add_one_nine` (**Theorem Z5-1**):
       If `q ∣ y + 1` for a prime `q > 3` with `q % 3 = 2`, or `9 ∣ y + 1`,
       then `x^2 + x + 1 ≠ repunit y (2 * t)` for all `t ≥ 1`.
  2. `h2_kill_three_y_add_one_prime` (**Theorem Z5-2**):
       If `q ∣ 3 * y + 1` for a prime `q > 3` with `q % 3 = 2`,
       then `x^2 + x + 1 ≠ repunit y (2 * t)` for all `t ≥ 1`.
  3. `nagell_dual_number_descent_even_u` & `h2_small_unit_odd_T_impossible` (**Theorem T1-6**):
       When `Even W` (so `Odd T`, automatic for all `y ≡ 2 (mod 4)`), Nagell descent preserves
       `Even u`, extending the small-unit kill from `2 * T < y - 1` to `T < y - 1`.
  4. `h2_nagell_box_cert_kill`:
       Decidable `decide` certifier proving `x^2 + x + 1 ≠ repunit y (2 * t)` for ALL `t ≥ 1`
       whenever `nagellBoxEmpty (y - 1) (3 * y + 1) T evenW Q_max = true`.
-/

namespace GoormaghtighH2Frontier

open GoormaghtighH2RealQuad
open GoormaghtighH2SmallUnit

/-! ## 1. Elementary `a^2 + 3 ≠ 0` mod `q ≡ 2 (mod 3)` (`q > 3` Prime) via Fermat's Little Theorem -/

/-- For every prime `q > 3` with `q % 3 = 2`, `-3` is not a square in `ZMod q`. -/
theorem not_sq_neg_three_of_mod_three_eq_two {q : ℕ} (hq : Nat.Prime q)
    (hq3 : 3 < q) (hmod : q % 3 = 2) (a : ZMod q) :
    a ^ 2 + 3 ≠ 0 := by
  intro ha
  have : Fact (Nat.Prime q) := ⟨hq⟩
  have h2ne : (2 : ZMod q) ≠ 0 := by
    intro h0
    have hd : q ∣ 2 := (ZMod.natCast_eq_zero_iff 2 q).mp (by simpa using h0)
    have := Nat.le_of_dvd (by omega) hd; omega
  have h3ne : (3 : ZMod q) ≠ 0 := by
    intro h0
    have hd : q ∣ 3 := (ZMod.natCast_eq_zero_iff 3 q).mp (by simpa using h0)
    have := Nat.le_of_dvd (by omega) hd; omega
  set ω : ZMod q := (-1 + a) * (2 : ZMod q)⁻¹
  have h2ω : 2 * ω + 1 = a := by
    dsimp only [ω]
    have hmul : (2 : ZMod q) * (2 : ZMod q)⁻¹ = 1 := mul_inv_cancel₀ h2ne
    linear_combination (-1 + a) * hmul
  have hω : ω ^ 2 + ω + 1 = 0 := by
    have h4 : (2 * 2 : ZMod q) * (ω ^ 2 + ω + 1) = 0 := by
      have hsq : (2 * ω + 1) ^ 2 + 3 = 0 := by rw [h2ω]; exact ha
      linear_combination hsq
    rcases mul_eq_zero.mp h4 with h40 | h0
    · exact absurd h40 (mul_ne_zero h2ne h2ne)
    · exact h0
  have hω3 : ω ^ 3 = 1 := by linear_combination (ω - 1) * hω
  have hω_ne0 : ω ≠ 0 := by
    intro h0; rw [h0] at hω; norm_num at hω
  have hω_ne1 : ω ≠ 1 := by
    intro h1; rw [h1] at hω
    have : (3 : ZMod q) = 0 := by linear_combination hω
    exact h3ne this
  have hflt : ω ^ (q - 1) = 1 := ZMod.pow_card_sub_one_eq_one hω_ne0
  have hq1 : q - 1 = 3 * ((q - 1) / 3) + 1 := by omega
  have hpow : ω ^ (q - 1) = ω := by
    rw [hq1, pow_add, pow_mul, hω3, one_pow, one_mul, pow_one]
  exact hω_ne1 (hpow.symm.trans hflt)

/-! ## 2. Theorems Z5-1 & Z5-2 (`(y + 1)` and `(3y + 1)` Prime-Factor Kills) -/

/-- `(y + 1) ∣ repunit y (2 * t)` for all `y, t : ℕ`. -/
theorem add_one_dvd_repunit_even (y : ℕ) : ∀ t : ℕ, y + 1 ∣ repunit y (2 * t)
  | 0 => by simp [repunit]
  | t + 1 => by
    have ih := add_one_dvd_repunit_even y t
    have hstep : repunit y (2 * (t + 1)) = repunit y (2 * t) + y ^ (2 * t) * (y + 1) := by
      rw [show 2 * (t + 1) = 2 * t + 1 + 1 by omega, repunit, Finset.sum_range_succ,
          Finset.sum_range_succ, ← repunit, pow_succ]
      ring
    rw [hstep]
    exact dvd_add ih (dvd_mul_left (y + 1) _)

/-- **Theorem Z5-1a**: If `q ∣ y + 1` with `q > 3` prime and `q % 3 = 2`,
    then `x^2 + x + 1 ≠ repunit y (2 * t)` for ALL `t`. -/
theorem h2_kill_y_add_one_prime {x y t q : ℕ} (hq : Nat.Prime q) (hq3 : 3 < q)
    (hmod : q % 3 = 2) (hdvd : q ∣ y + 1)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : False := by
  have hq_rep : q ∣ x ^ 2 + x + 1 := by
    rw [hsol]; exact dvd_trans hdvd (add_one_dvd_repunit_even y t)
  have hq_sq : q ∣ (2 * x + 1) ^ 2 + 3 := by
    obtain ⟨k, hk⟩ := hq_rep
    exact ⟨4 * k, by linarith⟩
  have h0 : (((2 * x + 1) ^ 2 + 3 : ℕ) : ZMod q) = 0 :=
    (ZMod.natCast_eq_zero_iff _ q).mpr hq_sq
  push_cast at h0
  exact not_sq_neg_three_of_mod_three_eq_two hq hq3 hmod (2 * (x : ZMod q) + 1) h0

/-- **Theorem Z5-1b**: If `9 ∣ y + 1`, then `x^2 + x + 1 ≠ repunit y (2 * t)` for ALL `t`. -/
theorem h2_kill_y_add_one_nine {x y t : ℕ} (hdvd : 9 ∣ y + 1)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : False := by
  have h9_rep : 9 ∣ x ^ 2 + x + 1 := by
    rw [hsol]; exact dvd_trans hdvd (add_one_dvd_repunit_even y t)
  have h9_sq : 9 ∣ (2 * x + 1) ^ 2 + 3 := by
    obtain ⟨k, hk⟩ := h9_rep
    exact ⟨4 * k, by linarith⟩
  have h0 : (((2 * x + 1) ^ 2 + 3 : ℕ) : ZMod 9) = 0 :=
    (ZMod.natCast_eq_zero_iff _ 9).mpr h9_sq
  push_cast at h0
  have hno : ∀ a : ZMod 9, a ^ 2 + 3 ≠ 0 := by decide
  exact hno (2 * (x : ZMod 9) + 1) h0

/-- **Theorem Z5-2**: If `q ∣ 3 * y + 1` with `q > 3` prime and `q % 3 = 2`,
    then `x^2 + x + 1 ≠ repunit y (2 * t)` for ALL `t` (for `y ≥ 2`). -/
theorem h2_kill_three_y_add_one_prime {x y t q : ℕ} (hy : 2 ≤ y) (hq : Nat.Prime q)
    (hq3 : 3 < q) (hmod : q % 3 = 2) (hdvd : q ∣ 3 * y + 1)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : False := by
  have : Fact (Nat.Prime q) := ⟨hq⟩
  have hpell := pell_real_quad_eq hy hsol
  have hq_z : (q : ℤ) ∣ 3 * (y : ℤ) + 1 := by exact_mod_cast hdvd
  have h3y1 : (3 * (y : ZMod q) + 1) = 0 := by
    have h0 : ((3 * (y : ℤ) + 1 : ℤ) : ZMod q) = 0 :=
      (ZMod.intCast_zmod_eq_zero_iff_dvd _ q).mpr hq_z
    simpa using h0
  have hcast := congr_arg (Int.cast (R := ZMod q)) hpell
  push_cast at hcast
  rw [h3y1] at hcast
  have h2ne : (2 : ZMod q) ≠ 0 := by
    intro h0
    have hd : q ∣ 2 := (ZMod.natCast_eq_zero_iff 2 q).mp (by simpa using h0)
    have := Nat.le_of_dvd (by omega) hd; omega
  have hy_ne : (y : ZMod q) ≠ 0 := by
    intro hy0; rw [hy0, mul_zero, zero_add] at h3y1; exact one_ne_zero h3y1
  have hyt_ne : (y : ZMod q) ^ t ≠ 0 := pow_ne_zero t hy_ne
  have h4eq : (2 * 2 : ZMod q) * ((2 * (x : ZMod q) + 1) ^ 2 + 3 * ((y : ZMod q) ^ t) ^ 2) = 0 := by
    linear_combination 3 * hcast + (2 * (x : ZMod q) + 1) ^ 2 * h3y1
  have hmain : (2 * (x : ZMod q) + 1) ^ 2 + 3 * ((y : ZMod q) ^ t) ^ 2 = 0 := by
    rcases mul_eq_zero.mp h4eq with h40 | h0
    · exact absurd h40 (mul_ne_zero h2ne h2ne)
    · exact h0
  set a : ZMod q := (2 * (x : ZMod q) + 1) * ((y : ZMod q) ^ t)⁻¹
  have ha : a ^ 2 + 3 = 0 := by
    have hinv : (y : ZMod q) ^ t * ((y : ZMod q) ^ t)⁻¹ = 1 := mul_inv_cancel₀ hyt_ne
    dsimp only [a]
    linear_combination (((y : ZMod q) ^ t)⁻¹) ^ 2 * hmain -
      3 * (1 + (y : ZMod q) ^ t * ((y : ZMod q) ^ t)⁻¹) * hinv
  exact not_sq_neg_three_of_mod_three_eq_two hq hq3 hmod a ha

/-! ## 3. Theorem T1-6: Parity-Boosted Nagell Descent (`Even W` Preserves `Even u`) -/

private theorem sq_lt_of_pos_local {a b : ℤ} (ha : 0 ≤ a) (hb : 0 ≤ b) (h : a ^ 2 < b ^ 2) :
    a < b := by
  by_contra hge
  have hle : b ≤ a := by omega
  have hsq : b ^ 2 ≤ a ^ 2 := by rw [sq, sq]; exact mul_le_mul hle hle hb ha
  omega

/-- Parity-preserving Nagell descent: when `Even W` (equivalently `Odd T`), `Even u` is preserved
    at every descent step `u' = T * u - D * W * |v|`. -/
theorem nagell_dual_number_descent_even_u {D N T W : ℤ} (hD : 3 ≤ D) (hN : 1 ≤ N)
    (hT : 2 ≤ T) (hW : 1 ≤ W) (hWeven : Even W) (hunit : T ^ 2 - D * W ^ 2 = 1)
    {u v : ℤ} (hu : 0 < u) (hu_even : Even u) (hnorm : u ^ 2 - D * v ^ 2 = N)
    (hcong : D ∣ u - 2 ∨ D ∣ u - 2 * T) :
    ∃ u₀ v₀ : ℤ, 0 < u₀ ∧ Even u₀ ∧ u₀ ^ 2 - D * v₀ ^ 2 = N ∧
      2 * u₀ ^ 2 ≤ N * (T + 1) ∧ (D ∣ u₀ - 2 ∨ D ∣ u₀ - 2 * T) := by
  suffices h : ∀ n : ℕ, ∀ u v : ℤ, u.toNat = n → 0 < u → Even u → u ^ 2 - D * v ^ 2 = N →
      (D ∣ u - 2 ∨ D ∣ u - 2 * T) →
      ∃ u₀ v₀ : ℤ, 0 < u₀ ∧ Even u₀ ∧ u₀ ^ 2 - D * v₀ ^ 2 = N ∧
        2 * u₀ ^ 2 ≤ N * (T + 1) ∧ (D ∣ u₀ - 2 ∨ D ∣ u₀ - 2 * T) from
    h u.toNat u v rfl hu hu_even hnorm hcong
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro u v hn hu hu_even hnorm hcong
    by_cases hbound : 2 * u ^ 2 ≤ N * (T + 1)
    · exact ⟨u, v, hu, hu_even, hnorm, hbound, hcong⟩
    · set va : ℤ := |v|
      have hva_nonneg : 0 ≤ va := abs_nonneg v
      have hnorm_va : u ^ 2 - D * va ^ 2 = N := by dsimp [va]; rw [sq_abs]; exact hnorm
      set u' : ℤ := T * u - D * W * va
      set v' : ℤ := T * va - W * u
      have hnorm' : u' ^ 2 - D * v' ^ 2 = N := by
        dsimp only [u', v']; linear_combination (u ^ 2 - D * va ^ 2) * hunit + hnorm_va
      have hu'_even : Even u' := by
        obtain ⟨u1, hu1⟩ := hu_even
        obtain ⟨w1, hw1⟩ := hWeven
        exact ⟨T * u1 - D * w1 * va, by dsimp [u']; rw [hu1, hw1]; ring⟩
      have hu'_pos : 0 < u' := by
        have hTu_pos : 0 < T * u := mul_pos (by omega) hu
        have hDWv_nonneg : 0 ≤ D * W * va := mul_nonneg (mul_nonneg (by omega) (by omega)) hva_nonneg
        have hsq_lt : (D * W * va) ^ 2 < (T * u) ^ 2 := by
          have hid : (T * u) ^ 2 - (D * W * va) ^ 2 = T ^ 2 * N + D * va ^ 2 := by
            linear_combination T ^ 2 * hnorm_va + D * va ^ 2 * hunit
          have hTN : 0 < T ^ 2 * N := mul_pos (by positivity) (by omega)
          have hDv : 0 ≤ D * va ^ 2 := mul_nonneg (by omega) (sq_nonneg va)
          linarith
        have hlt := sq_lt_of_pos_local hDWv_nonneg hTu_pos.le hsq_lt
        dsimp only [u']; linarith
      have hu'_lt : u' < u := by
        have hL_nonneg : 0 ≤ (T - 1) * u := mul_nonneg (by omega) hu.le
        have hR_nonneg : 0 ≤ D * W * va := mul_nonneg (mul_nonneg (by omega) (by omega)) hva_nonneg
        have hsq_lt : ((T - 1) * u) ^ 2 < (D * W * va) ^ 2 := by
          have hid : (D * W * va) ^ 2 - ((T - 1) * u) ^ 2 =
              (T - 1) * (2 * u ^ 2 - N * (T + 1)) := by
            linear_combination -(T ^ 2 - 1) * hnorm_va - D * va ^ 2 * hunit
          have hpos : 0 < (T - 1) * (2 * u ^ 2 - N * (T + 1)) :=
            mul_pos (by omega) (by omega)
          linarith
        have hlt := sq_lt_of_pos_local hL_nonneg hR_nonneg hsq_lt
        dsimp only [u']; linarith
      have hcong' : D ∣ u' - 2 ∨ D ∣ u' - 2 * T := by
        rcases hcong with ⟨q, hq⟩ | ⟨q, hq⟩
        · right; refine ⟨T * q - W * va, ?_⟩; dsimp only [u']; linear_combination T * hq
        · left; refine ⟨T * q + 2 * W ^ 2 - W * va, ?_⟩; dsimp only [u']; linear_combination T * hq + 2 * hunit
      exact ih u'.toNat (by omega) u' v' rfl hu'_pos hu'_even hnorm' hcong'

private theorem two_mul_pow_sub_two_dvd_local {y t : ℕ} (hy : 2 ≤ y) :
    ((y : ℤ) - 1) ∣ 2 * (y : ℤ) ^ t - 2 := by
  have h1 : ((y : ℤ) - 1) ∣ (y : ℤ) ^ t - 1 := by
    simpa [one_pow] using sub_dvd_pow_sub_pow (y : ℤ) 1 t
  obtain ⟨q, hq⟩ := h1
  exact ⟨2 * q, by linear_combination 2 * hq⟩

/-- **Theorem T1-6 (Parity-Boosted Small-Unit Annihilation)**:
    For EVERY even `y ≥ 4` and `t ≥ 1`, if `T^2 - (y - 1) * W^2 = 1` admits a solution with
    `Even W`, `2 ≤ W`, and `2 ≤ T < y - 1`, then `x^2 + x + 1 ≠ repunit y (2 * t)`. -/
theorem h2_small_unit_odd_T_impossible {x y t : ℕ} {T W : ℤ} (hy : 4 ≤ y) (heven : Even y)
    (ht : 1 ≤ t) (hT : 2 ≤ T) (hT_lt : T < (y : ℤ) - 1) (hW : 2 ≤ W) (hWeven : Even W)
    (hunit : T ^ 2 - ((y : ℤ) - 1) * W ^ 2 = 1)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : False := by
  set D : ℤ := (y : ℤ) - 1
  set N : ℤ := 3 * (y : ℤ) + 1
  have hD_odd : D % 2 = 1 := by obtain ⟨k, rfl⟩ := heven; dsimp [D]; omega
  have hpell := pell_real_quad_eq (by omega) hsol
  have hu_even : Even (2 * (y : ℤ) ^ t) := ⟨(y : ℤ) ^ t, by ring⟩
  have hcong : D ∣ 2 * (y : ℤ) ^ t - 2 := two_mul_pow_sub_two_dvd_local (by omega)
  have hD_nn : 0 ≤ D := by dsimp [D]; omega
  obtain ⟨u₀, v₀, hu₀_pos, hu₀_even, hnorm₀, hnag, hcong₀⟩ :=
    nagell_dual_number_descent_even_u (by dsimp [D]; omega) (by omega)
      hT (by omega) hWeven hunit (by positivity) hu_even hpell (Or.inl hcong)
  have hu₀_lt_2D : u₀ < 2 * D := by
    have hT1 : T + 1 ≤ D := by omega
    have hN_eq : N = 3 * D + 4 := by dsimp [N, D]; ring
    have h1 : 2 * u₀ ^ 2 ≤ (3 * D + 4) * D := by
      calc 2 * u₀ ^ 2 ≤ N * (T + 1) := hnag
        _ = (3 * D + 4) * (T + 1) := by rw [hN_eq]
        _ ≤ (3 * D + 4) * D := mul_le_mul_of_nonneg_left hT1 (by omega : 0 ≤ 3 * D + 4)
    have hdiff : 2 * (2 * D) ^ 2 - (3 * D + 4) * D = D * (5 * D - 4) := by ring
    have hpos : 0 < D * (5 * D - 4) := mul_pos (by dsimp [D]; omega) (by dsimp [D]; omega)
    exact sq_lt_of_pos_local hu₀_pos.le (by dsimp [D]; omega) (by linarith)
  rcases hcong₀ with ⟨q, hq⟩ | ⟨q, hq⟩
  · have hq01 : q = 0 ∨ q = 1 := by
      by_cases hq2 : 2 ≤ q
      · have : D * 2 ≤ D * q := mul_le_mul_of_nonneg_left hq2 hD_nn; omega
      · by_cases hqn : q ≤ -1
        · have : D * q ≤ D * (-1) := mul_le_mul_of_nonneg_left hqn hD_nn; omega
        · omega
    rcases hq01 with rfl | rfl
    · have hu2 : u₀ = 2 := by omega
      rw [hu2] at hnorm₀
      have hv_neg : D * v₀ ^ 2 = -3 * D := by dsimp [N, D] at hnorm₀ ⊢; linarith
      have hv_nn : 0 ≤ D * v₀ ^ 2 := mul_nonneg hD_nn (sq_nonneg v₀)
      omega
    · -- `u₀ = D + 2` is ODD, contradicting `Even u₀`!
      obtain ⟨m, hm⟩ := hu₀_even; omega
  · -- `u₀ = 2 * T + D * q`, with `0 < u₀ < 2 * D`, `0 < 2 * T < 2 * D`, and `Even u₀`!
    -- Since `2 * T` is even and `D` is odd, `q` must be EVEN (`q = 0` only!).
    have hq_even : q % 2 = 0 := by
      obtain ⟨m, hm⟩ := hu₀_even
      have hDq : (D * q) % 2 = 0 := by omega
      rw [Int.mul_emod, hD_odd, one_mul] at hDq
      omega
    have hq0 : q = 0 := by
      by_cases hq2 : 2 ≤ q
      · have : D * 2 ≤ D * q := mul_le_mul_of_nonneg_left hq2 hD_nn; omega
      · by_cases hqm2 : q ≤ -2
        · have : D * q ≤ D * (-2) := mul_le_mul_of_nonneg_left hqm2 hD_nn; omega
        · omega
    have hu2T : u₀ = 2 * T := by rw [hq0] at hq; omega
    have hv_eq : D * v₀ ^ 2 = D * (4 * W ^ 2 - 3) := by
      rw [hu2T] at hnorm₀; dsimp [N, D] at hnorm₀ hunit ⊢; linear_combination -hnorm₀ + 4 * hunit
    have hvsq : v₀ ^ 2 = 4 * W ^ 2 - 3 := mul_left_cancel₀ (by dsimp [D]; omega) hv_eq
    set va : ℤ := |v₀|
    have hfac : (2 * W - va) * (2 * W + va) = 3 := by
      have : va ^ 2 = 4 * W ^ 2 - 3 := by dsimp [va]; rw [sq_abs]; exact hvsq
      linear_combination -this
    have hsum : 4 ≤ 2 * W + va := by have := abs_nonneg v₀; omega
    by_cases hle0 : 2 * W - va ≤ 0
    · have := mul_nonpos_of_nonpos_of_nonneg hle0 (by omega : 0 ≤ 2 * W + va); omega
    · have := mul_le_mul_of_nonneg_right (by omega : 1 ≤ 2 * W - va) (by omega : 0 ≤ 2 * W + va)
      linarith

/-! ## 4. Decidable Real-Quadratic Nagell-Box Zero-Solution Certifier -/

/-- Exact decidable integer-square predicate. -/
def isIntSq (n : ℤ) : Bool :=
  decide (0 ≤ n) && (let r := Nat.sqrt n.toNat; decide ((r : ℤ) * (r : ℤ) = n))

private theorem isIntSq_of_sq (v : ℤ) : isIntSq (v ^ 2) = true := by
  dsimp only [isIntSq]
  have hnn : 0 ≤ v ^ 2 := sq_nonneg v
  have hmul : (v.natAbs : ℤ) * (v.natAbs : ℤ) = v ^ 2 := by
    rw [← sq, Int.natAbs_sq]
  have hnat : (v ^ 2).toNat = v.natAbs * v.natAbs := by
    have h1 : v ^ 2 = ((v.natAbs * v.natAbs : ℕ) : ℤ) := by
      rw [Nat.cast_mul, hmul]
    rw [h1, Int.toNat_natCast]
  rw [decide_eq_true hnn, hnat, Nat.sqrt_eq v.natAbs, hmul]
  simp

/-- Returns `true` iff candidate `u` CANNOT solve `u^2 - D * v^2 = N` (with `Even u` if `evenW`). -/
def nagellCandBad (D N : ℤ) (evenW : Bool) (u : ℤ) : Bool :=
  (evenW && decide (u % 2 ≠ 0)) ||
  decide (u * u < N) ||
  decide ((u * u - N) % D ≠ 0) ||
  !isIntSq ((u * u - N) / D)

/-- Decidable check that NO `q < Q_max` produces a valid `(u, v)` in the Nagell box. -/
def nagellBoxEmpty (D N T : ℤ) (evenW : Bool) (Q_max : ℕ) : Bool :=
  let r0 := (2 * T) % D
  (List.range Q_max).all fun q =>
    nagellCandBad D N evenW (2 + (q : ℤ) * D) &&
    nagellCandBad D N evenW (r0 + (q : ℤ) * D)

private theorem nagellCandBad_false_of_sol {D N u v : ℤ} {evenW : Bool}
    (hD : 1 ≤ D) (heven : evenW = true → Even u) (hnorm : u ^ 2 - D * v ^ 2 = N) :
    nagellCandBad D N evenW u = false := by
  dsimp only [nagellCandBad]
  have h1 : (evenW && decide (u % 2 ≠ 0)) = false := by
    cases evenW
    · rfl
    · obtain ⟨k, hk⟩ := heven rfl
      have hmod : u % 2 = 0 := by omega
      simp [hmod]
  have h2 : decide (u * u < N) = false := by
    have hge : N ≤ u * u := by
      have : 0 ≤ D * v ^ 2 := mul_nonneg (by omega) (sq_nonneg v)
      linarith [sq u]
    exact decide_eq_false (by omega)
  have hdiff : u * u - N = D * v ^ 2 := by linarith [sq u]
  have h3 : decide ((u * u - N) % D ≠ 0) = false := by
    rw [hdiff, Int.mul_emod_right]; decide
  have h4 : (!isIntSq ((u * u - N) / D)) = false := by
    rw [hdiff, Int.mul_ediv_cancel_left (v ^ 2) (by omega), isIntSq_of_sq]; rfl
  rw [h1, h2, h3, h4]; rfl

/-- **Decidable Real-Quadratic Nagell-Box Kill**:
    Certifies `x^2 + x + 1 ≠ repunit y (2 * t)` for ALL `t ≥ 1` directly from a Pell unit
    `(T, W)` and a `decide` check `nagellBoxEmpty (y - 1) (3 * y + 1) T evenW Q_max = true`. -/
theorem h2_nagell_box_cert_kill {x y t Q_max : ℕ} {T W : ℤ} {evenW : Bool}
    (hy : 4 ≤ y) (ht : 1 ≤ t) (hT : 2 ≤ T) (hW : 1 ≤ W)
    (hevenW : evenW = true → Even W)
    (hunit : T ^ 2 - ((y : ℤ) - 1) * W ^ 2 = 1)
    (hQ : (3 * (y : ℤ) + 1) * (T + 1) < 2 * ((Q_max : ℤ) * ((y : ℤ) - 1)) ^ 2)
    (hcert : nagellBoxEmpty ((y : ℤ) - 1) (3 * (y : ℤ) + 1) T evenW Q_max = true)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : False := by
  set D : ℤ := (y : ℤ) - 1
  set N : ℤ := 3 * (y : ℤ) + 1
  have hD3 : 3 ≤ D := by dsimp [D]; omega
  have hN1 : 1 ≤ N := by dsimp [N]; omega
  have hpell := pell_real_quad_eq (by omega) hsol
  have hcong : D ∣ 2 * (y : ℤ) ^ t - 2 := two_mul_pow_sub_two_dvd_local (by omega)
  have hdesc : ∃ u₀ v₀ : ℤ, 0 < u₀ ∧ (evenW = true → Even u₀) ∧ u₀ ^ 2 - D * v₀ ^ 2 = N ∧
      2 * u₀ ^ 2 ≤ N * (T + 1) ∧ (D ∣ u₀ - 2 ∨ D ∣ u₀ - 2 * T) := by
    cases evenW
    · obtain ⟨u₀, v₀, h1, h2, h3, h4⟩ :=
        nagell_dual_number_descent hD3 hN1 hT hW hunit (by positivity) hpell (Or.inl hcong)
      exact ⟨u₀, v₀, h1, fun h => absurd h (by decide), h2, h3, h4⟩
    · obtain ⟨u₀, v₀, h1, h2, h3, h4, h5⟩ :=
        nagell_dual_number_descent_even_u hD3 hN1 hT hW (hevenW rfl) hunit
          (by positivity) ⟨(y : ℤ) ^ t, by ring⟩ hpell (Or.inl hcong)
      exact ⟨u₀, v₀, h1, fun _ => h2, h3, h4, h5⟩
  obtain ⟨u₀, v₀, hu₀_pos, hu₀_even, hnorm₀, hnag, hcong₀⟩ := hdesc
  have hu₀_lt : u₀ < (Q_max : ℤ) * D := by
    have hsq : u₀ ^ 2 < ((Q_max : ℤ) * D) ^ 2 := by linarith
    exact sq_lt_of_pos_local hu₀_pos.le (mul_nonneg (Nat.cast_nonneg _) (by omega)) hsq
  have hbad := nagellCandBad_false_of_sol (by omega : 1 ≤ D) hu₀_even hnorm₀
  dsimp only [nagellBoxEmpty] at hcert
  rw [List.all_eq_true] at hcert
  rcases hcong₀ with ⟨q, hq⟩ | ⟨q, hq⟩
  · have hq_nn : 0 ≤ q := by
      by_contra hlt
      have hle : q ≤ -1 := by omega
      have := mul_le_mul_of_nonneg_left hle (by omega : 0 ≤ D)
      omega
    have hq_lt : q.toNat < Q_max := by
      have h1 : (q.toNat : ℤ) * D < (Q_max : ℤ) * D := by
        have : (q.toNat : ℤ) = q := Int.toNat_of_nonneg hq_nn
        rw [this]; linarith
      have h2 : (q.toNat : ℤ) < (Q_max : ℤ) := lt_of_mul_lt_mul_right h1 (by omega)
      exact_mod_cast h2
    have hmem : q.toNat ∈ List.range Q_max := List.mem_range.mpr hq_lt
    have hpair := hcert q.toNat hmem
    have hleft : nagellCandBad D N evenW (2 + (q.toNat : ℤ) * D) = true := (Bool.and_eq_true _ _).mp hpair |>.1
    have hu_eq : 2 + (q.toNat : ℤ) * D = u₀ := by
      rw [Int.toNat_of_nonneg hq_nn]; linarith
    rw [hu_eq, hbad] at hleft
    exact Bool.false_ne_true hleft
  · set r0 : ℤ := (2 * T) % D
    have hr0_nn : 0 ≤ r0 := Int.emod_nonneg (2 * T) (by omega)
    have hr0_lt : r0 < D := Int.emod_lt_of_pos (2 * T) (by omega)
    have hdiv : D ∣ u₀ - r0 := by
      refine ⟨q + (2 * T) / D, ?_⟩
      have heu := Int.mul_ediv_add_emod (2 * T) D
      dsimp only [r0]; linear_combination hq - heu
    obtain ⟨q', hq'⟩ := hdiv
    have hq'_nn : 0 ≤ q' := by
      by_contra hlt
      have hle : q' ≤ -1 := by omega
      have := mul_le_mul_of_nonneg_left hle (by omega : 0 ≤ D)
      omega
    have hq'_lt : q'.toNat < Q_max := by
      have h1 : (q'.toNat : ℤ) * D < (Q_max : ℤ) * D := by
        rw [Int.toNat_of_nonneg hq'_nn]; linarith
      have h2 : (q'.toNat : ℤ) < (Q_max : ℤ) := lt_of_mul_lt_mul_right h1 (by omega)
      exact_mod_cast h2
    have hmem : q'.toNat ∈ List.range Q_max := List.mem_range.mpr hq'_lt
    have hpair := hcert q'.toNat hmem
    have hright : nagellCandBad D N evenW (r0 + (q'.toNat : ℤ) * D) = true :=
      (Bool.and_eq_true _ _).mp hpair |>.2
    have hu_eq : r0 + (q'.toNat : ℤ) * D = u₀ := by
      rw [Int.toNat_of_nonneg hq'_nn]; linarith
    rw [hu_eq, hbad] at hright
    exact Bool.false_ne_true hright

#print axioms not_sq_neg_three_of_mod_three_eq_two
#print axioms h2_kill_y_add_one_prime
#print axioms h2_kill_y_add_one_nine
#print axioms h2_kill_three_y_add_one_prime
#print axioms nagell_dual_number_descent_even_u
#print axioms h2_small_unit_odd_T_impossible
#print axioms h2_nagell_box_cert_kill

end GoormaghtighH2Frontier
