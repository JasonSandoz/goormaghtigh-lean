/-
  lane131_4 Coleman exact-lift (C13 Route B, p = 3), from lane130_5.

  UNCHECKED in this lane: no local Lean run, target not yet on the
  ref; coordinator commits first, then dispatches the heavy slot
  (command in drafts/lane131_4_coleman.md). Promotions = 0 even on
  a green slot: the labels below stay hypotheses.

  Labels (lane130_5, all undischarged, carried as opaque Props):
  - L1: s0 = 9 * logD0 and s5 = 27 * logD5 identifications mod 3^9
    (corroborated ceiling only; reps vs pin disagree mod 3^10 at
    cols 17, 18, 20 -- never quote the identification mod 3^10).
  - L2: basis-factor / Sage-basis pin for the logD5 row (factor
    folded exactly once, plain-dot pairing convention).
  - F: Frobenius F / DeltaH / series-tail correctness of the disc
    computation producing the logD5 row.

  What is proved here (finite algebra over ℚ, no labels needed):
  a v3(det) = 1 pivot minor at non-holomorphic cols 16, 22 suffices
  for an exact correction: for any alpha and rows s0, s5 with
  det(16, 22) ≠ 0 there are delta16, delta22 (explicit adjugate
  formulas) making the corrected vector exactly orthogonal to both
  rows, with the holomorphic gate Ahol preserved exactly because
  Ahol reads cols < 12 only. No unit minor is needed (finite row:
  all 276 minors of the reps are 0 mod 3, det(16, 22) has v3 = 1).
  Integrality/valuation content (delta loses exactly one 3-adic
  digit: residuals divisible by 3, det = 3 * unit, so delta is the
  adjugate of the divided residuals over the unit) is the
  one_digit_loss theorem; the m ≥ 2 / m = 1 / m = 0 threshold
  behaviour is verified in exact rational arithmetic by
  drafts/lane131_4_coleman.py (see its log), not formalised here.
-/

import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

namespace Lane1314Coleman

/-- Holomorphic gate functional: reads cols 0..11 only,
    `Ahol a = ∑_{j<12} 2^j * a j`. -/
def Ahol (a : Nat → ℚ) : ℚ :=
  a 0 + 2 * a 1 + 4 * a 2 + 8 * a 3 + 16 * a 4 + 32 * a 5
    + 64 * a 6 + 128 * a 7 + 256 * a 8 + 512 * a 9 + 1024 * a 10
    + 2048 * a 11

/-- Plain dot product over the 24 coordinates (L2 convention). -/
def dot24 (a s : Nat → ℚ) : ℚ :=
  a 0 * s 0 + a 1 * s 1 + a 2 * s 2 + a 3 * s 3 + a 4 * s 4
    + a 5 * s 5 + a 6 * s 6 + a 7 * s 7 + a 8 * s 8 + a 9 * s 9
    + a 10 * s 10 + a 11 * s 11 + a 12 * s 12 + a 13 * s 13
    + a 14 * s 14 + a 15 * s 15 + a 16 * s 16 + a 17 * s 17
    + a 18 * s 18 + a 19 * s 19 + a 20 * s 20 + a 21 * s 21
    + a 22 * s 22 + a 23 * s 23

/-- Correction supported on the non-holomorphic pivots 16, 22. -/
def corr (a : Nat → ℚ) (d16 d22 : ℚ) : Nat → ℚ :=
  fun j => a j + (if j = 16 then d16 else 0)
    + (if j = 22 then d22 else 0)

/-- Gate preservation is exact: pivots 16, 22 are not read by Ahol. -/
theorem Ahol_corr (a : Nat → ℚ) (d16 d22 : ℚ) :
    Ahol (corr a d16 d22) = Ahol a := by
  simp [Ahol, corr]

/-- The corrected dot product differs from the original only by the
    two pivot terms. -/
theorem dot24_corr (a s : Nat → ℚ) (d16 d22 : ℚ) :
    dot24 (corr a d16 d22) s
      = dot24 a s + d16 * s 16 + d22 * s 22 := by
  simp [dot24, corr]
  ring

