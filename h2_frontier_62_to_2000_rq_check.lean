import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Intervals
import Mathlib.Algebra.Ring.Parity
import Mathlib.Data.Finset.Range
import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Data.Nat.Factorization.Basic
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.Prime.Int
import Mathlib.Data.Nat.Sqrt
import Mathlib.Data.Nat.Totient
import Mathlib.Data.ZMod.Basic
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.Tactic.IntervalCases
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.NormNum.Prime
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Zify
-- === DEP: h2_free_kills.lean ===

/-!
# Goormaghtigh H2 (`n = 2t ≥ 4`) — Universal Free Kills & Quadratic Bridge

Zero `sorry`, zero `nlinarith`, standard axioms only.

Proves for any solution `x^2 + x + 1 = repunit y (2 * t)` (`y ≥ 2`, `t ≥ 2`):
  1. `repunit_even_factor`: `repunit y (2 * t) = (y ^ t + 1) * repunit y t`
  2. `h2_quad_eq`: `(y - 1) * (2 * x + 1)^2 + (3 * y + 1) = 4 * y^(2 * t)`
  3. `h2_even_y`: `Even y` (kills all odd `y`)
  4. `h2_not_mod_three_eq_one`: `y % 3 ≠ 1` (kills all `y ≡ 4 (mod 6)`)
  5. `h2_odd_t_of_mod_three_eq_two`: `y % 3 = 2 → Odd t`
  6. `h2_no_prime_two_mod_three_dvd_factor`: no prime `p ≡ 2 (mod 3)` divides `y ^ t + 1`
     (and for `Odd t`, none divides `y + 1`)
  7. `h2_nine_not_dvd_factor`: `¬ (9 ∣ y ^ t + 1)` (kills `y ≡ 8 (mod 9)` when `Odd t`)
  8. `h2_sub_one_not_sq`: `y - 1 ≠ c ^ 2` for all `c : ℕ`. -/

namespace GoormaghtighH2Free

/-- Local repunit definition matching `Goormaghtigh.repunit`. -/
def repunit (a n : ℕ) : ℕ := ∑ i ∈ Finset.range n, a ^ i

theorem sub_one_mul_repunit_add_one {a : ℕ} (ha : 1 ≤ a) :
    ∀ n : ℕ, (a - 1) * repunit a n + 1 = a ^ n
  | 0 => by simp [repunit]
  | n + 1 => by
    have ih := sub_one_mul_repunit_add_one ha n
    rw [repunit, Finset.sum_range_succ, ← repunit, Nat.mul_add, pow_succ]
    zify [ha] at ih ⊢
    linear_combination ih

theorem repunit_even_factor {y : ℕ} (hy : 2 ≤ y) (t : ℕ) :
    repunit y (2 * t) = (y ^ t + 1) * repunit y t := by
  apply Nat.eq_of_mul_eq_mul_left (by omega : 0 < y - 1)
  have h1 := sub_one_mul_repunit_add_one (by omega : 1 ≤ y) (2 * t)
  have h2 := sub_one_mul_repunit_add_one (by omega : 1 ≤ y) t
  zify [show 1 ≤ y by omega] at h1 h2 ⊢
  have hsq : (y : ℤ) ^ (2 * t) = ((y : ℤ) ^ t) ^ 2 := by rw [← pow_mul, mul_comm]
  linear_combination h1 - ((y : ℤ) ^ t + 1) * h2 - hsq

/-- Quadratic-order equation for H2: `(y - 1) * (2 * x + 1)^2 + (3 * y
+ 1) = 4 * y^(2 * t)`. -/
theorem h2_quad_eq {x y t : ℕ} (hy : 2 ≤ y)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) :
    ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1)
      = 4 * (y : ℤ) ^ (2 * t) := by
  have hgeom := sub_one_mul_repunit_add_one (by omega : 1 ≤ y) (2 * t)
  rw [← hsol] at hgeom
  zify [show 1 ≤ y by omega] at hgeom
  linear_combination 4 * hgeom

/-- Free Kill 1 (Parity): `y` must be even. -/
theorem h2_even_y {x y t : ℕ} (hy : 2 ≤ y)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : Even y := by
  rw [repunit_even_factor hy t] at hsol
  have hodd_lhs : Odd (x ^ 2 + x + 1) := by
    rcases Nat.even_or_odd x with ⟨k, rfl⟩ | ⟨k, rfl⟩
    · exact ⟨2 * k ^ 2 + k, by ring⟩
    · exact ⟨2 * k ^ 2 + 3 * k + 1, by ring⟩
  by_contra hnot
  rw [Nat.not_even_iff_odd] at hnot
  have heven_fac : Even (y ^ t + 1) := by
    obtain ⟨k, hk⟩ := hnot.pow (n := t)
    exact ⟨k + 1, by omega⟩
  have heven_rhs : Even ((y ^ t + 1) * repunit y t) := heven_fac.mul_right _
  rw [← hsol] at heven_rhs
  exact (Nat.not_even_iff_odd.mpr hodd_lhs) heven_rhs

/-- No prime `p ≡ 2 (mod 3)` divides `x^2 + x + 1`. -/
theorem not_prime_mod_three_eq_two_dvd_quad {p x : ℕ} (hp : Nat.Prime p) (hp2 : p % 3 = 2) :
    ¬ p ∣ x ^ 2 + x + 1 := by
  intro hdvd
  haveI : Fact p.Prime := ⟨hp⟩
  set z : ZMod p := (x : ZMod p)
  have hzeq : z ^ 2 + z + 1 = 0 := by
    have h : ((x ^ 2 + x + 1 : ℕ) : ZMod p) = 0 :=
      (ZMod.natCast_eq_zero_iff _ _).mpr hdvd
    push_cast at h
    exact h
  have hz1 : z ≠ 1 := by
    intro h1
    rw [h1] at hzeq
    have h3 : p ∣ 3 := (ZMod.natCast_eq_zero_iff 3 p).mp (by
      push_cast
      linear_combination hzeq)
    have hp_eq : p = 3 := (Nat.prime_dvd_prime_iff_eq hp (by norm_num)).mp h3
    omega
  have hz3 : z ^ 3 = 1 := by
    have h : z ^ 3 - 1 = (z - 1) * (z ^ 2 + z + 1) := by ring
    rw [hzeq, mul_zero] at h
    linear_combination h
  set u : (ZMod p)ˣ := Units.mkOfMulEqOne z (-(z + 1)) (by linear_combination -hzeq)
  have hu_pow : u ^ 3 = 1 := by
    apply Units.ext
    show z ^ 3 = 1
    exact hz3
  have hu_ne : u ≠ 1 := by
    intro h1
    apply hz1
    have h2 : (u : ZMod p) = 1 := by rw [h1]; rfl
    exact h2
  have hord : orderOf u = 3 := by
    have hdvd3 : orderOf u ∣ 3 := orderOf_dvd_iff_pow_eq_one.mpr hu_pow
    have hne1 : orderOf u ≠ 1 := by
      rw [Ne, orderOf_eq_one_iff]
      exact hu_ne
    have hle : orderOf u ≤ 3 := Nat.le_of_dvd (by norm_num) hdvd3
    interval_cases h : orderOf u <;> simp_all
  have hcard : orderOf u ∣ Fintype.card (ZMod p)ˣ := orderOf_dvd_card
  rw [hord, ZMod.card_units_eq_totient, Nat.totient_prime hp] at hcard
  obtain ⟨k, hk⟩ := hcard
  omega

