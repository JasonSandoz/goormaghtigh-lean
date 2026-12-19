import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Zify
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.GCD.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Data.Nat.Squarefree
import Mathlib.Data.Nat.Factors

/-!
# Goormaghtigh H2 (`n = 2t ≥ 10`) — Effective `abc` Reduction (Theorem A Bridge)

Bridges Theorem A (Eq. 1.1) of OpenAI's December 11, 2026 `abc` manuscript (`paper (3).pdf`)
to the H2 Pell equation `(y - 1) * (2x + 1)^2 + (3y + 1) = 4 * y^(2t)`.

Zero `sorry`, zero `nlinarith`, standard axioms only.

Main theorems:
  1. `effectiveABC_quarter_of_real`: extracts the pure-`ℕ` inequality at `ε = 1/4` (`N = 5`)
     from the real-valued Theorem A statement.
  2. `h2_wall_bounded_by_effective_abc`: for all even `y ≥ 8` and `t ≥ 5`, any solution to
     `x^2 + x + 1 = repunit y (2 * t)` satisfies `4 * y ^ (2 * t) ≤ tow 6 (5 * 10 ^ 15)`.
-/

namespace GoormaghtighH2ABCReduction

/-! ## 1. Definitions (`repunit`, `rad`, `tow`, Theorem A) -/

/-- Repunit `1 + y + y^2 + ... + y^(n - 1)`. -/
def repunit (y n : ℕ) : ℕ :=
  ∑ i ∈ Finset.range n, y ^ i

/-- Radical `rad(n) = ∏_{p ∣ n} p` (product of distinct prime factors). -/
def rad (n : ℕ) : ℕ :=
  ∏ p ∈ n.primeFactors, p

/-- Iterated power-of-2 tower: `tow 0 t = t`, `tow (j + 1) t = 2 ^ (tow j t)`. -/
def tow : ℕ → ℕ → ℕ
  | 0, t => t
  | j + 1, t => 2 ^ (tow j t)

/-- Real-valued Theorem A (Eq. 1.1) from `paper (3).pdf`:
    for every `ε > 0`, `N = 1 + ⌈1/ε⌉`, and coprime positive `a + b = c`,
    `c ≤ max (tow 6 (10^15 * N)) (rad(a*b*c)^(1 + ε))`. -/
def EffectiveABCReal : Prop :=
  ∀ (ε : ℝ), 0 < ε →
    ∀ a b c : ℕ, 0 < a → 0 < b → Nat.Coprime a b → a + b = c →
      (c : ℝ) ≤ max (tow 6 (10 ^ 15 * (1 + Nat.ceil (1 / ε))) : ℝ)
                    ((rad (a * b * c) : ℝ) ^ (1 + ε))

/-- Pure `ℕ` specialization of Theorem A at `ε = 1/4` (`N = 5`). -/
def EffectiveABCQuarter : Prop :=
  ∀ a b c : ℕ, 0 < a → 0 < b → Nat.Coprime a b → a + b = c →
    c ≤ tow 6 (5 * 10 ^ 15) ∨ c ^ 4 ≤ (rad (a * b * c)) ^ 5

/-- Derives the pure `ℕ` bound `EffectiveABCQuarter` from `EffectiveABCReal` at `ε = 1/4`. -/
theorem effectiveABC_quarter_of_real (h : EffectiveABCReal) : EffectiveABCQuarter := by
  intro a b c ha hb hcop hsum
  have hε : (0 : ℝ) < (1 : ℝ) / 4 := by norm_num
  have h1 := h ((1 : ℝ) / 4) hε a b c ha hb hcop hsum
  have hceil : Nat.ceil (1 / ((1 : ℝ) / 4)) = 4 := by
    rw [show (1 : ℝ) / ((1 : ℝ) / 4) = (4 : ℕ) by norm_num]
    exact Nat.ceil_natCast 4
  rw [hceil, show 10 ^ 15 * (1 + 4) = 5 * 10 ^ 15 by norm_num] at h1
  rcases le_max_iff.mp h1 with hle_tow | hle_rad
  · exact Or.inl (by exact_mod_cast hle_tow)
  · right
    have hpow : ((c : ℝ) ^ (4 : ℕ)) ≤ (((rad (a * b * c) : ℝ) ^ (1 + (1 : ℝ) / 4)) ^ (4 : ℕ)) :=
      pow_le_pow_left₀ (Nat.cast_nonneg c) hle_rad 4
    rw [← Real.rpow_natCast ((rad (a * b * c) : ℝ) ^ _), ← Real.rpow_mul (Nat.cast_nonneg _),
        show (1 + (1 : ℝ) / 4) * (4 : ℕ) = (5 : ℕ) by norm_num, Real.rpow_natCast] at hpow
    exact_mod_cast hpow

