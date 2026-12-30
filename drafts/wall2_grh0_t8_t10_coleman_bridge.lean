/-
  Standalone Mathlib-only concrete Coleman / residue-disk / power-series bridge
  for `t = 8, 9, 10` (the remaining three `GRH = 0` curves in `t = 3..10`),
  extending `drafts/wall2_grh0_t4_t7_coleman_bridge.lean`.

  Namespace: `Wall2GRH0T8T10ColemanBridge`.
  Zero `drafts.*` imports, zero `sorry`, zero `native_decide`, strictly standard axioms
  (`propext`, `Classical.choice`, `Quot.sound`).

  What is discharged unconditionally in Lean 4:
  1. Universal odd-prime binomial identity `(1 + X) * invSqrtSeries ^ 2 = 1` in
     `PowerSeries ℤ_[p]` and universal Goormaghtigh curve expansion
     `fSeriesG p t * (sPosG p hp2 t) ^ 2 = 4 ^ (2 * t - 2)` for ALL `t ≥ 1` and odd `p`,
     giving explicit `ℤ_[p]` differential expansions `omegaPosG` / `omegaNegG`.
  2. Universal `p`-adic residue-disk dichotomy (`disk_dichotomy_of_norm_sub_sq_lt_one`),
     Weierstrass norm drop, `𝔽_p`-reduction via `PadicInt.toZMod`, uniformizer
     `uniformizerP p u0 u = (u - u0) / p : ℤ_[p]` with `u_eq_u0_of_uniformizerP_zero`,
     and universal `tinyIntegral` core for all `p ≥ 5` with constructive
     `F_tiny` / `R_tiny` / `R_tiny_divP` / `F_shift`.
  3. Concrete per-curve bridges:
     - `t = 8` (`C_8`, genus 7, rank 3, `GRH = 0`, `p = 7`, prec `10` matrix / `6` disks):
       concrete `ℤ_[7]` witnesses `t8_w1_witness..t8_w4_witness`, unconditional units,
       mod-`7^10` orthogonality, `3×3` minor `v_7 = 3` + congruence lifting,
       `(1, ±3)`, `(2, ±3)` 2-diff det `v_7 = 1`, `(3, ±1)` single `w1` `v_7 = 1`,
       unconditional `𝔽_7` reduction `u ∈ {0, 1, 2, 3}`, all 4 affine disk dichotomies,
       uniformizers, `T8MinimalAGInterfaceP7 → T8ColemanCertP7`, and end-to-end
       `t8_p7_no_pos_goormaghtigh_of_minimal_ag` / `t8_p7_no_raw_of_minimal_ag`.
     - `t = 9` (`C_9`, genus 8, rank 4, `GRH = 0`, `p = 5`, prec `5` matrix / `4` disks):
       concrete `ℤ_[5]` witnesses `t9_w_witness`, unconditional units,
       mod-`5^5` orthogonality (all 16 dot products), `4×4` minor `v_5 = 4`,
       `(3, ±2)` and `(4, ±2)` 2-diff dets `v_5 = 1` + congruence lifting,
       unconditional `𝔽_5` reduction `u ∈ {0, 3, 4}`, all 3 affine disk dichotomies,
       uniformizers, `T9MinimalAGInterfaceP5 → T9ColemanCertP5`, and end-to-end
       `t9_p5_no_pos_goormaghtigh_of_minimal_ag` / `t9_p5_no_raw_of_minimal_ag`.
       **Honesty note on `t = 9`**:
       - `K_9` has verified class group `C_2` (`h_{K_9} = 2`, `clgp = [2]`, `fu = 8`),
         NOT `h_{K_9} = 1`; `bnfcertify(K_9) = 1` (`GRH = 0`) in GHA run `50854840015`
         (`drafts/t9_certify_gha_50854840015_slot.log`). The `2`-Selmer exact sequence
         uses `Cl_S(K_9)[2] = 0` (`kerPsiDim = 0`), NOT `h_{K_9} = 1`.
       - In `drafts/t9_selmer_fast_v3.json`, `stollSigma.cond1 = false` (`kerSigmaDim = 1`,
         `g0PairVecEqual = true`); no claim of `stollSigma.cond1 = true` is made.
       - The local `drafts/t9_coleman_pari.log` conservatively prints `GRH=1 (certify=0, K9 clgp=2)`
         from before GHA run `50854840015`.
     - `t = 10` (`C_10`, genus 9, rank 2, `GRH = 0`, `p = 5`, prec `4` matrix):
       concrete `ℤ_[5]` witness `t10_w7_witness`, unconditional units,
       mod-`5^4` orthogonality, `2×2` minor `v_5 = 2`,
       unconditional `𝔽_5` reduction `u = 0`, disk dichotomy & uniformizers,
       `T10MinimalAGInterfaceP5 → T10ColemanCertP5`, and end-to-end
       `t10_p5_no_pos_goormaghtigh_of_minimal_ag` / `t10_p5_no_raw_of_minimal_ag`.
       **Honesty note on `t = 10`**:
       - `drafts/wall2_grh0_t4_t10_selmer_certs.lean` records `h_{K_10} = 1 (odd)` with
         GHA Phase 1 `bnfcertify` closing `32/32` (`GRH = 0`). The earlier
         `drafts/t10_coleman_pari.log` and `drafts/wall2_t9_t10_t11_coleman_cert.lean`
         predate that certification and conservatively print `GRH=1 (t10_selmer certify=0)`.
-/

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Analysis.Normed.Group.Ultra
import Mathlib.Analysis.SpecificLimits.Normed
import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.ZMod.Basic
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

namespace Wall2GRH0T8T10ColemanBridge

open scoped BigOperators
open Filter

instance instFactPrime5  : Fact (Nat.Prime 5)  := ⟨Nat.prime_five⟩
instance instFactPrime7  : Fact (Nat.Prime 7)  := ⟨by decide⟩
instance instFactPrime11 : Fact (Nat.Prime 11) := ⟨by decide⟩

/-! ### Section 1: Universal `p`-adic, disk-dichotomy, uniformizer, and Strassmann helpers -/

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

theorem inv_p_pow_lt {p m n : ℕ} [hp : Fact p.Prime] (hmn : m < n) :
    ((p : ℝ)⁻¹) ^ n < ((p : ℝ)⁻¹) ^ m := by
  have hp1 : (1 : ℝ) < (p : ℝ) := by exact_mod_cast hp.out.one_lt
  have hp0 : (0 : ℝ) < (p : ℝ) := by exact_mod_cast hp.out.pos
  exact pow_lt_pow_right_of_lt_one₀ (inv_pos.mpr hp0) (inv_lt_one_of_one_lt₀ hp1) hmn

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

/-- If `‖u - u0‖_p < 1` and `‖u0‖_p ≤ 1`, then `‖u‖_p ≤ 1` and `‖u^k - u0^k‖_p < 1`. -/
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

/-- Explicit `3×3` determinant over any commutative ring. -/
def det3 {R : Type*} [CommRing R] (a00 a01 a02 a10 a11 a12 a20 a21 a22 : R) : R :=
  a00 * (a11 * a22 - a12 * a21) - a01 * (a10 * a22 - a12 * a20) + a02 * (a10 * a21 - a11 * a20)

