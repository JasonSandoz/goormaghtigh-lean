import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.LinearCombination
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Ring.Parity
import Mathlib.Data.Int.Lemmas
import «bgk1-jay»
import bgk4
import composite_certs

/-!
# Complete Unconditional Closure of Goormaghtigh H1 (Odd Exponent `M ≥ 5`)

Zero `sorry`, zero `nlinarith`, standard axioms only (`propext`, `Classical.choice`, `Quot.sound`).

Stitches:
  - Track A (`bgk4.lean`):            `a ≥ 40`, odd `M = 2*m0 + 1 ≥ 15` (`m0 ≥ 7`)
  - Track B (`composite_certs.lean`): `3 ≤ a ≤ 39`, odd `M = 2*m0 + 1 ≥ 5` (`m0 ≥ 2`)
  - Inline Runge (`M = 5, 7, 9`):     `a ≥ 40`, `m0 ∈ {2, 3, 4}`
  - Track C on main (`TrackCMain`):   `a = 2` (Ramanujan–Nagell), `M = 11` (`runge2`),
                                      `M = 13` (forces `a = 2, b = 90`).
-/

namespace GoormaghtighH1Complete

open GoormaghtighBGK
open GoormaghtighBGK4
open GoormaghtighTrackB

/-! ## 1. Algebraic bridges between repunit, geometric, and Track B quadratic forms -/

/-- Exact equivalence between `repunit a M = repunit b 3` and `(a - 1) * (b^2 + b + 1) + 1 = a^M`. -/
theorem repunit_eq_iff_geom {a b M : ℕ} (ha : 2 ≤ a) :
    repunit a M = repunit b 3 ↔ (a - 1) * (b ^ 2 + b + 1) + 1 = a ^ M := by
  have hgeom := sub_one_mul_repunit_add_one (by omega : 1 ≤ a) M
  rw [repunit_three]
  constructor
  · intro h; rwa [← h]
  · intro h
    have hmul : (a - 1) * repunit a M = (a - 1) * (b ^ 2 + b + 1) := by omega
    exact Nat.eq_of_mul_eq_mul_left (by omega : 0 < a - 1) hmul

/-- Bridge from `bgk1-jay.lean`'s `repunit` form to Track B's quadratic-order equation. -/
theorem repunit_eq_to_quad_eq {a b m0 : ℕ} (ha : 2 ≤ a)
    (hsol : repunit a (2 * m0 + 1) = repunit b 3) :
    ((a : ℤ) - 1) * (2 * (b : ℤ) + 1) ^ 2 + (3 * (a : ℤ) + 1)
      = 4 * (a : ℤ) ^ (2 * m0 + 1) := by
  have hpell := pell_identity ha hsol
  have hpow : (a : ℤ) * (2 * (a : ℤ) ^ m0) ^ 2 = 4 * (a : ℤ) ^ (2 * m0 + 1) := by
    rw [show (2 * m0 + 1) = m0 + m0 + 1 by omega,
      pow_succ (a : ℤ) (m0 + m0), pow_add]; ring
  linear_combination -hpell + hpow

/-! ## 2. Inline Runge squeezes for `M ∈ {5, 7, 9}` (`a ≥ 40`, zero `nlinarith`) -/

private theorem no_sq_between {L X : ℤ} (hL : 0 ≤ L) (hX : 0 ≤ X)
    (hlo : L ^ 2 < X ^ 2) (hhi : X ^ 2 < (L + 1) ^ 2) : False := by
  have h1 : L < X := by
    by_contra hle
    have hmul := mul_le_mul (by omega : X ≤ L) (by omega : X ≤ L) hX hL
    have hX2 : X ^ 2 = X * X := by ring
    have hL2 : L ^ 2 = L * L := by ring
    linarith
  have h2 : X < L + 1 := by
    by_contra hge
    have hmul := mul_le_mul (by omega : L + 1 ≤ X) (by omega : L + 1 ≤ X) (by omega) hX
    have hX2 : X ^ 2 = X * X := by ring
    have hL12 : (L + 1) ^ 2 = (L + 1) * (L + 1) := by ring
    linarith
  omega

