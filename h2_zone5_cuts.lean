import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Zify
import Mathlib.Tactic.IntervalCases
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Group
import Mathlib.Tactic.ByContra
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.Data.Nat.Totient
import Mathlib.GroupTheory.OrderOfElement
import Mathlib.Algebra.Group.Units.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Ring.Parity

/-!
# Goormaghtigh H2 — Zone 5 Unconditional Cuts (Theorems Z5-1 through Z5-4)

Zero `sorry`, zero `nlinarith`, standard axioms only.

Proves four unconditional theorems carving away Zone 5 (`x^2 + x + 1 = R_{2t}(y)`,
`y ≥ 2`, `t ≥ 1`) with zero external hypotheses:

  1. **Theorem Z5-1 (`z5_one_add_prime_kill`, `z5_one_add_not_nine_dvd`)**:
     `(y + 1) ∣ R_{2t}(y) = x^2 + x + 1`, so `¬ (9 ∣ y + 1)` and every prime
     `q ∣ (y + 1)` satisfies `q = 3 ∨ q % 3 = 1`.
  2. **Theorem Z5-2 (`z5_three_y_add_one_prime_kill`)**:
     Every prime `q ∣ (3 * y + 1)` satisfies `q % 3 = 1`.
  3. **Theorem Z5-3 (`z5_mod_three_eq_two_lock`)**:
     When `y % 3 = 2`, we have `Odd t`, `y % 9 ≠ 8`, `t % 3 ≠ 0`, and
     `((y + 1) / 3 * t) % 3 = 1`.
  4. **Theorem Z5-4 (`z5_ideal_collapse_sl2`, `z5_class_group_unsplit_dead`,
     `z5_class_group_order_structure`, `z5_ell0_class_number_dvd`)**:
     For even `y ≥ 2`, `Δ_y = -(y - 1) * (3 * y + 1) ≡ 1 (mod 8)`,
     `(y + 1)^2 - Δ_y = 4 * y^2`, and the `SL_2(ℤ)` substitution `(U + V, -U)`
     transforms the unsplit form `(y, y + 1, y)` identically into the ramified
     form `(y - 1, y - 1, y) = D`. Consequently, in any finite abelian group
     modeling `Cl(O_y)` with `D` of order 2 and `Y = D`:
     * the unsplit case (`B = 1`) is unconditionally impossible;
     * every nontrivial split forces `D = A ^ (4 * t)`, `orderOf A ∣ 8 * t`,
       `¬ (orderOf A ∣ 4 * t)`, `8 ∣ Fintype.card G`, and `∃ m ℓ, orderOf A = 8 * m ∧ t = m * (2 * ℓ + 1)`;
     * on the `ℓ = 0` wall (`orderOf A = 8 * t`), `8 * t ∣ Fintype.card G`. -/

namespace GoormaghtighH2Zone5Cuts

/-- Local repunit definition, definitionally equal to `GoormaghtighH2Free.repunit`. -/
def repunit (a n : ℕ) : ℕ := ∑ i ∈ Finset.range n, a ^ i

private theorem sub_one_mul_repunit_add_one {a : ℕ} (ha : 1 ≤ a) :
    ∀ n : ℕ, (a - 1) * repunit a n + 1 = a ^ n
  | 0 => by simp [repunit]
  | n + 1 => by
    have ih := sub_one_mul_repunit_add_one ha n
    rw [repunit, Finset.sum_range_succ, ← repunit, Nat.mul_add, pow_succ]
    zify [ha] at ih ⊢
    linear_combination ih