theorem dvd_det3_sub {R : Type*} [CommRing R] {m : R}
    {a00 a01 a02 a10 a11 a12 a20 a21 a22 b00 b01 b02 b10 b11 b12 b20 b21 b22 : R}
    (h00 : m ∣ a00 - b00) (h01 : m ∣ a01 - b01) (h02 : m ∣ a02 - b02)
    (h10 : m ∣ a10 - b10) (h11 : m ∣ a11 - b11) (h12 : m ∣ a12 - b12)
    (h20 : m ∣ a20 - b20) (h21 : m ∣ a21 - b21) (h22 : m ∣ a22 - b22) :
    m ∣ det3 a00 a01 a02 a10 a11 a12 a20 a21 a22 - det3 b00 b01 b02 b10 b11 b12 b20 b21 b22 := by
  have dmul : ∀ x y x' y' : R, m ∣ x - x' → m ∣ y - y' → m ∣ x * y - x' * y' := by
    intro x y x' y' hx hy
    have : x * y - x' * y' = (x - x') * y + x' * (y - y') := by ring
    rw [this]
    exact dvd_add (dvd_mul_of_dvd_left hx y) (dvd_mul_of_dvd_right hy x')
  have hM0 : m ∣ (a11 * a22 - a12 * a21) - (b11 * b22 - b12 * b21) := by
    have h := dvd_sub (dmul a11 a22 b11 b22 h11 h22) (dmul a12 a21 b12 b21 h12 h21)
    convert h using 1; ring
  have hM1 : m ∣ (a10 * a22 - a12 * a20) - (b10 * b22 - b12 * b20) := by
    have h := dvd_sub (dmul a10 a22 b10 b22 h10 h22) (dmul a12 a20 b12 b20 h12 h20)
    convert h using 1; ring
  have hM2 : m ∣ (a10 * a21 - a11 * a20) - (b10 * b21 - b11 * b20) := by
    have h := dvd_sub (dmul a10 a21 b10 b21 h10 h21) (dmul a11 a20 b11 b20 h11 h20)
    convert h using 1; ring
  have hT0 := dmul a00 (a11 * a22 - a12 * a21) b00 (b11 * b22 - b12 * b21) h00 hM0
  have hT1 := dmul a01 (a10 * a22 - a12 * a20) b01 (b10 * b22 - b12 * b20) h01 hM1
  have hT2 := dmul a02 (a10 * a21 - a11 * a20) b02 (b10 * b21 - b11 * b20) h02 hM2
  unfold det3
  have : (a00 * (a11 * a22 - a12 * a21) - a01 * (a10 * a22 - a12 * a20)
          + a02 * (a10 * a21 - a11 * a20))
        - (b00 * (b11 * b22 - b12 * b21) - b01 * (b10 * b22 - b12 * b20)
          + b02 * (b10 * b21 - b11 * b20))
        = (a00 * (a11 * a22 - a12 * a21) - b00 * (b11 * b22 - b12 * b21))
        - (a01 * (a10 * a22 - a12 * a20) - b01 * (b10 * b22 - b12 * b20))
        + (a02 * (a10 * a21 - a11 * a20) - b02 * (b10 * b21 - b11 * b20)) := by ring
  rw [this]
  exact dvd_add (dvd_sub hT0 hT1) hT2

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

/-! ### Section 2: Universal odd-prime `invSqrtSeries` and Goormaghtigh curve power series -/

theorem not_dvd_four_of_odd_prime {p : ℕ} [hp : Fact p.Prime] (hp2 : p ≠ 2) : ¬ p ∣ 4 := by
  intro h
  have h2 : p ∣ 2 := hp.out.dvd_of_dvd_pow (show p ∣ 2 ^ 2 by norm_num; exact h)
  rcases (Nat.dvd_prime Nat.prime_two).mp h2 with h1 | hEq
  · exact hp.out.ne_one h1
  · exact hp2 hEq

/-- Inverse of `4` in `ℤ_[p]` for any odd prime `p ≠ 2`. -/
noncomputable def inv4 (p : ℕ) [Fact p.Prime] (hp2 : p ≠ 2) : ℤ_[p] :=
  ↑(isUnit_natCast_of_not_dvd (p := p) (m := 4) (not_dvd_four_of_odd_prime hp2)).unit⁻¹

theorem four_mul_inv4 (p : ℕ) [Fact p.Prime] (hp2 : p ≠ 2) :
    (4 : ℤ_[p]) * inv4 p hp2 = 1 :=
  (isUnit_natCast_of_not_dvd (p := p) (m := 4) (not_dvd_four_of_odd_prime hp2)).mul_val_inv

/-- Generalized binomial coefficient `binom(-1/2, m) = (-1)^m * C(2m, m) * 4^{-m} ∈ ℤ_[p]`
for ANY odd prime `p ≠ 2`. -/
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

/-- Universal formal power series `(1 + X)^(-1/2) ∈ ℤ_[p]⟦X⟧` for ANY odd prime `p ≠ 2`. -/
noncomputable def invSqrtSeries (p : ℕ) [Fact p.Prime] (hp2 : p ≠ 2) : PowerSeries ℤ_[p] :=
  PowerSeries.mk (binomHalfNeg p hp2)

theorem invSqrtSeries_constantCoeff (p : ℕ) [Fact p.Prime] (hp2 : p ≠ 2) :
    PowerSeries.constantCoeff (invSqrtSeries p hp2) = 1 := by
  rw [invSqrtSeries, PowerSeries.constantCoeff_mk, binomHalfNeg_zero]

/-- Universal differential equation `2 * (1 + X) * invSqrtSeries' + invSqrtSeries = 0`
in `ℤ_[p]⟦X⟧` for ANY odd prime `p ≠ 2`. -/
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

/-- **Universal binomial identity** `(1 + X) * ((1 + X)^(-1/2))^2 = 1` in `ℤ_[p]⟦X⟧`,
proved ONCE for ALL odd primes `p ≥ 3`. -/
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

/-- Universal `h_t(T) = ∑_{j=0}^{2t-2} 4^{-j} T^{j+1} ∈ ℤ_[p]⟦T⟧`,
so `f_t(T) = 4^{2t-2} * (1 + h_t(T))`. -/
noncomputable def hSeriesG (p : ℕ) [Fact p.Prime] (hp2 : p ≠ 2) (t : ℕ) : PowerSeries ℤ_[p] :=
  ∑ j ∈ Finset.range (2 * t - 1), PowerSeries.C ((inv4 p hp2) ^ j) * PowerSeries.X ^ (j + 1)

/-- Universal defining polynomial `f_t(T) = 4^{2t-2} + ∑_{j=0}^{2t-2} 4^{2t-2-j} T^{j+1} ∈ ℤ_[p]⟦T⟧`. -/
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

/-- Universal local reciprocal-square-root series `2^{2t-2} / v = (1 + h_t(T))^{-1/2} ∈ ℤ_[p]⟦T⟧`
on the positive disk `(0, +2^{2t-2})`. -/
noncomputable def sPosG (p : ℕ) [Fact p.Prime] (hp2 : p ≠ 2) (t : ℕ) : PowerSeries ℤ_[p] :=
  (invSqrtSeries p hp2).subst (hSeriesG p hp2 t)

/-- **Universal differential-expansion identity**:
`f_t(T) * (2^{2t-2} / v)^2 = 4^{2t-2} = (2^{2t-2})^2` in `ℤ_[p]⟦T⟧`. -/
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

/-- Explicit `ℤ_[p]` coefficients of `2^{2t-2} * ω_i = 2^{2t-2} * u^i du / v` on `(0, +2^{2t-2})`. -/
noncomputable def omegaPosG (p : ℕ) [Fact p.Prime] (hp2 : p ≠ 2) (t i k : ℕ) : ℤ_[p] :=
  PowerSeries.coeff k (PowerSeries.X ^ i * sPosG p hp2 t)

/-- Explicit `ℤ_[p]` coefficients of `2^{2t-2} * ω_i` on `(0, -2^{2t-2})`. -/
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

theorem omegaPosG_succ_succ (p : ℕ) [Fact p.Prime] (hp2 : p ≠ 2) (t i k : ℕ) :
    omegaPosG p hp2 t (i + 1) (k + 1) = omegaPosG p hp2 t i k := by
  unfold omegaPosG
  rw [pow_succ', mul_assoc, PowerSeries.coeff_succ_X_mul]

/-- Check first derivative coefficient `a_pos 1 = -1/2` universally for all `t ≥ 1` and odd `p`. -/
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

theorem termInt_at_zero {p : ℕ} [Fact p.Prime] (c : ℕ → ℤ_[p]) (k : ℕ) :
    termInt c k 0 = 0 := by
  unfold termInt; simp [zero_pow (Nat.succ_ne_zero k)]

theorem tinyIntegral_at_zero {p : ℕ} [Fact p.Prime] (c : ℕ → ℤ_[p]) :
    tinyIntegral c 0 = 0 := by
  unfold tinyIntegral; simp [termInt_at_zero]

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

/-- Constructive `ℤ_[p]` remainder `R_tiny` satisfying
`tinyIntegral c w = p * (c 0 * w + R_tiny c w)` and `p * w ∣ R_tiny c w`. -/
noncomputable def R_tiny {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (c : ℕ → ℤ_[p]) (w : ℤ_[p]) : ℤ_[p] :=
  Classical.choose (tsum_tail1_in_ideal hp5 c w)

/-- Constructive `ℤ_[p]` normalized tiny integral `F_tiny c w = c 0 * w + R_tiny c w`. -/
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

theorem F_tiny_eq {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (c : ℕ → ℤ_[p]) (w : ℤ_[p]) :
    F_tiny hp5 c w = c 0 * w + R_tiny hp5 c w := rfl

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

/-! ### Section 3b: Extra universal Strassmann, shifted `tinyIntegral`, and matrix helpers -/

theorem strassmann_single_no_zero_v1 {p : ℕ} [Fact p.Prime]
    {F R : ℤ_[p] → ℤ_[p]} {I d : ℤ_[p]}
    (hF : ∀ w : ℤ_[p], F w = I + d * (p : ℤ_[p]) * w + R w)
    (hI : ¬ ((p : ℤ_[p]) ^ 2 ∣ I))
    (hd : (p : ℤ_[p]) ∣ d)
    (hR : ∀ w : ℤ_[p], (p : ℤ_[p]) ^ 2 ∣ R w) :
    ∀ w : ℤ_[p], F w ≠ 0 := by
  intro w hw
  rw [hF w] at hw
  have hdp : (p : ℤ_[p]) ^ 2 ∣ d * (p : ℤ_[p]) * w := by
    obtain ⟨q, rfl⟩ := hd
    exact ⟨q * w, by ring⟩
  have hsum : (p : ℤ_[p]) ^ 2 ∣ d * (p : ℤ_[p]) * w + R w := dvd_add hdp (hR w)
  apply hI
  have hIeq : I = -(d * (p : ℤ_[p]) * w + R w) := by linear_combination hw
  rw [hIeq]
  exact dvd_neg.mpr hsum

/-- **Strassmann 2-differential determinant no-common-zero lemma (`v_p(I1*d2 - I2*d1) = 1`)**. -/
theorem strassmann_two_diff_no_common_zero_v1 {p : ℕ} [Fact p.Prime]
    {F1 F2 R1 R2 : ℤ_[p] → ℤ_[p]} {I1 I2 d1 d2 : ℤ_[p]}
    (hF1 : ∀ w : ℤ_[p], F1 w = I1 + d1 * (p : ℤ_[p]) * w + R1 w)
    (hF2 : ∀ w : ℤ_[p], F2 w = I2 + d2 * (p : ℤ_[p]) * w + R2 w)
    (hdet : ¬ ((p : ℤ_[p]) ^ 2 ∣ I1 * d2 - I2 * d1))
    (hR1 : ∀ w : ℤ_[p], (p : ℤ_[p]) ^ 2 ∣ R1 w)
    (hR2 : ∀ w : ℤ_[p], (p : ℤ_[p]) ^ 2 ∣ R2 w) :
    ∀ w : ℤ_[p], ¬ (F1 w = 0 ∧ F2 w = 0) := by
  intro w ⟨hw1, hw2⟩
  rw [hF1 w] at hw1
  rw [hF2 w] at hw2
  apply hdet
  have hcomb : I1 * d2 - I2 * d1 = -(d2 * R1 w - d1 * R2 w) := by
    linear_combination d2 * hw1 - d1 * hw2
  rw [hcomb]
  exact dvd_neg.mpr (dvd_sub (dvd_mul_of_dvd_right (hR1 w) d2) (dvd_mul_of_dvd_right (hR2 w) d1))

theorem annihilates_4_all_of_finite_index
    {J : Type*} {p g : ℕ} [Fact p.Prime] [AddCommGroup J]
    (L : J →+ (Fin g → ℚ_[p])) (D : Fin 4 → J)
    (hfin : ∀ x : J, ∃ (n : ℕ) (c : Fin 4 → ℤ), n ≠ 0 ∧ n • x = ∑ i, c i • D i)
    (w : Fin g → ℤ_[p])
    (hw : ∀ i : Fin 4, ∑ k : Fin g, (w k : ℚ_[p]) * L (D i) k = 0) :
    ∀ x : J, ∑ k : Fin g, (w k : ℚ_[p]) * L x k = 0 := by
  let ω : (Fin g → ℚ_[p]) →ₗ[ℚ_[p]] ℚ_[p] :=
    { toFun := fun z => ∑ k : Fin g, (w k : ℚ_[p]) * z k
      map_add' := fun z₁ z₂ => by simp [mul_add, Finset.sum_add_distrib]
      map_smul' := fun r z => by
        simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
        exact Finset.sum_congr rfl fun k _ => by ring }
  exact annihilates_all_of_finite_index (V := Fin g → ℚ_[p]) L 4 D hfin ω hw

def dotList : List ℤ → List ℤ → ℤ
  | a :: as, b :: bs => a * b + dotList as bs
  | _, _ => 0

def det4Int (a00 a01 a02 a03 a10 a11 a12 a13 a20 a21 a22 a23 a30 a31 a32 a33 : ℤ) : ℤ :=
  a00 * det3 a11 a12 a13 a21 a22 a23 a31 a32 a33
  - a01 * det3 a10 a12 a13 a20 a22 a23 a30 a32 a33
  + a02 * det3 a10 a11 a13 a20 a21 a23 a30 a31 a33
  - a03 * det3 a10 a11 a12 a20 a21 a22 a30 a31 a32

/-- Quotient `R_tiny hp5 c w / p : ℤ_[p]`, directly from `R_tiny_dvd` (`p * w ∣ R_tiny`). -/
noncomputable def R_tiny_divP {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (c : ℕ → ℤ_[p]) (w : ℤ_[p]) : ℤ_[p] :=
  w * Classical.choose (R_tiny_dvd hp5 c w)

theorem R_tiny_eq_p_mul_divP {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (c : ℕ → ℤ_[p]) (w : ℤ_[p]) :
    R_tiny hp5 c w = (p : ℤ_[p]) * R_tiny_divP hp5 c w := by
  have hspec := Classical.choose_spec (R_tiny_dvd hp5 c w)
  unfold R_tiny_divP
  linear_combination hspec

theorem p_sq_dvd_p_mul_R_tiny {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (c : ℕ → ℤ_[p]) (w : ℤ_[p]) :
    (p : ℤ_[p]) ^ 2 ∣ (p : ℤ_[p]) * R_tiny hp5 c w := by
  rw [R_tiny_eq_p_mul_divP hp5 c w]
  exact ⟨R_tiny_divP hp5 c w, by ring⟩

/-- Constructive shifted `ℤ_[p]` tiny integral `I + c 0 * p * w + p * R_tiny hp5 c w`,
matching `I + tinyIntegral c w` on the nose. -/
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

/-- Universal disk dichotomy helper on a non-zero residue disk `‖u - u0‖_p < 1`
where `f_t(u0) ≡ v0^2 (mod p)` and `p ∤ 2 * v0`. -/
theorem geomCurveQ_disk_dichotomy_of_int {p : ℕ} [Fact p.Prime] {t : ℕ}
    {fQ : ℚ → ℚ} (heq : ∀ q, fQ q = geomCurveQ t q)
    {u v : ℚ} {u0 v0 : ℤ}
    (h : v ^ 2 = fQ u)
    (hu : ‖(u : ℚ_[p]) - (u0 : ℚ_[p])‖ < 1)
    (hval : (p : ℤ) ∣ (fQ (u0 : ℚ) - (v0 : ℚ) ^ 2).num)
    (hden : (fQ (u0 : ℚ) - (v0 : ℚ) ^ 2).den = 1)
    (h2v0 : ¬ ((p : ℤ) ∣ 2 * v0)) :
    (‖(v : ℚ_[p]) - (v0 : ℚ_[p])‖ < 1 ∨ ‖(v : ℚ_[p]) + (v0 : ℚ_[p])‖ < 1) ∧
    ¬ (‖(v : ℚ_[p]) - (v0 : ℚ_[p])‖ < 1 ∧ ‖(v : ℚ_[p]) + (v0 : ℚ_[p])‖ < 1) := by
  have hdiff : ‖((fQ u : ℚ) : ℚ_[p]) - ((fQ (u0 : ℚ) : ℚ) : ℚ_[p])‖ < 1 := by
    rw [heq u, heq (u0 : ℚ)]
    have hu0 : ‖((u0 : ℚ) : ℚ_[p])‖ ≤ 1 := by
      have := PadicInt.norm_le_one (u0 : ℤ_[p])
      rw [PadicInt.norm_def] at this; simpa using this
    exact norm_geomCurveQ_sub_lt_one (p := p) t (by simpa using hu) hu0
  have hf0 : ‖((fQ (u0 : ℚ) : ℚ) : ℚ_[p]) - (v0 : ℚ_[p]) ^ 2‖ < 1 := by
    have hnum : fQ (u0 : ℚ) - (v0 : ℚ) ^ 2 = ((fQ (u0 : ℚ) - (v0 : ℚ) ^ 2).num : ℚ) := by
      have := (Rat.num_div_den (fQ (u0 : ℚ) - (v0 : ℚ) ^ 2)).symm
      rw [hden, Nat.cast_one, div_one] at this; exact this
    have hc : ((fQ (u0 : ℚ) : ℚ) : ℚ_[p]) - (v0 : ℚ_[p]) ^ 2 =
        ((((fQ (u0 : ℚ) - (v0 : ℚ) ^ 2).num : ℤ) : ℤ_[p]) : ℚ_[p]) := by
      have : ((fQ (u0 : ℚ) : ℚ) : ℚ_[p]) - (v0 : ℚ_[p]) ^ 2 =
          ((fQ (u0 : ℚ) - (v0 : ℚ) ^ 2 : ℚ) : ℚ_[p]) := by push_cast; ring
      rw [this, hnum]; push_cast; rfl
    rw [hc, ← PadicInt.norm_def, PadicInt.norm_int_lt_one_iff_dvd]
    exact hval
  have htot : ‖((fQ u : ℚ) : ℚ_[p]) - (v0 : ℚ_[p]) ^ 2‖ < 1 := by
    have hsp : ((fQ u : ℚ) : ℚ_[p]) - (v0 : ℚ_[p]) ^ 2 =
        (((fQ u : ℚ) : ℚ_[p]) - ((fQ (u0 : ℚ) : ℚ) : ℚ_[p])) +
        (((fQ (u0 : ℚ) : ℚ) : ℚ_[p]) - (v0 : ℚ_[p]) ^ 2) := by ring
    rw [hsp]
    exact lt_of_le_of_lt (IsUltrametricDist.norm_add_le_max _ _) (max_lt hdiff hf0)
  exact disk_dichotomy_of_norm_sub_sq_lt_one h htot h2v0

/-! ### Section 4: `t = 8` (`C_8`, genus 7, rank 3, `GRH = 0`, `p = 7`, prec `10` matrix / `6` disks) -/

def f8 (u : ℤ) : ℤ :=
  268435456 + 268435456 * u + 67108864 * u ^ 2 + 16777216 * u ^ 3 + 4194304 * u ^ 4
    + 1048576 * u ^ 5 + 262144 * u ^ 6 + 65536 * u ^ 7 + 16384 * u ^ 8 + 4096 * u ^ 9
    + 1024 * u ^ 10 + 256 * u ^ 11 + 64 * u ^ 12 + 16 * u ^ 13 + 4 * u ^ 14 + 1 * u ^ 15

def f8Q (u : ℚ) : ℚ :=
  268435456 + 268435456 * u + 67108864 * u ^ 2 + 16777216 * u ^ 3 + 4194304 * u ^ 4
    + 1048576 * u ^ 5 + 262144 * u ^ 6 + 65536 * u ^ 7 + 16384 * u ^ 8 + 4096 * u ^ 9
    + 1024 * u ^ 10 + 256 * u ^ 11 + 64 * u ^ 12 + 16 * u ^ 13 + 4 * u ^ 14 + 1 * u ^ 15

def f8Mod (p : ℕ) (u : ZMod p) : ZMod p :=
  268435456 + 268435456 * u + 67108864 * u ^ 2 + 16777216 * u ^ 3 + 4194304 * u ^ 4
    + 1048576 * u ^ 5 + 262144 * u ^ 6 + 65536 * u ^ 7 + 16384 * u ^ 8 + 4096 * u ^ 9
    + 1024 * u ^ 10 + 256 * u ^ 11 + 64 * u ^ 12 + 16 * u ^ 13 + 4 * u ^ 14 + 1 * u ^ 15

theorem f8Q_eq_geomCurveQ (u : ℚ) : f8Q u = geomCurveQ 8 u := by
  unfold f8Q geomCurveQ
  simp only [show 2 * 8 - 2 = 14 by norm_num, show 2 * 8 - 1 = 15 by norm_num,
    Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, zero_add]
  ring

theorem t8_goormaghtigh_to_C8 {x y : ℤ}
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 16, y ^ i) :
    (16384 * (2 * x + 1)) ^ 2 = f8 (4 * y) := by
  have hs : ∑ i ∈ Finset.range 16, y ^ i =
      1 + y + y ^ 2 + y ^ 3 + y ^ 4 + y ^ 5 + y ^ 6 + y ^ 7 + y ^ 8 + y ^ 9
        + y ^ 10 + y ^ 11 + y ^ 12 + y ^ 13 + y ^ 14 + y ^ 15 := by
    simp [Finset.sum_range_succ, add_assoc]
  rw [hs] at h
  unfold f8
  linear_combination 1073741824 * h

theorem t8_goormaghtigh_to_C8_Q {x y : ℕ}
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 16, y ^ i) :
    ((16384 * (2 * (x : ℤ) + 1) : ℤ) : ℚ) ^ 2 = f8Q ((4 * (y : ℤ) : ℤ) : ℚ) := by
  have hz : (x : ℤ) ^ 2 + (x : ℤ) + 1 = ∑ i ∈ Finset.range 16, (y : ℤ) ^ i := by
    exact_mod_cast h
  have hq := congrArg (fun z : ℤ => (z : ℚ)) (t8_goormaghtigh_to_C8 hz)
  unfold f8 at hq; unfold f8Q
  simpa using hq

theorem no_t8_goormaghtigh_of_C8_affine
    (hC8 : ∀ u v : ℚ, v ^ 2 = f8Q u → u = 0)
    {x y : ℕ} (hy : 0 < y)
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 16, y ^ i) : False := by
  have hu0 : ((4 * (y : ℤ) : ℤ) : ℚ) = 0 := hC8 _ _ (t8_goormaghtigh_to_C8_Q h)
  have hy0 : (y : ℚ) = 0 := by
    have : (4 : ℚ) * (y : ℚ) = 0 := by simpa using hu0
    linarith
  exact (Nat.cast_ne_zero.mpr (Nat.ne_of_gt hy)) hy0

theorem no_t8_raw_of_C8_affine
    (hC8 : ∀ u v : ℚ, v ^ 2 = f8Q u → u = 0)
    {x y : ℕ} (hy : 2 ≤ y)
    (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 16 - 1) : False := by
  have hgeom : (y - 1) * ∑ i ∈ Finset.range 16, y ^ i = y ^ 16 - 1 := by
    have h1 : 1 ≤ y := by omega
    have h1p : 1 ≤ y ^ 16 := Nat.one_le_pow 16 y (by omega)
    simp only [Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, zero_add]
    zify [h1, h1p]; ring
  have hsum : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 16, y ^ i :=
    Nat.eq_of_mul_eq_mul_left (by omega : 0 < y - 1) (h.trans hgeom.symm)
  exact no_t8_goormaghtigh_of_C8_affine hC8 (by omega) hsum

theorem f8HomMod5_eq_zero :
    ∀ a b : ZMod 5,
      268435456 * a ^ 0 * b ^ 15 + 268435456 * a ^ 1 * b ^ 14 + 67108864 * a ^ 2 * b ^ 13
        + 16777216 * a ^ 3 * b ^ 12 + 4194304 * a ^ 4 * b ^ 11 + 1048576 * a ^ 5 * b ^ 10
        + 262144 * a ^ 6 * b ^ 9 + 65536 * a ^ 7 * b ^ 8 + 16384 * a ^ 8 * b ^ 7
        + 4096 * a ^ 9 * b ^ 6 + 1024 * a ^ 10 * b ^ 5 + 256 * a ^ 11 * b ^ 4
        + 64 * a ^ 12 * b ^ 3 + 16 * a ^ 13 * b ^ 2 + 4 * a ^ 14 * b ^ 1
        + 1 * a ^ 15 * b ^ 0 = 0 →
      a = 0 ∧ b = 0 := by decide

theorem f8Q_ne_zero (u : ℚ) : f8Q u ≠ 0 := by
  intro hu
  set a : ℤ := u.num
  set b : ℤ := (u.den : ℤ)
  have hbQ_ne : (b : ℚ) ≠ 0 := Int.cast_ne_zero.mpr (Int.natCast_ne_zero.mpr u.den_ne_zero)
  have hu_eq : u = (a : ℚ) / (b : ℚ) := (Rat.num_div_den u).symm
  have hhomQ :
      268435456 * (a : ℚ) ^ 0 * (b : ℚ) ^ 15 + 268435456 * (a : ℚ) ^ 1 * (b : ℚ) ^ 14
        + 67108864 * (a : ℚ) ^ 2 * (b : ℚ) ^ 13 + 16777216 * (a : ℚ) ^ 3 * (b : ℚ) ^ 12
        + 4194304 * (a : ℚ) ^ 4 * (b : ℚ) ^ 11 + 1048576 * (a : ℚ) ^ 5 * (b : ℚ) ^ 10
        + 262144 * (a : ℚ) ^ 6 * (b : ℚ) ^ 9 + 65536 * (a : ℚ) ^ 7 * (b : ℚ) ^ 8
        + 16384 * (a : ℚ) ^ 8 * (b : ℚ) ^ 7 + 4096 * (a : ℚ) ^ 9 * (b : ℚ) ^ 6
        + 1024 * (a : ℚ) ^ 10 * (b : ℚ) ^ 5 + 256 * (a : ℚ) ^ 11 * (b : ℚ) ^ 4
        + 64 * (a : ℚ) ^ 12 * (b : ℚ) ^ 3 + 16 * (a : ℚ) ^ 13 * (b : ℚ) ^ 2
        + 4 * (a : ℚ) ^ 14 * (b : ℚ) ^ 1 + 1 * (a : ℚ) ^ 15 * (b : ℚ) ^ 0 = 0 := by
    rw [hu_eq] at hu; unfold f8Q at hu; field_simp [hbQ_ne] at hu; linarith
  have hhomZ :
      268435456 * a ^ 0 * b ^ 15 + 268435456 * a ^ 1 * b ^ 14 + 67108864 * a ^ 2 * b ^ 13
        + 16777216 * a ^ 3 * b ^ 12 + 4194304 * a ^ 4 * b ^ 11 + 1048576 * a ^ 5 * b ^ 10
        + 262144 * a ^ 6 * b ^ 9 + 65536 * a ^ 7 * b ^ 8 + 16384 * a ^ 8 * b ^ 7
        + 4096 * a ^ 9 * b ^ 6 + 1024 * a ^ 10 * b ^ 5 + 256 * a ^ 11 * b ^ 4
        + 64 * a ^ 12 * b ^ 3 + 16 * a ^ 13 * b ^ 2 + 4 * a ^ 14 * b ^ 1
        + 1 * a ^ 15 * b ^ 0 = 0 := by exact_mod_cast hhomQ
  have hmod5 :
      268435456 * (a : ZMod 5) ^ 0 * (b : ZMod 5) ^ 15
        + 268435456 * (a : ZMod 5) ^ 1 * (b : ZMod 5) ^ 14
        + 67108864 * (a : ZMod 5) ^ 2 * (b : ZMod 5) ^ 13
        + 16777216 * (a : ZMod 5) ^ 3 * (b : ZMod 5) ^ 12
        + 4194304 * (a : ZMod 5) ^ 4 * (b : ZMod 5) ^ 11
        + 1048576 * (a : ZMod 5) ^ 5 * (b : ZMod 5) ^ 10
        + 262144 * (a : ZMod 5) ^ 6 * (b : ZMod 5) ^ 9
        + 65536 * (a : ZMod 5) ^ 7 * (b : ZMod 5) ^ 8
        + 16384 * (a : ZMod 5) ^ 8 * (b : ZMod 5) ^ 7
        + 4096 * (a : ZMod 5) ^ 9 * (b : ZMod 5) ^ 6
        + 1024 * (a : ZMod 5) ^ 10 * (b : ZMod 5) ^ 5
        + 256 * (a : ZMod 5) ^ 11 * (b : ZMod 5) ^ 4
        + 64 * (a : ZMod 5) ^ 12 * (b : ZMod 5) ^ 3
        + 16 * (a : ZMod 5) ^ 13 * (b : ZMod 5) ^ 2
        + 4 * (a : ZMod 5) ^ 14 * (b : ZMod 5) ^ 1
        + 1 * (a : ZMod 5) ^ 15 * (b : ZMod 5) ^ 0 = 0 := by
    have := congrArg (fun z : ℤ => (z : ZMod 5)) hhomZ; simpa using this
  obtain ⟨ha5, hb5⟩ := f8HomMod5_eq_zero (a : ZMod 5) (b : ZMod 5) hmod5
  have hd_a : 5 ∣ a.natAbs :=
    Int.natCast_dvd_natCast.mp (by simpa using (ZMod.intCast_zmod_eq_zero_iff_dvd a 5).mp ha5)
  have hd_b : 5 ∣ u.den :=
    Int.natCast_dvd_natCast.mp ((ZMod.intCast_zmod_eq_zero_iff_dvd b 5).mp hb5)
  have h5gcd : 5 ∣ Nat.gcd a.natAbs u.den := Nat.dvd_gcd hd_a hd_b
  rw [u.reduced] at h5gcd; norm_num at h5gcd

theorem t8_u_mod7_cases :
    ∀ u v : ZMod 7, v ^ 2 = f8Mod 7 u → u = 0 ∨ u = 1 ∨ u = 2 ∨ u = 3 := by decide

theorem t8_reduction_u_mod7 {u v : ℚ} (h : v ^ 2 = f8Q u) (hu : ‖(u : ℚ_[7])‖ ≤ 1) :
    ‖(u : ℚ_[7])‖ < 1 ∨ ‖(u : ℚ_[7]) - 1‖ < 1 ∨
    ‖(u : ℚ_[7]) - 2‖ < 1 ∨ ‖(u : ℚ_[7]) - 3‖ < 1 := by
  have hf_le : ‖((f8Q u : ℚ) : ℚ_[7])‖ ≤ 1 := by
    rw [f8Q_eq_geomCurveQ]; exact norm_geomCurveQ_le_one (p := 7) 8 hu
  have hv_le : ‖(v : ℚ_[7])‖ ≤ 1 := norm_v_le_one_of_norm_f_le_one h hf_le
  let uz : ℤ_[7] := ⟨(u : ℚ_[7]), hu⟩
  let vz : ℤ_[7] := ⟨(v : ℚ_[7]), hv_le⟩
  have hzv : vz ^ 2 =
      268435456 + 268435456 * uz + 67108864 * uz ^ 2 + 16777216 * uz ^ 3 + 4194304 * uz ^ 4
        + 1048576 * uz ^ 5 + 262144 * uz ^ 6 + 65536 * uz ^ 7 + 16384 * uz ^ 8 + 4096 * uz ^ 9
        + 1024 * uz ^ 10 + 256 * uz ^ 11 + 64 * uz ^ 12 + 16 * uz ^ 13 + 4 * uz ^ 14
        + 1 * uz ^ 15 := by
    apply Subtype.ext
    change (v : ℚ_[7]) ^ 2 = _
    have hq := congrArg (fun q : ℚ => (q : ℚ_[7])) h
    unfold f8Q at hq; push_cast at hq ⊢; exact hq
  have hm : (PadicInt.toZMod vz) ^ 2 = f8Mod 7 (PadicInt.toZMod uz) := by
    have := congrArg (PadicInt.toZMod (p := 7)) hzv
    unfold f8Mod; simpa [map_ofNat] using this
  rcases t8_u_mod7_cases _ _ hm with h0 | h1 | h2 | h3
  · left
    have := (norm_sub_lt_one_iff_toZMod_eq (p := 7) (x := uz) (r := 0)).mpr (by simpa using h0)
    simpa [uz] using this
  · right; left
    have := (norm_sub_lt_one_iff_toZMod_eq (p := 7) (x := uz) (r := 1)).mpr (by simpa using h1)
    simpa [uz] using this
  · right; right; left
    have := (norm_sub_lt_one_iff_toZMod_eq (p := 7) (x := uz) (r := 2)).mpr (by simpa using h2)
    simpa [uz] using this
  · right; right; right
    have := (norm_sub_lt_one_iff_toZMod_eq (p := 7) (x := uz) (r := 3)).mpr (by simpa using h3)
    simpa [uz] using this

-- Exact mod-`7^10` Coleman integrals & primitive kernel basis (from `wall2_t6_t7_t8_coleman_cert.lean`)
def t8_L0_approx : Fin 7 → ℤ := ![125740916, 260144241, 168380443, 269552633, 228536686, 50171240, 104458690]
def t8_L3_approx : Fin 7 → ℤ := ![136839612, 111352255, 229266415, 234447367, 173647208, 1445381, 204235878]
def t8_L5_approx : Fin 7 → ℤ := ![67045139, 276478230, 199552304, 102234482, 169463616, 120209789, 229707163]
def t8_w1_approx : Fin 7 → ℤ := ![278902068, 191172153, 268214859, 1, 0, 0, 0]
def t8_w2_approx : Fin 7 → ℤ := ![174427970, 87796342, 280638582, 0, 1, 0, 0]
def t8_w3_approx : Fin 7 → ℤ := ![55258699, 50413621, 236645044, 0, 0, 1, 0]
def t8_w4_approx : Fin 7 → ℤ := ![260211286, 174236882, 89770317, 0, 0, 0, 1]
def t8_minor_det_approx : ℤ := 250201693

noncomputable def t8_w1_witness : Fin 7 → ℤ_[7] := fun j => (t8_w1_approx j : ℤ_[7])
noncomputable def t8_w2_witness : Fin 7 → ℤ_[7] := fun j => (t8_w2_approx j : ℤ_[7])
noncomputable def t8_w3_witness : Fin 7 → ℤ_[7] := fun j => (t8_w3_approx j : ℤ_[7])
noncomputable def t8_w4_witness : Fin 7 → ℤ_[7] := fun j => (t8_w4_approx j : ℤ_[7])

theorem ortho_t8_mod_7p10 :
    ∀ w : Fin 7 → ℤ,
      w = t8_w1_approx ∨ w = t8_w2_approx ∨ w = t8_w3_approx ∨ w = t8_w4_approx →
      (7 : ℤ) ^ 10 ∣ ∑ j : Fin 7, w j * t8_L0_approx j ∧
      (7 : ℤ) ^ 10 ∣ ∑ j : Fin 7, w j * t8_L3_approx j ∧
      (7 : ℤ) ^ 10 ∣ ∑ j : Fin 7, w j * t8_L5_approx j := by
  intro w hw
  rcases hw with rfl | rfl | rfl | rfl <;>
    (refine ⟨?_, ?_, ?_⟩ <;> simp [Fin.sum_univ_succ, t8_w1_approx, t8_w2_approx,
      t8_w3_approx, t8_w4_approx, t8_L0_approx, t8_L3_approx, t8_L5_approx])

theorem t8_minor_cols_123_val3 :
    det3 (t8_L0_approx 0) (t8_L0_approx 1) (t8_L0_approx 2)
         (t8_L3_approx 0) (t8_L3_approx 1) (t8_L3_approx 2)
         (t8_L5_approx 0) (t8_L5_approx 1) (t8_L5_approx 2) % (7 : ℤ) ^ 10 = t8_minor_det_approx ∧
    (7 : ℤ) ^ 3 ∣ t8_minor_det_approx ∧ ¬ ((7 : ℤ) ^ 4 ∣ t8_minor_det_approx) := by
  unfold det3 t8_L0_approx t8_L3_approx t8_L5_approx t8_minor_det_approx; norm_num

theorem t8_minor_cols_123_not_dvd_p4 :
    ¬ ((7 : ℤ) ^ 4 ∣ det3 (t8_L0_approx 0) (t8_L0_approx 1) (t8_L0_approx 2)
                          (t8_L3_approx 0) (t8_L3_approx 1) (t8_L3_approx 2)
                          (t8_L5_approx 0) (t8_L5_approx 1) (t8_L5_approx 2)) := by
  unfold det3 t8_L0_approx t8_L3_approx t8_L5_approx; norm_num

theorem t8_minor_det_ne_zero_of_congr {L0 L3 L5 : Fin 7 → ℤ_[7]}
    (h0 : ∀ j : Fin 7, (7 : ℤ_[7]) ^ 4 ∣ L0 j - (t8_L0_approx j : ℤ_[7]))
    (h3 : ∀ j : Fin 7, (7 : ℤ_[7]) ^ 4 ∣ L3 j - (t8_L3_approx j : ℤ_[7]))
    (h5 : ∀ j : Fin 7, (7 : ℤ_[7]) ^ 4 ∣ L5 j - (t8_L5_approx j : ℤ_[7])) :
    det3 (L0 0) (L0 1) (L0 2) (L3 0) (L3 1) (L3 2) (L5 0) (L5 1) (L5 2) ≠ 0 := by
  intro hz
  have hdvd := dvd_det3_sub (h0 0) (h0 1) (h0 2) (h3 0) (h3 1) (h3 2) (h5 0) (h5 1) (h5 2)
  have hcast :
      det3 (t8_L0_approx 0 : ℤ_[7]) (t8_L0_approx 1) (t8_L0_approx 2)
           (t8_L3_approx 0) (t8_L3_approx 1) (t8_L3_approx 2)
           (t8_L5_approx 0) (t8_L5_approx 1) (t8_L5_approx 2)
      = ((det3 (t8_L0_approx 0) (t8_L0_approx 1) (t8_L0_approx 2)
               (t8_L3_approx 0) (t8_L3_approx 1) (t8_L3_approx 2)
               (t8_L5_approx 0) (t8_L5_approx 1) (t8_L5_approx 2) : ℤ) : ℤ_[7]) := by
    unfold det3; push_cast; rfl
  rw [hcast] at hdvd
  exact not_dvd_pow_of_congr_int hdvd t8_minor_cols_123_not_dvd_p4 (by rw [hz]; exact dvd_zero _)

-- Disk invariants for `(1, ±3)`, `(2, ±3)`, `(3, ±1)` mod `7^6`
def t8_d1_I1_approx : ℤ := 117593
def t8_d1_I2_approx : ℤ := 60158
def t8_d1_d1_approx : ℤ := 41606
def t8_d1_d2_approx : ℤ := 30409

def t8_d2_I1_approx : ℤ := 85211
def t8_d2_I2_approx : ℤ := 33579
def t8_d2_d1_approx : ℤ := 77207
def t8_d2_d2_approx : ℤ := 80114

def t8_d3_I1_approx : ℤ := 114177
def t8_d3_d1_approx : ℤ := 102396

theorem t8_unit_w4_0_int : ¬ ((7 : ℤ) ∣ t8_w4_approx 0) := by unfold t8_w4_approx; norm_num
theorem t8_unit_w4_6_int : ¬ ((7 : ℤ) ∣ t8_w4_approx 6) := by unfold t8_w4_approx; norm_num
theorem hw4_0_t8_witness_unit : ¬ ((7 : ℤ_[7]) ∣ t8_w4_witness 0) :=
  not_dvd_p_of_int_not_dvd t8_unit_w4_0_int
theorem hw4_6_t8_witness_unit : ¬ ((7 : ℤ_[7]) ∣ t8_w4_witness 6) :=
  not_dvd_p_of_int_not_dvd t8_unit_w4_6_int
theorem t8_unit_w4_0_of_congr {w4 : Fin 7 → ℤ_[7]}
    (hw : (7 : ℤ_[7]) ∣ w4 0 - (t8_w4_approx 0 : ℤ_[7])) : ¬ ((7 : ℤ_[7]) ∣ w4 0) :=
  not_dvd_p_of_congr_int hw t8_unit_w4_0_int

theorem t8_disk1_det_val1 :
    (7 : ℤ) ∣ t8_d1_I1_approx ∧ (7 : ℤ) ∣ t8_d1_I2_approx ∧
    (7 : ℤ) ∣ (t8_d1_I1_approx * t8_d1_d2_approx - t8_d1_I2_approx * t8_d1_d1_approx) ∧
    ¬ ((7 : ℤ) ^ 2 ∣ (t8_d1_I1_approx * t8_d1_d2_approx - t8_d1_I2_approx * t8_d1_d1_approx)) := by
  unfold t8_d1_I1_approx t8_d1_I2_approx t8_d1_d1_approx t8_d1_d2_approx; norm_num

theorem t8_disk2_det_val1 :
    (7 : ℤ) ∣ t8_d2_I1_approx ∧ (7 : ℤ) ∣ t8_d2_I2_approx ∧
    (7 : ℤ) ∣ (t8_d2_I1_approx * t8_d2_d2_approx - t8_d2_I2_approx * t8_d2_d1_approx) ∧
    ¬ ((7 : ℤ) ^ 2 ∣ (t8_d2_I1_approx * t8_d2_d2_approx - t8_d2_I2_approx * t8_d2_d1_approx)) := by
  unfold t8_d2_I1_approx t8_d2_I2_approx t8_d2_d1_approx t8_d2_d2_approx; norm_num

theorem t8_disk3_single_val1 :
    (7 : ℤ) ∣ t8_d3_I1_approx ∧ ¬ ((7 : ℤ) ^ 2 ∣ t8_d3_I1_approx) ∧
    (7 : ℤ) ∣ t8_d3_d1_approx := by
  unfold t8_d3_I1_approx t8_d3_d1_approx; norm_num

theorem t8_det2_not_dvd_49_of_congr {I1 I2 d1 d2 : ℤ_[7]} {i1 i2 e1 e2 : ℤ}
    (hI1 : (7 : ℤ_[7]) ^ 2 ∣ I1 - (i1 : ℤ_[7]))
    (hI2 : (7 : ℤ_[7]) ^ 2 ∣ I2 - (i2 : ℤ_[7]))
    (hd1 : (7 : ℤ_[7]) ^ 2 ∣ d1 - (e1 : ℤ_[7]))
    (hd2 : (7 : ℤ_[7]) ^ 2 ∣ d2 - (e2 : ℤ_[7]))
    (hnd : ¬ ((7 : ℤ) ^ 2 ∣ i1 * e2 - i2 * e1)) :
    ¬ ((7 : ℤ_[7]) ^ 2 ∣ I1 * d2 - I2 * d1) := by
  refine not_dvd_pow_of_congr_int (k := 2) (a := i1 * e2 - i2 * e1) ?_ hnd
  have dmul : ∀ x y x' y' : ℤ_[7],
      (7 : ℤ_[7]) ^ 2 ∣ x - x' → (7 : ℤ_[7]) ^ 2 ∣ y - y' →
      (7 : ℤ_[7]) ^ 2 ∣ x * y - x' * y' := by
    intro x y x' y' hx hy
    have : x * y - x' * y' = (x - x') * y + x' * (y - y') := by ring
    rw [this]; exact dvd_add (dvd_mul_of_dvd_left hx y) (dvd_mul_of_dvd_right hy x')
  have hcast :
      (I1 * d2 - I2 * d1) - ((i1 * e2 - i2 * e1 : ℤ) : ℤ_[7])
      = (I1 * d2 - (i1 : ℤ_[7]) * (e2 : ℤ_[7])) - (I2 * d1 - (i2 : ℤ_[7]) * (e1 : ℤ_[7])) := by
    push_cast; ring
  rw [hcast]
  exact dvd_sub (dmul _ _ _ _ hI1 hd2) (dmul _ _ _ _ hI2 hd1)

inductive Disk8_7
  | inf | zeroPos | zeroNeg | u1Pos | u1Neg | u2Pos | u2Neg | u3Pos | u3Neg
  deriving DecidableEq

theorem t8_p7_disk0_dichotomy {u v : ℚ} (h : v ^ 2 = f8Q u) (hu : ‖(u : ℚ_[7])‖ < 1) :
    (‖(v : ℚ_[7]) - 16384‖ < 1 ∨ ‖(v : ℚ_[7]) + 16384‖ < 1) ∧
    ¬ (‖(v : ℚ_[7]) - 16384‖ < 1 ∧ ‖(v : ℚ_[7]) + 16384‖ < 1) := by
  have hf : ‖((f8Q u : ℚ) : ℚ_[7]) - ((16384 : ℤ) : ℚ_[7]) ^ 2‖ < 1 := by
    rw [f8Q_eq_geomCurveQ]
    have h4 : ((16384 : ℤ) : ℚ_[7]) ^ 2 = (4 : ℚ_[7]) ^ (2 * 8 - 2) := by norm_num
    rw [h4]
    exact norm_geomCurveQ_sub_const_lt_one (p := 7) 8 hu
  exact disk_dichotomy_of_norm_sub_sq_lt_one h hf (by norm_num)

theorem t8_p7_disk1_dichotomy {u v : ℚ} (h : v ^ 2 = f8Q u) (hu : ‖(u : ℚ_[7]) - 1‖ < 1) :
    (‖(v : ℚ_[7]) - 3‖ < 1 ∨ ‖(v : ℚ_[7]) + 3‖ < 1) ∧
    ¬ (‖(v : ℚ_[7]) - 3‖ < 1 ∧ ‖(v : ℚ_[7]) + 3‖ < 1) :=
  geomCurveQ_disk_dichotomy_of_int f8Q_eq_geomCurveQ h hu
    (by unfold f8Q; norm_num) (by unfold f8Q; norm_num) (by norm_num)

theorem t8_p7_disk2_dichotomy {u v : ℚ} (h : v ^ 2 = f8Q u) (hu : ‖(u : ℚ_[7]) - 2‖ < 1) :
    (‖(v : ℚ_[7]) - 3‖ < 1 ∨ ‖(v : ℚ_[7]) + 3‖ < 1) ∧
    ¬ (‖(v : ℚ_[7]) - 3‖ < 1 ∧ ‖(v : ℚ_[7]) + 3‖ < 1) :=
  geomCurveQ_disk_dichotomy_of_int f8Q_eq_geomCurveQ h hu
    (by unfold f8Q; norm_num) (by unfold f8Q; norm_num) (by norm_num)

theorem t8_p7_disk3_dichotomy {u v : ℚ} (h : v ^ 2 = f8Q u) (hu : ‖(u : ℚ_[7]) - 3‖ < 1) :
    (‖(v : ℚ_[7]) - 1‖ < 1 ∨ ‖(v : ℚ_[7]) + 1‖ < 1) ∧
    ¬ (‖(v : ℚ_[7]) - 1‖ < 1 ∧ ‖(v : ℚ_[7]) + 1‖ < 1) :=
  geomCurveQ_disk_dichotomy_of_int f8Q_eq_geomCurveQ h hu
    (by unfold f8Q; norm_num) (by unfold f8Q; norm_num) (by norm_num)

noncomputable def diskAff8_7 (u v : ℚ) (_h : v ^ 2 = f8Q u) : Disk8_7 :=
  if ‖(u : ℚ_[7])‖ < 1 then
    if ‖(v : ℚ_[7]) - 16384‖ < 1 then Disk8_7.zeroPos else Disk8_7.zeroNeg
  else if ‖(u : ℚ_[7]) - 1‖ < 1 then
    if ‖(v : ℚ_[7]) - 3‖ < 1 then Disk8_7.u1Pos else Disk8_7.u1Neg
  else if ‖(u : ℚ_[7]) - 2‖ < 1 then
    if ‖(v : ℚ_[7]) - 3‖ < 1 then Disk8_7.u2Pos else Disk8_7.u2Neg
  else if ‖(u : ℚ_[7]) - 3‖ < 1 then
    if ‖(v : ℚ_[7]) - 1‖ < 1 then Disk8_7.u3Pos else Disk8_7.u3Neg
  else Disk8_7.inf

theorem diskAff8_7_ne_inf_of_norm_le_one {u v : ℚ} (h : v ^ 2 = f8Q u)
    (hu : ‖(u : ℚ_[7])‖ ≤ 1) : diskAff8_7 u v h ≠ Disk8_7.inf := by
  unfold diskAff8_7
  rcases t8_reduction_u_mod7 h hu with h0 | h1 | h2 | h3
  · rw [ite_eq_left h0]; split_ifs <;> decide
  · by_cases h0 : ‖(u : ℚ_[7])‖ < 1
    · rw [ite_eq_left h0]; split_ifs <;> decide
    · rw [ite_eq_right h0, ite_eq_left h1]; split_ifs <;> decide
  · by_cases h0 : ‖(u : ℚ_[7])‖ < 1
    · rw [ite_eq_left h0]; split_ifs <;> decide
    · by_cases h1 : ‖(u : ℚ_[7]) - 1‖ < 1
      · rw [ite_eq_right h0, ite_eq_left h1]; split_ifs <;> decide
      · rw [ite_eq_right h0, ite_eq_right h1, ite_eq_left h2]; split_ifs <;> decide
  · by_cases h0 : ‖(u : ℚ_[7])‖ < 1
    · rw [ite_eq_left h0]; split_ifs <;> decide
    · by_cases h1 : ‖(u : ℚ_[7]) - 1‖ < 1
      · rw [ite_eq_right h0, ite_eq_left h1]; split_ifs <;> decide
      · by_cases h2 : ‖(u : ℚ_[7]) - 2‖ < 1
        · rw [ite_eq_right h0, ite_eq_right h1, ite_eq_left h2]; split_ifs <;> decide
        · rw [ite_eq_right h0, ite_eq_right h1, ite_eq_right h2, ite_eq_left h3]; split_ifs <;> decide

theorem diskAff8_7_eq_zeroPos_implies {u v : ℚ} (h : v ^ 2 = f8Q u)
    (hd : diskAff8_7 u v h = Disk8_7.zeroPos) :
    ‖(u : ℚ_[7])‖ < 1 ∧ ‖(v : ℚ_[7]) - 16384‖ < 1 := by
  unfold diskAff8_7 at hd
  by_cases hu : ‖(u : ℚ_[7])‖ < 1
  · rw [ite_eq_left hu] at hd
    by_cases hv : ‖(v : ℚ_[7]) - 16384‖ < 1
    · exact ⟨hu, hv⟩
    · rw [ite_eq_right hv] at hd; cases hd
  · rw [ite_eq_right hu] at hd; split_ifs at hd

theorem diskAff8_7_eq_zeroNeg_implies {u v : ℚ} (h : v ^ 2 = f8Q u)
    (hd : diskAff8_7 u v h = Disk8_7.zeroNeg) :
    ‖(u : ℚ_[7])‖ < 1 ∧ ‖(v : ℚ_[7]) + 16384‖ < 1 := by
  unfold diskAff8_7 at hd
  by_cases hu : ‖(u : ℚ_[7])‖ < 1
  · rw [ite_eq_left hu] at hd
    by_cases hv : ‖(v : ℚ_[7]) - 16384‖ < 1
    · rw [ite_eq_left hv] at hd; cases hd
    · exact ⟨hu, (t8_p7_disk0_dichotomy h hu).1.resolve_left hv⟩
  · rw [ite_eq_right hu] at hd; split_ifs at hd

noncomputable def w_pos8 (u _v : ℚ) (_h : _v ^ 2 = f8Q u) : ℤ_[7] := uniformizerP 7 0 u
noncomputable def w_neg8 (u _v : ℚ) (_h : _v ^ 2 = f8Q u) : ℤ_[7] := uniformizerP 7 0 u
noncomputable def w_u1_8 (u _v : ℚ) (_h : _v ^ 2 = f8Q u) : ℤ_[7] := uniformizerP 7 1 u
noncomputable def w_u2_8 (u _v : ℚ) (_h : _v ^ 2 = f8Q u) : ℤ_[7] := uniformizerP 7 2 u
noncomputable def w_u3_8 (u _v : ℚ) (_h : _v ^ 2 = f8Q u) : ℤ_[7] := uniformizerP 7 3 u

theorem u_eq_zero_of_w_pos8_zero (u v : ℚ) (h : v ^ 2 = f8Q u)
    (hd : diskAff8_7 u v h = Disk8_7.zeroPos) (hw : w_pos8 u v h = 0) : u = 0 :=
  u_eq_zero_of_uniformizerP_zero (diskAff8_7_eq_zeroPos_implies h hd).1 hw

theorem u_eq_zero_of_w_neg8_zero (u v : ℚ) (h : v ^ 2 = f8Q u)
    (hd : diskAff8_7 u v h = Disk8_7.zeroNeg) (hw : w_neg8 u v h = 0) : u = 0 :=
  u_eq_zero_of_uniformizerP_zero (diskAff8_7_eq_zeroNeg_implies h hd).1 hw

noncomputable def omega8_pos (i : Fin 7) : ℕ → ℤ_[7] := omegaPosG 7 (by decide) 8 i.val
noncomputable def omega8_neg (i : Fin 7) : ℕ → ℤ_[7] := omegaNegG 7 (by decide) 8 i.val

theorem omega8_pos_eval_zero (w : Fin 7 → ℤ_[7]) :
    ∑ i : Fin 7, w i * omega8_pos i 0 = w 0 := by
  rw [Finset.sum_eq_single 0]
  · simp [omega8_pos, omegaPosG_zero_zero 7 (by decide) 8]
  · intro i _ hi
    have hpos : 0 < i.val := Nat.pos_of_ne_zero (fun h => hi (Fin.ext h))
    rw [omega8_pos, omegaPosG_pos_zero 7 (by decide) 8 hpos, mul_zero]
  · intro h0; exact absurd (Finset.mem_univ 0) h0

theorem omega8_neg_eval_zero (w : Fin 7 → ℤ_[7]) :
    ∑ i : Fin 7, w i * omega8_neg i 0 = -w 0 := by
  rw [Finset.sum_eq_single 0]
  · simp [omega8_neg, omegaNegG_zero_zero 7 (by decide) 8]
  · intro i _ hi
    have hpos : 0 < i.val := Nat.pos_of_ne_zero (fun h => hi (Fin.ext h))
    rw [omega8_neg, omegaNegG_pos_zero 7 (by decide) 8 hpos, mul_zero]
  · intro h0; exact absurd (Finset.mem_univ 0) h0

/-- Verbatim copy of `Wall2T6T7T8ColemanCert.T8ColemanCertP7` (using our `Disk8_7`). -/
structure T8ColemanCertP7 where
  J : Type*
  [instAddCommGroup : AddCommGroup J]
  D0 : J
  D3 : J
  D5 : J
  L : J →+ (Fin 7 → ℚ_[7])
  finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 3 → ℤ),
    n ≠ 0 ∧ n • x = ∑ i, c i • ![D0, D3, D5] i
  w1 : Fin 7 → ℤ_[7]
  w2 : Fin 7 → ℤ_[7]
  w4 : Fin 7 → ℤ_[7]
  hw4_congr : ∀ j : Fin 7, (7 : ℤ_[7]) ∣ w4 j - (t8_w4_approx j : ℤ_[7])
  ann_w1 : ∀ i : Fin 3, ∑ j : Fin 7, (w1 j : ℚ_[7]) * L (![D0, D3, D5] i) j = 0
  ann_w2 : ∀ i : Fin 3, ∑ j : Fin 7, (w2 j : ℚ_[7]) * L (![D0, D3, D5] i) j = 0
  ann_w4 : ∀ i : Fin 3, ∑ j : Fin 7, (w4 j : ℚ_[7]) * L (![D0, D3, D5] i) j = 0
  ajAff : (u v : ℚ) → v ^ 2 = f8Q u → J
  diskAff : (u v : ℚ) → v ^ 2 = f8Q u → Disk8_7
  not_inf_of_affine : ∀ (u v : ℚ) (h : v ^ 2 = f8Q u), diskAff u v h ≠ Disk8_7.inf
  F_pos : ℤ_[7] → ℤ_[7]
  R_pos : ℤ_[7] → ℤ_[7]
  hF_pos_0 : F_pos 0 = 0
  hF_pos_eq : ∀ w : ℤ_[7], F_pos w = w4 0 * w + R_pos w
  hR_pos_dvd : ∀ w : ℤ_[7], (7 : ℤ_[7]) * w ∣ R_pos w
  w_pos : (u v : ℚ) → v ^ 2 = f8Q u → ℤ_[7]
  w_pos_zero_of_ann : ∀ (u v : ℚ) (h : v ^ 2 = f8Q u),
    diskAff u v h = Disk8_7.zeroPos →
    ∑ j : Fin 7, (w4 j : ℚ_[7]) * L (ajAff u v h) j = 0 → F_pos (w_pos u v h) = 0
  u_eq_zero_of_w_pos_zero : ∀ (u v : ℚ) (h : v ^ 2 = f8Q u),
    diskAff u v h = Disk8_7.zeroPos → w_pos u v h = 0 → u = 0
  F_neg : ℤ_[7] → ℤ_[7]
  R_neg : ℤ_[7] → ℤ_[7]
  hF_neg_0 : F_neg 0 = 0
  hF_neg_eq : ∀ w : ℤ_[7], F_neg w = (-w4 0) * w + R_neg w
  hR_neg_dvd : ∀ w : ℤ_[7], (7 : ℤ_[7]) * w ∣ R_neg w
  w_neg : (u v : ℚ) → v ^ 2 = f8Q u → ℤ_[7]
  w_neg_zero_of_ann : ∀ (u v : ℚ) (h : v ^ 2 = f8Q u),
    diskAff u v h = Disk8_7.zeroNeg →
    ∑ j : Fin 7, (w4 j : ℚ_[7]) * L (ajAff u v h) j = 0 → F_neg (w_neg u v h) = 0
  u_eq_zero_of_w_neg_zero : ∀ (u v : ℚ) (h : v ^ 2 = f8Q u),
    diskAff u v h = Disk8_7.zeroNeg → w_neg u v h = 0 → u = 0
  d1_I1 : ℤ_[7]
  d1_I2 : ℤ_[7]
  d1_d1 : ℤ_[7]
  d1_d2 : ℤ_[7]
  hd1_I1 : (7 : ℤ_[7]) ^ 2 ∣ d1_I1 - (t8_d1_I1_approx : ℤ_[7])
  hd1_I2 : (7 : ℤ_[7]) ^ 2 ∣ d1_I2 - (t8_d1_I2_approx : ℤ_[7])
  hd1_d1 : (7 : ℤ_[7]) ^ 2 ∣ d1_d1 - (t8_d1_d1_approx : ℤ_[7])
  hd1_d2 : (7 : ℤ_[7]) ^ 2 ∣ d1_d2 - (t8_d1_d2_approx : ℤ_[7])
  d1_F1 : ℤ_[7] → ℤ_[7]
  d1_F2 : ℤ_[7] → ℤ_[7]
  d1_R1 : ℤ_[7] → ℤ_[7]
  d1_R2 : ℤ_[7] → ℤ_[7]
  hd1_F1 : ∀ w : ℤ_[7], d1_F1 w = d1_I1 + d1_d1 * (7 : ℤ_[7]) * w + d1_R1 w
  hd1_F2 : ∀ w : ℤ_[7], d1_F2 w = d1_I2 + d1_d2 * (7 : ℤ_[7]) * w + d1_R2 w
  hd1_R1 : ∀ w : ℤ_[7], (7 : ℤ_[7]) ^ 2 ∣ d1_R1 w
  hd1_R2 : ∀ w : ℤ_[7], (7 : ℤ_[7]) ^ 2 ∣ d1_R2 w
  u1_zero_of_ann : ∀ (u v : ℚ) (h : v ^ 2 = f8Q u),
    (diskAff u v h = Disk8_7.u1Pos ∨ diskAff u v h = Disk8_7.u1Neg) →
    ∑ j : Fin 7, (w1 j : ℚ_[7]) * L (ajAff u v h) j = 0 →
    ∑ j : Fin 7, (w2 j : ℚ_[7]) * L (ajAff u v h) j = 0 →
    ∃ w : ℤ_[7], d1_F1 w = 0 ∧ d1_F2 w = 0
  d2_I1 : ℤ_[7]
  d2_I2 : ℤ_[7]
  d2_d1 : ℤ_[7]
  d2_d2 : ℤ_[7]
  hd2_I1 : (7 : ℤ_[7]) ^ 2 ∣ d2_I1 - (t8_d2_I1_approx : ℤ_[7])
  hd2_I2 : (7 : ℤ_[7]) ^ 2 ∣ d2_I2 - (t8_d2_I2_approx : ℤ_[7])
  hd2_d1 : (7 : ℤ_[7]) ^ 2 ∣ d2_d1 - (t8_d2_d1_approx : ℤ_[7])
  hd2_d2 : (7 : ℤ_[7]) ^ 2 ∣ d2_d2 - (t8_d2_d2_approx : ℤ_[7])
  d2_F1 : ℤ_[7] → ℤ_[7]
  d2_F2 : ℤ_[7] → ℤ_[7]
  d2_R1 : ℤ_[7] → ℤ_[7]
  d2_R2 : ℤ_[7] → ℤ_[7]
  hd2_F1 : ∀ w : ℤ_[7], d2_F1 w = d2_I1 + d2_d1 * (7 : ℤ_[7]) * w + d2_R1 w
  hd2_F2 : ∀ w : ℤ_[7], d2_F2 w = d2_I2 + d2_d2 * (7 : ℤ_[7]) * w + d2_R2 w
  hd2_R1 : ∀ w : ℤ_[7], (7 : ℤ_[7]) ^ 2 ∣ d2_R1 w
  hd2_R2 : ∀ w : ℤ_[7], (7 : ℤ_[7]) ^ 2 ∣ d2_R2 w
  u2_zero_of_ann : ∀ (u v : ℚ) (h : v ^ 2 = f8Q u),
    (diskAff u v h = Disk8_7.u2Pos ∨ diskAff u v h = Disk8_7.u2Neg) →
    ∑ j : Fin 7, (w1 j : ℚ_[7]) * L (ajAff u v h) j = 0 →
    ∑ j : Fin 7, (w2 j : ℚ_[7]) * L (ajAff u v h) j = 0 →
    ∃ w : ℤ_[7], d2_F1 w = 0 ∧ d2_F2 w = 0
  d3_I1 : ℤ_[7]
  d3_d1 : ℤ_[7]
  hd3_I1 : (7 : ℤ_[7]) ^ 2 ∣ d3_I1 - (t8_d3_I1_approx : ℤ_[7])
  hd3_d1 : (7 : ℤ_[7]) ∣ d3_d1 - (t8_d3_d1_approx : ℤ_[7])
  d3_F1 : ℤ_[7] → ℤ_[7]
  d3_R1 : ℤ_[7] → ℤ_[7]
  hd3_F1 : ∀ w : ℤ_[7], d3_F1 w = d3_I1 + d3_d1 * (7 : ℤ_[7]) * w + d3_R1 w
  hd3_R1 : ∀ w : ℤ_[7], (7 : ℤ_[7]) ^ 2 ∣ d3_R1 w
  u3_zero_of_ann : ∀ (u v : ℚ) (h : v ^ 2 = f8Q u),
    (diskAff u v h = Disk8_7.u3Pos ∨ diskAff u v h = Disk8_7.u3Neg) →
    ∑ j : Fin 7, (w1 j : ℚ_[7]) * L (ajAff u v h) j = 0 →
    ∃ w : ℤ_[7], d3_F1 w = 0

attribute [instance] T8ColemanCertP7.instAddCommGroup

/-- Minimal irreducible Mathlib-missing AG interface for `t = 8`, `p = 7`, `GRH = 0`
(genus 7, rank 3). Discharges disk assignment, `𝔽_7` reduction, uniformizers, all
`(0, ±16384)` binomial power-series `F_pos/R_pos/F_neg/R_neg`, AND all shifted
`F_shift`/`p * R_tiny` Strassmann fields on `(1, ±3)`, `(2, ±3)`, `(3, ±1)`. -/
structure T8MinimalAGInterfaceP7 where
  J : Type*
  [instAddCommGroup : AddCommGroup J]
  D0 : J
  D3 : J
  D5 : J
  L : J →+ (Fin 7 → ℚ_[7])
  finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 3 → ℤ),
    n ≠ 0 ∧ n • x = ∑ i, c i • ![D0, D3, D5] i
  w1 : Fin 7 → ℤ_[7]
  w2 : Fin 7 → ℤ_[7]
  w4 : Fin 7 → ℤ_[7]
  hw4_congr : ∀ j : Fin 7, (7 : ℤ_[7]) ∣ w4 j - (t8_w4_approx j : ℤ_[7])
  ann_w1 : ∀ i : Fin 3, ∑ j : Fin 7, (w1 j : ℚ_[7]) * L (![D0, D3, D5] i) j = 0
  ann_w2 : ∀ i : Fin 3, ∑ j : Fin 7, (w2 j : ℚ_[7]) * L (![D0, D3, D5] i) j = 0
  ann_w4 : ∀ i : Fin 3, ∑ j : Fin 7, (w4 j : ℚ_[7]) * L (![D0, D3, D5] i) j = 0
  ajAff : (u v : ℚ) → v ^ 2 = f8Q u → J
  /-- Since `C_8(𝔽_7)` only has `u ∈ {0, 1, 2, 3}`, ruling out `disk(∞)` suffices unconditionally! -/
  mw_sieve_not_inf : ∀ (u v : ℚ), v ^ 2 = f8Q u → ‖(u : ℚ_[7])‖ ≤ 1
  local_match_pos : ∀ (u v : ℚ) (h : v ^ 2 = f8Q u),
    diskAff8_7 u v h = Disk8_7.zeroPos →
    (16384 : ℚ_[7]) * (∑ j : Fin 7, (w4 j : ℚ_[7]) * L (ajAff u v h) j) =
      ∑ j : Fin 7, (w4 j : ℚ_[7]) * tinyIntegral (omega8_pos j) (w_pos8 u v h)
  local_match_neg : ∀ (u v : ℚ) (h : v ^ 2 = f8Q u),
    diskAff8_7 u v h = Disk8_7.zeroNeg →
    (16384 : ℚ_[7]) * (∑ j : Fin 7, (w4 j : ℚ_[7]) * L (ajAff u v h) j) =
      ∑ j : Fin 7, (w4 j : ℚ_[7]) * tinyIntegral (omega8_neg j) (w_neg8 u v h)
  -- Local series on `(1, ±3)` (w1, w2)
  d1_I1 : ℤ_[7]
  d1_I2 : ℤ_[7]
  d1_d1 : ℤ_[7]
  d1_d2 : ℤ_[7]
  hd1_I1 : (7 : ℤ_[7]) ^ 2 ∣ d1_I1 - (t8_d1_I1_approx : ℤ_[7])
  hd1_I2 : (7 : ℤ_[7]) ^ 2 ∣ d1_I2 - (t8_d1_I2_approx : ℤ_[7])
  hd1_d1 : (7 : ℤ_[7]) ^ 2 ∣ d1_d1 - (t8_d1_d1_approx : ℤ_[7])
  hd1_d2 : (7 : ℤ_[7]) ^ 2 ∣ d1_d2 - (t8_d1_d2_approx : ℤ_[7])
  c1_1 : ℕ → ℤ_[7]
  c1_2 : ℕ → ℤ_[7]
  hc1_1_0 : c1_1 0 = d1_d1
  hc1_2_0 : c1_2 0 = d1_d2
  local_match_u1 : ∀ (u v : ℚ) (h : v ^ 2 = f8Q u),
    (diskAff8_7 u v h = Disk8_7.u1Pos ∨ diskAff8_7 u v h = Disk8_7.u1Neg) →
    ∃ s : ℚ_[7], s ≠ 0 ∧
      s * (∑ j : Fin 7, (w1 j : ℚ_[7]) * L (ajAff u v h) j) =
        (d1_I1 : ℚ_[7]) + tinyIntegral c1_1 (w_u1_8 u v h) ∧
      s * (∑ j : Fin 7, (w2 j : ℚ_[7]) * L (ajAff u v h) j) =
        (d1_I2 : ℚ_[7]) + tinyIntegral c1_2 (w_u1_8 u v h)
  -- Local series on `(2, ±3)` (w1, w2)
  d2_I1 : ℤ_[7]
  d2_I2 : ℤ_[7]
  d2_d1 : ℤ_[7]
  d2_d2 : ℤ_[7]
  hd2_I1 : (7 : ℤ_[7]) ^ 2 ∣ d2_I1 - (t8_d2_I1_approx : ℤ_[7])
  hd2_I2 : (7 : ℤ_[7]) ^ 2 ∣ d2_I2 - (t8_d2_I2_approx : ℤ_[7])
  hd2_d1 : (7 : ℤ_[7]) ^ 2 ∣ d2_d1 - (t8_d2_d1_approx : ℤ_[7])
  hd2_d2 : (7 : ℤ_[7]) ^ 2 ∣ d2_d2 - (t8_d2_d2_approx : ℤ_[7])
  c2_1 : ℕ → ℤ_[7]
  c2_2 : ℕ → ℤ_[7]
  hc2_1_0 : c2_1 0 = d2_d1
  hc2_2_0 : c2_2 0 = d2_d2
  local_match_u2 : ∀ (u v : ℚ) (h : v ^ 2 = f8Q u),
    (diskAff8_7 u v h = Disk8_7.u2Pos ∨ diskAff8_7 u v h = Disk8_7.u2Neg) →
    ∃ s : ℚ_[7], s ≠ 0 ∧
      s * (∑ j : Fin 7, (w1 j : ℚ_[7]) * L (ajAff u v h) j) =
        (d2_I1 : ℚ_[7]) + tinyIntegral c2_1 (w_u2_8 u v h) ∧
      s * (∑ j : Fin 7, (w2 j : ℚ_[7]) * L (ajAff u v h) j) =
        (d2_I2 : ℚ_[7]) + tinyIntegral c2_2 (w_u2_8 u v h)
  -- Local series on `(3, ±1)` (w1)
  d3_I1 : ℤ_[7]
  d3_d1 : ℤ_[7]
  hd3_I1 : (7 : ℤ_[7]) ^ 2 ∣ d3_I1 - (t8_d3_I1_approx : ℤ_[7])
  hd3_d1 : (7 : ℤ_[7]) ∣ d3_d1 - (t8_d3_d1_approx : ℤ_[7])
  c3_1 : ℕ → ℤ_[7]
  hc3_1_0 : c3_1 0 = d3_d1
  local_match_u3 : ∀ (u v : ℚ) (h : v ^ 2 = f8Q u),
    (diskAff8_7 u v h = Disk8_7.u3Pos ∨ diskAff8_7 u v h = Disk8_7.u3Neg) →
    ∃ s : ℚ_[7], s ≠ 0 ∧
      s * (∑ j : Fin 7, (w1 j : ℚ_[7]) * L (ajAff u v h) j) =
        (d3_I1 : ℚ_[7]) + tinyIntegral c3_1 (w_u3_8 u v h)

attribute [instance] T8MinimalAGInterfaceP7.instAddCommGroup

noncomputable def T8MinimalAGInterfaceP7.toColemanCertP7
    (m : T8MinimalAGInterfaceP7) : T8ColemanCertP7 where
  J := m.J; D0 := m.D0; D3 := m.D3; D5 := m.D5; L := m.L; finite_index := m.finite_index
  w1 := m.w1; w2 := m.w2; w4 := m.w4; hw4_congr := m.hw4_congr
  ann_w1 := m.ann_w1; ann_w2 := m.ann_w2; ann_w4 := m.ann_w4; ajAff := m.ajAff
  diskAff := diskAff8_7
  not_inf_of_affine := fun u v h => diskAff8_7_ne_inf_of_norm_le_one h (m.mw_sieve_not_inf u v h)
  F_pos := F_tiny (by norm_num) (fun k => ∑ j : Fin 7, m.w4 j * omega8_pos j k)
  R_pos := R_tiny (by norm_num) (fun k => ∑ j : Fin 7, m.w4 j * omega8_pos j k)
  hF_pos_0 := F_tiny_zero (by norm_num) _
  hF_pos_eq := fun w => by simp [F_tiny, omega8_pos_eval_zero]
  hR_pos_dvd := R_tiny_dvd (by norm_num) _
  w_pos := w_pos8
  w_pos_zero_of_ann := by
    intro u v h hd hann
    apply F_tiny_eq_zero_of_tinyIntegral_eq_zero (by norm_num)
    rw [tinyIntegral_finset_sum (by norm_num) Finset.univ m.w4 omega8_pos,
      ← m.local_match_pos u v h hd, hann, mul_zero]
  u_eq_zero_of_w_pos_zero := u_eq_zero_of_w_pos8_zero
  F_neg := F_tiny (by norm_num) (fun k => ∑ j : Fin 7, m.w4 j * omega8_neg j k)
  R_neg := R_tiny (by norm_num) (fun k => ∑ j : Fin 7, m.w4 j * omega8_neg j k)
  hF_neg_0 := F_tiny_zero (by norm_num) _
  hF_neg_eq := fun w => by simp [F_tiny, omega8_neg_eval_zero]
  hR_neg_dvd := R_tiny_dvd (by norm_num) _
  w_neg := w_neg8
  w_neg_zero_of_ann := by
    intro u v h hd hann
    apply F_tiny_eq_zero_of_tinyIntegral_eq_zero (by norm_num)
    rw [tinyIntegral_finset_sum (by norm_num) Finset.univ m.w4 omega8_neg,
      ← m.local_match_neg u v h hd, hann, mul_zero]
  u_eq_zero_of_w_neg_zero := u_eq_zero_of_w_neg8_zero
  d1_I1 := m.d1_I1; d1_I2 := m.d1_I2; d1_d1 := m.d1_d1; d1_d2 := m.d1_d2
  hd1_I1 := m.hd1_I1; hd1_I2 := m.hd1_I2; hd1_d1 := m.hd1_d1; hd1_d2 := m.hd1_d2
  d1_F1 := F_shift (by norm_num) m.d1_I1 m.c1_1
  d1_F2 := F_shift (by norm_num) m.d1_I2 m.c1_2
  d1_R1 := fun w => (7 : ℤ_[7]) * R_tiny (by norm_num) m.c1_1 w
  d1_R2 := fun w => (7 : ℤ_[7]) * R_tiny (by norm_num) m.c1_2 w
  hd1_F1 := fun w => by unfold F_shift; rw [m.hc1_1_0]; norm_cast
  hd1_F2 := fun w => by unfold F_shift; rw [m.hc1_2_0]; norm_cast
  hd1_R1 := p_sq_dvd_p_mul_R_tiny (by norm_num) m.c1_1
  hd1_R2 := p_sq_dvd_p_mul_R_tiny (by norm_num) m.c1_2
  u1_zero_of_ann := by
    intro u v h hd hann1 hann2
    obtain ⟨s, _, hm1, hm2⟩ := m.local_match_u1 u v h hd
    refine ⟨w_u1_8 u v h, ?_, ?_⟩
    · exact F_shift_eq_zero_of_add_tinyIntegral_eq_zero (by norm_num) (by rw [← hm1, hann1, mul_zero])
    · exact F_shift_eq_zero_of_add_tinyIntegral_eq_zero (by norm_num) (by rw [← hm2, hann2, mul_zero])
  d2_I1 := m.d2_I1; d2_I2 := m.d2_I2; d2_d1 := m.d2_d1; d2_d2 := m.d2_d2
  hd2_I1 := m.hd2_I1; hd2_I2 := m.hd2_I2; hd2_d1 := m.hd2_d1; hd2_d2 := m.hd2_d2
  d2_F1 := F_shift (by norm_num) m.d2_I1 m.c2_1
  d2_F2 := F_shift (by norm_num) m.d2_I2 m.c2_2
  d2_R1 := fun w => (7 : ℤ_[7]) * R_tiny (by norm_num) m.c2_1 w
  d2_R2 := fun w => (7 : ℤ_[7]) * R_tiny (by norm_num) m.c2_2 w
  hd2_F1 := fun w => by unfold F_shift; rw [m.hc2_1_0]; norm_cast
  hd2_F2 := fun w => by unfold F_shift; rw [m.hc2_2_0]; norm_cast
  hd2_R1 := p_sq_dvd_p_mul_R_tiny (by norm_num) m.c2_1
  hd2_R2 := p_sq_dvd_p_mul_R_tiny (by norm_num) m.c2_2
  u2_zero_of_ann := by
    intro u v h hd hann1 hann2
    obtain ⟨s, _, hm1, hm2⟩ := m.local_match_u2 u v h hd
    refine ⟨w_u2_8 u v h, ?_, ?_⟩
    · exact F_shift_eq_zero_of_add_tinyIntegral_eq_zero (by norm_num) (by rw [← hm1, hann1, mul_zero])
    · exact F_shift_eq_zero_of_add_tinyIntegral_eq_zero (by norm_num) (by rw [← hm2, hann2, mul_zero])
  d3_I1 := m.d3_I1; d3_d1 := m.d3_d1
  hd3_I1 := m.hd3_I1; hd3_d1 := m.hd3_d1
  d3_F1 := F_shift (by norm_num) m.d3_I1 m.c3_1
  d3_R1 := fun w => (7 : ℤ_[7]) * R_tiny (by norm_num) m.c3_1 w
  hd3_F1 := fun w => by unfold F_shift; rw [m.hc3_1_0]; norm_cast
  hd3_R1 := p_sq_dvd_p_mul_R_tiny (by norm_num) m.c3_1
  u3_zero_of_ann := by
    intro u v h hd hann1
    obtain ⟨s, _, hm1⟩ := m.local_match_u3 u v h hd
    exact ⟨w_u3_8 u v h,
      F_shift_eq_zero_of_add_tinyIntegral_eq_zero (by norm_num) (by rw [← hm1, hann1, mul_zero])⟩

theorem t8_p7_C8_affine_u_eq_zero_of_minimal_ag (m : T8MinimalAGInterfaceP7)
    (u v : ℚ) (h : v ^ 2 = f8Q u) : u = 0 := by
  let cert := m.toColemanCertP7
  let mkLin (w : Fin 7 → ℤ_[7]) : (Fin 7 → ℚ_[7]) →ₗ[ℚ_[7]] ℚ_[7] :=
    { toFun := fun z => ∑ j : Fin 7, (w j : ℚ_[7]) * z j
      map_add' := fun z₁ z₂ => by simp [mul_add, Finset.sum_add_distrib]
      map_smul' := fun r z => by
        simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
        refine Finset.sum_congr rfl fun j _ => by ring }
  have hann1 := annihilates_all_of_finite_index cert.L 3 ![cert.D0, cert.D3, cert.D5]
    cert.finite_index (mkLin cert.w1) cert.ann_w1 (cert.ajAff u v h)
  have hann2 := annihilates_all_of_finite_index cert.L 3 ![cert.D0, cert.D3, cert.D5]
    cert.finite_index (mkLin cert.w2) cert.ann_w2 (cert.ajAff u v h)
  have hann4 := annihilates_all_of_finite_index cert.L 3 ![cert.D0, cert.D3, cert.D5]
    cert.finite_index (mkLin cert.w4) cert.ann_w4 (cert.ajAff u v h)
  have hw0_unit : ¬ ((7 : ℤ_[7]) ∣ cert.w4 0) := t8_unit_w4_0_of_congr (cert.hw4_congr 0)
  match hd : cert.diskAff u v h with
  | Disk8_7.inf => exact absurd hd (cert.not_inf_of_affine u v h)
  | Disk8_7.zeroPos =>
    have hw0 := strassmann_unique_zero_at_zero
      cert.hF_pos_0 cert.hF_pos_eq hw0_unit cert.hR_pos_dvd _ (cert.w_pos_zero_of_ann u v h hd hann4)
    exact cert.u_eq_zero_of_w_pos_zero u v h hd hw0
  | Disk8_7.zeroNeg =>
    have hw0 := strassmann_unique_zero_at_zero
      cert.hF_neg_0 cert.hF_neg_eq (not_dvd_p_neg hw0_unit) cert.hR_neg_dvd _
      (cert.w_neg_zero_of_ann u v h hd hann4)
    exact cert.u_eq_zero_of_w_neg_zero u v h hd hw0
  | Disk8_7.u1Pos =>
    obtain ⟨w, hw⟩ := cert.u1_zero_of_ann u v h (Or.inl hd) hann1 hann2
    have hdet := t8_det2_not_dvd_49_of_congr cert.hd1_I1 cert.hd1_I2 cert.hd1_d1 cert.hd1_d2
      t8_disk1_det_val1.2.2.2
    exact absurd hw (strassmann_two_diff_no_common_zero_v1
      cert.hd1_F1 cert.hd1_F2 hdet cert.hd1_R1 cert.hd1_R2 w)
  | Disk8_7.u1Neg =>
    obtain ⟨w, hw⟩ := cert.u1_zero_of_ann u v h (Or.inr hd) hann1 hann2
    have hdet := t8_det2_not_dvd_49_of_congr cert.hd1_I1 cert.hd1_I2 cert.hd1_d1 cert.hd1_d2
      t8_disk1_det_val1.2.2.2
    exact absurd hw (strassmann_two_diff_no_common_zero_v1
      cert.hd1_F1 cert.hd1_F2 hdet cert.hd1_R1 cert.hd1_R2 w)
  | Disk8_7.u2Pos =>
    obtain ⟨w, hw⟩ := cert.u2_zero_of_ann u v h (Or.inl hd) hann1 hann2
    have hdet := t8_det2_not_dvd_49_of_congr cert.hd2_I1 cert.hd2_I2 cert.hd2_d1 cert.hd2_d2
      t8_disk2_det_val1.2.2.2
    exact absurd hw (strassmann_two_diff_no_common_zero_v1
      cert.hd2_F1 cert.hd2_F2 hdet cert.hd2_R1 cert.hd2_R2 w)
  | Disk8_7.u2Neg =>
    obtain ⟨w, hw⟩ := cert.u2_zero_of_ann u v h (Or.inr hd) hann1 hann2
    have hdet := t8_det2_not_dvd_49_of_congr cert.hd2_I1 cert.hd2_I2 cert.hd2_d1 cert.hd2_d2
      t8_disk2_det_val1.2.2.2
    exact absurd hw (strassmann_two_diff_no_common_zero_v1
      cert.hd2_F1 cert.hd2_F2 hdet cert.hd2_R1 cert.hd2_R2 w)
  | Disk8_7.u3Pos =>
    obtain ⟨w, hw⟩ := cert.u3_zero_of_ann u v h (Or.inl hd) hann1
    have hI := not_dvd_pow_of_congr_int cert.hd3_I1 t8_disk3_single_val1.2.1
    have hdvd_d : (7 : ℤ_[7]) ∣ cert.d3_d1 := by
      have h0 : (7 : ℤ_[7]) ∣ (t8_d3_d1_approx : ℤ_[7]) := by
        obtain ⟨k, hk⟩ := t8_disk3_single_val1.2.2; exact ⟨k, by rw [hk]; push_cast; rfl⟩
      simpa using dvd_add cert.hd3_d1 h0
    exact absurd hw (strassmann_single_no_zero_v1 cert.hd3_F1 hI hdvd_d cert.hd3_R1 w)
  | Disk8_7.u3Neg =>
    obtain ⟨w, hw⟩ := cert.u3_zero_of_ann u v h (Or.inr hd) hann1
    have hI := not_dvd_pow_of_congr_int cert.hd3_I1 t8_disk3_single_val1.2.1
    have hdvd_d : (7 : ℤ_[7]) ∣ cert.d3_d1 := by
      have h0 : (7 : ℤ_[7]) ∣ (t8_d3_d1_approx : ℤ_[7]) := by
        obtain ⟨k, hk⟩ := t8_disk3_single_val1.2.2; exact ⟨k, by rw [hk]; push_cast; rfl⟩
      simpa using dvd_add cert.hd3_d1 h0
    exact absurd hw (strassmann_single_no_zero_v1 cert.hd3_F1 hI hdvd_d cert.hd3_R1 w)

theorem t8_p7_no_pos_goormaghtigh_of_minimal_ag (m : T8MinimalAGInterfaceP7)
    {x y : ℕ} (hy : 0 < y) (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 16, y ^ i) : False :=
  no_t8_goormaghtigh_of_C8_affine (t8_p7_C8_affine_u_eq_zero_of_minimal_ag m) hy h

theorem t8_p7_no_raw_of_minimal_ag (m : T8MinimalAGInterfaceP7)
    {x y : ℕ} (hy : 2 ≤ y) (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 16 - 1) : False :=
  no_t8_raw_of_C8_affine (t8_p7_C8_affine_u_eq_zero_of_minimal_ag m) hy h

/-! ### Section 5: `t = 9` (`C_9`, genus 8, rank 4, `GRH = 0`, `p = 5`, prec `5` matrix / `4` disks)

Honesty note:
- `K_9` has class number `h_{K_9} = 2` (`clgp = [2]`, `fu = 8`), certified `GRH = 0`
  in GHA run `50854840015` (`drafts/t9_certify_gha_50854840015_slot.log`), NOT `h_{K_9} = 1`.
  The `2`-Selmer exact sequence uses `Cl_S(K_9)[2] = 0` (`kerPsiDim = 0`).
- In `drafts/t9_selmer_fast_v3.json`, `stollSigma.cond1 = false` (`kerSigmaDim = 1`,
  `g0PairVecEqual = true`). No claim of `stollSigma.cond1 = true` is made.
- The local `drafts/t9_coleman_pari.log` conservatively prints `GRH=1 (certify=0, K9 clgp=2)`.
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

theorem f9Q_eq_geomCurveQ (u : ℚ) : f9Q u = geomCurveQ 9 u := by
  unfold f9Q geomCurveQ
  simp only [show 2 * 9 - 2 = 16 by norm_num, show 2 * 9 - 1 = 17 by norm_num,
    Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, zero_add]
  ring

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

theorem f9HomMod5_eq_zero :
    ∀ a b : ZMod 5,
      a ^ 17 + 4 * a ^ 16 * b + 16 * a ^ 15 * b ^ 2 + 64 * a ^ 14 * b ^ 3
        + 256 * a ^ 13 * b ^ 4 + 1024 * a ^ 12 * b ^ 5 + 4096 * a ^ 11 * b ^ 6
        + 16384 * a ^ 10 * b ^ 7 + 65536 * a ^ 9 * b ^ 8 + 262144 * a ^ 8 * b ^ 9
        + 1048576 * a ^ 7 * b ^ 10 + 4194304 * a ^ 6 * b ^ 11 + 16777216 * a ^ 5 * b ^ 12
        + 67108864 * a ^ 4 * b ^ 13 + 268435456 * a ^ 3 * b ^ 14
        + 1073741824 * a ^ 2 * b ^ 15 + 4294967296 * a * b ^ 16 + 4294967296 * b ^ 17 = 0 →
      a = 0 ∧ b = 0 := by decide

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

theorem t9_u_mod5_cases :
    ∀ u v : ZMod 5, v ^ 2 = f9Mod 5 u → u = 0 ∨ u = 3 ∨ u = 4 := by decide

theorem t9_reduction_u_mod5 {u v : ℚ} (h : v ^ 2 = f9Q u) (hu : ‖(u : ℚ_[5])‖ ≤ 1) :
    ‖(u : ℚ_[5])‖ < 1 ∨ ‖(u : ℚ_[5]) - 3‖ < 1 ∨ ‖(u : ℚ_[5]) - 4‖ < 1 := by
  have hf_le : ‖((f9Q u : ℚ) : ℚ_[5])‖ ≤ 1 := by
    rw [f9Q_eq_geomCurveQ]; exact norm_geomCurveQ_le_one (p := 5) 9 hu
  have hv_le : ‖(v : ℚ_[5])‖ ≤ 1 := norm_v_le_one_of_norm_f_le_one h hf_le
  let uz : ℤ_[5] := ⟨(u : ℚ_[5]), hu⟩
  let vz : ℤ_[5] := ⟨(v : ℚ_[5]), hv_le⟩
  have hzv : vz ^ 2 =
      uz ^ 17 + 4 * uz ^ 16 + 16 * uz ^ 15 + 64 * uz ^ 14 + 256 * uz ^ 13 + 1024 * uz ^ 12
        + 4096 * uz ^ 11 + 16384 * uz ^ 10 + 65536 * uz ^ 9 + 262144 * uz ^ 8
        + 1048576 * uz ^ 7 + 4194304 * uz ^ 6 + 16777216 * uz ^ 5 + 67108864 * uz ^ 4
        + 268435456 * uz ^ 3 + 1073741824 * uz ^ 2 + 4294967296 * uz + 4294967296 := by
    apply Subtype.ext
    change (v : ℚ_[5]) ^ 2 = _
    have hq := congrArg (fun q : ℚ => (q : ℚ_[5])) h
    unfold f9Q at hq; push_cast at hq ⊢; exact hq
  have hm : (PadicInt.toZMod vz) ^ 2 = f9Mod 5 (PadicInt.toZMod uz) := by
    have := congrArg (PadicInt.toZMod (p := 5)) hzv
    unfold f9Mod; simpa [map_ofNat] using this
  rcases t9_u_mod5_cases _ _ hm with h0 | h3 | h4
  · left
    have := (norm_sub_lt_one_iff_toZMod_eq (p := 5) (x := uz) (r := 0)).mpr (by simpa using h0)
    simpa [uz] using this
  · right; left
    have := (norm_sub_lt_one_iff_toZMod_eq (p := 5) (x := uz) (r := 3)).mpr (by simpa using h3)
    simpa [uz] using this
  · right; right
    have := (norm_sub_lt_one_iff_toZMod_eq (p := 5) (x := uz) (r := 4)).mpr (by simpa using h4)
    simpa [uz] using this

-- Exact mod-`5^5` Coleman matrix `[D0, D3, D6, D9]` (from `wall2_t9_t10_t11_coleman_cert.lean`)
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

noncomputable def t9_w_witness (i : Fin 4) (k : Fin 8) : ℤ_[5] :=
  (((t9_w i).getD k.val 0 : ℤ) : ℤ_[5])

def t9_minor_4x4 : ℤ :=
  det4Int
    (2*5 + 2*5^2 + 4*5^3)         (3*5 + 4*5^2 + 2*5^4)         (3*5 + 5^2 + 2*5^3 + 4*5^4)   (5 + 3*5^2 + 4*5^3 + 3*5^4)
    (4*5 + 4*5^2 + 3*5^3)         (3*5 + 5^2 + 2*5^4)           (4*5 + 2*5^3 + 2*5^4)         (3*5^2 + 4*5^3 + 5^4)
    (3*5 + 3*5^2 + 4*5^3 + 4*5^4) (4*5 + 4*5^2)                 (3*5 + 4*5^2 + 3*5^3 + 2*5^4) (3*5 + 3*5^2 + 2*5^3 + 2*5^4)
    (3*5 + 4*5^2 + 5^3)           (4*5 + 3*5^2 + 4*5^3 + 3*5^4) (4*5 + 2*5^2 + 3*5^3 + 5^4)   (4*5 + 2*5^2 + 4*5^4)

theorem t9_minor_v5_eq_4 :
    (5 : ℤ) ^ 4 ∣ t9_minor_4x4 ∧ ¬ ((5 : ℤ) ^ 5 ∣ t9_minor_4x4) := by
  unfold t9_minor_4x4 det4Int det3; norm_num

theorem t9_ortho_mod_5_5 :
    ∀ i j : Fin 4, (5 : ℤ) ^ 5 ∣ dotList (t9_w i) (t9_L j) := by
  intro i j; fin_cases i <;> fin_cases j <;> simp [t9_w, t9_L, dotList]

def t9_w1_0 : ℤ := 4 + 5 + 4 * 5 ^ 3 + 2 * 5 ^ 4
def t9_w4_7 : ℤ := 1

theorem t9_unit_w1_0_int : ¬ ((5 : ℤ) ∣ t9_w1_0) := by unfold t9_w1_0; norm_num
theorem t9_unit_w4_7_int : ¬ ((5 : ℤ) ∣ t9_w4_7) := by unfold t9_w4_7; norm_num
theorem t9_unit_w1_0_witness : ¬ ((5 : ℤ_[5]) ∣ t9_w_witness 0 0) := by
  change ¬ ((5 : ℤ_[5]) ∣ (t9_w1_0 : ℤ_[5]))
  exact not_dvd_p_of_int_not_dvd t9_unit_w1_0_int
theorem t9_unit_w4_7_witness : ¬ ((5 : ℤ_[5]) ∣ t9_w_witness 3 7) := by
  change ¬ ((5 : ℤ_[5]) ∣ (t9_w4_7 : ℤ_[5]))
  exact not_dvd_p_of_int_not_dvd t9_unit_w4_7_int
theorem t9_unit_w1_0_of_congr {c : ℤ_[5]}
    (hc : (5 : ℤ_[5]) ∣ c - (t9_w1_0 : ℤ_[5])) : ¬ ((5 : ℤ_[5]) ∣ c) :=
  not_dvd_p_of_congr_int hc t9_unit_w1_0_int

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

theorem t9_det_disk3_of_congr {a₀ b₀ d₁ d₂ : ℤ_[5]}
    (ha : (5 : ℤ_[5]) ∣ a₀ - (t9_a0_disk3 : ℤ_[5]))
    (hb : (5 : ℤ_[5]) ∣ b₀ - (t9_b0_disk3 : ℤ_[5]))
    (hd₁ : (5 : ℤ_[5]) ∣ d₁ - (t9_d1_disk3 : ℤ_[5]))
    (hd₂ : (5 : ℤ_[5]) ∣ d₂ - (t9_d2_disk3 : ℤ_[5])) :
    ¬ ((5 : ℤ_[5]) ∣ a₀ * d₂ - b₀ * d₁) :=
  not_dvd_p_det_of_congr ha hb hd₁ hd₂ t9_det_disk3_int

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

theorem t9_det_disk4_of_congr {a₀ b₀ d₁ d₂ : ℤ_[5]}
    (ha : (5 : ℤ_[5]) ∣ a₀ - (t9_a0_disk4 : ℤ_[5]))
    (hb : (5 : ℤ_[5]) ∣ b₀ - (t9_b0_disk4 : ℤ_[5]))
    (hd₁ : (5 : ℤ_[5]) ∣ d₁ - (t9_d1_disk4 : ℤ_[5]))
    (hd₂ : (5 : ℤ_[5]) ∣ d₂ - (t9_d2_disk4 : ℤ_[5])) :
    ¬ ((5 : ℤ_[5]) ∣ a₀ * d₂ - b₀ * d₁) :=
  not_dvd_p_det_of_congr ha hb hd₁ hd₂ t9_det_disk4_int

inductive T9Disk5
  | inf | zeroPos | zeroNeg | threePos | threeNeg | fourPos | fourNeg
  deriving DecidableEq

theorem t9_p5_disk0_dichotomy {u v : ℚ} (h : v ^ 2 = f9Q u) (hu : ‖(u : ℚ_[5])‖ < 1) :
    (‖(v : ℚ_[5]) - 65536‖ < 1 ∨ ‖(v : ℚ_[5]) + 65536‖ < 1) ∧
    ¬ (‖(v : ℚ_[5]) - 65536‖ < 1 ∧ ‖(v : ℚ_[5]) + 65536‖ < 1) := by
  have hf : ‖((f9Q u : ℚ) : ℚ_[5]) - ((65536 : ℤ) : ℚ_[5]) ^ 2‖ < 1 := by
    rw [f9Q_eq_geomCurveQ]
    have h4 : ((65536 : ℤ) : ℚ_[5]) ^ 2 = (4 : ℚ_[5]) ^ (2 * 9 - 2) := by norm_num
    rw [h4]
    exact norm_geomCurveQ_sub_const_lt_one (p := 5) 9 hu
  exact disk_dichotomy_of_norm_sub_sq_lt_one h hf (by norm_num)

theorem t9_p5_disk3_dichotomy {u v : ℚ} (h : v ^ 2 = f9Q u) (hu : ‖(u : ℚ_[5]) - 3‖ < 1) :
    (‖(v : ℚ_[5]) - 2‖ < 1 ∨ ‖(v : ℚ_[5]) + 2‖ < 1) ∧
    ¬ (‖(v : ℚ_[5]) - 2‖ < 1 ∧ ‖(v : ℚ_[5]) + 2‖ < 1) :=
  geomCurveQ_disk_dichotomy_of_int f9Q_eq_geomCurveQ h hu
    (by unfold f9Q; norm_num) (by unfold f9Q; norm_num) (by norm_num)

theorem t9_p5_disk4_dichotomy {u v : ℚ} (h : v ^ 2 = f9Q u) (hu : ‖(u : ℚ_[5]) - 4‖ < 1) :
    (‖(v : ℚ_[5]) - 2‖ < 1 ∨ ‖(v : ℚ_[5]) + 2‖ < 1) ∧
    ¬ (‖(v : ℚ_[5]) - 2‖ < 1 ∧ ‖(v : ℚ_[5]) + 2‖ < 1) :=
  geomCurveQ_disk_dichotomy_of_int f9Q_eq_geomCurveQ h hu
    (by unfold f9Q; norm_num) (by unfold f9Q; norm_num) (by norm_num)

noncomputable def diskAff9_5 (u v : ℚ) (_h : v ^ 2 = f9Q u) : T9Disk5 :=
  if ‖(u : ℚ_[5])‖ < 1 then
    if ‖(v : ℚ_[5]) - 65536‖ < 1 then T9Disk5.zeroPos else T9Disk5.zeroNeg
  else if ‖(u : ℚ_[5]) - 3‖ < 1 then
    if ‖(v : ℚ_[5]) - 2‖ < 1 then T9Disk5.threePos else T9Disk5.threeNeg
  else if ‖(u : ℚ_[5]) - 4‖ < 1 then
    if ‖(v : ℚ_[5]) - 2‖ < 1 then T9Disk5.fourPos else T9Disk5.fourNeg
  else T9Disk5.inf

theorem diskAff9_5_ne_inf_of_norm_le_one {u v : ℚ} (h : v ^ 2 = f9Q u)
    (hu : ‖(u : ℚ_[5])‖ ≤ 1) : diskAff9_5 u v h ≠ T9Disk5.inf := by
  unfold diskAff9_5
  rcases t9_reduction_u_mod5 h hu with h0 | h3 | h4
  · rw [ite_eq_left h0]; split_ifs <;> decide
  · by_cases h0 : ‖(u : ℚ_[5])‖ < 1
    · rw [ite_eq_left h0]; split_ifs <;> decide
    · rw [ite_eq_right h0, ite_eq_left h3]; split_ifs <;> decide
  · by_cases h0 : ‖(u : ℚ_[5])‖ < 1
    · rw [ite_eq_left h0]; split_ifs <;> decide
    · by_cases h3 : ‖(u : ℚ_[5]) - 3‖ < 1
      · rw [ite_eq_right h0, ite_eq_left h3]; split_ifs <;> decide
      · rw [ite_eq_right h0, ite_eq_right h3, ite_eq_left h4]; split_ifs <;> decide

theorem diskAff9_5_eq_zeroPos_implies {u v : ℚ} (h : v ^ 2 = f9Q u)
    (hd : diskAff9_5 u v h = T9Disk5.zeroPos) :
    ‖(u : ℚ_[5])‖ < 1 ∧ ‖(v : ℚ_[5]) - 65536‖ < 1 := by
  unfold diskAff9_5 at hd
  by_cases hu : ‖(u : ℚ_[5])‖ < 1
  · rw [ite_eq_left hu] at hd
    by_cases hv : ‖(v : ℚ_[5]) - 65536‖ < 1
    · exact ⟨hu, hv⟩
    · rw [ite_eq_right hv] at hd; cases hd
  · rw [ite_eq_right hu] at hd; split_ifs at hd

theorem diskAff9_5_eq_zeroNeg_implies {u v : ℚ} (h : v ^ 2 = f9Q u)
    (hd : diskAff9_5 u v h = T9Disk5.zeroNeg) :
    ‖(u : ℚ_[5])‖ < 1 ∧ ‖(v : ℚ_[5]) + 65536‖ < 1 := by
  unfold diskAff9_5 at hd
  by_cases hu : ‖(u : ℚ_[5])‖ < 1
  · rw [ite_eq_left hu] at hd
    by_cases hv : ‖(v : ℚ_[5]) - 65536‖ < 1
    · rw [ite_eq_left hv] at hd; cases hd
    · exact ⟨hu, (t9_p5_disk0_dichotomy h hu).1.resolve_left hv⟩
  · rw [ite_eq_right hu] at hd; split_ifs at hd

noncomputable def w_pos9 (u _v : ℚ) (_h : _v ^ 2 = f9Q u) : ℤ_[5] := uniformizerP 5 0 u
noncomputable def w_neg9 (u _v : ℚ) (_h : _v ^ 2 = f9Q u) : ℤ_[5] := uniformizerP 5 0 u
noncomputable def w_39 (u v : ℚ) (h : v ^ 2 = f9Q u) : ℤ_[5] :=
  if diskAff9_5 u v h = T9Disk5.threeNeg then -uniformizerP 5 3 u else uniformizerP 5 3 u
noncomputable def w_49 (u v : ℚ) (h : v ^ 2 = f9Q u) : ℤ_[5] :=
  if diskAff9_5 u v h = T9Disk5.fourNeg then -uniformizerP 5 4 u else uniformizerP 5 4 u

theorem u_eq_zero_of_w_pos9_zero (u v : ℚ) (h : v ^ 2 = f9Q u)
    (hd : diskAff9_5 u v h = T9Disk5.zeroPos) (hw : w_pos9 u v h = 0) : u = 0 :=
  u_eq_zero_of_uniformizerP_zero (diskAff9_5_eq_zeroPos_implies h hd).1 hw

theorem u_eq_zero_of_w_neg9_zero (u v : ℚ) (h : v ^ 2 = f9Q u)
    (hd : diskAff9_5 u v h = T9Disk5.zeroNeg) (hw : w_neg9 u v h = 0) : u = 0 :=
  u_eq_zero_of_uniformizerP_zero (diskAff9_5_eq_zeroNeg_implies h hd).1 hw

noncomputable def omega9_pos (i : Fin 8) : ℕ → ℤ_[5] := omegaPosG 5 (by decide) 9 i.val
noncomputable def omega9_neg (i : Fin 8) : ℕ → ℤ_[5] := omegaNegG 5 (by decide) 9 i.val

theorem omega9_pos_eval_zero (w : Fin 8 → ℤ_[5]) :
    ∑ i : Fin 8, w i * omega9_pos i 0 = w 0 := by
  rw [Finset.sum_eq_single 0]
  · simp [omega9_pos, omegaPosG_zero_zero 5 (by decide) 9]
  · intro i _ hi
    have hpos : 0 < i.val := Nat.pos_of_ne_zero (fun h => hi (Fin.ext h))
    rw [omega9_pos, omegaPosG_pos_zero 5 (by decide) 9 hpos, mul_zero]
  · intro h0; exact absurd (Finset.mem_univ 0) h0

theorem omega9_neg_eval_zero (w : Fin 8 → ℤ_[5]) :
    ∑ i : Fin 8, w i * omega9_neg i 0 = -w 0 := by
  rw [Finset.sum_eq_single 0]
  · simp [omega9_neg, omegaNegG_zero_zero 5 (by decide) 9]
  · intro i _ hi
    have hpos : 0 < i.val := Nat.pos_of_ne_zero (fun h => hi (Fin.ext h))
    rw [omega9_neg, omegaNegG_pos_zero 5 (by decide) 9 hpos, mul_zero]
  · intro h0; exact absurd (Finset.mem_univ 0) h0

/-- Verbatim copy of `Wall2T9T10T11ColemanCert.T9ColemanCertP5` (using our `T9Disk5`). -/
structure T9ColemanCertP5 where
  J : Type*
  [instAddCommGroup : AddCommGroup J]
  D : Fin 4 → J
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

/-- Minimal irreducible AG interface for `t = 9`, `p = 5`, `GRH = 0` (genus 8, rank 4;
`h_{K_9} = 2`, `Cl_S(K_9)[2] = 0`, `stollSigma.cond1 = false` in `t9_selmer_fast_v3.json`).
Discharges disk assignment, `𝔽_5` reduction, uniformizers, all `(0, ±65536)` binomial
power-series `F_pos/R_pos/F_neg/R_neg`, and all `(3, ±2)`, `(4, ±2)` `F_shift`/`R_tiny_divP`
fields unconditionally. -/
structure T9MinimalAGInterfaceP5 where
  J : Type*
  [instAddCommGroup : AddCommGroup J]
  D : Fin 4 → J
  L : J →+ (Fin 8 → ℚ_[5])
  finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 4 → ℤ), n ≠ 0 ∧ n • x = ∑ i, c i • D i
  w1 : Fin 8 → ℤ_[5]
  w2 : Fin 8 → ℤ_[5]
  hw1_0_congr : (5 : ℤ_[5]) ∣ w1 0 - (t9_w1_0 : ℤ_[5])
  ann1 : ∀ i : Fin 4, ∑ k : Fin 8, (w1 k : ℚ_[5]) * L (D i) k = 0
  ann2 : ∀ i : Fin 4, ∑ k : Fin 8, (w2 k : ℚ_[5]) * L (D i) k = 0
  ajAff : (u v : ℚ) → v ^ 2 = f9Q u → J
  mw_sieve_not_inf : ∀ (u v : ℚ), v ^ 2 = f9Q u → ‖(u : ℚ_[5])‖ ≤ 1
  local_match_pos : ∀ (u v : ℚ) (h : v ^ 2 = f9Q u),
    diskAff9_5 u v h = T9Disk5.zeroPos →
    (65536 : ℚ_[5]) * (∑ k : Fin 8, (w1 k : ℚ_[5]) * L (ajAff u v h) k) =
      ∑ k : Fin 8, (w1 k : ℚ_[5]) * tinyIntegral (omega9_pos k) (w_pos9 u v h)
  local_match_neg : ∀ (u v : ℚ) (h : v ^ 2 = f9Q u),
    diskAff9_5 u v h = T9Disk5.zeroNeg →
    (65536 : ℚ_[5]) * (∑ k : Fin 8, (w1 k : ℚ_[5]) * L (ajAff u v h) k) =
      ∑ k : Fin 8, (w1 k : ℚ_[5]) * tinyIntegral (omega9_neg k) (w_neg9 u v h)
  -- Local series on `(3, ±2)`
  a0_3 : ℤ_[5]
  b0_3 : ℤ_[5]
  d1_3 : ℤ_[5]
  d2_3 : ℤ_[5]
  ha0_3 : (5 : ℤ_[5]) ∣ a0_3 - (t9_a0_disk3 : ℤ_[5])
  hb0_3 : (5 : ℤ_[5]) ∣ b0_3 - (t9_b0_disk3 : ℤ_[5])
  hd1_3 : (5 : ℤ_[5]) ∣ d1_3 - (t9_d1_disk3 : ℤ_[5])
  hd2_3 : (5 : ℤ_[5]) ∣ d2_3 - (t9_d2_disk3 : ℤ_[5])
  cA_3 : ℕ → ℤ_[5]
  cB_3 : ℕ → ℤ_[5]
  hcA_3_0 : cA_3 0 = d1_3
  hcB_3_0 : cB_3 0 = d2_3
  local_match_3p : ∀ (u v : ℚ) (h : v ^ 2 = f9Q u),
    diskAff9_5 u v h = T9Disk5.threePos →
    ((5 * a0_3 : ℤ_[5]) : ℚ_[5]) + tinyIntegral cA_3 (uniformizerP 5 3 u) =
      ∑ k : Fin 8, (w1 k : ℚ_[5]) * L (ajAff u v h) k ∧
    ((5 * b0_3 : ℤ_[5]) : ℚ_[5]) + tinyIntegral cB_3 (uniformizerP 5 3 u) =
      ∑ k : Fin 8, (w2 k : ℚ_[5]) * L (ajAff u v h) k
  local_match_3n : ∀ (u v : ℚ) (h : v ^ 2 = f9Q u),
    diskAff9_5 u v h = T9Disk5.threeNeg →
    ((5 * a0_3 : ℤ_[5]) : ℚ_[5]) + tinyIntegral cA_3 (uniformizerP 5 3 u) =
      -(∑ k : Fin 8, (w1 k : ℚ_[5]) * L (ajAff u v h) k) ∧
    ((5 * b0_3 : ℤ_[5]) : ℚ_[5]) + tinyIntegral cB_3 (uniformizerP 5 3 u) =
      -(∑ k : Fin 8, (w2 k : ℚ_[5]) * L (ajAff u v h) k)
  -- Local series on `(4, ±2)`
  a0_4 : ℤ_[5]
  b0_4 : ℤ_[5]
  d1_4 : ℤ_[5]
  d2_4 : ℤ_[5]
  ha0_4 : (5 : ℤ_[5]) ∣ a0_4 - (t9_a0_disk4 : ℤ_[5])
  hb0_4 : (5 : ℤ_[5]) ∣ b0_4 - (t9_b0_disk4 : ℤ_[5])
  hd1_4 : (5 : ℤ_[5]) ∣ d1_4 - (t9_d1_disk4 : ℤ_[5])
  hd2_4 : (5 : ℤ_[5]) ∣ d2_4 - (t9_d2_disk4 : ℤ_[5])
  cA_4 : ℕ → ℤ_[5]
  cB_4 : ℕ → ℤ_[5]
  hcA_4_0 : cA_4 0 = d1_4
  hcB_4_0 : cB_4 0 = d2_4
  local_match_4p : ∀ (u v : ℚ) (h : v ^ 2 = f9Q u),
    diskAff9_5 u v h = T9Disk5.fourPos →
    ((5 * a0_4 : ℤ_[5]) : ℚ_[5]) + tinyIntegral cA_4 (uniformizerP 5 4 u) =
      ∑ k : Fin 8, (w1 k : ℚ_[5]) * L (ajAff u v h) k ∧
    ((5 * b0_4 : ℤ_[5]) : ℚ_[5]) + tinyIntegral cB_4 (uniformizerP 5 4 u) =
      ∑ k : Fin 8, (w2 k : ℚ_[5]) * L (ajAff u v h) k
  local_match_4n : ∀ (u v : ℚ) (h : v ^ 2 = f9Q u),
    diskAff9_5 u v h = T9Disk5.fourNeg →
    ((5 * a0_4 : ℤ_[5]) : ℚ_[5]) + tinyIntegral cA_4 (uniformizerP 5 4 u) =
      -(∑ k : Fin 8, (w1 k : ℚ_[5]) * L (ajAff u v h) k) ∧
    ((5 * b0_4 : ℤ_[5]) : ℚ_[5]) + tinyIntegral cB_4 (uniformizerP 5 4 u) =
      -(∑ k : Fin 8, (w2 k : ℚ_[5]) * L (ajAff u v h) k)

attribute [instance] T9MinimalAGInterfaceP5.instAddCommGroup

noncomputable def T9MinimalAGInterfaceP5.toColemanCertP5
    (m : T9MinimalAGInterfaceP5) : T9ColemanCertP5 where
  J := m.J; D := m.D; L := m.L; finite_index := m.finite_index
  w1 := m.w1; w2 := m.w2; hw1_0_congr := m.hw1_0_congr
  ann1 := m.ann1; ann2 := m.ann2; ajAff := m.ajAff
  diskAff := diskAff9_5
  not_inf_of_affine := fun u v h => diskAff9_5_ne_inf_of_norm_le_one h (m.mw_sieve_not_inf u v h)
  F_pos := F_tiny (by norm_num) (fun k => ∑ j : Fin 8, m.w1 j * omega9_pos j k)
  R_pos := R_tiny (by norm_num) (fun k => ∑ j : Fin 8, m.w1 j * omega9_pos j k)
  hF_pos_0 := F_tiny_zero (by norm_num) _
  hF_pos_eq := fun w => by simp [F_tiny, omega9_pos_eval_zero]
  hR_pos_dvd := R_tiny_dvd (by norm_num) _
  w_pos := w_pos9
  w_pos_zero_of_ann := by
    intro u v h hd h1
    apply F_tiny_eq_zero_of_tinyIntegral_eq_zero (by norm_num)
    rw [tinyIntegral_finset_sum (by norm_num) Finset.univ m.w1 omega9_pos,
      ← m.local_match_pos u v h hd, h1, mul_zero]
  u_eq_zero_of_w_pos_zero := u_eq_zero_of_w_pos9_zero
  F_neg := F_tiny (by norm_num) (fun k => ∑ j : Fin 8, m.w1 j * omega9_neg j k)
  R_neg := R_tiny (by norm_num) (fun k => ∑ j : Fin 8, m.w1 j * omega9_neg j k)
  hF_neg_0 := F_tiny_zero (by norm_num) _
  hF_neg_eq := fun w => by simp [F_tiny, omega9_neg_eval_zero]
  hR_neg_dvd := R_tiny_dvd (by norm_num) _
  w_neg := w_neg9
  w_neg_zero_of_ann := by
    intro u v h hd h1
    apply F_tiny_eq_zero_of_tinyIntegral_eq_zero (by norm_num)
    rw [tinyIntegral_finset_sum (by norm_num) Finset.univ m.w1 omega9_neg,
      ← m.local_match_neg u v h hd, h1, mul_zero]
  u_eq_zero_of_w_neg_zero := u_eq_zero_of_w_neg9_zero
  a0_3 := m.a0_3; b0_3 := m.b0_3; d1_3 := m.d1_3; d2_3 := m.d2_3
  ha0_3 := m.ha0_3; hb0_3 := m.hb0_3; hd1_3 := m.hd1_3; hd2_3 := m.hd2_3
  FA_3p := F_shift (by norm_num) ((5 : ℤ_[5]) * m.a0_3) m.cA_3
  FB_3p := F_shift (by norm_num) ((5 : ℤ_[5]) * m.b0_3) m.cB_3
  RA_3p := R_tiny_divP (by norm_num) m.cA_3
  RB_3p := R_tiny_divP (by norm_num) m.cB_3
  hFA_3p := fun w => by rw [← m.hcA_3_0]; simpa using F_shift_eq_p_mul (p := 5) (by norm_num) m.a0_3 m.cA_3 w
  hFB_3p := fun w => by rw [← m.hcB_3_0]; simpa using F_shift_eq_p_mul (p := 5) (by norm_num) m.b0_3 m.cB_3 w
  FA_3n := fun w => -F_shift (by norm_num) ((5 : ℤ_[5]) * m.a0_3) m.cA_3 (-w)
  FB_3n := fun w => -F_shift (by norm_num) ((5 : ℤ_[5]) * m.b0_3) m.cB_3 (-w)
  RA_3n := fun w => -R_tiny_divP (by norm_num) m.cA_3 (-w)
  RB_3n := fun w => -R_tiny_divP (by norm_num) m.cB_3 (-w)
  hFA_3n := fun w => by rw [← m.hcA_3_0]; simpa using neg_F_shift_eq_p_mul (p := 5) (by norm_num) m.a0_3 m.cA_3 w
  hFB_3n := fun w => by rw [← m.hcB_3_0]; simpa using neg_F_shift_eq_p_mul (p := 5) (by norm_num) m.b0_3 m.cB_3 w
  w_3 := w_39
  w_3p_zero := by
    intro u v h hd h1 h2
    have hne : diskAff9_5 u v h ≠ T9Disk5.threeNeg := by rw [hd]; decide
    have hw : w_39 u v h = uniformizerP 5 3 u := by simp [w_39, hne]
    rw [hw]
    obtain ⟨hm1, hm2⟩ := m.local_match_3p u v h hd
    exact ⟨F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 5) (by norm_num) (hm1.trans h1),
           F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 5) (by norm_num) (hm2.trans h2)⟩
  w_3n_zero := by
    intro u v h hd h1 h2
    have hw : w_39 u v h = -uniformizerP 5 3 u := by simp [w_39, hd]
    rw [hw, neg_neg]
    obtain ⟨hm1, hm2⟩ := m.local_match_3n u v h hd
    exact ⟨neg_eq_zero.mpr (F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 5) (by norm_num) (by rw [hm1, h1, neg_zero])),
           neg_eq_zero.mpr (F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 5) (by norm_num) (by rw [hm2, h2, neg_zero]))⟩
  a0_4 := m.a0_4; b0_4 := m.b0_4; d1_4 := m.d1_4; d2_4 := m.d2_4
  ha0_4 := m.ha0_4; hb0_4 := m.hb0_4; hd1_4 := m.hd1_4; hd2_4 := m.hd2_4
  FA_4p := F_shift (by norm_num) ((5 : ℤ_[5]) * m.a0_4) m.cA_4
  FB_4p := F_shift (by norm_num) ((5 : ℤ_[5]) * m.b0_4) m.cB_4
  RA_4p := R_tiny_divP (by norm_num) m.cA_4
  RB_4p := R_tiny_divP (by norm_num) m.cB_4
  hFA_4p := fun w => by rw [← m.hcA_4_0]; simpa using F_shift_eq_p_mul (p := 5) (by norm_num) m.a0_4 m.cA_4 w
  hFB_4p := fun w => by rw [← m.hcB_4_0]; simpa using F_shift_eq_p_mul (p := 5) (by norm_num) m.b0_4 m.cB_4 w
  FA_4n := fun w => -F_shift (by norm_num) ((5 : ℤ_[5]) * m.a0_4) m.cA_4 (-w)
  FB_4n := fun w => -F_shift (by norm_num) ((5 : ℤ_[5]) * m.b0_4) m.cB_4 (-w)
  RA_4n := fun w => -R_tiny_divP (by norm_num) m.cA_4 (-w)
  RB_4n := fun w => -R_tiny_divP (by norm_num) m.cB_4 (-w)
  hFA_4n := fun w => by rw [← m.hcA_4_0]; simpa using neg_F_shift_eq_p_mul (p := 5) (by norm_num) m.a0_4 m.cA_4 w
  hFB_4n := fun w => by rw [← m.hcB_4_0]; simpa using neg_F_shift_eq_p_mul (p := 5) (by norm_num) m.b0_4 m.cB_4 w
  w_4 := w_49
  w_4p_zero := by
    intro u v h hd h1 h2
    have hne : diskAff9_5 u v h ≠ T9Disk5.fourNeg := by rw [hd]; decide
    have hw : w_49 u v h = uniformizerP 5 4 u := by simp [w_49, hne]
    rw [hw]
    obtain ⟨hm1, hm2⟩ := m.local_match_4p u v h hd
    exact ⟨F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 5) (by norm_num) (hm1.trans h1),
           F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 5) (by norm_num) (hm2.trans h2)⟩
  w_4n_zero := by
    intro u v h hd h1 h2
    have hw : w_49 u v h = -uniformizerP 5 4 u := by simp [w_49, hd]
    rw [hw, neg_neg]
    obtain ⟨hm1, hm2⟩ := m.local_match_4n u v h hd
    exact ⟨neg_eq_zero.mpr (F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 5) (by norm_num) (by rw [hm1, h1, neg_zero])),
           neg_eq_zero.mpr (F_shift_eq_zero_of_add_tinyIntegral_eq_zero (p := 5) (by norm_num) (by rw [hm2, h2, neg_zero]))⟩

