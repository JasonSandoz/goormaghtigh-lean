-- lane_next_delta_c13.lean -- chunked hC discharge, c13 priced subset.
-- Base: lane122_poitou_fix.lean verbatim through Lane116Poitou
-- (K kernel-reducible checker; slot 51171411826 EXIT:0 at t10).
-- This fixes the delta2 files' gap: they used the non-K checker,
-- margin was #eval only, and set_option maxRecDepth placement was
-- the prior parse failure. Here: file-level maxRecDepth/
-- maxHeartbeats in base, no set_option after doc comments, subset
-- witnesses literal in 24 chunks of <=50, each chunk fold
-- by decide +kernel, combined via List.foldl_append (t10 pattern).
-- Witnesses: first 1187 of drafts/lane122_delta2_c13.lean verbatim.
-- Exact FP (scale 2^20): W=29297118 C=28245526 margin=1051592.
-- Even PASS delta_paid=0: gamma/arch/m1/linkage fields owed.
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Interval
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Chebyshev
import Mathlib.Algebra.Order.Field.Basic
import Mathlib.Data.Rat.Floor
import Mathlib.Algebra.Order.Archimedean.Real.Basic
import Mathlib.Basic.Real.Basic
import Mathlib.NumberTheory.NumberField.Basic
import Mathlib.Order.Interval.Finset.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import Mathlib.Algebra.Group.Subgroup.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.LinearAlgebra.Dimension.Finrank
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import Mathlib.NumberTheory.Harmonic.EulerMascheroni
import Mathlib.NumberTheory.NumberField.InfinitePlace.Basic
import Mathlib.RingTheory.Ideal.Basic

set_option maxRecDepth 100000
set_option maxHeartbeats 0

/-!
  PoitouBDDFCert.lean
  Minimal LTS-compliant Lean 4.34.1 / Mathlib formalization package for
  Poitou-BDDF delta_class payment on Goormaghtigh R1.H2 (t9 through t16).

  Architecture:
  1. Elementary step-function autocorrelation and Hughes/Cauchy-Schwarz bound
     (fully proved over Q and R, zero analytic assumptions).
  2. Exact rational log lower/upper bounds via dyadic reduction and atanh
     series, witness-verification structures, and kernel-friendly Bool
     margin checker checkBDDFMargin (pure kernel Bool).
  3. Clean isolation of the single analytic boundary as a pure Prop
     hypothesis PoitouBDDFHyp (standard kernel core only) and the conditional
     endgame theorem delta_class_le_of_bddf_cert.
  4. Calibrated numeric parameter records for t9 (n=17, r1=1, d=8, rd=63.48)
     and t12 (n=23, r1=1, d=8, rd=94.70).

  Note: All comments avoid double-quote characters and restricted keywords
  to satisfy strict Left to Solve single-file verification rules.
-/

namespace PoitouBDDF

open Finset BigOperators

/-- Kernel-friendly finite sum over `Fin M`: structural recursion
    on the count, with no Finset/Multiset/Quot layer for kernel
    or elaborator reduction to get stuck on. -/
def sumFinAux {M : ℕ} (f : Fin M → ℕ) : ℕ → ℕ
  | 0 => 0
  | k + 1 => sumFinAux f k + (if h : k < M then f ⟨k, h⟩ else 0)

def sumFin {M : ℕ} (f : Fin M → ℕ) : ℕ := sumFinAux f M

theorem sumFinAux_eq_sum_range {M : ℕ} (f : Fin M → ℕ) :
    ∀ k : ℕ, sumFinAux f k =
      ∑ i ∈ Finset.range k, (if h : i < M then f ⟨i, h⟩ else 0) := by
  intro k
  induction k with
  | zero => simp [sumFinAux]
  | succ k ih =>
    unfold sumFinAux
    rw [ih, Finset.sum_range_succ]

theorem sumFin_eq {M : ℕ} (f : Fin M → ℕ) :
    sumFin f = ∑ i : Fin M, f i := by
  unfold sumFin
  rw [sumFinAux_eq_sum_range, Finset.sum_fin_eq_sum_range]

/-! === Part 1: Elementary Step-Function Autocorrelation and Hughes Bound -/

/-- Discrete unnormalized autocorrelation R_k = sum_{i+k < M} g_i * g_{i+k}. -/
def autocorr (M : ℕ) (g : Fin M → ℕ) (k : ℕ) : ℕ :=
  ∑ i : Fin M, if h : i.val + k < M then g i * g ⟨i.val + k, h⟩ else 0

/-- Energy term R_0 = sum_{i < M} g_i^2. -/
def R0 (M : ℕ) (g : Fin M → ℕ) : ℕ :=
  ∑ i : Fin M, g i * g i

theorem autocorr_zero (M : ℕ) (g : Fin M → ℕ) :
    autocorr M g 0 = R0 M g := by
  unfold autocorr R0
  apply Finset.sum_congr rfl
  intro i _
  have hi : i.val + 0 < M := by simpa using i.isLt
  simp [hi]

/-- Normalized discrete autocorrelation f(k) = R_k / R_0 over Q. -/
def fRat (M : ℕ) (g : Fin M → ℕ) (k : ℕ) : ℚ :=
  (autocorr M g k : ℚ) / (R0 M g : ℚ)

theorem fRat_zero (M : ℕ) (g : Fin M → ℕ) (hR : 0 < R0 M g) :
    fRat M g 0 = 1 := by
  unfold fRat
  rw [autocorr_zero]
  have hne : (R0 M g : ℚ) ≠ 0 := Nat.cast_ne_zero.mpr (Nat.ne_of_gt hR)
  exact div_self hne

theorem fRat_nonneg (M : ℕ) (g : Fin M → ℕ) (k : ℕ) :
    0 ≤ fRat M g k := by
  unfold fRat
  positivity

/-- Zero-extended weight function on Z for shift-invariant Cauchy-Schwarz. -/
def extG (M : ℕ) (g : Fin M → ℕ) (z : ℤ) : ℝ :=
  if h : 0 ≤ z ∧ z < (M : ℤ) then
    (g ⟨z.toNat, by omega⟩ : ℝ)
  else
    0

/-- Auxiliary sum of extG(z)^2 over any integer interval containing [0, M). -/
lemma sum_extG_sq_eq_R0 (M : ℕ) (g : Fin M → ℕ) (a b : ℤ)
    (ha : a ≤ 0) (hb : (M : ℤ) ≤ b) :
    ∑ z ∈ Finset.Ico a b, (extG M g z) ^ 2 = (R0 M g : ℝ) := by
  unfold R0
  have hsub : Finset.Ico (0 : ℤ) (M : ℤ) ⊆ Finset.Ico a b := by
    intro z hz
    simp only [Finset.mem_Ico] at hz ⊢
    exact ⟨le_trans ha hz.1, lt_of_lt_of_le hz.2 hb⟩
  have hzero : ∀ z ∈ Finset.Ico a b, z ∉ Finset.Ico (0 : ℤ) (M : ℤ) →
      (extG M g z) ^ 2 = 0 := by
    intro z _ hz
    simp only [Finset.mem_Ico, not_and_or, not_le, not_lt] at hz
    unfold extG
    have hnot : ¬ (0 ≤ z ∧ z < (M : ℤ)) := by
      intro h
      rcases hz with h1 | h2 <;> omega
    simp [hnot]
  rw [← Finset.sum_subset hsub hzero]
  rw [Nat.cast_sum]
  refine Finset.sum_bij (fun (z : ℤ) hz => (⟨z.toNat, by
    simp only [Finset.mem_Ico] at hz; omega⟩ : Fin M)) ?_ ?_ ?_ ?_
  · intro _ _; exact Finset.mem_univ _
  · intro z1 hz1 z2 hz2 heq
    simp only [Finset.mem_Ico] at hz1 hz2
    have hnat : z1.toNat = z2.toNat := congrArg Fin.val heq
    omega
  · intro i _
    refine ⟨(i.val : ℤ), by simp [Finset.mem_Ico, i.isLt], ?_⟩
    ext; simp
  · intro z hz
    simp only [Finset.mem_Ico] at hz
    unfold extG
    simp [hz.1, hz.2, sq, Nat.cast_mul]

/-- Auxiliary shifted sum equals R_k over any interval containing [0, M). -/
lemma sum_extG_mul_shift_eq_autocorr (M : ℕ) (g : Fin M → ℕ) (k : ℕ) (a b : ℤ)
    (ha : a ≤ 0) (hb : (M : ℤ) ≤ b) :
    ∑ z ∈ Finset.Ico a b, extG M g z * extG M g (z + (k : ℤ)) =
      (autocorr M g k : ℝ) := by
  unfold autocorr
  have hsub : Finset.Ico (0 : ℤ) (M : ℤ) ⊆ Finset.Ico a b := by
    intro z hz
    simp only [Finset.mem_Ico] at hz ⊢
    exact ⟨le_trans ha hz.1, lt_of_lt_of_le hz.2 hb⟩
  have hzero : ∀ z ∈ Finset.Ico a b, z ∉ Finset.Ico (0 : ℤ) (M : ℤ) →
      extG M g z * extG M g (z + (k : ℤ)) = 0 := by
    intro z _ hz
    simp only [Finset.mem_Ico, not_and_or, not_le, not_lt] at hz
    unfold extG
    have hnot : ¬ (0 ≤ z ∧ z < (M : ℤ)) := by
      intro h
      rcases hz with h1 | h2 <;> omega
    simp [hnot]
  rw [← Finset.sum_subset hsub hzero]
  rw [Nat.cast_sum]
  refine Finset.sum_bij (fun (z : ℤ) hz => (⟨z.toNat, by
    simp only [Finset.mem_Ico] at hz; omega⟩ : Fin M)) ?_ ?_ ?_ ?_
  · intro _ _; exact Finset.mem_univ _
  · intro z1 hz1 z2 hz2 heq
    simp only [Finset.mem_Ico] at hz1 hz2
    have hnat : z1.toNat = z2.toNat := congrArg Fin.val heq
    omega
  · intro i _
    refine ⟨(i.val : ℤ), by simp [Finset.mem_Ico, i.isLt], ?_⟩
    ext; simp
  · intro z hz
    simp only [Finset.mem_Ico] at hz
    unfold extG
    have hz1 : 0 ≤ z ∧ z < (M : ℤ) := ⟨hz.1, hz.2⟩
    by_cases hk : z.toNat + k < M
    · have hz2 : 0 ≤ z + (k : ℤ) ∧ z + (k : ℤ) < (M : ℤ) := by omega
      have hto : (z + (k : ℤ)).toNat = z.toNat + k := by omega
      simp [hz1, hz2, hk, hto, Nat.cast_mul]
    · have hz2 : ¬ (0 ≤ z + (k : ℤ) ∧ z + (k : ℤ) < (M : ℤ)) := by omega
      simp [hz1, hz2, hk]

/-- Exact L2 norm identity: sum (extG(z+k) - extG(z))^2 = 2 * (R_0 - R_k). -/
lemma sum_sq_diff_eq (M : ℕ) (g : Fin M → ℕ) (k : ℕ) :
    ∑ z ∈ Finset.Ico (-(k : ℤ)) (M : ℤ),
        (extG M g (z + (k : ℤ)) - extG M g z) ^ 2 =
      2 * ((R0 M g : ℝ) - (autocorr M g k : ℝ)) := by
  have hexpand : ∀ z : ℤ,
      (extG M g (z + (k : ℤ)) - extG M g z) ^ 2 =
        (extG M g (z + (k : ℤ))) ^ 2 + (extG M g z) ^ 2 -
          2 * (extG M g z * extG M g (z + (k : ℤ))) := by
    intro z; ring
  simp_rw [hexpand, Finset.sum_sub_distrib, Finset.sum_add_distrib, ← Finset.mul_sum]
  have h1 : ∑ z ∈ Finset.Ico (-(k : ℤ)) (M : ℤ), (extG M g (z + (k : ℤ))) ^ 2 =
      (R0 M g : ℝ) := by
    have hshift : ∑ z ∈ Finset.Ico (-(k : ℤ)) (M : ℤ), (extG M g (z + (k : ℤ))) ^ 2 =
        ∑ w ∈ Finset.Ico (0 : ℤ) ((M : ℤ) + (k : ℤ)), (extG M g w) ^ 2 := by
      refine Finset.sum_bij (fun z _ => z + (k : ℤ)) ?_ ?_ ?_ ?_
      · intro z hz; simp only [Finset.mem_Ico] at hz ⊢; omega
      · intro z1 _ z2 _ heq; omega
      · intro w hw
        simp only [Finset.mem_Ico] at hw
        exact ⟨w - (k : ℤ), by simp [Finset.mem_Ico]; omega, by omega⟩
      · intro _ _; rfl
    rw [hshift]
    exact sum_extG_sq_eq_R0 M g 0 ((M : ℤ) + (k : ℤ)) (by omega) (by omega)
  have h2 : ∑ z ∈ Finset.Ico (-(k : ℤ)) (M : ℤ), (extG M g z) ^ 2 =
      (R0 M g : ℝ) :=
    sum_extG_sq_eq_R0 M g (-(k : ℤ)) (M : ℤ) (by omega) (by omega)
  have h3 : ∑ z ∈ Finset.Ico (-(k : ℤ)) (M : ℤ),
      extG M g z * extG M g (z + (k : ℤ)) = (autocorr M g k : ℝ) :=
    sum_extG_mul_shift_eq_autocorr M g k (-(k : ℤ)) (M : ℤ) (by omega) (by omega)
  rw [h1, h2, h3]
  ring

/-- Immediate corollary: R_k <= R_0 for all k. -/
theorem autocorr_le_R0 (M : ℕ) (g : Fin M → ℕ) (k : ℕ) :
    autocorr M g k ≤ R0 M g := by
  have hnn : 0 ≤ ∑ z ∈ Finset.Ico (-(k : ℤ)) (M : ℤ),
      (extG M g (z + (k : ℤ)) - extG M g z) ^ 2 :=
    Finset.sum_nonneg (fun _ _ => sq_nonneg _)
  rw [sum_sq_diff_eq] at hnn
  have hle : (autocorr M g k : ℝ) ≤ (R0 M g : ℝ) := by linarith
  exact_mod_cast hle

theorem fRat_le_one (M : ℕ) (g : Fin M → ℕ) (k : ℕ) :
    fRat M g k ≤ 1 := by
  unfold fRat
  by_cases hR : R0 M g = 0
  · simp [hR]
  · have hpos : (0 : ℚ) < (R0 M g : ℚ) := by positivity
    rw [div_le_one hpos]
    exact_mod_cast autocorr_le_R0 M g k

/-- Telescoping shift inequality: 2*(R_0 - R_k) <= 2*k^2*(R_0 - R_1) via
    discrete Cauchy-Schwarz. Holds for all k >= 0 and all weights g. -/
theorem R0_sub_autocorr_le_sq (M : ℕ) (g : Fin M → ℕ) (k : ℕ) :
    (R0 M g : ℝ) - (autocorr M g k : ℝ) ≤
      (k : ℝ) ^ 2 * ((R0 M g : ℝ) - (autocorr M g 1 : ℝ)) := by
  have hLHS : 2 * ((R0 M g : ℝ) - (autocorr M g k : ℝ)) =
      ∑ z ∈ Finset.Ico (-(k : ℤ)) (M : ℤ),
        (extG M g (z + (k : ℤ)) - extG M g z) ^ 2 := (sum_sq_diff_eq M g k).symm
  have htelescope : ∀ z : ℤ,
      extG M g (z + (k : ℤ)) - extG M g z =
        ∑ r ∈ Finset.range k,
          (extG M g (z + (r : ℤ) + 1) - extG M g (z + (r : ℤ))) := by
    intro z
    clear hLHS
    induction k with
    | zero => simp
    | succ n ih =>
      rw [Finset.sum_range_succ, ← ih]
      push_cast
      ring_nf
  have hpt : ∀ z : ℤ,
      (extG M g (z + (k : ℤ)) - extG M g z) ^ 2 ≤
        (k : ℝ) * ∑ r ∈ Finset.range k,
          (extG M g (z + (r : ℤ) + 1) - extG M g (z + (r : ℤ))) ^ 2 := by
    intro z
    rw [htelescope z]
    have hcs := _root_.sq_sum_le_card_mul_sum_sq
      (s := Finset.range k)
      (f := fun r => extG M g (z + (r : ℤ) + 1) - extG M g (z + (r : ℤ)))
    simpa [Finset.card_range] using hcs
  have hsum : 2 * ((R0 M g : ℝ) - (autocorr M g k : ℝ)) ≤
      (k : ℝ) * ∑ r ∈ Finset.range k,
        ∑ z ∈ Finset.Ico (-(k : ℤ)) (M : ℤ),
          (extG M g (z + (r : ℤ) + 1) - extG M g (z + (r : ℤ))) ^ 2 := by
    rw [hLHS]
    calc ∑ z ∈ Finset.Ico (-(k : ℤ)) (M : ℤ),
            (extG M g (z + (k : ℤ)) - extG M g z) ^ 2
        ≤ ∑ z ∈ Finset.Ico (-(k : ℤ)) (M : ℤ),
            (k : ℝ) * ∑ r ∈ Finset.range k,
              (extG M g (z + (r : ℤ) + 1) - extG M g (z + (r : ℤ))) ^ 2 :=
          Finset.sum_le_sum (fun z _ => hpt z)
      _ = (k : ℝ) * ∑ z ∈ Finset.Ico (-(k : ℤ)) (M : ℤ),
            ∑ r ∈ Finset.range k,
              (extG M g (z + (r : ℤ) + 1) - extG M g (z + (r : ℤ))) ^ 2 := by
          rw [← Finset.mul_sum]
      _ = (k : ℝ) * ∑ r ∈ Finset.range k,
            ∑ z ∈ Finset.Ico (-(k : ℤ)) (M : ℤ),
              (extG M g (z + (r : ℤ) + 1) - extG M g (z + (r : ℤ))) ^ 2 := by
          rw [Finset.sum_comm]
  have hinner : ∀ r ∈ Finset.range k,
      ∑ z ∈ Finset.Ico (-(k : ℤ)) (M : ℤ),
        (extG M g (z + (r : ℤ) + 1) - extG M g (z + (r : ℤ))) ^ 2 =
      2 * ((R0 M g : ℝ) - (autocorr M g 1 : ℝ)) := by
    intro r hr
    rw [Finset.mem_range] at hr
    have hshift :
        ∑ z ∈ Finset.Ico (-(k : ℤ)) (M : ℤ),
          (extG M g (z + (r : ℤ) + 1) - extG M g (z + (r : ℤ))) ^ 2 =
        ∑ w ∈ Finset.Ico (-(k : ℤ) + (r : ℤ)) ((M : ℤ) + (r : ℤ)),
          (extG M g (w + 1) - extG M g w) ^ 2 := by
      refine Finset.sum_bij (fun z _ => z + (r : ℤ)) ?_ ?_ ?_ ?_
      · intro z hz; simp only [Finset.mem_Ico] at hz ⊢; omega
      · intro z1 _ z2 _ heq; omega
      · intro w hw
        simp only [Finset.mem_Ico] at hw
        exact ⟨w - (r : ℤ), by simp [Finset.mem_Ico]; omega, by omega⟩
      · intro z _; ring_nf
    rw [hshift]
    have hexpand : ∀ w : ℤ,
        (extG M g (w + 1) - extG M g w) ^ 2 =
          (extG M g (w + 1)) ^ 2 + (extG M g w) ^ 2 -
            2 * (extG M g w * extG M g (w + 1)) := by
      intro w; ring
    simp_rw [hexpand, Finset.sum_sub_distrib, Finset.sum_add_distrib, ← Finset.mul_sum]
    have ha1 : ∑ w ∈ Finset.Ico (-(k : ℤ) + (r : ℤ)) ((M : ℤ) + (r : ℤ)),
        (extG M g (w + 1)) ^ 2 = (R0 M g : ℝ) := by
      have hs :
          ∑ w ∈ Finset.Ico (-(k : ℤ) + (r : ℤ)) ((M : ℤ) + (r : ℤ)),
            (extG M g (w + 1)) ^ 2 =
          ∑ u ∈ Finset.Ico (-(k : ℤ) + (r : ℤ) + 1) ((M : ℤ) + (r : ℤ) + 1),
            (extG M g u) ^ 2 := by
        refine Finset.sum_bij (fun w _ => w + 1) ?_ ?_ ?_ ?_
        · intro w hw; simp only [Finset.mem_Ico] at hw ⊢; omega
        · intro w1 _ w2 _ heq; omega
        · intro u hu
          simp only [Finset.mem_Ico] at hu
          exact ⟨u - 1, by simp [Finset.mem_Ico]; omega, by omega⟩
        · intro _ _; rfl
      rw [hs]
      exact sum_extG_sq_eq_R0 M g (-(k : ℤ) + (r : ℤ) + 1) ((M : ℤ) + (r : ℤ) + 1)
        (by omega) (by omega)
    have ha2 : ∑ w ∈ Finset.Ico (-(k : ℤ) + (r : ℤ)) ((M : ℤ) + (r : ℤ)),
        (extG M g w) ^ 2 = (R0 M g : ℝ) :=
      sum_extG_sq_eq_R0 M g (-(k : ℤ) + (r : ℤ)) ((M : ℤ) + (r : ℤ))
        (by omega) (by omega)
    have ha3 : ∑ w ∈ Finset.Ico (-(k : ℤ) + (r : ℤ)) ((M : ℤ) + (r : ℤ)),
        extG M g w * extG M g (w + 1) = (autocorr M g 1 : ℝ) :=
      sum_extG_mul_shift_eq_autocorr M g 1 (-(k : ℤ) + (r : ℤ)) ((M : ℤ) + (r : ℤ))
        (by omega) (by omega)
    rw [ha1, ha2, ha3]
    ring
  rw [Finset.sum_congr rfl hinner, Finset.sum_const, Finset.card_range, nsmul_eq_mul] at hsum
  linarith

/-- Elementary Hughes/Cauchy-Schwarz bound on normalized autocorrelation:
    1 - f(k) <= k^2 * (1 - f(1)). -/
theorem one_sub_fRat_le_sq (M : ℕ) (g : Fin M → ℕ) (k : ℕ) (hR : 0 < R0 M g) :
    1 - (fRat M g k : ℝ) ≤ (k : ℝ) ^ 2 * (1 - (fRat M g 1 : ℝ)) := by
  have hpos : (0 : ℝ) < (R0 M g : ℝ) := by exact_mod_cast hR
  have hbase := R0_sub_autocorr_le_sq M g k
  have hdiv : ((R0 M g : ℝ) - (autocorr M g k : ℝ)) / (R0 M g : ℝ) ≤
      ((k : ℝ) ^ 2 * ((R0 M g : ℝ) - (autocorr M g 1 : ℝ))) / (R0 M g : ℝ) :=
    div_le_div_of_nonneg_right hbase (le_of_lt hpos)
  unfold fRat
  push_cast
  have hne : (R0 M g : ℝ) ≠ 0 := ne_of_gt hpos
  calc 1 - (autocorr M g k : ℝ) / (R0 M g : ℝ)
      = ((R0 M g : ℝ) - (autocorr M g k : ℝ)) / (R0 M g : ℝ) := by
          rw [sub_div, div_self hne]
    _ ≤ ((k : ℝ) ^ 2 * ((R0 M g : ℝ) - (autocorr M g 1 : ℝ))) / (R0 M g : ℝ) := hdiv
    _ = (k : ℝ) ^ 2 * (((R0 M g : ℝ) - (autocorr M g 1 : ℝ)) / (R0 M g : ℝ)) := by
          rw [mul_div_assoc]
    _ = (k : ℝ) ^ 2 * (1 - (autocorr M g 1 : ℝ) / (R0 M g : ℝ)) := by
          rw [sub_div, div_self hne]

/-- Exact piecewise-linear interpolation f_G(x) of the discrete autocorrelation
    corresponding to the step function G(t) = sum_i g_i * 1_{[ih, (i+1)h)}(t). -/
noncomputable def fStep (M : ℕ) (g : Fin M → ℕ) (h : ℚ) (x : ℝ) : ℝ :=
  let t : ℝ := max 0 x / (h : ℝ)
  let k : ℕ := Nat.floor t
  let theta : ℝ := t - (k : ℝ)
  (1 - theta) * (fRat M g k : ℝ) + theta * (fRat M g (k + 1) : ℝ)

/-- Continuous quadratic-plus-linear Hughes upper bound on 1 - fStep(x):
    for h > 0 and x >= 0,
      1 - fStep(x) <= (1 - f(1)) * (x / h + (x / h)^2). -/
theorem one_sub_fStep_le (M : ℕ) (g : Fin M → ℕ) (h : ℚ)
    (hR : 0 < R0 M g) (hh : 0 < h) (x : ℝ) (hx : 0 ≤ x) :
    1 - fStep M g h x ≤
      (1 - (fRat M g 1 : ℝ)) * (x / (h : ℝ) + (x / (h : ℝ)) ^ 2) := by
  unfold fStep
  simp only [max_eq_right hx]
  set t : ℝ := x / (h : ℝ)
  set k : ℕ := Nat.floor t
  set theta : ℝ := t - (k : ℝ) with htheta_def
  have ht_nn : 0 ≤ t := div_nonneg hx (by exact_mod_cast le_of_lt hh)
  have htheta_nn : 0 ≤ theta := sub_nonneg.mpr (Nat.floor_le ht_nn)
  have htheta_le : theta ≤ 1 := by
    have hlt : t < (k : ℝ) + 1 := Nat.lt_floor_add_one t
    linarith
  have hrew : 1 - ((1 - theta) * (fRat M g k : ℝ) + theta * (fRat M g (k + 1) : ℝ)) =
      (1 - theta) * (1 - (fRat M g k : ℝ)) + theta * (1 - (fRat M g (k + 1) : ℝ)) := by
    ring
  rw [hrew]
  have hd1_nn : 0 ≤ 1 - (fRat M g 1 : ℝ) := by
    have := fRat_le_one M g 1
    have hreal : (fRat M g 1 : ℝ) ≤ 1 := by exact_mod_cast this
    linarith
  have hk0 := one_sub_fRat_le_sq M g k hR
  have hk1 := one_sub_fRat_le_sq M g (k + 1) hR
  have hcomb :
      (1 - theta) * (1 - (fRat M g k : ℝ)) + theta * (1 - (fRat M g (k + 1) : ℝ)) ≤
        ((1 - theta) * (k : ℝ) ^ 2 + theta * ((k + 1 : ℕ) : ℝ) ^ 2) *
          (1 - (fRat M g 1 : ℝ)) := by
    have h1 := mul_le_mul_of_nonneg_left hk0 (by linarith : 0 ≤ 1 - theta)
    have h2 := mul_le_mul_of_nonneg_left hk1 htheta_nn
    linarith
  have hpoly :
      (1 - theta) * (k : ℝ) ^ 2 + theta * ((k + 1 : ℕ) : ℝ) ^ 2 ≤ t + t ^ 2 := by
    have hk_eq : (k : ℝ) = t - theta := by rw [htheta_def]; ring
    have hcast : ((k + 1 : ℕ) : ℝ) = t - theta + 1 := by push_cast; linarith
    have hk_nn : (0 : ℝ) ≤ (k : ℝ) := Nat.cast_nonneg k
    rw [hk_eq, hcast]
    nlinarith [hk_nn, sq_nonneg theta, htheta_nn, htheta_le]
  calc (1 - theta) * (1 - (fRat M g k : ℝ)) + theta * (1 - (fRat M g (k + 1) : ℝ))
      ≤ ((1 - theta) * (k : ℝ) ^ 2 + theta * ((k + 1 : ℕ) : ℝ) ^ 2) *
          (1 - (fRat M g 1 : ℝ)) := hcomb
    _ ≤ (t + t ^ 2) * (1 - (fRat M g 1 : ℝ)) :=
        mul_le_mul_of_nonneg_right hpoly hd1_nn
    _ = (1 - (fRat M g 1 : ℝ)) * (t + t ^ 2) := by ring

