-- GENERATED FILE, do not hand-edit; regenerate with
-- drafts/gen_t20_t21_finite.py (see drafts/sweep_cert_gen_apply.md).
-- Branch A finite sweep certificates: t = 20, y < 1800000,
-- 19 survivors; t = 21, y < 12800, 24 survivors. Closure of
-- t = 20/21 Branch A additionally requires the landed height
-- corollaries supplying the bound hypotheses.
-- Credit: Gemini (Google) Neon High, theorem guidance.
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Finset.Range
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.IntervalCases
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

namespace GoormaghtighH2T20T21Finite

def repunit (y n : ℕ) : ℕ := ∑ i ∈ Finset.range n, y ^ i

theorem kill_mod_residue {n p x y r : ℕ} (hy : (y : ZMod p) = r)
    (hc : ∀ a : ZMod p, a ^ 2 + a + 1
      ≠ ∑ i ∈ Finset.range n, (r : ZMod p) ^ i)
    (h : x ^ 2 + x + 1 = repunit y n) : False := by
  apply hc (x : ZMod p)
  have h' := congrArg (fun m : ℕ => (m : ZMod p)) h
  simp only [repunit, Nat.cast_add, Nat.cast_pow, Nat.cast_one,
    Nat.cast_sum, hy] at h'
  exact h'

theorem kill_mod {n p x y : ℕ}
    (hc : ∀ a : ZMod p, a ^ 2 + a + 1
      ≠ ∑ i ∈ Finset.range n, (y : ZMod p) ^ i)
    (h : x ^ 2 + x + 1 = repunit y n) : False :=
  kill_mod_residue rfl hc h

theorem cast_eq_of_mod {p y r : ℕ} (hr : r < p) (h : y % p = r) :
    (y : ZMod p) = r := by
  rw [ZMod.natCast_eq_natCast_iff]
  show y % p = r % p
  rw [Nat.mod_eq_of_lt hr]
  exact h


theorem mod5_t20 {x y : ℕ}
    (h : x ^ 2 + x + 1 = repunit y 40) :
    y % 5 ∈ [0] := by
  by_contra hcon
  have hlt : y % 5 < 5 :=
    Nat.mod_lt y (by norm_num)
  have hcases : y % 5 = 0 ∨ y % 5 = 1 ∨ y % 5 = 2 ∨ y % 5 = 3 ∨ y % 5 = 4 := by omega
  rcases hcases with hmod | hmod | hmod | hmod | hmod
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 0 allowed
  · exact kill_mod_residue (p := 5) (r := 1)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 5) (r := 2)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 5) (r := 3)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 5) (r := 4)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h

theorem mod11_t20 {x y : ℕ}
    (h : x ^ 2 + x + 1 = repunit y 40) :
    y % 11 ∈ [0, 1] := by
  by_contra hcon
  have hlt : y % 11 < 11 :=
    Nat.mod_lt y (by norm_num)
  have hcases : y % 11 = 0 ∨ y % 11 = 1 ∨ y % 11 = 2 ∨ y % 11 = 3 ∨ y % 11 = 4 ∨ y % 11 = 5 ∨ y % 11 = 6 ∨ y % 11 = 7 ∨ y % 11 = 8 ∨ y % 11 = 9 ∨ y % 11 = 10 := by omega
  rcases hcases with hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 0 allowed
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 1 allowed
  · exact kill_mod_residue (p := 11) (r := 2)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 11) (r := 3)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 11) (r := 4)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 11) (r := 5)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 11) (r := 6)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 11) (r := 7)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 11) (r := 8)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 11) (r := 9)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 11) (r := 10)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h