theorem t9_p5_C9_affine_u_eq_zero_of_minimal_ag (m : T9MinimalAGInterfaceP5)
    (u v : ℚ) (h : v ^ 2 = f9Q u) : u = 0 := by
  let cert := m.toColemanCertP5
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

theorem t9_p5_no_pos_goormaghtigh_of_minimal_ag (m : T9MinimalAGInterfaceP5)
    {x y : ℕ} (hy : 0 < y) (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 18, y ^ i) : False :=
  no_t9_goormaghtigh_of_C9_affine (t9_p5_C9_affine_u_eq_zero_of_minimal_ag m) hy h

theorem t9_p5_no_raw_of_minimal_ag (m : T9MinimalAGInterfaceP5)
    {x y : ℕ} (hy : 2 ≤ y) (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 18 - 1) : False :=
  no_t9_raw_of_C9_affine (t9_p5_C9_affine_u_eq_zero_of_minimal_ag m) hy h

/-! ### Section 6: `t = 10` (`C_10`, genus 9, rank 2, `GRH = 0`, `p = 5`, prec `4` matrix)

Honesty note:
- `drafts/wall2_grh0_t4_t10_selmer_certs.lean` records `h_{K_10} = 1 (odd)` with GHA
  Phase 1 `bnfcertify` closing `32/32` (`GRH = 0`). The earlier
  `drafts/t10_coleman_pari.log` and `drafts/wall2_t9_t10_t11_coleman_cert.lean`
  predate that certification and conservatively print `GRH=1 (t10_selmer certify=0)`.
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

