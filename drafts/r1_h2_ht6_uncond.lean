import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.GCDMonoid.Finset
import Mathlib.Algebra.Ring.Divisibility.Basic
import Mathlib.Data.Nat.GCD.Basic
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.Tactic.IntervalCases
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-!
# Goormaghtigh H2 — Unconditional `ht6` Discharge & `OMA.R1.H2` Adapter

Standalone Mathlib-only file (zero repo imports, zero OAI imports).

Discharges unconditionally:
1. `ht6_of_mul_eq`: for `2 ≤ y`, `y % 12 = 8`, and
   `(y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1`, we have `t % 6 = 1`.
2. `no_t2_of_repunit`: for `2 ≤ x`, `2 ≤ y`, `x ≠ y`,
   `repunit x 3 = repunit y 4` is impossible (coprime-cubes gap proof,
   matching `lefttosolve2/open-math-agents` `R1.H2.R2.H1`).
3. `r1_h2_of_no_raw_mul_eq`: reduces the exact `OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1.H2`
   statement to eliminating `RawSol`-shaped tuples
   `(2 ≤ x, 2 ≤ y, 3 ≤ t, Even y, (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1)`
   with `ht6 : y % 12 = 8 → t % 6 = 1` already supplied.

Helper repunit/mod-3 lemmas adapted from
`reductions/Goormaghtigh.goormaghtigh_conjecture.R1.H2.R3.lean`.
-/

namespace GoormaghtighH2UncondHt6

/-- Exact definition matching `Goormaghtigh.repunit`. -/
def repunit (b n : ℕ) : ℕ :=
  ∑ i ∈ Finset.range n, b ^ i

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

private lemma repunit_four (y : ℕ) : repunit y 4 = y ^ 3 + y ^ 2 + y + 1 := by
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
      exact h3 ((Nat.prime_dvd_prime_iff_eq Nat.prime_three hp).mp h3p).symm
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
  exact h3 ((Nat.prime_dvd_prime_iff_eq hp Nat.prime_three).mp h3z)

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

/-- Unconditional `ht6` congruence: on `y % 12 = 8`, every solution to the
    multiplied Goormaghtigh equation satisfies `t % 6 = 1`. -/
theorem ht6_of_mul_eq {x y t : ℕ} (hy : 2 ≤ y) (h8 : y % 12 = 8)
    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1) : t % 6 = 1 := by
  have hrep : x ^ 2 + x + 1 = repunit y (t + t) := by
    apply Nat.eq_of_mul_eq_mul_left (show 0 < y - 1 by omega)
    have hgeom := geom_identity (y - 1) (t + t)
    rw [show y - 1 + 1 = y by omega, show t + t = 2 * t by ring] at hgeom
    have hpowpos : 1 ≤ y ^ (2 * t) := Nat.one_le_pow _ _ (by omega)
    rw [show t + t = 2 * t by ring, heq]
    omega
  have hfac1 : x ^ 2 + x + 1 = (y + 1) * repunit (y ^ 2) t := by
    rw [hrep, repunit_two_mul]
  have hfac2 : x ^ 2 + x + 1 = repunit y t * (y ^ t + 1) := by
    rw [hrep, repunit_double]
  have h2mod3 : y % 3 = 2 := by omega
  have h3y : 3 ∣ y + 1 := by omega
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
  omega

private lemma cube_factors {a b y : ℕ} (h : a * b = y ^ 3) (hd : b = a + (2 * y + 1)) :
    ∃ u v : ℕ, a = u ^ 3 ∧ b = v ^ 3 ∧ y = u * v := by
  have hy : y.Coprime (2 * y + 1) := by
    rw [two_mul, add_assoc, Nat.coprime_self_add_right, Nat.coprime_self_add_right]
    exact Nat.coprime_one_right y
  have hab : a.Coprime b := by
    rw [hd, Nat.coprime_self_add_right]
    exact Nat.Coprime.of_dvd_left ⟨b, h.symm⟩ (hy.pow_left 3)
  obtain ⟨u, hu⟩ := exists_eq_pow_of_mul_eq_pow
    (show IsUnit (gcd a b) by change IsUnit (a.gcd b); rw [hab.gcd_eq_one]; exact isUnit_one) h
  obtain ⟨v, hv⟩ := exists_eq_pow_of_mul_eq_pow
    (show IsUnit (gcd b a) by change IsUnit (b.gcd a); rw [hab.symm.gcd_eq_one]; exact isUnit_one)
    ((mul_comm b a).trans h)
  refine ⟨u, v, hu, hv, Nat.pow_left_injective (n := 3) (by decide) ?_⟩
  show y ^ 3 = (u * v) ^ 3
  rw [mul_pow, ← hu, ← hv, h]