/-- Exact-lift correction (lane130_5 lemma, finite-algebra core):
    explicit adjugate deltas at pivots 16, 22 kill both residuals
    exactly over ℚ and preserve the gate exactly. Only `det ≠ 0`
    is needed here; `v3(det) = 1` (finite row below) is what makes
    the correction integral with one digit lost. -/
theorem exact_lift_correction (s0 s5 a : Nat → ℚ)
    (hdet : s0 16 * s5 22 - s0 22 * s5 16 ≠ 0) :
    ∃ d16 d22 : ℚ,
      dot24 (corr a d16 d22) s0 = 0
        ∧ dot24 (corr a d16 d22) s5 = 0
        ∧ Ahol (corr a d16 d22) = Ahol a := by
  refine ⟨(-(dot24 a s0) * s5 22 + dot24 a s5 * s0 22)
            / (s0 16 * s5 22 - s0 22 * s5 16),
          (-(s0 16) * dot24 a s5 + s5 16 * dot24 a s0)
            / (s0 16 * s5 22 - s0 22 * s5 16),
          ?_, ?_, Ahol_corr a _ _⟩
  · rw [dot24_corr]
    have hd : s5 22 * s0 16 - s0 22 * s5 16 ≠ 0 := by rwa [mul_comm]
    field_simp [hdet, hd]
    ring
  · rw [dot24_corr]
    have hd : s5 22 * s0 16 - s0 22 * s5 16 ≠ 0 := by rwa [mul_comm]
    field_simp [hdet, hd]
    ring

/-- One-digit-loss form: if `det(16, 22) = 3 * u` with `u ≠ 0` and
    both residuals are divisible by 3 (`dot = 3 * R`), the exact
    correction is the adjugate of the divided residuals over `u`
    alone -- exactly one factor of 3 is lost, no more. With
    `v3(u) = 0` and integral data this gives `v3(delta) ≥ m - 1`
    for residuals of valuation `≥ m` (python-verified threshold;
    valuation bookkeeping itself is not formalised here). -/
theorem exact_lift_one_digit_loss (s0 s5 a : Nat → ℚ)
    (R0 R5 u : ℚ) (hu : u ≠ 0)
    (hdet : s0 16 * s5 22 - s0 22 * s5 16 = 3 * u)
    (hr0 : dot24 a s0 = 3 * R0) (hr5 : dot24 a s5 = 3 * R5) :
    ∃ d16 d22 : ℚ,
      dot24 (corr a d16 d22) s0 = 0
        ∧ dot24 (corr a d16 d22) s5 = 0
        ∧ Ahol (corr a d16 d22) = Ahol a
        ∧ d16 = (-R0 * s5 22 + R5 * s0 22) / u
        ∧ d22 = (-(s0 16) * R5 + s5 16 * R0) / u := by
  have h0 : 3 * R0 + ((-R0 * s5 22 + R5 * s0 22) / u) * s0 16
        + ((-(s0 16) * R5 + s5 16 * R0) / u) * s0 22
      = (R0 * (3 * u - (s0 16 * s5 22 - s0 22 * s5 16))) / u := by
    field_simp [hu]
    ring
  have h5 : 3 * R5 + ((-R0 * s5 22 + R5 * s0 22) / u) * s5 16
        + ((-(s0 16) * R5 + s5 16 * R0) / u) * s5 22
      = (R5 * (3 * u - (s0 16 * s5 22 - s0 22 * s5 16))) / u := by
    field_simp [hu]
    ring
  refine ⟨(-R0 * s5 22 + R5 * s0 22) / u,
          (-(s0 16) * R5 + s5 16 * R0) / u,
          ?_, ?_, Ahol_corr a _ _, rfl, rfl⟩
  · rw [dot24_corr, hr0]
    simpa [hdet] using h0
  · rw [dot24_corr, hr5]
    simpa [hdet] using h5

/-- The three undischarged Coleman labels, travelling as hypotheses.
    No instance at discharged strength exists in-tree. -/
structure ExactLiftLabels (L1 L2 F : Prop) : Prop where
  l1 : L1
  l2 : L2
  f : F

/-- Labelled exact lift: IF L1/L2/F hold (identifying s0, s5 with
    the scaled Coleman log rows mod 3^9, basis factor pinned once,
    Frobenius/DeltaH/tail correct) and the gate is exactly 1, THEN
    an exactly-orthogonal corrected vector with gate exactly 1
    exists, with the labels carried through unconsumed. This is
    Route-B criteria (i) gate + Ann∩ and (ii) exact lift at
    finite-algebra strength modulo labels; it discharges nothing
    and promotes nothing. -/
