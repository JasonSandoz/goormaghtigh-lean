import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.GCD.Basic
import quad_ideal_bridge
import hensel_split
import h2_free_kills

/-!
# Goormaghtigh H2 (`n = 2t ≥ 4`) — Track B Engine in `O_y = ℤ[ω_y]`

Reuses `quad_ideal_bridge.lean` and `hensel_split.lean` directly. Zero `sorry`, zero `nlinarith`, zero `ClassGroup`, zero Gauss reduction for Rule A.

Proves:
  1. `h2_no_elem_norm_sub_one`: no `ζ ∈ O_y` has `N(ζ) = y - 1` on any H2 solution (`y ≥ 2, t ≥ 2`).
  2. `h2_aligned_impossible_pos` / `neg` & `h2_prime_power_impossible`:
     kills EVERY aligned H2 branch and EVERY prime-power base `y = p^e ≥ 2`
     (hence ALL `y = 2^e` unconditionally without Ramanujan–Nagell).
  3. `h2_exists_eta_rho_of_split`: on any non-aligned split `y = A * B` (`Even y`),
     builds `η` (`N(η) = (y - 1) * A^(4t)`) and `ρ = η^2 / (y - 1)` (`N(ρ) = A^(8t)`).
  4. `h2_ruleA_kill_pos` / `h2_ruleA_kill_neg`:
     ONE-ELEMENT KILL for any split with `ψ0 ∈ modIdeal y (A^d) Cd` of norm `A^d` and `¬ (8 ∣ d)`
     (kills `y ∈ {18, 24, 36, 38, 48, 60, ...}` with zero non-principality certificates). -/

namespace GoormaghtighH2TrackB

open GoormaghtighQuadBridge
open GoormaghtighHensel
open GoormaghtighH2Free

/-! ## 1. Norm of `γ_u` on H2 & impossibility of `N(ζ) = y - 1` -/

theorem norm_gammaElt_h2 {y x t : ℕ}
    (hsol : ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1)
        = 4 * (y : ℤ) ^ (2 * t)) :
    QuadElt.norm (rOf y) (sOf y) (gammaElt y x)
      = ((y : ℤ) - 1) * (y : ℤ) ^ (2 * t) := by
  have h4 := four_mul_norm (rOf y) (sOf y) (gammaElt y x)
  rw [trace_gammaElt, disc_eq, gammaElt_y] at h4
  have h4' : 4 * QuadElt.norm (rOf y) (sOf y) (gammaElt y x)
      = 4 * (((y : ℤ) - 1) * (y : ℤ) ^ (2 * t)) := by
    linear_combination h4 + ((y : ℤ) - 1) * hsol
  linarith

/-- On any H2 solution (`y ≥ 2, t ≥ 2`), no element `ζ ∈ O_y` can have
norm `y - 1`. -/
theorem h2_no_elem_norm_sub_one {y x t : ℕ} (hy : 2 ≤ y) (ht : 2 ≤ t)
    (hsol : ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1)
        = 4 * (y : ℤ) ^ (2 * t))
    {ζ : QuadElt} (hN : QuadElt.norm (rOf y) (sOf y) ζ = (y : ℤ) - 1) : False := by
  have h4 := four_mul_norm (rOf y) (sOf y) ζ
  rw [hN, disc_eq] at h4
  have hy0 : ζ.y = 0 := by
    by_contra hne
    have hy2 : 1 ≤ ζ.y ^ 2 := by
      rcases lt_or_gt_of_ne hne with hlt | hgt
      · have := mul_le_mul_of_nonpos_left (by omega : ζ.y ≤ -1) (by omega : ζ.y ≤ 0)
        linarith [sq ζ.y]
      · have := mul_le_mul_of_nonneg_left (by omega : (1 : ℤ) ≤ ζ.y) (by omega : (0 : ℤ) ≤ ζ.y)
        linarith [sq ζ.y]
    have htr_nn : 0 ≤ (QuadElt.trace (rOf y) ζ) ^ 2 := sq_nonneg _
    have hterm : ((y : ℤ) - 1) * (3 * (y : ℤ) + 1)
        ≤ ((y : ℤ) - 1) * (3 * (y : ℤ) + 1) * ζ.y ^ 2 := by
      simpa only [mul_one] using
        mul_le_mul_of_nonneg_left hy2 (mul_nonneg (by omega) (by omega))
    have hgt : 4 * ((y : ℤ) - 1) < ((y : ℤ) - 1) * (3 * (y : ℤ) + 1) := by
      have h1 : (4 : ℤ) < 3 * (y : ℤ) + 1 := by omega
      have h2 := mul_lt_mul_of_pos_left h1 (by omega : (0 : ℤ) < (y : ℤ) - 1)
      linarith
    linarith
  have hsq : (y : ℤ) - 1 = ζ.x ^ 2 := by
    dsimp [QuadElt.norm] at hN
    rw [hy0] at hN
    linear_combination -hN
  exact h2_sub_one_not_sq hy ht hsol ζ.x hsq