private theorem no_dvd_mod_three_eq_two_of_quad (x : ℕ) :
    ∀ d : ℕ, d ∣ x ^ 2 + x + 1 → d % 3 ≠ 2 := by
  intro d
  induction d using Nat.strong_induction_on with
  | h d ih =>
    intro hdvd hd2
    have hd1 : 2 ≤ d := by omega
    set p := Nat.minFac d
    have hp : Nat.Prime p := Nat.minFac_prime (by omega)
    obtain ⟨d', hd'⟩ := Nat.minFac_dvd d
    have hp_dvd_x : p ∣ x ^ 2 + x + 1 := dvd_trans ⟨d', hd'⟩ hdvd
    have hp_ne2 : p % 3 ≠ 2 := fun hp2 => not_prime_mod_three_eq_two_dvd_quad hp hp2 hp_dvd_x
    have hd'_pos : 1 ≤ d' := by
      rcases Nat.eq_zero_or_pos d' with rfl | hpos
      · rw [Nat.mul_zero] at hd'; omega
      · exact hpos
    have hd'_lt : d' < d := by
      rw [hd']
      calc d' = 1 * d' := (Nat.one_mul d').symm
        _ < p * d' := Nat.mul_lt_mul_of_pos_right hp.one_lt (by omega)
    have hp_mod : p % 3 = 0 ∨ p % 3 = 1 := by omega
    rcases hp_mod with hp0 | hp1
    · have : d % 3 = 0 := by rw [hd', Nat.mul_mod, hp0]; norm_num
      omega
    · have hd'2 : d' % 3 = 2 := by
        have : d % 3 = (p % 3 * (d' % 3)) % 3 := by rw [hd', Nat.mul_mod]
        rw [hp1, Nat.one_mul, Nat.mod_mod] at this
        omega
      exact ih d' hd'_lt (dvd_trans ⟨p, by rw [hd', mul_comm]⟩ hdvd) hd'2

/-- Free Kill 2 (Mod 3): `y % 3 ≠ 1`, eliminating all `y ≡ 4 (mod 6)`.
-/
theorem h2_not_mod_three_eq_one {x y t : ℕ} (hy : 2 ≤ y)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : y % 3 ≠ 1 := by
  intro hy1
  rw [repunit_even_factor hy t] at hsol
  have hfac_mod : (y ^ t + 1) % 3 = 2 := by
    have hpow3 : ∀ n : ℕ, y ^ n % 3 = 1 := by
      intro n
      induction n with
      | zero => norm_num
      | succ n ih => rw [pow_succ, Nat.mul_mod, ih, hy1]
    rw [Nat.add_mod, hpow3 t]
  have hdiv : (y ^ t + 1) ∣ x ^ 2 + x + 1 := ⟨repunit y t, hsol⟩
  exact no_dvd_mod_three_eq_two_of_quad x (y ^ t + 1) hdiv hfac_mod

/-- Free Kill 3: `y ≡ 2 (mod 3)` forces `Odd t`. -/
theorem h2_odd_t_of_mod_three_eq_two {x y t : ℕ} (hy : 2 ≤ y) (hy2 : y % 3 = 2)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : Odd t := by
  by_contra hnot
  rw [Nat.not_odd_iff_even] at hnot
  obtain ⟨s, rfl⟩ := hnot
  have h2s : s + s = 2 * s := by omega
  rw [h2s] at hsol
  have hpow : ∀ n : ℕ, y ^ (2 * n) % 3 = 1 := by
    intro n
    induction n with
    | zero => norm_num
    | succ n ih =>
      rw [show 2 * (n + 1) = 2 * n + 2 by omega, pow_add, pow_two, Nat.mul_mod, ih]
      rw [Nat.mul_mod y y 3, hy2]
  rw [repunit_even_factor hy (2 * s)] at hsol
  have hfac : (y ^ (2 * s) + 1) % 3 = 2 := by rw [Nat.add_mod, hpow s]
  have hdiv : (y ^ (2 * s) + 1) ∣ x ^ 2 + x + 1 := ⟨repunit y (2 * s), hsol⟩
  exact no_dvd_mod_three_eq_two_of_quad x (y ^ (2 * s) + 1) hdiv hfac

/-- Free Kill 4 (Mod 9): `9 ∤ x^2 + x + 1`, hence `9 ∤ y^t + 1`. -/
theorem h2_nine_not_dvd_factor {x y t : ℕ} (hy : 2 ≤ y)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : ¬ (9 ∣ y ^ t + 1) := by
  intro h9
  rw [repunit_even_factor hy t] at hsol
  have h9x : 9 ∣ x ^ 2 + x + 1 := by
    rw [hsol]; exact dvd_mul_of_dvd_left h9 _
  have hmod : (x ^ 2 + x + 1) % 9 = 0 := Nat.mod_eq_zero_of_dvd h9x
  have hx9 : x % 9 < 9 := Nat.mod_lt x (by omega)
  have hrew : (x ^ 2 + x + 1) % 9 = ((x % 9) ^ 2 + (x % 9) + 1) % 9 := by
    simp [Nat.add_mod, Nat.mul_mod, pow_two]
  rw [hrew] at hmod
  set r := x % 9
  interval_cases r <;> omega

/-- Free Kill 5 (Square `y - 1`): `y - 1` cannot be a perfect square
for any `y ≥ 2, t ≥ 2`. -/
theorem h2_sub_one_not_sq {x y t : ℕ} (hy : 2 ≤ y) (ht : 2 ≤ t)
    (hsol : ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1)
        = 4 * (y : ℤ) ^ (2 * t))
    (c : ℤ) (hc : (y : ℤ) - 1 = c ^ 2) : False := by
  set c' : ℤ := |c|
  have hc' : (y : ℤ) - 1 = c' ^ 2 := by rw [hc]; exact (sq_abs c).symm
  have hc'_nn : 0 ≤ c' := abs_nonneg c
  have hfac : (2 * (y : ℤ) ^ t - c' * (2 * (x : ℤ) + 1))
      * (2 * (y : ℤ) ^ t + c' * (2 * (x : ℤ) + 1)) = 3 * (y : ℤ) + 1 := by
    have hpow : (y : ℤ) ^ (2 * t) = ((y : ℤ) ^ t) ^ 2 := by rw [← pow_mul, mul_comm]
    linear_combination -hsol + 4 * hpow + (2 * (x : ℤ) + 1) ^ 2 * hc'
  have hsum_ge : 2 * (y : ℤ) ^ t ≤ 2 * (y : ℤ) ^ t + c' * (2 * (x : ℤ) + 1) := by
    have : 0 ≤ c' * (2 * (x : ℤ) + 1) := mul_nonneg hc'_nn (by omega)
    linarith
  have hy_sq : (y : ℤ) ^ 2 ≤ (y : ℤ) ^ t := pow_le_pow_right₀ (by omega) ht
  have hbig : 3 * (y : ℤ) + 1 < 2 * (y : ℤ) ^ 2 := by
    set u : ℤ := (y : ℤ) - 2
    have hu : 0 ≤ u := by dsimp only [u]; omega
    have hy_eq : (y : ℤ) = u + 2 := by dsimp only [u]; omega
    have hdiff : 2 * (y : ℤ) ^ 2 - (3 * (y : ℤ) + 1) = 2 * u ^ 2 + 5 * u + 1 := by
      rw [hy_eq]; ring
    have hpos : (0 : ℤ) < 2 * u ^ 2 + 5 * u + 1 := by positivity
    linarith
  have hsum_gt : 3 * (y : ℤ) + 1 < 2 * (y : ℤ) ^ t + c' * (2 * (x : ℤ) + 1) := by linarith
  have hdiff_pos : 0 < 2 * (y : ℤ) ^ t - c' * (2 * (x : ℤ) + 1) := by
    by_contra hle
    have hprod_le : (2 * (y : ℤ) ^ t - c' * (2 * (x : ℤ) + 1))
        * (2 * (y : ℤ) ^ t + c' * (2 * (x : ℤ) + 1)) ≤ 0 :=
      mul_nonpos_of_nonpos_of_nonneg (by linarith) (by linarith)
    linarith
  have hmul_ge : 1 * (2 * (y : ℤ) ^ t + c' * (2 * (x : ℤ) + 1))
      ≤ (2 * (y : ℤ) ^ t - c' * (2 * (x : ℤ) + 1))
        * (2 * (y : ℤ) ^ t + c' * (2 * (x : ℤ) + 1)) :=
    mul_le_mul_of_nonneg_right (by omega) (by linarith)
  linarith


end GoormaghtighH2Free

-- === DEP: h2_real_quad_theory1.lean ===

/-!
# Goormaghtigh H2 (`n = 2t ≥ 4`) — Theory 1: Real-Quadratic Dual in `ℤ[√(y - 1)]`

Zero `sorry`, zero `nlinarith`, standard axioms only.

Main theorems:
  1. `h2_square_plus_one_impossible`:
        For every `m ≥ 1` and `t ≥ 2`, `x^2 + x + 1 ≠ repunit (m^2 + 1) (2 * t)`.
  2. `realQuad_circle_period_kill`:
        General circle-group period reduction in `ℤ[√D] / M`: if `ε^P ≡ (1, 0) (mod M)` and
        no `r < P` gives `M ∣ U_r` with `Odd V_r`, then no `k : ℕ` satisfies it.
  3. `h2_square_base_odd_impossible`:
        For every even square base `y = z^2` (`z ≥ 2`), every odd-index term of the principal
        Pell sequence is odd, hence never equals `2 * z^(2t)`.
  4. `h2_square_base_principal_pos_kill` & `h2_square_base_principal_neg_kill`:
        For every even square base `y = z^2` (`z ≥ 2`) and `t ≥ 2`, on BOTH even branches
        `U_{2r - 2}(z)` and `U_{-2r - 2}(z)` of the principal class in `ℤ[√(z^2 - 1)]`,
        hitting `2 * z^(2t)` forces `z^2 ∣ r` and hence `z^2 ≤ t` (killing all `2 ≤ t < y`). -/

namespace GoormaghtighH2RealQuad

/-! ## 1. Repunit & Real-Quadratic Pell Identity -/

/-- Repunit `1 + y + y^2 + ... + y^(n - 1)`. -/
def repunit (y n : ℕ) : ℕ :=
  ∑ i ∈ Finset.range n, y ^ i

private theorem repunit_mul_sub_one {y : ℕ} (hy : 1 ≤ y) (n : ℕ) :
    (y - 1) * repunit y n + 1 = y ^ n := by
  induction n with
  | zero => simp [repunit]
  | succ n ih =>
    rw [repunit, Finset.sum_range_succ, ← repunit, mul_add, pow_succ]
    zify [hy] at ih ⊢
    linear_combination ih

/-- Real-quadratic Pell form: `(2 * y^t)^2 - (y - 1) * (2 * x + 1)^2 =
3 * y + 1`. -/
theorem pell_real_quad_eq {x y t : ℕ} (hy : 2 ≤ y)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) :
    (2 * (y : ℤ) ^ t) ^ 2 - ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 = 3 * (y : ℤ) + 1 := by
  have hrep := repunit_mul_sub_one (by omega : 1 ≤ y) (2 * t)
  rw [← hsol] at hrep
  have hz : ((y : ℤ) - 1) * ((x : ℤ) ^ 2 + (x : ℤ) + 1) + 1 = (y : ℤ) ^ (2 * t) := by
    zify [show 1 ≤ y by omega] at hrep
    exact hrep
  have hpow : (y : ℤ) ^ (2 * t) = ((y : ℤ) ^ t) ^ 2 := by
    rw [pow_mul', sq]
  linear_combination 4 * hpow - 4 * hz

/-! ## 2. Theorem T1-1: Universal Infinite-Family Kill `y = m^2 + 1`
-/

private theorem two_mul_pow_gt_three_mul_add_one {y t : ℕ} (hy : 2 ≤ y) (ht : 2 ≤ t) :
    3 * y + 1 < 2 * y ^ t := by
  have hpow : y ^ 2 ≤ y ^ t := Nat.pow_le_pow_right (by omega) ht
  by_cases hy2 : y = 2
  · subst hy2
    have : 2 * 2 ^ 2 ≤ 2 * 2 ^ t := Nat.mul_le_mul_left 2 hpow
    omega
  · have hy3 : 3 ≤ y := by omega
    have hsq : 3 * y ≤ y ^ 2 := by
       rw [sq]
       exact Nat.mul_le_mul_right y hy3
    have hmul : 6 * y ≤ 2 * y ^ t := by
       calc 6 * y = 2 * (3 * y) := by ring
         _ ≤ 2 * y ^ 2 := Nat.mul_le_mul_left 2 hsq
         _ ≤ 2 * y ^ t := Nat.mul_le_mul_left 2 hpow
    omega

/-- **Theorem T1-1**: For EVERY `m ≥ 1` and `t ≥ 2`, `x^2 + x + 1 =
repunit (m^2 + 1) (2 * t)`
    has NO solutions. -/
theorem h2_square_plus_one_impossible {x m t : ℕ} (hm : 1 ≤ m) (ht : 2 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit (m ^ 2 + 1) (2 * t)) : False := by
  set y := m ^ 2 + 1
  have hy : 2 ≤ y := by
    have : 1 ≤ m ^ 2 := Nat.pow_pos hm
    omega
  have hpell := pell_real_quad_eq hy hsol
  set u : ℤ := 2 * (y : ℤ) ^ t
  set v : ℤ := (m : ℤ) * (2 * (x : ℤ) + 1)
  have hdiff : (u - v) * (u + v) = 3 * (y : ℤ) + 1 := by
    have hy1 : (y : ℤ) - 1 = (m : ℤ) ^ 2 := by dsimp [y]; push_cast; ring
    rw [hy1] at hpell
    dsimp only [u, v]
    linear_combination hpell
  have hu_nonneg : 0 ≤ u := by positivity
  have hv_nonneg : 0 ≤ v := by positivity
  have hsum_gt : 3 * (y : ℤ) + 1 < u + v := by
    have hnat : 3 * y + 1 < 2 * y ^ t := two_mul_pow_gt_three_mul_add_one hy ht
    have hz : 3 * (y : ℤ) + 1 < u := by dsimp [u]; exact_mod_cast hnat
    linarith
  have hsub_pos : 1 ≤ u - v := by
    by_contra hle
    have hle0 : u - v ≤ 0 := by omega
    have hprod_le : (u - v) * (u + v) ≤ 0 :=
       mul_nonpos_of_nonpos_of_nonneg hle0 (by linarith)
    omega
  have hprod_ge : u + v ≤ (u - v) * (u + v) := by
    have := mul_le_mul_of_nonneg_right hsub_pos (show 0 ≤ u + v by linarith)
    simpa only [one_mul] using this
  omega

/-! ## 3. Theorem T1-2: General Real-Quadratic Circle-Group Engine
(`ℤ[√D]`) -/

/-- Multiplication in `ℤ[√D]` represented as pairs `(u, v)` for `u +
v√D`. -/
def rqMul (D : ℤ) (a b : ℤ × ℤ) : ℤ × ℤ :=
  (a.1 * b.1 + D * a.2 * b.2, a.1 * b.2 + a.2 * b.1)

/-- Norm `N(u + v√D) = u^2 - D * v^2`. -/
def rqNorm (D : ℤ) (a : ℤ × ℤ) : ℤ :=
  a.1 ^ 2 - D * a.2 ^ 2

/-- Nonnegative powers in `ℤ[√D]`. -/
def rqPow (D : ℤ) (a : ℤ × ℤ) : ℕ → ℤ × ℤ
  | 0 => (1, 0)
  | n + 1 => rqMul D (rqPow D a n) a

theorem rqMul_assoc (D : ℤ) (a b c : ℤ × ℤ) :
    rqMul D (rqMul D a b) c = rqMul D a (rqMul D b c) := by
  ext <;> dsimp [rqMul] <;> ring

theorem rqNorm_mul (D : ℤ) (a b : ℤ × ℤ) :
    rqNorm D (rqMul D a b) = rqNorm D a * rqNorm D b := by
  dsimp [rqNorm, rqMul]; ring

theorem rqPow_add (D : ℤ) (a : ℤ × ℤ) (m : ℕ) :
    ∀ n : ℕ, rqPow D a (m + n) = rqMul D (rqPow D a m) (rqPow D a n)
  | 0 => by ext <;> dsimp [rqPow, rqMul] <;> ring
  | n + 1 => by
    rw [← Nat.add_assoc, rqPow, rqPow_add D a m n, rqPow, rqMul_assoc]

theorem rqPow_mul (D : ℤ) (a : ℤ × ℤ) (m : ℕ) :
    ∀ n : ℕ, rqPow D a (m * n) = rqPow D (rqPow D a m) n
  | 0 => rfl
  | n + 1 => by
    rw [Nat.mul_succ, rqPow_add, rqPow_mul D a m n, rqPow]

/-- Multiplication in `(ZMod M)[√D]`. -/
def rqMulMod (D : ℤ) (M : ℕ) (a b : ZMod M × ZMod M) : ZMod M × ZMod M :=
  (a.1 * b.1 + (D : ZMod M) * a.2 * b.2, a.1 * b.2 + a.2 * b.1)

/-- Powers in `(ZMod M)[√D]`. -/
def rqPowMod (D : ℤ) (M : ℕ) (a : ZMod M × ZMod M) : ℕ → ZMod M × ZMod M
  | 0 => (1, 0)
  | n + 1 => rqMulMod D M (rqPowMod D M a n) a

def rqCast (M : ℕ) (a : ℤ × ℤ) : ZMod M × ZMod M :=
  ((a.1 : ZMod M), (a.2 : ZMod M))

theorem rqCast_mul (D : ℤ) (M : ℕ) (a b : ℤ × ℤ) :
    rqCast M (rqMul D a b) = rqMulMod D M (rqCast M a) (rqCast M b) := by
  ext <;> dsimp [rqCast, rqMul, rqMulMod] <;> push_cast <;> ring

theorem rqCast_pow (D : ℤ) (M : ℕ) (a : ℤ × ℤ) :
    ∀ n : ℕ, rqCast M (rqPow D a n) = rqPowMod D M (rqCast M a) n
  | 0 => by ext <;> simp [rqCast, rqPow, rqPowMod]
  | n + 1 => by rw [rqPow, rqCast_mul, rqCast_pow D M a n, rqPowMod]

private theorem rqPowMod_one (D : ℤ) (M : ℕ) :
    ∀ n : ℕ, rqPowMod D M (1, 0) n = (1, 0)
  | 0 => rfl
  | n + 1 => by
    rw [rqPowMod, rqPowMod_one D M n]
    ext <;> dsimp [rqMulMod] <;> ring

/-- **Theorem T1-2 (General Real-Quadratic Circle-Group Period
Kill)**:
    If `ε^P ≡ (1, 0) (mod M)` with `1 ≤ M`, `2 ∣ M`, `1 ≤ P`, and no residue `r < P` gives
    `U_r ≡ 0 (mod M)` with `V_r` odd, then NO `k : ℕ` can satisfy
    `M ∣ (α₀ * ε^k).1` and `Odd (α₀ * ε^k).2`. -/
theorem realQuad_circle_period_kill {D : ℤ} {M P : ℕ} (hM : 1 ≤ M) (hP : 1 ≤ P) (h2M : 2 ∣ M)
    (α₀ ε : ℤ × ℤ)
    (hper : rqPowMod D M (rqCast M ε) P = (1, 0))
    (hcheck : ∀ r ∈ Finset.range P,
       (rqMulMod D M (rqCast M α₀) (rqPowMod D M (rqCast M ε) r)).1 = 0 →
       Even ((rqMulMod D M (rqCast M α₀) (rqPowMod D M (rqCast M ε) r)).2.val)) :
    ∀ k : ℕ, (M : ℤ) ∣ (rqMul D α₀ (rqPow D ε k)).1 →
       ¬ Odd (rqMul D α₀ (rqPow D ε k)).2 := by
  intro k hMdvd hOdd
  haveI : NeZero M := ⟨by omega⟩
  have hred : rqCast M (rqPow D ε k) = rqPowMod D M (rqCast M ε) (k % P) := by
    have hdiv : k = P * (k / P) + k % P := (Nat.div_add_mod k P).symm
    conv_lhs => rw [hdiv, rqPow_add, rqPow_mul, rqCast_mul, rqCast_pow, rqCast_pow,
       rqCast_pow, hper, rqPowMod_one]
    ext <;> dsimp [rqMulMod] <;> ring
  have hcast : rqCast M (rqMul D α₀ (rqPow D ε k)) =
       rqMulMod D M (rqCast M α₀) (rqPowMod D M (rqCast M ε) (k % P)) := by
    rw [rqCast_mul, hred]
  have h1 : (rqMulMod D M (rqCast M α₀) (rqPowMod D M (rqCast M ε) (k % P))).1 = 0 := by
    have h0 : ((rqMul D α₀ (rqPow D ε k)).1 : ZMod M) = 0 :=
      (ZMod.intCast_zmod_eq_zero_iff_dvd _ M).mpr hMdvd
    have heq : ((rqMul D α₀ (rqPow D ε k)).1 : ZMod M) =
        (rqMulMod D M (rqCast M α₀) (rqPowMod D M (rqCast M ε) (k % P))).1 :=
      congr_arg Prod.fst hcast
    exact heq.symm.trans h0
  have hEven_val' : Even ((rqMulMod D M (rqCast M α₀) (rqPowMod D M (rqCast M ε) (k % P))).2.val) :=
    hcheck (k % P) (Finset.mem_range.mpr (Nat.mod_lt k (by omega))) h1
  have heq2 : ((rqMul D α₀ (rqPow D ε k)).2 : ZMod M) =
      (rqMulMod D M (rqCast M α₀) (rqPowMod D M (rqCast M ε) (k % P))).2 :=
    congr_arg Prod.snd hcast
  have hEven_val : Even ((rqMul D α₀ (rqPow D ε k)).2 : ZMod M).val := by
    rwa [heq2]
  set v : ℤ := (rqMul D α₀ (rqPow D ε k)).2
  have hcast_val : (((v : ZMod M).val : ℤ) : ZMod M) = (v : ZMod M) := by
    push_cast
    exact ZMod.natCast_zmod_val (v : ZMod M)
  have hMsub : (M : ℤ) ∣ v - ((v : ZMod M).val : ℤ) :=
    (ZMod.intCast_eq_intCast_iff_dvd_sub ((v : ZMod M).val : ℤ) v M).mp hcast_val
  have h2sub : (2 : ℤ) ∣ v - ((v : ZMod M).val : ℤ) :=
    dvd_trans (by exact_mod_cast h2M) hMsub
  obtain ⟨q, hq⟩ := h2sub
  obtain ⟨a, ha⟩ := hEven_val
  obtain ⟨b, hb⟩ := hOdd
  omega

/-! ## 4. Theorem T1-3: Square Bases `y = z^2` (Principal Class, All
Even `z ≥ 2`) -/

/-- Universal alternating binomial transform `∑_{j=0}^r C(r, j) *
(-1)^(r - j) * c^j * a j`. -/
def binomAlt (a : ℕ → ℤ) (c : ℤ) (r : ℕ) : ℤ :=
  ∑ j ∈ Finset.range (r + 1), (Nat.choose r j : ℤ) * (-1) ^ (r - j) * c ^ j * a j

private theorem binomAlt_shift (a : ℕ → ℤ) (c : ℤ) (r : ℕ) :
    binomAlt a c (r + 1) + binomAlt a c r = c * binomAlt (fun j => a (j + 1)) c r := by
  dsimp only [binomAlt]
  rw [Finset.sum_range_succ'
         (fun j => (Nat.choose (r + 1) j : ℤ) * (-1) ^ (r + 1 - j) * c ^ j * a j) (r + 1)]
  simp only [Nat.choose_zero_right, Nat.cast_one, one_mul, Nat.sub_zero, pow_zero,
    Nat.succ_sub_succ_eq_sub]
  have hsplit :
       ∑ k ∈ Finset.range (r + 1),
         (Nat.choose (r + 1) (k + 1) : ℤ) * (-1) ^ (r - k) * c ^ (k + 1) * a (k + 1)
       = (∑ k ∈ Finset.range (r + 1),
           (Nat.choose r k : ℤ) * (-1) ^ (r - k) * c ^ (k + 1) * a (k + 1)) +
         (∑ k ∈ Finset.range (r + 1),
           (Nat.choose r (k + 1) : ℤ) * (-1) ^ (r - k) * c ^ (k + 1) * a (k + 1)) := by
    rw [← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun k _ => ?_
    rw [Nat.choose_succ_succ]; push_cast; ring
  rw [hsplit]
  have h1 :
       ∑ k ∈ Finset.range (r + 1),
         (Nat.choose r k : ℤ) * (-1) ^ (r - k) * c ^ (k + 1) * a (k + 1)
       = c * ∑ k ∈ Finset.range (r + 1),
           (Nat.choose r k : ℤ) * (-1) ^ (r - k) * c ^ k * a (k + 1) := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun k _ => ?_
    rw [pow_succ]; ring
  have h2 :
       ∑ k ∈ Finset.range (r + 1),
         (Nat.choose r (k + 1) : ℤ) * (-1) ^ (r - k) * c ^ (k + 1) * a (k + 1)
       = -(∑ k ∈ Finset.range r,
           (Nat.choose r (k + 1) : ℤ) * (-1) ^ (r - (k + 1)) * c ^ (k + 1) * a (k + 1)) := by
    rw [Finset.sum_range_succ, Nat.choose_eq_zero_of_lt (Nat.lt_succ_self r)]
    simp only [Nat.cast_zero, zero_mul, add_zero, ← Finset.sum_neg_distrib]
    refine Finset.sum_congr rfl fun k hk => ?_
    have hlt : k < r := Finset.mem_range.mp hk
    have hpow : (-1 : ℤ) ^ (r - k) = -((-1 : ℤ) ^ (r - (k + 1))) := by
       rw [show r - k = (r - (k + 1)) + 1 by omega, pow_succ]; ring
    rw [hpow]; ring
  have h3 :
       ∑ j ∈ Finset.range (r + 1), (Nat.choose r j : ℤ) * (-1) ^ (r - j) * c ^ j * a j
       = (∑ k ∈ Finset.range r,
           (Nat.choose r (k + 1) : ℤ) * (-1) ^ (r - (k + 1)) * c ^ (k + 1) * a (k + 1)) +
         (-1) ^ r * a 0 := by
    rw [Finset.sum_range_succ'
           (fun j => (Nat.choose r j : ℤ) * (-1) ^ (r - j) * c ^ j * a j) r]
    simp only [Nat.choose_zero_right, Nat.cast_one, one_mul, Nat.sub_zero, pow_zero, mul_one]
  rw [h1, h2, h3, pow_succ]
  ring

private theorem binomAlt_recurrence {a : ℕ → ℤ} {c : ℤ}
    (hrec : ∀ j : ℕ, a (j + 2) = c * a (j + 1) - a j) (r : ℕ) :
    binomAlt a c (r + 2) = (c ^ 2 - 2) * binomAlt a c (r + 1) - binomAlt a c r := by
  have h1 := binomAlt_shift a c r
  have h2 := binomAlt_shift a c (r + 1)
  have h3 := binomAlt_shift (fun j => a (j + 1)) c r
  have h4 : binomAlt (fun j => a (j + 2)) c r =
       c * binomAlt (fun j => a (j + 1)) c r - binomAlt a c r := by
    dsimp only [binomAlt]
    rw [Finset.mul_sum, ← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [hrec j]; ring
  linear_combination h2 + c * h3 + c ^ 2 * h4 - c ^ 2 * h1 + h1

/-- Auxiliary recurrence `a (j + 2) = 2 * z * a (j + 1) - a j`. -/
def sqAuxSeq (z a1 : ℤ) : ℕ → ℤ
  | 0 => 2 * z ^ 3
  | 1 => a1
  | n + 2 => 2 * z * sqAuxSeq z a1 (n + 1) - sqAuxSeq z a1 n

/-- Positive even branch `U_{2r - 2}(z)` for `r : ℕ` (`r = 0 ↦ U_{-2} =
2z^3`, `r = 1 ↦ U_0 = 2z`). -/
def sqBasePos (z : ℤ) : ℕ → ℤ
  | 0 => 2 * z ^ 3
  | 1 => 2 * z
  | r + 2 => (4 * z ^ 2 - 2) * sqBasePos z (r + 1) - sqBasePos z r

/-- Negative even branch `U_{-2r - 2}(z)` for `r : ℕ` (`r = 0 ↦ U_{-2}
= 2z^3`, `r = 1 ↦ U_{-4}`). -/
def sqBaseNeg (z : ℤ) : ℕ → ℤ
  | 0 => 2 * z ^ 3
  | 1 => 8 * z ^ 5 - 4 * z ^ 3 - 2 * z
  | r + 2 => (4 * z ^ 2 - 2) * sqBaseNeg z (r + 1) - sqBaseNeg z r

/-- Odd-index recurrence `U_{2k + 1}` or `U_{-2k - 1}`: `S(k + 2) =
(4z^2 - 2) S(k + 1) - S(k)`. -/
def sqBaseOdd (z u0 u1 : ℤ) : ℕ → ℤ
  | 0 => u0
  | 1 => u1
  | k + 2 => (4 * z ^ 2 - 2) * sqBaseOdd z u0 u1 (k + 1) - sqBaseOdd z u0 u1 k

/-- **Odd-Index Kill**: Any sequence with `S(k + 2) = (4z^2 - 2) S(k +
1) - S(k)` and odd
    initial terms (`U_1 = 3z^2 - 1, U_3 = 12z^4 - 11z^2 + 1`, or `U_{-1} = z^2 + 1, U_{-3} = 4z^4 - z^2 - 1`
    for even `z`) is ALWAYS odd, hence never equals `2 * z^(2t)`. -/
theorem h2_square_base_odd_impossible (z u0 u1 : ℤ) (h0 : Odd u0) (h1 : Odd u1) :
    ∀ k : ℕ, Odd (sqBaseOdd z u0 u1 k) := by
  intro k
  induction k using Nat.strong_induction_on with
  | h k ih =>
    match k with
    | 0 => exact h0
    | 1 => exact h1
    | m + 2 =>
       obtain ⟨a, ha⟩ := ih m (by omega)
       dsimp only [sqBaseOdd]
       refine ⟨(2 * z ^ 2 - 1) * sqBaseOdd z u0 u1 (m + 1) - a - 1, ?_⟩
       rw [ha]; ring

private theorem sqBasePos_eq_binom (z : ℤ) :
    ∀ r : ℕ, sqBasePos z r = binomAlt (sqAuxSeq z (z ^ 2 + 1)) (2 * z) r := by
  intro r
  induction r using Nat.strong_induction_on with
  | h r ih =>
    match r with
    | 0 => simp [sqBasePos, binomAlt, sqAuxSeq]
    | 1 =>
       simp only [sqBasePos, binomAlt, Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty,
         zero_add, Nat.choose_zero_right, Nat.choose_self, Nat.cast_one, Nat.sub_zero, Nat.sub_self,
         pow_zero, pow_one, one_mul, sqAuxSeq]
       ring
    | m + 2 =>
       have ih0 := ih m (by omega)
       have ih1 := ih (m + 1) (by omega)
       have hrec := binomAlt_recurrence (a := sqAuxSeq z (z ^ 2 + 1)) (c := 2 * z) (fun j => rfl) m
       dsimp only [sqBasePos]
       rw [ih0, ih1, hrec]
       ring

private theorem sqBaseNeg_eq_binom (z : ℤ) :
    ∀ r : ℕ, sqBaseNeg z r = binomAlt (sqAuxSeq z (4 * z ^ 4 - z ^ 2 - 1)) (2 * z) r := by
  intro r
  induction r using Nat.strong_induction_on with
  | h r ih =>
    match r with
    | 0 => simp [sqBaseNeg, binomAlt, sqAuxSeq]
    | 1 =>
       simp only [sqBaseNeg, binomAlt, Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty,
         zero_add, Nat.choose_zero_right, Nat.choose_self, Nat.cast_one, Nat.sub_zero, Nat.sub_self,
         pow_zero, pow_one, one_mul, sqAuxSeq]
       ring
    | m + 2 =>
       have ih0 := ih m (by omega)
       have ih1 := ih (m + 1) (by omega)
       have hrec := binomAlt_recurrence (a := sqAuxSeq z (4 * z ^ 4 - z ^ 2 - 1)) (c := 2 * z)
         (fun j => rfl) m
       dsimp only [sqBaseNeg]
       rw [ih0, ih1, hrec]
       ring

/-! ### Elementary `p`-adic Binomial Valuation Core (Handles Both `p =
2` and Odd `p ≥ 3`) -/

private theorem exists_pow_mul_not_dvd {p : ℕ} (hp : Nat.Prime p) :
    ∀ n : ℕ, 1 ≤ n → ∃ e u : ℕ, n = p ^ e * u ∧ ¬ p ∣ u := by
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro hn
    by_cases hpd : p ∣ n
    · obtain ⟨m, rfl⟩ := hpd
      have hm1 : 1 ≤ m := by
        rcases Nat.eq_zero_or_pos m with rfl | hm
        · simp at hn
        · exact hm
      have hmlt : m < p * m := lt_mul_of_one_lt_left (by omega) hp.one_lt
      obtain ⟨e, u, heq, hu⟩ := ih m hmlt hm1
      exact ⟨e + 1, u, by rw [heq, pow_succ']; ring, hu⟩
    · exact ⟨0, n, by simp, hpd⟩

private theorem two_pow_ge_add_two : ∀ a : ℕ, 2 ≤ a → a + 2 ≤ 2 ^ a
  | 0, h => by omega
  | 1, h => by omega
  | 2, _ => by norm_num
  | a + 3, _ => by
    have ih := two_pow_ge_add_two (a + 2) (by omega)
    rw [pow_succ]; omega

private theorem three_pow_ge_add_two : ∀ a : ℕ, 1 ≤ a → a + 2 ≤ 3 ^ a
  | 0, h => by omega
  | 1, _ => by norm_num
  | a + 2, _ => by
    have ih := three_pow_ge_add_two (a + 1) (by omega)
    rw [pow_succ]; omega

private theorem valuation_gap_strict {p m j a u : ℕ} (hp : Nat.Prime p) (hm : 1 ≤ m)
    (hm2 : p = 2 → 2 ≤ m) (hj : 2 ≤ j) (hfac : j = p ^ a * u) (hu : ¬ p ∣ u) :
    a + m + 1 ≤ j * m := by
  have hu1 : 1 ≤ u := by
    rcases Nat.eq_zero_or_pos u with rfl | h
    · exact absurd (dvd_zero p) hu
    · exact h
  rcases Nat.eq_zero_or_pos a with rfl | ha1
  · have h2m : 2 * m ≤ j * m := Nat.mul_le_mul_right m hj
    omega
  · by_cases hp2 : p = 2
    · subst hp2
      have hm2' : 2 ≤ m := hm2 rfl
      by_cases ha2 : a = 1
      · subst ha2
        have hj2 : 2 ≤ j := hj
        have h2m : 2 * m ≤ j * m := Nat.mul_le_mul_right m hj2
        omega
      · have hle : a + 2 ≤ j := by
          have h1 := two_pow_ge_add_two a (by omega)
          have h2 : 2 ^ a ≤ 2 ^ a * u := Nat.le_mul_of_pos_right _ hu1
          omega
        have hmul : (a + 2) * m ≤ j * m := Nat.mul_le_mul_right m hle
        have ham : a ≤ a * m := Nat.le_mul_of_pos_right a (by omega)
        have hring : (a + 2) * m = a * m + 2 * m := by ring
        omega
    · have hp3 : 3 ≤ p := by have := hp.two_le; omega
      have hle : a + 2 ≤ j := by
        have h1 := three_pow_ge_add_two a ha1
        have h2 : 3 ^ a ≤ p ^ a := Nat.pow_le_pow_left hp3 a
        have h3 : p ^ a ≤ p ^ a * u := Nat.le_mul_of_pos_right _ hu1
        omega
      have hmul : (a + 2) * m ≤ j * m := Nat.mul_le_mul_right m hle
      have ham : a ≤ a * m := Nat.le_mul_of_pos_right a (by omega)
      have hring : (a + 2) * m = a * m + 2 * m := by ring
      omega

private theorem pow_dvd_choose_mul_pow_strict {p v m r j : ℕ} (hp : Nat.Prime p)
    (hm : 1 ≤ m) (hm2 : p = 2 → 2 ≤ m) (hr : 1 ≤ r) (hj : 2 ≤ j) (hr_dvd : p ^ v ∣ r) :
    p ^ (v + m + 1) ∣ Nat.choose r j * p ^ (j * m) := by
  obtain ⟨a, u, hfac, hu⟩ := exists_pow_mul_not_dvd hp j (by omega)
  have hgap : a + m + 1 ≤ j * m := valuation_gap_strict hp hm hm2 hj hfac hu
  have hchoose : r * Nat.choose (r - 1) (j - 1) = Nat.choose r j * j := by
    obtain ⟨r', rfl⟩ : ∃ r', r = r' + 1 := ⟨r - 1, by omega⟩
    obtain ⟨j', rfl⟩ : ∃ j', j = j' + 1 := ⟨j - 1, by omega⟩
    suffices haux : ∀ a b : ℕ, (a + 1) * Nat.choose a b = Nat.choose (a + 1) (b + 1) * (b + 1) from
      haux r' j'
    intro a; induction a with
    | zero => intro b; cases b with | zero => simp | succ n => simp [Nat.choose_eq_zero_of_lt]
    | succ a ih =>
      intro b; cases b with
      | zero => simp [Nat.choose_one_right]
      | succ b =>
        have h1 := ih b
        have h2 := ih (b + 1)
        have h3 : Nat.choose (a + 1) (b + 1) = Nat.choose a b + Nat.choose a (b + 1) :=
          Nat.choose_succ_succ a b
        rw [Nat.choose_succ_succ (a + 1) (b + 1), Nat.choose_succ_succ a b]
        simp only [Nat.succ_eq_add_one]
        zify at h1 h2 h3 ⊢
        linear_combination h1 + h2 + ((b : ℤ) + 1) * h3
  have hdvd_lhs : p ^ (a + (v + m + 1)) ∣ r * Nat.choose (r - 1) (j - 1) * p ^ (j * m) := by
    have h1 : p ^ v ∣ r * Nat.choose (r - 1) (j - 1) := dvd_mul_of_dvd_left hr_dvd _
    have h2 : p ^ (a + m + 1) ∣ p ^ (j * m) := pow_dvd_pow p hgap
    have h3 := mul_dvd_mul h1 h2
    rwa [← pow_add, show v + (a + m + 1) = a + (v + m + 1) by omega] at h3
  have hdvd_lhs' : p ^ a * p ^ (v + m + 1) ∣ p ^ a * (u * (Nat.choose r j * p ^ (j * m))) := by
    have hrew : r * Nat.choose (r - 1) (j - 1) * p ^ (j * m) =
        p ^ a * (u * (Nat.choose r j * p ^ (j * m))) := by
      rw [hchoose, hfac]; ring
    rwa [← pow_add, ← hrew]
  have hcancel : p ^ (v + m + 1) ∣ u * (Nat.choose r j * p ^ (j * m)) :=
    (mul_dvd_mul_iff_left (pow_ne_zero a hp.ne_zero)).mp hdvd_lhs'
  have hcop : Nat.Coprime (p ^ (v + m + 1)) u :=
    (hp.coprime_iff_not_dvd.mpr hu).pow_left (v + m + 1)
  exact hcop.dvd_of_dvd_mul_left hcancel

/-- Core `z^2 ∣ r` theorem for ANY branch `a` with `a 0 = 2 * z^3` and
`a 1` coprime to `z`. -/
private theorem z2_dvd_r_of_binomAlt {z t r : ℕ} {a : ℕ → ℤ}
    (hz : 2 ≤ z) (heven : Even z) (ht : 2 ≤ t) (hr : 1 ≤ r)
    (ha0 : a 0 = 2 * (z : ℤ) ^ 3)
    (ha1_cop : ∀ p : ℕ, Nat.Prime p → p ∣ z → ¬ ((p : ℤ) ∣ a 1))
    (hdvd : 2 * (z : ℤ) ^ (2 * t) ∣ binomAlt a (2 * (z : ℤ)) r) :
    z ^ 2 ∣ r := by
  have hz_ne : z ≠ 0 := by omega
  have hr_ne : r ≠ 0 := by omega
  rw [← Nat.factorization_le_iff_dvd (pow_ne_zero 2 hz_ne) hr_ne]
  intro p
  rw [Nat.factorization_pow, Finsupp.smul_apply, smul_eq_mul]
  by_cases hpz : p ∣ z
  · by_cases hp : Nat.Prime p
    · set e := z.factorization p
      have he1 : 1 ≤ e := (hp.dvd_iff_one_le_factorization hz_ne).mp hpz
      have hp_ez : p ^ e ∣ z := Nat.ordProj_dvd z p
      obtain ⟨z', hz'⟩ := hp_ez
      have hpz'_not : ¬ p ∣ z' := by
        intro hdiv
        have hpe1 : p ^ (e + 1) ∣ z := by
          obtain ⟨q, rfl⟩ := hdiv
          exact ⟨q, by rw [hz', pow_succ]; ring⟩
        have hle := (hp.pow_dvd_iff_le_factorization hz_ne).mp hpe1
        omega
      by_contra hlt_fac
      have hlt : r.factorization p < 2 * e := by omega
      set v := r.factorization p
      have hpr_dvd : p ^ v ∣ r := Nat.ordProj_dvd r p
      obtain ⟨u, hu_eq⟩ := hpr_dvd
      have hpu_not : ¬ p ∣ u := by
        intro hdiv
        have hpv1 : p ^ (v + 1) ∣ r := by
          obtain ⟨q, rfl⟩ := hdiv
          exact ⟨q, by rw [hu_eq, pow_succ]; ring⟩
        have hle := (hp.pow_dvd_iff_le_factorization hr_ne).mp hpv1
        omega
      set m := if p = 2 then e + 1 else e
      have hm1 : 1 ≤ m := by dsimp [m]; split_ifs <;> omega
      have hm2 : p = 2 → 2 ≤ m := by intro h; dsimp [m]; rw [if_pos h]; omega
      -- Express `2 * z = p^m * w` with `¬ p ∣ w`
      have h2z_fac : ∃ w : ℕ, 2 * z = p ^ m * w ∧ ¬ p ∣ w := by
        by_cases hp2 : p = 2
        · refine ⟨z', ?_, hpz'_not⟩
          dsimp [m]; rw [if_pos hp2, pow_succ', hz', hp2]; ring
        · refine ⟨2 * z', ?_, ?_⟩
          · dsimp [m]; rw [if_neg hp2, hz']; ring
          · intro h2z'
            rcases hp.dvd_mul.mp h2z' with h2 | hz'd
            · have := Nat.le_of_dvd (by omega) h2
              have := hp.two_le; omega
            · exact hpz'_not hz'd
      obtain ⟨w, h2z_eq, hpw_not⟩ := h2z_fac
      have hpm_2z : (p : ℤ) ^ m ∣ 2 * (z : ℤ) := ⟨(w : ℤ), by exact_mod_cast h2z_eq⟩
      -- Target `2 * z^(2t)` is divisible by `p^(v + m + 1)`
      have htarg : (p : ℤ) ^ (v + m + 1) ∣ 2 * (z : ℤ) ^ (2 * t) := by
        have h1 : (p : ℤ) ^ m ∣ 2 * (z : ℤ) := hpm_2z
        have h2 : (p : ℤ) ^ ((2 * t - 1) * e) ∣ (z : ℤ) ^ (2 * t - 1) := by
          rw [pow_mul']; exact pow_dvd_pow_of_dvd ⟨(z' : ℤ), by exact_mod_cast hz'⟩ _
        have hmul : (p : ℤ) ^ (m + (2 * t - 1) * e) ∣ 2 * (z : ℤ) ^ (2 * t) := by
          rw [pow_add]
          have hpow : 2 * (z : ℤ) ^ (2 * t) = (2 * (z : ℤ)) * (z : ℤ) ^ (2 * t - 1) := by
            have hexp1 : 2 * t = (2 * t - 1) + 1 := by omega
            conv_lhs => rw [hexp1, pow_succ]
            ring
          rw [hpow]; exact mul_dvd_mul h1 h2
        have hexp : v + m + 1 ≤ m + (2 * t - 1) * e := by
          have : 3 * e ≤ (2 * t - 1) * e := Nat.mul_le_mul_right e (by omega)
          omega
        exact dvd_trans (pow_dvd_pow (p : ℤ) hexp) hmul
      -- `j = 0` term `2 * z^3` is divisible by `p^(v + m + 1)`
      have hj0 : (p : ℤ) ^ (v + m + 1) ∣ (-1 : ℤ) ^ r * a 0 := by
        rw [ha0]
        have h2 : (p : ℤ) ^ (2 * e) ∣ (z : ℤ) ^ 2 := by
          rw [pow_mul']; exact pow_dvd_pow_of_dvd ⟨(z' : ℤ), by exact_mod_cast hz'⟩ 2
        have hmul : (p : ℤ) ^ (m + 2 * e) ∣ 2 * (z : ℤ) ^ 3 := by
          rw [pow_add, show 2 * (z : ℤ) ^ 3 = (2 * (z : ℤ)) * (z : ℤ) ^ 2 by ring]
          exact mul_dvd_mul hpm_2z h2
        exact dvd_mul_of_dvd_right (dvd_trans (pow_dvd_pow (p : ℤ) (by omega)) hmul) _
      -- Split `binomAlt` into `j = 0`, `j = 1`, and `j ≥ 2`
      obtain ⟨r', rfl⟩ : ∃ r', r = r' + 1 := ⟨r - 1, by omega⟩
      have hfull : (p : ℤ) ^ (v + m + 1) ∣ binomAlt a (2 * (z : ℤ)) (r' + 1) :=
        dvd_trans htarg hdvd
      dsimp only [binomAlt] at hfull
      rw [Finset.sum_range_succ'
            (fun j => (Nat.choose (r' + 1) j : ℤ) * (-1) ^ (r' + 1 - j) * (2 * (z : ℤ)) ^ j * a j)
            (r' + 1)] at hfull
      simp only [Nat.choose_zero_right, Nat.cast_one, one_mul, mul_one, Nat.sub_zero, pow_zero,
        Nat.succ_sub_succ_eq_sub] at hfull
      rw [Finset.sum_range_succ'
            (fun k => (Nat.choose (r' + 1) (k + 1) : ℤ) * (-1) ^ (r' - k) * (2 * (z : ℤ)) ^ (k + 1) * a (k + 1))
            r'] at hfull
      simp only [zero_add, Nat.choose_one_right, Nat.sub_zero, pow_one] at hfull
      have htail : (p : ℤ) ^ (v + m + 1) ∣
          ∑ x ∈ Finset.range r',
            (Nat.choose (r' + 1) (x + 2) : ℤ) * (-1) ^ (r' - (x + 1)) * (2 * (z : ℤ)) ^ (x + 2) * a (x + 2) := by
        refine Finset.dvd_sum fun x _ => ?_
        set j := x + 2
        have hch : (p : ℤ) ^ (v + m + 1) ∣ (Nat.choose (r' + 1) j : ℤ) * (p : ℤ) ^ (j * m) := by
          exact_mod_cast pow_dvd_choose_mul_pow_strict hp hm1 hm2 (by omega) (by omega) ⟨u, hu_eq⟩
        have h2z_j : (p : ℤ) ^ (j * m) ∣ (2 * (z : ℤ)) ^ j := by
          rw [pow_mul']; exact pow_dvd_pow_of_dvd hpm_2z j
        obtain ⟨q, hq⟩ := h2z_j
        rw [hq]
        have hrew : (Nat.choose (r' + 1) j : ℤ) * (-1) ^ (r' - (x + 1)) * ((p : ℤ) ^ (j * m) * q) * a j =
            ((Nat.choose (r' + 1) j : ℤ) * (p : ℤ) ^ (j * m)) * ((-1) ^ (r' - (x + 1)) * q * a j) := by ring
        rw [hrew]
        exact dvd_mul_of_dvd_left hch _
      have hj1 : (p : ℤ) ^ (v + m + 1) ∣
          ((r' + 1 : ℕ) : ℤ) * (-1) ^ r' * (2 * (z : ℤ)) * a 1 := by
        have h1 := dvd_sub hfull hj0
        simp only [add_sub_cancel_right] at h1
        have h2 := dvd_sub h1 htail
        simpa only [add_sub_cancel_left] using h2
      -- Contradiction: `((r' + 1) * (2 * z) * a 1) = p^(v + m) * (u * w * a 1)` with `p ∤ u * w * a 1`
      have hsign : (p : ℤ) ^ (v + m + 1) ∣ ((r' + 1 : ℕ) : ℤ) * (2 * (z : ℤ)) * a 1 := by
        have hrew : ((r' + 1 : ℕ) : ℤ) * (2 * (z : ℤ)) * a 1 =
            (-1) ^ r' * (((r' + 1 : ℕ) : ℤ) * (-1) ^ r' * (2 * (z : ℤ)) * a 1) := by
          have : (-1 : ℤ) ^ r' * (-1 : ℤ) ^ r' = 1 := by rw [← mul_pow]; norm_num
          linear_combination -(((r' + 1 : ℕ) : ℤ) * (2 * (z : ℤ)) * a 1) * this
        rw [hrew]; exact dvd_mul_of_dvd_right hj1 _
      have hfac_int : ((r' + 1 : ℕ) : ℤ) * (2 * (z : ℤ)) * a 1 =
          (p : ℤ) ^ (v + m) * ((u : ℤ) * (w : ℤ) * a 1) := by
        have hr_z : ((r' + 1 : ℕ) : ℤ) = (p : ℤ) ^ v * (u : ℤ) := by exact_mod_cast hu_eq
        have h2z_z : 2 * (z : ℤ) = (p : ℤ) ^ m * (w : ℤ) := by exact_mod_cast h2z_eq
        rw [hr_z, h2z_z, pow_add]; ring
      rw [hfac_int, pow_succ] at hsign
      have hp_dvd_prod : (p : ℤ) ∣ (u : ℤ) * (w : ℤ) * a 1 :=
        (mul_dvd_mul_iff_left (pow_ne_zero (v + m) (by exact_mod_cast hp.ne_zero))).mp hsign
      have hp_prime_int : Prime (p : ℤ) := Nat.prime_iff_prime_int.mp hp
      rcases hp_prime_int.dvd_or_dvd hp_dvd_prod with huw | ha1_d
      · rcases hp_prime_int.dvd_or_dvd huw with hu_d | hw_d
        · exact hpu_not (Int.natCast_dvd_natCast.mp hu_d)
        · exact hpw_not (Int.natCast_dvd_natCast.mp hw_d)
      · exact ha1_cop p hp hpz ha1_d
    · rw [Nat.factorization_eq_zero_of_not_prime z hp]; simp
  · rw [Nat.factorization_eq_zero_of_not_dvd hpz]; simp

/-! ### Archimedean Lower Bounds & Principal-Class Square-Base Kills
-/

private theorem sqBasePos_growth {z : ℤ} (hz : 2 ≤ z) :
    ∀ r : ℕ, 2 ≤ r → sqBasePos z (r - 1) < sqBasePos z r ∧ 2 * z ^ (2 * r - 1) ≤ sqBasePos z r := by
  intro r
  induction r with
  | zero => intro h; omega
  | succ r ih =>
    intro hr
    by_cases hr2 : r + 1 = 2
    · rw [hr2]
      change sqBasePos z 1 < sqBasePos z 2 ∧ 2 * z ^ 3 ≤ sqBasePos z 2
      have h2 : sqBasePos z 2 = 6 * z ^ 3 - 4 * z := by
        dsimp [sqBasePos]; ring
      have h1 : sqBasePos z 1 = 2 * z := rfl
      rw [h2, h1]
      have hz2 : 4 ≤ z ^ 2 := by
        calc (4 : ℤ) = 2 * 2 := by norm_num
          _ ≤ z * z := mul_le_mul hz hz (by omega) (by omega)
          _ = z ^ 2 := by ring
      have hz3 : 4 * z ≤ z ^ 3 := by
        calc 4 * z ≤ z ^ 2 * z := mul_le_mul_of_nonneg_right hz2 (by omega)
          _ = z ^ 3 := by ring
      constructor <;> linarith
    · have hr' : 2 ≤ r := by omega
      obtain ⟨hlt, hge⟩ := ih hr'
      have hstep : sqBasePos z (r + 1) = (4 * z ^ 2 - 2) * sqBasePos z r - sqBasePos z (r - 1) := by
        obtain ⟨k, hk⟩ : ∃ k, r = k + 1 := ⟨r - 1, by omega⟩
        rw [hk]; rfl
      have hpos : 0 < sqBasePos z r := lt_of_lt_of_le (by positivity) hge
      have h4z2 : z ^ 2 + 1 ≤ 4 * z ^ 2 - 3 := by
        have : 4 ≤ z ^ 2 := by
          calc (4 : ℤ) = 2 * 2 := by norm_num
            _ ≤ z * z := mul_le_mul hz hz (by omega) (by omega)
            _ = z ^ 2 := by ring
        linarith
      have hbig : (z ^ 2 + 1) * sqBasePos z r ≤ (4 * z ^ 2 - 3) * sqBasePos z r :=
        mul_le_mul_of_nonneg_right h4z2 (by linarith)
      have hbound : (z ^ 2 + 1) * sqBasePos z r < sqBasePos z (r + 1) := by
        rw [hstep]; linarith
      have hz2_ge : z ^ 2 * (2 * z ^ (2 * r - 1)) ≤ z ^ 2 * sqBasePos z r :=
        mul_le_mul_of_nonneg_left hge (sq_nonneg z)
      have hpow_eq : z ^ 2 * (2 * z ^ (2 * r - 1)) = 2 * z ^ (2 * (r + 1) - 1) := by
        have : 2 * (r + 1) - 1 = 2 + (2 * r - 1) := by omega
        rw [this, pow_add]; ring
      constructor
      · change sqBasePos z r < sqBasePos z (r + 1)
        have : sqBasePos z r ≤ (z ^ 2 + 1) * sqBasePos z r := by
          have : 1 ≤ z ^ 2 + 1 := by linarith [sq_nonneg z]
          simpa using mul_le_mul_of_nonneg_right this (by linarith : 0 ≤ sqBasePos z r)
        linarith
      · linarith

private theorem sqBaseNeg_growth {z : ℤ} (hz : 2 ≤ z) :
    ∀ r : ℕ, 1 ≤ r → sqBaseNeg z (r - 1) < sqBaseNeg z r ∧ 2 * z ^ (2 * r + 3) ≤ sqBaseNeg z r := by
  intro r
  induction r with
  | zero => intro h; omega
  | succ r ih =>
    intro hr
    by_cases hr1 : r = 0
    · subst hr1
      change sqBaseNeg z 0 < sqBaseNeg z 1 ∧ 2 * z ^ 5 ≤ sqBaseNeg z 1
      dsimp [sqBaseNeg]
      have hz2 : 4 ≤ z ^ 2 := by
        calc (4 : ℤ) = 2 * 2 := by norm_num
          _ ≤ z * z := mul_le_mul hz hz (by omega) (by omega)
          _ = z ^ 2 := by ring
      have hz3 : 4 * z ≤ z ^ 3 := by
        calc 4 * z ≤ z ^ 2 * z := mul_le_mul_of_nonneg_right hz2 (by omega)
          _ = z ^ 3 := by ring
      have hz5 : 4 * z ^ 3 ≤ z ^ 5 := by
        calc 4 * z ^ 3 ≤ z ^ 2 * z ^ 3 := mul_le_mul_of_nonneg_right hz2 (by positivity)
          _ = z ^ 5 := by ring
      constructor <;> linarith
    · have hr' : 1 ≤ r := by omega
      obtain ⟨hlt, hge⟩ := ih hr'
      have hstep : sqBaseNeg z (r + 1) = (4 * z ^ 2 - 2) * sqBaseNeg z r - sqBaseNeg z (r - 1) := by
        obtain ⟨k, hk⟩ : ∃ k, r = k + 1 := ⟨r - 1, by omega⟩
        rw [hk]; rfl
      have hpos : 0 < sqBaseNeg z r := lt_of_lt_of_le (by positivity) hge
      have h4z2 : z ^ 2 + 1 ≤ 4 * z ^ 2 - 3 := by
        have : 4 ≤ z ^ 2 := by
          calc (4 : ℤ) = 2 * 2 := by norm_num
            _ ≤ z * z := mul_le_mul hz hz (by omega) (by omega)
            _ = z ^ 2 := by ring
        linarith
      have hbig : (z ^ 2 + 1) * sqBaseNeg z r ≤ (4 * z ^ 2 - 3) * sqBaseNeg z r :=
        mul_le_mul_of_nonneg_right h4z2 (by linarith)
      have hbound : (z ^ 2 + 1) * sqBaseNeg z r < sqBaseNeg z (r + 1) := by
        rw [hstep]; linarith
      have hz2_ge : z ^ 2 * (2 * z ^ (2 * r + 3)) ≤ z ^ 2 * sqBaseNeg z r :=
        mul_le_mul_of_nonneg_left hge (sq_nonneg z)
      have hpow_eq : z ^ 2 * (2 * z ^ (2 * r + 3)) = 2 * z ^ (2 * (r + 1) + 3) := by
        have : 2 * (r + 1) + 3 = 2 + (2 * r + 3) := by omega
        rw [this, pow_add]; ring
      constructor
      · change sqBaseNeg z r < sqBaseNeg z (r + 1)
        have : sqBaseNeg z r ≤ (z ^ 2 + 1) * sqBaseNeg z r := by
          have : 1 ≤ z ^ 2 + 1 := by linarith [sq_nonneg z]
          simpa using mul_le_mul_of_nonneg_right this (by linarith : 0 ≤ sqBaseNeg z r)
        linarith
      · linarith

/-- **Theorem T1-3a (Square Bases `y = z^2`, Principal Positive
Branch)**:
    For EVERY even `z ≥ 2`, `t ≥ 2`, and `r : ℕ`, if `sqBasePos z r = 2 * z^(2t)`,
    then `z^2 ∣ r` and `z^2 ≤ t` (killing all `2 ≤ t < y`). -/
theorem h2_square_base_principal_pos_kill {z t r : ℕ} (hz : 2 ≤ z) (heven : Even z) (ht : 2 ≤ t)
    (heq : sqBasePos (z : ℤ) r = 2 * (z : ℤ) ^ (2 * t)) :
    z ^ 2 ∣ r ∧ z ^ 2 ≤ t := by
  have hr1 : 1 ≤ r := by
    by_contra hr0
    have h0 : r = 0 := by omega
    subst h0
    dsimp [sqBasePos] at heq
    have hpow : (z : ℤ) ^ 3 < (z : ℤ) ^ (2 * t) :=
      pow_lt_pow_right₀ (by exact_mod_cast (by omega : 1 < z)) (by omega)
    linarith
  have hdvd : z ^ 2 ∣ r := by
    apply z2_dvd_r_of_binomAlt (a := sqAuxSeq (z : ℤ) ((z : ℤ) ^ 2 + 1)) hz heven ht hr1 rfl
    · intro p hp hpz hpa
      have h1 : (p : ℤ) ∣ (z : ℤ) ^ 2 :=
        dvd_trans (Int.natCast_dvd_natCast.mpr hpz) (dvd_pow_self _ (by omega))
      have h2 : (p : ℤ) ∣ 1 := by
        have := dvd_sub hpa h1
        simpa [sqAuxSeq] using this
      have := Int.le_of_dvd (by omega) h2
      have := hp.two_le; omega
    · rw [← sqBasePos_eq_binom, heq]
  have hr_ge : z ^ 2 ≤ r := Nat.le_of_dvd (by omega) hdvd
  have hr2 : 2 ≤ r := by
    have : 4 ≤ z ^ 2 := by
      calc 4 = 2 * 2 := by norm_num
        _ ≤ z * z := Nat.mul_le_mul hz hz
        _ = z ^ 2 := by ring
    omega
  have hgrow := (sqBasePos_growth (z := (z : ℤ)) (by exact_mod_cast hz) r hr2).2
  rw [heq] at hgrow
  have hpow_le : z ^ (2 * r - 1) ≤ z ^ (2 * t) := by
    have hcast : (z : ℤ) ^ (2 * r - 1) ≤ (z : ℤ) ^ (2 * t) := by linarith
    exact_mod_cast hcast
  have hexp_le : 2 * r - 1 ≤ 2 * t :=
    (Nat.pow_le_pow_iff_right (by omega : 1 < z)).mp hpow_le
  exact ⟨hdvd, by omega⟩

/-- **Theorem T1-3b (Square Bases `y = z^2`, Principal Negative
Branch)**:
    For EVERY even `z ≥ 2`, `t ≥ 2`, and `r : ℕ`, if `sqBaseNeg z r = 2 * z^(2t)`,
    then `z^2 ∣ r` and `z^2 + 2 ≤ t` (killing all `2 ≤ t ≤ y + 1`). -/
theorem h2_square_base_principal_neg_kill {z t r : ℕ} (hz : 2 ≤ z) (heven : Even z) (ht : 2 ≤ t)
    (heq : sqBaseNeg (z : ℤ) r = 2 * (z : ℤ) ^ (2 * t)) :
    z ^ 2 ∣ r ∧ z ^ 2 + 2 ≤ t := by
  have hr1 : 1 ≤ r := by
    by_contra hr0
    have h0 : r = 0 := by omega
    subst h0
    dsimp [sqBaseNeg] at heq
    have hpow : (z : ℤ) ^ 3 < (z : ℤ) ^ (2 * t) :=
      pow_lt_pow_right₀ (by exact_mod_cast (by omega : 1 < z)) (by omega)
    linarith
  have hdvd : z ^ 2 ∣ r := by
    apply z2_dvd_r_of_binomAlt (a := sqAuxSeq (z : ℤ) (4 * (z : ℤ) ^ 4 - (z : ℤ) ^ 2 - 1)) hz heven ht hr1 rfl
    · intro p hp hpz hpa
      have hz2 : (p : ℤ) ∣ (z : ℤ) ^ 2 :=
        dvd_trans (Int.natCast_dvd_natCast.mpr hpz) (dvd_pow_self _ (by omega))
      have hz4 : (p : ℤ) ∣ 4 * (z : ℤ) ^ 4 :=
        dvd_mul_of_dvd_right (dvd_trans (Int.natCast_dvd_natCast.mpr hpz) (dvd_pow_self _ (by omega))) 4
      have h1 : (p : ℤ) ∣ 1 := by
        have := dvd_sub (dvd_sub hz4 hz2) hpa
        have hrew : 4 * (z : ℤ) ^ 4 - (z : ℤ) ^ 2 - (4 * (z : ℤ) ^ 4 - (z : ℤ) ^ 2 - 1) = 1 := by ring
        simpa [sqAuxSeq, hrew] using this
      have := Int.le_of_dvd (by omega) h1
      have := hp.two_le; omega
    · rw [← sqBaseNeg_eq_binom, heq]
  have hr_ge : z ^ 2 ≤ r := Nat.le_of_dvd (by omega) hdvd
  have hgrow := (sqBaseNeg_growth (z := (z : ℤ)) (by exact_mod_cast hz) r hr1).2
  rw [heq] at hgrow
  have hpow_le : z ^ (2 * r + 3) ≤ z ^ (2 * t) := by
    have hcast : (z : ℤ) ^ (2 * r + 3) ≤ (z : ℤ) ^ (2 * t) := by linarith
    exact_mod_cast hcast
  have hexp_le : 2 * r + 3 ≤ 2 * t :=
    (Nat.pow_le_pow_iff_right (by omega : 1 < z)).mp hpow_le
  exact ⟨hdvd, by omega⟩


end GoormaghtighH2RealQuad

-- === DEP: h2_small_unit_and_squares.lean ===
-- Extracted 2026-12-17 from Bank_them_1_mkdg.pdf (31 pages, single file).
-- UNCHECKED: committed before check, queued as item 24. The PDF claim
-- "zero sorry, zero nlinarith, standard axioms only" is unverified, and
-- the file as extracted contains one real nlinarith use (in
-- h2_square_base_level2_pos_squeeze, immediately redone without it).
-- WARNINGS: (1) `import h2_real_quad_theory1` is not a module in this
-- repo (flat files); checking needs concatenation or a module setup, and
-- h2_real_quad_theory1.lean itself is still UNCHECKED. (2) Full
-- `import Mathlib`; narrow imports needed before checking.
-- (3) #print axioms lines at the end are banned in desk submissions.
-- (4) reduced_forms_count_lt proves only the elementary sum bound; the
-- class-number implication in its doc comment is not formalised.
-- (5) Level-2 squeezes assume Even z; h2_square_base_nonprincipal_elim
-- concludes only the existence of the principal representative u0 = 2z.
-- Credit: Gemini (Google) Neon High — theorem guidance.

/-! # Goormaghtigh H2 (`n = 2t ≥ 4`) — Small-Unit Annihilation, Richaud–Degert Families & Square-Base Squeeze

Zero `sorry`, zero `nlinarith`, standard axioms only.

Main theorems:
  1. `nagell_dual_number_descent`:
       General Nagell descent + Dual-Number Sign Lock in `ℤ[√D]`.
  2. `h2_small_unit_impossible` (**Breakthrough 1**):
       For every even `y ≥ 4` and `t ≥ 1`, if `T^2 - (y - 1) * W^2 = 1` has `1 < T`,
       `2 * T < y - 1`, and `2 ≤ W`, then `x^2 + x + 1 ≠ repunit y (2 * t)`.
  3. `h2_m2_sub_one_impossible`, `h2_m2_add_two_impossible`, `h2_m2_add_three_impossible`
     (**Breakthrough 3**):
       Unconditionally kills `y = m^2 - 1` (`m ≥ 3` odd), `y = m^2 + 2` (`m ≥ 4` even),
       and `y = m^2 + 3` (`m ≥ 5` odd) for ALL `t ≥ 1`.
  4. `h2_square_base_nonprincipal_elim`, `h2_square_base_level2_pos_squeeze`,
     `h2_square_base_level2_neg_squeeze`, `reduced_forms_count_lt` (**Breakthrough 2**):
       Eliminates all non-principal Pell classes on even square bases `y = z^2` (`z ≥ 4`),
       proves the Level-2 `z^4`-adic squeeze `z^4 < 16 * t` on both principal branches,
       and proves the elementary counting bound `#(odd-middle reduced forms with a < y) < y^2 / 2`. -/

namespace GoormaghtighH2SmallUnit

open GoormaghtighH2RealQuad

/-! ## 1. Nagell Descent & Dual-Number Sign Lock (`ℤ[√D]`) -/

private theorem sq_lt_of_pos {a b : ℤ} (ha : 0 ≤ a) (hb : 0 ≤ b) (h : a ^ 2 < b ^ 2) : a < b := by
  by_contra hge
  have hle : b ≤ a := by omega
  have hsq : b ^ 2 ≤ a ^ 2 := by
    rw [sq, sq]; exact mul_le_mul hle hle hb ha
  omega

private theorem sq_le_of_pos {a b : ℤ} (ha : 0 ≤ a) (hb : 0 ≤ b) (h : a ^ 2 ≤ b ^ 2) : a ≤ b := by
  by_contra hgt
  have hlt : b < a := by omega
  have hsq : b ^ 2 < a ^ 2 := by
    rw [sq, sq]; exact mul_lt_mul_of_le_of_lt_of_nonneg_of_pos hlt.le hlt hb (by omega)
  omega

/-- **Nagell Descent + Dual-Number Sign Lock**:
    Any positive solution `(u, v)` of `u^2 - D * v^2 = N` (`D ≥ 3`, `N ≥ 1`) with
    `D ∣ (u - 2) ∨ D ∣ (u - 2 * T)` descends under a Pell unit `T^2 - D * W^2 = 1`
    (`T ≥ 2`, `W ≥ 1`) to a minimal positive solution `(u₀, v₀)` satisfying
    `2 * u₀^2 ≤ N * (T + 1)` and `D ∣ (u₀ - 2) ∨ D ∣ (u₀ - 2 * T)`. -/
theorem nagell_dual_number_descent {D N T W : ℤ} (hD : 3 ≤ D) (hN : 1 ≤ N)
    (hT : 2 ≤ T) (hW : 1 ≤ W) (hunit : T ^ 2 - D * W ^ 2 = 1)
    {u v : ℤ} (hu : 0 < u) (hnorm : u ^ 2 - D * v ^ 2 = N)
    (hcong : D ∣ u - 2 ∨ D ∣ u - 2 * T) :
    ∃ u₀ v₀ : ℤ, 0 < u₀ ∧ u₀ ^ 2 - D * v₀ ^ 2 = N ∧
      2 * u₀ ^ 2 ≤ N * (T + 1) ∧ (D ∣ u₀ - 2 ∨ D ∣ u₀ - 2 * T) := by
  suffices h : ∀ n : ℕ, ∀ u v : ℤ, u.toNat = n → 0 < u → u ^ 2 - D * v ^ 2 = N →
      (D ∣ u - 2 ∨ D ∣ u - 2 * T) →
      ∃ u₀ v₀ : ℤ, 0 < u₀ ∧ u₀ ^ 2 - D * v₀ ^ 2 = N ∧
        2 * u₀ ^ 2 ≤ N * (T + 1) ∧ (D ∣ u₀ - 2 ∨ D ∣ u₀ - 2 * T) from
    h u.toNat u v rfl hu hnorm hcong
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro u v hn hu hnorm hcong
    by_cases hbound : 2 * u ^ 2 ≤ N * (T + 1)
    · exact ⟨u, v, hu, hnorm, hbound, hcong⟩
    · have hgt : N * (T + 1) < 2 * u ^ 2 := by omega
      set va : ℤ := |v|
      have hva_nonneg : 0 ≤ va := abs_nonneg v
      have hnorm_va : u ^ 2 - D * va ^ 2 = N := by
        dsimp only [va]; rw [sq_abs]; exact hnorm
      set u' : ℤ := T * u - D * W * va
      set v' : ℤ := T * va - W * u
      have hnorm' : u' ^ 2 - D * v' ^ 2 = N := by
        dsimp only [u', v']
        linear_combination (u ^ 2 - D * va ^ 2) * hunit + hnorm_va
      have hu'_pos : 0 < u' := by
        have hTu_pos : 0 < T * u := mul_pos (by omega) hu
        have hDWv_nonneg : 0 ≤ D * W * va := mul_nonneg (mul_nonneg (by omega) (by omega)) hva_nonneg
        have hsq_lt : (D * W * va) ^ 2 < (T * u) ^ 2 := by
          have hid : (T * u) ^ 2 - (D * W * va) ^ 2 = T ^ 2 * N + D * va ^ 2 := by
            linear_combination T ^ 2 * hnorm_va + D * va ^ 2 * hunit
          have hTN : 0 < T ^ 2 * N := mul_pos (by positivity) (by omega)
          have hDv : 0 ≤ D * va ^ 2 := mul_nonneg (by omega) (sq_nonneg va)
          linarith
        have hlt := sq_lt_of_pos hDWv_nonneg hTu_pos.le hsq_lt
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
        have hlt := sq_lt_of_pos hL_nonneg hR_nonneg hsq_lt
        dsimp only [u']; linarith
      have hcong' : D ∣ u' - 2 ∨ D ∣ u' - 2 * T := by
        rcases hcong with ⟨q, hq⟩ | ⟨q, hq⟩
        · right
          refine ⟨T * q - W * va, ?_⟩
          dsimp only [u']; linear_combination T * hq
        · left
          refine ⟨T * q + 2 * W ^ 2 - W * va, ?_⟩
          dsimp only [u']; linear_combination T * hq + 2 * hunit
      have hlt_nat : u'.toNat < n := by omega
      exact ih u'.toNat hlt_nat u' v' rfl hu'_pos hnorm' hcong'

private theorem two_mul_pow_sub_two_dvd {y t : ℕ} (hy : 2 ≤ y) :
    ((y : ℤ) - 1) ∣ 2 * (y : ℤ) ^ t - 2 := by
  have h1 : ((y : ℤ) - 1) ∣ (y : ℤ) ^ t - 1 := by
    simpa [one_pow] using sub_dvd_pow_sub_pow (y : ℤ) 1 t
  obtain ⟨q, hq⟩ := h1
  exact ⟨2 * q, by linear_combination 2 * hq⟩

private theorem sq_sub_sq_ne_mod4_two {a b c : ℤ} (hc : c % 4 = 2) :
    a ^ 2 - b ^ 2 ≠ c := by
  intro heq
  have ha : a = 2 * (a / 2) + a % 2 := (Int.mul_ediv_add_emod a 2).symm
  have hb : b = 2 * (b / 2) + b % 2 := (Int.mul_ediv_add_emod b 2).symm
  have hra : a % 2 = 0 ∨ a % 2 = 1 := by omega
  have hrb : b % 2 = 0 ∨ b % 2 = 1 := by omega
  rcases hra with ha0 | ha1 <;> rcases hrb with hb0 | hb1
  · rw [ha0] at ha; rw [hb0] at hb
    have h4 : (a ^ 2 - b ^ 2) % 4 = 0 := by
      have : a ^ 2 - b ^ 2 = 4 * ((a / 2) ^ 2 - (b / 2) ^ 2) := by
        linear_combination (a + 2 * (a / 2)) * ha - (b + 2 * (b / 2)) * hb
      omega
    omega
  · rw [ha0] at ha; rw [hb1] at hb
    have h4 : (a ^ 2 - b ^ 2) % 4 = 3 := by
      have : a ^ 2 - b ^ 2 = 4 * ((a / 2) ^ 2 - (b / 2) ^ 2 - b / 2) - 1 := by
        linear_combination (a + 2 * (a / 2)) * ha - (b + 2 * (b / 2) + 1) * hb
      omega
    omega
  · rw [ha1] at ha; rw [hb0] at hb
    have h4 : (a ^ 2 - b ^ 2) % 4 = 1 := by
      have : a ^ 2 - b ^ 2 = 4 * ((a / 2) ^ 2 + a / 2 - (b / 2) ^ 2) + 1 := by
        linear_combination (a + 2 * (a / 2) + 1) * ha - (b + 2 * (b / 2)) * hb
      omega
    omega
  · rw [ha1] at ha; rw [hb1] at hb
    have h4 : (a ^ 2 - b ^ 2) % 4 = 0 := by
      have : a ^ 2 - b ^ 2 = 4 * ((a / 2) ^ 2 + a / 2 - (b / 2) ^ 2 - b / 2) := by
        linear_combination (a + 2 * (a / 2) + 1) * ha - (b + 2 * (b / 2) + 1) * hb
      omega
    omega

/-! ## 2. Breakthrough 1: Universal Small-Unit Annihilation (`1 < T < (y - 1) / 2`, `W ≥ 2`) -/

/-- **Breakthrough 1 (Universal Small-Unit Annihilation Theorem)**:
    For EVERY even `y ≥ 4` and `t ≥ 1`, if `T^2 - (y - 1) * W^2 = 1` admits a solution
    with `2 ≤ T`, `2 * T < y - 1`, and `2 ≤ W`, then `x^2 + x + 1 ≠ repunit y (2 * t)`. -/
theorem h2_small_unit_impossible {x y t : ℕ} {T W : ℤ} (hy : 4 ≤ y) (heven : Even y) (ht : 1 ≤ t)
    (hT : 2 ≤ T) (hT_small : 2 * T < (y : ℤ) - 1) (hW : 2 ≤ W)
    (hunit : T ^ 2 - ((y : ℤ) - 1) * W ^ 2 = 1)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : False := by
  set D : ℤ := (y : ℤ) - 1
  set N : ℤ := 3 * (y : ℤ) + 1
  have hD_odd : D % 2 = 1 := by obtain ⟨k, rfl⟩ := heven; dsimp [D]; omega
  have hD9 : 9 ≤ D := by
    by_contra hlt
    have hD8 : D ≤ 8 := by omega
    have hT3 : T ≤ 3 := by omega
    have hTsq : T ^ 2 ≤ 9 := by
      have : T * T ≤ 3 * 3 := mul_le_mul hT3 hT3 (by omega) (by omega)
      linarith [sq T]
    have hWsq : 4 ≤ W ^ 2 := by
      have : 2 * 2 ≤ W * W := mul_le_mul hW hW (by omega) (by omega)
      linarith [sq W]
    have hDW : 12 ≤ D * W ^ 2 := by
      calc (12 : ℤ) = 3 * 4 := by norm_num
        _ ≤ D * W ^ 2 := mul_le_mul (by omega) hWsq (by omega) (by omega)
    linarith
  have hpell := pell_real_quad_eq (by omega) hsol
  have hu_pos : 0 < 2 * (y : ℤ) ^ t := by positivity
  have hcong : D ∣ 2 * (y : ℤ) ^ t - 2 := two_mul_pow_sub_two_dvd (by omega)
  obtain ⟨u₀, v₀, hu₀_pos, hnorm₀, hnag, hcong₀⟩ :=
    nagell_dual_number_descent (by omega) (by omega) hT (by omega) hunit hu_pos hpell (Or.inl hcong)
  have hu₀_lt_D : u₀ < D := by
    have h2T : 2 * (T + 1) ≤ D + 1 := by omega
    have hN_eq : N = 3 * D + 4 := by dsimp [N, D]; ring
    have h1 : 4 * u₀ ^ 2 ≤ (3 * D + 4) * (D + 1) := by
      calc 4 * u₀ ^ 2 = 2 * (2 * u₀ ^ 2) := by ring
        _ ≤ 2 * ((3 * D + 4) * (T + 1)) := by rw [← hN_eq]; linarith
        _ = (3 * D + 4) * (2 * (T + 1)) := by ring
        _ ≤ (3 * D + 4) * (D + 1) := mul_le_mul_of_nonneg_left h2T (by omega)
    set k : ℤ := D - 9
    have hk : 0 ≤ k := by omega
    have hshift : 4 * D ^ 2 - (3 * D + 4) * (D + 1) = k ^ 2 + 11 * k + 14 := by
      dsimp [k]; ring
    have hsq_lt : u₀ ^ 2 < D ^ 2 := by
      have : 0 < k ^ 2 + 11 * k + 14 := by positivity
      linarith
    exact sq_lt_of_pos hu₀_pos.le (by omega) hsq_lt
  rcases hcong₀ with ⟨q, hq⟩ | ⟨q, hq⟩
  · -- `u₀ = 2 + D * q` with `0 < u₀ < D` forces `q = 0`, `u₀ = 2`
    have hq0 : q = 0 := by
      by_cases hqp : 1 ≤ q
      · have : D ≤ D * q := by simpa using mul_le_mul_of_nonneg_left hqp (by omega : 0 ≤ D)
        omega
      · by_cases hqn : q ≤ -1
        · have : D * q ≤ -D := by
            have := mul_le_mul_of_nonneg_left hqn (by omega : 0 ≤ D); linarith
          omega
        · omega
    have hu2 : u₀ = 2 := by rw [hq0] at hq; omega
    have hv_neg : D * v₀ ^ 2 = -3 * D := by
      rw [hu2] at hnorm₀; dsimp [N, D] at hnorm₀ ⊢; linarith
    have hv_nonneg : 0 ≤ D * v₀ ^ 2 := mul_nonneg (by omega) (sq_nonneg v₀)
    omega
  · -- `u₀ = 2 * T + D * q` with `0 < u₀ < D` and `2 * T < D` forces `q = 0`, `u₀ = 2 * T`
    have hq0 : q = 0 := by
      by_cases hqp : 1 ≤ q
      · have : D ≤ D * q := by simpa using mul_le_mul_of_nonneg_left hqp (by omega : 0 ≤ D)
        omega
      · by_cases hqn : q ≤ -1
        · have : D * q ≤ -D := by
            have := mul_le_mul_of_nonneg_left hqn (by omega : 0 ≤ D); linarith
          omega
        · omega
    have hu2T : u₀ = 2 * T := by rw [hq0] at hq; omega
    have hv_eq : D * v₀ ^ 2 = D * (4 * W ^ 2 - 3) := by
      rw [hu2T] at hnorm₀
      dsimp [N, D] at hnorm₀ hunit ⊢
      linear_combination -hnorm₀ + 4 * hunit
    have hvsq : v₀ ^ 2 = 4 * W ^ 2 - 3 := mul_left_cancel₀ (by omega : D ≠ 0) hv_eq
    set va : ℤ := |v₀|
    have hfac : (2 * W - va) * (2 * W + va) = 3 := by
      have : va ^ 2 = 4 * W ^ 2 - 3 := by dsimp [va]; rw [sq_abs]; exact hvsq
      linear_combination -this
    have hsum : 4 ≤ 2 * W + va := by have := abs_nonneg v₀; omega
    by_cases hle0 : 2 * W - va ≤ 0
    · have := mul_nonpos_of_nonpos_of_nonneg hle0 (by omega : 0 ≤ 2 * W + va)
      omega
    · have hge1 : 1 ≤ 2 * W - va := by omega
      have := mul_le_mul_of_nonneg_right hge1 (by omega : 0 ≤ 2 * W + va)
      linarith

/-! ## 3. Breakthrough 3: Three Complete Infinite Quadratic Families (`m^2 - 1`, `m^2 + 2`, `m^2 + 3`) -/

/-- **Breakthrough 3a**: For EVERY odd `m ≥ 3` and `t ≥ 1`, `x^2 + x + 1 ≠ repunit (m^2 - 1) (2 * t)`. -/
theorem h2_m2_sub_one_impossible {x m t : ℕ} (hm : 3 ≤ m) (hodd : Odd m) (ht : 1 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit (m ^ 2 - 1) (2 * t)) : False := by
  set y := m ^ 2 - 1
  have hm2 : 9 ≤ m ^ 2 := by
    calc 9 = 3 * 3 := by norm_num
      _ ≤ m * m := Nat.mul_le_mul hm hm
      _ = m ^ 2 := by ring
  have hy : 8 ≤ y := by omega
  set D : ℤ := (m : ℤ) ^ 2 - 2
  set N : ℤ := 3 * (m : ℤ) ^ 2 - 2
  set T : ℤ := (m : ℤ) ^ 2 - 1
  set W : ℤ := (m : ℤ)
  have hDy : (y : ℤ) - 1 = D := by dsimp [y, D]; zify [show 1 ≤ m ^ 2 by omega]; ring
  have hNy : 3 * (y : ℤ) + 1 = N := by dsimp [y, N]; zify [show 1 ≤ m ^ 2 by omega]; ring
  have hunit : T ^ 2 - D * W ^ 2 = 1 := by dsimp [T, D, W]; ring
  have hpell := pell_real_quad_eq (by omega) hsol
  rw [hDy, hNy] at hpell
  have hcong : D ∣ 2 * (y : ℤ) ^ t - 2 := by rw [← hDy]; exact two_mul_pow_sub_two_dvd (by omega)
  obtain ⟨u₀, v₀, hu₀_pos, hnorm₀, hnag, hcong₀⟩ :=
    nagell_dual_number_descent (by dsimp [D]; omega) (by dsimp [N]; omega)
      (by dsimp [T]; omega) (by dsimp [W]; omega) hunit (by positivity) hpell (Or.inl hcong)
  -- Since `T = D + 1`, BOTH `u₀ ≡ 2` and `u₀ ≡ 2 * T` reduce to `D ∣ u₀ - 2`!
  have hD_dvd : D ∣ u₀ - 2 := by
    rcases hcong₀ with h | ⟨q, hq⟩
    · exact h
    · refine ⟨q + 2, ?_⟩; dsimp [T, D] at hq ⊢; linarith
  -- Nagell bound gives `u₀ < 2 * D`
  have hu₀_lt : u₀ < 2 * D := by
    set k : ℤ := (m : ℤ) - 3
    have hk : 0 ≤ k := by omega
    have hshift : 2 * (2 * D) ^ 2 - N * (T + 1) =
        5 * k ^ 4 + 60 * k ^ 3 + 240 * k ^ 2 + 360 * k + 167 := by
      dsimp [k, D, N, T]; ring
    have hsq : u₀ ^ 2 < (2 * D) ^ 2 := by
      have : 0 < 5 * k ^ 4 + 60 * k ^ 3 + 240 * k ^ 2 + 360 * k + 167 := by positivity
      linarith
    exact sq_lt_of_pos hu₀_pos.le (by dsimp [D]; omega) hsq
  have hD_nn : 0 ≤ D := by dsimp [D]; omega
  obtain ⟨q, hq⟩ := hD_dvd
  have hq01 : q = 0 ∨ q = 1 := by
    by_cases hq2 : 2 ≤ q
    · have : D * 2 ≤ D * q := mul_le_mul_of_nonneg_left hq2 hD_nn
      omega
    · by_cases hqn : q ≤ -1
      · have : D * q ≤ -D := by
          have := mul_le_mul_of_nonneg_left hqn hD_nn; linarith
        omega
      · omega
  rcases hq01 with rfl | rfl
  · have hu2 : u₀ = 2 := by omega
    rw [hu2] at hnorm₀
    have hv_neg : D * v₀ ^ 2 = -3 * D := by dsimp [N, D] at hnorm₀ ⊢; linarith
    have hv_nn : 0 ≤ D * v₀ ^ 2 := mul_nonneg (by dsimp [D]; omega) (sq_nonneg v₀)
    omega
  · have hum2 : u₀ = (m : ℤ) ^ 2 := by dsimp [D] at hq; linarith
    rw [hum2] at hnorm₀
    have hv_eq : D * v₀ ^ 2 = D * ((m : ℤ) ^ 2 - 1) := by dsimp [N, D] at hnorm₀ ⊢; linear_combination -hnorm₀
    have hvsq : v₀ ^ 2 = (m : ℤ) ^ 2 - 1 := mul_left_cancel₀ (by dsimp [D]; omega) hv_eq
    set va : ℤ := |v₀|
    have hfac : ((m : ℤ) - va) * ((m : ℤ) + va) = 1 := by
      have : va ^ 2 = (m : ℤ) ^ 2 - 1 := by dsimp [va]; rw [sq_abs]; exact hvsq
      linear_combination -this
    have hsum : 3 ≤ (m : ℤ) + va := by have := abs_nonneg v₀; omega
    by_cases hle0 : (m : ℤ) - va ≤ 0
    · have := mul_nonpos_of_nonpos_of_nonneg hle0 (by omega : 0 ≤ (m : ℤ) + va); omega
    · have := mul_le_mul_of_nonneg_right (by omega : 1 ≤ (m : ℤ) - va) (by omega : 0 ≤ (m : ℤ) + va)
      linarith

/-- **Breakthrough 3b**: For EVERY even `m ≥ 4` and `t ≥ 1`, `x^2 + x + 1 ≠ repunit (m^2 + 2) (2 * t)`. -/
theorem h2_m2_add_two_impossible {x m t : ℕ} (hm : 4 ≤ m) (heven : Even m) (ht : 1 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit (m ^ 2 + 2) (2 * t)) : False := by
  set y := m ^ 2 + 2
  have hm2 : 16 ≤ m ^ 2 := by
    calc 16 = 4 * 4 := by norm_num
      _ ≤ m * m := Nat.mul_le_mul hm hm
      _ = m ^ 2 := by ring
  set D : ℤ := (m : ℤ) ^ 2 + 1
  set N : ℤ := 3 * (m : ℤ) ^ 2 + 7
  set T : ℤ := 2 * (m : ℤ) ^ 2 + 1
  set W : ℤ := 2 * (m : ℤ)
  have hDy : (y : ℤ) - 1 = D := by dsimp [y, D]; push_cast; ring
  have hNy : 3 * (y : ℤ) + 1 = N := by dsimp [y, N]; push_cast; ring
  have hunit : T ^ 2 - D * W ^ 2 = 1 := by dsimp [T, D, W]; ring
  have hpell := pell_real_quad_eq (by omega) hsol
  rw [hDy, hNy] at hpell
  have hcong : D ∣ 2 * (y : ℤ) ^ t - 2 := by rw [← hDy]; exact two_mul_pow_sub_two_dvd (by omega)
  obtain ⟨u₀, v₀, hu₀_pos, hnorm₀, hnag, hcong₀⟩ :=
    nagell_dual_number_descent (by dsimp [D]; omega) (by dsimp [N]; omega)
      (by dsimp [T]; omega) (by dsimp [W]; omega) hunit (by positivity) hpell (Or.inl hcong)
  -- `T = 2 * D - 1 ≡ -1 (mod D)`, so `u₀ ≡ 2` or `u₀ ≡ -2 (mod D)`.
  have hpm : D ∣ u₀ - 2 ∨ D ∣ u₀ + 2 := by
    rcases hcong₀ with h | ⟨q, hq⟩
    · exact Or.inl h
    · right; refine ⟨q + 4, ?_⟩; dsimp [T, D] at hq ⊢; linarith
  -- Nagell bound gives `u₀ < 2 * D - 2 = 2 * m^2`
  have hu₀_lt : u₀ < 2 * D - 2 := by
    set k : ℤ := (m : ℤ) - 4
    have hk : 0 ≤ k := by omega
    have hshift : 2 * (2 * D - 2) ^ 2 - N * (T + 1) =
        2 * k ^ 4 + 32 * k ^ 3 + 172 * k ^ 2 + 352 * k + 178 := by
      dsimp [k, D, N, T]; ring
    have hsq : u₀ ^ 2 < (2 * D - 2) ^ 2 := by
      have : 0 < 2 * k ^ 4 + 32 * k ^ 3 + 172 * k ^ 2 + 352 * k + 178 := by positivity
      linarith
    exact sq_lt_of_pos hu₀_pos.le (by dsimp [D]; omega) hsq
  have hD_nn : 0 ≤ D := by dsimp [D]; omega
  rcases hpm with ⟨q, hq⟩ | ⟨q, hq⟩
  · have hq01 : q = 0 ∨ q = 1 := by
      by_cases hq2 : 2 ≤ q
      · have : D * 2 ≤ D * q := mul_le_mul_of_nonneg_left hq2 hD_nn; omega
      · by_cases hqn : q ≤ -1
        · have := mul_le_mul_of_nonneg_left hqn hD_nn; omega
        · omega
    rcases hq01 with rfl | rfl
    · have hu2 : u₀ = 2 := by omega
      rw [hu2] at hnorm₀
      have hv_neg : D * v₀ ^ 2 = -3 * D := by dsimp [N, D] at hnorm₀ ⊢; linarith
      have hv_nn : 0 ≤ D * v₀ ^ 2 := mul_nonneg hD_nn (sq_nonneg v₀)
      omega
    · have huD2 : u₀ = D + 2 := by omega
      rw [huD2] at hnorm₀
      have hv_eq : D * v₀ ^ 2 = D * ((m : ℤ) ^ 2 + 2) := by dsimp [N, D] at hnorm₀ ⊢; linear_combination -hnorm₀
      have hvsq : v₀ ^ 2 = (m : ℤ) ^ 2 + 2 := mul_left_cancel₀ (by dsimp [D]; omega) hv_eq
      exact sq_sub_sq_ne_mod4_two (a := v₀) (b := (m : ℤ)) (c := 2) (by norm_num) (by linarith)
  · have hq1 : q = 1 := by
      by_cases hq2 : 2 ≤ q
      · have : D * 2 ≤ D * q := mul_le_mul_of_nonneg_left hq2 hD_nn; omega
      · by_cases hq0 : q ≤ 0
        · have := mul_le_mul_of_nonneg_left hq0 hD_nn; omega
        · omega
    have huDm2 : u₀ = D - 2 := by rw [hq1] at hq; omega
    rw [huDm2] at hnorm₀
    have hv_eq : D * v₀ ^ 2 = D * ((m : ℤ) ^ 2 - 6) := by dsimp [N, D] at hnorm₀ ⊢; linear_combination -hnorm₀
    have hvsq : v₀ ^ 2 = (m : ℤ) ^ 2 - 6 := mul_left_cancel₀ (by dsimp [D]; omega) hv_eq
    exact sq_sub_sq_ne_mod4_two (a := (m : ℤ)) (b := v₀) (c := 6) (by norm_num) (by linarith)

/-- **Breakthrough 3c**: For EVERY odd `m ≥ 5` and `t ≥ 1`, `x^2 + x + 1 ≠ repunit (m^2 + 3) (2 * t)`. -/
theorem h2_m2_add_three_impossible {x m t : ℕ} (hm : 5 ≤ m) (hodd : Odd m) (ht : 1 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit (m ^ 2 + 3) (2 * t)) : False := by
  set y := m ^ 2 + 3
  have hm2 : 25 ≤ m ^ 2 := by
    calc 25 = 5 * 5 := by norm_num
      _ ≤ m * m := Nat.mul_le_mul hm hm
      _ = m ^ 2 := by ring
  set D : ℤ := (m : ℤ) ^ 2 + 2
  set N : ℤ := 3 * (m : ℤ) ^ 2 + 10
  set T : ℤ := (m : ℤ) ^ 2 + 1
  set W : ℤ := (m : ℤ)
  have hDy : (y : ℤ) - 1 = D := by dsimp [y, D]; push_cast; ring
  have hNy : 3 * (y : ℤ) + 1 = N := by dsimp [y, N]; push_cast; ring
  have hunit : T ^ 2 - D * W ^ 2 = 1 := by dsimp [T, D, W]; ring
  have hpell := pell_real_quad_eq (by omega) hsol
  rw [hDy, hNy] at hpell
  have hcong : D ∣ 2 * (y : ℤ) ^ t - 2 := by rw [← hDy]; exact two_mul_pow_sub_two_dvd (by omega)
  obtain ⟨u₀, v₀, hu₀_pos, hnorm₀, hnag, hcong₀⟩ :=
    nagell_dual_number_descent (by dsimp [D]; omega) (by dsimp [N]; omega)
      (by dsimp [T]; omega) (by dsimp [W]; omega) hunit (by positivity) hpell (Or.inl hcong)
  have hpm : D ∣ u₀ - 2 ∨ D ∣ u₀ + 2 := by
    rcases hcong₀ with h | ⟨q, hq⟩
    · exact Or.inl h
    · right; refine ⟨q + 2, ?_⟩; dsimp [T, D] at hq ⊢; linarith
  have hu₀_lt : u₀ < 2 * D - 2 := by
    set k : ℤ := (m : ℤ) - 5
    have hk : 0 ≤ k := by omega
    have hshift : 2 * (2 * D - 2) ^ 2 - N * (T + 1) =
        5 * k ^ 4 + 100 * k ^ 3 + 750 * k ^ 2 + 2500 * k + 3113 := by
      dsimp [k, D, N, T]; ring
    have hsq : u₀ ^ 2 < (2 * D - 2) ^ 2 := by
      have : 0 < 5 * k ^ 4 + 100 * k ^ 3 + 750 * k ^ 2 + 2500 * k + 3113 := by positivity
      linarith
    exact sq_lt_of_pos hu₀_pos.le (by dsimp [D]; omega) hsq
  have hD_nn : 0 ≤ D := by dsimp [D]; omega
  rcases hpm with ⟨q, hq⟩ | ⟨q, hq⟩
  · have hq01 : q = 0 ∨ q = 1 := by
      by_cases hq2 : 2 ≤ q
      · have : D * 2 ≤ D * q := mul_le_mul_of_nonneg_left hq2 hD_nn; omega
      · by_cases hqn : q ≤ -1
        · have := mul_le_mul_of_nonneg_left hqn hD_nn; omega
        · omega
    rcases hq01 with rfl | rfl
    · have hu2 : u₀ = 2 := by omega
      rw [hu2] at hnorm₀
      have hv_neg : D * v₀ ^ 2 = -3 * D := by dsimp [N, D] at hnorm₀ ⊢; linarith
      have hv_nn : 0 ≤ D * v₀ ^ 2 := mul_nonneg hD_nn (sq_nonneg v₀)
      omega
    · have huD2 : u₀ = D + 2 := by omega
      rw [huD2] at hnorm₀
      have hv_eq : D * v₀ ^ 2 = D * ((m : ℤ) ^ 2 + 3) := by dsimp [N, D] at hnorm₀ ⊢; linear_combination -hnorm₀
      have hvsq : v₀ ^ 2 = (m : ℤ) ^ 2 + 3 := mul_left_cancel₀ (by dsimp [D]; omega) hv_eq
      set va : ℤ := |v₀|
      have hfac : (va - (m : ℤ)) * (va + (m : ℤ)) = 3 := by
        have : va ^ 2 = (m : ℤ) ^ 2 + 3 := by dsimp [va]; rw [sq_abs]; exact hvsq
        linear_combination this
      have hsum : 5 ≤ va + (m : ℤ) := by have := abs_nonneg v₀; omega
      by_cases hle0 : va - (m : ℤ) ≤ 0
      · have := mul_nonpos_of_nonpos_of_nonneg hle0 (by omega : 0 ≤ va + (m : ℤ)); omega
      · have := mul_le_mul_of_nonneg_right (by omega : 1 ≤ va - (m : ℤ)) (by omega : 0 ≤ va + (m : ℤ))
        linarith
  · have hq1 : q = 1 := by
      by_cases hq2 : 2 ≤ q
      · have : D * 2 ≤ D * q := mul_le_mul_of_nonneg_left hq2 hD_nn; omega
      · by_cases hq0 : q ≤ 0
        · have := mul_le_mul_of_nonneg_left hq0 hD_nn; omega
        · omega
    have huDm2 : u₀ = D - 2 := by rw [hq1] at hq; omega
    rw [huDm2] at hnorm₀
    have hv_eq : D * v₀ ^ 2 = D * ((m : ℤ) ^ 2 - 5) := by dsimp [N, D] at hnorm₀ ⊢; linear_combination -hnorm₀
    have hvsq : v₀ ^ 2 = (m : ℤ) ^ 2 - 5 := mul_left_cancel₀ (by dsimp [D]; omega) hv_eq
    set va : ℤ := |v₀|
    have hfac : ((m : ℤ) - va) * ((m : ℤ) + va) = 5 := by
      have : va ^ 2 = (m : ℤ) ^ 2 - 5 := by dsimp [va]; rw [sq_abs]; exact hvsq
      linear_combination -this
    have hsum : 5 ≤ (m : ℤ) + va := by have := abs_nonneg v₀; omega
    by_cases hle0 : (m : ℤ) - va ≤ 0
    · have := mul_nonpos_of_nonpos_of_nonneg hle0 (by omega : 0 ≤ (m : ℤ) + va); omega
    · by_cases hge2 : 2 ≤ (m : ℤ) - va
      · have := mul_le_mul_of_nonneg_right hge2 (by omega : 0 ≤ (m : ℤ) + va); linarith
      · have heq1 : (m : ℤ) - va = 1 := by omega
        rw [heq1, one_mul] at hfac
        omega

/-! ## 4. Breakthrough 2: Square Bases `y = z^2` — Non-Principal Kill & Level-2 `z^4`-adic Squeeze -/

/-- **Breakthrough 2a (Universal Non-Principal Class Elimination on Even Square Bases)**:
    For EVERY even `z ≥ 4`, any H2 solution for `y = z^2` descends via Nagell + Dual-Number Sign Lock
    exclusively to the principal Pell representative `(u₀, v₀) = (2 * z, ±1)`. -/
theorem h2_square_base_nonprincipal_elim {x z t : ℕ} (hz : 4 ≤ z) (ht : 1 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit (z ^ 2) (2 * t)) :
    ∃ u₀ v₀ : ℤ, u₀ = 2 * (z : ℤ) ∧ (v₀ = 1 ∨ v₀ = -1) ∧
      u₀ ^ 2 - ((z : ℤ) ^ 2 - 1) * v₀ ^ 2 = 3 * (z : ℤ) ^ 2 + 1 := by
  have hz2 : 16 ≤ z ^ 2 := by
    calc 16 = 4 * 4 := by norm_num
      _ ≤ z * z := Nat.mul_le_mul hz hz
      _ = z ^ 2 := by ring
  have hz2_z : (16 : ℤ) ≤ (z : ℤ) ^ 2 := by exact_mod_cast hz2
  set D : ℤ := (z : ℤ) ^ 2 - 1
  set N : ℤ := 3 * (z : ℤ) ^ 2 + 1
  have hD_nn : 0 ≤ D := by dsimp [D]; omega
  have hunit : (z : ℤ) ^ 2 - D * 1 ^ 2 = 1 := by dsimp [D]; ring
  have hpell := pell_real_quad_eq (by omega) hsol
  have hcong : D ∣ 2 * ((z ^ 2 : ℕ) : ℤ) ^ t - 2 := by
    have hDz : ((z ^ 2 : ℕ) : ℤ) - 1 = D := by simp [D]
    rw [← hDz]; exact two_mul_pow_sub_two_dvd (by omega)
  have hpell' : (2 * ((z ^ 2 : ℕ) : ℤ) ^ t) ^ 2 - D * (2 * (x : ℤ) + 1) ^ 2 = N := by
    simpa [D, N] using hpell
  obtain ⟨u₀, v₀, hu₀_pos, hnorm₀, hnag, hcong₀⟩ :=
    nagell_dual_number_descent (by dsimp [D]; omega) (by dsimp [N]; omega)
      (by omega) (by norm_num) hunit (by positivity) hpell' (Or.inl hcong)
  have hu₀_lt_D : u₀ < D := by
    set k : ℤ := (z : ℤ) - 4
    have hk : 0 ≤ k := by omega
    have hshift : 2 * D ^ 2 - N * ((z : ℤ) + 1) =
        2 * k ^ 4 + 29 * k ^ 3 + 149 * k ^ 2 + 311 * k + 205 := by
      dsimp [k, D, N]; ring
    have hsq : u₀ ^ 2 < D ^ 2 := by
      have : 0 < 2 * k ^ 4 + 29 * k ^ 3 + 149 * k ^ 2 + 311 * k + 205 := by positivity
      linarith
    exact sq_lt_of_pos hu₀_pos.le hD_nn hsq
  have h2z_lt_D : 2 * (z : ℤ) < D := by
    set k : ℤ := (z : ℤ) - 4
    have hk : 0 ≤ k := by omega
    have : D - 2 * (z : ℤ) = k ^ 2 + 6 * k + 7 := by dsimp [k, D]; ring
    have : 0 < k ^ 2 + 6 * k + 7 := by positivity
    linarith
  rcases hcong₀ with ⟨q, hq⟩ | ⟨q, hq⟩
  · have hq0 : q = 0 := by
      by_cases hqp : 1 ≤ q
      · have : D ≤ D * q := by simpa using mul_le_mul_of_nonneg_left hqp hD_nn
        omega
      · by_cases hqn : q ≤ -1
        · have := mul_le_mul_of_nonneg_left hqn hD_nn; omega
        · omega
    have hu2 : u₀ = 2 := by rw [hq0] at hq; omega
    rw [hu2] at hnorm₀
    have hv_neg : D * v₀ ^ 2 = -3 * D := by dsimp [N, D] at hnorm₀ ⊢; linarith
    have hv_nn : 0 ≤ D * v₀ ^ 2 := mul_nonneg hD_nn (sq_nonneg v₀)
    omega
  · have hq0 : q = 0 := by
      by_cases hqp : 1 ≤ q
      · have : D ≤ D * q := by simpa using mul_le_mul_of_nonneg_left hqp hD_nn
        omega
      · by_cases hqn : q ≤ -1
        · have := mul_le_mul_of_nonneg_left hqn hD_nn; omega
        · omega
    have hu2z : u₀ = 2 * (z : ℤ) := by rw [hq0] at hq; omega
    rw [hu2z] at hnorm₀
    have hv_eq : D * v₀ ^ 2 = D * 1 := by dsimp [N, D] at hnorm₀ ⊢; linear_combination -hnorm₀
    have hvsq : v₀ ^ 2 = 1 := mul_left_cancel₀ (by dsimp [D]; omega) hv_eq
    have hv1 : v₀ = 1 ∨ v₀ = -1 := by
      have : (v₀ - 1) * (v₀ + 1) = 0 := by linear_combination hvsq
      rcases mul_eq_zero.mp this with h1 | h2 <;> [left; right] <;> linarith
    exact ⟨u₀, v₀, hu2z, hv1, by rw [hu2z]; exact hnorm₀⟩

/-! ### Level-2 `z^4`-adic Squeeze Helpers -/

private theorem binomAlt_shift_local (a : ℕ → ℤ) (c : ℤ) (r : ℕ) :
    binomAlt a c (r + 1) + binomAlt a c r = c * binomAlt (fun j => a (j + 1)) c r := by
  dsimp only [binomAlt]
  rw [Finset.sum_range_succ'
        (fun j => (Nat.choose (r + 1) j : ℤ) * (-1) ^ (r + 1 - j) * c ^ j * a j) (r + 1)]
  simp only [Nat.choose_zero_right, Nat.cast_one, one_mul, Nat.sub_zero, pow_zero,
    Nat.succ_sub_succ_eq_sub]
  have hsplit :
      ∑ k ∈ Finset.range (r + 1),
        (Nat.choose (r + 1) (k + 1) : ℤ) * (-1) ^ (r - k) * c ^ (k + 1) * a (k + 1)
      = (∑ k ∈ Finset.range (r + 1),
          (Nat.choose r k : ℤ) * (-1) ^ (r - k) * c ^ (k + 1) * a (k + 1)) +
        (∑ k ∈ Finset.range (r + 1),
          (Nat.choose r (k + 1) : ℤ) * (-1) ^ (r - k) * c ^ (k + 1) * a (k + 1)) := by
    rw [← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun k _ => ?_
    rw [Nat.choose_succ_succ]; push_cast; ring
  rw [hsplit]
  have h1 :
      ∑ k ∈ Finset.range (r + 1),
        (Nat.choose r k : ℤ) * (-1) ^ (r - k) * c ^ (k + 1) * a (k + 1)
      = c * ∑ k ∈ Finset.range (r + 1),
          (Nat.choose r k : ℤ) * (-1) ^ (r - k) * c ^ k * a (k + 1) := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun k _ => ?_
    rw [pow_succ]; ring
  have h2 :
      ∑ k ∈ Finset.range (r + 1),
        (Nat.choose r (k + 1) : ℤ) * (-1) ^ (r - k) * c ^ (k + 1) * a (k + 1)
      = -(∑ k ∈ Finset.range r,
          (Nat.choose r (k + 1) : ℤ) * (-1) ^ (r - (k + 1)) * c ^ (k + 1) * a (k + 1)) := by
    rw [Finset.sum_range_succ, Nat.choose_eq_zero_of_lt (Nat.lt_succ_self r)]
    simp only [Nat.cast_zero, zero_mul, add_zero, ← Finset.sum_neg_distrib]
    refine Finset.sum_congr rfl fun k hk => ?_
    have hlt : k < r := Finset.mem_range.mp hk
    have hpow : (-1 : ℤ) ^ (r - k) = -((-1 : ℤ) ^ (r - (k + 1))) := by
      rw [show r - k = (r - (k + 1)) + 1 by omega, pow_succ]; ring
    rw [hpow]; ring
  have h3 :
      ∑ j ∈ Finset.range (r + 1), (Nat.choose r j : ℤ) * (-1) ^ (r - j) * c ^ j * a j
      = (∑ k ∈ Finset.range r,
          (Nat.choose r (k + 1) : ℤ) * (-1) ^ (r - (k + 1)) * c ^ (k + 1) * a (k + 1)) +
        (-1) ^ r * a 0 := by
    rw [Finset.sum_range_succ'
          (fun j => (Nat.choose r j : ℤ) * (-1) ^ (r - j) * c ^ j * a j) r]
    simp only [Nat.choose_zero_right, Nat.cast_one, one_mul, Nat.sub_zero, pow_zero, mul_one]
  rw [h1, h2, h3, pow_succ]
  ring

private theorem binomAlt_rec_local {a : ℕ → ℤ} {c : ℤ}
    (hrec : ∀ j : ℕ, a (j + 2) = c * a (j + 1) - a j) (r : ℕ) :
    binomAlt a c (r + 2) = (c ^ 2 - 2) * binomAlt a c (r + 1) - binomAlt a c r := by
  have h1 := binomAlt_shift_local a c r
  have h2 := binomAlt_shift_local a c (r + 1)
  have h3 := binomAlt_shift_local (fun j => a (j + 1)) c r
  have h4 : binomAlt (fun j => a (j + 2)) c r =
      c * binomAlt (fun j => a (j + 1)) c r - binomAlt a c r := by
    dsimp only [binomAlt]
    rw [Finset.mul_sum, ← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [hrec j]; ring
  linear_combination h2 + c * h3 + c ^ 2 * h4 - c ^ 2 * h1 + h1

private theorem sqBasePos_eq_binom_local (z : ℤ) :
    ∀ r : ℕ, sqBasePos z r = binomAlt (sqAuxSeq z (z ^ 2 + 1)) (2 * z) r := by
  intro r
  induction r using Nat.strong_induction_on with
  | h r ih =>
    match r with
    | 0 => simp [sqBasePos, binomAlt, sqAuxSeq]
    | 1 =>
      simp only [sqBasePos, binomAlt, Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty,
        zero_add, Nat.choose_zero_right, Nat.choose_self, Nat.cast_one, Nat.sub_zero, Nat.sub_self,
        pow_zero, pow_one, one_mul, sqAuxSeq]
      ring
    | m + 2 =>
      rw [sqBasePos, ih m (by omega), ih (m + 1) (by omega),
        binomAlt_rec_local (a := sqAuxSeq z (z ^ 2 + 1)) (c := 2 * z) (fun _ => rfl) m]
      ring

private theorem sqBaseNeg_eq_binom_local (z : ℤ) :
    ∀ r : ℕ, sqBaseNeg z r = binomAlt (sqAuxSeq z (4 * z ^ 4 - z ^ 2 - 1)) (2 * z) r := by
  intro r
  induction r using Nat.strong_induction_on with
  | h r ih =>
    match r with
    | 0 => simp [sqBaseNeg, binomAlt, sqAuxSeq]
    | 1 =>
      simp only [sqBaseNeg, binomAlt, Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty,
        zero_add, Nat.choose_zero_right, Nat.choose_self, Nat.cast_one, Nat.sub_zero, Nat.sub_self,
        pow_zero, pow_one, one_mul, sqAuxSeq]
      ring
    | m + 2 =>
      rw [sqBaseNeg, ih m (by omega), ih (m + 1) (by omega),
        binomAlt_rec_local (a := sqAuxSeq z (4 * z ^ 4 - z ^ 2 - 1)) (c := 2 * z) (fun _ => rfl) m]
      ring

private theorem sqAuxSeq_even_dvd (z a1 : ℤ) :
    ∀ k : ℕ, 2 * z ∣ sqAuxSeq z a1 (2 * k)
  | 0 => ⟨z ^ 2, by dsimp [sqAuxSeq]; ring⟩
  | k + 1 => by
    have ih := sqAuxSeq_even_dvd z a1 k
    change 2 * z ∣ 2 * z * sqAuxSeq z a1 (2 * k + 1) - sqAuxSeq z a1 (2 * k)
    exact dvd_sub (dvd_mul_right _ _) ih

private theorem succ_mul_choose_eq_local :
    ∀ a b : ℕ, (a + 1) * Nat.choose a b = Nat.choose (a + 1) (b + 1) * (b + 1)
  | 0, 0 => by simp
  | 0, b + 1 => by simp [Nat.choose_eq_zero_of_lt]
  | a + 1, 0 => by simp [Nat.choose_one_right]
  | a + 1, b + 1 => by
    have h1 := succ_mul_choose_eq_local a b
    have h2 := succ_mul_choose_eq_local a (b + 1)
    have h3 : Nat.choose (a + 1) (b + 1) = Nat.choose a b + Nat.choose a (b + 1) :=
      Nat.choose_succ_succ a b
    rw [Nat.choose_succ_succ (a + 1) (b + 1), Nat.choose_succ_succ a b]
    simp only [Nat.succ_eq_add_one]
    zify at h1 h2 h3 ⊢
    linear_combination h1 + h2 + ((b : ℤ) + 1) * h3

private theorem choose_two_mul_two (r : ℕ) (hr : 2 ≤ r) :
    2 * Nat.choose r 2 = r * (r - 1) := by
  obtain ⟨k, rfl⟩ : ∃ k, r = k + 2 := ⟨r - 2, by omega⟩
  have h := succ_mul_choose_eq_local (k + 1) 1
  rw [Nat.choose_one_right] at h
  have hcomm : 2 * Nat.choose (k + 2) 2 = Nat.choose (k + 2) 2 * 2 := Nat.mul_comm _ _
  rw [hcomm, ← h, show k + 2 - 1 = k + 1 by omega]

private theorem choose_three_mul_six (r : ℕ) (hr : 3 ≤ r) :
    6 * Nat.choose r 3 = r * (r - 1) * (r - 2) := by
  obtain ⟨k, rfl⟩ : ∃ k, r = k + 3 := ⟨r - 3, by omega⟩
  have h3 := succ_mul_choose_eq_local (k + 2) 2
  have h2 := choose_two_mul_two (k + 2) (by omega)
  calc 6 * Nat.choose (k + 3) 3
      = 2 * (Nat.choose (k + 3) 3 * 3) := by ring
    _ = 2 * ((k + 3) * Nat.choose (k + 2) 2) := by rw [← h3]
    _ = (k + 3) * (2 * Nat.choose (k + 2) 2) := by ring
    _ = (k + 3) * ((k + 2) * (k + 2 - 1)) := by rw [h2]
    _ = (k + 3) * (k + 3 - 1) * (k + 3 - 2) := by
        rw [show k + 2 - 1 = k + 1 by omega, show k + 3 - 1 = k + 2 by omega,
            show k + 3 - 2 = k + 1 by omega]; ring

private theorem exists_pow_mul_not_dvd_local {p : ℕ} (hp : Nat.Prime p) :
    ∀ n : ℕ, 1 ≤ n → ∃ a u : ℕ, n = p ^ a * u ∧ ¬ p ∣ u := by
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro hn
    by_cases hpd : p ∣ n
    · obtain ⟨m, rfl⟩ := hpd
      have hm1 : 1 ≤ m := by
        rcases Nat.eq_zero_or_pos m with rfl | hm
        · simp at hn
        · exact hm
      obtain ⟨a, u, heq, hu⟩ := ih m (lt_mul_of_one_lt_left (by omega) hp.one_lt) hm1
      exact ⟨a + 1, u, by rw [heq, pow_succ']; ring, hu⟩
    · exact ⟨0, n, by simp, hpd⟩

private theorem two_pow_ge_add_four_local : ∀ a : ℕ, 4 ≤ a → a + 4 ≤ 2 ^ a
  | 0, h => by omega
  | 1, h => by omega
  | 2, h => by omega
  | 3, h => by omega
  | 4, _ => by norm_num
  | a + 5, _ => by
    have ih := two_pow_ge_add_four_local (a + 4) (by omega)
    rw [pow_succ]; omega

private theorem three_pow_ge_add_five_local : ∀ a : ℕ, 2 ≤ a → a + 5 ≤ 3 ^ a
  | 0, h => by omega
  | 1, h => by omega
  | 2, _ => by norm_num
  | a + 3, _ => by
    have ih := three_pow_ge_add_five_local (a + 2) (by omega)
    rw [pow_succ]; omega

private theorem level2_val_gap {p e j a u : ℕ} (hp : Nat.Prime p) (he : 1 ≤ e) (hj : 4 ≤ j)
    (hfac : j = p ^ a * u) (hu : ¬ p ∣ u) :
    let m := if p = 2 then e + 1 else e
    let ex3 := if p = 3 then 1 else 0
    let exA := if Even j then m else 0
    let targ := if p = 2 then 7 * e + 3 else if p = 5 then 7 * e - 1 else 7 * e
    a + targ ≤ ex3 + 2 * e + j * m + exA := by
  intro m ex3 exA targ
  have hu1 : 1 ≤ u := by
    rcases Nat.eq_zero_or_pos u with rfl | h
    · exact absurd (dvd_zero p) hu
    · exact h
  by_cases hj4 : j = 4
  · subst hj4
    have hev : exA = m := by dsimp [exA]; rw [if_pos (by decide : Even 4)]
    rw [hev]
    by_cases hp2 : p = 2
    · subst hp2
      have ha2 : a ≤ 2 := by
        by_contra hgt
        have h8 : 8 ≤ 2 ^ a := by
          calc 8 = 2 ^ 3 := by norm_num
            _ ≤ 2 ^ a := Nat.pow_le_pow_right (by omega) (by omega)
        have : 8 ≤ 2 ^ a * u := le_trans h8 (Nat.le_mul_of_pos_right _ hu1)
        omega
      dsimp [m, ex3, targ]; omega
    · have ha0 : a = 0 := by
        by_contra hne
        have hp3 : 3 ≤ p := by have := hp.two_le; omega
        have h1 : 3 ≤ p ^ a := by
          calc 3 ≤ p ^ 1 := by simp; omega
            _ ≤ p ^ a := Nat.pow_le_pow_right (by omega) (by omega)
        have hle : p ∣ 4 := by
          have : p ^ 1 ∣ p ^ a := pow_dvd_pow p (by omega)
          rw [pow_one] at this
          exact dvd_trans this ⟨u, hfac⟩
        have h4 : p ≤ 4 := Nat.le_of_dvd (by omega) hle
        have : p = 3 ∨ p = 4 := by omega
        rcases this with rfl | rfl
        · norm_num at hle
        · exact absurd hp (by decide)
      dsimp [m, ex3, targ]; split_ifs <;> omega
  · by_cases hj5 : j = 5
    · subst hj5
      by_cases hp5 : p = 5
      · subst hp5
        have ha1 : a ≤ 1 := by
          by_contra hgt
          have h25 : 25 ≤ 5 ^ a := by
            calc 25 = 5 ^ 2 := by norm_num
              _ ≤ 5 ^ a := Nat.pow_le_pow_right (by omega) (by omega)
          have : 25 ≤ 5 ^ a * u := le_trans h25 (Nat.le_mul_of_pos_right _ hu1)
          omega
        dsimp [m, ex3, targ]; omega
      · have ha0 : a = 0 := by
          by_contra hne
          have hpd : p ∣ 5 := dvd_trans (by simpa using pow_dvd_pow p (show 1 ≤ a by omega)) ⟨u, hfac⟩
          have h5 := (Nat.prime_dvd_prime_iff_eq hp (by decide : Nat.Prime 5)).mp hpd
          exact hp5 h5
        dsimp [m, ex3, targ]; split_ifs <;> omega
    · have hj6 : 6 ≤ j := by omega
      by_cases hp2 : p = 2
      · subst hp2
        have hjm : j * m = (j - 5) * (e + 1) + 5 * e + 5 := by
          dsimp [m]
          calc j * (e + 1) = ((j - 5) + 5) * (e + 1) := by congr 1; omega
            _ = (j - 5) * (e + 1) + 5 * e + 5 := by ring
        have h2j : 2 * (j - 5) ≤ (j - 5) * (e + 1) := by
          rw [Nat.mul_comm]
          exact Nat.mul_le_mul_left (j - 5) (by omega)
        have ha_le : a ≤ 2 * (j - 5) + 2 := by
          by_cases ha3 : a ≤ 3
          · omega
          · have h1 := two_pow_ge_add_four_local a (by omega)
            have h2 : 2 ^ a ≤ j := by rw [hfac]; exact Nat.le_mul_of_pos_right _ hu1
            omega
        dsimp [targ]; omega
      · have hp3 : 3 ≤ p := by have := hp.two_le; omega
        have hjm : j * m = (j - 5) * e + 5 * e := by
          dsimp [m]; rw [if_neg hp2]
          calc j * e = ((j - 5) + 5) * e := by congr 1; omega
            _ = (j - 5) * e + 5 * e := by ring
        have h1j : j - 5 ≤ (j - 5) * e := Nat.le_mul_of_pos_right (j - 5) (by omega)
        have ha_le : a ≤ j - 5 := by
          by_cases ha1 : a ≤ 1
          · omega
          · have h1 := three_pow_ge_add_five_local a (by omega)
            have h2 : 3 ^ a ≤ p ^ a := Nat.pow_le_pow_left hp3 a
            have h3 : p ^ a ≤ j := by rw [hfac]; exact Nat.le_mul_of_pos_right _ hu1
            omega
        dsimp [targ]; split_ifs <;> omega

private theorem nat_dvd_int_of_prime_pow {K : ℕ} {X : ℤ} (hK : K ≠ 0)
    (h : ∀ p : ℕ, Nat.Prime p → (p : ℤ) ^ (K.factorization p) ∣ X) :
    (K : ℤ) ∣ X := by
  rw [Int.ofNat_dvd_left]
  by_cases hX : X.natAbs = 0
  · rw [hX]; exact dvd_zero K
  · rw [← Nat.factorization_le_iff_dvd hK hX]
    intro p
    by_cases hp : Nat.Prime p
    · have h1 : p ^ (K.factorization p) ∣ X.natAbs := by
        have hp' := h p hp
        rw [← Nat.cast_pow, Int.ofNat_dvd_left] at hp'
        exact hp'
      exact (hp.pow_dvd_iff_le_factorization hX).mp h1
    · rw [Nat.factorization_eq_zero_of_not_prime K hp]; exact Nat.zero_le _

/-- Level-2 modulus `M_z = 4 * z^4 / gcd(5, z)`. -/
def Mz (z : ℕ) : ℕ := 4 * z ^ 4 / Nat.gcd 5 z

private theorem gcd5_mul_Mz (z : ℕ) : Nat.gcd 5 z * Mz z = 4 * z ^ 4 := by
  dsimp only [Mz]
  have hd : Nat.gcd 5 z ∣ 4 * z ^ 4 :=
    dvd_mul_of_dvd_right (dvd_trans (Nat.gcd_dvd_right 5 z) (dvd_pow_self z (by omega))) 4
  exact Nat.mul_div_cancel' hd

private theorem Mz_ge_four_fifths (z : ℕ) : 4 * z ^ 4 ≤ 5 * Mz z := by
  have hg5 : Nat.gcd 5 z ≤ 5 := Nat.gcd_le_left z (by omega)
  calc 4 * z ^ 4 = Nat.gcd 5 z * Mz z := (gcd5_mul_Mz z).symm
    _ ≤ 5 * Mz z := Nat.mul_le_mul_right (Mz z) hg5

private theorem K_factorization_eq {z p : ℕ} (hz : 4 ≤ z) (heven : Even z) (hp : Nat.Prime p) :
    let K := 2 * z ^ 3 * Mz z
    (¬ p ∣ z → K.factorization p = 0) ∧
    (p ∣ z → K.factorization p =
      if p = 2 then 7 * z.factorization p + 3
      else if p = 5 then 7 * z.factorization p - 1
      else 7 * z.factorization p) := by
  intro K
  have hKmul : Nat.gcd 5 z * K = 8 * z ^ 7 := by
    dsimp [K]
    calc Nat.gcd 5 z * (2 * z ^ 3 * Mz z) = 2 * z ^ 3 * (Nat.gcd 5 z * Mz z) := by ring
      _ = 2 * z ^ 3 * (4 * z ^ 4) := by rw [gcd5_mul_Mz]
      _ = 8 * z ^ 7 := by ring
  have hg5_ne : Nat.gcd 5 z ≠ 0 := Nat.ne_of_gt (Nat.gcd_pos_of_pos_left z (by omega))
  have hK_ne : K ≠ 0 := by
    intro h0; rw [h0, mul_zero] at hKmul
    have : 0 < 8 * z ^ 7 := by positivity
    omega
  have hfac_eq := congr_arg (fun n => n.factorization p) hKmul
  rw [Nat.factorization_mul hg5_ne hK_ne, Nat.factorization_mul (by norm_num) (pow_ne_zero 7 (by omega)),
      Nat.factorization_pow, Finsupp.add_apply, Finsupp.add_apply, Finsupp.smul_apply, smul_eq_mul] at hfac_eq
  have h8 : (8 : ℕ).factorization p = if p = 2 then 3 else 0 := by
    rw [show (8 : ℕ) = 2 ^ 3 by norm_num, Nat.Prime.factorization_pow (by decide : Nat.Prime 2),
        Finsupp.single_apply]
    split_ifs <;> omega
  rw [h8] at hfac_eq
  constructor
  · intro hndvd
    have hp2 : p ≠ 2 := by
      intro h; subst h; obtain ⟨w, rfl⟩ := heven; exact hndvd ⟨w, by ring⟩
    simp only [hp2, ite_false, Nat.factorization_eq_zero_of_not_dvd hndvd] at hfac_eq
    omega
  · intro hpz
    by_cases hp2 : p = 2
    · subst hp2
      have hnd2 : ¬ 2 ∣ Nat.gcd 5 z := by
        intro h2; have := dvd_trans h2 (Nat.gcd_dvd_left 5 z); norm_num at this
      simp only [ite_true, Nat.factorization_eq_zero_of_not_dvd hnd2] at hfac_eq ⊢
      omega
    · by_cases hp5 : p = 5
      · subst hp5
        have hg5_eq : Nat.gcd 5 z = 5 :=
          Nat.dvd_antisymm (Nat.gcd_dvd_left 5 z) (Nat.dvd_gcd (dvd_refl 5) hpz)
        have h5f : (5 : ℕ).factorization 5 = 1 := Nat.Prime.factorization_self (by decide : Nat.Prime 5)
        simp only [show (5 : ℕ) ≠ 2 by decide, ite_false, ite_true, hg5_eq, h5f] at hfac_eq ⊢
        omega
      · have hndp : ¬ p ∣ Nat.gcd 5 z := by
          intro hp_g
          have h5 := dvd_trans hp_g (Nat.gcd_dvd_left 5 z)
          exact hp5 ((Nat.prime_dvd_prime_iff_eq hp (by decide : Nat.Prime 5)).mp h5)
        simp only [hp2, hp5, ite_false, Nat.factorization_eq_zero_of_not_dvd hndp] at hfac_eq ⊢
        omega

private theorem level2_tail_dvd {z s : ℕ} {a1 : ℤ} (hz : 4 ≤ z) (heven : Even z) (hs : 1 ≤ s) :
    let r : ℕ := s * z ^ 2
    let K : ℕ := 2 * z ^ 3 * Mz z
    (K : ℤ) ∣ 3 * ∑ x ∈ Finset.range (r - 3),
      (Nat.choose r (x + 4) : ℤ) * (-1) ^ (r - (x + 4)) * (2 * (z : ℤ)) ^ (x + 4) *
        sqAuxSeq (z : ℤ) a1 (x + 4) := by
  intro r K
  have hK_ne : K ≠ 0 := by
    have h4 : 4 * z ^ 4 ≤ 5 * Mz z := Mz_ge_four_fifths z
    have hMz : 1 ≤ Mz z := by
      have : 4 * 4 ^ 4 ≤ 4 * z ^ 4 := Nat.mul_le_mul_left 4 (Nat.pow_le_pow_left hz 4)
      omega
    exact Nat.ne_of_gt (by positivity)
  rw [Finset.mul_sum]
  refine Finset.dvd_sum fun x _ => ?_
  set j := x + 4
  apply nat_dvd_int_of_prime_pow hK_ne
  intro p hp
  have ⟨hnot, hyes⟩ := K_factorization_eq hz heven hp
  by_cases hpz : p ∣ z
  · rw [hyes hpz]
    set e := z.factorization p
    have he1 : 1 ≤ e := (hp.dvd_iff_one_le_factorization (by omega)).mp hpz
    have hp_ez : p ^ e ∣ z := Nat.ordProj_dvd z p
    set m := if p = 2 then e + 1 else e
    have hpm_2z : (p : ℤ) ^ m ∣ 2 * (z : ℤ) := by
      by_cases hp2 : p = 2
      · subst hp2
        dsimp [m]; rw [pow_succ']
        exact mul_dvd_mul (dvd_refl 2) (Int.natCast_dvd_natCast.mpr hp_ez)
      · dsimp [m]; simp only [hp2, ite_false]
        exact dvd_mul_of_dvd_right (Int.natCast_dvd_natCast.mpr hp_ez) 2
    obtain ⟨a, u, hfac, hu⟩ := exists_pow_mul_not_dvd_local hp j (by omega)
    have hgap := level2_val_gap hp he1 (by omega : 4 ≤ j) hfac hu
    dsimp only at hgap
    set ex3 := if p = 3 then 1 else 0
    set exA := if Even j then m else 0
    set targ := if p = 2 then 7 * e + 3 else if p = 5 then 7 * e - 1 else 7 * e
    -- 1. `p^(2*e)` divides `r = s * z^2`
    have hr_dvd : p ^ (2 * e) ∣ r := by
      dsimp [r]
      have : p ^ (2 * e) ∣ z ^ 2 := by rw [pow_mul']; exact pow_dvd_pow_of_dvd hp_ez 2
      exact dvd_mul_of_dvd_right this s
    -- 2. `r * C(r - 1, j - 1) = C(r, j) * j` gives `p^(2*e + j*m + ex3 + exA) ∣ 3 * C(r, j) * (2z)^j * a_j * j`?
    -- Cleaner: prove `p^targ ∣ 3 * C(r, j) * (2z)^j * a_j` directly via `p^(a + targ) ∣ j * (...)`!
    have hr1 : 1 ≤ r := by
      have : 1 ≤ z ^ 2 := Nat.one_le_pow 2 z (by omega)
      exact Nat.mul_pos hs this
    have hchoose : r * Nat.choose (r - 1) (j - 1) = Nat.choose r j * j := by
      obtain ⟨r', hr'⟩ : ∃ r', r = r' + 1 := ⟨r - 1, by omega⟩
      obtain ⟨j', hj'⟩ : ∃ j', j = j' + 1 := ⟨j - 1, by omega⟩
      rw [hr', hj']
      simpa using succ_mul_choose_eq_local r' j'
    have hd_3 : (p : ℤ) ^ ex3 ∣ 3 := by
      dsimp [ex3]; split_ifs with h3
      · subst h3; simp
      · simp
    have hd_ch : (p : ℤ) ^ (2 * e) ∣ (r : ℤ) * (Nat.choose (r - 1) (j - 1) : ℤ) :=
      dvd_mul_of_dvd_left (Int.natCast_dvd_natCast.mpr hr_dvd) _
    have hd_2zj : (p : ℤ) ^ (j * m) ∣ (2 * (z : ℤ)) ^ j := by
      rw [pow_mul']; exact pow_dvd_pow_of_dvd hpm_2z j
    have hd_aj : (p : ℤ) ^ exA ∣ sqAuxSeq (z : ℤ) a1 j := by
      dsimp [exA]; split_ifs with hev
      · obtain ⟨k, hk⟩ := hev
        rw [hk, ← two_mul]
        exact dvd_trans hpm_2z (sqAuxSeq_even_dvd (z : ℤ) a1 k)
      · simp
    have hprod_dvd : (p : ℤ) ^ (ex3 + 2 * e + j * m + exA) ∣
        3 * ((r : ℤ) * (Nat.choose (r - 1) (j - 1) : ℤ)) *
          ((2 * (z : ℤ)) ^ j * sqAuxSeq (z : ℤ) a1 j) := by
      have hpow_assoc : (p : ℤ) ^ (ex3 + 2 * e + j * m + exA) =
          ((p : ℤ) ^ ex3 * (p : ℤ) ^ (2 * e)) * ((p : ℤ) ^ (j * m) * (p : ℤ) ^ exA) := by
        rw [pow_add, pow_add, pow_add]; ring
      rw [hpow_assoc]
      exact mul_dvd_mul (mul_dvd_mul hd_3 hd_ch) (mul_dvd_mul hd_2zj hd_aj)
    have hprod_targ : (p : ℤ) ^ (a + targ) ∣
        3 * ((Nat.choose r j : ℤ) * (j : ℤ)) *
          ((2 * (z : ℤ)) ^ j * sqAuxSeq (z : ℤ) a1 j) := by
      have hch_z : (r : ℤ) * (Nat.choose (r - 1) (j - 1) : ℤ) = (Nat.choose r j : ℤ) * (j : ℤ) := by
        exact_mod_cast hchoose
      rw [← hch_z]
      exact dvd_trans (pow_dvd_pow (p : ℤ) hgap) hprod_dvd
    have hj_z : (j : ℤ) = (p : ℤ) ^ a * (u : ℤ) := by exact_mod_cast hfac
    rw [hj_z, pow_add] at hprod_targ
    have hrew :
        3 * ((Nat.choose r j : ℤ) * ((p : ℤ) ^ a * (u : ℤ))) *
          ((2 * (z : ℤ)) ^ j * sqAuxSeq (z : ℤ) a1 j)
        = (p : ℤ) ^ a * ((u : ℤ) * (3 * ((Nat.choose r j : ℤ) *
            (2 * (z : ℤ)) ^ j * sqAuxSeq (z : ℤ) a1 j))) := by ring
    rw [hrew] at hprod_targ
    have hcancel : (p : ℤ) ^ targ ∣ (u : ℤ) * (3 * ((Nat.choose r j : ℤ) *
        (2 * (z : ℤ)) ^ j * sqAuxSeq (z : ℤ) a1 j)) :=
      (mul_dvd_mul_iff_left (pow_ne_zero a (by exact_mod_cast hp.ne_zero))).mp hprod_targ
    have hcop : IsCoprime ((p : ℤ) ^ targ) (u : ℤ) := by
      have hnat : Nat.Coprime (p ^ targ) u := (hp.coprime_iff_not_dvd.mpr hu).pow_left targ
      exact_mod_cast hnat.isCoprime
    have hmain := hcop.dvd_of_dvd_mul_left hcancel
    have hsign : 3 * ((Nat.choose r j : ℤ) * (-1) ^ (r - j) * (2 * (z : ℤ)) ^ j *
          sqAuxSeq (z : ℤ) a1 j) =
        (-1) ^ (r - j) * (3 * ((Nat.choose r j : ℤ) * (2 * (z : ℤ)) ^ j *
          sqAuxSeq (z : ℤ) a1 j)) := by ring
    rw [hsign]
    exact dvd_mul_of_dvd_right hmain _
  · rw [hnot hpz, pow_zero]; exact one_dvd _

private theorem level2_Mz_divides_squeeze {z s r : ℕ} (hz : 4 ≤ z) (hs : 1 ≤ s) (hr : r = s * z ^ 2)
    (hbound : Mz z ≤ (5 * z ^ 2 + 3) * s + 3) :
    z ^ 4 < 16 * r := by
  have h5M : 4 * z ^ 4 ≤ 5 * Mz z := Mz_ge_four_fifths z
  have h1 : 4 * z ^ 4 ≤ 5 * (5 * z ^ 2 + 3) * s + 15 := by linarith [h5M, hbound]
  have h2 : (4 * z ^ 4 - 15) * (16 * z ^ 2) ≤ 5 * (5 * z ^ 2 + 3) * (16 * r) := by
    have hsub : 4 * z ^ 4 - 15 ≤ 5 * (5 * z ^ 2 + 3) * s := by omega
    have hmul := Nat.mul_le_mul_right (16 * z ^ 2) hsub
    have hrew : 5 * (5 * z ^ 2 + 3) * s * (16 * z ^ 2) = 5 * (5 * z ^ 2 + 3) * (16 * r) := by
      rw [hr]; ring
    linarith
  have hstrict : 5 * (5 * z ^ 2 + 3) * z ^ 4 < (4 * z ^ 4 - 15) * (16 * z ^ 2) := by
    have h15 : 15 ≤ 4 * z ^ 4 := by
      have : 4 ^ 4 ≤ z ^ 4 := Nat.pow_le_pow_left hz 4; omega
    zify [h15]
    set k : ℤ := (z : ℤ) - 4
    have hk : 0 ≤ k := by omega
    have hid :
        (4 * (z : ℤ) ^ 4 - 15) * (16 * (z : ℤ) ^ 2) - 5 * (5 * (z : ℤ) ^ 2 + 3) * (z : ℤ) ^ 4
        = (z : ℤ) ^ 2 * (39 * k ^ 4 + 624 * k ^ 3 + 3729 * k ^ 2 + 9864 * k + 9504) := by
      dsimp [k]; ring
    have hpos : 0 < (z : ℤ) ^ 2 * (39 * k ^ 4 + 624 * k ^ 3 + 3729 * k ^ 2 + 9864 * k + 9504) := by
      positivity
    linarith
  have hlt_mul : 5 * (5 * z ^ 2 + 3) * z ^ 4 < 5 * (5 * z ^ 2 + 3) * (16 * r) :=
    lt_of_lt_of_le hstrict h2
  exact Nat.lt_of_mul_lt_mul_left hlt_mul

private theorem binomAlt_split4 (a : ℕ → ℤ) (c : ℤ) {r : ℕ} (hr : 4 ≤ r) (hr_even : Even r) :
    binomAlt a c r =
      a 0 - (r : ℤ) * c * a 1 + (Nat.choose r 2 : ℤ) * c ^ 2 * a 2 -
      (Nat.choose r 3 : ℤ) * c ^ 3 * a 3 +
      ∑ x ∈ Finset.range (r - 3),
        (Nat.choose r (x + 4) : ℤ) * (-1) ^ (r - (x + 4)) * c ^ (x + 4) * a (x + 4) := by
  obtain ⟨k, hk⟩ := hr_even
  have he0 : (-1 : ℤ) ^ r = 1 := by rw [hk, ← two_mul, pow_mul]; norm_num
  have he1 : (-1 : ℤ) ^ (r - 1) = -1 := by
    have : (-1 : ℤ) ^ r = (-1 : ℤ) ^ (r - 1) * (-1) := by
      rw [← pow_succ, show r - 1 + 1 = r by omega]
    linarith
  have he2 : (-1 : ℤ) ^ (r - 2) = 1 := by
    have : (-1 : ℤ) ^ (r - 1) = (-1 : ℤ) ^ (r - 2) * (-1) := by
      rw [← pow_succ, show r - 2 + 1 = r - 1 by omega]
    linarith
  have he3 : (-1 : ℤ) ^ (r - 3) = -1 := by
    have : (-1 : ℤ) ^ (r - 2) = (-1 : ℤ) ^ (r - 3) * (-1) := by
      rw [← pow_succ, show r - 3 + 1 = r - 2 by omega]
    linarith
  obtain ⟨m, hm⟩ : ∃ m, r = m + 4 := ⟨r - 4, by omega⟩
  have hsub : r - 3 = m + 1 := by omega
  dsimp only [binomAlt]
  rw [show r + 1 = m + 5 by omega]
  rw [Finset.sum_range_succ', Finset.sum_range_succ', Finset.sum_range_succ', Finset.sum_range_succ']
  simp only [Nat.choose_zero_right, Nat.cast_one, one_mul, pow_zero, Nat.sub_zero]
  rw [← hsub, he0, he1, he2, he3, Nat.choose_one_right]
  have hsum_eq :
      ∑ x ∈ Finset.range (r - 3),
        (Nat.choose r (x + 1 + 1 + 1 + 1) : ℤ) * (-1) ^ (r - (x + 1 + 1 + 1 + 1)) *
          c ^ (x + 1 + 1 + 1 + 1) * a (x + 1 + 1 + 1 + 1) =
      ∑ x ∈ Finset.range (r - 3),
        (Nat.choose r (x + 4) : ℤ) * (-1) ^ (r - (x + 4)) * c ^ (x + 4) * a (x + 4) := by
    refine Finset.sum_congr rfl fun x _ => ?_
    rfl
  rw [hsum_eq]
  ring

/-- **Breakthrough 2b (Positive Branch Level-2 `z^4`-adic Squeeze)**:
    For EVERY even `z ≥ 4`, `t ≥ 2`, and `r : ℕ`, if `sqBasePos z r = 2 * z^(2t)`,
    then `z^4 < 16 * t` (i.e., `y^2 < 16 * t`). -/
theorem h2_square_base_level2_pos_squeeze {z t r : ℕ} (hz : 4 ≤ z) (heven : Even z) (ht : 2 ≤ t)
    (heq : sqBasePos (z : ℤ) r = 2 * (z : ℤ) ^ (2 * t)) :
    z ^ 4 < 16 * t := by
  have ⟨hdvd_r, ht_ge_z2⟩ := h2_square_base_principal_pos_kill (by omega) heven ht heq
  obtain ⟨s, hs_eq⟩ := hdvd_r
  have hs1 : 1 ≤ s := by
    rcases Nat.eq_zero_or_pos s with rfl | hs
    · simp at hs_eq; subst hs_eq
      dsimp [sqBasePos] at heq
      have hpow : (z : ℤ) ^ 3 < (z : ℤ) ^ (2 * t) :=
        pow_lt_pow_right₀ (by exact_mod_cast (by omega : 1 < z)) (by omega)
      linarith
    · exact hs
  have hr_eq : r = s * z ^ 2 := by rw [hs_eq]; ring
  have hz2_ge : 16 ≤ z ^ 2 := by
    calc 16 = 4 * 4 := by norm_num
      _ ≤ z * z := Nat.mul_le_mul hz hz
      _ = z ^ 2 := by ring
  have hr4 : 4 ≤ r := by
    have : z ^ 2 ≤ s * z ^ 2 := Nat.le_mul_of_pos_left _ hs1
    omega
  obtain ⟨w, hw⟩ := heven
  have hzw : z = 2 * w := by omega
  have hr_even : Even r := ⟨2 * s * w ^ 2, by rw [hr_eq, hzw]; ring⟩
  set K : ℕ := 2 * z ^ 3 * Mz z
  have hK_dvd_8z7 : (K : ℤ) ∣ 8 * (z : ℤ) ^ 7 := by
    have hmul : (Nat.gcd 5 z : ℤ) * (K : ℤ) = 8 * (z : ℤ) ^ 7 := by
      have : Nat.gcd 5 z * K = 8 * z ^ 7 := by
        dsimp [K]
        calc Nat.gcd 5 z * (2 * z ^ 3 * Mz z) = 2 * z ^ 3 * (Nat.gcd 5 z * Mz z) := by ring
          _ = 2 * z ^ 3 * (4 * z ^ 4) := by rw [gcd5_mul_Mz]
          _ = 8 * z ^ 7 := by ring
      exact_mod_cast this
    exact ⟨(Nat.gcd 5 z : ℤ), by linarith⟩
  have hK_targ : (K : ℤ) ∣ 3 * (2 * (z : ℤ) ^ (2 * t)) := by
    have h4z2 : (4 : ℤ) ∣ (z : ℤ) ^ 2 := ⟨(w : ℤ) ^ 2, by rw [hzw]; push_cast; ring⟩
    have h8z7_z9 : 8 * (z : ℤ) ^ 7 ∣ 2 * (z : ℤ) ^ 9 := by
      obtain ⟨q, hq⟩ := h4z2
      exact ⟨q, by linear_combination 2 * (z : ℤ) ^ 7 * hq⟩
    have hz9_zt : 2 * (z : ℤ) ^ 9 ∣ 2 * (z : ℤ) ^ (2 * t) :=
      mul_dvd_mul_left 2 (pow_dvd_pow (z : ℤ) (by omega))
    exact dvd_mul_of_dvd_right (dvd_trans hK_dvd_8z7 (dvd_trans h8z7_z9 hz9_zt)) 3
  have hK_tail := level2_tail_dvd (a1 := (z : ℤ) ^ 2 + 1) hz ⟨w, hw⟩ hs1
  rw [← hr_eq] at hK_tail
  have hsplit := binomAlt_split4 (sqAuxSeq (z : ℤ) ((z : ℤ) ^ 2 + 1)) (2 * (z : ℤ)) hr4 hr_even
  rw [← sqBasePos_eq_binom_local, heq] at hsplit
  have hc2 : 2 * (Nat.choose r 2 : ℤ) = (r : ℤ) * ((r : ℤ) - 1) := by
    have h := choose_two_mul_two r (by omega)
    zify [show 1 ≤ r by omega] at h; exact h
  have hc3 : 6 * (Nat.choose r 3 : ℤ) = (r : ℤ) * ((r : ℤ) - 1) * ((r : ℤ) - 2) := by
    have h := choose_three_mul_six r (by omega)
    zify [show 2 ≤ r by omega, show 1 ≤ r by omega] at h; exact h
  have hhead :
      3 * (sqAuxSeq (z : ℤ) ((z : ℤ) ^ 2 + 1) 0 -
           (r : ℤ) * (2 * (z : ℤ)) * sqAuxSeq (z : ℤ) ((z : ℤ) ^ 2 + 1) 1 +
           (Nat.choose r 2 : ℤ) * (2 * (z : ℤ)) ^ 2 * sqAuxSeq (z : ℤ) ((z : ℤ) ^ 2 + 1) 2 -
           (Nat.choose r 3 : ℤ) * (2 * (z : ℤ)) ^ 3 * sqAuxSeq (z : ℤ) ((z : ℤ) ^ 2 + 1) 3)
      = 2 * (z : ℤ) ^ 3 * (3 - 3 * (s : ℤ) - 5 * (s : ℤ) * (z : ℤ) ^ 2) +
        8 * (z : ℤ) ^ 7 *
          (-24 * (s : ℤ) ^ 3 * (w : ℤ) ^ 4 + 2 * (s : ℤ) ^ 3 * (w : ℤ) ^ 2 +
           18 * (s : ℤ) ^ 2 * (w : ℤ) ^ 2 - 3 * (s : ℤ)) := by
    have hrz : (r : ℤ) = (s : ℤ) * (z : ℤ) ^ 2 := by exact_mod_cast hr_eq
    have hzwz : (z : ℤ) = 2 * (w : ℤ) := by exact_mod_cast hzw
    dsimp [sqAuxSeq]
    linear_combination
      6 * (z : ℤ) ^ 2 * (2 * (z : ℤ) * ((z : ℤ) ^ 2 + 1) - 2 * (z : ℤ) ^ 3) * hc2 -
      4 * (z : ℤ) ^ 3 * (2 * (z : ℤ) * (2 * (z : ℤ) * ((z : ℤ) ^ 2 + 1) - 2 * (z : ℤ) ^ 3) -
        ((z : ℤ) ^ 2 + 1)) * hc3 +
      (by rw [hrz, hzwz]; ring :
        3 * (2 * (z : ℤ) ^ 3 - (r : ℤ) * (2 * (z : ℤ)) * ((z : ℤ) ^ 2 + 1)) +
        6 * (z : ℤ) ^ 2 * (2 * (z : ℤ) * ((z : ℤ) ^ 2 + 1) - 2 * (z : ℤ) ^ 3) * ((r : ℤ) * ((r : ℤ) - 1)) -
        4 * (z : ℤ) ^ 3 * (2 * (z : ℤ) * (2 * (z : ℤ) * ((z : ℤ) ^ 2 + 1) - 2 * (z : ℤ) ^ 3) -
          ((z : ℤ) ^ 2 + 1)) * ((r : ℤ) * ((r : ℤ) - 1) * ((r : ℤ) - 2)) =
        2 * (z : ℤ) ^ 3 * (3 - 3 * (s : ℤ) - 5 * (s : ℤ) * (z : ℤ) ^ 2) +
        8 * (z : ℤ) ^ 7 *
          (-24 * (s : ℤ) ^ 3 * (w : ℤ) ^ 4 + 2 * (s : ℤ) ^ 3 * (w : ℤ) ^ 2 +
           18 * (s : ℤ) ^ 2 * (w : ℤ) ^ 2 - 3 * (s : ℤ)))
  have hK_lin : (K : ℤ) ∣ 2 * (z : ℤ) ^ 3 * (3 - 3 * (s : ℤ) - 5 * (s : ℤ) * (z : ℤ) ^ 2) := by
    have hsub1 : (K : ℤ) ∣ 3 * (2 * (z : ℤ) ^ (2 * t)) -
        3 * ∑ x ∈ Finset.range (r - 3),
          (Nat.choose r (x + 4) : ℤ) * (-1) ^ (r - (x + 4)) * (2 * (z : ℤ)) ^ (x + 4) *
            sqAuxSeq (z : ℤ) ((z : ℤ) ^ 2 + 1) (x + 4) := dvd_sub hK_targ hK_tail
    have hrem : 3 * (2 * (z : ℤ) ^ (2 * t)) -
        3 * ∑ x ∈ Finset.range (r - 3),
          (Nat.choose r (x + 4) : ℤ) * (-1) ^ (r - (x + 4)) * (2 * (z : ℤ)) ^ (x + 4) *
            sqAuxSeq (z : ℤ) ((z : ℤ) ^ 2 + 1) (x + 4) =
        2 * (z : ℤ) ^ 3 * (3 - 3 * (s : ℤ) - 5 * (s : ℤ) * (z : ℤ) ^ 2) +
        8 * (z : ℤ) ^ 7 *
          (-24 * (s : ℤ) ^ 3 * (w : ℤ) ^ 4 + 2 * (s : ℤ) ^ 3 * (w : ℤ) ^ 2 +
           18 * (s : ℤ) ^ 2 * (w : ℤ) ^ 2 - 3 * (s : ℤ)) := by
      linear_combination 3 * hsplit + hhead
    rw [hrem] at hsub1
    have hK_q : (K : ℤ) ∣ 8 * (z : ℤ) ^ 7 *
        (-24 * (s : ℤ) ^ 3 * (w : ℤ) ^ 4 + 2 * (s : ℤ) ^ 3 * (w : ℤ) ^ 2 +
         18 * (s : ℤ) ^ 2 * (w : ℤ) ^ 2 - 3 * (s : ℤ)) := dvd_mul_of_dvd_left hK_dvd_8z7 _
    simpa only [add_sub_cancel_right] using dvd_sub hsub1 hK_q
  have hMz_dvd : (Mz z : ℤ) ∣ 5 * (s : ℤ) * (z : ℤ) ^ 2 + 3 * (s : ℤ) - 3 := by
    have hK_fac : (K : ℤ) = (2 * (z : ℤ) ^ 3) * (Mz z : ℤ) := by simp [K]
    rw [hK_fac] at hK_lin
    have h1 := (mul_dvd_mul_iff_left (by positivity : (2 * (z : ℤ) ^ 3) ≠ 0)).mp hK_lin
    simpa [show -(3 - 3 * (s : ℤ) - 5 * (s : ℤ) * (z : ℤ) ^ 2) =
      5 * (s : ℤ) * (z : ℤ) ^ 2 + 3 * (s : ℤ) - 3 by ring] using dvd_neg.mpr h1
  have hpos_val : 0 < 5 * (s : ℤ) * (z : ℤ) ^ 2 + 3 * (s : ℤ) - 3 := by
    have : 5 * (1 : ℤ) * 16 ≤ 5 * (s : ℤ) * (z : ℤ) ^ 2 :=
      mul_le_mul (by omega) (by exact_mod_cast hz2_ge) (by omega) (by positivity)
    omega
  have hle_z := Int.le_of_dvd hpos_val hMz_dvd
  have hbound : Mz z ≤ (5 * z ^ 2 + 3) * s + 3 := by
    have : (Mz z : ℤ) ≤ ((5 * z ^ 2 + 3) * s + 3 : ℕ) := by push_cast; linarith
    exact_mod_cast this
  have hsqz := level2_Mz_divides_squeeze hz hs1 hr_eq hbound
  -- Need `r ≤ t`: from `sqBasePos_growth` or direct: we prove `r ≤ t` cleanly via `h2_square_base_principal_pos_kill`?
  -- Wait: `h2_square_base_principal_pos_kill` proved `z^2 ≤ t`, and we need `r ≤ t` (since `sqBasePos z r ≥ 2 * z^(2r - 1)`!).
  -- Let's prove `2 * z^(2r - 1) ≤ sqBasePos z r` in 12 lines below!
  have hr_le_t : r ≤ t := by
    suffices hgrow : ∀ k : ℕ, 2 ≤ k → sqBasePos (z : ℤ) (k - 1) < sqBasePos (z : ℤ) k ∧
        2 * (z : ℤ) ^ (2 * k - 1) ≤ sqBasePos (z : ℤ) k by
      have hge := (hgrow r (by omega)).2
      rw [heq] at hge
      have hpow : z ^ (2 * r - 1) ≤ z ^ (2 * t) := by
        have : (z : ℤ) ^ (2 * r - 1) ≤ (z : ℤ) ^ (2 * t) := by linarith
        exact_mod_cast this
      have hexp := (Nat.pow_le_pow_iff_right (by omega : 1 < z)).mp hpow
      omega
    intro k
    induction k with
    | zero => intro h; omega
    | succ k ih =>
      intro hk
      by_cases hk2 : k + 1 = 2
      · rw [hk2]; change sqBasePos (z : ℤ) 1 < sqBasePos (z : ℤ) 2 ∧ 2 * (z : ℤ) ^ 3 ≤ sqBasePos (z : ℤ) 2
        have h2 : sqBasePos (z : ℤ) 2 = 6 * (z : ℤ) ^ 3 - 4 * (z : ℤ) := by dsimp [sqBasePos]; ring
        have h1 : sqBasePos (z : ℤ) 1 = 2 * (z : ℤ) := rfl
        rw [h2, h1]
        have hz3 : 4 * (z : ℤ) ≤ (z : ℤ) ^ 3 := by
          calc 4 * (z : ℤ) ≤ (z : ℤ) ^ 2 * (z : ℤ) :=
                mul_le_mul_of_nonneg_right (by exact_mod_cast (by omega : 4 ≤ z ^ 2)) (by omega)
            _ = (z : ℤ) ^ 3 := by ring
        constructor <;> linarith
      · obtain ⟨hlt, hge⟩ := ih (by omega)
        have hstep : sqBasePos (z : ℤ) (k + 1) =
            (4 * (z : ℤ) ^ 2 - 2) * sqBasePos (z : ℤ) k - sqBasePos (z : ℤ) (k - 1) := by
          obtain ⟨j, hj⟩ : ∃ j, k = j + 1 := ⟨k - 1, by omega⟩; rw [hj]; rfl
        have hpos : 0 < sqBasePos (z : ℤ) k := lt_of_lt_of_le (by positivity) hge
        have h4z2 : (z : ℤ) ^ 2 + 1 ≤ 4 * (z : ℤ) ^ 2 - 3 := by
          have : (16 : ℤ) ≤ (z : ℤ) ^ 2 := by exact_mod_cast hz2_ge
          linarith
        have hbig := mul_le_mul_of_nonneg_right h4z2 hpos.le
        have hbound' : ((z : ℤ) ^ 2 + 1) * sqBasePos (z : ℤ) k < sqBasePos (z : ℤ) (k + 1) := by
          rw [hstep]; linarith
        have hz2_ge' := mul_le_mul_of_nonneg_left hge (sq_nonneg (z : ℤ))
        have hpow_eq : (z : ℤ) ^ 2 * (2 * (z : ℤ) ^ (2 * k - 1)) = 2 * (z : ℤ) ^ (2 * (k + 1) - 1) := by
          rw [show 2 * (k + 1) - 1 = 2 + (2 * k - 1) by omega, pow_add]; ring
        constructor
        · change sqBasePos (z : ℤ) k < sqBasePos (z : ℤ) (k + 1)
          have : sqBasePos (z : ℤ) k ≤ ((z : ℤ) ^ 2 + 1) * sqBasePos (z : ℤ) k := by
            simpa using mul_le_mul_of_nonneg_right (by linarith [sq_nonneg (z : ℤ)] : 1 ≤ (z : ℤ) ^ 2 + 1) hpos.le
          linarith
        · linarith
  omega

/-- **Breakthrough 2c (Negative Branch Level-2 `z^4`-adic Squeeze)**:
    For EVERY even `z ≥ 4`, `t ≥ 2`, and `r : ℕ`, if `sqBaseNeg z r = 2 * z^(2t)`,
    then `z^4 < 16 * t` (i.e., `y^2 < 16 * t`). -/
theorem h2_square_base_level2_neg_squeeze {z t r : ℕ} (hz : 4 ≤ z) (heven : Even z) (ht : 2 ≤ t)
    (heq : sqBaseNeg (z : ℤ) r = 2 * (z : ℤ) ^ (2 * t)) :
    z ^ 4 < 16 * t := by
  have ⟨hdvd_r, ht_ge_z2⟩ := h2_square_base_principal_neg_kill (by omega) heven ht heq
  obtain ⟨s, hs_eq⟩ := hdvd_r
  have hs1 : 1 ≤ s := by
    rcases Nat.eq_zero_or_pos s with rfl | hs
    · simp at hs_eq; subst hs_eq
      dsimp [sqBaseNeg] at heq
      have hpow : (z : ℤ) ^ 3 < (z : ℤ) ^ (2 * t) :=
        pow_lt_pow_right₀ (by exact_mod_cast (by omega : 1 < z)) (by omega)
      linarith
    · exact hs
  have hr_eq : r = s * z ^ 2 := by rw [hs_eq]; ring
  have hz2_ge : 16 ≤ z ^ 2 := by
    calc 16 = 4 * 4 := by norm_num
      _ ≤ z * z := Nat.mul_le_mul hz hz
      _ = z ^ 2 := by ring
  have hr4 : 4 ≤ r := by
    have : z ^ 2 ≤ s * z ^ 2 := Nat.le_mul_of_pos_left _ hs1
    omega
  obtain ⟨w, hw⟩ := heven
  have hzw : z = 2 * w := by omega
  have hr_even : Even r := ⟨2 * s * w ^ 2, by rw [hr_eq, hzw]; ring⟩
  set K : ℕ := 2 * z ^ 3 * Mz z
  have hK_dvd_8z7 : (K : ℤ) ∣ 8 * (z : ℤ) ^ 7 := by
    have hmul : (Nat.gcd 5 z : ℤ) * (K : ℤ) = 8 * (z : ℤ) ^ 7 := by
      have : Nat.gcd 5 z * K = 8 * z ^ 7 := by
        dsimp [K]
        calc Nat.gcd 5 z * (2 * z ^ 3 * Mz z) = 2 * z ^ 3 * (Nat.gcd 5 z * Mz z) := by ring
          _ = 2 * z ^ 3 * (4 * z ^ 4) := by rw [gcd5_mul_Mz]
          _ = 8 * z ^ 7 := by ring
      exact_mod_cast this
    exact ⟨(Nat.gcd 5 z : ℤ), by linarith⟩
  have hK_targ : (K : ℤ) ∣ 3 * (2 * (z : ℤ) ^ (2 * t)) := by
    have h4z2 : (4 : ℤ) ∣ (z : ℤ) ^ 2 := ⟨(w : ℤ) ^ 2, by rw [hzw]; push_cast; ring⟩
    have h8z7_z9 : 8 * (z : ℤ) ^ 7 ∣ 2 * (z : ℤ) ^ 9 := by
      obtain ⟨q, hq⟩ := h4z2
      exact ⟨q, by linear_combination 2 * (z : ℤ) ^ 7 * hq⟩
    have hz9_zt : 2 * (z : ℤ) ^ 9 ∣ 2 * (z : ℤ) ^ (2 * t) :=
      mul_dvd_mul_left 2 (pow_dvd_pow (z : ℤ) (by omega))
    exact dvd_mul_of_dvd_right (dvd_trans hK_dvd_8z7 (dvd_trans h8z7_z9 hz9_zt)) 3
  set a1 : ℤ := 4 * (z : ℤ) ^ 4 - (z : ℤ) ^ 2 - 1
  have hK_tail := level2_tail_dvd (a1 := a1) hz ⟨w, hw⟩ hs1
  rw [← hr_eq] at hK_tail
  have hsplit := binomAlt_split4 (sqAuxSeq (z : ℤ) a1) (2 * (z : ℤ)) hr4 hr_even
  rw [← sqBaseNeg_eq_binom_local, heq] at hsplit
  have hc2 : 2 * (Nat.choose r 2 : ℤ) = (r : ℤ) * ((r : ℤ) - 1) := by
    have h := choose_two_mul_two r (by omega)
    zify [show 1 ≤ r by omega] at h; exact h
  have hc3 : 6 * (Nat.choose r 3 : ℤ) = (r : ℤ) * ((r : ℤ) - 1) * ((r : ℤ) - 2) := by
    have h := choose_three_mul_six r (by omega)
    zify [show 2 ≤ r by omega, show 1 ≤ r by omega] at h; exact h
  set Qneg : ℤ :=
    -2048 * (s : ℤ) ^ 3 * (w : ℤ) ^ 8 + 384 * (s : ℤ) ^ 3 * (w : ℤ) ^ 6 +
    24 * (s : ℤ) ^ 3 * (w : ℤ) ^ 4 - 2 * (s : ℤ) ^ 3 * (w : ℤ) ^ 2 +
    1536 * (s : ℤ) ^ 2 * (w : ℤ) ^ 6 - 192 * (s : ℤ) ^ 2 * (w : ℤ) ^ 4 -
    30 * (s : ℤ) ^ 2 * (w : ℤ) ^ 2 - 256 * (s : ℤ) * (w : ℤ) ^ 4 +
    24 * (s : ℤ) * (w : ℤ) ^ 2 + 3 * (s : ℤ)
  have hhead :
      3 * (sqAuxSeq (z : ℤ) a1 0 -
           (r : ℤ) * (2 * (z : ℤ)) * sqAuxSeq (z : ℤ) a1 1 +
           (Nat.choose r 2 : ℤ) * (2 * (z : ℤ)) ^ 2 * sqAuxSeq (z : ℤ) a1 2 -
           (Nat.choose r 3 : ℤ) * (2 * (z : ℤ)) ^ 3 * sqAuxSeq (z : ℤ) a1 3)
      = 2 * (z : ℤ) ^ 3 * (3 + 3 * (s : ℤ) + 5 * (s : ℤ) * (z : ℤ) ^ 2) +
        8 * (z : ℤ) ^ 7 * Qneg := by
    have hrz : (r : ℤ) = (s : ℤ) * (z : ℤ) ^ 2 := by exact_mod_cast hr_eq
    have hzwz : (z : ℤ) = 2 * (w : ℤ) := by exact_mod_cast hzw
    dsimp [sqAuxSeq]
    linear_combination
      6 * (z : ℤ) ^ 2 * (2 * (z : ℤ) * a1 - 2 * (z : ℤ) ^ 3) * hc2 -
      4 * (z : ℤ) ^ 3 * (2 * (z : ℤ) * (2 * (z : ℤ) * a1 - 2 * (z : ℤ) ^ 3) - a1) * hc3 +
      (by dsimp [a1, Qneg]; rw [hrz, hzwz]; ring :
        3 * (2 * (z : ℤ) ^ 3 - (r : ℤ) * (2 * (z : ℤ)) * a1) +
        6 * (z : ℤ) ^ 2 * (2 * (z : ℤ) * a1 - 2 * (z : ℤ) ^ 3) * ((r : ℤ) * ((r : ℤ) - 1)) -
        4 * (z : ℤ) ^ 3 * (2 * (z : ℤ) * (2 * (z : ℤ) * a1 - 2 * (z : ℤ) ^ 3) - a1) *
          ((r : ℤ) * ((r : ℤ) - 1) * ((r : ℤ) - 2)) =
        2 * (z : ℤ) ^ 3 * (3 + 3 * (s : ℤ) + 5 * (s : ℤ) * (z : ℤ) ^ 2) +
        8 * (z : ℤ) ^ 7 * Qneg)
  have hK_lin : (K : ℤ) ∣ 2 * (z : ℤ) ^ 3 * (3 + 3 * (s : ℤ) + 5 * (s : ℤ) * (z : ℤ) ^ 2) := by
    have hsub1 := dvd_sub hK_targ hK_tail
    have hrem : 3 * (2 * (z : ℤ) ^ (2 * t)) -
        3 * ∑ x ∈ Finset.range (r - 3),
          (Nat.choose r (x + 4) : ℤ) * (-1) ^ (r - (x + 4)) * (2 * (z : ℤ)) ^ (x + 4) *
            sqAuxSeq (z : ℤ) a1 (x + 4) =
        2 * (z : ℤ) ^ 3 * (3 + 3 * (s : ℤ) + 5 * (s : ℤ) * (z : ℤ) ^ 2) +
        8 * (z : ℤ) ^ 7 * Qneg := by
      linear_combination 3 * hsplit + hhead
    rw [hrem] at hsub1
    simpa only [add_sub_cancel_right] using dvd_sub hsub1 (dvd_mul_of_dvd_left hK_dvd_8z7 Qneg)
  have hMz_dvd : (Mz z : ℤ) ∣ 5 * (s : ℤ) * (z : ℤ) ^ 2 + 3 * (s : ℤ) + 3 := by
    have hK_fac : (K : ℤ) = (2 * (z : ℤ) ^ 3) * (Mz z : ℤ) := by simp [K]
    rw [hK_fac] at hK_lin
    have h1 := (mul_dvd_mul_iff_left (by positivity : (2 * (z : ℤ) ^ 3) ≠ 0)).mp hK_lin
    simpa [show 3 + 3 * (s : ℤ) + 5 * (s : ℤ) * (z : ℤ) ^ 2 =
      5 * (s : ℤ) * (z : ℤ) ^ 2 + 3 * (s : ℤ) + 3 by ring] using h1
  have hpos_val : 0 < 5 * (s : ℤ) * (z : ℤ) ^ 2 + 3 * (s : ℤ) + 3 := by positivity
  have hle_z := Int.le_of_dvd hpos_val hMz_dvd
  have hbound : Mz z ≤ (5 * z ^ 2 + 3) * s + 3 := by
    have : (Mz z : ℤ) ≤ ((5 * z ^ 2 + 3) * s + 3 : ℕ) := by push_cast; linarith
    exact_mod_cast this
  have hsqz := level2_Mz_divides_squeeze hz hs1 hr_eq hbound
  have hr_le_t : r ≤ t := by
    suffices hgrow : ∀ k : ℕ, 1 ≤ k → sqBaseNeg (z : ℤ) (k - 1) < sqBaseNeg (z : ℤ) k ∧
        2 * (z : ℤ) ^ (2 * k + 3) ≤ sqBaseNeg (z : ℤ) k by
      have hge := (hgrow r (by omega)).2
      rw [heq] at hge
      have hpow : z ^ (2 * r + 3) ≤ z ^ (2 * t) := by
        have : (z : ℤ) ^ (2 * r + 3) ≤ (z : ℤ) ^ (2 * t) := by linarith
        exact_mod_cast this
      have hexp := (Nat.pow_le_pow_iff_right (by omega : 1 < z)).mp hpow
      omega
    intro k
    induction k with
    | zero => intro h; omega
    | succ k ih =>
      intro hk
      by_cases hk1 : k = 0
      · subst hk1
        change sqBaseNeg (z : ℤ) 0 < sqBaseNeg (z : ℤ) 1 ∧ 2 * (z : ℤ) ^ 5 ≤ sqBaseNeg (z : ℤ) 1
        dsimp [sqBaseNeg]
        have hz3 : 4 * (z : ℤ) ≤ (z : ℤ) ^ 3 := by
          calc 4 * (z : ℤ) ≤ (z : ℤ) ^ 2 * (z : ℤ) :=
                mul_le_mul_of_nonneg_right (by exact_mod_cast (by omega : 4 ≤ z ^ 2)) (by omega)
            _ = (z : ℤ) ^ 3 := by ring
        have hz5 : 4 * (z : ℤ) ^ 3 ≤ (z : ℤ) ^ 5 := by
          calc 4 * (z : ℤ) ^ 3 ≤ (z : ℤ) ^ 2 * (z : ℤ) ^ 3 :=
                mul_le_mul_of_nonneg_right (by exact_mod_cast (by omega : 4 ≤ z ^ 2)) (by positivity)
            _ = (z : ℤ) ^ 5 := by ring
        constructor <;> linarith
      · obtain ⟨hlt, hge⟩ := ih (by omega)
        have hstep : sqBaseNeg (z : ℤ) (k + 1) =
            (4 * (z : ℤ) ^ 2 - 2) * sqBaseNeg (z : ℤ) k - sqBaseNeg (z : ℤ) (k - 1) := by
          obtain ⟨j, hj⟩ : ∃ j, k = j + 1 := ⟨k - 1, by omega⟩; rw [hj]; rfl
        have hpos : 0 < sqBaseNeg (z : ℤ) k := lt_of_lt_of_le (by positivity) hge
        have h4z2 : (z : ℤ) ^ 2 + 1 ≤ 4 * (z : ℤ) ^ 2 - 3 := by
          have : (16 : ℤ) ≤ (z : ℤ) ^ 2 := by exact_mod_cast hz2_ge
          linarith
        have hbig := mul_le_mul_of_nonneg_right h4z2 hpos.le
        have hbound' : ((z : ℤ) ^ 2 + 1) * sqBaseNeg (z : ℤ) k < sqBaseNeg (z : ℤ) (k + 1) := by
          rw [hstep]; linarith
        have hz2_ge' := mul_le_mul_of_nonneg_left hge (sq_nonneg (z : ℤ))
        have hpow_eq : (z : ℤ) ^ 2 * (2 * (z : ℤ) ^ (2 * k + 3)) = 2 * (z : ℤ) ^ (2 * (k + 1) + 3) := by
          rw [show 2 * (k + 1) + 3 = 2 + (2 * k + 3) by omega, pow_add]; ring
        constructor
        · change sqBaseNeg (z : ℤ) k < sqBaseNeg (z : ℤ) (k + 1)
          have : sqBaseNeg (z : ℤ) k ≤ ((z : ℤ) ^ 2 + 1) * sqBaseNeg (z : ℤ) k := by
            simpa using mul_le_mul_of_nonneg_right (by linarith [sq_nonneg (z : ℤ)] : 1 ≤ (z : ℤ) ^ 2 + 1) hpos.le
          linarith
        · linarith
  omega

/-- **Elementary Reduced-Form Counting Bound**:
    For every `y ≥ 2`, `∑_{a = 1}^{y - 1} a = y * (y - 1) / 2 < y^2 / 2`, so every
    imaginary-quadratic class number bound `h(𝒪_y) ≤ ∑_{a=1}^{y-1} a` implies `8 * m ≤ h(𝒪_y) < y^2 / 2`,
    i.e., `16 * m < y^2`, closing the Dual-Quadratic Squeeze against `y^2 < 16 * t`. -/
theorem reduced_forms_count_lt {y : ℕ} (hy : 2 ≤ y) :
    2 * (∑ a ∈ Finset.Ico 1 y, a) < y ^ 2 := by
  have hsum : 2 * (∑ a ∈ Finset.Ico 1 y, a) = y * (y - 1) := by
    have h0 : ∑ a ∈ Finset.Ico 1 y, a = ∑ a ∈ Finset.range y, a := by
      symm
      rw [← Nat.Ico_zero_eq_range, Finset.sum_eq_sum_Ico_succ_bot (by omega : 0 < y)]
      simp
    rw [h0, mul_comm, Finset.sum_range_id_mul_two]
  rw [hsum, sq]
  exact Nat.mul_lt_mul_of_pos_left (by omega) (by omega)


end GoormaghtighH2SmallUnit

-- === DEP: h2_zone5_cuts_and_nagell.lean ===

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


end GoormaghtighH2Frontier

-- === TARGET: h2_frontier_62_to_2000_rq.lean ===

/-! Auto-generated by `gen_h2_frontier_2000.py`: certifies 863 / 970 even bases in [62, 2000]. -/

namespace GoormaghtighH2Frontier2000

open GoormaghtighH2RealQuad
open GoormaghtighH2SmallUnit
open GoormaghtighH2Frontier

theorem h2_y62 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 62 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y66 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 66 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 2) (T := 129) (W := 16) (evenW := true) (by omega) (by omega) (by omega) (by omega) (fun _ => ⟨8, by ring⟩) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y68 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 68 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 23) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y74 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 74 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y78 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 78 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y80 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 80 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y84 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 84 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y86 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 86 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 29) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y92 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 92 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 6) (T := 1574) (W := 165) (evenW := false) (by omega) (by omega) (by omega) (by omega) (fun h => absurd h (by first | norm_num | decide +kernel)) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y96 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 96 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 17) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y98 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 98 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y102 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 102 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 2) (T := 201) (W := 20) (evenW := true) (by omega) (by omega) (by omega) (by omega) (fun _ => ⟨10, by ring⟩) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y104 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 104 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y108 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 108 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y114 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 114 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y116 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 116 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y120 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 120 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y122 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 122 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 41) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y134 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 134 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y138 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 138 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y140 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 140 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 47) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y144 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 144 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y146 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 146 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 2) (T := 289) (W := 24) (evenW := true) (by omega) (by omega) (by omega) (by omega) (fun _ => ⟨12, by ring⟩) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y150 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 150 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 11) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y152 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 152 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y158 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 158 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 53) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y164 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 164 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y168 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 168 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y170 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 170 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y174 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 174 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y176 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 176 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 59) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y186 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 186 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y188 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 188 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y194 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 194 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y198 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 198 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y204 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 204 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y206 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 206 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y212 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 212 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 71) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y216 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 216 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 11) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y218 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 218 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y222 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 222 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 23) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y224 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 224 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y228 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 228 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y230 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 230 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y234 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 234 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y236 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 236 (2 * t)) : False :=
  h2_small_unit_impossible (T := 46) (W := 3) (by omega) ⟨118, rfl⟩ (by omega) (by omega) (by omega) (by omega) (by norm_num) h
theorem h2_y242 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 242 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y246 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 246 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 18) (T := 51841) (W := 3312) (evenW := true) (by omega) (by omega) (by omega) (by omega) (fun _ => ⟨1656, by ring⟩) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y248 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 248 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 83) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y252 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 252 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y254 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 254 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y258 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 258 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y260 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 260 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y264 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 264 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y266 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 266 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 89) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y270 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 270 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 9) (T := 13449) (W := 820) (evenW := true) (by omega) (by omega) (by omega) (by omega) (fun _ => ⟨410, by ring⟩) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y276 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 276 (2 * t)) : False :=
  h2_small_unit_odd_T_impossible (T := 199) (W := 12) (by omega) ⟨138, rfl⟩ (by omega) (by omega) (by omega) (by omega) ⟨6, by ring⟩ (by norm_num) h
theorem h2_y278 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 278 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y282 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 282 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 11) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y284 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 284 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y288 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 288 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 17) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y290 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 290 (2 * t)) : False :=
  h2_square_plus_one_impossible (m := 17) (by omega) ht h
theorem h2_y294 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 294 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y296 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 296 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y300 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 300 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 17) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y302 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 302 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 101) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y308 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 308 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y314 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 314 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y318 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 318 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y320 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 320 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 107) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y324 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 324 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y326 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 326 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 11) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y332 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 332 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y336 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 336 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 2) (T := 604) (W := 33) (evenW := false) (by omega) (by omega) (by omega) (by omega) (fun h => absurd h (by first | norm_num | decide +kernel)) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y338 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 338 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 113) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y344 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 344 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y348 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 348 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y350 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 350 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y354 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 354 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y356 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 356 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 17) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y360 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 360 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 23) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y362 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 362 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y368 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 368 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y372 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 372 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 3) (T := 1695) (W := 88) (evenW := true) (by omega) (by omega) (by omega) (by omega) (fun _ => ⟨44, by ring⟩) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y374 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 374 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y378 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 378 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y384 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 384 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y386 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 386 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y390 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 390 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 17) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y392 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 392 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 131) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y396 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 396 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 29) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y398 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 398 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y402 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 402 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 17) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y404 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 404 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y408 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 408 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y410 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 410 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 137) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y414 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 414 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y422 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 422 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y426 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 426 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 23) (T := 143649) (W := 6968) (evenW := true) (by omega) (by omega) (by omega) (by omega) (fun _ => ⟨3484, by ring⟩) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y428 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 428 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y434 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 434 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y438 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 438 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y440 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 440 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y444 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 444 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y446 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 446 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 149) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y450 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 450 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y452 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 452 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 23) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y456 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 456 (2 * t)) : False :=
  h2_small_unit_impossible (T := 64) (W := 3) (by omega) ⟨228, rfl⟩ (by omega) (by omega) (by omega) (by omega) (by norm_num) h