theorem mod41_t20 {x y : ℕ}
    (h : x ^ 2 + x + 1 = repunit y 40) :
    y % 41 ∈ [0] := by
  by_contra hcon
  have hlt : y % 41 < 41 :=
    Nat.mod_lt y (by norm_num)
  have hcases : y % 41 = 0 ∨ y % 41 = 1 ∨ y % 41 = 2 ∨ y % 41 = 3 ∨ y % 41 = 4 ∨ y % 41 = 5 ∨ y % 41 = 6 ∨ y % 41 = 7 ∨ y % 41 = 8 ∨ y % 41 = 9 ∨ y % 41 = 10 ∨ y % 41 = 11 ∨ y % 41 = 12 ∨ y % 41 = 13 ∨ y % 41 = 14 ∨ y % 41 = 15 ∨ y % 41 = 16 ∨ y % 41 = 17 ∨ y % 41 = 18 ∨ y % 41 = 19 ∨ y % 41 = 20 ∨ y % 41 = 21 ∨ y % 41 = 22 ∨ y % 41 = 23 ∨ y % 41 = 24 ∨ y % 41 = 25 ∨ y % 41 = 26 ∨ y % 41 = 27 ∨ y % 41 = 28 ∨ y % 41 = 29 ∨ y % 41 = 30 ∨ y % 41 = 31 ∨ y % 41 = 32 ∨ y % 41 = 33 ∨ y % 41 = 34 ∨ y % 41 = 35 ∨ y % 41 = 36 ∨ y % 41 = 37 ∨ y % 41 = 38 ∨ y % 41 = 39 ∨ y % 41 = 40 := by omega
  rcases hcases with hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 0 allowed
  · exact kill_mod_residue (p := 41) (r := 1)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 2)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 3)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 4)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 5)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 6)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 7)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 8)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 9)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 10)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 11)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 12)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 13)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 14)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 15)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 16)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 17)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 18)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 19)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 20)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 21)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 22)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 23)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 24)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 25)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 26)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 27)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 28)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 29)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 30)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 31)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 32)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 33)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 34)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 35)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 36)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 37)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 38)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 39)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 41) (r := 40)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h

theorem mod17_t20 {x y : ℕ}
    (h : x ^ 2 + x + 1 = repunit y 40) :
    y % 17 ∈ [0, 1, 6, 10, 12, 14] := by
  by_contra hcon
  have hlt : y % 17 < 17 :=
    Nat.mod_lt y (by norm_num)
  have hcases : y % 17 = 0 ∨ y % 17 = 1 ∨ y % 17 = 2 ∨ y % 17 = 3 ∨ y % 17 = 4 ∨ y % 17 = 5 ∨ y % 17 = 6 ∨ y % 17 = 7 ∨ y % 17 = 8 ∨ y % 17 = 9 ∨ y % 17 = 10 ∨ y % 17 = 11 ∨ y % 17 = 12 ∨ y % 17 = 13 ∨ y % 17 = 14 ∨ y % 17 = 15 ∨ y % 17 = 16 := by omega
  rcases hcases with hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 0 allowed
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 1 allowed
  · exact kill_mod_residue (p := 17) (r := 2)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 17) (r := 3)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 17) (r := 4)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 17) (r := 5)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 6 allowed
  · exact kill_mod_residue (p := 17) (r := 7)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 17) (r := 8)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 17) (r := 9)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 10 allowed
  · exact kill_mod_residue (p := 17) (r := 11)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 12 allowed
  · exact kill_mod_residue (p := 17) (r := 13)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 14 allowed
  · exact kill_mod_residue (p := 17) (r := 15)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 17) (r := 16)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h

theorem mod23_t20 {x y : ℕ}
    (h : x ^ 2 + x + 1 = repunit y 40) :
    y % 23 ∈ [0, 5, 7, 8, 11, 16, 17, 18, 21] := by
  by_contra hcon
  have hlt : y % 23 < 23 :=
    Nat.mod_lt y (by norm_num)
  have hcases : y % 23 = 0 ∨ y % 23 = 1 ∨ y % 23 = 2 ∨ y % 23 = 3 ∨ y % 23 = 4 ∨ y % 23 = 5 ∨ y % 23 = 6 ∨ y % 23 = 7 ∨ y % 23 = 8 ∨ y % 23 = 9 ∨ y % 23 = 10 ∨ y % 23 = 11 ∨ y % 23 = 12 ∨ y % 23 = 13 ∨ y % 23 = 14 ∨ y % 23 = 15 ∨ y % 23 = 16 ∨ y % 23 = 17 ∨ y % 23 = 18 ∨ y % 23 = 19 ∨ y % 23 = 20 ∨ y % 23 = 21 ∨ y % 23 = 22 := by omega
  rcases hcases with hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 0 allowed
  · exact kill_mod_residue (p := 23) (r := 1)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 23) (r := 2)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 23) (r := 3)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 23) (r := 4)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 5 allowed
  · exact kill_mod_residue (p := 23) (r := 6)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 7 allowed
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 8 allowed
  · exact kill_mod_residue (p := 23) (r := 9)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 23) (r := 10)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 11 allowed
  · exact kill_mod_residue (p := 23) (r := 12)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 23) (r := 13)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 23) (r := 14)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 23) (r := 15)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 16 allowed
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 17 allowed
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 18 allowed
  · exact kill_mod_residue (p := 23) (r := 19)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 23) (r := 20)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 21 allowed
  · exact kill_mod_residue (p := 23) (r := 22)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h

