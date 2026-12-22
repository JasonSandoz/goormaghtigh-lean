import h2_spectral_bridge_full
import Mathlib.Algebra.BigOperators.Group.Finset.Basic

/-!
# lane122-9 assembly: discharge `BridgeInputs.curve_B_small`

Field (h2_spectral_bridge_full.lean, 7 fields after lane121):
`curve_B_small : ∀ s : RawSol, s.y % 12 = 8 → Real.log s.y < 82/10 →
  7 ≤ s.t → s.t ≤ 21 → s.t % 6 = 1 → False`.

Route (unconditional, elementary): `log_ge_of_gt_4096` (already in
the bridge) bounds `y ≤ 4096`; `7 ≤ t ≤ 21 ∧ t % 6 = 1` gives
`t ∈ {7, 13, 19}`.  For every such `(y, t)` with `y ≡ 8 (mod 12)`
there is a prime `p ≤ 43` in the list below such that
`4 * (1 + y + … + y^(2t-1)) ≢ r^2 + 3 (mod p)` for every `r`,
whereas the equation `x^2 + x + 1 = 1 + y + … + y^(2t-1)`
(`repunit_sum_eq_of_rawSol`) forces `4 * (…) = (2x+1)^2 + 3`.
The finite check is `decide +kernel` over `y = 12k + 8`, `k < 341`.

This file does not edit the canonical bridge.  It proves the field
statement verbatim (`curve_B_small_of_rawSol`), restates the
remaining six fields as `BridgeInputs6`, and wires them into the
existing `no_rawSol` (`no_rawSol6`): field count 7 → 6 once the
coordinator applies `drafts/lane122_assembly.patch`.
-/

open GoormaghtighH2Spectral OAI.NumberTheory.Beal
  OAI.NumberTheory.Beal.Cyclic

namespace Lane122Assembly

/-- `geomMod y p n = (1 + y + … + y^(n-1)) % p`, computed by
append-recursion so the kernel `decide` below stays in `ℕ`. -/
def geomMod (y p : ℕ) : ℕ → ℕ
  | 0 => 0
  | n + 1 => (geomMod y p n + y ^ n) % p

theorem geomMod_modEq (y p n : ℕ) :
    geomMod y p n ≡ ∑ i ∈ Finset.range n, y ^ i [MOD p] := by
  induction n with
  | zero =>
    simp only [geomMod, Finset.range_zero, Finset.sum_empty]
    exact Nat.ModEq.refl 0
  | succ n ih =>
    have h : geomMod y p (n + 1) ≡ geomMod y p n + y ^ n [MOD p] :=
      Nat.mod_modEq _ _
    rw [Finset.sum_range_succ]
    exact h.trans (ih.add_right _)

set_option maxRecDepth 100000 in
/-- Finite kill: every `y = 12k + 8 ≤ 4088`, `t ∈ {7, 13, 19}` is
killed modulo some prime `p ∈ {5, 7, 11, 13, 17, 19, 23, 29, 31,
37, 43}`: `4 * R_{2t}(y)` is never `r^2 + 3` mod `p`. -/
theorem finite_kill :
    ∀ k < 341, ∀ t ∈ [7, 13, 19],
      ∃ p ∈ [5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 43],
        ∀ r < p,
          (r * r + 3) % p ≠ (4 * geomMod (12 * k + 8) p (2 * t)) % p := by
  decide +kernel

/-- `BridgeInputs.curve_B_small`, discharged unconditionally.
Statement is the field type verbatim. -/
theorem curve_B_small_of_rawSol (s : RawSol) (h8 : s.y % 12 = 8)
    (hlog : Real.log s.y < 82 / 10) (ht7 : 7 ≤ s.t)
    (ht21 : s.t ≤ 21) (ht6 : s.t % 6 = 1) : False := by
  have hy4096 : s.y ≤ 4096 := by
    by_contra h
    push Not at h
    have hlog' := log_ge_of_gt_4096 s h
    linarith
  have htmem : s.t ∈ [7, 13, 19] := by
    simp only [List.mem_cons, List.not_mem_nil, or_false]
    omega
  have hy_eq : s.y = 12 * (s.y / 12) + 8 := by omega
  obtain ⟨p, hp, hkill⟩ :=
    finite_kill (s.y / 12) (by omega) s.t htmem
  rw [← hy_eq] at hkill
  have hp5 : 5 ≤ p := by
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

/-- The six `BridgeInputs` fields remaining after discharging
`curve_B_small` (types verbatim from the canonical bridge). -/
structure BridgeInputs6 where
  hg : Global Shape.Local
  closed_small_assembly : ∀ s : RawSol, s.y ≤ 2000 →
    s.t % 2520 = 1 ∧ s.y ∈ pronic19
  pronic_large_t : ∀ s : RawSol, s.y ∈ pronic19 →
    2521 ≤ s.t → False
  closed_small_t : ∀ s : RawSol, 2000 < s.y → 4 ∣ s.y →
    s.t ≤ 5 → False
  curve_A : ∀ s : RawSol, s.y % 12 = 0 → 6 ≤ s.t → s.t ≤ 19 →
    False
  curve_B : ∀ s : RawSol, s.y % 12 = 8 →
    82 / 10 ≤ Real.log s.y →
    (s.t = 7 ∨ s.t = 13 ∨ s.t = 19) → False

/-- Wiring: six fields + proved `curve_B_small` = `BridgeInputs`. -/
def BridgeInputs6.toBridgeInputs (H : BridgeInputs6) :
    BridgeInputs where
  hg := H.hg
  closed_small_assembly := H.closed_small_assembly
  pronic_large_t := H.pronic_large_t
  closed_small_t := H.closed_small_t
  curve_A := H.curve_A
  curve_B := H.curve_B
  curve_B_small := fun s h8 hlog ht7 ht21 ht6 =>
    curve_B_small_of_rawSol s h8 hlog ht7 ht21 ht6

/-- Full dispatch from the six remaining fields. -/
theorem no_rawSol6 (H : BridgeInputs6) (s : RawSol)
    (ht6 : s.y % 12 = 8 → s.t % 6 = 1) : False :=
  no_rawSol H.toBridgeInputs s ht6

#print axioms finite_kill
#print axioms curve_B_small_of_rawSol
#print axioms no_rawSol6

end Lane122Assembly
