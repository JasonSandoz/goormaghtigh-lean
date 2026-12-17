/-!
# TrackCMain instantiation (DRAFT, UNCHECKED)

Wiring for the three fields of `GoormaghtighH1Complete.TrackCMain`
in `h1_complete_jay.lean`. No Lean check has been run on this file.

Assembly recipe for the unconditional check (single file, in order):
  1. The current `h1_complete_check.lean` assembly (7262 lines:
     bridge, stride file, Hensel layer, q-adic layer, composite
     helpers, generated certificates, bgk1--bgk4, h1_complete),
     with its trailing `#print axioms` lines removed.
  2. `runge2.lean` (1025 lines) with `import Mathlib` and its
     trailing `#print axioms` lines removed. Exports
     `GoormaghtighRunge.case311` and `GoormaghtighRunge.case313`,
     already kernel-checked (`runge2.log`, standard axioms).
     Note the `decide +kernel` finite checks `check_m9/m11/m13`
     ride along; `check_m13` ranges over `x` in `[3, 2048]`.
  3. The Ramanujan--Nagell namespace body from the upstream file
     `proofs-R1.H1.R2.H1.lean` (484 lines, on main): lines 45--458,
     i.e. `namespace OMArnGoormaghtighR1H1R2H1` through its `end`,
     dropping the `import OMAReductions...` line and the trailing
     `OMA.solution` theorem (which needs the desk parent module).
     Exports `OMArnGoormaghtighR1H1R2H1.ramanujan_nagell`.
  4. This file's contents below.

Name-collision audit: `repunit`/`repunit_three` exist in both
`GoormaghtighBGK` and `GoormaghtighRunge` (qualified names differ;
both definitions are literally `∑ i ∈ Finset.range digits, base ^ i`,
so the two repunits are definitionally equal and `hsol` should
typecheck against the Runge form directly -- main uncertainty of
this draft). The Ramanujan--Nagell auxiliaries (`AB`, `A`, `B`,
`descent`, ...) sit inside their own namespace. `runge2.lean` opens
`Finset Polynomial` inside its namespace only.

Estimated assembled size: about 8800 lines. The conditional
assembly alone took about 12 minutes to check locally; the
`decide +kernel` checks and the Ramanujan--Nagell descent add
further time, relevant to the desk checker's roughly 30-minute
limit if this is ever submitted as a single file.
-/

namespace GoormaghtighTrackCWiring

open GoormaghtighBGK
open GoormaghtighH1Complete

/-- A solution at `a ≥ 40` forces `b ≥ 2`, as `case311`/`case313`
    require: `repunit b 3 = b^2 + b + 1 ≤ 3` for `b ≤ 1`, while
    `repunit a M ≥ a^2 ≥ 1600` for `M ≥ 3`. -/
private theorem two_le_b_of_solution {a b M : ℕ} (ha : 40 ≤ a)
    (hM : 3 ≤ M) (hsol : repunit a M = repunit b 3) : 2 ≤ b := by
  by_contra hb
  have hb1 : b ≤ 1 := by omega
  have hge : a ^ 2 ≤ repunit a M := by
    unfold repunit
    exact Finset.single_le_sum (fun i _ => Nat.zero_le _)
      (Finset.mem_range.mpr (by omega : 2 < M))
  have ha2 : 1600 ≤ a ^ 2 := by
    calc (1600 : ℕ) = 40 ^ 2 := by norm_num
      _ ≤ a ^ 2 := Nat.pow_le_pow_left ha 2
  rw [hsol, repunit_three] at hge
  interval_cases b <;> omega

/-- The `TrackCMain` instance. Field sources:
    - `base_two`: `OMArnGoormaghtighR1H1R2H1.ramanujan_nagell`
      (upstream, on main): `x^2 + 7 = 2^n` only for
      `x ∈ {1, 3, 5, 11, 181}`.
    - `exp_11`: `GoormaghtighRunge.case311` (runge2.lean, checked):
      `∀ x y, 2 ≤ x → 2 ≤ y → repunit x 11 = repunit y 3 → False`.
    - `exp_13`: `GoormaghtighRunge.case313` (runge2.lean, checked):
      `∀ x y, 2 ≤ x → 2 ≤ y → repunit x 13 = repunit y 3 → x = 2 ∧ y = 90`. -/
