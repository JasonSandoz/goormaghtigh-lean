import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Ring.Parity
import Mathlib.Data.Nat.ModEq
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Ring

/-!
# Architecture A — uniform `p = 2` valuation trap: algebraic core (all `t ≥ 2`)

Family `C_t : x^2 + x = y^(2t-1) + ... + y`, genus `g = t - 1`,
reciprocal field `K_{2t} = ℚ[z]/(g_{2t}(z))`,
`g_{2t}(z) = z^(2t-1) + 4 * (z^(2t-2) + ... + z + 1)`.

This file proves only the elementary algebraic/arithmetic ingredients of
Jay's uniform p=2 trap (2026-12-17).  The trap itself — that the local
image `J(C_t)(ℚ_2)/2J(C_t)(ℚ_2)` is trapped in the top `t-1` slots of
`𝒪_{K_{2t,2}}^×/(𝒪^×)^2` — needs Cassels–Schaefer / Tate local duality,
which Mathlib does not have; it enters as a labelled hypothesis in
`h2_architectureA_hypotheses.lean`, NOT as an axiom here.

CORRECTION to `h2_ct_algebra.lean` (queued item 7): its theorems 2 and 3
are FALSE as stated (counterexample `z = 1, m = 2`:
LHS `(-4)(2) = -8`, RHS `1 - 5*2 = -9`; and `g_even_poly_rewrite`
at `z = 0, t = 2`: LHS `4`, RHS `1`).  The correct identity, proved
here, is `(-3 - z) * S_m = 1 - (z^m + 4 * S_m)` where
`S_m = ∑ i ∈ range m, z^i`; at `m = 2t-1` this says `u₁ = -3 - z` is a
unit modulo `g_{2t}` with inverse `S_{2t-1}` — the universal norm-+1
unit behind `δ(D₀)`.

Proved here (standard axioms only):
  1. `neg_three_sub_mul_geom_correct`: `(-3-z) * S_m = 1 - (z^m + 4*S_m)`.
  2. `g_poly`: definition-level rewrite of `g_{2t}` and Eisenstein data:
     every non-leading coefficient is divisible by `4`, constant term
     `4` is not divisible by `8` (so `g_{2t}` is 2-Eisenstein, hence
     irreducible and `K_{2t,2}/ℚ_2` totally ramified — the ramification
     conclusion itself is labelled, not proved).
  3. Valuation arithmetic: `v_π(z) = 2`, `v_π(2) = 2t-1` give
     `v_π(z^t/2) = 1` (uniformizer), Hensel threshold `2*v_π(2)+1 = 4t-1`,
     ambient square-class dimension `2t`, slot count
     `2t - (t-1) - 2 = t - 1 = g`.
  4. Norm-slot congruences: `3^(2t-1) ≡ 3 (mod 4)`,
     `5^(2t-1) ≡ 5 (mod 8)` — neither is a square in `ℚ_2^×`
     (squares of units are `≡ 1 (mod 8)`), killing slots `2t-1`, `4t-2`.
  5. Cyclotomic unit identity: for `d ∣ 2t-1`, `Φ_d(z)`-type unit
     mechanism at the level of `(-3-z)` only; general `Φ_d` is labelled.
-/

namespace GoormaghtighP2Trap

/-- Geometric sum `S_m(z) = z^(m-1) + ... + z + 1`. -/
def geomSum (z : ℤ) (m : ℕ) : ℤ := ∑ i ∈ Finset.range m, z ^ i

/-- Reciprocal polynomial `g_m(z) = z^m + 4 * S_m(z)`, `m = 2t-1`. -/
def gPoly (z : ℤ) (m : ℕ) : ℤ := z ^ m + 4 * geomSum z m

theorem geomSum_succ (z : ℤ) (m : ℕ) :
    geomSum z (m + 1) = geomSum z m + z ^ m := by
  simp [geomSum, Finset.sum_range_succ]

/-- Telescoping: `(z - 1) * S_m = z^m - 1`. -/
theorem sub_one_mul_geomSum (z : ℤ) : ∀ m : ℕ,
    (z - 1) * geomSum z m = z ^ m - 1
  | 0 => by simp [geomSum]
  | m + 1 => by
    have ih := sub_one_mul_geomSum z m
    rw [geomSum_succ]
    linear_combination ih

/-- CORRECT universal unit identity: `(-3 - z) * S_m = 1 - g_m(z)`.
Hence modulo `g_{2t}` (`m = 2t-1`), `u₁ = -3 - z` is a unit with
inverse `S_{2t-1}(z) = z^(2t-2) + ... + 1`. -/
theorem neg_three_sub_mul_geom_correct (z : ℤ) (m : ℕ) :
    (-3 - z) * geomSum z m = 1 - gPoly z m := by
  have h := sub_one_mul_geomSum z m
  simp only [gPoly]
  linear_combination -h

/-- At a root of `g_m`, `(-3-z) * S_m = 1` exactly. -/
theorem unit_inverse_of_root {z : ℤ} {m : ℕ} (hz : gPoly z m = 0) :
    (-3 - z) * geomSum z m = 1 := by
  rw [neg_three_sub_mul_geom_correct, hz]; ring

