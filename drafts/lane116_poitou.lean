-- lane114_poitou.lean -- self-contained check copy of
-- drafts/PoitouLinkage.lean (head d1b629d) with the defaults105
-- import fix applied (3 lines: SetIntegral->Bochner.Basic,
-- NumberField.Embeddings->NumberField.InfinitePlace.Basic,
-- NumberField.nrRealPlaces->NumberField.InfinitePlace.nrRealPlaces).
-- drafts/PoitouBDDFCert.lean is inlined verbatim below (imports
-- unioned/deduped) because the GHA heavy slot does not prebuild
-- drafts/PoitouBDDFCert.olean, so `import drafts.PoitouBDDFCert`
-- cannot resolve on a fresh checkout. Originals untouched.
-- Statement-only Tier 1; delta_paid=0 poitou_owed=1 grh=1.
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

/-- Poitou-BDDF upper ceiling over Q:
    log|D_K| + poleTerm + archUpper. -/
def poitouCeilingUpper (cert : BDDFCertData) : ℚ :=
  cert.logDKUpper
    + poleTerm cert.M cert.g cert.stepH cert.d
    + archUpper cert.M cert.g cert.stepH cert.n cert.r1

/-- Decidable check that a witness satisfies norm equations and positivity. -/
def checkWitnessValid (w : BDDFWitness) : Bool :=
  decide (2 ≤ w.p ∧ 1 ≤ w.m ∧ 1 ≤ w.mult) &&
    match w.kind with
    | WitnessKind.principal => decide (w.alphaNorm = w.p)
    | WitnessKind.sPaired qN => decide (2 ≤ qN ∧ w.alphaNorm * qN = w.p)

/-- Master kernel-friendly Bool checker for the Poitou-BDDF certificate.
    Proves W_cert > ceiling purely over Q via kernel reduction. -/
def checkBDDFMargin (cert : BDDFCertData) : Bool :=
  decide (0 < cert.M ∧ 0 < R0 cert.M cert.g ∧ 0 < cert.d ∧
          0 < cert.h_num ∧ 0 < cert.h_den ∧ 0 < cert.logDK_den ∧
          1 ≤ cert.logTerms)
    && cert.witnesses.all checkWitnessValid
    && decide (poitouCeilingUpper cert < certWeightLower cert)

theorem checkBDDFMargin_spec (cert : BDDFCertData)
    (hC : checkBDDFMargin cert = true) :
    poitouCeilingUpper cert < certWeightLower cert := by
  unfold checkBDDFMargin at hC
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hC
  exact hC.2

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
      log|D_K| - n (gamma + log 4pi) - 1
        + archIntegralOf fAnalytic cert.n cert.r1
        + 4 * poleIntegral / d
      with gamma = Real.eulerMascheroniConstant and
      pi = Real.pi written out (swarm131). Matching this
      shape against the M1 candidate is owed step 10; the
      terms themselves are no longer free parameters. -/
  aPin : A = Real.log |(discK : ℝ)| -
      (cert.n : ℝ) * (Real.eulerMascheroniConstant +
        Real.log (4 * Real.pi)) - 1 +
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