/-! ## 2. H2 Prime Dichotomy, Aligned Collapse & All Prime Powers `y =
p^e ≥ 2` -/

theorem h2_gamma_split_at_prime {y x t p e : ℕ} (hp : Nat.Prime p)
    (he : 1 ≤ e) (hpe : p ^ e ∣ y)
    (hsol : ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1)
        = 4 * (y : ℤ) ^ (2 * t))
    {c : ℤ} (hpoly : (p : ℤ) ^ (e * (2 * t)) ∣ polyA y c)
    (hcongr : (p : ℤ) ∣ c - root0 y) :
    (p : ℤ) ^ (e * (2 * t)) ∣ phi c (gammaElt y x) ∨
    (p : ℤ) ^ (e * (2 * t)) ∣ phi (conjRoot y c) (gammaElt y x) := by
  have hpy : p ∣ y := dvd_trans (dvd_pow_self p (by omega)) hpe
  have hcop : IsCoprime (p : ℤ) (polyDerivA y c) :=
    isCoprime_of_dvd_sub (isCoprime_dvd_polyDerivA_root0 hpy) (polyDerivA_sub_dvd y hcongr)
  have hndvd : ¬ ((p : ℤ) ∣ polyDerivA y c * (gammaElt y x).y) := by
    rw [gammaElt_y, mul_one]
    exact not_dvd_of_isCoprime_prime hp hcop
  have hnorm : (p : ℤ) ^ (e * (2 * t)) ∣ QuadElt.norm (rOf y) (sOf y) (gammaElt y x) := by
    rw [norm_gammaElt_h2 hsol]
    have hpeZ : (p : ℤ) ^ e ∣ (y : ℤ) := by exact_mod_cast hpe
    have hpow : (p : ℤ) ^ (e * (2 * t)) ∣ (y : ℤ) ^ (2 * t) := by
      rw [pow_mul]; exact pow_dvd_pow_of_dvd hpeZ (2 * t)
    exact dvd_mul_of_dvd_right hpow _
  exact prime_pow_split_of_norm hp hnorm hpoly hndvd

/-- Core aligned collapse for H2: `y^(2t) ∣ phi C γ` (`N(γ) =
(y-1)*y^(2t)`) is impossible. -/
theorem h2_aligned_impossible_core {y x t : ℕ} (hy : 2 ≤ y) (ht : 2 ≤ t)
    (hsol : ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1)
        = 4 * (y : ℤ) ^ (2 * t))
    {γ : QuadElt} {C : ℤ}
    (hN : QuadElt.norm (rOf y) (sOf y) γ = ((y : ℤ) - 1) * (y : ℤ) ^ (2 * t))
    (hpoly : (y : ℤ) ^ (2 * t) ∣ polyA y C)
    (hcongr : (y : ℤ) ∣ C - root0 y)
    (hphi : (y : ℤ) ^ (2 * t) ∣ phi C γ) : False := by
  have hy0 : (y : ℤ) ≠ 0 := by omega
  have hy2t0 : (y : ℤ) ^ (2 * t) ≠ 0 := pow_ne_zero (2 * t) hy0
  set P := QuadElt.mul (rOf y) (sOf y) γ (powElt (rOf y) (sOf y) (alphaElt y) t)
  have hP_pos : (y : ℤ) ^ (2 * t) ∣ phi C P := dvd_phi_mul_left hpoly hphi _
  have hP_neg : (y : ℤ) ^ (2 * t) ∣ phi (conjRoot y C) P := by
    have hpoly2 : (y : ℤ) ^ 2 ∣ polyA y C :=
      dvd_trans (pow_dvd_pow (y : ℤ) (by omega : 2 ≤ 2 * t)) hpoly
    have hα := dvd_phi_conj_alphaElt_of_sq (dvd_refl y) hpoly2 hcongr
    have hpoly_bar : ((y : ℤ) ^ 2) ^ t ∣ polyA y (conjRoot y C) := by
      rw [polyA_conjRoot, ← pow_mul]; exact hpoly
    have hpow : (y : ℤ) ^ (2 * t)
        ∣ phi (conjRoot y C) (powElt (rOf y) (sOf y) (alphaElt y) t) := by
      rw [pow_mul]; exact dvd_phi_pow_of_dvd t hpoly_bar hα
    exact dvd_phi_mul_right (by rwa [← pow_mul] at hpoly_bar) γ hpow
  obtain ⟨η, hη⟩ := dvd_of_phi_both hP_pos hP_neg
    (isCoprime_pow_polyDerivA (dvd_refl y) hcongr (2 * t))
  have hη_norm : QuadElt.norm (rOf y) (sOf y) η = (y : ℤ) - 1 := by
    have h1 := congrArg (QuadElt.norm (rOf y) (sOf y)) hη
    dsimp only [P] at h1
    rw [QuadElt.norm_mul, hN, norm_powElt, norm_alphaElt, QuadElt.norm_smul] at h1
    have hp : (y : ℤ) ^ (2 * t) * ((y : ℤ) ^ 2) ^ t = ((y : ℤ) ^ (2 * t)) ^ 2 := by
      rw [← pow_mul, ← pow_mul, ← pow_add]; congr 1; omega
    have h2 : ((y : ℤ) ^ (2 * t)) ^ 2 * QuadElt.norm (rOf y) (sOf y) η
        = ((y : ℤ) ^ (2 * t)) ^ 2 * ((y : ℤ) - 1) := by
      linear_combination -h1 + ((y : ℤ) - 1) * hp
    exact mul_left_cancel₀ (pow_ne_zero 2 hy2t0) h2
  exact h2_no_elem_norm_sub_one hy ht hsol hη_norm

/-- Unconditional H2 closure for EVERY prime power `y = p^e ≥ 2` (all
`y = 2^e`, no Ramanujan–Nagell). -/
theorem h2_prime_power_impossible {y x t p e : ℕ} (hy : 2 ≤ y) (ht : 2 ≤ t)
    (hp : Nat.Prime p) (he : 1 ≤ e) (hype : y = p ^ e)
    (hsol : ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1)
        = 4 * (y : ℤ) ^ (2 * t)) : False := by
  obtain ⟨C, hpoly, hcongr⟩ := hensel_lift (dvd_refl y) (2 * t)
  have hpy : p ∣ y := by rw [hype]; exact dvd_pow_self p (by omega)
  have hpe_y : p ^ e ∣ y := by rw [hype]
  have hyZ : (y : ℤ) = (p : ℤ) ^ e := by exact_mod_cast hype
  have hpoly_p : (p : ℤ) ^ (e * (2 * t)) ∣ polyA y C := by rwa [hyZ, ← pow_mul] at hpoly
  have hcongr_p : (p : ℤ) ∣ C - root0 y :=
    dvd_trans (by exact_mod_cast hpy : (p : ℤ) ∣ (y : ℤ)) hcongr
  rcases h2_gamma_split_at_prime hp he hpe_y hsol hpoly_p hcongr_p with hpos | hneg
  · have hpos_y : (y : ℤ) ^ (2 * t) ∣ phi C (gammaElt y x) := by rwa [hyZ, ← pow_mul]
    exact h2_aligned_impossible_core hy ht hsol (norm_gammaElt_h2 hsol) hpoly hcongr hpos_y
  · have hneg_y : (y : ℤ) ^ (2 * t) ∣ phi C (QuadElt.conj (rOf y) (gammaElt y x)) := by
      rw [phi_conj]; rwa [hyZ, ← pow_mul]
    have hNc : QuadElt.norm (rOf y) (sOf y) (QuadElt.conj (rOf y) (gammaElt y x))
        = ((y : ℤ) - 1) * (y : ℤ) ^ (2 * t) := by
      rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol
    exact h2_aligned_impossible_core hy ht hsol hNc hpoly hcongr hneg_y

/-! ## 3. Non-aligned split `η`, ramified squaring `ρ = η^2 / (y -
1)`, and Zero-Gauss Rule A -/

private theorem polyA_half_even {y : ℕ} (he : Even y) :
    ((y : ℤ) - 1) ∣ polyA y ((y / 2 : ℕ) : ℤ) := by
  obtain ⟨m, rfl⟩ := he
  have he' : Even (m + m) := ⟨m, rfl⟩
  have hhalf : (m + m) / 2 = m := by omega
  have hr : rOf (m + m) = 1 := by simp [rOf, he']
  have hs : sOf (m + m) = ((m : ℤ) * (3 * (m : ℤ) - 1)) := by
    simp only [sOf, ite_eq_left he']
    have hmul : ((m + m : ℕ) : ℤ) * (3 * ((m + m : ℕ) : ℤ) - 2) = 4 * ((m : ℤ) * (3 * (m : ℤ) - 1)) := by
      push_cast; ring
    rw [hmul, Int.mul_ediv_cancel_left _ (by norm_num)]
  rw [polyA, hhalf, hr, hs]
  refine ⟨2 * (m : ℤ), ?_⟩
  push_cast; ring

private theorem sq_dvd_sub_one_of_phi_half {y : ℕ} (he : Even y) {η : QuadElt}
    (hphi : ((y : ℤ) - 1) ∣ phi ((y / 2 : ℕ) : ℤ) η) :
    ∃ ρ : QuadElt, QuadElt.mul (rOf y) (sOf y) η η = QuadElt.smul ((y : ℤ) - 1) ρ := by
  obtain ⟨m, rfl⟩ := he
  have he' : Even (m + m) := ⟨m, rfl⟩
  have hhalf : (m + m) / 2 = m := by omega
  have hr : rOf (m + m) = 1 := by simp [rOf, he']
  have hs : sOf (m + m) = (m : ℤ) * (3 * (m : ℤ) - 1) := by
    simp only [sOf, ite_eq_left he']
    have hmul : ((m + m : ℕ) : ℤ) * (3 * ((m + m : ℕ) : ℤ) - 2) = 4 * ((m : ℤ) * (3 * (m : ℤ) - 1)) := by
      push_cast; ring
    rw [hmul, Int.mul_ediv_cancel_left _ (by norm_num)]
  rw [hhalf] at hphi
  obtain ⟨q, hq⟩ := hphi
  dsimp [phi] at hq
  have hx : η.x = (2 * (m : ℤ) - 1) * q - (m : ℤ) * η.y := by
    push_cast at hq; linear_combination hq
  refine ⟨⟨(2 * (m : ℤ) - 1) * q ^ 2 - 2 * (m : ℤ) * q * η.y - (m : ℤ) * η.y ^ 2,
           2 * q * η.y - η.y ^ 2⟩, ?_⟩
  rw [hr, hs]
  apply QuadElt.ext
  · dsimp [QuadElt.mul, QuadElt.smul]
    push_cast; rw [hx]; ring
  · dsimp [QuadElt.mul, QuadElt.smul]
    push_cast; rw [hx]; ring

private theorem dvd_phi_half_gammaElt {y x : ℕ} (he : Even y) :
    ((y : ℤ) - 1) ∣ phi ((y / 2 : ℕ) : ℤ) (gammaElt y x) := by
  obtain ⟨m, rfl⟩ := he
  have he' : Even (m + m) := ⟨m, rfl⟩
  have hr : rOf (m + m) = 1 := by simp [rOf, he']
  have htr := trace_gammaElt (m + m) x
  have hy := gammaElt_y (m + m) x
  rw [hr] at htr
  dsimp [QuadElt.trace] at htr
  rw [hy] at htr
  refine ⟨(x : ℤ) + 1, ?_⟩
  have hhalf : (m + m) / 2 = m := by omega
  rw [hhalf]
  dsimp [phi]
  rw [hy]
  push_cast at htr ⊢
  linarith

private theorem dvd_phi_half_conj_gammaElt {y x : ℕ} (he : Even y) :
    ((y : ℤ) - 1) ∣ phi ((y / 2 : ℕ) : ℤ) (QuadElt.conj (rOf y) (gammaElt y x)) := by
  obtain ⟨m, rfl⟩ := he
  have he' : Even (m + m) := ⟨m, rfl⟩
  have hr : rOf (m + m) = 1 := by simp [rOf, he']
  have htr := trace_gammaElt (m + m) x
  have hy := gammaElt_y (m + m) x
  rw [hr] at htr ⊢
  dsimp [QuadElt.trace] at htr
  rw [hy] at htr
  refine ⟨(x : ℤ), ?_⟩
  have hhalf : (m + m) / 2 = m := by omega
  rw [hhalf]
  dsimp [phi, QuadElt.conj]
  rw [hy]
  push_cast at htr ⊢
  linarith

/-- On any non-aligned H2 split `y = A * B` (`Even y`), build `η` (`N
= (y-1)*A^(4t)`)
    and `ρ = η^2 / (y - 1)` (`N = A^(8t)`). -/
theorem h2_exists_eta_rho_of_split {y t A B : ℕ} (hy : 2 ≤ y) (he : Even y)
    (hAB : y = A * B) (hcopAB : Nat.Coprime A B) {γ : QuadElt} {CA CB : ℤ}
    (hN : QuadElt.norm (rOf y) (sOf y) γ = ((y : ℤ) - 1) * (y : ℤ) ^ (2 * t))
    (hR : ((y : ℤ) - 1) ∣ phi ((y / 2 : ℕ) : ℤ) γ)
    (hCA_poly : (A : ℤ) ^ (8 * t) ∣ polyA y CA) (hCA_congr : (A : ℤ) ∣ CA - root0 y)
    (hCB_poly : (B : ℤ) ^ (2 * t) ∣ polyA y CB) (hCB_congr : (B : ℤ) ∣ CB - root0 y)
    (hA : (A : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (B : ℤ) ^ (2 * t) ∣ phi (conjRoot y CB) γ) :
    ∃ η ρ : QuadElt,
      QuadElt.norm (rOf y) (sOf y) η = ((y : ℤ) - 1) * (A : ℤ) ^ (4 * t) ∧
      (A : ℤ) ^ (4 * t) ∣ phi CA η ∧
      QuadElt.norm (rOf y) (sOf y) ρ = (A : ℤ) ^ (8 * t) ∧
      (A : ℤ) ^ (8 * t) ∣ phi CA ρ := by
  have hAa : A ∣ y := ⟨B, hAB⟩
  have hBa : B ∣ y := ⟨A, by rw [hAB, Nat.mul_comm]⟩
  have hB0 : (B : ℤ) ≠ 0 := by
    intro h0; have : B = 0 := by exact_mod_cast h0
    rw [this, Nat.mul_zero] at hAB; omega
  have hy10 : (y : ℤ) - 1 ≠ 0 := by omega
  have hyZ : (y : ℤ) = (A : ℤ) * (B : ℤ) := by exact_mod_cast hAB
  have hcopAB_Z : IsCoprime (A : ℤ) (B : ℤ) := hcopAB.isCoprime
  -- Step 1: B^(2t) divides W = γ * ᾱ_y^t, giving η.
  set W := QuadElt.mul (rOf y) (sOf y) γ (powElt (rOf y) (sOf y) (alphaBar y) t)
  have hW_B_neg : (B : ℤ) ^ (2 * t) ∣ phi (conjRoot y CB) W :=
    dvd_phi_mul_left (by rwa [polyA_conjRoot]) hB _
  have hW_B_pos : (B : ℤ) ^ (2 * t) ∣ phi CB W := by
    cases t with
    | zero => rw [Nat.mul_zero, pow_zero]; exact one_dvd _
    | succ t' =>
      have hpolyB2 : (B : ℤ) ^ 2 ∣ polyA y CB :=
        dvd_trans (pow_dvd_pow (B : ℤ) (by omega : 2 ≤ 2 * (t' + 1))) hCB_poly
      have hαB := dvd_phi_alphaBar_of_sq hBa hpolyB2 hCB_congr
      have hpoly_pow : ((B : ℤ) ^ 2) ^ (t' + 1) ∣ polyA y CB := by
        rw [← pow_mul]; exact hCB_poly
      have hpow : (B : ℤ) ^ (2 * (t' + 1))
          ∣ phi CB (powElt (rOf y) (sOf y) (alphaBar y) (t' + 1)) := by
        rw [pow_mul]; exact dvd_phi_pow_of_dvd (t' + 1) hpoly_pow hαB
      exact dvd_phi_mul_right hCB_poly γ hpow
  obtain ⟨η, hη⟩ := dvd_of_phi_both hW_B_pos hW_B_neg
    (isCoprime_pow_polyDerivA hBa hCB_congr (2 * t))
  -- Step 2: Norm and φ-divisibilities of η.
  have hη_norm : QuadElt.norm (rOf y) (sOf y) η = ((y : ℤ) - 1) * (A : ℤ) ^ (4 * t) := by
    have h1 := congrArg (QuadElt.norm (rOf y) (sOf y)) hη
    dsimp only [W] at h1
    rw [QuadElt.norm_mul, hN, norm_powElt, (gamma_identities y 0).2.1,
        QuadElt.norm_smul, hyZ, mul_pow, mul_pow] at h1
    have hpA : (A : ℤ) ^ (2 * t) * ((A : ℤ) ^ 2) ^ t = (A : ℤ) ^ (4 * t) := by
      rw [← pow_mul, ← pow_add]; congr 1; omega
    have hpB : (B : ℤ) ^ (2 * t) * ((B : ℤ) ^ 2) ^ t = ((B : ℤ) ^ (2 * t)) ^ 2 := by
      rw [← pow_mul, ← pow_mul, ← pow_add]; congr 1; omega
    have hmp : ((A : ℤ) ^ 2 * (B : ℤ) ^ 2) ^ t = ((A : ℤ) ^ 2) ^ t * ((B : ℤ) ^ 2) ^ t :=
      mul_pow _ _ _
    have h2 : ((B : ℤ) ^ (2 * t)) ^ 2 * QuadElt.norm (rOf y) (sOf y) η
        = ((B : ℤ) ^ (2 * t)) ^ 2 * (((y : ℤ) - 1) * (A : ℤ) ^ (4 * t)) := by
      rw [hyZ]
      linear_combination -h1 + ((A : ℤ) * (B : ℤ) - 1) * ((A : ℤ) ^ (2 * t) * (B : ℤ) ^ (2 * t)) * hmp
        + ((A : ℤ) * (B : ℤ) - 1) * ((B : ℤ) ^ (2 * t)) ^ 2 * hpA
        + ((A : ℤ) * (B : ℤ) - 1) * ((A : ℤ) ^ (2 * t) * ((A : ℤ) ^ 2) ^ t) * hpB
    exact mul_left_cancel₀ (pow_ne_zero 2 (pow_ne_zero _ hB0)) h2
  have hη_A : (A : ℤ) ^ (4 * t) ∣ phi CA η := by
    have hW_A : (A : ℤ) ^ (4 * t) ∣ phi CA W := by
      cases t with
      | zero => rw [Nat.mul_zero, pow_zero]; exact one_dvd _
      | succ t' =>
        have hpolyA2 : (A : ℤ) ^ 2 ∣ polyA y CA :=
          dvd_trans (pow_dvd_pow (A : ℤ) (by omega : 2 ≤ 8 * (t' + 1))) hCA_poly
        have hαA := dvd_phi_alphaBar_of_sq hAa hpolyA2 hCA_congr
        have hpoly_pow : ((A : ℤ) ^ 2) ^ (t' + 1) ∣ polyA y CA := by
          rw [← pow_mul]
          exact dvd_trans (pow_dvd_pow (A : ℤ) (by omega : 2 * (t' + 1) ≤ 8 * (t' + 1))) hCA_poly
        have hpow : (A : ℤ) ^ (2 * (t' + 1))
            ∣ phi CA (powElt (rOf y) (sOf y) (alphaBar y) (t' + 1)) := by
          rw [pow_mul]; exact dvd_phi_pow_of_dvd (t' + 1) hpoly_pow hαA
        have hpoly4t : (A : ℤ) ^ (2 * (t' + 1)) * (A : ℤ) ^ (2 * (t' + 1)) ∣ polyA y CA := by
          rw [← pow_add]
          exact dvd_trans (pow_dvd_pow (A : ℤ) (by omega)) hCA_poly
        rw [show 4 * (t' + 1) = 2 * (t' + 1) + 2 * (t' + 1) by omega, pow_add]
        exact dvd_phi_mul_of_dvd hpoly4t hA hpow
    rw [hη, phi_smul] at hW_A
    exact dvd_of_isCoprime_mul_left (hcopAB_Z.pow_left.pow_right) hW_A
  have hη_R : ((y : ℤ) - 1) ∣ phi ((y / 2 : ℕ) : ℤ) η := by
    have hW_R : ((y : ℤ) - 1) ∣ phi ((y / 2 : ℕ) : ℤ) W :=
      dvd_phi_mul_left (polyA_half_even he) hR _
    rw [hη, phi_smul] at hW_R
    exact dvd_of_isCoprime_mul_left (isCoprime_sub_one_of_dvd hBa).pow_right hW_R
  -- Step 3: Square η and divide out (y - 1) to obtain ρ.
  obtain ⟨ρ, hρ⟩ := sq_dvd_sub_one_of_phi_half he hη_R
  have hρ_norm : QuadElt.norm (rOf y) (sOf y) ρ = (A : ℤ) ^ (8 * t) := by
    have h1 := congrArg (QuadElt.norm (rOf y) (sOf y)) hρ
    rw [QuadElt.norm_mul, hη_norm, QuadElt.norm_smul] at h1
    have hp : (A : ℤ) ^ (4 * t) * (A : ℤ) ^ (4 * t) = (A : ℤ) ^ (8 * t) := by
      rw [← pow_add]; congr 1; omega
    have h2 : ((y : ℤ) - 1) ^ 2 * QuadElt.norm (rOf y) (sOf y) ρ
        = ((y : ℤ) - 1) ^ 2 * (A : ℤ) ^ (8 * t) := by
      linear_combination -h1 + ((y : ℤ) - 1) ^ 2 * hp
    exact mul_left_cancel₀ (pow_ne_zero 2 hy10) h2
  have hρ_A : (A : ℤ) ^ (8 * t) ∣ phi CA ρ := by
    have hη2_A : (A : ℤ) ^ (8 * t) ∣ phi CA (QuadElt.mul (rOf y) (sOf y) η η) := by
      rw [show 8 * t = 4 * t + 4 * t by omega, pow_add]
      exact dvd_phi_mul_of_dvd (by rw [← pow_add, show 4 * t + 4 * t = 8 * t by omega]; exact hCA_poly)
        hη_A hη_A
    rw [hρ, phi_smul] at hη2_A
    exact dvd_of_isCoprime_mul_left (isCoprime_sub_one_of_dvd hAa).symm.pow_left hη2_A
  exact ⟨η, ρ, hη_norm, hη_A, hρ_norm, hρ_A⟩

/-- Core H2 Rule A kill (ZERO Gauss reduction): any generator `ψ0 ∈
modIdeal y (A^d) Cd`
    of norm `A^d` with `¬ (8 ∣ d)` kills the split for ALL `t ≥ 2`. -/
theorem h2_ruleA_kill_core {y x t A B d : ℕ} (hy : 2 ≤ y) (ht : 2 ≤ t) (he : Even y)
    (hAB : y = A * B) (hcopAB : Nat.Coprime A B) (hA : 1 ≤ A) (hd : 1 ≤ d) (hd8 : ¬ (8 ∣ d))
    (hsol : ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1)
        = 4 * (y : ℤ) ^ (2 * t))
    {γ ψ0 : QuadElt} {CA CB Cd : ℤ}
    (hN : QuadElt.norm (rOf y) (sOf y) γ = ((y : ℤ) - 1) * (y : ℤ) ^ (2 * t))
    (hR : ((y : ℤ) - 1) ∣ phi ((y / 2 : ℕ) : ℤ) γ)
    (hCA_poly : (A : ℤ) ^ (2 * t) ∣ polyA y CA) (hCA_congr : (A : ℤ) ∣ CA - root0 y)
    (hCB_poly : (B : ℤ) ^ (2 * t) ∣ polyA y CB) (hCB_congr : (B : ℤ) ∣ CB - root0 y)
    (hA_mem : (A : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB_mem : (B : ℤ) ^ (2 * t) ∣ phi (conjRoot y CB) γ)
    (hCd_poly : (A : ℤ) ^ d ∣ polyA y Cd) (hCd_congr : (A : ℤ) ∣ Cd - root0 y)
    (hψ0_norm : QuadElt.norm (rOf y) (sOf y) ψ0 = (A : ℤ) ^ d)
    (hψ0_mem : (A : ℤ) ^ d ∣ phi Cd ψ0) : False := by
  have hAa : A ∣ y := ⟨B, hAB⟩
  have hA0 : (A : ℤ) ≠ 0 := by omega
  -- Upgrade CA to precision 8*t and build η, ρ.
  obtain ⟨CA', hCA'_poly, hCA'_congr⟩ := hensel_lift hAa (8 * t)
  have hCA'_CA : (A : ℤ) ^ (2 * t) ∣ CA' - CA :=
    hensel_unique hAa
      (dvd_trans (pow_dvd_pow (A : ℤ) (by omega : 2 * t ≤ 8 * t)) hCA'_poly)
      hCA_poly hCA'_congr hCA_congr
  have hA' : (A : ℤ) ^ (2 * t) ∣ phi CA' γ := (dvd_phi_iff_of_congr hCA'_CA γ).mpr hA_mem
  obtain ⟨η, ρ, hη_norm, hη_A, hρ_norm, hρ_A⟩ :=
    h2_exists_eta_rho_of_split hy he hAB hcopAB hN hR hCA'_poly hCA'_congr hCB_poly hCB_congr hA' hB_mem
  -- Because 8 ∤ d, gcd(8*t, d) ∣ 4*t, so Bézout yields xb ≥ 1, yb with xb * (8*t) = yb * d + 4*t.
  have hgcd_dvd : Nat.gcd (8 * t) d ∣ 4 * t := by
    obtain ⟨k, hk⟩ := Nat.gcd_dvd_left (8 * t) d
    by_cases h2 : 2 ∣ k
    · obtain ⟨k', rfl⟩ := h2
      exact ⟨k', by linarith⟩
    · have hcop : Nat.Coprime 8 k := by
        have hcop2 : Nat.Coprime 2 k := Nat.prime_two.coprime_iff_not_dvd.mpr h2
        simpa [show (8 : ℕ) = 2 ^ 3 by norm_num] using hcop2.pow_left 3
      have h8g : 8 ∣ Nat.gcd (8 * t) d := hcop.dvd_of_dvd_mul_right ⟨t, by linarith⟩
      exact False.elim (hd8 (dvd_trans h8g (Nat.gcd_dvd_right (8 * t) d)))
  obtain ⟨xb, yb, hxb1, hbez⟩ := exists_nat_bezout (by omega : 0 < 8 * t) (by omega : 0 < d)
    (by omega : 1 ≤ 4 * t) hgcd_dvd
  -- High-precision Hensel lift C to modulus A^(xb * (8 * t)).
  obtain ⟨C, hC_poly, hC_congr⟩ := hensel_lift hAa (xb * (8 * t))
  have hle_8t : 8 * t ≤ xb * (8 * t) := Nat.le_mul_of_pos_left (8 * t) (by omega)
  have hle_ybd : yb * d ≤ xb * (8 * t) := by omega
  have hC_CA' : (A : ℤ) ^ (8 * t) ∣ C - CA' :=
    hensel_unique hAa (dvd_trans (pow_dvd_pow (A : ℤ) hle_8t) hC_poly) hCA'_poly hC_congr hCA'_congr
  have hρ_C : (A : ℤ) ^ (8 * t) ∣ phi C ρ := (dvd_phi_iff_of_congr hC_CA' ρ).mpr hρ_A
  have hρx : (A : ℤ) ^ (xb * (8 * t)) ∣ phi C (powElt (rOf y) (sOf y) ρ xb) := by
    have hpoly_x : ((A : ℤ) ^ (8 * t)) ^ xb ∣ polyA y C := by
      rw [← pow_mul, mul_comm]; exact hC_poly
    rw [mul_comm xb (8 * t), pow_mul]
    exact dvd_phi_pow_of_dvd xb hpoly_x hρ_C
  have hψy : (A : ℤ) ^ (yb * d)
      ∣ phi (conjRoot y C) (powElt (rOf y) (sOf y) (QuadElt.conj (rOf y) ψ0) yb) := by
    cases yb with
    | zero => rw [Nat.zero_mul, pow_zero]; exact one_dvd _
    | succ yb' =>
      have hle_d : d ≤ xb * (8 * t) := by
        have : d ≤ (yb' + 1) * d := Nat.le_mul_of_pos_left d (by omega)
        omega
      have hC_Cd : (A : ℤ) ^ d ∣ C - Cd :=
        hensel_unique hAa (dvd_trans (pow_dvd_pow (A : ℤ) hle_d) hC_poly) hCd_poly hC_congr hCd_congr
      have hψ0_C : (A : ℤ) ^ d ∣ phi (conjRoot y C) (QuadElt.conj (rOf y) ψ0) := by
        rw [phi_conj, show rOf y - conjRoot y C = C by dsimp [conjRoot]; ring]
        exact (dvd_phi_iff_of_congr hC_Cd ψ0).mpr hψ0_mem
      have hpoly_y : ((A : ℤ) ^ d) ^ (yb' + 1) ∣ polyA y (conjRoot y C) := by
        rw [polyA_conjRoot, ← pow_mul, mul_comm]
        exact dvd_trans (pow_dvd_pow (A : ℤ) hle_ybd) hC_poly
      rw [mul_comm (yb' + 1) d, pow_mul]
      exact dvd_phi_pow_of_dvd (yb' + 1) hpoly_y hψ0_C
  -- Divide A^(yb * d) out of ρ^xb * conj(ψ0)^yb to get ξ of norm A^(4*t).
  set W := QuadElt.mul (rOf y) (sOf y)
    (powElt (rOf y) (sOf y) ρ xb) (powElt (rOf y) (sOf y) (QuadElt.conj (rOf y) ψ0) yb)
  have hW_pos : (A : ℤ) ^ (xb * (8 * t)) ∣ phi C W := dvd_phi_mul_left hC_poly hρx _
  have hW_pos_yb : (A : ℤ) ^ (yb * d) ∣ phi C W :=
    dvd_trans (pow_dvd_pow (A : ℤ) hle_ybd) hW_pos
  have hW_neg_yb : (A : ℤ) ^ (yb * d) ∣ phi (conjRoot y C) W :=
    dvd_phi_mul_right (by rw [polyA_conjRoot]; exact dvd_trans (pow_dvd_pow (A : ℤ) hle_ybd) hC_poly) _ hψy
  obtain ⟨ξ, hξ⟩ := dvd_of_phi_both hW_pos_yb hW_neg_yb
    (isCoprime_pow_polyDerivA hAa hC_congr (yb * d))
  have hξ_norm : QuadElt.norm (rOf y) (sOf y) ξ = (A : ℤ) ^ (4 * t) := by
    have h1 := congrArg (QuadElt.norm (rOf y) (sOf y)) hξ
    dsimp only [W] at h1
    rw [QuadElt.norm_mul, norm_powElt, norm_powElt, QuadElt.norm_conj,
        hρ_norm, hψ0_norm, QuadElt.norm_smul] at h1
    have hp : ((A : ℤ) ^ (8 * t)) ^ xb * ((A : ℤ) ^ d) ^ yb
        = ((A : ℤ) ^ (yb * d)) ^ 2 * (A : ℤ) ^ (4 * t) := by
      rw [← pow_mul, ← pow_mul, ← pow_mul, ← pow_add, ← pow_add]
      congr 1; linear_combination hbez
    have h2 : ((A : ℤ) ^ (yb * d)) ^ 2 * QuadElt.norm (rOf y) (sOf y) ξ
        = ((A : ℤ) ^ (yb * d)) ^ 2 * (A : ℤ) ^ (4 * t) := by
      linear_combination -h1 + hp
    exact mul_left_cancel₀ (pow_ne_zero 2 (pow_ne_zero _ hA0)) h2
  have hξ_A : (A : ℤ) ^ (4 * t) ∣ phi C ξ := by
    have hexp : (A : ℤ) ^ (xb * (8 * t)) = (A : ℤ) ^ (yb * d) * (A : ℤ) ^ (4 * t) := by
      rw [← pow_add, hbez]
    rw [hξ, hexp] at hW_pos
    exact dvd_phi_cancel_smul (pow_ne_zero _ hA0) hW_pos
  -- Divide A^(4*t) out of η * conj(ξ) to obtain ζ of norm y - 1 ⟹ contradiction!
  have hη_C : (A : ℤ) ^ (4 * t) ∣ phi C η :=
    (dvd_phi_iff_of_congr (dvd_trans (pow_dvd_pow (A : ℤ) (by omega : 4 * t ≤ 8 * t)) hC_CA') η).mpr hη_A
  set Z := QuadElt.mul (rOf y) (sOf y) η (QuadElt.conj (rOf y) ξ)
  have hpoly4t : (A : ℤ) ^ (4 * t) ∣ polyA y C :=
    dvd_trans (pow_dvd_pow (A : ℤ) (by omega : 4 * t ≤ xb * (8 * t))) hC_poly
  have hZ_pos : (A : ℤ) ^ (4 * t) ∣ phi C Z := dvd_phi_mul_left hpoly4t hη_C _
  have hZ_neg : (A : ℤ) ^ (4 * t) ∣ phi (conjRoot y C) Z := by
    have hξbar : (A : ℤ) ^ (4 * t) ∣ phi (conjRoot y C) (QuadElt.conj (rOf y) ξ) := by
      rw [phi_conj, show rOf y - conjRoot y C = C by dsimp [conjRoot]; ring]; exact hξ_A
    exact dvd_phi_mul_right (by rwa [polyA_conjRoot]) η hξbar
  obtain ⟨ζ, hζ⟩ := dvd_of_phi_both hZ_pos hZ_neg
    (isCoprime_pow_polyDerivA hAa hC_congr (4 * t))
  have hζ_norm : QuadElt.norm (rOf y) (sOf y) ζ = (y : ℤ) - 1 := by
    have h1 := congrArg (QuadElt.norm (rOf y) (sOf y)) hζ
    dsimp only [Z] at h1
    rw [QuadElt.norm_mul, hη_norm, QuadElt.norm_conj, hξ_norm, QuadElt.norm_smul] at h1
    have h2 : ((A : ℤ) ^ (4 * t)) ^ 2 * QuadElt.norm (rOf y) (sOf y) ζ
        = ((A : ℤ) ^ (4 * t)) ^ 2 * ((y : ℤ) - 1) := by
      linear_combination -h1
    exact mul_left_cancel₀ (pow_ne_zero 2 (pow_ne_zero _ hA0)) h2
  exact h2_no_elem_norm_sub_one hy ht hsol hζ_norm

/-- H2 Rule A kill (`A+`, `B-` orientation on `γ_u`). -/
theorem h2_ruleA_kill_pos {y x t A B d : ℕ} (hy : 2 ≤ y) (ht : 2 ≤ t) (he : Even y)
    (hAB : y = A * B) (hcopAB : Nat.Coprime A B) (hA : 1 ≤ A) (hd : 1 ≤ d) (hd8 : ¬ (8 ∣ d))
    (hsol : ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1)
        = 4 * (y : ℤ) ^ (2 * t))
    {ψ0 : QuadElt} {CA CB Cd : ℤ}
    (hCA_poly : (A : ℤ) ^ (2 * t) ∣ polyA y CA) (hCA_congr : (A : ℤ) ∣ CA - root0 y)
    (hCB_poly : (B : ℤ) ^ (2 * t) ∣ polyA y CB) (hCB_congr : (B : ℤ) ∣ CB - root0 y)
    (hA_mem : (A : ℤ) ^ (2 * t) ∣ phi CA (gammaElt y x))
    (hB_mem : (B : ℤ) ^ (2 * t) ∣ phi (conjRoot y CB) (gammaElt y x))
    (hCd_poly : (A : ℤ) ^ d ∣ polyA y Cd) (hCd_congr : (A : ℤ) ∣ Cd - root0 y)
    (hψ0_norm : QuadElt.norm (rOf y) (sOf y) ψ0 = (A : ℤ) ^ d)
    (hψ0_mem : (A : ℤ) ^ d ∣ phi Cd ψ0) : False :=
  h2_ruleA_kill_core hy ht he hAB hcopAB hA hd hd8 hsol
    (norm_gammaElt_h2 hsol) (dvd_phi_half_gammaElt he)
    hCA_poly hCA_congr hCB_poly hCB_congr hA_mem hB_mem
    hCd_poly hCd_congr hψ0_norm hψ0_mem

/-- H2 Rule A kill (`A-`, `B+` orientation on `γ_u`, reusing the exact
same single `ψ0`). -/
theorem h2_ruleA_kill_neg {y x t A B d : ℕ} (hy : 2 ≤ y) (ht : 2 ≤ t) (he : Even y)
    (hAB : y = A * B) (hcopAB : Nat.Coprime A B) (hA : 1 ≤ A) (hd : 1 ≤ d) (hd8 : ¬ (8 ∣ d))
    (hsol : ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1)
        = 4 * (y : ℤ) ^ (2 * t))
    {ψ0 : QuadElt} {CA CB Cd : ℤ}
    (hCA_poly : (A : ℤ) ^ (2 * t) ∣ polyA y CA) (hCA_congr : (A : ℤ) ∣ CA - root0 y)
    (hCB_poly : (B : ℤ) ^ (2 * t) ∣ polyA y CB) (hCB_congr : (B : ℤ) ∣ CB - root0 y)
    (hA_mem : (A : ℤ) ^ (2 * t) ∣ phi (conjRoot y CA) (gammaElt y x))
    (hB_mem : (B : ℤ) ^ (2 * t) ∣ phi CB (gammaElt y x))
    (hCd_poly : (A : ℤ) ^ d ∣ polyA y Cd) (hCd_congr : (A : ℤ) ∣ Cd - root0 y)
    (hψ0_norm : QuadElt.norm (rOf y) (sOf y) ψ0 = (A : ℤ) ^ d)
    (hψ0_mem : (A : ℤ) ^ d ∣ phi Cd ψ0) : False := by
  have hNc : QuadElt.norm (rOf y) (sOf y) (QuadElt.conj (rOf y) (gammaElt y x))
      = ((y : ℤ) - 1) * (y : ℤ) ^ (2 * t) := by
    rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol
  have hA' : (A : ℤ) ^ (2 * t) ∣ phi CA (QuadElt.conj (rOf y) (gammaElt y x)) := by
    rw [phi_conj]; exact hA_mem
  have hB' : (B : ℤ) ^ (2 * t)
      ∣ phi (conjRoot y CB) (QuadElt.conj (rOf y) (gammaElt y x)) := by
    rw [phi_conj, show rOf y - conjRoot y CB = CB by dsimp [conjRoot]; ring]; exact hB_mem
  exact h2_ruleA_kill_core hy ht he hAB hcopAB hA hd hd8 hsol
    hNc (dvd_phi_half_conj_gammaElt he)
    hCA_poly hCA_congr hCB_poly hCB_congr hA' hB'
    hCd_poly hCd_congr hψ0_norm hψ0_mem

#print axioms h2_no_elem_norm_sub_one
#print axioms h2_prime_power_impossible
#print axioms h2_exists_eta_rho_of_split
#print axioms h2_ruleA_kill_pos
#print axioms h2_ruleA_kill_neg

end GoormaghtighH2TrackB
