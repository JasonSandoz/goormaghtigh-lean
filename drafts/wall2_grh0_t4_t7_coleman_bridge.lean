/-
  Standalone Mathlib-only concrete Coleman / residue-disk / power-series bridge
  for `t = 4, 5, 6, 7` (all four `GRH = 0` curves generalizing
  `drafts/wall2_t3_global_bridge_p13.lean`).

  Namespace: `Wall2GRH0T4T7ColemanBridge`.
  Zero `drafts.*` imports, zero `sorry`, zero `native_decide`, strictly standard axioms
  (`propext`, `Classical.choice`, `Quot.sound`).

  What is discharged unconditionally in Lean 4:
  1. Universal binomial power-series identity `(1 + X) * invSqrtSeries ^ 2 = 1` in
     `PowerSeries ℤ_[p]` for EVERY odd prime `p` (`[Fact (Nat.Prime p)]`, `p ≠ 2`),
     plus universal Goormaghtigh curve expansion
     `fSeriesG p t * (sPosG p hp2 t) ^ 2 = 4 ^ (2 * t - 2)` for ALL `t ≥ 1` and odd `p`,
     giving explicit `ℤ_[p]` differential expansions `omegaSeriesG` with
     `coeff 0 (omegaSeriesG 0) = 1`, `coeff 0 (omegaSeriesG i) = 0` (`i > 0`), and
     `2 * coeff 1 sPosG = -1`.
  2. Universal `p`-adic residue-disk dichotomy (`disk_dichotomy_of_norm_sub_sq_lt_one`),
     Weierstrass norm drop (`norm_v_lt_one_of_norm_f_lt_one`), `𝔽_p`-reduction via
     `PadicInt.toZMod`, uniformizer `uniformizerP p u0 u = (u - u0) / p : ℤ_[p]` with
     `u_eq_u0_of_uniformizerP_zero`, and universal `tinyIntegral` core for all `p ≥ 5`
     with constructive `F_tiny` / `R_tiny` matching the exact Strassmann shape in
     `wall2_t4_t5_coleman_cert.lean` and `wall2_t6_t7_t8_coleman_cert.lean`.
  3. Concrete per-curve bridges:
     - `t = 4` (`C_4`, genus 3, rank 1, `GRH = 0`, `p = 5` & `p = 11`, prec `6`):
       concrete `ℤ_[5]` / `ℤ_[11]` witnesses, unconditional unit proofs, mod-`p^6`
       orthogonality, `T4Disk5` / `T4Disk11` dichotomies & uniformizers,
       `T4MinimalAGInterfaceP5 → T4ColemanCertP5`,
       `T4MinimalAGInterfaceP11 → T4ColemanCertP11`, and end-to-end
       `C_4(ℚ) = {∞, (0, ±64)}` / Goormaghtigh elimination.
     - `t = 5` (`C_5`, genus 4, rank 2, `GRH = 0`, `p = 5`, prec `4`):
       concrete `ℤ_[5]` witnesses `t5_wA_witness, t5_wB_witness`, unconditional units,
       mod-`5^4` orthogonality, `2×2` minor `v_5 = 2`, `(3, ±2)` Strassmann det
       `v_5 = 1` + congruence lifting, unconditional `𝔽_5` reduction
       `‖u‖_5 ≤ 1 → ‖u‖_5 < 1 ∨ ‖u - 3‖_5 < 1`, `T5Disk5` dichotomies & uniformizers,
       `T5MinimalAGInterfaceP5 → T5ColemanCertP5`, and end-to-end
       `C_5(ℚ) = {∞, (0, ±256)}` / Goormaghtigh elimination.
     - `t = 6` (`C_6`, genus 5, rank 3, `GRH = 0`, `p = 5`, prec `10`):
       concrete `ℤ_[5]` witnesses `t6_w1_witness, t6_w2_witness`, unconditional units,
       mod-`5^10` orthogonality, `3×3` minor `v_5 = 3` + congruence lifting,
       unconditional `𝔽_5` reduction `‖u‖_5 ≤ 1 → ‖u‖_5 < 1 ∨ ‖u - 4‖_5 < 1`,
       `T6Disk5` dichotomies & uniformizers, `T6MinimalAGInterfaceP5 → T6ColemanCertP5`,
       and end-to-end `C_6(ℚ) = {∞, (0, ±1024)}` / Goormaghtigh elimination.
     - `t = 7` (`C_7`, genus 6, rank 1, `GRH = 0`, `p = 5`, prec `10`):
       concrete `ℤ_[5]` witnesses `t7_wA0_witness, t7_wA5_witness`, unconditional units,
       mod-`5^10` orthogonality, `T7Disk5` dichotomy & uniformizers,
       `T7MinimalAGInterfaceP5 → T7ColemanCertP5`, and end-to-end
       `C_7(ℚ) = {∞, (0, ±4096)}` / Goormaghtigh elimination.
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

namespace Wall2GRH0T4T7ColemanBridge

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

/-! ### Section 4: `t = 4` (`C_4`, genus 3, rank 1, `GRH = 0`, `p = 5` & `p = 11`, prec `6`) -/

def f4Q (u : ℚ) : ℚ :=
  u ^ 7 + 4 * u ^ 6 + 16 * u ^ 5 + 64 * u ^ 4 + 256 * u ^ 3 + 1024 * u ^ 2 + 4096 * u + 4096

def f4Mod (p : ℕ) (u : ZMod p) : ZMod p :=
  u ^ 7 + 4 * u ^ 6 + 16 * u ^ 5 + 64 * u ^ 4 + 256 * u ^ 3 + 1024 * u ^ 2 + 4096 * u + 4096

theorem f4Q_eq_geomCurveQ (u : ℚ) : f4Q u = geomCurveQ 4 u := by
  unfold f4Q geomCurveQ
  simp only [show 2 * 4 - 2 = 6 by norm_num, show 2 * 4 - 1 = 7 by norm_num,
    Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, zero_add]
  ring

theorem t4_goormaghtigh_to_C4_Q {x y : ℕ}
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 8, y ^ i) :
    ((64 * (2 * (x : ℤ) + 1) : ℤ) : ℚ) ^ 2 = f4Q ((4 * (y : ℤ) : ℤ) : ℚ) := by
  have hz : ((x : ℤ) ^ 2 + (x : ℤ) + 1)
      = 1 + (y : ℤ) + (y : ℤ) ^ 2 + (y : ℤ) ^ 3 + (y : ℤ) ^ 4
        + (y : ℤ) ^ 5 + (y : ℤ) ^ 6 + (y : ℤ) ^ 7 := by
    have : x ^ 2 + x + 1 = 1 + y + y ^ 2 + y ^ 3 + y ^ 4 + y ^ 5 + y ^ 6 + y ^ 7 := by
      simpa [Finset.sum_range_succ, add_assoc] using h
    exact_mod_cast this
  have hC4 : (64 * (2 * (x : ℤ) + 1)) ^ 2 =
      (4 * (y : ℤ)) ^ 7 + 4 * (4 * (y : ℤ)) ^ 6 + 16 * (4 * (y : ℤ)) ^ 5 +
        64 * (4 * (y : ℤ)) ^ 4 + 256 * (4 * (y : ℤ)) ^ 3 + 1024 * (4 * (y : ℤ)) ^ 2 +
        4096 * (4 * (y : ℤ)) + 4096 := by
    linear_combination 16384 * hz
  have hq := congrArg (fun z : ℤ => (z : ℚ)) hC4
  unfold f4Q; simpa using hq

theorem no_t4_goormaghtigh_of_C4_affine
    (hC4 : ∀ u v : ℚ, v ^ 2 = f4Q u → u = 0)
    {x y : ℕ} (hy : 0 < y)
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 8, y ^ i) : False := by
  have hu0 : ((4 * (y : ℤ) : ℤ) : ℚ) = 0 := hC4 _ _ (t4_goormaghtigh_to_C4_Q h)
  have hy0 : (y : ℚ) = 0 := by
    have : (4 : ℚ) * (y : ℚ) = 0 := by simpa using hu0
    linarith
  exact (Nat.cast_ne_zero.mpr (Nat.ne_of_gt hy)) hy0

theorem f4HomMod5_eq_zero :
    ∀ a b : ZMod 5,
      a ^ 7 + 4 * a ^ 6 * b + 16 * a ^ 5 * b ^ 2 + 64 * a ^ 4 * b ^ 3
        + 256 * a ^ 3 * b ^ 4 + 1024 * a ^ 2 * b ^ 5
        + 4096 * a * b ^ 6 + 4096 * b ^ 7 = 0 → a = 0 ∧ b = 0 := by decide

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

/-! #### `t = 4` at `p = 5` (3 surviving disks: `∞`, `(0, ±64)`) -/

def t4_L0_5 : ℤ := 4 * 5 + 4 * 5 ^ 2 + 4 * 5 ^ 3 + 5 ^ 5
def t4_L1_5 : ℤ := 4 * 5 + 3 * 5 ^ 2 + 4 * 5 ^ 3 + 2 * 5 ^ 4 + 3 * 5 ^ 5
def t4_L2_5 : ℤ := 5 + 4 * 5 ^ 2 + 3 * 5 ^ 3
def t4_wA0_5 : ℤ := 4 + 5 ^ 2 + 4 * 5 ^ 3 + 4 * 5 ^ 4 + 3 * 5 ^ 5
def t4_wA2_5 : ℤ := 4 + 4 * 5 + 4 * 5 ^ 2 + 5 ^ 4
def t4_wB0_5 : ℤ := 1 + 5 + 2 * 5 ^ 3 + 5 ^ 4 + 5 ^ 5
def t4_wB1_5 : ℤ := 4 + 4 * 5 + 4 * 5 ^ 2 + 5 ^ 4

noncomputable def c0_4_5_witness : ℤ_[5] := (t4_wA0_5 : ℤ_[5])
noncomputable def c2_4_5_witness : ℤ_[5] := (t4_wA2_5 : ℤ_[5])

theorem ortho_t4_5_mod_p6 :
    (5 : ℤ) ^ 6 ∣ t4_wA0_5 * t4_L0_5 + t4_wA2_5 * t4_L2_5 ∧
    (5 : ℤ) ^ 6 ∣ t4_wB0_5 * t4_L0_5 + t4_wB1_5 * t4_L1_5 := by
  unfold t4_wA0_5 t4_wA2_5 t4_wB0_5 t4_wB1_5 t4_L0_5 t4_L1_5 t4_L2_5; norm_num

theorem unit_c0_4_5_int : ¬ ((5 : ℤ) ∣ t4_wA0_5) := by unfold t4_wA0_5; norm_num
theorem unit_c2_4_5_int : ¬ ((5 : ℤ) ∣ t4_wA2_5) := by unfold t4_wA2_5; norm_num
theorem hc0_4_5_witness_unit : ¬ ((5 : ℤ_[5]) ∣ c0_4_5_witness) :=
  not_dvd_p_of_int_not_dvd unit_c0_4_5_int
theorem hc2_4_5_witness_unit : ¬ ((5 : ℤ_[5]) ∣ c2_4_5_witness) :=
  not_dvd_p_of_int_not_dvd unit_c2_4_5_int
theorem unit_c0_4_5_of_congr {c₀ : ℤ_[5]} (hc : (5 : ℤ_[5]) ∣ c₀ - (t4_wA0_5 : ℤ_[5])) :
    ¬ ((5 : ℤ_[5]) ∣ c₀) := not_dvd_p_of_congr_int hc unit_c0_4_5_int

inductive T4Disk5 | inf | zeroPos | zeroNeg deriving DecidableEq

theorem t4_p5_disk_dichotomy {u v : ℚ} (h : v ^ 2 = f4Q u) (hu : ‖(u : ℚ_[5])‖ < 1) :
    (‖(v : ℚ_[5]) - 64‖ < 1 ∨ ‖(v : ℚ_[5]) + 64‖ < 1) ∧
    ¬ (‖(v : ℚ_[5]) - 64‖ < 1 ∧ ‖(v : ℚ_[5]) + 64‖ < 1) := by
  have hf : ‖((f4Q u : ℚ) : ℚ_[5]) - ((64 : ℤ) : ℚ_[5]) ^ 2‖ < 1 := by
    rw [f4Q_eq_geomCurveQ]
    have h4 : ((64 : ℤ) : ℚ_[5]) ^ 2 = (4 : ℚ_[5]) ^ (2 * 4 - 2) := by norm_num
    rw [h4]
    exact norm_geomCurveQ_sub_const_lt_one (p := 5) 4 hu
  exact disk_dichotomy_of_norm_sub_sq_lt_one h hf (by norm_num)

noncomputable def diskAff4_5 (u v : ℚ) (_h : v ^ 2 = f4Q u) : T4Disk5 :=
  if ‖(u : ℚ_[5])‖ < 1 then
    if ‖(v : ℚ_[5]) - 64‖ < 1 then T4Disk5.zeroPos else T4Disk5.zeroNeg
  else T4Disk5.inf

theorem diskAff4_5_ne_inf {u v : ℚ} (h : v ^ 2 = f4Q u) (hu : ‖(u : ℚ_[5])‖ < 1) :
    diskAff4_5 u v h ≠ T4Disk5.inf := by
  unfold diskAff4_5; rw [ite_eq_left hu]; split_ifs <;> decide

theorem diskAff4_5_eq_zeroPos_implies {u v : ℚ} (h : v ^ 2 = f4Q u)
    (hd : diskAff4_5 u v h = T4Disk5.zeroPos) :
    ‖(u : ℚ_[5])‖ < 1 ∧ ‖(v : ℚ_[5]) - 64‖ < 1 := by
  unfold diskAff4_5 at hd
  by_cases hu : ‖(u : ℚ_[5])‖ < 1
  · rw [ite_eq_left hu] at hd
    by_cases hv : ‖(v : ℚ_[5]) - 64‖ < 1
    · exact ⟨hu, hv⟩
    · rw [ite_eq_right hv] at hd; cases hd
  · rw [ite_eq_right hu] at hd; cases hd

theorem diskAff4_5_eq_zeroNeg_implies {u v : ℚ} (h : v ^ 2 = f4Q u)
    (hd : diskAff4_5 u v h = T4Disk5.zeroNeg) :
    ‖(u : ℚ_[5])‖ < 1 ∧ ‖(v : ℚ_[5]) + 64‖ < 1 := by
  unfold diskAff4_5 at hd
  by_cases hu : ‖(u : ℚ_[5])‖ < 1
  · rw [ite_eq_left hu] at hd
    by_cases hv : ‖(v : ℚ_[5]) - 64‖ < 1
    · rw [ite_eq_left hv] at hd; cases hd
    · exact ⟨hu, (t4_p5_disk_dichotomy h hu).1.resolve_left hv⟩
  · rw [ite_eq_right hu] at hd; cases hd

theorem diskAff4_5_neg_v_of_zeroNeg {u v : ℚ} (h : v ^ 2 = f4Q u)
    (hd : diskAff4_5 u v h = T4Disk5.zeroNeg) :
    diskAff4_5 u (-v) (by simpa using h) = T4Disk5.zeroPos := by
  obtain ⟨hu, hvp⟩ := diskAff4_5_eq_zeroNeg_implies h hd
  unfold diskAff4_5
  rw [ite_eq_left hu, ite_eq_left (by simpa using (disk_involution_swap (p := 5) v 64).mp hvp)]

noncomputable def w_pos4_5 (u _v : ℚ) (_h : _v ^ 2 = f4Q u) : ℤ_[5] := uniformizerP 5 0 u
noncomputable def w_neg4_5 (u _v : ℚ) (_h : _v ^ 2 = f4Q u) : ℤ_[5] := uniformizerP 5 0 u

theorem u_eq_zero_of_w_pos4_5_zero (u v : ℚ) (h : v ^ 2 = f4Q u)
    (hd : diskAff4_5 u v h = T4Disk5.zeroPos) (hw : w_pos4_5 u v h = 0) : u = 0 :=
  u_eq_zero_of_uniformizerP_zero (diskAff4_5_eq_zeroPos_implies h hd).1 hw

theorem u_eq_zero_of_w_neg4_5_zero (u v : ℚ) (h : v ^ 2 = f4Q u)
    (hd : diskAff4_5 u v h = T4Disk5.zeroNeg) (hw : w_neg4_5 u v h = 0) : u = 0 :=
  u_eq_zero_of_uniformizerP_zero (diskAff4_5_eq_zeroNeg_implies h hd).1 hw

noncomputable def a_pos4_5 : ℕ → ℤ_[5] := omegaPosG 5 (by decide) 4 0
noncomputable def b_pos4_5 : ℕ → ℤ_[5] := omegaPosG 5 (by decide) 4 2
noncomputable def a_neg4_5 : ℕ → ℤ_[5] := omegaNegG 5 (by decide) 4 0
noncomputable def b_neg4_5 : ℕ → ℤ_[5] := omegaNegG 5 (by decide) 4 2

theorem ha_pos4_5_0 : a_pos4_5 0 = 1 := omegaPosG_zero_zero 5 (by decide) 4
theorem hb_pos4_5_0 : b_pos4_5 0 = 0 := omegaPosG_pos_zero 5 (by decide) 4 (by decide)
theorem ha_neg4_5_0 : a_neg4_5 0 = -1 := omegaNegG_zero_zero 5 (by decide) 4
theorem hb_neg4_5_0 : b_neg4_5 0 = 0 := omegaNegG_pos_zero 5 (by decide) 4 (by decide)

/-- Verbatim copy of `Wall2T4T5ColemanCert.T4ColemanCertP5`. -/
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

/-- Minimal irreducible Mathlib-missing AG interface for `t = 4`, `p = 5`, `GRH = 0`.
15 of the 28 fields of `T4ColemanCertP5` are discharged unconditionally. -/
structure T4MinimalAGInterfaceP5 where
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
  mw_sieve_surviving : ∀ (u v : ℚ), v ^ 2 = f4Q u → ‖(u : ℚ_[5])‖ < 1
  local_match_pos : ∀ (u v : ℚ) (h : v ^ 2 = f4Q u),
    diskAff4_5 u v h = T4Disk5.zeroPos →
    (64 : ℚ_[5]) * ((c₀ : ℚ_[5]) * L (ajAff u v h) 0 + (c₂ : ℚ_[5]) * L (ajAff u v h) 2) =
      (c₀ : ℚ_[5]) * tinyIntegral a_pos4_5 (w_pos4_5 u v h)
        + (c₂ : ℚ_[5]) * tinyIntegral b_pos4_5 (w_pos4_5 u v h)
  local_match_neg : ∀ (u v : ℚ) (h : v ^ 2 = f4Q u),
    diskAff4_5 u v h = T4Disk5.zeroNeg →
    (64 : ℚ_[5]) * ((c₀ : ℚ_[5]) * L (ajAff u v h) 0 + (c₂ : ℚ_[5]) * L (ajAff u v h) 2) =
      (c₀ : ℚ_[5]) * tinyIntegral a_neg4_5 (w_neg4_5 u v h)
        + (c₂ : ℚ_[5]) * tinyIntegral b_neg4_5 (w_neg4_5 u v h)

attribute [instance] T4MinimalAGInterfaceP5.instAddCommGroup

