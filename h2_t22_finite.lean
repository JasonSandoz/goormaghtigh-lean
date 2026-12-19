-- DRAFT v2 (unchecked, no Lean run by author -- serialized check owed).
-- t = 22 finite-range elimination, branch A (y % 12 = 0).
-- Hardened over v1: p = 5 forcing lemma replaces 110 of 137
-- interval_cases goals; only 27 cases (y = 60 * m) remain.
-- Minimal imports only (Jason's rule); expand only if check demands.
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Finset.Range
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.IntervalCases
import Mathlib.Tactic.NormNum

/-!
# `t = 22` elimination (finite `y`-range), v2

Desk letters: `x ^ 2 + x + 1 = R_44(y)`, `y` small base.
Spectral tail (adapter, conditional on `hg`): `t ≤ 22`, and
`t ≤ 21` once `log y ≥ 8.2`, i.e. `y ≥ 3641`.  Branch B
(`y % 12 = 8`) excludes `t = 22` already (every divisor of `t`
is `≡ 1 (mod 6)` in leaf H2; `22 = 2 * 11`).  So `t = 22`
survives only on branch A, `2000 < y ≤ 3640`, `y % 12 = 0`:
137 candidates (see `drafts/h2_t22_plan.md`).

v2 structure (hardening vs v1's 137 `interval_cases` goals):
1. `five_dvd_of_sol`: mod 5, `R_44(y)` is a value of
   `a ^ 2 + a + 1` only when `y ≡ 0 (mod 5)` (residues 1..4
   killed by four `decide` certificates).  Hence `5 ∣ y`,
   so with `y % 12 = 0`, `y = 60 * m`, `34 ≤ m ≤ 60`: 27 cases.
2. Each of the 27 killed by smallest certificate prime in
   `{7, 11, 13, 17}` (Python re-verified 2026-12-18).

Risk notes for the serialized check:
- `kill_mod` cast normal form: v2 replaces bare `push_cast`
  with explicit simp set `Nat.cast_add/pow/one/sum`
  (`Nat.cast_sum` is `@[simp, norm_cast]` in
  `Mathlib.Algebra.BigOperators.Ring.Finset`, imported above).
  Fallback if shape differs: `exact_mod_cast h'`.
- `decide` on `∀ a : ZMod p, ...`: instances are
  `ZMod.fintype` (NeZero p, from literal p) +
  `Fintype.decidableForallFintype` + `DecidableEq (ZMod p)`.
  Kernel evaluates ≤ 17 values × 44-term sum: cheap.
  Fallback per certificate: `by intro a; fin_cases a <;> decide`
  (needs `import Mathlib.Tactic.FinCases`, deliberately not
  imported unless check demands it).
- `interval_cases m`: 27 goals, down from 137.

Credit: Gemini (Google) Neon High -- theorem guidance.
-/

namespace GoormaghtighH2T22

/-- Repunit `R_n(y) = 1 + y + ... + y^(n-1)` over `ℕ`
(align with `Goormaghtigh.repunit` on integration). -/
def repunit (y n : ℕ) : ℕ := ∑ i ∈ Finset.range n, y ^ i

/-- Modular kill, residue form: if `y ≡ r` in `ZMod p` and
`x ^ 2 + x + 1 = R_44(r)` has no solution in `ZMod p`, then
`x ^ 2 + x + 1 = repunit y 44` has none in `ℕ`. -/
theorem kill_mod_residue {p x y r : ℕ} (hy : (y : ZMod p) = r)
    (hc : ∀ a : ZMod p, a ^ 2 + a + 1
      ≠ ∑ i ∈ Finset.range 44, (r : ZMod p) ^ i)
    (h : x ^ 2 + x + 1 = repunit y 44) : False := by
  apply hc (x : ZMod p)
  have h' := congrArg (fun n : ℕ => (n : ZMod p)) h
  simp only [repunit, Nat.cast_add, Nat.cast_pow, Nat.cast_one,
    Nat.cast_sum, hy] at h'
  exact h'

/-- Modular kill, concrete `y` (residue form with `r = y`). -/
theorem kill_mod {p x y : ℕ}
    (hc : ∀ a : ZMod p, a ^ 2 + a + 1
      ≠ ∑ i ∈ Finset.range 44, (y : ZMod p) ^ i)
    (h : x ^ 2 + x + 1 = repunit y 44) : False :=
  kill_mod_residue rfl hc h

/-- `(y : ZMod p) = r` from `y % p = r`, `r < p`. -/
theorem cast_eq_of_mod {p y r : ℕ} (hr : r < p) (h : y % p = r) :
    (y : ZMod p) = r := by
  rw [ZMod.natCast_eq_natCast_iff]
  show y % p = r % p
  rw [Nat.mod_eq_of_lt hr]
  exact h

/-- p = 5 forcing: any solution has `5 ∣ y`.
Residues `y % 5 ∈ {1, 2, 3, 4}` are killed by `decide`
certificates in `ZMod 5` (only `y ≡ 0` survives mod 5). -/
theorem five_dvd_of_sol {x y : ℕ}
    (h : x ^ 2 + x + 1 = repunit y 44) : 5 ∣ y := by
  by_contra hd
  have hlt : y % 5 < 5 := Nat.mod_lt y (by norm_num)
  have hne : y % 5 ≠ 0 := by
    intro h0
    exact hd (Nat.dvd_of_mod_eq_zero h0)
  have hcases : y % 5 = 1 ∨ y % 5 = 2 ∨ y % 5 = 3 ∨ y % 5 = 4 := by
    omega
  rcases hcases with hmod | hmod | hmod | hmod
  · exact kill_mod_residue (p := 5) (r := 1)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 5) (r := 2)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 5) (r := 3)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h
  · exact kill_mod_residue (p := 5) (r := 4)
      (cast_eq_of_mod (by norm_num) hmod) (by decide) h

