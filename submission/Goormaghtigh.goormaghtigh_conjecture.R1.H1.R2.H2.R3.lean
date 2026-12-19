import OMAReductions.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Ring.GeomSum
import Mathlib.Algebra.Ring.Parity
import Mathlib.Data.Int.Basic
import Mathlib.Data.Int.Cast.Basic
import Mathlib.Data.Nat.Cast.Basic
import Mathlib.Data.Nat.GCD.Basic
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Tactic.ByContra
import Mathlib.Tactic.IntervalCases
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Push
import Mathlib.Tactic.Ring

-- Reduction Goormaghtigh.goormaghtigh_conjecture.R1.H1.R2.H2.R3
-- of step Goormaghtigh.goormaghtigh_conjecture.R1.H1.R2.H2
-- Credit: @JasonSandoz
-- Each H becomes its own step once this file is accepted. Proving all of them closes the problem.
--
-- The parent step is the general odd-exponent case 3 at most y, y < x,
-- 5 at most n odd, x^2 + x + 1 = repunit y n. In Jay notation this is
-- R_n(y) = R_3(x) with y the smaller base and n the longer length.
-- This reduction splits by the arithmetic of the small base y.
-- Leaf H1 is the Bugeaud-Shorey 2001 theorem (J. Reine Angew. Math.
-- 539, 55-74, Theorem 1) restricted to its infinite family H, stated
-- below with lambda^2 in {1, 2, 4} for lambda in {1, sqrt 2, 2}.
-- It is known mathematics, BHV-dependent, and is NOT proved here.
-- Leaf H2 is the composite-base residue: no solutions with y not a
-- prime power. Everything else is proved in this file: a solution
-- gives (y-1)(2x+1)^2 + (3y+1) = 4y^n; for y = p^e prime power the
-- equation normalizes by y mod 4 to D1 u^2 + D2 = c p^(e n) with
-- coprime D1, D2, p not dividing D1 D2, in family H with s = 1,
-- r = e, so H1 forces e n = e or e n = 3e (the corrected exception
-- tuple (lambda, D1, D2, p) = (2, 7, 25, 2), i.e. y = 8, is separated
-- explicitly and also gives only n = 1 or n = 3), contradicting
-- n at least 5. No leaf is closed unconditionally by this file.

namespace OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2_H2_R3

namespace BSLeaf

private def repunit (base digits : ℕ) : ℕ := ∑ i ∈ Finset.range digits, base ^ i

/-- Equation (E): a solution of `x^2 + x + 1 = repunit y n` satisfies
    `(y-1)(2x+1)^2 + (3y+1) = 4 y^n` over the integers. -/
theorem equation_E {x y n : ℕ} (hy : 1 ≤ y)
    (heq : x ^ 2 + x + 1 = repunit y n) :
    ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1)
      = 4 * (y : ℤ) ^ n := by
  have hgeom : ((y : ℤ) - 1) * (repunit y n : ℤ) = (y : ℤ) ^ n - 1 := by
    have h := geom_sum_mul (y : ℤ) n
    have hsum : (repunit y n : ℤ) = ∑ i ∈ Finset.range n, (y : ℤ) ^ i := by
      simp only [repunit]; push_cast; rfl
    rw [hsum]; linarith [h]
  have heqZ : ((x ^ 2 + x + 1 : ℕ) : ℤ) = (repunit y n : ℤ) := by
    exact_mod_cast heq
  push_cast at heqZ
  linear_combination 4 * hgeom + 4 * ((y : ℤ) - 1) * heqZ

/-- Coprimality from a small integer combination: if the gcd divides
    an odd number and divides 4, it is 1. -/
theorem coprime_of_odd_dvd_four {A B : ℕ} (hA : Odd A)
    (h4 : Nat.gcd A B ∣ 4) : Nat.Coprime A B := by
  have hdvd : Nat.gcd A B ∣ A := Nat.gcd_dvd_left A B
  have hle : Nat.gcd A B ≤ 4 := Nat.le_of_dvd (by norm_num) h4
  have hpos : 0 < Nat.gcd A B := by
    rcases Nat.eq_zero_or_pos (Nat.gcd A B) with h | h
    · rw [h] at hdvd
      simp at hdvd
      obtain ⟨k, hk⟩ := hA
      omega
    · exact h
  interval_cases h : Nat.gcd A B <;> simp_all [Nat.Coprime]
  all_goals omega