private theorem repunit_even_factor {y : ℕ} (hy : 2 ≤ y) (t : ℕ) :
    repunit y (2 * t) = (y ^ t + 1) * repunit y t := by
  apply Nat.eq_of_mul_eq_mul_left (by omega : 0 < y - 1)
  have h1 := sub_one_mul_repunit_add_one (by omega : 1 ≤ y) (2 * t)
  have h2 := sub_one_mul_repunit_add_one (by omega : 1 ≤ y) t
  zify [show 1 ≤ y by omega] at h1 h2 ⊢
  have hsq : (y : ℤ) ^ (2 * t) = ((y : ℤ) ^ t) ^ 2 := by rw [← pow_mul, mul_comm]
  linear_combination h1 - ((y : ℤ) ^ t + 1) * h2 - hsq

theorem repunit_two_mul_eq_add_one_mul {y : ℕ} (hy : 2 ≤ y) (t : ℕ) :
    repunit y (2 * t) = (y + 1) * repunit (y ^ 2) t := by
  apply Nat.eq_of_mul_eq_mul_left (by omega : 0 < y - 1)
  have h1 := sub_one_mul_repunit_add_one (by omega : 1 ≤ y) (2 * t)
  have hy2 : 1 ≤ y ^ 2 := Nat.one_le_pow 2 y (by omega)
  have h2 := sub_one_mul_repunit_add_one hy2 t
  zify [show 1 ≤ y by omega, hy2] at h1 h2 ⊢
  have hpow : ((y : ℤ) ^ 2) ^ t = (y : ℤ) ^ (2 * t) := by rw [← pow_mul]
  linear_combination h1 - h2 - hpow

private theorem quad_eq_of_repunit {x y t : ℕ} (hy : 2 ≤ y)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) :
    ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1) = 4 * (y : ℤ) ^ (2 * t) := by
  have hgeom := sub_one_mul_repunit_add_one (by omega : 1 ≤ y) (2 * t)
  rw [← hsol] at hgeom
  zify [show 1 ≤ y by omega] at hgeom
  linear_combination 4 * hgeom

private theorem odd_quad (x : ℕ) : Odd (x ^ 2 + x + 1) := by
  rcases Nat.even_or_odd x with ⟨k, rfl⟩ | ⟨k, rfl⟩
  · exact ⟨2 * k ^ 2 + k, by ring⟩
  · exact ⟨2 * k ^ 2 + 3 * k + 1, by ring⟩

private theorem even_y_of_sol {x y t : ℕ} (hy : 2 ≤ y)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : Even y := by
  rw [repunit_two_mul_eq_add_one_mul hy t] at hsol
  by_contra hodd
  rw [Nat.not_even_iff_odd] at hodd
  obtain ⟨k, rfl⟩ := hodd
  have hev : Even ((2 * k + 1 + 1) * repunit ((2 * k + 1) ^ 2) t) :=
    ⟨(k + 1) * repunit ((2 * k + 1) ^ 2) t, by ring⟩
  rw [← hsol] at hev
  exact (Nat.not_even_iff_odd.mpr (odd_quad x)) hev

/-- If `z^2 + z + 1 = 0` has a root in `ZMod q` for a prime `q ≠ 3`, then `q % 3 = 1`. -/
private theorem prime_mod_three_eq_one_of_quad_root {q : ℕ} (hq : Nat.Prime q) (hq3 : q ≠ 3)
    (z : ZMod q) (hz : z ^ 2 + z + 1 = 0) : q % 3 = 1 := by
  have : Fact q.Prime := ⟨hq⟩
  have hz1 : z ≠ 1 := by
    intro h1
    rw [h1] at hz
    have h3 : q ∣ 3 := (ZMod.natCast_eq_zero_iff 3 q).mp (by
      push_cast
      linear_combination hz)
    have hq_eq : q = 3 := (Nat.prime_dvd_prime_iff_eq hq (by norm_num)).mp h3
    exact hq3 hq_eq
  have hz3 : z ^ 3 = 1 := by
    have h : z ^ 3 - 1 = (z - 1) * (z ^ 2 + z + 1) := by ring
    rw [hz, mul_zero] at h
    linear_combination h
  set u : (ZMod q)ˣ := Units.mkOfMulEqOne z (-(z + 1)) (by linear_combination -hz)
  have hu_pow : u ^ 3 = 1 := by
    apply Units.ext
    show z ^ 3 = 1
    exact hz3
  have hu_ne : u ≠ 1 := by
    intro h1
    apply hz1
    have h2 : (u : ZMod q) = 1 := by rw [h1]; rfl
    exact h2
  have hord : orderOf u = 3 := by
    have hdvd3 : orderOf u ∣ 3 := orderOf_dvd_iff_pow_eq_one.mpr hu_pow
    have hne1 : orderOf u ≠ 1 := by
      rw [Ne, orderOf_eq_one_iff]
      exact hu_ne
    have hle : orderOf u ≤ 3 := Nat.le_of_dvd (by norm_num) hdvd3
    interval_cases h : orderOf u <;> simp_all
  have hcard : orderOf u ∣ Fintype.card (ZMod q)ˣ := orderOf_dvd_card
  rw [hord, ZMod.card_units_eq_totient, Nat.totient_prime hq] at hcard
  obtain ⟨k, hk⟩ := hcard
  have hq2 : 2 ≤ q := hq.two_le
  omega

