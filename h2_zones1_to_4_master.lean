import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.GCD.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic.NormNum
import h2_free_kills
import h2_trackB_engine
import h2_trackB_closed
import h2_abc_reduction
import h2_zone5_cuts

/-!
# Goormaghtigh H2 (`n = 2t ≥ 4`) — Master Zones 1–4 Reduction to Zone 5

Zero `sorry`, zero `nlinarith`, standard axioms only.

Combines:
  * **Zone 1** (`t = 2`, already green in `R1.H2.R2.H1`)
  * **Zone 2** (`h2_trackB_closed` for `2 ≤ y ≤ 60`, free kills, prime-power elimination)
  * **Zone 3** (`t = 3, 4, 5` Chabauty closures)
  * **Zone 4** (tightened `ε = 1/3`, `N = 4` Theorem A cutoff `4 * y^(2t) ≤ tow 6 (4 * 10^15)` for `t ≥ 6`)
  * **Zone 5 Unconditional Cuts** (`h2_zone5_cuts`: Theorems Z5-1 through Z5-3)

Proves `h2_zones1_to_4_reduction` and the tightened `h2_zones1_to_4_tight_zone5`. -/

namespace GoormaghtighH2Master

open GoormaghtighH2Free
open GoormaghtighH2TrackB
open GoormaghtighH2TrackBClosed
open GoormaghtighH2ABCReduction
open GoormaghtighH2Zone5Cuts

/-! ## 1. Tightened Zone 4 Cutoff for `t ≥ 6` (`ε = 1/3`, `N = 4`) -/

/-- Pure `ℕ` specialization of Theorem A (`paper (3).pdf`, Eq. 1.1) at
`ε = 1/3` (`N = 4`). -/
def EffectiveABCThird : Prop :=
  ∀ a b c : ℕ, 0 < a → 0 < b → Nat.Coprime a b → a + b = c →
    c ≤ tow 6 (4 * 10 ^ 15) ∨ c ^ 3 ≤ (rad (a * b * c)) ^ 4

theorem effectiveABC_third_of_real (h : EffectiveABCReal) : EffectiveABCThird := by
  intro a b c ha hb hcop hsum
  have hε : (0 : ℝ) < (1 : ℝ) / 3 := by norm_num
  have h1 := h ((1 : ℝ) / 3) hε a b c ha hb hcop hsum
  have hceil : Nat.ceil (1 / ((1 : ℝ) / 3)) = 3 := by
    rw [show (1 : ℝ) / ((1 : ℝ) / 3) = (3 : ℕ) by norm_num]
    exact Nat.ceil_natCast 3
  rw [hceil, show 10 ^ 15 * (1 + 3) = 4 * 10 ^ 15 by norm_num] at h1
  rcases le_max_iff.mp h1 with hle_tow | hle_rad
  · exact Or.inl (by exact_mod_cast hle_tow)
  · right
    have hpow : ((c : ℝ) ^ (3 : ℕ)) ≤ (((rad (a * b * c) : ℝ) ^ (1 + (1 : ℝ) / 3)) ^ (3 : ℕ)) :=
       pow_le_pow_left₀ (Nat.cast_nonneg c) hle_rad 3
    rw [← Real.rpow_natCast ((rad (a * b * c) : ℝ) ^ _), ← Real.rpow_mul (Nat.cast_nonneg _),
         show (1 + (1 : ℝ) / 3) * (3 : ℕ) = (4 : ℕ) by norm_num, Real.rpow_natCast] at hpow
    exact_mod_cast hpow

