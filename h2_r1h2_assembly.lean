-- DRAFT assembly R1.H2.R1.H2 (branch B). NO Lean run for this file;
-- serialized check owed. Minimal imports only.
-- Checked pieces assembled (evidence in header of each input below):
--  * hg tail unconditional: drafts/h2_spectral_hg_full.lean,
--    hg_proved / t_le_21_unconditional, check log
--    drafts/h2_spectral_hg_full_check.log, axioms standard-3.
--  * branchB finite: drafts/h2_branchB_finite.lean.txt,
--    no_branchB_finite, check log drafts/h2_branchB_finite_check.log
--    (empty = clean), in branch worktree h2_branchB_finite.lean.
--  * C7/C13/C19 exact3 conditional: h2_c7_exact3.lean.txt (check3),
--    h2_c13_exact3.lean.txt (check2), h2_c19_exact3.lean.txt
--    (check2), all standard-3 axioms, conditional on their
--    labelled C{7,13,19}Exact3Hypotheses structures.
-- Integration model: concatenation / module import of those files;
-- here their theorem shapes are fields of AssemblyInputs so the
-- dispatch proof is checkable standalone once names are aligned
-- (repunit alignment Goormaghtigh.repunit = local repunit owed).
-- Credit: Gemini (Google) Neon High -- theorem guidance;
-- reduction @rickmanelius; spectral OpenAI/Tariolle.
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Data.Finset.Range
import Mathlib.NumberTheory.LegendreSymbol.JacobiSymbol
import Mathlib.Tactic.NormNum

namespace GoormaghtighH2R1H2Assembly

/-- Local repunit; align with `Goormaghtigh.repunit` (∑-form) and
with the exact3/finite files' identical local definitions. -/
def repunit (y n : ℕ) : ℕ := ∑ i ∈ Finset.range n, y ^ i

/-- Exact leaf statement, verbatim from branch README /
`lab/tree/R1.H2.R1.lean` (namespace
`OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H2_R1`), with
`Goormaghtigh.repunit` replaced by local `repunit`. -/
def H2 : Prop := ∀ x y t : ℕ, 2 ≤ x → 7 ≤ t → 20 ≤ y → y % 18 = 2 → t % 6 = 1 →
  (∀ d : ℕ, d ∣ t → d % 6 = 1) → y < x →
  x % 3 = 1 → ¬ IsSquare (y - 1) →
  (∀ p : ℕ, p.Prime → p ∣ x ^ 2 + x + 1 → p = 3 ∨ p % 3 = 1) → ¬ 9 ∣ x ^ 2 + x + 1 →
  x * (x + 1) % y ^ 3 = y + y ^ 2 →
  (∃ a b : ℕ, a * b = y ∧ Nat.Coprime a b ∧ a ^ 3 ∣ x - y ∧ b ^ 3 ∣ x + y + 1) →
  (x ^ 2 + x + 1) % (y - 1) = 2 * t % (y - 1) →
  y % 17 ∈ ({0, 2, 3, 4, 5, 6, 8, 12, 13} : Finset ℕ) →
  y % 13 ∈ ({0, 2, 3, 4, 6, 7, 12} : Finset ℕ) →
  y % 7 ∈ ({0, 2, 5, 6} : Finset ℕ) →
  jacobiSym (4 * y + 1) 241 ≠ -1 →
  repunit x 3 ≠ repunit y (2 * t)

