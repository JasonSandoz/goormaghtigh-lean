-- Thin aggregator proving Goormaghtigh t = 19, Branch B (`GRH=0`) end-to-end
-- from `drafts.t19_spectral_tight_delta_v2` + `drafts.t19_branchB_bitmask_core`
-- + 49 independently kernel-checked shards `drafts.t19_branchB_imp_00..48`
-- (15 W4 = 6,000 W81 = 1.19 Gbits per shard, ~5.2 GB peak RSS, well under GHA 15 GiB;
--  58.49 Gbits total across all 294,000 lifted W81 residues, 2001 <= y <= 104,200,000,000,000).
-- Zero `native_decide`, zero `sorry`, strictly standard axioms {propext, Classical.choice, Quot.sound}.
import drafts.t19_branchB_bitmask_core
import drafts.t19_branchB_imp_00
import drafts.t19_branchB_imp_01
import drafts.t19_branchB_imp_02
import drafts.t19_branchB_imp_03
import drafts.t19_branchB_imp_04
import drafts.t19_branchB_imp_05
import drafts.t19_branchB_imp_06
import drafts.t19_branchB_imp_07
import drafts.t19_branchB_imp_08
import drafts.t19_branchB_imp_09
import drafts.t19_branchB_imp_10
import drafts.t19_branchB_imp_11
import drafts.t19_branchB_imp_12
import drafts.t19_branchB_imp_13
import drafts.t19_branchB_imp_14
import drafts.t19_branchB_imp_15
import drafts.t19_branchB_imp_16
import drafts.t19_branchB_imp_17
import drafts.t19_branchB_imp_18
import drafts.t19_branchB_imp_19
import drafts.t19_branchB_imp_20
import drafts.t19_branchB_imp_21
import drafts.t19_branchB_imp_22
import drafts.t19_branchB_imp_23
import drafts.t19_branchB_imp_24
import drafts.t19_branchB_imp_25
import drafts.t19_branchB_imp_26
import drafts.t19_branchB_imp_27
import drafts.t19_branchB_imp_28
import drafts.t19_branchB_imp_29
import drafts.t19_branchB_imp_30
import drafts.t19_branchB_imp_31
import drafts.t19_branchB_imp_32
import drafts.t19_branchB_imp_33
import drafts.t19_branchB_imp_34
import drafts.t19_branchB_imp_35
import drafts.t19_branchB_imp_36
import drafts.t19_branchB_imp_37
import drafts.t19_branchB_imp_38
import drafts.t19_branchB_imp_39
import drafts.t19_branchB_imp_40
import drafts.t19_branchB_imp_41
import drafts.t19_branchB_imp_42
import drafts.t19_branchB_imp_43
import drafts.t19_branchB_imp_44
import drafts.t19_branchB_imp_45
import drafts.t19_branchB_imp_46
import drafts.t19_branchB_imp_47
import drafts.t19_branchB_imp_48
import drafts.t19_spectral_tight_delta_v2

namespace T19BranchBAggGRH0
open T19BranchBBitmaskCore