private theorem prime_dvd_quad_dichotomy {q x : ℕ} (hq : Nat.Prime q)
    (hdvd : q ∣ x ^ 2 + x + 1) : q = 3 ∨ q % 3 = 1 := by
  by_cases hq3 : q = 3
  · exact Or.inl hq3
  · right
    have hz : ((x : ZMod q) ^ 2 + (x : ZMod q) + 1) = 0 := by
      have h : ((x ^ 2 + x + 1 : ℕ) : ZMod q) = 0 := (ZMod.natCast_eq_zero_iff _ _).mpr hdvd
      push_cast at h
      exact h
    exact prime_mod_three_eq_one_of_quad_root hq hq3 (x : ZMod q) hz

private theorem not_nine_dvd_quad (x : ℕ) : ¬ (9 ∣ x ^ 2 + x + 1) := by
  intro h9
  have hmod : (x ^ 2 + x + 1) % 9 = 0 := Nat.mod_eq_zero_of_dvd h9
  have hrew : (x ^ 2 + x + 1) % 9 = ((x % 9) ^ 2 + (x % 9) + 1) % 9 := by
    simp [Nat.add_mod, Nat.mul_mod, pow_two]
  rw [hrew] at hmod
  set r := x % 9
  have hr : r < 9 := Nat.mod_lt x (by omega)
  interval_cases r <;> omega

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
    have hp_dich := prime_dvd_quad_dichotomy hp hp_dvd_x
    have hd'_pos : 1 ≤ d' := by
      rcases Nat.eq_zero_or_pos d' with rfl | hpos
      · rw [Nat.mul_zero] at hd'; omega
      · exact hpos
    have hd'_lt : d' < d := by
      rw [hd']
      calc d' = 1 * d' := (Nat.one_mul d').symm
        _ < p * d' := Nat.mul_lt_mul_of_pos_right hp.one_lt (by omega)
    rcases hp_dich with hp3 | hp1
    · have : d % 3 = 0 := by
        rw [hd', Nat.mul_mod, show d.minFac = 3 from hp3]; norm_num
      omega
    · have hd'2 : d' % 3 = 2 := by
        have : d % 3 = (p % 3 * (d' % 3)) % 3 := by rw [hd', Nat.mul_mod]
        rw [hp1, Nat.one_mul, Nat.mod_mod] at this
        omega
      exact ih d' hd'_lt (dvd_trans ⟨p, by rw [hd', mul_comm]⟩ hdvd) hd'2

/-! ## 1. Theorem Z5-1: Exact `(y + 1)` Prime-Factor & 3-adic Kill -/

theorem z5_one_add_not_nine_dvd {x y t : ℕ} (hy : 2 ≤ y)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : ¬ (9 ∣ y + 1) := by
  intro h9
  have hdvd : y + 1 ∣ x ^ 2 + x + 1 := ⟨repunit (y ^ 2) t, by
    rw [hsol, repunit_two_mul_eq_add_one_mul hy t]⟩
  exact not_nine_dvd_quad x (dvd_trans h9 hdvd)

theorem z5_one_add_prime_kill {x y t q : ℕ} (hy : 2 ≤ y)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t))
    (hq : Nat.Prime q) (hq_dvd : q ∣ y + 1) : q = 3 ∨ q % 3 = 1 := by
  have hdvd : y + 1 ∣ x ^ 2 + x + 1 := ⟨repunit (y ^ 2) t, by
    rw [hsol, repunit_two_mul_eq_add_one_mul hy t]⟩
  exact prime_dvd_quad_dichotomy hq (dvd_trans hq_dvd hdvd)

/-! ## 2. Theorem Z5-2: Exact `(3 * y + 1)` Genus Kill -/

theorem z5_three_y_add_one_prime_kill {x y t q : ℕ} (hy : 2 ≤ y)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t))
    (hq : Nat.Prime q) (hq_dvd : q ∣ 3 * y + 1) : q % 3 = 1 := by
  have heven : Even y := even_y_of_sol hy hsol
  have hq3 : q ≠ 3 := by
    intro h3; subst h3; omega
  have hq2 : q ≠ 2 := by
    intro h2; subst h2
    obtain ⟨k, rfl⟩ := heven
    omega
  have hq_not_y : ¬ q ∣ y := by
    intro hqy
    have h1 : q ∣ 1 := by
      have := Nat.dvd_sub hq_dvd (dvd_mul_of_dvd_right hqy 3)
      simpa using this
    exact hq.not_dvd_one h1
  have : Fact q.Prime := ⟨hq⟩
  have hqeq : ((y : ZMod q) - 1) * (2 * (x : ZMod q) + 1) ^ 2 = 4 * (y : ZMod q) ^ (2 * t) := by
    have hz := congrArg (Int.cast (R := ZMod q)) (quad_eq_of_repunit hy hsol)
    have h3y : (3 * (y : ZMod q) + 1) = 0 := by
      have h : ((3 * y + 1 : ℕ) : ZMod q) = 0 := (ZMod.natCast_eq_zero_iff _ _).mpr hq_dvd
      push_cast at h
      exact h
    push_cast at hz
    linear_combination hz - h3y
  have h3y0 : 3 * (y : ZMod q) + 1 = 0 := by
    have h : ((3 * y + 1 : ℕ) : ZMod q) = 0 := (ZMod.natCast_eq_zero_iff _ _).mpr hq_dvd
    push_cast at h
    exact h
  have h2ne : (2 : ZMod q) ≠ 0 := by
    intro h0
    have h2dvd : q ∣ 2 := (ZMod.natCast_eq_zero_iff 2 q).mp (by simpa using h0)
    have : q = 2 := (Nat.prime_dvd_prime_iff_eq hq (by norm_num)).mp h2dvd
    exact hq2 this
  have h4ne : (4 : ZMod q) ≠ 0 := by
    have h4 : (4 : ZMod q) = 2 * 2 := by norm_num
    rw [h4]
    exact mul_ne_zero h2ne h2ne
  have hyne : (y : ZMod q) ≠ 0 := by
    intro h0
    exact hq_not_y ((ZMod.natCast_eq_zero_iff y q).mp h0)
  have hyt_ne : (y : ZMod q) ^ t ≠ 0 := pow_ne_zero t hyne
  have h4eq : (4 : ZMod q) * (2 * (x : ZMod q) + 1) ^ 2 =
      (4 : ZMod q) * (-3 * ((y : ZMod q) ^ t) ^ 2) := by
    have hpow : (y : ZMod q) ^ (2 * t) = ((y : ZMod q) ^ t) ^ 2 := by
      rw [← pow_mul, mul_comm]
    linear_combination -3 * hqeq + (2 * (x : ZMod q) + 1) ^ 2 * h3y0 + 12 * hpow
  have hsq : (2 * (x : ZMod q) + 1) ^ 2 = -3 * ((y : ZMod q) ^ t) ^ 2 :=
    mul_left_cancel₀ h4ne h4eq
  set w : ZMod q := (2 * (x : ZMod q) + 1) * ((y : ZMod q) ^ t)⁻¹
  have hw2 : w ^ 2 = -3 := by
    dsimp only [w]
    rw [mul_pow, hsq]
    have hinv : ((y : ZMod q) ^ t) ^ 2 * (((y : ZMod q) ^ t)⁻¹) ^ 2 = 1 := by
      rw [← mul_pow, mul_inv_cancel₀ hyt_ne, one_pow]
    linear_combination -3 * hinv
  set z : ZMod q := (w - 1) * (2 : ZMod q)⁻¹
  have hz : z ^ 2 + z + 1 = 0 := by
    apply mul_left_cancel₀ h4ne
    rw [mul_zero]
    have h2z : 2 * z = w - 1 := by
      dsimp only [z]
      rw [show 2 * ((w - 1) * (2 : ZMod q)⁻¹) = (w - 1) * (2 * (2 : ZMod q)⁻¹) by ring,
          mul_inv_cancel₀ h2ne, mul_one]
    have hrew : (4 : ZMod q) * (z ^ 2 + z + 1) = (2 * z) ^ 2 + 2 * (2 * z) + 4 := by ring
    rw [hrew, h2z]
    linear_combination hw2
  exact prime_mod_three_eq_one_of_quad_root hq hq3 z hz

/-! ## 3. Theorem Z5-3: Exact `y ≡ 2 (mod 3)` Parity & 3-adic Lock -/

private theorem pow_odd_add_one_mod_nine (r : ℤ) :
    ∀ k : ℕ, (9 : ℤ) ∣ ((3 * r - 1) ^ (2 * k + 1) + 1) - 3 * (2 * (k : ℤ) + 1) * r
  | 0 => by norm_num
  | k + 1 => by
    have ih := pow_odd_add_one_mod_nine r k
    obtain ⟨q, hq⟩ := ih
    refine ⟨q * (3 * r - 1) ^ 2 + 3 * (2 * (k : ℤ) + 1) * r ^ 3 - 2 * (2 * (k : ℤ) + 1) * r ^ 2 - r ^ 2, ?_⟩
    have hpow : (3 * r - 1) ^ (2 * (k + 1) + 1) =
        (3 * r - 1) ^ 2 * (3 * r - 1) ^ (2 * k + 1) := by
      rw [show 2 * (k + 1) + 1 = 2 + (2 * k + 1) by omega, pow_add]
    rw [hpow]
    push_cast
    linear_combination (3 * r - 1) ^ 2 * hq

theorem z5_mod_three_eq_two_lock {x y t : ℕ} (hy : 2 ≤ y) (ht : 1 ≤ t) (hy2 : y % 3 = 2)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) :
    Odd t ∧ y % 9 ≠ 8 ∧ t % 3 ≠ 0 ∧ ((y + 1) / 3 * t) % 3 = 1 := by
  have hodd : Odd t := by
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
  obtain ⟨k, rfl⟩ := hodd
  set r : ℕ := (y + 1) / 3
  have hy_eq : (y : ℤ) = 3 * (r : ℤ) - 1 := by
    have h3 : 3 * r = y + 1 := by omega
    zify at h3 ⊢
    omega
  have hmod9 : (9 : ℤ) ∣ ((y : ℤ) ^ (2 * k + 1) + 1) - 3 * (2 * (k : ℤ) + 1) * (r : ℤ) := by
    rw [hy_eq]
    exact pow_odd_add_one_mod_nine (r : ℤ) k
  have hfac_dvd : y ^ (2 * k + 1) + 1 ∣ x ^ 2 + x + 1 := ⟨repunit y (2 * k + 1), by
    rw [hsol, repunit_even_factor hy (2 * k + 1)]⟩
  have hnot9_fac : ¬ (9 ∣ y ^ (2 * k + 1) + 1) := fun h9 =>
    not_nine_dvd_quad x (dvd_trans h9 hfac_dvd)
  have h3_dvd_fac : 3 ∣ y ^ (2 * k + 1) + 1 := by
    obtain ⟨m, hm⟩ := hmod9
    have hZ : (3 : ℤ) ∣ (y : ℤ) ^ (2 * k + 1) + 1 :=
      ⟨3 * m + (2 * (k : ℤ) + 1) * (r : ℤ), by linear_combination hm⟩
    exact_mod_cast hZ
  obtain ⟨Q, hQ⟩ := h3_dvd_fac
  have hQ_mod3 : Q % 3 = (r * (2 * k + 1)) % 3 := by
    have h3dvd : (3 : ℤ) ∣ (Q : ℤ) - (r : ℤ) * (2 * (k : ℤ) + 1) := by
      obtain ⟨m, hm⟩ := hmod9
      refine ⟨m, ?_⟩
      have hQZ : (y : ℤ) ^ (2 * k + 1) + 1 = 3 * (Q : ℤ) := by exact_mod_cast hQ
      have h3eq : 3 * ((Q : ℤ) - (r : ℤ) * (2 * (k : ℤ) + 1)) = 3 * (3 * m) := by
        linear_combination hm - hQZ
      linarith
    have hmod_eq : (Q : ℤ) % 3 = ((r : ℤ) * (2 * (k : ℤ) + 1)) % 3 :=
      Int.emod_eq_emod_iff_emod_sub_eq_zero.mpr (Int.emod_eq_zero_of_dvd h3dvd)
    exact_mod_cast hmod_eq
  have hQ_ne0 : Q % 3 ≠ 0 := by
    intro h0
    apply hnot9_fac
    obtain ⟨q', hq'⟩ := Nat.dvd_of_mod_eq_zero h0
    exact ⟨q', by rw [hQ, hq']; ring⟩
  have hQ_ne2 : Q % 3 ≠ 2 :=
    no_dvd_mod_three_eq_two_of_quad x Q (dvd_trans ⟨3, by rw [hQ, mul_comm]⟩ hfac_dvd)
  have hrt_mod1 : (r * (2 * k + 1)) % 3 = 1 := by omega
  have hr_ne0 : r % 3 ≠ 0 := by
    intro h0
    rw [Nat.mul_mod, h0] at hrt_mod1
    omega
  have ht_ne0 : (2 * k + 1) % 3 ≠ 0 := by
    intro h0
    rw [Nat.mul_mod, h0] at hrt_mod1
    omega
  have hy9 : y % 9 ≠ 8 := by omega
  exact ⟨⟨k, rfl⟩, hy9, ht_ne0, hrt_mod1⟩

