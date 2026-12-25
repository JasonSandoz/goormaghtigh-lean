/-
  Wall 2 concrete `t = 4` and `t = 5` Chabauty–Coleman certificates
  (`namespace Wall2T4T5ColemanCert`).

  Standalone, Mathlib-only Lean 4 formalization of the remaining two
  `closed_small_t` slices from:
  - `drafts/t4_coleman_pari.gp` + `drafts/t4_coleman_pari.log`
    (`C_4 : v^2 = f_4(u)`, genus 3, rank 1, GRH = 0, primes `p = 5` and `p = 11`)
  - `drafts/t5_coleman_pari.gp` + `drafts/t5_coleman_pari.log`
    (`C_5 : v^2 = f_5(u)`, genus 4, rank 2, GRH = 0, prime `p = 5`, including
     the 2-differential Strassmann determinant check on `(3, ±2)`).

  Zero `sorry`, zero warnings, strictly standard axioms
  (`propext`, `Classical.choice`, `Quot.sound`).
-/

import Mathlib.NumberTheory.Padics.PadicIntegers
import Mathlib.NumberTheory.Padics.PadicVal.Basic
import Mathlib.LinearAlgebra.LinearIndependent.Defs
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.Data.Rat.Defs
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.LinearCombination

namespace Wall2T4T5ColemanCert

open scoped BigOperators

/-! ### Section 1: Self-contained Strassmann, involution, rank, and tail core -/

instance instFactPrime5  : Fact (Nat.Prime 5)  := ⟨Nat.prime_five⟩
instance instFactPrime7  : Fact (Nat.Prime 7)  := ⟨by decide⟩
instance instFactPrime11 : Fact (Nat.Prime 11) := ⟨by decide⟩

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

/-- **Two-differential Strassmann determinant lemma** (used for `t = 5` on `(3, ±2)`). -/
theorem strassmann_two_diff_no_common_zero {p : ℕ} [Fact p.Prime]
    {F_A F_B R_A R_B : ℤ_[p] → ℤ_[p]} {a₀ b₀ d_A d_B : ℤ_[p]}
    (hA : ∀ w : ℤ_[p],
      F_A w = (p : ℤ_[p]) * a₀ + (p : ℤ_[p]) * d_A * w + (p : ℤ_[p]) ^ 2 * R_A w)
    (hB : ∀ w : ℤ_[p],
      F_B w = (p : ℤ_[p]) * b₀ + (p : ℤ_[p]) * d_B * w + (p : ℤ_[p]) ^ 2 * R_B w)
    (hdet : ¬ ((p : ℤ_[p]) ∣ (a₀ * d_B - b₀ * d_A))) :
    ∀ w : ℤ_[p], ¬ (F_A w = 0 ∧ F_B w = 0) := by
  intro w ⟨hwA, hwB⟩
  rw [hA w] at hwA
  rw [hB w] at hwB
  have hfacA : (p : ℤ_[p]) * (a₀ + d_A * w + (p : ℤ_[p]) * R_A w) = 0 := by
    linear_combination hwA
  have hfacB : (p : ℤ_[p]) * (b₀ + d_B * w + (p : ℤ_[p]) * R_B w) = 0 := by
    linear_combination hwB
  have hcA : a₀ + d_A * w + (p : ℤ_[p]) * R_A w = 0 :=
    (mul_eq_zero.mp hfacA).resolve_left (prime_cast_ne_zero p)
  have hcB : b₀ + d_B * w + (p : ℤ_[p]) * R_B w = 0 :=
    (mul_eq_zero.mp hfacB).resolve_left (prime_cast_ne_zero p)
  apply hdet
  refine ⟨-(d_B * R_A w - d_A * R_B w), ?_⟩
  linear_combination d_B * hcA - d_A * hcB

/-- **Hyperelliptic-involution symmetric determinant lemma** (conjugate disk `(3, -2)`). -/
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
  rw [heq]
  exact not_dvd_p_neg hdet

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
  have hrhs : ∑ i : Fin r, ω (L (c i • D i)) = 0 := by
    refine Finset.sum_eq_zero ?_
    intro i _
    rw [map_zsmul, map_zsmul, hω i, smul_zero]
  rw [hrhs, nsmul_eq_mul] at hmap
  exact (mul_eq_zero.mp hmap).resolve_left (Nat.cast_ne_zero.mpr hn)

/-- Pair-of-differentials specialization over `ℚ_[p]` (used for `t = 5`). -/
theorem annihilates_pair_all_of_finite_index
    {p : ℕ} [Fact p.Prime]
    {J V : Type*} [AddCommGroup J] [AddCommGroup V] [Module ℚ_[p] V]
    (L : J →+ V) (r : ℕ) (D : Fin r → J)
    (hfin : ∀ x : J, ∃ (n : ℕ) (c : Fin r → ℤ), n ≠ 0 ∧ n • x = ∑ i, c i • D i)
    (ω_A ω_B : V →ₗ[ℚ_[p]] ℚ_[p])
    (hωA : ∀ i : Fin r, ω_A (L (D i)) = 0)
    (hωB : ∀ i : Fin r, ω_B (L (D i)) = 0) :
    ∀ x : J, ω_A (L x) = 0 ∧ ω_B (L x) = 0 :=
  fun x => ⟨annihilates_all_of_finite_index L r D hfin ω_A hωA x,
            annihilates_all_of_finite_index L r D hfin ω_B hωB x⟩

/-- **Rank-exactness helper**: `K`-linear independence of `L (D i)` implies `ℤ`-linear
independence of `D` (used for `t = 5` rank 2 from nonzero `2×2` minor of `[L0; L1]`). -/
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
        = ∑ i : Fin r, c i • L (D i) := by
          refine Finset.sum_congr rfl ?_
          intro i _; exact Int.cast_smul_eq_zsmul K (c i) (L (D i))
      _ = ∑ i : Fin r, L (c i • D i) := by
          refine Finset.sum_congr rfl ?_
          intro i _; exact (map_zsmul L (c i) (D i)).symm
      _ = 0 := h1
  intro i
  exact Int.cast_eq_zero.mp ((Fintype.linearIndependent_iff.mp hli) (fun j => (c j : K)) hmap i)

/-- A `2×2` minor of `(L0, L1)` being nonzero implies `L0, L1` are `ℚ_[p]`-linearly
independent, and hence `(D0, D1)` are `ℤ`-linearly independent in `J`. -/
theorem pair_linearIndependent_of_minor_ne_zero
    {p : ℕ} [Fact p.Prime] {J : Type*} [AddCommGroup J]
    (L : J →+ (Fin 4 → ℚ_[p])) (D : Fin 2 → J)
    (i j : Fin 4)
    (hminor : L (D 0) i * L (D 1) j - L (D 0) j * L (D 1) i ≠ 0) :
    LinearIndependent ℤ D := by
  refine linearIndependent_int_of_linearIndependent_map (K := ℚ_[p]) L D ?_
  rw [Fintype.linearIndependent_iff]
  intro c hc
  have hi : c 0 * L (D 0) i + c 1 * L (D 1) i = 0 := by
    have := congrFun hc i
    simpa [Fin.sum_univ_two] using this
  have hj : c 0 * L (D 0) j + c 1 * L (D 1) j = 0 := by
    have := congrFun hc j
    simpa [Fin.sum_univ_two] using this
  have hc0 : c 0 * (L (D 0) i * L (D 1) j - L (D 0) j * L (D 1) i) = 0 := by
    linear_combination L (D 1) j * hi - L (D 1) i * hj
  have hc1 : c 1 * (L (D 0) i * L (D 1) j - L (D 0) j * L (D 1) i) = 0 := by
    linear_combination -L (D 0) j * hi + L (D 0) i * hj
  intro k
  fin_cases k
  · exact (mul_eq_zero.mp hc0).resolve_right hminor
  · exact (mul_eq_zero.mp hc1).resolve_right hminor

/-- For every `v ≥ 1`, `v + 3 ≤ 5 ^ v`. -/
theorem add_three_le_five_pow : ∀ v : ℕ, 1 ≤ v → v + 3 ≤ 5 ^ v
  | 0, hv => by omega
  | 1, _ => by norm_num
  | v + 2, _ => by
    have ih : v + 1 + 3 ≤ 5 ^ (v + 1) := add_three_le_five_pow (v + 1) (by omega)
    have hpow : 5 ^ (v + 2) = 5 * 5 ^ (v + 1) := by ring
    omega

/-- **Tail valuation bound (`k ≥ 2`, `p ≥ 5`)**: `k - padicValNat p k ≥ 2`. -/
theorem power_series_eval_tail_bound {p k : ℕ} (_hp : p.Prime) (hp5 : 5 ≤ p) (hk : 2 ≤ k) :
    2 ≤ k - padicValNat p k := by
  set v := padicValNat p k
  by_cases hv : v = 0
  · omega
  · have hv1 : 1 ≤ v := Nat.pos_of_ne_zero hv
    have hle : p ^ v ≤ k := Nat.le_of_dvd (by omega) pow_padicValNat_dvd
    have h5le : 5 ^ v ≤ p ^ v := Nat.pow_le_pow_left hp5 v
    have hbound : v + 3 ≤ 5 ^ v := add_three_le_five_pow v hv1
    omega

/-- Helper: lifting non-divisibility of a 2x2 determinant `a₀*dB - b₀*dA` mod `p` in `ℤ_[p]`. -/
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

/-! ### Section 2: `t = 4` (`C_4 : v^2 = f_4(u)`, genus 3, rank 1, `p = 5` & `p = 11`) -/

def f4 (u : ℤ) : ℤ :=
  u ^ 7 + 4 * u ^ 6 + 16 * u ^ 5 + 64 * u ^ 4 + 256 * u ^ 3 + 1024 * u ^ 2 + 4096 * u + 4096

def f4Deriv (u : ℤ) : ℤ :=
  7 * u ^ 6 + 24 * u ^ 5 + 80 * u ^ 4 + 256 * u ^ 3 + 768 * u ^ 2 + 2048 * u + 4096

def f4Q (u : ℚ) : ℚ :=
  u ^ 7 + 4 * u ^ 6 + 16 * u ^ 5 + 64 * u ^ 4 + 256 * u ^ 3 + 1024 * u ^ 2 + 4096 * u + 4096