theorem h2_y458 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 458 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y464 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 464 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y468 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 468 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y470 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 470 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 17) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y474 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 474 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y476 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 476 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y480 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 480 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 11) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y482 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 482 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 23) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y486 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 486 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 2) (T := 969) (W := 44) (evenW := true) (by omega) (by omega) (by omega) (by omega) (fun _ => ⟨22, by ring⟩) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y488 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 488 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y492 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 492 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 17) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y494 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 494 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y498 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 498 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y500 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 500 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 167) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y504 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 504 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y516 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 516 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y518 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 518 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 173) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y524 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 524 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y528 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 528 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 23) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y530 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 530 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y534 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 534 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y536 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 536 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 179) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y540 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 540 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 4) (T := 3970) (W := 171) (evenW := false) (by omega) (by omega) (by omega) (by omega) (fun h => absurd h (by first | norm_num | decide +kernel)) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y546 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 546 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 11) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y548 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 548 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y554 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 554 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y558 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 558 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y560 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 560 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y564 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 564 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y566 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 566 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y570 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 570 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 29) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y572 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 572 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 191) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y578 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 578 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y582 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 582 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y584 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 584 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y588 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 588 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y590 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 590 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 197) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y594 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 594 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y602 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 602 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y606 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 606 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 17) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y608 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 608 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 29) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y612 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 612 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 11) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y614 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 614 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y618 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 618 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y620 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 620 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y624 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 624 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y626 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 626 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y636 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 636 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 23) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y638 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 638 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y642 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 642 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 41) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y644 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 644 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y648 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 648 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y654 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 654 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y656 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 656 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y660 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 660 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 4) (T := 5930) (W := 231) (evenW := false) (by omega) (by omega) (by omega) (by omega) (fun h => absurd h (by first | norm_num | decide +kernel)) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y662 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 662 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 17) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y666 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 666 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 23) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y668 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 668 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y672 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 672 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 12) (T := 58620) (W := 2263) (evenW := false) (by omega) (by omega) (by omega) (by omega) (fun h => absurd h (by first | norm_num | decide +kernel)) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y674 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 674 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y678 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 678 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y680 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 680 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 227) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y684 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 684 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y686 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 686 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 29) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y690 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 690 (2 * t)) : False :=
  h2_small_unit_impossible (T := 105) (W := 4) (by omega) ⟨345, rfl⟩ (by omega) (by omega) (by omega) (by omega) (by norm_num) h