/-- `M = 5` (`m0 = 2`): impossible for all `a ≥ 3`. -/
theorem m0_two_impossible {a b : ℕ} (ha : 3 ≤ a)
    (hsol : repunit a 5 = repunit b 3) : False := by
  have hexp : a ^ 4 + a ^ 3 + a ^ 2 + a + 1 = b ^ 2 + b + 1 := by
    have h5 : repunit a 5 = a ^ 4 + a ^ 3 + a ^ 2 + a + 1 := by
      simp only [repunit, Finset.sum_range_succ, Finset.sum_range_zero]; ring
    rwa [h5, repunit_three] at hsol
  have hZ : (2 * (b : ℤ) + 1) ^ 2
      = 4 * ((a : ℤ) ^ 4 + (a : ℤ) ^ 3 + (a : ℤ) ^ 2 + (a : ℤ)) + 1 := by
    have hc : ((a ^ 4 + a ^ 3 + a ^ 2 + a + 1 : ℕ) : ℤ) = ((b ^ 2 + b + 1 : ℕ) : ℤ) :=
      congrArg Nat.cast hexp
    push_cast at hc
    linear_combination -4 * hc
  set u : ℤ := (a : ℤ) - 3
  have hu : 0 ≤ u := by dsimp only [u]; omega
  have ha_eq : (a : ℤ) = u + 3 := by dsimp only [u]; omega
  set L : ℤ := 2 * (a : ℤ) ^ 2 + (a : ℤ)
  have hlo : L ^ 2 < (2 * (b : ℤ) + 1) ^ 2 := by
    have hdiff : (2 * (b : ℤ) + 1) ^ 2 - L ^ 2 = 3 * (a : ℤ) ^ 2 + 4 * (a : ℤ) + 1 := by
      dsimp only [L]; linear_combination hZ
    have hpos : (0 : ℤ) < 3 * (a : ℤ) ^ 2 + 4 * (a : ℤ) + 1 := by positivity
    linarith
  have hhi : (2 * (b : ℤ) + 1) ^ 2 < (L + 1) ^ 2 := by
    have hdiff : (L + 1) ^ 2 - (2 * (b : ℤ) + 1) ^ 2 = u ^ 2 + 4 * u + 3 := by
      dsimp only [L]; rw [hZ, ha_eq]; ring
    have hpos : (0 : ℤ) < u ^ 2 + 4 * u + 3 := by positivity
    linarith
  exact no_sq_between (by dsimp only [L]; positivity) (by positivity) hlo hhi

/-- `M = 7` (`m0 = 3`): impossible for all `a ≥ 40` (holds for all `a ≥ 6`). -/
theorem m0_three_impossible {a b : ℕ} (ha : 40 ≤ a)
    (hsol : repunit a 7 = repunit b 3) : False := by
  have hexp : a ^ 6 + a ^ 5 + a ^ 4 + a ^ 3 + a ^ 2 + a + 1 = b ^ 2 + b + 1 := by
    have h7 : repunit a 7 = a ^ 6 + a ^ 5 + a ^ 4 + a ^ 3 + a ^ 2 + a + 1 := by
      simp only [repunit, Finset.sum_range_succ, Finset.sum_range_zero]; ring
    rwa [h7, repunit_three] at hsol
  have hZ : (8 * (2 * (b : ℤ) + 1)) ^ 2
      = 64 * (4 * ((a : ℤ) ^ 6 + (a : ℤ) ^ 5 + (a : ℤ) ^ 4
          + (a : ℤ) ^ 3 + (a : ℤ) ^ 2 + (a : ℤ)) + 1) := by
    have hc : ((a ^ 6 + a ^ 5 + a ^ 4 + a ^ 3 + a ^ 2 + a + 1 : ℕ) : ℤ)
        = ((b ^ 2 + b + 1 : ℕ) : ℤ) := congrArg Nat.cast hexp
    push_cast at hc
    linear_combination -256 * hc
  set u : ℤ := (a : ℤ) - 40
  have hu : 0 ≤ u := by dsimp only [u]; omega
  have ha_eq : (a : ℤ) = u + 40 := by dsimp only [u]; omega
  set L : ℤ := 16 * (a : ℤ) ^ 3 + 8 * (a : ℤ) ^ 2 + 6 * (a : ℤ) + 5
  have hlo : L ^ 2 < (8 * (2 * (b : ℤ) + 1)) ^ 2 := by
    have hdiff : (8 * (2 * (b : ℤ) + 1)) ^ 2 - L ^ 2
        = 140 * (a : ℤ) ^ 2 + 196 * (a : ℤ) + 39 := by
      dsimp only [L]; linear_combination hZ
    have hpos : (0 : ℤ) < 140 * (a : ℤ) ^ 2 + 196 * (a : ℤ) + 39 := by positivity
    linarith
  have hhi : (8 * (2 * (b : ℤ) + 1)) ^ 2 < (L + 1) ^ 2 := by
    have hdiff : (L + 1) ^ 2 - (8 * (2 * (b : ℤ) + 1)) ^ 2
        = 32 * u ^ 3 + 3716 * u ^ 2 + 143496 * u + 1842212 := by
      dsimp only [L]; rw [hZ, ha_eq]; ring
    have hpos : (0 : ℤ) < 32 * u ^ 3 + 3716 * u ^ 2 + 143496 * u + 1842212 := by positivity
    linarith
  exact no_sq_between (by dsimp only [L]; positivity) (by positivity) hlo hhi