def f4Mod (p : ℕ) (u : ZMod p) : ZMod p :=
  u ^ 7 + 4 * u ^ 6 + 16 * u ^ 5 + 64 * u ^ 4 + 256 * u ^ 3 + 1024 * u ^ 2 + 4096 * u + 4096

def f4DerivMod (p : ℕ) (u : ZMod p) : ZMod p :=
  7 * u ^ 6 + 24 * u ^ 5 + 80 * u ^ 4 + 256 * u ^ 3 + 768 * u ^ 2 + 2048 * u + 4096

/-- Discriminant magnitude `|disc(f_4)| = 2^72 * 23 * 282809` (from `t4_coleman_pari.log`). -/
def discF4 : ℤ := 2 ^ 72 * 23 * 282809

/-- Exact change of variables mapping a Goormaghtigh `t = 4` solution `(x, y)` to
`(u, v) = (4 y, 64 (2 x + 1))` on `C_4 : v^2 = f_4(u)`. -/
theorem t4_goormaghtigh_to_C4 {x y : ℤ}
    (h : x ^ 2 + x + 1 = 1 + y + y ^ 2 + y ^ 3 + y ^ 4 + y ^ 5 + y ^ 6 + y ^ 7) :
    (64 * (2 * x + 1)) ^ 2 = f4 (4 * y) := by
  unfold f4
  linear_combination 16384 * h

theorem t4_goormaghtigh_to_C4_Q {x y : ℕ}
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 8, y ^ i) :
    ((64 * (2 * (x : ℤ) + 1) : ℤ) : ℚ) ^ 2 = f4Q ((4 * (y : ℤ) : ℤ) : ℚ) := by
  have hz : ((x : ℤ) ^ 2 + (x : ℤ) + 1)
      = 1 + (y : ℤ) + (y : ℤ) ^ 2 + (y : ℤ) ^ 3 + (y : ℤ) ^ 4
        + (y : ℤ) ^ 5 + (y : ℤ) ^ 6 + (y : ℤ) ^ 7 := by
    have : x ^ 2 + x + 1 = 1 + y + y ^ 2 + y ^ 3 + y ^ 4 + y ^ 5 + y ^ 6 + y ^ 7 := by
      simpa [Finset.sum_range_succ, add_assoc] using h
    exact_mod_cast this
  have hC4 := t4_goormaghtigh_to_C4 hz
  have hq := congrArg (fun z : ℤ => (z : ℚ)) hC4
  unfold f4 at hq; unfold f4Q
  simpa using hq

theorem known_affine_pts_on_C4 : f4 0 = 64 ^ 2 ∧ f4 0 = (-64) ^ 2 := by
  unfold f4; norm_num

theorem no_t4_goormaghtigh_of_C4_affine
    (hC4 : ∀ u v : ℚ, v ^ 2 = f4Q u → u = 0)
    {x y : ℕ} (hy : 0 < y)
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 8, y ^ i) : False := by
  have hu0 : ((4 * (y : ℤ) : ℤ) : ℚ) = 0 := hC4 _ _ (t4_goormaghtigh_to_C4_Q h)
  have hy0 : (y : ℚ) = 0 := by
    have : (4 : ℚ) * (y : ℚ) = 0 := by simpa using hu0
    linarith
  exact (Nat.cast_ne_zero.mpr (Nat.ne_of_gt hy)) hy0

theorem no_t4_raw_of_C4_affine
    (hC4 : ∀ u v : ℚ, v ^ 2 = f4Q u → u = 0)
    {x y : ℕ} (hy : 2 ≤ y)
    (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 8 - 1) : False := by
  have hgeom : (y - 1) * ∑ i ∈ Finset.range 8, y ^ i = y ^ 8 - 1 := by
    have h1 : 1 ≤ y := by omega
    have h18 : 1 ≤ y ^ 8 := Nat.one_le_pow 8 y (by omega)
    have hnat : (y - 1) * (1 + y + y ^ 2 + y ^ 3 + y ^ 4 + y ^ 5 + y ^ 6 + y ^ 7)
        = y ^ 8 - 1 := by
      zify [h1, h18]; ring
    simpa [Finset.sum_range_succ, add_assoc] using hnat
  have hsum : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 8, y ^ i :=
    Nat.eq_of_mul_eq_mul_left (by omega : 0 < y - 1) (h.trans hgeom.symm)
  exact no_t4_goormaghtigh_of_C4_affine hC4 (by omega) hsum

/-- `f_4` has no roots modulo `5`. -/
theorem f4Mod5_ne_zero : ∀ u : ZMod 5, f4Mod 5 u ≠ 0 := by decide

/-- Homogenized `f_4(a, b) ≡ 0 (mod 5)` forces `a ≡ b ≡ 0 (mod 5)`. -/
theorem f4HomMod5_eq_zero :
    ∀ a b : ZMod 5,
      a ^ 7 + 4 * a ^ 6 * b + 16 * a ^ 5 * b ^ 2 + 64 * a ^ 4 * b ^ 3
        + 256 * a ^ 3 * b ^ 4 + 1024 * a ^ 2 * b ^ 5
        + 4096 * a * b ^ 6 + 4096 * b ^ 7 = 0 → a = 0 ∧ b = 0 := by decide

/-- **Unconditional**: `f_4(u) ≠ 0` for all `u : ℚ` (no rational Weierstrass points). -/
theorem f4Q_ne_zero (u : ℚ) : f4Q u ≠ 0 := by
  intro hu
  set a : ℤ := u.num
  set b : ℤ := (u.den : ℤ)
  have hbQ_ne : (b : ℚ) ≠ 0 := Int.cast_ne_zero.mpr (Int.natCast_ne_zero.mpr u.den_ne_zero)
  have hu_eq : u = (a : ℚ) / (b : ℚ) := (Rat.num_div_den u).symm
  have hhomQ : (a : ℚ) ^ 7 + 4 * (a : ℚ) ^ 6 * (b : ℚ) + 16 * (a : ℚ) ^ 5 * (b : ℚ) ^ 2
      + 64 * (a : ℚ) ^ 4 * (b : ℚ) ^ 3 + 256 * (a : ℚ) ^ 3 * (b : ℚ) ^ 4
      + 1024 * (a : ℚ) ^ 2 * (b : ℚ) ^ 5 + 4096 * (a : ℚ) * (b : ℚ) ^ 6
      + 4096 * (b : ℚ) ^ 7 = 0 := by
    rw [hu_eq] at hu; unfold f4Q at hu; field_simp [hbQ_ne] at hu; linarith
  have hhomZ : a ^ 7 + 4 * a ^ 6 * b + 16 * a ^ 5 * b ^ 2 + 64 * a ^ 4 * b ^ 3
      + 256 * a ^ 3 * b ^ 4 + 1024 * a ^ 2 * b ^ 5 + 4096 * a * b ^ 6 + 4096 * b ^ 7 = 0 := by
    exact_mod_cast hhomQ
  have hmod5 : (a : ZMod 5) ^ 7 + 4 * (a : ZMod 5) ^ 6 * (b : ZMod 5)
      + 16 * (a : ZMod 5) ^ 5 * (b : ZMod 5) ^ 2 + 64 * (a : ZMod 5) ^ 4 * (b : ZMod 5) ^ 3
      + 256 * (a : ZMod 5) ^ 3 * (b : ZMod 5) ^ 4 + 1024 * (a : ZMod 5) ^ 2 * (b : ZMod 5) ^ 5
      + 4096 * (a : ZMod 5) * (b : ZMod 5) ^ 6 + 4096 * (b : ZMod 5) ^ 7 = 0 := by
    have := congrArg (fun z : ℤ => (z : ZMod 5)) hhomZ; simpa using this
  obtain ⟨ha5, hb5⟩ := f4HomMod5_eq_zero (a : ZMod 5) (b : ZMod 5) hmod5
  have hd_na : 5 ∣ a.natAbs :=
    Int.natCast_dvd_natCast.mp (by simpa using (ZMod.intCast_zmod_eq_zero_iff_dvd a 5).mp ha5)
  have hd_nb : 5 ∣ u.den :=
    Int.natCast_dvd_natCast.mp ((ZMod.intCast_zmod_eq_zero_iff_dvd b 5).mp hb5)
  have h5gcd : 5 ∣ Nat.gcd a.natAbs u.den := Nat.dvd_gcd hd_na hd_nb
  rw [u.reduced] at h5gcd; norm_num at h5gcd

/-- Good prime checks for `C_4`. -/
theorem t4_good_prime_5  : ¬ ((5 : ℤ)  ∣ discF4) := by unfold discF4; norm_num
theorem t4_good_prime_7  : ¬ ((7 : ℤ)  ∣ discF4) := by unfold discF4; norm_num
theorem t4_good_prime_11 : ¬ ((11 : ℤ) ∣ discF4) := by unfold discF4; norm_num
theorem t4_good_prime_17 : ¬ ((17 : ℤ) ∣ discF4) := by unfold discF4; norm_num
theorem t4_good_prime_31 : ¬ ((31 : ℤ) ∣ discF4) := by unfold discF4; norm_num

def t4JCard5  : ℕ := 106
def t4JCard7  : ℕ := 490
def t4JCard11 : ℕ := 1680
def t4JCard17 : ℕ := 3387
def t4JCard31 : ℕ := 33898

theorem t4_torsion_gcd_eq_one : Nat.gcd t4JCard5 t4JCard17 = 1 := by
  unfold t4JCard5 t4JCard17; decide

theorem t4_saturation_v1_checks :
    (2 ∣ t4JCard31 ∧ ¬ 4 ∣ t4JCard31) ∧
    (3 ∣ t4JCard11 ∧ ¬ 9 ∣ t4JCard11) ∧
    (5 ∣ t4JCard7  ∧ ¬ 25 ∣ t4JCard7) ∧
    (7 ∣ t4JCard11 ∧ ¬ 49 ∣ t4JCard11) ∧
    (53 ∣ t4JCard5 ∧ ¬ 2809 ∣ t4JCard5) := by
  unfold t4JCard31 t4JCard11 t4JCard7 t4JCard5; norm_num

