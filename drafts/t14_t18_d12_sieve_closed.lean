/-
  Standalone Mathlib-only conditional D12 closure for Goormaghtigh m = 3, t ∈ {14, 15, 16, 17, 18}:
    IsSol t x y := 2 ≤ y ∧ 2 ≤ x ∧ (x ^ 2 + x + 1) * (y - 1) = y ^ (2 * t) - 1

  *** HONESTY NOTICE (READ CAREFULLY) ***
  `D12SpectralHyp t` below is an **OPEN external hypothesis** encapsulating the
  dihedral `D12` free-fibre master inequality at optimal band `m = n = 2t`
  (Pham `2612.03212v2` §4.2, Prop. 4.1(ii), Tables 3–5; `emw_d12_primary_audit.md` §2.3, §3).
  Discharging `D12SpectralHyp` unconditionally in Lean 4 requires generalizing
  `OAI/NumberTheory/Beal/` (`Spectral.Flag.mat : Matrix (Fin 2) (Fin 2) ℤ`,
  `Gal(K/ℚ)` across 40+ files) to `SL_2(ℤ[√3])` / `Gal(K/ℚ(√3))`.
  This file does **NOT** close `R1.H2` and does **NOT** remove `GRH=1` on `t = 14..18`
  until `D12SpectralHyp` is discharged!

  What IS proved unconditionally here (zero `sorry`, zero `sorryAx`, zero `native_decide`,
  strictly standard axioms `{propext, Classical.choice, Quot.sound}`):
    1. Unconditional Branch A forcing (`IsSol t x y → 12 ∣ y`) for `t ∈ {14, 15, 16, 17, 18}`,
       including:
       - equivalence with repunit, quadratic, and Pell forms (`((2x+1)^2+3)(y-1) = 4(y^(2t)-1)`),
       - `Odd y` impossibility (`not_odd_of_isSol`),
       - embedded standalone `y % 4 = 2` impossibility (`Mod4Eq2Kill.h2_y_mod4_eq2_impossible`),
       - `y % 3 = 1` impossibility, `y % 3 = 2 → Odd t ∧ t % 3 = 1`, hence `3 ∣ y` and `12 ∣ y`
         for all `t ∈ {14, 15, 16, 17, 18}` (plus `ht6`: `y % 12 = 8 → t % 6 = 1`).
    2. Certified exact `Real.sqrt` / `Real.log` / `Real.exp` enclosures (zero floating point)
       showing `D12SpectralHyp t` implies:
       - `t = 14`: `y ≤ 1_300_000` (covers `1.26e6`, `marg ≥ 3.9034`, `rhs ≤ 54.85`)
       - `t = 15`: `y ≤ 25_000`    (covers `2.39e4`, `marg ≥ 5.4382`, `rhs ≤ 54.86`)
       - `t = 16`: `y ≤ 3_000`     (covers `2,603`,  `marg ≥ 6.9705`, `rhs ≤ 54.87`)
       - `t = 17`: `y ≤ 2_000`     (covers `632`,    `marg ≥ 8.5008`, `rhs ≤ 54.88`)
       - `t = 18`: `y ≤ 2_000`     (covers `237`,    `marg ≥ 10.0294`, `rhs ≤ 54.88`)
    3. Pure-Lean `decide +kernel` periodic QR bitmask sieve (`0` `native_decide`!) killing
       ALL `12 ∣ y` candidates with `y > 2000`:
       - `t = 14`: `k ∈ [167, 108_333]` (`108,167` bits, 9 primes `[29,17,23,5,53,41,83,59,13]`)
       - `t = 15`: `k ∈ [167, 2_083]`   (`1,917` bits,   5 primes `[11,41,71,97,167]`)
       - `t = 16`: `k ∈ [167, 250]`     (`84` bits,      2 primes `[17,167]`)
    4. Combined conditional theorems `t14_no_sol_of_d12` .. `t18_no_sol_of_d12`
       and `t14_to_t18_no_sol_of_d12`.
-/

import Mathlib.Analysis.Complex.ExponentialBounds
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.IntervalCases
import Mathlib.Tactic.Zify
import Mathlib.Tactic.Ring
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Group.Units.Defs
import Mathlib.Algebra.Ring.MinimalAxioms
import Mathlib.Algebra.Ring.Parity
import Mathlib.Data.Finset.Range
import Mathlib.Data.Finsupp.Basic
import Mathlib.Data.Int.Lemmas
import Mathlib.Data.List.Basic
import Mathlib.Data.Nat.Factorization.Basic
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.Totient
import Mathlib.Data.ZMod.Basic
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.GroupTheory.OrderOfElement
import Mathlib.NumberTheory.LegendreSymbol.JacobiSymbol
import Mathlib.NumberTheory.LegendreSymbol.QuadraticReciprocity
import Mathlib.RingTheory.Coprime.Basic

namespace T14T18D12SieveClosed

/-! ## Section 0: Embedded standalone `y % 4 = 2` impossibility (`Mod4Eq2Kill`)

Verbatim standalone Mathlib-only proof from `h2_y_mod4_eq2_kill.lean` (zero `sorry`,
zero `native_decide`, strictly `{propext, Classical.choice, Quot.sound}`). -/

namespace Mod4Eq2Kill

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
    exact hq3 ((Nat.prime_dvd_prime_iff_eq hq Nat.prime_three).mp h3)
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
    ext <;> simp [p, q, r1, r2, n]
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
  exact ⟨α, γ, hγ.symm, by dsimp [A] at hnormα; exact hnormα, hnormγ⟩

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
      have hcc : Eisen.conj (Eisen.conj γ) = γ := by ext <;> simp [Eisen.conj]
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
      rw [h4]; ext <;> simp; omega⟩
  · obtain ⟨α, γ, h1, h2, h3, h4⟩ := hrot 1
    rw [mul_one] at h4
    set Z1 := Eisen.ω ^ 2 * Z₀
    exact ⟨α, γ, Z1.u - Z1.v / 2, Z1.v / 2, h1, h2, h3, by
      rw [h4]; ext <;> simp; omega⟩
  · obtain ⟨α, γ, h1, h2, h3, h4⟩ := hrot 2
    set Z2 := Eisen.ω ^ 4 * Z₀
    exact ⟨α, γ, Z2.u - Z2.v / 2, Z2.v / 2, h1, h2, h3, by
      rw [h4]; ext <;> simp; omega⟩

/-- Mod-3 sign lock: `a % 3 = 2` (so `2 * (1 - a) % 3 = 1`). -/
theorem a_mod_three_eq_two {x y t : ℕ} {α γ : Eisen} {a b : ℤ}
    (hy : 2 ≤ y) (_hsol : x ^ 2 + x + 1 = repunit y (2 * t))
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
        Nat.cast_ofNat, Nat.cast_one, h16z, h15z, hyt1sq_z]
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
        Nat.cast_ofNat, Nat.cast_one, h16z, h15z, hyt1sq_z]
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

private theorem hilbertProdOdd_eq_prod_of_superset {x y : ℤ} (_hx : x ≠ 0) (_hy : y ≠ 0)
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
          ext <;> simp [Eisen.ofInt, sq]; ring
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
          simp [Eisen.ω, Eisen.ofInt, sq]; ring
        rw [hid]
        exact dvd_add (dvd_sub (dvd_mul_of_dvd_left hpyt _) (dvd_mul_of_dvd_left hpyz _))
          (dvd_mul_of_dvd_left hpx _)
      · have hid : (Eisen.ω ^ 2 + (Eisen.ofInt ((y : ℤ) ^ t + 1) ^ 2 -
            Eisen.ofInt ((y : ℤ) - 1) * (Eisen.ofInt (x : ℤ) - Eisen.conj Eisen.ω) ^ 2)).v =
            -(y : ℤ) * (2 * (x : ℤ) + 1) + 2 * (x : ℤ) := by
          simp [Eisen.ω, Eisen.ofInt, sq]; ring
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



end Mod4Eq2Kill

/-! ## Section 1: Goormaghtigh Predicate, Equivalent Forms, and Unconditional `12 ∣ y` -/

/-- Exact Goormaghtigh `m = 3, n = 2t` solution predicate. -/
def IsSol (t x y : ℕ) : Prop :=
  2 ≤ y ∧ 2 ≤ x ∧ (x ^ 2 + x + 1) * (y - 1) = y ^ (2 * t) - 1

/-- Repunit `R_n(y) = 1 + y + ... + y^(n - 1)`, defeq to `Mod4Eq2Kill.repunit`. -/
abbrev repunit (y n : ℕ) : ℕ := Mod4Eq2Kill.repunit y n

theorem repunit_mul_pred (y n : ℕ) : (y - 1) * repunit y n = y ^ n - 1 := by
  induction n with
  | zero => simp [repunit, Mod4Eq2Kill.repunit]
  | succ k ih =>
    simp only [repunit, Mod4Eq2Kill.repunit, Finset.sum_range_succ, mul_add]
    change (y - 1) * repunit y k + (y - 1) * y ^ k = y ^ (k + 1) - 1
    rw [ih]
    cases y with
    | zero => cases k <;> simp
    | succ m =>
      have h1 : 1 ≤ (m + 1) ^ k := Nat.one_le_pow k (m + 1) (Nat.succ_pos m)
      have h2 : (m + 1) ^ (k + 1) = (m + 1) ^ k + m * (m + 1) ^ k := by
        rw [pow_succ]; ring
      rw [Nat.add_sub_cancel, h2]
      omega

