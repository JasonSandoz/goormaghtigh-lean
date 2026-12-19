import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Zify
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Finset.Range
import Mathlib.Algebra.Ring.Parity
import h2_y_mod4_eq2_kill
import h2_eisenstein_inert_locks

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