/-- Minimal labelled inputs. Status per field; NOTHING here is an
axiom, and fields marked DISCHARGED must be replaced by the named
theorem at integration, deleting the field. -/
structure AssemblyInputs where
  /-- DISCHARGED (hg): `t_le_21_unconditional` in
  `h2_spectral_hg_full.lean` applied to
  `Sol.mk x y t hy h4 (Or.inr h8) ht heq`; hg_proved from
  798-module closure, standard-3 axioms. Field kept only until
  module/concatenation alignment. -/
  tail21 : ∀ x y t : ℕ, 2000 < y → 4 ∣ y → y % 12 = 8 → 6 ≤ t →
    (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1 →
    82 / 10 ≤ Real.log y → t ≤ 21
  /-- DISCHARGED (hg): `t_le_22_unconditional`, no log hyp. -/
  tail22 : ∀ x y t : ℕ, 2000 < y → 4 ∣ y → y % 12 = 8 → 6 ≤ t →
    (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1 → t ≤ 22
  /-- DISCHARGED (finite sieve): `no_branchB_finite`,
  `h2_branchB_finite.lean.txt`, 135 decide certificates p ≤ 29,
  check log empty/clean. -/
  finite : ∀ x y t : ℕ, 2000 < y → y ≤ 3640 → y % 36 = 20 →
    (t = 7 ∨ t = 13 ∨ t = 19) →
    x ^ 2 + x + 1 = repunit y (2 * t) → False
  /-- CONDITIONAL C7: `no_repunit_fourteen_solution` needs
  `C7Exact3Hypotheses` (O1 Selmer dim=1 unconditional computation,
  O2 Coleman valuations, O3 annihilator/saturation, O4 exact3
  disk expansions, O5 rational-point membership
  `((x:ℤ),(y:ℤ)) ∈ H.rational_points`). This field is that
  theorem pre-applied; discharge = construct the structure +
  membership glue. NOTE valuation-vector normalisation differs
  between h2_c7_coleman.py report (1,1,4,2,3,1) and exact3 file
  ![1,1,5,2,1,3] -- reconcile before constructing. -/
  curve7 : ∀ x y : ℕ, 2 ≤ y → x ^ 2 + x + 1 = repunit y 14 → False
  /-- CONDITIONAL C13, GRH-labelled: `C13Exact3Hypotheses` O1
  dim Sel=3 GRH-conditional (bnfcertify not returned), O2 Coleman
  vals, O3 full-annihilator pattern -- computationally supplied
  by h2_vann_mod2.md (c mod 2 = [1,0,…,0,1,1], GRH label
  inherited), O4 exact3, O5 membership. GRH-only closure does
  not count; label stands until bnfcertify=1. -/
  curve13 : ∀ x y : ℕ, 2 ≤ y → x ^ 2 + x + 1 = repunit y 26 → False
  /-- CONDITIONAL C19, GRH-labelled: `C19Exact3Hypotheses` O1
  dim Sel=6 GRH (bnfcertify not attempted, deg 37), O2 Coleman
  vals (L₁₁ only ≥3), O3 full annihilator -- h2_vann_mod2.md
  c mod 2 = [1,0,1,1,0,1,0,…,0,1] GRH-inherited, O4 exact3,
  O5 membership. -/
  curve19 : ∀ x y : ℕ, 2 ≤ y → x ^ 2 + x + 1 = repunit y 38 → False
  /-- OPEN closed region, branch-B slice only: y ≤ 2000.
  Repo piecewise (trackB y≤60, mod-3, frontier, mod-4) leaves
  52 bases; 33 QR-killed, 19 pronic t≥2521 (BHV-conditional,
  Q≠0 repair drafted) -- but leaf preloads t≥7, y%18=2 narrow
  this; no single assembled theorem yet. Keep labelled. -/
  closed_small_B : ∀ x y t : ℕ, y ≤ 2000 → y % 18 = 2 → 7 ≤ t →
    x ^ 2 + x + 1 = repunit y (2 * t) → False
  /-- DISCHARGED modulo glue: `h2_y_mod4_eq2_impossible`
  (h2_y_mod4_eq2_kill.lean:1938, axiom-clean) + repunit/heq
  conversion. -/
  closed_mod4 : ∀ x y t : ℕ, 2 ≤ y → y % 4 = 2 → 2 ≤ t →
    x ^ 2 + x + 1 = repunit y (2 * t) → False
  /-- OPEN numeric: e^8.2 = 3640.95…, so log 3641 ≥ 8.2.
  Discharge: Real.log bounds / exp numeric in Lean. -/
  log3641 : 82 / 10 ≤ Real.log 3641
  /-- Glue, elementary: repunit equation → Sol.heq form.
  Discharge: geom-sum identity (bridge v2/full draft). -/
  heq_of_repunit : ∀ x y t : ℕ, 2 ≤ y →
    x ^ 2 + x + 1 = repunit y (2 * t) →
    (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1

theorem repunit_three (x : ℕ) : repunit x 3 = x ^ 2 + x + 1 := by
  simp [repunit, Finset.sum_range_succ]
  ring

/-- Conditional assembly: H2 from AssemblyInputs. Preloads beyond
y%18=2, t%6=1, t≥7, y≥20 are unused (dispatch needs no more);
they remain in the statement for exactness. -/
theorem h2_of_inputs (H : AssemblyInputs) : H2 := by
  intro x y t _hx ht hy hy18 ht6 _hdiv _hyx _hx3 _hnsq _hprime _h9
    _hcube _hsplit _hmod _h17 _h13 _h7 _hjac heq
  rw [repunit_three] at heq
  -- y even, so y % 4 ∈ {0, 2}
  by_cases h4 : y % 4 = 2
  · exact H.closed_mod4 x y t (by omega) h4 (by omega) heq
  have h4dvd : 4 ∣ y := by omega
  have h36 : y % 36 = 20 := by
    obtain ⟨k, hk⟩ : ∃ k, y = 4 * k := ⟨y / 4, by omega⟩
    omega
  have h8 : y % 12 = 8 := by omega
  by_cases hsmall : y ≤ 2000
  · exact H.closed_small_B x y t hsmall hy18 ht heq
  push_neg at hsmall
  by_cases hfin : y ≤ 3640
  · have ht22 := H.tail22 x y t hsmall h4dvd h8 (by omega)
      (H.heq_of_repunit x y t (by omega) heq)
    have htlist : t = 7 ∨ t = 13 ∨ t = 19 := by omega
    exact H.finite x y t hsmall hfin h36 htlist heq
  · push_neg at hfin
    have hlog : 82 / 10 ≤ Real.log y := by
      refine le_trans H.log3641 ?_
      rw [Real.log_le_log_iff (by norm_num) (by positivity : (0:ℝ) < y)]
      exact_mod_cast (by omega : 3641 ≤ y)
    have ht21 := H.tail21 x y t hsmall h4dvd h8 (by omega)
      (H.heq_of_repunit x y t (by omega) heq) hlog
    have htlist : t = 7 ∨ t = 13 ∨ t = 19 := by omega
    rcases htlist with rfl | rfl | rfl
    · exact H.curve7 x y (by omega) heq
    · exact H.curve13 x y (by omega) heq
    · exact H.curve19 x y (by omega) heq

-- No sorry in dispatch; file unchecked, NOT green until
-- serialized check + field replacement by discharged theorems.

end GoormaghtighH2R1H2Assembly

/-! ## Obligations update list (for branch OBLIGATIONS.md)
1 hg: DONE -- hg_proved, 798/798 BUILD_EXIT:0, standard-3.
   Delete tail21/tail22 fields at integration.
2 closed_mod4: theorem exists; glue only.
3 closed_small_B: OPEN, narrowed to branch-B y≤2000 slice;
   52-base/pronic/BHV-repair status unchanged.
4 C7: exact3 checked conditional; remaining O3 saturation,
   O4 Coleman formalisation, O5 membership, val-vector reconcile.
   Computational inputs unconditional (no GRH).
5 C13: exact3 checked conditional; O1 GRH (bnfcertify pending),
   O3 annihilator computationally supplied (vann_mod2, GRH-inh.),
   O4/O5 formalisation.
6 C19: exact3 checked conditional; O1 GRH (certify not attempted),
   O3 vann_mod2 GRH-inh., O4/O5 formalisation.
7 finite y≤3640: DONE as theorem (check log clean); needs
   tail22 for t-list in assembly.
8 glue/dispatch: this file; repunit alignment + heq_of_repunit.
9 log3641 numeric: OPEN elementary.
10 Eisenstein FactorNormInputs: not needed by this assembly
   (exact3 route bypasses); keep row, mark not-on-critical-path.
11 NEW: rational_points membership glue per curve (O5) --
   every solution point lies in supplied set; discharge is part
   of Coleman formalisation, currently hidden inside curve fields.
12 NEW: assembly serialized check. -/