/-- No `t = 22` solution on branch A in the finite range left
by the formalized spectral tail.  `5 ∣ y` and `y % 12 = 0`
give `y = 60 * m`, `34 ≤ m ≤ 60` (27 values); certificate
prime per case in trailing comment. -/
theorem no_t22_branchA {x y : ℕ} (hy1 : 2000 < y) (hy2 : y ≤ 3640)
    (h12 : y % 12 = 0)
    (h : x ^ 2 + x + 1 = repunit y 44) : False := by
  obtain ⟨k, rfl⟩ : 12 ∣ y := Nat.dvd_of_mod_eq_zero h12
  have h5k : 5 ∣ k := by
    have h5 := five_dvd_of_sol h
    exact (Nat.Coprime.dvd_of_dvd_mul_left (by decide) h5)
  obtain ⟨m, rfl⟩ := h5k
  -- now y = 12 * (5 * m), bounds give 34 ≤ m ≤ 60
  have hm1 : 34 ≤ m := by omega
  have hm2 : m ≤ 60 := by omega
  interval_cases m
  · exact kill_mod (p := 7) (by decide) h  -- y = 2040
  · exact kill_mod (p := 11) (by decide) h  -- y = 2100
  · exact kill_mod (p := 7) (by decide) h  -- y = 2160
  · exact kill_mod (p := 7) (by decide) h  -- y = 2220
  · exact kill_mod (p := 17) (by decide) h  -- y = 2280
  · exact kill_mod (p := 17) (by decide) h  -- y = 2340
  · exact kill_mod (p := 11) (by decide) h  -- y = 2400
  · exact kill_mod (p := 7) (by decide) h  -- y = 2460
  · exact kill_mod (p := 11) (by decide) h  -- y = 2520
  · exact kill_mod (p := 7) (by decide) h  -- y = 2580
  · exact kill_mod (p := 7) (by decide) h  -- y = 2640
  · exact kill_mod (p := 13) (by decide) h  -- y = 2700
  · exact kill_mod (p := 11) (by decide) h  -- y = 2760
  · exact kill_mod (p := 11) (by decide) h  -- y = 2820
  · exact kill_mod (p := 7) (by decide) h  -- y = 2880
  · exact kill_mod (p := 17) (by decide) h  -- y = 2940
  · exact kill_mod (p := 7) (by decide) h  -- y = 3000
  · exact kill_mod (p := 7) (by decide) h  -- y = 3060
  · exact kill_mod (p := 11) (by decide) h  -- y = 3120
  · exact kill_mod (p := 11) (by decide) h  -- y = 3180
  · exact kill_mod (p := 11) (by decide) h  -- y = 3240
  · exact kill_mod (p := 7) (by decide) h  -- y = 3300
  · exact kill_mod (p := 17) (by decide) h  -- y = 3360
  · exact kill_mod (p := 7) (by decide) h  -- y = 3420
  · exact kill_mod (p := 7) (by decide) h  -- y = 3480
  · exact kill_mod (p := 11) (by decide) h  -- y = 3540
  · exact kill_mod (p := 17) (by decide) h  -- y = 3600

end GoormaghtighH2T22
