import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.LinearCombination
import Mathlib.Algebra.Ring.Parity
import Mathlib.Data.Int.Lemmas
import Mathlib.Data.List.Basic
import Mathlib.RingTheory.Coprime.Basic
import h2_pronic_universal

/-!
# Goormaghtigh H2 (`n = 2t ≥ 4`) — Complete Closure of All Pronic Bases `y = k(k + 1)` (Zero Wieferich Exception)

Zero `sorry`, zero `nlinarith`, standard axioms only.

Eliminates the Wieferich-prime caveat of `h2_pronic_universal.lean` (including `p = 3511`,
`y = 3,081,780 ≡ 4 (mod 8)`, and every undiscovered Wieferich prime):

  1. `pronicSeq_eq_neg_one_pow_mul_lehmerOdd`:
       Identifies `pronicSeq y M ℓ` (`M = (4y + 1)(y - 1)`) with `(-1)^ℓ * L_{2ℓ+1}(√M, y^2)`.
  2. `pronic_lehmer_coprime`, `pronic_lehmer_disc_neg`, `pronic_lehmer_nondeg`:
       Proves `(M, y^2)` is a coprime, negative-discriminant, non-degenerate Lehmer pair
       for EVERY `y ≥ 2`.
  3. `pronicSeq_mod_y_sq` & `h2_pronic_le_14_unconditional` (**100% Unconditional**):
       Proves `y^2 ∣ pronicSeq y M ℓ - (1 + 3 * ℓ * y)` for all `ℓ ≥ 0`, closing ALL
       `1 ≤ ℓ ≤ 14` and ALL `y ≥ 43` in 3 lines, plus `decide` for the 6 small pronics
       `y ∈ {2, 6, 12, 20, 30, 42}`.
  4. `h2_pronic_complete_all_k` & `h2_pronic_quadElt_complete_all_k`:
       Modulo the explicitly labelled Bilu–Hanrot–Voutier (2001, Theorem 1.4) hypothesis
       `BHVOddLehmerHyp` for odd Lehmer indices `2ℓ + 1 ≥ 31` (`ℓ ≥ 15`), proves
       `pronicSeq y M ℓ ≠ ±1` and `(Ψ * Φ^ℓ).y ≠ ±1` for EVERY `k ≥ 1` and EVERY `ℓ ≥ 1`
       with ZERO Wieferich condition.
-/

namespace GoormaghtighH2PronicCompleteBHV

open GoormaghtighQuadBridge
open GoormaghtighH2RuleB
open GoormaghtighH2PronicUniversal

/-! ## 1. Odd-Index Lehmer Sequence & Exact Identification with `pronicSeq` -/

/-- Odd-index Lehmer sequence `L_{2ℓ+1}(√R, Q)`:
    `L_1 = 1`, `L_3 = R - Q`, `L_{2(ℓ+2)+1} = (R - 2Q) L_{2(ℓ+1)+1} - Q^2 L_{2ℓ+1}`. -/
def lehmerOddSeq (R Q : ℤ) : ℕ → ℤ
  | 0 => 1
  | 1 => R - Q
  | n + 2 => (R - 2 * Q) * lehmerOddSeq R Q (n + 1) - Q ^ 2 * lehmerOddSeq R Q n

/-- `pronicSeq y M ℓ = (-1)^ℓ * L_{2ℓ+1}(√M, y^2)` for all `ℓ : ℕ`. -/
theorem pronicSeq_eq_neg_one_pow_mul_lehmerOdd (y M : ℤ) :
    ∀ ℓ : ℕ, pronicSeq y M ℓ = (-1 : ℤ) ^ ℓ * lehmerOddSeq M (y ^ 2) ℓ := by
  intro ℓ
  induction ℓ using Nat.strong_induction_on with
  | h ℓ ih =>
    match ℓ with
    | 0 => simp [pronicSeq, lehmerOddSeq]
    | 1 => simp [pronicSeq, lehmerOddSeq]
    | n + 2 =>
      have ih0 := ih n (by omega)
      have ih1 := ih (n + 1) (by omega)
      dsimp only [pronicSeq, lehmerOddSeq]
      rw [ih0, ih1, pow_succ, pow_succ]
      ring