theorem f10Q_eq_geomCurveQ (u : ℚ) : f10Q u = geomCurveQ 10 u := by
  unfold f10Q geomCurveQ
  simp only [show 2 * 10 - 2 = 18 by norm_num, show 2 * 10 - 1 = 19 by norm_num,
    Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, zero_add]
  ring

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
        + 68719476736 * b ^ 19 = 0 := by exact_mod_cast hhomQ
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

theorem t10_u_mod5_cases :
    ∀ u v : ZMod 5, v ^ 2 = f10Mod 5 u → u = 0 := by decide

theorem t10_reduction_u_mod5 {u v : ℚ} (h : v ^ 2 = f10Q u) (hu : ‖(u : ℚ_[5])‖ ≤ 1) :
    ‖(u : ℚ_[5])‖ < 1 := by
  have hf_le : ‖((f10Q u : ℚ) : ℚ_[5])‖ ≤ 1 := by
    rw [f10Q_eq_geomCurveQ]; exact norm_geomCurveQ_le_one (p := 5) 10 hu
  have hv_le : ‖(v : ℚ_[5])‖ ≤ 1 := norm_v_le_one_of_norm_f_le_one h hf_le
  let uz : ℤ_[5] := ⟨(u : ℚ_[5]), hu⟩
  let vz : ℤ_[5] := ⟨(v : ℚ_[5]), hv_le⟩
  have hzv : vz ^ 2 =
      uz ^ 19 + 4 * uz ^ 18 + 16 * uz ^ 17 + 64 * uz ^ 16 + 256 * uz ^ 15 + 1024 * uz ^ 14
        + 4096 * uz ^ 13 + 16384 * uz ^ 12 + 65536 * uz ^ 11 + 262144 * uz ^ 10
        + 1048576 * uz ^ 9 + 4194304 * uz ^ 8 + 16777216 * uz ^ 7 + 67108864 * uz ^ 6
        + 268435456 * uz ^ 5 + 1073741824 * uz ^ 4 + 4294967296 * uz ^ 3
        + 17179869184 * uz ^ 2 + 68719476736 * uz + 68719476736 := by
    apply Subtype.ext
    change (v : ℚ_[5]) ^ 2 = _
    have hq := congrArg (fun q : ℚ => (q : ℚ_[5])) h
    unfold f10Q at hq; push_cast at hq ⊢; exact hq
  have hm : (PadicInt.toZMod vz) ^ 2 = f10Mod 5 (PadicInt.toZMod uz) := by
    have := congrArg (PadicInt.toZMod (p := 5)) hzv
    unfold f10Mod; simpa [map_ofNat] using this
  have h0 := t10_u_mod5_cases _ _ hm
  have := (norm_sub_lt_one_iff_toZMod_eq (p := 5) (x := uz) (r := 0)).mpr (by simpa using h0)
  simpa [uz] using this

