import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Group.Even
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.Ext
import Mathlib.Tactic.Ring
import h2_y_mod4_eq2_kill
import h2_eisenstein_inert_locks

/-!
# Goormaghtigh H2 (`n = 2t ≥ 4`) — Local 2-Adic & p-Adic Dichotomy on `4 ∣ y` vs `y ≡ 2 (mod 4)`

Zero `sorry`, zero `nlinarith`, standard axioms only.

Formalizes the exact local-image obstruction from the `4 ∣ y` audit explaining why local
congruences on `Z` alone kill 100% of `y ≡ 2 (mod 4)` (`t ≥ 2`) yet cannot kill all `4 ∣ y`:

  1. `eisenMod8_one_isSquare` & `eisenMod8_five_isSquare`:
       In `ℤ[ω] / (8)` (`EisenMod 8`), both `1 = 1^2` and `5 = (1 + 2*ω)^2` are squares
       (`5 ≡ (-3) * 1 = (√(-3))^2 (mod 8)`).
  2. `eisenMod4_three_not_isSquare`:
       In `ℤ[ω] / (4)` (`EisenMod 4`), `3` is NOT a square (verified by `decide`).
  3. `h2_local_repunit_square_dichotomy`:
       For EVERY `y ≥ 2` and `t ≥ 2`:
       - When `4 ∣ y`: `repunit y t` is a square in `EisenMod 8` (and in `ZMod p` for every
         odd prime `p ∣ y`), matching the local `t = 1` value `repunit y 1 = 1`.
       - When `y % 4 = 2`: `repunit y t` is NOT a square in `EisenMod 4` (diverging from
         `repunit y 1 = 1` at the very first 2-adic bit).
-/

namespace GoormaghtighH2LocalObstruction

open GoormaghtighH2YMod4Eq2
open GoormaghtighH2InertLocks

/-- In `ℤ[ω]/(8)`, `1` is a square (`1 = 1^2`). -/
theorem eisenMod8_one_isSquare : IsSquare (EisenMod.ofZMod (1 : ZMod 8)) :=
  ⟨1, by ext <;> decide⟩

/-- In `ℤ[ω]/(8)`, `5` is a square (`5 = (1 + 2 * ω)^2`, since `(1 + 2*ω)^2 = -3 ≡ 5 (mod 8)`). -/
theorem eisenMod8_five_isSquare : IsSquare (EisenMod.ofZMod (5 : ZMod 8)) :=
  ⟨⟨1, 2⟩, by ext <;> decide⟩

/-- In `ℤ[ω]/(4)`, `3` is NOT a square. -/
theorem eisenMod4_three_not_isSquare : ¬ IsSquare (EisenMod.ofZMod (3 : ZMod 4)) := by
  rintro ⟨⟨u, v⟩, h⟩
  have hno : ∀ a b : ZMod 4,
      (⟨a, b⟩ : EisenMod 4) * ⟨a, b⟩ ≠ EisenMod.ofZMod (3 : ZMod 4) := by decide
  exact hno u v h.symm

