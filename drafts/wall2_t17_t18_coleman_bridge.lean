/-
  Standalone Mathlib-only concrete Coleman / residue-disk / power-series bridge
  for `t = 17` (`GRH=1`) and `t = 18` (`GRH=1`), extending the architecture of
  `drafts/wall2_t12_t14_coleman_bridge.lean` and importing nothing outside Mathlib.

  Namespace: `Wall2T17T18ColemanBridge`.
  Zero `drafts.*` imports, zero `OAI` imports, zero `sorry`, zero `sorryAx`,
  zero `native_decide`, zero errors, zero warnings, strictly standard axioms
  (`propext`, `Classical.choice`, `Quot.sound`).

  **HONESTY NOTE (GRH=1 for BOTH curves)**:
  - `t = 17` (`C_17`, genus 16, rank 5, `p = 11`, **`GRH=1`**):
    `t17_selmer` has `certify=0`; NO `GRH=0` class-group closure exists yet.
  - `t = 18` (`C_18`, genus 17, rank 11, `p = 11`, **`GRH=1`**):
    `t18_selmer` has `certify=0`; NO `GRH=0` class-group closure exists yet.

  What is discharged unconditionally in Lean 4:
  1. Universal odd-prime binomial identity `(1 + X) * invSqrtSeries ^ 2 = 1` in
     `PowerSeries ℤ_[p]` and universal Goormaghtigh curve expansion
     `fSeriesG p t * (sPosG p hp2 t) ^ 2 = 4 ^ (2 * t - 2)` for ALL `t ≥ 1` and odd `p`,
     giving explicit `ℤ_[p]` differential expansions `omegaPosG` / `omegaNegG`.
  2. Universal `p`-adic residue-disk dichotomy (`disk_dichotomy_of_norm_sub_sq_lt_one`,
     `geomCurveQ_disk_dichotomy_of_zmod`), Weierstrass norm drop
     (`geomCurveQ_weierstrass_norm_v_of_zmod`), `𝔽_p`-reduction via `PadicInt.toZMod`,
     uniformizer `uniformizerP p u0 u = (u - u0) / p : ℤ_[p]` with
     `u_eq_u0_of_uniformizerP_zero`, universal `tinyIntegral` core for all `p ≥ 5` with
     constructive `F_tiny` / `R_tiny` / `R_tiny_divP` / `F_shift`, and universal
     `fCurveQ_ne_zero` + Goormaghtigh reduction helpers for all `g ≥ 1`.
  3. Fast general congruence-lifting of scaled minor determinants via `RingHom.map_det`
     and `PadicInt.toZMod` (strictly zero `r!` expansion — crucial for `11×11`!),
     yielding `v_p(det) = r` and `LinearIndependent ℤ D`.
  4. Concrete per-curve bridges:
     - `t = 17` (`C_17`, genus 16, rank 5, **`GRH=1`**, `p = 11`, prec `4` matrix,
       all 10 affine residue disks of `C_17(𝔽_11)` closed):
       concrete `ℤ_[11]` witnesses `t17_w1_witness`, `t17_w2_witness`, `t17_w3_witness`,
       `t17_w11_witness`, unconditional units, mod-`11^4` orthogonality (all 20 dot
       products), fast `5×5` LU minor lift via `t17_Emat * t17_L1piv = t17_Umat`
       (`v_11 = 5` + `LinearIndependent ℤ D`), unconditional `𝔽_11` reduction
       `u ∈ {0, 1, 4, 9, 10}`, all 10 affine disk dichotomies, uniformizers, exact
       single/2-diff Strassmann lifts, `T17MinimalAGInterfaceP11 → T17ColemanCertP11`,
       and end-to-end `t17_p11_no_pos_goormaghtigh_of_minimal_ag` /
       `t17_p11_no_raw_of_minimal_ag`.
     - `t = 18` (`C_18`, genus 17, rank 11, **`GRH=1`**, `p = 11`, prec `4` matrix,
       all 14 affine residue disks of `C_18(𝔽_11)` closed):
       concrete `ℤ_[11]` witnesses `t18_w1_witness`, `t18_w2_witness`, `t18_w4_witness`,
       `t18_w5_witness`, `t18_w6_witness`, unconditional units, mod-`11^4` orthogonality
       (all 55 dot products), fast `11×11` LU minor lift via
       `t18_Emat * t18_L1piv = t18_Umat` (`v_11 = 11` + `LinearIndependent ℤ D`, strictly
       zero `11!` expansion), unconditional `𝔽_11` reduction
       `u ∈ {0, 1, 2, 3, 4, 5, 9}`, all 14 affine disk dichotomies, uniformizers, exact
       single/2-diff Strassmann lifts, `T18MinimalAGInterfaceP11 → T18ColemanCertP11`,
       and end-to-end `t18_p11_no_pos_goormaghtigh_of_minimal_ag` /
       `t18_p11_no_raw_of_minimal_ag`.
-/

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Analysis.Normed.Group.Ultra
import Mathlib.Analysis.SpecificLimits.Normed
import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.LinearAlgebra.LinearIndependent.Defs
import Mathlib.LinearAlgebra.Matrix.Block
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import Mathlib.NumberTheory.Padics.PadicIntegers
import Mathlib.NumberTheory.Padics.PadicVal.Basic
import Mathlib.NumberTheory.Padics.RingHoms
import Mathlib.RingTheory.PowerSeries.Basic
import Mathlib.RingTheory.PowerSeries.Derivative
import Mathlib.RingTheory.PowerSeries.Substitution
import Mathlib.Topology.Algebra.InfiniteSum.Nonarchimedean
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

namespace Wall2T17T18ColemanBridge

open scoped BigOperators
open Filter

instance instFactPrime11 : Fact (Nat.Prime 11) := ⟨by decide⟩

/-! ### Section 1: Universal `p`-adic, disk-dichotomy, uniformizer, Strassmann, and matrix helpers -/

theorem prime_cast_ne_zero (p : ℕ) [hp : Fact p.Prime] : (p : ℤ_[p]) ≠ 0 := by
  intro h
  have hq : (p : ℚ_[p]) = 0 := by
    have := congrArg (fun x : ℤ_[p] => (x : ℚ_[p])) h
    simpa using this
  exact Nat.cast_ne_zero.mpr hp.out.ne_zero hq

theorem prime_q_ne_zero (p : ℕ) [hp : Fact p.Prime] : (p : ℚ_[p]) ≠ 0 :=
  Nat.cast_ne_zero.mpr hp.out.ne_zero

theorem not_dvd_p_neg {p : ℕ} [Fact p.Prime] {x : ℤ_[p]}
    (hx : ¬ ((p : ℤ_[p]) ∣ x)) : ¬ ((p : ℤ_[p]) ∣ -x) := by
  intro h
  exact hx (by simpa using dvd_neg.mp h)

theorem not_dvd_p_of_int_not_dvd {p : ℕ} [Fact p.Prime] {a : ℤ}
    (ha : ¬ ((p : ℤ) ∣ a)) : ¬ ((p : ℤ_[p]) ∣ (a : ℤ_[p])) := by
  intro h
  rw [← PadicInt.norm_lt_one_iff_dvd, PadicInt.norm_int_lt_one_iff_dvd] at h
  exact ha h

theorem not_dvd_p_of_congr_int {p : ℕ} [Fact p.Prime] {x : ℤ_[p]} {a : ℤ}
    (hcongr : (p : ℤ_[p]) ∣ x - (a : ℤ_[p]))
    (ha : ¬ ((p : ℤ) ∣ a)) : ¬ ((p : ℤ_[p]) ∣ x) := by
  intro hx
  apply not_dvd_p_of_int_not_dvd (p := p) ha
  have hsub : (p : ℤ_[p]) ∣ x - (x - (a : ℤ_[p])) := dvd_sub hx hcongr
  simpa using hsub

