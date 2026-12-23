import h2_spectral_bridge_full

/-!
# lane130-7 pronic/small: shrink `BridgeInputs.closed_small_t` (5-field)

Supersedes stale `drafts/lane129_9_assembly.lean` (6-field
`BridgeInputsShrunk` incl. now-discharged `closed_small_assembly`,
which no longer typechecks against ba7e9c1 BridgeInputs).
Audit (detail `drafts/lane129_9_assembly.md`): of the three
finite-curve fields, `closed_small_t` has the cheapest genuine
supplier piece next.  Two sub-slices of its domain
(`2000 < y`, `4 ∣ y`, `t ≤ 5`, i.e. `t ∈ {3, 4, 5}`) are already
provable elementarily, with no Selmer/Coleman/delta input:

1. `y % 12 = 4` is excluded for every `RawSol` by the bridge's
   `not_mod12_four`; with `4 ∣ y` the remaining residues are
   `y % 12 ∈ {0, 8}`.
2. `2000 < y ≤ 4096` is killed modulo a prime
   `p ∈ {11, 17, 23, 53, 67, 79, 83}`: `4 * R_{2t}(y)` is never
   `r^2 + 3 (mod p)`, whereas the equation forces
   `4 * R_{2t}(y) = (2x+1)^2 + 3`.  Same pattern as the bridge's
   `finite_kill_curve_B_small` / `curve_B_small_of_rawSol`
   (discharged, slot 51168232789 EXIT:0).  524 bases × 3 values
   of `t` = 1572 cases; mirror + mutations in
   `drafts/lane130_7_pronic_small.py`.

This file does NOT discharge `closed_small_t` and does NOT reduce
the field count: `BridgeInputsShrunk` still has 5 fields, four
verbatim and `closed_small_t_shrunk` on the strictly smaller
domain `4096 < y`, `y % 12 = 0 ∨ y % 12 = 8`.  The supplier
(Chabauty/Coleman at `t ∈ {3, 4, 5}`) still owes every
`y > 4096` case in both residues; no `t` slice is closed.
Lean-UNCHECKED until the dispatch slot in the .md returns
RESULT+EXIT:0 with standard axioms; do not quote as discharged.
-/

open GoormaghtighH2Spectral OAI.NumberTheory.Beal
  OAI.NumberTheory.Beal.Cyclic

namespace Lane1307PronicSmall

set_option maxRecDepth 100000 in
/-- Finite kill: every `y = 2004 + 4k ≤ 4096` (`k < 524`, i.e.
`2000 < y ≤ 4096`, `4 ∣ y`), `t ∈ {3, 4, 5}` is killed modulo
some prime `p ∈ {11, 17, 23, 53, 67, 79, 83}`: `4 * R_{2t}(y)`
is never `r^2 + 3` mod `p`. -/
theorem finite_kill_small_t :
    ∀ k < 524, ∀ t ∈ [3, 4, 5],
      ∃ p ∈ [11, 17, 23, 53, 67, 79, 83],
        ∀ r < p,
          (r * r + 3) % p ≠ (4 * geomMod (2004 + 4 * k) p (2 * t)) % p := by
  decide +kernel

/-- The `2000 < y ≤ 4096` slice of `BridgeInputs.closed_small_t`,
proved unconditionally by `finite_kill_small_t`. -/
theorem closed_small_t_le4096_of_rawSol (s : RawSol)
    (hy : 2000 < s.y) (hy4096 : s.y ≤ 4096) (h4 : 4 ∣ s.y)
    (ht : s.t ≤ 5) : False := by
  have htmem : s.t ∈ [3, 4, 5] := by
    simp only [List.mem_cons, List.not_mem_nil, or_false]
    have ht3 := s.ht
    omega
  have hy_eq : s.y = 2004 + 4 * ((s.y - 2004) / 4) := by
    obtain ⟨m, hm⟩ := h4
    omega
  obtain ⟨p, hp, hkill⟩ :=
    finite_kill_small_t ((s.y - 2004) / 4) (by omega) s.t htmem
  rw [← hy_eq] at hkill
  have hp11 : 11 ≤ p := by
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hp
    omega
  have hsum := repunit_sum_eq_of_rawSol s (2 * s.t) rfl
  have hmod : 4 * geomMod s.y p (2 * s.t)
      ≡ (2 * s.x + 1) ^ 2 + 3 [MOD p] := by
    have h1 := (geomMod_modEq s.y p (2 * s.t)).mul_left 4
    rw [← hsum] at h1
    have heq4 : 4 * (s.x ^ 2 + s.x + 1) = (2 * s.x + 1) ^ 2 + 3 := by
      ring
    rw [heq4] at h1
    exact h1
  refine hkill ((2 * s.x + 1) % p)
    (Nat.mod_lt _ (by omega)) ?_
  have h2 : ((2 * s.x + 1) % p) * ((2 * s.x + 1) % p) + 3
      ≡ (2 * s.x + 1) ^ 2 + 3 [MOD p] := by
    have hpow := (Nat.mod_modEq (2 * s.x + 1) p).pow 2
    rw [pow_two] at hpow
    exact hpow.add_right 3
  exact h2.trans hmod.symm

/-- The five `BridgeInputs` fields (ba7e9c1) with
`closed_small_t` shrunk to `4096 < y` and `y % 12 ∈ {0, 8}`;
the other four types are verbatim from the canonical bridge.
Field count is still 5: domain shrink, not a discharge. -/
structure BridgeInputsShrunk where
  hg : Global Shape.Local
  pronic_large_t : ∀ s : RawSol, s.y ∈ pronic19 →
    2521 ≤ s.t → False
  closed_small_t_shrunk : ∀ s : RawSol, 4096 < s.y → 4 ∣ s.y →
    s.t ≤ 5 → s.y % 12 = 0 ∨ s.y % 12 = 8 → False
  curve_A : ∀ s : RawSol, s.y % 12 = 0 → 6 ≤ s.t → s.t ≤ 19 →
    False
  curve_B : ∀ s : RawSol, s.y % 12 = 8 →
    82 / 10 ≤ Real.log s.y →
    (s.t = 7 ∨ s.t = 13 ∨ s.t = 19) → False

/-- Wiring: shrunk fields + proved finite slice + proved
`y % 12 ≠ 4` exclusion = `BridgeInputs`. -/
def BridgeInputsShrunk.toBridgeInputs (H : BridgeInputsShrunk) :
    BridgeInputs where
  hg := H.hg
  pronic_large_t := H.pronic_large_t
  closed_small_t := fun s hy h4 ht => by
    by_cases hy4096 : s.y ≤ 4096
    · exact closed_small_t_le4096_of_rawSol s hy hy4096 h4 ht
    · push Not at hy4096
      have hne4 : s.y % 12 ≠ 4 := not_mod12_four s
      have hmod : s.y % 12 = 0 ∨ s.y % 12 = 8 := by
        obtain ⟨m, hm⟩ := h4
        omega
      exact H.closed_small_t_shrunk s hy4096 h4 ht hmod
  curve_A := H.curve_A
  curve_B := H.curve_B

/-- Full dispatch from the shrunk fields.  Still conditional on
all five fields (one shrunk); closes nothing by itself. -/
theorem no_rawSol_shrunk (H : BridgeInputsShrunk) (s : RawSol)
    (ht6 : s.y % 12 = 8 → s.t % 6 = 1) : False :=
  no_rawSol H.toBridgeInputs s ht6

#print axioms finite_kill_small_t
#print axioms closed_small_t_le4096_of_rawSol
#print axioms no_rawSol_shrunk

end Lane1307PronicSmall
