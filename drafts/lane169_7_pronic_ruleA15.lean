import Mathlib.Tactic.NormNum
import Mathlib.Tactic.NormNum.Parity
import quad_ideal_bridge
import hensel_split
import h2_free_kills
import h2_trackB_engine

-- pronicfix slot5: d=476 > default exponentiation.threshold 256
-- (drafts/pronic_all13_slot5.log; same form as canonical slot7, d<=960 PASS)
set_option exponentiation.threshold 2048

/-!
# lane169_7 pronic RuleA15: explicit certificates, all 15 patterns

RuleA15 = mixed patterns with v2(min-side class order d) <= 2;
kill side is the smaller factor except 156 (S=39) and 1332 (S=333),
where the smaller side is not principal at d (a0 = y-1, mirror-checked)
(lane166_8 census; lane168_7 `ruleA15Patterns`).  Kill is
`h2_ruleA_kill_pos`/`h2_ruleA_kill_neg` (h2_trackB_engine.lean:476/495,
core :356): psi0 of norm A^d in modIdeal y (A^d) Cd plus NOT (8 | d)
suffices for ALL t >= 2 -- no t % 2520 premise, no nonprincipal or
collapse certificates.  Certificates generated/verified exactly by
drafts/lane169_7_pronic_ruleA15.py (incl. exact order of d, stronger
than the kill needs).  Lean-UNCHECKED (no local Lean, no dispatch this
lane).  If checked: RuleA15 = 0 remaining; pronic_large_t still
LABELLED (gcd20 certs + assembly extraction/wiring remain).
First-check risks: norm_num on Cd up to 453 digits / polyA(Cd) up to
~910 digits (y=1980, A=9, d=476; next largest Cd 248 digits at
1980/11); `by decide` Even/Coprime as in h2_trackB_closed.lean.
Minimal imports pin-grepped: kill names h2_trackB_engine.lean:476,495;
template h2_trackB_closed.lean (Rule A pos/neg applications);
Linarith/IntervalCases/ruleB/helpers of lane167_7 dropped (unused here).
-/

namespace Lane1697RuleA15

open GoormaghtighQuadBridge
open GoormaghtighHensel
open GoormaghtighH2Free
open GoormaghtighH2TrackB


theorem ruleA15_156_39_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((156 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (156 : ℤ) + 1) = 4 * (156 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (39 : ℤ) ^ (2 * t) ∣ polyA 156 CA) (hCAc : (39 : ℤ) ∣ CA - root0 156)
    (hCBp : (4 : ℤ) ^ (2 * t) ∣ polyA 156 CB) (hCBc : (4 : ℤ) ∣ CB - root0 156)
    (hA : (39 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 156 x))
    (hB : (4 : ℤ) ^ (2 * t) ∣ phi (conjRoot 156 CB) (gammaElt 156 x)) : False :=
  h2_ruleA_kill_pos (y := 156) (A := 39) (B := 4) (d := 9)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨1287895, 106706⟩) (Cd := 139077256668091)
    hCAp hCAc hCBp hCBc hA hB
    ⟨92668208646596, by norm_num [polyA, rOf, sOf]⟩
    ⟨3566083504308, by norm_num [root0, alphaBar]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨71099, by norm_num [phi]⟩

theorem ruleA15_156_39_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((156 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (156 : ℤ) + 1) = 4 * (156 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (39 : ℤ) ^ (2 * t) ∣ polyA 156 CA) (hCAc : (39 : ℤ) ∣ CA - root0 156)
    (hCBp : (4 : ℤ) ^ (2 * t) ∣ polyA 156 CB) (hCBc : (4 : ℤ) ∣ CB - root0 156)
    (hA : (39 : ℤ) ^ (2 * t) ∣ phi (conjRoot 156 CA) (gammaElt 156 x))
    (hB : (4 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 156 x)) : False :=
  h2_ruleA_kill_neg (y := 156) (A := 39) (B := 4) (d := 9)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨1287895, 106706⟩) (Cd := 139077256668091)
    hCAp hCAc hCBp hCBc hA hB
    ⟨92668208646596, by norm_num [polyA, rOf, sOf]⟩
    ⟨3566083504308, by norm_num [root0, alphaBar]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨71099, by norm_num [phi]⟩

theorem ruleA15_380_4_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((380 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (380 : ℤ) + 1) = 4 * (380 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (4 : ℤ) ^ (2 * t) ∣ polyA 380 CA) (hCAc : (4 : ℤ) ∣ CA - root0 380)
    (hCBp : (95 : ℤ) ^ (2 * t) ∣ polyA 380 CB) (hCBc : (95 : ℤ) ∣ CB - root0 380)
    (hA : (4 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 380 x))
    (hB : (95 : ℤ) ^ (2 * t) ∣ phi (conjRoot 380 CB) (gammaElt 380 x)) : False :=
  h2_ruleA_kill_pos (y := 380) (A := 4) (B := 95) (d := 19)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨248627, -1405⟩) (Cd := 232227811951)
    hCAp hCAc hCBp hCBc hA hB
    ⟨196195311740, by norm_num [polyA, rOf, sOf]⟩
    ⟨58056952940, by norm_num [root0, alphaBar]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-1187, by norm_num [phi]⟩