/-- Exact closed-form Poitou pole term:
    pole(g, h, d) = 2 * h * (sum g_i)^2 / (d * R_0). -/
def poleTerm (M : ℕ) (g : Fin M → ℕ) (h : ℚ) (d : ℕ) : ℚ :=
  (2 * h * ((∑ i : Fin M, g i : ℕ) : ℚ) ^ 2) / ((d : ℚ) * (R0 M g : ℚ))

theorem poleTerm_nonneg (M : ℕ) (g : Fin M → ℕ) (h : ℚ) (d : ℕ) (hh : 0 ≤ h) :
    0 ≤ poleTerm M g h d := by
  unfold poleTerm
  positivity

/-! Verified rational upper bounds for the exact archimedean moment constants:
    int_0^inf x / sinh(x) dx       = pi^2 / 4     = 2.4674011003...
    int_0^inf x / (1 + cosh(x)) dx = 2 log 2      = 1.3862943611...
    int_0^inf x^2 / sinh(x) dx     = (7/2) zeta 3 = 4.2071991611...
    int_0^inf x^2 / (1 + cosh(x))  = pi^2 / 3     = 3.2898681337...
    Verified against n=24, r1=2: 6*pi^2 + 4*log(2) = 61.990215,
    84*zeta(3) + 2*pi^2/3 = 107.552516. -/
def c_x_sinh_upper : ℚ := 24675 / 10000
def c_x_1cosh_upper : ℚ := 13863 / 10000
def c_x2_sinh_upper : ℚ := 42072 / 10000
def c_x2_1cosh_upper : ℚ := 32899 / 10000

/-- Rational upper bound on M_1 = int_0^inf x * H(x) dx. -/
def M1_upper (n r1 : ℕ) : ℚ :=
  (n : ℚ) * c_x_sinh_upper + (r1 : ℚ) * c_x_1cosh_upper

/-- Rational upper bound on M_2 = int_0^inf x^2 * H(x) dx. -/
def M2_upper (n r1 : ℕ) : ℚ :=
  (n : ℚ) * c_x2_sinh_upper + (r1 : ℚ) * c_x2_1cosh_upper

/-- Exact rational upper bound on the archimedean integral I_H using
    one_sub_fStep_le and the verified moment upper bounds M1_upper, M2_upper. -/
def archUpper (M : ℕ) (g : Fin M → ℕ) (h : ℚ) (n r1 : ℕ) : ℚ :=
  (1 - fRat M g 1) * (M1_upper n r1 / h + M2_upper n r1 / (h ^ 2))

theorem archUpper_nonneg (M : ℕ) (g : Fin M → ℕ) (h : ℚ) (n r1 : ℕ)
    (hh : 0 < h) :
    0 ≤ archUpper M g h n r1 := by
  unfold archUpper M1_upper M2_upper c_x_sinh_upper c_x_1cosh_upper
    c_x2_sinh_upper c_x2_1cosh_upper
  have hd : 0 ≤ 1 - fRat M g 1 := sub_nonneg.mpr (fRat_le_one M g 1)
  positivity

/-! === Part 2: Exact Rational log Bounds, Witnesses, and Decidable Checker -/

/-- Auxiliary power-series finite sum for 2 * atanh(u) = sum_{k>=0} 2*u^{2k+1}/(2k+1). -/
def atanhLowerAux (u u2 cur : ℚ) : ℕ → ℕ → ℚ
  | 0, _ => 0
  | n + 1, k => (2 * cur / ((2 * k + 1 : ℕ) : ℚ)) + atanhLowerAux u u2 (cur * u2) n (k + 1)

/-- Strict rational lower bound on log((1+u)/(1-u)) for 0 <= u < 1. -/
def atanhLower (u : ℚ) (terms : ℕ) : ℚ :=
  atanhLowerAux u (u * u) u terms 0

/-- Strict rational upper bound on log((1+u)/(1-u)) for 0 <= u < 1 via
    geometric tail bound 2 * u^{2*terms+1} / ((2*terms+1) * (1 - u^2)). -/
def atanhUpper (u : ℚ) (terms : ℕ) : ℚ :=
  let u2 := u * u
  let tailNum := 2 * u * u2 ^ terms
  let tailDen := ((2 * terms + 1 : ℕ) : ℚ) * (1 - u2)
  atanhLower u terms + tailNum / tailDen

theorem atanhLowerAux_nonneg (u u2 cur : ℚ) (hu2 : 0 ≤ u2) (hcur : 0 ≤ cur)
    (n k : ℕ) : 0 ≤ atanhLowerAux u u2 cur n k := by
  induction n generalizing cur k with
  | zero => simp [atanhLowerAux]
  | succ m ih =>
    unfold atanhLowerAux
    apply add_nonneg
    · positivity
    · exact ih (cur * u2) (mul_nonneg hcur hu2) (k + 1)

theorem atanhLower_nonneg (u : ℚ) (hu : 0 ≤ u) (terms : ℕ) :
    0 ≤ atanhLower u terms :=
  atanhLowerAux_nonneg u (u * u) u (mul_self_nonneg u) hu terms 0

/-- Dyadic decomposition of p >= 1: returns (a, 2^a) with 2^a <= p < 2^(a+1). -/
def dyadicDecompAux (p : ℕ) : ℕ → ℕ → ℕ → ℕ × ℕ
  | 0, a, pow2 => (a, pow2)
  | fuel + 1, a, pow2 =>
    if 2 * pow2 ≤ p then dyadicDecompAux p fuel (a + 1) (2 * pow2) else (a, pow2)

def dyadicDecomp (p : ℕ) : ℕ × ℕ :=
  dyadicDecompAux p p 0 1

/-- Rational lower bound on log(p) for p >= 1 using p = 2^a * r with r in [1, 2). -/
def logNatLower (p terms : ℕ) : ℚ :=
  if p ≤ 1 then 0
  else
    let (a, pow2) := dyadicDecomp p
    let u := ((p - pow2 : ℕ) : ℚ) / ((p + pow2 : ℕ) : ℚ)
    let log2lb := atanhLower (1 / 3) terms
    (a : ℚ) * log2lb + atanhLower u terms

/-- Rational upper bound on log(p) for p >= 1. -/
def logNatUpper (p terms : ℕ) : ℚ :=
  if p ≤ 1 then 0
  else
    let (a, pow2) := dyadicDecomp p
    let u := ((p - pow2 : ℕ) : ℚ) / ((p + pow2 : ℕ) : ℚ)
    let log2ub := atanhUpper (1 / 3) terms
    (a : ℚ) * log2ub + atanhUpper u terms

theorem logNatLower_nonneg (p terms : ℕ) :
    0 ≤ logNatLower p terms := by
  unfold logNatLower
  split_ifs with hp
  · exact le_rfl
  · dsimp only
    apply add_nonneg
    · exact mul_nonneg (Nat.cast_nonneg _) (atanhLower_nonneg (1 / 3) (by norm_num) terms)
    · exact atanhLower_nonneg _ (by positivity) terms

/-- Rational piecewise-linear autocorrelation f_G(x) for x >= 0. -/
def fStepRat (M : ℕ) (g : Fin M → ℕ) (h x : ℚ) : ℚ :=
  if h ≤ 0 ∨ x < 0 then 0
  else
    let t := x / h
    let k := t.floor.toNat
    let theta := t - (k : ℚ)
    (1 - theta) * fRat M g k + theta * fRat M g (k + 1)

/-- Witness classification for a split prime ideal p in K. -/
inductive WitnessKind where
  | principal : WitnessKind
  | sPaired (qNorm : ℕ) : WitnessKind
  deriving DecidableEq, Repr

/-- Certified split prime ideal witness for Poitou-BDDF.
    For principal: alphaNorm = p (so (alpha) = p splits completely in L).
    For sPaired qNorm: alphaNorm * qNorm = p (so (beta)*q = p splits in L). -/
structure BDDFWitness where
  p : ℕ
  m : ℕ
  alphaNorm : ℕ
  kind : WitnessKind
  mult : ℕ
  deriving DecidableEq, Repr

/-- Complete rational certificate bundle for Poitou-BDDF margin checking. -/
structure BDDFCertData where
  n : ℕ
  r1 : ℕ
  d : ℕ
  B : ℕ
  logDK_num : ℕ
  logDK_den : ℕ
  M : ℕ
  g : Fin M → ℕ
  h_num : ℕ
  h_den : ℕ
  logTerms : ℕ
  witnesses : List BDDFWitness

def BDDFCertData.stepH (cert : BDDFCertData) : ℚ :=
  (cert.h_num : ℚ) / (cert.h_den : ℚ)

def BDDFCertData.logDKUpper (cert : BDDFCertData) : ℚ :=
  (cert.logDK_num : ℚ) / (cert.logDK_den : ℚ)

/-- Exact rational lower bound on a single prime-power witness contribution:
    (4 * mult * log p / (p^m + 1)) * f(m * log p).
    Evaluates fStepRat at both interval endpoints [m * logLB, m * logUB]
    and takes min for soundness without assuming monotonicity of f. -/
def witnessTermLower (cert : BDDFCertData) (w : BDDFWitness) : ℚ :=
  let logLB := logNatLower w.p cert.logTerms
  let logUB := logNatUpper w.p cert.logTerms
  let fLo := fStepRat cert.M cert.g cert.stepH ((w.m : ℚ) * logLB)
  let fHi := fStepRat cert.M cert.g cert.stepH ((w.m : ℚ) * logUB)
  let fMin := max 0 (min fLo fHi)
  let coeff := (4 * (w.mult : ℚ) * logLB) / ((w.p ^ w.m + 1 : ℕ) : ℚ)
  coeff * fMin

/-- Sum of certified witness lower bounds over the entire witness list. -/
def certWeightLower (cert : BDDFCertData) : ℚ :=
  cert.witnesses.foldl (fun acc w => acc + witnessTermLower cert w) 0

/-- Rational lower bound on gamma + log (4 * pi) = 3.1082399118...,
    gamma the Euler-Mascheroni constant. Soundness
    (3108/1000 <= gamma + log (4*pi) over R) is an owed ingredient
    of linkage field r4, to be proved where
    Real.eulerMascheroniConstant and Real.pi are available.
    Slack: n * 0.0002399118..., negligible vs margins >= 1. -/
def gammaLog4piLower : ℚ := 3108 / 1000

/-- Poitou-BDDF upper ceiling over Q:
    log|D_K| - n * (gamma + log 4pi) - r1 + poleTerm + archUpper,
    gamma + log 4pi replaced by its rational lower bound
    gammaLog4piLower (subtracting a lower bound keeps this an
    upper bound on the analytic ceiling A of linkage aPin).
    The -n*(gamma+log 4pi) - r1 term is BDF08 eq.(16)/(20) and
    every Python scorer ceiling; omitting it (pre-lane118 def)
    raised the ceiling by n * 3.108 + r1 (60.052 at t10) and made
    checkBDDFMargin honestly unprovable at every slice. -/
def poitouCeilingUpper (cert : BDDFCertData) : ℚ :=
  cert.logDKUpper
    - (cert.n : ℚ) * gammaLog4piLower
    - (cert.r1 : ℚ)
    + poleTerm cert.M cert.g cert.stepH cert.d
    + archUpper cert.M cert.g cert.stepH cert.n cert.r1

/-- Fixed-point scale for the margin checker: 2^20. The exact
    rational certWeightLower has a 304792-digit denominator at
    t10 full (38609 digits even at the 790-entry subset), so
    kernel decide on the Rat foldl is not viable. Flooring each
    witness term to the 1/marginScale grid BEFORE summing keeps
    every intermediate a single-witness term (<= 197-digit
    numerator/denominator at t10) and the sum a small integer.
    Completeness loss is explicit: the fixed-point check passes
    whenever the exact margin exceeds
    (witnesses.length + 1) / marginScale (0.000754 at the subset,
    whose exact margin is +1.000858). -/
def marginScale : ℤ := 1048576

/-- Fixed-point lower bound on certWeightLower, scaled by
    marginScale: sum of per-witness floors. Sound for any sign
    of the terms, since floor x <= x termwise. -/
def certWeightLowerFP (cert : BDDFCertData) : ℤ :=
  cert.witnesses.foldl
    (fun acc w => acc + ⌊(marginScale : ℚ) * witnessTermLower cert w⌋) 0

/-- Fixed-point upper bound on poitouCeilingUpper, scaled by
    marginScale: a single ceiling. Sound since x <= ceil x. -/
def poitouCeilingUpperFP (cert : BDDFCertData) : ℤ :=
  ⌈(marginScale : ℚ) * poitouCeilingUpper cert⌉


/-! === Kernel-reducible K variants (lane122 fix) ===

  Each K definition is the original with Finset sums replaced
  by sumFin (and, for the log bounds, dyadic fuel 20 in place
  of fuel p), and is proved equal to the original. The checker
  below uses only K variants, so kernel decide never has to
  reduce a Finset/Multiset/Quot sum or a fuel-p recursion. -/

def autocorrK (M : ℕ) (g : Fin M → ℕ) (k : ℕ) : ℕ :=
  sumFin (fun i => if h : i.val + k < M then g i * g ⟨i.val + k, h⟩ else 0)

theorem autocorrK_eq (M : ℕ) (g : Fin M → ℕ) (k : ℕ) :
    autocorrK M g k = autocorr M g k := sumFin_eq _

def R0K (M : ℕ) (g : Fin M → ℕ) : ℕ :=
  sumFin (fun i => g i * g i)

theorem R0K_eq (M : ℕ) (g : Fin M → ℕ) :
    R0K M g = R0 M g := sumFin_eq _

def fRatK (M : ℕ) (g : Fin M → ℕ) (k : ℕ) : ℚ :=
  (autocorrK M g k : ℚ) / (R0K M g : ℚ)

theorem fRatK_eq (M : ℕ) (g : Fin M → ℕ) (k : ℕ) :
    fRatK M g k = fRat M g k := by
  unfold fRatK fRat
  rw [autocorrK_eq, R0K_eq]

def fStepRatK (M : ℕ) (g : Fin M → ℕ) (h x : ℚ) : ℚ :=
  if h ≤ 0 ∨ x < 0 then 0
  else
    let t := x / h
    let k := t.floor.toNat
    let theta := t - (k : ℚ)
    (1 - theta) * fRatK M g k + theta * fRatK M g (k + 1)

theorem fStepRatK_eq (M : ℕ) (g : Fin M → ℕ) (h x : ℚ) :
    fStepRatK M g h x = fStepRat M g h x := by
  unfold fStepRatK fStepRat
  simp only [fRatK_eq]

theorem lt_two_pow_self' : ∀ p : ℕ, p < 2 ^ p := by
  intro p
  induction p with
  | zero => simp
  | succ n ih =>
    have hpos : 0 < 2 ^ n := pow_pos (by norm_num) n
    have he : 2 ^ (n + 1) = 2 * 2 ^ n := by ring
    omega

/-- Dyadic decomposition is fuel-independent once the fuel is
    large enough that `p < pow2 * 2 ^ fuel`. -/
theorem dyadicDecompAux_fuel_indep (p : ℕ) :
    ∀ (f1 f2 a pow2 : ℕ), pow2 = 2 ^ a →
      p < pow2 * 2 ^ f1 → p < pow2 * 2 ^ f2 →
      dyadicDecompAux p f1 a pow2 = dyadicDecompAux p f2 a pow2 := by
  intro f1
  induction f1 with
  | zero =>
    intro f2 a pow2 hpow h1 _h2
    have hpowpos : 0 < pow2 := by
      rw [hpow]
      positivity
    simp only [pow_zero, mul_one] at h1
    have hnot : ¬ 2 * pow2 ≤ p := by omega
    cases f2 with
    | zero => rfl
    | succ f2 => simp [dyadicDecompAux, hnot]
  | succ f1 ih =>
    intro f2 a pow2 hpow h1 h2
    cases f2 with
    | zero =>
      have hpowpos : 0 < pow2 := by
        rw [hpow]
        positivity
      simp only [pow_zero, mul_one] at h2
      have hnot : ¬ 2 * pow2 ≤ p := by omega
      simp [dyadicDecompAux, hnot]
    | succ f2 =>
      simp only [dyadicDecompAux]
      split_ifs with _hle
      · apply ih f2 (a + 1) (2 * pow2)
        · rw [hpow, pow_succ]
          ring
        · have he : (2 * pow2) * 2 ^ f1 = pow2 * 2 ^ (f1 + 1) := by ring
          rw [he]
          exact h1
        · have he : (2 * pow2) * 2 ^ f2 = pow2 * 2 ^ (f2 + 1) := by ring
          rw [he]
          exact h2
      · rfl

/-- Fuel 20 suffices below `2 ^ 20`, and keeps kernel recursion
    depth at 20 instead of about `p`. -/
theorem dyadicDecompAux20_eq {p : ℕ} (hp : p < 1048576) :
    dyadicDecompAux p 20 0 1 = dyadicDecomp p := by
  unfold dyadicDecomp
  apply dyadicDecompAux_fuel_indep p 20 p 0 1 rfl
  · simpa using hp
  · simpa using lt_two_pow_self' p

def logNatLowerK (p terms : ℕ) : ℚ :=
  if p ≤ 1 then 0
  else
    let (a, pow2) := dyadicDecompAux p 20 0 1
    let u := ((p - pow2 : ℕ) : ℚ) / ((p + pow2 : ℕ) : ℚ)
    let log2lb := atanhLower (1 / 3) terms
    (a : ℚ) * log2lb + atanhLower u terms

theorem logNatLowerK_eq {p : ℕ} (hp : p < 1048576) (terms : ℕ) :
    logNatLowerK p terms = logNatLower p terms := by
  unfold logNatLowerK logNatLower
  rw [dyadicDecompAux20_eq hp]

def logNatUpperK (p terms : ℕ) : ℚ :=
  if p ≤ 1 then 0
  else
    let (a, pow2) := dyadicDecompAux p 20 0 1
    let u := ((p - pow2 : ℕ) : ℚ) / ((p + pow2 : ℕ) : ℚ)
    let log2ub := atanhUpper (1 / 3) terms
    (a : ℚ) * log2ub + atanhUpper u terms

theorem logNatUpperK_eq {p : ℕ} (hp : p < 1048576) (terms : ℕ) :
    logNatUpperK p terms = logNatUpper p terms := by
  unfold logNatUpperK logNatUpper
  rw [dyadicDecompAux20_eq hp]

def witnessTermLowerK (cert : BDDFCertData) (w : BDDFWitness) : ℚ :=
  let logLB := logNatLowerK w.p cert.logTerms
  let logUB := logNatUpperK w.p cert.logTerms
  let fLo := fStepRatK cert.M cert.g cert.stepH ((w.m : ℚ) * logLB)
  let fHi := fStepRatK cert.M cert.g cert.stepH ((w.m : ℚ) * logUB)
  let fMin := max 0 (min fLo fHi)
  let coeff := (4 * (w.mult : ℚ) * logLB) / ((w.p ^ w.m + 1 : ℕ) : ℚ)
  coeff * fMin

theorem witnessTermLowerK_eq (cert : BDDFCertData) (w : BDDFWitness)
    (hp : w.p < 1048576) :
    witnessTermLowerK cert w = witnessTermLower cert w := by
  unfold witnessTermLowerK witnessTermLower
  rw [logNatLowerK_eq hp, logNatUpperK_eq hp]
  simp only [fStepRatK_eq]

def poleTermK (M : ℕ) (g : Fin M → ℕ) (h : ℚ) (d : ℕ) : ℚ :=
  (2 * h * ((sumFin g : ℕ) : ℚ) ^ 2) / ((d : ℚ) * (R0K M g : ℚ))

theorem poleTermK_eq (M : ℕ) (g : Fin M → ℕ) (h : ℚ) (d : ℕ) :
    poleTermK M g h d = poleTerm M g h d := by
  unfold poleTermK poleTerm
  rw [sumFin_eq, R0K_eq]

def archUpperK (M : ℕ) (g : Fin M → ℕ) (h : ℚ) (n r1 : ℕ) : ℚ :=
  (1 - fRatK M g 1) * (M1_upper n r1 / h + M2_upper n r1 / (h ^ 2))

theorem archUpperK_eq (M : ℕ) (g : Fin M → ℕ) (h : ℚ) (n r1 : ℕ) :
    archUpperK M g h n r1 = archUpper M g h n r1 := by
  unfold archUpperK archUpper
  rw [fRatK_eq]

def poitouCeilingUpperK (cert : BDDFCertData) : ℚ :=
  cert.logDKUpper
    - (cert.n : ℚ) * gammaLog4piLower
    - (cert.r1 : ℚ)
    + poleTermK cert.M cert.g cert.stepH cert.d
    + archUpperK cert.M cert.g cert.stepH cert.n cert.r1

theorem poitouCeilingUpperK_eq (cert : BDDFCertData) :
    poitouCeilingUpperK cert = poitouCeilingUpper cert := by
  unfold poitouCeilingUpperK poitouCeilingUpper
  rw [poleTermK_eq, archUpperK_eq]

def certWeightLowerFPK (cert : BDDFCertData) : ℤ :=
  cert.witnesses.foldl
    (fun acc w => acc + ⌊(marginScale : ℚ) * witnessTermLowerK cert w⌋) 0

def poitouCeilingUpperFPK (cert : BDDFCertData) : ℤ :=
  ⌈(marginScale : ℚ) * poitouCeilingUpperK cert⌉

/-- Fold with an additive step: initial accumulator splits off.
    Used to combine chunk fold lemmas. -/
theorem foldl_add_init (t : BDDFWitness → ℤ) :
    ∀ (l : List BDDFWitness) (acc : ℤ),
      l.foldl (fun a w => a + t w) acc =
        acc + l.foldl (fun a w => a + t w) 0 := by
  intro l
  induction l with
  | nil => intro acc; simp
  | cons w l ih =>
    intro acc
    simp only [List.foldl_cons]
    rw [ih, ih (0 + t w)]
    ring

/-- K analogue of foldl_floor_le, under the `p < 2 ^ 20` guard
    that makes the fuel-20 log bounds equal to the originals. -/
theorem foldl_floor_le_K (cert : BDDFCertData) :
    ∀ (l : List BDDFWitness) (accI : ℤ) (accQ : ℚ),
      (∀ w ∈ l, w.p < 1048576) →
      (accI : ℚ) ≤ (marginScale : ℚ) * accQ →
      ((l.foldl
          (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK cert w⌋)
          accI : ℤ) : ℚ) ≤
        (marginScale : ℚ) *
          l.foldl (fun a w => a + witnessTermLower cert w) accQ := by
  intro l
  induction l with
  | nil => intro accI accQ _hmem h; simpa using h
  | cons w l ih =>
    intro accI accQ hmem h
    simp only [List.foldl_cons]
    apply ih
    · intro x hx
      exact hmem x (List.mem_cons_of_mem w hx)
    · have hf : ((⌊(marginScale : ℚ) * witnessTermLowerK cert w⌋ : ℤ) : ℚ) ≤
          (marginScale : ℚ) * witnessTermLower cert w := by
        rw [witnessTermLowerK_eq cert w (hmem w (by simp))]
        exact Int.floor_le _
      have hexp : (marginScale : ℚ) * (accQ + witnessTermLower cert w) =
          (marginScale : ℚ) * accQ +
            (marginScale : ℚ) * witnessTermLower cert w := by ring
      rw [hexp]
      push_cast
      linarith

theorem foldl_floor_le (cert : BDDFCertData) :
    ∀ (l : List BDDFWitness) (accI : ℤ) (accQ : ℚ),
      (accI : ℚ) ≤ (marginScale : ℚ) * accQ →
      ((l.foldl
          (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLower cert w⌋)
          accI : ℤ) : ℚ) ≤
        (marginScale : ℚ) *
          l.foldl (fun a w => a + witnessTermLower cert w) accQ := by
  intro l
  induction l with
  | nil => intro accI accQ h; simpa using h
  | cons w l ih =>
    intro accI accQ h
    simp only [List.foldl_cons]
    apply ih
    have hf : ((⌊(marginScale : ℚ) * witnessTermLower cert w⌋ : ℤ) : ℚ) ≤
        (marginScale : ℚ) * witnessTermLower cert w := Int.floor_le _
    have hexp : (marginScale : ℚ) * (accQ + witnessTermLower cert w) =
        (marginScale : ℚ) * accQ +
          (marginScale : ℚ) * witnessTermLower cert w := by ring
    rw [hexp]
    push_cast
    linarith

/-- Decidable check that a witness satisfies norm equations and positivity. -/
def checkWitnessValid (w : BDDFWitness) : Bool :=
  decide (2 ≤ w.p ∧ 1 ≤ w.m ∧ 1 ≤ w.mult) &&
    match w.kind with
    | WitnessKind.principal => decide (w.alphaNorm = w.p)
    | WitnessKind.sPaired qN => decide (2 ≤ qN ∧ w.alphaNorm * qN = w.p)

/-- Master kernel-friendly Bool checker for the Poitou-BDDF
    certificate. The margin clause is the fixed-point integer
    comparison poitouCeilingUpperFP < certWeightLowerFP;
    checkBDDFMargin_spec below recovers the exact rational
    inequality poitouCeilingUpper < certWeightLower from it, so
    every downstream statement (PoitouBDDFHyp, linkage r4/l5,
    lane116 adapter) is unchanged in statement. -/
def checkBDDFMargin (cert : BDDFCertData) : Bool :=
  decide (0 < cert.M ∧ 0 < R0K cert.M cert.g ∧ 0 < cert.d ∧
          0 < cert.h_num ∧ 0 < cert.h_den ∧ 0 < cert.logDK_den ∧
          1 ≤ cert.logTerms)
    && cert.witnesses.all checkWitnessValid
    && decide (∀ w ∈ cert.witnesses, w.p < 1048576)
    && decide (poitouCeilingUpperFPK cert < certWeightLowerFPK cert)

theorem checkBDDFMargin_spec (cert : BDDFCertData)
    (hC : checkBDDFMargin cert = true) :
    poitouCeilingUpper cert < certWeightLower cert := by
  unfold checkBDDFMargin at hC
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hC
  have hlt : poitouCeilingUpperFPK cert < certWeightLowerFPK cert := hC.2
  have hsmall : ∀ w ∈ cert.witnesses, w.p < 1048576 := hC.1.2
  have hscale : (0 : ℚ) < (marginScale : ℚ) := by
    norm_num [marginScale]
  have hceil : (marginScale : ℚ) * poitouCeilingUpper cert ≤
      (poitouCeilingUpperFPK cert : ℚ) := by
    unfold poitouCeilingUpperFPK
    rw [poitouCeilingUpperK_eq]
    exact Int.le_ceil _
  have hweight : (certWeightLowerFPK cert : ℚ) ≤
      (marginScale : ℚ) * certWeightLower cert := by
    unfold certWeightLowerFPK certWeightLower
    exact foldl_floor_le_K cert cert.witnesses 0 0 hsmall (by simp)
  have hmul : (marginScale : ℚ) * poitouCeilingUpper cert <
      (marginScale : ℚ) * certWeightLower cert :=
    lt_of_le_of_lt hceil
      (lt_of_lt_of_le (by exact_mod_cast hlt) hweight)
  by_contra hnot
  push_neg at hnot
  -- hnot : certWeightLower cert ≤ poitouCeilingUpper cert, so
  -- the ceiling-minus-weight difference is nonnegative. (The
  -- lane122 c13 copy has this difference reversed; it was
  -- never dispatched, and as written it does not typecheck.)
  have hprod : (0 : ℚ) ≤
      (poitouCeilingUpper cert - certWeightLower cert) *
        (marginScale : ℚ) :=
    mul_nonneg (sub_nonneg.mpr hnot) (le_of_lt hscale)
  nlinarith [hprod, hmul]

/-! === Part 3: Isolated Analytic Boundary (Pure Prop) and Endgame Theorem -/