theorem isSol_iff_repunit {t x y : ℕ} (hy : 2 ≤ y) (hx : 2 ≤ x) :
    IsSol t x y ↔ x ^ 2 + x + 1 = repunit y (2 * t) := by
  constructor
  · rintro ⟨_, _, heq⟩
    apply Nat.eq_of_mul_eq_mul_left (by omega : 0 < y - 1)
    rw [mul_comm, heq, repunit_mul_pred]
  · intro hr
    refine ⟨hy, hx, ?_⟩
    rw [mul_comm, hr, repunit_mul_pred]

/-- Equivalent form `((2x + 1)^2 + 3) * (y - 1) = 4 * (y^(2t) - 1)`. -/
theorem isSol_quad_form {t x y : ℕ} (h : IsSol t x y) :
    ((2 * x + 1) ^ 2 + 3) * (y - 1) = 4 * (y ^ (2 * t) - 1) := by
  have heq := h.2.2
  have h4 : (2 * x + 1) ^ 2 + 3 = 4 * (x ^ 2 + x + 1) := by ring
  rw [h4, mul_assoc, heq]

/-- Equivalent Pell form `(y - 1) * (2x + 1)^2 + (3y + 1) = 4 * y^(2t)`. -/
theorem isSol_pell_form {t x y : ℕ} (h : IsSol t x y) :
    (y - 1) * (2 * x + 1) ^ 2 + (3 * y + 1) = 4 * y ^ (2 * t) := by
  have hq := isSol_quad_form h
  have hy : 1 ≤ y := by have := h.1; omega
  have hp : 1 ≤ y ^ (2 * t) := Nat.one_le_pow (2 * t) y (by omega)
  zify [hy, hp] at hq ⊢
  linear_combination hq

theorem eq_repunit_of_isSol {t x y : ℕ} (h : IsSol t x y) :
    x ^ 2 + x + 1 = repunit y (2 * t) :=
  (isSol_iff_repunit h.1 h.2.1).mp h

/-- For all `t ≥ 1`, `y` cannot be odd: `R_{2t}(y)` is even while `x^2 + x + 1` is odd. -/
theorem not_odd_of_isSol {t x y : ℕ} (h : IsSol t x y) : ¬ Odd y := by
  intro hodd
  have hr := eq_repunit_of_isSol h
  have hmod2_x : (x ^ 2 + x + 1) % 2 = 1 := by
    rcases Nat.even_or_odd x with ⟨k, hk⟩ | ⟨k, hk⟩ <;> subst hk <;>
      ring_nf <;> omega
  have hmod2_r : ∀ n, (∀ i, y ^ i % 2 = 1) → repunit y n % 2 = n % 2 := by
    intro n hall
    induction n with
    | zero => simp [repunit, Mod4Eq2Kill.repunit]
    | succ k ih =>
      simp only [repunit, Mod4Eq2Kill.repunit, Finset.sum_range_succ]
      change (repunit y k + y ^ k) % 2 = (k + 1) % 2
      rw [Nat.add_mod, ih, hall k]
      omega
  have hy1 : y % 2 = 1 := Nat.odd_iff.mp hodd
  have hpow1 : ∀ i, y ^ i % 2 = 1 := fun i => by
    rw [Nat.pow_mod, hy1, one_pow]; norm_num
  have hre : repunit y (2 * t) % 2 = 0 := by
    rw [hmod2_r (2 * t) hpow1]
    omega
  rw [hr] at hmod2_x
  omega

/-- Unconditional `4 ∣ y` for all `t ≥ 2` via `not_odd_of_isSol` and
`Mod4Eq2Kill.h2_y_mod4_eq2_impossible`. -/
theorem four_dvd_of_isSol {t x y : ℕ} (ht : 2 ≤ t) (h : IsSol t x y) : 4 ∣ y := by
  have heven : y % 2 = 0 := by
    by_contra hne
    have hodd : Odd y := Nat.odd_iff.mpr (by omega)
    exact not_odd_of_isSol h hodd
  have hne2 : y % 4 ≠ 2 := fun h2 =>
    Mod4Eq2Kill.h2_y_mod4_eq2_impossible h.1 h2 ht (eq_repunit_of_isSol h)
  omega

private theorem prime_mod3_eq1_of_dvd_quad {q x : ℕ} (hq : Nat.Prime q) (hq3 : q ≠ 3)
    (hdvd : q ∣ x ^ 2 + x + 1) : q % 3 = 1 := by
  have : Fact q.Prime := ⟨hq⟩
  have hz : ((x : ZMod q) ^ 2 + (x : ZMod q) + 1) = 0 := by
    have h : ((x ^ 2 + x + 1 : ℕ) : ZMod q) = 0 := (ZMod.natCast_eq_zero_iff _ _).mpr hdvd
    push_cast at h; exact h
  have hz1 : (x : ZMod q) ≠ 1 := by
    intro h1
    rw [h1] at hz
    have h3 : q ∣ 3 := (ZMod.natCast_eq_zero_iff 3 q).mp (by push_cast; linear_combination hz)
    exact hq3 ((Nat.prime_dvd_prime_iff_eq hq Nat.prime_three).mp h3)
  have hz3 : (x : ZMod q) ^ 3 = 1 := by
    have h : (x : ZMod q) ^ 3 - 1 = ((x : ZMod q) - 1) * ((x : ZMod q) ^ 2 + (x : ZMod q) + 1) := by ring
    rw [hz, mul_zero] at h
    linear_combination h
  set u : (ZMod q)ˣ := Units.mkOfMulEqOne (x : ZMod q) (-((x : ZMod q) + 1)) (by linear_combination -hz)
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

private theorem not_nine_dvd_quad (x : ℕ) : ¬ (9 ∣ x ^ 2 + x + 1) := by
  intro ⟨k, hk⟩
  have h : (x ^ 2 + x + 1) % 9 = 0 := by omega
  have hm : x % 9 < 9 := Nat.mod_lt x (by norm_num)
  have hsq : (x ^ 2 + x + 1) % 9 = ((x % 9) ^ 2 + x % 9 + 1) % 9 := by
    have hx := Nat.div_add_mod x 9
    have heq : x ^ 2 + x + 1 = 9 * (9 * (x / 9) ^ 2 + 2 * (x / 9) * (x % 9) + x / 9)
        + ((x % 9) ^ 2 + x % 9 + 1) := by
      conv_lhs => rw [← hx]
      ring
    rw [heq, Nat.mul_add_mod]
  rw [hsq] at h
  interval_cases r : x % 9 <;> omega