/-! ## 2. Elementary Radical & Repunit Helpers -/

private theorem prod_primes_dvd_of_forall {S : Finset ℕ} {M : ℕ}
    (hprime : ∀ p ∈ S, Nat.Prime p) (hdvd : ∀ p ∈ S, p ∣ M) :
    (∏ p ∈ S, p) ∣ M := by
  classical
  induction S using Finset.induction_on with
  | empty => simp
  | insert p s hp ih =>
    rw [Finset.prod_insert hp]
    have hp_prime : Nat.Prime p := hprime p (Finset.mem_insert_self p s)
    have hp_dvd : p ∣ M := hdvd p (Finset.mem_insert_self p s)
    have hs_dvd : (∏ q ∈ s, q) ∣ M :=
      ih (fun q hq => hprime q (Finset.mem_insert_of_mem hq))
         (fun q hq => hdvd q (Finset.mem_insert_of_mem hq))
    have hcop : Nat.Coprime p (∏ q ∈ s, q) := by
      refine Nat.Coprime.prod_right fun q hq => ?_
      have hq_prime : Nat.Prime q := hprime q (Finset.mem_insert_of_mem hq)
      have hne : p ≠ q := fun heq => hp (heq ▸ hq)
      exact (Nat.coprime_primes hp_prime hq_prime).mpr hne
    exact hcop.mul_dvd_of_dvd_of_dvd hp_dvd hs_dvd

private theorem repunit_mul_sub_one {y : ℕ} (hy : 1 ≤ y) (n : ℕ) :
    (y - 1) * repunit y n + 1 = y ^ n := by
  induction n with
  | zero => simp [repunit]
  | succ n ih =>
    rw [repunit, Finset.sum_range_succ, ← repunit, mul_add, pow_succ]
    zify [hy] at ih ⊢
    linear_combination ih

/-- Pell form of `x^2 + x + 1 = repunit y (2 * t)`:
    `(y - 1) * (2 * x + 1)^2 + (3 * y + 1) = 4 * y^(2 * t)`. -/
theorem pell_eq_of_repunit {x y t : ℕ} (hy : 2 ≤ y)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) :
    (y - 1) * (2 * x + 1) ^ 2 + (3 * y + 1) = 4 * y ^ (2 * t) := by
  have hrep := repunit_mul_sub_one (by omega : 1 ≤ y) (2 * t)
  rw [← hsol] at hrep
  zify [show 1 ≤ y by omega] at hrep ⊢
  linear_combination 4 * hrep

/-- Coprimality of the Pell triple `((y - 1) * (2 * x + 1)^2, 3 * y + 1, 4 * y^(2 * t))`
    for every even `y ≥ 2`. -/
theorem pell_triple_coprime {x y t : ℕ} (hy : 2 ≤ y) (heven : Even y)
    (hpell : (y - 1) * (2 * x + 1) ^ 2 + (3 * y + 1) = 4 * y ^ (2 * t)) :
    Nat.Coprime ((y - 1) * (2 * x + 1) ^ 2) (3 * y + 1) := by
  have hcop_y : Nat.Coprime (3 * y + 1) y := by
    rw [Nat.coprime_comm]
    simp [Nat.mul_comm]
  have hodd : Odd (3 * y + 1) := by
    obtain ⟨k, rfl⟩ := heven
    exact ⟨3 * k, by ring⟩
  have hcop_2 : Nat.Coprime (3 * y + 1) 2 := by
    rw [Nat.coprime_comm]
    exact Nat.Prime.coprime_iff_not_dvd Nat.prime_two |>.mpr (Nat.not_even_iff_odd.mpr hodd ∘ even_iff_two_dvd.mpr)
  have hcop_4 : Nat.Coprime (3 * y + 1) 4 := by
    simpa [show (4 : ℕ) = 2 ^ 2 by norm_num] using hcop_2.pow_right 2
  have hcop_c : Nat.Coprime (3 * y + 1) (4 * y ^ (2 * t)) :=
    hcop_4.mul_right (hcop_y.pow_right (2 * t))
  rw [← hpell] at hcop_c
  exact (Nat.coprime_add_self_right.mp hcop_c).symm