/-- Pure Prop isolating the single analytic Poitou-BDDF explicit formula
    inequality for a number field K and unramified elementary 2-abelian
    extension L/K of degree d = 2^(B+1) splitting S and all real places.
    If delta_class > B, then such an extension L/K exists, every certified
    witness splits completely in L, and the explicit formula yields
    certWeightLower cert <= poitouCeilingUpper cert. -/
def PoitouBDDFHyp (K : Type*) [Field K] [NumberField K]
    (B : ℕ) (cert : BDDFCertData) (deltaClass : ℕ) : Prop :=
  B < deltaClass →
    checkBDDFMargin cert = true →
      certWeightLower cert ≤ poitouCeilingUpper cert

/-- Conditional endgame theorem: under PoitouBDDFHyp and a kernel-verified
    rational certificate checkBDDFMargin cert = true, we conclude
    deltaClass <= B using standard kernel core only. -/
theorem delta_class_le_of_bddf_cert
    (K : Type*) [Field K] [NumberField K]
    (B : ℕ) (cert : BDDFCertData) (deltaClass : ℕ)
    (hP : PoitouBDDFHyp K B cert deltaClass)
    (hC : checkBDDFMargin cert = true) :
    deltaClass ≤ B := by
  by_contra hgt
  have hlt : B < deltaClass := Nat.lt_of_not_ge hgt
  have hle : certWeightLower cert ≤ poitouCeilingUpper cert := hP hlt hC
  have hmargin : poitouCeilingUpper cert < certWeightLower cert :=
    checkBDDFMargin_spec cert hC
  exact not_lt_of_ge hle hmargin

/-! === Part 4: Calibrated Parameter Records for t9 and t12 -/

/-- Numeric calibration metadata for Goormaghtigh R1.H2 fields. -/
structure FieldCalib where
  t : ℕ
  n : ℕ
  r1 : ℕ
  d : ℕ
  rd_num : ℕ
  rd_den : ℕ
  B0 : ℕ
  verifiedCount : ℕ
  totalCount : ℕ
  deriving DecidableEq, Repr

/-- t = 9: n = 17, r_1 = 1, d = 8, rd = 63.48, B_0 = 50000,
    W_cert = 31.53, ceiling = 23.39, margin = +8.15. -/
def t9Calib : FieldCalib :=
  { t := 9, n := 17, r1 := 1, d := 8, rd_num := 6348, rd_den := 100,
    B0 := 50000, verifiedCount := 5144, totalCount := 5144 }

/-- t = 12: n = 23, r_1 = 1, d = 8, rd = 94.70,
    148992 / 148992 verified, margin = +2.184. -/
def t12Calib : FieldCalib :=
  { t := 12, n := 23, r1 := 1, d := 8, rd_num := 9470, rd_den := 100,
    B0 := 0, verifiedCount := 148992, totalCount := 148992 }

end PoitouBDDF

/-!
  PoitouLinkage.lean -- STATEMENT ONLY, Tier 1.

  Tier: Tier 1 named-theory-field layer (swarm110 consumption
  steps 4+5, design swarm112_poitou_linkage_draft). NOT
  LTS-submittable as-is; Tier-1-as-submission-basis is a Jason
  decision, not assumed here. Named theory fields owed, listed
  in the structure below: M1 explicit formula, F-domination,
  F-pole identity, L5, R4, plus pinning fields for every
  abstract parameter (ClS, classOf, Hknown, Sfin, fAnalytic,
  P, A, OK, absNorm, twoRank, discK, elemAb2, splits).
  WEAK ceiling only: conclusion shape is deltaClass <= B,
  never deltaClass = 0, never cond2 de-conditioning, never
  GRH removal. Labels unchanged: delta_paid=0 poitou_owed=1
  grh=1 at t10, t11, t12, C13, t14. No field flips a label.
  P1-P6 per swarm110_poitou_tier0, ratified 2026-12-21
  (swarm117 corrected line): separate PoitouLinkage with the
  frozen PoitouBDDFHyp untouched, cert.B = B,
  cert.d = 2^(B+1) chosen subextension, Sfin rational primes,
  ClS S-quotient, Hknown S-prime-only, cComp = 0, ordinary
  class group, witness semantics w.p = absNorm, route (b)
  plateau autocorrelation with fStep lower-bound only.
  Journal provenance: BDF08 author preprint 2005-12-05,
  journal spot-checked pp.1185-1187 only, waiver-vs-fetch
  pending Jason. Nothing here quotes a journal equation
  form; every journal-dependent item is a named owed field.
  Build note for main: import drafts.PoitouBDDFCert needs
  drafts/PoitouBDDFCert.olean pre-built on LEAN_PATH
  (workspace root) in the same slot before checking this
  file. Frozen PoitouBDDFCert.lean is not edited.
-/

namespace PoitouLinkageNs

open PoitouBDDF

/-- Archimedean kernel H(x) = n / sinh x + r1 / (1 + cosh x),
    pinned shape for M1/R4 (swarm118). Statement only. -/
noncomputable def Hfun (n r1 : ℕ) (x : ℝ) : ℝ :=
  (n : ℝ) / Real.sinh x + (r1 : ℝ) / (1 + Real.cosh x)

/-- Archimedean integral of (1 - f) * H over (0, ∞), Bochner
    integral w.r.t. Lebesgue volume restricted to Ioi 0.
    Definition only: integrability is NOT asserted here.
    If the integrand is not integrable the Bochner integral
    is 0 by Mathlib convention, so every use that needs the
    analytic value must carry an IntegrableOn hypothesis
    (swarm128 R3.3 hInt). Pinned as a function of f; f itself
    is pinned only by the F2 identification, still owed. -/
noncomputable def archIntegralOf (f : ℝ → ℝ) (n r1 : ℕ) : ℝ :=
  ∫ x in Set.Ioi (0 : ℝ), (1 - f x) * Hfun n r1 x

/-- Two-torsion subgroup of an abstract additive group.
    D1 pins deltaClass to its (ZMod 2)-rank via the twoRank
    parameter; identifying twoRank with that finrank is
    owed step 6 (module instance not built in this file). -/