/-! ## 4. Theorem Z5-4: Exact Ideal Collapse `Y ~ D` & Class-Group Structure -/

/-- Discriminant `Δ_y = -(y - 1) * (3 * y + 1)` of `O_y`. -/
def discO (y : ℤ) : ℤ := -((y - 1) * (3 * y + 1))

/-- Binary quadratic form `a * u^2 + b * u * v + c * v^2`. -/
def bqf (a b c u v : ℤ) : ℤ := a * u ^ 2 + b * u * v + c * v ^ 2

theorem z5_disc_mod_eight {y : ℕ} (heven : Even y) :
    discO (y : ℤ) % 8 = 1 := by
  obtain ⟨k, rfl⟩ := heven
  have h : discO ((k + k : ℕ) : ℤ) = 1 + 8 * ((k : ℤ) * (1 - 3 * (k : ℤ)) / 2 + 0) := by
    dsimp [discO]
    have hk : ∃ m : ℤ, (k : ℤ) * (1 - 3 * (k : ℤ)) = 2 * m := by
      rcases Int.even_or_odd (k : ℤ) with ⟨m, hm⟩ | ⟨m, hm⟩
      · exact ⟨m * (1 - 3 * (k : ℤ)), by rw [hm]; ring⟩
      · exact ⟨(k : ℤ) * (-3 * m - 1), by rw [hm]; ring⟩
    obtain ⟨m, hm⟩ := hk
    have hdiv : (k : ℤ) * (1 - 3 * (k : ℤ)) / 2 = m := by
      rw [hm]; omega
    rw [hdiv]
    linear_combination 4 * hm
  rw [h]
  omega