def T4MinimalAGInterfaceP5.ofInvolution
    (J : Type*) [AddCommGroup J] (D0 : J) (L : J →+ (Fin 3 → ℚ_[5]))
    (finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 1 → ℤ),
      n ≠ 0 ∧ n • x = ∑ i, c i • (fun _ => D0) i)
    (c₀ c₂ : ℤ_[5])
    (hc₀_congr : (5 : ℤ_[5]) ∣ c₀ - (t4_wA0_5 : ℤ_[5]))
    (hc₂_congr : (5 : ℤ_[5]) ∣ c₂ - (t4_wA2_5 : ℤ_[5]))
    (ann_D0 : (c₀ : ℚ_[5]) * L D0 0 + (c₂ : ℚ_[5]) * L D0 2 = 0)
    (ajAff : (u v : ℚ) → v ^ 2 = f4Q u → J)
    (mw_sieve_surviving : ∀ (u v : ℚ), v ^ 2 = f4Q u → ‖(u : ℚ_[5])‖ < 1)
    (involution_neg : ∀ (u v : ℚ) (h : v ^ 2 = f4Q u),
      L (ajAff u (-v) (by simpa using h)) = - L (ajAff u v h))
    (local_match_pos : ∀ (u v : ℚ) (h : v ^ 2 = f4Q u),
      diskAff4_5 u v h = T4Disk5.zeroPos →
      (64 : ℚ_[5]) * ((c₀ : ℚ_[5]) * L (ajAff u v h) 0 + (c₂ : ℚ_[5]) * L (ajAff u v h) 2) =
        (c₀ : ℚ_[5]) * tinyIntegral a_pos4_5 (w_pos4_5 u v h)
          + (c₂ : ℚ_[5]) * tinyIntegral b_pos4_5 (w_pos4_5 u v h)) :
    T4MinimalAGInterfaceP5 where
  J := J; D0 := D0; L := L; finite_index := finite_index
  c₀ := c₀; c₂ := c₂; hc₀_congr := hc₀_congr; hc₂_congr := hc₂_congr
  ann_D0 := ann_D0; ajAff := ajAff; mw_sieve_surviving := mw_sieve_surviving
  local_match_pos := local_match_pos
  local_match_neg := by
    intro u v h hd
    have hpos := local_match_pos u (-v) (by simpa using h) (diskAff4_5_neg_v_of_zeroNeg h hd)
    rw [involution_neg u v h] at hpos
    have hna : tinyIntegral a_neg4_5 (w_neg4_5 u v h) =
        -tinyIntegral a_pos4_5 (w_pos4_5 u (-v) (by simpa using h)) :=
      tinyIntegral_neg (by norm_num) a_pos4_5 (uniformizerP 5 0 u)
    have hnb : tinyIntegral b_neg4_5 (w_neg4_5 u v h) =
        -tinyIntegral b_pos4_5 (w_pos4_5 u (-v) (by simpa using h)) :=
      tinyIntegral_neg (by norm_num) b_pos4_5 (uniformizerP 5 0 u)
    rw [hna, hnb]; simp only [Pi.neg_apply] at hpos; linear_combination -hpos

noncomputable def T4MinimalAGInterfaceP5.toColemanCertP5
    (m : T4MinimalAGInterfaceP5) : T4ColemanCertP5 where
  J := m.J; D0 := m.D0; L := m.L; finite_index := m.finite_index
  c₀ := m.c₀; c₂ := m.c₂; hc₀_congr := m.hc₀_congr; hc₂_congr := m.hc₂_congr
  ann_D0 := m.ann_D0; ajAff := m.ajAff
  diskAff := diskAff4_5
  not_inf_of_affine := fun u v h => diskAff4_5_ne_inf h (m.mw_sieve_surviving u v h)
  F_pos := F_tiny (by norm_num) (fun k => m.c₀ * a_pos4_5 k + m.c₂ * b_pos4_5 k)
  R_pos := R_tiny (by norm_num) (fun k => m.c₀ * a_pos4_5 k + m.c₂ * b_pos4_5 k)
  hF_pos_0 := F_tiny_zero (by norm_num) _
  hF_pos_eq := fun w => by simp [F_tiny, ha_pos4_5_0, hb_pos4_5_0]
  hR_pos_dvd := R_tiny_dvd (by norm_num) _
  w_pos := w_pos4_5
  w_pos_zero_of_ann := by
    intro u v h hd hann
    apply F_tiny_eq_zero_of_tinyIntegral_eq_zero (by norm_num)
    rw [tinyIntegral_linear_comb (by norm_num) m.c₀ m.c₂ a_pos4_5 b_pos4_5,
      ← m.local_match_pos u v h hd, hann, mul_zero]
  u_eq_zero_of_w_pos_zero := u_eq_zero_of_w_pos4_5_zero
  F_neg := F_tiny (by norm_num) (fun k => m.c₀ * a_neg4_5 k + m.c₂ * b_neg4_5 k)
  R_neg := R_tiny (by norm_num) (fun k => m.c₀ * a_neg4_5 k + m.c₂ * b_neg4_5 k)
  hF_neg_0 := F_tiny_zero (by norm_num) _
  hF_neg_eq := fun w => by simp [F_tiny, ha_neg4_5_0, hb_neg4_5_0]
  hR_neg_dvd := R_tiny_dvd (by norm_num) _
  w_neg := w_neg4_5
  w_neg_zero_of_ann := by
    intro u v h hd hann
    apply F_tiny_eq_zero_of_tinyIntegral_eq_zero (by norm_num)
    rw [tinyIntegral_linear_comb (by norm_num) m.c₀ m.c₂ a_neg4_5 b_neg4_5,
      ← m.local_match_neg u v h hd, hann, mul_zero]
  u_eq_zero_of_w_neg_zero := u_eq_zero_of_w_neg4_5_zero

