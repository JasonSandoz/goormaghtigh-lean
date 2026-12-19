import Mathlib.Tactic.NormNum
import Mathlib.Tactic.NormNum.Prime
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Zify
import Mathlib.Tactic.IntervalCases
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.GCD.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.Data.Nat.Totient
import Mathlib.Data.Nat.Factorization.Basic
import Mathlib.NumberTheory.LegendreSymbol.ZModChar
import Mathlib.Data.Int.GCD
-- === DEP: h2_y_mod4_eq2_kill.lean ===

/-!
# Goormaghtigh H2 (`n = 2t ≥ 4`) — Complete Annihilation of ALL `y ≡ 2 (mod 4)`

Zero `sorry`, zero `nlinarith`, standard axioms only.

Main theorem (`h2_y_mod4_eq2_impossible`):
  For every integer `y ≥ 2` with `y % 4 = 2` and every `t ≥ 2` (`n = 2 * t ≥ 4`),
  the Goormaghtigh equation
      `x ^ 2 + x + 1 = repunit y (2 * t)`
  has NO solutions in `x : ℕ`.

Proof outline (100% elementary, zero external assumptions):
  1. Factor `x - ω = α * γ` in the Euclidean domain `ℤ[ω]` with `N(α) = y^t + 1`
     and `N(γ) = repunit y t` via the Eisenstein Bézout algorithm.
  2. Form `Z = α^2 - (y - 1) * conj γ ^ 2` (`N(Z) = 3 * y + 1`), rotate by `ω^(2j)` to
     obtain the unique even-`ω` associate `Z = (a + b) + 2*b*ω = a + b*√(-3)` with
     `a^2 + 3*b^2 = 3*y + 1`, `(1 - a)*(1 + a) = 3*(b^2 - y)`, and `1 - a ≠ 0`.
  3. Establish the global Eisenstein identity:
     `(y^t + 1)^2 * Z = α^2 * ((y^t + 1)^2 - (y - 1) * (x - conj ω)^2)`.
  4. Evaluate the odd-prime Hilbert symbol `hilbertOdd p y (2 * (1 - a)) = 1` for
     every odd prime `p` (`p = 3`, `p ≥ 5` with `p ∤ y`, and all four valuation
     subcases for `p ≥ 5` with `p ∣ y`).
  5. Prove the global Hilbert-reciprocity product formula purely via Mathlib's
     `jacobiSym.quadratic_reciprocity`, `jacobiSym.at_neg_one`, and `jacobiSym.at_two`:
     `∏ p odd, hilbertOdd p (2 * u) (2 * w) = hilbert2EvenOdd u w`.
  6. Show via a finite mod-16 check (`t = 2, 3`, and `t ≥ 4` where `16 ∣ y^t`) that
     `a ≡ y/2 - 3 (mod 8)`, i.e. `1 - a ≡ 4 - y/2 (mod 8)`, which forces
     `hilbert2EvenOdd (y / 2) (1 - a) = -1` — contradicting `+1 = -1`.
-/

namespace GoormaghtighH2YMod4Eq2

/-! ## 1. Repunit Preliminaries & Elementary Mod-3 Locks -/

/-- Repunit `1 + y + y^2 + ... + y^(n - 1)`. -/
def repunit (y n : ℕ) : ℕ :=
  ∑ i ∈ Finset.range n, y ^ i

private theorem repunit_mul_sub_one {y : ℕ} (hy : 1 ≤ y) :
    ∀ n : ℕ, (y - 1) * repunit y n + 1 = y ^ n
  | 0 => by simp [repunit]
  | n + 1 => by
    have ih := repunit_mul_sub_one hy n
    rw [repunit, Finset.sum_range_succ, ← repunit, mul_add, pow_succ]
    zify [hy] at ih ⊢
    linear_combination ih