theorem ruleA15_380_4_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((380 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (380 : ℤ) + 1) = 4 * (380 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (4 : ℤ) ^ (2 * t) ∣ polyA 380 CA) (hCAc : (4 : ℤ) ∣ CA - root0 380)
    (hCBp : (95 : ℤ) ^ (2 * t) ∣ polyA 380 CB) (hCBc : (95 : ℤ) ∣ CB - root0 380)
    (hA : (4 : ℤ) ^ (2 * t) ∣ phi (conjRoot 380 CA) (gammaElt 380 x))
    (hB : (95 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 380 x)) : False :=
  h2_ruleA_kill_neg (y := 380) (A := 4) (B := 95) (d := 19)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨248627, -1405⟩) (Cd := 232227811951)
    hCAp hCAc hCBp hCBc hA hB
    ⟨196195311740, by norm_num [polyA, rOf, sOf]⟩
    ⟨58056952940, by norm_num [root0, alphaBar]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-1187, by norm_num [phi]⟩

theorem ruleA15_420_12_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((420 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (420 : ℤ) + 1) = 4 * (420 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (12 : ℤ) ^ (2 * t) ∣ polyA 420 CA) (hCAc : (12 : ℤ) ∣ CA - root0 420)
    (hCBp : (35 : ℤ) ^ (2 * t) ∣ polyA 420 CB) (hCBc : (35 : ℤ) ∣ CB - root0 420)
    (hA : (12 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 420 x))
    (hB : (35 : ℤ) ^ (2 * t) ∣ phi (conjRoot 420 CB) (gammaElt 420 x)) : False :=
  h2_ruleA_kill_pos (y := 420) (A := 12) (B := 35) (d := 17)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨-1417207721, 1266659⟩) (Cd := 1887220414546103299)
    hCAp hCAc hCBp hCBc hA hB
    ⟨1605329064773428101, by norm_num [polyA, rOf, sOf]⟩
    ⟨157268367878841924, by norm_num [root0, alphaBar]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨1077460, by norm_num [phi]⟩

theorem ruleA15_420_12_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((420 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (420 : ℤ) + 1) = 4 * (420 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (12 : ℤ) ^ (2 * t) ∣ polyA 420 CA) (hCAc : (12 : ℤ) ∣ CA - root0 420)
    (hCBp : (35 : ℤ) ^ (2 * t) ∣ polyA 420 CB) (hCBc : (35 : ℤ) ∣ CB - root0 420)
    (hA : (12 : ℤ) ^ (2 * t) ∣ phi (conjRoot 420 CA) (gammaElt 420 x))
    (hB : (35 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 420 x)) : False :=
  h2_ruleA_kill_neg (y := 420) (A := 12) (B := 35) (d := 17)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨-1417207721, 1266659⟩) (Cd := 1887220414546103299)
    hCAp hCAc hCBp hCBc hA hB
    ⟨1605329064773428101, by norm_num [polyA, rOf, sOf]⟩
    ⟨157268367878841924, by norm_num [root0, alphaBar]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨1077460, by norm_num [phi]⟩

theorem ruleA15_420_15_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((420 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (420 : ℤ) + 1) = 4 * (420 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (15 : ℤ) ^ (2 * t) ∣ polyA 420 CA) (hCAc : (15 : ℤ) ∣ CA - root0 420)
    (hCBp : (28 : ℤ) ^ (2 * t) ∣ polyA 420 CB) (hCBc : (28 : ℤ) ∣ CB - root0 420)
    (hA : (15 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 420 x))
    (hB : (28 : ℤ) ^ (2 * t) ∣ phi (conjRoot 420 CB) (gammaElt 420 x)) : False :=
  h2_ruleA_kill_pos (y := 420) (A := 15) (B := 28) (d := 34)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨-41123535135496802783, -246193335075794272⟩) (Cd := 7978373637828020280138368073940753510561)
    hCAp hCAc hCBp hCBc hA hB
    ⟨6557313299801402797426841275464154484186, by norm_num [polyA, rOf, sOf]⟩
    ⟨531891575855201352009224538262716900690, by norm_num [root0, alphaBar]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-202342846261390879, by norm_num [phi]⟩

theorem ruleA15_420_15_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((420 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (420 : ℤ) + 1) = 4 * (420 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (15 : ℤ) ^ (2 * t) ∣ polyA 420 CA) (hCAc : (15 : ℤ) ∣ CA - root0 420)
    (hCBp : (28 : ℤ) ^ (2 * t) ∣ polyA 420 CB) (hCBc : (28 : ℤ) ∣ CB - root0 420)
    (hA : (15 : ℤ) ^ (2 * t) ∣ phi (conjRoot 420 CA) (gammaElt 420 x))
    (hB : (28 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 420 x)) : False :=
  h2_ruleA_kill_neg (y := 420) (A := 15) (B := 28) (d := 34)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨-41123535135496802783, -246193335075794272⟩) (Cd := 7978373637828020280138368073940753510561)
    hCAp hCAc hCBp hCBc hA hB
    ⟨6557313299801402797426841275464154484186, by norm_num [polyA, rOf, sOf]⟩
    ⟨531891575855201352009224538262716900690, by norm_num [root0, alphaBar]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-202342846261390879, by norm_num [phi]⟩