/-! ## 2. Lehmer Non-Degeneracy of `(M, y^2)` for Every `y ≥ 2` -/

/-- `gcd((4y + 1)(y - 1), y^2) = 1` for every `y : ℤ`. -/
theorem pronic_lehmer_coprime (y : ℤ) :
    IsCoprime ((4 * y + 1) * (y - 1)) (y ^ 2) := by
  have h1 : IsCoprime ((4 * y + 1) * (y - 1)) y :=
    ⟨-1, 4 * y - 3, by ring⟩
  exact h1.pow_right

/-- Negative discriminant: `Δ = (4y + 1)(y - 1) - 4y^2 = -(3y + 1) < 0` for `y ≥ 2`. -/
theorem pronic_lehmer_disc_neg {y : ℤ} (hy : 2 ≤ y) :
    (4 * y + 1) * (y - 1) - 4 * y ^ 2 < 0 := by
  have : (4 * y + 1) * (y - 1) - 4 * y ^ 2 = -(3 * y + 1) := by ring
  linarith

/-- Non-degeneracy: `M / y^2 ∉ {0, 1, 2, 3, 4}` (i.e. `M ≠ c * y^2` for `c ∈ {0, 1, 2, 3, 4}`)
    for every `y ≥ 2`. -/
theorem pronic_lehmer_nondeg {y : ℤ} (hy : 2 ≤ y) :
    let M : ℤ := (4 * y + 1) * (y - 1)
    M ≠ 0 ∧ M ≠ y ^ 2 ∧ M ≠ 2 * y ^ 2 ∧ M ≠ 3 * y ^ 2 ∧ M ≠ 4 * y ^ 2 := by
  intro M
  have hM : M = 4 * y ^ 2 - 3 * y - 1 := by dsimp [M]; ring
  have hy2 : 4 ≤ y ^ 2 := by
    have : 0 ≤ (y - 2) * (y + 2) := mul_nonneg (by omega) (by omega)
    linarith
  have hgt3 : 4 ≤ y → 3 * y ^ 2 < M := by
    intro hy4
    have : 0 < (y - 4) * (y + 1) + 3 := by
      have := mul_nonneg (show 0 ≤ y - 4 by omega) (show 0 ≤ y + 1 by omega)
      linarith
    linarith
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · -- M ≠ 0
    by_cases hy4 : 4 ≤ y
    · have := hgt3 hy4; linarith
    · have : y = 2 ∨ y = 3 := by omega
      rcases this with rfl | rfl <;> norm_num [M]
  · -- M ≠ y^2
    by_cases hy4 : 4 ≤ y
    · have := hgt3 hy4; linarith
    · have : y = 2 ∨ y = 3 := by omega
      rcases this with rfl | rfl <;> norm_num [M]
  · -- M ≠ 2 * y^2
    by_cases hy4 : 4 ≤ y
    · have := hgt3 hy4; linarith
    · have : y = 2 ∨ y = 3 := by omega
      rcases this with rfl | rfl <;> norm_num [M]
  · -- M ≠ 3 * y^2
    by_cases hy4 : 4 ≤ y
    · have := hgt3 hy4; linarith
    · have : y = 2 ∨ y = 3 := by omega
      rcases this with rfl | rfl <;> norm_num [M]
  · -- M ≠ 4 * y^2
    linarith

/-! ## 3. Unconditional Closure of `1 ≤ ℓ ≤ 14` for ALL Pronic Bases `y = k(k + 1)` -/

/-- Exact mod-`y^2` congruence: `pronicSeq y ((4y + 1)(y - 1)) ℓ ≡ 1 + 3 * ℓ * y (mod y^2)`
    for EVERY `y : ℤ` and EVERY `ℓ : ℕ`. -/