theorem t4_p5_C4_affine_u_eq_zero_of_minimal_ag (m : T4MinimalAGInterfaceP5)
    (u v : ℚ) (h : v ^ 2 = f4Q u) : u = 0 := by
  let cert := m.toColemanCertP5
  let ω : (Fin 3 → ℚ_[5]) →ₗ[ℚ_[5]] ℚ_[5] :=
    { toFun := fun z => (cert.c₀ : ℚ_[5]) * z 0 + (cert.c₂ : ℚ_[5]) * z 2
      map_add' := fun z₁ z₂ => by simp; ring
      map_smul' := fun r z => by simp; ring }
  have hann := annihilates_all_of_finite_index cert.L 1 (fun _ => cert.D0)
    cert.finite_index ω (fun _ => cert.ann_D0) (cert.ajAff u v h)
  have hc₀_unit := unit_c0_4_5_of_congr cert.hc₀_congr
  match hd : cert.diskAff u v h with
  | T4Disk5.inf => exact absurd hd (cert.not_inf_of_affine u v h)
  | T4Disk5.zeroPos =>
    have hw0 := strassmann_unique_zero_at_zero cert.hF_pos_0 cert.hF_pos_eq hc₀_unit
      cert.hR_pos_dvd _ (cert.w_pos_zero_of_ann u v h hd hann)
    exact cert.u_eq_zero_of_w_pos_zero u v h hd hw0
  | T4Disk5.zeroNeg =>
    have hw0 := strassmann_unique_zero_at_zero cert.hF_neg_0 cert.hF_neg_eq (not_dvd_p_neg hc₀_unit)
      cert.hR_neg_dvd _ (cert.w_neg_zero_of_ann u v h hd hann)
    exact cert.u_eq_zero_of_w_neg_zero u v h hd hw0

theorem t4_p5_no_pos_goormaghtigh_of_minimal_ag (m : T4MinimalAGInterfaceP5)
    {x y : ℕ} (hy : 0 < y) (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 8, y ^ i) : False :=
  no_t4_goormaghtigh_of_C4_affine (t4_p5_C4_affine_u_eq_zero_of_minimal_ag m) hy h

/-! #### `t = 4` at `p = 11` (4 surviving disks: `∞`, `(0, ±64)`, `W = (9, 0)`) -/

def t4_L0_11 : ℤ := 11 + 5 * 11 ^ 2 + 2 * 11 ^ 3 + 9 * 11 ^ 4 + 3 * 11 ^ 5
def t4_L1_11 : ℤ := 5 * 11 + 4 * 11 ^ 3 + 5 * 11 ^ 4
def t4_L2_11 : ℤ := 6 * 11 + 11 ^ 2 + 10 * 11 ^ 3 + 3 * 11 ^ 4 + 6 * 11 ^ 5
def t4_wA0_11 : ℤ := 5 + 9 * 11 + 7 * 11 ^ 3 + 4 * 11 ^ 4 + 4 * 11 ^ 5
def t4_wA2_11 : ℤ := 1 + 5 * 11 + 2 * 11 ^ 2 + 9 * 11 ^ 3 + 3 * 11 ^ 4 + 3 * 11 ^ 5
def t4_wB0_11 : ℤ := 6 + 10 * 11 + 6 * 11 ^ 2 + 5 * 11 ^ 3 + 10 * 11 ^ 4 + 9 * 11 ^ 5
def t4_wB1_11 : ℤ := 1 + 5 * 11 + 2 * 11 ^ 2 + 9 * 11 ^ 3 + 3 * 11 ^ 4 + 3 * 11 ^ 5

noncomputable def c0_4_11_witness : ℤ_[11] := (t4_wA0_11 : ℤ_[11])
noncomputable def c2_4_11_witness : ℤ_[11] := (t4_wA2_11 : ℤ_[11])

theorem ortho_t4_11_mod_p6 :
    (11 : ℤ) ^ 6 ∣ t4_wA0_11 * t4_L0_11 + t4_wA2_11 * t4_L2_11 ∧
    (11 : ℤ) ^ 6 ∣ t4_wB0_11 * t4_L0_11 + t4_wB1_11 * t4_L1_11 := by
  unfold t4_wA0_11 t4_wA2_11 t4_wB0_11 t4_wB1_11 t4_L0_11 t4_L1_11 t4_L2_11; norm_num

theorem unit_c0_4_11_int : ¬ ((11 : ℤ) ∣ t4_wA0_11) := by unfold t4_wA0_11; norm_num
theorem unit_c2_4_11_int : ¬ ((11 : ℤ) ∣ t4_wA2_11) := by unfold t4_wA2_11; norm_num
theorem unit_wA_W11_int : ¬ ((11 : ℤ) ∣ t4_wA0_11 + t4_wA2_11 * 81) := by
  unfold t4_wA0_11 t4_wA2_11; norm_num

theorem hc0_4_11_witness_unit : ¬ ((11 : ℤ_[11]) ∣ c0_4_11_witness) :=
  not_dvd_p_of_int_not_dvd unit_c0_4_11_int
theorem hc2_4_11_witness_unit : ¬ ((11 : ℤ_[11]) ∣ c2_4_11_witness) :=
  not_dvd_p_of_int_not_dvd unit_c2_4_11_int
theorem unit_c0_4_11_of_congr {c₀ : ℤ_[11]} (hc : (11 : ℤ_[11]) ∣ c₀ - (t4_wA0_11 : ℤ_[11])) :
    ¬ ((11 : ℤ_[11]) ∣ c₀) := not_dvd_p_of_congr_int hc unit_c0_4_11_int

theorem unit_wA_W11_of_congr {c₀ c₂ uW : ℤ_[11]}
    (hc₀ : (11 : ℤ_[11]) ∣ c₀ - (t4_wA0_11 : ℤ_[11]))
    (hc₂ : (11 : ℤ_[11]) ∣ c₂ - (t4_wA2_11 : ℤ_[11]))
    (huW : (11 : ℤ_[11]) ∣ uW - (9 : ℤ_[11])) :
    ¬ ((11 : ℤ_[11]) ∣ c₀ + c₂ * uW ^ 2) := by
  refine not_dvd_p_of_congr_int (a := t4_wA0_11 + t4_wA2_11 * 81) ?_ unit_wA_W11_int
  have hdecomp :
      c₀ + c₂ * uW ^ 2 - ((t4_wA0_11 + t4_wA2_11 * 81 : ℤ) : ℤ_[11])
      = (c₀ - (t4_wA0_11 : ℤ_[11])) + (c₂ - (t4_wA2_11 : ℤ_[11])) * uW ^ 2
        + (t4_wA2_11 : ℤ_[11]) * (uW + 9) * (uW - (9 : ℤ_[11])) := by push_cast; ring
  rw [hdecomp]
  exact dvd_add (dvd_add hc₀ (dvd_mul_of_dvd_left hc₂ _)) (dvd_mul_of_dvd_right huW _)

inductive T4Disk11 | inf | zeroPos | zeroNeg | weierstrass9 deriving DecidableEq

theorem t4_p11_disk_dichotomy {u v : ℚ} (h : v ^ 2 = f4Q u) (hu : ‖(u : ℚ_[11])‖ < 1) :
    (‖(v : ℚ_[11]) - 64‖ < 1 ∨ ‖(v : ℚ_[11]) + 64‖ < 1) ∧
    ¬ (‖(v : ℚ_[11]) - 64‖ < 1 ∧ ‖(v : ℚ_[11]) + 64‖ < 1) := by
  have hf : ‖((f4Q u : ℚ) : ℚ_[11]) - ((64 : ℤ) : ℚ_[11]) ^ 2‖ < 1 := by
    rw [f4Q_eq_geomCurveQ]
    have h4 : ((64 : ℤ) : ℚ_[11]) ^ 2 = (4 : ℚ_[11]) ^ (2 * 4 - 2) := by norm_num
    rw [h4]
    exact norm_geomCurveQ_sub_const_lt_one (p := 11) 4 hu
  exact disk_dichotomy_of_norm_sub_sq_lt_one h hf (by norm_num)

theorem t4_p11_weierstrass_norm_v {u v : ℚ} (h : v ^ 2 = f4Q u) (hu : ‖(u : ℚ_[11]) - 9‖ < 1) :
    ‖(v : ℚ_[11])‖ < 1 := by
  have hdiff : ‖((f4Q u : ℚ) : ℚ_[11]) - ((f4Q 9 : ℚ) : ℚ_[11])‖ < 1 := by
    rw [f4Q_eq_geomCurveQ u, f4Q_eq_geomCurveQ 9]
    exact norm_geomCurveQ_sub_lt_one (p := 11) 4 (by simpa using hu)
      (by simpa using norm_nat_cast_le_one (p := 11) 9)
  have h9 : ‖((f4Q 9 : ℚ) : ℚ_[11])‖ < 1 := by
    have h1 : ((f4Q 9 : ℚ) : ℚ_[11]) = (((8583949 : ℤ) : ℤ_[11]) : ℚ_[11]) := by
      have : f4Q 9 = (8583949 : ℚ) := by unfold f4Q; norm_num
      rw [this]; push_cast; rfl
    rw [h1, ← PadicInt.norm_def, PadicInt.norm_int_lt_one_iff_dvd]; norm_num
  have hfu : ‖((f4Q u : ℚ) : ℚ_[11])‖ < 1 := by
    have heq : ((f4Q u : ℚ) : ℚ_[11]) =
        (((f4Q u : ℚ) : ℚ_[11]) - ((f4Q 9 : ℚ) : ℚ_[11])) + ((f4Q 9 : ℚ) : ℚ_[11]) := by ring
    rw [heq]
    exact lt_of_le_of_lt (IsUltrametricDist.norm_add_le_max _ _) (max_lt hdiff h9)
  exact norm_v_lt_one_of_norm_f_lt_one h hfu

noncomputable def diskAff4_11 (u v : ℚ) (_h : v ^ 2 = f4Q u) : T4Disk11 :=
  if ‖(u : ℚ_[11])‖ < 1 then
    if ‖(v : ℚ_[11]) - 64‖ < 1 then T4Disk11.zeroPos else T4Disk11.zeroNeg
  else if ‖(u : ℚ_[11]) - 9‖ < 1 then T4Disk11.weierstrass9
  else T4Disk11.inf

theorem diskAff4_11_ne_inf {u v : ℚ} (h : v ^ 2 = f4Q u)
    (hu : ‖(u : ℚ_[11])‖ < 1 ∨ ‖(u : ℚ_[11]) - 9‖ < 1) :
    diskAff4_11 u v h ≠ T4Disk11.inf := by
  unfold diskAff4_11
  rcases hu with h0 | h9
  · rw [ite_eq_left h0]; split_ifs <;> decide
  · by_cases h0 : ‖(u : ℚ_[11])‖ < 1
    · rw [ite_eq_left h0]; split_ifs <;> decide
    · rw [ite_eq_right h0, ite_eq_left h9]; decide

theorem diskAff4_11_eq_zeroPos_implies {u v : ℚ} (h : v ^ 2 = f4Q u)
    (hd : diskAff4_11 u v h = T4Disk11.zeroPos) :
    ‖(u : ℚ_[11])‖ < 1 ∧ ‖(v : ℚ_[11]) - 64‖ < 1 := by
  unfold diskAff4_11 at hd
  by_cases hu : ‖(u : ℚ_[11])‖ < 1
  · rw [ite_eq_left hu] at hd
    by_cases hv : ‖(v : ℚ_[11]) - 64‖ < 1
    · exact ⟨hu, hv⟩
    · rw [ite_eq_right hv] at hd; cases hd
  · rw [ite_eq_right hu] at hd; split_ifs at hd

theorem diskAff4_11_eq_zeroNeg_implies {u v : ℚ} (h : v ^ 2 = f4Q u)
    (hd : diskAff4_11 u v h = T4Disk11.zeroNeg) :
    ‖(u : ℚ_[11])‖ < 1 ∧ ‖(v : ℚ_[11]) + 64‖ < 1 := by
  unfold diskAff4_11 at hd
  by_cases hu : ‖(u : ℚ_[11])‖ < 1
  · rw [ite_eq_left hu] at hd
    by_cases hv : ‖(v : ℚ_[11]) - 64‖ < 1
    · rw [ite_eq_left hv] at hd; cases hd
    · exact ⟨hu, (t4_p11_disk_dichotomy h hu).1.resolve_left hv⟩
  · rw [ite_eq_right hu] at hd; split_ifs at hd

theorem diskAff4_11_eq_W_implies {u v : ℚ} (h : v ^ 2 = f4Q u)
    (hd : diskAff4_11 u v h = T4Disk11.weierstrass9) :
    ‖(u : ℚ_[11]) - 9‖ < 1 ∧ ‖(v : ℚ_[11])‖ < 1 := by
  unfold diskAff4_11 at hd
  by_cases hu : ‖(u : ℚ_[11])‖ < 1
  · rw [ite_eq_left hu] at hd; split_ifs at hd
  · rw [ite_eq_right hu] at hd
    by_cases h9 : ‖(u : ℚ_[11]) - 9‖ < 1
    · exact ⟨h9, t4_p11_weierstrass_norm_v h h9⟩
    · rw [ite_eq_right h9] at hd; cases hd

theorem diskAff4_11_neg_v_of_zeroNeg {u v : ℚ} (h : v ^ 2 = f4Q u)
    (hd : diskAff4_11 u v h = T4Disk11.zeroNeg) :
    diskAff4_11 u (-v) (by simpa using h) = T4Disk11.zeroPos := by
  obtain ⟨hu, hvp⟩ := diskAff4_11_eq_zeroNeg_implies h hd
  unfold diskAff4_11
  rw [ite_eq_left hu, ite_eq_left (by simpa using (disk_involution_swap (p := 11) v 64).mp hvp)]

noncomputable def w_pos4_11 (u _v : ℚ) (_h : _v ^ 2 = f4Q u) : ℤ_[11] := uniformizerP 11 0 u
noncomputable def w_neg4_11 (u _v : ℚ) (_h : _v ^ 2 = f4Q u) : ℤ_[11] := uniformizerP 11 0 u
noncomputable def w_W4_11 (_u v : ℚ) (_h : v ^ 2 = f4Q _u) : ℤ_[11] := uniformizerP 11 0 v

theorem u_eq_zero_of_w_pos4_11_zero (u v : ℚ) (h : v ^ 2 = f4Q u)
    (hd : diskAff4_11 u v h = T4Disk11.zeroPos) (hw : w_pos4_11 u v h = 0) : u = 0 :=
  u_eq_zero_of_uniformizerP_zero (diskAff4_11_eq_zeroPos_implies h hd).1 hw

theorem u_eq_zero_of_w_neg4_11_zero (u v : ℚ) (h : v ^ 2 = f4Q u)
    (hd : diskAff4_11 u v h = T4Disk11.zeroNeg) (hw : w_neg4_11 u v h = 0) : u = 0 :=
  u_eq_zero_of_uniformizerP_zero (diskAff4_11_eq_zeroNeg_implies h hd).1 hw

theorem v_eq_zero_of_w_W4_11_zero (u v : ℚ) (h : v ^ 2 = f4Q u)
    (hd : diskAff4_11 u v h = T4Disk11.weierstrass9) (hw : w_W4_11 u v h = 0) : v = 0 :=
  u_eq_zero_of_uniformizerP_zero (diskAff4_11_eq_W_implies h hd).2 hw

noncomputable def a_pos4_11 : ℕ → ℤ_[11] := omegaPosG 11 (by decide) 4 0
noncomputable def b_pos4_11 : ℕ → ℤ_[11] := omegaPosG 11 (by decide) 4 2
noncomputable def a_neg4_11 : ℕ → ℤ_[11] := omegaNegG 11 (by decide) 4 0
noncomputable def b_neg4_11 : ℕ → ℤ_[11] := omegaNegG 11 (by decide) 4 2

theorem ha_pos4_11_0 : a_pos4_11 0 = 1 := omegaPosG_zero_zero 11 (by decide) 4
theorem hb_pos4_11_0 : b_pos4_11 0 = 0 := omegaPosG_pos_zero 11 (by decide) 4 (by decide)
theorem ha_neg4_11_0 : a_neg4_11 0 = -1 := omegaNegG_zero_zero 11 (by decide) 4
theorem hb_neg4_11_0 : b_neg4_11 0 = 0 := omegaNegG_pos_zero 11 (by decide) 4 (by decide)

/-- Verbatim copy of `Wall2T4T5ColemanCert.T4ColemanCertP11`. -/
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

/-- Minimal irreducible AG interface for `t = 4`, `p = 11`, `GRH = 0`.
20 of the 38 fields of `T4ColemanCertP11` are net-discharged unconditionally (26 removed, 6 replaced). -/
structure T4MinimalAGInterfaceP11 where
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
  mw_sieve_surviving : ∀ (u v : ℚ), v ^ 2 = f4Q u →
    ‖(u : ℚ_[11])‖ < 1 ∨ ‖(u : ℚ_[11]) - 9‖ < 1
  local_match_pos : ∀ (u v : ℚ) (h : v ^ 2 = f4Q u),
    diskAff4_11 u v h = T4Disk11.zeroPos →
    (64 : ℚ_[11]) * ((c₀ : ℚ_[11]) * L (ajAff u v h) 0 + (c₂ : ℚ_[11]) * L (ajAff u v h) 2) =
      (c₀ : ℚ_[11]) * tinyIntegral a_pos4_11 (w_pos4_11 u v h)
        + (c₂ : ℚ_[11]) * tinyIntegral b_pos4_11 (w_pos4_11 u v h)
  local_match_neg : ∀ (u v : ℚ) (h : v ^ 2 = f4Q u),
    diskAff4_11 u v h = T4Disk11.zeroNeg →
    (64 : ℚ_[11]) * ((c₀ : ℚ_[11]) * L (ajAff u v h) 0 + (c₂ : ℚ_[11]) * L (ajAff u v h) 2) =
      (c₀ : ℚ_[11]) * tinyIntegral a_neg4_11 (w_neg4_11 u v h)
        + (c₂ : ℚ_[11]) * tinyIntegral b_neg4_11 (w_neg4_11 u v h)
  cW : ℕ → ℤ_[11]
  hcW_0 : cW 0 = c₀ + c₂ * uW ^ 2
  local_match_W : ∀ (u v : ℚ) (h : v ^ 2 = f4Q u),
    diskAff4_11 u v h = T4Disk11.weierstrass9 →
    ((c₀ : ℚ_[11]) * L (ajAff u v h) 0 + (c₂ : ℚ_[11]) * L (ajAff u v h) 2) =
      tinyIntegral cW (w_W4_11 u v h)

attribute [instance] T4MinimalAGInterfaceP11.instAddCommGroup

noncomputable def T4MinimalAGInterfaceP11.toColemanCertP11
    (m : T4MinimalAGInterfaceP11) : T4ColemanCertP11 where
  J := m.J; D0 := m.D0; L := m.L; finite_index := m.finite_index
  c₀ := m.c₀; c₂ := m.c₂; hc₀_congr := m.hc₀_congr; hc₂_congr := m.hc₂_congr
  ann_D0 := m.ann_D0; uW := m.uW; huW_congr := m.huW_congr; ajAff := m.ajAff
  diskAff := diskAff4_11
  not_inf_of_affine := fun u v h => diskAff4_11_ne_inf h (m.mw_sieve_surviving u v h)
  F_pos := F_tiny (by norm_num) (fun k => m.c₀ * a_pos4_11 k + m.c₂ * b_pos4_11 k)
  R_pos := R_tiny (by norm_num) (fun k => m.c₀ * a_pos4_11 k + m.c₂ * b_pos4_11 k)
  hF_pos_0 := F_tiny_zero (by norm_num) _
  hF_pos_eq := fun w => by simp [F_tiny, ha_pos4_11_0, hb_pos4_11_0]
  hR_pos_dvd := R_tiny_dvd (by norm_num) _
  w_pos := w_pos4_11
  w_pos_zero_of_ann := by
    intro u v h hd hann
    apply F_tiny_eq_zero_of_tinyIntegral_eq_zero (by norm_num)
    rw [tinyIntegral_linear_comb (by norm_num) m.c₀ m.c₂ a_pos4_11 b_pos4_11,
      ← m.local_match_pos u v h hd, hann, mul_zero]
  u_eq_zero_of_w_pos_zero := u_eq_zero_of_w_pos4_11_zero
  F_neg := F_tiny (by norm_num) (fun k => m.c₀ * a_neg4_11 k + m.c₂ * b_neg4_11 k)
  R_neg := R_tiny (by norm_num) (fun k => m.c₀ * a_neg4_11 k + m.c₂ * b_neg4_11 k)
  hF_neg_0 := F_tiny_zero (by norm_num) _
  hF_neg_eq := fun w => by simp [F_tiny, ha_neg4_11_0, hb_neg4_11_0]
  hR_neg_dvd := R_tiny_dvd (by norm_num) _
  w_neg := w_neg4_11
  w_neg_zero_of_ann := by
    intro u v h hd hann
    apply F_tiny_eq_zero_of_tinyIntegral_eq_zero (by norm_num)
    rw [tinyIntegral_linear_comb (by norm_num) m.c₀ m.c₂ a_neg4_11 b_neg4_11,
      ← m.local_match_neg u v h hd, hann, mul_zero]
  u_eq_zero_of_w_neg_zero := u_eq_zero_of_w_neg4_11_zero
  F_W := F_tiny (by norm_num) m.cW
  R_W := R_tiny (by norm_num) m.cW
  hF_W_0 := F_tiny_zero (by norm_num) _
  hF_W_eq := fun w => by unfold F_tiny; rw [m.hcW_0]
  hR_W_dvd := R_tiny_dvd (by norm_num) _
  w_W := w_W4_11
  w_W_zero_of_ann := by
    intro u v h hd hann
    apply F_tiny_eq_zero_of_tinyIntegral_eq_zero (by norm_num)
    rw [← m.local_match_W u v h hd, hann]
  v_eq_zero_of_w_W_zero := v_eq_zero_of_w_W4_11_zero

theorem t4_p11_C4_affine_u_eq_zero_of_minimal_ag (m : T4MinimalAGInterfaceP11)
    (u v : ℚ) (h : v ^ 2 = f4Q u) : u = 0 := by
  let cert := m.toColemanCertP11
  let ω : (Fin 3 → ℚ_[11]) →ₗ[ℚ_[11]] ℚ_[11] :=
    { toFun := fun z => (cert.c₀ : ℚ_[11]) * z 0 + (cert.c₂ : ℚ_[11]) * z 2
      map_add' := fun z₁ z₂ => by simp; ring
      map_smul' := fun r z => by simp; ring }
  have hann := annihilates_all_of_finite_index cert.L 1 (fun _ => cert.D0)
    cert.finite_index ω (fun _ => cert.ann_D0) (cert.ajAff u v h)
  have hc₀_unit := unit_c0_4_11_of_congr cert.hc₀_congr
  have hW_unit := unit_wA_W11_of_congr cert.hc₀_congr cert.hc₂_congr cert.huW_congr
  match hd : cert.diskAff u v h with
  | T4Disk11.inf => exact absurd hd (cert.not_inf_of_affine u v h)
  | T4Disk11.zeroPos =>
    have hw0 := strassmann_unique_zero_at_zero cert.hF_pos_0 cert.hF_pos_eq hc₀_unit
      cert.hR_pos_dvd _ (cert.w_pos_zero_of_ann u v h hd hann)
    exact cert.u_eq_zero_of_w_pos_zero u v h hd hw0
  | T4Disk11.zeroNeg =>
    have hw0 := strassmann_unique_zero_at_zero cert.hF_neg_0 cert.hF_neg_eq (not_dvd_p_neg hc₀_unit)
      cert.hR_neg_dvd _ (cert.w_neg_zero_of_ann u v h hd hann)
    exact cert.u_eq_zero_of_w_neg_zero u v h hd hw0
  | T4Disk11.weierstrass9 =>
    have hw0 := strassmann_unique_zero_at_zero cert.hF_W_0 cert.hF_W_eq hW_unit
      cert.hR_W_dvd _ (cert.w_W_zero_of_ann u v h hd hann)
    have hv0 : v = 0 := cert.v_eq_zero_of_w_W_zero u v h hd hw0
    exact absurd (by rw [← h, hv0]; norm_num : f4Q u = 0) (f4Q_ne_zero u)

theorem t4_p11_no_pos_goormaghtigh_of_minimal_ag (m : T4MinimalAGInterfaceP11)
    {x y : ℕ} (hy : 0 < y) (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 8, y ^ i) : False :=
  no_t4_goormaghtigh_of_C4_affine (t4_p11_C4_affine_u_eq_zero_of_minimal_ag m) hy h

/-! ### Section 5: `t = 5` (`C_5`, genus 4, rank 2, `GRH = 0`, `p = 5`, prec `4`) -/

def f5Q (u : ℚ) : ℚ :=
  u ^ 9 + 4 * u ^ 8 + 16 * u ^ 7 + 64 * u ^ 6 + 256 * u ^ 5
    + 1024 * u ^ 4 + 4096 * u ^ 3 + 16384 * u ^ 2 + 65536 * u + 65536

def f5Mod (p : ℕ) (u : ZMod p) : ZMod p :=
  u ^ 9 + 4 * u ^ 8 + 16 * u ^ 7 + 64 * u ^ 6 + 256 * u ^ 5
    + 1024 * u ^ 4 + 4096 * u ^ 3 + 16384 * u ^ 2 + 65536 * u + 65536

theorem f5Q_eq_geomCurveQ (u : ℚ) : f5Q u = geomCurveQ 5 u := by
  unfold f5Q geomCurveQ
  simp only [show 2 * 5 - 2 = 8 by norm_num, show 2 * 5 - 1 = 9 by norm_num,
    Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, zero_add]
  ring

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
  have hC5 : (256 * (2 * (x : ℤ) + 1)) ^ 2 =
      (4 * (y : ℤ)) ^ 9 + 4 * (4 * (y : ℤ)) ^ 8 + 16 * (4 * (y : ℤ)) ^ 7 +
        64 * (4 * (y : ℤ)) ^ 6 + 256 * (4 * (y : ℤ)) ^ 5 + 1024 * (4 * (y : ℤ)) ^ 4 +
        4096 * (4 * (y : ℤ)) ^ 3 + 16384 * (4 * (y : ℤ)) ^ 2 +
        65536 * (4 * (y : ℤ)) + 65536 := by
    linear_combination 262144 * hz
  have hq := congrArg (fun z : ℤ => (z : ℚ)) hC5
  unfold f5Q; simpa using hq

theorem no_t5_goormaghtigh_of_C5_affine
    (hC5 : ∀ u v : ℚ, v ^ 2 = f5Q u → u = 0)
    {x y : ℕ} (hy : 0 < y)
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 10, y ^ i) : False := by
  have hu0 : ((4 * (y : ℤ) : ℤ) : ℚ) = 0 := hC5 _ _ (t5_goormaghtigh_to_C5_Q h)
  have hy0 : (y : ℚ) = 0 := by
    have : (4 : ℚ) * (y : ℚ) = 0 := by simpa using hu0
    linarith
  exact (Nat.cast_ne_zero.mpr (Nat.ne_of_gt hy)) hy0

theorem t5_u_mod5_cases :
    ∀ u v : ZMod 5, v ^ 2 = f5Mod 5 u → u = 0 ∨ u = 3 := by decide

theorem t5_reduction_u_mod5 {u v : ℚ} (h : v ^ 2 = f5Q u) (hu : ‖(u : ℚ_[5])‖ ≤ 1) :
    ‖(u : ℚ_[5])‖ < 1 ∨ ‖(u : ℚ_[5]) - 3‖ < 1 := by
  have hf_le : ‖((f5Q u : ℚ) : ℚ_[5])‖ ≤ 1 := by
    rw [f5Q_eq_geomCurveQ]; exact norm_geomCurveQ_le_one (p := 5) 5 hu
  have hv_le : ‖(v : ℚ_[5])‖ ≤ 1 := norm_v_le_one_of_norm_f_le_one h hf_le
  let uz : ℤ_[5] := ⟨(u : ℚ_[5]), hu⟩
  let vz : ℤ_[5] := ⟨(v : ℚ_[5]), hv_le⟩
  have hzv : vz ^ 2 = uz ^ 9 + 4 * uz ^ 8 + 16 * uz ^ 7 + 64 * uz ^ 6 + 256 * uz ^ 5
      + 1024 * uz ^ 4 + 4096 * uz ^ 3 + 16384 * uz ^ 2 + 65536 * uz + 65536 := by
    apply Subtype.ext
    change (v : ℚ_[5]) ^ 2 = _
    have hq := congrArg (fun q : ℚ => (q : ℚ_[5])) h
    unfold f5Q at hq; push_cast at hq ⊢; exact hq
  have hm : (PadicInt.toZMod vz) ^ 2 = f5Mod 5 (PadicInt.toZMod uz) := by
    have := congrArg (PadicInt.toZMod (p := 5)) hzv
    unfold f5Mod; simpa [map_ofNat] using this
  rcases t5_u_mod5_cases _ _ hm with h0 | h3
  · left
    have := (norm_sub_lt_one_iff_toZMod_eq (p := 5) (x := uz) (r := 0)).mpr (by simpa using h0)
    simpa [uz] using this
  · right
    have := (norm_sub_lt_one_iff_toZMod_eq (p := 5) (x := uz) (r := 3)).mpr (by simpa using h3)
    simpa [uz] using this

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

def t5_wA_approx : Fin 4 → ℤ := ![t5_wA0, t5_wA1, t5_wA2, t5_wA3]
def t5_wB_approx : Fin 4 → ℤ := ![t5_wB0, t5_wB1, t5_wB2, t5_wB3]
noncomputable def t5_wA_witness : Fin 4 → ℤ_[5] := fun j => (t5_wA_approx j : ℤ_[5])
noncomputable def t5_wB_witness : Fin 4 → ℤ_[5] := fun j => (t5_wB_approx j : ℤ_[5])

theorem t5_minor_v5_eq_2 :
    (5 : ℤ) ^ 2 ∣ (t5_L0_0 * t5_L1_1 - t5_L0_1 * t5_L1_0) ∧
    ¬ ((5 : ℤ) ^ 3 ∣ (t5_L0_0 * t5_L1_1 - t5_L0_1 * t5_L1_0)) := by
  unfold t5_L0_0 t5_L0_1 t5_L1_0 t5_L1_1; norm_num

theorem ortho_t5_mod_5p4 :
    (5 : ℤ) ^ 4 ∣ t5_wA0 * t5_L0_0 + t5_wA1 * t5_L0_1 + t5_wA2 * t5_L0_2 + t5_wA3 * t5_L0_3 ∧
    (5 : ℤ) ^ 4 ∣ t5_wA0 * t5_L1_0 + t5_wA1 * t5_L1_1 + t5_wA2 * t5_L1_2 + t5_wA3 * t5_L1_3 ∧
    (5 : ℤ) ^ 4 ∣ t5_wB0 * t5_L0_0 + t5_wB1 * t5_L0_1 + t5_wB2 * t5_L0_2 + t5_wB3 * t5_L0_3 ∧
    (5 : ℤ) ^ 4 ∣ t5_wB0 * t5_L1_0 + t5_wB1 * t5_L1_1 + t5_wB2 * t5_L1_2 + t5_wB3 * t5_L1_3 := by
  unfold t5_wA0 t5_wA1 t5_wA2 t5_wA3 t5_wB0 t5_wB1 t5_wB2 t5_wB3
    t5_L0_0 t5_L0_1 t5_L0_2 t5_L0_3 t5_L1_0 t5_L1_1 t5_L1_2 t5_L1_3
  norm_num

theorem unit_wA0_5_int : ¬ ((5 : ℤ) ∣ t5_wA0) := by unfold t5_wA0; norm_num
theorem unit_wB3_5_int : ¬ ((5 : ℤ) ∣ t5_wB3) := by unfold t5_wB3; norm_num
theorem hwA0_5_witness_unit : ¬ ((5 : ℤ_[5]) ∣ t5_wA_witness 0) :=
  not_dvd_p_of_int_not_dvd unit_wA0_5_int
theorem hwB3_5_witness_unit : ¬ ((5 : ℤ_[5]) ∣ t5_wB_witness 3) :=
  not_dvd_p_of_int_not_dvd unit_wB3_5_int
theorem unit_wA0_5_of_congr {c : ℤ_[5]} (hc : (5 : ℤ_[5]) ∣ c - (t5_wA0 : ℤ_[5])) :
    ¬ ((5 : ℤ_[5]) ∣ c) := not_dvd_p_of_congr_int hc unit_wA0_5_int

def t5_a0_disk3 : ℤ := 1
def t5_b0_disk3 : ℤ := 2 + 4 * 5 ^ 2
def t5_dA_disk3 : ℤ := 1 + 5 + 3 * 5 ^ 2
def t5_dB_disk3 : ℤ := 4 + 2 * 5 + 2 * 5 ^ 2 + 2 * 5 ^ 3

theorem t5_det_disk3_int :
    ¬ ((5 : ℤ) ∣ t5_a0_disk3 * t5_dB_disk3 - t5_b0_disk3 * t5_dA_disk3) := by
  unfold t5_a0_disk3 t5_b0_disk3 t5_dA_disk3 t5_dB_disk3; norm_num

theorem t5_det_disk3_v5_eq_1 :
    (5 : ℤ) ∣ (5 * t5_a0_disk3 * t5_dB_disk3 - 5 * t5_b0_disk3 * t5_dA_disk3) ∧
    ¬ ((5 : ℤ) ^ 2 ∣ (5 * t5_a0_disk3 * t5_dB_disk3 - 5 * t5_b0_disk3 * t5_dA_disk3)) := by
  unfold t5_a0_disk3 t5_b0_disk3 t5_dA_disk3 t5_dB_disk3; norm_num

theorem t5_det_disk3_of_congr {a₀ b₀ dA dB : ℤ_[5]}
    (ha : (5 : ℤ_[5]) ∣ a₀ - (t5_a0_disk3 : ℤ_[5]))
    (hb : (5 : ℤ_[5]) ∣ b₀ - (t5_b0_disk3 : ℤ_[5]))
    (hdA : (5 : ℤ_[5]) ∣ dA - (t5_dA_disk3 : ℤ_[5]))
    (hdB : (5 : ℤ_[5]) ∣ dB - (t5_dB_disk3 : ℤ_[5])) :
    ¬ ((5 : ℤ_[5]) ∣ a₀ * dB - b₀ * dA) :=
  not_dvd_p_det_of_congr ha hb hdA hdB t5_det_disk3_int

inductive T5Disk5 | inf | zeroPos | zeroNeg | threePos | threeNeg deriving DecidableEq

theorem t5_p5_disk0_dichotomy {u v : ℚ} (h : v ^ 2 = f5Q u) (hu : ‖(u : ℚ_[5])‖ < 1) :
    (‖(v : ℚ_[5]) - 256‖ < 1 ∨ ‖(v : ℚ_[5]) + 256‖ < 1) ∧
    ¬ (‖(v : ℚ_[5]) - 256‖ < 1 ∧ ‖(v : ℚ_[5]) + 256‖ < 1) := by
  have hf : ‖((f5Q u : ℚ) : ℚ_[5]) - ((256 : ℤ) : ℚ_[5]) ^ 2‖ < 1 := by
    rw [f5Q_eq_geomCurveQ]
    have h4 : ((256 : ℤ) : ℚ_[5]) ^ 2 = (4 : ℚ_[5]) ^ (2 * 5 - 2) := by norm_num
    rw [h4]
    exact norm_geomCurveQ_sub_const_lt_one (p := 5) 5 hu
  exact disk_dichotomy_of_norm_sub_sq_lt_one h hf (by norm_num)

theorem t5_p5_disk3_dichotomy {u v : ℚ} (h : v ^ 2 = f5Q u) (hu : ‖(u : ℚ_[5]) - 3‖ < 1) :
    (‖(v : ℚ_[5]) - 2‖ < 1 ∨ ‖(v : ℚ_[5]) + 2‖ < 1) ∧
    ¬ (‖(v : ℚ_[5]) - 2‖ < 1 ∧ ‖(v : ℚ_[5]) + 2‖ < 1) := by
  have hdiff : ‖((f5Q u : ℚ) : ℚ_[5]) - ((f5Q 3 : ℚ) : ℚ_[5])‖ < 1 := by
    rw [f5Q_eq_geomCurveQ u, f5Q_eq_geomCurveQ 3]
    exact norm_geomCurveQ_sub_lt_one (p := 5) 5 (by simpa using hu)
      (by simpa using norm_nat_cast_le_one (p := 5) 3)
  have hf3 : ‖((f5Q 3 : ℚ) : ℚ_[5]) - ((2 : ℤ) : ℚ_[5]) ^ 2‖ < 1 := by
    have hnum : f5Q 3 - 4 = ((f5Q 3 - 4).num : ℚ) := by
      have hden : (f5Q 3 - 4).den = 1 := by unfold f5Q; norm_num
      have := (Rat.num_div_den (f5Q 3 - 4)).symm
      rw [hden, Nat.cast_one, div_one] at this; exact this
    have heq : ((f5Q 3 : ℚ) : ℚ_[5]) - ((2 : ℤ) : ℚ_[5]) ^ 2 =
        ((((f5Q 3 - 4).num : ℤ) : ℤ_[5]) : ℚ_[5]) := by
      have : ((f5Q 3 : ℚ) : ℚ_[5]) - ((2 : ℤ) : ℚ_[5]) ^ 2 = ((f5Q 3 - 4 : ℚ) : ℚ_[5]) := by
        push_cast; ring
      rw [this, hnum]; push_cast; rfl
    rw [heq, ← PadicInt.norm_def, PadicInt.norm_int_lt_one_iff_dvd]
    unfold f5Q; norm_num
  have htot : ‖((f5Q u : ℚ) : ℚ_[5]) - ((2 : ℤ) : ℚ_[5]) ^ 2‖ < 1 := by
    have heq : ((f5Q u : ℚ) : ℚ_[5]) - ((2 : ℤ) : ℚ_[5]) ^ 2 =
        (((f5Q u : ℚ) : ℚ_[5]) - ((f5Q 3 : ℚ) : ℚ_[5])) +
        (((f5Q 3 : ℚ) : ℚ_[5]) - ((2 : ℤ) : ℚ_[5]) ^ 2) := by ring
    rw [heq]
    exact lt_of_le_of_lt (IsUltrametricDist.norm_add_le_max _ _) (max_lt hdiff hf3)
  exact disk_dichotomy_of_norm_sub_sq_lt_one (v0 := 2) h htot (by norm_num)

noncomputable def diskAff5_5 (u v : ℚ) (_h : v ^ 2 = f5Q u) : T5Disk5 :=
  if ‖(u : ℚ_[5])‖ < 1 then
    if ‖(v : ℚ_[5]) - 256‖ < 1 then T5Disk5.zeroPos else T5Disk5.zeroNeg
  else if ‖(u : ℚ_[5]) - 3‖ < 1 then
    if ‖(v : ℚ_[5]) - 2‖ < 1 then T5Disk5.threePos else T5Disk5.threeNeg
  else T5Disk5.inf

theorem diskAff5_5_ne_inf_of_norm_le_one {u v : ℚ} (h : v ^ 2 = f5Q u)
    (hu : ‖(u : ℚ_[5])‖ ≤ 1) : diskAff5_5 u v h ≠ T5Disk5.inf := by
  unfold diskAff5_5
  rcases t5_reduction_u_mod5 h hu with h0 | h3
  · rw [ite_eq_left h0]; split_ifs <;> decide
  · by_cases h0 : ‖(u : ℚ_[5])‖ < 1
    · rw [ite_eq_left h0]; split_ifs <;> decide
    · rw [ite_eq_right h0, ite_eq_left h3]; split_ifs <;> decide

theorem diskAff5_5_eq_zeroPos_implies {u v : ℚ} (h : v ^ 2 = f5Q u)
    (hd : diskAff5_5 u v h = T5Disk5.zeroPos) :
    ‖(u : ℚ_[5])‖ < 1 ∧ ‖(v : ℚ_[5]) - 256‖ < 1 := by
  unfold diskAff5_5 at hd
  by_cases hu : ‖(u : ℚ_[5])‖ < 1
  · rw [ite_eq_left hu] at hd
    by_cases hv : ‖(v : ℚ_[5]) - 256‖ < 1
    · exact ⟨hu, hv⟩
    · rw [ite_eq_right hv] at hd; cases hd
  · rw [ite_eq_right hu] at hd; split_ifs at hd

theorem diskAff5_5_eq_zeroNeg_implies {u v : ℚ} (h : v ^ 2 = f5Q u)
    (hd : diskAff5_5 u v h = T5Disk5.zeroNeg) :
    ‖(u : ℚ_[5])‖ < 1 ∧ ‖(v : ℚ_[5]) + 256‖ < 1 := by
  unfold diskAff5_5 at hd
  by_cases hu : ‖(u : ℚ_[5])‖ < 1
  · rw [ite_eq_left hu] at hd
    by_cases hv : ‖(v : ℚ_[5]) - 256‖ < 1
    · rw [ite_eq_left hv] at hd; cases hd
    · exact ⟨hu, (t5_p5_disk0_dichotomy h hu).1.resolve_left hv⟩
  · rw [ite_eq_right hu] at hd; split_ifs at hd

theorem diskAff5_5_neg_v_of_zeroNeg {u v : ℚ} (h : v ^ 2 = f5Q u)
    (hd : diskAff5_5 u v h = T5Disk5.zeroNeg) :
    diskAff5_5 u (-v) (by simpa using h) = T5Disk5.zeroPos := by
  obtain ⟨hu, hvp⟩ := diskAff5_5_eq_zeroNeg_implies h hd
  unfold diskAff5_5
  rw [ite_eq_left hu, ite_eq_left (by simpa using (disk_involution_swap (p := 5) v 256).mp hvp)]

noncomputable def w_pos5 (u _v : ℚ) (_h : _v ^ 2 = f5Q u) : ℤ_[5] := uniformizerP 5 0 u
noncomputable def w_neg5 (u _v : ℚ) (_h : _v ^ 2 = f5Q u) : ℤ_[5] := uniformizerP 5 0 u
noncomputable def w_35 (u _v : ℚ) (_h : _v ^ 2 = f5Q u) : ℤ_[5] := uniformizerP 5 3 u

theorem u_eq_zero_of_w_pos5_zero (u v : ℚ) (h : v ^ 2 = f5Q u)
    (hd : diskAff5_5 u v h = T5Disk5.zeroPos) (hw : w_pos5 u v h = 0) : u = 0 :=
  u_eq_zero_of_uniformizerP_zero (diskAff5_5_eq_zeroPos_implies h hd).1 hw

theorem u_eq_zero_of_w_neg5_zero (u v : ℚ) (h : v ^ 2 = f5Q u)
    (hd : diskAff5_5 u v h = T5Disk5.zeroNeg) (hw : w_neg5 u v h = 0) : u = 0 :=
  u_eq_zero_of_uniformizerP_zero (diskAff5_5_eq_zeroNeg_implies h hd).1 hw

noncomputable def omega5_pos (i : Fin 4) : ℕ → ℤ_[5] := omegaPosG 5 (by decide) 5 i.val
noncomputable def omega5_neg (i : Fin 4) : ℕ → ℤ_[5] := omegaNegG 5 (by decide) 5 i.val

theorem omega5_pos_eval_zero (w : Fin 4 → ℤ_[5]) :
    ∑ i : Fin 4, w i * omega5_pos i 0 = w 0 := by
  simp only [Fin.sum_univ_four, omega5_pos, Fin.val_zero, Fin.val_one, Fin.val_two]
  rw [omegaPosG_zero_zero 5 (by decide) 5,
    omegaPosG_pos_zero 5 (by decide) 5 (by decide),
    omegaPosG_pos_zero 5 (by decide) 5 (by decide),
    omegaPosG_pos_zero 5 (by decide) 5 (by decide)]
  ring

theorem omega5_neg_eval_zero (w : Fin 4 → ℤ_[5]) :
    ∑ i : Fin 4, w i * omega5_neg i 0 = -w 0 := by
  simp only [Fin.sum_univ_four, omega5_neg, Fin.val_zero, Fin.val_one, Fin.val_two]
  rw [omegaNegG_zero_zero 5 (by decide) 5,
    omegaNegG_pos_zero 5 (by decide) 5 (by decide),
    omegaNegG_pos_zero 5 (by decide) 5 (by decide),
    omegaNegG_pos_zero 5 (by decide) 5 (by decide)]
  ring

/-- Verbatim copy of `Wall2T4T5ColemanCert.T5ColemanCertP5` (using our `T5Disk5`). -/
structure T5ColemanCertP5 where
  J : Type*
  [instAddCommGroup : AddCommGroup J]
  D0 : J
  D1 : J
  L : J →+ (Fin 4 → ℚ_[5])
  finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 2 → ℤ),
    n ≠ 0 ∧ n • x = ∑ i, c i • (Fin.cases D0 (fun _ => D1) i)
  wA : Fin 4 → ℤ_[5]
  wB : Fin 4 → ℤ_[5]
  hwA0_congr : (5 : ℤ_[5]) ∣ wA 0 - (t5_wA0 : ℤ_[5])
  annA_D0 : ∑ i : Fin 4, (wA i : ℚ_[5]) * L D0 i = 0
  annA_D1 : ∑ i : Fin 4, (wA i : ℚ_[5]) * L D1 i = 0
  annB_D0 : ∑ i : Fin 4, (wB i : ℚ_[5]) * L D0 i = 0
  annB_D1 : ∑ i : Fin 4, (wB i : ℚ_[5]) * L D1 i = 0
  ajAff : (u v : ℚ) → v ^ 2 = f5Q u → J
  diskAff : (u v : ℚ) → v ^ 2 = f5Q u → T5Disk5
  not_inf_of_affine : ∀ (u v : ℚ) (h : v ^ 2 = f5Q u), diskAff u v h ≠ T5Disk5.inf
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