theorem t4_sat_implies_coprime_p5_p11 {q : ℕ}
    (h2 : ¬ 2 ∣ q) (h3 : ¬ 3 ∣ q) (h5 : ¬ 5 ∣ q) (h7 : ¬ 7 ∣ q) (h53 : ¬ 53 ∣ q) :
    Nat.Coprime q t4JCard5 ∧ Nat.Coprime q t4JCard11 := by
  have c2  : Nat.Coprime q 2  := (Nat.prime_two.coprime_iff_not_dvd.mpr h2).symm
  have c3  : Nat.Coprime q 3  := (Nat.prime_three.coprime_iff_not_dvd.mpr h3).symm
  have c5  : Nat.Coprime q 5  := (Nat.prime_five.coprime_iff_not_dvd.mpr h5).symm
  have c7  : Nat.Coprime q 7  := (instFactPrime7.out.coprime_iff_not_dvd.mpr h7).symm
  have c53 : Nat.Coprime q 53 := ((by decide : Nat.Prime 53).coprime_iff_not_dvd.mpr h53).symm
  constructor
  · have : t4JCard5 = 2 * 53 := by unfold t4JCard5; norm_num
    rw [this]; exact Nat.Coprime.mul_right c2 c53
  · have : t4JCard11 = 2 ^ 4 * 3 * 5 * 7 := by unfold t4JCard11; norm_num
    rw [this]
    exact Nat.Coprime.mul_right
      (Nat.Coprime.mul_right (Nat.Coprime.mul_right (c2.pow_right 4) c3) c5) c7

theorem t4_orbit_orders_dvd_card : 53 ∣ t4JCard5 ∧ 420 ∣ t4JCard11 := by
  unfold t4JCard5 t4JCard11; norm_num

/-- Complete `#C_4(F_5) = 5` (4 affine + `∞`). -/
def t4AffinePts5 : List (ZMod 5 × ZMod 5) := [(0, 1), (0, 4), (4, 2), (4, 3)]

theorem t4AffinePts5_complete :
    t4AffinePts5.length = 4 ∧
    ∀ u v : ZMod 5, v ^ 2 = f4Mod 5 u ↔ (u, v) ∈ t4AffinePts5 :=
  ⟨by decide, by decide⟩

theorem t4_known_reduction_5 :
    (64 : ZMod 5) = 4 ∧ (-64 : ZMod 5) = 1 ∧
    ((0 : ZMod 5), (4 : ZMod 5)) ∈ t4AffinePts5 ∧
    ((0 : ZMod 5), (1 : ZMod 5)) ∈ t4AffinePts5 := by decide

/-- Complete `#C_4(F_11) = 14` (13 affine + `∞`). -/
def t4AffinePts11 : List (ZMod 11 × ZMod 11) :=
  [(0, 2), (0, 9), (1, 3), (1, 8), (3, 5), (3, 6), (5, 4),
   (5, 7), (8, 3), (8, 8), (9, 0), (10, 4), (10, 7)]

theorem t4AffinePts11_complete :
    t4AffinePts11.length = 13 ∧
    ∀ u v : ZMod 11, v ^ 2 = f4Mod 11 u ↔ (u, v) ∈ t4AffinePts11 :=
  ⟨by decide, by decide⟩

theorem t4_weierstrass11_iff : ∀ u : ZMod 11, f4Mod 11 u = 0 ↔ u = 9 := by decide
theorem t4_weierstrass11_simple : f4DerivMod 11 9 ≠ 0 := by decide

theorem t4_known_reduction_11 :
    (64 : ZMod 11) = 9 ∧ (-64 : ZMod 11) = 2 ∧
    ((0 : ZMod 11), (9 : ZMod 11)) ∈ t4AffinePts11 ∧
    ((0 : ZMod 11), (2 : ZMod 11)) ∈ t4AffinePts11 ∧
    ((9 : ZMod 11), (0 : ZMod 11)) ∈ t4AffinePts11 := by decide

/-! #### `t = 4` exact PARI/GP Coleman annihilators, mod-`p^6` orthogonality, and `ℤ_[p]` units -/

def t4_L0_5 : ℤ := 4 * 5 + 4 * 5 ^ 2 + 4 * 5 ^ 3 + 5 ^ 5
def t4_L1_5 : ℤ := 4 * 5 + 3 * 5 ^ 2 + 4 * 5 ^ 3 + 2 * 5 ^ 4 + 3 * 5 ^ 5
def t4_L2_5 : ℤ := 5 + 4 * 5 ^ 2 + 3 * 5 ^ 3
def t4_wA0_5 : ℤ := 4 + 5 ^ 2 + 4 * 5 ^ 3 + 4 * 5 ^ 4 + 3 * 5 ^ 5
def t4_wA2_5 : ℤ := 4 + 4 * 5 + 4 * 5 ^ 2 + 5 ^ 4
def t4_wB0_5 : ℤ := 1 + 5 + 2 * 5 ^ 3 + 5 ^ 4 + 5 ^ 5
def t4_wB1_5 : ℤ := 4 + 4 * 5 + 4 * 5 ^ 2 + 5 ^ 4

theorem t4_ortho_5_wA_mod_p6 :
    (5 : ℤ) ^ 6 ∣ t4_wA0_5 * t4_L0_5 + t4_wA2_5 * t4_L2_5 := by
  unfold t4_wA0_5 t4_wA2_5 t4_L0_5 t4_L2_5; norm_num

theorem t4_ortho_5_wB_mod_p6 :
    (5 : ℤ) ^ 6 ∣ t4_wB0_5 * t4_L0_5 + t4_wB1_5 * t4_L1_5 := by
  unfold t4_wB0_5 t4_wB1_5 t4_L0_5 t4_L1_5; norm_num

theorem t4_unit_wA0_5_int : ¬ ((5 : ℤ) ∣ t4_wA0_5) := by unfold t4_wA0_5; norm_num
theorem t4_unit_wA2_5_int : ¬ ((5 : ℤ) ∣ t4_wA2_5) := by unfold t4_wA2_5; norm_num

theorem t4_unit_wA0_5_padic : ¬ ((5 : ℤ_[5]) ∣ (t4_wA0_5 : ℤ_[5])) :=
  not_dvd_p_of_int_not_dvd t4_unit_wA0_5_int

theorem t4_unit_wA2_5_padic : ¬ ((5 : ℤ_[5]) ∣ (t4_wA2_5 : ℤ_[5])) :=
  not_dvd_p_of_int_not_dvd t4_unit_wA2_5_int

theorem t4_unit_wA0_5_of_congr {c₀ : ℤ_[5]}
    (hc : (5 : ℤ_[5]) ∣ c₀ - (t4_wA0_5 : ℤ_[5])) : ¬ ((5 : ℤ_[5]) ∣ c₀) :=
  not_dvd_p_of_congr_int hc t4_unit_wA0_5_int

theorem t4_unit_wA2_5_of_congr {c₂ : ℤ_[5]}
    (hc : (5 : ℤ_[5]) ∣ c₂ - (t4_wA2_5 : ℤ_[5])) : ¬ ((5 : ℤ_[5]) ∣ c₂) :=
  not_dvd_p_of_congr_int hc t4_unit_wA2_5_int

def t4_L0_11 : ℤ := 11 + 5 * 11 ^ 2 + 2 * 11 ^ 3 + 9 * 11 ^ 4 + 3 * 11 ^ 5
def t4_L1_11 : ℤ := 5 * 11 + 4 * 11 ^ 3 + 5 * 11 ^ 4
def t4_L2_11 : ℤ := 6 * 11 + 11 ^ 2 + 10 * 11 ^ 3 + 3 * 11 ^ 4 + 6 * 11 ^ 5
def t4_wA0_11 : ℤ := 5 + 9 * 11 + 7 * 11 ^ 3 + 4 * 11 ^ 4 + 4 * 11 ^ 5
def t4_wA2_11 : ℤ := 1 + 5 * 11 + 2 * 11 ^ 2 + 9 * 11 ^ 3 + 3 * 11 ^ 4 + 3 * 11 ^ 5
def t4_wB0_11 : ℤ := 6 + 10 * 11 + 6 * 11 ^ 2 + 5 * 11 ^ 3 + 10 * 11 ^ 4 + 9 * 11 ^ 5
def t4_wB1_11 : ℤ := 1 + 5 * 11 + 2 * 11 ^ 2 + 9 * 11 ^ 3 + 3 * 11 ^ 4 + 3 * 11 ^ 5

theorem t4_ortho_11_wA_mod_p6 :
    (11 : ℤ) ^ 6 ∣ t4_wA0_11 * t4_L0_11 + t4_wA2_11 * t4_L2_11 := by
  unfold t4_wA0_11 t4_wA2_11 t4_L0_11 t4_L2_11; norm_num

theorem t4_ortho_11_wB_mod_p6 :
    (11 : ℤ) ^ 6 ∣ t4_wB0_11 * t4_L0_11 + t4_wB1_11 * t4_L1_11 := by
  unfold t4_wB0_11 t4_wB1_11 t4_L0_11 t4_L1_11; norm_num

theorem t4_unit_wA0_11_int : ¬ ((11 : ℤ) ∣ t4_wA0_11) := by unfold t4_wA0_11; norm_num
theorem t4_unit_wA2_11_int : ¬ ((11 : ℤ) ∣ t4_wA2_11) := by unfold t4_wA2_11; norm_num
theorem t4_unit_wA_W11_int : ¬ ((11 : ℤ) ∣ t4_wA0_11 + t4_wA2_11 * 81) := by
  unfold t4_wA0_11 t4_wA2_11; norm_num
theorem t4_unit_wB_W11_int : ¬ ((11 : ℤ) ∣ t4_wB0_11 + t4_wB1_11 * 9) := by
  unfold t4_wB0_11 t4_wB1_11; norm_num

theorem t4_unit_wA0_11_padic : ¬ ((11 : ℤ_[11]) ∣ (t4_wA0_11 : ℤ_[11])) :=
  not_dvd_p_of_int_not_dvd t4_unit_wA0_11_int

theorem t4_unit_wA2_11_padic : ¬ ((11 : ℤ_[11]) ∣ (t4_wA2_11 : ℤ_[11])) :=
  not_dvd_p_of_int_not_dvd t4_unit_wA2_11_int

theorem t4_unit_wA_W11_padic :
    ¬ ((11 : ℤ_[11]) ∣ ((t4_wA0_11 + t4_wA2_11 * 81 : ℤ) : ℤ_[11])) :=
  not_dvd_p_of_int_not_dvd t4_unit_wA_W11_int

theorem t4_unit_wB_W11_padic :
    ¬ ((11 : ℤ_[11]) ∣ ((t4_wB0_11 + t4_wB1_11 * 9 : ℤ) : ℤ_[11])) :=
  not_dvd_p_of_int_not_dvd t4_unit_wB_W11_int

