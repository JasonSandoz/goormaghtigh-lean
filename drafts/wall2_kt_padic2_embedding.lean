/-
  Wall 2: Concrete field embedding `K_t ↪ PadicAlgCl 2`, exact `2`-adic norms
  and total ramification, and `v_π` polynomial-evaluation valuation bridge
  for ALL `t ≥ 2` (`namespace Wall2KtPadic2Embedding`).

  Standalone pure-Mathlib Lean 4 (zero `OAI` imports, zero `drafts.*` imports,
  zero `sorry`, zero `native_decide`, zero `axiom`, standard axioms only).

  ## What is proved here
  1. Unconditional irreducibility of
       `g_{2t}(X) = X^{2t-1} + 4 * ∑_{i=0}^{2t-2} X^i`
     over `ℤ` and `ℚ`, and the concrete degree-`(2t - 1)` number field
     `Kt t = AdjoinRoot (gPolyRat t)` with `zRoot t`, `geomKt t`, `d0Kt t`
     (mirrored verbatim from `Wall2GPolyIrreducible`).
  2. Concrete field embedding `embedKtPadic2 t ht : Kt t →+* PadicAlgCl 2`
     for ALL `t ≥ 2`, sending `zRoot t ↦ zPadic2 t ht` (a chosen root of
     `gPolyRat t` in the algebraic closure `PadicAlgCl 2` of `ℚ_[2]`), with
     injectivity and explicit formulas on `zRoot t`, `geomKt t`, `d0Kt t`.
  3. Exact `2`-adic norms & total ramification in `PadicAlgCl 2` for ALL `t ≥ 2`:
     - `‖zPadic2 t ht‖ < 1`, `‖∑_{i=0}^{2t-2} (zPadic2 t ht)^i‖ = 1`
     - `‖zPadic2 t ht‖ ^ (2*t - 1) = 1/4`, `‖zPadic2 t ht‖ = 2^(-2/(2*t - 1))`
     - `piPadic2 t ht := 2 / (zPadic2 t ht)^(t - 1)`
     - `‖piPadic2 t ht‖ ^ (2*t - 1) = 1/2`, `‖piPadic2 t ht‖ = 2^(-1/(2*t - 1))`
     - `‖zPadic2 t ht‖ = ‖piPadic2 t ht‖^2`, `‖(2 : PadicAlgCl 2)‖ = ‖piPadic2 t ht‖^(2*t - 1)`
     - `‖embedKtPadic2 t ht (d0Kt t)‖ = 1`.
  4. Polynomial evaluation compatibility (`List ℤ`, `List ℚ`, `List ℕ`) and
     exact mirror of `v2Nat` / `vpiGe` from `Wall2Grh0BetaTables` /
     `Wall2T12T19BetaTables` (note argument order `vpiGe M n cs thresh` with
     modulus `M = 2^e` first and degree `n = 2*t - 1` second), with mod-`2^e` /
     `ZMod (2^e)` soundness:
       if `k ≤ e * (2*t - 1)` and `vpiGe (2^e) (2*t - 1) cs k = true`, then
       `‖evalPolyNat (zPadic2 t ht) cs‖ ≤ ‖piPadic2 t ht‖ ^ k`
     (and the corresponding `List ℤ` wrapper `norm_evalPolyPadic2_le_of_vpiGe`).

  ## Honesty / status note
  - `R1.H2` remains **OPEN**.
  - `PadicAlgCl 2` is the algebraic closure of `ℚ_[2]` (ultrametric,
    algebraically closed, `NormedField`, `CharZero`, extending `ℚ_[2]`; its
    metric completion is `ℂ_[2]`).
  - This file proves the concrete `K_t ↪ PadicAlgCl 2` field embedding, exact
    `2`-adic norm / total ramification formulas, and polynomial-evaluation /
    `v_π` valuation compatibility for ALL `t ≥ 2`.
  - It does NOT resolve `R1.H2` (matching exported `ambientGeneratorCoeffs` to
    `K_t⟮S, 2⟯`, Hensel lifting in the complete field `ℂ_[2]` / `ℚ_[2](z)`,
    removing `GRH = 1` on `t ∈ {12,14,15,16,17,18}`, and tying to the Coleman /
    Mordell-Weil step remain external).
-/

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Field.ZMod
import Mathlib.Algebra.Polynomial.BigOperators
import Mathlib.Algebra.Polynomial.Degree.Lemmas
import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Algebra.Polynomial.FieldDivision
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Data.Finset.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.LinearAlgebra.Dimension.Finrank
import Mathlib.NumberTheory.Padics.Complex
import Mathlib.RingTheory.AdjoinRoot
import Mathlib.RingTheory.Polynomial.Basic
import Mathlib.RingTheory.Polynomial.GaussLemma
import Mathlib.RingTheory.UniqueFactorizationDomain.Basic
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

namespace Wall2KtPadic2Embedding

open scoped BigOperators
open Polynomial

/-! ### 1. Defining polynomial `gPoly`, irreducibility, and `Kt` (from `Wall2GPolyIrreducible`) -/

/-- The Wall-2 defining polynomial `g_{2t}(X) = X^{2t-1} + 4 ∑_{i=0}^{2t-2} X^i ∈ ℤ[X]`. -/
noncomputable def gPoly (t : ℕ) : Polynomial ℤ :=
  X ^ (2 * t - 1) + 4 * ∑ i ∈ Finset.range (2 * t - 1), X ^ i

/-- Explicit piecewise formula for the coefficients of `gPoly t`. -/
theorem gPoly_coeff (t : ℕ) (i : ℕ) :
    (gPoly t).coeff i =
      if i = 2 * t - 1 then 1
      else if i < 2 * t - 1 then 4
      else 0 := by
  unfold gPoly
  rw [coeff_add, coeff_X_pow]
  have h4 : (4 : Polynomial ℤ) = C 4 := (map_ofNat C 4).symm
  rw [h4, coeff_C_mul, finsetSum_coeff]
  have hsum : ∑ j ∈ Finset.range (2 * t - 1), (X ^ j : Polynomial ℤ).coeff i =
      if i < 2 * t - 1 then 1 else 0 := by
    simp only [coeff_X_pow]
    by_cases hi : i < 2 * t - 1
    · rw [ite_eq_left hi, Finset.sum_eq_single i]
      · simp
      · intro j _ hj; simp [hj.symm]
      · intro h; exact (h (Finset.mem_range.mpr hi)).elim
    · rw [ite_eq_right hi]
      apply Finset.sum_eq_zero
      intro j hj
      have hjlt : j < 2 * t - 1 := Finset.mem_range.mp hj
      simp [show i ≠ j by omega]
  rw [hsum]
  by_cases h1 : i = 2 * t - 1
  · subst h1; simp
  · by_cases h2 : i < 2 * t - 1
    · simp [h1, h2]
    · simp [h1, h2]

theorem gPoly_coeff_top (t : ℕ) : (gPoly t).coeff (2 * t - 1) = 1 := by
  simp [gPoly_coeff]

theorem gPoly_coeff_lt (t : ℕ) {i : ℕ} (hi : i < 2 * t - 1) : (gPoly t).coeff i = 4 := by
  simp [gPoly_coeff, hi, show i ≠ 2 * t - 1 by omega]

theorem gPoly_coeff_gt (t : ℕ) {i : ℕ} (hi : 2 * t - 1 < i) : (gPoly t).coeff i = 0 := by
  simp [gPoly_coeff, show i ≠ 2 * t - 1 by omega, show ¬ i < 2 * t - 1 by omega]

theorem gPoly_coeff_zero (t : ℕ) (ht : 2 ≤ t) : (gPoly t).coeff 0 = 4 :=
  gPoly_coeff_lt t (by omega)

theorem gPoly_natDegree (t : ℕ) (ht : 2 ≤ t) : (gPoly t).natDegree = 2 * t - 1 := by
  let _ := ht
  apply Polynomial.natDegree_eq_of_le_of_coeff_ne_zero
  · rw [Polynomial.natDegree_le_iff_coeff_eq_zero]
    intro i hi
    exact gPoly_coeff_gt t hi
  · rw [gPoly_coeff_top]
    norm_num

theorem gPoly_monic (t : ℕ) (ht : 2 ≤ t) : (gPoly t).Monic := by
  rw [Polynomial.Monic, Polynomial.leadingCoeff, gPoly_natDegree t ht, gPoly_coeff_top]

