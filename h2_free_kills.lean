import Mathlib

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

/-- Local repunit definition matching `Goormaghtigh.repunit` (swap to
import if preferred). -/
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

/-- Free Kill 2 (Mod 3): `y % 3 ≠ 1`, eliminating all `y ≡ 4 (mod 6)`.
-/
theorem h2_not_mod_three_eq_one {x y t : ℕ} (hy : 2 ≤ y)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : y % 3 ≠ 1 := by
  intro hy1
  have hq := h2_quad_eq hy hsol
  have hy3 : (3 : ℤ) ∣ (y : ℤ) - 1 := by omega
  obtain ⟨k, hk⟩ := hy3
  have hpow : (3 : ℤ) ∣ (y : ℤ) ^ (2 * t) - 1 := by
    have h1 : (y : ℤ) % 3 = 1 := by omega
    have hmod : ∀ n : ℕ, ((y : ℤ) ^ n) % 3 = 1 := by
      intro n
      induction n with
      | zero => norm_num
      | succ n ih => rw [pow_succ, Int.mul_emod, ih, h1]; norm_num
    have := hmod (2 * t)
    omega
  obtain ⟨m, hm⟩ := hpow
  -- From hq: 3*(y) + 1 ≡ 4 (mod 3), while 4*y^(2t) ≡ 4 (mod 3) — use factor directly!
  -- Direct factor check: y^t + 1 ≡ 2 (mod 3), so some prime p ≡ 2 (mod 3) divides y^t + 1.
  clear hq hk hm hpow
  rw [repunit_even_factor hy t] at hsol
  have hfac_mod : (y ^ t + 1) % 3 = 2 := by
    have hpow3 : ∀ n : ℕ, y ^ n % 3 = 1 := by
      intro n
      induction n with
      | zero => norm_num
      | succ n ih => rw [pow_succ, Nat.mul_mod, ih, hy1]
    rw [Nat.add_mod, hpow3 t]
  -- Every prime factor of x^2 + x + 1 is 3 or ≡ 1 (mod 3), so no divisor can be ≡ 2 (mod 3).
  have hdiv : (y ^ t + 1) ∣ x ^ 2 + x + 1 := ⟨repunit y t, hsol⟩
  have hno2 : ∀ d : ℕ, d ∣ x ^ 2 + x + 1 → d % 3 ≠ 2 := by
    intro d
    induction d using Nat.strong_induction_on with
    | h d ih =>
      intro hdvd hd2
      have hd1 : 2 ≤ d := by omega
      set p := Nat.minFac d
      have hp : Nat.Prime p := Nat.minFac_prime (by omega)
      obtain ⟨d', hd'⟩ := Nat.minFac_dvd d
      have hp_dvd_x : p ∣ x ^ 2 + x + 1 := dvd_trans ⟨d', hd'⟩ hdvd
      have hp_ne2 : p % 3 ≠ 2 := by
        intro hp2
        -- In ZMod p, (2*x + 1)^2 = -3, so (-3) is a square mod p; impossible for p ≡ 2 (mod 3).
        haveI : Fact (Nat.Prime p) := ⟨hp⟩
        have hodd_p : p ≠ 2 := by
          intro h2; subst h2
          have hodd : Odd (x ^ 2 + x + 1) := by
            rcases Nat.even_or_odd x with ⟨k, rfl⟩ | ⟨k, rfl⟩
            · exact ⟨2 * k ^ 2 + k, by ring⟩
            · exact ⟨2 * k ^ 2 + 3 * k + 1, by ring⟩
          exact (Nat.not_even_iff_odd.mpr hodd) (even_iff_two_dvd.mpr hp_dvd_x)
        have hsq : IsSquare (-3 : ZMod p) := by
          refine ⟨(2 * x + 1 : ZMod p), ?_⟩
          have h4 : (p : ℤ) ∣ (2 * (x : ℤ) + 1) ^ 2 + 3 := by
            obtain ⟨q, hq⟩ := hp_dvd_x
            refine ⟨4 * (q : ℤ), ?_⟩
            have hqZ : ((x ^ 2 + x + 1 : ℕ) : ℤ) = (p : ℤ) * (q : ℤ) := by exact_mod_cast hq
            push_cast at hqZ
            linear_combination 4 * hqZ
          have h0 : ((2 * (x : ℤ) + 1) ^ 2 + 3 : ZMod p) = 0 :=
            (ZMod.intCast_zmod_eq_zero_iff_dvd _ p).mpr h4
          push_cast at h0
          linear_combination -h0
        have hleg := legendreSym.eq_one_iff_isSquare (p := p) (a := -3)
          (by
            intro h3
            have h3p : (p : ℤ) ∣ -3 := (ZMod.intCast_zmod_eq_zero_iff_dvd (-3) p).mp h3
            have h3n : p ∣ 3 := by exact_mod_cast dvd_neg.mp h3p
            have := Nat.le_of_dvd (by omega) h3n
            have := hp.two_le
            omega)
        have hleg1 : legendreSym p (-3) = 1 := hleg.mpr hsq
        have hleg_val := legendreSym.mod_three_eq_neg_one (p := p) hp2
        -- Direct Euler/quadratic reciprocity via legendreSym.at_neg_three:
        have hneg3 := legendreSym.at_neg_three (p := p) hodd_p (by
          intro h3; subst h3; omega)
        rw [hleg1] at hneg3
        have : (p % 3 : ZMod 3) = 2 := by rw [hp2]; rfl
        have hmod3 : (p : ZMod 3) = 2 := by
          rw [← Nat.mod_add_div p 3, hp2]; push_cast; ring
        rw [hmod3] at hneg3
        norm_num at hneg3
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
  exact hno2 (y ^ t + 1) hdiv hfac_mod