theorem t4_unit_wA0_11_of_congr {c₀ : ℤ_[11]}
    (hc : (11 : ℤ_[11]) ∣ c₀ - (t4_wA0_11 : ℤ_[11])) : ¬ ((11 : ℤ_[11]) ∣ c₀) :=
  not_dvd_p_of_congr_int hc t4_unit_wA0_11_int

theorem t4_unit_wA_W11_of_congr {c₀ c₂ uW : ℤ_[11]}
    (hc₀ : (11 : ℤ_[11]) ∣ c₀ - (t4_wA0_11 : ℤ_[11]))
    (hc₂ : (11 : ℤ_[11]) ∣ c₂ - (t4_wA2_11 : ℤ_[11]))
    (huW : (11 : ℤ_[11]) ∣ uW - (9 : ℤ_[11])) :
    ¬ ((11 : ℤ_[11]) ∣ c₀ + c₂ * uW ^ 2) := by
  refine not_dvd_p_of_congr_int (a := t4_wA0_11 + t4_wA2_11 * 81) ?_ t4_unit_wA_W11_int
  have hdecomp :
      c₀ + c₂ * uW ^ 2 - ((t4_wA0_11 + t4_wA2_11 * 81 : ℤ) : ℤ_[11])
      = (c₀ - (t4_wA0_11 : ℤ_[11]))
        + (c₂ - (t4_wA2_11 : ℤ_[11])) * uW ^ 2
        + (t4_wA2_11 : ℤ_[11]) * (uW + 9) * (uW - (9 : ℤ_[11])) := by
    push_cast; ring
  rw [hdecomp]
  exact dvd_add
    (dvd_add hc₀ (dvd_mul_of_dvd_left hc₂ _))
    (dvd_mul_of_dvd_right huW _)

/-! #### `t = 4` minimal obligation structures & end-to-end theorems -/

inductive T4Disk5  | inf | zeroPos | zeroNeg deriving DecidableEq
inductive T4Disk11 | inf | zeroPos | zeroNeg | weierstrass9 deriving DecidableEq

/-- Minimal explicit analytic & global bridge obligations for `t = 4` at `p = 5`
(3 surviving disks from `ord(D_0) = 53` in `#J(F_5) = 106`). -/
structure T4ColemanCertP5 where
  J : Type*
  [instAddCommGroup : AddCommGroup J]
  D0 : J
  L : J →+ (Fin 3 → ℚ_[5])
  finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 1 → ℤ),
    n ≠ 0 ∧ n • x = ∑ i, c i • (fun _ => D0) i
  c₀ : ℤ_[5]
  c₂ : ℤ_[5]
  hc₀_congr : (5 : ℤ_[5]) ∣ c₀ - (t4_wA0_5 : ℤ_[5])
  hc₂_congr : (5 : ℤ_[5]) ∣ c₂ - (t4_wA2_5 : ℤ_[5])
  ann_D0 : (c₀ : ℚ_[5]) * L D0 0 + (c₂ : ℚ_[5]) * L D0 2 = 0
  ajAff : (u v : ℚ) → v ^ 2 = f4Q u → J
  diskAff : (u v : ℚ) → v ^ 2 = f4Q u → T4Disk5
  not_inf_of_affine : ∀ (u v : ℚ) (h : v ^ 2 = f4Q u), diskAff u v h ≠ T4Disk5.inf
  F_pos : ℤ_[5] → ℤ_[5]
  R_pos : ℤ_[5] → ℤ_[5]
  hF_pos_0 : F_pos 0 = 0
  hF_pos_eq : ∀ w : ℤ_[5], F_pos w = c₀ * w + R_pos w
  hR_pos_dvd : ∀ w : ℤ_[5], (5 : ℤ_[5]) * w ∣ R_pos w
  w_pos : (u v : ℚ) → v ^ 2 = f4Q u → ℤ_[5]
  w_pos_zero_of_ann : ∀ (u v : ℚ) (h : v ^ 2 = f4Q u),
    diskAff u v h = T4Disk5.zeroPos →
    (c₀ : ℚ_[5]) * L (ajAff u v h) 0 + (c₂ : ℚ_[5]) * L (ajAff u v h) 2 = 0 →
    F_pos (w_pos u v h) = 0
  u_eq_zero_of_w_pos_zero : ∀ (u v : ℚ) (h : v ^ 2 = f4Q u),
    diskAff u v h = T4Disk5.zeroPos → w_pos u v h = 0 → u = 0
  F_neg : ℤ_[5] → ℤ_[5]
  R_neg : ℤ_[5] → ℤ_[5]
  hF_neg_0 : F_neg 0 = 0
  hF_neg_eq : ∀ w : ℤ_[5], F_neg w = (-c₀) * w + R_neg w
  hR_neg_dvd : ∀ w : ℤ_[5], (5 : ℤ_[5]) * w ∣ R_neg w
  w_neg : (u v : ℚ) → v ^ 2 = f4Q u → ℤ_[5]
  w_neg_zero_of_ann : ∀ (u v : ℚ) (h : v ^ 2 = f4Q u),
    diskAff u v h = T4Disk5.zeroNeg →
    (c₀ : ℚ_[5]) * L (ajAff u v h) 0 + (c₂ : ℚ_[5]) * L (ajAff u v h) 2 = 0 →
    F_neg (w_neg u v h) = 0
  u_eq_zero_of_w_neg_zero : ∀ (u v : ℚ) (h : v ^ 2 = f4Q u),
    diskAff u v h = T4Disk5.zeroNeg → w_neg u v h = 0 → u = 0

attribute [instance] T4ColemanCertP5.instAddCommGroup

theorem C4_affine_u_eq_zero_of_cert_p5 (cert : T4ColemanCertP5)
    (u v : ℚ) (h : v ^ 2 = f4Q u) : u = 0 := by
  let ω : (Fin 3 → ℚ_[5]) →ₗ[ℚ_[5]] ℚ_[5] :=
    { toFun := fun z => (cert.c₀ : ℚ_[5]) * z 0 + (cert.c₂ : ℚ_[5]) * z 2
      map_add' := fun z₁ z₂ => by simp; ring
      map_smul' := fun r z => by simp; ring }
  have hω_all : ∀ x : cert.J, ω (cert.L x) = 0 :=
    annihilates_all_of_finite_index cert.L 1 (fun _ => cert.D0)
      cert.finite_index ω (fun _ => cert.ann_D0)
  have hann : (cert.c₀ : ℚ_[5]) * cert.L (cert.ajAff u v h) 0
      + (cert.c₂ : ℚ_[5]) * cert.L (cert.ajAff u v h) 2 = 0 := hω_all _
  have hc₀_unit := t4_unit_wA0_5_of_congr cert.hc₀_congr
  match hd : cert.diskAff u v h with
  | T4Disk5.inf => exact absurd hd (cert.not_inf_of_affine u v h)
  | T4Disk5.zeroPos =>
    have hw0 := strassmann_unique_zero_at_zero
      cert.hF_pos_0 cert.hF_pos_eq hc₀_unit cert.hR_pos_dvd _
      (cert.w_pos_zero_of_ann u v h hd hann)
    exact cert.u_eq_zero_of_w_pos_zero u v h hd hw0
  | T4Disk5.zeroNeg =>
    have hw0 := strassmann_unique_zero_at_zero
      cert.hF_neg_0 cert.hF_neg_eq (not_dvd_p_neg hc₀_unit) cert.hR_neg_dvd _
      (cert.w_neg_zero_of_ann u v h hd hann)
    exact cert.u_eq_zero_of_w_neg_zero u v h hd hw0

theorem t4_no_pos_goormaghtigh_of_cert_p5 (cert : T4ColemanCertP5)
    {x y : ℕ} (hy : 0 < y) (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 8, y ^ i) : False :=
  no_t4_goormaghtigh_of_C4_affine (C4_affine_u_eq_zero_of_cert_p5 cert) hy h

theorem t4_no_raw_of_cert_p5 (cert : T4ColemanCertP5)
    {x y : ℕ} (hy : 2 ≤ y) (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 8 - 1) : False :=
  no_t4_raw_of_C4_affine (C4_affine_u_eq_zero_of_cert_p5 cert) hy h

/-- Minimal explicit analytic & global bridge obligations for `t = 4` at `p = 11`
(4 surviving disks including Weierstrass `W = (9, 0)`). -/
structure T4ColemanCertP11 where
  J : Type*
  [instAddCommGroup : AddCommGroup J]
  D0 : J
  L : J →+ (Fin 3 → ℚ_[11])
  finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 1 → ℤ),
    n ≠ 0 ∧ n • x = ∑ i, c i • (fun _ => D0) i
  c₀ : ℤ_[11]
  c₂ : ℤ_[11]
  hc₀_congr : (11 : ℤ_[11]) ∣ c₀ - (t4_wA0_11 : ℤ_[11])
  hc₂_congr : (11 : ℤ_[11]) ∣ c₂ - (t4_wA2_11 : ℤ_[11])
  ann_D0 : (c₀ : ℚ_[11]) * L D0 0 + (c₂ : ℚ_[11]) * L D0 2 = 0
  uW : ℤ_[11]
  huW_congr : (11 : ℤ_[11]) ∣ uW - (9 : ℤ_[11])
  ajAff : (u v : ℚ) → v ^ 2 = f4Q u → J
  diskAff : (u v : ℚ) → v ^ 2 = f4Q u → T4Disk11
  not_inf_of_affine : ∀ (u v : ℚ) (h : v ^ 2 = f4Q u), diskAff u v h ≠ T4Disk11.inf
  F_pos : ℤ_[11] → ℤ_[11]
  R_pos : ℤ_[11] → ℤ_[11]
  hF_pos_0 : F_pos 0 = 0
  hF_pos_eq : ∀ w : ℤ_[11], F_pos w = c₀ * w + R_pos w
  hR_pos_dvd : ∀ w : ℤ_[11], (11 : ℤ_[11]) * w ∣ R_pos w
  w_pos : (u v : ℚ) → v ^ 2 = f4Q u → ℤ_[11]
  w_pos_zero_of_ann : ∀ (u v : ℚ) (h : v ^ 2 = f4Q u),
    diskAff u v h = T4Disk11.zeroPos →
    (c₀ : ℚ_[11]) * L (ajAff u v h) 0 + (c₂ : ℚ_[11]) * L (ajAff u v h) 2 = 0 →
    F_pos (w_pos u v h) = 0
  u_eq_zero_of_w_pos_zero : ∀ (u v : ℚ) (h : v ^ 2 = f4Q u),
    diskAff u v h = T4Disk11.zeroPos → w_pos u v h = 0 → u = 0
  F_neg : ℤ_[11] → ℤ_[11]
  R_neg : ℤ_[11] → ℤ_[11]
  hF_neg_0 : F_neg 0 = 0
  hF_neg_eq : ∀ w : ℤ_[11], F_neg w = (-c₀) * w + R_neg w
  hR_neg_dvd : ∀ w : ℤ_[11], (11 : ℤ_[11]) * w ∣ R_neg w
  w_neg : (u v : ℚ) → v ^ 2 = f4Q u → ℤ_[11]
  w_neg_zero_of_ann : ∀ (u v : ℚ) (h : v ^ 2 = f4Q u),
    diskAff u v h = T4Disk11.zeroNeg →
    (c₀ : ℚ_[11]) * L (ajAff u v h) 0 + (c₂ : ℚ_[11]) * L (ajAff u v h) 2 = 0 →
    F_neg (w_neg u v h) = 0
  u_eq_zero_of_w_neg_zero : ∀ (u v : ℚ) (h : v ^ 2 = f4Q u),
    diskAff u v h = T4Disk11.zeroNeg → w_neg u v h = 0 → u = 0
  F_W : ℤ_[11] → ℤ_[11]
  R_W : ℤ_[11] → ℤ_[11]
  hF_W_0 : F_W 0 = 0
  hF_W_eq : ∀ w : ℤ_[11], F_W w = (c₀ + c₂ * uW ^ 2) * w + R_W w
  hR_W_dvd : ∀ w : ℤ_[11], (11 : ℤ_[11]) * w ∣ R_W w
  w_W : (u v : ℚ) → v ^ 2 = f4Q u → ℤ_[11]
  w_W_zero_of_ann : ∀ (u v : ℚ) (h : v ^ 2 = f4Q u),
    diskAff u v h = T4Disk11.weierstrass9 →
    (c₀ : ℚ_[11]) * L (ajAff u v h) 0 + (c₂ : ℚ_[11]) * L (ajAff u v h) 2 = 0 →
    F_W (w_W u v h) = 0
  v_eq_zero_of_w_W_zero : ∀ (u v : ℚ) (h : v ^ 2 = f4Q u),
    diskAff u v h = T4Disk11.weierstrass9 → w_W u v h = 0 → v = 0