def t10_L0 : List ℤ :=
  [2*5^2, 3*5^2, 5 + 4*5^3, 2*5 + 2*5^2 + 3*5^3, 2*5 + 4*5^2 + 2*5^3,
   4*5 + 3*5^2 + 4*5^3, 3*5 + 3*5^2 + 5^3, 3*5^2 + 3*5^3, 2*5 + 3*5^2 + 4*5^3]
def t10_L1 : List ℤ :=
  [2*5 + 5^3, 2*5^2 + 3*5^3, 5 + 3*5^2 + 5^3, 5 + 3*5^2 + 3*5^3,
   3*5^2 + 2*5^3, 4*5^2 + 5^3, 2*5 + 5^2 + 2*5^3, 2*5, 4*5 + 2*5^2 + 5^3]
def t10_w7 : List ℤ :=
  [4 + 4*5 + 4*5^3, 0, 3 + 3*5 + 3*5^2 + 5^3, 0, 0, 0, 0, 0, 1]

noncomputable def t10_w7_witness (k : Fin 9) : ℤ_[5] :=
  ((t10_w7.getD k.val 0 : ℤ) : ℤ_[5])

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
theorem t10_unit_w7_0_witness : ¬ ((5 : ℤ_[5]) ∣ t10_w7_witness 0) := by
  change ¬ ((5 : ℤ_[5]) ∣ (t10_w7_0 : ℤ_[5]))
  exact not_dvd_p_of_int_not_dvd t10_unit_w7_0_int