def check20 (k : ℕ) : Bool :=
  decide (0 < k) && decide ((2460 * k) % 11 ∈ [0, 1]) && decide ((2460 * k) % 17 ∈ [0, 1, 6, 10, 12, 14]) && decide ((2460 * k) % 23 ∈ [0, 5, 7, 8, 11, 16, 17, 18, 21])

set_option maxRecDepth 8192 in
theorem check20_filter :
    (List.range 732).filter check20
      = [52, 85, 140, 154, 242, 253, 327, 338, 374, 426, 429, 536, 605, 613, 616, 627, 646, 690, 715] := by decide

theorem no_t20_branchA {x y : ℕ} (hy1 : 12 ≤ y) (hy2 : y < 1800000)
    (h12 : y % 12 = 0) (h : x ^ 2 + x + 1 = repunit y 40) : False := by
  obtain ⟨a, rfl⟩ : 12 ∣ y :=
    Nat.dvd_of_mod_eq_zero h12
  have h5dvd : 5 ∣ 12 * a :=
    Nat.dvd_of_mod_eq_zero (by simpa using mod5_t20 h)
  have h5 : 5 ∣ a :=
    Nat.Coprime.dvd_of_dvd_mul_left
      (by decide : Nat.Coprime 5 12) h5dvd
  obtain ⟨b, rfl⟩ := h5
  have h41dvd : 41 ∣ 12 * (5 * b) :=
    Nat.dvd_of_mod_eq_zero (by simpa using mod41_t20 h)
  rw [← mul_assoc] at h41dvd
  have h41 : 41 ∣ b :=
    Nat.Coprime.dvd_of_dvd_mul_left
      (by decide : Nat.Coprime 41 (12 * 5)) h41dvd
  obtain ⟨k, rfl⟩ := h41
  have hyk : 12 * (5 * (41 * k)) = 2460 * k := by omega
  have hklt : k < 732 := by omega
  have hr11 : (2460 * k) % 11 ∈ [0, 1] := by
    have := mod11_t20 h
    rwa [hyk] at this
  have hr17 : (2460 * k) % 17 ∈ [0, 1, 6, 10, 12, 14] := by
    have := mod17_t20 h
    rwa [hyk] at this
  have hr23 : (2460 * k) % 23 ∈ [0, 5, 7, 8, 11, 16, 17, 18, 21] := by
    have := mod23_t20 h
    rwa [hyk] at this
  have hcheck : check20 k = true := by
    simp only [check20, decide_eq_true_eq, Bool.and_eq_true]
    exact ⟨⟨⟨(by omega : 0 < k), hr11⟩, hr17⟩, hr23⟩
  have hmem : k ∈ (List.range 732).filter check20 :=
    List.mem_filter.mpr ⟨List.mem_range.mpr hklt, hcheck⟩
  rw [check20_filter] at hmem
  fin_cases hmem
  · exact kill_mod (p := 19) (by decide) h  -- y = 127920
  · exact kill_mod (p := 7) (by decide) h  -- y = 209100
  · exact kill_mod (p := 43) (by decide) h  -- y = 344400
  · exact kill_mod (p := 13) (by decide) h  -- y = 378840
  · exact kill_mod (p := 7) (by decide) h  -- y = 595320
  · exact kill_mod (p := 7) (by decide) h  -- y = 622380
  · exact kill_mod (p := 7) (by decide) h  -- y = 804420
  · exact kill_mod (p := 29) (by decide) h  -- y = 831480
  · exact kill_mod (p := 29) (by decide) h  -- y = 920040
  · exact kill_mod (p := 19) (by decide) h  -- y = 1047960
  · exact kill_mod (p := 19) (by decide) h  -- y = 1055340
  · exact kill_mod (p := 7) (by decide) h  -- y = 1318560
  · exact kill_mod (p := 29) (by decide) h  -- y = 1488300
  · exact kill_mod (p := 7) (by decide) h  -- y = 1507980
  · exact kill_mod (p := 13) (by decide) h  -- y = 1515360
  · exact kill_mod (p := 7) (by decide) h  -- y = 1542420
  · exact kill_mod (p := 31) (by decide) h  -- y = 1589160
  · exact kill_mod (p := 7) (by decide) h  -- y = 1697400
  · exact kill_mod (p := 7) (by decide) h  -- y = 1758900