def twoTorsion (ClS : Type*) [AddCommGroup ClS] : AddSubgroup ClS where
  carrier := {x | x + x = 0}
  add_mem' := by
    intro a b ha hb
    have ha' : a + a = 0 := ha
    have hb' : b + b = 0 := hb
    show (a + b) + (a + b) = 0
    rw [add_add_add_comm, ha', hb', add_zero]
  zero_mem' := by simp
  neg_mem' := by
    intro a ha
    have ha' : a + a = 0 := ha
    show -a + -a = 0
    rw [← neg_add, ha', neg_zero]

/-- W1/W3/W4/W5 data bundle for one witness: the same
    w.mult prime ideals carry the norm identity and the
    kind identity (coherence, swarm112 section 3.3(1)).
    OK and absNorm are abstract parameters pinned by K3/W1
    comments: OK is the ring of integers of K and absNorm
    is Ideal.absNorm; spelling-level identification is
    owed step 6/11, not built here (swarm112 section 8). -/
structure WitnessData (OK ClS : Type*) [CommRing OK]
    [AddCommGroup ClS] (absNorm : Ideal OK → ℕ)
    (classOf : Ideal OK → ClS) (Hknown : AddSubgroup ClS)
    (w : BDDFWitness) where
  ideals : Finset (Ideal OK)
  card_eq : ideals.card = w.mult
  prime_norm : ∀ 𝔭 ∈ ideals, 𝔭.IsPrime ∧ absNorm 𝔭 = w.p
  principal_id : w.kind = WitnessKind.principal →
    ∀ 𝔭 ∈ ideals, ∃ α : OK, Ideal.span {α} = 𝔭
  sPaired_id : ∀ qN : ℕ, w.kind = WitnessKind.sPaired qN →
    ∀ 𝔭 ∈ ideals, ∃ (β : OK) (q : Ideal OK),
      absNorm q = qN ∧ Ideal.span {β} * q = 𝔭 ∧
        classOf q ∈ Hknown

/-- Tier 1 linkage structure. Parameters K B cert deltaClass
    ClS Sfin classOf Hknown fAnalytic are the pinned list;
    OK absNorm twoRank discK P A poleIntegral elemAb2 splits
    are abstract parameters with
    pinning fields or owed-step comments (never free:
    swarm112 section 5.2 banned shape 2). P is the prime
    sum and A the analytic ceiling, pinned by m2_pin and
    a_pin. The archimedean integral, Euler-Mascheroni
    constant and pi are NOT parameters: aPin writes
    archIntegralOf fAnalytic cert.n cert.r1,
    Real.eulerMascheroniConstant and Real.pi directly
    (swarm131 pinning). elemAb2 L is: L/K Galois,
    elementary abelian
    2-group, unramified at all finite and infinite places
    (owed step 7 unfolding); splits L 𝔭 is: every prime of
    L above 𝔭 has ramification index 1 and residue degree
    1, strength to be matched verbatim at M1 (owed step 7).
    Field count: K1-K3, D1-D5, R1-R2, W1-W6, F1-F4, F-dom,
    F-pole, M1, M2, L5, R4 = 26 named obligations. -/
structure PoitouLinkage (K : Type*) [Field K] [NumberField K]
    (B : ℕ) (cert : BDDFCertData) (deltaClass : ℕ)
    (ClS : Type*) [AddCommGroup ClS]
    (OK : Type*) [CommRing OK]
    (Sfin : Finset ℕ) (classOf : Ideal OK → ClS)
    (Hknown : AddSubgroup ClS) (fAnalytic : ℝ → ℝ)
    (absNorm : Ideal OK → ℕ)
    (twoRank : ℕ) (discK : ℤ) (P A poleIntegral : ℝ)
    (elemAb2 : Type → Prop)
    (splits : Type → Ideal OK → Prop) where
  /-- K1 (a): cert degree is the degree of K. Owed step 5/6. -/
  k1 : cert.n = Module.finrank ℚ K
  /-- K2 (a): cert.r1 is the number of real places, and 1.
      Owed step 5/6. -/
  k2 : cert.r1 = NumberField.InfinitePlace.nrRealPlaces K ∧ cert.r1 = 1
  /-- K3 (a): K is the intended K_t; ClS/classOf are its
      S-quotient/class map w.r.t. Sfin; Sfin is the model
      bad rational primes with 2 and 3 in Sfin; OK is the
      ring of integers of K and absNorm is Ideal.absNorm
      (identifications owed step 6). -/
  k3 : 2 ∈ Sfin ∧ 3 ∈ Sfin ∧
    ∀ p ∈ Sfin, Nat.Prime p
  /-- D1 (a): deltaClass is the two-torsion rank, equality
      only, never an inequality; Hknown is generated by
      S-prime classes only, cComp = 0 by definition.
      twoRank identification owed step 6. -/
  d1 : deltaClass = twoRank
  /-- D2 (a): cert.B = B (P2). Owed step 12 emission. -/
  d2 : cert.B = B
  /-- W1/W3/W4 data (b): same ideals per witness. Owed
      step 11 instantiation. -/
  witnessData : ∀ w ∈ cert.witnesses,
    WitnessData OK ClS absNorm classOf Hknown w
  /-- W5 (b): witness ideal sets are pairwise disjoint;
      no summand represented twice. Owed step 11. -/
  w5 : ∀ (w₁ : BDDFWitness) (h₁ : w₁ ∈ cert.witnesses)
      (w₂ : BDDFWitness) (h₂ : w₂ ∈ cert.witnesses),
    w₁ ≠ w₂ → Disjoint (witnessData w₁ h₁).ideals
      (witnessData w₂ h₂).ideals
  /-- D3+D5+W2 (b): conditional chosen-L bundle, same L
      throughout: elementary abelian 2-extension of degree
      cert.d, unramified, Sfin primes split, real places
      split (inside elemAb2), every witness ideal splits.
      Real-split and degree readings owed step 7. -/
  d3d5 : B < deltaClass → ∃ L : Type, elemAb2 L ∧
    (∀ p ∈ Sfin, ∃ 𝔭 : Ideal OK, absNorm 𝔭 = p ∧ splits L 𝔭) ∧
    ∀ (w : BDDFWitness) (hw : w ∈ cert.witnesses),
      ∀ 𝔭 ∈ (witnessData w hw).ideals, splits L 𝔭
  /-- D4 (a): cert.d = 2^(B+1) exactly (P3). Owed step 5. -/
  d4 : cert.d = 2 ^ (B + 1)
  /-- R1 (c): log |D_K| bound, discK the absolute
      discriminant of the same K as K3 (identification
      owed step 6), natural log. Owed step 9. -/
  r1 : Real.log |(discK : ℝ)| ≤ (cert.logDKUpper : ℝ)
  /-- R2 (a): normalisation pin: natural log of |D_K|,
      not log of the root discriminant; conversion shown
      explicitly in the discharge audit. Owed step 9. -/
  r2 : True
  /-- W6 (a)/(c): w.m is the explicit-formula exponent;
      summand shape 4 * mult * log p / (p^m + 1) times
      fAnalytic (m * log p). Differing candidate weight
      needs a named comparison lemma. Owed step 10/11. -/
  w6 : ∀ w ∈ cert.witnesses, 1 ≤ w.m
  /-- F1 (a): step height positive; fRat facts cited from
      PoitouBDDFCert, not re-assumed. Owed step 8. -/
  f1 : 0 < cert.stepH
  /-- F2 (a)/(b): fAnalytic is the plateau autocorrelation
      of the same (cert.M, cert.g, cert.stepH): f 0 = 1,
      f nonnegative, transform nonnegative, C1 piecewise
      quadratic, support/normalisation pinned. Transform
      clause owed step 8; pointwise clauses here. -/
  f2 : fAnalytic 0 = 1 ∧ ∀ x : ℝ, 0 ≤ fAnalytic x
  /-- F3 (a): regularity actually owned is C1 with
      transform nonnegative; strip positivity NOT owned.
      C2 or strip hypotheses in the candidate kill unless
      smoothing is priced. Owed step 10 matching. -/
  f3 : True
  /-- F4 (a): substitution pin: if the candidate is stated
      for F x = f x / cosh (x/2), every bridge term is
      converted; no mixed normalisations. Owed step 10. -/
  f4 : True
  /-- F-dom (c): fStep endpoint-min lower-bounds
      fAnalytic at each witness point (route (b), P6).
      Owed step 8/9 (needs L3 log soundness). -/
  fDom : ∀ w ∈ cert.witnesses,
    ((max 0 (min
      (fStepRat cert.M cert.g cert.stepH
        ((w.m : ℚ) * logNatLower w.p cert.logTerms))
      (fStepRat cert.M cert.g cert.stepH
        ((w.m : ℚ) * logNatUpper w.p cert.logTerms))) : ℚ) : ℝ) ≤
      fAnalytic ((w.m : ℝ) * Real.log (w.p : ℝ))
  /-- F-pole (c): pole identity 4 * integral f / d equals
      the certified poleTerm; poleIntegral pins the
      integral of fAnalytic, coefficient 4/d verbatim
      from the candidate at matching time. Owed step 8/9.
      Swarm121 form: 4 * int f / d = 2h (sum g)^2/(d R0),
      which is poleTerm by definition in the cert file. -/
  fPole : 4 * poleIntegral / (cert.d : ℝ) =
    (poleTerm cert.M cert.g cert.stepH cert.d : ℝ)
  /-- M1 (c): explicit-formula bound P <= A at (K, L,
      fAnalytic), c0 = r1 = 1, pole 4 * int f / d,
      H = Hfun cert.n cert.r1, hypotheses matched
      field-by-field. Hypothesis only; discharge is what
      the BDF08 journal waiver-vs-fetch decision gates.
      Owed step 10. Conditional on B < deltaClass because
      L exists only then. -/
  m1 : B < deltaClass → P ≤ A
  /-- M2 (a)/(c): P pinning ONLY: P is the same prime sum
      as in L5, same summands, fAnalytic and L.
      Identification lemma owed step 10. (Archimedean
      integral, gamma and pi were pinned by definition in
      aPin, swarm131; they are not fields and not part of
      this placeholder.) -/
  m2pin : True
  /-- A pinning (a): A is exactly
      log|D_K| - n (gamma + log 4pi) - r1
        + archIntegralOf fAnalytic cert.n cert.r1
        + 4 * poleIntegral / d
      with gamma = Real.eulerMascheroniConstant and
      pi = Real.pi written out (swarm131). Matching this
      shape against the M1 candidate is owed step 10; the
      terms themselves are no longer free parameters. -/
  aPin : A = Real.log |(discK : ℝ)| -
      (cert.n : ℝ) * (Real.eulerMascheroniConstant +
        Real.log (4 * Real.pi)) - (cert.r1 : ℝ) +
      archIntegralOf fAnalytic cert.n cert.r1 +
      4 * poleIntegral / (cert.d : ℝ)
  /-- L5 (c): certified weight lower-bounds P (foldl =
      sum, no double count via W5, dropped terms
      nonnegative or margin-charged). Owed step 8/9/11.
      Conditional on B < deltaClass via L. -/
  l5 : B < deltaClass → (certWeightLower cert : ℝ) ≤ P
  /-- R4 (c): analytic ceiling A is at most the certified
      ceiling (R1 + F-pole + archimedean moment bounds).
      Owed step 8/9. Conditional on B < deltaClass. -/
  r4 : B < deltaClass → A ≤ (poitouCeilingUpper cert : ℝ)

/-- Bridge lemma, statement with projection proof: the
    only unproved ingredients are the named fields above.
    Conclusion is WEAK deltaClass <= B and nothing more.
    Equivalent frozen route: assemble PoitouBDDFHyp and
    apply delta_class_le_of_bddf_cert; here the checker
    strict inequality is used directly via
    checkBDDFMargin_spec, same contradiction. -/
theorem delta_class_le_of_linkage (K : Type*) [Field K]
    [NumberField K] (B : ℕ) (cert : BDDFCertData)
    (deltaClass : ℕ) (ClS : Type*) [AddCommGroup ClS]
    (OK : Type*) [CommRing OK]
    (Sfin : Finset ℕ) (classOf : Ideal OK → ClS)
    (Hknown : AddSubgroup ClS) (fAnalytic : ℝ → ℝ)
    (absNorm : Ideal OK → ℕ)
    (twoRank : ℕ) (discK : ℤ)
    (P A poleIntegral : ℝ)
    (elemAb2 : Type → Prop)
    (splits : Type → Ideal OK → Prop)
    (link : PoitouLinkage K B cert deltaClass ClS OK Sfin
      classOf Hknown fAnalytic absNorm twoRank discK
      P A poleIntegral elemAb2 splits)
    (hC : checkBDDFMargin cert = true) :
    deltaClass ≤ B := by
  by_contra hgt
  have hlt : B < deltaClass := Nat.lt_of_not_ge hgt
  have hle : (certWeightLower cert : ℝ) ≤
      (poitouCeilingUpper cert : ℝ) :=
    le_trans (link.l5 hlt) (le_trans (link.m1 hlt) (link.r4 hlt))
  have hmargin : poitouCeilingUpper cert < certWeightLower cert :=
    checkBDDFMargin_spec cert hC
  have hmarginR : (poitouCeilingUpper cert : ℝ) <
      (certWeightLower cert : ℝ) := by exact_mod_cast hmargin
  linarith

/-- Per-field literal row record (step 5). Sfin stays a
    parameter owed transcription from model bad primes;
    no guessed literal. No checker claim, no witness data.
    cComp = 0 and Hknown S-prime-only at every row. -/
structure RowData where
  t : ℕ
  n : ℕ
  r1 : ℕ
  B : ℕ
  d : ℕ
  cComp : ℕ
  Sfin : Finset ℕ

/-- t10 row: n=19, B=5, d=64, margin +9.544615 excl-S
    (provenance comment only). Sfin owed transcribe. -/
def t10Row (Sfin : Finset ℕ) : RowData :=
  { t := 10, n := 19, r1 := 1, B := 5, d := 64, cComp := 0,
    Sfin := Sfin }

/-- t11 row: n=21, B=4, d=32, margin +3.777349 excl-S.
    Sfin owed transcribe. -/
def t11Row (Sfin : Finset ℕ) : RowData :=
  { t := 11, n := 21, r1 := 1, B := 4, d := 32, cComp := 0,
    Sfin := Sfin }

/-- t12 row: n=23, B=2, d=8, margin +2.183851 incl-S_lb
    (tightest). Sfin contains 1677323, counted once via
    W_S (Finset insert). Rest owed transcribe. -/
def t12Row (Sfin : Finset ℕ) : RowData :=
  { t := 12, n := 23, r1 := 1, B := 2, d := 8, cComp := 0,
    Sfin := insert 1677323 Sfin }

/-- C13 row: n=25, B=8, d=512, margin +8.647360 excl-S.
    Sfin owed transcribe. -/
def c13Row (Sfin : Finset ℕ) : RowData :=
  { t := 13, n := 25, r1 := 1, B := 8, d := 512, cComp := 0,
    Sfin := Sfin }

/-- t14 row: n=27, B=5, d=64, incl-S W_S margin +2.1440,
    excl-S -0.8646: incl-S accounting is load-bearing at
    t14 and must be labelled as such wherever quoted.
    Sfin owed transcribe. -/
def t14Row (Sfin : Finset ℕ) : RowData :=
  { t := 14, n := 27, r1 := 1, B := 5, d := 64, cComp := 0,
    Sfin := Sfin }

end PoitouLinkageNs

#print axioms PoitouLinkageNs.delta_class_le_of_linkage

/-! === lane116 adapter: consumption wiring (statement level) ===

  Appended to the lane114 self-contained copy (slot PASS
  GHA 51140578411, axioms standard three). This section adds
  NO new hypotheses and discharges NO linkage field:
  delta_paid=0 poitou_owed=1 grh=1 unchanged. It only
  (1) proves the frozen-route equivalence claimed in the
  bridge comment (linkage -> PoitouBDDFHyp, so the frozen
  delta_class_le_of_bddf_cert applies verbatim), and
  (2) packages the conclusion in the assembly budget shape
  ker + deltaClass <= t - 3, parameterised by the row
  arithmetic ker + B <= t - 3 (checked per row below).
  The two real inputs remain owed: a PoitouLinkage term
  (22 non-trivial fields; r2/f3/f4/m2pin are True) and a
  concrete cert with checkBDDFMargin cert = true (no
  BDDFCertData literal exists in-repo yet). -/

namespace Lane116Poitou

open PoitouBDDF PoitouLinkageNs

/-- Frozen-route adapter: a linkage term yields the frozen
    PoitouBDDFHyp, using only fields l5, m1, r4 (same three
    fields as delta_class_le_of_linkage). -/
theorem linkage_to_bddfHyp (K : Type*) [Field K]
    [NumberField K] (B : ℕ) (cert : BDDFCertData)
    (deltaClass : ℕ) (ClS : Type*) [AddCommGroup ClS]
    (OK : Type*) [CommRing OK]
    (Sfin : Finset ℕ) (classOf : Ideal OK → ClS)
    (Hknown : AddSubgroup ClS) (fAnalytic : ℝ → ℝ)
    (absNorm : Ideal OK → ℕ)
    (twoRank : ℕ) (discK : ℤ)
    (P A poleIntegral : ℝ)
    (elemAb2 : Type → Prop)
    (splits : Type → Ideal OK → Prop)
    (link : PoitouLinkage K B cert deltaClass ClS OK Sfin
      classOf Hknown fAnalytic absNorm twoRank discK
      P A poleIntegral elemAb2 splits) :
    PoitouBDDFHyp K B cert deltaClass := by
  show B < deltaClass → checkBDDFMargin cert = true →
    certWeightLower cert ≤ poitouCeilingUpper cert
  intro hlt _hC
  have hR : (certWeightLower cert : ℝ) ≤
      (poitouCeilingUpper cert : ℝ) :=
    le_trans (link.l5 hlt) (le_trans (link.m1 hlt) (link.r4 hlt))
  exact_mod_cast hR

/-- Budget consumption shape: linkage + checker + row
    arithmetic ker + B <= t - 3 gives ker + deltaClass
    <= t - 3. ker is the slice kerDimUpper, supplied by
    the caller; nothing about its value is asserted here. -/
theorem budget_of_linkage (K : Type*) [Field K]
    [NumberField K] (B : ℕ) (cert : BDDFCertData)
    (deltaClass : ℕ) (ClS : Type*) [AddCommGroup ClS]
    (OK : Type*) [CommRing OK]
    (Sfin : Finset ℕ) (classOf : Ideal OK → ClS)
    (Hknown : AddSubgroup ClS) (fAnalytic : ℝ → ℝ)
    (absNorm : Ideal OK → ℕ)
    (twoRank : ℕ) (discK : ℤ)
    (P A poleIntegral : ℝ)
    (elemAb2 : Type → Prop)
    (splits : Type → Ideal OK → Prop)
    (link : PoitouLinkage K B cert deltaClass ClS OK Sfin
      classOf Hknown fAnalytic absNorm twoRank discK
      P A poleIntegral elemAb2 splits)
    (hC : checkBDDFMargin cert = true)
    (ker t : ℕ) (hker : ker + B ≤ t - 3) :
    ker + deltaClass ≤ t - 3 :=
  le_trans
    (Nat.add_le_add_left
      (delta_class_le_of_linkage K B cert deltaClass ClS OK
        Sfin classOf Hknown fAnalytic absNorm twoRank discK
        P A poleIntegral elemAb2 splits link hC) ker)
    hker

/-- Row arithmetic (kerDimUpper + B = t - 3 exactly at every
    Poitou row; B from RowData above, kerDimUpper from the
    Selmer matrices). These are the hker inputs; the budget
    has zero slack, so B cannot grow at any row. -/
example : 2 + 5 ≤ 10 - 3 := by decide
example : 4 + 4 ≤ 11 - 3 := by decide
example : 7 + 2 ≤ 12 - 3 := by decide
example : 2 + 8 ≤ 13 - 3 := by decide
example : 6 + 5 ≤ 14 - 3 := by decide

end Lane116Poitou

#print axioms Lane116Poitou.linkage_to_bddfHyp
#print axioms Lane116Poitou.budget_of_linkage

namespace LaneNextDeltaC13

open PoitouBDDF PoitouLinkageNs

def witnessesChunk0 : List BDDFWitness :=
[
  { p := 7, m := 1, alphaNorm := 7, kind := WitnessKind.principal, mult := 1 },
  { p := 13, m := 1, alphaNorm := 13, kind := WitnessKind.principal, mult := 1 },
  { p := 17, m := 1, alphaNorm := 17, kind := WitnessKind.principal, mult := 1 },
  { p := 19, m := 1, alphaNorm := 19, kind := WitnessKind.principal, mult := 1 },
  { p := 23, m := 1, alphaNorm := 23, kind := WitnessKind.principal, mult := 3 },
  { p := 31, m := 1, alphaNorm := 31, kind := WitnessKind.principal, mult := 1 },
  { p := 37, m := 1, alphaNorm := 37, kind := WitnessKind.principal, mult := 1 },
  { p := 41, m := 1, alphaNorm := 41, kind := WitnessKind.principal, mult := 1 },
  { p := 43, m := 1, alphaNorm := 43, kind := WitnessKind.principal, mult := 1 },
  { p := 47, m := 1, alphaNorm := 47, kind := WitnessKind.principal, mult := 1 },
  { p := 59, m := 1, alphaNorm := 59, kind := WitnessKind.principal, mult := 1 },
  { p := 61, m := 1, alphaNorm := 61, kind := WitnessKind.principal, mult := 1 },
  { p := 67, m := 1, alphaNorm := 67, kind := WitnessKind.principal, mult := 1 },
  { p := 71, m := 1, alphaNorm := 71, kind := WitnessKind.principal, mult := 2 },
  { p := 73, m := 1, alphaNorm := 73, kind := WitnessKind.principal, mult := 2 },
  { p := 79, m := 1, alphaNorm := 79, kind := WitnessKind.principal, mult := 1 },
  { p := 97, m := 1, alphaNorm := 97, kind := WitnessKind.principal, mult := 1 },
  { p := 101, m := 1, alphaNorm := 101, kind := WitnessKind.principal, mult := 1 },
  { p := 109, m := 1, alphaNorm := 109, kind := WitnessKind.principal, mult := 1 },
  { p := 131, m := 1, alphaNorm := 131, kind := WitnessKind.principal, mult := 3 },
  { p := 139, m := 1, alphaNorm := 139, kind := WitnessKind.principal, mult := 1 },
  { p := 151, m := 1, alphaNorm := 151, kind := WitnessKind.principal, mult := 1 },
  { p := 157, m := 1, alphaNorm := 157, kind := WitnessKind.principal, mult := 1 },
  { p := 163, m := 1, alphaNorm := 163, kind := WitnessKind.principal, mult := 1 },
  { p := 167, m := 1, alphaNorm := 167, kind := WitnessKind.principal, mult := 2 },
  { p := 173, m := 1, alphaNorm := 173, kind := WitnessKind.principal, mult := 2 },
  { p := 179, m := 1, alphaNorm := 179, kind := WitnessKind.principal, mult := 1 },
  { p := 181, m := 1, alphaNorm := 181, kind := WitnessKind.principal, mult := 1 },
  { p := 191, m := 1, alphaNorm := 191, kind := WitnessKind.principal, mult := 5 },
  { p := 199, m := 1, alphaNorm := 199, kind := WitnessKind.principal, mult := 1 },
  { p := 211, m := 1, alphaNorm := 211, kind := WitnessKind.principal, mult := 1 },
  { p := 223, m := 1, alphaNorm := 223, kind := WitnessKind.principal, mult := 1 },
  { p := 227, m := 1, alphaNorm := 227, kind := WitnessKind.principal, mult := 3 },
  { p := 233, m := 1, alphaNorm := 233, kind := WitnessKind.principal, mult := 2 },
  { p := 241, m := 1, alphaNorm := 241, kind := WitnessKind.principal, mult := 1 },
  { p := 257, m := 1, alphaNorm := 257, kind := WitnessKind.principal, mult := 2 },
  { p := 277, m := 1, alphaNorm := 277, kind := WitnessKind.principal, mult := 1 },
  { p := 281, m := 1, alphaNorm := 281, kind := WitnessKind.principal, mult := 2 },
  { p := 293, m := 1, alphaNorm := 293, kind := WitnessKind.principal, mult := 1 },
  { p := 311, m := 1, alphaNorm := 311, kind := WitnessKind.principal, mult := 1 },
  { p := 313, m := 1, alphaNorm := 313, kind := WitnessKind.principal, mult := 2 },
  { p := 317, m := 1, alphaNorm := 317, kind := WitnessKind.principal, mult := 1 },
  { p := 337, m := 1, alphaNorm := 337, kind := WitnessKind.principal, mult := 2 },
  { p := 347, m := 1, alphaNorm := 347, kind := WitnessKind.principal, mult := 1 },
  { p := 353, m := 1, alphaNorm := 353, kind := WitnessKind.principal, mult := 1 },
  { p := 359, m := 1, alphaNorm := 359, kind := WitnessKind.principal, mult := 1 },
  { p := 367, m := 1, alphaNorm := 367, kind := WitnessKind.principal, mult := 1 },
  { p := 373, m := 1, alphaNorm := 373, kind := WitnessKind.principal, mult := 1 },
  { p := 379, m := 1, alphaNorm := 379, kind := WitnessKind.principal, mult := 2 },
  { p := 401, m := 1, alphaNorm := 401, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk1 : List BDDFWitness :=
[
  { p := 409, m := 1, alphaNorm := 409, kind := WitnessKind.principal, mult := 1 },
  { p := 421, m := 1, alphaNorm := 421, kind := WitnessKind.principal, mult := 3 },
  { p := 431, m := 1, alphaNorm := 431, kind := WitnessKind.principal, mult := 1 },
  { p := 433, m := 1, alphaNorm := 433, kind := WitnessKind.principal, mult := 3 },
  { p := 439, m := 1, alphaNorm := 439, kind := WitnessKind.principal, mult := 1 },
  { p := 443, m := 1, alphaNorm := 443, kind := WitnessKind.principal, mult := 1 },
  { p := 449, m := 1, alphaNorm := 449, kind := WitnessKind.principal, mult := 1 },
  { p := 463, m := 1, alphaNorm := 463, kind := WitnessKind.principal, mult := 4 },
  { p := 467, m := 1, alphaNorm := 467, kind := WitnessKind.principal, mult := 1 },
  { p := 479, m := 1, alphaNorm := 479, kind := WitnessKind.principal, mult := 1 },
  { p := 487, m := 1, alphaNorm := 487, kind := WitnessKind.principal, mult := 2 },
  { p := 499, m := 1, alphaNorm := 499, kind := WitnessKind.principal, mult := 2 },
  { p := 503, m := 1, alphaNorm := 503, kind := WitnessKind.principal, mult := 1 },
  { p := 509, m := 1, alphaNorm := 509, kind := WitnessKind.principal, mult := 1 },
  { p := 521, m := 1, alphaNorm := 521, kind := WitnessKind.principal, mult := 1 },
  { p := 523, m := 1, alphaNorm := 523, kind := WitnessKind.principal, mult := 1 },
  { p := 541, m := 1, alphaNorm := 541, kind := WitnessKind.principal, mult := 3 },
  { p := 557, m := 1, alphaNorm := 557, kind := WitnessKind.principal, mult := 2 },
  { p := 563, m := 1, alphaNorm := 563, kind := WitnessKind.principal, mult := 1 },
  { p := 569, m := 1, alphaNorm := 569, kind := WitnessKind.principal, mult := 3 },
  { p := 571, m := 1, alphaNorm := 571, kind := WitnessKind.principal, mult := 2 },
  { p := 587, m := 1, alphaNorm := 587, kind := WitnessKind.principal, mult := 3 },
  { p := 593, m := 1, alphaNorm := 593, kind := WitnessKind.principal, mult := 2 },
  { p := 599, m := 1, alphaNorm := 599, kind := WitnessKind.principal, mult := 1 },
  { p := 607, m := 1, alphaNorm := 607, kind := WitnessKind.principal, mult := 1 },
  { p := 631, m := 1, alphaNorm := 631, kind := WitnessKind.principal, mult := 1 },
  { p := 641, m := 1, alphaNorm := 641, kind := WitnessKind.principal, mult := 3 },
  { p := 643, m := 1, alphaNorm := 643, kind := WitnessKind.principal, mult := 6 },
  { p := 647, m := 1, alphaNorm := 647, kind := WitnessKind.principal, mult := 3 },
  { p := 653, m := 1, alphaNorm := 653, kind := WitnessKind.principal, mult := 1 },
  { p := 659, m := 1, alphaNorm := 659, kind := WitnessKind.principal, mult := 1 },
  { p := 673, m := 1, alphaNorm := 673, kind := WitnessKind.principal, mult := 1 },
  { p := 683, m := 1, alphaNorm := 683, kind := WitnessKind.principal, mult := 4 },
  { p := 709, m := 1, alphaNorm := 709, kind := WitnessKind.principal, mult := 1 },
  { p := 719, m := 1, alphaNorm := 719, kind := WitnessKind.principal, mult := 2 },
  { p := 727, m := 1, alphaNorm := 727, kind := WitnessKind.principal, mult := 1 },
  { p := 743, m := 1, alphaNorm := 743, kind := WitnessKind.principal, mult := 2 },
  { p := 751, m := 1, alphaNorm := 751, kind := WitnessKind.principal, mult := 1 },
  { p := 757, m := 1, alphaNorm := 757, kind := WitnessKind.principal, mult := 1 },
  { p := 769, m := 1, alphaNorm := 769, kind := WitnessKind.principal, mult := 1 },
  { p := 797, m := 1, alphaNorm := 797, kind := WitnessKind.principal, mult := 2 },
  { p := 809, m := 1, alphaNorm := 809, kind := WitnessKind.principal, mult := 1 },
  { p := 811, m := 1, alphaNorm := 811, kind := WitnessKind.principal, mult := 1 },
  { p := 827, m := 1, alphaNorm := 827, kind := WitnessKind.principal, mult := 3 },
  { p := 839, m := 1, alphaNorm := 839, kind := WitnessKind.principal, mult := 3 },
  { p := 853, m := 1, alphaNorm := 853, kind := WitnessKind.principal, mult := 1 },
  { p := 857, m := 1, alphaNorm := 857, kind := WitnessKind.principal, mult := 1 },
  { p := 859, m := 1, alphaNorm := 859, kind := WitnessKind.principal, mult := 1 },
  { p := 877, m := 1, alphaNorm := 877, kind := WitnessKind.principal, mult := 1 },
  { p := 911, m := 1, alphaNorm := 911, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk2 : List BDDFWitness :=
[
  { p := 919, m := 1, alphaNorm := 919, kind := WitnessKind.principal, mult := 2 },
  { p := 941, m := 1, alphaNorm := 941, kind := WitnessKind.principal, mult := 2 },
  { p := 947, m := 1, alphaNorm := 947, kind := WitnessKind.principal, mult := 1 },
  { p := 953, m := 1, alphaNorm := 953, kind := WitnessKind.principal, mult := 1 },
  { p := 967, m := 1, alphaNorm := 967, kind := WitnessKind.principal, mult := 2 },
  { p := 977, m := 1, alphaNorm := 977, kind := WitnessKind.principal, mult := 1 },
  { p := 983, m := 1, alphaNorm := 983, kind := WitnessKind.principal, mult := 2 },
  { p := 991, m := 1, alphaNorm := 991, kind := WitnessKind.principal, mult := 1 },
  { p := 997, m := 1, alphaNorm := 997, kind := WitnessKind.principal, mult := 3 },
  { p := 1013, m := 1, alphaNorm := 1013, kind := WitnessKind.principal, mult := 3 },
  { p := 1019, m := 1, alphaNorm := 1019, kind := WitnessKind.principal, mult := 1 },
  { p := 1021, m := 1, alphaNorm := 1021, kind := WitnessKind.principal, mult := 3 },
  { p := 1031, m := 1, alphaNorm := 1031, kind := WitnessKind.principal, mult := 1 },
  { p := 1033, m := 1, alphaNorm := 1033, kind := WitnessKind.principal, mult := 2 },
  { p := 1039, m := 1, alphaNorm := 1039, kind := WitnessKind.principal, mult := 2 },
  { p := 1049, m := 1, alphaNorm := 1049, kind := WitnessKind.principal, mult := 2 },
  { p := 1051, m := 1, alphaNorm := 1051, kind := WitnessKind.principal, mult := 1 },
  { p := 1061, m := 1, alphaNorm := 1061, kind := WitnessKind.principal, mult := 1 },
  { p := 1063, m := 1, alphaNorm := 1063, kind := WitnessKind.principal, mult := 1 },
  { p := 1069, m := 1, alphaNorm := 1069, kind := WitnessKind.principal, mult := 1 },
  { p := 1087, m := 1, alphaNorm := 1087, kind := WitnessKind.principal, mult := 1 },
  { p := 1093, m := 1, alphaNorm := 1093, kind := WitnessKind.principal, mult := 2 },
  { p := 1097, m := 1, alphaNorm := 1097, kind := WitnessKind.principal, mult := 2 },
  { p := 1109, m := 1, alphaNorm := 1109, kind := WitnessKind.principal, mult := 2 },
  { p := 1123, m := 1, alphaNorm := 1123, kind := WitnessKind.principal, mult := 1 },
  { p := 1151, m := 1, alphaNorm := 1151, kind := WitnessKind.principal, mult := 1 },
  { p := 1153, m := 1, alphaNorm := 1153, kind := WitnessKind.principal, mult := 2 },
  { p := 1163, m := 1, alphaNorm := 1163, kind := WitnessKind.principal, mult := 1 },
  { p := 1171, m := 1, alphaNorm := 1171, kind := WitnessKind.principal, mult := 3 },
  { p := 1181, m := 1, alphaNorm := 1181, kind := WitnessKind.principal, mult := 1 },
  { p := 1187, m := 1, alphaNorm := 1187, kind := WitnessKind.principal, mult := 2 },
  { p := 1201, m := 1, alphaNorm := 1201, kind := WitnessKind.principal, mult := 1 },
  { p := 1231, m := 1, alphaNorm := 1231, kind := WitnessKind.principal, mult := 2 },
  { p := 1237, m := 1, alphaNorm := 1237, kind := WitnessKind.principal, mult := 2 },
  { p := 1279, m := 1, alphaNorm := 1279, kind := WitnessKind.principal, mult := 2 },
  { p := 1283, m := 1, alphaNorm := 1283, kind := WitnessKind.principal, mult := 1 },
  { p := 1289, m := 1, alphaNorm := 1289, kind := WitnessKind.principal, mult := 1 },
  { p := 1291, m := 1, alphaNorm := 1291, kind := WitnessKind.principal, mult := 1 },
  { p := 1297, m := 1, alphaNorm := 1297, kind := WitnessKind.principal, mult := 2 },
  { p := 1301, m := 1, alphaNorm := 1301, kind := WitnessKind.principal, mult := 1 },
  { p := 1303, m := 1, alphaNorm := 1303, kind := WitnessKind.principal, mult := 2 },
  { p := 1307, m := 1, alphaNorm := 1307, kind := WitnessKind.principal, mult := 1 },
  { p := 1321, m := 1, alphaNorm := 1321, kind := WitnessKind.principal, mult := 1 },
  { p := 1361, m := 1, alphaNorm := 1361, kind := WitnessKind.principal, mult := 1 },
  { p := 1367, m := 1, alphaNorm := 1367, kind := WitnessKind.principal, mult := 3 },
  { p := 1373, m := 1, alphaNorm := 1373, kind := WitnessKind.principal, mult := 1 },
  { p := 1381, m := 1, alphaNorm := 1381, kind := WitnessKind.principal, mult := 3 },
  { p := 1399, m := 1, alphaNorm := 1399, kind := WitnessKind.principal, mult := 1 },
  { p := 1409, m := 1, alphaNorm := 1409, kind := WitnessKind.principal, mult := 1 },
  { p := 1427, m := 1, alphaNorm := 1427, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk3 : List BDDFWitness :=
[
  { p := 1429, m := 1, alphaNorm := 1429, kind := WitnessKind.principal, mult := 1 },
  { p := 1433, m := 1, alphaNorm := 1433, kind := WitnessKind.principal, mult := 1 },
  { p := 1447, m := 1, alphaNorm := 1447, kind := WitnessKind.principal, mult := 1 },
  { p := 1453, m := 1, alphaNorm := 1453, kind := WitnessKind.principal, mult := 3 },
  { p := 1459, m := 1, alphaNorm := 1459, kind := WitnessKind.principal, mult := 2 },
  { p := 1471, m := 1, alphaNorm := 1471, kind := WitnessKind.principal, mult := 1 },
  { p := 1481, m := 1, alphaNorm := 1481, kind := WitnessKind.principal, mult := 1 },
  { p := 1483, m := 1, alphaNorm := 1483, kind := WitnessKind.principal, mult := 1 },
  { p := 1489, m := 1, alphaNorm := 1489, kind := WitnessKind.principal, mult := 1 },
  { p := 1493, m := 1, alphaNorm := 1493, kind := WitnessKind.principal, mult := 1 },
  { p := 1499, m := 1, alphaNorm := 1499, kind := WitnessKind.principal, mult := 1 },
  { p := 1553, m := 1, alphaNorm := 1553, kind := WitnessKind.principal, mult := 1 },
  { p := 1583, m := 1, alphaNorm := 1583, kind := WitnessKind.principal, mult := 3 },
  { p := 1597, m := 1, alphaNorm := 1597, kind := WitnessKind.principal, mult := 3 },
  { p := 1601, m := 1, alphaNorm := 1601, kind := WitnessKind.principal, mult := 1 },
  { p := 1607, m := 1, alphaNorm := 1607, kind := WitnessKind.principal, mult := 1 },
  { p := 1609, m := 1, alphaNorm := 1609, kind := WitnessKind.principal, mult := 4 },
  { p := 1613, m := 1, alphaNorm := 1613, kind := WitnessKind.principal, mult := 1 },
  { p := 1619, m := 1, alphaNorm := 1619, kind := WitnessKind.principal, mult := 1 },
  { p := 1627, m := 1, alphaNorm := 1627, kind := WitnessKind.principal, mult := 2 },
  { p := 1657, m := 1, alphaNorm := 1657, kind := WitnessKind.principal, mult := 1 },
  { p := 1663, m := 1, alphaNorm := 1663, kind := WitnessKind.principal, mult := 1 },
  { p := 1667, m := 1, alphaNorm := 1667, kind := WitnessKind.principal, mult := 1 },
  { p := 1669, m := 1, alphaNorm := 1669, kind := WitnessKind.principal, mult := 1 },
  { p := 1693, m := 1, alphaNorm := 1693, kind := WitnessKind.principal, mult := 1 },
  { p := 1697, m := 1, alphaNorm := 1697, kind := WitnessKind.principal, mult := 1 },
  { p := 1699, m := 1, alphaNorm := 1699, kind := WitnessKind.principal, mult := 1 },
  { p := 1709, m := 1, alphaNorm := 1709, kind := WitnessKind.principal, mult := 3 },
  { p := 1721, m := 1, alphaNorm := 1721, kind := WitnessKind.principal, mult := 1 },
  { p := 1723, m := 1, alphaNorm := 1723, kind := WitnessKind.principal, mult := 1 },
  { p := 1733, m := 1, alphaNorm := 1733, kind := WitnessKind.principal, mult := 2 },
  { p := 1741, m := 1, alphaNorm := 1741, kind := WitnessKind.principal, mult := 1 },
  { p := 1747, m := 1, alphaNorm := 1747, kind := WitnessKind.principal, mult := 1 },
  { p := 1753, m := 1, alphaNorm := 1753, kind := WitnessKind.principal, mult := 3 },
  { p := 1789, m := 1, alphaNorm := 1789, kind := WitnessKind.principal, mult := 1 },
  { p := 1823, m := 1, alphaNorm := 1823, kind := WitnessKind.principal, mult := 1 },
  { p := 1831, m := 1, alphaNorm := 1831, kind := WitnessKind.principal, mult := 2 },
  { p := 1847, m := 1, alphaNorm := 1847, kind := WitnessKind.principal, mult := 1 },
  { p := 1861, m := 1, alphaNorm := 1861, kind := WitnessKind.principal, mult := 1 },
  { p := 1867, m := 1, alphaNorm := 1867, kind := WitnessKind.principal, mult := 4 },
  { p := 1871, m := 1, alphaNorm := 1871, kind := WitnessKind.principal, mult := 1 },
  { p := 1873, m := 1, alphaNorm := 1873, kind := WitnessKind.principal, mult := 2 },
  { p := 1877, m := 1, alphaNorm := 1877, kind := WitnessKind.principal, mult := 1 },
  { p := 1901, m := 1, alphaNorm := 1901, kind := WitnessKind.principal, mult := 3 },
  { p := 1907, m := 1, alphaNorm := 1907, kind := WitnessKind.principal, mult := 2 },
  { p := 1913, m := 1, alphaNorm := 1913, kind := WitnessKind.principal, mult := 2 },
  { p := 1931, m := 1, alphaNorm := 1931, kind := WitnessKind.principal, mult := 1 },
  { p := 1951, m := 1, alphaNorm := 1951, kind := WitnessKind.principal, mult := 2 },
  { p := 1973, m := 1, alphaNorm := 1973, kind := WitnessKind.principal, mult := 1 },
  { p := 1979, m := 1, alphaNorm := 1979, kind := WitnessKind.principal, mult := 4 }
]

def witnessesChunk4 : List BDDFWitness :=
[
  { p := 1987, m := 1, alphaNorm := 1987, kind := WitnessKind.principal, mult := 2 },
  { p := 1993, m := 1, alphaNorm := 1993, kind := WitnessKind.principal, mult := 4 },
  { p := 1997, m := 1, alphaNorm := 1997, kind := WitnessKind.principal, mult := 2 },
  { p := 1999, m := 1, alphaNorm := 1999, kind := WitnessKind.principal, mult := 2 },
  { p := 2011, m := 1, alphaNorm := 2011, kind := WitnessKind.principal, mult := 1 },
  { p := 2027, m := 1, alphaNorm := 2027, kind := WitnessKind.principal, mult := 2 },
  { p := 2029, m := 1, alphaNorm := 2029, kind := WitnessKind.principal, mult := 1 },
  { p := 2039, m := 1, alphaNorm := 2039, kind := WitnessKind.principal, mult := 1 },
  { p := 2053, m := 1, alphaNorm := 2053, kind := WitnessKind.principal, mult := 1 },
  { p := 2063, m := 1, alphaNorm := 2063, kind := WitnessKind.principal, mult := 1 },
  { p := 2069, m := 1, alphaNorm := 2069, kind := WitnessKind.principal, mult := 1 },
  { p := 2081, m := 1, alphaNorm := 2081, kind := WitnessKind.principal, mult := 1 },
  { p := 2099, m := 1, alphaNorm := 2099, kind := WitnessKind.principal, mult := 1 },
  { p := 2129, m := 1, alphaNorm := 2129, kind := WitnessKind.principal, mult := 1 },
  { p := 2137, m := 1, alphaNorm := 2137, kind := WitnessKind.principal, mult := 1 },
  { p := 2153, m := 1, alphaNorm := 2153, kind := WitnessKind.principal, mult := 1 },
  { p := 2161, m := 1, alphaNorm := 2161, kind := WitnessKind.principal, mult := 1 },
  { p := 2179, m := 1, alphaNorm := 2179, kind := WitnessKind.principal, mult := 1 },
  { p := 2203, m := 1, alphaNorm := 2203, kind := WitnessKind.principal, mult := 1 },
  { p := 2207, m := 1, alphaNorm := 2207, kind := WitnessKind.principal, mult := 4 },
  { p := 2213, m := 1, alphaNorm := 2213, kind := WitnessKind.principal, mult := 1 },
  { p := 2239, m := 1, alphaNorm := 2239, kind := WitnessKind.principal, mult := 1 },
  { p := 2267, m := 1, alphaNorm := 2267, kind := WitnessKind.principal, mult := 1 },
  { p := 2287, m := 1, alphaNorm := 2287, kind := WitnessKind.principal, mult := 1 },
  { p := 2293, m := 1, alphaNorm := 2293, kind := WitnessKind.principal, mult := 2 },
  { p := 2297, m := 1, alphaNorm := 2297, kind := WitnessKind.principal, mult := 3 },
  { p := 2309, m := 1, alphaNorm := 2309, kind := WitnessKind.principal, mult := 1 },
  { p := 2333, m := 1, alphaNorm := 2333, kind := WitnessKind.principal, mult := 1 },
  { p := 2339, m := 1, alphaNorm := 2339, kind := WitnessKind.principal, mult := 1 },
  { p := 2341, m := 1, alphaNorm := 2341, kind := WitnessKind.principal, mult := 1 },
  { p := 2347, m := 1, alphaNorm := 2347, kind := WitnessKind.principal, mult := 1 },
  { p := 2351, m := 1, alphaNorm := 2351, kind := WitnessKind.principal, mult := 1 },
  { p := 2357, m := 1, alphaNorm := 2357, kind := WitnessKind.principal, mult := 1 },
  { p := 2371, m := 1, alphaNorm := 2371, kind := WitnessKind.principal, mult := 1 },
  { p := 2377, m := 1, alphaNorm := 2377, kind := WitnessKind.principal, mult := 2 },
  { p := 2381, m := 1, alphaNorm := 2381, kind := WitnessKind.principal, mult := 1 },
  { p := 2383, m := 1, alphaNorm := 2383, kind := WitnessKind.principal, mult := 1 },
  { p := 2389, m := 1, alphaNorm := 2389, kind := WitnessKind.principal, mult := 1 },
  { p := 2399, m := 1, alphaNorm := 2399, kind := WitnessKind.principal, mult := 1 },
  { p := 2411, m := 1, alphaNorm := 2411, kind := WitnessKind.principal, mult := 1 },
  { p := 2417, m := 1, alphaNorm := 2417, kind := WitnessKind.principal, mult := 1 },
  { p := 2437, m := 1, alphaNorm := 2437, kind := WitnessKind.principal, mult := 2 },
  { p := 2459, m := 1, alphaNorm := 2459, kind := WitnessKind.principal, mult := 1 },
  { p := 2473, m := 1, alphaNorm := 2473, kind := WitnessKind.principal, mult := 1 },
  { p := 2477, m := 1, alphaNorm := 2477, kind := WitnessKind.principal, mult := 1 },
  { p := 2503, m := 1, alphaNorm := 2503, kind := WitnessKind.principal, mult := 1 },
  { p := 2521, m := 1, alphaNorm := 2521, kind := WitnessKind.principal, mult := 1 },
  { p := 2531, m := 1, alphaNorm := 2531, kind := WitnessKind.principal, mult := 2 },
  { p := 2543, m := 1, alphaNorm := 2543, kind := WitnessKind.principal, mult := 1 },
  { p := 2551, m := 1, alphaNorm := 2551, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk5 : List BDDFWitness :=
[
  { p := 2557, m := 1, alphaNorm := 2557, kind := WitnessKind.principal, mult := 1 },
  { p := 2591, m := 1, alphaNorm := 2591, kind := WitnessKind.principal, mult := 1 },
  { p := 2593, m := 1, alphaNorm := 2593, kind := WitnessKind.principal, mult := 1 },
  { p := 2609, m := 1, alphaNorm := 2609, kind := WitnessKind.principal, mult := 1 },
  { p := 2621, m := 1, alphaNorm := 2621, kind := WitnessKind.principal, mult := 1 },
  { p := 2647, m := 1, alphaNorm := 2647, kind := WitnessKind.principal, mult := 3 },
  { p := 2659, m := 1, alphaNorm := 2659, kind := WitnessKind.principal, mult := 1 },
  { p := 2663, m := 1, alphaNorm := 2663, kind := WitnessKind.principal, mult := 5 },
  { p := 2671, m := 1, alphaNorm := 2671, kind := WitnessKind.principal, mult := 2 },
  { p := 2683, m := 1, alphaNorm := 2683, kind := WitnessKind.principal, mult := 1 },
  { p := 2687, m := 1, alphaNorm := 2687, kind := WitnessKind.principal, mult := 1 },
  { p := 2689, m := 1, alphaNorm := 2689, kind := WitnessKind.principal, mult := 1 },
  { p := 2707, m := 1, alphaNorm := 2707, kind := WitnessKind.principal, mult := 2 },
  { p := 2711, m := 1, alphaNorm := 2711, kind := WitnessKind.principal, mult := 1 },
  { p := 2713, m := 1, alphaNorm := 2713, kind := WitnessKind.principal, mult := 1 },
  { p := 2719, m := 1, alphaNorm := 2719, kind := WitnessKind.principal, mult := 2 },
  { p := 2729, m := 1, alphaNorm := 2729, kind := WitnessKind.principal, mult := 1 },
  { p := 2753, m := 1, alphaNorm := 2753, kind := WitnessKind.principal, mult := 1 },
  { p := 2767, m := 1, alphaNorm := 2767, kind := WitnessKind.principal, mult := 1 },
  { p := 2789, m := 1, alphaNorm := 2789, kind := WitnessKind.principal, mult := 2 },
  { p := 2801, m := 1, alphaNorm := 2801, kind := WitnessKind.principal, mult := 3 },
  { p := 2803, m := 1, alphaNorm := 2803, kind := WitnessKind.principal, mult := 1 },
  { p := 2837, m := 1, alphaNorm := 2837, kind := WitnessKind.principal, mult := 1 },
  { p := 2843, m := 1, alphaNorm := 2843, kind := WitnessKind.principal, mult := 1 },
  { p := 2851, m := 1, alphaNorm := 2851, kind := WitnessKind.principal, mult := 1 },
  { p := 2857, m := 1, alphaNorm := 2857, kind := WitnessKind.principal, mult := 2 },
  { p := 2861, m := 1, alphaNorm := 2861, kind := WitnessKind.principal, mult := 1 },
  { p := 2897, m := 1, alphaNorm := 2897, kind := WitnessKind.principal, mult := 2 },
  { p := 2903, m := 1, alphaNorm := 2903, kind := WitnessKind.principal, mult := 1 },
  { p := 2927, m := 1, alphaNorm := 2927, kind := WitnessKind.principal, mult := 2 },
  { p := 2957, m := 1, alphaNorm := 2957, kind := WitnessKind.principal, mult := 2 },
  { p := 2963, m := 1, alphaNorm := 2963, kind := WitnessKind.principal, mult := 3 },
  { p := 2971, m := 1, alphaNorm := 2971, kind := WitnessKind.principal, mult := 1 },
  { p := 3037, m := 1, alphaNorm := 3037, kind := WitnessKind.principal, mult := 1 },
  { p := 3041, m := 1, alphaNorm := 3041, kind := WitnessKind.principal, mult := 2 },
  { p := 3061, m := 1, alphaNorm := 3061, kind := WitnessKind.principal, mult := 2 },
  { p := 3083, m := 1, alphaNorm := 3083, kind := WitnessKind.principal, mult := 1 },
  { p := 3119, m := 1, alphaNorm := 3119, kind := WitnessKind.principal, mult := 1 },
  { p := 3121, m := 1, alphaNorm := 3121, kind := WitnessKind.principal, mult := 2 },
  { p := 3137, m := 1, alphaNorm := 3137, kind := WitnessKind.principal, mult := 2 },
  { p := 3163, m := 1, alphaNorm := 3163, kind := WitnessKind.principal, mult := 2 },
  { p := 3181, m := 1, alphaNorm := 3181, kind := WitnessKind.principal, mult := 2 },
  { p := 3187, m := 1, alphaNorm := 3187, kind := WitnessKind.principal, mult := 3 },
  { p := 3203, m := 1, alphaNorm := 3203, kind := WitnessKind.principal, mult := 2 },
  { p := 3209, m := 1, alphaNorm := 3209, kind := WitnessKind.principal, mult := 2 },
  { p := 3229, m := 1, alphaNorm := 3229, kind := WitnessKind.principal, mult := 1 },
  { p := 3253, m := 1, alphaNorm := 3253, kind := WitnessKind.principal, mult := 1 },
  { p := 3271, m := 1, alphaNorm := 3271, kind := WitnessKind.principal, mult := 1 },
  { p := 3299, m := 1, alphaNorm := 3299, kind := WitnessKind.principal, mult := 3 },
  { p := 3307, m := 1, alphaNorm := 3307, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk6 : List BDDFWitness :=
[
  { p := 3323, m := 1, alphaNorm := 3323, kind := WitnessKind.principal, mult := 1 },
  { p := 3329, m := 1, alphaNorm := 3329, kind := WitnessKind.principal, mult := 3 },
  { p := 3331, m := 1, alphaNorm := 3331, kind := WitnessKind.principal, mult := 2 },
  { p := 3343, m := 1, alphaNorm := 3343, kind := WitnessKind.principal, mult := 1 },
  { p := 3347, m := 1, alphaNorm := 3347, kind := WitnessKind.principal, mult := 3 },
  { p := 3359, m := 1, alphaNorm := 3359, kind := WitnessKind.principal, mult := 1 },
  { p := 3373, m := 1, alphaNorm := 3373, kind := WitnessKind.principal, mult := 4 },
  { p := 3389, m := 1, alphaNorm := 3389, kind := WitnessKind.principal, mult := 2 },
  { p := 3391, m := 1, alphaNorm := 3391, kind := WitnessKind.principal, mult := 1 },
  { p := 3407, m := 1, alphaNorm := 3407, kind := WitnessKind.principal, mult := 1 },
  { p := 3413, m := 1, alphaNorm := 3413, kind := WitnessKind.principal, mult := 1 },
  { p := 3449, m := 1, alphaNorm := 3449, kind := WitnessKind.principal, mult := 1 },
  { p := 3457, m := 1, alphaNorm := 3457, kind := WitnessKind.principal, mult := 1 },
  { p := 3467, m := 1, alphaNorm := 3467, kind := WitnessKind.principal, mult := 1 },
  { p := 3491, m := 1, alphaNorm := 3491, kind := WitnessKind.principal, mult := 2 },
  { p := 3511, m := 1, alphaNorm := 3511, kind := WitnessKind.principal, mult := 2 },
  { p := 3517, m := 1, alphaNorm := 3517, kind := WitnessKind.principal, mult := 1 },
  { p := 3529, m := 1, alphaNorm := 3529, kind := WitnessKind.principal, mult := 2 },
  { p := 3533, m := 1, alphaNorm := 3533, kind := WitnessKind.principal, mult := 2 },
  { p := 3557, m := 1, alphaNorm := 3557, kind := WitnessKind.principal, mult := 1 },
  { p := 3571, m := 1, alphaNorm := 3571, kind := WitnessKind.principal, mult := 1 },
  { p := 3583, m := 1, alphaNorm := 3583, kind := WitnessKind.principal, mult := 2 },
  { p := 3593, m := 1, alphaNorm := 3593, kind := WitnessKind.principal, mult := 1 },
  { p := 3631, m := 1, alphaNorm := 3631, kind := WitnessKind.principal, mult := 2 },
  { p := 3637, m := 1, alphaNorm := 3637, kind := WitnessKind.principal, mult := 1 },
  { p := 3643, m := 1, alphaNorm := 3643, kind := WitnessKind.principal, mult := 1 },
  { p := 3691, m := 1, alphaNorm := 3691, kind := WitnessKind.principal, mult := 4 },
  { p := 3701, m := 1, alphaNorm := 3701, kind := WitnessKind.principal, mult := 2 },
  { p := 3719, m := 1, alphaNorm := 3719, kind := WitnessKind.principal, mult := 1 },
  { p := 3727, m := 1, alphaNorm := 3727, kind := WitnessKind.principal, mult := 4 },
  { p := 3733, m := 1, alphaNorm := 3733, kind := WitnessKind.principal, mult := 1 },
  { p := 3761, m := 1, alphaNorm := 3761, kind := WitnessKind.principal, mult := 2 },
  { p := 3769, m := 1, alphaNorm := 3769, kind := WitnessKind.principal, mult := 1 },
  { p := 3779, m := 1, alphaNorm := 3779, kind := WitnessKind.principal, mult := 1 },
  { p := 3793, m := 1, alphaNorm := 3793, kind := WitnessKind.principal, mult := 1 },
  { p := 3823, m := 1, alphaNorm := 3823, kind := WitnessKind.principal, mult := 5 },
  { p := 3847, m := 1, alphaNorm := 3847, kind := WitnessKind.principal, mult := 1 },
  { p := 3851, m := 1, alphaNorm := 3851, kind := WitnessKind.principal, mult := 1 },
  { p := 3863, m := 1, alphaNorm := 3863, kind := WitnessKind.principal, mult := 1 },
  { p := 3877, m := 1, alphaNorm := 3877, kind := WitnessKind.principal, mult := 1 },
  { p := 3881, m := 1, alphaNorm := 3881, kind := WitnessKind.principal, mult := 1 },
  { p := 3907, m := 1, alphaNorm := 3907, kind := WitnessKind.principal, mult := 1 },
  { p := 3911, m := 1, alphaNorm := 3911, kind := WitnessKind.principal, mult := 2 },
  { p := 3923, m := 1, alphaNorm := 3923, kind := WitnessKind.principal, mult := 2 },
  { p := 3929, m := 1, alphaNorm := 3929, kind := WitnessKind.principal, mult := 1 },
  { p := 3931, m := 1, alphaNorm := 3931, kind := WitnessKind.principal, mult := 1 },
  { p := 3943, m := 1, alphaNorm := 3943, kind := WitnessKind.principal, mult := 1 },
  { p := 3967, m := 1, alphaNorm := 3967, kind := WitnessKind.principal, mult := 3 },
  { p := 3989, m := 1, alphaNorm := 3989, kind := WitnessKind.principal, mult := 1 },
  { p := 4003, m := 1, alphaNorm := 4003, kind := WitnessKind.principal, mult := 2 }
]

def witnessesChunk7 : List BDDFWitness :=
[
  { p := 4007, m := 1, alphaNorm := 4007, kind := WitnessKind.principal, mult := 1 },
  { p := 4013, m := 1, alphaNorm := 4013, kind := WitnessKind.principal, mult := 1 },
  { p := 4019, m := 1, alphaNorm := 4019, kind := WitnessKind.principal, mult := 1 },
  { p := 4021, m := 1, alphaNorm := 4021, kind := WitnessKind.principal, mult := 2 },
  { p := 4027, m := 1, alphaNorm := 4027, kind := WitnessKind.principal, mult := 3 },
  { p := 4051, m := 1, alphaNorm := 4051, kind := WitnessKind.principal, mult := 2 },
  { p := 4057, m := 1, alphaNorm := 4057, kind := WitnessKind.principal, mult := 1 },
  { p := 4073, m := 1, alphaNorm := 4073, kind := WitnessKind.principal, mult := 1 },
  { p := 4079, m := 1, alphaNorm := 4079, kind := WitnessKind.principal, mult := 1 },
  { p := 4091, m := 1, alphaNorm := 4091, kind := WitnessKind.principal, mult := 3 },
  { p := 4093, m := 1, alphaNorm := 4093, kind := WitnessKind.principal, mult := 1 },
  { p := 4111, m := 1, alphaNorm := 4111, kind := WitnessKind.principal, mult := 1 },
  { p := 4129, m := 1, alphaNorm := 4129, kind := WitnessKind.principal, mult := 1 },
  { p := 4139, m := 1, alphaNorm := 4139, kind := WitnessKind.principal, mult := 2 },
  { p := 4153, m := 1, alphaNorm := 4153, kind := WitnessKind.principal, mult := 2 },
  { p := 4157, m := 1, alphaNorm := 4157, kind := WitnessKind.principal, mult := 2 },
  { p := 4159, m := 1, alphaNorm := 4159, kind := WitnessKind.principal, mult := 1 },
  { p := 4201, m := 1, alphaNorm := 4201, kind := WitnessKind.principal, mult := 1 },
  { p := 4211, m := 1, alphaNorm := 4211, kind := WitnessKind.principal, mult := 2 },
  { p := 4229, m := 1, alphaNorm := 4229, kind := WitnessKind.principal, mult := 1 },
  { p := 4241, m := 1, alphaNorm := 4241, kind := WitnessKind.principal, mult := 1 },
  { p := 4243, m := 1, alphaNorm := 4243, kind := WitnessKind.principal, mult := 2 },
  { p := 4253, m := 1, alphaNorm := 4253, kind := WitnessKind.principal, mult := 2 },
  { p := 4259, m := 1, alphaNorm := 4259, kind := WitnessKind.principal, mult := 1 },
  { p := 4261, m := 1, alphaNorm := 4261, kind := WitnessKind.principal, mult := 1 },
  { p := 4271, m := 1, alphaNorm := 4271, kind := WitnessKind.principal, mult := 1 },
  { p := 4273, m := 1, alphaNorm := 4273, kind := WitnessKind.principal, mult := 2 },
  { p := 4283, m := 1, alphaNorm := 4283, kind := WitnessKind.principal, mult := 3 },
  { p := 4297, m := 1, alphaNorm := 4297, kind := WitnessKind.principal, mult := 1 },
  { p := 4337, m := 1, alphaNorm := 4337, kind := WitnessKind.principal, mult := 1 },
  { p := 4339, m := 1, alphaNorm := 4339, kind := WitnessKind.principal, mult := 1 },
  { p := 4357, m := 1, alphaNorm := 4357, kind := WitnessKind.principal, mult := 2 },
  { p := 4373, m := 1, alphaNorm := 4373, kind := WitnessKind.principal, mult := 2 },
  { p := 4391, m := 1, alphaNorm := 4391, kind := WitnessKind.principal, mult := 1 },
  { p := 4397, m := 1, alphaNorm := 4397, kind := WitnessKind.principal, mult := 1 },
  { p := 4409, m := 1, alphaNorm := 4409, kind := WitnessKind.principal, mult := 1 },
  { p := 4421, m := 1, alphaNorm := 4421, kind := WitnessKind.principal, mult := 1 },
  { p := 4423, m := 1, alphaNorm := 4423, kind := WitnessKind.principal, mult := 1 },
  { p := 4441, m := 1, alphaNorm := 4441, kind := WitnessKind.principal, mult := 1 },
  { p := 4451, m := 1, alphaNorm := 4451, kind := WitnessKind.principal, mult := 1 },
  { p := 4481, m := 1, alphaNorm := 4481, kind := WitnessKind.principal, mult := 1 },
  { p := 4483, m := 1, alphaNorm := 4483, kind := WitnessKind.principal, mult := 5 },
  { p := 4507, m := 1, alphaNorm := 4507, kind := WitnessKind.principal, mult := 1 },
  { p := 4513, m := 1, alphaNorm := 4513, kind := WitnessKind.principal, mult := 2 },
  { p := 4517, m := 1, alphaNorm := 4517, kind := WitnessKind.principal, mult := 3 },
  { p := 4547, m := 1, alphaNorm := 4547, kind := WitnessKind.principal, mult := 1 },
  { p := 4561, m := 1, alphaNorm := 4561, kind := WitnessKind.principal, mult := 2 },
  { p := 4567, m := 1, alphaNorm := 4567, kind := WitnessKind.principal, mult := 1 },
  { p := 4591, m := 1, alphaNorm := 4591, kind := WitnessKind.principal, mult := 3 },
  { p := 4597, m := 1, alphaNorm := 4597, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk8 : List BDDFWitness :=
[
  { p := 4603, m := 1, alphaNorm := 4603, kind := WitnessKind.principal, mult := 1 },
  { p := 4639, m := 1, alphaNorm := 4639, kind := WitnessKind.principal, mult := 2 },
  { p := 4649, m := 1, alphaNorm := 4649, kind := WitnessKind.principal, mult := 2 },
  { p := 4663, m := 1, alphaNorm := 4663, kind := WitnessKind.principal, mult := 2 },
  { p := 4673, m := 1, alphaNorm := 4673, kind := WitnessKind.principal, mult := 1 },
  { p := 4679, m := 1, alphaNorm := 4679, kind := WitnessKind.principal, mult := 1 },
  { p := 4691, m := 1, alphaNorm := 4691, kind := WitnessKind.principal, mult := 1 },
  { p := 4703, m := 1, alphaNorm := 4703, kind := WitnessKind.principal, mult := 3 },
  { p := 4729, m := 1, alphaNorm := 4729, kind := WitnessKind.principal, mult := 2 },
  { p := 4733, m := 1, alphaNorm := 4733, kind := WitnessKind.principal, mult := 1 },
  { p := 4783, m := 1, alphaNorm := 4783, kind := WitnessKind.principal, mult := 2 },
  { p := 4789, m := 1, alphaNorm := 4789, kind := WitnessKind.principal, mult := 1 },
  { p := 4793, m := 1, alphaNorm := 4793, kind := WitnessKind.principal, mult := 3 },
  { p := 4813, m := 1, alphaNorm := 4813, kind := WitnessKind.principal, mult := 2 },
  { p := 4817, m := 1, alphaNorm := 4817, kind := WitnessKind.principal, mult := 2 },
  { p := 4831, m := 1, alphaNorm := 4831, kind := WitnessKind.principal, mult := 3 },
  { p := 4871, m := 1, alphaNorm := 4871, kind := WitnessKind.principal, mult := 1 },
  { p := 4877, m := 1, alphaNorm := 4877, kind := WitnessKind.principal, mult := 2 },
  { p := 4889, m := 1, alphaNorm := 4889, kind := WitnessKind.principal, mult := 1 },
  { p := 4909, m := 1, alphaNorm := 4909, kind := WitnessKind.principal, mult := 2 },
  { p := 4919, m := 1, alphaNorm := 4919, kind := WitnessKind.principal, mult := 3 },
  { p := 4931, m := 1, alphaNorm := 4931, kind := WitnessKind.principal, mult := 2 },
  { p := 4933, m := 1, alphaNorm := 4933, kind := WitnessKind.principal, mult := 1 },
  { p := 4943, m := 1, alphaNorm := 4943, kind := WitnessKind.principal, mult := 1 },
  { p := 4957, m := 1, alphaNorm := 4957, kind := WitnessKind.principal, mult := 3 },
  { p := 4967, m := 1, alphaNorm := 4967, kind := WitnessKind.principal, mult := 1 },
  { p := 4969, m := 1, alphaNorm := 4969, kind := WitnessKind.principal, mult := 1 },
  { p := 4973, m := 1, alphaNorm := 4973, kind := WitnessKind.principal, mult := 2 },
  { p := 4987, m := 1, alphaNorm := 4987, kind := WitnessKind.principal, mult := 2 },
  { p := 4999, m := 1, alphaNorm := 4999, kind := WitnessKind.principal, mult := 1 },
  { p := 5003, m := 1, alphaNorm := 5003, kind := WitnessKind.principal, mult := 1 },
  { p := 5009, m := 1, alphaNorm := 5009, kind := WitnessKind.principal, mult := 3 },
  { p := 5021, m := 1, alphaNorm := 5021, kind := WitnessKind.principal, mult := 1 },
  { p := 5039, m := 1, alphaNorm := 5039, kind := WitnessKind.principal, mult := 2 },
  { p := 5059, m := 1, alphaNorm := 5059, kind := WitnessKind.principal, mult := 1 },
  { p := 5099, m := 1, alphaNorm := 5099, kind := WitnessKind.principal, mult := 3 },
  { p := 5101, m := 1, alphaNorm := 5101, kind := WitnessKind.principal, mult := 2 },
  { p := 5119, m := 1, alphaNorm := 5119, kind := WitnessKind.principal, mult := 1 },
  { p := 5147, m := 1, alphaNorm := 5147, kind := WitnessKind.principal, mult := 2 },
  { p := 5153, m := 1, alphaNorm := 5153, kind := WitnessKind.principal, mult := 2 },
  { p := 5167, m := 1, alphaNorm := 5167, kind := WitnessKind.principal, mult := 2 },
  { p := 5171, m := 1, alphaNorm := 5171, kind := WitnessKind.principal, mult := 1 },
  { p := 5179, m := 1, alphaNorm := 5179, kind := WitnessKind.principal, mult := 3 },
  { p := 5209, m := 1, alphaNorm := 5209, kind := WitnessKind.principal, mult := 3 },
  { p := 5227, m := 1, alphaNorm := 5227, kind := WitnessKind.principal, mult := 3 },
  { p := 5233, m := 1, alphaNorm := 5233, kind := WitnessKind.principal, mult := 1 },
  { p := 5261, m := 1, alphaNorm := 5261, kind := WitnessKind.principal, mult := 2 },
  { p := 5273, m := 1, alphaNorm := 5273, kind := WitnessKind.principal, mult := 2 },
  { p := 5297, m := 1, alphaNorm := 5297, kind := WitnessKind.principal, mult := 1 },
  { p := 5303, m := 1, alphaNorm := 5303, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk9 : List BDDFWitness :=
[
  { p := 5309, m := 1, alphaNorm := 5309, kind := WitnessKind.principal, mult := 2 },
  { p := 5323, m := 1, alphaNorm := 5323, kind := WitnessKind.principal, mult := 3 },
  { p := 5333, m := 1, alphaNorm := 5333, kind := WitnessKind.principal, mult := 1 },
  { p := 5351, m := 1, alphaNorm := 5351, kind := WitnessKind.principal, mult := 1 },
  { p := 5387, m := 1, alphaNorm := 5387, kind := WitnessKind.principal, mult := 1 },
  { p := 5393, m := 1, alphaNorm := 5393, kind := WitnessKind.principal, mult := 2 },
  { p := 5413, m := 1, alphaNorm := 5413, kind := WitnessKind.principal, mult := 1 },
  { p := 5417, m := 1, alphaNorm := 5417, kind := WitnessKind.principal, mult := 1 },
  { p := 5431, m := 1, alphaNorm := 5431, kind := WitnessKind.principal, mult := 1 },
  { p := 5449, m := 1, alphaNorm := 5449, kind := WitnessKind.principal, mult := 2 },
  { p := 5479, m := 1, alphaNorm := 5479, kind := WitnessKind.principal, mult := 3 },
  { p := 5483, m := 1, alphaNorm := 5483, kind := WitnessKind.principal, mult := 1 },
  { p := 5501, m := 1, alphaNorm := 5501, kind := WitnessKind.principal, mult := 1 },
  { p := 5503, m := 1, alphaNorm := 5503, kind := WitnessKind.principal, mult := 1 },
  { p := 5521, m := 1, alphaNorm := 5521, kind := WitnessKind.principal, mult := 1 },
  { p := 5557, m := 1, alphaNorm := 5557, kind := WitnessKind.principal, mult := 1 },
  { p := 5569, m := 1, alphaNorm := 5569, kind := WitnessKind.principal, mult := 1 },
  { p := 5573, m := 1, alphaNorm := 5573, kind := WitnessKind.principal, mult := 1 },
  { p := 5581, m := 1, alphaNorm := 5581, kind := WitnessKind.principal, mult := 3 },
  { p := 5591, m := 1, alphaNorm := 5591, kind := WitnessKind.principal, mult := 1 },
  { p := 5641, m := 1, alphaNorm := 5641, kind := WitnessKind.principal, mult := 1 },
  { p := 5647, m := 1, alphaNorm := 5647, kind := WitnessKind.principal, mult := 3 },
  { p := 5651, m := 1, alphaNorm := 5651, kind := WitnessKind.principal, mult := 1 },
  { p := 5653, m := 1, alphaNorm := 5653, kind := WitnessKind.principal, mult := 3 },
  { p := 5659, m := 1, alphaNorm := 5659, kind := WitnessKind.principal, mult := 1 },
  { p := 5683, m := 1, alphaNorm := 5683, kind := WitnessKind.principal, mult := 1 },
  { p := 5689, m := 1, alphaNorm := 5689, kind := WitnessKind.principal, mult := 1 },
  { p := 5701, m := 1, alphaNorm := 5701, kind := WitnessKind.principal, mult := 1 },
  { p := 5717, m := 1, alphaNorm := 5717, kind := WitnessKind.principal, mult := 1 },
  { p := 5737, m := 1, alphaNorm := 5737, kind := WitnessKind.principal, mult := 3 },
  { p := 5743, m := 1, alphaNorm := 5743, kind := WitnessKind.principal, mult := 1 },
  { p := 5749, m := 1, alphaNorm := 5749, kind := WitnessKind.principal, mult := 1 },
  { p := 5783, m := 1, alphaNorm := 5783, kind := WitnessKind.principal, mult := 1 },
  { p := 5791, m := 1, alphaNorm := 5791, kind := WitnessKind.principal, mult := 2 },
  { p := 5801, m := 1, alphaNorm := 5801, kind := WitnessKind.principal, mult := 2 },
  { p := 5807, m := 1, alphaNorm := 5807, kind := WitnessKind.principal, mult := 1 },
  { p := 5827, m := 1, alphaNorm := 5827, kind := WitnessKind.principal, mult := 3 },
  { p := 5843, m := 1, alphaNorm := 5843, kind := WitnessKind.principal, mult := 1 },
  { p := 5857, m := 1, alphaNorm := 5857, kind := WitnessKind.principal, mult := 1 },
  { p := 5867, m := 1, alphaNorm := 5867, kind := WitnessKind.principal, mult := 1 },
  { p := 5879, m := 1, alphaNorm := 5879, kind := WitnessKind.principal, mult := 1 },
  { p := 5881, m := 1, alphaNorm := 5881, kind := WitnessKind.principal, mult := 2 },
  { p := 5897, m := 1, alphaNorm := 5897, kind := WitnessKind.principal, mult := 1 },
  { p := 5923, m := 1, alphaNorm := 5923, kind := WitnessKind.principal, mult := 1 },
  { p := 5927, m := 1, alphaNorm := 5927, kind := WitnessKind.principal, mult := 2 },
  { p := 5953, m := 1, alphaNorm := 5953, kind := WitnessKind.principal, mult := 1 },
  { p := 5981, m := 1, alphaNorm := 5981, kind := WitnessKind.principal, mult := 1 },
  { p := 5987, m := 1, alphaNorm := 5987, kind := WitnessKind.principal, mult := 1 },
  { p := 6011, m := 1, alphaNorm := 6011, kind := WitnessKind.principal, mult := 3 },
  { p := 6029, m := 1, alphaNorm := 6029, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk10 : List BDDFWitness :=
[
  { p := 6037, m := 1, alphaNorm := 6037, kind := WitnessKind.principal, mult := 1 },
  { p := 6043, m := 1, alphaNorm := 6043, kind := WitnessKind.principal, mult := 1 },
  { p := 6053, m := 1, alphaNorm := 6053, kind := WitnessKind.principal, mult := 1 },
  { p := 6073, m := 1, alphaNorm := 6073, kind := WitnessKind.principal, mult := 1 },
  { p := 6079, m := 1, alphaNorm := 6079, kind := WitnessKind.principal, mult := 3 },
  { p := 6089, m := 1, alphaNorm := 6089, kind := WitnessKind.principal, mult := 2 },
  { p := 6091, m := 1, alphaNorm := 6091, kind := WitnessKind.principal, mult := 2 },
  { p := 6101, m := 1, alphaNorm := 6101, kind := WitnessKind.principal, mult := 1 },
  { p := 6113, m := 1, alphaNorm := 6113, kind := WitnessKind.principal, mult := 1 },
  { p := 6131, m := 1, alphaNorm := 6131, kind := WitnessKind.principal, mult := 2 },
  { p := 6151, m := 1, alphaNorm := 6151, kind := WitnessKind.principal, mult := 1 },
  { p := 6163, m := 1, alphaNorm := 6163, kind := WitnessKind.principal, mult := 1 },
  { p := 6197, m := 1, alphaNorm := 6197, kind := WitnessKind.principal, mult := 1 },
  { p := 6199, m := 1, alphaNorm := 6199, kind := WitnessKind.principal, mult := 2 },
  { p := 6203, m := 1, alphaNorm := 6203, kind := WitnessKind.principal, mult := 1 },
  { p := 6211, m := 1, alphaNorm := 6211, kind := WitnessKind.principal, mult := 1 },
  { p := 6217, m := 1, alphaNorm := 6217, kind := WitnessKind.principal, mult := 2 },
  { p := 6221, m := 1, alphaNorm := 6221, kind := WitnessKind.principal, mult := 2 },
  { p := 6247, m := 1, alphaNorm := 6247, kind := WitnessKind.principal, mult := 2 },
  { p := 6257, m := 1, alphaNorm := 6257, kind := WitnessKind.principal, mult := 1 },
  { p := 6263, m := 1, alphaNorm := 6263, kind := WitnessKind.principal, mult := 1 },
  { p := 6269, m := 1, alphaNorm := 6269, kind := WitnessKind.principal, mult := 1 },
  { p := 6271, m := 1, alphaNorm := 6271, kind := WitnessKind.principal, mult := 1 },
  { p := 6287, m := 1, alphaNorm := 6287, kind := WitnessKind.principal, mult := 1 },
  { p := 6299, m := 1, alphaNorm := 6299, kind := WitnessKind.principal, mult := 1 },
  { p := 6301, m := 1, alphaNorm := 6301, kind := WitnessKind.principal, mult := 1 },
  { p := 6317, m := 1, alphaNorm := 6317, kind := WitnessKind.principal, mult := 2 },
  { p := 6329, m := 1, alphaNorm := 6329, kind := WitnessKind.principal, mult := 1 },
  { p := 6337, m := 1, alphaNorm := 6337, kind := WitnessKind.principal, mult := 2 },
  { p := 6343, m := 1, alphaNorm := 6343, kind := WitnessKind.principal, mult := 1 },
  { p := 6367, m := 1, alphaNorm := 6367, kind := WitnessKind.principal, mult := 1 },
  { p := 6373, m := 1, alphaNorm := 6373, kind := WitnessKind.principal, mult := 1 },
  { p := 6397, m := 1, alphaNorm := 6397, kind := WitnessKind.principal, mult := 1 },
  { p := 6421, m := 1, alphaNorm := 6421, kind := WitnessKind.principal, mult := 3 },
  { p := 6427, m := 1, alphaNorm := 6427, kind := WitnessKind.principal, mult := 2 },
  { p := 6449, m := 1, alphaNorm := 6449, kind := WitnessKind.principal, mult := 2 },
  { p := 6481, m := 1, alphaNorm := 6481, kind := WitnessKind.principal, mult := 1 },
  { p := 6491, m := 1, alphaNorm := 6491, kind := WitnessKind.principal, mult := 3 },
  { p := 6521, m := 1, alphaNorm := 6521, kind := WitnessKind.principal, mult := 5 },
  { p := 6551, m := 1, alphaNorm := 6551, kind := WitnessKind.principal, mult := 3 },
  { p := 6569, m := 1, alphaNorm := 6569, kind := WitnessKind.principal, mult := 2 },
  { p := 6571, m := 1, alphaNorm := 6571, kind := WitnessKind.principal, mult := 2 },
  { p := 6577, m := 1, alphaNorm := 6577, kind := WitnessKind.principal, mult := 1 },
  { p := 6581, m := 1, alphaNorm := 6581, kind := WitnessKind.principal, mult := 3 },
  { p := 6607, m := 1, alphaNorm := 6607, kind := WitnessKind.principal, mult := 2 },
  { p := 6637, m := 1, alphaNorm := 6637, kind := WitnessKind.principal, mult := 1 },
  { p := 6659, m := 1, alphaNorm := 6659, kind := WitnessKind.principal, mult := 5 },
  { p := 6673, m := 1, alphaNorm := 6673, kind := WitnessKind.principal, mult := 1 },
  { p := 6679, m := 1, alphaNorm := 6679, kind := WitnessKind.principal, mult := 2 },
  { p := 6689, m := 1, alphaNorm := 6689, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk11 : List BDDFWitness :=
[
  { p := 6703, m := 1, alphaNorm := 6703, kind := WitnessKind.principal, mult := 1 },
  { p := 6709, m := 1, alphaNorm := 6709, kind := WitnessKind.principal, mult := 3 },
  { p := 6719, m := 1, alphaNorm := 6719, kind := WitnessKind.principal, mult := 1 },
  { p := 6737, m := 1, alphaNorm := 6737, kind := WitnessKind.principal, mult := 2 },
  { p := 6761, m := 1, alphaNorm := 6761, kind := WitnessKind.principal, mult := 1 },
  { p := 6779, m := 1, alphaNorm := 6779, kind := WitnessKind.principal, mult := 1 },
  { p := 6781, m := 1, alphaNorm := 6781, kind := WitnessKind.principal, mult := 1 },
  { p := 6791, m := 1, alphaNorm := 6791, kind := WitnessKind.principal, mult := 3 },
  { p := 6793, m := 1, alphaNorm := 6793, kind := WitnessKind.principal, mult := 2 },
  { p := 6823, m := 1, alphaNorm := 6823, kind := WitnessKind.principal, mult := 1 },
  { p := 6841, m := 1, alphaNorm := 6841, kind := WitnessKind.principal, mult := 2 },
  { p := 6857, m := 1, alphaNorm := 6857, kind := WitnessKind.principal, mult := 3 },
  { p := 6871, m := 1, alphaNorm := 6871, kind := WitnessKind.principal, mult := 2 },
  { p := 6907, m := 1, alphaNorm := 6907, kind := WitnessKind.principal, mult := 1 },
  { p := 6911, m := 1, alphaNorm := 6911, kind := WitnessKind.principal, mult := 1 },
  { p := 6947, m := 1, alphaNorm := 6947, kind := WitnessKind.principal, mult := 1 },
  { p := 6949, m := 1, alphaNorm := 6949, kind := WitnessKind.principal, mult := 2 },
  { p := 6959, m := 1, alphaNorm := 6959, kind := WitnessKind.principal, mult := 1 },
  { p := 6961, m := 1, alphaNorm := 6961, kind := WitnessKind.principal, mult := 1 },
  { p := 6967, m := 1, alphaNorm := 6967, kind := WitnessKind.principal, mult := 2 },
  { p := 6971, m := 1, alphaNorm := 6971, kind := WitnessKind.principal, mult := 1 },
  { p := 6977, m := 1, alphaNorm := 6977, kind := WitnessKind.principal, mult := 1 },
  { p := 6983, m := 1, alphaNorm := 6983, kind := WitnessKind.principal, mult := 1 },
  { p := 6991, m := 1, alphaNorm := 6991, kind := WitnessKind.principal, mult := 2 },
  { p := 6997, m := 1, alphaNorm := 6997, kind := WitnessKind.principal, mult := 3 },
  { p := 7001, m := 1, alphaNorm := 7001, kind := WitnessKind.principal, mult := 2 },
  { p := 7019, m := 1, alphaNorm := 7019, kind := WitnessKind.principal, mult := 3 },
  { p := 7039, m := 1, alphaNorm := 7039, kind := WitnessKind.principal, mult := 1 },
  { p := 7043, m := 1, alphaNorm := 7043, kind := WitnessKind.principal, mult := 2 },
  { p := 7057, m := 1, alphaNorm := 7057, kind := WitnessKind.principal, mult := 3 },
  { p := 7069, m := 1, alphaNorm := 7069, kind := WitnessKind.principal, mult := 3 },
  { p := 7079, m := 1, alphaNorm := 7079, kind := WitnessKind.principal, mult := 1 },
  { p := 7103, m := 1, alphaNorm := 7103, kind := WitnessKind.principal, mult := 3 },
  { p := 7109, m := 1, alphaNorm := 7109, kind := WitnessKind.principal, mult := 1 },
  { p := 7121, m := 1, alphaNorm := 7121, kind := WitnessKind.principal, mult := 1 },
  { p := 7127, m := 1, alphaNorm := 7127, kind := WitnessKind.principal, mult := 2 },
  { p := 7129, m := 1, alphaNorm := 7129, kind := WitnessKind.principal, mult := 1 },
  { p := 7159, m := 1, alphaNorm := 7159, kind := WitnessKind.principal, mult := 1 },
  { p := 7177, m := 1, alphaNorm := 7177, kind := WitnessKind.principal, mult := 1 },
  { p := 7187, m := 1, alphaNorm := 7187, kind := WitnessKind.principal, mult := 1 },
  { p := 7193, m := 1, alphaNorm := 7193, kind := WitnessKind.principal, mult := 1 },
  { p := 7207, m := 1, alphaNorm := 7207, kind := WitnessKind.principal, mult := 1 },
  { p := 7219, m := 1, alphaNorm := 7219, kind := WitnessKind.principal, mult := 1 },
  { p := 7229, m := 1, alphaNorm := 7229, kind := WitnessKind.principal, mult := 1 },
  { p := 7243, m := 1, alphaNorm := 7243, kind := WitnessKind.principal, mult := 2 },
  { p := 7247, m := 1, alphaNorm := 7247, kind := WitnessKind.principal, mult := 2 },
  { p := 7253, m := 1, alphaNorm := 7253, kind := WitnessKind.principal, mult := 2 },
  { p := 7283, m := 1, alphaNorm := 7283, kind := WitnessKind.principal, mult := 1 },
  { p := 7297, m := 1, alphaNorm := 7297, kind := WitnessKind.principal, mult := 2 },
  { p := 7309, m := 1, alphaNorm := 7309, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk12 : List BDDFWitness :=
[
  { p := 7321, m := 1, alphaNorm := 7321, kind := WitnessKind.principal, mult := 2 },
  { p := 7333, m := 1, alphaNorm := 7333, kind := WitnessKind.principal, mult := 1 },
  { p := 7349, m := 1, alphaNorm := 7349, kind := WitnessKind.principal, mult := 2 },
  { p := 7351, m := 1, alphaNorm := 7351, kind := WitnessKind.principal, mult := 1 },
  { p := 7369, m := 1, alphaNorm := 7369, kind := WitnessKind.principal, mult := 2 },
  { p := 7411, m := 1, alphaNorm := 7411, kind := WitnessKind.principal, mult := 1 },
  { p := 7433, m := 1, alphaNorm := 7433, kind := WitnessKind.principal, mult := 1 },
  { p := 7459, m := 1, alphaNorm := 7459, kind := WitnessKind.principal, mult := 3 },
  { p := 7477, m := 1, alphaNorm := 7477, kind := WitnessKind.principal, mult := 1 },
  { p := 7481, m := 1, alphaNorm := 7481, kind := WitnessKind.principal, mult := 1 },
  { p := 7489, m := 1, alphaNorm := 7489, kind := WitnessKind.principal, mult := 1 },
  { p := 7499, m := 1, alphaNorm := 7499, kind := WitnessKind.principal, mult := 1 },
  { p := 7517, m := 1, alphaNorm := 7517, kind := WitnessKind.principal, mult := 1 },
  { p := 7541, m := 1, alphaNorm := 7541, kind := WitnessKind.principal, mult := 1 },
  { p := 7547, m := 1, alphaNorm := 7547, kind := WitnessKind.principal, mult := 3 },
  { p := 7559, m := 1, alphaNorm := 7559, kind := WitnessKind.principal, mult := 3 },
  { p := 7573, m := 1, alphaNorm := 7573, kind := WitnessKind.principal, mult := 1 },
  { p := 7577, m := 1, alphaNorm := 7577, kind := WitnessKind.principal, mult := 5 },
  { p := 7583, m := 1, alphaNorm := 7583, kind := WitnessKind.principal, mult := 1 },
  { p := 7589, m := 1, alphaNorm := 7589, kind := WitnessKind.principal, mult := 1 },
  { p := 7591, m := 1, alphaNorm := 7591, kind := WitnessKind.principal, mult := 2 },
  { p := 7603, m := 1, alphaNorm := 7603, kind := WitnessKind.principal, mult := 1 },
  { p := 7607, m := 1, alphaNorm := 7607, kind := WitnessKind.principal, mult := 1 },
  { p := 7621, m := 1, alphaNorm := 7621, kind := WitnessKind.principal, mult := 3 },
  { p := 7639, m := 1, alphaNorm := 7639, kind := WitnessKind.principal, mult := 2 },
  { p := 7649, m := 1, alphaNorm := 7649, kind := WitnessKind.principal, mult := 1 },
  { p := 7681, m := 1, alphaNorm := 7681, kind := WitnessKind.principal, mult := 1 },
  { p := 7687, m := 1, alphaNorm := 7687, kind := WitnessKind.principal, mult := 1 },
  { p := 7699, m := 1, alphaNorm := 7699, kind := WitnessKind.principal, mult := 2 },
  { p := 7703, m := 1, alphaNorm := 7703, kind := WitnessKind.principal, mult := 1 },
  { p := 7727, m := 1, alphaNorm := 7727, kind := WitnessKind.principal, mult := 2 },
  { p := 7757, m := 1, alphaNorm := 7757, kind := WitnessKind.principal, mult := 2 },
  { p := 7793, m := 1, alphaNorm := 7793, kind := WitnessKind.principal, mult := 1 },
  { p := 7829, m := 1, alphaNorm := 7829, kind := WitnessKind.principal, mult := 1 },
  { p := 7841, m := 1, alphaNorm := 7841, kind := WitnessKind.principal, mult := 1 },
  { p := 7853, m := 1, alphaNorm := 7853, kind := WitnessKind.principal, mult := 1 },
  { p := 7867, m := 1, alphaNorm := 7867, kind := WitnessKind.principal, mult := 1 },
  { p := 7873, m := 1, alphaNorm := 7873, kind := WitnessKind.principal, mult := 1 },
  { p := 7879, m := 1, alphaNorm := 7879, kind := WitnessKind.principal, mult := 2 },
  { p := 7883, m := 1, alphaNorm := 7883, kind := WitnessKind.principal, mult := 1 },
  { p := 7919, m := 1, alphaNorm := 7919, kind := WitnessKind.principal, mult := 1 },
  { p := 7927, m := 1, alphaNorm := 7927, kind := WitnessKind.principal, mult := 2 },
  { p := 7949, m := 1, alphaNorm := 7949, kind := WitnessKind.principal, mult := 3 },
  { p := 7963, m := 1, alphaNorm := 7963, kind := WitnessKind.principal, mult := 1 },
  { p := 7993, m := 1, alphaNorm := 7993, kind := WitnessKind.principal, mult := 2 },
  { p := 8011, m := 1, alphaNorm := 8011, kind := WitnessKind.principal, mult := 2 },
  { p := 8017, m := 1, alphaNorm := 8017, kind := WitnessKind.principal, mult := 1 },
  { p := 8039, m := 1, alphaNorm := 8039, kind := WitnessKind.principal, mult := 1 },
  { p := 8053, m := 1, alphaNorm := 8053, kind := WitnessKind.principal, mult := 1 },
  { p := 8059, m := 1, alphaNorm := 8059, kind := WitnessKind.principal, mult := 3 }
]

def witnessesChunk13 : List BDDFWitness :=
[
  { p := 8069, m := 1, alphaNorm := 8069, kind := WitnessKind.principal, mult := 1 },
  { p := 8081, m := 1, alphaNorm := 8081, kind := WitnessKind.principal, mult := 1 },
  { p := 8101, m := 1, alphaNorm := 8101, kind := WitnessKind.principal, mult := 1 },
  { p := 8123, m := 1, alphaNorm := 8123, kind := WitnessKind.principal, mult := 2 },
  { p := 8147, m := 1, alphaNorm := 8147, kind := WitnessKind.principal, mult := 2 },
  { p := 8171, m := 1, alphaNorm := 8171, kind := WitnessKind.principal, mult := 2 },
  { p := 8179, m := 1, alphaNorm := 8179, kind := WitnessKind.principal, mult := 2 },
  { p := 8191, m := 1, alphaNorm := 8191, kind := WitnessKind.principal, mult := 2 },
  { p := 8219, m := 1, alphaNorm := 8219, kind := WitnessKind.principal, mult := 1 },
  { p := 8231, m := 1, alphaNorm := 8231, kind := WitnessKind.principal, mult := 1 },
  { p := 8243, m := 1, alphaNorm := 8243, kind := WitnessKind.principal, mult := 3 },
  { p := 8263, m := 1, alphaNorm := 8263, kind := WitnessKind.principal, mult := 2 },
  { p := 8287, m := 1, alphaNorm := 8287, kind := WitnessKind.principal, mult := 2 },
  { p := 8291, m := 1, alphaNorm := 8291, kind := WitnessKind.principal, mult := 2 },
  { p := 8293, m := 1, alphaNorm := 8293, kind := WitnessKind.principal, mult := 2 },
  { p := 8311, m := 1, alphaNorm := 8311, kind := WitnessKind.principal, mult := 4 },
  { p := 8317, m := 1, alphaNorm := 8317, kind := WitnessKind.principal, mult := 1 },
  { p := 8329, m := 1, alphaNorm := 8329, kind := WitnessKind.principal, mult := 1 },
  { p := 8363, m := 1, alphaNorm := 8363, kind := WitnessKind.principal, mult := 1 },
  { p := 8389, m := 1, alphaNorm := 8389, kind := WitnessKind.principal, mult := 1 },
  { p := 8419, m := 1, alphaNorm := 8419, kind := WitnessKind.principal, mult := 1 },
  { p := 8423, m := 1, alphaNorm := 8423, kind := WitnessKind.principal, mult := 2 },
  { p := 8429, m := 1, alphaNorm := 8429, kind := WitnessKind.principal, mult := 1 },
  { p := 8443, m := 1, alphaNorm := 8443, kind := WitnessKind.principal, mult := 1 },
  { p := 8447, m := 1, alphaNorm := 8447, kind := WitnessKind.principal, mult := 2 },
  { p := 8461, m := 1, alphaNorm := 8461, kind := WitnessKind.principal, mult := 2 },
  { p := 8467, m := 1, alphaNorm := 8467, kind := WitnessKind.principal, mult := 3 },
  { p := 8521, m := 1, alphaNorm := 8521, kind := WitnessKind.principal, mult := 1 },
  { p := 8537, m := 1, alphaNorm := 8537, kind := WitnessKind.principal, mult := 1 },
  { p := 8539, m := 1, alphaNorm := 8539, kind := WitnessKind.principal, mult := 3 },
  { p := 8543, m := 1, alphaNorm := 8543, kind := WitnessKind.principal, mult := 1 },
  { p := 8563, m := 1, alphaNorm := 8563, kind := WitnessKind.principal, mult := 1 },
  { p := 8573, m := 1, alphaNorm := 8573, kind := WitnessKind.principal, mult := 1 },
  { p := 8581, m := 1, alphaNorm := 8581, kind := WitnessKind.principal, mult := 1 },
  { p := 8597, m := 1, alphaNorm := 8597, kind := WitnessKind.principal, mult := 1 },
  { p := 8609, m := 1, alphaNorm := 8609, kind := WitnessKind.principal, mult := 3 },
  { p := 8623, m := 1, alphaNorm := 8623, kind := WitnessKind.principal, mult := 1 },
  { p := 8629, m := 1, alphaNorm := 8629, kind := WitnessKind.principal, mult := 1 },
  { p := 8647, m := 1, alphaNorm := 8647, kind := WitnessKind.principal, mult := 2 },
  { p := 8669, m := 1, alphaNorm := 8669, kind := WitnessKind.principal, mult := 1 },
  { p := 8677, m := 1, alphaNorm := 8677, kind := WitnessKind.principal, mult := 2 },
  { p := 8681, m := 1, alphaNorm := 8681, kind := WitnessKind.principal, mult := 2 },
  { p := 8689, m := 1, alphaNorm := 8689, kind := WitnessKind.principal, mult := 1 },
  { p := 8699, m := 1, alphaNorm := 8699, kind := WitnessKind.principal, mult := 1 },
  { p := 8707, m := 1, alphaNorm := 8707, kind := WitnessKind.principal, mult := 2 },
  { p := 8719, m := 1, alphaNorm := 8719, kind := WitnessKind.principal, mult := 2 },
  { p := 8737, m := 1, alphaNorm := 8737, kind := WitnessKind.principal, mult := 1 },
  { p := 8747, m := 1, alphaNorm := 8747, kind := WitnessKind.principal, mult := 1 },
  { p := 8761, m := 1, alphaNorm := 8761, kind := WitnessKind.principal, mult := 1 },
  { p := 8779, m := 1, alphaNorm := 8779, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk14 : List BDDFWitness :=
[
  { p := 8783, m := 1, alphaNorm := 8783, kind := WitnessKind.principal, mult := 1 },
  { p := 8821, m := 1, alphaNorm := 8821, kind := WitnessKind.principal, mult := 1 },
  { p := 8831, m := 1, alphaNorm := 8831, kind := WitnessKind.principal, mult := 2 },
  { p := 8863, m := 1, alphaNorm := 8863, kind := WitnessKind.principal, mult := 1 },
  { p := 8887, m := 1, alphaNorm := 8887, kind := WitnessKind.principal, mult := 1 },
  { p := 8923, m := 1, alphaNorm := 8923, kind := WitnessKind.principal, mult := 1 },
  { p := 8929, m := 1, alphaNorm := 8929, kind := WitnessKind.principal, mult := 1 },
  { p := 8933, m := 1, alphaNorm := 8933, kind := WitnessKind.principal, mult := 1 },
  { p := 8941, m := 1, alphaNorm := 8941, kind := WitnessKind.principal, mult := 2 },
  { p := 8963, m := 1, alphaNorm := 8963, kind := WitnessKind.principal, mult := 4 },
  { p := 8971, m := 1, alphaNorm := 8971, kind := WitnessKind.principal, mult := 5 },
  { p := 9001, m := 1, alphaNorm := 9001, kind := WitnessKind.principal, mult := 1 },
  { p := 9007, m := 1, alphaNorm := 9007, kind := WitnessKind.principal, mult := 1 },
  { p := 9011, m := 1, alphaNorm := 9011, kind := WitnessKind.principal, mult := 2 },
  { p := 9013, m := 1, alphaNorm := 9013, kind := WitnessKind.principal, mult := 2 },
  { p := 9029, m := 1, alphaNorm := 9029, kind := WitnessKind.principal, mult := 1 },
  { p := 9041, m := 1, alphaNorm := 9041, kind := WitnessKind.principal, mult := 1 },
  { p := 9059, m := 1, alphaNorm := 9059, kind := WitnessKind.principal, mult := 3 },
  { p := 9067, m := 1, alphaNorm := 9067, kind := WitnessKind.principal, mult := 1 },
  { p := 9127, m := 1, alphaNorm := 9127, kind := WitnessKind.principal, mult := 2 },
  { p := 9137, m := 1, alphaNorm := 9137, kind := WitnessKind.principal, mult := 3 },
  { p := 9151, m := 1, alphaNorm := 9151, kind := WitnessKind.principal, mult := 2 },
  { p := 9157, m := 1, alphaNorm := 9157, kind := WitnessKind.principal, mult := 1 },
  { p := 9161, m := 1, alphaNorm := 9161, kind := WitnessKind.principal, mult := 2 },
  { p := 9181, m := 1, alphaNorm := 9181, kind := WitnessKind.principal, mult := 2 },
  { p := 9187, m := 1, alphaNorm := 9187, kind := WitnessKind.principal, mult := 1 },
  { p := 9203, m := 1, alphaNorm := 9203, kind := WitnessKind.principal, mult := 2 },
  { p := 9221, m := 1, alphaNorm := 9221, kind := WitnessKind.principal, mult := 1 },
  { p := 9227, m := 1, alphaNorm := 9227, kind := WitnessKind.principal, mult := 1 },
  { p := 9239, m := 1, alphaNorm := 9239, kind := WitnessKind.principal, mult := 2 },
  { p := 9241, m := 1, alphaNorm := 9241, kind := WitnessKind.principal, mult := 2 },
  { p := 9257, m := 1, alphaNorm := 9257, kind := WitnessKind.principal, mult := 1 },
  { p := 9277, m := 1, alphaNorm := 9277, kind := WitnessKind.principal, mult := 1 },
  { p := 9281, m := 1, alphaNorm := 9281, kind := WitnessKind.principal, mult := 1 },
  { p := 9283, m := 1, alphaNorm := 9283, kind := WitnessKind.principal, mult := 2 },
  { p := 9311, m := 1, alphaNorm := 9311, kind := WitnessKind.principal, mult := 2 },
  { p := 9319, m := 1, alphaNorm := 9319, kind := WitnessKind.principal, mult := 3 },
  { p := 9323, m := 1, alphaNorm := 9323, kind := WitnessKind.principal, mult := 3 },
  { p := 9371, m := 1, alphaNorm := 9371, kind := WitnessKind.principal, mult := 4 },
  { p := 9377, m := 1, alphaNorm := 9377, kind := WitnessKind.principal, mult := 2 },
  { p := 9403, m := 1, alphaNorm := 9403, kind := WitnessKind.principal, mult := 2 },
  { p := 9413, m := 1, alphaNorm := 9413, kind := WitnessKind.principal, mult := 1 },
  { p := 9419, m := 1, alphaNorm := 9419, kind := WitnessKind.principal, mult := 2 },
  { p := 9431, m := 1, alphaNorm := 9431, kind := WitnessKind.principal, mult := 2 },
  { p := 9433, m := 1, alphaNorm := 9433, kind := WitnessKind.principal, mult := 1 },
  { p := 9439, m := 1, alphaNorm := 9439, kind := WitnessKind.principal, mult := 1 },
  { p := 9461, m := 1, alphaNorm := 9461, kind := WitnessKind.principal, mult := 1 },
  { p := 9463, m := 1, alphaNorm := 9463, kind := WitnessKind.principal, mult := 1 },
  { p := 9467, m := 1, alphaNorm := 9467, kind := WitnessKind.principal, mult := 2 },
  { p := 9479, m := 1, alphaNorm := 9479, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk15 : List BDDFWitness :=
[
  { p := 9491, m := 1, alphaNorm := 9491, kind := WitnessKind.principal, mult := 2 },
  { p := 9497, m := 1, alphaNorm := 9497, kind := WitnessKind.principal, mult := 1 },
  { p := 9511, m := 1, alphaNorm := 9511, kind := WitnessKind.principal, mult := 2 },
  { p := 9521, m := 1, alphaNorm := 9521, kind := WitnessKind.principal, mult := 2 },
  { p := 9533, m := 1, alphaNorm := 9533, kind := WitnessKind.principal, mult := 1 },
  { p := 9539, m := 1, alphaNorm := 9539, kind := WitnessKind.principal, mult := 1 },
  { p := 9551, m := 1, alphaNorm := 9551, kind := WitnessKind.principal, mult := 1 },
  { p := 9587, m := 1, alphaNorm := 9587, kind := WitnessKind.principal, mult := 1 },
  { p := 9601, m := 1, alphaNorm := 9601, kind := WitnessKind.principal, mult := 2 },
  { p := 9619, m := 1, alphaNorm := 9619, kind := WitnessKind.principal, mult := 2 },
  { p := 9623, m := 1, alphaNorm := 9623, kind := WitnessKind.principal, mult := 2 },
  { p := 9631, m := 1, alphaNorm := 9631, kind := WitnessKind.principal, mult := 1 },
  { p := 9643, m := 1, alphaNorm := 9643, kind := WitnessKind.principal, mult := 1 },
  { p := 9649, m := 1, alphaNorm := 9649, kind := WitnessKind.principal, mult := 1 },
  { p := 9661, m := 1, alphaNorm := 9661, kind := WitnessKind.principal, mult := 3 },
  { p := 9677, m := 1, alphaNorm := 9677, kind := WitnessKind.principal, mult := 2 },
  { p := 9679, m := 1, alphaNorm := 9679, kind := WitnessKind.principal, mult := 2 },
  { p := 9719, m := 1, alphaNorm := 9719, kind := WitnessKind.principal, mult := 2 },
  { p := 9733, m := 1, alphaNorm := 9733, kind := WitnessKind.principal, mult := 2 },
  { p := 9739, m := 1, alphaNorm := 9739, kind := WitnessKind.principal, mult := 2 },
  { p := 9743, m := 1, alphaNorm := 9743, kind := WitnessKind.principal, mult := 2 },
  { p := 9749, m := 1, alphaNorm := 9749, kind := WitnessKind.principal, mult := 2 },
  { p := 9767, m := 1, alphaNorm := 9767, kind := WitnessKind.principal, mult := 1 },
  { p := 9787, m := 1, alphaNorm := 9787, kind := WitnessKind.principal, mult := 2 },
  { p := 9791, m := 1, alphaNorm := 9791, kind := WitnessKind.principal, mult := 1 },
  { p := 9803, m := 1, alphaNorm := 9803, kind := WitnessKind.principal, mult := 1 },
  { p := 9811, m := 1, alphaNorm := 9811, kind := WitnessKind.principal, mult := 1 },
  { p := 9817, m := 1, alphaNorm := 9817, kind := WitnessKind.principal, mult := 1 },
  { p := 9829, m := 1, alphaNorm := 9829, kind := WitnessKind.principal, mult := 1 },
  { p := 9887, m := 1, alphaNorm := 9887, kind := WitnessKind.principal, mult := 2 },
  { p := 9901, m := 1, alphaNorm := 9901, kind := WitnessKind.principal, mult := 1 },
  { p := 9907, m := 1, alphaNorm := 9907, kind := WitnessKind.principal, mult := 2 },
  { p := 9923, m := 1, alphaNorm := 9923, kind := WitnessKind.principal, mult := 1 },
  { p := 9929, m := 1, alphaNorm := 9929, kind := WitnessKind.principal, mult := 2 },
  { p := 9931, m := 1, alphaNorm := 9931, kind := WitnessKind.principal, mult := 2 },
  { p := 9941, m := 1, alphaNorm := 9941, kind := WitnessKind.principal, mult := 1 },
  { p := 9949, m := 1, alphaNorm := 9949, kind := WitnessKind.principal, mult := 1 },
  { p := 9967, m := 1, alphaNorm := 9967, kind := WitnessKind.principal, mult := 2 },
  { p := 9973, m := 1, alphaNorm := 9973, kind := WitnessKind.principal, mult := 2 },
  { p := 10007, m := 1, alphaNorm := 10007, kind := WitnessKind.principal, mult := 1 },
  { p := 10009, m := 1, alphaNorm := 10009, kind := WitnessKind.principal, mult := 3 },
  { p := 10061, m := 1, alphaNorm := 10061, kind := WitnessKind.principal, mult := 1 },
  { p := 10069, m := 1, alphaNorm := 10069, kind := WitnessKind.principal, mult := 1 },
  { p := 10079, m := 1, alphaNorm := 10079, kind := WitnessKind.principal, mult := 2 },
  { p := 10091, m := 1, alphaNorm := 10091, kind := WitnessKind.principal, mult := 2 },
  { p := 10103, m := 1, alphaNorm := 10103, kind := WitnessKind.principal, mult := 1 },
  { p := 10111, m := 1, alphaNorm := 10111, kind := WitnessKind.principal, mult := 1 },
  { p := 10133, m := 1, alphaNorm := 10133, kind := WitnessKind.principal, mult := 1 },
  { p := 10139, m := 1, alphaNorm := 10139, kind := WitnessKind.principal, mult := 1 },
  { p := 10141, m := 1, alphaNorm := 10141, kind := WitnessKind.principal, mult := 2 }
]

def witnessesChunk16 : List BDDFWitness :=
[
  { p := 10159, m := 1, alphaNorm := 10159, kind := WitnessKind.principal, mult := 1 },
  { p := 10177, m := 1, alphaNorm := 10177, kind := WitnessKind.principal, mult := 1 },
  { p := 10193, m := 1, alphaNorm := 10193, kind := WitnessKind.principal, mult := 3 },
  { p := 10211, m := 1, alphaNorm := 10211, kind := WitnessKind.principal, mult := 1 },
  { p := 10243, m := 1, alphaNorm := 10243, kind := WitnessKind.principal, mult := 1 },
  { p := 10253, m := 1, alphaNorm := 10253, kind := WitnessKind.principal, mult := 2 },
  { p := 10259, m := 1, alphaNorm := 10259, kind := WitnessKind.principal, mult := 2 },
  { p := 10267, m := 1, alphaNorm := 10267, kind := WitnessKind.principal, mult := 3 },
  { p := 10271, m := 1, alphaNorm := 10271, kind := WitnessKind.principal, mult := 3 },
  { p := 10273, m := 1, alphaNorm := 10273, kind := WitnessKind.principal, mult := 2 },
  { p := 10289, m := 1, alphaNorm := 10289, kind := WitnessKind.principal, mult := 1 },
  { p := 10313, m := 1, alphaNorm := 10313, kind := WitnessKind.principal, mult := 1 },
  { p := 10321, m := 1, alphaNorm := 10321, kind := WitnessKind.principal, mult := 1 },
  { p := 10331, m := 1, alphaNorm := 10331, kind := WitnessKind.principal, mult := 2 },
  { p := 10337, m := 1, alphaNorm := 10337, kind := WitnessKind.principal, mult := 2 },
  { p := 10343, m := 1, alphaNorm := 10343, kind := WitnessKind.principal, mult := 2 },
  { p := 10357, m := 1, alphaNorm := 10357, kind := WitnessKind.principal, mult := 2 },
  { p := 10391, m := 1, alphaNorm := 10391, kind := WitnessKind.principal, mult := 3 },
  { p := 10399, m := 1, alphaNorm := 10399, kind := WitnessKind.principal, mult := 2 },
  { p := 10427, m := 1, alphaNorm := 10427, kind := WitnessKind.principal, mult := 2 },
  { p := 10429, m := 1, alphaNorm := 10429, kind := WitnessKind.principal, mult := 3 },
  { p := 10453, m := 1, alphaNorm := 10453, kind := WitnessKind.principal, mult := 3 },
  { p := 10459, m := 1, alphaNorm := 10459, kind := WitnessKind.principal, mult := 2 },
  { p := 10487, m := 1, alphaNorm := 10487, kind := WitnessKind.principal, mult := 1 },
  { p := 10501, m := 1, alphaNorm := 10501, kind := WitnessKind.principal, mult := 1 },
  { p := 10513, m := 1, alphaNorm := 10513, kind := WitnessKind.principal, mult := 2 },
  { p := 10529, m := 1, alphaNorm := 10529, kind := WitnessKind.principal, mult := 1 },
  { p := 10531, m := 1, alphaNorm := 10531, kind := WitnessKind.principal, mult := 2 },
  { p := 10559, m := 1, alphaNorm := 10559, kind := WitnessKind.principal, mult := 3 },
  { p := 10567, m := 1, alphaNorm := 10567, kind := WitnessKind.principal, mult := 1 },
  { p := 10597, m := 1, alphaNorm := 10597, kind := WitnessKind.principal, mult := 2 },
  { p := 10607, m := 1, alphaNorm := 10607, kind := WitnessKind.principal, mult := 1 },
  { p := 10639, m := 1, alphaNorm := 10639, kind := WitnessKind.principal, mult := 1 },
  { p := 10651, m := 1, alphaNorm := 10651, kind := WitnessKind.principal, mult := 1 },
  { p := 10657, m := 1, alphaNorm := 10657, kind := WitnessKind.principal, mult := 1 },
  { p := 10667, m := 1, alphaNorm := 10667, kind := WitnessKind.principal, mult := 1 },
  { p := 10687, m := 1, alphaNorm := 10687, kind := WitnessKind.principal, mult := 1 },
  { p := 10709, m := 1, alphaNorm := 10709, kind := WitnessKind.principal, mult := 2 },
  { p := 10711, m := 1, alphaNorm := 10711, kind := WitnessKind.principal, mult := 1 },
  { p := 10723, m := 1, alphaNorm := 10723, kind := WitnessKind.principal, mult := 1 },
  { p := 10729, m := 1, alphaNorm := 10729, kind := WitnessKind.principal, mult := 1 },
  { p := 10739, m := 1, alphaNorm := 10739, kind := WitnessKind.principal, mult := 3 },
  { p := 10753, m := 1, alphaNorm := 10753, kind := WitnessKind.principal, mult := 1 },
  { p := 10781, m := 1, alphaNorm := 10781, kind := WitnessKind.principal, mult := 1 },
  { p := 10789, m := 1, alphaNorm := 10789, kind := WitnessKind.principal, mult := 1 },
  { p := 10859, m := 1, alphaNorm := 10859, kind := WitnessKind.principal, mult := 1 },
  { p := 10867, m := 1, alphaNorm := 10867, kind := WitnessKind.principal, mult := 2 },
  { p := 10883, m := 1, alphaNorm := 10883, kind := WitnessKind.principal, mult := 1 },
  { p := 10891, m := 1, alphaNorm := 10891, kind := WitnessKind.principal, mult := 1 },
  { p := 10903, m := 1, alphaNorm := 10903, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk17 : List BDDFWitness :=
[
  { p := 10909, m := 1, alphaNorm := 10909, kind := WitnessKind.principal, mult := 2 },
  { p := 10939, m := 1, alphaNorm := 10939, kind := WitnessKind.principal, mult := 1 },
  { p := 10949, m := 1, alphaNorm := 10949, kind := WitnessKind.principal, mult := 2 },
  { p := 10957, m := 1, alphaNorm := 10957, kind := WitnessKind.principal, mult := 1 },
  { p := 10979, m := 1, alphaNorm := 10979, kind := WitnessKind.principal, mult := 1 },
  { p := 10987, m := 1, alphaNorm := 10987, kind := WitnessKind.principal, mult := 1 },
  { p := 10993, m := 1, alphaNorm := 10993, kind := WitnessKind.principal, mult := 1 },
  { p := 11027, m := 1, alphaNorm := 11027, kind := WitnessKind.principal, mult := 3 },
  { p := 11047, m := 1, alphaNorm := 11047, kind := WitnessKind.principal, mult := 2 },
  { p := 11057, m := 1, alphaNorm := 11057, kind := WitnessKind.principal, mult := 1 },
  { p := 11059, m := 1, alphaNorm := 11059, kind := WitnessKind.principal, mult := 2 },
  { p := 11069, m := 1, alphaNorm := 11069, kind := WitnessKind.principal, mult := 4 },
  { p := 11071, m := 1, alphaNorm := 11071, kind := WitnessKind.principal, mult := 3 },
  { p := 11093, m := 1, alphaNorm := 11093, kind := WitnessKind.principal, mult := 1 },
  { p := 11113, m := 1, alphaNorm := 11113, kind := WitnessKind.principal, mult := 1 },
  { p := 11131, m := 1, alphaNorm := 11131, kind := WitnessKind.principal, mult := 4 },
  { p := 11149, m := 1, alphaNorm := 11149, kind := WitnessKind.principal, mult := 1 },
  { p := 11159, m := 1, alphaNorm := 11159, kind := WitnessKind.principal, mult := 1 },
  { p := 11177, m := 1, alphaNorm := 11177, kind := WitnessKind.principal, mult := 1 },
  { p := 11239, m := 1, alphaNorm := 11239, kind := WitnessKind.principal, mult := 1 },
  { p := 11243, m := 1, alphaNorm := 11243, kind := WitnessKind.principal, mult := 2 },
  { p := 11257, m := 1, alphaNorm := 11257, kind := WitnessKind.principal, mult := 1 },
  { p := 11273, m := 1, alphaNorm := 11273, kind := WitnessKind.principal, mult := 1 },
  { p := 11279, m := 1, alphaNorm := 11279, kind := WitnessKind.principal, mult := 1 },
  { p := 11287, m := 1, alphaNorm := 11287, kind := WitnessKind.principal, mult := 1 },
  { p := 11299, m := 1, alphaNorm := 11299, kind := WitnessKind.principal, mult := 1 },
  { p := 11311, m := 1, alphaNorm := 11311, kind := WitnessKind.principal, mult := 1 },
  { p := 11329, m := 1, alphaNorm := 11329, kind := WitnessKind.principal, mult := 1 },
  { p := 11351, m := 1, alphaNorm := 11351, kind := WitnessKind.principal, mult := 1 },
  { p := 11353, m := 1, alphaNorm := 11353, kind := WitnessKind.principal, mult := 1 },
  { p := 11369, m := 1, alphaNorm := 11369, kind := WitnessKind.principal, mult := 1 },
  { p := 11383, m := 1, alphaNorm := 11383, kind := WitnessKind.principal, mult := 1 },
  { p := 11411, m := 1, alphaNorm := 11411, kind := WitnessKind.principal, mult := 1 },
  { p := 11423, m := 1, alphaNorm := 11423, kind := WitnessKind.principal, mult := 1 },
  { p := 11443, m := 1, alphaNorm := 11443, kind := WitnessKind.principal, mult := 1 },
  { p := 11471, m := 1, alphaNorm := 11471, kind := WitnessKind.principal, mult := 1 },
  { p := 11483, m := 1, alphaNorm := 11483, kind := WitnessKind.principal, mult := 1 },
  { p := 11489, m := 1, alphaNorm := 11489, kind := WitnessKind.principal, mult := 1 },
  { p := 11491, m := 1, alphaNorm := 11491, kind := WitnessKind.principal, mult := 2 },
  { p := 11519, m := 1, alphaNorm := 11519, kind := WitnessKind.principal, mult := 2 },
  { p := 11527, m := 1, alphaNorm := 11527, kind := WitnessKind.principal, mult := 1 },
  { p := 11579, m := 1, alphaNorm := 11579, kind := WitnessKind.principal, mult := 1 },
  { p := 11593, m := 1, alphaNorm := 11593, kind := WitnessKind.principal, mult := 1 },
  { p := 11617, m := 1, alphaNorm := 11617, kind := WitnessKind.principal, mult := 1 },
  { p := 11677, m := 1, alphaNorm := 11677, kind := WitnessKind.principal, mult := 2 },
  { p := 11681, m := 1, alphaNorm := 11681, kind := WitnessKind.principal, mult := 2 },
  { p := 11689, m := 1, alphaNorm := 11689, kind := WitnessKind.principal, mult := 1 },
  { p := 11699, m := 1, alphaNorm := 11699, kind := WitnessKind.principal, mult := 1 },
  { p := 11701, m := 1, alphaNorm := 11701, kind := WitnessKind.principal, mult := 2 },
  { p := 11717, m := 1, alphaNorm := 11717, kind := WitnessKind.principal, mult := 5 }
]

def witnessesChunk18 : List BDDFWitness :=
[
  { p := 11719, m := 1, alphaNorm := 11719, kind := WitnessKind.principal, mult := 1 },
  { p := 11731, m := 1, alphaNorm := 11731, kind := WitnessKind.principal, mult := 1 },
  { p := 11743, m := 1, alphaNorm := 11743, kind := WitnessKind.principal, mult := 1 },
  { p := 11779, m := 1, alphaNorm := 11779, kind := WitnessKind.principal, mult := 1 },
  { p := 11789, m := 1, alphaNorm := 11789, kind := WitnessKind.principal, mult := 1 },
  { p := 11801, m := 1, alphaNorm := 11801, kind := WitnessKind.principal, mult := 3 },
  { p := 11807, m := 1, alphaNorm := 11807, kind := WitnessKind.principal, mult := 2 },
  { p := 11813, m := 1, alphaNorm := 11813, kind := WitnessKind.principal, mult := 3 },
  { p := 11831, m := 1, alphaNorm := 11831, kind := WitnessKind.principal, mult := 3 },
  { p := 11839, m := 1, alphaNorm := 11839, kind := WitnessKind.principal, mult := 4 },
  { p := 11867, m := 1, alphaNorm := 11867, kind := WitnessKind.principal, mult := 1 },
  { p := 11887, m := 1, alphaNorm := 11887, kind := WitnessKind.principal, mult := 1 },
  { p := 11909, m := 1, alphaNorm := 11909, kind := WitnessKind.principal, mult := 1 },
  { p := 11923, m := 1, alphaNorm := 11923, kind := WitnessKind.principal, mult := 1 },
  { p := 11927, m := 1, alphaNorm := 11927, kind := WitnessKind.principal, mult := 1 },
  { p := 11939, m := 1, alphaNorm := 11939, kind := WitnessKind.principal, mult := 1 },
  { p := 11953, m := 1, alphaNorm := 11953, kind := WitnessKind.principal, mult := 1 },
  { p := 11969, m := 1, alphaNorm := 11969, kind := WitnessKind.principal, mult := 1 },
  { p := 11981, m := 1, alphaNorm := 11981, kind := WitnessKind.principal, mult := 2 },
  { p := 11987, m := 1, alphaNorm := 11987, kind := WitnessKind.principal, mult := 1 },
  { p := 12007, m := 1, alphaNorm := 12007, kind := WitnessKind.principal, mult := 2 },
  { p := 12011, m := 1, alphaNorm := 12011, kind := WitnessKind.principal, mult := 1 },
  { p := 12037, m := 1, alphaNorm := 12037, kind := WitnessKind.principal, mult := 2 },
  { p := 12043, m := 1, alphaNorm := 12043, kind := WitnessKind.principal, mult := 3 },
  { p := 12049, m := 1, alphaNorm := 12049, kind := WitnessKind.principal, mult := 4 },
  { p := 12073, m := 1, alphaNorm := 12073, kind := WitnessKind.principal, mult := 1 },
  { p := 12101, m := 1, alphaNorm := 12101, kind := WitnessKind.principal, mult := 1 },
  { p := 12109, m := 1, alphaNorm := 12109, kind := WitnessKind.principal, mult := 3 },
  { p := 12113, m := 1, alphaNorm := 12113, kind := WitnessKind.principal, mult := 1 },
  { p := 12143, m := 1, alphaNorm := 12143, kind := WitnessKind.principal, mult := 2 },
  { p := 12163, m := 1, alphaNorm := 12163, kind := WitnessKind.principal, mult := 1 },
  { p := 12197, m := 1, alphaNorm := 12197, kind := WitnessKind.principal, mult := 1 },
  { p := 12203, m := 1, alphaNorm := 12203, kind := WitnessKind.principal, mult := 2 },
  { p := 12239, m := 1, alphaNorm := 12239, kind := WitnessKind.principal, mult := 1 },
  { p := 12241, m := 1, alphaNorm := 12241, kind := WitnessKind.principal, mult := 3 },
  { p := 12253, m := 1, alphaNorm := 12253, kind := WitnessKind.principal, mult := 1 },
  { p := 12263, m := 1, alphaNorm := 12263, kind := WitnessKind.principal, mult := 2 },
  { p := 12269, m := 1, alphaNorm := 12269, kind := WitnessKind.principal, mult := 2 },
  { p := 12281, m := 1, alphaNorm := 12281, kind := WitnessKind.principal, mult := 1 },
  { p := 12301, m := 1, alphaNorm := 12301, kind := WitnessKind.principal, mult := 1 },
  { p := 12323, m := 1, alphaNorm := 12323, kind := WitnessKind.principal, mult := 1 },
  { p := 12343, m := 1, alphaNorm := 12343, kind := WitnessKind.principal, mult := 1 },
  { p := 12373, m := 1, alphaNorm := 12373, kind := WitnessKind.principal, mult := 2 },
  { p := 12377, m := 1, alphaNorm := 12377, kind := WitnessKind.principal, mult := 2 },
  { p := 12379, m := 1, alphaNorm := 12379, kind := WitnessKind.principal, mult := 1 },
  { p := 12391, m := 1, alphaNorm := 12391, kind := WitnessKind.principal, mult := 1 },
  { p := 12421, m := 1, alphaNorm := 12421, kind := WitnessKind.principal, mult := 1 },
  { p := 12433, m := 1, alphaNorm := 12433, kind := WitnessKind.principal, mult := 1 },
  { p := 12437, m := 1, alphaNorm := 12437, kind := WitnessKind.principal, mult := 3 },
  { p := 12457, m := 1, alphaNorm := 12457, kind := WitnessKind.principal, mult := 2 }
]

def witnessesChunk19 : List BDDFWitness :=
[
  { p := 12473, m := 1, alphaNorm := 12473, kind := WitnessKind.principal, mult := 1 },
  { p := 12479, m := 1, alphaNorm := 12479, kind := WitnessKind.principal, mult := 2 },
  { p := 12491, m := 1, alphaNorm := 12491, kind := WitnessKind.principal, mult := 4 },
  { p := 12497, m := 1, alphaNorm := 12497, kind := WitnessKind.principal, mult := 2 },
  { p := 12503, m := 1, alphaNorm := 12503, kind := WitnessKind.principal, mult := 1 },
  { p := 12511, m := 1, alphaNorm := 12511, kind := WitnessKind.principal, mult := 1 },
  { p := 12517, m := 1, alphaNorm := 12517, kind := WitnessKind.principal, mult := 1 },
  { p := 12527, m := 1, alphaNorm := 12527, kind := WitnessKind.principal, mult := 2 },
  { p := 12539, m := 1, alphaNorm := 12539, kind := WitnessKind.principal, mult := 1 },
  { p := 12541, m := 1, alphaNorm := 12541, kind := WitnessKind.principal, mult := 2 },
  { p := 12547, m := 1, alphaNorm := 12547, kind := WitnessKind.principal, mult := 1 },
  { p := 12577, m := 1, alphaNorm := 12577, kind := WitnessKind.principal, mult := 1 },
  { p := 12601, m := 1, alphaNorm := 12601, kind := WitnessKind.principal, mult := 1 },
  { p := 12611, m := 1, alphaNorm := 12611, kind := WitnessKind.principal, mult := 1 },
  { p := 12641, m := 1, alphaNorm := 12641, kind := WitnessKind.principal, mult := 1 },
  { p := 12647, m := 1, alphaNorm := 12647, kind := WitnessKind.principal, mult := 2 },
  { p := 12653, m := 1, alphaNorm := 12653, kind := WitnessKind.principal, mult := 2 },
  { p := 12659, m := 1, alphaNorm := 12659, kind := WitnessKind.principal, mult := 1 },
  { p := 12689, m := 1, alphaNorm := 12689, kind := WitnessKind.principal, mult := 2 },
  { p := 12697, m := 1, alphaNorm := 12697, kind := WitnessKind.principal, mult := 1 },
  { p := 12703, m := 1, alphaNorm := 12703, kind := WitnessKind.principal, mult := 1 },
  { p := 12713, m := 1, alphaNorm := 12713, kind := WitnessKind.principal, mult := 1 },
  { p := 12721, m := 1, alphaNorm := 12721, kind := WitnessKind.principal, mult := 3 },
  { p := 12757, m := 1, alphaNorm := 12757, kind := WitnessKind.principal, mult := 1 },
  { p := 12781, m := 1, alphaNorm := 12781, kind := WitnessKind.principal, mult := 1 },
  { p := 12791, m := 1, alphaNorm := 12791, kind := WitnessKind.principal, mult := 3 },
  { p := 12799, m := 1, alphaNorm := 12799, kind := WitnessKind.principal, mult := 1 },
  { p := 12809, m := 1, alphaNorm := 12809, kind := WitnessKind.principal, mult := 2 },
  { p := 12841, m := 1, alphaNorm := 12841, kind := WitnessKind.principal, mult := 2 },
  { p := 12853, m := 1, alphaNorm := 12853, kind := WitnessKind.principal, mult := 1 },
  { p := 12893, m := 1, alphaNorm := 12893, kind := WitnessKind.principal, mult := 1 },
  { p := 12899, m := 1, alphaNorm := 12899, kind := WitnessKind.principal, mult := 1 },
  { p := 12907, m := 1, alphaNorm := 12907, kind := WitnessKind.principal, mult := 1 },
  { p := 12911, m := 1, alphaNorm := 12911, kind := WitnessKind.principal, mult := 1 },
  { p := 12917, m := 1, alphaNorm := 12917, kind := WitnessKind.principal, mult := 1 },
  { p := 12919, m := 1, alphaNorm := 12919, kind := WitnessKind.principal, mult := 1 },
  { p := 12941, m := 1, alphaNorm := 12941, kind := WitnessKind.principal, mult := 1 },
  { p := 12953, m := 1, alphaNorm := 12953, kind := WitnessKind.principal, mult := 2 },
  { p := 12959, m := 1, alphaNorm := 12959, kind := WitnessKind.principal, mult := 1 },
  { p := 12967, m := 1, alphaNorm := 12967, kind := WitnessKind.principal, mult := 1 },
  { p := 12979, m := 1, alphaNorm := 12979, kind := WitnessKind.principal, mult := 1 },
  { p := 13001, m := 1, alphaNorm := 13001, kind := WitnessKind.principal, mult := 1 },
  { p := 13033, m := 1, alphaNorm := 13033, kind := WitnessKind.principal, mult := 1 },
  { p := 13037, m := 1, alphaNorm := 13037, kind := WitnessKind.principal, mult := 2 },
  { p := 13043, m := 1, alphaNorm := 13043, kind := WitnessKind.principal, mult := 1 },
  { p := 13099, m := 1, alphaNorm := 13099, kind := WitnessKind.principal, mult := 1 },
  { p := 13109, m := 1, alphaNorm := 13109, kind := WitnessKind.principal, mult := 1 },
  { p := 13121, m := 1, alphaNorm := 13121, kind := WitnessKind.principal, mult := 1 },
  { p := 13159, m := 1, alphaNorm := 13159, kind := WitnessKind.principal, mult := 1 },
  { p := 13163, m := 1, alphaNorm := 13163, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk20 : List BDDFWitness :=
[
  { p := 13177, m := 1, alphaNorm := 13177, kind := WitnessKind.principal, mult := 1 },
  { p := 13183, m := 1, alphaNorm := 13183, kind := WitnessKind.principal, mult := 1 },
  { p := 13187, m := 1, alphaNorm := 13187, kind := WitnessKind.principal, mult := 2 },
  { p := 13229, m := 1, alphaNorm := 13229, kind := WitnessKind.principal, mult := 1 },
  { p := 13259, m := 1, alphaNorm := 13259, kind := WitnessKind.principal, mult := 2 },
  { p := 13267, m := 1, alphaNorm := 13267, kind := WitnessKind.principal, mult := 1 },
  { p := 13291, m := 1, alphaNorm := 13291, kind := WitnessKind.principal, mult := 2 },
  { p := 13309, m := 1, alphaNorm := 13309, kind := WitnessKind.principal, mult := 2 },
  { p := 13313, m := 1, alphaNorm := 13313, kind := WitnessKind.principal, mult := 2 },
  { p := 13331, m := 1, alphaNorm := 13331, kind := WitnessKind.principal, mult := 1 },
  { p := 13339, m := 1, alphaNorm := 13339, kind := WitnessKind.principal, mult := 1 },
  { p := 13367, m := 1, alphaNorm := 13367, kind := WitnessKind.principal, mult := 4 },
  { p := 13381, m := 1, alphaNorm := 13381, kind := WitnessKind.principal, mult := 2 },
  { p := 13397, m := 1, alphaNorm := 13397, kind := WitnessKind.principal, mult := 1 },
  { p := 13411, m := 1, alphaNorm := 13411, kind := WitnessKind.principal, mult := 3 },
  { p := 13417, m := 1, alphaNorm := 13417, kind := WitnessKind.principal, mult := 1 },
  { p := 13469, m := 1, alphaNorm := 13469, kind := WitnessKind.principal, mult := 2 },
  { p := 13477, m := 1, alphaNorm := 13477, kind := WitnessKind.principal, mult := 2 },
  { p := 13487, m := 1, alphaNorm := 13487, kind := WitnessKind.principal, mult := 1 },
  { p := 13499, m := 1, alphaNorm := 13499, kind := WitnessKind.principal, mult := 1 },
  { p := 13513, m := 1, alphaNorm := 13513, kind := WitnessKind.principal, mult := 2 },
  { p := 13537, m := 1, alphaNorm := 13537, kind := WitnessKind.principal, mult := 1 },
  { p := 13553, m := 1, alphaNorm := 13553, kind := WitnessKind.principal, mult := 4 },
  { p := 13567, m := 1, alphaNorm := 13567, kind := WitnessKind.principal, mult := 1 },
  { p := 13577, m := 1, alphaNorm := 13577, kind := WitnessKind.principal, mult := 2 },
  { p := 13591, m := 1, alphaNorm := 13591, kind := WitnessKind.principal, mult := 2 },
  { p := 13597, m := 1, alphaNorm := 13597, kind := WitnessKind.principal, mult := 1 },
  { p := 13613, m := 1, alphaNorm := 13613, kind := WitnessKind.principal, mult := 1 },
  { p := 13633, m := 1, alphaNorm := 13633, kind := WitnessKind.principal, mult := 1 },
  { p := 13669, m := 1, alphaNorm := 13669, kind := WitnessKind.principal, mult := 1 },
  { p := 13679, m := 1, alphaNorm := 13679, kind := WitnessKind.principal, mult := 1 },
  { p := 13681, m := 1, alphaNorm := 13681, kind := WitnessKind.principal, mult := 1 },
  { p := 13687, m := 1, alphaNorm := 13687, kind := WitnessKind.principal, mult := 1 },
  { p := 13693, m := 1, alphaNorm := 13693, kind := WitnessKind.principal, mult := 1 },
  { p := 13697, m := 1, alphaNorm := 13697, kind := WitnessKind.principal, mult := 1 },
  { p := 13711, m := 1, alphaNorm := 13711, kind := WitnessKind.principal, mult := 4 },
  { p := 13723, m := 1, alphaNorm := 13723, kind := WitnessKind.principal, mult := 1 },
  { p := 13729, m := 1, alphaNorm := 13729, kind := WitnessKind.principal, mult := 1 },
  { p := 13751, m := 1, alphaNorm := 13751, kind := WitnessKind.principal, mult := 1 },
  { p := 13757, m := 1, alphaNorm := 13757, kind := WitnessKind.principal, mult := 3 },
  { p := 13781, m := 1, alphaNorm := 13781, kind := WitnessKind.principal, mult := 2 },
  { p := 13789, m := 1, alphaNorm := 13789, kind := WitnessKind.principal, mult := 1 },
  { p := 13829, m := 1, alphaNorm := 13829, kind := WitnessKind.principal, mult := 1 },
  { p := 13831, m := 1, alphaNorm := 13831, kind := WitnessKind.principal, mult := 2 },
  { p := 13841, m := 1, alphaNorm := 13841, kind := WitnessKind.principal, mult := 1 },
  { p := 13859, m := 1, alphaNorm := 13859, kind := WitnessKind.principal, mult := 1 },
  { p := 13873, m := 1, alphaNorm := 13873, kind := WitnessKind.principal, mult := 2 },
  { p := 13877, m := 1, alphaNorm := 13877, kind := WitnessKind.principal, mult := 2 },
  { p := 13907, m := 1, alphaNorm := 13907, kind := WitnessKind.principal, mult := 2 },
  { p := 13921, m := 1, alphaNorm := 13921, kind := WitnessKind.principal, mult := 2 }
]

def witnessesChunk21 : List BDDFWitness :=
[
  { p := 13963, m := 1, alphaNorm := 13963, kind := WitnessKind.principal, mult := 1 },
  { p := 13999, m := 1, alphaNorm := 13999, kind := WitnessKind.principal, mult := 1 },
  { p := 14009, m := 1, alphaNorm := 14009, kind := WitnessKind.principal, mult := 1 },
  { p := 14011, m := 1, alphaNorm := 14011, kind := WitnessKind.principal, mult := 2 },
  { p := 14071, m := 1, alphaNorm := 14071, kind := WitnessKind.principal, mult := 1 },
  { p := 14083, m := 1, alphaNorm := 14083, kind := WitnessKind.principal, mult := 1 },
  { p := 14087, m := 1, alphaNorm := 14087, kind := WitnessKind.principal, mult := 1 },
  { p := 14107, m := 1, alphaNorm := 14107, kind := WitnessKind.principal, mult := 1 },
  { p := 14143, m := 1, alphaNorm := 14143, kind := WitnessKind.principal, mult := 1 },
  { p := 14153, m := 1, alphaNorm := 14153, kind := WitnessKind.principal, mult := 3 },
  { p := 14159, m := 1, alphaNorm := 14159, kind := WitnessKind.principal, mult := 1 },
  { p := 14173, m := 1, alphaNorm := 14173, kind := WitnessKind.principal, mult := 1 },
  { p := 14177, m := 1, alphaNorm := 14177, kind := WitnessKind.principal, mult := 3 },
  { p := 14221, m := 1, alphaNorm := 14221, kind := WitnessKind.principal, mult := 1 },
  { p := 14249, m := 1, alphaNorm := 14249, kind := WitnessKind.principal, mult := 1 },
  { p := 14251, m := 1, alphaNorm := 14251, kind := WitnessKind.principal, mult := 1 },
  { p := 14293, m := 1, alphaNorm := 14293, kind := WitnessKind.principal, mult := 1 },
  { p := 14321, m := 1, alphaNorm := 14321, kind := WitnessKind.principal, mult := 1 },
  { p := 14341, m := 1, alphaNorm := 14341, kind := WitnessKind.principal, mult := 2 },
  { p := 14347, m := 1, alphaNorm := 14347, kind := WitnessKind.principal, mult := 3 },
  { p := 14369, m := 1, alphaNorm := 14369, kind := WitnessKind.principal, mult := 2 },
  { p := 14387, m := 1, alphaNorm := 14387, kind := WitnessKind.principal, mult := 1 },
  { p := 14389, m := 1, alphaNorm := 14389, kind := WitnessKind.principal, mult := 1 },
  { p := 14401, m := 1, alphaNorm := 14401, kind := WitnessKind.principal, mult := 1 },
  { p := 14411, m := 1, alphaNorm := 14411, kind := WitnessKind.principal, mult := 1 },
  { p := 14423, m := 1, alphaNorm := 14423, kind := WitnessKind.principal, mult := 3 },
  { p := 14437, m := 1, alphaNorm := 14437, kind := WitnessKind.principal, mult := 1 },
  { p := 14447, m := 1, alphaNorm := 14447, kind := WitnessKind.principal, mult := 2 },
  { p := 14449, m := 1, alphaNorm := 14449, kind := WitnessKind.principal, mult := 1 },
  { p := 14461, m := 1, alphaNorm := 14461, kind := WitnessKind.principal, mult := 2 },
  { p := 14479, m := 1, alphaNorm := 14479, kind := WitnessKind.principal, mult := 2 },
  { p := 14489, m := 1, alphaNorm := 14489, kind := WitnessKind.principal, mult := 1 },
  { p := 14503, m := 1, alphaNorm := 14503, kind := WitnessKind.principal, mult := 1 },
  { p := 14519, m := 1, alphaNorm := 14519, kind := WitnessKind.principal, mult := 1 },
  { p := 14543, m := 1, alphaNorm := 14543, kind := WitnessKind.principal, mult := 2 },
  { p := 14549, m := 1, alphaNorm := 14549, kind := WitnessKind.principal, mult := 1 },
  { p := 14561, m := 1, alphaNorm := 14561, kind := WitnessKind.principal, mult := 1 },
  { p := 14563, m := 1, alphaNorm := 14563, kind := WitnessKind.principal, mult := 1 },
  { p := 14591, m := 1, alphaNorm := 14591, kind := WitnessKind.principal, mult := 2 },
  { p := 14593, m := 1, alphaNorm := 14593, kind := WitnessKind.principal, mult := 3 },
  { p := 14627, m := 1, alphaNorm := 14627, kind := WitnessKind.principal, mult := 1 },
  { p := 14633, m := 1, alphaNorm := 14633, kind := WitnessKind.principal, mult := 4 },
  { p := 14653, m := 1, alphaNorm := 14653, kind := WitnessKind.principal, mult := 2 },
  { p := 14657, m := 1, alphaNorm := 14657, kind := WitnessKind.principal, mult := 1 },
  { p := 14683, m := 1, alphaNorm := 14683, kind := WitnessKind.principal, mult := 1 },
  { p := 14699, m := 1, alphaNorm := 14699, kind := WitnessKind.principal, mult := 1 },
  { p := 14717, m := 1, alphaNorm := 14717, kind := WitnessKind.principal, mult := 1 },
  { p := 14723, m := 1, alphaNorm := 14723, kind := WitnessKind.principal, mult := 1 },
  { p := 14731, m := 1, alphaNorm := 14731, kind := WitnessKind.principal, mult := 2 },
  { p := 14747, m := 1, alphaNorm := 14747, kind := WitnessKind.principal, mult := 4 }
]

def witnessesChunk22 : List BDDFWitness :=
[
  { p := 14767, m := 1, alphaNorm := 14767, kind := WitnessKind.principal, mult := 1 },
  { p := 14771, m := 1, alphaNorm := 14771, kind := WitnessKind.principal, mult := 1 },
  { p := 14779, m := 1, alphaNorm := 14779, kind := WitnessKind.principal, mult := 1 },
  { p := 14783, m := 1, alphaNorm := 14783, kind := WitnessKind.principal, mult := 2 },
  { p := 14797, m := 1, alphaNorm := 14797, kind := WitnessKind.principal, mult := 3 },
  { p := 14821, m := 1, alphaNorm := 14821, kind := WitnessKind.principal, mult := 1 },
  { p := 14827, m := 1, alphaNorm := 14827, kind := WitnessKind.principal, mult := 4 },
  { p := 14867, m := 1, alphaNorm := 14867, kind := WitnessKind.principal, mult := 1 },
  { p := 14887, m := 1, alphaNorm := 14887, kind := WitnessKind.principal, mult := 2 },
  { p := 14891, m := 1, alphaNorm := 14891, kind := WitnessKind.principal, mult := 4 },
  { p := 14897, m := 1, alphaNorm := 14897, kind := WitnessKind.principal, mult := 2 },
  { p := 14947, m := 1, alphaNorm := 14947, kind := WitnessKind.principal, mult := 2 },
  { p := 14951, m := 1, alphaNorm := 14951, kind := WitnessKind.principal, mult := 4 },
  { p := 14969, m := 1, alphaNorm := 14969, kind := WitnessKind.principal, mult := 2 },
  { p := 15013, m := 1, alphaNorm := 15013, kind := WitnessKind.principal, mult := 1 },
  { p := 15053, m := 1, alphaNorm := 15053, kind := WitnessKind.principal, mult := 2 },
  { p := 15061, m := 1, alphaNorm := 15061, kind := WitnessKind.principal, mult := 1 },
  { p := 15073, m := 1, alphaNorm := 15073, kind := WitnessKind.principal, mult := 1 },
  { p := 15077, m := 1, alphaNorm := 15077, kind := WitnessKind.principal, mult := 1 },
  { p := 15083, m := 1, alphaNorm := 15083, kind := WitnessKind.principal, mult := 3 },
  { p := 15101, m := 1, alphaNorm := 15101, kind := WitnessKind.principal, mult := 2 },
  { p := 15107, m := 1, alphaNorm := 15107, kind := WitnessKind.principal, mult := 2 },
  { p := 15131, m := 1, alphaNorm := 15131, kind := WitnessKind.principal, mult := 1 },
  { p := 15139, m := 1, alphaNorm := 15139, kind := WitnessKind.principal, mult := 1 },
  { p := 15161, m := 1, alphaNorm := 15161, kind := WitnessKind.principal, mult := 1 },
  { p := 15173, m := 1, alphaNorm := 15173, kind := WitnessKind.principal, mult := 3 },
  { p := 15193, m := 1, alphaNorm := 15193, kind := WitnessKind.principal, mult := 1 },
  { p := 15199, m := 1, alphaNorm := 15199, kind := WitnessKind.principal, mult := 1 },
  { p := 15217, m := 1, alphaNorm := 15217, kind := WitnessKind.principal, mult := 3 },
  { p := 15227, m := 1, alphaNorm := 15227, kind := WitnessKind.principal, mult := 1 },
  { p := 15233, m := 1, alphaNorm := 15233, kind := WitnessKind.principal, mult := 1 },
  { p := 15241, m := 1, alphaNorm := 15241, kind := WitnessKind.principal, mult := 2 },
  { p := 15259, m := 1, alphaNorm := 15259, kind := WitnessKind.principal, mult := 2 },
  { p := 15263, m := 1, alphaNorm := 15263, kind := WitnessKind.principal, mult := 1 },
  { p := 15269, m := 1, alphaNorm := 15269, kind := WitnessKind.principal, mult := 4 },
  { p := 15271, m := 1, alphaNorm := 15271, kind := WitnessKind.principal, mult := 2 },
  { p := 15277, m := 1, alphaNorm := 15277, kind := WitnessKind.principal, mult := 1 },
  { p := 15287, m := 1, alphaNorm := 15287, kind := WitnessKind.principal, mult := 1 },
  { p := 15289, m := 1, alphaNorm := 15289, kind := WitnessKind.principal, mult := 2 },
  { p := 15299, m := 1, alphaNorm := 15299, kind := WitnessKind.principal, mult := 1 },
  { p := 15307, m := 1, alphaNorm := 15307, kind := WitnessKind.principal, mult := 1 },
  { p := 15313, m := 1, alphaNorm := 15313, kind := WitnessKind.principal, mult := 1 },
  { p := 15319, m := 1, alphaNorm := 15319, kind := WitnessKind.principal, mult := 1 },
  { p := 15329, m := 1, alphaNorm := 15329, kind := WitnessKind.principal, mult := 1 },
  { p := 15331, m := 1, alphaNorm := 15331, kind := WitnessKind.principal, mult := 1 },
  { p := 15349, m := 1, alphaNorm := 15349, kind := WitnessKind.principal, mult := 1 },
  { p := 15359, m := 1, alphaNorm := 15359, kind := WitnessKind.principal, mult := 2 },
  { p := 15373, m := 1, alphaNorm := 15373, kind := WitnessKind.principal, mult := 1 },
  { p := 15383, m := 1, alphaNorm := 15383, kind := WitnessKind.principal, mult := 3 },
  { p := 15401, m := 1, alphaNorm := 15401, kind := WitnessKind.principal, mult := 2 }
]

def witnessesChunk23 : List BDDFWitness :=
[
  { p := 15413, m := 1, alphaNorm := 15413, kind := WitnessKind.principal, mult := 1 },
  { p := 15427, m := 1, alphaNorm := 15427, kind := WitnessKind.principal, mult := 1 },
  { p := 15439, m := 1, alphaNorm := 15439, kind := WitnessKind.principal, mult := 1 },
  { p := 15451, m := 1, alphaNorm := 15451, kind := WitnessKind.principal, mult := 3 },
  { p := 15467, m := 1, alphaNorm := 15467, kind := WitnessKind.principal, mult := 2 },
  { p := 15493, m := 1, alphaNorm := 15493, kind := WitnessKind.principal, mult := 2 },
  { p := 15511, m := 1, alphaNorm := 15511, kind := WitnessKind.principal, mult := 2 },
  { p := 15541, m := 1, alphaNorm := 15541, kind := WitnessKind.principal, mult := 1 },
  { p := 15569, m := 1, alphaNorm := 15569, kind := WitnessKind.principal, mult := 1 },
  { p := 15581, m := 1, alphaNorm := 15581, kind := WitnessKind.principal, mult := 1 },
  { p := 15601, m := 1, alphaNorm := 15601, kind := WitnessKind.principal, mult := 1 },
  { p := 15607, m := 1, alphaNorm := 15607, kind := WitnessKind.principal, mult := 1 },
  { p := 15619, m := 1, alphaNorm := 15619, kind := WitnessKind.principal, mult := 2 },
  { p := 15629, m := 1, alphaNorm := 15629, kind := WitnessKind.principal, mult := 1 },
  { p := 15641, m := 1, alphaNorm := 15641, kind := WitnessKind.principal, mult := 1 },
  { p := 15643, m := 1, alphaNorm := 15643, kind := WitnessKind.principal, mult := 1 },
  { p := 15647, m := 1, alphaNorm := 15647, kind := WitnessKind.principal, mult := 1 },
  { p := 15671, m := 1, alphaNorm := 15671, kind := WitnessKind.principal, mult := 1 },
  { p := 15727, m := 1, alphaNorm := 15727, kind := WitnessKind.principal, mult := 4 },
  { p := 15733, m := 1, alphaNorm := 15733, kind := WitnessKind.principal, mult := 3 },
  { p := 15739, m := 1, alphaNorm := 15739, kind := WitnessKind.principal, mult := 1 },
  { p := 15749, m := 1, alphaNorm := 15749, kind := WitnessKind.principal, mult := 1 },
  { p := 15761, m := 1, alphaNorm := 15761, kind := WitnessKind.principal, mult := 1 },
  { p := 15773, m := 1, alphaNorm := 15773, kind := WitnessKind.principal, mult := 3 },
  { p := 15787, m := 1, alphaNorm := 15787, kind := WitnessKind.principal, mult := 2 },
  { p := 15809, m := 1, alphaNorm := 15809, kind := WitnessKind.principal, mult := 1 },
  { p := 15817, m := 1, alphaNorm := 15817, kind := WitnessKind.principal, mult := 2 },
  { p := 15823, m := 1, alphaNorm := 15823, kind := WitnessKind.principal, mult := 1 },
  { p := 15859, m := 1, alphaNorm := 15859, kind := WitnessKind.principal, mult := 1 },
  { p := 15889, m := 1, alphaNorm := 15889, kind := WitnessKind.principal, mult := 1 },
  { p := 15923, m := 1, alphaNorm := 15923, kind := WitnessKind.principal, mult := 2 },
  { p := 15937, m := 1, alphaNorm := 15937, kind := WitnessKind.principal, mult := 2 },
  { p := 16001, m := 1, alphaNorm := 16001, kind := WitnessKind.principal, mult := 3 },
  { p := 16007, m := 1, alphaNorm := 16007, kind := WitnessKind.principal, mult := 1 },
  { p := 16057, m := 1, alphaNorm := 16057, kind := WitnessKind.principal, mult := 3 },
  { p := 16063, m := 1, alphaNorm := 16063, kind := WitnessKind.principal, mult := 2 },
  { p := 16073, m := 1, alphaNorm := 16073, kind := WitnessKind.principal, mult := 2 }
]

def witnessesC13sub : List BDDFWitness :=
  witnessesChunk0 ++ witnessesChunk1 ++ witnessesChunk2 ++ witnessesChunk3 ++ witnessesChunk4 ++ witnessesChunk5 ++ witnessesChunk6 ++ witnessesChunk7 ++ witnessesChunk8 ++ witnessesChunk9 ++ witnessesChunk10 ++ witnessesChunk11 ++ witnessesChunk12 ++ witnessesChunk13 ++ witnessesChunk14 ++ witnessesChunk15 ++ witnessesChunk16 ++ witnessesChunk17 ++ witnessesChunk18 ++ witnessesChunk19 ++ witnessesChunk20 ++ witnessesChunk21 ++ witnessesChunk22 ++ witnessesChunk23

def certC13sub : BDDFCertData :=
  { n := 25
    r1 := 1
    d := 512
    B := 8
    logDK_num := 105251684
    logDK_den := 1000000
    M := 195
    g := fun i => min (i.val + 1) (min (195 - i.val) 65)
    h_num := 1
    h_den := 2
    logTerms := 8
    witnesses := witnessesC13sub }

example : certC13sub.witnesses.length = 1187 := by decide +kernel
example : certC13sub.witnesses.all checkWitnessValid = true := by
  decide +kernel
example : 2 + certC13sub.B ≤ 13 - 3 := by decide
example : certC13sub.d = 2 ^ (certC13sub.B + 1) := by decide

theorem ceilFP_certC13sub :
    poitouCeilingUpperFPK certC13sub = 28245526 := by
  decide +kernel

theorem chunkFP0 :
    witnessesChunk0.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) 0 = 13833855 := by
  decide +kernel

theorem chunkFP0' (acc : ℤ) :
    witnessesChunk0.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) acc = acc + 13833855 := by
  rw [foldl_add_init, chunkFP0]

theorem chunkFP1 :
    witnessesChunk1.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) 0 = 3821572 := by
  decide +kernel

theorem chunkFP1' (acc : ℤ) :
    witnessesChunk1.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) acc = acc + 3821572 := by
  rw [foldl_add_init, chunkFP1]

theorem chunkFP2 :
    witnessesChunk2.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) 0 = 2007704 := by
  decide +kernel

theorem chunkFP2' (acc : ℤ) :
    witnessesChunk2.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) acc = acc + 2007704 := by
  rw [foldl_add_init, chunkFP2]

theorem chunkFP3 :
    witnessesChunk3.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) 0 = 1409247 := by
  decide +kernel

theorem chunkFP3' (acc : ℤ) :
    witnessesChunk3.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) acc = acc + 1409247 := by
  rw [foldl_add_init, chunkFP3]

theorem chunkFP4 :
    witnessesChunk4.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) 0 = 926997 := by
  decide +kernel

theorem chunkFP4' (acc : ℤ) :
    witnessesChunk4.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) acc = acc + 926997 := by
  rw [foldl_add_init, chunkFP4]

theorem chunkFP5 :
    witnessesChunk5.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) 0 = 892579 := by
  decide +kernel

theorem chunkFP5' (acc : ℤ) :
    witnessesChunk5.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) acc = acc + 892579 := by
  rw [foldl_add_init, chunkFP5]

theorem chunkFP6 :
    witnessesChunk6.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) 0 = 749228 := by
  decide +kernel

theorem chunkFP6' (acc : ℤ) :
    witnessesChunk6.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) acc = acc + 749228 := by
  rw [foldl_add_init, chunkFP6]

theorem chunkFP7 :
    witnessesChunk7.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) 0 = 607677 := by
  decide +kernel

theorem chunkFP7' (acc : ℤ) :
    witnessesChunk7.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) acc = acc + 607677 := by
  rw [foldl_add_init, chunkFP7]

theorem chunkFP8 :
    witnessesChunk8.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) 0 = 617075 := by
  decide +kernel

theorem chunkFP8' (acc : ℤ) :
    witnessesChunk8.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) acc = acc + 617075 := by
  rw [foldl_add_init, chunkFP8]

theorem chunkFP9 :
    witnessesChunk9.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) 0 = 449574 := by
  decide +kernel

theorem chunkFP9' (acc : ℤ) :
    witnessesChunk9.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) acc = acc + 449574 := by
  rw [foldl_add_init, chunkFP9]

theorem chunkFP10 :
    witnessesChunk10.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) 0 = 460137 := by
  decide +kernel

theorem chunkFP10' (acc : ℤ) :
    witnessesChunk10.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) acc = acc + 460137 := by
  rw [foldl_add_init, chunkFP10]

theorem chunkFP11 :
    witnessesChunk11.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) 0 = 407380 := by
  decide +kernel

theorem chunkFP11' (acc : ℤ) :
    witnessesChunk11.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) acc = acc + 407380 := by
  rw [foldl_add_init, chunkFP11]

theorem chunkFP12 :
    witnessesChunk12.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) 0 = 365620 := by
  decide +kernel

theorem chunkFP12' (acc : ℤ) :
    witnessesChunk12.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) acc = acc + 365620 := by
  rw [foldl_add_init, chunkFP12]

theorem chunkFP13 :
    witnessesChunk13.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) 0 = 336114 := by
  decide +kernel

theorem chunkFP13' (acc : ℤ) :
    witnessesChunk13.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) acc = acc + 336114 := by
  rw [foldl_add_init, chunkFP13]

theorem chunkFP14 :
    witnessesChunk14.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) 0 = 343601 := by
  decide +kernel