/-- Unconditional elimination of `t = 2` (`repunit x 3 = repunit y 4`). -/
theorem no_t2_of_repunit {x y : ℕ} (_hx : 2 ≤ x) (hy : 2 ≤ y) (_hxy : x ≠ y)
    (heq : repunit x 3 = repunit y 4) : False := by
  rw [repunit_three, repunit_four] at heq
  have hyx : y < x := by
    by_contra hle
    push Not at hle
    have hxsq : x ^ 2 + x + 1 ≤ y ^ 2 + y + 1 := by
      have h1 : x ^ 2 ≤ y ^ 2 := Nat.pow_le_pow_left hle 2
      omega
    have hcube : 0 < y ^ 3 := pow_pos (by omega) 3
    omega
  have hprod : (x - y) * (x + y + 1) = y ^ 3 := by
    have hxy : x - y + y = x := Nat.sub_add_cancel hyx.le
    zify [hyx.le] at heq ⊢
    linarith
  obtain ⟨u, v, hu, hv, huv⟩ := cube_factors hprod (by omega)
  have hlt : u < v := by
    by_contra h
    push Not at h
    have := Nat.pow_le_pow_left h 3
    omega
  have hgap : u ^ 3 + (u ^ 2 + u * v + v ^ 2) ≤ v ^ 3 := by
    have h1 : (u + 1) * (u ^ 2 + u * v + v ^ 2) ≤ v * (u ^ 2 + u * v + v ^ 2) :=
      Nat.mul_le_mul_right _ hlt
    zify [hlt.le] at h1 ⊢
    have hsub : (v : ℤ) ^ 3 - (u : ℤ) ^ 3 = ((v : ℤ) - u) * ((u : ℤ) ^ 2 + u * v + v ^ 2) := by
      ring
    have h1le : (1 : ℤ) ≤ (v : ℤ) - u := by omega
    have hnn : (0 : ℤ) ≤ (u : ℤ) ^ 2 + u * v + v ^ 2 := by positivity
    nlinarith
  have hsum : 3 * (u * v) ≤ u ^ 2 + u * v + v ^ 2 := by
    zify
    nlinarith [sq_nonneg ((v : ℤ) - u)]
  omega

/-- Complete reduction from the exact `OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1.H2`
    statement to eliminating `RawSol`-shaped tuples with `ht6` pre-discharged. -/
theorem r1_h2_of_no_raw_mul_eq
    (hno : ∀ x y t : ℕ, 2 ≤ x → 2 ≤ y → 3 ≤ t → Even y →
      (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1 →
      (y % 12 = 8 → t % 6 = 1) → False) :
    ∀ x y n : ℕ, 2 ≤ x → 2 ≤ y → x ≠ y → 3 ≤ n → Even n →
      repunit x 3 = repunit y n →
        repunit x 3 = 31 ∨ repunit x 3 = 8191 := by
  intro x y n hx hy hxy hn hev heq0
  exfalso
  obtain ⟨t, rfl⟩ := hev
  have ht2 : 2 ≤ t := by omega
  by_cases ht_eq2 : t = 2
  · subst ht_eq2
    exact no_t2_of_repunit hx hy hxy heq0
  have ht3 : 3 ≤ t := by omega
  have heq : x ^ 2 + x + 1 = repunit y (t + t) := by
    rw [← repunit_three]
    exact heq0
  have heven_y : Even y := by
    by_contra hodd
    have hy1 : y % 2 = 1 % 2 := by
      rcases Nat.not_even_iff_odd.mp hodd with ⟨k, rfl⟩
      omega
    have hmod := repunit_mod_of_one y (t + t) 2 hy1
    rw [← heq, odd_x2x1] at hmod
    omega
  have hmul : (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1 := by
    have hgeom := geom_identity (y - 1) (t + t)
    have heq2 : x ^ 2 + x + 1 = repunit y (2 * t) := by
      rw [show 2 * t = t + t by ring]; exact heq
    rw [show y - 1 + 1 = y by omega, show t + t = 2 * t by ring, ← heq2] at hgeom
    have hpowpos : 1 ≤ y ^ (2 * t) := Nat.one_le_pow _ _ (by omega)
    omega
  exact hno x y t hx hy ht3 heven_y hmul (fun h8 => ht6_of_mul_eq hy h8 hmul)

#print axioms ht6_of_mul_eq
#print axioms no_t2_of_repunit
#print axioms r1_h2_of_no_raw_mul_eq

end GoormaghtighH2UncondHt6
