/-
  Wall 2 concrete `t = 9, 10, 11` Chabauty–Coleman certificates
  (`namespace Wall2T9T10T11ColemanCert`).

  Standalone, Mathlib-only Lean 4 formalization of the three `curve_A` slices:
  - **`t = 9`** (`C_9 : v^2 = f_9(u)`, genus 8, rank 4, `p = 5`,
    `drafts/t9_coleman_pari.{gp,log}`):
      * **Honesty label**: `GRH=0` via GHA run `50854840015`
        (`drafts/delta_certify_verdict.md`, `slot.log` sha256
        `ead2820ff6d28b297cbf1a6e4d07b5bfa137ac72855540cf09bcc0df99bc5b24`,
        `bnfcertify=1`, `clgp=2`, `fu=8`). The raw `slot.log` is not banked locally,
        and the local `t9_coleman_pari.log` conservatively prints `GRH=1`.
      * All 7 residue disks of `C_9(F_5)` closed (`∞`, `(0, ±65536)` simple zeros,
        `(3, ±2)` and `(4, ±2)` via 2-diff Strassmann det on `(w1, w2)` with `v_5(det)=1`).
  - **`t = 10`** (`C_10 : v^2 = f_10(u)`, genus 9, rank 2, `p = 5`,
    `drafts/t10_coleman_pari.{gp,log}`):
      * **Honesty label**: `GRH=0` via `drafts/poitou_d2_t10_grh0_aggregate.log`
        (`16/16` shards: 14 GHA + local s03/s09, `MARGIN = +0.317007`, `bad = 0`,
        paired with `drafts/delta_unit_legendre_t10_20261220.log`, `dunit_hi=0`,
        `EXIT:0`, proving `2 ∤ h_{K_10}` unconditionally). The earlier local
        `t10_coleman_pari.log` conservatively prints `GRH=1 (t10_selmer certify=0)`.
      * All 3 residue disks of `C_10(F_5)` closed (`∞`, `(0, ±4^9)` simple zeros via `w7`).
  - **`t = 11`** (`C_11 : v^2 = f_11(u)`, genus 10, rank 4, `p = 7`,
    `drafts/t11_coleman_pari.{gp,log}`):
      * **Honesty label**: `GRH=0` via `drafts/poitou_d2_t11_grh0_aggregate.log`
        (`80/80` GHA shards, `MARGIN = +0.128845`, `bad = 0`, paired with
        `drafts/delta_unit_legendre_t11_20261220.log`, `dunit_hi=0`, `EXIT:0`,
        proving `2 ∤ h_{K_11}` unconditionally). The earlier local
        `t11_coleman_pari.log` conservatively prints `GRH=1 (t11_selmer certify=0)`.
      * All 11 residue disks of `C_11(F_7)` closed (`∞`, `(0, ±4^10)` simple zeros,
        `(1, ±3)` via single `w4` with `v_7(I)=1, v_7(d)≥1`, `(2, ±3)` via single `w1`
        with `v_7(I)=1, v_7(d)≥1`, `(3, ±1)` and `(4, ±3)` via 2-diff det `(w1, w2)`).

  Zero `sorry`, zero warnings, strictly standard axioms
  (`propext`, `Classical.choice`, `Quot.sound`).
-/

import Mathlib.NumberTheory.Padics.PadicIntegers
import Mathlib.NumberTheory.Padics.PadicVal.Basic
import Mathlib.LinearAlgebra.LinearIndependent.Defs
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.Data.Rat.Defs
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.LinearCombination

namespace Wall2T9T10T11ColemanCert

open scoped BigOperators

/-! ### Section 1: Self-contained Strassmann, involution, annihilation, and rank-4 core -/

instance instFactPrime5 : Fact (Nat.Prime 5) := ⟨Nat.prime_five⟩
instance instFactPrime7 : Fact (Nat.Prime 7) := ⟨by decide⟩

/-- The prime `p` cast to `ℤ_[p]` is nonzero. -/
theorem prime_cast_ne_zero (p : ℕ) [hp : Fact p.Prime] : (p : ℤ_[p]) ≠ 0 := by
  intro h
  have hq : (p : ℚ_[p]) = 0 := by
    have := congrArg (fun x : ℤ_[p] => (x : ℚ_[p])) h
    simpa using this
  exact Nat.cast_ne_zero.mpr hp.out.ne_zero hq

/-- Negation preserves non-divisibility by `p` in `ℤ_[p]`. -/
theorem not_dvd_p_neg {p : ℕ} [Fact p.Prime] {x : ℤ_[p]}
    (hx : ¬ ((p : ℤ_[p]) ∣ x)) : ¬ ((p : ℤ_[p]) ∣ -x) := by
  intro h
  exact hx (by simpa using dvd_neg.mp h)

/-- An integer not divisible by `p` is not divisible by `p` in `ℤ_[p]`. -/
theorem not_dvd_p_of_int_not_dvd {p : ℕ} [Fact p.Prime] {a : ℤ}
    (ha : ¬ ((p : ℤ) ∣ a)) : ¬ ((p : ℤ_[p]) ∣ (a : ℤ_[p])) := by
  intro h
  rw [← PadicInt.norm_lt_one_iff_dvd, PadicInt.norm_int_lt_one_iff_dvd] at h
  exact ha h

/-- Lifting non-divisibility by `p` across congruence mod `p` in `ℤ_[p]`. -/
theorem not_dvd_p_of_congr_int {p : ℕ} [Fact p.Prime] {x : ℤ_[p]} {a : ℤ}
    (hcongr : (p : ℤ_[p]) ∣ x - (a : ℤ_[p]))
    (ha : ¬ ((p : ℤ) ∣ a)) : ¬ ((p : ℤ_[p]) ∣ x) := by
  intro hx
  apply not_dvd_p_of_int_not_dvd (p := p) ha
  have hsub : (p : ℤ_[p]) ∣ x - (x - (a : ℤ_[p])) := dvd_sub hx hcongr
  simpa using hsub

/-- Lifting divisibility by `p` across congruence mod `p` in `ℤ_[p]`. -/
theorem dvd_p_of_congr_int {p : ℕ} [Fact p.Prime] {x : ℤ_[p]} {a : ℤ}
    (hcongr : (p : ℤ_[p]) ∣ x - (a : ℤ_[p]))
    (ha : (p : ℤ) ∣ a) : (p : ℤ_[p]) ∣ x := by
  have ha' : (p : ℤ_[p]) ∣ (a : ℤ_[p]) := by
    obtain ⟨q, hq⟩ := ha
    exact ⟨q, by rw [hq]; push_cast; ring⟩
  have := dvd_add hcongr ha'
  simpa using this