attribute [instance] T4ColemanCertP11.instAddCommGroup

theorem C4_affine_u_eq_zero_of_cert_p11 (cert : T4ColemanCertP11)
    (u v : ℚ) (h : v ^ 2 = f4Q u) : u = 0 := by
  let ω : (Fin 3 → ℚ_[11]) →ₗ[ℚ_[11]] ℚ_[11] :=
    { toFun := fun z => (cert.c₀ : ℚ_[11]) * z 0 + (cert.c₂ : ℚ_[11]) * z 2
      map_add' := fun z₁ z₂ => by simp; ring
      map_smul' := fun r z => by simp; ring }
  have hω_all : ∀ x : cert.J, ω (cert.L x) = 0 :=
    annihilates_all_of_finite_index cert.L 1 (fun _ => cert.D0)
      cert.finite_index ω (fun _ => cert.ann_D0)
  have hann : (cert.c₀ : ℚ_[11]) * cert.L (cert.ajAff u v h) 0
      + (cert.c₂ : ℚ_[11]) * cert.L (cert.ajAff u v h) 2 = 0 := hω_all _
  have hc₀_unit := t4_unit_wA0_11_of_congr cert.hc₀_congr
  have hW_unit := t4_unit_wA_W11_of_congr cert.hc₀_congr cert.hc₂_congr cert.huW_congr
  match hd : cert.diskAff u v h with
  | T4Disk11.inf => exact absurd hd (cert.not_inf_of_affine u v h)
  | T4Disk11.zeroPos =>
    have hw0 := strassmann_unique_zero_at_zero
      cert.hF_pos_0 cert.hF_pos_eq hc₀_unit cert.hR_pos_dvd _
      (cert.w_pos_zero_of_ann u v h hd hann)
    exact cert.u_eq_zero_of_w_pos_zero u v h hd hw0
  | T4Disk11.zeroNeg =>
    have hw0 := strassmann_unique_zero_at_zero
      cert.hF_neg_0 cert.hF_neg_eq (not_dvd_p_neg hc₀_unit) cert.hR_neg_dvd _
      (cert.w_neg_zero_of_ann u v h hd hann)
    exact cert.u_eq_zero_of_w_neg_zero u v h hd hw0
  | T4Disk11.weierstrass9 =>
    have hw0 := strassmann_unique_zero_at_zero
      cert.hF_W_0 cert.hF_W_eq hW_unit cert.hR_W_dvd _
      (cert.w_W_zero_of_ann u v h hd hann)
    have hv0 : v = 0 := cert.v_eq_zero_of_w_W_zero u v h hd hw0
    exact absurd (by rw [← h, hv0]; norm_num : f4Q u = 0) (f4Q_ne_zero u)

theorem t4_no_pos_goormaghtigh_of_cert_p11 (cert : T4ColemanCertP11)
    {x y : ℕ} (hy : 0 < y) (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 8, y ^ i) : False :=
  no_t4_goormaghtigh_of_C4_affine (C4_affine_u_eq_zero_of_cert_p11 cert) hy h

/-! ### Section 3: `t = 5` (`C_5 : v^2 = f_5(u)`, genus 4, rank 2, `p = 5`) -/

def f5 (u : ℤ) : ℤ :=
  u ^ 9 + 4 * u ^ 8 + 16 * u ^ 7 + 64 * u ^ 6 + 256 * u ^ 5
    + 1024 * u ^ 4 + 4096 * u ^ 3 + 16384 * u ^ 2 + 65536 * u + 65536

def f5Q (u : ℚ) : ℚ :=
  u ^ 9 + 4 * u ^ 8 + 16 * u ^ 7 + 64 * u ^ 6 + 256 * u ^ 5
    + 1024 * u ^ 4 + 4096 * u ^ 3 + 16384 * u ^ 2 + 65536 * u + 65536

def f5Mod (p : ℕ) (u : ZMod p) : ZMod p :=
  u ^ 9 + 4 * u ^ 8 + 16 * u ^ 7 + 64 * u ^ 6 + 256 * u ^ 5
    + 1024 * u ^ 4 + 4096 * u ^ 3 + 16384 * u ^ 2 + 65536 * u + 65536

/-- Discriminant `disc(f_5) = 2^128 * 16739804569` (from `t5_coleman_pari.log`). -/
def discF5 : ℤ := 2 ^ 128 * 16739804569

/-- Exact change of variables mapping a Goormaghtigh `t = 5` solution `(x, y)` to
`(u, v) = (4 y, 256 (2 x + 1))` on `C_5 : v^2 = f_5(u)`. -/
theorem t5_goormaghtigh_to_C5 {x y : ℤ}
    (h : x ^ 2 + x + 1
      = 1 + y + y ^ 2 + y ^ 3 + y ^ 4 + y ^ 5 + y ^ 6 + y ^ 7 + y ^ 8 + y ^ 9) :
    (256 * (2 * x + 1)) ^ 2 = f5 (4 * y) := by
  unfold f5
  linear_combination 262144 * h

theorem t5_goormaghtigh_to_C5_Q {x y : ℕ}
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 10, y ^ i) :
    ((256 * (2 * (x : ℤ) + 1) : ℤ) : ℚ) ^ 2 = f5Q ((4 * (y : ℤ) : ℤ) : ℚ) := by
  have hz : ((x : ℤ) ^ 2 + (x : ℤ) + 1)
      = 1 + (y : ℤ) + (y : ℤ) ^ 2 + (y : ℤ) ^ 3 + (y : ℤ) ^ 4 + (y : ℤ) ^ 5
        + (y : ℤ) ^ 6 + (y : ℤ) ^ 7 + (y : ℤ) ^ 8 + (y : ℤ) ^ 9 := by
    have : x ^ 2 + x + 1
        = 1 + y + y ^ 2 + y ^ 3 + y ^ 4 + y ^ 5 + y ^ 6 + y ^ 7 + y ^ 8 + y ^ 9 := by
      simpa [Finset.sum_range_succ, add_assoc] using h
    exact_mod_cast this
  have hC5 := t5_goormaghtigh_to_C5 hz
  have hq := congrArg (fun z : ℤ => (z : ℚ)) hC5
  unfold f5 at hq; unfold f5Q
  simpa using hq

theorem known_affine_pts_on_C5 : f5 0 = 256 ^ 2 ∧ f5 0 = (-256) ^ 2 := by
  unfold f5; norm_num

/-- Exact verification that `D_1 = [u^2 + 4 u + 16, 256]` lies on `C_5`:
`f_5(u) - 256^2 = (u^2 + 4 u + 16) * (u^7 + 64 u^4 + 4096 u)`. -/
theorem D1_on_C5 (u : ℤ) :
    f5 u - 256 ^ 2 = (u ^ 2 + 4 * u + 16) * (u ^ 7 + 64 * u ^ 4 + 4096 * u) := by
  unfold f5; ring

theorem no_t5_goormaghtigh_of_C5_affine
    (hC5 : ∀ u v : ℚ, v ^ 2 = f5Q u → u = 0)
    {x y : ℕ} (hy : 0 < y)
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 10, y ^ i) : False := by
  have hu0 : ((4 * (y : ℤ) : ℤ) : ℚ) = 0 := hC5 _ _ (t5_goormaghtigh_to_C5_Q h)
  have hy0 : (y : ℚ) = 0 := by
    have : (4 : ℚ) * (y : ℚ) = 0 := by simpa using hu0
    linarith
  exact (Nat.cast_ne_zero.mpr (Nat.ne_of_gt hy)) hy0

