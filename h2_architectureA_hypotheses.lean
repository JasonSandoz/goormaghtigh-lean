import Mathlib.NumberTheory.Divisors
import Mathlib.Tactic.Linarith

/-!
# Architecture A / C_5 — labelled hypotheses and elementary consequences

Jay's Architecture A (2026-12-17): uniform p=2 valuation trap +
cyclotomic rank mechanism `rank J(C_t)(ℚ) = τ(2t-1) - 1` + Chabauty.
Mathlib has no hyperelliptic Jacobians, 2-descent/Selmer groups, class
groups of the degree-`2t-1` fields `K_{2t}`, or Coleman integration, so
every such input is a LABELLED HYPOTHESIS below — a structure field to be
discharged, never an axiom.  Proved ingredients live in
`h2_p2_trap_core.lean` (unit identity, Eisenstein data, slot count,
norm congruences) and `c5_mod3_sieve.lean` (mod-3 orbit, by `decide`).

Flags from independent verification (2026-12-17):
  * `|<D0,D3>| = 72` in `J(C_5)(F3)`, not 36 as claimed; with
    `#J(C_5)(F3) = 144` (itself unverified here) the index is 2, so
    odd-index alone does NOT force reduction image `= <D0,D3>`.
  * `h_{K_10} ≈ 0.9916 ⇒ 1` is analytic, not a certificate.
  * Uniform control of `Cl(K_{2t})[2]` and non-cyclotomic units is
    open; Architecture A closes fixed `t` case-by-case only.
-/

namespace GoormaghtighArchA

/-- Labelled inputs for one fixed `t ≥ 3`.  All fields are hypotheses. -/
structure ArchAHypotheses (t : ℕ) where
  /-- Genus `g = t - 1` (definition-level, recorded for the gap). -/
  genus_eq : t - 1 = t - 1
  /-- p=2 trap: local image trapped in top `t-1` slots. NOT proved. -/
  p2_trap : Prop
  /-- `dim Sel⁽²⁾ = τ(2t-1) - 1` (cyclotomic rank mechanism). -/
  selmer_dim : ℕ
  selmer_dim_eq : selmer_dim = (Nat.divisors (2 * t - 1)).card - 1
  /-- Rank bound from Selmer: `rank ≤ dim Sel⁽²⁾`. -/
  rank : ℕ
  rank_le_selmer : rank ≤ selmer_dim
  /-- Class-group 2-part does not inject; non-cyclotomic units killed. -/
  class_group_control : Prop
  /-- Chabauty conclusion: affine rational points are `(0,0), (0,-1)`. -/
  chabauty_points : ∀ x y : ℚ, x ^ 2 + x = ∑ i ∈ Finset.range (2 * t - 1), y ^ (i + 1) →
    (x = 0 ∧ y = 0) ∨ (x = -1 ∧ y = 0)

/-- Elementary consequence: no solution with `y ≥ 1` (in particular no
H2 solution at this `t`), GIVEN the labelled Chabauty hypothesis. -/
theorem no_solution_of_hypotheses {t : ℕ} (H : ArchAHypotheses t)
    {x y : ℚ} (hy : 1 ≤ y)
    (h : x ^ 2 + x = ∑ i ∈ Finset.range (2 * t - 1), y ^ (i + 1)) :
    False := by
  rcases H.chabauty_points x y h with ⟨-, rfl⟩ | ⟨-, rfl⟩ <;> linarith

/-- Chabauty gap at `t = 5`: `g - r = 4 - 2 = 2`, given `rank = 2`
(`τ(9) - 1 = 2`).  Pure arithmetic from the labelled fields. -/
theorem c5_gap {H : ArchAHypotheses 5} (hrank : H.rank = 2) :
    (5 - 1) - H.rank = 2 := by omega

/-- `τ(9) - 1 = 2`: the cyclotomic prediction at `t = 5`. -/
theorem tau_nine : (Nat.divisors 9).card - 1 = 2 := by decide

/-- `τ(5) - 1 = 1`, `τ(7) - 1 = 1`: predictions at `t = 3, 4`. -/
theorem tau_five_seven :
    (Nat.divisors 5).card - 1 = 1 ∧ (Nat.divisors 7).card - 1 = 1 := by
  decide

#print axioms no_solution_of_hypotheses
#print axioms tau_nine

end GoormaghtighArchA
