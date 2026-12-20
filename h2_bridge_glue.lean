-- DRAFT, UNCHECKED. Main agent checks serially; see check command
-- in the drafting report. Forbidden-token clean by construction.
--
-- Bridge glue lemmas discharging three BridgeInputs fields and the
-- ht6 hypothesis of no_rawSol in h2_spectral_bridge_full.lean:
--   prime_factor              bridge_full:2864-2865
--   exists_prime_two_mod_three bridge_full:2869-2870
--   ht6 hypothesis            bridge_full:3001-3002
-- plus the multiplied-to-repunit conversion owed at the leaf
-- interface (bridge_full:2811-2818).
--
-- Standalone shape: RawSol is copied verbatim from
-- h2_spectral_bridge_full.lean:2825-2834 and repunit is defined
-- locally as the Finset sum, matching Goormaghtigh.repunit in
-- lab/tree/R1.lean, so this draft checks Mathlib-only with minimal
-- imports. On integration into bridge_full, delete the local RawSol
-- and repunit, use the existing RawSol, and replace repunit with
-- Goormaghtigh.repunit (unfold step identical).
--
-- Adapted proof bodies, all from the checked R3 file
-- reductions/Goormaghtigh.goormaghtigh_conjecture.R1.H2.R3.lean:
--   repunit_succ/add/two_mul/double/mod_of_one, geom_identity,
--   not_nine_dvd: R3:103-148
--   prime_dvd_x2x1: R3:150-185 (copied verbatim)
--   dvd_x2x1_mod_three: R3:187-208
--   ht6 derivation: R3:261-307, with heq obtained from s.heq via
--   eq_repunit_of_rawSol instead of from the parent statement.
-- Key point: ht6 needs no BridgeInputs. The bridge comment at
-- bridge_full:2995-3000 says ht6 is not from RawSol alone, but
-- that is only because the multiplied form hides the two
-- factorizations; the conversion lemma below unlocks them.
--
-- Credit: Gemini (Google) Neon High, theorem guidance.

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Nat.Factorization.Induction
import Mathlib.Data.ZMod.Basic
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.Tactic.IntervalCases
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.NormNum.Prime
import Mathlib.Tactic.Ring

namespace BridgeGlueDraft

/-- Local repunit, Finset-sum form matching Goormaghtigh.repunit. -/
def repunit (a n : ℕ) : ℕ := ∑ i ∈ Finset.range n, a ^ i

