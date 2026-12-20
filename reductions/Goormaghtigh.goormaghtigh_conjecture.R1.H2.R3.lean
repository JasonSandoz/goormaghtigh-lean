import OMAReductions.R_Goormaghtigh_goormaghtigh_conjecture_R1
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.NormNum.Prime
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.IntervalCases
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.GCD.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.NumberTheory.LegendreSymbol.JacobiSymbol
import Mathlib.Data.Nat.ModEq
import Mathlib.Data.Int.GCD

-- Proposed reduction file, UNCHECKED pending serialized main-agent
-- check with parent module stubbed (see STATUS.md). Not submitted;
-- R3 is the last reduction slot, Jason approval required.
-- Proposed reduction Goormaghtigh.goormaghtigh_conjecture.R1.H2.R3
-- of step Goormaghtigh.goormaghtigh_conjecture.R1.H2.
-- Credit: Gemini (Google) Neon High, theorem guidance. Spectral-tail
-- material additionally credits OpenAI (openai/math d8a83e95f278)
-- and Tariolle (arXiv:2612.26449).
--
-- Desk letters: x^2 + x + 1 = repunit y (2 * t), y the small base.
-- Every leaf concludes the multiplied equation is false:
--   (y - 1) * (x ^ 2 + x + 1) ≠ y ^ (2 * t) - 1
-- which is the heq field of the Sol slice in h2_spectral_adapter.lean.
--
-- Leaves, in dispatch order inside main:
--   H4 first: t ≤ 5, or y ≤ 2000, or y % 4 = 2 (the small-base,
--     frontier, and y ≡ 2 mod 4 closures). The guard 2 ≤ t is
--     essential: at t = 1 the multiplied equation has the solution
--     x = 2, y = 6, since (6 - 1) * 7 = 35 = 6 ^ 2 - 1.
--   Otherwise t ≥ 6 and y > 2000. Parity forces y even, so
--     y % 4 = 0 and 4 ∣ y. Also y % 3 ≠ 1, so y % 12 ∈ {0, 8}
--     (y % 12 = 4 would give y % 3 = 1).
--   H1: the spectral tail slice, t ≥ 23, 4 ∣ y, y > 2000,
--     y % 12 ∈ {0, 8}. This is exactly the adapter Sol slice
--     with t ≥ 23, so the unconditional t ≤ 22 tail discharges it.
--   H2: Branch A, y % 12 = 0, 6 ≤ t ≤ 22, y > 2000.
--   H3: Branch B, y % 12 = 8, 6 ≤ t ≤ 22, y > 2000, normalized
--     in main to y % 36 = 20 and t ∈ {7, 13, 19}: y % 3 = 2 forces
--     y % 9 = 2 and t % 6 = 1, and y % 12 = 8 with y % 9 = 2 gives
--     y % 36 = 20, while 6 ≤ t ≤ 22 with t % 6 = 1 gives the
--     three values of t.
-- The dispatch is exhaustive by the case analysis in main; no case
-- is left to a leaf outside its stated slice.
--
-- Adapted lemmas are copied from lab/tree/R1.H2.R1.lean (repunit
-- algebra, parity, prime divisors of x ^ 2 + x + 1) and the main
-- dispatch pattern of lab/tree/R1.H2.R1.lean and
-- lab/tree/R1.H2.R2.lean. Exact source lines are listed in the
-- drafting report, not repeated here.

namespace OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H2_R3

/-- H1, spectral tail: no solution on the adapter Sol slice with
`t ≥ 23`, stated as the multiplied equation being false. -/
def H1 : Prop := ∀ x y t : ℕ, 2 ≤ x → 2000 < y → 4 ∣ y →
  (y % 12 = 0 ∨ y % 12 = 8) → 23 ≤ t →
  (y - 1) * (x ^ 2 + x + 1) ≠ y ^ (2 * t) - 1

/-- H2, Branch A: no solution with `y % 12 = 0`, `6 ≤ t ≤ 22`,
`y > 2000`, stated as the multiplied equation being false. -/
def H2 : Prop := ∀ x y t : ℕ, 2 ≤ x → 2000 < y → y % 12 = 0 →
  6 ≤ t → t ≤ 22 →
  (y - 1) * (x ^ 2 + x + 1) ≠ y ^ (2 * t) - 1