theorem t10_unit_w7_8_witness : ¬ ((5 : ℤ_[5]) ∣ t10_w7_witness 8) := by
  change ¬ ((5 : ℤ_[5]) ∣ (t10_w7_8 : ℤ_[5]))
  exact not_dvd_p_of_int_not_dvd t10_unit_w7_8_int
theorem t10_unit_w7_0_of_congr {c : ℤ_[5]}
    (hc : (5 : ℤ_[5]) ∣ c - (t10_w7_0 : ℤ_[5])) : ¬ ((5 : ℤ_[5]) ∣ c) :=
  not_dvd_p_of_congr_int hc t10_unit_w7_0_int

inductive T10Disk5 | inf | zeroPos | zeroNeg deriving DecidableEq

theorem t10_p5_disk0_dichotomy {u v : ℚ} (h : v ^ 2 = f10Q u) (hu : ‖(u : ℚ_[5])‖ < 1) :
    (‖(v : ℚ_[5]) - 262144‖ < 1 ∨ ‖(v : ℚ_[5]) + 262144‖ < 1) ∧
    ¬ (‖(v : ℚ_[5]) - 262144‖ < 1 ∧ ‖(v : ℚ_[5]) + 262144‖ < 1) := by
  have hf : ‖((f10Q u : ℚ) : ℚ_[5]) - ((262144 : ℤ) : ℚ_[5]) ^ 2‖ < 1 := by
    rw [f10Q_eq_geomCurveQ]
    have h4 : ((262144 : ℤ) : ℚ_[5]) ^ 2 = (4 : ℚ_[5]) ^ (2 * 10 - 2) := by norm_num
    rw [h4]
    exact norm_geomCurveQ_sub_const_lt_one (p := 5) 10 hu
  exact disk_dichotomy_of_norm_sub_sq_lt_one h hf (by norm_num)