/-- Upper bound `rad(a * b * c) ≤ (y - 1) * (2 * x + 1) * (3 * y + 1) * y` for even `y ≥ 2`. -/
theorem rad_pell_le {x y t : ℕ} (hy : 2 ≤ y) (heven : Even y) :
    rad (((y - 1) * (2 * x + 1) ^ 2) * (3 * y + 1) * (4 * y ^ (2 * t)))
      ≤ (y - 1) * (2 * x + 1) * (3 * y + 1) * y := by
  set M := (y - 1) * (2 * x + 1) * (3 * y + 1) * y
  have hM_pos : 0 < M := by
    have h1 : 0 < y - 1 := by omega
    have h2 : 0 < 2 * x + 1 := by omega
    have h3 : 0 < 3 * y + 1 := by omega
    have h4 : 0 < y := by omega
    exact Nat.mul_pos (Nat.mul_pos (Nat.mul_pos h1 h2) h3) h4
  have h2y : 2 ∣ y := even_iff_two_dvd.mp heven
  have hdvd : rad (((y - 1) * (2 * x + 1) ^ 2) * (3 * y + 1) * (4 * y ^ (2 * t))) ∣ M := by
    apply prod_primes_dvd_of_forall
    · intro p hp; exact (Nat.mem_primeFactors.mp hp).1
    · intro p hp
      have hpp : Nat.Prime p := (Nat.mem_primeFactors.mp hp).1
      have hpm : p ∣ ((y - 1) * (2 * x + 1) ^ 2) * (3 * y + 1) * (4 * y ^ (2 * t)) :=
        (Nat.mem_primeFactors.mp hp).2.1
      rcases hpp.dvd_mul.mp hpm with h12 | h3
      · rcases hpp.dvd_mul.mp h12 with h1 | h2
        · rcases hpp.dvd_mul.mp h1 with hy1 | hx2
          · exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left (dvd_mul_of_dvd_left hy1 _) _) _
          · exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left (dvd_mul_of_dvd_right (hpp.dvd_of_dvd_pow hx2) _) _) _
        · exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_right h2 _) _
      · rcases hpp.dvd_mul.mp h3 with h4 | hyt
        · have h4' : p ∣ 2 ^ 2 := by simpa using h4
          have hp2 : p ∣ 2 := hpp.dvd_of_dvd_pow h4'
          exact dvd_mul_of_dvd_right (dvd_trans hp2 h2y) _
        · exact dvd_mul_of_dvd_right (hpp.dvd_of_dvd_pow hyt) _
  exact Nat.le_of_dvd hM_pos hdvd

/-! ## 3. Main Theorem: Effective `abc` Reduces the H2 Wall (`y ≥ 8`, `t ≥ 5`) to a Finite Box -/

/-- **H2-Native Effective `abc` Reduction**:
    Assuming Theorem A at `ε = 1/4` (`EffectiveABCQuarter`), every solution to
    `x^2 + x + 1 = repunit y (2 * t)` with even `y ≥ 8` and `t ≥ 5` satisfies
    `4 * y ^ (2 * t) ≤ tow 6 (5 * 10 ^ 15)`. -/
