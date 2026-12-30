-- Thin aggregator proving Goormaghtigh t = 19, Branch B (`GRH=0`) end-to-end
-- from `drafts.t19_spectral_tight_delta_v2` + `drafts.t19_branchB_bitmask_core`
-- + 7 independently kernel-checked shards `drafts.t19_branchB_imp_00..06`
-- (58.49 Gbits across all 294,000 lifted W81 residues, 2001 <= y <= 104,200,000,000,000).
-- Zero `native_decide`, zero `sorry`, strictly standard axioms {propext, Classical.choice, Quot.sound}.
import drafts.t19_branchB_bitmask_core
import drafts.t19_branchB_imp_00
import drafts.t19_branchB_imp_01
import drafts.t19_branchB_imp_02
import drafts.t19_branchB_imp_03
import drafts.t19_branchB_imp_04
import drafts.t19_branchB_imp_05
import drafts.t19_branchB_imp_06
import drafts.t19_spectral_tight_delta_v2

namespace T19BranchBAggGRH0
open T19BranchBBitmaskCore

def allBranchBW4 : List ℕ :=
  T19BranchBShard00.chunks.flatten ++ T19BranchBShard01.chunks.flatten ++ T19BranchBShard02.chunks.flatten ++ T19BranchBShard03.chunks.flatten ++ T19BranchBShard04.chunks.flatten ++ T19BranchBShard05.chunks.flatten ++ T19BranchBShard06.chunks.flatten

/-- Lockstep sorted completeness check over `r = 20, 56, 92, ..., 180164` (`5,005` steps). -/
def checkW4SortedAux (r : ℕ) : ℕ → List ℕ → Bool
  | 0, _ => true
  | fuel + 1, [] => !wheel4AllowedBool r && checkW4SortedAux (r + 36) fuel []
  | fuel + 1, er :: rest =>
    if er == r then
      checkW4SortedAux (r + 36) fuel rest
    else
      !wheel4AllowedBool r && checkW4SortedAux (r + 36) fuel (er :: rest)

theorem checkW4SortedAux_sound :
    ∀ (fuel r : ℕ) (es : List ℕ),
      checkW4SortedAux r fuel es = true →
      ∀ (k : ℕ), k < fuel → wheel4AllowedBool (r + 36 * k) = true →
        r + 36 * k ∈ es := by
  intro fuel
  induction fuel with
  | zero => intro _ _ _ k hk; omega
  | succ fuel ih =>
    intro r es hok k hk hsurv
    cases es with
    | nil =>
      simp only [checkW4SortedAux, Bool.and_eq_true, Bool.not_eq_true'] at hok
      cases k with
      | zero =>
        simp only [mul_zero, add_zero] at hsurv
        rw [hsurv] at hok; cases hok.1
      | succ k' =>
        have hstep : r + 36 + 36 * k' = r + 36 * (k' + 1) := by ring
        have hmem := ih (r + 36) [] hok.2 k' (by omega) (by rwa [hstep])
        cases hmem
    | cons hd tl =>
      simp only [checkW4SortedAux] at hok
      split at hok
      · rename_i heq
        simp only [beq_iff_eq] at heq
        cases k with
        | zero =>
          simp only [mul_zero, add_zero]
          subst heq
          exact List.mem_cons_self
        | succ k' =>
          have hstep : r + 36 + 36 * k' = r + 36 * (k' + 1) := by ring
          have hmem := ih (r + 36) tl hok k' (by omega) (by rwa [hstep])
          rw [← hstep]
          exact List.mem_cons_of_mem _ hmem
      · simp only [Bool.and_eq_true, Bool.not_eq_true'] at hok
        cases k with
        | zero =>
          simp only [mul_zero, add_zero] at hsurv
          rw [hsurv] at hok; cases hok.1
        | succ k' =>
          have hstep : r + 36 + 36 * k' = r + 36 * (k' + 1) := by ring
          have hmem := ih (r + 36) (hd :: tl) hok.2 k' (by omega) (by rwa [hstep])
          rwa [← hstep]

theorem allBranchB_w4_complete :
    checkW4SortedAux 20 5005 allBranchBW4 = true := by
  decide +kernel

theorem mem_allBranchBW4_of_wheel4 {r0 : ℕ}
    (hr_lt : r0 < 180180) (hr_36 : r0 % 36 = 20)
    (hw4 : wheel4AllowedBool r0 = true) :
    r0 ∈ allBranchBW4 := by
  have hk_eq : r0 = 20 + 36 * (r0 / 36) := by omega
  have hk_lt : r0 / 36 < 5005 := by omega
  rw [hk_eq]
  exact checkW4SortedAux_sound 5005 20 allBranchBW4
    allBranchB_w4_complete (r0 / 36) hk_lt (by rwa [← hk_eq])

/-- **Unconditional `GRH=0` closure of `t = 19`, Branch B for `2001 ≤ y ≤ 104,200,000,000,000`.** -/
theorem t19_branchB_no_sol {x y : ℕ}
    (hlo : 2001 ≤ y) (hhi : y ≤ 104200000000000)
    (h12 : y % 12 = 8)
    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) : False := by
  have ⟨h36, _⟩ := branchB_mod36_of_mod12 (by omega) h12 heq
  have hr_36 : y % 180180 % 36 = 20 := by
    rw [Nat.mod_mod_of_dvd y (by norm_num)]; exact h36
  have hw4 : wheel4AllowedBool (y % 180180) = true :=
    wheel4AllowedBool_eq_true_of_mul_eq (by omega) h12 heq
  have hmem := mem_allBranchBW4_of_wheel4 (Nat.mod_lt y (by norm_num)) hr_36 hw4
  unfold allBranchBW4 at hmem
  simp only [List.mem_append] at hmem
  rcases hmem with ((((((h | h) | h) | h) | h) | h) | h)
  · exact T19BranchBShard00.no_sol hlo hhi h12 h heq
  · exact T19BranchBShard01.no_sol hlo hhi h12 h heq
  · exact T19BranchBShard02.no_sol hlo hhi h12 h heq
  · exact T19BranchBShard03.no_sol hlo hhi h12 h heq
  · exact T19BranchBShard04.no_sol hlo hhi h12 h heq
  · exact T19BranchBShard05.no_sol hlo hhi h12 h heq
  · exact T19BranchBShard06.no_sol hlo hhi h12 h heq

/-- **End-to-end `t = 19` Branch B closure (`GRH=0`, pure Mathlib Lean 4):**
from the exact `√(c²-1)` spectral inequality alone, no `t = 19` Branch B solution with `y ≥ 2001` exists. -/
theorem t19_branchB_no_sol_of_ineq {x y : ℕ}
    (hlo : 2001 ≤ y)
    (h12 : y % 12 = 8)
    (hspec : T19SpectralTightDeltaV2.F19ExLB * Real.log y
      ≤ T19SpectralTightDeltaV2.constBRaw_v2_bridge)
    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) : False := by
  have hhi : y ≤ 104200000000000 :=
    T19SpectralTightDeltaV2.y_le_branchB_v2_bridge_of_ineq (by omega) hspec
  exact t19_branchB_no_sol hlo hhi h12 heq

#print axioms allBranchB_w4_complete
#print axioms t19_branchB_no_sol
#print axioms t19_branchB_no_sol_of_ineq

end T19BranchBAggGRH0