/-- H3, Branch B: no solution with `y % 36 = 20`,
`t ∈ {7, 13, 19}`, `y > 2000`, stated as the multiplied equation
being false. -/
def H3 : Prop := ∀ x y t : ℕ, 2 ≤ x → 2000 < y → y % 36 = 20 →
  (t = 7 ∨ t = 13 ∨ t = 19) →
  (y - 1) * (x ^ 2 + x + 1) ≠ y ^ (2 * t) - 1

/-- H4, small and killed slices: no solution with `2 ≤ t` and
`y % 4 = 2`, or `y ≤ 2000`, or `t ≤ 5`, stated as the multiplied
equation being false. -/
def H4 : Prop := ∀ x y t : ℕ, 2 ≤ x → 2 ≤ y → 2 ≤ t →
  (y % 4 = 2 ∨ y ≤ 2000 ∨ t ≤ 5) →
  (y - 1) * (x ^ 2 + x + 1) ≠ y ^ (2 * t) - 1

open Goormaghtigh

private lemma repunit_succ (b n : ℕ) : repunit b (n + 1) = repunit b n + b ^ n := by
  unfold repunit
  rw [Finset.sum_range_succ]

private lemma repunit_add (b m n : ℕ) :
    repunit b (m + n) = repunit b m + b ^ m * repunit b n := by
  unfold repunit
  rw [Finset.sum_range_add, Finset.mul_sum]
  congr 1
  apply Finset.sum_congr rfl
  intro i _
  rw [pow_add]

private lemma repunit_three (x : ℕ) : repunit x 3 = x ^ 2 + x + 1 := by
  unfold repunit
  simp [Finset.sum_range_succ]
  ring

private lemma repunit_two_mul (y t : ℕ) :
    repunit y (t + t) = (y + 1) * repunit (y ^ 2) t := by
  induction t with
  | zero => simp [repunit]
  | succ t ih =>
    rw [show t + 1 + (t + 1) = (t + t) + 1 + 1 by ring, repunit_succ,
      repunit_succ, ih, repunit_succ]
    ring

private lemma repunit_double (y t : ℕ) :
    repunit y (t + t) = repunit y t * (y ^ t + 1) := by
  rw [repunit_add]
  ring

private lemma repunit_mod_of_one (b n m : ℕ) (hb : b % m = 1 % m) :
    repunit b n % m = n % m := by
  induction n with
  | zero => simp [repunit]
  | succ n ih =>
    rw [repunit_succ, Nat.add_mod, ih, Nat.pow_mod, hb, ← Nat.pow_mod,
      one_pow, ← Nat.add_mod]

private lemma geom_identity (c n : ℕ) :
    c * repunit (c + 1) n + 1 = (c + 1) ^ n := by
  induction n with
  | zero => simp [repunit]
  | succ n ih =>
    rw [repunit_succ, pow_succ, ← ih]
    ring

private lemma not_nine_dvd (x : ℕ) : ¬ 9 ∣ x ^ 2 + x + 1 := by
  rw [← ZMod.natCast_eq_zero_iff]
  push_cast
  generalize (x : ZMod 9) = r
  revert r
  decide

private lemma odd_x2x1 (x : ℕ) : (x ^ 2 + x + 1) % 2 = 1 := by
  rw [← ZMod.val_natCast]
  push_cast
  generalize (x : ZMod 2) = r
  revert r
  decide