theorem ruleA15_552_3_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((552 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (552 : ℤ) + 1) = 4 * (552 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 552 CA) (hCAc : (3 : ℤ) ∣ CA - root0 552)
    (hCBp : (184 : ℤ) ^ (2 * t) ∣ polyA 552 CB) (hCBc : (184 : ℤ) ∣ CB - root0 552)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 552 x))
    (hB : (184 : ℤ) ^ (2 * t) ∣ phi (conjRoot 552 CB) (gammaElt 552 x)) : False :=
  h2_ruleA_kill_pos (y := 552) (A := 3) (B := 184) (d := 92)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨1155900821433235036801, -18395217208106007760⟩) (Cd := 46312634402645931278236714918328796938831386)
    hCAp hCAc hCBp hCBc hA hB
    ⟨27305085272194065429679312706449489277048582, by norm_num [polyA, rOf, sOf]⟩
    ⟨15437544800881977092745571639442932312943703, by norm_num [root0, alphaBar]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-10845484843314587599, by norm_num [phi]⟩

theorem ruleA15_552_3_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((552 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (552 : ℤ) + 1) = 4 * (552 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 552 CA) (hCAc : (3 : ℤ) ∣ CA - root0 552)
    (hCBp : (184 : ℤ) ^ (2 * t) ∣ polyA 552 CB) (hCBc : (184 : ℤ) ∣ CB - root0 552)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi (conjRoot 552 CA) (gammaElt 552 x))
    (hB : (184 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 552 x)) : False :=
  h2_ruleA_kill_neg (y := 552) (A := 3) (B := 184) (d := 92)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨1155900821433235036801, -18395217208106007760⟩) (Cd := 46312634402645931278236714918328796938831386)
    hCAp hCAc hCBp hCBc hA hB
    ⟨27305085272194065429679312706449489277048582, by norm_num [polyA, rOf, sOf]⟩
    ⟨15437544800881977092745571639442932312943703, by norm_num [root0, alphaBar]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-10845484843314587599, by norm_num [phi]⟩

theorem ruleA15_600_3_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((600 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (600 : ℤ) + 1) = 4 * (600 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 600 CA) (hCAc : (3 : ℤ) ∣ CA - root0 600)
    (hCBp : (200 : ℤ) ^ (2 * t) ∣ polyA 600 CB) (hCBc : (200 : ℤ) ∣ CB - root0 600)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 600 x))
    (hB : (200 : ℤ) ^ (2 * t) ∣ phi (conjRoot 600 CB) (gammaElt 600 x)) : False :=
  h2_ruleA_kill_pos (y := 600) (A := 3) (B := 200) (d := 13)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨719, -2⟩) (Cd := 797521)
    hCAp hCAc hCBp hCBc hA hB
    ⟨398940, by norm_num [polyA, rOf, sOf]⟩
    ⟨265740, by norm_num [root0, alphaBar]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-1, by norm_num [phi]⟩

theorem ruleA15_600_3_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((600 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (600 : ℤ) + 1) = 4 * (600 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 600 CA) (hCAc : (3 : ℤ) ∣ CA - root0 600)
    (hCBp : (200 : ℤ) ^ (2 * t) ∣ polyA 600 CB) (hCBc : (200 : ℤ) ∣ CB - root0 600)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi (conjRoot 600 CA) (gammaElt 600 x))
    (hB : (200 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 600 x)) : False :=
  h2_ruleA_kill_neg (y := 600) (A := 3) (B := 200) (d := 13)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨719, -2⟩) (Cd := 797521)
    hCAp hCAc hCBp hCBc hA hB
    ⟨398940, by norm_num [polyA, rOf, sOf]⟩
    ⟨265740, by norm_num [root0, alphaBar]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-1, by norm_num [phi]⟩

theorem ruleA15_756_4_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((756 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (756 : ℤ) + 1) = 4 * (756 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (4 : ℤ) ^ (2 * t) ∣ polyA 756 CA) (hCAc : (4 : ℤ) ∣ CA - root0 756)
    (hCBp : (189 : ℤ) ^ (2 * t) ∣ polyA 756 CB) (hCBc : (189 : ℤ) ∣ CB - root0 756)
    (hA : (4 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 756 x))
    (hB : (189 : ℤ) ^ (2 * t) ∣ phi (conjRoot 756 CB) (gammaElt 756 x)) : False :=
  h2_ruleA_kill_pos (y := 756) (A := 4) (B := 189) (d := 60)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨357571193714606717, -1675274335165431⟩) (Cd := 461475716965446434302007275763773483)
    hCAp hCAc hCBp hCBc hA hB
    ⟨160213174883530016215180672162774455, by norm_num [polyA, rOf, sOf]⟩
    ⟨115368929241361608575501818940943276, by norm_num [root0, alphaBar]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-581614611929506, by norm_num [phi]⟩