theorem repunit_even_split {y t : ℕ} (hy : 2 ≤ y) :
    repunit y (2 * t) = repunit y t * (y ^ t + 1) := by
  have h1 := repunit_mul_sub_one (by omega : 1 ≤ y) (2 * t)
  have h2 := repunit_mul_sub_one (by omega : 1 ≤ y) t
  apply Nat.eq_of_mul_eq_mul_left (by omega : 0 < y - 1)
  zify [show 1 ≤ y by omega] at h1 h2 ⊢
  have hpow : (y : ℤ) ^ (2 * t) = ((y : ℤ) ^ t) ^ 2 := by rw [pow_mul', sq]
  linear_combination h1 - hpow - ((y : ℤ) ^ t + 1) * h2

theorem repunit_two_mul_eq_add_one_mul {y : ℕ} (hy : 2 ≤ y) (t : ℕ) :
    repunit y (2 * t) = (y + 1) * repunit (y ^ 2) t := by
  apply Nat.eq_of_mul_eq_mul_left (by omega : 0 < y - 1)
  have h1 := repunit_mul_sub_one (by omega : 1 ≤ y) (2 * t)
  have hy2 : 1 ≤ y ^ 2 := Nat.one_le_pow 2 y (by omega)
  have h2 := repunit_mul_sub_one hy2 t
  zify [show 1 ≤ y by omega, hy2] at h1 h2 ⊢
  have hpow : ((y : ℤ) ^ 2) ^ t = (y : ℤ) ^ (2 * t) := by rw [← pow_mul]
  linear_combination h1 - h2 - hpow

theorem repunit_coprime_add_one {y t : ℕ} (hy : 2 ≤ y) (heven : Even y) (ht : 1 ≤ t) :
    Nat.Coprime (y ^ t + 1) (repunit y t) := by
  rw [Nat.coprime_iff_gcd_eq_one]
  set d := Nat.gcd (y ^ t + 1) (repunit y t)
  have hd1 : d ∣ y ^ t + 1 := Nat.gcd_dvd_left _ _
  have hd2 : d ∣ repunit y t := Nat.gcd_dvd_right _ _
  have hrep := repunit_mul_sub_one (by omega : 1 ≤ y) t
  have hd_two : (d : ℤ) ∣ 2 := by
    have h1 : (d : ℤ) ∣ (y : ℤ) ^ t + 1 := Int.natCast_dvd_natCast.mpr hd1
    have h2 : (d : ℤ) ∣ ((y : ℤ) - 1) * (repunit y t : ℤ) :=
      dvd_mul_of_dvd_right (Int.natCast_dvd_natCast.mpr hd2) _
    have hsub := dvd_sub h1 h2
    have hz : ((y : ℤ) - 1) * (repunit y t : ℤ) + 1 = (y : ℤ) ^ t := by
      zify [show 1 ≤ y by omega] at hrep; exact hrep
    have htwo : ((y : ℤ) ^ t + 1) - ((y : ℤ) - 1) * (repunit y t : ℤ) = 2 := by
      linear_combination -hz
    rwa [htwo] at hsub
  have hd_two_nat : d ∣ 2 := Int.natCast_dvd_natCast.mp hd_two
  have hd_le : d ≤ 2 := Nat.le_of_dvd (by omega) hd_two_nat
  have hd_pos : 1 ≤ d := Nat.gcd_pos_of_pos_left _ (by positivity)
  by_cases hd2_eq : d = 2
  · exfalso
    rw [hd2_eq] at hd1
    obtain ⟨k, rfl⟩ := heven
    have hpow_even : 2 ∣ (k + k) ^ t := by
      obtain ⟨t', rfl⟩ : ∃ t', t = t' + 1 := ⟨t - 1, by omega⟩
      rw [pow_succ']
      exact dvd_mul_of_dvd_left ⟨k, by ring⟩ _
    obtain ⟨a, ha⟩ := hd1
    obtain ⟨b, hb⟩ := hpow_even
    omega
  · omega

private theorem prime_mod_three_eq_one_of_quad_root {q : ℕ} (hq : Nat.Prime q) (hq3 : q ≠ 3)
    (z : ZMod q) (hz : z ^ 2 + z + 1 = 0) : q % 3 = 1 := by
  have : Fact q.Prime := ⟨hq⟩
  have hz1 : z ≠ 1 := by
    intro h1
    rw [h1] at hz
    have h3 : q ∣ 3 := (ZMod.natCast_eq_zero_iff 3 q).mp (by push_cast; linear_combination hz)
    exact hq3 ((Nat.prime_dvd_prime_iff_eq hq (by norm_num)).mp h3)
  have hz3 : z ^ 3 = 1 := by
    have h : z ^ 3 - 1 = (z - 1) * (z ^ 2 + z + 1) := by ring
    rw [hz, mul_zero] at h
    linear_combination h
  set u : (ZMod q)ˣ := Units.mkOfMulEqOne z (-(z + 1)) (by linear_combination -hz)
  have hu_pow : u ^ 3 = 1 := by apply Units.ext; exact hz3
  have hu_ne : u ≠ 1 := by
    intro h1; apply hz1; have h2 : (u : ZMod q) = 1 := by rw [h1]; rfl
    exact h2
  have hord : orderOf u = 3 := by
    have hdvd3 : orderOf u ∣ 3 := orderOf_dvd_iff_pow_eq_one.mpr hu_pow
    have hne1 : orderOf u ≠ 1 := by rw [Ne, orderOf_eq_one_iff]; exact hu_ne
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
      push_cast at h; exact h
    exact prime_mod_three_eq_one_of_quad_root hq hq3 (x : ZMod q) hz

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

theorem y_mod_three_ne_one {x y t : ℕ} (hy : 2 ≤ y)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : y % 3 ≠ 1 := by
  intro h1
  have hdvd : y + 1 ∣ x ^ 2 + x + 1 := ⟨repunit (y ^ 2) t, by
    rw [hsol, repunit_two_mul_eq_add_one_mul hy t]⟩
  exact no_dvd_mod_three_eq_two_of_quad x (y + 1) hdvd (by omega)

theorem odd_t_of_y_mod_three_eq_two {x y t : ℕ} (hy : 2 ≤ y) (hmod : y % 3 = 2)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : Odd t := by
  by_contra hnot
  rw [Nat.not_odd_iff_even] at hnot
  obtain ⟨k, rfl⟩ := hnot
  have hdvd : y ^ (k + k) + 1 ∣ x ^ 2 + x + 1 := ⟨repunit y (k + k), by
    rw [hsol, repunit_even_split hy, mul_comm]⟩
  have hmod2 : (y ^ (k + k) + 1) % 3 = 2 := by
    have hpow : (y ^ (k + k)) % 3 = 1 := by
      have hsq : (y ^ 2) % 3 = 1 := by
        rw [pow_two, Nat.mul_mod, hmod]
      rw [show k + k = 2 * k by omega, pow_mul, Nat.pow_mod, hsq, one_pow]
      norm_num
    omega
  exact no_dvd_mod_three_eq_two_of_quad x (y ^ (k + k) + 1) hdvd hmod2

/-! ## 2. Concrete Eisenstein Ring `ℤ[ω]` (`ω^2 + ω + 1 = 0`) & Euclidean Bézout -/

/-- Element `u + v * ω` of the Eisenstein ring `ℤ[ω]` (`ω^2 + ω + 1 = 0`). -/
@[ext]
structure Eisen where
  u : ℤ
  v : ℤ
  deriving DecidableEq

namespace Eisen

instance : Zero Eisen := ⟨⟨0, 0⟩⟩
instance : One Eisen := ⟨⟨1, 0⟩⟩
instance : Add Eisen := ⟨fun a b => ⟨a.u + b.u, a.v + b.v⟩⟩
instance : Neg Eisen := ⟨fun a => ⟨-a.u, -a.v⟩⟩
instance : Mul Eisen :=
  ⟨fun a b => ⟨a.u * b.u - a.v * b.v, a.u * b.v + a.v * b.u - a.v * b.v⟩⟩

@[simp] theorem zero_u : (0 : Eisen).u = 0 := rfl
@[simp] theorem zero_v : (0 : Eisen).v = 0 := rfl
@[simp] theorem one_u : (1 : Eisen).u = 1 := rfl
@[simp] theorem one_v : (1 : Eisen).v = 0 := rfl
@[simp] theorem add_u (a b : Eisen) : (a + b).u = a.u + b.u := rfl
@[simp] theorem add_v (a b : Eisen) : (a + b).v = a.v + b.v := rfl
@[simp] theorem neg_u (a : Eisen) : (-a).u = -a.u := rfl
@[simp] theorem neg_v (a : Eisen) : (-a).v = -a.v := rfl
@[simp] theorem mul_u (a b : Eisen) : (a * b).u = a.u * b.u - a.v * b.v := rfl
@[simp] theorem mul_v (a b : Eisen) : (a * b).v = a.u * b.v + a.v * b.u - a.v * b.v := rfl

instance : CommRing Eisen :=
  CommRing.ofMinimalAxioms
    (add_assoc := fun a b c => by ext <;> simp <;> ring)
    (zero_add := fun a => by ext <;> simp)
    (neg_add_cancel := fun a => by ext <;> simp)
    (mul_assoc := fun a b c => by ext <;> simp <;> ring)
    (mul_comm := fun a b => by ext <;> simp <;> ring)
    (one_mul := fun a => by ext <;> simp)
    (left_distrib := fun a b c => by ext <;> simp <;> ring)

@[simp] theorem sub_u (a b : Eisen) : (a - b).u = a.u - b.u := by
  rw [sub_eq_add_neg]; simp; ring
@[simp] theorem sub_v (a b : Eisen) : (a - b).v = a.v - b.v := by
  rw [sub_eq_add_neg]; simp; ring

/-- Primitive cube root of unity `ω = ⟨0, 1⟩`. -/
def ω : Eisen := ⟨0, 1⟩

/-- Complex conjugation `conj(u + v * ω) = (u - v) - v * ω`. -/
def conj (z : Eisen) : Eisen := ⟨z.u - z.v, -z.v⟩

/-- Eisenstein norm `N(u + v * ω) = u^2 - u * v + v^2`. -/
def norm (z : Eisen) : ℤ := z.u ^ 2 - z.u * z.v + z.v ^ 2

/-- Natural-number cast into `Eisen`. -/
def ofInt (n : ℤ) : Eisen := ⟨n, 0⟩

@[simp] theorem ofInt_u (n : ℤ) : (ofInt n).u = n := rfl
@[simp] theorem ofInt_v (n : ℤ) : (ofInt n).v = 0 := rfl
@[simp] theorem conj_u (z : Eisen) : (conj z).u = z.u - z.v := rfl
@[simp] theorem conj_v (z : Eisen) : (conj z).v = -z.v := rfl

theorem ofInt_add (m n : ℤ) : ofInt (m + n) = ofInt m + ofInt n := by ext <;> simp
theorem ofInt_sub (m n : ℤ) : ofInt (m - n) = ofInt m - ofInt n := by ext <;> simp
theorem ofInt_mul (m n : ℤ) : ofInt (m * n) = ofInt m * ofInt n := by ext <;> simp
theorem ofInt_zero : ofInt 0 = 0 := rfl
theorem ofInt_one : ofInt 1 = 1 := rfl
theorem ofInt_pow (n : ℤ) (k : ℕ) : ofInt (n ^ k) = (ofInt n) ^ k := by
  induction k with
  | zero => simp [ofInt_one]
  | succ k ih => rw [pow_succ, pow_succ, ofInt_mul, ih]

theorem ω_sq_add_ω_add_one : ω ^ 2 + ω + 1 = 0 := by
  ext <;> simp [ω, sq]

theorem ω_cube : ω ^ 3 = 1 := by
  have h := ω_sq_add_ω_add_one
  linear_combination (ω - 1) * h

theorem conj_add (a b : Eisen) : conj (a + b) = conj a + conj b := by ext <;> simp <;> ring
theorem conj_sub (a b : Eisen) : conj (a - b) = conj a - conj b := by ext <;> simp <;> ring
theorem conj_mul (a b : Eisen) : conj (a * b) = conj a * conj b := by ext <;> simp <;> ring
theorem conj_ofInt (n : ℤ) : conj (ofInt n) = ofInt n := by ext <;> simp
theorem conj_ω : conj ω = ⟨-1, -1⟩ := by ext <;> simp [ω]
theorem conj_ω_eq_sq : conj ω = ω ^ 2 := by ext <;> simp [ω, sq]

theorem mul_conj (z : Eisen) : z * conj z = ofInt (norm z) := by
  ext <;> simp [norm] <;> ring

theorem norm_mul (a b : Eisen) : norm (a * b) = norm a * norm b := by
  dsimp [norm]; ring

theorem norm_ofInt (n : ℤ) : norm (ofInt n) = n ^ 2 := by
  dsimp [norm, ofInt]; ring

theorem norm_ω : norm ω = 1 := by decide

theorem norm_conj (z : Eisen) : norm (conj z) = norm z := by
  dsimp [norm, conj]; ring

theorem norm_nonneg (z : Eisen) : 0 ≤ norm z := by
  have h : 4 * norm z = (2 * z.u - z.v) ^ 2 + 3 * z.v ^ 2 := by dsimp [norm]; ring
  have hnn : 0 ≤ (2 * z.u - z.v) ^ 2 + 3 * z.v ^ 2 := by positivity
  linarith

theorem norm_eq_zero_iff (z : Eisen) : norm z = 0 ↔ z = 0 := by
  constructor
  · intro h
    have h4 : (2 * z.u - z.v) ^ 2 + 3 * z.v ^ 2 = 0 := by
      have : 4 * norm z = (2 * z.u - z.v) ^ 2 + 3 * z.v ^ 2 := by dsimp [norm]; ring
      linarith
    have hv0 : z.v = 0 := by
      have h1 : 0 ≤ (2 * z.u - z.v) ^ 2 := sq_nonneg _
      have h2 : 0 ≤ z.v ^ 2 := sq_nonneg _
      have hvsq : z.v ^ 2 = 0 := by linarith
      exact sq_eq_zero_iff.mp hvsq
    have hu0 : z.u = 0 := by
      rw [hv0] at h4
      have husq : (2 * z.u - 0) ^ 2 = 0 := by linarith
      have : 2 * z.u - 0 = 0 := sq_eq_zero_iff.mp husq
      omega
    ext <;> assumption
  · rintro rfl; decide

/-- Nearest integer division `round(p / n)` satisfying `|2 * (p - q * n)| ≤ n` for `n > 0`. -/
private theorem exists_nearest_quot (p n : ℤ) (hn : 0 < n) :
    ∃ q : ℤ, -n ≤ 2 * (p - q * n) ∧ 2 * (p - q * n) ≤ n := by
  set q := (2 * p + n) / (2 * n)
  have hdiv : 2 * n * q + (2 * p + n) % (2 * n) = 2 * p + n := Int.mul_ediv_add_emod (2 * p + n) (2 * n)
  have hid : 2 * (p - q * n) = (2 * p + n) % (2 * n) - n := by linarith
  refine ⟨q, ?_, ?_⟩
  · have hmod := Int.emod_nonneg (2 * p + n) (by omega : 2 * n ≠ 0)
    linarith
  · have hmod := Int.emod_lt_of_pos (2 * p + n) (by omega : 0 < 2 * n)
    linarith

/-- Euclidean division in `ℤ[ω]`: for `b ≠ 0`, `∃ q r, a = q * b + r ∧ norm r < norm b`. -/
theorem exists_euc_div (a b : Eisen) (hb : b ≠ 0) :
    ∃ q r : Eisen, a = q * b + r ∧ norm r < norm b := by
  set n := norm b
  have hn_pos : 0 < n := by
    have hnn := norm_nonneg b
    have hne : n ≠ 0 := fun h0 => hb ((norm_eq_zero_iff b).mp h0)
    omega
  set p := a * conj b
  obtain ⟨q1, hq1l, hq1u⟩ := exists_nearest_quot p.u n hn_pos
  obtain ⟨q2, hq2l, hq2u⟩ := exists_nearest_quot p.v n hn_pos
  set q : Eisen := ⟨q1, q2⟩
  set r : Eisen := a - q * b
  refine ⟨q, r, by dsimp [r]; ring, ?_⟩
  set r1 : ℤ := p.u - q1 * n
  set r2 : ℤ := p.v - q2 * n
  have hrb : r * conj b = ⟨r1, r2⟩ := by
    have h1 : (a - q * b) * conj b = a * conj b - q * (b * conj b) := by ring
    rw [show r = a - q * b from rfl, h1, mul_conj]
    ext <;> simp [p, q, r1, r2, n] <;> ring
  have hnorm_rb : norm r * n = norm ⟨r1, r2⟩ := by
    dsimp only [n]; rw [← norm_conj b, ← norm_mul, hrb]
  have h4r1 : (2 * r1) ^ 2 ≤ n ^ 2 := by
    have habs : |2 * r1| ≤ n := abs_le.mpr ⟨hq1l, hq1u⟩
    have := mul_le_mul habs habs (abs_nonneg _) hn_pos.le
    rw [← sq, ← sq, sq_abs] at this; exact this
  have h4r2 : (2 * r2) ^ 2 ≤ n ^ 2 := by
    have habs : |2 * r2| ≤ n := abs_le.mpr ⟨hq2l, hq2u⟩
    have := mul_le_mul habs habs (abs_nonneg _) hn_pos.le
    rw [← sq, ← sq, sq_abs] at this; exact this
  have h4r12 : -(2 * r1 * (2 * r2)) ≤ n ^ 2 := by
    have h1 : |2 * r1| ≤ n := abs_le.mpr ⟨hq1l, hq1u⟩
    have h2 : |2 * r2| ≤ n := abs_le.mpr ⟨hq2l, hq2u⟩
    have hprod : |2 * r1 * (2 * r2)| ≤ n ^ 2 := by
      rw [abs_mul, sq]; exact mul_le_mul h1 h2 (abs_nonneg _) hn_pos.le
    linarith [neg_abs_le (2 * r1 * (2 * r2))]
  have h4norm : 4 * norm ⟨r1, r2⟩ ≤ 3 * n ^ 2 := by
    have hid : 4 * norm ⟨r1, r2⟩ = (2 * r1) ^ 2 - (2 * r1) * (2 * r2) + (2 * r2) ^ 2 := by
      dsimp [norm]; ring
    linarith
  have hlt_mul : norm r * n < n * n := by
    have hn2 : 0 < n ^ 2 := by positivity
    rw [hnorm_rb]; linarith [sq n]
  exact lt_of_mul_lt_mul_right hlt_mul hn_pos.le

/-- Bézout's identity in `ℤ[ω]` by strong induction on `norm b`. -/
theorem bezout (a b : Eisen) : ∃ d s r : Eisen, d ∣ a ∧ d ∣ b ∧ d = s * a + r * b := by
  suffices h : ∀ k : ℕ, ∀ a b : Eisen, (norm b).toNat = k →
      ∃ d s r : Eisen, d ∣ a ∧ d ∣ b ∧ d = s * a + r * b from
    h (norm b).toNat a b rfl
  intro k
  induction k using Nat.strong_induction_on with
  | h k ih =>
    intro a b hk
    by_cases hb : b = 0
    · refine ⟨a, 1, 0, dvd_refl a, by rw [hb]; exact dvd_zero a, by ring⟩
    · obtain ⟨q, rem, hdiv, hlt⟩ := exists_euc_div a b hb
      have hrem_nn := norm_nonneg rem
      have hb_nn := norm_nonneg b
      have hlt_nat : (norm rem).toNat < k := by omega
      obtain ⟨d, s', r', hd_b, hd_rem, hd_eq⟩ := ih (norm rem).toNat hlt_nat b rem rfl
      refine ⟨d, r', s' - r' * q, ?_, hd_b, ?_⟩
      · rw [hdiv]; exact dvd_add (dvd_mul_of_dvd_right hd_b q) hd_rem
      · have hrem_eq : rem = a - q * b := by linear_combination -hdiv
        rw [hd_eq, hrem_eq]; ring

/-- Factorization `x - ω = α * γ` in `ℤ[ω]` with `norm α = y^t + 1` and `norm γ = repunit y t`. -/
theorem exists_eisen_factorization {x y t : ℕ} (hy : 2 ≤ y) (heven : Even y) (ht : 1 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) :
    ∃ α γ : Eisen, α * γ = ofInt (x : ℤ) - ω ∧
      norm α = (y : ℤ) ^ t + 1 ∧ norm γ = (repunit y t : ℤ) := by
  set A : ℕ := y ^ t + 1
  set B : ℕ := repunit y t
  have hsplit : x ^ 2 + x + 1 = A * B := by
    rw [hsol, repunit_even_split hy, mul_comm]
  have hcop : Nat.Coprime A B := repunit_coprime_add_one hy heven ht
  have hA_pos : 0 < A := by positivity
  obtain ⟨α, s, r, hα_x, hα_A, hα_bez⟩ := bezout (ofInt (x : ℤ) - ω) (ofInt (A : ℤ))
  have hnx : norm (ofInt (x : ℤ) - ω) = (A : ℤ) * (B : ℤ) := by
    have h1 : norm (ofInt (x : ℤ) - ω) = (x : ℤ) ^ 2 + (x : ℤ) + 1 := by
      dsimp [norm, ofInt, ω]; simp only [sub_u, sub_v]; ring
    rw [h1]; exact_mod_cast hsplit
  have h_dvd_AB : norm α ∣ (A : ℤ) * (B : ℤ) := by
    obtain ⟨γ, hγ⟩ := hα_x
    exact ⟨norm γ, by rw [← norm_mul, ← hγ, hnx]⟩
  have h_dvd_A2 : norm α ∣ (A : ℤ) * (A : ℤ) := by
    obtain ⟨c, hc⟩ := hα_A
    exact ⟨norm c, by rw [← norm_mul, ← hc, norm_ofInt, sq]⟩
  have h_A_dvd : (A : ℤ) ∣ norm α := by
    have hmul : α * conj α = ofInt (norm α) := mul_conj α
    have hexp : ofInt (norm α) =
        s * conj s * ofInt ((A : ℤ) * (B : ℤ)) +
        ofInt (A : ℤ) * (s * conj r * (ofInt (x : ℤ) - ω) +
          r * conj s * conj (ofInt (x : ℤ) - ω) + r * conj r * ofInt (A : ℤ)) := by
      rw [← hmul, hα_bez, conj_add, conj_mul, conj_mul, conj_ofInt]
      have hxw : (ofInt (x : ℤ) - ω) * conj (ofInt (x : ℤ) - ω) = ofInt ((A : ℤ) * (B : ℤ)) := by
        rw [mul_conj, hnx]
      linear_combination (s * conj s) * hxw
    set W : Eisen := s * conj s * ofInt (B : ℤ) +
        (s * conj r * (ofInt (x : ℤ) - ω) +
          r * conj s * conj (ofInt (x : ℤ) - ω) + r * conj r * ofInt (A : ℤ))
    have hW : ofInt (norm α) = ofInt (A : ℤ) * W := by
      rw [hexp, ofInt_mul]; dsimp [W]; ring
    have hu := congr_arg Eisen.u hW
    simp at hu
    exact ⟨W.u, hu⟩
  have h_dvd_A : norm α ∣ (A : ℤ) := by
    have hnn := norm_nonneg α
    set m : ℕ := (norm α).toNat
    have hm : (m : ℤ) = norm α := Int.toNat_of_nonneg hnn
    have hm_AB : m ∣ A * B := by
      rw [← Int.natCast_dvd_natCast, hm]; push_cast; exact h_dvd_AB
    have hm_AA : m ∣ A * A := by
      rw [← Int.natCast_dvd_natCast, hm]; push_cast; exact h_dvd_A2
    have hm_gcd : m ∣ Nat.gcd (A * A) (A * B) := Nat.dvd_gcd hm_AA hm_AB
    rw [Nat.gcd_mul_left, hcop.gcd_eq_one, mul_one] at hm_gcd
    rw [← hm]; exact Int.natCast_dvd_natCast.mpr hm_gcd
  have hnormα : norm α = (A : ℤ) := by
    have hnn := norm_nonneg α
    exact Int.dvd_antisymm hnn (by positivity) h_dvd_A h_A_dvd
  obtain ⟨γ, hγ⟩ := hα_x
  have hnormγ : norm γ = (B : ℤ) := by
    have h1 : (A : ℤ) * norm γ = (A : ℤ) * (B : ℤ) := by
      calc (A : ℤ) * norm γ = norm α * norm γ := by rw [hnormα]
        _ = norm (α * γ) := (norm_mul α γ).symm
        _ = norm (ofInt (x : ℤ) - ω) := by rw [← hγ]
        _ = (A : ℤ) * (B : ℤ) := hnx
    exact mul_left_cancel₀ (by dsimp [A]; positivity) h1
  exact ⟨α, γ, hγ.symm, by dsimp [A] at hnormα; push_cast at hnormα; exact hnormα, hnormγ⟩

end Eisen

/-! ## 3. Even-`ω` Associate `Z = a + b√(-3)`, Global Identity, and Mod-3 / Mod-16 Locks -/

/-- Exact norm of `Z = α^2 - (y - 1) * conj γ ^ 2` in `ℤ[ω]`. -/
theorem eisen_Z_norm {x y t : ℕ} {α γ : Eisen} (hy : 2 ≤ y)
    (hαγ : α * γ = Eisen.ofInt (x : ℤ) - Eisen.ω)
    (hα : Eisen.norm α = (y : ℤ) ^ t + 1)
    (hγ : Eisen.norm γ = (repunit y t : ℤ)) :
    Eisen.norm (α ^ 2 - Eisen.ofInt ((y : ℤ) - 1) * Eisen.conj γ ^ 2) = 3 * (y : ℤ) + 1 := by
  set Z := α ^ 2 - Eisen.ofInt ((y : ℤ) - 1) * Eisen.conj γ ^ 2
  have hmul : Z * Eisen.conj Z = Eisen.ofInt (Eisen.norm Z) := Eisen.mul_conj Z
  have hrep : ((y : ℤ) - 1) * (repunit y t : ℤ) = (y : ℤ) ^ t - 1 := by
    have h := repunit_mul_sub_one (by omega : 1 ≤ y) t
    zify [show 1 ≤ y by omega] at h; linarith
  have hαc : α * Eisen.conj α = Eisen.ofInt ((y : ℤ) ^ t + 1) := by
    rw [Eisen.mul_conj, hα]
  have hγc : Eisen.ofInt ((y : ℤ) - 1) * (γ * Eisen.conj γ) = Eisen.ofInt ((y : ℤ) ^ t - 1) := by
    rw [Eisen.mul_conj, hγ, ← Eisen.ofInt_mul, hrep]
  have hαγc : Eisen.conj α * Eisen.conj γ = Eisen.ofInt (x : ℤ) - Eisen.conj Eisen.ω := by
    rw [← Eisen.conj_mul, hαγ, Eisen.conj_sub, Eisen.conj_ofInt]
  have hgoorm : ((y : ℤ) - 1) * ((x : ℤ) ^ 2 + (x : ℤ) + 1) = ((y : ℤ) ^ t) ^ 2 - 1 := by
    have hnx : Eisen.norm (α * γ) = (x : ℤ) ^ 2 + (x : ℤ) + 1 := by
      rw [hαγ]; dsimp [Eisen.norm, Eisen.ofInt, Eisen.ω]; simp only [Eisen.sub_u, Eisen.sub_v]; ring
    rw [Eisen.norm_mul, hα, hγ] at hnx
    linear_combination -((y : ℤ) - 1) * hnx + ((y : ℤ) ^ t + 1) * hrep
  have htr : (Eisen.ofInt (x : ℤ) - Eisen.ω) ^ 2 + (Eisen.ofInt (x : ℤ) - Eisen.conj Eisen.ω) ^ 2 =
      Eisen.ofInt (2 * ((x : ℤ) ^ 2 + (x : ℤ) + 1) - 3) := by
    ext <;> simp [Eisen.ofInt, Eisen.ω, Eisen.conj, sq] <;> ring
  have hZmul : Z * Eisen.conj Z = Eisen.ofInt (3 * (y : ℤ) + 1) := by
    have hconjZ : Eisen.conj Z = Eisen.conj α ^ 2 - Eisen.ofInt ((y : ℤ) - 1) * γ ^ 2 := by
      dsimp only [Z]
      rw [Eisen.conj_sub, Eisen.conj_mul, Eisen.conj_ofInt, sq, sq, Eisen.conj_mul, Eisen.conj_mul]
      have hcc : Eisen.conj (Eisen.conj γ) = γ := by ext <;> simp [Eisen.conj] <;> ring
      rw [hcc, ← sq, ← sq]
    rw [hconjZ]
    dsimp only [Z]
    have h1 : (α ^ 2 - Eisen.ofInt ((y : ℤ) - 1) * Eisen.conj γ ^ 2) *
        (Eisen.conj α ^ 2 - Eisen.ofInt ((y : ℤ) - 1) * γ ^ 2) =
        (α * Eisen.conj α) ^ 2 + (Eisen.ofInt ((y : ℤ) - 1) * (γ * Eisen.conj γ)) ^ 2 -
        Eisen.ofInt ((y : ℤ) - 1) * ((α * γ) ^ 2 + (Eisen.conj α * Eisen.conj γ) ^ 2) := by ring
    rw [h1, hαc, hγc, hαγ, hαγc, htr]
    rw [← Eisen.ofInt_pow, ← Eisen.ofInt_pow, ← Eisen.ofInt_mul, ← Eisen.ofInt_add, ← Eisen.ofInt_sub]
    congr 1
    linear_combination -2 * hgoorm
  have hu := congr_arg Eisen.u (hmul.symm.trans hZmul)
  simpa using hu

/-- Global factorization identity in `ℤ[ω]`:
    `(y^t + 1)^2 * Z = α^2 * ((y^t + 1)^2 - (y - 1) * (x - conj ω)^2)`. -/
theorem eisen_global_identity {x y t : ℕ} {α γ : Eisen}
    (hαγ : α * γ = Eisen.ofInt (x : ℤ) - Eisen.ω)
    (hα : Eisen.norm α = (y : ℤ) ^ t + 1) :
    Eisen.ofInt ((y : ℤ) ^ t + 1) ^ 2 *
        (α ^ 2 - Eisen.ofInt ((y : ℤ) - 1) * Eisen.conj γ ^ 2) =
      α ^ 2 * (Eisen.ofInt ((y : ℤ) ^ t + 1) ^ 2 -
        Eisen.ofInt ((y : ℤ) - 1) * (Eisen.ofInt (x : ℤ) - Eisen.conj Eisen.ω) ^ 2) := by
  have h1 : Eisen.ofInt ((y : ℤ) ^ t + 1) * Eisen.conj γ =
      α * (Eisen.ofInt (x : ℤ) - Eisen.conj Eisen.ω) := by
    have hαc : α * Eisen.conj α = Eisen.ofInt ((y : ℤ) ^ t + 1) := by
      rw [Eisen.mul_conj, hα]
    have hαγc : Eisen.conj α * Eisen.conj γ = Eisen.ofInt (x : ℤ) - Eisen.conj Eisen.ω := by
      rw [← Eisen.conj_mul, hαγ, Eisen.conj_sub, Eisen.conj_ofInt]
    calc Eisen.ofInt ((y : ℤ) ^ t + 1) * Eisen.conj γ
        = (α * Eisen.conj α) * Eisen.conj γ := by rw [hαc]
      _ = α * (Eisen.conj α * Eisen.conj γ) := by ring
      _ = α * (Eisen.ofInt (x : ℤ) - Eisen.conj Eisen.ω) := by rw [hαγc]
  linear_combination -Eisen.ofInt ((y : ℤ) - 1) *
    (Eisen.ofInt ((y : ℤ) ^ t + 1) * Eisen.conj γ + α * (Eisen.ofInt (x : ℤ) - Eisen.conj Eisen.ω)) * h1

/-- Rotate `(α, γ)` by `(ω^j, ω^(3-j))` to make `Z.v` even when `y % 4 = 2`. -/
theorem exists_even_omega_associate {x y t : ℕ} {α₀ γ₀ : Eisen} (hy : 2 ≤ y) (hmod4 : y % 4 = 2)
    (hαγ₀ : α₀ * γ₀ = Eisen.ofInt (x : ℤ) - Eisen.ω)
    (hα₀ : Eisen.norm α₀ = (y : ℤ) ^ t + 1)
    (hγ₀ : Eisen.norm γ₀ = (repunit y t : ℤ)) :
    ∃ α γ : Eisen, ∃ a b : ℤ,
      α * γ = Eisen.ofInt (x : ℤ) - Eisen.ω ∧
      Eisen.norm α = (y : ℤ) ^ t + 1 ∧
      Eisen.norm γ = (repunit y t : ℤ) ∧
      α ^ 2 - Eisen.ofInt ((y : ℤ) - 1) * Eisen.conj γ ^ 2 = ⟨a + b, 2 * b⟩ := by
  set Z₀ := α₀ ^ 2 - Eisen.ofInt ((y : ℤ) - 1) * Eisen.conj γ₀ ^ 2
  have hnormZ₀ : Eisen.norm Z₀ = 3 * (y : ℤ) + 1 := eisen_Z_norm hy hαγ₀ hα₀ hγ₀
  have hnot_both_even : ¬ (Z₀.u % 2 = 0 ∧ Z₀.v % 2 = 0) := by
    rintro ⟨hu, hv⟩
    have h4 : (4 : ℤ) ∣ Eisen.norm Z₀ := by
      obtain ⟨u1, hu1⟩ : ∃ u1, Z₀.u = 2 * u1 := ⟨Z₀.u / 2, by omega⟩
      obtain ⟨v1, hv1⟩ : ∃ v1, Z₀.v = 2 * v1 := ⟨Z₀.v / 2, by omega⟩
      exact ⟨u1 ^ 2 - u1 * v1 + v1 ^ 2, by dsimp [Eisen.norm]; rw [hu1, hv1]; ring⟩
    rw [hnormZ₀] at h4
    omega
  have hrot : ∀ j : ℕ, ∃ α γ : Eisen,
      α * γ = Eisen.ofInt (x : ℤ) - Eisen.ω ∧
      Eisen.norm α = (y : ℤ) ^ t + 1 ∧
      Eisen.norm γ = (repunit y t : ℤ) ∧
      α ^ 2 - Eisen.ofInt ((y : ℤ) - 1) * Eisen.conj γ ^ 2 = Eisen.ω ^ (2 * j) * Z₀ := by
    intro j
    refine ⟨Eisen.ω ^ j * α₀, Eisen.ω ^ (2 * j) * γ₀, ?_, ?_, ?_, ?_⟩
    · have h3 : Eisen.ω ^ j * Eisen.ω ^ (2 * j) = 1 := by
        rw [← pow_add, show j + 2 * j = 3 * j by omega, pow_mul, Eisen.ω_cube, one_pow]
      calc (Eisen.ω ^ j * α₀) * (Eisen.ω ^ (2 * j) * γ₀)
          = (Eisen.ω ^ j * Eisen.ω ^ (2 * j)) * (α₀ * γ₀) := by ring
        _ = Eisen.ofInt (x : ℤ) - Eisen.ω := by rw [h3, one_mul, hαγ₀]
    · rw [Eisen.norm_mul, hα₀]
      have hωj : Eisen.norm (Eisen.ω ^ j) = 1 := by
        induction j with
        | zero => dsimp [Eisen.norm]; norm_num
        | succ k ih => rw [pow_succ, Eisen.norm_mul, ih, Eisen.norm_ω, one_mul]
      rw [hωj, one_mul]
    · rw [Eisen.norm_mul, hγ₀]
      have hω2j : Eisen.norm (Eisen.ω ^ (2 * j)) = 1 := by
        induction (2 * j) with
        | zero => dsimp [Eisen.norm]; norm_num
        | succ k ih => rw [pow_succ, Eisen.norm_mul, ih, Eisen.norm_ω, one_mul]
      rw [hω2j, one_mul]
    · have hcω : Eisen.conj (Eisen.ω ^ (2 * j)) = Eisen.ω ^ j := by
        induction j with
        | zero => ext <;> simp [Eisen.conj]
        | succ k ih =>
          rw [show 2 * (k + 1) = 2 * k + 2 by omega, pow_add, Eisen.conj_mul, ih,
              pow_two, Eisen.conj_mul, Eisen.conj_ω_eq_sq]
          have h4 : Eisen.ω ^ 2 * Eisen.ω ^ 2 = Eisen.ω := by
            linear_combination Eisen.ω * Eisen.ω_cube
          rw [h4, pow_succ]
      rw [Eisen.conj_mul, hcω, mul_pow, mul_pow, ← pow_mul, show j * 2 = 2 * j by omega]
      dsimp only [Z₀]; ring
  have hcase : Z₀.v % 2 = 0 ∨ (Eisen.ω ^ 2 * Z₀).v % 2 = 0 ∨ (Eisen.ω ^ 4 * Z₀).v % 2 = 0 := by
    have h1 : (Eisen.ω ^ 2 * Z₀).v = -Z₀.u := by
      simp [Eisen.ω, sq]
    have h2 : (Eisen.ω ^ 4 * Z₀).v = Z₀.u - Z₀.v := by
      have h4 : Eisen.ω ^ 4 = Eisen.ω := by
        rw [show (4 : ℕ) = 3 + 1 by rfl, pow_add, Eisen.ω_cube, one_mul, pow_one]
      rw [h4]; simp [Eisen.ω]
    rw [h1, h2]
    omega
  rcases hcase with hc0 | hc1 | hc2
  · obtain ⟨α, γ, h1, h2, h3, h4⟩ := hrot 0
    rw [mul_zero, pow_zero, one_mul] at h4
    exact ⟨α, γ, Z₀.u - Z₀.v / 2, Z₀.v / 2, h1, h2, h3, by
      rw [h4]; ext <;> simp <;> omega⟩
  · obtain ⟨α, γ, h1, h2, h3, h4⟩ := hrot 1
    rw [mul_one] at h4
    set Z1 := Eisen.ω ^ 2 * Z₀
    exact ⟨α, γ, Z1.u - Z1.v / 2, Z1.v / 2, h1, h2, h3, by
      rw [h4]; ext <;> simp <;> omega⟩
  · obtain ⟨α, γ, h1, h2, h3, h4⟩ := hrot 2
    set Z2 := Eisen.ω ^ 4 * Z₀
    exact ⟨α, γ, Z2.u - Z2.v / 2, Z2.v / 2, h1, h2, h3, by
      rw [h4]; ext <;> simp <;> omega⟩

/-- Mod-3 sign lock: `a % 3 = 2` (so `2 * (1 - a) % 3 = 1`). -/
theorem a_mod_three_eq_two {x y t : ℕ} {α γ : Eisen} {a b : ℤ}
    (hy : 2 ≤ y) (hsol : x ^ 2 + x + 1 = repunit y (2 * t))
    (hα : Eisen.norm α = (y : ℤ) ^ t + 1)
    (hγ : Eisen.norm γ = (repunit y t : ℤ))
    (hZ : α ^ 2 - Eisen.ofInt ((y : ℤ) - 1) * Eisen.conj γ ^ 2 = ⟨a + b, 2 * b⟩) :
    a % 3 = 2 := by
  have hZ_u : (α ^ 2 - Eisen.ofInt ((y : ℤ) - 1) * Eisen.conj γ ^ 2).u = a + b :=
    congr_arg Eisen.u hZ
  have hZ_v : (α ^ 2 - Eisen.ofInt ((y : ℤ) - 1) * Eisen.conj γ ^ 2).v = 2 * b :=
    congr_arg Eisen.v hZ
  have hmod3_dvd : ∀ z : Eisen, (3 : ℤ) ∣ ((z ^ 2).u + (z ^ 2).v) - Eisen.norm z := by
    intro z
    exact ⟨z.u * z.v - z.v ^ 2, by dsimp [Eisen.norm]; simp [sq]; ring⟩
  have hZsum_dvd : (3 : ℤ) ∣ ((a + b) + 2 * b) - (Eisen.norm α - ((y : ℤ) - 1) * Eisen.norm γ) := by
    have hlin : (a + b) + 2 * b =
        ((α ^ 2).u + (α ^ 2).v) - ((y : ℤ) - 1) * ((Eisen.conj γ ^ 2).u + (Eisen.conj γ ^ 2).v) := by
      rw [← hZ_u, ← hZ_v]; simp [Eisen.ofInt]; ring
    rw [hlin]
    have h1 := hmod3_dvd α
    have h2 := hmod3_dvd (Eisen.conj γ)
    rw [Eisen.norm_conj] at h2
    have hid : (((α ^ 2).u + (α ^ 2).v) -
        ((y : ℤ) - 1) * ((Eisen.conj γ ^ 2).u + (Eisen.conj γ ^ 2).v)) -
        (Eisen.norm α - ((y : ℤ) - 1) * Eisen.norm γ) =
        (((α ^ 2).u + (α ^ 2).v) - Eisen.norm α) -
        ((y : ℤ) - 1) * (((Eisen.conj γ ^ 2).u + (Eisen.conj γ ^ 2).v) - Eisen.norm γ) := by ring
    rw [hid]
    exact dvd_sub h1 (dvd_mul_of_dvd_right h2 _)
  have hrep : ((y : ℤ) - 1) * (repunit y t : ℤ) = (y : ℤ) ^ t - 1 := by
    have h := repunit_mul_sub_one (by omega : 1 ≤ y) t
    zify [show 1 ≤ y by omega] at h; linarith
  rw [hα, hγ, hrep] at hZsum_dvd
  obtain ⟨k, hk⟩ := hZsum_dvd
  omega

/-- Decidable mod-16 check: for `y % 16 ∈ {2, 6, 10, 14}` and `yt ∈ {4, 8, 0}` (`t ≥ 2`),
    every `(x, au, av)` satisfying `x^2 + x + 1 ≡ R_{2t}(y) (mod 16)` and
    `norm(au, av) ≡ yt + 1 (mod 16)` with even `Z.v` forces
    `2 * Z.u - Z.v ≡ 2 * (y / 2 - 3) (mod 16)`. -/
private def checkMod16All : Bool :=
  ([2, 6, 10, 14] : List ℕ).all fun y =>
    ([4, 8, 0] : List ℕ).all fun yt =>
      let y1 := (y + 15) % 16
      -- Find `R2t` mod 16 from `(y - 1) * R2t ≡ yt^2 - 1 (mod 16)`
      let yt2 := (yt * yt) % 16
      let yt1 := (yt + 1) % 16
      let yt1sq := (yt1 * yt1) % 16
      (List.range 16).all fun x =>
        if ((y1 * (x * x + x + 1)) % 16 != (yt2 + 15) % 16) then true
        else
          -- `x - conj ω = (x + 1, 1)`
          let xwu := (x + 1) % 16
          let xw2u := (xwu * xwu + 15) % 16
          let xw2v := (2 * xwu + 15) % 16
          let facu := (yt1sq + 16 - (y1 * xw2u) % 16) % 16
          let facv := (16 - (y1 * xw2v) % 16) % 16
          (List.range 16).all fun au =>
            (List.range 16).all fun av =>
              if ((au * au + 16 * 16 - au * av + av * av) % 16 != yt1) then true
              else
                let a2u := (au * au + 16 * 16 - av * av) % 16
                let a2v := (2 * au * av + 16 * 16 - av * av) % 16
                let rhsu := (a2u * facu + 16 * 16 - a2v * facv) % 16
                let rhsv := (a2u * facv + a2v * facu + 16 * 16 - a2v * facv) % 16
                -- `yt1sq * Z ≡ rhs (mod 16)`; since `yt1` is odd, `yt1sq ∈ {1, 9}` and `yt1sq * yt1sq ≡ 1 (mod 16)`!
                let zu := (yt1sq * rhsu) % 16
                let zv := (yt1sq * rhsv) % 16
                if (zv % 2 != 0) then true
                else
                  ((2 * zu + 16 - zv) % 16 == (y + 10) % 16)

private theorem checkMod16All_true : checkMod16All = true := by decide

/-- Exact 2-adic lock: for `y ≡ 2 (mod 4)` and `t ≥ 2`, `a ≡ y / 2 - 3 (mod 8)`. -/
theorem a_mod_eight_lock {x y t : ℕ} {α γ : Eisen} {a b : ℤ}
    (hy : 2 ≤ y) (hmod4 : y % 4 = 2) (ht : 2 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t))
    (hαγ : α * γ = Eisen.ofInt (x : ℤ) - Eisen.ω)
    (hα : Eisen.norm α = (y : ℤ) ^ t + 1)
    (hZ : α ^ 2 - Eisen.ofInt ((y : ℤ) - 1) * Eisen.conj γ ^ 2 = ⟨a + b, 2 * b⟩) :
    (1 - a) % 8 = (4 - ((y / 2 : ℕ) : ℤ)) % 8 := by
  have hcheck := checkMod16All_true
  dsimp only [checkMod16All] at hcheck
  rw [List.all_eq_true] at hcheck
  set y16 : ℕ := y % 16
  have hy16_mem : y16 ∈ ([2, 6, 10, 14] : List ℕ) := by
    have : y % 16 = 2 ∨ y % 16 = 6 ∨ y % 16 = 10 ∨ y % 16 = 14 := by omega
    rcases this with h | h | h | h <;> simp [y16, h]
  have hcheck_y := hcheck y16 hy16_mem
  rw [List.all_eq_true] at hcheck_y
  set yt16 : ℕ := (y ^ t) % 16
  have hyt16_mem : yt16 ∈ ([4, 8, 0] : List ℕ) := by
    have hy_even : 2 ∣ y := ⟨y / 2, by omega⟩
    by_cases ht2 : t = 2
    · subst ht2
      have : (y ^ 2) % 16 = 4 := by
        rw [pow_two, Nat.mul_mod]
        have : y % 16 = 2 ∨ y % 16 = 6 ∨ y % 16 = 10 ∨ y % 16 = 14 := by omega
        rcases this with h | h | h | h <;> simp [h]
      simp [yt16, this]
    · by_cases ht3 : t = 3
      · subst ht3
        have : (y ^ 3) % 16 = 8 := by
          rw [Nat.pow_mod]
          have : y % 16 = 2 ∨ y % 16 = 6 ∨ y % 16 = 10 ∨ y % 16 = 14 := by omega
          rcases this with h | h | h | h <;> simp [h]
        simp [yt16, this]
      · have ht4 : 4 ≤ t := by omega
        have h16 : 16 ∣ y ^ t := by
          have h2t : 2 ^ 4 ∣ y ^ t := dvd_trans (Nat.pow_dvd_pow 2 ht4) (pow_dvd_pow_of_dvd hy_even t)
          exact h2t
        simp [yt16, Nat.mod_eq_zero_of_dvd h16]
  have hcheck_yt := hcheck_y yt16 hyt16_mem
  rw [List.all_eq_true] at hcheck_yt
  set x16 : ℕ := x % 16
  have hx16_mem : x16 ∈ List.range 16 := List.mem_range.mpr (Nat.mod_lt x (by omega))
  have hcheck_x := hcheck_yt x16 hx16_mem
  have hgeom : (y - 1) * (x ^ 2 + x + 1) + 1 = y ^ (2 * t) := by
    rw [hsol]; exact repunit_mul_sub_one (by omega) (2 * t)
  have h16z : (16 : ZMod 16) = 0 := by decide
  have h15z : (15 : ZMod 16) = -1 := by decide
  have h256z : (256 : ZMod 16) = 0 := by decide
  have hz_y : (y : ZMod 16) = (y16 : ZMod 16) := by dsimp [y16]; rw [ZMod.natCast_mod]
  have hz_yt : ((y : ZMod 16) ^ t) = (yt16 : ZMod 16) := by
    dsimp [yt16]; rw [ZMod.natCast_mod]; push_cast; rfl
  have hz_x : (x : ZMod 16) = (x16 : ZMod 16) := by dsimp [x16]; rw [ZMod.natCast_mod]
  have to_mod16_nat : ∀ m n : ℕ, m < 16 → n < 16 → (m : ZMod 16) = (n : ZMod 16) → m = n := by
    intro m n hm hn heq
    have hd : ((16 : ℕ) : ℤ) ∣ (m : ℤ) - (n : ℤ) :=
      (ZMod.intCast_zmod_eq_zero_iff_dvd ((m : ℤ) - (n : ℤ)) 16).mp (by push_cast; rw [heq, sub_self])
    omega
  have hx_pass : ((y16 + 15) % 16 * (x16 * x16 + x16 + 1)) % 16 = (yt16 * yt16 % 16 + 15) % 16 := by
    apply to_mod16_nat _ _ (Nat.mod_lt _ (by omega)) (Nat.mod_lt _ (by omega))
    have hgz := congr_arg (Nat.cast (R := ZMod 16)) hgeom
    rw [Nat.cast_add, Nat.cast_mul, Nat.cast_sub (by omega : 1 ≤ y), Nat.cast_one, Nat.cast_pow,
        pow_mul', sq, hz_yt, hz_y] at hgz
    push_cast at hgz
    rw [hz_x] at hgz
    simp only [ZMod.natCast_mod, Nat.cast_add, Nat.cast_mul, Nat.cast_ofNat, Nat.cast_one, h15z]
    linear_combination hgz
  simp only [hx_pass, bne_self_eq_false, Bool.false_eq_true, ↓reduceIte] at hcheck_x
  rw [List.all_eq_true] at hcheck_x
  set au16 : ℕ := (α.u % 16).toNat
  set av16 : ℕ := (α.v % 16).toNat
  have hau_eq : (au16 : ℤ) = α.u % 16 := Int.toNat_of_nonneg (Int.emod_nonneg _ (by omega))
  have hav_eq : (av16 : ℤ) = α.v % 16 := Int.toNat_of_nonneg (Int.emod_nonneg _ (by omega))
  have hau_mem : au16 ∈ List.range 16 := List.mem_range.mpr (by
    have := Int.emod_lt_of_pos α.u (by omega : (0 : ℤ) < 16); omega)
  have hav_mem : av16 ∈ List.range 16 := List.mem_range.mpr (by
    have := Int.emod_lt_of_pos α.v (by omega : (0 : ℤ) < 16); omega)
  have hau16_lt : au16 < 16 := List.mem_range.mp hau_mem
  have hav16_lt : av16 < 16 := List.mem_range.mp hav_mem
  have hz_au : (α.u : ZMod 16) = (au16 : ZMod 16) := by
    rw [← Int.cast_natCast au16, hau_eq]; exact (ZMod.intCast_mod α.u 16).symm
  have hz_av : (α.v : ZMod 16) = (av16 : ZMod 16) := by
    rw [← Int.cast_natCast av16, hav_eq]; exact (ZMod.intCast_mod α.v 16).symm
  have hcheck_au := hcheck_x au16 hau_mem
  rw [List.all_eq_true] at hcheck_au
  have hcheck_av := hcheck_au av16 hav_mem
  have hnorm_pass : (au16 * au16 + 16 * 16 - au16 * av16 + av16 * av16) % 16 = (yt16 + 1) % 16 := by
    apply to_mod16_nat _ _ (Nat.mod_lt _ (by omega)) (Nat.mod_lt _ (by omega))
    have hle : au16 * av16 ≤ au16 * au16 + 16 * 16 := by
      have := Nat.mul_le_mul (by omega : au16 ≤ 16) (by omega : av16 ≤ 16); omega
    have hαz := congr_arg (Int.cast (R := ZMod 16)) hα
    dsimp [Eisen.norm] at hαz
    push_cast at hαz
    rw [hz_au, hz_av, hz_yt] at hαz
    simp only [ZMod.natCast_mod, Nat.cast_add, Nat.cast_sub hle, Nat.cast_mul, Nat.cast_ofNat,
      Nat.cast_one, h16z]
    linear_combination hαz
  simp only [hnorm_pass, bne_self_eq_false, Bool.false_eq_true, ↓reduceIte] at hcheck_av
  have hgid := eisen_global_identity hαγ hα
  rw [hZ] at hgid
  set yt1 : ℕ := (yt16 + 1) % 16
  set yt1sq : ℕ := (yt1 * yt1) % 16
  have hyt1sq_inv : (yt1sq * yt1sq) % 16 = 1 := by
    rcases (by simpa [yt16] using hyt16_mem : yt16 = 4 ∨ yt16 = 8 ∨ yt16 = 0) with h | h | h <;>
      simp [yt1sq, yt1, h]
  let zu : ℕ := (yt1sq * (((au16 * au16 + 16 * 16 - av16 * av16) % 16 *
          ((yt1sq + 16 - (y16 + 15) % 16 * (((x16 + 1) % 16 * ((x16 + 1) % 16) + 15) % 16) % 16) % 16) +
        16 * 16 -
        (2 * au16 * av16 + 16 * 16 - av16 * av16) % 16 *
          ((16 - (y16 + 15) % 16 * ((2 * ((x16 + 1) % 16) + 15) % 16) % 16) % 16)) % 16)) % 16
  let zv : ℕ := (yt1sq * (((au16 * au16 + 16 * 16 - av16 * av16) % 16 *
          ((16 - (y16 + 15) % 16 * ((2 * ((x16 + 1) % 16) + 15) % 16) % 16) % 16) +
        (2 * au16 * av16 + 16 * 16 - av16 * av16) % 16 *
          ((yt1sq + 16 - (y16 + 15) % 16 * (((x16 + 1) % 16 * ((x16 + 1) % 16) + 15) % 16) % 16) % 16) +
        16 * 16 -
        (2 * au16 * av16 + 16 * 16 - av16 * av16) % 16 *
          ((16 - (y16 + 15) % 16 * ((2 * ((x16 + 1) % 16) + 15) % 16) % 16) % 16)) % 16)) % 16
  have hcong_uv : ((a + b) % 16 : ℤ) = (zu : ℤ) ∧ ((2 * b) % 16 : ℤ) = (zv : ℤ) := by
    have hu_id := congr_arg Eisen.u hgid
    have hv_id := congr_arg Eisen.v hgid
    have hcast_u := congr_arg (Int.cast (R := ZMod 16)) hu_id
    have hcast_v := congr_arg (Int.cast (R := ZMod 16)) hv_id
    simp only [Eisen.mul_u, Eisen.mul_v, Eisen.sub_u, Eisen.sub_v, Eisen.ofInt_u, Eisen.ofInt_v,
      Eisen.conj_ω, sq] at hcast_u hcast_v
    push_cast at hcast_u hcast_v
    rw [hz_yt, hz_y, hz_x, hz_au, hz_av] at hcast_u hcast_v
    have hyt1sq_z : (yt1sq : ZMod 16) = ((yt16 : ZMod 16) + 1) * ((yt16 : ZMod 16) + 1) := by
      dsimp [yt1sq, yt1]; rw [ZMod.natCast_mod]; push_cast; rw [ZMod.natCast_mod]; push_cast; rfl
    have hinv_z : ((yt1sq : ZMod 16) * (((yt16 : ZMod 16) + 1) * ((yt16 : ZMod 16) + 1))) = 1 := by
      rw [← hyt1sq_z]
      have h1 : ((yt1sq * yt1sq : ℕ) : ZMod 16) = (1 : ZMod 16) := by
        rw [← ZMod.natCast_mod, hyt1sq_inv]; rfl
      simpa using h1
    have to_mod16 : ∀ (z : ℤ) (n : ℕ), n < 16 → (z : ZMod 16) = (n : ZMod 16) → z % 16 = (n : ℤ) := by
      intro z n hn heq
      have hd : ((16 : ℕ) : ℤ) ∣ z - n :=
        (ZMod.intCast_zmod_eq_zero_iff_dvd (z - n) 16).mp (by push_cast; rw [heq, sub_self])
      omega
    have hsub1 : av16 * av16 ≤ au16 * au16 + 16 * 16 := by
      have := Nat.mul_le_mul (by omega : av16 ≤ 16) (by omega : av16 ≤ 16); omega
    have hsub2 : av16 * av16 ≤ 2 * au16 * av16 + 16 * 16 := by
      have := Nat.mul_le_mul (by omega : av16 ≤ 16) (by omega : av16 ≤ 16); omega
    have hsub3 : (y16 + 15) % 16 * (((x16 + 1) % 16 * ((x16 + 1) % 16) + 15) % 16) % 16 ≤ yt1sq + 16 := by
      have := Nat.mod_lt ((y16 + 15) % 16 * (((x16 + 1) % 16 * ((x16 + 1) % 16) + 15) % 16)) (by omega : 0 < 16); omega
    have hsub4 : (y16 + 15) % 16 * ((2 * ((x16 + 1) % 16) + 15) % 16) % 16 ≤ 16 := by
      have := Nat.mod_lt ((y16 + 15) % 16 * ((2 * ((x16 + 1) % 16) + 15) % 16)) (by omega : 0 < 16); omega
    have hsub5 : (2 * au16 * av16 + 16 * 16 - av16 * av16) % 16 *
          ((16 - (y16 + 15) % 16 * ((2 * ((x16 + 1) % 16) + 15) % 16) % 16) % 16) ≤
        (au16 * au16 + 16 * 16 - av16 * av16) % 16 *
          ((yt1sq + 16 - (y16 + 15) % 16 * (((x16 + 1) % 16 * ((x16 + 1) % 16) + 15) % 16) % 16) % 16) + 16 * 16 := by
      have hA : (2 * au16 * av16 + 16 * 16 - av16 * av16) % 16 ≤ 16 := (Nat.mod_lt _ (by omega)).le
      have hB : (16 - (y16 + 15) % 16 * ((2 * ((x16 + 1) % 16) + 15) % 16) % 16) % 16 ≤ 16 := (Nat.mod_lt _ (by omega)).le
      have := Nat.mul_le_mul hA hB; omega
    have hsub6 : (2 * au16 * av16 + 16 * 16 - av16 * av16) % 16 *
          ((16 - (y16 + 15) % 16 * ((2 * ((x16 + 1) % 16) + 15) % 16) % 16) % 16) ≤
        (au16 * au16 + 16 * 16 - av16 * av16) % 16 *
          ((16 - (y16 + 15) % 16 * ((2 * ((x16 + 1) % 16) + 15) % 16) % 16) % 16) +
        (2 * au16 * av16 + 16 * 16 - av16 * av16) % 16 *
          ((yt1sq + 16 - (y16 + 15) % 16 * (((x16 + 1) % 16 * ((x16 + 1) % 16) + 15) % 16) % 16) % 16) + 16 * 16 := by
      have hA : (2 * au16 * av16 + 16 * 16 - av16 * av16) % 16 ≤ 16 := (Nat.mod_lt _ (by omega)).le
      have hB : (16 - (y16 + 15) % 16 * ((2 * ((x16 + 1) % 16) + 15) % 16) % 16) % 16 ≤ 16 := (Nat.mod_lt _ (by omega)).le
      have := Nat.mul_le_mul hA hB; omega
    have hzu_eq : ((a + b : ℤ) : ZMod 16) = (zu : ZMod 16) := by
      have hlhs : ((a + b : ℤ) : ZMod 16) = (yt1sq : ZMod 16) *
          ((((yt16 : ZMod 16) + 1) * ((yt16 : ZMod 16) + 1)) * ((a + b : ℤ) : ZMod 16)) := by
        rw [← mul_assoc, hinv_z, one_mul]
      rw [hlhs]
      dsimp only [zu]
      simp only [ZMod.natCast_mod, Nat.cast_mul, Nat.cast_add, Nat.cast_sub hsub5,
        Nat.cast_sub hsub1, Nat.cast_sub hsub2, Nat.cast_sub hsub3, Nat.cast_sub hsub4,
        Nat.cast_ofNat, Nat.cast_one, h16z, h15z, h256z, hyt1sq_z]
      push_cast
      linear_combination (((yt16 : ZMod 16) + 1) * ((yt16 : ZMod 16) + 1)) * hcast_u
    have hzv_eq : ((2 * b : ℤ) : ZMod 16) = (zv : ZMod 16) := by
      have hlhs : ((2 * b : ℤ) : ZMod 16) = (yt1sq : ZMod 16) *
          ((((yt16 : ZMod 16) + 1) * ((yt16 : ZMod 16) + 1)) * ((2 * b : ℤ) : ZMod 16)) := by
        rw [← mul_assoc, hinv_z, one_mul]
      rw [hlhs]
      dsimp only [zv]
      simp only [ZMod.natCast_mod, Nat.cast_mul, Nat.cast_add, Nat.cast_sub hsub6,
        Nat.cast_sub hsub1, Nat.cast_sub hsub2, Nat.cast_sub hsub3, Nat.cast_sub hsub4,
        Nat.cast_ofNat, Nat.cast_one, h16z, h15z, h256z, hyt1sq_z]
      push_cast
      linear_combination (((yt16 : ZMod 16) + 1) * ((yt16 : ZMod 16) + 1)) * hcast_v
    exact ⟨to_mod16 (a + b) zu (Nat.mod_lt _ (by omega)) hzu_eq,
      to_mod16 (2 * b) zv (Nat.mod_lt _ (by omega)) hzv_eq⟩
  obtain ⟨hzu_m, hzv_m⟩ := hcong_uv
  have hzv_even : zv % 2 = 0 := by omega
  have hcheck_final : ((2 * zu + 16 - zv) % 16 == (y16 + 10) % 16) = true := by
    have : (if (zv % 2 != 0) then true else ((2 * zu + 16 - zv) % 16 == (y16 + 10) % 16)) = true :=
      hcheck_av
    simpa [hzv_even] using this
  rw [beq_iff_eq] at hcheck_final
  have hzv_lt : zv < 16 := Nat.mod_lt _ (by omega)
  have h2a : (2 * a) % 16 = ((y16 + 10) % 16 : ℤ) := by
    have h2 : (2 * (zu : ℤ) + 16 - (zv : ℤ)) % 16 = ((y16 + 10) % 16 : ℤ) := by
      have : (((2 * zu + 16 - zv) % 16 : ℕ) : ℤ) = (((y16 + 10) % 16 : ℕ) : ℤ) := by
        exact_mod_cast hcheck_final
      zify [show zv ≤ 2 * zu + 16 by omega] at this
      exact this
    omega
  dsimp only [y16] at h2a
  omega

/-! ## 4. Odd-Prime Hilbert Symbol & Global Reciprocity via `jacobiSym` -/

/-- Tame odd-prime Hilbert symbol `(x, y)_p` for odd prime `p`. -/
def hilbertOdd (p : ℕ) (x y : ℤ) : ℤ :=
  let a := x.natAbs.factorization p
  let b := y.natAbs.factorization p
  let x0 := x / (p : ℤ) ^ a
  let y0 := y / (p : ℤ) ^ b
  (-1 : ℤ) ^ (a * b * (p / 2)) * (jacobiSym y0 p) ^ a * (jacobiSym x0 p) ^ b

/-- Product of `hilbertOdd p x y` over all odd primes dividing `x` or `y`. -/
def hilbertProdOdd (x y : ℤ) : ℤ :=
  ∏ p ∈ (x.natAbs.primeFactors ∪ y.natAbs.primeFactors).erase 2, hilbertOdd p x y

private theorem factor_div_exact {p : ℕ} {x : ℤ} :
    (p : ℤ) ^ (x.natAbs.factorization p) ∣ x := by
  have h : p ^ (x.natAbs.factorization p) ∣ x.natAbs := Nat.ordProj_dvd x.natAbs p
  exact Int.dvd_natAbs.mp (Int.natCast_dvd_natCast.mpr h)

private theorem not_dvd_div_factor {p : ℕ} (hp : Nat.Prime p) {x : ℤ} (hx : x ≠ 0) :
    ¬ ((p : ℤ) ∣ x / (p : ℤ) ^ (x.natAbs.factorization p)) := by
  set a := x.natAbs.factorization p
  intro hdvd
  have hmul : (p : ℤ) ^ (a + 1) ∣ x := by
    have hex : (p : ℤ) ^ a * (x / (p : ℤ) ^ a) = x := Int.mul_ediv_cancel' factor_div_exact
    obtain ⟨k, hk⟩ := hdvd
    exact ⟨k, by rw [← hex, hk, pow_succ]; ring⟩
  have hnat : p ^ (a + 1) ∣ x.natAbs := Int.natCast_dvd_natCast.mp (Int.dvd_natAbs.mpr hmul)
  have hle : a + 1 ≤ x.natAbs.factorization p :=
    (hp.pow_dvd_iff_le_factorization (Int.natAbs_ne_zero.mpr hx)).mp hnat
  omega

private theorem hilbertOdd_eq_one_of_not_dvd {p : ℕ} {x y : ℤ}
    (hx : x.natAbs.factorization p = 0) (hy : y.natAbs.factorization p = 0) :
    hilbertOdd p x y = 1 := by
  simp [hilbertOdd, hx, hy]

private theorem hilbertOdd_comm (p : ℕ) (x y : ℤ) : hilbertOdd p x y = hilbertOdd p y x := by
  dsimp only [hilbertOdd]
  rw [mul_comm (x.natAbs.factorization p) (y.natAbs.factorization p)]
  ring

private theorem hilbertOdd_mul_left {p : ℕ} (hp : Nat.Prime p) {x₁ x₂ y : ℤ}
    (hx₁ : x₁ ≠ 0) (hx₂ : x₂ ≠ 0) :
    hilbertOdd p (x₁ * x₂) y = hilbertOdd p x₁ y * hilbertOdd p x₂ y := by
  dsimp only [hilbertOdd]
  have hfac : (x₁ * x₂).natAbs.factorization p =
      x₁.natAbs.factorization p + x₂.natAbs.factorization p := by
    rw [Int.natAbs_mul, Nat.factorization_mul (Int.natAbs_ne_zero.mpr hx₁)
      (Int.natAbs_ne_zero.mpr hx₂), Finsupp.add_apply]
  set a₁ := x₁.natAbs.factorization p
  set a₂ := x₂.natAbs.factorization p
  set b := y.natAbs.factorization p
  have hdiv : (x₁ * x₂) / (p : ℤ) ^ (a₁ + a₂) = (x₁ / (p : ℤ) ^ a₁) * (x₂ / (p : ℤ) ^ a₂) := by
    have h1 : (p : ℤ) ^ a₁ * (x₁ / (p : ℤ) ^ a₁) = x₁ := Int.mul_ediv_cancel' factor_div_exact
    have h2 : (p : ℤ) ^ a₂ * (x₂ / (p : ℤ) ^ a₂) = x₂ := Int.mul_ediv_cancel' factor_div_exact
    have h12 : (p : ℤ) ^ (a₁ + a₂) * ((x₁ / (p : ℤ) ^ a₁) * (x₂ / (p : ℤ) ^ a₂)) = x₁ * x₂ := by
      rw [pow_add]; linear_combination (p : ℤ) ^ a₂ * (x₂ / (p : ℤ) ^ a₂) * h1 + x₁ * h2
    have hpos : (p : ℤ) ^ (a₁ + a₂) ≠ 0 := pow_ne_zero _ (by exact_mod_cast hp.ne_zero)
    rw [← h12, Int.mul_ediv_cancel_left _ hpos]
  rw [hfac, hdiv, jacobiSym.mul_left, mul_pow, pow_add, add_mul, add_mul, pow_add]
  ring

private theorem hilbertOdd_mul_right {p : ℕ} (hp : Nat.Prime p) {x y₁ y₂ : ℤ}
    (hy₁ : y₁ ≠ 0) (hy₂ : y₂ ≠ 0) :
    hilbertOdd p x (y₁ * y₂) = hilbertOdd p x y₁ * hilbertOdd p x y₂ := by
  rw [hilbertOdd_comm, hilbertOdd_mul_left hp hy₁ hy₂, hilbertOdd_comm p y₁ x, hilbertOdd_comm p y₂ x]

private theorem hilbertProdOdd_eq_prod_of_superset {x y : ℤ} (hx : x ≠ 0) (hy : y ≠ 0)
    (S : Finset ℕ) (h2 : 2 ∉ S)
    (hsub : (x.natAbs.primeFactors ∪ y.natAbs.primeFactors).erase 2 ⊆ S) :
    hilbertProdOdd x y = ∏ p ∈ S, hilbertOdd p x y := by
  unfold hilbertProdOdd
  apply Finset.prod_subset hsub
  intro p hpS hp_not
  have hp2 : p ≠ 2 := fun h => h2 (h ▸ hpS)
  have hx0 : x.natAbs.factorization p = 0 := by
    by_contra hne
    have hmem : p ∈ x.natAbs.primeFactors := by
      rw [← Nat.support_factorization]
      exact Finsupp.mem_support_iff.mpr hne
    exact hp_not (Finset.mem_erase.mpr ⟨hp2, Finset.mem_union_left _ hmem⟩)
  have hy0 : y.natAbs.factorization p = 0 := by
    by_contra hne
    have hmem : p ∈ y.natAbs.primeFactors := by
      rw [← Nat.support_factorization]
      exact Finsupp.mem_support_iff.mpr hne
    exact hp_not (Finset.mem_erase.mpr ⟨hp2, Finset.mem_union_right _ hmem⟩)
  exact hilbertOdd_eq_one_of_not_dvd hx0 hy0

private theorem hilbertProdOdd_comm (x y : ℤ) : hilbertProdOdd x y = hilbertProdOdd y x := by
  unfold hilbertProdOdd
  rw [Finset.union_comm]
  exact Finset.prod_congr rfl fun p _ => hilbertOdd_comm p x y

private theorem hilbertProdOdd_mul_left {x₁ x₂ y : ℤ} (hx₁ : x₁ ≠ 0) (hx₂ : x₂ ≠ 0) (hy : y ≠ 0) :
    hilbertProdOdd (x₁ * x₂) y = hilbertProdOdd x₁ y * hilbertProdOdd x₂ y := by
  set S := (x₁.natAbs.primeFactors ∪ x₂.natAbs.primeFactors ∪ y.natAbs.primeFactors).erase 2
  have h2 : 2 ∉ S := Finset.notMem_erase 2 _
  have hsub1 : (x₁.natAbs.primeFactors ∪ y.natAbs.primeFactors).erase 2 ⊆ S := by
    intro p hp
    rw [Finset.mem_erase] at hp ⊢
    refine ⟨hp.1, ?_⟩
    rcases Finset.mem_union.mp hp.2 with h | h
    · exact Finset.mem_union_left _ (Finset.mem_union_left _ h)
    · exact Finset.mem_union_right _ h
  have hsub2 : (x₂.natAbs.primeFactors ∪ y.natAbs.primeFactors).erase 2 ⊆ S := by
    intro p hp
    rw [Finset.mem_erase] at hp ⊢
    refine ⟨hp.1, ?_⟩
    rcases Finset.mem_union.mp hp.2 with h | h
    · exact Finset.mem_union_left _ (Finset.mem_union_right _ h)
    · exact Finset.mem_union_right _ h
  have hsub12 : ((x₁ * x₂).natAbs.primeFactors ∪ y.natAbs.primeFactors).erase 2 ⊆ S := by
    intro p hp
    rw [Finset.mem_erase] at hp ⊢
    refine ⟨hp.1, ?_⟩
    rcases Finset.mem_union.mp hp.2 with h | h
    · rw [Int.natAbs_mul, Nat.primeFactors_mul (Int.natAbs_ne_zero.mpr hx₁)
        (Int.natAbs_ne_zero.mpr hx₂)] at h
      exact Finset.mem_union_left _ h
    · exact Finset.mem_union_right _ h
  rw [hilbertProdOdd_eq_prod_of_superset (mul_ne_zero hx₁ hx₂) hy S h2 hsub12,
      hilbertProdOdd_eq_prod_of_superset hx₁ hy S h2 hsub1,
      hilbertProdOdd_eq_prod_of_superset hx₂ hy S h2 hsub2,
      ← Finset.prod_mul_distrib]
  apply Finset.prod_congr rfl
  intro p hp
  have hp_mem := (Finset.mem_erase.mp hp).2
  have hp_prime : Nat.Prime p := by
    rcases Finset.mem_union.mp hp_mem with h | h
    · rcases Finset.mem_union.mp h with h1 | h2
      · exact Nat.prime_of_mem_primeFactors h1
      · exact Nat.prime_of_mem_primeFactors h2
    · exact Nat.prime_of_mem_primeFactors h
  exact hilbertOdd_mul_left hp_prime hx₁ hx₂

private theorem hilbertProdOdd_mul_right {x y₁ y₂ : ℤ} (hx : x ≠ 0) (hy₁ : y₁ ≠ 0) (hy₂ : y₂ ≠ 0) :
    hilbertProdOdd x (y₁ * y₂) = hilbertProdOdd x y₁ * hilbertProdOdd x y₂ := by
  rw [hilbertProdOdd_comm, hilbertProdOdd_mul_left hy₁ hy₂ hx,
      hilbertProdOdd_comm y₁ x, hilbertProdOdd_comm y₂ x]

private theorem hilbertProdOdd_one_left (y : ℤ) : hilbertProdOdd 1 y = 1 := by
  unfold hilbertProdOdd
  apply Finset.prod_eq_one
  intro p _
  dsimp only [hilbertOdd]
  have h1 : (1 : ℤ).natAbs.factorization p = 0 := by simp
  rw [h1]; simp only [pow_zero, Int.ediv_one, zero_mul, one_mul, jacobiSym.one_left, one_pow]

private theorem hilbertProdOdd_two_two : hilbertProdOdd 2 2 = 1 := by
  unfold hilbertProdOdd
  have h : ((2 : ℤ).natAbs.primeFactors ∪ (2 : ℤ).natAbs.primeFactors).erase 2 = ∅ := by
    have h2 : (2 : ℕ).primeFactors = {2} := Nat.Prime.primeFactors Nat.prime_two
    simp [h2]
  rw [h, Finset.prod_empty]

private theorem hilbertProdOdd_two_neg_one : hilbertProdOdd 2 (-1) = 1 := by
  unfold hilbertProdOdd
  have h : ((2 : ℤ).natAbs.primeFactors ∪ (-1 : ℤ).natAbs.primeFactors).erase 2 = ∅ := by
    have h2 : (2 : ℕ).primeFactors = {2} := Nat.Prime.primeFactors Nat.prime_two
    simp [h2]
  rw [h, Finset.prod_empty]

private theorem hilbertProdOdd_neg_one_prime {q : ℕ} (hq : Nat.Prime q) (hq2 : q ≠ 2) :
    hilbertProdOdd (-1) (q : ℤ) = (-1 : ℤ) ^ (q / 2) := by
  have hS : ((-1 : ℤ).natAbs.primeFactors ∪ (q : ℤ).natAbs.primeFactors).erase 2 = {q} := by
    have hqpf : q.primeFactors = {q} := hq.primeFactors
    simp [hqpf, Ne.symm hq2]
  unfold hilbertProdOdd
  rw [hS, Finset.prod_singleton]
  dsimp only [hilbertOdd]
  have h1 : (-1 : ℤ).natAbs.factorization q = 0 := by simp
  have hqfac : (q : ℤ).natAbs.factorization q = 1 := by simpa using hq.factorization_self
  rw [h1, hqfac]
  simp only [pow_zero, pow_one, Int.ediv_one, zero_mul, one_mul]
  rw [jacobiSym.at_neg_one (hq.odd_of_ne_two hq2)]
  have hodd : q % 2 = 1 := Nat.odd_iff.mp (hq.odd_of_ne_two hq2)
  have h4 : q % 4 = 1 ∨ q % 4 = 3 := by omega
  rcases h4 with h | h
  · rw [ZMod.χ₄_nat_one_mod_four h]
    have hev : Even (q / 2) := ⟨q / 4, by omega⟩
    exact hev.neg_one_pow.symm
  · rw [ZMod.χ₄_nat_three_mod_four h]
    have hodd' : Odd (q / 2) := ⟨q / 4, by omega⟩
    exact hodd'.neg_one_pow.symm

private theorem hilbertProdOdd_two_prime {q : ℕ} (hq : Nat.Prime q) (hq2 : q ≠ 2) :
    hilbertProdOdd 2 (q : ℤ) = ZMod.χ₈ q := by
  have hS : ((2 : ℤ).natAbs.primeFactors ∪ (q : ℤ).natAbs.primeFactors).erase 2 = {q} := by
    have h2a : (2 : ℤ).natAbs = 2 := rfl
    have h2pf : (2 : ℕ).primeFactors = {2} := Nat.Prime.primeFactors Nat.prime_two
    have hqpf : q.primeFactors = {q} := hq.primeFactors
    rw [h2a]
    ext p
    simp only [Finset.mem_erase, Finset.mem_union, Int.natAbs_natCast, h2pf, hqpf,
      Finset.mem_singleton]
    constructor
    · rintro ⟨hp2, rfl | rfl⟩
      · exact absurd rfl hp2
      · rfl
    · rintro rfl; exact ⟨hq2, Or.inr rfl⟩
  unfold hilbertProdOdd
  rw [hS, Finset.prod_singleton]
  dsimp only [hilbertOdd]
  have h2fac : (2 : ℤ).natAbs.factorization q = 0 := by
    have : (2 : ℕ).factorization q = 0 := Nat.factorization_eq_zero_of_not_dvd (by
      intro hd; have := Nat.le_of_dvd (by omega) hd; have := hq.two_le; omega)
    simpa using this
  have hqfac : (q : ℤ).natAbs.factorization q = 1 := by simpa using hq.factorization_self
  rw [h2fac, hqfac]
  simp only [pow_zero, pow_one, Int.ediv_one, zero_mul, one_mul]
  rw [jacobiSym.at_two (hq.odd_of_ne_two hq2)]

private theorem hilbertProdOdd_prime_prime {q r : ℕ} (hq : Nat.Prime q) (hq2 : q ≠ 2)
    (hr : Nat.Prime r) (hr2 : r ≠ 2) :
    hilbertProdOdd (q : ℤ) (r : ℤ) = (-1 : ℤ) ^ ((q / 2) * (r / 2)) := by
  by_cases hqr : q = r
  · subst hqr
    have hS : ((q : ℤ).natAbs.primeFactors ∪ (q : ℤ).natAbs.primeFactors).erase 2 = {q} := by
      simp [hq.primeFactors, Ne.symm hq2]
    unfold hilbertProdOdd
    rw [hS, Finset.prod_singleton]
    dsimp only [hilbertOdd]
    have hqf : (q : ℤ).natAbs.factorization q = 1 := by simpa using hq.factorization_self
    rw [hqf]
    simp only [pow_one, one_mul]
    rw [Int.ediv_self (by exact_mod_cast hq.ne_zero), jacobiSym.one_left, mul_one, mul_one]
    rcases Nat.even_or_odd (q / 2) with ⟨k, hk⟩ | ⟨k, hk⟩
    · have h1 : Even (q / 2) := ⟨k, hk⟩
      have h2 : Even ((q / 2) * (q / 2)) := ⟨2 * k * k, by rw [hk]; ring⟩
      rw [h1.neg_one_pow, h2.neg_one_pow]
    · have h1 : Odd (q / 2) := ⟨k, hk⟩
      have h2 : Odd ((q / 2) * (q / 2)) := ⟨2 * k * k + 2 * k, by rw [hk]; ring⟩
      rw [h1.neg_one_pow, h2.neg_one_pow]
  · have hS : ((q : ℤ).natAbs.primeFactors ∪ (r : ℤ).natAbs.primeFactors).erase 2 = {q, r} := by
      ext p
      simp only [Finset.mem_erase, Finset.mem_union, Int.natAbs_natCast, hq.primeFactors,
        hr.primeFactors, Finset.mem_singleton, Finset.mem_insert]
      constructor
      · rintro ⟨_, h⟩; exact h
      · rintro (rfl | rfl)
        · exact ⟨hq2, Or.inl rfl⟩
        · exact ⟨hr2, Or.inr rfl⟩
    unfold hilbertProdOdd
    rw [hS, Finset.prod_pair hqr]
    dsimp only [hilbertOdd]
    have hqq : (q : ℤ).natAbs.factorization q = 1 := by simpa using hq.factorization_self
    have hrr : (r : ℤ).natAbs.factorization r = 1 := by simpa using hr.factorization_self
    have hqr0 : (q : ℤ).natAbs.factorization r = 0 := by
      have : q.factorization r = 0 := Nat.factorization_eq_zero_of_not_dvd fun hd =>
        hqr ((Nat.prime_dvd_prime_iff_eq hr hq).mp hd).symm
      simpa using this
    have hrq0 : (r : ℤ).natAbs.factorization q = 0 := by
      have : r.factorization q = 0 := Nat.factorization_eq_zero_of_not_dvd fun hd =>
        hqr ((Nat.prime_dvd_prime_iff_eq hq hr).mp hd)
      simpa using this
    rw [hqq, hrr, hqr0, hrq0]
    simp only [mul_zero, zero_mul, pow_zero, pow_one, Int.ediv_one, one_mul, mul_one]
    have hrec := jacobiSym.quadratic_reciprocity (hq.odd_of_ne_two hq2) (hr.odd_of_ne_two hr2)
    have hsq : jacobiSym (r : ℤ) q ^ 2 = 1 := by
      apply jacobiSym.sq_one
      have hcop : Nat.Coprime r q := (hr.coprime_iff_not_dvd.mpr fun hd =>
        hqr ((Nat.prime_dvd_prime_iff_eq hr hq).mp hd).symm)
      exact_mod_cast hcop.gcd_eq_one
    rw [hrec]
    calc jacobiSym (r : ℤ) q * ((-1) ^ (q / 2 * (r / 2)) * jacobiSym (r : ℤ) q)
        = (-1) ^ (q / 2 * (r / 2)) * jacobiSym (r : ℤ) q ^ 2 := by ring
      _ = (-1) ^ (q / 2 * (r / 2)) := by rw [hsq, mul_one]

private theorem neg_one_pow_div_two_mul {a b : ℕ} (ha : Odd a) (hb : Odd b) :
    (-1 : ℤ) ^ ((a * b) / 2) = (-1 : ℤ) ^ (a / 2) * (-1 : ℤ) ^ (b / 2) := by
  obtain ⟨k, rfl⟩ := ha
  obtain ⟨m, rfl⟩ := hb
  have h1 : (2 * k + 1) / 2 = k := by omega
  have h2 : (2 * m + 1) / 2 = m := by omega
  have h3 : ((2 * k + 1) * (2 * m + 1)) / 2 = 2 * k * m + k + m := by
    have : (2 * k + 1) * (2 * m + 1) = 2 * (2 * k * m + k + m) + 1 := by ring
    omega
  rw [h1, h2, h3, ← pow_add, show 2 * k * m + k + m = 2 * (k * m) + (k + m) by ring,
      pow_add, pow_mul, neg_one_sq, one_pow, one_mul]

private theorem chi8_mul_nat (a b : ℕ) :
    ZMod.χ₈ ((a * b : ℕ) : ZMod 8) = ZMod.χ₈ a * ZMod.χ₈ b := by
  rw [Nat.cast_mul, map_mul]

private theorem hilbertProdOdd_neg_one_odd {u : ℕ} (hu_pos : 0 < u) (hu_odd : Odd u) :
    hilbertProdOdd (-1) (u : ℤ) = (-1 : ℤ) ^ (u / 2) := by
  induction u using Nat.strong_induction_on with
  | h u ih =>
    by_cases hu1 : u = 1
    · subst hu1; rw [Nat.cast_one, hilbertProdOdd_comm, hilbertProdOdd_one_left]; norm_num
    · set p := Nat.minFac u
      have hp : Nat.Prime p := Nat.minFac_prime hu1
      obtain ⟨v, hv⟩ := Nat.minFac_dvd u
      have hp2 : p ≠ 2 := by
        intro h2; dsimp only [p] at h2; rw [h2] at hv; obtain ⟨k, hk⟩ := hu_odd; omega
      have hv_pos : 0 < v := by
        rcases Nat.eq_zero_or_pos v with rfl | hpos
        · rw [mul_zero] at hv; omega
        · exact hpos
      have hv_odd : Odd v := by
        rw [hv] at hu_odd; exact (Nat.odd_mul.mp hu_odd).2
      have hv_lt : v < u := by
        rw [hv]; calc v = 1 * v := (one_mul v).symm
          _ < p * v := Nat.mul_lt_mul_of_pos_right hp.one_lt hv_pos
      have hu_z : (u : ℤ) = (p : ℤ) * (v : ℤ) := by exact_mod_cast hv
      rw [hu_z, hilbertProdOdd_mul_right (by norm_num) (by exact_mod_cast hp.ne_zero)
          (by exact_mod_cast hv_pos.ne'),
          hilbertProdOdd_neg_one_prime hp hp2, ih v hv_lt hv_pos hv_odd,
          hv, neg_one_pow_div_two_mul (hp.odd_of_ne_two hp2) hv_odd]

private theorem hilbertProdOdd_two_odd {u : ℕ} (hu_pos : 0 < u) (hu_odd : Odd u) :
    hilbertProdOdd 2 (u : ℤ) = ZMod.χ₈ u := by
  induction u using Nat.strong_induction_on with
  | h u ih =>
    by_cases hu1 : u = 1
    · subst hu1; rw [Nat.cast_one, hilbertProdOdd_comm, hilbertProdOdd_one_left]; decide
    · set p := Nat.minFac u
      have hp : Nat.Prime p := Nat.minFac_prime hu1
      obtain ⟨v, hv⟩ := Nat.minFac_dvd u
      have hp2 : p ≠ 2 := by
        intro h2; dsimp only [p] at h2; rw [h2] at hv; obtain ⟨k, hk⟩ := hu_odd; omega
      have hv_pos : 0 < v := by
        rcases Nat.eq_zero_or_pos v with rfl | hpos
        · rw [mul_zero] at hv; omega
        · exact hpos
      have hv_odd : Odd v := by
        rw [hv] at hu_odd; exact (Nat.odd_mul.mp hu_odd).2
      have hv_lt : v < u := by
        rw [hv]; calc v = 1 * v := (one_mul v).symm
          _ < p * v := Nat.mul_lt_mul_of_pos_right hp.one_lt hv_pos
      have hu_z : (u : ℤ) = (p : ℤ) * (v : ℤ) := by exact_mod_cast hv
      rw [hu_z, hilbertProdOdd_mul_right (by norm_num) (by exact_mod_cast hp.ne_zero)
          (by exact_mod_cast hv_pos.ne'),
          hilbertProdOdd_two_prime hp hp2, ih v hv_lt hv_pos hv_odd,
          hv, chi8_mul_nat]

private theorem hilbertProdOdd_prime_odd {q u : ℕ} (hq : Nat.Prime q) (hq2 : q ≠ 2)
    (hu_pos : 0 < u) (hu_odd : Odd u) :
    hilbertProdOdd (q : ℤ) (u : ℤ) = (-1 : ℤ) ^ ((q / 2) * (u / 2)) := by
  induction u using Nat.strong_induction_on with
  | h u ih =>
    by_cases hu1 : u = 1
    · subst hu1; rw [Nat.cast_one, hilbertProdOdd_comm, hilbertProdOdd_one_left]; norm_num
    · set p := Nat.minFac u
      have hp : Nat.Prime p := Nat.minFac_prime hu1
      obtain ⟨v, hv⟩ := Nat.minFac_dvd u
      have hp2 : p ≠ 2 := by
        intro h2; dsimp only [p] at h2; rw [h2] at hv; obtain ⟨k, hk⟩ := hu_odd; omega
      have hv_pos : 0 < v := by
        rcases Nat.eq_zero_or_pos v with rfl | hpos
        · rw [mul_zero] at hv; omega
        · exact hpos
      have hv_odd : Odd v := by
        rw [hv] at hu_odd; exact (Nat.odd_mul.mp hu_odd).2
      have hv_lt : v < u := by
        rw [hv]; calc v = 1 * v := (one_mul v).symm
          _ < p * v := Nat.mul_lt_mul_of_pos_right hp.one_lt hv_pos
      have hu_z : (u : ℤ) = (p : ℤ) * (v : ℤ) := by exact_mod_cast hv
      rw [hu_z, hilbertProdOdd_mul_right (by exact_mod_cast hq.ne_zero)
          (by exact_mod_cast hp.ne_zero) (by exact_mod_cast hv_pos.ne'),
          hilbertProdOdd_prime_prime hq hq2 hp hp2, ih v hv_lt hv_pos hv_odd, hv]
      have hmul : (-1 : ℤ) ^ ((p * v) / 2) = (-1 : ℤ) ^ (p / 2) * (-1 : ℤ) ^ (v / 2) :=
        neg_one_pow_div_two_mul (hp.odd_of_ne_two hp2) hv_odd
      rw [pow_mul', pow_mul', ← mul_pow, ← hmul, ← pow_mul']

private theorem hilbertProdOdd_odd_odd {u v : ℕ} (hu_pos : 0 < u) (hu_odd : Odd u)
    (hv_pos : 0 < v) (hv_odd : Odd v) :
    hilbertProdOdd (u : ℤ) (v : ℤ) = (-1 : ℤ) ^ ((u / 2) * (v / 2)) := by
  induction u using Nat.strong_induction_on with
  | h u ih =>
    by_cases hu1 : u = 1
    · subst hu1; rw [Nat.cast_one, hilbertProdOdd_one_left]; norm_num
    · set p := Nat.minFac u
      have hp : Nat.Prime p := Nat.minFac_prime hu1
      obtain ⟨u', hu'⟩ := Nat.minFac_dvd u
      have hp2 : p ≠ 2 := by
        intro h2; dsimp only [p] at h2; rw [h2] at hu'; obtain ⟨k, hk⟩ := hu_odd; omega
      have hu'_pos : 0 < u' := by
        rcases Nat.eq_zero_or_pos u' with rfl | hpos
        · rw [mul_zero] at hu'; omega
        · exact hpos
      have hu'_odd : Odd u' := by
        rw [hu'] at hu_odd; exact (Nat.odd_mul.mp hu_odd).2
      have hu'_lt : u' < u := by
        rw [hu']; calc u' = 1 * u' := (one_mul u').symm
          _ < p * u' := Nat.mul_lt_mul_of_pos_right hp.one_lt hu'_pos
      have hu_z : (u : ℤ) = (p : ℤ) * (u' : ℤ) := by exact_mod_cast hu'
      rw [hu_z, hilbertProdOdd_mul_left (by exact_mod_cast hp.ne_zero)
          (by exact_mod_cast hu'_pos.ne') (by exact_mod_cast hv_pos.ne'),
          hilbertProdOdd_prime_odd hp hp2 hv_pos hv_odd, ih u' hu'_lt hu'_pos hu'_odd, hu']
      have hmul : (-1 : ℤ) ^ ((p * u') / 2) = (-1 : ℤ) ^ (p / 2) * (-1 : ℤ) ^ (u' / 2) :=
        neg_one_pow_div_two_mul (hp.odd_of_ne_two hp2) hu'_odd
      rw [pow_mul, pow_mul, ← mul_pow, ← hmul, ← pow_mul]

/-- **Global Hilbert Reciprocity for `(2 * u, 2 * w)` (`u > 0` odd, `w` odd)**:
    When `w ≡ 4 - u (mod 8)`, the product of all odd-prime Hilbert symbols equals `-1`. -/
theorem hilbertProdOdd_even_odd_eq_neg_one {u : ℕ} {w : ℤ}
    (hu_pos : 0 < u) (hu_odd : u % 2 = 1) (hw_cong : w % 8 = (4 - (u : ℤ)) % 8) :
    hilbertProdOdd (2 * (u : ℤ)) (2 * w) = -1 := by
  have hu_odd' : Odd u := Nat.odd_iff.mpr hu_odd
  have hw_odd : w % 2 = 1 := by omega
  have hw_ne0 : w ≠ 0 := by omega
  set v : ℕ := w.natAbs
  have hv_pos : 0 < v := Int.natAbs_pos.mpr hw_ne0
  have hv_odd : Odd v := Nat.odd_iff.mpr (by dsimp [v]; omega)
  have hprod_pos : hilbertProdOdd (2 * (u : ℤ)) (2 * (v : ℤ)) =
      ZMod.χ₈ u * ZMod.χ₈ v * (-1 : ℤ) ^ ((u / 2) * (v / 2)) := by
    rw [hilbertProdOdd_mul_left (by norm_num) (by exact_mod_cast hu_pos.ne')
          (by exact_mod_cast mul_ne_zero (by norm_num) hv_pos.ne'),
        hilbertProdOdd_mul_right (by norm_num) (by norm_num) (by exact_mod_cast hv_pos.ne'),
        hilbertProdOdd_mul_right (by exact_mod_cast hu_pos.ne') (by norm_num) (by exact_mod_cast hv_pos.ne'),
        hilbertProdOdd_two_two, one_mul,
        hilbertProdOdd_two_odd hv_pos hv_odd,
        hilbertProdOdd_comm (u : ℤ) 2, hilbertProdOdd_two_odd hu_pos hu_odd',
        hilbertProdOdd_odd_odd hu_pos hu_odd' hv_pos hv_odd]
    ring
  have hchi8_val : ∀ n : ℕ, n % 2 = 1 →
      ZMod.χ₈ n = if (n % 8 = 1 ∨ n % 8 = 7) then 1 else -1 := by
    intro n hn
    have h8 : n % 8 = 1 ∨ n % 8 = 3 ∨ n % 8 = 5 ∨ n % 8 = 7 := by omega
    have hmod : (n : ZMod 8) = ((n % 8 : ℕ) : ZMod 8) := (ZMod.natCast_mod n 8).symm
    rcases h8 with h | h | h | h <;> (rw [hmod, h]; decide)
  rcases le_or_gt 0 w with hw_nn | hw_neg
  · have hw_eq : w = (v : ℤ) := (Int.natAbs_of_nonneg hw_nn).symm
    rw [hw_eq, hprod_pos]
    rw [hchi8_val u hu_odd, hchi8_val v (Nat.odd_iff.mp hv_odd)]
    have hcases : (u % 8 = 1 ∧ v % 8 = 3) ∨ (u % 8 = 3 ∧ v % 8 = 1) ∨
        (u % 8 = 5 ∧ v % 8 = 7) ∨ (u % 8 = 7 ∧ v % 8 = 5) := by
      rw [hw_eq] at hw_cong; omega
    rcases hcases with ⟨hu8, hv8⟩ | ⟨hu8, hv8⟩ | ⟨hu8, hv8⟩ | ⟨hu8, hv8⟩
    · have hev : Even ((u / 2) * (v / 2)) := Even.mul_right ⟨u / 4, by omega⟩ _
      rw [hu8, hv8, hev.neg_one_pow]; norm_num
    · have hev : Even ((u / 2) * (v / 2)) := Even.mul_left ⟨v / 4, by omega⟩ _
      rw [hu8, hv8, hev.neg_one_pow]; norm_num
    · have hev : Even ((u / 2) * (v / 2)) := Even.mul_right ⟨u / 4, by omega⟩ _
      rw [hu8, hv8, hev.neg_one_pow]; norm_num
    · have hev : Even ((u / 2) * (v / 2)) := Even.mul_left ⟨v / 4, by omega⟩ _
      rw [hu8, hv8, hev.neg_one_pow]; norm_num
  · have hw_eq : w = -(v : ℤ) := by
      have : (v : ℤ) = -w := Int.ofNat_natAbs_of_nonpos hw_neg.le
      omega
    have h2w : 2 * w = (-1) * (2 * (v : ℤ)) := by rw [hw_eq]; ring
    rw [h2w, hilbertProdOdd_mul_right (by exact_mod_cast mul_ne_zero (by norm_num) hu_pos.ne')
          (by norm_num) (by exact_mod_cast mul_ne_zero (by norm_num) hv_pos.ne'),
        hprod_pos,
        hilbertProdOdd_mul_left (by norm_num) (by exact_mod_cast hu_pos.ne') (by norm_num),
        hilbertProdOdd_two_neg_one, one_mul,
        hilbertProdOdd_comm (u : ℤ) (-1), hilbertProdOdd_neg_one_odd hu_pos hu_odd']
    rw [hchi8_val u hu_odd, hchi8_val v (Nat.odd_iff.mp hv_odd)]
    have hcases : (u % 8 = 1 ∧ v % 8 = 5) ∨ (u % 8 = 3 ∧ v % 8 = 7) ∨
        (u % 8 = 5 ∧ v % 8 = 1) ∨ (u % 8 = 7 ∧ v % 8 = 3) := by
      rw [hw_eq] at hw_cong; omega
    rcases hcases with ⟨hu8, hv8⟩ | ⟨hu8, hv8⟩ | ⟨hu8, hv8⟩ | ⟨hu8, hv8⟩
    · have h1 : Even (u / 2) := ⟨u / 4, by omega⟩
      have h2 : Even ((u / 2) * (v / 2)) := Even.mul_right h1 _
      rw [hu8, hv8, h1.neg_one_pow, h2.neg_one_pow]; norm_num
    · have h1 : Odd (u / 2) := ⟨u / 4, by omega⟩
      have h2 : Odd ((u / 2) * (v / 2)) := h1.mul ⟨v / 4, by omega⟩
      rw [hu8, hv8, h1.neg_one_pow, h2.neg_one_pow]; norm_num
    · have h1 : Even (u / 2) := ⟨u / 4, by omega⟩
      have h2 : Even ((u / 2) * (v / 2)) := Even.mul_right h1 _
      rw [hu8, hv8, h1.neg_one_pow, h2.neg_one_pow]; norm_num
    · have h1 : Odd (u / 2) := ⟨u / 4, by omega⟩
      have h2 : Odd ((u / 2) * (v / 2)) := h1.mul ⟨v / 4, by omega⟩
      rw [hu8, hv8, h1.neg_one_pow, h2.neg_one_pow]; norm_num

/-! ## 5. Local Odd-Prime Evaluations: `hilbertOdd p y (2 * (1 - a)) = 1` for ALL Odd Primes `p` -/

private theorem jacobiSym_eq_one_of_sq_mod {p : ℕ} (hp : Nat.Prime p) {c r : ℤ}
    (hc : ¬ ((p : ℤ) ∣ c)) (hcong : (p : ℤ) ∣ c - r ^ 2) :
    jacobiSym c p = 1 := by
  have hmod : c % (p : ℤ) = r ^ 2 % (p : ℤ) := by
    obtain ⟨k, hk⟩ := hcong
    have : c = r ^ 2 + (p : ℤ) * k := by linarith
    rw [this, Int.add_mul_emod_self_left]
  rw [jacobiSym.mod_left' hmod]
  apply jacobiSym.sq_one'
  have hr_ndvd : ¬ ((p : ℤ) ∣ r) := by
    intro hr
    have h1 : (p : ℤ) ∣ r ^ 2 := dvd_pow hr (by norm_num)
    exact hc (by have := dvd_add hcong h1; simpa using this)
  have hcop : Nat.Coprime r.natAbs p :=
    (hp.coprime_iff_not_dvd.mpr fun hd => hr_ndvd (Int.dvd_natAbs.mp (Int.natCast_dvd_natCast.mpr hd))).symm
  exact_mod_cast hcop.gcd_eq_one

/-- Every odd prime `p` gives `hilbertOdd p y (2 * (1 - a)) = 1`. -/
theorem hilbertOdd_local_eq_one {x y t p : ℕ} {α γ : Eisen} {a b : ℤ}
    (hy : 2 ≤ y) (hmod4 : y % 4 = 2) (ht : 2 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t))
    (hαγ : α * γ = Eisen.ofInt (x : ℤ) - Eisen.ω)
    (hα : Eisen.norm α = (y : ℤ) ^ t + 1)
    (hγ : Eisen.norm γ = (repunit y t : ℤ))
    (hZ : α ^ 2 - Eisen.ofInt ((y : ℤ) - 1) * Eisen.conj γ ^ 2 = ⟨a + b, 2 * b⟩)
    (hp : Nat.Prime p) (hp2 : p ≠ 2) :
    hilbertOdd p (y : ℤ) (2 * (1 - a)) = 1 := by
  have hnormZ : a ^ 2 + 3 * b ^ 2 = 3 * (y : ℤ) + 1 := by
    have h := eisen_Z_norm hy hαγ hα hγ
    rw [hZ] at h
    dsimp [Eisen.norm] at h
    linarith
  have hfac_a : (1 - a) * (1 + a) = 3 * (b ^ 2 - (y : ℤ)) := by linarith
  have h1a_ne0 : 1 - a ≠ 0 := by
    intro h0
    have ha1 : a = 1 := by linarith
    rw [ha1] at hnormZ
    have hyb : (y : ℤ) = b ^ 2 := by linarith
    have hb4 : b ^ 2 % 4 = 0 ∨ b ^ 2 % 4 = 1 := by
      have : b % 4 = 0 ∨ b % 4 = 1 ∨ b % 4 = 2 ∨ b % 4 = 3 := by omega
      rcases this with h | h | h | h <;>
        · have : b ^ 2 % 4 = ((b % 4) * (b % 4)) % 4 := by rw [sq, Int.mul_emod]
          rw [h] at this; omega
    omega
  -- **Case 1: `p = 3`**
  by_cases hp3 : p = 3
  · subst hp3
    have ha3 : a % 3 = 2 := a_mod_three_eq_two hy hsol hα hγ hZ
    have h21a3 : (2 * (1 - a)) % 3 = 1 := by omega
    have hb0 : (2 * (1 - a)).natAbs.factorization 3 = 0 := by
      apply Nat.factorization_eq_zero_of_not_dvd
      intro hd
      have : (3 : ℤ) ∣ 2 * (1 - a) := Int.dvd_natAbs.mp (Int.natCast_dvd_natCast.mpr hd)
      omega
    dsimp only [hilbertOdd]
    rw [hb0]; simp only [pow_zero, Int.ediv_one, mul_zero, zero_mul, one_mul, mul_one]
    have hjac : jacobiSym (2 * (1 - a)) 3 = 1 := by
      rw [jacobiSym.mod_left, show (2 * (1 - a)) % (3 : ℕ) = 1 by exact_mod_cast h21a3,
          jacobiSym.one_left]
    rw [hjac, one_pow]
  -- Now `p ≥ 5`!
  have hp5 : 5 ≤ p := by
    have := hp.two_le
    by_contra hlt
    have : p = 2 ∨ p = 3 ∨ p = 4 := by omega
    rcases this with rfl | rfl | rfl
    · exact hp2 rfl
    · exact hp3 rfl
    · exact absurd hp (by decide)
  -- **Case 2: `p ≥ 5` and `¬ (p ∣ y)`**
  by_cases hpy : p ∣ y
  swap
  · have hyfac0 : (y : ℤ).natAbs.factorization p = 0 := by
      simpa using Nat.factorization_eq_zero_of_not_dvd hpy
    dsimp only [hilbertOdd]
    rw [hyfac0]; simp only [pow_zero, Int.ediv_one, zero_mul, one_mul]
    by_cases hbk0 : (2 * (1 - a)).natAbs.factorization p = 0
    · rw [hbk0, pow_zero]
    · have hp_dvd_21a : (p : ℤ) ∣ 2 * (1 - a) :=
        Int.dvd_natAbs.mp (Int.natCast_dvd_natCast.mpr (Nat.dvd_of_factorization_pos hbk0))
      have hp_dvd_1a : (p : ℤ) ∣ 1 - a := by
        have hcop : IsCoprime (p : ℤ) 2 := by
          have : Nat.Coprime p 2 := hp.coprime_iff_not_dvd.mpr fun h => by
            have := Nat.le_of_dvd (by omega) h; omega
          exact_mod_cast this.isCoprime
        exact hcop.dvd_of_dvd_mul_left hp_dvd_21a
      have hp_dvd_3by : (p : ℤ) ∣ 3 * (b ^ 2 - (y : ℤ)) := by
        rw [← hfac_a]; exact dvd_mul_of_dvd_left hp_dvd_1a _
      have hp_dvd_by : (p : ℤ) ∣ (y : ℤ) - b ^ 2 := by
        have hcop : IsCoprime (p : ℤ) 3 := by
          have : Nat.Coprime p 3 := hp.coprime_iff_not_dvd.mpr fun h => by
            have := Nat.le_of_dvd (by omega) h; omega
          exact_mod_cast this.isCoprime
        have h1 := hcop.dvd_of_dvd_mul_left hp_dvd_3by
        exact dvd_neg.mp (by simpa [neg_sub] using h1)
      have hjac : jacobiSym (y : ℤ) p = 1 :=
        jacobiSym_eq_one_of_sq_mod hp (by exact_mod_cast hpy) hp_dvd_by
      rw [hjac, one_pow]
  -- **Case 3: `p ≥ 5` and `p ∣ y`**
  -- Step 3.1: From `x^2 + x + 1 = repunit y (2 * t) ≡ 1 (mod p)`, `p ∣ x ∨ p ∣ x + 1`.
  have hp_int_prime : Prime (p : ℤ) := Int.prime_iff_natAbs_prime.mpr (by simpa using hp)
  have hp_x : (p : ℤ) ∣ (x : ℤ) ∨ (p : ℤ) ∣ (x : ℤ) + 1 := by
    have hgeom := repunit_mul_sub_one (by omega : 1 ≤ y) (2 * t)
    rw [← hsol] at hgeom
    have hpyz : (p : ℤ) ∣ (y : ℤ) := Int.natCast_dvd_natCast.mpr hpy
    have hpy2t : (p : ℤ) ∣ (y : ℤ) ^ (2 * t) := dvd_pow hpyz (by omega)
    have hgx : ((y : ℤ) - 1) * ((x : ℤ) ^ 2 + (x : ℤ) + 1) + 1 = (y : ℤ) ^ (2 * t) := by
      zify [show 1 ≤ y by omega] at hgeom; exact hgeom
    have hpx2 : (p : ℤ) ∣ (x : ℤ) * ((x : ℤ) + 1) := by
      have hid : (x : ℤ) * ((x : ℤ) + 1) =
          (y : ℤ) * ((x : ℤ) ^ 2 + (x : ℤ) + 1) - (y : ℤ) ^ (2 * t) := by linarith
      rw [hid]; exact dvd_sub (dvd_mul_of_dvd_left hpyz _) hpy2t
    exact hp_int_prime.dvd_or_dvd hpx2
  -- Step 3.2: Obtain `β : Eisen` with `norm β = y^t + 1` and `p ∣ (β^2 + Z).u, p ∣ (β^2 + Z).v`.
  set Z : Eisen := ⟨a + b, 2 * b⟩
  have hbeta : ∃ β : Eisen, Eisen.norm β = (y : ℤ) ^ t + 1 ∧
      (p : ℤ) ∣ (β ^ 2 + Z).u ∧ (p : ℤ) ∣ (β ^ 2 + Z).v := by
    have hgid := eisen_global_identity hαγ hα
    rw [hZ] at hgid
    have hpyz : (p : ℤ) ∣ (y : ℤ) := Int.natCast_dvd_natCast.mpr hpy
    have hpyt : (p : ℤ) ∣ (y : ℤ) ^ t := dvd_pow hpyz (by omega)
    have hmod_Z : ∀ (β : Eisen) (c : Eisen),
        β ^ 2 = c * α ^ 2 →
        (p : ℤ) ∣ (c + (Eisen.ofInt ((y : ℤ) ^ t + 1) ^ 2 -
          Eisen.ofInt ((y : ℤ) - 1) * (Eisen.ofInt (x : ℤ) - Eisen.conj Eisen.ω) ^ 2)).u →
        (p : ℤ) ∣ (c + (Eisen.ofInt ((y : ℤ) ^ t + 1) ^ 2 -
          Eisen.ofInt ((y : ℤ) - 1) * (Eisen.ofInt (x : ℤ) - Eisen.conj Eisen.ω) ^ 2)).v →
        (p : ℤ) ∣ (β ^ 2 + Z).u ∧ (p : ℤ) ∣ (β ^ 2 + Z).v := by
      intro β c hβc hcu hcv
      set F := Eisen.ofInt ((y : ℤ) ^ t + 1) ^ 2 -
          Eisen.ofInt ((y : ℤ) - 1) * (Eisen.ofInt (x : ℤ) - Eisen.conj Eisen.ω) ^ 2
      have hdiff : β ^ 2 + Z =
          α ^ 2 * (c + F) - Eisen.ofInt ((y : ℤ) ^ t * ((y : ℤ) ^ t + 2)) * Z := by
        have h1 : Eisen.ofInt ((y : ℤ) ^ t + 1) ^ 2 =
            1 + Eisen.ofInt ((y : ℤ) ^ t * ((y : ℤ) ^ t + 2)) := by
          ext <;> simp [Eisen.ofInt, sq] <;> ring
        rw [hβc]
        linear_combination hgid - Z * h1
      rw [hdiff]
      constructor
      · simp only [Eisen.sub_u, Eisen.mul_u, Eisen.ofInt_u, Eisen.ofInt_v, zero_mul, sub_zero]
        exact dvd_sub (dvd_sub (dvd_mul_of_dvd_right hcu _) (dvd_mul_of_dvd_right hcv _))
          (dvd_mul_of_dvd_left (dvd_mul_of_dvd_left hpyt _) _)
      · simp only [Eisen.sub_v, Eisen.mul_v, Eisen.ofInt_u, Eisen.ofInt_v, zero_mul, add_zero, sub_zero]
        exact dvd_sub
          (dvd_sub (dvd_add (dvd_mul_of_dvd_right hcv _) (dvd_mul_of_dvd_right hcu _))
            (dvd_mul_of_dvd_right hcv _))
          (dvd_mul_of_dvd_left (dvd_mul_of_dvd_left hpyt _) _)
    rcases hp_x with hpx | hpx1
    · refine ⟨Eisen.ω * α, by rw [Eisen.norm_mul, Eisen.norm_ω, one_mul, hα], ?_⟩
      apply hmod_Z (Eisen.ω * α) (Eisen.ω ^ 2) (by ring)
      · have hid : (Eisen.ω ^ 2 + (Eisen.ofInt ((y : ℤ) ^ t + 1) ^ 2 -
            Eisen.ofInt ((y : ℤ) - 1) * (Eisen.ofInt (x : ℤ) - Eisen.conj Eisen.ω) ^ 2)).u =
            (y : ℤ) ^ t * ((y : ℤ) ^ t + 2) - (y : ℤ) * ((x : ℤ) ^ 2 + 2 * (x : ℤ)) +
            (x : ℤ) * ((x : ℤ) + 2) := by
          simp [Eisen.ω, Eisen.conj_ω, Eisen.ofInt, sq]; ring
        rw [hid]
        exact dvd_add (dvd_sub (dvd_mul_of_dvd_left hpyt _) (dvd_mul_of_dvd_left hpyz _))
          (dvd_mul_of_dvd_left hpx _)
      · have hid : (Eisen.ω ^ 2 + (Eisen.ofInt ((y : ℤ) ^ t + 1) ^ 2 -
            Eisen.ofInt ((y : ℤ) - 1) * (Eisen.ofInt (x : ℤ) - Eisen.conj Eisen.ω) ^ 2)).v =
            -(y : ℤ) * (2 * (x : ℤ) + 1) + 2 * (x : ℤ) := by
          simp [Eisen.ω, Eisen.conj_ω, Eisen.ofInt, sq]; ring
        rw [hid]
        exact dvd_add (dvd_mul_of_dvd_left (dvd_neg.mpr hpyz) _) (dvd_mul_of_dvd_right hpx _)
    · refine ⟨Eisen.ω ^ 2 * α, by rw [Eisen.norm_mul, sq, Eisen.norm_mul, Eisen.norm_ω, one_mul, one_mul, hα], ?_⟩
      have hβc : (Eisen.ω ^ 2 * α) ^ 2 = Eisen.ω * α ^ 2 := by
        have h4 : (Eisen.ω ^ 2) ^ 2 = Eisen.ω := by
          rw [← pow_mul, show 2 * 2 = 3 + 1 by rfl, pow_add, Eisen.ω_cube, one_mul, pow_one]
        rw [mul_pow, h4]
      apply hmod_Z (Eisen.ω ^ 2 * α) Eisen.ω hβc
      · have hid : (Eisen.ω + (Eisen.ofInt ((y : ℤ) ^ t + 1) ^ 2 -
            Eisen.ofInt ((y : ℤ) - 1) * (Eisen.ofInt (x : ℤ) - Eisen.conj Eisen.ω) ^ 2)).u =
            (y : ℤ) ^ t * ((y : ℤ) ^ t + 2) - (y : ℤ) * ((x : ℤ) ^ 2 + 2 * (x : ℤ)) +
            ((x : ℤ) + 1) ^ 2 := by
          simp [Eisen.ω, Eisen.ofInt, sq]; ring
        rw [hid]
        exact dvd_add (dvd_sub (dvd_mul_of_dvd_left hpyt _) (dvd_mul_of_dvd_left hpyz _))
          (dvd_pow hpx1 (by norm_num))
      · have hid : (Eisen.ω + (Eisen.ofInt ((y : ℤ) ^ t + 1) ^ 2 -
            Eisen.ofInt ((y : ℤ) - 1) * (Eisen.ofInt (x : ℤ) - Eisen.conj Eisen.ω) ^ 2)).v =
            -(y : ℤ) * (2 * (x : ℤ) + 1) + 2 * ((x : ℤ) + 1) := by
          simp [Eisen.ω, Eisen.ofInt, sq]; ring
        rw [hid]
        exact dvd_add (dvd_mul_of_dvd_left (dvd_neg.mpr hpyz) _) (dvd_mul_of_dvd_right hpx1 _)
  -- Step 3.3: Extract `r^2 ≡ 2*(1 - a) (mod p)` and `3*s^2 ≡ 2*(1 + a) (mod p)`.
  obtain ⟨β, hβnorm, hβu, hβv⟩ := hbeta
  set r : ℤ := 2 * β.u - β.v
  set s : ℤ := β.v
  have hpyz : (p : ℤ) ∣ (y : ℤ) := Int.natCast_dvd_natCast.mpr hpy
  have hpyt : (p : ℤ) ∣ (y : ℤ) ^ t := dvd_pow hpyz (by omega)
  have hcop2 : IsCoprime (p : ℤ) 2 := by
    have : Nat.Coprime p 2 := hp.coprime_iff_not_dvd.mpr fun h => by
      have := Nat.le_of_dvd (by omega) h; omega
    exact_mod_cast this.isCoprime
  have hcop3 : IsCoprime (p : ℤ) 3 := by
    have : Nat.Coprime p 3 := hp.coprime_iff_not_dvd.mpr fun h => by
      have := Nat.le_of_dvd (by omega) h; omega
    exact_mod_cast this.isCoprime
  have hr2 : (p : ℤ) ∣ 2 * (1 - a) - r ^ 2 := by
    have h2dvd : (p : ℤ) ∣ 2 * (2 * (1 - a) - r ^ 2) := by
      have hid : 2 * (2 * (1 - a) - r ^ 2) =
          -4 * (y : ℤ) ^ t - 2 * (2 * (β ^ 2 + Z).u - (β ^ 2 + Z).v) := by
        have hn : r ^ 2 + 3 * s ^ 2 = 4 * ((y : ℤ) ^ t + 1) := by
          dsimp [r, s]; have := hβnorm; dsimp [Eisen.norm] at this; linarith
        simp only [Eisen.add_u, Eisen.add_v, sq, Eisen.mul_u, Eisen.mul_v, Z]
        dsimp [r, s] at hn ⊢
        linarith
      rw [hid]
      exact dvd_sub (dvd_mul_of_dvd_right hpyt _)
        (dvd_mul_of_dvd_right (dvd_sub (dvd_mul_of_dvd_right hβu _) hβv) _)
    exact hcop2.dvd_of_dvd_mul_left h2dvd
  have hs2 : (p : ℤ) ∣ 2 * (1 + a) - 3 * s ^ 2 := by
    have h2dvd : (p : ℤ) ∣ 2 * (2 * (1 + a) - 3 * s ^ 2) := by
      have hid : 2 * (2 * (1 + a) - 3 * s ^ 2) =
          -4 * (y : ℤ) ^ t + 2 * (2 * (β ^ 2 + Z).u - (β ^ 2 + Z).v) := by
        have hn : r ^ 2 + 3 * s ^ 2 = 4 * ((y : ℤ) ^ t + 1) := by
          dsimp [r, s]; have := hβnorm; dsimp [Eisen.norm] at this; linarith
        simp only [Eisen.add_u, Eisen.add_v, sq, Eisen.mul_u, Eisen.mul_v, Z]
        dsimp [r, s] at hn ⊢
        linarith
      rw [hid]
      exact dvd_add (dvd_mul_of_dvd_right hpyt _)
        (dvd_mul_of_dvd_right (dvd_sub (dvd_mul_of_dvd_right hβu _) hβv) _)
    exact hcop2.dvd_of_dvd_mul_left h2dvd
  -- **Subcase 3a: `¬ ((p : ℤ) ∣ 1 - a)`**
  by_cases hp1a : (p : ℤ) ∣ 1 - a
  swap
  · have hp21a : ¬ ((p : ℤ) ∣ 2 * (1 - a)) := fun hd => hp1a (hcop2.dvd_of_dvd_mul_left hd)
    have hb0 : (2 * (1 - a)).natAbs.factorization p = 0 := by
      apply Nat.factorization_eq_zero_of_not_dvd
      intro hd; exact hp21a (Int.dvd_natAbs.mp (Int.natCast_dvd_natCast.mpr hd))
    dsimp only [hilbertOdd]
    rw [hb0]; simp only [pow_zero, Int.ediv_one, mul_zero, zero_mul, one_mul, mul_one]
    rw [jacobiSym_eq_one_of_sq_mod hp hp21a hr2, one_pow]
  -- **Subcase 3b: `(p : ℤ) ∣ 1 - a`**
  have hjac3 : jacobiSym 3 p = 1 := by
    have h4 : (p : ℤ) ∣ 4 - 3 * s ^ 2 := by
      have hid : 4 - 3 * s ^ 2 = (2 * (1 + a) - 3 * s ^ 2) + 2 * (1 - a) := by ring
      rw [hid]; exact dvd_add hs2 (dvd_mul_of_dvd_right hp1a 2)
    have hps_ndvd : ¬ ((p : ℤ) ∣ s) := by
      intro hps
      have h4p : (p : ℤ) ∣ 4 := by
        have := dvd_add h4 (dvd_mul_of_dvd_right (dvd_pow hps (by norm_num : 2 ≠ 0)) 3)
        simpa using this
      have : p ∣ 4 := Int.natCast_dvd_natCast.mp h4p
      have := Nat.le_of_dvd (by omega) this; omega
    have hmod : (3 * s ^ 2) % (p : ℤ) = (2 ^ 2 : ℤ) % (p : ℤ) := by
      obtain ⟨k, hk⟩ := h4
      have : 3 * s ^ 2 = 2 ^ 2 + (p : ℤ) * (-k) := by linarith
      rw [this, Int.add_mul_emod_self_left]
    have h1 : jacobiSym (3 * s ^ 2) p = 1 := by
      rw [jacobiSym.mod_left' hmod]
      apply jacobiSym.sq_one'
      have : Nat.Coprime 2 p := (hp.coprime_iff_not_dvd.mpr fun h => by
        have := Nat.le_of_dvd (by omega) h; omega).symm
      exact_mod_cast this.gcd_eq_one
    have h2 : jacobiSym (s ^ 2) p = 1 := by
      apply jacobiSym.sq_one'
      have : Nat.Coprime s.natAbs p :=
        (hp.coprime_iff_not_dvd.mpr fun hd => hps_ndvd (Int.dvd_natAbs.mp (Int.natCast_dvd_natCast.mpr hd))).symm
      exact_mod_cast this.gcd_eq_one
    rw [jacobiSym.mul_left, h2, mul_one] at h1
    exact h1
  set d := (y : ℤ).natAbs.factorization p
  set k := (2 * (1 - a)).natAbs.factorization p
  set y0 := (y : ℤ) / (p : ℤ) ^ d
  set w0 := (2 * (1 - a)) / (p : ℤ) ^ k
  have hy_eq : (p : ℤ) ^ d * y0 = (y : ℤ) := Int.mul_ediv_cancel' factor_div_exact
  have hw_eq : (p : ℤ) ^ k * w0 = 2 * (1 - a) := Int.mul_ediv_cancel' factor_div_exact
  have hy0_ndvd : ¬ ((p : ℤ) ∣ y0) := not_dvd_div_factor hp (by omega)
  have hw0_ndvd : ¬ ((p : ℤ) ∣ w0) := not_dvd_div_factor hp (by omega)
  have hd_pos : 1 ≤ d := Nat.pos_of_ne_zero (by
    intro h0
    have : 1 ≤ y.factorization p := (hp.dvd_iff_one_le_factorization (by omega)).mp hpy
    dsimp [d] at h0; omega)
  have hk_pos : 1 ≤ k := Nat.pos_of_ne_zero (by
    intro h0
    have h21a_dvd : p ∣ (2 * (1 - a)).natAbs :=
      Int.natCast_dvd_natCast.mp (Int.dvd_natAbs.mpr (dvd_mul_of_dvd_right hp1a 2))
    have := (hp.dvd_iff_one_le_factorization (Int.natAbs_ne_zero.mpr (by omega))).mp h21a_dvd
    omega)
  have h1a_fac : (p : ℤ) ^ k * w0 * (1 + a) = 6 * (b ^ 2 - (p : ℤ) ^ d * y0) := by
    rw [hw_eq, hy_eq]; linarith
  have hp_ndvd_6 : ¬ ((p : ℤ) ∣ 6) := by
    intro h6; have : p ∣ 6 := Int.natCast_dvd_natCast.mp h6
    have := Nat.le_of_dvd (by omega) this
    have : p = 5 ∨ p = 6 := by omega
    rcases this with rfl | rfl
    · omega
    · exact absurd hp (by decide)
  have hcop6 : IsCoprime (p : ℤ) 6 := by
    have : Nat.Coprime p 6 := hp.coprime_iff_not_dvd.mpr fun h =>
      hp_ndvd_6 (Int.natCast_dvd_natCast.mpr h)
    exact_mod_cast this.isCoprime
  have hcop_pow : ∀ n : ℕ, IsCoprime ((p : ℤ) ^ n) 6 := fun n => hcop6.pow_left
  have hp_ndvd_1pa : ¬ ((p : ℤ) ∣ 1 + a) := by
    intro h1pa
    have : (p : ℤ) ∣ 2 := by
      have := dvd_add hp1a h1pa; simpa [show (1 - a) + (1 + a) = 2 by ring] using this
    have : p ∣ 2 := Int.natCast_dvd_natCast.mp this
    have := Nat.le_of_dvd (by omega) this; omega
  have hjac_sq_y0 : jacobiSym y0 p ^ 2 = 1 := by
    apply jacobiSym.sq_one
    have : Nat.Coprime y0.natAbs p :=
      (hp.coprime_iff_not_dvd.mpr fun hd => hy0_ndvd (Int.dvd_natAbs.mp (Int.natCast_dvd_natCast.mpr hd))).symm
    exact_mod_cast this.gcd_eq_one
  have hjac_sq_w0 : jacobiSym w0 p ^ 2 = 1 := by
    apply jacobiSym.sq_one
    have : Nat.Coprime w0.natAbs p :=
      (hp.coprime_iff_not_dvd.mpr fun hd => hw0_ndvd (Int.dvd_natAbs.mp (Int.natCast_dvd_natCast.mpr hd))).symm
    exact_mod_cast this.gcd_eq_one
  have pow_even_one : ∀ (c : ℤ) (e : ℕ), c ^ 2 = 1 → Even e → c ^ e = 1 := by
    rintro c e hc ⟨m, rfl⟩
    rw [show m + m = 2 * m by omega, pow_mul, hc, one_pow]
  rcases lt_trichotomy k d with hkd | hkd_eq | hdk
  · -- **Subcase 3b(i): `k < d`**
    have hpk_b2 : (p : ℤ) ^ k ∣ b ^ 2 := by
      have h1 : (p : ℤ) ^ k ∣ 6 * (b ^ 2 - (p : ℤ) ^ d * y0) := ⟨w0 * (1 + a), by linarith⟩
      have h2 : (p : ℤ) ^ k ∣ b ^ 2 - (p : ℤ) ^ d * y0 := (hcop_pow k).dvd_of_dvd_mul_left h1
      have h3 : (p : ℤ) ^ k ∣ (p : ℤ) ^ d * y0 :=
        dvd_mul_of_dvd_left (pow_dvd_pow (p : ℤ) hkd.le) y0
      have := dvd_add h2 h3; simpa using this
    have hb_ne0 : b ≠ 0 := by
      intro hb0
      rw [hb0, zero_pow (by norm_num), zero_sub, mul_neg] at h1a_fac
      have hpk1 : (p : ℤ) ^ (k + 1) ∣ (p : ℤ) ^ k * w0 * (1 + a) := by
        rw [h1a_fac]
        exact dvd_neg.mpr (dvd_mul_of_dvd_right (dvd_mul_of_dvd_left (pow_dvd_pow (p : ℤ) hkd) y0) 6)
      have hp_dvd_prod : (p : ℤ) ∣ w0 * (1 + a) := by
        obtain ⟨q, hq⟩ := hpk1
        refine ⟨q, ?_⟩
        have hpos : (p : ℤ) ^ k ≠ 0 := pow_ne_zero _ (by exact_mod_cast hp.ne_zero)
        apply mul_left_cancel₀ hpos
        rw [← mul_assoc, hq, pow_succ]; ring
      rcases hp_int_prime.dvd_or_dvd hp_dvd_prod with hw | hpa
      · exact hw0_ndvd hw
      · exact hp_ndvd_1pa hpa
    have hk_not_succ : ¬ ((p : ℤ) ^ (k + 1) ∣ b ^ 2) := by
      intro hpk1
      have h1 : (p : ℤ) ^ (k + 1) ∣ (p : ℤ) ^ k * w0 * (1 + a) := by
        rw [h1a_fac]
        exact dvd_mul_of_dvd_right (dvd_sub hpk1 (dvd_mul_of_dvd_left (pow_dvd_pow (p : ℤ) hkd) y0)) 6
      have hp_dvd_prod : (p : ℤ) ∣ w0 * (1 + a) := by
        obtain ⟨q, hq⟩ := h1
        refine ⟨q, ?_⟩
        have hpos : (p : ℤ) ^ k ≠ 0 := pow_ne_zero _ (by exact_mod_cast hp.ne_zero)
        apply mul_left_cancel₀ hpos
        rw [← mul_assoc, hq, pow_succ]; ring
      rcases hp_int_prime.dvd_or_dvd hp_dvd_prod with hw | hpa
      · exact hw0_ndvd hw
      · exact hp_ndvd_1pa hpa
    -- Hence `k = 2 * v_p(b)` is EVEN!
    set vb := b.natAbs.factorization p
    have hk_eq : k = 2 * vb := by
      have hle : k ≤ 2 * vb := by
        have hnat : p ^ k ∣ b.natAbs ^ 2 := by
          have := Int.dvd_natAbs.mpr hpk_b2
          rw [Int.natAbs_pow] at this; exact Int.natCast_dvd_natCast.mp this
        have h := (hp.pow_dvd_iff_le_factorization (pow_ne_zero 2 (Int.natAbs_ne_zero.mpr hb_ne0))).mp hnat
        rw [Nat.factorization_pow, Finsupp.smul_apply, smul_eq_mul] at h; exact h
      have hlt : 2 * vb < k + 1 := by
        by_contra hge
        have hnat : p ^ (k + 1) ∣ b.natAbs ^ 2 := by
          rw [hp.pow_dvd_iff_le_factorization (pow_ne_zero 2 (Int.natAbs_ne_zero.mpr hb_ne0)),
              Nat.factorization_pow, Finsupp.smul_apply, smul_eq_mul]
          omega
        exact hk_not_succ (Int.dvd_natAbs.mp (by rw [Int.natAbs_pow]; exact Int.natCast_dvd_natCast.mpr hnat))
      omega
    have hk_even : Even k := ⟨vb, by omega⟩
    set b0 := b / (p : ℤ) ^ vb
    have hb_eq : (p : ℤ) ^ vb * b0 = b := Int.mul_ediv_cancel' factor_div_exact
    have hb0_ndvd : ¬ ((p : ℤ) ∣ b0) := not_dvd_div_factor hp hb_ne0
    have hw0_cong : (p : ℤ) ∣ w0 - 3 * b0 ^ 2 := by
      have hdiv_eq : w0 * (1 + a) = 6 * b0 ^ 2 - 6 * (p : ℤ) ^ (d - k) * y0 := by
        have hpos : (p : ℤ) ^ k ≠ 0 := pow_ne_zero _ (by exact_mod_cast hp.ne_zero)
        apply mul_left_cancel₀ hpos
        have hb2 : (p : ℤ) ^ k * b0 ^ 2 = b ^ 2 := by
          rw [hk_eq, pow_mul', ← mul_pow, hb_eq]
        have hpd : (p : ℤ) ^ k * (p : ℤ) ^ (d - k) = (p : ℤ) ^ d := by
          rw [← pow_add, Nat.add_sub_cancel' hkd.le]
        linear_combination h1a_fac - 6 * hb2 + 6 * y0 * hpd
      have h2w0 : (p : ℤ) ∣ 2 * (w0 - 3 * b0 ^ 2) := by
        have hid : 2 * (w0 - 3 * b0 ^ 2) = w0 * (1 - a) - 6 * (p : ℤ) ^ (d - k) * y0 := by
          linear_combination hdiv_eq
        rw [hid]
        exact dvd_sub (dvd_mul_of_dvd_right hp1a w0)
          (dvd_mul_of_dvd_left (dvd_mul_of_dvd_right (dvd_pow_self (p : ℤ) (by omega)) 6) y0)
      exact hcop2.dvd_of_dvd_mul_left h2w0
    have hjac_w0 : jacobiSym w0 p = 1 := by
      have hmod : w0 % (p : ℤ) = (3 * b0 ^ 2) % (p : ℤ) := by
        obtain ⟨q, hq⟩ := hw0_cong
        have : w0 = 3 * b0 ^ 2 + (p : ℤ) * q := by linarith
        rw [this, Int.add_mul_emod_self_left]
      rw [jacobiSym.mod_left' hmod, jacobiSym.mul_left, hjac3, one_mul]
      apply jacobiSym.sq_one'
      have : Nat.Coprime b0.natAbs p :=
        (hp.coprime_iff_not_dvd.mpr fun hd => hb0_ndvd (Int.dvd_natAbs.mp (Int.natCast_dvd_natCast.mpr hd))).symm
      exact_mod_cast this.gcd_eq_one
    dsimp only [hilbertOdd]
    have hsign : Even (d * k * (p / 2)) := Even.mul_right (Even.mul_left hk_even d) _
    rw [hsign.neg_one_pow, hjac_w0, one_pow, pow_even_one _ k hjac_sq_y0 hk_even]
    norm_num
  · -- **Subcase 3b(ii): `k = d`**
    rw [hkd_eq] at h1a_fac
    rcases Nat.even_or_odd d with hd_even | hd_odd
    · dsimp only [hilbertOdd]
      change (-1 : ℤ) ^ (d * k * (p / 2)) * jacobiSym w0 p ^ d * jacobiSym y0 p ^ k = 1
      rw [hkd_eq]
      have hsign : Even (d * d * (p / 2)) := Even.mul_right (Even.mul_left hd_even d) _
      rw [hsign.neg_one_pow, pow_even_one _ d hjac_sq_w0 hd_even,
          pow_even_one _ d hjac_sq_y0 hd_even]
      norm_num
    · have hpd_b2 : (p : ℤ) ^ d ∣ b ^ 2 := by
        have h1 : (p : ℤ) ^ d ∣ 6 * (b ^ 2 - (p : ℤ) ^ d * y0) := ⟨w0 * (1 + a), by linarith⟩
        have h2 := (hcop_pow d).dvd_of_dvd_mul_left h1
        have := dvd_add h2 (dvd_mul_right ((p : ℤ) ^ d) y0)
        simpa using this
      have hpd1_b2 : (p : ℤ) ^ (d + 1) ∣ b ^ 2 := by
        by_cases hb0 : b = 0
        · rw [hb0, zero_pow (by norm_num)]; exact dvd_zero _
        · have hnat : p ^ d ∣ b.natAbs ^ 2 := by
            have := Int.dvd_natAbs.mpr hpd_b2
            rw [Int.natAbs_pow] at this; exact Int.natCast_dvd_natCast.mp this
          have hle := (hp.pow_dvd_iff_le_factorization (pow_ne_zero 2 (Int.natAbs_ne_zero.mpr hb0))).mp hnat
          rw [Nat.factorization_pow, Finsupp.smul_apply, smul_eq_mul] at hle
          obtain ⟨m, hm⟩ := hd_odd
          have hle1 : d + 1 ≤ 2 * b.natAbs.factorization p := by omega
          have hnat1 : p ^ (d + 1) ∣ b.natAbs ^ 2 := by
            rw [hp.pow_dvd_iff_le_factorization (pow_ne_zero 2 (Int.natAbs_ne_zero.mpr hb0)),
                Nat.factorization_pow, Finsupp.smul_apply, smul_eq_mul]
            exact hle1
          exact Int.dvd_natAbs.mp (by rw [Int.natAbs_pow]; exact Int.natCast_dvd_natCast.mpr hnat1)
      have hw0_cong : (p : ℤ) ∣ w0 + 3 * y0 := by
        obtain ⟨q, hq⟩ := hpd1_b2
        have hdiv_eq : w0 * (1 + a) = 6 * (p : ℤ) * q - 6 * y0 := by
          have hpos : (p : ℤ) ^ d ≠ 0 := pow_ne_zero _ (by exact_mod_cast hp.ne_zero)
          apply mul_left_cancel₀ hpos
          rw [pow_succ] at hq
          linear_combination h1a_fac + 6 * hq
        have h2w0 : (p : ℤ) ∣ 2 * (w0 + 3 * y0) := by
          have hid : 2 * (w0 + 3 * y0) = w0 * (1 - a) + 6 * (p : ℤ) * q := by
            linear_combination hdiv_eq
          rw [hid]
          exact dvd_add (dvd_mul_of_dvd_right hp1a w0) ⟨6 * q, by ring⟩
        exact hcop2.dvd_of_dvd_mul_left h2w0
      have hjac_w0 : jacobiSym w0 p = jacobiSym (-1) p * jacobiSym y0 p := by
        have hmod : w0 % (p : ℤ) = (-3 * y0) % (p : ℤ) := by
          obtain ⟨q, hq⟩ := hw0_cong
          have : w0 = -3 * y0 + (p : ℤ) * q := by linarith
          rw [this, Int.add_mul_emod_self_left]
        rw [jacobiSym.mod_left' hmod, show (-3 * y0 : ℤ) = (-1) * (3 * y0) by ring,
            jacobiSym.mul_left, jacobiSym.mul_left, hjac3, one_mul]
      have hneg1 : (-1 : ℤ) ^ (p / 2) = jacobiSym (-1) p := by
        rw [jacobiSym.at_neg_one (hp.odd_of_ne_two hp2)]
        have hodd : p % 2 = 1 := Nat.odd_iff.mp (hp.odd_of_ne_two hp2)
        have h4 : p % 4 = 1 ∨ p % 4 = 3 := by omega
        rcases h4 with h | h
        · rw [ZMod.χ₄_nat_one_mod_four h]
          have hev : Even (p / 2) := ⟨p / 4, by omega⟩
          exact hev.neg_one_pow
        · rw [ZMod.χ₄_nat_three_mod_four h]
          have hodd' : Odd (p / 2) := ⟨p / 4, by omega⟩
          exact hodd'.neg_one_pow
      have hpow_odd : ∀ (c : ℤ), c ^ 2 = 1 → c ^ d = c := by
        intro c hc
        obtain ⟨m, hm⟩ := hd_odd
        rw [hm, pow_add, pow_mul, hc, one_pow, one_mul, pow_one]
      have hdd_odd : Odd (d * d) := hd_odd.mul hd_odd
      have hsign_eq : (-1 : ℤ) ^ (d * d * (p / 2)) = (-1 : ℤ) ^ (p / 2) := by
        obtain ⟨m, hm⟩ := hdd_odd
        rw [hm, add_mul, one_mul, pow_add, mul_assoc, pow_mul, neg_one_sq, one_pow, one_mul]
      dsimp only [hilbertOdd]
      change (-1 : ℤ) ^ (d * k * (p / 2)) * jacobiSym w0 p ^ d * jacobiSym y0 p ^ k = 1
      rw [hkd_eq, hsign_eq, hneg1, hpow_odd _ hjac_sq_w0, hpow_odd _ hjac_sq_y0, hjac_w0]
      have hneg1_sq : jacobiSym (-1) p ^ 2 = 1 := by
        apply jacobiSym.sq_one; simp
      calc jacobiSym (-1) p * (jacobiSym (-1) p * jacobiSym y0 p) * jacobiSym y0 p
          = jacobiSym (-1) p ^ 2 * jacobiSym y0 p ^ 2 := by ring
        _ = 1 := by rw [hneg1_sq, hjac_sq_y0, mul_one]
  · -- **Subcase 3b(iii): `d < k`**
    have hpd_b2 : (p : ℤ) ^ d ∣ b ^ 2 := by
      have h1 : (p : ℤ) ^ d ∣ 6 * (b ^ 2 - (p : ℤ) ^ d * y0) :=
        ⟨(p : ℤ) ^ (k - d) * w0 * (1 + a), by
          have : (p : ℤ) ^ d * (p : ℤ) ^ (k - d) = (p : ℤ) ^ k := by
            rw [← pow_add, Nat.add_sub_cancel' hdk.le]
          linear_combination -h1a_fac - w0 * (1 + a) * this⟩
      have h2 := (hcop_pow d).dvd_of_dvd_mul_left h1
      have := dvd_add h2 (dvd_mul_right ((p : ℤ) ^ d) y0)
      simpa using this
    have hb_ne0 : b ≠ 0 := by
      intro hb0
      rw [hb0, zero_pow (by norm_num), zero_sub, mul_neg] at h1a_fac
      have hpd1 : (p : ℤ) ^ (d + 1) ∣ 6 * ((p : ℤ) ^ d * y0) := by
        have : 6 * ((p : ℤ) ^ d * y0) = -((p : ℤ) ^ k * w0 * (1 + a)) := by linarith
        rw [this]
        exact dvd_neg.mpr (dvd_mul_of_dvd_left (dvd_mul_of_dvd_left (pow_dvd_pow (p : ℤ) hdk) w0) _)
      have h1 : (p : ℤ) ^ (d + 1) ∣ (p : ℤ) ^ d * y0 := (hcop_pow (d + 1)).dvd_of_dvd_mul_left hpd1
      obtain ⟨q, hq⟩ := h1
      have : (p : ℤ) ∣ y0 := ⟨q, by
        have hpos : (p : ℤ) ^ d ≠ 0 := pow_ne_zero _ (by exact_mod_cast hp.ne_zero)
        apply mul_left_cancel₀ hpos
        rw [hq, pow_succ]; ring⟩
      exact hy0_ndvd this
    have hd_not_succ : ¬ ((p : ℤ) ^ (d + 1) ∣ b ^ 2) := by
      intro hpd1
      have h1 : (p : ℤ) ^ (d + 1) ∣ 6 * ((p : ℤ) ^ d * y0) := by
        have : 6 * ((p : ℤ) ^ d * y0) = 6 * b ^ 2 - (p : ℤ) ^ k * w0 * (1 + a) := by linarith
        rw [this]
        exact dvd_sub (dvd_mul_of_dvd_right hpd1 6)
          (dvd_mul_of_dvd_left (dvd_mul_of_dvd_left (pow_dvd_pow (p : ℤ) hdk) w0) _)
      have h2 : (p : ℤ) ^ (d + 1) ∣ (p : ℤ) ^ d * y0 := (hcop_pow (d + 1)).dvd_of_dvd_mul_left h1
      obtain ⟨q, hq⟩ := h2
      have : (p : ℤ) ∣ y0 := ⟨q, by
        have hpos : (p : ℤ) ^ d ≠ 0 := pow_ne_zero _ (by exact_mod_cast hp.ne_zero)
        apply mul_left_cancel₀ hpos
        rw [hq, pow_succ]; ring⟩
      exact hy0_ndvd this
    set vb := b.natAbs.factorization p
    have hd_eq : d = 2 * vb := by
      have hle : d ≤ 2 * vb := by
        have hnat : p ^ d ∣ b.natAbs ^ 2 := by
          have := Int.dvd_natAbs.mpr hpd_b2
          rw [Int.natAbs_pow] at this; exact Int.natCast_dvd_natCast.mp this
        have h := (hp.pow_dvd_iff_le_factorization (pow_ne_zero 2 (Int.natAbs_ne_zero.mpr hb_ne0))).mp hnat
        rw [Nat.factorization_pow, Finsupp.smul_apply, smul_eq_mul] at h; exact h
      have hlt : 2 * vb < d + 1 := by
        by_contra hge
        have hnat : p ^ (d + 1) ∣ b.natAbs ^ 2 := by
          rw [hp.pow_dvd_iff_le_factorization (pow_ne_zero 2 (Int.natAbs_ne_zero.mpr hb_ne0)),
              Nat.factorization_pow, Finsupp.smul_apply, smul_eq_mul]
          omega
        exact hd_not_succ (Int.dvd_natAbs.mp (by rw [Int.natAbs_pow]; exact Int.natCast_dvd_natCast.mpr hnat))
      omega
    have hd_even : Even d := ⟨vb, by omega⟩
    set b0 := b / (p : ℤ) ^ vb
    have hb_eq : (p : ℤ) ^ vb * b0 = b := Int.mul_ediv_cancel' factor_div_exact
    have hy0_cong : (p : ℤ) ∣ y0 - b0 ^ 2 := by
      have hdiv_eq : (p : ℤ) ^ (k - d) * w0 * (1 + a) = 6 * (b0 ^ 2 - y0) := by
        have hpos : (p : ℤ) ^ d ≠ 0 := pow_ne_zero _ (by exact_mod_cast hp.ne_zero)
        apply mul_left_cancel₀ hpos
        have hb2 : (p : ℤ) ^ d * b0 ^ 2 = b ^ 2 := by
          rw [hd_eq, pow_mul', ← mul_pow, hb_eq]
        have hpk : (p : ℤ) ^ d * (p : ℤ) ^ (k - d) = (p : ℤ) ^ k := by
          rw [← pow_add, Nat.add_sub_cancel' hdk.le]
        linear_combination h1a_fac - 6 * hb2 + w0 * (1 + a) * hpk
      have h6 : (p : ℤ) ∣ 6 * (b0 ^ 2 - y0) := by
        rw [← hdiv_eq]
        exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left (dvd_pow_self (p : ℤ) (by omega)) w0) _
      have h1 := hcop6.dvd_of_dvd_mul_left h6
      exact dvd_neg.mp (by simpa [neg_sub] using h1)
    have hjac_y0 : jacobiSym y0 p = 1 := jacobiSym_eq_one_of_sq_mod hp hy0_ndvd hy0_cong
    dsimp only [hilbertOdd]
    have hsign : Even (d * k * (p / 2)) := Even.mul_right (Even.mul_right hd_even k) _
    rw [hsign.neg_one_pow, hjac_y0, one_pow, pow_even_one _ d hjac_sq_w0 hd_even]
    norm_num

/-! ## 6. Main Theorem: Complete Annihilation of ALL `y ≡ 2 (mod 4)` for ALL `t ≥ 2` -/

/-- **Complete Annihilation of `y ≡ 2 (mod 4)` (Unconditional, Zero External Assumptions)**:
    For every integer `y ≥ 2` with `y % 4 = 2` and every `t ≥ 2` (`n = 2 * t ≥ 4`),
    `x ^ 2 + x + 1 ≠ repunit y (2 * t)`. -/
theorem h2_y_mod4_eq2_impossible {x y t : ℕ} (hy : 2 ≤ y) (hmod4 : y % 4 = 2) (ht : 2 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : False := by
  have heven : Even y := ⟨y / 2, by omega⟩
  obtain ⟨α₀, γ₀, hαγ₀, hα₀, hγ₀⟩ := Eisen.exists_eisen_factorization hy heven (by omega) hsol
  obtain ⟨α, γ, a, b, hαγ, hα, hγ, hZ⟩ :=
    exists_even_omega_associate hy hmod4 hαγ₀ hα₀ hγ₀
  -- Local product over all odd primes is `+1`
  have hprod_one : hilbertProdOdd (y : ℤ) (2 * (1 - a)) = 1 := by
    unfold hilbertProdOdd
    apply Finset.prod_eq_one
    intro p hp
    have hp2 : p ≠ 2 := (Finset.mem_erase.mp hp).1
    have hp_prime : Nat.Prime p := by
      rcases Finset.mem_union.mp (Finset.mem_erase.mp hp).2 with h | h
      · exact Nat.prime_of_mem_primeFactors h
      · exact Nat.prime_of_mem_primeFactors h
    exact hilbertOdd_local_eq_one hy hmod4 ht hsol hαγ hα hγ hZ hp_prime hp2
  -- Global Hilbert reciprocity + mod-16 lock forces the same product to equal `-1`
  have hmod8 : (1 - a) % 8 = (4 - ((y / 2 : ℕ) : ℤ)) % 8 :=
    a_mod_eight_lock hy hmod4 ht hsol hαγ hα hZ
  have hy_eq : (y : ℤ) = 2 * ((y / 2 : ℕ) : ℤ) := by omega
  have hprod_neg : hilbertProdOdd (y : ℤ) (2 * (1 - a)) = -1 := by
    rw [hy_eq]
    exact hilbertProdOdd_even_odd_eq_neg_one (by omega) (by omega) hmod8
  linarith


end GoormaghtighH2YMod4Eq2


-- === DEP: h2_eisenstein_inert_locks.lean ===

/-!
# Goormaghtigh H2 (`n = 2t ≥ 4`) — Theorems Z5-11 & Z5-12: Inert-Prime Eisenstein Reciprocity Locks

Zero `sorry`, zero `nlinarith`, standard axioms only.

Together with `h2_y_mod4_eq2_impossible` (**Theorem Z5-13**, already LEAN-GREEN in
`h2_y_mod4_eq2_kill.lean`, unconditionally killing all `y ≡ 2 (mod 4)` for all `t ≥ 2`),
this module formalizes the inert-prime (`p ≡ 2 (mod 3)`, `p` odd) Frobenius `(p + 1) / 2`
locks in `ℤ[ω] / (p) ≅ 𝔽_{p^2}` on the remaining `4 ∣ y` half:

  1. `eisenMod_pow_succ`:
       For any prime `p` with `p % 3 = 2` and any `z ∈ ℤ[ω]/(p)`,
       `z ^ p = conj z` and `z ^ (p + 1) = ofZMod (norm z)`.
  2. `h2_eisenstein_inert_lock_y_sub_one` (**Theorem Z5-11**):
       For any odd prime `p ≡ 2 (mod 3)` dividing `y - 1`,
       `Z = α^2 - (y - 1) * conj γ ^ 2` satisfies `Z ^ ((p + 1) / 2) = 2` in `ℤ[ω]/(p)`.
  3. `h2_eisenstein_inert_lock_y` (**Theorem Z5-12**):
       For any odd prime `p ≡ 2 (mod 3)` dividing `y`,
       `Z = α^2 - (y - 1) * conj γ ^ 2` satisfies `Z ^ ((p + 1) / 2) = (-1) ^ ((p + 1) / 2)`
       in `ℤ[ω]/(p)`.
  4. `h2_eisenstein_inert_combined`:
       Packages `exists_eisen_factorization`, `eisen_Z_norm`, Z5-11, and Z5-12 for every
       even `y ≥ 2`, `t ≥ 1`.
-/

namespace GoormaghtighH2InertLocks

open GoormaghtighH2YMod4Eq2

/-! ## 1. The Quotient Ring `ℤ[ω] / (p)` (`EisenMod p`) and Frobenius Identity -/

/-- Elements of `ℤ[ω] / (p)` represented as `u + v * ω` with `u, v : ZMod p` and `ω^2 = -ω - 1`. -/
@[ext]
structure EisenMod (p : ℕ) where
  u : ZMod p
  v : ZMod p
  deriving DecidableEq

namespace EisenMod

variable {p : ℕ}

def ofZMod (a : ZMod p) : EisenMod p := ⟨a, 0⟩
def ω : EisenMod p := ⟨0, 1⟩
def conj (z : EisenMod p) : EisenMod p := ⟨z.u - z.v, -z.v⟩
def norm (z : EisenMod p) : ZMod p := z.u ^ 2 - z.u * z.v + z.v ^ 2

instance : Zero (EisenMod p) := ⟨⟨0, 0⟩⟩
instance : One (EisenMod p) := ⟨⟨1, 0⟩⟩
instance : Add (EisenMod p) := ⟨fun a b => ⟨a.u + b.u, a.v + b.v⟩⟩
instance : Neg (EisenMod p) := ⟨fun a => ⟨-a.u, -a.v⟩⟩
instance : Sub (EisenMod p) := ⟨fun a b => ⟨a.u - b.u, a.v - b.v⟩⟩
instance : Mul (EisenMod p) := ⟨fun a b => ⟨a.u * b.u - a.v * b.v, a.u * b.v + a.v * b.u - a.v * b.v⟩⟩


@[simp] theorem zero_u : (0 : EisenMod p).u = 0 := rfl
@[simp] theorem zero_v : (0 : EisenMod p).v = 0 := rfl
@[simp] theorem one_u : (1 : EisenMod p).u = 1 := rfl
@[simp] theorem one_v : (1 : EisenMod p).v = 0 := rfl
@[simp] theorem add_u (a b : EisenMod p) : (a + b).u = a.u + b.u := rfl
@[simp] theorem add_v (a b : EisenMod p) : (a + b).v = a.v + b.v := rfl
@[simp] theorem neg_u (a : EisenMod p) : (-a).u = -a.u := rfl
@[simp] theorem neg_v (a : EisenMod p) : (-a).v = -a.v := rfl
@[simp] theorem sub_u (a b : EisenMod p) : (a - b).u = a.u - b.u := rfl
@[simp] theorem sub_v (a b : EisenMod p) : (a - b).v = a.v - b.v := rfl
@[simp] theorem mul_u (a b : EisenMod p) : (a * b).u = a.u * b.u - a.v * b.v := rfl
@[simp] theorem mul_v (a b : EisenMod p) : (a * b).v = a.u * b.v + a.v * b.u - a.v * b.v := rfl
@[simp] theorem ofZMod_u (a : ZMod p) : (ofZMod a).u = a := rfl
@[simp] theorem ofZMod_v (a : ZMod p) : (ofZMod a).v = 0 := rfl

instance : CommRing (EisenMod p) where
  add := (· + ·)
  add_assoc a b c := by ext <;> simp [add_assoc]
  zero := 0
  zero_add a := by ext <;> simp
  add_zero a := by ext <;> simp
  nsmul := nsmulRec
  neg := (- ·)
  sub := (· - ·)
  sub_eq_add_neg a b := by ext <;> simp [sub_eq_add_neg]
  zsmul := zsmulRec
  neg_add_cancel a := by ext <;> simp
  add_comm a b := by ext <;> simp [add_comm]
  mul := (· * ·)
  mul_assoc a b c := by ext <;> simp <;> ring
  one := 1
  one_mul a := by ext <;> simp
  mul_one a := by ext <;> simp
  left_distrib a b c := by ext <;> simp <;> ring
  right_distrib a b c := by ext <;> simp <;> ring
  zero_mul a := by ext <;> simp
  mul_zero a := by ext <;> simp
  mul_comm a b := by ext <;> simp <;> ring
  natCast n := ⟨(n : ZMod p), 0⟩
  natCast_zero := by ext <;> simp
  natCast_succ n := by ext <;> simp


instance (p : ℕ) [NeZero p] : CharP (EisenMod p) p where
  cast_eq_zero_iff n := by
    constructor
    · intro h
      have hu : (n : ZMod p) = 0 := congr_arg EisenMod.u h
      exact (ZMod.natCast_eq_zero_iff n p).mp hu
    · intro h
      ext
      · exact (ZMod.natCast_eq_zero_iff n p).mpr h
      · rfl

theorem ofZMod_add (a b : ZMod p) : ofZMod (a + b) = ofZMod a + ofZMod b := by ext <;> simp
theorem ofZMod_mul (a b : ZMod p) : ofZMod (a * b) = ofZMod a * ofZMod b := by ext <;> simp
theorem ofZMod_one : ofZMod (1 : ZMod p) = 1 := rfl
theorem ofZMod_pow (a : ZMod p) (k : ℕ) : ofZMod (a ^ k) = (ofZMod a) ^ k := by
  induction k with
  | zero => simp [ofZMod_one]
  | succ k ih => rw [pow_succ, pow_succ, ofZMod_mul, ih]

theorem ω_cube : (ω : EisenMod p) ^ 3 = 1 := by
  ext <;> simp [pow_succ, ω]

theorem mul_conj (z : EisenMod p) : z * conj z = ofZMod (norm z) := by
  ext <;> simp [conj, norm] <;> ring

theorem decomp (z : EisenMod p) : z = ofZMod z.u + ofZMod z.v * ω := by
  ext <;> simp [ω]

/-- Reduction homomorphism `ℤ[ω] →+* ℤ[ω]/(p)`. -/
def ofEisen (p : ℕ) : Eisen →+* EisenMod p where
  toFun z := ⟨(z.u : ZMod p), (z.v : ZMod p)⟩
  map_one' := by ext <;> simp
  map_mul' a b := by ext <;> simp
  map_zero' := by ext <;> simp
  map_add' a b := by ext <;> simp

theorem ofEisen_ofInt (p : ℕ) (n : ℤ) : ofEisen p (Eisen.ofInt n) = ofZMod (n : ZMod p) := by
  ext <;> simp [ofEisen, Eisen.ofInt]

theorem ofEisen_ω (p : ℕ) : ofEisen p Eisen.ω = (ω : EisenMod p) := by
  ext <;> simp [ofEisen, Eisen.ω, ω]

theorem ofEisen_conj (p : ℕ) (z : Eisen) : ofEisen p (Eisen.conj z) = conj (ofEisen p z) := by
  ext <;> simp [ofEisen, Eisen.conj, conj]

theorem ofEisen_norm (p : ℕ) (z : Eisen) : norm (ofEisen p z) = (Eisen.norm z : ZMod p) := by
  dsimp [norm, ofEisen, Eisen.norm]; push_cast; ring

/-- **Frobenius identity for inert primes `p ≡ 2 (mod 3)`**:
    `z ^ p = conj z` for every `z ∈ ℤ[ω]/(p)`. -/
theorem pow_prime_eq_conj {p : ℕ} (hp : Nat.Prime p) (hmod : p % 3 = 2) (z : EisenMod p) :
    z ^ p = conj z := by
  haveI : Fact (Nat.Prime p) := ⟨hp⟩
  haveI : NeZero p := ⟨hp.ne_zero⟩
  have hu : z.u ^ p = z.u := ZMod.pow_card z.u
  have hv : z.v ^ p = z.v := ZMod.pow_card z.v
  have hωp : (ω : EisenMod p) ^ p = ⟨-1, -1⟩ := by
    have h3 : (ω : EisenMod p) ^ (3 * (p / 3) + 2) = ⟨-1, -1⟩ := by
      rw [pow_add, pow_mul, ω_cube, one_pow, one_mul]
      ext <;> simp [sq, ω]
    rwa [show 3 * (p / 3) + 2 = p by omega] at h3
  conv_lhs => rw [decomp z]
  rw [add_pow_char, mul_pow, ← ofZMod_pow, ← ofZMod_pow, hu, hv, hωp]
  ext <;> simp [conj] <;> ring

/-- **Norm-power identity for inert primes `p ≡ 2 (mod 3)`**:
    `z ^ (p + 1) = ofZMod (norm z)` for every `z ∈ ℤ[ω]/(p)`. -/
theorem pow_prime_add_one {p : ℕ} (hp : Nat.Prime p) (hmod : p % 3 = 2) (z : EisenMod p) :
    z ^ (p + 1) = ofZMod (norm z) := by
  rw [pow_succ', pow_prime_eq_conj hp hmod, mul_conj]

end EisenMod

/-! ## 2. Theorems Z5-11 & Z5-12 -/

private theorem repunit_mod_y_sub_one {y : ℕ} (hy : 1 ≤ y) (t : ℕ) :
    ((y : ℤ) - 1) ∣ (y : ℤ) ^ t - 1 := by
  simpa [one_pow] using sub_dvd_pow_sub_pow (y : ℤ) 1 t

private theorem repunit_mod_y {y t : ℕ} (ht : 1 ≤ t) :
    (y : ℤ) ∣ (repunit y t : ℤ) - 1 := by
  obtain ⟨t', rfl⟩ : ∃ t', t = t' + 1 := ⟨t - 1, by omega⟩
  have h : repunit y (t' + 1) = 1 + y * repunit y t' := by
    induction t' with
    | zero => simp [repunit]
    | succ k ih =>
      have h1 : repunit y (k + 2) = repunit y (k + 1) + y ^ (k + 1) := by
        rw [repunit, Finset.sum_range_succ, ← repunit]
      have h2 : repunit y (k + 1) = repunit y k + y ^ k := by
        rw [repunit, Finset.sum_range_succ, ← repunit]
      calc repunit y (k + 2) = repunit y (k + 1) + y ^ (k + 1) := h1
        _ = 1 + y * repunit y k + y ^ (k + 1) := by rw [ih (by omega)]
        _ = 1 + y * (repunit y k + y ^ k) := by rw [pow_succ']; ring
        _ = 1 + y * repunit y (k + 1) := by rw [← h2]
  exact ⟨(repunit y t' : ℤ), by
    have hcast : ((repunit y (t' + 1) : ℕ) : ℤ) = ((1 + y * repunit y t' : ℕ) : ℤ) := by exact_mod_cast h
    push_cast at hcast; linarith⟩

/-- **Theorem Z5-11 (Inert-Prime Lock at `p ∣ y - 1`, `p ≡ 2 (mod 3)` Odd)**:
    For every odd prime `p ≡ 2 (mod 3)` dividing `y - 1`, the Eisenstein lift
    `Z = α^2 - (y - 1) * conj γ ^ 2` satisfies `Z ^ ((p + 1) / 2) = 2` in `ℤ[ω]/(p)`. -/
theorem h2_eisenstein_inert_lock_y_sub_one {y t p : ℕ} {α γ : Eisen}
    (hy : 2 ≤ y) (hp : Nat.Prime p) (hp_odd : Odd p) (hmod : p % 3 = 2)
    (hdvd : p ∣ y - 1)
    (hα : Eisen.norm α = (y : ℤ) ^ t + 1) :
    let Z : Eisen := α ^ 2 - Eisen.ofInt ((y : ℤ) - 1) * Eisen.conj γ ^ 2
    (EisenMod.ofEisen p Z) ^ ((p + 1) / 2) = EisenMod.ofZMod 2 := by
  intro Z
  have hp_z : (p : ℤ) ∣ (y : ℤ) - 1 := by
    have := Int.natCast_dvd_natCast.mpr hdvd
    zify [show 1 ≤ y by omega] at this
    exact this
  have hy1_zero : (((y : ℤ) - 1 : ℤ) : ZMod p) = 0 :=
    (ZMod.intCast_zmod_eq_zero_iff_dvd _ p).mpr hp_z
  have hy_one : (y : ZMod p) = 1 := by
    push_cast at hy1_zero; linear_combination hy1_zero
  have hZ_eq : EisenMod.ofEisen p Z = (EisenMod.ofEisen p α) ^ 2 := by
    dsimp [Z]
    rw [map_sub, map_pow, map_mul, EisenMod.ofEisen_ofInt, hy1_zero]
    have h0 : EisenMod.ofZMod (0 : ZMod p) = 0 := rfl
    rw [h0, zero_mul, sub_zero]
  have h2k : 2 * ((p + 1) / 2) = p + 1 := by obtain ⟨k, rfl⟩ := hp_odd; omega
  have hnormα : EisenMod.norm (EisenMod.ofEisen p α) = 2 := by
    rw [EisenMod.ofEisen_norm, hα]
    push_cast; rw [hy_one, one_pow]; ring
  rw [hZ_eq, ← pow_mul, h2k, EisenMod.pow_prime_add_one hp hmod, hnormα]

/-- **Theorem Z5-12 (Inert-Prime Lock at `p ∣ y`, `p ≡ 2 (mod 3)` Odd)**:
    For every odd prime `p ≡ 2 (mod 3)` dividing `y`, the Eisenstein lift
    `Z = α^2 - (y - 1) * conj γ ^ 2` satisfies `Z ^ ((p + 1) / 2) = (-1) ^ ((p + 1) / 2)`
    in `ℤ[ω]/(p)`. -/
theorem h2_eisenstein_inert_lock_y {x y t p : ℕ} {α γ : Eisen}
    (hy : 2 ≤ y) (ht : 1 ≤ t) (hp : Nat.Prime p) (hp_odd : Odd p) (hmod : p % 3 = 2)
    (hdvd : p ∣ y)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t))
    (hαγ : α * γ = Eisen.ofInt (x : ℤ) - Eisen.ω)
    (hγ : Eisen.norm γ = (repunit y t : ℤ)) :
    let Z : Eisen := α ^ 2 - Eisen.ofInt ((y : ℤ) - 1) * Eisen.conj γ ^ 2
    (EisenMod.ofEisen p Z) ^ ((p + 1) / 2) = EisenMod.ofZMod ((-1 : ZMod p) ^ ((p + 1) / 2)) := by
  intro Z
  haveI : Fact (Nat.Prime p) := ⟨hp⟩
  have hp_z : (p : ℤ) ∣ (y : ℤ) := Int.natCast_dvd_natCast.mpr hdvd
  have hy_zero : (y : ZMod p) = 0 :=
    (ZMod.natCast_eq_zero_iff y p).mpr hdvd
  have hrep_one : (repunit y t : ZMod p) = 1 := by
    have h0 : (((repunit y t : ℤ) - 1 : ℤ) : ZMod p) = 0 :=
      (ZMod.intCast_zmod_eq_zero_iff_dvd _ p).mpr (dvd_trans hp_z (repunit_mod_y ht))
    push_cast at h0; linear_combination h0
  have hrep2t_one : (repunit y (2 * t) : ZMod p) = 1 := by
    have h0 : (((repunit y (2 * t) : ℤ) - 1 : ℤ) : ZMod p) = 0 :=
      (ZMod.intCast_zmod_eq_zero_iff_dvd _ p).mpr (dvd_trans hp_z (repunit_mod_y (by omega)))
    push_cast at h0; linear_combination h0
  -- Global identity: `γ^2 * Z = (x - ω)^2 - (y - 1) * (repunit y t)^2`
  have hγ2Z : γ ^ 2 * Z = (Eisen.ofInt (x : ℤ) - Eisen.ω) ^ 2 -
      Eisen.ofInt ((y : ℤ) - 1) * Eisen.ofInt (repunit y t : ℤ) ^ 2 := by
    dsimp [Z]
    have hγc : γ * Eisen.conj γ = Eisen.ofInt (repunit y t : ℤ) := by
      rw [Eisen.mul_conj, hγ]
    linear_combination (α * γ + (Eisen.ofInt (x : ℤ) - Eisen.ω)) * hαγ -
      Eisen.ofInt ((y : ℤ) - 1) * (γ * Eisen.conj γ + Eisen.ofInt (repunit y t : ℤ)) * hγc
  -- `x * (x + 1) = 0` in `ZMod p`
  have hx_cases : (x : ZMod p) = 0 ∨ (x : ZMod p) = -1 := by
    have hcast : ((x ^ 2 + x + 1 : ℕ) : ZMod p) = ((repunit y (2 * t) : ℕ) : ZMod p) :=
      congr_arg (Nat.cast (R := ZMod p)) hsol
    push_cast at hcast
    have hrep2t_nat : ((repunit y (2 * t) : ℕ) : ZMod p) = 1 := by simpa using hrep2t_one
    rw [hrep2t_nat] at hcast
    have hmul : (x : ZMod p) * ((x : ZMod p) + 1) = 0 := by linear_combination hcast
    rcases mul_eq_zero.mp hmul with h0 | h1
    · exact Or.inl h0
    · exact Or.inr (by linear_combination h1)
  -- Reduce `γ^2 * Z` to `EisenMod p`
  have hmod_eq : (EisenMod.ofEisen p γ) ^ 2 * EisenMod.ofEisen p Z =
      (EisenMod.ofZMod (x : ZMod p) - EisenMod.ω) ^ 2 + 1 := by
    have h := congr_arg (EisenMod.ofEisen p) hγ2Z
    simp only [map_mul, map_sub, map_pow, EisenMod.ofEisen_ofInt, EisenMod.ofEisen_ω] at h
    have hy1 : (((y : ℤ) - 1 : ℤ) : ZMod p) = -1 := by push_cast; rw [hy_zero]; ring
    have hrep_z : ((repunit y t : ℤ) : ZMod p) = 1 := by simpa using hrep_one
    rw [hy1, hrep_z] at h
    have h1 : EisenMod.ofZMod (1 : ZMod p) = 1 := rfl
    have hm1 : EisenMod.ofZMod (-1 : ZMod p) = -1 := by ext <;> simp
    rw [h1, hm1] at h
    simpa [sub_neg_eq_add] using h
  -- `(x - ω)^2 + 1 = (-1) * ω` or `(-1) * ω^2`
  have hω_rhs : (EisenMod.ofZMod (x : ZMod p) - EisenMod.ω) ^ 2 + 1 =
      EisenMod.ofZMod (-1 : ZMod p) * EisenMod.ω ∨
      (EisenMod.ofZMod (x : ZMod p) - EisenMod.ω) ^ 2 + 1 =
      EisenMod.ofZMod (-1 : ZMod p) * EisenMod.ω ^ 2 := by
    rcases hx_cases with hx0 | hxm1
    · left; rw [hx0]; ext <;> simp [sq, EisenMod.ω]
    · right; rw [hxm1]; ext <;> simp [sq, EisenMod.ω]
  -- Raise both sides to `(p + 1) / 2`
  have h2k : 2 * ((p + 1) / 2) = p + 1 := by obtain ⟨k, rfl⟩ := hp_odd; omega
  have h3k : 3 ∣ (p + 1) / 2 := by
    obtain ⟨k, hk⟩ := hp_odd
    exact ⟨(k + 1) / 3, by omega⟩
  have hωk : (EisenMod.ω : EisenMod p) ^ ((p + 1) / 2) = 1 := by
    obtain ⟨q, hq⟩ := h3k
    rw [hq, pow_mul, EisenMod.ω_cube, one_pow]
  have hγ_pow : ((EisenMod.ofEisen p γ) ^ 2) ^ ((p + 1) / 2) = 1 := by
    have hrep_z : ((repunit y t : ℤ) : ZMod p) = 1 := by simpa using hrep_one
    rw [← pow_mul, h2k, EisenMod.pow_prime_add_one hp hmod, EisenMod.ofEisen_norm, hγ, hrep_z]
    rfl
  have hpow := congr_arg (fun a : EisenMod p => a ^ ((p + 1) / 2)) hmod_eq
  rw [mul_pow, hγ_pow, one_mul] at hpow
  rw [hpow]
  rcases hω_rhs with h1 | h2
  · rw [h1, mul_pow, hωk, mul_one, ← EisenMod.ofZMod_pow]
  · rw [h2, mul_pow, ← pow_mul, mul_comm 2 _, pow_mul, hωk, one_pow, mul_one, ← EisenMod.ofZMod_pow]

/-- **Combined Full-Spectrum Inert-Prime Lock (Z5-11 + Z5-12)**:
    Every H2 solution `x^2 + x + 1 = repunit y (2 * t)` (`y ≥ 2` even, `t ≥ 1`) produces
    an Eisenstein integer `Z ∈ ℤ[ω]` of norm `3 * y + 1` simultaneously satisfying:
    - Theorem Z5-11 (`Z ^ ((p + 1) / 2) = 2` in `ℤ[ω]/(p)`) for every odd prime `p ≡ 2 (mod 3)` dividing `y - 1`,
    - Theorem Z5-12 (`Z ^ ((p + 1) / 2) = (-1) ^ ((p + 1) / 2)` in `ℤ[ω]/(p)`) for every odd prime `p ≡ 2 (mod 3)` dividing `y`. -/
theorem h2_eisenstein_inert_combined {x y t : ℕ} (hy : 2 ≤ y) (heven : Even y) (ht : 1 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) :
    ∃ Z : Eisen, Eisen.norm Z = 3 * (y : ℤ) + 1 ∧
      (∀ p : ℕ, Nat.Prime p → Odd p → p % 3 = 2 → p ∣ y - 1 →
        (EisenMod.ofEisen p Z) ^ ((p + 1) / 2) = EisenMod.ofZMod 2) ∧
      (∀ p : ℕ, Nat.Prime p → Odd p → p % 3 = 2 → p ∣ y →
        (EisenMod.ofEisen p Z) ^ ((p + 1) / 2) = EisenMod.ofZMod ((-1 : ZMod p) ^ ((p + 1) / 2))) := by
  obtain ⟨α, γ, hαγ, hα, hγ⟩ := Eisen.exists_eisen_factorization hy heven ht hsol
  refine ⟨α ^ 2 - Eisen.ofInt ((y : ℤ) - 1) * Eisen.conj γ ^ 2,
    eisen_Z_norm hy hαγ hα hγ,
    fun p hp hp_odd hmod hdvd => h2_eisenstein_inert_lock_y_sub_one hy hp hp_odd hmod hdvd hα,
    fun p hp hp_odd hmod hdvd => h2_eisenstein_inert_lock_y hy ht hp hp_odd hmod hdvd hsol hαγ hγ⟩


end GoormaghtighH2InertLocks

-- === TARGET: h2_eisenstein_split_and_ternary.lean ===

/-!
# Goormaghtigh H2 (`n = 2t ≥ 4`) — Split-Prime Locks (Z5-6, Z5-7) & General Ternary Form `C(3C - 4) + B^2 = 4y`

Zero `sorry`, zero `nlinarith`, standard axioms only.

Complements `h2_eisenstein_inert_locks.lean` (Z5-11, Z5-12) and `h2_y_mod4_eq2_kill.lean` (Z5-13)
by formalizing the remaining theorems from the full-spectrum Eisenstein stack for ALL even `y ≥ 2`
(including the open `4 ∣ y` slice):

  1. `h2_eisenstein_split_lock_y_sub_one` (**Theorem Z5-6**):
       For every prime `p ∣ y - 1` and every `ωp ∈ ZMod p` with `ωp^2 + ωp + 1 = 0`,
       `φ_ωp(Z)` is a square in `ZMod p`.
  2. `h2_eisenstein_split_lock_y` (**Theorem Z5-7**):
       For every prime `p ∣ y` and every `ωp ∈ ZMod p` with `ωp^2 + ωp + 1 = 0`,
       `-φ_ωp(Z)` is a nonzero square in `ZMod p`.
  3. `h2_eisenstein_ternary_and_legendre`:
       For EVERY even `y ≥ 2` and `t ≥ 1` (including `4 ∣ y`), any H2 solution
       `x^2 + x + 1 = repunit y (2 * t)` yields an odd-trace Eisenstein lift `Z` with
       `A = 2 * Z.u - Z.v` odd, `B = Z.v`, `3 * C = A + 2` (`C` odd nonzero), satisfying:
       * `C * (3 * C - 4) + B ^ 2 = 4 * y`, AND
       * `jacobiSym C p = 1` for EVERY odd prime `p ∣ y` with `p ∤ C`
         (covering `p = 3`, split `p ≡ 1 (mod 3)`, and inert `p ≡ 2 (mod 3)`).
-/

namespace GoormaghtighH2SplitTernary

open GoormaghtighH2YMod4Eq2
open GoormaghtighH2InertLocks

/-! ## 1. Split-Prime Homomorphism `φ : ℤ[ω] → ZMod p` and Theorems Z5-6 & Z5-7 -/

/-- Evaluation homomorphism `ℤ[ω] → ZMod p` sending `ω ↦ ωp` (for `ωp^2 + ωp + 1 = 0`). -/
def evalEisen {p : ℕ} (ωp : ZMod p) (z : Eisen) : ZMod p :=
  (z.u : ZMod p) + (z.v : ZMod p) * ωp

private theorem evalEisen_add {p : ℕ} (ωp : ZMod p) (a b : Eisen) :
    evalEisen ωp (a + b) = evalEisen ωp a + evalEisen ωp b := by
  dsimp [evalEisen]; push_cast; ring

private theorem evalEisen_sub {p : ℕ} (ωp : ZMod p) (a b : Eisen) :
    evalEisen ωp (a - b) = evalEisen ωp a - evalEisen ωp b := by
  dsimp [evalEisen]
  rw [show (a - b).u = a.u - b.u from rfl, show (a - b).v = a.v - b.v from rfl]
  push_cast; ring

private theorem evalEisen_mul {p : ℕ} {ωp : ZMod p} (hω : ωp ^ 2 + ωp + 1 = 0) (a b : Eisen) :
    evalEisen ωp (a * b) = evalEisen ωp a * evalEisen ωp b := by
  dsimp [evalEisen]; push_cast
  linear_combination -((a.v : ZMod p) * (b.v : ZMod p)) * hω

private theorem evalEisen_pow {p : ℕ} {ωp : ZMod p} (hω : ωp ^ 2 + ωp + 1 = 0) (a : Eisen) :
    ∀ n : ℕ, evalEisen ωp (a ^ n) = (evalEisen ωp a) ^ n
  | 0 => by dsimp [evalEisen]; simp
  | n + 1 => by rw [pow_succ, pow_succ, evalEisen_mul hω, evalEisen_pow hω a n]

private theorem evalEisen_ofInt {p : ℕ} (ωp : ZMod p) (n : ℤ) :
    evalEisen ωp (Eisen.ofInt n) = (n : ZMod p) := by
  dsimp [evalEisen, Eisen.ofInt]; ring

private theorem evalEisen_ω {p : ℕ} (ωp : ZMod p) :
    evalEisen ωp Eisen.ω = ωp := by
  dsimp [evalEisen, Eisen.ω]; ring

private theorem evalEisen_conj {p : ℕ} {ωp : ZMod p} (hω : ωp ^ 2 + ωp + 1 = 0) (a : Eisen) :
    evalEisen ωp a * evalEisen ωp (Eisen.conj a) = (Eisen.norm a : ZMod p) := by
  rw [← evalEisen_mul hω, Eisen.mul_conj, evalEisen_ofInt]

/-- **Theorem Z5-6 (Split-Prime Lock at `p ∣ y - 1`)**:
    For every prime `p ∣ y - 1` and every `ωp ∈ ZMod p` with `ωp^2 + ωp + 1 = 0`,
    `evalEisen ωp Z` is a square in `ZMod p`. -/
theorem h2_eisenstein_split_lock_y_sub_one {y p : ℕ} {α γ : Eisen} {ωp : ZMod p}
    (hy : 2 ≤ y) (hdvd : p ∣ y - 1) (hω : ωp ^ 2 + ωp + 1 = 0) :
    let Z : Eisen := α ^ 2 - Eisen.ofInt ((y : ℤ) - 1) * Eisen.conj γ ^ 2
    IsSquare (evalEisen ωp Z) := by
  intro Z
  have hp_z : (p : ℤ) ∣ (y : ℤ) - 1 := by
    have := Int.natCast_dvd_natCast.mpr hdvd
    zify [show 1 ≤ y by omega] at this
    exact this
  have hy1_zero : (((y : ℤ) - 1 : ℤ) : ZMod p) = 0 :=
    (ZMod.intCast_zmod_eq_zero_iff_dvd _ p).mpr hp_z
  refine ⟨evalEisen ωp α, ?_⟩
  dsimp [Z]
  rw [evalEisen_sub, evalEisen_pow hω, evalEisen_mul hω, evalEisen_ofInt, hy1_zero,
      zero_mul, sub_zero, sq]

private theorem repunit_mod_p_one {y n p : ℕ} (hn : 1 ≤ n) (hpy : p ∣ y) :
    (repunit y n : ZMod p) = 1 := by
  obtain ⟨n', rfl⟩ : ∃ n', n = n' + 1 := ⟨n - 1, by omega⟩
  dsimp [repunit]
  rw [Finset.sum_range_succ', pow_zero]; push_cast
  have hyp : (y : ZMod p) = 0 := (ZMod.natCast_eq_zero_iff y p).mpr hpy
  have hsum0 : ∑ k ∈ Finset.range n', (y : ZMod p) ^ (k + 1) = 0 :=
    Finset.sum_eq_zero fun k _ => by rw [pow_succ', hyp, zero_mul]
  rw [hsum0, zero_add]

/-- **Theorem Z5-7 (Split-Prime Lock at `p ∣ y`)**:
    For every prime `p ∣ y` and every `ωp ∈ ZMod p` with `ωp^2 + ωp + 1 = 0`,
    `-evalEisen ωp Z` is a nonzero square in `ZMod p`. -/
theorem h2_eisenstein_split_lock_y {x y t p : ℕ} {α γ : Eisen} {ωp : ZMod p}
    (ht : 1 ≤ t) (hp : Nat.Prime p) (hpy : p ∣ y) (hω : ωp ^ 2 + ωp + 1 = 0)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t))
    (hαγ : α * γ = Eisen.ofInt (x : ℤ) - Eisen.ω)
    (hγ : Eisen.norm γ = (repunit y t : ℤ)) :
    let Z : Eisen := α ^ 2 - Eisen.ofInt ((y : ℤ) - 1) * Eisen.conj γ ^ 2
    ∃ w : ZMod p, w ≠ 0 ∧ evalEisen ωp Z = -w ^ 2 := by
  intro Z
  haveI : Fact (Nat.Prime p) := ⟨hp⟩
  have hω3 : ωp ^ 3 = 1 := by linear_combination (ωp - 1) * hω
  have hyp : (y : ZMod p) = 0 := (ZMod.natCast_eq_zero_iff y p).mpr hpy
  have hR1 : (repunit y t : ZMod p) = 1 := repunit_mod_p_one ht hpy
  have hx_mod : (x : ZMod p) = 0 ∨ (x : ZMod p) = -1 := by
    have h1 : ((x ^ 2 + x + 1 : ℕ) : ZMod p) = 1 := by
      rw [hsol]; exact repunit_mod_p_one (by omega) hpy
    push_cast at h1
    rcases mul_eq_zero.mp (by linear_combination h1 : (x : ZMod p) * ((x : ZMod p) + 1) = 0) with h0 | h1'
    · exact Or.inl h0
    · exact Or.inr (by linear_combination h1')
  have hγ2Z : γ ^ 2 * Z = (Eisen.ofInt (x : ℤ) - Eisen.ω) ^ 2 -
      Eisen.ofInt ((y : ℤ) - 1) * Eisen.ofInt (repunit y t : ℤ) ^ 2 := by
    dsimp [Z]
    have hγc : γ * Eisen.conj γ = Eisen.ofInt (repunit y t : ℤ) := by rw [Eisen.mul_conj, hγ]
    linear_combination (α * γ + (Eisen.ofInt (x : ℤ) - Eisen.ω)) * hαγ -
      Eisen.ofInt ((y : ℤ) - 1) * (γ * Eisen.conj γ + Eisen.ofInt (repunit y t : ℤ)) * hγc
  have hφ_γ2Z : evalEisen ωp γ ^ 2 * evalEisen ωp Z = -ωp ∨
      evalEisen ωp γ ^ 2 * evalEisen ωp Z = -ωp ^ 2 := by
    have h1 := congr_arg (evalEisen ωp) hγ2Z
    simp only [evalEisen_mul hω, evalEisen_pow hω, evalEisen_sub, evalEisen_ofInt, evalEisen_ω] at h1
    have hR1_z : ((repunit y t : ℤ) : ZMod p) = 1 := by simpa using hR1
    have hy1 : (((y : ℤ) - 1 : ℤ) : ZMod p) = -1 := by push_cast; rw [hyp]; ring
    rw [hy1, hR1_z] at h1; push_cast at h1
    rcases hx_mod with hx0 | hx1
    · rw [hx0] at h1; left; linear_combination h1 + hω
    · rw [hx1] at h1; right; linear_combination h1 + 2 * hω
  have hφγ_ne : evalEisen ωp γ ≠ 0 := by
    intro h0
    have h1 := evalEisen_conj hω γ
    rw [h0, zero_mul, hγ] at h1
    have hR1_z : ((repunit y t : ℤ) : ZMod p) = 1 := by simpa using hR1
    rw [hR1_z] at h1
    exact zero_ne_one h1
  have hω_ne : ωp ≠ 0 := by intro h0; rw [h0] at hω3; norm_num at hω3
  rcases hφ_γ2Z with h1 | h2
  · refine ⟨ωp ^ 2 * (evalEisen ωp γ)⁻¹, mul_ne_zero (pow_ne_zero 2 hω_ne) (inv_ne_zero hφγ_ne), ?_⟩
    have hinv := mul_inv_cancel₀ hφγ_ne
    have hω4 : (ωp ^ 2) ^ 2 = ωp := by linear_combination ωp * hω3
    linear_combination ((evalEisen ωp γ)⁻¹) ^ 2 * h1 -
      evalEisen ωp Z * (1 + evalEisen ωp γ * (evalEisen ωp γ)⁻¹) * hinv +
      ((evalEisen ωp γ)⁻¹) ^ 2 * hω4
  · refine ⟨ωp * (evalEisen ωp γ)⁻¹, mul_ne_zero hω_ne (inv_ne_zero hφγ_ne), ?_⟩
    have hinv := mul_inv_cancel₀ hφγ_ne
    linear_combination ((evalEisen ωp γ)⁻¹) ^ 2 * h2 -
      evalEisen ωp Z * (1 + evalEisen ωp γ * (evalEisen ωp γ)⁻¹) * hinv

/-! ## 2. Full-Spectrum Legendre Lock `(C / p) = +1` & Odd-Trace Ternary Form `C(3C - 4) + B^2 = 4y` -/

private theorem jacobi_neg_three_local {p : ℕ} (hp : Nat.Prime p) (hp5 : 5 ≤ p) :
    jacobiSym (-3 : ℤ) p = if p % 3 = 1 then 1 else -1 := by
  have hp_odd : Odd p := hp.odd_of_ne_two (by omega)
  have h3_odd : Odd 3 := by decide
  have hmul : jacobiSym (-3 : ℤ) p = jacobiSym (-1 : ℤ) p * jacobiSym 3 p := by
    rw [← jacobiSym.mul_left]; norm_num
  have hqr := jacobiSym.quadratic_reciprocity h3_odd hp_odd
  have hneg1 := jacobiSym.at_neg_one hp_odd
  have hchi4 : ZMod.χ₄ p * ZMod.χ₄ p = 1 := by
    have : p % 4 = 1 ∨ p % 4 = 3 := by obtain ⟨k, rfl⟩ := hp_odd; omega
    rcases this with h1 | h3
    · rw [ZMod.χ₄_nat_one_mod_four h1]; norm_num
    · rw [ZMod.χ₄_nat_three_mod_four h3]; norm_num
  have h3p : jacobiSym 3 p = ZMod.χ₄ p * jacobiSym (p : ℤ) 3 := by
    rw [show (3 : ℤ) = ((3 : ℕ) : ℤ) by rfl, hqr]
    have hpow : (-1 : ℤ) ^ (3 / 2 * (p / 2)) = ZMod.χ₄ p := by
      have : p % 4 = 1 ∨ p % 4 = 3 := by obtain ⟨k, rfl⟩ := hp_odd; omega
      rcases this with h1 | h3
      · rw [ZMod.χ₄_nat_one_mod_four h1]
        have : 3 / 2 * (p / 2) = 2 * (p / 4) := by omega
        rw [this, pow_mul]; norm_num
      · rw [ZMod.χ₄_nat_three_mod_four h3]
        have : 3 / 2 * (p / 2) = 2 * (p / 4) + 1 := by omega
        rw [this, pow_succ, pow_mul]; norm_num
    rw [hpow]
  rw [hmul, hneg1, h3p, ← mul_assoc, hchi4, one_mul, jacobiSym.mod_left]
  have hp_ne0 : p % 3 ≠ 0 := by
    intro h0
    have hd : 3 ∣ p := Nat.dvd_of_mod_eq_zero h0
    have := (Nat.prime_dvd_prime_iff_eq (by decide : Nat.Prime 3) hp).mp hd
    omega
  have h12 : p % 3 = 1 ∨ p % 3 = 2 := by omega
  rcases h12 with h1 | h2
  · rw [if_pos h1, show ((p : ℤ) % (3 : ℕ)) = 1 by exact_mod_cast h1]; simp
  · rw [if_neg (by omega), show ((p : ℤ) % (3 : ℕ)) = 2 by exact_mod_cast h2, jacobiSym.at_two (by decide)]; decide

/-- Full-spectrum Legendre lock: for EVERY odd prime `p ∣ y` with `p ∤ C`, `jacobiSym C p = 1`. -/
theorem jacobi_C_eq_one_at_prime_dvd_y {x y t p : ℕ} {α γ : Eisen} {A B C : ℤ}
    (hy : 2 ≤ y) (ht : 1 ≤ t) (hp : Nat.Prime p) (hp_odd : Odd p) (hpy : p ∣ y)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t))
    (hαγ : α * γ = Eisen.ofInt (x : ℤ) - Eisen.ω)
    (hα : Eisen.norm α = (y : ℤ) ^ t + 1)
    (hγ : Eisen.norm γ = (repunit y t : ℤ))
    (hA : A = 2 * (α ^ 2 - Eisen.ofInt ((y : ℤ) - 1) * Eisen.conj γ ^ 2).u -
        (α ^ 2 - Eisen.ofInt ((y : ℤ) - 1) * Eisen.conj γ ^ 2).v)
    (hB : B = (α ^ 2 - Eisen.ofInt ((y : ℤ) - 1) * Eisen.conj γ ^ 2).v)
    (hC : 3 * C = A + 2)
    (hquad : C * (3 * C - 4) + B ^ 2 = 4 * (y : ℤ))
    (hpC : ¬ (p : ℤ) ∣ C) :
    jacobiSym C p = 1 := by
  set Z : Eisen := α ^ 2 - Eisen.ofInt ((y : ℤ) - 1) * Eisen.conj γ ^ 2
  haveI : Fact (Nat.Prime p) := ⟨hp⟩
  rw [← jacobiSym.legendreSym.to_jacobiSym]
  by_cases hp3 : p = 3
  · subst hp3
    have hB3 : ¬ (3 : ℤ) ∣ B := by
      intro ⟨q, hq⟩; obtain ⟨qy, hqy⟩ := hpy
      have h1 : (3 : ℤ) ∣ 4 * C := ⟨C ^ 2 + 3 * q ^ 2 - 4 * (qy : ℤ), by
        rw [hq] at hquad; have hyz : (y : ℤ) = 3 * (qy : ℤ) := by exact_mod_cast hqy
        rw [hyz] at hquad; linear_combination -hquad⟩
      exact hpC ((by decide : IsCoprime (3 : ℤ) 4).dvd_of_dvd_mul_left h1)
    have hCmod3 : C % 3 = 1 := by
      obtain ⟨qy, hqy⟩ := hpy
      have hyz : (y : ℤ) = 3 * (qy : ℤ) := by exact_mod_cast hqy
      rw [hyz] at hquad
      have hB12 : B % 3 = 1 ∨ B % 3 = 2 := by omega
      have hBsq : B ^ 2 % 3 = 1 := by
        rcases hB12 with h1 | h2
        · have h := (show B = 3 * (B / 3) + 1 by omega)
          have : B ^ 2 = 3 * (3 * (B / 3) ^ 2 + 2 * (B / 3)) + 1 := by
            linear_combination (B + 3 * (B / 3) + 1) * h
          omega
        · have h := (show B = 3 * (B / 3) + 2 by omega)
          have : B ^ 2 = 3 * (3 * (B / 3) ^ 2 + 4 * (B / 3) + 1) + 1 := by
            linear_combination (B + 3 * (B / 3) + 2) * h
          omega
      have hquad_exp : 3 * (C ^ 2) - 4 * C + B ^ 2 = 3 * (4 * (qy : ℤ)) := by linear_combination hquad
      omega
    have hC_cast : (C : ZMod 3) = 1 := by
      have h0 := (ZMod.intCast_zmod_eq_zero_iff_dvd (C - 1) 3).mpr ⟨C / 3, by omega⟩
      push_cast at h0; linear_combination h0
    rw [legendreSym.eq_one_iff]
    · rw [hC_cast]; exact ⟨1, by ring⟩
    · rw [hC_cast]; exact one_ne_zero
  · have hp5 : 5 ≤ p := by obtain ⟨k, rfl⟩ := hp_odd; have := hp.two_le; omega
    have hNZ : Eisen.norm Z = 3 * (y : ℤ) + 1 := eisen_Z_norm hy hαγ hα hγ
    have hyp : (y : ZMod p) = 0 := (ZMod.natCast_eq_zero_iff y p).mpr hpy
    have hCne0 : (C : ZMod p) ≠ 0 := fun h => hpC ((ZMod.intCast_zmod_eq_zero_iff_dvd C p).mp h)
    have h3ne0 : (3 : ZMod p) ≠ 0 := by
      intro h0; have := Nat.le_of_dvd (by omega) ((ZMod.natCast_eq_zero_iff 3 p).mp (by simpa using h0)); omega
    have h2ne0 : (2 : ZMod p) ≠ 0 := by
      intro h0; have := Nat.le_of_dvd (by omega) ((ZMod.natCast_eq_zero_iff 2 p).mp (by simpa using h0)); omega
    have h3Cne0 : ((3 * C : ℤ) : ZMod p) ≠ 0 := by push_cast; exact mul_ne_zero h3ne0 hCne0
    have hneg3 := jacobi_neg_three_local hp hp5
    rw [← jacobiSym.legendreSym.to_jacobiSym] at hneg3
    have hp_mod3 : p % 3 = 1 ∨ p % 3 = 2 := by
      have : p % 3 ≠ 0 := by
        intro h0
        have := (Nat.prime_dvd_prime_iff_eq (by decide : Nat.Prime 3) hp).mp (Nat.dvd_of_mod_eq_zero h0)
        omega
      omega
    rcases hp_mod3 with hp1 | hp2
    · -- Split case `p ≡ 1 (mod 3)`: direct square root via Theorem Z5-7!
      rw [if_pos hp1] at hneg3
      have hsq_n3 : IsSquare (-3 : ZMod p) := by
        have hne : ((-3 : ℤ) : ZMod p) ≠ 0 := by push_cast; exact neg_ne_zero.mpr h3ne0
        simpa using (legendreSym.eq_one_iff p hne).mp hneg3
      obtain ⟨r3, hr3⟩ := hsq_n3
      have hr3_sq : r3 ^ 2 = -3 := by rw [sq]; exact hr3.symm
      have hr3_ne : r3 ≠ 0 := by
        intro h0; rw [h0] at hr3_sq; norm_num at hr3_sq; exact h3ne0 (by linear_combination hr3_sq)
      set ωp : ZMod p := (-1 + r3) * (2 : ZMod p)⁻¹
      have hinv2 : (2 : ZMod p) * (2 : ZMod p)⁻¹ = 1 := mul_inv_cancel₀ h2ne0
      have hω : ωp ^ 2 + ωp + 1 = 0 := by
        have h4 : (2 * 2 : ZMod p) * (ωp ^ 2 + ωp + 1) = 0 := by
          dsimp [ωp]
          linear_combination hr3_sq + (r3 ^ 2 - 2 * r3 + 1) * ((2 : ZMod p) * (2 : ZMod p)⁻¹ + 1) * hinv2 +
            2 * (-1 + r3) * hinv2
        exact (mul_eq_zero.mp h4).resolve_left (mul_ne_zero h2ne0 h2ne0)
      obtain ⟨w, hw_ne, hZ_eq⟩ := h2_eisenstein_split_lock_y ht hp hpy hω hsol hαγ hγ
      have hZ_norm1 : evalEisen ωp Z * evalEisen ωp (Eisen.conj Z) = 1 := by
        rw [evalEisen_conj hω, hNZ]; push_cast; rw [hyp]; ring
      have hZ_tr : evalEisen ωp Z + evalEisen ωp (Eisen.conj Z) = (A : ZMod p) := by
        dsimp [evalEisen, Eisen.conj]; rw [hA]; push_cast; ring
      have hZplus1_sq : (evalEisen ωp Z + 1) ^ 2 = (C : ZMod p) * (r3 * w) ^ 2 := by
        have hA2 : (A : ZMod p) + 2 = 3 * (C : ZMod p) := by
          have := congr_arg (Int.cast (R := ZMod p)) hC; push_cast at this; exact this.symm
        calc (evalEisen ωp Z + 1) ^ 2
            = evalEisen ωp Z * (evalEisen ωp Z + evalEisen ωp (Eisen.conj Z) + 2) := by
              linear_combination -hZ_norm1
          _ = evalEisen ωp Z * (3 * (C : ZMod p)) := by rw [hZ_tr, hA2]
          _ = (-w ^ 2) * (3 * (C : ZMod p)) := by rw [hZ_eq]
          _ = (C : ZMod p) * (r3 * w) ^ 2 := by linear_combination -((C : ZMod p) * w ^ 2) * hr3_sq
      rw [legendreSym.eq_one_iff p hCne0]
      refine ⟨(evalEisen ωp Z + 1) * (r3 * w)⁻¹, ?_⟩
      have hinv := mul_inv_cancel₀ (mul_ne_zero hr3_ne hw_ne)
      rw [← sq]
      linear_combination -(((r3 * w)⁻¹) ^ 2) * hZplus1_sq -
        (C : ZMod p) * (1 + r3 * w * (r3 * w)⁻¹) * hinv
    · -- Inert case `p ≡ 2 (mod 3)`: direct from Theorem Z5-12!
      rw [if_neg (by omega)] at hneg3
      have hZm := h2_eisenstein_inert_lock_y hy ht hp hp_odd hp2 hpy hsol hαγ hγ
      set eZ : EisenMod p := EisenMod.ofEisen p Z
      set m : ℕ := (p + 1) / 2
      have h2m : 2 * m = p + 1 := by obtain ⟨k, rfl⟩ := hp_odd; dsimp [m]; omega
      have hZ_norm : eZ * EisenMod.conj eZ = 1 := by
        rw [EisenMod.mul_conj, EisenMod.ofEisen_norm, hNZ]
        ext <;> simp [EisenMod.ofZMod, hyp]
      have hZ_tr : eZ + EisenMod.conj eZ = EisenMod.ofZMod (A : ZMod p) := by
        ext <;> dsimp [eZ, EisenMod.ofEisen, EisenMod.conj, EisenMod.ofZMod]
        · rw [hA]; push_cast; ring
        · ring
      have hA2 : (A : ZMod p) + 2 = ((3 * C : ℤ) : ZMod p) := by
        have := congr_arg (Int.cast (R := ZMod p)) hC; push_cast at this ⊢; exact this.symm
      have hZplus1_sq : (eZ + 1) ^ 2 = EisenMod.ofZMod ((3 * C : ℤ) : ZMod p) * eZ := by
        have h2sc : (2 : EisenMod p) = EisenMod.ofZMod 2 := by
          rw [show (2 : EisenMod p) = 1 + 1 by ring, show (2 : ZMod p) = 1 + 1 by ring, EisenMod.ofZMod_add]
          ext <;> simp [EisenMod.ofZMod]
        calc (eZ + 1) ^ 2 = eZ * (eZ + EisenMod.conj eZ + 2) := by linear_combination -hZ_norm
          _ = eZ * (EisenMod.ofZMod (A : ZMod p) + EisenMod.ofZMod 2) := by rw [hZ_tr, h2sc]
          _ = EisenMod.ofZMod ((3 * C : ℤ) : ZMod p) * eZ := by
              rw [← EisenMod.ofZMod_add, hA2, mul_comm]
      have hZplus1_pow : ((eZ + 1) ^ 2) ^ m = EisenMod.ofZMod ((3 * C : ℤ) : ZMod p) := by
        rw [← pow_mul, h2m, EisenMod.pow_prime_add_one hp hp2]
        have hnorm1 : EisenMod.norm (eZ + 1) = ((3 * C : ℤ) : ZMod p) := by
          have h1 := EisenMod.mul_conj (eZ + 1)
          have hcj : EisenMod.conj (eZ + 1) = EisenMod.conj eZ + 1 := by
            ext <;> simp [EisenMod.conj] <;> ring
          rw [hcj] at h1
          have hcalc : (eZ + 1) * (EisenMod.conj eZ + 1) = eZ * EisenMod.conj eZ + (eZ + EisenMod.conj eZ) + 1 := by ring
          rw [hcalc, hZ_norm, hZ_tr] at h1
          have hu := congr_arg EisenMod.u h1
          simp only [EisenMod.add_u, EisenMod.one_u, EisenMod.ofZMod_u] at hu
          linear_combination -hu + hA2
        rw [hnorm1]
      have heq_m := congr_arg (fun z : EisenMod p => z ^ m) hZplus1_sq
      rw [hZplus1_pow, mul_pow, ← EisenMod.ofZMod_pow, hZm, ← EisenMod.ofZMod_mul] at heq_m
      have hre := congr_arg EisenMod.u heq_m
      simp only [EisenMod.ofZMod_u] at hre
      have hm_eq : m = p / 2 + 1 := by obtain ⟨k, rfl⟩ := hp_odd; dsimp [m]; omega
      rw [hm_eq, pow_succ, pow_succ] at hre
      have hre1 : (1 : ZMod p) = ((3 * C : ℤ) : ZMod p) ^ (p / 2) * ((-1 : ZMod p) ^ (p / 2) * (-1)) := by
        apply mul_left_cancel₀ h3Cne0
        linear_combination hre
      have hpow_neg3 : ((-3 : ℤ) : ZMod p) ^ (p / 2) = -1 := by
        have h1 := legendreSym.eq_pow p (-3 : ℤ)
        rw [hneg3] at h1; simpa using h1.symm
      have hpow_C : (C : ZMod p) ^ (p / 2) = 1 := by
        have hsplit : ((3 * C : ℤ) : ZMod p) ^ (p / 2) * (-1 : ZMod p) ^ (p / 2) =
            ((-3 : ℤ) : ZMod p) ^ (p / 2) * (C : ZMod p) ^ (p / 2) := by
          rw [← mul_pow, ← mul_pow]; congr 1; push_cast; ring
        have hre2 : (1 : ZMod p) = -(((3 * C : ℤ) : ZMod p) ^ (p / 2) * (-1 : ZMod p) ^ (p / 2)) := by
          linear_combination hre1
        rw [hsplit, hpow_neg3] at hre2
        linear_combination -hre2
      have hlegC := legendreSym.eq_pow p C
      rw [hpow_C] at hlegC
      rcases legendreSym.eq_one_or_neg_one p hCne0 with h1 | hm1
      · exact h1
      · rw [hm1] at hlegC; push_cast at hlegC
        exact absurd (by linear_combination -hlegC : (2 : ZMod p) = 0) h2ne0

/-- **General Odd-Trace Ternary Form & Full-Spectrum Legendre Lock (ALL Even `y ≥ 2`, `t ≥ 1`)**:
    Every H2 solution `x^2 + x + 1 = repunit y (2 * t)` for even `y ≥ 2` and `t ≥ 1` (including
    the `4 ∣ y` slice) yields odd nonzero `C`, integer `B`, satisfying:
    1. `C * (3 * C - 4) + B ^ 2 = 4 * y`, AND
    2. `jacobiSym C p = 1` for EVERY odd prime `p ∣ y` with `p ∤ C`. -/
theorem h2_eisenstein_ternary_and_legendre {x y t : ℕ} (hy : 2 ≤ y) (heven : Even y) (ht : 1 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) :
    ∃ C B : ℤ, Odd C ∧ C ≠ 0 ∧
      C * (3 * C - 4) + B ^ 2 = 4 * (y : ℤ) ∧
      (∀ p : ℕ, Nat.Prime p → Odd p → p ∣ y → ¬ (p : ℤ) ∣ C → jacobiSym C p = 1) := by
  obtain ⟨α₀, γ₀, hαγ₀, hα₀, hγ₀⟩ := Eisen.exists_eisen_factorization hy heven ht hsol
  -- Rotate `(α₀, γ₀)` if needed so `Z` has odd trace `A = 2 * Z.u - Z.v`
  let makeZ : Eisen → Eisen → Eisen := fun a g => a ^ 2 - Eisen.ofInt ((y : ℤ) - 1) * Eisen.conj g ^ 2
  have hrot : ∃ α γ : Eisen,
      α * γ = Eisen.ofInt (x : ℤ) - Eisen.ω ∧
      Eisen.norm α = (y : ℤ) ^ t + 1 ∧
      Eisen.norm γ = (repunit y t : ℤ) ∧
      Odd (2 * (makeZ α γ).u - (makeZ α γ).v) := by
    set Z₀ := makeZ α₀ γ₀
    have hNZ₀ : Eisen.norm Z₀ = 3 * (y : ℤ) + 1 := eisen_Z_norm hy hαγ₀ hα₀ hγ₀
    by_cases hodd0 : Odd (2 * Z₀.u - Z₀.v)
    · exact ⟨α₀, γ₀, hαγ₀, hα₀, hγ₀, hodd0⟩
    · set α₁ := Eisen.ω * α₀
      set γ₁ := Eisen.ω ^ 2 * γ₀
      have hZ1 : makeZ α₁ γ₁ = Eisen.ω ^ 2 * Z₀ := by
        ext <;> dsimp [makeZ, α₁, γ₁, Z₀, Eisen.ω, Eisen.conj, Eisen.ofInt] <;>
          simp only [sq, Eisen.mul_u, Eisen.mul_v, Eisen.sub_u, Eisen.sub_v] <;> ring
      refine ⟨α₁, γ₁, ?_, ?_, ?_, ?_⟩
      · dsimp [α₁, γ₁]
        calc (Eisen.ω * α₀) * (Eisen.ω ^ 2 * γ₀) = Eisen.ω ^ 3 * (α₀ * γ₀) := by ring
          _ = Eisen.ofInt (x : ℤ) - Eisen.ω := by rw [Eisen.ω_cube, one_mul, hαγ₀]
      · rw [Eisen.norm_mul, Eisen.norm_ω, one_mul, hα₀]
      · rw [Eisen.norm_mul, sq, Eisen.norm_mul, Eisen.norm_ω, one_mul, one_mul, hγ₀]
      · rw [hZ1]
        have hZ2_even : Even Z₀.v := by
          obtain ⟨k, hk⟩ := Int.not_odd_iff_even.mp hodd0
          exact ⟨Z₀.u - k, by linarith⟩
        obtain ⟨v, hv⟩ := hZ2_even
        have hZ1_odd : Odd Z₀.u := by
          by_contra hnot
          obtain ⟨u, hu⟩ := Int.not_odd_iff_even.mp hnot
          dsimp [Eisen.norm] at hNZ₀
          rw [hu, hv] at hNZ₀
          have h2e : (u + u) ^ 2 - (u + u) * (v + v) + (v + v) ^ 2 =
              2 * (2 * u ^ 2 - 2 * u * v + 2 * v ^ 2) := by ring
          rw [h2e] at hNZ₀
          obtain ⟨ky, rfl⟩ := heven; omega
        obtain ⟨u, hu⟩ := hZ1_odd
        have hω2_eq : (Eisen.ω ^ 2 * Z₀).u = -Z₀.u + Z₀.v ∧ (Eisen.ω ^ 2 * Z₀).v = -Z₀.u := by
          constructor <;> simp [sq, Eisen.ω] <;> ring
        rw [hω2_eq.1, hω2_eq.2, hu, hv]
        exact ⟨-u - 1 + 2 * v, by ring⟩
  obtain ⟨α, γ, hαγ, hα, hγ, hA_odd⟩ := hrot
  set Z := makeZ α γ
  set A : ℤ := 2 * Z.u - Z.v
  set B : ℤ := Z.v
  have hNZ : Eisen.norm Z = 3 * (y : ℤ) + 1 := eisen_Z_norm hy hαγ hα hγ
  have hy_mod3 : y % 3 = 0 ∨ y % 3 = 2 := by
    have hne := y_mod_three_ne_one hy hsol
    omega
  have hA_mod3 : A % 3 = 1 := by
    have hZ_sum_mod3 : (Z.u + Z.v) % 3 = 2 := by
      have hZ_id : Z.u + Z.v =
          (α.u + α.v) ^ 2 - ((y : ℤ) - 1) * (γ.u + γ.v) ^ 2 -
          3 * (α.v ^ 2 - ((y : ℤ) - 1) * (2 * γ.u * γ.v)) := by
        dsimp [Z, makeZ, Eisen.conj, Eisen.ofInt]
        simp only [sq, Eisen.mul_u, Eisen.mul_v, Eisen.sub_u, Eisen.sub_v]; ring
      have hN_sum : ∀ w : Eisen, Eisen.norm w = (w.u + w.v) ^ 2 - 3 * (w.u * w.v) := by
        intro w; dsimp [Eisen.norm]; ring
      rcases hy_mod3 with hy0 | hy2'
      · have hα_sq : (α.u + α.v) ^ 2 % 3 = 1 := by
          have h1 := hN_sum α; rw [hα] at h1
          have h3y : 3 ∣ y ^ t := dvd_trans (Nat.dvd_of_mod_eq_zero hy0) (dvd_pow_self y (by omega))
          obtain ⟨q, hq⟩ := h3y
          have : (y : ℤ) ^ t = 3 * (q : ℤ) := by exact_mod_cast hq
          omega
        have hγ_sq : (γ.u + γ.v) ^ 2 % 3 = 1 := by
          have h1 := hN_sum γ; rw [hγ] at h1
          have hrep1 : repunit y t % 3 = 1 := by
            have h3 := repunit_mod_p_one ht (Nat.dvd_of_mod_eq_zero hy0)
            have h0 := congr_arg ZMod.val h3
            rw [ZMod.val_natCast] at h0; exact h0
          omega
        have hy_q : (y : ℤ) = 3 * ((y / 3 : ℕ) : ℤ) := by omega
        rw [hy_q] at hZ_id
        have hmul_y : (3 * ((y / 3 : ℕ) : ℤ) - 1) * (γ.u + γ.v) ^ 2 =
            3 * (((y / 3 : ℕ) : ℤ) * (γ.u + γ.v) ^ 2) - (γ.u + γ.v) ^ 2 := by ring
        rw [hmul_y] at hZ_id
        omega
      · have ht_odd : Odd t := odd_t_of_y_mod_three_eq_two hy hy2' hsol
        have h3_Nα : 3 ∣ y ^ t + 1 := by
          have h1 : (y : ZMod 3) = -1 := by rw [← ZMod.natCast_mod, hy2']; decide
          have h2 : ((y ^ t + 1 : ℕ) : ZMod 3) = 0 := by
            push_cast; rw [h1]; obtain ⟨k, rfl⟩ := ht_odd; rw [pow_succ, pow_mul]; norm_num
          exact (ZMod.natCast_eq_zero_iff _ 3).mp h2
        have h3_nNγ : ¬ 3 ∣ repunit y t := by
          intro h3R
          have h9 : 9 ∣ x ^ 2 + x + 1 := by
            rw [hsol, repunit_even_split hy]; exact mul_dvd_mul h3R h3_Nα
          have h0 : ((x : ZMod 9) ^ 2 + (x : ZMod 9) + 1) = 0 := by
            have := (ZMod.natCast_eq_zero_iff (x ^ 2 + x + 1) 9).mpr h9; push_cast at this; exact this
          have hno : ∀ a : ZMod 9, a ^ 2 + a + 1 ≠ 0 := by decide
          exact hno (x : ZMod 9) h0
        have hα_sq : (α.u + α.v) ^ 2 % 3 = 0 := by
          have h1 := hN_sum α; rw [hα] at h1
          obtain ⟨q, hq⟩ := h3_Nα
          have : (y : ℤ) ^ t + 1 = 3 * (q : ℤ) := by exact_mod_cast hq
          omega
        have hγ_sq : (γ.u + γ.v) ^ 2 % 3 = 1 := by
          have h1 := hN_sum γ; rw [hγ] at h1
          have h12 : (γ.u + γ.v) % 3 = 1 ∨ (γ.u + γ.v) % 3 = 2 := by
            by_contra h0
            have h0' : (γ.u + γ.v) % 3 = 0 := by omega
            have h3s : (3 : ℤ) ∣ (γ.u + γ.v) ^ 2 := ⟨3 * ((γ.u + γ.v) / 3) ^ 2, by
              have hz : γ.u + γ.v = 3 * ((γ.u + γ.v) / 3) := by omega
              linear_combination (γ.u + γ.v + 3 * ((γ.u + γ.v) / 3)) * hz⟩
            have h3R : (3 : ℤ) ∣ (repunit y t : ℤ) := by
              rw [h1]; exact dvd_sub h3s ⟨γ.u * γ.v, by ring⟩
            exact h3_nNγ (Int.natCast_dvd_natCast.mp h3R)
          rcases h12 with h | h
          · have hz : γ.u + γ.v = 3 * ((γ.u + γ.v) / 3) + 1 := by omega
            have : (γ.u + γ.v) ^ 2 = 3 * (3 * ((γ.u + γ.v) / 3) ^ 2 + 2 * ((γ.u + γ.v) / 3)) + 1 := by
              linear_combination (γ.u + γ.v + 3 * ((γ.u + γ.v) / 3) + 1) * hz
            omega
          · have hz : γ.u + γ.v = 3 * ((γ.u + γ.v) / 3) + 2 := by omega
            have : (γ.u + γ.v) ^ 2 = 3 * (3 * ((γ.u + γ.v) / 3) ^ 2 + 4 * ((γ.u + γ.v) / 3) + 1) + 1 := by
              linear_combination (γ.u + γ.v + 3 * ((γ.u + γ.v) / 3) + 2) * hz
            omega
        have hy_q : (y : ℤ) = 3 * ((y / 3 : ℕ) : ℤ) + 2 := by omega
        rw [hy_q] at hZ_id
        have hmul_y : (3 * ((y / 3 : ℕ) : ℤ) + 2 - 1) * (γ.u + γ.v) ^ 2 =
            3 * (((y / 3 : ℕ) : ℤ) * (γ.u + γ.v) ^ 2) + (γ.u + γ.v) ^ 2 := by ring
        rw [hmul_y] at hZ_id
        omega
    have : A = 2 * (Z.u + Z.v) - 3 * Z.v := by dsimp [A]; ring
    omega
  set C : ℤ := (A + 2) / 3
  have h3C : 3 * C = A + 2 := by omega
  have hC_odd : Odd C := by obtain ⟨k, hk⟩ := hA_odd; exact ⟨(C - 1) / 2, by omega⟩
  have hC_ne : C ≠ 0 := by intro h0; rw [h0] at hC_odd; obtain ⟨k, hk⟩ := hC_odd; omega
  have hquad : C * (3 * C - 4) + B ^ 2 = 4 * (y : ℤ) := by
    have h4N : A ^ 2 + 3 * B ^ 2 = 4 * (3 * (y : ℤ) + 1) := by
      have : A ^ 2 + 3 * B ^ 2 = 4 * Eisen.norm Z := by dsimp [A, B, Eisen.norm]; ring
      rw [this, hNZ]
    have h3q : 3 * (C * (3 * C - 4) + B ^ 2) = 3 * (4 * (y : ℤ)) := by
      linear_combination h4N + (A + 3 * C - 2) * h3C
    omega
  exact ⟨C, B, hC_odd, hC_ne, hquad,
    fun p hp hp_odd hpy hpC =>
      jacobi_C_eq_one_at_prime_dvd_y hy ht hp hp_odd hpy hsol hαγ hα hγ rfl rfl h3C hquad hpC⟩

#print axioms h2_eisenstein_split_lock_y_sub_one
#print axioms h2_eisenstein_split_lock_y
#print axioms jacobi_C_eq_one_at_prime_dvd_y
#print axioms h2_eisenstein_ternary_and_legendre

end GoormaghtighH2SplitTernary