end BSLeaf

/-- Leaf H1: Bugeaud-Shorey 2001, Theorem 1, family H conclusion.
    For coprime positive D1, D2, prime p not dividing D1 or D2,
    c = lambda^2 in {1, 2, 4} (c = 4 when p = 2; D2 odd when
    c in {2, 4}), and family H parameters s, r at least 1 with
    D1 s^2 + D2 = c p^r and 3 D1 s^2 - D2 = -c, every positive
    solution of D1 u^2 + D2 = c p^Y has Y = r or Y = 3r, except
    the corrected exception tuple (c, D1, D2, p) = (4, 7, 25, 2);
    the Ramanujan-Nagell tuple (4, 1, 7, 2) is excluded by
    not (D1 = 1 and p = 2), sign branch -c, 1 <= r
    with Y = 3 or Y = 9. Literature-proved (Bugeaud-Shorey 2001,
    BHV-dependent; family conclusion as in Tijdeman survey);
    not proved in this file. -/
def H1 : Prop :=
  ∀ D1 D2 p c s r u Y : ℕ,
    0 < D1 → 0 < D2 → Nat.Prime p → Nat.Coprime D1 D2 →
    ¬ p ∣ D1 → ¬ p ∣ D2 → ¬ (D1 = 1 ∧ p = 2) →
    (c = 1 ∨ c = 2 ∨ c = 4) → (p = 2 → c = 4) →
    (c = 2 ∨ c = 4 → Odd D2) →
    1 ≤ s → 1 ≤ r →
    D1 * s ^ 2 + D2 = c * p ^ r →
    3 * (D1 * s ^ 2 : ℤ) - (D2 : ℤ) = -(c : ℤ) →
    0 < u → D1 * u ^ 2 + D2 = c * p ^ Y →
    Y = r ∨ Y = 3 * r ∨
      (c = 4 ∧ D1 = 7 ∧ D2 = 25 ∧ p = 2 ∧ (Y = 3 ∨ Y = 9))

/-- Leaf H2: composite-base residue. No solutions with the small
    base y not a prime power. Not proved in this file. -/
def H2 : Prop :=
  ∀ x y n : ℕ, 3 ≤ y → y < x → 5 ≤ n → Odd n →
    (∀ p e : ℕ, Nat.Prime p → 1 ≤ e → y ≠ p ^ e) →
    x ^ 2 + x + 1 ≠ Goormaghtigh.repunit y n