theorem ruleA15_756_4_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((756 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (756 : ℤ) + 1) = 4 * (756 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (4 : ℤ) ^ (2 * t) ∣ polyA 756 CA) (hCAc : (4 : ℤ) ∣ CA - root0 756)
    (hCBp : (189 : ℤ) ^ (2 * t) ∣ polyA 756 CB) (hCBc : (189 : ℤ) ∣ CB - root0 756)
    (hA : (4 : ℤ) ^ (2 * t) ∣ phi (conjRoot 756 CA) (gammaElt 756 x))
    (hB : (189 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 756 x)) : False :=
  h2_ruleA_kill_neg (y := 756) (A := 4) (B := 189) (d := 60)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨357571193714606717, -1675274335165431⟩) (Cd := 461475716965446434302007275763773483)
    hCAp hCAc hCBp hCBc hA hB
    ⟨160213174883530016215180672162774455, by norm_num [polyA, rOf, sOf]⟩
    ⟨115368929241361608575501818940943276, by norm_num [root0, alphaBar]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-581614611929506, by norm_num [phi]⟩

theorem ruleA15_1056_11_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((1056 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1056 : ℤ) + 1) = 4 * (1056 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (11 : ℤ) ^ (2 * t) ∣ polyA 1056 CA) (hCAc : (11 : ℤ) ∣ CA - root0 1056)
    (hCBp : (96 : ℤ) ^ (2 * t) ∣ polyA 1056 CB) (hCBc : (96 : ℤ) ∣ CB - root0 1056)
    (hA : (11 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 1056 x))
    (hB : (96 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1056 CB) (gammaElt 1056 x)) : False :=
  h2_ruleA_kill_pos (y := 1056) (A := 11) (B := 96) (d := 100)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨11608416786092715229177578783273645798386072532226781, -1917462223243478340775322770171603124153243374584⟩) (Cd := 90743028019614731439735526857647896410117967124953242924923156955890472393714499498198135737669355935368)
    hCAp hCAc hCBp hCBc hA hB
    ⟨59752766648646490632145444865791652763499124979085194645692260016284620938641562483595799797738675715880, by norm_num [polyA, rOf, sOf]⟩
    ⟨8249366183601339221794138805240717855465269738632112993174832450535497490337681772563466885242668721349, by norm_num [root0, alphaBar]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-1262616812371486817290779806492313516672257234131, by norm_num [phi]⟩

theorem ruleA15_1056_11_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((1056 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1056 : ℤ) + 1) = 4 * (1056 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (11 : ℤ) ^ (2 * t) ∣ polyA 1056 CA) (hCAc : (11 : ℤ) ∣ CA - root0 1056)
    (hCBp : (96 : ℤ) ^ (2 * t) ∣ polyA 1056 CB) (hCBc : (96 : ℤ) ∣ CB - root0 1056)
    (hA : (11 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1056 CA) (gammaElt 1056 x))
    (hB : (96 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 1056 x)) : False :=
  h2_ruleA_kill_neg (y := 1056) (A := 11) (B := 96) (d := 100)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨11608416786092715229177578783273645798386072532226781, -1917462223243478340775322770171603124153243374584⟩) (Cd := 90743028019614731439735526857647896410117967124953242924923156955890472393714499498198135737669355935368)
    hCAp hCAc hCBp hCBc hA hB
    ⟨59752766648646490632145444865791652763499124979085194645692260016284620938641562483595799797738675715880, by norm_num [polyA, rOf, sOf]⟩
    ⟨8249366183601339221794138805240717855465269738632112993174832450535497490337681772563466885242668721349, by norm_num [root0, alphaBar]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-1262616812371486817290779806492313516672257234131, by norm_num [phi]⟩

theorem ruleA15_1332_333_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((1332 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1332 : ℤ) + 1) = 4 * (1332 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (333 : ℤ) ^ (2 * t) ∣ polyA 1332 CA) (hCAc : (333 : ℤ) ∣ CA - root0 1332)
    (hCBp : (4 : ℤ) ^ (2 * t) ∣ polyA 1332 CB) (hCBc : (4 : ℤ) ∣ CB - root0 1332)
    (hA : (333 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 1332 x))
    (hB : (4 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1332 CB) (gammaElt 1332 x)) : False :=
  h2_ruleA_kill_pos (y := 1332) (A := 333) (B := 4) (d := 55)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨-831295661423293971420763195613027525771381117771958995006993046965419, -1886394847752859364903471484166711525418798531793075785836612115876⟩) (Cd := 173450955371325387996494103561594343808563955343384879121731243096375453860012355565617658344491150548047185611550231549610924509991796339)
    hCAp hCAc hCBp hCBc hA hB
    ⟨5545242584479566526314754726865556774939406260717339640048426650120604985056199582521498856519979548673863338897842053502756920640231912, by norm_num [polyA, rOf, sOf]⟩
    ⟨520873739853829993983465776461244275701393259289444081446640369658785146726763830527380355388862313958099656491141836485318091621596984, by norm_num [root0, alphaBar]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-60308212304210339742349475094982923488533468360659841533282439819, by norm_num [phi]⟩

