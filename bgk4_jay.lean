import Mathlib.Tactic.IntervalCases
import «bgk1-jay»
import bgk2
import bgk3

/-!
# BGK d = 2 Engine — Module E Table (`m0 ∈ [7, 40]`) & Complete Track A Closure

Zero `sorry`, zero `nlinarith`, standard axioms only.

Closes H1 unconditionally for ALL `a ≥ 40` and ALL odd `M = 2*m0 + 1 ≥ 15` (`m0 ≥ 7`).
-/

namespace GoormaghtighBGK4

open GoormaghtighBGK
open GoormaghtighBGK2
open GoormaghtighBGK3

/-- Decidable check of the 34-integer base table `m0 ∈ [7, 40]`. -/
theorem delta_table_7_40 : ∀ m0 : ℕ, 7 ≤ m0 → m0 ≤ 40 → deltaNatCheck m0 = true := by
  intro m0 h7 h40
  interval_cases m0 <;> decide

/-- Complete `|δ| ≤ 1/6` bound for ALL `a ≥ 40` and ALL `m0 ≥ 7`. -/
theorem delta_bound_all {a m0 : ℕ} (ha : 40 ≤ a) (hm0 : 7 ≤ m0) :
    deltaBetaBound a (m1Of m0) (m2Of m0) ≤ 1 / 6 :=
  delta_bound_of_table delta_table_7_40 ha hm0

/-- Complete unconditional Track A closure:
    no H1 solution `repunit a (2*m0 + 1) = repunit b 3` exists for `a ≥ 40`, `m0 ≥ 7`. -/
theorem trackA_closed {a b m0 : ℕ} (ha : 40 ≤ a) (hm0 : 7 ≤ m0)
    (hsol : repunit a (2 * m0 + 1) = repunit b 3) : False :=
  bgk_contradiction_of_bounds (by omega) (by omega) hsol
    (delta_bound_all ha hm0) (Q_bound_all ha hm0)

#print axioms delta_table_7_40
#print axioms delta_bound_all
#print axioms trackA_closed

end GoormaghtighBGK4
