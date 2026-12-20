-- DRAFT, UNCHECKED. Main agent checks serially; author ran no Lean.
-- Intended use: C7 subdisk refinement at p = 3, after the Coleman
-- lead gate v3(c0) = 0 failed at the ramified centre P* and the
-- first refinement left only x % 9 = 4 (see
-- drafts/coleman_ramified_disk_route.md). This file is the
-- elementary valuation kill that prunes that subdisk further
-- before any mod 81 / mod 243 Coleman dominance gate.
--
-- Model pinning (load-bearing): desk equation x^2 + x + 1 =
-- R_14(y), X = 2x + 1, and
--   F7(y) := 4 * R_14(y) - 3 = X^2.
-- F7 is NOT the desk polynomial f7(y) = y + ... + y^13 of the
-- ramified-disk draft (there x^2 + x = f7(y), X^2 = 4 f7(y) + 1).
-- Every valuation below is v3 of F7. With the other f7 the
-- headline divisibility is false: 9 ∣ X gives 81 ∣ 4 f7(y) + 1,
-- not 81 ∣ f7(y).
--
-- Verified residue table (Python, exact integer arithmetic,
-- 2026-12-19; F7(y) = 4 * sum_{i<14} y^i - 3):
--   y % 27 in {5, 8, 14, 17, 23, 26}: v3(F7(y)) = 1.
--     Equivalently y % 9 in {5, 8} already forces v3 = 1.
--   y % 27 in {11, 20}: v3(F7(y)) = 2, so 81 ∤ F7(y).
--   y % 81 in {29, 56}: v3(F7(y)) = 3.
--   y % 81 = 2 is the only class mod 81 with v3(F7(y)) >= 4;
--     mod 243 the surviving classes are y % 243 in {2, 83, 164}
--     (v3 = 4, 6, 4 at the representatives; not used here).
-- Odd v3 is impossible for a square, and x % 9 = 4 gives
-- 9 ∣ 2x + 1, hence 81 ∣ F7(y), killing the v3 = 2 classes on
-- that subdisk. In particular Branch B y % 36 = 20 gives
-- y % 27 = 20 or 2 depending on the lift, and the y % 27 = 20
-- lift is dead on the x % 9 = 4 subdisk with no Coleman input;
-- only y % 81 = 2 survives to the mod 243 split.
--
-- Minimal imports: ZMod for residue certificates, NormNum for
-- decide-adjacent arithmetic, BigOperators only for the local
-- repunit sum in the adapter lemma. No padicValNat, no
-- multiplicity API: exact-valuation hypotheses are stated in
-- dvd / not-dvd form, following gap2odd.lean convention.
-- Forbidden-token scan: clean by construction.
--
-- Credit: Gemini (Google) Neon High, theorem guidance.
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Nat.Prime.Int
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

namespace GoormaghtighH2ValuationKill

/-- Local repunit, matching Goormaghtigh.repunit and the
Coleman p = 3 bridge. -/
def repunit (a n : ℕ) : ℕ := ∑ i ∈ Finset.range n, a ^ i

/-- F7 over any ring: 4 * R_14(y) - 3 with R_14 expanded.
Generic in the ring so the same definition serves the integer
equation and the ZMod residue certificates; cast compatibility
is then push_cast, with no truncated subtraction anywhere. -/
def F7 {R : Type*} [Ring R] (y : R) : R :=
  4 * (1 + y + y ^ 2 + y ^ 3 + y ^ 4 + y ^ 5 + y ^ 6 + y ^ 7
    + y ^ 8 + y ^ 9 + y ^ 10 + y ^ 11 + y ^ 12 + y ^ 13) - 3

/-- Adapter: a desk C7 solution satisfies (2x + 1)^2 = F7(y)
over the integers. This is the only place the repunit sum is
expanded; everything below consumes this square form. -/
theorem sq_eq_F7_of_sol {x y : ℕ}
    (h : x ^ 2 + x + 1 = repunit y 14) :
    ((2 * x + 1 : ℕ) : ℤ) ^ 2 = F7 (y : ℤ) := by
  have hrep : repunit y 14
      = 1 + y + y ^ 2 + y ^ 3 + y ^ 4 + y ^ 5 + y ^ 6 + y ^ 7
        + y ^ 8 + y ^ 9 + y ^ 10 + y ^ 11 + y ^ 12 + y ^ 13 := by
    simp [repunit, Finset.sum_range_succ]
  rw [hrep] at h
  have h' : ((x : ℤ)) ^ 2 + x + 1
      = 1 + y + y ^ 2 + y ^ 3 + y ^ 4 + y ^ 5 + y ^ 6 + y ^ 7
        + y ^ 8 + y ^ 9 + y ^ 10 + y ^ 11 + y ^ 12 + y ^ 13 := by
    exact_mod_cast h
  unfold F7
  push_cast
  linear_combination 4 * h'

