import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.IntervalCases
import quad_ideal_bridge
import hensel_split
import h2_trackB_engine
import h2_trackB_helpers

-- pronicfix lane4: d up to 960 > default threshold 256 (GHA 51405775513)
set_option exponentiation.threshold 2048

/-!
# lane176x_7 pronic gcd20 batch2: remaining 10 patterns, 13/26 np certs

Verbatim extraction (new namespace only) of the 10 gcd20 patterns NOT
in lane175x_7 batch1, from lane170_7_pronic_gcd20.lean (all 20
patterns, itself UNCHECKED).  Batch2: 420/7, 812/4, 812/7, 1260/4,
1260/5, 1260/7, 1260/9, 1260/20, 1560/13, 1560/24; Cd 222..916
digits (max 1260/9, d=960), Ce <= 156 digits.  ORDERING: dispatch
lane175x_7 batch1 first (max Cd 190); dispatch this shard only on a
batch1 RESULT+EXIT:0 with standard axioms -- a batch1 template
failure must be fixed and both batches re-extracted, not re-paid at
916 digits.  Certificates recomputed exact and parsed-integer-
verified by drafts/lane176x_7_pronic_gcd20_batch2.py; batch1+batch2
blocks partition lane170_7 exactly (43+43=86, disjoint).
Lean-UNCHECKED (no local Lean, no dispatch this lane).  If batch1 and
batch2 both check: all 20 gcd20 patterns killed both orientations
under t % 2520 = 1; pronic_large_t still LABELLED (k-split16 +
assembly extraction/wiring + RuleA15/hard13 checks remain), fields=5.
-/

namespace Lane176x7Gcd20Batch2

open GoormaghtighQuadBridge
open GoormaghtighHensel
open GoormaghtighH2TrackB
open GoormaghtighH2Helpers

-- pronicfix lane4: norm_num unfolds rOf/sOf/alphaBar to `if Even <lit>`
-- and does not decide it; these feed `if_pos` at every norm_num site.
private theorem even_420 : Even 420 := ⟨210, rfl⟩
private theorem even_812 : Even 812 := ⟨406, rfl⟩
private theorem even_1260 : Even 1260 := ⟨630, rfl⟩
private theorem even_1560 : Even 1560 := ⟨780, rfl⟩