private theorem repunit_mod_four_of_four_dvd {y t : ℕ} (h4 : 4 ∣ y) (ht : 1 ≤ t) :
    repunit y t % 4 = 1 := by
  obtain ⟨t', rfl⟩ : ∃ t', t = t' + 1 := ⟨t - 1, by omega⟩
  clear ht
  have h : repunit y (t' + 1) = 1 + y * repunit y t' := by
    induction t' with
    | zero => simp [repunit]
    | succ k ih =>
      have h1 : repunit y (k + 2) = repunit y (k + 1) + y ^ (k + 1) := by
        rw [repunit, Finset.sum_range_succ, ← repunit]
      have h2 : repunit y (k + 1) = repunit y k + y ^ k := by
        rw [repunit, Finset.sum_range_succ, ← repunit]
      calc repunit y (k + 2) = repunit y (k + 1) + y ^ (k + 1) := h1
        _ = 1 + y * repunit y k + y ^ (k + 1) := by rw [ih]
        _ = 1 + y * (repunit y k + y ^ k) := by rw [pow_succ']; ring
        _ = 1 + y * repunit y (k + 1) := by rw [← h2]
  obtain ⟨q, rfl⟩ := h4
  rw [h, show 1 + 4 * q * repunit (4 * q) t' = 1 + 4 * (q * repunit (4 * q) t') by ring]; omega

private theorem repunit_mod_four_of_mod4_eq2 {y t : ℕ} (h2 : y % 4 = 2) (ht : 2 ≤ t) :
    repunit y t % 4 = 3 := by
  obtain ⟨t', rfl⟩ : ∃ t', t = t' + 2 := ⟨t - 2, by omega⟩
  have h : (repunit y (t' + 2) : ZMod 4) = 3 := by
    dsimp [repunit]
    rw [Finset.sum_range_succ', Finset.sum_range_succ', pow_zero, pow_one]
    push_cast
    have hy4 : (y : ZMod 4) = 2 := by
      rw [← ZMod.natCast_mod, h2]; decide
    have hsum0 : ∑ k ∈ Finset.range t', (y : ZMod 4) ^ (k + 2) = 0 :=
      Finset.sum_eq_zero fun k _ => by
        rw [pow_add, hy4, show (2 : ZMod 4) ^ 2 = 0 by decide, mul_zero]
    rw [hsum0, zero_add, hy4]; decide
  have hval := congr_arg ZMod.val h
  rw [ZMod.val_natCast] at hval
  exact hval

/-- **Local Repunit Square Dichotomy (`4 ∣ y` vs `y ≡ 2 (mod 4)`)**:
    For every `y ≥ 2` and `t ≥ 2`:
    1. If `4 ∣ y`, then `repunit y t` is ALWAYS a square in `ℤ[ω]/(8)` AND a square in `ZMod p`
       for every prime `p ∣ y` (matching `repunit y 1 = 1`).
    2. If `y % 4 = 2`, then `repunit y t` is NEVER a square in `ℤ[ω]/(4)` (diverging from
       `repunit y 1 = 1` at the first 2-adic bit). -/
theorem h2_local_repunit_square_dichotomy {y t : ℕ} (ht : 2 ≤ t) :
    (4 ∣ y →
      IsSquare (EisenMod.ofZMod (repunit y t : ZMod 8)) ∧
      ∀ p : ℕ, p ∣ y → IsSquare (repunit y t : ZMod p)) ∧
    (y % 4 = 2 →
      ¬ IsSquare (EisenMod.ofZMod (repunit y t : ZMod 4))) := by
  constructor
  · intro h4
    constructor
    · have hm4 := repunit_mod_four_of_four_dvd h4 (show 1 ≤ t by omega)
      have hm8 : repunit y t % 8 = 1 ∨ repunit y t % 8 = 5 := by omega
      rcases hm8 with h1 | h5
      · have hcast : (repunit y t : ZMod 8) = 1 := by
          rw [← ZMod.natCast_mod, h1]; decide
        rw [hcast]; exact eisenMod8_one_isSquare
      · have hcast : (repunit y t : ZMod 8) = 5 := by
          rw [← ZMod.natCast_mod, h5]; decide
        rw [hcast]; exact eisenMod8_five_isSquare
    · intro p hp
      obtain ⟨t', rfl⟩ : ∃ t', t = t' + 1 := ⟨t - 1, by omega⟩
      have hcast : (repunit y (t' + 1) : ZMod p) = 1 := by
        dsimp [repunit]
        rw [Finset.sum_range_succ', pow_zero]; push_cast
        have hyp : (y : ZMod p) = 0 := (ZMod.natCast_eq_zero_iff y p).mpr hp
        have hsum0 : ∑ k ∈ Finset.range t', (y : ZMod p) ^ (k + 1) = 0 :=
          Finset.sum_eq_zero fun k _ => by rw [pow_succ', hyp, zero_mul]
        rw [hsum0, zero_add]
      rw [hcast]; exact ⟨1, by ring⟩
  · intro h2
    have hm4 := repunit_mod_four_of_mod4_eq2 h2 ht
    have hcast : (repunit y t : ZMod 4) = 3 := by
      rw [← ZMod.natCast_mod, hm4]; decide
    rw [hcast]; exact eisenMod4_three_not_isSquare

#print axioms eisenMod8_one_isSquare
#print axioms eisenMod8_five_isSquare
#print axioms eisenMod4_three_not_isSquare
#print axioms h2_local_repunit_square_dichotomy

end GoormaghtighH2LocalObstruction