private lemma prime_dvd_x2x1 (x p : ℕ) (hp : p.Prime)
    (h : p ∣ x ^ 2 + x + 1) : p = 3 ∨ p % 3 = 1 := by
  have := Fact.mk hp
  by_contra hcon
  rw [not_or] at hcon
  obtain ⟨h3, h1⟩ := hcon
  have h2 : p % 3 = 2 := by
    have hlt := Nat.mod_lt p (show 3 > 0 by norm_num)
    interval_cases hr : p % 3
    · exfalso
      have h3p : 3 ∣ p := Nat.dvd_of_mod_eq_zero hr
      exact h3 ((Nat.prime_dvd_prime_iff_eq (by norm_num) hp).mp h3p).symm
    · exact absurd rfl h1
    · rfl
  have hx : (x : ZMod p) ^ 2 + x + 1 = 0 := by
    have := (ZMod.natCast_eq_zero_iff (x ^ 2 + x + 1) p).mpr h
    push_cast at this
    exact this
  have hx3 : (x : ZMod p) ^ 3 = 1 := by
    have e : (x : ZMod p) ^ 3 - 1 =
        ((x : ZMod p) - 1) * ((x : ZMod p) ^ 2 + x + 1) := by ring
    rw [hx, mul_zero] at e
    exact sub_eq_zero.mp e
  have hx0 : (x : ZMod p) ≠ 0 := by
    intro h0
    rw [h0] at hx
    simp at hx
  have hferm := ZMod.pow_card_sub_one_eq_one hx0
  obtain ⟨k, hk⟩ : ∃ k, p - 1 = 3 * k + 1 := ⟨p / 3, by omega⟩
  rw [hk, pow_succ, pow_mul, hx3, one_pow, one_mul] at hferm
  rw [hferm] at hx
  have h3z : ((3 : ℕ) : ZMod p) = 0 := by
    rw [← hx]
    norm_num
  rw [ZMod.natCast_eq_zero_iff] at h3z
  exact h3 ((Nat.prime_dvd_prime_iff_eq hp (by norm_num)).mp h3z)

private lemma dvd_x2x1_mod_three (x d : ℕ) (hd : d ∣ x ^ 2 + x + 1)
    (h3 : ¬ 3 ∣ d) : d % 3 = 1 := by
  induction d using Nat.recOnMul with
  | zero =>
    exfalso
    rw [zero_dvd_iff] at hd
    omega
  | one => rfl
  | prime p hp =>
    rcases prime_dvd_x2x1 x p hp hd with h | h
    · subst h
      exact absurd (dvd_refl 3) h3
    · exact h
  | mul a b iha ihb =>
    have ha : a ∣ x ^ 2 + x + 1 := Dvd.dvd.trans (dvd_mul_right a b) hd
    have hb : b ∣ x ^ 2 + x + 1 := Dvd.dvd.trans (dvd_mul_left b a) hd
    have h3a : ¬ 3 ∣ a := fun h => h3 (Dvd.dvd.mul_right h b)
    have h3b : ¬ 3 ∣ b := fun h => h3 (Dvd.dvd.mul_left h a)
    rw [Nat.mul_mod, iha ha h3a, ihb hb h3b]

