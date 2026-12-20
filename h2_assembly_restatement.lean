-- DRAFT, UNCHECKED, UNINSTANTIATED. Intended integration: patch
-- h2_spectral_bridge_full.lean BridgeInputs + no_rawSol dispatch
-- per drafts/closed_small_assembly_audit.md sections 3 and 5.
-- Nothing here closes H2: assembly, pronic_large_t (BHV-labelled),
-- curve_A t<=21, t22 extension, and log-split tail are labelled
-- fields below, not proved. This file proves only that the
-- restated shapes compose: closed_small False from assembly +
-- pronic_large_t, and curve_A dispatch from t<=21 + t22 pieces.
-- No imports: Nat/omega only (minimal imports rule).
-- Deviations from audit: none in shapes; log split abstracted as
-- tail21_of_large field so this draft needs no Real.log import;
-- at integration it is t_le_21 + Real.log_two_gt_d9 (audit sec 5).
-- Credit: Gemini (Google) Neon High, theorem guidance.

import Mathlib.Algebra.Ring.Parity

namespace GoormaghtighH2AssemblyRestatement

/-- Copy of bridge RawSol (h2_spectral_bridge_full.lean:2825).
Delete at integration, use existing. -/
structure RawSol where
  x : ℕ
  y : ℕ
  t : ℕ
  hx : 2 ≤ x
  hy : 2 ≤ y
  ht : 3 ≤ t
  hy_even : Even y
  heq : (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1

/-- The 19 pronic bases surviving closed_small_52
(h2_closed_small_52.lean:1674 conclusion list, verbatim). -/
def pronic19 : List ℕ :=
  [72, 132, 156, 240, 272, 380, 420, 552, 600, 756, 812, 992,
   1056, 1260, 1332, 1560, 1640, 1892, 1980]

/-- Restated labelled inputs replacing BridgeInputs.closed_small
(old shape y<=2000 -> False, undischargable: pronic t>=2521
survives, tail needs y>2000) and curve_A t<=22 (tightened). -/
structure RestatedInputs where
  /-- Assembly theorem to prove in h2_closed_small_assembly.lean:
  frontier + closed52 + mod4 + mod3 + prime-power dispatch.
  Conclusion is NOT False: pronic bases survive at t%2520=1. -/
  closed_small_assembly : ∀ s : RawSol, s.y ≤ 2000 →
    s.t % 2520 = 1 ∧ s.y ∈ pronic19
  /-- LABELLED, BHV-conditional (h2_pronic_complete_bhv.lean):
  pronic base at large t impossible. Never absorb silently;
  OBLIGATIONS row required. This is the only conditionality
  entering the small-base region. -/
  pronic_large_t : ∀ s : RawSol, s.y ∈ pronic19 →
    2521 ≤ s.t → False
  /-- Branch A finite curves tightened: t in {6,...,21}.
  t=22 discharged by t22_branchA + tail21_of_large below. -/
  curve_A : ∀ s : RawSol, s.y % 12 = 0 → 6 ≤ s.t → s.t ≤ 21 →
    False
  /-- t=22 finite range extended to y<=4096 (audit sec 5: 8 new
  cases 3660..4080, certificate primes listed there).
  Repo today: no_t22_branchA only to y<=3640. -/
  t22_branchA : ∀ s : RawSol, s.y % 12 = 0 → 2000 < s.y →
    s.y ≤ 4096 → s.t = 22 → False
  /-- Log split abstracted: y>4096, tail t<=22 gives t<=21.
  At integration: log y > 12 log 2 > 8.2, then t_le_21. -/
  tail21_of_large : ∀ s : RawSol, s.y % 12 = 0 → 4096 < s.y →
    s.t ≤ 22 → s.t ≤ 21

/-- Restated closed_small: same False conclusion as old field,
now honestly derived. Assembly gives t%2520=1, t>=3, hence
t>=2521, and pronic_large_t (labelled) finishes. -/
theorem closed_small_restated (H : RestatedInputs) (s : RawSol)
    (hsmall : s.y ≤ 2000) : False := by
  obtain ⟨hmod, hpronic⟩ := H.closed_small_assembly s hsmall
  have ht3 := s.ht
  exact H.pronic_large_t s hpronic (by omega)

/-- Bounded-t form needs no BHV: assembly alone kills t<=2520.
Useful if pronic_large_t is ever the last labelled field. -/
theorem closed_small_of_t_le (H : RestatedInputs) (s : RawSol)
    (hsmall : s.y ≤ 2000) (ht : s.t ≤ 2520) : False := by
  obtain ⟨hmod, -⟩ := H.closed_small_assembly s hsmall
  have ht3 := s.ht
  omega

/-- Branch A dispatch at tightened shape: tail gives t<=22,
curve_A covers t<=21, t=22 split on y<=4096. Replaces
no_rawSol branch `exact H.curve_A s h0 (by omega) ht22`. -/
theorem curve_A_dispatch (H : RestatedInputs) (s : RawSol)
    (h0 : s.y % 12 = 0) (hy : 2000 < s.y) (ht6 : 6 ≤ s.t)
    (ht22 : s.t ≤ 22) : False := by
  by_cases ht21 : s.t ≤ 21
  · exact H.curve_A s h0 ht6 ht21
  have ht_eq : s.t = 22 := by omega
  by_cases hy4096 : s.y ≤ 4096
  · exact H.t22_branchA s h0 hy hy4096 ht_eq
  have htail := H.tail21_of_large s h0 (Nat.lt_of_not_ge hy4096) ht22
  rw [ht_eq] at htail
  exact absurd htail (by decide)

/-- curve_B_small tightens t<=22 to t<=21 for free:
t%6=1 excludes 22. Shape note for BridgeInputs patch. -/
theorem curve_B_small_t_le_21 {t : ℕ} (ht22 : t ≤ 22)
    (ht6 : t % 6 = 1) : t ≤ 21 := by omega

end GoormaghtighH2AssemblyRestatement

-- BridgeInputs patch (exact field replacements at integration):
--   DELETE closed_small : ∀ s, s.y ≤ 2000 → False
--   ADD closed_small_assembly, pronic_large_t as above
--   curve_A bound 22 -> 21; ADD t22_branchA (tail21_of_large
--   proved inline from t_le_21, not a field, at integration)
--   curve_B_small bound 22 -> 21
-- no_rawSol: hsmall branch := closed_small_restated shape;
--   branch A := curve_A_dispatch shape.
-- OBLIGATIONS: new rows pronic_large_t (BHV), assembly,
--   t22 extension; curve_A row restated t<=21.