private theorem dvd_quad_mod3_ne_two (x : ℕ) :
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
    have hp_ne3 : p ≠ 3 := by
      intro hp3
      have : d % 3 = 0 := by rw [hd', Nat.mul_mod, show d.minFac = 3 from hp3]; norm_num
      omega
    have hp1 : p % 3 = 1 := prime_mod3_eq1_of_dvd_quad hp hp_ne3 hp_dvd_x
    have hd'_pos : 1 ≤ d' := by
      rcases Nat.eq_zero_or_pos d' with rfl | hpos
      · rw [Nat.mul_zero] at hd'; omega
      · exact hpos
    have hd'_lt : d' < d := by
      rw [hd']
      calc d' = 1 * d' := (Nat.one_mul d').symm
        _ < p * d' := Nat.mul_lt_mul_of_pos_right hp.one_lt (by omega)
    have hd'2 : d' % 3 = 2 := by
      have : d % 3 = (p % 3 * (d' % 3)) % 3 := by rw [hd', Nat.mul_mod]
      rw [hp1, Nat.one_mul, Nat.mod_mod] at this
      omega
    exact ih d' hd'_lt (dvd_trans ⟨p, by rw [hd', mul_comm]⟩ hdvd) hd'2

private theorem repunit_mod3_of_mod3_one {r : ℕ} (hr : r % 3 = 1) (n : ℕ) :
    repunit r n % 3 = n % 3 := by
  induction n with
  | zero => simp [repunit, Mod4Eq2Kill.repunit]
  | succ k ih =>
    simp only [repunit, Mod4Eq2Kill.repunit, Finset.sum_range_succ]
    change (repunit r k + r ^ k) % 3 = (k + 1) % 3
    rw [Nat.add_mod, ih, Nat.pow_mod, hr, one_pow]
    omega

/-- Unconditional `y % 3 ≠ 1` for all `t`. -/
theorem y_mod3_ne_one_of_isSol {t x y : ℕ} (h : IsSol t x y) : y % 3 ≠ 1 :=
  Mod4Eq2Kill.y_mod_three_ne_one h.1 (eq_repunit_of_isSol h)

/-- Unconditional `y % 3 = 2 → Odd t ∧ t % 3 = 1` (hence `t % 6 = 1`, and in particular
`y % 12 = 8 → t % 6 = 1`). -/
theorem t_mod6_eq_one_of_mod3_two {t x y : ℕ} (h : IsSol t x y) (h2 : y % 3 = 2) :
    t % 6 = 1 := by
  have hr := eq_repunit_of_isSol h
  have hodd : Odd t := Mod4Eq2Kill.odd_t_of_y_mod_three_eq_two h.1 h2 hr
  have hfac1 : x ^ 2 + x + 1 = (y + 1) * repunit (y ^ 2) t := by
    rw [hr]; exact Mod4Eq2Kill.repunit_two_mul_eq_add_one_mul h.1 t
  have h3y : 3 ∣ y + 1 := by omega
  have hR_dvd : repunit (y ^ 2) t ∣ x ^ 2 + x + 1 := Dvd.intro_left _ hfac1.symm
  have hR_not3 : ¬ (3 ∣ repunit (y ^ 2) t) := by
    intro h3R
    apply not_nine_dvd_quad x
    rw [hfac1]
    obtain ⟨a, ha⟩ := h3y
    obtain ⟨b, hb⟩ := h3R
    exact ⟨a * b, by rw [ha, hb]; ring⟩
  have hy2sq : y ^ 2 % 3 = 1 := by rw [pow_two, Nat.mul_mod, h2]
  have hR_mod3 : repunit (y ^ 2) t % 3 = t % 3 := repunit_mod3_of_mod3_one hy2sq t
  have hR_ne2 : repunit (y ^ 2) t % 3 ≠ 2 := dvd_quad_mod3_ne_two x _ hR_dvd
  have hR_ne0 : repunit (y ^ 2) t % 3 ≠ 0 := by intro h0; exact hR_not3 (Nat.dvd_of_mod_eq_zero h0)
  have ht3 : t % 3 = 1 := by omega
  have ht2 : t % 2 = 1 := Nat.odd_iff.mp hodd
  omega

/-- Unconditional `ht6` corollary: `y % 12 = 8 → t % 6 = 1`. -/
theorem ht6_of_mod12_eight {t x y : ℕ} (h : IsSol t x y) (h8 : y % 12 = 8) :
    t % 6 = 1 :=
  t_mod6_eq_one_of_mod3_two h (by omega)

/-- Unconditional Branch A forcing (`12 ∣ y`) for any `t ≥ 2` with `t % 6 ≠ 1`
(which covers ALL `t ∈ {14, 15, 16, 17, 18}`). -/
theorem twelve_dvd_of_isSol {t x y : ℕ} (ht : 2 ≤ t) (ht6 : t % 6 ≠ 1) (h : IsSol t x y) :
    12 ∣ y := by
  have h4 : 4 ∣ y := four_dvd_of_isSol ht h
  have hne1 : y % 3 ≠ 1 := y_mod3_ne_one_of_isSol h
  have hne2 : y % 3 ≠ 2 := fun h2 => ht6 (t_mod6_eq_one_of_mod3_two h h2)
  have h3 : 3 ∣ y := by omega
  omega

theorem t14_dvd_twelve {x y : ℕ} (h : IsSol 14 x y) : 12 ∣ y :=
  twelve_dvd_of_isSol (by norm_num) (by norm_num) h

theorem t15_dvd_twelve {x y : ℕ} (h : IsSol 15 x y) : 12 ∣ y :=
  twelve_dvd_of_isSol (by norm_num) (by norm_num) h

theorem t16_dvd_twelve {x y : ℕ} (h : IsSol 16 x y) : 12 ∣ y :=
  twelve_dvd_of_isSol (by norm_num) (by norm_num) h

theorem t17_dvd_twelve {x y : ℕ} (h : IsSol 17 x y) : 12 ∣ y :=
  twelve_dvd_of_isSol (by norm_num) (by norm_num) h

theorem t18_dvd_twelve {x y : ℕ} (h : IsSol 18 x y) : 12 ∣ y :=
  twelve_dvd_of_isSol (by norm_num) (by norm_num) h

/-! ## Section 2: Typed OPEN `D12SpectralHyp` & Exact Rational Enclosures

**OPEN EXTERNAL HYPOTHESIS NOTICE:**
`D12SpectralHyp t` encodes the `m = n = 2t` fixed-interval `D12` free-fibre spectral
inequality for Goormaghtigh Branch A (`12 ∣ y`, `y > 2000`) from Pham `2612.03212v2`
§4.2, Prop. 4.1(ii), Tables 3–5 (with `T = 4 y^(2t)`, `S = (y-1)(2x+1)^2`, `C = 3y+1`,
true defect `6 + 11 = 17` units of `R/12`, `β_2 = 0`, `β_3 = Y_n log 3`, and
`d12ThetaSafe t` rounding `θ_exact(b_n/a_n)` UP to the next `10^{-4}`).
This hypothesis is **OPEN** in Lean 4 (requires `SL_2(ℤ[√3])` generalization of
`OAI` `Spectral.Flag.mat`) and does **NOT** close `R1.H2` or remove `GRH=1`! -/

noncomputable section

/-- Safe upper bound on `θ_exact(b_n/a_n)` (rounded UP to `10^{-4}`) from
`emw_d12_primary_verify.py` (line 325). -/
def d12ThetaSafe : ℕ → ℝ
  | 14 => -9324 / 10000
  | 15 => -9322 / 10000
  | 16 => -9321 / 10000
  | 17 => -9319 / 10000
  | 18 => -9318 / 10000
  | _  => 0

def d12Q (t : ℕ) : ℝ := 1 - 2 / (2 * (t : ℝ))
def d12QQ (t : ℕ) : ℝ := d12Q t * (2 - d12Q t)
def d12Cm (t : ℕ) : ℝ := 2 / d12QQ t
def d12B (t : ℕ) : ℝ := 1 + Real.sqrt (1 - 1 / d12Cm t)
def d12A (t : ℕ) : ℝ := 1 / (d12Cm t * d12B t)
def d12R (t : ℕ) : ℝ := 1 / d12A t - 1 / d12B t
def d12Y (t : ℕ) : ℝ := 2 - 2 / d12B t
def d12C0 (t : ℕ) : ℝ := d12R t * (2 * Real.log 12 + Real.log (d12B t / d12A t) + 4 * d12ThetaSafe t)
def d12Beta3 (t : ℕ) : ℝ := d12Y t * Real.log 3
def d12MMinSq (t : ℕ) : ℝ := ((16 / 3 : ℝ) * (2000 : ℝ) ^ (2 * t - 1)) ^ (1 / 6 : ℝ)
def d12EpsInf (t : ℕ) : ℝ :=
  (11 / 12 : ℝ) * d12R t * Real.log (3 + 1 / 2000 : ℝ)
    + (d12R t / 6) * Real.log 4
    + d12R t * Real.log (1 + 1 / d12MMinSq t)

/-- Left-hand coefficient `(6 * Y_n / R_n - 1) * (2t) - 17` multiplying `log y`. -/
def d12Margin (t : ℕ) : ℝ :=
  (6 * d12Y t / d12R t - 1) * (2 * (t : ℝ)) - 17

/-- Right-hand constant `(12 / R_n) * (C_0 + β_3 + ε_∞)` (`β_2 = 0` on Branch A `4 ∣ y`). -/
def d12Rhs (t : ℕ) : ℝ :=
  (12 / d12R t) * (d12C0 t + d12Beta3 t + d12EpsInf t)

/-- **OPEN external hypothesis**: the `m = n = 2t` fixed-interval `D12` spectral inequality
on Branch A (`12 ∣ y`, `y > 2000`). Does NOT close `R1.H2` until discharged via
`SL_2(ℤ[√3])` generalization of `OAI` `Spectral.Flag.mat`. -/
def D12SpectralHyp (t : ℕ) : Prop :=
  ∀ x y : ℕ, IsSol t x y → 12 ∣ y → 2000 < y →
    d12Margin t * Real.log y ≤ d12Rhs t

/-! ### Elementary analytic helpers (zero floating point) -/

private theorem log_twelve_eq : Real.log (12 : ℝ) = 2 * Real.log 2 + Real.log 3 := by
  rw [show (12 : ℝ) = 2 ^ 2 * 3 by norm_num, Real.log_mul (by norm_num) (by norm_num),
      Real.log_pow]
  norm_num

private theorem log_four_eq : Real.log (4 : ℝ) = 2 * Real.log 2 := by
  rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.log_pow]
  norm_num

private theorem log_three_add_inv2000_le :
    Real.log (3 + 1 / 2000 : ℝ) ≤ Real.log 3 + 1 / 6000 := by
  calc Real.log (3 + 1 / 2000 : ℝ)
      = Real.log (3 * (1 + 1 / 6000 : ℝ)) := by congr 1; norm_num
    _ = Real.log 3 + Real.log (1 + 1 / 6000 : ℝ) := Real.log_mul (by norm_num) (by norm_num)
    _ ≤ Real.log 3 + 1 / 6000 := by
        have h := Real.log_le_sub_one_of_pos (show (0 : ℝ) < 1 + 1 / 6000 by norm_num)
        linarith

private theorem log_ratio_le_of_le_588 {r : ℝ} (hr0 : 0 < r) (hr : r ≤ 6 * (49 / 50 : ℝ)) :
    Real.log r ≤ Real.log 2 + Real.log 3 - 1 / 50 := by
  calc Real.log r
      ≤ Real.log (6 * (49 / 50 : ℝ)) := Real.log_le_log hr0 hr
    _ = Real.log 6 + Real.log (49 / 50 : ℝ) := Real.log_mul (by norm_num) (by norm_num)
    _ = Real.log 2 + Real.log 3 + Real.log (49 / 50 : ℝ) := by
        rw [show (6 : ℝ) = 2 * 3 by norm_num, Real.log_mul (by norm_num) (by norm_num)]
    _ ≤ Real.log 2 + Real.log 3 - 1 / 50 := by
        have h := Real.log_le_sub_one_of_pos (show (0 : ℝ) < 49 / 50 by norm_num)
        linarith

private theorem log_mmin_inv_le {t : ℕ} (ht : 14 ≤ t) :
    Real.log (1 + 1 / d12MMinSq t) ≤ 1 / 1000000 := by
  have hm_ge : (1000000 : ℝ) ≤ d12MMinSq t := by
    unfold d12MMinSq
    have hpow : (1000000 : ℝ) ^ 6 ≤ (16 / 3 : ℝ) * (2000 : ℝ) ^ (2 * t - 1) := by
      have h27 : (2000 : ℝ) ^ 27 ≤ (2000 : ℝ) ^ (2 * t - 1) :=
        pow_le_pow_right₀ (by norm_num) (by omega)
      have hnum : (1000000 : ℝ) ^ 6 ≤ (16 / 3 : ℝ) * (2000 : ℝ) ^ 27 := by norm_num
      linarith
    have hnn : (0 : ℝ) ≤ (1000000 : ℝ) ^ 6 := by positivity
    calc (1000000 : ℝ)
        = ((1000000 : ℝ) ^ 6) ^ (1 / 6 : ℝ) := by
          rw [← Real.rpow_natCast (1000000 : ℝ) 6, ← Real.rpow_mul (by norm_num)]
          norm_num
      _ ≤ ((16 / 3 : ℝ) * (2000 : ℝ) ^ (2 * t - 1)) ^ (1 / 6 : ℝ) :=
          Real.rpow_le_rpow hnn hpow (by norm_num)
  have hm_pos : 0 < d12MMinSq t := by linarith
  have hinv : 1 / d12MMinSq t ≤ 1 / 1000000 :=
    one_div_le_one_div_of_le (by norm_num) hm_ge
  have hlog := Real.log_le_sub_one_of_pos (show (0 : ℝ) < 1 + 1 / d12MMinSq t by positivity)
  linarith

/-- Uniform algebraic simplification: `d12Rhs t` cancels `d12R t` identically. -/
private theorem d12Rhs_eq {t : ℕ} (hR : d12R t ≠ 0) :
    d12Rhs t = 12 * (2 * Real.log 12 + Real.log (d12B t / d12A t) + 4 * d12ThetaSafe t
      + (d12Y t / d12R t) * Real.log 3
      + (11 / 12 : ℝ) * Real.log (3 + 1 / 2000 : ℝ)
      + (1 / 6 : ℝ) * Real.log 4
      + Real.log (1 + 1 / d12MMinSq t)) := by
  unfold d12Rhs d12C0 d12Beta3 d12EpsInf
  field_simp [hR]; ring

/-- Master enclosure helper: given rational brackets on `√(1 - 1/c_m)`, derives both
`margLB ≤ d12Margin t` and `d12Rhs t ≤ rhsUB`. -/
private theorem d12_enclose {t : ℕ} {cm sLo sHi margLB rhsUB th : ℝ}
    (ht14 : 14 ≤ t)
    (hcm_eq : d12Cm t = cm)
    (hth_eq : d12ThetaSafe t = th)
    (hcm_pos : 0 < cm)
    (hsLo_pos : 0 < sLo)
    (hs_lo : sLo ^ 2 ≤ 1 - 1 / cm)
    (hs_hi : 1 - 1 / cm ≤ sHi ^ 2)
    (hsHi_nn : 0 ≤ sHi)
    (hba_le : cm * (1 + sHi) ^ 2 ≤ 6 * (49 / 50 : ℝ))
    (hmarg : margLB ≤
      (6 * ((2 - 2 / (1 + sLo)) / (cm * (1 + sHi) - 1 / (1 + sHi))) - 1) * (2 * (t : ℝ)) - 17)
    (hrhs : 12 * (2 * (2 * (6931471808 / 10000000000 : ℝ) + (1098612289 / 1000000000 : ℝ))
        + ((6931471808 / 10000000000 : ℝ) + (1098612289 / 1000000000 : ℝ) - 1 / 50)
        + 4 * th
        + ((2 - 2 / (1 + sHi)) / (cm * (1 + sLo) - 1 / (1 + sLo))) * (1098612289 / 1000000000 : ℝ)
        + (11 / 12 : ℝ) * ((1098612289 / 1000000000 : ℝ) + 1 / 6000)
        + (1 / 6 : ℝ) * (2 * (6931471808 / 10000000000 : ℝ))
        + 1 / 1000000) ≤ rhsUB)
    (hYlo_nn : 0 ≤ 2 - 2 / (1 + sLo))
    (hRlo_pos : 0 < cm * (1 + sLo) - 1 / (1 + sLo))
    (_hRhi_pos : 0 < cm * (1 + sHi) - 1 / (1 + sHi))
    (_hR_mono : cm * (1 + sLo) - 1 / (1 + sLo) ≤ cm * (1 + sHi) - 1 / (1 + sHi)) :
    margLB ≤ d12Margin t ∧ d12Rhs t ≤ rhsUB := by
  set s := Real.sqrt (1 - 1 / cm)
  have hs_ge : sLo ≤ s := Real.le_sqrt_of_sq_le hs_lo
  have hs_le : s ≤ sHi := Real.sqrt_le_iff.mpr ⟨hsHi_nn, hs_hi⟩
  have hb_eq : d12B t = 1 + s := by unfold d12B; rw [hcm_eq]
  have ha_eq : d12A t = 1 / (cm * (1 + s)) := by unfold d12A; rw [hcm_eq, hb_eq]
  have hb_pos : 0 < 1 + s := by linarith
  have hb_lo : 1 + sLo ≤ 1 + s := by linarith
  have hb_hi : 1 + s ≤ 1 + sHi := by linarith
  have h1sLo_pos : 0 < 1 + sLo := by linarith
  have h1sHi_pos : 0 < 1 + sHi := by linarith
  have hR_eq : d12R t = cm * (1 + s) - 1 / (1 + s) := by
    unfold d12R; rw [ha_eq, hb_eq]; field_simp [hcm_pos.ne', hb_pos.ne']
  have hY_eq : d12Y t = 2 - 2 / (1 + s) := by unfold d12Y; rw [hb_eq]
  have hR_lo : cm * (1 + sLo) - 1 / (1 + sLo) ≤ d12R t := by
    rw [hR_eq]
    have h1 : cm * (1 + sLo) ≤ cm * (1 + s) := mul_le_mul_of_nonneg_left hb_lo hcm_pos.le
    have h2 : 1 / (1 + s) ≤ 1 / (1 + sLo) := one_div_le_one_div_of_le h1sLo_pos hb_lo
    linarith
  have hR_hi : d12R t ≤ cm * (1 + sHi) - 1 / (1 + sHi) := by
    rw [hR_eq]
    have h1 : cm * (1 + s) ≤ cm * (1 + sHi) := mul_le_mul_of_nonneg_left hb_hi hcm_pos.le
    have h2 : 1 / (1 + sHi) ≤ 1 / (1 + s) := one_div_le_one_div_of_le hb_pos hb_hi
    linarith
  have hR_pos : 0 < d12R t := lt_of_lt_of_le hRlo_pos hR_lo
  have hY_lo : 2 - 2 / (1 + sLo) ≤ d12Y t := by
    rw [hY_eq]
    have h2 : 2 / (1 + s) ≤ 2 / (1 + sLo) :=
      div_le_div_of_nonneg_left (by norm_num) h1sLo_pos hb_lo
    linarith
  have hY_hi : d12Y t ≤ 2 - 2 / (1 + sHi) := by
    rw [hY_eq]
    have h2 : 2 / (1 + sHi) ≤ 2 / (1 + s) :=
      div_le_div_of_nonneg_left (by norm_num) hb_pos hb_hi
    linarith
  have hY_nn : 0 ≤ d12Y t := le_trans hYlo_nn hY_lo
  have hYR_lo : (2 - 2 / (1 + sLo)) / (cm * (1 + sHi) - 1 / (1 + sHi)) ≤ d12Y t / d12R t :=
    div_le_div₀ hY_nn hY_lo hR_pos hR_hi
  have hYR_hi : d12Y t / d12R t ≤ (2 - 2 / (1 + sHi)) / (cm * (1 + sLo) - 1 / (1 + sLo)) :=
    div_le_div₀ (by linarith [hY_hi, hY_nn]) hY_hi hRlo_pos hR_lo
  constructor
  · unfold d12Margin
    have ht_nn : (0 : ℝ) ≤ 2 * (t : ℝ) := by positivity
    have hmul : (6 * ((2 - 2 / (1 + sLo)) / (cm * (1 + sHi) - 1 / (1 + sHi))) - 1) * (2 * (t : ℝ))
        ≤ (6 * d12Y t / d12R t - 1) * (2 * (t : ℝ)) := by
      apply mul_le_mul_of_nonneg_right _ ht_nn
      have h6 : 6 * ((2 - 2 / (1 + sLo)) / (cm * (1 + sHi) - 1 / (1 + sHi))) =
          6 * (2 - 2 / (1 + sLo)) / (cm * (1 + sHi) - 1 / (1 + sHi)) := by ring
      have h6' : 6 * (d12Y t / d12R t) = 6 * d12Y t / d12R t := by ring
      linarith
    linarith
  · rw [d12Rhs_eq hR_pos.ne', hth_eq, log_twelve_eq, log_four_eq]
    have hba_eq : d12B t / d12A t = cm * (1 + s) ^ 2 := by
      rw [hb_eq, ha_eq]; field_simp [hcm_pos.ne', hb_pos.ne']
    have hba_pos : 0 < d12B t / d12A t := by rw [hba_eq]; positivity
    have hba_ub : d12B t / d12A t ≤ 6 * (49 / 50 : ℝ) := by
      rw [hba_eq]
      calc cm * (1 + s) ^ 2
          ≤ cm * (1 + sHi) ^ 2 := mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hb_pos.le hb_hi 2) hcm_pos.le
        _ ≤ 6 * (49 / 50 : ℝ) := hba_le
    have hlog_ba := log_ratio_le_of_le_588 hba_pos hba_ub
    have hlog_c := log_three_add_inv2000_le
    have hlog_m := log_mmin_inv_le ht14
    have h2hi : Real.log 2 ≤ 6931471808 / 10000000000 := by linarith [Real.log_two_lt_d9]
    have h3hi : Real.log 3 ≤ 1098612289 / 1000000000 := by linarith [Real.log_three_lt_d9]
    have h3pos : 0 ≤ Real.log 3 := by linarith [Real.log_three_gt_d9]
    have hYR_mul : (d12Y t / d12R t) * Real.log 3
        ≤ ((2 - 2 / (1 + sHi)) / (cm * (1 + sLo) - 1 / (1 + sLo))) * (1098612289 / 1000000000 : ℝ) :=
      mul_le_mul hYR_hi h3hi h3pos (div_nonneg (by linarith [hY_hi, hY_nn]) hRlo_pos.le)
    linarith

/-- Certified `exp(L) < target` helper from a smooth factorization `2^i * 3^j * 5^k ≤ target`. -/
private theorem nat_le_of_exp_bound {y i j k target : ℕ} {L : ℝ}
    (hy : 0 < y) (hL : Real.log (y : ℝ) ≤ L)
    (hsmooth : 2 ^ i * 3 ^ j * 5 ^ k ≤ target)
    (hcmp : L < (i : ℝ) * (6931471803 / 10000000000 : ℝ)
        + (j : ℝ) * (1098612288 / 1000000000 : ℝ)
        + (k : ℝ) * (1609437912 / 1000000000 : ℝ)) :
    y ≤ target := by
  have hypos : (0 : ℝ) < y := by exact_mod_cast hy
  have h2lo : (6931471803 / 10000000000 : ℝ) ≤ Real.log 2 := by linarith [Real.log_two_gt_d9]
  have h3lo : (1098612288 / 1000000000 : ℝ) ≤ Real.log 3 := by linarith [Real.log_three_gt_d9]
  have h5lo : (1609437912 / 1000000000 : ℝ) ≤ Real.log 5 := by linarith [Real.log_five_gt_d9]
  have hlog_sm : Real.log ((2 ^ i * 3 ^ j * 5 ^ k : ℕ) : ℝ)
      = (i : ℝ) * Real.log 2 + (j : ℝ) * Real.log 3 + (k : ℝ) * Real.log 5 := by
    push_cast
    rw [Real.log_mul (by positivity) (by positivity),
        Real.log_mul (by positivity) (by positivity),
        Real.log_pow, Real.log_pow, Real.log_pow]
  have hlog_lt : Real.log (y : ℝ) < Real.log (target : ℝ) := by
    calc Real.log (y : ℝ)
        ≤ L := hL
      _ < (i : ℝ) * (6931471803 / 10000000000 : ℝ)
          + (j : ℝ) * (1098612288 / 1000000000 : ℝ)
          + (k : ℝ) * (1609437912 / 1000000000 : ℝ) := hcmp
      _ ≤ (i : ℝ) * Real.log 2 + (j : ℝ) * Real.log 3 + (k : ℝ) * Real.log 5 := by
          have hi : (i : ℝ) * (6931471803 / 10000000000 : ℝ) ≤ (i : ℝ) * Real.log 2 :=
            mul_le_mul_of_nonneg_left h2lo (Nat.cast_nonneg i)
          have hj : (j : ℝ) * (1098612288 / 1000000000 : ℝ) ≤ (j : ℝ) * Real.log 3 :=
            mul_le_mul_of_nonneg_left h3lo (Nat.cast_nonneg j)
          have hk : (k : ℝ) * (1609437912 / 1000000000 : ℝ) ≤ (k : ℝ) * Real.log 5 :=
            mul_le_mul_of_nonneg_left h5lo (Nat.cast_nonneg k)
          linarith
      _ = Real.log ((2 ^ i * 3 ^ j * 5 ^ k : ℕ) : ℝ) := hlog_sm.symm
      _ ≤ Real.log (target : ℝ) :=
          Real.log_le_log (by positivity) (by exact_mod_cast hsmooth)
  have hlt : (y : ℝ) < (target : ℝ) := by
    rw [← Real.exp_log hypos, ← Real.exp_log (show (0 : ℝ) < target by
      have : 0 < 2 ^ i * 3 ^ j * 5 ^ k := by positivity
      exact_mod_cast lt_of_lt_of_le this hsmooth)]
    exact Real.exp_lt_exp.mpr hlog_lt
  exact (show y < target by exact_mod_cast hlt).le

private theorem log_le_of_hyp {t x y : ℕ} {mLB rUB : ℝ}
    (hd : D12SpectralHyp t) (h : IsSol t x y) (h12 : 12 ∣ y) (hy : 2000 < y)
    (hm : mLB ≤ d12Margin t) (hr : d12Rhs t ≤ rUB) (hmpos : 0 < mLB) :
    Real.log (y : ℝ) ≤ rUB / mLB := by
  have hlog_nn : 0 ≤ Real.log (y : ℝ) :=
    Real.log_nonneg (by exact_mod_cast (by omega : 1 ≤ y))
  have hineq := hd x y h h12 hy
  have hmul : mLB * Real.log (y : ℝ) ≤ rUB :=
    le_trans (mul_le_mul_of_nonneg_right hm hlog_nn) (le_trans hineq hr)
  exact (le_div_iff₀' hmpos).mpr hmul

theorem d12_enclose_14 : (39034 / 10000 : ℝ) ≤ d12Margin 14 ∧ d12Rhs 14 ≤ 5485 / 100 :=
  d12_enclose (t := 14) (cm := 392 / 195)
    (sLo := 70890833 / 100000000) (sHi := 70890834 / 100000000)
    (th := -9324 / 10000)
    (by norm_num)
    (by unfold d12Cm d12QQ d12Q; norm_num)
    (by unfold d12ThetaSafe; norm_num)
    (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)

theorem d12_enclose_15 : (54382 / 10000 : ℝ) ≤ d12Margin 15 ∧ d12Rhs 15 ≤ 5486 / 100 :=
  d12_enclose (t := 15) (cm := 225 / 112)
    (sLo := 70867638 / 100000000) (sHi := 70867639 / 100000000)
    (th := -9322 / 10000)
    (by norm_num)
    (by unfold d12Cm d12QQ d12Q; norm_num)
    (by unfold d12ThetaSafe; norm_num)
    (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)

theorem d12_enclose_16 : (69705 / 10000 : ℝ) ≤ d12Margin 16 ∧ d12Rhs 16 ≤ 5487 / 100 :=
  d12_enclose (t := 16) (cm := 512 / 255)
    (sLo := 70848650 / 100000000) (sHi := 70848651 / 100000000)
    (th := -9321 / 10000)
    (by norm_num)
    (by unfold d12Cm d12QQ d12Q; norm_num)
    (by unfold d12ThetaSafe; norm_num)
    (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)

theorem d12_enclose_17 : (85008 / 10000 : ℝ) ≤ d12Margin 17 ∧ d12Rhs 17 ≤ 5488 / 100 :=
  d12_enclose (t := 17) (cm := 289 / 144)
    (sLo := 70832909 / 100000000) (sHi := 70832910 / 100000000)
    (th := -9319 / 10000)
    (by norm_num)
    (by unfold d12Cm d12QQ d12Q; norm_num)
    (by unfold d12ThetaSafe; norm_num)
    (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)

theorem d12_enclose_18 : (100294 / 10000 : ℝ) ≤ d12Margin 18 ∧ d12Rhs 18 ≤ 5488 / 100 :=
  d12_enclose (t := 18) (cm := 648 / 323)
    (sLo := 70819715 / 100000000) (sHi := 70819716 / 100000000)
    (th := -9318 / 10000)
    (by norm_num)
    (by unfold d12Cm d12QQ d12Q; norm_num)
    (by unfold d12ThetaSafe; norm_num)
    (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)

theorem d12_t14_y_le {x y : ℕ} (hd : D12SpectralHyp 14) (h : IsSol 14 x y) (hy : 2000 < y) :
    y ≤ 1300000 :=
  nat_le_of_exp_bound (i := 7) (j := 4) (k := 3) (by omega)
    (log_le_of_hyp hd h (t14_dvd_twelve h) hy d12_enclose_14.1 d12_enclose_14.2 (by norm_num))
    (by norm_num) (by norm_num)

theorem d12_t15_y_le {x y : ℕ} (hd : D12SpectralHyp 15) (h : IsSol 15 x y) (hy : 2000 < y) :
    y ≤ 25000 :=
  nat_le_of_exp_bound (i := 3) (j := 0) (k := 5) (by omega)
    (log_le_of_hyp hd h (t15_dvd_twelve h) hy d12_enclose_15.1 d12_enclose_15.2 (by norm_num))
    (by norm_num) (by norm_num)

theorem d12_t16_y_le {x y : ℕ} (hd : D12SpectralHyp 16) (h : IsSol 16 x y) (hy : 2000 < y) :
    y ≤ 3000 :=
  nat_le_of_exp_bound (i := 3) (j := 1) (k := 3) (by omega)
    (log_le_of_hyp hd h (t16_dvd_twelve h) hy d12_enclose_16.1 d12_enclose_16.2 (by norm_num))
    (by norm_num) (by norm_num)

theorem d12_t17_y_le {x y : ℕ} (hd : D12SpectralHyp 17) (h : IsSol 17 x y) (hy : 2000 < y) :
    y ≤ 2000 :=
  nat_le_of_exp_bound (i := 4) (j := 0) (k := 3) (by omega)
    (log_le_of_hyp hd h (t17_dvd_twelve h) hy d12_enclose_17.1 d12_enclose_17.2 (by norm_num))
    (by norm_num) (by norm_num)

theorem d12_t18_y_le {x y : ℕ} (hd : D12SpectralHyp 18) (h : IsSol 18 x y) (hy : 2000 < y) :
    y ≤ 2000 :=
  nat_le_of_exp_bound (i := 4) (j := 0) (k := 3) (by omega)
    (log_le_of_hyp hd h (t18_dvd_twelve h) hy d12_enclose_18.1 d12_enclose_18.2 (by norm_num))
    (by norm_num) (by norm_num)

end -- noncomputable section

/-! ## Section 3: Pure-Lean `decide +kernel` QR Bitmask Sieve Engine (`0` `native_decide`) -/

private theorem four_mul_repunit_mod_eq_sq_add_three {p x y n : ℕ}
    (h : x ^ 2 + x + 1 = repunit y n) :
    (4 * repunit y n : ZMod p) = (2 * (x : ZMod p) + 1) ^ 2 + 3 := by
  have hnat : 4 * repunit y n = (2 * x + 1) ^ 2 + 3 := by rw [← h]; ring
  have h' := congrArg (fun m : ℕ => (m : ZMod p)) hnat
  simpa [Nat.cast_mul, Nat.cast_add, Nat.cast_pow, Nat.cast_one] using h'

def repunitModAux (r p acc cur : ℕ) : ℕ → ℕ
  | 0 => acc
  | k + 1 => repunitModAux r p ((acc + cur) % p) ((cur * r) % p) k

theorem repunitModAux_cast (r p acc cur k : ℕ) :
    ((repunitModAux r p acc cur k : ℕ) : ZMod p) =
      (acc : ZMod p) + (cur : ZMod p) * ∑ i ∈ Finset.range k, (r : ZMod p) ^ i := by
  induction k generalizing acc cur with
  | zero => simp [repunitModAux]
  | succ m ih =>
    simp only [repunitModAux, ih, Finset.sum_range_succ', pow_zero, ZMod.natCast_mod,
      Nat.cast_add, Nat.cast_mul, pow_succ', mul_add, Finset.mul_sum, mul_one]
    have hsum : ∑ i ∈ Finset.range m, (cur : ZMod p) * (r : ZMod p) * (r : ZMod p) ^ i =
        ∑ i ∈ Finset.range m, (cur : ZMod p) * ((r : ZMod p) * (r : ZMod p) ^ i) :=
      Finset.sum_congr rfl fun _ _ => by ring
    rw [hsum]
    ring

def repunitMod (r n p : ℕ) : ℕ :=
  repunitModAux (r % p) p 0 (1 % p) n

theorem repunitMod_cast (r n p : ℕ) :
    ((repunitMod r n p : ℕ) : ZMod p) = ∑ i ∈ Finset.range n, (r : ZMod p) ^ i := by
  simp [repunitMod, repunitModAux_cast, ZMod.natCast_mod]

def discMod (p n r : ℕ) : ℕ :=
  (4 * repunitMod r n p + 3 * (p - 1)) % p

theorem discMod_cast {p n r : ℕ} (hp : 0 < p) :
    ((discMod p n r : ℕ) : ZMod p) =
      4 * ∑ i ∈ Finset.range n, (r : ZMod p) ^ i - 3 := by
  unfold discMod
  have h3p : ((3 * (p - 1) : ℕ) : ZMod p) = -3 := by
    have h1 : (p - 1) + 1 = p := Nat.sub_add_cancel hp
    have h2 : ((p - 1 : ℕ) : ZMod p) = -1 := by
      have hc := congrArg (fun m : ℕ => (m : ZMod p)) h1
      simp only [Nat.cast_add, Nat.cast_one, ZMod.natCast_self] at hc
      exact eq_neg_of_add_eq_zero_left hc
    rw [Nat.cast_mul, h2]
    ring
  simp only [ZMod.natCast_mod, Nat.cast_add, Nat.cast_mul, repunitMod_cast, h3p]
  ring

private theorem testBit_setBit_of_true {acc i j : ℕ} (h : acc.testBit j = true) :
    (acc ||| (1 <<< i)).testBit j = true := by
  rw [Nat.testBit_or, h, Bool.true_or]

private theorem testBit_setBit_self (acc i : ℕ) :
    (acc ||| (1 <<< i)).testBit i = true := by
  rw [Nat.testBit_or, Nat.one_shiftLeft, Nat.testBit_two_pow_self, Bool.or_true]

private theorem foldl_setBit_preserve {α : Type*} (f : α → ℕ) (xs : List α) (acc j : ℕ)
    (h : acc.testBit j = true) :
    (xs.foldl (fun m a => m ||| (1 <<< f a)) acc).testBit j = true := by
  induction xs generalizing acc with
  | nil => exact h
  | cons a rest ih => exact ih _ (testBit_setBit_of_true h)

private theorem foldl_setBit_mem {α : Type*} (f : α → ℕ) (xs : List α) (acc : ℕ) {a : α}
    (ha : a ∈ xs) :
    (xs.foldl (fun m b => m ||| (1 <<< f b)) acc).testBit (f a) = true := by
  induction xs generalizing acc with
  | nil => cases ha
  | cons b rest ih =>
    rcases List.mem_cons.mp ha with rfl | hrest
    · exact foldl_setBit_preserve f rest _ (f a) (testBit_setBit_self acc (f a))
    · exact ih _ hrest

def qrMask (p : ℕ) : ℕ :=
  (List.range (p / 2 + 1)).foldl (fun acc a => acc ||| (1 <<< ((a * a) % p))) 0

theorem testBit_qrMask_sq {p a : ℕ} (ha : a ≤ p / 2) :
    (qrMask p).testBit ((a * a) % p) = true :=
  foldl_setBit_mem (fun a => (a * a) % p) (List.range (p / 2 + 1)) 0
    (List.mem_range.mpr (by omega))

theorem allowedResidue_eq_true_of_eq {p n x y : ℕ} (hp : 0 < p)
    (h : x ^ 2 + x + 1 = repunit y n) :
    (qrMask p).testBit (discMod p n (y % p)) = true := by
  let u := (2 * x + 1) % p
  have hu : u < p := Nat.mod_lt _ hp
  let a := if u ≤ p / 2 then u else p - u
  have ha_le : a ≤ p / 2 := by dsimp only [a]; split_ifs <;> omega
  have ha_sq : ((a * a : ℕ) : ZMod p) = ((2 * x + 1) ^ 2 : ZMod p) := by
    have hu_cast : (u : ZMod p) = (2 * x + 1 : ZMod p) := by simp [u, ZMod.natCast_mod]
    by_cases hle : u ≤ p / 2
    · simp only [a, hle, ↓reduceIte, Nat.cast_mul, hu_cast]; ring
    · simp only [a, hle, ↓reduceIte, Nat.cast_mul]
      have hsub : ((p - u : ℕ) : ZMod p) = -(u : ZMod p) := by
        rw [Nat.cast_sub (le_of_lt hu), ZMod.natCast_self, zero_sub]
      rw [hsub, hu_cast]; ring
  have hdisc_cast : ((discMod p n (y % p) : ℕ) : ZMod p) = ((2 * x + 1) ^ 2 : ZMod p) := by
    rw [discMod_cast hp]
    have h4 := four_mul_repunit_mod_eq_sq_add_three (p := p) h
    simp only [repunit, Mod4Eq2Kill.repunit, Nat.cast_sum, Nat.cast_pow, ZMod.natCast_mod] at h4 ⊢
    rw [h4]; ring
  have hmod_eq : (a * a) % p = discMod p n (y % p) % p :=
    (ZMod.natCast_eq_natCast_iff (a * a) (discMod p n (y % p)) p).mp (ha_sq.trans hdisc_cast.symm)
  have hdisc_lt : discMod p n (y % p) < p := Nat.mod_lt _ hp
  rw [Nat.mod_eq_of_lt hdisc_lt] at hmod_eq
  rw [← hmod_eq]
  exact testBit_qrMask_sq ha_le

def checkSeedMaskLoop (p W n qr seed : ℕ) : ℕ → Bool
  | 0 => true
  | j + 1 =>
    if !qr.testBit (discMod p n ((j * W) % p)) || seed.testBit j then
      checkSeedMaskLoop p W n qr seed j
    else false

def checkSeedMask (p W n seed : ℕ) : Bool :=
  checkSeedMaskLoop p W n (qrMask p) seed p

theorem checkSeedMaskLoop_sound {p W n qr seed m j : ℕ}
    (hchk : checkSeedMaskLoop p W n qr seed m = true)
    (hj : j < m)
    (hbit : qr.testBit (discMod p n ((j * W) % p)) = true) :
    seed.testBit j = true := by
  induction m with
  | zero => omega
  | succ k ih =>
    unfold checkSeedMaskLoop at hchk
    cases hcond : (!qr.testBit (discMod p n ((k * W) % p)) || seed.testBit k)
    · simp only [hcond, Bool.false_eq_true, ↓reduceIte] at hchk
    · simp only [hcond, ↓reduceIte] at hchk
      by_cases heq : j = k
      · subst heq
        simp only [hbit, Bool.not_true, Bool.false_or] at hcond
        exact hcond
      · exact ih hchk (by omega)

theorem checkSeedMask_sound {p W n seed j x y : ℕ} (hp : 0 < p) (hj : j < p)
    (hchk : checkSeedMask p W n seed = true)
    (heq : x ^ 2 + x + 1 = repunit y n)
    (hres : y % p = (j * W) % p) :
    seed.testBit j = true := by
  have hbit := allowedResidue_eq_true_of_eq hp heq
  rw [hres] at hbit
  exact checkSeedMaskLoop_sound hchk hj hbit

def doubleMask (m cur : ℕ) : ℕ := m ||| (m <<< cur)

def repeatMaskAux (m cur : ℕ) : ℕ → ℕ
  | 0 => m
  | fuel + 1 => repeatMaskAux (doubleMask m cur) (cur * 2) fuel

def mkPeriodicMask (B p seed fuel : ℕ) : ℕ :=
  (repeatMaskAux seed p fuel) &&& ((1 <<< (B + p)) - 1)

private def CoversPer (f : ℕ → Bool) (p m cur : ℕ) : Prop :=
  p ∣ cur ∧ ∀ i < cur, f (i % p) = true → m.testBit i = true

private theorem CoversPer.double {f : ℕ → Bool} {p m cur : ℕ}
    (h : CoversPer f p m cur) :
    CoversPer f p (doubleMask m cur) (cur * 2) := by
  rcases h with ⟨hdvd, hcov⟩
  refine ⟨dvd_mul_of_dvd_left hdvd 2, ?_⟩
  intro i hi hfi
  unfold doubleMask
  rw [Nat.testBit_or]
  by_cases hlt : i < cur
  · rw [hcov i hlt hfi, Bool.true_or]
  · have hge : cur ≤ i := Nat.le_of_not_lt hlt
    have hsub_lt : i - cur < cur := by omega
    have hmod_eq : (i - cur) % p = i % p := by
      rcases hdvd with ⟨q, hq⟩
      have hadd : (i - cur) + p * q = i := by omega
      conv_rhs => rw [← hadd]
      rw [Nat.add_mul_mod_self_left]
    have hbit : (m <<< cur).testBit i = true := by
      rw [Nat.testBit_shiftLeft]
      simp only [hge, decide_true, Bool.true_and]
      exact hcov (i - cur) hsub_lt (by rwa [hmod_eq])
    rw [hbit, Bool.or_true]

private theorem CoversPer.repeat {f : ℕ → Bool} {p m cur : ℕ} (fuel : ℕ)
    (h : CoversPer f p m cur) :
    CoversPer f p (repeatMaskAux m cur fuel) (cur * 2 ^ fuel) := by
  induction fuel generalizing m cur with
  | zero => simpa [repeatMaskAux] using h
  | succ k ih =>
    have h' := ih h.double
    simp only [repeatMaskAux]
    convert h' using 1
    ring

private theorem testBit_mkPeriodicMask {f : ℕ → Bool} {B p seed fuel i : ℕ}
    (hfuel : B + p ≤ p * 2 ^ fuel)
    (hseed : ∀ j < p, f j = true → seed.testBit j = true)
    (hi : i < B + p)
    (hfi : f (i % p) = true) :
    (mkPeriodicMask B p seed fuel).testBit i = true := by
  have hbase : CoversPer f p seed p := by
    refine ⟨dvd_refl p, ?_⟩
    intro j hj hfj
    rw [Nat.mod_eq_of_lt hj] at hfj
    exact hseed j hj hfj
  have hrep := CoversPer.repeat fuel hbase
  have hbit := hrep.2 i (lt_of_lt_of_le hi hfuel) hfi
  unfold mkPeriodicMask
  rw [Nat.testBit_and, hbit, Nat.one_shiftLeft, Nat.testBit_two_pow_sub_one,
      decide_eq_true hi, Bool.true_and]

structure PrimeSpec where
  p : ℕ
  W : ℕ
  invW : ℕ
  seed : ℕ
  fuel : ℕ

def checkPrimeSpec (B W n : ℕ) (ps : PrimeSpec) : Bool :=
  Nat.blt 0 ps.p &&
  (ps.W == W) &&
  ((ps.invW * ps.W) % ps.p == 1) &&
  Nat.ble (B + ps.p) (ps.p * 2 ^ ps.fuel) &&
  checkSeedMask ps.p ps.W n ps.seed

structure BuiltPrime where
  p : ℕ
  invW : ℕ
  mask : ℕ

def buildPrime (B : ℕ) (ps : PrimeSpec) : BuiltPrime :=
  { p := ps.p, invW := ps.invW, mask := mkPeriodicMask B ps.p ps.seed ps.fuel }

private def BuiltPrime.Sound (B W n : ℕ) (bp : BuiltPrime) : Prop :=
  0 < bp.p ∧
  (bp.invW * W) % bp.p = 1 ∧
  ∀ i < B + bp.p, ∀ x y,
    x ^ 2 + x + 1 = repunit y n →
    y % bp.p = (i * W) % bp.p →
    bp.mask.testBit i = true

private theorem buildPrime_sound {B W n : ℕ} {ps : PrimeSpec}
    (hchk : checkPrimeSpec B W n ps = true) :
    (buildPrime B ps).Sound B W n := by
  unfold checkPrimeSpec at hchk
  simp only [Bool.and_eq_true, beq_iff_eq, Nat.blt_eq, Nat.ble_eq] at hchk
  rcases hchk with ⟨⟨⟨⟨hp, hW⟩, hinv⟩, hfuel⟩, hseed⟩
  refine ⟨hp, ?_, ?_⟩
  · simpa [buildPrime, hW] using hinv
  · intro i hi x y heq hres
    let f : ℕ → Bool := fun j => ps.seed.testBit j
    have hcov : (mkPeriodicMask B ps.p ps.seed ps.fuel).testBit i = true := by
      apply testBit_mkPeriodicMask (f := f) hfuel (fun _ _ h => h) hi
      have hmod_lt : i % ps.p < ps.p := Nat.mod_lt i hp
      have hres' : y % ps.p = ((i % ps.p) * ps.W) % ps.p := by
        dsimp only [buildPrime] at hres
        rw [Nat.mod_mul_mod, hW]
        exact hres
      exact checkSeedMask_sound hp hmod_lt hseed heq hres'
    simpa [buildPrime] using hcov

def sieveAux (acc s0 : ℕ) : List BuiltPrime → ℕ
  | [] => acc
  | bp :: rest =>
    if acc == 0 then 0
    else
      let s := ((s0 % bp.p) * bp.invW) % bp.p
      let m := if s == 0 then bp.mask else bp.mask >>> s
      sieveAux (acc &&& m) s0 rest

private theorem shift_mod_eq {p W invW s0 k : ℕ}
    (hinv : (invW * W) % p = 1) :
    (s0 + k * W) % p = ((((s0 % p) * invW) % p + k) * W) % p := by
  have hs : ((((s0 % p) * invW) % p) * W) % p = s0 % p := by
    calc ((((s0 % p) * invW) % p) * W) % p
        = (((s0 % p) * invW) * W) % p := Nat.mod_mul_mod _ _ _
      _ = ((s0 % p) * (invW * W)) % p := by rw [Nat.mul_assoc]
      _ = ((s0 % p) * ((invW * W) % p)) % p := by rw [Nat.mul_mod_mod]
      _ = (s0 % p * 1) % p := by rw [hinv]
      _ = s0 % p := by rw [Nat.mul_one, Nat.mod_mod]
  calc (s0 + k * W) % p
      = (s0 % p + (k * W) % p) % p := Nat.add_mod _ _ _
    _ = (((((s0 % p) * invW) % p) * W) % p + (k * W) % p) % p := by rw [hs]
    _ = (((s0 % p) * invW) % p * W + k * W) % p := (Nat.add_mod _ _ _).symm
    _ = ((((s0 % p) * invW) % p + k) * W) % p := by rw [← Nat.add_mul]

private theorem sieveAux_testBit_of_sol {B W n start k x acc : ℕ} {bps : List BuiltPrime}
    (hk : k < B)
    (hsound : ∀ bp ∈ bps, bp.Sound B W n)
    (hacc : acc.testBit k = true)
    (heq : x ^ 2 + x + 1 = repunit ((start + k) * W) n) :
    (sieveAux acc (start * W) bps).testBit k = true := by
  induction bps generalizing acc with
  | nil => exact hacc
  | cons bp rest ih =>
    unfold sieveAux
    cases h0 : (acc == 0)
    · simp only [Bool.false_eq_true, ↓reduceIte]
      have hbp : bp.Sound B W n := hsound bp (List.mem_cons_self)
      have hrest : ∀ q ∈ rest, q.Sound B W n := fun q hq => hsound q (List.mem_cons_of_mem _ hq)
      rcases hbp with ⟨hp, hinv, hcov⟩
      let s0 := start * W
      let s := ((s0 % bp.p) * bp.invW) % bp.p
      have hs_lt : s < bp.p := Nat.mod_lt _ hp
      have hsk_lt : s + k < B + bp.p := by omega
      have hy_eq : (start + k) * W = s0 + k * W := by dsimp only [s0]; ring
      have hres : ((start + k) * W) % bp.p = ((s + k) * W) % bp.p := by
        rw [hy_eq]; exact shift_mod_eq hinv
      have hmask_bit : bp.mask.testBit (s + k) = true := hcov (s + k) hsk_lt x _ heq hres
      have hshifted : (if s == 0 then bp.mask else bp.mask >>> s).testBit k = true := by
        cases hs0 : (s == 0)
        · simp only [Bool.false_eq_true, ↓reduceIte, Nat.testBit_shiftRight]
          exact hmask_bit
        · have hs_eq : s = 0 := beq_iff_eq.mp hs0
          simp only [↓reduceIte]
          simpa [hs_eq] using hmask_bit
      apply ih hrest
      rw [Nat.testBit_and, hacc, hshifted, Bool.true_and]
    · exfalso
      rw [beq_iff_eq.mp h0, Nat.zero_testBit] at hacc
      exact Bool.false_ne_true hacc

def checkRange (B W _n start : ℕ) (specs : List PrimeSpec) : Bool :=
  sieveAux ((1 <<< B) - 1) (start * W) (specs.map (buildPrime B)) == 0

theorem checkRange_sound {t n B start ymax x y : ℕ} {specs : List PrimeSpec}
    (hn : n = 2 * t)
    (hspecs : specs.all (checkPrimeSpec B 12 n) = true)
    (hrange : checkRange B 12 n start specs = true)
    (hlo : 2000 < y)
    (hhi : y ≤ ymax)
    (h12 : 12 ∣ y)
    (hstart : start * 12 ≤ 2012)
    (hstart_gt : 2000 < start * 12)
    (hend : ymax < (start + B) * 12)
    (hsol : IsSol t x y) : False := by
  obtain ⟨q, rfl⟩ := h12
  have hq_ge : start ≤ q := by omega
  have hk_lt : q - start < B := by omega
  have hy_eq : 12 * q = (start + (q - start)) * 12 := by omega
  have hr : x ^ 2 + x + 1 = repunit ((start + (q - start)) * 12) n := by
    have h0 := eq_repunit_of_isSol hsol
    rw [hy_eq, ← hn] at h0
    exact h0
  have hsound : ∀ bp ∈ specs.map (buildPrime B), bp.Sound B 12 n := by
    intro bp hbp
    rcases List.mem_map.mp hbp with ⟨ps, hps, rfl⟩
    exact buildPrime_sound (List.all_eq_true.mp hspecs ps hps)
  have hinit : ((1 <<< B) - 1).testBit (q - start) = true := by
    rw [Nat.one_shiftLeft, Nat.testBit_two_pow_sub_one, decide_eq_true hk_lt]
  have ht := sieveAux_testBit_of_sol hk_lt hsound hinit hr
  have hzero : sieveAux ((1 <<< B) - 1) (start * 12) (specs.map (buildPrime B)) = 0 :=
    beq_iff_eq.mp hrange
  rw [hzero, Nat.zero_testBit] at ht
  exact Bool.false_ne_true ht

/-! ### Prime lists for `t = 14, 15, 16` (`W = 12`, `start = 167`, `0` survivors) -/

/-- `t = 14` (`n = 28`): kills all `108,167` candidates `12 * q` with `2004 ≤ 12 * q ≤ 1,299,996`
(`q ∈ [167, 108,333]`) using 9 odd primes `[29, 17, 23, 5, 53, 41, 83, 59, 13]`. -/
def specsT14 : List PrimeSpec := [
  { p := 29, W := 12, invW := 17, seed := 0x20001, fuel := 12 },
  { p := 17, W := 12, invW := 10, seed := 0x19021, fuel := 13 },
  { p := 23, W := 12, invW := 2, seed := 0x102543, fuel := 13 },
  { p := 5, W := 12, invW := 3, seed := 0x9, fuel := 15 },
  { p := 53, W := 12, invW := 31, seed := 0x1e0c3d4814f065, fuel := 11 },
  { p := 41, W := 12, invW := 24, seed := 0x38086cb5f3, fuel := 12 },
  { p := 83, W := 12, invW := 7, seed := 0x205782c1512ef4ec3e9dd, fuel := 11 },
  { p := 59, W := 12, invW := 5, seed := 0x3ace5174da8b213, fuel := 11 },
  { p := 13, W := 12, invW := 12, seed := 0x737, fuel := 14 }
]

/-- `t = 15` (`n = 30`): kills all `1,917` candidates `12 * q` with `2004 ≤ 12 * q ≤ 24,996`
(`q ∈ [167, 2,083]`) using 5 odd primes `[11, 41, 71, 97, 167]`. -/
def specsT15 : List PrimeSpec := [
  { p := 11, W := 12, invW := 1, seed := 0x1, fuel := 8 },
  { p := 41, W := 12, invW := 24, seed := 0xf0b2100b15, fuel := 6 },
  { p := 71, W := 12, invW := 6, seed := 0x1438f630e519391c85, fuel := 5 },
  { p := 97, W := 12, invW := 89, seed := 0x154c8027a1b7bd6e809060b8b, fuel := 5 },
  { p := 167, W := 12, invW := 14, seed := 0x4dfdfcf115250ae2c080a272bfd0f17561f84f12a5, fuel := 4 }
]

/-- `t = 16` (`n = 32`): kills all `84` candidates `12 * q` with `2004 ≤ 12 * q ≤ 3,000`
(`q ∈ [167, 250]`) using 2 odd primes `[17, 167]`. -/
def specsT16 : List PrimeSpec := [
  { p := 17, W := 12, invW := 10, seed := 0x1, fuel := 3 },
  { p := 167, W := 12, invW := 14, seed := 0x299d2d10b678d14830a9143a53cd9098d6d98fb9a3, fuel := 1 }
]

theorem specsT14_ok : specsT14.all (checkPrimeSpec 108167 12 28) = true := by decide +kernel
theorem specsT15_ok : specsT15.all (checkPrimeSpec 1917 12 30) = true := by decide +kernel
theorem specsT16_ok : specsT16.all (checkPrimeSpec 84 12 32) = true := by decide +kernel

theorem sieveT14_ok : checkRange 108167 12 28 167 specsT14 = true := by decide +kernel
theorem sieveT15_ok : checkRange 1917 12 30 167 specsT15 = true := by decide +kernel
theorem sieveT16_ok : checkRange 84 12 32 167 specsT16 = true := by decide +kernel

/-! ## Section 4: Main Conditional Theorems (`t = 14, 15, 16, 17, 18`)

All five theorems below depend ONLY on the **OPEN external hypothesis** `D12SpectralHyp t`
(requiring `SL_2(ℤ[√3])` generalization of `OAI` `Spectral.Flag.mat`).
They do **NOT** close `R1.H2` or remove `GRH=1` on `t = 14..18` until discharged! -/

/-- **Conditional on OPEN `D12SpectralHyp 14`**: no solution to Goormaghtigh `t = 14` with `y > 2000`. -/
theorem t14_no_sol_of_d12 {x y : ℕ} (hd : D12SpectralHyp 14)
    (h : IsSol 14 x y) (hy : 2000 < y) : False :=
  checkRange_sound (t := 14) (n := 28) (B := 108167) (start := 167) (ymax := 1300000)
    (by norm_num) specsT14_ok sieveT14_ok hy (d12_t14_y_le hd h hy)
    (t14_dvd_twelve h) (by norm_num) (by norm_num) (by norm_num) h

/-- **Conditional on OPEN `D12SpectralHyp 15`**: no solution to Goormaghtigh `t = 15` with `y > 2000`. -/
theorem t15_no_sol_of_d12 {x y : ℕ} (hd : D12SpectralHyp 15)
    (h : IsSol 15 x y) (hy : 2000 < y) : False :=
  checkRange_sound (t := 15) (n := 30) (B := 1917) (start := 167) (ymax := 25000)
    (by norm_num) specsT15_ok sieveT15_ok hy (d12_t15_y_le hd h hy)
    (t15_dvd_twelve h) (by norm_num) (by norm_num) (by norm_num) h

/-- **Conditional on OPEN `D12SpectralHyp 16`**: no solution to Goormaghtigh `t = 16` with `y > 2000`. -/
theorem t16_no_sol_of_d12 {x y : ℕ} (hd : D12SpectralHyp 16)
    (h : IsSol 16 x y) (hy : 2000 < y) : False :=
  checkRange_sound (t := 16) (n := 32) (B := 84) (start := 167) (ymax := 3000)
    (by norm_num) specsT16_ok sieveT16_ok hy (d12_t16_y_le hd h hy)
    (t16_dvd_twelve h) (by norm_num) (by norm_num) (by norm_num) h

/-- **Conditional on OPEN `D12SpectralHyp 17`**: no solution to Goormaghtigh `t = 17` with `y > 2000`
(`y_max ≤ 632.7 < 2000`, zero sieve needed). -/
theorem t17_no_sol_of_d12 {x y : ℕ} (hd : D12SpectralHyp 17)
    (h : IsSol 17 x y) (hy : 2000 < y) : False := by
  have hle := d12_t17_y_le hd h hy
  omega

/-- **Conditional on OPEN `D12SpectralHyp 18`**: no solution to Goormaghtigh `t = 18` with `y > 2000`
(`y_max ≤ 236.7 < 2000`, zero sieve needed). -/
theorem t18_no_sol_of_d12 {x y : ℕ} (hd : D12SpectralHyp 18)
    (h : IsSol 18 x y) (hy : 2000 < y) : False := by
  have hle := d12_t18_y_le hd h hy
  omega

/-- Combined conditional theorem for all `t ∈ {14, 15, 16, 17, 18}` (conditional on OPEN `D12SpectralHyp`). -/
theorem t14_to_t18_no_sol_of_d12 {t x y : ℕ}
    (ht : t = 14 ∨ t = 15 ∨ t = 16 ∨ t = 17 ∨ t = 18)
    (hd : D12SpectralHyp t) (h : IsSol t x y) (hy : 2000 < y) : False := by
  rcases ht with rfl | rfl | rfl | rfl | rfl
  · exact t14_no_sol_of_d12 hd h hy
  · exact t15_no_sol_of_d12 hd h hy
  · exact t16_no_sol_of_d12 hd h hy
  · exact t17_no_sol_of_d12 hd h hy
  · exact t18_no_sol_of_d12 hd h hy

/-! ## Section 5: Axiom Audit -/

#print axioms t14_dvd_twelve
#print axioms t15_dvd_twelve
#print axioms t16_dvd_twelve
#print axioms t17_dvd_twelve
#print axioms t18_dvd_twelve
#print axioms d12_enclose_14
#print axioms d12_enclose_15
#print axioms d12_enclose_16
#print axioms d12_enclose_17
#print axioms d12_enclose_18
#print axioms d12_t14_y_le
#print axioms d12_t15_y_le
#print axioms d12_t16_y_le
#print axioms d12_t17_y_le
#print axioms d12_t18_y_le
#print axioms specsT14_ok
#print axioms specsT15_ok
#print axioms specsT16_ok
#print axioms sieveT14_ok
#print axioms sieveT15_ok
#print axioms sieveT16_ok
#print axioms t14_no_sol_of_d12
#print axioms t15_no_sol_of_d12
#print axioms t16_no_sol_of_d12
#print axioms t17_no_sol_of_d12
#print axioms t18_no_sol_of_d12
#print axioms t14_to_t18_no_sol_of_d12

end T14T18D12SieveClosed
