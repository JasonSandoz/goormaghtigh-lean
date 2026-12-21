import Mathlib.Tactic.NormNum
import Mathlib.Tactic.IntervalCases
import quad_ideal_bridge
import hensel_split
import qadic_aligned_jay
import composite_helpers
import Mathlib.Tactic.Ext

/-!
# Auto-generated Track B certificates for all 19 composite bases in [6, 39]
# + complete Track B closure (`3 ≤ a ≤ 39`, odd `M = 2k + 1 ≥ 5`).
-/

namespace GoormaghtighTrackB

open GoormaghtighQuadBridge
open GoormaghtighHensel
open GoormaghtighQAdic
open GoormaghtighCompositeHelpers


theorem base_6_impossible {b k : ℕ} (hk : 2 ≤ k)
    (hsol : ((6 : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * 6 + 1)
        = 4 * (6 : ℤ) ^ (2 * k + 1)) : False := by
  have hr : rOf 6 = 1 := by decide
  have hs : sOf 6 = 24 := by decide
  have hroot : root0 6 = 4 := by decide
  refine two_prime_ruleA_impossible (a := 6) (p1 := 2) (e1 := 1)
    (p2 := 3) (e2 := 1) (s := 2) (JN := 5)
    (Ct := 88) (Cs := 8) (CJ := 3)
    (ψ0 := ⟨8, -3⟩) (μ := ⟨7, 1⟩) (τ2 := ⟨-5, 0⟩)
    (by omega) hk (by norm_num) (by omega) (by norm_num) (by omega)
    (by decide) (by norm_num) (by omega) (by omega) (by omega)
    ⟨30, by rw [polyA, hr, hs]; norm_num⟩
    ⟨42, by rw [hroot]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨-1, by dsimp [phi] <;> norm_num⟩
    ⟨5, by rw [polyA, hr, hs]; norm_num⟩
    ⟨2, by rw [hroot]; norm_num⟩
    ⟨6, by rw [polyA, hr, hs]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨2, by dsimp [phi] <;> norm_num⟩
    (by rw [hr, hs]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨-1, by dsimp [phi] <;> norm_num⟩ hsol

theorem base_10_impossible {b k : ℕ} (hk : 2 ≤ k)
    (hsol : ((10 : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * 10 + 1)
        = 4 * (10 : ℤ) ^ (2 * k + 1)) : False := by
  have hr : rOf 10 = 1 := by decide
  have hs : sOf 10 = 70 := by decide
  have hroot : root0 10 = 6 := by decide
  refine two_prime_ruleA_impossible (a := 10) (p1 := 2) (e1 := 1)
    (p2 := 5) (e2 := 1) (s := 3) (JN := 9)
    (Ct := 810) (Cs := 42) (CJ := 5)
    (ψ0 := ⟨-46, -5⟩) (μ := ⟨-23, 1⟩) (τ2 := ⟨14, -1⟩)
    (by omega) hk (by norm_num) (by omega) (by norm_num) (by omega)
    (by decide) (by norm_num) (by omega) (by omega) (by omega)
    ⟨160, by rw [polyA, hr, hs]; norm_num⟩
    ⟨402, by rw [hroot]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨-1, by dsimp [phi] <;> norm_num⟩
    ⟨28, by rw [polyA, hr, hs]; norm_num⟩
    ⟨18, by rw [hroot]; norm_num⟩
    ⟨10, by rw [polyA, hr, hs]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨-2, by dsimp [phi] <;> norm_num⟩
    (by rw [hr, hs]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨1, by dsimp [phi] <;> norm_num⟩ hsol

theorem base_12_impossible {b k : ℕ} (hk : 2 ≤ k)
    (hsol : ((12 : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * 12 + 1)
        = 4 * (12 : ℤ) ^ (2 * k + 1)) : False := by
  have hr : rOf 12 = 1 := by decide
  have hs : sOf 12 = 102 := by decide
  have hroot : root0 12 = 7 := by decide
  refine two_prime_ruleA_impossible (a := 12) (p1 := 3) (e1 := 1)
    (p2 := 2) (e2 := 2) (s := 2) (JN := 11)
    (Ct := 4102) (Cs := 52) (CJ := 6)
    (ψ0 := ⟨-11, 8⟩) (μ := ⟨21, 2⟩) (τ2 := ⟨-16, -1⟩)
    (by omega) hk (by norm_num) (by omega) (by norm_num) (by omega)
    (by decide) (by norm_num) (by omega) (by omega) (by omega)
    ⟨2564, by rw [polyA, hr, hs]; norm_num⟩
    ⟨1365, by rw [hroot]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨5, by dsimp [phi] <;> norm_num⟩
    ⟨34, by rw [polyA, hr, hs]; norm_num⟩
    ⟨15, by rw [hroot]; norm_num⟩
    ⟨12, by rw [polyA, hr, hs]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨3, by dsimp [phi] <;> norm_num⟩
    (by rw [hr, hs]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨-2, by dsimp [phi] <;> norm_num⟩ hsol

theorem base_14_impossible {b k : ℕ} (hk : 2 ≤ k)
    (hsol : ((14 : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * 14 + 1)
        = 4 * (14 : ℤ) ^ (2 * k + 1)) : False := by
  have hr : rOf 14 = 1 := by decide
  have hs : sOf 14 = 140 := by decide
  have hroot : root0 14 = 8 := by decide
  refine two_prime_ruleA_impossible (a := 14) (p1 := 2) (e1 := 1)
    (p2 := 7) (e2 := 1) (s := 4) (JN := 13)
    (Ct := 59292) (Cs := 156) (CJ := 7)
    (ψ0 := ⟨52, 21⟩) (μ := ⟨-47, 3⟩) (τ2 := ⟨27, -2⟩)
    (by omega) hk (by norm_num) (by omega) (by norm_num) (by omega)
    (by decide) (by norm_num) (by omega) (by omega) (by omega)
    ⟨53642, by rw [polyA, hr, hs]; norm_num⟩
    ⟨29642, by rw [hroot]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨19, by dsimp [phi] <;> norm_num⟩
    ⟨95, by rw [polyA, hr, hs]; norm_num⟩
    ⟨74, by rw [hroot]; norm_num⟩
    ⟨14, by rw [polyA, hr, hs]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨-2, by dsimp [phi] <;> norm_num⟩
    (by rw [hr, hs]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨1, by dsimp [phi] <;> norm_num⟩ hsol

theorem base_15_impossible {b k : ℕ} (hk : 2 ≤ k)
    (hsol : ((15 : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * 15 + 1)
        = 4 * (15 : ℤ) ^ (2 * k + 1)) : False := by
  have hr : rOf 15 = 0 := by decide
  have hs : sOf 15 = 161 := by decide
  have hroot : root0 15 = 8 := by decide
  refine two_prime_ruleA_impossible (a := 15) (p1 := 3) (e1 := 1)
    (p2 := 5) (e2 := 1) (s := 2) (JN := 2)
    (Ct := 80) (Cs := 80) (CJ := 1)
    (ψ0 := ⟨80, -1⟩) (μ := ⟨-1, 1⟩) (τ2 := ⟨-1, -1⟩)
    (by omega) hk (by norm_num) (by omega) (by norm_num) (by omega)
    (by decide) (by norm_num) (by omega) (by omega) (by omega)
    ⟨1, by rw [polyA, hr, hs]; norm_num⟩
    ⟨24, by rw [hroot]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨0, by dsimp [phi] <;> norm_num⟩
    ⟨81, by rw [polyA, hr, hs]; norm_num⟩
    ⟨24, by rw [hroot]; norm_num⟩
    ⟨81, by rw [polyA, hr, hs]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨0, by dsimp [phi] <;> norm_num⟩
    (by rw [hr, hs]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨-1, by dsimp [phi] <;> norm_num⟩ hsol

theorem base_18_impossible {b k : ℕ} (hk : 2 ≤ k)
    (hsol : ((18 : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * 18 + 1)
        = 4 * (18 : ℤ) ^ (2 * k + 1)) : False := by
  have hr : rOf 18 = 1 := by decide
  have hs : sOf 18 = 234 := by decide
  have hroot : root0 18 = 10 := by decide
  have hg1 : gamma1 18 = ⟨8, 1⟩ := by decide
  have haE : alphaElt 18 = ⟨9, 1⟩ := by decide
  refine two_prime_ruleB_prime_impossible (a := 18) (p1 := 2) (e1 := 1)
    (p2 := 3) (e2 := 2) (t0 := 3) (q := 7) (eq := 1)
    (s := 1) (JN := 4)
    (Ct := 5422) (Cs := 2) (CJ := 2) (g := 4759)
    (ψ0 := ⟨-118, -3⟩) (Ψ := ⟨73890, -4759⟩) (Φ := ⟨-9416538, 40037467⟩)
    (μ := ⟨4, 0⟩) (τ2 := ⟨-2, 1⟩)
    (by omega) hk (by norm_num) (by omega) (by norm_num) (by omega)
    (by decide) (by norm_num) (by norm_num) (by omega) (by norm_num) (by norm_num)
    (by omega) (by omega)
    ⟨1794, by rw [polyA, hr, hs]; norm_num⟩
    ⟨2706, by rw [hroot]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨-1, by dsimp [phi] <;> norm_num⟩
    ⟨59, by rw [polyA, hr, hs]; norm_num⟩
    ⟨-4, by rw [hroot]; norm_num⟩
    ⟨59, by rw [polyA, hr, hs]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨1, by dsimp [phi] <;> norm_num⟩
    (by rw [hr, hs]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨0, by dsimp [phi] <;> norm_num⟩
    (by rw [hr, hs, hg1, haE]; apply QuadElt.ext <;> norm_num [powElt, QuadElt.mul, QuadElt.conj, QuadElt.smul])
    (by rw [hr, hs, haE]; apply QuadElt.ext <;> norm_num [powElt, QuadElt.mul, QuadElt.smul])
    (by omega) ⟨-1, by norm_num⟩ ⟨8413, by norm_num⟩ hsol

theorem base_20_impossible {b k : ℕ} (hk : 2 ≤ k)
    (hsol : ((20 : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * 20 + 1)
        = 4 * (20 : ℤ) ^ (2 * k + 1)) : False := by
  have hr : rOf 20 = 1 := by decide
  have hs : sOf 20 = 290 := by decide
  have hroot : root0 20 = 11 := by decide
  refine two_prime_ruleA_impossible (a := 20) (p1 := 2) (e1 := 2)
    (p2 := 5) (e2 := 1) (s := 2) (JN := 19)
    (Ct := 48059) (Cs := 187) (CJ := 10)
    (ψ0 := ⟨-11, -15⟩) (μ := ⟨-46, -3⟩) (τ2 := ⟨37, 2⟩)
    (by omega) hk (by norm_num) (by omega) (by norm_num) (by omega)
    (by decide) (by norm_num) (by omega) (by omega) (by omega)
    ⟨35242, by rw [polyA, hr, hs]; norm_num⟩
    ⟨12012, by rw [hroot]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨-11, by dsimp [phi] <;> norm_num⟩
    ⟨137, by rw [polyA, hr, hs]; norm_num⟩
    ⟨44, by rw [hroot]; norm_num⟩
    ⟨20, by rw [polyA, hr, hs]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨-4, by dsimp [phi] <;> norm_num⟩
    (by rw [hr, hs]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨3, by dsimp [phi] <;> norm_num⟩ hsol

theorem base_21_impossible {b k : ℕ} (hk : 2 ≤ k)
    (hsol : ((21 : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * 21 + 1)
        = 4 * (21 : ℤ) ^ (2 * k + 1)) : False := by
  have hr : rOf 21 = 0 := by decide
  have hs : sOf 21 = 320 := by decide
  have hroot : root0 21 = 11 := by decide
  refine two_prime_ruleA_impossible (a := 21) (p1 := 3) (e1 := 1)
    (p2 := 7) (e2 := 1) (s := 2) (JN := 4)
    (Ct := 6482) (Cs := 2) (CJ := 2)
    (ψ0 := ⟨-79, -1⟩) (μ := ⟨2, 1⟩) (τ2 := ⟨-4, 0⟩)
    (by omega) hk (by norm_num) (by omega) (by norm_num) (by omega)
    (by decide) (by norm_num) (by omega) (by omega) (by omega)
    ⟨6404, by rw [polyA, hr, hs]; norm_num⟩
    ⟨2157, by rw [hroot]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨-1, by dsimp [phi] <;> norm_num⟩
    ⟨4, by rw [polyA, hr, hs]; norm_num⟩
    ⟨-3, by rw [hroot]; norm_num⟩
    ⟨81, by rw [polyA, hr, hs]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨1, by dsimp [phi] <;> norm_num⟩
    (by rw [hr, hs]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨-1, by dsimp [phi] <;> norm_num⟩ hsol

theorem base_22_impossible {b k : ℕ} (hk : 2 ≤ k)
    (hsol : ((22 : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * 22 + 1)
        = 4 * (22 : ℤ) ^ (2 * k + 1)) : False := by
  have hr : rOf 22 = 1 := by decide
  have hs : sOf 22 = 352 := by decide
  have hroot : root0 22 = 12 := by decide
  refine two_prime_ruleA_impossible (a := 22) (p1 := 2) (e1 := 1)
    (p2 := 11) (e2 := 1) (s := 3) (JN := 21)
    (Ct := 1376) (Cs := 32) (CJ := 11)
    (ψ0 := ⟨32, -3⟩) (μ := ⟨31, 1⟩) (τ2 := ⟨-21, 0⟩)
    (by omega) hk (by norm_num) (by omega) (by norm_num) (by omega)
    (by decide) (by norm_num) (by omega) (by omega) (by omega)
    ⟨462, by rw [polyA, hr, hs]; norm_num⟩
    ⟨682, by rw [hroot]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨-1, by dsimp [phi] <;> norm_num⟩
    ⟨21, by rw [polyA, hr, hs]; norm_num⟩
    ⟨10, by rw [hroot]; norm_num⟩
    ⟨22, by rw [polyA, hr, hs]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨2, by dsimp [phi] <;> norm_num⟩
    (by rw [hr, hs]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨-1, by dsimp [phi] <;> norm_num⟩ hsol

theorem base_24_impossible {b k : ℕ} (hk : 2 ≤ k)
    (hsol : ((24 : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * 24 + 1)
        = 4 * (24 : ℤ) ^ (2 * k + 1)) : False := by
  have hr : rOf 24 = 1 := by decide
  have hs : sOf 24 = 420 := by decide
  have hroot : root0 24 = 13 := by decide
  have hg1 : gamma1 24 = ⟨11, 1⟩ := by decide
  have haE : alphaElt 24 = ⟨12, 1⟩ := by decide
  refine two_prime_ruleB_prime_impossible (a := 24) (p1 := 3) (e1 := 1)
    (p2 := 2) (e2 := 3) (t0 := 6) (q := 13) (eq := 1)
    (s := 1) (JN := 9)
    (Ct := 693373463554) (Cs := 4) (CJ := 4) (g := 199105619)
    (ψ0 := ⟨1588441, 5048⟩) (Ψ := ⟨1975469276, -199105619⟩) (Φ := ⟨554243525951163628, 32478739935197849⟩)
    (μ := ⟨9, 0⟩) (τ2 := ⟨-4, 1⟩)
    (by omega) hk (by norm_num) (by omega) (by norm_num) (by omega)
    (by decide) (by norm_num) (by norm_num) (by omega) (by norm_num) (by norm_num)
    (by omega) (by omega)
    ⟨189139314358, by rw [polyA, hr, hs]; norm_num⟩
    ⟨231124487847, by rw [hroot]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨1377, by dsimp [phi] <;> norm_num⟩
    ⟨48, by rw [polyA, hr, hs]; norm_num⟩
    ⟨-3, by rw [hroot]; norm_num⟩
    ⟨48, by rw [polyA, hr, hs]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨1, by dsimp [phi] <;> norm_num⟩
    (by rw [hr, hs]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨0, by dsimp [phi] <;> norm_num⟩
    (by rw [hr, hs, hg1, haE]; apply QuadElt.ext <;> norm_num [powElt, QuadElt.mul, QuadElt.conj, QuadElt.smul])
    (by rw [hr, hs, haE]; apply QuadElt.ext <;> norm_num [powElt, QuadElt.mul, QuadElt.smul])
    (by omega) ⟨-1, by norm_num⟩ ⟨163123171, by norm_num⟩ hsol

theorem base_26_impossible {b k : ℕ} (hk : 2 ≤ k)
    (hsol : ((26 : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * 26 + 1)
        = 4 * (26 : ℤ) ^ (2 * k + 1)) : False := by
  have hr : rOf 26 = 1 := by decide
  have hs : sOf 26 = 494 := by decide
  have hroot : root0 26 = 14 := by decide
  refine two_prime_ruleA_impossible (a := 26) (p1 := 2) (e1 := 1)
    (p2 := 13) (e2 := 1) (s := 5) (JN := 25)
    (Ct := 549298) (Cs := 434) (CJ := 13)
    (ψ0 := ⟨922, -21⟩) (μ := ⟨41, -7⟩) (τ2 := ⟨-14, 3⟩)
    (by omega) hk (by norm_num) (by omega) (by norm_num) (by omega)
    (by decide) (by norm_num) (by omega) (by omega) (by omega)
    ⟨287750, by rw [polyA, hr, hs]; norm_num⟩
    ⟨274642, by rw [hroot]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨-11, by dsimp [phi] <;> norm_num⟩
    ⟨184, by rw [polyA, hr, hs]; norm_num⟩
    ⟨210, by rw [hroot]; norm_num⟩
    ⟨26, by rw [polyA, hr, hs]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨-2, by dsimp [phi] <;> norm_num⟩
    (by rw [hr, hs]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨1, by dsimp [phi] <;> norm_num⟩ hsol

theorem base_28_impossible {b k : ℕ} (hk : 2 ≤ k)
    (hsol : ((28 : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * 28 + 1)
        = 4 * (28 : ℤ) ^ (2 * k + 1)) : False := by
  have hr : rOf 28 = 1 := by decide
  have hs : sOf 28 = 574 := by decide
  have hroot : root0 28 = 15 := by decide
  have hg1 : gamma1 28 = ⟨13, 1⟩ := by decide
  have haE : alphaElt 28 = ⟨14, 1⟩ := by decide
  refine two_prime_ruleB_prime_impossible (a := 28) (p1 := 2) (e1 := 2)
    (p2 := 7) (e2 := 1) (t0 := 4) (q := 3) (eq := 2)
    (s := 3) (JN := 9)
    (Ct := 45350400191) (Cs := 191) (CJ := 8) (g := 318655)
    (ψ0 := ⟨-245909, 4011⟩) (Ψ := ⟨15237761, -318655⟩) (Φ := ⟨-6440919300473, 355912461255⟩)
    (μ := ⟨190, 1⟩) (τ2 := ⟨-9, 0⟩)
    (by omega) hk (by norm_num) (by omega) (by norm_num) (by omega)
    (by decide) (by norm_num) (by norm_num) (by omega) (by norm_num) (by norm_num)
    (by omega) (by omega)
    ⟨29928324474, by rw [polyA, hr, hs]; norm_num⟩
    ⟨11337600044, by rw [hroot]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨2647, by dsimp [phi] <;> norm_num⟩
    ⟨9, by rw [polyA, hr, hs]; norm_num⟩
    ⟨44, by rw [hroot]; norm_num⟩
    ⟨70, by rw [polyA, hr, hs]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨22, by dsimp [phi] <;> norm_num⟩
    (by rw [hr, hs]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨-1, by dsimp [phi] <;> norm_num⟩
    (by rw [hr, hs, hg1, haE]; apply QuadElt.ext <;> norm_num [powElt, QuadElt.mul, QuadElt.conj, QuadElt.smul])
    (by rw [hr, hs, haE]; apply QuadElt.ext <;> norm_num [powElt, QuadElt.mul, QuadElt.smul])
    (by omega) ⟨-1, by norm_num⟩ ⟨1116921, by norm_num⟩ hsol

theorem base_30_impossible {b k : ℕ} (hk : 2 ≤ k)
    (hsol : ((30 : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * 30 + 1)
        = 4 * (30 : ℤ) ^ (2 * k + 1)) : False := by
  have hr : rOf 30 = 1 := by decide
  have hs : sOf 30 = 660 := by decide
  have hroot : root0 30 = 16 := by decide
  have hg1 : gamma1 30 = ⟨14, 1⟩ := by decide
  have haE : alphaElt 30 = ⟨15, 1⟩ := by decide
  refine three_prime_aligned_of_kill (a := 30) (p1 := 2) (e1 := 1) (p2 := 3) (e2 := 1)
    (p3 := 5) (e3 := 1) (by omega) hk (by norm_num) (by omega) (by norm_num) (by omega)
    (by norm_num) (by omega) (by decide) (by decide) (by decide) (by norm_num) hsol
    ?_ ?_ ?_ ?_ ?_ ?_
  ·
    intro CA CB hCA_p hCA_c hCB_p hCB_c hAm hBm
    have hnp : ¬ (modIdeal 30 (2 ^ (2 * 8)) (pow_pos (by omega : 0 < 2) _) 17316
        (by exact_mod_cast (⟨4575, by rw [polyA, hr, hs]; norm_num⟩ : (2 : ℤ) ^ (2 * 8) ∣ polyA 30 17316))).IsPrincipal :=
      nonprincipal_modIdeal_of_reduced (a := 30) (KN := 2 ^ (2 * 8)) (JN := 29) (CK := 17316) (CJ := 15)
        (μ := ⟨191, 53⟩) (τ2 := ⟨-51, -14⟩) (by omega) _ (by omega) (by omega)
        (by exact_mod_cast (⟨4575, by rw [polyA, hr, hs]; norm_num⟩ : (2 : ℤ) ^ (2 * 8) ∣ polyA 30 17316))
        ⟨30, by rw [polyA, hr, hs]; norm_num⟩
        (by rw [hr, hs]; norm_num [QuadElt.norm])
        ⟨34, by dsimp [phi] <;> norm_num⟩
        (by rw [hr, hs]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
        ⟨-9, by dsimp [phi] <;> norm_num⟩
    exact ruleA_kill_pos (a := 30) (A := 2) (B := 15) (s := 8)
      (by omega) (by norm_num) (by decide) (by omega) (by omega) hsol
      hCA_p hCA_c hCB_p hCB_c hAm hBm (ψ0 := ⟨61876, 795⟩) (Ct := 3814146980) (Cs := 17316)
      ⟨3387154355, by rw [polyA, hr, hs]; norm_num⟩
      ⟨1907073482, by rw [hroot]; norm_num⟩
      (by rw [hr, hs]; norm_num [QuadElt.norm])
      ⟨706, by dsimp [phi] <;> norm_num⟩
      ⟨4575, by rw [polyA, hr, hs]; norm_num⟩
      ⟨8650, by rw [hroot]; norm_num⟩ hnp
  ·
    intro CA CB hCA_p hCA_c hCB_p hCB_c hAm hBm
    have hnp : ¬ (modIdeal 30 (2 ^ (2 * 8)) (pow_pos (by omega : 0 < 2) _) 17316
        (by exact_mod_cast (⟨4575, by rw [polyA, hr, hs]; norm_num⟩ : (2 : ℤ) ^ (2 * 8) ∣ polyA 30 17316))).IsPrincipal :=
      nonprincipal_modIdeal_of_reduced (a := 30) (KN := 2 ^ (2 * 8)) (JN := 29) (CK := 17316) (CJ := 15)
        (μ := ⟨191, 53⟩) (τ2 := ⟨-51, -14⟩) (by omega) _ (by omega) (by omega)
        (by exact_mod_cast (⟨4575, by rw [polyA, hr, hs]; norm_num⟩ : (2 : ℤ) ^ (2 * 8) ∣ polyA 30 17316))
        ⟨30, by rw [polyA, hr, hs]; norm_num⟩
        (by rw [hr, hs]; norm_num [QuadElt.norm])
        ⟨34, by dsimp [phi] <;> norm_num⟩
        (by rw [hr, hs]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
        ⟨-9, by dsimp [phi] <;> norm_num⟩
    exact ruleA_kill_neg (a := 30) (A := 2) (B := 15) (s := 8)
      (by omega) (by norm_num) (by decide) (by omega) (by omega) hsol
      hCA_p hCA_c hCB_p hCB_c hAm hBm (ψ0 := ⟨61876, 795⟩) (Ct := 3814146980) (Cs := 17316)
      ⟨3387154355, by rw [polyA, hr, hs]; norm_num⟩
      ⟨1907073482, by rw [hroot]; norm_num⟩
      (by rw [hr, hs]; norm_num [QuadElt.norm])
      ⟨706, by dsimp [phi] <;> norm_num⟩
      ⟨4575, by rw [polyA, hr, hs]; norm_num⟩
      ⟨8650, by rw [hroot]; norm_num⟩ hnp
  ·
    intro CA CB hCA_p hCA_c hCB_p hCB_c hAm hBm
    have hnp : ¬ (modIdeal 30 (3 ^ (2 * 8)) (pow_pos (by omega : 0 < 3) _) 31321438
        (by exact_mod_cast (⟨22789946, by rw [polyA, hr, hs]; norm_num⟩ : (3 : ℤ) ^ (2 * 8) ∣ polyA 30 31321438))).IsPrincipal :=
      nonprincipal_modIdeal_of_reduced (a := 30) (KN := 3 ^ (2 * 8)) (JN := 29) (CK := 31321438) (CJ := 15)
        (μ := ⟨34521, 268⟩) (τ2 := ⟨-25118, -195⟩) (by omega) _ (by omega) (by omega)
        (by exact_mod_cast (⟨22789946, by rw [polyA, hr, hs]; norm_num⟩ : (3 : ℤ) ^ (2 * 8) ∣ polyA 30 31321438))
        ⟨30, by rw [polyA, hr, hs]; norm_num⟩
        (by rw [hr, hs]; norm_num [QuadElt.norm])
        ⟨1329, by dsimp [phi] <;> norm_num⟩
        (by rw [hr, hs]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
        ⟨-967, by dsimp [phi] <;> norm_num⟩
    exact ruleA_kill_pos (a := 30) (A := 3) (B := 10) (s := 8)
      (by omega) (by norm_num) (by decide) (by omega) (by omega) hsol
      hCA_p hCA_c hCB_p hCB_c hAm hBm (ψ0 := ⟨40098989, -640520⟩) (Ct := 753830206128385) (Cs := 31321438)
      ⟨306666912260500, by rw [polyA, hr, hs]; norm_num⟩
      ⟨251276735376123, by rw [hroot]; norm_num⟩
      (by rw [hr, hs]; norm_num [QuadElt.norm])
      ⟨-260571, by dsimp [phi] <;> norm_num⟩
      ⟨22789946, by rw [polyA, hr, hs]; norm_num⟩
      ⟨10440474, by rw [hroot]; norm_num⟩ hnp
  ·
    intro CA CB hCA_p hCA_c hCB_p hCB_c hAm hBm
    have hnp : ¬ (modIdeal 30 (3 ^ (2 * 8)) (pow_pos (by omega : 0 < 3) _) 31321438
        (by exact_mod_cast (⟨22789946, by rw [polyA, hr, hs]; norm_num⟩ : (3 : ℤ) ^ (2 * 8) ∣ polyA 30 31321438))).IsPrincipal :=
      nonprincipal_modIdeal_of_reduced (a := 30) (KN := 3 ^ (2 * 8)) (JN := 29) (CK := 31321438) (CJ := 15)
        (μ := ⟨34521, 268⟩) (τ2 := ⟨-25118, -195⟩) (by omega) _ (by omega) (by omega)
        (by exact_mod_cast (⟨22789946, by rw [polyA, hr, hs]; norm_num⟩ : (3 : ℤ) ^ (2 * 8) ∣ polyA 30 31321438))
        ⟨30, by rw [polyA, hr, hs]; norm_num⟩
        (by rw [hr, hs]; norm_num [QuadElt.norm])
        ⟨1329, by dsimp [phi] <;> norm_num⟩
        (by rw [hr, hs]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
        ⟨-967, by dsimp [phi] <;> norm_num⟩
    exact ruleA_kill_neg (a := 30) (A := 3) (B := 10) (s := 8)
      (by omega) (by norm_num) (by decide) (by omega) (by omega) hsol
      hCA_p hCA_c hCB_p hCB_c hAm hBm (ψ0 := ⟨40098989, -640520⟩) (Ct := 753830206128385) (Cs := 31321438)
      ⟨306666912260500, by rw [polyA, hr, hs]; norm_num⟩
      ⟨251276735376123, by rw [hroot]; norm_num⟩
      (by rw [hr, hs]; norm_num [QuadElt.norm])
      ⟨-260571, by dsimp [phi] <;> norm_num⟩
      ⟨22789946, by rw [polyA, hr, hs]; norm_num⟩
      ⟨10440474, by rw [hroot]; norm_num⟩ hnp
  ·
    intro CA CB hCA_p hCA_c hCB_p hCB_c hAm hBm
    have hnp : ¬ (modIdeal 30 (5 ^ (2 * 2)) (pow_pos (by omega : 0 < 5) _) 491
        (by exact_mod_cast (⟨386, by rw [polyA, hr, hs]; norm_num⟩ : (5 : ℤ) ^ (2 * 2) ∣ polyA 30 491))).IsPrincipal :=
      nonprincipal_modIdeal_of_reduced (a := 30) (KN := 5 ^ (2 * 2)) (JN := 29) (CK := 491) (CJ := 15)
        (μ := ⟨-85, -4⟩) (τ2 := ⟨71, 3⟩) (by omega) _ (by omega) (by omega)
        (by exact_mod_cast (⟨386, by rw [polyA, hr, hs]; norm_num⟩ : (5 : ℤ) ^ (2 * 2) ∣ polyA 30 491))
        ⟨30, by rw [polyA, hr, hs]; norm_num⟩
        (by rw [hr, hs]; norm_num [QuadElt.norm])
        ⟨-5, by dsimp [phi] <;> norm_num⟩
        (by rw [hr, hs]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
        ⟨4, by dsimp [phi] <;> norm_num⟩
    exact ruleA_kill_pos (a := 30) (A := 5) (B := 6) (s := 2)
      (by omega) (by norm_num) (by decide) (by omega) (by omega) hsol
      hCA_p hCA_c hCB_p hCB_c hAm hBm (ψ0 := ⟨-91, -24⟩) (Ct := 309241) (Cs := 491)
      ⟨244812, by rw [polyA, hr, hs]; norm_num⟩
      ⟨61845, by rw [hroot]; norm_num⟩
      (by rw [hr, hs]; norm_num [QuadElt.norm])
      ⟨-19, by dsimp [phi] <;> norm_num⟩
      ⟨386, by rw [polyA, hr, hs]; norm_num⟩
      ⟨95, by rw [hroot]; norm_num⟩ hnp
  ·
    intro CA CB hCA_p hCA_c hCB_p hCB_c hAm hBm
    have hnp : ¬ (modIdeal 30 (5 ^ (2 * 2)) (pow_pos (by omega : 0 < 5) _) 491
        (by exact_mod_cast (⟨386, by rw [polyA, hr, hs]; norm_num⟩ : (5 : ℤ) ^ (2 * 2) ∣ polyA 30 491))).IsPrincipal :=
      nonprincipal_modIdeal_of_reduced (a := 30) (KN := 5 ^ (2 * 2)) (JN := 29) (CK := 491) (CJ := 15)
        (μ := ⟨-85, -4⟩) (τ2 := ⟨71, 3⟩) (by omega) _ (by omega) (by omega)
        (by exact_mod_cast (⟨386, by rw [polyA, hr, hs]; norm_num⟩ : (5 : ℤ) ^ (2 * 2) ∣ polyA 30 491))
        ⟨30, by rw [polyA, hr, hs]; norm_num⟩
        (by rw [hr, hs]; norm_num [QuadElt.norm])
        ⟨-5, by dsimp [phi] <;> norm_num⟩
        (by rw [hr, hs]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
        ⟨4, by dsimp [phi] <;> norm_num⟩
    exact ruleA_kill_neg (a := 30) (A := 5) (B := 6) (s := 2)
      (by omega) (by norm_num) (by decide) (by omega) (by omega) hsol
      hCA_p hCA_c hCB_p hCB_c hAm hBm (ψ0 := ⟨-91, -24⟩) (Ct := 309241) (Cs := 491)
      ⟨244812, by rw [polyA, hr, hs]; norm_num⟩
      ⟨61845, by rw [hroot]; norm_num⟩
      (by rw [hr, hs]; norm_num [QuadElt.norm])
      ⟨-19, by dsimp [phi] <;> norm_num⟩
      ⟨386, by rw [polyA, hr, hs]; norm_num⟩
      ⟨95, by rw [hroot]; norm_num⟩ hnp

theorem base_33_impossible {b k : ℕ} (hk : 2 ≤ k)
    (hsol : ((33 : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * 33 + 1)
        = 4 * (33 : ℤ) ^ (2 * k + 1)) : False := by
  have hr : rOf 33 = 0 := by decide
  have hs : sOf 33 = 800 := by decide
  have hroot : root0 33 = 17 := by decide
  refine two_prime_ruleA_impossible (a := 33) (p1 := 3) (e1 := 1)
    (p2 := 11) (e2 := 1) (s := 3) (JN := 4)
    (Ct := 231047) (Cs := 683) (CJ := 2)
    (ψ0 := ⟨329, 23⟩) (μ := ⟨-46, 1⟩) (τ2 := ⟨42, -1⟩)
    (by omega) hk (by norm_num) (by omega) (by norm_num) (by omega)
    (by decide) (by norm_num) (by omega) (by omega) (by omega)
    ⟨100449, by rw [polyA, hr, hs]; norm_num⟩
    ⟨77010, by rw [hroot]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨10, by dsimp [phi] <;> norm_num⟩
    ⟨641, by rw [polyA, hr, hs]; norm_num⟩
    ⟨222, by rw [hroot]; norm_num⟩
    ⟨201, by rw [polyA, hr, hs]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨-11, by dsimp [phi] <;> norm_num⟩
    (by rw [hr, hs]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨10, by dsimp [phi] <;> norm_num⟩ hsol

theorem base_34_impossible {b k : ℕ} (hk : 2 ≤ k)
    (hsol : ((34 : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * 34 + 1)
        = 4 * (34 : ℤ) ^ (2 * k + 1)) : False := by
  have hr : rOf 34 = 1 := by decide
  have hs : sOf 34 = 850 := by decide
  have hroot : root0 34 = 18 := by decide
  refine two_prime_ruleA_impossible (a := 34) (p1 := 2) (e1 := 1)
    (p2 := 17) (e2 := 1) (s := 5) (JN := 33)
    (Ct := 95414) (Cs := 182) (CJ := 17)
    (ψ0 := ⟨978, -11⟩) (μ := ⟨181, 1⟩) (τ2 := ⟨-33, 0⟩)
    (by omega) hk (by norm_num) (by omega) (by norm_num) (by omega)
    (by decide) (by norm_num) (by omega) (by omega) (by omega)
    ⟨8682, by rw [polyA, hr, hs]; norm_num⟩
    ⟨47698, by rw [hroot]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨-1, by dsimp [phi] <;> norm_num⟩
    ⟨33, by rw [polyA, hr, hs]; norm_num⟩
    ⟨82, by rw [hroot]; norm_num⟩
    ⟨34, by rw [polyA, hr, hs]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨6, by dsimp [phi] <;> norm_num⟩
    (by rw [hr, hs]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨-1, by dsimp [phi] <;> norm_num⟩ hsol

theorem base_35_impossible {b k : ℕ} (hk : 2 ≤ k)
    (hsol : ((35 : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * 35 + 1)
        = 4 * (35 : ℤ) ^ (2 * k + 1)) : False := by
  have hr : rOf 35 = 0 := by decide
  have hs : sOf 35 = 901 := by decide
  have hroot : root0 35 = 18 := by decide
  refine two_prime_ruleA_impossible (a := 35) (p1 := 5) (e1 := 1)
    (p2 := 7) (e2 := 1) (s := 3) (JN := 17)
    (Ct := 39534168) (Cs := 2918) (CJ := 0)
    (ψ0 := ⟨11511, -352⟩) (μ := ⟨187, -16⟩) (τ2 := ⟨-34, 3⟩)
    (by omega) hk (by norm_num) (by omega) (by norm_num) (by omega)
    (by decide) (by norm_num) (by omega) (by omega) (by omega)
    ⟨6401845, by rw [polyA, hr, hs]; norm_num⟩
    ⟨7906830, by rw [hroot]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨-57, by dsimp [phi] <;> norm_num⟩
    ⟨545, by rw [polyA, hr, hs]; norm_num⟩
    ⟨580, by rw [hroot]; norm_num⟩
    ⟨53, by rw [polyA, hr, hs]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨11, by dsimp [phi] <;> norm_num⟩
    (by rw [hr, hs]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨-2, by dsimp [phi] <;> norm_num⟩ hsol

theorem base_36_impossible {b k : ℕ} (hk : 2 ≤ k)
    (hsol : ((36 : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * 36 + 1)
        = 4 * (36 : ℤ) ^ (2 * k + 1)) : False := by
  have hr : rOf 36 = 1 := by decide
  have hs : sOf 36 = 954 := by decide
  have hroot : root0 36 = 19 := by decide
  have hg1 : gamma1 36 = ⟨17, 1⟩ := by decide
  have haE : alphaElt 36 = ⟨18, 1⟩ := by decide
  refine two_prime_ruleB_prime_impossible (a := 36) (p1 := 2) (e1 := 2)
    (p2 := 3) (e2 := 2) (t0 := 3) (q := 7) (eq := 1)
    (s := 1) (JN := 16)
    (Ct := 20229955) (Cs := 3) (CJ := 3) (g := 52079)
    (ψ0 := ⟨-12619, 345⟩) (Ψ := ⟨-368883, -52079⟩) (Φ := ⟨70039581435, -1175266793⟩)
    (μ := ⟨16, 0⟩) (τ2 := ⟨-3, 1⟩)
    (by omega) hk (by norm_num) (by omega) (by norm_num) (by omega)
    (by decide) (by norm_num) (by norm_num) (by omega) (by norm_num) (by norm_num)
    (by omega) (by omega)
    ⟨1524579, by rw [polyA, hr, hs]; norm_num⟩
    ⟨5057484, by rw [hroot]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨26, by dsimp [phi] <;> norm_num⟩
    ⟨60, by rw [polyA, hr, hs]; norm_num⟩
    ⟨-4, by rw [hroot]; norm_num⟩
    ⟨60, by rw [polyA, hr, hs]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨1, by dsimp [phi] <;> norm_num⟩
    (by rw [hr, hs]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨0, by dsimp [phi] <;> norm_num⟩
    (by rw [hr, hs, hg1, haE]; apply QuadElt.ext <;> norm_num [powElt, QuadElt.mul, QuadElt.conj, QuadElt.smul])
    (by rw [hr, hs, haE]; apply QuadElt.ext <;> norm_num [powElt, QuadElt.mul, QuadElt.smul])
    (by omega) ⟨-1, by norm_num⟩ ⟨-22567, by norm_num⟩ hsol

theorem base_38_impossible {b k : ℕ} (hk : 2 ≤ k)
    (hsol : ((38 : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * 38 + 1)
        = 4 * (38 : ℤ) ^ (2 * k + 1)) : False := by
  have hr : rOf 38 = 1 := by decide
  have hs : sOf 38 = 1064 := by decide
  have hroot : root0 38 = 20 := by decide
  have hg1 : gamma1 38 = ⟨18, 1⟩ := by decide
  have haE : alphaElt 38 = ⟨19, 1⟩ := by decide
  refine two_prime_ruleB_prime_impossible (a := 38) (p1 := 2) (e1 := 1)
    (p2 := 19) (e2 := 1) (t0 := 4) (q := 3) (eq := 2)
    (s := 3) (JN := 26)
    (Ct := 233064) (Cs := 40) (CJ := 25) (g := 1505899)
    (ψ0 := ⟨-424, 9⟩) (Ψ := ⟨61586296, -1505899⟩) (Φ := ⟨-37297438424696, 4951831116811⟩)
    (μ := ⟨-25, 1⟩) (τ2 := ⟨-1, -1⟩)
    (by omega) hk (by norm_num) (by omega) (by norm_num) (by omega)
    (by decide) (by norm_num) (by norm_num) (by omega) (by norm_num) (by norm_num)
    (by omega) (by omega)
    ⟨207209, by rw [polyA, hr, hs]; norm_num⟩
    ⟨116522, by rw [hroot]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨8, by dsimp [phi] <;> norm_num⟩
    ⟨41, by rw [polyA, hr, hs]; norm_num⟩
    ⟨10, by rw [hroot]; norm_num⟩
    ⟨64, by rw [polyA, hr, hs]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨0, by dsimp [phi] <;> norm_num⟩
    (by rw [hr, hs]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨-1, by dsimp [phi] <;> norm_num⟩
    (by rw [hr, hs, hg1, haE]; apply QuadElt.ext <;> norm_num [powElt, QuadElt.mul, QuadElt.conj, QuadElt.smul])
    (by rw [hr, hs, haE]; apply QuadElt.ext <;> norm_num [powElt, QuadElt.mul, QuadElt.smul])
    (by omega) ⟨-1, by norm_num⟩ ⟨3288289, by norm_num⟩ hsol

theorem base_39_impossible {b k : ℕ} (hk : 2 ≤ k)
    (hsol : ((39 : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * 39 + 1)
        = 4 * (39 : ℤ) ^ (2 * k + 1)) : False := by
  have hr : rOf 39 = 0 := by decide
  have hs : sOf 39 = 1121 := by decide
  have hroot : root0 39 = 20 := by decide
  have hg1 : gamma1 39 = ⟨19, 1⟩ := by decide
  have haE : alphaElt 39 = ⟨20, 1⟩ := by decide
  refine two_prime_ruleB_prime_impossible (a := 39) (p1 := 3) (e1 := 1)
    (p2 := 13) (e2 := 1) (t0 := 5) (q := 11) (eq := 1)
    (s := 1) (JN := 9)
    (Ct := 23042933849) (Cs := 2) (CJ := 2) (g := 11106071)
    (ψ0 := ⟨-84635, 4648⟩) (Ψ := ⟨3453376939, -11106071⟩) (Φ := ⟨-310198493352107020, 2018602603910351⟩)
    (μ := ⟨9, 0⟩) (τ2 := ⟨-2, 1⟩)
    (by omega) hk (by norm_num) (by omega) (by norm_num) (by omega)
    (by decide) (by norm_num) (by norm_num) (by omega) (by norm_num) (by norm_num)
    (by omega) (by omega)
    ⟨16920295458, by rw [polyA, hr, hs]; norm_num⟩
    ⟨7680977943, by rw [hroot]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨3413, by dsimp [phi] <;> norm_num⟩
    ⟨125, by rw [polyA, hr, hs]; norm_num⟩
    ⟨-6, by rw [hroot]; norm_num⟩
    ⟨125, by rw [polyA, hr, hs]; norm_num⟩
    (by rw [hr, hs]; norm_num [QuadElt.norm])
    ⟨1, by dsimp [phi] <;> norm_num⟩
    (by rw [hr, hs]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨0, by dsimp [phi] <;> norm_num⟩
    (by rw [hr, hs, hg1, haE]; apply QuadElt.ext <;> norm_num [powElt, QuadElt.mul, QuadElt.conj, QuadElt.smul])
    (by rw [hr, hs, haE]; apply QuadElt.ext <;> norm_num [powElt, QuadElt.mul, QuadElt.smul])
    (by omega) ⟨-1, by norm_num⟩ ⟨181756681, by norm_num⟩ hsol

/-- Complete unconditional Track B closure: no H1 solution for `3 ≤ a ≤ 39`, odd `M ≥ 5`. -/
theorem trackB_closed {a b k : ℕ} (ha3 : 3 ≤ a) (ha39 : a ≤ 39) (hk : 2 ≤ k)
    (hsol : ((a : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * a + 1)
        = 4 * (a : ℤ) ^ (2 * k + 1)) : False := by
  interval_cases a
  · exact prime_power_impossible (a := 3) (p := 3) (e := 1) (by omega) hk (by norm_num) (by omega) (by norm_num) hsol
  · exact prime_power_impossible (a := 4) (p := 2) (e := 2) (by omega) hk (by norm_num) (by omega) (by norm_num) hsol
  · exact prime_power_impossible (a := 5) (p := 5) (e := 1) (by omega) hk (by norm_num) (by omega) (by norm_num) hsol
  · exact base_6_impossible hk hsol
  · exact prime_power_impossible (a := 7) (p := 7) (e := 1) (by omega) hk (by norm_num) (by omega) (by norm_num) hsol
  · exact prime_power_impossible (a := 8) (p := 2) (e := 3) (by omega) hk (by norm_num) (by omega) (by norm_num) hsol
  · exact prime_power_impossible (a := 9) (p := 3) (e := 2) (by omega) hk (by norm_num) (by omega) (by norm_num) hsol
  · exact base_10_impossible hk hsol
  · exact prime_power_impossible (a := 11) (p := 11) (e := 1) (by omega) hk (by norm_num) (by omega) (by norm_num) hsol
  · exact base_12_impossible hk hsol
  · exact prime_power_impossible (a := 13) (p := 13) (e := 1) (by omega) hk (by norm_num) (by omega) (by norm_num) hsol
  · exact base_14_impossible hk hsol
  · exact base_15_impossible hk hsol
  · exact prime_power_impossible (a := 16) (p := 2) (e := 4) (by omega) hk (by norm_num) (by omega) (by norm_num) hsol
  · exact prime_power_impossible (a := 17) (p := 17) (e := 1) (by omega) hk (by norm_num) (by omega) (by norm_num) hsol
  · exact base_18_impossible hk hsol
  · exact prime_power_impossible (a := 19) (p := 19) (e := 1) (by omega) hk (by norm_num) (by omega) (by norm_num) hsol
  · exact base_20_impossible hk hsol
  · exact base_21_impossible hk hsol
  · exact base_22_impossible hk hsol
  · exact prime_power_impossible (a := 23) (p := 23) (e := 1) (by omega) hk (by norm_num) (by omega) (by norm_num) hsol
  · exact base_24_impossible hk hsol
  · exact prime_power_impossible (a := 25) (p := 5) (e := 2) (by omega) hk (by norm_num) (by omega) (by norm_num) hsol
  · exact base_26_impossible hk hsol
  · exact prime_power_impossible (a := 27) (p := 3) (e := 3) (by omega) hk (by norm_num) (by omega) (by norm_num) hsol
  · exact base_28_impossible hk hsol
  · exact prime_power_impossible (a := 29) (p := 29) (e := 1) (by omega) hk (by norm_num) (by omega) (by norm_num) hsol
  · exact base_30_impossible hk hsol
  · exact prime_power_impossible (a := 31) (p := 31) (e := 1) (by omega) hk (by norm_num) (by omega) (by norm_num) hsol
  · exact prime_power_impossible (a := 32) (p := 2) (e := 5) (by omega) hk (by norm_num) (by omega) (by norm_num) hsol
  · exact base_33_impossible hk hsol
  · exact base_34_impossible hk hsol
  · exact base_35_impossible hk hsol
  · exact base_36_impossible hk hsol
  · exact prime_power_impossible (a := 37) (p := 37) (e := 1) (by omega) hk (by norm_num) (by omega) (by norm_num) hsol
  · exact base_38_impossible hk hsol
  · exact base_39_impossible hk hsol

#print axioms trackB_closed

end GoormaghtighTrackB