noncomputable def diskAff10_5 (u v : ℚ) (_h : v ^ 2 = f10Q u) : T10Disk5 :=
  if ‖(u : ℚ_[5])‖ < 1 then
    if ‖(v : ℚ_[5]) - 262144‖ < 1 then T10Disk5.zeroPos else T10Disk5.zeroNeg
  else T10Disk5.inf

theorem diskAff10_5_ne_inf_of_norm_le_one {u v : ℚ} (h : v ^ 2 = f10Q u)
    (hu : ‖(u : ℚ_[5])‖ ≤ 1) : diskAff10_5 u v h ≠ T10Disk5.inf := by
  unfold diskAff10_5
  rw [ite_eq_left (t10_reduction_u_mod5 h hu)]; split_ifs <;> decide

theorem diskAff10_5_eq_zeroPos_implies {u v : ℚ} (h : v ^ 2 = f10Q u)
    (hd : diskAff10_5 u v h = T10Disk5.zeroPos) :
    ‖(u : ℚ_[5])‖ < 1 ∧ ‖(v : ℚ_[5]) - 262144‖ < 1 := by
  unfold diskAff10_5 at hd
  by_cases hu : ‖(u : ℚ_[5])‖ < 1
  · rw [ite_eq_left hu] at hd
    by_cases hv : ‖(v : ℚ_[5]) - 262144‖ < 1
    · exact ⟨hu, hv⟩
    · rw [ite_eq_right hv] at hd; cases hd
  · rw [ite_eq_right hu] at hd; cases hd

