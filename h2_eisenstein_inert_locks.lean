import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Zify
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Ring.Parity
import Mathlib.Data.Int.Lemmas
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.FieldTheory.Finite.Basic
import h2_y_mod4_eq2_kill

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

#print axioms EisenMod.pow_prime_eq_conj
#print axioms EisenMod.pow_prime_add_one
#print axioms h2_eisenstein_inert_lock_y_sub_one
#print axioms h2_eisenstein_inert_lock_y
#print axioms h2_eisenstein_inert_combined

end GoormaghtighH2InertLocks