theorem pronicSeq_mod_y_sq (y : ℤ) :
    ∀ ℓ : ℕ, y ^ 2 ∣ pronicSeq y ((4 * y + 1) * (y - 1)) ℓ - (1 + 3 * (ℓ : ℤ) * y) := by
  intro ℓ
  induction ℓ using Nat.strong_induction_on with
  | h ℓ ih =>
    match ℓ with
    | 0 =>
      simp [pronicSeq]
    | 1 =>
      refine ⟨-3, ?_⟩
      simp [pronicSeq]; ring
    | n + 2 =>
      set M : ℤ := (4 * y + 1) * (y - 1)
      obtain ⟨q1, hq1⟩ := ih (n + 1) (by omega)
      have hq1' : pronicSeq y M (n + 1) - (1 + 3 * ((n + 1 : ℕ) : ℤ) * y) = y ^ 2 * q1 := hq1
      have h2yM : 2 * y ^ 2 - M = -2 * y ^ 2 + (3 * y + 1) := by dsimp [M]; ring
      change y ^ 2 ∣ pronicSeq y M (n + 2) - (1 + 3 * ((n + 2 : ℕ) : ℤ) * y)
      refine ⟨(3 * y + 1) * q1 - 2 * pronicSeq y M (n + 1) + 9 * ((n : ℤ) + 1) -
          y ^ 2 * pronicSeq y M n, ?_⟩
      dsimp only [pronicSeq]
      push_cast at hq1' ⊢
      linear_combination (3 * y + 1) * hq1' + pronicSeq y M (n + 1) * h2yM

/-- For EVERY `y ≥ 43` and EVERY `1 ≤ ℓ ≤ 14`, `pronicSeq y ((4y + 1)(y - 1)) ℓ ≠ ±1`. -/
theorem pronicSeq_ne_pm_one_of_le_14_of_ge_43 {y : ℤ} {ℓ : ℕ}
    (hy : 43 ≤ y) (hℓ1 : 1 ≤ ℓ) (hℓ14 : ℓ ≤ 14) :
    pronicSeq y ((4 * y + 1) * (y - 1)) ℓ ≠ 1 ∧
    pronicSeq y ((4 * y + 1) * (y - 1)) ℓ ≠ -1 := by
  have hmod := pronicSeq_mod_y_sq y ℓ
  constructor
  · intro h1
    rw [h1] at hmod
    obtain ⟨q, hq⟩ := hmod
    have hmul : y * (y * q + 3 * (ℓ : ℤ)) = 0 := by linear_combination -hq
    have h0 : y * q + 3 * (ℓ : ℤ) = 0 := (mul_eq_zero.mp hmul).resolve_left (by omega)
    have hdvd : y ∣ 3 * (ℓ : ℤ) := ⟨-q, by linarith⟩
    have hle : y ≤ 3 * (ℓ : ℤ) := Int.le_of_dvd (by omega) hdvd
    omega
  · intro hm1
    rw [hm1] at hmod
    obtain ⟨q, hq⟩ := hmod
    have hdvd : y ∣ (2 : ℤ) := ⟨-(y * q + 3 * (ℓ : ℤ)), by linear_combination -hq⟩
    have hle : y ≤ 2 := Int.le_of_dvd (by omega) hdvd
    omega

/-- Decidable check for the 6 small pronic bases `y ∈ {2, 6, 12, 20, 30, 42}` (`1 ≤ k ≤ 6`)
    across all `1 ≤ ℓ ≤ 14`. -/
private def smallPronicsOk : Bool :=
  ([2, 6, 12, 20, 30, 42] : List ℤ).all fun y =>
    let M : ℤ := (4 * y + 1) * (y - 1)
    (List.range 14).all fun j =>
      let val := pronicSeq y M (j + 1)
      decide (val ≠ 1 ∧ val ≠ -1)

private theorem smallPronicsOk_true : smallPronicsOk = true := by decide