theorem diskAff10_5_eq_zeroNeg_implies {u v : ℚ} (h : v ^ 2 = f10Q u)
    (hd : diskAff10_5 u v h = T10Disk5.zeroNeg) :
    ‖(u : ℚ_[5])‖ < 1 ∧ ‖(v : ℚ_[5]) + 262144‖ < 1 := by
  unfold diskAff10_5 at hd
  by_cases hu : ‖(u : ℚ_[5])‖ < 1
  · rw [ite_eq_left hu] at hd
    by_cases hv : ‖(v : ℚ_[5]) - 262144‖ < 1
    · rw [ite_eq_left hv] at hd; cases hd
    · exact ⟨hu, (t10_p5_disk0_dichotomy h hu).1.resolve_left hv⟩
  · rw [ite_eq_right hu] at hd; cases hd

theorem diskAff10_5_neg_v_of_zeroNeg {u v : ℚ} (h : v ^ 2 = f10Q u)
    (hd : diskAff10_5 u v h = T10Disk5.zeroNeg) :
    diskAff10_5 u (-v) (by simpa using h) = T10Disk5.zeroPos := by
  obtain ⟨hu, hvp⟩ := diskAff10_5_eq_zeroNeg_implies h hd
  unfold diskAff10_5
  rw [ite_eq_left hu, ite_eq_left (by simpa using (disk_involution_swap (p := 5) v 262144).mp hvp)]

noncomputable def w_pos10 (u _v : ℚ) (_h : _v ^ 2 = f10Q u) : ℤ_[5] := uniformizerP 5 0 u
noncomputable def w_neg10 (u _v : ℚ) (_h : _v ^ 2 = f10Q u) : ℤ_[5] := uniformizerP 5 0 u

theorem u_eq_zero_of_w_pos10_zero (u v : ℚ) (h : v ^ 2 = f10Q u)
    (hd : diskAff10_5 u v h = T10Disk5.zeroPos) (hw : w_pos10 u v h = 0) : u = 0 :=
  u_eq_zero_of_uniformizerP_zero (diskAff10_5_eq_zeroPos_implies h hd).1 hw

theorem u_eq_zero_of_w_neg10_zero (u v : ℚ) (h : v ^ 2 = f10Q u)
    (hd : diskAff10_5 u v h = T10Disk5.zeroNeg) (hw : w_neg10 u v h = 0) : u = 0 :=
  u_eq_zero_of_uniformizerP_zero (diskAff10_5_eq_zeroNeg_implies h hd).1 hw

noncomputable def omega10_pos (i : Fin 9) : ℕ → ℤ_[5] := omegaPosG 5 (by decide) 10 i.val
noncomputable def omega10_neg (i : Fin 9) : ℕ → ℤ_[5] := omegaNegG 5 (by decide) 10 i.val

theorem omega10_pos_eval_zero (w : Fin 9 → ℤ_[5]) :
    ∑ i : Fin 9, w i * omega10_pos i 0 = w 0 := by
  rw [Finset.sum_eq_single 0]
  · simp [omega10_pos, omegaPosG_zero_zero 5 (by decide) 10]
  · intro i _ hi
    have hpos : 0 < i.val := Nat.pos_of_ne_zero (fun h => hi (Fin.ext h))
    rw [omega10_pos, omegaPosG_pos_zero 5 (by decide) 10 hpos, mul_zero]
  · intro h0; exact absurd (Finset.mem_univ 0) h0

theorem omega10_neg_eval_zero (w : Fin 9 → ℤ_[5]) :
    ∑ i : Fin 9, w i * omega10_neg i 0 = -w 0 := by
  rw [Finset.sum_eq_single 0]
  · simp [omega10_neg, omegaNegG_zero_zero 5 (by decide) 10]
  · intro i _ hi
    have hpos : 0 < i.val := Nat.pos_of_ne_zero (fun h => hi (Fin.ext h))
    rw [omega10_neg, omegaNegG_pos_zero 5 (by decide) 10 hpos, mul_zero]
  · intro h0; exact absurd (Finset.mem_univ 0) h0

/-- Verbatim copy of `Wall2T9T10T11ColemanCert.T10ColemanCertP5` (using our `T10Disk5`). -/
structure T10ColemanCertP5 where
  J : Type*
  [instAddCommGroup : AddCommGroup J]
  D : Fin 2 → J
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

/-- Minimal irreducible Mathlib-missing AG interface for `t = 10`, `p = 5`, `GRH = 0`
(genus 9, rank 2; `h_{K_10} = 1`, GHA Phase 1 `bnfcertify` 32/32).
15 of the 27 fields of `T10ColemanCertP5` are net-discharged unconditionally (18 removed, 3 replaced; 12 remaining). -/
structure T10MinimalAGInterfaceP5 where
  J : Type*
  [instAddCommGroup : AddCommGroup J]
  D : Fin 2 → J
  L : J →+ (Fin 9 → ℚ_[5])
  finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 2 → ℤ), n ≠ 0 ∧ n • x = ∑ i, c i • D i
  w7 : Fin 9 → ℤ_[5]
  hw7_0_congr : (5 : ℤ_[5]) ∣ w7 0 - (t10_w7_0 : ℤ_[5])
  ann7 : ∀ i : Fin 2, ∑ k : Fin 9, (w7 k : ℚ_[5]) * L (D i) k = 0
  ajAff : (u v : ℚ) → v ^ 2 = f10Q u → J
  /-- Since `C_10(𝔽_5)` only has `u = 0`, ruling out `disk(∞)` suffices unconditionally! -/
  mw_sieve_not_inf : ∀ (u v : ℚ), v ^ 2 = f10Q u → ‖(u : ℚ_[5])‖ ≤ 1
  local_match_pos : ∀ (u v : ℚ) (h : v ^ 2 = f10Q u),
    diskAff10_5 u v h = T10Disk5.zeroPos →
    (262144 : ℚ_[5]) * (∑ k : Fin 9, (w7 k : ℚ_[5]) * L (ajAff u v h) k) =
      ∑ k : Fin 9, (w7 k : ℚ_[5]) * tinyIntegral (omega10_pos k) (w_pos10 u v h)
  local_match_neg : ∀ (u v : ℚ) (h : v ^ 2 = f10Q u),
    diskAff10_5 u v h = T10Disk5.zeroNeg →
    (262144 : ℚ_[5]) * (∑ k : Fin 9, (w7 k : ℚ_[5]) * L (ajAff u v h) k) =
      ∑ k : Fin 9, (w7 k : ℚ_[5]) * tinyIntegral (omega10_neg k) (w_neg10 u v h)

attribute [instance] T10MinimalAGInterfaceP5.instAddCommGroup

def T10MinimalAGInterfaceP5.ofInvolution
    (J : Type*) [AddCommGroup J] (D : Fin 2 → J) (L : J →+ (Fin 9 → ℚ_[5]))
    (finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 2 → ℤ), n ≠ 0 ∧ n • x = ∑ i, c i • D i)
    (w7 : Fin 9 → ℤ_[5])
    (hw7_0_congr : (5 : ℤ_[5]) ∣ w7 0 - (t10_w7_0 : ℤ_[5]))
    (ann7 : ∀ i : Fin 2, ∑ k : Fin 9, (w7 k : ℚ_[5]) * L (D i) k = 0)
    (ajAff : (u v : ℚ) → v ^ 2 = f10Q u → J)
    (mw_sieve_not_inf : ∀ (u v : ℚ), v ^ 2 = f10Q u → ‖(u : ℚ_[5])‖ ≤ 1)
    (involution_neg : ∀ (u v : ℚ) (h : v ^ 2 = f10Q u),
      L (ajAff u (-v) (by simpa using h)) = -L (ajAff u v h))
    (local_match_pos : ∀ (u v : ℚ) (h : v ^ 2 = f10Q u),
      diskAff10_5 u v h = T10Disk5.zeroPos →
      (262144 : ℚ_[5]) * (∑ k : Fin 9, (w7 k : ℚ_[5]) * L (ajAff u v h) k) =
        ∑ k : Fin 9, (w7 k : ℚ_[5]) * tinyIntegral (omega10_pos k) (w_pos10 u v h)) :
    T10MinimalAGInterfaceP5 where
  J := J; D := D; L := L; finite_index := finite_index
  w7 := w7; hw7_0_congr := hw7_0_congr; ann7 := ann7; ajAff := ajAff
  mw_sieve_not_inf := mw_sieve_not_inf; local_match_pos := local_match_pos
  local_match_neg := by
    intro u v h hd
    have hpos := local_match_pos u (-v) (by simpa using h) (diskAff10_5_neg_v_of_zeroNeg h hd)
    rw [involution_neg u v h] at hpos
    have hneg : ∀ k : Fin 9,
        tinyIntegral (omega10_neg k) (w_neg10 u v h) =
          -tinyIntegral (omega10_pos k) (w_pos10 u (-v) (by simpa using h)) := fun k =>
      tinyIntegral_neg (by norm_num) (omega10_pos k) (uniformizerP 5 0 u)
    simp_rw [hneg, mul_neg, Finset.sum_neg_distrib]
    simp only [Pi.neg_apply, mul_neg, Finset.sum_neg_distrib] at hpos
    linear_combination -hpos

noncomputable def T10MinimalAGInterfaceP5.toColemanCertP5
    (m : T10MinimalAGInterfaceP5) : T10ColemanCertP5 where
  J := m.J; D := m.D; L := m.L; finite_index := m.finite_index
  w7 := m.w7; hw7_0_congr := m.hw7_0_congr; ann7 := m.ann7; ajAff := m.ajAff
  diskAff := diskAff10_5
  not_inf_of_affine := fun u v h => diskAff10_5_ne_inf_of_norm_le_one h (m.mw_sieve_not_inf u v h)
  F_pos := F_tiny (by norm_num) (fun k => ∑ j : Fin 9, m.w7 j * omega10_pos j k)
  R_pos := R_tiny (by norm_num) (fun k => ∑ j : Fin 9, m.w7 j * omega10_pos j k)
  hF_pos_0 := F_tiny_zero (by norm_num) _
  hF_pos_eq := fun w => by simp [F_tiny, omega10_pos_eval_zero]
  hR_pos_dvd := R_tiny_dvd (by norm_num) _
  w_pos := w_pos10
  w_pos_zero_of_ann := by
    intro u v h hd h7
    apply F_tiny_eq_zero_of_tinyIntegral_eq_zero (by norm_num)
    rw [tinyIntegral_finset_sum (by norm_num) Finset.univ m.w7 omega10_pos,
      ← m.local_match_pos u v h hd, h7, mul_zero]
  u_eq_zero_of_w_pos_zero := u_eq_zero_of_w_pos10_zero
  F_neg := F_tiny (by norm_num) (fun k => ∑ j : Fin 9, m.w7 j * omega10_neg j k)
  R_neg := R_tiny (by norm_num) (fun k => ∑ j : Fin 9, m.w7 j * omega10_neg j k)
  hF_neg_0 := F_tiny_zero (by norm_num) _
  hF_neg_eq := fun w => by simp [F_tiny, omega10_neg_eval_zero]
  hR_neg_dvd := R_tiny_dvd (by norm_num) _
  w_neg := w_neg10
  w_neg_zero_of_ann := by
    intro u v h hd h7
    apply F_tiny_eq_zero_of_tinyIntegral_eq_zero (by norm_num)
    rw [tinyIntegral_finset_sum (by norm_num) Finset.univ m.w7 omega10_neg,
      ← m.local_match_neg u v h hd, h7, mul_zero]
  u_eq_zero_of_w_neg_zero := u_eq_zero_of_w_neg10_zero

theorem t10_p5_C10_affine_u_eq_zero_of_minimal_ag (m : T10MinimalAGInterfaceP5)
    (u v : ℚ) (h : v ^ 2 = f10Q u) : u = 0 := by
  let cert := m.toColemanCertP5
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

theorem t10_p5_no_pos_goormaghtigh_of_minimal_ag (m : T10MinimalAGInterfaceP5)
    {x y : ℕ} (hy : 0 < y) (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 20, y ^ i) : False :=
  no_t10_goormaghtigh_of_C10_affine (t10_p5_C10_affine_u_eq_zero_of_minimal_ag m) hy h

theorem t10_p5_no_raw_of_minimal_ag (m : T10MinimalAGInterfaceP5)
    {x y : ℕ} (hy : 2 ≤ y) (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 20 - 1) : False :=
  no_t10_raw_of_C10_affine (t10_p5_C10_affine_u_eq_zero_of_minimal_ag m) hy h

/-! ### Section 7: Axiom audit -/

#print axioms one_add_X_mul_invSqrtSeries_sq
#print axioms fSeriesG_mul_sPosG_sq
#print axioms fSeriesG_mul_sNegG_sq
#print axioms omegaPosG_zero_zero
#print axioms omegaPosG_pos_zero
#print axioms two_mul_omegaPosG_zero_one
#print axioms disk_dichotomy_of_norm_sub_sq_lt_one
#print axioms uniformizerP_spec
#print axioms u_eq_u0_of_uniformizerP_zero
#print axioms F_tiny_eq_zero_of_tinyIntegral_eq_zero
#print axioms tinyIntegral_finset_sum
#print axioms R_tiny_eq_p_mul_divP
#print axioms p_sq_dvd_p_mul_R_tiny
#print axioms F_shift_cast_eq
#print axioms F_shift_eq_zero_of_add_tinyIntegral_eq_zero
#print axioms F_shift_eq_p_mul
#print axioms neg_F_shift_eq_p_mul
#print axioms geomCurveQ_disk_dichotomy_of_int
-- t = 8
#print axioms f8Q_ne_zero
#print axioms t8_reduction_u_mod7
#print axioms ortho_t8_mod_7p10
#print axioms t8_minor_cols_123_val3
#print axioms t8_minor_det_ne_zero_of_congr
#print axioms hw4_0_t8_witness_unit
#print axioms hw4_6_t8_witness_unit
#print axioms t8_disk1_det_val1
#print axioms t8_disk2_det_val1
#print axioms t8_disk3_single_val1
#print axioms t8_det2_not_dvd_49_of_congr
#print axioms t8_p7_disk0_dichotomy
#print axioms t8_p7_disk1_dichotomy
#print axioms t8_p7_disk2_dichotomy
#print axioms t8_p7_disk3_dichotomy
#print axioms u_eq_zero_of_w_pos8_zero
#print axioms u_eq_zero_of_w_neg8_zero
#print axioms omega8_pos_eval_zero
#print axioms omega8_neg_eval_zero
#print axioms T8MinimalAGInterfaceP7.toColemanCertP7
#print axioms t8_p7_C8_affine_u_eq_zero_of_minimal_ag
#print axioms t8_p7_no_pos_goormaghtigh_of_minimal_ag
#print axioms t8_p7_no_raw_of_minimal_ag
-- t = 9
#print axioms f9Q_ne_zero
#print axioms t9_reduction_u_mod5
#print axioms t9_minor_v5_eq_4
#print axioms t9_ortho_mod_5_5
#print axioms t9_unit_w1_0_witness
#print axioms t9_unit_w4_7_witness
#print axioms t9_det_disk3_v5_eq_1
#print axioms t9_det_disk3_of_congr
#print axioms t9_det_disk4_v5_eq_1
#print axioms t9_det_disk4_of_congr
#print axioms t9_p5_disk0_dichotomy
#print axioms t9_p5_disk3_dichotomy
#print axioms t9_p5_disk4_dichotomy
#print axioms u_eq_zero_of_w_pos9_zero
#print axioms u_eq_zero_of_w_neg9_zero
#print axioms omega9_pos_eval_zero
#print axioms omega9_neg_eval_zero
#print axioms T9MinimalAGInterfaceP5.toColemanCertP5
#print axioms t9_p5_C9_affine_u_eq_zero_of_minimal_ag
#print axioms t9_p5_no_pos_goormaghtigh_of_minimal_ag
#print axioms t9_p5_no_raw_of_minimal_ag
-- t = 10
#print axioms f10Q_ne_zero
#print axioms t10_reduction_u_mod5
#print axioms t10_minor_v5_eq_2
#print axioms t10_ortho_w7_mod_5_4
#print axioms t10_unit_w7_0_witness
#print axioms t10_unit_w7_8_witness
#print axioms t10_p5_disk0_dichotomy
#print axioms u_eq_zero_of_w_pos10_zero
#print axioms u_eq_zero_of_w_neg10_zero
#print axioms omega10_pos_eval_zero
#print axioms omega10_neg_eval_zero
#print axioms T10MinimalAGInterfaceP5.ofInvolution
#print axioms T10MinimalAGInterfaceP5.toColemanCertP5
#print axioms t10_p5_C10_affine_u_eq_zero_of_minimal_ag
#print axioms t10_p5_no_pos_goormaghtigh_of_minimal_ag
#print axioms t10_p5_no_raw_of_minimal_ag

end Wall2GRH0T8T10ColemanBridge