theorem mod29_t21 {x y : ℕ}
    (h : x ^ 2 + x + 1 = repunit y 42) :
    y % 29 ∈ [0, 1, 3, 8, 10, 12, 15, 26] := by
  by_contra hcon
  have hlt : y % 29 < 29 :=
    Nat.mod_lt y (by norm_num)
  have hcases : y % 29 = 0 ∨ y % 29 = 1 ∨ y % 29 = 2 ∨ y % 29 = 3 ∨ y % 29 = 4 ∨ y % 29 = 5 ∨ y % 29 = 6 ∨ y % 29 = 7 ∨ y % 29 = 8 ∨ y % 29 = 9 ∨ y % 29 = 10 ∨ y % 29 = 11 ∨ y % 29 = 12 ∨ y % 29 = 13 ∨ y % 29 = 14 ∨ y % 29 = 15 ∨ y % 29 = 16 ∨ y % 29 = 17 ∨ y % 29 = 18 ∨ y % 29 = 19 ∨ y % 29 = 20 ∨ y % 29 = 21 ∨ y % 29 = 22 ∨ y % 29 = 23 ∨ y % 29 = 24 ∨ y % 29 = 25 ∨ y % 29 = 26 ∨ y % 29 = 27 ∨ y % 29 = 28 := by omega
  rcases hcases with hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 0 allowed
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 1 allowed
  · exact kill_mod_residue (p := 29) (r := 2)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 3 allowed
  · exact kill_mod_residue (p := 29) (r := 4)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 29) (r := 5)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 29) (r := 6)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 29) (r := 7)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 8 allowed
  · exact kill_mod_residue (p := 29) (r := 9)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 10 allowed
  · exact kill_mod_residue (p := 29) (r := 11)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 12 allowed
  · exact kill_mod_residue (p := 29) (r := 13)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 29) (r := 14)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 15 allowed
  · exact kill_mod_residue (p := 29) (r := 16)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 29) (r := 17)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 29) (r := 18)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 29) (r := 19)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 29) (r := 20)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 29) (r := 21)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 29) (r := 22)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 29) (r := 23)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 29) (r := 24)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 29) (r := 25)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 26 allowed
  · exact kill_mod_residue (p := 29) (r := 27)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 29) (r := 28)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h

theorem mod17_t21 {x y : ℕ}
    (h : x ^ 2 + x + 1 = repunit y 42) :
    y % 17 ∈ [0, 2, 4, 6, 7, 8, 13] := by
  by_contra hcon
  have hlt : y % 17 < 17 :=
    Nat.mod_lt y (by norm_num)
  have hcases : y % 17 = 0 ∨ y % 17 = 1 ∨ y % 17 = 2 ∨ y % 17 = 3 ∨ y % 17 = 4 ∨ y % 17 = 5 ∨ y % 17 = 6 ∨ y % 17 = 7 ∨ y % 17 = 8 ∨ y % 17 = 9 ∨ y % 17 = 10 ∨ y % 17 = 11 ∨ y % 17 = 12 ∨ y % 17 = 13 ∨ y % 17 = 14 ∨ y % 17 = 15 ∨ y % 17 = 16 := by omega
  rcases hcases with hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 0 allowed
  · exact kill_mod_residue (p := 17) (r := 1)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 2 allowed
  · exact kill_mod_residue (p := 17) (r := 3)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 4 allowed
  · exact kill_mod_residue (p := 17) (r := 5)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 6 allowed
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 7 allowed
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 8 allowed
  · exact kill_mod_residue (p := 17) (r := 9)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 17) (r := 10)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 17) (r := 11)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 17) (r := 12)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 13 allowed
  · exact kill_mod_residue (p := 17) (r := 14)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 17) (r := 15)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 17) (r := 16)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h