theorem no_t5_raw_of_C5_affine
    (hC5 : ∀ u v : ℚ, v ^ 2 = f5Q u → u = 0)
    {x y : ℕ} (hy : 2 ≤ y)
    (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 10 - 1) : False := by
  have hgeom : (y - 1) * ∑ i ∈ Finset.range 10, y ^ i = y ^ 10 - 1 := by
    have h1 : 1 ≤ y := by omega
    have h110 : 1 ≤ y ^ 10 := Nat.one_le_pow 10 y (by omega)
    have hnat :
        (y - 1) * (1 + y + y ^ 2 + y ^ 3 + y ^ 4 + y ^ 5 + y ^ 6 + y ^ 7 + y ^ 8 + y ^ 9)
        = y ^ 10 - 1 := by
      zify [h1, h110]; ring
    simpa [Finset.sum_range_succ, add_assoc] using hnat
  have hsum : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 10, y ^ i :=
    Nat.eq_of_mul_eq_mul_left (by omega : 0 < y - 1) (h.trans hgeom.symm)
  exact no_t5_goormaghtigh_of_C5_affine hC5 (by omega) hsum

/-- `f_5` has no roots modulo `5`. -/
theorem f5Mod5_ne_zero : ∀ u : ZMod 5, f5Mod 5 u ≠ 0 := by decide

/-- Homogenized `f_5(a, b) ≡ 0 (mod 5)` forces `a ≡ b ≡ 0 (mod 5)`. -/
theorem f5HomMod5_eq_zero :
    ∀ a b : ZMod 5,
      a ^ 9 + 4 * a ^ 8 * b + 16 * a ^ 7 * b ^ 2 + 64 * a ^ 6 * b ^ 3
        + 256 * a ^ 5 * b ^ 4 + 1024 * a ^ 4 * b ^ 5 + 4096 * a ^ 3 * b ^ 6
        + 16384 * a ^ 2 * b ^ 7 + 65536 * a * b ^ 8 + 65536 * b ^ 9 = 0 →
      a = 0 ∧ b = 0 := by decide

/-- **Unconditional**: `f_5(u) ≠ 0` for all `u : ℚ` (no rational Weierstrass points). -/
theorem f5Q_ne_zero (u : ℚ) : f5Q u ≠ 0 := by
  intro hu
  set a : ℤ := u.num
  set b : ℤ := (u.den : ℤ)
  have hbQ_ne : (b : ℚ) ≠ 0 := Int.cast_ne_zero.mpr (Int.natCast_ne_zero.mpr u.den_ne_zero)
  have hu_eq : u = (a : ℚ) / (b : ℚ) := (Rat.num_div_den u).symm
  have hhomQ :
      (a : ℚ) ^ 9 + 4 * (a : ℚ) ^ 8 * (b : ℚ) + 16 * (a : ℚ) ^ 7 * (b : ℚ) ^ 2
        + 64 * (a : ℚ) ^ 6 * (b : ℚ) ^ 3 + 256 * (a : ℚ) ^ 5 * (b : ℚ) ^ 4
        + 1024 * (a : ℚ) ^ 4 * (b : ℚ) ^ 5 + 4096 * (a : ℚ) ^ 3 * (b : ℚ) ^ 6
        + 16384 * (a : ℚ) ^ 2 * (b : ℚ) ^ 7 + 65536 * (a : ℚ) * (b : ℚ) ^ 8
        + 65536 * (b : ℚ) ^ 9 = 0 := by
    rw [hu_eq] at hu; unfold f5Q at hu; field_simp [hbQ_ne] at hu; linarith
  have hhomZ :
      a ^ 9 + 4 * a ^ 8 * b + 16 * a ^ 7 * b ^ 2 + 64 * a ^ 6 * b ^ 3
        + 256 * a ^ 5 * b ^ 4 + 1024 * a ^ 4 * b ^ 5 + 4096 * a ^ 3 * b ^ 6
        + 16384 * a ^ 2 * b ^ 7 + 65536 * a * b ^ 8 + 65536 * b ^ 9 = 0 := by
    exact_mod_cast hhomQ
  have hmod5 :
      (a : ZMod 5) ^ 9 + 4 * (a : ZMod 5) ^ 8 * (b : ZMod 5)
        + 16 * (a : ZMod 5) ^ 7 * (b : ZMod 5) ^ 2 + 64 * (a : ZMod 5) ^ 6 * (b : ZMod 5) ^ 3
        + 256 * (a : ZMod 5) ^ 5 * (b : ZMod 5) ^ 4 + 1024 * (a : ZMod 5) ^ 4 * (b : ZMod 5) ^ 5
        + 4096 * (a : ZMod 5) ^ 3 * (b : ZMod 5) ^ 6 + 16384 * (a : ZMod 5) ^ 2 * (b : ZMod 5) ^ 7
        + 65536 * (a : ZMod 5) * (b : ZMod 5) ^ 8 + 65536 * (b : ZMod 5) ^ 9 = 0 := by
    have := congrArg (fun z : ℤ => (z : ZMod 5)) hhomZ; simpa using this
  obtain ⟨ha5, hb5⟩ := f5HomMod5_eq_zero (a : ZMod 5) (b : ZMod 5) hmod5
  have hd_na : 5 ∣ a.natAbs :=
    Int.natCast_dvd_natCast.mp (by simpa using (ZMod.intCast_zmod_eq_zero_iff_dvd a 5).mp ha5)
  have hd_nb : 5 ∣ u.den :=
    Int.natCast_dvd_natCast.mp ((ZMod.intCast_zmod_eq_zero_iff_dvd b 5).mp hb5)
  have h5gcd : 5 ∣ Nat.gcd a.natAbs u.den := Nat.dvd_gcd hd_na hd_nb
  rw [u.reduced] at h5gcd; norm_num at h5gcd

theorem t5_good_prime_5  : ¬ ((5 : ℤ)  ∣ discF5) := by unfold discF5; norm_num
theorem t5_good_prime_11 : ¬ ((11 : ℤ) ∣ discF5) := by unfold discF5; norm_num

def t5JCard5  : ℕ := 603
def t5JCard11 : ℕ := 8479

theorem t5_torsion_gcd_eq_one : Nat.gcd t5JCard5 t5JCard11 = 1 := by
  unfold t5JCard5 t5JCard11; decide

theorem t5_orbit_orders_dvd_card : 603 ∣ t5JCard5 ∧ 201 ∣ t5JCard5 := by
  unfold t5JCard5; norm_num

/-- Complete `#C_5(F_5) = 5` (4 affine + `∞`, zero Weierstrass points!). -/
def t5AffinePts5 : List (ZMod 5 × ZMod 5) := [(0, 1), (0, 4), (3, 2), (3, 3)]

theorem t5AffinePts5_complete :
    t5AffinePts5.length = 4 ∧
    ∀ u v : ZMod 5, v ^ 2 = f5Mod 5 u ↔ (u, v) ∈ t5AffinePts5 :=
  ⟨by decide, by decide⟩

theorem t5_known_reduction_5 :
    (256 : ZMod 5) = 1 ∧ (-256 : ZMod 5) = 4 ∧
    ((0 : ZMod 5), (1 : ZMod 5)) ∈ t5AffinePts5 ∧
    ((0 : ZMod 5), (4 : ZMod 5)) ∈ t5AffinePts5 ∧
    ((3 : ZMod 5), (2 : ZMod 5)) ∈ t5AffinePts5 ∧
    ((3 : ZMod 5), (3 : ZMod 5)) ∈ t5AffinePts5 := by decide

/-! #### `t = 5` exact `p = 5` Coleman matrix, `2×2` minor, annihilators, and `(3, ±2)` det -/

def t5_L0_0 : ℤ := 4 * 5 + 4 * 5 ^ 2 + 4 * 5 ^ 3
def t5_L0_1 : ℤ := 4 * 5 + 2 * 5 ^ 2
def t5_L0_2 : ℤ := 3 * 5 + 3 * 5 ^ 2 + 4 * 5 ^ 3
def t5_L0_3 : ℤ := 2 * 5 + 4 * 5 ^ 2

def t5_L1_0 : ℤ := 3 * 5 ^ 2 + 4 * 5 ^ 3
def t5_L1_1 : ℤ := 2 * 5 + 2 * 5 ^ 3
def t5_L1_2 : ℤ := 5 + 2 * 5 ^ 2 + 4 * 5 ^ 3
def t5_L1_3 : ℤ := 5 ^ 2 + 2 * 5 ^ 3

def t5_wA0 : ℤ := 1 + 2 * 5 + 5 ^ 2 + 2 * 5 ^ 3
def t5_wA1 : ℤ := 2 + 2 * 5 + 5 ^ 3
def t5_wA2 : ℤ := 1
def t5_wA3 : ℤ := 0

def t5_wB0 : ℤ := 2 + 5 ^ 2 + 4 * 5 ^ 3
def t5_wB1 : ℤ := 4 * 5 + 5 ^ 2 + 4 * 5 ^ 3
def t5_wB2 : ℤ := 0
def t5_wB3 : ℤ := 1

/-- Exact `2×2` minor on columns `(0, 1)` has `v_5 = 2` (proving `rank([L0; L1]) = 2`). -/
theorem t5_minor_v5_eq_2 :
    (5 : ℤ) ^ 2 ∣ (t5_L0_0 * t5_L1_1 - t5_L0_1 * t5_L1_0) ∧
    ¬ ((5 : ℤ) ^ 3 ∣ (t5_L0_0 * t5_L1_1 - t5_L0_1 * t5_L1_0)) := by
  unfold t5_L0_0 t5_L0_1 t5_L1_0 t5_L1_1; norm_num

/-- Exact orthogonality of `wA, wB` against `L0, L1` modulo `5^4`. -/
theorem t5_ortho_wA_L0_mod_5_4 :
    (5 : ℤ) ^ 4 ∣ t5_wA0 * t5_L0_0 + t5_wA1 * t5_L0_1 + t5_wA2 * t5_L0_2 + t5_wA3 * t5_L0_3 := by
  unfold t5_wA0 t5_wA1 t5_wA2 t5_wA3 t5_L0_0 t5_L0_1 t5_L0_2 t5_L0_3; norm_num

theorem t5_ortho_wA_L1_mod_5_4 :
    (5 : ℤ) ^ 4 ∣ t5_wA0 * t5_L1_0 + t5_wA1 * t5_L1_1 + t5_wA2 * t5_L1_2 + t5_wA3 * t5_L1_3 := by
  unfold t5_wA0 t5_wA1 t5_wA2 t5_wA3 t5_L1_0 t5_L1_1 t5_L1_2 t5_L1_3; norm_num