/-- Minimal irreducible AG interface for `t = 5`, `p = 5`, `GRH = 0` (genus 4, rank 2).
16 of the 54 fields of `T5ColemanCertP5` are net-discharged unconditionally (19 removed, 3 replaced:
all disk assignment, `𝔽_5` reduction, uniformizers, and `(0, ±256)` binomial power-series Strassmann fields). -/
structure T5MinimalAGInterfaceP5 where
  J : Type*
  [instAddCommGroup : AddCommGroup J]
  D0 : J
  D1 : J
  L : J →+ (Fin 4 → ℚ_[5])
  finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 2 → ℤ),
    n ≠ 0 ∧ n • x = ∑ i, c i • (Fin.cases D0 (fun _ => D1) i)
  wA : Fin 4 → ℤ_[5]
  wB : Fin 4 → ℤ_[5]
  hwA0_congr : (5 : ℤ_[5]) ∣ wA 0 - (t5_wA0 : ℤ_[5])
  annA_D0 : ∑ i : Fin 4, (wA i : ℚ_[5]) * L D0 i = 0
  annA_D1 : ∑ i : Fin 4, (wA i : ℚ_[5]) * L D1 i = 0
  annB_D0 : ∑ i : Fin 4, (wB i : ℚ_[5]) * L D0 i = 0
  annB_D1 : ∑ i : Fin 4, (wB i : ℚ_[5]) * L D1 i = 0
  ajAff : (u v : ℚ) → v ^ 2 = f5Q u → J
  /-- Since `C_5(𝔽_5)` only has `u = 0, 3`, ruling out `disk(∞)` suffices unconditionally! -/
  mw_sieve_not_inf : ∀ (u v : ℚ), v ^ 2 = f5Q u → ‖(u : ℚ_[5])‖ ≤ 1
  local_match_pos : ∀ (u v : ℚ) (h : v ^ 2 = f5Q u),
    diskAff5_5 u v h = T5Disk5.zeroPos →
    (256 : ℚ_[5]) * (∑ i : Fin 4, (wA i : ℚ_[5]) * L (ajAff u v h) i) =
      ∑ i : Fin 4, (wA i : ℚ_[5]) * tinyIntegral (omega5_pos i) (w_pos5 u v h)
  local_match_neg : ∀ (u v : ℚ) (h : v ^ 2 = f5Q u),
    diskAff5_5 u v h = T5Disk5.zeroNeg →
    (256 : ℚ_[5]) * (∑ i : Fin 4, (wA i : ℚ_[5]) * L (ajAff u v h) i) =
      ∑ i : Fin 4, (wA i : ℚ_[5]) * tinyIntegral (omega5_neg i) (w_neg5 u v h)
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
  w_3p_zero_of_ann : ∀ (u v : ℚ) (h : v ^ 2 = f5Q u),
    diskAff5_5 u v h = T5Disk5.threePos →
    (∑ i : Fin 4, (wA i : ℚ_[5]) * L (ajAff u v h) i = 0) →
    (∑ i : Fin 4, (wB i : ℚ_[5]) * L (ajAff u v h) i = 0) →
    FA_3p (w_35 u v h) = 0 ∧ FB_3p (w_35 u v h) = 0
  w_3n_zero_of_ann : ∀ (u v : ℚ) (h : v ^ 2 = f5Q u),
    diskAff5_5 u v h = T5Disk5.threeNeg →
    (∑ i : Fin 4, (wA i : ℚ_[5]) * L (ajAff u v h) i = 0) →
    (∑ i : Fin 4, (wB i : ℚ_[5]) * L (ajAff u v h) i = 0) →
    FA_3n (w_35 u v h) = 0 ∧ FB_3n (w_35 u v h) = 0

attribute [instance] T5MinimalAGInterfaceP5.instAddCommGroup

noncomputable def T5MinimalAGInterfaceP5.toColemanCertP5
    (m : T5MinimalAGInterfaceP5) : T5ColemanCertP5 where
  J := m.J; D0 := m.D0; D1 := m.D1; L := m.L; finite_index := m.finite_index
  wA := m.wA; wB := m.wB; hwA0_congr := m.hwA0_congr
  annA_D0 := m.annA_D0; annA_D1 := m.annA_D1; annB_D0 := m.annB_D0; annB_D1 := m.annB_D1
  ajAff := m.ajAff
  diskAff := diskAff5_5
  not_inf_of_affine := fun u v h => diskAff5_5_ne_inf_of_norm_le_one h (m.mw_sieve_not_inf u v h)
  F_pos := F_tiny (by norm_num) (fun k => ∑ i : Fin 4, m.wA i * omega5_pos i k)
  R_pos := R_tiny (by norm_num) (fun k => ∑ i : Fin 4, m.wA i * omega5_pos i k)
  hF_pos_0 := F_tiny_zero (by norm_num) _
  hF_pos_eq := fun w => by simp [F_tiny, omega5_pos_eval_zero]
  hR_pos_dvd := R_tiny_dvd (by norm_num) _
  w_pos := w_pos5
  w_pos_zero_of_ann := by
    intro u v h hd hA
    apply F_tiny_eq_zero_of_tinyIntegral_eq_zero (by norm_num)
    rw [tinyIntegral_finset_sum (by norm_num) Finset.univ m.wA omega5_pos,
      ← m.local_match_pos u v h hd, hA, mul_zero]
  u_eq_zero_of_w_pos_zero := u_eq_zero_of_w_pos5_zero
  F_neg := F_tiny (by norm_num) (fun k => ∑ i : Fin 4, m.wA i * omega5_neg i k)
  R_neg := R_tiny (by norm_num) (fun k => ∑ i : Fin 4, m.wA i * omega5_neg i k)
  hF_neg_0 := F_tiny_zero (by norm_num) _
  hF_neg_eq := fun w => by simp [F_tiny, omega5_neg_eval_zero]
  hR_neg_dvd := R_tiny_dvd (by norm_num) _
  w_neg := w_neg5
  w_neg_zero_of_ann := by
    intro u v h hd hA
    apply F_tiny_eq_zero_of_tinyIntegral_eq_zero (by norm_num)
    rw [tinyIntegral_finset_sum (by norm_num) Finset.univ m.wA omega5_neg,
      ← m.local_match_neg u v h hd, hA, mul_zero]
  u_eq_zero_of_w_neg_zero := u_eq_zero_of_w_neg5_zero
  a0_3 := m.a0_3; b0_3 := m.b0_3; dA_3 := m.dA_3; dB_3 := m.dB_3
  ha0_congr := m.ha0_congr; hb0_congr := m.hb0_congr
  hdA_congr := m.hdA_congr; hdB_congr := m.hdB_congr
  FA_3p := m.FA_3p; FB_3p := m.FB_3p; RA_3p := m.RA_3p; RB_3p := m.RB_3p
  hFA_3p := m.hFA_3p; hFB_3p := m.hFB_3p
  FA_3n := m.FA_3n; FB_3n := m.FB_3n; RA_3n := m.RA_3n; RB_3n := m.RB_3n
  hFA_3n := m.hFA_3n; hFB_3n := m.hFB_3n
  w_3 := w_35
  w_3p_zero_of_ann := m.w_3p_zero_of_ann
  w_3n_zero_of_ann := m.w_3n_zero_of_ann

