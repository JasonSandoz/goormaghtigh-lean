-- DRAFT, UNCHECKED, no Lean run by swarm agent; main agent checks
-- serially. Extension of h2_t22_finite.lean no_t22_branchA from
-- y <= 3640 to y <= 4096, per drafts/closed_small_assembly_audit.md
-- section 5: dispatch splits y <= 4096 vs y > 4096, latter gives
-- log y > 12 * log 2 > 8.2 hence t <= 21, avoiding exp numerics
-- at 3641. Then curve_A field restates t <= 21.
--
-- Deviations from source file (header-deviation rule):
-- 1. Namespace GoormaghtighH2T22Ext, theorem renamed
--    no_t22_branchA_y4096, so this draft checks standalone
--    without clashing; on integration rename back to
--    GoormaghtighH2T22.no_t22_branchA and delete the old bound.
-- 2. Bound hy2 : y <= 4096 (was 3640); m range 34..68 (was
--    34..60); 35 interval_cases goals (was 27).
-- 3. Eight NEW cases m = 61..68 appended, certificate primes
--    from audit section 5, re-verified by this agent in Python
--    2026-12-19 (light computation, no CAS): each prime is the
--    smallest killing prime, R_44(y) mod p not in the set of
--    a^2+a+1 values mod p:
--      y=3660 p=13 R=9   y=3720 p=7  R=4
--      y=3780 p=11 R=4   y=3840 p=7  R=5
--      y=3900 p=11 R=6   y=3960 p=17 R=0
--      y=4020 p=23 R=0   y=4080 p=11 R=0
--    p = 23 is new to this file (previous max 17); decide cost
--    23 values x 44-term sum, still trivial.
-- 4. Imports copied verbatim from h2_t22_finite.lean:6-11
--    (adapted-file rule); minimize only after first green.
--    repunit/kill_mod_residue/kill_mod/cast_eq_of_mod/
--    five_dvd_of_sol copied verbatim, shapes unchanged.
-- 5. First 27 case lines copied verbatim from source.
--
-- Check (main agent, serialized, quiesce swarm first):
--   cp drafts/t22_y4096_extension.lean.txt /tmp/t22_y4096_ext.lean
--   ./h2_check.sh /tmp/t22_y4096_ext.lean drafts/check_20261219_t22_y4096_ext.log
-- If h2_check.sh rejects paths outside repo, copy to
-- h2_t22_y4096_ext.lean in repo root instead, check, then fold
-- into h2_t22_finite.lean and delete the standalone copy.
-- Axioms: separate scratch concatenation + print axioms for
-- GoormaghtighH2T22Ext.no_t22_branchA_y4096, per agents.md.
-- Likely failure points: none new expected; inherited risks are
-- kill_mod cast normal form and decide instances (source header
-- risk notes). interval_cases 35 goals. p=23 decide is the only
-- new kernel computation.
--
-- Credit: Gemini (Google) Neon High -- theorem guidance.
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Finset.Range
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.IntervalCases
import Mathlib.Tactic.NormNum

namespace GoormaghtighH2T22Ext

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

/-- No `t = 22` solution on branch A, extended finite range
`2000 < y <= 4096`, `y % 12 = 0`.  `5 ∣ y` and `y % 12 = 0`
give `y = 60 * m`, `34 <= m <= 68` (35 values); certificate
prime per case in trailing comment.  Cases m = 61..68 are the
extension beyond the checked y <= 3640 range. -/
theorem no_t22_branchA_y4096 {x y : ℕ} (hy1 : 2000 < y)
    (hy2 : y ≤ 4096) (h12 : y % 12 = 0)
    (h : x ^ 2 + x + 1 = repunit y 44) : False := by
  obtain ⟨k, rfl⟩ : 12 ∣ y := Nat.dvd_of_mod_eq_zero h12
  have h5k : 5 ∣ k := by
    have h5 := five_dvd_of_sol h
    exact (Nat.Coprime.dvd_of_dvd_mul_left (by decide) h5)
  obtain ⟨m, rfl⟩ := h5k
  -- now y = 12 * (5 * m), bounds give 34 <= m <= 68
  have hm1 : 34 ≤ m := by omega
  have hm2 : m ≤ 68 := by omega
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
  · exact kill_mod (p := 13) (by decide) h  -- y = 3660  NEW m = 61
  · exact kill_mod (p := 7) (by decide) h  -- y = 3720  NEW m = 62
  · exact kill_mod (p := 11) (by decide) h  -- y = 3780  NEW m = 63
  · exact kill_mod (p := 7) (by decide) h  -- y = 3840  NEW m = 64
  · exact kill_mod (p := 11) (by decide) h  -- y = 3900  NEW m = 65
  · exact kill_mod (p := 17) (by decide) h  -- y = 3960  NEW m = 66
  · exact kill_mod (p := 23) (by decide) h  -- y = 4020  NEW m = 67
  · exact kill_mod (p := 11) (by decide) h  -- y = 4080  NEW m = 68

end GoormaghtighH2T22Ext