theorem mod59_t21 {x y : ℕ}
    (h : x ^ 2 + x + 1 = repunit y 42) :
    y % 59 ∈ [0, 2, 3, 4, 8, 12, 13, 14, 15, 18, 19, 21, 23, 32, 34, 35, 36, 37, 42, 45, 46, 48, 50, 52, 53, 55] := by
  by_contra hcon
  have hlt : y % 59 < 59 :=
    Nat.mod_lt y (by norm_num)
  have hcases : y % 59 = 0 ∨ y % 59 = 1 ∨ y % 59 = 2 ∨ y % 59 = 3 ∨ y % 59 = 4 ∨ y % 59 = 5 ∨ y % 59 = 6 ∨ y % 59 = 7 ∨ y % 59 = 8 ∨ y % 59 = 9 ∨ y % 59 = 10 ∨ y % 59 = 11 ∨ y % 59 = 12 ∨ y % 59 = 13 ∨ y % 59 = 14 ∨ y % 59 = 15 ∨ y % 59 = 16 ∨ y % 59 = 17 ∨ y % 59 = 18 ∨ y % 59 = 19 ∨ y % 59 = 20 ∨ y % 59 = 21 ∨ y % 59 = 22 ∨ y % 59 = 23 ∨ y % 59 = 24 ∨ y % 59 = 25 ∨ y % 59 = 26 ∨ y % 59 = 27 ∨ y % 59 = 28 ∨ y % 59 = 29 ∨ y % 59 = 30 ∨ y % 59 = 31 ∨ y % 59 = 32 ∨ y % 59 = 33 ∨ y % 59 = 34 ∨ y % 59 = 35 ∨ y % 59 = 36 ∨ y % 59 = 37 ∨ y % 59 = 38 ∨ y % 59 = 39 ∨ y % 59 = 40 ∨ y % 59 = 41 ∨ y % 59 = 42 ∨ y % 59 = 43 ∨ y % 59 = 44 ∨ y % 59 = 45 ∨ y % 59 = 46 ∨ y % 59 = 47 ∨ y % 59 = 48 ∨ y % 59 = 49 ∨ y % 59 = 50 ∨ y % 59 = 51 ∨ y % 59 = 52 ∨ y % 59 = 53 ∨ y % 59 = 54 ∨ y % 59 = 55 ∨ y % 59 = 56 ∨ y % 59 = 57 ∨ y % 59 = 58 := by omega
  rcases hcases with hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 0 allowed
  · exact kill_mod_residue (p := 59) (r := 1)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 2 allowed
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 3 allowed
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 4 allowed
  · exact kill_mod_residue (p := 59) (r := 5)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 59) (r := 6)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 59) (r := 7)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 8 allowed
  · exact kill_mod_residue (p := 59) (r := 9)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 59) (r := 10)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 59) (r := 11)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 12 allowed
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 13 allowed
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 14 allowed
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 15 allowed
  · exact kill_mod_residue (p := 59) (r := 16)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 59) (r := 17)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 18 allowed
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 19 allowed
  · exact kill_mod_residue (p := 59) (r := 20)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 21 allowed
  · exact kill_mod_residue (p := 59) (r := 22)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 23 allowed
  · exact kill_mod_residue (p := 59) (r := 24)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 59) (r := 25)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 59) (r := 26)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 59) (r := 27)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 59) (r := 28)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 59) (r := 29)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 59) (r := 30)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 59) (r := 31)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 32 allowed
  · exact kill_mod_residue (p := 59) (r := 33)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 34 allowed
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 35 allowed
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 36 allowed
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 37 allowed
  · exact kill_mod_residue (p := 59) (r := 38)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 59) (r := 39)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 59) (r := 40)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 59) (r := 41)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 42 allowed
  · exact kill_mod_residue (p := 59) (r := 43)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 59) (r := 44)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 45 allowed
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 46 allowed
  · exact kill_mod_residue (p := 59) (r := 47)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 48 allowed
  · exact kill_mod_residue (p := 59) (r := 49)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 50 allowed
  · exact kill_mod_residue (p := 59) (r := 51)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 52 allowed
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 53 allowed
  · exact kill_mod_residue (p := 59) (r := 54)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 55 allowed
  · exact kill_mod_residue (p := 59) (r := 56)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 59) (r := 57)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 59) (r := 58)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h