theorem t5_p5_C5_affine_u_eq_zero_of_minimal_ag (m : T5MinimalAGInterfaceP5)
    (u v : ℚ) (h : v ^ 2 = f5Q u) : u = 0 := by
  let cert := m.toColemanCertP5
  let ωA : (Fin 4 → ℚ_[5]) →ₗ[ℚ_[5]] ℚ_[5] :=
    { toFun := fun z => ∑ i : Fin 4, (cert.wA i : ℚ_[5]) * z i
      map_add' := fun z₁ z₂ => by simp [mul_add, Finset.sum_add_distrib]
      map_smul' := fun r z => by
        simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
        exact Finset.sum_congr rfl fun i _ => by ring }
  let ωB : (Fin 4 → ℚ_[5]) →ₗ[ℚ_[5]] ℚ_[5] :=
    { toFun := fun z => ∑ i : Fin 4, (cert.wB i : ℚ_[5]) * z i
      map_add' := fun z₁ z₂ => by simp [mul_add, Finset.sum_add_distrib]
      map_smul' := fun r z => by
        simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
        exact Finset.sum_congr rfl fun i _ => by ring }
  let D : Fin 2 → cert.J := Fin.cases cert.D0 (fun _ => cert.D1)
  have hA := annihilates_all_of_finite_index cert.L 2 D cert.finite_index ωA
    (fun i => by fin_cases i; exact cert.annA_D0; exact cert.annA_D1) (cert.ajAff u v h)
  have hB := annihilates_all_of_finite_index cert.L 2 D cert.finite_index ωB
    (fun i => by fin_cases i; exact cert.annB_D0; exact cert.annB_D1) (cert.ajAff u v h)
  have hwA0_unit := unit_wA0_5_of_congr cert.hwA0_congr
  have hdet_unit := t5_det_disk3_of_congr cert.ha0_congr cert.hb0_congr cert.hdA_congr cert.hdB_congr
  match hd : cert.diskAff u v h with
  | T5Disk5.inf => exact absurd hd (cert.not_inf_of_affine u v h)
  | T5Disk5.zeroPos =>
    have hw0 := strassmann_unique_zero_at_zero cert.hF_pos_0 cert.hF_pos_eq hwA0_unit
      cert.hR_pos_dvd _ (cert.w_pos_zero_of_ann u v h hd hA)
    exact cert.u_eq_zero_of_w_pos_zero u v h hd hw0
  | T5Disk5.zeroNeg =>
    have hw0 := strassmann_unique_zero_at_zero cert.hF_neg_0 cert.hF_neg_eq (not_dvd_p_neg hwA0_unit)
      cert.hR_neg_dvd _ (cert.w_neg_zero_of_ann u v h hd hA)
    exact cert.u_eq_zero_of_w_neg_zero u v h hd hw0
  | T5Disk5.threePos =>
    exact absurd (cert.w_3p_zero_of_ann u v h hd hA hB)
      (strassmann_two_diff_no_common_zero cert.hFA_3p cert.hFB_3p hdet_unit _)
  | T5Disk5.threeNeg =>
    exact absurd (cert.w_3n_zero_of_ann u v h hd hA hB)
      (strassmann_involution_symmetric cert.hFA_3n cert.hFB_3n hdet_unit _)

theorem t5_p5_no_pos_goormaghtigh_of_minimal_ag (m : T5MinimalAGInterfaceP5)
    {x y : ℕ} (hy : 0 < y) (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 10, y ^ i) : False :=
  no_t5_goormaghtigh_of_C5_affine (t5_p5_C5_affine_u_eq_zero_of_minimal_ag m) hy h

/-! ### Section 6: `t = 6` (`C_6`, genus 5, rank 3, `GRH = 0`, `p = 5`, prec `10`) -/

def f6Q (u : ℚ) : ℚ :=
  1048576 + 1048576 * u + 262144 * u ^ 2 + 65536 * u ^ 3 + 16384 * u ^ 4 + 4096 * u ^ 5
    + 1024 * u ^ 6 + 256 * u ^ 7 + 64 * u ^ 8 + 16 * u ^ 9 + 4 * u ^ 10 + u ^ 11

def f6Mod (p : ℕ) (u : ZMod p) : ZMod p :=
  1048576 + 1048576 * u + 262144 * u ^ 2 + 65536 * u ^ 3 + 16384 * u ^ 4 + 4096 * u ^ 5
    + 1024 * u ^ 6 + 256 * u ^ 7 + 64 * u ^ 8 + 16 * u ^ 9 + 4 * u ^ 10 + u ^ 11

theorem f6Q_eq_geomCurveQ (u : ℚ) : f6Q u = geomCurveQ 6 u := by
  unfold f6Q geomCurveQ
  simp only [show 2 * 6 - 2 = 10 by norm_num, show 2 * 6 - 1 = 11 by norm_num,
    Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, zero_add]
  ring

theorem t6_goormaghtigh_to_C6_Q {x y : ℕ}
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 12, y ^ i) :
    ((1024 * (2 * (x : ℤ) + 1) : ℤ) : ℚ) ^ 2 = f6Q ((4 * (y : ℤ) : ℤ) : ℚ) := by
  have hz : (x : ℤ) ^ 2 + (x : ℤ) + 1 = ∑ i ∈ Finset.range 12, (y : ℤ) ^ i := by exact_mod_cast h
  have hs : ∑ i ∈ Finset.range 12, (y : ℤ) ^ i =
      1 + y + y ^ 2 + y ^ 3 + y ^ 4 + y ^ 5 + y ^ 6 + y ^ 7 + y ^ 8 + y ^ 9 + y ^ 10 + y ^ 11 := by
    simp [Finset.sum_range_succ, add_assoc]
  rw [hs] at hz
  have hC6 : (1024 * (2 * (x : ℤ) + 1)) ^ 2 =
      1048576 + 1048576 * (4 * (y : ℤ)) + 262144 * (4 * (y : ℤ)) ^ 2 + 65536 * (4 * (y : ℤ)) ^ 3
        + 16384 * (4 * (y : ℤ)) ^ 4 + 4096 * (4 * (y : ℤ)) ^ 5 + 1024 * (4 * (y : ℤ)) ^ 6
        + 256 * (4 * (y : ℤ)) ^ 7 + 64 * (4 * (y : ℤ)) ^ 8 + 16 * (4 * (y : ℤ)) ^ 9
        + 4 * (4 * (y : ℤ)) ^ 10 + (4 * (y : ℤ)) ^ 11 := by
    linear_combination 4194304 * hz
  have hq := congrArg (fun z : ℤ => (z : ℚ)) hC6
  unfold f6Q; simpa using hq

theorem no_t6_goormaghtigh_of_C6_affine
    (hC6 : ∀ u v : ℚ, v ^ 2 = f6Q u → u = 0)
    {x y : ℕ} (hy : 0 < y)
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 12, y ^ i) : False := by
  have hu0 : ((4 * (y : ℤ) : ℤ) : ℚ) = 0 := hC6 _ _ (t6_goormaghtigh_to_C6_Q h)
  have hy0 : (y : ℚ) = 0 := by
    have : (4 : ℚ) * (y : ℚ) = 0 := by simpa using hu0
    linarith
  exact (Nat.cast_ne_zero.mpr (Nat.ne_of_gt hy)) hy0

theorem f6HomMod7_eq_zero :
    ∀ a b : ZMod 7,
      1048576 * a ^ 0 * b ^ 11 + 1048576 * a ^ 1 * b ^ 10 + 262144 * a ^ 2 * b ^ 9
        + 65536 * a ^ 3 * b ^ 8 + 16384 * a ^ 4 * b ^ 7 + 4096 * a ^ 5 * b ^ 6
        + 1024 * a ^ 6 * b ^ 5 + 256 * a ^ 7 * b ^ 4 + 64 * a ^ 8 * b ^ 3
        + 16 * a ^ 9 * b ^ 2 + 4 * a ^ 10 * b ^ 1 + 1 * a ^ 11 * b ^ 0 = 0 →
      a = 0 ∧ b = 0 := by decide

theorem f6Q_ne_zero (u : ℚ) : f6Q u ≠ 0 := by
  intro hu
  set a : ℤ := u.num
  set b : ℤ := (u.den : ℤ)
  have hbQ_ne : (b : ℚ) ≠ 0 := Int.cast_ne_zero.mpr (Int.natCast_ne_zero.mpr u.den_ne_zero)
  have hu_eq : u = (a : ℚ) / (b : ℚ) := (Rat.num_div_den u).symm
  have hhomQ :
      1048576 * (a : ℚ) ^ 0 * (b : ℚ) ^ 11 + 1048576 * (a : ℚ) ^ 1 * (b : ℚ) ^ 10
        + 262144 * (a : ℚ) ^ 2 * (b : ℚ) ^ 9 + 65536 * (a : ℚ) ^ 3 * (b : ℚ) ^ 8
        + 16384 * (a : ℚ) ^ 4 * (b : ℚ) ^ 7 + 4096 * (a : ℚ) ^ 5 * (b : ℚ) ^ 6
        + 1024 * (a : ℚ) ^ 6 * (b : ℚ) ^ 5 + 256 * (a : ℚ) ^ 7 * (b : ℚ) ^ 4
        + 64 * (a : ℚ) ^ 8 * (b : ℚ) ^ 3 + 16 * (a : ℚ) ^ 9 * (b : ℚ) ^ 2
        + 4 * (a : ℚ) ^ 10 * (b : ℚ) ^ 1 + 1 * (a : ℚ) ^ 11 * (b : ℚ) ^ 0 = 0 := by
    rw [hu_eq] at hu; unfold f6Q at hu; field_simp [hbQ_ne] at hu; linarith
  have hhomZ :
      1048576 * a ^ 0 * b ^ 11 + 1048576 * a ^ 1 * b ^ 10 + 262144 * a ^ 2 * b ^ 9
        + 65536 * a ^ 3 * b ^ 8 + 16384 * a ^ 4 * b ^ 7 + 4096 * a ^ 5 * b ^ 6
        + 1024 * a ^ 6 * b ^ 5 + 256 * a ^ 7 * b ^ 4 + 64 * a ^ 8 * b ^ 3
        + 16 * a ^ 9 * b ^ 2 + 4 * a ^ 10 * b ^ 1 + 1 * a ^ 11 * b ^ 0 = 0 := by
    exact_mod_cast hhomQ
  have hmod7 :
      1048576 * (a : ZMod 7) ^ 0 * (b : ZMod 7) ^ 11 + 1048576 * (a : ZMod 7) ^ 1 * (b : ZMod 7) ^ 10
        + 262144 * (a : ZMod 7) ^ 2 * (b : ZMod 7) ^ 9 + 65536 * (a : ZMod 7) ^ 3 * (b : ZMod 7) ^ 8
        + 16384 * (a : ZMod 7) ^ 4 * (b : ZMod 7) ^ 7 + 4096 * (a : ZMod 7) ^ 5 * (b : ZMod 7) ^ 6
        + 1024 * (a : ZMod 7) ^ 6 * (b : ZMod 7) ^ 5 + 256 * (a : ZMod 7) ^ 7 * (b : ZMod 7) ^ 4
        + 64 * (a : ZMod 7) ^ 8 * (b : ZMod 7) ^ 3 + 16 * (a : ZMod 7) ^ 9 * (b : ZMod 7) ^ 2
        + 4 * (a : ZMod 7) ^ 10 * (b : ZMod 7) ^ 1 + 1 * (a : ZMod 7) ^ 11 * (b : ZMod 7) ^ 0 = 0 := by
    have := congrArg (fun z : ℤ => (z : ZMod 7)) hhomZ; simpa using this
  obtain ⟨ha7, hb7⟩ := f6HomMod7_eq_zero (a : ZMod 7) (b : ZMod 7) hmod7
  have hd_a : 7 ∣ a.natAbs :=
    Int.natCast_dvd_natCast.mp (by simpa using (ZMod.intCast_zmod_eq_zero_iff_dvd a 7).mp ha7)
  have hd_b : 7 ∣ u.den :=
    Int.natCast_dvd_natCast.mp ((ZMod.intCast_zmod_eq_zero_iff_dvd b 7).mp hb7)
  have h7gcd : 7 ∣ Nat.gcd a.natAbs u.den := Nat.dvd_gcd hd_a hd_b
  rw [u.reduced] at h7gcd; norm_num at h7gcd

theorem t6_u_mod5_cases :
    ∀ u v : ZMod 5, v ^ 2 = f6Mod 5 u → u = 0 ∨ u = 4 := by decide

theorem t6_reduction_u_mod5 {u v : ℚ} (h : v ^ 2 = f6Q u) (hu : ‖(u : ℚ_[5])‖ ≤ 1) :
    ‖(u : ℚ_[5])‖ < 1 ∨ ‖(u : ℚ_[5]) - 4‖ < 1 := by
  have hf_le : ‖((f6Q u : ℚ) : ℚ_[5])‖ ≤ 1 := by
    rw [f6Q_eq_geomCurveQ]; exact norm_geomCurveQ_le_one (p := 5) 6 hu
  have hv_le : ‖(v : ℚ_[5])‖ ≤ 1 := norm_v_le_one_of_norm_f_le_one h hf_le
  let uz : ℤ_[5] := ⟨(u : ℚ_[5]), hu⟩
  let vz : ℤ_[5] := ⟨(v : ℚ_[5]), hv_le⟩
  have hzv : vz ^ 2 = 1048576 + 1048576 * uz + 262144 * uz ^ 2 + 65536 * uz ^ 3
      + 16384 * uz ^ 4 + 4096 * uz ^ 5 + 1024 * uz ^ 6 + 256 * uz ^ 7
      + 64 * uz ^ 8 + 16 * uz ^ 9 + 4 * uz ^ 10 + uz ^ 11 := by
    apply Subtype.ext
    change (v : ℚ_[5]) ^ 2 = _
    have hq := congrArg (fun q : ℚ => (q : ℚ_[5])) h
    unfold f6Q at hq; push_cast at hq ⊢; exact hq
  have hm : (PadicInt.toZMod vz) ^ 2 = f6Mod 5 (PadicInt.toZMod uz) := by
    have := congrArg (PadicInt.toZMod (p := 5)) hzv
    unfold f6Mod; simpa [map_ofNat] using this
  rcases t6_u_mod5_cases _ _ hm with h0 | h4
  · left
    have := (norm_sub_lt_one_iff_toZMod_eq (p := 5) (x := uz) (r := 0)).mpr (by simpa using h0)
    simpa [uz] using this
  · right
    have := (norm_sub_lt_one_iff_toZMod_eq (p := 5) (x := uz) (r := 4)).mpr (by simpa using h4)
    simpa [uz] using this

def t6_L0_approx : Fin 5 → ℤ := ![4433210, 1468650, 4231225, 8787475, 7654110]
def t6_L3_approx : Fin 5 → ℤ := ![7582525, 9624825, 5938550, 7196070, 8360010]
def t6_L6_approx : Fin 5 → ℤ := ![4142765, 2103270, 8697325, 6906845, 2848220]
def t6_w1_approx : Fin 5 → ℤ := ![6213665, 8060350, 1, 5977935, 0]
def t6_w2_approx : Fin 5 → ℤ := ![69504, 4227579, 0, 8650712, 1]
def t6_uW_approx : ℤ := 8645134
def t6_minor_det_approx : ℤ := 1344125

noncomputable def t6_w1_witness : Fin 5 → ℤ_[5] := fun j => (t6_w1_approx j : ℤ_[5])
noncomputable def t6_w2_witness : Fin 5 → ℤ_[5] := fun j => (t6_w2_approx j : ℤ_[5])

theorem ortho_t6_mod_5p10 :
    ∀ w : Fin 5 → ℤ, w = t6_w1_approx ∨ w = t6_w2_approx →
      (5 : ℤ) ^ 10 ∣ ∑ j : Fin 5, w j * t6_L0_approx j ∧
      (5 : ℤ) ^ 10 ∣ ∑ j : Fin 5, w j * t6_L3_approx j ∧
      (5 : ℤ) ^ 10 ∣ ∑ j : Fin 5, w j * t6_L6_approx j := by
  intro w hw
  rcases hw with rfl | rfl <;>
    (refine ⟨?_, ?_, ?_⟩ <;> simp [Fin.sum_univ_five, t6_w1_approx, t6_w2_approx,
      t6_L0_approx, t6_L3_approx, t6_L6_approx])

theorem t6_minor_cols_124_val3 :
    det3 (t6_L0_approx 0) (t6_L0_approx 1) (t6_L0_approx 3)
         (t6_L3_approx 0) (t6_L3_approx 1) (t6_L3_approx 3)
         (t6_L6_approx 0) (t6_L6_approx 1) (t6_L6_approx 3) % (5 : ℤ) ^ 10 = t6_minor_det_approx ∧
    (5 : ℤ) ^ 3 ∣ t6_minor_det_approx ∧ ¬ ((5 : ℤ) ^ 4 ∣ t6_minor_det_approx) := by
  unfold det3 t6_L0_approx t6_L3_approx t6_L6_approx t6_minor_det_approx; norm_num

theorem t6_minor_cols_124_not_dvd_p4 :
    ¬ ((5 : ℤ) ^ 4 ∣ det3 (t6_L0_approx 0) (t6_L0_approx 1) (t6_L0_approx 3)
                          (t6_L3_approx 0) (t6_L3_approx 1) (t6_L3_approx 3)
                          (t6_L6_approx 0) (t6_L6_approx 1) (t6_L6_approx 3)) := by
  unfold det3 t6_L0_approx t6_L3_approx t6_L6_approx; norm_num