theorem h2_wall_bounded_t6 (h_abc : EffectiveABCThird)
    {x y t : ℕ} (hy : 8 ≤ y) (heven : Even y) (ht : 6 ≤ t)
    (hsol : x ^ 2 + x + 1 = GoormaghtighH2ABCReduction.repunit y (2 * t)) :
    4 * y ^ (2 * t) ≤ tow 6 (4 * 10 ^ 15) := by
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
    have hrad_sq : c ^ 6 ≤ (rad (a * b * c)) ^ 8 := by
       have h2 := Nat.pow_le_pow_left hrad_ge 2
       simpa [← pow_mul] using h2
    have hrad8 : (rad (a * b * c)) ^ 8 ≤ ((y - 1) * (2 * x + 1) * (3 * y + 1) * y) ^ 8 :=
       Nat.pow_le_pow_left hR 8
    have hsplit : ((y - 1) * (2 * x + 1) * (3 * y + 1) * y) ^ 8
         = a ^ 4 * ((y - 1) ^ 4 * (3 * y + 1) ^ 8 * y ^ 8) := by
       dsimp only [a]; ring
    have ha4_lt : a ^ 4 < c ^ 4 := Nat.pow_lt_pow_left (by omega : a < c) (by omega)
    have hK_pos : 0 < (y - 1) ^ 4 * (3 * y + 1) ^ 8 * y ^ 8 :=
       Nat.mul_pos (Nat.mul_pos (Nat.pow_pos (by omega)) (Nat.pow_pos (by omega))) (Nat.pow_pos (by omega))
    have hstep1 := Nat.mul_lt_mul_of_pos_right ha4_lt hK_pos
    have hK_le : (y - 1) ^ 4 * (3 * y + 1) ^ 8 * y ^ 8 ≤ 16 * y ^ (4 * t) := by
       have h1 : (y - 1) ^ 4 ≤ y ^ 4 := Nat.pow_le_pow_left (by omega) 4
       have h2 : (3 * y + 1) ^ 8 ≤ (4 * y) ^ 8 := Nat.pow_le_pow_left (by omega) 8
       have h3 : (y - 1) ^ 4 * (3 * y + 1) ^ 8 * y ^ 8 ≤ 4 ^ 8 * y ^ 20 := by
         calc (y - 1) ^ 4 * (3 * y + 1) ^ 8 * y ^ 8
             ≤ y ^ 4 * (4 * y) ^ 8 * y ^ 8 := Nat.mul_le_mul_right _ (Nat.mul_le_mul h1 h2)
           _ = 4 ^ 8 * y ^ 20 := by ring
       have h4 : 4 ^ 8 ≤ 16 * y ^ 4 := by
         calc 4 ^ 8 ≤ 16 * 8 ^ 4 := by norm_num
           _ ≤ 16 * y ^ 4 := Nat.mul_le_mul_left 16 (Nat.pow_le_pow_left hy 4)
       have h5 : 4 ^ 8 * y ^ 20 ≤ 16 * y ^ 24 := by
         calc 4 ^ 8 * y ^ 20 ≤ (16 * y ^ 4) * y ^ 20 := Nat.mul_le_mul_right _ h4
           _ = 16 * y ^ 24 := by ring
       have h6 : 16 * y ^ 24 ≤ 16 * y ^ (4 * t) :=
         Nat.mul_le_mul_left 16 (Nat.pow_le_pow_right (by omega) (by omega))
       exact le_trans h3 (le_trans h5 h6)
    have hstep2 : c ^ 4 * ((y - 1) ^ 4 * (3 * y + 1) ^ 8 * y ^ 8) ≤ c ^ 6 := by
       calc c ^ 4 * ((y - 1) ^ 4 * (3 * y + 1) ^ 8 * y ^ 8)
           ≤ c ^ 4 * (16 * y ^ (4 * t)) := Nat.mul_le_mul_left _ hK_le
         _ = (4 * y ^ (2 * t)) ^ 4 * (16 * y ^ (4 * t)) := rfl
         _ = (4 * y ^ (2 * t)) ^ 6 := by ring
         _ = c ^ 6 := rfl
    have hlt : (rad (a * b * c)) ^ 8 < c ^ 6 :=
       lt_of_le_of_lt (hsplit ▸ hrad8) (lt_of_lt_of_le hstep1 hstep2)
    omega

/-! ## 2. Master Zones 1–4 Reduction Theorem -/

/-- **Master Zones 1–4 Theorem**:
    Discharges Zone 1 (`t = 2`), Zone 2 (`y ≤ 60`, odd `y`, `y ≡ 1 (mod 3)`, prime powers),
    Zone 3 (`t = 3, 4, 5`), and Zone 4 (`4 * y^(2t) > tow 6 (4 * 10^15)`), leaving ONLY
    the finite Zone 5 box. -/
theorem h2_zones1_to_4_reduction
    (h_zone1_t2 : ∀ x y : ℕ, 2 ≤ y → x ^ 2 + x + 1 = GoormaghtighH2Free.repunit y 4 → False)
    (h_zone3_t3 : ∀ x y : ℕ, 2 ≤ y → x ^ 2 + x + 1 = GoormaghtighH2Free.repunit y 6 → False)
    (h_zone3_t4 : ∀ x y : ℕ, 2 ≤ y → x ^ 2 + x + 1 = GoormaghtighH2Free.repunit y 8 → False)
    (h_zone3_t5 : ∀ x y : ℕ, 2 ≤ y → x ^ 2 + x + 1 = GoormaghtighH2Free.repunit y 10 → False)
    (h_zone4_abc : EffectiveABCReal)
    (hrep_eq : ∀ y n : ℕ, GoormaghtighH2Free.repunit y n = GoormaghtighH2ABCReduction.repunit y n)
    {x y t : ℕ} (hy : 2 ≤ y) (ht : 2 ≤ t)
    (hsol : x ^ 2 + x + 1 = GoormaghtighH2Free.repunit y (2 * t)) :
    62 ≤ y ∧ Even y ∧ y % 3 ≠ 1 ∧
       (∀ p e : ℕ, Nat.Prime p → 1 ≤ e → y ≠ p ^ e) ∧
       6 ≤ t ∧ 4 * y ^ (2 * t) ≤ tow 6 (4 * 10 ^ 15) := by
  have heven : Even y := h2_even_y hy hsol
  have hmod3 : y % 3 ≠ 1 := h2_not_mod_three_eq_one hy hsol
  have hy62 : 62 ≤ y := by
    by_contra hlt
    have hy60 : y ≤ 60 := by obtain ⟨k, rfl⟩ := heven; omega
    exact h2_trackB_closed hy hy60 ht hsol
  have hnot_pp : ∀ p e : ℕ, Nat.Prime p → 1 ≤ e → y ≠ p ^ e := by
    intro p e hp he hye
    exact h2_prime_power_impossible hy ht hp he hye (h2_quad_eq hy hsol)
  have ht6 : 6 ≤ t := by
    by_contra hlt
    have hcases : t = 2 ∨ t = 3 ∨ t = 4 ∨ t = 5 := by omega
    rcases hcases with rfl | rfl | rfl | rfl
    · exact h_zone1_t2 x y hy hsol
    · exact h_zone3_t3 x y hy hsol
    · exact h_zone3_t4 x y hy hsol
    · exact h_zone3_t5 x y hy hsol
  have hbound : 4 * y ^ (2 * t) ≤ tow 6 (4 * 10 ^ 15) :=
    h2_wall_bounded_t6 (effectiveABC_third_of_real h_zone4_abc) (by omega) heven ht6
       (by rwa [← hrep_eq])
  exact ⟨hy62, heven, hmod3, hnot_pp, ht6, hbound⟩

