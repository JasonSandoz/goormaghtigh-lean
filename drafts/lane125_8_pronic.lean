import h2_pronic_universal
import h2_free_kills

/-!
# Lane125_8 — pronic / small-t wiring toward BridgeInputs (closes nothing)

Next wiring step after `drafts/lane124_pronic.md`. Fields = 6
(`hg, closed_small_assembly, pronic_large_t, closed_small_t,
curve_A, curve_B`); this shard supplies the exact shapes of
`pronic_large_t` and `closed_small_t` from strictly smaller
labelled inputs, and composes `closed_small_assembly` +
`pronic_large_t` to kill the small-y slice. It discharges NO
field: every remaining input is an explicit hypothesis below.

Pronic route = the bridge doc's preferred route
(`h2_spectral_bridge_full.lean:3116-3122`: "NOT BHV"):
checked unconditional non-Wieferich kill
`h2_pronic_universal_non_wieferich` + the still-owed m=1
orientation bridge `PronicSeqBridgeHyp`. Lane124's BHV and
Matveev labels are both eliminated from this route; the finite
non-Wieferich prime for each of the 19 bases is proved here by
explicit witness + `decide` (`pronic19_witness`), so the ONLY
remaining pronic label is the seq bridge. `PronicSeqBridgeHyp`
is quantified over the given `k` (deviation from lane124's
`∃ k` form): same mathematical content (`k` is determined by
`y`), avoids a pronic-root uniqueness lemma at the join.

Small-t route: `closed_small_t` shape from the Zone-3 labelled
hypotheses `h_zone3_t3/t4/t5` in their exact
`h2_zones1_to_4_master.lean:120-122` shapes, via the proved
conversion `rawsol_repunit` (RawSol equation ⇒
`x^2+x+1 = repunit y (2t)`). Ceiling: Zone-3 hyps are all-y and
OPEN (t3 open; t4/t5 finite layers discharged only on slices,
theory/Coleman wiring owed) — stronger than the
`2000 < y, 4 ∣ y` slice, so this wiring must not be quoted as
discharging `closed_small_t`.

`PronicRawSol`/`pronic19` are verbatim copies of bridge
`RawSol`/`pronic19` (gate-checked by
`drafts/lane125_8_pronic.py`) because importing the bridge
pulls the OAI closure; at integration delete the copies and
use the bridge's own names. No sorry, no native_decide.
-/

namespace Lane1258Pronic

open GoormaghtighH2PronicUniversal