theorem t6_minor_det_ne_zero_of_congr {L0 L3 L6 : Fin 5 → ℤ_[5]}
    (h0 : ∀ j : Fin 5, (5 : ℤ_[5]) ^ 4 ∣ L0 j - (t6_L0_approx j : ℤ_[5]))
    (h3 : ∀ j : Fin 5, (5 : ℤ_[5]) ^ 4 ∣ L3 j - (t6_L3_approx j : ℤ_[5]))
    (h6 : ∀ j : Fin 5, (5 : ℤ_[5]) ^ 4 ∣ L6 j - (t6_L6_approx j : ℤ_[5])) :
    det3 (L0 0) (L0 1) (L0 3) (L3 0) (L3 1) (L3 3) (L6 0) (L6 1) (L6 3) ≠ 0 := by
  intro hz
  have hdvd := dvd_det3_sub (h0 0) (h0 1) (h0 3) (h3 0) (h3 1) (h3 3) (h6 0) (h6 1) (h6 3)
  have hcast :
      det3 (t6_L0_approx 0 : ℤ_[5]) (t6_L0_approx 1) (t6_L0_approx 3)
           (t6_L3_approx 0) (t6_L3_approx 1) (t6_L3_approx 3)
           (t6_L6_approx 0) (t6_L6_approx 1) (t6_L6_approx 3)
      = ((det3 (t6_L0_approx 0) (t6_L0_approx 1) (t6_L0_approx 3)
               (t6_L3_approx 0) (t6_L3_approx 1) (t6_L3_approx 3)
               (t6_L6_approx 0) (t6_L6_approx 1) (t6_L6_approx 3) : ℤ) : ℤ_[5]) := by
    unfold det3; push_cast; rfl
  rw [hcast] at hdvd
  exact not_dvd_pow_of_congr_int hdvd t6_minor_cols_124_not_dvd_p4 (by rw [hz]; exact dvd_zero _)

theorem unit_t6_w2_0_int : ¬ ((5 : ℤ) ∣ t6_w2_approx 0) := by unfold t6_w2_approx; norm_num
theorem unit_t6_w2_4_int : ¬ ((5 : ℤ) ∣ t6_w2_approx 4) := by unfold t6_w2_approx; norm_num
theorem unit_t6_w2_uW_int : ¬ ((5 : ℤ) ∣ ∑ j : Fin 5, t6_w2_approx j * t6_uW_approx ^ j.val) := by
  simp [Fin.sum_univ_five, t6_w2_approx, t6_uW_approx]

theorem hw2_0_t6_witness_unit : ¬ ((5 : ℤ_[5]) ∣ t6_w2_witness 0) :=
  not_dvd_p_of_int_not_dvd unit_t6_w2_0_int
theorem hw2_4_t6_witness_unit : ¬ ((5 : ℤ_[5]) ∣ t6_w2_witness 4) :=
  not_dvd_p_of_int_not_dvd unit_t6_w2_4_int
theorem unit_t6_w2_0_of_congr {w2 : Fin 5 → ℤ_[5]}
    (hw : (5 : ℤ_[5]) ∣ w2 0 - (t6_w2_approx 0 : ℤ_[5])) : ¬ ((5 : ℤ_[5]) ∣ w2 0) :=
  not_dvd_p_of_congr_int hw unit_t6_w2_0_int

theorem unit_t6_w2_uW_of_congr {w2 : Fin 5 → ℤ_[5]} {uW : ℤ_[5]}
    (hw : ∀ j : Fin 5, (5 : ℤ_[5]) ∣ w2 j - (t6_w2_approx j : ℤ_[5]))
    (hu : (5 : ℤ_[5]) ∣ uW - (t6_uW_approx : ℤ_[5])) :
    ¬ ((5 : ℤ_[5]) ∣ ∑ j : Fin 5, w2 j * uW ^ j.val) := by
  refine not_dvd_p_of_congr_int
    (a := ∑ j : Fin 5, t6_w2_approx j * t6_uW_approx ^ j.val) ?_ unit_t6_w2_uW_int
  have hpow : ∀ n : ℕ, (5 : ℤ_[5]) ∣ uW ^ n - (t6_uW_approx : ℤ_[5]) ^ n := by
    intro n
    induction n with
    | zero => simp
    | succ n ih =>
      have : uW ^ (n + 1) - (t6_uW_approx : ℤ_[5]) ^ (n + 1) =
          (uW - (t6_uW_approx : ℤ_[5])) * uW ^ n +
          (t6_uW_approx : ℤ_[5]) * (uW ^ n - (t6_uW_approx : ℤ_[5]) ^ n) := by ring
      rw [this]; exact dvd_add (dvd_mul_of_dvd_left hu _) (dvd_mul_of_dvd_right ih _)
  have hsum : (∑ j : Fin 5, w2 j * uW ^ j.val) -
      ((∑ j : Fin 5, t6_w2_approx j * t6_uW_approx ^ j.val : ℤ) : ℤ_[5]) =
      ∑ j : Fin 5, (w2 j * uW ^ j.val - (t6_w2_approx j : ℤ_[5]) * (t6_uW_approx : ℤ_[5]) ^ j.val) := by
    push_cast; rw [Finset.sum_sub_distrib]
  rw [hsum]
  refine Finset.dvd_sum fun j _ => ?_
  have : w2 j * uW ^ j.val - (t6_w2_approx j : ℤ_[5]) * (t6_uW_approx : ℤ_[5]) ^ j.val =
      (w2 j - (t6_w2_approx j : ℤ_[5])) * uW ^ j.val +
      (t6_w2_approx j : ℤ_[5]) * (uW ^ j.val - (t6_uW_approx : ℤ_[5]) ^ j.val) := by ring
  rw [this]; exact dvd_add (dvd_mul_of_dvd_left (hw j) _) (dvd_mul_of_dvd_right (hpow j.val) _)

inductive T6Disk5 | inf | zeroPos | zeroNeg | weierstrass4 deriving DecidableEq

theorem t6_p5_disk0_dichotomy {u v : ℚ} (h : v ^ 2 = f6Q u) (hu : ‖(u : ℚ_[5])‖ < 1) :
    (‖(v : ℚ_[5]) - 1024‖ < 1 ∨ ‖(v : ℚ_[5]) + 1024‖ < 1) ∧
    ¬ (‖(v : ℚ_[5]) - 1024‖ < 1 ∧ ‖(v : ℚ_[5]) + 1024‖ < 1) := by
  have hf : ‖((f6Q u : ℚ) : ℚ_[5]) - ((1024 : ℤ) : ℚ_[5]) ^ 2‖ < 1 := by
    rw [f6Q_eq_geomCurveQ]
    have h4 : ((1024 : ℤ) : ℚ_[5]) ^ 2 = (4 : ℚ_[5]) ^ (2 * 6 - 2) := by norm_num
    rw [h4]
    exact norm_geomCurveQ_sub_const_lt_one (p := 5) 6 hu
  exact disk_dichotomy_of_norm_sub_sq_lt_one h hf (by norm_num)

theorem t6_p5_weierstrass_norm_v {u v : ℚ} (h : v ^ 2 = f6Q u) (hu : ‖(u : ℚ_[5]) - 4‖ < 1) :
    ‖(v : ℚ_[5])‖ < 1 := by
  have hdiff : ‖((f6Q u : ℚ) : ℚ_[5]) - ((f6Q 4 : ℚ) : ℚ_[5])‖ < 1 := by
    rw [f6Q_eq_geomCurveQ u, f6Q_eq_geomCurveQ 4]
    exact norm_geomCurveQ_sub_lt_one (p := 5) 6 (by simpa using hu)
      (by simpa using norm_nat_cast_le_one (p := 5) 4)
  have h4 : ‖((f6Q 4 : ℚ) : ℚ_[5])‖ < 1 := by
    have hv : (5 : ℤ) ∣ (f6Q 4).num := by unfold f6Q; norm_num
    have hq : ((f6Q 4 : ℚ) : ℚ_[5]) = ((((f6Q 4).num : ℤ) : ℤ_[5]) : ℚ_[5]) := by
      have hden : (f6Q 4).den = 1 := by unfold f6Q; norm_num
      have := (Rat.num_div_den (f6Q 4)).symm
      rw [hden, Nat.cast_one, div_one] at this
      rw [this]; push_cast; rfl
    rw [hq, ← PadicInt.norm_def, PadicInt.norm_int_lt_one_iff_dvd]; exact hv
  have hfu : ‖((f6Q u : ℚ) : ℚ_[5])‖ < 1 := by
    have heq : ((f6Q u : ℚ) : ℚ_[5]) =
        (((f6Q u : ℚ) : ℚ_[5]) - ((f6Q 4 : ℚ) : ℚ_[5])) + ((f6Q 4 : ℚ) : ℚ_[5]) := by ring
    rw [heq]
    exact lt_of_le_of_lt (IsUltrametricDist.norm_add_le_max _ _) (max_lt hdiff h4)
  exact norm_v_lt_one_of_norm_f_lt_one h hfu

noncomputable def diskAff6_5 (u v : ℚ) (_h : v ^ 2 = f6Q u) : T6Disk5 :=
  if ‖(u : ℚ_[5])‖ < 1 then
    if ‖(v : ℚ_[5]) - 1024‖ < 1 then T6Disk5.zeroPos else T6Disk5.zeroNeg
  else if ‖(u : ℚ_[5]) - 4‖ < 1 then T6Disk5.weierstrass4
  else T6Disk5.inf

theorem diskAff6_5_ne_inf_of_norm_le_one {u v : ℚ} (h : v ^ 2 = f6Q u)
    (hu : ‖(u : ℚ_[5])‖ ≤ 1) : diskAff6_5 u v h ≠ T6Disk5.inf := by
  unfold diskAff6_5
  rcases t6_reduction_u_mod5 h hu with h0 | h4
  · rw [ite_eq_left h0]; split_ifs <;> decide
  · by_cases h0 : ‖(u : ℚ_[5])‖ < 1
    · rw [ite_eq_left h0]; split_ifs <;> decide
    · rw [ite_eq_right h0, ite_eq_left h4]; decide

theorem diskAff6_5_eq_zeroPos_implies {u v : ℚ} (h : v ^ 2 = f6Q u)
    (hd : diskAff6_5 u v h = T6Disk5.zeroPos) :
    ‖(u : ℚ_[5])‖ < 1 ∧ ‖(v : ℚ_[5]) - 1024‖ < 1 := by
  unfold diskAff6_5 at hd
  by_cases hu : ‖(u : ℚ_[5])‖ < 1
  · rw [ite_eq_left hu] at hd
    by_cases hv : ‖(v : ℚ_[5]) - 1024‖ < 1
    · exact ⟨hu, hv⟩
    · rw [ite_eq_right hv] at hd; cases hd
  · rw [ite_eq_right hu] at hd; split_ifs at hd

theorem diskAff6_5_eq_zeroNeg_implies {u v : ℚ} (h : v ^ 2 = f6Q u)
    (hd : diskAff6_5 u v h = T6Disk5.zeroNeg) :
    ‖(u : ℚ_[5])‖ < 1 ∧ ‖(v : ℚ_[5]) + 1024‖ < 1 := by
  unfold diskAff6_5 at hd
  by_cases hu : ‖(u : ℚ_[5])‖ < 1
  · rw [ite_eq_left hu] at hd
    by_cases hv : ‖(v : ℚ_[5]) - 1024‖ < 1
    · rw [ite_eq_left hv] at hd; cases hd
    · exact ⟨hu, (t6_p5_disk0_dichotomy h hu).1.resolve_left hv⟩
  · rw [ite_eq_right hu] at hd; split_ifs at hd

theorem diskAff6_5_eq_W_implies {u v : ℚ} (h : v ^ 2 = f6Q u)
    (hd : diskAff6_5 u v h = T6Disk5.weierstrass4) :
    ‖(u : ℚ_[5]) - 4‖ < 1 ∧ ‖(v : ℚ_[5])‖ < 1 := by
  unfold diskAff6_5 at hd
  by_cases hu : ‖(u : ℚ_[5])‖ < 1
  · rw [ite_eq_left hu] at hd; split_ifs at hd
  · rw [ite_eq_right hu] at hd
    by_cases h4 : ‖(u : ℚ_[5]) - 4‖ < 1
    · exact ⟨h4, t6_p5_weierstrass_norm_v h h4⟩
    · rw [ite_eq_right h4] at hd; cases hd

noncomputable def w_pos6 (u _v : ℚ) (_h : _v ^ 2 = f6Q u) : ℤ_[5] := uniformizerP 5 0 u
noncomputable def w_neg6 (u _v : ℚ) (_h : _v ^ 2 = f6Q u) : ℤ_[5] := uniformizerP 5 0 u
noncomputable def w_W6 (_u v : ℚ) (_h : v ^ 2 = f6Q _u) : ℤ_[5] := uniformizerP 5 0 v

theorem u_eq_zero_of_w_pos6_zero (u v : ℚ) (h : v ^ 2 = f6Q u)
    (hd : diskAff6_5 u v h = T6Disk5.zeroPos) (hw : w_pos6 u v h = 0) : u = 0 :=
  u_eq_zero_of_uniformizerP_zero (diskAff6_5_eq_zeroPos_implies h hd).1 hw

theorem u_eq_zero_of_w_neg6_zero (u v : ℚ) (h : v ^ 2 = f6Q u)
    (hd : diskAff6_5 u v h = T6Disk5.zeroNeg) (hw : w_neg6 u v h = 0) : u = 0 :=
  u_eq_zero_of_uniformizerP_zero (diskAff6_5_eq_zeroNeg_implies h hd).1 hw

theorem v_eq_zero_of_w_W6_zero (u v : ℚ) (h : v ^ 2 = f6Q u)
    (hd : diskAff6_5 u v h = T6Disk5.weierstrass4) (hw : w_W6 u v h = 0) : v = 0 :=
  u_eq_zero_of_uniformizerP_zero (diskAff6_5_eq_W_implies h hd).2 hw

noncomputable def omega6_pos (i : Fin 5) : ℕ → ℤ_[5] := omegaPosG 5 (by decide) 6 i.val
noncomputable def omega6_neg (i : Fin 5) : ℕ → ℤ_[5] := omegaNegG 5 (by decide) 6 i.val

theorem omega6_pos_eval_zero (w : Fin 5 → ℤ_[5]) :
    ∑ i : Fin 5, w i * omega6_pos i 0 = w 0 := by
  simp only [Fin.sum_univ_five, omega6_pos, Fin.val_zero, Fin.val_one, Fin.val_two]
  rw [omegaPosG_zero_zero 5 (by decide) 6,
    omegaPosG_pos_zero 5 (by decide) 6 (by decide),
    omegaPosG_pos_zero 5 (by decide) 6 (by decide),
    omegaPosG_pos_zero 5 (by decide) 6 (by decide),
    omegaPosG_pos_zero 5 (by decide) 6 (by decide)]
  ring

theorem omega6_neg_eval_zero (w : Fin 5 → ℤ_[5]) :
    ∑ i : Fin 5, w i * omega6_neg i 0 = -w 0 := by
  simp only [Fin.sum_univ_five, omega6_neg, Fin.val_zero, Fin.val_one, Fin.val_two]
  rw [omegaNegG_zero_zero 5 (by decide) 6,
    omegaNegG_pos_zero 5 (by decide) 6 (by decide),
    omegaNegG_pos_zero 5 (by decide) 6 (by decide),
    omegaNegG_pos_zero 5 (by decide) 6 (by decide),
    omegaNegG_pos_zero 5 (by decide) 6 (by decide)]
  ring

/-- Verbatim copy of `Wall2T6T7T8ColemanCert.T6ColemanCertP5` (using our `T6Disk5`). -/
structure T6ColemanCertP5 where
  J : Type*
  [instAddCommGroup : AddCommGroup J]
  D0 : J
  D3 : J
  D6 : J
  L : J →+ (Fin 5 → ℚ_[5])
  finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 3 → ℤ),
    n ≠ 0 ∧ n • x = ∑ i, c i • ![D0, D3, D6] i
  w2 : Fin 5 → ℤ_[5]
  hw2_congr : ∀ j : Fin 5, (5 : ℤ_[5]) ∣ w2 j - (t6_w2_approx j : ℤ_[5])
  ann_D0 : ∑ j : Fin 5, (w2 j : ℚ_[5]) * L D0 j = 0
  ann_D3 : ∑ j : Fin 5, (w2 j : ℚ_[5]) * L D3 j = 0
  ann_D6 : ∑ j : Fin 5, (w2 j : ℚ_[5]) * L D6 j = 0
  uW : ℤ_[5]
  huW_congr : (5 : ℤ_[5]) ∣ uW - (t6_uW_approx : ℤ_[5])
  ajAff : (u v : ℚ) → v ^ 2 = f6Q u → J
  diskAff : (u v : ℚ) → v ^ 2 = f6Q u → T6Disk5
  not_inf_of_affine : ∀ (u v : ℚ) (h : v ^ 2 = f6Q u), diskAff u v h ≠ T6Disk5.inf
  F_pos : ℤ_[5] → ℤ_[5]
  R_pos : ℤ_[5] → ℤ_[5]
  hF_pos_0 : F_pos 0 = 0
  hF_pos_eq : ∀ w : ℤ_[5], F_pos w = w2 0 * w + R_pos w
  hR_pos_dvd : ∀ w : ℤ_[5], (5 : ℤ_[5]) * w ∣ R_pos w
  w_pos : (u v : ℚ) → v ^ 2 = f6Q u → ℤ_[5]
  w_pos_zero_of_ann : ∀ (u v : ℚ) (h : v ^ 2 = f6Q u),
    diskAff u v h = T6Disk5.zeroPos →
    ∑ j : Fin 5, (w2 j : ℚ_[5]) * L (ajAff u v h) j = 0 → F_pos (w_pos u v h) = 0
  u_eq_zero_of_w_pos_zero : ∀ (u v : ℚ) (h : v ^ 2 = f6Q u),
    diskAff u v h = T6Disk5.zeroPos → w_pos u v h = 0 → u = 0
  F_neg : ℤ_[5] → ℤ_[5]
  R_neg : ℤ_[5] → ℤ_[5]
  hF_neg_0 : F_neg 0 = 0
  hF_neg_eq : ∀ w : ℤ_[5], F_neg w = (-w2 0) * w + R_neg w
  hR_neg_dvd : ∀ w : ℤ_[5], (5 : ℤ_[5]) * w ∣ R_neg w
  w_neg : (u v : ℚ) → v ^ 2 = f6Q u → ℤ_[5]
  w_neg_zero_of_ann : ∀ (u v : ℚ) (h : v ^ 2 = f6Q u),
    diskAff u v h = T6Disk5.zeroNeg →
    ∑ j : Fin 5, (w2 j : ℚ_[5]) * L (ajAff u v h) j = 0 → F_neg (w_neg u v h) = 0
  u_eq_zero_of_w_neg_zero : ∀ (u v : ℚ) (h : v ^ 2 = f6Q u),
    diskAff u v h = T6Disk5.zeroNeg → w_neg u v h = 0 → u = 0
  F_W : ℤ_[5] → ℤ_[5]
  R_W : ℤ_[5] → ℤ_[5]
  hF_W_0 : F_W 0 = 0
  hF_W_eq : ∀ w : ℤ_[5], F_W w = (∑ j : Fin 5, w2 j * uW ^ j.val) * w + R_W w
  hR_W_dvd : ∀ w : ℤ_[5], (5 : ℤ_[5]) * w ∣ R_W w
  w_W : (u v : ℚ) → v ^ 2 = f6Q u → ℤ_[5]
  w_W_zero_of_ann : ∀ (u v : ℚ) (h : v ^ 2 = f6Q u),
    diskAff u v h = T6Disk5.weierstrass4 →
    ∑ j : Fin 5, (w2 j : ℚ_[5]) * L (ajAff u v h) j = 0 → F_W (w_W u v h) = 0
  v_eq_zero_of_w_W_zero : ∀ (u v : ℚ) (h : v ^ 2 = f6Q u),
    diskAff u v h = T6Disk5.weierstrass4 → w_W u v h = 0 → v = 0