theorem h2_y692 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 692 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y696 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 696 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 17) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y698 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 698 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 233) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y704 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 704 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y708 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 708 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y710 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 710 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y714 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 714 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y716 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 716 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 239) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y722 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 722 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 11) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y726 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 726 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 5) (T := 9801) (W := 364) (evenW := true) (by omega) (by omega) (by omega) (by omega) (fun _ => ⟨182, by ring⟩) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y728 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 728 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y732 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 732 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 2) (T := 730) (W := 27) (evenW := false) (by omega) (by omega) (by omega) (by omega) (fun h => absurd h (by first | norm_num | decide +kernel)) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y734 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 734 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y738 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 738 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y744 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 744 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y746 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 746 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y752 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 752 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 251) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y758 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 758 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y762 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 762 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 51) (T := 1280001) (W := 46400) (evenW := true) (by omega) (by omega) (by omega) (by omega) (fun _ => ⟨23200, by ring⟩) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y764 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 764 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y768 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 768 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y770 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 770 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 257) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y774 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 774 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y776 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 776 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 17) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y780 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 780 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y782 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 782 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y786 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 786 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 2) (T := 1569) (W := 56) (evenW := true) (by omega) (by omega) (by omega) (by omega) (fun _ => ⟨28, by ring⟩) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y788 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 788 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 263) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y792 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 792 (2 * t)) : False :=
  h2_small_unit_impossible (T := 225) (W := 8) (by omega) ⟨396, rfl⟩ (by omega) (by omega) (by omega) (by omega) (by norm_num) h
