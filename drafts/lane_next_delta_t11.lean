-- lane_next_delta_t11.lean -- chunked hC discharge, t11 priced subset.
-- Base: lane122_poitou_fix.lean verbatim through Lane116Poitou
-- (K kernel-reducible checker; slot 51171411826 EXIT:0 at t10).
-- This fixes the delta2 files' gap: they used the non-K checker,
-- margin was #eval only, and set_option maxRecDepth placement was
-- the prior parse failure. Here: file-level maxRecDepth/
-- maxHeartbeats in base, no set_option after doc comments, subset
-- witnesses literal in 68 chunks of <=50, each chunk fold
-- by decide +kernel, combined via List.foldl_append (t10 pattern).
-- Witnesses: first 3375 of drafts/lane122_delta2_t11.lean verbatim.
-- Exact FP (scale 2^20): W=32475945 C=31427312 margin=1048633.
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

namespace LaneNextDeltaT11

open PoitouBDDF PoitouLinkageNs

def witnessesChunk0 : List BDDFWitness :=
[
  { p := 5, m := 1, alphaNorm := 5, kind := WitnessKind.principal, mult := 1 },
  { p := 11, m := 1, alphaNorm := 11, kind := WitnessKind.principal, mult := 1 },
  { p := 17, m := 1, alphaNorm := 17, kind := WitnessKind.principal, mult := 3 },
  { p := 19, m := 1, alphaNorm := 19, kind := WitnessKind.principal, mult := 2 },
  { p := 29, m := 1, alphaNorm := 29, kind := WitnessKind.principal, mult := 1 },
  { p := 31, m := 1, alphaNorm := 31, kind := WitnessKind.principal, mult := 1 },
  { p := 37, m := 1, alphaNorm := 37, kind := WitnessKind.principal, mult := 2 },
  { p := 41, m := 1, alphaNorm := 41, kind := WitnessKind.principal, mult := 1 },
  { p := 47, m := 1, alphaNorm := 47, kind := WitnessKind.principal, mult := 1 },
  { p := 53, m := 1, alphaNorm := 53, kind := WitnessKind.principal, mult := 1 },
  { p := 59, m := 1, alphaNorm := 59, kind := WitnessKind.principal, mult := 1 },
  { p := 61, m := 1, alphaNorm := 61, kind := WitnessKind.principal, mult := 1 },
  { p := 67, m := 1, alphaNorm := 67, kind := WitnessKind.principal, mult := 1 },
  { p := 71, m := 1, alphaNorm := 71, kind := WitnessKind.principal, mult := 2 },
  { p := 73, m := 1, alphaNorm := 73, kind := WitnessKind.principal, mult := 1 },
  { p := 79, m := 1, alphaNorm := 79, kind := WitnessKind.principal, mult := 1 },
  { p := 83, m := 1, alphaNorm := 83, kind := WitnessKind.principal, mult := 3 },
  { p := 97, m := 1, alphaNorm := 97, kind := WitnessKind.principal, mult := 2 },
  { p := 103, m := 1, alphaNorm := 103, kind := WitnessKind.principal, mult := 1 },
  { p := 113, m := 1, alphaNorm := 113, kind := WitnessKind.principal, mult := 1 },
  { p := 131, m := 1, alphaNorm := 131, kind := WitnessKind.principal, mult := 1 },
  { p := 137, m := 1, alphaNorm := 137, kind := WitnessKind.principal, mult := 1 },
  { p := 139, m := 1, alphaNorm := 139, kind := WitnessKind.principal, mult := 1 },
  { p := 149, m := 1, alphaNorm := 149, kind := WitnessKind.principal, mult := 1 },
  { p := 151, m := 1, alphaNorm := 151, kind := WitnessKind.principal, mult := 1 },
  { p := 157, m := 1, alphaNorm := 157, kind := WitnessKind.principal, mult := 1 },
  { p := 163, m := 1, alphaNorm := 163, kind := WitnessKind.principal, mult := 1 },
  { p := 181, m := 1, alphaNorm := 181, kind := WitnessKind.principal, mult := 1 },
  { p := 197, m := 1, alphaNorm := 197, kind := WitnessKind.principal, mult := 1 },
  { p := 211, m := 1, alphaNorm := 211, kind := WitnessKind.principal, mult := 2 },
  { p := 223, m := 1, alphaNorm := 223, kind := WitnessKind.principal, mult := 1 },
  { p := 227, m := 1, alphaNorm := 227, kind := WitnessKind.principal, mult := 2 },
  { p := 233, m := 1, alphaNorm := 233, kind := WitnessKind.principal, mult := 2 },
  { p := 241, m := 1, alphaNorm := 241, kind := WitnessKind.principal, mult := 2 },
  { p := 251, m := 1, alphaNorm := 251, kind := WitnessKind.principal, mult := 1 },
  { p := 257, m := 1, alphaNorm := 257, kind := WitnessKind.principal, mult := 1 },
  { p := 263, m := 1, alphaNorm := 263, kind := WitnessKind.principal, mult := 1 },
  { p := 277, m := 1, alphaNorm := 277, kind := WitnessKind.principal, mult := 1 },
  { p := 283, m := 1, alphaNorm := 283, kind := WitnessKind.principal, mult := 1 },
  { p := 293, m := 1, alphaNorm := 293, kind := WitnessKind.principal, mult := 1 },
  { p := 317, m := 1, alphaNorm := 317, kind := WitnessKind.principal, mult := 1 },
  { p := 331, m := 1, alphaNorm := 331, kind := WitnessKind.principal, mult := 3 },
  { p := 337, m := 1, alphaNorm := 337, kind := WitnessKind.principal, mult := 2 },
  { p := 349, m := 1, alphaNorm := 349, kind := WitnessKind.principal, mult := 2 },
  { p := 359, m := 1, alphaNorm := 359, kind := WitnessKind.principal, mult := 2 },
  { p := 367, m := 1, alphaNorm := 367, kind := WitnessKind.principal, mult := 1 },
  { p := 373, m := 1, alphaNorm := 373, kind := WitnessKind.principal, mult := 1 },
  { p := 383, m := 1, alphaNorm := 383, kind := WitnessKind.principal, mult := 2 },
  { p := 397, m := 1, alphaNorm := 397, kind := WitnessKind.principal, mult := 1 },
  { p := 401, m := 1, alphaNorm := 401, kind := WitnessKind.principal, mult := 2 }
]

def witnessesChunk1 : List BDDFWitness :=
[
  { p := 409, m := 1, alphaNorm := 409, kind := WitnessKind.principal, mult := 1 },
  { p := 419, m := 1, alphaNorm := 419, kind := WitnessKind.principal, mult := 1 },
  { p := 421, m := 1, alphaNorm := 421, kind := WitnessKind.principal, mult := 1 },
  { p := 431, m := 1, alphaNorm := 431, kind := WitnessKind.principal, mult := 2 },
  { p := 433, m := 1, alphaNorm := 433, kind := WitnessKind.principal, mult := 3 },
  { p := 443, m := 1, alphaNorm := 443, kind := WitnessKind.principal, mult := 1 },
  { p := 449, m := 1, alphaNorm := 449, kind := WitnessKind.principal, mult := 2 },
  { p := 457, m := 1, alphaNorm := 457, kind := WitnessKind.principal, mult := 2 },
  { p := 463, m := 1, alphaNorm := 463, kind := WitnessKind.principal, mult := 2 },
  { p := 479, m := 1, alphaNorm := 479, kind := WitnessKind.principal, mult := 1 },
  { p := 499, m := 1, alphaNorm := 499, kind := WitnessKind.principal, mult := 1 },
  { p := 509, m := 1, alphaNorm := 509, kind := WitnessKind.principal, mult := 1 },
  { p := 521, m := 1, alphaNorm := 521, kind := WitnessKind.principal, mult := 1 },
  { p := 571, m := 1, alphaNorm := 571, kind := WitnessKind.principal, mult := 2 },
  { p := 577, m := 1, alphaNorm := 577, kind := WitnessKind.principal, mult := 1 },
  { p := 587, m := 1, alphaNorm := 587, kind := WitnessKind.principal, mult := 3 },
  { p := 599, m := 1, alphaNorm := 599, kind := WitnessKind.principal, mult := 1 },
  { p := 607, m := 1, alphaNorm := 607, kind := WitnessKind.principal, mult := 1 },
  { p := 613, m := 1, alphaNorm := 613, kind := WitnessKind.principal, mult := 1 },
  { p := 617, m := 1, alphaNorm := 617, kind := WitnessKind.principal, mult := 1 },
  { p := 619, m := 1, alphaNorm := 619, kind := WitnessKind.principal, mult := 2 },
  { p := 631, m := 1, alphaNorm := 631, kind := WitnessKind.principal, mult := 2 },
  { p := 641, m := 1, alphaNorm := 641, kind := WitnessKind.principal, mult := 1 },
  { p := 647, m := 1, alphaNorm := 647, kind := WitnessKind.principal, mult := 1 },
  { p := 659, m := 1, alphaNorm := 659, kind := WitnessKind.principal, mult := 2 },
  { p := 661, m := 1, alphaNorm := 661, kind := WitnessKind.principal, mult := 1 },
  { p := 673, m := 1, alphaNorm := 673, kind := WitnessKind.principal, mult := 2 },
  { p := 677, m := 1, alphaNorm := 677, kind := WitnessKind.principal, mult := 1 },
  { p := 701, m := 1, alphaNorm := 701, kind := WitnessKind.principal, mult := 1 },
  { p := 709, m := 1, alphaNorm := 709, kind := WitnessKind.principal, mult := 2 },
  { p := 727, m := 1, alphaNorm := 727, kind := WitnessKind.principal, mult := 1 },
  { p := 733, m := 1, alphaNorm := 733, kind := WitnessKind.principal, mult := 3 },
  { p := 739, m := 1, alphaNorm := 739, kind := WitnessKind.principal, mult := 1 },
  { p := 751, m := 1, alphaNorm := 751, kind := WitnessKind.principal, mult := 1 },
  { p := 761, m := 1, alphaNorm := 761, kind := WitnessKind.principal, mult := 1 },
  { p := 773, m := 1, alphaNorm := 773, kind := WitnessKind.principal, mult := 3 },
  { p := 797, m := 1, alphaNorm := 797, kind := WitnessKind.principal, mult := 2 },
  { p := 809, m := 1, alphaNorm := 809, kind := WitnessKind.principal, mult := 1 },
  { p := 823, m := 1, alphaNorm := 823, kind := WitnessKind.principal, mult := 3 },
  { p := 827, m := 1, alphaNorm := 827, kind := WitnessKind.principal, mult := 1 },
  { p := 829, m := 1, alphaNorm := 829, kind := WitnessKind.principal, mult := 1 },
  { p := 857, m := 1, alphaNorm := 857, kind := WitnessKind.principal, mult := 1 },
  { p := 859, m := 1, alphaNorm := 859, kind := WitnessKind.principal, mult := 1 },
  { p := 883, m := 1, alphaNorm := 883, kind := WitnessKind.principal, mult := 2 },
  { p := 907, m := 1, alphaNorm := 907, kind := WitnessKind.principal, mult := 1 },
  { p := 911, m := 1, alphaNorm := 911, kind := WitnessKind.principal, mult := 2 },
  { p := 919, m := 1, alphaNorm := 919, kind := WitnessKind.principal, mult := 1 },
  { p := 947, m := 1, alphaNorm := 947, kind := WitnessKind.principal, mult := 2 },
  { p := 967, m := 1, alphaNorm := 967, kind := WitnessKind.principal, mult := 2 },
  { p := 971, m := 1, alphaNorm := 971, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk2 : List BDDFWitness :=
[
  { p := 977, m := 1, alphaNorm := 977, kind := WitnessKind.principal, mult := 2 },
  { p := 983, m := 1, alphaNorm := 983, kind := WitnessKind.principal, mult := 1 },
  { p := 991, m := 1, alphaNorm := 991, kind := WitnessKind.principal, mult := 4 },
  { p := 997, m := 1, alphaNorm := 997, kind := WitnessKind.principal, mult := 2 },
  { p := 1009, m := 1, alphaNorm := 1009, kind := WitnessKind.principal, mult := 1 },
  { p := 1013, m := 1, alphaNorm := 1013, kind := WitnessKind.principal, mult := 2 },
  { p := 1019, m := 1, alphaNorm := 1019, kind := WitnessKind.principal, mult := 3 },
  { p := 1031, m := 1, alphaNorm := 1031, kind := WitnessKind.principal, mult := 1 },
  { p := 1033, m := 1, alphaNorm := 1033, kind := WitnessKind.principal, mult := 2 },
  { p := 1039, m := 1, alphaNorm := 1039, kind := WitnessKind.principal, mult := 3 },
  { p := 1049, m := 1, alphaNorm := 1049, kind := WitnessKind.principal, mult := 1 },
  { p := 1051, m := 1, alphaNorm := 1051, kind := WitnessKind.principal, mult := 1 },
  { p := 1061, m := 1, alphaNorm := 1061, kind := WitnessKind.principal, mult := 1 },
  { p := 1069, m := 1, alphaNorm := 1069, kind := WitnessKind.principal, mult := 2 },
  { p := 1087, m := 1, alphaNorm := 1087, kind := WitnessKind.principal, mult := 1 },
  { p := 1091, m := 1, alphaNorm := 1091, kind := WitnessKind.principal, mult := 1 },
  { p := 1097, m := 1, alphaNorm := 1097, kind := WitnessKind.principal, mult := 5 },
  { p := 1109, m := 1, alphaNorm := 1109, kind := WitnessKind.principal, mult := 2 },
  { p := 1117, m := 1, alphaNorm := 1117, kind := WitnessKind.principal, mult := 2 },
  { p := 1123, m := 1, alphaNorm := 1123, kind := WitnessKind.principal, mult := 2 },
  { p := 1129, m := 1, alphaNorm := 1129, kind := WitnessKind.principal, mult := 1 },
  { p := 1153, m := 1, alphaNorm := 1153, kind := WitnessKind.principal, mult := 2 },
  { p := 1163, m := 1, alphaNorm := 1163, kind := WitnessKind.principal, mult := 1 },
  { p := 1181, m := 1, alphaNorm := 1181, kind := WitnessKind.principal, mult := 1 },
  { p := 1187, m := 1, alphaNorm := 1187, kind := WitnessKind.principal, mult := 3 },
  { p := 1213, m := 1, alphaNorm := 1213, kind := WitnessKind.principal, mult := 1 },
  { p := 1217, m := 1, alphaNorm := 1217, kind := WitnessKind.principal, mult := 1 },
  { p := 1237, m := 1, alphaNorm := 1237, kind := WitnessKind.principal, mult := 1 },
  { p := 1249, m := 1, alphaNorm := 1249, kind := WitnessKind.principal, mult := 1 },
  { p := 1259, m := 1, alphaNorm := 1259, kind := WitnessKind.principal, mult := 1 },
  { p := 1277, m := 1, alphaNorm := 1277, kind := WitnessKind.principal, mult := 2 },
  { p := 1279, m := 1, alphaNorm := 1279, kind := WitnessKind.principal, mult := 1 },
  { p := 1283, m := 1, alphaNorm := 1283, kind := WitnessKind.principal, mult := 2 },
  { p := 1289, m := 1, alphaNorm := 1289, kind := WitnessKind.principal, mult := 1 },
  { p := 1291, m := 1, alphaNorm := 1291, kind := WitnessKind.principal, mult := 2 },
  { p := 1301, m := 1, alphaNorm := 1301, kind := WitnessKind.principal, mult := 1 },
  { p := 1303, m := 1, alphaNorm := 1303, kind := WitnessKind.principal, mult := 1 },
  { p := 1307, m := 1, alphaNorm := 1307, kind := WitnessKind.principal, mult := 2 },
  { p := 1319, m := 1, alphaNorm := 1319, kind := WitnessKind.principal, mult := 2 },
  { p := 1321, m := 1, alphaNorm := 1321, kind := WitnessKind.principal, mult := 4 },
  { p := 1361, m := 1, alphaNorm := 1361, kind := WitnessKind.principal, mult := 1 },
  { p := 1373, m := 1, alphaNorm := 1373, kind := WitnessKind.principal, mult := 2 },
  { p := 1381, m := 1, alphaNorm := 1381, kind := WitnessKind.principal, mult := 1 },
  { p := 1399, m := 1, alphaNorm := 1399, kind := WitnessKind.principal, mult := 3 },
  { p := 1429, m := 1, alphaNorm := 1429, kind := WitnessKind.principal, mult := 1 },
  { p := 1439, m := 1, alphaNorm := 1439, kind := WitnessKind.principal, mult := 1 },
  { p := 1447, m := 1, alphaNorm := 1447, kind := WitnessKind.principal, mult := 2 },
  { p := 1451, m := 1, alphaNorm := 1451, kind := WitnessKind.principal, mult := 1 },
  { p := 1459, m := 1, alphaNorm := 1459, kind := WitnessKind.principal, mult := 1 },
  { p := 1483, m := 1, alphaNorm := 1483, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk3 : List BDDFWitness :=
[
  { p := 1489, m := 1, alphaNorm := 1489, kind := WitnessKind.principal, mult := 1 },
  { p := 1493, m := 1, alphaNorm := 1493, kind := WitnessKind.principal, mult := 2 },
  { p := 1531, m := 1, alphaNorm := 1531, kind := WitnessKind.principal, mult := 1 },
  { p := 1543, m := 1, alphaNorm := 1543, kind := WitnessKind.principal, mult := 1 },
  { p := 1549, m := 1, alphaNorm := 1549, kind := WitnessKind.principal, mult := 2 },
  { p := 1571, m := 1, alphaNorm := 1571, kind := WitnessKind.principal, mult := 2 },
  { p := 1579, m := 1, alphaNorm := 1579, kind := WitnessKind.principal, mult := 1 },
  { p := 1583, m := 1, alphaNorm := 1583, kind := WitnessKind.principal, mult := 1 },
  { p := 1601, m := 1, alphaNorm := 1601, kind := WitnessKind.principal, mult := 1 },
  { p := 1607, m := 1, alphaNorm := 1607, kind := WitnessKind.principal, mult := 1 },
  { p := 1619, m := 1, alphaNorm := 1619, kind := WitnessKind.principal, mult := 1 },
  { p := 1627, m := 1, alphaNorm := 1627, kind := WitnessKind.principal, mult := 1 },
  { p := 1637, m := 1, alphaNorm := 1637, kind := WitnessKind.principal, mult := 2 },
  { p := 1667, m := 1, alphaNorm := 1667, kind := WitnessKind.principal, mult := 1 },
  { p := 1669, m := 1, alphaNorm := 1669, kind := WitnessKind.principal, mult := 1 },
  { p := 1693, m := 1, alphaNorm := 1693, kind := WitnessKind.principal, mult := 3 },
  { p := 1699, m := 1, alphaNorm := 1699, kind := WitnessKind.principal, mult := 1 },
  { p := 1709, m := 1, alphaNorm := 1709, kind := WitnessKind.principal, mult := 1 },
  { p := 1721, m := 1, alphaNorm := 1721, kind := WitnessKind.principal, mult := 2 },
  { p := 1733, m := 1, alphaNorm := 1733, kind := WitnessKind.principal, mult := 1 },
  { p := 1747, m := 1, alphaNorm := 1747, kind := WitnessKind.principal, mult := 1 },
  { p := 1783, m := 1, alphaNorm := 1783, kind := WitnessKind.principal, mult := 1 },
  { p := 1789, m := 1, alphaNorm := 1789, kind := WitnessKind.principal, mult := 1 },
  { p := 1831, m := 1, alphaNorm := 1831, kind := WitnessKind.principal, mult := 4 },
  { p := 1861, m := 1, alphaNorm := 1861, kind := WitnessKind.principal, mult := 1 },
  { p := 1877, m := 1, alphaNorm := 1877, kind := WitnessKind.principal, mult := 1 },
  { p := 1889, m := 1, alphaNorm := 1889, kind := WitnessKind.principal, mult := 1 },
  { p := 1907, m := 1, alphaNorm := 1907, kind := WitnessKind.principal, mult := 1 },
  { p := 1931, m := 1, alphaNorm := 1931, kind := WitnessKind.principal, mult := 1 },
  { p := 1997, m := 1, alphaNorm := 1997, kind := WitnessKind.principal, mult := 2 },
  { p := 1999, m := 1, alphaNorm := 1999, kind := WitnessKind.principal, mult := 1 },
  { p := 2003, m := 1, alphaNorm := 2003, kind := WitnessKind.principal, mult := 4 },
  { p := 2011, m := 1, alphaNorm := 2011, kind := WitnessKind.principal, mult := 3 },
  { p := 2017, m := 1, alphaNorm := 2017, kind := WitnessKind.principal, mult := 1 },
  { p := 2029, m := 1, alphaNorm := 2029, kind := WitnessKind.principal, mult := 4 },
  { p := 2039, m := 1, alphaNorm := 2039, kind := WitnessKind.principal, mult := 2 },
  { p := 2053, m := 1, alphaNorm := 2053, kind := WitnessKind.principal, mult := 2 },
  { p := 2063, m := 1, alphaNorm := 2063, kind := WitnessKind.principal, mult := 2 },
  { p := 2069, m := 1, alphaNorm := 2069, kind := WitnessKind.principal, mult := 1 },
  { p := 2081, m := 1, alphaNorm := 2081, kind := WitnessKind.principal, mult := 2 },
  { p := 2083, m := 1, alphaNorm := 2083, kind := WitnessKind.principal, mult := 1 },
  { p := 2087, m := 1, alphaNorm := 2087, kind := WitnessKind.principal, mult := 1 },
  { p := 2111, m := 1, alphaNorm := 2111, kind := WitnessKind.principal, mult := 3 },
  { p := 2143, m := 1, alphaNorm := 2143, kind := WitnessKind.principal, mult := 4 },
  { p := 2179, m := 1, alphaNorm := 2179, kind := WitnessKind.principal, mult := 1 },
  { p := 2203, m := 1, alphaNorm := 2203, kind := WitnessKind.principal, mult := 3 },
  { p := 2207, m := 1, alphaNorm := 2207, kind := WitnessKind.principal, mult := 2 },
  { p := 2221, m := 1, alphaNorm := 2221, kind := WitnessKind.principal, mult := 2 },
  { p := 2237, m := 1, alphaNorm := 2237, kind := WitnessKind.principal, mult := 2 },
  { p := 2239, m := 1, alphaNorm := 2239, kind := WitnessKind.principal, mult := 2 }
]

def witnessesChunk4 : List BDDFWitness :=
[
  { p := 2243, m := 1, alphaNorm := 2243, kind := WitnessKind.principal, mult := 1 },
  { p := 2251, m := 1, alphaNorm := 2251, kind := WitnessKind.principal, mult := 1 },
  { p := 2267, m := 1, alphaNorm := 2267, kind := WitnessKind.principal, mult := 1 },
  { p := 2281, m := 1, alphaNorm := 2281, kind := WitnessKind.principal, mult := 2 },
  { p := 2287, m := 1, alphaNorm := 2287, kind := WitnessKind.principal, mult := 1 },
  { p := 2297, m := 1, alphaNorm := 2297, kind := WitnessKind.principal, mult := 3 },
  { p := 2311, m := 1, alphaNorm := 2311, kind := WitnessKind.principal, mult := 2 },
  { p := 2333, m := 1, alphaNorm := 2333, kind := WitnessKind.principal, mult := 2 },
  { p := 2341, m := 1, alphaNorm := 2341, kind := WitnessKind.principal, mult := 2 },
  { p := 2351, m := 1, alphaNorm := 2351, kind := WitnessKind.principal, mult := 3 },
  { p := 2371, m := 1, alphaNorm := 2371, kind := WitnessKind.principal, mult := 1 },
  { p := 2381, m := 1, alphaNorm := 2381, kind := WitnessKind.principal, mult := 2 },
  { p := 2399, m := 1, alphaNorm := 2399, kind := WitnessKind.principal, mult := 1 },
  { p := 2411, m := 1, alphaNorm := 2411, kind := WitnessKind.principal, mult := 1 },
  { p := 2417, m := 1, alphaNorm := 2417, kind := WitnessKind.principal, mult := 1 },
  { p := 2437, m := 1, alphaNorm := 2437, kind := WitnessKind.principal, mult := 1 },
  { p := 2441, m := 1, alphaNorm := 2441, kind := WitnessKind.principal, mult := 4 },
  { p := 2447, m := 1, alphaNorm := 2447, kind := WitnessKind.principal, mult := 1 },
  { p := 2467, m := 1, alphaNorm := 2467, kind := WitnessKind.principal, mult := 3 },
  { p := 2473, m := 1, alphaNorm := 2473, kind := WitnessKind.principal, mult := 1 },
  { p := 2477, m := 1, alphaNorm := 2477, kind := WitnessKind.principal, mult := 1 },
  { p := 2503, m := 1, alphaNorm := 2503, kind := WitnessKind.principal, mult := 1 },
  { p := 2543, m := 1, alphaNorm := 2543, kind := WitnessKind.principal, mult := 1 },
  { p := 2549, m := 1, alphaNorm := 2549, kind := WitnessKind.principal, mult := 2 },
  { p := 2551, m := 1, alphaNorm := 2551, kind := WitnessKind.principal, mult := 1 },
  { p := 2557, m := 1, alphaNorm := 2557, kind := WitnessKind.principal, mult := 1 },
  { p := 2579, m := 1, alphaNorm := 2579, kind := WitnessKind.principal, mult := 1 },
  { p := 2593, m := 1, alphaNorm := 2593, kind := WitnessKind.principal, mult := 1 },
  { p := 2609, m := 1, alphaNorm := 2609, kind := WitnessKind.principal, mult := 1 },
  { p := 2617, m := 1, alphaNorm := 2617, kind := WitnessKind.principal, mult := 2 },
  { p := 2647, m := 1, alphaNorm := 2647, kind := WitnessKind.principal, mult := 1 },
  { p := 2657, m := 1, alphaNorm := 2657, kind := WitnessKind.principal, mult := 1 },
  { p := 2677, m := 1, alphaNorm := 2677, kind := WitnessKind.principal, mult := 2 },
  { p := 2683, m := 1, alphaNorm := 2683, kind := WitnessKind.principal, mult := 2 },
  { p := 2687, m := 1, alphaNorm := 2687, kind := WitnessKind.principal, mult := 1 },
  { p := 2699, m := 1, alphaNorm := 2699, kind := WitnessKind.principal, mult := 2 },
  { p := 2713, m := 1, alphaNorm := 2713, kind := WitnessKind.principal, mult := 1 },
  { p := 2719, m := 1, alphaNorm := 2719, kind := WitnessKind.principal, mult := 1 },
  { p := 2741, m := 1, alphaNorm := 2741, kind := WitnessKind.principal, mult := 2 },
  { p := 2749, m := 1, alphaNorm := 2749, kind := WitnessKind.principal, mult := 1 },
  { p := 2767, m := 1, alphaNorm := 2767, kind := WitnessKind.principal, mult := 1 },
  { p := 2791, m := 1, alphaNorm := 2791, kind := WitnessKind.principal, mult := 1 },
  { p := 2797, m := 1, alphaNorm := 2797, kind := WitnessKind.principal, mult := 1 },
  { p := 2819, m := 1, alphaNorm := 2819, kind := WitnessKind.principal, mult := 2 },
  { p := 2833, m := 1, alphaNorm := 2833, kind := WitnessKind.principal, mult := 2 },
  { p := 2837, m := 1, alphaNorm := 2837, kind := WitnessKind.principal, mult := 1 },
  { p := 2851, m := 1, alphaNorm := 2851, kind := WitnessKind.principal, mult := 2 },
  { p := 2857, m := 1, alphaNorm := 2857, kind := WitnessKind.principal, mult := 1 },
  { p := 2861, m := 1, alphaNorm := 2861, kind := WitnessKind.principal, mult := 1 },
  { p := 2903, m := 1, alphaNorm := 2903, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk5 : List BDDFWitness :=
[
  { p := 2909, m := 1, alphaNorm := 2909, kind := WitnessKind.principal, mult := 5 },
  { p := 2917, m := 1, alphaNorm := 2917, kind := WitnessKind.principal, mult := 3 },
  { p := 2939, m := 1, alphaNorm := 2939, kind := WitnessKind.principal, mult := 1 },
  { p := 2957, m := 1, alphaNorm := 2957, kind := WitnessKind.principal, mult := 2 },
  { p := 2963, m := 1, alphaNorm := 2963, kind := WitnessKind.principal, mult := 1 },
  { p := 2969, m := 1, alphaNorm := 2969, kind := WitnessKind.principal, mult := 2 },
  { p := 2971, m := 1, alphaNorm := 2971, kind := WitnessKind.principal, mult := 3 },
  { p := 2999, m := 1, alphaNorm := 2999, kind := WitnessKind.principal, mult := 2 },
  { p := 3041, m := 1, alphaNorm := 3041, kind := WitnessKind.principal, mult := 1 },
  { p := 3061, m := 1, alphaNorm := 3061, kind := WitnessKind.principal, mult := 4 },
  { p := 3067, m := 1, alphaNorm := 3067, kind := WitnessKind.principal, mult := 1 },
  { p := 3079, m := 1, alphaNorm := 3079, kind := WitnessKind.principal, mult := 1 },
  { p := 3089, m := 1, alphaNorm := 3089, kind := WitnessKind.principal, mult := 1 },
  { p := 3121, m := 1, alphaNorm := 3121, kind := WitnessKind.principal, mult := 2 },
  { p := 3137, m := 1, alphaNorm := 3137, kind := WitnessKind.principal, mult := 1 },
  { p := 3167, m := 1, alphaNorm := 3167, kind := WitnessKind.principal, mult := 4 },
  { p := 3169, m := 1, alphaNorm := 3169, kind := WitnessKind.principal, mult := 1 },
  { p := 3181, m := 1, alphaNorm := 3181, kind := WitnessKind.principal, mult := 2 },
  { p := 3187, m := 1, alphaNorm := 3187, kind := WitnessKind.principal, mult := 2 },
  { p := 3191, m := 1, alphaNorm := 3191, kind := WitnessKind.principal, mult := 1 },
  { p := 3203, m := 1, alphaNorm := 3203, kind := WitnessKind.principal, mult := 2 },
  { p := 3209, m := 1, alphaNorm := 3209, kind := WitnessKind.principal, mult := 2 },
  { p := 3217, m := 1, alphaNorm := 3217, kind := WitnessKind.principal, mult := 1 },
  { p := 3229, m := 1, alphaNorm := 3229, kind := WitnessKind.principal, mult := 1 },
  { p := 3257, m := 1, alphaNorm := 3257, kind := WitnessKind.principal, mult := 2 },
  { p := 3259, m := 1, alphaNorm := 3259, kind := WitnessKind.principal, mult := 4 },
  { p := 3271, m := 1, alphaNorm := 3271, kind := WitnessKind.principal, mult := 1 },
  { p := 3301, m := 1, alphaNorm := 3301, kind := WitnessKind.principal, mult := 2 },
  { p := 3307, m := 1, alphaNorm := 3307, kind := WitnessKind.principal, mult := 1 },
  { p := 3313, m := 1, alphaNorm := 3313, kind := WitnessKind.principal, mult := 2 },
  { p := 3319, m := 1, alphaNorm := 3319, kind := WitnessKind.principal, mult := 2 },
  { p := 3323, m := 1, alphaNorm := 3323, kind := WitnessKind.principal, mult := 2 },
  { p := 3331, m := 1, alphaNorm := 3331, kind := WitnessKind.principal, mult := 2 },
  { p := 3343, m := 1, alphaNorm := 3343, kind := WitnessKind.principal, mult := 1 },
  { p := 3347, m := 1, alphaNorm := 3347, kind := WitnessKind.principal, mult := 1 },
  { p := 3359, m := 1, alphaNorm := 3359, kind := WitnessKind.principal, mult := 2 },
  { p := 3371, m := 1, alphaNorm := 3371, kind := WitnessKind.principal, mult := 2 },
  { p := 3373, m := 1, alphaNorm := 3373, kind := WitnessKind.principal, mult := 1 },
  { p := 3433, m := 1, alphaNorm := 3433, kind := WitnessKind.principal, mult := 2 },
  { p := 3449, m := 1, alphaNorm := 3449, kind := WitnessKind.principal, mult := 1 },
  { p := 3457, m := 1, alphaNorm := 3457, kind := WitnessKind.principal, mult := 1 },
  { p := 3467, m := 1, alphaNorm := 3467, kind := WitnessKind.principal, mult := 1 },
  { p := 3491, m := 1, alphaNorm := 3491, kind := WitnessKind.principal, mult := 2 },
  { p := 3499, m := 1, alphaNorm := 3499, kind := WitnessKind.principal, mult := 1 },
  { p := 3511, m := 1, alphaNorm := 3511, kind := WitnessKind.principal, mult := 1 },
  { p := 3529, m := 1, alphaNorm := 3529, kind := WitnessKind.principal, mult := 1 },
  { p := 3533, m := 1, alphaNorm := 3533, kind := WitnessKind.principal, mult := 4 },
  { p := 3539, m := 1, alphaNorm := 3539, kind := WitnessKind.principal, mult := 3 },
  { p := 3541, m := 1, alphaNorm := 3541, kind := WitnessKind.principal, mult := 3 },
  { p := 3547, m := 1, alphaNorm := 3547, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk6 : List BDDFWitness :=
[
  { p := 3559, m := 1, alphaNorm := 3559, kind := WitnessKind.principal, mult := 3 },
  { p := 3583, m := 1, alphaNorm := 3583, kind := WitnessKind.principal, mult := 1 },
  { p := 3593, m := 1, alphaNorm := 3593, kind := WitnessKind.principal, mult := 1 },
  { p := 3607, m := 1, alphaNorm := 3607, kind := WitnessKind.principal, mult := 1 },
  { p := 3613, m := 1, alphaNorm := 3613, kind := WitnessKind.principal, mult := 1 },
  { p := 3623, m := 1, alphaNorm := 3623, kind := WitnessKind.principal, mult := 1 },
  { p := 3631, m := 1, alphaNorm := 3631, kind := WitnessKind.principal, mult := 1 },
  { p := 3637, m := 1, alphaNorm := 3637, kind := WitnessKind.principal, mult := 1 },
  { p := 3643, m := 1, alphaNorm := 3643, kind := WitnessKind.principal, mult := 4 },
  { p := 3659, m := 1, alphaNorm := 3659, kind := WitnessKind.principal, mult := 1 },
  { p := 3677, m := 1, alphaNorm := 3677, kind := WitnessKind.principal, mult := 1 },
  { p := 3697, m := 1, alphaNorm := 3697, kind := WitnessKind.principal, mult := 2 },
  { p := 3701, m := 1, alphaNorm := 3701, kind := WitnessKind.principal, mult := 2 },
  { p := 3709, m := 1, alphaNorm := 3709, kind := WitnessKind.principal, mult := 1 },
  { p := 3719, m := 1, alphaNorm := 3719, kind := WitnessKind.principal, mult := 1 },
  { p := 3727, m := 1, alphaNorm := 3727, kind := WitnessKind.principal, mult := 2 },
  { p := 3733, m := 1, alphaNorm := 3733, kind := WitnessKind.principal, mult := 1 },
  { p := 3739, m := 1, alphaNorm := 3739, kind := WitnessKind.principal, mult := 1 },
  { p := 3767, m := 1, alphaNorm := 3767, kind := WitnessKind.principal, mult := 2 },
  { p := 3779, m := 1, alphaNorm := 3779, kind := WitnessKind.principal, mult := 1 },
  { p := 3793, m := 1, alphaNorm := 3793, kind := WitnessKind.principal, mult := 3 },
  { p := 3803, m := 1, alphaNorm := 3803, kind := WitnessKind.principal, mult := 1 },
  { p := 3821, m := 1, alphaNorm := 3821, kind := WitnessKind.principal, mult := 3 },
  { p := 3823, m := 1, alphaNorm := 3823, kind := WitnessKind.principal, mult := 1 },
  { p := 3847, m := 1, alphaNorm := 3847, kind := WitnessKind.principal, mult := 2 },
  { p := 3851, m := 1, alphaNorm := 3851, kind := WitnessKind.principal, mult := 1 },
  { p := 3853, m := 1, alphaNorm := 3853, kind := WitnessKind.principal, mult := 1 },
  { p := 3863, m := 1, alphaNorm := 3863, kind := WitnessKind.principal, mult := 1 },
  { p := 3877, m := 1, alphaNorm := 3877, kind := WitnessKind.principal, mult := 1 },
  { p := 3889, m := 1, alphaNorm := 3889, kind := WitnessKind.principal, mult := 1 },
  { p := 3907, m := 1, alphaNorm := 3907, kind := WitnessKind.principal, mult := 3 },
  { p := 3911, m := 1, alphaNorm := 3911, kind := WitnessKind.principal, mult := 2 },
  { p := 3917, m := 1, alphaNorm := 3917, kind := WitnessKind.principal, mult := 1 },
  { p := 3929, m := 1, alphaNorm := 3929, kind := WitnessKind.principal, mult := 2 },
  { p := 3947, m := 1, alphaNorm := 3947, kind := WitnessKind.principal, mult := 2 },
  { p := 3967, m := 1, alphaNorm := 3967, kind := WitnessKind.principal, mult := 1 },
  { p := 3989, m := 1, alphaNorm := 3989, kind := WitnessKind.principal, mult := 1 },
  { p := 4003, m := 1, alphaNorm := 4003, kind := WitnessKind.principal, mult := 1 },
  { p := 4007, m := 1, alphaNorm := 4007, kind := WitnessKind.principal, mult := 2 },
  { p := 4013, m := 1, alphaNorm := 4013, kind := WitnessKind.principal, mult := 1 },
  { p := 4021, m := 1, alphaNorm := 4021, kind := WitnessKind.principal, mult := 1 },
  { p := 4027, m := 1, alphaNorm := 4027, kind := WitnessKind.principal, mult := 1 },
  { p := 4057, m := 1, alphaNorm := 4057, kind := WitnessKind.principal, mult := 1 },
  { p := 4079, m := 1, alphaNorm := 4079, kind := WitnessKind.principal, mult := 2 },
  { p := 4091, m := 1, alphaNorm := 4091, kind := WitnessKind.principal, mult := 4 },
  { p := 4099, m := 1, alphaNorm := 4099, kind := WitnessKind.principal, mult := 2 },
  { p := 4111, m := 1, alphaNorm := 4111, kind := WitnessKind.principal, mult := 2 },
  { p := 4127, m := 1, alphaNorm := 4127, kind := WitnessKind.principal, mult := 1 },
  { p := 4129, m := 1, alphaNorm := 4129, kind := WitnessKind.principal, mult := 1 },
  { p := 4139, m := 1, alphaNorm := 4139, kind := WitnessKind.principal, mult := 2 }
]

def witnessesChunk7 : List BDDFWitness :=
[
  { p := 4153, m := 1, alphaNorm := 4153, kind := WitnessKind.principal, mult := 1 },
  { p := 4157, m := 1, alphaNorm := 4157, kind := WitnessKind.principal, mult := 1 },
  { p := 4159, m := 1, alphaNorm := 4159, kind := WitnessKind.principal, mult := 2 },
  { p := 4201, m := 1, alphaNorm := 4201, kind := WitnessKind.principal, mult := 2 },
  { p := 4217, m := 1, alphaNorm := 4217, kind := WitnessKind.principal, mult := 2 },
  { p := 4219, m := 1, alphaNorm := 4219, kind := WitnessKind.principal, mult := 2 },
  { p := 4231, m := 1, alphaNorm := 4231, kind := WitnessKind.principal, mult := 6 },
  { p := 4241, m := 1, alphaNorm := 4241, kind := WitnessKind.principal, mult := 3 },
  { p := 4243, m := 1, alphaNorm := 4243, kind := WitnessKind.principal, mult := 2 },
  { p := 4259, m := 1, alphaNorm := 4259, kind := WitnessKind.principal, mult := 2 },
  { p := 4271, m := 1, alphaNorm := 4271, kind := WitnessKind.principal, mult := 1 },
  { p := 4273, m := 1, alphaNorm := 4273, kind := WitnessKind.principal, mult := 1 },
  { p := 4283, m := 1, alphaNorm := 4283, kind := WitnessKind.principal, mult := 1 },
  { p := 4289, m := 1, alphaNorm := 4289, kind := WitnessKind.principal, mult := 1 },
  { p := 4297, m := 1, alphaNorm := 4297, kind := WitnessKind.principal, mult := 1 },
  { p := 4337, m := 1, alphaNorm := 4337, kind := WitnessKind.principal, mult := 1 },
  { p := 4339, m := 1, alphaNorm := 4339, kind := WitnessKind.principal, mult := 1 },
  { p := 4357, m := 1, alphaNorm := 4357, kind := WitnessKind.principal, mult := 1 },
  { p := 4363, m := 1, alphaNorm := 4363, kind := WitnessKind.principal, mult := 1 },
  { p := 4391, m := 1, alphaNorm := 4391, kind := WitnessKind.principal, mult := 1 },
  { p := 4421, m := 1, alphaNorm := 4421, kind := WitnessKind.principal, mult := 1 },
  { p := 4423, m := 1, alphaNorm := 4423, kind := WitnessKind.principal, mult := 1 },
  { p := 4447, m := 1, alphaNorm := 4447, kind := WitnessKind.principal, mult := 1 },
  { p := 4451, m := 1, alphaNorm := 4451, kind := WitnessKind.principal, mult := 2 },
  { p := 4457, m := 1, alphaNorm := 4457, kind := WitnessKind.principal, mult := 1 },
  { p := 4463, m := 1, alphaNorm := 4463, kind := WitnessKind.principal, mult := 2 },
  { p := 4481, m := 1, alphaNorm := 4481, kind := WitnessKind.principal, mult := 1 },
  { p := 4493, m := 1, alphaNorm := 4493, kind := WitnessKind.principal, mult := 1 },
  { p := 4507, m := 1, alphaNorm := 4507, kind := WitnessKind.principal, mult := 1 },
  { p := 4513, m := 1, alphaNorm := 4513, kind := WitnessKind.principal, mult := 4 },
  { p := 4517, m := 1, alphaNorm := 4517, kind := WitnessKind.principal, mult := 1 },
  { p := 4519, m := 1, alphaNorm := 4519, kind := WitnessKind.principal, mult := 1 },
  { p := 4547, m := 1, alphaNorm := 4547, kind := WitnessKind.principal, mult := 2 },
  { p := 4597, m := 1, alphaNorm := 4597, kind := WitnessKind.principal, mult := 1 },
  { p := 4603, m := 1, alphaNorm := 4603, kind := WitnessKind.principal, mult := 1 },
  { p := 4639, m := 1, alphaNorm := 4639, kind := WitnessKind.principal, mult := 2 },
  { p := 4651, m := 1, alphaNorm := 4651, kind := WitnessKind.principal, mult := 2 },
  { p := 4663, m := 1, alphaNorm := 4663, kind := WitnessKind.principal, mult := 2 },
  { p := 4673, m := 1, alphaNorm := 4673, kind := WitnessKind.principal, mult := 1 },
  { p := 4679, m := 1, alphaNorm := 4679, kind := WitnessKind.principal, mult := 3 },
  { p := 4691, m := 1, alphaNorm := 4691, kind := WitnessKind.principal, mult := 1 },
  { p := 4703, m := 1, alphaNorm := 4703, kind := WitnessKind.principal, mult := 1 },
  { p := 4721, m := 1, alphaNorm := 4721, kind := WitnessKind.principal, mult := 1 },
  { p := 4723, m := 1, alphaNorm := 4723, kind := WitnessKind.principal, mult := 2 },
  { p := 4729, m := 1, alphaNorm := 4729, kind := WitnessKind.principal, mult := 1 },
  { p := 4733, m := 1, alphaNorm := 4733, kind := WitnessKind.principal, mult := 3 },
  { p := 4751, m := 1, alphaNorm := 4751, kind := WitnessKind.principal, mult := 1 },
  { p := 4783, m := 1, alphaNorm := 4783, kind := WitnessKind.principal, mult := 2 },
  { p := 4789, m := 1, alphaNorm := 4789, kind := WitnessKind.principal, mult := 1 },
  { p := 4793, m := 1, alphaNorm := 4793, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk8 : List BDDFWitness :=
[
  { p := 4799, m := 1, alphaNorm := 4799, kind := WitnessKind.principal, mult := 2 },
  { p := 4801, m := 1, alphaNorm := 4801, kind := WitnessKind.principal, mult := 1 },
  { p := 4813, m := 1, alphaNorm := 4813, kind := WitnessKind.principal, mult := 1 },
  { p := 4861, m := 1, alphaNorm := 4861, kind := WitnessKind.principal, mult := 1 },
  { p := 4871, m := 1, alphaNorm := 4871, kind := WitnessKind.principal, mult := 2 },
  { p := 4889, m := 1, alphaNorm := 4889, kind := WitnessKind.principal, mult := 2 },
  { p := 4931, m := 1, alphaNorm := 4931, kind := WitnessKind.principal, mult := 2 },
  { p := 4937, m := 1, alphaNorm := 4937, kind := WitnessKind.principal, mult := 1 },
  { p := 4943, m := 1, alphaNorm := 4943, kind := WitnessKind.principal, mult := 2 },
  { p := 4957, m := 1, alphaNorm := 4957, kind := WitnessKind.principal, mult := 2 },
  { p := 4967, m := 1, alphaNorm := 4967, kind := WitnessKind.principal, mult := 1 },
  { p := 4969, m := 1, alphaNorm := 4969, kind := WitnessKind.principal, mult := 1 },
  { p := 4973, m := 1, alphaNorm := 4973, kind := WitnessKind.principal, mult := 1 },
  { p := 5003, m := 1, alphaNorm := 5003, kind := WitnessKind.principal, mult := 2 },
  { p := 5011, m := 1, alphaNorm := 5011, kind := WitnessKind.principal, mult := 1 },
  { p := 5023, m := 1, alphaNorm := 5023, kind := WitnessKind.principal, mult := 2 },
  { p := 5039, m := 1, alphaNorm := 5039, kind := WitnessKind.principal, mult := 1 },
  { p := 5051, m := 1, alphaNorm := 5051, kind := WitnessKind.principal, mult := 2 },
  { p := 5087, m := 1, alphaNorm := 5087, kind := WitnessKind.principal, mult := 2 },
  { p := 5099, m := 1, alphaNorm := 5099, kind := WitnessKind.principal, mult := 1 },
  { p := 5107, m := 1, alphaNorm := 5107, kind := WitnessKind.principal, mult := 2 },
  { p := 5113, m := 1, alphaNorm := 5113, kind := WitnessKind.principal, mult := 2 },
  { p := 5119, m := 1, alphaNorm := 5119, kind := WitnessKind.principal, mult := 2 },
  { p := 5153, m := 1, alphaNorm := 5153, kind := WitnessKind.principal, mult := 3 },
  { p := 5167, m := 1, alphaNorm := 5167, kind := WitnessKind.principal, mult := 1 },
  { p := 5171, m := 1, alphaNorm := 5171, kind := WitnessKind.principal, mult := 1 },
  { p := 5189, m := 1, alphaNorm := 5189, kind := WitnessKind.principal, mult := 1 },
  { p := 5197, m := 1, alphaNorm := 5197, kind := WitnessKind.principal, mult := 1 },
  { p := 5227, m := 1, alphaNorm := 5227, kind := WitnessKind.principal, mult := 3 },
  { p := 5231, m := 1, alphaNorm := 5231, kind := WitnessKind.principal, mult := 4 },
  { p := 5237, m := 1, alphaNorm := 5237, kind := WitnessKind.principal, mult := 1 },
  { p := 5261, m := 1, alphaNorm := 5261, kind := WitnessKind.principal, mult := 1 },
  { p := 5279, m := 1, alphaNorm := 5279, kind := WitnessKind.principal, mult := 1 },
  { p := 5297, m := 1, alphaNorm := 5297, kind := WitnessKind.principal, mult := 2 },
  { p := 5303, m := 1, alphaNorm := 5303, kind := WitnessKind.principal, mult := 1 },
  { p := 5309, m := 1, alphaNorm := 5309, kind := WitnessKind.principal, mult := 1 },
  { p := 5323, m := 1, alphaNorm := 5323, kind := WitnessKind.principal, mult := 1 },
  { p := 5333, m := 1, alphaNorm := 5333, kind := WitnessKind.principal, mult := 3 },
  { p := 5347, m := 1, alphaNorm := 5347, kind := WitnessKind.principal, mult := 1 },
  { p := 5351, m := 1, alphaNorm := 5351, kind := WitnessKind.principal, mult := 5 },
  { p := 5381, m := 1, alphaNorm := 5381, kind := WitnessKind.principal, mult := 2 },
  { p := 5387, m := 1, alphaNorm := 5387, kind := WitnessKind.principal, mult := 3 },
  { p := 5399, m := 1, alphaNorm := 5399, kind := WitnessKind.principal, mult := 2 },
  { p := 5417, m := 1, alphaNorm := 5417, kind := WitnessKind.principal, mult := 2 },
  { p := 5449, m := 1, alphaNorm := 5449, kind := WitnessKind.principal, mult := 2 },
  { p := 5471, m := 1, alphaNorm := 5471, kind := WitnessKind.principal, mult := 1 },
  { p := 5477, m := 1, alphaNorm := 5477, kind := WitnessKind.principal, mult := 2 },
  { p := 5483, m := 1, alphaNorm := 5483, kind := WitnessKind.principal, mult := 2 },
  { p := 5501, m := 1, alphaNorm := 5501, kind := WitnessKind.principal, mult := 1 },
  { p := 5519, m := 1, alphaNorm := 5519, kind := WitnessKind.principal, mult := 2 }
]

def witnessesChunk9 : List BDDFWitness :=
[
  { p := 5527, m := 1, alphaNorm := 5527, kind := WitnessKind.principal, mult := 3 },
  { p := 5563, m := 1, alphaNorm := 5563, kind := WitnessKind.principal, mult := 1 },
  { p := 5569, m := 1, alphaNorm := 5569, kind := WitnessKind.principal, mult := 1 },
  { p := 5591, m := 1, alphaNorm := 5591, kind := WitnessKind.principal, mult := 3 },
  { p := 5623, m := 1, alphaNorm := 5623, kind := WitnessKind.principal, mult := 1 },
  { p := 5651, m := 1, alphaNorm := 5651, kind := WitnessKind.principal, mult := 2 },
  { p := 5653, m := 1, alphaNorm := 5653, kind := WitnessKind.principal, mult := 1 },
  { p := 5693, m := 1, alphaNorm := 5693, kind := WitnessKind.principal, mult := 2 },
  { p := 5701, m := 1, alphaNorm := 5701, kind := WitnessKind.principal, mult := 2 },
  { p := 5741, m := 1, alphaNorm := 5741, kind := WitnessKind.principal, mult := 2 },
  { p := 5783, m := 1, alphaNorm := 5783, kind := WitnessKind.principal, mult := 1 },
  { p := 5791, m := 1, alphaNorm := 5791, kind := WitnessKind.principal, mult := 1 },
  { p := 5801, m := 1, alphaNorm := 5801, kind := WitnessKind.principal, mult := 1 },
  { p := 5807, m := 1, alphaNorm := 5807, kind := WitnessKind.principal, mult := 2 },
  { p := 5813, m := 1, alphaNorm := 5813, kind := WitnessKind.principal, mult := 1 },
  { p := 5821, m := 1, alphaNorm := 5821, kind := WitnessKind.principal, mult := 1 },
  { p := 5827, m := 1, alphaNorm := 5827, kind := WitnessKind.principal, mult := 2 },
  { p := 5851, m := 1, alphaNorm := 5851, kind := WitnessKind.principal, mult := 1 },
  { p := 5861, m := 1, alphaNorm := 5861, kind := WitnessKind.principal, mult := 1 },
  { p := 5867, m := 1, alphaNorm := 5867, kind := WitnessKind.principal, mult := 2 },
  { p := 5881, m := 1, alphaNorm := 5881, kind := WitnessKind.principal, mult := 1 },
  { p := 5897, m := 1, alphaNorm := 5897, kind := WitnessKind.principal, mult := 1 },
  { p := 5903, m := 1, alphaNorm := 5903, kind := WitnessKind.principal, mult := 3 },
  { p := 5923, m := 1, alphaNorm := 5923, kind := WitnessKind.principal, mult := 1 },
  { p := 5939, m := 1, alphaNorm := 5939, kind := WitnessKind.principal, mult := 1 },
  { p := 5953, m := 1, alphaNorm := 5953, kind := WitnessKind.principal, mult := 1 },
  { p := 5981, m := 1, alphaNorm := 5981, kind := WitnessKind.principal, mult := 1 },
  { p := 5987, m := 1, alphaNorm := 5987, kind := WitnessKind.principal, mult := 1 },
  { p := 6007, m := 1, alphaNorm := 6007, kind := WitnessKind.principal, mult := 2 },
  { p := 6011, m := 1, alphaNorm := 6011, kind := WitnessKind.principal, mult := 1 },
  { p := 6029, m := 1, alphaNorm := 6029, kind := WitnessKind.principal, mult := 1 },
  { p := 6037, m := 1, alphaNorm := 6037, kind := WitnessKind.principal, mult := 1 },
  { p := 6043, m := 1, alphaNorm := 6043, kind := WitnessKind.principal, mult := 3 },
  { p := 6047, m := 1, alphaNorm := 6047, kind := WitnessKind.principal, mult := 2 },
  { p := 6053, m := 1, alphaNorm := 6053, kind := WitnessKind.principal, mult := 1 },
  { p := 6067, m := 1, alphaNorm := 6067, kind := WitnessKind.principal, mult := 2 },
  { p := 6073, m := 1, alphaNorm := 6073, kind := WitnessKind.principal, mult := 3 },
  { p := 6091, m := 1, alphaNorm := 6091, kind := WitnessKind.principal, mult := 1 },
  { p := 6121, m := 1, alphaNorm := 6121, kind := WitnessKind.principal, mult := 1 },
  { p := 6131, m := 1, alphaNorm := 6131, kind := WitnessKind.principal, mult := 1 },
  { p := 6143, m := 1, alphaNorm := 6143, kind := WitnessKind.principal, mult := 2 },
  { p := 6151, m := 1, alphaNorm := 6151, kind := WitnessKind.principal, mult := 1 },
  { p := 6163, m := 1, alphaNorm := 6163, kind := WitnessKind.principal, mult := 2 },
  { p := 6173, m := 1, alphaNorm := 6173, kind := WitnessKind.principal, mult := 1 },
  { p := 6221, m := 1, alphaNorm := 6221, kind := WitnessKind.principal, mult := 2 },
  { p := 6229, m := 1, alphaNorm := 6229, kind := WitnessKind.principal, mult := 2 },
  { p := 6247, m := 1, alphaNorm := 6247, kind := WitnessKind.principal, mult := 4 },
  { p := 6263, m := 1, alphaNorm := 6263, kind := WitnessKind.principal, mult := 4 },
  { p := 6269, m := 1, alphaNorm := 6269, kind := WitnessKind.principal, mult := 2 },
  { p := 6277, m := 1, alphaNorm := 6277, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk10 : List BDDFWitness :=
[
  { p := 6287, m := 1, alphaNorm := 6287, kind := WitnessKind.principal, mult := 2 },
  { p := 6299, m := 1, alphaNorm := 6299, kind := WitnessKind.principal, mult := 3 },
  { p := 6301, m := 1, alphaNorm := 6301, kind := WitnessKind.principal, mult := 2 },
  { p := 6317, m := 1, alphaNorm := 6317, kind := WitnessKind.principal, mult := 2 },
  { p := 6323, m := 1, alphaNorm := 6323, kind := WitnessKind.principal, mult := 2 },
  { p := 6329, m := 1, alphaNorm := 6329, kind := WitnessKind.principal, mult := 1 },
  { p := 6343, m := 1, alphaNorm := 6343, kind := WitnessKind.principal, mult := 2 },
  { p := 6353, m := 1, alphaNorm := 6353, kind := WitnessKind.principal, mult := 2 },
  { p := 6359, m := 1, alphaNorm := 6359, kind := WitnessKind.principal, mult := 1 },
  { p := 6373, m := 1, alphaNorm := 6373, kind := WitnessKind.principal, mult := 1 },
  { p := 6379, m := 1, alphaNorm := 6379, kind := WitnessKind.principal, mult := 1 },
  { p := 6389, m := 1, alphaNorm := 6389, kind := WitnessKind.principal, mult := 3 },
  { p := 6397, m := 1, alphaNorm := 6397, kind := WitnessKind.principal, mult := 1 },
  { p := 6421, m := 1, alphaNorm := 6421, kind := WitnessKind.principal, mult := 2 },
  { p := 6427, m := 1, alphaNorm := 6427, kind := WitnessKind.principal, mult := 1 },
  { p := 6449, m := 1, alphaNorm := 6449, kind := WitnessKind.principal, mult := 1 },
  { p := 6469, m := 1, alphaNorm := 6469, kind := WitnessKind.principal, mult := 1 },
  { p := 6473, m := 1, alphaNorm := 6473, kind := WitnessKind.principal, mult := 2 },
  { p := 6481, m := 1, alphaNorm := 6481, kind := WitnessKind.principal, mult := 1 },
  { p := 6491, m := 1, alphaNorm := 6491, kind := WitnessKind.principal, mult := 2 },
  { p := 6547, m := 1, alphaNorm := 6547, kind := WitnessKind.principal, mult := 2 },
  { p := 6553, m := 1, alphaNorm := 6553, kind := WitnessKind.principal, mult := 1 },
  { p := 6571, m := 1, alphaNorm := 6571, kind := WitnessKind.principal, mult := 2 },
  { p := 6577, m := 1, alphaNorm := 6577, kind := WitnessKind.principal, mult := 2 },
  { p := 6581, m := 1, alphaNorm := 6581, kind := WitnessKind.principal, mult := 3 },
  { p := 6607, m := 1, alphaNorm := 6607, kind := WitnessKind.principal, mult := 2 },
  { p := 6619, m := 1, alphaNorm := 6619, kind := WitnessKind.principal, mult := 2 },
  { p := 6637, m := 1, alphaNorm := 6637, kind := WitnessKind.principal, mult := 1 },
  { p := 6653, m := 1, alphaNorm := 6653, kind := WitnessKind.principal, mult := 2 },
  { p := 6673, m := 1, alphaNorm := 6673, kind := WitnessKind.principal, mult := 3 },
  { p := 6689, m := 1, alphaNorm := 6689, kind := WitnessKind.principal, mult := 1 },
  { p := 6691, m := 1, alphaNorm := 6691, kind := WitnessKind.principal, mult := 1 },
  { p := 6703, m := 1, alphaNorm := 6703, kind := WitnessKind.principal, mult := 1 },
  { p := 6709, m := 1, alphaNorm := 6709, kind := WitnessKind.principal, mult := 1 },
  { p := 6719, m := 1, alphaNorm := 6719, kind := WitnessKind.principal, mult := 2 },
  { p := 6733, m := 1, alphaNorm := 6733, kind := WitnessKind.principal, mult := 1 },
  { p := 6737, m := 1, alphaNorm := 6737, kind := WitnessKind.principal, mult := 1 },
  { p := 6761, m := 1, alphaNorm := 6761, kind := WitnessKind.principal, mult := 2 },
  { p := 6763, m := 1, alphaNorm := 6763, kind := WitnessKind.principal, mult := 1 },
  { p := 6803, m := 1, alphaNorm := 6803, kind := WitnessKind.principal, mult := 1 },
  { p := 6823, m := 1, alphaNorm := 6823, kind := WitnessKind.principal, mult := 2 },
  { p := 6827, m := 1, alphaNorm := 6827, kind := WitnessKind.principal, mult := 1 },
  { p := 6841, m := 1, alphaNorm := 6841, kind := WitnessKind.principal, mult := 1 },
  { p := 6857, m := 1, alphaNorm := 6857, kind := WitnessKind.principal, mult := 2 },
  { p := 6869, m := 1, alphaNorm := 6869, kind := WitnessKind.principal, mult := 2 },
  { p := 6883, m := 1, alphaNorm := 6883, kind := WitnessKind.principal, mult := 1 },
  { p := 6899, m := 1, alphaNorm := 6899, kind := WitnessKind.principal, mult := 3 },
  { p := 6907, m := 1, alphaNorm := 6907, kind := WitnessKind.principal, mult := 1 },
  { p := 6911, m := 1, alphaNorm := 6911, kind := WitnessKind.principal, mult := 1 },
  { p := 6917, m := 1, alphaNorm := 6917, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk11 : List BDDFWitness :=
[
  { p := 6947, m := 1, alphaNorm := 6947, kind := WitnessKind.principal, mult := 1 },
  { p := 6959, m := 1, alphaNorm := 6959, kind := WitnessKind.principal, mult := 1 },
  { p := 6961, m := 1, alphaNorm := 6961, kind := WitnessKind.principal, mult := 1 },
  { p := 6983, m := 1, alphaNorm := 6983, kind := WitnessKind.principal, mult := 1 },
  { p := 7001, m := 1, alphaNorm := 7001, kind := WitnessKind.principal, mult := 1 },
  { p := 7013, m := 1, alphaNorm := 7013, kind := WitnessKind.principal, mult := 2 },
  { p := 7019, m := 1, alphaNorm := 7019, kind := WitnessKind.principal, mult := 1 },
  { p := 7027, m := 1, alphaNorm := 7027, kind := WitnessKind.principal, mult := 2 },
  { p := 7043, m := 1, alphaNorm := 7043, kind := WitnessKind.principal, mult := 1 },
  { p := 7057, m := 1, alphaNorm := 7057, kind := WitnessKind.principal, mult := 2 },
  { p := 7079, m := 1, alphaNorm := 7079, kind := WitnessKind.principal, mult := 1 },
  { p := 7109, m := 1, alphaNorm := 7109, kind := WitnessKind.principal, mult := 1 },
  { p := 7193, m := 1, alphaNorm := 7193, kind := WitnessKind.principal, mult := 1 },
  { p := 7207, m := 1, alphaNorm := 7207, kind := WitnessKind.principal, mult := 1 },
  { p := 7213, m := 1, alphaNorm := 7213, kind := WitnessKind.principal, mult := 1 },
  { p := 7219, m := 1, alphaNorm := 7219, kind := WitnessKind.principal, mult := 1 },
  { p := 7229, m := 1, alphaNorm := 7229, kind := WitnessKind.principal, mult := 1 },
  { p := 7237, m := 1, alphaNorm := 7237, kind := WitnessKind.principal, mult := 1 },
  { p := 7253, m := 1, alphaNorm := 7253, kind := WitnessKind.principal, mult := 1 },
  { p := 7283, m := 1, alphaNorm := 7283, kind := WitnessKind.principal, mult := 1 },
  { p := 7331, m := 1, alphaNorm := 7331, kind := WitnessKind.principal, mult := 1 },
  { p := 7333, m := 1, alphaNorm := 7333, kind := WitnessKind.principal, mult := 2 },
  { p := 7349, m := 1, alphaNorm := 7349, kind := WitnessKind.principal, mult := 2 },
  { p := 7369, m := 1, alphaNorm := 7369, kind := WitnessKind.principal, mult := 2 },
  { p := 7393, m := 1, alphaNorm := 7393, kind := WitnessKind.principal, mult := 1 },
  { p := 7411, m := 1, alphaNorm := 7411, kind := WitnessKind.principal, mult := 1 },
  { p := 7417, m := 1, alphaNorm := 7417, kind := WitnessKind.principal, mult := 2 },
  { p := 7451, m := 1, alphaNorm := 7451, kind := WitnessKind.principal, mult := 1 },
  { p := 7459, m := 1, alphaNorm := 7459, kind := WitnessKind.principal, mult := 1 },
  { p := 7477, m := 1, alphaNorm := 7477, kind := WitnessKind.principal, mult := 1 },
  { p := 7481, m := 1, alphaNorm := 7481, kind := WitnessKind.principal, mult := 3 },
  { p := 7487, m := 1, alphaNorm := 7487, kind := WitnessKind.principal, mult := 1 },
  { p := 7489, m := 1, alphaNorm := 7489, kind := WitnessKind.principal, mult := 1 },
  { p := 7499, m := 1, alphaNorm := 7499, kind := WitnessKind.principal, mult := 2 },
  { p := 7507, m := 1, alphaNorm := 7507, kind := WitnessKind.principal, mult := 1 },
  { p := 7517, m := 1, alphaNorm := 7517, kind := WitnessKind.principal, mult := 3 },
  { p := 7523, m := 1, alphaNorm := 7523, kind := WitnessKind.principal, mult := 1 },
  { p := 7537, m := 1, alphaNorm := 7537, kind := WitnessKind.principal, mult := 1 },
  { p := 7547, m := 1, alphaNorm := 7547, kind := WitnessKind.principal, mult := 2 },
  { p := 7549, m := 1, alphaNorm := 7549, kind := WitnessKind.principal, mult := 1 },
  { p := 7559, m := 1, alphaNorm := 7559, kind := WitnessKind.principal, mult := 1 },
  { p := 7561, m := 1, alphaNorm := 7561, kind := WitnessKind.principal, mult := 1 },
  { p := 7573, m := 1, alphaNorm := 7573, kind := WitnessKind.principal, mult := 1 },
  { p := 7583, m := 1, alphaNorm := 7583, kind := WitnessKind.principal, mult := 3 },
  { p := 7649, m := 1, alphaNorm := 7649, kind := WitnessKind.principal, mult := 1 },
  { p := 7673, m := 1, alphaNorm := 7673, kind := WitnessKind.principal, mult := 1 },
  { p := 7681, m := 1, alphaNorm := 7681, kind := WitnessKind.principal, mult := 3 },
  { p := 7687, m := 1, alphaNorm := 7687, kind := WitnessKind.principal, mult := 1 },
  { p := 7699, m := 1, alphaNorm := 7699, kind := WitnessKind.principal, mult := 1 },
  { p := 7723, m := 1, alphaNorm := 7723, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk12 : List BDDFWitness :=
[
  { p := 7727, m := 1, alphaNorm := 7727, kind := WitnessKind.principal, mult := 1 },
  { p := 7753, m := 1, alphaNorm := 7753, kind := WitnessKind.principal, mult := 2 },
  { p := 7757, m := 1, alphaNorm := 7757, kind := WitnessKind.principal, mult := 2 },
  { p := 7759, m := 1, alphaNorm := 7759, kind := WitnessKind.principal, mult := 4 },
  { p := 7789, m := 1, alphaNorm := 7789, kind := WitnessKind.principal, mult := 1 },
  { p := 7823, m := 1, alphaNorm := 7823, kind := WitnessKind.principal, mult := 1 },
  { p := 7829, m := 1, alphaNorm := 7829, kind := WitnessKind.principal, mult := 1 },
  { p := 7841, m := 1, alphaNorm := 7841, kind := WitnessKind.principal, mult := 1 },
  { p := 7867, m := 1, alphaNorm := 7867, kind := WitnessKind.principal, mult := 2 },
  { p := 7901, m := 1, alphaNorm := 7901, kind := WitnessKind.principal, mult := 2 },
  { p := 7907, m := 1, alphaNorm := 7907, kind := WitnessKind.principal, mult := 1 },
  { p := 7933, m := 1, alphaNorm := 7933, kind := WitnessKind.principal, mult := 1 },
  { p := 7949, m := 1, alphaNorm := 7949, kind := WitnessKind.principal, mult := 2 },
  { p := 7993, m := 1, alphaNorm := 7993, kind := WitnessKind.principal, mult := 1 },
  { p := 8011, m := 1, alphaNorm := 8011, kind := WitnessKind.principal, mult := 1 },
  { p := 8039, m := 1, alphaNorm := 8039, kind := WitnessKind.principal, mult := 1 },
  { p := 8059, m := 1, alphaNorm := 8059, kind := WitnessKind.principal, mult := 2 },
  { p := 8081, m := 1, alphaNorm := 8081, kind := WitnessKind.principal, mult := 1 },
  { p := 8093, m := 1, alphaNorm := 8093, kind := WitnessKind.principal, mult := 2 },
  { p := 8111, m := 1, alphaNorm := 8111, kind := WitnessKind.principal, mult := 2 },
  { p := 8123, m := 1, alphaNorm := 8123, kind := WitnessKind.principal, mult := 1 },
  { p := 8161, m := 1, alphaNorm := 8161, kind := WitnessKind.principal, mult := 2 },
  { p := 8167, m := 1, alphaNorm := 8167, kind := WitnessKind.principal, mult := 1 },
  { p := 8171, m := 1, alphaNorm := 8171, kind := WitnessKind.principal, mult := 2 },
  { p := 8191, m := 1, alphaNorm := 8191, kind := WitnessKind.principal, mult := 1 },
  { p := 8209, m := 1, alphaNorm := 8209, kind := WitnessKind.principal, mult := 1 },
  { p := 8219, m := 1, alphaNorm := 8219, kind := WitnessKind.principal, mult := 3 },
  { p := 8221, m := 1, alphaNorm := 8221, kind := WitnessKind.principal, mult := 2 },
  { p := 8231, m := 1, alphaNorm := 8231, kind := WitnessKind.principal, mult := 1 },
  { p := 8233, m := 1, alphaNorm := 8233, kind := WitnessKind.principal, mult := 1 },
  { p := 8237, m := 1, alphaNorm := 8237, kind := WitnessKind.principal, mult := 5 },
  { p := 8243, m := 1, alphaNorm := 8243, kind := WitnessKind.principal, mult := 1 },
  { p := 8263, m := 1, alphaNorm := 8263, kind := WitnessKind.principal, mult := 3 },
  { p := 8269, m := 1, alphaNorm := 8269, kind := WitnessKind.principal, mult := 1 },
  { p := 8291, m := 1, alphaNorm := 8291, kind := WitnessKind.principal, mult := 1 },
  { p := 8297, m := 1, alphaNorm := 8297, kind := WitnessKind.principal, mult := 1 },
  { p := 8311, m := 1, alphaNorm := 8311, kind := WitnessKind.principal, mult := 3 },
  { p := 8329, m := 1, alphaNorm := 8329, kind := WitnessKind.principal, mult := 3 },
  { p := 8369, m := 1, alphaNorm := 8369, kind := WitnessKind.principal, mult := 1 },
  { p := 8387, m := 1, alphaNorm := 8387, kind := WitnessKind.principal, mult := 2 },
  { p := 8419, m := 1, alphaNorm := 8419, kind := WitnessKind.principal, mult := 3 },
  { p := 8423, m := 1, alphaNorm := 8423, kind := WitnessKind.principal, mult := 1 },
  { p := 8429, m := 1, alphaNorm := 8429, kind := WitnessKind.principal, mult := 5 },
  { p := 8431, m := 1, alphaNorm := 8431, kind := WitnessKind.principal, mult := 1 },
  { p := 8443, m := 1, alphaNorm := 8443, kind := WitnessKind.principal, mult := 1 },
  { p := 8447, m := 1, alphaNorm := 8447, kind := WitnessKind.principal, mult := 2 },
  { p := 8467, m := 1, alphaNorm := 8467, kind := WitnessKind.principal, mult := 2 },
  { p := 8513, m := 1, alphaNorm := 8513, kind := WitnessKind.principal, mult := 1 },
  { p := 8527, m := 1, alphaNorm := 8527, kind := WitnessKind.principal, mult := 1 },
  { p := 8581, m := 1, alphaNorm := 8581, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk13 : List BDDFWitness :=
[
  { p := 8597, m := 1, alphaNorm := 8597, kind := WitnessKind.principal, mult := 1 },
  { p := 8623, m := 1, alphaNorm := 8623, kind := WitnessKind.principal, mult := 1 },
  { p := 8627, m := 1, alphaNorm := 8627, kind := WitnessKind.principal, mult := 1 },
  { p := 8641, m := 1, alphaNorm := 8641, kind := WitnessKind.principal, mult := 2 },
  { p := 8669, m := 1, alphaNorm := 8669, kind := WitnessKind.principal, mult := 2 },
  { p := 8689, m := 1, alphaNorm := 8689, kind := WitnessKind.principal, mult := 1 },
  { p := 8699, m := 1, alphaNorm := 8699, kind := WitnessKind.principal, mult := 1 },
  { p := 8707, m := 1, alphaNorm := 8707, kind := WitnessKind.principal, mult := 2 },
  { p := 8713, m := 1, alphaNorm := 8713, kind := WitnessKind.principal, mult := 4 },
  { p := 8719, m := 1, alphaNorm := 8719, kind := WitnessKind.principal, mult := 1 },
  { p := 8737, m := 1, alphaNorm := 8737, kind := WitnessKind.principal, mult := 1 },
  { p := 8741, m := 1, alphaNorm := 8741, kind := WitnessKind.principal, mult := 1 },
  { p := 8807, m := 1, alphaNorm := 8807, kind := WitnessKind.principal, mult := 1 },
  { p := 8819, m := 1, alphaNorm := 8819, kind := WitnessKind.principal, mult := 1 },
  { p := 8821, m := 1, alphaNorm := 8821, kind := WitnessKind.principal, mult := 2 },
  { p := 8837, m := 1, alphaNorm := 8837, kind := WitnessKind.principal, mult := 1 },
  { p := 8839, m := 1, alphaNorm := 8839, kind := WitnessKind.principal, mult := 1 },
  { p := 8861, m := 1, alphaNorm := 8861, kind := WitnessKind.principal, mult := 2 },
  { p := 8867, m := 1, alphaNorm := 8867, kind := WitnessKind.principal, mult := 1 },
  { p := 8929, m := 1, alphaNorm := 8929, kind := WitnessKind.principal, mult := 2 },
  { p := 8933, m := 1, alphaNorm := 8933, kind := WitnessKind.principal, mult := 1 },
  { p := 8941, m := 1, alphaNorm := 8941, kind := WitnessKind.principal, mult := 2 },
  { p := 8963, m := 1, alphaNorm := 8963, kind := WitnessKind.principal, mult := 2 },
  { p := 8971, m := 1, alphaNorm := 8971, kind := WitnessKind.principal, mult := 3 },
  { p := 8999, m := 1, alphaNorm := 8999, kind := WitnessKind.principal, mult := 1 },
  { p := 9001, m := 1, alphaNorm := 9001, kind := WitnessKind.principal, mult := 1 },
  { p := 9013, m := 1, alphaNorm := 9013, kind := WitnessKind.principal, mult := 1 },
  { p := 9029, m := 1, alphaNorm := 9029, kind := WitnessKind.principal, mult := 1 },
  { p := 9043, m := 1, alphaNorm := 9043, kind := WitnessKind.principal, mult := 1 },
  { p := 9091, m := 1, alphaNorm := 9091, kind := WitnessKind.principal, mult := 2 },
  { p := 9103, m := 1, alphaNorm := 9103, kind := WitnessKind.principal, mult := 2 },
  { p := 9109, m := 1, alphaNorm := 9109, kind := WitnessKind.principal, mult := 1 },
  { p := 9133, m := 1, alphaNorm := 9133, kind := WitnessKind.principal, mult := 1 },
  { p := 9137, m := 1, alphaNorm := 9137, kind := WitnessKind.principal, mult := 1 },
  { p := 9151, m := 1, alphaNorm := 9151, kind := WitnessKind.principal, mult := 1 },
  { p := 9181, m := 1, alphaNorm := 9181, kind := WitnessKind.principal, mult := 1 },
  { p := 9203, m := 1, alphaNorm := 9203, kind := WitnessKind.principal, mult := 1 },
  { p := 9227, m := 1, alphaNorm := 9227, kind := WitnessKind.principal, mult := 1 },
  { p := 9239, m := 1, alphaNorm := 9239, kind := WitnessKind.principal, mult := 1 },
  { p := 9241, m := 1, alphaNorm := 9241, kind := WitnessKind.principal, mult := 1 },
  { p := 9257, m := 1, alphaNorm := 9257, kind := WitnessKind.principal, mult := 1 },
  { p := 9277, m := 1, alphaNorm := 9277, kind := WitnessKind.principal, mult := 1 },
  { p := 9293, m := 1, alphaNorm := 9293, kind := WitnessKind.principal, mult := 2 },
  { p := 9323, m := 1, alphaNorm := 9323, kind := WitnessKind.principal, mult := 1 },
  { p := 9337, m := 1, alphaNorm := 9337, kind := WitnessKind.principal, mult := 1 },
  { p := 9349, m := 1, alphaNorm := 9349, kind := WitnessKind.principal, mult := 1 },
  { p := 9377, m := 1, alphaNorm := 9377, kind := WitnessKind.principal, mult := 1 },
  { p := 9391, m := 1, alphaNorm := 9391, kind := WitnessKind.principal, mult := 2 },
  { p := 9397, m := 1, alphaNorm := 9397, kind := WitnessKind.principal, mult := 1 },
  { p := 9421, m := 1, alphaNorm := 9421, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk14 : List BDDFWitness :=
[
  { p := 9431, m := 1, alphaNorm := 9431, kind := WitnessKind.principal, mult := 1 },
  { p := 9433, m := 1, alphaNorm := 9433, kind := WitnessKind.principal, mult := 1 },
  { p := 9463, m := 1, alphaNorm := 9463, kind := WitnessKind.principal, mult := 1 },
  { p := 9467, m := 1, alphaNorm := 9467, kind := WitnessKind.principal, mult := 1 },
  { p := 9473, m := 1, alphaNorm := 9473, kind := WitnessKind.principal, mult := 2 },
  { p := 9479, m := 1, alphaNorm := 9479, kind := WitnessKind.principal, mult := 1 },
  { p := 9497, m := 1, alphaNorm := 9497, kind := WitnessKind.principal, mult := 1 },
  { p := 9511, m := 1, alphaNorm := 9511, kind := WitnessKind.principal, mult := 1 },
  { p := 9521, m := 1, alphaNorm := 9521, kind := WitnessKind.principal, mult := 2 },
  { p := 9547, m := 1, alphaNorm := 9547, kind := WitnessKind.principal, mult := 3 },
  { p := 9551, m := 1, alphaNorm := 9551, kind := WitnessKind.principal, mult := 1 },
  { p := 9601, m := 1, alphaNorm := 9601, kind := WitnessKind.principal, mult := 2 },
  { p := 9619, m := 1, alphaNorm := 9619, kind := WitnessKind.principal, mult := 1 },
  { p := 9629, m := 1, alphaNorm := 9629, kind := WitnessKind.principal, mult := 1 },
  { p := 9631, m := 1, alphaNorm := 9631, kind := WitnessKind.principal, mult := 1 },
  { p := 9643, m := 1, alphaNorm := 9643, kind := WitnessKind.principal, mult := 1 },
  { p := 9677, m := 1, alphaNorm := 9677, kind := WitnessKind.principal, mult := 1 },
  { p := 9689, m := 1, alphaNorm := 9689, kind := WitnessKind.principal, mult := 1 },
  { p := 9697, m := 1, alphaNorm := 9697, kind := WitnessKind.principal, mult := 1 },
  { p := 9721, m := 1, alphaNorm := 9721, kind := WitnessKind.principal, mult := 1 },
  { p := 9743, m := 1, alphaNorm := 9743, kind := WitnessKind.principal, mult := 1 },
  { p := 9749, m := 1, alphaNorm := 9749, kind := WitnessKind.principal, mult := 1 },
  { p := 9769, m := 1, alphaNorm := 9769, kind := WitnessKind.principal, mult := 2 },
  { p := 9781, m := 1, alphaNorm := 9781, kind := WitnessKind.principal, mult := 1 },
  { p := 9791, m := 1, alphaNorm := 9791, kind := WitnessKind.principal, mult := 1 },
  { p := 9803, m := 1, alphaNorm := 9803, kind := WitnessKind.principal, mult := 1 },
  { p := 9817, m := 1, alphaNorm := 9817, kind := WitnessKind.principal, mult := 1 },
  { p := 9829, m := 1, alphaNorm := 9829, kind := WitnessKind.principal, mult := 1 },
  { p := 9857, m := 1, alphaNorm := 9857, kind := WitnessKind.principal, mult := 1 },
  { p := 9859, m := 1, alphaNorm := 9859, kind := WitnessKind.principal, mult := 1 },
  { p := 9887, m := 1, alphaNorm := 9887, kind := WitnessKind.principal, mult := 1 },
  { p := 9923, m := 1, alphaNorm := 9923, kind := WitnessKind.principal, mult := 1 },
  { p := 9929, m := 1, alphaNorm := 9929, kind := WitnessKind.principal, mult := 1 },
  { p := 9949, m := 1, alphaNorm := 9949, kind := WitnessKind.principal, mult := 1 },
  { p := 9967, m := 1, alphaNorm := 9967, kind := WitnessKind.principal, mult := 3 },
  { p := 9973, m := 1, alphaNorm := 9973, kind := WitnessKind.principal, mult := 2 },
  { p := 10007, m := 1, alphaNorm := 10007, kind := WitnessKind.principal, mult := 2 },
  { p := 10061, m := 1, alphaNorm := 10061, kind := WitnessKind.principal, mult := 1 },
  { p := 10067, m := 1, alphaNorm := 10067, kind := WitnessKind.principal, mult := 1 },
  { p := 10069, m := 1, alphaNorm := 10069, kind := WitnessKind.principal, mult := 1 },
  { p := 10079, m := 1, alphaNorm := 10079, kind := WitnessKind.principal, mult := 2 },
  { p := 10091, m := 1, alphaNorm := 10091, kind := WitnessKind.principal, mult := 1 },
  { p := 10093, m := 1, alphaNorm := 10093, kind := WitnessKind.principal, mult := 2 },
  { p := 10099, m := 1, alphaNorm := 10099, kind := WitnessKind.principal, mult := 1 },
  { p := 10103, m := 1, alphaNorm := 10103, kind := WitnessKind.principal, mult := 1 },
  { p := 10111, m := 1, alphaNorm := 10111, kind := WitnessKind.principal, mult := 2 },
  { p := 10133, m := 1, alphaNorm := 10133, kind := WitnessKind.principal, mult := 1 },
  { p := 10139, m := 1, alphaNorm := 10139, kind := WitnessKind.principal, mult := 1 },
  { p := 10141, m := 1, alphaNorm := 10141, kind := WitnessKind.principal, mult := 1 },
  { p := 10159, m := 1, alphaNorm := 10159, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk15 : List BDDFWitness :=
[
  { p := 10181, m := 1, alphaNorm := 10181, kind := WitnessKind.principal, mult := 3 },
  { p := 10211, m := 1, alphaNorm := 10211, kind := WitnessKind.principal, mult := 1 },
  { p := 10247, m := 1, alphaNorm := 10247, kind := WitnessKind.principal, mult := 2 },
  { p := 10253, m := 1, alphaNorm := 10253, kind := WitnessKind.principal, mult := 1 },
  { p := 10259, m := 1, alphaNorm := 10259, kind := WitnessKind.principal, mult := 2 },
  { p := 10303, m := 1, alphaNorm := 10303, kind := WitnessKind.principal, mult := 1 },
  { p := 10321, m := 1, alphaNorm := 10321, kind := WitnessKind.principal, mult := 1 },
  { p := 10331, m := 1, alphaNorm := 10331, kind := WitnessKind.principal, mult := 4 },
  { p := 10337, m := 1, alphaNorm := 10337, kind := WitnessKind.principal, mult := 2 },
  { p := 10357, m := 1, alphaNorm := 10357, kind := WitnessKind.principal, mult := 1 },
  { p := 10369, m := 1, alphaNorm := 10369, kind := WitnessKind.principal, mult := 1 },
  { p := 10429, m := 1, alphaNorm := 10429, kind := WitnessKind.principal, mult := 1 },
  { p := 10433, m := 1, alphaNorm := 10433, kind := WitnessKind.principal, mult := 2 },
  { p := 10453, m := 1, alphaNorm := 10453, kind := WitnessKind.principal, mult := 2 },
  { p := 10457, m := 1, alphaNorm := 10457, kind := WitnessKind.principal, mult := 2 },
  { p := 10463, m := 1, alphaNorm := 10463, kind := WitnessKind.principal, mult := 2 },
  { p := 10487, m := 1, alphaNorm := 10487, kind := WitnessKind.principal, mult := 2 },
  { p := 10499, m := 1, alphaNorm := 10499, kind := WitnessKind.principal, mult := 1 },
  { p := 10501, m := 1, alphaNorm := 10501, kind := WitnessKind.principal, mult := 1 },
  { p := 10513, m := 1, alphaNorm := 10513, kind := WitnessKind.principal, mult := 1 },
  { p := 10531, m := 1, alphaNorm := 10531, kind := WitnessKind.principal, mult := 2 },
  { p := 10559, m := 1, alphaNorm := 10559, kind := WitnessKind.principal, mult := 1 },
  { p := 10589, m := 1, alphaNorm := 10589, kind := WitnessKind.principal, mult := 1 },
  { p := 10607, m := 1, alphaNorm := 10607, kind := WitnessKind.principal, mult := 1 },
  { p := 10613, m := 1, alphaNorm := 10613, kind := WitnessKind.principal, mult := 2 },
  { p := 10627, m := 1, alphaNorm := 10627, kind := WitnessKind.principal, mult := 4 },
  { p := 10639, m := 1, alphaNorm := 10639, kind := WitnessKind.principal, mult := 1 },
  { p := 10651, m := 1, alphaNorm := 10651, kind := WitnessKind.principal, mult := 1 },
  { p := 10663, m := 1, alphaNorm := 10663, kind := WitnessKind.principal, mult := 2 },
  { p := 10687, m := 1, alphaNorm := 10687, kind := WitnessKind.principal, mult := 1 },
  { p := 10711, m := 1, alphaNorm := 10711, kind := WitnessKind.principal, mult := 3 },
  { p := 10729, m := 1, alphaNorm := 10729, kind := WitnessKind.principal, mult := 1 },
  { p := 10739, m := 1, alphaNorm := 10739, kind := WitnessKind.principal, mult := 1 },
  { p := 10771, m := 1, alphaNorm := 10771, kind := WitnessKind.principal, mult := 1 },
  { p := 10789, m := 1, alphaNorm := 10789, kind := WitnessKind.principal, mult := 1 },
  { p := 10831, m := 1, alphaNorm := 10831, kind := WitnessKind.principal, mult := 2 },
  { p := 10837, m := 1, alphaNorm := 10837, kind := WitnessKind.principal, mult := 1 },
  { p := 10847, m := 1, alphaNorm := 10847, kind := WitnessKind.principal, mult := 2 },
  { p := 10853, m := 1, alphaNorm := 10853, kind := WitnessKind.principal, mult := 4 },
  { p := 10859, m := 1, alphaNorm := 10859, kind := WitnessKind.principal, mult := 1 },
  { p := 10861, m := 1, alphaNorm := 10861, kind := WitnessKind.principal, mult := 1 },
  { p := 10883, m := 1, alphaNorm := 10883, kind := WitnessKind.principal, mult := 1 },
  { p := 10889, m := 1, alphaNorm := 10889, kind := WitnessKind.principal, mult := 1 },
  { p := 10891, m := 1, alphaNorm := 10891, kind := WitnessKind.principal, mult := 1 },
  { p := 10903, m := 1, alphaNorm := 10903, kind := WitnessKind.principal, mult := 1 },
  { p := 10909, m := 1, alphaNorm := 10909, kind := WitnessKind.principal, mult := 2 },
  { p := 10939, m := 1, alphaNorm := 10939, kind := WitnessKind.principal, mult := 2 },
  { p := 10957, m := 1, alphaNorm := 10957, kind := WitnessKind.principal, mult := 1 },
  { p := 10973, m := 1, alphaNorm := 10973, kind := WitnessKind.principal, mult := 2 },
  { p := 10979, m := 1, alphaNorm := 10979, kind := WitnessKind.principal, mult := 2 }
]

def witnessesChunk16 : List BDDFWitness :=
[
  { p := 10987, m := 1, alphaNorm := 10987, kind := WitnessKind.principal, mult := 2 },
  { p := 10993, m := 1, alphaNorm := 10993, kind := WitnessKind.principal, mult := 1 },
  { p := 11003, m := 1, alphaNorm := 11003, kind := WitnessKind.principal, mult := 3 },
  { p := 11047, m := 1, alphaNorm := 11047, kind := WitnessKind.principal, mult := 1 },
  { p := 11057, m := 1, alphaNorm := 11057, kind := WitnessKind.principal, mult := 2 },
  { p := 11059, m := 1, alphaNorm := 11059, kind := WitnessKind.principal, mult := 1 },
  { p := 11071, m := 1, alphaNorm := 11071, kind := WitnessKind.principal, mult := 2 },
  { p := 11119, m := 1, alphaNorm := 11119, kind := WitnessKind.principal, mult := 1 },
  { p := 11131, m := 1, alphaNorm := 11131, kind := WitnessKind.principal, mult := 1 },
  { p := 11161, m := 1, alphaNorm := 11161, kind := WitnessKind.principal, mult := 2 },
  { p := 11173, m := 1, alphaNorm := 11173, kind := WitnessKind.principal, mult := 2 },
  { p := 11177, m := 1, alphaNorm := 11177, kind := WitnessKind.principal, mult := 1 },
  { p := 11243, m := 1, alphaNorm := 11243, kind := WitnessKind.principal, mult := 1 },
  { p := 11251, m := 1, alphaNorm := 11251, kind := WitnessKind.principal, mult := 2 },
  { p := 11257, m := 1, alphaNorm := 11257, kind := WitnessKind.principal, mult := 2 },
  { p := 11261, m := 1, alphaNorm := 11261, kind := WitnessKind.principal, mult := 2 },
  { p := 11273, m := 1, alphaNorm := 11273, kind := WitnessKind.principal, mult := 2 },
  { p := 11279, m := 1, alphaNorm := 11279, kind := WitnessKind.principal, mult := 3 },
  { p := 11311, m := 1, alphaNorm := 11311, kind := WitnessKind.principal, mult := 2 },
  { p := 11317, m := 1, alphaNorm := 11317, kind := WitnessKind.principal, mult := 1 },
  { p := 11321, m := 1, alphaNorm := 11321, kind := WitnessKind.principal, mult := 1 },
  { p := 11351, m := 1, alphaNorm := 11351, kind := WitnessKind.principal, mult := 1 },
  { p := 11353, m := 1, alphaNorm := 11353, kind := WitnessKind.principal, mult := 1 },
  { p := 11383, m := 1, alphaNorm := 11383, kind := WitnessKind.principal, mult := 3 },
  { p := 11411, m := 1, alphaNorm := 11411, kind := WitnessKind.principal, mult := 2 },
  { p := 11423, m := 1, alphaNorm := 11423, kind := WitnessKind.principal, mult := 2 },
  { p := 11437, m := 1, alphaNorm := 11437, kind := WitnessKind.principal, mult := 2 },
  { p := 11443, m := 1, alphaNorm := 11443, kind := WitnessKind.principal, mult := 1 },
  { p := 11467, m := 1, alphaNorm := 11467, kind := WitnessKind.principal, mult := 1 },
  { p := 11483, m := 1, alphaNorm := 11483, kind := WitnessKind.principal, mult := 1 },
  { p := 11491, m := 1, alphaNorm := 11491, kind := WitnessKind.principal, mult := 3 },
  { p := 11497, m := 1, alphaNorm := 11497, kind := WitnessKind.principal, mult := 1 },
  { p := 11503, m := 1, alphaNorm := 11503, kind := WitnessKind.principal, mult := 3 },
  { p := 11527, m := 1, alphaNorm := 11527, kind := WitnessKind.principal, mult := 1 },
  { p := 11549, m := 1, alphaNorm := 11549, kind := WitnessKind.principal, mult := 1 },
  { p := 11551, m := 1, alphaNorm := 11551, kind := WitnessKind.principal, mult := 2 },
  { p := 11579, m := 1, alphaNorm := 11579, kind := WitnessKind.principal, mult := 2 },
  { p := 11587, m := 1, alphaNorm := 11587, kind := WitnessKind.principal, mult := 2 },
  { p := 11597, m := 1, alphaNorm := 11597, kind := WitnessKind.principal, mult := 1 },
  { p := 11657, m := 1, alphaNorm := 11657, kind := WitnessKind.principal, mult := 2 },
  { p := 11677, m := 1, alphaNorm := 11677, kind := WitnessKind.principal, mult := 1 },
  { p := 11681, m := 1, alphaNorm := 11681, kind := WitnessKind.principal, mult := 2 },
  { p := 11689, m := 1, alphaNorm := 11689, kind := WitnessKind.principal, mult := 1 },
  { p := 11701, m := 1, alphaNorm := 11701, kind := WitnessKind.principal, mult := 1 },
  { p := 11717, m := 1, alphaNorm := 11717, kind := WitnessKind.principal, mult := 1 },
  { p := 11719, m := 1, alphaNorm := 11719, kind := WitnessKind.principal, mult := 1 },
  { p := 11743, m := 1, alphaNorm := 11743, kind := WitnessKind.principal, mult := 1 },
  { p := 11777, m := 1, alphaNorm := 11777, kind := WitnessKind.principal, mult := 2 },
  { p := 11783, m := 1, alphaNorm := 11783, kind := WitnessKind.principal, mult := 1 },
  { p := 11801, m := 1, alphaNorm := 11801, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk17 : List BDDFWitness :=
[
  { p := 11807, m := 1, alphaNorm := 11807, kind := WitnessKind.principal, mult := 2 },
  { p := 11813, m := 1, alphaNorm := 11813, kind := WitnessKind.principal, mult := 1 },
  { p := 11833, m := 1, alphaNorm := 11833, kind := WitnessKind.principal, mult := 2 },
  { p := 11867, m := 1, alphaNorm := 11867, kind := WitnessKind.principal, mult := 3 },
  { p := 11903, m := 1, alphaNorm := 11903, kind := WitnessKind.principal, mult := 1 },
  { p := 11909, m := 1, alphaNorm := 11909, kind := WitnessKind.principal, mult := 3 },
  { p := 11933, m := 1, alphaNorm := 11933, kind := WitnessKind.principal, mult := 2 },
  { p := 11939, m := 1, alphaNorm := 11939, kind := WitnessKind.principal, mult := 1 },
  { p := 11941, m := 1, alphaNorm := 11941, kind := WitnessKind.principal, mult := 1 },
  { p := 11953, m := 1, alphaNorm := 11953, kind := WitnessKind.principal, mult := 1 },
  { p := 11959, m := 1, alphaNorm := 11959, kind := WitnessKind.principal, mult := 1 },
  { p := 11981, m := 1, alphaNorm := 11981, kind := WitnessKind.principal, mult := 3 },
  { p := 11987, m := 1, alphaNorm := 11987, kind := WitnessKind.principal, mult := 1 },
  { p := 12007, m := 1, alphaNorm := 12007, kind := WitnessKind.principal, mult := 5 },
  { p := 12011, m := 1, alphaNorm := 12011, kind := WitnessKind.principal, mult := 2 },
  { p := 12041, m := 1, alphaNorm := 12041, kind := WitnessKind.principal, mult := 1 },
  { p := 12097, m := 1, alphaNorm := 12097, kind := WitnessKind.principal, mult := 2 },
  { p := 12101, m := 1, alphaNorm := 12101, kind := WitnessKind.principal, mult := 2 },
  { p := 12107, m := 1, alphaNorm := 12107, kind := WitnessKind.principal, mult := 2 },
  { p := 12109, m := 1, alphaNorm := 12109, kind := WitnessKind.principal, mult := 3 },
  { p := 12113, m := 1, alphaNorm := 12113, kind := WitnessKind.principal, mult := 2 },
  { p := 12119, m := 1, alphaNorm := 12119, kind := WitnessKind.principal, mult := 2 },
  { p := 12143, m := 1, alphaNorm := 12143, kind := WitnessKind.principal, mult := 3 },
  { p := 12149, m := 1, alphaNorm := 12149, kind := WitnessKind.principal, mult := 1 },
  { p := 12157, m := 1, alphaNorm := 12157, kind := WitnessKind.principal, mult := 1 },
  { p := 12161, m := 1, alphaNorm := 12161, kind := WitnessKind.principal, mult := 1 },
  { p := 12203, m := 1, alphaNorm := 12203, kind := WitnessKind.principal, mult := 1 },
  { p := 12227, m := 1, alphaNorm := 12227, kind := WitnessKind.principal, mult := 1 },
  { p := 12239, m := 1, alphaNorm := 12239, kind := WitnessKind.principal, mult := 2 },
  { p := 12241, m := 1, alphaNorm := 12241, kind := WitnessKind.principal, mult := 1 },
  { p := 12253, m := 1, alphaNorm := 12253, kind := WitnessKind.principal, mult := 1 },
  { p := 12269, m := 1, alphaNorm := 12269, kind := WitnessKind.principal, mult := 1 },
  { p := 12281, m := 1, alphaNorm := 12281, kind := WitnessKind.principal, mult := 1 },
  { p := 12289, m := 1, alphaNorm := 12289, kind := WitnessKind.principal, mult := 6 },
  { p := 12301, m := 1, alphaNorm := 12301, kind := WitnessKind.principal, mult := 1 },
  { p := 12329, m := 1, alphaNorm := 12329, kind := WitnessKind.principal, mult := 1 },
  { p := 12343, m := 1, alphaNorm := 12343, kind := WitnessKind.principal, mult := 1 },
  { p := 12373, m := 1, alphaNorm := 12373, kind := WitnessKind.principal, mult := 1 },
  { p := 12377, m := 1, alphaNorm := 12377, kind := WitnessKind.principal, mult := 1 },
  { p := 12379, m := 1, alphaNorm := 12379, kind := WitnessKind.principal, mult := 1 },
  { p := 12421, m := 1, alphaNorm := 12421, kind := WitnessKind.principal, mult := 1 },
  { p := 12433, m := 1, alphaNorm := 12433, kind := WitnessKind.principal, mult := 2 },
  { p := 12473, m := 1, alphaNorm := 12473, kind := WitnessKind.principal, mult := 1 },
  { p := 12479, m := 1, alphaNorm := 12479, kind := WitnessKind.principal, mult := 1 },
  { p := 12491, m := 1, alphaNorm := 12491, kind := WitnessKind.principal, mult := 4 },
  { p := 12497, m := 1, alphaNorm := 12497, kind := WitnessKind.principal, mult := 1 },
  { p := 12503, m := 1, alphaNorm := 12503, kind := WitnessKind.principal, mult := 4 },
  { p := 12511, m := 1, alphaNorm := 12511, kind := WitnessKind.principal, mult := 1 },
  { p := 12517, m := 1, alphaNorm := 12517, kind := WitnessKind.principal, mult := 1 },
  { p := 12527, m := 1, alphaNorm := 12527, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk18 : List BDDFWitness :=
[
  { p := 12577, m := 1, alphaNorm := 12577, kind := WitnessKind.principal, mult := 1 },
  { p := 12583, m := 1, alphaNorm := 12583, kind := WitnessKind.principal, mult := 1 },
  { p := 12611, m := 1, alphaNorm := 12611, kind := WitnessKind.principal, mult := 1 },
  { p := 12637, m := 1, alphaNorm := 12637, kind := WitnessKind.principal, mult := 3 },
  { p := 12647, m := 1, alphaNorm := 12647, kind := WitnessKind.principal, mult := 3 },
  { p := 12659, m := 1, alphaNorm := 12659, kind := WitnessKind.principal, mult := 1 },
  { p := 12671, m := 1, alphaNorm := 12671, kind := WitnessKind.principal, mult := 1 },
  { p := 12689, m := 1, alphaNorm := 12689, kind := WitnessKind.principal, mult := 1 },
  { p := 12697, m := 1, alphaNorm := 12697, kind := WitnessKind.principal, mult := 3 },
  { p := 12703, m := 1, alphaNorm := 12703, kind := WitnessKind.principal, mult := 1 },
  { p := 12713, m := 1, alphaNorm := 12713, kind := WitnessKind.principal, mult := 1 },
  { p := 12721, m := 1, alphaNorm := 12721, kind := WitnessKind.principal, mult := 1 },
  { p := 12739, m := 1, alphaNorm := 12739, kind := WitnessKind.principal, mult := 3 },
  { p := 12743, m := 1, alphaNorm := 12743, kind := WitnessKind.principal, mult := 1 },
  { p := 12763, m := 1, alphaNorm := 12763, kind := WitnessKind.principal, mult := 1 },
  { p := 12781, m := 1, alphaNorm := 12781, kind := WitnessKind.principal, mult := 2 },
  { p := 12799, m := 1, alphaNorm := 12799, kind := WitnessKind.principal, mult := 2 },
  { p := 12809, m := 1, alphaNorm := 12809, kind := WitnessKind.principal, mult := 1 },
  { p := 12823, m := 1, alphaNorm := 12823, kind := WitnessKind.principal, mult := 1 },
  { p := 12841, m := 1, alphaNorm := 12841, kind := WitnessKind.principal, mult := 2 },
  { p := 12853, m := 1, alphaNorm := 12853, kind := WitnessKind.principal, mult := 2 },
  { p := 12889, m := 1, alphaNorm := 12889, kind := WitnessKind.principal, mult := 1 },
  { p := 12893, m := 1, alphaNorm := 12893, kind := WitnessKind.principal, mult := 5 },
  { p := 12899, m := 1, alphaNorm := 12899, kind := WitnessKind.principal, mult := 1 },
  { p := 12911, m := 1, alphaNorm := 12911, kind := WitnessKind.principal, mult := 1 },
  { p := 12941, m := 1, alphaNorm := 12941, kind := WitnessKind.principal, mult := 1 },
  { p := 12953, m := 1, alphaNorm := 12953, kind := WitnessKind.principal, mult := 3 },
  { p := 12959, m := 1, alphaNorm := 12959, kind := WitnessKind.principal, mult := 1 },
  { p := 12967, m := 1, alphaNorm := 12967, kind := WitnessKind.principal, mult := 2 },
  { p := 12973, m := 1, alphaNorm := 12973, kind := WitnessKind.principal, mult := 1 },
  { p := 12979, m := 1, alphaNorm := 12979, kind := WitnessKind.principal, mult := 1 },
  { p := 12983, m := 1, alphaNorm := 12983, kind := WitnessKind.principal, mult := 2 },
  { p := 13001, m := 1, alphaNorm := 13001, kind := WitnessKind.principal, mult := 1 },
  { p := 13003, m := 1, alphaNorm := 13003, kind := WitnessKind.principal, mult := 3 },
  { p := 13007, m := 1, alphaNorm := 13007, kind := WitnessKind.principal, mult := 1 },
  { p := 13033, m := 1, alphaNorm := 13033, kind := WitnessKind.principal, mult := 1 },
  { p := 13037, m := 1, alphaNorm := 13037, kind := WitnessKind.principal, mult := 4 },
  { p := 13049, m := 1, alphaNorm := 13049, kind := WitnessKind.principal, mult := 1 },
  { p := 13099, m := 1, alphaNorm := 13099, kind := WitnessKind.principal, mult := 2 },
  { p := 13103, m := 1, alphaNorm := 13103, kind := WitnessKind.principal, mult := 1 },
  { p := 13121, m := 1, alphaNorm := 13121, kind := WitnessKind.principal, mult := 2 },
  { p := 13147, m := 1, alphaNorm := 13147, kind := WitnessKind.principal, mult := 1 },
  { p := 13151, m := 1, alphaNorm := 13151, kind := WitnessKind.principal, mult := 1 },
  { p := 13171, m := 1, alphaNorm := 13171, kind := WitnessKind.principal, mult := 1 },
  { p := 13177, m := 1, alphaNorm := 13177, kind := WitnessKind.principal, mult := 3 },
  { p := 13219, m := 1, alphaNorm := 13219, kind := WitnessKind.principal, mult := 2 },
  { p := 13229, m := 1, alphaNorm := 13229, kind := WitnessKind.principal, mult := 1 },
  { p := 13249, m := 1, alphaNorm := 13249, kind := WitnessKind.principal, mult := 1 },
  { p := 13259, m := 1, alphaNorm := 13259, kind := WitnessKind.principal, mult := 1 },
  { p := 13267, m := 1, alphaNorm := 13267, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk19 : List BDDFWitness :=
[
  { p := 13291, m := 1, alphaNorm := 13291, kind := WitnessKind.principal, mult := 3 },
  { p := 13297, m := 1, alphaNorm := 13297, kind := WitnessKind.principal, mult := 2 },
  { p := 13313, m := 1, alphaNorm := 13313, kind := WitnessKind.principal, mult := 1 },
  { p := 13327, m := 1, alphaNorm := 13327, kind := WitnessKind.principal, mult := 1 },
  { p := 13331, m := 1, alphaNorm := 13331, kind := WitnessKind.principal, mult := 1 },
  { p := 13339, m := 1, alphaNorm := 13339, kind := WitnessKind.principal, mult := 1 },
  { p := 13381, m := 1, alphaNorm := 13381, kind := WitnessKind.principal, mult := 1 },
  { p := 13399, m := 1, alphaNorm := 13399, kind := WitnessKind.principal, mult := 3 },
  { p := 13417, m := 1, alphaNorm := 13417, kind := WitnessKind.principal, mult := 1 },
  { p := 13421, m := 1, alphaNorm := 13421, kind := WitnessKind.principal, mult := 1 },
  { p := 13441, m := 1, alphaNorm := 13441, kind := WitnessKind.principal, mult := 1 },
  { p := 13451, m := 1, alphaNorm := 13451, kind := WitnessKind.principal, mult := 3 },
  { p := 13463, m := 1, alphaNorm := 13463, kind := WitnessKind.principal, mult := 1 },
  { p := 13469, m := 1, alphaNorm := 13469, kind := WitnessKind.principal, mult := 1 },
  { p := 13477, m := 1, alphaNorm := 13477, kind := WitnessKind.principal, mult := 2 },
  { p := 13487, m := 1, alphaNorm := 13487, kind := WitnessKind.principal, mult := 1 },
  { p := 13499, m := 1, alphaNorm := 13499, kind := WitnessKind.principal, mult := 1 },
  { p := 13523, m := 1, alphaNorm := 13523, kind := WitnessKind.principal, mult := 1 },
  { p := 13537, m := 1, alphaNorm := 13537, kind := WitnessKind.principal, mult := 1 },
  { p := 13553, m := 1, alphaNorm := 13553, kind := WitnessKind.principal, mult := 1 },
  { p := 13567, m := 1, alphaNorm := 13567, kind := WitnessKind.principal, mult := 2 },
  { p := 13591, m := 1, alphaNorm := 13591, kind := WitnessKind.principal, mult := 1 },
  { p := 13619, m := 1, alphaNorm := 13619, kind := WitnessKind.principal, mult := 2 },
  { p := 13627, m := 1, alphaNorm := 13627, kind := WitnessKind.principal, mult := 2 },
  { p := 13633, m := 1, alphaNorm := 13633, kind := WitnessKind.principal, mult := 2 },
  { p := 13649, m := 1, alphaNorm := 13649, kind := WitnessKind.principal, mult := 1 },
  { p := 13679, m := 1, alphaNorm := 13679, kind := WitnessKind.principal, mult := 1 },
  { p := 13681, m := 1, alphaNorm := 13681, kind := WitnessKind.principal, mult := 3 },
  { p := 13691, m := 1, alphaNorm := 13691, kind := WitnessKind.principal, mult := 1 },
  { p := 13693, m := 1, alphaNorm := 13693, kind := WitnessKind.principal, mult := 1 },
  { p := 13709, m := 1, alphaNorm := 13709, kind := WitnessKind.principal, mult := 1 },
  { p := 13721, m := 1, alphaNorm := 13721, kind := WitnessKind.principal, mult := 1 },
  { p := 13751, m := 1, alphaNorm := 13751, kind := WitnessKind.principal, mult := 2 },
  { p := 13757, m := 1, alphaNorm := 13757, kind := WitnessKind.principal, mult := 1 },
  { p := 13759, m := 1, alphaNorm := 13759, kind := WitnessKind.principal, mult := 3 },
  { p := 13763, m := 1, alphaNorm := 13763, kind := WitnessKind.principal, mult := 1 },
  { p := 13789, m := 1, alphaNorm := 13789, kind := WitnessKind.principal, mult := 4 },
  { p := 13807, m := 1, alphaNorm := 13807, kind := WitnessKind.principal, mult := 2 },
  { p := 13829, m := 1, alphaNorm := 13829, kind := WitnessKind.principal, mult := 2 },
  { p := 13831, m := 1, alphaNorm := 13831, kind := WitnessKind.principal, mult := 1 },
  { p := 13873, m := 1, alphaNorm := 13873, kind := WitnessKind.principal, mult := 3 },
  { p := 13877, m := 1, alphaNorm := 13877, kind := WitnessKind.principal, mult := 2 },
  { p := 13879, m := 1, alphaNorm := 13879, kind := WitnessKind.principal, mult := 2 },
  { p := 13883, m := 1, alphaNorm := 13883, kind := WitnessKind.principal, mult := 1 },
  { p := 13901, m := 1, alphaNorm := 13901, kind := WitnessKind.principal, mult := 1 },
  { p := 13903, m := 1, alphaNorm := 13903, kind := WitnessKind.principal, mult := 1 },
  { p := 13913, m := 1, alphaNorm := 13913, kind := WitnessKind.principal, mult := 1 },
  { p := 13921, m := 1, alphaNorm := 13921, kind := WitnessKind.principal, mult := 1 },
  { p := 13933, m := 1, alphaNorm := 13933, kind := WitnessKind.principal, mult := 1 },
  { p := 13963, m := 1, alphaNorm := 13963, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk20 : List BDDFWitness :=
[
  { p := 13967, m := 1, alphaNorm := 13967, kind := WitnessKind.principal, mult := 1 },
  { p := 13997, m := 1, alphaNorm := 13997, kind := WitnessKind.principal, mult := 2 },
  { p := 13999, m := 1, alphaNorm := 13999, kind := WitnessKind.principal, mult := 3 },
  { p := 14009, m := 1, alphaNorm := 14009, kind := WitnessKind.principal, mult := 3 },
  { p := 14029, m := 1, alphaNorm := 14029, kind := WitnessKind.principal, mult := 2 },
  { p := 14051, m := 1, alphaNorm := 14051, kind := WitnessKind.principal, mult := 1 },
  { p := 14057, m := 1, alphaNorm := 14057, kind := WitnessKind.principal, mult := 2 },
  { p := 14071, m := 1, alphaNorm := 14071, kind := WitnessKind.principal, mult := 1 },
  { p := 14081, m := 1, alphaNorm := 14081, kind := WitnessKind.principal, mult := 1 },
  { p := 14083, m := 1, alphaNorm := 14083, kind := WitnessKind.principal, mult := 1 },
  { p := 14087, m := 1, alphaNorm := 14087, kind := WitnessKind.principal, mult := 1 },
  { p := 14107, m := 1, alphaNorm := 14107, kind := WitnessKind.principal, mult := 2 },
  { p := 14149, m := 1, alphaNorm := 14149, kind := WitnessKind.principal, mult := 1 },
  { p := 14153, m := 1, alphaNorm := 14153, kind := WitnessKind.principal, mult := 2 },
  { p := 14159, m := 1, alphaNorm := 14159, kind := WitnessKind.principal, mult := 5 },
  { p := 14173, m := 1, alphaNorm := 14173, kind := WitnessKind.principal, mult := 2 },
  { p := 14207, m := 1, alphaNorm := 14207, kind := WitnessKind.principal, mult := 1 },
  { p := 14243, m := 1, alphaNorm := 14243, kind := WitnessKind.principal, mult := 2 },
  { p := 14249, m := 1, alphaNorm := 14249, kind := WitnessKind.principal, mult := 2 },
  { p := 14251, m := 1, alphaNorm := 14251, kind := WitnessKind.principal, mult := 2 },
  { p := 14281, m := 1, alphaNorm := 14281, kind := WitnessKind.principal, mult := 1 },
  { p := 14293, m := 1, alphaNorm := 14293, kind := WitnessKind.principal, mult := 3 },
  { p := 14303, m := 1, alphaNorm := 14303, kind := WitnessKind.principal, mult := 2 },
  { p := 14321, m := 1, alphaNorm := 14321, kind := WitnessKind.principal, mult := 1 },
  { p := 14323, m := 1, alphaNorm := 14323, kind := WitnessKind.principal, mult := 1 },
  { p := 14327, m := 1, alphaNorm := 14327, kind := WitnessKind.principal, mult := 1 },
  { p := 14347, m := 1, alphaNorm := 14347, kind := WitnessKind.principal, mult := 1 },
  { p := 14369, m := 1, alphaNorm := 14369, kind := WitnessKind.principal, mult := 1 },
  { p := 14387, m := 1, alphaNorm := 14387, kind := WitnessKind.principal, mult := 1 },
  { p := 14389, m := 1, alphaNorm := 14389, kind := WitnessKind.principal, mult := 1 },
  { p := 14401, m := 1, alphaNorm := 14401, kind := WitnessKind.principal, mult := 1 },
  { p := 14407, m := 1, alphaNorm := 14407, kind := WitnessKind.principal, mult := 1 },
  { p := 14437, m := 1, alphaNorm := 14437, kind := WitnessKind.principal, mult := 3 },
  { p := 14447, m := 1, alphaNorm := 14447, kind := WitnessKind.principal, mult := 1 },
  { p := 14449, m := 1, alphaNorm := 14449, kind := WitnessKind.principal, mult := 2 },
  { p := 14461, m := 1, alphaNorm := 14461, kind := WitnessKind.principal, mult := 1 },
  { p := 14503, m := 1, alphaNorm := 14503, kind := WitnessKind.principal, mult := 3 },
  { p := 14533, m := 1, alphaNorm := 14533, kind := WitnessKind.principal, mult := 1 },
  { p := 14537, m := 1, alphaNorm := 14537, kind := WitnessKind.principal, mult := 1 },
  { p := 14543, m := 1, alphaNorm := 14543, kind := WitnessKind.principal, mult := 2 },
  { p := 14549, m := 1, alphaNorm := 14549, kind := WitnessKind.principal, mult := 2 },
  { p := 14561, m := 1, alphaNorm := 14561, kind := WitnessKind.principal, mult := 2 },
  { p := 14563, m := 1, alphaNorm := 14563, kind := WitnessKind.principal, mult := 1 },
  { p := 14591, m := 1, alphaNorm := 14591, kind := WitnessKind.principal, mult := 1 },
  { p := 14621, m := 1, alphaNorm := 14621, kind := WitnessKind.principal, mult := 1 },
  { p := 14629, m := 1, alphaNorm := 14629, kind := WitnessKind.principal, mult := 1 },
  { p := 14633, m := 1, alphaNorm := 14633, kind := WitnessKind.principal, mult := 1 },
  { p := 14639, m := 1, alphaNorm := 14639, kind := WitnessKind.principal, mult := 1 },
  { p := 14653, m := 1, alphaNorm := 14653, kind := WitnessKind.principal, mult := 2 },
  { p := 14669, m := 1, alphaNorm := 14669, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk21 : List BDDFWitness :=
[
  { p := 14683, m := 1, alphaNorm := 14683, kind := WitnessKind.principal, mult := 1 },
  { p := 14699, m := 1, alphaNorm := 14699, kind := WitnessKind.principal, mult := 1 },
  { p := 14731, m := 1, alphaNorm := 14731, kind := WitnessKind.principal, mult := 3 },
  { p := 14737, m := 1, alphaNorm := 14737, kind := WitnessKind.principal, mult := 2 },
  { p := 14753, m := 1, alphaNorm := 14753, kind := WitnessKind.principal, mult := 2 },
  { p := 14767, m := 1, alphaNorm := 14767, kind := WitnessKind.principal, mult := 1 },
  { p := 14783, m := 1, alphaNorm := 14783, kind := WitnessKind.principal, mult := 1 },
  { p := 14813, m := 1, alphaNorm := 14813, kind := WitnessKind.principal, mult := 1 },
  { p := 14821, m := 1, alphaNorm := 14821, kind := WitnessKind.principal, mult := 3 },
  { p := 14827, m := 1, alphaNorm := 14827, kind := WitnessKind.principal, mult := 3 },
  { p := 14831, m := 1, alphaNorm := 14831, kind := WitnessKind.principal, mult := 2 },
  { p := 14843, m := 1, alphaNorm := 14843, kind := WitnessKind.principal, mult := 3 },
  { p := 14867, m := 1, alphaNorm := 14867, kind := WitnessKind.principal, mult := 1 },
  { p := 14887, m := 1, alphaNorm := 14887, kind := WitnessKind.principal, mult := 2 },
  { p := 14923, m := 1, alphaNorm := 14923, kind := WitnessKind.principal, mult := 2 },
  { p := 14939, m := 1, alphaNorm := 14939, kind := WitnessKind.principal, mult := 1 },
  { p := 14951, m := 1, alphaNorm := 14951, kind := WitnessKind.principal, mult := 3 },
  { p := 14969, m := 1, alphaNorm := 14969, kind := WitnessKind.principal, mult := 1 },
  { p := 15013, m := 1, alphaNorm := 15013, kind := WitnessKind.principal, mult := 2 },
  { p := 15017, m := 1, alphaNorm := 15017, kind := WitnessKind.principal, mult := 1 },
  { p := 15053, m := 1, alphaNorm := 15053, kind := WitnessKind.principal, mult := 2 },
  { p := 15073, m := 1, alphaNorm := 15073, kind := WitnessKind.principal, mult := 1 },
  { p := 15077, m := 1, alphaNorm := 15077, kind := WitnessKind.principal, mult := 1 },
  { p := 15091, m := 1, alphaNorm := 15091, kind := WitnessKind.principal, mult := 1 },
  { p := 15107, m := 1, alphaNorm := 15107, kind := WitnessKind.principal, mult := 1 },
  { p := 15131, m := 1, alphaNorm := 15131, kind := WitnessKind.principal, mult := 1 },
  { p := 15137, m := 1, alphaNorm := 15137, kind := WitnessKind.principal, mult := 4 },
  { p := 15149, m := 1, alphaNorm := 15149, kind := WitnessKind.principal, mult := 2 },
  { p := 15173, m := 1, alphaNorm := 15173, kind := WitnessKind.principal, mult := 2 },
  { p := 15193, m := 1, alphaNorm := 15193, kind := WitnessKind.principal, mult := 1 },
  { p := 15227, m := 1, alphaNorm := 15227, kind := WitnessKind.principal, mult := 1 },
  { p := 15233, m := 1, alphaNorm := 15233, kind := WitnessKind.principal, mult := 2 },
  { p := 15241, m := 1, alphaNorm := 15241, kind := WitnessKind.principal, mult := 1 },
  { p := 15259, m := 1, alphaNorm := 15259, kind := WitnessKind.principal, mult := 1 },
  { p := 15263, m := 1, alphaNorm := 15263, kind := WitnessKind.principal, mult := 1 },
  { p := 15287, m := 1, alphaNorm := 15287, kind := WitnessKind.principal, mult := 2 },
  { p := 15289, m := 1, alphaNorm := 15289, kind := WitnessKind.principal, mult := 2 },
  { p := 15299, m := 1, alphaNorm := 15299, kind := WitnessKind.principal, mult := 1 },
  { p := 15307, m := 1, alphaNorm := 15307, kind := WitnessKind.principal, mult := 2 },
  { p := 15319, m := 1, alphaNorm := 15319, kind := WitnessKind.principal, mult := 1 },
  { p := 15329, m := 1, alphaNorm := 15329, kind := WitnessKind.principal, mult := 1 },
  { p := 15361, m := 1, alphaNorm := 15361, kind := WitnessKind.principal, mult := 2 },
  { p := 15391, m := 1, alphaNorm := 15391, kind := WitnessKind.principal, mult := 1 },
  { p := 15413, m := 1, alphaNorm := 15413, kind := WitnessKind.principal, mult := 2 },
  { p := 15427, m := 1, alphaNorm := 15427, kind := WitnessKind.principal, mult := 2 },
  { p := 15461, m := 1, alphaNorm := 15461, kind := WitnessKind.principal, mult := 2 },
  { p := 15467, m := 1, alphaNorm := 15467, kind := WitnessKind.principal, mult := 2 },
  { p := 15473, m := 1, alphaNorm := 15473, kind := WitnessKind.principal, mult := 1 },
  { p := 15493, m := 1, alphaNorm := 15493, kind := WitnessKind.principal, mult := 1 },
  { p := 15497, m := 1, alphaNorm := 15497, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk22 : List BDDFWitness :=
[
  { p := 15511, m := 1, alphaNorm := 15511, kind := WitnessKind.principal, mult := 1 },
  { p := 15541, m := 1, alphaNorm := 15541, kind := WitnessKind.principal, mult := 1 },
  { p := 15551, m := 1, alphaNorm := 15551, kind := WitnessKind.principal, mult := 2 },
  { p := 15559, m := 1, alphaNorm := 15559, kind := WitnessKind.principal, mult := 2 },
  { p := 15569, m := 1, alphaNorm := 15569, kind := WitnessKind.principal, mult := 2 },
  { p := 15583, m := 1, alphaNorm := 15583, kind := WitnessKind.principal, mult := 2 },
  { p := 15601, m := 1, alphaNorm := 15601, kind := WitnessKind.principal, mult := 1 },
  { p := 15619, m := 1, alphaNorm := 15619, kind := WitnessKind.principal, mult := 1 },
  { p := 15641, m := 1, alphaNorm := 15641, kind := WitnessKind.principal, mult := 1 },
  { p := 15647, m := 1, alphaNorm := 15647, kind := WitnessKind.principal, mult := 1 },
  { p := 15649, m := 1, alphaNorm := 15649, kind := WitnessKind.principal, mult := 2 },
  { p := 15661, m := 1, alphaNorm := 15661, kind := WitnessKind.principal, mult := 2 },
  { p := 15667, m := 1, alphaNorm := 15667, kind := WitnessKind.principal, mult := 2 },
  { p := 15671, m := 1, alphaNorm := 15671, kind := WitnessKind.principal, mult := 1 },
  { p := 15683, m := 1, alphaNorm := 15683, kind := WitnessKind.principal, mult := 1 },
  { p := 15733, m := 1, alphaNorm := 15733, kind := WitnessKind.principal, mult := 2 },
  { p := 15737, m := 1, alphaNorm := 15737, kind := WitnessKind.principal, mult := 2 },
  { p := 15749, m := 1, alphaNorm := 15749, kind := WitnessKind.principal, mult := 1 },
  { p := 15761, m := 1, alphaNorm := 15761, kind := WitnessKind.principal, mult := 1 },
  { p := 15767, m := 1, alphaNorm := 15767, kind := WitnessKind.principal, mult := 3 },
  { p := 15773, m := 1, alphaNorm := 15773, kind := WitnessKind.principal, mult := 1 },
  { p := 15797, m := 1, alphaNorm := 15797, kind := WitnessKind.principal, mult := 1 },
  { p := 15809, m := 1, alphaNorm := 15809, kind := WitnessKind.principal, mult := 2 },
  { p := 15877, m := 1, alphaNorm := 15877, kind := WitnessKind.principal, mult := 1 },
  { p := 15887, m := 1, alphaNorm := 15887, kind := WitnessKind.principal, mult := 1 },
  { p := 15889, m := 1, alphaNorm := 15889, kind := WitnessKind.principal, mult := 1 },
  { p := 15907, m := 1, alphaNorm := 15907, kind := WitnessKind.principal, mult := 2 },
  { p := 15913, m := 1, alphaNorm := 15913, kind := WitnessKind.principal, mult := 1 },
  { p := 15923, m := 1, alphaNorm := 15923, kind := WitnessKind.principal, mult := 2 },
  { p := 15973, m := 1, alphaNorm := 15973, kind := WitnessKind.principal, mult := 1 },
  { p := 15991, m := 1, alphaNorm := 15991, kind := WitnessKind.principal, mult := 1 },
  { p := 16001, m := 1, alphaNorm := 16001, kind := WitnessKind.principal, mult := 1 },
  { p := 16007, m := 1, alphaNorm := 16007, kind := WitnessKind.principal, mult := 1 },
  { p := 16057, m := 1, alphaNorm := 16057, kind := WitnessKind.principal, mult := 2 },
  { p := 16063, m := 1, alphaNorm := 16063, kind := WitnessKind.principal, mult := 2 },
  { p := 16067, m := 1, alphaNorm := 16067, kind := WitnessKind.principal, mult := 2 },
  { p := 16073, m := 1, alphaNorm := 16073, kind := WitnessKind.principal, mult := 2 },
  { p := 16091, m := 1, alphaNorm := 16091, kind := WitnessKind.principal, mult := 1 },
  { p := 16097, m := 1, alphaNorm := 16097, kind := WitnessKind.principal, mult := 1 },
  { p := 16103, m := 1, alphaNorm := 16103, kind := WitnessKind.principal, mult := 3 },
  { p := 16111, m := 1, alphaNorm := 16111, kind := WitnessKind.principal, mult := 1 },
  { p := 16141, m := 1, alphaNorm := 16141, kind := WitnessKind.principal, mult := 1 },
  { p := 16183, m := 1, alphaNorm := 16183, kind := WitnessKind.principal, mult := 1 },
  { p := 16187, m := 1, alphaNorm := 16187, kind := WitnessKind.principal, mult := 2 },
  { p := 16189, m := 1, alphaNorm := 16189, kind := WitnessKind.principal, mult := 2 },
  { p := 16193, m := 1, alphaNorm := 16193, kind := WitnessKind.principal, mult := 1 },
  { p := 16217, m := 1, alphaNorm := 16217, kind := WitnessKind.principal, mult := 3 },
  { p := 16223, m := 1, alphaNorm := 16223, kind := WitnessKind.principal, mult := 2 },
  { p := 16229, m := 1, alphaNorm := 16229, kind := WitnessKind.principal, mult := 1 },
  { p := 16231, m := 1, alphaNorm := 16231, kind := WitnessKind.principal, mult := 2 }
]

def witnessesChunk23 : List BDDFWitness :=
[
  { p := 16249, m := 1, alphaNorm := 16249, kind := WitnessKind.principal, mult := 2 },
  { p := 16253, m := 1, alphaNorm := 16253, kind := WitnessKind.principal, mult := 3 },
  { p := 16267, m := 1, alphaNorm := 16267, kind := WitnessKind.principal, mult := 1 },
  { p := 16301, m := 1, alphaNorm := 16301, kind := WitnessKind.principal, mult := 1 },
  { p := 16319, m := 1, alphaNorm := 16319, kind := WitnessKind.principal, mult := 2 },
  { p := 16333, m := 1, alphaNorm := 16333, kind := WitnessKind.principal, mult := 1 },
  { p := 16339, m := 1, alphaNorm := 16339, kind := WitnessKind.principal, mult := 1 },
  { p := 16349, m := 1, alphaNorm := 16349, kind := WitnessKind.principal, mult := 1 },
  { p := 16361, m := 1, alphaNorm := 16361, kind := WitnessKind.principal, mult := 1 },
  { p := 16369, m := 1, alphaNorm := 16369, kind := WitnessKind.principal, mult := 1 },
  { p := 16381, m := 1, alphaNorm := 16381, kind := WitnessKind.principal, mult := 3 },
  { p := 16411, m := 1, alphaNorm := 16411, kind := WitnessKind.principal, mult := 2 },
  { p := 16417, m := 1, alphaNorm := 16417, kind := WitnessKind.principal, mult := 2 },
  { p := 16433, m := 1, alphaNorm := 16433, kind := WitnessKind.principal, mult := 1 },
  { p := 16447, m := 1, alphaNorm := 16447, kind := WitnessKind.principal, mult := 2 },
  { p := 16453, m := 1, alphaNorm := 16453, kind := WitnessKind.principal, mult := 4 },
  { p := 16493, m := 1, alphaNorm := 16493, kind := WitnessKind.principal, mult := 1 },
  { p := 16519, m := 1, alphaNorm := 16519, kind := WitnessKind.principal, mult := 1 },
  { p := 16529, m := 1, alphaNorm := 16529, kind := WitnessKind.principal, mult := 3 },
  { p := 16547, m := 1, alphaNorm := 16547, kind := WitnessKind.principal, mult := 2 },
  { p := 16561, m := 1, alphaNorm := 16561, kind := WitnessKind.principal, mult := 1 },
  { p := 16573, m := 1, alphaNorm := 16573, kind := WitnessKind.principal, mult := 3 },
  { p := 16603, m := 1, alphaNorm := 16603, kind := WitnessKind.principal, mult := 2 },
  { p := 16607, m := 1, alphaNorm := 16607, kind := WitnessKind.principal, mult := 4 },
  { p := 16619, m := 1, alphaNorm := 16619, kind := WitnessKind.principal, mult := 1 },
  { p := 16631, m := 1, alphaNorm := 16631, kind := WitnessKind.principal, mult := 2 },
  { p := 16633, m := 1, alphaNorm := 16633, kind := WitnessKind.principal, mult := 2 },
  { p := 16649, m := 1, alphaNorm := 16649, kind := WitnessKind.principal, mult := 1 },
  { p := 16651, m := 1, alphaNorm := 16651, kind := WitnessKind.principal, mult := 2 },
  { p := 16661, m := 1, alphaNorm := 16661, kind := WitnessKind.principal, mult := 2 },
  { p := 16691, m := 1, alphaNorm := 16691, kind := WitnessKind.principal, mult := 1 },
  { p := 16703, m := 1, alphaNorm := 16703, kind := WitnessKind.principal, mult := 1 },
  { p := 16729, m := 1, alphaNorm := 16729, kind := WitnessKind.principal, mult := 1 },
  { p := 16741, m := 1, alphaNorm := 16741, kind := WitnessKind.principal, mult := 1 },
  { p := 16759, m := 1, alphaNorm := 16759, kind := WitnessKind.principal, mult := 1 },
  { p := 16787, m := 1, alphaNorm := 16787, kind := WitnessKind.principal, mult := 2 },
  { p := 16811, m := 1, alphaNorm := 16811, kind := WitnessKind.principal, mult := 2 },
  { p := 16823, m := 1, alphaNorm := 16823, kind := WitnessKind.principal, mult := 2 },
  { p := 16831, m := 1, alphaNorm := 16831, kind := WitnessKind.principal, mult := 2 },
  { p := 16843, m := 1, alphaNorm := 16843, kind := WitnessKind.principal, mult := 1 },
  { p := 16879, m := 1, alphaNorm := 16879, kind := WitnessKind.principal, mult := 2 },
  { p := 16889, m := 1, alphaNorm := 16889, kind := WitnessKind.principal, mult := 1 },
  { p := 16901, m := 1, alphaNorm := 16901, kind := WitnessKind.principal, mult := 1 },
  { p := 16927, m := 1, alphaNorm := 16927, kind := WitnessKind.principal, mult := 1 },
  { p := 16931, m := 1, alphaNorm := 16931, kind := WitnessKind.principal, mult := 2 },
  { p := 16937, m := 1, alphaNorm := 16937, kind := WitnessKind.principal, mult := 1 },
  { p := 16963, m := 1, alphaNorm := 16963, kind := WitnessKind.principal, mult := 1 },
  { p := 16981, m := 1, alphaNorm := 16981, kind := WitnessKind.principal, mult := 1 },
  { p := 16993, m := 1, alphaNorm := 16993, kind := WitnessKind.principal, mult := 1 },
  { p := 17011, m := 1, alphaNorm := 17011, kind := WitnessKind.principal, mult := 2 }
]

def witnessesChunk24 : List BDDFWitness :=
[
  { p := 17027, m := 1, alphaNorm := 17027, kind := WitnessKind.principal, mult := 2 },
  { p := 17029, m := 1, alphaNorm := 17029, kind := WitnessKind.principal, mult := 2 },
  { p := 17047, m := 1, alphaNorm := 17047, kind := WitnessKind.principal, mult := 1 },
  { p := 17077, m := 1, alphaNorm := 17077, kind := WitnessKind.principal, mult := 1 },
  { p := 17093, m := 1, alphaNorm := 17093, kind := WitnessKind.principal, mult := 1 },
  { p := 17107, m := 1, alphaNorm := 17107, kind := WitnessKind.principal, mult := 2 },
  { p := 17117, m := 1, alphaNorm := 17117, kind := WitnessKind.principal, mult := 1 },
  { p := 17167, m := 1, alphaNorm := 17167, kind := WitnessKind.principal, mult := 1 },
  { p := 17191, m := 1, alphaNorm := 17191, kind := WitnessKind.principal, mult := 2 },
  { p := 17203, m := 1, alphaNorm := 17203, kind := WitnessKind.principal, mult := 2 },
  { p := 17207, m := 1, alphaNorm := 17207, kind := WitnessKind.principal, mult := 1 },
  { p := 17209, m := 1, alphaNorm := 17209, kind := WitnessKind.principal, mult := 4 },
  { p := 17231, m := 1, alphaNorm := 17231, kind := WitnessKind.principal, mult := 1 },
  { p := 17293, m := 1, alphaNorm := 17293, kind := WitnessKind.principal, mult := 1 },
  { p := 17299, m := 1, alphaNorm := 17299, kind := WitnessKind.principal, mult := 3 },
  { p := 17333, m := 1, alphaNorm := 17333, kind := WitnessKind.principal, mult := 1 },
  { p := 17341, m := 1, alphaNorm := 17341, kind := WitnessKind.principal, mult := 2 },
  { p := 17351, m := 1, alphaNorm := 17351, kind := WitnessKind.principal, mult := 1 },
  { p := 17359, m := 1, alphaNorm := 17359, kind := WitnessKind.principal, mult := 1 },
  { p := 17377, m := 1, alphaNorm := 17377, kind := WitnessKind.principal, mult := 1 },
  { p := 17383, m := 1, alphaNorm := 17383, kind := WitnessKind.principal, mult := 2 },
  { p := 17389, m := 1, alphaNorm := 17389, kind := WitnessKind.principal, mult := 3 },
  { p := 17417, m := 1, alphaNorm := 17417, kind := WitnessKind.principal, mult := 2 },
  { p := 17431, m := 1, alphaNorm := 17431, kind := WitnessKind.principal, mult := 3 },
  { p := 17449, m := 1, alphaNorm := 17449, kind := WitnessKind.principal, mult := 1 },
  { p := 17467, m := 1, alphaNorm := 17467, kind := WitnessKind.principal, mult := 1 },
  { p := 17477, m := 1, alphaNorm := 17477, kind := WitnessKind.principal, mult := 1 },
  { p := 17483, m := 1, alphaNorm := 17483, kind := WitnessKind.principal, mult := 1 },
  { p := 17539, m := 1, alphaNorm := 17539, kind := WitnessKind.principal, mult := 2 },
  { p := 17551, m := 1, alphaNorm := 17551, kind := WitnessKind.principal, mult := 2 },
  { p := 17569, m := 1, alphaNorm := 17569, kind := WitnessKind.principal, mult := 1 },
  { p := 17573, m := 1, alphaNorm := 17573, kind := WitnessKind.principal, mult := 1 },
  { p := 17579, m := 1, alphaNorm := 17579, kind := WitnessKind.principal, mult := 3 },
  { p := 17581, m := 1, alphaNorm := 17581, kind := WitnessKind.principal, mult := 1 },
  { p := 17599, m := 1, alphaNorm := 17599, kind := WitnessKind.principal, mult := 1 },
  { p := 17609, m := 1, alphaNorm := 17609, kind := WitnessKind.principal, mult := 3 },
  { p := 17657, m := 1, alphaNorm := 17657, kind := WitnessKind.principal, mult := 1 },
  { p := 17659, m := 1, alphaNorm := 17659, kind := WitnessKind.principal, mult := 3 },
  { p := 17669, m := 1, alphaNorm := 17669, kind := WitnessKind.principal, mult := 1 },
  { p := 17681, m := 1, alphaNorm := 17681, kind := WitnessKind.principal, mult := 1 },
  { p := 17713, m := 1, alphaNorm := 17713, kind := WitnessKind.principal, mult := 1 },
  { p := 17729, m := 1, alphaNorm := 17729, kind := WitnessKind.principal, mult := 1 },
  { p := 17737, m := 1, alphaNorm := 17737, kind := WitnessKind.principal, mult := 3 },
  { p := 17747, m := 1, alphaNorm := 17747, kind := WitnessKind.principal, mult := 1 },
  { p := 17749, m := 1, alphaNorm := 17749, kind := WitnessKind.principal, mult := 2 },
  { p := 17761, m := 1, alphaNorm := 17761, kind := WitnessKind.principal, mult := 1 },
  { p := 17783, m := 1, alphaNorm := 17783, kind := WitnessKind.principal, mult := 1 },
  { p := 17789, m := 1, alphaNorm := 17789, kind := WitnessKind.principal, mult := 1 },
  { p := 17791, m := 1, alphaNorm := 17791, kind := WitnessKind.principal, mult := 2 },
  { p := 17807, m := 1, alphaNorm := 17807, kind := WitnessKind.principal, mult := 3 }
]

def witnessesChunk25 : List BDDFWitness :=
[
  { p := 17837, m := 1, alphaNorm := 17837, kind := WitnessKind.principal, mult := 1 },
  { p := 17839, m := 1, alphaNorm := 17839, kind := WitnessKind.principal, mult := 1 },
  { p := 17851, m := 1, alphaNorm := 17851, kind := WitnessKind.principal, mult := 1 },
  { p := 17881, m := 1, alphaNorm := 17881, kind := WitnessKind.principal, mult := 1 },
  { p := 17891, m := 1, alphaNorm := 17891, kind := WitnessKind.principal, mult := 3 },
  { p := 17903, m := 1, alphaNorm := 17903, kind := WitnessKind.principal, mult := 3 },
  { p := 17909, m := 1, alphaNorm := 17909, kind := WitnessKind.principal, mult := 1 },
  { p := 17911, m := 1, alphaNorm := 17911, kind := WitnessKind.principal, mult := 1 },
  { p := 17921, m := 1, alphaNorm := 17921, kind := WitnessKind.principal, mult := 1 },
  { p := 17929, m := 1, alphaNorm := 17929, kind := WitnessKind.principal, mult := 2 },
  { p := 17957, m := 1, alphaNorm := 17957, kind := WitnessKind.principal, mult := 1 },
  { p := 17959, m := 1, alphaNorm := 17959, kind := WitnessKind.principal, mult := 2 },
  { p := 17971, m := 1, alphaNorm := 17971, kind := WitnessKind.principal, mult := 2 },
  { p := 17989, m := 1, alphaNorm := 17989, kind := WitnessKind.principal, mult := 1 },
  { p := 18041, m := 1, alphaNorm := 18041, kind := WitnessKind.principal, mult := 3 },
  { p := 18047, m := 1, alphaNorm := 18047, kind := WitnessKind.principal, mult := 1 },
  { p := 18059, m := 1, alphaNorm := 18059, kind := WitnessKind.principal, mult := 1 },
  { p := 18061, m := 1, alphaNorm := 18061, kind := WitnessKind.principal, mult := 1 },
  { p := 18077, m := 1, alphaNorm := 18077, kind := WitnessKind.principal, mult := 1 },
  { p := 18119, m := 1, alphaNorm := 18119, kind := WitnessKind.principal, mult := 1 },
  { p := 18127, m := 1, alphaNorm := 18127, kind := WitnessKind.principal, mult := 1 },
  { p := 18131, m := 1, alphaNorm := 18131, kind := WitnessKind.principal, mult := 1 },
  { p := 18143, m := 1, alphaNorm := 18143, kind := WitnessKind.principal, mult := 1 },
  { p := 18191, m := 1, alphaNorm := 18191, kind := WitnessKind.principal, mult := 1 },
  { p := 18199, m := 1, alphaNorm := 18199, kind := WitnessKind.principal, mult := 1 },
  { p := 18217, m := 1, alphaNorm := 18217, kind := WitnessKind.principal, mult := 3 },
  { p := 18229, m := 1, alphaNorm := 18229, kind := WitnessKind.principal, mult := 1 },
  { p := 18233, m := 1, alphaNorm := 18233, kind := WitnessKind.principal, mult := 1 },
  { p := 18251, m := 1, alphaNorm := 18251, kind := WitnessKind.principal, mult := 2 },
  { p := 18253, m := 1, alphaNorm := 18253, kind := WitnessKind.principal, mult := 3 },
  { p := 18269, m := 1, alphaNorm := 18269, kind := WitnessKind.principal, mult := 2 },
  { p := 18287, m := 1, alphaNorm := 18287, kind := WitnessKind.principal, mult := 1 },
  { p := 18289, m := 1, alphaNorm := 18289, kind := WitnessKind.principal, mult := 1 },
  { p := 18301, m := 1, alphaNorm := 18301, kind := WitnessKind.principal, mult := 2 },
  { p := 18307, m := 1, alphaNorm := 18307, kind := WitnessKind.principal, mult := 1 },
  { p := 18311, m := 1, alphaNorm := 18311, kind := WitnessKind.principal, mult := 1 },
  { p := 18313, m := 1, alphaNorm := 18313, kind := WitnessKind.principal, mult := 1 },
  { p := 18329, m := 1, alphaNorm := 18329, kind := WitnessKind.principal, mult := 3 },
  { p := 18341, m := 1, alphaNorm := 18341, kind := WitnessKind.principal, mult := 1 },
  { p := 18353, m := 1, alphaNorm := 18353, kind := WitnessKind.principal, mult := 2 },
  { p := 18367, m := 1, alphaNorm := 18367, kind := WitnessKind.principal, mult := 5 },
  { p := 18401, m := 1, alphaNorm := 18401, kind := WitnessKind.principal, mult := 1 },
  { p := 18427, m := 1, alphaNorm := 18427, kind := WitnessKind.principal, mult := 2 },
  { p := 18433, m := 1, alphaNorm := 18433, kind := WitnessKind.principal, mult := 1 },
  { p := 18439, m := 1, alphaNorm := 18439, kind := WitnessKind.principal, mult := 1 },
  { p := 18451, m := 1, alphaNorm := 18451, kind := WitnessKind.principal, mult := 2 },
  { p := 18457, m := 1, alphaNorm := 18457, kind := WitnessKind.principal, mult := 1 },
  { p := 18481, m := 1, alphaNorm := 18481, kind := WitnessKind.principal, mult := 1 },
  { p := 18503, m := 1, alphaNorm := 18503, kind := WitnessKind.principal, mult := 1 },
  { p := 18517, m := 1, alphaNorm := 18517, kind := WitnessKind.principal, mult := 3 }
]

def witnessesChunk26 : List BDDFWitness :=
[
  { p := 18523, m := 1, alphaNorm := 18523, kind := WitnessKind.principal, mult := 2 },
  { p := 18539, m := 1, alphaNorm := 18539, kind := WitnessKind.principal, mult := 2 },
  { p := 18583, m := 1, alphaNorm := 18583, kind := WitnessKind.principal, mult := 1 },
  { p := 18587, m := 1, alphaNorm := 18587, kind := WitnessKind.principal, mult := 2 },
  { p := 18617, m := 1, alphaNorm := 18617, kind := WitnessKind.principal, mult := 1 },
  { p := 18637, m := 1, alphaNorm := 18637, kind := WitnessKind.principal, mult := 1 },
  { p := 18671, m := 1, alphaNorm := 18671, kind := WitnessKind.principal, mult := 1 },
  { p := 18679, m := 1, alphaNorm := 18679, kind := WitnessKind.principal, mult := 1 },
  { p := 18691, m := 1, alphaNorm := 18691, kind := WitnessKind.principal, mult := 1 },
  { p := 18701, m := 1, alphaNorm := 18701, kind := WitnessKind.principal, mult := 2 },
  { p := 18719, m := 1, alphaNorm := 18719, kind := WitnessKind.principal, mult := 1 },
  { p := 18749, m := 1, alphaNorm := 18749, kind := WitnessKind.principal, mult := 1 },
  { p := 18773, m := 1, alphaNorm := 18773, kind := WitnessKind.principal, mult := 1 },
  { p := 18787, m := 1, alphaNorm := 18787, kind := WitnessKind.principal, mult := 1 },
  { p := 18839, m := 1, alphaNorm := 18839, kind := WitnessKind.principal, mult := 1 },
  { p := 18899, m := 1, alphaNorm := 18899, kind := WitnessKind.principal, mult := 1 },
  { p := 18913, m := 1, alphaNorm := 18913, kind := WitnessKind.principal, mult := 1 },
  { p := 18919, m := 1, alphaNorm := 18919, kind := WitnessKind.principal, mult := 1 },
  { p := 18947, m := 1, alphaNorm := 18947, kind := WitnessKind.principal, mult := 1 },
  { p := 18959, m := 1, alphaNorm := 18959, kind := WitnessKind.principal, mult := 1 },
  { p := 18973, m := 1, alphaNorm := 18973, kind := WitnessKind.principal, mult := 1 },
  { p := 18979, m := 1, alphaNorm := 18979, kind := WitnessKind.principal, mult := 3 },
  { p := 19001, m := 1, alphaNorm := 19001, kind := WitnessKind.principal, mult := 1 },
  { p := 19051, m := 1, alphaNorm := 19051, kind := WitnessKind.principal, mult := 1 },
  { p := 19069, m := 1, alphaNorm := 19069, kind := WitnessKind.principal, mult := 1 },
  { p := 19079, m := 1, alphaNorm := 19079, kind := WitnessKind.principal, mult := 1 },
  { p := 19081, m := 1, alphaNorm := 19081, kind := WitnessKind.principal, mult := 2 },
  { p := 19139, m := 1, alphaNorm := 19139, kind := WitnessKind.principal, mult := 1 },
  { p := 19141, m := 1, alphaNorm := 19141, kind := WitnessKind.principal, mult := 1 },
  { p := 19163, m := 1, alphaNorm := 19163, kind := WitnessKind.principal, mult := 5 },
  { p := 19181, m := 1, alphaNorm := 19181, kind := WitnessKind.principal, mult := 1 },
  { p := 19183, m := 1, alphaNorm := 19183, kind := WitnessKind.principal, mult := 1 },
  { p := 19207, m := 1, alphaNorm := 19207, kind := WitnessKind.principal, mult := 4 },
  { p := 19211, m := 1, alphaNorm := 19211, kind := WitnessKind.principal, mult := 1 },
  { p := 19213, m := 1, alphaNorm := 19213, kind := WitnessKind.principal, mult := 1 },
  { p := 19219, m := 1, alphaNorm := 19219, kind := WitnessKind.principal, mult := 1 },
  { p := 19231, m := 1, alphaNorm := 19231, kind := WitnessKind.principal, mult := 4 },
  { p := 19249, m := 1, alphaNorm := 19249, kind := WitnessKind.principal, mult := 1 },
  { p := 19267, m := 1, alphaNorm := 19267, kind := WitnessKind.principal, mult := 1 },
  { p := 19273, m := 1, alphaNorm := 19273, kind := WitnessKind.principal, mult := 2 },
  { p := 19289, m := 1, alphaNorm := 19289, kind := WitnessKind.principal, mult := 1 },
  { p := 19301, m := 1, alphaNorm := 19301, kind := WitnessKind.principal, mult := 2 },
  { p := 19333, m := 1, alphaNorm := 19333, kind := WitnessKind.principal, mult := 2 },
  { p := 19379, m := 1, alphaNorm := 19379, kind := WitnessKind.principal, mult := 1 },
  { p := 19381, m := 1, alphaNorm := 19381, kind := WitnessKind.principal, mult := 2 },
  { p := 19387, m := 1, alphaNorm := 19387, kind := WitnessKind.principal, mult := 1 },
  { p := 19391, m := 1, alphaNorm := 19391, kind := WitnessKind.principal, mult := 1 },
  { p := 19421, m := 1, alphaNorm := 19421, kind := WitnessKind.principal, mult := 1 },
  { p := 19429, m := 1, alphaNorm := 19429, kind := WitnessKind.principal, mult := 2 },
  { p := 19441, m := 1, alphaNorm := 19441, kind := WitnessKind.principal, mult := 2 }
]

def witnessesChunk27 : List BDDFWitness :=
[
  { p := 19447, m := 1, alphaNorm := 19447, kind := WitnessKind.principal, mult := 1 },
  { p := 19463, m := 1, alphaNorm := 19463, kind := WitnessKind.principal, mult := 1 },
  { p := 19469, m := 1, alphaNorm := 19469, kind := WitnessKind.principal, mult := 1 },
  { p := 19471, m := 1, alphaNorm := 19471, kind := WitnessKind.principal, mult := 1 },
  { p := 19477, m := 1, alphaNorm := 19477, kind := WitnessKind.principal, mult := 1 },
  { p := 19507, m := 1, alphaNorm := 19507, kind := WitnessKind.principal, mult := 1 },
  { p := 19531, m := 1, alphaNorm := 19531, kind := WitnessKind.principal, mult := 1 },
  { p := 19541, m := 1, alphaNorm := 19541, kind := WitnessKind.principal, mult := 1 },
  { p := 19543, m := 1, alphaNorm := 19543, kind := WitnessKind.principal, mult := 1 },
  { p := 19553, m := 1, alphaNorm := 19553, kind := WitnessKind.principal, mult := 1 },
  { p := 19559, m := 1, alphaNorm := 19559, kind := WitnessKind.principal, mult := 1 },
  { p := 19571, m := 1, alphaNorm := 19571, kind := WitnessKind.principal, mult := 1 },
  { p := 19603, m := 1, alphaNorm := 19603, kind := WitnessKind.principal, mult := 2 },
  { p := 19609, m := 1, alphaNorm := 19609, kind := WitnessKind.principal, mult := 1 },
  { p := 19661, m := 1, alphaNorm := 19661, kind := WitnessKind.principal, mult := 1 },
  { p := 19681, m := 1, alphaNorm := 19681, kind := WitnessKind.principal, mult := 1 },
  { p := 19687, m := 1, alphaNorm := 19687, kind := WitnessKind.principal, mult := 2 },
  { p := 19699, m := 1, alphaNorm := 19699, kind := WitnessKind.principal, mult := 2 },
  { p := 19717, m := 1, alphaNorm := 19717, kind := WitnessKind.principal, mult := 1 },
  { p := 19739, m := 1, alphaNorm := 19739, kind := WitnessKind.principal, mult := 1 },
  { p := 19751, m := 1, alphaNorm := 19751, kind := WitnessKind.principal, mult := 1 },
  { p := 19753, m := 1, alphaNorm := 19753, kind := WitnessKind.principal, mult := 1 },
  { p := 19759, m := 1, alphaNorm := 19759, kind := WitnessKind.principal, mult := 2 },
  { p := 19777, m := 1, alphaNorm := 19777, kind := WitnessKind.principal, mult := 1 },
  { p := 19801, m := 1, alphaNorm := 19801, kind := WitnessKind.principal, mult := 1 },
  { p := 19819, m := 1, alphaNorm := 19819, kind := WitnessKind.principal, mult := 2 },
  { p := 19841, m := 1, alphaNorm := 19841, kind := WitnessKind.principal, mult := 1 },
  { p := 19853, m := 1, alphaNorm := 19853, kind := WitnessKind.principal, mult := 2 },
  { p := 19861, m := 1, alphaNorm := 19861, kind := WitnessKind.principal, mult := 1 },
  { p := 19867, m := 1, alphaNorm := 19867, kind := WitnessKind.principal, mult := 1 },
  { p := 19889, m := 1, alphaNorm := 19889, kind := WitnessKind.principal, mult := 3 },
  { p := 19891, m := 1, alphaNorm := 19891, kind := WitnessKind.principal, mult := 3 },
  { p := 19919, m := 1, alphaNorm := 19919, kind := WitnessKind.principal, mult := 3 },
  { p := 19927, m := 1, alphaNorm := 19927, kind := WitnessKind.principal, mult := 2 },
  { p := 19961, m := 1, alphaNorm := 19961, kind := WitnessKind.principal, mult := 1 },
  { p := 19973, m := 1, alphaNorm := 19973, kind := WitnessKind.principal, mult := 5 },
  { p := 19979, m := 1, alphaNorm := 19979, kind := WitnessKind.principal, mult := 3 },
  { p := 19993, m := 1, alphaNorm := 19993, kind := WitnessKind.principal, mult := 2 },
  { p := 19997, m := 1, alphaNorm := 19997, kind := WitnessKind.principal, mult := 2 },
  { p := 20011, m := 1, alphaNorm := 20011, kind := WitnessKind.principal, mult := 2 },
  { p := 20021, m := 1, alphaNorm := 20021, kind := WitnessKind.principal, mult := 1 },
  { p := 20029, m := 1, alphaNorm := 20029, kind := WitnessKind.principal, mult := 1 },
  { p := 20047, m := 1, alphaNorm := 20047, kind := WitnessKind.principal, mult := 1 },
  { p := 20051, m := 1, alphaNorm := 20051, kind := WitnessKind.principal, mult := 1 },
  { p := 20063, m := 1, alphaNorm := 20063, kind := WitnessKind.principal, mult := 3 },
  { p := 20089, m := 1, alphaNorm := 20089, kind := WitnessKind.principal, mult := 1 },
  { p := 20107, m := 1, alphaNorm := 20107, kind := WitnessKind.principal, mult := 1 },
  { p := 20113, m := 1, alphaNorm := 20113, kind := WitnessKind.principal, mult := 2 },
  { p := 20117, m := 1, alphaNorm := 20117, kind := WitnessKind.principal, mult := 1 },
  { p := 20129, m := 1, alphaNorm := 20129, kind := WitnessKind.principal, mult := 2 }
]

def witnessesChunk28 : List BDDFWitness :=
[
  { p := 20147, m := 1, alphaNorm := 20147, kind := WitnessKind.principal, mult := 2 },
  { p := 20149, m := 1, alphaNorm := 20149, kind := WitnessKind.principal, mult := 1 },
  { p := 20161, m := 1, alphaNorm := 20161, kind := WitnessKind.principal, mult := 2 },
  { p := 20173, m := 1, alphaNorm := 20173, kind := WitnessKind.principal, mult := 1 },
  { p := 20177, m := 1, alphaNorm := 20177, kind := WitnessKind.principal, mult := 1 },
  { p := 20183, m := 1, alphaNorm := 20183, kind := WitnessKind.principal, mult := 1 },
  { p := 20201, m := 1, alphaNorm := 20201, kind := WitnessKind.principal, mult := 1 },
  { p := 20233, m := 1, alphaNorm := 20233, kind := WitnessKind.principal, mult := 2 },
  { p := 20261, m := 1, alphaNorm := 20261, kind := WitnessKind.principal, mult := 1 },
  { p := 20269, m := 1, alphaNorm := 20269, kind := WitnessKind.principal, mult := 2 },
  { p := 20287, m := 1, alphaNorm := 20287, kind := WitnessKind.principal, mult := 4 },
  { p := 20347, m := 1, alphaNorm := 20347, kind := WitnessKind.principal, mult := 3 },
  { p := 20357, m := 1, alphaNorm := 20357, kind := WitnessKind.principal, mult := 2 },
  { p := 20359, m := 1, alphaNorm := 20359, kind := WitnessKind.principal, mult := 1 },
  { p := 20369, m := 1, alphaNorm := 20369, kind := WitnessKind.principal, mult := 1 },
  { p := 20389, m := 1, alphaNorm := 20389, kind := WitnessKind.principal, mult := 1 },
  { p := 20393, m := 1, alphaNorm := 20393, kind := WitnessKind.principal, mult := 1 },
  { p := 20399, m := 1, alphaNorm := 20399, kind := WitnessKind.principal, mult := 1 },
  { p := 20407, m := 1, alphaNorm := 20407, kind := WitnessKind.principal, mult := 3 },
  { p := 20411, m := 1, alphaNorm := 20411, kind := WitnessKind.principal, mult := 1 },
  { p := 20441, m := 1, alphaNorm := 20441, kind := WitnessKind.principal, mult := 1 },
  { p := 20477, m := 1, alphaNorm := 20477, kind := WitnessKind.principal, mult := 1 },
  { p := 20507, m := 1, alphaNorm := 20507, kind := WitnessKind.principal, mult := 1 },
  { p := 20509, m := 1, alphaNorm := 20509, kind := WitnessKind.principal, mult := 3 },
  { p := 20521, m := 1, alphaNorm := 20521, kind := WitnessKind.principal, mult := 1 },
  { p := 20533, m := 1, alphaNorm := 20533, kind := WitnessKind.principal, mult := 1 },
  { p := 20563, m := 1, alphaNorm := 20563, kind := WitnessKind.principal, mult := 1 },
  { p := 20599, m := 1, alphaNorm := 20599, kind := WitnessKind.principal, mult := 2 },
  { p := 20627, m := 1, alphaNorm := 20627, kind := WitnessKind.principal, mult := 2 },
  { p := 20639, m := 1, alphaNorm := 20639, kind := WitnessKind.principal, mult := 2 },
  { p := 20641, m := 1, alphaNorm := 20641, kind := WitnessKind.principal, mult := 2 },
  { p := 20663, m := 1, alphaNorm := 20663, kind := WitnessKind.principal, mult := 2 },
  { p := 20681, m := 1, alphaNorm := 20681, kind := WitnessKind.principal, mult := 1 },
  { p := 20693, m := 1, alphaNorm := 20693, kind := WitnessKind.principal, mult := 1 },
  { p := 20717, m := 1, alphaNorm := 20717, kind := WitnessKind.principal, mult := 3 },
  { p := 20719, m := 1, alphaNorm := 20719, kind := WitnessKind.principal, mult := 2 },
  { p := 20731, m := 1, alphaNorm := 20731, kind := WitnessKind.principal, mult := 2 },
  { p := 20743, m := 1, alphaNorm := 20743, kind := WitnessKind.principal, mult := 1 },
  { p := 20749, m := 1, alphaNorm := 20749, kind := WitnessKind.principal, mult := 2 },
  { p := 20753, m := 1, alphaNorm := 20753, kind := WitnessKind.principal, mult := 1 },
  { p := 20759, m := 1, alphaNorm := 20759, kind := WitnessKind.principal, mult := 1 },
  { p := 20807, m := 1, alphaNorm := 20807, kind := WitnessKind.principal, mult := 2 },
  { p := 20809, m := 1, alphaNorm := 20809, kind := WitnessKind.principal, mult := 1 },
  { p := 20849, m := 1, alphaNorm := 20849, kind := WitnessKind.principal, mult := 2 },
  { p := 20857, m := 1, alphaNorm := 20857, kind := WitnessKind.principal, mult := 1 },
  { p := 20873, m := 1, alphaNorm := 20873, kind := WitnessKind.principal, mult := 2 },
  { p := 20887, m := 1, alphaNorm := 20887, kind := WitnessKind.principal, mult := 2 },
  { p := 20897, m := 1, alphaNorm := 20897, kind := WitnessKind.principal, mult := 4 },
  { p := 20903, m := 1, alphaNorm := 20903, kind := WitnessKind.principal, mult := 1 },
  { p := 20921, m := 1, alphaNorm := 20921, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk29 : List BDDFWitness :=
[
  { p := 20929, m := 1, alphaNorm := 20929, kind := WitnessKind.principal, mult := 1 },
  { p := 20939, m := 1, alphaNorm := 20939, kind := WitnessKind.principal, mult := 1 },
  { p := 20947, m := 1, alphaNorm := 20947, kind := WitnessKind.principal, mult := 1 },
  { p := 20963, m := 1, alphaNorm := 20963, kind := WitnessKind.principal, mult := 1 },
  { p := 20983, m := 1, alphaNorm := 20983, kind := WitnessKind.principal, mult := 1 },
  { p := 21001, m := 1, alphaNorm := 21001, kind := WitnessKind.principal, mult := 2 },
  { p := 21013, m := 1, alphaNorm := 21013, kind := WitnessKind.principal, mult := 1 },
  { p := 21017, m := 1, alphaNorm := 21017, kind := WitnessKind.principal, mult := 1 },
  { p := 21023, m := 1, alphaNorm := 21023, kind := WitnessKind.principal, mult := 4 },
  { p := 21031, m := 1, alphaNorm := 21031, kind := WitnessKind.principal, mult := 2 },
  { p := 21059, m := 1, alphaNorm := 21059, kind := WitnessKind.principal, mult := 2 },
  { p := 21061, m := 1, alphaNorm := 21061, kind := WitnessKind.principal, mult := 1 },
  { p := 21067, m := 1, alphaNorm := 21067, kind := WitnessKind.principal, mult := 1 },
  { p := 21107, m := 1, alphaNorm := 21107, kind := WitnessKind.principal, mult := 1 },
  { p := 21121, m := 1, alphaNorm := 21121, kind := WitnessKind.principal, mult := 1 },
  { p := 21139, m := 1, alphaNorm := 21139, kind := WitnessKind.principal, mult := 1 },
  { p := 21143, m := 1, alphaNorm := 21143, kind := WitnessKind.principal, mult := 2 },
  { p := 21179, m := 1, alphaNorm := 21179, kind := WitnessKind.principal, mult := 2 },
  { p := 21191, m := 1, alphaNorm := 21191, kind := WitnessKind.principal, mult := 1 },
  { p := 21221, m := 1, alphaNorm := 21221, kind := WitnessKind.principal, mult := 1 },
  { p := 21227, m := 1, alphaNorm := 21227, kind := WitnessKind.principal, mult := 1 },
  { p := 21247, m := 1, alphaNorm := 21247, kind := WitnessKind.principal, mult := 1 },
  { p := 21269, m := 1, alphaNorm := 21269, kind := WitnessKind.principal, mult := 1 },
  { p := 21277, m := 1, alphaNorm := 21277, kind := WitnessKind.principal, mult := 1 },
  { p := 21283, m := 1, alphaNorm := 21283, kind := WitnessKind.principal, mult := 1 },
  { p := 21313, m := 1, alphaNorm := 21313, kind := WitnessKind.principal, mult := 2 },
  { p := 21317, m := 1, alphaNorm := 21317, kind := WitnessKind.principal, mult := 1 },
  { p := 21319, m := 1, alphaNorm := 21319, kind := WitnessKind.principal, mult := 3 },
  { p := 21323, m := 1, alphaNorm := 21323, kind := WitnessKind.principal, mult := 1 },
  { p := 21341, m := 1, alphaNorm := 21341, kind := WitnessKind.principal, mult := 1 },
  { p := 21377, m := 1, alphaNorm := 21377, kind := WitnessKind.principal, mult := 1 },
  { p := 21379, m := 1, alphaNorm := 21379, kind := WitnessKind.principal, mult := 1 },
  { p := 21383, m := 1, alphaNorm := 21383, kind := WitnessKind.principal, mult := 3 },
  { p := 21391, m := 1, alphaNorm := 21391, kind := WitnessKind.principal, mult := 3 },
  { p := 21401, m := 1, alphaNorm := 21401, kind := WitnessKind.principal, mult := 1 },
  { p := 21407, m := 1, alphaNorm := 21407, kind := WitnessKind.principal, mult := 1 },
  { p := 21419, m := 1, alphaNorm := 21419, kind := WitnessKind.principal, mult := 2 },
  { p := 21467, m := 1, alphaNorm := 21467, kind := WitnessKind.principal, mult := 5 },
  { p := 21481, m := 1, alphaNorm := 21481, kind := WitnessKind.principal, mult := 1 },
  { p := 21491, m := 1, alphaNorm := 21491, kind := WitnessKind.principal, mult := 4 },
  { p := 21499, m := 1, alphaNorm := 21499, kind := WitnessKind.principal, mult := 1 },
  { p := 21517, m := 1, alphaNorm := 21517, kind := WitnessKind.principal, mult := 2 },
  { p := 21521, m := 1, alphaNorm := 21521, kind := WitnessKind.principal, mult := 3 },
  { p := 21523, m := 1, alphaNorm := 21523, kind := WitnessKind.principal, mult := 3 },
  { p := 21529, m := 1, alphaNorm := 21529, kind := WitnessKind.principal, mult := 1 },
  { p := 21559, m := 1, alphaNorm := 21559, kind := WitnessKind.principal, mult := 2 },
  { p := 21563, m := 1, alphaNorm := 21563, kind := WitnessKind.principal, mult := 3 },
  { p := 21599, m := 1, alphaNorm := 21599, kind := WitnessKind.principal, mult := 1 },
  { p := 21611, m := 1, alphaNorm := 21611, kind := WitnessKind.principal, mult := 1 },
  { p := 21613, m := 1, alphaNorm := 21613, kind := WitnessKind.principal, mult := 3 }
]

def witnessesChunk30 : List BDDFWitness :=
[
  { p := 21617, m := 1, alphaNorm := 21617, kind := WitnessKind.principal, mult := 1 },
  { p := 21683, m := 1, alphaNorm := 21683, kind := WitnessKind.principal, mult := 3 },
  { p := 21701, m := 1, alphaNorm := 21701, kind := WitnessKind.principal, mult := 1 },
  { p := 21713, m := 1, alphaNorm := 21713, kind := WitnessKind.principal, mult := 1 },
  { p := 21739, m := 1, alphaNorm := 21739, kind := WitnessKind.principal, mult := 1 },
  { p := 21751, m := 1, alphaNorm := 21751, kind := WitnessKind.principal, mult := 1 },
  { p := 21757, m := 1, alphaNorm := 21757, kind := WitnessKind.principal, mult := 1 },
  { p := 21767, m := 1, alphaNorm := 21767, kind := WitnessKind.principal, mult := 2 },
  { p := 21787, m := 1, alphaNorm := 21787, kind := WitnessKind.principal, mult := 1 },
  { p := 21799, m := 1, alphaNorm := 21799, kind := WitnessKind.principal, mult := 1 },
  { p := 21803, m := 1, alphaNorm := 21803, kind := WitnessKind.principal, mult := 1 },
  { p := 21817, m := 1, alphaNorm := 21817, kind := WitnessKind.principal, mult := 1 },
  { p := 21821, m := 1, alphaNorm := 21821, kind := WitnessKind.principal, mult := 2 },
  { p := 21851, m := 1, alphaNorm := 21851, kind := WitnessKind.principal, mult := 1 },
  { p := 21859, m := 1, alphaNorm := 21859, kind := WitnessKind.principal, mult := 2 },
  { p := 21863, m := 1, alphaNorm := 21863, kind := WitnessKind.principal, mult := 2 },
  { p := 21881, m := 1, alphaNorm := 21881, kind := WitnessKind.principal, mult := 1 },
  { p := 21929, m := 1, alphaNorm := 21929, kind := WitnessKind.principal, mult := 3 },
  { p := 21961, m := 1, alphaNorm := 21961, kind := WitnessKind.principal, mult := 4 },
  { p := 21977, m := 1, alphaNorm := 21977, kind := WitnessKind.principal, mult := 4 },
  { p := 21991, m := 1, alphaNorm := 21991, kind := WitnessKind.principal, mult := 1 },
  { p := 21997, m := 1, alphaNorm := 21997, kind := WitnessKind.principal, mult := 1 },
  { p := 22013, m := 1, alphaNorm := 22013, kind := WitnessKind.principal, mult := 1 },
  { p := 22031, m := 1, alphaNorm := 22031, kind := WitnessKind.principal, mult := 2 },
  { p := 22037, m := 1, alphaNorm := 22037, kind := WitnessKind.principal, mult := 4 },
  { p := 22039, m := 1, alphaNorm := 22039, kind := WitnessKind.principal, mult := 1 },
  { p := 22067, m := 1, alphaNorm := 22067, kind := WitnessKind.principal, mult := 1 },
  { p := 22073, m := 1, alphaNorm := 22073, kind := WitnessKind.principal, mult := 1 },
  { p := 22079, m := 1, alphaNorm := 22079, kind := WitnessKind.principal, mult := 1 },
  { p := 22091, m := 1, alphaNorm := 22091, kind := WitnessKind.principal, mult := 2 },
  { p := 22109, m := 1, alphaNorm := 22109, kind := WitnessKind.principal, mult := 2 },
  { p := 22129, m := 1, alphaNorm := 22129, kind := WitnessKind.principal, mult := 1 },
  { p := 22133, m := 1, alphaNorm := 22133, kind := WitnessKind.principal, mult := 1 },
  { p := 22147, m := 1, alphaNorm := 22147, kind := WitnessKind.principal, mult := 2 },
  { p := 22153, m := 1, alphaNorm := 22153, kind := WitnessKind.principal, mult := 2 },
  { p := 22159, m := 1, alphaNorm := 22159, kind := WitnessKind.principal, mult := 1 },
  { p := 22171, m := 1, alphaNorm := 22171, kind := WitnessKind.principal, mult := 1 },
  { p := 22193, m := 1, alphaNorm := 22193, kind := WitnessKind.principal, mult := 4 },
  { p := 22229, m := 1, alphaNorm := 22229, kind := WitnessKind.principal, mult := 1 },
  { p := 22273, m := 1, alphaNorm := 22273, kind := WitnessKind.principal, mult := 1 },
  { p := 22277, m := 1, alphaNorm := 22277, kind := WitnessKind.principal, mult := 1 },
  { p := 22283, m := 1, alphaNorm := 22283, kind := WitnessKind.principal, mult := 1 },
  { p := 22291, m := 1, alphaNorm := 22291, kind := WitnessKind.principal, mult := 2 },
  { p := 22303, m := 1, alphaNorm := 22303, kind := WitnessKind.principal, mult := 1 },
  { p := 22307, m := 1, alphaNorm := 22307, kind := WitnessKind.principal, mult := 2 },
  { p := 22349, m := 1, alphaNorm := 22349, kind := WitnessKind.principal, mult := 1 },
  { p := 22367, m := 1, alphaNorm := 22367, kind := WitnessKind.principal, mult := 1 },
  { p := 22381, m := 1, alphaNorm := 22381, kind := WitnessKind.principal, mult := 3 },
  { p := 22391, m := 1, alphaNorm := 22391, kind := WitnessKind.principal, mult := 3 },
  { p := 22409, m := 1, alphaNorm := 22409, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk31 : List BDDFWitness :=
[
  { p := 22433, m := 1, alphaNorm := 22433, kind := WitnessKind.principal, mult := 1 },
  { p := 22441, m := 1, alphaNorm := 22441, kind := WitnessKind.principal, mult := 1 },
  { p := 22453, m := 1, alphaNorm := 22453, kind := WitnessKind.principal, mult := 2 },
  { p := 22481, m := 1, alphaNorm := 22481, kind := WitnessKind.principal, mult := 1 },
  { p := 22483, m := 1, alphaNorm := 22483, kind := WitnessKind.principal, mult := 1 },
  { p := 22511, m := 1, alphaNorm := 22511, kind := WitnessKind.principal, mult := 1 },
  { p := 22531, m := 1, alphaNorm := 22531, kind := WitnessKind.principal, mult := 3 },
  { p := 22541, m := 1, alphaNorm := 22541, kind := WitnessKind.principal, mult := 2 },
  { p := 22543, m := 1, alphaNorm := 22543, kind := WitnessKind.principal, mult := 2 },
  { p := 22549, m := 1, alphaNorm := 22549, kind := WitnessKind.principal, mult := 2 },
  { p := 22567, m := 1, alphaNorm := 22567, kind := WitnessKind.principal, mult := 2 },
  { p := 22571, m := 1, alphaNorm := 22571, kind := WitnessKind.principal, mult := 1 },
  { p := 22573, m := 1, alphaNorm := 22573, kind := WitnessKind.principal, mult := 1 },
  { p := 22613, m := 1, alphaNorm := 22613, kind := WitnessKind.principal, mult := 3 },
  { p := 22619, m := 1, alphaNorm := 22619, kind := WitnessKind.principal, mult := 3 },
  { p := 22621, m := 1, alphaNorm := 22621, kind := WitnessKind.principal, mult := 3 },
  { p := 22637, m := 1, alphaNorm := 22637, kind := WitnessKind.principal, mult := 3 },
  { p := 22639, m := 1, alphaNorm := 22639, kind := WitnessKind.principal, mult := 2 },
  { p := 22643, m := 1, alphaNorm := 22643, kind := WitnessKind.principal, mult := 1 },
  { p := 22651, m := 1, alphaNorm := 22651, kind := WitnessKind.principal, mult := 1 },
  { p := 22679, m := 1, alphaNorm := 22679, kind := WitnessKind.principal, mult := 4 },
  { p := 22691, m := 1, alphaNorm := 22691, kind := WitnessKind.principal, mult := 3 },
  { p := 22697, m := 1, alphaNorm := 22697, kind := WitnessKind.principal, mult := 1 },
  { p := 22699, m := 1, alphaNorm := 22699, kind := WitnessKind.principal, mult := 1 },
  { p := 22721, m := 1, alphaNorm := 22721, kind := WitnessKind.principal, mult := 1 },
  { p := 22727, m := 1, alphaNorm := 22727, kind := WitnessKind.principal, mult := 1 },
  { p := 22741, m := 1, alphaNorm := 22741, kind := WitnessKind.principal, mult := 1 },
  { p := 22769, m := 1, alphaNorm := 22769, kind := WitnessKind.principal, mult := 1 },
  { p := 22783, m := 1, alphaNorm := 22783, kind := WitnessKind.principal, mult := 2 },
  { p := 22811, m := 1, alphaNorm := 22811, kind := WitnessKind.principal, mult := 2 },
  { p := 22817, m := 1, alphaNorm := 22817, kind := WitnessKind.principal, mult := 2 },
  { p := 22853, m := 1, alphaNorm := 22853, kind := WitnessKind.principal, mult := 1 },
  { p := 22861, m := 1, alphaNorm := 22861, kind := WitnessKind.principal, mult := 1 },
  { p := 22877, m := 1, alphaNorm := 22877, kind := WitnessKind.principal, mult := 1 },
  { p := 22901, m := 1, alphaNorm := 22901, kind := WitnessKind.principal, mult := 1 },
  { p := 22907, m := 1, alphaNorm := 22907, kind := WitnessKind.principal, mult := 2 },
  { p := 22921, m := 1, alphaNorm := 22921, kind := WitnessKind.principal, mult := 1 },
  { p := 22937, m := 1, alphaNorm := 22937, kind := WitnessKind.principal, mult := 2 },
  { p := 22961, m := 1, alphaNorm := 22961, kind := WitnessKind.principal, mult := 2 },
  { p := 22963, m := 1, alphaNorm := 22963, kind := WitnessKind.principal, mult := 2 },
  { p := 22973, m := 1, alphaNorm := 22973, kind := WitnessKind.principal, mult := 1 },
  { p := 22993, m := 1, alphaNorm := 22993, kind := WitnessKind.principal, mult := 1 },
  { p := 23003, m := 1, alphaNorm := 23003, kind := WitnessKind.principal, mult := 1 },
  { p := 23011, m := 1, alphaNorm := 23011, kind := WitnessKind.principal, mult := 1 },
  { p := 23017, m := 1, alphaNorm := 23017, kind := WitnessKind.principal, mult := 2 },
  { p := 23027, m := 1, alphaNorm := 23027, kind := WitnessKind.principal, mult := 1 },
  { p := 23039, m := 1, alphaNorm := 23039, kind := WitnessKind.principal, mult := 1 },
  { p := 23041, m := 1, alphaNorm := 23041, kind := WitnessKind.principal, mult := 4 },
  { p := 23071, m := 1, alphaNorm := 23071, kind := WitnessKind.principal, mult := 1 },
  { p := 23081, m := 1, alphaNorm := 23081, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk32 : List BDDFWitness :=
[
  { p := 23099, m := 1, alphaNorm := 23099, kind := WitnessKind.principal, mult := 1 },
  { p := 23131, m := 1, alphaNorm := 23131, kind := WitnessKind.principal, mult := 3 },
  { p := 23143, m := 1, alphaNorm := 23143, kind := WitnessKind.principal, mult := 1 },
  { p := 23159, m := 1, alphaNorm := 23159, kind := WitnessKind.principal, mult := 1 },
  { p := 23173, m := 1, alphaNorm := 23173, kind := WitnessKind.principal, mult := 2 },
  { p := 23209, m := 1, alphaNorm := 23209, kind := WitnessKind.principal, mult := 1 },
  { p := 23227, m := 1, alphaNorm := 23227, kind := WitnessKind.principal, mult := 3 },
  { p := 23269, m := 1, alphaNorm := 23269, kind := WitnessKind.principal, mult := 1 },
  { p := 23291, m := 1, alphaNorm := 23291, kind := WitnessKind.principal, mult := 2 },
  { p := 23293, m := 1, alphaNorm := 23293, kind := WitnessKind.principal, mult := 2 },
  { p := 23297, m := 1, alphaNorm := 23297, kind := WitnessKind.principal, mult := 1 },
  { p := 23311, m := 1, alphaNorm := 23311, kind := WitnessKind.principal, mult := 1 },
  { p := 23321, m := 1, alphaNorm := 23321, kind := WitnessKind.principal, mult := 1 },
  { p := 23333, m := 1, alphaNorm := 23333, kind := WitnessKind.principal, mult := 1 },
  { p := 23339, m := 1, alphaNorm := 23339, kind := WitnessKind.principal, mult := 1 },
  { p := 23357, m := 1, alphaNorm := 23357, kind := WitnessKind.principal, mult := 2 },
  { p := 23369, m := 1, alphaNorm := 23369, kind := WitnessKind.principal, mult := 1 },
  { p := 23399, m := 1, alphaNorm := 23399, kind := WitnessKind.principal, mult := 1 },
  { p := 23417, m := 1, alphaNorm := 23417, kind := WitnessKind.principal, mult := 1 },
  { p := 23447, m := 1, alphaNorm := 23447, kind := WitnessKind.principal, mult := 1 },
  { p := 23459, m := 1, alphaNorm := 23459, kind := WitnessKind.principal, mult := 5 },
  { p := 23473, m := 1, alphaNorm := 23473, kind := WitnessKind.principal, mult := 1 },
  { p := 23549, m := 1, alphaNorm := 23549, kind := WitnessKind.principal, mult := 1 },
  { p := 23557, m := 1, alphaNorm := 23557, kind := WitnessKind.principal, mult := 1 },
  { p := 23561, m := 1, alphaNorm := 23561, kind := WitnessKind.principal, mult := 2 },
  { p := 23563, m := 1, alphaNorm := 23563, kind := WitnessKind.principal, mult := 2 },
  { p := 23567, m := 1, alphaNorm := 23567, kind := WitnessKind.principal, mult := 2 },
  { p := 23593, m := 1, alphaNorm := 23593, kind := WitnessKind.principal, mult := 2 },
  { p := 23599, m := 1, alphaNorm := 23599, kind := WitnessKind.principal, mult := 1 },
  { p := 23609, m := 1, alphaNorm := 23609, kind := WitnessKind.principal, mult := 2 },
  { p := 23623, m := 1, alphaNorm := 23623, kind := WitnessKind.principal, mult := 1 },
  { p := 23627, m := 1, alphaNorm := 23627, kind := WitnessKind.principal, mult := 3 },
  { p := 23629, m := 1, alphaNorm := 23629, kind := WitnessKind.principal, mult := 1 },
  { p := 23633, m := 1, alphaNorm := 23633, kind := WitnessKind.principal, mult := 2 },
  { p := 23677, m := 1, alphaNorm := 23677, kind := WitnessKind.principal, mult := 1 },
  { p := 23687, m := 1, alphaNorm := 23687, kind := WitnessKind.principal, mult := 1 },
  { p := 23689, m := 1, alphaNorm := 23689, kind := WitnessKind.principal, mult := 3 },
  { p := 23741, m := 1, alphaNorm := 23741, kind := WitnessKind.principal, mult := 1 },
  { p := 23747, m := 1, alphaNorm := 23747, kind := WitnessKind.principal, mult := 1 },
  { p := 23753, m := 1, alphaNorm := 23753, kind := WitnessKind.principal, mult := 1 },
  { p := 23761, m := 1, alphaNorm := 23761, kind := WitnessKind.principal, mult := 1 },
  { p := 23767, m := 1, alphaNorm := 23767, kind := WitnessKind.principal, mult := 1 },
  { p := 23773, m := 1, alphaNorm := 23773, kind := WitnessKind.principal, mult := 2 },
  { p := 23801, m := 1, alphaNorm := 23801, kind := WitnessKind.principal, mult := 1 },
  { p := 23813, m := 1, alphaNorm := 23813, kind := WitnessKind.principal, mult := 3 },
  { p := 23819, m := 1, alphaNorm := 23819, kind := WitnessKind.principal, mult := 1 },
  { p := 23827, m := 1, alphaNorm := 23827, kind := WitnessKind.principal, mult := 1 },
  { p := 23833, m := 1, alphaNorm := 23833, kind := WitnessKind.principal, mult := 1 },
  { p := 23869, m := 1, alphaNorm := 23869, kind := WitnessKind.principal, mult := 2 },
  { p := 23873, m := 1, alphaNorm := 23873, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk33 : List BDDFWitness :=
[
  { p := 23879, m := 1, alphaNorm := 23879, kind := WitnessKind.principal, mult := 1 },
  { p := 23887, m := 1, alphaNorm := 23887, kind := WitnessKind.principal, mult := 1 },
  { p := 23893, m := 1, alphaNorm := 23893, kind := WitnessKind.principal, mult := 1 },
  { p := 23911, m := 1, alphaNorm := 23911, kind := WitnessKind.principal, mult := 1 },
  { p := 23917, m := 1, alphaNorm := 23917, kind := WitnessKind.principal, mult := 1 },
  { p := 23971, m := 1, alphaNorm := 23971, kind := WitnessKind.principal, mult := 3 },
  { p := 23981, m := 1, alphaNorm := 23981, kind := WitnessKind.principal, mult := 1 },
  { p := 23993, m := 1, alphaNorm := 23993, kind := WitnessKind.principal, mult := 1 },
  { p := 24001, m := 1, alphaNorm := 24001, kind := WitnessKind.principal, mult := 1 },
  { p := 24019, m := 1, alphaNorm := 24019, kind := WitnessKind.principal, mult := 2 },
  { p := 24029, m := 1, alphaNorm := 24029, kind := WitnessKind.principal, mult := 1 },
  { p := 24043, m := 1, alphaNorm := 24043, kind := WitnessKind.principal, mult := 1 },
  { p := 24049, m := 1, alphaNorm := 24049, kind := WitnessKind.principal, mult := 1 },
  { p := 24077, m := 1, alphaNorm := 24077, kind := WitnessKind.principal, mult := 1 },
  { p := 24083, m := 1, alphaNorm := 24083, kind := WitnessKind.principal, mult := 1 },
  { p := 24103, m := 1, alphaNorm := 24103, kind := WitnessKind.principal, mult := 1 },
  { p := 24113, m := 1, alphaNorm := 24113, kind := WitnessKind.principal, mult := 1 },
  { p := 24179, m := 1, alphaNorm := 24179, kind := WitnessKind.principal, mult := 1 },
  { p := 24181, m := 1, alphaNorm := 24181, kind := WitnessKind.principal, mult := 2 },
  { p := 24203, m := 1, alphaNorm := 24203, kind := WitnessKind.principal, mult := 1 },
  { p := 24223, m := 1, alphaNorm := 24223, kind := WitnessKind.principal, mult := 1 },
  { p := 24229, m := 1, alphaNorm := 24229, kind := WitnessKind.principal, mult := 1 },
  { p := 24247, m := 1, alphaNorm := 24247, kind := WitnessKind.principal, mult := 1 },
  { p := 24281, m := 1, alphaNorm := 24281, kind := WitnessKind.principal, mult := 2 },
  { p := 24371, m := 1, alphaNorm := 24371, kind := WitnessKind.principal, mult := 2 },
  { p := 24391, m := 1, alphaNorm := 24391, kind := WitnessKind.principal, mult := 1 },
  { p := 24407, m := 1, alphaNorm := 24407, kind := WitnessKind.principal, mult := 1 },
  { p := 24413, m := 1, alphaNorm := 24413, kind := WitnessKind.principal, mult := 1 },
  { p := 24419, m := 1, alphaNorm := 24419, kind := WitnessKind.principal, mult := 2 },
  { p := 24421, m := 1, alphaNorm := 24421, kind := WitnessKind.principal, mult := 1 },
  { p := 24439, m := 1, alphaNorm := 24439, kind := WitnessKind.principal, mult := 1 },
  { p := 24469, m := 1, alphaNorm := 24469, kind := WitnessKind.principal, mult := 1 },
  { p := 24481, m := 1, alphaNorm := 24481, kind := WitnessKind.principal, mult := 1 },
  { p := 24509, m := 1, alphaNorm := 24509, kind := WitnessKind.principal, mult := 2 },
  { p := 24533, m := 1, alphaNorm := 24533, kind := WitnessKind.principal, mult := 2 },
  { p := 24551, m := 1, alphaNorm := 24551, kind := WitnessKind.principal, mult := 1 },
  { p := 24571, m := 1, alphaNorm := 24571, kind := WitnessKind.principal, mult := 2 },
  { p := 24593, m := 1, alphaNorm := 24593, kind := WitnessKind.principal, mult := 2 },
  { p := 24611, m := 1, alphaNorm := 24611, kind := WitnessKind.principal, mult := 1 },
  { p := 24623, m := 1, alphaNorm := 24623, kind := WitnessKind.principal, mult := 1 },
  { p := 24631, m := 1, alphaNorm := 24631, kind := WitnessKind.principal, mult := 3 },
  { p := 24659, m := 1, alphaNorm := 24659, kind := WitnessKind.principal, mult := 1 },
  { p := 24691, m := 1, alphaNorm := 24691, kind := WitnessKind.principal, mult := 2 },
  { p := 24697, m := 1, alphaNorm := 24697, kind := WitnessKind.principal, mult := 1 },
  { p := 24733, m := 1, alphaNorm := 24733, kind := WitnessKind.principal, mult := 1 },
  { p := 24749, m := 1, alphaNorm := 24749, kind := WitnessKind.principal, mult := 3 },
  { p := 24767, m := 1, alphaNorm := 24767, kind := WitnessKind.principal, mult := 2 },
  { p := 24793, m := 1, alphaNorm := 24793, kind := WitnessKind.principal, mult := 3 },
  { p := 24809, m := 1, alphaNorm := 24809, kind := WitnessKind.principal, mult := 1 },
  { p := 24821, m := 1, alphaNorm := 24821, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk34 : List BDDFWitness :=
[
  { p := 24841, m := 1, alphaNorm := 24841, kind := WitnessKind.principal, mult := 2 },
  { p := 24847, m := 1, alphaNorm := 24847, kind := WitnessKind.principal, mult := 1 },
  { p := 24851, m := 1, alphaNorm := 24851, kind := WitnessKind.principal, mult := 2 },
  { p := 24889, m := 1, alphaNorm := 24889, kind := WitnessKind.principal, mult := 1 },
  { p := 24907, m := 1, alphaNorm := 24907, kind := WitnessKind.principal, mult := 1 },
  { p := 24917, m := 1, alphaNorm := 24917, kind := WitnessKind.principal, mult := 1 },
  { p := 24919, m := 1, alphaNorm := 24919, kind := WitnessKind.principal, mult := 1 },
  { p := 24923, m := 1, alphaNorm := 24923, kind := WitnessKind.principal, mult := 2 },
  { p := 24967, m := 1, alphaNorm := 24967, kind := WitnessKind.principal, mult := 1 },
  { p := 24977, m := 1, alphaNorm := 24977, kind := WitnessKind.principal, mult := 1 },
  { p := 24979, m := 1, alphaNorm := 24979, kind := WitnessKind.principal, mult := 1 },
  { p := 25031, m := 1, alphaNorm := 25031, kind := WitnessKind.principal, mult := 3 },
  { p := 25037, m := 1, alphaNorm := 25037, kind := WitnessKind.principal, mult := 1 },
  { p := 25057, m := 1, alphaNorm := 25057, kind := WitnessKind.principal, mult := 2 },
  { p := 25073, m := 1, alphaNorm := 25073, kind := WitnessKind.principal, mult := 2 },
  { p := 25097, m := 1, alphaNorm := 25097, kind := WitnessKind.principal, mult := 1 },
  { p := 25147, m := 1, alphaNorm := 25147, kind := WitnessKind.principal, mult := 2 },
  { p := 25153, m := 1, alphaNorm := 25153, kind := WitnessKind.principal, mult := 2 },
  { p := 25163, m := 1, alphaNorm := 25163, kind := WitnessKind.principal, mult := 1 },
  { p := 25171, m := 1, alphaNorm := 25171, kind := WitnessKind.principal, mult := 1 },
  { p := 25183, m := 1, alphaNorm := 25183, kind := WitnessKind.principal, mult := 1 },
  { p := 25189, m := 1, alphaNorm := 25189, kind := WitnessKind.principal, mult := 1 },
  { p := 25229, m := 1, alphaNorm := 25229, kind := WitnessKind.principal, mult := 2 },
  { p := 25237, m := 1, alphaNorm := 25237, kind := WitnessKind.principal, mult := 1 },
  { p := 25243, m := 1, alphaNorm := 25243, kind := WitnessKind.principal, mult := 2 },
  { p := 25253, m := 1, alphaNorm := 25253, kind := WitnessKind.principal, mult := 1 },
  { p := 25303, m := 1, alphaNorm := 25303, kind := WitnessKind.principal, mult := 1 },
  { p := 25309, m := 1, alphaNorm := 25309, kind := WitnessKind.principal, mult := 1 },
  { p := 25321, m := 1, alphaNorm := 25321, kind := WitnessKind.principal, mult := 2 },
  { p := 25339, m := 1, alphaNorm := 25339, kind := WitnessKind.principal, mult := 1 },
  { p := 25349, m := 1, alphaNorm := 25349, kind := WitnessKind.principal, mult := 2 },
  { p := 25357, m := 1, alphaNorm := 25357, kind := WitnessKind.principal, mult := 2 },
  { p := 25411, m := 1, alphaNorm := 25411, kind := WitnessKind.principal, mult := 1 },
  { p := 25423, m := 1, alphaNorm := 25423, kind := WitnessKind.principal, mult := 3 },
  { p := 25439, m := 1, alphaNorm := 25439, kind := WitnessKind.principal, mult := 1 },
  { p := 25447, m := 1, alphaNorm := 25447, kind := WitnessKind.principal, mult := 2 },
  { p := 25453, m := 1, alphaNorm := 25453, kind := WitnessKind.principal, mult := 2 },
  { p := 25471, m := 1, alphaNorm := 25471, kind := WitnessKind.principal, mult := 1 },
  { p := 25523, m := 1, alphaNorm := 25523, kind := WitnessKind.principal, mult := 3 },
  { p := 25541, m := 1, alphaNorm := 25541, kind := WitnessKind.principal, mult := 1 },
  { p := 25561, m := 1, alphaNorm := 25561, kind := WitnessKind.principal, mult := 2 },
  { p := 25577, m := 1, alphaNorm := 25577, kind := WitnessKind.principal, mult := 2 },
  { p := 25579, m := 1, alphaNorm := 25579, kind := WitnessKind.principal, mult := 1 },
  { p := 25583, m := 1, alphaNorm := 25583, kind := WitnessKind.principal, mult := 2 },
  { p := 25589, m := 1, alphaNorm := 25589, kind := WitnessKind.principal, mult := 1 },
  { p := 25603, m := 1, alphaNorm := 25603, kind := WitnessKind.principal, mult := 1 },
  { p := 25609, m := 1, alphaNorm := 25609, kind := WitnessKind.principal, mult := 1 },
  { p := 25633, m := 1, alphaNorm := 25633, kind := WitnessKind.principal, mult := 1 },
  { p := 25657, m := 1, alphaNorm := 25657, kind := WitnessKind.principal, mult := 1 },
  { p := 25673, m := 1, alphaNorm := 25673, kind := WitnessKind.principal, mult := 2 }
]

def witnessesChunk35 : List BDDFWitness :=
[
  { p := 25693, m := 1, alphaNorm := 25693, kind := WitnessKind.principal, mult := 1 },
  { p := 25703, m := 1, alphaNorm := 25703, kind := WitnessKind.principal, mult := 1 },
  { p := 25747, m := 1, alphaNorm := 25747, kind := WitnessKind.principal, mult := 1 },
  { p := 25759, m := 1, alphaNorm := 25759, kind := WitnessKind.principal, mult := 1 },
  { p := 25763, m := 1, alphaNorm := 25763, kind := WitnessKind.principal, mult := 3 },
  { p := 25771, m := 1, alphaNorm := 25771, kind := WitnessKind.principal, mult := 1 },
  { p := 25793, m := 1, alphaNorm := 25793, kind := WitnessKind.principal, mult := 2 },
  { p := 25799, m := 1, alphaNorm := 25799, kind := WitnessKind.principal, mult := 1 },
  { p := 25801, m := 1, alphaNorm := 25801, kind := WitnessKind.principal, mult := 1 },
  { p := 25847, m := 1, alphaNorm := 25847, kind := WitnessKind.principal, mult := 3 },
  { p := 25867, m := 1, alphaNorm := 25867, kind := WitnessKind.principal, mult := 3 },
  { p := 25919, m := 1, alphaNorm := 25919, kind := WitnessKind.principal, mult := 2 },
  { p := 25931, m := 1, alphaNorm := 25931, kind := WitnessKind.principal, mult := 1 },
  { p := 25951, m := 1, alphaNorm := 25951, kind := WitnessKind.principal, mult := 2 },
  { p := 25981, m := 1, alphaNorm := 25981, kind := WitnessKind.principal, mult := 1 },
  { p := 25997, m := 1, alphaNorm := 25997, kind := WitnessKind.principal, mult := 1 },
  { p := 26003, m := 1, alphaNorm := 26003, kind := WitnessKind.principal, mult := 2 },
  { p := 26021, m := 1, alphaNorm := 26021, kind := WitnessKind.principal, mult := 1 },
  { p := 26029, m := 1, alphaNorm := 26029, kind := WitnessKind.principal, mult := 1 },
  { p := 26041, m := 1, alphaNorm := 26041, kind := WitnessKind.principal, mult := 1 },
  { p := 26053, m := 1, alphaNorm := 26053, kind := WitnessKind.principal, mult := 2 },
  { p := 26099, m := 1, alphaNorm := 26099, kind := WitnessKind.principal, mult := 2 },
  { p := 26111, m := 1, alphaNorm := 26111, kind := WitnessKind.principal, mult := 2 },
  { p := 26113, m := 1, alphaNorm := 26113, kind := WitnessKind.principal, mult := 1 },
  { p := 26153, m := 1, alphaNorm := 26153, kind := WitnessKind.principal, mult := 4 },
  { p := 26161, m := 1, alphaNorm := 26161, kind := WitnessKind.principal, mult := 1 },
  { p := 26171, m := 1, alphaNorm := 26171, kind := WitnessKind.principal, mult := 2 },
  { p := 26189, m := 1, alphaNorm := 26189, kind := WitnessKind.principal, mult := 3 },
  { p := 26237, m := 1, alphaNorm := 26237, kind := WitnessKind.principal, mult := 1 },
  { p := 26251, m := 1, alphaNorm := 26251, kind := WitnessKind.principal, mult := 1 },
  { p := 26261, m := 1, alphaNorm := 26261, kind := WitnessKind.principal, mult := 2 },
  { p := 26263, m := 1, alphaNorm := 26263, kind := WitnessKind.principal, mult := 1 },
  { p := 26267, m := 1, alphaNorm := 26267, kind := WitnessKind.principal, mult := 1 },
  { p := 26309, m := 1, alphaNorm := 26309, kind := WitnessKind.principal, mult := 1 },
  { p := 26347, m := 1, alphaNorm := 26347, kind := WitnessKind.principal, mult := 1 },
  { p := 26393, m := 1, alphaNorm := 26393, kind := WitnessKind.principal, mult := 1 },
  { p := 26407, m := 1, alphaNorm := 26407, kind := WitnessKind.principal, mult := 1 },
  { p := 26423, m := 1, alphaNorm := 26423, kind := WitnessKind.principal, mult := 1 },
  { p := 26431, m := 1, alphaNorm := 26431, kind := WitnessKind.principal, mult := 3 },
  { p := 26437, m := 1, alphaNorm := 26437, kind := WitnessKind.principal, mult := 1 },
  { p := 26449, m := 1, alphaNorm := 26449, kind := WitnessKind.principal, mult := 2 },
  { p := 26459, m := 1, alphaNorm := 26459, kind := WitnessKind.principal, mult := 1 },
  { p := 26479, m := 1, alphaNorm := 26479, kind := WitnessKind.principal, mult := 2 },
  { p := 26489, m := 1, alphaNorm := 26489, kind := WitnessKind.principal, mult := 1 },
  { p := 26501, m := 1, alphaNorm := 26501, kind := WitnessKind.principal, mult := 1 },
  { p := 26513, m := 1, alphaNorm := 26513, kind := WitnessKind.principal, mult := 2 },
  { p := 26557, m := 1, alphaNorm := 26557, kind := WitnessKind.principal, mult := 1 },
  { p := 26591, m := 1, alphaNorm := 26591, kind := WitnessKind.principal, mult := 1 },
  { p := 26597, m := 1, alphaNorm := 26597, kind := WitnessKind.principal, mult := 4 },
  { p := 26641, m := 1, alphaNorm := 26641, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk36 : List BDDFWitness :=
[
  { p := 26647, m := 1, alphaNorm := 26647, kind := WitnessKind.principal, mult := 1 },
  { p := 26669, m := 1, alphaNorm := 26669, kind := WitnessKind.principal, mult := 3 },
  { p := 26683, m := 1, alphaNorm := 26683, kind := WitnessKind.principal, mult := 4 },
  { p := 26687, m := 1, alphaNorm := 26687, kind := WitnessKind.principal, mult := 1 },
  { p := 26693, m := 1, alphaNorm := 26693, kind := WitnessKind.principal, mult := 2 },
  { p := 26701, m := 1, alphaNorm := 26701, kind := WitnessKind.principal, mult := 2 },
  { p := 26711, m := 1, alphaNorm := 26711, kind := WitnessKind.principal, mult := 2 },
  { p := 26713, m := 1, alphaNorm := 26713, kind := WitnessKind.principal, mult := 1 },
  { p := 26717, m := 1, alphaNorm := 26717, kind := WitnessKind.principal, mult := 4 },
  { p := 26737, m := 1, alphaNorm := 26737, kind := WitnessKind.principal, mult := 2 },
  { p := 26759, m := 1, alphaNorm := 26759, kind := WitnessKind.principal, mult := 1 },
  { p := 26801, m := 1, alphaNorm := 26801, kind := WitnessKind.principal, mult := 2 },
  { p := 26813, m := 1, alphaNorm := 26813, kind := WitnessKind.principal, mult := 1 },
  { p := 26833, m := 1, alphaNorm := 26833, kind := WitnessKind.principal, mult := 1 },
  { p := 26849, m := 1, alphaNorm := 26849, kind := WitnessKind.principal, mult := 1 },
  { p := 26863, m := 1, alphaNorm := 26863, kind := WitnessKind.principal, mult := 2 },
  { p := 26891, m := 1, alphaNorm := 26891, kind := WitnessKind.principal, mult := 2 },
  { p := 26893, m := 1, alphaNorm := 26893, kind := WitnessKind.principal, mult := 1 },
  { p := 26903, m := 1, alphaNorm := 26903, kind := WitnessKind.principal, mult := 1 },
  { p := 26921, m := 1, alphaNorm := 26921, kind := WitnessKind.principal, mult := 1 },
  { p := 26947, m := 1, alphaNorm := 26947, kind := WitnessKind.principal, mult := 2 },
  { p := 26959, m := 1, alphaNorm := 26959, kind := WitnessKind.principal, mult := 1 },
  { p := 26993, m := 1, alphaNorm := 26993, kind := WitnessKind.principal, mult := 1 },
  { p := 27017, m := 1, alphaNorm := 27017, kind := WitnessKind.principal, mult := 1 },
  { p := 27031, m := 1, alphaNorm := 27031, kind := WitnessKind.principal, mult := 1 },
  { p := 27043, m := 1, alphaNorm := 27043, kind := WitnessKind.principal, mult := 2 },
  { p := 27059, m := 1, alphaNorm := 27059, kind := WitnessKind.principal, mult := 4 },
  { p := 27067, m := 1, alphaNorm := 27067, kind := WitnessKind.principal, mult := 1 },
  { p := 27073, m := 1, alphaNorm := 27073, kind := WitnessKind.principal, mult := 2 },
  { p := 27077, m := 1, alphaNorm := 27077, kind := WitnessKind.principal, mult := 2 },
  { p := 27091, m := 1, alphaNorm := 27091, kind := WitnessKind.principal, mult := 2 },
  { p := 27103, m := 1, alphaNorm := 27103, kind := WitnessKind.principal, mult := 1 },
  { p := 27107, m := 1, alphaNorm := 27107, kind := WitnessKind.principal, mult := 2 },
  { p := 27127, m := 1, alphaNorm := 27127, kind := WitnessKind.principal, mult := 1 },
  { p := 27179, m := 1, alphaNorm := 27179, kind := WitnessKind.principal, mult := 1 },
  { p := 27197, m := 1, alphaNorm := 27197, kind := WitnessKind.principal, mult := 2 },
  { p := 27241, m := 1, alphaNorm := 27241, kind := WitnessKind.principal, mult := 3 },
  { p := 27259, m := 1, alphaNorm := 27259, kind := WitnessKind.principal, mult := 2 },
  { p := 27271, m := 1, alphaNorm := 27271, kind := WitnessKind.principal, mult := 1 },
  { p := 27277, m := 1, alphaNorm := 27277, kind := WitnessKind.principal, mult := 1 },
  { p := 27329, m := 1, alphaNorm := 27329, kind := WitnessKind.principal, mult := 1 },
  { p := 27337, m := 1, alphaNorm := 27337, kind := WitnessKind.principal, mult := 3 },
  { p := 27431, m := 1, alphaNorm := 27431, kind := WitnessKind.principal, mult := 1 },
  { p := 27437, m := 1, alphaNorm := 27437, kind := WitnessKind.principal, mult := 1 },
  { p := 27479, m := 1, alphaNorm := 27479, kind := WitnessKind.principal, mult := 2 },
  { p := 27481, m := 1, alphaNorm := 27481, kind := WitnessKind.principal, mult := 1 },
  { p := 27487, m := 1, alphaNorm := 27487, kind := WitnessKind.principal, mult := 2 },
  { p := 27529, m := 1, alphaNorm := 27529, kind := WitnessKind.principal, mult := 2 },
  { p := 27551, m := 1, alphaNorm := 27551, kind := WitnessKind.principal, mult := 4 },
  { p := 27583, m := 1, alphaNorm := 27583, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk37 : List BDDFWitness :=
[
  { p := 27611, m := 1, alphaNorm := 27611, kind := WitnessKind.principal, mult := 1 },
  { p := 27631, m := 1, alphaNorm := 27631, kind := WitnessKind.principal, mult := 1 },
  { p := 27647, m := 1, alphaNorm := 27647, kind := WitnessKind.principal, mult := 2 },
  { p := 27653, m := 1, alphaNorm := 27653, kind := WitnessKind.principal, mult := 2 },
  { p := 27673, m := 1, alphaNorm := 27673, kind := WitnessKind.principal, mult := 1 },
  { p := 27689, m := 1, alphaNorm := 27689, kind := WitnessKind.principal, mult := 2 },
  { p := 27701, m := 1, alphaNorm := 27701, kind := WitnessKind.principal, mult := 2 },
  { p := 27739, m := 1, alphaNorm := 27739, kind := WitnessKind.principal, mult := 1 },
  { p := 27743, m := 1, alphaNorm := 27743, kind := WitnessKind.principal, mult := 1 },
  { p := 27773, m := 1, alphaNorm := 27773, kind := WitnessKind.principal, mult := 1 },
  { p := 27779, m := 1, alphaNorm := 27779, kind := WitnessKind.principal, mult := 1 },
  { p := 27791, m := 1, alphaNorm := 27791, kind := WitnessKind.principal, mult := 2 },
  { p := 27793, m := 1, alphaNorm := 27793, kind := WitnessKind.principal, mult := 2 },
  { p := 27803, m := 1, alphaNorm := 27803, kind := WitnessKind.principal, mult := 3 },
  { p := 27809, m := 1, alphaNorm := 27809, kind := WitnessKind.principal, mult := 1 },
  { p := 27823, m := 1, alphaNorm := 27823, kind := WitnessKind.principal, mult := 1 },
  { p := 27827, m := 1, alphaNorm := 27827, kind := WitnessKind.principal, mult := 1 },
  { p := 27847, m := 1, alphaNorm := 27847, kind := WitnessKind.principal, mult := 2 },
  { p := 27883, m := 1, alphaNorm := 27883, kind := WitnessKind.principal, mult := 1 },
  { p := 27893, m := 1, alphaNorm := 27893, kind := WitnessKind.principal, mult := 1 },
  { p := 27901, m := 1, alphaNorm := 27901, kind := WitnessKind.principal, mult := 1 },
  { p := 27917, m := 1, alphaNorm := 27917, kind := WitnessKind.principal, mult := 1 },
  { p := 27941, m := 1, alphaNorm := 27941, kind := WitnessKind.principal, mult := 1 },
  { p := 27943, m := 1, alphaNorm := 27943, kind := WitnessKind.principal, mult := 1 },
  { p := 27953, m := 1, alphaNorm := 27953, kind := WitnessKind.principal, mult := 1 },
  { p := 27967, m := 1, alphaNorm := 27967, kind := WitnessKind.principal, mult := 1 },
  { p := 28001, m := 1, alphaNorm := 28001, kind := WitnessKind.principal, mult := 2 },
  { p := 28031, m := 1, alphaNorm := 28031, kind := WitnessKind.principal, mult := 1 },
  { p := 28051, m := 1, alphaNorm := 28051, kind := WitnessKind.principal, mult := 1 },
  { p := 28057, m := 1, alphaNorm := 28057, kind := WitnessKind.principal, mult := 1 },
  { p := 28081, m := 1, alphaNorm := 28081, kind := WitnessKind.principal, mult := 1 },
  { p := 28087, m := 1, alphaNorm := 28087, kind := WitnessKind.principal, mult := 1 },
  { p := 28097, m := 1, alphaNorm := 28097, kind := WitnessKind.principal, mult := 1 },
  { p := 28109, m := 1, alphaNorm := 28109, kind := WitnessKind.principal, mult := 1 },
  { p := 28111, m := 1, alphaNorm := 28111, kind := WitnessKind.principal, mult := 4 },
  { p := 28123, m := 1, alphaNorm := 28123, kind := WitnessKind.principal, mult := 1 },
  { p := 28151, m := 1, alphaNorm := 28151, kind := WitnessKind.principal, mult := 2 },
  { p := 28163, m := 1, alphaNorm := 28163, kind := WitnessKind.principal, mult := 1 },
  { p := 28181, m := 1, alphaNorm := 28181, kind := WitnessKind.principal, mult := 3 },
  { p := 28201, m := 1, alphaNorm := 28201, kind := WitnessKind.principal, mult := 4 },
  { p := 28211, m := 1, alphaNorm := 28211, kind := WitnessKind.principal, mult := 1 },
  { p := 28229, m := 1, alphaNorm := 28229, kind := WitnessKind.principal, mult := 3 },
  { p := 28279, m := 1, alphaNorm := 28279, kind := WitnessKind.principal, mult := 1 },
  { p := 28309, m := 1, alphaNorm := 28309, kind := WitnessKind.principal, mult := 1 },
  { p := 28349, m := 1, alphaNorm := 28349, kind := WitnessKind.principal, mult := 3 },
  { p := 28351, m := 1, alphaNorm := 28351, kind := WitnessKind.principal, mult := 2 },
  { p := 28387, m := 1, alphaNorm := 28387, kind := WitnessKind.principal, mult := 2 },
  { p := 28393, m := 1, alphaNorm := 28393, kind := WitnessKind.principal, mult := 2 },
  { p := 28409, m := 1, alphaNorm := 28409, kind := WitnessKind.principal, mult := 1 },
  { p := 28411, m := 1, alphaNorm := 28411, kind := WitnessKind.principal, mult := 2 }
]

def witnessesChunk38 : List BDDFWitness :=
[
  { p := 28433, m := 1, alphaNorm := 28433, kind := WitnessKind.principal, mult := 1 },
  { p := 28439, m := 1, alphaNorm := 28439, kind := WitnessKind.principal, mult := 2 },
  { p := 28447, m := 1, alphaNorm := 28447, kind := WitnessKind.principal, mult := 2 },
  { p := 28463, m := 1, alphaNorm := 28463, kind := WitnessKind.principal, mult := 3 },
  { p := 28493, m := 1, alphaNorm := 28493, kind := WitnessKind.principal, mult := 2 },
  { p := 28517, m := 1, alphaNorm := 28517, kind := WitnessKind.principal, mult := 1 },
  { p := 28537, m := 1, alphaNorm := 28537, kind := WitnessKind.principal, mult := 1 },
  { p := 28541, m := 1, alphaNorm := 28541, kind := WitnessKind.principal, mult := 2 },
  { p := 28549, m := 1, alphaNorm := 28549, kind := WitnessKind.principal, mult := 2 },
  { p := 28559, m := 1, alphaNorm := 28559, kind := WitnessKind.principal, mult := 1 },
  { p := 28571, m := 1, alphaNorm := 28571, kind := WitnessKind.principal, mult := 1 },
  { p := 28579, m := 1, alphaNorm := 28579, kind := WitnessKind.principal, mult := 4 },
  { p := 28597, m := 1, alphaNorm := 28597, kind := WitnessKind.principal, mult := 2 },
  { p := 28603, m := 1, alphaNorm := 28603, kind := WitnessKind.principal, mult := 1 },
  { p := 28607, m := 1, alphaNorm := 28607, kind := WitnessKind.principal, mult := 2 },
  { p := 28619, m := 1, alphaNorm := 28619, kind := WitnessKind.principal, mult := 1 },
  { p := 28621, m := 1, alphaNorm := 28621, kind := WitnessKind.principal, mult := 1 },
  { p := 28627, m := 1, alphaNorm := 28627, kind := WitnessKind.principal, mult := 2 },
  { p := 28657, m := 1, alphaNorm := 28657, kind := WitnessKind.principal, mult := 2 },
  { p := 28661, m := 1, alphaNorm := 28661, kind := WitnessKind.principal, mult := 1 },
  { p := 28669, m := 1, alphaNorm := 28669, kind := WitnessKind.principal, mult := 1 },
  { p := 28711, m := 1, alphaNorm := 28711, kind := WitnessKind.principal, mult := 2 },
  { p := 28729, m := 1, alphaNorm := 28729, kind := WitnessKind.principal, mult := 1 },
  { p := 28751, m := 1, alphaNorm := 28751, kind := WitnessKind.principal, mult := 1 },
  { p := 28759, m := 1, alphaNorm := 28759, kind := WitnessKind.principal, mult := 1 },
  { p := 28789, m := 1, alphaNorm := 28789, kind := WitnessKind.principal, mult := 1 },
  { p := 28793, m := 1, alphaNorm := 28793, kind := WitnessKind.principal, mult := 1 },
  { p := 28813, m := 1, alphaNorm := 28813, kind := WitnessKind.principal, mult := 2 },
  { p := 28817, m := 1, alphaNorm := 28817, kind := WitnessKind.principal, mult := 2 },
  { p := 28837, m := 1, alphaNorm := 28837, kind := WitnessKind.principal, mult := 1 },
  { p := 28843, m := 1, alphaNorm := 28843, kind := WitnessKind.principal, mult := 1 },
  { p := 28867, m := 1, alphaNorm := 28867, kind := WitnessKind.principal, mult := 2 },
  { p := 28871, m := 1, alphaNorm := 28871, kind := WitnessKind.principal, mult := 1 },
  { p := 28901, m := 1, alphaNorm := 28901, kind := WitnessKind.principal, mult := 2 },
  { p := 28933, m := 1, alphaNorm := 28933, kind := WitnessKind.principal, mult := 1 },
  { p := 28949, m := 1, alphaNorm := 28949, kind := WitnessKind.principal, mult := 1 },
  { p := 28979, m := 1, alphaNorm := 28979, kind := WitnessKind.principal, mult := 2 },
  { p := 29033, m := 1, alphaNorm := 29033, kind := WitnessKind.principal, mult := 2 },
  { p := 29059, m := 1, alphaNorm := 29059, kind := WitnessKind.principal, mult := 2 },
  { p := 29063, m := 1, alphaNorm := 29063, kind := WitnessKind.principal, mult := 1 },
  { p := 29077, m := 1, alphaNorm := 29077, kind := WitnessKind.principal, mult := 2 },
  { p := 29101, m := 1, alphaNorm := 29101, kind := WitnessKind.principal, mult := 1 },
  { p := 29137, m := 1, alphaNorm := 29137, kind := WitnessKind.principal, mult := 2 },
  { p := 29147, m := 1, alphaNorm := 29147, kind := WitnessKind.principal, mult := 1 },
  { p := 29153, m := 1, alphaNorm := 29153, kind := WitnessKind.principal, mult := 2 },
  { p := 29167, m := 1, alphaNorm := 29167, kind := WitnessKind.principal, mult := 1 },
  { p := 29173, m := 1, alphaNorm := 29173, kind := WitnessKind.principal, mult := 1 },
  { p := 29207, m := 1, alphaNorm := 29207, kind := WitnessKind.principal, mult := 2 },
  { p := 29209, m := 1, alphaNorm := 29209, kind := WitnessKind.principal, mult := 1 },
  { p := 29243, m := 1, alphaNorm := 29243, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk39 : List BDDFWitness :=
[
  { p := 29251, m := 1, alphaNorm := 29251, kind := WitnessKind.principal, mult := 1 },
  { p := 29327, m := 1, alphaNorm := 29327, kind := WitnessKind.principal, mult := 1 },
  { p := 29333, m := 1, alphaNorm := 29333, kind := WitnessKind.principal, mult := 1 },
  { p := 29339, m := 1, alphaNorm := 29339, kind := WitnessKind.principal, mult := 2 },
  { p := 29347, m := 1, alphaNorm := 29347, kind := WitnessKind.principal, mult := 3 },
  { p := 29387, m := 1, alphaNorm := 29387, kind := WitnessKind.principal, mult := 2 },
  { p := 29389, m := 1, alphaNorm := 29389, kind := WitnessKind.principal, mult := 1 },
  { p := 29399, m := 1, alphaNorm := 29399, kind := WitnessKind.principal, mult := 1 },
  { p := 29411, m := 1, alphaNorm := 29411, kind := WitnessKind.principal, mult := 1 },
  { p := 29423, m := 1, alphaNorm := 29423, kind := WitnessKind.principal, mult := 1 },
  { p := 29437, m := 1, alphaNorm := 29437, kind := WitnessKind.principal, mult := 2 },
  { p := 29443, m := 1, alphaNorm := 29443, kind := WitnessKind.principal, mult := 2 },
  { p := 29473, m := 1, alphaNorm := 29473, kind := WitnessKind.principal, mult := 1 },
  { p := 29501, m := 1, alphaNorm := 29501, kind := WitnessKind.principal, mult := 2 },
  { p := 29527, m := 1, alphaNorm := 29527, kind := WitnessKind.principal, mult := 1 },
  { p := 29531, m := 1, alphaNorm := 29531, kind := WitnessKind.principal, mult := 2 },
  { p := 29537, m := 1, alphaNorm := 29537, kind := WitnessKind.principal, mult := 1 },
  { p := 29569, m := 1, alphaNorm := 29569, kind := WitnessKind.principal, mult := 3 },
  { p := 29573, m := 1, alphaNorm := 29573, kind := WitnessKind.principal, mult := 1 },
  { p := 29587, m := 1, alphaNorm := 29587, kind := WitnessKind.principal, mult := 3 },
  { p := 29599, m := 1, alphaNorm := 29599, kind := WitnessKind.principal, mult := 2 },
  { p := 29611, m := 1, alphaNorm := 29611, kind := WitnessKind.principal, mult := 2 },
  { p := 29629, m := 1, alphaNorm := 29629, kind := WitnessKind.principal, mult := 1 },
  { p := 29641, m := 1, alphaNorm := 29641, kind := WitnessKind.principal, mult := 1 },
  { p := 29669, m := 1, alphaNorm := 29669, kind := WitnessKind.principal, mult := 2 },
  { p := 29671, m := 1, alphaNorm := 29671, kind := WitnessKind.principal, mult := 1 },
  { p := 29683, m := 1, alphaNorm := 29683, kind := WitnessKind.principal, mult := 1 },
  { p := 29717, m := 1, alphaNorm := 29717, kind := WitnessKind.principal, mult := 1 },
  { p := 29789, m := 1, alphaNorm := 29789, kind := WitnessKind.principal, mult := 2 },
  { p := 29803, m := 1, alphaNorm := 29803, kind := WitnessKind.principal, mult := 1 },
  { p := 29819, m := 1, alphaNorm := 29819, kind := WitnessKind.principal, mult := 1 },
  { p := 29851, m := 1, alphaNorm := 29851, kind := WitnessKind.principal, mult := 2 },
  { p := 29863, m := 1, alphaNorm := 29863, kind := WitnessKind.principal, mult := 1 },
  { p := 29867, m := 1, alphaNorm := 29867, kind := WitnessKind.principal, mult := 1 },
  { p := 29879, m := 1, alphaNorm := 29879, kind := WitnessKind.principal, mult := 1 },
  { p := 29881, m := 1, alphaNorm := 29881, kind := WitnessKind.principal, mult := 1 },
  { p := 29921, m := 1, alphaNorm := 29921, kind := WitnessKind.principal, mult := 1 },
  { p := 29927, m := 1, alphaNorm := 29927, kind := WitnessKind.principal, mult := 1 },
  { p := 29983, m := 1, alphaNorm := 29983, kind := WitnessKind.principal, mult := 2 },
  { p := 30011, m := 1, alphaNorm := 30011, kind := WitnessKind.principal, mult := 1 },
  { p := 30029, m := 1, alphaNorm := 30029, kind := WitnessKind.principal, mult := 1 },
  { p := 30059, m := 1, alphaNorm := 30059, kind := WitnessKind.principal, mult := 1 },
  { p := 30071, m := 1, alphaNorm := 30071, kind := WitnessKind.principal, mult := 1 },
  { p := 30089, m := 1, alphaNorm := 30089, kind := WitnessKind.principal, mult := 2 },
  { p := 30091, m := 1, alphaNorm := 30091, kind := WitnessKind.principal, mult := 1 },
  { p := 30097, m := 1, alphaNorm := 30097, kind := WitnessKind.principal, mult := 1 },
  { p := 30119, m := 1, alphaNorm := 30119, kind := WitnessKind.principal, mult := 1 },
  { p := 30133, m := 1, alphaNorm := 30133, kind := WitnessKind.principal, mult := 3 },
  { p := 30139, m := 1, alphaNorm := 30139, kind := WitnessKind.principal, mult := 2 },
  { p := 30187, m := 1, alphaNorm := 30187, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk40 : List BDDFWitness :=
[
  { p := 30223, m := 1, alphaNorm := 30223, kind := WitnessKind.principal, mult := 4 },
  { p := 30241, m := 1, alphaNorm := 30241, kind := WitnessKind.principal, mult := 2 },
  { p := 30259, m := 1, alphaNorm := 30259, kind := WitnessKind.principal, mult := 1 },
  { p := 30293, m := 1, alphaNorm := 30293, kind := WitnessKind.principal, mult := 3 },
  { p := 30307, m := 1, alphaNorm := 30307, kind := WitnessKind.principal, mult := 3 },
  { p := 30313, m := 1, alphaNorm := 30313, kind := WitnessKind.principal, mult := 1 },
  { p := 30319, m := 1, alphaNorm := 30319, kind := WitnessKind.principal, mult := 1 },
  { p := 30341, m := 1, alphaNorm := 30341, kind := WitnessKind.principal, mult := 2 },
  { p := 30347, m := 1, alphaNorm := 30347, kind := WitnessKind.principal, mult := 3 },
  { p := 30367, m := 1, alphaNorm := 30367, kind := WitnessKind.principal, mult := 2 },
  { p := 30403, m := 1, alphaNorm := 30403, kind := WitnessKind.principal, mult := 1 },
  { p := 30427, m := 1, alphaNorm := 30427, kind := WitnessKind.principal, mult := 2 },
  { p := 30467, m := 1, alphaNorm := 30467, kind := WitnessKind.principal, mult := 2 },
  { p := 30469, m := 1, alphaNorm := 30469, kind := WitnessKind.principal, mult := 1 },
  { p := 30493, m := 1, alphaNorm := 30493, kind := WitnessKind.principal, mult := 1 },
  { p := 30497, m := 1, alphaNorm := 30497, kind := WitnessKind.principal, mult := 3 },
  { p := 30509, m := 1, alphaNorm := 30509, kind := WitnessKind.principal, mult := 3 },
  { p := 30529, m := 1, alphaNorm := 30529, kind := WitnessKind.principal, mult := 2 },
  { p := 30539, m := 1, alphaNorm := 30539, kind := WitnessKind.principal, mult := 1 },
  { p := 30557, m := 1, alphaNorm := 30557, kind := WitnessKind.principal, mult := 2 },
  { p := 30559, m := 1, alphaNorm := 30559, kind := WitnessKind.principal, mult := 1 },
  { p := 30577, m := 1, alphaNorm := 30577, kind := WitnessKind.principal, mult := 1 },
  { p := 30593, m := 1, alphaNorm := 30593, kind := WitnessKind.principal, mult := 3 },
  { p := 30631, m := 1, alphaNorm := 30631, kind := WitnessKind.principal, mult := 1 },
  { p := 30637, m := 1, alphaNorm := 30637, kind := WitnessKind.principal, mult := 1 },
  { p := 30643, m := 1, alphaNorm := 30643, kind := WitnessKind.principal, mult := 1 },
  { p := 30649, m := 1, alphaNorm := 30649, kind := WitnessKind.principal, mult := 3 },
  { p := 30661, m := 1, alphaNorm := 30661, kind := WitnessKind.principal, mult := 2 },
  { p := 30671, m := 1, alphaNorm := 30671, kind := WitnessKind.principal, mult := 2 },
  { p := 30677, m := 1, alphaNorm := 30677, kind := WitnessKind.principal, mult := 1 },
  { p := 30703, m := 1, alphaNorm := 30703, kind := WitnessKind.principal, mult := 2 },
  { p := 30707, m := 1, alphaNorm := 30707, kind := WitnessKind.principal, mult := 2 },
  { p := 30757, m := 1, alphaNorm := 30757, kind := WitnessKind.principal, mult := 2 },
  { p := 30763, m := 1, alphaNorm := 30763, kind := WitnessKind.principal, mult := 1 },
  { p := 30803, m := 1, alphaNorm := 30803, kind := WitnessKind.principal, mult := 1 },
  { p := 30809, m := 1, alphaNorm := 30809, kind := WitnessKind.principal, mult := 2 },
  { p := 30829, m := 1, alphaNorm := 30829, kind := WitnessKind.principal, mult := 2 },
  { p := 30839, m := 1, alphaNorm := 30839, kind := WitnessKind.principal, mult := 2 },
  { p := 30841, m := 1, alphaNorm := 30841, kind := WitnessKind.principal, mult := 2 },
  { p := 30851, m := 1, alphaNorm := 30851, kind := WitnessKind.principal, mult := 1 },
  { p := 30853, m := 1, alphaNorm := 30853, kind := WitnessKind.principal, mult := 3 },
  { p := 30859, m := 1, alphaNorm := 30859, kind := WitnessKind.principal, mult := 2 },
  { p := 30869, m := 1, alphaNorm := 30869, kind := WitnessKind.principal, mult := 2 },
  { p := 30871, m := 1, alphaNorm := 30871, kind := WitnessKind.principal, mult := 1 },
  { p := 30881, m := 1, alphaNorm := 30881, kind := WitnessKind.principal, mult := 1 },
  { p := 30911, m := 1, alphaNorm := 30911, kind := WitnessKind.principal, mult := 2 },
  { p := 30931, m := 1, alphaNorm := 30931, kind := WitnessKind.principal, mult := 1 },
  { p := 30937, m := 1, alphaNorm := 30937, kind := WitnessKind.principal, mult := 2 },
  { p := 30949, m := 1, alphaNorm := 30949, kind := WitnessKind.principal, mult := 2 },
  { p := 30971, m := 1, alphaNorm := 30971, kind := WitnessKind.principal, mult := 4 }
]

def witnessesChunk41 : List BDDFWitness :=
[
  { p := 30977, m := 1, alphaNorm := 30977, kind := WitnessKind.principal, mult := 1 },
  { p := 30983, m := 1, alphaNorm := 30983, kind := WitnessKind.principal, mult := 1 },
  { p := 31013, m := 1, alphaNorm := 31013, kind := WitnessKind.principal, mult := 2 },
  { p := 31019, m := 1, alphaNorm := 31019, kind := WitnessKind.principal, mult := 1 },
  { p := 31033, m := 1, alphaNorm := 31033, kind := WitnessKind.principal, mult := 1 },
  { p := 31079, m := 1, alphaNorm := 31079, kind := WitnessKind.principal, mult := 1 },
  { p := 31081, m := 1, alphaNorm := 31081, kind := WitnessKind.principal, mult := 1 },
  { p := 31121, m := 1, alphaNorm := 31121, kind := WitnessKind.principal, mult := 1 },
  { p := 31123, m := 1, alphaNorm := 31123, kind := WitnessKind.principal, mult := 3 },
  { p := 31139, m := 1, alphaNorm := 31139, kind := WitnessKind.principal, mult := 1 },
  { p := 31147, m := 1, alphaNorm := 31147, kind := WitnessKind.principal, mult := 2 },
  { p := 31177, m := 1, alphaNorm := 31177, kind := WitnessKind.principal, mult := 1 },
  { p := 31189, m := 1, alphaNorm := 31189, kind := WitnessKind.principal, mult := 2 },
  { p := 31193, m := 1, alphaNorm := 31193, kind := WitnessKind.principal, mult := 3 },
  { p := 31219, m := 1, alphaNorm := 31219, kind := WitnessKind.principal, mult := 1 },
  { p := 31231, m := 1, alphaNorm := 31231, kind := WitnessKind.principal, mult := 2 },
  { p := 31237, m := 1, alphaNorm := 31237, kind := WitnessKind.principal, mult := 1 },
  { p := 31253, m := 1, alphaNorm := 31253, kind := WitnessKind.principal, mult := 2 },
  { p := 31267, m := 1, alphaNorm := 31267, kind := WitnessKind.principal, mult := 1 },
  { p := 31271, m := 1, alphaNorm := 31271, kind := WitnessKind.principal, mult := 1 },
  { p := 31327, m := 1, alphaNorm := 31327, kind := WitnessKind.principal, mult := 1 },
  { p := 31337, m := 1, alphaNorm := 31337, kind := WitnessKind.principal, mult := 1 },
  { p := 31379, m := 1, alphaNorm := 31379, kind := WitnessKind.principal, mult := 1 },
  { p := 31387, m := 1, alphaNorm := 31387, kind := WitnessKind.principal, mult := 2 },
  { p := 31397, m := 1, alphaNorm := 31397, kind := WitnessKind.principal, mult := 1 },
  { p := 31469, m := 1, alphaNorm := 31469, kind := WitnessKind.principal, mult := 2 },
  { p := 31513, m := 1, alphaNorm := 31513, kind := WitnessKind.principal, mult := 1 },
  { p := 31517, m := 1, alphaNorm := 31517, kind := WitnessKind.principal, mult := 1 },
  { p := 31531, m := 1, alphaNorm := 31531, kind := WitnessKind.principal, mult := 4 },
  { p := 31541, m := 1, alphaNorm := 31541, kind := WitnessKind.principal, mult := 2 },
  { p := 31567, m := 1, alphaNorm := 31567, kind := WitnessKind.principal, mult := 1 },
  { p := 31583, m := 1, alphaNorm := 31583, kind := WitnessKind.principal, mult := 1 },
  { p := 31607, m := 1, alphaNorm := 31607, kind := WitnessKind.principal, mult := 2 },
  { p := 31649, m := 1, alphaNorm := 31649, kind := WitnessKind.principal, mult := 3 },
  { p := 31657, m := 1, alphaNorm := 31657, kind := WitnessKind.principal, mult := 1 },
  { p := 31667, m := 1, alphaNorm := 31667, kind := WitnessKind.principal, mult := 2 },
  { p := 31687, m := 1, alphaNorm := 31687, kind := WitnessKind.principal, mult := 1 },
  { p := 31699, m := 1, alphaNorm := 31699, kind := WitnessKind.principal, mult := 1 },
  { p := 31721, m := 1, alphaNorm := 31721, kind := WitnessKind.principal, mult := 1 },
  { p := 31723, m := 1, alphaNorm := 31723, kind := WitnessKind.principal, mult := 1 },
  { p := 31727, m := 1, alphaNorm := 31727, kind := WitnessKind.principal, mult := 2 },
  { p := 31729, m := 1, alphaNorm := 31729, kind := WitnessKind.principal, mult := 4 },
  { p := 31751, m := 1, alphaNorm := 31751, kind := WitnessKind.principal, mult := 1 },
  { p := 31769, m := 1, alphaNorm := 31769, kind := WitnessKind.principal, mult := 1 },
  { p := 31771, m := 1, alphaNorm := 31771, kind := WitnessKind.principal, mult := 1 },
  { p := 31793, m := 1, alphaNorm := 31793, kind := WitnessKind.principal, mult := 1 },
  { p := 31817, m := 1, alphaNorm := 31817, kind := WitnessKind.principal, mult := 3 },
  { p := 31847, m := 1, alphaNorm := 31847, kind := WitnessKind.principal, mult := 1 },
  { p := 31849, m := 1, alphaNorm := 31849, kind := WitnessKind.principal, mult := 1 },
  { p := 31859, m := 1, alphaNorm := 31859, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk42 : List BDDFWitness :=
[
  { p := 31891, m := 1, alphaNorm := 31891, kind := WitnessKind.principal, mult := 1 },
  { p := 31907, m := 1, alphaNorm := 31907, kind := WitnessKind.principal, mult := 1 },
  { p := 31973, m := 1, alphaNorm := 31973, kind := WitnessKind.principal, mult := 4 },
  { p := 31991, m := 1, alphaNorm := 31991, kind := WitnessKind.principal, mult := 1 },
  { p := 32009, m := 1, alphaNorm := 32009, kind := WitnessKind.principal, mult := 1 },
  { p := 32051, m := 1, alphaNorm := 32051, kind := WitnessKind.principal, mult := 2 },
  { p := 32057, m := 1, alphaNorm := 32057, kind := WitnessKind.principal, mult := 1 },
  { p := 32059, m := 1, alphaNorm := 32059, kind := WitnessKind.principal, mult := 1 },
  { p := 32063, m := 1, alphaNorm := 32063, kind := WitnessKind.principal, mult := 2 },
  { p := 32069, m := 1, alphaNorm := 32069, kind := WitnessKind.principal, mult := 2 },
  { p := 32083, m := 1, alphaNorm := 32083, kind := WitnessKind.principal, mult := 1 },
  { p := 32089, m := 1, alphaNorm := 32089, kind := WitnessKind.principal, mult := 2 },
  { p := 32117, m := 1, alphaNorm := 32117, kind := WitnessKind.principal, mult := 2 },
  { p := 32183, m := 1, alphaNorm := 32183, kind := WitnessKind.principal, mult := 1 },
  { p := 32189, m := 1, alphaNorm := 32189, kind := WitnessKind.principal, mult := 1 },
  { p := 32191, m := 1, alphaNorm := 32191, kind := WitnessKind.principal, mult := 1 },
  { p := 32203, m := 1, alphaNorm := 32203, kind := WitnessKind.principal, mult := 2 },
  { p := 32233, m := 1, alphaNorm := 32233, kind := WitnessKind.principal, mult := 3 },
  { p := 32237, m := 1, alphaNorm := 32237, kind := WitnessKind.principal, mult := 2 },
  { p := 32257, m := 1, alphaNorm := 32257, kind := WitnessKind.principal, mult := 1 },
  { p := 32261, m := 1, alphaNorm := 32261, kind := WitnessKind.principal, mult := 1 },
  { p := 32299, m := 1, alphaNorm := 32299, kind := WitnessKind.principal, mult := 1 },
  { p := 32303, m := 1, alphaNorm := 32303, kind := WitnessKind.principal, mult := 2 },
  { p := 32309, m := 1, alphaNorm := 32309, kind := WitnessKind.principal, mult := 1 },
  { p := 32323, m := 1, alphaNorm := 32323, kind := WitnessKind.principal, mult := 1 },
  { p := 32341, m := 1, alphaNorm := 32341, kind := WitnessKind.principal, mult := 2 },
  { p := 32353, m := 1, alphaNorm := 32353, kind := WitnessKind.principal, mult := 2 },
  { p := 32359, m := 1, alphaNorm := 32359, kind := WitnessKind.principal, mult := 2 },
  { p := 32363, m := 1, alphaNorm := 32363, kind := WitnessKind.principal, mult := 1 },
  { p := 32411, m := 1, alphaNorm := 32411, kind := WitnessKind.principal, mult := 1 },
  { p := 32423, m := 1, alphaNorm := 32423, kind := WitnessKind.principal, mult := 2 },
  { p := 32441, m := 1, alphaNorm := 32441, kind := WitnessKind.principal, mult := 2 },
  { p := 32479, m := 1, alphaNorm := 32479, kind := WitnessKind.principal, mult := 2 },
  { p := 32497, m := 1, alphaNorm := 32497, kind := WitnessKind.principal, mult := 1 },
  { p := 32503, m := 1, alphaNorm := 32503, kind := WitnessKind.principal, mult := 2 },
  { p := 32507, m := 1, alphaNorm := 32507, kind := WitnessKind.principal, mult := 1 },
  { p := 32531, m := 1, alphaNorm := 32531, kind := WitnessKind.principal, mult := 3 },
  { p := 32537, m := 1, alphaNorm := 32537, kind := WitnessKind.principal, mult := 1 },
  { p := 32569, m := 1, alphaNorm := 32569, kind := WitnessKind.principal, mult := 2 },
  { p := 32587, m := 1, alphaNorm := 32587, kind := WitnessKind.principal, mult := 1 },
  { p := 32609, m := 1, alphaNorm := 32609, kind := WitnessKind.principal, mult := 1 },
  { p := 32611, m := 1, alphaNorm := 32611, kind := WitnessKind.principal, mult := 2 },
  { p := 32621, m := 1, alphaNorm := 32621, kind := WitnessKind.principal, mult := 1 },
  { p := 32647, m := 1, alphaNorm := 32647, kind := WitnessKind.principal, mult := 2 },
  { p := 32653, m := 1, alphaNorm := 32653, kind := WitnessKind.principal, mult := 2 },
  { p := 32707, m := 1, alphaNorm := 32707, kind := WitnessKind.principal, mult := 1 },
  { p := 32713, m := 1, alphaNorm := 32713, kind := WitnessKind.principal, mult := 1 },
  { p := 32717, m := 1, alphaNorm := 32717, kind := WitnessKind.principal, mult := 1 },
  { p := 32719, m := 1, alphaNorm := 32719, kind := WitnessKind.principal, mult := 1 },
  { p := 32771, m := 1, alphaNorm := 32771, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk43 : List BDDFWitness :=
[
  { p := 32779, m := 1, alphaNorm := 32779, kind := WitnessKind.principal, mult := 3 },
  { p := 32783, m := 1, alphaNorm := 32783, kind := WitnessKind.principal, mult := 3 },
  { p := 32801, m := 1, alphaNorm := 32801, kind := WitnessKind.principal, mult := 1 },
  { p := 32843, m := 1, alphaNorm := 32843, kind := WitnessKind.principal, mult := 2 },
  { p := 32869, m := 1, alphaNorm := 32869, kind := WitnessKind.principal, mult := 1 },
  { p := 32887, m := 1, alphaNorm := 32887, kind := WitnessKind.principal, mult := 1 },
  { p := 32911, m := 1, alphaNorm := 32911, kind := WitnessKind.principal, mult := 1 },
  { p := 32917, m := 1, alphaNorm := 32917, kind := WitnessKind.principal, mult := 2 },
  { p := 32933, m := 1, alphaNorm := 32933, kind := WitnessKind.principal, mult := 2 },
  { p := 32939, m := 1, alphaNorm := 32939, kind := WitnessKind.principal, mult := 2 },
  { p := 32941, m := 1, alphaNorm := 32941, kind := WitnessKind.principal, mult := 1 },
  { p := 32957, m := 1, alphaNorm := 32957, kind := WitnessKind.principal, mult := 1 },
  { p := 32987, m := 1, alphaNorm := 32987, kind := WitnessKind.principal, mult := 1 },
  { p := 33013, m := 1, alphaNorm := 33013, kind := WitnessKind.principal, mult := 2 },
  { p := 33023, m := 1, alphaNorm := 33023, kind := WitnessKind.principal, mult := 1 },
  { p := 33029, m := 1, alphaNorm := 33029, kind := WitnessKind.principal, mult := 2 },
  { p := 33053, m := 1, alphaNorm := 33053, kind := WitnessKind.principal, mult := 1 },
  { p := 33071, m := 1, alphaNorm := 33071, kind := WitnessKind.principal, mult := 2 },
  { p := 33073, m := 1, alphaNorm := 33073, kind := WitnessKind.principal, mult := 1 },
  { p := 33107, m := 1, alphaNorm := 33107, kind := WitnessKind.principal, mult := 1 },
  { p := 33119, m := 1, alphaNorm := 33119, kind := WitnessKind.principal, mult := 1 },
  { p := 33149, m := 1, alphaNorm := 33149, kind := WitnessKind.principal, mult := 1 },
  { p := 33151, m := 1, alphaNorm := 33151, kind := WitnessKind.principal, mult := 2 },
  { p := 33161, m := 1, alphaNorm := 33161, kind := WitnessKind.principal, mult := 2 },
  { p := 33179, m := 1, alphaNorm := 33179, kind := WitnessKind.principal, mult := 5 },
  { p := 33199, m := 1, alphaNorm := 33199, kind := WitnessKind.principal, mult := 2 },
  { p := 33211, m := 1, alphaNorm := 33211, kind := WitnessKind.principal, mult := 2 },
  { p := 33223, m := 1, alphaNorm := 33223, kind := WitnessKind.principal, mult := 3 },
  { p := 33301, m := 1, alphaNorm := 33301, kind := WitnessKind.principal, mult := 1 },
  { p := 33317, m := 1, alphaNorm := 33317, kind := WitnessKind.principal, mult := 1 },
  { p := 33331, m := 1, alphaNorm := 33331, kind := WitnessKind.principal, mult := 1 },
  { p := 33343, m := 1, alphaNorm := 33343, kind := WitnessKind.principal, mult := 1 },
  { p := 33359, m := 1, alphaNorm := 33359, kind := WitnessKind.principal, mult := 1 },
  { p := 33377, m := 1, alphaNorm := 33377, kind := WitnessKind.principal, mult := 2 },
  { p := 33391, m := 1, alphaNorm := 33391, kind := WitnessKind.principal, mult := 1 },
  { p := 33403, m := 1, alphaNorm := 33403, kind := WitnessKind.principal, mult := 1 },
  { p := 33413, m := 1, alphaNorm := 33413, kind := WitnessKind.principal, mult := 3 },
  { p := 33427, m := 1, alphaNorm := 33427, kind := WitnessKind.principal, mult := 2 },
  { p := 33457, m := 1, alphaNorm := 33457, kind := WitnessKind.principal, mult := 1 },
  { p := 33461, m := 1, alphaNorm := 33461, kind := WitnessKind.principal, mult := 1 },
  { p := 33469, m := 1, alphaNorm := 33469, kind := WitnessKind.principal, mult := 1 },
  { p := 33479, m := 1, alphaNorm := 33479, kind := WitnessKind.principal, mult := 2 },
  { p := 33493, m := 1, alphaNorm := 33493, kind := WitnessKind.principal, mult := 1 },
  { p := 33503, m := 1, alphaNorm := 33503, kind := WitnessKind.principal, mult := 2 },
  { p := 33521, m := 1, alphaNorm := 33521, kind := WitnessKind.principal, mult := 4 },
  { p := 33529, m := 1, alphaNorm := 33529, kind := WitnessKind.principal, mult := 1 },
  { p := 33569, m := 1, alphaNorm := 33569, kind := WitnessKind.principal, mult := 2 },
  { p := 33577, m := 1, alphaNorm := 33577, kind := WitnessKind.principal, mult := 1 },
  { p := 33581, m := 1, alphaNorm := 33581, kind := WitnessKind.principal, mult := 1 },
  { p := 33589, m := 1, alphaNorm := 33589, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk44 : List BDDFWitness :=
[
  { p := 33601, m := 1, alphaNorm := 33601, kind := WitnessKind.principal, mult := 2 },
  { p := 33613, m := 1, alphaNorm := 33613, kind := WitnessKind.principal, mult := 2 },
  { p := 33617, m := 1, alphaNorm := 33617, kind := WitnessKind.principal, mult := 1 },
  { p := 33623, m := 1, alphaNorm := 33623, kind := WitnessKind.principal, mult := 1 },
  { p := 33637, m := 1, alphaNorm := 33637, kind := WitnessKind.principal, mult := 1 },
  { p := 33641, m := 1, alphaNorm := 33641, kind := WitnessKind.principal, mult := 2 },
  { p := 33739, m := 1, alphaNorm := 33739, kind := WitnessKind.principal, mult := 1 },
  { p := 33749, m := 1, alphaNorm := 33749, kind := WitnessKind.principal, mult := 2 },
  { p := 33769, m := 1, alphaNorm := 33769, kind := WitnessKind.principal, mult := 3 },
  { p := 33791, m := 1, alphaNorm := 33791, kind := WitnessKind.principal, mult := 1 },
  { p := 33797, m := 1, alphaNorm := 33797, kind := WitnessKind.principal, mult := 2 },
  { p := 33809, m := 1, alphaNorm := 33809, kind := WitnessKind.principal, mult := 1 },
  { p := 33811, m := 1, alphaNorm := 33811, kind := WitnessKind.principal, mult := 2 },
  { p := 33829, m := 1, alphaNorm := 33829, kind := WitnessKind.principal, mult := 2 },
  { p := 33851, m := 1, alphaNorm := 33851, kind := WitnessKind.principal, mult := 1 },
  { p := 33857, m := 1, alphaNorm := 33857, kind := WitnessKind.principal, mult := 2 },
  { p := 33863, m := 1, alphaNorm := 33863, kind := WitnessKind.principal, mult := 3 },
  { p := 33889, m := 1, alphaNorm := 33889, kind := WitnessKind.principal, mult := 2 },
  { p := 33911, m := 1, alphaNorm := 33911, kind := WitnessKind.principal, mult := 4 },
  { p := 33923, m := 1, alphaNorm := 33923, kind := WitnessKind.principal, mult := 1 },
  { p := 33931, m := 1, alphaNorm := 33931, kind := WitnessKind.principal, mult := 2 },
  { p := 33937, m := 1, alphaNorm := 33937, kind := WitnessKind.principal, mult := 2 },
  { p := 33941, m := 1, alphaNorm := 33941, kind := WitnessKind.principal, mult := 1 },
  { p := 33961, m := 1, alphaNorm := 33961, kind := WitnessKind.principal, mult := 1 },
  { p := 33997, m := 1, alphaNorm := 33997, kind := WitnessKind.principal, mult := 2 },
  { p := 34019, m := 1, alphaNorm := 34019, kind := WitnessKind.principal, mult := 1 },
  { p := 34031, m := 1, alphaNorm := 34031, kind := WitnessKind.principal, mult := 1 },
  { p := 34039, m := 1, alphaNorm := 34039, kind := WitnessKind.principal, mult := 2 },
  { p := 34123, m := 1, alphaNorm := 34123, kind := WitnessKind.principal, mult := 1 },
  { p := 34127, m := 1, alphaNorm := 34127, kind := WitnessKind.principal, mult := 1 },
  { p := 34147, m := 1, alphaNorm := 34147, kind := WitnessKind.principal, mult := 3 },
  { p := 34159, m := 1, alphaNorm := 34159, kind := WitnessKind.principal, mult := 3 },
  { p := 34171, m := 1, alphaNorm := 34171, kind := WitnessKind.principal, mult := 1 },
  { p := 34213, m := 1, alphaNorm := 34213, kind := WitnessKind.principal, mult := 1 },
  { p := 34253, m := 1, alphaNorm := 34253, kind := WitnessKind.principal, mult := 2 },
  { p := 34261, m := 1, alphaNorm := 34261, kind := WitnessKind.principal, mult := 2 },
  { p := 34273, m := 1, alphaNorm := 34273, kind := WitnessKind.principal, mult := 1 },
  { p := 34297, m := 1, alphaNorm := 34297, kind := WitnessKind.principal, mult := 1 },
  { p := 34301, m := 1, alphaNorm := 34301, kind := WitnessKind.principal, mult := 2 },
  { p := 34303, m := 1, alphaNorm := 34303, kind := WitnessKind.principal, mult := 1 },
  { p := 34313, m := 1, alphaNorm := 34313, kind := WitnessKind.principal, mult := 1 },
  { p := 34327, m := 1, alphaNorm := 34327, kind := WitnessKind.principal, mult := 1 },
  { p := 34337, m := 1, alphaNorm := 34337, kind := WitnessKind.principal, mult := 2 },
  { p := 34367, m := 1, alphaNorm := 34367, kind := WitnessKind.principal, mult := 3 },
  { p := 34369, m := 1, alphaNorm := 34369, kind := WitnessKind.principal, mult := 5 },
  { p := 34381, m := 1, alphaNorm := 34381, kind := WitnessKind.principal, mult := 1 },
  { p := 34403, m := 1, alphaNorm := 34403, kind := WitnessKind.principal, mult := 4 },
  { p := 34429, m := 1, alphaNorm := 34429, kind := WitnessKind.principal, mult := 1 },
  { p := 34469, m := 1, alphaNorm := 34469, kind := WitnessKind.principal, mult := 2 },
  { p := 34471, m := 1, alphaNorm := 34471, kind := WitnessKind.principal, mult := 4 }
]

def witnessesChunk45 : List BDDFWitness :=
[
  { p := 34483, m := 1, alphaNorm := 34483, kind := WitnessKind.principal, mult := 1 },
  { p := 34501, m := 1, alphaNorm := 34501, kind := WitnessKind.principal, mult := 1 },
  { p := 34511, m := 1, alphaNorm := 34511, kind := WitnessKind.principal, mult := 1 },
  { p := 34513, m := 1, alphaNorm := 34513, kind := WitnessKind.principal, mult := 1 },
  { p := 34519, m := 1, alphaNorm := 34519, kind := WitnessKind.principal, mult := 2 },
  { p := 34543, m := 1, alphaNorm := 34543, kind := WitnessKind.principal, mult := 1 },
  { p := 34549, m := 1, alphaNorm := 34549, kind := WitnessKind.principal, mult := 1 },
  { p := 34583, m := 1, alphaNorm := 34583, kind := WitnessKind.principal, mult := 3 },
  { p := 34589, m := 1, alphaNorm := 34589, kind := WitnessKind.principal, mult := 2 },
  { p := 34591, m := 1, alphaNorm := 34591, kind := WitnessKind.principal, mult := 1 },
  { p := 34603, m := 1, alphaNorm := 34603, kind := WitnessKind.principal, mult := 2 },
  { p := 34613, m := 1, alphaNorm := 34613, kind := WitnessKind.principal, mult := 2 },
  { p := 34631, m := 1, alphaNorm := 34631, kind := WitnessKind.principal, mult := 3 },
  { p := 34649, m := 1, alphaNorm := 34649, kind := WitnessKind.principal, mult := 3 },
  { p := 34673, m := 1, alphaNorm := 34673, kind := WitnessKind.principal, mult := 1 },
  { p := 34679, m := 1, alphaNorm := 34679, kind := WitnessKind.principal, mult := 1 },
  { p := 34687, m := 1, alphaNorm := 34687, kind := WitnessKind.principal, mult := 4 },
  { p := 34693, m := 1, alphaNorm := 34693, kind := WitnessKind.principal, mult := 1 },
  { p := 34703, m := 1, alphaNorm := 34703, kind := WitnessKind.principal, mult := 1 },
  { p := 34721, m := 1, alphaNorm := 34721, kind := WitnessKind.principal, mult := 3 },
  { p := 34729, m := 1, alphaNorm := 34729, kind := WitnessKind.principal, mult := 2 },
  { p := 34739, m := 1, alphaNorm := 34739, kind := WitnessKind.principal, mult := 1 },
  { p := 34757, m := 1, alphaNorm := 34757, kind := WitnessKind.principal, mult := 2 },
  { p := 34759, m := 1, alphaNorm := 34759, kind := WitnessKind.principal, mult := 4 },
  { p := 34763, m := 1, alphaNorm := 34763, kind := WitnessKind.principal, mult := 1 },
  { p := 34807, m := 1, alphaNorm := 34807, kind := WitnessKind.principal, mult := 2 },
  { p := 34841, m := 1, alphaNorm := 34841, kind := WitnessKind.principal, mult := 1 },
  { p := 34871, m := 1, alphaNorm := 34871, kind := WitnessKind.principal, mult := 1 },
  { p := 34877, m := 1, alphaNorm := 34877, kind := WitnessKind.principal, mult := 1 },
  { p := 34883, m := 1, alphaNorm := 34883, kind := WitnessKind.principal, mult := 2 },
  { p := 34913, m := 1, alphaNorm := 34913, kind := WitnessKind.principal, mult := 3 },
  { p := 34939, m := 1, alphaNorm := 34939, kind := WitnessKind.principal, mult := 1 },
  { p := 34961, m := 1, alphaNorm := 34961, kind := WitnessKind.principal, mult := 3 },
  { p := 34963, m := 1, alphaNorm := 34963, kind := WitnessKind.principal, mult := 1 },
  { p := 35027, m := 1, alphaNorm := 35027, kind := WitnessKind.principal, mult := 1 },
  { p := 35051, m := 1, alphaNorm := 35051, kind := WitnessKind.principal, mult := 1 },
  { p := 35053, m := 1, alphaNorm := 35053, kind := WitnessKind.principal, mult := 2 },
  { p := 35081, m := 1, alphaNorm := 35081, kind := WitnessKind.principal, mult := 1 },
  { p := 35089, m := 1, alphaNorm := 35089, kind := WitnessKind.principal, mult := 1 },
  { p := 35107, m := 1, alphaNorm := 35107, kind := WitnessKind.principal, mult := 1 },
  { p := 35111, m := 1, alphaNorm := 35111, kind := WitnessKind.principal, mult := 1 },
  { p := 35117, m := 1, alphaNorm := 35117, kind := WitnessKind.principal, mult := 1 },
  { p := 35153, m := 1, alphaNorm := 35153, kind := WitnessKind.principal, mult := 1 },
  { p := 35159, m := 1, alphaNorm := 35159, kind := WitnessKind.principal, mult := 1 },
  { p := 35171, m := 1, alphaNorm := 35171, kind := WitnessKind.principal, mult := 3 },
  { p := 35201, m := 1, alphaNorm := 35201, kind := WitnessKind.principal, mult := 2 },
  { p := 35257, m := 1, alphaNorm := 35257, kind := WitnessKind.principal, mult := 1 },
  { p := 35267, m := 1, alphaNorm := 35267, kind := WitnessKind.principal, mult := 3 },
  { p := 35279, m := 1, alphaNorm := 35279, kind := WitnessKind.principal, mult := 1 },
  { p := 35311, m := 1, alphaNorm := 35311, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk46 : List BDDFWitness :=
[
  { p := 35323, m := 1, alphaNorm := 35323, kind := WitnessKind.principal, mult := 2 },
  { p := 35327, m := 1, alphaNorm := 35327, kind := WitnessKind.principal, mult := 2 },
  { p := 35381, m := 1, alphaNorm := 35381, kind := WitnessKind.principal, mult := 2 },
  { p := 35393, m := 1, alphaNorm := 35393, kind := WitnessKind.principal, mult := 1 },
  { p := 35401, m := 1, alphaNorm := 35401, kind := WitnessKind.principal, mult := 2 },
  { p := 35419, m := 1, alphaNorm := 35419, kind := WitnessKind.principal, mult := 1 },
  { p := 35437, m := 1, alphaNorm := 35437, kind := WitnessKind.principal, mult := 3 },
  { p := 35447, m := 1, alphaNorm := 35447, kind := WitnessKind.principal, mult := 2 },
  { p := 35449, m := 1, alphaNorm := 35449, kind := WitnessKind.principal, mult := 1 },
  { p := 35461, m := 1, alphaNorm := 35461, kind := WitnessKind.principal, mult := 4 },
  { p := 35491, m := 1, alphaNorm := 35491, kind := WitnessKind.principal, mult := 1 },
  { p := 35507, m := 1, alphaNorm := 35507, kind := WitnessKind.principal, mult := 3 },
  { p := 35521, m := 1, alphaNorm := 35521, kind := WitnessKind.principal, mult := 1 },
  { p := 35527, m := 1, alphaNorm := 35527, kind := WitnessKind.principal, mult := 1 },
  { p := 35531, m := 1, alphaNorm := 35531, kind := WitnessKind.principal, mult := 1 },
  { p := 35533, m := 1, alphaNorm := 35533, kind := WitnessKind.principal, mult := 2 },
  { p := 35537, m := 1, alphaNorm := 35537, kind := WitnessKind.principal, mult := 1 },
  { p := 35573, m := 1, alphaNorm := 35573, kind := WitnessKind.principal, mult := 3 },
  { p := 35591, m := 1, alphaNorm := 35591, kind := WitnessKind.principal, mult := 3 },
  { p := 35593, m := 1, alphaNorm := 35593, kind := WitnessKind.principal, mult := 1 },
  { p := 35603, m := 1, alphaNorm := 35603, kind := WitnessKind.principal, mult := 2 },
  { p := 35671, m := 1, alphaNorm := 35671, kind := WitnessKind.principal, mult := 3 },
  { p := 35729, m := 1, alphaNorm := 35729, kind := WitnessKind.principal, mult := 2 },
  { p := 35759, m := 1, alphaNorm := 35759, kind := WitnessKind.principal, mult := 1 },
  { p := 35797, m := 1, alphaNorm := 35797, kind := WitnessKind.principal, mult := 1 },
  { p := 35803, m := 1, alphaNorm := 35803, kind := WitnessKind.principal, mult := 1 },
  { p := 35831, m := 1, alphaNorm := 35831, kind := WitnessKind.principal, mult := 1 },
  { p := 35837, m := 1, alphaNorm := 35837, kind := WitnessKind.principal, mult := 1 },
  { p := 35839, m := 1, alphaNorm := 35839, kind := WitnessKind.principal, mult := 1 },
  { p := 35869, m := 1, alphaNorm := 35869, kind := WitnessKind.principal, mult := 1 },
  { p := 35879, m := 1, alphaNorm := 35879, kind := WitnessKind.principal, mult := 1 },
  { p := 35897, m := 1, alphaNorm := 35897, kind := WitnessKind.principal, mult := 1 },
  { p := 35911, m := 1, alphaNorm := 35911, kind := WitnessKind.principal, mult := 1 },
  { p := 35923, m := 1, alphaNorm := 35923, kind := WitnessKind.principal, mult := 1 },
  { p := 35977, m := 1, alphaNorm := 35977, kind := WitnessKind.principal, mult := 1 },
  { p := 35983, m := 1, alphaNorm := 35983, kind := WitnessKind.principal, mult := 1 },
  { p := 35993, m := 1, alphaNorm := 35993, kind := WitnessKind.principal, mult := 1 },
  { p := 35999, m := 1, alphaNorm := 35999, kind := WitnessKind.principal, mult := 1 },
  { p := 36007, m := 1, alphaNorm := 36007, kind := WitnessKind.principal, mult := 1 },
  { p := 36017, m := 1, alphaNorm := 36017, kind := WitnessKind.principal, mult := 3 },
  { p := 36061, m := 1, alphaNorm := 36061, kind := WitnessKind.principal, mult := 1 },
  { p := 36073, m := 1, alphaNorm := 36073, kind := WitnessKind.principal, mult := 2 },
  { p := 36083, m := 1, alphaNorm := 36083, kind := WitnessKind.principal, mult := 1 },
  { p := 36097, m := 1, alphaNorm := 36097, kind := WitnessKind.principal, mult := 2 },
  { p := 36107, m := 1, alphaNorm := 36107, kind := WitnessKind.principal, mult := 2 },
  { p := 36131, m := 1, alphaNorm := 36131, kind := WitnessKind.principal, mult := 1 },
  { p := 36137, m := 1, alphaNorm := 36137, kind := WitnessKind.principal, mult := 1 },
  { p := 36191, m := 1, alphaNorm := 36191, kind := WitnessKind.principal, mult := 2 },
  { p := 36217, m := 1, alphaNorm := 36217, kind := WitnessKind.principal, mult := 1 },
  { p := 36229, m := 1, alphaNorm := 36229, kind := WitnessKind.principal, mult := 2 }
]

def witnessesChunk47 : List BDDFWitness :=
[
  { p := 36241, m := 1, alphaNorm := 36241, kind := WitnessKind.principal, mult := 3 },
  { p := 36251, m := 1, alphaNorm := 36251, kind := WitnessKind.principal, mult := 2 },
  { p := 36263, m := 1, alphaNorm := 36263, kind := WitnessKind.principal, mult := 1 },
  { p := 36269, m := 1, alphaNorm := 36269, kind := WitnessKind.principal, mult := 1 },
  { p := 36293, m := 1, alphaNorm := 36293, kind := WitnessKind.principal, mult := 1 },
  { p := 36319, m := 1, alphaNorm := 36319, kind := WitnessKind.principal, mult := 2 },
  { p := 36341, m := 1, alphaNorm := 36341, kind := WitnessKind.principal, mult := 1 },
  { p := 36343, m := 1, alphaNorm := 36343, kind := WitnessKind.principal, mult := 2 },
  { p := 36373, m := 1, alphaNorm := 36373, kind := WitnessKind.principal, mult := 1 },
  { p := 36389, m := 1, alphaNorm := 36389, kind := WitnessKind.principal, mult := 3 },
  { p := 36451, m := 1, alphaNorm := 36451, kind := WitnessKind.principal, mult := 1 },
  { p := 36467, m := 1, alphaNorm := 36467, kind := WitnessKind.principal, mult := 1 },
  { p := 36497, m := 1, alphaNorm := 36497, kind := WitnessKind.principal, mult := 1 },
  { p := 36529, m := 1, alphaNorm := 36529, kind := WitnessKind.principal, mult := 1 },
  { p := 36541, m := 1, alphaNorm := 36541, kind := WitnessKind.principal, mult := 2 },
  { p := 36551, m := 1, alphaNorm := 36551, kind := WitnessKind.principal, mult := 1 },
  { p := 36559, m := 1, alphaNorm := 36559, kind := WitnessKind.principal, mult := 1 },
  { p := 36571, m := 1, alphaNorm := 36571, kind := WitnessKind.principal, mult := 1 },
  { p := 36583, m := 1, alphaNorm := 36583, kind := WitnessKind.principal, mult := 1 },
  { p := 36587, m := 1, alphaNorm := 36587, kind := WitnessKind.principal, mult := 2 },
  { p := 36599, m := 1, alphaNorm := 36599, kind := WitnessKind.principal, mult := 1 },
  { p := 36607, m := 1, alphaNorm := 36607, kind := WitnessKind.principal, mult := 2 },
  { p := 36629, m := 1, alphaNorm := 36629, kind := WitnessKind.principal, mult := 5 },
  { p := 36643, m := 1, alphaNorm := 36643, kind := WitnessKind.principal, mult := 1 },
  { p := 36653, m := 1, alphaNorm := 36653, kind := WitnessKind.principal, mult := 2 },
  { p := 36671, m := 1, alphaNorm := 36671, kind := WitnessKind.principal, mult := 3 },
  { p := 36691, m := 1, alphaNorm := 36691, kind := WitnessKind.principal, mult := 1 },
  { p := 36739, m := 1, alphaNorm := 36739, kind := WitnessKind.principal, mult := 1 },
  { p := 36749, m := 1, alphaNorm := 36749, kind := WitnessKind.principal, mult := 1 },
  { p := 36787, m := 1, alphaNorm := 36787, kind := WitnessKind.principal, mult := 2 },
  { p := 36791, m := 1, alphaNorm := 36791, kind := WitnessKind.principal, mult := 4 },
  { p := 36793, m := 1, alphaNorm := 36793, kind := WitnessKind.principal, mult := 1 },
  { p := 36809, m := 1, alphaNorm := 36809, kind := WitnessKind.principal, mult := 1 },
  { p := 36821, m := 1, alphaNorm := 36821, kind := WitnessKind.principal, mult := 3 },
  { p := 36833, m := 1, alphaNorm := 36833, kind := WitnessKind.principal, mult := 1 },
  { p := 36877, m := 1, alphaNorm := 36877, kind := WitnessKind.principal, mult := 1 },
  { p := 36887, m := 1, alphaNorm := 36887, kind := WitnessKind.principal, mult := 1 },
  { p := 36899, m := 1, alphaNorm := 36899, kind := WitnessKind.principal, mult := 1 },
  { p := 36901, m := 1, alphaNorm := 36901, kind := WitnessKind.principal, mult := 1 },
  { p := 36913, m := 1, alphaNorm := 36913, kind := WitnessKind.principal, mult := 2 },
  { p := 36919, m := 1, alphaNorm := 36919, kind := WitnessKind.principal, mult := 1 },
  { p := 36929, m := 1, alphaNorm := 36929, kind := WitnessKind.principal, mult := 1 },
  { p := 36931, m := 1, alphaNorm := 36931, kind := WitnessKind.principal, mult := 1 },
  { p := 36943, m := 1, alphaNorm := 36943, kind := WitnessKind.principal, mult := 1 },
  { p := 36947, m := 1, alphaNorm := 36947, kind := WitnessKind.principal, mult := 1 },
  { p := 36973, m := 1, alphaNorm := 36973, kind := WitnessKind.principal, mult := 1 },
  { p := 36979, m := 1, alphaNorm := 36979, kind := WitnessKind.principal, mult := 1 },
  { p := 36997, m := 1, alphaNorm := 36997, kind := WitnessKind.principal, mult := 2 },
  { p := 37013, m := 1, alphaNorm := 37013, kind := WitnessKind.principal, mult := 1 },
  { p := 37019, m := 1, alphaNorm := 37019, kind := WitnessKind.principal, mult := 5 }
]

def witnessesChunk48 : List BDDFWitness :=
[
  { p := 37021, m := 1, alphaNorm := 37021, kind := WitnessKind.principal, mult := 1 },
  { p := 37039, m := 1, alphaNorm := 37039, kind := WitnessKind.principal, mult := 2 },
  { p := 37057, m := 1, alphaNorm := 37057, kind := WitnessKind.principal, mult := 1 },
  { p := 37117, m := 1, alphaNorm := 37117, kind := WitnessKind.principal, mult := 1 },
  { p := 37159, m := 1, alphaNorm := 37159, kind := WitnessKind.principal, mult := 1 },
  { p := 37171, m := 1, alphaNorm := 37171, kind := WitnessKind.principal, mult := 1 },
  { p := 37181, m := 1, alphaNorm := 37181, kind := WitnessKind.principal, mult := 1 },
  { p := 37189, m := 1, alphaNorm := 37189, kind := WitnessKind.principal, mult := 5 },
  { p := 37199, m := 1, alphaNorm := 37199, kind := WitnessKind.principal, mult := 2 },
  { p := 37217, m := 1, alphaNorm := 37217, kind := WitnessKind.principal, mult := 1 },
  { p := 37223, m := 1, alphaNorm := 37223, kind := WitnessKind.principal, mult := 3 },
  { p := 37253, m := 1, alphaNorm := 37253, kind := WitnessKind.principal, mult := 2 },
  { p := 37273, m := 1, alphaNorm := 37273, kind := WitnessKind.principal, mult := 3 },
  { p := 37309, m := 1, alphaNorm := 37309, kind := WitnessKind.principal, mult := 1 },
  { p := 37313, m := 1, alphaNorm := 37313, kind := WitnessKind.principal, mult := 1 },
  { p := 37321, m := 1, alphaNorm := 37321, kind := WitnessKind.principal, mult := 1 },
  { p := 37337, m := 1, alphaNorm := 37337, kind := WitnessKind.principal, mult := 2 },
  { p := 37339, m := 1, alphaNorm := 37339, kind := WitnessKind.principal, mult := 2 },
  { p := 37357, m := 1, alphaNorm := 37357, kind := WitnessKind.principal, mult := 1 },
  { p := 37363, m := 1, alphaNorm := 37363, kind := WitnessKind.principal, mult := 1 },
  { p := 37369, m := 1, alphaNorm := 37369, kind := WitnessKind.principal, mult := 3 },
  { p := 37397, m := 1, alphaNorm := 37397, kind := WitnessKind.principal, mult := 1 },
  { p := 37409, m := 1, alphaNorm := 37409, kind := WitnessKind.principal, mult := 1 },
  { p := 37423, m := 1, alphaNorm := 37423, kind := WitnessKind.principal, mult := 1 },
  { p := 37441, m := 1, alphaNorm := 37441, kind := WitnessKind.principal, mult := 2 },
  { p := 37447, m := 1, alphaNorm := 37447, kind := WitnessKind.principal, mult := 2 },
  { p := 37463, m := 1, alphaNorm := 37463, kind := WitnessKind.principal, mult := 2 },
  { p := 37501, m := 1, alphaNorm := 37501, kind := WitnessKind.principal, mult := 3 },
  { p := 37507, m := 1, alphaNorm := 37507, kind := WitnessKind.principal, mult := 3 },
  { p := 37511, m := 1, alphaNorm := 37511, kind := WitnessKind.principal, mult := 2 },
  { p := 37537, m := 1, alphaNorm := 37537, kind := WitnessKind.principal, mult := 1 },
  { p := 37549, m := 1, alphaNorm := 37549, kind := WitnessKind.principal, mult := 2 },
  { p := 37561, m := 1, alphaNorm := 37561, kind := WitnessKind.principal, mult := 1 },
  { p := 37567, m := 1, alphaNorm := 37567, kind := WitnessKind.principal, mult := 1 },
  { p := 37571, m := 1, alphaNorm := 37571, kind := WitnessKind.principal, mult := 2 },
  { p := 37579, m := 1, alphaNorm := 37579, kind := WitnessKind.principal, mult := 1 },
  { p := 37589, m := 1, alphaNorm := 37589, kind := WitnessKind.principal, mult := 2 },
  { p := 37619, m := 1, alphaNorm := 37619, kind := WitnessKind.principal, mult := 1 },
  { p := 37633, m := 1, alphaNorm := 37633, kind := WitnessKind.principal, mult := 2 },
  { p := 37643, m := 1, alphaNorm := 37643, kind := WitnessKind.principal, mult := 1 },
  { p := 37649, m := 1, alphaNorm := 37649, kind := WitnessKind.principal, mult := 1 },
  { p := 37691, m := 1, alphaNorm := 37691, kind := WitnessKind.principal, mult := 1 },
  { p := 37693, m := 1, alphaNorm := 37693, kind := WitnessKind.principal, mult := 2 },
  { p := 37699, m := 1, alphaNorm := 37699, kind := WitnessKind.principal, mult := 1 },
  { p := 37717, m := 1, alphaNorm := 37717, kind := WitnessKind.principal, mult := 1 },
  { p := 37747, m := 1, alphaNorm := 37747, kind := WitnessKind.principal, mult := 2 },
  { p := 37781, m := 1, alphaNorm := 37781, kind := WitnessKind.principal, mult := 2 },
  { p := 37783, m := 1, alphaNorm := 37783, kind := WitnessKind.principal, mult := 1 },
  { p := 37799, m := 1, alphaNorm := 37799, kind := WitnessKind.principal, mult := 1 },
  { p := 37831, m := 1, alphaNorm := 37831, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk49 : List BDDFWitness :=
[
  { p := 37847, m := 1, alphaNorm := 37847, kind := WitnessKind.principal, mult := 2 },
  { p := 37871, m := 1, alphaNorm := 37871, kind := WitnessKind.principal, mult := 1 },
  { p := 37879, m := 1, alphaNorm := 37879, kind := WitnessKind.principal, mult := 3 },
  { p := 37957, m := 1, alphaNorm := 37957, kind := WitnessKind.principal, mult := 1 },
  { p := 37963, m := 1, alphaNorm := 37963, kind := WitnessKind.principal, mult := 1 },
  { p := 37967, m := 1, alphaNorm := 37967, kind := WitnessKind.principal, mult := 3 },
  { p := 37987, m := 1, alphaNorm := 37987, kind := WitnessKind.principal, mult := 3 },
  { p := 37991, m := 1, alphaNorm := 37991, kind := WitnessKind.principal, mult := 1 },
  { p := 37993, m := 1, alphaNorm := 37993, kind := WitnessKind.principal, mult := 2 },
  { p := 38011, m := 1, alphaNorm := 38011, kind := WitnessKind.principal, mult := 2 },
  { p := 38039, m := 1, alphaNorm := 38039, kind := WitnessKind.principal, mult := 1 },
  { p := 38069, m := 1, alphaNorm := 38069, kind := WitnessKind.principal, mult := 2 },
  { p := 38113, m := 1, alphaNorm := 38113, kind := WitnessKind.principal, mult := 1 },
  { p := 38119, m := 1, alphaNorm := 38119, kind := WitnessKind.principal, mult := 1 },
  { p := 38167, m := 1, alphaNorm := 38167, kind := WitnessKind.principal, mult := 1 },
  { p := 38177, m := 1, alphaNorm := 38177, kind := WitnessKind.principal, mult := 1 },
  { p := 38197, m := 1, alphaNorm := 38197, kind := WitnessKind.principal, mult := 2 },
  { p := 38201, m := 1, alphaNorm := 38201, kind := WitnessKind.principal, mult := 2 },
  { p := 38237, m := 1, alphaNorm := 38237, kind := WitnessKind.principal, mult := 1 },
  { p := 38273, m := 1, alphaNorm := 38273, kind := WitnessKind.principal, mult := 1 },
  { p := 38287, m := 1, alphaNorm := 38287, kind := WitnessKind.principal, mult := 2 },
  { p := 38299, m := 1, alphaNorm := 38299, kind := WitnessKind.principal, mult := 1 },
  { p := 38327, m := 1, alphaNorm := 38327, kind := WitnessKind.principal, mult := 2 },
  { p := 38351, m := 1, alphaNorm := 38351, kind := WitnessKind.principal, mult := 1 },
  { p := 38371, m := 1, alphaNorm := 38371, kind := WitnessKind.principal, mult := 1 },
  { p := 38377, m := 1, alphaNorm := 38377, kind := WitnessKind.principal, mult := 1 },
  { p := 38393, m := 1, alphaNorm := 38393, kind := WitnessKind.principal, mult := 1 },
  { p := 38447, m := 1, alphaNorm := 38447, kind := WitnessKind.principal, mult := 1 },
  { p := 38449, m := 1, alphaNorm := 38449, kind := WitnessKind.principal, mult := 1 },
  { p := 38459, m := 1, alphaNorm := 38459, kind := WitnessKind.principal, mult := 1 },
  { p := 38501, m := 1, alphaNorm := 38501, kind := WitnessKind.principal, mult := 1 },
  { p := 38557, m := 1, alphaNorm := 38557, kind := WitnessKind.principal, mult := 2 },
  { p := 38561, m := 1, alphaNorm := 38561, kind := WitnessKind.principal, mult := 1 },
  { p := 38567, m := 1, alphaNorm := 38567, kind := WitnessKind.principal, mult := 1 },
  { p := 38639, m := 1, alphaNorm := 38639, kind := WitnessKind.principal, mult := 1 },
  { p := 38651, m := 1, alphaNorm := 38651, kind := WitnessKind.principal, mult := 1 },
  { p := 38669, m := 1, alphaNorm := 38669, kind := WitnessKind.principal, mult := 1 },
  { p := 38671, m := 1, alphaNorm := 38671, kind := WitnessKind.principal, mult := 2 },
  { p := 38677, m := 1, alphaNorm := 38677, kind := WitnessKind.principal, mult := 1 },
  { p := 38693, m := 1, alphaNorm := 38693, kind := WitnessKind.principal, mult := 1 },
  { p := 38707, m := 1, alphaNorm := 38707, kind := WitnessKind.principal, mult := 3 },
  { p := 38711, m := 1, alphaNorm := 38711, kind := WitnessKind.principal, mult := 2 },
  { p := 38713, m := 1, alphaNorm := 38713, kind := WitnessKind.principal, mult := 3 },
  { p := 38723, m := 1, alphaNorm := 38723, kind := WitnessKind.principal, mult := 1 },
  { p := 38747, m := 1, alphaNorm := 38747, kind := WitnessKind.principal, mult := 1 },
  { p := 38749, m := 1, alphaNorm := 38749, kind := WitnessKind.principal, mult := 2 },
  { p := 38783, m := 1, alphaNorm := 38783, kind := WitnessKind.principal, mult := 1 },
  { p := 38833, m := 1, alphaNorm := 38833, kind := WitnessKind.principal, mult := 1 },
  { p := 38851, m := 1, alphaNorm := 38851, kind := WitnessKind.principal, mult := 1 },
  { p := 38873, m := 1, alphaNorm := 38873, kind := WitnessKind.principal, mult := 3 }
]

def witnessesChunk50 : List BDDFWitness :=
[
  { p := 38891, m := 1, alphaNorm := 38891, kind := WitnessKind.principal, mult := 1 },
  { p := 38903, m := 1, alphaNorm := 38903, kind := WitnessKind.principal, mult := 1 },
  { p := 38921, m := 1, alphaNorm := 38921, kind := WitnessKind.principal, mult := 1 },
  { p := 38923, m := 1, alphaNorm := 38923, kind := WitnessKind.principal, mult := 1 },
  { p := 38933, m := 1, alphaNorm := 38933, kind := WitnessKind.principal, mult := 2 },
  { p := 38953, m := 1, alphaNorm := 38953, kind := WitnessKind.principal, mult := 1 },
  { p := 38993, m := 1, alphaNorm := 38993, kind := WitnessKind.principal, mult := 1 },
  { p := 39019, m := 1, alphaNorm := 39019, kind := WitnessKind.principal, mult := 1 },
  { p := 39023, m := 1, alphaNorm := 39023, kind := WitnessKind.principal, mult := 2 },
  { p := 39079, m := 1, alphaNorm := 39079, kind := WitnessKind.principal, mult := 1 },
  { p := 39089, m := 1, alphaNorm := 39089, kind := WitnessKind.principal, mult := 1 },
  { p := 39107, m := 1, alphaNorm := 39107, kind := WitnessKind.principal, mult := 2 },
  { p := 39119, m := 1, alphaNorm := 39119, kind := WitnessKind.principal, mult := 1 },
  { p := 39139, m := 1, alphaNorm := 39139, kind := WitnessKind.principal, mult := 2 },
  { p := 39157, m := 1, alphaNorm := 39157, kind := WitnessKind.principal, mult := 1 },
  { p := 39161, m := 1, alphaNorm := 39161, kind := WitnessKind.principal, mult := 1 },
  { p := 39181, m := 1, alphaNorm := 39181, kind := WitnessKind.principal, mult := 1 },
  { p := 39199, m := 1, alphaNorm := 39199, kind := WitnessKind.principal, mult := 1 },
  { p := 39209, m := 1, alphaNorm := 39209, kind := WitnessKind.principal, mult := 1 },
  { p := 39227, m := 1, alphaNorm := 39227, kind := WitnessKind.principal, mult := 1 },
  { p := 39239, m := 1, alphaNorm := 39239, kind := WitnessKind.principal, mult := 1 },
  { p := 39241, m := 1, alphaNorm := 39241, kind := WitnessKind.principal, mult := 1 },
  { p := 39293, m := 1, alphaNorm := 39293, kind := WitnessKind.principal, mult := 1 },
  { p := 39301, m := 1, alphaNorm := 39301, kind := WitnessKind.principal, mult := 1 },
  { p := 39317, m := 1, alphaNorm := 39317, kind := WitnessKind.principal, mult := 1 },
  { p := 39323, m := 1, alphaNorm := 39323, kind := WitnessKind.principal, mult := 1 },
  { p := 39341, m := 1, alphaNorm := 39341, kind := WitnessKind.principal, mult := 2 },
  { p := 39343, m := 1, alphaNorm := 39343, kind := WitnessKind.principal, mult := 3 },
  { p := 39359, m := 1, alphaNorm := 39359, kind := WitnessKind.principal, mult := 1 },
  { p := 39371, m := 1, alphaNorm := 39371, kind := WitnessKind.principal, mult := 1 },
  { p := 39373, m := 1, alphaNorm := 39373, kind := WitnessKind.principal, mult := 1 },
  { p := 39383, m := 1, alphaNorm := 39383, kind := WitnessKind.principal, mult := 2 },
  { p := 39397, m := 1, alphaNorm := 39397, kind := WitnessKind.principal, mult := 1 },
  { p := 39439, m := 1, alphaNorm := 39439, kind := WitnessKind.principal, mult := 3 },
  { p := 39443, m := 1, alphaNorm := 39443, kind := WitnessKind.principal, mult := 2 },
  { p := 39451, m := 1, alphaNorm := 39451, kind := WitnessKind.principal, mult := 1 },
  { p := 39461, m := 1, alphaNorm := 39461, kind := WitnessKind.principal, mult := 2 },
  { p := 39499, m := 1, alphaNorm := 39499, kind := WitnessKind.principal, mult := 1 },
  { p := 39509, m := 1, alphaNorm := 39509, kind := WitnessKind.principal, mult := 2 },
  { p := 39511, m := 1, alphaNorm := 39511, kind := WitnessKind.principal, mult := 1 },
  { p := 39521, m := 1, alphaNorm := 39521, kind := WitnessKind.principal, mult := 1 },
  { p := 39541, m := 1, alphaNorm := 39541, kind := WitnessKind.principal, mult := 2 },
  { p := 39563, m := 1, alphaNorm := 39563, kind := WitnessKind.principal, mult := 1 },
  { p := 39569, m := 1, alphaNorm := 39569, kind := WitnessKind.principal, mult := 1 },
  { p := 39581, m := 1, alphaNorm := 39581, kind := WitnessKind.principal, mult := 1 },
  { p := 39607, m := 1, alphaNorm := 39607, kind := WitnessKind.principal, mult := 1 },
  { p := 39619, m := 1, alphaNorm := 39619, kind := WitnessKind.principal, mult := 1 },
  { p := 39623, m := 1, alphaNorm := 39623, kind := WitnessKind.principal, mult := 2 },
  { p := 39631, m := 1, alphaNorm := 39631, kind := WitnessKind.principal, mult := 1 },
  { p := 39659, m := 1, alphaNorm := 39659, kind := WitnessKind.principal, mult := 3 }
]

def witnessesChunk51 : List BDDFWitness :=
[
  { p := 39667, m := 1, alphaNorm := 39667, kind := WitnessKind.principal, mult := 1 },
  { p := 39671, m := 1, alphaNorm := 39671, kind := WitnessKind.principal, mult := 1 },
  { p := 39679, m := 1, alphaNorm := 39679, kind := WitnessKind.principal, mult := 1 },
  { p := 39727, m := 1, alphaNorm := 39727, kind := WitnessKind.principal, mult := 1 },
  { p := 39769, m := 1, alphaNorm := 39769, kind := WitnessKind.principal, mult := 2 },
  { p := 39779, m := 1, alphaNorm := 39779, kind := WitnessKind.principal, mult := 1 },
  { p := 39791, m := 1, alphaNorm := 39791, kind := WitnessKind.principal, mult := 1 },
  { p := 39799, m := 1, alphaNorm := 39799, kind := WitnessKind.principal, mult := 2 },
  { p := 39821, m := 1, alphaNorm := 39821, kind := WitnessKind.principal, mult := 1 },
  { p := 39827, m := 1, alphaNorm := 39827, kind := WitnessKind.principal, mult := 2 },
  { p := 39839, m := 1, alphaNorm := 39839, kind := WitnessKind.principal, mult := 1 },
  { p := 39841, m := 1, alphaNorm := 39841, kind := WitnessKind.principal, mult := 1 },
  { p := 39857, m := 1, alphaNorm := 39857, kind := WitnessKind.principal, mult := 1 },
  { p := 39869, m := 1, alphaNorm := 39869, kind := WitnessKind.principal, mult := 2 },
  { p := 39877, m := 1, alphaNorm := 39877, kind := WitnessKind.principal, mult := 2 },
  { p := 39887, m := 1, alphaNorm := 39887, kind := WitnessKind.principal, mult := 1 },
  { p := 39901, m := 1, alphaNorm := 39901, kind := WitnessKind.principal, mult := 1 },
  { p := 39929, m := 1, alphaNorm := 39929, kind := WitnessKind.principal, mult := 1 },
  { p := 39953, m := 1, alphaNorm := 39953, kind := WitnessKind.principal, mult := 1 },
  { p := 39979, m := 1, alphaNorm := 39979, kind := WitnessKind.principal, mult := 1 },
  { p := 39983, m := 1, alphaNorm := 39983, kind := WitnessKind.principal, mult := 2 },
  { p := 39989, m := 1, alphaNorm := 39989, kind := WitnessKind.principal, mult := 1 },
  { p := 40009, m := 1, alphaNorm := 40009, kind := WitnessKind.principal, mult := 1 },
  { p := 40013, m := 1, alphaNorm := 40013, kind := WitnessKind.principal, mult := 1 },
  { p := 40031, m := 1, alphaNorm := 40031, kind := WitnessKind.principal, mult := 2 },
  { p := 40039, m := 1, alphaNorm := 40039, kind := WitnessKind.principal, mult := 1 },
  { p := 40063, m := 1, alphaNorm := 40063, kind := WitnessKind.principal, mult := 1 },
  { p := 40087, m := 1, alphaNorm := 40087, kind := WitnessKind.principal, mult := 1 },
  { p := 40093, m := 1, alphaNorm := 40093, kind := WitnessKind.principal, mult := 2 },
  { p := 40099, m := 1, alphaNorm := 40099, kind := WitnessKind.principal, mult := 1 },
  { p := 40111, m := 1, alphaNorm := 40111, kind := WitnessKind.principal, mult := 1 },
  { p := 40123, m := 1, alphaNorm := 40123, kind := WitnessKind.principal, mult := 2 },
  { p := 40127, m := 1, alphaNorm := 40127, kind := WitnessKind.principal, mult := 1 },
  { p := 40129, m := 1, alphaNorm := 40129, kind := WitnessKind.principal, mult := 1 },
  { p := 40169, m := 1, alphaNorm := 40169, kind := WitnessKind.principal, mult := 1 },
  { p := 40193, m := 1, alphaNorm := 40193, kind := WitnessKind.principal, mult := 3 },
  { p := 40237, m := 1, alphaNorm := 40237, kind := WitnessKind.principal, mult := 1 },
  { p := 40253, m := 1, alphaNorm := 40253, kind := WitnessKind.principal, mult := 1 },
  { p := 40277, m := 1, alphaNorm := 40277, kind := WitnessKind.principal, mult := 1 },
  { p := 40423, m := 1, alphaNorm := 40423, kind := WitnessKind.principal, mult := 1 },
  { p := 40427, m := 1, alphaNorm := 40427, kind := WitnessKind.principal, mult := 1 },
  { p := 40429, m := 1, alphaNorm := 40429, kind := WitnessKind.principal, mult := 2 },
  { p := 40483, m := 1, alphaNorm := 40483, kind := WitnessKind.principal, mult := 3 },
  { p := 40499, m := 1, alphaNorm := 40499, kind := WitnessKind.principal, mult := 3 },
  { p := 40507, m := 1, alphaNorm := 40507, kind := WitnessKind.principal, mult := 1 },
  { p := 40519, m := 1, alphaNorm := 40519, kind := WitnessKind.principal, mult := 2 },
  { p := 40543, m := 1, alphaNorm := 40543, kind := WitnessKind.principal, mult := 1 },
  { p := 40583, m := 1, alphaNorm := 40583, kind := WitnessKind.principal, mult := 1 },
  { p := 40609, m := 1, alphaNorm := 40609, kind := WitnessKind.principal, mult := 3 },
  { p := 40637, m := 1, alphaNorm := 40637, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk52 : List BDDFWitness :=
[
  { p := 40697, m := 1, alphaNorm := 40697, kind := WitnessKind.principal, mult := 3 },
  { p := 40739, m := 1, alphaNorm := 40739, kind := WitnessKind.principal, mult := 1 },
  { p := 40751, m := 1, alphaNorm := 40751, kind := WitnessKind.principal, mult := 2 },
  { p := 40763, m := 1, alphaNorm := 40763, kind := WitnessKind.principal, mult := 1 },
  { p := 40801, m := 1, alphaNorm := 40801, kind := WitnessKind.principal, mult := 1 },
  { p := 40813, m := 1, alphaNorm := 40813, kind := WitnessKind.principal, mult := 1 },
  { p := 40823, m := 1, alphaNorm := 40823, kind := WitnessKind.principal, mult := 1 },
  { p := 40829, m := 1, alphaNorm := 40829, kind := WitnessKind.principal, mult := 1 },
  { p := 40841, m := 1, alphaNorm := 40841, kind := WitnessKind.principal, mult := 3 },
  { p := 40847, m := 1, alphaNorm := 40847, kind := WitnessKind.principal, mult := 1 },
  { p := 40853, m := 1, alphaNorm := 40853, kind := WitnessKind.principal, mult := 1 },
  { p := 40867, m := 1, alphaNorm := 40867, kind := WitnessKind.principal, mult := 2 },
  { p := 40897, m := 1, alphaNorm := 40897, kind := WitnessKind.principal, mult := 2 },
  { p := 40903, m := 1, alphaNorm := 40903, kind := WitnessKind.principal, mult := 1 },
  { p := 40927, m := 1, alphaNorm := 40927, kind := WitnessKind.principal, mult := 1 },
  { p := 40933, m := 1, alphaNorm := 40933, kind := WitnessKind.principal, mult := 1 },
  { p := 40939, m := 1, alphaNorm := 40939, kind := WitnessKind.principal, mult := 1 },
  { p := 40949, m := 1, alphaNorm := 40949, kind := WitnessKind.principal, mult := 1 },
  { p := 40961, m := 1, alphaNorm := 40961, kind := WitnessKind.principal, mult := 1 },
  { p := 40973, m := 1, alphaNorm := 40973, kind := WitnessKind.principal, mult := 1 },
  { p := 40993, m := 1, alphaNorm := 40993, kind := WitnessKind.principal, mult := 1 },
  { p := 41011, m := 1, alphaNorm := 41011, kind := WitnessKind.principal, mult := 1 },
  { p := 41023, m := 1, alphaNorm := 41023, kind := WitnessKind.principal, mult := 2 },
  { p := 41039, m := 1, alphaNorm := 41039, kind := WitnessKind.principal, mult := 1 },
  { p := 41047, m := 1, alphaNorm := 41047, kind := WitnessKind.principal, mult := 2 },
  { p := 41051, m := 1, alphaNorm := 41051, kind := WitnessKind.principal, mult := 2 },
  { p := 41057, m := 1, alphaNorm := 41057, kind := WitnessKind.principal, mult := 1 },
  { p := 41077, m := 1, alphaNorm := 41077, kind := WitnessKind.principal, mult := 1 },
  { p := 41081, m := 1, alphaNorm := 41081, kind := WitnessKind.principal, mult := 2 },
  { p := 41113, m := 1, alphaNorm := 41113, kind := WitnessKind.principal, mult := 1 },
  { p := 41131, m := 1, alphaNorm := 41131, kind := WitnessKind.principal, mult := 4 },
  { p := 41141, m := 1, alphaNorm := 41141, kind := WitnessKind.principal, mult := 2 },
  { p := 41143, m := 1, alphaNorm := 41143, kind := WitnessKind.principal, mult := 1 },
  { p := 41149, m := 1, alphaNorm := 41149, kind := WitnessKind.principal, mult := 1 },
  { p := 41161, m := 1, alphaNorm := 41161, kind := WitnessKind.principal, mult := 1 },
  { p := 41179, m := 1, alphaNorm := 41179, kind := WitnessKind.principal, mult := 4 },
  { p := 41189, m := 1, alphaNorm := 41189, kind := WitnessKind.principal, mult := 1 },
  { p := 41203, m := 1, alphaNorm := 41203, kind := WitnessKind.principal, mult := 3 },
  { p := 41281, m := 1, alphaNorm := 41281, kind := WitnessKind.principal, mult := 1 },
  { p := 41299, m := 1, alphaNorm := 41299, kind := WitnessKind.principal, mult := 2 },
  { p := 41357, m := 1, alphaNorm := 41357, kind := WitnessKind.principal, mult := 2 },
  { p := 41381, m := 1, alphaNorm := 41381, kind := WitnessKind.principal, mult := 2 },
  { p := 41387, m := 1, alphaNorm := 41387, kind := WitnessKind.principal, mult := 2 },
  { p := 41389, m := 1, alphaNorm := 41389, kind := WitnessKind.principal, mult := 1 },
  { p := 41399, m := 1, alphaNorm := 41399, kind := WitnessKind.principal, mult := 2 },
  { p := 41443, m := 1, alphaNorm := 41443, kind := WitnessKind.principal, mult := 1 },
  { p := 41479, m := 1, alphaNorm := 41479, kind := WitnessKind.principal, mult := 2 },
  { p := 41507, m := 1, alphaNorm := 41507, kind := WitnessKind.principal, mult := 2 },
  { p := 41539, m := 1, alphaNorm := 41539, kind := WitnessKind.principal, mult := 1 },
  { p := 41597, m := 1, alphaNorm := 41597, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk53 : List BDDFWitness :=
[
  { p := 41603, m := 1, alphaNorm := 41603, kind := WitnessKind.principal, mult := 1 },
  { p := 41617, m := 1, alphaNorm := 41617, kind := WitnessKind.principal, mult := 2 },
  { p := 41627, m := 1, alphaNorm := 41627, kind := WitnessKind.principal, mult := 3 },
  { p := 41641, m := 1, alphaNorm := 41641, kind := WitnessKind.principal, mult := 1 },
  { p := 41659, m := 1, alphaNorm := 41659, kind := WitnessKind.principal, mult := 1 },
  { p := 41719, m := 1, alphaNorm := 41719, kind := WitnessKind.principal, mult := 1 },
  { p := 41737, m := 1, alphaNorm := 41737, kind := WitnessKind.principal, mult := 2 },
  { p := 41771, m := 1, alphaNorm := 41771, kind := WitnessKind.principal, mult := 2 },
  { p := 41777, m := 1, alphaNorm := 41777, kind := WitnessKind.principal, mult := 1 },
  { p := 41801, m := 1, alphaNorm := 41801, kind := WitnessKind.principal, mult := 1 },
  { p := 41809, m := 1, alphaNorm := 41809, kind := WitnessKind.principal, mult := 2 },
  { p := 41813, m := 1, alphaNorm := 41813, kind := WitnessKind.principal, mult := 2 },
  { p := 41849, m := 1, alphaNorm := 41849, kind := WitnessKind.principal, mult := 2 },
  { p := 41851, m := 1, alphaNorm := 41851, kind := WitnessKind.principal, mult := 2 },
  { p := 41897, m := 1, alphaNorm := 41897, kind := WitnessKind.principal, mult := 2 },
  { p := 41911, m := 1, alphaNorm := 41911, kind := WitnessKind.principal, mult := 4 },
  { p := 41927, m := 1, alphaNorm := 41927, kind := WitnessKind.principal, mult := 2 },
  { p := 41947, m := 1, alphaNorm := 41947, kind := WitnessKind.principal, mult := 1 },
  { p := 41957, m := 1, alphaNorm := 41957, kind := WitnessKind.principal, mult := 1 },
  { p := 41959, m := 1, alphaNorm := 41959, kind := WitnessKind.principal, mult := 1 },
  { p := 41969, m := 1, alphaNorm := 41969, kind := WitnessKind.principal, mult := 3 },
  { p := 42013, m := 1, alphaNorm := 42013, kind := WitnessKind.principal, mult := 1 },
  { p := 42023, m := 1, alphaNorm := 42023, kind := WitnessKind.principal, mult := 4 },
  { p := 42043, m := 1, alphaNorm := 42043, kind := WitnessKind.principal, mult := 1 },
  { p := 42073, m := 1, alphaNorm := 42073, kind := WitnessKind.principal, mult := 1 },
  { p := 42083, m := 1, alphaNorm := 42083, kind := WitnessKind.principal, mult := 2 },
  { p := 42157, m := 1, alphaNorm := 42157, kind := WitnessKind.principal, mult := 1 },
  { p := 42179, m := 1, alphaNorm := 42179, kind := WitnessKind.principal, mult := 3 },
  { p := 42187, m := 1, alphaNorm := 42187, kind := WitnessKind.principal, mult := 1 },
  { p := 42193, m := 1, alphaNorm := 42193, kind := WitnessKind.principal, mult := 2 },
  { p := 42197, m := 1, alphaNorm := 42197, kind := WitnessKind.principal, mult := 1 },
  { p := 42209, m := 1, alphaNorm := 42209, kind := WitnessKind.principal, mult := 2 },
  { p := 42221, m := 1, alphaNorm := 42221, kind := WitnessKind.principal, mult := 1 },
  { p := 42223, m := 1, alphaNorm := 42223, kind := WitnessKind.principal, mult := 1 },
  { p := 42227, m := 1, alphaNorm := 42227, kind := WitnessKind.principal, mult := 1 },
  { p := 42239, m := 1, alphaNorm := 42239, kind := WitnessKind.principal, mult := 2 },
  { p := 42257, m := 1, alphaNorm := 42257, kind := WitnessKind.principal, mult := 3 },
  { p := 42281, m := 1, alphaNorm := 42281, kind := WitnessKind.principal, mult := 2 },
  { p := 42283, m := 1, alphaNorm := 42283, kind := WitnessKind.principal, mult := 1 },
  { p := 42293, m := 1, alphaNorm := 42293, kind := WitnessKind.principal, mult := 1 },
  { p := 42299, m := 1, alphaNorm := 42299, kind := WitnessKind.principal, mult := 2 },
  { p := 42307, m := 1, alphaNorm := 42307, kind := WitnessKind.principal, mult := 1 },
  { p := 42323, m := 1, alphaNorm := 42323, kind := WitnessKind.principal, mult := 1 },
  { p := 42331, m := 1, alphaNorm := 42331, kind := WitnessKind.principal, mult := 1 },
  { p := 42337, m := 1, alphaNorm := 42337, kind := WitnessKind.principal, mult := 1 },
  { p := 42391, m := 1, alphaNorm := 42391, kind := WitnessKind.principal, mult := 2 },
  { p := 42397, m := 1, alphaNorm := 42397, kind := WitnessKind.principal, mult := 4 },
  { p := 42407, m := 1, alphaNorm := 42407, kind := WitnessKind.principal, mult := 1 },
  { p := 42437, m := 1, alphaNorm := 42437, kind := WitnessKind.principal, mult := 2 },
  { p := 42443, m := 1, alphaNorm := 42443, kind := WitnessKind.principal, mult := 2 }
]

def witnessesChunk54 : List BDDFWitness :=
[
  { p := 42451, m := 1, alphaNorm := 42451, kind := WitnessKind.principal, mult := 2 },
  { p := 42457, m := 1, alphaNorm := 42457, kind := WitnessKind.principal, mult := 2 },
  { p := 42461, m := 1, alphaNorm := 42461, kind := WitnessKind.principal, mult := 1 },
  { p := 42467, m := 1, alphaNorm := 42467, kind := WitnessKind.principal, mult := 2 },
  { p := 42509, m := 1, alphaNorm := 42509, kind := WitnessKind.principal, mult := 1 },
  { p := 42533, m := 1, alphaNorm := 42533, kind := WitnessKind.principal, mult := 1 },
  { p := 42557, m := 1, alphaNorm := 42557, kind := WitnessKind.principal, mult := 1 },
  { p := 42569, m := 1, alphaNorm := 42569, kind := WitnessKind.principal, mult := 1 },
  { p := 42571, m := 1, alphaNorm := 42571, kind := WitnessKind.principal, mult := 1 },
  { p := 42589, m := 1, alphaNorm := 42589, kind := WitnessKind.principal, mult := 1 },
  { p := 42611, m := 1, alphaNorm := 42611, kind := WitnessKind.principal, mult := 1 },
  { p := 42641, m := 1, alphaNorm := 42641, kind := WitnessKind.principal, mult := 2 },
  { p := 42649, m := 1, alphaNorm := 42649, kind := WitnessKind.principal, mult := 2 },
  { p := 42667, m := 1, alphaNorm := 42667, kind := WitnessKind.principal, mult := 1 },
  { p := 42683, m := 1, alphaNorm := 42683, kind := WitnessKind.principal, mult := 1 },
  { p := 42689, m := 1, alphaNorm := 42689, kind := WitnessKind.principal, mult := 1 },
  { p := 42709, m := 1, alphaNorm := 42709, kind := WitnessKind.principal, mult := 1 },
  { p := 42719, m := 1, alphaNorm := 42719, kind := WitnessKind.principal, mult := 2 },
  { p := 42727, m := 1, alphaNorm := 42727, kind := WitnessKind.principal, mult := 3 },
  { p := 42737, m := 1, alphaNorm := 42737, kind := WitnessKind.principal, mult := 1 },
  { p := 42751, m := 1, alphaNorm := 42751, kind := WitnessKind.principal, mult := 1 },
  { p := 42773, m := 1, alphaNorm := 42773, kind := WitnessKind.principal, mult := 1 },
  { p := 42787, m := 1, alphaNorm := 42787, kind := WitnessKind.principal, mult := 1 },
  { p := 42793, m := 1, alphaNorm := 42793, kind := WitnessKind.principal, mult := 1 },
  { p := 42797, m := 1, alphaNorm := 42797, kind := WitnessKind.principal, mult := 1 },
  { p := 42829, m := 1, alphaNorm := 42829, kind := WitnessKind.principal, mult := 1 },
  { p := 42853, m := 1, alphaNorm := 42853, kind := WitnessKind.principal, mult := 1 },
  { p := 42859, m := 1, alphaNorm := 42859, kind := WitnessKind.principal, mult := 1 },
  { p := 42863, m := 1, alphaNorm := 42863, kind := WitnessKind.principal, mult := 1 },
  { p := 42899, m := 1, alphaNorm := 42899, kind := WitnessKind.principal, mult := 1 },
  { p := 42901, m := 1, alphaNorm := 42901, kind := WitnessKind.principal, mult := 2 },
  { p := 42923, m := 1, alphaNorm := 42923, kind := WitnessKind.principal, mult := 1 },
  { p := 42937, m := 1, alphaNorm := 42937, kind := WitnessKind.principal, mult := 2 },
  { p := 42943, m := 1, alphaNorm := 42943, kind := WitnessKind.principal, mult := 2 },
  { p := 42953, m := 1, alphaNorm := 42953, kind := WitnessKind.principal, mult := 1 },
  { p := 43013, m := 1, alphaNorm := 43013, kind := WitnessKind.principal, mult := 3 },
  { p := 43019, m := 1, alphaNorm := 43019, kind := WitnessKind.principal, mult := 1 },
  { p := 43037, m := 1, alphaNorm := 43037, kind := WitnessKind.principal, mult := 1 },
  { p := 43051, m := 1, alphaNorm := 43051, kind := WitnessKind.principal, mult := 4 },
  { p := 43063, m := 1, alphaNorm := 43063, kind := WitnessKind.principal, mult := 1 },
  { p := 43103, m := 1, alphaNorm := 43103, kind := WitnessKind.principal, mult := 2 },
  { p := 43151, m := 1, alphaNorm := 43151, kind := WitnessKind.principal, mult := 1 },
  { p := 43177, m := 1, alphaNorm := 43177, kind := WitnessKind.principal, mult := 2 },
  { p := 43189, m := 1, alphaNorm := 43189, kind := WitnessKind.principal, mult := 2 },
  { p := 43223, m := 1, alphaNorm := 43223, kind := WitnessKind.principal, mult := 1 },
  { p := 43283, m := 1, alphaNorm := 43283, kind := WitnessKind.principal, mult := 1 },
  { p := 43321, m := 1, alphaNorm := 43321, kind := WitnessKind.principal, mult := 2 },
  { p := 43331, m := 1, alphaNorm := 43331, kind := WitnessKind.principal, mult := 2 },
  { p := 43391, m := 1, alphaNorm := 43391, kind := WitnessKind.principal, mult := 1 },
  { p := 43397, m := 1, alphaNorm := 43397, kind := WitnessKind.principal, mult := 3 }
]

def witnessesChunk55 : List BDDFWitness :=
[
  { p := 43399, m := 1, alphaNorm := 43399, kind := WitnessKind.principal, mult := 1 },
  { p := 43411, m := 1, alphaNorm := 43411, kind := WitnessKind.principal, mult := 2 },
  { p := 43487, m := 1, alphaNorm := 43487, kind := WitnessKind.principal, mult := 1 },
  { p := 43499, m := 1, alphaNorm := 43499, kind := WitnessKind.principal, mult := 2 },
  { p := 43517, m := 1, alphaNorm := 43517, kind := WitnessKind.principal, mult := 2 },
  { p := 43543, m := 1, alphaNorm := 43543, kind := WitnessKind.principal, mult := 1 },
  { p := 43573, m := 1, alphaNorm := 43573, kind := WitnessKind.principal, mult := 1 },
  { p := 43577, m := 1, alphaNorm := 43577, kind := WitnessKind.principal, mult := 3 },
  { p := 43579, m := 1, alphaNorm := 43579, kind := WitnessKind.principal, mult := 2 },
  { p := 43591, m := 1, alphaNorm := 43591, kind := WitnessKind.principal, mult := 2 },
  { p := 43607, m := 1, alphaNorm := 43607, kind := WitnessKind.principal, mult := 1 },
  { p := 43609, m := 1, alphaNorm := 43609, kind := WitnessKind.principal, mult := 2 },
  { p := 43613, m := 1, alphaNorm := 43613, kind := WitnessKind.principal, mult := 3 },
  { p := 43649, m := 1, alphaNorm := 43649, kind := WitnessKind.principal, mult := 1 },
  { p := 43651, m := 1, alphaNorm := 43651, kind := WitnessKind.principal, mult := 2 },
  { p := 43669, m := 1, alphaNorm := 43669, kind := WitnessKind.principal, mult := 2 },
  { p := 43691, m := 1, alphaNorm := 43691, kind := WitnessKind.principal, mult := 1 },
  { p := 43717, m := 1, alphaNorm := 43717, kind := WitnessKind.principal, mult := 1 },
  { p := 43721, m := 1, alphaNorm := 43721, kind := WitnessKind.principal, mult := 1 },
  { p := 43753, m := 1, alphaNorm := 43753, kind := WitnessKind.principal, mult := 1 },
  { p := 43781, m := 1, alphaNorm := 43781, kind := WitnessKind.principal, mult := 2 },
  { p := 43783, m := 1, alphaNorm := 43783, kind := WitnessKind.principal, mult := 2 },
  { p := 43787, m := 1, alphaNorm := 43787, kind := WitnessKind.principal, mult := 1 },
  { p := 43789, m := 1, alphaNorm := 43789, kind := WitnessKind.principal, mult := 1 },
  { p := 43793, m := 1, alphaNorm := 43793, kind := WitnessKind.principal, mult := 3 },
  { p := 43853, m := 1, alphaNorm := 43853, kind := WitnessKind.principal, mult := 2 },
  { p := 43867, m := 1, alphaNorm := 43867, kind := WitnessKind.principal, mult := 1 },
  { p := 43889, m := 1, alphaNorm := 43889, kind := WitnessKind.principal, mult := 1 },
  { p := 43943, m := 1, alphaNorm := 43943, kind := WitnessKind.principal, mult := 2 },
  { p := 43963, m := 1, alphaNorm := 43963, kind := WitnessKind.principal, mult := 1 },
  { p := 43973, m := 1, alphaNorm := 43973, kind := WitnessKind.principal, mult := 1 },
  { p := 43987, m := 1, alphaNorm := 43987, kind := WitnessKind.principal, mult := 1 },
  { p := 43997, m := 1, alphaNorm := 43997, kind := WitnessKind.principal, mult := 1 },
  { p := 44021, m := 1, alphaNorm := 44021, kind := WitnessKind.principal, mult := 2 },
  { p := 44029, m := 1, alphaNorm := 44029, kind := WitnessKind.principal, mult := 1 },
  { p := 44041, m := 1, alphaNorm := 44041, kind := WitnessKind.principal, mult := 1 },
  { p := 44053, m := 1, alphaNorm := 44053, kind := WitnessKind.principal, mult := 2 },
  { p := 44089, m := 1, alphaNorm := 44089, kind := WitnessKind.principal, mult := 2 },
  { p := 44101, m := 1, alphaNorm := 44101, kind := WitnessKind.principal, mult := 1 },
  { p := 44111, m := 1, alphaNorm := 44111, kind := WitnessKind.principal, mult := 1 },
  { p := 44119, m := 1, alphaNorm := 44119, kind := WitnessKind.principal, mult := 1 },
  { p := 44123, m := 1, alphaNorm := 44123, kind := WitnessKind.principal, mult := 1 },
  { p := 44129, m := 1, alphaNorm := 44129, kind := WitnessKind.principal, mult := 1 },
  { p := 44131, m := 1, alphaNorm := 44131, kind := WitnessKind.principal, mult := 1 },
  { p := 44179, m := 1, alphaNorm := 44179, kind := WitnessKind.principal, mult := 1 },
  { p := 44189, m := 1, alphaNorm := 44189, kind := WitnessKind.principal, mult := 1 },
  { p := 44201, m := 1, alphaNorm := 44201, kind := WitnessKind.principal, mult := 1 },
  { p := 44203, m := 1, alphaNorm := 44203, kind := WitnessKind.principal, mult := 2 },
  { p := 44221, m := 1, alphaNorm := 44221, kind := WitnessKind.principal, mult := 2 },
  { p := 44263, m := 1, alphaNorm := 44263, kind := WitnessKind.principal, mult := 3 }
]

def witnessesChunk56 : List BDDFWitness :=
[
  { p := 44267, m := 1, alphaNorm := 44267, kind := WitnessKind.principal, mult := 3 },
  { p := 44269, m := 1, alphaNorm := 44269, kind := WitnessKind.principal, mult := 1 },
  { p := 44281, m := 1, alphaNorm := 44281, kind := WitnessKind.principal, mult := 2 },
  { p := 44293, m := 1, alphaNorm := 44293, kind := WitnessKind.principal, mult := 1 },
  { p := 44357, m := 1, alphaNorm := 44357, kind := WitnessKind.principal, mult := 2 },
  { p := 44371, m := 1, alphaNorm := 44371, kind := WitnessKind.principal, mult := 1 },
  { p := 44381, m := 1, alphaNorm := 44381, kind := WitnessKind.principal, mult := 1 },
  { p := 44383, m := 1, alphaNorm := 44383, kind := WitnessKind.principal, mult := 2 },
  { p := 44389, m := 1, alphaNorm := 44389, kind := WitnessKind.principal, mult := 1 },
  { p := 44417, m := 1, alphaNorm := 44417, kind := WitnessKind.principal, mult := 3 },
  { p := 44497, m := 1, alphaNorm := 44497, kind := WitnessKind.principal, mult := 2 },
  { p := 44501, m := 1, alphaNorm := 44501, kind := WitnessKind.principal, mult := 1 },
  { p := 44519, m := 1, alphaNorm := 44519, kind := WitnessKind.principal, mult := 1 },
  { p := 44531, m := 1, alphaNorm := 44531, kind := WitnessKind.principal, mult := 2 },
  { p := 44533, m := 1, alphaNorm := 44533, kind := WitnessKind.principal, mult := 2 },
  { p := 44537, m := 1, alphaNorm := 44537, kind := WitnessKind.principal, mult := 1 },
  { p := 44543, m := 1, alphaNorm := 44543, kind := WitnessKind.principal, mult := 1 },
  { p := 44563, m := 1, alphaNorm := 44563, kind := WitnessKind.principal, mult := 1 },
  { p := 44579, m := 1, alphaNorm := 44579, kind := WitnessKind.principal, mult := 1 },
  { p := 44587, m := 1, alphaNorm := 44587, kind := WitnessKind.principal, mult := 2 },
  { p := 44633, m := 1, alphaNorm := 44633, kind := WitnessKind.principal, mult := 2 },
  { p := 44647, m := 1, alphaNorm := 44647, kind := WitnessKind.principal, mult := 1 },
  { p := 44651, m := 1, alphaNorm := 44651, kind := WitnessKind.principal, mult := 2 },
  { p := 44657, m := 1, alphaNorm := 44657, kind := WitnessKind.principal, mult := 1 },
  { p := 44687, m := 1, alphaNorm := 44687, kind := WitnessKind.principal, mult := 2 },
  { p := 44699, m := 1, alphaNorm := 44699, kind := WitnessKind.principal, mult := 1 },
  { p := 44711, m := 1, alphaNorm := 44711, kind := WitnessKind.principal, mult := 1 },
  { p := 44729, m := 1, alphaNorm := 44729, kind := WitnessKind.principal, mult := 2 },
  { p := 44741, m := 1, alphaNorm := 44741, kind := WitnessKind.principal, mult := 2 },
  { p := 44753, m := 1, alphaNorm := 44753, kind := WitnessKind.principal, mult := 1 },
  { p := 44771, m := 1, alphaNorm := 44771, kind := WitnessKind.principal, mult := 2 },
  { p := 44773, m := 1, alphaNorm := 44773, kind := WitnessKind.principal, mult := 3 },
  { p := 44777, m := 1, alphaNorm := 44777, kind := WitnessKind.principal, mult := 1 },
  { p := 44789, m := 1, alphaNorm := 44789, kind := WitnessKind.principal, mult := 1 },
  { p := 44797, m := 1, alphaNorm := 44797, kind := WitnessKind.principal, mult := 1 },
  { p := 44809, m := 1, alphaNorm := 44809, kind := WitnessKind.principal, mult := 2 },
  { p := 44819, m := 1, alphaNorm := 44819, kind := WitnessKind.principal, mult := 1 },
  { p := 44839, m := 1, alphaNorm := 44839, kind := WitnessKind.principal, mult := 1 },
  { p := 44843, m := 1, alphaNorm := 44843, kind := WitnessKind.principal, mult := 1 },
  { p := 44867, m := 1, alphaNorm := 44867, kind := WitnessKind.principal, mult := 1 },
  { p := 44879, m := 1, alphaNorm := 44879, kind := WitnessKind.principal, mult := 1 },
  { p := 44909, m := 1, alphaNorm := 44909, kind := WitnessKind.principal, mult := 5 },
  { p := 44927, m := 1, alphaNorm := 44927, kind := WitnessKind.principal, mult := 1 },
  { p := 44939, m := 1, alphaNorm := 44939, kind := WitnessKind.principal, mult := 3 },
  { p := 44953, m := 1, alphaNorm := 44953, kind := WitnessKind.principal, mult := 1 },
  { p := 44959, m := 1, alphaNorm := 44959, kind := WitnessKind.principal, mult := 1 },
  { p := 44963, m := 1, alphaNorm := 44963, kind := WitnessKind.principal, mult := 1 },
  { p := 44983, m := 1, alphaNorm := 44983, kind := WitnessKind.principal, mult := 1 },
  { p := 44987, m := 1, alphaNorm := 44987, kind := WitnessKind.principal, mult := 2 },
  { p := 45007, m := 1, alphaNorm := 45007, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk57 : List BDDFWitness :=
[
  { p := 45077, m := 1, alphaNorm := 45077, kind := WitnessKind.principal, mult := 2 },
  { p := 45083, m := 1, alphaNorm := 45083, kind := WitnessKind.principal, mult := 1 },
  { p := 45119, m := 1, alphaNorm := 45119, kind := WitnessKind.principal, mult := 1 },
  { p := 45121, m := 1, alphaNorm := 45121, kind := WitnessKind.principal, mult := 2 },
  { p := 45127, m := 1, alphaNorm := 45127, kind := WitnessKind.principal, mult := 1 },
  { p := 45131, m := 1, alphaNorm := 45131, kind := WitnessKind.principal, mult := 2 },
  { p := 45137, m := 1, alphaNorm := 45137, kind := WitnessKind.principal, mult := 3 },
  { p := 45139, m := 1, alphaNorm := 45139, kind := WitnessKind.principal, mult := 3 },
  { p := 45161, m := 1, alphaNorm := 45161, kind := WitnessKind.principal, mult := 3 },
  { p := 45179, m := 1, alphaNorm := 45179, kind := WitnessKind.principal, mult := 1 },
  { p := 45181, m := 1, alphaNorm := 45181, kind := WitnessKind.principal, mult := 4 },
  { p := 45191, m := 1, alphaNorm := 45191, kind := WitnessKind.principal, mult := 1 },
  { p := 45197, m := 1, alphaNorm := 45197, kind := WitnessKind.principal, mult := 1 },
  { p := 45233, m := 1, alphaNorm := 45233, kind := WitnessKind.principal, mult := 3 },
  { p := 45247, m := 1, alphaNorm := 45247, kind := WitnessKind.principal, mult := 1 },
  { p := 45259, m := 1, alphaNorm := 45259, kind := WitnessKind.principal, mult := 3 },
  { p := 45263, m := 1, alphaNorm := 45263, kind := WitnessKind.principal, mult := 2 },
  { p := 45289, m := 1, alphaNorm := 45289, kind := WitnessKind.principal, mult := 1 },
  { p := 45307, m := 1, alphaNorm := 45307, kind := WitnessKind.principal, mult := 1 },
  { p := 45317, m := 1, alphaNorm := 45317, kind := WitnessKind.principal, mult := 1 },
  { p := 45319, m := 1, alphaNorm := 45319, kind := WitnessKind.principal, mult := 2 },
  { p := 45337, m := 1, alphaNorm := 45337, kind := WitnessKind.principal, mult := 1 },
  { p := 45343, m := 1, alphaNorm := 45343, kind := WitnessKind.principal, mult := 3 },
  { p := 45361, m := 1, alphaNorm := 45361, kind := WitnessKind.principal, mult := 1 },
  { p := 45413, m := 1, alphaNorm := 45413, kind := WitnessKind.principal, mult := 2 },
  { p := 45427, m := 1, alphaNorm := 45427, kind := WitnessKind.principal, mult := 1 },
  { p := 45433, m := 1, alphaNorm := 45433, kind := WitnessKind.principal, mult := 2 },
  { p := 45439, m := 1, alphaNorm := 45439, kind := WitnessKind.principal, mult := 2 },
  { p := 45481, m := 1, alphaNorm := 45481, kind := WitnessKind.principal, mult := 1 },
  { p := 45497, m := 1, alphaNorm := 45497, kind := WitnessKind.principal, mult := 2 },
  { p := 45523, m := 1, alphaNorm := 45523, kind := WitnessKind.principal, mult := 1 },
  { p := 45533, m := 1, alphaNorm := 45533, kind := WitnessKind.principal, mult := 2 },
  { p := 45557, m := 1, alphaNorm := 45557, kind := WitnessKind.principal, mult := 1 },
  { p := 45569, m := 1, alphaNorm := 45569, kind := WitnessKind.principal, mult := 1 },
  { p := 45641, m := 1, alphaNorm := 45641, kind := WitnessKind.principal, mult := 1 },
  { p := 45659, m := 1, alphaNorm := 45659, kind := WitnessKind.principal, mult := 1 },
  { p := 45697, m := 1, alphaNorm := 45697, kind := WitnessKind.principal, mult := 2 },
  { p := 45737, m := 1, alphaNorm := 45737, kind := WitnessKind.principal, mult := 1 },
  { p := 45751, m := 1, alphaNorm := 45751, kind := WitnessKind.principal, mult := 3 },
  { p := 45757, m := 1, alphaNorm := 45757, kind := WitnessKind.principal, mult := 3 },
  { p := 45763, m := 1, alphaNorm := 45763, kind := WitnessKind.principal, mult := 1 },
  { p := 45767, m := 1, alphaNorm := 45767, kind := WitnessKind.principal, mult := 2 },
  { p := 45817, m := 1, alphaNorm := 45817, kind := WitnessKind.principal, mult := 1 },
  { p := 45827, m := 1, alphaNorm := 45827, kind := WitnessKind.principal, mult := 3 },
  { p := 45833, m := 1, alphaNorm := 45833, kind := WitnessKind.principal, mult := 2 },
  { p := 45863, m := 1, alphaNorm := 45863, kind := WitnessKind.principal, mult := 1 },
  { p := 45869, m := 1, alphaNorm := 45869, kind := WitnessKind.principal, mult := 4 },
  { p := 45887, m := 1, alphaNorm := 45887, kind := WitnessKind.principal, mult := 2 },
  { p := 45893, m := 1, alphaNorm := 45893, kind := WitnessKind.principal, mult := 2 },
  { p := 45949, m := 1, alphaNorm := 45949, kind := WitnessKind.principal, mult := 3 }
]

def witnessesChunk58 : List BDDFWitness :=
[
  { p := 45953, m := 1, alphaNorm := 45953, kind := WitnessKind.principal, mult := 1 },
  { p := 45959, m := 1, alphaNorm := 45959, kind := WitnessKind.principal, mult := 2 },
  { p := 45971, m := 1, alphaNorm := 45971, kind := WitnessKind.principal, mult := 1 },
  { p := 45979, m := 1, alphaNorm := 45979, kind := WitnessKind.principal, mult := 2 },
  { p := 45989, m := 1, alphaNorm := 45989, kind := WitnessKind.principal, mult := 1 },
  { p := 46049, m := 1, alphaNorm := 46049, kind := WitnessKind.principal, mult := 3 },
  { p := 46051, m := 1, alphaNorm := 46051, kind := WitnessKind.principal, mult := 1 },
  { p := 46061, m := 1, alphaNorm := 46061, kind := WitnessKind.principal, mult := 3 },
  { p := 46073, m := 1, alphaNorm := 46073, kind := WitnessKind.principal, mult := 1 },
  { p := 46093, m := 1, alphaNorm := 46093, kind := WitnessKind.principal, mult := 3 },
  { p := 46099, m := 1, alphaNorm := 46099, kind := WitnessKind.principal, mult := 3 },
  { p := 46133, m := 1, alphaNorm := 46133, kind := WitnessKind.principal, mult := 1 },
  { p := 46147, m := 1, alphaNorm := 46147, kind := WitnessKind.principal, mult := 1 },
  { p := 46171, m := 1, alphaNorm := 46171, kind := WitnessKind.principal, mult := 2 },
  { p := 46181, m := 1, alphaNorm := 46181, kind := WitnessKind.principal, mult := 3 },
  { p := 46199, m := 1, alphaNorm := 46199, kind := WitnessKind.principal, mult := 1 },
  { p := 46219, m := 1, alphaNorm := 46219, kind := WitnessKind.principal, mult := 2 },
  { p := 46229, m := 1, alphaNorm := 46229, kind := WitnessKind.principal, mult := 1 },
  { p := 46237, m := 1, alphaNorm := 46237, kind := WitnessKind.principal, mult := 1 },
  { p := 46261, m := 1, alphaNorm := 46261, kind := WitnessKind.principal, mult := 1 },
  { p := 46271, m := 1, alphaNorm := 46271, kind := WitnessKind.principal, mult := 1 },
  { p := 46273, m := 1, alphaNorm := 46273, kind := WitnessKind.principal, mult := 1 },
  { p := 46279, m := 1, alphaNorm := 46279, kind := WitnessKind.principal, mult := 1 },
  { p := 46301, m := 1, alphaNorm := 46301, kind := WitnessKind.principal, mult := 2 },
  { p := 46307, m := 1, alphaNorm := 46307, kind := WitnessKind.principal, mult := 3 },
  { p := 46309, m := 1, alphaNorm := 46309, kind := WitnessKind.principal, mult := 1 },
  { p := 46327, m := 1, alphaNorm := 46327, kind := WitnessKind.principal, mult := 1 },
  { p := 46337, m := 1, alphaNorm := 46337, kind := WitnessKind.principal, mult := 1 },
  { p := 46349, m := 1, alphaNorm := 46349, kind := WitnessKind.principal, mult := 2 },
  { p := 46399, m := 1, alphaNorm := 46399, kind := WitnessKind.principal, mult := 1 },
  { p := 46411, m := 1, alphaNorm := 46411, kind := WitnessKind.principal, mult := 1 },
  { p := 46439, m := 1, alphaNorm := 46439, kind := WitnessKind.principal, mult := 2 },
  { p := 46441, m := 1, alphaNorm := 46441, kind := WitnessKind.principal, mult := 2 },
  { p := 46451, m := 1, alphaNorm := 46451, kind := WitnessKind.principal, mult := 2 },
  { p := 46457, m := 1, alphaNorm := 46457, kind := WitnessKind.principal, mult := 1 },
  { p := 46477, m := 1, alphaNorm := 46477, kind := WitnessKind.principal, mult := 1 },
  { p := 46489, m := 1, alphaNorm := 46489, kind := WitnessKind.principal, mult := 1 },
  { p := 46499, m := 1, alphaNorm := 46499, kind := WitnessKind.principal, mult := 3 },
  { p := 46511, m := 1, alphaNorm := 46511, kind := WitnessKind.principal, mult := 1 },
  { p := 46559, m := 1, alphaNorm := 46559, kind := WitnessKind.principal, mult := 3 },
  { p := 46573, m := 1, alphaNorm := 46573, kind := WitnessKind.principal, mult := 1 },
  { p := 46589, m := 1, alphaNorm := 46589, kind := WitnessKind.principal, mult := 3 },
  { p := 46591, m := 1, alphaNorm := 46591, kind := WitnessKind.principal, mult := 1 },
  { p := 46601, m := 1, alphaNorm := 46601, kind := WitnessKind.principal, mult := 2 },
  { p := 46619, m := 1, alphaNorm := 46619, kind := WitnessKind.principal, mult := 1 },
  { p := 46633, m := 1, alphaNorm := 46633, kind := WitnessKind.principal, mult := 1 },
  { p := 46639, m := 1, alphaNorm := 46639, kind := WitnessKind.principal, mult := 1 },
  { p := 46663, m := 1, alphaNorm := 46663, kind := WitnessKind.principal, mult := 3 },
  { p := 46679, m := 1, alphaNorm := 46679, kind := WitnessKind.principal, mult := 2 },
  { p := 46681, m := 1, alphaNorm := 46681, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk59 : List BDDFWitness :=
[
  { p := 46691, m := 1, alphaNorm := 46691, kind := WitnessKind.principal, mult := 1 },
  { p := 46723, m := 1, alphaNorm := 46723, kind := WitnessKind.principal, mult := 2 },
  { p := 46727, m := 1, alphaNorm := 46727, kind := WitnessKind.principal, mult := 1 },
  { p := 46747, m := 1, alphaNorm := 46747, kind := WitnessKind.principal, mult := 1 },
  { p := 46751, m := 1, alphaNorm := 46751, kind := WitnessKind.principal, mult := 1 },
  { p := 46769, m := 1, alphaNorm := 46769, kind := WitnessKind.principal, mult := 2 },
  { p := 46807, m := 1, alphaNorm := 46807, kind := WitnessKind.principal, mult := 2 },
  { p := 46811, m := 1, alphaNorm := 46811, kind := WitnessKind.principal, mult := 1 },
  { p := 46817, m := 1, alphaNorm := 46817, kind := WitnessKind.principal, mult := 1 },
  { p := 46829, m := 1, alphaNorm := 46829, kind := WitnessKind.principal, mult := 1 },
  { p := 46831, m := 1, alphaNorm := 46831, kind := WitnessKind.principal, mult := 1 },
  { p := 46853, m := 1, alphaNorm := 46853, kind := WitnessKind.principal, mult := 3 },
  { p := 46867, m := 1, alphaNorm := 46867, kind := WitnessKind.principal, mult := 1 },
  { p := 46919, m := 1, alphaNorm := 46919, kind := WitnessKind.principal, mult := 1 },
  { p := 46933, m := 1, alphaNorm := 46933, kind := WitnessKind.principal, mult := 2 },
  { p := 46957, m := 1, alphaNorm := 46957, kind := WitnessKind.principal, mult := 2 },
  { p := 46997, m := 1, alphaNorm := 46997, kind := WitnessKind.principal, mult := 1 },
  { p := 47057, m := 1, alphaNorm := 47057, kind := WitnessKind.principal, mult := 1 },
  { p := 47059, m := 1, alphaNorm := 47059, kind := WitnessKind.principal, mult := 1 },
  { p := 47087, m := 1, alphaNorm := 47087, kind := WitnessKind.principal, mult := 1 },
  { p := 47093, m := 1, alphaNorm := 47093, kind := WitnessKind.principal, mult := 1 },
  { p := 47111, m := 1, alphaNorm := 47111, kind := WitnessKind.principal, mult := 2 },
  { p := 47137, m := 1, alphaNorm := 47137, kind := WitnessKind.principal, mult := 1 },
  { p := 47143, m := 1, alphaNorm := 47143, kind := WitnessKind.principal, mult := 2 },
  { p := 47147, m := 1, alphaNorm := 47147, kind := WitnessKind.principal, mult := 3 },
  { p := 47149, m := 1, alphaNorm := 47149, kind := WitnessKind.principal, mult := 1 },
  { p := 47189, m := 1, alphaNorm := 47189, kind := WitnessKind.principal, mult := 1 },
  { p := 47207, m := 1, alphaNorm := 47207, kind := WitnessKind.principal, mult := 2 },
  { p := 47237, m := 1, alphaNorm := 47237, kind := WitnessKind.principal, mult := 1 },
  { p := 47251, m := 1, alphaNorm := 47251, kind := WitnessKind.principal, mult := 2 },
  { p := 47269, m := 1, alphaNorm := 47269, kind := WitnessKind.principal, mult := 2 },
  { p := 47279, m := 1, alphaNorm := 47279, kind := WitnessKind.principal, mult := 1 },
  { p := 47297, m := 1, alphaNorm := 47297, kind := WitnessKind.principal, mult := 1 },
  { p := 47303, m := 1, alphaNorm := 47303, kind := WitnessKind.principal, mult := 2 },
  { p := 47309, m := 1, alphaNorm := 47309, kind := WitnessKind.principal, mult := 1 },
  { p := 47317, m := 1, alphaNorm := 47317, kind := WitnessKind.principal, mult := 2 },
  { p := 47351, m := 1, alphaNorm := 47351, kind := WitnessKind.principal, mult := 1 },
  { p := 47353, m := 1, alphaNorm := 47353, kind := WitnessKind.principal, mult := 2 },
  { p := 47381, m := 1, alphaNorm := 47381, kind := WitnessKind.principal, mult := 1 },
  { p := 47387, m := 1, alphaNorm := 47387, kind := WitnessKind.principal, mult := 1 },
  { p := 47407, m := 1, alphaNorm := 47407, kind := WitnessKind.principal, mult := 1 },
  { p := 47431, m := 1, alphaNorm := 47431, kind := WitnessKind.principal, mult := 1 },
  { p := 47491, m := 1, alphaNorm := 47491, kind := WitnessKind.principal, mult := 1 },
  { p := 47497, m := 1, alphaNorm := 47497, kind := WitnessKind.principal, mult := 1 },
  { p := 47501, m := 1, alphaNorm := 47501, kind := WitnessKind.principal, mult := 1 },
  { p := 47507, m := 1, alphaNorm := 47507, kind := WitnessKind.principal, mult := 1 },
  { p := 47513, m := 1, alphaNorm := 47513, kind := WitnessKind.principal, mult := 1 },
  { p := 47521, m := 1, alphaNorm := 47521, kind := WitnessKind.principal, mult := 1 },
  { p := 47527, m := 1, alphaNorm := 47527, kind := WitnessKind.principal, mult := 1 },
  { p := 47533, m := 1, alphaNorm := 47533, kind := WitnessKind.principal, mult := 3 }
]

def witnessesChunk60 : List BDDFWitness :=
[
  { p := 47543, m := 1, alphaNorm := 47543, kind := WitnessKind.principal, mult := 3 },
  { p := 47569, m := 1, alphaNorm := 47569, kind := WitnessKind.principal, mult := 2 },
  { p := 47581, m := 1, alphaNorm := 47581, kind := WitnessKind.principal, mult := 1 },
  { p := 47599, m := 1, alphaNorm := 47599, kind := WitnessKind.principal, mult := 1 },
  { p := 47609, m := 1, alphaNorm := 47609, kind := WitnessKind.principal, mult := 4 },
  { p := 47623, m := 1, alphaNorm := 47623, kind := WitnessKind.principal, mult := 2 },
  { p := 47629, m := 1, alphaNorm := 47629, kind := WitnessKind.principal, mult := 3 },
  { p := 47659, m := 1, alphaNorm := 47659, kind := WitnessKind.principal, mult := 2 },
  { p := 47681, m := 1, alphaNorm := 47681, kind := WitnessKind.principal, mult := 1 },
  { p := 47699, m := 1, alphaNorm := 47699, kind := WitnessKind.principal, mult := 1 },
  { p := 47711, m := 1, alphaNorm := 47711, kind := WitnessKind.principal, mult := 2 },
  { p := 47713, m := 1, alphaNorm := 47713, kind := WitnessKind.principal, mult := 1 },
  { p := 47737, m := 1, alphaNorm := 47737, kind := WitnessKind.principal, mult := 1 },
  { p := 47743, m := 1, alphaNorm := 47743, kind := WitnessKind.principal, mult := 1 },
  { p := 47777, m := 1, alphaNorm := 47777, kind := WitnessKind.principal, mult := 1 },
  { p := 47779, m := 1, alphaNorm := 47779, kind := WitnessKind.principal, mult := 2 },
  { p := 47797, m := 1, alphaNorm := 47797, kind := WitnessKind.principal, mult := 1 },
  { p := 47807, m := 1, alphaNorm := 47807, kind := WitnessKind.principal, mult := 2 },
  { p := 47809, m := 1, alphaNorm := 47809, kind := WitnessKind.principal, mult := 3 },
  { p := 47819, m := 1, alphaNorm := 47819, kind := WitnessKind.principal, mult := 1 },
  { p := 47837, m := 1, alphaNorm := 47837, kind := WitnessKind.principal, mult := 1 },
  { p := 47843, m := 1, alphaNorm := 47843, kind := WitnessKind.principal, mult := 2 },
  { p := 47857, m := 1, alphaNorm := 47857, kind := WitnessKind.principal, mult := 1 },
  { p := 47869, m := 1, alphaNorm := 47869, kind := WitnessKind.principal, mult := 1 },
  { p := 47903, m := 1, alphaNorm := 47903, kind := WitnessKind.principal, mult := 2 },
  { p := 47911, m := 1, alphaNorm := 47911, kind := WitnessKind.principal, mult := 2 },
  { p := 47917, m := 1, alphaNorm := 47917, kind := WitnessKind.principal, mult := 1 },
  { p := 47939, m := 1, alphaNorm := 47939, kind := WitnessKind.principal, mult := 1 },
  { p := 47963, m := 1, alphaNorm := 47963, kind := WitnessKind.principal, mult := 2 },
  { p := 47977, m := 1, alphaNorm := 47977, kind := WitnessKind.principal, mult := 3 },
  { p := 47981, m := 1, alphaNorm := 47981, kind := WitnessKind.principal, mult := 1 },
  { p := 48029, m := 1, alphaNorm := 48029, kind := WitnessKind.principal, mult := 2 },
  { p := 48073, m := 1, alphaNorm := 48073, kind := WitnessKind.principal, mult := 3 },
  { p := 48091, m := 1, alphaNorm := 48091, kind := WitnessKind.principal, mult := 2 },
  { p := 48109, m := 1, alphaNorm := 48109, kind := WitnessKind.principal, mult := 2 },
  { p := 48119, m := 1, alphaNorm := 48119, kind := WitnessKind.principal, mult := 2 },
  { p := 48121, m := 1, alphaNorm := 48121, kind := WitnessKind.principal, mult := 1 },
  { p := 48157, m := 1, alphaNorm := 48157, kind := WitnessKind.principal, mult := 4 },
  { p := 48163, m := 1, alphaNorm := 48163, kind := WitnessKind.principal, mult := 1 },
  { p := 48187, m := 1, alphaNorm := 48187, kind := WitnessKind.principal, mult := 2 },
  { p := 48197, m := 1, alphaNorm := 48197, kind := WitnessKind.principal, mult := 3 },
  { p := 48221, m := 1, alphaNorm := 48221, kind := WitnessKind.principal, mult := 1 },
  { p := 48239, m := 1, alphaNorm := 48239, kind := WitnessKind.principal, mult := 1 },
  { p := 48259, m := 1, alphaNorm := 48259, kind := WitnessKind.principal, mult := 2 },
  { p := 48271, m := 1, alphaNorm := 48271, kind := WitnessKind.principal, mult := 3 },
  { p := 48299, m := 1, alphaNorm := 48299, kind := WitnessKind.principal, mult := 1 },
  { p := 48311, m := 1, alphaNorm := 48311, kind := WitnessKind.principal, mult := 1 },
  { p := 48313, m := 1, alphaNorm := 48313, kind := WitnessKind.principal, mult := 2 },
  { p := 48337, m := 1, alphaNorm := 48337, kind := WitnessKind.principal, mult := 2 },
  { p := 48341, m := 1, alphaNorm := 48341, kind := WitnessKind.principal, mult := 2 }
]

def witnessesChunk61 : List BDDFWitness :=
[
  { p := 48397, m := 1, alphaNorm := 48397, kind := WitnessKind.principal, mult := 2 },
  { p := 48407, m := 1, alphaNorm := 48407, kind := WitnessKind.principal, mult := 1 },
  { p := 48413, m := 1, alphaNorm := 48413, kind := WitnessKind.principal, mult := 2 },
  { p := 48449, m := 1, alphaNorm := 48449, kind := WitnessKind.principal, mult := 2 },
  { p := 48473, m := 1, alphaNorm := 48473, kind := WitnessKind.principal, mult := 2 },
  { p := 48487, m := 1, alphaNorm := 48487, kind := WitnessKind.principal, mult := 1 },
  { p := 48491, m := 1, alphaNorm := 48491, kind := WitnessKind.principal, mult := 1 },
  { p := 48497, m := 1, alphaNorm := 48497, kind := WitnessKind.principal, mult := 1 },
  { p := 48539, m := 1, alphaNorm := 48539, kind := WitnessKind.principal, mult := 2 },
  { p := 48563, m := 1, alphaNorm := 48563, kind := WitnessKind.principal, mult := 2 },
  { p := 48571, m := 1, alphaNorm := 48571, kind := WitnessKind.principal, mult := 3 },
  { p := 48589, m := 1, alphaNorm := 48589, kind := WitnessKind.principal, mult := 3 },
  { p := 48611, m := 1, alphaNorm := 48611, kind := WitnessKind.principal, mult := 5 },
  { p := 48619, m := 1, alphaNorm := 48619, kind := WitnessKind.principal, mult := 2 },
  { p := 48623, m := 1, alphaNorm := 48623, kind := WitnessKind.principal, mult := 3 },
  { p := 48649, m := 1, alphaNorm := 48649, kind := WitnessKind.principal, mult := 3 },
  { p := 48661, m := 1, alphaNorm := 48661, kind := WitnessKind.principal, mult := 1 },
  { p := 48673, m := 1, alphaNorm := 48673, kind := WitnessKind.principal, mult := 1 },
  { p := 48679, m := 1, alphaNorm := 48679, kind := WitnessKind.principal, mult := 1 },
  { p := 48731, m := 1, alphaNorm := 48731, kind := WitnessKind.principal, mult := 2 },
  { p := 48733, m := 1, alphaNorm := 48733, kind := WitnessKind.principal, mult := 1 },
  { p := 48757, m := 1, alphaNorm := 48757, kind := WitnessKind.principal, mult := 1 },
  { p := 48761, m := 1, alphaNorm := 48761, kind := WitnessKind.principal, mult := 1 },
  { p := 48767, m := 1, alphaNorm := 48767, kind := WitnessKind.principal, mult := 2 },
  { p := 48779, m := 1, alphaNorm := 48779, kind := WitnessKind.principal, mult := 2 },
  { p := 48781, m := 1, alphaNorm := 48781, kind := WitnessKind.principal, mult := 1 },
  { p := 48799, m := 1, alphaNorm := 48799, kind := WitnessKind.principal, mult := 1 },
  { p := 48809, m := 1, alphaNorm := 48809, kind := WitnessKind.principal, mult := 2 },
  { p := 48823, m := 1, alphaNorm := 48823, kind := WitnessKind.principal, mult := 4 },
  { p := 48847, m := 1, alphaNorm := 48847, kind := WitnessKind.principal, mult := 1 },
  { p := 48857, m := 1, alphaNorm := 48857, kind := WitnessKind.principal, mult := 1 },
  { p := 48869, m := 1, alphaNorm := 48869, kind := WitnessKind.principal, mult := 1 },
  { p := 48871, m := 1, alphaNorm := 48871, kind := WitnessKind.principal, mult := 4 },
  { p := 48883, m := 1, alphaNorm := 48883, kind := WitnessKind.principal, mult := 2 },
  { p := 48953, m := 1, alphaNorm := 48953, kind := WitnessKind.principal, mult := 1 },
  { p := 48973, m := 1, alphaNorm := 48973, kind := WitnessKind.principal, mult := 1 },
  { p := 48991, m := 1, alphaNorm := 48991, kind := WitnessKind.principal, mult := 1 },
  { p := 49003, m := 1, alphaNorm := 49003, kind := WitnessKind.principal, mult := 1 },
  { p := 49009, m := 1, alphaNorm := 49009, kind := WitnessKind.principal, mult := 1 },
  { p := 49019, m := 1, alphaNorm := 49019, kind := WitnessKind.principal, mult := 1 },
  { p := 49031, m := 1, alphaNorm := 49031, kind := WitnessKind.principal, mult := 1 },
  { p := 49033, m := 1, alphaNorm := 49033, kind := WitnessKind.principal, mult := 2 },
  { p := 49081, m := 1, alphaNorm := 49081, kind := WitnessKind.principal, mult := 1 },
  { p := 49103, m := 1, alphaNorm := 49103, kind := WitnessKind.principal, mult := 1 },
  { p := 49109, m := 1, alphaNorm := 49109, kind := WitnessKind.principal, mult := 2 },
  { p := 49123, m := 1, alphaNorm := 49123, kind := WitnessKind.principal, mult := 1 },
  { p := 49139, m := 1, alphaNorm := 49139, kind := WitnessKind.principal, mult := 1 },
  { p := 49157, m := 1, alphaNorm := 49157, kind := WitnessKind.principal, mult := 1 },
  { p := 49177, m := 1, alphaNorm := 49177, kind := WitnessKind.principal, mult := 1 },
  { p := 49193, m := 1, alphaNorm := 49193, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk62 : List BDDFWitness :=
[
  { p := 49199, m := 1, alphaNorm := 49199, kind := WitnessKind.principal, mult := 2 },
  { p := 49207, m := 1, alphaNorm := 49207, kind := WitnessKind.principal, mult := 2 },
  { p := 49211, m := 1, alphaNorm := 49211, kind := WitnessKind.principal, mult := 1 },
  { p := 49223, m := 1, alphaNorm := 49223, kind := WitnessKind.principal, mult := 2 },
  { p := 49253, m := 1, alphaNorm := 49253, kind := WitnessKind.principal, mult := 2 },
  { p := 49331, m := 1, alphaNorm := 49331, kind := WitnessKind.principal, mult := 1 },
  { p := 49333, m := 1, alphaNorm := 49333, kind := WitnessKind.principal, mult := 1 },
  { p := 49339, m := 1, alphaNorm := 49339, kind := WitnessKind.principal, mult := 4 },
  { p := 49369, m := 1, alphaNorm := 49369, kind := WitnessKind.principal, mult := 1 },
  { p := 49393, m := 1, alphaNorm := 49393, kind := WitnessKind.principal, mult := 1 },
  { p := 49409, m := 1, alphaNorm := 49409, kind := WitnessKind.principal, mult := 1 },
  { p := 49411, m := 1, alphaNorm := 49411, kind := WitnessKind.principal, mult := 1 },
  { p := 49417, m := 1, alphaNorm := 49417, kind := WitnessKind.principal, mult := 2 },
  { p := 49429, m := 1, alphaNorm := 49429, kind := WitnessKind.principal, mult := 1 },
  { p := 49433, m := 1, alphaNorm := 49433, kind := WitnessKind.principal, mult := 1 },
  { p := 49463, m := 1, alphaNorm := 49463, kind := WitnessKind.principal, mult := 1 },
  { p := 49481, m := 1, alphaNorm := 49481, kind := WitnessKind.principal, mult := 1 },
  { p := 49499, m := 1, alphaNorm := 49499, kind := WitnessKind.principal, mult := 2 },
  { p := 49523, m := 1, alphaNorm := 49523, kind := WitnessKind.principal, mult := 1 },
  { p := 49529, m := 1, alphaNorm := 49529, kind := WitnessKind.principal, mult := 1 },
  { p := 49531, m := 1, alphaNorm := 49531, kind := WitnessKind.principal, mult := 2 },
  { p := 49537, m := 1, alphaNorm := 49537, kind := WitnessKind.principal, mult := 2 },
  { p := 49547, m := 1, alphaNorm := 49547, kind := WitnessKind.principal, mult := 3 },
  { p := 49549, m := 1, alphaNorm := 49549, kind := WitnessKind.principal, mult := 1 },
  { p := 49559, m := 1, alphaNorm := 49559, kind := WitnessKind.principal, mult := 1 },
  { p := 49613, m := 1, alphaNorm := 49613, kind := WitnessKind.principal, mult := 3 },
  { p := 49627, m := 1, alphaNorm := 49627, kind := WitnessKind.principal, mult := 2 },
  { p := 49639, m := 1, alphaNorm := 49639, kind := WitnessKind.principal, mult := 1 },
  { p := 49667, m := 1, alphaNorm := 49667, kind := WitnessKind.principal, mult := 1 },
  { p := 49669, m := 1, alphaNorm := 49669, kind := WitnessKind.principal, mult := 2 },
  { p := 49681, m := 1, alphaNorm := 49681, kind := WitnessKind.principal, mult := 1 },
  { p := 49727, m := 1, alphaNorm := 49727, kind := WitnessKind.principal, mult := 1 },
  { p := 49739, m := 1, alphaNorm := 49739, kind := WitnessKind.principal, mult := 1 },
  { p := 49741, m := 1, alphaNorm := 49741, kind := WitnessKind.principal, mult := 1 },
  { p := 49747, m := 1, alphaNorm := 49747, kind := WitnessKind.principal, mult := 2 },
  { p := 49787, m := 1, alphaNorm := 49787, kind := WitnessKind.principal, mult := 1 },
  { p := 49789, m := 1, alphaNorm := 49789, kind := WitnessKind.principal, mult := 3 },
  { p := 49801, m := 1, alphaNorm := 49801, kind := WitnessKind.principal, mult := 2 },
  { p := 49823, m := 1, alphaNorm := 49823, kind := WitnessKind.principal, mult := 2 },
  { p := 49831, m := 1, alphaNorm := 49831, kind := WitnessKind.principal, mult := 2 },
  { p := 49877, m := 1, alphaNorm := 49877, kind := WitnessKind.principal, mult := 1 },
  { p := 49919, m := 1, alphaNorm := 49919, kind := WitnessKind.principal, mult := 2 },
  { p := 49937, m := 1, alphaNorm := 49937, kind := WitnessKind.principal, mult := 3 },
  { p := 49957, m := 1, alphaNorm := 49957, kind := WitnessKind.principal, mult := 1 },
  { p := 49991, m := 1, alphaNorm := 49991, kind := WitnessKind.principal, mult := 1 },
  { p := 50033, m := 1, alphaNorm := 50033, kind := WitnessKind.principal, mult := 4 },
  { p := 50051, m := 1, alphaNorm := 50051, kind := WitnessKind.principal, mult := 3 },
  { p := 50053, m := 1, alphaNorm := 50053, kind := WitnessKind.principal, mult := 1 },
  { p := 50069, m := 1, alphaNorm := 50069, kind := WitnessKind.principal, mult := 2 },
  { p := 50087, m := 1, alphaNorm := 50087, kind := WitnessKind.principal, mult := 2 }
]

def witnessesChunk63 : List BDDFWitness :=
[
  { p := 50093, m := 1, alphaNorm := 50093, kind := WitnessKind.principal, mult := 2 },
  { p := 50101, m := 1, alphaNorm := 50101, kind := WitnessKind.principal, mult := 2 },
  { p := 50111, m := 1, alphaNorm := 50111, kind := WitnessKind.principal, mult := 1 },
  { p := 50119, m := 1, alphaNorm := 50119, kind := WitnessKind.principal, mult := 1 },
  { p := 50123, m := 1, alphaNorm := 50123, kind := WitnessKind.principal, mult := 1 },
  { p := 50129, m := 1, alphaNorm := 50129, kind := WitnessKind.principal, mult := 1 },
  { p := 50147, m := 1, alphaNorm := 50147, kind := WitnessKind.principal, mult := 1 },
  { p := 50153, m := 1, alphaNorm := 50153, kind := WitnessKind.principal, mult := 1 },
  { p := 50159, m := 1, alphaNorm := 50159, kind := WitnessKind.principal, mult := 1 },
  { p := 50177, m := 1, alphaNorm := 50177, kind := WitnessKind.principal, mult := 1 },
  { p := 50207, m := 1, alphaNorm := 50207, kind := WitnessKind.principal, mult := 1 },
  { p := 50261, m := 1, alphaNorm := 50261, kind := WitnessKind.principal, mult := 2 },
  { p := 50273, m := 1, alphaNorm := 50273, kind := WitnessKind.principal, mult := 3 },
  { p := 50329, m := 1, alphaNorm := 50329, kind := WitnessKind.principal, mult := 1 },
  { p := 50333, m := 1, alphaNorm := 50333, kind := WitnessKind.principal, mult := 2 },
  { p := 50363, m := 1, alphaNorm := 50363, kind := WitnessKind.principal, mult := 1 },
  { p := 50377, m := 1, alphaNorm := 50377, kind := WitnessKind.principal, mult := 1 },
  { p := 50383, m := 1, alphaNorm := 50383, kind := WitnessKind.principal, mult := 2 },
  { p := 50387, m := 1, alphaNorm := 50387, kind := WitnessKind.principal, mult := 1 },
  { p := 50411, m := 1, alphaNorm := 50411, kind := WitnessKind.principal, mult := 2 },
  { p := 50423, m := 1, alphaNorm := 50423, kind := WitnessKind.principal, mult := 2 },
  { p := 50441, m := 1, alphaNorm := 50441, kind := WitnessKind.principal, mult := 2 },
  { p := 50461, m := 1, alphaNorm := 50461, kind := WitnessKind.principal, mult := 3 },
  { p := 50497, m := 1, alphaNorm := 50497, kind := WitnessKind.principal, mult := 1 },
  { p := 50539, m := 1, alphaNorm := 50539, kind := WitnessKind.principal, mult := 2 },
  { p := 50551, m := 1, alphaNorm := 50551, kind := WitnessKind.principal, mult := 1 },
  { p := 50587, m := 1, alphaNorm := 50587, kind := WitnessKind.principal, mult := 2 },
  { p := 50591, m := 1, alphaNorm := 50591, kind := WitnessKind.principal, mult := 3 },
  { p := 50593, m := 1, alphaNorm := 50593, kind := WitnessKind.principal, mult := 2 },
  { p := 50599, m := 1, alphaNorm := 50599, kind := WitnessKind.principal, mult := 1 },
  { p := 50627, m := 1, alphaNorm := 50627, kind := WitnessKind.principal, mult := 1 },
  { p := 50647, m := 1, alphaNorm := 50647, kind := WitnessKind.principal, mult := 2 },
  { p := 50671, m := 1, alphaNorm := 50671, kind := WitnessKind.principal, mult := 4 },
  { p := 50683, m := 1, alphaNorm := 50683, kind := WitnessKind.principal, mult := 1 },
  { p := 50707, m := 1, alphaNorm := 50707, kind := WitnessKind.principal, mult := 1 },
  { p := 50753, m := 1, alphaNorm := 50753, kind := WitnessKind.principal, mult := 2 },
  { p := 50767, m := 1, alphaNorm := 50767, kind := WitnessKind.principal, mult := 2 },
  { p := 50773, m := 1, alphaNorm := 50773, kind := WitnessKind.principal, mult := 1 },
  { p := 50833, m := 1, alphaNorm := 50833, kind := WitnessKind.principal, mult := 3 },
  { p := 50839, m := 1, alphaNorm := 50839, kind := WitnessKind.principal, mult := 2 },
  { p := 50849, m := 1, alphaNorm := 50849, kind := WitnessKind.principal, mult := 2 },
  { p := 50857, m := 1, alphaNorm := 50857, kind := WitnessKind.principal, mult := 1 },
  { p := 50893, m := 1, alphaNorm := 50893, kind := WitnessKind.principal, mult := 3 },
  { p := 50909, m := 1, alphaNorm := 50909, kind := WitnessKind.principal, mult := 1 },
  { p := 50957, m := 1, alphaNorm := 50957, kind := WitnessKind.principal, mult := 3 },
  { p := 50971, m := 1, alphaNorm := 50971, kind := WitnessKind.principal, mult := 3 },
  { p := 50993, m := 1, alphaNorm := 50993, kind := WitnessKind.principal, mult := 2 },
  { p := 51031, m := 1, alphaNorm := 51031, kind := WitnessKind.principal, mult := 2 },
  { p := 51043, m := 1, alphaNorm := 51043, kind := WitnessKind.principal, mult := 1 },
  { p := 51061, m := 1, alphaNorm := 51061, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk64 : List BDDFWitness :=
[
  { p := 51071, m := 1, alphaNorm := 51071, kind := WitnessKind.principal, mult := 1 },
  { p := 51109, m := 1, alphaNorm := 51109, kind := WitnessKind.principal, mult := 2 },
  { p := 51133, m := 1, alphaNorm := 51133, kind := WitnessKind.principal, mult := 3 },
  { p := 51137, m := 1, alphaNorm := 51137, kind := WitnessKind.principal, mult := 1 },
  { p := 51157, m := 1, alphaNorm := 51157, kind := WitnessKind.principal, mult := 1 },
  { p := 51199, m := 1, alphaNorm := 51199, kind := WitnessKind.principal, mult := 3 },
  { p := 51239, m := 1, alphaNorm := 51239, kind := WitnessKind.principal, mult := 1 },
  { p := 51241, m := 1, alphaNorm := 51241, kind := WitnessKind.principal, mult := 1 },
  { p := 51257, m := 1, alphaNorm := 51257, kind := WitnessKind.principal, mult := 3 },
  { p := 51283, m := 1, alphaNorm := 51283, kind := WitnessKind.principal, mult := 1 },
  { p := 51307, m := 1, alphaNorm := 51307, kind := WitnessKind.principal, mult := 1 },
  { p := 51329, m := 1, alphaNorm := 51329, kind := WitnessKind.principal, mult := 1 },
  { p := 51347, m := 1, alphaNorm := 51347, kind := WitnessKind.principal, mult := 1 },
  { p := 51349, m := 1, alphaNorm := 51349, kind := WitnessKind.principal, mult := 1 },
  { p := 51361, m := 1, alphaNorm := 51361, kind := WitnessKind.principal, mult := 1 },
  { p := 51383, m := 1, alphaNorm := 51383, kind := WitnessKind.principal, mult := 1 },
  { p := 51407, m := 1, alphaNorm := 51407, kind := WitnessKind.principal, mult := 3 },
  { p := 51419, m := 1, alphaNorm := 51419, kind := WitnessKind.principal, mult := 5 },
  { p := 51427, m := 1, alphaNorm := 51427, kind := WitnessKind.principal, mult := 1 },
  { p := 51431, m := 1, alphaNorm := 51431, kind := WitnessKind.principal, mult := 3 },
  { p := 51461, m := 1, alphaNorm := 51461, kind := WitnessKind.principal, mult := 1 },
  { p := 51473, m := 1, alphaNorm := 51473, kind := WitnessKind.principal, mult := 3 },
  { p := 51481, m := 1, alphaNorm := 51481, kind := WitnessKind.principal, mult := 2 },
  { p := 51487, m := 1, alphaNorm := 51487, kind := WitnessKind.principal, mult := 1 },
  { p := 51511, m := 1, alphaNorm := 51511, kind := WitnessKind.principal, mult := 1 },
  { p := 51521, m := 1, alphaNorm := 51521, kind := WitnessKind.principal, mult := 4 },
  { p := 51539, m := 1, alphaNorm := 51539, kind := WitnessKind.principal, mult := 2 },
  { p := 51551, m := 1, alphaNorm := 51551, kind := WitnessKind.principal, mult := 1 },
  { p := 51577, m := 1, alphaNorm := 51577, kind := WitnessKind.principal, mult := 1 },
  { p := 51581, m := 1, alphaNorm := 51581, kind := WitnessKind.principal, mult := 3 },
  { p := 51593, m := 1, alphaNorm := 51593, kind := WitnessKind.principal, mult := 1 },
  { p := 51599, m := 1, alphaNorm := 51599, kind := WitnessKind.principal, mult := 1 },
  { p := 51607, m := 1, alphaNorm := 51607, kind := WitnessKind.principal, mult := 4 },
  { p := 51613, m := 1, alphaNorm := 51613, kind := WitnessKind.principal, mult := 3 },
  { p := 51631, m := 1, alphaNorm := 51631, kind := WitnessKind.principal, mult := 3 },
  { p := 51637, m := 1, alphaNorm := 51637, kind := WitnessKind.principal, mult := 2 },
  { p := 51647, m := 1, alphaNorm := 51647, kind := WitnessKind.principal, mult := 1 },
  { p := 51659, m := 1, alphaNorm := 51659, kind := WitnessKind.principal, mult := 1 },
  { p := 51673, m := 1, alphaNorm := 51673, kind := WitnessKind.principal, mult := 2 },
  { p := 51679, m := 1, alphaNorm := 51679, kind := WitnessKind.principal, mult := 4 },
  { p := 51683, m := 1, alphaNorm := 51683, kind := WitnessKind.principal, mult := 2 },
  { p := 51691, m := 1, alphaNorm := 51691, kind := WitnessKind.principal, mult := 1 },
  { p := 51713, m := 1, alphaNorm := 51713, kind := WitnessKind.principal, mult := 1 },
  { p := 51719, m := 1, alphaNorm := 51719, kind := WitnessKind.principal, mult := 2 },
  { p := 51721, m := 1, alphaNorm := 51721, kind := WitnessKind.principal, mult := 2 },
  { p := 51749, m := 1, alphaNorm := 51749, kind := WitnessKind.principal, mult := 1 },
  { p := 51787, m := 1, alphaNorm := 51787, kind := WitnessKind.principal, mult := 1 },
  { p := 51797, m := 1, alphaNorm := 51797, kind := WitnessKind.principal, mult := 1 },
  { p := 51817, m := 1, alphaNorm := 51817, kind := WitnessKind.principal, mult := 1 },
  { p := 51827, m := 1, alphaNorm := 51827, kind := WitnessKind.principal, mult := 2 }
]

def witnessesChunk65 : List BDDFWitness :=
[
  { p := 51839, m := 1, alphaNorm := 51839, kind := WitnessKind.principal, mult := 1 },
  { p := 51853, m := 1, alphaNorm := 51853, kind := WitnessKind.principal, mult := 1 },
  { p := 51859, m := 1, alphaNorm := 51859, kind := WitnessKind.principal, mult := 2 },
  { p := 51869, m := 1, alphaNorm := 51869, kind := WitnessKind.principal, mult := 2 },
  { p := 51871, m := 1, alphaNorm := 51871, kind := WitnessKind.principal, mult := 2 },
  { p := 51893, m := 1, alphaNorm := 51893, kind := WitnessKind.principal, mult := 1 },
  { p := 51899, m := 1, alphaNorm := 51899, kind := WitnessKind.principal, mult := 1 },
  { p := 51907, m := 1, alphaNorm := 51907, kind := WitnessKind.principal, mult := 1 },
  { p := 51913, m := 1, alphaNorm := 51913, kind := WitnessKind.principal, mult := 1 },
  { p := 51929, m := 1, alphaNorm := 51929, kind := WitnessKind.principal, mult := 1 },
  { p := 51941, m := 1, alphaNorm := 51941, kind := WitnessKind.principal, mult := 1 },
  { p := 51949, m := 1, alphaNorm := 51949, kind := WitnessKind.principal, mult := 1 },
  { p := 51971, m := 1, alphaNorm := 51971, kind := WitnessKind.principal, mult := 1 },
  { p := 51973, m := 1, alphaNorm := 51973, kind := WitnessKind.principal, mult := 1 },
  { p := 51977, m := 1, alphaNorm := 51977, kind := WitnessKind.principal, mult := 2 },
  { p := 52009, m := 1, alphaNorm := 52009, kind := WitnessKind.principal, mult := 1 },
  { p := 52021, m := 1, alphaNorm := 52021, kind := WitnessKind.principal, mult := 1 },
  { p := 52027, m := 1, alphaNorm := 52027, kind := WitnessKind.principal, mult := 2 },
  { p := 52057, m := 1, alphaNorm := 52057, kind := WitnessKind.principal, mult := 1 },
  { p := 52067, m := 1, alphaNorm := 52067, kind := WitnessKind.principal, mult := 1 },
  { p := 52127, m := 1, alphaNorm := 52127, kind := WitnessKind.principal, mult := 1 },
  { p := 52147, m := 1, alphaNorm := 52147, kind := WitnessKind.principal, mult := 1 },
  { p := 52153, m := 1, alphaNorm := 52153, kind := WitnessKind.principal, mult := 1 },
  { p := 52163, m := 1, alphaNorm := 52163, kind := WitnessKind.principal, mult := 1 },
  { p := 52177, m := 1, alphaNorm := 52177, kind := WitnessKind.principal, mult := 1 },
  { p := 52183, m := 1, alphaNorm := 52183, kind := WitnessKind.principal, mult := 1 },
  { p := 52201, m := 1, alphaNorm := 52201, kind := WitnessKind.principal, mult := 1 },
  { p := 52249, m := 1, alphaNorm := 52249, kind := WitnessKind.principal, mult := 1 },
  { p := 52253, m := 1, alphaNorm := 52253, kind := WitnessKind.principal, mult := 1 },
  { p := 52259, m := 1, alphaNorm := 52259, kind := WitnessKind.principal, mult := 3 },
  { p := 52379, m := 1, alphaNorm := 52379, kind := WitnessKind.principal, mult := 2 },
  { p := 52387, m := 1, alphaNorm := 52387, kind := WitnessKind.principal, mult := 1 },
  { p := 52489, m := 1, alphaNorm := 52489, kind := WitnessKind.principal, mult := 1 },
  { p := 52501, m := 1, alphaNorm := 52501, kind := WitnessKind.principal, mult := 2 },
  { p := 52511, m := 1, alphaNorm := 52511, kind := WitnessKind.principal, mult := 2 },
  { p := 52541, m := 1, alphaNorm := 52541, kind := WitnessKind.principal, mult := 2 },
  { p := 52553, m := 1, alphaNorm := 52553, kind := WitnessKind.principal, mult := 2 },
  { p := 52567, m := 1, alphaNorm := 52567, kind := WitnessKind.principal, mult := 1 },
  { p := 52571, m := 1, alphaNorm := 52571, kind := WitnessKind.principal, mult := 1 },
  { p := 52579, m := 1, alphaNorm := 52579, kind := WitnessKind.principal, mult := 1 },
  { p := 52609, m := 1, alphaNorm := 52609, kind := WitnessKind.principal, mult := 2 },
  { p := 52627, m := 1, alphaNorm := 52627, kind := WitnessKind.principal, mult := 1 },
  { p := 52631, m := 1, alphaNorm := 52631, kind := WitnessKind.principal, mult := 2 },
  { p := 52639, m := 1, alphaNorm := 52639, kind := WitnessKind.principal, mult := 2 },
  { p := 52667, m := 1, alphaNorm := 52667, kind := WitnessKind.principal, mult := 2 },
  { p := 52691, m := 1, alphaNorm := 52691, kind := WitnessKind.principal, mult := 1 },
  { p := 52697, m := 1, alphaNorm := 52697, kind := WitnessKind.principal, mult := 1 },
  { p := 52709, m := 1, alphaNorm := 52709, kind := WitnessKind.principal, mult := 1 },
  { p := 52721, m := 1, alphaNorm := 52721, kind := WitnessKind.principal, mult := 1 },
  { p := 52727, m := 1, alphaNorm := 52727, kind := WitnessKind.principal, mult := 2 }
]

def witnessesChunk66 : List BDDFWitness :=
[
  { p := 52747, m := 1, alphaNorm := 52747, kind := WitnessKind.principal, mult := 2 },
  { p := 52769, m := 1, alphaNorm := 52769, kind := WitnessKind.principal, mult := 4 },
  { p := 52807, m := 1, alphaNorm := 52807, kind := WitnessKind.principal, mult := 1 },
  { p := 52817, m := 1, alphaNorm := 52817, kind := WitnessKind.principal, mult := 3 },
  { p := 52837, m := 1, alphaNorm := 52837, kind := WitnessKind.principal, mult := 2 },
  { p := 52859, m := 1, alphaNorm := 52859, kind := WitnessKind.principal, mult := 1 },
  { p := 52861, m := 1, alphaNorm := 52861, kind := WitnessKind.principal, mult := 4 },
  { p := 52883, m := 1, alphaNorm := 52883, kind := WitnessKind.principal, mult := 2 },
  { p := 52889, m := 1, alphaNorm := 52889, kind := WitnessKind.principal, mult := 2 },
  { p := 52919, m := 1, alphaNorm := 52919, kind := WitnessKind.principal, mult := 2 },
  { p := 52957, m := 1, alphaNorm := 52957, kind := WitnessKind.principal, mult := 1 },
  { p := 52963, m := 1, alphaNorm := 52963, kind := WitnessKind.principal, mult := 2 },
  { p := 52967, m := 1, alphaNorm := 52967, kind := WitnessKind.principal, mult := 2 },
  { p := 52973, m := 1, alphaNorm := 52973, kind := WitnessKind.principal, mult := 1 },
  { p := 52999, m := 1, alphaNorm := 52999, kind := WitnessKind.principal, mult := 1 },
  { p := 53017, m := 1, alphaNorm := 53017, kind := WitnessKind.principal, mult := 2 },
  { p := 53047, m := 1, alphaNorm := 53047, kind := WitnessKind.principal, mult := 3 },
  { p := 53051, m := 1, alphaNorm := 53051, kind := WitnessKind.principal, mult := 1 },
  { p := 53069, m := 1, alphaNorm := 53069, kind := WitnessKind.principal, mult := 1 },
  { p := 53077, m := 1, alphaNorm := 53077, kind := WitnessKind.principal, mult := 1 },
  { p := 53089, m := 1, alphaNorm := 53089, kind := WitnessKind.principal, mult := 1 },
  { p := 53093, m := 1, alphaNorm := 53093, kind := WitnessKind.principal, mult := 1 },
  { p := 53101, m := 1, alphaNorm := 53101, kind := WitnessKind.principal, mult := 3 },
  { p := 53113, m := 1, alphaNorm := 53113, kind := WitnessKind.principal, mult := 2 },
  { p := 53147, m := 1, alphaNorm := 53147, kind := WitnessKind.principal, mult := 2 },
  { p := 53161, m := 1, alphaNorm := 53161, kind := WitnessKind.principal, mult := 1 },
  { p := 53173, m := 1, alphaNorm := 53173, kind := WitnessKind.principal, mult := 3 },
  { p := 53189, m := 1, alphaNorm := 53189, kind := WitnessKind.principal, mult := 2 },
  { p := 53201, m := 1, alphaNorm := 53201, kind := WitnessKind.principal, mult := 2 },
  { p := 53231, m := 1, alphaNorm := 53231, kind := WitnessKind.principal, mult := 3 },
  { p := 53239, m := 1, alphaNorm := 53239, kind := WitnessKind.principal, mult := 2 },
  { p := 53267, m := 1, alphaNorm := 53267, kind := WitnessKind.principal, mult := 2 },
  { p := 53269, m := 1, alphaNorm := 53269, kind := WitnessKind.principal, mult := 2 },
  { p := 53281, m := 1, alphaNorm := 53281, kind := WitnessKind.principal, mult := 2 },
  { p := 53299, m := 1, alphaNorm := 53299, kind := WitnessKind.principal, mult := 2 },
  { p := 53309, m := 1, alphaNorm := 53309, kind := WitnessKind.principal, mult := 3 },
  { p := 53323, m := 1, alphaNorm := 53323, kind := WitnessKind.principal, mult := 1 },
  { p := 53353, m := 1, alphaNorm := 53353, kind := WitnessKind.principal, mult := 1 },
  { p := 53359, m := 1, alphaNorm := 53359, kind := WitnessKind.principal, mult := 3 },
  { p := 53377, m := 1, alphaNorm := 53377, kind := WitnessKind.principal, mult := 2 },
  { p := 53381, m := 1, alphaNorm := 53381, kind := WitnessKind.principal, mult := 1 },
  { p := 53419, m := 1, alphaNorm := 53419, kind := WitnessKind.principal, mult := 1 },
  { p := 53437, m := 1, alphaNorm := 53437, kind := WitnessKind.principal, mult := 1 },
  { p := 53453, m := 1, alphaNorm := 53453, kind := WitnessKind.principal, mult := 1 },
  { p := 53479, m := 1, alphaNorm := 53479, kind := WitnessKind.principal, mult := 1 },
  { p := 53507, m := 1, alphaNorm := 53507, kind := WitnessKind.principal, mult := 2 },
  { p := 53527, m := 1, alphaNorm := 53527, kind := WitnessKind.principal, mult := 1 },
  { p := 53551, m := 1, alphaNorm := 53551, kind := WitnessKind.principal, mult := 2 },
  { p := 53569, m := 1, alphaNorm := 53569, kind := WitnessKind.principal, mult := 2 },
  { p := 53591, m := 1, alphaNorm := 53591, kind := WitnessKind.principal, mult := 1 }
]

def witnessesChunk67 : List BDDFWitness :=
[
  { p := 53593, m := 1, alphaNorm := 53593, kind := WitnessKind.principal, mult := 1 },
  { p := 53609, m := 1, alphaNorm := 53609, kind := WitnessKind.principal, mult := 1 },
  { p := 53611, m := 1, alphaNorm := 53611, kind := WitnessKind.principal, mult := 5 },
  { p := 53623, m := 1, alphaNorm := 53623, kind := WitnessKind.principal, mult := 1 },
  { p := 53633, m := 1, alphaNorm := 53633, kind := WitnessKind.principal, mult := 1 },
  { p := 53639, m := 1, alphaNorm := 53639, kind := WitnessKind.principal, mult := 1 },
  { p := 53657, m := 1, alphaNorm := 53657, kind := WitnessKind.principal, mult := 1 },
  { p := 53681, m := 1, alphaNorm := 53681, kind := WitnessKind.principal, mult := 1 },
  { p := 53693, m := 1, alphaNorm := 53693, kind := WitnessKind.principal, mult := 1 },
  { p := 53699, m := 1, alphaNorm := 53699, kind := WitnessKind.principal, mult := 1 },
  { p := 53717, m := 1, alphaNorm := 53717, kind := WitnessKind.principal, mult := 2 },
  { p := 53719, m := 1, alphaNorm := 53719, kind := WitnessKind.principal, mult := 2 },
  { p := 53731, m := 1, alphaNorm := 53731, kind := WitnessKind.principal, mult := 2 },
  { p := 53759, m := 1, alphaNorm := 53759, kind := WitnessKind.principal, mult := 1 },
  { p := 53777, m := 1, alphaNorm := 53777, kind := WitnessKind.principal, mult := 1 },
  { p := 53791, m := 1, alphaNorm := 53791, kind := WitnessKind.principal, mult := 2 },
  { p := 53813, m := 1, alphaNorm := 53813, kind := WitnessKind.principal, mult := 1 },
  { p := 53849, m := 1, alphaNorm := 53849, kind := WitnessKind.principal, mult := 4 },
  { p := 53861, m := 1, alphaNorm := 53861, kind := WitnessKind.principal, mult := 1 },
  { p := 53891, m := 1, alphaNorm := 53891, kind := WitnessKind.principal, mult := 2 },
  { p := 53917, m := 1, alphaNorm := 53917, kind := WitnessKind.principal, mult := 1 },
  { p := 53927, m := 1, alphaNorm := 53927, kind := WitnessKind.principal, mult := 1 },
  { p := 53939, m := 1, alphaNorm := 53939, kind := WitnessKind.principal, mult := 1 },
  { p := 53951, m := 1, alphaNorm := 53951, kind := WitnessKind.principal, mult := 2 },
  { p := 53987, m := 1, alphaNorm := 53987, kind := WitnessKind.principal, mult := 1 }
]

def witnessesT11sub : List BDDFWitness :=
  witnessesChunk0 ++ witnessesChunk1 ++ witnessesChunk2 ++ witnessesChunk3 ++ witnessesChunk4 ++ witnessesChunk5 ++ witnessesChunk6 ++ witnessesChunk7 ++ witnessesChunk8 ++ witnessesChunk9 ++ witnessesChunk10 ++ witnessesChunk11 ++ witnessesChunk12 ++ witnessesChunk13 ++ witnessesChunk14 ++ witnessesChunk15 ++ witnessesChunk16 ++ witnessesChunk17 ++ witnessesChunk18 ++ witnessesChunk19 ++ witnessesChunk20 ++ witnessesChunk21 ++ witnessesChunk22 ++ witnessesChunk23 ++ witnessesChunk24 ++ witnessesChunk25 ++ witnessesChunk26 ++ witnessesChunk27 ++ witnessesChunk28 ++ witnessesChunk29 ++ witnessesChunk30 ++ witnessesChunk31 ++ witnessesChunk32 ++ witnessesChunk33 ++ witnessesChunk34 ++ witnessesChunk35 ++ witnessesChunk36 ++ witnessesChunk37 ++ witnessesChunk38 ++ witnessesChunk39 ++ witnessesChunk40 ++ witnessesChunk41 ++ witnessesChunk42 ++ witnessesChunk43 ++ witnessesChunk44 ++ witnessesChunk45 ++ witnessesChunk46 ++ witnessesChunk47 ++ witnessesChunk48 ++ witnessesChunk49 ++ witnessesChunk50 ++ witnessesChunk51 ++ witnessesChunk52 ++ witnessesChunk53 ++ witnessesChunk54 ++ witnessesChunk55 ++ witnessesChunk56 ++ witnessesChunk57 ++ witnessesChunk58 ++ witnessesChunk59 ++ witnessesChunk60 ++ witnessesChunk61 ++ witnessesChunk62 ++ witnessesChunk63 ++ witnessesChunk64 ++ witnessesChunk65 ++ witnessesChunk66 ++ witnessesChunk67

def certT11sub : BDDFCertData :=
  { n := 21
    r1 := 1
    d := 32
    B := 4
    logDK_num := 93082083
    logDK_den := 1000000
    M := 251
    g := fun i => min (i.val + 1) (min (251 - i.val) 105)
    h_num := 1
    h_den := 4
    logTerms := 8
    witnesses := witnessesT11sub }

example : certT11sub.witnesses.length = 3375 := by decide +kernel
example : certT11sub.witnesses.all checkWitnessValid = true := by
  decide +kernel
example : 4 + certT11sub.B ≤ 11 - 3 := by decide
example : certT11sub.d = 2 ^ (certT11sub.B + 1) := by decide

theorem ceilFP_certT11sub :
    poitouCeilingUpperFPK certT11sub = 31427312 := by
  decide +kernel

theorem chunkFP0 :
    witnessesChunk0.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 14617781 := by
  decide +kernel

theorem chunkFP0' (acc : ℤ) :
    witnessesChunk0.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 14617781 := by
  rw [foldl_add_init, chunkFP0]

theorem chunkFP1 :
    witnessesChunk1.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 3033950 := by
  decide +kernel

theorem chunkFP1' (acc : ℤ) :
    witnessesChunk1.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 3033950 := by
  rw [foldl_add_init, chunkFP1]

theorem chunkFP2 :
    witnessesChunk2.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 1995389 := by
  decide +kernel

theorem chunkFP2' (acc : ℤ) :
    witnessesChunk2.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 1995389 := by
  rw [foldl_add_init, chunkFP2]

theorem chunkFP3 :
    witnessesChunk3.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 1313407 := by
  decide +kernel

theorem chunkFP3' (acc : ℤ) :
    witnessesChunk3.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 1313407 := by
  rw [foldl_add_init, chunkFP3]

theorem chunkFP4 :
    witnessesChunk4.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 876340 := by
  decide +kernel

theorem chunkFP4' (acc : ℤ) :
    witnessesChunk4.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 876340 := by
  rw [foldl_add_init, chunkFP4]

theorem chunkFP5 :
    witnessesChunk5.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 890317 := by
  decide +kernel

theorem chunkFP5' (acc : ℤ) :
    witnessesChunk5.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 890317 := by
  rw [foldl_add_init, chunkFP5]

theorem chunkFP6 :
    witnessesChunk6.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 635647 := by
  decide +kernel

theorem chunkFP6' (acc : ℤ) :
    witnessesChunk6.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 635647 := by
  rw [foldl_add_init, chunkFP6]

theorem chunkFP7 :
    witnessesChunk7.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 564633 := by
  decide +kernel

theorem chunkFP7' (acc : ℤ) :
    witnessesChunk7.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 564633 := by
  rw [foldl_add_init, chunkFP7]

theorem chunkFP8 :
    witnessesChunk8.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 542904 := by
  decide +kernel

theorem chunkFP8' (acc : ℤ) :
    witnessesChunk8.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 542904 := by
  rw [foldl_add_init, chunkFP8]

theorem chunkFP9 :
    witnessesChunk9.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 451210 := by
  decide +kernel

theorem chunkFP9' (acc : ℤ) :
    witnessesChunk9.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 451210 := by
  rw [foldl_add_init, chunkFP9]

theorem chunkFP10 :
    witnessesChunk10.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 406737 := by
  decide +kernel

theorem chunkFP10' (acc : ℤ) :
    witnessesChunk10.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 406737 := by
  rw [foldl_add_init, chunkFP10]

theorem chunkFP11 :
    witnessesChunk11.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 307304 := by
  decide +kernel

theorem chunkFP11' (acc : ℤ) :
    witnessesChunk11.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 307304 := by
  rw [foldl_add_init, chunkFP11]

theorem chunkFP12 :
    witnessesChunk12.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 354957 := by
  decide +kernel

theorem chunkFP12' (acc : ℤ) :
    witnessesChunk12.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 354957 := by
  rw [foldl_add_init, chunkFP12]

theorem chunkFP13 :
    witnessesChunk13.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 256593 := by
  decide +kernel

theorem chunkFP13' (acc : ℤ) :
    witnessesChunk13.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 256593 := by
  rw [foldl_add_init, chunkFP13]

theorem chunkFP14 :
    witnessesChunk14.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 222534 := by
  decide +kernel

theorem chunkFP14' (acc : ℤ) :
    witnessesChunk14.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 222534 := by
  rw [foldl_add_init, chunkFP14]

theorem chunkFP15 :
    witnessesChunk15.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 263103 := by
  decide +kernel

theorem chunkFP15' (acc : ℤ) :
    witnessesChunk15.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 263103 := by
  rw [foldl_add_init, chunkFP15]

theorem chunkFP16 :
    witnessesChunk16.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 243464 := by
  decide +kernel

theorem chunkFP16' (acc : ℤ) :
    witnessesChunk16.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 243464 := by
  rw [foldl_add_init, chunkFP16]

theorem chunkFP17 :
    witnessesChunk17.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 249326 := by
  decide +kernel

theorem chunkFP17' (acc : ℤ) :
    witnessesChunk17.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 249326 := by
  rw [foldl_add_init, chunkFP17]

theorem chunkFP18 :
    witnessesChunk18.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 219640 := by
  decide +kernel

theorem chunkFP18' (acc : ℤ) :
    witnessesChunk18.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 219640 := by
  rw [foldl_add_init, chunkFP18]

theorem chunkFP19 :
    witnessesChunk19.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 198441 := by
  decide +kernel

theorem chunkFP19' (acc : ℤ) :
    witnessesChunk19.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 198441 := by
  rw [foldl_add_init, chunkFP19]

theorem chunkFP20 :
    witnessesChunk20.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 197433 := by
  decide +kernel

theorem chunkFP20' (acc : ℤ) :
    witnessesChunk20.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 197433 := by
  rw [foldl_add_init, chunkFP20]

theorem chunkFP21 :
    witnessesChunk21.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 192775 := by
  decide +kernel

theorem chunkFP21' (acc : ℤ) :
    witnessesChunk21.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 192775 := by
  rw [foldl_add_init, chunkFP21]

theorem chunkFP22 :
    witnessesChunk22.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 172372 := by
  decide +kernel

theorem chunkFP22' (acc : ℤ) :
    witnessesChunk22.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 172372 := by
  rw [foldl_add_init, chunkFP22]

theorem chunkFP23 :
    witnessesChunk23.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 178621 := by
  decide +kernel

theorem chunkFP23' (acc : ℤ) :
    witnessesChunk23.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 178621 := by
  rw [foldl_add_init, chunkFP23]

theorem chunkFP24 :
    witnessesChunk24.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 168531 := by
  decide +kernel

theorem chunkFP24' (acc : ℤ) :
    witnessesChunk24.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 168531 := by
  rw [foldl_add_init, chunkFP24]

theorem chunkFP25 :
    witnessesChunk25.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 154203 := by
  decide +kernel

theorem chunkFP25' (acc : ℤ) :
    witnessesChunk25.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 154203 := by
  rw [foldl_add_init, chunkFP25]

theorem chunkFP26 :
    witnessesChunk26.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 140047 := by
  decide +kernel

theorem chunkFP26' (acc : ℤ) :
    witnessesChunk26.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 140047 := by
  rw [foldl_add_init, chunkFP26]

theorem chunkFP27 :
    witnessesChunk27.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 140442 := by
  decide +kernel

theorem chunkFP27' (acc : ℤ) :
    witnessesChunk27.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 140442 := by
  rw [foldl_add_init, chunkFP27]

theorem chunkFP28 :
    witnessesChunk28.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 144933 := by
  decide +kernel

theorem chunkFP28' (acc : ℤ) :
    witnessesChunk28.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 144933 := by
  rw [foldl_add_init, chunkFP28]

theorem chunkFP29 :
    witnessesChunk29.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 143557 := by
  decide +kernel

theorem chunkFP29' (acc : ℤ) :
    witnessesChunk29.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 143557 := by
  rw [foldl_add_init, chunkFP29]

theorem chunkFP30 :
    witnessesChunk30.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 135822 := by
  decide +kernel

theorem chunkFP30' (acc : ℤ) :
    witnessesChunk30.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 135822 := by
  rw [foldl_add_init, chunkFP30]

theorem chunkFP31 :
    witnessesChunk31.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 133571 := by
  decide +kernel

theorem chunkFP31' (acc : ℤ) :
    witnessesChunk31.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 133571 := by
  rw [foldl_add_init, chunkFP31]

theorem chunkFP32 :
    witnessesChunk32.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 120017 := by
  decide +kernel

theorem chunkFP32' (acc : ℤ) :
    witnessesChunk32.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 120017 := by
  rw [foldl_add_init, chunkFP32]

theorem chunkFP33 :
    witnessesChunk33.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 105404 := by
  decide +kernel

theorem chunkFP33' (acc : ℤ) :
    witnessesChunk33.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 105404 := by
  rw [foldl_add_init, chunkFP33]

theorem chunkFP34 :
    witnessesChunk34.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 109327 := by
  decide +kernel

theorem chunkFP34' (acc : ℤ) :
    witnessesChunk34.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 109327 := by
  rw [foldl_add_init, chunkFP34]

theorem chunkFP35 :
    witnessesChunk35.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 111614 := by
  decide +kernel

theorem chunkFP35' (acc : ℤ) :
    witnessesChunk35.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 111614 := by
  rw [foldl_add_init, chunkFP35]

theorem chunkFP36 :
    witnessesChunk36.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 119326 := by
  decide +kernel

theorem chunkFP36' (acc : ℤ) :
    witnessesChunk36.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 119326 := by
  rw [foldl_add_init, chunkFP36]

theorem chunkFP37 :
    witnessesChunk37.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 103371 := by
  decide +kernel

theorem chunkFP37' (acc : ℤ) :
    witnessesChunk37.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 103371 := by
  rw [foldl_add_init, chunkFP37]

theorem chunkFP38 :
    witnessesChunk38.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 99513 := by
  decide +kernel

theorem chunkFP38' (acc : ℤ) :
    witnessesChunk38.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 99513 := by
  rw [foldl_add_init, chunkFP38]

theorem chunkFP39 :
    witnessesChunk39.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 91565 := by
  decide +kernel

theorem chunkFP39' (acc : ℤ) :
    witnessesChunk39.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 91565 := by
  rw [foldl_add_init, chunkFP39]

theorem chunkFP40 :
    witnessesChunk40.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 114988 := by
  decide +kernel

theorem chunkFP40' (acc : ℤ) :
    witnessesChunk40.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 114988 := by
  rw [foldl_add_init, chunkFP40]

theorem chunkFP41 :
    witnessesChunk41.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 90449 := by
  decide +kernel

theorem chunkFP41' (acc : ℤ) :
    witnessesChunk41.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 90449 := by
  rw [foldl_add_init, chunkFP41]

theorem chunkFP42 :
    witnessesChunk42.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 89318 := by
  decide +kernel

theorem chunkFP42' (acc : ℤ) :
    witnessesChunk42.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 89318 := by
  rw [foldl_add_init, chunkFP42]

theorem chunkFP43 :
    witnessesChunk43.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 92886 := by
  decide +kernel

theorem chunkFP43' (acc : ℤ) :
    witnessesChunk43.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 92886 := by
  rw [foldl_add_init, chunkFP43]

theorem chunkFP44 :
    witnessesChunk44.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 101889 := by
  decide +kernel

theorem chunkFP44' (acc : ℤ) :
    witnessesChunk44.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 101889 := by
  rw [foldl_add_init, chunkFP44]

theorem chunkFP45 :
    witnessesChunk45.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 89918 := by
  decide +kernel

theorem chunkFP45' (acc : ℤ) :
    witnessesChunk45.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 89918 := by
  rw [foldl_add_init, chunkFP45]

theorem chunkFP46 :
    witnessesChunk46.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 83537 := by
  decide +kernel

theorem chunkFP46' (acc : ℤ) :
    witnessesChunk46.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 83537 := by
  rw [foldl_add_init, chunkFP46]

theorem chunkFP47 :
    witnessesChunk47.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 82584 := by
  decide +kernel

theorem chunkFP47' (acc : ℤ) :
    witnessesChunk47.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 82584 := by
  rw [foldl_add_init, chunkFP47]

theorem chunkFP48 :
    witnessesChunk48.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 82041 := by
  decide +kernel

theorem chunkFP48' (acc : ℤ) :
    witnessesChunk48.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 82041 := by
  rw [foldl_add_init, chunkFP48]

theorem chunkFP49 :
    witnessesChunk49.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 74174 := by
  decide +kernel

theorem chunkFP49' (acc : ℤ) :
    witnessesChunk49.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 74174 := by
  rw [foldl_add_init, chunkFP49]

theorem chunkFP50 :
    witnessesChunk50.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 65624 := by
  decide +kernel

theorem chunkFP50' (acc : ℤ) :
    witnessesChunk50.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 65624 := by
  rw [foldl_add_init, chunkFP50]

theorem chunkFP51 :
    witnessesChunk51.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 66325 := by
  decide +kernel

theorem chunkFP51' (acc : ℤ) :
    witnessesChunk51.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 66325 := by
  rw [foldl_add_init, chunkFP51]

theorem chunkFP52 :
    witnessesChunk52.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 72381 := by
  decide +kernel

theorem chunkFP52' (acc : ℤ) :
    witnessesChunk52.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 72381 := by
  rw [foldl_add_init, chunkFP52]

theorem chunkFP53 :
    witnessesChunk53.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 78191 := by
  decide +kernel

theorem chunkFP53' (acc : ℤ) :
    witnessesChunk53.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 78191 := by
  rw [foldl_add_init, chunkFP53]

theorem chunkFP54 :
    witnessesChunk54.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 65943 := by
  decide +kernel

theorem chunkFP54' (acc : ℤ) :
    witnessesChunk54.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 65943 := by
  rw [foldl_add_init, chunkFP54]

theorem chunkFP55 :
    witnessesChunk55.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 66374 := by
  decide +kernel

theorem chunkFP55' (acc : ℤ) :
    witnessesChunk55.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 66374 := by
  rw [foldl_add_init, chunkFP55]

theorem chunkFP56 :
    witnessesChunk56.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 66966 := by
  decide +kernel

theorem chunkFP56' (acc : ℤ) :
    witnessesChunk56.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 66966 := by
  rw [foldl_add_init, chunkFP56]

theorem chunkFP57 :
    witnessesChunk57.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 77841 := by
  decide +kernel

theorem chunkFP57' (acc : ℤ) :
    witnessesChunk57.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 77841 := by
  rw [foldl_add_init, chunkFP57]

theorem chunkFP58 :
    witnessesChunk58.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 68085 := by
  decide +kernel

theorem chunkFP58' (acc : ℤ) :
    witnessesChunk58.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 68085 := by
  rw [foldl_add_init, chunkFP58]

theorem chunkFP59 :
    witnessesChunk59.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 57061 := by
  decide +kernel

theorem chunkFP59' (acc : ℤ) :
    witnessesChunk59.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 57061 := by
  rw [foldl_add_init, chunkFP59]

theorem chunkFP60 :
    witnessesChunk60.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 72446 := by
  decide +kernel

theorem chunkFP60' (acc : ℤ) :
    witnessesChunk60.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 72446 := by
  rw [foldl_add_init, chunkFP60]

theorem chunkFP61 :
    witnessesChunk61.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 65709 := by
  decide +kernel

theorem chunkFP61' (acc : ℤ) :
    witnessesChunk61.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 65709 := by
  rw [foldl_add_init, chunkFP61]

theorem chunkFP62 :
    witnessesChunk62.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 65388 := by
  decide +kernel

theorem chunkFP62' (acc : ℤ) :
    witnessesChunk62.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 65388 := by
  rw [foldl_add_init, chunkFP62]

theorem chunkFP63 :
    witnessesChunk63.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 65817 := by
  decide +kernel

theorem chunkFP63' (acc : ℤ) :
    witnessesChunk63.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 65817 := by
  rw [foldl_add_init, chunkFP63]

theorem chunkFP64 :
    witnessesChunk64.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 68527 := by
  decide +kernel

theorem chunkFP64' (acc : ℤ) :
    witnessesChunk64.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 68527 := by
  rw [foldl_add_init, chunkFP64]

theorem chunkFP65 :
    witnessesChunk65.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 50293 := by
  decide +kernel

theorem chunkFP65' (acc : ℤ) :
    witnessesChunk65.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 50293 := by
  rw [foldl_add_init, chunkFP65]

theorem chunkFP66 :
    witnessesChunk66.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 67281 := by
  decide +kernel

theorem chunkFP66' (acc : ℤ) :
    witnessesChunk66.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 67281 := by
  rw [foldl_add_init, chunkFP66]

theorem chunkFP67 :
    witnessesChunk67.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 27788 := by
  decide +kernel

theorem chunkFP67' (acc : ℤ) :
    witnessesChunk67.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + 27788 := by
  rw [foldl_add_init, chunkFP67]

theorem weightFP_certT11sub :
    certWeightLowerFPK certT11sub = 32475945 := by
  unfold certWeightLowerFPK
  show witnessesT11sub.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = 32475945
  unfold witnessesT11sub
  simp only [List.foldl_append, chunkFP0', chunkFP1', chunkFP2', chunkFP3', chunkFP4', chunkFP5', chunkFP6', chunkFP7', chunkFP8', chunkFP9', chunkFP10', chunkFP11', chunkFP12', chunkFP13', chunkFP14', chunkFP15', chunkFP16', chunkFP17', chunkFP18', chunkFP19', chunkFP20', chunkFP21', chunkFP22', chunkFP23', chunkFP24', chunkFP25', chunkFP26', chunkFP27', chunkFP28', chunkFP29', chunkFP30', chunkFP31', chunkFP32', chunkFP33', chunkFP34', chunkFP35', chunkFP36', chunkFP37', chunkFP38', chunkFP39', chunkFP40', chunkFP41', chunkFP42', chunkFP43', chunkFP44', chunkFP45', chunkFP46', chunkFP47', chunkFP48', chunkFP49', chunkFP50', chunkFP51', chunkFP52', chunkFP53', chunkFP54', chunkFP55', chunkFP56', chunkFP57', chunkFP58', chunkFP59', chunkFP60', chunkFP61', chunkFP62', chunkFP63', chunkFP64', chunkFP65', chunkFP66', chunkFP67']
  norm_num

theorem check_certT11sub : checkBDDFMargin certT11sub = true := by
  unfold checkBDDFMargin
  simp only [Bool.and_eq_true, decide_eq_true_eq]
  refine ⟨⟨⟨?_, ?_⟩, ?_⟩, ?_⟩
  · decide +kernel
  · decide +kernel
  · decide +kernel
  · rw [ceilFP_certT11sub, weightFP_certT11sub]
    norm_num

theorem margin_certT11sub :
    poitouCeilingUpper certT11sub < certWeightLower certT11sub :=
  checkBDDFMargin_spec certT11sub check_certT11sub

theorem delta_le_4_of_linkage_t11sub (K : Type*) [Field K]
    [NumberField K] (deltaClass : ℕ) (ClS : Type*) [AddCommGroup ClS]
    (OK : Type*) [CommRing OK]
    (Sfin : Finset ℕ) (classOf : Ideal OK → ClS)
    (Hknown : AddSubgroup ClS) (fAnalytic : ℝ → ℝ)
    (absNorm : Ideal OK → ℕ)
    (twoRank : ℕ) (discK : ℤ)
    (P A poleIntegral : ℝ)
    (elemAb2 : Type → Prop)
    (splits : Type → Ideal OK → Prop)
    (link : PoitouLinkage K 4 certT11sub deltaClass ClS OK Sfin
      classOf Hknown fAnalytic absNorm twoRank discK
      P A poleIntegral elemAb2 splits) :
    deltaClass ≤ 4 :=
  delta_class_le_of_linkage K 4 certT11sub deltaClass ClS OK
    Sfin classOf Hknown fAnalytic absNorm twoRank discK
    P A poleIntegral elemAb2 splits link check_certT11sub

theorem budget_t11sub (K : Type*) [Field K]
    [NumberField K] (deltaClass : ℕ) (ClS : Type*) [AddCommGroup ClS]
    (OK : Type*) [CommRing OK]
    (Sfin : Finset ℕ) (classOf : Ideal OK → ClS)
    (Hknown : AddSubgroup ClS) (fAnalytic : ℝ → ℝ)
    (absNorm : Ideal OK → ℕ)
    (twoRank : ℕ) (discK : ℤ)
    (P A poleIntegral : ℝ)
    (elemAb2 : Type → Prop)
    (splits : Type → Ideal OK → Prop)
    (link : PoitouLinkage K 4 certT11sub deltaClass ClS OK Sfin
      classOf Hknown fAnalytic absNorm twoRank discK
      P A poleIntegral elemAb2 splits) :
    4 + deltaClass ≤ 11 - 3 :=
  Lane116Poitou.budget_of_linkage K 4 certT11sub deltaClass ClS OK
    Sfin classOf Hknown fAnalytic absNorm twoRank discK
    P A poleIntegral elemAb2 splits link check_certT11sub 4 11
    (by decide)

end LaneNextDeltaT11

#print axioms PoitouBDDF.checkBDDFMargin_spec
#print axioms LaneNextDeltaT11.check_certT11sub
#print axioms LaneNextDeltaT11.margin_certT11sub
#print axioms LaneNextDeltaT11.delta_le_4_of_linkage_t11sub
#print axioms LaneNextDeltaT11.budget_t11sub