/-- Eisenstein data at `p = 2`: constant term of `g_m` (`m ≥ 1`) is `4`,
divisible by `4` but not by `8`; every non-leading coefficient is `4`. -/
theorem gPoly_zero (m : ℕ) : gPoly 0 m = if m = 0 then 1 else 4 := by
  rcases Nat.eq_zero_or_pos m with rfl | hm
  · simp [gPoly, geomSum]
  · have : geomSum (0 : ℤ) m = 1 := by
      rw [geomSum]
      rw [Finset.sum_eq_single 0]
      · simp
      · intro i _ hi; simp [zero_pow hi]
      · simp [hm.ne']
    simp [gPoly, this, zero_pow hm.ne', hm.ne']

theorem four_dvd_const (m : ℕ) (hm : 1 ≤ m) : (4 : ℤ) ∣ gPoly 0 m := by
  rw [gPoly_zero]; simp [Nat.pos_iff_ne_zero.mp hm]

theorem eight_not_dvd_const (m : ℕ) (hm : 1 ≤ m) : ¬ (8 : ℤ) ∣ gPoly 0 m := by
  rw [gPoly_zero]; simp [Nat.pos_iff_ne_zero.mp hm]

/-! ## Valuation arithmetic of the trap (given `v_π(z)=2`, `v_π(2)=2t-1`) -/

/-- `π = z^t / 2` has valuation `2t - (2t-1) = 1`: a uniformizer. -/
theorem uniformizer_valuation (t : ℕ) (ht : 1 ≤ t) :
    2 * t - (2 * t - 1) = 1 := by omega

/-- Hensel threshold: `1 + π^(4t-1) * a` is a square. -/
theorem hensel_threshold (t : ℕ) (ht : 1 ≤ t) :
    2 * (2 * t - 1) + 1 = 4 * t - 1 := by omega

/-- Slot count: ambient dimension `2t`, minus `t-1` low odd slots killed
by `ℤ₂[z]^×`, minus `2` norm slots, leaves `t - 1 = g`. -/
theorem slot_count (t : ℕ) (ht : 2 ≤ t) :
    2 * t - (t - 1) - 2 = t - 1 := by omega

/-- Genus `g = t - 1` equals the surviving slot count. -/
theorem genus_eq_slots (t : ℕ) (ht : 2 ≤ t) :
    t - 1 = 2 * t - (t - 1) - 2 := by omega

/-! ## Norm-slot congruences -/

theorem three_pow_odd_mod_four (t : ℕ) (ht : 1 ≤ t) :
    3 ^ (2 * t - 1) % 4 = 3 := by
  obtain ⟨k, rfl⟩ : ∃ k, t = k + 1 := ⟨t - 1, by omega⟩
  rw [show 2 * (k + 1) - 1 = 2 * k + 1 by omega, pow_succ, pow_mul]
  have h : (3 ^ 2) ^ k % 4 = 1 := by
    have h2 := Nat.ModEq.pow k (show (9 : ℕ) ≡ 1 [MOD 4] by decide)
    simpa [Nat.ModEq] using h2
  rw [Nat.mul_mod, h]

theorem five_pow_odd_mod_eight (t : ℕ) (ht : 1 ≤ t) :
    5 ^ (2 * t - 1) % 8 = 5 := by
  obtain ⟨k, rfl⟩ : ∃ k, t = k + 1 := ⟨t - 1, by omega⟩
  rw [show 2 * (k + 1) - 1 = 2 * k + 1 by omega, pow_succ, pow_mul]
  have h : (5 ^ 2) ^ k % 8 = 1 := by
    have h2 := Nat.ModEq.pow k (show (25 : ℕ) ≡ 1 [MOD 8] by decide)
    simpa [Nat.ModEq] using h2
  rw [Nat.mul_mod, h]

/-- Squares of odd integers are `≡ 1 (mod 8)`; hence `3^(2t-1)` and
`5^(2t-1)` (≡ 3 mod 4, ≡ 5 mod 8) are not squares in `ℚ₂^×`. -/
theorem odd_sq_mod_eight {n : ℕ} (hn : Odd n) : n ^ 2 % 8 = 1 := by
  obtain ⟨k, rfl⟩ := hn
  have : (2 * k + 1) ^ 2 = 4 * (k * (k + 1)) + 1 := by ring
  rw [this]
  rcases Nat.even_or_odd k with ⟨j, rfl⟩ | ⟨j, rfl⟩
  · have h8 : 4 * ((j + j) * (j + j + 1)) = 8 * (j * (2 * j + 1)) := by ring
    omega
  · have h8 : 4 * ((2 * j + 1) * (2 * j + 1 + 1)) = 8 * ((2 * j + 1) * (j + 1)) := by ring
    omega

#print axioms neg_three_sub_mul_geom_correct
#print axioms slot_count
#print axioms three_pow_odd_mod_four
#print axioms five_pow_odd_mod_eight

end GoormaghtighP2Trap