def allBranchBW4 : List ℕ :=
  T19BranchBShard00.chunks.flatten ++
  T19BranchBShard01.chunks.flatten ++
  T19BranchBShard02.chunks.flatten ++
  T19BranchBShard03.chunks.flatten ++
  T19BranchBShard04.chunks.flatten ++
  T19BranchBShard05.chunks.flatten ++
  T19BranchBShard06.chunks.flatten ++
  T19BranchBShard07.chunks.flatten ++
  T19BranchBShard08.chunks.flatten ++
  T19BranchBShard09.chunks.flatten ++
  T19BranchBShard10.chunks.flatten ++
  T19BranchBShard11.chunks.flatten ++
  T19BranchBShard12.chunks.flatten ++
  T19BranchBShard13.chunks.flatten ++
  T19BranchBShard14.chunks.flatten ++
  T19BranchBShard15.chunks.flatten ++
  T19BranchBShard16.chunks.flatten ++
  T19BranchBShard17.chunks.flatten ++
  T19BranchBShard18.chunks.flatten ++
  T19BranchBShard19.chunks.flatten ++
  T19BranchBShard20.chunks.flatten ++
  T19BranchBShard21.chunks.flatten ++
  T19BranchBShard22.chunks.flatten ++
  T19BranchBShard23.chunks.flatten ++
  T19BranchBShard24.chunks.flatten ++
  T19BranchBShard25.chunks.flatten ++
  T19BranchBShard26.chunks.flatten ++
  T19BranchBShard27.chunks.flatten ++
  T19BranchBShard28.chunks.flatten ++
  T19BranchBShard29.chunks.flatten ++
  T19BranchBShard30.chunks.flatten ++
  T19BranchBShard31.chunks.flatten ++
  T19BranchBShard32.chunks.flatten ++
  T19BranchBShard33.chunks.flatten ++
  T19BranchBShard34.chunks.flatten ++
  T19BranchBShard35.chunks.flatten ++
  T19BranchBShard36.chunks.flatten ++
  T19BranchBShard37.chunks.flatten ++
  T19BranchBShard38.chunks.flatten ++
  T19BranchBShard39.chunks.flatten ++
  T19BranchBShard40.chunks.flatten ++
  T19BranchBShard41.chunks.flatten ++
  T19BranchBShard42.chunks.flatten ++
  T19BranchBShard43.chunks.flatten ++
  T19BranchBShard44.chunks.flatten ++
  T19BranchBShard45.chunks.flatten ++
  T19BranchBShard46.chunks.flatten ++
  T19BranchBShard47.chunks.flatten ++
  T19BranchBShard48.chunks.flatten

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
  have ⟨hm36, _⟩ := branchB_mod36_of_mod12 (by omega) h12 heq
  have hr_36 : y % 180180 % 36 = 20 := by
    rw [Nat.mod_mod_of_dvd y (by norm_num)]; exact hm36
  have hw4 : wheel4AllowedBool (y % 180180) = true :=
    wheel4AllowedBool_eq_true_of_mul_eq (by omega) h12 heq
  have hmem := mem_allBranchBW4_of_wheel4 (Nat.mod_lt y (by norm_num)) hr_36 hw4
  by_cases hm00 : y % 180180 ∈ T19BranchBShard00.chunks.flatten
  · exact T19BranchBShard00.no_sol hlo hhi h12 hm00 heq
  by_cases hm01 : y % 180180 ∈ T19BranchBShard01.chunks.flatten
  · exact T19BranchBShard01.no_sol hlo hhi h12 hm01 heq
  by_cases hm02 : y % 180180 ∈ T19BranchBShard02.chunks.flatten
  · exact T19BranchBShard02.no_sol hlo hhi h12 hm02 heq
  by_cases hm03 : y % 180180 ∈ T19BranchBShard03.chunks.flatten
  · exact T19BranchBShard03.no_sol hlo hhi h12 hm03 heq
  by_cases hm04 : y % 180180 ∈ T19BranchBShard04.chunks.flatten
  · exact T19BranchBShard04.no_sol hlo hhi h12 hm04 heq
  by_cases hm05 : y % 180180 ∈ T19BranchBShard05.chunks.flatten
  · exact T19BranchBShard05.no_sol hlo hhi h12 hm05 heq
  by_cases hm06 : y % 180180 ∈ T19BranchBShard06.chunks.flatten
  · exact T19BranchBShard06.no_sol hlo hhi h12 hm06 heq
  by_cases hm07 : y % 180180 ∈ T19BranchBShard07.chunks.flatten
  · exact T19BranchBShard07.no_sol hlo hhi h12 hm07 heq
  by_cases hm08 : y % 180180 ∈ T19BranchBShard08.chunks.flatten
  · exact T19BranchBShard08.no_sol hlo hhi h12 hm08 heq
  by_cases hm09 : y % 180180 ∈ T19BranchBShard09.chunks.flatten
  · exact T19BranchBShard09.no_sol hlo hhi h12 hm09 heq
  by_cases hm10 : y % 180180 ∈ T19BranchBShard10.chunks.flatten
  · exact T19BranchBShard10.no_sol hlo hhi h12 hm10 heq
  by_cases hm11 : y % 180180 ∈ T19BranchBShard11.chunks.flatten
  · exact T19BranchBShard11.no_sol hlo hhi h12 hm11 heq
  by_cases hm12 : y % 180180 ∈ T19BranchBShard12.chunks.flatten
  · exact T19BranchBShard12.no_sol hlo hhi h12 hm12 heq
  by_cases hm13 : y % 180180 ∈ T19BranchBShard13.chunks.flatten
  · exact T19BranchBShard13.no_sol hlo hhi h12 hm13 heq
  by_cases hm14 : y % 180180 ∈ T19BranchBShard14.chunks.flatten
  · exact T19BranchBShard14.no_sol hlo hhi h12 hm14 heq
  by_cases hm15 : y % 180180 ∈ T19BranchBShard15.chunks.flatten
  · exact T19BranchBShard15.no_sol hlo hhi h12 hm15 heq
  by_cases hm16 : y % 180180 ∈ T19BranchBShard16.chunks.flatten
  · exact T19BranchBShard16.no_sol hlo hhi h12 hm16 heq
  by_cases hm17 : y % 180180 ∈ T19BranchBShard17.chunks.flatten
  · exact T19BranchBShard17.no_sol hlo hhi h12 hm17 heq
  by_cases hm18 : y % 180180 ∈ T19BranchBShard18.chunks.flatten
  · exact T19BranchBShard18.no_sol hlo hhi h12 hm18 heq
  by_cases hm19 : y % 180180 ∈ T19BranchBShard19.chunks.flatten
  · exact T19BranchBShard19.no_sol hlo hhi h12 hm19 heq
  by_cases hm20 : y % 180180 ∈ T19BranchBShard20.chunks.flatten
  · exact T19BranchBShard20.no_sol hlo hhi h12 hm20 heq
  by_cases hm21 : y % 180180 ∈ T19BranchBShard21.chunks.flatten
  · exact T19BranchBShard21.no_sol hlo hhi h12 hm21 heq
  by_cases hm22 : y % 180180 ∈ T19BranchBShard22.chunks.flatten
  · exact T19BranchBShard22.no_sol hlo hhi h12 hm22 heq
  by_cases hm23 : y % 180180 ∈ T19BranchBShard23.chunks.flatten
  · exact T19BranchBShard23.no_sol hlo hhi h12 hm23 heq
  by_cases hm24 : y % 180180 ∈ T19BranchBShard24.chunks.flatten
  · exact T19BranchBShard24.no_sol hlo hhi h12 hm24 heq
  by_cases hm25 : y % 180180 ∈ T19BranchBShard25.chunks.flatten
  · exact T19BranchBShard25.no_sol hlo hhi h12 hm25 heq
  by_cases hm26 : y % 180180 ∈ T19BranchBShard26.chunks.flatten
  · exact T19BranchBShard26.no_sol hlo hhi h12 hm26 heq
  by_cases hm27 : y % 180180 ∈ T19BranchBShard27.chunks.flatten
  · exact T19BranchBShard27.no_sol hlo hhi h12 hm27 heq
  by_cases hm28 : y % 180180 ∈ T19BranchBShard28.chunks.flatten
  · exact T19BranchBShard28.no_sol hlo hhi h12 hm28 heq
  by_cases hm29 : y % 180180 ∈ T19BranchBShard29.chunks.flatten
  · exact T19BranchBShard29.no_sol hlo hhi h12 hm29 heq
  by_cases hm30 : y % 180180 ∈ T19BranchBShard30.chunks.flatten
  · exact T19BranchBShard30.no_sol hlo hhi h12 hm30 heq
  by_cases hm31 : y % 180180 ∈ T19BranchBShard31.chunks.flatten
  · exact T19BranchBShard31.no_sol hlo hhi h12 hm31 heq
  by_cases hm32 : y % 180180 ∈ T19BranchBShard32.chunks.flatten
  · exact T19BranchBShard32.no_sol hlo hhi h12 hm32 heq
  by_cases hm33 : y % 180180 ∈ T19BranchBShard33.chunks.flatten
  · exact T19BranchBShard33.no_sol hlo hhi h12 hm33 heq
  by_cases hm34 : y % 180180 ∈ T19BranchBShard34.chunks.flatten
  · exact T19BranchBShard34.no_sol hlo hhi h12 hm34 heq
  by_cases hm35 : y % 180180 ∈ T19BranchBShard35.chunks.flatten
  · exact T19BranchBShard35.no_sol hlo hhi h12 hm35 heq
  by_cases hm36 : y % 180180 ∈ T19BranchBShard36.chunks.flatten
  · exact T19BranchBShard36.no_sol hlo hhi h12 hm36 heq
  by_cases hm37 : y % 180180 ∈ T19BranchBShard37.chunks.flatten
  · exact T19BranchBShard37.no_sol hlo hhi h12 hm37 heq
  by_cases hm38 : y % 180180 ∈ T19BranchBShard38.chunks.flatten
  · exact T19BranchBShard38.no_sol hlo hhi h12 hm38 heq
  by_cases hm39 : y % 180180 ∈ T19BranchBShard39.chunks.flatten
  · exact T19BranchBShard39.no_sol hlo hhi h12 hm39 heq
  by_cases hm40 : y % 180180 ∈ T19BranchBShard40.chunks.flatten
  · exact T19BranchBShard40.no_sol hlo hhi h12 hm40 heq
  by_cases hm41 : y % 180180 ∈ T19BranchBShard41.chunks.flatten
  · exact T19BranchBShard41.no_sol hlo hhi h12 hm41 heq
  by_cases hm42 : y % 180180 ∈ T19BranchBShard42.chunks.flatten
  · exact T19BranchBShard42.no_sol hlo hhi h12 hm42 heq
  by_cases hm43 : y % 180180 ∈ T19BranchBShard43.chunks.flatten
  · exact T19BranchBShard43.no_sol hlo hhi h12 hm43 heq
  by_cases hm44 : y % 180180 ∈ T19BranchBShard44.chunks.flatten
  · exact T19BranchBShard44.no_sol hlo hhi h12 hm44 heq
  by_cases hm45 : y % 180180 ∈ T19BranchBShard45.chunks.flatten
  · exact T19BranchBShard45.no_sol hlo hhi h12 hm45 heq
  by_cases hm46 : y % 180180 ∈ T19BranchBShard46.chunks.flatten
  · exact T19BranchBShard46.no_sol hlo hhi h12 hm46 heq
  by_cases hm47 : y % 180180 ∈ T19BranchBShard47.chunks.flatten
  · exact T19BranchBShard47.no_sol hlo hhi h12 hm47 heq
  by_cases hm48 : y % 180180 ∈ T19BranchBShard48.chunks.flatten
  · exact T19BranchBShard48.no_sol hlo hhi h12 hm48 heq
  exfalso
  unfold allBranchBW4 at hmem
  simp only [List.mem_append, hm00, hm01, hm02, hm03, hm04, hm05, hm06, hm07, hm08, hm09, hm10, hm11, hm12, hm13, hm14, hm15, hm16, hm17, hm18, hm19, hm20, hm21, hm22, hm23, hm24, hm25, hm26, hm27, hm28, hm29, hm30, hm31, hm32, hm33, hm34, hm35, hm36, hm37, hm38, hm39, hm40, hm41, hm42, hm43, hm44, hm45, hm46, hm47, hm48, or_self] at hmem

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