/-- **100% Unconditional Closure of `1 ≤ ℓ ≤ 14`** for EVERY pronic base `y = k(k + 1)` (`k ≥ 1`). -/
theorem h2_pronic_le_14_unconditional {k ℓ : ℕ} (hk : 1 ≤ k) (hℓ1 : 1 ≤ ℓ) (hℓ14 : ℓ ≤ 14) :
    let y : ℤ := (k : ℤ) * ((k : ℤ) + 1)
    let M : ℤ := (4 * y + 1) * (y - 1)
    pronicSeq y M ℓ ≠ 1 ∧ pronicSeq y M ℓ ≠ -1 := by
  intro y M
  by_cases hk7 : 7 ≤ k
  · have hy43 : 43 ≤ y := by
      dsimp [y]
      have : 7 * 8 ≤ (k : ℤ) * ((k : ℤ) + 1) :=
        mul_le_mul (by omega) (by omega) (by omega) (by omega)
      omega
    exact pronicSeq_ne_pm_one_of_le_14_of_ge_43 hy43 hℓ1 hℓ14
  · have hmem_y : y ∈ ([2, 6, 12, 20, 30, 42] : List ℤ) := by
      have : k = 1 ∨ k = 2 ∨ k = 3 ∨ k = 4 ∨ k = 5 ∨ k = 6 := by omega
      rcases this with rfl | rfl | rfl | rfl | rfl | rfl <;> simp [y]
    have hj_mem : ℓ - 1 ∈ List.range 14 := List.mem_range.mpr (by omega)
    have h1 := List.all_eq_true.mp smallPronicsOk_true y hmem_y
    have h2 := List.all_eq_true.mp h1 (ℓ - 1) hj_mem
    have hℓeq : (ℓ - 1) + 1 = ℓ := by omega
    rw [hℓeq] at h2
    exact of_decide_eq_true h2

/-! ## 4. Complete Closure of ALL Pronic Bases `y = k(k + 1)` (`k ≥ 1`, `ℓ ≥ 1`, Zero Wieferich Caveat) -/

/-- Explicitly labelled hypothesis for **Bilu–Hanrot–Voutier (2001, Theorem 1.4)** on odd-index
    Lehmer sequences: every coprime, negative-discriminant, non-degenerate Lehmer pair `(R, Q)` with `Q ≠ 0`
    satisfies `|L_{2ℓ+1}(√R, Q)| > 1` (i.e. `L_{2ℓ+1} ≠ ±1`) for every `ℓ ≥ 15` (`2ℓ + 1 ≥ 31`). -/
structure BHVOddLehmerHyp : Prop where
  odd_ne_pm_one : ∀ (R Q : ℤ) (ℓ : ℕ),
    IsCoprime R Q →
    Q ≠ 0 →
    R - 4 * Q < 0 →
    (R ≠ 0 ∧ R ≠ Q ∧ R ≠ 2 * Q ∧ R ≠ 3 * Q ∧ R ≠ 4 * Q) →
    15 ≤ ℓ →
    lehmerOddSeq R Q ℓ ≠ 1 ∧ lehmerOddSeq R Q ℓ ≠ -1

/-- **Complete Pronic Closure (Zero Wieferich Exception)**:
    Modulo `BHVOddLehmerHyp` (for `ℓ ≥ 15`), for EVERY pronic base `y = k(k + 1)` (`k ≥ 1`)
    and EVERY `ℓ ≥ 1`, `pronicSeq y ((4y + 1)(y - 1)) ℓ ≠ ±1`. -/