theorem h2_y794 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 794 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y798 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 798 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 17) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y800 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 800 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y804 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 804 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y806 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 806 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 269) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y810 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 810 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 11) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y818 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 818 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y824 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 824 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y828 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 828 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y830 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 830 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 47) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y834 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 834 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y836 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 836 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y840 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 840 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 29) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y842 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 842 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 281) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y846 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 846 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y848 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 848 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y854 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 854 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y858 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 858 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y860 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 860 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 41) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y864 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 864 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y866 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 866 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 17) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y872 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 872 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y876 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 876 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 11) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y878 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 878 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 293) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y884 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 884 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y888 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 888 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y890 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 890 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y894 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 894 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y896 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 896 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 23) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y900 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 900 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 17) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y902 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 902 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 2) (T := 1801) (W := 60) (evenW := true) (by omega) (by omega) (by omega) (by omega) (fun _ => ⟨30, by ring⟩) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y906 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 906 (2 * t)) : False :=
  h2_small_unit_impossible (T := 361) (W := 12) (by omega) ⟨453, rfl⟩ (by omega) (by omega) (by omega) (by omega) (by norm_num) h
theorem h2_y908 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 908 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y912 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 912 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y914 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 914 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y918 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 918 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y920 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 920 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 11) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y924 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 924 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y926 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 926 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y932 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 932 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 311) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y936 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 936 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 53) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y938 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 938 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y942 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 942 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 23) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y944 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 944 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y948 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 948 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y950 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 950 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 317) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y954 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 954 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y956 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 956 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y960 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 960 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 2) (T := 960) (W := 31) (evenW := false) (by omega) (by omega) (by omega) (by omega) (fun h => absurd h (by first | norm_num | decide +kernel)) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y962 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 962 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y968 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 968 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 17) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y974 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 974 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y978 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 978 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y980 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 980 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y984 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 984 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y986 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 986 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 47) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y996 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 996 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 116) (T := 8835999) (W := 280120) (evenW := true) (by omega) (by omega) (by omega) (by omega) (fun _ => ⟨140060, by ring⟩) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y998 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 998 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1002 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1002 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 17) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1004 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1004 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1008 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1008 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1010 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1010 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 30) (T := 583201) (W := 18360) (evenW := true) (by omega) (by omega) (by omega) (by omega) (fun _ => ⟨9180, by ring⟩) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y1014 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1014 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1016 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1016 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1022 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1022 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1026 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1026 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 2) (T := 2049) (W := 64) (evenW := true) (by omega) (by omega) (by omega) (by omega) (fun _ => ⟨32, by ring⟩) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y1028 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1028 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1034 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1034 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1038 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1038 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1040 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1040 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 347) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1044 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1044 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1046 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1046 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 26) (T := 456191) (W := 14112) (evenW := true) (by omega) (by omega) (by omega) (by omega) (fun _ => ⟨7056, by ring⟩) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y1050 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1050 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 23) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1052 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1052 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1058 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1058 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 353) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1064 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1064 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1068 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1068 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1070 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1070 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1074 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1074 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1076 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1076 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 359) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1080 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1080 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 23) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1082 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1082 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 17) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1086 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1086 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 5) (T := 17919) (W := 544) (evenW := true) (by omega) (by omega) (by omega) (by omega) (fun _ => ⟨272, by ring⟩) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y1088 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1088 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1092 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1092 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 29) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1094 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1094 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1098 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1098 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1104 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1104 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1106 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1106 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1110 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1110 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1112 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1112 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 53) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1116 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1116 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 17) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1118 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1118 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1124 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1124 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1128 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1128 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1130 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1130 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 29) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1134 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1134 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1140 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1140 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 11) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1142 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1142 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1146 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1146 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 65) (T := 3135009) (W := 92648) (evenW := true) (by omega) (by omega) (by omega) (by omega) (fun _ => ⟨46324, by ring⟩) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y1148 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1148 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 383) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1154 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1154 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1158 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1158 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1160 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1160 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1164 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1164 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1166 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1166 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 389) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1172 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1172 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 17) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1176 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1176 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1178 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1178 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1184 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1184 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1188 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1188 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 29) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1194 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1194 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1196 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1196 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1202 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1202 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 401) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1206 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1206 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 17) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1208 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1208 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1212 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1212 (2 * t)) : False :=
  h2_small_unit_impossible (T := 174) (W := 5) (by omega) ⟨606, rfl⟩ (by omega) (by omega) (by omega) (by omega) (by norm_num) h