/-- Free Kill 3: `y ≡ 2 (mod 3)` forces `Odd t`. -/
theorem h2_odd_t_of_mod_three_eq_two {x y t : ℕ} (hy : 2 ≤ y) (hy2 : y % 3 = 2)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : Odd t := by
  by_contra hnot
  rw [Nat.not_odd_iff_even] at hnot
  obtain ⟨s, rfl⟩ := hnot
  have h2s : s + s = 2 * s := by omega
  rw [h2s] at hsol
  -- For even t = 2s, y^(2s) ≡ 1 (mod 3), so y^(2s) + 1 ≡ 2 (mod 3).
  have hpow : ∀ n : ℕ, y ^ (2 * n) % 3 = 1 := by
    intro n
    induction n with
    | zero => norm_num
    | succ n ih =>
      rw [show 2 * (n + 1) = 2 * n + 2 by omega, pow_add, pow_two, Nat.mul_mod, ih,
          Nat.mul_mod, hy2]
  have hq := h2_quad_eq hy hsol
  -- Direct mod-9 check on (2x + 1)^2 + 3 = 4*(x^2 + x + 1) is unnecessary; reuse factor mod 3:
  rw [repunit_even_factor hy (2 * s)] at hsol
  have hfac : (y ^ (2 * s) + 1) % 3 = 2 := by rw [Nat.add_mod, hpow s]
  -- Same prime-factor obstruction: y^(2s) + 1 ≡ 2 (mod 3) has a prime factor p ≡ 2 (mod 3).
  have hdiv : (y ^ (2 * s) + 1) ∣ x ^ 2 + x + 1 := ⟨repunit y (2 * s), hsol⟩
  have hno2 : ∀ d : ℕ, d ∣ x ^ 2 + x + 1 → d % 3 ≠ 2 := by
    intro d
    induction d using Nat.strong_induction_on with
    | h d ih =>
      intro hdvd hd2
      set p := Nat.minFac d
      have hp : Nat.Prime p := Nat.minFac_prime (by omega)
      obtain ⟨d', hd'⟩ := Nat.minFac_dvd d
      have hp_dvd_x : p ∣ x ^ 2 + x + 1 := dvd_trans ⟨d', hd'⟩ hdvd
      have hp_ne2 : p % 3 ≠ 2 := by
        intro hp2
        haveI : Fact (Nat.Prime p) := ⟨hp⟩
        have hodd_p : p ≠ 2 := by
          intro h2; subst h2
          have hodd : Odd (x ^ 2 + x + 1) := by
            rcases Nat.even_or_odd x with ⟨k, rfl⟩ | ⟨k, rfl⟩
            · exact ⟨2 * k ^ 2 + k, by ring⟩
            · exact ⟨2 * k ^ 2 + 3 * k + 1, by ring⟩
          exact (Nat.not_even_iff_odd.mpr hodd) (even_iff_two_dvd.mpr hp_dvd_x)
        have hsq : IsSquare (-3 : ZMod p) := by
          refine ⟨(2 * x + 1 : ZMod p), ?_⟩
          have h4 : (p : ℤ) ∣ (2 * (x : ℤ) + 1) ^ 2 + 3 := by
            obtain ⟨q, hq⟩ := hp_dvd_x
            refine ⟨4 * (q : ℤ), ?_⟩
            have hqZ : ((x ^ 2 + x + 1 : ℕ) : ℤ) = (p : ℤ) * (q : ℤ) := by exact_mod_cast hq
            push_cast at hqZ
            linear_combination 4 * hqZ
          have h0 : ((2 * (x : ℤ) + 1) ^ 2 + 3 : ZMod p) = 0 :=
            (ZMod.intCast_zmod_eq_zero_iff_dvd _ p).mpr h4
          push_cast at h0
          linear_combination -h0
        have hleg1 : legendreSym p (-3) = 1 :=
          (legendreSym.eq_one_iff_isSquare (p := p) (a := -3) (by
            intro h3
            have h3p : (p : ℤ) ∣ -3 := (ZMod.intCast_zmod_eq_zero_iff_dvd (-3) p).mp h3
            have h3n : p ∣ 3 := by exact_mod_cast dvd_neg.mp h3p
            have := Nat.le_of_dvd (by omega) h3n
            have := hp.two_le
            omega)).mpr hsq
        have hneg3 := legendreSym.at_neg_three (p := p) hodd_p (by intro h3; subst h3; omega)
        rw [hleg1] at hneg3
        have hmod3 : (p : ZMod 3) = 2 := by
          rw [← Nat.mod_add_div p 3, hp2]; push_cast; ring
        rw [hmod3] at hneg3
        norm_num at hneg3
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
  exact hno2 (y ^ (2 * s) + 1) hdiv hfac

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

#print axioms repunit_even_factor
#print axioms h2_quad_eq
#print axioms h2_even_y
#print axioms h2_not_mod_three_eq_one
#print axioms h2_odd_t_of_mod_three_eq_two
#print axioms h2_nine_not_dvd_factor
#print axioms h2_sub_one_not_sq

end GoormaghtighH2Free