def trackCMain_inst : TrackCMain where
  base_two := by
    intro b m0 hm0 hsol
    have h2rep : repunit 2 (2 * m0 + 1) = 2 ^ (2 * m0 + 1) - 1 := by
      have h := sub_one_mul_repunit_add_one (b := 2) (by norm_num) (2 * m0 + 1)
      omega
    have hP : 1 ≤ 2 ^ (2 * m0 + 1) := Nat.one_le_pow _ _ (by norm_num)
    have heq : b ^ 2 + b + 2 = 2 ^ (2 * m0 + 1) := by
      rw [repunit_three] at hsol
      omega
    have hRN : (2 * b + 1) ^ 2 + 7 = 2 ^ (2 * m0 + 3) := by
      calc (2 * b + 1) ^ 2 + 7 = 4 * (b ^ 2 + b + 2) := by ring
        _ = 4 * 2 ^ (2 * m0 + 1) := by rw [← heq]
        _ = 2 ^ (2 * m0 + 3) := by
            rw [show 2 * m0 + 3 = (2 * m0 + 1) + 2 by omega, pow_add]; ring
    have hP32 : 32 ≤ 2 ^ (2 * m0 + 1) := by
      calc (32 : ℕ) = 2 ^ 5 := by norm_num
        _ ≤ 2 ^ (2 * m0 + 1) :=
            Nat.pow_le_pow_right (by norm_num) (by omega)
    rcases OMArnGoormaghtighR1H1R2H1.ramanujan_nagell (2 * b + 1)
        (2 * m0 + 3) hRN with h | h | h | h | h
    · -- b = 0: b^2 + b + 2 = 2 < 32, contradiction.
      have hb0 : b = 0 := by omega
      subst hb0
      norm_num at heq
      omega
    · -- b = 1: b^2 + b + 2 = 4 < 32, contradiction.
      have hb1 : b = 1 := by omega
      subst hb1
      norm_num at heq
      omega
    · -- b = 2: b^2 + b + 2 = 8 < 32, contradiction.
      have hb2 : b = 2 := by omega
      subst hb2
      norm_num at heq
      omega
    · -- b = 5: 2^(2*m0+1) = 32 = 2^5, so m0 = 2.
      left
      have hb5 : b = 5 := by omega
      subst hb5
      norm_num at heq
      have h32 : (2 : ℕ) ^ (2 * m0 + 1) = 2 ^ 5 := by omega
      have := Nat.pow_right_injective (by norm_num) h32
      exact ⟨rfl, by omega⟩
    · -- b = 90: 2^(2*m0+1) = 8192 = 2^13, so m0 = 6.
      right
      have hb90 : b = 90 := by omega
      subst hb90
      norm_num at heq
      have h8192 : (2 : ℕ) ^ (2 * m0 + 1) = 2 ^ 13 := by omega
      have := Nat.pow_right_injective (by norm_num) h8192
      exact ⟨rfl, by omega⟩
  exp_11 := by
    intro a b ha hsol
    have hb : 2 ≤ b := two_le_b_of_solution ha (by norm_num) hsol
    -- Definitional equality of the two repunit definitions.
    have hsol' : GoormaghtighRunge.repunit a 11
        = GoormaghtighRunge.repunit b 3 := hsol
    exact GoormaghtighRunge.case311 a b (by omega) hb hsol'
  exp_13 := by
    intro a b ha hsol
    have hb : 2 ≤ b := two_le_b_of_solution ha (by norm_num) hsol
    have hsol' : GoormaghtighRunge.repunit a 13
        = GoormaghtighRunge.repunit b 3 := hsol
    have h := GoormaghtighRunge.case313 a b (by omega) hb hsol'
    exact absurd h.1 (by omega)

/-- H1 unconditional (once the assembled file checks): the only
    solutions at odd `M = 2*m0 + 1 ≥ 5` are `(2, 5, 5)` and
    `(2, 90, 13)`. -/
theorem h1_unconditional {a b m0 : ℕ}
    (ha : 2 ≤ a) (hm0 : 2 ≤ m0)
    (hsol : repunit a (2 * m0 + 1) = repunit b 3) :
    (a = 2 ∧ b = 5 ∧ m0 = 2) ∨ (a = 2 ∧ b = 90 ∧ m0 = 6) :=
  h1_complete trackCMain_inst ha hm0 hsol

theorem h1_unconditional_geom {a b M : ℕ}
    (ha : 2 ≤ a) (hM5 : 5 ≤ M) (hModd : Odd M)
    (hsol : (a - 1) * (b ^ 2 + b + 1) + 1 = a ^ M) :
    (a = 2 ∧ b = 5 ∧ M = 5) ∨ (a = 2 ∧ b = 90 ∧ M = 13) :=
  h1_complete_geom trackCMain_inst ha hM5 hModd hsol

#print axioms trackCMain_inst
#print axioms h1_unconditional
#print axioms h1_unconditional_geom

end GoormaghtighTrackCWiring