/-! ## Abstract odd-valuation kills, dvd / not-dvd form

A square has even 3-adic valuation. Only the two instances the
subdisk refinement consumes are proved, elementarily: 3 ∣ X^2
forces 3 ∣ X (prime), hence 9 ∣ X^2; and 27 ∣ X^2 forces
3 ∣ X, write X = 3u, then 3 ∣ u^2 forces 3 ∣ u, hence
81 ∣ X^2. No valuation function is introduced. -/

/-- v3 = 1 kill: 3 ∣ F but 9 ∤ F excludes F = X^2. -/
theorem false_of_v3_eq_one {X F : ℤ} (h : X ^ 2 = F)
    (h3 : (3 : ℤ) ∣ F) (h9 : ¬ (9 : ℤ) ∣ F) : False := by
  have hX : (3 : ℤ) ∣ X :=
    Prime.dvd_of_dvd_pow Int.prime_three (by rw [h]; exact h3)
  obtain ⟨u, hu⟩ := hX
  apply h9
  rw [← h, hu]
  use u ^ 2
  ring

/-- v3 = 3 kill: 27 ∣ F but 81 ∤ F excludes F = X^2. -/
theorem false_of_v3_eq_three {X F : ℤ} (h : X ^ 2 = F)
    (h27 : (27 : ℤ) ∣ F) (h81 : ¬ (81 : ℤ) ∣ F) : False := by
  have h3 : (3 : ℤ) ∣ F := dvd_trans (by norm_num) h27
  have hX : (3 : ℤ) ∣ X :=
    Prime.dvd_of_dvd_pow Int.prime_three (by rw [h]; exact h3)
  obtain ⟨u, hu⟩ := hX
  have hu3 : (3 : ℤ) ∣ u := by
    refine Prime.dvd_of_dvd_pow (n := 2) Int.prime_three ?_
    obtain ⟨k, hk⟩ := h27
    refine ⟨k, ?_⟩
    have h9 : 9 * u ^ 2 = 27 * k := by
      have hthis : (3 * u) ^ 2 = 27 * k := by rw [← hu, h, hk]
      linear_combination hthis
    omega
  obtain ⟨v, hv⟩ := hu3
  apply h81
  rw [← h, hu, hv]
  use v ^ 2
  ring

/-- Subdisk forcing: x % 9 = 4 gives 9 ∣ 2x + 1, hence
81 ∣ (2x + 1)^2. Stated over ℕ, where the congruence lives. -/
theorem eightyone_dvd_sq_of_mod9 {x : ℕ} (hx : x % 9 = 4) :
    81 ∣ (2 * x + 1) ^ 2 := by
  have h9 : 9 ∣ 2 * x + 1 := by
    rw [Nat.dvd_iff_mod_eq_zero]
    omega
  obtain ⟨u, hu⟩ := h9
  rw [hu]
  use u ^ 2
  ring

/-! ## Residue certificates

Each certificate is a finite decide over ZMod m, in the style
of h2_t22_finite.lean kill_mod_residue: cast the square
equation, pin the y residue, and let the kernel check that no
square equals F7 at that residue. Sizes: ZMod 9 with two
residues is 81 pairs; ZMod 81 with two residues is 6561 pairs
and is the expensive one -- if kernel decide is slow there,
replace it by false_of_v3_eq_three plus the two residue facts
F7(29) % 81 = 27 and F7(56) % 81 = 54, each a single decide.
The x % 9 = 4 kill needs no ZMod 81 certificate: 81 ∣ F7(y)
over ℤ contradicts F7(y) % 27 = 18, a ZMod 27 residue fact. -/

/-- Cast helper: y % m = r pins (y : ZMod m) = r. Copied shape
from h2_t22_finite.lean cast_eq_of_mod. -/
theorem cast_eq_of_mod {m y r : ℕ} (hr : r < m) (h : y % m = r) :
    (y : ZMod m) = r := by
  rw [ZMod.natCast_eq_natCast_iff]
  show y % m = r % m
  rw [Nat.mod_eq_of_lt hr]
  exact h