theorem main : H1 → H2 →
    OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2.H2 := by
  intro hBS hcomp x y n hy hyx hn hodd _hdvd heq
  exfalso
  -- Equation (E) over ℤ, with u = 2x+1.
  have heq' : x ^ 2 + x + 1 = BSLeaf.repunit y n := heq
  have hE := BSLeaf.equation_E (by omega) heq'
  by_cases hpp : ∃ p e : ℕ, Nat.Prime p ∧ 1 ≤ e ∧ y = p ^ e
  · obtain ⟨p, e, hp, he, rfl⟩ := hpp
    have hpy : p ∣ p ^ e := dvd_pow_self p (by omega : e ≠ 0)
    have hp1 : ¬ p ∣ 1 := Nat.Prime.not_dvd_one hp
    -- Exponent arithmetic: e * n = e or 3e contradicts n ≥ 5.
    have hexp : ∀ Y : ℕ, Y = e ∨ Y = 3 * e ∨
        (Y = 3 ∨ Y = 9) ∧ p ^ e = 8 → Y ≠ e * n := by
      intro Y hY hYn
      rcases hY with h | h | ⟨h, hy8⟩
      · rw [← hYn] at h
        have : e * n = e * 1 := by rw [h]; ring
        have := Nat.mul_right_cancel (by omega : 0 < e) this
        omega
      · rw [← hYn] at h
        have h3 : e * n = e * 3 := by rw [h]; ring
        have := Nat.mul_right_cancel (by omega : 0 < e) h3
        omega
      · -- Exception y = 8: e = 1 gives y = p = 2, else e * n ≥ 10 > 9.
        by_cases he1 : e = 1
        · subst he1
          simp at hy8
          omega
        · have hge : 2 * 5 ≤ e * n := Nat.mul_le_mul (by omega) hn
          omega
    -- Normalize by y mod 4. In each case apply H1 and use hexp.
    have hmod : p ^ e % 4 = 0 ∨ p ^ e % 4 = 1 ∨ p ^ e % 4 = 2
        ∨ p ^ e % 4 = 3 := by omega
    rcases hmod with hm | hm | hm | hm
    · -- y even, so p = 2; D1 = y-1, D2 = 3y+1, c = 4.
      have hp2 : p = 2 := by
        by_contra hne
        have hodd_p : Odd p := hp.odd_of_ne_two hne
        have : Odd (p ^ e) := hodd_p.pow
        obtain ⟨k, hk⟩ := this
        omega
      subst hp2
      have hy_even : Even (2 ^ e) := by
        obtain ⟨k, hk⟩ : ∃ k, 2 ^ e = 2 * k := ⟨2 ^ (e - 1), by
          rw [← pow_succ', Nat.sub_add_cancel he]⟩
        exact ⟨k, hk.symm⟩
      obtain ⟨t, ht⟩ := hy_even
      have hD1odd : Odd (2 ^ e - 1) := by
        rw [ht]; exact ⟨t - 1, by omega⟩
      have hcop : Nat.Coprime (2 ^ e - 1) (3 * 2 ^ e + 1) := by
        apply BSLeaf.coprime_of_odd_dvd_four hD1odd
        have h1 : Nat.gcd (2 ^ e - 1) (3 * 2 ^ e + 1) ∣ 2 ^ e - 1 :=
          Nat.gcd_dvd_left _ _
        have h2 : Nat.gcd (2 ^ e - 1) (3 * 2 ^ e + 1) ∣ 3 * 2 ^ e + 1 :=
          Nat.gcd_dvd_right _ _
        have h3 : (Nat.gcd (2 ^ e - 1) (3 * 2 ^ e + 1) : ℤ) ∣ 4 := by
          obtain ⟨a, ha⟩ := h1
          obtain ⟨b, hb⟩ := h2
          use (b : ℤ) - 3 * a
          have haZ : ((2 ^ e - 1 : ℕ) : ℤ) = (Nat.gcd (2 ^ e - 1)
              (3 * 2 ^ e + 1) : ℤ) * a := by exact_mod_cast ha
          have hbZ : ((3 * 2 ^ e + 1 : ℕ) : ℤ) = (Nat.gcd (2 ^ e - 1)
              (3 * 2 ^ e + 1) : ℤ) * b := by exact_mod_cast hb
          have hge : 1 ≤ 2 ^ e := Nat.one_le_pow e 2 (by norm_num)
          push_cast [Nat.cast_sub hge] at haZ hbZ
          linarith
        exact Int.natCast_dvd_natCast.mp (by exact_mod_cast h3)
      have hnd1 : ¬ 2 ∣ 2 ^ e - 1 := by
        intro h
        obtain ⟨k, hk⟩ := h
        obtain ⟨j, hj⟩ := hD1odd
        omega
      have hnd2 : ¬ 2 ∣ 3 * 2 ^ e + 1 := by
        intro h
        obtain ⟨k, hk⟩ := h
        omega
      have hsol : (2 ^ e - 1) * (2 * x + 1) ^ 2 + (3 * 2 ^ e + 1)
          = 4 * 2 ^ (e * n) := by
        have hge : 1 ≤ 2 ^ e := Nat.one_le_pow e 2 (by norm_num)
        have hZ : (((2 ^ e - 1) * (2 * x + 1) ^ 2 + (3 * 2 ^ e + 1) : ℕ) : ℤ)
            = ((4 * 2 ^ (e * n) : ℕ) : ℤ) := by
          push_cast [Nat.cast_sub hge]
          rw [pow_mul] at *
          push_cast
          linarith [hE]
        exact_mod_cast hZ
      have hH : (2 ^ e - 1) * 1 ^ 2 + (3 * 2 ^ e + 1) = 4 * 2 ^ e := by
        have hge : 1 ≤ 2 ^ e := Nat.one_le_pow e 2 (by norm_num)
        omega
      have hsign : 3 * ((2 ^ e - 1) * 1 ^ 2 : ℤ) - ((3 * 2 ^ e + 1 : ℕ) : ℤ)
          = -(4 : ℤ) := by
        have hge : 1 ≤ 2 ^ e := Nat.one_le_pow e 2 (by norm_num)
        push_cast [Nat.cast_sub hge]
        ring
      have hres := hBS (2 ^ e - 1) (3 * 2 ^ e + 1) 2 4 1 e (2 * x + 1) (e * n)
        (by have hge : 2 ≤ 2 ^ e := by
              calc 2 = 2 ^ 1 := by norm_num
              _ ≤ 2 ^ e := Nat.pow_le_pow_right (by norm_num) he
            omega)
        (by positivity) hp hcop hnd1 hnd2
        (by rintro ⟨h1, -⟩; omega)
        (Or.inr (Or.inr rfl)) (fun _ => rfl)
        (fun _ => ⟨3 * 2 ^ (e - 1), by
          rw [← pow_succ', Nat.sub_add_cancel he]; ring⟩)
        le_rfl he hH hsign (by omega) hsol
      apply hexp (e * n) _ rfl
      rcases hres with h | h | ⟨-, hD1, -, -, hY⟩
      · exact Or.inl h
      · exact Or.inr (Or.inl h)
      · refine Or.inr (Or.inr ⟨hY, ?_⟩)
        omega
    · -- y ≡ 1 mod 4, p odd; y = 4t+1, D1 = t, D2 = 3t+1, c = 1.
      obtain ⟨t, ht⟩ : ∃ t, p ^ e = 4 * t + 1 := ⟨p ^ e / 4, by omega⟩
      have htpos : 0 < t := by omega
      have hpodd : p ≠ 2 := by
        intro h2; subst h2
        have : Even (2 ^ e) := ⟨2 ^ (e - 1), by
          rw [← pow_succ', Nat.sub_add_cancel he]⟩
        obtain ⟨k, hk⟩ := this
        omega
      have hcop : Nat.Coprime t (3 * t + 1) := by
        have h1 : Nat.gcd t (3 * t + 1) ∣ t := Nat.gcd_dvd_left _ _
        have h2 : Nat.gcd t (3 * t + 1) ∣ 3 * t + 1 := Nat.gcd_dvd_right _ _
        obtain ⟨a, ha⟩ := h1
        obtain ⟨b, hb⟩ := h2
        have : Nat.gcd t (3 * t + 1) ∣ 1 := by
          use b - 3 * a
          omega
        exact Nat.Coprime.eq_one_of_dvd this
      have hnd1 : ¬ p ∣ t := by
        intro h
        apply hp1
        obtain ⟨a, ha⟩ := h
        obtain ⟨b, hb⟩ := hpy
        use b - 4 * a
        omega
      have hnd2 : ¬ p ∣ 3 * t + 1 := by
        intro h
        apply hp1
        obtain ⟨a, ha⟩ := h
        obtain ⟨b, hb⟩ := hpy
        use 4 * a - 3 * b
        omega
      have hsol : t * (2 * x + 1) ^ 2 + (3 * t + 1) = 1 * p ^ (e * n) := by
        have hZ : ((t * (2 * x + 1) ^ 2 + (3 * t + 1) : ℕ) : ℤ)
            = ((1 * p ^ (e * n) : ℕ) : ℤ) := by
          push_cast
          rw [pow_mul]
          have hE' := hE
          rw [ht] at hE'
          push_cast at hE'
          nlinarith [hE']
        exact_mod_cast hZ
      have hH : t * 1 ^ 2 + (3 * t + 1) = 1 * p ^ e := by omega
      have hsign : 3 * (t * 1 ^ 2 : ℤ) - ((3 * t + 1 : ℕ) : ℤ) = -(1 : ℤ) := by
        push_cast; ring
      have hres := hBS t (3 * t + 1) p 1 1 e (2 * x + 1) (e * n)
        htpos (by omega) hp hcop hnd1 hnd2
        (by rintro ⟨-, h2⟩; exact hpodd h2)
        (Or.inl rfl) (fun h2 => absurd h2 hpodd)
        (fun h => by rcases h with h | h <;> omega)
        le_rfl he hH hsign (by omega) hsol
      apply hexp (e * n) _ rfl
      rcases hres with h | h | ⟨hc, -, -, -, -⟩
      · exact Or.inl h
      · exact Or.inr (Or.inl h)
      · omega
    · -- y even again (mod 4 = 2): same normalization as mod 4 = 0.
      have hp2 : p = 2 := by
        by_contra hne
        have hodd_p : Odd p := hp.odd_of_ne_two hne
        have : Odd (p ^ e) := hodd_p.pow
        obtain ⟨k, hk⟩ := this
        omega
      subst hp2
      have hD1odd : Odd (2 ^ e - 1) := by
        have hge : 2 ≤ 2 ^ e := by
          calc 2 = 2 ^ 1 := by norm_num
          _ ≤ 2 ^ e := Nat.pow_le_pow_right (by norm_num) he
        exact ⟨2 ^ (e - 1) - 1, by
          rw [← pow_succ', Nat.sub_add_cancel he]; omega⟩
      have hcop : Nat.Coprime (2 ^ e - 1) (3 * 2 ^ e + 1) := by
        apply BSLeaf.coprime_of_odd_dvd_four hD1odd
        have h1 : Nat.gcd (2 ^ e - 1) (3 * 2 ^ e + 1) ∣ 2 ^ e - 1 :=
          Nat.gcd_dvd_left _ _
        have h2 : Nat.gcd (2 ^ e - 1) (3 * 2 ^ e + 1) ∣ 3 * 2 ^ e + 1 :=
          Nat.gcd_dvd_right _ _
        obtain ⟨a, ha⟩ := h1
        obtain ⟨b, hb⟩ := h2
        have hge : 1 ≤ 2 ^ e := Nat.one_le_pow e 2 (by norm_num)
        use b - 3 * a
        omega
      have hnd1 : ¬ 2 ∣ 2 ^ e - 1 := by
        intro h
        obtain ⟨k, hk⟩ := h
        obtain ⟨j, hj⟩ := hD1odd
        omega
      have hnd2 : ¬ 2 ∣ 3 * 2 ^ e + 1 := by
        intro h
        obtain ⟨k, hk⟩ := h
        have hge : 2 ≤ 2 ^ e := by
          calc 2 = 2 ^ 1 := by norm_num
          _ ≤ 2 ^ e := Nat.pow_le_pow_right (by norm_num) he
        omega
      have hsol : (2 ^ e - 1) * (2 * x + 1) ^ 2 + (3 * 2 ^ e + 1)
          = 4 * 2 ^ (e * n) := by
        have hge : 1 ≤ 2 ^ e := Nat.one_le_pow e 2 (by norm_num)
        have hZ : (((2 ^ e - 1) * (2 * x + 1) ^ 2 + (3 * 2 ^ e + 1) : ℕ) : ℤ)
            = ((4 * 2 ^ (e * n) : ℕ) : ℤ) := by
          push_cast [Nat.cast_sub hge]
          rw [pow_mul]
          push_cast
          linarith [hE]
        exact_mod_cast hZ
      have hH : (2 ^ e - 1) * 1 ^ 2 + (3 * 2 ^ e + 1) = 4 * 2 ^ e := by
        have hge : 1 ≤ 2 ^ e := Nat.one_le_pow e 2 (by norm_num)
        omega
      have hsign : 3 * ((2 ^ e - 1) * 1 ^ 2 : ℤ) - ((3 * 2 ^ e + 1 : ℕ) : ℤ)
          = -(4 : ℤ) := by
        have hge : 1 ≤ 2 ^ e := Nat.one_le_pow e 2 (by norm_num)
        push_cast [Nat.cast_sub hge]
        ring
      have hres := hBS (2 ^ e - 1) (3 * 2 ^ e + 1) 2 4 1 e (2 * x + 1) (e * n)
        (by have hge : 2 ≤ 2 ^ e := by
              calc 2 = 2 ^ 1 := by norm_num
              _ ≤ 2 ^ e := Nat.pow_le_pow_right (by norm_num) he
            omega)
        (by positivity) hp hcop hnd1 hnd2
        (by rintro ⟨h1, -⟩; omega)
        (Or.inr (Or.inr rfl)) (fun _ => rfl)
        (fun _ => ⟨3 * 2 ^ (e - 1), by
          rw [← pow_succ', Nat.sub_add_cancel he]; ring⟩)
        le_rfl he hH hsign (by omega) hsol
      apply hexp (e * n) _ rfl
      rcases hres with h | h | ⟨-, hD1, -, -, hY⟩
      · exact Or.inl h
      · exact Or.inr (Or.inl h)
      · refine Or.inr (Or.inr ⟨hY, ?_⟩)
        omega
    · -- y ≡ 3 mod 4, p odd; y = 4t+3, D1 = 2t+1, D2 = 6t+5, c = 2.
      obtain ⟨t, ht⟩ : ∃ t, p ^ e = 4 * t + 3 := ⟨p ^ e / 4, by omega⟩
      have hpodd : p ≠ 2 := by
        intro h2; subst h2
        have : Even (2 ^ e) := ⟨2 ^ (e - 1), by
          rw [← pow_succ', Nat.sub_add_cancel he]⟩
        obtain ⟨k, hk⟩ := this
        omega
      have hcop : Nat.Coprime (2 * t + 1) (6 * t + 5) := by
        apply BSLeaf.coprime_of_odd_dvd_four ⟨t, by ring⟩
        have h1 : Nat.gcd (2 * t + 1) (6 * t + 5) ∣ 2 * t + 1 :=
          Nat.gcd_dvd_left _ _
        have h2 : Nat.gcd (2 * t + 1) (6 * t + 5) ∣ 6 * t + 5 :=
          Nat.gcd_dvd_right _ _
        obtain ⟨a, ha⟩ := h1
        obtain ⟨b, hb⟩ := h2
        use b - 3 * a
        omega
      have hnd1 : ¬ p ∣ 2 * t + 1 := by
        intro h
        apply hp1
        obtain ⟨a, ha⟩ := h
        obtain ⟨b, hb⟩ := hpy
        use b - 2 * a
        omega
      have hnd2 : ¬ p ∣ 6 * t + 5 := by
        intro h
        apply hp1
        obtain ⟨a, ha⟩ := h
        obtain ⟨b, hb⟩ := hpy
        use 2 * a - 3 * b
        omega
      have hsol : (2 * t + 1) * (2 * x + 1) ^ 2 + (6 * t + 5)
          = 2 * p ^ (e * n) := by
        have hZ : (((2 * t + 1) * (2 * x + 1) ^ 2 + (6 * t + 5) : ℕ) : ℤ)
            = ((2 * p ^ (e * n) : ℕ) : ℤ) := by
          push_cast
          rw [pow_mul]
          have hE' := hE
          rw [ht] at hE'
          push_cast at hE'
          nlinarith [hE']
        exact_mod_cast hZ
      have hH : (2 * t + 1) * 1 ^ 2 + (6 * t + 5) = 2 * p ^ e := by omega
      have hsign : 3 * ((2 * t + 1) * 1 ^ 2 : ℤ) - ((6 * t + 5 : ℕ) : ℤ)
          = -(2 : ℤ) := by
        push_cast; ring
      have hres := hBS (2 * t + 1) (6 * t + 5) p 2 1 e (2 * x + 1) (e * n)
        (by omega) (by omega) hp hcop hnd1 hnd2
        (by rintro ⟨-, h2⟩; exact hpodd h2)
        (Or.inr (Or.inl rfl)) (fun h2 => absurd h2 hpodd)
        (fun _ => ⟨3 * t + 2, by ring⟩)
        le_rfl he hH hsign (by omega) hsol
      apply hexp (e * n) _ rfl
      rcases hres with h | h | ⟨hc, -, -, -, -⟩
      · exact Or.inl h
      · exact Or.inr (Or.inl h)
      · omega
  · push_neg at hpp
    exact hcomp x y n hy hyx hn hodd hpp heq

end OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2_H2_R3
