import Mathlib.Data.Nat.GCD.Basic
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Algebra.Order.Monoid.Unbundled.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Zify
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Linarith

/-!
# Unconditional Closure of `R1.H2.R2.H1` (`n = 4` / `t = 2`)

Proves that `x ^ 2 + x = y ^ 3 + y ^ 2 + y` has no solutions in `ℕ` with `1 ≤ y < x`,
via the coprime-cube factorization `(x - y) * (x + y + 1) = y ^ 3`.
Zero `sorry`, zero `nlinarith`, standard axioms only.
-/

namespace GoormaghtighH2R2H1

private theorem coprime_of_mul_left_right {k a b : ℕ} (h : Nat.Coprime (k * a) b) :
    Nat.Coprime a b := by
  rw [Nat.coprime_iff_gcd_eq_one] at h ⊢
  apply Nat.eq_one_of_dvd_one
  rw [← h]
  exact Nat.dvd_gcd (dvd_mul_of_dvd_right (Nat.gcd_dvd_left a b) k) (Nat.gcd_dvd_right a b)

private theorem coprime_mul_eq_cube :
    ∀ n a b : ℕ, Nat.Coprime a b → a * b = n ^ 3 →
      ∃ u v : ℕ, a = u ^ 3 ∧ b = v ^ 3 := by
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro a b hcop hmul
    rcases n with _ | _ | n'
    · simp only [zero_pow (by omega : 3 ≠ 0)] at hmul
      rcases Nat.mul_eq_zero.mp hmul with rfl | rfl
      · refine ⟨0, 1, by norm_num, ?_⟩
        have hb : b = 1 := by simpa using hcop.gcd_eq_one
        omega
      · refine ⟨1, 0, ?_, by norm_num⟩
        have ha : a = 1 := by simpa using hcop.gcd_eq_one
        omega
    · norm_num at hmul
      have ha1 : a = 1 := hmul.1
      have hb1 : b = 1 := hmul.2
      subst ha1; subst hb1
      exact ⟨1, 1, by norm_num, by norm_num⟩
    · set m := n' + 2
      set p := Nat.minFac m
      have hp : Nat.Prime p := Nat.minFac_prime (by omega)
      obtain ⟨m', hm'⟩ := Nat.minFac_dvd m
      have hm'_pos : 1 ≤ m' := by
        rcases Nat.eq_zero_or_pos m' with rfl | hpos
        · rw [Nat.mul_zero] at hm'; omega
        · exact hpos
      have hm'_lt : m' < m := by
        rw [hm']
        calc m' = 1 * m' := (Nat.one_mul m').symm
          _ < p * m' := Nat.mul_lt_mul_of_pos_right hp.one_lt (by omega)
      have hp3_dvd : p ^ 3 ∣ a * b := by
        refine ⟨m' ^ 3, ?_⟩
        rw [hmul, hm', mul_pow]
      have hp_dvd_ab : p ∣ a * b := dvd_trans (dvd_pow_self p (by omega)) hp3_dvd
      rcases hp.dvd_mul.mp hp_dvd_ab with hpa | hpb
      · have hnb : ¬ (p ∣ b) := by
          intro hpb
          have h1 : p ∣ 1 := by
            rw [← hcop.gcd_eq_one]
            exact Nat.dvd_gcd hpa hpb
          have := Nat.le_of_dvd (by omega) h1
          have := hp.two_le
          omega
        have hcop_p3b : Nat.Coprime (p ^ 3) b := (hp.coprime_iff_not_dvd.mpr hnb).pow_left 3
        obtain ⟨a', ha'⟩ := hcop_p3b.dvd_of_dvd_mul_right hp3_dvd
        have hmul' : a' * b = m' ^ 3 := by
          apply Nat.eq_of_mul_eq_mul_left (pow_pos hp.pos 3)
          calc p ^ 3 * (a' * b) = (p ^ 3 * a') * b := by ring
            _ = a * b := by rw [← ha']
            _ = m ^ 3 := hmul
            _ = (p * m') ^ 3 := by rw [hm']
            _ = p ^ 3 * m' ^ 3 := mul_pow p m' 3
        have hcop' : Nat.Coprime a' b := coprime_of_mul_left_right (ha' ▸ hcop)
        obtain ⟨u', v', hu', hv'⟩ := ih m' hm'_lt a' b hcop' hmul'
        refine ⟨p * u', v', ?_, hv'⟩
        rw [ha', hu', mul_pow]
      · have hna : ¬ (p ∣ a) := by
          intro hpa
          have h1 : p ∣ 1 := by
            rw [← hcop.gcd_eq_one]
            exact Nat.dvd_gcd hpa hpb
          have := Nat.le_of_dvd (by omega) h1
          have := hp.two_le
          omega
        have hcop_p3a : Nat.Coprime (p ^ 3) a := (hp.coprime_iff_not_dvd.mpr hna).pow_left 3
        obtain ⟨b', hb'⟩ := hcop_p3a.dvd_of_dvd_mul_left hp3_dvd
        have hmul' : a * b' = m' ^ 3 := by
          apply Nat.eq_of_mul_eq_mul_left (pow_pos hp.pos 3)
          calc p ^ 3 * (a * b') = a * (p ^ 3 * b') := by ring
            _ = a * b := by rw [← hb']
            _ = m ^ 3 := hmul
            _ = (p * m') ^ 3 := by rw [hm']
            _ = p ^ 3 * m' ^ 3 := mul_pow p m' 3
        have hcop' : Nat.Coprime a b' := (coprime_of_mul_left_right (hb' ▸ hcop.symm)).symm
        obtain ⟨u', v', hu', hv'⟩ := ih m' hm'_lt a b' hcop' hmul'
        refine ⟨u', p * v', hu', ?_⟩
        rw [hb', hv', mul_pow]

private theorem eq_of_cube_eq {a b : ℕ} (h : a ^ 3 = b ^ 3) : a = b := by
  rcases lt_trichotomy a b with hlt | rfl | hgt
  · exfalso
    have := Nat.pow_lt_pow_left hlt (by omega : 3 ≠ 0)
    omega
  · rfl
  · exfalso
    have := Nat.pow_lt_pow_left hgt (by omega : 3 ≠ 0)
    omega

/-- Core impossibility: `x^2 + x = y^3 + y^2 + y` has no solutions in `ℕ` with `1 ≤ y < x`. -/
theorem no_sol_t2 {x y : ℕ} (hy : 1 ≤ y) (hxy : y < x)
    (heq : x ^ 2 + x = y ^ 3 + y ^ 2 + y) : False := by
  have hfac : (x - y) * (x + y + 1) = y ^ 3 := by
    zify [show y ≤ x by omega] at heq ⊢
    linear_combination heq
  have hcop : Nat.Coprime (x - y) (x + y + 1) := by
    rw [Nat.coprime_iff_gcd_eq_one]
    set g := Nat.gcd (x - y) (x + y + 1)
    have hg1 : g ∣ x - y := Nat.gcd_dvd_left _ _
    have hg2 : g ∣ x + y + 1 := Nat.gcd_dvd_right _ _
    have hg_diff : g ∣ 2 * y + 1 := by
      have hsub : (x + y + 1) - (x - y) = 2 * y + 1 := by omega
      rw [← hsub]
      exact Nat.dvd_sub hg2 hg1
    have hg_y3 : g ∣ y ^ 3 := by
      rw [← hfac]
      exact dvd_mul_of_dvd_left hg1 _
    have hcop_y : Nat.Coprime (2 * y + 1) y := by
      rw [Nat.coprime_iff_gcd_eq_one]
      have hd1 : Nat.gcd (2 * y + 1) y ∣ 2 * y + 1 := Nat.gcd_dvd_left _ _
      have hd2 : Nat.gcd (2 * y + 1) y ∣ 2 * y := dvd_mul_of_dvd_right (Nat.gcd_dvd_right _ _) 2
      have h1 : Nat.gcd (2 * y + 1) y ∣ 1 := by
        have hsub : (2 * y + 1) - 2 * y = 1 := by omega
        have h := Nat.dvd_sub hd1 hd2
        rwa [hsub] at h
      exact Nat.eq_one_of_dvd_one h1
    have hcop_y3 : Nat.Coprime (2 * y + 1) (y ^ 3) := hcop_y.pow_right 3
    have hg_one : g ∣ 1 := by
      rw [← hcop_y3.gcd_eq_one]
      exact Nat.dvd_gcd hg_diff hg_y3
    exact Nat.eq_one_of_dvd_one hg_one
  obtain ⟨u, v, hu_eq, hv_eq⟩ := coprime_mul_eq_cube y (x - y) (x + y + 1) hcop hfac
  have huv_eq : u * v = y := by
    apply eq_of_cube_eq
    rw [mul_pow, ← hu_eq, ← hv_eq, hfac]
  have hu_pos : 1 ≤ u := by
    rcases Nat.eq_zero_or_pos u with rfl | hpos
    · rw [Nat.zero_mul] at huv_eq; omega
    · exact hpos
  have huv_lt : u < v := by
    by_contra hge
    have hv_le : v ≤ u := by omega
    have hpow : v ^ 3 ≤ u ^ 3 := Nat.pow_le_pow_left hv_le 3
    omega
  have hdiff_eq : v ^ 3 = u ^ 3 + 2 * (u * v) + 1 := by
    rw [huv_eq, ← hu_eq, ← hv_eq]; omega
  set u' := u - 1
  set d' := v - u - 1
  have hu_s : u = u' + 1 := by omega
  have hv_s : v = u' + d' + 2 := by omega
  rw [hu_s, hv_s] at hdiff_eq
  have hexpand : (u' + d' + 2) ^ 3
      = (u' + 1) ^ 3 + 2 * ((u' + 1) * (u' + d' + 2)) + 1
        + (d' ^ 3 + 3 * d' ^ 2 * u' + 6 * d' ^ 2 + 3 * d' * u' ^ 2
          + 10 * d' * u' + 10 * d' + u' ^ 2 + 3 * u' + 2) := by ring
  omega

/-- Target theorem `R1.H2.R2.H1`. -/
theorem H1 :
    ∀ x y : ℕ, 4 ≤ y → Even y → y < x → x ^ 2 + x = y ^ 3 + y ^ 2 + y →
      x ^ 2 + x + 1 = 31 ∨ x ^ 2 + x + 1 = 8191 := by
  intro x y hy _ hxy heq
  exact False.elim (no_sol_t2 (by omega) hxy heq)

#print axioms H1

end GoormaghtighH2R2H1
