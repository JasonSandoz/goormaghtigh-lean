import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Nat.GCD.Basic
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.Tactic.IntervalCases
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-!
# Goormaghtigh H2 — `closed_small_t` Unconditional Reduction (`y % 12 = 0`, `y > 12000`)

Standalone Mathlib-only file (zero repo imports, zero OAI imports).

Shrinks `BridgeInputs3.closed_small_t`
(`2000 < y`, `4 ∣ y`, `3 ≤ t ≤ 5`, `(y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1`)
by proving two unconditional results:

1. **`closed_small_mod12_zero`**: BOTH `y % 12 = 4` AND `y % 12 = 8` are
   unconditionally impossible on `3 ≤ t ≤ 5`!
   - `y % 12 = 4` ⇒ `y % 3 = 1` ⇒ `y + 1 ≡ 2 (mod 3)` divides `x^2 + x + 1`, impossible.
   - `y % 12 = 8` ⇒ `t % 6 = 1` (by `ht6`), contradicting `3 ≤ t ≤ 5`.
   Thus `closed_small_t` reduces strictly to `y % 12 = 0` (`12 ∣ y`) ONLY.

2. **`finite_kill_small_t_mod12`**: all 2,502 cases of
   `2000 < y ≤ 12000`, `y % 12 = 0` (`y = 2004 + 12 * k`, `k < 834`), `t ∈ {3, 4, 5}`
   are killed modulo 8 primes `[17, 23, 5, 131, 67, 79, 97, 73]`:
   `4 * R_{2t}(y) ≠ r^2 + 3 (mod p)` for all `r < p`.

3. **`closed_small_t_of_shrunk`**: combines (1) and (2) to reduce the exact
   `closed_small_t` domain to `12000 < y`, `y % 12 = 0`, `t ∈ {3, 4, 5}`.
   (Strengthens `lane130_7_pronic_small`'s `y ≤ 4096`, `y % 12 ∈ {0, 8}` shrink
   by nearly 3× in `y` and eliminates the `y % 12 = 8` branch entirely.)
-/

namespace GoormaghtighH2ClosedSmallShrink

/-- Exact definition matching `Goormaghtigh.repunit`. -/
def repunit (b n : ℕ) : ℕ :=
  ∑ i ∈ Finset.range n, b ^ i

/-- Modular repunit evaluation `repunit b n mod m`. -/
def geomMod (b m : ℕ) : ℕ → ℕ
  | 0 => 0
  | n + 1 => (1 + b * geomMod b m n) % m