private theorem monic_eq_X_pow_of_dvd_X_pow {K : Type*} [Field K] {p : Polynomial K} {n : ℕ}
    (hp : p.Monic) (hdvd : p ∣ X ^ n) :
    p = X ^ p.natDegree := by
  obtain ⟨k, _, hassoc⟩ := (dvd_prime_pow Polynomial.prime_X n).mp hdvd
  have heq : p = X ^ k :=
    Polynomial.eq_of_monic_of_associated hp (Polynomial.monic_X_pow k) hassoc
  have hk : p.natDegree = k := by
    rw [heq, Polynomial.natDegree_X_pow]
  rw [hk]
  exact heq

private theorem two_dvd_coeff_of_map_zmod2_eq_X_pow {f : Polynomial ℤ} {d i : ℕ}
    (hmap : f.map (Int.castRingHom (ZMod 2)) = X ^ d) (hi : i < d) :
    (2 : ℤ) ∣ f.coeff i := by
  have hc := congrArg (fun p => p.coeff i) hmap
  rw [Polynomial.coeff_map, Polynomial.coeff_X_pow, ite_eq_right (by omega)] at hc
  exact (ZMod.intCast_zmod_eq_zero_iff_dvd (f.coeff i) 2).mp hc

private theorem not_four_dvd_of_mul_eq_four_of_even {a b : ℤ}
    (hmul : a * b = 4) (ha : (2 : ℤ) ∣ a) (hb : (2 : ℤ) ∣ b) :
    ¬ (4 : ℤ) ∣ b := by
  rcases ha with ⟨a', rfl⟩
  rcases hb with ⟨b', rfl⟩
  intro h4
  rcases h4 with ⟨c, hc⟩
  have hab : a' * b' = 1 := by linarith
  have hb'_eq : b' = 2 * c := by omega
  have h2dvd1 : (2 : ℤ) ∣ 1 := ⟨a' * c, by rw [hb'_eq] at hab; linarith⟩
  norm_num at h2dvd1

private theorem gPoly_no_monic_factor (t : ℕ) (ht : 2 ≤ t)
    {f h : Polynomial ℤ} (hf_mon : f.Monic) (hh_mon : h.Monic)
    (hmul : f * h = gPoly t) (hf_pos : 0 < f.natDegree) (hh_pos : 0 < h.natDegree)
    (hle : f.natDegree < h.natDegree) : False := by
  have hsum_deg : f.natDegree + h.natDegree = 2 * t - 1 := by
    rw [← Polynomial.natDegree_mul hf_mon.ne_zero hh_mon.ne_zero, hmul, gPoly_natDegree t ht]
  let φ : ℤ →+* ZMod 2 := Int.castRingHom (ZMod 2)
  have h4_zero : (4 : Polynomial ℤ).map φ = 0 := by
    have hφ4 : φ 4 = 0 := by
      change ((4 : ℤ) : ZMod 2) = 0
      decide
    rw [← map_ofNat (C : ℤ →+* Polynomial ℤ) 4, Polynomial.map_C, hφ4, map_zero]
  have hmap_g : (gPoly t).map φ = X ^ (2 * t - 1) := by
    unfold gPoly
    rw [Polynomial.map_add, Polynomial.map_pow, Polynomial.map_X,
      Polynomial.map_mul, h4_zero, zero_mul, add_zero]
  have hmap_mul : f.map φ * h.map φ = X ^ (2 * t - 1) := by
    rw [← Polynomial.map_mul, hmul, hmap_g]
  have hf_map_mon : (f.map φ).Monic := hf_mon.map φ
  have hh_map_mon : (h.map φ).Monic := hh_mon.map φ
  have hf_map_eq : f.map φ = X ^ f.natDegree := by
    have h1 := monic_eq_X_pow_of_dvd_X_pow hf_map_mon ⟨h.map φ, hmap_mul.symm⟩
    rwa [hf_mon.natDegree_map] at h1
  have hh_map_eq : h.map φ = X ^ h.natDegree := by
    have h1 := monic_eq_X_pow_of_dvd_X_pow hh_map_mon ⟨f.map φ, by rw [mul_comm]; exact hmap_mul.symm⟩
    rwa [hh_mon.natDegree_map] at h1
  have hf_even : ∀ i < f.natDegree, (2 : ℤ) ∣ f.coeff i :=
    fun i hi => two_dvd_coeff_of_map_zmod2_eq_X_pow hf_map_eq hi
  have hh_even : ∀ j < h.natDegree, (2 : ℤ) ∣ h.coeff j :=
    fun j hj => two_dvd_coeff_of_map_zmod2_eq_X_pow hh_map_eq hj
  have hconst_mul : f.coeff 0 * h.coeff 0 = 4 := by
    have hc := congrArg (fun p => p.coeff 0) hmul
    rw [Polynomial.coeff_mul,
      Finset.Nat.sum_antidiagonal_eq_sum_range_succ (fun i j => f.coeff i * h.coeff j)] at hc
    simpa [gPoly_coeff_zero t ht] using hc
  have hnot4_h0 : ¬ (4 : ℤ) ∣ h.coeff 0 :=
    not_four_dvd_of_mul_eq_four_of_even hconst_mul (hf_even 0 hf_pos) (hh_even 0 hh_pos)
  set d := f.natDegree
  have hcoeff_d : (f * h).coeff d = 4 := by
    rw [hmul, gPoly_coeff_lt t (by omega)]
  have hexpand : (f * h).coeff d =
      (∑ i ∈ Finset.range d, f.coeff i * h.coeff (d - i)) + f.coeff d * h.coeff 0 := by
    rw [Polynomial.coeff_mul,
      Finset.Nat.sum_antidiagonal_eq_sum_range_succ (fun i j => f.coeff i * h.coeff j),
      Finset.sum_range_succ, Nat.sub_self]
  have hsum_dvd4 : (4 : ℤ) ∣ ∑ i ∈ Finset.range d, f.coeff i * h.coeff (d - i) := by
    apply Finset.dvd_sum
    intro i hi
    have hi_lt : i < d := Finset.mem_range.mp hi
    rcases hf_even i hi_lt with ⟨a, ha⟩
    rcases hh_even (d - i) (by omega) with ⟨b, hb⟩
    refine ⟨a * b, ?_⟩
    rw [ha, hb]
    ring
  have hfd : f.coeff d = 1 := hf_mon.leadingCoeff
  rw [hexpand, hfd, one_mul] at hcoeff_d
  have h4_h0 : (4 : ℤ) ∣ h.coeff 0 := by
    have h4_rhs : (4 : ℤ) ∣ (∑ i ∈ Finset.range d, f.coeff i * h.coeff (d - i)) + h.coeff 0 := by
      rw [hcoeff_d]
    exact (dvd_add_right hsum_dvd4).mp h4_rhs
  exact hnot4_h0 h4_h0