theorem not_dvd_pow_of_int_not_dvd {p : ℕ} [Fact p.Prime] :
    ∀ (k : ℕ) (a : ℤ), ¬ ((p : ℤ) ^ k ∣ a) → ¬ ((p : ℤ_[p]) ^ k ∣ (a : ℤ_[p]))
  | 0, a, ha => by simp at ha
  | 1, a, ha => by simpa using not_dvd_p_of_int_not_dvd (p := p) (by simpa using ha)
  | k + 1, a, ha => by
    intro h
    by_cases hp : (p : ℤ) ∣ a
    · obtain ⟨b, rfl⟩ := hp
      have hb : ¬ ((p : ℤ) ^ k ∣ b) := fun hbk =>
        ha (by rw [pow_succ']; exact mul_dvd_mul_left _ hbk)
      have hbp : (p : ℤ_[p]) ^ k ∣ (b : ℤ_[p]) := by
        obtain ⟨q, hq⟩ := h
        refine ⟨q, mul_left_cancel₀ (prime_cast_ne_zero p) ?_⟩
        rw [pow_succ'] at hq
        push_cast at hq
        linear_combination hq
      exact not_dvd_pow_of_int_not_dvd k b hb hbp
    · refine not_dvd_p_of_int_not_dvd (p := p) hp ?_
      exact dvd_trans (dvd_pow_self (p : ℤ_[p]) (Nat.succ_ne_zero k)) h

theorem not_dvd_pow_of_congr_int {p k : ℕ} [Fact p.Prime] {x : ℤ_[p]} {a : ℤ}
    (hcongr : (p : ℤ_[p]) ^ k ∣ x - (a : ℤ_[p]))
    (ha : ¬ ((p : ℤ) ^ k ∣ a)) : ¬ ((p : ℤ_[p]) ^ k ∣ x) := by
  intro hx
  apply not_dvd_pow_of_int_not_dvd k a ha
  have hsub : (p : ℤ_[p]) ^ k ∣ x - (x - (a : ℤ_[p])) := dvd_sub hx hcongr
  simpa using hsub

theorem isUnit_natCast_of_not_dvd {p m : ℕ} [Fact p.Prime] (hm : ¬ p ∣ m) :
    IsUnit (m : ℤ_[p]) := by
  by_contra h
  rw [PadicInt.not_isUnit_iff] at h
  have h' : ‖((m : ℤ) : ℤ_[p])‖ < 1 := by simpa using h
  rw [PadicInt.norm_int_lt_one_iff_dvd] at h'
  exact hm (Int.natCast_dvd_natCast.mp h')

theorem norm_eq_one_of_not_dvd_p {p : ℕ} [Fact p.Prime] {x : ℤ_[p]}
    (hx : ¬ ((p : ℤ_[p]) ∣ x)) : ‖x‖ = 1 := by
  apply le_antisymm (PadicInt.norm_le_one x)
  by_contra hlt
  push Not at hlt
  exact hx ((PadicInt.norm_lt_one_iff_dvd x).mp hlt)

theorem norm_int_cast_eq_one_of_not_dvd {p : ℕ} [Fact p.Prime] {a : ℤ}
    (ha : ¬ ((p : ℤ) ∣ a)) : ‖(a : ℚ_[p])‖ = 1 := by
  have h1 : ‖(a : ℤ_[p])‖ = 1 :=
    norm_eq_one_of_not_dvd_p (not_dvd_p_of_int_not_dvd ha)
  rw [PadicInt.norm_def] at h1
  exact_mod_cast h1

theorem norm_nat_cast_le_one {p : ℕ} [Fact p.Prime] (n : ℕ) : ‖(n : ℚ_[p])‖ ≤ 1 := by
  have := PadicInt.norm_le_one (n : ℤ_[p])
  simpa [PadicInt.norm_def] using this

theorem norm_pow_p {p : ℕ} [Fact p.Prime] (n : ℕ) :
    ‖(p : ℚ_[p]) ^ n‖ = ((p : ℝ)⁻¹) ^ n := by
  rw [norm_pow, Padic.norm_p]

theorem inv_p_pow_le {p m n : ℕ} [hp : Fact p.Prime] (hmn : m ≤ n) :
    ((p : ℝ)⁻¹) ^ n ≤ ((p : ℝ)⁻¹) ^ m := by
  have hp1 : (1 : ℝ) ≤ (p : ℝ) := by exact_mod_cast hp.out.one_lt.le
  have hp0 : (0 : ℝ) < (p : ℝ) := by exact_mod_cast hp.out.pos
  exact pow_le_pow_of_le_one (inv_nonneg.mpr hp0.le) (inv_le_one_of_one_le₀ hp1) hmn

theorem norm_le_of_padicInt_dvd {p : ℕ} [Fact p.Prime] {a t : ℤ_[p]} (h : a ∣ t) :
    ‖(t : ℚ_[p])‖ ≤ ‖(a : ℚ_[p])‖ := by
  obtain ⟨q, rfl⟩ := h
  change ‖(a : ℚ_[p]) * (q : ℚ_[p])‖ ≤ ‖(a : ℚ_[p])‖
  rw [norm_mul]
  calc ‖(a : ℚ_[p])‖ * ‖(q : ℚ_[p])‖
      ≤ ‖(a : ℚ_[p])‖ * 1 := by
        refine mul_le_mul_of_nonneg_left ?_ (norm_nonneg _)
        rw [← PadicInt.norm_def]
        exact PadicInt.norm_le_one q
    _ = ‖(a : ℚ_[p])‖ := mul_one _

theorem exists_padicInt_dvd_of_norm_le {p : ℕ} [Fact p.Prime] {a : ℤ_[p]} {x : ℚ_[p]}
    (hx : ‖x‖ ≤ ‖(a : ℚ_[p])‖) :
    ∃ t : ℤ_[p], (t : ℚ_[p]) = x ∧ a ∣ t := by
  by_cases ha : a = 0
  · subst ha
    have hx0 : ‖x‖ ≤ 0 := by simpa using hx
    have hxz : x = 0 := norm_le_zero_iff.mp hx0
    subst hxz
    exact ⟨0, rfl, dvd_zero 0⟩
  · have haq : (a : ℚ_[p]) ≠ 0 := PadicInt.coe_ne_zero.mpr ha
    have han_pos : 0 < ‖(a : ℚ_[p])‖ := norm_pos_iff.mpr haq
    have hq_norm : ‖x / (a : ℚ_[p])‖ ≤ 1 := by
      rw [norm_div]
      exact (div_le_one han_pos).mpr hx
    let q : ℤ_[p] := ⟨x / (a : ℚ_[p]), hq_norm⟩
    refine ⟨a * q, ?_, ⟨q, rfl⟩⟩
    change (a : ℚ_[p]) * (x / (a : ℚ_[p])) = x
    exact mul_div_cancel₀ x haq

theorem norm_sub_lt_one_iff_toZMod_eq {p : ℕ} [Fact p.Prime]
    {x : ℤ_[p]} {r : ℤ} :
    ‖(x : ℚ_[p]) - (r : ℚ_[p])‖ < 1 ↔ PadicInt.toZMod x = (r : ZMod p) := by
  have h1 : ‖(x : ℚ_[p]) - (r : ℚ_[p])‖ < 1 ↔ ‖x - (r : ℤ_[p])‖ < 1 := by
    rw [PadicInt.norm_def]; push_cast; rfl
  rw [h1, PadicInt.norm_lt_one_iff_dvd, ← Ideal.mem_span_singleton,
    ← PadicInt.maximalIdeal_eq_span_p, ← PadicInt.ker_toZMod,
    RingHom.mem_ker, map_sub, map_intCast, sub_eq_zero]

theorem toZMod_eq_zero_iff_dvd_p {p : ℕ} [Fact p.Prime] {x : ℤ_[p]} :
    PadicInt.toZMod x = 0 ↔ (p : ℤ_[p]) ∣ x := by
  rw [← RingHom.mem_ker, PadicInt.ker_toZMod, PadicInt.maximalIdeal_eq_span_p,
    Ideal.mem_span_singleton]

private theorem norm_sum_lt_of_forall_lt {p : ℕ} [Fact p.Prime] {ι : Type*}
    (s : Finset ι) {f : ι → ℚ_[p]} {r : ℝ} (hr : 0 < r)
    (hf : ∀ i ∈ s, ‖f i‖ < r) : ‖∑ i ∈ s, f i‖ < r := by
  classical
  induction s using Finset.induction_on with
  | empty => simpa using hr
  | @insert i s hi ih =>
    rw [Finset.sum_insert hi]
    exact lt_of_le_of_lt (IsUltrametricDist.norm_add_le_max _ _)
      (max_lt (hf i (Finset.mem_insert_self i s))
        (ih fun j hj => hf j (Finset.mem_insert_of_mem hj)))

private theorem norm_sum_le_of_forall_le {p : ℕ} [Fact p.Prime] {ι : Type*}
    (s : Finset ι) {f : ι → ℚ_[p]} {r : ℝ} (hr : 0 ≤ r)
    (hf : ∀ i ∈ s, ‖f i‖ ≤ r) : ‖∑ i ∈ s, f i‖ ≤ r := by
  classical
  induction s using Finset.induction_on with
  | empty => simpa using hr
  | @insert i s hi ih =>
    rw [Finset.sum_insert hi]
    exact le_trans (IsUltrametricDist.norm_add_le_max _ _)
      (max_le (hf i (Finset.mem_insert_self i s))
        (ih fun j hj => hf j (Finset.mem_insert_of_mem hj)))

theorem norm_pow_sub_pow_lt_one {p : ℕ} [Fact p.Prime] {x y : ℚ_[p]}
    (hxy : ‖x - y‖ < 1) (hy : ‖y‖ ≤ 1) (k : ℕ) :
    ‖x ^ k - y ^ k‖ < 1 := by
  have hx : ‖x‖ ≤ 1 := by
    have : x = (x - y) + y := by ring
    rw [this]
    exact le_trans (IsUltrametricDist.norm_add_le_max _ _) (max_le hxy.le hy)
  induction k with
  | zero => simp
  | succ k ih =>
    have hrew : x ^ (k + 1) - y ^ (k + 1) = (x - y) * x ^ k + y * (x ^ k - y ^ k) := by ring
    rw [hrew]
    refine lt_of_le_of_lt (IsUltrametricDist.norm_add_le_max _ _) (max_lt ?_ ?_)
    · rw [norm_mul, norm_pow]
      calc ‖x - y‖ * ‖x‖ ^ k
          ≤ ‖x - y‖ * 1 := mul_le_mul_of_nonneg_left (pow_le_one₀ (norm_nonneg _) hx) (norm_nonneg _)
        _ = ‖x - y‖ := mul_one _
        _ < 1 := hxy
    · rw [norm_mul]
      calc ‖y‖ * ‖x ^ k - y ^ k‖
          ≤ 1 * ‖x ^ k - y ^ k‖ := mul_le_mul_of_nonneg_right hy (norm_nonneg _)
        _ = ‖x ^ k - y ^ k‖ := one_mul _
        _ < 1 := ih

/-- Universal norm bound for Goormaghtigh curve polynomials
`f_t(u) = 4^(2t-2) + ∑_{j=0}^{2t-2} 4^(2t-2-j) u^(j+1)`. -/
def geomCurveQ (t : ℕ) (u : ℚ) : ℚ :=
  (4 : ℚ) ^ (2 * t - 2) +
    ∑ j ∈ Finset.range (2 * t - 1), (4 : ℚ) ^ (2 * t - 2 - j) * u ^ (j + 1)

/-- Defining polynomial indexed by genus `g = t - 1`, matching `Wall2T15T17T19BColemanCert.fCurveQ`
and `Wall2T18ColemanCert.fCurveQ`. -/
def fCurveQ (g : ℕ) (u : ℚ) : ℚ :=
  (4 : ℚ) ^ (2 * g) + ∑ j ∈ Finset.Icc 1 (2 * g + 1), (4 : ℚ) ^ (2 * g + 1 - j) * u ^ j

theorem geomCurveQ_eq_fCurveQ (g : ℕ) (u : ℚ) : geomCurveQ (g + 1) u = fCurveQ g u := by
  unfold geomCurveQ fCurveQ
  have h1 : 2 * (g + 1) - 2 = 2 * g := by omega
  have h2 : 2 * (g + 1) - 1 = 2 * g + 1 := by omega
  rw [h1, h2]
  congr 1
  refine Finset.sum_nbij (fun j => j + 1) ?_ ?_ ?_ ?_
  · intro j hj
    exact Finset.mem_Icc.mpr ⟨Nat.succ_pos j, by have := Finset.mem_range.mp hj; omega⟩
  · intro a _ b _ hab; dsimp only at hab; omega
  · intro k hk
    have ⟨hk1, hk2⟩ := Finset.mem_Icc.mp hk
    exact ⟨k - 1, Finset.mem_range.mpr (by omega), by dsimp only; omega⟩
  · intro j _
    congr 2; omega

theorem two_dvd_of_two_dvd_pow {z : ℤ} {n : ℕ} (h : (2 : ℤ) ∣ z ^ n) : (2 : ℤ) ∣ z := by
  have h1 : 2 ∣ (z ^ n).natAbs := Int.ofNat_dvd_left.mp (by simpa using h)
  rw [Int.natAbs_pow] at h1
  exact Int.ofNat_dvd_left.mpr (Nat.prime_two.dvd_of_dvd_pow h1)

/-- Unconditional non-Weierstrass theorem for all `g ≥ 1`. -/
theorem fCurveQ_ne_zero (g : ℕ) (hg : 1 ≤ g) (u : ℚ) : fCurveQ g u ≠ 0 := by
  intro hu
  set a : ℤ := u.num
  set b : ℤ := (u.den : ℤ)
  have hbQ_ne : (b : ℚ) ≠ 0 := Int.cast_ne_zero.mpr (Int.natCast_ne_zero.mpr u.den_ne_zero)
  have hu_eq : u = (a : ℚ) / (b : ℚ) := (Rat.num_div_den u).symm
  have hhomQ :
      (4 : ℚ) ^ (2 * g) * (b : ℚ) ^ (2 * g + 1)
        + ∑ j ∈ Finset.Icc 1 (2 * g + 1),
            (4 : ℚ) ^ (2 * g + 1 - j) * (a : ℚ) ^ j * (b : ℚ) ^ (2 * g + 1 - j) = 0 := by
    have hmul : fCurveQ g u * (b : ℚ) ^ (2 * g + 1) = 0 := by rw [hu, zero_mul]
    unfold fCurveQ at hmul
    rw [hu_eq, add_mul, Finset.sum_mul] at hmul
    have hsum :
        ∑ j ∈ Finset.Icc 1 (2 * g + 1),
            (4 : ℚ) ^ (2 * g + 1 - j) * ((a : ℚ) / (b : ℚ)) ^ j * (b : ℚ) ^ (2 * g + 1)
          = ∑ j ∈ Finset.Icc 1 (2 * g + 1),
              (4 : ℚ) ^ (2 * g + 1 - j) * (a : ℚ) ^ j * (b : ℚ) ^ (2 * g + 1 - j) := by
      apply Finset.sum_congr rfl
      intro j hj
      have hjle : j ≤ 2 * g + 1 := (Finset.mem_Icc.mp hj).2
      rw [div_pow]
      have hpow : (b : ℚ) ^ (2 * g + 1) = (b : ℚ) ^ j * (b : ℚ) ^ (2 * g + 1 - j) := by
        rw [← pow_add, Nat.add_sub_cancel' hjle]
      rw [hpow]
      field_simp [hbQ_ne]
    rw [hsum] at hmul
    exact hmul
  have hhomZ :
      (4 : ℤ) ^ (2 * g) * b ^ (2 * g + 1)
        + ∑ j ∈ Finset.Icc 1 (2 * g + 1),
            (4 : ℤ) ^ (2 * g + 1 - j) * a ^ j * b ^ (2 * g + 1 - j) = 0 := by
    exact_mod_cast hhomQ
  have hsplit := Finset.add_sum_erase (Finset.Icc 1 (2 * g + 1))
    (fun j => (4 : ℤ) ^ (2 * g + 1 - j) * a ^ j * b ^ (2 * g + 1 - j))
    (Finset.mem_Icc.mpr ⟨by omega, le_rfl⟩)
  rw [← hsplit] at hhomZ
  simp only [Nat.sub_self, pow_zero, one_mul, mul_one] at hhomZ
  have h2a_pow : (2 : ℤ) ∣ a ^ (2 * g + 1) := by
    have h4_0 : (2 : ℤ) ∣ (4 : ℤ) ^ (2 * g) * b ^ (2 * g + 1) :=
      dvd_mul_of_dvd_left (dvd_pow (by decide : (2 : ℤ) ∣ 4) (by omega)) _
    have h4_rest : (2 : ℤ) ∣ ∑ j ∈ (Finset.Icc 1 (2 * g + 1)).erase (2 * g + 1),
        (4 : ℤ) ^ (2 * g + 1 - j) * a ^ j * b ^ (2 * g + 1 - j) := by
      apply Finset.dvd_sum
      intro j hj
      have hne : j ≠ 2 * g + 1 := (Finset.mem_erase.mp hj).1
      have hle : j ≤ 2 * g + 1 := (Finset.mem_Icc.mp (Finset.mem_erase.mp hj).2).2
      exact dvd_mul_of_dvd_left
        (dvd_mul_of_dvd_left (dvd_pow (by decide : (2 : ℤ) ∣ 4) (by omega)) _) _
    have := dvd_neg.mpr (dvd_add h4_0 h4_rest)
    have heq : a ^ (2 * g + 1) =
        -((4 : ℤ) ^ (2 * g) * b ^ (2 * g + 1) +
          ∑ j ∈ (Finset.Icc 1 (2 * g + 1)).erase (2 * g + 1),
            (4 : ℤ) ^ (2 * g + 1 - j) * a ^ j * b ^ (2 * g + 1 - j)) := by linarith
    rwa [← heq] at this
  obtain ⟨a₁, ha₁⟩ := two_dvd_of_two_dvd_pow h2a_pow
  have h2a1_pow : (2 : ℤ) ∣ a₁ ^ (2 * g + 1) := by
    have hdiv : (2 : ℤ) ^ (2 * g + 1) * a₁ ^ (2 * g + 1) +
        ((2 : ℤ) ^ (2 * g + 1) * ((2 : ℤ) ^ (2 * g - 1) * b ^ (2 * g + 1)) +
         ∑ j ∈ (Finset.Icc 1 (2 * g + 1)).erase (2 * g + 1),
           (2 : ℤ) ^ (2 * g + 1) *
             ((2 : ℤ) ^ (2 * g + 1 - j) * a₁ ^ j * b ^ (2 * g + 1 - j))) = 0 := by
      have h0 : (4 : ℤ) ^ (2 * g) * b ^ (2 * g + 1) =
          (2 : ℤ) ^ (2 * g + 1) * ((2 : ℤ) ^ (2 * g - 1) * b ^ (2 * g + 1)) := by
        have : (4 : ℤ) ^ (2 * g) = (2 : ℤ) ^ (4 * g) := by
          rw [show (4 : ℤ) = 2 ^ 2 by norm_num, ← pow_mul]; ring_nf
        rw [this, ← mul_assoc, ← pow_add]
        congr 2; omega
      have hs :
          ∑ j ∈ (Finset.Icc 1 (2 * g + 1)).erase (2 * g + 1),
            (4 : ℤ) ^ (2 * g + 1 - j) * a ^ j * b ^ (2 * g + 1 - j)
          = ∑ j ∈ (Finset.Icc 1 (2 * g + 1)).erase (2 * g + 1),
              (2 : ℤ) ^ (2 * g + 1) *
                ((2 : ℤ) ^ (2 * g + 1 - j) * a₁ ^ j * b ^ (2 * g + 1 - j)) := by
        apply Finset.sum_congr rfl
        intro j hj
        have hle : j ≤ 2 * g + 1 := (Finset.mem_Icc.mp (Finset.mem_erase.mp hj).2).2
        rw [ha₁, mul_pow]
        have : (4 : ℤ) ^ (2 * g + 1 - j) = (2 : ℤ) ^ (2 * (2 * g + 1 - j)) := by
          rw [show (4 : ℤ) = 2 ^ 2 by norm_num, ← pow_mul]
        rw [this]
        have hpow_eq : (2 : ℤ) ^ (2 * (2 * g + 1 - j)) * (2 : ℤ) ^ j =
            (2 : ℤ) ^ (2 * g + 1) * (2 : ℤ) ^ (2 * g + 1 - j) := by
          rw [← pow_add, ← pow_add]; congr 1; omega
        calc (2 : ℤ) ^ (2 * (2 * g + 1 - j)) * ((2 : ℤ) ^ j * a₁ ^ j) * b ^ (2 * g + 1 - j)
            = ((2 : ℤ) ^ (2 * (2 * g + 1 - j)) * (2 : ℤ) ^ j) * a₁ ^ j * b ^ (2 * g + 1 - j) := by
              ring
          _ = (2 : ℤ) ^ (2 * g + 1) * (2 : ℤ) ^ (2 * g + 1 - j) * a₁ ^ j * b ^ (2 * g + 1 - j) := by
              rw [hpow_eq]
          _ = (2 : ℤ) ^ (2 * g + 1) *
                ((2 : ℤ) ^ (2 * g + 1 - j) * a₁ ^ j * b ^ (2 * g + 1 - j)) := by ring
      rw [h0, hs] at hhomZ
      rw [ha₁, mul_pow] at hhomZ
      linarith
    rw [← Finset.mul_sum] at hdiv
    have hfac : (2 : ℤ) ^ (2 * g + 1) *
        (a₁ ^ (2 * g + 1) + ((2 : ℤ) ^ (2 * g - 1) * b ^ (2 * g + 1) +
          ∑ j ∈ (Finset.Icc 1 (2 * g + 1)).erase (2 * g + 1),
            (2 : ℤ) ^ (2 * g + 1 - j) * a₁ ^ j * b ^ (2 * g + 1 - j))) = 0 := by
      linarith
    have hzero := (mul_eq_zero.mp hfac).resolve_left (pow_ne_zero _ (by decide))
    have h0d : (2 : ℤ) ∣ (2 : ℤ) ^ (2 * g - 1) * b ^ (2 * g + 1) :=
      dvd_mul_of_dvd_left (dvd_pow_self 2 (by omega)) _
    have hsd : (2 : ℤ) ∣ ∑ j ∈ (Finset.Icc 1 (2 * g + 1)).erase (2 * g + 1),
        (2 : ℤ) ^ (2 * g + 1 - j) * a₁ ^ j * b ^ (2 * g + 1 - j) := by
      apply Finset.dvd_sum
      intro j hj
      have hne : j ≠ 2 * g + 1 := (Finset.mem_erase.mp hj).1
      have hle : j ≤ 2 * g + 1 := (Finset.mem_Icc.mp (Finset.mem_erase.mp hj).2).2
      exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left (dvd_pow_self 2 (by omega)) _) _
    have := dvd_neg.mpr (dvd_add h0d hsd)
    have heq : a₁ ^ (2 * g + 1) =
        -((2 : ℤ) ^ (2 * g - 1) * b ^ (2 * g + 1) +
          ∑ j ∈ (Finset.Icc 1 (2 * g + 1)).erase (2 * g + 1),
            (2 : ℤ) ^ (2 * g + 1 - j) * a₁ ^ j * b ^ (2 * g + 1 - j)) := by linarith
    rwa [← heq] at this
  obtain ⟨a₂, ha₂⟩ := two_dvd_of_two_dvd_pow h2a1_pow
  have ha4 : a = 4 * a₂ := by rw [ha₁, ha₂]; ring
  have h2b_pow : (2 : ℤ) ∣ b ^ (2 * g + 1) := by
    have hterm : (4 : ℤ) ^ (2 * g) * (b ^ (2 * g + 1) +
        (4 : ℤ) * (a₂ ^ (2 * g + 1) +
          ∑ j ∈ (Finset.Icc 1 (2 * g + 1)).erase (2 * g + 1),
            a₂ ^ j * b ^ (2 * g + 1 - j))) = 0 := by
      have h1 : a ^ (2 * g + 1) = (4 : ℤ) ^ (2 * g) * ((4 : ℤ) * a₂ ^ (2 * g + 1)) := by
        rw [ha4, mul_pow, show (4 : ℤ) ^ (2 * g + 1) = (4 : ℤ) ^ (2 * g) * 4 by rw [pow_succ]]
        ring
      have h2 : ∑ j ∈ (Finset.Icc 1 (2 * g + 1)).erase (2 * g + 1),
            (4 : ℤ) ^ (2 * g + 1 - j) * a ^ j * b ^ (2 * g + 1 - j)
          = (4 : ℤ) ^ (2 * g) * ((4 : ℤ) * ∑ j ∈ (Finset.Icc 1 (2 * g + 1)).erase (2 * g + 1),
              a₂ ^ j * b ^ (2 * g + 1 - j)) := by
        rw [Finset.mul_sum, Finset.mul_sum]
        apply Finset.sum_congr rfl
        intro j hj
        have hle : j ≤ 2 * g + 1 := (Finset.mem_Icc.mp (Finset.mem_erase.mp hj).2).2
        rw [ha4, mul_pow]
        have h4eq : (4 : ℤ) ^ (2 * g + 1 - j) * (4 : ℤ) ^ j = (4 : ℤ) ^ (2 * g) * 4 := by
          rw [← pow_add, Nat.sub_add_cancel hle, pow_succ]
        calc (4 : ℤ) ^ (2 * g + 1 - j) * ((4 : ℤ) ^ j * a₂ ^ j) * b ^ (2 * g + 1 - j)
            = ((4 : ℤ) ^ (2 * g + 1 - j) * (4 : ℤ) ^ j) * (a₂ ^ j * b ^ (2 * g + 1 - j)) := by ring
          _ = (4 : ℤ) ^ (2 * g) * (4 * (a₂ ^ j * b ^ (2 * g + 1 - j))) := by rw [h4eq]; ring
      rw [h1, h2] at hhomZ
      linarith
    have hzero := (mul_eq_zero.mp hterm).resolve_left (pow_ne_zero _ (by decide))
    refine ⟨-2 * (a₂ ^ (2 * g + 1) +
      ∑ j ∈ (Finset.Icc 1 (2 * g + 1)).erase (2 * g + 1),
        a₂ ^ j * b ^ (2 * g + 1 - j)), ?_⟩
    linarith
  have h2b : (2 : ℤ) ∣ b := two_dvd_of_two_dvd_pow h2b_pow
  have hna : 2 ∣ a.natAbs :=
    Int.natCast_dvd_natCast.mp (by simpa using (show (2 : ℤ) ∣ a from ⟨2 * a₂, by linarith⟩))
  have hnb : 2 ∣ u.den := Int.natCast_dvd_natCast.mp (by simpa [b] using h2b)
  have hgcd : 2 ∣ Nat.gcd a.natAbs u.den := Nat.dvd_gcd hna hnb
  rw [u.reduced] at hgcd
  norm_num at hgcd

theorem norm_geomCurveQ_sub_const_lt_one {p : ℕ} [Fact p.Prime] (t : ℕ)
    {u : ℚ} (hu : ‖(u : ℚ_[p])‖ < 1) :
    ‖((geomCurveQ t u : ℚ) : ℚ_[p]) - ((4 : ℚ_[p]) ^ (2 * t - 2))‖ < 1 := by
  have hcast : ((geomCurveQ t u : ℚ) : ℚ_[p]) - ((4 : ℚ_[p]) ^ (2 * t - 2)) =
      ∑ j ∈ Finset.range (2 * t - 1),
        (4 : ℚ_[p]) ^ (2 * t - 2 - j) * (u : ℚ_[p]) ^ (j + 1) := by
    unfold geomCurveQ; push_cast; ring
  rw [hcast]
  refine norm_sum_lt_of_forall_lt _ (by norm_num : (0 : ℝ) < 1) fun j _ => ?_
  rw [norm_mul, norm_pow, norm_pow]
  have h4 : ‖(4 : ℚ_[p])‖ ≤ 1 := by simpa using norm_nat_cast_le_one (p := p) 4
  have hu_pow : ‖(u : ℚ_[p])‖ ^ (j + 1) < 1 :=
    pow_lt_one₀ (norm_nonneg _) hu (Nat.succ_ne_zero j)
  calc ‖(4 : ℚ_[p])‖ ^ (2 * t - 2 - j) * ‖(u : ℚ_[p])‖ ^ (j + 1)
      ≤ 1 * ‖(u : ℚ_[p])‖ ^ (j + 1) :=
        mul_le_mul_of_nonneg_right (pow_le_one₀ (norm_nonneg _) h4) (by positivity)
    _ = ‖(u : ℚ_[p])‖ ^ (j + 1) := one_mul _
    _ < 1 := hu_pow

theorem norm_geomCurveQ_sub_lt_one {p : ℕ} [Fact p.Prime] (t : ℕ)
    {u u0 : ℚ} (h : ‖(u : ℚ_[p]) - (u0 : ℚ_[p])‖ < 1) (hu0 : ‖(u0 : ℚ_[p])‖ ≤ 1) :
    ‖((geomCurveQ t u : ℚ) : ℚ_[p]) - ((geomCurveQ t u0 : ℚ) : ℚ_[p])‖ < 1 := by
  have hcast : ((geomCurveQ t u : ℚ) : ℚ_[p]) - ((geomCurveQ t u0 : ℚ) : ℚ_[p]) =
      ∑ j ∈ Finset.range (2 * t - 1),
        (4 : ℚ_[p]) ^ (2 * t - 2 - j) * ((u : ℚ_[p]) ^ (j + 1) - (u0 : ℚ_[p]) ^ (j + 1)) := by
    unfold geomCurveQ; push_cast
    rw [add_sub_add_left_eq_sub, ← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun j _ => by ring
  rw [hcast]
  refine norm_sum_lt_of_forall_lt _ (by norm_num : (0 : ℝ) < 1) fun j _ => ?_
  rw [norm_mul, norm_pow]
  have h4 : ‖(4 : ℚ_[p])‖ ≤ 1 := by simpa using norm_nat_cast_le_one (p := p) 4
  have hpow : ‖(u : ℚ_[p]) ^ (j + 1) - (u0 : ℚ_[p]) ^ (j + 1)‖ < 1 :=
    norm_pow_sub_pow_lt_one h hu0 (j + 1)
  calc ‖(4 : ℚ_[p])‖ ^ (2 * t - 2 - j) * ‖(u : ℚ_[p]) ^ (j + 1) - (u0 : ℚ_[p]) ^ (j + 1)‖
      ≤ 1 * ‖(u : ℚ_[p]) ^ (j + 1) - (u0 : ℚ_[p]) ^ (j + 1)‖ :=
        mul_le_mul_of_nonneg_right (pow_le_one₀ (norm_nonneg _) h4) (norm_nonneg _)
    _ = ‖(u : ℚ_[p]) ^ (j + 1) - (u0 : ℚ_[p]) ^ (j + 1)‖ := one_mul _
    _ < 1 := hpow

theorem norm_geomCurveQ_le_one {p : ℕ} [Fact p.Prime] (t : ℕ)
    {u : ℚ} (hu : ‖(u : ℚ_[p])‖ ≤ 1) :
    ‖((geomCurveQ t u : ℚ) : ℚ_[p])‖ ≤ 1 := by
  unfold geomCurveQ; push_cast
  have h4 : ‖(4 : ℚ_[p])‖ ≤ 1 := by simpa using norm_nat_cast_le_one (p := p) 4
  refine le_trans (IsUltrametricDist.norm_add_le_max _ _) (max_le ?_ ?_)
  · rw [norm_pow]; exact pow_le_one₀ (norm_nonneg _) h4
  · refine norm_sum_le_of_forall_le _ (by norm_num : (0 : ℝ) ≤ 1) fun j _ => ?_
    rw [norm_mul, norm_pow, norm_pow]
    calc ‖(4 : ℚ_[p])‖ ^ (2 * t - 2 - j) * ‖(u : ℚ_[p])‖ ^ (j + 1)
        ≤ 1 * 1 := mul_le_mul (pow_le_one₀ (norm_nonneg _) h4) (pow_le_one₀ (norm_nonneg _) hu)
            (by positivity) (by norm_num)
      _ = 1 := one_mul 1

/-- **Universal residue-disk dichotomy** for `v^2 = f(u)` above a non-Weierstrass
`𝔽_p`-point `(u0, ±v0)` with `p ∤ 2 * v0`. -/
theorem disk_dichotomy_of_norm_sub_sq_lt_one {p : ℕ} [Fact p.Prime]
    {v fu : ℚ} {v0 : ℤ}
    (h : v ^ 2 = fu)
    (hf : ‖(fu : ℚ_[p]) - (v0 : ℚ_[p]) ^ 2‖ < 1)
    (h2v0 : ¬ ((p : ℤ) ∣ 2 * v0)) :
    (‖(v : ℚ_[p]) - (v0 : ℚ_[p])‖ < 1 ∨ ‖(v : ℚ_[p]) + (v0 : ℚ_[p])‖ < 1) ∧
    ¬ (‖(v : ℚ_[p]) - (v0 : ℚ_[p])‖ < 1 ∧ ‖(v : ℚ_[p]) + (v0 : ℚ_[p])‖ < 1) := by
  have hprod : ‖((v : ℚ_[p]) - (v0 : ℚ_[p])) * ((v : ℚ_[p]) + (v0 : ℚ_[p]))‖ < 1 := by
    have heq : ((v : ℚ_[p]) - (v0 : ℚ_[p])) * ((v : ℚ_[p]) + (v0 : ℚ_[p])) =
        (fu : ℚ_[p]) - (v0 : ℚ_[p]) ^ 2 := by
      rw [← h]; push_cast; ring
    rw [heq]; exact hf
  rw [norm_mul] at hprod
  constructor
  · by_contra hboth; push Not at hboth
    have h1 : (1 : ℝ) ≤ ‖(v : ℚ_[p]) - (v0 : ℚ_[p])‖ * ‖(v : ℚ_[p]) + (v0 : ℚ_[p])‖ :=
      one_le_mul_of_one_le_of_one_le hboth.1 hboth.2
    linarith
  · rintro ⟨hpos, hneg⟩
    have h2v_eq : ((2 * v0 : ℤ) : ℚ_[p]) =
        ((v : ℚ_[p]) + (v0 : ℚ_[p])) + (-((v : ℚ_[p]) - (v0 : ℚ_[p]))) := by
      push_cast; ring
    have hlt : ‖((2 * v0 : ℤ) : ℚ_[p])‖ < 1 := by
      rw [h2v_eq]
      exact lt_of_le_of_lt (IsUltrametricDist.norm_add_le_max _ _)
        (max_lt hneg (by rwa [norm_neg]))
    have h1 : ‖((2 * v0 : ℤ) : ℚ_[p])‖ = 1 := norm_int_cast_eq_one_of_not_dvd h2v0
    linarith

theorem disk_involution_swap {p : ℕ} [Fact p.Prime] (v : ℚ) (v0 : ℤ) :
    ‖(v : ℚ_[p]) + (v0 : ℚ_[p])‖ < 1 ↔ ‖((-v : ℚ) : ℚ_[p]) - (v0 : ℚ_[p])‖ < 1 := by
  have heq : ((-v : ℚ) : ℚ_[p]) - (v0 : ℚ_[p]) = -((v : ℚ_[p]) + (v0 : ℚ_[p])) := by
    push_cast; ring
  rw [heq, norm_neg]

theorem norm_v_lt_one_of_norm_f_lt_one {p : ℕ} [Fact p.Prime]
    {v fu : ℚ} (h : v ^ 2 = fu) (hf : ‖(fu : ℚ_[p])‖ < 1) :
    ‖(v : ℚ_[p])‖ < 1 := by
  have hsq : ‖(v : ℚ_[p])‖ ^ 2 < 1 := by
    have : (v : ℚ_[p]) ^ 2 = (fu : ℚ_[p]) := by rw [← h]; push_cast; rfl
    rw [← norm_pow, this]; exact hf
  nlinarith [norm_nonneg (v : ℚ_[p])]

theorem norm_v_le_one_of_norm_f_le_one {p : ℕ} [Fact p.Prime]
    {v fu : ℚ} (h : v ^ 2 = fu) (hf : ‖(fu : ℚ_[p])‖ ≤ 1) :
    ‖(v : ℚ_[p])‖ ≤ 1 := by
  have hsq : ‖(v : ℚ_[p])‖ ^ 2 ≤ 1 := by
    have : (v : ℚ_[p]) ^ 2 = (fu : ℚ_[p]) := by rw [← h]; push_cast; rfl
    rw [← norm_pow, this]; exact hf
  nlinarith [norm_nonneg (v : ℚ_[p])]

/-- Universal residue-disk dichotomy on `‖u - u0‖_p < 1` proved via `ZMod p` reduction
(avoids giant integer `norm_num`). -/
theorem geomCurveQ_disk_dichotomy_of_zmod {p : ℕ} [Fact p.Prime] {t : ℕ}
    {fQ : ℚ → ℚ} (heq : ∀ q, fQ q = geomCurveQ t q)
    {u v : ℚ} {u0 v0 : ℤ}
    (h : v ^ 2 = fQ u)
    (hu : ‖(u : ℚ_[p]) - (u0 : ℚ_[p])‖ < 1)
    (hmod :
      (4 : ZMod p) ^ (2 * t - 2) +
        ∑ j ∈ Finset.range (2 * t - 1), (4 : ZMod p) ^ (2 * t - 2 - j) * (u0 : ZMod p) ^ (j + 1) =
        (v0 : ZMod p) ^ 2)
    (h2v0 : ¬ ((p : ℤ) ∣ 2 * v0)) :
    (‖(v : ℚ_[p]) - (v0 : ℚ_[p])‖ < 1 ∨ ‖(v : ℚ_[p]) + (v0 : ℚ_[p])‖ < 1) ∧
    ¬ (‖(v : ℚ_[p]) - (v0 : ℚ_[p])‖ < 1 ∧ ‖(v : ℚ_[p]) + (v0 : ℚ_[p])‖ < 1) := by
  have hdiff : ‖((fQ u : ℚ) : ℚ_[p]) - ((fQ (u0 : ℚ) : ℚ) : ℚ_[p])‖ < 1 := by
    rw [heq u, heq (u0 : ℚ)]
    have hu0 : ‖((u0 : ℚ) : ℚ_[p])‖ ≤ 1 := by
      have := PadicInt.norm_le_one (u0 : ℤ_[p])
      rw [PadicInt.norm_def] at this; simpa using this
    exact norm_geomCurveQ_sub_lt_one (p := p) t (by simpa using hu) hu0
  let fZ : ℤ :=
    (4 : ℤ) ^ (2 * t - 2) +
      ∑ j ∈ Finset.range (2 * t - 1), (4 : ℤ) ^ (2 * t - 2 - j) * u0 ^ (j + 1)
  have hf0_eq : ((fQ (u0 : ℚ) : ℚ) : ℚ_[p]) = (fZ : ℚ_[p]) := by
    rw [heq (u0 : ℚ)]
    unfold geomCurveQ
    simp only [fZ]; push_cast; rfl
  have hfZ_dvd : (p : ℤ) ∣ fZ - v0 ^ 2 := by
    rw [← ZMod.intCast_zmod_eq_zero_iff_dvd]
    simp only [fZ, Int.cast_sub, Int.cast_add, Int.cast_sum, Int.cast_mul, Int.cast_pow,
      Int.cast_ofNat]
    exact sub_eq_zero.mpr hmod
  have hf0 : ‖((fQ (u0 : ℚ) : ℚ) : ℚ_[p]) - (v0 : ℚ_[p]) ^ 2‖ < 1 := by
    rw [hf0_eq]
    have hc : (fZ : ℚ_[p]) - (v0 : ℚ_[p]) ^ 2 = (((fZ - v0 ^ 2 : ℤ) : ℤ_[p]) : ℚ_[p]) := by
      push_cast; rfl
    rw [hc, ← PadicInt.norm_def, PadicInt.norm_int_lt_one_iff_dvd]
    exact hfZ_dvd
  have htot : ‖((fQ u : ℚ) : ℚ_[p]) - (v0 : ℚ_[p]) ^ 2‖ < 1 := by
    have hsp : ((fQ u : ℚ) : ℚ_[p]) - (v0 : ℚ_[p]) ^ 2 =
        (((fQ u : ℚ) : ℚ_[p]) - ((fQ (u0 : ℚ) : ℚ) : ℚ_[p])) +
        (((fQ (u0 : ℚ) : ℚ) : ℚ_[p]) - (v0 : ℚ_[p]) ^ 2) := by ring
    rw [hsp]
    exact lt_of_le_of_lt (IsUltrametricDist.norm_add_le_max _ _) (max_lt hdiff hf0)
  exact disk_dichotomy_of_norm_sub_sq_lt_one h htot h2v0

/-- Universal Weierstrass norm drop on `‖u - u0‖_p < 1` when `f_t(u0) ≡ 0 (mod p)`. -/
theorem geomCurveQ_weierstrass_norm_v_of_zmod {p : ℕ} [Fact p.Prime] {t : ℕ}
    {fQ : ℚ → ℚ} (heq : ∀ q, fQ q = geomCurveQ t q)
    {u v : ℚ} {u0 : ℤ}
    (h : v ^ 2 = fQ u)
    (hu : ‖(u : ℚ_[p]) - (u0 : ℚ_[p])‖ < 1)
    (hmod :
      (4 : ZMod p) ^ (2 * t - 2) +
        ∑ j ∈ Finset.range (2 * t - 1), (4 : ZMod p) ^ (2 * t - 2 - j) * (u0 : ZMod p) ^ (j + 1) =
        0) :
    ‖(v : ℚ_[p])‖ < 1 := by
  have hdiff : ‖((fQ u : ℚ) : ℚ_[p]) - ((fQ (u0 : ℚ) : ℚ) : ℚ_[p])‖ < 1 := by
    rw [heq u, heq (u0 : ℚ)]
    have hu0 : ‖((u0 : ℚ) : ℚ_[p])‖ ≤ 1 := by
      have := PadicInt.norm_le_one (u0 : ℤ_[p])
      rw [PadicInt.norm_def] at this; simpa using this
    exact norm_geomCurveQ_sub_lt_one (p := p) t (by simpa using hu) hu0
  let fZ : ℤ :=
    (4 : ℤ) ^ (2 * t - 2) +
      ∑ j ∈ Finset.range (2 * t - 1), (4 : ℤ) ^ (2 * t - 2 - j) * u0 ^ (j + 1)
  have hf0_eq : ((fQ (u0 : ℚ) : ℚ) : ℚ_[p]) = (fZ : ℚ_[p]) := by
    rw [heq (u0 : ℚ)]; unfold geomCurveQ; simp only [fZ]; push_cast; rfl
  have hfZ_dvd : (p : ℤ) ∣ fZ := by
    rw [← ZMod.intCast_zmod_eq_zero_iff_dvd]
    simp only [fZ, Int.cast_add, Int.cast_sum, Int.cast_mul, Int.cast_pow, Int.cast_ofNat]
    exact hmod
  have hf0 : ‖((fQ (u0 : ℚ) : ℚ) : ℚ_[p])‖ < 1 := by
    rw [hf0_eq]
    have hc : (fZ : ℚ_[p]) = ((fZ : ℤ_[p]) : ℚ_[p]) := by push_cast; rfl
    rw [hc, ← PadicInt.norm_def, PadicInt.norm_int_lt_one_iff_dvd]
    exact hfZ_dvd
  have htot : ‖((fQ u : ℚ) : ℚ_[p])‖ < 1 := by
    have hsp : ((fQ u : ℚ) : ℚ_[p]) =
        (((fQ u : ℚ) : ℚ_[p]) - ((fQ (u0 : ℚ) : ℚ) : ℚ_[p])) +
        ((fQ (u0 : ℚ) : ℚ) : ℚ_[p]) := by ring
    rw [hsp]
    exact lt_of_le_of_lt (IsUltrametricDist.norm_add_le_max _ _) (max_lt hdiff hf0)
  exact norm_v_lt_one_of_norm_f_lt_one h htot

/-- Universal Goormaghtigh-to-hyperelliptic identity for ALL `g : ℕ`:
`(2^(2g) * (2*x + 1))^2 = fCurveQ g (4*y)` when `x^2 + x + 1 = ∑_{i=0}^{2g+1} y^i`. -/
theorem goormaghtigh_to_fCurveQ (g : ℕ) {x y : ℤ}
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range (2 * g + 2), y ^ i) :
    (((2 : ℤ) ^ (2 * g) * (2 * x + 1) : ℤ) : ℚ) ^ 2 = fCurveQ g ((4 * y : ℤ) : ℚ) := by
  have hsplit : ∑ i ∈ Finset.range (2 * g + 2), y ^ i =
      1 + ∑ j ∈ Finset.Icc 1 (2 * g + 1), y ^ j := by
    have h0 : ∑ i ∈ Finset.range (2 * g + 2), y ^ i =
        y ^ 0 + ∑ j ∈ Finset.range (2 * g + 1), y ^ (j + 1) := by
      rw [show 2 * g + 2 = (2 * g + 1) + 1 by omega, Finset.sum_range_succ', add_comm]
    rw [h0, pow_zero]
    congr 1
    refine Finset.sum_nbij (fun j => j + 1) ?_ ?_ ?_ ?_
    · intro j hj
      exact Finset.mem_Icc.mpr ⟨Nat.succ_pos j, by have := Finset.mem_range.mp hj; omega⟩
    · intro a _ b _ hab; dsimp only at hab; omega
    · intro k hk
      have ⟨hk1, hk2⟩ := Finset.mem_Icc.mp hk
      exact ⟨k - 1, Finset.mem_range.mpr (by omega), by dsimp only; omega⟩
    · intro j _; rfl
  rw [hsplit] at h
  have hsum_eq :
      ∑ j ∈ Finset.Icc 1 (2 * g + 1), (4 : ℚ) ^ (2 * g + 1 - j) * ((4 * y : ℤ) : ℚ) ^ j =
        (4 : ℚ) ^ (2 * g + 1) * ∑ j ∈ Finset.Icc 1 (2 * g + 1), (y : ℚ) ^ j := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun j hj => ?_
    have hjle : j ≤ 2 * g + 1 := (Finset.mem_Icc.mp hj).2
    push_cast
    rw [mul_pow]
    have h4 : (4 : ℚ) ^ (2 * g + 1 - j) * (4 : ℚ) ^ j = (4 : ℚ) ^ (2 * g + 1) := by
      rw [← pow_add, Nat.sub_add_cancel hjle]
    calc (4 : ℚ) ^ (2 * g + 1 - j) * ((4 : ℚ) ^ j * (y : ℚ) ^ j)
        = ((4 : ℚ) ^ (2 * g + 1 - j) * (4 : ℚ) ^ j) * (y : ℚ) ^ j := by ring
      _ = (4 : ℚ) ^ (2 * g + 1) * (y : ℚ) ^ j := by rw [h4]
  have hQ : (x : ℚ) ^ 2 + (x : ℚ) + 1 = 1 + ∑ j ∈ Finset.Icc 1 (2 * g + 1), (y : ℚ) ^ j := by
    exact_mod_cast h
  have h2pow : ((2 : ℚ) ^ (2 * g)) ^ 2 = (4 : ℚ) ^ (2 * g) := by
    rw [← pow_mul, mul_comm, pow_mul]; norm_num
  unfold fCurveQ
  rw [hsum_eq]
  push_cast
  calc ((2 : ℚ) ^ (2 * g) * (2 * (x : ℚ) + 1)) ^ 2
      = ((2 : ℚ) ^ (2 * g)) ^ 2 * (4 * ((x : ℚ) ^ 2 + (x : ℚ)) + 1) := by ring
    _ = (4 : ℚ) ^ (2 * g) * (4 * ((x : ℚ) ^ 2 + (x : ℚ) + 1) - 3) := by rw [h2pow]; ring
    _ = (4 : ℚ) ^ (2 * g) * (4 * (1 + ∑ j ∈ Finset.Icc 1 (2 * g + 1), (y : ℚ) ^ j) - 3) := by
        rw [hQ]
    _ = (4 : ℚ) ^ (2 * g) +
          (4 : ℚ) ^ (2 * g + 1) * ∑ j ∈ Finset.Icc 1 (2 * g + 1), (y : ℚ) ^ j := by
        rw [pow_succ]; ring

theorem no_goormaghtigh_of_fCurveQ_affine (g : ℕ)
    (hC : ∀ u v : ℚ, v ^ 2 = fCurveQ g u → u = 0)
    {x y : ℕ} (hy : 0 < y)
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range (2 * g + 2), y ^ i) : False := by
  have hz : (x : ℤ) ^ 2 + (x : ℤ) + 1 = ∑ i ∈ Finset.range (2 * g + 2), (y : ℤ) ^ i := by
    exact_mod_cast h
  have hu0 : ((4 * (y : ℤ) : ℤ) : ℚ) = 0 := hC _ _ (goormaghtigh_to_fCurveQ g hz)
  have hy0 : (y : ℚ) = 0 := by
    have : (4 : ℚ) * (y : ℚ) = 0 := by simpa using hu0
    linarith
  exact (Nat.cast_ne_zero.mpr (Nat.ne_of_gt hy)) hy0

theorem no_raw_of_fCurveQ_affine (g : ℕ)
    (hC : ∀ u v : ℚ, v ^ 2 = fCurveQ g u → u = 0)
    {x y : ℕ} (hy : 2 ≤ y)
    (h : (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * g + 2) - 1) : False := by
  have hgeom : (y - 1) * ∑ i ∈ Finset.range (2 * g + 2), y ^ i = y ^ (2 * g + 2) - 1 := by
    have h1 : 1 ≤ y := by omega
    have h1p : 1 ≤ y ^ (2 * g + 2) := Nat.one_le_pow (2 * g + 2) y (by omega)
    have hsumZ : ((y : ℤ) - 1) * ∑ i ∈ Finset.range (2 * g + 2), (y : ℤ) ^ i =
        (y : ℤ) ^ (2 * g + 2) - 1 :=
      mul_geom_sum (y : ℤ) (2 * g + 2)
    zify [h1, h1p]
    simpa using hsumZ
  have hsum : x ^ 2 + x + 1 = ∑ i ∈ Finset.range (2 * g + 2), y ^ i :=
    Nat.eq_of_mul_eq_mul_left (by omega : 0 < y - 1) (h.trans hgeom.symm)
  exact no_goormaghtigh_of_fCurveQ_affine g hC (by omega) hsum

/-- If `‖u - u0‖_p < 1`, then `‖(u - u0) / p‖_p ≤ 1`. -/
theorem norm_sub_div_p_le_one {p : ℕ} [Fact p.Prime] {u u0 : ℚ}
    (hu : ‖(u : ℚ_[p]) - (u0 : ℚ_[p])‖ < 1) :
    ‖((u : ℚ_[p]) - (u0 : ℚ_[p])) / (p : ℚ_[p])‖ ≤ 1 := by
  let dz : ℤ_[p] := ⟨(u : ℚ_[p]) - (u0 : ℚ_[p]), hu.le⟩
  have hdvd : ((p : ℕ) : ℤ_[p]) ∣ dz := by
    rw [← PadicInt.norm_lt_one_iff_dvd, PadicInt.norm_def]
    exact hu
  obtain ⟨q, hq⟩ := hdvd
  have hdiv : ((u : ℚ_[p]) - (u0 : ℚ_[p])) / (p : ℚ_[p]) = (q : ℚ_[p]) := by
    have hpq : (p : ℚ_[p]) ≠ 0 := prime_q_ne_zero p
    have hdz : (u : ℚ_[p]) - (u0 : ℚ_[p]) = (p : ℚ_[p]) * (q : ℚ_[p]) := by
      have := congrArg (fun x : ℤ_[p] => (x : ℚ_[p])) hq
      change (u : ℚ_[p]) - (u0 : ℚ_[p]) = ((p : ℕ) : ℚ_[p]) * (q : ℚ_[p]) at this
      simpa using this
    rw [hdz, mul_div_cancel_left₀ _ hpq]
  rw [hdiv, ← PadicInt.norm_def]
  exact PadicInt.norm_le_one q

/-- Universal local uniformizer `w = (u - u0) / p : ℤ_[p]` on the residue disk `‖u - u0‖_p < 1`. -/
noncomputable def uniformizerP (p : ℕ) [Fact p.Prime] (u0 u : ℚ) : ℤ_[p] :=
  if hu : ‖(u : ℚ_[p]) - (u0 : ℚ_[p])‖ < 1 then
    (⟨((u : ℚ_[p]) - (u0 : ℚ_[p])) / (p : ℚ_[p]), norm_sub_div_p_le_one hu⟩ : ℤ_[p])
  else 0

theorem uniformizerP_spec {p : ℕ} [Fact p.Prime] {u0 u : ℚ}
    (hu : ‖(u : ℚ_[p]) - (u0 : ℚ_[p])‖ < 1) :
    (p : ℚ_[p]) * (uniformizerP p u0 u : ℚ_[p]) = (u : ℚ_[p]) - (u0 : ℚ_[p]) := by
  have hw : uniformizerP p u0 u =
      (⟨((u : ℚ_[p]) - (u0 : ℚ_[p])) / (p : ℚ_[p]), norm_sub_div_p_le_one hu⟩ : ℤ_[p]) := by
    simp only [uniformizerP, hu, ↓reduceDIte]
    exact Subtype.ext rfl
  rw [hw]
  change (p : ℚ_[p]) * (((u : ℚ_[p]) - (u0 : ℚ_[p])) / (p : ℚ_[p])) = (u : ℚ_[p]) - (u0 : ℚ_[p])
  exact mul_div_cancel₀ _ (prime_q_ne_zero p)

theorem u_eq_u0_of_uniformizerP_zero {p : ℕ} [Fact p.Prime] {u0 u : ℚ}
    (hu : ‖(u : ℚ_[p]) - (u0 : ℚ_[p])‖ < 1) (hw : uniformizerP p u0 u = 0) :
    u = u0 := by
  have hq : (u : ℚ_[p]) - (u0 : ℚ_[p]) = 0 := by
    rw [← uniformizerP_spec hu, hw]; simp
  have hq' : (u : ℚ_[p]) = (u0 : ℚ_[p]) := sub_eq_zero.mp hq
  exact_mod_cast hq'

theorem u_eq_zero_of_uniformizerP_zero {p : ℕ} [Fact p.Prime] {u : ℚ}
    (hu : ‖(u : ℚ_[p])‖ < 1) (hw : uniformizerP p 0 u = 0) :
    u = 0 :=
  u_eq_u0_of_uniformizerP_zero (by simpa using hu) hw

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

theorem strassmann_no_zero_val1_deriv0 {p : ℕ} [Fact p.Prime]
    {F R : ℤ_[p] → ℤ_[p]} {u₀ : ℤ_[p]}
    (hF : ∀ w : ℤ_[p], F w = (p : ℤ_[p]) * u₀ + (p : ℤ_[p]) ^ 2 * R w)
    (hu₀ : ¬ ((p : ℤ_[p]) ∣ u₀)) :
    ∀ w : ℤ_[p], F w ≠ 0 := by
  intro w hw
  rw [hF w] at hw
  have hcancel : u₀ + (p : ℤ_[p]) * R w = 0 :=
    (mul_eq_zero.mp (by linear_combination hw :
      (p : ℤ_[p]) * (u₀ + (p : ℤ_[p]) * R w) = 0)).resolve_left (prime_cast_ne_zero p)
  apply hu₀
  refine ⟨-R w, ?_⟩
  linear_combination hcancel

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
  have hcA : a₀ + d_A * w + (p : ℤ_[p]) * R_A w = 0 :=
    (mul_eq_zero.mp (by linear_combination hwA :
      (p : ℤ_[p]) * (a₀ + d_A * w + (p : ℤ_[p]) * R_A w) = 0)).resolve_left (prime_cast_ne_zero p)
  have hcB : b₀ + d_B * w + (p : ℤ_[p]) * R_B w = 0 :=
    (mul_eq_zero.mp (by linear_combination hwB :
      (p : ℤ_[p]) * (b₀ + d_B * w + (p : ℤ_[p]) * R_B w) = 0)).resolve_left (prime_cast_ne_zero p)
  apply hdet
  refine ⟨-(d_B * R_A w - d_A * R_B w), ?_⟩
  linear_combination d_B * hcA - d_A * hcB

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
    refine Finset.sum_eq_zero fun i _ => ?_
    rw [map_zsmul, map_zsmul, hω i, smul_zero]
  rw [hrhs, nsmul_eq_mul] at hmap
  exact (mul_eq_zero.mp hmap).resolve_left (Nat.cast_ne_zero.mpr hn)

theorem annihilates_vec_of_finite_index
    {J : Type*} {p g r : ℕ} [Fact p.Prime] [AddCommGroup J]
    (L : J →+ (Fin g → ℚ_[p])) (D : Fin r → J)
    (x : J)
    (hfin : ∃ (n : ℕ) (c : Fin r → ℤ), n ≠ 0 ∧ n • x = ∑ i, c i • D i)
    (w : Fin g → ℤ_[p])
    (hw : ∀ i : Fin r, ∑ k : Fin g, (w k : ℚ_[p]) * L (D i) k = 0) :
    ∑ k : Fin g, (w k : ℚ_[p]) * L x k = 0 := by
  let ω : (Fin g → ℚ_[p]) →ₗ[ℚ_[p]] ℚ_[p] :=
    { toFun := fun z => ∑ k : Fin g, (w k : ℚ_[p]) * z k
      map_add' := fun z₁ z₂ => by simp [mul_add, Finset.sum_add_distrib]
      map_smul' := fun r z => by
        simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
        exact Finset.sum_congr rfl fun k _ => by ring }
  obtain ⟨n, c, hn, hnx⟩ := hfin
  have hmap : ω (L (n • x)) = ω (L (∑ i, c i • D i)) := by rw [hnx]
  rw [map_nsmul, map_nsmul, map_sum, map_sum] at hmap
  have hrhs : ∑ i : Fin r, ω (L (c i • D i)) = 0 :=
    Finset.sum_eq_zero fun i _ => by rw [map_zsmul, map_zsmul, show ω (L (D i)) = 0 from hw i, smul_zero]
  rw [hrhs, nsmul_eq_mul] at hmap
  exact (mul_eq_zero.mp hmap).resolve_left (Nat.cast_ne_zero.mpr hn)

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

theorem linearIndependent_of_minor_det_ne_zero
    {p g r : ℕ} [Fact p.Prime] {J : Type*} [AddCommGroup J]
    (L : J →+ (Fin g → ℚ_[p])) (D : Fin r → J) (cols : Fin r → Fin g)
    (hdet : (Matrix.of (fun i j : Fin r => L (D i) (cols j))).det ≠ 0) :
    LinearIndependent ℤ D := by
  apply linearIndependent_int_of_linearIndependent_map (K := ℚ_[p]) L D
  let M : Matrix (Fin r) (Fin r) ℚ_[p] := Matrix.of (fun i j => L (D i) (cols j))
  rw [Fintype.linearIndependent_iff]
  intro c hc
  have hv : Matrix.vecMul c M = 0 := by
    funext j
    have hj := congrFun hc (cols j)
    simpa [M, Matrix.vecMul, dotProduct] using hj
  have hinv : M * M⁻¹ = 1 := Matrix.mul_nonsing_inv M (isUnit_iff_ne_zero.mpr hdet)
  have hc0 : c = 0 := by
    calc c = Matrix.vecMul c (1 : Matrix (Fin r) (Fin r) ℚ_[p]) := by simp
      _ = Matrix.vecMul c (M * M⁻¹) := by rw [hinv]
      _ = Matrix.vecMul (Matrix.vecMul c M) M⁻¹ := (Matrix.vecMul_vecMul c M M⁻¹).symm
      _ = Matrix.vecMul 0 M⁻¹ := by rw [hv]
      _ = 0 := by simp
  intro i
  exact congrFun hc0 i

/-- Fast congruence-lifting of `det ≠ 0 mod p` from `ZMod p` to `ℤ_[p]` via `RingHom.map_det`
(strictly zero `r!` expansion — crucial for `11×11`). -/
theorem matrix_det_not_dvd_p_of_toZMod_det_ne_zero
    {p r : ℕ} [Fact p.Prime]
    (M : Matrix (Fin r) (Fin r) ℤ_[p])
    (A : Matrix (Fin r) (Fin r) (ZMod p))
    (hcongr : ∀ i j : Fin r, PadicInt.toZMod (M i j) = A i j)
    (hdet : A.det ≠ 0) :
    ¬ ((p : ℤ_[p]) ∣ M.det) := by
  rw [← toZMod_eq_zero_iff_dvd_p]
  have hmap : M.map PadicInt.toZMod = A := Matrix.ext fun i j => hcongr i j
  have hdet_map : PadicInt.toZMod M.det = A.det := by
    rw [RingHom.map_det (PadicInt.toZMod (p := p)) M]
    exact congrArg Matrix.det hmap
  rw [hdet_map]
  exact hdet

/-- Exact `v_p(det(p • M)) = r` in `ℤ_[p]` whenever `M mod p` is invertible over `ZMod p`. -/
theorem matrix_smul_p_det_val_eq
    {p r : ℕ} [Fact p.Prime]
    (M : Matrix (Fin r) (Fin r) ℤ_[p])
    (A : Matrix (Fin r) (Fin r) (ZMod p))
    (hcongr : ∀ i j : Fin r, PadicInt.toZMod (M i j) = A i j)
    (hdet : A.det ≠ 0) :
    (p : ℤ_[p]) ^ r ∣ ((p : ℤ_[p]) • M).det ∧ ¬ ((p : ℤ_[p]) ^ (r + 1) ∣ ((p : ℤ_[p]) • M).det) := by
  have hscale : ((p : ℤ_[p]) • M).det = (p : ℤ_[p]) ^ r * M.det := by
    simp
  rw [hscale]
  refine ⟨dvd_mul_right _ _, ?_⟩
  intro h
  have hndvd := matrix_det_not_dvd_p_of_toZMod_det_ne_zero M A hcongr hdet
  apply hndvd
  obtain ⟨q, hq⟩ := h
  refine ⟨q, mul_left_cancel₀ (pow_ne_zero r (prime_cast_ne_zero p)) ?_⟩
  rw [pow_succ] at hq
  linear_combination hq

/-- Nonvanishing of `det` over `ℚ_[p]` for a scaled `r×r` minor `p • M` lifting `A : GL_r(ZMod p)`. -/
theorem matrix_smul_p_det_ne_zero_of_congr
    {p r : ℕ} [Fact p.Prime]
    (M : Matrix (Fin r) (Fin r) ℤ_[p])
    (A : Matrix (Fin r) (Fin r) (ZMod p))
    (hcongr : ∀ i j : Fin r, PadicInt.toZMod (M i j) = A i j)
    (hdet : A.det ≠ 0) :
    (Matrix.of (fun i j : Fin r => (p : ℚ_[p]) * (M i j : ℚ_[p]))).det ≠ 0 := by
  have hndvd := matrix_det_not_dvd_p_of_toZMod_det_ne_zero M A hcongr hdet
  have hMne : M.det ≠ 0 := fun hz => hndvd (by rw [hz]; exact dvd_zero _)
  let coeHom : ℤ_[p] →+* ℚ_[p] :=
    { toFun := fun x => (x : ℚ_[p])
      map_one' := rfl
      map_mul' := fun _ _ => rfl
      map_zero' := rfl
      map_add' := fun _ _ => rfl }
  have hmat : Matrix.of (fun i j : Fin r => (p : ℚ_[p]) * (M i j : ℚ_[p])) =
      (p : ℚ_[p]) • M.map coeHom := Matrix.ext fun i j => rfl
  rw [hmat, Matrix.det_smul, Fintype.card_fin]
  refine mul_ne_zero (pow_ne_zero r (prime_q_ne_zero p)) ?_
  have hdet_eq : (M.map coeHom).det = coeHom M.det := (RingHom.map_det coeHom M).symm
  rw [hdet_eq]
  exact PadicInt.coe_ne_zero.mpr hMne

/-- General rank-exactness theorem from a scaled `r×r` minor lifting an invertible `ZMod p` matrix. -/
theorem linearIndependent_of_scaled_minor_congr
    {p g r : ℕ} [Fact p.Prime] {J : Type*} [AddCommGroup J]
    (L : J →+ (Fin g → ℚ_[p])) (D : Fin r → J) (cols : Fin r → Fin g)
    (M : Matrix (Fin r) (Fin r) ℤ_[p])
    (A : Matrix (Fin r) (Fin r) (ZMod p))
    (hscale : ∀ i j : Fin r, L (D i) (cols j) = (p : ℚ_[p]) * (M i j : ℚ_[p]))
    (hcongr : ∀ i j : Fin r, PadicInt.toZMod (M i j) = A i j)
    (hdet : A.det ≠ 0) :
    LinearIndependent ℤ D := by
  refine linearIndependent_of_minor_det_ne_zero L D cols ?_
  have hmat : Matrix.of (fun i j : Fin r => L (D i) (cols j)) =
      Matrix.of (fun i j : Fin r => (p : ℚ_[p]) * (M i j : ℚ_[p])) :=
    Matrix.ext fun i j => hscale i j
  rw [hmat]
  exact matrix_smul_p_det_ne_zero_of_congr M A hcongr hdet

def dotList : List ℤ → List ℤ → ℤ
  | a :: as, b :: bs => a * b + dotList as bs
  | _, _ => 0

def evalMod (p : ℕ) (cs : List ℤ) (u : ZMod p) : ZMod p :=
  match cs with
  | [] => 0
  | c :: rest => (c : ZMod p) + u * evalMod p rest u

theorem evalMod_append (p : ℕ) (a b : List ℤ) (u : ZMod p) :
    evalMod p (a ++ b) u = evalMod p a u + u ^ a.length * evalMod p b u := by
  induction a with
  | nil => simp [evalMod]
  | cons c rest ih => simp [evalMod, ih, pow_succ]; ring

/-! ### Section 2: Universal odd-prime `invSqrtSeries` and Goormaghtigh curve power series -/

theorem not_dvd_four_of_odd_prime {p : ℕ} [hp : Fact p.Prime] (hp2 : p ≠ 2) : ¬ p ∣ 4 := by
  intro h
  have h2 : p ∣ 2 := hp.out.dvd_of_dvd_pow (show p ∣ 2 ^ 2 by norm_num; exact h)
  rcases (Nat.dvd_prime Nat.prime_two).mp h2 with h1 | hEq
  · exact hp.out.ne_one h1
  · exact hp2 hEq

noncomputable def inv4 (p : ℕ) [Fact p.Prime] (hp2 : p ≠ 2) : ℤ_[p] :=
  ↑(isUnit_natCast_of_not_dvd (p := p) (m := 4) (not_dvd_four_of_odd_prime hp2)).unit⁻¹

theorem four_mul_inv4 (p : ℕ) [Fact p.Prime] (hp2 : p ≠ 2) :
    (4 : ℤ_[p]) * inv4 p hp2 = 1 :=
  (isUnit_natCast_of_not_dvd (p := p) (m := 4) (not_dvd_four_of_odd_prime hp2)).mul_val_inv

noncomputable def binomHalfNeg (p : ℕ) [Fact p.Prime] (hp2 : p ≠ 2) (m : ℕ) : ℤ_[p] :=
  (-1 : ℤ_[p]) ^ m * (Nat.choose (2 * m) m : ℤ_[p]) * (inv4 p hp2) ^ m

theorem binomHalfNeg_zero (p : ℕ) [Fact p.Prime] (hp2 : p ≠ 2) :
    binomHalfNeg p hp2 0 = 1 := by
  simp [binomHalfNeg]

private theorem succ_mul_choose_two_mul_succ (m : ℕ) :
    (m + 1) * Nat.choose (2 * (m + 1)) (m + 1) = (4 * m + 2) * Nat.choose (2 * m) m := by
  have h1 : (2 * m + 2) * Nat.choose (2 * m + 1) m = (m + 1) * Nat.choose (2 * m + 2) (m + 1) := by
    simpa [mul_comm, add_assoc] using Nat.add_one_mul_choose_eq (2 * m + 1) m
  have h2 : (2 * m + 1) * Nat.choose (2 * m) m = (m + 1) * Nat.choose (2 * m + 1) (m + 1) := by
    simpa [mul_comm] using Nat.add_one_mul_choose_eq (2 * m) m
  have hsym : Nat.choose (2 * m + 1) (m + 1) = Nat.choose (2 * m + 1) m :=
    Nat.choose_symm_of_eq_add (n := 2 * m + 1) (a := m + 1) (b := m) (by omega)
  rw [hsym] at h2
  have heq : 2 * (m + 1) = 2 * m + 2 := by ring
  rw [heq]
  have h3 : (m + 1) * ((m + 1) * Nat.choose (2 * m + 2) (m + 1)) =
      (m + 1) * ((4 * m + 2) * Nat.choose (2 * m) m) := by
    calc (m + 1) * ((m + 1) * Nat.choose (2 * m + 2) (m + 1))
        = (m + 1) * ((2 * m + 2) * Nat.choose (2 * m + 1) m) := by rw [h1]
      _ = (2 * m + 2) * ((m + 1) * Nat.choose (2 * m + 1) m) := by ring
      _ = (2 * m + 2) * ((2 * m + 1) * Nat.choose (2 * m) m) := by rw [← h2]
      _ = (m + 1) * ((4 * m + 2) * Nat.choose (2 * m) m) := by ring
  exact Nat.eq_of_mul_eq_mul_left (Nat.succ_pos m) h3

theorem binomHalfNeg_recurrence (p : ℕ) [Fact p.Prime] (hp2 : p ≠ 2) (m : ℕ) :
    2 * ((m : ℤ_[p]) + 1) * binomHalfNeg p hp2 (m + 1)
      + (2 * (m : ℤ_[p]) + 1) * binomHalfNeg p hp2 m = 0 := by
  unfold binomHalfNeg
  have hnat : ((m : ℤ_[p]) + 1) * (Nat.choose (2 * (m + 1)) (m + 1) : ℤ_[p]) =
      (4 * (m : ℤ_[p]) + 2) * (Nat.choose (2 * m) m : ℤ_[p]) := by
    exact_mod_cast succ_mul_choose_two_mul_succ m
  have h4 := four_mul_inv4 p hp2
  calc 2 * ((m : ℤ_[p]) + 1) *
        ((-1 : ℤ_[p]) ^ (m + 1) * (Nat.choose (2 * (m + 1)) (m + 1) : ℤ_[p]) * (inv4 p hp2) ^ (m + 1))
      + (2 * (m : ℤ_[p]) + 1) * ((-1 : ℤ_[p]) ^ m * (Nat.choose (2 * m) m : ℤ_[p]) * (inv4 p hp2) ^ m)
      = -2 * (-1 : ℤ_[p]) ^ m * (inv4 p hp2) ^ m * inv4 p hp2 *
          (((m : ℤ_[p]) + 1) * (Nat.choose (2 * (m + 1)) (m + 1) : ℤ_[p]))
        + (2 * (m : ℤ_[p]) + 1) * (-1 : ℤ_[p]) ^ m *
          (Nat.choose (2 * m) m : ℤ_[p]) * (inv4 p hp2) ^ m := by
          rw [pow_succ, pow_succ]; ring
    _ = -2 * (-1 : ℤ_[p]) ^ m * (inv4 p hp2) ^ m * inv4 p hp2 *
          ((4 * (m : ℤ_[p]) + 2) * (Nat.choose (2 * m) m : ℤ_[p]))
        + (2 * (m : ℤ_[p]) + 1) * (-1 : ℤ_[p]) ^ m *
          (Nat.choose (2 * m) m : ℤ_[p]) * (inv4 p hp2) ^ m := by rw [hnat]
    _ = (1 - (4 : ℤ_[p]) * inv4 p hp2) *
          ((2 * (m : ℤ_[p]) + 1) * (-1 : ℤ_[p]) ^ m *
            (Nat.choose (2 * m) m : ℤ_[p]) * (inv4 p hp2) ^ m) := by ring
    _ = 0 := by rw [h4]; ring

noncomputable def invSqrtSeries (p : ℕ) [Fact p.Prime] (hp2 : p ≠ 2) : PowerSeries ℤ_[p] :=
  PowerSeries.mk (binomHalfNeg p hp2)

theorem invSqrtSeries_constantCoeff (p : ℕ) [Fact p.Prime] (hp2 : p ≠ 2) :
    PowerSeries.constantCoeff (invSqrtSeries p hp2) = 1 := by
  rw [invSqrtSeries, PowerSeries.constantCoeff_mk, binomHalfNeg_zero]

theorem invSqrtSeries_diffeq (p : ℕ) [Fact p.Prime] (hp2 : p ≠ 2) :
    (2 : PowerSeries ℤ_[p]) * (1 + PowerSeries.X) *
        PowerSeries.derivative (invSqrtSeries p hp2)
      + invSqrtSeries p hp2 = 0 := by
  ext n
  have hd : ∀ k : ℕ,
      PowerSeries.coeff k (PowerSeries.derivative (invSqrtSeries p hp2)) =
        ((k : ℤ_[p]) + 1) * binomHalfNeg p hp2 (k + 1) := by
    intro k
    simp [invSqrtSeries, PowerSeries.coeff_derivative, mul_comm]
  have hrew : (2 : PowerSeries ℤ_[p]) * (1 + PowerSeries.X) *
        PowerSeries.derivative (invSqrtSeries p hp2) =
      2 * PowerSeries.derivative (invSqrtSeries p hp2) +
        2 * (PowerSeries.X * PowerSeries.derivative (invSqrtSeries p hp2)) := by ring
  rw [map_add, map_zero, hrew, map_add,
    show (2 : PowerSeries ℤ_[p]) = PowerSeries.C (2 : ℤ_[p]) from (map_ofNat _ 2).symm,
    PowerSeries.coeff_C_mul, PowerSeries.coeff_C_mul,
    show PowerSeries.coeff n (invSqrtSeries p hp2) = binomHalfNeg p hp2 n from
      PowerSeries.coeff_mk n (binomHalfNeg p hp2)]
  cases n with
  | zero =>
    rw [PowerSeries.coeff_zero_X_mul, hd 0]
    simpa [binomHalfNeg_zero] using binomHalfNeg_recurrence p hp2 0
  | succ m =>
    rw [PowerSeries.coeff_succ_X_mul, hd (m + 1), hd m]
    have hrec := binomHalfNeg_recurrence p hp2 (m + 1)
    push_cast at hrec ⊢
    linear_combination hrec

/-- Universal binomial identity `(1 + X) * ((1 + X)^(-1/2))^2 = 1` in `ℤ_[p]⟦X⟧`. -/
theorem one_add_X_mul_invSqrtSeries_sq (p : ℕ) [Fact p.Prime] (hp2 : p ≠ 2) :
    (1 + PowerSeries.X) * (invSqrtSeries p hp2) ^ 2 = 1 := by
  set S : PowerSeries ℤ_[p] := invSqrtSeries p hp2 with hS_def
  set g : PowerSeries ℤ_[p] := (1 + PowerSeries.X) * S ^ 2 with hg_def
  have hdg : PowerSeries.derivative g = 0 := by
    rw [hg_def]
    calc PowerSeries.derivative ((1 + PowerSeries.X) * S ^ 2)
        = (PowerSeries.derivative (1 + PowerSeries.X)) * S ^ 2 +
            (1 + PowerSeries.X) * PowerSeries.derivative (S ^ 2) := by
            rw [Derivation.leibniz, smul_eq_mul, smul_eq_mul]
            ring
      _ = 1 * S ^ 2 +
            (1 + PowerSeries.X) * ((2 : PowerSeries ℤ_[p]) * S * PowerSeries.derivative S) := by
            have hd1 : PowerSeries.derivative (1 + PowerSeries.X : PowerSeries ℤ_[p]) = 1 := by
              simp [map_add]
            have hdsq : PowerSeries.derivative (S ^ 2) =
                (2 : PowerSeries ℤ_[p]) * S * PowerSeries.derivative S := by
              rw [sq, Derivation.leibniz, smul_eq_mul]
              ring
            rw [hd1, hdsq]
      _ = S * ((2 : PowerSeries ℤ_[p]) * (1 + PowerSeries.X) * PowerSeries.derivative S + S) := by
            ring
      _ = 0 := by rw [hS_def, invSqrtSeries_diffeq p hp2, mul_zero]
  ext n
  cases n with
  | zero =>
    simp only [PowerSeries.coeff_zero_eq_constantCoeff]
    rw [hg_def, map_mul, map_pow, map_add, map_one, PowerSeries.constantCoeff_X,
      hS_def, invSqrtSeries_constantCoeff]
    ring
  | succ k =>
    have hcoeff0 : PowerSeries.coeff k (PowerSeries.derivative g) = 0 := by
      rw [hdg, map_zero]
    rw [PowerSeries.coeff_derivative] at hcoeff0
    have hnat_ne : ((k : ℤ_[p]) + 1) ≠ 0 := by
      have hq : (((k + 1 : ℕ) : ℚ_[p])) ≠ 0 := Nat.cast_ne_zero.mpr (Nat.succ_ne_zero k)
      intro h0
      apply hq
      have := congrArg (fun x : ℤ_[p] => (x : ℚ_[p])) h0
      simpa using this
    have : PowerSeries.coeff (k + 1) g = 0 :=
      (mul_eq_zero.mp (by simpa [mul_comm] using hcoeff0)).resolve_left hnat_ne
    rw [this, PowerSeries.coeff_one, ite_eq_right (Nat.succ_ne_zero k)]

noncomputable def hSeriesG (p : ℕ) [Fact p.Prime] (hp2 : p ≠ 2) (t : ℕ) : PowerSeries ℤ_[p] :=
  ∑ j ∈ Finset.range (2 * t - 1), PowerSeries.C ((inv4 p hp2) ^ j) * PowerSeries.X ^ (j + 1)

noncomputable def fSeriesG (p : ℕ) [Fact p.Prime] (t : ℕ) : PowerSeries ℤ_[p] :=
  (4 : PowerSeries ℤ_[p]) ^ (2 * t - 2) +
    ∑ j ∈ Finset.range (2 * t - 1), (4 : PowerSeries ℤ_[p]) ^ (2 * t - 2 - j) * PowerSeries.X ^ (j + 1)

theorem fSeriesG_eq (p : ℕ) [Fact p.Prime] (hp2 : p ≠ 2) (t : ℕ) :
    fSeriesG p t = (4 : PowerSeries ℤ_[p]) ^ (2 * t - 2) * (1 + hSeriesG p hp2 t) := by
  have hc4 : (4 : PowerSeries ℤ_[p]) * PowerSeries.C (inv4 p hp2) = 1 := by
    rw [show (4 : PowerSeries ℤ_[p]) = PowerSeries.C (4 : ℤ_[p]) from (map_ofNat _ 4).symm,
      ← map_mul, four_mul_inv4 p hp2, map_one]
  unfold fSeriesG hSeriesG
  rw [mul_add, mul_one, Finset.mul_sum]
  congr 1
  refine Finset.sum_congr rfl fun j hj => ?_
  have hj_le : j ≤ 2 * t - 2 := by
    have := Finset.mem_range.mp hj
    omega
  have hsplit : (4 : PowerSeries ℤ_[p]) ^ (2 * t - 2) =
      (4 : PowerSeries ℤ_[p]) ^ (2 * t - 2 - j) * (4 : PowerSeries ℤ_[p]) ^ j := by
    rw [← pow_add, Nat.sub_add_cancel hj_le]
  rw [hsplit, map_pow]
  calc (4 : PowerSeries ℤ_[p]) ^ (2 * t - 2 - j) * PowerSeries.X ^ (j + 1)
      = (4 : PowerSeries ℤ_[p]) ^ (2 * t - 2 - j) *
          (((4 : PowerSeries ℤ_[p]) * PowerSeries.C (inv4 p hp2)) ^ j) *
          PowerSeries.X ^ (j + 1) := by rw [hc4, one_pow, mul_one]
    _ = (4 : PowerSeries ℤ_[p]) ^ (2 * t - 2 - j) * (4 : PowerSeries ℤ_[p]) ^ j *
          (PowerSeries.C (inv4 p hp2) ^ j * PowerSeries.X ^ (j + 1)) := by
          rw [mul_pow]; ring

theorem hSeriesG_constantCoeff (p : ℕ) [Fact p.Prime] (hp2 : p ≠ 2) (t : ℕ) :
    PowerSeries.constantCoeff (hSeriesG p hp2 t) = 0 := by
  unfold hSeriesG
  rw [map_sum]
  refine Finset.sum_eq_zero fun j _ => ?_
  simp [zero_pow (Nat.succ_ne_zero j)]

theorem hasSubst_hSeriesG (p : ℕ) [Fact p.Prime] (hp2 : p ≠ 2) (t : ℕ) :
    PowerSeries.HasSubst (hSeriesG p hp2 t) :=
  PowerSeries.HasSubst.of_constantCoeff_zero (hSeriesG_constantCoeff p hp2 t)

noncomputable def sPosG (p : ℕ) [Fact p.Prime] (hp2 : p ≠ 2) (t : ℕ) : PowerSeries ℤ_[p] :=
  (invSqrtSeries p hp2).subst (hSeriesG p hp2 t)

theorem fSeriesG_mul_sPosG_sq (p : ℕ) [Fact p.Prime] (hp2 : p ≠ 2) (t : ℕ) :
    fSeriesG p t * (sPosG p hp2 t) ^ 2 = (4 : PowerSeries ℤ_[p]) ^ (2 * t - 2) := by
  have hs := hasSubst_hSeriesG p hp2 t
  have hsub : (1 + hSeriesG p hp2 t) * (sPosG p hp2 t) ^ 2 = 1 := by
    have h1 := congrArg (PowerSeries.subst (hSeriesG p hp2 t))
      (one_add_X_mul_invSqrtSeries_sq p hp2)
    rw [PowerSeries.subst_mul hs, PowerSeries.subst_add hs, PowerSeries.subst_pow hs,
      PowerSeries.subst_X hs,
      show (1 : PowerSeries ℤ_[p]) = PowerSeries.C (1 : ℤ_[p]) from (map_one _).symm,
      PowerSeries.subst_C (1 : ℤ_[p])] at h1
    change (1 + hSeriesG p hp2 t) * (sPosG p hp2 t) ^ 2 = 1 at h1
    exact h1
  rw [fSeriesG_eq p hp2 t, mul_assoc, hsub, mul_one]

theorem fSeriesG_mul_sNegG_sq (p : ℕ) [Fact p.Prime] (hp2 : p ≠ 2) (t : ℕ) :
    fSeriesG p t * (-(sPosG p hp2 t)) ^ 2 = (4 : PowerSeries ℤ_[p]) ^ (2 * t - 2) := by
  simpa using fSeriesG_mul_sPosG_sq p hp2 t

theorem sPosG_constantCoeff (p : ℕ) [Fact p.Prime] (hp2 : p ≠ 2) (t : ℕ) :
    PowerSeries.constantCoeff (sPosG p hp2 t) = 1 := by
  change MvPowerSeries.constantCoeff
      (PowerSeries.subst (hSeriesG p hp2 t) (invSqrtSeries p hp2)) = 1
  rw [PowerSeries.constantCoeff_subst (hasSubst_hSeriesG p hp2 t)]
  have hsum :
      (∑ᶠ d : ℕ, (PowerSeries.coeff d (invSqrtSeries p hp2)) •
        MvPowerSeries.constantCoeff ((hSeriesG p hp2 t) ^ d)) =
        PowerSeries.coeff 0 (invSqrtSeries p hp2) := by
    rw [finsum_eq_single _ 0]
    · simp
    · intro d hd
      rw [map_pow,
        show MvPowerSeries.constantCoeff (hSeriesG p hp2 t) = 0 from hSeriesG_constantCoeff p hp2 t,
        zero_pow hd, smul_zero]
  rw [hsum, PowerSeries.coeff_zero_eq_constantCoeff, invSqrtSeries_constantCoeff]

noncomputable def omegaPosG (p : ℕ) [Fact p.Prime] (hp2 : p ≠ 2) (t i k : ℕ) : ℤ_[p] :=
  PowerSeries.coeff k (PowerSeries.X ^ i * sPosG p hp2 t)

noncomputable def omegaNegG (p : ℕ) [Fact p.Prime] (hp2 : p ≠ 2) (t i k : ℕ) : ℤ_[p] :=
  -omegaPosG p hp2 t i k

theorem omegaPosG_zero_zero (p : ℕ) [Fact p.Prime] (hp2 : p ≠ 2) (t : ℕ) :
    omegaPosG p hp2 t 0 0 = 1 := by
  unfold omegaPosG
  rw [pow_zero, one_mul, PowerSeries.coeff_zero_eq_constantCoeff, sPosG_constantCoeff]

theorem omegaPosG_pos_zero (p : ℕ) [Fact p.Prime] (hp2 : p ≠ 2) (t : ℕ) {i : ℕ} (hi : 0 < i) :
    omegaPosG p hp2 t i 0 = 0 := by
  unfold omegaPosG
  rw [PowerSeries.coeff_zero_eq_constantCoeff, map_mul, map_pow, PowerSeries.constantCoeff_X,
    zero_pow hi.ne', zero_mul]

theorem omegaNegG_zero_zero (p : ℕ) [Fact p.Prime] (hp2 : p ≠ 2) (t : ℕ) :
    omegaNegG p hp2 t 0 0 = -1 := by
  unfold omegaNegG; rw [omegaPosG_zero_zero]

theorem omegaNegG_pos_zero (p : ℕ) [Fact p.Prime] (hp2 : p ≠ 2) (t : ℕ) {i : ℕ} (hi : 0 < i) :
    omegaNegG p hp2 t i 0 = 0 := by
  unfold omegaNegG; rw [omegaPosG_pos_zero p hp2 t hi, neg_zero]

theorem two_mul_omegaPosG_zero_one (p : ℕ) [Fact p.Prime] (hp2 : p ≠ 2) {t : ℕ} (ht : 1 ≤ t) :
    (2 : ℤ_[p]) * omegaPosG p hp2 t 0 1 = -1 := by
  set S := sPosG p hp2 t with hS_def
  set F := fSeriesG p t with hF_def
  have hpos : 0 < 2 * t - 1 := by omega
  have hc1 := congrArg (PowerSeries.coeff 1) (fSeriesG_mul_sPosG_sq p hp2 t)
  have hpowC : ((4 : PowerSeries ℤ_[p]) ^ (2 * t - 2)) =
      PowerSeries.C ((4 : ℤ_[p]) ^ (2 * t - 2)) := by
    rw [map_pow, show (4 : PowerSeries ℤ_[p]) = PowerSeries.C (4 : ℤ_[p]) from (map_ofNat _ 4).symm]
  have h1 : PowerSeries.coeff 1 ((4 : PowerSeries ℤ_[p]) ^ (2 * t - 2)) = 0 := by
    rw [hpowC, PowerSeries.coeff_C, ite_eq_right (by decide)]
  rw [h1, PowerSeries.coeff_one_mul] at hc1
  have hfs0 : PowerSeries.constantCoeff F = (4 : ℤ_[p]) ^ (2 * t - 2) := by
    rw [hF_def]; unfold fSeriesG
    rw [map_add, hpowC, PowerSeries.constantCoeff_C, map_sum,
      Finset.sum_eq_zero (fun j _ => by simp [zero_pow (Nat.succ_ne_zero j)]), add_zero]
  have hfs1 : PowerSeries.coeff 1 F = (4 : ℤ_[p]) ^ (2 * t - 2) := by
    rw [hF_def]; unfold fSeriesG
    rw [map_add, hpowC, PowerSeries.coeff_C, ite_eq_right (by decide), zero_add, map_sum,
      Finset.sum_eq_single 0]
    · simp only [Nat.sub_zero, zero_add, pow_one,
        show (4 : PowerSeries ℤ_[p]) ^ (2 * t - 2) = PowerSeries.C ((4 : ℤ_[p]) ^ (2 * t - 2)) from hpowC,
        PowerSeries.coeff_C_mul, PowerSeries.coeff_X, ite_true, mul_one]
    · intro j _ hj
      rw [show (4 : PowerSeries ℤ_[p]) ^ (2 * t - 2 - j) =
            PowerSeries.C ((4 : ℤ_[p]) ^ (2 * t - 2 - j)) by
            rw [map_pow, show (4 : PowerSeries ℤ_[p]) = PowerSeries.C (4 : ℤ_[p]) from (map_ofNat _ 4).symm],
        PowerSeries.coeff_C_mul, PowerSeries.coeff_X_pow, ite_eq_right (by omega), mul_zero]
    · intro h0; exact absurd (Finset.mem_range.mpr hpos) h0
  have hs0 : PowerSeries.constantCoeff (S ^ 2) = 1 := by
    rw [map_pow, hS_def, sPosG_constantCoeff, one_pow]
  have hs1 : PowerSeries.coeff 1 (S ^ 2) = 2 * omegaPosG p hp2 t 0 1 := by
    rw [sq, PowerSeries.coeff_one_mul, hS_def, sPosG_constantCoeff]
    have : PowerSeries.coeff 1 (sPosG p hp2 t) = omegaPosG p hp2 t 0 1 := by
      unfold omegaPosG; simp
    rw [this]; ring
  rw [hfs0, hfs1, hs0, hs1] at hc1
  have h4ne : ((4 : ℤ_[p]) ^ (2 * t - 2)) ≠ 0 := by
    intro h0
    have := congrArg (fun x : ℤ_[p] => (x : ℚ_[p])) h0
    have hq : ((4 : ℚ_[p]) ^ (2 * t - 2)) = 0 := by simp at this
    exact pow_ne_zero _ (by norm_num : (4 : ℚ_[p]) ≠ 0) hq
  exact mul_left_cancel₀ h4ne (by linear_combination hc1)

/-! ### Section 3: Universal `tinyIntegral` core & constructive Strassmann bridge (`p ≥ 5`) -/

noncomputable def termInt {p : ℕ} [Fact p.Prime] (c : ℕ → ℤ_[p]) (k : ℕ) (u : ℤ_[p]) : ℚ_[p] :=
  (c k : ℚ_[p]) * ((p : ℚ_[p]) * (u : ℚ_[p])) ^ (k + 1) / ((k + 1 : ℕ) : ℚ_[p])

noncomputable def tinyIntegral {p : ℕ} [Fact p.Prime] (c : ℕ → ℤ_[p]) (u : ℤ_[p]) : ℚ_[p] :=
  ∑' k : ℕ, termInt c k u

theorem termInt_zero {p : ℕ} [Fact p.Prime] (c : ℕ → ℤ_[p]) (u : ℤ_[p]) :
    termInt c 0 u = (c 0 : ℚ_[p]) * (p : ℚ_[p]) * (u : ℚ_[p]) := by
  unfold termInt; simp [mul_assoc]

private theorem add_three_le_five_pow : ∀ v : ℕ, 1 ≤ v → v + 3 ≤ 5 ^ v
  | 0, hv => by omega
  | 1, _ => by norm_num
  | v + 2, _ => by
    have ih := add_three_le_five_pow (v + 1) (by omega)
    have hpow : 5 ^ (v + 2) = 5 * 5 ^ (v + 1) := by ring
    omega

private theorem tail_exp_ge_two {p n : ℕ} (hp5 : 5 ≤ p) (hn : 2 ≤ n) :
    2 ≤ n - padicValNat p n := by
  set v := padicValNat p n
  by_cases hv : v = 0
  · omega
  · have hv1 : 1 ≤ v := Nat.pos_of_ne_zero hv
    have hle : p ^ v ≤ n := Nat.le_of_dvd (by omega) pow_padicValNat_dvd
    have h5le : 5 ^ v ≤ p ^ v := Nat.pow_le_pow_left hp5 v
    have hbound := add_three_le_five_pow v hv1
    omega

private theorem two_mul_le_five_pow : ∀ v : ℕ, 2 * v ≤ 5 ^ v
  | 0 => by norm_num
  | v + 1 => by
    have ih := two_mul_le_five_pow v
    have hpos : 1 ≤ 5 ^ v := Nat.one_le_pow v 5 (by norm_num)
    have hpow : 5 ^ (v + 1) = 5 * 5 ^ v := by ring
    omega

private theorem tail_exp_ge_of_ge_two_mul {p B k : ℕ} [_hp : Fact p.Prime]
    (hp5 : 5 ≤ p) (hk : 2 * B ≤ k) :
    B ≤ (k + 1) - padicValNat p (k + 1) := by
  set n := k + 1
  set v := padicValNat p n
  have h5v : 2 * v ≤ 5 ^ v := two_mul_le_five_pow v
  have hpv : 5 ^ v ≤ n :=
    le_trans (Nat.pow_le_pow_left hp5 v) (Nat.le_of_dvd (Nat.succ_pos k) pow_padicValNat_dvd)
  omega

private theorem natCast_factor_padicVal {p k : ℕ} [Fact p.Prime] (hk : k ≠ 0) :
    ∃ u : ℤ_[p]ˣ, (k : ℤ_[p]) = (p : ℤ_[p]) ^ padicValNat p k * (u : ℤ_[p]) := by
  set v := padicValNat p k
  obtain ⟨m, hm⟩ := pow_padicValNat_dvd (p := p) (n := k)
  have hndvd : ¬ p ∣ m := by
    intro hpm
    have hpdvd : p ^ (v + 1) ∣ k := by
      rw [hm, pow_succ]
      exact mul_dvd_mul_left (p ^ v) hpm
    have hle : v + 1 ≤ v := (padicValNat_dvd_iff_le hk).mp hpdvd
    omega
  obtain ⟨u, hu⟩ := isUnit_natCast_of_not_dvd hndvd
  refine ⟨u, ?_⟩
  have hcast : (k : ℤ_[p]) = (p : ℤ_[p]) ^ v * (m : ℤ_[p]) := by
    rw [hm]; push_cast; ring
  rw [hcast, hu]

private theorem termInt_in_ideal_pow {p : ℕ} [hp : Fact p.Prime]
    (c : ℕ → ℤ_[p]) (k : ℕ) (u : ℤ_[p]) :
    ∃ t : ℤ_[p],
      (t : ℚ_[p]) = termInt c k u ∧
      (p : ℤ_[p]) ^ ((k + 1) - padicValNat p (k + 1)) * u ^ (k + 1) ∣ t := by
  set n := k + 1
  set v := padicValNat p n
  have hn0 : n ≠ 0 := Nat.succ_ne_zero k
  have hv_le : v ≤ n := by
    have hpow_le : p ^ v ≤ n := Nat.le_of_dvd (Nat.pos_of_ne_zero hn0) pow_padicValNat_dvd
    have hv_lt : v < p ^ v := Nat.lt_pow_self hp.out.one_lt
    omega
  obtain ⟨w, hw⟩ := natCast_factor_padicVal (p := p) hn0
  refine ⟨(p : ℤ_[p]) ^ (n - v) * u ^ n * (c k * (w⁻¹ : ℤ_[p]ˣ)), ?_, dvd_mul_right _ _⟩
  have hpq : (p : ℚ_[p]) ≠ 0 := prime_q_ne_zero p
  have hwq : ((w : ℤ_[p]) : ℚ_[p]) ≠ 0 := fun h => w.ne_zero (Subtype.ext h)
  have hnq : (n : ℚ_[p]) = (p : ℚ_[p]) ^ v * ((w : ℤ_[p]) : ℚ_[p]) := by
    have := congrArg (fun x : ℤ_[p] => (x : ℚ_[p])) hw
    simpa using this
  have hsplit : (p : ℚ_[p]) ^ n = (p : ℚ_[p]) ^ (n - v) * (p : ℚ_[p]) ^ v := by
    rw [← pow_add, Nat.sub_add_cancel hv_le]
  have hw_inv : (((w⁻¹ : ℤ_[p]ˣ) : ℤ_[p]) : ℚ_[p]) * ((w : ℤ_[p]) : ℚ_[p]) = 1 := by
    change (((w⁻¹ * w : ℤ_[p]ˣ) : ℤ_[p]) : ℚ_[p]) = 1; simp
  unfold termInt
  change ((p : ℚ_[p]) ^ (n - v) * (u : ℚ_[p]) ^ n *
      ((c k : ℚ_[p]) * (((w⁻¹ : ℤ_[p]ˣ) : ℤ_[p]) : ℚ_[p]))) =
    (c k : ℚ_[p]) * ((p : ℚ_[p]) * (u : ℚ_[p])) ^ n / (n : ℚ_[p])
  rw [mul_pow, hnq, hsplit]
  field_simp [hpq, hwq]
  linear_combination (c k : ℚ_[p]) * (u : ℚ_[p]) ^ n * hw_inv

private theorem norm_termInt_le_mul_norm_pow {p : ℕ} [Fact p.Prime]
    (c : ℕ → ℤ_[p]) (k : ℕ) (u : ℤ_[p]) :
    ‖termInt c k u‖ ≤ ((p : ℝ)⁻¹) ^ ((k + 1) - padicValNat p (k + 1)) * ‖(u : ℚ_[p])‖ ^ (k + 1) := by
  obtain ⟨t, ht_eq, ht_dvd⟩ := termInt_in_ideal_pow c k u
  rw [← ht_eq]
  have h := norm_le_of_padicInt_dvd ht_dvd
  simpa [norm_mul, norm_pow, norm_pow_p] using h

private theorem norm_termInt_le_inv_p_pow {p B k : ℕ} [Fact p.Prime]
    (hB : B ≤ (k + 1) - padicValNat p (k + 1)) (c : ℕ → ℤ_[p]) (u : ℤ_[p]) :
    ‖termInt c k u‖ ≤ ((p : ℝ)⁻¹) ^ B := by
  have hu1 : ‖(u : ℚ_[p])‖ ^ (k + 1) ≤ 1 := by
    have : ‖(u : ℚ_[p])‖ ≤ 1 := by rw [← PadicInt.norm_def]; exact PadicInt.norm_le_one u
    exact pow_le_one₀ (norm_nonneg _) this
  calc ‖termInt c k u‖
      ≤ ((p : ℝ)⁻¹) ^ ((k + 1) - padicValNat p (k + 1)) * ‖(u : ℚ_[p])‖ ^ (k + 1) :=
        norm_termInt_le_mul_norm_pow c k u
    _ ≤ ((p : ℝ)⁻¹) ^ ((k + 1) - padicValNat p (k + 1)) * 1 :=
        mul_le_mul_of_nonneg_left hu1 (by positivity)
    _ = ((p : ℝ)⁻¹) ^ ((k + 1) - padicValNat p (k + 1)) := mul_one _
    _ ≤ ((p : ℝ)⁻¹) ^ B := inv_p_pow_le hB

private theorem norm_termInt_le_p_sq_mul_u {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    {k : ℕ} (hk : 1 ≤ k) (c : ℕ → ℤ_[p]) (u : ℤ_[p]) :
    ‖termInt c k u‖ ≤ ‖(((p : ℤ_[p]) ^ 2 * u : ℤ_[p]) : ℚ_[p])‖ := by
  have h2 : 2 ≤ (k + 1) - padicValNat p (k + 1) := tail_exp_ge_two hp5 (by omega)
  have hu_le : ‖(u : ℚ_[p])‖ ^ (k + 1) ≤ ‖(u : ℚ_[p])‖ := by
    have hu1 : ‖(u : ℚ_[p])‖ ≤ 1 := by rw [← PadicInt.norm_def]; exact PadicInt.norm_le_one u
    calc ‖(u : ℚ_[p])‖ ^ (k + 1)
        = ‖(u : ℚ_[p])‖ * ‖(u : ℚ_[p])‖ ^ k := by rw [pow_succ']
      _ ≤ ‖(u : ℚ_[p])‖ * 1 :=
          mul_le_mul_of_nonneg_left (pow_le_one₀ (norm_nonneg _) hu1) (norm_nonneg _)
      _ = ‖(u : ℚ_[p])‖ := mul_one _
  calc ‖termInt c k u‖
      ≤ ((p : ℝ)⁻¹) ^ ((k + 1) - padicValNat p (k + 1)) * ‖(u : ℚ_[p])‖ ^ (k + 1) :=
        norm_termInt_le_mul_norm_pow c k u
    _ ≤ ((p : ℝ)⁻¹) ^ 2 * ‖(u : ℚ_[p])‖ :=
        mul_le_mul (inv_p_pow_le h2) hu_le (by positivity) (by positivity)
    _ = ‖(((p : ℤ_[p]) ^ 2 * u : ℤ_[p]) : ℚ_[p])‖ := by
        push_cast; rw [norm_mul, norm_pow_p]

theorem summable_termInt {p : ℕ} [hp : Fact p.Prime] (hp5 : 5 ≤ p)
    (c : ℕ → ℤ_[p]) (u : ℤ_[p]) :
    Summable (fun k : ℕ => termInt c k u) := by
  refine NonarchimedeanAddGroup.summable_of_tendsto_cofinite_zero ?_
  rw [Nat.cofinite_eq_atTop, Metric.tendsto_atTop]
  intro ε hε
  have hp_inv_lt : (p : ℝ)⁻¹ < 1 :=
    inv_lt_one_of_one_lt₀ (by exact_mod_cast hp.out.one_lt)
  obtain ⟨B, hB⟩ := exists_pow_lt_of_lt_one hε hp_inv_lt
  refine ⟨2 * B, fun k hk => ?_⟩
  rw [dist_zero_right]
  exact lt_of_le_of_lt (norm_termInt_le_inv_p_pow (tail_exp_ge_of_ge_two_mul hp5 hk) c u) hB

private theorem tsum_tail1_in_ideal {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (c : ℕ → ℤ_[p]) (u : ℤ_[p]) :
    ∃ r : ℤ_[p],
      ((p : ℤ_[p]) * r : ℚ_[p]) = ∑' k : ℕ, termInt c (k + 1) u ∧
      (p : ℤ_[p]) * u ∣ r := by
  obtain ⟨t, ht_eq, q, hq⟩ :=
    exists_padicInt_dvd_of_norm_le <|
      IsUltrametricDist.norm_tsum_le_of_forall_le fun k =>
        norm_termInt_le_p_sq_mul_u hp5 (Nat.succ_pos k) c u
  refine ⟨(p : ℤ_[p]) * u * q, ?_, dvd_mul_right _ _⟩
  rw [← ht_eq, hq]; push_cast; ring

noncomputable def R_tiny {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (c : ℕ → ℤ_[p]) (w : ℤ_[p]) : ℤ_[p] :=
  Classical.choose (tsum_tail1_in_ideal hp5 c w)

noncomputable def F_tiny {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (c : ℕ → ℤ_[p]) (w : ℤ_[p]) : ℤ_[p] :=
  c 0 * w + R_tiny hp5 c w

theorem R_tiny_dvd {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (c : ℕ → ℤ_[p]) (w : ℤ_[p]) :
    (p : ℤ_[p]) * w ∣ R_tiny hp5 c w :=
  (Classical.choose_spec (tsum_tail1_in_ideal hp5 c w)).2

theorem R_tiny_zero {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p) (c : ℕ → ℤ_[p]) :
    R_tiny hp5 c 0 = 0 := by
  have h := R_tiny_dvd hp5 c 0
  simpa using h

theorem F_tiny_zero {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p) (c : ℕ → ℤ_[p]) :
    F_tiny hp5 c 0 = 0 := by
  unfold F_tiny; rw [mul_zero, R_tiny_zero, add_zero]

theorem p_mul_F_tiny_eq_tinyIntegral {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (c : ℕ → ℤ_[p]) (w : ℤ_[p]) :
    (p : ℚ_[p]) * (F_tiny hp5 c w : ℚ_[p]) = tinyIntegral c w := by
  have hspec := (Classical.choose_spec (tsum_tail1_in_ideal hp5 c w)).1
  have hsplit : tinyIntegral c w = termInt c 0 w + ∑' k : ℕ, termInt c (k + 1) w := by
    unfold tinyIntegral; exact (summable_termInt hp5 c w).tsum_eq_zero_add
  rw [hsplit, termInt_zero, ← hspec]
  unfold F_tiny
  change (p : ℚ_[p]) * ((c 0 : ℚ_[p]) * (w : ℚ_[p]) + (R_tiny hp5 c w : ℚ_[p])) =
    (c 0 : ℚ_[p]) * (p : ℚ_[p]) * (w : ℚ_[p]) + (p : ℚ_[p]) * (R_tiny hp5 c w : ℚ_[p])
  ring

theorem F_tiny_eq_zero_of_tinyIntegral_eq_zero {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    {c : ℕ → ℤ_[p]} {w : ℤ_[p]} (h : tinyIntegral c w = 0) :
    F_tiny hp5 c w = 0 := by
  have hmul : (p : ℚ_[p]) * (F_tiny hp5 c w : ℚ_[p]) = 0 := by
    rw [p_mul_F_tiny_eq_tinyIntegral hp5 c w, h]
  have hq : (F_tiny hp5 c w : ℚ_[p]) = 0 :=
    (mul_eq_zero.mp hmul).resolve_left (prime_q_ne_zero p)
  exact Subtype.ext hq

theorem tinyIntegral_linear_comb {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (α β : ℤ_[p]) (a b : ℕ → ℤ_[p]) (u : ℤ_[p]) :
    tinyIntegral (fun k => α * a k + β * b k) u =
      (α : ℚ_[p]) * tinyIntegral a u + (β : ℚ_[p]) * tinyIntegral b u := by
  unfold tinyIntegral
  have hterm : ∀ k : ℕ,
      termInt (fun k => α * a k + β * b k) k u =
        (α : ℚ_[p]) * termInt a k u + (β : ℚ_[p]) * termInt b k u := by
    intro k; unfold termInt; push_cast; ring
  simp_rw [hterm]
  rw [((summable_termInt hp5 a u).mul_left (α : ℚ_[p])).tsum_add
        ((summable_termInt hp5 b u).mul_left (β : ℚ_[p])),
      tsum_mul_left, tsum_mul_left]

theorem tinyIntegral_finset_sum {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    {ι : Type*} (s : Finset ι) (c : ι → ℤ_[p]) (a : ι → ℕ → ℤ_[p]) (u : ℤ_[p]) :
    tinyIntegral (fun k => ∑ i ∈ s, c i * a i k) u =
      ∑ i ∈ s, (c i : ℚ_[p]) * tinyIntegral (a i) u := by
  classical
  induction s using Finset.induction_on with
  | empty =>
    simp only [Finset.sum_empty]
    unfold tinyIntegral; simp [termInt]
  | @insert i s hi ih =>
    have hfun : (fun k => ∑ j ∈ insert i s, c j * a j k) =
        (fun k => c i * a i k + 1 * ∑ j ∈ s, c j * a j k) := by
      ext k; rw [Finset.sum_insert hi, one_mul]
    rw [hfun, tinyIntegral_linear_comb hp5 (c i) 1 (a i) (fun k => ∑ j ∈ s, c j * a j k) u,
      ih, Finset.sum_insert hi]
    simp

theorem tinyIntegral_neg {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (c : ℕ → ℤ_[p]) (u : ℤ_[p]) :
    tinyIntegral (fun k => -c k) u = -tinyIntegral c u := by
  simpa using tinyIntegral_linear_comb hp5 (-1) 0 c (fun _ => 0) u

noncomputable def R_tiny_divP {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (c : ℕ → ℤ_[p]) (w : ℤ_[p]) : ℤ_[p] :=
  w * Classical.choose (R_tiny_dvd hp5 c w)

theorem R_tiny_eq_p_mul_divP {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (c : ℕ → ℤ_[p]) (w : ℤ_[p]) :
    R_tiny hp5 c w = (p : ℤ_[p]) * R_tiny_divP hp5 c w := by
  have hspec := Classical.choose_spec (R_tiny_dvd hp5 c w)
  unfold R_tiny_divP
  linear_combination hspec

noncomputable def F_shift {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (I : ℤ_[p]) (c : ℕ → ℤ_[p]) (w : ℤ_[p]) : ℤ_[p] :=
  I + c 0 * (p : ℤ_[p]) * w + (p : ℤ_[p]) * R_tiny hp5 c w

theorem F_shift_cast_eq {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (I : ℤ_[p]) (c : ℕ → ℤ_[p]) (w : ℤ_[p]) :
    (F_shift hp5 I c w : ℚ_[p]) = (I : ℚ_[p]) + tinyIntegral c w := by
  have h := p_mul_F_tiny_eq_tinyIntegral hp5 c w
  rw [← h]
  unfold F_shift F_tiny
  push_cast
  ring

theorem F_shift_eq_zero_of_add_tinyIntegral_eq_zero {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    {I : ℤ_[p]} {c : ℕ → ℤ_[p]} {w : ℤ_[p]}
    (h : (I : ℚ_[p]) + tinyIntegral c w = 0) :
    F_shift hp5 I c w = 0 := by
  apply Subtype.ext
  change (F_shift hp5 I c w : ℚ_[p]) = 0
  rw [F_shift_cast_eq hp5 I c w, h]

theorem F_shift_eq_p_mul {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (a0 : ℤ_[p]) (c : ℕ → ℤ_[p]) (w : ℤ_[p]) :
    F_shift hp5 ((p : ℤ_[p]) * a0) c w =
      (p : ℤ_[p]) * a0 + (p : ℤ_[p]) * c 0 * w + (p : ℤ_[p]) ^ 2 * R_tiny_divP hp5 c w := by
  unfold F_shift
  rw [R_tiny_eq_p_mul_divP hp5 c w]
  ring

theorem neg_F_shift_eq_p_mul {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (a0 : ℤ_[p]) (c : ℕ → ℤ_[p]) (w : ℤ_[p]) :
    -F_shift hp5 ((p : ℤ_[p]) * a0) c (-w) =
      (p : ℤ_[p]) * (-a0) + (p : ℤ_[p]) * c 0 * w + (p : ℤ_[p]) ^ 2 * (-R_tiny_divP hp5 c (-w)) := by
  rw [F_shift_eq_p_mul hp5 a0 c (-w)]
  ring

/-! ### Section 4: `t = 17` (`C_17`, genus 16, rank 5, **`GRH=1`**, `p = 11`, prec `4` matrix)

**HONESTY NOTE**: `t = 17` is **`GRH=1`** (`t17_selmer` has `certify=0`; no `GRH=0`
class-group closure exists yet).
-/

def f17Q (u : ℚ) : ℚ := fCurveQ 16 u

theorem f17Q_eq_geomCurveQ (u : ℚ) : f17Q u = geomCurveQ 17 u :=
  (geomCurveQ_eq_fCurveQ 16 u).symm

theorem f17Q_ne_zero (u : ℚ) : f17Q u ≠ 0 :=
  fCurveQ_ne_zero 16 (by omega) u

def t17_fcoeffs : List ℤ :=
  [5, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5,
   4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1]

def t17Mod (u : ZMod 11) : ZMod 11 := evalMod 11 t17_fcoeffs u

def t17JCard11 : ℕ := 43132953930433176

theorem t17_orbit_orders_dvd_card :
    21566476965216588 ∣ t17JCard11 ∧ 937672911531156 ∣ t17JCard11 ∧
    3594412827536098 ∣ t17JCard11 ∧ 10783238482608294 ∣ t17JCard11 ∧
    3594412827536098 ∣ t17JCard11 := by
  unfold t17JCard11; norm_num

def t17AffinePts11 : List (ZMod 11 × ZMod 11) :=
  [(0, 4), (0, 7), (1, 2), (1, 9), (4, 4), (4, 7), (9, 5), (9, 6), (10, 5), (10, 6)]

theorem t17Mod_split (u : ZMod 11) :
    t17Mod u =
      evalMod 11 [5, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5] u +
      u ^ 17 * evalMod 11 [4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1] u := by
  unfold t17Mod t17_fcoeffs
  exact evalMod_append 11
    [5, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5]
    [4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1] u

theorem t17AffinePts11_complete :
    t17AffinePts11.length = 10 ∧
    ∀ u v : ZMod 11, v ^ 2 = t17Mod u ↔ (u, v) ∈ t17AffinePts11 :=
  ⟨by decide, fun u v => by rw [t17Mod_split u]; fin_cases u <;> fin_cases v <;> decide⟩

theorem t17_known_reduction_11 :
    (4294967296 : ZMod 11) = 4 ∧ (-4294967296 : ZMod 11) = 7 ∧
    ((0 : ZMod 11), (4 : ZMod 11)) ∈ t17AffinePts11 ∧
    ((0 : ZMod 11), (7 : ZMod 11)) ∈ t17AffinePts11 := by decide

theorem t17_f17Mod_eq_t17Mod :
    ∀ u : ZMod 11,
      (4 : ZMod 11) ^ 32 +
        ∑ j ∈ Finset.range 33, (4 : ZMod 11) ^ (32 - j) * u ^ (j + 1) = t17Mod u := by
  intro u
  rw [t17Mod_split u]
  fin_cases u <;> decide

theorem t17_u_mod11_cases :
    ∀ u v : ZMod 11, v ^ 2 = t17Mod u →
      u = 0 ∨ u = 1 ∨ u = 4 ∨ u = 9 ∨ u = 10 := by
  intro u v h
  have hmem := (t17AffinePts11_complete.2 u v).mp h
  simp only [t17AffinePts11, List.mem_cons, List.not_mem_nil, or_false, Prod.mk.injEq] at hmem
  rcases hmem with ⟨rfl, _⟩ | ⟨rfl, _⟩ | ⟨rfl, _⟩ | ⟨rfl, _⟩ | ⟨rfl, _⟩ |
    ⟨rfl, _⟩ | ⟨rfl, _⟩ | ⟨rfl, _⟩ | ⟨rfl, _⟩ | ⟨rfl, _⟩ <;> simp

/-- Unconditional `𝔽_11`-reduction of `C_17` for any affine point with `‖u‖_11 ≤ 1`. -/
theorem t17_reduction_u_mod11 {u v : ℚ} (h : v ^ 2 = f17Q u) (hu : ‖(u : ℚ_[11])‖ ≤ 1) :
    ‖(u : ℚ_[11])‖ < 1 ∨ ‖(u : ℚ_[11]) - 1‖ < 1 ∨ ‖(u : ℚ_[11]) - 4‖ < 1 ∨
    ‖(u : ℚ_[11]) - 9‖ < 1 ∨ ‖(u : ℚ_[11]) - 10‖ < 1 := by
  have hf_le : ‖((f17Q u : ℚ) : ℚ_[11])‖ ≤ 1 := by
    rw [f17Q_eq_geomCurveQ]; exact norm_geomCurveQ_le_one (p := 11) 17 hu
  have hv_le : ‖(v : ℚ_[11])‖ ≤ 1 := norm_v_le_one_of_norm_f_le_one h hf_le
  let uz : ℤ_[11] := ⟨(u : ℚ_[11]), hu⟩
  let vz : ℤ_[11] := ⟨(v : ℚ_[11]), hv_le⟩
  have hzv : vz ^ 2 =
      (4 : ℤ_[11]) ^ 32 +
        ∑ j ∈ Finset.range 33, (4 : ℤ_[11]) ^ (32 - j) * uz ^ (j + 1) := by
    apply Subtype.ext
    change (v : ℚ_[11]) ^ 2 = _
    have hq := congrArg (fun q : ℚ => (q : ℚ_[11])) h
    rw [f17Q_eq_geomCurveQ] at hq
    unfold geomCurveQ at hq
    simp only [show 2 * 17 - 2 = 32 by norm_num, show 2 * 17 - 1 = 33 by norm_num] at hq
    push_cast at hq ⊢; exact hq
  have hm : (PadicInt.toZMod vz) ^ 2 = t17Mod (PadicInt.toZMod uz) := by
    have := congrArg (PadicInt.toZMod (p := 11)) hzv
    simp only [map_pow, map_add, map_sum, map_mul, map_ofNat] at this
    rwa [t17_f17Mod_eq_t17Mod] at this
  rcases t17_u_mod11_cases _ _ hm with h0 | h1 | h4 | h9 | h10
  · left
    simpa [uz] using (norm_sub_lt_one_iff_toZMod_eq (p := 11) (x := uz) (r := 0)).mpr (by simpa using h0)
  · right; left
    simpa [uz] using (norm_sub_lt_one_iff_toZMod_eq (p := 11) (x := uz) (r := 1)).mpr (by simpa using h1)
  · right; right; left
    simpa [uz] using (norm_sub_lt_one_iff_toZMod_eq (p := 11) (x := uz) (r := 4)).mpr (by simpa using h4)
  · right; right; right; left
    simpa [uz] using (norm_sub_lt_one_iff_toZMod_eq (p := 11) (x := uz) (r := 9)).mpr (by simpa using h9)
  · right; right; right; right
    simpa [uz] using (norm_sub_lt_one_iff_toZMod_eq (p := 11) (x := uz) (r := 10)).mpr (by simpa using h10)

-- Concrete mod-`11^4` Coleman matrix & annihilators (from `wall2_t15_t17_t19b_coleman_cert.lean`)
def t17_L0 : List ℤ := [12958, 12430, 4642, 1969, 6006, 7667, 8679, 12628, 13673, 1199, 2024, 7997, 3146, 4356, 2178, 4686]
def t17_L1 : List ℤ := [8965, 4499, 10054, 1661, 11913, 1144, 7579, 11308, 12617, 6919, 8448, 2079, 913, 946, 13013, 8118]
def t17_L2 : List ℤ := [10087, 7282, 13365, 5687, 12782, 10747, 9053, 5632, 4851, 6259, 12617, 6809, 7700, 11781, 5423, 12870]
def t17_L3 : List ℤ := [1661, 2145, 12617, 10516, 2046, 1078, 6259, 11825, 627, 10879, 12166, 6864, 14630, 14421, 7205, 5027]
def t17_L4 : List ℤ := [1474, 7293, 5973, 8338, 12903, 7249, 8162, 2079, 14069, 10615, 9009, 11759, 13783, 308, 2442, 7876]
def t17_w1 : List ℤ := [2500, 5843, 11000, 1680, 7995, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
def t17_w2 : List ℤ := [13427, 1756, 8431, 3394, 206, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0]
def t17_w3 : List ℤ := [12865, 6508, 392, 14185, 14526, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0]
def t17_w11 : List ℤ := [6203, 4698, 12007, 1116, 11492, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1]

noncomputable def t17_w1_witness (k : Fin 16) : ℤ_[11] := ((t17_w1.getD k.val 0 : ℤ) : ℤ_[11])
noncomputable def t17_w2_witness (k : Fin 16) : ℤ_[11] := ((t17_w2.getD k.val 0 : ℤ) : ℤ_[11])
noncomputable def t17_w3_witness (k : Fin 16) : ℤ_[11] := ((t17_w3.getD k.val 0 : ℤ) : ℤ_[11])
noncomputable def t17_w11_witness (k : Fin 16) : ℤ_[11] := ((t17_w11.getD k.val 0 : ℤ) : ℤ_[11])

theorem t17_ortho_mod_11_4 :
    (11 : ℤ) ^ 4 ∣ dotList t17_w1 t17_L0 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w1 t17_L1 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w1 t17_L2 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w1 t17_L3 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w1 t17_L4 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w2 t17_L0 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w2 t17_L1 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w2 t17_L2 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w2 t17_L3 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w2 t17_L4 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w3 t17_L0 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w3 t17_L1 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w3 t17_L2 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w3 t17_L3 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w3 t17_L4 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w11 t17_L0 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w11 t17_L1 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w11 t17_L2 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w11 t17_L3 ∧
    (11 : ℤ) ^ 4 ∣ dotList t17_w11 t17_L4 := by
  refine ⟨by decide, by decide, by decide, by decide, by decide,
          by decide, by decide, by decide, by decide, by decide,
          by decide, by decide, by decide, by decide, by decide,
          by decide, by decide, by decide, by decide, by decide⟩

theorem t17_unit_oo_int : ¬ ((11 : ℤ) ∣ (1 : ℤ)) := by norm_num
theorem t17_unit_z0_int : ¬ ((11 : ℤ) ∣ (3 : ℤ)) := by norm_num
theorem t17_unit_d1_int : ¬ ((11 : ℤ) ∣ (10 : ℤ)) := by norm_num
theorem t17_det_d4_int : ¬ ((11 : ℤ) ∣ ((8 : ℤ) * 10 - (4 : ℤ) * 1)) := by norm_num
theorem t17_unit_d9_int : ¬ ((11 : ℤ) ∣ (4 : ℤ)) := by norm_num
theorem t17_det_d10_int : ¬ ((11 : ℤ) ∣ ((6 : ℤ) * 8 - (7 : ℤ) * 1)) := by norm_num

theorem t17_unit_w1_0_witness : ¬ ((11 : ℤ_[11]) ∣ t17_w1_witness 0) := by
  change ¬ ((11 : ℤ_[11]) ∣ (2500 : ℤ_[11]))
  exact not_dvd_p_of_int_not_dvd (by norm_num)

theorem t17_unit_w1_5_witness : ¬ ((11 : ℤ_[11]) ∣ t17_w1_witness 5) := by
  change ¬ ((11 : ℤ_[11]) ∣ (1 : ℤ_[11]))
  exact not_dvd_p_of_int_not_dvd (by norm_num)

theorem t17_unit_w2_0_witness : ¬ ((11 : ℤ_[11]) ∣ t17_w2_witness 0) := by
  change ¬ ((11 : ℤ_[11]) ∣ (13427 : ℤ_[11]))
  exact not_dvd_p_of_int_not_dvd (by norm_num)

theorem t17_unit_w2_6_witness : ¬ ((11 : ℤ_[11]) ∣ t17_w2_witness 6) := by
  change ¬ ((11 : ℤ_[11]) ∣ (1 : ℤ_[11]))
  exact not_dvd_p_of_int_not_dvd (by norm_num)

theorem t17_unit_w3_0_witness : ¬ ((11 : ℤ_[11]) ∣ t17_w3_witness 0) := by
  change ¬ ((11 : ℤ_[11]) ∣ (12865 : ℤ_[11]))
  exact not_dvd_p_of_int_not_dvd (by norm_num)

theorem t17_unit_w3_7_witness : ¬ ((11 : ℤ_[11]) ∣ t17_w3_witness 7) := by
  change ¬ ((11 : ℤ_[11]) ∣ (1 : ℤ_[11]))
  exact not_dvd_p_of_int_not_dvd (by norm_num)

theorem t17_unit_w11_0_witness : ¬ ((11 : ℤ_[11]) ∣ t17_w11_witness 0) := by
  change ¬ ((11 : ℤ_[11]) ∣ (6203 : ℤ_[11]))
  exact not_dvd_p_of_int_not_dvd (by norm_num)

theorem t17_unit_w11_15_witness : ¬ ((11 : ℤ_[11]) ∣ t17_w11_witness 15) := by
  change ¬ ((11 : ℤ_[11]) ∣ (1 : ℤ_[11]))
  exact not_dvd_p_of_int_not_dvd (by norm_num)

theorem t17_unit_w1_0_of_congr {c : ℤ_[11]}
    (hc : (11 : ℤ_[11]) ∣ c - (3 : ℤ_[11])) : ¬ ((11 : ℤ_[11]) ∣ c) :=
  not_dvd_p_of_congr_int hc t17_unit_z0_int

/-- Exact `5×5` minor of `L / 11` on 0-indexed cols `[0, 1, 2, 3, 4]` mod `11`. -/
def t17_L1piv : Matrix (Fin 5) (Fin 5) (ZMod 11) :=
  !![1, 8, 4, 3, 7;
     1, 2, 1, 8, 5;
     4, 2, 5, 0, 7;
     8, 8, 3, 10, 10;
     2, 3, 4, 10, 7]

def t17_Emat : Matrix (Fin 5) (Fin 5) (ZMod 11) :=
  !![1, 0, 0, 0, 0;
     10, 1, 0, 0, 0;
     1, 6, 1, 0, 0;
     8, 5, 3, 1, 0;
     8, 0, 1, 1, 1]

def t17_Umat : Matrix (Fin 5) (Fin 5) (ZMod 11) :=
  !![1, 8, 4, 3, 7;
     0, 5, 8, 5, 9;
     0, 0, 4, 7, 0;
     0, 0, 0, 8, 2;
     0, 0, 0, 0, 3]

theorem t17_E_mul_L1piv_eq_U : t17_Emat * t17_L1piv = t17_Umat := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [t17_Emat, t17_L1piv, t17_Umat, Matrix.mul_apply, Fin.sum_univ_succ] <;> decide

theorem t17_Umat_upper : t17_Umat.IsUpperTriangular := by
  intro i j hij; fin_cases i <;> fin_cases j <;> simp [t17_Umat] at hij ⊢

theorem t17_Umat_det_ne_zero : t17_Umat.det ≠ 0 := by
  rw [Matrix.det_of_isUpperTriangular t17_Umat_upper]
  simp [t17_Umat, Fin.prod_univ_succ]
  decide

theorem t17_L1piv_det_ne_zero : t17_L1piv.det ≠ 0 := by
  intro h
  apply t17_Umat_det_ne_zero
  rw [← t17_E_mul_L1piv_eq_U, Matrix.det_mul, h, mul_zero]

def t17_Lrows : Fin 5 → List ℤ :=
  ![t17_L0, t17_L1, t17_L2, t17_L3, t17_L4]

private theorem rows_match_piv_of_all {p r : ℕ} [Fact p.Prime]
    (rows : Fin r → List ℤ) (piv : Matrix (Fin r) (Fin r) (ZMod p))
    (h : (List.finRange r).all (fun i =>
      (List.finRange r).all (fun j =>
        ((rows i).getD j.val 0 % (p : ℤ) == 0) &&
        (((rows i).getD j.val 0 / (p : ℤ) % (p : ℤ)) == ((piv i j).val : ℤ)))) = true) :
    ∀ i j : Fin r,
      (p : ℤ) ∣ (rows i).getD j.val 0 ∧
      (((rows i).getD j.val 0 / (p : ℤ) : ℤ) : ZMod p) = piv i j := by
  intro i j
  rw [List.all_eq_true] at h
  have hi := h i (List.mem_finRange i)
  rw [List.all_eq_true] at hi
  have hij := hi j (List.mem_finRange j)
  rw [Bool.and_eq_true, beq_iff_eq, beq_iff_eq] at hij
  refine ⟨Int.dvd_of_emod_eq_zero hij.1, ?_⟩
  have hmod : (((rows i).getD j.val 0 / (p : ℤ) : ℤ) : ZMod p) =
      (((rows i).getD j.val 0 / (p : ℤ) % (p : ℤ) : ℤ) : ZMod p) := by
    have hsplit := (Int.mul_ediv_add_emod ((rows i).getD j.val 0 / (p : ℤ)) (p : ℤ)).symm
    conv_lhs => rw [hsplit]
    push_cast; simp
  rw [hmod, hij.2]
  simp

theorem t17_L1_rows_match_piv :
    ∀ i j : Fin 5,
      11 ∣ (t17_Lrows i).getD j.val 0 ∧
      (((t17_Lrows i).getD j.val 0 / 11 : ℤ) : ZMod 11) = t17_L1piv i j :=
  rows_match_piv_of_all t17_Lrows t17_L1piv (by decide)

/-- Fast `5×5` minor valuation lift: `v_11(det(11 • M)) = 5` in `ℤ_[11]` with zero `5!` expansion. -/
theorem t17_minor_det_val5_of_congr (M : Matrix (Fin 5) (Fin 5) ℤ_[11])
    (hcongr : ∀ i j : Fin 5,
      (11 : ℤ_[11]) ∣ M i j - (((t17_Lrows i).getD j.val 0 / 11 : ℤ) : ℤ_[11])) :
    (11 : ℤ_[11]) ^ 5 ∣ ((11 : ℤ_[11]) • M).det ∧
    ¬ ((11 : ℤ_[11]) ^ 6 ∣ ((11 : ℤ_[11]) • M).det) := by
  refine matrix_smul_p_det_val_eq M t17_L1piv ?_ t17_L1piv_det_ne_zero
  intro i j
  have hsub : PadicInt.toZMod (M i j - (((t17_Lrows i).getD j.val 0 / 11 : ℤ) : ℤ_[11])) = 0 :=
    toZMod_eq_zero_iff_dvd_p.mpr (hcongr i j)
  rw [map_sub, map_intCast, sub_eq_zero] at hsub
  rw [hsub]
  exact (t17_L1_rows_match_piv i j).2

/-- Rank-5 linear independence lift from congruence to `t17_Lrows` mod `11^2` (via `t17_Emat * t17_L1piv = t17_Umat`). -/
theorem t17_linearIndependent_of_minor_congr
    {J : Type*} [AddCommGroup J]
    (L : J →+ (Fin 16 → ℚ_[11])) (D : Fin 5 → J)
    (M : Matrix (Fin 5) (Fin 5) ℤ_[11])
    (hscale : ∀ i j : Fin 5, L (D i) (Fin.castLE (by omega) j) = (11 : ℚ_[11]) * (M i j : ℚ_[11]))
    (hcongr : ∀ i j : Fin 5,
      (11 : ℤ_[11]) ∣ M i j - (((t17_Lrows i).getD j.val 0 / 11 : ℤ) : ℤ_[11])) :
    LinearIndependent ℤ D := by
  refine linearIndependent_of_scaled_minor_congr L D (Fin.castLE (by omega)) M t17_L1piv
    hscale ?_ t17_L1piv_det_ne_zero
  intro i j
  have hsub : PadicInt.toZMod (M i j - (((t17_Lrows i).getD j.val 0 / 11 : ℤ) : ℤ_[11])) = 0 :=
    toZMod_eq_zero_iff_dvd_p.mpr (hcongr i j)
  rw [map_sub, map_intCast, sub_eq_zero] at hsub
  rw [hsub]
  exact (t17_L1_rows_match_piv i j).2

inductive T17Disk11
  | inf | zeroPos | zeroNeg | d1Pos | d1Neg | d4Pos | d4Neg | d9Pos | d9Neg | d10Pos | d10Neg
  deriving DecidableEq

theorem t17_p11_disk0_dichotomy {u v : ℚ} (h : v ^ 2 = f17Q u) (hu : ‖(u : ℚ_[11])‖ < 1) :
    (‖(v : ℚ_[11]) - 4294967296‖ < 1 ∨ ‖(v : ℚ_[11]) + 4294967296‖ < 1) ∧
    ¬ (‖(v : ℚ_[11]) - 4294967296‖ < 1 ∧ ‖(v : ℚ_[11]) + 4294967296‖ < 1) := by
  have hf : ‖((f17Q u : ℚ) : ℚ_[11]) - ((4294967296 : ℤ) : ℚ_[11]) ^ 2‖ < 1 := by
    rw [f17Q_eq_geomCurveQ]
    have h4 : ((4294967296 : ℤ) : ℚ_[11]) ^ 2 = (4 : ℚ_[11]) ^ (2 * 17 - 2) := by norm_num
    rw [h4]
    exact norm_geomCurveQ_sub_const_lt_one (p := 11) 17 hu
  exact disk_dichotomy_of_norm_sub_sq_lt_one h hf (by norm_num)

theorem t17_p11_disk1_dichotomy {u v : ℚ} (h : v ^ 2 = f17Q u) (hu : ‖(u : ℚ_[11]) - 1‖ < 1) :
    (‖(v : ℚ_[11]) - 2‖ < 1 ∨ ‖(v : ℚ_[11]) + 2‖ < 1) ∧
    ¬ (‖(v : ℚ_[11]) - 2‖ < 1 ∧ ‖(v : ℚ_[11]) + 2‖ < 1) :=
  geomCurveQ_disk_dichotomy_of_zmod f17Q_eq_geomCurveQ h hu (by decide) (by norm_num)

theorem t17_p11_disk4_dichotomy {u v : ℚ} (h : v ^ 2 = f17Q u) (hu : ‖(u : ℚ_[11]) - 4‖ < 1) :
    (‖(v : ℚ_[11]) - 4‖ < 1 ∨ ‖(v : ℚ_[11]) + 4‖ < 1) ∧
    ¬ (‖(v : ℚ_[11]) - 4‖ < 1 ∧ ‖(v : ℚ_[11]) + 4‖ < 1) :=
  geomCurveQ_disk_dichotomy_of_zmod f17Q_eq_geomCurveQ h hu (by decide) (by norm_num)

theorem t17_p11_disk9_dichotomy {u v : ℚ} (h : v ^ 2 = f17Q u) (hu : ‖(u : ℚ_[11]) - 9‖ < 1) :
    (‖(v : ℚ_[11]) - 5‖ < 1 ∨ ‖(v : ℚ_[11]) + 5‖ < 1) ∧
    ¬ (‖(v : ℚ_[11]) - 5‖ < 1 ∧ ‖(v : ℚ_[11]) + 5‖ < 1) :=
  geomCurveQ_disk_dichotomy_of_zmod f17Q_eq_geomCurveQ h hu (by decide) (by norm_num)

theorem t17_p11_disk10_dichotomy {u v : ℚ} (h : v ^ 2 = f17Q u) (hu : ‖(u : ℚ_[11]) - 10‖ < 1) :
    (‖(v : ℚ_[11]) - 5‖ < 1 ∨ ‖(v : ℚ_[11]) + 5‖ < 1) ∧
    ¬ (‖(v : ℚ_[11]) - 5‖ < 1 ∧ ‖(v : ℚ_[11]) + 5‖ < 1) :=
  geomCurveQ_disk_dichotomy_of_zmod f17Q_eq_geomCurveQ h hu (by decide) (by norm_num)

noncomputable def diskAff17_11 (u v : ℚ) (_h : v ^ 2 = f17Q u) : T17Disk11 :=
  if ‖(u : ℚ_[11])‖ < 1 then
    if ‖(v : ℚ_[11]) - 4294967296‖ < 1 then T17Disk11.zeroPos else T17Disk11.zeroNeg
  else if ‖(u : ℚ_[11]) - 1‖ < 1 then
    if ‖(v : ℚ_[11]) - 2‖ < 1 then T17Disk11.d1Pos else T17Disk11.d1Neg
  else if ‖(u : ℚ_[11]) - 4‖ < 1 then
    if ‖(v : ℚ_[11]) - 4‖ < 1 then T17Disk11.d4Pos else T17Disk11.d4Neg
  else if ‖(u : ℚ_[11]) - 9‖ < 1 then
    if ‖(v : ℚ_[11]) - 5‖ < 1 then T17Disk11.d9Pos else T17Disk11.d9Neg
  else if ‖(u : ℚ_[11]) - 10‖ < 1 then
    if ‖(v : ℚ_[11]) - 5‖ < 1 then T17Disk11.d10Pos else T17Disk11.d10Neg
  else T17Disk11.inf

theorem diskAff17_11_ne_inf_of_norm_le_one {u v : ℚ} (h : v ^ 2 = f17Q u)
    (hu : ‖(u : ℚ_[11])‖ ≤ 1) : diskAff17_11 u v h ≠ T17Disk11.inf := by
  unfold diskAff17_11
  rcases t17_reduction_u_mod11 h hu with h0 | h1 | h4 | h9 | h10
  · rw [ite_eq_left h0]; split_ifs <;> decide
  · split_ifs <;> decide
  · split_ifs <;> decide
  · split_ifs <;> decide
  · split_ifs <;> decide

theorem diskAff17_11_eq_zeroPos_implies {u v : ℚ} (h : v ^ 2 = f17Q u)
    (hd : diskAff17_11 u v h = T17Disk11.zeroPos) :
    ‖(u : ℚ_[11])‖ < 1 ∧ ‖(v : ℚ_[11]) - 4294967296‖ < 1 := by
  unfold diskAff17_11 at hd
  by_cases hu : ‖(u : ℚ_[11])‖ < 1
  · rw [ite_eq_left hu] at hd
    by_cases hv : ‖(v : ℚ_[11]) - 4294967296‖ < 1
    · exact ⟨hu, hv⟩
    · rw [ite_eq_right hv] at hd; cases hd
  · rw [ite_eq_right hu] at hd; split_ifs at hd

theorem diskAff17_11_eq_zeroNeg_implies {u v : ℚ} (h : v ^ 2 = f17Q u)
    (hd : diskAff17_11 u v h = T17Disk11.zeroNeg) :
    ‖(u : ℚ_[11])‖ < 1 ∧ ‖(v : ℚ_[11]) + 4294967296‖ < 1 := by
  unfold diskAff17_11 at hd
  by_cases hu : ‖(u : ℚ_[11])‖ < 1
  · rw [ite_eq_left hu] at hd
    by_cases hv : ‖(v : ℚ_[11]) - 4294967296‖ < 1
    · rw [ite_eq_left hv] at hd; cases hd
    · exact ⟨hu, (t17_p11_disk0_dichotomy h hu).1.resolve_left hv⟩
  · rw [ite_eq_right hu] at hd; split_ifs at hd

theorem diskAff17_11_neg_v_of_zeroNeg {u v : ℚ} (h : v ^ 2 = f17Q u)
    (hd : diskAff17_11 u v h = T17Disk11.zeroNeg) :
    diskAff17_11 u (-v) (by simpa using h) = T17Disk11.zeroPos := by
  obtain ⟨hu, hvp⟩ := diskAff17_11_eq_zeroNeg_implies h hd
  unfold diskAff17_11
  rw [ite_eq_left hu, ite_eq_left (by simpa using (disk_involution_swap (p := 11) v 4294967296).mp hvp)]

noncomputable def w_pos17 (u _v : ℚ) (_h : _v ^ 2 = f17Q u) : ℤ_[11] := uniformizerP 11 0 u
noncomputable def w_neg17 (u _v : ℚ) (_h : _v ^ 2 = f17Q u) : ℤ_[11] := uniformizerP 11 0 u

theorem u_eq_zero_of_w_pos17_zero (u v : ℚ) (h : v ^ 2 = f17Q u)
    (hd : diskAff17_11 u v h = T17Disk11.zeroPos) (hw : w_pos17 u v h = 0) : u = 0 :=
  u_eq_zero_of_uniformizerP_zero (diskAff17_11_eq_zeroPos_implies h hd).1 hw

theorem u_eq_zero_of_w_neg17_zero (u v : ℚ) (h : v ^ 2 = f17Q u)
    (hd : diskAff17_11 u v h = T17Disk11.zeroNeg) (hw : w_neg17 u v h = 0) : u = 0 :=
  u_eq_zero_of_uniformizerP_zero (diskAff17_11_eq_zeroNeg_implies h hd).1 hw

noncomputable def omega17_pos (i : Fin 16) : ℕ → ℤ_[11] := omegaPosG 11 (by decide) 17 i.val
noncomputable def omega17_neg (i : Fin 16) : ℕ → ℤ_[11] := omegaNegG 11 (by decide) 17 i.val

theorem omega17_pos_eval_zero (w : Fin 16 → ℤ_[11]) :
    ∑ i : Fin 16, w i * omega17_pos i 0 = w 0 := by
  rw [Finset.sum_eq_single 0]
  · simp [omega17_pos, omegaPosG_zero_zero 11 (by decide) 17]
  · intro i _ hi
    have hpos : 0 < i.val := Nat.pos_of_ne_zero (fun h => hi (Fin.ext h))
    rw [omega17_pos, omegaPosG_pos_zero 11 (by decide) 17 hpos, mul_zero]
  · intro h0; exact absurd (Finset.mem_univ 0) h0

theorem omega17_neg_eval_zero (w : Fin 16 → ℤ_[11]) :
    ∑ i : Fin 16, w i * omega17_neg i 0 = -w 0 := by
  rw [Finset.sum_eq_single 0]
  · simp [omega17_neg, omegaNegG_zero_zero 11 (by decide) 17]
  · intro i _ hi
    have hpos : 0 < i.val := Nat.pos_of_ne_zero (fun h => hi (Fin.ext h))
    rw [omega17_neg, omegaNegG_pos_zero 11 (by decide) 17 hpos, mul_zero]
  · intro h0; exact absurd (Finset.mem_univ 0) h0

/-- Verbatim match to `Wall2T15T17T19BColemanCert.T17ColemanCertP11` (**`GRH=1`**,
genus 16, rank 5; `t17_selmer certify=0`). -/
structure T17ColemanCertP11 where
  J : Type*
  [instAddCommGroup : AddCommGroup J]
  D : Fin 5 → J
  L : J →+ (Fin 16 → ℚ_[11])
  finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 5 → ℤ), n ≠ 0 ∧ n • x = ∑ i, c i • D i
  w1 : Fin 16 → ℤ_[11]
  ann1 : ∀ i : Fin 5, ∑ k : Fin 16, (w1 k : ℚ_[11]) * L (D i) k = 0
  w2 : Fin 16 → ℤ_[11]
  ann2 : ∀ i : Fin 5, ∑ k : Fin 16, (w2 k : ℚ_[11]) * L (D i) k = 0
  w3 : Fin 16 → ℤ_[11]
  ann3 : ∀ i : Fin 5, ∑ k : Fin 16, (w3 k : ℚ_[11]) * L (D i) k = 0
  w11 : Fin 16 → ℤ_[11]
  ann11 : ∀ i : Fin 5, ∑ k : Fin 16, (w11 k : ℚ_[11]) * L (D i) k = 0
  hw_z0_congr : (11 : ℤ_[11]) ∣ w1 0 - (3 : ℤ_[11])
  ajAff : (u v : ℚ) → v ^ 2 = fCurveQ 16 u → J
  diskAff : (u v : ℚ) → v ^ 2 = fCurveQ 16 u → T17Disk11
  not_inf_of_affine : ∀ (u v : ℚ) (h : v ^ 2 = fCurveQ 16 u), diskAff u v h ≠ T17Disk11.inf
  F_zpos : ℤ_[11] → ℤ_[11]
  R_zpos : ℤ_[11] → ℤ_[11]
  hF_zpos_0 : F_zpos 0 = 0
  hF_zpos_eq : ∀ w, F_zpos w = w1 0 * w + R_zpos w
  hR_zpos_dvd : ∀ w, (11 : ℤ_[11]) * w ∣ R_zpos w
  t_zpos : (u v : ℚ) → v ^ 2 = fCurveQ 16 u → ℤ_[11]
  t_zpos_zero_of_ann : ∀ u v h, diskAff u v h = T17Disk11.zeroPos →
    (∑ k : Fin 16, (w1 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_zpos (t_zpos u v h) = 0
  u_eq_zero_of_t_zpos : ∀ u v h, diskAff u v h = T17Disk11.zeroPos → t_zpos u v h = 0 → u = 0
  F_zneg : ℤ_[11] → ℤ_[11]
  R_zneg : ℤ_[11] → ℤ_[11]
  hF_zneg_0 : F_zneg 0 = 0
  hF_zneg_eq : ∀ w, F_zneg w = (-w1 0) * w + R_zneg w
  hR_zneg_dvd : ∀ w, (11 : ℤ_[11]) * w ∣ R_zneg w
  t_zneg : (u v : ℚ) → v ^ 2 = fCurveQ 16 u → ℤ_[11]
  t_zneg_zero_of_ann : ∀ u v h, diskAff u v h = T17Disk11.zeroNeg →
    (∑ k : Fin 16, (w1 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_zneg (t_zneg u v h) = 0
  u_eq_zero_of_t_zneg : ∀ u v h, diskAff u v h = T17Disk11.zeroNeg → t_zneg u v h = 0 → u = 0
  u0_d1 : ℤ_[11]
  hu0_d1_congr : (11 : ℤ_[11]) ∣ u0_d1 - (10 : ℤ_[11])
  dv_d1 : ℤ_[11]
  hdv_d1_dvd : (11 : ℤ_[11]) ∣ dv_d1
  F_d1pos : ℤ_[11] → ℤ_[11]
  R_d1pos : ℤ_[11] → ℤ_[11]
  hF_d1pos : ∀ w, F_d1pos w = (11 : ℤ_[11]) * u0_d1 + (11 : ℤ_[11]) * dv_d1 * w + (11 : ℤ_[11]) ^ 2 * R_d1pos w
  t_d1pos : (u v : ℚ) → v ^ 2 = fCurveQ 16 u → ℤ_[11]
  t_d1pos_zero_of_ann : ∀ u v h, diskAff u v h = T17Disk11.d1Pos →
    (∑ k : Fin 16, (w3 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_d1pos (t_d1pos u v h) = 0
  F_d1neg : ℤ_[11] → ℤ_[11]
  R_d1neg : ℤ_[11] → ℤ_[11]
  hF_d1neg : ∀ w, F_d1neg w = (11 : ℤ_[11]) * (-u0_d1) + (11 : ℤ_[11]) * dv_d1 * w + (11 : ℤ_[11]) ^ 2 * R_d1neg w
  t_d1neg : (u v : ℚ) → v ^ 2 = fCurveQ 16 u → ℤ_[11]
  t_d1neg_zero_of_ann : ∀ u v h, diskAff u v h = T17Disk11.d1Neg →
    (∑ k : Fin 16, (w3 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_d1neg (t_d1neg u v h) = 0
  a0_d4 : ℤ_[11]
  b0_d4 : ℤ_[11]
  dA_d4 : ℤ_[11]
  dB_d4 : ℤ_[11]
  ha0_d4_congr : (11 : ℤ_[11]) ∣ a0_d4 - (8 : ℤ_[11])
  hb0_d4_congr : (11 : ℤ_[11]) ∣ b0_d4 - (4 : ℤ_[11])
  hdA_d4_congr : (11 : ℤ_[11]) ∣ dA_d4 - (1 : ℤ_[11])
  hdB_d4_congr : (11 : ℤ_[11]) ∣ dB_d4 - (10 : ℤ_[11])
  FA_d4pos : ℤ_[11] → ℤ_[11]
  FB_d4pos : ℤ_[11] → ℤ_[11]
  RA_d4pos : ℤ_[11] → ℤ_[11]
  RB_d4pos : ℤ_[11] → ℤ_[11]
  hFA_d4pos : ∀ w, FA_d4pos w = (11 : ℤ_[11]) * a0_d4 + (11 : ℤ_[11]) * dA_d4 * w + (11 : ℤ_[11]) ^ 2 * RA_d4pos w
  hFB_d4pos : ∀ w, FB_d4pos w = (11 : ℤ_[11]) * b0_d4 + (11 : ℤ_[11]) * dB_d4 * w + (11 : ℤ_[11]) ^ 2 * RB_d4pos w
  t_d4pos : (u v : ℚ) → v ^ 2 = fCurveQ 16 u → ℤ_[11]
  t_d4pos_zero_of_ann : ∀ u v h, diskAff u v h = T17Disk11.d4Pos →
    (∑ k : Fin 16, (w1 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 16, (w2 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    FA_d4pos (t_d4pos u v h) = 0 ∧ FB_d4pos (t_d4pos u v h) = 0
  FA_d4neg : ℤ_[11] → ℤ_[11]
  FB_d4neg : ℤ_[11] → ℤ_[11]
  RA_d4neg : ℤ_[11] → ℤ_[11]
  RB_d4neg : ℤ_[11] → ℤ_[11]
  hFA_d4neg : ∀ w, FA_d4neg w = (11 : ℤ_[11]) * (-a0_d4) + (11 : ℤ_[11]) * dA_d4 * w + (11 : ℤ_[11]) ^ 2 * RA_d4neg w
  hFB_d4neg : ∀ w, FB_d4neg w = (11 : ℤ_[11]) * (-b0_d4) + (11 : ℤ_[11]) * dB_d4 * w + (11 : ℤ_[11]) ^ 2 * RB_d4neg w
  t_d4neg : (u v : ℚ) → v ^ 2 = fCurveQ 16 u → ℤ_[11]
  t_d4neg_zero_of_ann : ∀ u v h, diskAff u v h = T17Disk11.d4Neg →
    (∑ k : Fin 16, (w1 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 16, (w2 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    FA_d4neg (t_d4neg u v h) = 0 ∧ FB_d4neg (t_d4neg u v h) = 0
  u0_d9 : ℤ_[11]
  hu0_d9_congr : (11 : ℤ_[11]) ∣ u0_d9 - (4 : ℤ_[11])
  dv_d9 : ℤ_[11]
  hdv_d9_dvd : (11 : ℤ_[11]) ∣ dv_d9
  F_d9pos : ℤ_[11] → ℤ_[11]
  R_d9pos : ℤ_[11] → ℤ_[11]
  hF_d9pos : ∀ w, F_d9pos w = (11 : ℤ_[11]) * u0_d9 + (11 : ℤ_[11]) * dv_d9 * w + (11 : ℤ_[11]) ^ 2 * R_d9pos w
  t_d9pos : (u v : ℚ) → v ^ 2 = fCurveQ 16 u → ℤ_[11]
  t_d9pos_zero_of_ann : ∀ u v h, diskAff u v h = T17Disk11.d9Pos →
    (∑ k : Fin 16, (w11 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_d9pos (t_d9pos u v h) = 0
  F_d9neg : ℤ_[11] → ℤ_[11]
  R_d9neg : ℤ_[11] → ℤ_[11]
  hF_d9neg : ∀ w, F_d9neg w = (11 : ℤ_[11]) * (-u0_d9) + (11 : ℤ_[11]) * dv_d9 * w + (11 : ℤ_[11]) ^ 2 * R_d9neg w
  t_d9neg : (u v : ℚ) → v ^ 2 = fCurveQ 16 u → ℤ_[11]
  t_d9neg_zero_of_ann : ∀ u v h, diskAff u v h = T17Disk11.d9Neg →
    (∑ k : Fin 16, (w11 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_d9neg (t_d9neg u v h) = 0
  a0_d10 : ℤ_[11]
  b0_d10 : ℤ_[11]
  dA_d10 : ℤ_[11]
  dB_d10 : ℤ_[11]
  ha0_d10_congr : (11 : ℤ_[11]) ∣ a0_d10 - (6 : ℤ_[11])
  hb0_d10_congr : (11 : ℤ_[11]) ∣ b0_d10 - (7 : ℤ_[11])
  hdA_d10_congr : (11 : ℤ_[11]) ∣ dA_d10 - (1 : ℤ_[11])
  hdB_d10_congr : (11 : ℤ_[11]) ∣ dB_d10 - (8 : ℤ_[11])
  FA_d10pos : ℤ_[11] → ℤ_[11]
  FB_d10pos : ℤ_[11] → ℤ_[11]
  RA_d10pos : ℤ_[11] → ℤ_[11]
  RB_d10pos : ℤ_[11] → ℤ_[11]
  hFA_d10pos : ∀ w, FA_d10pos w = (11 : ℤ_[11]) * a0_d10 + (11 : ℤ_[11]) * dA_d10 * w + (11 : ℤ_[11]) ^ 2 * RA_d10pos w
  hFB_d10pos : ∀ w, FB_d10pos w = (11 : ℤ_[11]) * b0_d10 + (11 : ℤ_[11]) * dB_d10 * w + (11 : ℤ_[11]) ^ 2 * RB_d10pos w
  t_d10pos : (u v : ℚ) → v ^ 2 = fCurveQ 16 u → ℤ_[11]
  t_d10pos_zero_of_ann : ∀ u v h, diskAff u v h = T17Disk11.d10Pos →
    (∑ k : Fin 16, (w1 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 16, (w2 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    FA_d10pos (t_d10pos u v h) = 0 ∧ FB_d10pos (t_d10pos u v h) = 0
  FA_d10neg : ℤ_[11] → ℤ_[11]
  FB_d10neg : ℤ_[11] → ℤ_[11]
  RA_d10neg : ℤ_[11] → ℤ_[11]
  RB_d10neg : ℤ_[11] → ℤ_[11]
  hFA_d10neg : ∀ w, FA_d10neg w = (11 : ℤ_[11]) * (-a0_d10) + (11 : ℤ_[11]) * dA_d10 * w + (11 : ℤ_[11]) ^ 2 * RA_d10neg w
  hFB_d10neg : ∀ w, FB_d10neg w = (11 : ℤ_[11]) * (-b0_d10) + (11 : ℤ_[11]) * dB_d10 * w + (11 : ℤ_[11]) ^ 2 * RB_d10neg w
  t_d10neg : (u v : ℚ) → v ^ 2 = fCurveQ 16 u → ℤ_[11]
  t_d10neg_zero_of_ann : ∀ u v h, diskAff u v h = T17Disk11.d10Neg →
    (∑ k : Fin 16, (w1 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 16, (w2 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    FA_d10neg (t_d10neg u v h) = 0 ∧ FB_d10neg (t_d10neg u v h) = 0

attribute [instance] T17ColemanCertP11.instAddCommGroup

/-- Minimal irreducible Mathlib-missing AG interface for `t = 17`, `p = 11`, **`GRH=1`**
(genus 16, rank 5; `t17_selmer certify=0`).
Discharges disk assignment, `𝔽_11` reduction across all 10 affine residue disks, uniformizers,
binomial power-series `F_zpos/R_zpos/F_zneg/R_zneg`, and all shifted `F_shift`/`R_tiny_divP`
fields on `d1`, `d4`, `d9`, `d10` unconditionally. -/
structure T17MinimalAGInterfaceP11 where
  J : Type*
  [instAddCommGroup : AddCommGroup J]
  D : Fin 5 → J
  L : J →+ (Fin 16 → ℚ_[11])
  finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 5 → ℤ), n ≠ 0 ∧ n • x = ∑ i, c i • D i
  w1 : Fin 16 → ℤ_[11]
  ann1 : ∀ i : Fin 5, ∑ k : Fin 16, (w1 k : ℚ_[11]) * L (D i) k = 0
  w2 : Fin 16 → ℤ_[11]
  ann2 : ∀ i : Fin 5, ∑ k : Fin 16, (w2 k : ℚ_[11]) * L (D i) k = 0
  w3 : Fin 16 → ℤ_[11]
  ann3 : ∀ i : Fin 5, ∑ k : Fin 16, (w3 k : ℚ_[11]) * L (D i) k = 0
  w11 : Fin 16 → ℤ_[11]
  ann11 : ∀ i : Fin 5, ∑ k : Fin 16, (w11 k : ℚ_[11]) * L (D i) k = 0
  hw_z0_congr : (11 : ℤ_[11]) ∣ w1 0 - (3 : ℤ_[11])
  ajAff : (u v : ℚ) → v ^ 2 = fCurveQ 16 u → J
  /-- Ruling out `disk(∞)` suffices unconditionally since `t17_reduction_u_mod11` enumerates all 10 affine disks. -/
  mw_sieve_not_inf : ∀ (u v : ℚ), v ^ 2 = fCurveQ 16 u → ‖(u : ℚ_[11])‖ ≤ 1
  local_match_pos : ∀ (u v : ℚ) (h : v ^ 2 = fCurveQ 16 u),
    diskAff17_11 u v h = T17Disk11.zeroPos →
    (4294967296 : ℚ_[11]) * (∑ k : Fin 16, (w1 k : ℚ_[11]) * L (ajAff u v h) k) =
      ∑ k : Fin 16, (w1 k : ℚ_[11]) * tinyIntegral (omega17_pos k) (w_pos17 u v h)
  local_match_neg : ∀ (u v : ℚ) (h : v ^ 2 = fCurveQ 16 u),
    diskAff17_11 u v h = T17Disk11.zeroNeg →
    (4294967296 : ℚ_[11]) * (∑ k : Fin 16, (w1 k : ℚ_[11]) * L (ajAff u v h) k) =
      ∑ k : Fin 16, (w1 k : ℚ_[11]) * tinyIntegral (omega17_neg k) (w_neg17 u v h)
  -- Single-diff disk `d1 = (1, ±2)` (`w3`)
  u0_d1 : ℤ_[11]
  hu0_d1_congr : (11 : ℤ_[11]) ∣ u0_d1 - (10 : ℤ_[11])
  dv_d1 : ℤ_[11]
  hdv_d1_dvd : (11 : ℤ_[11]) ∣ dv_d1
  c_d1 : ℕ → ℤ_[11]
  hc_d1_0 : c_d1 0 = dv_d1
  local_match_d1pos : ∀ (u v : ℚ) (h : v ^ 2 = fCurveQ 16 u),
    diskAff17_11 u v h = T17Disk11.d1Pos →
    ((11 * u0_d1 : ℤ_[11]) : ℚ_[11]) + tinyIntegral c_d1 (uniformizerP 11 1 u) =
      ∑ k : Fin 16, (w3 k : ℚ_[11]) * L (ajAff u v h) k
  local_match_d1neg : ∀ (u v : ℚ) (h : v ^ 2 = fCurveQ 16 u),
    diskAff17_11 u v h = T17Disk11.d1Neg →
    ((11 * u0_d1 : ℤ_[11]) : ℚ_[11]) + tinyIntegral c_d1 (-uniformizerP 11 1 u) =
      -(∑ k : Fin 16, (w3 k : ℚ_[11]) * L (ajAff u v h) k)
  -- 2-diff disk `d4 = (4, ±4)` (`w1, w2`)
  a0_d4 : ℤ_[11]
  b0_d4 : ℤ_[11]
  dA_d4 : ℤ_[11]
  dB_d4 : ℤ_[11]
  ha0_d4_congr : (11 : ℤ_[11]) ∣ a0_d4 - (8 : ℤ_[11])
  hb0_d4_congr : (11 : ℤ_[11]) ∣ b0_d4 - (4 : ℤ_[11])
  hdA_d4_congr : (11 : ℤ_[11]) ∣ dA_d4 - (1 : ℤ_[11])
  hdB_d4_congr : (11 : ℤ_[11]) ∣ dB_d4 - (10 : ℤ_[11])
  cA_d4 : ℕ → ℤ_[11]
  cB_d4 : ℕ → ℤ_[11]
  hcA_d4_0 : cA_d4 0 = dA_d4
  hcB_d4_0 : cB_d4 0 = dB_d4
  local_match_d4pos : ∀ (u v : ℚ) (h : v ^ 2 = fCurveQ 16 u),
    diskAff17_11 u v h = T17Disk11.d4Pos →
    ((11 * a0_d4 : ℤ_[11]) : ℚ_[11]) + tinyIntegral cA_d4 (uniformizerP 11 4 u) =
      ∑ k : Fin 16, (w1 k : ℚ_[11]) * L (ajAff u v h) k ∧
    ((11 * b0_d4 : ℤ_[11]) : ℚ_[11]) + tinyIntegral cB_d4 (uniformizerP 11 4 u) =
      ∑ k : Fin 16, (w2 k : ℚ_[11]) * L (ajAff u v h) k
  local_match_d4neg : ∀ (u v : ℚ) (h : v ^ 2 = fCurveQ 16 u),
    diskAff17_11 u v h = T17Disk11.d4Neg →
    ((11 * a0_d4 : ℤ_[11]) : ℚ_[11]) + tinyIntegral cA_d4 (-uniformizerP 11 4 u) =
      -(∑ k : Fin 16, (w1 k : ℚ_[11]) * L (ajAff u v h) k) ∧
    ((11 * b0_d4 : ℤ_[11]) : ℚ_[11]) + tinyIntegral cB_d4 (-uniformizerP 11 4 u) =
      -(∑ k : Fin 16, (w2 k : ℚ_[11]) * L (ajAff u v h) k)
  -- Single-diff disk `d9 = (9, ±5)` (`w11`)
  u0_d9 : ℤ_[11]
  hu0_d9_congr : (11 : ℤ_[11]) ∣ u0_d9 - (4 : ℤ_[11])
  dv_d9 : ℤ_[11]
  hdv_d9_dvd : (11 : ℤ_[11]) ∣ dv_d9
  c_d9 : ℕ → ℤ_[11]
  hc_d9_0 : c_d9 0 = dv_d9
  local_match_d9pos : ∀ (u v : ℚ) (h : v ^ 2 = fCurveQ 16 u),
    diskAff17_11 u v h = T17Disk11.d9Pos →
    ((11 * u0_d9 : ℤ_[11]) : ℚ_[11]) + tinyIntegral c_d9 (uniformizerP 11 9 u) =
      ∑ k : Fin 16, (w11 k : ℚ_[11]) * L (ajAff u v h) k
  local_match_d9neg : ∀ (u v : ℚ) (h : v ^ 2 = fCurveQ 16 u),
    diskAff17_11 u v h = T17Disk11.d9Neg →
    ((11 * u0_d9 : ℤ_[11]) : ℚ_[11]) + tinyIntegral c_d9 (-uniformizerP 11 9 u) =
      -(∑ k : Fin 16, (w11 k : ℚ_[11]) * L (ajAff u v h) k)
  -- 2-diff disk `d10 = (10, ±5)` (`w1, w2`)
  a0_d10 : ℤ_[11]
  b0_d10 : ℤ_[11]
  dA_d10 : ℤ_[11]
  dB_d10 : ℤ_[11]
  ha0_d10_congr : (11 : ℤ_[11]) ∣ a0_d10 - (6 : ℤ_[11])
  hb0_d10_congr : (11 : ℤ_[11]) ∣ b0_d10 - (7 : ℤ_[11])
  hdA_d10_congr : (11 : ℤ_[11]) ∣ dA_d10 - (1 : ℤ_[11])
  hdB_d10_congr : (11 : ℤ_[11]) ∣ dB_d10 - (8 : ℤ_[11])
  cA_d10 : ℕ → ℤ_[11]
  cB_d10 : ℕ → ℤ_[11]
  hcA_d10_0 : cA_d10 0 = dA_d10
  hcB_d10_0 : cB_d10 0 = dB_d10
  local_match_d10pos : ∀ (u v : ℚ) (h : v ^ 2 = fCurveQ 16 u),
    diskAff17_11 u v h = T17Disk11.d10Pos →
    ((11 * a0_d10 : ℤ_[11]) : ℚ_[11]) + tinyIntegral cA_d10 (uniformizerP 11 10 u) =
      ∑ k : Fin 16, (w1 k : ℚ_[11]) * L (ajAff u v h) k ∧
    ((11 * b0_d10 : ℤ_[11]) : ℚ_[11]) + tinyIntegral cB_d10 (uniformizerP 11 10 u) =
      ∑ k : Fin 16, (w2 k : ℚ_[11]) * L (ajAff u v h) k
  local_match_d10neg : ∀ (u v : ℚ) (h : v ^ 2 = fCurveQ 16 u),
    diskAff17_11 u v h = T17Disk11.d10Neg →
    ((11 * a0_d10 : ℤ_[11]) : ℚ_[11]) + tinyIntegral cA_d10 (-uniformizerP 11 10 u) =
      -(∑ k : Fin 16, (w1 k : ℚ_[11]) * L (ajAff u v h) k) ∧
    ((11 * b0_d10 : ℤ_[11]) : ℚ_[11]) + tinyIntegral cB_d10 (-uniformizerP 11 10 u) =
      -(∑ k : Fin 16, (w2 k : ℚ_[11]) * L (ajAff u v h) k)

attribute [instance] T17MinimalAGInterfaceP11.instAddCommGroup

noncomputable def T17MinimalAGInterfaceP11.toColemanCertP11
    (m : T17MinimalAGInterfaceP11) : T17ColemanCertP11 where
  J := m.J; D := m.D; L := m.L; finite_index := m.finite_index
  w1 := m.w1; ann1 := m.ann1; w2 := m.w2; ann2 := m.ann2
  w3 := m.w3; ann3 := m.ann3; w11 := m.w11; ann11 := m.ann11
  hw_z0_congr := m.hw_z0_congr
  ajAff := m.ajAff
  diskAff := diskAff17_11
  not_inf_of_affine := fun u v h => diskAff17_11_ne_inf_of_norm_le_one h (m.mw_sieve_not_inf u v h)
  -- (0, +4^16)
  F_zpos := F_tiny (by norm_num) (fun k => ∑ j : Fin 16, m.w1 j * omega17_pos j k)
  R_zpos := R_tiny (by norm_num) (fun k => ∑ j : Fin 16, m.w1 j * omega17_pos j k)
  hF_zpos_0 := F_tiny_zero (by norm_num) _
  hF_zpos_eq := fun w => by simp [F_tiny, omega17_pos_eval_zero]
  hR_zpos_dvd := R_tiny_dvd (by norm_num) _
  t_zpos := w_pos17
  t_zpos_zero_of_ann := by
    intro u v h hd h1
    apply F_tiny_eq_zero_of_tinyIntegral_eq_zero (by norm_num)
    rw [tinyIntegral_finset_sum (by norm_num) Finset.univ m.w1 omega17_pos,
      ← m.local_match_pos u v h hd, h1, mul_zero]
  u_eq_zero_of_t_zpos := u_eq_zero_of_w_pos17_zero
  -- (0, -4^16)
  F_zneg := F_tiny (by norm_num) (fun k => ∑ j : Fin 16, m.w1 j * omega17_neg j k)
  R_zneg := R_tiny (by norm_num) (fun k => ∑ j : Fin 16, m.w1 j * omega17_neg j k)
  hF_zneg_0 := F_tiny_zero (by norm_num) _
  hF_zneg_eq := fun w => by simp [F_tiny, omega17_neg_eval_zero]
  hR_zneg_dvd := R_tiny_dvd (by norm_num) _
  t_zneg := w_neg17
  t_zneg_zero_of_ann := by
    intro u v h hd h1
    apply F_tiny_eq_zero_of_tinyIntegral_eq_zero (by norm_num)
    rw [tinyIntegral_finset_sum (by norm_num) Finset.univ m.w1 omega17_neg,
      ← m.local_match_neg u v h hd, h1, mul_zero]
  u_eq_zero_of_t_zneg := u_eq_zero_of_w_neg17_zero
  -- d1 = (1, ±2)
  u0_d1 := m.u0_d1; hu0_d1_congr := m.hu0_d1_congr
  dv_d1 := m.dv_d1; hdv_d1_dvd := m.hdv_d1_dvd
  F_d1pos := F_shift (by norm_num) ((11 : ℤ_[11]) * m.u0_d1) m.c_d1
  R_d1pos := R_tiny_divP (by norm_num) m.c_d1
  hF_d1pos := fun w => by rw [← m.hc_d1_0]; simpa using F_shift_eq_p_mul (p := 11) (by norm_num) m.u0_d1 m.c_d1 w
  t_d1pos := fun u _ _ => uniformizerP 11 1 u
  t_d1pos_zero_of_ann := by
    intro u v h hd h3
    exact F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 11) (by norm_num)
      ((m.local_match_d1pos u v h hd).trans h3)
  F_d1neg := fun w => -F_shift (by norm_num) ((11 : ℤ_[11]) * m.u0_d1) m.c_d1 (-w)
  R_d1neg := fun w => -R_tiny_divP (by norm_num) m.c_d1 (-w)
  hF_d1neg := fun w => by rw [← m.hc_d1_0]; simpa using neg_F_shift_eq_p_mul (p := 11) (by norm_num) m.u0_d1 m.c_d1 w
  t_d1neg := fun u _ _ => uniformizerP 11 1 u
  t_d1neg_zero_of_ann := by
    intro u v h hd h3
    exact neg_eq_zero.mpr (F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 11) (by norm_num)
      (by rw [m.local_match_d1neg u v h hd, h3, neg_zero]))
  -- d4 = (4, ±4)
  a0_d4 := m.a0_d4; b0_d4 := m.b0_d4; dA_d4 := m.dA_d4; dB_d4 := m.dB_d4
  ha0_d4_congr := m.ha0_d4_congr; hb0_d4_congr := m.hb0_d4_congr
  hdA_d4_congr := m.hdA_d4_congr; hdB_d4_congr := m.hdB_d4_congr
  FA_d4pos := F_shift (by norm_num) ((11 : ℤ_[11]) * m.a0_d4) m.cA_d4
  FB_d4pos := F_shift (by norm_num) ((11 : ℤ_[11]) * m.b0_d4) m.cB_d4
  RA_d4pos := R_tiny_divP (by norm_num) m.cA_d4
  RB_d4pos := R_tiny_divP (by norm_num) m.cB_d4
  hFA_d4pos := fun w => by rw [← m.hcA_d4_0]; simpa using F_shift_eq_p_mul (p := 11) (by norm_num) m.a0_d4 m.cA_d4 w
  hFB_d4pos := fun w => by rw [← m.hcB_d4_0]; simpa using F_shift_eq_p_mul (p := 11) (by norm_num) m.b0_d4 m.cB_d4 w
  t_d4pos := fun u _ _ => uniformizerP 11 4 u
  t_d4pos_zero_of_ann := by
    intro u v h hd h1 h2
    obtain ⟨hm1, hm2⟩ := m.local_match_d4pos u v h hd
    exact ⟨F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 11) (by norm_num) (hm1.trans h1),
           F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 11) (by norm_num) (hm2.trans h2)⟩
  FA_d4neg := fun w => -F_shift (by norm_num) ((11 : ℤ_[11]) * m.a0_d4) m.cA_d4 (-w)
  FB_d4neg := fun w => -F_shift (by norm_num) ((11 : ℤ_[11]) * m.b0_d4) m.cB_d4 (-w)
  RA_d4neg := fun w => -R_tiny_divP (by norm_num) m.cA_d4 (-w)
  RB_d4neg := fun w => -R_tiny_divP (by norm_num) m.cB_d4 (-w)
  hFA_d4neg := fun w => by rw [← m.hcA_d4_0]; simpa using neg_F_shift_eq_p_mul (p := 11) (by norm_num) m.a0_d4 m.cA_d4 w
  hFB_d4neg := fun w => by rw [← m.hcB_d4_0]; simpa using neg_F_shift_eq_p_mul (p := 11) (by norm_num) m.b0_d4 m.cB_d4 w
  t_d4neg := fun u _ _ => uniformizerP 11 4 u
  t_d4neg_zero_of_ann := by
    intro u v h hd h1 h2
    obtain ⟨hm1, hm2⟩ := m.local_match_d4neg u v h hd
    exact ⟨neg_eq_zero.mpr (F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 11) (by norm_num) (by rw [hm1, h1, neg_zero])),
           neg_eq_zero.mpr (F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 11) (by norm_num) (by rw [hm2, h2, neg_zero]))⟩
  -- d9 = (9, ±5)
  u0_d9 := m.u0_d9; hu0_d9_congr := m.hu0_d9_congr
  dv_d9 := m.dv_d9; hdv_d9_dvd := m.hdv_d9_dvd
  F_d9pos := F_shift (by norm_num) ((11 : ℤ_[11]) * m.u0_d9) m.c_d9
  R_d9pos := R_tiny_divP (by norm_num) m.c_d9
  hF_d9pos := fun w => by rw [← m.hc_d9_0]; simpa using F_shift_eq_p_mul (p := 11) (by norm_num) m.u0_d9 m.c_d9 w
  t_d9pos := fun u _ _ => uniformizerP 11 9 u
  t_d9pos_zero_of_ann := by
    intro u v h hd h11
    exact F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 11) (by norm_num)
      ((m.local_match_d9pos u v h hd).trans h11)
  F_d9neg := fun w => -F_shift (by norm_num) ((11 : ℤ_[11]) * m.u0_d9) m.c_d9 (-w)
  R_d9neg := fun w => -R_tiny_divP (by norm_num) m.c_d9 (-w)
  hF_d9neg := fun w => by rw [← m.hc_d9_0]; simpa using neg_F_shift_eq_p_mul (p := 11) (by norm_num) m.u0_d9 m.c_d9 w
  t_d9neg := fun u _ _ => uniformizerP 11 9 u
  t_d9neg_zero_of_ann := by
    intro u v h hd h11
    exact neg_eq_zero.mpr (F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 11) (by norm_num)
      (by rw [m.local_match_d9neg u v h hd, h11, neg_zero]))
  -- d10 = (10, ±5)
  a0_d10 := m.a0_d10; b0_d10 := m.b0_d10; dA_d10 := m.dA_d10; dB_d10 := m.dB_d10
  ha0_d10_congr := m.ha0_d10_congr; hb0_d10_congr := m.hb0_d10_congr
  hdA_d10_congr := m.hdA_d10_congr; hdB_d10_congr := m.hdB_d10_congr
  FA_d10pos := F_shift (by norm_num) ((11 : ℤ_[11]) * m.a0_d10) m.cA_d10
  FB_d10pos := F_shift (by norm_num) ((11 : ℤ_[11]) * m.b0_d10) m.cB_d10
  RA_d10pos := R_tiny_divP (by norm_num) m.cA_d10
  RB_d10pos := R_tiny_divP (by norm_num) m.cB_d10
  hFA_d10pos := fun w => by rw [← m.hcA_d10_0]; simpa using F_shift_eq_p_mul (p := 11) (by norm_num) m.a0_d10 m.cA_d10 w
  hFB_d10pos := fun w => by rw [← m.hcB_d10_0]; simpa using F_shift_eq_p_mul (p := 11) (by norm_num) m.b0_d10 m.cB_d10 w
  t_d10pos := fun u _ _ => uniformizerP 11 10 u
  t_d10pos_zero_of_ann := by
    intro u v h hd h1 h2
    obtain ⟨hm1, hm2⟩ := m.local_match_d10pos u v h hd
    exact ⟨F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 11) (by norm_num) (hm1.trans h1),
           F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 11) (by norm_num) (hm2.trans h2)⟩
  FA_d10neg := fun w => -F_shift (by norm_num) ((11 : ℤ_[11]) * m.a0_d10) m.cA_d10 (-w)
  FB_d10neg := fun w => -F_shift (by norm_num) ((11 : ℤ_[11]) * m.b0_d10) m.cB_d10 (-w)
  RA_d10neg := fun w => -R_tiny_divP (by norm_num) m.cA_d10 (-w)
  RB_d10neg := fun w => -R_tiny_divP (by norm_num) m.cB_d10 (-w)
  hFA_d10neg := fun w => by rw [← m.hcA_d10_0]; simpa using neg_F_shift_eq_p_mul (p := 11) (by norm_num) m.a0_d10 m.cA_d10 w
  hFB_d10neg := fun w => by rw [← m.hcB_d10_0]; simpa using neg_F_shift_eq_p_mul (p := 11) (by norm_num) m.b0_d10 m.cB_d10 w
  t_d10neg := fun u _ _ => uniformizerP 11 10 u
  t_d10neg_zero_of_ann := by
    intro u v h hd h1 h2
    obtain ⟨hm1, hm2⟩ := m.local_match_d10neg u v h hd
    exact ⟨neg_eq_zero.mpr (F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 11) (by norm_num) (by rw [hm1, h1, neg_zero])),
           neg_eq_zero.mpr (F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 11) (by norm_num) (by rw [hm2, h2, neg_zero]))⟩

theorem t17_p11_C17_affine_u_eq_zero_of_minimal_ag (m : T17MinimalAGInterfaceP11)
    (u v : ℚ) (h : v ^ 2 = fCurveQ 16 u) : u = 0 := by
  let cert := m.toColemanCertP11
  have hfin := cert.finite_index (cert.ajAff u v h)
  have h_w1 := annihilates_vec_of_finite_index cert.L cert.D (cert.ajAff u v h) hfin cert.w1 cert.ann1
  have h_w2 := annihilates_vec_of_finite_index cert.L cert.D (cert.ajAff u v h) hfin cert.w2 cert.ann2
  have h_w3 := annihilates_vec_of_finite_index cert.L cert.D (cert.ajAff u v h) hfin cert.w3 cert.ann3
  have h_w11 := annihilates_vec_of_finite_index cert.L cert.D (cert.ajAff u v h) hfin cert.w11 cert.ann11
  have hz0_u := t17_unit_w1_0_of_congr cert.hw_z0_congr
  match hd : cert.diskAff u v h with
  | T17Disk11.inf => exact absurd hd (cert.not_inf_of_affine u v h)
  | T17Disk11.zeroPos =>
    exact cert.u_eq_zero_of_t_zpos u v h hd
      (strassmann_unique_zero_at_zero cert.hF_zpos_0 cert.hF_zpos_eq hz0_u cert.hR_zpos_dvd _
        (cert.t_zpos_zero_of_ann u v h hd h_w1))
  | T17Disk11.zeroNeg =>
    exact cert.u_eq_zero_of_t_zneg u v h hd
      (strassmann_unique_zero_at_zero cert.hF_zneg_0 cert.hF_zneg_eq (not_dvd_p_neg hz0_u)
        cert.hR_zneg_dvd _ (cert.t_zneg_zero_of_ann u v h hd h_w1))
  | T17Disk11.d1Pos =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d1_congr t17_unit_d1_int
    exact absurd (cert.t_d1pos_zero_of_ann u v h hd h_w3)
      (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d1pos hu cert.hdv_d1_dvd _)
  | T17Disk11.d1Neg =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d1_congr t17_unit_d1_int
    exact absurd (cert.t_d1neg_zero_of_ann u v h hd h_w3)
      (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d1neg (not_dvd_p_neg hu) cert.hdv_d1_dvd _)
  | T17Disk11.d4Pos =>
    have hdet := not_dvd_p_det_of_congr cert.ha0_d4_congr cert.hb0_d4_congr cert.hdA_d4_congr
      cert.hdB_d4_congr t17_det_d4_int
    exact absurd (cert.t_d4pos_zero_of_ann u v h hd h_w1 h_w2)
      (strassmann_two_diff_no_common_zero cert.hFA_d4pos cert.hFB_d4pos hdet _)
  | T17Disk11.d4Neg =>
    have hdet := not_dvd_p_det_of_congr cert.ha0_d4_congr cert.hb0_d4_congr cert.hdA_d4_congr
      cert.hdB_d4_congr t17_det_d4_int
    exact absurd (cert.t_d4neg_zero_of_ann u v h hd h_w1 h_w2)
      (strassmann_involution_symmetric cert.hFA_d4neg cert.hFB_d4neg hdet _)
  | T17Disk11.d9Pos =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d9_congr t17_unit_d9_int
    exact absurd (cert.t_d9pos_zero_of_ann u v h hd h_w11)
      (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d9pos hu cert.hdv_d9_dvd _)
  | T17Disk11.d9Neg =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d9_congr t17_unit_d9_int
    exact absurd (cert.t_d9neg_zero_of_ann u v h hd h_w11)
      (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d9neg (not_dvd_p_neg hu) cert.hdv_d9_dvd _)
  | T17Disk11.d10Pos =>
    have hdet := not_dvd_p_det_of_congr cert.ha0_d10_congr cert.hb0_d10_congr cert.hdA_d10_congr
      cert.hdB_d10_congr t17_det_d10_int
    exact absurd (cert.t_d10pos_zero_of_ann u v h hd h_w1 h_w2)
      (strassmann_two_diff_no_common_zero cert.hFA_d10pos cert.hFB_d10pos hdet _)
  | T17Disk11.d10Neg =>
    have hdet := not_dvd_p_det_of_congr cert.ha0_d10_congr cert.hb0_d10_congr cert.hdA_d10_congr
      cert.hdB_d10_congr t17_det_d10_int
    exact absurd (cert.t_d10neg_zero_of_ann u v h hd h_w1 h_w2)
      (strassmann_involution_symmetric cert.hFA_d10neg cert.hFB_d10neg hdet _)

theorem t17_p11_no_pos_goormaghtigh_of_minimal_ag (m : T17MinimalAGInterfaceP11)
    {x y : ℕ} (hy : 0 < y) (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 34, y ^ i) : False :=
  no_goormaghtigh_of_fCurveQ_affine 16 (t17_p11_C17_affine_u_eq_zero_of_minimal_ag m) hy h

theorem t17_p11_no_raw_of_minimal_ag (m : T17MinimalAGInterfaceP11)
    {x y : ℕ} (hy : 2 ≤ y) (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 34 - 1) : False :=
  no_raw_of_fCurveQ_affine 16 (t17_p11_C17_affine_u_eq_zero_of_minimal_ag m) hy h

/-! ### Section 5: `t = 18` (`C_18`, genus 17, rank 11, **`GRH=1`**, `p = 11`, prec `4` matrix)

**HONESTY NOTE**: `t = 18` is **`GRH=1`** (`t18_selmer` has `certify=0`; no `GRH=0`
class-group closure exists yet).
-/

def f18Q (u : ℚ) : ℚ := fCurveQ 17 u

theorem f18Q_eq_geomCurveQ (u : ℚ) : f18Q u = geomCurveQ 18 u :=
  (geomCurveQ_eq_fCurveQ 17 u).symm

theorem f18Q_ne_zero (u : ℚ) : f18Q u ≠ 0 :=
  fCurveQ_ne_zero 17 (by omega) u

def t18_fcoeffs : List ℤ :=
  [3, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9,
   5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1]

def t18Mod (u : ZMod 11) : ZMod 11 := evalMod 11 t18_fcoeffs u

def t18JCard11 : ℕ := 710478375001846944

theorem t18_orbit_orders_dvd_card :
    177619593750461736 ∣ t18JCard11 ∧ 59206531250153912 ∣ t18JCard11 ∧
    177619593750461736 ∣ t18JCard11 ∧ 59206531250153912 ∣ t18JCard11 ∧
    44404898437615434 ∣ t18JCard11 ∧ 14801632812538478 ∣ t18JCard11 ∧
    29603265625076956 ∣ t18JCard11 ∧ 177619593750461736 ∣ t18JCard11 ∧
    177619593750461736 ∣ t18JCard11 ∧ 2166092606712948 ∣ t18JCard11 ∧
    177619593750461736 ∣ t18JCard11 := by
  unfold t18JCard11; norm_num

def t18AffinePts11 : List (ZMod 11 × ZMod 11) :=
  [(0, 5), (0, 6), (1, 5), (1, 6), (2, 4), (2, 7), (3, 5),
   (3, 6), (4, 4), (4, 7), (5, 5), (5, 6), (9, 5), (9, 6)]

theorem t18Mod_split (u : ZMod 11) :
    t18Mod u =
      evalMod 11 [3, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9] u +
      u ^ 18 * evalMod 11 [5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1] u := by
  unfold t18Mod t18_fcoeffs
  exact evalMod_append 11
    [3, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9]
    [5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1, 3, 9, 5, 4, 1] u

theorem t18AffinePts11_complete :
    t18AffinePts11.length = 14 ∧
    ∀ u v : ZMod 11, v ^ 2 = t18Mod u ↔ (u, v) ∈ t18AffinePts11 :=
  ⟨by decide, fun u v => by rw [t18Mod_split u]; fin_cases u <;> fin_cases v <;> decide⟩

theorem t18_known_reduction_11 :
    (17179869184 : ZMod 11) = 5 ∧ (-17179869184 : ZMod 11) = 6 ∧
    ((0 : ZMod 11), (5 : ZMod 11)) ∈ t18AffinePts11 ∧
    ((0 : ZMod 11), (6 : ZMod 11)) ∈ t18AffinePts11 := by decide

theorem t18_f18Mod_eq_t18Mod :
    ∀ u : ZMod 11,
      (4 : ZMod 11) ^ 34 +
        ∑ j ∈ Finset.range 35, (4 : ZMod 11) ^ (34 - j) * u ^ (j + 1) = t18Mod u := by
  intro u
  rw [t18Mod_split u]
  fin_cases u <;> decide

theorem t18_u_mod11_cases :
    ∀ u v : ZMod 11, v ^ 2 = t18Mod u →
      u = 0 ∨ u = 1 ∨ u = 2 ∨ u = 3 ∨ u = 4 ∨ u = 5 ∨ u = 9 := by
  intro u v h
  have hmem := (t18AffinePts11_complete.2 u v).mp h
  simp only [t18AffinePts11, List.mem_cons, List.not_mem_nil, or_false, Prod.mk.injEq] at hmem
  rcases hmem with ⟨rfl, _⟩ | ⟨rfl, _⟩ | ⟨rfl, _⟩ | ⟨rfl, _⟩ | ⟨rfl, _⟩ | ⟨rfl, _⟩ | ⟨rfl, _⟩ |
    ⟨rfl, _⟩ | ⟨rfl, _⟩ | ⟨rfl, _⟩ | ⟨rfl, _⟩ | ⟨rfl, _⟩ | ⟨rfl, _⟩ | ⟨rfl, _⟩ <;> simp

/-- Unconditional `𝔽_11`-reduction of `C_18` for any affine point with `‖u‖_11 ≤ 1`. -/
theorem t18_reduction_u_mod11 {u v : ℚ} (h : v ^ 2 = f18Q u) (hu : ‖(u : ℚ_[11])‖ ≤ 1) :
    ‖(u : ℚ_[11])‖ < 1 ∨ ‖(u : ℚ_[11]) - 1‖ < 1 ∨ ‖(u : ℚ_[11]) - 2‖ < 1 ∨
    ‖(u : ℚ_[11]) - 3‖ < 1 ∨ ‖(u : ℚ_[11]) - 4‖ < 1 ∨ ‖(u : ℚ_[11]) - 5‖ < 1 ∨
    ‖(u : ℚ_[11]) - 9‖ < 1 := by
  have hf_le : ‖((f18Q u : ℚ) : ℚ_[11])‖ ≤ 1 := by
    rw [f18Q_eq_geomCurveQ]; exact norm_geomCurveQ_le_one (p := 11) 18 hu
  have hv_le : ‖(v : ℚ_[11])‖ ≤ 1 := norm_v_le_one_of_norm_f_le_one h hf_le
  let uz : ℤ_[11] := ⟨(u : ℚ_[11]), hu⟩
  let vz : ℤ_[11] := ⟨(v : ℚ_[11]), hv_le⟩
  have hzv : vz ^ 2 =
      (4 : ℤ_[11]) ^ 34 +
        ∑ j ∈ Finset.range 35, (4 : ℤ_[11]) ^ (34 - j) * uz ^ (j + 1) := by
    apply Subtype.ext
    change (v : ℚ_[11]) ^ 2 = _
    have hq := congrArg (fun q : ℚ => (q : ℚ_[11])) h
    rw [f18Q_eq_geomCurveQ] at hq
    unfold geomCurveQ at hq
    simp only [show 2 * 18 - 2 = 34 by norm_num, show 2 * 18 - 1 = 35 by norm_num] at hq
    push_cast at hq ⊢; exact hq
  have hm : (PadicInt.toZMod vz) ^ 2 = t18Mod (PadicInt.toZMod uz) := by
    have := congrArg (PadicInt.toZMod (p := 11)) hzv
    simp only [map_pow, map_add, map_sum, map_mul, map_ofNat] at this
    rwa [t18_f18Mod_eq_t18Mod] at this
  rcases t18_u_mod11_cases _ _ hm with h0 | h1 | h2 | h3 | h4 | h5 | h9
  · left
    simpa [uz] using (norm_sub_lt_one_iff_toZMod_eq (p := 11) (x := uz) (r := 0)).mpr (by simpa using h0)
  · right; left
    simpa [uz] using (norm_sub_lt_one_iff_toZMod_eq (p := 11) (x := uz) (r := 1)).mpr (by simpa using h1)
  · right; right; left
    simpa [uz] using (norm_sub_lt_one_iff_toZMod_eq (p := 11) (x := uz) (r := 2)).mpr (by simpa using h2)
  · right; right; right; left
    simpa [uz] using (norm_sub_lt_one_iff_toZMod_eq (p := 11) (x := uz) (r := 3)).mpr (by simpa using h3)
  · right; right; right; right; left
    simpa [uz] using (norm_sub_lt_one_iff_toZMod_eq (p := 11) (x := uz) (r := 4)).mpr (by simpa using h4)
  · right; right; right; right; right; left
    simpa [uz] using (norm_sub_lt_one_iff_toZMod_eq (p := 11) (x := uz) (r := 5)).mpr (by simpa using h5)
  · right; right; right; right; right; right
    simpa [uz] using (norm_sub_lt_one_iff_toZMod_eq (p := 11) (x := uz) (r := 9)).mpr (by simpa using h9)

-- Concrete mod-`11^4` Coleman matrix & annihilators (from `wall2_t18_coleman_cert.lean`)
def t18_L0 : List ℤ := [506, 4466, 11, 4026, 7579, 11715, 13156, 3982, 3300, 1881, 11242, 9218, 1936, 11352, 198, 10472, 5236]
def t18_L1 : List ℤ := [12782, 13101, 3168, 2288, 2387, 847, 66, 7414, 7931, 5258, 13926, 3355, 3234, 7062, 4862, 10549, 13761]
def t18_L2 : List ℤ := [10791, 4983, 9570, 9702, 12815, 1397, 11726, 12144, 3806, 3982, 10208, 1595, 1111, 6886, 12881, 594, 4246]
def t18_L3 : List ℤ := [13596, 1837, 11099, 9691, 1947, 7733, 6578, 3498, 1804, 2629, 55, 8712, 11066, 8965, 6204, 1122, 9867]
def t18_L4 : List ℤ := [2101, 6061, 6028, 5467, 12870, 1518, 14333, 2211, 5918, 7458, 2860, 6006, 5291, 7469, 4455, 8800, 3707]
def t18_L5 : List ℤ := [12254, 5720, 14597, 2640, 13706, 13915, 3652, 6292, 1870, 13442, 8855, 3080, 869, 5214, 4763, 7590, 308]
def t18_L6 : List ℤ := [14069, 12386, 12826, 2002, 3267, 13354, 9713, 14355, 6160, 11792, 715, 5709, 11825, 957, 1397, 10329, 572]
def t18_L7 : List ℤ := [8217, 12870, 440, 8591, 10186, 14212, 5797, 825, 6127, 12287, 12375, 7722, 1133, 2860, 55, 9240, 77]
def t18_L8 : List ℤ := [8965, 10351, 2211, 9779, 12364, 1551, 2189, 8415, 11737, 14102, 6886, 506, 5874, 4895, 6094, 7953, 1309]
def t18_L9 : List ℤ := [6028, 14421, 814, 4202, 10054, 11066, 407, 13794, 2728, 13684, 6039, 11286, 6556, 14410, 9053, 825, 8723]
def t18_L10 : List ℤ := [748, 33, 10274, 5731, 4719, 8008, 1848, 13783, 1188, 10901, 3014, 5247, 11132, 4114, 12474, 3311, 12826]
def t18_w1 : List ℤ := [11019, 11576, 10134, 440, 12968, 8559, 1726, 13172, 5649, 9651, 2710, 1, 0, 0, 0, 0, 0]
def t18_w2 : List ℤ := [6936, 5277, 1619, 9271, 12527, 10981, 5230, 1049, 1205, 61, 730, 0, 1, 0, 0, 0, 0]
def t18_w4 : List ℤ := [11905, 8592, 7026, 12811, 815, 10574, 13468, 7151, 10549, 13417, 3861, 0, 0, 0, 1, 0, 0]
def t18_w5 : List ℤ := [3865, 5164, 5504, 2919, 13799, 6401, 7421, 1604, 6596, 14633, 12446, 0, 0, 0, 0, 1, 0]
def t18_w6 : List ℤ := [8185, 5420, 949, 13789, 11057, 11164, 9744, 1774, 2393, 1030, 8677, 0, 0, 0, 0, 0, 1]

noncomputable def t18_w1_witness (k : Fin 17) : ℤ_[11] := ((t18_w1.getD k.val 0 : ℤ) : ℤ_[11])
noncomputable def t18_w2_witness (k : Fin 17) : ℤ_[11] := ((t18_w2.getD k.val 0 : ℤ) : ℤ_[11])
noncomputable def t18_w4_witness (k : Fin 17) : ℤ_[11] := ((t18_w4.getD k.val 0 : ℤ) : ℤ_[11])
noncomputable def t18_w5_witness (k : Fin 17) : ℤ_[11] := ((t18_w5.getD k.val 0 : ℤ) : ℤ_[11])
noncomputable def t18_w6_witness (k : Fin 17) : ℤ_[11] := ((t18_w6.getD k.val 0 : ℤ) : ℤ_[11])

theorem t18_ortho_mod_11_4 :
    (11 : ℤ) ^ 4 ∣ dotList t18_w1 t18_L0 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w1 t18_L1 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w1 t18_L2 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w1 t18_L3 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w1 t18_L4 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w1 t18_L5 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w1 t18_L6 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w1 t18_L7 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w1 t18_L8 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w1 t18_L9 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w1 t18_L10 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w2 t18_L0 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w2 t18_L1 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w2 t18_L2 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w2 t18_L3 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w2 t18_L4 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w2 t18_L5 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w2 t18_L6 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w2 t18_L7 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w2 t18_L8 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w2 t18_L9 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w2 t18_L10 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w4 t18_L0 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w4 t18_L1 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w4 t18_L2 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w4 t18_L3 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w4 t18_L4 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w4 t18_L5 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w4 t18_L6 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w4 t18_L7 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w4 t18_L8 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w4 t18_L9 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w4 t18_L10 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w5 t18_L0 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w5 t18_L1 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w5 t18_L2 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w5 t18_L3 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w5 t18_L4 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w5 t18_L5 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w5 t18_L6 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w5 t18_L7 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w5 t18_L8 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w5 t18_L9 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w5 t18_L10 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w6 t18_L0 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w6 t18_L1 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w6 t18_L2 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w6 t18_L3 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w6 t18_L4 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w6 t18_L5 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w6 t18_L6 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w6 t18_L7 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w6 t18_L8 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w6 t18_L9 ∧
    (11 : ℤ) ^ 4 ∣ dotList t18_w6 t18_L10 := by
  refine ⟨by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide,
          by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide,
          by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide,
          by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide,
          by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide⟩

theorem t18_unit_oo_int : ¬ ((11 : ℤ) ∣ (1 : ℤ)) := by norm_num
theorem t18_unit_z0_int : ¬ ((11 : ℤ) ∣ (8 : ℤ)) := by norm_num
theorem t18_det_d1_int : ¬ ((11 : ℤ) ∣ ((2 : ℤ) * 8 - (7 : ℤ) * 1)) := by norm_num
theorem t18_det_d2_int : ¬ ((11 : ℤ) ∣ ((3 : ℤ) * 4 - (5 : ℤ) * 8)) := by norm_num
theorem t18_det_d3_int : ¬ ((11 : ℤ) ∣ ((4 : ℤ) * 8 - (7 : ℤ) * 7)) := by norm_num
theorem t18_det_d4_int : ¬ ((11 : ℤ) ∣ ((1 : ℤ) * 10 - (10 : ℤ) * 5)) := by norm_num
theorem t18_unit_d5_int : ¬ ((11 : ℤ) ∣ (7 : ℤ)) := by norm_num
theorem t18_unit_d9_int : ¬ ((11 : ℤ) ∣ (1 : ℤ)) := by norm_num

theorem t18_unit_w1_0_witness : ¬ ((11 : ℤ_[11]) ∣ t18_w1_witness 0) := by
  change ¬ ((11 : ℤ_[11]) ∣ (11019 : ℤ_[11]))
  exact not_dvd_p_of_int_not_dvd (by norm_num)

theorem t18_unit_w1_11_witness : ¬ ((11 : ℤ_[11]) ∣ t18_w1_witness 11) := by
  change ¬ ((11 : ℤ_[11]) ∣ (1 : ℤ_[11]))
  exact not_dvd_p_of_int_not_dvd (by norm_num)

theorem t18_unit_w2_0_witness : ¬ ((11 : ℤ_[11]) ∣ t18_w2_witness 0) := by
  change ¬ ((11 : ℤ_[11]) ∣ (6936 : ℤ_[11]))
  exact not_dvd_p_of_int_not_dvd (by norm_num)

theorem t18_unit_w2_12_witness : ¬ ((11 : ℤ_[11]) ∣ t18_w2_witness 12) := by
  change ¬ ((11 : ℤ_[11]) ∣ (1 : ℤ_[11]))
  exact not_dvd_p_of_int_not_dvd (by norm_num)

theorem t18_unit_w4_0_witness : ¬ ((11 : ℤ_[11]) ∣ t18_w4_witness 0) := by
  change ¬ ((11 : ℤ_[11]) ∣ (11905 : ℤ_[11]))
  exact not_dvd_p_of_int_not_dvd (by norm_num)

theorem t18_unit_w4_14_witness : ¬ ((11 : ℤ_[11]) ∣ t18_w4_witness 14) := by
  change ¬ ((11 : ℤ_[11]) ∣ (1 : ℤ_[11]))
  exact not_dvd_p_of_int_not_dvd (by norm_num)

theorem t18_unit_w5_0_witness : ¬ ((11 : ℤ_[11]) ∣ t18_w5_witness 0) := by
  change ¬ ((11 : ℤ_[11]) ∣ (3865 : ℤ_[11]))
  exact not_dvd_p_of_int_not_dvd (by norm_num)

theorem t18_unit_w5_15_witness : ¬ ((11 : ℤ_[11]) ∣ t18_w5_witness 15) := by
  change ¬ ((11 : ℤ_[11]) ∣ (1 : ℤ_[11]))
  exact not_dvd_p_of_int_not_dvd (by norm_num)

theorem t18_unit_w6_0_witness : ¬ ((11 : ℤ_[11]) ∣ t18_w6_witness 0) := by
  change ¬ ((11 : ℤ_[11]) ∣ (8185 : ℤ_[11]))
  exact not_dvd_p_of_int_not_dvd (by norm_num)

theorem t18_unit_w6_16_witness : ¬ ((11 : ℤ_[11]) ∣ t18_w6_witness 16) := by
  change ¬ ((11 : ℤ_[11]) ∣ (1 : ℤ_[11]))
  exact not_dvd_p_of_int_not_dvd (by norm_num)

theorem t18_unit_w1_0_of_congr {c : ℤ_[11]}
    (hc : (11 : ℤ_[11]) ∣ c - (8 : ℤ_[11])) : ¬ ((11 : ℤ_[11]) ∣ c) :=
  not_dvd_p_of_congr_int hc t18_unit_z0_int

/-- Exact `11×11` minor of `L / 11` on 0-indexed cols `[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10]` mod `11`. -/
def t18_L1piv : Matrix (Fin 11) (Fin 11) (ZMod 11) :=
  !![2, 10, 1, 3, 7, 9, 8, 10, 3, 6, 10;
     7, 3, 2, 10, 8, 0, 6, 3, 6, 5, 1;
     2, 2, 1, 2, 10, 6, 10, 4, 5, 10, 4;
     4, 2, 8, 1, 1, 10, 4, 10, 10, 8, 5;
     4, 1, 9, 2, 4, 6, 5, 3, 10, 7, 7;
     3, 3, 7, 9, 3, 0, 2, 0, 5, 1, 2;
     3, 4, 0, 6, 0, 4, 3, 7, 10, 5, 10;
     10, 4, 7, 0, 2, 5, 10, 9, 7, 6, 3;
     1, 6, 3, 9, 2, 9, 1, 6, 0, 6, 10;
     9, 2, 8, 8, 1, 5, 4, 0, 6, 1, 10;
     2, 3, 10, 4, 0, 2, 3, 10, 9, 1, 10]

def t18_Emat : Matrix (Fin 11) (Fin 11) (ZMod 11) :=
  !![1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0;
     2, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0;
     4, 8, 1, 0, 0, 0, 0, 0, 0, 0, 0;
     5, 4, 1, 1, 0, 0, 0, 0, 0, 0, 0;
     6, 4, 4, 9, 1, 0, 0, 0, 0, 0, 0;
     1, 10, 2, 2, 3, 0, 1, 0, 0, 0, 0;
     4, 5, 4, 8, 6, 1, 0, 0, 0, 0, 0;
     0, 9, 2, 3, 2, 9, 10, 1, 0, 0, 0;
     10, 3, 6, 3, 9, 4, 10, 1, 1, 0, 0;
     9, 3, 9, 3, 3, 0, 10, 9, 10, 1, 0;
     9, 6, 3, 7, 7, 7, 10, 9, 4, 8, 1]

def t18_Umat : Matrix (Fin 11) (Fin 11) (ZMod 11) :=
  !![2, 10, 1, 3, 7, 9, 8, 10, 3, 6, 10;
     0, 1, 4, 5, 0, 7, 0, 1, 1, 6, 10;
     0, 0, 10, 6, 3, 9, 2, 2, 10, 8, 8;
     0, 0, 0, 3, 1, 6, 1, 10, 10, 2, 8;
     0, 0, 0, 0, 6, 9, 10, 5, 8, 10, 0;
     0, 0, 0, 0, 0, 8, 4, 7, 1, 8, 3;
     0, 0, 0, 0, 0, 0, 1, 4, 9, 9, 2;
     0, 0, 0, 0, 0, 0, 0, 7, 2, 3, 2;
     0, 0, 0, 0, 0, 0, 0, 0, 6, 2, 7;
     0, 0, 0, 0, 0, 0, 0, 0, 0, 6, 6;
     0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1]

theorem t18_E_mul_L1piv_eq_U : t18_Emat * t18_L1piv = t18_Umat := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [t18_Emat, t18_L1piv, t18_Umat, Matrix.mul_apply, Fin.sum_univ_succ] <;> decide

theorem t18_Umat_upper : t18_Umat.IsUpperTriangular := by
  intro i j hij; fin_cases i <;> fin_cases j <;> simp [t18_Umat] at hij ⊢

theorem t18_Umat_det_ne_zero : t18_Umat.det ≠ 0 := by
  rw [Matrix.det_of_isUpperTriangular t18_Umat_upper]
  simp [t18_Umat, Fin.prod_univ_succ]
  decide

theorem t18_L1piv_det_ne_zero : t18_L1piv.det ≠ 0 := by
  intro h
  apply t18_Umat_det_ne_zero
  rw [← t18_E_mul_L1piv_eq_U, Matrix.det_mul, h, mul_zero]

def t18_Lrows : Fin 11 → List ℤ :=
  ![t18_L0, t18_L1, t18_L2, t18_L3, t18_L4, t18_L5, t18_L6, t18_L7, t18_L8, t18_L9, t18_L10]

theorem t18_L1_rows_match_piv :
    ∀ i j : Fin 11,
      11 ∣ (t18_Lrows i).getD j.val 0 ∧
      (((t18_Lrows i).getD j.val 0 / 11 : ℤ) : ZMod 11) = t18_L1piv i j :=
  rows_match_piv_of_all t18_Lrows t18_L1piv (by decide)

/-- Fast `11×11` minor valuation lift: `v_11(det(11 • M)) = 11` in `ℤ_[11]` with strictly zero `11!` expansion. -/
theorem t18_minor_det_val11_of_congr (M : Matrix (Fin 11) (Fin 11) ℤ_[11])
    (hcongr : ∀ i j : Fin 11,
      (11 : ℤ_[11]) ∣ M i j - (((t18_Lrows i).getD j.val 0 / 11 : ℤ) : ℤ_[11])) :
    (11 : ℤ_[11]) ^ 11 ∣ ((11 : ℤ_[11]) • M).det ∧
    ¬ ((11 : ℤ_[11]) ^ 12 ∣ ((11 : ℤ_[11]) • M).det) := by
  refine matrix_smul_p_det_val_eq M t18_L1piv ?_ t18_L1piv_det_ne_zero
  intro i j
  have hsub : PadicInt.toZMod (M i j - (((t18_Lrows i).getD j.val 0 / 11 : ℤ) : ℤ_[11])) = 0 :=
    toZMod_eq_zero_iff_dvd_p.mpr (hcongr i j)
  rw [map_sub, map_intCast, sub_eq_zero] at hsub
  rw [hsub]
  exact (t18_L1_rows_match_piv i j).2

/-- Rank-11 linear independence lift from congruence to `t18_Lrows` mod `11^2` (via `t18_Emat * t18_L1piv = t18_Umat`,
strictly zero `11!` expansion). -/
theorem t18_linearIndependent_of_minor_congr
    {J : Type*} [AddCommGroup J]
    (L : J →+ (Fin 17 → ℚ_[11])) (D : Fin 11 → J)
    (M : Matrix (Fin 11) (Fin 11) ℤ_[11])
    (hscale : ∀ i j : Fin 11, L (D i) (Fin.castLE (by omega) j) = (11 : ℚ_[11]) * (M i j : ℚ_[11]))
    (hcongr : ∀ i j : Fin 11,
      (11 : ℤ_[11]) ∣ M i j - (((t18_Lrows i).getD j.val 0 / 11 : ℤ) : ℤ_[11])) :
    LinearIndependent ℤ D := by
  refine linearIndependent_of_scaled_minor_congr L D (Fin.castLE (by omega)) M t18_L1piv
    hscale ?_ t18_L1piv_det_ne_zero
  intro i j
  have hsub : PadicInt.toZMod (M i j - (((t18_Lrows i).getD j.val 0 / 11 : ℤ) : ℤ_[11])) = 0 :=
    toZMod_eq_zero_iff_dvd_p.mpr (hcongr i j)
  rw [map_sub, map_intCast, sub_eq_zero] at hsub
  rw [hsub]
  exact (t18_L1_rows_match_piv i j).2

inductive T18Disk11
  | inf | zeroPos | zeroNeg
  | d1Pos | d1Neg | d2Pos | d2Neg | d3Pos | d3Neg
  | d4Pos | d4Neg | d5Pos | d5Neg | d9Pos | d9Neg
  deriving DecidableEq

theorem t18_p11_disk0_dichotomy {u v : ℚ} (h : v ^ 2 = f18Q u) (hu : ‖(u : ℚ_[11])‖ < 1) :
    (‖(v : ℚ_[11]) - 17179869184‖ < 1 ∨ ‖(v : ℚ_[11]) + 17179869184‖ < 1) ∧
    ¬ (‖(v : ℚ_[11]) - 17179869184‖ < 1 ∧ ‖(v : ℚ_[11]) + 17179869184‖ < 1) := by
  have hf : ‖((f18Q u : ℚ) : ℚ_[11]) - ((17179869184 : ℤ) : ℚ_[11]) ^ 2‖ < 1 := by
    rw [f18Q_eq_geomCurveQ]
    have h4 : ((17179869184 : ℤ) : ℚ_[11]) ^ 2 = (4 : ℚ_[11]) ^ (2 * 18 - 2) := by norm_num
    rw [h4]
    exact norm_geomCurveQ_sub_const_lt_one (p := 11) 18 hu
  exact disk_dichotomy_of_norm_sub_sq_lt_one h hf (by norm_num)

theorem t18_p11_disk1_dichotomy {u v : ℚ} (h : v ^ 2 = f18Q u) (hu : ‖(u : ℚ_[11]) - 1‖ < 1) :
    (‖(v : ℚ_[11]) - 5‖ < 1 ∨ ‖(v : ℚ_[11]) + 5‖ < 1) ∧
    ¬ (‖(v : ℚ_[11]) - 5‖ < 1 ∧ ‖(v : ℚ_[11]) + 5‖ < 1) :=
  geomCurveQ_disk_dichotomy_of_zmod f18Q_eq_geomCurveQ h hu (by decide) (by norm_num)

theorem t18_p11_disk2_dichotomy {u v : ℚ} (h : v ^ 2 = f18Q u) (hu : ‖(u : ℚ_[11]) - 2‖ < 1) :
    (‖(v : ℚ_[11]) - 4‖ < 1 ∨ ‖(v : ℚ_[11]) + 4‖ < 1) ∧
    ¬ (‖(v : ℚ_[11]) - 4‖ < 1 ∧ ‖(v : ℚ_[11]) + 4‖ < 1) :=
  geomCurveQ_disk_dichotomy_of_zmod f18Q_eq_geomCurveQ h hu (by decide) (by norm_num)

theorem t18_p11_disk3_dichotomy {u v : ℚ} (h : v ^ 2 = f18Q u) (hu : ‖(u : ℚ_[11]) - 3‖ < 1) :
    (‖(v : ℚ_[11]) - 5‖ < 1 ∨ ‖(v : ℚ_[11]) + 5‖ < 1) ∧
    ¬ (‖(v : ℚ_[11]) - 5‖ < 1 ∧ ‖(v : ℚ_[11]) + 5‖ < 1) :=
  geomCurveQ_disk_dichotomy_of_zmod f18Q_eq_geomCurveQ h hu (by decide) (by norm_num)

theorem t18_p11_disk4_dichotomy {u v : ℚ} (h : v ^ 2 = f18Q u) (hu : ‖(u : ℚ_[11]) - 4‖ < 1) :
    (‖(v : ℚ_[11]) - 4‖ < 1 ∨ ‖(v : ℚ_[11]) + 4‖ < 1) ∧
    ¬ (‖(v : ℚ_[11]) - 4‖ < 1 ∧ ‖(v : ℚ_[11]) + 4‖ < 1) :=
  geomCurveQ_disk_dichotomy_of_zmod f18Q_eq_geomCurveQ h hu (by decide) (by norm_num)

theorem t18_p11_disk5_dichotomy {u v : ℚ} (h : v ^ 2 = f18Q u) (hu : ‖(u : ℚ_[11]) - 5‖ < 1) :
    (‖(v : ℚ_[11]) - 5‖ < 1 ∨ ‖(v : ℚ_[11]) + 5‖ < 1) ∧
    ¬ (‖(v : ℚ_[11]) - 5‖ < 1 ∧ ‖(v : ℚ_[11]) + 5‖ < 1) :=
  geomCurveQ_disk_dichotomy_of_zmod f18Q_eq_geomCurveQ h hu (by decide) (by norm_num)

theorem t18_p11_disk9_dichotomy {u v : ℚ} (h : v ^ 2 = f18Q u) (hu : ‖(u : ℚ_[11]) - 9‖ < 1) :
    (‖(v : ℚ_[11]) - 5‖ < 1 ∨ ‖(v : ℚ_[11]) + 5‖ < 1) ∧
    ¬ (‖(v : ℚ_[11]) - 5‖ < 1 ∧ ‖(v : ℚ_[11]) + 5‖ < 1) :=
  geomCurveQ_disk_dichotomy_of_zmod f18Q_eq_geomCurveQ h hu (by decide) (by norm_num)

noncomputable def diskAff18_11 (u v : ℚ) (_h : v ^ 2 = f18Q u) : T18Disk11 :=
  if ‖(u : ℚ_[11])‖ < 1 then
    if ‖(v : ℚ_[11]) - 17179869184‖ < 1 then T18Disk11.zeroPos else T18Disk11.zeroNeg
  else if ‖(u : ℚ_[11]) - 1‖ < 1 then
    if ‖(v : ℚ_[11]) - 5‖ < 1 then T18Disk11.d1Pos else T18Disk11.d1Neg
  else if ‖(u : ℚ_[11]) - 2‖ < 1 then
    if ‖(v : ℚ_[11]) - 4‖ < 1 then T18Disk11.d2Pos else T18Disk11.d2Neg
  else if ‖(u : ℚ_[11]) - 3‖ < 1 then
    if ‖(v : ℚ_[11]) - 5‖ < 1 then T18Disk11.d3Pos else T18Disk11.d3Neg
  else if ‖(u : ℚ_[11]) - 4‖ < 1 then
    if ‖(v : ℚ_[11]) - 4‖ < 1 then T18Disk11.d4Pos else T18Disk11.d4Neg
  else if ‖(u : ℚ_[11]) - 5‖ < 1 then
    if ‖(v : ℚ_[11]) - 5‖ < 1 then T18Disk11.d5Pos else T18Disk11.d5Neg
  else if ‖(u : ℚ_[11]) - 9‖ < 1 then
    if ‖(v : ℚ_[11]) - 5‖ < 1 then T18Disk11.d9Pos else T18Disk11.d9Neg
  else T18Disk11.inf

theorem diskAff18_11_ne_inf_of_norm_le_one {u v : ℚ} (h : v ^ 2 = f18Q u)
    (hu : ‖(u : ℚ_[11])‖ ≤ 1) : diskAff18_11 u v h ≠ T18Disk11.inf := by
  unfold diskAff18_11
  rcases t18_reduction_u_mod11 h hu with h0 | h1 | h2 | h3 | h4 | h5 | h9
  · rw [ite_eq_left h0]; split_ifs <;> decide
  · split_ifs <;> decide
  · split_ifs <;> decide
  · split_ifs <;> decide
  · split_ifs <;> decide
  · split_ifs <;> decide
  · split_ifs <;> decide

theorem diskAff18_11_eq_zeroPos_implies {u v : ℚ} (h : v ^ 2 = f18Q u)
    (hd : diskAff18_11 u v h = T18Disk11.zeroPos) :
    ‖(u : ℚ_[11])‖ < 1 ∧ ‖(v : ℚ_[11]) - 17179869184‖ < 1 := by
  unfold diskAff18_11 at hd
  by_cases hu : ‖(u : ℚ_[11])‖ < 1
  · rw [ite_eq_left hu] at hd
    by_cases hv : ‖(v : ℚ_[11]) - 17179869184‖ < 1
    · exact ⟨hu, hv⟩
    · rw [ite_eq_right hv] at hd; cases hd
  · rw [ite_eq_right hu] at hd; split_ifs at hd

theorem diskAff18_11_eq_zeroNeg_implies {u v : ℚ} (h : v ^ 2 = f18Q u)
    (hd : diskAff18_11 u v h = T18Disk11.zeroNeg) :
    ‖(u : ℚ_[11])‖ < 1 ∧ ‖(v : ℚ_[11]) + 17179869184‖ < 1 := by
  unfold diskAff18_11 at hd
  by_cases hu : ‖(u : ℚ_[11])‖ < 1
  · rw [ite_eq_left hu] at hd
    by_cases hv : ‖(v : ℚ_[11]) - 17179869184‖ < 1
    · rw [ite_eq_left hv] at hd; cases hd
    · exact ⟨hu, (t18_p11_disk0_dichotomy h hu).1.resolve_left hv⟩
  · rw [ite_eq_right hu] at hd; split_ifs at hd

theorem diskAff18_11_neg_v_of_zeroNeg {u v : ℚ} (h : v ^ 2 = f18Q u)
    (hd : diskAff18_11 u v h = T18Disk11.zeroNeg) :
    diskAff18_11 u (-v) (by simpa using h) = T18Disk11.zeroPos := by
  obtain ⟨hu, hvp⟩ := diskAff18_11_eq_zeroNeg_implies h hd
  unfold diskAff18_11
  rw [ite_eq_left hu, ite_eq_left (by simpa using (disk_involution_swap (p := 11) v 17179869184).mp hvp)]

noncomputable def w_pos18 (u _v : ℚ) (_h : _v ^ 2 = f18Q u) : ℤ_[11] := uniformizerP 11 0 u
noncomputable def w_neg18 (u _v : ℚ) (_h : _v ^ 2 = f18Q u) : ℤ_[11] := uniformizerP 11 0 u

theorem u_eq_zero_of_w_pos18_zero (u v : ℚ) (h : v ^ 2 = f18Q u)
    (hd : diskAff18_11 u v h = T18Disk11.zeroPos) (hw : w_pos18 u v h = 0) : u = 0 :=
  u_eq_zero_of_uniformizerP_zero (diskAff18_11_eq_zeroPos_implies h hd).1 hw

theorem u_eq_zero_of_w_neg18_zero (u v : ℚ) (h : v ^ 2 = f18Q u)
    (hd : diskAff18_11 u v h = T18Disk11.zeroNeg) (hw : w_neg18 u v h = 0) : u = 0 :=
  u_eq_zero_of_uniformizerP_zero (diskAff18_11_eq_zeroNeg_implies h hd).1 hw

noncomputable def omega18_pos (i : Fin 17) : ℕ → ℤ_[11] := omegaPosG 11 (by decide) 18 i.val
noncomputable def omega18_neg (i : Fin 17) : ℕ → ℤ_[11] := omegaNegG 11 (by decide) 18 i.val

theorem omega18_pos_eval_zero (w : Fin 17 → ℤ_[11]) :
    ∑ i : Fin 17, w i * omega18_pos i 0 = w 0 := by
  rw [Finset.sum_eq_single 0]
  · simp [omega18_pos, omegaPosG_zero_zero 11 (by decide) 18]
  · intro i _ hi
    have hpos : 0 < i.val := Nat.pos_of_ne_zero (fun h => hi (Fin.ext h))
    rw [omega18_pos, omegaPosG_pos_zero 11 (by decide) 18 hpos, mul_zero]
  · intro h0; exact absurd (Finset.mem_univ 0) h0

theorem omega18_neg_eval_zero (w : Fin 17 → ℤ_[11]) :
    ∑ i : Fin 17, w i * omega18_neg i 0 = -w 0 := by
  rw [Finset.sum_eq_single 0]
  · simp [omega18_neg, omegaNegG_zero_zero 11 (by decide) 18]
  · intro i _ hi
    have hpos : 0 < i.val := Nat.pos_of_ne_zero (fun h => hi (Fin.ext h))
    rw [omega18_neg, omegaNegG_pos_zero 11 (by decide) 18 hpos, mul_zero]
  · intro h0; exact absurd (Finset.mem_univ 0) h0

/-- Verbatim match to `Wall2T18ColemanCert.T18ColemanCertP11` (**`GRH=1`**,
genus 17, rank 11; `t18_selmer certify=0`). -/
structure T18ColemanCertP11 where
  J : Type*
  [instAddCommGroup : AddCommGroup J]
  D : Fin 11 → J
  L : J →+ (Fin 17 → ℚ_[11])
  finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 11 → ℤ), n ≠ 0 ∧ n • x = ∑ i, c i • D i
  w1 : Fin 17 → ℤ_[11]
  ann1 : ∀ i : Fin 11, ∑ k : Fin 17, (w1 k : ℚ_[11]) * L (D i) k = 0
  w2 : Fin 17 → ℤ_[11]
  ann2 : ∀ i : Fin 11, ∑ k : Fin 17, (w2 k : ℚ_[11]) * L (D i) k = 0
  w4 : Fin 17 → ℤ_[11]
  ann4 : ∀ i : Fin 11, ∑ k : Fin 17, (w4 k : ℚ_[11]) * L (D i) k = 0
  w5 : Fin 17 → ℤ_[11]
  ann5 : ∀ i : Fin 11, ∑ k : Fin 17, (w5 k : ℚ_[11]) * L (D i) k = 0
  w6 : Fin 17 → ℤ_[11]
  ann6 : ∀ i : Fin 11, ∑ k : Fin 17, (w6 k : ℚ_[11]) * L (D i) k = 0
  hw_z0_congr : (11 : ℤ_[11]) ∣ w1 0 - (8 : ℤ_[11])
  ajAff : (u v : ℚ) → v ^ 2 = fCurveQ 17 u → J
  diskAff : (u v : ℚ) → v ^ 2 = fCurveQ 17 u → T18Disk11
  not_inf_of_affine : ∀ (u v : ℚ) (h : v ^ 2 = fCurveQ 17 u), diskAff u v h ≠ T18Disk11.inf
  F_zpos : ℤ_[11] → ℤ_[11]
  R_zpos : ℤ_[11] → ℤ_[11]
  hF_zpos_0 : F_zpos 0 = 0
  hF_zpos_eq : ∀ w, F_zpos w = w1 0 * w + R_zpos w
  hR_zpos_dvd : ∀ w, (11 : ℤ_[11]) * w ∣ R_zpos w
  t_zpos : (u v : ℚ) → v ^ 2 = fCurveQ 17 u → ℤ_[11]
  t_zpos_zero_of_ann : ∀ u v h, diskAff u v h = T18Disk11.zeroPos →
    (∑ k : Fin 17, (w1 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_zpos (t_zpos u v h) = 0
  u_eq_zero_of_t_zpos : ∀ u v h, diskAff u v h = T18Disk11.zeroPos → t_zpos u v h = 0 → u = 0
  F_zneg : ℤ_[11] → ℤ_[11]
  R_zneg : ℤ_[11] → ℤ_[11]
  hF_zneg_0 : F_zneg 0 = 0
  hF_zneg_eq : ∀ w, F_zneg w = (-w1 0) * w + R_zneg w
  hR_zneg_dvd : ∀ w, (11 : ℤ_[11]) * w ∣ R_zneg w
  t_zneg : (u v : ℚ) → v ^ 2 = fCurveQ 17 u → ℤ_[11]
  t_zneg_zero_of_ann : ∀ u v h, diskAff u v h = T18Disk11.zeroNeg →
    (∑ k : Fin 17, (w1 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_zneg (t_zneg u v h) = 0
  u_eq_zero_of_t_zneg : ∀ u v h, diskAff u v h = T18Disk11.zeroNeg → t_zneg u v h = 0 → u = 0
  a0_d1 : ℤ_[11]
  b0_d1 : ℤ_[11]
  dA_d1 : ℤ_[11]
  dB_d1 : ℤ_[11]
  ha0_d1_congr : (11 : ℤ_[11]) ∣ a0_d1 - (2 : ℤ_[11])
  hb0_d1_congr : (11 : ℤ_[11]) ∣ b0_d1 - (7 : ℤ_[11])
  hdA_d1_congr : (11 : ℤ_[11]) ∣ dA_d1 - (1 : ℤ_[11])
  hdB_d1_congr : (11 : ℤ_[11]) ∣ dB_d1 - (8 : ℤ_[11])
  FA_d1pos : ℤ_[11] → ℤ_[11]
  FB_d1pos : ℤ_[11] → ℤ_[11]
  RA_d1pos : ℤ_[11] → ℤ_[11]
  RB_d1pos : ℤ_[11] → ℤ_[11]
  hFA_d1pos : ∀ w, FA_d1pos w = (11 : ℤ_[11]) * a0_d1 + (11 : ℤ_[11]) * dA_d1 * w + (11 : ℤ_[11]) ^ 2 * RA_d1pos w
  hFB_d1pos : ∀ w, FB_d1pos w = (11 : ℤ_[11]) * b0_d1 + (11 : ℤ_[11]) * dB_d1 * w + (11 : ℤ_[11]) ^ 2 * RB_d1pos w
  t_d1pos : (u v : ℚ) → v ^ 2 = fCurveQ 17 u → ℤ_[11]
  t_d1pos_zero_of_ann : ∀ u v h, diskAff u v h = T18Disk11.d1Pos →
    (∑ k : Fin 17, (w1 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 17, (w2 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    FA_d1pos (t_d1pos u v h) = 0 ∧ FB_d1pos (t_d1pos u v h) = 0
  FA_d1neg : ℤ_[11] → ℤ_[11]
  FB_d1neg : ℤ_[11] → ℤ_[11]
  RA_d1neg : ℤ_[11] → ℤ_[11]
  RB_d1neg : ℤ_[11] → ℤ_[11]
  hFA_d1neg : ∀ w, FA_d1neg w = (11 : ℤ_[11]) * (-a0_d1) + (11 : ℤ_[11]) * dA_d1 * w + (11 : ℤ_[11]) ^ 2 * RA_d1neg w
  hFB_d1neg : ∀ w, FB_d1neg w = (11 : ℤ_[11]) * (-b0_d1) + (11 : ℤ_[11]) * dB_d1 * w + (11 : ℤ_[11]) ^ 2 * RB_d1neg w
  t_d1neg : (u v : ℚ) → v ^ 2 = fCurveQ 17 u → ℤ_[11]
  t_d1neg_zero_of_ann : ∀ u v h, diskAff u v h = T18Disk11.d1Neg →
    (∑ k : Fin 17, (w1 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 17, (w2 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    FA_d1neg (t_d1neg u v h) = 0 ∧ FB_d1neg (t_d1neg u v h) = 0
  a0_d2 : ℤ_[11]
  b0_d2 : ℤ_[11]
  dA_d2 : ℤ_[11]
  dB_d2 : ℤ_[11]
  ha0_d2_congr : (11 : ℤ_[11]) ∣ a0_d2 - (3 : ℤ_[11])
  hb0_d2_congr : (11 : ℤ_[11]) ∣ b0_d2 - (5 : ℤ_[11])
  hdA_d2_congr : (11 : ℤ_[11]) ∣ dA_d2 - (8 : ℤ_[11])
  hdB_d2_congr : (11 : ℤ_[11]) ∣ dB_d2 - (4 : ℤ_[11])
  FA_d2pos : ℤ_[11] → ℤ_[11]
  FB_d2pos : ℤ_[11] → ℤ_[11]
  RA_d2pos : ℤ_[11] → ℤ_[11]
  RB_d2pos : ℤ_[11] → ℤ_[11]
  hFA_d2pos : ∀ w, FA_d2pos w = (11 : ℤ_[11]) * a0_d2 + (11 : ℤ_[11]) * dA_d2 * w + (11 : ℤ_[11]) ^ 2 * RA_d2pos w
  hFB_d2pos : ∀ w, FB_d2pos w = (11 : ℤ_[11]) * b0_d2 + (11 : ℤ_[11]) * dB_d2 * w + (11 : ℤ_[11]) ^ 2 * RB_d2pos w
  t_d2pos : (u v : ℚ) → v ^ 2 = fCurveQ 17 u → ℤ_[11]
  t_d2pos_zero_of_ann : ∀ u v h, diskAff u v h = T18Disk11.d2Pos →
    (∑ k : Fin 17, (w1 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 17, (w2 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    FA_d2pos (t_d2pos u v h) = 0 ∧ FB_d2pos (t_d2pos u v h) = 0
  FA_d2neg : ℤ_[11] → ℤ_[11]
  FB_d2neg : ℤ_[11] → ℤ_[11]
  RA_d2neg : ℤ_[11] → ℤ_[11]
  RB_d2neg : ℤ_[11] → ℤ_[11]
  hFA_d2neg : ∀ w, FA_d2neg w = (11 : ℤ_[11]) * (-a0_d2) + (11 : ℤ_[11]) * dA_d2 * w + (11 : ℤ_[11]) ^ 2 * RA_d2neg w
  hFB_d2neg : ∀ w, FB_d2neg w = (11 : ℤ_[11]) * (-b0_d2) + (11 : ℤ_[11]) * dB_d2 * w + (11 : ℤ_[11]) ^ 2 * RB_d2neg w
  t_d2neg : (u v : ℚ) → v ^ 2 = fCurveQ 17 u → ℤ_[11]
  t_d2neg_zero_of_ann : ∀ u v h, diskAff u v h = T18Disk11.d2Neg →
    (∑ k : Fin 17, (w1 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 17, (w2 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    FA_d2neg (t_d2neg u v h) = 0 ∧ FB_d2neg (t_d2neg u v h) = 0
  a0_d3 : ℤ_[11]
  b0_d3 : ℤ_[11]
  dA_d3 : ℤ_[11]
  dB_d3 : ℤ_[11]
  ha0_d3_congr : (11 : ℤ_[11]) ∣ a0_d3 - (4 : ℤ_[11])
  hb0_d3_congr : (11 : ℤ_[11]) ∣ b0_d3 - (7 : ℤ_[11])
  hdA_d3_congr : (11 : ℤ_[11]) ∣ dA_d3 - (7 : ℤ_[11])
  hdB_d3_congr : (11 : ℤ_[11]) ∣ dB_d3 - (8 : ℤ_[11])
  FA_d3pos : ℤ_[11] → ℤ_[11]
  FB_d3pos : ℤ_[11] → ℤ_[11]
  RA_d3pos : ℤ_[11] → ℤ_[11]
  RB_d3pos : ℤ_[11] → ℤ_[11]
  hFA_d3pos : ∀ w, FA_d3pos w = (11 : ℤ_[11]) * a0_d3 + (11 : ℤ_[11]) * dA_d3 * w + (11 : ℤ_[11]) ^ 2 * RA_d3pos w
  hFB_d3pos : ∀ w, FB_d3pos w = (11 : ℤ_[11]) * b0_d3 + (11 : ℤ_[11]) * dB_d3 * w + (11 : ℤ_[11]) ^ 2 * RB_d3pos w
  t_d3pos : (u v : ℚ) → v ^ 2 = fCurveQ 17 u → ℤ_[11]
  t_d3pos_zero_of_ann : ∀ u v h, diskAff u v h = T18Disk11.d3Pos →
    (∑ k : Fin 17, (w1 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 17, (w2 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    FA_d3pos (t_d3pos u v h) = 0 ∧ FB_d3pos (t_d3pos u v h) = 0
  FA_d3neg : ℤ_[11] → ℤ_[11]
  FB_d3neg : ℤ_[11] → ℤ_[11]
  RA_d3neg : ℤ_[11] → ℤ_[11]
  RB_d3neg : ℤ_[11] → ℤ_[11]
  hFA_d3neg : ∀ w, FA_d3neg w = (11 : ℤ_[11]) * (-a0_d3) + (11 : ℤ_[11]) * dA_d3 * w + (11 : ℤ_[11]) ^ 2 * RA_d3neg w
  hFB_d3neg : ∀ w, FB_d3neg w = (11 : ℤ_[11]) * (-b0_d3) + (11 : ℤ_[11]) * dB_d3 * w + (11 : ℤ_[11]) ^ 2 * RB_d3neg w
  t_d3neg : (u v : ℚ) → v ^ 2 = fCurveQ 17 u → ℤ_[11]
  t_d3neg_zero_of_ann : ∀ u v h, diskAff u v h = T18Disk11.d3Neg →
    (∑ k : Fin 17, (w1 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 17, (w2 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    FA_d3neg (t_d3neg u v h) = 0 ∧ FB_d3neg (t_d3neg u v h) = 0
  a0_d4 : ℤ_[11]
  b0_d4 : ℤ_[11]
  dA_d4 : ℤ_[11]
  dB_d4 : ℤ_[11]
  ha0_d4_congr : (11 : ℤ_[11]) ∣ a0_d4 - (1 : ℤ_[11])
  hb0_d4_congr : (11 : ℤ_[11]) ∣ b0_d4 - (10 : ℤ_[11])
  hdA_d4_congr : (11 : ℤ_[11]) ∣ dA_d4 - (5 : ℤ_[11])
  hdB_d4_congr : (11 : ℤ_[11]) ∣ dB_d4 - (10 : ℤ_[11])
  FA_d4pos : ℤ_[11] → ℤ_[11]
  FB_d4pos : ℤ_[11] → ℤ_[11]
  RA_d4pos : ℤ_[11] → ℤ_[11]
  RB_d4pos : ℤ_[11] → ℤ_[11]
  hFA_d4pos : ∀ w, FA_d4pos w = (11 : ℤ_[11]) * a0_d4 + (11 : ℤ_[11]) * dA_d4 * w + (11 : ℤ_[11]) ^ 2 * RA_d4pos w
  hFB_d4pos : ∀ w, FB_d4pos w = (11 : ℤ_[11]) * b0_d4 + (11 : ℤ_[11]) * dB_d4 * w + (11 : ℤ_[11]) ^ 2 * RB_d4pos w
  t_d4pos : (u v : ℚ) → v ^ 2 = fCurveQ 17 u → ℤ_[11]
  t_d4pos_zero_of_ann : ∀ u v h, diskAff u v h = T18Disk11.d4Pos →
    (∑ k : Fin 17, (w2 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 17, (w4 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    FA_d4pos (t_d4pos u v h) = 0 ∧ FB_d4pos (t_d4pos u v h) = 0
  FA_d4neg : ℤ_[11] → ℤ_[11]
  FB_d4neg : ℤ_[11] → ℤ_[11]
  RA_d4neg : ℤ_[11] → ℤ_[11]
  RB_d4neg : ℤ_[11] → ℤ_[11]
  hFA_d4neg : ∀ w, FA_d4neg w = (11 : ℤ_[11]) * (-a0_d4) + (11 : ℤ_[11]) * dA_d4 * w + (11 : ℤ_[11]) ^ 2 * RA_d4neg w
  hFB_d4neg : ∀ w, FB_d4neg w = (11 : ℤ_[11]) * (-b0_d4) + (11 : ℤ_[11]) * dB_d4 * w + (11 : ℤ_[11]) ^ 2 * RB_d4neg w
  t_d4neg : (u v : ℚ) → v ^ 2 = fCurveQ 17 u → ℤ_[11]
  t_d4neg_zero_of_ann : ∀ u v h, diskAff u v h = T18Disk11.d4Neg →
    (∑ k : Fin 17, (w2 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 17, (w4 k : ℚ_[11]) * L (ajAff u v h) k = 0) →
    FA_d4neg (t_d4neg u v h) = 0 ∧ FB_d4neg (t_d4neg u v h) = 0
  u0_d5 : ℤ_[11]
  hu0_d5_congr : (11 : ℤ_[11]) ∣ u0_d5 - (7 : ℤ_[11])
  dv_d5 : ℤ_[11]
  hdv_d5_dvd : (11 : ℤ_[11]) ∣ dv_d5
  F_d5pos : ℤ_[11] → ℤ_[11]
  R_d5pos : ℤ_[11] → ℤ_[11]
  hF_d5pos : ∀ w, F_d5pos w = (11 : ℤ_[11]) * u0_d5 + (11 : ℤ_[11]) * dv_d5 * w + (11 : ℤ_[11]) ^ 2 * R_d5pos w
  t_d5pos : (u v : ℚ) → v ^ 2 = fCurveQ 17 u → ℤ_[11]
  t_d5pos_zero_of_ann : ∀ u v h, diskAff u v h = T18Disk11.d5Pos →
    (∑ k : Fin 17, (w4 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_d5pos (t_d5pos u v h) = 0
  F_d5neg : ℤ_[11] → ℤ_[11]
  R_d5neg : ℤ_[11] → ℤ_[11]
  hF_d5neg : ∀ w, F_d5neg w = (11 : ℤ_[11]) * (-u0_d5) + (11 : ℤ_[11]) * dv_d5 * w + (11 : ℤ_[11]) ^ 2 * R_d5neg w
  t_d5neg : (u v : ℚ) → v ^ 2 = fCurveQ 17 u → ℤ_[11]
  t_d5neg_zero_of_ann : ∀ u v h, diskAff u v h = T18Disk11.d5Neg →
    (∑ k : Fin 17, (w4 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_d5neg (t_d5neg u v h) = 0
  u0_d9 : ℤ_[11]
  hu0_d9_congr : (11 : ℤ_[11]) ∣ u0_d9 - (1 : ℤ_[11])
  dv_d9 : ℤ_[11]
  hdv_d9_dvd : (11 : ℤ_[11]) ∣ dv_d9
  F_d9pos : ℤ_[11] → ℤ_[11]
  R_d9pos : ℤ_[11] → ℤ_[11]
  hF_d9pos : ∀ w, F_d9pos w = (11 : ℤ_[11]) * u0_d9 + (11 : ℤ_[11]) * dv_d9 * w + (11 : ℤ_[11]) ^ 2 * R_d9pos w
  t_d9pos : (u v : ℚ) → v ^ 2 = fCurveQ 17 u → ℤ_[11]
  t_d9pos_zero_of_ann : ∀ u v h, diskAff u v h = T18Disk11.d9Pos →
    (∑ k : Fin 17, (w5 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_d9pos (t_d9pos u v h) = 0
  F_d9neg : ℤ_[11] → ℤ_[11]
  R_d9neg : ℤ_[11] → ℤ_[11]
  hF_d9neg : ∀ w, F_d9neg w = (11 : ℤ_[11]) * (-u0_d9) + (11 : ℤ_[11]) * dv_d9 * w + (11 : ℤ_[11]) ^ 2 * R_d9neg w
  t_d9neg : (u v : ℚ) → v ^ 2 = fCurveQ 17 u → ℤ_[11]
  t_d9neg_zero_of_ann : ∀ u v h, diskAff u v h = T18Disk11.d9Neg →
    (∑ k : Fin 17, (w5 k : ℚ_[11]) * L (ajAff u v h) k = 0) → F_d9neg (t_d9neg u v h) = 0

attribute [instance] T18ColemanCertP11.instAddCommGroup

/-- Minimal irreducible Mathlib-missing AG interface for `t = 18`, `p = 11`, **`GRH=1`**
(genus 17, rank 11; `t18_selmer certify=0`).
Discharges disk assignment, `𝔽_11` reduction across all 14 affine residue disks, uniformizers,
binomial power-series `F_zpos/R_zpos/F_zneg/R_zneg`, and all shifted `F_shift`/`R_tiny_divP`
fields on `d1`, `d2`, `d3`, `d4`, `d5`, `d9` unconditionally. -/
structure T18MinimalAGInterfaceP11 where
  J : Type*
  [instAddCommGroup : AddCommGroup J]
  D : Fin 11 → J
  L : J →+ (Fin 17 → ℚ_[11])
  finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 11 → ℤ), n ≠ 0 ∧ n • x = ∑ i, c i • D i
  w1 : Fin 17 → ℤ_[11]
  ann1 : ∀ i : Fin 11, ∑ k : Fin 17, (w1 k : ℚ_[11]) * L (D i) k = 0
  w2 : Fin 17 → ℤ_[11]
  ann2 : ∀ i : Fin 11, ∑ k : Fin 17, (w2 k : ℚ_[11]) * L (D i) k = 0
  w4 : Fin 17 → ℤ_[11]
  ann4 : ∀ i : Fin 11, ∑ k : Fin 17, (w4 k : ℚ_[11]) * L (D i) k = 0
  w5 : Fin 17 → ℤ_[11]
  ann5 : ∀ i : Fin 11, ∑ k : Fin 17, (w5 k : ℚ_[11]) * L (D i) k = 0
  w6 : Fin 17 → ℤ_[11]
  ann6 : ∀ i : Fin 11, ∑ k : Fin 17, (w6 k : ℚ_[11]) * L (D i) k = 0
  hw_z0_congr : (11 : ℤ_[11]) ∣ w1 0 - (8 : ℤ_[11])
  ajAff : (u v : ℚ) → v ^ 2 = fCurveQ 17 u → J
  /-- Ruling out `disk(∞)` suffices unconditionally since `t18_reduction_u_mod11` enumerates all 14 affine disks. -/
  mw_sieve_not_inf : ∀ (u v : ℚ), v ^ 2 = fCurveQ 17 u → ‖(u : ℚ_[11])‖ ≤ 1
  local_match_pos : ∀ (u v : ℚ) (h : v ^ 2 = fCurveQ 17 u),
    diskAff18_11 u v h = T18Disk11.zeroPos →
    (17179869184 : ℚ_[11]) * (∑ k : Fin 17, (w1 k : ℚ_[11]) * L (ajAff u v h) k) =
      ∑ k : Fin 17, (w1 k : ℚ_[11]) * tinyIntegral (omega18_pos k) (w_pos18 u v h)
  local_match_neg : ∀ (u v : ℚ) (h : v ^ 2 = fCurveQ 17 u),
    diskAff18_11 u v h = T18Disk11.zeroNeg →
    (17179869184 : ℚ_[11]) * (∑ k : Fin 17, (w1 k : ℚ_[11]) * L (ajAff u v h) k) =
      ∑ k : Fin 17, (w1 k : ℚ_[11]) * tinyIntegral (omega18_neg k) (w_neg18 u v h)
  -- 2-diff disk `d1 = (1, ±5)` (`w1, w2`)
  a0_d1 : ℤ_[11]
  b0_d1 : ℤ_[11]
  dA_d1 : ℤ_[11]
  dB_d1 : ℤ_[11]
  ha0_d1_congr : (11 : ℤ_[11]) ∣ a0_d1 - (2 : ℤ_[11])
  hb0_d1_congr : (11 : ℤ_[11]) ∣ b0_d1 - (7 : ℤ_[11])
  hdA_d1_congr : (11 : ℤ_[11]) ∣ dA_d1 - (1 : ℤ_[11])
  hdB_d1_congr : (11 : ℤ_[11]) ∣ dB_d1 - (8 : ℤ_[11])
  cA_d1 : ℕ → ℤ_[11]
  cB_d1 : ℕ → ℤ_[11]
  hcA_d1_0 : cA_d1 0 = dA_d1
  hcB_d1_0 : cB_d1 0 = dB_d1
  local_match_d1pos : ∀ (u v : ℚ) (h : v ^ 2 = fCurveQ 17 u),
    diskAff18_11 u v h = T18Disk11.d1Pos →
    ((11 * a0_d1 : ℤ_[11]) : ℚ_[11]) + tinyIntegral cA_d1 (uniformizerP 11 1 u) =
      ∑ k : Fin 17, (w1 k : ℚ_[11]) * L (ajAff u v h) k ∧
    ((11 * b0_d1 : ℤ_[11]) : ℚ_[11]) + tinyIntegral cB_d1 (uniformizerP 11 1 u) =
      ∑ k : Fin 17, (w2 k : ℚ_[11]) * L (ajAff u v h) k
  local_match_d1neg : ∀ (u v : ℚ) (h : v ^ 2 = fCurveQ 17 u),
    diskAff18_11 u v h = T18Disk11.d1Neg →
    ((11 * a0_d1 : ℤ_[11]) : ℚ_[11]) + tinyIntegral cA_d1 (-uniformizerP 11 1 u) =
      -(∑ k : Fin 17, (w1 k : ℚ_[11]) * L (ajAff u v h) k) ∧
    ((11 * b0_d1 : ℤ_[11]) : ℚ_[11]) + tinyIntegral cB_d1 (-uniformizerP 11 1 u) =
      -(∑ k : Fin 17, (w2 k : ℚ_[11]) * L (ajAff u v h) k)
  -- 2-diff disk `d2 = (2, ±4)` (`w1, w2`)
  a0_d2 : ℤ_[11]
  b0_d2 : ℤ_[11]
  dA_d2 : ℤ_[11]
  dB_d2 : ℤ_[11]
  ha0_d2_congr : (11 : ℤ_[11]) ∣ a0_d2 - (3 : ℤ_[11])
  hb0_d2_congr : (11 : ℤ_[11]) ∣ b0_d2 - (5 : ℤ_[11])
  hdA_d2_congr : (11 : ℤ_[11]) ∣ dA_d2 - (8 : ℤ_[11])
  hdB_d2_congr : (11 : ℤ_[11]) ∣ dB_d2 - (4 : ℤ_[11])
  cA_d2 : ℕ → ℤ_[11]
  cB_d2 : ℕ → ℤ_[11]
  hcA_d2_0 : cA_d2 0 = dA_d2
  hcB_d2_0 : cB_d2 0 = dB_d2
  local_match_d2pos : ∀ (u v : ℚ) (h : v ^ 2 = fCurveQ 17 u),
    diskAff18_11 u v h = T18Disk11.d2Pos →
    ((11 * a0_d2 : ℤ_[11]) : ℚ_[11]) + tinyIntegral cA_d2 (uniformizerP 11 2 u) =
      ∑ k : Fin 17, (w1 k : ℚ_[11]) * L (ajAff u v h) k ∧
    ((11 * b0_d2 : ℤ_[11]) : ℚ_[11]) + tinyIntegral cB_d2 (uniformizerP 11 2 u) =
      ∑ k : Fin 17, (w2 k : ℚ_[11]) * L (ajAff u v h) k
  local_match_d2neg : ∀ (u v : ℚ) (h : v ^ 2 = fCurveQ 17 u),
    diskAff18_11 u v h = T18Disk11.d2Neg →
    ((11 * a0_d2 : ℤ_[11]) : ℚ_[11]) + tinyIntegral cA_d2 (-uniformizerP 11 2 u) =
      -(∑ k : Fin 17, (w1 k : ℚ_[11]) * L (ajAff u v h) k) ∧
    ((11 * b0_d2 : ℤ_[11]) : ℚ_[11]) + tinyIntegral cB_d2 (-uniformizerP 11 2 u) =
      -(∑ k : Fin 17, (w2 k : ℚ_[11]) * L (ajAff u v h) k)
  -- 2-diff disk `d3 = (3, ±5)` (`w1, w2`)
  a0_d3 : ℤ_[11]
  b0_d3 : ℤ_[11]
  dA_d3 : ℤ_[11]
  dB_d3 : ℤ_[11]
  ha0_d3_congr : (11 : ℤ_[11]) ∣ a0_d3 - (4 : ℤ_[11])
  hb0_d3_congr : (11 : ℤ_[11]) ∣ b0_d3 - (7 : ℤ_[11])
  hdA_d3_congr : (11 : ℤ_[11]) ∣ dA_d3 - (7 : ℤ_[11])
  hdB_d3_congr : (11 : ℤ_[11]) ∣ dB_d3 - (8 : ℤ_[11])
  cA_d3 : ℕ → ℤ_[11]
  cB_d3 : ℕ → ℤ_[11]
  hcA_d3_0 : cA_d3 0 = dA_d3
  hcB_d3_0 : cB_d3 0 = dB_d3
  local_match_d3pos : ∀ (u v : ℚ) (h : v ^ 2 = fCurveQ 17 u),
    diskAff18_11 u v h = T18Disk11.d3Pos →
    ((11 * a0_d3 : ℤ_[11]) : ℚ_[11]) + tinyIntegral cA_d3 (uniformizerP 11 3 u) =
      ∑ k : Fin 17, (w1 k : ℚ_[11]) * L (ajAff u v h) k ∧
    ((11 * b0_d3 : ℤ_[11]) : ℚ_[11]) + tinyIntegral cB_d3 (uniformizerP 11 3 u) =
      ∑ k : Fin 17, (w2 k : ℚ_[11]) * L (ajAff u v h) k
  local_match_d3neg : ∀ (u v : ℚ) (h : v ^ 2 = fCurveQ 17 u),
    diskAff18_11 u v h = T18Disk11.d3Neg →
    ((11 * a0_d3 : ℤ_[11]) : ℚ_[11]) + tinyIntegral cA_d3 (-uniformizerP 11 3 u) =
      -(∑ k : Fin 17, (w1 k : ℚ_[11]) * L (ajAff u v h) k) ∧
    ((11 * b0_d3 : ℤ_[11]) : ℚ_[11]) + tinyIntegral cB_d3 (-uniformizerP 11 3 u) =
      -(∑ k : Fin 17, (w2 k : ℚ_[11]) * L (ajAff u v h) k)
  -- 2-diff disk `d4 = (4, ±4)` (`w2, w4`)
  a0_d4 : ℤ_[11]
  b0_d4 : ℤ_[11]
  dA_d4 : ℤ_[11]
  dB_d4 : ℤ_[11]
  ha0_d4_congr : (11 : ℤ_[11]) ∣ a0_d4 - (1 : ℤ_[11])
  hb0_d4_congr : (11 : ℤ_[11]) ∣ b0_d4 - (10 : ℤ_[11])
  hdA_d4_congr : (11 : ℤ_[11]) ∣ dA_d4 - (5 : ℤ_[11])
  hdB_d4_congr : (11 : ℤ_[11]) ∣ dB_d4 - (10 : ℤ_[11])
  cA_d4 : ℕ → ℤ_[11]
  cB_d4 : ℕ → ℤ_[11]
  hcA_d4_0 : cA_d4 0 = dA_d4
  hcB_d4_0 : cB_d4 0 = dB_d4
  local_match_d4pos : ∀ (u v : ℚ) (h : v ^ 2 = fCurveQ 17 u),
    diskAff18_11 u v h = T18Disk11.d4Pos →
    ((11 * a0_d4 : ℤ_[11]) : ℚ_[11]) + tinyIntegral cA_d4 (uniformizerP 11 4 u) =
      ∑ k : Fin 17, (w2 k : ℚ_[11]) * L (ajAff u v h) k ∧
    ((11 * b0_d4 : ℤ_[11]) : ℚ_[11]) + tinyIntegral cB_d4 (uniformizerP 11 4 u) =
      ∑ k : Fin 17, (w4 k : ℚ_[11]) * L (ajAff u v h) k
  local_match_d4neg : ∀ (u v : ℚ) (h : v ^ 2 = fCurveQ 17 u),
    diskAff18_11 u v h = T18Disk11.d4Neg →
    ((11 * a0_d4 : ℤ_[11]) : ℚ_[11]) + tinyIntegral cA_d4 (-uniformizerP 11 4 u) =
      -(∑ k : Fin 17, (w2 k : ℚ_[11]) * L (ajAff u v h) k) ∧
    ((11 * b0_d4 : ℤ_[11]) : ℚ_[11]) + tinyIntegral cB_d4 (-uniformizerP 11 4 u) =
      -(∑ k : Fin 17, (w4 k : ℚ_[11]) * L (ajAff u v h) k)
  -- Single-diff disk `d5 = (5, ±5)` (`w4`)
  u0_d5 : ℤ_[11]
  hu0_d5_congr : (11 : ℤ_[11]) ∣ u0_d5 - (7 : ℤ_[11])
  dv_d5 : ℤ_[11]
  hdv_d5_dvd : (11 : ℤ_[11]) ∣ dv_d5
  c_d5 : ℕ → ℤ_[11]
  hc_d5_0 : c_d5 0 = dv_d5
  local_match_d5pos : ∀ (u v : ℚ) (h : v ^ 2 = fCurveQ 17 u),
    diskAff18_11 u v h = T18Disk11.d5Pos →
    ((11 * u0_d5 : ℤ_[11]) : ℚ_[11]) + tinyIntegral c_d5 (uniformizerP 11 5 u) =
      ∑ k : Fin 17, (w4 k : ℚ_[11]) * L (ajAff u v h) k
  local_match_d5neg : ∀ (u v : ℚ) (h : v ^ 2 = fCurveQ 17 u),
    diskAff18_11 u v h = T18Disk11.d5Neg →
    ((11 * u0_d5 : ℤ_[11]) : ℚ_[11]) + tinyIntegral c_d5 (-uniformizerP 11 5 u) =
      -(∑ k : Fin 17, (w4 k : ℚ_[11]) * L (ajAff u v h) k)
  -- Single-diff disk `d9 = (9, ±5)` (`w5`)
  u0_d9 : ℤ_[11]
  hu0_d9_congr : (11 : ℤ_[11]) ∣ u0_d9 - (1 : ℤ_[11])
  dv_d9 : ℤ_[11]
  hdv_d9_dvd : (11 : ℤ_[11]) ∣ dv_d9
  c_d9 : ℕ → ℤ_[11]
  hc_d9_0 : c_d9 0 = dv_d9
  local_match_d9pos : ∀ (u v : ℚ) (h : v ^ 2 = fCurveQ 17 u),
    diskAff18_11 u v h = T18Disk11.d9Pos →
    ((11 * u0_d9 : ℤ_[11]) : ℚ_[11]) + tinyIntegral c_d9 (uniformizerP 11 9 u) =
      ∑ k : Fin 17, (w5 k : ℚ_[11]) * L (ajAff u v h) k
  local_match_d9neg : ∀ (u v : ℚ) (h : v ^ 2 = fCurveQ 17 u),
    diskAff18_11 u v h = T18Disk11.d9Neg →
    ((11 * u0_d9 : ℤ_[11]) : ℚ_[11]) + tinyIntegral c_d9 (-uniformizerP 11 9 u) =
      -(∑ k : Fin 17, (w5 k : ℚ_[11]) * L (ajAff u v h) k)

attribute [instance] T18MinimalAGInterfaceP11.instAddCommGroup

noncomputable def T18MinimalAGInterfaceP11.toColemanCertP11
    (m : T18MinimalAGInterfaceP11) : T18ColemanCertP11 where
  J := m.J; D := m.D; L := m.L; finite_index := m.finite_index
  w1 := m.w1; ann1 := m.ann1; w2 := m.w2; ann2 := m.ann2
  w4 := m.w4; ann4 := m.ann4; w5 := m.w5; ann5 := m.ann5
  w6 := m.w6; ann6 := m.ann6
  hw_z0_congr := m.hw_z0_congr
  ajAff := m.ajAff
  diskAff := diskAff18_11
  not_inf_of_affine := fun u v h => diskAff18_11_ne_inf_of_norm_le_one h (m.mw_sieve_not_inf u v h)
  -- (0, +4^17)
  F_zpos := F_tiny (by norm_num) (fun k => ∑ j : Fin 17, m.w1 j * omega18_pos j k)
  R_zpos := R_tiny (by norm_num) (fun k => ∑ j : Fin 17, m.w1 j * omega18_pos j k)
  hF_zpos_0 := F_tiny_zero (by norm_num) _
  hF_zpos_eq := fun w => by simp [F_tiny, omega18_pos_eval_zero]
  hR_zpos_dvd := R_tiny_dvd (by norm_num) _
  t_zpos := w_pos18
  t_zpos_zero_of_ann := by
    intro u v h hd h1
    apply F_tiny_eq_zero_of_tinyIntegral_eq_zero (by norm_num)
    rw [tinyIntegral_finset_sum (by norm_num) Finset.univ m.w1 omega18_pos,
      ← m.local_match_pos u v h hd, h1, mul_zero]
  u_eq_zero_of_t_zpos := u_eq_zero_of_w_pos18_zero
  -- (0, -4^17)
  F_zneg := F_tiny (by norm_num) (fun k => ∑ j : Fin 17, m.w1 j * omega18_neg j k)
  R_zneg := R_tiny (by norm_num) (fun k => ∑ j : Fin 17, m.w1 j * omega18_neg j k)
  hF_zneg_0 := F_tiny_zero (by norm_num) _
  hF_zneg_eq := fun w => by simp [F_tiny, omega18_neg_eval_zero]
  hR_zneg_dvd := R_tiny_dvd (by norm_num) _
  t_zneg := w_neg18
  t_zneg_zero_of_ann := by
    intro u v h hd h1
    apply F_tiny_eq_zero_of_tinyIntegral_eq_zero (by norm_num)
    rw [tinyIntegral_finset_sum (by norm_num) Finset.univ m.w1 omega18_neg,
      ← m.local_match_neg u v h hd, h1, mul_zero]
  u_eq_zero_of_t_zneg := u_eq_zero_of_w_neg18_zero
  -- d1 = (1, ±5)
  a0_d1 := m.a0_d1; b0_d1 := m.b0_d1; dA_d1 := m.dA_d1; dB_d1 := m.dB_d1
  ha0_d1_congr := m.ha0_d1_congr; hb0_d1_congr := m.hb0_d1_congr
  hdA_d1_congr := m.hdA_d1_congr; hdB_d1_congr := m.hdB_d1_congr
  FA_d1pos := F_shift (by norm_num) ((11 : ℤ_[11]) * m.a0_d1) m.cA_d1
  FB_d1pos := F_shift (by norm_num) ((11 : ℤ_[11]) * m.b0_d1) m.cB_d1
  RA_d1pos := R_tiny_divP (by norm_num) m.cA_d1
  RB_d1pos := R_tiny_divP (by norm_num) m.cB_d1
  hFA_d1pos := fun w => by rw [← m.hcA_d1_0]; simpa using F_shift_eq_p_mul (p := 11) (by norm_num) m.a0_d1 m.cA_d1 w
  hFB_d1pos := fun w => by rw [← m.hcB_d1_0]; simpa using F_shift_eq_p_mul (p := 11) (by norm_num) m.b0_d1 m.cB_d1 w
  t_d1pos := fun u _ _ => uniformizerP 11 1 u
  t_d1pos_zero_of_ann := by
    intro u v h hd h1 h2
    obtain ⟨hm1, hm2⟩ := m.local_match_d1pos u v h hd
    exact ⟨F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 11) (by norm_num) (hm1.trans h1),
           F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 11) (by norm_num) (hm2.trans h2)⟩
  FA_d1neg := fun w => -F_shift (by norm_num) ((11 : ℤ_[11]) * m.a0_d1) m.cA_d1 (-w)
  FB_d1neg := fun w => -F_shift (by norm_num) ((11 : ℤ_[11]) * m.b0_d1) m.cB_d1 (-w)
  RA_d1neg := fun w => -R_tiny_divP (by norm_num) m.cA_d1 (-w)
  RB_d1neg := fun w => -R_tiny_divP (by norm_num) m.cB_d1 (-w)
  hFA_d1neg := fun w => by rw [← m.hcA_d1_0]; simpa using neg_F_shift_eq_p_mul (p := 11) (by norm_num) m.a0_d1 m.cA_d1 w
  hFB_d1neg := fun w => by rw [← m.hcB_d1_0]; simpa using neg_F_shift_eq_p_mul (p := 11) (by norm_num) m.b0_d1 m.cB_d1 w
  t_d1neg := fun u _ _ => uniformizerP 11 1 u
  t_d1neg_zero_of_ann := by
    intro u v h hd h1 h2
    obtain ⟨hm1, hm2⟩ := m.local_match_d1neg u v h hd
    exact ⟨neg_eq_zero.mpr (F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 11) (by norm_num) (by rw [hm1, h1, neg_zero])),
           neg_eq_zero.mpr (F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 11) (by norm_num) (by rw [hm2, h2, neg_zero]))⟩
  -- d2 = (2, ±4)
  a0_d2 := m.a0_d2; b0_d2 := m.b0_d2; dA_d2 := m.dA_d2; dB_d2 := m.dB_d2
  ha0_d2_congr := m.ha0_d2_congr; hb0_d2_congr := m.hb0_d2_congr
  hdA_d2_congr := m.hdA_d2_congr; hdB_d2_congr := m.hdB_d2_congr
  FA_d2pos := F_shift (by norm_num) ((11 : ℤ_[11]) * m.a0_d2) m.cA_d2
  FB_d2pos := F_shift (by norm_num) ((11 : ℤ_[11]) * m.b0_d2) m.cB_d2
  RA_d2pos := R_tiny_divP (by norm_num) m.cA_d2
  RB_d2pos := R_tiny_divP (by norm_num) m.cB_d2
  hFA_d2pos := fun w => by rw [← m.hcA_d2_0]; simpa using F_shift_eq_p_mul (p := 11) (by norm_num) m.a0_d2 m.cA_d2 w
  hFB_d2pos := fun w => by rw [← m.hcB_d2_0]; simpa using F_shift_eq_p_mul (p := 11) (by norm_num) m.b0_d2 m.cB_d2 w
  t_d2pos := fun u _ _ => uniformizerP 11 2 u
  t_d2pos_zero_of_ann := by
    intro u v h hd h1 h2
    obtain ⟨hm1, hm2⟩ := m.local_match_d2pos u v h hd
    exact ⟨F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 11) (by norm_num) (hm1.trans h1),
           F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 11) (by norm_num) (hm2.trans h2)⟩
  FA_d2neg := fun w => -F_shift (by norm_num) ((11 : ℤ_[11]) * m.a0_d2) m.cA_d2 (-w)
  FB_d2neg := fun w => -F_shift (by norm_num) ((11 : ℤ_[11]) * m.b0_d2) m.cB_d2 (-w)
  RA_d2neg := fun w => -R_tiny_divP (by norm_num) m.cA_d2 (-w)
  RB_d2neg := fun w => -R_tiny_divP (by norm_num) m.cB_d2 (-w)
  hFA_d2neg := fun w => by rw [← m.hcA_d2_0]; simpa using neg_F_shift_eq_p_mul (p := 11) (by norm_num) m.a0_d2 m.cA_d2 w
  hFB_d2neg := fun w => by rw [← m.hcB_d2_0]; simpa using neg_F_shift_eq_p_mul (p := 11) (by norm_num) m.b0_d2 m.cB_d2 w
  t_d2neg := fun u _ _ => uniformizerP 11 2 u
  t_d2neg_zero_of_ann := by
    intro u v h hd h1 h2
    obtain ⟨hm1, hm2⟩ := m.local_match_d2neg u v h hd
    exact ⟨neg_eq_zero.mpr (F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 11) (by norm_num) (by rw [hm1, h1, neg_zero])),
           neg_eq_zero.mpr (F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 11) (by norm_num) (by rw [hm2, h2, neg_zero]))⟩
  -- d3 = (3, ±5)
  a0_d3 := m.a0_d3; b0_d3 := m.b0_d3; dA_d3 := m.dA_d3; dB_d3 := m.dB_d3
  ha0_d3_congr := m.ha0_d3_congr; hb0_d3_congr := m.hb0_d3_congr
  hdA_d3_congr := m.hdA_d3_congr; hdB_d3_congr := m.hdB_d3_congr
  FA_d3pos := F_shift (by norm_num) ((11 : ℤ_[11]) * m.a0_d3) m.cA_d3
  FB_d3pos := F_shift (by norm_num) ((11 : ℤ_[11]) * m.b0_d3) m.cB_d3
  RA_d3pos := R_tiny_divP (by norm_num) m.cA_d3
  RB_d3pos := R_tiny_divP (by norm_num) m.cB_d3
  hFA_d3pos := fun w => by rw [← m.hcA_d3_0]; simpa using F_shift_eq_p_mul (p := 11) (by norm_num) m.a0_d3 m.cA_d3 w
  hFB_d3pos := fun w => by rw [← m.hcB_d3_0]; simpa using F_shift_eq_p_mul (p := 11) (by norm_num) m.b0_d3 m.cB_d3 w
  t_d3pos := fun u _ _ => uniformizerP 11 3 u
  t_d3pos_zero_of_ann := by
    intro u v h hd h1 h2
    obtain ⟨hm1, hm2⟩ := m.local_match_d3pos u v h hd
    exact ⟨F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 11) (by norm_num) (hm1.trans h1),
           F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 11) (by norm_num) (hm2.trans h2)⟩
  FA_d3neg := fun w => -F_shift (by norm_num) ((11 : ℤ_[11]) * m.a0_d3) m.cA_d3 (-w)
  FB_d3neg := fun w => -F_shift (by norm_num) ((11 : ℤ_[11]) * m.b0_d3) m.cB_d3 (-w)
  RA_d3neg := fun w => -R_tiny_divP (by norm_num) m.cA_d3 (-w)
  RB_d3neg := fun w => -R_tiny_divP (by norm_num) m.cB_d3 (-w)
  hFA_d3neg := fun w => by rw [← m.hcA_d3_0]; simpa using neg_F_shift_eq_p_mul (p := 11) (by norm_num) m.a0_d3 m.cA_d3 w
  hFB_d3neg := fun w => by rw [← m.hcB_d3_0]; simpa using neg_F_shift_eq_p_mul (p := 11) (by norm_num) m.b0_d3 m.cB_d3 w
  t_d3neg := fun u _ _ => uniformizerP 11 3 u
  t_d3neg_zero_of_ann := by
    intro u v h hd h1 h2
    obtain ⟨hm1, hm2⟩ := m.local_match_d3neg u v h hd
    exact ⟨neg_eq_zero.mpr (F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 11) (by norm_num) (by rw [hm1, h1, neg_zero])),
           neg_eq_zero.mpr (F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 11) (by norm_num) (by rw [hm2, h2, neg_zero]))⟩
  -- d4 = (4, ±4)
  a0_d4 := m.a0_d4; b0_d4 := m.b0_d4; dA_d4 := m.dA_d4; dB_d4 := m.dB_d4
  ha0_d4_congr := m.ha0_d4_congr; hb0_d4_congr := m.hb0_d4_congr
  hdA_d4_congr := m.hdA_d4_congr; hdB_d4_congr := m.hdB_d4_congr
  FA_d4pos := F_shift (by norm_num) ((11 : ℤ_[11]) * m.a0_d4) m.cA_d4
  FB_d4pos := F_shift (by norm_num) ((11 : ℤ_[11]) * m.b0_d4) m.cB_d4
  RA_d4pos := R_tiny_divP (by norm_num) m.cA_d4
  RB_d4pos := R_tiny_divP (by norm_num) m.cB_d4
  hFA_d4pos := fun w => by rw [← m.hcA_d4_0]; simpa using F_shift_eq_p_mul (p := 11) (by norm_num) m.a0_d4 m.cA_d4 w
  hFB_d4pos := fun w => by rw [← m.hcB_d4_0]; simpa using F_shift_eq_p_mul (p := 11) (by norm_num) m.b0_d4 m.cB_d4 w
  t_d4pos := fun u _ _ => uniformizerP 11 4 u
  t_d4pos_zero_of_ann := by
    intro u v h hd h2 h4
    obtain ⟨hm2, hm4⟩ := m.local_match_d4pos u v h hd
    exact ⟨F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 11) (by norm_num) (hm2.trans h2),
           F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 11) (by norm_num) (hm4.trans h4)⟩
  FA_d4neg := fun w => -F_shift (by norm_num) ((11 : ℤ_[11]) * m.a0_d4) m.cA_d4 (-w)
  FB_d4neg := fun w => -F_shift (by norm_num) ((11 : ℤ_[11]) * m.b0_d4) m.cB_d4 (-w)
  RA_d4neg := fun w => -R_tiny_divP (by norm_num) m.cA_d4 (-w)
  RB_d4neg := fun w => -R_tiny_divP (by norm_num) m.cB_d4 (-w)
  hFA_d4neg := fun w => by rw [← m.hcA_d4_0]; simpa using neg_F_shift_eq_p_mul (p := 11) (by norm_num) m.a0_d4 m.cA_d4 w
  hFB_d4neg := fun w => by rw [← m.hcB_d4_0]; simpa using neg_F_shift_eq_p_mul (p := 11) (by norm_num) m.b0_d4 m.cB_d4 w
  t_d4neg := fun u _ _ => uniformizerP 11 4 u
  t_d4neg_zero_of_ann := by
    intro u v h hd h2 h4
    obtain ⟨hm2, hm4⟩ := m.local_match_d4neg u v h hd
    exact ⟨neg_eq_zero.mpr (F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 11) (by norm_num) (by rw [hm2, h2, neg_zero])),
           neg_eq_zero.mpr (F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 11) (by norm_num) (by rw [hm4, h4, neg_zero]))⟩
  -- d5 = (5, ±5)
  u0_d5 := m.u0_d5; hu0_d5_congr := m.hu0_d5_congr
  dv_d5 := m.dv_d5; hdv_d5_dvd := m.hdv_d5_dvd
  F_d5pos := F_shift (by norm_num) ((11 : ℤ_[11]) * m.u0_d5) m.c_d5
  R_d5pos := R_tiny_divP (by norm_num) m.c_d5
  hF_d5pos := fun w => by rw [← m.hc_d5_0]; simpa using F_shift_eq_p_mul (p := 11) (by norm_num) m.u0_d5 m.c_d5 w
  t_d5pos := fun u _ _ => uniformizerP 11 5 u
  t_d5pos_zero_of_ann := by
    intro u v h hd h4
    exact F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 11) (by norm_num)
      ((m.local_match_d5pos u v h hd).trans h4)
  F_d5neg := fun w => -F_shift (by norm_num) ((11 : ℤ_[11]) * m.u0_d5) m.c_d5 (-w)
  R_d5neg := fun w => -R_tiny_divP (by norm_num) m.c_d5 (-w)
  hF_d5neg := fun w => by rw [← m.hc_d5_0]; simpa using neg_F_shift_eq_p_mul (p := 11) (by norm_num) m.u0_d5 m.c_d5 w
  t_d5neg := fun u _ _ => uniformizerP 11 5 u
  t_d5neg_zero_of_ann := by
    intro u v h hd h4
    exact neg_eq_zero.mpr (F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 11) (by norm_num)
      (by rw [m.local_match_d5neg u v h hd, h4, neg_zero]))
  -- d9 = (9, ±5)
  u0_d9 := m.u0_d9; hu0_d9_congr := m.hu0_d9_congr
  dv_d9 := m.dv_d9; hdv_d9_dvd := m.hdv_d9_dvd
  F_d9pos := F_shift (by norm_num) ((11 : ℤ_[11]) * m.u0_d9) m.c_d9
  R_d9pos := R_tiny_divP (by norm_num) m.c_d9
  hF_d9pos := fun w => by rw [← m.hc_d9_0]; simpa using F_shift_eq_p_mul (p := 11) (by norm_num) m.u0_d9 m.c_d9 w
  t_d9pos := fun u _ _ => uniformizerP 11 9 u
  t_d9pos_zero_of_ann := by
    intro u v h hd h5
    exact F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 11) (by norm_num)
      ((m.local_match_d9pos u v h hd).trans h5)
  F_d9neg := fun w => -F_shift (by norm_num) ((11 : ℤ_[11]) * m.u0_d9) m.c_d9 (-w)
  R_d9neg := fun w => -R_tiny_divP (by norm_num) m.c_d9 (-w)
  hF_d9neg := fun w => by rw [← m.hc_d9_0]; simpa using neg_F_shift_eq_p_mul (p := 11) (by norm_num) m.u0_d9 m.c_d9 w
  t_d9neg := fun u _ _ => uniformizerP 11 9 u
  t_d9neg_zero_of_ann := by
    intro u v h hd h5
    exact neg_eq_zero.mpr (F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 11) (by norm_num)
      (by rw [m.local_match_d9neg u v h hd, h5, neg_zero]))

theorem t18_p11_C18_affine_u_eq_zero_of_minimal_ag (m : T18MinimalAGInterfaceP11)
    (u v : ℚ) (h : v ^ 2 = fCurveQ 17 u) : u = 0 := by
  let cert := m.toColemanCertP11
  have hfin := cert.finite_index (cert.ajAff u v h)
  have h_w1 := annihilates_vec_of_finite_index cert.L cert.D (cert.ajAff u v h) hfin cert.w1 cert.ann1
  have h_w2 := annihilates_vec_of_finite_index cert.L cert.D (cert.ajAff u v h) hfin cert.w2 cert.ann2
  have h_w4 := annihilates_vec_of_finite_index cert.L cert.D (cert.ajAff u v h) hfin cert.w4 cert.ann4
  have h_w5 := annihilates_vec_of_finite_index cert.L cert.D (cert.ajAff u v h) hfin cert.w5 cert.ann5
  have hz0_u := t18_unit_w1_0_of_congr cert.hw_z0_congr
  match hd : cert.diskAff u v h with
  | T18Disk11.inf => exact absurd hd (cert.not_inf_of_affine u v h)
  | T18Disk11.zeroPos =>
    exact cert.u_eq_zero_of_t_zpos u v h hd
      (strassmann_unique_zero_at_zero cert.hF_zpos_0 cert.hF_zpos_eq hz0_u cert.hR_zpos_dvd _
        (cert.t_zpos_zero_of_ann u v h hd h_w1))
  | T18Disk11.zeroNeg =>
    exact cert.u_eq_zero_of_t_zneg u v h hd
      (strassmann_unique_zero_at_zero cert.hF_zneg_0 cert.hF_zneg_eq (not_dvd_p_neg hz0_u)
        cert.hR_zneg_dvd _ (cert.t_zneg_zero_of_ann u v h hd h_w1))
  | T18Disk11.d1Pos =>
    have hdet := not_dvd_p_det_of_congr cert.ha0_d1_congr cert.hb0_d1_congr cert.hdA_d1_congr
      cert.hdB_d1_congr t18_det_d1_int
    exact absurd (cert.t_d1pos_zero_of_ann u v h hd h_w1 h_w2)
      (strassmann_two_diff_no_common_zero cert.hFA_d1pos cert.hFB_d1pos hdet _)
  | T18Disk11.d1Neg =>
    have hdet := not_dvd_p_det_of_congr cert.ha0_d1_congr cert.hb0_d1_congr cert.hdA_d1_congr
      cert.hdB_d1_congr t18_det_d1_int
    exact absurd (cert.t_d1neg_zero_of_ann u v h hd h_w1 h_w2)
      (strassmann_involution_symmetric cert.hFA_d1neg cert.hFB_d1neg hdet _)
  | T18Disk11.d2Pos =>
    have hdet := not_dvd_p_det_of_congr cert.ha0_d2_congr cert.hb0_d2_congr cert.hdA_d2_congr
      cert.hdB_d2_congr t18_det_d2_int
    exact absurd (cert.t_d2pos_zero_of_ann u v h hd h_w1 h_w2)
      (strassmann_two_diff_no_common_zero cert.hFA_d2pos cert.hFB_d2pos hdet _)
  | T18Disk11.d2Neg =>
    have hdet := not_dvd_p_det_of_congr cert.ha0_d2_congr cert.hb0_d2_congr cert.hdA_d2_congr
      cert.hdB_d2_congr t18_det_d2_int
    exact absurd (cert.t_d2neg_zero_of_ann u v h hd h_w1 h_w2)
      (strassmann_involution_symmetric cert.hFA_d2neg cert.hFB_d2neg hdet _)
  | T18Disk11.d3Pos =>
    have hdet := not_dvd_p_det_of_congr cert.ha0_d3_congr cert.hb0_d3_congr cert.hdA_d3_congr
      cert.hdB_d3_congr t18_det_d3_int
    exact absurd (cert.t_d3pos_zero_of_ann u v h hd h_w1 h_w2)
      (strassmann_two_diff_no_common_zero cert.hFA_d3pos cert.hFB_d3pos hdet _)
  | T18Disk11.d3Neg =>
    have hdet := not_dvd_p_det_of_congr cert.ha0_d3_congr cert.hb0_d3_congr cert.hdA_d3_congr
      cert.hdB_d3_congr t18_det_d3_int
    exact absurd (cert.t_d3neg_zero_of_ann u v h hd h_w1 h_w2)
      (strassmann_involution_symmetric cert.hFA_d3neg cert.hFB_d3neg hdet _)
  | T18Disk11.d4Pos =>
    have hdet := not_dvd_p_det_of_congr cert.ha0_d4_congr cert.hb0_d4_congr cert.hdA_d4_congr
      cert.hdB_d4_congr t18_det_d4_int
    exact absurd (cert.t_d4pos_zero_of_ann u v h hd h_w2 h_w4)
      (strassmann_two_diff_no_common_zero cert.hFA_d4pos cert.hFB_d4pos hdet _)
  | T18Disk11.d4Neg =>
    have hdet := not_dvd_p_det_of_congr cert.ha0_d4_congr cert.hb0_d4_congr cert.hdA_d4_congr
      cert.hdB_d4_congr t18_det_d4_int
    exact absurd (cert.t_d4neg_zero_of_ann u v h hd h_w2 h_w4)
      (strassmann_involution_symmetric cert.hFA_d4neg cert.hFB_d4neg hdet _)
  | T18Disk11.d5Pos =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d5_congr t18_unit_d5_int
    exact absurd (cert.t_d5pos_zero_of_ann u v h hd h_w4)
      (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d5pos hu cert.hdv_d5_dvd _)
  | T18Disk11.d5Neg =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d5_congr t18_unit_d5_int
    exact absurd (cert.t_d5neg_zero_of_ann u v h hd h_w4)
      (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d5neg (not_dvd_p_neg hu) cert.hdv_d5_dvd _)
  | T18Disk11.d9Pos =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d9_congr t18_unit_d9_int
    exact absurd (cert.t_d9pos_zero_of_ann u v h hd h_w5)
      (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d9pos hu cert.hdv_d9_dvd _)
  | T18Disk11.d9Neg =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d9_congr t18_unit_d9_int
    exact absurd (cert.t_d9neg_zero_of_ann u v h hd h_w5)
      (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d9neg (not_dvd_p_neg hu) cert.hdv_d9_dvd _)

theorem t18_p11_no_pos_goormaghtigh_of_minimal_ag (m : T18MinimalAGInterfaceP11)
    {x y : ℕ} (hy : 0 < y) (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 36, y ^ i) : False :=
  no_goormaghtigh_of_fCurveQ_affine 17 (t18_p11_C18_affine_u_eq_zero_of_minimal_ag m) hy h

theorem t18_p11_no_raw_of_minimal_ag (m : T18MinimalAGInterfaceP11)
    {x y : ℕ} (hy : 2 ≤ y) (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 36 - 1) : False :=
  no_raw_of_fCurveQ_affine 17 (t18_p11_C18_affine_u_eq_zero_of_minimal_ag m) hy h

/-! ### Section 6: Axiom audit -/

-- Universal core
#print axioms one_add_X_mul_invSqrtSeries_sq
#print axioms fSeriesG_mul_sPosG_sq
#print axioms fSeriesG_mul_sNegG_sq
#print axioms omegaPosG_zero_zero
#print axioms omegaPosG_pos_zero
#print axioms two_mul_omegaPosG_zero_one
#print axioms geomCurveQ_eq_fCurveQ
#print axioms fCurveQ_ne_zero
#print axioms goormaghtigh_to_fCurveQ
#print axioms disk_dichotomy_of_norm_sub_sq_lt_one
#print axioms geomCurveQ_disk_dichotomy_of_zmod
#print axioms geomCurveQ_weierstrass_norm_v_of_zmod
#print axioms uniformizerP_spec
#print axioms u_eq_u0_of_uniformizerP_zero
#print axioms F_tiny_eq_zero_of_tinyIntegral_eq_zero
#print axioms tinyIntegral_finset_sum
#print axioms R_tiny_eq_p_mul_divP
#print axioms F_shift_cast_eq
#print axioms F_shift_eq_zero_of_add_tinyIntegral_eq_zero
#print axioms F_shift_eq_p_mul
#print axioms neg_F_shift_eq_p_mul
#print axioms matrix_det_not_dvd_p_of_toZMod_det_ne_zero
#print axioms matrix_smul_p_det_val_eq
#print axioms matrix_smul_p_det_ne_zero_of_congr
#print axioms linearIndependent_of_scaled_minor_congr
-- t = 17 (GRH=1)
#print axioms f17Q_ne_zero
#print axioms t17_orbit_orders_dvd_card
#print axioms t17AffinePts11_complete
#print axioms t17_known_reduction_11
#print axioms t17_reduction_u_mod11
#print axioms t17_ortho_mod_11_4
#print axioms t17_unit_w1_0_witness
#print axioms t17_unit_w1_5_witness
#print axioms t17_unit_w2_0_witness
#print axioms t17_unit_w2_6_witness
#print axioms t17_unit_w3_0_witness
#print axioms t17_unit_w3_7_witness
#print axioms t17_unit_w11_0_witness
#print axioms t17_unit_w11_15_witness
#print axioms t17_L1piv_det_ne_zero
#print axioms t17_L1_rows_match_piv
#print axioms t17_minor_det_val5_of_congr
#print axioms t17_linearIndependent_of_minor_congr
#print axioms t17_p11_disk0_dichotomy
#print axioms t17_p11_disk1_dichotomy
#print axioms t17_p11_disk4_dichotomy
#print axioms t17_p11_disk9_dichotomy
#print axioms t17_p11_disk10_dichotomy
#print axioms diskAff17_11_ne_inf_of_norm_le_one
#print axioms u_eq_zero_of_w_pos17_zero
#print axioms u_eq_zero_of_w_neg17_zero
#print axioms omega17_pos_eval_zero
#print axioms omega17_neg_eval_zero
#print axioms T17MinimalAGInterfaceP11.toColemanCertP11
#print axioms t17_p11_C17_affine_u_eq_zero_of_minimal_ag
#print axioms t17_p11_no_pos_goormaghtigh_of_minimal_ag
#print axioms t17_p11_no_raw_of_minimal_ag
-- t = 18 (GRH=1)
#print axioms f18Q_ne_zero
#print axioms t18_orbit_orders_dvd_card
#print axioms t18AffinePts11_complete
#print axioms t18_known_reduction_11
#print axioms t18_reduction_u_mod11
#print axioms t18_ortho_mod_11_4
#print axioms t18_unit_w1_0_witness
#print axioms t18_unit_w1_11_witness
#print axioms t18_unit_w2_0_witness
#print axioms t18_unit_w2_12_witness
#print axioms t18_unit_w4_0_witness
#print axioms t18_unit_w4_14_witness
#print axioms t18_unit_w5_0_witness
#print axioms t18_unit_w5_15_witness
#print axioms t18_unit_w6_0_witness
#print axioms t18_unit_w6_16_witness
#print axioms t18_L1piv_det_ne_zero
#print axioms t18_L1_rows_match_piv
#print axioms t18_minor_det_val11_of_congr
#print axioms t18_linearIndependent_of_minor_congr
#print axioms t18_p11_disk0_dichotomy
#print axioms t18_p11_disk1_dichotomy
#print axioms t18_p11_disk2_dichotomy
#print axioms t18_p11_disk3_dichotomy
#print axioms t18_p11_disk4_dichotomy
#print axioms t18_p11_disk5_dichotomy
#print axioms t18_p11_disk9_dichotomy
#print axioms diskAff18_11_ne_inf_of_norm_le_one
#print axioms u_eq_zero_of_w_pos18_zero
#print axioms u_eq_zero_of_w_neg18_zero
#print axioms omega18_pos_eval_zero
#print axioms omega18_neg_eval_zero
#print axioms T18MinimalAGInterfaceP11.toColemanCertP11
#print axioms t18_p11_C18_affine_u_eq_zero_of_minimal_ag
#print axioms t18_p11_no_pos_goormaghtigh_of_minimal_ag
#print axioms t18_p11_no_raw_of_minimal_ag

end Wall2T17T18ColemanBridge