theorem exact_lift_of_labels {L1 L2 F : Prop}
    (h : ExactLiftLabels L1 L2 F) (s0 s5 a : Nat → ℚ)
    (hdet : s0 16 * s5 22 - s0 22 * s5 16 ≠ 0)
    (hgate : Ahol a = 1) :
    ∃ d16 d22 : ℚ,
      dot24 (corr a d16 d22) s0 = 0
        ∧ dot24 (corr a d16 d22) s5 = 0
        ∧ Ahol (corr a d16 d22) = 1
        ∧ L1 ∧ L2 ∧ F := by
  obtain ⟨d16, d22, h0, h5, hA⟩ := exact_lift_correction s0 s5 a hdet
  exact ⟨d16, d22, h0, h5, by rw [hA]; exact hgate, h.l1, h.l2, h.f⟩

/- Finite rows: reps mod 3^12 from lane128_4 (s0 = 9 * logD0 rep,
   s5 = 27 * logD5 rep), bound to the recompute by the python
   verifier. Identification of reps with true rows is L1/L2/F. -/

def s0rep : List Int :=
  [299781, 83430, 312336, 84267, 112401, 123768, 18927, 155790,
   278478, 406863, 248670, 480789, 213183, 308760, 338703, 500073,
   18704, 286883, 23627, 67120, 52102, 301993, 481104, 2304]

def s5rep : List Int :=
  [184761, 9963, 158274, 434106, 497610, 80433, 178821, 216432,
   272241, 157059, 149364, 103896, 52128, 271923, 59514, 260448,
   260414, 17996, 272015, 48340, 1498, 44020, 426954, 474996]

def detRep : Int := s0rep[16]! * s5rep[22]! - s0rep[22]! * s5rep[16]!

theorem detRep_eq : detRep = -117300469440 := by decide

/-- Pivot minor has v3 exactly 1: det = 3 * unit. -/
theorem detRep_v1 :
    detRep % 3 = 0 ∧ detRep % 9 ≠ 0
      ∧ detRep = 3 * (-39100156480)
      ∧ ¬ (3 ∣ (-39100156480 : Int)) := by decide

set_option maxRecDepth 10000 in
/-- No unit minor anywhere among the reps (all 24 x 24 pairs):
    the pre-registered unit-minor criterion is unmet as stated,
    and the exact lift above is its proved replacement. -/
theorem no_unit_minor_rep :
    (List.range 24).all (fun i => (List.range 24).all
      (fun j => (s0rep[i]! * s5rep[j]!
        - s0rep[j]! * s5rep[i]!) % 3 == 0)) = true := by decide

/-- Saturated basis row 0 on the reps: e0 + x16 e16 + x22 e22 with
    exact rational pivot coordinates (v3(x16) = 4, v3(x22) = 3,
    python-verified), exactly orthogonal to both reps, gate 1. -/
def alpha0 : Nat → ℚ :=
  fun j => if j = 0 then 1
    else if j = 16 then 1303448031 / 3910015648
    else if j = 22 then -355292379 / 558573664
    else 0

theorem Ahol_alpha0 : Ahol alpha0 = 1 := by
  simp [Ahol, alpha0]

theorem alpha0_ortho_s0rep :
    (299781 : ℚ) + (1303448031 / 3910015648) * 18704
      + (-355292379 / 558573664) * 481104 = 0 := by norm_num

theorem alpha0_ortho_s5rep :
    (184761 : ℚ) + (1303448031 / 3910015648) * 260414
      + (-355292379 / 558573664) * 426954 = 0 := by norm_num

#print axioms Ahol_corr
#print axioms dot24_corr
#print axioms exact_lift_correction
#print axioms exact_lift_one_digit_loss
#print axioms exact_lift_of_labels
#print axioms detRep_v1
#print axioms no_unit_minor_rep
#print axioms Ahol_alpha0
#print axioms alpha0_ortho_s0rep
#print axioms alpha0_ortho_s5rep

end Lane1314Coleman
