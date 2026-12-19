-- DRAFT (unchecked, no Lean run -- serialized check owed).
-- Branch B finite-range elimination: 2000 < y <= 3640, y % 36 = 20,
-- t in {7, 13, 19} (curve_B_small; log y < 8.2 side).
-- Source: drafts/h2_branchB_bridge.md sec.3, drafts/h2_branchB_sieve.py.
-- 45 candidates y = 2036, 2072, ..., 3620; no leaf preloads needed:
-- every (y, t) pair (135) is killed by smallest prime p <= 29 with
-- 4*R_{2t}(y) - 3 a non-residue mod p, equivalently
-- a^2 + a + 1 != R_{2t}(y) in ZMod p for all a (Python brute-force
-- verified over ZMod p, not only Legendre, 2026-12-19).
-- Certificate-prime histogram over 135 pairs: {5: 63, 7: 25, 11: 24, 13: 7, 17: 11, 19: 2, 23: 1, 29: 2}.
-- Minimal imports only (Jason's rule); expand only if check demands.
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Finset.Range
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.IntervalCases
import Mathlib.Tactic.NormNum

/-!
# Branch B finite range (`curve_B_small`)

Desk letters: `x ^ 2 + x + 1 = R_{2t}(y)`, `y` small base.
On leaf R1.H2.R1.H2, `y % 18 = 2` plus `4 ∣ y` gives
`y % 36 = 20`; spectral tail gives `t ∈ {7, 13, 19}` for
`y > 2000`.  The `log y < 8.2` side is `y ≤ 3640`
(`e^8.2 = 3640.95...`; that numeric step is owed elsewhere,
this file takes `y ≤ 3640` as hypothesis).  Remaining finite
range: 45 values of `y`, killed pair-by-pair mod `p ≤ 29`.

Structure mirrors `drafts/h2_t22_finite_v2.lean.txt`:
`kill_mod` reduces to a `decide` certificate in `ZMod p`;
dispatch is `t` (3 cases) then `interval_cases k` for
`y = 36 * k + 20`, `56 ≤ k ≤ 100` (45 cases each).
No preload filters (mod 17/13/7, Jacobi 241, nonsquare)
are used, so no preload formalization is owed here.

Check risks (serialized check owed, not run):
- `kill_mod` cast normal form: explicit simp set
  `Nat.cast_add/pow/one/sum`; fallback `exact_mod_cast h'`.
- `decide` on `∀ a : ZMod p, ...`: `ZMod.fintype` +
  `Fintype.decidableForallFintype`; kernel cost ≤ 29 values
  × ≤ 38-term sum per certificate, 135 certificates.
  Fallback: `by intro a; fin_cases a <;> decide`
  (needs `Mathlib.Tactic.FinCases`, not imported unless demanded).
- `interval_cases k` with `y` replaced by `36 * k + 20`:
  certificates see `(36 * 56 + 20 : ZMod p)` etc.; `decide`
  must evaluate the arithmetic -- expected fine.
- `omega` deriving `∃ k, y = 36 * k + 20` from `y % 36 = 20`
  and bounds `56 ≤ k ≤ 100` from `2000 < 36 * k + 20 ≤ 3640`.
- Integration: align `repunit` with `Goormaghtigh.repunit`;
  equation form here is `x^2+x+1 = repunit y (2*t)`, glue
  from leaf `repunit x 3 ≠ repunit y (2*t)` owed in bridge.

Credit: Gemini (Google) Neon High -- theorem guidance.
-/

namespace GoormaghtighH2BranchBFinite

/-- Repunit `R_n(y) = 1 + y + ... + y^(n-1)` over `ℕ`
(align with `Goormaghtigh.repunit` on integration). -/
def repunit (y n : ℕ) : ℕ := ∑ i ∈ Finset.range n, y ^ i

/-- Modular kill: if `x ^ 2 + x + 1 = R_n(y)` has no solution
in `ZMod p`, it has none in `ℕ`. -/
theorem kill_mod {p x y n : ℕ}
    (hc : ∀ a : ZMod p, a ^ 2 + a + 1
      ≠ ∑ i ∈ Finset.range n, (y : ZMod p) ^ i)
    (h : x ^ 2 + x + 1 = repunit y n) : False := by
  apply hc (x : ZMod p)
  have h' := congrArg (fun m : ℕ => (m : ZMod p)) h
  simp only [repunit, Nat.cast_add, Nat.cast_pow, Nat.cast_one,
    Nat.cast_sum] at h'
  exact h'

/-- No branch-B solution in the finite range left by the
formalized spectral tail: `2000 < y ≤ 3640`, `y % 36 = 20`,
`t ∈ {7, 13, 19}`.  45 `y`-values × 3 `t`-values, each
killed by the certificate prime in its trailing comment. -/
theorem no_branchB_finite {x y t : ℕ} (hy1 : 2000 < y)
    (hy2 : y ≤ 3640) (h36 : y % 36 = 20)
    (ht : t = 7 ∨ t = 13 ∨ t = 19)
    (h : x ^ 2 + x + 1 = repunit y (2 * t)) : False := by
  obtain ⟨k, rfl⟩ : ∃ k, y = 36 * k + 20 := ⟨y / 36, by omega⟩
  have hk1 : 56 ≤ k := by omega
  have hk2 : k ≤ 100 := by omega
  rcases ht with rfl | rfl | rfl
  · -- t = 7
    interval_cases k
    · exact kill_mod (p := 5) (by decide) h  -- y = 2036, t = 7
    · exact kill_mod (p := 11) (by decide) h  -- y = 2072, t = 7
    · exact kill_mod (p := 5) (by decide) h  -- y = 2108, t = 7
    · exact kill_mod (p := 5) (by decide) h  -- y = 2144, t = 7
    · exact kill_mod (p := 7) (by decide) h  -- y = 2180, t = 7
    · exact kill_mod (p := 5) (by decide) h  -- y = 2216, t = 7
    · exact kill_mod (p := 17) (by decide) h  -- y = 2252, t = 7
    · exact kill_mod (p := 5) (by decide) h  -- y = 2288, t = 7
    · exact kill_mod (p := 5) (by decide) h  -- y = 2324, t = 7
    · exact kill_mod (p := 11) (by decide) h  -- y = 2360, t = 7
    · exact kill_mod (p := 5) (by decide) h  -- y = 2396, t = 7
    · exact kill_mod (p := 7) (by decide) h  -- y = 2432, t = 7
    · exact kill_mod (p := 5) (by decide) h  -- y = 2468, t = 7
    · exact kill_mod (p := 5) (by decide) h  -- y = 2504, t = 7
    · exact kill_mod (p := 11) (by decide) h  -- y = 2540, t = 7
    · exact kill_mod (p := 5) (by decide) h  -- y = 2576, t = 7
    · exact kill_mod (p := 17) (by decide) h  -- y = 2612, t = 7
    · exact kill_mod (p := 5) (by decide) h  -- y = 2648, t = 7
    · exact kill_mod (p := 5) (by decide) h  -- y = 2684, t = 7
    · exact kill_mod (p := 7) (by decide) h  -- y = 2720, t = 7
    · exact kill_mod (p := 5) (by decide) h  -- y = 2756, t = 7
    · exact kill_mod (p := 11) (by decide) h  -- y = 2792, t = 7
    · exact kill_mod (p := 5) (by decide) h  -- y = 2828, t = 7
    · exact kill_mod (p := 5) (by decide) h  -- y = 2864, t = 7
    · exact kill_mod (p := 11) (by decide) h  -- y = 2900, t = 7
    · exact kill_mod (p := 5) (by decide) h  -- y = 2936, t = 7
    · exact kill_mod (p := 7) (by decide) h  -- y = 2972, t = 7
    · exact kill_mod (p := 5) (by decide) h  -- y = 3008, t = 7
    · exact kill_mod (p := 5) (by decide) h  -- y = 3044, t = 7
    · exact kill_mod (p := 29) (by decide) h  -- y = 3080, t = 7
    · exact kill_mod (p := 5) (by decide) h  -- y = 3116, t = 7
    · exact kill_mod (p := 11) (by decide) h  -- y = 3152, t = 7
    · exact kill_mod (p := 5) (by decide) h  -- y = 3188, t = 7
    · exact kill_mod (p := 5) (by decide) h  -- y = 3224, t = 7
    · exact kill_mod (p := 11) (by decide) h  -- y = 3260, t = 7
    · exact kill_mod (p := 5) (by decide) h  -- y = 3296, t = 7
    · exact kill_mod (p := 11) (by decide) h  -- y = 3332, t = 7
    · exact kill_mod (p := 5) (by decide) h  -- y = 3368, t = 7
    · exact kill_mod (p := 5) (by decide) h  -- y = 3404, t = 7
    · exact kill_mod (p := 7) (by decide) h  -- y = 3440, t = 7
    · exact kill_mod (p := 5) (by decide) h  -- y = 3476, t = 7
    · exact kill_mod (p := 19) (by decide) h  -- y = 3512, t = 7
    · exact kill_mod (p := 5) (by decide) h  -- y = 3548, t = 7
    · exact kill_mod (p := 5) (by decide) h  -- y = 3584, t = 7
    · exact kill_mod (p := 17) (by decide) h  -- y = 3620, t = 7
  · -- t = 13
    interval_cases k
    · exact kill_mod (p := 11) (by decide) h  -- y = 2036, t = 13
    · exact kill_mod (p := 13) (by decide) h  -- y = 2072, t = 13
    · exact kill_mod (p := 5) (by decide) h  -- y = 2108, t = 13
    · exact kill_mod (p := 5) (by decide) h  -- y = 2144, t = 13
    · exact kill_mod (p := 7) (by decide) h  -- y = 2180, t = 13
    · exact kill_mod (p := 7) (by decide) h  -- y = 2216, t = 13
    · exact kill_mod (p := 11) (by decide) h  -- y = 2252, t = 13
    · exact kill_mod (p := 5) (by decide) h  -- y = 2288, t = 13
    · exact kill_mod (p := 5) (by decide) h  -- y = 2324, t = 13
    · exact kill_mod (p := 7) (by decide) h  -- y = 2360, t = 13
    · exact kill_mod (p := 17) (by decide) h  -- y = 2396, t = 13
    · exact kill_mod (p := 7) (by decide) h  -- y = 2432, t = 13
    · exact kill_mod (p := 5) (by decide) h  -- y = 2468, t = 13
    · exact kill_mod (p := 5) (by decide) h  -- y = 2504, t = 13
    · exact kill_mod (p := 11) (by decide) h  -- y = 2540, t = 13
    · exact kill_mod (p := 11) (by decide) h  -- y = 2576, t = 13
    · exact kill_mod (p := 7) (by decide) h  -- y = 2612, t = 13
    · exact kill_mod (p := 5) (by decide) h  -- y = 2648, t = 13
    · exact kill_mod (p := 5) (by decide) h  -- y = 2684, t = 13
    · exact kill_mod (p := 7) (by decide) h  -- y = 2720, t = 13
    · exact kill_mod (p := 29) (by decide) h  -- y = 2756, t = 13
    · exact kill_mod (p := 13) (by decide) h  -- y = 2792, t = 13
    · exact kill_mod (p := 5) (by decide) h  -- y = 2828, t = 13
    · exact kill_mod (p := 5) (by decide) h  -- y = 2864, t = 13
    · exact kill_mod (p := 11) (by decide) h  -- y = 2900, t = 13
    · exact kill_mod (p := 7) (by decide) h  -- y = 2936, t = 13
    · exact kill_mod (p := 7) (by decide) h  -- y = 2972, t = 13
    · exact kill_mod (p := 5) (by decide) h  -- y = 3008, t = 13
    · exact kill_mod (p := 5) (by decide) h  -- y = 3044, t = 13
    · exact kill_mod (p := 17) (by decide) h  -- y = 3080, t = 13
    · exact kill_mod (p := 7) (by decide) h  -- y = 3116, t = 13
    · exact kill_mod (p := 19) (by decide) h  -- y = 3152, t = 13
    · exact kill_mod (p := 5) (by decide) h  -- y = 3188, t = 13
    · exact kill_mod (p := 5) (by decide) h  -- y = 3224, t = 13
    · exact kill_mod (p := 13) (by decide) h  -- y = 3260, t = 13
    · exact kill_mod (p := 11) (by decide) h  -- y = 3296, t = 13
    · exact kill_mod (p := 11) (by decide) h  -- y = 3332, t = 13
    · exact kill_mod (p := 5) (by decide) h  -- y = 3368, t = 13
    · exact kill_mod (p := 5) (by decide) h  -- y = 3404, t = 13
    · exact kill_mod (p := 7) (by decide) h  -- y = 3440, t = 13
    · exact kill_mod (p := 7) (by decide) h  -- y = 3476, t = 13
    · exact kill_mod (p := 17) (by decide) h  -- y = 3512, t = 13
    · exact kill_mod (p := 5) (by decide) h  -- y = 3548, t = 13
    · exact kill_mod (p := 5) (by decide) h  -- y = 3584, t = 13
    · exact kill_mod (p := 7) (by decide) h  -- y = 3620, t = 13
  · -- t = 19
    interval_cases k
    · exact kill_mod (p := 11) (by decide) h  -- y = 2036, t = 19
    · exact kill_mod (p := 13) (by decide) h  -- y = 2072, t = 19
    · exact kill_mod (p := 5) (by decide) h  -- y = 2108, t = 19
    · exact kill_mod (p := 5) (by decide) h  -- y = 2144, t = 19
    · exact kill_mod (p := 7) (by decide) h  -- y = 2180, t = 19
    · exact kill_mod (p := 7) (by decide) h  -- y = 2216, t = 19
    · exact kill_mod (p := 17) (by decide) h  -- y = 2252, t = 19
    · exact kill_mod (p := 5) (by decide) h  -- y = 2288, t = 19
    · exact kill_mod (p := 5) (by decide) h  -- y = 2324, t = 19
    · exact kill_mod (p := 11) (by decide) h  -- y = 2360, t = 19
    · exact kill_mod (p := 17) (by decide) h  -- y = 2396, t = 19
    · exact kill_mod (p := 7) (by decide) h  -- y = 2432, t = 19
    · exact kill_mod (p := 5) (by decide) h  -- y = 2468, t = 19
    · exact kill_mod (p := 5) (by decide) h  -- y = 2504, t = 19
    · exact kill_mod (p := 11) (by decide) h  -- y = 2540, t = 19
    · exact kill_mod (p := 17) (by decide) h  -- y = 2576, t = 19
    · exact kill_mod (p := 17) (by decide) h  -- y = 2612, t = 19
    · exact kill_mod (p := 5) (by decide) h  -- y = 2648, t = 19
    · exact kill_mod (p := 5) (by decide) h  -- y = 2684, t = 19
    · exact kill_mod (p := 7) (by decide) h  -- y = 2720, t = 19
    · exact kill_mod (p := 11) (by decide) h  -- y = 2756, t = 19
    · exact kill_mod (p := 13) (by decide) h  -- y = 2792, t = 19
    · exact kill_mod (p := 5) (by decide) h  -- y = 2828, t = 19
    · exact kill_mod (p := 5) (by decide) h  -- y = 2864, t = 19
    · exact kill_mod (p := 11) (by decide) h  -- y = 2900, t = 19
    · exact kill_mod (p := 7) (by decide) h  -- y = 2936, t = 19
    · exact kill_mod (p := 7) (by decide) h  -- y = 2972, t = 19
    · exact kill_mod (p := 5) (by decide) h  -- y = 3008, t = 19
    · exact kill_mod (p := 5) (by decide) h  -- y = 3044, t = 19
    · exact kill_mod (p := 23) (by decide) h  -- y = 3080, t = 19
    · exact kill_mod (p := 13) (by decide) h  -- y = 3116, t = 19
    · exact kill_mod (p := 11) (by decide) h  -- y = 3152, t = 19
    · exact kill_mod (p := 5) (by decide) h  -- y = 3188, t = 19
    · exact kill_mod (p := 5) (by decide) h  -- y = 3224, t = 19
    · exact kill_mod (p := 13) (by decide) h  -- y = 3260, t = 19
    · exact kill_mod (p := 11) (by decide) h  -- y = 3296, t = 19
    · exact kill_mod (p := 11) (by decide) h  -- y = 3332, t = 19
    · exact kill_mod (p := 5) (by decide) h  -- y = 3368, t = 19
    · exact kill_mod (p := 5) (by decide) h  -- y = 3404, t = 19
    · exact kill_mod (p := 7) (by decide) h  -- y = 3440, t = 19
    · exact kill_mod (p := 7) (by decide) h  -- y = 3476, t = 19
    · exact kill_mod (p := 17) (by decide) h  -- y = 3512, t = 19
    · exact kill_mod (p := 5) (by decide) h  -- y = 3548, t = 19
    · exact kill_mod (p := 5) (by decide) h  -- y = 3584, t = 19
    · exact kill_mod (p := 11) (by decide) h  -- y = 3620, t = 19

end GoormaghtighH2BranchBFinite