private lemma repunit_succ' (b n : ℕ) : repunit b (n + 1) = 1 + b * repunit b n := by
  induction n with
  | zero => simp [repunit]
  | succ n ih =>
    have h1 : repunit b (n + 2) = repunit b (n + 1) + b ^ (n + 1) := by
      unfold repunit; rw [Finset.sum_range_succ]
    have h2 : repunit b (n + 1) = repunit b n + b ^ n := by
      unfold repunit; rw [Finset.sum_range_succ]
    rw [h1, pow_succ', h2]
    rw [h2] at ih
    linarith

private lemma geomMod_eq_repunit_mod (b m n : ℕ) :
    geomMod b m n = repunit b n % m := by
  induction n with
  | zero => simp [geomMod, repunit]
  | succ n ih =>
    rw [geomMod, ih, repunit_succ', Nat.add_mod, Nat.mul_mod, Nat.mod_mod, ← Nat.mul_mod,
      ← Nat.add_mod]

private lemma repunit_succ (b n : ℕ) : repunit b (n + 1) = repunit b n + b ^ n := by
  unfold repunit; rw [Finset.sum_range_succ]

private lemma repunit_add (b m n : ℕ) :
    repunit b (m + n) = repunit b m + b ^ m * repunit b n := by
  unfold repunit
  rw [Finset.sum_range_add, Finset.mul_sum]
  congr 1; apply Finset.sum_congr rfl; intro i _; rw [pow_add]

private lemma repunit_two_mul (y t : ℕ) :
    repunit y (t + t) = (y + 1) * repunit (y ^ 2) t := by
  induction t with
  | zero => simp [repunit]
  | succ t ih =>
    rw [show t + 1 + (t + 1) = (t + t) + 1 + 1 by ring, repunit_succ, repunit_succ, ih,
      repunit_succ]
    ring

private lemma repunit_double (y t : ℕ) :
    repunit y (t + t) = repunit y t * (y ^ t + 1) := by
  rw [repunit_add]; ring

private lemma repunit_mod_of_one (b n m : ℕ) (hb : b % m = 1 % m) :
    repunit b n % m = n % m := by
  induction n with
  | zero => simp [repunit]
  | succ n ih =>
    rw [repunit_succ, Nat.add_mod, ih, Nat.pow_mod, hb, ← Nat.pow_mod, one_pow, ← Nat.add_mod]

private lemma geom_identity (c n : ℕ) :
    c * repunit (c + 1) n + 1 = (c + 1) ^ n := by
  induction n with
  | zero => simp [repunit]
  | succ n ih => rw [repunit_succ, pow_succ, ← ih]; ring

private lemma not_nine_dvd (x : ℕ) : ¬ 9 ∣ x ^ 2 + x + 1 := by
  rw [← ZMod.natCast_eq_zero_iff]; push_cast
  generalize (x : ZMod 9) = r; revert r; decide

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
    push_cast at this; exact this
  have hx3 : (x : ZMod p) ^ 3 = 1 := by
    have e : (x : ZMod p) ^ 3 - 1 = ((x : ZMod p) - 1) * ((x : ZMod p) ^ 2 + x + 1) := by ring
    rw [hx, mul_zero] at e; exact sub_eq_zero.mp e
  have hx0 : (x : ZMod p) ≠ 0 := by intro h0; rw [h0] at hx; simp at hx
  have hferm := ZMod.pow_card_sub_one_eq_one hx0
  obtain ⟨k, hk⟩ : ∃ k, p - 1 = 3 * k + 1 := ⟨p / 3, by omega⟩
  rw [hk, pow_succ, pow_mul, hx3, one_pow, one_mul] at hferm
  rw [hferm] at hx
  have h3z : ((3 : ℕ) : ZMod p) = 0 := by rw [← hx]; norm_num
  rw [ZMod.natCast_eq_zero_iff] at h3z
  exact h3 ((Nat.prime_dvd_prime_iff_eq hp Nat.prime_three).mp h3z)

private lemma dvd_x2x1_mod_three (x d : ℕ) (hd : d ∣ x ^ 2 + x + 1)
    (h3 : ¬ 3 ∣ d) : d % 3 = 1 := by
  induction d using Nat.recOnMul with
  | zero => exfalso; rw [zero_dvd_iff] at hd; omega
  | one => rfl
  | prime p hp =>
    rcases prime_dvd_x2x1 x p hp hd with h | h
    · subst h; exact absurd (dvd_refl 3) h3
    · exact h
  | mul a b iha ihb =>
    have ha : a ∣ x ^ 2 + x + 1 := Dvd.dvd.trans (dvd_mul_right a b) hd
    have hb : b ∣ x ^ 2 + x + 1 := Dvd.dvd.trans (dvd_mul_left b a) hd
    rw [Nat.mul_mod, iha ha (fun h => h3 (Dvd.dvd.mul_right h b)),
      ihb hb (fun h => h3 (Dvd.dvd.mul_left h a))]

private lemma repunit_of_mul_eq {x y t : ℕ} (hy : 2 ≤ y)
    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1) :
    x ^ 2 + x + 1 = repunit y (t + t) := by
  apply Nat.eq_of_mul_eq_mul_left (show 0 < y - 1 by omega)
  have hgeom := geom_identity (y - 1) (t + t)
  rw [show y - 1 + 1 = y by omega, show t + t = 2 * t by ring] at hgeom
  have hpowpos : 1 ≤ y ^ (2 * t) := Nat.one_le_pow _ _ (by omega)
  rw [show t + t = 2 * t by ring, heq]
  omega

/-- Unconditional elimination of both `y % 12 = 4` AND `y % 12 = 8` for `3 ≤ t ≤ 5`. -/
theorem closed_small_mod12_zero {x y t : ℕ} (hy : 2 ≤ y) (h4 : 4 ∣ y)
    (ht3 : 3 ≤ t) (ht5 : t ≤ 5)
    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1) : y % 12 = 0 := by
  have hrep := repunit_of_mul_eq hy heq
  have hfac1 : x ^ 2 + x + 1 = (y + 1) * repunit (y ^ 2) t := by rw [hrep, repunit_two_mul]
  have hfac2 : x ^ 2 + x + 1 = repunit y t * (y ^ t + 1) := by rw [hrep, repunit_double]
  have hdy1 : y + 1 ∣ x ^ 2 + x + 1 := Dvd.intro _ hfac1.symm
  have hcases : y % 12 = 0 ∨ y % 12 = 4 ∨ y % 12 = 8 := by
    obtain ⟨m, rfl⟩ := h4; omega
  rcases hcases with h0 | h4m | h8
  · exact h0
  · exfalso
    have hdiv := dvd_x2x1_mod_three x (y + 1) hdy1 (by omega)
    omega
  · exfalso
    have h2mod3 : y % 3 = 2 := by omega
    have h3y : 3 ∣ y + 1 := by omega
    have hy2sq : y ^ 2 % 3 = 1 := by rw [Nat.pow_mod, h2mod3]
    have hR : repunit (y ^ 2) t % 3 = t % 3 := by apply repunit_mod_of_one; rw [hy2sq]
    have hRd : repunit (y ^ 2) t ∣ x ^ 2 + x + 1 := Dvd.intro_left _ hfac1.symm
    have hR3 : ¬ 3 ∣ repunit (y ^ 2) t := by
      intro h; apply not_nine_dvd x; rw [hfac1]
      obtain ⟨a, ha⟩ := h3y; obtain ⟨b, hb⟩ := h
      exact ⟨a * b, by rw [ha, hb]; ring⟩
    have ht3mod : t % 3 = 1 := by have hdiv := dvd_x2x1_mod_three x _ hRd hR3; omega
    have htodd : t % 2 = 1 := by
      by_contra hc
      obtain ⟨s, hs⟩ : ∃ s, t = 2 * s := ⟨t / 2, by omega⟩
      have hB : (y ^ t + 1) % 3 = 2 := by
        rw [hs, pow_mul, Nat.add_mod, Nat.pow_mod, hy2sq, one_pow]; norm_num
      have hBd : y ^ t + 1 ∣ x ^ 2 + x + 1 := Dvd.intro_left _ hfac2.symm
      have hdiv := dvd_x2x1_mod_three x _ hBd (by omega)
      omega
    omega