theorem t5_ortho_wB_L0_mod_5_4 :
    (5 : ℤ) ^ 4 ∣ t5_wB0 * t5_L0_0 + t5_wB1 * t5_L0_1 + t5_wB2 * t5_L0_2 + t5_wB3 * t5_L0_3 := by
  unfold t5_wB0 t5_wB1 t5_wB2 t5_wB3 t5_L0_0 t5_L0_1 t5_L0_2 t5_L0_3; norm_num

theorem t5_ortho_wB_L1_mod_5_4 :
    (5 : ℤ) ^ 4 ∣ t5_wB0 * t5_L1_0 + t5_wB1 * t5_L1_1 + t5_wB2 * t5_L1_2 + t5_wB3 * t5_L1_3 := by
  unfold t5_wB0 t5_wB1 t5_wB2 t5_wB3 t5_L1_0 t5_L1_1 t5_L1_2 t5_L1_3; norm_num

/-- Strassmann unit checks for `∞` (`wB3 = 1`) and `(0, ±256)` (`wA0 = 1`). -/
theorem t5_unit_wA0_int : ¬ ((5 : ℤ) ∣ t5_wA0) := by unfold t5_wA0; norm_num
theorem t5_unit_wB3_int : ¬ ((5 : ℤ) ∣ t5_wB3) := by unfold t5_wB3; norm_num

theorem t5_unit_wA0_padic : ¬ ((5 : ℤ_[5]) ∣ (t5_wA0 : ℤ_[5])) :=
  not_dvd_p_of_int_not_dvd t5_unit_wA0_int

theorem t5_unit_wB3_padic : ¬ ((5 : ℤ_[5]) ∣ (t5_wB3 : ℤ_[5])) :=
  not_dvd_p_of_int_not_dvd t5_unit_wB3_int

theorem t5_unit_wA0_of_congr {c : ℤ_[5]}
    (hc : (5 : ℤ_[5]) ∣ c - (t5_wA0 : ℤ_[5])) : ¬ ((5 : ℤ_[5]) ∣ c) :=
  not_dvd_p_of_congr_int hc t5_unit_wA0_int

/-- Exact `(3, ±2)` 2-differential Strassmann data (verified against `t5_coleman_pari.gp`). -/
def t5_a0_disk3 : ℤ := 1                          -- IA = 5 * (1 + O(5^3))
def t5_b0_disk3 : ℤ := 2 + 4 * 5 ^ 2              -- IB = 5 * (2 + 4*5^2 + O(5^3))
def t5_dA_disk3 : ℤ := 1 + 5 + 3 * 5 ^ 2          -- dA = 1 + 5 + 3*5^2 + O(5^4)
def t5_dB_disk3 : ℤ := 4 + 2 * 5 + 2 * 5 ^ 2 + 2 * 5 ^ 3 -- dB mod 5^4

theorem t5_det_disk3_int :
    ¬ ((5 : ℤ) ∣ t5_a0_disk3 * t5_dB_disk3 - t5_b0_disk3 * t5_dA_disk3) := by
  unfold t5_a0_disk3 t5_b0_disk3 t5_dA_disk3 t5_dB_disk3; norm_num

theorem t5_det_disk3_v5_eq_1 :
    (5 : ℤ) ∣ (5 * t5_a0_disk3 * t5_dB_disk3 - 5 * t5_b0_disk3 * t5_dA_disk3) ∧
    ¬ ((5 : ℤ) ^ 2 ∣ (5 * t5_a0_disk3 * t5_dB_disk3 - 5 * t5_b0_disk3 * t5_dA_disk3)) := by
  unfold t5_a0_disk3 t5_b0_disk3 t5_dA_disk3 t5_dB_disk3; norm_num

theorem t5_det_disk3_padic :
    ¬ ((5 : ℤ_[5]) ∣
      ((t5_a0_disk3 * t5_dB_disk3 - t5_b0_disk3 * t5_dA_disk3 : ℤ) : ℤ_[5])) :=
  not_dvd_p_of_int_not_dvd t5_det_disk3_int

/-- Any true `ℤ_[5]` expansions on `(3, ±2)` congruent mod `5` to the verified
PARI/GP coefficients satisfy the exact Strassmann determinant hypothesis. -/
theorem t5_det_disk3_of_congr {a₀ b₀ dA dB : ℤ_[5]}
    (ha : (5 : ℤ_[5]) ∣ a₀ - (t5_a0_disk3 : ℤ_[5]))
    (hb : (5 : ℤ_[5]) ∣ b₀ - (t5_b0_disk3 : ℤ_[5]))
    (hdA : (5 : ℤ_[5]) ∣ dA - (t5_dA_disk3 : ℤ_[5]))
    (hdB : (5 : ℤ_[5]) ∣ dB - (t5_dB_disk3 : ℤ_[5])) :
    ¬ ((5 : ℤ_[5]) ∣ a₀ * dB - b₀ * dA) :=
  not_dvd_p_det_of_congr ha hb hdA hdB t5_det_disk3_int

/-! #### `t = 5` minimal obligation structure & end-to-end theorems -/

/-- All 5 residue disks of `C_5(F_5)` (from `t5AffinePts5_complete`, zero Weierstrass points!). -/
inductive T5Disk5
  | inf
  | zeroPos   -- (0, 1) ≡ (0, 256) mod 5
  | zeroNeg   -- (0, 4) ≡ (0, -256) mod 5
  | threePos  -- (3, 2) mod 5 (closed by 2-differential Strassmann det)
  | threeNeg  -- (3, 3) ≡ (3, -2) mod 5 (closed by involution symmetry)
  deriving DecidableEq

/-- Minimal explicit analytic & global bridge obligations for `t = 5` (genus 4, rank 2)
at `p = 5`. Covers all 5 residue disks of `C_5(F_5)`. -/
structure T5ColemanCertP5 where
  J : Type*
  [instAddCommGroup : AddCommGroup J]
  D0 : J
  D1 : J
  L : J →+ (Fin 4 → ℚ_[5])
  /-- Rank `≤ 2` (from `t5_selmer`) + `ℤ`-independence of `(D0, D1)` (from `t5_minor_v5_eq_2`):
      `ℤ · D0 + ℤ · D1` has finite index in `J_5(ℚ)`. -/
  finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 2 → ℤ),
    n ≠ 0 ∧ n • x = ∑ i, c i • (Fin.cases D0 (fun _ => D1) i)
  /-- Exact `ℤ_[5]` annihilator basis `wA, wB` of `ker([L(D0); L(D1)])`. -/
  wA : Fin 4 → ℤ_[5]
  wB : Fin 4 → ℤ_[5]
  hwA0_congr : (5 : ℤ_[5]) ∣ wA 0 - (t5_wA0 : ℤ_[5])
  annA_D0 : ∑ i : Fin 4, (wA i : ℚ_[5]) * L D0 i = 0
  annA_D1 : ∑ i : Fin 4, (wA i : ℚ_[5]) * L D1 i = 0
  annB_D0 : ∑ i : Fin 4, (wB i : ℚ_[5]) * L D0 i = 0
  annB_D1 : ∑ i : Fin 4, (wB i : ℚ_[5]) * L D1 i = 0
  /-- Abel–Jacobi map and complete `C_5(F_5)` residue-disk assignment. -/
  ajAff : (u v : ℚ) → v ^ 2 = f5Q u → J
  diskAff : (u v : ℚ) → v ^ 2 = f5Q u → T5Disk5
  not_inf_of_affine : ∀ (u v : ℚ) (h : v ^ 2 = f5Q u), diskAff u v h ≠ T5Disk5.inf
  /-- Disk `(0, +256)` closed via `wA` (`5 ∤ wA 0`). -/
  F_pos : ℤ_[5] → ℤ_[5]
  R_pos : ℤ_[5] → ℤ_[5]
  hF_pos_0 : F_pos 0 = 0
  hF_pos_eq : ∀ w : ℤ_[5], F_pos w = wA 0 * w + R_pos w
  hR_pos_dvd : ∀ w : ℤ_[5], (5 : ℤ_[5]) * w ∣ R_pos w
  w_pos : (u v : ℚ) → v ^ 2 = f5Q u → ℤ_[5]
  w_pos_zero_of_ann : ∀ (u v : ℚ) (h : v ^ 2 = f5Q u),
    diskAff u v h = T5Disk5.zeroPos →
    (∑ i : Fin 4, (wA i : ℚ_[5]) * L (ajAff u v h) i = 0) →
    F_pos (w_pos u v h) = 0
  u_eq_zero_of_w_pos_zero : ∀ (u v : ℚ) (h : v ^ 2 = f5Q u),
    diskAff u v h = T5Disk5.zeroPos → w_pos u v h = 0 → u = 0
  /-- Conjugate disk `(0, -256)` closed via `wA` (`5 ∤ -wA 0`). -/
  F_neg : ℤ_[5] → ℤ_[5]
  R_neg : ℤ_[5] → ℤ_[5]
  hF_neg_0 : F_neg 0 = 0
  hF_neg_eq : ∀ w : ℤ_[5], F_neg w = (-wA 0) * w + R_neg w
  hR_neg_dvd : ∀ w : ℤ_[5], (5 : ℤ_[5]) * w ∣ R_neg w
  w_neg : (u v : ℚ) → v ^ 2 = f5Q u → ℤ_[5]
  w_neg_zero_of_ann : ∀ (u v : ℚ) (h : v ^ 2 = f5Q u),
    diskAff u v h = T5Disk5.zeroNeg →
    (∑ i : Fin 4, (wA i : ℚ_[5]) * L (ajAff u v h) i = 0) →
    F_neg (w_neg u v h) = 0
  u_eq_zero_of_w_neg_zero : ∀ (u v : ℚ) (h : v ^ 2 = f5Q u),
    diskAff u v h = T5Disk5.zeroNeg → w_neg u v h = 0 → u = 0
  /-- Non-known disk pair `(3, ±2)` closed simultaneously by `wA, wB` via 2-differential
      Strassmann determinant check (`v_5(det) = 1`, `a₀*dB - b₀*dA ≡ 2 mod 5`). -/
  a0_3 : ℤ_[5]
  b0_3 : ℤ_[5]
  dA_3 : ℤ_[5]
  dB_3 : ℤ_[5]
  ha0_congr : (5 : ℤ_[5]) ∣ a0_3 - (t5_a0_disk3 : ℤ_[5])
  hb0_congr : (5 : ℤ_[5]) ∣ b0_3 - (t5_b0_disk3 : ℤ_[5])
  hdA_congr : (5 : ℤ_[5]) ∣ dA_3 - (t5_dA_disk3 : ℤ_[5])
  hdB_congr : (5 : ℤ_[5]) ∣ dB_3 - (t5_dB_disk3 : ℤ_[5])
  FA_3p : ℤ_[5] → ℤ_[5]
  FB_3p : ℤ_[5] → ℤ_[5]
  RA_3p : ℤ_[5] → ℤ_[5]
  RB_3p : ℤ_[5] → ℤ_[5]
  hFA_3p : ∀ w, FA_3p w = (5 : ℤ_[5]) * a0_3 + (5 : ℤ_[5]) * dA_3 * w + (5 : ℤ_[5]) ^ 2 * RA_3p w
  hFB_3p : ∀ w, FB_3p w = (5 : ℤ_[5]) * b0_3 + (5 : ℤ_[5]) * dB_3 * w + (5 : ℤ_[5]) ^ 2 * RB_3p w
  FA_3n : ℤ_[5] → ℤ_[5]
  FB_3n : ℤ_[5] → ℤ_[5]
  RA_3n : ℤ_[5] → ℤ_[5]
  RB_3n : ℤ_[5] → ℤ_[5]
  hFA_3n : ∀ w, FA_3n w = (5 : ℤ_[5]) * (-a0_3) + (5 : ℤ_[5]) * dA_3 * w + (5 : ℤ_[5]) ^ 2 * RA_3n w
  hFB_3n : ∀ w, FB_3n w = (5 : ℤ_[5]) * (-b0_3) + (5 : ℤ_[5]) * dB_3 * w + (5 : ℤ_[5]) ^ 2 * RB_3n w
  w_3 : (u v : ℚ) → v ^ 2 = f5Q u → ℤ_[5]
  w_3p_zero_of_ann : ∀ (u v : ℚ) (h : v ^ 2 = f5Q u),
    diskAff u v h = T5Disk5.threePos →
    (∑ i : Fin 4, (wA i : ℚ_[5]) * L (ajAff u v h) i = 0) →
    (∑ i : Fin 4, (wB i : ℚ_[5]) * L (ajAff u v h) i = 0) →
    FA_3p (w_3 u v h) = 0 ∧ FB_3p (w_3 u v h) = 0
  w_3n_zero_of_ann : ∀ (u v : ℚ) (h : v ^ 2 = f5Q u),
    diskAff u v h = T5Disk5.threeNeg →
    (∑ i : Fin 4, (wA i : ℚ_[5]) * L (ajAff u v h) i = 0) →
    (∑ i : Fin 4, (wB i : ℚ_[5]) * L (ajAff u v h) i = 0) →
    FA_3n (w_3 u v h) = 0 ∧ FB_3n (w_3 u v h) = 0

