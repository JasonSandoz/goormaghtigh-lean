-- Thin aggregator proving Goormaghtigh t = 19, Branch A (`GRH=0`) end-to-end
-- from `drafts.t19_spectral_tight_delta` + `drafts.t19_branchA_bitmask_core`
-- + 8 independently kernel-checked shards `drafts.t19_branchA_imp_00..07`.
-- Zero `native_decide`, zero `sorry`, strictly standard axioms {propext, Classical.choice, Quot.sound}.
import drafts.t19_branchA_bitmask_core
import drafts.t19_branchA_imp_00
import drafts.t19_branchA_imp_01
import drafts.t19_branchA_imp_02
import drafts.t19_branchA_imp_03
import drafts.t19_branchA_imp_04
import drafts.t19_branchA_imp_05
import drafts.t19_branchA_imp_06
import drafts.t19_branchA_imp_07
import drafts.t19_spectral_tight_delta

namespace T19BranchAAggGRH0
open T19BranchABitmaskCore

def allBranchAEntries : List (ℕ × ℕ) :=
  T19BranchAShard00.entries ++ T19BranchAShard01.entries ++ T19BranchAShard02.entries ++ T19BranchAShard03.entries ++ T19BranchAShard04.entries ++ T19BranchAShard05.entries ++ T19BranchAShard06.entries ++ T19BranchAShard07.entries

/-- Lockstep sorted completeness check over `r = 0, 12, 24, ..., 60048` (`5,005` steps). -/
def checkWheel4SortedAux (r : ℕ) : ℕ → List (ℕ × ℕ) → Bool
  | 0, _ => true
  | fuel + 1, [] => !wheel4AllowedBool r && checkWheel4SortedAux (r + 12) fuel []
  | fuel + 1, (er, ef) :: rest =>
    if er == r then
      (ef == (if Nat.ble r 2000 then 1 else 0)) && checkWheel4SortedAux (r + 12) fuel rest
    else
      !wheel4AllowedBool r && checkWheel4SortedAux (r + 12) fuel ((er, ef) :: rest)

theorem checkWheel4SortedAux_sound :
    ∀ (fuel r : ℕ) (es : List (ℕ × ℕ)),
      checkWheel4SortedAux r fuel es = true →
      ∀ (k : ℕ), k < fuel → wheel4AllowedBool (r + 12 * k) = true →
        (r + 12 * k, if r + 12 * k ≤ 2000 then 1 else 0) ∈ es := by
  intro fuel
  induction fuel with
  | zero => intro _ _ _ k hk; omega
  | succ fuel ih =>
    intro r es hok k hk hsurv
    cases es with
    | nil =>
      simp only [checkWheel4SortedAux, Bool.and_eq_true, Bool.not_eq_true'] at hok
      cases k with
      | zero =>
        simp only [mul_zero, add_zero] at hsurv
        rw [hsurv] at hok; cases hok.1
      | succ k' =>
        have hstep : r + 12 + 12 * k' = r + 12 * (k' + 1) := by ring
        have hmem := ih (r + 12) [] hok.2 k' (by omega) (by rwa [hstep])
        cases hmem
    | cons hd tl =>
      rcases hd with ⟨er, ef⟩
      simp only [checkWheel4SortedAux] at hok
      split at hok
      · rename_i heq
        simp only [beq_iff_eq] at heq
        simp only [Bool.and_eq_true, beq_iff_eq] at hok
        cases k with
        | zero =>
          simp only [mul_zero, add_zero]
          have hfl : ef = (if r ≤ 2000 then 1 else 0) := by
            rw [hok.1]
            by_cases hr : r ≤ 2000
            · simp [Nat.ble_eq.mpr hr, hr]
            · have hb : Nat.ble r 2000 = false := by
                cases h : Nat.ble r 2000
                · rfl
                · exfalso; exact hr (Nat.ble_eq.mp h)
              simp [hb, hr]
          subst heq hfl
          exact List.mem_cons_self
        | succ k' =>
          have hstep : r + 12 + 12 * k' = r + 12 * (k' + 1) := by ring
          have hmem := ih (r + 12) tl hok.2 k' (by omega) (by rwa [hstep])
          rw [← hstep]
          exact List.mem_cons_of_mem _ hmem
      · simp only [Bool.and_eq_true, Bool.not_eq_true'] at hok
        cases k with
        | zero =>
          simp only [mul_zero, add_zero] at hsurv
          rw [hsurv] at hok; cases hok.1
        | succ k' =>
          have hstep : r + 12 + 12 * k' = r + 12 * (k' + 1) := by ring
          have hmem := ih (r + 12) ((er, ef) :: tl) hok.2 k' (by omega) (by rwa [hstep])
          rwa [← hstep]