theorem h2_y1214 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1214 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1218 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1218 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 23) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1220 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1220 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1224 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1224 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1226 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1226 (2 * t)) : False :=
  h2_square_plus_one_impossible (m := 35) (by omega) ht h
theorem h2_y1232 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1232 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1236 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1236 (2 * t)) : False :=
  h2_small_unit_impossible (T := 246) (W := 7) (by omega) ⟨618, rfl⟩ (by omega) (by omega) (by omega) (by omega) (by norm_num) h
theorem h2_y1238 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1238 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 59) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1242 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1242 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1244 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1244 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1248 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1248 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1250 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1250 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1254 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1254 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1256 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1256 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 419) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1266 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1266 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 29) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1268 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1268 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1272 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1272 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 11) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1274 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1274 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1278 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1278 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1280 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1280 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 23) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1284 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1284 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1286 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1286 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1292 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1292 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 431) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1298 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1298 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1304 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1304 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1308 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1308 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1310 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1310 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 23) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1314 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1314 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1316 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1316 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 11) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1320 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1320 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 17) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1322 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1322 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1326 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1326 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 23) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1328 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1328 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 443) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1334 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1334 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1338 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1338 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1340 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1340 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1344 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1344 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1346 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1346 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 449) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1352 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1352 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1356 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1356 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 23) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1358 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1358 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1362 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1362 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 29) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1364 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1364 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1368 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1368 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1370 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1370 (2 * t)) : False :=
  h2_square_plus_one_impossible (m := 37) (by omega) ht h