attribute [instance] T6ColemanCertP5.instAddCommGroup

/-- Minimal irreducible AG interface for `t = 6`, `p = 5`, `GRH = 0` (genus 5, rank 3).
20 of the 40 fields of `T6ColemanCertP5` are net-discharged unconditionally (26 removed, 6 replaced). -/
structure T6MinimalAGInterfaceP5 where
  J : Type*
  [instAddCommGroup : AddCommGroup J]
  D0 : J
  D3 : J
  D6 : J
  L : J →+ (Fin 5 → ℚ_[5])
  finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 3 → ℤ),
    n ≠ 0 ∧ n • x = ∑ i, c i • ![D0, D3, D6] i
  w2 : Fin 5 → ℤ_[5]
  hw2_congr : ∀ j : Fin 5, (5 : ℤ_[5]) ∣ w2 j - (t6_w2_approx j : ℤ_[5])
  ann_D0 : ∑ j : Fin 5, (w2 j : ℚ_[5]) * L D0 j = 0
  ann_D3 : ∑ j : Fin 5, (w2 j : ℚ_[5]) * L D3 j = 0
  ann_D6 : ∑ j : Fin 5, (w2 j : ℚ_[5]) * L D6 j = 0
  uW : ℤ_[5]
  huW_congr : (5 : ℤ_[5]) ∣ uW - (t6_uW_approx : ℤ_[5])
  ajAff : (u v : ℚ) → v ^ 2 = f6Q u → J
  /-- Since `C_6(𝔽_5)` only has `u = 0, 4`, ruling out `disk(∞)` suffices unconditionally! -/
  mw_sieve_not_inf : ∀ (u v : ℚ), v ^ 2 = f6Q u → ‖(u : ℚ_[5])‖ ≤ 1
  local_match_pos : ∀ (u v : ℚ) (h : v ^ 2 = f6Q u),
    diskAff6_5 u v h = T6Disk5.zeroPos →
    (1024 : ℚ_[5]) * (∑ j : Fin 5, (w2 j : ℚ_[5]) * L (ajAff u v h) j) =
      ∑ j : Fin 5, (w2 j : ℚ_[5]) * tinyIntegral (omega6_pos j) (w_pos6 u v h)
  local_match_neg : ∀ (u v : ℚ) (h : v ^ 2 = f6Q u),
    diskAff6_5 u v h = T6Disk5.zeroNeg →
    (1024 : ℚ_[5]) * (∑ j : Fin 5, (w2 j : ℚ_[5]) * L (ajAff u v h) j) =
      ∑ j : Fin 5, (w2 j : ℚ_[5]) * tinyIntegral (omega6_neg j) (w_neg6 u v h)
  cW : ℕ → ℤ_[5]
  hcW_0 : cW 0 = ∑ j : Fin 5, w2 j * uW ^ j.val
  local_match_W : ∀ (u v : ℚ) (h : v ^ 2 = f6Q u),
    diskAff6_5 u v h = T6Disk5.weierstrass4 →
    (∑ j : Fin 5, (w2 j : ℚ_[5]) * L (ajAff u v h) j) =
      tinyIntegral cW (w_W6 u v h)

attribute [instance] T6MinimalAGInterfaceP5.instAddCommGroup

noncomputable def T6MinimalAGInterfaceP5.toColemanCertP5
    (m : T6MinimalAGInterfaceP5) : T6ColemanCertP5 where
  J := m.J; D0 := m.D0; D3 := m.D3; D6 := m.D6; L := m.L; finite_index := m.finite_index
  w2 := m.w2; hw2_congr := m.hw2_congr
  ann_D0 := m.ann_D0; ann_D3 := m.ann_D3; ann_D6 := m.ann_D6
  uW := m.uW; huW_congr := m.huW_congr; ajAff := m.ajAff
  diskAff := diskAff6_5
  not_inf_of_affine := fun u v h => diskAff6_5_ne_inf_of_norm_le_one h (m.mw_sieve_not_inf u v h)
  F_pos := F_tiny (by norm_num) (fun k => ∑ j : Fin 5, m.w2 j * omega6_pos j k)
  R_pos := R_tiny (by norm_num) (fun k => ∑ j : Fin 5, m.w2 j * omega6_pos j k)
  hF_pos_0 := F_tiny_zero (by norm_num) _
  hF_pos_eq := fun w => by simp [F_tiny, omega6_pos_eval_zero]
  hR_pos_dvd := R_tiny_dvd (by norm_num) _
  w_pos := w_pos6
  w_pos_zero_of_ann := by
    intro u v h hd hann
    apply F_tiny_eq_zero_of_tinyIntegral_eq_zero (by norm_num)
    rw [tinyIntegral_finset_sum (by norm_num) Finset.univ m.w2 omega6_pos,
      ← m.local_match_pos u v h hd, hann, mul_zero]
  u_eq_zero_of_w_pos_zero := u_eq_zero_of_w_pos6_zero
  F_neg := F_tiny (by norm_num) (fun k => ∑ j : Fin 5, m.w2 j * omega6_neg j k)
  R_neg := R_tiny (by norm_num) (fun k => ∑ j : Fin 5, m.w2 j * omega6_neg j k)
  hF_neg_0 := F_tiny_zero (by norm_num) _
  hF_neg_eq := fun w => by simp [F_tiny, omega6_neg_eval_zero]
  hR_neg_dvd := R_tiny_dvd (by norm_num) _
  w_neg := w_neg6
  w_neg_zero_of_ann := by
    intro u v h hd hann
    apply F_tiny_eq_zero_of_tinyIntegral_eq_zero (by norm_num)
    rw [tinyIntegral_finset_sum (by norm_num) Finset.univ m.w2 omega6_neg,
      ← m.local_match_neg u v h hd, hann, mul_zero]
  u_eq_zero_of_w_neg_zero := u_eq_zero_of_w_neg6_zero
  F_W := F_tiny (by norm_num) m.cW
  R_W := R_tiny (by norm_num) m.cW
  hF_W_0 := F_tiny_zero (by norm_num) _
  hF_W_eq := fun w => by unfold F_tiny; rw [m.hcW_0]
  hR_W_dvd := R_tiny_dvd (by norm_num) _
  w_W := w_W6
  w_W_zero_of_ann := by
    intro u v h hd hann
    apply F_tiny_eq_zero_of_tinyIntegral_eq_zero (by norm_num)
    rw [← m.local_match_W u v h hd, hann]
  v_eq_zero_of_w_W_zero := v_eq_zero_of_w_W6_zero

theorem t6_p5_C6_affine_u_eq_zero_of_minimal_ag (m : T6MinimalAGInterfaceP5)
    (u v : ℚ) (h : v ^ 2 = f6Q u) : u = 0 := by
  let cert := m.toColemanCertP5
  let ω : (Fin 5 → ℚ_[5]) →ₗ[ℚ_[5]] ℚ_[5] :=
    { toFun := fun z => ∑ j : Fin 5, (cert.w2 j : ℚ_[5]) * z j
      map_add' := fun z₁ z₂ => by simp [mul_add, Finset.sum_add_distrib]
      map_smul' := fun r z => by
        simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
        exact Finset.sum_congr rfl fun j _ => by ring }
  have hann := annihilates_all_of_finite_index cert.L 3 ![cert.D0, cert.D3, cert.D6]
    cert.finite_index ω
    (fun i => by fin_cases i; exact cert.ann_D0; exact cert.ann_D3; exact cert.ann_D6)
    (cert.ajAff u v h)
  have hw0_unit := unit_t6_w2_0_of_congr (cert.hw2_congr 0)
  have hW_unit := unit_t6_w2_uW_of_congr cert.hw2_congr cert.huW_congr
  match hd : cert.diskAff u v h with
  | T6Disk5.inf => exact absurd hd (cert.not_inf_of_affine u v h)
  | T6Disk5.zeroPos =>
    have hw0 := strassmann_unique_zero_at_zero cert.hF_pos_0 cert.hF_pos_eq hw0_unit
      cert.hR_pos_dvd _ (cert.w_pos_zero_of_ann u v h hd hann)
    exact cert.u_eq_zero_of_w_pos_zero u v h hd hw0
  | T6Disk5.zeroNeg =>
    have hw0 := strassmann_unique_zero_at_zero cert.hF_neg_0 cert.hF_neg_eq (not_dvd_p_neg hw0_unit)
      cert.hR_neg_dvd _ (cert.w_neg_zero_of_ann u v h hd hann)
    exact cert.u_eq_zero_of_w_neg_zero u v h hd hw0
  | T6Disk5.weierstrass4 =>
    have hw0 := strassmann_unique_zero_at_zero cert.hF_W_0 cert.hF_W_eq hW_unit
      cert.hR_W_dvd _ (cert.w_W_zero_of_ann u v h hd hann)
    have hv0 : v = 0 := cert.v_eq_zero_of_w_W_zero u v h hd hw0
    exact absurd (by rw [← h, hv0]; norm_num : f6Q u = 0) (f6Q_ne_zero u)

theorem t6_p5_no_pos_goormaghtigh_of_minimal_ag (m : T6MinimalAGInterfaceP5)
    {x y : ℕ} (hy : 0 < y) (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 12, y ^ i) : False :=
  no_t6_goormaghtigh_of_C6_affine (t6_p5_C6_affine_u_eq_zero_of_minimal_ag m) hy h

/-! ### Section 7: `t = 7` (`C_7`, genus 6, rank 1, `GRH = 0`, `p = 5`, prec `10`) -/

def f7Q (u : ℚ) : ℚ :=
  16777216 + 16777216 * u + 4194304 * u ^ 2 + 1048576 * u ^ 3 + 262144 * u ^ 4 + 65536 * u ^ 5
    + 16384 * u ^ 6 + 4096 * u ^ 7 + 1024 * u ^ 8 + 256 * u ^ 9 + 64 * u ^ 10
    + 16 * u ^ 11 + 4 * u ^ 12 + u ^ 13

theorem f7Q_eq_geomCurveQ (u : ℚ) : f7Q u = geomCurveQ 7 u := by
  unfold f7Q geomCurveQ
  simp only [show 2 * 7 - 2 = 12 by norm_num, show 2 * 7 - 1 = 13 by norm_num,
    Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, zero_add]
  ring

theorem t7_goormaghtigh_to_C7_Q {x y : ℕ}
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 14, y ^ i) :
    ((4096 * (2 * (x : ℤ) + 1) : ℤ) : ℚ) ^ 2 = f7Q ((4 * (y : ℤ) : ℤ) : ℚ) := by
  have hz : (x : ℤ) ^ 2 + (x : ℤ) + 1 = ∑ i ∈ Finset.range 14, (y : ℤ) ^ i := by exact_mod_cast h
  have hs : ∑ i ∈ Finset.range 14, (y : ℤ) ^ i =
      1 + y + y ^ 2 + y ^ 3 + y ^ 4 + y ^ 5 + y ^ 6 + y ^ 7 + y ^ 8 + y ^ 9
        + y ^ 10 + y ^ 11 + y ^ 12 + y ^ 13 := by
    simp [Finset.sum_range_succ, add_assoc]
  rw [hs] at hz
  have hC7 : (4096 * (2 * (x : ℤ) + 1)) ^ 2 =
      16777216 + 16777216 * (4 * (y : ℤ)) + 4194304 * (4 * (y : ℤ)) ^ 2
        + 1048576 * (4 * (y : ℤ)) ^ 3 + 262144 * (4 * (y : ℤ)) ^ 4 + 65536 * (4 * (y : ℤ)) ^ 5
        + 16384 * (4 * (y : ℤ)) ^ 6 + 4096 * (4 * (y : ℤ)) ^ 7 + 1024 * (4 * (y : ℤ)) ^ 8
        + 256 * (4 * (y : ℤ)) ^ 9 + 64 * (4 * (y : ℤ)) ^ 10 + 16 * (4 * (y : ℤ)) ^ 11
        + 4 * (4 * (y : ℤ)) ^ 12 + (4 * (y : ℤ)) ^ 13 := by
    linear_combination 67108864 * hz
  have hq := congrArg (fun z : ℤ => (z : ℚ)) hC7
  unfold f7Q; simpa using hq

theorem no_t7_goormaghtigh_of_C7_affine
    (hC7 : ∀ u v : ℚ, v ^ 2 = f7Q u → u = 0)
    {x y : ℕ} (hy : 0 < y)
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 14, y ^ i) : False := by
  have hu0 : ((4 * (y : ℤ) : ℤ) : ℚ) = 0 := hC7 _ _ (t7_goormaghtigh_to_C7_Q h)
  have hy0 : (y : ℚ) = 0 := by
    have : (4 : ℚ) * (y : ℚ) = 0 := by simpa using hu0
    linarith
  exact (Nat.cast_ne_zero.mpr (Nat.ne_of_gt hy)) hy0

def t7_L_approx : Fin 6 → ℤ := ![1513660, 3878890, 5658075, 5244800, 2228850, 5639765]
def t7_wA0_approx : ℤ := 6684547
def t7_wA5_approx : ℤ := 302732

noncomputable def t7_wA0_witness : ℤ_[5] := (t7_wA0_approx : ℤ_[5])
noncomputable def t7_wA5_witness : ℤ_[5] := (t7_wA5_approx : ℤ_[5])

theorem ortho_t7_mod_5p10 :
    (5 : ℤ) ^ 10 ∣ t7_wA0_approx * t7_L_approx 0 + t7_wA5_approx * t7_L_approx 5 := by
  unfold t7_wA0_approx t7_wA5_approx t7_L_approx; norm_num

theorem unit_t7_wA0_int : ¬ ((5 : ℤ) ∣ t7_wA0_approx) := by unfold t7_wA0_approx; norm_num
theorem unit_t7_wA5_int : ¬ ((5 : ℤ) ∣ t7_wA5_approx) := by unfold t7_wA5_approx; norm_num
theorem hwA0_t7_witness_unit : ¬ ((5 : ℤ_[5]) ∣ t7_wA0_witness) :=
  not_dvd_p_of_int_not_dvd unit_t7_wA0_int
theorem hwA5_t7_witness_unit : ¬ ((5 : ℤ_[5]) ∣ t7_wA5_witness) :=
  not_dvd_p_of_int_not_dvd unit_t7_wA5_int
theorem unit_t7_wA0_of_congr {wA0 : ℤ_[5]}
    (hw : (5 : ℤ_[5]) ∣ wA0 - (t7_wA0_approx : ℤ_[5])) : ¬ ((5 : ℤ_[5]) ∣ wA0) :=
  not_dvd_p_of_congr_int hw unit_t7_wA0_int

inductive T7Disk5 | inf | zeroPos | zeroNeg deriving DecidableEq

theorem t7_p5_disk_dichotomy {u v : ℚ} (h : v ^ 2 = f7Q u) (hu : ‖(u : ℚ_[5])‖ < 1) :
    (‖(v : ℚ_[5]) - 4096‖ < 1 ∨ ‖(v : ℚ_[5]) + 4096‖ < 1) ∧
    ¬ (‖(v : ℚ_[5]) - 4096‖ < 1 ∧ ‖(v : ℚ_[5]) + 4096‖ < 1) := by
  have hf : ‖((f7Q u : ℚ) : ℚ_[5]) - ((4096 : ℤ) : ℚ_[5]) ^ 2‖ < 1 := by
    rw [f7Q_eq_geomCurveQ]
    have h4 : ((4096 : ℤ) : ℚ_[5]) ^ 2 = (4 : ℚ_[5]) ^ (2 * 7 - 2) := by norm_num
    rw [h4]
    exact norm_geomCurveQ_sub_const_lt_one (p := 5) 7 hu
  exact disk_dichotomy_of_norm_sub_sq_lt_one h hf (by norm_num)

noncomputable def diskAff7_5 (u v : ℚ) (_h : v ^ 2 = f7Q u) : T7Disk5 :=
  if ‖(u : ℚ_[5])‖ < 1 then
    if ‖(v : ℚ_[5]) - 4096‖ < 1 then T7Disk5.zeroPos else T7Disk5.zeroNeg
  else T7Disk5.inf

theorem diskAff7_5_ne_inf {u v : ℚ} (h : v ^ 2 = f7Q u) (hu : ‖(u : ℚ_[5])‖ < 1) :
    diskAff7_5 u v h ≠ T7Disk5.inf := by
  unfold diskAff7_5; rw [ite_eq_left hu]; split_ifs <;> decide

theorem diskAff7_5_eq_zeroPos_implies {u v : ℚ} (h : v ^ 2 = f7Q u)
    (hd : diskAff7_5 u v h = T7Disk5.zeroPos) :
    ‖(u : ℚ_[5])‖ < 1 ∧ ‖(v : ℚ_[5]) - 4096‖ < 1 := by
  unfold diskAff7_5 at hd
  by_cases hu : ‖(u : ℚ_[5])‖ < 1
  · rw [ite_eq_left hu] at hd
    by_cases hv : ‖(v : ℚ_[5]) - 4096‖ < 1
    · exact ⟨hu, hv⟩
    · rw [ite_eq_right hv] at hd; cases hd
  · rw [ite_eq_right hu] at hd; cases hd

theorem diskAff7_5_eq_zeroNeg_implies {u v : ℚ} (h : v ^ 2 = f7Q u)
    (hd : diskAff7_5 u v h = T7Disk5.zeroNeg) :
    ‖(u : ℚ_[5])‖ < 1 ∧ ‖(v : ℚ_[5]) + 4096‖ < 1 := by
  unfold diskAff7_5 at hd
  by_cases hu : ‖(u : ℚ_[5])‖ < 1
  · rw [ite_eq_left hu] at hd
    by_cases hv : ‖(v : ℚ_[5]) - 4096‖ < 1
    · rw [ite_eq_left hv] at hd; cases hd
    · exact ⟨hu, (t7_p5_disk_dichotomy h hu).1.resolve_left hv⟩
  · rw [ite_eq_right hu] at hd; cases hd