theorem mod47_t21 {x y : ℕ}
    (h : x ^ 2 + x + 1 = repunit y 42) :
    y % 47 ∈ [0, 1, 8, 10, 12, 16, 22, 23, 24, 25, 28, 30, 32, 34, 35, 36, 37, 38, 41, 43, 44] := by
  by_contra hcon
  have hlt : y % 47 < 47 :=
    Nat.mod_lt y (by norm_num)
  have hcases : y % 47 = 0 ∨ y % 47 = 1 ∨ y % 47 = 2 ∨ y % 47 = 3 ∨ y % 47 = 4 ∨ y % 47 = 5 ∨ y % 47 = 6 ∨ y % 47 = 7 ∨ y % 47 = 8 ∨ y % 47 = 9 ∨ y % 47 = 10 ∨ y % 47 = 11 ∨ y % 47 = 12 ∨ y % 47 = 13 ∨ y % 47 = 14 ∨ y % 47 = 15 ∨ y % 47 = 16 ∨ y % 47 = 17 ∨ y % 47 = 18 ∨ y % 47 = 19 ∨ y % 47 = 20 ∨ y % 47 = 21 ∨ y % 47 = 22 ∨ y % 47 = 23 ∨ y % 47 = 24 ∨ y % 47 = 25 ∨ y % 47 = 26 ∨ y % 47 = 27 ∨ y % 47 = 28 ∨ y % 47 = 29 ∨ y % 47 = 30 ∨ y % 47 = 31 ∨ y % 47 = 32 ∨ y % 47 = 33 ∨ y % 47 = 34 ∨ y % 47 = 35 ∨ y % 47 = 36 ∨ y % 47 = 37 ∨ y % 47 = 38 ∨ y % 47 = 39 ∨ y % 47 = 40 ∨ y % 47 = 41 ∨ y % 47 = 42 ∨ y % 47 = 43 ∨ y % 47 = 44 ∨ y % 47 = 45 ∨ y % 47 = 46 := by omega
  rcases hcases with hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod | hmod
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 0 allowed
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 1 allowed
  · exact kill_mod_residue (p := 47) (r := 2)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 47) (r := 3)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 47) (r := 4)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 47) (r := 5)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 47) (r := 6)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 47) (r := 7)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 8 allowed
  · exact kill_mod_residue (p := 47) (r := 9)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 10 allowed
  · exact kill_mod_residue (p := 47) (r := 11)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 12 allowed
  · exact kill_mod_residue (p := 47) (r := 13)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 47) (r := 14)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 47) (r := 15)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 16 allowed
  · exact kill_mod_residue (p := 47) (r := 17)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 47) (r := 18)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 47) (r := 19)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 47) (r := 20)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 47) (r := 21)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 22 allowed
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 23 allowed
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 24 allowed
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 25 allowed
  · exact kill_mod_residue (p := 47) (r := 26)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 47) (r := 27)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 28 allowed
  · exact kill_mod_residue (p := 47) (r := 29)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 30 allowed
  · exact kill_mod_residue (p := 47) (r := 31)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 32 allowed
  · exact kill_mod_residue (p := 47) (r := 33)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 34 allowed
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 35 allowed
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 36 allowed
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 37 allowed
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 38 allowed
  · exact kill_mod_residue (p := 47) (r := 39)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 47) (r := 40)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 41 allowed
  · exact kill_mod_residue (p := 47) (r := 42)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 43 allowed
  · rw [hmod] at hcon
    exact absurd (by decide) hcon  -- r = 44 allowed
  · exact kill_mod_residue (p := 47) (r := 45)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 47) (r := 46)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h

def check21 (k : ℕ) : Bool :=
  decide (0 < k) && decide ((12 * k) % 29 ∈ [0, 1, 3, 8, 10, 12, 15, 26]) && decide ((12 * k) % 17 ∈ [0, 2, 4, 6, 7, 8, 13]) && decide ((12 * k) % 59 ∈ [0, 2, 3, 4, 8, 12, 13, 14, 15, 18, 19, 21, 23, 32, 34, 35, 36, 37, 42, 45, 46, 48, 50, 52, 53, 55]) && decide ((12 * k) % 47 ∈ [0, 1, 8, 10, 12, 16, 22, 23, 24, 25, 28, 30, 32, 34, 35, 36, 37, 38, 41, 43, 44])

