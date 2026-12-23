import h2_spectral_bridge_full

/-!
# lane131-7 closed_small shrink: partition-wiring audit only

Companion to `drafts/lane130_7_pronic_small.lean` (the actual
shrink shard, on ref at 58a1236, Lean-UNCHECKED; dispatch
blocked on bridge run 51204205704, in_progress at writing).
This file isolates the domain-partition wiring from the
`decide +kernel` finite kill: GIVEN the shrunk field and GIVEN
the `2000 < y ≤ 4096` slice as explicit hypotheses, the
canonical `closed_small_t` type follows, using only the
bridge's proved `not_mod12_four` for the `y % 12 = 4` residue.

It discharges nothing, proves no finite kill, and does NOT
reduce the field count: BridgeInputs stays 5 fields, and even
on a future PASS of the lane130-7 slot it stays 5 (domain
shrink, not discharge).  Do not dispatch this file instead of
the lane130-7 shard; its only use is bisection if that slot
fails (wiring vs `decide +kernel`).  Lean-UNCHECKED.
-/

open GoormaghtighH2Spectral OAI.NumberTheory.Beal
  OAI.NumberTheory.Beal.Cyclic

namespace Lane1317Shrink

/-- The shrunk `closed_small_t` domain: `4096 < y`, `4 ∣ y`,
`t ≤ 5`, `y % 12 ∈ {0, 8}` (verbatim from lane130-7 shard). -/
def ClosedSmallShrunk : Prop :=
  ∀ s : RawSol, 4096 < s.y → 4 ∣ s.y →
    s.t ≤ 5 → s.y % 12 = 0 ∨ s.y % 12 = 8 → False

/-- The finite slice the lane130-7 shard proves by
`decide +kernel`; here it is an explicit hypothesis. -/
def ClosedSmallSlice : Prop :=
  ∀ s : RawSol, 2000 < s.y → s.y ≤ 4096 → 4 ∣ s.y →
    s.t ≤ 5 → False

/-- Partition: canonical domain `2000 < y`, `4 ∣ y`, `t ≤ 5`
splits into the finite slice (`y ≤ 4096`) and the shrunk
domain (`y > 4096`, residue `0` or `8`; residue `4` is
excluded by `not_mod12_four`, and `4 ∣ y` forces
`y % 12 ∈ {0, 4, 8}`). -/
theorem closed_small_of_shrunk_and_slice
    (hshrunk : ClosedSmallShrunk) (hslice : ClosedSmallSlice) :
    ∀ s : RawSol, 2000 < s.y → 4 ∣ s.y → s.t ≤ 5 → False := by
  intro s hy h4 ht
  by_cases hy4096 : s.y ≤ 4096
  · exact hslice s hy hy4096 h4 ht
  · push Not at hy4096
    have hne4 : s.y % 12 ≠ 4 := not_mod12_four s
    have hmod : s.y % 12 = 0 ∨ s.y % 12 = 8 := by
      obtain ⟨m, hm⟩ := h4
      omega
    exact hshrunk s hy4096 h4 ht hmod

#print axioms closed_small_of_shrunk_and_slice

end Lane1317Shrink