theorem diskAff7_5_neg_v_of_zeroNeg {u v : ℚ} (h : v ^ 2 = f7Q u)
    (hd : diskAff7_5 u v h = T7Disk5.zeroNeg) :
    diskAff7_5 u (-v) (by simpa using h) = T7Disk5.zeroPos := by
  obtain ⟨hu, hvp⟩ := diskAff7_5_eq_zeroNeg_implies h hd
  unfold diskAff7_5
  rw [ite_eq_left hu, ite_eq_left (by simpa using (disk_involution_swap (p := 5) v 4096).mp hvp)]

noncomputable def w_pos7 (u _v : ℚ) (_h : _v ^ 2 = f7Q u) : ℤ_[5] := uniformizerP 5 0 u
noncomputable def w_neg7 (u _v : ℚ) (_h : _v ^ 2 = f7Q u) : ℤ_[5] := uniformizerP 5 0 u

theorem u_eq_zero_of_w_pos7_zero (u v : ℚ) (h : v ^ 2 = f7Q u)
    (hd : diskAff7_5 u v h = T7Disk5.zeroPos) (hw : w_pos7 u v h = 0) : u = 0 :=
  u_eq_zero_of_uniformizerP_zero (diskAff7_5_eq_zeroPos_implies h hd).1 hw

theorem u_eq_zero_of_w_neg7_zero (u v : ℚ) (h : v ^ 2 = f7Q u)
    (hd : diskAff7_5 u v h = T7Disk5.zeroNeg) (hw : w_neg7 u v h = 0) : u = 0 :=
  u_eq_zero_of_uniformizerP_zero (diskAff7_5_eq_zeroNeg_implies h hd).1 hw

noncomputable def a_pos7 : ℕ → ℤ_[5] := omegaPosG 5 (by decide) 7 0
noncomputable def b_pos7 : ℕ → ℤ_[5] := omegaPosG 5 (by decide) 7 5
noncomputable def a_neg7 : ℕ → ℤ_[5] := omegaNegG 5 (by decide) 7 0
noncomputable def b_neg7 : ℕ → ℤ_[5] := omegaNegG 5 (by decide) 7 5

theorem ha_pos7_0 : a_pos7 0 = 1 := omegaPosG_zero_zero 5 (by decide) 7
theorem hb_pos7_0 : b_pos7 0 = 0 := omegaPosG_pos_zero 5 (by decide) 7 (by decide)
theorem ha_neg7_0 : a_neg7 0 = -1 := omegaNegG_zero_zero 5 (by decide) 7
theorem hb_neg7_0 : b_neg7 0 = 0 := omegaNegG_pos_zero 5 (by decide) 7 (by decide)

/-- Verbatim copy of `Wall2T6T7T8ColemanCert.T7ColemanCertP5` (using our `T7Disk5`). -/
structure T7ColemanCertP5 where
  J : Type*
  [instAddCommGroup : AddCommGroup J]
  D0 : J
  L : J →+ (Fin 6 → ℚ_[5])
  finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 1 → ℤ),
    n ≠ 0 ∧ n • x = ∑ i, c i • (fun _ => D0) i
  wA0 : ℤ_[5]
  wA5 : ℤ_[5]
  hwA0_congr : (5 : ℤ_[5]) ∣ wA0 - (t7_wA0_approx : ℤ_[5])
  hwA5_congr : (5 : ℤ_[5]) ∣ wA5 - (t7_wA5_approx : ℤ_[5])
  ann_D0 : (wA0 : ℚ_[5]) * L D0 0 + (wA5 : ℚ_[5]) * L D0 5 = 0
  ajAff : (u v : ℚ) → v ^ 2 = f7Q u → J
  diskAff : (u v : ℚ) → v ^ 2 = f7Q u → T7Disk5
  orbit_deg1_only_known : ∀ (u v : ℚ) (h : v ^ 2 = f7Q u), diskAff u v h ≠ T7Disk5.inf
  F_pos : ℤ_[5] → ℤ_[5]
  R_pos : ℤ_[5] → ℤ_[5]
  hF_pos_0 : F_pos 0 = 0
  hF_pos_eq : ∀ w : ℤ_[5], F_pos w = wA0 * w + R_pos w
  hR_pos_dvd : ∀ w : ℤ_[5], (5 : ℤ_[5]) * w ∣ R_pos w
  w_pos : (u v : ℚ) → v ^ 2 = f7Q u → ℤ_[5]
  w_pos_zero_of_ann : ∀ (u v : ℚ) (h : v ^ 2 = f7Q u),
    diskAff u v h = T7Disk5.zeroPos →
    (wA0 : ℚ_[5]) * L (ajAff u v h) 0 + (wA5 : ℚ_[5]) * L (ajAff u v h) 5 = 0 →
    F_pos (w_pos u v h) = 0
  u_eq_zero_of_w_pos_zero : ∀ (u v : ℚ) (h : v ^ 2 = f7Q u),
    diskAff u v h = T7Disk5.zeroPos → w_pos u v h = 0 → u = 0
  F_neg : ℤ_[5] → ℤ_[5]
  R_neg : ℤ_[5] → ℤ_[5]
  hF_neg_0 : F_neg 0 = 0
  hF_neg_eq : ∀ w : ℤ_[5], F_neg w = (-wA0) * w + R_neg w
  hR_neg_dvd : ∀ w : ℤ_[5], (5 : ℤ_[5]) * w ∣ R_neg w
  w_neg : (u v : ℚ) → v ^ 2 = f7Q u → ℤ_[5]
  w_neg_zero_of_ann : ∀ (u v : ℚ) (h : v ^ 2 = f7Q u),
    diskAff u v h = T7Disk5.zeroNeg →
    (wA0 : ℚ_[5]) * L (ajAff u v h) 0 + (wA5 : ℚ_[5]) * L (ajAff u v h) 5 = 0 →
    F_neg (w_neg u v h) = 0
  u_eq_zero_of_w_neg_zero : ∀ (u v : ℚ) (h : v ^ 2 = f7Q u),
    diskAff u v h = T7Disk5.zeroNeg → w_neg u v h = 0 → u = 0

attribute [instance] T7ColemanCertP5.instAddCommGroup

/-- Minimal irreducible AG interface for `t = 7`, `p = 5`, `GRH = 0` (genus 6, rank 1).
15 of the 28 fields of `T7ColemanCertP5` are discharged unconditionally. -/
structure T7MinimalAGInterfaceP5 where
  J : Type*
  [instAddCommGroup : AddCommGroup J]
  D0 : J
  L : J →+ (Fin 6 → ℚ_[5])
  finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 1 → ℤ),
    n ≠ 0 ∧ n • x = ∑ i, c i • (fun _ => D0) i
  wA0 : ℤ_[5]
  wA5 : ℤ_[5]
  hwA0_congr : (5 : ℤ_[5]) ∣ wA0 - (t7_wA0_approx : ℤ_[5])
  hwA5_congr : (5 : ℤ_[5]) ∣ wA5 - (t7_wA5_approx : ℤ_[5])
  ann_D0 : (wA0 : ℚ_[5]) * L D0 0 + (wA5 : ℚ_[5]) * L D0 5 = 0
  ajAff : (u v : ℚ) → v ^ 2 = f7Q u → J
  mw_sieve_surviving : ∀ (u v : ℚ), v ^ 2 = f7Q u → ‖(u : ℚ_[5])‖ < 1
  local_match_pos : ∀ (u v : ℚ) (h : v ^ 2 = f7Q u),
    diskAff7_5 u v h = T7Disk5.zeroPos →
    (4096 : ℚ_[5]) * ((wA0 : ℚ_[5]) * L (ajAff u v h) 0 + (wA5 : ℚ_[5]) * L (ajAff u v h) 5) =
      (wA0 : ℚ_[5]) * tinyIntegral a_pos7 (w_pos7 u v h)
        + (wA5 : ℚ_[5]) * tinyIntegral b_pos7 (w_pos7 u v h)
  local_match_neg : ∀ (u v : ℚ) (h : v ^ 2 = f7Q u),
    diskAff7_5 u v h = T7Disk5.zeroNeg →
    (4096 : ℚ_[5]) * ((wA0 : ℚ_[5]) * L (ajAff u v h) 0 + (wA5 : ℚ_[5]) * L (ajAff u v h) 5) =
      (wA0 : ℚ_[5]) * tinyIntegral a_neg7 (w_neg7 u v h)
        + (wA5 : ℚ_[5]) * tinyIntegral b_neg7 (w_neg7 u v h)

attribute [instance] T7MinimalAGInterfaceP5.instAddCommGroup

def T7MinimalAGInterfaceP5.ofInvolution
    (J : Type*) [AddCommGroup J] (D0 : J) (L : J →+ (Fin 6 → ℚ_[5]))
    (finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 1 → ℤ),
      n ≠ 0 ∧ n • x = ∑ i, c i • (fun _ => D0) i)
    (wA0 wA5 : ℤ_[5])
    (hwA0_congr : (5 : ℤ_[5]) ∣ wA0 - (t7_wA0_approx : ℤ_[5]))
    (hwA5_congr : (5 : ℤ_[5]) ∣ wA5 - (t7_wA5_approx : ℤ_[5]))
    (ann_D0 : (wA0 : ℚ_[5]) * L D0 0 + (wA5 : ℚ_[5]) * L D0 5 = 0)
    (ajAff : (u v : ℚ) → v ^ 2 = f7Q u → J)
    (mw_sieve_surviving : ∀ (u v : ℚ), v ^ 2 = f7Q u → ‖(u : ℚ_[5])‖ < 1)
    (involution_neg : ∀ (u v : ℚ) (h : v ^ 2 = f7Q u),
      L (ajAff u (-v) (by simpa using h)) = - L (ajAff u v h))
    (local_match_pos : ∀ (u v : ℚ) (h : v ^ 2 = f7Q u),
      diskAff7_5 u v h = T7Disk5.zeroPos →
      (4096 : ℚ_[5]) * ((wA0 : ℚ_[5]) * L (ajAff u v h) 0 + (wA5 : ℚ_[5]) * L (ajAff u v h) 5) =
        (wA0 : ℚ_[5]) * tinyIntegral a_pos7 (w_pos7 u v h)
          + (wA5 : ℚ_[5]) * tinyIntegral b_pos7 (w_pos7 u v h)) :
    T7MinimalAGInterfaceP5 where
  J := J; D0 := D0; L := L; finite_index := finite_index
  wA0 := wA0; wA5 := wA5; hwA0_congr := hwA0_congr; hwA5_congr := hwA5_congr
  ann_D0 := ann_D0; ajAff := ajAff; mw_sieve_surviving := mw_sieve_surviving
  local_match_pos := local_match_pos
  local_match_neg := by
    intro u v h hd
    have hpos := local_match_pos u (-v) (by simpa using h) (diskAff7_5_neg_v_of_zeroNeg h hd)
    rw [involution_neg u v h] at hpos
    have hna : tinyIntegral a_neg7 (w_neg7 u v h) =
        -tinyIntegral a_pos7 (w_pos7 u (-v) (by simpa using h)) :=
      tinyIntegral_neg (by norm_num) a_pos7 (uniformizerP 5 0 u)
    have hnb : tinyIntegral b_neg7 (w_neg7 u v h) =
        -tinyIntegral b_pos7 (w_pos7 u (-v) (by simpa using h)) :=
      tinyIntegral_neg (by norm_num) b_pos7 (uniformizerP 5 0 u)
    rw [hna, hnb]; simp only [Pi.neg_apply] at hpos; linear_combination -hpos

noncomputable def T7MinimalAGInterfaceP5.toColemanCertP5
    (m : T7MinimalAGInterfaceP5) : T7ColemanCertP5 where
  J := m.J; D0 := m.D0; L := m.L; finite_index := m.finite_index
  wA0 := m.wA0; wA5 := m.wA5; hwA0_congr := m.hwA0_congr; hwA5_congr := m.hwA5_congr
  ann_D0 := m.ann_D0; ajAff := m.ajAff
  diskAff := diskAff7_5
  orbit_deg1_only_known := fun u v h => diskAff7_5_ne_inf h (m.mw_sieve_surviving u v h)
  F_pos := F_tiny (by norm_num) (fun k => m.wA0 * a_pos7 k + m.wA5 * b_pos7 k)
  R_pos := R_tiny (by norm_num) (fun k => m.wA0 * a_pos7 k + m.wA5 * b_pos7 k)
  hF_pos_0 := F_tiny_zero (by norm_num) _
  hF_pos_eq := fun w => by simp [F_tiny, ha_pos7_0, hb_pos7_0]
  hR_pos_dvd := R_tiny_dvd (by norm_num) _
  w_pos := w_pos7
  w_pos_zero_of_ann := by
    intro u v h hd hann
    apply F_tiny_eq_zero_of_tinyIntegral_eq_zero (by norm_num)
    rw [tinyIntegral_linear_comb (by norm_num) m.wA0 m.wA5 a_pos7 b_pos7,
      ← m.local_match_pos u v h hd, hann, mul_zero]
  u_eq_zero_of_w_pos_zero := u_eq_zero_of_w_pos7_zero
  F_neg := F_tiny (by norm_num) (fun k => m.wA0 * a_neg7 k + m.wA5 * b_neg7 k)
  R_neg := R_tiny (by norm_num) (fun k => m.wA0 * a_neg7 k + m.wA5 * b_neg7 k)
  hF_neg_0 := F_tiny_zero (by norm_num) _
  hF_neg_eq := fun w => by simp [F_tiny, ha_neg7_0, hb_neg7_0]
  hR_neg_dvd := R_tiny_dvd (by norm_num) _
  w_neg := w_neg7
  w_neg_zero_of_ann := by
    intro u v h hd hann
    apply F_tiny_eq_zero_of_tinyIntegral_eq_zero (by norm_num)
    rw [tinyIntegral_linear_comb (by norm_num) m.wA0 m.wA5 a_neg7 b_neg7,
      ← m.local_match_neg u v h hd, hann, mul_zero]
  u_eq_zero_of_w_neg_zero := u_eq_zero_of_w_neg7_zero

theorem t7_p5_C7_affine_u_eq_zero_of_minimal_ag (m : T7MinimalAGInterfaceP5)
    (u v : ℚ) (h : v ^ 2 = f7Q u) : u = 0 := by
  let cert := m.toColemanCertP5
  let ω : (Fin 6 → ℚ_[5]) →ₗ[ℚ_[5]] ℚ_[5] :=
    { toFun := fun z => (cert.wA0 : ℚ_[5]) * z 0 + (cert.wA5 : ℚ_[5]) * z 5
      map_add' := fun z₁ z₂ => by simp; ring
      map_smul' := fun r z => by simp; ring }
  have hann := annihilates_all_of_finite_index cert.L 1 (fun _ => cert.D0)
    cert.finite_index ω (fun _ => cert.ann_D0) (cert.ajAff u v h)
  have hw0_unit := unit_t7_wA0_of_congr cert.hwA0_congr
  match hd : cert.diskAff u v h with
  | T7Disk5.inf => exact absurd hd (cert.orbit_deg1_only_known u v h)
  | T7Disk5.zeroPos =>
    have hw0 := strassmann_unique_zero_at_zero cert.hF_pos_0 cert.hF_pos_eq hw0_unit
      cert.hR_pos_dvd _ (cert.w_pos_zero_of_ann u v h hd hann)
    exact cert.u_eq_zero_of_w_pos_zero u v h hd hw0
  | T7Disk5.zeroNeg =>
    have hw0 := strassmann_unique_zero_at_zero cert.hF_neg_0 cert.hF_neg_eq (not_dvd_p_neg hw0_unit)
      cert.hR_neg_dvd _ (cert.w_neg_zero_of_ann u v h hd hann)
    exact cert.u_eq_zero_of_w_neg_zero u v h hd hw0

theorem t7_p5_no_pos_goormaghtigh_of_minimal_ag (m : T7MinimalAGInterfaceP5)
    {x y : ℕ} (hy : 0 < y) (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 14, y ^ i) : False :=
  no_t7_goormaghtigh_of_C7_affine (t7_p5_C7_affine_u_eq_zero_of_minimal_ag m) hy h

/-! ### Section 8: Axiom audit -/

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
#print axioms f4Q_ne_zero
#print axioms ortho_t4_5_mod_p6
#print axioms hc0_4_5_witness_unit
#print axioms t4_p5_disk_dichotomy
#print axioms u_eq_zero_of_w_pos4_5_zero
#print axioms u_eq_zero_of_w_neg4_5_zero
#print axioms T4MinimalAGInterfaceP5.ofInvolution
#print axioms T4MinimalAGInterfaceP5.toColemanCertP5
#print axioms t4_p5_C4_affine_u_eq_zero_of_minimal_ag
#print axioms t4_p5_no_pos_goormaghtigh_of_minimal_ag
#print axioms ortho_t4_11_mod_p6
#print axioms hc0_4_11_witness_unit
#print axioms unit_wA_W11_of_congr
#print axioms t4_p11_disk_dichotomy
#print axioms t4_p11_weierstrass_norm_v
#print axioms v_eq_zero_of_w_W4_11_zero
#print axioms T4MinimalAGInterfaceP11.toColemanCertP11
#print axioms t4_p11_C4_affine_u_eq_zero_of_minimal_ag
#print axioms t4_p11_no_pos_goormaghtigh_of_minimal_ag
#print axioms t5_reduction_u_mod5
#print axioms t5_minor_v5_eq_2
#print axioms ortho_t5_mod_5p4
#print axioms hwA0_5_witness_unit
#print axioms hwB3_5_witness_unit
#print axioms t5_det_disk3_v5_eq_1
#print axioms t5_det_disk3_of_congr
#print axioms t5_p5_disk0_dichotomy
#print axioms t5_p5_disk3_dichotomy
#print axioms T5MinimalAGInterfaceP5.toColemanCertP5
#print axioms t5_p5_C5_affine_u_eq_zero_of_minimal_ag
#print axioms t5_p5_no_pos_goormaghtigh_of_minimal_ag
#print axioms f6Q_ne_zero
#print axioms t6_reduction_u_mod5
#print axioms ortho_t6_mod_5p10
#print axioms t6_minor_cols_124_val3
#print axioms t6_minor_det_ne_zero_of_congr
#print axioms hw2_0_t6_witness_unit
#print axioms hw2_4_t6_witness_unit
#print axioms unit_t6_w2_uW_of_congr
#print axioms t6_p5_disk0_dichotomy
#print axioms t6_p5_weierstrass_norm_v
#print axioms v_eq_zero_of_w_W6_zero
#print axioms T6MinimalAGInterfaceP5.toColemanCertP5
#print axioms t6_p5_C6_affine_u_eq_zero_of_minimal_ag
#print axioms t6_p5_no_pos_goormaghtigh_of_minimal_ag
#print axioms ortho_t7_mod_5p10
#print axioms hwA0_t7_witness_unit
#print axioms hwA5_t7_witness_unit
#print axioms t7_p5_disk_dichotomy
#print axioms u_eq_zero_of_w_pos7_zero
#print axioms u_eq_zero_of_w_neg7_zero
#print axioms T7MinimalAGInterfaceP5.ofInvolution
#print axioms T7MinimalAGInterfaceP5.toColemanCertP5
#print axioms t7_p5_C7_affine_u_eq_zero_of_minimal_ag
#print axioms t7_p5_no_pos_goormaghtigh_of_minimal_ag

end Wall2GRH0T4T7ColemanBridge