theorem h2_wall_bounded_by_effective_abc (h_abc : EffectiveABCQuarter)
    {x y t : ℕ} (hy : 8 ≤ y) (heven : Even y) (ht : 5 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) :
    4 * y ^ (2 * t) ≤ tow 6 (5 * 10 ^ 15) := by
  set a := (y - 1) * (2 * x + 1) ^ 2
  set b := 3 * y + 1
  set c := 4 * y ^ (2 * t)
  have hpell : a + b = c := pell_eq_of_repunit (by omega) hsol
  have ha_pos : 0 < a := Nat.mul_pos (by omega) (Nat.pow_pos (by omega))
  have hb_pos : 0 < b := by omega
  have hcop : Nat.Coprime a b := pell_triple_coprime (by omega) heven hpell
  rcases h_abc a b c ha_pos hb_pos hcop hpell with hbound | hrad_ge
  · exact hbound
  · exfalso
    have hR : rad (a * b * c) ≤ (y - 1) * (2 * x + 1) * (3 * y + 1) * y :=
      rad_pell_le (by omega) heven
    have hrad_sq : c ^ 8 ≤ (rad (a * b * c)) ^ 10 := by
      have h2 := Nat.pow_le_pow_left hrad_ge 2
      simpa [← pow_mul] using h2
    have hrad10 : (rad (a * b * c)) ^ 10 ≤ ((y - 1) * (2 * x + 1) * (3 * y + 1) * y) ^ 10 :=
      Nat.pow_le_pow_left hR 10
    have hsplit : ((y - 1) * (2 * x + 1) * (3 * y + 1) * y) ^ 10
        = a ^ 5 * ((y - 1) ^ 5 * (3 * y + 1) ^ 10 * y ^ 10) := by
      dsimp only [a]; ring
    have ha_lt_c : a < c := by omega
    have ha5_lt : a ^ 5 < c ^ 5 := Nat.pow_lt_pow_left ha_lt_c (by omega)
    have hK_pos : 0 < (y - 1) ^ 5 * (3 * y + 1) ^ 10 * y ^ 10 :=
      Nat.mul_pos (Nat.mul_pos (Nat.pow_pos (by omega)) (Nat.pow_pos (by omega))) (Nat.pow_pos (by omega))
    have hstep1 : a ^ 5 * ((y - 1) ^ 5 * (3 * y + 1) ^ 10 * y ^ 10)
        < c ^ 5 * ((y - 1) ^ 5 * (3 * y + 1) ^ 10 * y ^ 10) :=
      Nat.mul_lt_mul_of_pos_right ha5_lt hK_pos
    have hK_le : (y - 1) ^ 5 * (3 * y + 1) ^ 10 * y ^ 10 ≤ 64 * y ^ (6 * t) := by
      have h1 : (y - 1) ^ 5 ≤ y ^ 5 := Nat.pow_le_pow_left (by omega) 5
      have h2 : (3 * y + 1) ^ 10 ≤ (4 * y) ^ 10 := Nat.pow_le_pow_left (by omega) 10
      have h3 : (y - 1) ^ 5 * (3 * y + 1) ^ 10 * y ^ 10 ≤ 4 ^ 10 * y ^ 25 := by
        calc (y - 1) ^ 5 * (3 * y + 1) ^ 10 * y ^ 10
            ≤ y ^ 5 * (4 * y) ^ 10 * y ^ 10 :=
              Nat.mul_le_mul_right _ (Nat.mul_le_mul h1 h2)
          _ = 4 ^ 10 * y ^ 25 := by ring
      have h4 : 4 ^ 10 ≤ 64 * y ^ 5 := by
        calc 4 ^ 10 ≤ 64 * 8 ^ 5 := by norm_num
          _ ≤ 64 * y ^ 5 := Nat.mul_le_mul_left 64 (Nat.pow_le_pow_left hy 5)
      have h5 : 4 ^ 10 * y ^ 25 ≤ 64 * y ^ 30 := by
        calc 4 ^ 10 * y ^ 25 ≤ (64 * y ^ 5) * y ^ 25 := Nat.mul_le_mul_right _ h4
          _ = 64 * y ^ 30 := by ring
      have h6 : 64 * y ^ 30 ≤ 64 * y ^ (6 * t) :=
        Nat.mul_le_mul_left 64 (Nat.pow_le_pow_right (by omega) (by omega))
      exact le_trans h3 (le_trans h5 h6)
    have hstep2 : c ^ 5 * ((y - 1) ^ 5 * (3 * y + 1) ^ 10 * y ^ 10) ≤ c ^ 8 := by
      calc c ^ 5 * ((y - 1) ^ 5 * (3 * y + 1) ^ 10 * y ^ 10)
          ≤ c ^ 5 * (64 * y ^ (6 * t)) := Nat.mul_le_mul_left _ hK_le
        _ = (4 * y ^ (2 * t)) ^ 5 * (64 * y ^ (6 * t)) := rfl
        _ = (4 * y ^ (2 * t)) ^ 8 := by ring
        _ = c ^ 8 := rfl
    have hlt : (rad (a * b * c)) ^ 10 < c ^ 8 :=
      lt_of_le_of_lt (hsplit ▸ hrad10) (lt_of_lt_of_le hstep1 hstep2)
    omega

/-- Direct corollary from the real-valued Theorem A (`EffectiveABCReal`). -/
theorem h2_wall_bounded_of_real_abc (h_abc : EffectiveABCReal)
    {x y t : ℕ} (hy : 8 ≤ y) (heven : Even y) (ht : 5 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) :
    4 * y ^ (2 * t) ≤ tow 6 (5 * 10 ^ 15) :=
  h2_wall_bounded_by_effective_abc (effectiveABC_quarter_of_real h_abc) hy heven ht hsol

#print axioms effectiveABC_quarter_of_real
#print axioms h2_wall_bounded_by_effective_abc
#print axioms h2_wall_bounded_of_real_abc

end GoormaghtighH2ABCReduction