theorem ruleA15_1332_333_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((1332 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1332 : ℤ) + 1) = 4 * (1332 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (333 : ℤ) ^ (2 * t) ∣ polyA 1332 CA) (hCAc : (333 : ℤ) ∣ CA - root0 1332)
    (hCBp : (4 : ℤ) ^ (2 * t) ∣ polyA 1332 CB) (hCBc : (4 : ℤ) ∣ CB - root0 1332)
    (hA : (333 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1332 CA) (gammaElt 1332 x))
    (hB : (4 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 1332 x)) : False :=
  h2_ruleA_kill_neg (y := 1332) (A := 333) (B := 4) (d := 55)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨-831295661423293971420763195613027525771381117771958995006993046965419, -1886394847752859364903471484166711525418798531793075785836612115876⟩) (Cd := 173450955371325387996494103561594343808563955343384879121731243096375453860012355565617658344491150548047185611550231549610924509991796339)
    hCAp hCAc hCBp hCBc hA hB
    ⟨5545242584479566526314754726865556774939406260717339640048426650120604985056199582521498856519979548673863338897842053502756920640231912, by norm_num [polyA, rOf, sOf]⟩
    ⟨520873739853829993983465776461244275701393259289444081446640369658785146726763830527380355388862313958099656491141836485318091621596984, by norm_num [root0, alphaBar]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-60308212304210339742349475094982923488533468360659841533282439819, by norm_num [phi]⟩

theorem ruleA15_1560_5_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((1560 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1560 : ℤ) + 1) = 4 * (1560 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (5 : ℤ) ^ (2 * t) ∣ polyA 1560 CA) (hCAc : (5 : ℤ) ∣ CA - root0 1560)
    (hCBp : (312 : ℤ) ^ (2 * t) ∣ polyA 1560 CB) (hCBc : (312 : ℤ) ∣ CB - root0 1560)
    (hA : (5 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 1560 x))
    (hB : (312 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1560 CB) (gammaElt 1560 x)) : False :=
  h2_ruleA_kill_pos (y := 1560) (A := 5) (B := 312) (d := 100)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨51417634316770473642746112512797559, -53631220627828733075589460181664⟩) (Cd := 6556743170292245609189399954375672761998741179906684471628945635431931)
    hCAp hCAc hCBp hCBc hA hB
    ⟨5449741610547861461124067280496692840713678607710869540994058827497698, by norm_num [polyA, rOf, sOf]⟩
    ⟨1311348634058449121837879990875134552399748235981336894325789127086230, by norm_num [root0, alphaBar]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-44576443988871959958380918474233, by norm_num [phi]⟩

theorem ruleA15_1560_5_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((1560 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1560 : ℤ) + 1) = 4 * (1560 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (5 : ℤ) ^ (2 * t) ∣ polyA 1560 CA) (hCAc : (5 : ℤ) ∣ CA - root0 1560)
    (hCBp : (312 : ℤ) ^ (2 * t) ∣ polyA 1560 CB) (hCBc : (312 : ℤ) ∣ CB - root0 1560)
    (hA : (5 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1560 CA) (gammaElt 1560 x))
    (hB : (312 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 1560 x)) : False :=
  h2_ruleA_kill_neg (y := 1560) (A := 5) (B := 312) (d := 100)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨51417634316770473642746112512797559, -53631220627828733075589460181664⟩) (Cd := 6556743170292245609189399954375672761998741179906684471628945635431931)
    hCAp hCAc hCBp hCBc hA hB
    ⟨5449741610547861461124067280496692840713678607710869540994058827497698, by norm_num [polyA, rOf, sOf]⟩
    ⟨1311348634058449121837879990875134552399748235981336894325789127086230, by norm_num [root0, alphaBar]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-44576443988871959958380918474233, by norm_num [phi]⟩

theorem ruleA15_1640_8_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((1640 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1640 : ℤ) + 1) = 4 * (1640 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (8 : ℤ) ^ (2 * t) ∣ polyA 1640 CA) (hCAc : (8 : ℤ) ∣ CA - root0 1640)
    (hCBp : (205 : ℤ) ^ (2 * t) ∣ polyA 1640 CB) (hCBc : (205 : ℤ) ∣ CB - root0 1640)
    (hA : (8 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 1640 x))
    (hB : (205 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1640 CB) (gammaElt 1640 x)) : False :=
  h2_ruleA_kill_pos (y := 1640) (A := 8) (B := 205) (d := 14)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨-1611163, -945⟩) (Cd := 2057075720949)
    hCAp hCAc hCBp hCBc hA hB
    ⟨962145468683, by norm_num [polyA, rOf, sOf]⟩
    ⟨257134465016, by norm_num [root0, alphaBar]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-442, by norm_num [phi]⟩

theorem ruleA15_1640_8_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((1640 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1640 : ℤ) + 1) = 4 * (1640 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (8 : ℤ) ^ (2 * t) ∣ polyA 1640 CA) (hCAc : (8 : ℤ) ∣ CA - root0 1640)
    (hCBp : (205 : ℤ) ^ (2 * t) ∣ polyA 1640 CB) (hCBc : (205 : ℤ) ∣ CB - root0 1640)
    (hA : (8 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1640 CA) (gammaElt 1640 x))
    (hB : (205 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 1640 x)) : False :=
  h2_ruleA_kill_neg (y := 1640) (A := 8) (B := 205) (d := 14)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨-1611163, -945⟩) (Cd := 2057075720949)
    hCAp hCAc hCBp hCBc hA hB
    ⟨962145468683, by norm_num [polyA, rOf, sOf]⟩
    ⟨257134465016, by norm_num [root0, alphaBar]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-442, by norm_num [phi]⟩