/-- v3 = 1 classes: y % 9 in {5, 8} (hence y % 27 in
{5, 8, 14, 17, 23, 26}) has no C7 solution. -/
theorem no_sol_y_mod9_five_eight {x y : ℕ}
    (hy : y % 9 = 5 ∨ y % 9 = 8)
    (h : x ^ 2 + x + 1 = repunit y 14) : False := by
  have hsq := sq_eq_F7_of_sol h
  have hcast : (((2 * x + 1 : ℕ) : ℤ) : ZMod 9) ^ 2
      = F7 (y : ZMod 9) := by
    have := congrArg (fun n : ℤ => (n : ZMod 9)) hsq
    push_cast [F7] at this ⊢
    convert this using 2 <;> ring
  rcases hy with hy | hy
  · have hy' : (y : ZMod 9) = 5 := cast_eq_of_mod (by norm_num) hy
    rw [hy'] at hcast
    exact (by decide : ∀ b : ZMod 9, b ^ 2 ≠ F7 5) _ hcast
  · have hy' : (y : ZMod 9) = 8 := cast_eq_of_mod (by norm_num) hy
    rw [hy'] at hcast
    exact (by decide : ∀ b : ZMod 9, b ^ 2 ≠ F7 8) _ hcast

/-- v3 = 3 classes: y % 81 in {29, 56} has no C7 solution.
This is what forces a survivor of the x % 9 = 4 subdisk into
y % 81 = 2, the input to the mod 243 split. -/
theorem no_sol_y_mod81_29_56 {x y : ℕ}
    (hy : y % 81 = 29 ∨ y % 81 = 56)
    (h : x ^ 2 + x + 1 = repunit y 14) : False := by
  have hsq := sq_eq_F7_of_sol h
  have hcast : (((2 * x + 1 : ℕ) : ℤ) : ZMod 81) ^ 2
      = F7 (y : ZMod 81) := by
    have := congrArg (fun n : ℤ => (n : ZMod 81)) hsq
    push_cast [F7] at this ⊢
    convert this using 2 <;> ring
  rcases hy with hy | hy
  · have hy' : (y : ZMod 81) = 29 := cast_eq_of_mod (by norm_num) hy
    rw [hy'] at hcast
    exact (by decide : ∀ b : ZMod 81, b ^ 2 ≠ F7 29) _ hcast
  · have hy' : (y : ZMod 81) = 56 := cast_eq_of_mod (by norm_num) hy
    rw [hy'] at hcast
    exact (by decide : ∀ b : ZMod 81, b ^ 2 ≠ F7 56) _ hcast

/-- The quick win: on the surviving subdisk x % 9 = 4, the
v3 = 2 classes y % 27 in {11, 20} are already dead, because
x % 9 = 4 forces 81 ∣ F7(y) while F7(y) % 27 is 9 resp. 18.
Branch B endgame y % 36 = 20 lifts to y % 27 = 20 or 2; the
20 lift dies here, no Coleman dominance check needed. -/
theorem no_sol_x_mod9_four_y_mod27 {x y : ℕ}
    (hx : x % 9 = 4) (hy : y % 27 = 11 ∨ y % 27 = 20)
    (h : x ^ 2 + x + 1 = repunit y 14) : False := by
  have h81 : 81 ∣ (2 * x + 1) ^ 2 := eightyone_dvd_sq_of_mod9 hx
  have hsq := sq_eq_F7_of_sol h
  -- Cast to ZMod 27: the square is 0 there since 27 ∣ 81,
  -- but F7(y) is 9 or 18 at the two y residues.
  have hcast : (((2 * x + 1 : ℕ) : ℤ) : ZMod 27) ^ 2
      = F7 (y : ZMod 27) := by
    have := congrArg (fun n : ℤ => (n : ZMod 27)) hsq
    push_cast [F7] at this ⊢
    convert this using 2 <;> ring
  have hzero : (((2 * x + 1 : ℕ) : ℤ) : ZMod 27) ^ 2 = 0 := by
    have h27 : 27 ∣ (2 * x + 1) ^ 2 := dvd_trans (by norm_num) h81
    have : (((2 * x + 1) ^ 2 : ℕ) : ZMod 27) = 0 :=
      (ZMod.natCast_eq_zero_iff _ _).mpr h27
    push_cast at this ⊢
    convert this using 2 <;> ring
  rw [hzero] at hcast
  rcases hy with hy | hy
  · have hy' : (y : ZMod 27) = 11 := cast_eq_of_mod (by norm_num) hy
    rw [hy'] at hcast
    exact (by decide : (0 : ZMod 27) ≠ F7 11) hcast
  · have hy' : (y : ZMod 27) = 20 := cast_eq_of_mod (by norm_num) hy
    rw [hy'] at hcast
    exact (by decide : (0 : ZMod 27) ≠ F7 20) hcast

/-- Survivor statement, assembled: a C7 solution on the
x % 9 = 4 subdisk with y % 9 = 2 (the endgame disk) and
y % 27 ≠ 2 is impossible, and y % 81 ∈ {29, 56} is impossible
outright; so any survivor has y % 81 = 2. The y % 27 = 11
case is included for completeness even though y % 9 = 2
excludes it. Remaining work after this lemma is exactly the
y % 243 ∈ {2, 83, 164} dominance split, which is Coleman
data, not valuation. -/
theorem survivor_y_mod81_eq_two {x y : ℕ}
    (hx : x % 9 = 4) (hy9 : y % 9 = 2)
    (h : x ^ 2 + x + 1 = repunit y 14) :
    y % 81 = 2 := by
  have h81lt : y % 81 < 81 := Nat.mod_lt y (by norm_num)
  -- y % 81 % 9 = y % 9 = 2 restricts to nine classes;
  -- v3 = 1 kills {5, 8} mod 9 lifts, v3 = 2 kills 11, 20
  -- mod 27 lifts, v3 = 3 kills 29, 56. omega enumerates the
  -- arithmetic; the kills above do the mathematics. The
  -- interval_cases-free form: by_contra plus omega on the
  -- three residue projections, then dispatch. Main agent:
  -- if omega cannot split the disjunction, replace with
  -- interval_cases (y % 81) and 81 goals, most closed by
  -- omega against hy9.
  by_contra hne
  have h27 : y % 27 = 2 ∨ y % 27 = 11 ∨ y % 27 = 20 := by
    have h1 : y % 27 % 9 = 2 := by
      rw [Nat.mod_mod_of_dvd y (by norm_num : 9 ∣ 27)]
      exact hy9
    have h2 : y % 27 < 27 := Nat.mod_lt y (by norm_num)
    omega
  rcases h27 with h27 | h27 | h27
  · -- y % 27 = 2: lifts to y % 81 in {2, 29, 56}.
    have h81cases : y % 81 = 2 ∨ y % 81 = 29 ∨ y % 81 = 56 := by
      have h1 : y % 81 % 27 = 2 := by
        rw [Nat.mod_mod_of_dvd y (by norm_num : 27 ∣ 81)]
        exact h27
      omega
    rcases h81cases with h81 | h81 | h81
    · exact hne h81
    · exact no_sol_y_mod81_29_56 (Or.inl h81) h
    · exact no_sol_y_mod81_29_56 (Or.inr h81) h
  · exact no_sol_x_mod9_four_y_mod27 hx (Or.inl h27) h
  · exact no_sol_x_mod9_four_y_mod27 hx (Or.inr h27) h

end GoormaghtighH2ValuationKill

-- Check (main agent, serialized, after quiesce/memory pre-flight):
--   cp drafts/valuation_kill_lean.lean.txt h2_valuation_kill.lean
--   ./h2_check.sh h2_valuation_kill.lean drafts/check_20261219_valuation_kill.log
-- Likely first-check failure points, in order:
--   1. sq_eq_F7_of_sol: simp [Finset.sum_range_succ] expansion
--      shape, exact_mod_cast across the 14-term sum, linarith
--      treating y^i as atoms (should work: linear in atoms).
--   2. push_cast [F7] / convert using 2 ring dance in the three
--      cast blocks; if convert misfires, replace with
--      have : F7 (y : ZMod m) = ((F7 (y : ℤ) : ℤ) : ZMod m) by
--      simp [F7]; push_cast; ring, then rw.
--   3. Int.prime_three name/namespace at the pin (present in
--      Mathlib/Data/Nat/Prime/Int.lean at the workspace pin;
--      submission pin v4.33.1 to re-verify at integration).
--   4. ZMod 81 decide cost (6561 pairs, kernel). Fallback in
--      the residue-certificate comment above.
--   5. Nat.mod_mod_of_dvd argument order in survivor lemma.
--
-- Friction footer: slowed by the f7/F7 model collision between
-- the ramified-disk draft (f7 = y + ... + y^13) and the
-- user-supplied valuation claim (F7 = 4 R_14 - 3); the claim is
-- correct only for the second, and the header now pins which.
-- Guessed: push_cast/convert cast shapes and ZMod 81 decide
-- cost, both unmeasured since author runs no Lean. Rule that
-- would help: valuation briefs state the exact polynomial whose
-- valuation is claimed, in desk coordinates, before any residue
-- table; and residue-kill drafts state the decide certificate
-- size per modulus so kernel cost is budgeted up front.