theorem chunkFP14' (acc : ℤ) :
    witnessesChunk14.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) acc = acc + 343601 := by
  rw [foldl_add_init, chunkFP14]

theorem chunkFP15 :
    witnessesChunk15.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) 0 = 289719 := by
  decide +kernel

theorem chunkFP15' (acc : ℤ) :
    witnessesChunk15.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) acc = acc + 289719 := by
  rw [foldl_add_init, chunkFP15]

theorem chunkFP16 :
    witnessesChunk16.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) 0 = 287003 := by
  decide +kernel

theorem chunkFP16' (acc : ℤ) :
    witnessesChunk16.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) acc = acc + 287003 := by
  rw [foldl_add_init, chunkFP16]

theorem chunkFP17 :
    witnessesChunk17.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) 0 = 245086 := by
  decide +kernel

theorem chunkFP17' (acc : ℤ) :
    witnessesChunk17.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) acc = acc + 245086 := by
  rw [foldl_add_init, chunkFP17]

theorem chunkFP18 :
    witnessesChunk18.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) 0 = 252515 := by
  decide +kernel

theorem chunkFP18' (acc : ℤ) :
    witnessesChunk18.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) acc = acc + 252515 := by
  rw [foldl_add_init, chunkFP18]

theorem chunkFP19 :
    witnessesChunk19.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) 0 = 201783 := by
  decide +kernel