theorem ruleA15_1892_4_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((1892 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1892 : ℤ) + 1) = 4 * (1892 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (4 : ℤ) ^ (2 * t) ∣ polyA 1892 CA) (hCAc : (4 : ℤ) ∣ CA - root0 1892)
    (hCBp : (473 : ℤ) ^ (2 * t) ∣ polyA 1892 CB) (hCBc : (473 : ℤ) ∣ CB - root0 1892)
    (hA : (4 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 1892 x))
    (hB : (473 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1892 CB) (gammaElt 1892 x)) : False :=
  h2_ruleA_kill_pos (y := 1892) (A := 4) (B := 473) (d := 172)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨937900670436211678887284033058970050104419640567773, -3609177655970591859371734302700699596208783494207⟩) (Cd := 18234588833457572971465581700804372040924982109277153921543280213215634735774930850941378544710103430371)
    hCAp hCAc hCBp hCBc hA hB
    ⟨9278407480542591145521956476458627187213821591442430805950351224113560980413864530517688036696332575642, by norm_num [polyA, rOf, sOf]⟩
    ⟨4558647208364393242866395425201093010231245527319288480385820053303908683943732712735344636177525857356, by norm_num [root0, alphaBar]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-1836477985197045836676442706084323885466392889339, by norm_num [phi]⟩

theorem ruleA15_1892_4_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((1892 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1892 : ℤ) + 1) = 4 * (1892 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (4 : ℤ) ^ (2 * t) ∣ polyA 1892 CA) (hCAc : (4 : ℤ) ∣ CA - root0 1892)
    (hCBp : (473 : ℤ) ^ (2 * t) ∣ polyA 1892 CB) (hCBc : (473 : ℤ) ∣ CB - root0 1892)
    (hA : (4 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1892 CA) (gammaElt 1892 x))
    (hB : (473 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 1892 x)) : False :=
  h2_ruleA_kill_neg (y := 1892) (A := 4) (B := 473) (d := 172)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨937900670436211678887284033058970050104419640567773, -3609177655970591859371734302700699596208783494207⟩) (Cd := 18234588833457572971465581700804372040924982109277153921543280213215634735774930850941378544710103430371)
    hCAp hCAc hCBp hCBc hA hB
    ⟨9278407480542591145521956476458627187213821591442430805950351224113560980413864530517688036696332575642, by norm_num [polyA, rOf, sOf]⟩
    ⟨4558647208364393242866395425201093010231245527319288480385820053303908683943732712735344636177525857356, by norm_num [root0, alphaBar]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-1836477985197045836676442706084323885466392889339, by norm_num [phi]⟩

theorem ruleA15_1980_9_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((1980 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1980 : ℤ) + 1) = 4 * (1980 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (9 : ℤ) ^ (2 * t) ∣ polyA 1980 CA) (hCAc : (9 : ℤ) ∣ CA - root0 1980)
    (hCBp : (220 : ℤ) ^ (2 * t) ∣ polyA 1980 CB) (hCBc : (220 : ℤ) ∣ CB - root0 1980)
    (hA : (9 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 1980 x))
    (hB : (220 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1980 CB) (gammaElt 1980 x)) : False :=
  h2_ruleA_kill_pos (y := 1980) (A := 9) (B := 220) (d := 476)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨113225033660784685109276125420649494264425482046488257064036275703943398260942815075252115195099387057736409568142628100227436408771477970907197462673935236990147512648004347154735167928456212331033815968937743727326207200230059, -35758524948579912769370878431567461466758360294963213106109418222367144711545110682802789173124895738924178650718310425056847104509856563685024429085048370000017342402064425102094034262331181763194537533254041814717335172360⟩) (Cd := 762625076504106271417674080704463423955281797380787817639570049450826229959331429177883130990700734545848299951584033412992489301854772509607755834120102833848684853802204175343335360153988174276593335867645341345877855014225216436518110218477747548949891500452530359875968106878407622416218251819909461791677765822576154156178744548133690484810192597884691377303314790118793565044012037057527767759679503865842067460047628648097839017797743365774936291)
    hCAp hCAc hCBp hCBc hA hB
    ⟨35090347577387749281438878626940030894664146705094674638936934687299229574649759705573246373177761824246682146978706337260929837229663412850495258426838637775620851709686568977913887269218683267019179399212969211516564413387344303767365375288507854380314104509749508150046076603518971329290558046086156758872789690739893615713614326190588180156973877409845686341305212082499790958191845121351243214081606855901532761918311941548759548085973306086231700, by norm_num [polyA, rOf, sOf]⟩
    ⟨84736119611567363490852675633829269328364644153420868626618894383425136662147936575320347887855637171760922216842670379221387700206085834400861759346678092649853872644689352815926151128220908252954815096405037927319761668247246270724234468719749727661099055605836706652885345208711958046246472424434384643519751758064017128464304949792632276090021399764965708589257198902088173893779115228614196417742167096204674162227514294233093224199749262863881700, by norm_num [root0, alphaBar]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-1645342000885023760638374424338772260111372747676766192628752791552105513623660292867721622662714501212460082102363703628410740429017498025049449536575793504370225482762102114139469292481378782667671504116248197586326642061, by norm_num [phi]⟩

