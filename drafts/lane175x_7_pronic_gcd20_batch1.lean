import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.IntervalCases
import quad_ideal_bridge
import hensel_split
import h2_trackB_engine
import h2_trackB_helpers

/-!
# lane175x_7 pronic gcd20 batch1: 10 smallest patterns, 13/26 np certs

Verbatim extraction (new namespace only) of the 10 gcd20 patterns with
smallest Cd from lane170_7_pronic_gcd20.lean (all 20 patterns, itself
UNCHECKED; lane174x_7 census priced gcd20 at 26 np certs, max Cd 916
digits, without counting lane170_7).  Batch1 max Cd is 190 digits, so
a first heavy-slot check validates the gcd20 template
(h2_gcd_nonprincipal_kill_core + nonprincipal_modIdeal_of_reduced,
premise t % 2520 = 1) cheaply before the 916-digit batch2 remainder
(10 patterns / 13 np certs: 420/7, 812/4, 812/7, 1260/4, 1260/5,
1260/7, 1260/9, 1260/20, 1560/13, 1560/24).
Certificates recomputed exact and parsed-integer-verified by
drafts/lane175x_7_pronic_gcd20_batch1.py.  Lean-UNCHECKED (no local
Lean, no dispatch this lane).  If checked: these 10 patterns killed
both orientations under t % 2520 = 1; pronic_large_t still LABELLED
(batch2 + k-split16 + assembly extraction/wiring remain), fields=5.
-/

namespace Lane175x7Gcd20Batch1

open GoormaghtighQuadBridge
open GoormaghtighHensel
open GoormaghtighH2TrackB
open GoormaghtighH2Helpers