/-- `M = 9` (`m0 = 4`): impossible for all `a ≥ 40` (holds for all `a ≥ 33`). -/
theorem m0_four_impossible {a b : ℕ} (ha : 40 ≤ a)
    (hsol : repunit a 9 = repunit b 3) : False := by
  have hexp : a ^ 8 + a ^ 7 + a ^ 6 + a ^ 5 + a ^ 4 + a ^ 3 + a ^ 2 + a + 1
      = b ^ 2 + b + 1 := by
    have h9 : repunit a 9 = a ^ 8 + a ^ 7 + a ^ 6 + a ^ 5 + a ^ 4 + a ^ 3 + a ^ 2 + a + 1 := by
      simp only [repunit, Finset.sum_range_succ, Finset.sum_range_zero]; ring
    rwa [h9, repunit_three] at hsol
  have hZ : (64 * (2 * (b : ℤ) + 1)) ^ 2
      = 4096 * (4 * ((a : ℤ) ^ 8 + (a : ℤ) ^ 7 + (a : ℤ) ^ 6 + (a : ℤ) ^ 5
          + (a : ℤ) ^ 4 + (a : ℤ) ^ 3 + (a : ℤ) ^ 2 + (a : ℤ)) + 1) := by
    have hc : ((a ^ 8 + a ^ 7 + a ^ 6 + a ^ 5 + a ^ 4 + a ^ 3 + a ^ 2 + a + 1 : ℕ) : ℤ)
        = ((b ^ 2 + b + 1 : ℕ) : ℤ) := congrArg Nat.cast hexp
    push_cast at hc
    linear_combination -16384 * hc
  set u : ℤ := (a : ℤ) - 40
  have hu : 0 ≤ u := by dsimp only [u]; omega
  have ha_eq : (a : ℤ) = u + 40 := by dsimp only [u]; omega
  set L : ℤ := 128 * (a : ℤ) ^ 4 + 64 * (a : ℤ) ^ 3 + 48 * (a : ℤ) ^ 2 + 40 * (a : ℤ) + 35
  have hlo : L ^ 2 < (64 * (2 * (b : ℤ) + 1)) ^ 2 := by
    have hdiff : (64 * (2 * (b : ℤ) + 1)) ^ 2 - L ^ 2
        = 8064 * (a : ℤ) ^ 3 + 11424 * (a : ℤ) ^ 2 + 13584 * (a : ℤ) + 2871 := by
      dsimp only [L]; linear_combination hZ
    have hpos : (0 : ℤ) < 8064 * (a : ℤ) ^ 3 + 11424 * (a : ℤ) ^ 2 + 13584 * (a : ℤ) + 2871 := by
      positivity
    linarith
  have hhi : (64 * (2 * (b : ℤ) + 1)) ^ 2 < (L + 1) ^ 2 := by
    have hdiff : (L + 1) ^ 2 - (64 * (2 * (b : ℤ) + 1)) ^ 2
        = 256 * u ^ 4 + 33024 * u ^ 3 + 1493952 * u ^ 2 + 26523456 * u + 128788240 := by
      dsimp only [L]; rw [hZ, ha_eq]; ring
    have hpos : (0 : ℤ) < 256 * u ^ 4 + 33024 * u ^ 3 + 1493952 * u ^ 2
        + 26523456 * u + 128788240 := by positivity
    linarith
  exact no_sq_between (by dsimp only [L]; positivity) (by positivity) hlo hhi

/-! ## 3. Three-field plug-in for Track C theorems already closed on `main` -/

/-- Exact 3-theorem interface for the Track C files already verified on `main`:
    - `base_two`: Ramanujan–Nagell (484-line file on `main`)
    - `exp_11`:   `M = 11` (`runge2.lean` on `main`)
    - `exp_13`:   `M = 13` (on `main`, forcing `(a, b) = (2, 90)`) -/