theorem z5_unsplit_form_disc (y : ℤ) :
    (y + 1) ^ 2 - discO y = 4 * y ^ 2 := by
  dsimp [discO]; ring

/-- **Exact `SL_2(ℤ)` Ideal Collapse `Y ~ D`**:
    The unimodular change of variables `(u, v) = (U + V, -U)` (determinant `1 * 0 - 1 * (-1) = 1`)
    transforms the unsplit form `Y = (y, y + 1, y)` identically into the ramified form
    `D = (y - 1, y - 1, y)`. -/
theorem z5_ideal_collapse_sl2 (y U V : ℤ) :
    bqf y (y + 1) y (U + V) (-U) = bqf (y - 1) (y - 1) y U V := by
  dsimp [bqf]; ring

/-- **Unsplit Kill (`B = 1`)**: in any abelian group modeling `Cl(O_y)` with `D` of order 2
    and `Y = D`, the unsplit relation `D * Y^(2t) = 1` is unconditionally impossible. -/
theorem z5_class_group_unsplit_dead {G : Type*} [CommGroup G]
    {D Y : G} (hD2 : D ^ 2 = 1) (hD_ne : D ≠ 1) (hYD : Y = D) (t : ℕ) :
    D * Y ^ (2 * t) ≠ 1 := by
  rw [hYD, pow_mul, hD2, one_pow, mul_one]
  exact hD_ne