/-- `gPoly t` is irreducible over `ℤ` for ALL `t ≥ 2`. -/
theorem gPoly_irreducible_int (t : ℕ) (ht : 2 ≤ t) : Irreducible (gPoly t) := by
  have hg_mon : (gPoly t).Monic := gPoly_monic t ht
  have hg_deg : (gPoly t).natDegree = 2 * t - 1 := gPoly_natDegree t ht
  refine ⟨?_, ?_⟩
  · intro hu
    have h0 := Polynomial.natDegree_eq_zero_of_isUnit hu
    omega
  · intro f h hmul
    by_contra hcon
    push Not at hcon
    obtain ⟨hf_nu, hh_nu⟩ := hcon
    have hlead_mul : f.leadingCoeff * h.leadingCoeff = 1 := by
      have h1 := congrArg Polynomial.leadingCoeff hmul
      rw [hg_mon.leadingCoeff, Polynomial.leadingCoeff_mul] at h1
      exact h1.symm
    have hcf_unit : IsUnit f.leadingCoeff :=
      ⟨⟨f.leadingCoeff, h.leadingCoeff, hlead_mul, by rwa [mul_comm]⟩, rfl⟩
    have hch_unit : IsUnit h.leadingCoeff :=
      ⟨⟨h.leadingCoeff, f.leadingCoeff, by rwa [mul_comm], hlead_mul⟩, rfl⟩
    have hcf_sign : f.leadingCoeff = 1 ∨ f.leadingCoeff = -1 :=
      Int.isUnit_iff.mp hcf_unit
    have hf_ne : f ≠ 0 := by
      intro hf0; rw [hf0, zero_mul] at hmul; exact hg_mon.ne_zero hmul
    have hh_ne : h ≠ 0 := by
      intro hh0; rw [hh0, mul_zero] at hmul; exact hg_mon.ne_zero hmul
    have hdeg_sum : f.natDegree + h.natDegree = 2 * t - 1 := by
      rw [← Polynomial.natDegree_mul hf_ne hh_ne, ← hmul, hg_deg]
    have hf_pos : 0 < f.natDegree := by
      by_contra h0
      push Not at h0
      have hd0 : f.natDegree = 0 := by omega
      have hfeq : f = C f.leadingCoeff := by
        rw [Polynomial.leadingCoeff, hd0]
        exact Polynomial.eq_C_of_natDegree_eq_zero hd0
      rw [hfeq] at hf_nu
      exact hf_nu (hcf_unit.map C)
    have hh_pos : 0 < h.natDegree := by
      by_contra h0
      push Not at h0
      have hd0 : h.natDegree = 0 := by omega
      have hheq : h = C h.leadingCoeff := by
        rw [Polynomial.leadingCoeff, hd0]
        exact Polynomial.eq_C_of_natDegree_eq_zero hd0
      rw [hheq] at hh_nu
      exact hh_nu (hch_unit.map C)
    have ⟨f', h', hf'_mon, hh'_mon, hmul', hf'_deg, hh'_deg⟩ :
        ∃ f' h' : Polynomial ℤ, f'.Monic ∧ h'.Monic ∧ f' * h' = gPoly t ∧
          f'.natDegree = f.natDegree ∧ h'.natDegree = h.natDegree := by
      rcases hcf_sign with hf1 | hfn1
      · refine ⟨f, h, hf1, ?_, hmul.symm, rfl, rfl⟩
        rw [hf1, one_mul] at hlead_mul
        exact hlead_mul
      · refine ⟨-f, -h, ?_, ?_, ?_, Polynomial.natDegree_neg f, Polynomial.natDegree_neg h⟩
        · rw [Polynomial.Monic, Polynomial.leadingCoeff_neg, hfn1]; norm_num
        · rw [hfn1] at hlead_mul
          rw [Polynomial.Monic, Polynomial.leadingCoeff_neg, show h.leadingCoeff = -1 by linarith]
          norm_num
        · rw [neg_mul_neg, hmul]
    have hdeg_sum' : f'.natDegree + h'.natDegree = 2 * t - 1 := by
      rw [hf'_deg, hh'_deg]; exact hdeg_sum
    have hne : f'.natDegree ≠ h'.natDegree := by omega
    rcases lt_or_gt_of_ne hne with hlt | hgt
    · exact gPoly_no_monic_factor t ht hf'_mon hh'_mon hmul'
        (hf'_deg ▸ hf_pos) (hh'_deg ▸ hh_pos) hlt
    · exact gPoly_no_monic_factor t ht hh'_mon hf'_mon (by rw [mul_comm]; exact hmul')
        (hh'_deg ▸ hh_pos) (hf'_deg ▸ hf_pos) hgt

/-- `gPoly t` mapped into `ℚ[X]`. -/
noncomputable abbrev gPolyRat (t : ℕ) : Polynomial ℚ :=
  (gPoly t).map (Int.castRingHom ℚ)

theorem gPolyRat_monic (t : ℕ) (ht : 2 ≤ t) : (gPolyRat t).Monic :=
  (gPoly_monic t ht).map _

theorem gPolyRat_natDegree (t : ℕ) (ht : 2 ≤ t) : (gPolyRat t).natDegree = 2 * t - 1 := by
  rw [gPolyRat, (gPoly_monic t ht).natDegree_map, gPoly_natDegree t ht]

/-- `gPoly t` is irreducible over `ℚ` for ALL `t ≥ 2` (by Gauss's lemma). -/
theorem gPoly_irreducible_rat (t : ℕ) (ht : 2 ≤ t) : Irreducible (gPolyRat t) :=
  (Polynomial.IsPrimitive.Int.irreducible_iff_irreducible_map_cast
    (gPoly_monic t ht).isPrimitive).mp (gPoly_irreducible_int t ht)

/-- The concrete degree-`(2t - 1)` number field `K_t = ℚ[X] / (g_{2t}(X))`. -/
abbrev Kt (t : ℕ) := AdjoinRoot (gPolyRat t)

/-- `gPolyRat t` is irreducible as a `Fact` whenever `Fact (2 ≤ t)`. -/
instance instFactIrreducibleGPolyRat (t : ℕ) [ht : Fact (2 ≤ t)] :
    Fact (Irreducible (gPolyRat t)) :=
  ⟨gPoly_irreducible_rat t ht.out⟩

/-- `Kt t` is a field for every `t ≥ 2`. -/
@[instance_reducible]
noncomputable def fieldKt (t : ℕ) (ht : 2 ≤ t) : Field (Kt t) := by
  letI : Fact (2 ≤ t) := ⟨ht⟩
  exact inferInstance

/-- `[K_t : ℚ] = 2t - 1` for every `t ≥ 2`. -/
theorem kt_finrank (t : ℕ) (ht : 2 ≤ t) : Module.finrank ℚ (Kt t) = 2 * t - 1 := by
  let : Fact (2 ≤ t) := ⟨ht⟩
  have hne : gPolyRat t ≠ 0 := (gPolyRat_monic t ht).ne_zero
  calc Module.finrank ℚ (Kt t)
      = (gPolyRat t).natDegree := (AdjoinRoot.powerBasis hne).finrank
    _ = 2 * t - 1 := gPolyRat_natDegree t ht

/-- The distinguished root `z` of `gPolyRat t` in `Kt t`. -/
noncomputable def zRoot (t : ℕ) : Kt t :=
  AdjoinRoot.root (gPolyRat t)

/-- The geometric sum `∑_{i=0}^{2t-2} z^i` in `Kt t`. -/
noncomputable def geomKt (t : ℕ) : Kt t :=
  ∑ i ∈ Finset.range (2 * t - 1), (zRoot t) ^ i

/-- The base-point descent representative `d0 = (geomKt t)⁻¹` in `Kt t`. -/
noncomputable def d0Kt (t : ℕ) [Fact (2 ≤ t)] : Kt t :=
  (geomKt t)⁻¹

/-! ### 2. `PadicAlgCl 2` ultrametric norm helpers -/

private theorem norm_two_padicAlgCl2 : ‖(2 : PadicAlgCl 2)‖ = (1 / 2 : ℝ) := by
  have h := PadicAlgCl.valuation_p 2
  have hc := congrArg (fun x : NNReal => (x : ℝ)) h
  simpa [PadicAlgCl.valuation_coe] using hc

private theorem norm_four_padicAlgCl2 : ‖(4 : PadicAlgCl 2)‖ = (1 / 4 : ℝ) := by
  have h4 : (4 : PadicAlgCl 2) = 2 * 2 := by norm_num
  rw [h4, norm_mul, norm_two_padicAlgCl2]
  norm_num

private theorem norm_natCast_le_one (n : ℕ) : ‖(n : PadicAlgCl 2)‖ ≤ 1 := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [Nat.cast_succ]
    calc ‖(n : PadicAlgCl 2) + 1‖
        ≤ max ‖(n : PadicAlgCl 2)‖ ‖(1 : PadicAlgCl 2)‖ := PadicAlgCl.isNonarchimedean 2 _ _
      _ ≤ 1 := max_le ih (by simp)

private theorem norm_intCast_le_one (n : ℤ) : ‖(n : PadicAlgCl 2)‖ ≤ 1 := by
  cases n with
  | ofNat m => simpa using norm_natCast_le_one m
  | negSucc m =>
    have h : ((Int.negSucc m : ℤ) : PadicAlgCl 2) = -((m + 1 : ℕ) : PadicAlgCl 2) := by
      push_cast; ring
    rw [h, norm_neg]
    exact norm_natCast_le_one (m + 1)

private theorem norm_finset_sum_le {ι : Type*} (s : Finset ι) (f : ι → PadicAlgCl 2)
    {c : ℝ} (hc : 0 ≤ c) (hf : ∀ i ∈ s, ‖f i‖ ≤ c) :
    ‖∑ i ∈ s, f i‖ ≤ c := by
  classical
  induction s using Finset.induction_on with
  | empty => simpa using hc
  | @insert a s ha ih =>
    rw [Finset.sum_insert ha]
    calc ‖f a + ∑ i ∈ s, f i‖
        ≤ max ‖f a‖ ‖∑ i ∈ s, f i‖ := PadicAlgCl.isNonarchimedean 2 _ _
      _ ≤ c := max_le (hf a (Finset.mem_insert_self a s))
        (ih fun i hi => hf i (Finset.mem_insert_of_mem hi))

private theorem norm_finset_sum_lt {ι : Type*} (s : Finset ι) (f : ι → PadicAlgCl 2)
    {c : ℝ} (hc : 0 < c) (hf : ∀ i ∈ s, ‖f i‖ < c) :
    ‖∑ i ∈ s, f i‖ < c := by
  classical
  induction s using Finset.induction_on with
  | empty => simpa using hc
  | @insert a s ha ih =>
    rw [Finset.sum_insert ha]
    calc ‖f a + ∑ i ∈ s, f i‖
        ≤ max ‖f a‖ ‖∑ i ∈ s, f i‖ := PadicAlgCl.isNonarchimedean 2 _ _
      _ < c := max_lt (hf a (Finset.mem_insert_self a s))
        (ih fun i hi => hf i (Finset.mem_insert_of_mem hi))

private theorem norm_add_eq_left_of_lt {a b : PadicAlgCl 2} (h : ‖b‖ < ‖a‖) :
    ‖a + b‖ = ‖a‖ := by
  have hne : ‖a‖ ≠ ‖b‖ := ne_of_gt h
  rw [IsUltrametricDist.norm_add_eq_max_of_norm_ne_norm hne, max_eq_left h.le]

/-! ### 3. Root in `PadicAlgCl 2` and field embedding `Kt t ↪ PadicAlgCl 2` -/

private theorem gPoly_eval₂_eq_padic2 (t : ℕ) (z : PadicAlgCl 2) :
    (gPolyRat t).eval₂ (algebraMap ℚ (PadicAlgCl 2)) z =
      z ^ (2 * t - 1) + 4 * ∑ i ∈ Finset.range (2 * t - 1), z ^ i := by
  rw [gPolyRat, Polynomial.eval₂_map]
  have hcomp : (algebraMap ℚ (PadicAlgCl 2)).comp (Int.castRingHom ℚ) =
      Int.castRingHom (PadicAlgCl 2) := by
    ext x; simp
  rw [hcomp]
  unfold gPoly
  simp [Polynomial.eval₂_add, Polynomial.eval₂_mul, Polynomial.eval₂_pow,
    Polynomial.eval₂_X, Polynomial.eval₂_finsetSum, Polynomial.eval₂_ofNat]

/-- For every `t ≥ 2`, `gPolyRat t` has a root in `PadicAlgCl 2`. -/
theorem exists_root_gPoly_padicAlgCl2 (t : ℕ) (ht : 2 ≤ t) :
    ∃ z : PadicAlgCl 2, (gPolyRat t).eval₂ (algebraMap ℚ (PadicAlgCl 2)) z = 0 := by
  set p : Polynomial (PadicAlgCl 2) := (gPolyRat t).map (algebraMap ℚ (PadicAlgCl 2))
  have hdeg : p.degree ≠ 0 := by
    have hnd : p.natDegree = 2 * t - 1 := by
      rw [Polynomial.natDegree_map_eq_of_injective (algebraMap ℚ (PadicAlgCl 2)).injective,
        gPolyRat_natDegree t ht]
    intro h0
    have hnd0 : p.natDegree = 0 := Polynomial.natDegree_eq_zero_iff_degree_le_zero.mpr h0.le
    omega
  obtain ⟨z, hz⟩ := IsAlgClosed.exists_root p hdeg
  refine ⟨z, ?_⟩
  rw [Polynomial.IsRoot.def, Polynomial.eval_map] at hz
  exact hz

/-- A chosen root of `gPolyRat t` in `PadicAlgCl 2` for every `t ≥ 2`. -/
noncomputable def zPadic2 (t : ℕ) (ht : 2 ≤ t) : PadicAlgCl 2 :=
  (exists_root_gPoly_padicAlgCl2 t ht).choose

/-- `zPadic2 t ht` is a root of `gPolyRat t` in `PadicAlgCl 2`. -/
theorem zPadic2_eval_gPolyRat (t : ℕ) (ht : 2 ≤ t) :
    (gPolyRat t).eval₂ (algebraMap ℚ (PadicAlgCl 2)) (zPadic2 t ht) = 0 :=
  (exists_root_gPoly_padicAlgCl2 t ht).choose_spec

/-- `zPadic2 t ht` is a root of `gPoly t` in `PadicAlgCl 2`. -/
theorem zPadic2_eval_gPoly (t : ℕ) (ht : 2 ≤ t) :
    (gPoly t).eval₂ (Int.castRingHom (PadicAlgCl 2)) (zPadic2 t ht) = 0 := by
  have h := zPadic2_eval_gPolyRat t ht
  rw [gPolyRat, Polynomial.eval₂_map] at h
  have hcomp : (algebraMap ℚ (PadicAlgCl 2)).comp (Int.castRingHom ℚ) =
      Int.castRingHom (PadicAlgCl 2) := by
    ext x; simp
  rwa [hcomp] at h

/-- Expanded relation `(zPadic2 t ht)^(2t - 1) + 4 * ∑_{i=0}^{2t-2} (zPadic2 t ht)^i = 0`. -/
theorem zPadic2_pow_add_four_geom (t : ℕ) (ht : 2 ≤ t) :
    (zPadic2 t ht) ^ (2 * t - 1) +
      4 * ∑ i ∈ Finset.range (2 * t - 1), (zPadic2 t ht) ^ i = 0 := by
  have h := zPadic2_eval_gPolyRat t ht
  rwa [gPoly_eval₂_eq_padic2] at h

/-- The uniformizer candidate `π = 2 / z^{t - 1}` in `PadicAlgCl 2`. -/
noncomputable def piPadic2 (t : ℕ) (ht : 2 ≤ t) : PadicAlgCl 2 :=
  (2 : PadicAlgCl 2) / (zPadic2 t ht) ^ (t - 1)

/-- Concrete field embedding `Kt t ↪ PadicAlgCl 2` sending `zRoot t ↦ zPadic2 t ht`. -/
noncomputable def embedKtPadic2 (t : ℕ) (ht : 2 ≤ t) : Kt t →+* PadicAlgCl 2 :=
  AdjoinRoot.lift (algebraMap ℚ (PadicAlgCl 2)) (zPadic2 t ht) (zPadic2_eval_gPolyRat t ht)

@[simp]
theorem embedKtPadic2_zRoot (t : ℕ) (ht : 2 ≤ t) :
    embedKtPadic2 t ht (zRoot t) = zPadic2 t ht := by
  unfold embedKtPadic2 zRoot
  exact AdjoinRoot.lift_root (zPadic2_eval_gPolyRat t ht)

@[simp]
theorem embedKtPadic2_algebraMap (t : ℕ) (ht : 2 ≤ t) (q : ℚ) :
    embedKtPadic2 t ht (algebraMap ℚ (Kt t) q) = algebraMap ℚ (PadicAlgCl 2) q := by
  unfold embedKtPadic2
  exact AdjoinRoot.lift_of (zPadic2_eval_gPolyRat t ht)

/-- `embedKtPadic2 t ht` is injective for every `t ≥ 2` (since `Kt t` is a field). -/
theorem embedKtPadic2_injective (t : ℕ) (ht : 2 ≤ t) :
    Function.Injective (embedKtPadic2 t ht) := by
  let : Fact (2 ≤ t) := ⟨ht⟩
  exact RingHom.injective (embedKtPadic2 t ht)

theorem embedKtPadic2_geomKt (t : ℕ) (ht : 2 ≤ t) :
    embedKtPadic2 t ht (geomKt t) = ∑ i ∈ Finset.range (2 * t - 1), (zPadic2 t ht) ^ i := by
  unfold geomKt
  rw [map_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [map_pow, embedKtPadic2_zRoot]

theorem embedKtPadic2_d0Kt (t : ℕ) [ht : Fact (2 ≤ t)] :
    embedKtPadic2 t ht.out (d0Kt t) =
      (∑ i ∈ Finset.range (2 * t - 1), (zPadic2 t ht.out) ^ i)⁻¹ := by
  unfold d0Kt
  rw [map_inv₀, embedKtPadic2_geomKt]

/-! ### 4. Exact `2`-adic norms & total ramification in `PadicAlgCl 2` -/

/-- The root `zPadic2 t ht` lies strictly inside the open unit disk: `‖z‖ < 1`. -/
theorem norm_zPadic2_lt_one (t : ℕ) (ht : 2 ≤ t) : ‖zPadic2 t ht‖ < 1 := by
  set z := zPadic2 t ht
  set n := 2 * t - 1
  have hz_eq : z ^ n = -(4 * ∑ i ∈ Finset.range n, z ^ i) := by
    linear_combination zPadic2_pow_add_four_geom t ht
  by_contra hge
  push Not at hge
  have hpow_ge : 0 ≤ ‖z‖ ^ (n - 1) := pow_nonneg (norm_nonneg z) _
  have hsum_le : ‖∑ i ∈ Finset.range n, z ^ i‖ ≤ ‖z‖ ^ (n - 1) := by
    apply norm_finset_sum_le _ _ hpow_ge
    intro i hi
    have hi_lt : i < n := Finset.mem_range.mp hi
    rw [norm_pow]
    exact pow_le_pow_right₀ hge (by omega)
  have hnorm_lhs : ‖z‖ ^ n ≤ (1 / 4 : ℝ) * ‖z‖ ^ (n - 1) := by
    calc ‖z‖ ^ n
        = ‖z ^ n‖ := (norm_pow z n).symm
      _ = ‖-(4 * ∑ i ∈ Finset.range n, z ^ i)‖ := by rw [hz_eq]
      _ = ‖(4 : PadicAlgCl 2)‖ * ‖∑ i ∈ Finset.range n, z ^ i‖ := by
            rw [norm_neg, norm_mul]
      _ = (1 / 4 : ℝ) * ‖∑ i ∈ Finset.range n, z ^ i‖ := by rw [norm_four_padicAlgCl2]
      _ ≤ (1 / 4 : ℝ) * ‖z‖ ^ (n - 1) := mul_le_mul_of_nonneg_left hsum_le (by norm_num)
  have hpos : 0 < ‖z‖ ^ (n - 1) := pow_pos (lt_of_lt_of_le (by norm_num) hge) _
  have hsplit : ‖z‖ ^ n = ‖z‖ * ‖z‖ ^ (n - 1) := by
    conv_lhs => rw [show n = (n - 1) + 1 by omega, pow_succ']
  rw [hsplit] at hnorm_lhs
  have hz_le : ‖z‖ ≤ (1 / 4 : ℝ) := le_of_mul_le_mul_right hnorm_lhs hpos
  linarith

/-- The geometric sum `∑_{i=0}^{2t-2} z^i` is a `2`-adic unit: its norm is `1`. -/
theorem norm_geom_zPadic2 (t : ℕ) (ht : 2 ≤ t) :
    ‖∑ i ∈ Finset.range (2 * t - 1), (zPadic2 t ht) ^ i‖ = 1 := by
  set z := zPadic2 t ht
  set n := 2 * t - 1
  have hz_lt : ‖z‖ < 1 := norm_zPadic2_lt_one t ht
  have hsplit : ∑ i ∈ Finset.range n, z ^ i = 1 + ∑ i ∈ Finset.range (n - 1), z ^ (i + 1) := by
    have hs := Finset.sum_range_succ' (fun i => z ^ i) (n - 1)
    rw [show n - 1 + 1 = n by omega] at hs
    simpa [add_comm] using hs
  have htail : ‖∑ i ∈ Finset.range (n - 1), z ^ (i + 1)‖ < 1 := by
    apply norm_finset_sum_lt _ _ (by norm_num : (0 : ℝ) < 1)
    intro i _
    rw [norm_pow]
    exact pow_lt_one₀ (norm_nonneg z) hz_lt (Nat.succ_ne_zero i)
  rw [hsplit]
  have h1 : ‖(1 : PadicAlgCl 2)‖ = 1 := by simp
  rw [norm_add_eq_left_of_lt (h1.symm ▸ htail), h1]

/-- Exact power norm: `‖zPadic2 t ht‖ ^ (2 * t - 1) = 1 / 4`. -/
theorem norm_zPadic2_pow (t : ℕ) (ht : 2 ≤ t) :
    ‖zPadic2 t ht‖ ^ (2 * t - 1) = (1 / 4 : ℝ) := by
  have hz_eq : (zPadic2 t ht) ^ (2 * t - 1) =
      -(4 * ∑ i ∈ Finset.range (2 * t - 1), (zPadic2 t ht) ^ i) := by
    linear_combination zPadic2_pow_add_four_geom t ht
  calc ‖zPadic2 t ht‖ ^ (2 * t - 1)
      = ‖(zPadic2 t ht) ^ (2 * t - 1)‖ := (norm_pow _ _).symm
    _ = ‖-(4 * ∑ i ∈ Finset.range (2 * t - 1), (zPadic2 t ht) ^ i)‖ := by rw [hz_eq]
    _ = ‖(4 : PadicAlgCl 2)‖ * ‖∑ i ∈ Finset.range (2 * t - 1), (zPadic2 t ht) ^ i‖ := by
          rw [norm_neg, norm_mul]
    _ = (1 / 4 : ℝ) * 1 := by rw [norm_four_padicAlgCl2, norm_geom_zPadic2 t ht]
    _ = (1 / 4 : ℝ) := by norm_num

/-- `zPadic2 t ht ≠ 0` in `PadicAlgCl 2`. -/
theorem zPadic2_ne_zero (t : ℕ) (ht : 2 ≤ t) : zPadic2 t ht ≠ 0 := by
  intro h0
  have hp := norm_zPadic2_pow t ht
  rw [h0, norm_zero, zero_pow (by omega : 2 * t - 1 ≠ 0)] at hp
  norm_num at hp

/-- `0 < ‖zPadic2 t ht‖`. -/
theorem norm_zPadic2_pos (t : ℕ) (ht : 2 ≤ t) : 0 < ‖zPadic2 t ht‖ :=
  norm_pos_iff.mpr (zPadic2_ne_zero t ht)

private theorem eq_of_pow_eq_of_nonneg {a b : ℝ} {n : ℕ}
    (ha : 0 ≤ a) (hb : 0 ≤ b) (hn : n ≠ 0) (h : a ^ n = b ^ n) : a = b := by
  exact (pow_left_inj₀ ha hb hn).mp h

/-- Exact `2`-adic norm of `z`: `‖zPadic2 t ht‖ = 2 ^ (-2 / (2 * t - 1))`. -/
theorem norm_zPadic2_eq (t : ℕ) (ht : 2 ≤ t) :
    ‖zPadic2 t ht‖ = (2 : ℝ) ^ (-(2 : ℝ) / (2 * t - 1 : ℝ)) := by
  set n := 2 * t - 1
  have hn_ne : n ≠ 0 := by omega
  have hn_cast : (n : ℝ) = (2 * t - 1 : ℝ) := by
    have h2 : 1 ≤ 2 * t := by omega
    rw [show n = 2 * t - 1 from rfl, Nat.cast_sub h2]
    push_cast
    rfl
  have hn_pos : (0 : ℝ) < (2 * t - 1 : ℝ) := by rw [← hn_cast]; exact_mod_cast (by omega : 0 < n)
  apply eq_of_pow_eq_of_nonneg (norm_nonneg _) (Real.rpow_nonneg (by norm_num) _) hn_ne
  rw [norm_zPadic2_pow t ht, ← Real.rpow_natCast, ← Real.rpow_mul (by norm_num : (0 : ℝ) ≤ 2),
    hn_cast, div_mul_cancel₀ _ hn_pos.ne']
  norm_num [Real.rpow_neg]

/-- `piPadic2 t ht ≠ 0` in `PadicAlgCl 2`. -/
theorem piPadic2_ne_zero (t : ℕ) (ht : 2 ≤ t) : piPadic2 t ht ≠ 0 := by
  unfold piPadic2
  exact div_ne_zero (by norm_num) (pow_ne_zero _ (zPadic2_ne_zero t ht))

/-- Exact power norm of the uniformizer: `‖piPadic2 t ht‖ ^ (2 * t - 1) = 1 / 2`. -/
theorem norm_piPadic2_pow (t : ℕ) (ht : 2 ≤ t) :
    ‖piPadic2 t ht‖ ^ (2 * t - 1) = (1 / 2 : ℝ) := by
  set n := 2 * t - 1
  unfold piPadic2
  rw [norm_div, norm_pow, norm_two_padicAlgCl2, div_pow, ← pow_mul, mul_comm (t - 1) n, pow_mul,
    norm_zPadic2_pow t ht]
  have h4 : (1 / 4 : ℝ) ^ (t - 1) = (1 / 2 : ℝ) ^ (2 * (t - 1)) := by
    rw [pow_mul]
    norm_num
  rw [h4]
  have hn_eq : n = 2 * (t - 1) + 1 := by omega
  rw [hn_eq, pow_succ, mul_div_cancel_left₀ _ (pow_ne_zero _ (by norm_num : (1 / 2 : ℝ) ≠ 0))]

/-- Exact `2`-adic norm of `π`: `‖piPadic2 t ht‖ = 2 ^ (-1 / (2 * t - 1))`. -/
theorem norm_piPadic2_eq (t : ℕ) (ht : 2 ≤ t) :
    ‖piPadic2 t ht‖ = (2 : ℝ) ^ (-(1 : ℝ) / (2 * t - 1 : ℝ)) := by
  set n := 2 * t - 1
  have hn_ne : n ≠ 0 := by omega
  have hn_cast : (n : ℝ) = (2 * t - 1 : ℝ) := by
    have h2 : 1 ≤ 2 * t := by omega
    rw [show n = 2 * t - 1 from rfl, Nat.cast_sub h2]
    push_cast
    rfl
  have hn_pos : (0 : ℝ) < (2 * t - 1 : ℝ) := by rw [← hn_cast]; exact_mod_cast (by omega : 0 < n)
  apply eq_of_pow_eq_of_nonneg (norm_nonneg _) (Real.rpow_nonneg (by norm_num) _) hn_ne
  rw [norm_piPadic2_pow t ht, ← Real.rpow_natCast, ← Real.rpow_mul (by norm_num : (0 : ℝ) ≤ 2),
    hn_cast, div_mul_cancel₀ _ hn_pos.ne']
  norm_num [Real.rpow_neg]

/-- `‖zPadic2 t ht‖ = ‖piPadic2 t ht‖ ^ 2`. -/
theorem norm_zPadic2_eq_pi_sq (t : ℕ) (ht : 2 ≤ t) :
    ‖zPadic2 t ht‖ = ‖piPadic2 t ht‖ ^ 2 := by
  apply eq_of_pow_eq_of_nonneg (norm_nonneg _) (pow_nonneg (norm_nonneg _) 2)
    (by omega : 2 * t - 1 ≠ 0)
  rw [norm_zPadic2_pow t ht, ← pow_mul, mul_comm 2 (2 * t - 1), pow_mul, norm_piPadic2_pow t ht]
  norm_num

/-- Total ramification identity: `‖(2 : PadicAlgCl 2)‖ = ‖piPadic2 t ht‖ ^ (2 * t - 1)`. -/
theorem norm_two_eq_pi_pow (t : ℕ) (ht : 2 ≤ t) :
    ‖(2 : PadicAlgCl 2)‖ = ‖piPadic2 t ht‖ ^ (2 * t - 1) := by
  rw [norm_two_padicAlgCl2, norm_piPadic2_pow t ht]

/-- `‖piPadic2 t ht‖ ≤ 1`. -/
theorem norm_piPadic2_le_one (t : ℕ) (ht : 2 ≤ t) : ‖piPadic2 t ht‖ ≤ 1 := by
  by_contra hgt
  push Not at hgt
  have h1 : (1 : ℝ) < ‖piPadic2 t ht‖ ^ (2 * t - 1) :=
    one_lt_pow₀ hgt (by omega : 2 * t - 1 ≠ 0)
  rw [norm_piPadic2_pow t ht] at h1
  norm_num at h1

/-- `‖embedKtPadic2 t ht (d0Kt t)‖ = 1` (since `d0Kt t = (geomKt t)⁻¹` and `‖geom‖ = 1`). -/
theorem d0_geom_norm_one (t : ℕ) [ht : Fact (2 ≤ t)] :
    ‖embedKtPadic2 t ht.out (d0Kt t)‖ = 1 := by
  rw [embedKtPadic2_d0Kt, norm_inv, norm_geom_zPadic2 t ht.out, inv_one]

/-- Exact norm of `2^v` in terms of `‖piPadic2 t ht‖`. -/
theorem norm_two_pow_eq_pi_pow (t : ℕ) (ht : 2 ≤ t) (v : ℕ) :
    ‖(2 : PadicAlgCl 2) ^ v‖ = ‖piPadic2 t ht‖ ^ (v * (2 * t - 1)) := by
  rw [norm_pow, norm_two_eq_pi_pow t ht, ← pow_mul, mul_comm]

theorem norm_natCast_le_pi_pow_of_dvd (t : ℕ) (ht : 2 ≤ t) {v c : ℕ} (hd : 2 ^ v ∣ c) :
    ‖(c : PadicAlgCl 2)‖ ≤ ‖piPadic2 t ht‖ ^ (v * (2 * t - 1)) := by
  rcases hd with ⟨q, rfl⟩
  push_cast
  rw [norm_mul, norm_two_pow_eq_pi_pow t ht v]
  calc ‖piPadic2 t ht‖ ^ (v * (2 * t - 1)) * ‖(q : PadicAlgCl 2)‖
      ≤ ‖piPadic2 t ht‖ ^ (v * (2 * t - 1)) * 1 :=
        mul_le_mul_of_nonneg_left (norm_natCast_le_one q) (pow_nonneg (norm_nonneg _) _)
    _ = ‖piPadic2 t ht‖ ^ (v * (2 * t - 1)) := mul_one _

theorem norm_intCast_le_pi_pow_of_dvd (t : ℕ) (ht : 2 ≤ t) {v : ℕ} {c : ℤ} (hd : (2 : ℤ) ^ v ∣ c) :
    ‖(c : PadicAlgCl 2)‖ ≤ ‖piPadic2 t ht‖ ^ (v * (2 * t - 1)) := by
  rcases hd with ⟨q, rfl⟩
  push_cast
  rw [norm_mul, norm_two_pow_eq_pi_pow t ht v]
  calc ‖piPadic2 t ht‖ ^ (v * (2 * t - 1)) * ‖(q : PadicAlgCl 2)‖
      ≤ ‖piPadic2 t ht‖ ^ (v * (2 * t - 1)) * 1 :=
        mul_le_mul_of_nonneg_left (norm_intCast_le_one q) (pow_nonneg (norm_nonneg _) _)
    _ = ‖piPadic2 t ht‖ ^ (v * (2 * t - 1)) := mul_one _

/-- `ZMod (2^e)` vanishing soundness in `PadicAlgCl 2`. -/
theorem norm_intCast_le_of_zmod_eq_zero (t : ℕ) (ht : 2 ≤ t) {e : ℕ} {c : ℤ}
    (hz : (c : ZMod (2 ^ e)) = 0) :
    ‖(c : PadicAlgCl 2)‖ ≤ ‖piPadic2 t ht‖ ^ (e * (2 * t - 1)) := by
  have hd : ((2 ^ e : ℕ) : ℤ) ∣ c := (ZMod.intCast_zmod_eq_zero_iff_dvd c (2 ^ e)).mp hz
  push_cast at hd
  exact norm_intCast_le_pi_pow_of_dvd t ht hd

/-! ### 5. Polynomial evaluation compatibility & `v_π` valuation bridge -/

/-- Horner evaluation of an integer coefficient list (low-to-high) at `zRoot t` in `Kt t`. -/
noncomputable def evalPolyKt (t : ℕ) : List ℤ → Kt t
  | [] => 0
  | c :: cs => (c : Kt t) + zRoot t * evalPolyKt t cs

/-- Horner evaluation of an integer coefficient list (low-to-high) at `z` in `PadicAlgCl 2`. -/
noncomputable def evalPolyPadic2 (z : PadicAlgCl 2) : List ℤ → PadicAlgCl 2
  | [] => 0
  | c :: cs => (c : PadicAlgCl 2) + z * evalPolyPadic2 z cs

@[simp]
theorem embedKtPadic2_evalPoly (t : ℕ) (ht : 2 ≤ t) (cs : List ℤ) :
    embedKtPadic2 t ht (evalPolyKt t cs) = evalPolyPadic2 (zPadic2 t ht) cs := by
  induction cs with
  | nil => simp [evalPolyKt, evalPolyPadic2]
  | cons c cs ih =>
    simp [evalPolyKt, evalPolyPadic2, ih]

/-- Horner evaluation of a rational coefficient list (low-to-high) at `zRoot t` in `Kt t`. -/
noncomputable def evalPolyRatKt (t : ℕ) : List ℚ → Kt t
  | [] => 0
  | c :: cs => (c : Kt t) + zRoot t * evalPolyRatKt t cs

/-- Horner evaluation of a rational coefficient list (low-to-high) at `z` in `PadicAlgCl 2`. -/
noncomputable def evalPolyRatPadic2 (z : PadicAlgCl 2) : List ℚ → PadicAlgCl 2
  | [] => 0
  | c :: cs => (c : PadicAlgCl 2) + z * evalPolyRatPadic2 z cs

@[simp]
theorem embedKtPadic2_evalPolyRat (t : ℕ) (ht : 2 ≤ t) (cs : List ℚ) :
    embedKtPadic2 t ht (evalPolyRatKt t cs) = evalPolyRatPadic2 (zPadic2 t ht) cs := by
  induction cs with
  | nil => simp [evalPolyRatKt, evalPolyRatPadic2]
  | cons c cs ih =>
    simp only [evalPolyRatKt, evalPolyRatPadic2, map_add, map_mul, embedKtPadic2_zRoot, ih]
    congr 1
    exact embedKtPadic2_algebraMap t ht c

/-- Horner evaluation of a `List ℕ` coefficient list (mirrors `Wall2Grh0BetaTables.evalPoly`). -/
noncomputable def evalPolyNat (z : PadicAlgCl 2) : List ℕ → PadicAlgCl 2
  | [] => 0
  | c :: cs => (c : PadicAlgCl 2) + z * evalPolyNat z cs

theorem evalPolyPadic2_map_natCast (z : PadicAlgCl 2) (cs : List ℕ) :
    evalPolyPadic2 z (cs.map Int.ofNat) = evalPolyNat z cs := by
  induction cs with
  | nil => rfl
  | cons c cs ih =>
    simp [evalPolyPadic2, evalPolyNat, ih]

/-- `2`-adic valuation helper on positive naturals (mirrors `Wall2Grh0BetaTables.v2NatAux`). -/
def v2NatAux : Nat → Nat → Nat
  | 0, _ => 0
  | fuel + 1, k =>
    if k == 0 then 0
    else if k % 2 == 0 then 1 + v2NatAux fuel (k / 2)
    else 0

/-- Mirrors `Wall2Grh0BetaTables.v2Nat` verbatim. -/
def v2Nat (k : Nat) : Nat := v2NatAux 16 k

theorem dvd_two_pow_v2Nat (k : Nat) : 2 ^ v2Nat k ∣ k := by
  have haux : ∀ (fuel k : Nat), 2 ^ v2NatAux fuel k ∣ k := by
    intro fuel
    induction fuel with
    | zero => intro k; simp [v2NatAux]
    | succ fuel ih =>
      intro k
      unfold v2NatAux
      by_cases h0 : k = 0
      · simp [h0]
      · by_cases h2 : k % 2 = 0
        · simp only [beq_iff_eq, h0, h2, ite_false, ite_true]
          rw [pow_add, pow_one]
          have hk : k = 2 * (k / 2) := by omega
          conv_rhs => rw [hk]
          exact Nat.mul_dvd_mul_left 2 (ih (k / 2))
        · simp [h0, h2]
  exact haux 16 k

/-- Mirrors `Wall2Grh0BetaTables.vpiGeAux` verbatim:
checks `∀ i, c_i % M = 0 ∨ n * v2Nat (c_i % M) + 2 * i ≥ thresh`. -/
def vpiGeAux (M n thresh : Nat) : Nat → List Nat → Bool
  | _, [] => true
  | i, c :: cs =>
    let cm := c % M
    (cm == 0 || thresh ≤ n * v2Nat cm + 2 * i) && vpiGeAux M n thresh (i + 1) cs

/-- Mirrors `Wall2Grh0BetaTables.vpiGe` verbatim. -/
def vpiGe (M n : Nat) (p : List Nat) (thresh : Nat) : Bool :=
  vpiGeAux M n thresh 0 p

private theorem norm_coeff_mul_z_pow_le_of_check (t : ℕ) (ht : 2 ≤ t) {e k i c : ℕ}
    (he : k ≤ e * (2 * t - 1))
    (hchk : (c % 2 ^ e == 0 || k ≤ (2 * t - 1) * v2Nat (c % 2 ^ e) + 2 * i) = true) :
    ‖(c : PadicAlgCl 2) * (zPadic2 t ht) ^ i‖ ≤ ‖piPadic2 t ht‖ ^ k := by
  set n := 2 * t - 1
  set π := piPadic2 t ht
  set z := zPadic2 t ht
  have hπ_nonneg : 0 ≤ ‖π‖ := norm_nonneg π
  have hπ_le_one : ‖π‖ ≤ 1 := norm_piPadic2_le_one t ht
  have hz_pow_norm : ‖z ^ i‖ = ‖π‖ ^ (2 * i) := by
    rw [norm_pow, norm_zPadic2_eq_pi_sq t ht, ← pow_mul]
  have hz_pow_le_one : ‖z ^ i‖ ≤ 1 := by
    rw [hz_pow_norm]
    exact pow_le_one₀ hπ_nonneg hπ_le_one
  have hdiv : c = 2 ^ e * (c / 2 ^ e) + c % 2 ^ e := (Nat.div_add_mod c (2 ^ e)).symm
  have hterm1 : ‖((2 ^ e * (c / 2 ^ e) : ℕ) : PadicAlgCl 2) * z ^ i‖ ≤ ‖π‖ ^ k := by
    rw [norm_mul]
    have h1 : ‖((2 ^ e * (c / 2 ^ e) : ℕ) : PadicAlgCl 2)‖ ≤ ‖π‖ ^ (e * n) :=
      norm_natCast_le_pi_pow_of_dvd t ht ⟨c / 2 ^ e, rfl⟩
    calc ‖((2 ^ e * (c / 2 ^ e) : ℕ) : PadicAlgCl 2)‖ * ‖z ^ i‖
        ≤ ‖π‖ ^ (e * n) * 1 :=
          mul_le_mul h1 hz_pow_le_one (norm_nonneg _) (pow_nonneg hπ_nonneg _)
      _ = ‖π‖ ^ (e * n) := mul_one _
      _ ≤ ‖π‖ ^ k := pow_le_pow_of_le_one hπ_nonneg hπ_le_one he
  have hterm2 : ‖((c % 2 ^ e : ℕ) : PadicAlgCl 2) * z ^ i‖ ≤ ‖π‖ ^ k := by
    simp only [Bool.or_eq_true, beq_iff_eq, decide_eq_true_eq] at hchk
    rcases hchk with h0 | hle
    · rw [h0]; simp [pow_nonneg hπ_nonneg]
    · rw [norm_mul, hz_pow_norm]
      have hcm := norm_natCast_le_pi_pow_of_dvd t ht (dvd_two_pow_v2Nat (c % 2 ^ e))
      calc ‖((c % 2 ^ e : ℕ) : PadicAlgCl 2)‖ * ‖π‖ ^ (2 * i)
          ≤ ‖π‖ ^ (v2Nat (c % 2 ^ e) * n) * ‖π‖ ^ (2 * i) :=
            mul_le_mul_of_nonneg_right hcm (pow_nonneg hπ_nonneg _)
        _ = ‖π‖ ^ (n * v2Nat (c % 2 ^ e) + 2 * i) := by
            rw [← pow_add, mul_comm (v2Nat (c % 2 ^ e)) n]
        _ ≤ ‖π‖ ^ k := pow_le_pow_of_le_one hπ_nonneg hπ_le_one hle
  rw [hdiv, Nat.cast_add, add_mul]
  exact (PadicAlgCl.isNonarchimedean 2 _ _).trans (max_le hterm1 hterm2)

private theorem norm_evalPolyNat_mul_z_pow_le_of_vpiGeAux (t : ℕ) (ht : 2 ≤ t) {e k : ℕ}
    (he : k ≤ e * (2 * t - 1)) :
    ∀ (i : ℕ) (cs : List ℕ),
      vpiGeAux (2 ^ e) (2 * t - 1) k i cs = true →
      ‖evalPolyNat (zPadic2 t ht) cs * (zPadic2 t ht) ^ i‖ ≤ ‖piPadic2 t ht‖ ^ k
  | _, [], _ => by simp [evalPolyNat, pow_nonneg (norm_nonneg _)]
  | i, c :: cs, hv => by
    simp only [vpiGeAux, Bool.and_eq_true] at hv
    have hsplit : evalPolyNat (zPadic2 t ht) (c :: cs) * (zPadic2 t ht) ^ i =
        (c : PadicAlgCl 2) * (zPadic2 t ht) ^ i +
        evalPolyNat (zPadic2 t ht) cs * (zPadic2 t ht) ^ (i + 1) := by
      simp only [evalPolyNat, pow_succ']
      ring
    rw [hsplit]
    exact (PadicAlgCl.isNonarchimedean 2 _ _).trans <|
      max_le (norm_coeff_mul_z_pow_le_of_check t ht he hv.1)
        (norm_evalPolyNat_mul_z_pow_le_of_vpiGeAux t ht he (i + 1) cs hv.2)

/-- `v_π` valuation soundness in `PadicAlgCl 2` for `List ℕ` polynomials matching
`Wall2Grh0BetaTables.vpiGe` / `Wall2T12T19BetaTables.vpiGe` verbatim.
Note: `vpiGe` takes modulus `M = 2^e` first and degree `n = 2*t - 1` second. -/
theorem norm_evalPolyNat_le_of_vpiGe (t : ℕ) (ht : 2 ≤ t) {e k : ℕ} {cs : List ℕ}
    (he : k ≤ e * (2 * t - 1))
    (hv : vpiGe (2 ^ e) (2 * t - 1) cs k = true) :
    ‖evalPolyNat (zPadic2 t ht) cs‖ ≤ ‖piPadic2 t ht‖ ^ k := by
  simpa using norm_evalPolyNat_mul_z_pow_le_of_vpiGeAux t ht he 0 cs hv

private theorem norm_int_coeff_mul_z_pow_le_of_check (t : ℕ) (ht : 2 ≤ t) {e k i : ℕ} {c : ℤ}
    (he : k ≤ e * (2 * t - 1))
    (hchk : (((c % ((2 ^ e : ℕ) : ℤ)).toNat % 2 ^ e == 0 ||
      k ≤ (2 * t - 1) * v2Nat ((c % ((2 ^ e : ℕ) : ℤ)).toNat % 2 ^ e) + 2 * i)) = true) :
    ‖(c : PadicAlgCl 2) * (zPadic2 t ht) ^ i‖ ≤ ‖piPadic2 t ht‖ ^ k := by
  set M : ℕ := 2 ^ e
  set n : ℕ := 2 * t - 1
  set π := piPadic2 t ht
  set z := zPadic2 t ht
  have hM_pos : (0 : ℤ) < (M : ℤ) := by exact_mod_cast (pow_pos (by norm_num : 0 < 2) e)
  have hrem_nonneg : 0 ≤ c % (M : ℤ) := Int.emod_nonneg c hM_pos.ne'
  set r : ℕ := (c % (M : ℤ)).toNat
  have hr_cast : (r : ℤ) = c % (M : ℤ) := Int.toNat_of_nonneg hrem_nonneg
  have hdiv : c = (M : ℤ) * (c / (M : ℤ)) + (r : ℤ) := by
    rw [hr_cast]
    exact (Int.mul_ediv_add_emod c (M : ℤ)).symm
  have hπ_nonneg : 0 ≤ ‖π‖ := norm_nonneg π
  have hπ_le_one : ‖π‖ ≤ 1 := norm_piPadic2_le_one t ht
  have hz_pow_le_one : ‖z ^ i‖ ≤ 1 := by
    rw [norm_pow, norm_zPadic2_eq_pi_sq t ht, ← pow_mul]
    exact pow_le_one₀ hπ_nonneg hπ_le_one
  have hterm1 : ‖(((M : ℤ) * (c / (M : ℤ)) : ℤ) : PadicAlgCl 2) * z ^ i‖ ≤ ‖π‖ ^ k := by
    rw [norm_mul]
    have hd : (2 : ℤ) ^ e ∣ (M : ℤ) * (c / (M : ℤ)) := ⟨c / (M : ℤ), by simp [M]⟩
    have h1 := norm_intCast_le_pi_pow_of_dvd t ht hd
    calc ‖(((M : ℤ) * (c / (M : ℤ)) : ℤ) : PadicAlgCl 2)‖ * ‖z ^ i‖
        ≤ ‖π‖ ^ (e * n) * 1 :=
          mul_le_mul h1 hz_pow_le_one (norm_nonneg _) (pow_nonneg hπ_nonneg _)
      _ = ‖π‖ ^ (e * n) := mul_one _
      _ ≤ ‖π‖ ^ k := pow_le_pow_of_le_one hπ_nonneg hπ_le_one he
  have hterm2 : ‖((r : ℕ) : PadicAlgCl 2) * z ^ i‖ ≤ ‖π‖ ^ k :=
    norm_coeff_mul_z_pow_le_of_check t ht he hchk
  rw [hdiv, Int.cast_add, add_mul]
  simpa using (PadicAlgCl.isNonarchimedean 2 _ _).trans (max_le hterm1 hterm2)

private theorem norm_evalPolyPadic2_mul_z_pow_le_of_vpiGeAux (t : ℕ) (ht : 2 ≤ t) {e k : ℕ}
    (he : k ≤ e * (2 * t - 1)) :
    ∀ (i : ℕ) (cs : List ℤ),
      vpiGeAux (2 ^ e) (2 * t - 1) k i (cs.map (fun c => (c % ((2 ^ e : ℕ) : ℤ)).toNat)) = true →
      ‖evalPolyPadic2 (zPadic2 t ht) cs * (zPadic2 t ht) ^ i‖ ≤ ‖piPadic2 t ht‖ ^ k
  | _, [], _ => by simp [evalPolyPadic2, pow_nonneg (norm_nonneg _)]
  | i, c :: cs, hv => by
    simp only [List.map_cons, vpiGeAux, Bool.and_eq_true] at hv
    have hsplit : evalPolyPadic2 (zPadic2 t ht) (c :: cs) * (zPadic2 t ht) ^ i =
        (c : PadicAlgCl 2) * (zPadic2 t ht) ^ i +
        evalPolyPadic2 (zPadic2 t ht) cs * (zPadic2 t ht) ^ (i + 1) := by
      simp only [evalPolyPadic2, pow_succ']
      ring
    rw [hsplit]
    exact (PadicAlgCl.isNonarchimedean 2 _ _).trans <|
      max_le (norm_int_coeff_mul_z_pow_le_of_check t ht he hv.1)
        (norm_evalPolyPadic2_mul_z_pow_le_of_vpiGeAux t ht he (i + 1) cs hv.2)

/-- `v_π` valuation soundness in `PadicAlgCl 2` for `List ℤ` polynomials.
Note: `vpiGe` takes modulus `M = 2^e` first and degree `n = 2*t - 1` second. -/
theorem norm_evalPolyPadic2_le_of_vpiGe (t : ℕ) (ht : 2 ≤ t) {e k : ℕ} {cs : List ℤ}
    (he : k ≤ e * (2 * t - 1))
    (hv : vpiGe (2 ^ e) (2 * t - 1) (cs.map (fun c => (c % ((2 ^ e : ℕ) : ℤ)).toNat)) k = true) :
    ‖evalPolyPadic2 (zPadic2 t ht) cs‖ ≤ ‖piPadic2 t ht‖ ^ k := by
  simpa using norm_evalPolyPadic2_mul_z_pow_le_of_vpiGeAux t ht he 0 cs hv

/-! ### 6. Axiom audit -/

#print axioms gPoly_irreducible_int
#print axioms gPoly_irreducible_rat
#print axioms fieldKt
#print axioms kt_finrank
#print axioms exists_root_gPoly_padicAlgCl2
#print axioms zPadic2
#print axioms zPadic2_eval_gPolyRat
#print axioms zPadic2_eval_gPoly
#print axioms zPadic2_pow_add_four_geom
#print axioms piPadic2
#print axioms embedKtPadic2
#print axioms embedKtPadic2_zRoot
#print axioms embedKtPadic2_algebraMap
#print axioms embedKtPadic2_injective
#print axioms embedKtPadic2_geomKt
#print axioms embedKtPadic2_d0Kt
#print axioms norm_zPadic2_lt_one
#print axioms norm_geom_zPadic2
#print axioms norm_zPadic2_pow
#print axioms zPadic2_ne_zero
#print axioms norm_zPadic2_pos
#print axioms norm_zPadic2_eq
#print axioms piPadic2_ne_zero
#print axioms norm_piPadic2_pow
#print axioms norm_piPadic2_eq
#print axioms norm_zPadic2_eq_pi_sq
#print axioms norm_two_eq_pi_pow
#print axioms norm_piPadic2_le_one
#print axioms d0_geom_norm_one
#print axioms norm_two_pow_eq_pi_pow
#print axioms norm_natCast_le_pi_pow_of_dvd
#print axioms norm_intCast_le_pi_pow_of_dvd
#print axioms norm_intCast_le_of_zmod_eq_zero
#print axioms embedKtPadic2_evalPoly
#print axioms embedKtPadic2_evalPolyRat
#print axioms evalPolyPadic2_map_natCast
#print axioms dvd_two_pow_v2Nat
#print axioms norm_evalPolyNat_le_of_vpiGe
#print axioms norm_evalPolyPadic2_le_of_vpiGe

end Wall2KtPadic2Embedding