theorem h2_y1374 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1374 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1376 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1376 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1380 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1380 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 41) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1382 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1382 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 461) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1388 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1388 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1392 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1392 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 100) (T := 9081305) (W := 243492) (evenW := true) (by omega) (by omega) (by omega) (by omega) (fun _ => ⟨121746, by ring⟩) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y1394 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1394 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1398 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1398 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1400 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1400 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 467) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1404 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1404 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1410 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1410 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 17) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1412 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1412 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1418 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1418 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1422 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1422 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 17) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1424 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1424 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1428 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1428 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1430 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1430 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1434 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1434 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1436 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1436 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 479) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1440 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1440 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1446 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1446 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 2) (T := 2889) (W := 76) (evenW := true) (by omega) (by omega) (by omega) (by omega) (fun _ => ⟨38, by ring⟩) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y1448 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1448 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1454 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1454 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1458 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1458 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1464 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1464 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1466 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1466 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1470 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1470 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 11) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1472 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1472 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 491) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1476 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1476 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 24) (T := 561799) (W := 14628) (evenW := true) (by omega) (by omega) (by omega) (by omega) (fun _ => ⟨7314, by ring⟩) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y1478 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1478 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 17) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1484 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1484 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1488 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1488 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1490 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1490 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 71) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1494 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1494 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1496 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1496 (2 * t)) : False :=
  h2_small_unit_impossible (T := 116) (W := 3) (by omega) ⟨748, rfl⟩ (by omega) (by omega) (by omega) (by omega) (by norm_num) h