theorem allBranchA_wheel4_complete :
    checkWheel4SortedAux 0 5005 allBranchAEntries = true := by
  decide +kernel

theorem mem_allBranchAEntries_of_wheel4 {r0 : ℕ}
    (hr_lt : r0 < 60060) (hr_12 : r0 % 12 = 0)
    (hw4 : wheel4AllowedBool r0 = true) :
    (r0, if r0 ≤ 2000 then 1 else 0) ∈ allBranchAEntries := by
  have hk_eq : r0 = 0 + 12 * (r0 / 12) := by omega
  have hk_lt : r0 / 12 < 5005 := by omega
  rw [hk_eq]
  exact checkWheel4SortedAux_sound 5005 0 allBranchAEntries
    allBranchA_wheel4_complete (r0 / 12) hk_lt (by rwa [← hk_eq])

/-- **Unconditional `GRH=0` closure of `t = 19`, Branch A for `2001 ≤ y ≤ 610,000,000,000`.** -/
theorem t19_branchA_no_sol {x y : ℕ}
    (hlo : 2001 ≤ y) (hhi : y ≤ 610000000000)
    (h12 : y % 12 = 0)
    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) : False := by
  obtain ⟨hr_lt, hr_12, hw4, _, _, _, _, _, _⟩ := branchA_wheel4_decomp hlo hhi h12 heq
  have hmem := mem_allBranchAEntries_of_wheel4 hr_lt hr_12 hw4
  unfold allBranchAEntries at hmem
  simp only [List.mem_append] at hmem
  rcases hmem with (((((((h | h) | h) | h) | h) | h) | h) | h)
  · exact T19BranchAShard00.no_sol hlo hhi h12 h heq
  · exact T19BranchAShard01.no_sol hlo hhi h12 h heq
  · exact T19BranchAShard02.no_sol hlo hhi h12 h heq
  · exact T19BranchAShard03.no_sol hlo hhi h12 h heq
  · exact T19BranchAShard04.no_sol hlo hhi h12 h heq
  · exact T19BranchAShard05.no_sol hlo hhi h12 h heq
  · exact T19BranchAShard06.no_sol hlo hhi h12 h heq
  · exact T19BranchAShard07.no_sol hlo hhi h12 h heq

/-- **End-to-end `t = 19` Branch A closure (`GRH=0`, pure Mathlib Lean 4):**
from the tightened spectral inequality alone, no `t = 19` Branch A solution with `y ≥ 2001` exists. -/
theorem t19_branchA_no_sol_of_ineq {x y : ℕ}
    (hlo : 2001 ≤ y)
    (h12 : y % 12 = 0)
    (hspec : (T19SpectralTightDelta.slopeLB - 2 / 3) * (19 : ℝ) * Real.log y
      ≤ (7 / 6 + T19SpectralTightDelta.radLossUB / (2 * (19 : ℝ) - 1)) * Real.log y
        + T19SpectralTightDelta.constARaw)
    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) : False := by
  have hhi : y ≤ 610000000000 :=
    T19SpectralTightDelta.y_le_branchA_of_ineq (by omega) hspec
  exact t19_branchA_no_sol hlo hhi h12 heq

#print axioms allBranchA_wheel4_complete
#print axioms t19_branchA_no_sol
#print axioms t19_branchA_no_sol_of_ineq

end T19BranchAAggGRH0