/-- Lifting non-divisibility of a 2x2 determinant `a₀*dB - b₀*dA` mod `p` in `ℤ_[p]`. -/
theorem not_dvd_p_det_of_congr {p : ℕ} [Fact p.Prime]
    {a₀ b₀ dA dB : ℤ_[p]} {a₀' b₀' dA' dB' : ℤ}
    (ha : (p : ℤ_[p]) ∣ a₀ - (a₀' : ℤ_[p]))
    (hb : (p : ℤ_[p]) ∣ b₀ - (b₀' : ℤ_[p]))
    (hdA : (p : ℤ_[p]) ∣ dA - (dA' : ℤ_[p]))
    (hdB : (p : ℤ_[p]) ∣ dB - (dB' : ℤ_[p]))
    (hdet : ¬ ((p : ℤ) ∣ a₀' * dB' - b₀' * dA')) :
    ¬ ((p : ℤ_[p]) ∣ a₀ * dB - b₀ * dA) := by
  refine not_dvd_p_of_congr_int (a := a₀' * dB' - b₀' * dA') ?_ hdet
  have hdecomp :
      (a₀ * dB - b₀ * dA) - ((a₀' * dB' - b₀' * dA' : ℤ) : ℤ_[p])
      = (a₀ - (a₀' : ℤ_[p])) * dB + (a₀' : ℤ_[p]) * (dB - (dB' : ℤ_[p]))
        - (b₀ - (b₀' : ℤ_[p])) * dA - (b₀' : ℤ_[p]) * (dA - (dA' : ℤ_[p])) := by
    push_cast; ring
  rw [hdecomp]
  exact dvd_sub
    (dvd_sub
      (dvd_add (dvd_mul_of_dvd_left ha dB) (dvd_mul_of_dvd_right hdB _))
      (dvd_mul_of_dvd_left hb dA))
    (dvd_mul_of_dvd_right hdA _)

/-- **Strassmann unique-zero lemma at `0`** (`m = 1` with known zero `F 0 = 0`). -/
theorem strassmann_unique_zero_at_zero {p : ℕ} [Fact p.Prime]
    {F R : ℤ_[p] → ℤ_[p]} {c₁ : ℤ_[p]}
    (_hF0 : F 0 = 0)
    (hF : ∀ w : ℤ_[p], F w = c₁ * w + R w)
    (hc₁ : ¬ ((p : ℤ_[p]) ∣ c₁))
    (hR : ∀ w : ℤ_[p], (p : ℤ_[p]) * w ∣ R w) :
    ∀ w : ℤ_[p], F w = 0 → w = 0 := by
  intro w hw
  rw [hF w] at hw
  obtain ⟨q, hq⟩ := hR w
  have hfac : w * (c₁ + (p : ℤ_[p]) * q) = 0 := by
    calc w * (c₁ + (p : ℤ_[p]) * q) = c₁ * w + (p : ℤ_[p]) * w * q := by ring
      _ = c₁ * w + R w := by rw [hq]
      _ = 0 := hw
  rcases mul_eq_zero.mp hfac with hw0 | hunit
  · exact hw0
  · exfalso
    apply hc₁
    refine ⟨-q, ?_⟩
    linear_combination hunit

/-- **Strassmann no-zero lemma (valuation 1, vanishing derivative mod `p`)**. -/
theorem strassmann_no_zero_val1_deriv0 {p : ℕ} [Fact p.Prime]
    {F R : ℤ_[p] → ℤ_[p]} {u₀ : ℤ_[p]}
    (hF : ∀ w : ℤ_[p], F w = (p : ℤ_[p]) * u₀ + (p : ℤ_[p]) ^ 2 * R w)
    (hu₀ : ¬ ((p : ℤ_[p]) ∣ u₀)) :
    ∀ w : ℤ_[p], F w ≠ 0 := by
  intro w hw
  rw [hF w] at hw
  have hfac : (p : ℤ_[p]) * (u₀ + (p : ℤ_[p]) * R w) = 0 := by
    linear_combination hw
  have hcancel : u₀ + (p : ℤ_[p]) * R w = 0 :=
    (mul_eq_zero.mp hfac).resolve_left (prime_cast_ne_zero p)
  apply hu₀
  refine ⟨-R w, ?_⟩
  linear_combination hcancel

/-- Corollary: valuation-1 no-zero lemma when `p ∣ d` (used for `t = 11` disks `(1,±3),(2,±3)`). -/
theorem strassmann_no_zero_val1_deriv_dvd_p {p : ℕ} [Fact p.Prime]
    {F R : ℤ_[p] → ℤ_[p]} {u₀ d : ℤ_[p]}
    (hF : ∀ w : ℤ_[p],
      F w = (p : ℤ_[p]) * u₀ + (p : ℤ_[p]) * d * w + (p : ℤ_[p]) ^ 2 * R w)
    (hu₀ : ¬ ((p : ℤ_[p]) ∣ u₀))
    (hd : (p : ℤ_[p]) ∣ d) :
    ∀ w : ℤ_[p], F w ≠ 0 := by
  obtain ⟨d', hd'⟩ := hd
  refine strassmann_no_zero_val1_deriv0 (R := fun w => d' * w + R w) ?_ hu₀
  intro w
  rw [hF w, hd']
  ring

/-- **Two-differential Strassmann determinant lemma**. -/
theorem strassmann_two_diff_no_common_zero {p : ℕ} [Fact p.Prime]
    {F_A F_B R_A R_B : ℤ_[p] → ℤ_[p]} {a₀ b₀ d_A d_B : ℤ_[p]}
    (hA : ∀ w : ℤ_[p],
      F_A w = (p : ℤ_[p]) * a₀ + (p : ℤ_[p]) * d_A * w + (p : ℤ_[p]) ^ 2 * R_A w)
    (hB : ∀ w : ℤ_[p],
      F_B w = (p : ℤ_[p]) * b₀ + (p : ℤ_[p]) * d_B * w + (p : ℤ_[p]) ^ 2 * R_B w)
    (hdet : ¬ ((p : ℤ_[p]) ∣ (a₀ * d_B - b₀ * d_A))) :
    ∀ w : ℤ_[p], ¬ (F_A w = 0 ∧ F_B w = 0) := by
  intro w ⟨hwA, hwB⟩
  rw [hA w] at hwA; rw [hB w] at hwB
  have hfacA : (p : ℤ_[p]) * (a₀ + d_A * w + (p : ℤ_[p]) * R_A w) = 0 := by linear_combination hwA
  have hfacB : (p : ℤ_[p]) * (b₀ + d_B * w + (p : ℤ_[p]) * R_B w) = 0 := by linear_combination hwB
  have hcA : a₀ + d_A * w + (p : ℤ_[p]) * R_A w = 0 :=
    (mul_eq_zero.mp hfacA).resolve_left (prime_cast_ne_zero p)
  have hcB : b₀ + d_B * w + (p : ℤ_[p]) * R_B w = 0 :=
    (mul_eq_zero.mp hfacB).resolve_left (prime_cast_ne_zero p)
  apply hdet
  refine ⟨-(d_B * R_A w - d_A * R_B w), ?_⟩
  linear_combination d_B * hcA - d_A * hcB

/-- **Hyperelliptic-involution symmetric determinant lemma** (conjugate disks). -/
theorem strassmann_involution_symmetric {p : ℕ} [Fact p.Prime]
    {F_A' F_B' R_A' R_B' : ℤ_[p] → ℤ_[p]} {a₀ b₀ d_A d_B : ℤ_[p]}
    (hA' : ∀ w : ℤ_[p],
      F_A' w = (p : ℤ_[p]) * (-a₀) + (p : ℤ_[p]) * d_A * w + (p : ℤ_[p]) ^ 2 * R_A' w)
    (hB' : ∀ w : ℤ_[p],
      F_B' w = (p : ℤ_[p]) * (-b₀) + (p : ℤ_[p]) * d_B * w + (p : ℤ_[p]) ^ 2 * R_B' w)
    (hdet : ¬ ((p : ℤ_[p]) ∣ (a₀ * d_B - b₀ * d_A))) :
    ∀ w : ℤ_[p], ¬ (F_A' w = 0 ∧ F_B' w = 0) := by
  refine strassmann_two_diff_no_common_zero hA' hB' ?_
  have heq : (-a₀) * d_B - (-b₀) * d_A = -(a₀ * d_B - b₀ * d_A) := by ring
  rw [heq]; exact not_dvd_p_neg hdet

/-- **Finite-index Chabauty–Coleman annihilation** over any field `K` of char `0`. -/
theorem annihilates_all_of_finite_index
    {J V K : Type*} [AddCommGroup J] [Field K] [CharZero K]
    [AddCommGroup V] [Module K V]
    (L : J →+ V) (r : ℕ) (D : Fin r → J)
    (hfin : ∀ x : J, ∃ (n : ℕ) (c : Fin r → ℤ), n ≠ 0 ∧ n • x = ∑ i, c i • D i)
    (ω : V →ₗ[K] K)
    (hω : ∀ i : Fin r, ω (L (D i)) = 0) :
    ∀ x : J, ω (L x) = 0 := by
  intro x
  obtain ⟨n, c, hn, hnx⟩ := hfin x
  have hmap : ω (L (n • x)) = ω (L (∑ i, c i • D i)) := by rw [hnx]
  rw [map_nsmul, map_nsmul, map_sum, map_sum] at hmap
  have hrhs : ∑ i : Fin r, ω (L (c i • D i)) = 0 :=
    Finset.sum_eq_zero fun i _ => by rw [map_zsmul, map_zsmul, hω i, smul_zero]
  rw [hrhs, nsmul_eq_mul] at hmap
  exact (mul_eq_zero.mp hmap).resolve_left (Nat.cast_ne_zero.mpr hn)

/-- General 4-generator finite-index annihilation lemma (for rank-4 curves `t = 9, 11`). -/
theorem annihilates_4_all_of_finite_index
    {p g : ℕ} [Fact p.Prime] {J : Type*} [AddCommGroup J]
    (L : J →+ (Fin g → ℚ_[p])) (D : Fin 4 → J)
    (hfin : ∀ x : J, ∃ (n : ℕ) (c : Fin 4 → ℤ), n ≠ 0 ∧ n • x = ∑ i, c i • D i)
    (w : Fin g → ℤ_[p])
    (hω : ∀ i : Fin 4, ∑ k : Fin g, (w k : ℚ_[p]) * L (D i) k = 0) :
    ∀ x : J, ∑ k : Fin g, (w k : ℚ_[p]) * L x k = 0 := by
  let ω : (Fin g → ℚ_[p]) →ₗ[ℚ_[p]] ℚ_[p] :=
    { toFun := fun z => ∑ k : Fin g, (w k : ℚ_[p]) * z k
      map_add' := fun z₁ z₂ => by simp [mul_add, Finset.sum_add_distrib]
      map_smul' := fun r z => by
        simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
        exact Finset.sum_congr rfl fun k _ => by ring }
  exact annihilates_all_of_finite_index (V := Fin g → ℚ_[p]) L 4 D hfin ω hω

/-- **Rank-exactness helper**: `K`-linear independence of `L (D i)` implies `ℤ`-linear
independence of `D`. -/
theorem linearIndependent_int_of_linearIndependent_map
    {J V K : Type*} [AddCommGroup J] [Field K] [CharZero K]
    [AddCommGroup V] [Module K V]
    (L : J →+ V) {r : ℕ} (D : Fin r → J)
    (hli : LinearIndependent K (fun i => L (D i))) :
    LinearIndependent ℤ D := by
  rw [Fintype.linearIndependent_iff]
  intro c hc
  have hmap : ∑ i : Fin r, (c i : K) • L (D i) = 0 := by
    have h1 : L (∑ i, c i • D i) = 0 := by rw [hc, map_zero]
    rw [map_sum] at h1
    calc ∑ i : Fin r, (c i : K) • L (D i)
        = ∑ i : Fin r, c i • L (D i) :=
          Finset.sum_congr rfl fun i _ => Int.cast_smul_eq_zsmul K (c i) (L (D i))
      _ = ∑ i : Fin r, L (c i • D i) :=
          Finset.sum_congr rfl fun i _ => (map_zsmul L (c i) (D i)).symm
      _ = 0 := h1
  intro i
  exact Int.cast_eq_zero.mp ((Fintype.linearIndependent_iff.mp hli) (fun j => (c j : K)) hmap i)

/-- **General `r×r` minor rank-exactness lemma** (covers both `r = 2` for `t = 10`
and `r = 4` for `t = 9, 11`): if an `r×r` minor of `(L (D i))` has nonzero determinant
over `ℚ_[p]`, then `D : Fin r → J` are `ℤ`-linearly independent. -/
theorem linearIndependent_int_of_minor_det_ne_zero
    {p g r : ℕ} [Fact p.Prime] {J : Type*} [AddCommGroup J]
    (L : J →+ (Fin g → ℚ_[p])) (D : Fin r → J) (cols : Fin r → Fin g)
    (hdet : (Matrix.of (fun i j : Fin r => L (D j) (cols i))).det ≠ 0) :
    LinearIndependent ℤ D := by
  refine linearIndependent_int_of_linearIndependent_map (K := ℚ_[p]) L D ?_
  rw [Fintype.linearIndependent_iff]
  intro c hc
  let M : Matrix (Fin r) (Fin r) ℚ_[p] := Matrix.of (fun i j => L (D j) (cols i))
  have hmul : M.mulVec c = 0 := by
    funext i
    have := congrFun hc (cols i)
    simp only [M, Matrix.mulVec, dotProduct, Matrix.of_apply, Pi.zero_apply,
               Finset.sum_apply, Pi.smul_apply, smul_eq_mul] at this ⊢
    rw [← this]
    exact Finset.sum_congr rfl fun j _ => by ring
  have hunit : IsUnit M.det := isUnit_iff_ne_zero.mpr hdet
  have hinv := congrArg (M⁻¹.mulVec) hmul
  rw [Matrix.mulVec_mulVec, Matrix.nonsing_inv_mul M hunit, Matrix.one_mulVec,
      Matrix.mulVec_zero] at hinv
  intro i
  exact congrFun hinv i

/-- 4-generator specialization (`r = 4`, for `t = 9, 11`). -/
theorem quad_linearIndependent_of_det4_ne_zero
    {p g : ℕ} [Fact p.Prime] {J : Type*} [AddCommGroup J]
    (L : J →+ (Fin g → ℚ_[p])) (D : Fin 4 → J) (cols : Fin 4 → Fin g)
    (hdet : (Matrix.of (fun i j : Fin 4 => L (D j) (cols i))).det ≠ 0) :
    LinearIndependent ℤ D :=
  linearIndependent_int_of_minor_det_ne_zero L D cols hdet

/-- 2-generator specialization (`r = 2`, for `t = 10`). -/
theorem pair_linearIndependent_of_minor_ne_zero
    {p g : ℕ} [Fact p.Prime] {J : Type*} [AddCommGroup J]
    (L : J →+ (Fin g → ℚ_[p])) (D : Fin 2 → J) (c0 c1 : Fin g)
    (hminor : L (D 0) c0 * L (D 1) c1 - L (D 0) c1 * L (D 1) c0 ≠ 0) :
    LinearIndependent ℤ D := by
  refine linearIndependent_int_of_minor_det_ne_zero L D ![c0, c1] ?_
  intro hz
  apply hminor
  simpa [Matrix.det_fin_two, mul_comm] using hz

/-- Exact integer dot product of length-`n` lists (used for mod-`p^k` orthogonality checks). -/
def dotList : List ℤ → List ℤ → ℤ
  | [], _ => 0
  | _, [] => 0
  | a :: as, b :: bs => a * b + dotList as bs

/-- Explicit 4×4 integer determinant (fast kernel reduction via `norm_num`). -/
def det4Int (a00 a01 a02 a03 a10 a11 a12 a13 a20 a21 a22 a23 a30 a31 a32 a33 : ℤ) : ℤ :=
  a00 * (a11 * (a22 * a33 - a23 * a32) - a12 * (a21 * a33 - a23 * a31) + a13 * (a21 * a32 - a22 * a31))
  - a01 * (a10 * (a22 * a33 - a23 * a32) - a12 * (a20 * a33 - a23 * a30) + a13 * (a20 * a32 - a22 * a30))
  + a02 * (a10 * (a21 * a33 - a23 * a31) - a11 * (a20 * a33 - a23 * a30) + a13 * (a20 * a31 - a21 * a30))
  - a03 * (a10 * (a21 * a32 - a22 * a31) - a11 * (a20 * a32 - a22 * a30) + a12 * (a20 * a31 - a21 * a30))

/-! ### Section 2: `t = 9` (`C_9`, genus 8, rank 4, `p = 5`, `GRH=0` via GHA run `50854840015`)

Honesty note:
- `bnfcertify(K_9)` was certified unconditionally (`GRH=0`, `clgp=2`, `fu=8`) in GHA run
  `50854840015` (see `drafts/delta_certify_verdict.md`, `slot.log` sha256
  `ead2820ff6d28b297cbf1a6e4d07b5bfa137ac72855540cf09bcc0df99bc5b24`).
- The raw `slot.log` artifact is not banked in this repo; the local
  `drafts/t9_coleman_pari.log` conservatively prints `GRH=1 (certify=0, K9 clgp=2)`.
-/

def f9 (u : ℤ) : ℤ :=
  u ^ 17 + 4 * u ^ 16 + 16 * u ^ 15 + 64 * u ^ 14 + 256 * u ^ 13 + 1024 * u ^ 12
    + 4096 * u ^ 11 + 16384 * u ^ 10 + 65536 * u ^ 9 + 262144 * u ^ 8
    + 1048576 * u ^ 7 + 4194304 * u ^ 6 + 16777216 * u ^ 5 + 67108864 * u ^ 4
    + 268435456 * u ^ 3 + 1073741824 * u ^ 2 + 4294967296 * u + 4294967296

def f9Q (u : ℚ) : ℚ :=
  u ^ 17 + 4 * u ^ 16 + 16 * u ^ 15 + 64 * u ^ 14 + 256 * u ^ 13 + 1024 * u ^ 12
    + 4096 * u ^ 11 + 16384 * u ^ 10 + 65536 * u ^ 9 + 262144 * u ^ 8
    + 1048576 * u ^ 7 + 4194304 * u ^ 6 + 16777216 * u ^ 5 + 67108864 * u ^ 4
    + 268435456 * u ^ 3 + 1073741824 * u ^ 2 + 4294967296 * u + 4294967296

def f9Mod (p : ℕ) (u : ZMod p) : ZMod p :=
  u ^ 17 + 4 * u ^ 16 + 16 * u ^ 15 + 64 * u ^ 14 + 256 * u ^ 13 + 1024 * u ^ 12
    + 4096 * u ^ 11 + 16384 * u ^ 10 + 65536 * u ^ 9 + 262144 * u ^ 8
    + 1048576 * u ^ 7 + 4194304 * u ^ 6 + 16777216 * u ^ 5 + 67108864 * u ^ 4
    + 268435456 * u ^ 3 + 1073741824 * u ^ 2 + 4294967296 * u + 4294967296

theorem t9_goormaghtigh_to_C9 {x y : ℤ}
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 18, y ^ i) :
    (65536 * (2 * x + 1)) ^ 2 = f9 (4 * y) := by
  simp only [Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, zero_add] at h
  unfold f9
  linear_combination 17179869184 * h

theorem t9_goormaghtigh_to_C9_Q {x y : ℕ}
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 18, y ^ i) :
    ((65536 * (2 * (x : ℤ) + 1) : ℤ) : ℚ) ^ 2 = f9Q ((4 * (y : ℤ) : ℤ) : ℚ) := by
  have hz : (x : ℤ) ^ 2 + (x : ℤ) + 1 = ∑ i ∈ Finset.range 18, (y : ℤ) ^ i := by
    exact_mod_cast h
  have hq := congrArg (fun z : ℤ => (z : ℚ)) (t9_goormaghtigh_to_C9 hz)
  unfold f9 at hq; unfold f9Q
  simpa using hq

theorem known_affine_pts_on_C9 : f9 0 = 65536 ^ 2 ∧ f9 0 = (-65536) ^ 2 := by
  unfold f9; norm_num

/-- Exact rational cyclotomic divisors `D3, D6, D9` verified on `C_9`. -/
theorem t9_D3_on_C9 (u : ℤ) :
    f9 u - (16384 * (2 * u + 4)) ^ 2
      = (u ^ 2 + 4 * u + 16)
        * (u ^ 15 + 64 * u ^ 12 + 4096 * u ^ 9 + 262144 * u ^ 6 + 16777216 * u ^ 3) := by
  unfold f9; ring

theorem t9_D6_on_C9 (u : ℤ) :
    f9 u - (16384 * (2 * u - 4)) ^ 2
      = (u ^ 2 - 4 * u + 16)
        * (u ^ 15 + 8 * u ^ 14 + 32 * u ^ 13 + 64 * u ^ 12
          + 4096 * u ^ 9 + 32768 * u ^ 8 + 131072 * u ^ 7 + 262144 * u ^ 6
          + 16777216 * u ^ 3 + 134217728 * u ^ 2 + 536870912 * u) := by
  unfold f9; ring

theorem t9_D9_on_C9 (u : ℤ) :
    f9 u - (2048 * u ^ 3 + 65536) ^ 2
      = (u ^ 6 + 64 * u ^ 3 + 4096)
        * (u ^ 11 + 4 * u ^ 10 + 16 * u ^ 9 + 262144 * u ^ 2 + 1048576 * u) := by
  unfold f9; ring

theorem no_t9_goormaghtigh_of_C9_affine
    (hC9 : ∀ u v : ℚ, v ^ 2 = f9Q u → u = 0)
    {x y : ℕ} (hy : 0 < y)
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 18, y ^ i) : False := by
  have hu0 : ((4 * (y : ℤ) : ℤ) : ℚ) = 0 := hC9 _ _ (t9_goormaghtigh_to_C9_Q h)
  have hy0 : (y : ℚ) = 0 := by
    have : (4 : ℚ) * (y : ℚ) = 0 := by simpa using hu0
    linarith
  exact (Nat.cast_ne_zero.mpr (Nat.ne_of_gt hy)) hy0

theorem no_t9_raw_of_C9_affine
    (hC9 : ∀ u v : ℚ, v ^ 2 = f9Q u → u = 0)
    {x y : ℕ} (hy : 2 ≤ y)
    (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 18 - 1) : False := by
  have hgeom : (y - 1) * ∑ i ∈ Finset.range 18, y ^ i = y ^ 18 - 1 := by
    have h1 : 1 ≤ y := by omega
    have h1p : 1 ≤ y ^ 18 := Nat.one_le_pow 18 y (by omega)
    simp only [Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, zero_add]
    zify [h1, h1p]; ring
  have hsum : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 18, y ^ i :=
    Nat.eq_of_mul_eq_mul_left (by omega : 0 < y - 1) (h.trans hgeom.symm)
  exact no_t9_goormaghtigh_of_C9_affine hC9 (by omega) hsum

theorem f9Mod5_ne_zero : ∀ u : ZMod 5, f9Mod 5 u ≠ 0 := by decide

theorem f9HomMod5_eq_zero :
    ∀ a b : ZMod 5,
      a ^ 17 + 4 * a ^ 16 * b + 16 * a ^ 15 * b ^ 2 + 64 * a ^ 14 * b ^ 3
        + 256 * a ^ 13 * b ^ 4 + 1024 * a ^ 12 * b ^ 5 + 4096 * a ^ 11 * b ^ 6
        + 16384 * a ^ 10 * b ^ 7 + 65536 * a ^ 9 * b ^ 8 + 262144 * a ^ 8 * b ^ 9
        + 1048576 * a ^ 7 * b ^ 10 + 4194304 * a ^ 6 * b ^ 11 + 16777216 * a ^ 5 * b ^ 12
        + 67108864 * a ^ 4 * b ^ 13 + 268435456 * a ^ 3 * b ^ 14
        + 1073741824 * a ^ 2 * b ^ 15 + 4294967296 * a * b ^ 16 + 4294967296 * b ^ 17 = 0 →
      a = 0 ∧ b = 0 := by decide

/-- **Unconditional**: `f_9(u) ≠ 0` for all `u : ℚ` (no rational Weierstrass points). -/
theorem f9Q_ne_zero (u : ℚ) : f9Q u ≠ 0 := by
  intro hu
  set a : ℤ := u.num
  set b : ℤ := (u.den : ℤ)
  have hbQ_ne : (b : ℚ) ≠ 0 := Int.cast_ne_zero.mpr (Int.natCast_ne_zero.mpr u.den_ne_zero)
  have hu_eq : u = (a : ℚ) / (b : ℚ) := (Rat.num_div_den u).symm
  have hhomQ :
      (a : ℚ) ^ 17 + 4 * (a : ℚ) ^ 16 * (b : ℚ) + 16 * (a : ℚ) ^ 15 * (b : ℚ) ^ 2
        + 64 * (a : ℚ) ^ 14 * (b : ℚ) ^ 3 + 256 * (a : ℚ) ^ 13 * (b : ℚ) ^ 4
        + 1024 * (a : ℚ) ^ 12 * (b : ℚ) ^ 5 + 4096 * (a : ℚ) ^ 11 * (b : ℚ) ^ 6
        + 16384 * (a : ℚ) ^ 10 * (b : ℚ) ^ 7 + 65536 * (a : ℚ) ^ 9 * (b : ℚ) ^ 8
        + 262144 * (a : ℚ) ^ 8 * (b : ℚ) ^ 9 + 1048576 * (a : ℚ) ^ 7 * (b : ℚ) ^ 10
        + 4194304 * (a : ℚ) ^ 6 * (b : ℚ) ^ 11 + 16777216 * (a : ℚ) ^ 5 * (b : ℚ) ^ 12
        + 67108864 * (a : ℚ) ^ 4 * (b : ℚ) ^ 13 + 268435456 * (a : ℚ) ^ 3 * (b : ℚ) ^ 14
        + 1073741824 * (a : ℚ) ^ 2 * (b : ℚ) ^ 15 + 4294967296 * (a : ℚ) * (b : ℚ) ^ 16
        + 4294967296 * (b : ℚ) ^ 17 = 0 := by
    rw [hu_eq] at hu; unfold f9Q at hu; field_simp [hbQ_ne] at hu; linarith
  have hhomZ :
      a ^ 17 + 4 * a ^ 16 * b + 16 * a ^ 15 * b ^ 2 + 64 * a ^ 14 * b ^ 3
        + 256 * a ^ 13 * b ^ 4 + 1024 * a ^ 12 * b ^ 5 + 4096 * a ^ 11 * b ^ 6
        + 16384 * a ^ 10 * b ^ 7 + 65536 * a ^ 9 * b ^ 8 + 262144 * a ^ 8 * b ^ 9
        + 1048576 * a ^ 7 * b ^ 10 + 4194304 * a ^ 6 * b ^ 11 + 16777216 * a ^ 5 * b ^ 12
        + 67108864 * a ^ 4 * b ^ 13 + 268435456 * a ^ 3 * b ^ 14
        + 1073741824 * a ^ 2 * b ^ 15 + 4294967296 * a * b ^ 16 + 4294967296 * b ^ 17 = 0 := by
    exact_mod_cast hhomQ
  have hmod5 :
      (a : ZMod 5) ^ 17 + 4 * (a : ZMod 5) ^ 16 * (b : ZMod 5)
        + 16 * (a : ZMod 5) ^ 15 * (b : ZMod 5) ^ 2 + 64 * (a : ZMod 5) ^ 14 * (b : ZMod 5) ^ 3
        + 256 * (a : ZMod 5) ^ 13 * (b : ZMod 5) ^ 4 + 1024 * (a : ZMod 5) ^ 12 * (b : ZMod 5) ^ 5
        + 4096 * (a : ZMod 5) ^ 11 * (b : ZMod 5) ^ 6 + 16384 * (a : ZMod 5) ^ 10 * (b : ZMod 5) ^ 7
        + 65536 * (a : ZMod 5) ^ 9 * (b : ZMod 5) ^ 8 + 262144 * (a : ZMod 5) ^ 8 * (b : ZMod 5) ^ 9
        + 1048576 * (a : ZMod 5) ^ 7 * (b : ZMod 5) ^ 10
        + 4194304 * (a : ZMod 5) ^ 6 * (b : ZMod 5) ^ 11
        + 16777216 * (a : ZMod 5) ^ 5 * (b : ZMod 5) ^ 12
        + 67108864 * (a : ZMod 5) ^ 4 * (b : ZMod 5) ^ 13
        + 268435456 * (a : ZMod 5) ^ 3 * (b : ZMod 5) ^ 14
        + 1073741824 * (a : ZMod 5) ^ 2 * (b : ZMod 5) ^ 15
        + 4294967296 * (a : ZMod 5) * (b : ZMod 5) ^ 16
        + 4294967296 * (b : ZMod 5) ^ 17 = 0 := by
    have := congrArg (fun z : ℤ => (z : ZMod 5)) hhomZ; simpa using this
  obtain ⟨ha5, hb5⟩ := f9HomMod5_eq_zero (a : ZMod 5) (b : ZMod 5) hmod5
  have hd_na : 5 ∣ a.natAbs :=
    Int.natCast_dvd_natCast.mp (by simpa using (ZMod.intCast_zmod_eq_zero_iff_dvd a 5).mp ha5)
  have hd_nb : 5 ∣ u.den :=
    Int.natCast_dvd_natCast.mp ((ZMod.intCast_zmod_eq_zero_iff_dvd b 5).mp hb5)
  have h5gcd : 5 ∣ Nat.gcd a.natAbs u.den := Nat.dvd_gcd hd_na hd_nb
  rw [u.reduced] at h5gcd; norm_num at h5gcd

def t9JCard5 : ℕ := 450879
def t9JCard7 : ℕ := 11856980

theorem t9_torsion_gcd_eq_one : Nat.gcd t9JCard5 t9JCard7 = 1 := by
  unfold t9JCard5 t9JCard7; decide

theorem t9_orbit_orders_dvd_card :
    150293 ∣ t9JCard5 ∧ 450879 ∣ t9JCard5 ∧ 34683 ∣ t9JCard5 := by
  unfold t9JCard5; norm_num

/-- Complete `#C_9(F_5) = 7` (6 affine + `∞`, zero Weierstrass points!). -/
def t9AffinePts5 : List (ZMod 5 × ZMod 5) :=
  [(0, 1), (0, 4), (3, 2), (3, 3), (4, 2), (4, 3)]

theorem t9AffinePts5_complete :
    t9AffinePts5.length = 6 ∧
    ∀ u v : ZMod 5, v ^ 2 = f9Mod 5 u ↔ (u, v) ∈ t9AffinePts5 :=
  ⟨by decide, by decide⟩

theorem t9_known_reduction_5 :
    (65536 : ZMod 5) = 1 ∧ (-65536 : ZMod 5) = 4 ∧
    ((0 : ZMod 5), (1 : ZMod 5)) ∈ t9AffinePts5 ∧
    ((0 : ZMod 5), (4 : ZMod 5)) ∈ t9AffinePts5 ∧
    ((3 : ZMod 5), (2 : ZMod 5)) ∈ t9AffinePts5 ∧
    ((3 : ZMod 5), (3 : ZMod 5)) ∈ t9AffinePts5 ∧
    ((4 : ZMod 5), (2 : ZMod 5)) ∈ t9AffinePts5 ∧
    ((4 : ZMod 5), (3 : ZMod 5)) ∈ t9AffinePts5 := by decide

/-! #### `t = 9` exact mod-`5^5` Coleman matrix `[D0, D3, D6, D9]`, `4×4` minor, and `(3,±2),(4,±2)` dets -/

def t9_L : Fin 4 → List ℤ
  | 0 => [2*5 + 2*5^2 + 4*5^3, 3*5 + 4*5^2 + 2*5^4, 3*5 + 5^2 + 2*5^3 + 4*5^4, 5 + 3*5^2 + 4*5^3 + 3*5^4, 3*5 + 5^4, 3*5 + 2*5^2 + 4*5^3 + 4*5^4, 3*5 + 3*5^2 + 5^3 + 5^4, 5 + 3*5^3 + 3*5^4]
  | 1 => [4*5 + 4*5^2 + 3*5^3, 3*5 + 5^2 + 2*5^4, 4*5 + 2*5^3 + 2*5^4, 3*5^2 + 4*5^3 + 5^4, 2*5 + 3*5^2 + 2*5^3 + 3*5^4, 4*5 + 4*5^2 + 3*5^3 + 2*5^4, 5^2 + 4*5^3 + 5^4, 2*5 + 2*5^2 + 2*5^3 + 3*5^4]
  | 2 => [3*5 + 3*5^2 + 4*5^3 + 4*5^4, 4*5 + 4*5^2, 3*5 + 4*5^2 + 3*5^3 + 2*5^4, 3*5 + 3*5^2 + 2*5^3 + 2*5^4, 5 + 2*5^2 + 4*5^3 + 3*5^4, 4*5 + 4*5^3 + 4*5^4, 3*5 + 3*5^2, 5^2 + 3*5^3 + 4*5^4]
  | 3 => [3*5 + 4*5^2 + 5^3, 4*5 + 3*5^2 + 4*5^3 + 3*5^4, 4*5 + 2*5^2 + 3*5^3 + 5^4, 4*5 + 2*5^2 + 4*5^4, 4*5 + 5^2 + 5^3 + 5^4, 2*5 + 3*5^2 + 4*5^3, 5 + 3*5^2, 2*5 + 5^2 + 5^3 + 5^4]

def t9_w : Fin 4 → List ℤ
  | 0 => [4 + 5 + 4*5^3 + 2*5^4, 4 + 2*5 + 5^2 + 3*5^3 + 3*5^4, 5^2 + 3*5^4, 2 + 2*5 + 5^4, 1, 0, 0, 0]
  | 1 => [1 + 2*5^2 + 5^3 + 5^4, 3 + 2*5 + 2*5^2, 2 + 2*5 + 5^4, 5 + 3*5^2 + 2*5^3, 0, 1, 0, 0]
  | 2 => [2 + 5 + 2*5^2 + 3*5^3 + 3*5^4, 3*5 + 3*5^2 + 2*5^3 + 5^4, 3 + 3*5 + 3*5^2 + 2*5^3 + 2*5^4, 4 + 4*5 + 3*5^2 + 4*5^3 + 5^4, 0, 0, 1, 0]
  | 3 => [3 + 3*5 + 2*5^2 + 2*5^3 + 5^4, 3 + 4*5 + 3*5^2 + 2*5^3 + 3*5^4, 3 + 3*5 + 3*5^2 + 4*5^3 + 5^4, 2*5 + 2*5^4, 0, 0, 0, 1]

def t9_minor_4x4 : ℤ :=
  det4Int
    (2*5 + 2*5^2 + 4*5^3)       (3*5 + 4*5^2 + 2*5^4)       (3*5 + 5^2 + 2*5^3 + 4*5^4)   (5 + 3*5^2 + 4*5^3 + 3*5^4)
    (4*5 + 4*5^2 + 3*5^3)       (3*5 + 5^2 + 2*5^4)         (4*5 + 2*5^3 + 2*5^4)         (3*5^2 + 4*5^3 + 5^4)
    (3*5 + 3*5^2 + 4*5^3 + 4*5^4) (4*5 + 4*5^2)             (3*5 + 4*5^2 + 3*5^3 + 2*5^4) (3*5 + 3*5^2 + 2*5^3 + 2*5^4)
    (3*5 + 4*5^2 + 5^3)         (4*5 + 3*5^2 + 4*5^3 + 3*5^4) (4*5 + 2*5^2 + 3*5^3 + 5^4) (4*5 + 2*5^2 + 4*5^4)

/-- Exact `4×4` minor on cols `[0..3]` of `[D0, D3, D6, D9]` has `v_5 = 4`. -/
theorem t9_minor_v5_eq_4 :
    (5 : ℤ) ^ 4 ∣ t9_minor_4x4 ∧ ¬ ((5 : ℤ) ^ 5 ∣ t9_minor_4x4) := by
  unfold t9_minor_4x4 det4Int; norm_num

/-- All 16 orthogonality checks `w_i · L_j ≡ 0 (mod 5^5)`. -/
theorem t9_ortho_mod_5_5 :
    ∀ i j : Fin 4, (5 : ℤ) ^ 5 ∣ dotList (t9_w i) (t9_L j) := by
  intro i j; fin_cases i <;> fin_cases j <;> simp [t9_w, t9_L, dotList]

def t9_w1_0 : ℤ := 4 + 5 + 4 * 5 ^ 3 + 2 * 5 ^ 4
def t9_w4_7 : ℤ := 1

theorem t9_unit_w1_0_int : ¬ ((5 : ℤ) ∣ t9_w1_0) := by unfold t9_w1_0; norm_num
theorem t9_unit_w4_7_int : ¬ ((5 : ℤ) ∣ t9_w4_7) := by unfold t9_w4_7; norm_num

theorem t9_unit_w1_0_padic : ¬ ((5 : ℤ_[5]) ∣ (t9_w1_0 : ℤ_[5])) :=
  not_dvd_p_of_int_not_dvd t9_unit_w1_0_int

theorem t9_unit_w4_7_padic : ¬ ((5 : ℤ_[5]) ∣ (t9_w4_7 : ℤ_[5])) :=
  not_dvd_p_of_int_not_dvd t9_unit_w4_7_int

theorem t9_unit_w1_0_of_congr {c : ℤ_[5]}
    (hc : (5 : ℤ_[5]) ∣ c - (t9_w1_0 : ℤ_[5])) : ¬ ((5 : ℤ_[5]) ∣ c) :=
  not_dvd_p_of_congr_int hc t9_unit_w1_0_int

/-- Exact `(3, ±2)` 2-differential `(w1, w2)` data mod `5^4` (reproduced from `t9_coleman_pari.gp`). -/
def t9_a0_disk3 : ℤ := 1 + 5 ^ 2
def t9_b0_disk3 : ℤ := 3 + 2 * 5 ^ 2
def t9_d1_disk3 : ℤ := 1 + 5 + 4 * 5 ^ 3
def t9_d2_disk3 : ℤ := 1 + 2 * 5 ^ 3

theorem t9_det_disk3_int :
    ¬ ((5 : ℤ) ∣ t9_a0_disk3 * t9_d2_disk3 - t9_b0_disk3 * t9_d1_disk3) := by
  unfold t9_a0_disk3 t9_b0_disk3 t9_d1_disk3 t9_d2_disk3; norm_num

theorem t9_det_disk3_v5_eq_1 :
    (5 : ℤ) ∣ (5 * t9_a0_disk3 * t9_d2_disk3 - 5 * t9_b0_disk3 * t9_d1_disk3) ∧
    ¬ ((5 : ℤ) ^ 2 ∣ (5 * t9_a0_disk3 * t9_d2_disk3 - 5 * t9_b0_disk3 * t9_d1_disk3)) := by
  unfold t9_a0_disk3 t9_b0_disk3 t9_d1_disk3 t9_d2_disk3; norm_num

theorem t9_det_disk3_padic :
    ¬ ((5 : ℤ_[5]) ∣
      ((t9_a0_disk3 * t9_d2_disk3 - t9_b0_disk3 * t9_d1_disk3 : ℤ) : ℤ_[5])) :=
  not_dvd_p_of_int_not_dvd t9_det_disk3_int

theorem t9_det_disk3_of_congr {a₀ b₀ d₁ d₂ : ℤ_[5]}
    (ha : (5 : ℤ_[5]) ∣ a₀ - (t9_a0_disk3 : ℤ_[5]))
    (hb : (5 : ℤ_[5]) ∣ b₀ - (t9_b0_disk3 : ℤ_[5]))
    (hd₁ : (5 : ℤ_[5]) ∣ d₁ - (t9_d1_disk3 : ℤ_[5]))
    (hd₂ : (5 : ℤ_[5]) ∣ d₂ - (t9_d2_disk3 : ℤ_[5])) :
    ¬ ((5 : ℤ_[5]) ∣ a₀ * d₂ - b₀ * d₁) :=
  not_dvd_p_det_of_congr ha hb hd₁ hd₂ t9_det_disk3_int

/-- Exact `(4, ±2)` 2-differential `(w1, w2)` data mod `5^4` (reproduced from `t9_coleman_pari.gp`). -/
def t9_a0_disk4 : ℤ := 4 + 4 * 5 ^ 2
def t9_b0_disk4 : ℤ := 2 * 5 + 2 * 5 ^ 2
def t9_d1_disk4 : ℤ := 4 + 2 * 5 + 3 * 5 ^ 2 + 3 * 5 ^ 3
def t9_d2_disk4 : ℤ := 4 + 2 * 5 + 2 * 5 ^ 3

theorem t9_det_disk4_int :
    ¬ ((5 : ℤ) ∣ t9_a0_disk4 * t9_d2_disk4 - t9_b0_disk4 * t9_d1_disk4) := by
  unfold t9_a0_disk4 t9_b0_disk4 t9_d1_disk4 t9_d2_disk4; norm_num

theorem t9_det_disk4_v5_eq_1 :
    (5 : ℤ) ∣ (5 * t9_a0_disk4 * t9_d2_disk4 - 5 * t9_b0_disk4 * t9_d1_disk4) ∧
    ¬ ((5 : ℤ) ^ 2 ∣ (5 * t9_a0_disk4 * t9_d2_disk4 - 5 * t9_b0_disk4 * t9_d1_disk4)) := by
  unfold t9_a0_disk4 t9_b0_disk4 t9_d1_disk4 t9_d2_disk4; norm_num

theorem t9_det_disk4_padic :
    ¬ ((5 : ℤ_[5]) ∣
      ((t9_a0_disk4 * t9_d2_disk4 - t9_b0_disk4 * t9_d1_disk4 : ℤ) : ℤ_[5])) :=
  not_dvd_p_of_int_not_dvd t9_det_disk4_int

theorem t9_det_disk4_of_congr {a₀ b₀ d₁ d₂ : ℤ_[5]}
    (ha : (5 : ℤ_[5]) ∣ a₀ - (t9_a0_disk4 : ℤ_[5]))
    (hb : (5 : ℤ_[5]) ∣ b₀ - (t9_b0_disk4 : ℤ_[5]))
    (hd₁ : (5 : ℤ_[5]) ∣ d₁ - (t9_d1_disk4 : ℤ_[5]))
    (hd₂ : (5 : ℤ_[5]) ∣ d₂ - (t9_d2_disk4 : ℤ_[5])) :
    ¬ ((5 : ℤ_[5]) ∣ a₀ * d₂ - b₀ * d₁) :=
  not_dvd_p_det_of_congr ha hb hd₁ hd₂ t9_det_disk4_int

/-- All 7 residue disks of `C_9(F_5)`. -/
inductive T9Disk5
  | inf | zeroPos | zeroNeg | threePos | threeNeg | fourPos | fourNeg
  deriving DecidableEq

/-- Minimal explicit obligations for `t = 9` (genus 8, rank 4, `p = 5`,
`GRH=0` via GHA run `50854840015`). -/
structure T9ColemanCertP5 where
  J : Type*
  [instAddCommGroup : AddCommGroup J]
  D : Fin 4 → J   -- [D0, D3, D6, D9]
  L : J →+ (Fin 8 → ℚ_[5])
  finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 4 → ℤ), n ≠ 0 ∧ n • x = ∑ i, c i • D i
  w1 : Fin 8 → ℤ_[5]
  w2 : Fin 8 → ℤ_[5]
  hw1_0_congr : (5 : ℤ_[5]) ∣ w1 0 - (t9_w1_0 : ℤ_[5])
  ann1 : ∀ i : Fin 4, ∑ k : Fin 8, (w1 k : ℚ_[5]) * L (D i) k = 0
  ann2 : ∀ i : Fin 4, ∑ k : Fin 8, (w2 k : ℚ_[5]) * L (D i) k = 0
  ajAff : (u v : ℚ) → v ^ 2 = f9Q u → J
  diskAff : (u v : ℚ) → v ^ 2 = f9Q u → T9Disk5
  not_inf_of_affine : ∀ (u v : ℚ) (h : v ^ 2 = f9Q u), diskAff u v h ≠ T9Disk5.inf
  -- (0, ±65536) via w1
  F_pos : ℤ_[5] → ℤ_[5]
  R_pos : ℤ_[5] → ℤ_[5]
  hF_pos_0 : F_pos 0 = 0
  hF_pos_eq : ∀ w, F_pos w = w1 0 * w + R_pos w
  hR_pos_dvd : ∀ w, (5 : ℤ_[5]) * w ∣ R_pos w
  w_pos : (u v : ℚ) → v ^ 2 = f9Q u → ℤ_[5]
  w_pos_zero_of_ann : ∀ u v h, diskAff u v h = T9Disk5.zeroPos →
    (∑ k : Fin 8, (w1 k : ℚ_[5]) * L (ajAff u v h) k = 0) → F_pos (w_pos u v h) = 0
  u_eq_zero_of_w_pos_zero : ∀ u v h, diskAff u v h = T9Disk5.zeroPos → w_pos u v h = 0 → u = 0
  F_neg : ℤ_[5] → ℤ_[5]
  R_neg : ℤ_[5] → ℤ_[5]
  hF_neg_0 : F_neg 0 = 0
  hF_neg_eq : ∀ w, F_neg w = (-w1 0) * w + R_neg w
  hR_neg_dvd : ∀ w, (5 : ℤ_[5]) * w ∣ R_neg w
  w_neg : (u v : ℚ) → v ^ 2 = f9Q u → ℤ_[5]
  w_neg_zero_of_ann : ∀ u v h, diskAff u v h = T9Disk5.zeroNeg →
    (∑ k : Fin 8, (w1 k : ℚ_[5]) * L (ajAff u v h) k = 0) → F_neg (w_neg u v h) = 0
  u_eq_zero_of_w_neg_zero : ∀ u v h, diskAff u v h = T9Disk5.zeroNeg → w_neg u v h = 0 → u = 0
  -- (3, ±2) via 2-diff det (w1, w2)
  a0_3 : ℤ_[5]
  b0_3 : ℤ_[5]
  d1_3 : ℤ_[5]
  d2_3 : ℤ_[5]
  ha0_3 : (5 : ℤ_[5]) ∣ a0_3 - (t9_a0_disk3 : ℤ_[5])
  hb0_3 : (5 : ℤ_[5]) ∣ b0_3 - (t9_b0_disk3 : ℤ_[5])
  hd1_3 : (5 : ℤ_[5]) ∣ d1_3 - (t9_d1_disk3 : ℤ_[5])
  hd2_3 : (5 : ℤ_[5]) ∣ d2_3 - (t9_d2_disk3 : ℤ_[5])
  FA_3p : ℤ_[5] → ℤ_[5]
  FB_3p : ℤ_[5] → ℤ_[5]
  RA_3p : ℤ_[5] → ℤ_[5]
  RB_3p : ℤ_[5] → ℤ_[5]
  hFA_3p : ∀ w, FA_3p w = (5 : ℤ_[5]) * a0_3 + (5 : ℤ_[5]) * d1_3 * w + (5 : ℤ_[5]) ^ 2 * RA_3p w
  hFB_3p : ∀ w, FB_3p w = (5 : ℤ_[5]) * b0_3 + (5 : ℤ_[5]) * d2_3 * w + (5 : ℤ_[5]) ^ 2 * RB_3p w
  FA_3n : ℤ_[5] → ℤ_[5]
  FB_3n : ℤ_[5] → ℤ_[5]
  RA_3n : ℤ_[5] → ℤ_[5]
  RB_3n : ℤ_[5] → ℤ_[5]
  hFA_3n : ∀ w, FA_3n w = (5 : ℤ_[5]) * (-a0_3) + (5 : ℤ_[5]) * d1_3 * w + (5 : ℤ_[5]) ^ 2 * RA_3n w
  hFB_3n : ∀ w, FB_3n w = (5 : ℤ_[5]) * (-b0_3) + (5 : ℤ_[5]) * d2_3 * w + (5 : ℤ_[5]) ^ 2 * RB_3n w
  w_3 : (u v : ℚ) → v ^ 2 = f9Q u → ℤ_[5]
  w_3p_zero : ∀ u v h, diskAff u v h = T9Disk5.threePos →
    (∑ k : Fin 8, (w1 k : ℚ_[5]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 8, (w2 k : ℚ_[5]) * L (ajAff u v h) k = 0) →
    FA_3p (w_3 u v h) = 0 ∧ FB_3p (w_3 u v h) = 0
  w_3n_zero : ∀ u v h, diskAff u v h = T9Disk5.threeNeg →
    (∑ k : Fin 8, (w1 k : ℚ_[5]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 8, (w2 k : ℚ_[5]) * L (ajAff u v h) k = 0) →
    FA_3n (w_3 u v h) = 0 ∧ FB_3n (w_3 u v h) = 0
  -- (4, ±2) via 2-diff det (w1, w2)
  a0_4 : ℤ_[5]
  b0_4 : ℤ_[5]
  d1_4 : ℤ_[5]
  d2_4 : ℤ_[5]
  ha0_4 : (5 : ℤ_[5]) ∣ a0_4 - (t9_a0_disk4 : ℤ_[5])
  hb0_4 : (5 : ℤ_[5]) ∣ b0_4 - (t9_b0_disk4 : ℤ_[5])
  hd1_4 : (5 : ℤ_[5]) ∣ d1_4 - (t9_d1_disk4 : ℤ_[5])
  hd2_4 : (5 : ℤ_[5]) ∣ d2_4 - (t9_d2_disk4 : ℤ_[5])
  FA_4p : ℤ_[5] → ℤ_[5]
  FB_4p : ℤ_[5] → ℤ_[5]
  RA_4p : ℤ_[5] → ℤ_[5]
  RB_4p : ℤ_[5] → ℤ_[5]
  hFA_4p : ∀ w, FA_4p w = (5 : ℤ_[5]) * a0_4 + (5 : ℤ_[5]) * d1_4 * w + (5 : ℤ_[5]) ^ 2 * RA_4p w
  hFB_4p : ∀ w, FB_4p w = (5 : ℤ_[5]) * b0_4 + (5 : ℤ_[5]) * d2_4 * w + (5 : ℤ_[5]) ^ 2 * RB_4p w
  FA_4n : ℤ_[5] → ℤ_[5]
  FB_4n : ℤ_[5] → ℤ_[5]
  RA_4n : ℤ_[5] → ℤ_[5]
  RB_4n : ℤ_[5] → ℤ_[5]
  hFA_4n : ∀ w, FA_4n w = (5 : ℤ_[5]) * (-a0_4) + (5 : ℤ_[5]) * d1_4 * w + (5 : ℤ_[5]) ^ 2 * RA_4n w
  hFB_4n : ∀ w, FB_4n w = (5 : ℤ_[5]) * (-b0_4) + (5 : ℤ_[5]) * d2_4 * w + (5 : ℤ_[5]) ^ 2 * RB_4n w
  w_4 : (u v : ℚ) → v ^ 2 = f9Q u → ℤ_[5]
  w_4p_zero : ∀ u v h, diskAff u v h = T9Disk5.fourPos →
    (∑ k : Fin 8, (w1 k : ℚ_[5]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 8, (w2 k : ℚ_[5]) * L (ajAff u v h) k = 0) →
    FA_4p (w_4 u v h) = 0 ∧ FB_4p (w_4 u v h) = 0
  w_4n_zero : ∀ u v h, diskAff u v h = T9Disk5.fourNeg →
    (∑ k : Fin 8, (w1 k : ℚ_[5]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 8, (w2 k : ℚ_[5]) * L (ajAff u v h) k = 0) →
    FA_4n (w_4 u v h) = 0 ∧ FB_4n (w_4 u v h) = 0

attribute [instance] T9ColemanCertP5.instAddCommGroup

theorem C9_affine_u_eq_zero_of_cert_p5 (cert : T9ColemanCertP5)
    (u v : ℚ) (h : v ^ 2 = f9Q u) : u = 0 := by
  have h1 := annihilates_4_all_of_finite_index cert.L cert.D cert.finite_index
    cert.w1 cert.ann1 (cert.ajAff u v h)
  have h2 := annihilates_4_all_of_finite_index cert.L cert.D cert.finite_index
    cert.w2 cert.ann2 (cert.ajAff u v h)
  have hw1_unit := t9_unit_w1_0_of_congr cert.hw1_0_congr
  have hdet3 := t9_det_disk3_of_congr cert.ha0_3 cert.hb0_3 cert.hd1_3 cert.hd2_3
  have hdet4 := t9_det_disk4_of_congr cert.ha0_4 cert.hb0_4 cert.hd1_4 cert.hd2_4
  match hd : cert.diskAff u v h with
  | T9Disk5.inf => exact absurd hd (cert.not_inf_of_affine u v h)
  | T9Disk5.zeroPos =>
    have hw0 := strassmann_unique_zero_at_zero
      cert.hF_pos_0 cert.hF_pos_eq hw1_unit cert.hR_pos_dvd _
      (cert.w_pos_zero_of_ann u v h hd h1)
    exact cert.u_eq_zero_of_w_pos_zero u v h hd hw0
  | T9Disk5.zeroNeg =>
    have hw0 := strassmann_unique_zero_at_zero
      cert.hF_neg_0 cert.hF_neg_eq (not_dvd_p_neg hw1_unit) cert.hR_neg_dvd _
      (cert.w_neg_zero_of_ann u v h hd h1)
    exact cert.u_eq_zero_of_w_neg_zero u v h hd hw0
  | T9Disk5.threePos =>
    exact absurd (cert.w_3p_zero u v h hd h1 h2)
      (strassmann_two_diff_no_common_zero cert.hFA_3p cert.hFB_3p hdet3 _)
  | T9Disk5.threeNeg =>
    exact absurd (cert.w_3n_zero u v h hd h1 h2)
      (strassmann_involution_symmetric cert.hFA_3n cert.hFB_3n hdet3 _)
  | T9Disk5.fourPos =>
    exact absurd (cert.w_4p_zero u v h hd h1 h2)
      (strassmann_two_diff_no_common_zero cert.hFA_4p cert.hFB_4p hdet4 _)
  | T9Disk5.fourNeg =>
    exact absurd (cert.w_4n_zero u v h hd h1 h2)
      (strassmann_involution_symmetric cert.hFA_4n cert.hFB_4n hdet4 _)

theorem t9_no_pos_goormaghtigh_of_cert_p5 (cert : T9ColemanCertP5)
    {x y : ℕ} (hy : 0 < y) (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 18, y ^ i) : False :=
  no_t9_goormaghtigh_of_C9_affine (C9_affine_u_eq_zero_of_cert_p5 cert) hy h

theorem t9_no_raw_of_cert_p5 (cert : T9ColemanCertP5)
    {x y : ℕ} (hy : 2 ≤ y) (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 18 - 1) : False :=
  no_t9_raw_of_C9_affine (C9_affine_u_eq_zero_of_cert_p5 cert) hy h

/-! ### Section 3: `t = 10` (`C_10`, genus 9, rank 2, `p = 5`, `GRH=0`)

Honesty note:
- **`GRH=0`**: `2 ∤ h_{K_10}` is certified unconditionally via
  `drafts/poitou_d2_t10_grh0_aggregate.log` (`16/16` shards: 14 GHA + local s03/s09,
  `MARGIN = +0.317007`, `bad = 0`), paired with
  `drafts/delta_unit_legendre_t10_20261220.log` (`dunit_hi=0`, `EXIT:0`).
  The earlier local `drafts/t10_coleman_pari.log` conservatively prints
  `GRH=1 (t10_selmer certify=0)`.
-/

def f10 (u : ℤ) : ℤ :=
  u ^ 19 + 4 * u ^ 18 + 16 * u ^ 17 + 64 * u ^ 16 + 256 * u ^ 15 + 1024 * u ^ 14
    + 4096 * u ^ 13 + 16384 * u ^ 12 + 65536 * u ^ 11 + 262144 * u ^ 10
    + 1048576 * u ^ 9 + 4194304 * u ^ 8 + 16777216 * u ^ 7 + 67108864 * u ^ 6
    + 268435456 * u ^ 5 + 1073741824 * u ^ 4 + 4294967296 * u ^ 3
    + 17179869184 * u ^ 2 + 68719476736 * u + 68719476736

def f10Q (u : ℚ) : ℚ :=
  u ^ 19 + 4 * u ^ 18 + 16 * u ^ 17 + 64 * u ^ 16 + 256 * u ^ 15 + 1024 * u ^ 14
    + 4096 * u ^ 13 + 16384 * u ^ 12 + 65536 * u ^ 11 + 262144 * u ^ 10
    + 1048576 * u ^ 9 + 4194304 * u ^ 8 + 16777216 * u ^ 7 + 67108864 * u ^ 6
    + 268435456 * u ^ 5 + 1073741824 * u ^ 4 + 4294967296 * u ^ 3
    + 17179869184 * u ^ 2 + 68719476736 * u + 68719476736

def f10Mod (p : ℕ) (u : ZMod p) : ZMod p :=
  u ^ 19 + 4 * u ^ 18 + 16 * u ^ 17 + 64 * u ^ 16 + 256 * u ^ 15 + 1024 * u ^ 14
    + 4096 * u ^ 13 + 16384 * u ^ 12 + 65536 * u ^ 11 + 262144 * u ^ 10
    + 1048576 * u ^ 9 + 4194304 * u ^ 8 + 16777216 * u ^ 7 + 67108864 * u ^ 6
    + 268435456 * u ^ 5 + 1073741824 * u ^ 4 + 4294967296 * u ^ 3
    + 17179869184 * u ^ 2 + 68719476736 * u + 68719476736

theorem t10_goormaghtigh_to_C10 {x y : ℤ}
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 20, y ^ i) :
    (262144 * (2 * x + 1)) ^ 2 = f10 (4 * y) := by
  simp only [Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, zero_add] at h
  unfold f10
  linear_combination 274877906944 * h

theorem t10_goormaghtigh_to_C10_Q {x y : ℕ}
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 20, y ^ i) :
    ((262144 * (2 * (x : ℤ) + 1) : ℤ) : ℚ) ^ 2 = f10Q ((4 * (y : ℤ) : ℤ) : ℚ) := by
  have hz : (x : ℤ) ^ 2 + (x : ℤ) + 1 = ∑ i ∈ Finset.range 20, (y : ℤ) ^ i := by
    exact_mod_cast h
  have hq := congrArg (fun z : ℤ => (z : ℚ)) (t10_goormaghtigh_to_C10 hz)
  unfold f10 at hq; unfold f10Q
  simpa using hq

theorem known_affine_pts_on_C10 : f10 0 = 262144 ^ 2 ∧ f10 0 = (-262144) ^ 2 := by
  unfold f10; norm_num

/-- Exact verification that `unred15` lies on `C_10` (denominators cleared by `64`). -/
theorem t10_unred15_on_C10 (u : ℤ) :
    64 * f10 u
      - (21 * u ^ 8 + 200 * u ^ 7 + 2128 * u ^ 6 + 4160 * u ^ 5 + 29952 * u ^ 4
          + 13312 * u ^ 3 + 229376 * u ^ 2 - 360448 * u - 524288) ^ 2
    = (4 * u ^ 9 - 25 * u ^ 8 + 88 * u ^ 7 - 400 * u ^ 6 + 1728 * u ^ 5
        - 10496 * u ^ 4 + 15360 * u ^ 3 - 98304 * u ^ 2 + 229376 * u + 524288)
      * (16 * u ^ 10 + 164 * u ^ 9 + 929 * u ^ 8 + 4712 * u ^ 7 + 20496 * u ^ 6
          + 72512 * u ^ 5 + 250112 * u ^ 4 + 582656 * u ^ 3 + 1933312 * u ^ 2
          + 4227072 * u + 7864320) := by
  unfold f10; ring

theorem no_t10_goormaghtigh_of_C10_affine
    (hC10 : ∀ u v : ℚ, v ^ 2 = f10Q u → u = 0)
    {x y : ℕ} (hy : 0 < y)
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 20, y ^ i) : False := by
  have hu0 : ((4 * (y : ℤ) : ℤ) : ℚ) = 0 := hC10 _ _ (t10_goormaghtigh_to_C10_Q h)
  have hy0 : (y : ℚ) = 0 := by
    have : (4 : ℚ) * (y : ℚ) = 0 := by simpa using hu0
    linarith
  exact (Nat.cast_ne_zero.mpr (Nat.ne_of_gt hy)) hy0

theorem no_t10_raw_of_C10_affine
    (hC10 : ∀ u v : ℚ, v ^ 2 = f10Q u → u = 0)
    {x y : ℕ} (hy : 2 ≤ y)
    (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 20 - 1) : False := by
  have hgeom : (y - 1) * ∑ i ∈ Finset.range 20, y ^ i = y ^ 20 - 1 := by
    have h1 : 1 ≤ y := by omega
    have h1p : 1 ≤ y ^ 20 := Nat.one_le_pow 20 y (by omega)
    simp only [Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, zero_add]
    zify [h1, h1p]; ring
  have hsum : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 20, y ^ i :=
    Nat.eq_of_mul_eq_mul_left (by omega : 0 < y - 1) (h.trans hgeom.symm)
  exact no_t10_goormaghtigh_of_C10_affine hC10 (by omega) hsum

theorem f10Mod5_ne_zero : ∀ u : ZMod 5, f10Mod 5 u ≠ 0 := by decide

theorem f10HomMod5_eq_zero :
    ∀ a b : ZMod 5,
      a ^ 19 + 4 * a ^ 18 * b + 16 * a ^ 17 * b ^ 2 + 64 * a ^ 16 * b ^ 3
        + 256 * a ^ 15 * b ^ 4 + 1024 * a ^ 14 * b ^ 5 + 4096 * a ^ 13 * b ^ 6
        + 16384 * a ^ 12 * b ^ 7 + 65536 * a ^ 11 * b ^ 8 + 262144 * a ^ 10 * b ^ 9
        + 1048576 * a ^ 9 * b ^ 10 + 4194304 * a ^ 8 * b ^ 11 + 16777216 * a ^ 7 * b ^ 12
        + 67108864 * a ^ 6 * b ^ 13 + 268435456 * a ^ 5 * b ^ 14
        + 1073741824 * a ^ 4 * b ^ 15 + 4294967296 * a ^ 3 * b ^ 16
        + 17179869184 * a ^ 2 * b ^ 17 + 68719476736 * a * b ^ 18
        + 68719476736 * b ^ 19 = 0 → a = 0 ∧ b = 0 := by decide

/-- **Unconditional**: `f_10(u) ≠ 0` for all `u : ℚ` (no rational Weierstrass points). -/
theorem f10Q_ne_zero (u : ℚ) : f10Q u ≠ 0 := by
  intro hu
  set a : ℤ := u.num
  set b : ℤ := (u.den : ℤ)
  have hbQ_ne : (b : ℚ) ≠ 0 := Int.cast_ne_zero.mpr (Int.natCast_ne_zero.mpr u.den_ne_zero)
  have hu_eq : u = (a : ℚ) / (b : ℚ) := (Rat.num_div_den u).symm
  have hhomQ :
      (a : ℚ) ^ 19 + 4 * (a : ℚ) ^ 18 * (b : ℚ) + 16 * (a : ℚ) ^ 17 * (b : ℚ) ^ 2
        + 64 * (a : ℚ) ^ 16 * (b : ℚ) ^ 3 + 256 * (a : ℚ) ^ 15 * (b : ℚ) ^ 4
        + 1024 * (a : ℚ) ^ 14 * (b : ℚ) ^ 5 + 4096 * (a : ℚ) ^ 13 * (b : ℚ) ^ 6
        + 16384 * (a : ℚ) ^ 12 * (b : ℚ) ^ 7 + 65536 * (a : ℚ) ^ 11 * (b : ℚ) ^ 8
        + 262144 * (a : ℚ) ^ 10 * (b : ℚ) ^ 9 + 1048576 * (a : ℚ) ^ 9 * (b : ℚ) ^ 10
        + 4194304 * (a : ℚ) ^ 8 * (b : ℚ) ^ 11 + 16777216 * (a : ℚ) ^ 7 * (b : ℚ) ^ 12
        + 67108864 * (a : ℚ) ^ 6 * (b : ℚ) ^ 13 + 268435456 * (a : ℚ) ^ 5 * (b : ℚ) ^ 14
        + 1073741824 * (a : ℚ) ^ 4 * (b : ℚ) ^ 15 + 4294967296 * (a : ℚ) ^ 3 * (b : ℚ) ^ 16
        + 17179869184 * (a : ℚ) ^ 2 * (b : ℚ) ^ 17 + 68719476736 * (a : ℚ) * (b : ℚ) ^ 18
        + 68719476736 * (b : ℚ) ^ 19 = 0 := by
    rw [hu_eq] at hu; unfold f10Q at hu; field_simp [hbQ_ne] at hu; linarith
  have hhomZ :
      a ^ 19 + 4 * a ^ 18 * b + 16 * a ^ 17 * b ^ 2 + 64 * a ^ 16 * b ^ 3
        + 256 * a ^ 15 * b ^ 4 + 1024 * a ^ 14 * b ^ 5 + 4096 * a ^ 13 * b ^ 6
        + 16384 * a ^ 12 * b ^ 7 + 65536 * a ^ 11 * b ^ 8 + 262144 * a ^ 10 * b ^ 9
        + 1048576 * a ^ 9 * b ^ 10 + 4194304 * a ^ 8 * b ^ 11 + 16777216 * a ^ 7 * b ^ 12
        + 67108864 * a ^ 6 * b ^ 13 + 268435456 * a ^ 5 * b ^ 14
        + 1073741824 * a ^ 4 * b ^ 15 + 4294967296 * a ^ 3 * b ^ 16
        + 17179869184 * a ^ 2 * b ^ 17 + 68719476736 * a * b ^ 18
        + 68719476736 * b ^ 19 = 0 := by
    exact_mod_cast hhomQ
  have hmod5 :
      (a : ZMod 5) ^ 19 + 4 * (a : ZMod 5) ^ 18 * (b : ZMod 5)
        + 16 * (a : ZMod 5) ^ 17 * (b : ZMod 5) ^ 2 + 64 * (a : ZMod 5) ^ 16 * (b : ZMod 5) ^ 3
        + 256 * (a : ZMod 5) ^ 15 * (b : ZMod 5) ^ 4 + 1024 * (a : ZMod 5) ^ 14 * (b : ZMod 5) ^ 5
        + 4096 * (a : ZMod 5) ^ 13 * (b : ZMod 5) ^ 6
        + 16384 * (a : ZMod 5) ^ 12 * (b : ZMod 5) ^ 7
        + 65536 * (a : ZMod 5) ^ 11 * (b : ZMod 5) ^ 8
        + 262144 * (a : ZMod 5) ^ 10 * (b : ZMod 5) ^ 9
        + 1048576 * (a : ZMod 5) ^ 9 * (b : ZMod 5) ^ 10
        + 4194304 * (a : ZMod 5) ^ 8 * (b : ZMod 5) ^ 11
        + 16777216 * (a : ZMod 5) ^ 7 * (b : ZMod 5) ^ 12
        + 67108864 * (a : ZMod 5) ^ 6 * (b : ZMod 5) ^ 13
        + 268435456 * (a : ZMod 5) ^ 5 * (b : ZMod 5) ^ 14
        + 1073741824 * (a : ZMod 5) ^ 4 * (b : ZMod 5) ^ 15
        + 4294967296 * (a : ZMod 5) ^ 3 * (b : ZMod 5) ^ 16
        + 17179869184 * (a : ZMod 5) ^ 2 * (b : ZMod 5) ^ 17
        + 68719476736 * (a : ZMod 5) * (b : ZMod 5) ^ 18
        + 68719476736 * (b : ZMod 5) ^ 19 = 0 := by
    have := congrArg (fun z : ℤ => (z : ZMod 5)) hhomZ; simpa using this
  obtain ⟨ha5, hb5⟩ := f10HomMod5_eq_zero (a : ZMod 5) (b : ZMod 5) hmod5
  have hd_na : 5 ∣ a.natAbs :=
    Int.natCast_dvd_natCast.mp (by simpa using (ZMod.intCast_zmod_eq_zero_iff_dvd a 5).mp ha5)
  have hd_nb : 5 ∣ u.den :=
    Int.natCast_dvd_natCast.mp ((ZMod.intCast_zmod_eq_zero_iff_dvd b 5).mp hb5)
  have h5gcd : 5 ∣ Nat.gcd a.natAbs u.den := Nat.dvd_gcd hd_na hd_nb
  rw [u.reduced] at h5gcd; norm_num at h5gcd

def t10JCard5 : ℕ := 1226208

theorem t10_orbit_orders_dvd_card : 51092 ∣ t10JCard5 ∧ 306552 ∣ t10JCard5 := by
  unfold t10JCard5; norm_num

/-- Complete `#C_10(F_5) = 3` (2 affine + `∞`, zero Weierstrass points!). -/
def t10AffinePts5 : List (ZMod 5 × ZMod 5) := [(0, 1), (0, 4)]

theorem t10AffinePts5_complete :
    t10AffinePts5.length = 2 ∧
    ∀ u v : ZMod 5, v ^ 2 = f10Mod 5 u ↔ (u, v) ∈ t10AffinePts5 :=
  ⟨by decide, by decide⟩

theorem t10_known_reduction_5 :
    (262144 : ZMod 5) = 4 ∧ (-262144 : ZMod 5) = 1 ∧
    ((0 : ZMod 5), (4 : ZMod 5)) ∈ t10AffinePts5 ∧
    ((0 : ZMod 5), (1 : ZMod 5)) ∈ t10AffinePts5 := by decide

def t10_L0 : List ℤ :=
  [2*5^2, 3*5^2, 5 + 4*5^3, 2*5 + 2*5^2 + 3*5^3, 2*5 + 4*5^2 + 2*5^3,
   4*5 + 3*5^2 + 4*5^3, 3*5 + 3*5^2 + 5^3, 3*5^2 + 3*5^3, 2*5 + 3*5^2 + 4*5^3]
def t10_L1 : List ℤ :=
  [2*5 + 5^3, 2*5^2 + 3*5^3, 5 + 3*5^2 + 5^3, 5 + 3*5^2 + 3*5^3,
   3*5^2 + 2*5^3, 4*5^2 + 5^3, 2*5 + 5^2 + 2*5^3, 2*5, 4*5 + 2*5^2 + 5^3]
def t10_w7 : List ℤ :=
  [4 + 4*5 + 4*5^3, 0, 3 + 3*5 + 3*5^2 + 5^3, 0, 0, 0, 0, 0, 1]

/-- Exact `2×2` minor on cols `(0, 2)` of `[D0, unred15]` has `v_5 = 2`. -/
theorem t10_minor_v5_eq_2 :
    (5 : ℤ) ^ 2 ∣ ((2*5^2) * (5 + 3*5^2 + 5^3) - (5 + 4*5^3) * (2*5 + 5^3)) ∧
    ¬ ((5 : ℤ) ^ 3 ∣ ((2*5^2) * (5 + 3*5^2 + 5^3) - (5 + 4*5^3) * (2*5 + 5^3))) := by
  norm_num

theorem t10_ortho_w7_mod_5_4 :
    (5 : ℤ) ^ 4 ∣ dotList t10_w7 t10_L0 ∧ (5 : ℤ) ^ 4 ∣ dotList t10_w7 t10_L1 := by
  constructor <;> simp [t10_w7, t10_L0, t10_L1, dotList]

def t10_w7_0 : ℤ := 4 + 4 * 5 + 4 * 5 ^ 3
def t10_w7_8 : ℤ := 1

theorem t10_unit_w7_0_int : ¬ ((5 : ℤ) ∣ t10_w7_0) := by unfold t10_w7_0; norm_num
theorem t10_unit_w7_8_int : ¬ ((5 : ℤ) ∣ t10_w7_8) := by unfold t10_w7_8; norm_num

theorem t10_unit_w7_0_padic : ¬ ((5 : ℤ_[5]) ∣ (t10_w7_0 : ℤ_[5])) :=
  not_dvd_p_of_int_not_dvd t10_unit_w7_0_int

theorem t10_unit_w7_8_padic : ¬ ((5 : ℤ_[5]) ∣ (t10_w7_8 : ℤ_[5])) :=
  not_dvd_p_of_int_not_dvd t10_unit_w7_8_int

theorem t10_unit_w7_0_of_congr {c : ℤ_[5]}
    (hc : (5 : ℤ_[5]) ∣ c - (t10_w7_0 : ℤ_[5])) : ¬ ((5 : ℤ_[5]) ∣ c) :=
  not_dvd_p_of_congr_int hc t10_unit_w7_0_int

/-- All 3 residue disks of `C_10(F_5)`. -/
inductive T10Disk5 | inf | zeroPos | zeroNeg deriving DecidableEq

/-- Minimal explicit obligations for `t = 10` (genus 9, rank 2, `p = 5`, `GRH=0` via `drafts/poitou_d2_t10_grh0_aggregate.log` + `drafts/delta_unit_legendre_t10_20261220.log`). -/
structure T10ColemanCertP5 where
  J : Type*
  [instAddCommGroup : AddCommGroup J]
  D : Fin 2 → J   -- [D0, unred15]
  L : J →+ (Fin 9 → ℚ_[5])
  finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 2 → ℤ), n ≠ 0 ∧ n • x = ∑ i, c i • D i
  w7 : Fin 9 → ℤ_[5]
  hw7_0_congr : (5 : ℤ_[5]) ∣ w7 0 - (t10_w7_0 : ℤ_[5])
  ann7 : ∀ i : Fin 2, ∑ k : Fin 9, (w7 k : ℚ_[5]) * L (D i) k = 0
  ajAff : (u v : ℚ) → v ^ 2 = f10Q u → J
  diskAff : (u v : ℚ) → v ^ 2 = f10Q u → T10Disk5
  not_inf_of_affine : ∀ (u v : ℚ) (h : v ^ 2 = f10Q u), diskAff u v h ≠ T10Disk5.inf
  F_pos : ℤ_[5] → ℤ_[5]
  R_pos : ℤ_[5] → ℤ_[5]
  hF_pos_0 : F_pos 0 = 0
  hF_pos_eq : ∀ w, F_pos w = w7 0 * w + R_pos w
  hR_pos_dvd : ∀ w, (5 : ℤ_[5]) * w ∣ R_pos w
  w_pos : (u v : ℚ) → v ^ 2 = f10Q u → ℤ_[5]
  w_pos_zero_of_ann : ∀ u v h, diskAff u v h = T10Disk5.zeroPos →
    (∑ k : Fin 9, (w7 k : ℚ_[5]) * L (ajAff u v h) k = 0) → F_pos (w_pos u v h) = 0
  u_eq_zero_of_w_pos_zero : ∀ u v h, diskAff u v h = T10Disk5.zeroPos → w_pos u v h = 0 → u = 0
  F_neg : ℤ_[5] → ℤ_[5]
  R_neg : ℤ_[5] → ℤ_[5]
  hF_neg_0 : F_neg 0 = 0
  hF_neg_eq : ∀ w, F_neg w = (-w7 0) * w + R_neg w
  hR_neg_dvd : ∀ w, (5 : ℤ_[5]) * w ∣ R_neg w
  w_neg : (u v : ℚ) → v ^ 2 = f10Q u → ℤ_[5]
  w_neg_zero_of_ann : ∀ u v h, diskAff u v h = T10Disk5.zeroNeg →
    (∑ k : Fin 9, (w7 k : ℚ_[5]) * L (ajAff u v h) k = 0) → F_neg (w_neg u v h) = 0
  u_eq_zero_of_w_neg_zero : ∀ u v h, diskAff u v h = T10Disk5.zeroNeg → w_neg u v h = 0 → u = 0

attribute [instance] T10ColemanCertP5.instAddCommGroup

theorem C10_affine_u_eq_zero_of_cert_p5 (cert : T10ColemanCertP5)
    (u v : ℚ) (h : v ^ 2 = f10Q u) : u = 0 := by
  let ω7 : (Fin 9 → ℚ_[5]) →ₗ[ℚ_[5]] ℚ_[5] :=
    { toFun := fun z => ∑ k : Fin 9, (cert.w7 k : ℚ_[5]) * z k
      map_add' := fun z₁ z₂ => by simp [mul_add, Finset.sum_add_distrib]
      map_smul' := fun r z => by
        simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
        exact Finset.sum_congr rfl fun k _ => by ring }
  have h7 : ∑ k : Fin 9, (cert.w7 k : ℚ_[5]) * cert.L (cert.ajAff u v h) k = 0 :=
    annihilates_all_of_finite_index (V := Fin 9 → ℚ_[5]) cert.L 2 cert.D
      cert.finite_index ω7 cert.ann7 (cert.ajAff u v h)
  have hw7_unit := t10_unit_w7_0_of_congr cert.hw7_0_congr
  match hd : cert.diskAff u v h with
  | T10Disk5.inf => exact absurd hd (cert.not_inf_of_affine u v h)
  | T10Disk5.zeroPos =>
    have hw0 := strassmann_unique_zero_at_zero
      cert.hF_pos_0 cert.hF_pos_eq hw7_unit cert.hR_pos_dvd _
      (cert.w_pos_zero_of_ann u v h hd h7)
    exact cert.u_eq_zero_of_w_pos_zero u v h hd hw0
  | T10Disk5.zeroNeg =>
    have hw0 := strassmann_unique_zero_at_zero
      cert.hF_neg_0 cert.hF_neg_eq (not_dvd_p_neg hw7_unit) cert.hR_neg_dvd _
      (cert.w_neg_zero_of_ann u v h hd h7)
    exact cert.u_eq_zero_of_w_neg_zero u v h hd hw0

theorem t10_no_pos_goormaghtigh_of_cert_p5 (cert : T10ColemanCertP5)
    {x y : ℕ} (hy : 0 < y) (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 20, y ^ i) : False :=
  no_t10_goormaghtigh_of_C10_affine (C10_affine_u_eq_zero_of_cert_p5 cert) hy h

theorem t10_no_raw_of_cert_p5 (cert : T10ColemanCertP5)
    {x y : ℕ} (hy : 2 ≤ y) (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 20 - 1) : False :=
  no_t10_raw_of_C10_affine (C10_affine_u_eq_zero_of_cert_p5 cert) hy h

/-! ### Section 4: `t = 11` (`C_11`, genus 10, rank 4, `p = 7`, `GRH=0`)

Honesty note:
- **`GRH=0`**: `2 ∤ h_{K_11}` is certified unconditionally via
  `drafts/poitou_d2_t11_grh0_aggregate.log` (`80/80` GHA shards,
  `MARGIN = +0.128845`, `bad = 0`), paired with
  `drafts/delta_unit_legendre_t11_20261220.log` (`dunit_hi=0`, `EXIT:0`).
  The earlier local `drafts/t11_coleman_pari.log` conservatively prints
  `GRH=1 (t11_selmer certify=0)`.
-/

def f11 (u : ℤ) : ℤ :=
  u ^ 21 + 4 * u ^ 20 + 16 * u ^ 19 + 64 * u ^ 18 + 256 * u ^ 17 + 1024 * u ^ 16
    + 4096 * u ^ 15 + 16384 * u ^ 14 + 65536 * u ^ 13 + 262144 * u ^ 12
    + 1048576 * u ^ 11 + 4194304 * u ^ 10 + 16777216 * u ^ 9 + 67108864 * u ^ 8
    + 268435456 * u ^ 7 + 1073741824 * u ^ 6 + 4294967296 * u ^ 5
    + 17179869184 * u ^ 4 + 68719476736 * u ^ 3 + 274877906944 * u ^ 2
    + 1099511627776 * u + 1099511627776

def f11Q (u : ℚ) : ℚ :=
  u ^ 21 + 4 * u ^ 20 + 16 * u ^ 19 + 64 * u ^ 18 + 256 * u ^ 17 + 1024 * u ^ 16
    + 4096 * u ^ 15 + 16384 * u ^ 14 + 65536 * u ^ 13 + 262144 * u ^ 12
    + 1048576 * u ^ 11 + 4194304 * u ^ 10 + 16777216 * u ^ 9 + 67108864 * u ^ 8
    + 268435456 * u ^ 7 + 1073741824 * u ^ 6 + 4294967296 * u ^ 5
    + 17179869184 * u ^ 4 + 68719476736 * u ^ 3 + 274877906944 * u ^ 2
    + 1099511627776 * u + 1099511627776

def f11Mod (p : ℕ) (u : ZMod p) : ZMod p :=
  u ^ 21 + 4 * u ^ 20 + 16 * u ^ 19 + 64 * u ^ 18 + 256 * u ^ 17 + 1024 * u ^ 16
    + 4096 * u ^ 15 + 16384 * u ^ 14 + 65536 * u ^ 13 + 262144 * u ^ 12
    + 1048576 * u ^ 11 + 4194304 * u ^ 10 + 16777216 * u ^ 9 + 67108864 * u ^ 8
    + 268435456 * u ^ 7 + 1073741824 * u ^ 6 + 4294967296 * u ^ 5
    + 17179869184 * u ^ 4 + 68719476736 * u ^ 3 + 274877906944 * u ^ 2
    + 1099511627776 * u + 1099511627776

theorem t11_goormaghtigh_to_C11 {x y : ℤ}
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 22, y ^ i) :
    (1048576 * (2 * x + 1)) ^ 2 = f11 (4 * y) := by
  simp only [Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, zero_add] at h
  unfold f11
  linear_combination 4398046511104 * h

theorem t11_goormaghtigh_to_C11_Q {x y : ℕ}
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 22, y ^ i) :
    ((1048576 * (2 * (x : ℤ) + 1) : ℤ) : ℚ) ^ 2 = f11Q ((4 * (y : ℤ) : ℤ) : ℚ) := by
  have hz : (x : ℤ) ^ 2 + (x : ℤ) + 1 = ∑ i ∈ Finset.range 22, (y : ℤ) ^ i := by
    exact_mod_cast h
  have hq := congrArg (fun z : ℤ => (z : ℚ)) (t11_goormaghtigh_to_C11 hz)
  unfold f11 at hq; unfold f11Q
  simpa using hq

theorem known_affine_pts_on_C11 : f11 0 = 1048576 ^ 2 ∧ f11 0 = (-1048576) ^ 2 := by
  unfold f11; norm_num

/-- Exact verification of generators `D3, D7, lll11` on `C_11`. -/
theorem t11_D3_on_C11 (u : ℤ) :
    f11 u - 1048576 ^ 2
      = (u ^ 2 + 4 * u + 16)
        * (u ^ 19 + 64 * u ^ 16 + 4096 * u ^ 13 + 262144 * u ^ 10
          + 16777216 * u ^ 7 + 1073741824 * u ^ 4 + 68719476736 * u) := by
  unfold f11; ring

theorem t11_D7_on_C11 (u : ℤ) :
    f11 u - 1048576 ^ 2
      = (u ^ 6 + 4 * u ^ 5 + 16 * u ^ 4 + 64 * u ^ 3 + 256 * u ^ 2 + 1024 * u + 4096)
        * (u ^ 15 + 16384 * u ^ 8 + 268435456 * u) := by
  unfold f11; ring

theorem t11_lll11_on_C11 (u : ℤ) :
    f11 u
      - (-32 * u ^ 9 - 128 * u ^ 8 + 640 * u ^ 7 + 1024 * u ^ 6 - 12288 * u ^ 5
          - 32768 * u ^ 4 - 32768 * u ^ 3 + 524288 * u - 7340032) ^ 2
    = (u ^ 10 + 8 * u ^ 9 + 112 * u ^ 8 - 2048 * u ^ 6 + 8192 * u ^ 5
        + 20480 * u ^ 4 + 16384 * u ^ 3 + 196608 * u ^ 2 - 1048576 * u + 6291456)
      * (u ^ 11 - 4 * u ^ 10 - 64 * u ^ 9 + 1280 * u ^ 7 - 1024 * u ^ 6
          - 20480 * u ^ 5 - 49152 * u ^ 4 + 262144 * u ^ 2 - 8388608) := by
  unfold f11; ring

theorem no_t11_goormaghtigh_of_C11_affine
    (hC11 : ∀ u v : ℚ, v ^ 2 = f11Q u → u = 0)
    {x y : ℕ} (hy : 0 < y)
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 22, y ^ i) : False := by
  have hu0 : ((4 * (y : ℤ) : ℤ) : ℚ) = 0 := hC11 _ _ (t11_goormaghtigh_to_C11_Q h)
  have hy0 : (y : ℚ) = 0 := by
    have : (4 : ℚ) * (y : ℚ) = 0 := by simpa using hu0
    linarith
  exact (Nat.cast_ne_zero.mpr (Nat.ne_of_gt hy)) hy0

theorem no_t11_raw_of_C11_affine
    (hC11 : ∀ u v : ℚ, v ^ 2 = f11Q u → u = 0)
    {x y : ℕ} (hy : 2 ≤ y)
    (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 22 - 1) : False := by
  have hgeom : (y - 1) * ∑ i ∈ Finset.range 22, y ^ i = y ^ 22 - 1 := by
    have h1 : 1 ≤ y := by omega
    have h1p : 1 ≤ y ^ 22 := Nat.one_le_pow 22 y (by omega)
    simp only [Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, zero_add]
    zify [h1, h1p]; ring
  have hsum : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 22, y ^ i :=
    Nat.eq_of_mul_eq_mul_left (by omega : 0 < y - 1) (h.trans hgeom.symm)
  exact no_t11_goormaghtigh_of_C11_affine hC11 (by omega) hsum

theorem f11Mod7_ne_zero : ∀ u : ZMod 7, f11Mod 7 u ≠ 0 := by decide

theorem f11HomMod7_eq_zero :
    ∀ a b : ZMod 7,
      a ^ 21 + 4 * a ^ 20 * b + 16 * a ^ 19 * b ^ 2 + 64 * a ^ 18 * b ^ 3
        + 256 * a ^ 17 * b ^ 4 + 1024 * a ^ 16 * b ^ 5 + 4096 * a ^ 15 * b ^ 6
        + 16384 * a ^ 14 * b ^ 7 + 65536 * a ^ 13 * b ^ 8 + 262144 * a ^ 12 * b ^ 9
        + 1048576 * a ^ 11 * b ^ 10 + 4194304 * a ^ 10 * b ^ 11
        + 16777216 * a ^ 9 * b ^ 12 + 67108864 * a ^ 8 * b ^ 13
        + 268435456 * a ^ 7 * b ^ 14 + 1073741824 * a ^ 6 * b ^ 15
        + 4294967296 * a ^ 5 * b ^ 16 + 17179869184 * a ^ 4 * b ^ 17
        + 68719476736 * a ^ 3 * b ^ 18 + 274877906944 * a ^ 2 * b ^ 19
        + 1099511627776 * a * b ^ 20 + 1099511627776 * b ^ 21 = 0 →
      a = 0 ∧ b = 0 := by decide

/-- **Unconditional**: `f_11(u) ≠ 0` for all `u : ℚ` (no rational Weierstrass points). -/
theorem f11Q_ne_zero (u : ℚ) : f11Q u ≠ 0 := by
  intro hu
  set a : ℤ := u.num
  set b : ℤ := (u.den : ℤ)
  have hbQ_ne : (b : ℚ) ≠ 0 := Int.cast_ne_zero.mpr (Int.natCast_ne_zero.mpr u.den_ne_zero)
  have hu_eq : u = (a : ℚ) / (b : ℚ) := (Rat.num_div_den u).symm
  have hhomQ :
      (a : ℚ) ^ 21 + 4 * (a : ℚ) ^ 20 * (b : ℚ) + 16 * (a : ℚ) ^ 19 * (b : ℚ) ^ 2
        + 64 * (a : ℚ) ^ 18 * (b : ℚ) ^ 3 + 256 * (a : ℚ) ^ 17 * (b : ℚ) ^ 4
        + 1024 * (a : ℚ) ^ 16 * (b : ℚ) ^ 5 + 4096 * (a : ℚ) ^ 15 * (b : ℚ) ^ 6
        + 16384 * (a : ℚ) ^ 14 * (b : ℚ) ^ 7 + 65536 * (a : ℚ) ^ 13 * (b : ℚ) ^ 8
        + 262144 * (a : ℚ) ^ 12 * (b : ℚ) ^ 9 + 1048576 * (a : ℚ) ^ 11 * (b : ℚ) ^ 10
        + 4194304 * (a : ℚ) ^ 10 * (b : ℚ) ^ 11 + 16777216 * (a : ℚ) ^ 9 * (b : ℚ) ^ 12
        + 67108864 * (a : ℚ) ^ 8 * (b : ℚ) ^ 13 + 268435456 * (a : ℚ) ^ 7 * (b : ℚ) ^ 14
        + 1073741824 * (a : ℚ) ^ 6 * (b : ℚ) ^ 15 + 4294967296 * (a : ℚ) ^ 5 * (b : ℚ) ^ 16
        + 17179869184 * (a : ℚ) ^ 4 * (b : ℚ) ^ 17 + 68719476736 * (a : ℚ) ^ 3 * (b : ℚ) ^ 18
        + 274877906944 * (a : ℚ) ^ 2 * (b : ℚ) ^ 19 + 1099511627776 * (a : ℚ) * (b : ℚ) ^ 20
        + 1099511627776 * (b : ℚ) ^ 21 = 0 := by
    rw [hu_eq] at hu; unfold f11Q at hu; field_simp [hbQ_ne] at hu; linarith
  have hhomZ :
      a ^ 21 + 4 * a ^ 20 * b + 16 * a ^ 19 * b ^ 2 + 64 * a ^ 18 * b ^ 3
        + 256 * a ^ 17 * b ^ 4 + 1024 * a ^ 16 * b ^ 5 + 4096 * a ^ 15 * b ^ 6
        + 16384 * a ^ 14 * b ^ 7 + 65536 * a ^ 13 * b ^ 8 + 262144 * a ^ 12 * b ^ 9
        + 1048576 * a ^ 11 * b ^ 10 + 4194304 * a ^ 10 * b ^ 11
        + 16777216 * a ^ 9 * b ^ 12 + 67108864 * a ^ 8 * b ^ 13
        + 268435456 * a ^ 7 * b ^ 14 + 1073741824 * a ^ 6 * b ^ 15
        + 4294967296 * a ^ 5 * b ^ 16 + 17179869184 * a ^ 4 * b ^ 17
        + 68719476736 * a ^ 3 * b ^ 18 + 274877906944 * a ^ 2 * b ^ 19
        + 1099511627776 * a * b ^ 20 + 1099511627776 * b ^ 21 = 0 := by
    exact_mod_cast hhomQ
  have hmod7 :
      (a : ZMod 7) ^ 21 + 4 * (a : ZMod 7) ^ 20 * (b : ZMod 7)
        + 16 * (a : ZMod 7) ^ 19 * (b : ZMod 7) ^ 2 + 64 * (a : ZMod 7) ^ 18 * (b : ZMod 7) ^ 3
        + 256 * (a : ZMod 7) ^ 17 * (b : ZMod 7) ^ 4 + 1024 * (a : ZMod 7) ^ 16 * (b : ZMod 7) ^ 5
        + 4096 * (a : ZMod 7) ^ 15 * (b : ZMod 7) ^ 6
        + 16384 * (a : ZMod 7) ^ 14 * (b : ZMod 7) ^ 7
        + 65536 * (a : ZMod 7) ^ 13 * (b : ZMod 7) ^ 8
        + 262144 * (a : ZMod 7) ^ 12 * (b : ZMod 7) ^ 9
        + 1048576 * (a : ZMod 7) ^ 11 * (b : ZMod 7) ^ 10
        + 4194304 * (a : ZMod 7) ^ 10 * (b : ZMod 7) ^ 11
        + 16777216 * (a : ZMod 7) ^ 9 * (b : ZMod 7) ^ 12
        + 67108864 * (a : ZMod 7) ^ 8 * (b : ZMod 7) ^ 13
        + 268435456 * (a : ZMod 7) ^ 7 * (b : ZMod 7) ^ 14
        + 1073741824 * (a : ZMod 7) ^ 6 * (b : ZMod 7) ^ 15
        + 4294967296 * (a : ZMod 7) ^ 5 * (b : ZMod 7) ^ 16
        + 17179869184 * (a : ZMod 7) ^ 4 * (b : ZMod 7) ^ 17
        + 68719476736 * (a : ZMod 7) ^ 3 * (b : ZMod 7) ^ 18
        + 274877906944 * (a : ZMod 7) ^ 2 * (b : ZMod 7) ^ 19
        + 1099511627776 * (a : ZMod 7) * (b : ZMod 7) ^ 20
        + 1099511627776 * (b : ZMod 7) ^ 21 = 0 := by
    have := congrArg (fun z : ℤ => (z : ZMod 7)) hhomZ; simpa using this
  obtain ⟨ha7, hb7⟩ := f11HomMod7_eq_zero (a : ZMod 7) (b : ZMod 7) hmod7
  have hd_na : 7 ∣ a.natAbs :=
    Int.natCast_dvd_natCast.mp (by simpa using (ZMod.intCast_zmod_eq_zero_iff_dvd a 7).mp ha7)
  have hd_nb : 7 ∣ u.den :=
    Int.natCast_dvd_natCast.mp ((ZMod.intCast_zmod_eq_zero_iff_dvd b 7).mp hb7)
  have h7gcd : 7 ∣ Nat.gcd a.natAbs u.den := Nat.dvd_gcd hd_na hd_nb
  rw [u.reduced] at h7gcd; norm_num at h7gcd

def t11JCard7 : ℕ := 411739332

theorem t11_orbit_orders_dvd_card :
    205869666 ∣ t11JCard7 ∧ 34311611 ∣ t11JCard7 ∧ 102934833 ∣ t11JCard7 := by
  unfold t11JCard7; norm_num

/-- Complete `#C_11(F_7) = 11` (10 affine + `∞`, zero Weierstrass points!). -/
def t11AffinePts7 : List (ZMod 7 × ZMod 7) :=
  [(0, 3), (0, 4), (1, 3), (1, 4), (2, 3), (2, 4), (3, 1), (3, 6), (4, 3), (4, 4)]

theorem t11AffinePts7_complete :
    t11AffinePts7.length = 10 ∧
    ∀ u v : ZMod 7, v ^ 2 = f11Mod 7 u ↔ (u, v) ∈ t11AffinePts7 :=
  ⟨by decide, by decide⟩

theorem t11_known_reduction_7 :
    (1048576 : ZMod 7) = 4 ∧ (-1048576 : ZMod 7) = 3 ∧
    ((0 : ZMod 7), (4 : ZMod 7)) ∈ t11AffinePts7 ∧
    ((0 : ZMod 7), (3 : ZMod 7)) ∈ t11AffinePts7 := by decide

/-! #### `t = 11` exact mod-`7^5` Coleman matrix `[D0, D3, D7, lll11]`, `4×4` minor, and 11-disk data -/

def t11_L : Fin 4 → List ℤ
  | 0 => [3*7 + 7^2 + 4*7^4, 5*7 + 2*7^2 + 5*7^3 + 3*7^4, 5*7 + 2*7^2 + 3*7^3 + 2*7^4, 3*7^2 + 6*7^3 + 7^4, 7 + 2*7^2 + 4*7^4, 2*7 + 5*7^2 + 3*7^3 + 3*7^4, 6*7 + 5*7^2 + 2*7^3 + 6*7^4, 3*7 + 4*7^2 + 3*7^3 + 2*7^4, 3*7 + 7^2 + 4*7^3 + 7^4, 7 + 7^2 + 7^3 + 4*7^4]
  | 1 => [5*7 + 6*7^2 + 2*7^3 + 3*7^4, 6*7 + 3*7^2 + 6*7^3, 7 + 3*7^2 + 7^3 + 7^4, 3*7^2 + 3*7^3 + 6*7^4, 5*7 + 3*7^2 + 2*7^3 + 5*7^4, 3*7 + 6*7^3 + 4*7^4, 4*7 + 3*7^2 + 4*7^3 + 7^4, 6*7 + 4*7^3 + 5*7^4, 3*7 + 7^3 + 7^4, 6*7 + 2*7^2 + 3*7^3 + 6*7^4]
  | 2 => [4*7^2 + 7^3 + 3*7^4, 7 + 3*7^2 + 5*7^3 + 3*7^4, 5*7 + 6*7^2 + 3*7^3 + 7^4, 6*7 + 4*7^2 + 3*7^4, 2*7^2 + 2*7^3 + 4*7^4, 3*7 + 7^2 + 2*7^3 + 6*7^4, 7 + 4*7^3 + 6*7^4, 2*7 + 2*7^2 + 6*7^3 + 6*7^4, 5*7 + 5*7^4, 3*7^2 + 5*7^3]
  | 3 => [2*7 + 7^4, 4*7 + 5*7^2 + 2*7^3 + 2*7^4, 5*7^3 + 4*7^4, 5*7^2 + 5*7^3 + 5*7^4, 5*7 + 7^2 + 7^3 + 6*7^4, 6*7 + 2*7^2 + 7^3, 7 + 6*7^2 + 3*7^3 + 7^4, 4*7^3 + 7^4, 4*7 + 7^2 + 5*7^4, 5*7 + 3*7^3]

def t11_w : Fin 6 → List ℤ
  | 0 => [5 + 2*7 + 7^2, 5 + 3*7 + 3*7^2 + 2*7^3 + 2*7^4, 3 + 6*7^2 + 3*7^3, 6 + 6*7 + 3*7^3 + 5*7^4, 1, 0, 0, 0, 0, 0]
  | 1 => [3*7 + 7^2 + 2*7^3 + 5*7^4, 2 + 2*7 + 5*7^2 + 3*7^4, 6 + 2*7 + 3*7^2 + 5*7^3 + 7^4, 4*7 + 3*7^2 + 3*7^3 + 6*7^4, 0, 1, 0, 0, 0, 0]
  | 2 => [6 + 6*7 + 3*7^2 + 7^3, 2 + 3*7 + 3*7^2 + 6*7^3 + 4*7^4, 3 + 5*7 + 6*7^3 + 5*7^4, 4 + 4*7^2 + 5*7^3, 0, 0, 1, 0, 0, 0]
  | 3 => [6 + 7 + 2*7^2 + 4*7^3 + 4*7^4, 4 + 4*7 + 2*7^2 + 6*7^4, 3 + 3*7 + 3*7^2 + 3*7^3 + 5*7^4, 7 + 3*7^2 + 6*7^3 + 2*7^4, 0, 0, 0, 1, 0, 0]
  | 4 => [1 + 3*7 + 3*7^2 + 5*7^3 + 3*7^4, 2 + 3*7 + 7^2 + 4*7^3, 1 + 4*7 + 5*7^2 + 7^3 + 2*7^4, 5 + 2*7 + 6*7^2 + 4*7^3 + 7^4, 0, 0, 0, 0, 1, 0]
  | 5 => [3 + 2*7^2 + 4*7^3 + 4*7^4, 6 + 4*7 + 7^2 + 3*7^3 + 6*7^4, 6 + 6*7 + 2*7^2 + 2*7^3 + 5*7^4, 1 + 7 + 3*7^2 + 4*7^3, 0, 0, 0, 0, 0, 1]

def t11_minor_4x4 : ℤ :=
  det4Int
    (3*7 + 7^2 + 4*7^4)         (5*7 + 2*7^2 + 5*7^3 + 3*7^4) (5*7 + 2*7^2 + 3*7^3 + 2*7^4) (3*7^2 + 6*7^3 + 7^4)
    (5*7 + 6*7^2 + 2*7^3 + 3*7^4) (6*7 + 3*7^2 + 6*7^3)       (7 + 3*7^2 + 7^3 + 7^4)       (3*7^2 + 3*7^3 + 6*7^4)
    (4*7^2 + 7^3 + 3*7^4)       (7 + 3*7^2 + 5*7^3 + 3*7^4)   (5*7 + 6*7^2 + 3*7^3 + 7^4)   (6*7 + 4*7^2 + 3*7^4)
    (2*7 + 7^4)                 (4*7 + 5*7^2 + 2*7^3 + 2*7^4) (5*7^3 + 4*7^4)               (5*7^2 + 5*7^3 + 5*7^4)

/-- Exact `4×4` minor on cols `[0..3]` of `[D0, D3, D7, lll11]` has `v_7 = 4`. -/
theorem t11_minor_v7_eq_4 :
    (7 : ℤ) ^ 4 ∣ t11_minor_4x4 ∧ ¬ ((7 : ℤ) ^ 5 ∣ t11_minor_4x4) := by
  unfold t11_minor_4x4 det4Int; norm_num

/-- All 24 orthogonality checks `w_i · L_j ≡ 0 (mod 7^5)`. -/
theorem t11_ortho_mod_7_5 :
    ∀ (i : Fin 6) (j : Fin 4), (7 : ℤ) ^ 5 ∣ dotList (t11_w i) (t11_L j) := by
  intro i j; fin_cases i <;> fin_cases j <;> simp [t11_w, t11_L, dotList]

def t11_w1_0 : ℤ := 5 + 2 * 7 + 7 ^ 2
def t11_w6_9 : ℤ := 1

theorem t11_unit_w1_0_int : ¬ ((7 : ℤ) ∣ t11_w1_0) := by unfold t11_w1_0; norm_num
theorem t11_unit_w6_9_int : ¬ ((7 : ℤ) ∣ t11_w6_9) := by unfold t11_w6_9; norm_num

theorem t11_unit_w1_0_padic : ¬ ((7 : ℤ_[7]) ∣ (t11_w1_0 : ℤ_[7])) :=
  not_dvd_p_of_int_not_dvd t11_unit_w1_0_int

theorem t11_unit_w6_9_padic : ¬ ((7 : ℤ_[7]) ∣ (t11_w6_9 : ℤ_[7])) :=
  not_dvd_p_of_int_not_dvd t11_unit_w6_9_int

theorem t11_unit_w1_0_of_congr {c : ℤ_[7]}
    (hc : (7 : ℤ_[7]) ∣ c - (t11_w1_0 : ℤ_[7])) : ¬ ((7 : ℤ_[7]) ∣ c) :=
  not_dvd_p_of_congr_int hc t11_unit_w1_0_int

-- Disk (1, ±3): single w4 with v_7(I4) = 1, v_7(d4) ≥ 1
def t11_u0_disk1 : ℤ := 3 + 5 * 7 ^ 2
def t11_d_disk1  : ℤ := 4 * 7 + 4 * 7 ^ 2
theorem t11_disk1_w4_unit_and_deriv :
    ¬ ((7 : ℤ) ∣ t11_u0_disk1) ∧ ((7 : ℤ) ∣ t11_d_disk1) := by
  unfold t11_u0_disk1 t11_d_disk1; norm_num

-- Disk (2, ±3): single w1 with v_7(I1) = 1, v_7(d1) ≥ 1
def t11_u0_disk2 : ℤ := 1 + 4 * 7 + 4 * 7 ^ 2
def t11_d_disk2  : ℤ := 6 * 7 + 5 * 7 ^ 2 + 3 * 7 ^ 3
theorem t11_disk2_w1_unit_and_deriv :
    ¬ ((7 : ℤ) ∣ t11_u0_disk2) ∧ ((7 : ℤ) ∣ t11_d_disk2) := by
  unfold t11_u0_disk2 t11_d_disk2; norm_num

-- Disk (3, ±1): 2-diff det (w1, w2)
def t11_a0_disk3 : ℤ := 6 + 3 * 7 + 7 ^ 2
def t11_b0_disk3 : ℤ := 2 + 6 * 7 + 5 * 7 ^ 2
def t11_d1_disk3 : ℤ := 3 + 4 * 7 + 3 * 7 ^ 2 + 7 ^ 3
def t11_d2_disk3 : ℤ := 2 + 3 * 7 + 2 * 7 ^ 2 + 2 * 7 ^ 3
theorem t11_det_disk3_int :
    ¬ ((7 : ℤ) ∣ t11_a0_disk3 * t11_d2_disk3 - t11_b0_disk3 * t11_d1_disk3) := by
  unfold t11_a0_disk3 t11_b0_disk3 t11_d1_disk3 t11_d2_disk3; norm_num
theorem t11_det_disk3_v7_eq_1 :
    (7 : ℤ) ∣ (7 * t11_a0_disk3 * t11_d2_disk3 - 7 * t11_b0_disk3 * t11_d1_disk3) ∧
    ¬ ((7 : ℤ) ^ 2 ∣ (7 * t11_a0_disk3 * t11_d2_disk3 - 7 * t11_b0_disk3 * t11_d1_disk3)) := by
  unfold t11_a0_disk3 t11_b0_disk3 t11_d1_disk3 t11_d2_disk3; norm_num
theorem t11_det_disk3_of_congr {a₀ b₀ d₁ d₂ : ℤ_[7]}
    (ha : (7 : ℤ_[7]) ∣ a₀ - (t11_a0_disk3 : ℤ_[7]))
    (hb : (7 : ℤ_[7]) ∣ b₀ - (t11_b0_disk3 : ℤ_[7]))
    (hd₁ : (7 : ℤ_[7]) ∣ d₁ - (t11_d1_disk3 : ℤ_[7]))
    (hd₂ : (7 : ℤ_[7]) ∣ d₂ - (t11_d2_disk3 : ℤ_[7])) :
    ¬ ((7 : ℤ_[7]) ∣ a₀ * d₂ - b₀ * d₁) :=
  not_dvd_p_det_of_congr ha hb hd₁ hd₂ t11_det_disk3_int

-- Disk (4, ±3): 2-diff det (w1, w2)
def t11_a0_disk4 : ℤ := 3 + 4 * 7 + 7 ^ 2
def t11_b0_disk4 : ℤ := 3 + 6 * 7 + 2 * 7 ^ 2
def t11_d1_disk4 : ℤ := 6 + 2 * 7 + 5 * 7 ^ 2
def t11_d2_disk4 : ℤ := 1 + 5 * 7 + 4 * 7 ^ 2 + 5 * 7 ^ 3
theorem t11_det_disk4_int :
    ¬ ((7 : ℤ) ∣ t11_a0_disk4 * t11_d2_disk4 - t11_b0_disk4 * t11_d1_disk4) := by
  unfold t11_a0_disk4 t11_b0_disk4 t11_d1_disk4 t11_d2_disk4; norm_num
theorem t11_det_disk4_v7_eq_1 :
    (7 : ℤ) ∣ (7 * t11_a0_disk4 * t11_d2_disk4 - 7 * t11_b0_disk4 * t11_d1_disk4) ∧
    ¬ ((7 : ℤ) ^ 2 ∣ (7 * t11_a0_disk4 * t11_d2_disk4 - 7 * t11_b0_disk4 * t11_d1_disk4)) := by
  unfold t11_a0_disk4 t11_b0_disk4 t11_d1_disk4 t11_d2_disk4; norm_num
theorem t11_det_disk4_of_congr {a₀ b₀ d₁ d₂ : ℤ_[7]}
    (ha : (7 : ℤ_[7]) ∣ a₀ - (t11_a0_disk4 : ℤ_[7]))
    (hb : (7 : ℤ_[7]) ∣ b₀ - (t11_b0_disk4 : ℤ_[7]))
    (hd₁ : (7 : ℤ_[7]) ∣ d₁ - (t11_d1_disk4 : ℤ_[7]))
    (hd₂ : (7 : ℤ_[7]) ∣ d₂ - (t11_d2_disk4 : ℤ_[7])) :
    ¬ ((7 : ℤ_[7]) ∣ a₀ * d₂ - b₀ * d₁) :=
  not_dvd_p_det_of_congr ha hb hd₁ hd₂ t11_det_disk4_int

/-- All 11 residue disks of `C_11(F_7)`. -/
inductive T11Disk7
  | inf
  | zeroPos  | zeroNeg
  | onePos   | oneNeg
  | twoPos   | twoNeg
  | threePos | threeNeg
  | fourPos  | fourNeg
  deriving DecidableEq

/-- Minimal explicit obligations for `t = 11` (genus 10, rank 4, `p = 7`, `GRH=0` via `drafts/poitou_d2_t11_grh0_aggregate.log` + `drafts/delta_unit_legendre_t11_20261220.log`). -/
structure T11ColemanCertP7 where
  J : Type*
  [instAddCommGroup : AddCommGroup J]
  D : Fin 4 → J   -- [D0, D3, D7, lll11]
  L : J →+ (Fin 10 → ℚ_[7])
  finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 4 → ℤ), n ≠ 0 ∧ n • x = ∑ i, c i • D i
  w1 : Fin 10 → ℤ_[7]
  w2 : Fin 10 → ℤ_[7]
  w4 : Fin 10 → ℤ_[7]
  hw1_0_congr : (7 : ℤ_[7]) ∣ w1 0 - (t11_w1_0 : ℤ_[7])
  ann1 : ∀ i : Fin 4, ∑ k : Fin 10, (w1 k : ℚ_[7]) * L (D i) k = 0
  ann2 : ∀ i : Fin 4, ∑ k : Fin 10, (w2 k : ℚ_[7]) * L (D i) k = 0
  ann4 : ∀ i : Fin 4, ∑ k : Fin 10, (w4 k : ℚ_[7]) * L (D i) k = 0
  ajAff : (u v : ℚ) → v ^ 2 = f11Q u → J
  diskAff : (u v : ℚ) → v ^ 2 = f11Q u → T11Disk7
  not_inf_of_affine : ∀ u v h, diskAff u v h ≠ T11Disk7.inf
  -- (0, ±4^10) via w1
  F_pos : ℤ_[7] → ℤ_[7]
  R_pos : ℤ_[7] → ℤ_[7]
  hF_pos_0 : F_pos 0 = 0
  hF_pos_eq : ∀ w, F_pos w = w1 0 * w + R_pos w
  hR_pos_dvd : ∀ w, (7 : ℤ_[7]) * w ∣ R_pos w
  w_pos : (u v : ℚ) → v ^ 2 = f11Q u → ℤ_[7]
  w_pos_zero : ∀ u v h, diskAff u v h = T11Disk7.zeroPos →
    (∑ k : Fin 10, (w1 k : ℚ_[7]) * L (ajAff u v h) k = 0) → F_pos (w_pos u v h) = 0
  u_zero_pos : ∀ u v h, diskAff u v h = T11Disk7.zeroPos → w_pos u v h = 0 → u = 0
  F_neg : ℤ_[7] → ℤ_[7]
  R_neg : ℤ_[7] → ℤ_[7]
  hF_neg_0 : F_neg 0 = 0
  hF_neg_eq : ∀ w, F_neg w = (-w1 0) * w + R_neg w
  hR_neg_dvd : ∀ w, (7 : ℤ_[7]) * w ∣ R_neg w
  w_neg : (u v : ℚ) → v ^ 2 = f11Q u → ℤ_[7]
  w_neg_zero : ∀ u v h, diskAff u v h = T11Disk7.zeroNeg →
    (∑ k : Fin 10, (w1 k : ℚ_[7]) * L (ajAff u v h) k = 0) → F_neg (w_neg u v h) = 0
  u_zero_neg : ∀ u v h, diskAff u v h = T11Disk7.zeroNeg → w_neg u v h = 0 → u = 0
  -- (1, ±3) via single w4 (v_7(I4) = 1, v_7(d4) ≥ 1)
  u0_1 : ℤ_[7]
  d_1 : ℤ_[7]
  hu0_1 : (7 : ℤ_[7]) ∣ u0_1 - (t11_u0_disk1 : ℤ_[7])
  hd_1 : (7 : ℤ_[7]) ∣ d_1 - (t11_d_disk1 : ℤ_[7])
  F_1p : ℤ_[7] → ℤ_[7]
  R_1p : ℤ_[7] → ℤ_[7]
  hF_1p : ∀ w, F_1p w = (7 : ℤ_[7]) * u0_1 + (7 : ℤ_[7]) * d_1 * w + (7 : ℤ_[7]) ^ 2 * R_1p w
  F_1n : ℤ_[7] → ℤ_[7]
  R_1n : ℤ_[7] → ℤ_[7]
  hF_1n : ∀ w, F_1n w = (7 : ℤ_[7]) * (-u0_1) + (7 : ℤ_[7]) * d_1 * w + (7 : ℤ_[7]) ^ 2 * R_1n w
  w_1 : (u v : ℚ) → v ^ 2 = f11Q u → ℤ_[7]
  w_1p_zero : ∀ u v h, diskAff u v h = T11Disk7.onePos →
    (∑ k : Fin 10, (w4 k : ℚ_[7]) * L (ajAff u v h) k = 0) → F_1p (w_1 u v h) = 0
  w_1n_zero : ∀ u v h, diskAff u v h = T11Disk7.oneNeg →
    (∑ k : Fin 10, (w4 k : ℚ_[7]) * L (ajAff u v h) k = 0) → F_1n (w_1 u v h) = 0
  -- (2, ±3) via single w1 (v_7(I1) = 1, v_7(d1) ≥ 1)
  u0_2 : ℤ_[7]
  d_2 : ℤ_[7]
  hu0_2 : (7 : ℤ_[7]) ∣ u0_2 - (t11_u0_disk2 : ℤ_[7])
  hd_2 : (7 : ℤ_[7]) ∣ d_2 - (t11_d_disk2 : ℤ_[7])
  F_2p : ℤ_[7] → ℤ_[7]
  R_2p : ℤ_[7] → ℤ_[7]
  hF_2p : ∀ w, F_2p w = (7 : ℤ_[7]) * u0_2 + (7 : ℤ_[7]) * d_2 * w + (7 : ℤ_[7]) ^ 2 * R_2p w
  F_2n : ℤ_[7] → ℤ_[7]
  R_2n : ℤ_[7] → ℤ_[7]
  hF_2n : ∀ w, F_2n w = (7 : ℤ_[7]) * (-u0_2) + (7 : ℤ_[7]) * d_2 * w + (7 : ℤ_[7]) ^ 2 * R_2n w
  w_2 : (u v : ℚ) → v ^ 2 = f11Q u → ℤ_[7]
  w_2p_zero : ∀ u v h, diskAff u v h = T11Disk7.twoPos →
    (∑ k : Fin 10, (w1 k : ℚ_[7]) * L (ajAff u v h) k = 0) → F_2p (w_2 u v h) = 0
  w_2n_zero : ∀ u v h, diskAff u v h = T11Disk7.twoNeg →
    (∑ k : Fin 10, (w1 k : ℚ_[7]) * L (ajAff u v h) k = 0) → F_2n (w_2 u v h) = 0
  -- (3, ±1) via 2-diff det (w1, w2)
  a0_3 : ℤ_[7]
  b0_3 : ℤ_[7]
  d1_3 : ℤ_[7]
  d2_3 : ℤ_[7]
  ha0_3 : (7 : ℤ_[7]) ∣ a0_3 - (t11_a0_disk3 : ℤ_[7])
  hb0_3 : (7 : ℤ_[7]) ∣ b0_3 - (t11_b0_disk3 : ℤ_[7])
  hd1_3 : (7 : ℤ_[7]) ∣ d1_3 - (t11_d1_disk3 : ℤ_[7])
  hd2_3 : (7 : ℤ_[7]) ∣ d2_3 - (t11_d2_disk3 : ℤ_[7])
  FA_3p : ℤ_[7] → ℤ_[7]
  FB_3p : ℤ_[7] → ℤ_[7]
  RA_3p : ℤ_[7] → ℤ_[7]
  RB_3p : ℤ_[7] → ℤ_[7]
  hFA_3p : ∀ w, FA_3p w = (7 : ℤ_[7]) * a0_3 + (7 : ℤ_[7]) * d1_3 * w + (7 : ℤ_[7]) ^ 2 * RA_3p w
  hFB_3p : ∀ w, FB_3p w = (7 : ℤ_[7]) * b0_3 + (7 : ℤ_[7]) * d2_3 * w + (7 : ℤ_[7]) ^ 2 * RB_3p w
  FA_3n : ℤ_[7] → ℤ_[7]
  FB_3n : ℤ_[7] → ℤ_[7]
  RA_3n : ℤ_[7] → ℤ_[7]
  RB_3n : ℤ_[7] → ℤ_[7]
  hFA_3n : ∀ w, FA_3n w = (7 : ℤ_[7]) * (-a0_3) + (7 : ℤ_[7]) * d1_3 * w + (7 : ℤ_[7]) ^ 2 * RA_3n w
  hFB_3n : ∀ w, FB_3n w = (7 : ℤ_[7]) * (-b0_3) + (7 : ℤ_[7]) * d2_3 * w + (7 : ℤ_[7]) ^ 2 * RB_3n w
  w_3 : (u v : ℚ) → v ^ 2 = f11Q u → ℤ_[7]
  w_3p_zero : ∀ u v h, diskAff u v h = T11Disk7.threePos →
    (∑ k : Fin 10, (w1 k : ℚ_[7]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 10, (w2 k : ℚ_[7]) * L (ajAff u v h) k = 0) →
    FA_3p (w_3 u v h) = 0 ∧ FB_3p (w_3 u v h) = 0
  w_3n_zero : ∀ u v h, diskAff u v h = T11Disk7.threeNeg →
    (∑ k : Fin 10, (w1 k : ℚ_[7]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 10, (w2 k : ℚ_[7]) * L (ajAff u v h) k = 0) →
    FA_3n (w_3 u v h) = 0 ∧ FB_3n (w_3 u v h) = 0
  -- (4, ±3) via 2-diff det (w1, w2)
  a0_4 : ℤ_[7]
  b0_4 : ℤ_[7]
  d1_4 : ℤ_[7]
  d2_4 : ℤ_[7]
  ha0_4 : (7 : ℤ_[7]) ∣ a0_4 - (t11_a0_disk4 : ℤ_[7])
  hb0_4 : (7 : ℤ_[7]) ∣ b0_4 - (t11_b0_disk4 : ℤ_[7])
  hd1_4 : (7 : ℤ_[7]) ∣ d1_4 - (t11_d1_disk4 : ℤ_[7])
  hd2_4 : (7 : ℤ_[7]) ∣ d2_4 - (t11_d2_disk4 : ℤ_[7])
  FA_4p : ℤ_[7] → ℤ_[7]
  FB_4p : ℤ_[7] → ℤ_[7]
  RA_4p : ℤ_[7] → ℤ_[7]
  RB_4p : ℤ_[7] → ℤ_[7]
  hFA_4p : ∀ w, FA_4p w = (7 : ℤ_[7]) * a0_4 + (7 : ℤ_[7]) * d1_4 * w + (7 : ℤ_[7]) ^ 2 * RA_4p w
  hFB_4p : ∀ w, FB_4p w = (7 : ℤ_[7]) * b0_4 + (7 : ℤ_[7]) * d2_4 * w + (7 : ℤ_[7]) ^ 2 * RB_4p w
  FA_4n : ℤ_[7] → ℤ_[7]
  FB_4n : ℤ_[7] → ℤ_[7]
  RA_4n : ℤ_[7] → ℤ_[7]
  RB_4n : ℤ_[7] → ℤ_[7]
  hFA_4n : ∀ w, FA_4n w = (7 : ℤ_[7]) * (-a0_4) + (7 : ℤ_[7]) * d1_4 * w + (7 : ℤ_[7]) ^ 2 * RA_4n w
  hFB_4n : ∀ w, FB_4n w = (7 : ℤ_[7]) * (-b0_4) + (7 : ℤ_[7]) * d2_4 * w + (7 : ℤ_[7]) ^ 2 * RB_4n w
  w_4 : (u v : ℚ) → v ^ 2 = f11Q u → ℤ_[7]
  w_4p_zero : ∀ u v h, diskAff u v h = T11Disk7.fourPos →
    (∑ k : Fin 10, (w1 k : ℚ_[7]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 10, (w2 k : ℚ_[7]) * L (ajAff u v h) k = 0) →
    FA_4p (w_4 u v h) = 0 ∧ FB_4p (w_4 u v h) = 0
  w_4n_zero : ∀ u v h, diskAff u v h = T11Disk7.fourNeg →
    (∑ k : Fin 10, (w1 k : ℚ_[7]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 10, (w2 k : ℚ_[7]) * L (ajAff u v h) k = 0) →
    FA_4n (w_4 u v h) = 0 ∧ FB_4n (w_4 u v h) = 0

attribute [instance] T11ColemanCertP7.instAddCommGroup

theorem C11_affine_u_eq_zero_of_cert_p7 (cert : T11ColemanCertP7)
    (u v : ℚ) (h : v ^ 2 = f11Q u) : u = 0 := by
  have h1 := annihilates_4_all_of_finite_index cert.L cert.D cert.finite_index
    cert.w1 cert.ann1 (cert.ajAff u v h)
  have h2 := annihilates_4_all_of_finite_index cert.L cert.D cert.finite_index
    cert.w2 cert.ann2 (cert.ajAff u v h)
  have h4 := annihilates_4_all_of_finite_index cert.L cert.D cert.finite_index
    cert.w4 cert.ann4 (cert.ajAff u v h)
  have hw1_unit := t11_unit_w1_0_of_congr cert.hw1_0_congr
  have hu1 := not_dvd_p_of_congr_int cert.hu0_1 t11_disk1_w4_unit_and_deriv.1
  have hd1 := dvd_p_of_congr_int cert.hd_1 t11_disk1_w4_unit_and_deriv.2
  have hu2 := not_dvd_p_of_congr_int cert.hu0_2 t11_disk2_w1_unit_and_deriv.1
  have hd2 := dvd_p_of_congr_int cert.hd_2 t11_disk2_w1_unit_and_deriv.2
  have hdet3 := t11_det_disk3_of_congr cert.ha0_3 cert.hb0_3 cert.hd1_3 cert.hd2_3
  have hdet4 := t11_det_disk4_of_congr cert.ha0_4 cert.hb0_4 cert.hd1_4 cert.hd2_4
  match hd : cert.diskAff u v h with
  | T11Disk7.inf => exact absurd hd (cert.not_inf_of_affine u v h)
  | T11Disk7.zeroPos =>
    have hw0 := strassmann_unique_zero_at_zero
      cert.hF_pos_0 cert.hF_pos_eq hw1_unit cert.hR_pos_dvd _
      (cert.w_pos_zero u v h hd h1)
    exact cert.u_zero_pos u v h hd hw0
  | T11Disk7.zeroNeg =>
    have hw0 := strassmann_unique_zero_at_zero
      cert.hF_neg_0 cert.hF_neg_eq (not_dvd_p_neg hw1_unit) cert.hR_neg_dvd _
      (cert.w_neg_zero u v h hd h1)
    exact cert.u_zero_neg u v h hd hw0
  | T11Disk7.onePos =>
    exact absurd (cert.w_1p_zero u v h hd h4)
      (strassmann_no_zero_val1_deriv_dvd_p cert.hF_1p hu1 hd1 _)
  | T11Disk7.oneNeg =>
    exact absurd (cert.w_1n_zero u v h hd h4)
      (strassmann_no_zero_val1_deriv_dvd_p cert.hF_1n (not_dvd_p_neg hu1) hd1 _)
  | T11Disk7.twoPos =>
    exact absurd (cert.w_2p_zero u v h hd h1)
      (strassmann_no_zero_val1_deriv_dvd_p cert.hF_2p hu2 hd2 _)
  | T11Disk7.twoNeg =>
    exact absurd (cert.w_2n_zero u v h hd h1)
      (strassmann_no_zero_val1_deriv_dvd_p cert.hF_2n (not_dvd_p_neg hu2) hd2 _)
  | T11Disk7.threePos =>
    exact absurd (cert.w_3p_zero u v h hd h1 h2)
      (strassmann_two_diff_no_common_zero cert.hFA_3p cert.hFB_3p hdet3 _)
  | T11Disk7.threeNeg =>
    exact absurd (cert.w_3n_zero u v h hd h1 h2)
      (strassmann_involution_symmetric cert.hFA_3n cert.hFB_3n hdet3 _)
  | T11Disk7.fourPos =>
    exact absurd (cert.w_4p_zero u v h hd h1 h2)
      (strassmann_two_diff_no_common_zero cert.hFA_4p cert.hFB_4p hdet4 _)
  | T11Disk7.fourNeg =>
    exact absurd (cert.w_4n_zero u v h hd h1 h2)
      (strassmann_involution_symmetric cert.hFA_4n cert.hFB_4n hdet4 _)

theorem t11_no_pos_goormaghtigh_of_cert_p7 (cert : T11ColemanCertP7)
    {x y : ℕ} (hy : 0 < y) (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 22, y ^ i) : False :=
  no_t11_goormaghtigh_of_C11_affine (C11_affine_u_eq_zero_of_cert_p7 cert) hy h

theorem t11_no_raw_of_cert_p7 (cert : T11ColemanCertP7)
    {x y : ℕ} (hy : 2 ≤ y) (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 22 - 1) : False :=
  no_t11_raw_of_C11_affine (C11_affine_u_eq_zero_of_cert_p7 cert) hy h

/-! ### Section 5: Axiom audit -/

#print axioms linearIndependent_int_of_minor_det_ne_zero
#print axioms quad_linearIndependent_of_det4_ne_zero
#print axioms pair_linearIndependent_of_minor_ne_zero
#print axioms annihilates_4_all_of_finite_index
#print axioms strassmann_no_zero_val1_deriv_dvd_p
#print axioms strassmann_two_diff_no_common_zero
#print axioms strassmann_involution_symmetric
#print axioms t9_goormaghtigh_to_C9
#print axioms t9_D3_on_C9
#print axioms t9_D6_on_C9
#print axioms t9_D9_on_C9
#print axioms f9Q_ne_zero
#print axioms t9_torsion_gcd_eq_one
#print axioms t9AffinePts5_complete
#print axioms t9_minor_v5_eq_4
#print axioms t9_ortho_mod_5_5
#print axioms t9_unit_w1_0_padic
#print axioms t9_unit_w4_7_padic
#print axioms t9_det_disk3_v5_eq_1
#print axioms t9_det_disk4_v5_eq_1
#print axioms C9_affine_u_eq_zero_of_cert_p5
#print axioms t9_no_pos_goormaghtigh_of_cert_p5
#print axioms t9_no_raw_of_cert_p5
#print axioms t10_goormaghtigh_to_C10
#print axioms t10_unred15_on_C10
#print axioms f10Q_ne_zero
#print axioms t10AffinePts5_complete
#print axioms t10_minor_v5_eq_2
#print axioms t10_ortho_w7_mod_5_4
#print axioms t10_unit_w7_0_padic
#print axioms t10_unit_w7_8_padic
#print axioms C10_affine_u_eq_zero_of_cert_p5
#print axioms t10_no_pos_goormaghtigh_of_cert_p5
#print axioms t10_no_raw_of_cert_p5
#print axioms t11_goormaghtigh_to_C11
#print axioms t11_D3_on_C11
#print axioms t11_D7_on_C11
#print axioms t11_lll11_on_C11
#print axioms f11Q_ne_zero
#print axioms t11AffinePts7_complete
#print axioms t11_minor_v7_eq_4
#print axioms t11_ortho_mod_7_5
#print axioms t11_unit_w1_0_padic
#print axioms t11_unit_w6_9_padic
#print axioms t11_disk1_w4_unit_and_deriv
#print axioms t11_disk2_w1_unit_and_deriv
#print axioms t11_det_disk3_v7_eq_1
#print axioms t11_det_disk4_v7_eq_1
#print axioms C11_affine_u_eq_zero_of_cert_p7
#print axioms t11_no_pos_goormaghtigh_of_cert_p7
#print axioms t11_no_raw_of_cert_p7

end Wall2T9T10T11ColemanCert