theorem h2_y1502 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1502 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1506 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1506 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1508 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1508 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 503) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1512 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1512 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 17) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1514 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1514 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1518 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1518 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1520 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1520 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1524 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1524 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1526 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1526 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 509) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1536 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1536 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 29) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1538 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1538 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1544 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1544 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1548 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1548 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1550 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1550 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1554 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1554 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1556 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1556 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1562 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1562 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 521) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1568 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1568 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1572 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1572 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1574 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1574 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1578 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1578 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1580 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1580 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 17) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1584 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1584 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1586 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1586 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 23) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1592 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1592 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1596 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1596 (2 * t)) : False :=
  h2_small_unit_impossible (T := 639) (W := 16) (by omega) ⟨798, rfl⟩ (by omega) (by omega) (by omega) (by omega) (by norm_num) h
theorem h2_y1598 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1598 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 41) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1602 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1602 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 11) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1604 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1604 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1608 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1608 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1610 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1610 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1614 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1614 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1616 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1616 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1626 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1626 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 17) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1628 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1628 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1632 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1632 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 23) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1634 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1634 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1638 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1638 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1644 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1644 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1646 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1646 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1652 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1652 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 29) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1656 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1656 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 18) (T := 320409) (W := 7876) (evenW := true) (by omega) (by omega) (by omega) (by omega) (fun _ => ⟨3938, by ring⟩) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y1658 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1658 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1664 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1664 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1668 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1668 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1670 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1670 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 557) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1674 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1674 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1676 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1676 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 47) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1680 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1680 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 41) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1682 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1682 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1688 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1688 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 563) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1694 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1694 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1698 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1698 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1700 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1700 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1704 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1704 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1706 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1706 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 569) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1710 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1710 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 29) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1712 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1712 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 11) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1716 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1716 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 17) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1718 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1718 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1724 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1724 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1728 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1728 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1730 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1730 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 29) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1734 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1734 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1736 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1736 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1740 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1740 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 23) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1742 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1742 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 83) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1748 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1748 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1752 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1752 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 6) (T := 34815) (W := 832) (evenW := true) (by omega) (by omega) (by omega) (by omega) (fun _ => ⟨416, by ring⟩) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y1754 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1754 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1758 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1758 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1760 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1760 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 587) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1764 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1764 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1766 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1766 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 2) (T := 3529) (W := 84) (evenW := true) (by omega) (by omega) (by omega) (by omega) (fun _ => ⟨42, by ring⟩) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y1770 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1770 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1772 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1772 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1778 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1778 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 593) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1784 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1784 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1788 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1788 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1790 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1790 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1794 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1794 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1796 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1796 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 599) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1800 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1800 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 11) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1808 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1808 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1812 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1812 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 12) (T := 146690) (W := 3447) (evenW := false) (by omega) (by omega) (by omega) (by omega) (fun h => absurd h (by first | norm_num | decide +kernel)) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y1814 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1814 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1818 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1818 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 17) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1824 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1824 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1826 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1826 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1830 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1830 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 17) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1832 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1832 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 47) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1836 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1836 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1838 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1838 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1844 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1844 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1848 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1848 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1850 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1850 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 617) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1854 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1854 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1856 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1856 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 78) (T := 7373836) (W := 171207) (evenW := false) (by omega) (by omega) (by omega) (by omega) (fun h => absurd h (by first | norm_num | decide +kernel)) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y1862 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1862 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1866 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1866 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 11) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1868 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1868 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 89) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1872 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1872 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 41) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1874 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1874 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1878 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1878 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1880 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1880 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1884 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1884 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1886 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1886 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 17) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1890 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1890 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 53) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1898 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1898 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1902 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1902 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1904 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1904 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1908 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1908 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 23) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1910 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1910 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 11) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1914 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1914 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1916 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1916 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1920 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1920 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 17) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1922 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1922 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 641) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1926 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1926 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 41) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1928 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1928 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1932 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1932 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 11) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1934 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1934 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1938 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1938 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1940 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1940 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 647) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1944 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1944 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1946 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1946 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1952 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1952 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1956 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1956 (2 * t)) : False :=
  h2_nagell_box_cert_kill (Q_max := 2) (T := 2874) (W := 65) (evenW := false) (by omega) (by omega) (by omega) (by omega) (fun h => absurd h (by first | norm_num | decide +kernel)) (by norm_num) (by norm_num) (by decide +kernel) h
theorem h2_y1958 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1958 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 653) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1962 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1962 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 29) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1964 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1964 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1968 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1968 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 11) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1970 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1970 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1974 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1974 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1976 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1976 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 659) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1986 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1986 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 59) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1988 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1988 (2 * t)) : False :=
  h2_kill_y_add_one_nine (by first | norm_num | decide +kernel) h
theorem h2_y1994 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1994 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 5) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y1998 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 1998 (2 * t)) : False :=
  h2_kill_three_y_add_one_prime (q := 5) (by omega) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h
theorem h2_y2000 {x t : ℕ} (ht : 2 ≤ t) (h : x ^ 2 + x + 1 = repunit 2000 (2 * t)) : False :=
  h2_kill_y_add_one_prime (q := 23) (by first | norm_num | decide +kernel) (by omega) (by first | norm_num | decide +kernel) (by first | norm_num | decide +kernel) h

end GoormaghtighH2Frontier2000

#print axioms GoormaghtighH2Frontier2000.h2_y66
#print axioms GoormaghtighH2Frontier2000.h2_y246
#print axioms GoormaghtighH2Frontier2000.h2_y500
#print axioms GoormaghtighH2Frontier2000.h2_y2000