theorem chunkFP19' (acc : ℤ) :
    witnessesChunk19.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) acc = acc + 201783 := by
  rw [foldl_add_init, chunkFP19]

theorem chunkFP20 :
    witnessesChunk20.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) 0 = 224581 := by
  decide +kernel

theorem chunkFP20' (acc : ℤ) :
    witnessesChunk20.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) acc = acc + 224581 := by
  rw [foldl_add_init, chunkFP20]

theorem chunkFP21 :
    witnessesChunk21.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) 0 = 201869 := by
  decide +kernel

theorem chunkFP21' (acc : ℤ) :
    witnessesChunk21.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) acc = acc + 201869 := by
  rw [foldl_add_init, chunkFP21]

theorem chunkFP22 :
    witnessesChunk22.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) 0 = 219016 := by
  decide +kernel

theorem chunkFP22' (acc : ℤ) :
    witnessesChunk22.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) acc = acc + 219016 := by
  rw [foldl_add_init, chunkFP22]

theorem chunkFP23 :
    witnessesChunk23.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) 0 = 147186 := by
  decide +kernel

theorem chunkFP23' (acc : ℤ) :
    witnessesChunk23.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) acc = acc + 147186 := by
  rw [foldl_add_init, chunkFP23]

theorem weightFP_certC13sub :
    certWeightLowerFPK certC13sub = 29297118 := by
  unfold certWeightLowerFPK
  show witnessesC13sub.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certC13sub w⌋) 0 = 29297118
  unfold witnessesC13sub
  simp only [List.foldl_append, chunkFP0', chunkFP1', chunkFP2', chunkFP3', chunkFP4', chunkFP5', chunkFP6', chunkFP7', chunkFP8', chunkFP9', chunkFP10', chunkFP11', chunkFP12', chunkFP13', chunkFP14', chunkFP15', chunkFP16', chunkFP17', chunkFP18', chunkFP19', chunkFP20', chunkFP21', chunkFP22', chunkFP23']
  norm_num

