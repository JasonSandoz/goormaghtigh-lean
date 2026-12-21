-- W1 Check A snippet -- 16-declaration glue closure (swarm76 1/10)
--
-- INSERT POINT (exact, main agent only, Check A): in
-- `h2_spectral_bridge_full.lean` (3379 lines, sha256
-- 72dc569a7139579f49ae680e91c65031b5f784d68bdd371c9fb312310150c39c),
-- inside `namespace GoormaghtighH2Spectral` (reopened at :2990),
-- immediately after the `pronic19` definition ends at :3028
-- (`   1056, 1260, 1332, 1560, 1640, 1892, 1980]`) and before the
-- `/-! ## 1. Labelled inputs: exactly what is assumed` section
-- comment at :3029 / `structure BridgeInputs` at :3037. Insert
-- this whole block there (with a blank line before and after);
-- `RawSol` (:3012) is then already in scope. Check A leaves all
-- 10 `BridgeInputs` fields untouched; field/ht6 deletion is
-- Check B, never combined with A.
--
-- PROVENANCE: bodies copied verbatim from `h2_bridge_glue.lean`
-- (311 lines, sha256
-- 0ca38491d0ad1481631fd8d4a7b1cb4eaca54be6d6cb996274d1d67234f3e47b;
-- glue check on record EXIT:0, 6s) per
-- `drafts/w1_gate_call_20261221.md` §3.2 and
-- `drafts/assembly_wire_only_exact.md` (Route I inline copy;
-- that sheet's step-7-only skip of `dvd_x2x1_mod_three` does not
-- apply here -- the ht6 proof needs it -- and its `closed_mod4`
-- step is W2, not part of this snippet). R3 origin, as in the
-- glue header: adapted from the checked R3 file
-- `reductions/Goormaghtigh.goormaghtigh_conjecture.R1.H2.R3.lean`
-- -- `repunit_succ/add/two_mul/double/mod_of_one`,
-- `geom_identity`, `not_nine_dvd`: R3:103-148;
-- `prime_dvd_x2x1`: R3:150-185 (verbatim);
-- `dvd_x2x1_mod_three`: R3:187-208; ht6 derivation: R3:261-307
-- (heq via `eq_repunit_of_rawSol`). Credit: Gemini (Google)
-- Neon High, theorem guidance.
--
-- DECLARATIONS (16 = 1 def + 15 lemmas/theorems, in glue order):
--   1. repunit                     (private def, glue :47)
--   2. repunit_succ                (private, glue :62)
--   3. repunit_add                 (private, glue :67)
--   4. repunit_two_mul             (private, glue :81)
--   5. repunit_double              (private, glue :90)
--   6. repunit_mod_of_one          (private, glue :95)
--   7. geom_identity               (private, glue :103)
--   8. not_nine_dvd                (private, glue :111)
--   9. eq_repunit_of_mul           (private, glue :123)
--  10. eq_repunit_of_rawSol        (private, glue :142)
--  11. prime_dvd_x2x1              (private, glue :155)
--  12. prime_factor_of_rawSol      (public,  glue :192)
--  13. dvd_x2x1_mod_three          (private, glue :196)
--  14. exists_prime_two_mod_three  (public,  glue :224)
--  15. ht6_and_y36_of_rawSol       (private, glue :253)
--  16. ht6_of_rawSol               (public,  glue :303)
-- Exactly 3 public; all helpers private.
--
-- EXCLUDED -- do not copy (listed here only, comment-only):
-- glue `RawSol` (:50, use the target's field-identical `RawSol`;
-- importing `h2_bridge_glue` is forbidden -- duplicate-`RawSol`
-- defeq trap), `repunit_three` (:76, dead in this closure),
-- `mul_of_eq_repunit` (:133), `repunit_eq_of_rawSol` (:146),
-- `y36_of_rawSol` (:307). Note `eq_repunit_of_mul` /
-- `eq_repunit_of_rawSol` ARE included despite the similar
-- excluded names. Keep `repunit` as the local Finset sum
-- (`private def repunit` below); the stale instruction to
-- replace it with `Goormaghtigh.repunit` is superseded -- the
-- target deliberately does not import it.
--
-- ADAPTATIONS (visibility only; every statement/body otherwise
-- verbatim from glue): `def repunit` -> `private def repunit`;
-- `theorem eq_repunit_of_mul`, `theorem eq_repunit_of_rawSol`,
-- `theorem ht6_and_y36_of_rawSol` -> `private theorem ...`.
-- No other token changed. In particular the three public
-- statements are frozen: `prime_factor_of_rawSol (s) (p) (hp)
-- (h) : p = 3 ∨ p % 3 = 1`; `exists_prime_two_mod_three (n)
-- (hn : 1 < n) (h3 : n % 3 = 2) : ∃ p, p.Prime ∧ p ∣ n ∧
-- p % 3 = 2`; `ht6_of_rawSol (s) (h8 : s.y % 12 = 8) :
-- s.t % 6 = 1`.
--
-- IMPORTS: none in this snippet. At Check A, add only on an
-- unknown-identifier failure, one per re-check, from the six
-- candidates `Mathlib.Algebra.BigOperators.Group.Finset.Basic`,
-- `Mathlib.Data.Nat.Factorization.Induction`,
-- `Mathlib.Data.ZMod.Basic`, `Mathlib.FieldTheory.Finite.Basic`,
-- `Mathlib.Tactic.NormNum.Prime`, `Mathlib.Tactic.Ring` --
-- never wholesale Mathlib, never `h2_bridge_glue`.
--
-- STATUS: snippet only, not standalone, not Lean-checked in the
-- target context; main runs serialized Check A (gate re-read,
-- log `drafts/check_20261221_assembly_w1_glue.log`). W1 closes
-- no curve, no branch, not H2; the 8 fields remaining after
-- Check B stay labelled obligations. Nothing committed/pushed/
-- submitted without Jason approval.

/-- Local repunit, Finset-sum form matching Goormaghtigh.repunit. -/
private def repunit (a n : ℕ) : ℕ := ∑ i ∈ Finset.range n, a ^ i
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

private theorem eq_repunit_of_mul {x y t : ℕ} (hy : 2 ≤ y)
    (hmul : (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1) :
    x ^ 2 + x + 1 = repunit y (2 * t) := by
  have hgeom := geom_identity (y - 1) (2 * t)
  rw [show y - 1 + 1 = y by omega] at hgeom
  have hpowpos : 1 ≤ y ^ (2 * t) := Nat.one_le_pow _ _ (by omega)
  have hmul2 : (y - 1) * (x ^ 2 + x + 1)
      = (y - 1) * repunit y (2 * t) := by omega
  exact Nat.eq_of_mul_eq_mul_left (by omega) hmul2

private theorem eq_repunit_of_rawSol (s : RawSol) :
    s.x ^ 2 + s.x + 1 = repunit s.y (2 * s.t) :=
  eq_repunit_of_mul s.hy s.heq

private theorem repunit16_eq_of_rawSol_t8 (s : RawSol)
    (ht : s.t = 8) :
    s.x ^ 2 + s.x + 1 = repunit s.y 16 := by
  have h := eq_repunit_of_rawSol s
  rw [ht] at h
  exact h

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

private theorem ht6_and_y36_of_rawSol (s : RawSol) (h8 : s.y % 12 = 8) :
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