attribute [instance] T5ColemanCertP5.instAddCommGroup

/-- **End-to-end `t = 5` theorem (`p = 5`, genus 4, rank 2)**: every affine rational
point on `C_5` satisfies `u = 0` (hence `v = ±256`). -/
theorem C5_affine_u_eq_zero_of_cert_p5 (cert : T5ColemanCertP5)
    (u v : ℚ) (h : v ^ 2 = f5Q u) : u = 0 := by
  let ωA : (Fin 4 → ℚ_[5]) →ₗ[ℚ_[5]] ℚ_[5] :=
    { toFun := fun z => ∑ i : Fin 4, (cert.wA i : ℚ_[5]) * z i
      map_add' := fun z₁ z₂ => by simp [mul_add, Finset.sum_add_distrib]
      map_smul' := fun r z => by
        simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
        refine Finset.sum_congr rfl fun i _ => by ring }
  let ωB : (Fin 4 → ℚ_[5]) →ₗ[ℚ_[5]] ℚ_[5] :=
    { toFun := fun z => ∑ i : Fin 4, (cert.wB i : ℚ_[5]) * z i
      map_add' := fun z₁ z₂ => by simp [mul_add, Finset.sum_add_distrib]
      map_smul' := fun r z => by
        simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
        refine Finset.sum_congr rfl fun i _ => by ring }
  let D : Fin 2 → cert.J := Fin.cases cert.D0 (fun _ => cert.D1)
  have hωA_gen : ∀ i : Fin 2, ωA (cert.L (D i)) = 0 := by
    intro i; fin_cases i
    · exact cert.annA_D0
    · exact cert.annA_D1
  have hωB_gen : ∀ i : Fin 2, ωB (cert.L (D i)) = 0 := by
    intro i; fin_cases i
    · exact cert.annB_D0
    · exact cert.annB_D1
  have hfin : ∀ x : cert.J, ∃ (n : ℕ) (c : Fin 2 → ℤ),
      n ≠ 0 ∧ n • x = ∑ i, c i • D i := cert.finite_index
  have hpair :=
    annihilates_pair_all_of_finite_index (p := 5) (V := Fin 4 → ℚ_[5])
      cert.L 2 D hfin ωA ωB hωA_gen hωB_gen (cert.ajAff u v h)
  have hA : ∑ i : Fin 4, (cert.wA i : ℚ_[5]) * cert.L (cert.ajAff u v h) i = 0 := hpair.1
  have hB : ∑ i : Fin 4, (cert.wB i : ℚ_[5]) * cert.L (cert.ajAff u v h) i = 0 := hpair.2
  have hwA0_unit := t5_unit_wA0_of_congr cert.hwA0_congr
  have hdet_unit :=
    t5_det_disk3_of_congr cert.ha0_congr cert.hb0_congr cert.hdA_congr cert.hdB_congr
  match hd : cert.diskAff u v h with
  | T5Disk5.inf => exact absurd hd (cert.not_inf_of_affine u v h)
  | T5Disk5.zeroPos =>
    have hw0 := strassmann_unique_zero_at_zero
      cert.hF_pos_0 cert.hF_pos_eq hwA0_unit cert.hR_pos_dvd _
      (cert.w_pos_zero_of_ann u v h hd hA)
    exact cert.u_eq_zero_of_w_pos_zero u v h hd hw0
  | T5Disk5.zeroNeg =>
    have hw0 := strassmann_unique_zero_at_zero
      cert.hF_neg_0 cert.hF_neg_eq (not_dvd_p_neg hwA0_unit) cert.hR_neg_dvd _
      (cert.w_neg_zero_of_ann u v h hd hA)
    exact cert.u_eq_zero_of_w_neg_zero u v h hd hw0
  | T5Disk5.threePos =>
    exact absurd (cert.w_3p_zero_of_ann u v h hd hA hB)
      (strassmann_two_diff_no_common_zero cert.hFA_3p cert.hFB_3p hdet_unit _)
  | T5Disk5.threeNeg =>
    exact absurd (cert.w_3n_zero_of_ann u v h hd hA hB)
      (strassmann_involution_symmetric cert.hFA_3n cert.hFB_3n hdet_unit _)

theorem t5_no_pos_goormaghtigh_of_cert_p5 (cert : T5ColemanCertP5)
    {x y : ℕ} (hy : 0 < y) (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 10, y ^ i) : False :=
  no_t5_goormaghtigh_of_C5_affine (C5_affine_u_eq_zero_of_cert_p5 cert) hy h

theorem t5_no_raw_of_cert_p5 (cert : T5ColemanCertP5)
    {x y : ℕ} (hy : 2 ≤ y) (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 10 - 1) : False :=
  no_t5_raw_of_C5_affine (C5_affine_u_eq_zero_of_cert_p5 cert) hy h

/-! ### Section 4: Axiom audit -/

#print axioms strassmann_unique_zero_at_zero
#print axioms strassmann_two_diff_no_common_zero
#print axioms strassmann_involution_symmetric
#print axioms annihilates_all_of_finite_index
#print axioms annihilates_pair_all_of_finite_index
#print axioms linearIndependent_int_of_linearIndependent_map
#print axioms pair_linearIndependent_of_minor_ne_zero
#print axioms power_series_eval_tail_bound
#print axioms t4_goormaghtigh_to_C4
#print axioms no_t4_goormaghtigh_of_C4_affine
#print axioms no_t4_raw_of_C4_affine
#print axioms f4Q_ne_zero
#print axioms t4_torsion_gcd_eq_one
#print axioms t4_sat_implies_coprime_p5_p11
#print axioms t4AffinePts5_complete
#print axioms t4AffinePts11_complete
#print axioms t4_ortho_5_wA_mod_p6
#print axioms t4_ortho_5_wB_mod_p6
#print axioms t4_ortho_11_wA_mod_p6
#print axioms t4_ortho_11_wB_mod_p6
#print axioms t4_unit_wA0_5_padic
#print axioms t4_unit_wA2_5_padic
#print axioms t4_unit_wA_W11_padic
#print axioms t4_unit_wA_W11_of_congr
#print axioms C4_affine_u_eq_zero_of_cert_p5
#print axioms t4_no_pos_goormaghtigh_of_cert_p5
#print axioms t4_no_raw_of_cert_p5
#print axioms C4_affine_u_eq_zero_of_cert_p11
#print axioms t4_no_pos_goormaghtigh_of_cert_p11
#print axioms t5_goormaghtigh_to_C5
#print axioms D1_on_C5
#print axioms no_t5_goormaghtigh_of_C5_affine
#print axioms no_t5_raw_of_C5_affine
#print axioms f5Q_ne_zero
#print axioms t5_torsion_gcd_eq_one
#print axioms t5AffinePts5_complete
#print axioms t5_minor_v5_eq_2
#print axioms t5_ortho_wA_L0_mod_5_4
#print axioms t5_ortho_wA_L1_mod_5_4
#print axioms t5_ortho_wB_L0_mod_5_4
#print axioms t5_ortho_wB_L1_mod_5_4
#print axioms t5_unit_wA0_padic
#print axioms t5_unit_wB3_padic
#print axioms t5_det_disk3_v5_eq_1
#print axioms t5_det_disk3_padic
#print axioms t5_det_disk3_of_congr
#print axioms C5_affine_u_eq_zero_of_cert_p5
#print axioms t5_no_pos_goormaghtigh_of_cert_p5
#print axioms t5_no_raw_of_cert_p5

end Wall2T4T5ColemanCert