/-- Copied verbatim from h2_spectral_bridge_full.lean:2825-2834. -/
structure RawSol where
  x : ℕ
  y : ℕ
  t : ℕ
  hx : 2 ≤ x
  hy : 2 ≤ y
  ht : 3 ≤ t
  hy_even : Even y
  heq : (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1

/-! ## Repunit algebra (R3:103-148) -/

private lemma repunit_succ (b n : ℕ) :
    repunit b (n + 1) = repunit b n + b ^ n := by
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

/-! ## Multiplied equation to repunit equation

The conversion owed at bridge_full:2811-2818. Cancellation of the
positive factor y - 1 against the geometric identity. -/

theorem eq_repunit_of_mul {x y t : ℕ} (hy : 2 ≤ y)
    (hmul : (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1) :
    x ^ 2 + x + 1 = repunit y (2 * t) := by
  have hgeom := geom_identity (y - 1) (2 * t)
  rw [show y - 1 + 1 = y by omega] at hgeom
  have hpowpos : 1 ≤ y ^ (2 * t) := Nat.one_le_pow _ _ (by omega)
  have hmul2 : (y - 1) * (x ^ 2 + x + 1)
      = (y - 1) * repunit y (2 * t) := by omega
  exact Nat.eq_of_mul_eq_mul_left (by omega) hmul2

theorem mul_of_eq_repunit {x y t : ℕ} (hy : 2 ≤ y)
    (heq : x ^ 2 + x + 1 = repunit y (2 * t)) :
    (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1 := by
  have hgeom := geom_identity (y - 1) (2 * t)
  rw [show y - 1 + 1 = y by omega] at hgeom
  have hpowpos : 1 ≤ y ^ (2 * t) := Nat.one_le_pow _ _ (by omega)
  rw [heq]
  omega

theorem eq_repunit_of_rawSol (s : RawSol) :
    s.x ^ 2 + s.x + 1 = repunit s.y (2 * s.t) :=
  eq_repunit_of_mul s.hy s.heq

theorem repunit_eq_of_rawSol (s : RawSol) :
    repunit s.x 3 = repunit s.y (2 * s.t) := by
  rw [repunit_three]
  exact eq_repunit_of_rawSol s

/-! ## Prime divisors of x^2+x+1 (R3:150-208, verbatim)

Discharges BridgeInputs.prime_factor, bridge_full:2864-2865. -/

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

theorem prime_factor_of_rawSol (s : RawSol) (p : ℕ) (hp : p.Prime)
    (h : p ∣ s.x ^ 2 + s.x + 1) : p = 3 ∨ p % 3 = 1 :=
  prime_dvd_x2x1 s.x p hp h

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

/-! ## Prime factor 2 mod 3

Discharges BridgeInputs.exists_prime_two_mod_three,
bridge_full:2869-2870. Same Nat.recOnMul pattern as
dvd_x2x1_mod_three: in the mul case, (a * b) % 3 = 2 forces one
factor to be 2 mod 3 and the other 1 mod 3; recurse on the
2 mod 3 factor, which exceeds 1 since its residue is 2. -/

theorem exists_prime_two_mod_three (n : ℕ) (hn : 1 < n)
    (h3 : n % 3 = 2) :
    ∃ p : ℕ, p.Prime ∧ p ∣ n ∧ p % 3 = 2 := by
  induction n using Nat.recOnMul with
  | zero => omega
  | one => omega
  | prime p hp =>
    exact ⟨p, hp, dvd_refl p, h3⟩
  | mul a b iha ihb =>
    have hab : (a % 3) * (b % 3) % 3 = 2 := by
      rw [← Nat.mul_mod]
      exact h3
    have ha3 : a % 3 = 0 ∨ a % 3 = 1 ∨ a % 3 = 2 := by omega
    have hb3 : b % 3 = 0 ∨ b % 3 = 1 ∨ b % 3 = 2 := by omega
    rcases ha3 with ha | ha | ha <;> rcases hb3 with hb | hb | hb <;>
      simp [ha, hb] at hab
    · obtain ⟨p, hp, hpd, hp3⟩ := ihb (by omega) hb
      exact ⟨p, hp, Dvd.dvd.trans hpd (dvd_mul_left b a), hp3⟩
    · obtain ⟨p, hp, hpd, hp3⟩ := iha (by omega) ha
      exact ⟨p, hp, Dvd.dvd.trans hpd (dvd_mul_right a b), hp3⟩

/-! ## ht6 from RawSol alone (R3:261-307 adapted)

Discharges the ht6 hypothesis of no_rawSol, bridge_full:3001-3002,
and gives the Branch B normalization y % 36 = 20. No BridgeInputs
needed: eq_repunit_of_rawSol supplies the repunit equation, then
the two factorizations of R3:240-245 and the mod 3 argument of
R3:261-307 run unchanged with s.x, s.y, s.t for x, y, t. -/

theorem ht6_and_y36_of_rawSol (s : RawSol) (h8 : s.y % 12 = 8) :
    s.t % 6 = 1 ∧ s.y % 36 = 20 := by
  have heq : s.x ^ 2 + s.x + 1 = repunit s.y (s.t + s.t) := by
    have h := eq_repunit_of_rawSol s
    rwa [show 2 * s.t = s.t + s.t by ring] at h
  have hfac1 : s.x ^ 2 + s.x + 1 = (s.y + 1) * repunit (s.y ^ 2) s.t := by
    rw [heq, repunit_two_mul]
  have hfac2 : s.x ^ 2 + s.x + 1 = repunit s.y s.t * (s.y ^ s.t + 1) := by
    rw [heq, repunit_double]
  have hdy1 : s.y + 1 ∣ s.x ^ 2 + s.x + 1 := Dvd.intro _ hfac1.symm
  have h2mod3 : s.y % 3 = 2 := by omega
  have h3y : 3 ∣ s.y + 1 := by omega
  have hy9 : s.y % 9 = 2 := by
    obtain ⟨m, hm⟩ := h3y
    have hmd : m ∣ s.x ^ 2 + s.x + 1 :=
      (Dvd.intro_left 3 hm.symm).trans hdy1
    have hm3 : ¬ 3 ∣ m := by
      rintro ⟨k, hk⟩
      apply not_nine_dvd s.x
      exact (Dvd.intro k (by rw [hm, hk]; ring)).trans hdy1
    have hdiv := dvd_x2x1_mod_three s.x m hmd hm3
    omega
  have hy2sq : s.y ^ 2 % 3 = 1 := by rw [Nat.pow_mod, h2mod3]
  have hR : repunit (s.y ^ 2) s.t % 3 = s.t % 3 := by
    apply repunit_mod_of_one
    rw [hy2sq]
  have hRd : repunit (s.y ^ 2) s.t ∣ s.x ^ 2 + s.x + 1 :=
    Dvd.intro_left _ hfac1.symm
  have hR3 : ¬ 3 ∣ repunit (s.y ^ 2) s.t := by
    intro h
    apply not_nine_dvd s.x
    rw [hfac1]
    obtain ⟨a, ha⟩ := h3y
    obtain ⟨b, hb⟩ := h
    exact ⟨a * b, by rw [ha, hb]; ring⟩
  have ht3mod : s.t % 3 = 1 := by
    have hdiv := dvd_x2x1_mod_three s.x _ hRd hR3
    omega
  have htodd : s.t % 2 = 1 := by
    by_contra hc
    obtain ⟨u, hu⟩ : ∃ u, s.t = 2 * u := ⟨s.t / 2, by omega⟩
    have hB : (s.y ^ s.t + 1) % 3 = 2 := by
      rw [hu, pow_mul, Nat.add_mod, Nat.pow_mod, hy2sq, one_pow]
      norm_num
    have hBd : s.y ^ s.t + 1 ∣ s.x ^ 2 + s.x + 1 :=
      Dvd.intro_left _ hfac2.symm
    have hdiv := dvd_x2x1_mod_three s.x _ hBd (by omega)
    omega
  constructor <;> omega

theorem ht6_of_rawSol (s : RawSol) (h8 : s.y % 12 = 8) :
    s.t % 6 = 1 :=
  (ht6_and_y36_of_rawSol s h8).1

theorem y36_of_rawSol (s : RawSol) (h8 : s.y % 12 = 8) :
    s.y % 36 = 20 :=
  (ht6_and_y36_of_rawSol s h8).2

end BridgeGlueDraft