theorem main : H1 → H2 → H3 → H4 →
    OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1.H2 := by
  intro hH1 hH2 hH3 hH4 x y n hx hy _hxy hn hev heq0
  exfalso
  obtain ⟨t, rfl⟩ := hev
  have ht : 2 ≤ t := by omega
  have heq : x ^ 2 + x + 1 = repunit y (t + t) := by
    rw [← repunit_three]
    exact heq0
  -- Convert to the multiplied equation used by every leaf.
  have hmul : (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1 := by
    have hgeom := geom_identity (y - 1) (t + t)
    have heq2 : x ^ 2 + x + 1 = repunit y (2 * t) := by
      rw [show 2 * t = t + t by ring]; exact heq
    rw [show y - 1 + 1 = y by omega, show t + t = 2 * t by ring,
      ← heq2] at hgeom
    have hpowpos : 1 ≤ y ^ (2 * t) := Nat.one_le_pow _ _ (by omega)
    omega
  -- y is even: for odd y the repunit side is even, but x^2+x+1 is odd.
  have hy2 : y % 2 = 0 := by
    by_contra hodd
    have h1 : y % 2 = 1 % 2 := by omega
    have h2 := repunit_mod_of_one y (t + t) 2 h1
    rw [← heq, odd_x2x1] at h2
    omega
  -- The two factorizations, used for the mod 3 arguments.
  have hfac1 : x ^ 2 + x + 1 = (y + 1) * repunit (y ^ 2) t := by
    rw [heq, repunit_two_mul]
  have hfac2 : x ^ 2 + x + 1 = repunit y t * (y ^ t + 1) := by
    rw [heq, repunit_double]
  have hdy1 : y + 1 ∣ x ^ 2 + x + 1 := Dvd.intro _ hfac1.symm
  -- y is not 1 mod 3: y + 1 would be a divisor of x^2+x+1 that is
  -- prime to 3 and 2 mod 3, but every such divisor is 1 mod 3.
  have hy3 : y % 3 ≠ 1 := by
    intro h
    have hdiv := dvd_x2x1_mod_three x (y + 1) hdy1 (by omega)
    omega
  -- H4 slices first.
  by_cases ht5 : t ≤ 5
  · exact hH4 x y t hx hy ht (Or.inr (Or.inr ht5)) hmul
  by_cases hy2000 : y ≤ 2000
  · exact hH4 x y t hx hy ht (Or.inr (Or.inl hy2000)) hmul
  by_cases hy4 : y % 4 = 2
  · exact hH4 x y t hx hy ht (Or.inl hy4) hmul
  -- Remaining slice: t ≥ 6, y > 2000, y even, y % 4 ≠ 2, so 4 ∣ y,
  -- and y % 3 ≠ 1 then forces y % 12 ∈ {0, 8}.
  have hy4dvd : 4 ∣ y := by omega
  have hymod12 : y % 12 = 0 ∨ y % 12 = 8 := by omega
  by_cases ht23 : 23 ≤ t
  · exact hH1 x y t hx (by omega) hy4dvd hymod12 ht23 hmul
  -- Finite range 6 ≤ t ≤ 22, split by y % 12.
  rcases hymod12 with h0 | h8
  · exact hH2 x y t hx (by omega) h0 (by omega) (by omega) hmul
  · -- Branch B: y % 12 = 8, hence y % 3 = 2. Normalize to
    -- y % 36 = 20 and t % 6 = 1, following the y ≡ 2 (mod 3)
    -- argument of the R1 reduction.
    have h2mod3 : y % 3 = 2 := by omega
    have h3y : 3 ∣ y + 1 := by omega
    -- y ≡ 2 (mod 9): (y + 1) / 3 is a divisor of x^2+x+1 prime
    -- to 3, since 9 does not divide x^2+x+1, so it is 1 mod 3.
    have hy9 : y % 9 = 2 := by
      obtain ⟨m, hm⟩ := h3y
      have hmd : m ∣ x ^ 2 + x + 1 :=
        (Dvd.intro_left 3 hm.symm).trans hdy1
      have hm3 : ¬ 3 ∣ m := by
        rintro ⟨k, hk⟩
        apply not_nine_dvd x
        exact (Dvd.intro k (by rw [hm, hk]; ring)).trans hdy1
      have hdiv := dvd_x2x1_mod_three x m hmd hm3
      omega
    -- t ≡ 1 (mod 3): repunit (y^2) t divides x^2+x+1, is prime
    -- to 3, and is t mod 3 since y^2 ≡ 1 (mod 3).
    have hy2sq : y ^ 2 % 3 = 1 := by rw [Nat.pow_mod, h2mod3]
    have hR : repunit (y ^ 2) t % 3 = t % 3 := by
      apply repunit_mod_of_one
      rw [hy2sq]
    have hRd : repunit (y ^ 2) t ∣ x ^ 2 + x + 1 :=
      Dvd.intro_left _ hfac1.symm
    have hR3 : ¬ 3 ∣ repunit (y ^ 2) t := by
      intro h
      apply not_nine_dvd x
      rw [hfac1]
      obtain ⟨a, ha⟩ := h3y
      obtain ⟨b, hb⟩ := h
      exact ⟨a * b, by rw [ha, hb]; ring⟩
    have ht3mod : t % 3 = 1 := by
      have hdiv := dvd_x2x1_mod_three x _ hRd hR3
      omega
    -- t is odd: for even t, y^t + 1 divides x^2+x+1, is prime
    -- to 3, and is 2 mod 3, contradicting the divisor lemma.
    have htodd : t % 2 = 1 := by
      by_contra hc
      obtain ⟨s, hs⟩ : ∃ s, t = 2 * s := ⟨t / 2, by omega⟩
      have hB : (y ^ t + 1) % 3 = 2 := by
        rw [hs, pow_mul, Nat.add_mod, Nat.pow_mod, hy2sq, one_pow]
        norm_num
      have hBd : y ^ t + 1 ∣ x ^ 2 + x + 1 :=
        Dvd.intro_left _ hfac2.symm
      have hdiv := dvd_x2x1_mod_three x _ hBd (by omega)
      omega
    have ht6 : t % 6 = 1 := by omega
    have hy36 : y % 36 = 20 := by omega
    have htcase : t = 7 ∨ t = 13 ∨ t = 19 := by omega
    exact hH3 x y t hx (by omega) hy36 htcase hmul

end OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H2_R3