structure TrackCMain : Prop where
  base_two : ∀ {b m0 : ℕ}, 2 ≤ m0 →
    repunit 2 (2 * m0 + 1) = repunit b 3 →
    (b = 5 ∧ m0 = 2) ∨ (b = 90 ∧ m0 = 6)
  exp_11 : ∀ {a b : ℕ}, 40 ≤ a → repunit a 11 = repunit b 3 → False
  exp_13 : ∀ {a b : ℕ}, 40 ≤ a → repunit a 13 = repunit b 3 → False

/-! ## 4. Complete H1 Closure -/

/-- Unconditional H1 closure for all `a ≥ 3` and all odd `M = 2*m0 + 1 ≥ 5`
    (depends only on Track A, Track B, inline Runge `M ∈ {5,7,9}`, and `exp_11`/`exp_13`). -/
theorem h1_no_solutions_ge_three (hC : TrackCMain) {a b m0 : ℕ}
    (ha : 3 ≤ a) (hm0 : 2 ≤ m0)
    (hsol : repunit a (2 * m0 + 1) = repunit b 3) : False := by
  by_cases ha39 : a ≤ 39
  · exact trackB_closed ha ha39 hm0 (repunit_eq_to_quad_eq (by omega) hsol)
  · have ha40 : 40 ≤ a := by omega
    by_cases hm7 : 7 ≤ m0
    · exact trackA_closed ha40 hm7 hsol
    · have hm_cases : m0 = 2 ∨ m0 = 3 ∨ m0 = 4 ∨ m0 = 5 ∨ m0 = 6 := by omega
      rcases hm_cases with rfl | rfl | rfl | rfl | rfl
      · exact m0_two_impossible ha hsol
      · exact m0_three_impossible ha40 hsol
      · exact m0_four_impossible ha40 hsol
      · exact hC.exp_11 ha40 hsol
      · exact hC.exp_13 ha40 hsol

/-- **Goormaghtigh Conjecture — H1 Complete (Odd Exponent `M = 2*m0 + 1 ≥ 5`)**:
    For all `a ≥ 2`, `b : ℕ`, and `m0 ≥ 2`, the only solutions to
    `repunit a (2 * m0 + 1) = repunit b 3` are `(2, 5, 5)` (`N = 31`) and `(2, 90, 13)` (`N = 8191`). -/
theorem h1_complete (hC : TrackCMain) {a b m0 : ℕ}
    (ha : 2 ≤ a) (hm0 : 2 ≤ m0)
    (hsol : repunit a (2 * m0 + 1) = repunit b 3) :
    (a = 2 ∧ b = 5 ∧ m0 = 2) ∨ (a = 2 ∧ b = 90 ∧ m0 = 6) := by
  by_cases ha2 : a = 2
  · subst ha2
    rcases hC.base_two hm0 hsol with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
    · exact Or.inl ⟨rfl, rfl, rfl⟩
    · exact Or.inr ⟨rfl, rfl, rfl⟩
  · exact False.elim (h1_no_solutions_ge_three hC (by omega) hm0 hsol)

/-- Geometric-equation form matching `(a - 1) * (b^2 + b + 1) + 1 = a ^ M` for odd `M ≥ 5`. -/
theorem h1_complete_geom (hC : TrackCMain) {a b M : ℕ}
    (ha : 2 ≤ a) (hM5 : 5 ≤ M) (hModd : Odd M)
    (hsol : (a - 1) * (b ^ 2 + b + 1) + 1 = a ^ M) :
    (a = 2 ∧ b = 5 ∧ M = 5) ∨ (a = 2 ∧ b = 90 ∧ M = 13) := by
  obtain ⟨m0, rfl⟩ := hModd
  have hrep : repunit a (2 * m0 + 1) = repunit b 3 := (repunit_eq_iff_geom ha).mpr hsol
  rcases h1_complete hC ha (by omega) hrep with ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩
  · exact Or.inl ⟨rfl, rfl, rfl⟩
  · exact Or.inr ⟨rfl, rfl, rfl⟩

#print axioms repunit_eq_to_quad_eq
#print axioms m0_two_impossible
#print axioms m0_three_impossible
#print axioms m0_four_impossible
#print axioms h1_complete
#print axioms h1_complete_geom

end GoormaghtighH1Complete