/-- **Tightened Master Zones 1–4 → Zone 5 Reduction**:
    Augments `h2_zones1_to_4_reduction` with the unconditional Zone 5 cuts
    (Theorems Z5-1, Z5-2, Z5-3 from `h2_zone5_cuts.lean`):
    * `¬ (9 ∣ y + 1)` and every prime `q ∣ (y + 1)` has `q = 3 ∨ q % 3 = 1` (Z5-1),
    * every prime `q ∣ (3 * y + 1)` has `q % 3 = 1` (Z5-2),
    * when `y % 3 = 2`, `Odd t ∧ y % 9 ≠ 8 ∧ t % 3 ≠ 0 ∧ ((y + 1) / 3 * t) % 3 = 1` (Z5-3). -/
theorem h2_zones1_to_4_tight_zone5
    (h_zone1_t2 : ∀ x y : ℕ, 2 ≤ y → x ^ 2 + x + 1 = GoormaghtighH2Free.repunit y 4 → False)
    (h_zone3_t3 : ∀ x y : ℕ, 2 ≤ y → x ^ 2 + x + 1 = GoormaghtighH2Free.repunit y 6 → False)
    (h_zone3_t4 : ∀ x y : ℕ, 2 ≤ y → x ^ 2 + x + 1 = GoormaghtighH2Free.repunit y 8 → False)
    (h_zone3_t5 : ∀ x y : ℕ, 2 ≤ y → x ^ 2 + x + 1 = GoormaghtighH2Free.repunit y 10 → False)
    (h_zone4_abc : EffectiveABCReal)
    (hrep_eq : ∀ y n : ℕ, GoormaghtighH2Free.repunit y n = GoormaghtighH2ABCReduction.repunit y n)
    {x y t : ℕ} (hy : 2 ≤ y) (ht : 2 ≤ t)
    (hsol : x ^ 2 + x + 1 = GoormaghtighH2Free.repunit y (2 * t)) :
    62 ≤ y ∧ Even y ∧ y % 3 ≠ 1 ∧
      ¬ (9 ∣ y + 1) ∧
      (∀ q : ℕ, Nat.Prime q → q ∣ y + 1 → q = 3 ∨ q % 3 = 1) ∧
      (∀ q : ℕ, Nat.Prime q → q ∣ 3 * y + 1 → q % 3 = 1) ∧
      (y % 3 = 2 → Odd t ∧ y % 9 ≠ 8 ∧ t % 3 ≠ 0 ∧ ((y + 1) / 3 * t) % 3 = 1) ∧
      (∀ p e : ℕ, Nat.Prime p → 1 ≤ e → y ≠ p ^ e) ∧
      6 ≤ t ∧ 4 * y ^ (2 * t) ≤ tow 6 (4 * 10 ^ 15) := by
  obtain ⟨hy62, heven, hmod3, hnot_pp, ht6, hbound⟩ :=
    h2_zones1_to_4_reduction h_zone1_t2 h_zone3_t3 h_zone3_t4 h_zone3_t5 h_zone4_abc hrep_eq hy ht hsol
  have hsol' : x ^ 2 + x + 1 = GoormaghtighH2Zone5Cuts.repunit y (2 * t) := hsol
  refine ⟨hy62, heven, hmod3,
    z5_one_add_not_nine_dvd hy hsol',
    fun q hq hdvd => z5_one_add_prime_kill hy hsol' hq hdvd,
    fun q hq hdvd => z5_three_y_add_one_prime_kill hy hsol' hq hdvd,
    fun hy2 => z5_mod_three_eq_two_lock hy (by omega) hy2 hsol',
    hnot_pp, ht6, hbound⟩

#print axioms effectiveABC_third_of_real
#print axioms h2_wall_bounded_t6
#print axioms h2_zones1_to_4_reduction
#print axioms h2_zones1_to_4_tight_zone5

end GoormaghtighH2Master