theorem check_certC13sub : checkBDDFMargin certC13sub = true := by
  unfold checkBDDFMargin
  simp only [Bool.and_eq_true, decide_eq_true_eq]
  refine ⟨⟨⟨?_, ?_⟩, ?_⟩, ?_⟩
  · decide +kernel
  · decide +kernel
  · decide +kernel
  · rw [ceilFP_certC13sub, weightFP_certC13sub]
    norm_num

theorem margin_certC13sub :
    poitouCeilingUpper certC13sub < certWeightLower certC13sub :=
  checkBDDFMargin_spec certC13sub check_certC13sub

theorem delta_le_8_of_linkage_c13sub (K : Type*) [Field K]
    [NumberField K] (deltaClass : ℕ) (ClS : Type*) [AddCommGroup ClS]
    (OK : Type*) [CommRing OK]
    (Sfin : Finset ℕ) (classOf : Ideal OK → ClS)
    (Hknown : AddSubgroup ClS) (fAnalytic : ℝ → ℝ)
    (absNorm : Ideal OK → ℕ)
    (twoRank : ℕ) (discK : ℤ)
    (P A poleIntegral : ℝ)
    (elemAb2 : Type → Prop)
    (splits : Type → Ideal OK → Prop)
    (link : PoitouLinkage K 8 certC13sub deltaClass ClS OK Sfin
      classOf Hknown fAnalytic absNorm twoRank discK
      P A poleIntegral elemAb2 splits) :
    deltaClass ≤ 8 :=
  delta_class_le_of_linkage K 8 certC13sub deltaClass ClS OK
    Sfin classOf Hknown fAnalytic absNorm twoRank discK
    P A poleIntegral elemAb2 splits link check_certC13sub