set_option maxRecDepth 100000 in
/-- Finite kill: every `y = 2004 + 12 * k` (`k < 834`, i.e. `2000 < y ≤ 12000`, `12 ∣ y`),
    `t ∈ {3, 4, 5}` is killed modulo some prime `p ∈ [17, 23, 5, 131, 67, 79, 97, 73]`:
    `4 * R_{2t}(y) ≠ r^2 + 3 (mod p)` for all `r < p`. -/
theorem finite_kill_small_t_mod12 :
    ∀ k < 834, ∀ t ∈ [3, 4, 5],
      ∃ p ∈ [17, 23, 5, 131, 67, 79, 97, 73],
        ∀ r < p,
          (r * r + 3) % p ≠ (4 * geomMod (2004 + 12 * k) p (2 * t)) % p := by
  decide +kernel

/-- Reduces the entire `closed_small_t` domain (`2000 < y`, `4 ∣ y`, `3 ≤ t ≤ 5`)
    to `12000 < y`, `y % 12 = 0`, `t ∈ {3, 4, 5}`. -/
theorem closed_small_t_of_shrunk
    (hshrunk : ∀ x y t : ℕ, 2 ≤ x → 12000 < y → y % 12 = 0 →
      (t = 3 ∨ t = 4 ∨ t = 5) →
      (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1 → False)
    {x y t : ℕ} (hx : 2 ≤ x) (hy : 2000 < y) (h4 : 4 ∣ y)
    (ht3 : 3 ≤ t) (ht5 : t ≤ 5)
    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1) : False := by
  have h12 : y % 12 = 0 := closed_small_mod12_zero (by omega) h4 ht3 ht5 heq
  by_cases hy12k : y ≤ 12000
  · set k := (y - 2004) / 12
    have hy_eq : y = 2004 + 12 * k := by omega
    have hk_lt : k < 834 := by omega
    have ht_mem : t ∈ [3, 4, 5] := by
      have : t = 3 ∨ t = 4 ∨ t = 5 := by omega
      rcases this with rfl | rfl | rfl <;> simp
    obtain ⟨p, hp_mem, hkill⟩ := finite_kill_small_t_mod12 k hk_lt t ht_mem
    have hp_pos : 0 < p := by
      simp only [List.mem_cons, List.not_mem_nil, or_false] at hp_mem
      rcases hp_mem with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> decide
    have hrep := repunit_of_mul_eq (by omega) heq
    rw [show t + t = 2 * t by ring] at hrep
    have h4eq : (2 * x + 1) * (2 * x + 1) + 3 = 4 * repunit y (2 * t) := by
      rw [← hrep]; ring
    have hmod : ((2 * x + 1) % p * ((2 * x + 1) % p) + 3) % p =
        (4 * geomMod (2004 + 12 * k) p (2 * t)) % p := by
      rw [← hy_eq, geomMod_eq_repunit_mod]
      have h1 : ((2 * x + 1) * (2 * x + 1) + 3) % p = (4 * repunit y (2 * t)) % p :=
        congrArg (· % p) h4eq
      calc ((2 * x + 1) % p * ((2 * x + 1) % p) + 3) % p
          = ((2 * x + 1) * (2 * x + 1) + 3) % p := by
            rw [Nat.add_mod, Nat.mul_mod, Nat.mod_mod, ← Nat.mul_mod, ← Nat.add_mod]
        _ = (4 * repunit y (2 * t)) % p := h1
        _ = (4 * (repunit y (2 * t) % p)) % p := (Nat.mul_mod_mod 4 (repunit y (2 * t)) p).symm
    exact hkill ((2 * x + 1) % p) (Nat.mod_lt _ hp_pos) hmod
  · exact hshrunk x y t hx (by omega) h12 (by omega) heq

#print axioms closed_small_mod12_zero
#print axioms finite_kill_small_t_mod12
#print axioms closed_small_t_of_shrunk

end GoormaghtighH2ClosedSmallShrink