private theorem np_132_3_8 :
    ¬ (modIdeal 132 (3 ^ 8) (pow_pos (by omega : 0 < 3) 8) 3352
      (by exact_mod_cast (⟨1714, by norm_num [polyA, rOf, sOf]⟩ : (3 : ℤ) ^ 8 ∣ polyA 132 3352))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 132) (KN := 3 ^ 8) (JN := 11) (CJ := 1)
    (by omega) (pow_pos (by omega : 0 < 3) 8) (by omega) (by norm_num)
    (by exact_mod_cast (⟨1714, by norm_num [polyA, rOf, sOf]⟩ : (3 : ℤ) ^ 8 ∣ polyA 132 3352))
    ⟨1182, by norm_num [polyA, rOf, sOf]⟩
    (μ := ⟨141, 2⟩) (τ2 := ⟨-76, -1⟩)
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨13, by norm_num [phi]⟩
    (by rw [show rOf 132 = 1 by decide, show sOf 132 = 13002 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨-7, by norm_num [phi]⟩

theorem gcd20_132_3_core {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((132 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (132 : ℤ) + 1) = 4 * (132 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 132) (sOf 132) γ = ((132 : ℤ) - 1) * (132 : ℤ) ^ (2 * t))
    (hR : ((132 : ℤ) - 1) ∣ phi ((132 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 132 CA) (hCAc : (3 : ℤ) ∣ CA - root0 132)
    (hCBp : (44 : ℤ) ^ (2 * t) ∣ polyA 132 CB) (hCBc : (44 : ℤ) ∣ CB - root0 132)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (44 : ℤ) ^ (2 * t) ∣ phi (conjRoot 132 CB) γ) : False := by
  have hcase : Nat.gcd (8 * t) 64 = 8 := by
    have h8 : Nat.gcd (8 * t) 64 = 8 * Nat.gcd t 8 := by
      rw [show 64 = 8 * 8 by norm_num, Nat.gcd_mul_left]
    set g0 := Nat.gcd t 8 with hg0
    have hdvd_t : g0 ∣ t := Nat.gcd_dvd_left t 8
    have hdvd_m : g0 ∣ 8 := Nat.gcd_dvd_right t 8
    have hle : g0 ≤ 8 := Nat.le_of_dvd (by omega) hdvd_m
    rw [h8]
    interval_cases g0 <;> omega
  exact h2_gcd_nonprincipal_kill_core (y := 132) (A := 3) (B := 44) (d := 64) (g := 8)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hcase
        (ψ0 := ⟨1512033185392669, -9452526318952⟩) (Cd := 1135960031043512079383002638865) (Cg := 3352)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨375807808657946977548770339802, by norm_num [polyA, rOf, sOf]⟩ ⟨378653343681170693127667546266, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨-3127163901131, by norm_num [phi]⟩
        ⟨1714, by norm_num [polyA, rOf, sOf]⟩ ⟨1095, by norm_num [root0, alphaBar]⟩ np_132_3_8

theorem gcd20_132_3_pos {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((132 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (132 : ℤ) + 1) = 4 * (132 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 132 CA) (hCAc : (3 : ℤ) ∣ CA - root0 132)
    (hCBp : (44 : ℤ) ^ (2 * t) ∣ polyA 132 CB) (hCBc : (44 : ℤ) ∣ CB - root0 132)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 132 x))
    (hB : (44 : ℤ) ^ (2 * t) ∣ phi (conjRoot 132 CB) (gammaElt 132 x)) : False :=
  gcd20_132_3_core ht ht2520 hsol (Or.inl (gammaElt_y 132 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 132 x; have hy1 := gammaElt_y 132 x
       rw [show rOf 132 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

theorem gcd20_132_3_neg {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((132 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (132 : ℤ) + 1) = 4 * (132 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 132 CA) (hCAc : (3 : ℤ) ∣ CA - root0 132)
    (hCBp : (44 : ℤ) ^ (2 * t) ∣ polyA 132 CB) (hCBc : (44 : ℤ) ∣ CB - root0 132)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi (conjRoot 132 CA) (gammaElt 132 x))
    (hB : (44 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 132 x)) : False :=
  gcd20_132_3_core ht ht2520 hsol (γ := QuadElt.conj (rOf 132) (gammaElt 132 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 132 x; have hy1 := gammaElt_y 132 x
       rw [show rOf 132 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 132 - conjRoot 132 CB = CB by dsimp [conjRoot]; ring]; exact hB)

private theorem np_132_4_8 :
    ¬ (modIdeal 132 (4 ^ 8) (pow_pos (by omega : 0 < 4) 8) 37491
      (by exact_mod_cast (⟨21447, by norm_num [polyA, rOf, sOf]⟩ : (4 : ℤ) ^ 8 ∣ polyA 132 37491))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 132) (KN := 4 ^ 8) (JN := 11) (CJ := 0)
    (by omega) (pow_pos (by omega : 0 < 4) 8) (by omega) (by norm_num)
    (by exact_mod_cast (⟨21447, by norm_num [polyA, rOf, sOf]⟩ : (4 : ℤ) ^ 8 ∣ polyA 132 37491))
    ⟨1182, by norm_num [polyA, rOf, sOf]⟩
    (μ := ⟨286, 7⟩) (τ2 := ⟨-165, -4⟩)
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨26, by norm_num [phi]⟩
    (by rw [show rOf 132 = 1 by decide, show sOf 132 = 13002 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨-15, by norm_num [phi]⟩

theorem gcd20_132_4_core {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((132 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (132 : ℤ) + 1) = 4 * (132 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 132) (sOf 132) γ = ((132 : ℤ) - 1) * (132 : ℤ) ^ (2 * t))
    (hR : ((132 : ℤ) - 1) ∣ phi ((132 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (4 : ℤ) ^ (2 * t) ∣ polyA 132 CA) (hCAc : (4 : ℤ) ∣ CA - root0 132)
    (hCBp : (33 : ℤ) ^ (2 * t) ∣ polyA 132 CB) (hCBc : (33 : ℤ) ∣ CB - root0 132)
    (hA : (4 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (33 : ℤ) ^ (2 * t) ∣ phi (conjRoot 132 CB) γ) : False := by
  have hcase : Nat.gcd (8 * t) 64 = 8 := by
    have h8 : Nat.gcd (8 * t) 64 = 8 * Nat.gcd t 8 := by
      rw [show 64 = 8 * 8 by norm_num, Nat.gcd_mul_left]
    set g0 := Nat.gcd t 8 with hg0
    have hdvd_t : g0 ∣ t := Nat.gcd_dvd_left t 8
    have hdvd_m : g0 ∣ 8 := Nat.gcd_dvd_right t 8
    have hle : g0 ≤ 8 := Nat.le_of_dvd (by omega) hdvd_m
    rw [h8]
    interval_cases g0 <;> omega
  exact h2_gcd_nonprincipal_kill_core (y := 132) (A := 4) (B := 33) (d := 64) (g := 8)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hcase
        (ψ0 := ⟨-186400587121263341, 161775113219562783⟩) (Cd := 102215778410961383506731967711025664627) (Cg := 37491)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨30704104507966682080426999101660283659, by norm_num [polyA, rOf, sOf]⟩ ⟨25553944602740345876682991927756416140, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨48594845730284350, by norm_num [phi]⟩
        ⟨21447, by norm_num [polyA, rOf, sOf]⟩ ⟨9356, by norm_num [root0, alphaBar]⟩ np_132_4_8

theorem gcd20_132_4_pos {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((132 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (132 : ℤ) + 1) = 4 * (132 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (4 : ℤ) ^ (2 * t) ∣ polyA 132 CA) (hCAc : (4 : ℤ) ∣ CA - root0 132)
    (hCBp : (33 : ℤ) ^ (2 * t) ∣ polyA 132 CB) (hCBc : (33 : ℤ) ∣ CB - root0 132)
    (hA : (4 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 132 x))
    (hB : (33 : ℤ) ^ (2 * t) ∣ phi (conjRoot 132 CB) (gammaElt 132 x)) : False :=
  gcd20_132_4_core ht ht2520 hsol (Or.inl (gammaElt_y 132 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 132 x; have hy1 := gammaElt_y 132 x
       rw [show rOf 132 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

theorem gcd20_132_4_neg {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((132 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (132 : ℤ) + 1) = 4 * (132 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (4 : ℤ) ^ (2 * t) ∣ polyA 132 CA) (hCAc : (4 : ℤ) ∣ CA - root0 132)
    (hCBp : (33 : ℤ) ^ (2 * t) ∣ polyA 132 CB) (hCBc : (33 : ℤ) ∣ CB - root0 132)
    (hA : (4 : ℤ) ^ (2 * t) ∣ phi (conjRoot 132 CA) (gammaElt 132 x))
    (hB : (33 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 132 x)) : False :=
  gcd20_132_4_core ht ht2520 hsol (γ := QuadElt.conj (rOf 132) (gammaElt 132 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 132 x; have hy1 := gammaElt_y 132 x
       rw [show rOf 132 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 132 - conjRoot 132 CB = CB by dsimp [conjRoot]; ring]; exact hB)

private theorem np_240_3_8 :
    ¬ (modIdeal 240 (3 ^ 8) (pow_pos (by omega : 0 < 3) 8) 409
      (by exact_mod_cast (⟨32, by norm_num [polyA, rOf, sOf]⟩ : (3 : ℤ) ^ 8 ∣ polyA 240 409))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 240) (KN := 3 ^ 8) (JN := 32) (CJ := 8)
    (by omega) (pow_pos (by omega : 0 < 3) 8) (by omega) (by norm_num)
    (by exact_mod_cast (⟨32, by norm_num [polyA, rOf, sOf]⟩ : (3 : ℤ) ^ 8 ∣ polyA 240 409))
    ⟨1348, by norm_num [polyA, rOf, sOf]⟩
    (μ := ⟨408, 1⟩) (τ2 := ⟨-32, 0⟩)
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨13, by norm_num [phi]⟩
    (by rw [show rOf 240 = 1 by decide, show sOf 240 = 43080 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨-1, by norm_num [phi]⟩

theorem gcd20_240_3_core {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((240 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (240 : ℤ) + 1) = 4 * (240 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 240) (sOf 240) γ = ((240 : ℤ) - 1) * (240 : ℤ) ^ (2 * t))
    (hR : ((240 : ℤ) - 1) ∣ phi ((240 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 240 CA) (hCAc : (3 : ℤ) ∣ CA - root0 240)
    (hCBp : (80 : ℤ) ^ (2 * t) ∣ polyA 240 CB) (hCBc : (80 : ℤ) ∣ CB - root0 240)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (80 : ℤ) ^ (2 * t) ∣ phi (conjRoot 240 CB) γ) : False := by
  have hcase : Nat.gcd (8 * t) 256 = 8 := by
    have h8 : Nat.gcd (8 * t) 256 = 8 * Nat.gcd t 32 := by
      rw [show 256 = 8 * 32 by norm_num, Nat.gcd_mul_left]
    set g0 := Nat.gcd t 32 with hg0
    have hdvd_t : g0 ∣ t := Nat.gcd_dvd_left t 32
    have hdvd_m : g0 ∣ 32 := Nat.gcd_dvd_right t 32
    have hle : g0 ≤ 32 := Nat.le_of_dvd (by omega) hdvd_m
    rw [h8]
    interval_cases g0 <;> omega
  exact h2_gcd_nonprincipal_kill_core (y := 240) (A := 3) (B := 80) (d := 256) (g := 8)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hcase
        (ψ0 := ⟨-7405588914768807479054190269619497663713686385612375768053841, 44286795077412607353204395039299972169657232406137003283360⟩) (Cd := 118975274818420958232725793025220717934708175789230789476369014385405400969160569620017661616538310331184367772189745354957) (Cg := 409)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨101829174960630848531236500317700699449721954611395632208208368576225862614952074748954992609737007979186919870194407527332, by norm_num [polyA, rOf, sOf]⟩ ⟨39658424939473652744241931008406905978236058596410263158789671461801800323053523206672553872179436777061455924063248451612, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨37904411746609538507967835689288788534939739498398579733199, by norm_num [phi]⟩
        ⟨32, by norm_num [polyA, rOf, sOf]⟩ ⟨96, by norm_num [root0, alphaBar]⟩ np_240_3_8

theorem gcd20_240_3_pos {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((240 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (240 : ℤ) + 1) = 4 * (240 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 240 CA) (hCAc : (3 : ℤ) ∣ CA - root0 240)
    (hCBp : (80 : ℤ) ^ (2 * t) ∣ polyA 240 CB) (hCBc : (80 : ℤ) ∣ CB - root0 240)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 240 x))
    (hB : (80 : ℤ) ^ (2 * t) ∣ phi (conjRoot 240 CB) (gammaElt 240 x)) : False :=
  gcd20_240_3_core ht ht2520 hsol (Or.inl (gammaElt_y 240 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 240 x; have hy1 := gammaElt_y 240 x
       rw [show rOf 240 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

theorem gcd20_240_3_neg {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((240 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (240 : ℤ) + 1) = 4 * (240 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 240 CA) (hCAc : (3 : ℤ) ∣ CA - root0 240)
    (hCBp : (80 : ℤ) ^ (2 * t) ∣ polyA 240 CB) (hCBc : (80 : ℤ) ∣ CB - root0 240)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi (conjRoot 240 CA) (gammaElt 240 x))
    (hB : (80 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 240 x)) : False :=
  gcd20_240_3_core ht ht2520 hsol (γ := QuadElt.conj (rOf 240) (gammaElt 240 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 240 x; have hy1 := gammaElt_y 240 x
       rw [show rOf 240 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 240 - conjRoot 240 CB = CB by dsimp [conjRoot]; ring]; exact hB)

private theorem np_240_5_8 :
    ¬ (modIdeal 240 (5 ^ 8) (pow_pos (by omega : 0 < 5) 8) 252771
      (by exact_mod_cast (⟨163566, by norm_num [polyA, rOf, sOf]⟩ : (5 : ℤ) ^ 8 ∣ polyA 240 252771))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 240) (KN := 5 ^ 8) (JN := 32) (CJ := 25)
    (by omega) (pow_pos (by omega : 0 < 5) 8) (by omega) (by norm_num)
    (by exact_mod_cast (⟨163566, by norm_num [polyA, rOf, sOf]⟩ : (5 : ℤ) ^ 8 ∣ polyA 240 252771))
    ⟨1365, by norm_num [polyA, rOf, sOf]⟩
    (μ := ⟨-215, -17⟩) (τ2 := ⟨141, 11⟩)
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-20, by norm_num [phi]⟩
    (by rw [show rOf 240 = 1 by decide, show sOf 240 = 43080 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨13, by norm_num [phi]⟩

theorem gcd20_240_5_core {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((240 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (240 : ℤ) + 1) = 4 * (240 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 240) (sOf 240) γ = ((240 : ℤ) - 1) * (240 : ℤ) ^ (2 * t))
    (hR : ((240 : ℤ) - 1) ∣ phi ((240 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (5 : ℤ) ^ (2 * t) ∣ polyA 240 CA) (hCAc : (5 : ℤ) ∣ CA - root0 240)
    (hCBp : (48 : ℤ) ^ (2 * t) ∣ polyA 240 CB) (hCBc : (48 : ℤ) ∣ CB - root0 240)
    (hA : (5 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (48 : ℤ) ^ (2 * t) ∣ phi (conjRoot 240 CB) γ) : False := by
  have hcase : Nat.gcd (8 * t) 256 = 8 := by
    have h8 : Nat.gcd (8 * t) 256 = 8 * Nat.gcd t 32 := by
      rw [show 256 = 8 * 32 by norm_num, Nat.gcd_mul_left]
    set g0 := Nat.gcd t 32 with hg0
    have hdvd_t : g0 ∣ t := Nat.gcd_dvd_left t 32
    have hdvd_m : g0 ∣ 32 := Nat.gcd_dvd_right t 32
    have hle : g0 ≤ 32 := Nat.le_of_dvd (by omega) hdvd_m
    rw [h8]
    interval_cases g0 <;> omega
  exact h2_gcd_nonprincipal_kill_core (y := 240) (A := 5) (B := 48) (d := 256) (g := 8)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hcase
        (ψ0 := ⟨265402278862732747293682834232755113330440786704382941831884212201344885209716787500153521, 604892924004354943040860935393102260292808169187680082277615304906797979276006400798624⟩) (Cd := 9977712443560650848494256883486784059922758705921857722572369032834675109836138654953735539648743327778371810241868990956689777931634801461441086146258819139450396557860536971521) (Cg := 252771)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨1152765198725285062134747886918960868081566137883634896863246741929065878948352993759454745820915599213112132968132519150306501177044459447421179665373554753280494253682662881608, by norm_num [polyA, rOf, sOf]⟩ ⟨1995542488712130169698851376697356811984551741184371544514473806566935021967227730990747107929748665555674362048373798191337955586326960292288217229251763827890079311572107394280, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨69885709343870444363625032523794353224178374033041791583986634805313704169763832827473, by norm_num [phi]⟩
        ⟨163566, by norm_num [polyA, rOf, sOf]⟩ ⟨50530, by norm_num [root0, alphaBar]⟩ np_240_5_8

theorem gcd20_240_5_pos {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((240 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (240 : ℤ) + 1) = 4 * (240 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (5 : ℤ) ^ (2 * t) ∣ polyA 240 CA) (hCAc : (5 : ℤ) ∣ CA - root0 240)
    (hCBp : (48 : ℤ) ^ (2 * t) ∣ polyA 240 CB) (hCBc : (48 : ℤ) ∣ CB - root0 240)
    (hA : (5 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 240 x))
    (hB : (48 : ℤ) ^ (2 * t) ∣ phi (conjRoot 240 CB) (gammaElt 240 x)) : False :=
  gcd20_240_5_core ht ht2520 hsol (Or.inl (gammaElt_y 240 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 240 x; have hy1 := gammaElt_y 240 x
       rw [show rOf 240 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

theorem gcd20_240_5_neg {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((240 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (240 : ℤ) + 1) = 4 * (240 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (5 : ℤ) ^ (2 * t) ∣ polyA 240 CA) (hCAc : (5 : ℤ) ∣ CA - root0 240)
    (hCBp : (48 : ℤ) ^ (2 * t) ∣ polyA 240 CB) (hCBc : (48 : ℤ) ∣ CB - root0 240)
    (hA : (5 : ℤ) ^ (2 * t) ∣ phi (conjRoot 240 CA) (gammaElt 240 x))
    (hB : (48 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 240 x)) : False :=
  gcd20_240_5_core ht ht2520 hsol (γ := QuadElt.conj (rOf 240) (gammaElt 240 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 240 x; have hy1 := gammaElt_y 240 x
       rw [show rOf 240 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 240 - conjRoot 240 CB = CB by dsimp [conjRoot]; ring]; exact hB)

private theorem np_420_3_8 :
    ¬ (modIdeal 420 (3 ^ 8) (pow_pos (by omega : 0 < 3) 8) 1255
      (by exact_mod_cast (⟨260, by norm_num [polyA, rOf, sOf]⟩ : (3 : ℤ) ^ 8 ∣ polyA 420 1255))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 420) (KN := 3 ^ 8) (JN := 260) (CJ := 46)
    (by omega) (pow_pos (by omega : 0 < 3) 8) (by omega) (by norm_num)
    (by exact_mod_cast (⟨260, by norm_num [polyA, rOf, sOf]⟩ : (3 : ℤ) ^ 8 ∣ polyA 420 1255))
    ⟨516, by norm_num [polyA, rOf, sOf]⟩
    (μ := ⟨1254, 1⟩) (τ2 := ⟨-260, 0⟩)
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨5, by norm_num [phi]⟩
    (by rw [show rOf 420 = 1 by decide, show sOf 420 = 132090 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨-1, by norm_num [phi]⟩

private theorem np_420_3_136 :
    ¬ (modIdeal 420 (3 ^ 136) (pow_pos (by omega : 0 < 3) 136) 19186902781475837129890371617552966140246960662658552566416709907
      (by exact_mod_cast (⟨4759037294326678981405414981684601399956567678808202001276403792, by norm_num [polyA, rOf, sOf]⟩ : (3 : ℤ) ^ 136 ∣ polyA 420 19186902781475837129890371617552966140246960662658552566416709907))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 420) (KN := 3 ^ 136) (JN := 419) (CJ := 210)
    (by omega) (pow_pos (by omega : 0 < 3) 136) (by omega) (by norm_num)
    (by exact_mod_cast (⟨4759037294326678981405414981684601399956567678808202001276403792, by norm_num [polyA, rOf, sOf]⟩ : (3 : ℤ) ^ 136 ∣ polyA 420 19186902781475837129890371617552966140246960662658552566416709907))
    ⟨420, by norm_num [polyA, rOf, sOf]⟩
    (μ := ⟨4087267271830343312621332232546091, 10888895623488790669751766440038⟩) (τ2 := ⟨-1013788290901283097715338095295917, -2700835093418225878280160089697⟩)
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨15212256211844843325224828603709, by norm_num [phi]⟩
    (by rw [show rOf 420 = 1 by decide, show sOf 420 = 132090 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨-3773182960666134921609001704373, by norm_num [phi]⟩

theorem gcd20_420_3_core {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((420 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (420 : ℤ) + 1) = 4 * (420 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 420) (sOf 420) γ = ((420 : ℤ) - 1) * (420 : ℤ) ^ (2 * t))
    (hR : ((420 : ℤ) - 1) ∣ phi ((420 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 420 CA) (hCAc : (3 : ℤ) ∣ CA - root0 420)
    (hCBp : (140 : ℤ) ^ (2 * t) ∣ polyA 420 CB) (hCBc : (140 : ℤ) ∣ CB - root0 420)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (140 : ℤ) ^ (2 * t) ∣ phi (conjRoot 420 CB) γ) : False := by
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
  · exact h2_gcd_nonprincipal_kill_core (y := 420) (A := 3) (B := 140) (d := 272) (g := 8)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) h0
        (ψ0 := ⟨-2704607460215154575397936074770627906378585170504095193000510899, 212721292277861628984683611638894498587443789682188650576360440⟩) (Cd := 4967289031567895195691966539533916934548917849108778321006781428307054185243241810131758548056000193388202681556725947465148183125) (Cg := 1255)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨4123420049488331648573793659775127417048025201089261723821465986035800486481736599951842985586091786030040553786450540509676240990, by norm_num [polyA, rOf, sOf]⟩ ⟨1655763010522631731897322179844638978182972616369592773668927142769018061747747270043919516018666731129400893852241982488382727638, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨176583089076807411414927666243184190691658607636474935217929061, by norm_num [phi]⟩
        ⟨260, by norm_num [polyA, rOf, sOf]⟩ ⟨348, by norm_num [root0, alphaBar]⟩ np_420_3_8
  · exact h2_gcd_nonprincipal_kill_core (y := 420) (A := 3) (B := 140) (d := 272) (g := 136)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) h1
        (ψ0 := ⟨-2704607460215154575397936074770627906378585170504095193000510899, 212721292277861628984683611638894498587443789682188650576360440⟩) (Cd := 4967289031567895195691966539533916934548917849108778321006781428307054185243241810131758548056000193388202681556725947465148183125) (Cg := 19186902781475837129890371617552966140246960662658552566416709907)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨4123420049488331648573793659775127417048025201089261723821465986035800486481736599951842985586091786030040553786450540509676240990, by norm_num [polyA, rOf, sOf]⟩ ⟨1655763010522631731897322179844638978182972616369592773668927142769018061747747270043919516018666731129400893852241982488382727638, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨176583089076807411414927666243184190691658607636474935217929061, by norm_num [phi]⟩
        ⟨4759037294326678981405414981684601399956567678808202001276403792, by norm_num [polyA, rOf, sOf]⟩ ⟨6395634260491945709963457205850988713415653554219517522138903232, by norm_num [root0, alphaBar]⟩ np_420_3_136

theorem gcd20_420_3_pos {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((420 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (420 : ℤ) + 1) = 4 * (420 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 420 CA) (hCAc : (3 : ℤ) ∣ CA - root0 420)
    (hCBp : (140 : ℤ) ^ (2 * t) ∣ polyA 420 CB) (hCBc : (140 : ℤ) ∣ CB - root0 420)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 420 x))
    (hB : (140 : ℤ) ^ (2 * t) ∣ phi (conjRoot 420 CB) (gammaElt 420 x)) : False :=
  gcd20_420_3_core ht ht2520 hsol (Or.inl (gammaElt_y 420 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 420 x; have hy1 := gammaElt_y 420 x
       rw [show rOf 420 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

theorem gcd20_420_3_neg {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((420 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (420 : ℤ) + 1) = 4 * (420 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 420 CA) (hCAc : (3 : ℤ) ∣ CA - root0 420)
    (hCBp : (140 : ℤ) ^ (2 * t) ∣ polyA 420 CB) (hCBc : (140 : ℤ) ∣ CB - root0 420)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi (conjRoot 420 CA) (gammaElt 420 x))
    (hB : (140 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 420 x)) : False :=
  gcd20_420_3_core ht ht2520 hsol (γ := QuadElt.conj (rOf 420) (gammaElt 420 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 420 x; have hy1 := gammaElt_y 420 x
       rw [show rOf 420 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 420 - conjRoot 420 CB = CB by dsimp [conjRoot]; ring]; exact hB)

private theorem np_420_4_8 :
    ¬ (modIdeal 420 (4 ^ 8) (pow_pos (by omega : 0 < 4) 8) 52227
      (by exact_mod_cast (⟨41622, by norm_num [polyA, rOf, sOf]⟩ : (4 : ℤ) ^ 8 ∣ polyA 420 52227))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 420) (KN := 4 ^ 8) (JN := 66) (CJ := 18)
    (by omega) (pow_pos (by omega : 0 < 4) 8) (by omega) (by norm_num)
    (by exact_mod_cast (⟨41622, by norm_num [polyA, rOf, sOf]⟩ : (4 : ℤ) ^ 8 ∣ polyA 420 52227))
    ⟨2006, by norm_num [polyA, rOf, sOf]⟩
    (μ := ⟨1014, -5⟩) (τ2 := ⟨-798, 4⟩)
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨14, by norm_num [phi]⟩
    (by rw [show rOf 420 = 1 by decide, show sOf 420 = 132090 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨-11, by norm_num [phi]⟩

private theorem np_420_4_136 :
    ¬ (modIdeal 420 (4 ^ 136) (pow_pos (by omega : 0 < 4) 136) 2419384791833262321851311152514692286739532835754146610539070501806208702316989443
      (by exact_mod_cast (⟨771349268710134896829558052374644629202994274790556823911162443191536025053732576, by norm_num [polyA, rOf, sOf]⟩ : (4 : ℤ) ^ 136 ∣ polyA 420 2419384791833262321851311152514692286739532835754146610539070501806208702316989443))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 420) (KN := 4 ^ 136) (JN := 419) (CJ := 210)
    (by omega) (pow_pos (by omega : 0 < 4) 136) (by omega) (by norm_num)
    (by exact_mod_cast (⟨771349268710134896829558052374644629202994274790556823911162443191536025053732576, by norm_num [polyA, rOf, sOf]⟩ : (4 : ℤ) ^ 136 ∣ polyA 420 2419384791833262321851311152514692286739532835754146610539070501806208702316989443))
    ⟨420, by norm_num [polyA, rOf, sOf]⟩
    (μ := ⟨311653481743445227552175165190599313874586, -4831932384843719848318372007696992337587⟩) (τ2 := ⟨-99361493072632804177449587424885821409833, 1540518698839074093008066295228024706115⟩)
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-1677929162467150216216427103641453644436, by norm_num [phi]⟩
    (by rw [show rOf 420 = 1 by decide, show sOf 420 = 132090 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨534958075617118747862158316403339777743, by norm_num [phi]⟩

theorem gcd20_420_4_core {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((420 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (420 : ℤ) + 1) = 4 * (420 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 420) (sOf 420) γ = ((420 : ℤ) - 1) * (420 : ℤ) ^ (2 * t))
    (hR : ((420 : ℤ) - 1) ∣ phi ((420 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (4 : ℤ) ^ (2 * t) ∣ polyA 420 CA) (hCAc : (4 : ℤ) ∣ CA - root0 420)
    (hCBp : (105 : ℤ) ^ (2 * t) ∣ polyA 420 CB) (hCBc : (105 : ℤ) ∣ CB - root0 420)
    (hA : (4 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (105 : ℤ) ^ (2 * t) ∣ phi (conjRoot 420 CB) γ) : False := by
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
  · exact h2_gcd_nonprincipal_kill_core (y := 420) (A := 4) (B := 105) (d := 272) (g := 8)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) h0
        (ψ0 := ⟨-7135659030227304935040407454999330697428518863847956824073445464741660039492939411, 7132290052504072764189056401731256427690931965431001256638598975668694620550705⟩) (Cd := 11314090601060475405869134955575121091544780519599907003686803966102873072948891195551515092726557307790857338962129258605931352382743681719040251312987133890972675) (Cg := 52227)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨2222908892132694807167268237955026204232220695795127650509901120752349744725741551287867940337578205387666360551809696966634180513470792406328455662149116060767440, by norm_num [polyA, rOf, sOf]⟩ ⟨2828522650265118851467283738893780272886195129899976750921700991525718268237222798887878773181639326947714334740532314651482838095685920429760062828246783472743116, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨1401299630523979034822713945302369794423819821398031851031431818869647861936179, by norm_num [phi]⟩
        ⟨41622, by norm_num [polyA, rOf, sOf]⟩ ⟨13004, by norm_num [root0, alphaBar]⟩ np_420_4_8
  · exact h2_gcd_nonprincipal_kill_core (y := 420) (A := 4) (B := 105) (d := 272) (g := 136)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) h1
        (ψ0 := ⟨-7135659030227304935040407454999330697428518863847956824073445464741660039492939411, 7132290052504072764189056401731256427690931965431001256638598975668694620550705⟩) (Cd := 11314090601060475405869134955575121091544780519599907003686803966102873072948891195551515092726557307790857338962129258605931352382743681719040251312987133890972675) (Cg := 2419384791833262321851311152514692286739532835754146610539070501806208702316989443)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨2222908892132694807167268237955026204232220695795127650509901120752349744725741551287867940337578205387666360551809696966634180513470792406328455662149116060767440, by norm_num [polyA, rOf, sOf]⟩ ⟨2828522650265118851467283738893780272886195129899976750921700991525718268237222798887878773181639326947714334740532314651482838095685920429760062828246783472743116, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨1401299630523979034822713945302369794423819821398031851031431818869647861936179, by norm_num [phi]⟩
        ⟨771349268710134896829558052374644629202994274790556823911162443191536025053732576, by norm_num [polyA, rOf, sOf]⟩ ⟨604846197958315580462827788128673071684883208938536652634767625451552175579247308, by norm_num [root0, alphaBar]⟩ np_420_4_136

theorem gcd20_420_4_pos {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((420 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (420 : ℤ) + 1) = 4 * (420 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (4 : ℤ) ^ (2 * t) ∣ polyA 420 CA) (hCAc : (4 : ℤ) ∣ CA - root0 420)
    (hCBp : (105 : ℤ) ^ (2 * t) ∣ polyA 420 CB) (hCBc : (105 : ℤ) ∣ CB - root0 420)
    (hA : (4 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 420 x))
    (hB : (105 : ℤ) ^ (2 * t) ∣ phi (conjRoot 420 CB) (gammaElt 420 x)) : False :=
  gcd20_420_4_core ht ht2520 hsol (Or.inl (gammaElt_y 420 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 420 x; have hy1 := gammaElt_y 420 x
       rw [show rOf 420 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

theorem gcd20_420_4_neg {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((420 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (420 : ℤ) + 1) = 4 * (420 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (4 : ℤ) ^ (2 * t) ∣ polyA 420 CA) (hCAc : (4 : ℤ) ∣ CA - root0 420)
    (hCBp : (105 : ℤ) ^ (2 * t) ∣ polyA 420 CB) (hCBc : (105 : ℤ) ∣ CB - root0 420)
    (hA : (4 : ℤ) ^ (2 * t) ∣ phi (conjRoot 420 CA) (gammaElt 420 x))
    (hB : (105 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 420 x)) : False :=
  gcd20_420_4_core ht ht2520 hsol (γ := QuadElt.conj (rOf 420) (gammaElt 420 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 420 x; have hy1 := gammaElt_y 420 x
       rw [show rOf 420 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 420 - conjRoot 420 CB = CB by dsimp [conjRoot]; ring]; exact hB)

private theorem np_420_5_8 :
    ¬ (modIdeal 420 (5 ^ 8) (pow_pos (by omega : 0 < 5) 8) 385561
      (by exact_mod_cast (⟨380562, by norm_num [polyA, rOf, sOf]⟩ : (5 : ℤ) ^ 8 ∣ polyA 420 385561))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 420) (KN := 5 ^ 8) (JN := 66) (CJ := 49)
    (by omega) (pow_pos (by omega : 0 < 5) 8) (by omega) (by norm_num)
    (by exact_mod_cast (⟨380562, by norm_num [polyA, rOf, sOf]⟩ : (5 : ℤ) ^ 8 ∣ polyA 420 385561))
    ⟨2037, by norm_num [polyA, rOf, sOf]⟩
    (μ := ⟨-5065, 1⟩) (τ2 := ⟨4999, -1⟩)
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-76, by norm_num [phi]⟩
    (by rw [show rOf 420 = 1 by decide, show sOf 420 = 132090 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨75, by norm_num [phi]⟩

private theorem np_420_5_136 :
    ¬ (modIdeal 420 (5 ^ 136) (pow_pos (by omega : 0 < 5) 136) 76547177609704018693400948000570006273376501056878193795960011512913612666451150838375567963686
      (by exact_mod_cast (⟨51043186089449366982127748709772329370942747219421531278417912876698265039695837373912365484664, by norm_num [polyA, rOf, sOf]⟩ : (5 : ℤ) ^ 136 ∣ polyA 420 76547177609704018693400948000570006273376501056878193795960011512913612666451150838375567963686))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 420) (KN := 5 ^ 136) (JN := 419) (CJ := 210)
    (by omega) (pow_pos (by omega : 0 < 5) 136) (by omega) (by norm_num)
    (by exact_mod_cast (⟨51043186089449366982127748709772329370942747219421531278417912876698265039695837373912365484664, by norm_num [polyA, rOf, sOf]⟩ : (5 : ℤ) ^ 136 ∣ polyA 420 76547177609704018693400948000570006273376501056878193795960011512913612666451150838375567963686))
    ⟨420, by norm_num [polyA, rOf, sOf]⟩
    (μ := ⟨-3974438697828059342424927327148205290868739039985, -15623073932396316311177974088065614629826438106⟩) (τ2 := ⟨2650235062731150574437058711516607037675774544874, 10417777570932104026551394840800014219532388785⟩)
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-17315714137544834767952987793894950747332436855, by norm_num [phi]⟩
    (by rw [show rOf 420 = 1 by decide, show sOf 420 = 132090 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨11546463848751533221987712716192386691593260596, by norm_num [phi]⟩

theorem gcd20_420_5_core {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((420 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (420 : ℤ) + 1) = 4 * (420 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 420) (sOf 420) γ = ((420 : ℤ) - 1) * (420 : ℤ) ^ (2 * t))
    (hR : ((420 : ℤ) - 1) ∣ phi ((420 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (5 : ℤ) ^ (2 * t) ∣ polyA 420 CA) (hCAc : (5 : ℤ) ∣ CA - root0 420)
    (hCBp : (84 : ℤ) ^ (2 * t) ∣ polyA 420 CB) (hCBc : (84 : ℤ) ∣ CB - root0 420)
    (hA : (5 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (84 : ℤ) ^ (2 * t) ∣ phi (conjRoot 420 CB) γ) : False := by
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
  · exact h2_gcd_nonprincipal_kill_core (y := 420) (A := 5) (B := 84) (d := 272) (g := 8)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) h0
        (ψ0 := ⟨-38949862190631421949122974987658362144578478735614809131480676288420154745232192709404624038661, -296968925229084842309576232104812481975758984272626512765957391297491875407874605632572726024⟩) (Cd := 65286850394901048728787883853096634831103548358476221789424362113489683755462318392151374509306272182100710203083309564917326751993721867557127023974525484916209594946265930596828937104311) (Cg := 385561)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨323452309086887888713044824258876681053146546086067388650627590159706995201397446379243336549877773900443992194750789409775915261982815077540407109426190233920230444470799202646999525908, by norm_num [polyA, rOf, sOf]⟩ ⟨13057370078980209745757576770619326966220709671695244357884872422697936751092463678430274901861254436420142040616661912983465350398744373511425404794905096983241918989253186119365787420820, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨-1471280725159638545717518658952721113216267274108254191958506433269273961000467720770836733, by norm_num [phi]⟩
        ⟨380562, by norm_num [polyA, rOf, sOf]⟩ ⟨77070, by norm_num [root0, alphaBar]⟩ np_420_5_8
  · exact h2_gcd_nonprincipal_kill_core (y := 420) (A := 5) (B := 84) (d := 272) (g := 136)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) h1
        (ψ0 := ⟨-38949862190631421949122974987658362144578478735614809131480676288420154745232192709404624038661, -296968925229084842309576232104812481975758984272626512765957391297491875407874605632572726024⟩) (Cd := 65286850394901048728787883853096634831103548358476221789424362113489683755462318392151374509306272182100710203083309564917326751993721867557127023974525484916209594946265930596828937104311) (Cg := 76547177609704018693400948000570006273376501056878193795960011512913612666451150838375567963686)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨323452309086887888713044824258876681053146546086067388650627590159706995201397446379243336549877773900443992194750789409775915261982815077540407109426190233920230444470799202646999525908, by norm_num [polyA, rOf, sOf]⟩ ⟨13057370078980209745757576770619326966220709671695244357884872422697936751092463678430274901861254436420142040616661912983465350398744373511425404794905096983241918989253186119365787420820, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨-1471280725159638545717518658952721113216267274108254191958506433269273961000467720770836733, by norm_num [phi]⟩
        ⟨51043186089449366982127748709772329370942747219421531278417912876698265039695837373912365484664, by norm_num [polyA, rOf, sOf]⟩ ⟨15309435521940803738680189600114001254675300211375638759192002302582722533290230167675113592695, by norm_num [root0, alphaBar]⟩ np_420_5_136

theorem gcd20_420_5_pos {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((420 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (420 : ℤ) + 1) = 4 * (420 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (5 : ℤ) ^ (2 * t) ∣ polyA 420 CA) (hCAc : (5 : ℤ) ∣ CA - root0 420)
    (hCBp : (84 : ℤ) ^ (2 * t) ∣ polyA 420 CB) (hCBc : (84 : ℤ) ∣ CB - root0 420)
    (hA : (5 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 420 x))
    (hB : (84 : ℤ) ^ (2 * t) ∣ phi (conjRoot 420 CB) (gammaElt 420 x)) : False :=
  gcd20_420_5_core ht ht2520 hsol (Or.inl (gammaElt_y 420 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 420 x; have hy1 := gammaElt_y 420 x
       rw [show rOf 420 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

theorem gcd20_420_5_neg {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((420 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (420 : ℤ) + 1) = 4 * (420 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (5 : ℤ) ^ (2 * t) ∣ polyA 420 CA) (hCAc : (5 : ℤ) ∣ CA - root0 420)
    (hCBp : (84 : ℤ) ^ (2 * t) ∣ polyA 420 CB) (hCBc : (84 : ℤ) ∣ CB - root0 420)
    (hA : (5 : ℤ) ^ (2 * t) ∣ phi (conjRoot 420 CA) (gammaElt 420 x))
    (hB : (84 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 420 x)) : False :=
  gcd20_420_5_core ht ht2520 hsol (γ := QuadElt.conj (rOf 420) (gammaElt 420 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 420 x; have hy1 := gammaElt_y 420 x
       rw [show rOf 420 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 420 - conjRoot 420 CB = CB by dsimp [conjRoot]; ring]; exact hB)

private theorem np_1260_28_8 :
    ¬ (modIdeal 1260 (28 ^ 8) (pow_pos (by omega : 0 < 28) 8) 97864226727
      (by exact_mod_cast (⟨25350334077, by norm_num [polyA, rOf, sOf]⟩ : (28 : ℤ) ^ 8 ∣ polyA 1260 97864226727))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 1260) (KN := 28 ^ 8) (JN := 798) (CJ := 238)
    (by omega) (pow_pos (by omega : 0 < 28) 8) (by omega) (by norm_num)
    (by exact_mod_cast (⟨25350334077, by norm_num [polyA, rOf, sOf]⟩ : (28 : ℤ) ^ 8 ∣ polyA 1260 97864226727))
    ⟨1562, by norm_num [polyA, rOf, sOf]⟩
    (μ := ⟨-3574858, 15577⟩) (τ2 := ⟨926016, -4035⟩)
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨166, by norm_num [phi]⟩
    (by rw [show rOf 1260 = 1 by decide, show sOf 1260 = 1190070 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨-43, by norm_num [phi]⟩

theorem gcd20_1260_28_core {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1260 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1260 : ℤ) + 1) = 4 * (1260 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 1260) (sOf 1260) γ = ((1260 : ℤ) - 1) * (1260 : ℤ) ^ (2 * t))
    (hR : ((1260 : ℤ) - 1) ∣ phi ((1260 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (28 : ℤ) ^ (2 * t) ∣ polyA 1260 CA) (hCAc : (28 : ℤ) ∣ CA - root0 1260)
    (hCBp : (45 : ℤ) ^ (2 * t) ∣ polyA 1260 CB) (hCBc : (45 : ℤ) ∣ CB - root0 1260)
    (hA : (28 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (45 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1260 CB) γ) : False := by
  have hcase : Nat.gcd (8 * t) 48 = 8 := by
    have h8 : Nat.gcd (8 * t) 48 = 8 * Nat.gcd t 6 := by
      rw [show 48 = 8 * 6 by norm_num, Nat.gcd_mul_left]
    set g0 := Nat.gcd t 6 with hg0
    have hdvd_t : g0 ∣ t := Nat.gcd_dvd_left t 6
    have hdvd_m : g0 ∣ 6 := Nat.gcd_dvd_right t 6
    have hle : g0 ≤ 6 := Nat.le_of_dvd (by omega) hdvd_m
    rw [h8]
    interval_cases g0 <;> omega
  exact h2_gcd_nonprincipal_kill_core (y := 1260) (A := 28) (B := 45) (d := 48) (g := 8)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hcase
        (ψ0 := ⟨13151049953632801431069022974733231, 47933769892913423461907766440775⟩) (Cd := 1115054671310069846897353246533947685007316037627704925025048372746151) (Cg := 97864226727)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨427569598960572645486255597520397668412025486474568024932914471440395, by norm_num [polyA, rOf, sOf]⟩ ⟨39823381118216780246334044519069560178832715629560890179466013312340, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨18380285108085244264389307512046, by norm_num [phi]⟩
        ⟨25350334077, by norm_num [polyA, rOf, sOf]⟩ ⟨3495150932, by norm_num [root0, alphaBar]⟩ np_1260_28_8

theorem gcd20_1260_28_pos {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1260 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1260 : ℤ) + 1) = 4 * (1260 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (28 : ℤ) ^ (2 * t) ∣ polyA 1260 CA) (hCAc : (28 : ℤ) ∣ CA - root0 1260)
    (hCBp : (45 : ℤ) ^ (2 * t) ∣ polyA 1260 CB) (hCBc : (45 : ℤ) ∣ CB - root0 1260)
    (hA : (28 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 1260 x))
    (hB : (45 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1260 CB) (gammaElt 1260 x)) : False :=
  gcd20_1260_28_core ht ht2520 hsol (Or.inl (gammaElt_y 1260 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1260 x; have hy1 := gammaElt_y 1260 x
       rw [show rOf 1260 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

theorem gcd20_1260_28_neg {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1260 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1260 : ℤ) + 1) = 4 * (1260 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (28 : ℤ) ^ (2 * t) ∣ polyA 1260 CA) (hCAc : (28 : ℤ) ∣ CA - root0 1260)
    (hCBp : (45 : ℤ) ^ (2 * t) ∣ polyA 1260 CB) (hCBc : (45 : ℤ) ∣ CB - root0 1260)
    (hA : (28 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1260 CA) (gammaElt 1260 x))
    (hB : (45 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 1260 x)) : False :=
  gcd20_1260_28_core ht ht2520 hsol (γ := QuadElt.conj (rOf 1260) (gammaElt 1260 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1260 x; have hy1 := gammaElt_y 1260 x
       rw [show rOf 1260 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 1260 - conjRoot 1260 CB = CB by dsimp [conjRoot]; ring]; exact hB)

private theorem np_1560_3_8 :
    ¬ (modIdeal 1560 (3 ^ 8) (pow_pos (by omega : 0 < 3) 8) 6037
      (by exact_mod_cast (⟨5832, by norm_num [polyA, rOf, sOf]⟩ : (3 : ℤ) ^ 8 ∣ polyA 1560 6037))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 1560) (KN := 3 ^ 8) (JN := 320) (CJ := 205)
    (by omega) (pow_pos (by omega : 0 < 3) 8) (by omega) (by norm_num)
    (by exact_mod_cast (⟨5832, by norm_num [polyA, rOf, sOf]⟩ : (3 : ℤ) ^ 8 ∣ polyA 1560 6037))
    ⟨5832, by norm_num [polyA, rOf, sOf]⟩
    (μ := ⟨-525, 1⟩) (τ2 := ⟨205, -1⟩)
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-1, by norm_num [phi]⟩
    (by rw [show rOf 1560 = 1 by decide, show sOf 1560 = 1824420 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨0, by norm_num [phi]⟩

theorem gcd20_1560_3_core {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1560 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1560 : ℤ) + 1) = 4 * (1560 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 1560) (sOf 1560) γ = ((1560 : ℤ) - 1) * (1560 : ℤ) ^ (2 * t))
    (hR : ((1560 : ℤ) - 1) ∣ phi ((1560 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 1560 CA) (hCAc : (3 : ℤ) ∣ CA - root0 1560)
    (hCBp : (520 : ℤ) ^ (2 * t) ∣ polyA 1560 CB) (hCBc : (520 : ℤ) ∣ CB - root0 1560)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (520 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1560 CB) γ) : False := by
  have hcase : Nat.gcd (8 * t) 400 = 8 := by
    have h8 : Nat.gcd (8 * t) 400 = 8 * Nat.gcd t 50 := by
      rw [show 400 = 8 * 50 by norm_num, Nat.gcd_mul_left]
    set g0 := Nat.gcd t 50 with hg0
    have hdvd_t : g0 ∣ t := Nat.gcd_dvd_left t 50
    have hdvd_m : g0 ∣ 50 := Nat.gcd_dvd_right t 50
    have hle : g0 ≤ 50 := Nat.le_of_dvd (by omega) hdvd_m
    rw [h8]
    interval_cases g0 <;> omega
  exact h2_gcd_nonprincipal_kill_core (y := 1560) (A := 3) (B := 520) (d := 400) (g := 8)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hcase
        (ψ0 := ⟨261567077632162934412482634673992337951739772844226350903430636136818076346745589995091522193079, 34124706778020685445461136504032241926509738647842734612900630080215144220568071670443399440⟩) (Cd := 5793368705017343758149312779232116548395587539241137652423027314581028541164535252181155450966023931734788471783552791697122984255409693483994451423145249630201534316525677692762787723506929) (Cg := 6037)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨475729902320986442372159702073688303222967309011971356671468862712567209038107697233614869802153448057257717507746652765303790348437750482084719577092693061506533847024724211281723798512532, by norm_num [polyA, rOf, sOf]⟩ ⟨1931122901672447919383104259744038849465195846413712550807675771527009513721511750727051816988674643911596157261184263899040994751803231161331483807715083210067178105508559230920929241168716, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨2802194068570245451070305392869319675046305734538340918207746339854741250111285268337080839, by norm_num [phi]⟩
        ⟨5832, by norm_num [polyA, rOf, sOf]⟩ ⟨1752, by norm_num [root0, alphaBar]⟩ np_1560_3_8

theorem gcd20_1560_3_pos {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1560 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1560 : ℤ) + 1) = 4 * (1560 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 1560 CA) (hCAc : (3 : ℤ) ∣ CA - root0 1560)
    (hCBp : (520 : ℤ) ^ (2 * t) ∣ polyA 1560 CB) (hCBc : (520 : ℤ) ∣ CB - root0 1560)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 1560 x))
    (hB : (520 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1560 CB) (gammaElt 1560 x)) : False :=
  gcd20_1560_3_core ht ht2520 hsol (Or.inl (gammaElt_y 1560 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1560 x; have hy1 := gammaElt_y 1560 x
       rw [show rOf 1560 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

theorem gcd20_1560_3_neg {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1560 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1560 : ℤ) + 1) = 4 * (1560 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 1560 CA) (hCAc : (3 : ℤ) ∣ CA - root0 1560)
    (hCBp : (520 : ℤ) ^ (2 * t) ∣ polyA 1560 CB) (hCBc : (520 : ℤ) ∣ CB - root0 1560)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1560 CA) (gammaElt 1560 x))
    (hB : (520 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 1560 x)) : False :=
  gcd20_1560_3_core ht ht2520 hsol (γ := QuadElt.conj (rOf 1560) (gammaElt 1560 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1560 x; have hy1 := gammaElt_y 1560 x
       rw [show rOf 1560 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 1560 - conjRoot 1560 CB = CB by dsimp [conjRoot]; ring]; exact hB)

private theorem np_1560_15_8 :
    ¬ (modIdeal 1560 (15 ^ 8) (pow_pos (by omega : 0 < 15) 8) 1361603806
      (by exact_mod_cast (⟨723388234, by norm_num [polyA, rOf, sOf]⟩ : (15 : ℤ) ^ 8 ∣ polyA 1560 1361603806))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 1560) (KN := 15 ^ 8) (JN := 1086) (CJ := 439)
    (by omega) (pow_pos (by omega : 0 < 15) 8) (by omega) (by norm_num)
    (by exact_mod_cast (⟨723388234, by norm_num [polyA, rOf, sOf]⟩ : (15 : ℤ) ^ 8 ∣ polyA 1560 1361603806))
    ⟨1857, by norm_num [polyA, rOf, sOf]⟩
    (μ := ⟨547065, -1167⟩) (τ2 := ⟨-290642, 620⟩)
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨32, by norm_num [phi]⟩
    (by rw [show rOf 1560 = 1 by decide, show sOf 1560 = 1824420 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨-17, by norm_num [phi]⟩

theorem gcd20_1560_15_core {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1560 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1560 : ℤ) + 1) = 4 * (1560 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 1560) (sOf 1560) γ = ((1560 : ℤ) - 1) * (1560 : ℤ) ^ (2 * t))
    (hR : ((1560 : ℤ) - 1) ∣ phi ((1560 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (15 : ℤ) ^ (2 * t) ∣ polyA 1560 CA) (hCAc : (15 : ℤ) ∣ CA - root0 1560)
    (hCBp : (104 : ℤ) ^ (2 * t) ∣ polyA 1560 CB) (hCBc : (104 : ℤ) ∣ CB - root0 1560)
    (hA : (15 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (104 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1560 CB) γ) : False := by
  have hcase : Nat.gcd (8 * t) 80 = 8 := by
    have h8 : Nat.gcd (8 * t) 80 = 8 * Nat.gcd t 10 := by
      rw [show 80 = 8 * 10 by norm_num, Nat.gcd_mul_left]
    set g0 := Nat.gcd t 10 with hg0
    have hdvd_t : g0 ∣ t := Nat.gcd_dvd_left t 10
    have hdvd_m : g0 ∣ 10 := Nat.gcd_dvd_right t 10
    have hle : g0 ≤ 10 := Nat.le_of_dvd (by omega) hdvd_m
    rw [h8]
    interval_cases g0 <;> omega
  exact h2_gcd_nonprincipal_kill_core (y := 1560) (A := 15) (B := 104) (d := 80) (g := 8)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hcase
        (ψ0 := ⟨110027008187875158904802640455686125111387499081, -8157808359605439730963038404932034273405776⟩) (Cd := 888657717726369203469909340305735048875294487093234737336632080397748706783665678780840510056) (Cg := 1361603806)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨64590449879436117535179295728429093465581357812016668516623381440020897259278222436110690940, by norm_num [polyA, rOf, sOf]⟩ ⟨59243847848424613564660622687049003258352965806215649155775472026516580452244378585389367285, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨-592935279204299308378080923074532601510199, by norm_num [phi]⟩
        ⟨723388234, by norm_num [polyA, rOf, sOf]⟩ ⟨90773535, by norm_num [root0, alphaBar]⟩ np_1560_15_8

theorem gcd20_1560_15_pos {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1560 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1560 : ℤ) + 1) = 4 * (1560 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (15 : ℤ) ^ (2 * t) ∣ polyA 1560 CA) (hCAc : (15 : ℤ) ∣ CA - root0 1560)
    (hCBp : (104 : ℤ) ^ (2 * t) ∣ polyA 1560 CB) (hCBc : (104 : ℤ) ∣ CB - root0 1560)
    (hA : (15 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 1560 x))
    (hB : (104 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1560 CB) (gammaElt 1560 x)) : False :=
  gcd20_1560_15_core ht ht2520 hsol (Or.inl (gammaElt_y 1560 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1560 x; have hy1 := gammaElt_y 1560 x
       rw [show rOf 1560 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

theorem gcd20_1560_15_neg {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1560 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1560 : ℤ) + 1) = 4 * (1560 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (15 : ℤ) ^ (2 * t) ∣ polyA 1560 CA) (hCAc : (15 : ℤ) ∣ CA - root0 1560)
    (hCBp : (104 : ℤ) ^ (2 * t) ∣ polyA 1560 CB) (hCBc : (104 : ℤ) ∣ CB - root0 1560)
    (hA : (15 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1560 CA) (gammaElt 1560 x))
    (hB : (104 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 1560 x)) : False :=
  gcd20_1560_15_core ht ht2520 hsol (γ := QuadElt.conj (rOf 1560) (gammaElt 1560 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1560 x; have hy1 := gammaElt_y 1560 x
       rw [show rOf 1560 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 1560 - conjRoot 1560 CB = CB by dsimp [conjRoot]; ring]; exact hB)

#print axioms gcd20_132_3_core
#print axioms gcd20_132_3_pos
#print axioms gcd20_132_3_neg
#print axioms gcd20_132_4_core
#print axioms gcd20_132_4_pos
#print axioms gcd20_132_4_neg
#print axioms gcd20_240_3_core
#print axioms gcd20_240_3_pos
#print axioms gcd20_240_3_neg
#print axioms gcd20_240_5_core
#print axioms gcd20_240_5_pos
#print axioms gcd20_240_5_neg
#print axioms gcd20_420_3_core
#print axioms gcd20_420_3_pos
#print axioms gcd20_420_3_neg
#print axioms gcd20_420_4_core
#print axioms gcd20_420_4_pos
#print axioms gcd20_420_4_neg
#print axioms gcd20_420_5_core
#print axioms gcd20_420_5_pos
#print axioms gcd20_420_5_neg
#print axioms gcd20_1260_28_core
#print axioms gcd20_1260_28_pos
#print axioms gcd20_1260_28_neg
#print axioms gcd20_1560_3_core
#print axioms gcd20_1560_3_pos
#print axioms gcd20_1560_3_neg
#print axioms gcd20_1560_15_core
#print axioms gcd20_1560_15_pos
#print axioms gcd20_1560_15_neg

end Lane175x7Gcd20Batch1