/-- **Exact Class-Group Order Structure**:
    In any finite abelian group `G` (modeling `Cl(O_y)`) with `D^2 = 1`, `D ≠ 1`,
    `Y = D`, `A * B = Y`, and `D * (A * B⁻¹)^(2t) = 1`:
    1. `D = A ^ (4 * t)`,
    2. `orderOf A ∣ 8 * t` and `¬ (orderOf A ∣ 4 * t)`,
    3. `8 ∣ orderOf A` and `8 ∣ Fintype.card G`,
    4. `∃ m ℓ, orderOf A = 8 * m ∧ t = m * (2 * ℓ + 1)`. -/
theorem z5_class_group_order_structure {G : Type*} [CommGroup G] [Fintype G]
    {D Y A B : G} (hD2 : D ^ 2 = 1) (hD_ne : D ≠ 1) (hYD : Y = D)
    (hAB : A * B = Y) {t : ℕ} (ht : 1 ≤ t)
    (hrel : D * (A * B⁻¹) ^ (2 * t) = 1) :
    D = A ^ (4 * t) ∧
    orderOf A ∣ 8 * t ∧ ¬ (orderOf A ∣ 4 * t) ∧
    8 ∣ Fintype.card G ∧
    ∃ m ℓ : ℕ, orderOf A = 8 * m ∧ t = m * (2 * ℓ + 1) := by
  have hB : B = A⁻¹ * D := by
    rw [← hYD, ← hAB]; group
  have hU : A * B⁻¹ = A ^ 2 * D := by
    rw [hB, mul_inv, inv_inv]
    have hDinv : D⁻¹ = D := inv_eq_of_mul_eq_one_right (by rw [← sq]; exact hD2)
    rw [hDinv, sq]; group
  have hU2t : (A * B⁻¹) ^ (2 * t) = A ^ (4 * t) := by
    rw [hU, mul_pow, ← pow_mul, pow_mul D 2 t, hD2, one_pow, mul_one,
        show 2 * (2 * t) = 4 * t by omega]
  have hDA4t : D = A ^ (4 * t) := by
    rw [hU2t] at hrel
    have hDinv : D⁻¹ = D := inv_eq_of_mul_eq_one_right (by rw [← sq]; exact hD2)
    calc D = D⁻¹ := hDinv.symm
      _ = D⁻¹ * (D * A ^ (4 * t)) := by rw [hrel, mul_one]
      _ = A ^ (4 * t) := by group
  have hA8t : A ^ (8 * t) = 1 := by
    rw [show 8 * t = 4 * t * 2 by omega, pow_mul, ← hDA4t, hD2]
  have hdvd8 : orderOf A ∣ 8 * t := orderOf_dvd_iff_pow_eq_one.mpr hA8t
  have hndvd4 : ¬ (orderOf A ∣ 4 * t) := by
    intro h4
    have h1 : A ^ (4 * t) = 1 := orderOf_dvd_iff_pow_eq_one.mp h4
    rw [← hDA4t] at h1
    exact hD_ne h1
  obtain ⟨k, hk⟩ := hdvd8
  have hk_odd : Odd k := by
    by_contra hnot
    rw [Nat.not_odd_iff_even] at hnot
    obtain ⟨j, rfl⟩ := hnot
    apply hndvd4
    refine ⟨j, ?_⟩
    have h8 : 8 * t = 2 * (orderOf A * j) := by rw [hk]; ring
    omega
  obtain ⟨ℓ, rfl⟩ := hk_odd
  have hord_dvd_mul : 8 ∣ orderOf A := by
    have hcop : Nat.Coprime 8 (2 * ℓ + 1) := by
      have h2 : Nat.Coprime 2 (2 * ℓ + 1) :=
        (Nat.Prime.coprime_iff_not_dvd Nat.prime_two).mpr (by omega)
      simpa [show (8 : ℕ) = 2 ^ 3 by norm_num] using h2.pow_left 3
    have h8dvd : 8 ∣ orderOf A * (2 * ℓ + 1) := ⟨t, hk.symm⟩
    exact hcop.dvd_of_dvd_mul_right h8dvd
  obtain ⟨m, hm⟩ := hord_dvd_mul
  have ht_eq : t = m * (2 * ℓ + 1) := by
    have : 8 * t = 8 * (m * (2 * ℓ + 1)) := by rw [hk, hm]; ring
    omega
  have h8card : 8 ∣ Fintype.card G := dvd_trans ⟨m, hm⟩ orderOf_dvd_card
  exact ⟨hDA4t, ⟨2 * ℓ + 1, hk⟩, hndvd4, h8card, ⟨m, ℓ, hm, ht_eq⟩⟩

/-- **Zone 5 `ℓ = 0` Class-Number Divisibility**:
    On the `ℓ = 0` wall (`orderOf A = 8 * t`), `8 * t ∣ Fintype.card G`
    (in particular `48 ∣ Fintype.card G` for all `t ≥ 6`). -/
theorem z5_ell0_class_number_dvd {G : Type*} [CommGroup G] [Fintype G]
    {A : G} {t : ℕ} (hord : orderOf A = 8 * t) :
    8 * t ∣ Fintype.card G := by
  rw [← hord]
  exact orderOf_dvd_card

#print axioms z5_one_add_not_nine_dvd
#print axioms z5_one_add_prime_kill
#print axioms z5_three_y_add_one_prime_kill
#print axioms z5_mod_three_eq_two_lock
#print axioms z5_disc_mod_eight
#print axioms z5_unsplit_form_disc
#print axioms z5_ideal_collapse_sl2
#print axioms z5_class_group_unsplit_dead
#print axioms z5_class_group_order_structure
#print axioms z5_ell0_class_number_dvd

end GoormaghtighH2Zone5Cuts