/-- Verbatim copy of bridge `RawSol` (gate-checked). -/
structure PronicRawSol where
  x : ℕ
  y : ℕ
  t : ℕ
  hx : 2 ≤ x
  hy : 2 ≤ y
  ht : 3 ≤ t
  hy_even : Even y
  heq : (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1

/-- Verbatim copy of bridge `pronic19` (gate-checked). -/
def pronic19 : List ℕ :=
  [72, 132, 156, 240, 272, 380, 420, 552, 600, 756, 812, 992,
   1056, 1260, 1332, 1560, 1640, 1892, 1980]

/-- Finite check, proved here: every pronic19 base is `k(k+1)`,
`k ≥ 2`, with an explicit non-Wieferich prime `p ∣ 2k+1`
(witnesses k=8..44, p ∈ {3,5,7,17,23,31,41,47,71,73,79,89}). -/
theorem pronic19_witness {y : ℕ} (hy : y ∈ pronic19) :
    ∃ k p : ℕ, 2 ≤ k ∧ y = k * (k + 1) ∧ Nat.Prime p ∧
      p ∣ 2 * k + 1 ∧ ¬ p ^ 2 ∣ 2 ^ (p - 1) - 1 := by
  simp only [pronic19, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at hy
  rcases hy with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl |
    rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  · exact ⟨8, 17, by decide, by decide, by decide, by decide, by decide⟩
  · exact ⟨11, 23, by decide, by decide, by decide, by decide, by decide⟩
  · exact ⟨12, 5, by decide, by decide, by decide, by decide, by decide⟩
  · exact ⟨15, 31, by decide, by decide, by decide, by decide, by decide⟩
  · exact ⟨16, 3, by decide, by decide, by decide, by decide, by decide⟩
  · exact ⟨19, 3, by decide, by decide, by decide, by decide, by decide⟩
  · exact ⟨20, 41, by decide, by decide, by decide, by decide, by decide⟩
  · exact ⟨23, 47, by decide, by decide, by decide, by decide, by decide⟩
  · exact ⟨24, 7, by decide, by decide, by decide, by decide, by decide⟩
  · exact ⟨27, 5, by decide, by decide, by decide, by decide, by decide⟩
  · exact ⟨28, 3, by decide, by decide, by decide, by decide, by decide⟩
  · exact ⟨31, 3, by decide, by decide, by decide, by decide, by decide⟩
  · exact ⟨32, 5, by decide, by decide, by decide, by decide, by decide⟩
  · exact ⟨35, 71, by decide, by decide, by decide, by decide, by decide⟩
  · exact ⟨36, 73, by decide, by decide, by decide, by decide, by decide⟩
  · exact ⟨39, 79, by decide, by decide, by decide, by decide, by decide⟩
  · exact ⟨40, 3, by decide, by decide, by decide, by decide, by decide⟩
  · exact ⟨43, 3, by decide, by decide, by decide, by decide, by decide⟩
  · exact ⟨44, 89, by decide, by decide, by decide, by decide, by decide⟩

/-- LABELLED owed m=1 orientation bridge: H2 solution at
`y = k(k+1)`, `t ≥ 2521` ⇒ `pronicSeq = ±1` at some `ℓ ≥ 1`
(orientation dispatch + collapse survivors
(380,5),(552,8),(600,8),(1892,11) owed,
`drafts/pronic_bridge_design.md`). Sole remaining pronic label
on this route; NOT discharged here. -/
structure PronicSeqBridgeHyp : Prop where
  to_seq : ∀ (s : PronicRawSol) (k : ℕ), s.y = k * (k + 1) →
    s.y ∈ pronic19 → 2521 ≤ s.t →
    ∃ ℓ : ℕ, 1 ≤ ℓ ∧
      (pronicSeq ((k : ℤ) * ((k : ℤ) + 1))
          ((4 * ((k : ℤ) * ((k : ℤ) + 1)) + 1) *
            (((k : ℤ) * ((k : ℤ) + 1)) - 1)) ℓ = 1 ∨
       pronicSeq ((k : ℤ) * ((k : ℤ) + 1))
          ((4 * ((k : ℤ) * ((k : ℤ) + 1)) + 1) *
            (((k : ℤ) * ((k : ℤ) + 1)) - 1)) ℓ = -1)

/-- `pronic_large_t` field shape from the seq-bridge label only,
via checked `h2_pronic_universal_non_wieferich` + proved
`pronic19_witness`. No BHV, no Matveev. -/
theorem pronic_large_t_of_seq_bridge (hB : PronicSeqBridgeHyp) :
    ∀ s : PronicRawSol, s.y ∈ pronic19 → 2521 ≤ s.t → False := by
  intro s hy ht
  obtain ⟨k, p, hk, hyk, hp, hpdvd, hnw⟩ := pronic19_witness hy
  obtain ⟨ℓ, hℓ, hpm⟩ := hB.to_seq s k hyk hy ht
  have hkill := h2_pronic_universal_non_wieferich hk hp hpdvd hnw hℓ
  dsimp only at hkill
  obtain ⟨hne1, hne2⟩ := hkill
  have hM : (4 * ((k : ℤ) * ((k : ℤ) + 1)) + 1) *
        (((k : ℤ) * ((k : ℤ) + 1)) - 1)
      = (2 * (k : ℤ) + 1) ^ 2 * (((k : ℤ) * ((k : ℤ) + 1)) - 1) := by
    ring
  rw [hM] at hpm
  rcases hpm with h | h
  · exact hne1 h
  · exact hne2 h

/-- Proved conversion: RawSol equation ⇒ repunit equation
(the shape Zone-3 / free-kills consumers take). -/
theorem rawsol_repunit (s : PronicRawSol) :
    s.x ^ 2 + s.x + 1 = GoormaghtighH2Free.repunit s.y (2 * s.t) := by
  have hy := s.hy
  apply Nat.eq_of_mul_eq_mul_left (show 0 < s.y - 1 by omega)
  have h1 := GoormaghtighH2Free.sub_one_mul_repunit_add_one
    (show 1 ≤ s.y by omega) (2 * s.t)
  have heq := s.heq
  have hpow : 1 ≤ s.y ^ (2 * s.t) :=
    Nat.one_le_pow (2 * s.t) s.y (by omega)
  omega

/-- LABELLED Zone-3 hypotheses, exact
`h2_zones1_to_4_master.lean:120-122` shapes. OPEN, all-y;
see header ceiling. -/
structure Zone3Hyp : Prop where
  t3 : ∀ x y : ℕ, 2 ≤ y →
    x ^ 2 + x + 1 = GoormaghtighH2Free.repunit y 6 → False
  t4 : ∀ x y : ℕ, 2 ≤ y →
    x ^ 2 + x + 1 = GoormaghtighH2Free.repunit y 8 → False
  t5 : ∀ x y : ℕ, 2 ≤ y →
    x ^ 2 + x + 1 = GoormaghtighH2Free.repunit y 10 → False

/-- `closed_small_t` field shape from Zone-3 labels
(`2000 < y`, `4 ∣ y` unused: labels are all-y, see ceiling). -/
theorem closed_small_t_of_zone3 (hZ : Zone3Hyp) :
    ∀ s : PronicRawSol, 2000 < s.y → 4 ∣ s.y → s.t ≤ 5 → False := by
  intro s _hy _h4 ht5
  have hrep := rawsol_repunit s
  have ht3 := s.ht
  have hcases : s.t = 3 ∨ s.t = 4 ∨ s.t = 5 := by omega
  rcases hcases with h | h | h
  · rw [h] at hrep
    exact hZ.t3 s.x s.y s.hy hrep
  · rw [h] at hrep
    exact hZ.t4 s.x s.y s.hy hrep
  · rw [h] at hrep
    exact hZ.t5 s.x s.y s.hy hrep

/-- Assembly composition: `closed_small_assembly` shape +
seq-bridge label ⇒ no solution with `y ≤ 2000`
(`t % 2520 = 1`, `t ≥ 3` ⇒ `t ≥ 2521`, then pronic kill). -/
theorem small_y_false_of_assembly
    (hA : ∀ s : PronicRawSol, s.y ≤ 2000 →
      s.t % 2520 = 1 ∧ s.y ∈ pronic19)
    (hB : PronicSeqBridgeHyp) :
    ∀ s : PronicRawSol, s.y ≤ 2000 → False := by
  intro s hy
  obtain ⟨hmod, hpr⟩ := hA s hy
  have ht3 := s.ht
  have ht : 2521 ≤ s.t := by omega
  exact pronic_large_t_of_seq_bridge hB s hpr ht

#print axioms pronic19_witness
#print axioms pronic_large_t_of_seq_bridge
#print axioms rawsol_repunit
#print axioms closed_small_t_of_zone3
#print axioms small_y_false_of_assembly

end Lane1258Pronic