theorem budget_c13sub (K : Type*) [Field K]
    [NumberField K] (deltaClass : ℕ) (ClS : Type*) [AddCommGroup ClS]
    (OK : Type*) [CommRing OK]
    (Sfin : Finset ℕ) (classOf : Ideal OK → ClS)
    (Hknown : AddSubgroup ClS) (fAnalytic : ℝ → ℝ)
    (absNorm : Ideal OK → ℕ)
    (twoRank : ℕ) (discK : ℤ)
    (P A poleIntegral : ℝ)
    (elemAb2 : Type → Prop)
    (splits : Type → Ideal OK → Prop)
    (link : PoitouLinkage K 8 certC13sub deltaClass ClS OK Sfin
      classOf Hknown fAnalytic absNorm twoRank discK
      P A poleIntegral elemAb2 splits) :
    2 + deltaClass ≤ 13 - 3 :=
  Lane116Poitou.budget_of_linkage K 8 certC13sub deltaClass ClS OK
    Sfin classOf Hknown fAnalytic absNorm twoRank discK
    P A poleIntegral elemAb2 splits link check_certC13sub 2 13
    (by decide)

end LaneNextDeltaC13

#print axioms PoitouBDDF.checkBDDFMargin_spec
#print axioms LaneNextDeltaC13.check_certC13sub
#print axioms LaneNextDeltaC13.margin_certC13sub
#print axioms LaneNextDeltaC13.delta_le_8_of_linkage_c13sub
#print axioms LaneNextDeltaC13.budget_c13sub