theorem h2_pronic_complete_all_k (hBHV : BHVOddLehmerHyp) {k ℓ : ℕ} (hk : 1 ≤ k) (hℓ : 1 ≤ ℓ) :
    let y : ℤ := (k : ℤ) * ((k : ℤ) + 1)
    let M : ℤ := (4 * y + 1) * (y - 1)
    pronicSeq y M ℓ ≠ 1 ∧ pronicSeq y M ℓ ≠ -1 := by
  intro y M
  by_cases hℓ14 : ℓ ≤ 14
  · exact h2_pronic_le_14_unconditional hk hℓ hℓ14
  · have hy2 : 2 ≤ y := by
      dsimp [y]
      have : 1 * 2 ≤ (k : ℤ) * ((k : ℤ) + 1) :=
        mul_le_mul (by omega) (by omega) (by omega) (by omega)
      omega
    have hL := hBHV.odd_ne_pm_one M (y ^ 2) ℓ
      (pronic_lehmer_coprime y) (pow_ne_zero 2 (by omega : y ≠ 0))
      (pronic_lehmer_disc_neg hy2) (pronic_lehmer_nondeg hy2) (by omega)
    rw [pronicSeq_eq_neg_one_pow_mul_lehmerOdd]
    have hsign : (-1 : ℤ) ^ ℓ = 1 ∨ (-1 : ℤ) ^ ℓ = -1 := by
      rcases Nat.even_or_odd ℓ with ⟨m, rfl⟩ | ⟨m, rfl⟩
      · left; rw [show m + m = 2 * m by omega, pow_mul]; norm_num
      · right; rw [pow_succ, pow_mul]; norm_num
    rcases hsign with hs | hs <;> rw [hs]
    · exact ⟨by simpa using hL.1, by simpa using hL.2⟩
    · constructor
      · intro h; exact hL.2 (by linarith)
      · intro h; exact hL.1 (by linarith)

/-- **Complete Pronic Closure (`QuadElt` Form — Zero Wieferich Exception)**:
    Drops directly into Track B for EVERY `k ≥ 1` and EVERY `ℓ ≥ 1` (including `p = 3511` and
    all unknown Wieferich primes). -/
theorem h2_pronic_quadElt_complete_all_k (hBHV : BHVOddLehmerHyp) {k ℓ : ℕ} {s : ℤ}
    (hk : 1 ≤ k) (hℓ : 1 ≤ ℓ) {Ψ Φ : QuadElt}
    (hΨ0 : Ψ.y = 1)
    (hΨ1 : (QuadElt.mul 1 s Ψ Φ).y =
      ((k : ℤ) * ((k : ℤ) + 1)) ^ 2 - (2 * (k : ℤ) + 1) ^ 2 * ((k : ℤ) * ((k : ℤ) + 1) - 1))
    (hTr : 2 * Φ.x + Φ.y =
      2 * ((k : ℤ) * ((k : ℤ) + 1)) ^ 2 - (2 * (k : ℤ) + 1) ^ 2 * ((k : ℤ) * ((k : ℤ) + 1) - 1))
    (hN : Φ.x ^ 2 + Φ.x * Φ.y + s * Φ.y ^ 2 = ((k : ℤ) * ((k : ℤ) + 1)) ^ 4) :
    (QuadElt.mul 1 s Ψ (powElt 1 s Φ ℓ)).y ≠ 1 ∧
    (QuadElt.mul 1 s Ψ (powElt 1 s Φ ℓ)).y ≠ -1 := by
  have h4y : (2 * (k : ℤ) + 1) ^ 2 = 4 * ((k : ℤ) * ((k : ℤ) + 1)) + 1 := by ring
  rw [h4y] at hΨ1 hTr
  rw [quadElt_pow_eq_pronicSeq hΨ0 hΨ1 hTr hN ℓ]
  exact h2_pronic_complete_all_k hBHV hk hℓ

#print axioms pronicSeq_eq_neg_one_pow_mul_lehmerOdd
#print axioms pronic_lehmer_coprime
#print axioms pronic_lehmer_disc_neg
#print axioms pronic_lehmer_nondeg
#print axioms pronicSeq_mod_y_sq
#print axioms h2_pronic_le_14_unconditional
#print axioms h2_pronic_complete_all_k
#print axioms h2_pronic_quadElt_complete_all_k

end GoormaghtighH2PronicCompleteBHV