theorem ruleA15_1980_9_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((1980 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1980 : ℤ) + 1) = 4 * (1980 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (9 : ℤ) ^ (2 * t) ∣ polyA 1980 CA) (hCAc : (9 : ℤ) ∣ CA - root0 1980)
    (hCBp : (220 : ℤ) ^ (2 * t) ∣ polyA 1980 CB) (hCBc : (220 : ℤ) ∣ CB - root0 1980)
    (hA : (9 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1980 CA) (gammaElt 1980 x))
    (hB : (220 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 1980 x)) : False :=
  h2_ruleA_kill_neg (y := 1980) (A := 9) (B := 220) (d := 476)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨113225033660784685109276125420649494264425482046488257064036275703943398260942815075252115195099387057736409568142628100227436408771477970907197462673935236990147512648004347154735167928456212331033815968937743727326207200230059, -35758524948579912769370878431567461466758360294963213106109418222367144711545110682802789173124895738924178650718310425056847104509856563685024429085048370000017342402064425102094034262331181763194537533254041814717335172360⟩) (Cd := 762625076504106271417674080704463423955281797380787817639570049450826229959331429177883130990700734545848299951584033412992489301854772509607755834120102833848684853802204175343335360153988174276593335867645341345877855014225216436518110218477747548949891500452530359875968106878407622416218251819909461791677765822576154156178744548133690484810192597884691377303314790118793565044012037057527767759679503865842067460047628648097839017797743365774936291)
    hCAp hCAc hCBp hCBc hA hB
    ⟨35090347577387749281438878626940030894664146705094674638936934687299229574649759705573246373177761824246682146978706337260929837229663412850495258426838637775620851709686568977913887269218683267019179399212969211516564413387344303767365375288507854380314104509749508150046076603518971329290558046086156758872789690739893615713614326190588180156973877409845686341305212082499790958191845121351243214081606855901532761918311941548759548085973306086231700, by norm_num [polyA, rOf, sOf]⟩
    ⟨84736119611567363490852675633829269328364644153420868626618894383425136662147936575320347887855637171760922216842670379221387700206085834400861759346678092649853872644689352815926151128220908252954815096405037927319761668247246270724234468719749727661099055605836706652885345208711958046246472424434384643519751758064017128464304949792632276090021399764965708589257198902088173893779115228614196417742167096204674162227514294233093224199749262863881700, by norm_num [root0, alphaBar]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-1645342000885023760638374424338772260111372747676766192628752791552105513623660292867721622662714501212460082102363703628410740429017498025049449536575793504370225482762102114139469292481378782667671504116248197586326642061, by norm_num [phi]⟩

theorem ruleA15_1980_20_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((1980 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1980 : ℤ) + 1) = 4 * (1980 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (20 : ℤ) ^ (2 * t) ∣ polyA 1980 CA) (hCAc : (20 : ℤ) ∣ CA - root0 1980)
    (hCBp : (99 : ℤ) ^ (2 * t) ∣ polyA 1980 CB) (hCBc : (99 : ℤ) ∣ CB - root0 1980)
    (hA : (20 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 1980 x))
    (hB : (99 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1980 CB) (gammaElt 1980 x)) : False :=
  h2_ruleA_kill_pos (y := 1980) (A := 20) (B := 99) (d := 68)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨165486503168165025005819668994821543066159399, 26885100720219021898848878002829794233111⟩) (Cd := 3779823525601669349328845954314822769958207314146787386067882152457448226192159617352591)
    hCAp hCAc hCBp hCBc hA hB
    ⟨484064620957075666199789959656588793811589242739180823441020165375053719308297668950356, by norm_num [polyA, rOf, sOf]⟩
    ⟨188991176280083467466442297715741138497910365707339369303394107622872411309607980867580, by norm_num [root0, alphaBar]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨3443051243365665976055942854418573490025, by norm_num [phi]⟩

theorem ruleA15_1980_20_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((1980 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1980 : ℤ) + 1) = 4 * (1980 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (20 : ℤ) ^ (2 * t) ∣ polyA 1980 CA) (hCAc : (20 : ℤ) ∣ CA - root0 1980)
    (hCBp : (99 : ℤ) ^ (2 * t) ∣ polyA 1980 CB) (hCBc : (99 : ℤ) ∣ CB - root0 1980)
    (hA : (20 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1980 CA) (gammaElt 1980 x))
    (hB : (99 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 1980 x)) : False :=
  h2_ruleA_kill_neg (y := 1980) (A := 20) (B := 99) (d := 68)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨165486503168165025005819668994821543066159399, 26885100720219021898848878002829794233111⟩) (Cd := 3779823525601669349328845954314822769958207314146787386067882152457448226192159617352591)
    hCAp hCAc hCBp hCBc hA hB
    ⟨484064620957075666199789959656588793811589242739180823441020165375053719308297668950356, by norm_num [polyA, rOf, sOf]⟩
    ⟨188991176280083467466442297715741138497910365707339369303394107622872411309607980867580, by norm_num [root0, alphaBar]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨3443051243365665976055942854418573490025, by norm_num [phi]⟩