set_option maxRecDepth 8192 in
theorem check21_filter :
    (List.range 1067).filter check21
      = [46, 88, 181, 223, 233, 284, 394, 402, 465, 487, 587, 629, 689, 716, 750, 754, 893, 895, 924, 958, 980, 986, 1032, 1066] := by decide

theorem no_t21_branchA {x y : ℕ} (hy1 : 12 ≤ y) (hy2 : y < 12800)
    (h12 : y % 12 = 0) (h : x ^ 2 + x + 1 = repunit y 42) : False := by
  obtain ⟨k, rfl⟩ : 12 ∣ y :=
    Nat.dvd_of_mod_eq_zero h12
  have hyk : 12 * k = 12 * k := rfl
  have hklt : k < 1067 := by omega
  have hr29 : (12 * k) % 29 ∈ [0, 1, 3, 8, 10, 12, 15, 26] := by
    have := mod29_t21 h
    rwa [hyk] at this
  have hr17 : (12 * k) % 17 ∈ [0, 2, 4, 6, 7, 8, 13] := by
    have := mod17_t21 h
    rwa [hyk] at this
  have hr59 : (12 * k) % 59 ∈ [0, 2, 3, 4, 8, 12, 13, 14, 15, 18, 19, 21, 23, 32, 34, 35, 36, 37, 42, 45, 46, 48, 50, 52, 53, 55] := by
    have := mod59_t21 h
    rwa [hyk] at this
  have hr47 : (12 * k) % 47 ∈ [0, 1, 8, 10, 12, 16, 22, 23, 24, 25, 28, 30, 32, 34, 35, 36, 37, 38, 41, 43, 44] := by
    have := mod47_t21 h
    rwa [hyk] at this
  have hcheck : check21 k = true := by
    simp only [check21, decide_eq_true_eq, Bool.and_eq_true]
    exact ⟨⟨⟨⟨(by omega : 0 < k), hr29⟩, hr17⟩, hr59⟩, hr47⟩
  have hmem : k ∈ (List.range 1067).filter check21 :=
    List.mem_filter.mpr ⟨List.mem_range.mpr hklt, hcheck⟩
  rw [check21_filter] at hmem
  fin_cases hmem
  · exact kill_mod (p := 13) (by decide) h  -- y = 552
  · exact kill_mod (p := 23) (by decide) h  -- y = 1056
  · exact kill_mod (p := 11) (by decide) h  -- y = 2172
  · exact kill_mod (p := 11) (by decide) h  -- y = 2676
  · exact kill_mod (p := 53) (by decide) h  -- y = 2796
  · exact kill_mod (p := 5) (by decide) h  -- y = 3408
  · exact kill_mod (p := 5) (by decide) h  -- y = 4728
  · exact kill_mod (p := 5) (by decide) h  -- y = 4824
  · exact kill_mod (p := 11) (by decide) h  -- y = 5580
  · exact kill_mod (p := 5) (by decide) h  -- y = 5844
  · exact kill_mod (p := 5) (by decide) h  -- y = 7044
  · exact kill_mod (p := 5) (by decide) h  -- y = 7548
  · exact kill_mod (p := 5) (by decide) h  -- y = 8268
  · exact kill_mod (p := 37) (by decide) h  -- y = 8592
  · exact kill_mod (p := 19) (by decide) h  -- y = 9000
  · exact kill_mod (p := 5) (by decide) h  -- y = 9048
  · exact kill_mod (p := 23) (by decide) h  -- y = 10716
  · exact kill_mod (p := 11) (by decide) h  -- y = 10740
  · exact kill_mod (p := 5) (by decide) h  -- y = 11088
  · exact kill_mod (p := 19) (by decide) h  -- y = 11496
  · exact kill_mod (p := 13) (by decide) h  -- y = 11760
  · exact kill_mod (p := 11) (by decide) h  -- y = 11832
  · exact kill_mod (p := 5) (by decide) h  -- y = 12384
  · exact kill_mod (p := 11) (by decide) h  -- y = 12792

end GoormaghtighH2T20T21Finite