private theorem np_420_7_8 :
    ¬ (modIdeal 420 (7 ^ 8) (pow_pos (by omega : 0 < 7) 8) 798960
      (by exact_mod_cast (⟨110730, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ : (7 : ℤ) ^ 8 ∣ polyA 420 798960))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 420) (KN := 7 ^ 8) (JN := 260) (CJ := 215)
    (by omega) (pow_pos (by omega : 0 < 7) 8) (by omega) (by norm_num)
    (by exact_mod_cast (⟨110730, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ : (7 : ℤ) ^ 8 ∣ polyA 420 798960))
    ⟨685, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
    (μ := ⟨-12355, 101⟩) (τ2 := ⟨1710, -14⟩)
    (by norm_num [QuadElt.norm, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560])
    ⟨36, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
    (by rw [show rOf 420 = 1 by decide, show sOf 420 = 132090 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨-5, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩

private theorem np_420_7_136 :
    ¬ (modIdeal 420 (7 ^ 136) (pow_pos (by omega : 0 < 7) 136) 1876204636298492354708261325481705695540979916280406637671001654798216720932474156048615964731003317762044191866549
      (by exact_mod_cast (⟨410418536774650312674636688540185130939486314447172754873960922052310858568164307003727657437763692893404244567742, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ : (7 : ℤ) ^ 136 ∣ polyA 420 1876204636298492354708261325481705695540979916280406637671001654798216720932474156048615964731003317762044191866549))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 420) (KN := 7 ^ 136) (JN := 419) (CJ := 210)
    (by omega) (pow_pos (by omega : 0 < 7) 136) (by omega) (by norm_num)
    (by exact_mod_cast (⟨410418536774650312674636688540185130939486314447172754873960922052310858568164307003727657437763692893404244567742, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ : (7 : ℤ) ^ 136 ∣ polyA 420 1876204636298492354708261325481705695540979916280406637671001654798216720932474156048615964731003317762044191866549))
    ⟨420, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
    (μ := ⟨5995569114724506900564846978556776629764980087617803286651, -164140534537962386203717315415973209614582086810526656442⟩) (τ2 := ⟨-1311526821536452554428076087131463672513877092817501203219, 35905634549216580214931770982725696954068038073202641667⟩)
    (by norm_num [QuadElt.norm, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560])
    ⟨-67956904864552730792877778660614790905244052846283519251, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
    (by rw [show rOf 420 = 1 by decide, show sOf 420 = 132090 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨14865528481620594965889250165252822644010527213735211329, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩

theorem gcd20_420_7_core {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((420 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (420 : ℤ) + 1) = 4 * (420 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 420) (sOf 420) γ = ((420 : ℤ) - 1) * (420 : ℤ) ^ (2 * t))
    (hR : ((420 : ℤ) - 1) ∣ phi ((420 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (7 : ℤ) ^ (2 * t) ∣ polyA 420 CA) (hCAc : (7 : ℤ) ∣ CA - root0 420)
    (hCBp : (60 : ℤ) ^ (2 * t) ∣ polyA 420 CB) (hCBc : (60 : ℤ) ∣ CB - root0 420)
    (hA : (7 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (60 : ℤ) ^ (2 * t) ∣ phi (conjRoot 420 CB) γ) : False := by
  have hcase : Nat.gcd (8 * t) 272 = 8 ∨ Nat.gcd (8 * t) 272 = 136 := by
    have h8 : Nat.gcd (8 * t) 272 = 8 * Nat.gcd t 34 := by
      rw [show 272 = 8 * 34 by norm_num, Nat.gcd_mul_left]
    set g0 := Nat.gcd t 34 with hg0
    have hdvd_t : g0 ∣ t := Nat.gcd_dvd_left t 34
    have hdvd_m : g0 ∣ 34 := Nat.gcd_dvd_right t 34
    have hle : g0 ≤ 34 := Nat.le_of_dvd (by omega) hdvd_m
    rw [h8]
    interval_cases g0 <;> omega
  rcases hcase with h0 | h1
  · exact h2_gcd_nonprincipal_kill_core (y := 420) (A := 7) (B := 60) (d := 272) (g := 8)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) h0
        (ψ0 := ⟨8412359001005010254175905214993858308746262459205017738531175762383850503639221943681257094853561375568199345092141, -4633149698381739769278326666396669720240665642473239242008633226283139564985960061673604632004713166083959769480⟩) (Cd := 15473639257182303403739006401697241717181937675534006618580345250227843671602852115024439883740760321636508811558865845695985147521652853284563085839576479696896183657900330657979177763168300660454651891271286999595913749885862743) (Cg := 798960)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨3254753117536782681019752039768226739238410251066078566979301250996884432021344604503498585672688408599755302517670611480829190321507278055644227396294874665236041708584108480249561647371416660147254276572997516773404848847686196, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ ⟨2210519893883186200534143771671034531025991096504858088368620750032549095943264587860634269105822903090929830222695120813712163931664693326366155119939497099556597665414332951139882537595471522922093127324469571370844821412266076, by norm_num [root0, alphaBar, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
        (by norm_num [QuadElt.norm, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]) ⟨-974545042325650296649652612591131784779190631494770464370042215759148015945496579909794437897841602794049794699, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
        ⟨110730, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ ⟨114107, by norm_num [root0, alphaBar, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ np_420_7_8
  · exact h2_gcd_nonprincipal_kill_core (y := 420) (A := 7) (B := 60) (d := 272) (g := 136)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) h1
        (ψ0 := ⟨8412359001005010254175905214993858308746262459205017738531175762383850503639221943681257094853561375568199345092141, -4633149698381739769278326666396669720240665642473239242008633226283139564985960061673604632004713166083959769480⟩) (Cd := 15473639257182303403739006401697241717181937675534006618580345250227843671602852115024439883740760321636508811558865845695985147521652853284563085839576479696896183657900330657979177763168300660454651891271286999595913749885862743) (Cg := 1876204636298492354708261325481705695540979916280406637671001654798216720932474156048615964731003317762044191866549)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨3254753117536782681019752039768226739238410251066078566979301250996884432021344604503498585672688408599755302517670611480829190321507278055644227396294874665236041708584108480249561647371416660147254276572997516773404848847686196, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ ⟨2210519893883186200534143771671034531025991096504858088368620750032549095943264587860634269105822903090929830222695120813712163931664693326366155119939497099556597665414332951139882537595471522922093127324469571370844821412266076, by norm_num [root0, alphaBar, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
        (by norm_num [QuadElt.norm, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]) ⟨-974545042325650296649652612591131784779190631494770464370042215759148015945496579909794437897841602794049794699, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
        ⟨410418536774650312674636688540185130939486314447172754873960922052310858568164307003727657437763692893404244567742, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ ⟨268029233756927479244037332211672242220139988040058091095857379256888102990353450864087994961571902537434884552334, by norm_num [root0, alphaBar, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ np_420_7_136

theorem gcd20_420_7_pos {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((420 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (420 : ℤ) + 1) = 4 * (420 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (7 : ℤ) ^ (2 * t) ∣ polyA 420 CA) (hCAc : (7 : ℤ) ∣ CA - root0 420)
    (hCBp : (60 : ℤ) ^ (2 * t) ∣ polyA 420 CB) (hCBc : (60 : ℤ) ∣ CB - root0 420)
    (hA : (7 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 420 x))
    (hB : (60 : ℤ) ^ (2 * t) ∣ phi (conjRoot 420 CB) (gammaElt 420 x)) : False :=
  gcd20_420_7_core ht ht2520 hsol (Or.inl (gammaElt_y 420 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 420 x; have hy1 := gammaElt_y 420 x
       rw [show rOf 420 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

theorem gcd20_420_7_neg {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((420 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (420 : ℤ) + 1) = 4 * (420 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (7 : ℤ) ^ (2 * t) ∣ polyA 420 CA) (hCAc : (7 : ℤ) ∣ CA - root0 420)
    (hCBp : (60 : ℤ) ^ (2 * t) ∣ polyA 420 CB) (hCBc : (60 : ℤ) ∣ CB - root0 420)
    (hA : (7 : ℤ) ^ (2 * t) ∣ phi (conjRoot 420 CA) (gammaElt 420 x))
    (hB : (60 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 420 x)) : False :=
  gcd20_420_7_core ht ht2520 hsol (γ := QuadElt.conj (rOf 420) (gammaElt 420 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 420 x; have hy1 := gammaElt_y 420 x
       rw [show rOf 420 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 420 - conjRoot 420 CB = CB by dsimp [conjRoot]; ring]; exact hB)

private theorem np_812_4_8 :
    ¬ (modIdeal 812 (4 ^ 8) (pow_pos (by omega : 0 < 4) 8) 19655
      (by exact_mod_cast (⟨5902, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ : (4 : ℤ) ^ 8 ∣ polyA 812 19655))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 812) (KN := 4 ^ 8) (JN := 727) (CJ := 495)
    (by omega) (pow_pos (by omega : 0 < 4) 8) (by omega) (by norm_num)
    (by exact_mod_cast (⟨5902, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ : (4 : ℤ) ^ 8 ∣ polyA 812 19655))
    ⟨1016, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
    (μ := ⟨-6574, 3⟩) (τ2 := ⟨1949, -1⟩)
    (by norm_num [QuadElt.norm, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560])
    ⟨-7, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
    (by rw [show rOf 812 = 1 by decide, show sOf 812 = 494102 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨2, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩

private theorem np_812_4_184 :
    ¬ (modIdeal 812 (4 ^ 184) (pow_pos (by omega : 0 < 4) 184) 125692747410289494999327207176484412993342356736752669173340415887344328804032102432584929172302407748478979271
      (by exact_mod_cast (⟨26277378341311897821896950675047828697033307562149273089663475614491774501976110551715641787409082467422222512, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ : (4 : ℤ) ^ 184 ∣ polyA 812 125692747410289494999327207176484412993342356736752669173340415887344328804032102432584929172302407748478979271))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 812) (KN := 4 ^ 184) (JN := 811) (CJ := 406)
    (by omega) (pow_pos (by omega : 0 < 4) 184) (by omega) (by norm_num)
    (by exact_mod_cast (⟨26277378341311897821896950675047828697033307562149273089663475614491774501976110551715641787409082467422222512, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ : (4 : ℤ) ^ 184 ∣ polyA 812 125692747410289494999327207176484412993342356736752669173340415887344328804032102432584929172302407748478979271))
    ⟨812, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
    (μ := ⟨183980565805057193522734381957212656151637729986478535066, 958106540416022098297702628208487326940445540667470607⟩) (τ2 := ⟨-38463054032283431979166678128192952853986612335804392175, -200302154042471376084440070776874396228500012494576279⟩)
    (by norm_num [QuadElt.norm, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560])
    ⟨706500396071469994366956410616348348815608655360630828, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
    (by rw [show rOf 812 = 1 by decide, show sOf 812 = 494102 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨-147701268278084846694758750756601674134103104079657659, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩

theorem gcd20_812_4_core {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((812 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (812 : ℤ) + 1) = 4 * (812 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 812) (sOf 812) γ = ((812 : ℤ) - 1) * (812 : ℤ) ^ (2 * t))
    (hR : ((812 : ℤ) - 1) ∣ phi ((812 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (4 : ℤ) ^ (2 * t) ∣ polyA 812 CA) (hCAc : (4 : ℤ) ∣ CA - root0 812)
    (hCBp : (203 : ℤ) ^ (2 * t) ∣ polyA 812 CB) (hCBc : (203 : ℤ) ∣ CB - root0 812)
    (hA : (4 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (203 : ℤ) ^ (2 * t) ∣ phi (conjRoot 812 CB) γ) : False := by
  have hcase : Nat.gcd (8 * t) 368 = 8 ∨ Nat.gcd (8 * t) 368 = 184 := by
    have h8 : Nat.gcd (8 * t) 368 = 8 * Nat.gcd t 46 := by
      rw [show 368 = 8 * 46 by norm_num, Nat.gcd_mul_left]
    set g0 := Nat.gcd t 46 with hg0
    have hdvd_t : g0 ∣ t := Nat.gcd_dvd_left t 46
    have hdvd_m : g0 ∣ 46 := Nat.gcd_dvd_right t 46
    have hle : g0 ≤ 46 := Nat.le_of_dvd (by omega) hdvd_m
    rw [h8]
    interval_cases g0 <;> omega
  rcases hcase with h0 | h1
  · exact h2_gcd_nonprincipal_kill_core (y := 812) (A := 4) (B := 203) (d := 368) (g := 8)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) h0
        (ψ0 := ⟨517099362218137625117771267901400916940535753014588109599629479277400516691651777135597629099221225144864732879, 435837157777212385976932156900200356965224402256094541179661594412061404874777768623795768780239794127196743⟩) (Cd := 222186591469876968401355729782830629133288201262629124866797693221454585149634886120690445237349862786166406308711445952434349420419699747140897755576846462411037924101006751833700927314739260845471768055777493652388596935) (Cg := 19655)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨136571124223655874326214536056197713793509409002181187200853502053775824691152386422743933180483907115604680664890561277361129906663299133249448345369057749472699320005276061927541078517271320105711567681051915427870399722, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ ⟨55546647867469242100338932445707657283322050315657281216699423305363646287408721530172611309337465696541601577177861488108587355104924936785224438894211615602759481025251687958425231828684815211367942013944373413097149132, by norm_num [root0, alphaBar, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
        (by norm_num [QuadElt.norm, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]) ⟨267895421691756768224508872832298150353116795211373005106571386945337769698187509701366086906237681562288619, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
        ⟨5902, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ ⟨4812, by norm_num [root0, alphaBar, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ np_812_4_8
  · exact h2_gcd_nonprincipal_kill_core (y := 812) (A := 4) (B := 203) (d := 368) (g := 184)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) h1
        (ψ0 := ⟨517099362218137625117771267901400916940535753014588109599629479277400516691651777135597629099221225144864732879, 435837157777212385976932156900200356965224402256094541179661594412061404874777768623795768780239794127196743⟩) (Cd := 222186591469876968401355729782830629133288201262629124866797693221454585149634886120690445237349862786166406308711445952434349420419699747140897755576846462411037924101006751833700927314739260845471768055777493652388596935) (Cg := 125692747410289494999327207176484412993342356736752669173340415887344328804032102432584929172302407748478979271)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨136571124223655874326214536056197713793509409002181187200853502053775824691152386422743933180483907115604680664890561277361129906663299133249448345369057749472699320005276061927541078517271320105711567681051915427870399722, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ ⟨55546647867469242100338932445707657283322050315657281216699423305363646287408721530172611309337465696541601577177861488108587355104924936785224438894211615602759481025251687958425231828684815211367942013944373413097149132, by norm_num [root0, alphaBar, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
        (by norm_num [QuadElt.norm, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]) ⟨267895421691756768224508872832298150353116795211373005106571386945337769698187509701366086906237681562288619, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
        ⟨26277378341311897821896950675047828697033307562149273089663475614491774501976110551715641787409082467422222512, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ ⟨31423186852572373749831801794121103248335589184188167293335103971836082201008025608146232293075601937119744716, by norm_num [root0, alphaBar, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ np_812_4_184

theorem gcd20_812_4_pos {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((812 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (812 : ℤ) + 1) = 4 * (812 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (4 : ℤ) ^ (2 * t) ∣ polyA 812 CA) (hCAc : (4 : ℤ) ∣ CA - root0 812)
    (hCBp : (203 : ℤ) ^ (2 * t) ∣ polyA 812 CB) (hCBc : (203 : ℤ) ∣ CB - root0 812)
    (hA : (4 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 812 x))
    (hB : (203 : ℤ) ^ (2 * t) ∣ phi (conjRoot 812 CB) (gammaElt 812 x)) : False :=
  gcd20_812_4_core ht ht2520 hsol (Or.inl (gammaElt_y 812 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 812 x; have hy1 := gammaElt_y 812 x
       rw [show rOf 812 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

theorem gcd20_812_4_neg {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((812 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (812 : ℤ) + 1) = 4 * (812 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (4 : ℤ) ^ (2 * t) ∣ polyA 812 CA) (hCAc : (4 : ℤ) ∣ CA - root0 812)
    (hCBp : (203 : ℤ) ^ (2 * t) ∣ polyA 812 CB) (hCBc : (203 : ℤ) ∣ CB - root0 812)
    (hA : (4 : ℤ) ^ (2 * t) ∣ phi (conjRoot 812 CA) (gammaElt 812 x))
    (hB : (203 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 812 x)) : False :=
  gcd20_812_4_core ht ht2520 hsol (γ := QuadElt.conj (rOf 812) (gammaElt 812 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 812 x; have hy1 := gammaElt_y 812 x
       rw [show rOf 812 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 812 - conjRoot 812 CB = CB by dsimp [conjRoot]; ring]; exact hB)

private theorem np_812_7_8 :
    ¬ (modIdeal 812 (7 ^ 8) (pow_pos (by omega : 0 < 7) 8) 2532335
      (by exact_mod_cast (⟨1112392, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ : (7 : ℤ) ^ 8 ∣ polyA 812 2532335))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 812) (KN := 7 ^ 8) (JN := 727) (CJ := 233)
    (by omega) (pow_pos (by omega : 0 < 7) 8) (by omega) (by norm_num)
    (by exact_mod_cast (⟨1112392, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ : (7 : ℤ) ^ 8 ∣ polyA 812 2532335))
    ⟨754, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
    (μ := ⟨45185, -66⟩) (τ2 := ⟨-19843, 29⟩)
    (by norm_num [QuadElt.norm, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560])
    ⟨41, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
    (by rw [show rOf 812 = 1 by decide, show sOf 812 = 494102 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨-18, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩

private theorem np_812_7_184 :
    ¬ (modIdeal 812 (7 ^ 184) (pow_pos (by omega : 0 < 7) 184) 264767333661755967561874515884458166921279730772305909949687005113389065655940526029745695638002765098980402770857355975284250610361161187093649294205805275
      (by exact_mod_cast (⟨222684219134133366325844191729663622286648783328719186192432728601223258706456689144771367135991003090071208091300544106355142118391733913746176084254133652, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ : (7 : ℤ) ^ 184 ∣ polyA 812 264767333661755967561874515884458166921279730772305909949687005113389065655940526029745695638002765098980402770857355975284250610361161187093649294205805275))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 812) (KN := 7 ^ 184) (JN := 811) (CJ := 406)
    (by omega) (pow_pos (by omega : 0 < 7) 184) (by omega) (by norm_num)
    (by exact_mod_cast (⟨222684219134133366325844191729663622286648783328719186192432728601223258706456689144771367135991003090071208091300544106355142118391733913746176084254133652, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ : (7 : ℤ) ^ 184 ∣ polyA 812 264767333661755967561874515884458166921279730772305909949687005113389065655940526029745695638002765098980402770857355975284250610361161187093649294205805275))
    ⟨812, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
    (μ := ⟨1849041557730418974841880660592239585947866661617300393360608905783066489306901, 22576583014709437825050083531944414539458252372838822477782751316013621604210⟩) (τ2 := ⟨-1555147947200236730370559395396011802136755011718885460501892895744697251944195, -18988176108500405149989687552079673870785742599999655706075807284674196191039⟩)
    (by norm_num [QuadElt.norm, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560])
    ⟨13582163084713256142801744234971235374806309648569497311147232971744262466851, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
    (by rw [show rOf 812 = 1 by decide, show sOf 812 = 494102 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨-11423363066894452800575058620888235997134114065744445964449655552801998650439, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩

theorem gcd20_812_7_core {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((812 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (812 : ℤ) + 1) = 4 * (812 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 812) (sOf 812) γ = ((812 : ℤ) - 1) * (812 : ℤ) ^ (2 * t))
    (hR : ((812 : ℤ) - 1) ∣ phi ((812 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (7 : ℤ) ^ (2 * t) ∣ polyA 812 CA) (hCAc : (7 : ℤ) ∣ CA - root0 812)
    (hCBp : (116 : ℤ) ^ (2 * t) ∣ polyA 812 CB) (hCBc : (116 : ℤ) ∣ CB - root0 812)
    (hA : (7 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (116 : ℤ) ^ (2 * t) ∣ phi (conjRoot 812 CB) γ) : False := by
  have hcase : Nat.gcd (8 * t) 368 = 8 ∨ Nat.gcd (8 * t) 368 = 184 := by
    have h8 : Nat.gcd (8 * t) 368 = 8 * Nat.gcd t 46 := by
      rw [show 368 = 8 * 46 by norm_num, Nat.gcd_mul_left]
    set g0 := Nat.gcd t 46 with hg0
    have hdvd_t : g0 ∣ t := Nat.gcd_dvd_left t 46
    have hdvd_m : g0 ∣ 46 := Nat.gcd_dvd_right t 46
    have hle : g0 ≤ 46 := Nat.le_of_dvd (by omega) hdvd_m
    rw [h8]
    interval_cases g0 <;> omega
  rcases hcase with h0 | h1
  · exact h2_gcd_nonprincipal_kill_core (y := 812) (A := 7) (B := 116) (d := 368) (g := 8)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) h0
        (ψ0 := ⟨-306216859255006090523129886836498777584425582322933930382775603089869849785791065268845053330628258562713869798920338800775575465988574270463905218724924789, -103575564182634995767474105139570736628335205945122508036547201015837044788499387668871479542143617642443829019123055999463862430180575336334351244361320⟩) (Cd := 15767269898449044434671264032317933642874315849729410029500651291954669099409744548349206473563360664276077913875246638411457392837403948985671032442008922718950678544825468990949629380212948116539474164391037921259715623017666576434524227454216565104009402627031004032258486507627700148066168731008708728369465) (Cg := 2532335)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨2508616522396368492649457946893079439574950086420203768342989915804983565303261374332770268370914329227210569492730750541134979508477904009915083261332466973467766561964919236091035870276565228975119466673336097316495977564388023700511220249620818767302380195725958963986530827715868424062040228870412129541262, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ ⟨2252467128349863490667323433188276234696330835675630004214378755993524157058534935478458067651908666325153987696463805487351056119629135569381576063144131816992954077832209855849947054316135445219924880627291131608530803288238082347789175350602366443429914661004429147465498072518242878295166961572672675481294, by norm_num [root0, alphaBar, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
        (by norm_num [QuadElt.norm, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]) ⟨-16479160520404493859088488620559717341273754952038607020775580605811107773091257470131886928829214382497794451061866252058874968000405603343411505487389, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
        ⟨1112392, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ ⟨361704, by norm_num [root0, alphaBar, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ np_812_7_8
  · exact h2_gcd_nonprincipal_kill_core (y := 812) (A := 7) (B := 116) (d := 368) (g := 184)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) h1
        (ψ0 := ⟨-306216859255006090523129886836498777584425582322933930382775603089869849785791065268845053330628258562713869798920338800775575465988574270463905218724924789, -103575564182634995767474105139570736628335205945122508036547201015837044788499387668871479542143617642443829019123055999463862430180575336334351244361320⟩) (Cd := 15767269898449044434671264032317933642874315849729410029500651291954669099409744548349206473563360664276077913875246638411457392837403948985671032442008922718950678544825468990949629380212948116539474164391037921259715623017666576434524227454216565104009402627031004032258486507627700148066168731008708728369465) (Cg := 264767333661755967561874515884458166921279730772305909949687005113389065655940526029745695638002765098980402770857355975284250610361161187093649294205805275)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨2508616522396368492649457946893079439574950086420203768342989915804983565303261374332770268370914329227210569492730750541134979508477904009915083261332466973467766561964919236091035870276565228975119466673336097316495977564388023700511220249620818767302380195725958963986530827715868424062040228870412129541262, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ ⟨2252467128349863490667323433188276234696330835675630004214378755993524157058534935478458067651908666325153987696463805487351056119629135569381576063144131816992954077832209855849947054316135445219924880627291131608530803288238082347789175350602366443429914661004429147465498072518242878295166961572672675481294, by norm_num [root0, alphaBar, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
        (by norm_num [QuadElt.norm, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]) ⟨-16479160520404493859088488620559717341273754952038607020775580605811107773091257470131886928829214382497794451061866252058874968000405603343411505487389, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
        ⟨222684219134133366325844191729663622286648783328719186192432728601223258706456689144771367135991003090071208091300544106355142118391733913746176084254133652, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ ⟨37823904808822281080267787983494023845897104396043701421383857873341295093705789432820813662571823585568628967265336567897750087194451598156235613457972124, by norm_num [root0, alphaBar, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ np_812_7_184

theorem gcd20_812_7_pos {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((812 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (812 : ℤ) + 1) = 4 * (812 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (7 : ℤ) ^ (2 * t) ∣ polyA 812 CA) (hCAc : (7 : ℤ) ∣ CA - root0 812)
    (hCBp : (116 : ℤ) ^ (2 * t) ∣ polyA 812 CB) (hCBc : (116 : ℤ) ∣ CB - root0 812)
    (hA : (7 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 812 x))
    (hB : (116 : ℤ) ^ (2 * t) ∣ phi (conjRoot 812 CB) (gammaElt 812 x)) : False :=
  gcd20_812_7_core ht ht2520 hsol (Or.inl (gammaElt_y 812 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 812 x; have hy1 := gammaElt_y 812 x
       rw [show rOf 812 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

theorem gcd20_812_7_neg {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((812 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (812 : ℤ) + 1) = 4 * (812 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (7 : ℤ) ^ (2 * t) ∣ polyA 812 CA) (hCAc : (7 : ℤ) ∣ CA - root0 812)
    (hCBp : (116 : ℤ) ^ (2 * t) ∣ polyA 812 CB) (hCBc : (116 : ℤ) ∣ CB - root0 812)
    (hA : (7 : ℤ) ^ (2 * t) ∣ phi (conjRoot 812 CA) (gammaElt 812 x))
    (hB : (116 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 812 x)) : False :=
  gcd20_812_7_core ht ht2520 hsol (γ := QuadElt.conj (rOf 812) (gammaElt 812 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 812 x; have hy1 := gammaElt_y 812 x
       rw [show rOf 812 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 812 - conjRoot 812 CB = CB by dsimp [conjRoot]; ring]; exact hB)

private theorem np_1260_4_8 :
    ¬ (modIdeal 1260 (4 ^ 8) (pow_pos (by omega : 0 < 4) 8) 38823
      (by exact_mod_cast (⟨23016, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ : (4 : ℤ) ^ 8 ∣ polyA 1260 38823))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 1260) (KN := 4 ^ 8) (JN := 549) (CJ := 280)
    (by omega) (pow_pos (by omega : 0 < 4) 8) (by omega) (by norm_num)
    (by exact_mod_cast (⟨23016, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ : (4 : ℤ) ^ 8 ∣ polyA 1260 38823))
    ⟨2310, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
    (μ := ⟨-2498, 5⟩) (τ2 := ⟨1389, -3⟩)
    (by norm_num [QuadElt.norm, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560])
    ⟨-2, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
    (by rw [show rOf 1260 = 1 by decide, show sOf 1260 = 1190070 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨1, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩

theorem gcd20_1260_4_core {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1260 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1260 : ℤ) + 1) = 4 * (1260 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 1260) (sOf 1260) γ = ((1260 : ℤ) - 1) * (1260 : ℤ) ^ (2 * t))
    (hR : ((1260 : ℤ) - 1) ∣ phi ((1260 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (4 : ℤ) ^ (2 * t) ∣ polyA 1260 CA) (hCAc : (4 : ℤ) ∣ CA - root0 1260)
    (hCBp : (315 : ℤ) ^ (2 * t) ∣ polyA 1260 CB) (hCBc : (315 : ℤ) ∣ CB - root0 1260)
    (hA : (4 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (315 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1260 CB) γ) : False := by
  have hcase : Nat.gcd (8 * t) 960 = 8 := by
    have h8 : Nat.gcd (8 * t) 960 = 8 * Nat.gcd t 120 := by
      rw [show 960 = 8 * 120 by norm_num, Nat.gcd_mul_left]
    set g0 := Nat.gcd t 120 with hg0
    have hdvd_t : g0 ∣ t := Nat.gcd_dvd_left t 120
    have hdvd_m : g0 ∣ 120 := Nat.gcd_dvd_right t 120
    have hle : g0 ≤ 120 := Nat.le_of_dvd (by omega) hdvd_m
    rw [h8]
    interval_cases g0 <;> omega
  exact h2_gcd_nonprincipal_kill_core (y := 1260) (A := 4) (B := 315) (d := 960) (g := 8)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hcase
        (ψ0 := ⟨9722305780774841783978711988984741716743750194509682662977415161088621555874710172361860802194811637058892825659540538838324721532037688199222928338460913176965052335598237558236921395120265281752399285405073661924408443483975703938135734025783049154567562470871730589502200103442132346191, 609424906411823227751934426049162332663597878483727318935039939566088948922360526310179407365070524584798352213313543328625154229888826529929243088977450271245421103326500179048396791726021891333464117966449222876207096746640394847223312425419157035545249830953406609984294292584056295⟩) (Cd := 92793557726454959516936293405935671645606989880785872528764663698125571030362583692778699561158568027790820426941310517508117030417573322348511783501000140034144910720893931606005338716540426723098136765753178313078123437066871826533576191701925878969020933713018556759702561322520764646975461957923447434440672782011763509620921355126056912911335354515692209085928804522776186105947615117331191452430616425191697422775175484329591702275866322844485544918891761918019939595391364582809010595534901776564188246497051942997662898278357695441145427302933539295611469994772169004967) (Cg := 38823)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨90665900038811985395152110581824169185090589434058424068442354357399875016084668364540818740817798327869999101704969081623091179772159512481314330143222273103667081308847868175295339362597945728286104115930242858272125970943541321035436575746994942524392333582374044502836948842209591013494099928318582221597192016965691138254632842972489200502744592764181675153982798127630594960557874109295727084769566310036294243328031401333106615342584483147539093091789993830046673302901734192771832593920207366795091382508907229667721613687071330766908497243465090626460973394140113398667, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ ⟨23198389431613739879234073351483917911401747470196468132191165924531392757590645923194674890289642006947705106735327629377029257604393330587127945875250035008536227680223482901501334679135106680774534191438294578269530859266717956633394047925481469742255233428254639189925640330630191161743865489480861858610168195502940877405230338781514228227833838628923052271482201130694046526486903779332797863107654106297924355693793871082397925568966580711121386229722940479504984898847841145702252648883725444141047061624262985749415724569589423860286356825733384823902867498693042251084, by norm_num [root0, alphaBar, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
        (by norm_num [QuadElt.norm, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]) ⟨595451440807771404062253734845435452916897329454827274552217839581883244600368233940453806045613188962105103196942352710388153484334997853421430630478700451040930937486986776811161838351318354768027316490554644300587249541410744292619327235269832228650240745603925520542725618393953006, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
        ⟨23016, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ ⟨9548, by norm_num [root0, alphaBar, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ np_1260_4_8

theorem gcd20_1260_4_pos {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1260 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1260 : ℤ) + 1) = 4 * (1260 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (4 : ℤ) ^ (2 * t) ∣ polyA 1260 CA) (hCAc : (4 : ℤ) ∣ CA - root0 1260)
    (hCBp : (315 : ℤ) ^ (2 * t) ∣ polyA 1260 CB) (hCBc : (315 : ℤ) ∣ CB - root0 1260)
    (hA : (4 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 1260 x))
    (hB : (315 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1260 CB) (gammaElt 1260 x)) : False :=
  gcd20_1260_4_core ht ht2520 hsol (Or.inl (gammaElt_y 1260 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1260 x; have hy1 := gammaElt_y 1260 x
       rw [show rOf 1260 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

theorem gcd20_1260_4_neg {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1260 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1260 : ℤ) + 1) = 4 * (1260 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (4 : ℤ) ^ (2 * t) ∣ polyA 1260 CA) (hCAc : (4 : ℤ) ∣ CA - root0 1260)
    (hCBp : (315 : ℤ) ^ (2 * t) ∣ polyA 1260 CB) (hCBc : (315 : ℤ) ∣ CB - root0 1260)
    (hA : (4 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1260 CA) (gammaElt 1260 x))
    (hB : (315 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 1260 x)) : False :=
  gcd20_1260_4_core ht ht2520 hsol (γ := QuadElt.conj (rOf 1260) (gammaElt 1260 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1260 x; have hy1 := gammaElt_y 1260 x
       rw [show rOf 1260 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 1260 - conjRoot 1260 CB = CB by dsimp [conjRoot]; ring]; exact hB)

private theorem np_1260_5_8 :
    ¬ (modIdeal 1260 (5 ^ 8) (pow_pos (by omega : 0 < 5) 8) 325281
      (by exact_mod_cast (⟨270870, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ : (5 : ℤ) ^ 8 ∣ polyA 1260 325281))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 1260) (KN := 5 ^ 8) (JN := 115) (CJ := 30)
    (by omega) (pow_pos (by omega : 0 < 5) 8) (by omega) (by norm_num)
    (by exact_mod_cast (⟨270870, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ : (5 : ℤ) ^ 8 ∣ polyA 1260 325281))
    ⟨10356, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
    (μ := ⟨1445, -6⟩) (τ2 := ⟨-1185, 5⟩)
    (by norm_num [QuadElt.norm, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560])
    ⟨11, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
    (by rw [show rOf 1260 = 1 by decide, show sOf 1260 = 1190070 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨-9, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩

theorem gcd20_1260_5_core {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1260 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1260 : ℤ) + 1) = 4 * (1260 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 1260) (sOf 1260) γ = ((1260 : ℤ) - 1) * (1260 : ℤ) ^ (2 * t))
    (hR : ((1260 : ℤ) - 1) ∣ phi ((1260 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (5 : ℤ) ^ (2 * t) ∣ polyA 1260 CA) (hCAc : (5 : ℤ) ∣ CA - root0 1260)
    (hCBp : (252 : ℤ) ^ (2 * t) ∣ polyA 1260 CB) (hCBc : (252 : ℤ) ∣ CB - root0 1260)
    (hA : (5 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (252 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1260 CB) γ) : False := by
  have hcase : Nat.gcd (8 * t) 320 = 8 := by
    have h8 : Nat.gcd (8 * t) 320 = 8 * Nat.gcd t 40 := by
      rw [show 320 = 8 * 40 by norm_num, Nat.gcd_mul_left]
    set g0 := Nat.gcd t 40 with hg0
    have hdvd_t : g0 ∣ t := Nat.gcd_dvd_left t 40
    have hdvd_m : g0 ∣ 40 := Nat.gcd_dvd_right t 40
    have hle : g0 ≤ 40 := Nat.le_of_dvd (by omega) hdvd_m
    rw [h8]
    interval_cases g0 <;> omega
  exact h2_gcd_nonprincipal_kill_core (y := 1260) (A := 5) (B := 252) (d := 320) (g := 8)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hcase
        (ψ0 := ⟨52054442444919438106347104965648918657316678174907814975949969027717709852089650068162365470726588905645944701, 6271917791627106574373520305465456988140921479610915334285517212705873560707490121444368551352836726208633304⟩) (Cd := 4498129231228140984348395761740067792231584849031375109842477754426647225619814058811163012803227119947118745883994048985416165573618994206948925931267852076280607434133039942298391708439471470607687533827154618484357747156) (Cg := 325281)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨432177815122790929588608098696484090764069015347890639654246323086159800301350651212099998252681604681356735600222057292387614114885545737184844906468925320579201230780369955484536573274809475590029909935826425461655644274, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ ⟨899625846245628196869679152348013558446316969806275021968495550885329445123962811762232602560645423989423749176798809797083233114723798841389785186253570415256121486826607988459678341687894294121537506765430923696871549305, by norm_num [root0, alphaBar, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
        (by norm_num [QuadElt.norm, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]) ⟨602602457260900451050611784453026519152678573191571284580732180553987590720842810425563204431911504048004957, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
        ⟨270870, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ ⟨64930, by norm_num [root0, alphaBar, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ np_1260_5_8

theorem gcd20_1260_5_pos {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1260 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1260 : ℤ) + 1) = 4 * (1260 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (5 : ℤ) ^ (2 * t) ∣ polyA 1260 CA) (hCAc : (5 : ℤ) ∣ CA - root0 1260)
    (hCBp : (252 : ℤ) ^ (2 * t) ∣ polyA 1260 CB) (hCBc : (252 : ℤ) ∣ CB - root0 1260)
    (hA : (5 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 1260 x))
    (hB : (252 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1260 CB) (gammaElt 1260 x)) : False :=
  gcd20_1260_5_core ht ht2520 hsol (Or.inl (gammaElt_y 1260 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1260 x; have hy1 := gammaElt_y 1260 x
       rw [show rOf 1260 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

theorem gcd20_1260_5_neg {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1260 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1260 : ℤ) + 1) = 4 * (1260 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (5 : ℤ) ^ (2 * t) ∣ polyA 1260 CA) (hCAc : (5 : ℤ) ∣ CA - root0 1260)
    (hCBp : (252 : ℤ) ^ (2 * t) ∣ polyA 1260 CB) (hCBc : (252 : ℤ) ∣ CB - root0 1260)
    (hA : (5 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1260 CA) (gammaElt 1260 x))
    (hB : (252 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 1260 x)) : False :=
  gcd20_1260_5_core ht ht2520 hsol (γ := QuadElt.conj (rOf 1260) (gammaElt 1260 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1260 x; have hy1 := gammaElt_y 1260 x
       rw [show rOf 1260 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 1260 - conjRoot 1260 CB = CB by dsimp [conjRoot]; ring]; exact hB)

private theorem np_1260_7_8 :
    ¬ (modIdeal 1260 (7 ^ 8) (pow_pos (by omega : 0 < 7) 8) 964951
      (by exact_mod_cast (⟨161520, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ : (7 : ℤ) ^ 8 ∣ polyA 1260 964951))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 1260) (KN := 7 ^ 8) (JN := 115) (CJ := 86)
    (by omega) (pow_pos (by omega : 0 < 7) 8) (by omega) (by norm_num)
    (by exact_mod_cast (⟨161520, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ : (7 : ℤ) ^ 8 ∣ polyA 1260 964951))
    ⟨10412, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
    (μ := ⟨24899, 6⟩) (τ2 := ⟨-4169, -1⟩)
    (by norm_num [QuadElt.norm, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560])
    ⟨221, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
    (by rw [show rOf 1260 = 1 by decide, show sOf 1260 = 1190070 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨-37, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩

theorem gcd20_1260_7_core {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1260 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1260 : ℤ) + 1) = 4 * (1260 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 1260) (sOf 1260) γ = ((1260 : ℤ) - 1) * (1260 : ℤ) ^ (2 * t))
    (hR : ((1260 : ℤ) - 1) ∣ phi ((1260 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (7 : ℤ) ^ (2 * t) ∣ polyA 1260 CA) (hCAc : (7 : ℤ) ∣ CA - root0 1260)
    (hCBp : (180 : ℤ) ^ (2 * t) ∣ polyA 1260 CB) (hCBc : (180 : ℤ) ∣ CB - root0 1260)
    (hA : (7 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (180 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1260 CB) γ) : False := by
  have hcase : Nat.gcd (8 * t) 320 = 8 := by
    have h8 : Nat.gcd (8 * t) 320 = 8 * Nat.gcd t 40 := by
      rw [show 320 = 8 * 40 by norm_num, Nat.gcd_mul_left]
    set g0 := Nat.gcd t 40 with hg0
    have hdvd_t : g0 ∣ t := Nat.gcd_dvd_left t 40
    have hdvd_m : g0 ∣ 40 := Nat.gcd_dvd_right t 40
    have hle : g0 ≤ 40 := Nat.le_of_dvd (by omega) hdvd_m
    rw [h8]
    interval_cases g0 <;> omega
  exact h2_gcd_nonprincipal_kill_core (y := 1260) (A := 7) (B := 180) (d := 320) (g := 8)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hcase
        (ψ0 := ⟨159067996499430552206977055157128562729997752625791158007117953411184468556502890367534547666528365862203775511774101470633295842299979, 1499119573539801966666096985778162975809728531931198668975300870891276467846526190708711127850078296327871341304590632952384156927640⟩) (Cd := 1641899770802183010316887652385370733483699149305132690530151940813278818150728130044218316878054564707829664351570983700010470067179803989458527706184621012160307476139402013627321553701656473838661026951999253336328228258470755886390676067515033992592577465076968067341) (Cg := 964951)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨998436570608724576885449640708488088211546717765128423353481485555118482429966787615504093061988778405182936211171314803344938139657029212807346189538747237442718606192439889593749048333066134014356241672860372634831652015633595095451499322607743530024193304368030013010, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ ⟨234557110114597572902412521769338676211957021329304670075735991544754116878675447149174045268293509243975666335938711957144352866739971998494075386597803001737186782305628859089617364814522353405523003850285607619475461179781536555198668009645004856084653923582424009530, by norm_num [root0, alphaBar, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
        (by norm_num [QuadElt.norm, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]) ⟨911612165708637483304727931344303851795038097321443763710792859793636966233636232939045293517651680439500760653048645274977730057219, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
        ⟨161520, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ ⟨137760, by norm_num [root0, alphaBar, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ np_1260_7_8

theorem gcd20_1260_7_pos {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1260 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1260 : ℤ) + 1) = 4 * (1260 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (7 : ℤ) ^ (2 * t) ∣ polyA 1260 CA) (hCAc : (7 : ℤ) ∣ CA - root0 1260)
    (hCBp : (180 : ℤ) ^ (2 * t) ∣ polyA 1260 CB) (hCBc : (180 : ℤ) ∣ CB - root0 1260)
    (hA : (7 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 1260 x))
    (hB : (180 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1260 CB) (gammaElt 1260 x)) : False :=
  gcd20_1260_7_core ht ht2520 hsol (Or.inl (gammaElt_y 1260 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1260 x; have hy1 := gammaElt_y 1260 x
       rw [show rOf 1260 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

theorem gcd20_1260_7_neg {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1260 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1260 : ℤ) + 1) = 4 * (1260 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (7 : ℤ) ^ (2 * t) ∣ polyA 1260 CA) (hCAc : (7 : ℤ) ∣ CA - root0 1260)
    (hCBp : (180 : ℤ) ^ (2 * t) ∣ polyA 1260 CB) (hCBc : (180 : ℤ) ∣ CB - root0 1260)
    (hA : (7 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1260 CA) (gammaElt 1260 x))
    (hB : (180 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 1260 x)) : False :=
  gcd20_1260_7_core ht ht2520 hsol (γ := QuadElt.conj (rOf 1260) (gammaElt 1260 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1260 x; have hy1 := gammaElt_y 1260 x
       rw [show rOf 1260 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 1260 - conjRoot 1260 CB = CB by dsimp [conjRoot]; ring]; exact hB)

private theorem np_1260_9_8 :
    ¬ (modIdeal 1260 (9 ^ 8) (pow_pos (by omega : 0 < 9) 8) 36597322
      (by exact_mod_cast (⟨31114192, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ : (9 : ℤ) ^ 8 ∣ polyA 1260 36597322))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 1260) (KN := 9 ^ 8) (JN := 549) (CJ := 270)
    (by omega) (pow_pos (by omega : 0 < 9) 8) (by omega) (by norm_num)
    (by exact_mod_cast (⟨31114192, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ : (9 : ℤ) ^ 8 ∣ polyA 1260 36597322))
    ⟨2300, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
    (μ := ⟨152163, 20⟩) (τ2 := ⟨-129366, -17⟩)
    (by norm_num [QuadElt.norm, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560])
    ⟨287, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
    (by rw [show rOf 1260 = 1 by decide, show sOf 1260 = 1190070 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨-244, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩

theorem gcd20_1260_9_core {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1260 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1260 : ℤ) + 1) = 4 * (1260 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 1260) (sOf 1260) γ = ((1260 : ℤ) - 1) * (1260 : ℤ) ^ (2 * t))
    (hR : ((1260 : ℤ) - 1) ∣ phi ((1260 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (9 : ℤ) ^ (2 * t) ∣ polyA 1260 CA) (hCAc : (9 : ℤ) ∣ CA - root0 1260)
    (hCBp : (140 : ℤ) ^ (2 * t) ∣ polyA 1260 CB) (hCBc : (140 : ℤ) ∣ CB - root0 1260)
    (hA : (9 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (140 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1260 CB) γ) : False := by
  have hcase : Nat.gcd (8 * t) 960 = 8 := by
    have h8 : Nat.gcd (8 * t) 960 = 8 * Nat.gcd t 120 := by
      rw [show 960 = 8 * 120 by norm_num, Nat.gcd_mul_left]
    set g0 := Nat.gcd t 120 with hg0
    have hdvd_t : g0 ∣ t := Nat.gcd_dvd_left t 120
    have hdvd_m : g0 ∣ 120 := Nat.gcd_dvd_right t 120
    have hle : g0 ≤ 120 := Nat.le_of_dvd (by omega) hdvd_m
    rw [h8]
    interval_cases g0 <;> omega
  exact h2_gcd_nonprincipal_kill_core (y := 1260) (A := 9) (B := 140) (d := 960) (g := 8)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hcase
        (ψ0 := ⟨97021361044503620223046054608151225821516574424376572883410757168682911363414622199476778648520253774598652144089247071789564987492705958371820994462820973277551865864347402743990789176019649774732378745269451254087212506823168307599653675769682027974144465664284213469699924915377639709309659303643199562506979733993424638253284657280168601060456452202297196180189151365715245151714511544164751671158617697572625591918860544227402254878739603211895491763261, 44979597033042848641190978031864607363385595882366926382180666885556774425846196840578141578320470006615976893099831946168192008162105700747609006561426064841661311924578264708891459044755524034176644062431042544975372391966318119674554483313519977047736451154320929626232879609571619609752700923592035496085041439142366842495204477553411942169106645473548711666838583616465443579472937834704498122335488646398751781311482695193841058505106189465297755480⟩) (Cd := 4522246680310610920597226009910294971628362931038066651579941353765389732237268377089057472261852612728792620103373684249932893292308593126581809550631454749947189222883767085635815754881211209364848972326878492859972871031616701708828487639944241773410598484796413823028021626795997137405714366825431738123865751146349392743036240671107438376210763192713403742601895694346912727921444785520447533164941311151297815942094525798352654645182525336420604534390519422392086646840489294226508371384385838888711639821046393082137707834959368605533062926210324249697505891507910875573921841513715237930562961093204201103128429929407656527576683269851319666342712566899999979875755800062720310389382151840477489905529298191327115785910688977951324400638513234275531548346010886723642055334352521403203922095542417287209868316928113135764668334692100582460305086863726031119181208455964025440584641653949639826369089172780164) (Cg := 36597322)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨1729415852232783491058927795749237244342087987968262717174540041150392834811022770777819189084803230207978286691631182749853048479332223798657001337567320647704375838919984018101374887707472919591631619611521732556446299481295448163524558290259245607785206281203243498091255122819256050027860329565437308545585911601538038577115298603929800896288669806003239192981853230569093784211493749270307290198314911546871402173386374313775268265424352685583703215542627063099926482911971731168913137061474023388112238157583967412784306064841553052293608196149558744420720289675592156282919143821844000640742489207951067358105955840853364440222930540209385964543925239192077273039204652531308983561397730060668446072670869901572975761755685893801449407351070046929634656889779437732999479534777665646094207253850628719535590558468856356937853376838339887437310069722226891041001928459200763502319617696817265058923073541672002, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ ⟨502471853367845657844136223323366107958706992337562961286660150418376636915252041898784163584650290303199180011485964916659210365812065902953534394514606083327465469209307453959535083875690134373872108036319832539996985670179633523203165293327137974823399831644045980336446847421777459711746040758381304235985083460705488082559582296789715375134529243634822638066877299371879191991271642835605281462771256794588646215788280644261406071686947259602289392710057713599120738537832143802945374598265093209856848869005154786904189759439929845059229214023369361077500654611990097285991315723746137547840329010356022344792047769934184058619631474427924407371412507433333331097306200006968923376598016871164165545058810910147457309545632108661258266737612581586170172038445654080404672814928057933689324677282490809689985368547568126196074259410233398051145009651525114568797912050662669493398293517105515536263232130308837, by norm_num [root0, alphaBar, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
        (by norm_num [QuadElt.norm, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]) ⟨17201279283297317311636098316158664630998685192754672469689472622279237681377871098987308494155905576669441667304816652065192241548427926588880738753622147568066713173101102605019814023480204534102776971906670424959576856097690705370816108402142643439244862285762965247178612157242813883764525016189428278178924145048776175516911524830356460063108343896498362993286729668802458045057709439642571453598562013122853511915176166333542434102965026146480967581, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
        ⟨31114192, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ ⟨4066299, by norm_num [root0, alphaBar, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ np_1260_9_8

theorem gcd20_1260_9_pos {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1260 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1260 : ℤ) + 1) = 4 * (1260 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (9 : ℤ) ^ (2 * t) ∣ polyA 1260 CA) (hCAc : (9 : ℤ) ∣ CA - root0 1260)
    (hCBp : (140 : ℤ) ^ (2 * t) ∣ polyA 1260 CB) (hCBc : (140 : ℤ) ∣ CB - root0 1260)
    (hA : (9 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 1260 x))
    (hB : (140 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1260 CB) (gammaElt 1260 x)) : False :=
  gcd20_1260_9_core ht ht2520 hsol (Or.inl (gammaElt_y 1260 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1260 x; have hy1 := gammaElt_y 1260 x
       rw [show rOf 1260 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

theorem gcd20_1260_9_neg {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1260 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1260 : ℤ) + 1) = 4 * (1260 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (9 : ℤ) ^ (2 * t) ∣ polyA 1260 CA) (hCAc : (9 : ℤ) ∣ CA - root0 1260)
    (hCBp : (140 : ℤ) ^ (2 * t) ∣ polyA 1260 CB) (hCBc : (140 : ℤ) ∣ CB - root0 1260)
    (hA : (9 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1260 CA) (gammaElt 1260 x))
    (hB : (140 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 1260 x)) : False :=
  gcd20_1260_9_core ht ht2520 hsol (γ := QuadElt.conj (rOf 1260) (gammaElt 1260 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1260 x; have hy1 := gammaElt_y 1260 x
       rw [show rOf 1260 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 1260 - conjRoot 1260 CB = CB by dsimp [conjRoot]; ring]; exact hB)

private theorem np_1260_20_8 :
    ¬ (modIdeal 1260 (20 ^ 8) (pow_pos (by omega : 0 < 20) 8) 2177669031
      (by exact_mod_cast (⟨185243844, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ : (20 : ℤ) ^ 8 ∣ polyA 1260 2177669031))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 1260) (KN := 20 ^ 8) (JN := 500) (CJ := 470)
    (by omega) (pow_pos (by omega : 0 < 20) 8) (by omega) (by norm_num)
    (by exact_mod_cast (⟨185243844, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ : (20 : ℤ) ^ 8 ∣ polyA 1260 2177669031))
    ⟨2821, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
    (μ := ⟨-2776930, 2069⟩) (τ2 := ⟨236220, -176⟩)
    (by norm_num [QuadElt.norm, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560])
    ⟨-3609, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
    (by rw [show rOf 1260 = 1 by decide, show sOf 1260 = 1190070 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨307, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩

theorem gcd20_1260_20_core {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1260 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1260 : ℤ) + 1) = 4 * (1260 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 1260) (sOf 1260) γ = ((1260 : ℤ) - 1) * (1260 : ℤ) ^ (2 * t))
    (hR : ((1260 : ℤ) - 1) ∣ phi ((1260 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (20 : ℤ) ^ (2 * t) ∣ polyA 1260 CA) (hCAc : (20 : ℤ) ∣ CA - root0 1260)
    (hCBp : (63 : ℤ) ^ (2 * t) ∣ polyA 1260 CB) (hCBc : (63 : ℤ) ∣ CB - root0 1260)
    (hA : (20 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (63 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1260 CB) γ) : False := by
  have hcase : Nat.gcd (8 * t) 480 = 8 := by
    have h8 : Nat.gcd (8 * t) 480 = 8 * Nat.gcd t 60 := by
      rw [show 480 = 8 * 60 by norm_num, Nat.gcd_mul_left]
    set g0 := Nat.gcd t 60 with hg0
    have hdvd_t : g0 ∣ t := Nat.gcd_dvd_left t 60
    have hdvd_m : g0 ∣ 60 := Nat.gcd_dvd_right t 60
    have hle : g0 ≤ 60 := Nat.le_of_dvd (by omega) hdvd_m
    rw [h8]
    interval_cases g0 <;> omega
  exact h2_gcd_nonprincipal_kill_core (y := 1260) (A := 20) (B := 63) (d := 480) (g := 8)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hcase
        (ψ0 := ⟨-1277135943639915458304994950454980716283814609185794811673490532737565237766854730621001923384871465268175359569992528780883989920158377506077355829083163666863678933158724795597776818199505051840534783816955783895316195690659305501404460220512251928066079340116241891562972653338852908192945215818118667492921289, 1119729338844133851908416502433224404470212292007019986864311851164621746353675759745571746844270059174339103399173242620198575781460806867579500134578550227033508834337001083938828990316382412563504216646256363347325762606983433710357226798457601276148946228814989508755296247106935143813098226488925633448719⟩) (Cd := 1766529516092503206137039515541585180601870140641981699263070354166996574781431937349342399431794590918509975040760239135359565737270149358028172723633912058279594428161626952977456263625649426056559100792458571418216146781464325143203871717118208947368977302584329676758779234876620232328566915976496845397035613295287591314185376472151747631244851966204462407510085887082180252310362486013353414836327125617353945934269617855764492409084735610029638816631223074745025497021271086638995861030159268807585338427369138975069243700489502991888128506284852353371545400584701512736161628215567560884816858615720300656539777669031) (Cg := 2177669031)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨999640579927596950916840140181219420984962237826829000506897856035891030951745737792824066509446708494297745739098149002210553889143863235011914688945328018036567006726309355853418204343399285803319044130503440440765795582587840645808612341631877590059772820159585901114882047790463833891064891590616358911351466438198645070653570211095456515232476858975317087001167842830539585596218816815996879703653653246288899861404923894862436882857099926262598821473392773676211206541751615164156233897178542458960771686383157485918951234503343690169572576456608003685252759208785849191079456286877809736017286683374655218770420505378, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ ⟨88326475804625160306851975777079259030093507032099084963153517708349828739071596867467119971589729545925498752038011956767978286863507467901408636181695602913979721408081347648872813181282471302827955039622928570910807339073216257160193585855910447368448865129216483837938961743831011616428345798824842269851780664764379565709268823607587381562242598310223120375504294354109012615518124300667670741816356280867697296713480892788224620454236780501481940831561153737251274851063554331949793051507963440379266921368456948753462185024475149594406425314242617668577270029235075636808081410778378044240842930786015032826988883420, by norm_num [root0, alphaBar, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
        (by norm_num [QuadElt.norm, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]) ⟨633630446277514576921716344767330010065627036482072079969733613624748546174117751057405255656132999156322156126208071269762055684972663522495914109688142265275779240146298172068555445657494522222380103702211181317602701304612092743768521849225344362225113014656109076740390309307367096633872492305952936600523, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
        ⟨185243844, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ ⟨108883420, by norm_num [root0, alphaBar, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ np_1260_20_8

theorem gcd20_1260_20_pos {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1260 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1260 : ℤ) + 1) = 4 * (1260 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (20 : ℤ) ^ (2 * t) ∣ polyA 1260 CA) (hCAc : (20 : ℤ) ∣ CA - root0 1260)
    (hCBp : (63 : ℤ) ^ (2 * t) ∣ polyA 1260 CB) (hCBc : (63 : ℤ) ∣ CB - root0 1260)
    (hA : (20 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 1260 x))
    (hB : (63 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1260 CB) (gammaElt 1260 x)) : False :=
  gcd20_1260_20_core ht ht2520 hsol (Or.inl (gammaElt_y 1260 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1260 x; have hy1 := gammaElt_y 1260 x
       rw [show rOf 1260 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

theorem gcd20_1260_20_neg {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1260 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1260 : ℤ) + 1) = 4 * (1260 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (20 : ℤ) ^ (2 * t) ∣ polyA 1260 CA) (hCAc : (20 : ℤ) ∣ CA - root0 1260)
    (hCBp : (63 : ℤ) ^ (2 * t) ∣ polyA 1260 CB) (hCBc : (63 : ℤ) ∣ CB - root0 1260)
    (hA : (20 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1260 CA) (gammaElt 1260 x))
    (hB : (63 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 1260 x)) : False :=
  gcd20_1260_20_core ht ht2520 hsol (γ := QuadElt.conj (rOf 1260) (gammaElt 1260 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1260 x; have hy1 := gammaElt_y 1260 x
       rw [show rOf 1260 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 1260 - conjRoot 1260 CB = CB by dsimp [conjRoot]; ring]; exact hB)

private theorem np_1560_13_8 :
    ¬ (modIdeal 1560 (13 ^ 8) (pow_pos (by omega : 0 < 13) 8) 537200912
      (by exact_mod_cast (⟨353774612, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ : (13 : ℤ) ^ 8 ∣ polyA 1560 537200912))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 1560) (KN := 13 ^ 8) (JN := 320) (CJ := 116)
    (by omega) (pow_pos (by omega : 0 < 13) 8) (by omega) (by norm_num)
    (by exact_mod_cast (⟨353774612, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ : (13 : ℤ) ^ 8 ∣ polyA 1560 537200912))
    ⟨5743, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
    (μ := ⟨-507884, -41⟩) (τ2 := ⟨334468, 27⟩)
    (by norm_num [QuadElt.norm, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560])
    ⟨-1602, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
    (by rw [show rOf 1560 = 1 by decide, show sOf 1560 = 1824420 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨1055, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩

theorem gcd20_1560_13_core {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1560 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1560 : ℤ) + 1) = 4 * (1560 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 1560) (sOf 1560) γ = ((1560 : ℤ) - 1) * (1560 : ℤ) ^ (2 * t))
    (hR : ((1560 : ℤ) - 1) ∣ phi ((1560 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (13 : ℤ) ^ (2 * t) ∣ polyA 1560 CA) (hCAc : (13 : ℤ) ∣ CA - root0 1560)
    (hCBp : (120 : ℤ) ^ (2 * t) ∣ polyA 1560 CB) (hCBc : (120 : ℤ) ∣ CB - root0 1560)
    (hA : (13 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (120 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1560 CB) γ) : False := by
  have hcase : Nat.gcd (8 * t) 400 = 8 := by
    have h8 : Nat.gcd (8 * t) 400 = 8 * Nat.gcd t 50 := by
      rw [show 400 = 8 * 50 by norm_num, Nat.gcd_mul_left]
    set g0 := Nat.gcd t 50 with hg0
    have hdvd_t : g0 ∣ t := Nat.gcd_dvd_left t 50
    have hdvd_m : g0 ∣ 50 := Nat.gcd_dvd_right t 50
    have hle : g0 ≤ 50 := Nat.le_of_dvd (by omega) hdvd_m
    rw [h8]
    interval_cases g0 <;> omega
  exact h2_gcd_nonprincipal_kill_core (y := 1560) (A := 13) (B := 120) (d := 400) (g := 8)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hcase
        (ψ0 := ⟨3275511649503565999033349690437297127358844768533662689689725349457928736157304161139699082106939391142843672297434242642724381513295770591807947406476535017220455062455981551031812886191810848056194621457393372136008913481, 3850200513204589006412586215240564047689945675804910742377528817194192911159080277587413212359564668237578266068255745649120631587522965413067101804450451766475516762354413817551795829912150344271806417941912976816595440⟩) (Cd := 18266956531322506765406638428535333649845063814367209704484375064895967134434908527284097478010500519699080034803135401704049890437958019552694641302775951748204976984290864154333785535205121643475005709305190727881481363460492481372240238158994750296774774430336165332477030429469696904374607582561432923453230788914868889914358045594713412167084353108327900652092750228074942548681486506055816372158517866250419645007595592907717039732392481742) (Cg := 537200912)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨8830625516853684201716380727633252687184906066671436314414407285253831169315266902356225914058405014610989856348902740996887667622722419586836229475594979217095115111845651001927244580016945559644592161418043461838279576611979491527210734767063524299589069087034380552227846967961514599672067805614725062082837002810842253017302176683500805210256303196735713934826384788650417615116678818377770031874684459138029440978340622616918125518357705242, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ ⟨1405150502409423597338972186810410280757312601105169977268028851145843625725762194406469036770038501515313848831010415515696145418304463042514972407905842442169613614176220319564137348861932434113461977638860825221652412573884037028633864473768826945905751879256628102498233109959207454182662121735494840265633137608836068454950618891901031705160334854486761588622519248313457119129345115850447413242962912788493818846738122531362849210184036997, by norm_num [root0, alphaBar, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
        (by norm_num [QuadElt.norm, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]) ⟨1861266754459510178999915302151162837153877805533338465726882873869673719810554847379394761354285316578027713061207173806734382592482167626364174046446107214846526947329858013010394884326777453675359709936900438418033961, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
        ⟨353774612, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ ⟨41323087, by norm_num [root0, alphaBar, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ np_1560_13_8

theorem gcd20_1560_13_pos {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1560 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1560 : ℤ) + 1) = 4 * (1560 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (13 : ℤ) ^ (2 * t) ∣ polyA 1560 CA) (hCAc : (13 : ℤ) ∣ CA - root0 1560)
    (hCBp : (120 : ℤ) ^ (2 * t) ∣ polyA 1560 CB) (hCBc : (120 : ℤ) ∣ CB - root0 1560)
    (hA : (13 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 1560 x))
    (hB : (120 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1560 CB) (gammaElt 1560 x)) : False :=
  gcd20_1560_13_core ht ht2520 hsol (Or.inl (gammaElt_y 1560 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1560 x; have hy1 := gammaElt_y 1560 x
       rw [show rOf 1560 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

theorem gcd20_1560_13_neg {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1560 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1560 : ℤ) + 1) = 4 * (1560 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (13 : ℤ) ^ (2 * t) ∣ polyA 1560 CA) (hCAc : (13 : ℤ) ∣ CA - root0 1560)
    (hCBp : (120 : ℤ) ^ (2 * t) ∣ polyA 1560 CB) (hCBc : (120 : ℤ) ∣ CB - root0 1560)
    (hA : (13 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1560 CA) (gammaElt 1560 x))
    (hB : (120 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 1560 x)) : False :=
  gcd20_1560_13_core ht ht2520 hsol (γ := QuadElt.conj (rOf 1560) (gammaElt 1560 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1560 x; have hy1 := gammaElt_y 1560 x
       rw [show rOf 1560 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 1560 - conjRoot 1560 CB = CB by dsimp [conjRoot]; ring]; exact hB)

private theorem np_1560_24_8 :
    ¬ (modIdeal 1560 (24 ^ 8) (pow_pos (by omega : 0 < 24) 8) 58162116301
      (by exact_mod_cast (⟨30731974720, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ : (24 : ℤ) ^ 8 ∣ polyA 1560 58162116301))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 1560) (KN := 24 ^ 8) (JN := 1227) (CJ := 519)
    (by omega) (pow_pos (by omega : 0 < 24) 8) (by omega) (by norm_num)
    (by exact_mod_cast (⟨30731974720, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ : (24 : ℤ) ^ 8 ∣ polyA 1560 58162116301))
    ⟨1706, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
    (μ := ⟨-11617404, -229⟩) (τ2 := ⟨6138459, 121⟩)
    (by norm_num [QuadElt.norm, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560])
    ⟨-9565, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
    (by rw [show rOf 1560 = 1 by decide, show sOf 1560 = 1824420 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨5054, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩

theorem gcd20_1560_24_core {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1560 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1560 : ℤ) + 1) = 4 * (1560 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 1560) (sOf 1560) γ = ((1560 : ℤ) - 1) * (1560 : ℤ) ^ (2 * t))
    (hR : ((1560 : ℤ) - 1) ∣ phi ((1560 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (24 : ℤ) ^ (2 * t) ∣ polyA 1560 CA) (hCAc : (24 : ℤ) ∣ CA - root0 1560)
    (hCBp : (65 : ℤ) ^ (2 * t) ∣ polyA 1560 CB) (hCBc : (65 : ℤ) ∣ CB - root0 1560)
    (hA : (24 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (65 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1560 CB) γ) : False := by
  have hcase : Nat.gcd (8 * t) 400 = 8 := by
    have h8 : Nat.gcd (8 * t) 400 = 8 * Nat.gcd t 50 := by
      rw [show 400 = 8 * 50 by norm_num, Nat.gcd_mul_left]
    set g0 := Nat.gcd t 50 with hg0
    have hdvd_t : g0 ∣ t := Nat.gcd_dvd_left t 50
    have hdvd_m : g0 ∣ 50 := Nat.gcd_dvd_right t 50
    have hle : g0 ≤ 50 := Nat.le_of_dvd (by omega) hdvd_m
    rw [h8]
    interval_cases g0 <;> omega
  exact h2_gcd_nonprincipal_kill_core (y := 1560) (A := 24) (B := 65) (d := 400) (g := 8)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hcase
        (ψ0 := ⟨-778381401118884146756706372924521978564658800514310749576390097515425534357551420088556122569592676195182556990589367165745713051620681410347090168938941620755173804724872078514509783931214819171423272462155545093968536143995870653285754270999824247835741584346907354819404941, -577497511105893458021685136016914608939922576206175489855105028392857742678224579091264928174027017555787840578396977578466956407974642670554085055955628917683823386666330711460069946544169081840248505452503298076175656787131688190994729384288820080065422327072622922636095⟩) (Cd := 1044895376771706156193437837693880754332757970673474605622399118042900919286319704821467122771220215708903576875970566920550347328320565173088558007458444069424899073392936380216575203916334922776083087979425768022161412587528873607910788738348798918364698303461203935352615496151618713064629973503183141935461287895095372925627145344521614617456843017777947681330633838809058288029164175849327073786909858013252898402916128301128514819711172048949269568207546924877672325076199683027140520919303786964522529335454229619982814847004228752904029766121165) (Cg := 58162116301)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨898770750981750018099692895881573801983358483087236108906120433893136187341917279017188695457668999818305623480345685503419436638571656715950462440553826263088433107033088117763250431335201533428520800049011243707685105148238629284163545327279747920925855239780019926353971955787691125132118165379689106171321912957431727470439589852366462896941327524167591061148737639882188699066194117884011751928715241557459217860022755900639934354791915786705171776395194293845756519415322002987579294016600870267987148515473101210261513632940395471050820121226105, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ ⟨43537307365487756508059909903911698097198248778061441900933296585120871636929987700894463448800842321204315703165440288356264472013356882212023250310768502892704128058039015842357300163180621782336795332476073667590058857813703066996282864097866621598529095977550163973025645672984113044359582229299297580644220328962307205234464389355067275727368459074081153388776409950377428667881840660388628074454577417218870766788172012547021450821298835372886232008647788536569680211508320126130855038304324456855105388977259567499283951958509531371001240255016, by norm_num [root0, alphaBar, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
        (by norm_num [QuadElt.norm, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]) ⟨-496736690854492423677271199387503808379748336130696954000929616133206005299069075134683532464185107134081114555384254685893032828488713354439521681085698924553855270653025404321458807716447499962368185592211756808250902587664325868871472253596749626278895566356226628140616, by norm_num [phi, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩
        ⟨30731974720, by norm_num [polyA, rOf, sOf, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ ⟨2423421480, by norm_num [root0, alphaBar, if_pos even_420, if_pos even_812, if_pos even_1260, if_pos even_1560]⟩ np_1560_24_8

theorem gcd20_1560_24_pos {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1560 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1560 : ℤ) + 1) = 4 * (1560 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (24 : ℤ) ^ (2 * t) ∣ polyA 1560 CA) (hCAc : (24 : ℤ) ∣ CA - root0 1560)
    (hCBp : (65 : ℤ) ^ (2 * t) ∣ polyA 1560 CB) (hCBc : (65 : ℤ) ∣ CB - root0 1560)
    (hA : (24 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 1560 x))
    (hB : (65 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1560 CB) (gammaElt 1560 x)) : False :=
  gcd20_1560_24_core ht ht2520 hsol (Or.inl (gammaElt_y 1560 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1560 x; have hy1 := gammaElt_y 1560 x
       rw [show rOf 1560 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

theorem gcd20_1560_24_neg {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1560 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1560 : ℤ) + 1) = 4 * (1560 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (24 : ℤ) ^ (2 * t) ∣ polyA 1560 CA) (hCAc : (24 : ℤ) ∣ CA - root0 1560)
    (hCBp : (65 : ℤ) ^ (2 * t) ∣ polyA 1560 CB) (hCBc : (65 : ℤ) ∣ CB - root0 1560)
    (hA : (24 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1560 CA) (gammaElt 1560 x))
    (hB : (65 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 1560 x)) : False :=
  gcd20_1560_24_core ht ht2520 hsol (γ := QuadElt.conj (rOf 1560) (gammaElt 1560 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1560 x; have hy1 := gammaElt_y 1560 x
       rw [show rOf 1560 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 1560 - conjRoot 1560 CB = CB by dsimp [conjRoot]; ring]; exact hB)

#print axioms gcd20_420_7_core
#print axioms gcd20_420_7_pos
#print axioms gcd20_420_7_neg
#print axioms gcd20_812_4_core
#print axioms gcd20_812_4_pos
#print axioms gcd20_812_4_neg
#print axioms gcd20_812_7_core
#print axioms gcd20_812_7_pos
#print axioms gcd20_812_7_neg
#print axioms gcd20_1260_4_core
#print axioms gcd20_1260_4_pos
#print axioms gcd20_1260_4_neg
#print axioms gcd20_1260_5_core
#print axioms gcd20_1260_5_pos
#print axioms gcd20_1260_5_neg
#print axioms gcd20_1260_7_core
#print axioms gcd20_1260_7_pos
#print axioms gcd20_1260_7_neg
#print axioms gcd20_1260_9_core
#print axioms gcd20_1260_9_pos
#print axioms gcd20_1260_9_neg
#print axioms gcd20_1260_20_core
#print axioms gcd20_1260_20_pos
#print axioms gcd20_1260_20_neg
#print axioms gcd20_1560_13_core
#print axioms gcd20_1560_13_pos
#print axioms gcd20_1560_13_neg
#print axioms gcd20_1560_24_core
#print axioms gcd20_1560_24_pos
#print axioms gcd20_1560_24_neg

end Lane176x7Gcd20Batch2