theorem ruleA15_1980_11_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((1980 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1980 : ℤ) + 1) = 4 * (1980 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (11 : ℤ) ^ (2 * t) ∣ polyA 1980 CA) (hCAc : (11 : ℤ) ∣ CA - root0 1980)
    (hCBp : (180 : ℤ) ^ (2 * t) ∣ polyA 1980 CB) (hCBc : (180 : ℤ) ∣ CB - root0 1980)
    (hA : (11 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 1980 x))
    (hB : (180 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1980 CB) (gammaElt 1980 x)) : False :=
  h2_ruleA_kill_pos (y := 1980) (A := 11) (B := 180) (d := 238)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨-3123563511677990787931216525233450517913029636878295472508948201273515444246560524184186103933035887326616909240017094030517, 4566396937510786756215766084137620281026809519944565571627088366296149369992765213924525717564090700088174990701567091504⟩) (Cd := 10135892369533144794657700241550962014565131366335140663883486213178672267884982899896866107384392661207529138634020961798321628130595497887044777057804463541554586295158028952179643757432453947130558723342694742981163128392102437012355111155893060)
    hCAp hCAc hCBp hCBc hA hB
    ⟨1446321735281025240394414389255784327940045461121659136770454306747673031773506951478638165149008564344084430752278364342161689485103743090151254137655222111820225157842755058332070944457802167825175716103031629445565440655108804196743488080151850, by norm_num [polyA, rOf, sOf]⟩
    ⟨921444760866649526787063658322814728596830124212285514898498746652606569807725718172442373398581151018866285330365541981665602557326863444276797914345860321959507845014366268379967614312041267920959883940244976634651193490191130637486828286899279, by norm_num [root0, alphaBar]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨651593259069577135252066721092677805241867257702614264486779921551849879260104414125191258526924500656463162365211175283, by norm_num [phi]⟩

theorem ruleA15_1980_11_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((1980 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1980 : ℤ) + 1) = 4 * (1980 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (11 : ℤ) ^ (2 * t) ∣ polyA 1980 CA) (hCAc : (11 : ℤ) ∣ CA - root0 1980)
    (hCBp : (180 : ℤ) ^ (2 * t) ∣ polyA 1980 CB) (hCBc : (180 : ℤ) ∣ CB - root0 1980)
    (hA : (11 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1980 CA) (gammaElt 1980 x))
    (hB : (180 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 1980 x)) : False :=
  h2_ruleA_kill_neg (y := 1980) (A := 11) (B := 180) (d := 238)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨-3123563511677990787931216525233450517913029636878295472508948201273515444246560524184186103933035887326616909240017094030517, 4566396937510786756215766084137620281026809519944565571627088366296149369992765213924525717564090700088174990701567091504⟩) (Cd := 10135892369533144794657700241550962014565131366335140663883486213178672267884982899896866107384392661207529138634020961798321628130595497887044777057804463541554586295158028952179643757432453947130558723342694742981163128392102437012355111155893060)
    hCAp hCAc hCBp hCBc hA hB
    ⟨1446321735281025240394414389255784327940045461121659136770454306747673031773506951478638165149008564344084430752278364342161689485103743090151254137655222111820225157842755058332070944457802167825175716103031629445565440655108804196743488080151850, by norm_num [polyA, rOf, sOf]⟩
    ⟨921444760866649526787063658322814728596830124212285514898498746652606569807725718172442373398581151018866285330365541981665602557326863444276797914345860321959507845014366268379967614312041267920959883940244976634651193490191130637486828286899279, by norm_num [root0, alphaBar]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨651593259069577135252066721092677805241867257702614264486779921551849879260104414125191258526924500656463162365211175283, by norm_num [phi]⟩
#print axioms ruleA15_156_39_pos
#print axioms ruleA15_156_39_neg
#print axioms ruleA15_380_4_pos
#print axioms ruleA15_380_4_neg
#print axioms ruleA15_420_12_pos
#print axioms ruleA15_420_12_neg
#print axioms ruleA15_420_15_pos
#print axioms ruleA15_420_15_neg
#print axioms ruleA15_552_3_pos
#print axioms ruleA15_552_3_neg
#print axioms ruleA15_600_3_pos
#print axioms ruleA15_600_3_neg
#print axioms ruleA15_756_4_pos
#print axioms ruleA15_756_4_neg
#print axioms ruleA15_1056_11_pos
#print axioms ruleA15_1056_11_neg
#print axioms ruleA15_1332_333_pos
#print axioms ruleA15_1332_333_neg
#print axioms ruleA15_1560_5_pos
#print axioms ruleA15_1560_5_neg
#print axioms ruleA15_1640_8_pos
#print axioms ruleA15_1640_8_neg
#print axioms ruleA15_1892_4_pos
#print axioms ruleA15_1892_4_neg
#print axioms ruleA15_1980_9_pos
#print axioms ruleA15_1980_9_neg
#print axioms ruleA15_1980_20_pos
#print axioms ruleA15_1980_20_neg
#print axioms ruleA15_1980_11_pos
#print axioms ruleA15_1980_11_neg

end Lane1697RuleA15
