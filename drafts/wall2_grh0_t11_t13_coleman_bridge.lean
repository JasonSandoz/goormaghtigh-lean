/-
  Standalone Mathlib-only concrete Coleman / residue-disk / power-series bridge
  for `t = 11` and `t = 13` (the remaining two newly-`GRH = 0` curves beyond `t = 10`),
  completing concrete Lean 4 bridges for ALL 11/11 `GRH = 0` curves
  (`t = 3..11, 13, 19`), extending `drafts/wall2_grh0_t8_t10_coleman_bridge.lean`.

  Namespace: `Wall2GRH0T11T13ColemanBridge`.
  Zero `drafts.*` imports, zero `OAI` imports, zero `sorry`, zero `sorryAx`,
  zero `native_decide`, zero errors, zero warnings, strictly standard axioms
  (`propext`, `Classical.choice`, `Quot.sound`).

  What is discharged unconditionally in Lean 4:
  1. Universal odd-prime binomial identity `(1 + X) * invSqrtSeries ^ 2 = 1` in
     `PowerSeries ℤ_[p]` and universal Goormaghtigh curve expansion
     `fSeriesG p t * (sPosG p hp2 t) ^ 2 = 4 ^ (2 * t - 2)` for ALL `t ≥ 1` and odd `p`,
     giving explicit `ℤ_[p]` differential expansions `omegaPosG` / `omegaNegG`.
  2. Universal `p`-adic residue-disk dichotomy (`disk_dichotomy_of_norm_sub_sq_lt_one`),
     Weierstrass norm drop (`norm_v_lt_one_of_norm_f_lt_one`), `𝔽_p`-reduction via
     `PadicInt.toZMod`, uniformizer `uniformizerP p u0 u = (u - u0) / p : ℤ_[p]` with
     `u_eq_u0_of_uniformizerP_zero`, and universal `tinyIntegral` core for all `p ≥ 5`
     with constructive `F_tiny` / `R_tiny` / `R_tiny_divP` / `F_shift`.
  3. Concrete per-curve bridges:
     - `t = 11` (`C_11`, genus 10, rank 4, `GRH = 0`, Branch A, `p = 7`,
       prec `5` matrix / `11` disks):
       concrete `ℤ_[7]` witnesses `t11_L_witness`, `t11_w_witness`, unconditional units
       `t11_unit_w1_0_witness` / `t11_unit_w6_9_witness`, mod-`7^5` orthogonality
       (all 24 dot products), `4×4` minor `v_7 = 4` + congruence lifting
       (`t11_minor_det_ne_zero_of_congr`), `(1, ±3)` single `w4` `v_7(I)=1, v_7(d)≥1`,
       `(2, ±3)` single `w1` `v_7(I)=1, v_7(d)≥1`, `(3, ±1)` and `(4, ±3)` 2-diff det
       `(w1, w2)` `v_7 = 1` + congruence lifting, unconditional `𝔽_7` reduction
       `u ∈ {0, 1, 2, 3, 4}`, all 5 affine disk dichotomies, uniformizers,
       `T11MinimalAGInterfaceP7 → T11ColemanCertP7`, and end-to-end
       `t11_p7_no_pos_goormaghtigh_of_minimal_ag` / `t11_p7_no_raw_of_minimal_ag`.
       **Honesty note on `t = 11`**:
       - `2 ∤ h_{K_11}` is certified unconditionally (`GRH=0`) via
         `drafts/poitou_d2_t11_grh0_aggregate.log` (`80/80` GHA shards,
         `MARGIN = +0.128845`, `bad = 0`), paired with
         `drafts/delta_unit_legendre_t11_20261220.log` (`dunit_hi=0`, `EXIT:0`).
       - The earlier local `drafts/t11_coleman_pari.log` conservatively prints
         `GRH=1 (t11_selmer certify=0)`.
     - `t = 13` (`C_13`, genus 12, rank 2, `GRH = 0`, Branch B, `p = 7`,
       prec `4` matrix / `8` disks):
       concrete `ℤ_[7]` witnesses `t13_L0_witness`, `t13_L1_witness`,
       `t13_w1_witness`, `t13_w2_witness`, `t13_w5_witness`, `t13_w10_witness`,
       unconditional units, mod-`7^4` orthogonality (all 8 dot products), `2×2` minor
       `v_7 = 2` + congruence lifting (`t13_minor_det_ne_zero_of_congr`),
       `(1, ±3)` single `w5`, `(3, ±2)` 2-diff det `(w1, w2)`, `W = (6, 0)` Weierstrass
       disk (`t13_p7_weierstrass_norm_v`, `v_eq_zero_of_w_W6_13_zero`), unconditional
       `𝔽_7` reduction `u ∈ {0, 1, 3, 6}`, all affine disk dichotomies, uniformizers,
       `T13MinimalAGInterfaceP7 → T13ColemanCertP7`, and end-to-end
       `t13_p7_no_pos_goormaghtigh_of_minimal_ag` / `t13_p7_no_raw_of_minimal_ag`.
       **Honesty note on `t = 13`**:
       - `2 ∤ h_{K_13}` is certified unconditionally (`GRH=0`) via
         `drafts/poitou_d2_t13_grh0_aggregate.log` (`32/32` GHA shards,
         `MARGIN = +0.187551`, `bad = 0`), paired with
         `drafts/delta_unit_legendre_c13_20261220.log` (`dunit_hi=0`, `EXIT:0`).
         100% of Branch B (`t = 7, 13, 19`) is now `GRH=0`.
       - The earlier local `drafts/t13_coleman_pari.log` conservatively prints
         `GRH=1 (c13_selmer certify=0)`.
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

namespace Wall2GRH0T11T13ColemanBridge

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


theorem dvd_det2_sub {R : Type*} [CommRing R] {m : R}
    {a00 a01 a10 a11 b00 b01 b10 b11 : R}
    (h00 : m ∣ a00 - b00) (h01 : m ∣ a01 - b01)
    (h10 : m ∣ a10 - b10) (h11 : m ∣ a11 - b11) :
    m ∣ (a00 * a11 - a01 * a10) - (b00 * b11 - b01 * b10) := by
  have hd : (a00 * a11 - a01 * a10) - (b00 * b11 - b01 * b10) =
      (a00 - b00) * a11 + b00 * (a11 - b11) - ((a01 - b01) * a10 + b01 * (a10 - b10)) := by ring
  rw [hd]
  exact dvd_sub
    (dvd_add (dvd_mul_of_dvd_left h00 _) (dvd_mul_of_dvd_right h11 _))
    (dvd_add (dvd_mul_of_dvd_left h01 _) (dvd_mul_of_dvd_right h10 _))

theorem dvd_det4_sub {R : Type*} [CommRing R] {m : R}
    {a00 a01 a02 a03 a10 a11 a12 a13 a20 a21 a22 a23 a30 a31 a32 a33 : R}
    {b00 b01 b02 b03 b10 b11 b12 b13 b20 b21 b22 b23 b30 b31 b32 b33 : R}
    (h00 : m ∣ a00 - b00) (h01 : m ∣ a01 - b01) (h02 : m ∣ a02 - b02) (h03 : m ∣ a03 - b03)
    (h10 : m ∣ a10 - b10) (h11 : m ∣ a11 - b11) (h12 : m ∣ a12 - b12) (h13 : m ∣ a13 - b13)
    (h20 : m ∣ a20 - b20) (h21 : m ∣ a21 - b21) (h22 : m ∣ a22 - b22) (h23 : m ∣ a23 - b23)
    (h30 : m ∣ a30 - b30) (h31 : m ∣ a31 - b31) (h32 : m ∣ a32 - b32) (h33 : m ∣ a33 - b33) :
    m ∣ (a00 * det3 a11 a12 a13 a21 a22 a23 a31 a32 a33
        - a01 * det3 a10 a12 a13 a20 a22 a23 a30 a32 a33
        + a02 * det3 a10 a11 a13 a20 a21 a23 a30 a31 a33
        - a03 * det3 a10 a11 a12 a20 a21 a22 a30 a31 a32)
      - (b00 * det3 b11 b12 b13 b21 b22 b23 b31 b32 b33
        - b01 * det3 b10 b12 b13 b20 b22 b23 b30 b32 b33
        + b02 * det3 b10 b11 b13 b20 b21 b23 b30 b31 b33
        - b03 * det3 b10 b11 b12 b20 b21 b22 b30 b31 b32) := by
  have dmul : ∀ x y x' y' : R, m ∣ x - x' → m ∣ y - y' → m ∣ x * y - x' * y' := by
    intro x y x' y' hx hy
    have hxy : x * y - x' * y' = (x - x') * y + x' * (y - y') := by ring
    rw [hxy]; exact dvd_add (dvd_mul_of_dvd_left hx y) (dvd_mul_of_dvd_right hy x')
  have hm0 := dmul _ _ _ _ h00 (dvd_det3_sub h11 h12 h13 h21 h22 h23 h31 h32 h33)
  have hm1 := dmul _ _ _ _ h01 (dvd_det3_sub h10 h12 h13 h20 h22 h23 h30 h32 h33)
  have hm2 := dmul _ _ _ _ h02 (dvd_det3_sub h10 h11 h13 h20 h21 h23 h30 h31 h33)
  have hm3 := dmul _ _ _ _ h03 (dvd_det3_sub h10 h11 h12 h20 h21 h22 h30 h31 h32)
  have hre :
      (a00 * det3 a11 a12 a13 a21 a22 a23 a31 a32 a33
        - a01 * det3 a10 a12 a13 a20 a22 a23 a30 a32 a33
        + a02 * det3 a10 a11 a13 a20 a21 a23 a30 a31 a33
        - a03 * det3 a10 a11 a12 a20 a21 a22 a30 a31 a32)
      - (b00 * det3 b11 b12 b13 b21 b22 b23 b31 b32 b33
        - b01 * det3 b10 b12 b13 b20 b22 b23 b30 b32 b33
        + b02 * det3 b10 b11 b13 b20 b21 b23 b30 b31 b33
        - b03 * det3 b10 b11 b12 b20 b21 b22 b30 b31 b32)
      = (a00 * det3 a11 a12 a13 a21 a22 a23 a31 a32 a33
          - b00 * det3 b11 b12 b13 b21 b22 b23 b31 b32 b33)
        - (a01 * det3 a10 a12 a13 a20 a22 a23 a30 a32 a33
          - b01 * det3 b10 b12 b13 b20 b22 b23 b30 b32 b33)
        + (a02 * det3 a10 a11 a13 a20 a21 a23 a30 a31 a33
          - b02 * det3 b10 b11 b13 b20 b21 b23 b30 b31 b33)
        - (a03 * det3 a10 a11 a12 a20 a21 a22 a30 a31 a32
          - b03 * det3 b10 b11 b12 b20 b21 b22 b30 b31 b32) := by ring
  rw [hre]
  exact dvd_sub (dvd_add (dvd_sub hm0 hm1) hm2) hm3

theorem annihilates_2_all_of_finite_index
    {J : Type*} {p g : ℕ} [Fact p.Prime] [AddCommGroup J]
    (L : J →+ (Fin g → ℚ_[p])) (D : Fin 2 → J)
    (hfin : ∀ x : J, ∃ (n : ℕ) (c : Fin 2 → ℤ), n ≠ 0 ∧ n • x = ∑ i, c i • D i)
    (w : Fin g → ℤ_[p])
    (hw : ∀ i : Fin 2, ∑ k : Fin g, (w k : ℚ_[p]) * L (D i) k = 0) :
    ∀ x : J, ∑ k : Fin g, (w k : ℚ_[p]) * L x k = 0 := by
  let ω : (Fin g → ℚ_[p]) →ₗ[ℚ_[p]] ℚ_[p] :=
    { toFun := fun z => ∑ k : Fin g, (w k : ℚ_[p]) * z k
      map_add' := fun z₁ z₂ => by simp [mul_add, Finset.sum_add_distrib]
      map_smul' := fun r z => by
        simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
        exact Finset.sum_congr rfl fun k _ => by ring }
  exact annihilates_all_of_finite_index (V := Fin g → ℚ_[p]) L 2 D hfin ω hw

theorem dvd_p_of_congr_int {p : ℕ} [Fact p.Prime] {x : ℤ_[p]} {a : ℤ}
    (hcongr : (p : ℤ_[p]) ∣ x - (a : ℤ_[p]))
    (ha : (p : ℤ) ∣ a) : (p : ℤ_[p]) ∣ x := by
  have ha' : (p : ℤ_[p]) ∣ (a : ℤ_[p]) := by
    obtain ⟨q, hq⟩ := ha
    exact ⟨q, by rw [hq]; push_cast; ring⟩
  have := dvd_add hcongr ha'
  simpa using this

theorem strassmann_no_zero_val1_deriv_dvd_p {p : ℕ} [Fact p.Prime]
    {F R : ℤ_[p] → ℤ_[p]} {u₀ d : ℤ_[p]}
    (hF : ∀ w : ℤ_[p], F w = (p : ℤ_[p]) * u₀ + (p : ℤ_[p]) * d * w + (p : ℤ_[p]) ^ 2 * R w)
    (hu₀ : ¬ ((p : ℤ_[p]) ∣ u₀))
    (hd : (p : ℤ_[p]) ∣ d) :
    ∀ w : ℤ_[p], F w ≠ 0 := by
  intro w hw
  rw [hF w] at hw
  obtain ⟨q, hq⟩ := hd
  have hfac : (p : ℤ_[p]) * (u₀ + (p : ℤ_[p]) * (q * w + R w)) = 0 := by
    calc (p : ℤ_[p]) * (u₀ + (p : ℤ_[p]) * (q * w + R w))
        = (p : ℤ_[p]) * u₀ + (p : ℤ_[p]) * ((p : ℤ_[p]) * q) * w + (p : ℤ_[p]) ^ 2 * R w := by
          ring
      _ = (p : ℤ_[p]) * u₀ + (p : ℤ_[p]) * d * w + (p : ℤ_[p]) ^ 2 * R w := by rw [← hq]
      _ = 0 := hw
  have hunit := (mul_eq_zero.mp hfac).resolve_left (prime_cast_ne_zero p)
  apply hu₀
  refine ⟨-(q * w + R w), ?_⟩
  linear_combination hunit

/-! ### Section 4: `t = 11` (`C_11`, genus 10, rank 4, `GRH = 0`, Branch A, `p = 7`, prec `5` matrix / `11` disks)

Honesty note:
- **`GRH=0`**: `2 ∤ h_{K_11}` is certified unconditionally via
  `drafts/poitou_d2_t11_grh0_aggregate.log` (`80/80` GHA shards,
  `MARGIN = +0.128845`, `bad = 0`), paired with
  `drafts/delta_unit_legendre_t11_20261220.log` (`dunit_hi=0`, `EXIT:0`).
  The earlier local `drafts/t11_coleman_pari.log` conservatively prints
  `GRH=1 (t11_selmer certify=0)`.
-/

def f11 (u : ℤ) : ℤ :=
  u ^ 21 + 4 * u ^ 20 + 16 * u ^ 19 + 64 * u ^ 18
    + 256 * u ^ 17 + 1024 * u ^ 16 + 4096 * u ^ 15 + 16384 * u ^ 14
    + 65536 * u ^ 13 + 262144 * u ^ 12 + 1048576 * u ^ 11 + 4194304 * u ^ 10
    + 16777216 * u ^ 9 + 67108864 * u ^ 8 + 268435456 * u ^ 7 + 1073741824 * u ^ 6
    + 4294967296 * u ^ 5 + 17179869184 * u ^ 4 + 68719476736 * u ^ 3 + 274877906944 * u ^ 2
    + 1099511627776 * u + 1099511627776

def f11Q (u : ℚ) : ℚ :=
  u ^ 21 + 4 * u ^ 20 + 16 * u ^ 19 + 64 * u ^ 18
    + 256 * u ^ 17 + 1024 * u ^ 16 + 4096 * u ^ 15 + 16384 * u ^ 14
    + 65536 * u ^ 13 + 262144 * u ^ 12 + 1048576 * u ^ 11 + 4194304 * u ^ 10
    + 16777216 * u ^ 9 + 67108864 * u ^ 8 + 268435456 * u ^ 7 + 1073741824 * u ^ 6
    + 4294967296 * u ^ 5 + 17179869184 * u ^ 4 + 68719476736 * u ^ 3 + 274877906944 * u ^ 2
    + 1099511627776 * u + 1099511627776

def f11Mod (p : ℕ) (u : ZMod p) : ZMod p :=
  u ^ 21 + 4 * u ^ 20 + 16 * u ^ 19 + 64 * u ^ 18
    + 256 * u ^ 17 + 1024 * u ^ 16 + 4096 * u ^ 15 + 16384 * u ^ 14
    + 65536 * u ^ 13 + 262144 * u ^ 12 + 1048576 * u ^ 11 + 4194304 * u ^ 10
    + 16777216 * u ^ 9 + 67108864 * u ^ 8 + 268435456 * u ^ 7 + 1073741824 * u ^ 6
    + 4294967296 * u ^ 5 + 17179869184 * u ^ 4 + 68719476736 * u ^ 3 + 274877906944 * u ^ 2
    + 1099511627776 * u + 1099511627776

theorem f11Q_eq_geomCurveQ (u : ℚ) : f11Q u = geomCurveQ 11 u := by
  unfold f11Q geomCurveQ
  simp only [Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, zero_add]
  norm_num; ring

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
      1099511627776 * b ^ 21 + 1099511627776 * a * b ^ 20 + 274877906944 * a ^ 2 * b ^ 19
        + 68719476736 * a ^ 3 * b ^ 18 + 17179869184 * a ^ 4 * b ^ 17 + 4294967296 * a ^ 5 * b ^ 16
        + 1073741824 * a ^ 6 * b ^ 15 + 268435456 * a ^ 7 * b ^ 14 + 67108864 * a ^ 8 * b ^ 13
        + 16777216 * a ^ 9 * b ^ 12 + 4194304 * a ^ 10 * b ^ 11 + 1048576 * a ^ 11 * b ^ 10
        + 262144 * a ^ 12 * b ^ 9 + 65536 * a ^ 13 * b ^ 8 + 16384 * a ^ 14 * b ^ 7
        + 4096 * a ^ 15 * b ^ 6 + 1024 * a ^ 16 * b ^ 5 + 256 * a ^ 17 * b ^ 4
        + 64 * a ^ 18 * b ^ 3 + 16 * a ^ 19 * b ^ 2 + 4 * a ^ 20 * b
        + a ^ 21 = 0 →
      a = 0 ∧ b = 0 := by decide

/-- **Unconditional**: `f_11(u) ≠ 0` for all `u : ℚ` (no rational Weierstrass points). -/
theorem f11Q_ne_zero (u : ℚ) : f11Q u ≠ 0 := by
  intro hu
  set a : ℤ := u.num
  set b : ℤ := (u.den : ℤ)
  have hbQ_ne : (b : ℚ) ≠ 0 := Int.cast_ne_zero.mpr (Int.natCast_ne_zero.mpr u.den_ne_zero)
  have hu_eq : u = (a : ℚ) / (b : ℚ) := (Rat.num_div_den u).symm
  have hhomQ :
      1099511627776 * (b : ℚ) ^ 21 + 1099511627776 * (a : ℚ) * (b : ℚ) ^ 20 + 274877906944 * (a : ℚ) ^ 2 * (b : ℚ) ^ 19
        + 68719476736 * (a : ℚ) ^ 3 * (b : ℚ) ^ 18 + 17179869184 * (a : ℚ) ^ 4 * (b : ℚ) ^ 17 + 4294967296 * (a : ℚ) ^ 5 * (b : ℚ) ^ 16
        + 1073741824 * (a : ℚ) ^ 6 * (b : ℚ) ^ 15 + 268435456 * (a : ℚ) ^ 7 * (b : ℚ) ^ 14 + 67108864 * (a : ℚ) ^ 8 * (b : ℚ) ^ 13
        + 16777216 * (a : ℚ) ^ 9 * (b : ℚ) ^ 12 + 4194304 * (a : ℚ) ^ 10 * (b : ℚ) ^ 11 + 1048576 * (a : ℚ) ^ 11 * (b : ℚ) ^ 10
        + 262144 * (a : ℚ) ^ 12 * (b : ℚ) ^ 9 + 65536 * (a : ℚ) ^ 13 * (b : ℚ) ^ 8 + 16384 * (a : ℚ) ^ 14 * (b : ℚ) ^ 7
        + 4096 * (a : ℚ) ^ 15 * (b : ℚ) ^ 6 + 1024 * (a : ℚ) ^ 16 * (b : ℚ) ^ 5 + 256 * (a : ℚ) ^ 17 * (b : ℚ) ^ 4
        + 64 * (a : ℚ) ^ 18 * (b : ℚ) ^ 3 + 16 * (a : ℚ) ^ 19 * (b : ℚ) ^ 2 + 4 * (a : ℚ) ^ 20 * (b : ℚ)
        + (a : ℚ) ^ 21 = 0 := by
    rw [hu_eq] at hu; unfold f11Q at hu; field_simp [hbQ_ne] at hu; linarith
  have hhomZ :
      1099511627776 * b ^ 21 + 1099511627776 * a * b ^ 20 + 274877906944 * a ^ 2 * b ^ 19
        + 68719476736 * a ^ 3 * b ^ 18 + 17179869184 * a ^ 4 * b ^ 17 + 4294967296 * a ^ 5 * b ^ 16
        + 1073741824 * a ^ 6 * b ^ 15 + 268435456 * a ^ 7 * b ^ 14 + 67108864 * a ^ 8 * b ^ 13
        + 16777216 * a ^ 9 * b ^ 12 + 4194304 * a ^ 10 * b ^ 11 + 1048576 * a ^ 11 * b ^ 10
        + 262144 * a ^ 12 * b ^ 9 + 65536 * a ^ 13 * b ^ 8 + 16384 * a ^ 14 * b ^ 7
        + 4096 * a ^ 15 * b ^ 6 + 1024 * a ^ 16 * b ^ 5 + 256 * a ^ 17 * b ^ 4
        + 64 * a ^ 18 * b ^ 3 + 16 * a ^ 19 * b ^ 2 + 4 * a ^ 20 * b
        + a ^ 21 = 0 := by
    exact_mod_cast hhomQ
  have hmod7 :
      1099511627776 * (b : ZMod 7) ^ 21 + 1099511627776 * (a : ZMod 7) * (b : ZMod 7) ^ 20 + 274877906944 * (a : ZMod 7) ^ 2 * (b : ZMod 7) ^ 19
        + 68719476736 * (a : ZMod 7) ^ 3 * (b : ZMod 7) ^ 18 + 17179869184 * (a : ZMod 7) ^ 4 * (b : ZMod 7) ^ 17 + 4294967296 * (a : ZMod 7) ^ 5 * (b : ZMod 7) ^ 16
        + 1073741824 * (a : ZMod 7) ^ 6 * (b : ZMod 7) ^ 15 + 268435456 * (a : ZMod 7) ^ 7 * (b : ZMod 7) ^ 14 + 67108864 * (a : ZMod 7) ^ 8 * (b : ZMod 7) ^ 13
        + 16777216 * (a : ZMod 7) ^ 9 * (b : ZMod 7) ^ 12 + 4194304 * (a : ZMod 7) ^ 10 * (b : ZMod 7) ^ 11 + 1048576 * (a : ZMod 7) ^ 11 * (b : ZMod 7) ^ 10
        + 262144 * (a : ZMod 7) ^ 12 * (b : ZMod 7) ^ 9 + 65536 * (a : ZMod 7) ^ 13 * (b : ZMod 7) ^ 8 + 16384 * (a : ZMod 7) ^ 14 * (b : ZMod 7) ^ 7
        + 4096 * (a : ZMod 7) ^ 15 * (b : ZMod 7) ^ 6 + 1024 * (a : ZMod 7) ^ 16 * (b : ZMod 7) ^ 5 + 256 * (a : ZMod 7) ^ 17 * (b : ZMod 7) ^ 4
        + 64 * (a : ZMod 7) ^ 18 * (b : ZMod 7) ^ 3 + 16 * (a : ZMod 7) ^ 19 * (b : ZMod 7) ^ 2 + 4 * (a : ZMod 7) ^ 20 * (b : ZMod 7)
        + (a : ZMod 7) ^ 21 = 0 := by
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

theorem t11_u_mod7_cases :
    ∀ u v : ZMod 7, v ^ 2 = f11Mod 7 u →
      u = 0 ∨ u = 1 ∨ u = 2 ∨ u = 3 ∨ u = 4 := by decide

theorem t11_reduction_u_mod7 {u v : ℚ} (h : v ^ 2 = f11Q u) (hu : ‖(u : ℚ_[7])‖ ≤ 1) :
    ‖(u : ℚ_[7])‖ < 1 ∨ ‖(u : ℚ_[7]) - 1‖ < 1 ∨ ‖(u : ℚ_[7]) - 2‖ < 1 ∨
    ‖(u : ℚ_[7]) - 3‖ < 1 ∨ ‖(u : ℚ_[7]) - 4‖ < 1 := by
  have hf_le : ‖((f11Q u : ℚ) : ℚ_[7])‖ ≤ 1 := by
    rw [f11Q_eq_geomCurveQ]; exact norm_geomCurveQ_le_one (p := 7) 11 hu
  have hv_le : ‖(v : ℚ_[7])‖ ≤ 1 := norm_v_le_one_of_norm_f_le_one h hf_le
  let uz : ℤ_[7] := ⟨(u : ℚ_[7]), hu⟩
  let vz : ℤ_[7] := ⟨(v : ℚ_[7]), hv_le⟩
  have hzv : vz ^ 2 =
      uz ^ 21 + 4 * uz ^ 20 + 16 * uz ^ 19 + 64 * uz ^ 18
    + 256 * uz ^ 17 + 1024 * uz ^ 16 + 4096 * uz ^ 15 + 16384 * uz ^ 14
    + 65536 * uz ^ 13 + 262144 * uz ^ 12 + 1048576 * uz ^ 11 + 4194304 * uz ^ 10
    + 16777216 * uz ^ 9 + 67108864 * uz ^ 8 + 268435456 * uz ^ 7 + 1073741824 * uz ^ 6
    + 4294967296 * uz ^ 5 + 17179869184 * uz ^ 4 + 68719476736 * uz ^ 3 + 274877906944 * uz ^ 2
    + 1099511627776 * uz + 1099511627776 := by
    apply Subtype.ext
    change (v : ℚ_[7]) ^ 2 = _
    have hq := congrArg (fun q : ℚ => (q : ℚ_[7])) h
    unfold f11Q at hq; push_cast at hq ⊢; exact hq
  have hm : (PadicInt.toZMod vz) ^ 2 = f11Mod 7 (PadicInt.toZMod uz) := by
    have := congrArg (PadicInt.toZMod (p := 7)) hzv
    unfold f11Mod; simpa [map_ofNat] using this
  rcases t11_u_mod7_cases _ _ hm with h0 | h1 | h2 | h3 | h4
  · left
    have := (norm_sub_lt_one_iff_toZMod_eq (p := 7) (x := uz) (r := 0)).mpr (by simpa using h0)
    simpa [uz] using this
  · right; left
    have := (norm_sub_lt_one_iff_toZMod_eq (p := 7) (x := uz) (r := 1)).mpr (by simpa using h1)
    simpa [uz] using this
  · right; right; left
    have := (norm_sub_lt_one_iff_toZMod_eq (p := 7) (x := uz) (r := 2)).mpr (by simpa using h2)
    simpa [uz] using this
  · right; right; right; left
    have := (norm_sub_lt_one_iff_toZMod_eq (p := 7) (x := uz) (r := 3)).mpr (by simpa using h3)
    simpa [uz] using this
  · right; right; right; right
    have := (norm_sub_lt_one_iff_toZMod_eq (p := 7) (x := uz) (r := 4)).mpr (by simpa using h4)
    simpa [uz] using this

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

noncomputable def t11_L_witness (i : Fin 4) (j : Fin 10) : ℤ_[7] :=
  ((t11_L i).getD j.val 0 : ℤ_[7])

noncomputable def t11_w_witness (i : Fin 6) (j : Fin 10) : ℤ_[7] :=
  ((t11_w i).getD j.val 0 : ℤ_[7])

def t11_minor_4x4 : ℤ :=
  det4Int
    (3*7 + 7^2 + 4*7^4)           (5*7 + 2*7^2 + 5*7^3 + 3*7^4) (5*7 + 2*7^2 + 3*7^3 + 2*7^4) (3*7^2 + 6*7^3 + 7^4)
    (5*7 + 6*7^2 + 2*7^3 + 3*7^4) (6*7 + 3*7^2 + 6*7^3)         (7 + 3*7^2 + 7^3 + 7^4)       (3*7^2 + 3*7^3 + 6*7^4)
    (4*7^2 + 7^3 + 3*7^4)         (7 + 3*7^2 + 5*7^3 + 3*7^4)   (5*7 + 6*7^2 + 3*7^3 + 7^4)   (6*7 + 4*7^2 + 3*7^4)
    (2*7 + 7^4)                   (4*7 + 5*7^2 + 2*7^3 + 2*7^4) (5*7^3 + 4*7^4)               (5*7^2 + 5*7^3 + 5*7^4)

/-- Exact `4×4` minor on cols `[0..3]` of `[D0, D3, D7, lll11]` has `v_7 = 4`. -/
theorem t11_minor_v7_eq_4 :
    (7 : ℤ) ^ 4 ∣ t11_minor_4x4 ∧ ¬ ((7 : ℤ) ^ 5 ∣ t11_minor_4x4) := by
  unfold t11_minor_4x4 det4Int det3; norm_num

/-- Congruence lift: any `4×10` matrix over `ℤ_[7]` congruent to `t11_L` mod `7^5`
    has nonzero `4×4` minor on cols `[0..3]`. -/
theorem t11_minor_det_ne_zero_of_congr {L : Fin 4 → Fin 10 → ℤ_[7]}
    (hL : ∀ (i : Fin 4) (j : Fin 10), (7 : ℤ_[7]) ^ 5 ∣ L i j - t11_L_witness i j) :
    (L 0 0 * det3 (L 1 1) (L 1 2) (L 1 3) (L 2 1) (L 2 2) (L 2 3) (L 3 1) (L 3 2) (L 3 3)
     - L 0 1 * det3 (L 1 0) (L 1 2) (L 1 3) (L 2 0) (L 2 2) (L 2 3) (L 3 0) (L 3 2) (L 3 3)
     + L 0 2 * det3 (L 1 0) (L 1 1) (L 1 3) (L 2 0) (L 2 1) (L 2 3) (L 3 0) (L 3 1) (L 3 3)
     - L 0 3 * det3 (L 1 0) (L 1 1) (L 1 2) (L 2 0) (L 2 1) (L 2 2) (L 3 0) (L 3 1) (L 3 2)) ≠ 0 := by
  intro hz
  have hdvd := dvd_det4_sub
    (hL 0 0) (hL 0 1) (hL 0 2) (hL 0 3)
    (hL 1 0) (hL 1 1) (hL 1 2) (hL 1 3)
    (hL 2 0) (hL 2 1) (hL 2 2) (hL 2 3)
    (hL 3 0) (hL 3 1) (hL 3 2) (hL 3 3)
  have hcast :
      (t11_L_witness 0 0 * det3 (t11_L_witness 1 1) (t11_L_witness 1 2) (t11_L_witness 1 3)
          (t11_L_witness 2 1) (t11_L_witness 2 2) (t11_L_witness 2 3)
          (t11_L_witness 3 1) (t11_L_witness 3 2) (t11_L_witness 3 3)
       - t11_L_witness 0 1 * det3 (t11_L_witness 1 0) (t11_L_witness 1 2) (t11_L_witness 1 3)
          (t11_L_witness 2 0) (t11_L_witness 2 2) (t11_L_witness 2 3)
          (t11_L_witness 3 0) (t11_L_witness 3 2) (t11_L_witness 3 3)
       + t11_L_witness 0 2 * det3 (t11_L_witness 1 0) (t11_L_witness 1 1) (t11_L_witness 1 3)
          (t11_L_witness 2 0) (t11_L_witness 2 1) (t11_L_witness 2 3)
          (t11_L_witness 3 0) (t11_L_witness 3 1) (t11_L_witness 3 3)
       - t11_L_witness 0 3 * det3 (t11_L_witness 1 0) (t11_L_witness 1 1) (t11_L_witness 1 2)
          (t11_L_witness 2 0) (t11_L_witness 2 1) (t11_L_witness 2 2)
          (t11_L_witness 3 0) (t11_L_witness 3 1) (t11_L_witness 3 2))
      = (t11_minor_4x4 : ℤ_[7]) := by
    simp only [t11_L_witness, t11_L, t11_minor_4x4, det4Int, det3, List.getD_cons_zero,
      List.getD_cons_succ, Fin.val_zero, Fin.val_one, Fin.val_two,
      show ((3 : Fin 10).val) = 3 from rfl]
    push_cast; norm_num
  rw [hcast] at hdvd
  exact not_dvd_pow_of_congr_int hdvd t11_minor_v7_eq_4.2 (by rw [hz]; exact dvd_zero _)

/-- All 24 orthogonality checks `w_i · L_j ≡ 0 (mod 7^5)`. -/
theorem t11_ortho_mod_7_5 :
    ∀ (i : Fin 6) (j : Fin 4), (7 : ℤ) ^ 5 ∣ dotList (t11_w i) (t11_L j) := by
  intro i j; fin_cases i <;> fin_cases j <;> simp [t11_w, t11_L, dotList]

def t11_w1_0 : ℤ := 5 + 2 * 7 + 7 ^ 2
def t11_w6_9 : ℤ := 1

theorem t11_unit_w1_0_int : ¬ ((7 : ℤ) ∣ t11_w1_0) := by unfold t11_w1_0; norm_num
theorem t11_unit_w6_9_int : ¬ ((7 : ℤ) ∣ t11_w6_9) := by unfold t11_w6_9; norm_num

theorem t11_unit_w1_0_witness : ¬ ((7 : ℤ_[7]) ∣ t11_w_witness 0 0) := by
  simpa [t11_w_witness, t11_w, t11_w1_0] using not_dvd_p_of_int_not_dvd t11_unit_w1_0_int

theorem t11_unit_w6_9_witness : ¬ ((7 : ℤ_[7]) ∣ t11_w_witness 5 9) := by
  simpa [t11_w_witness, t11_w, t11_w6_9] using not_dvd_p_of_int_not_dvd t11_unit_w6_9_int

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

theorem t11_p7_disk0_dichotomy {u v : ℚ} (h : v ^ 2 = f11Q u) (hu : ‖(u : ℚ_[7])‖ < 1) :
    (‖(v : ℚ_[7]) - 1048576‖ < 1 ∨ ‖(v : ℚ_[7]) + 1048576‖ < 1) ∧
    ¬ (‖(v : ℚ_[7]) - 1048576‖ < 1 ∧ ‖(v : ℚ_[7]) + 1048576‖ < 1) := by
  have hf : ‖((f11Q u : ℚ) : ℚ_[7]) - ((1048576 : ℤ) : ℚ_[7]) ^ 2‖ < 1 := by
    rw [f11Q_eq_geomCurveQ]
    have h4 : ((1048576 : ℤ) : ℚ_[7]) ^ 2 = (4 : ℚ_[7]) ^ (2 * 11 - 2) := by norm_num
    rw [h4]
    exact norm_geomCurveQ_sub_const_lt_one (p := 7) 11 hu
  exact disk_dichotomy_of_norm_sub_sq_lt_one h hf (by norm_num)

theorem t11_p7_disk1_dichotomy {u v : ℚ} (h : v ^ 2 = f11Q u) (hu : ‖(u : ℚ_[7]) - 1‖ < 1) :
    (‖(v : ℚ_[7]) - 3‖ < 1 ∨ ‖(v : ℚ_[7]) + 3‖ < 1) ∧
    ¬ (‖(v : ℚ_[7]) - 3‖ < 1 ∧ ‖(v : ℚ_[7]) + 3‖ < 1) :=
  geomCurveQ_disk_dichotomy_of_int f11Q_eq_geomCurveQ h hu
    (by unfold f11Q; norm_num) (by unfold f11Q; norm_num) (by norm_num)

theorem t11_p7_disk2_dichotomy {u v : ℚ} (h : v ^ 2 = f11Q u) (hu : ‖(u : ℚ_[7]) - 2‖ < 1) :
    (‖(v : ℚ_[7]) - 3‖ < 1 ∨ ‖(v : ℚ_[7]) + 3‖ < 1) ∧
    ¬ (‖(v : ℚ_[7]) - 3‖ < 1 ∧ ‖(v : ℚ_[7]) + 3‖ < 1) :=
  geomCurveQ_disk_dichotomy_of_int f11Q_eq_geomCurveQ h hu
    (by unfold f11Q; norm_num) (by unfold f11Q; norm_num) (by norm_num)

theorem t11_p7_disk3_dichotomy {u v : ℚ} (h : v ^ 2 = f11Q u) (hu : ‖(u : ℚ_[7]) - 3‖ < 1) :
    (‖(v : ℚ_[7]) - 1‖ < 1 ∨ ‖(v : ℚ_[7]) + 1‖ < 1) ∧
    ¬ (‖(v : ℚ_[7]) - 1‖ < 1 ∧ ‖(v : ℚ_[7]) + 1‖ < 1) :=
  geomCurveQ_disk_dichotomy_of_int f11Q_eq_geomCurveQ h hu
    (by unfold f11Q; norm_num) (by unfold f11Q; norm_num) (by norm_num)

theorem t11_p7_disk4_dichotomy {u v : ℚ} (h : v ^ 2 = f11Q u) (hu : ‖(u : ℚ_[7]) - 4‖ < 1) :
    (‖(v : ℚ_[7]) - 3‖ < 1 ∨ ‖(v : ℚ_[7]) + 3‖ < 1) ∧
    ¬ (‖(v : ℚ_[7]) - 3‖ < 1 ∧ ‖(v : ℚ_[7]) + 3‖ < 1) :=
  geomCurveQ_disk_dichotomy_of_int f11Q_eq_geomCurveQ h hu
    (by unfold f11Q; norm_num) (by unfold f11Q; norm_num) (by norm_num)

noncomputable def diskAff11_7 (u v : ℚ) (_h : v ^ 2 = f11Q u) : T11Disk7 :=
  if ‖(u : ℚ_[7])‖ < 1 then
    if ‖(v : ℚ_[7]) - 1048576‖ < 1 then T11Disk7.zeroPos else T11Disk7.zeroNeg
  else if ‖(u : ℚ_[7]) - 1‖ < 1 then
    if ‖(v : ℚ_[7]) - 3‖ < 1 then T11Disk7.onePos else T11Disk7.oneNeg
  else if ‖(u : ℚ_[7]) - 2‖ < 1 then
    if ‖(v : ℚ_[7]) - 3‖ < 1 then T11Disk7.twoPos else T11Disk7.twoNeg
  else if ‖(u : ℚ_[7]) - 3‖ < 1 then
    if ‖(v : ℚ_[7]) - 1‖ < 1 then T11Disk7.threePos else T11Disk7.threeNeg
  else if ‖(u : ℚ_[7]) - 4‖ < 1 then
    if ‖(v : ℚ_[7]) - 3‖ < 1 then T11Disk7.fourPos else T11Disk7.fourNeg
  else T11Disk7.inf

theorem diskAff11_7_ne_inf_of_norm_le_one {u v : ℚ} (h : v ^ 2 = f11Q u)
    (hu : ‖(u : ℚ_[7])‖ ≤ 1) : diskAff11_7 u v h ≠ T11Disk7.inf := by
  unfold diskAff11_7
  rcases t11_reduction_u_mod7 h hu with h0 | h1 | h2 | h3 | h4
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
  · by_cases h0 : ‖(u : ℚ_[7])‖ < 1
    · rw [ite_eq_left h0]; split_ifs <;> decide
    · by_cases h1 : ‖(u : ℚ_[7]) - 1‖ < 1
      · rw [ite_eq_right h0, ite_eq_left h1]; split_ifs <;> decide
      · by_cases h2 : ‖(u : ℚ_[7]) - 2‖ < 1
        · rw [ite_eq_right h0, ite_eq_right h1, ite_eq_left h2]; split_ifs <;> decide
        · by_cases h3 : ‖(u : ℚ_[7]) - 3‖ < 1
          · rw [ite_eq_right h0, ite_eq_right h1, ite_eq_right h2, ite_eq_left h3]; split_ifs <;> decide
          · rw [ite_eq_right h0, ite_eq_right h1, ite_eq_right h2, ite_eq_right h3, ite_eq_left h4]; split_ifs <;> decide

theorem diskAff11_7_eq_zeroPos_implies {u v : ℚ} (h : v ^ 2 = f11Q u)
    (hd : diskAff11_7 u v h = T11Disk7.zeroPos) :
    ‖(u : ℚ_[7])‖ < 1 ∧ ‖(v : ℚ_[7]) - 1048576‖ < 1 := by
  unfold diskAff11_7 at hd
  by_cases hu : ‖(u : ℚ_[7])‖ < 1
  · rw [ite_eq_left hu] at hd
    by_cases hv : ‖(v : ℚ_[7]) - 1048576‖ < 1
    · exact ⟨hu, hv⟩
    · rw [ite_eq_right hv] at hd; cases hd
  · rw [ite_eq_right hu] at hd; split_ifs at hd

theorem diskAff11_7_eq_zeroNeg_implies {u v : ℚ} (h : v ^ 2 = f11Q u)
    (hd : diskAff11_7 u v h = T11Disk7.zeroNeg) :
    ‖(u : ℚ_[7])‖ < 1 ∧ ‖(v : ℚ_[7]) + 1048576‖ < 1 := by
  unfold diskAff11_7 at hd
  by_cases hu : ‖(u : ℚ_[7])‖ < 1
  · rw [ite_eq_left hu] at hd
    by_cases hv : ‖(v : ℚ_[7]) - 1048576‖ < 1
    · rw [ite_eq_left hv] at hd; cases hd
    · exact ⟨hu, (t11_p7_disk0_dichotomy h hu).1.resolve_left hv⟩
  · rw [ite_eq_right hu] at hd; split_ifs at hd

noncomputable def w_pos11 (u _v : ℚ) (_h : _v ^ 2 = f11Q u) : ℤ_[7] := uniformizerP 7 0 u
noncomputable def w_neg11 (u _v : ℚ) (_h : _v ^ 2 = f11Q u) : ℤ_[7] := uniformizerP 7 0 u
noncomputable def w_1_11  (u _v : ℚ) (_h : _v ^ 2 = f11Q u) : ℤ_[7] := uniformizerP 7 1 u
noncomputable def w_2_11  (u _v : ℚ) (_h : _v ^ 2 = f11Q u) : ℤ_[7] := uniformizerP 7 2 u
noncomputable def w_3_11  (u _v : ℚ) (_h : _v ^ 2 = f11Q u) : ℤ_[7] := uniformizerP 7 3 u
noncomputable def w_4_11  (u _v : ℚ) (_h : _v ^ 2 = f11Q u) : ℤ_[7] := uniformizerP 7 4 u

theorem u_eq_zero_of_w_pos11_zero (u v : ℚ) (h : v ^ 2 = f11Q u)
    (hd : diskAff11_7 u v h = T11Disk7.zeroPos) (hw : w_pos11 u v h = 0) : u = 0 :=
  u_eq_zero_of_uniformizerP_zero (diskAff11_7_eq_zeroPos_implies h hd).1 hw

theorem u_eq_zero_of_w_neg11_zero (u v : ℚ) (h : v ^ 2 = f11Q u)
    (hd : diskAff11_7 u v h = T11Disk7.zeroNeg) (hw : w_neg11 u v h = 0) : u = 0 :=
  u_eq_zero_of_uniformizerP_zero (diskAff11_7_eq_zeroNeg_implies h hd).1 hw

noncomputable def omega11_pos (i : Fin 10) : ℕ → ℤ_[7] := omegaPosG 7 (by decide) 11 i.val
noncomputable def omega11_neg (i : Fin 10) : ℕ → ℤ_[7] := omegaNegG 7 (by decide) 11 i.val

theorem omega11_pos_eval_zero (w : Fin 10 → ℤ_[7]) :
    ∑ i : Fin 10, w i * omega11_pos i 0 = w 0 := by
  rw [Finset.sum_eq_single 0]
  · simp [omega11_pos, omegaPosG_zero_zero 7 (by decide) 11]
  · intro i _ hi
    have hpos : 0 < i.val := Nat.pos_of_ne_zero (fun h => hi (Fin.ext h))
    rw [omega11_pos, omegaPosG_pos_zero 7 (by decide) 11 hpos, mul_zero]
  · intro h0; exact absurd (Finset.mem_univ 0) h0

theorem omega11_neg_eval_zero (w : Fin 10 → ℤ_[7]) :
    ∑ i : Fin 10, w i * omega11_neg i 0 = -w 0 := by
  rw [Finset.sum_eq_single 0]
  · simp [omega11_neg, omegaNegG_zero_zero 7 (by decide) 11]
  · intro i _ hi
    have hpos : 0 < i.val := Nat.pos_of_ne_zero (fun h => hi (Fin.ext h))
    rw [omega11_neg, omegaNegG_pos_zero 7 (by decide) 11 hpos, mul_zero]
  · intro h0; exact absurd (Finset.mem_univ 0) h0

/-- Verbatim copy of `Wall2T9T10T11ColemanCert.T11ColemanCertP7` (using our `T11Disk7`). -/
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

/-- Minimal irreducible Mathlib-missing AG interface for `t = 11`, `p = 7`, `GRH = 0`
(Branch A, genus 10, rank 4). Discharges disk assignment, `𝔽_7` reduction, uniformizers,
all `(0, ±1048576)` binomial power-series `F_pos/R_pos/F_neg/R_neg`, AND all shifted
`F_shift`/`R_tiny_divP` involution-symmetric Strassmann fields on `(1, ±3)`, `(2, ±3)`,
`(3, ±1)`, `(4, ±3)`. -/
structure T11MinimalAGInterfaceP7 where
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
  /-- Since `C_11(𝔽_7)` only has `u ∈ {0, 1, 2, 3, 4}`, ruling out `disk(∞)` suffices unconditionally! -/
  mw_sieve_not_inf : ∀ (u v : ℚ), v ^ 2 = f11Q u → ‖(u : ℚ_[7])‖ ≤ 1
  local_match_pos : ∀ (u v : ℚ) (h : v ^ 2 = f11Q u),
    diskAff11_7 u v h = T11Disk7.zeroPos →
    (1048576 : ℚ_[7]) * (∑ k : Fin 10, (w1 k : ℚ_[7]) * L (ajAff u v h) k) =
      ∑ k : Fin 10, (w1 k : ℚ_[7]) * tinyIntegral (omega11_pos k) (w_pos11 u v h)
  local_match_neg : ∀ (u v : ℚ) (h : v ^ 2 = f11Q u),
    diskAff11_7 u v h = T11Disk7.zeroNeg →
    (1048576 : ℚ_[7]) * (∑ k : Fin 10, (w1 k : ℚ_[7]) * L (ajAff u v h) k) =
      ∑ k : Fin 10, (w1 k : ℚ_[7]) * tinyIntegral (omega11_neg k) (w_neg11 u v h)
  -- Local series on `(1, ±3)` (single w4, involution-symmetric)
  u0_1 : ℤ_[7]
  d_1 : ℤ_[7]
  hu0_1 : (7 : ℤ_[7]) ∣ u0_1 - (t11_u0_disk1 : ℤ_[7])
  hd_1 : (7 : ℤ_[7]) ∣ d_1 - (t11_d_disk1 : ℤ_[7])
  c_1 : ℕ → ℤ_[7]
  hc_1_0 : c_1 0 = d_1
  local_match_1p : ∀ u v h, diskAff11_7 u v h = T11Disk7.onePos →
    ∃ s : ℚ_[7], s ≠ 0 ∧
      s * (∑ k : Fin 10, (w4 k : ℚ_[7]) * L (ajAff u v h) k) =
        ((7 : ℤ_[7]) * u0_1 : ℚ_[7]) + tinyIntegral c_1 (w_1_11 u v h)
  local_match_1n : ∀ u v h, diskAff11_7 u v h = T11Disk7.oneNeg →
    ∃ s : ℚ_[7], s ≠ 0 ∧
      s * (∑ k : Fin 10, (w4 k : ℚ_[7]) * L (ajAff u v h) k) =
        ((7 : ℤ_[7]) * u0_1 : ℚ_[7]) + tinyIntegral c_1 (-(w_1_11 u v h))
  -- Local series on `(2, ±3)` (single w1, involution-symmetric)
  u0_2 : ℤ_[7]
  d_2 : ℤ_[7]
  hu0_2 : (7 : ℤ_[7]) ∣ u0_2 - (t11_u0_disk2 : ℤ_[7])
  hd_2 : (7 : ℤ_[7]) ∣ d_2 - (t11_d_disk2 : ℤ_[7])
  c_2 : ℕ → ℤ_[7]
  hc_2_0 : c_2 0 = d_2
  local_match_2p : ∀ u v h, diskAff11_7 u v h = T11Disk7.twoPos →
    ∃ s : ℚ_[7], s ≠ 0 ∧
      s * (∑ k : Fin 10, (w1 k : ℚ_[7]) * L (ajAff u v h) k) =
        ((7 : ℤ_[7]) * u0_2 : ℚ_[7]) + tinyIntegral c_2 (w_2_11 u v h)
  local_match_2n : ∀ u v h, diskAff11_7 u v h = T11Disk7.twoNeg →
    ∃ s : ℚ_[7], s ≠ 0 ∧
      s * (∑ k : Fin 10, (w1 k : ℚ_[7]) * L (ajAff u v h) k) =
        ((7 : ℤ_[7]) * u0_2 : ℚ_[7]) + tinyIntegral c_2 (-(w_2_11 u v h))
  -- Local series on `(3, ±1)` (2-diff det (w1, w2), involution-symmetric)
  a0_3 : ℤ_[7]
  b0_3 : ℤ_[7]
  d1_3 : ℤ_[7]
  d2_3 : ℤ_[7]
  ha0_3 : (7 : ℤ_[7]) ∣ a0_3 - (t11_a0_disk3 : ℤ_[7])
  hb0_3 : (7 : ℤ_[7]) ∣ b0_3 - (t11_b0_disk3 : ℤ_[7])
  hd1_3 : (7 : ℤ_[7]) ∣ d1_3 - (t11_d1_disk3 : ℤ_[7])
  hd2_3 : (7 : ℤ_[7]) ∣ d2_3 - (t11_d2_disk3 : ℤ_[7])
  cA_3 : ℕ → ℤ_[7]
  cB_3 : ℕ → ℤ_[7]
  hcA_3_0 : cA_3 0 = d1_3
  hcB_3_0 : cB_3 0 = d2_3
  local_match_3p : ∀ u v h, diskAff11_7 u v h = T11Disk7.threePos →
    ∃ s : ℚ_[7], s ≠ 0 ∧
      s * (∑ k : Fin 10, (w1 k : ℚ_[7]) * L (ajAff u v h) k) =
        ((7 : ℤ_[7]) * a0_3 : ℚ_[7]) + tinyIntegral cA_3 (w_3_11 u v h) ∧
      s * (∑ k : Fin 10, (w2 k : ℚ_[7]) * L (ajAff u v h) k) =
        ((7 : ℤ_[7]) * b0_3 : ℚ_[7]) + tinyIntegral cB_3 (w_3_11 u v h)
  local_match_3n : ∀ u v h, diskAff11_7 u v h = T11Disk7.threeNeg →
    ∃ s : ℚ_[7], s ≠ 0 ∧
      s * (∑ k : Fin 10, (w1 k : ℚ_[7]) * L (ajAff u v h) k) =
        ((7 : ℤ_[7]) * a0_3 : ℚ_[7]) + tinyIntegral cA_3 (-(w_3_11 u v h)) ∧
      s * (∑ k : Fin 10, (w2 k : ℚ_[7]) * L (ajAff u v h) k) =
        ((7 : ℤ_[7]) * b0_3 : ℚ_[7]) + tinyIntegral cB_3 (-(w_3_11 u v h))
  -- Local series on `(4, ±3)` (2-diff det (w1, w2), involution-symmetric)
  a0_4 : ℤ_[7]
  b0_4 : ℤ_[7]
  d1_4 : ℤ_[7]
  d2_4 : ℤ_[7]
  ha0_4 : (7 : ℤ_[7]) ∣ a0_4 - (t11_a0_disk4 : ℤ_[7])
  hb0_4 : (7 : ℤ_[7]) ∣ b0_4 - (t11_b0_disk4 : ℤ_[7])
  hd1_4 : (7 : ℤ_[7]) ∣ d1_4 - (t11_d1_disk4 : ℤ_[7])
  hd2_4 : (7 : ℤ_[7]) ∣ d2_4 - (t11_d2_disk4 : ℤ_[7])
  cA_4 : ℕ → ℤ_[7]
  cB_4 : ℕ → ℤ_[7]
  hcA_4_0 : cA_4 0 = d1_4
  hcB_4_0 : cB_4 0 = d2_4
  local_match_4p : ∀ u v h, diskAff11_7 u v h = T11Disk7.fourPos →
    ∃ s : ℚ_[7], s ≠ 0 ∧
      s * (∑ k : Fin 10, (w1 k : ℚ_[7]) * L (ajAff u v h) k) =
        ((7 : ℤ_[7]) * a0_4 : ℚ_[7]) + tinyIntegral cA_4 (w_4_11 u v h) ∧
      s * (∑ k : Fin 10, (w2 k : ℚ_[7]) * L (ajAff u v h) k) =
        ((7 : ℤ_[7]) * b0_4 : ℚ_[7]) + tinyIntegral cB_4 (w_4_11 u v h)
  local_match_4n : ∀ u v h, diskAff11_7 u v h = T11Disk7.fourNeg →
    ∃ s : ℚ_[7], s ≠ 0 ∧
      s * (∑ k : Fin 10, (w1 k : ℚ_[7]) * L (ajAff u v h) k) =
        ((7 : ℤ_[7]) * a0_4 : ℚ_[7]) + tinyIntegral cA_4 (-(w_4_11 u v h)) ∧
      s * (∑ k : Fin 10, (w2 k : ℚ_[7]) * L (ajAff u v h) k) =
        ((7 : ℤ_[7]) * b0_4 : ℚ_[7]) + tinyIntegral cB_4 (-(w_4_11 u v h))

attribute [instance] T11MinimalAGInterfaceP7.instAddCommGroup

noncomputable def T11MinimalAGInterfaceP7.toColemanCertP7
    (m : T11MinimalAGInterfaceP7) : T11ColemanCertP7 where
  J := m.J; D := m.D; L := m.L; finite_index := m.finite_index
  w1 := m.w1; w2 := m.w2; w4 := m.w4; hw1_0_congr := m.hw1_0_congr
  ann1 := m.ann1; ann2 := m.ann2; ann4 := m.ann4; ajAff := m.ajAff
  diskAff := diskAff11_7
  not_inf_of_affine := fun u v h => diskAff11_7_ne_inf_of_norm_le_one h (m.mw_sieve_not_inf u v h)
  F_pos := F_tiny (by norm_num) (fun k => ∑ j : Fin 10, m.w1 j * omega11_pos j k)
  R_pos := R_tiny (by norm_num) (fun k => ∑ j : Fin 10, m.w1 j * omega11_pos j k)
  hF_pos_0 := F_tiny_zero (by norm_num) _
  hF_pos_eq := fun w => by simp [F_tiny, omega11_pos_eval_zero]
  hR_pos_dvd := R_tiny_dvd (by norm_num) _
  w_pos := w_pos11
  w_pos_zero := by
    intro u v h hd hann
    apply F_tiny_eq_zero_of_tinyIntegral_eq_zero (by norm_num)
    rw [tinyIntegral_finset_sum (by norm_num) Finset.univ m.w1 omega11_pos,
      ← m.local_match_pos u v h hd, hann, mul_zero]
  u_zero_pos := u_eq_zero_of_w_pos11_zero
  F_neg := F_tiny (by norm_num) (fun k => ∑ j : Fin 10, m.w1 j * omega11_neg j k)
  R_neg := R_tiny (by norm_num) (fun k => ∑ j : Fin 10, m.w1 j * omega11_neg j k)
  hF_neg_0 := F_tiny_zero (by norm_num) _
  hF_neg_eq := fun w => by simp [F_tiny, omega11_neg_eval_zero]
  hR_neg_dvd := R_tiny_dvd (by norm_num) _
  w_neg := w_neg11
  w_neg_zero := by
    intro u v h hd hann
    apply F_tiny_eq_zero_of_tinyIntegral_eq_zero (by norm_num)
    rw [tinyIntegral_finset_sum (by norm_num) Finset.univ m.w1 omega11_neg,
      ← m.local_match_neg u v h hd, hann, mul_zero]
  u_zero_neg := u_eq_zero_of_w_neg11_zero
  u0_1 := m.u0_1; d_1 := m.d_1; hu0_1 := m.hu0_1; hd_1 := m.hd_1
  F_1p := F_shift (by norm_num) ((7 : ℤ_[7]) * m.u0_1) m.c_1
  R_1p := R_tiny_divP (by norm_num) m.c_1
  hF_1p := fun w => by
    have h := F_shift_eq_p_mul (p := 7) (by norm_num) m.u0_1 m.c_1 w
    rw [m.hc_1_0] at h; simpa using h
  F_1n := fun w => -F_shift (by norm_num) ((7 : ℤ_[7]) * m.u0_1) m.c_1 (-w)
  R_1n := fun w => -R_tiny_divP (by norm_num) m.c_1 (-w)
  hF_1n := fun w => by
    have h := neg_F_shift_eq_p_mul (p := 7) (by norm_num) m.u0_1 m.c_1 w
    rw [m.hc_1_0] at h; simpa using h
  w_1 := w_1_11
  w_1p_zero := by
    intro u v h hd hann
    obtain ⟨s, _, hm⟩ := m.local_match_1p u v h hd
    exact F_shift_eq_zero_of_add_tinyIntegral_eq_zero (by norm_num)
      (by push_cast; rw [← hm, hann, mul_zero])
  w_1n_zero := by
    intro u v h hd hann
    obtain ⟨s, _, hm⟩ := m.local_match_1n u v h hd
    exact neg_eq_zero.mpr (F_shift_eq_zero_of_add_tinyIntegral_eq_zero (by norm_num)
      (by push_cast; rw [← hm, hann, mul_zero]))
  u0_2 := m.u0_2; d_2 := m.d_2; hu0_2 := m.hu0_2; hd_2 := m.hd_2
  F_2p := F_shift (by norm_num) ((7 : ℤ_[7]) * m.u0_2) m.c_2
  R_2p := R_tiny_divP (by norm_num) m.c_2
  hF_2p := fun w => by
    have h := F_shift_eq_p_mul (p := 7) (by norm_num) m.u0_2 m.c_2 w
    rw [m.hc_2_0] at h; simpa using h
  F_2n := fun w => -F_shift (by norm_num) ((7 : ℤ_[7]) * m.u0_2) m.c_2 (-w)
  R_2n := fun w => -R_tiny_divP (by norm_num) m.c_2 (-w)
  hF_2n := fun w => by
    have h := neg_F_shift_eq_p_mul (p := 7) (by norm_num) m.u0_2 m.c_2 w
    rw [m.hc_2_0] at h; simpa using h
  w_2 := w_2_11
  w_2p_zero := by
    intro u v h hd hann
    obtain ⟨s, _, hm⟩ := m.local_match_2p u v h hd
    exact F_shift_eq_zero_of_add_tinyIntegral_eq_zero (by norm_num)
      (by push_cast; rw [← hm, hann, mul_zero])
  w_2n_zero := by
    intro u v h hd hann
    obtain ⟨s, _, hm⟩ := m.local_match_2n u v h hd
    exact neg_eq_zero.mpr (F_shift_eq_zero_of_add_tinyIntegral_eq_zero (by norm_num)
      (by push_cast; rw [← hm, hann, mul_zero]))
  a0_3 := m.a0_3; b0_3 := m.b0_3; d1_3 := m.d1_3; d2_3 := m.d2_3
  ha0_3 := m.ha0_3; hb0_3 := m.hb0_3; hd1_3 := m.hd1_3; hd2_3 := m.hd2_3
  FA_3p := F_shift (by norm_num) ((7 : ℤ_[7]) * m.a0_3) m.cA_3
  FB_3p := F_shift (by norm_num) ((7 : ℤ_[7]) * m.b0_3) m.cB_3
  RA_3p := R_tiny_divP (by norm_num) m.cA_3
  RB_3p := R_tiny_divP (by norm_num) m.cB_3
  hFA_3p := fun w => by
    have h := F_shift_eq_p_mul (p := 7) (by norm_num) m.a0_3 m.cA_3 w
    rw [m.hcA_3_0] at h; simpa using h
  hFB_3p := fun w => by
    have h := F_shift_eq_p_mul (p := 7) (by norm_num) m.b0_3 m.cB_3 w
    rw [m.hcB_3_0] at h; simpa using h
  FA_3n := fun w => -F_shift (by norm_num) ((7 : ℤ_[7]) * m.a0_3) m.cA_3 (-w)
  FB_3n := fun w => -F_shift (by norm_num) ((7 : ℤ_[7]) * m.b0_3) m.cB_3 (-w)
  RA_3n := fun w => -R_tiny_divP (by norm_num) m.cA_3 (-w)
  RB_3n := fun w => -R_tiny_divP (by norm_num) m.cB_3 (-w)
  hFA_3n := fun w => by
    have h := neg_F_shift_eq_p_mul (p := 7) (by norm_num) m.a0_3 m.cA_3 w
    rw [m.hcA_3_0] at h; simpa using h
  hFB_3n := fun w => by
    have h := neg_F_shift_eq_p_mul (p := 7) (by norm_num) m.b0_3 m.cB_3 w
    rw [m.hcB_3_0] at h; simpa using h
  w_3 := w_3_11
  w_3p_zero := by
    intro u v h hd hann1 hann2
    obtain ⟨s, _, hm1, hm2⟩ := m.local_match_3p u v h hd
    exact ⟨F_shift_eq_zero_of_add_tinyIntegral_eq_zero (by norm_num)
            (by push_cast; rw [← hm1, hann1, mul_zero]),
           F_shift_eq_zero_of_add_tinyIntegral_eq_zero (by norm_num)
            (by push_cast; rw [← hm2, hann2, mul_zero])⟩
  w_3n_zero := by
    intro u v h hd hann1 hann2
    obtain ⟨s, _, hm1, hm2⟩ := m.local_match_3n u v h hd
    exact ⟨neg_eq_zero.mpr (F_shift_eq_zero_of_add_tinyIntegral_eq_zero (by norm_num)
            (by push_cast; rw [← hm1, hann1, mul_zero])),
           neg_eq_zero.mpr (F_shift_eq_zero_of_add_tinyIntegral_eq_zero (by norm_num)
            (by push_cast; rw [← hm2, hann2, mul_zero]))⟩
  a0_4 := m.a0_4; b0_4 := m.b0_4; d1_4 := m.d1_4; d2_4 := m.d2_4
  ha0_4 := m.ha0_4; hb0_4 := m.hb0_4; hd1_4 := m.hd1_4; hd2_4 := m.hd2_4
  FA_4p := F_shift (by norm_num) ((7 : ℤ_[7]) * m.a0_4) m.cA_4
  FB_4p := F_shift (by norm_num) ((7 : ℤ_[7]) * m.b0_4) m.cB_4
  RA_4p := R_tiny_divP (by norm_num) m.cA_4
  RB_4p := R_tiny_divP (by norm_num) m.cB_4
  hFA_4p := fun w => by
    have h := F_shift_eq_p_mul (p := 7) (by norm_num) m.a0_4 m.cA_4 w
    rw [m.hcA_4_0] at h; simpa using h
  hFB_4p := fun w => by
    have h := F_shift_eq_p_mul (p := 7) (by norm_num) m.b0_4 m.cB_4 w
    rw [m.hcB_4_0] at h; simpa using h
  FA_4n := fun w => -F_shift (by norm_num) ((7 : ℤ_[7]) * m.a0_4) m.cA_4 (-w)
  FB_4n := fun w => -F_shift (by norm_num) ((7 : ℤ_[7]) * m.b0_4) m.cB_4 (-w)
  RA_4n := fun w => -R_tiny_divP (by norm_num) m.cA_4 (-w)
  RB_4n := fun w => -R_tiny_divP (by norm_num) m.cB_4 (-w)
  hFA_4n := fun w => by
    have h := neg_F_shift_eq_p_mul (p := 7) (by norm_num) m.a0_4 m.cA_4 w
    rw [m.hcA_4_0] at h; simpa using h
  hFB_4n := fun w => by
    have h := neg_F_shift_eq_p_mul (p := 7) (by norm_num) m.b0_4 m.cB_4 w
    rw [m.hcB_4_0] at h; simpa using h
  w_4 := w_4_11
  w_4p_zero := by
    intro u v h hd hann1 hann2
    obtain ⟨s, _, hm1, hm2⟩ := m.local_match_4p u v h hd
    exact ⟨F_shift_eq_zero_of_add_tinyIntegral_eq_zero (by norm_num)
            (by push_cast; rw [← hm1, hann1, mul_zero]),
           F_shift_eq_zero_of_add_tinyIntegral_eq_zero (by norm_num)
            (by push_cast; rw [← hm2, hann2, mul_zero])⟩
  w_4n_zero := by
    intro u v h hd hann1 hann2
    obtain ⟨s, _, hm1, hm2⟩ := m.local_match_4n u v h hd
    exact ⟨neg_eq_zero.mpr (F_shift_eq_zero_of_add_tinyIntegral_eq_zero (by norm_num)
            (by push_cast; rw [← hm1, hann1, mul_zero])),
           neg_eq_zero.mpr (F_shift_eq_zero_of_add_tinyIntegral_eq_zero (by norm_num)
            (by push_cast; rw [← hm2, hann2, mul_zero]))⟩

theorem t11_p7_C11_affine_u_eq_zero_of_minimal_ag (m : T11MinimalAGInterfaceP7)
    (u v : ℚ) (h : v ^ 2 = f11Q u) : u = 0 := by
  let cert := m.toColemanCertP7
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

theorem t11_p7_no_pos_goormaghtigh_of_minimal_ag (m : T11MinimalAGInterfaceP7)
    {x y : ℕ} (hy : 0 < y) (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 22, y ^ i) : False :=
  no_t11_goormaghtigh_of_C11_affine (t11_p7_C11_affine_u_eq_zero_of_minimal_ag m) hy h

theorem t11_p7_no_raw_of_minimal_ag (m : T11MinimalAGInterfaceP7)
    {x y : ℕ} (hy : 2 ≤ y) (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 22 - 1) : False :=
  no_t11_raw_of_C11_affine (t11_p7_C11_affine_u_eq_zero_of_minimal_ag m) hy h

/-! ### Section 5: `t = 13` (`C_13`, genus 12, rank 2, `GRH = 0`, Branch B, `p = 7`, prec `4` matrix / `8` disks)

Honesty note:
- **`GRH=0`**: `2 ∤ h_{K_13}` is certified unconditionally via
  `drafts/poitou_d2_t13_grh0_aggregate.log` (`32/32` GHA shards,
  `MARGIN = +0.187551`, `bad = 0`), paired with
  `drafts/delta_unit_legendre_c13_20261220.log` (`dunit_hi=0`, `EXIT:0`).
  100% of Branch B (`t = 7, 13, 19`) is now `GRH=0`.
- The earlier local `drafts/t13_coleman_pari.log` conservatively prints
  `GRH=1 (c13_selmer certify=0)`.
-/

def f13 (u : ℤ) : ℤ :=
  u ^ 25 + 4 * u ^ 24 + 16 * u ^ 23 + 64 * u ^ 22
    + 256 * u ^ 21 + 1024 * u ^ 20 + 4096 * u ^ 19 + 16384 * u ^ 18
    + 65536 * u ^ 17 + 262144 * u ^ 16 + 1048576 * u ^ 15 + 4194304 * u ^ 14
    + 16777216 * u ^ 13 + 67108864 * u ^ 12 + 268435456 * u ^ 11 + 1073741824 * u ^ 10
    + 4294967296 * u ^ 9 + 17179869184 * u ^ 8 + 68719476736 * u ^ 7 + 274877906944 * u ^ 6
    + 1099511627776 * u ^ 5 + 4398046511104 * u ^ 4 + 17592186044416 * u ^ 3 + 70368744177664 * u ^ 2
    + 281474976710656 * u + 281474976710656

def f13Q (u : ℚ) : ℚ :=
  u ^ 25 + 4 * u ^ 24 + 16 * u ^ 23 + 64 * u ^ 22
    + 256 * u ^ 21 + 1024 * u ^ 20 + 4096 * u ^ 19 + 16384 * u ^ 18
    + 65536 * u ^ 17 + 262144 * u ^ 16 + 1048576 * u ^ 15 + 4194304 * u ^ 14
    + 16777216 * u ^ 13 + 67108864 * u ^ 12 + 268435456 * u ^ 11 + 1073741824 * u ^ 10
    + 4294967296 * u ^ 9 + 17179869184 * u ^ 8 + 68719476736 * u ^ 7 + 274877906944 * u ^ 6
    + 1099511627776 * u ^ 5 + 4398046511104 * u ^ 4 + 17592186044416 * u ^ 3 + 70368744177664 * u ^ 2
    + 281474976710656 * u + 281474976710656

def f13Mod (p : ℕ) (u : ZMod p) : ZMod p :=
  u ^ 25 + 4 * u ^ 24 + 16 * u ^ 23 + 64 * u ^ 22
    + 256 * u ^ 21 + 1024 * u ^ 20 + 4096 * u ^ 19 + 16384 * u ^ 18
    + 65536 * u ^ 17 + 262144 * u ^ 16 + 1048576 * u ^ 15 + 4194304 * u ^ 14
    + 16777216 * u ^ 13 + 67108864 * u ^ 12 + 268435456 * u ^ 11 + 1073741824 * u ^ 10
    + 4294967296 * u ^ 9 + 17179869184 * u ^ 8 + 68719476736 * u ^ 7 + 274877906944 * u ^ 6
    + 1099511627776 * u ^ 5 + 4398046511104 * u ^ 4 + 17592186044416 * u ^ 3 + 70368744177664 * u ^ 2
    + 281474976710656 * u + 281474976710656

theorem f13Q_eq_geomCurveQ (u : ℚ) : f13Q u = geomCurveQ 13 u := by
  unfold f13Q geomCurveQ
  simp only [Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, zero_add]
  norm_num; ring

theorem t13_goormaghtigh_to_C13 {x y : ℤ}
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 26, y ^ i) :
    (16777216 * (2 * x + 1)) ^ 2 = f13 (4 * y) := by
  simp only [Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, zero_add] at h
  unfold f13
  linear_combination 1125899906842624 * h

theorem t13_goormaghtigh_to_C13_Q {x y : ℕ}
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 26, y ^ i) :
    ((16777216 * (2 * (x : ℤ) + 1) : ℤ) : ℚ) ^ 2 = f13Q ((4 * (y : ℤ) : ℤ) : ℚ) := by
  have hz : (x : ℤ) ^ 2 + (x : ℤ) + 1 = ∑ i ∈ Finset.range 26, (y : ℤ) ^ i := by
    exact_mod_cast h
  have hq := congrArg (fun z : ℤ => (z : ℚ)) (t13_goormaghtigh_to_C13 hz)
  unfold f13 at hq; unfold f13Q
  simpa using hq

theorem known_affine_pts_on_C13 : f13 0 = 16777216 ^ 2 ∧ f13 0 = (-16777216) ^ 2 := by
  unfold f13; norm_num

theorem no_t13_goormaghtigh_of_C13_affine
    (hC13 : ∀ u v : ℚ, v ^ 2 = f13Q u → u = 0)
    {x y : ℕ} (hy : 0 < y)
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 26, y ^ i) : False := by
  have hu0 : ((4 * (y : ℤ) : ℤ) : ℚ) = 0 := hC13 _ _ (t13_goormaghtigh_to_C13_Q h)
  have hy0 : (y : ℚ) = 0 := by
    have : (4 : ℚ) * (y : ℚ) = 0 := by simpa using hu0
    linarith
  exact (Nat.cast_ne_zero.mpr (Nat.ne_of_gt hy)) hy0

theorem no_t13_raw_of_C13_affine
    (hC13 : ∀ u v : ℚ, v ^ 2 = f13Q u → u = 0)
    {x y : ℕ} (hy : 2 ≤ y)
    (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 26 - 1) : False := by
  have hgeom : (y - 1) * ∑ i ∈ Finset.range 26, y ^ i = y ^ 26 - 1 := by
    have h1 : 1 ≤ y := by omega
    have h1p : 1 ≤ y ^ 26 := Nat.one_le_pow 26 y (by omega)
    simp only [Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, zero_add]
    zify [h1, h1p]; ring
  have hsum : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 26, y ^ i :=
    Nat.eq_of_mul_eq_mul_left (by omega : 0 < y - 1) (h.trans hgeom.symm)
  exact no_t13_goormaghtigh_of_C13_affine hC13 (by omega) hsum

private theorem two_dvd_of_two_dvd_pow_13 : ∀ {n : ℕ} {z : ℤ}, (2 : ℤ) ∣ z ^ n → (2 : ℤ) ∣ z := by
  intro n z h
  have h1 : 2 ∣ z.natAbs ^ n := by
    rw [← Int.natAbs_pow]; exact Int.ofNat_dvd_left.mp h
  exact Int.ofNat_dvd_left.mpr (Nat.prime_two.dvd_of_dvd_pow h1)

/-- **Unconditional**: `f_13(u) ≠ 0` for all `u : ℚ` (no rational Weierstrass points;
    proved directly via the 2-adic Newton polygon argument matching `fCurveQ_ne_zero`). -/
theorem f13Q_ne_zero (u : ℚ) : f13Q u ≠ 0 := by
  intro hu
  set a : ℤ := u.num
  set b : ℤ := (u.den : ℤ)
  have hbQ_ne : (b : ℚ) ≠ 0 := Int.cast_ne_zero.mpr (Int.natCast_ne_zero.mpr u.den_ne_zero)
  have hu_eq : u = (a : ℚ) / (b : ℚ) := (Rat.num_div_den u).symm
  have hmul : f13Q u * (b : ℚ) ^ 25 = 0 := by rw [hu, zero_mul]
  rw [f13Q_eq_geomCurveQ] at hmul
  have hhomQ :
      (4 : ℚ) ^ 24 * (b : ℚ) ^ 25
        + ∑ j ∈ Finset.range 25,
            (4 : ℚ) ^ (24 - j) * (a : ℚ) ^ (j + 1) * (b : ℚ) ^ (24 - j) = 0 := by
    unfold geomCurveQ at hmul
    rw [hu_eq, add_mul, Finset.sum_mul] at hmul
    have hsum :
        ∑ j ∈ Finset.range 25,
            (4 : ℚ) ^ (24 - j) * ((a : ℚ) / (b : ℚ)) ^ (j + 1) * (b : ℚ) ^ 25
          = ∑ j ∈ Finset.range 25,
              (4 : ℚ) ^ (24 - j) * (a : ℚ) ^ (j + 1) * (b : ℚ) ^ (24 - j) := by
      apply Finset.sum_congr rfl
      intro j hj
      have hjle : j + 1 ≤ 25 := by have := Finset.mem_range.mp hj; omega
      rw [div_pow]
      have hpow : (b : ℚ) ^ 25 = (b : ℚ) ^ (j + 1) * (b : ℚ) ^ (24 - j) := by
        rw [← pow_add]; congr 1; omega
      rw [hpow]; field_simp [hbQ_ne]
    simpa [hsum] using hmul
  have hhomZ :
      (4 : ℤ) ^ 24 * b ^ 25
        + ∑ j ∈ Finset.range 25,
            (4 : ℤ) ^ (24 - j) * a ^ (j + 1) * b ^ (24 - j) = 0 := by
    exact_mod_cast hhomQ
  -- Step 1: 2 ∣ a
  have h2a_pow : (2 : ℤ) ∣ a ^ 25 := by
    have hsplit : ∑ j ∈ Finset.range 25, (4 : ℤ) ^ (24 - j) * a ^ (j + 1) * b ^ (24 - j)
        = (∑ j ∈ Finset.range 24, (4 : ℤ) ^ (24 - j) * a ^ (j + 1) * b ^ (24 - j)) + a ^ 25 := by
      rw [Finset.sum_range_succ]; norm_num
    rw [hsplit] at hhomZ
    have h0d : (2 : ℤ) ∣ (4 : ℤ) ^ 24 * b ^ 25 := by norm_num; exact dvd_mul_of_dvd_left (by decide) _
    have hsd : (2 : ℤ) ∣ ∑ j ∈ Finset.range 24, (4 : ℤ) ^ (24 - j) * a ^ (j + 1) * b ^ (24 - j) := by
      apply Finset.dvd_sum
      intro j hj
      have hjlt : j < 24 := Finset.mem_range.mp hj
      have h2f : (2 : ℤ) ∣ (4 : ℤ) ^ (24 - j) :=
        dvd_trans (by decide : (2 : ℤ) ∣ 4) (dvd_pow_self 4 (by omega))
      exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left h2f _) _
    have hsum_d := dvd_neg.mpr (dvd_add h0d hsd)
    have heq : a ^ 25 = -((4 : ℤ) ^ 24 * b ^ 25
        + ∑ j ∈ Finset.range 24, (4 : ℤ) ^ (24 - j) * a ^ (j + 1) * b ^ (24 - j)) := by linarith
    rwa [← heq] at hsum_d
  obtain ⟨a₁, ha₁⟩ := two_dvd_of_two_dvd_pow_13 h2a_pow
  -- Step 2: 2 ∣ a₁ (so 4 ∣ a)
  have h2a1_pow : (2 : ℤ) ∣ a₁ ^ 25 := by
    have hsplit : ∑ j ∈ Finset.range 25, (4 : ℤ) ^ (24 - j) * a ^ (j + 1) * b ^ (24 - j)
        = (∑ j ∈ Finset.range 24, (4 : ℤ) ^ (24 - j) * a ^ (j + 1) * b ^ (24 - j)) + a ^ 25 := by
      rw [Finset.sum_range_succ]; norm_num
    rw [hsplit] at hhomZ
    have h0d : (2 : ℤ) ^ 26 ∣ (4 : ℤ) ^ 24 * b ^ 25 := by
      have : (4 : ℤ) ^ 24 = (2 : ℤ) ^ 48 := by norm_num
      rw [this]; exact dvd_mul_of_dvd_left (pow_dvd_pow 2 (by omega)) _
    have hsd_q : (2 : ℤ) ^ 26 ∣ ∑ j ∈ Finset.range 24,
        (4 : ℤ) ^ (24 - j) * a ^ (j + 1) * b ^ (24 - j) := by
      apply Finset.dvd_sum
      intro j hj
      have hjlt : j < 24 := Finset.mem_range.mp hj
      rw [ha₁, mul_pow]
      have h4 : (4 : ℤ) ^ (24 - j) = (2 : ℤ) ^ (2 * (24 - j)) := by
        rw [show (4 : ℤ) = 2 ^ 2 by norm_num, ← pow_mul]
      rw [h4]
      have hexp : 26 ≤ 2 * (24 - j) + (j + 1) := by omega
      have : (2 : ℤ) ^ (2 * (24 - j)) * ((2 : ℤ) ^ (j + 1) * a₁ ^ (j + 1)) * b ^ (24 - j)
          = (2 : ℤ) ^ (2 * (24 - j) + (j + 1)) * (a₁ ^ (j + 1) * b ^ (24 - j)) := by
        rw [pow_add]; ring
      rw [this]
      exact dvd_mul_of_dvd_left (pow_dvd_pow 2 hexp) _
    have htot := dvd_neg.mpr (dvd_add h0d hsd_q)
    have hpow : a ^ 25 = (2 : ℤ) ^ 25 * a₁ ^ 25 := by rw [ha₁, mul_pow]
    have heq : (2 : ℤ) ^ 25 * a₁ ^ 25 = -((4 : ℤ) ^ 24 * b ^ 25
        + ∑ j ∈ Finset.range 24, (4 : ℤ) ^ (24 - j) * a ^ (j + 1) * b ^ (24 - j)) := by linarith
    rw [← heq] at htot
    obtain ⟨q, hq⟩ := htot
    refine ⟨q, mul_left_cancel₀ (by norm_num : (2 : ℤ) ^ 25 ≠ 0) ?_⟩
    linear_combination hq
  obtain ⟨a₂, ha₂⟩ := two_dvd_of_two_dvd_pow_13 h2a1_pow
  have ha4 : a = 4 * a₂ := by rw [ha₁, ha₂]; ring
  -- Step 3: substitute a = 4 * a₂, deduce 2 ∣ b, contradicting gcd(a, b) = 1
  have h2b_pow : (2 : ℤ) ∣ b ^ 25 := by
    have h4pow : (4 : ℤ) ^ 24 * 4 ∣ ∑ j ∈ Finset.range 25,
        (4 : ℤ) ^ (24 - j) * a ^ (j + 1) * b ^ (24 - j) := by
      apply Finset.dvd_sum
      intro j hj
      have hjle : j ≤ 24 := by have := Finset.mem_range.mp hj; omega
      rw [ha4, mul_pow]
      have : (4 : ℤ) ^ (24 - j) * ((4 : ℤ) ^ (j + 1) * a₂ ^ (j + 1)) * b ^ (24 - j)
          = ((4 : ℤ) ^ 24 * 4) * (a₂ ^ (j + 1) * b ^ (24 - j)) := by
        have hpe : (4 : ℤ) ^ (24 - j) * (4 : ℤ) ^ (j + 1) = (4 : ℤ) ^ 24 * 4 := by
          rw [← pow_add, show 24 - j + (j + 1) = 25 by omega, pow_succ]
        calc (4 : ℤ) ^ (24 - j) * ((4 : ℤ) ^ (j + 1) * a₂ ^ (j + 1)) * b ^ (24 - j)
            = ((4 : ℤ) ^ (24 - j) * (4 : ℤ) ^ (j + 1)) * (a₂ ^ (j + 1) * b ^ (24 - j)) := by ring
          _ = ((4 : ℤ) ^ 24 * 4) * (a₂ ^ (j + 1) * b ^ (24 - j)) := by rw [hpe]
      rw [this]; exact dvd_mul_right _ _
    obtain ⟨q, hq⟩ := h4pow
    rw [hq] at hhomZ
    have hb4 : b ^ 25 = -4 * q := mul_left_cancel₀ (by norm_num : (4 : ℤ) ^ 24 ≠ 0) (by linarith)
    exact ⟨-2 * q, by linarith⟩
  have h2b : (2 : ℤ) ∣ b := two_dvd_of_two_dvd_pow_13 h2b_pow
  have hna : 2 ∣ a.natAbs := Int.natCast_dvd_natCast.mp (by simpa using (show (2 : ℤ) ∣ a from ⟨2 * a₂, by linarith⟩))
  have hnb : 2 ∣ u.den := Int.natCast_dvd_natCast.mp (by simpa [b] using h2b)
  have hgcd : 2 ∣ Nat.gcd a.natAbs u.den := Nat.dvd_gcd hna hnb
  rw [u.reduced] at hgcd; norm_num at hgcd

def t13JCard7 : ℕ := 13322040702

theorem t13_orbit_orders_dvd_card : 6661020351 ∣ t13JCard7 ∧ 2220340117 ∣ t13JCard7 := by
  unfold t13JCard7; norm_num

/-- Complete `#C_13(F_7) = 8` (7 affine incl. Weierstrass `(6, 0)` + `∞`). -/
def t13AffinePts7 : List (ZMod 7 × ZMod 7) :=
  [(0, 1), (0, 6), (1, 3), (1, 4), (3, 2), (3, 5), (6, 0)]

theorem t13AffinePts7_complete :
    t13AffinePts7.length = 7 ∧
    ∀ u v : ZMod 7, v ^ 2 = f13Mod 7 u ↔ (u, v) ∈ t13AffinePts7 :=
  ⟨by decide, by decide⟩

theorem t13_known_reduction_7 :
    (16777216 : ZMod 7) = 1 ∧ (-16777216 : ZMod 7) = 6 ∧
    ((0 : ZMod 7), (1 : ZMod 7)) ∈ t13AffinePts7 ∧
    ((0 : ZMod 7), (6 : ZMod 7)) ∈ t13AffinePts7 := by decide

theorem t13_u_mod7_cases :
    ∀ u v : ZMod 7, v ^ 2 = f13Mod 7 u →
      u = 0 ∨ u = 1 ∨ u = 3 ∨ u = 6 := by decide

theorem t13_reduction_u_mod7 {u v : ℚ} (h : v ^ 2 = f13Q u) (hu : ‖(u : ℚ_[7])‖ ≤ 1) :
    ‖(u : ℚ_[7])‖ < 1 ∨ ‖(u : ℚ_[7]) - 1‖ < 1 ∨
    ‖(u : ℚ_[7]) - 3‖ < 1 ∨ ‖(u : ℚ_[7]) - 6‖ < 1 := by
  have hf_le : ‖((f13Q u : ℚ) : ℚ_[7])‖ ≤ 1 := by
    rw [f13Q_eq_geomCurveQ]; exact norm_geomCurveQ_le_one (p := 7) 13 hu
  have hv_le : ‖(v : ℚ_[7])‖ ≤ 1 := norm_v_le_one_of_norm_f_le_one h hf_le
  let uz : ℤ_[7] := ⟨(u : ℚ_[7]), hu⟩
  let vz : ℤ_[7] := ⟨(v : ℚ_[7]), hv_le⟩
  have hzv : vz ^ 2 =
      uz ^ 25 + 4 * uz ^ 24 + 16 * uz ^ 23 + 64 * uz ^ 22
    + 256 * uz ^ 21 + 1024 * uz ^ 20 + 4096 * uz ^ 19 + 16384 * uz ^ 18
    + 65536 * uz ^ 17 + 262144 * uz ^ 16 + 1048576 * uz ^ 15 + 4194304 * uz ^ 14
    + 16777216 * uz ^ 13 + 67108864 * uz ^ 12 + 268435456 * uz ^ 11 + 1073741824 * uz ^ 10
    + 4294967296 * uz ^ 9 + 17179869184 * uz ^ 8 + 68719476736 * uz ^ 7 + 274877906944 * uz ^ 6
    + 1099511627776 * uz ^ 5 + 4398046511104 * uz ^ 4 + 17592186044416 * uz ^ 3 + 70368744177664 * uz ^ 2
    + 281474976710656 * uz + 281474976710656 := by
    apply Subtype.ext
    change (v : ℚ_[7]) ^ 2 = _
    have hq := congrArg (fun q : ℚ => (q : ℚ_[7])) h
    unfold f13Q at hq; push_cast at hq ⊢; exact hq
  have hm : (PadicInt.toZMod vz) ^ 2 = f13Mod 7 (PadicInt.toZMod uz) := by
    have := congrArg (PadicInt.toZMod (p := 7)) hzv
    unfold f13Mod; simpa [map_ofNat] using this
  rcases t13_u_mod7_cases _ _ hm with h0 | h1 | h3 | h6
  · left
    have := (norm_sub_lt_one_iff_toZMod_eq (p := 7) (x := uz) (r := 0)).mpr (by simpa using h0)
    simpa [uz] using this
  · right; left
    have := (norm_sub_lt_one_iff_toZMod_eq (p := 7) (x := uz) (r := 1)).mpr (by simpa using h1)
    simpa [uz] using this
  · right; right; left
    have := (norm_sub_lt_one_iff_toZMod_eq (p := 7) (x := uz) (r := 3)).mpr (by simpa using h3)
    simpa [uz] using this
  · right; right; right
    have := (norm_sub_lt_one_iff_toZMod_eq (p := 7) (x := uz) (r := 6)).mpr (by simpa using h6)
    simpa [uz] using this

/-! #### `t = 13` exact mod-`7^4` Coleman matrix `[D0, D5]`, `2×2` minor, and 8-disk data -/

def t13_L0 : List ℤ := [1785, 2380, 2373, 476, 840, 1505, 1470, 2100, 2373, 518, 371, 28]
def t13_L1 : List ℤ := [623, 672, 1043, 1120, 1533, 2149, 1358, 1722, 1617, 175, 602, 2149]
def t13_w1 : List ℤ := [1512, 1380, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0]
def t13_w2 : List ℤ := [367, 1491, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0]
def t13_w5 : List ℤ := [1732, 486, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0]
def t13_w10 : List ℤ := [499, 1828, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1]

noncomputable def t13_L0_witness (j : Fin 12) : ℤ_[7] := (t13_L0.getD j.val 0 : ℤ_[7])
noncomputable def t13_L1_witness (j : Fin 12) : ℤ_[7] := (t13_L1.getD j.val 0 : ℤ_[7])
noncomputable def t13_w1_witness (j : Fin 12) : ℤ_[7] := (t13_w1.getD j.val 0 : ℤ_[7])
noncomputable def t13_w2_witness (j : Fin 12) : ℤ_[7] := (t13_w2.getD j.val 0 : ℤ_[7])
noncomputable def t13_w5_witness (j : Fin 12) : ℤ_[7] := (t13_w5.getD j.val 0 : ℤ_[7])
noncomputable def t13_w10_witness (j : Fin 12) : ℤ_[7] := (t13_w10.getD j.val 0 : ℤ_[7])

def t13_minor_det : ℤ := 1785 * 672 - 2380 * 623

theorem t13_minor_v7_eq_2 :
    (7 : ℤ) ^ 2 ∣ t13_minor_det ∧ ¬ ((7 : ℤ) ^ 3 ∣ t13_minor_det) := by
  unfold t13_minor_det; norm_num

/-- Congruence lift: any `2×12` matrix over `ℤ_[7]` congruent to `[t13_L0, t13_L1]`
    mod `7^3` has nonzero `2×2` minor on cols `[0, 1]`. -/
theorem t13_minor_det_ne_zero_of_congr {L0 L1 : Fin 12 → ℤ_[7]}
    (h00 : (7 : ℤ_[7]) ^ 3 ∣ L0 0 - t13_L0_witness 0)
    (h01 : (7 : ℤ_[7]) ^ 3 ∣ L0 1 - t13_L0_witness 1)
    (h10 : (7 : ℤ_[7]) ^ 3 ∣ L1 0 - t13_L1_witness 0)
    (h11 : (7 : ℤ_[7]) ^ 3 ∣ L1 1 - t13_L1_witness 1) :
    L0 0 * L1 1 - L0 1 * L1 0 ≠ 0 := by
  intro hz
  have hdvd := dvd_det2_sub h00 h01 h10 h11
  have hcast :
      t13_L0_witness 0 * t13_L1_witness 1 - t13_L0_witness 1 * t13_L1_witness 0
      = (t13_minor_det : ℤ_[7]) := by
    simp only [t13_L0_witness, t13_L1_witness, t13_L0, t13_L1, t13_minor_det,
      List.getD_cons_zero, List.getD_cons_succ, Fin.val_zero, Fin.val_one]
    push_cast; norm_num
  rw [hcast] at hdvd
  exact not_dvd_pow_of_congr_int hdvd t13_minor_v7_eq_2.2 (by rw [hz]; exact dvd_zero _)

theorem t13_ortho_mod_7_4 :
    (7 : ℤ) ^ 4 ∣ dotList t13_w1 t13_L0 ∧
    (7 : ℤ) ^ 4 ∣ dotList t13_w1 t13_L1 ∧
    (7 : ℤ) ^ 4 ∣ dotList t13_w2 t13_L0 ∧
    (7 : ℤ) ^ 4 ∣ dotList t13_w2 t13_L1 ∧
    (7 : ℤ) ^ 4 ∣ dotList t13_w5 t13_L0 ∧
    (7 : ℤ) ^ 4 ∣ dotList t13_w5 t13_L1 ∧
    (7 : ℤ) ^ 4 ∣ dotList t13_w10 t13_L0 ∧
    (7 : ℤ) ^ 4 ∣ dotList t13_w10 t13_L1 := by
  refine ⟨by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide⟩

theorem t13_unit_oo_int : ¬ ((7 : ℤ) ∣ (1 : ℤ)) := by norm_num
theorem t13_unit_z0_int : ¬ ((7 : ℤ) ∣ (3 : ℤ)) := by norm_num
theorem t13_unit_W6_int : ¬ ((7 : ℤ) ∣ (2 : ℤ)) := by norm_num
theorem t13_unit_d1_int : ¬ ((7 : ℤ) ∣ (5 : ℤ)) := by norm_num
theorem t13_det_d3_int : ¬ ((7 : ℤ) ∣ ((2 : ℤ) * 2 - (0 : ℤ) * 5)) := by norm_num

theorem t13_unit_w2_0_witness : ¬ ((7 : ℤ_[7]) ∣ t13_w2_witness 0) := by
  have : ¬ ((7 : ℤ) ∣ (367 : ℤ)) := by norm_num
  simpa [t13_w2_witness, t13_w2] using not_dvd_p_of_int_not_dvd this

theorem t13_unit_w2_0_of_congr {c : ℤ_[7]}
    (hc : (7 : ℤ_[7]) ∣ c - (3 : ℤ_[7])) : ¬ ((7 : ℤ_[7]) ∣ c) :=
  not_dvd_p_of_congr_int hc t13_unit_z0_int

theorem t13_det_d3_of_congr {a₀ b₀ dA dB : ℤ_[7]}
    (ha : (7 : ℤ_[7]) ∣ a₀ - (2 : ℤ_[7]))
    (hb : (7 : ℤ_[7]) ∣ b₀ - (0 : ℤ_[7]))
    (hdA : (7 : ℤ_[7]) ∣ dA - (5 : ℤ_[7]))
    (hdB : (7 : ℤ_[7]) ∣ dB - (2 : ℤ_[7])) :
    ¬ ((7 : ℤ_[7]) ∣ a₀ * dB - b₀ * dA) :=
  not_dvd_p_det_of_congr ha hb hdA hdB t13_det_d3_int

/-- All 8 residue disks of `C_13(F_7)` (including Weierstrass disk `W = (6, 0)`). -/
inductive T13Disk7 | inf | zeroPos | zeroNeg | W6 | d1Pos | d1Neg | d3Pos | d3Neg
  deriving DecidableEq

theorem t13_p7_disk0_dichotomy {u v : ℚ} (h : v ^ 2 = f13Q u) (hu : ‖(u : ℚ_[7])‖ < 1) :
    (‖(v : ℚ_[7]) - 16777216‖ < 1 ∨ ‖(v : ℚ_[7]) + 16777216‖ < 1) ∧
    ¬ (‖(v : ℚ_[7]) - 16777216‖ < 1 ∧ ‖(v : ℚ_[7]) + 16777216‖ < 1) := by
  have hf : ‖((f13Q u : ℚ) : ℚ_[7]) - ((16777216 : ℤ) : ℚ_[7]) ^ 2‖ < 1 := by
    rw [f13Q_eq_geomCurveQ]
    have h4 : ((16777216 : ℤ) : ℚ_[7]) ^ 2 = (4 : ℚ_[7]) ^ (2 * 13 - 2) := by norm_num
    rw [h4]
    exact norm_geomCurveQ_sub_const_lt_one (p := 7) 13 hu
  exact disk_dichotomy_of_norm_sub_sq_lt_one h hf (by norm_num)

theorem t13_p7_d1_dichotomy {u v : ℚ} (h : v ^ 2 = f13Q u) (hu : ‖(u : ℚ_[7]) - 1‖ < 1) :
    (‖(v : ℚ_[7]) - 3‖ < 1 ∨ ‖(v : ℚ_[7]) + 3‖ < 1) ∧
    ¬ (‖(v : ℚ_[7]) - 3‖ < 1 ∧ ‖(v : ℚ_[7]) + 3‖ < 1) :=
  geomCurveQ_disk_dichotomy_of_int f13Q_eq_geomCurveQ h hu
    (by unfold f13Q; norm_num) (by unfold f13Q; norm_num) (by norm_num)

theorem t13_p7_d3_dichotomy {u v : ℚ} (h : v ^ 2 = f13Q u) (hu : ‖(u : ℚ_[7]) - 3‖ < 1) :
    (‖(v : ℚ_[7]) - 2‖ < 1 ∨ ‖(v : ℚ_[7]) + 2‖ < 1) ∧
    ¬ (‖(v : ℚ_[7]) - 2‖ < 1 ∧ ‖(v : ℚ_[7]) + 2‖ < 1) :=
  geomCurveQ_disk_dichotomy_of_int f13Q_eq_geomCurveQ h hu
    (by unfold f13Q; norm_num) (by unfold f13Q; norm_num) (by norm_num)

theorem t13_p7_weierstrass_norm_v {u v : ℚ} (h : v ^ 2 = f13Q u) (hu : ‖(u : ℚ_[7]) - 6‖ < 1) :
    ‖(v : ℚ_[7])‖ < 1 := by
  have hdiff : ‖((f13Q u : ℚ) : ℚ_[7]) - ((f13Q 6 : ℚ) : ℚ_[7])‖ < 1 := by
    rw [f13Q_eq_geomCurveQ u, f13Q_eq_geomCurveQ 6]
    have h6 : ‖((6 : ℚ) : ℚ_[7])‖ ≤ 1 := by
      simpa using norm_nat_cast_le_one (p := 7) 6
    exact norm_geomCurveQ_sub_lt_one (p := 7) 13 (by simpa using hu) h6
  have hf6 : ‖((f13Q 6 : ℚ) : ℚ_[7])‖ < 1 := by
    have hval : (7 : ℤ) ∣ (f13Q 6).num := by unfold f13Q; norm_num
    have hden : (f13Q 6).den = 1 := by unfold f13Q; norm_num
    have hnum : f13Q 6 = ((f13Q 6).num : ℚ) := by
      have := (Rat.num_div_den (f13Q 6)).symm; rw [hden, Nat.cast_one, div_one] at this; exact this
    have hc : ((f13Q 6 : ℚ) : ℚ_[7]) = ((((f13Q 6).num : ℤ) : ℤ_[7]) : ℚ_[7]) := by
      rw [hnum]; push_cast; rfl
    rw [hc, ← PadicInt.norm_def, PadicInt.norm_int_lt_one_iff_dvd]
    exact hval
  have htot : ‖((f13Q u : ℚ) : ℚ_[7])‖ < 1 := by
    have hsp : ((f13Q u : ℚ) : ℚ_[7]) =
        (((f13Q u : ℚ) : ℚ_[7]) - ((f13Q 6 : ℚ) : ℚ_[7])) + ((f13Q 6 : ℚ) : ℚ_[7]) := by ring
    rw [hsp]
    exact lt_of_le_of_lt (IsUltrametricDist.norm_add_le_max _ _) (max_lt hdiff hf6)
  exact norm_v_lt_one_of_norm_f_lt_one h htot

noncomputable def diskAff13_7 (u v : ℚ) (_h : v ^ 2 = f13Q u) : T13Disk7 :=
  if ‖(u : ℚ_[7])‖ < 1 then
    if ‖(v : ℚ_[7]) - 16777216‖ < 1 then T13Disk7.zeroPos else T13Disk7.zeroNeg
  else if ‖(u : ℚ_[7]) - 1‖ < 1 then
    if ‖(v : ℚ_[7]) - 3‖ < 1 then T13Disk7.d1Pos else T13Disk7.d1Neg
  else if ‖(u : ℚ_[7]) - 3‖ < 1 then
    if ‖(v : ℚ_[7]) - 2‖ < 1 then T13Disk7.d3Pos else T13Disk7.d3Neg
  else if ‖(u : ℚ_[7]) - 6‖ < 1 then
    T13Disk7.W6
  else T13Disk7.inf

theorem diskAff13_7_ne_inf_of_norm_le_one {u v : ℚ} (h : v ^ 2 = f13Q u)
    (hu : ‖(u : ℚ_[7])‖ ≤ 1) : diskAff13_7 u v h ≠ T13Disk7.inf := by
  unfold diskAff13_7
  rcases t13_reduction_u_mod7 h hu with h0 | h1 | h3 | h6
  · rw [ite_eq_left h0]; split_ifs <;> decide
  · by_cases h0 : ‖(u : ℚ_[7])‖ < 1
    · rw [ite_eq_left h0]; split_ifs <;> decide
    · rw [ite_eq_right h0, ite_eq_left h1]; split_ifs <;> decide
  · by_cases h0 : ‖(u : ℚ_[7])‖ < 1
    · rw [ite_eq_left h0]; split_ifs <;> decide
    · by_cases h1 : ‖(u : ℚ_[7]) - 1‖ < 1
      · rw [ite_eq_right h0, ite_eq_left h1]; split_ifs <;> decide
      · rw [ite_eq_right h0, ite_eq_right h1, ite_eq_left h3]; split_ifs <;> decide
  · by_cases h0 : ‖(u : ℚ_[7])‖ < 1
    · rw [ite_eq_left h0]; split_ifs <;> decide
    · by_cases h1 : ‖(u : ℚ_[7]) - 1‖ < 1
      · rw [ite_eq_right h0, ite_eq_left h1]; split_ifs <;> decide
      · by_cases h3 : ‖(u : ℚ_[7]) - 3‖ < 1
        · rw [ite_eq_right h0, ite_eq_right h1, ite_eq_left h3]; split_ifs <;> decide
        · rw [ite_eq_right h0, ite_eq_right h1, ite_eq_right h3, ite_eq_left h6]; decide

theorem diskAff13_7_eq_zeroPos_implies {u v : ℚ} (h : v ^ 2 = f13Q u)
    (hd : diskAff13_7 u v h = T13Disk7.zeroPos) :
    ‖(u : ℚ_[7])‖ < 1 ∧ ‖(v : ℚ_[7]) - 16777216‖ < 1 := by
  unfold diskAff13_7 at hd
  by_cases hu : ‖(u : ℚ_[7])‖ < 1
  · rw [ite_eq_left hu] at hd
    by_cases hv : ‖(v : ℚ_[7]) - 16777216‖ < 1
    · exact ⟨hu, hv⟩
    · rw [ite_eq_right hv] at hd; cases hd
  · rw [ite_eq_right hu] at hd; split_ifs at hd

theorem diskAff13_7_eq_zeroNeg_implies {u v : ℚ} (h : v ^ 2 = f13Q u)
    (hd : diskAff13_7 u v h = T13Disk7.zeroNeg) :
    ‖(u : ℚ_[7])‖ < 1 ∧ ‖(v : ℚ_[7]) + 16777216‖ < 1 := by
  unfold diskAff13_7 at hd
  by_cases hu : ‖(u : ℚ_[7])‖ < 1
  · rw [ite_eq_left hu] at hd
    by_cases hv : ‖(v : ℚ_[7]) - 16777216‖ < 1
    · rw [ite_eq_left hv] at hd; cases hd
    · exact ⟨hu, (t13_p7_disk0_dichotomy h hu).1.resolve_left hv⟩
  · rw [ite_eq_right hu] at hd; split_ifs at hd

theorem diskAff13_7_eq_W6_implies {u v : ℚ} (h : v ^ 2 = f13Q u)
    (hd : diskAff13_7 u v h = T13Disk7.W6) :
    ‖(u : ℚ_[7]) - 6‖ < 1 ∧ ‖(v : ℚ_[7])‖ < 1 := by
  unfold diskAff13_7 at hd
  by_cases h0 : ‖(u : ℚ_[7])‖ < 1
  · rw [ite_eq_left h0] at hd; split_ifs at hd
  · rw [ite_eq_right h0] at hd
    by_cases h1 : ‖(u : ℚ_[7]) - 1‖ < 1
    · rw [ite_eq_left h1] at hd; split_ifs at hd
    · rw [ite_eq_right h1] at hd
      by_cases h3 : ‖(u : ℚ_[7]) - 3‖ < 1
      · rw [ite_eq_left h3] at hd; split_ifs at hd
      · rw [ite_eq_right h3] at hd
        by_cases h6 : ‖(u : ℚ_[7]) - 6‖ < 1
        · exact ⟨h6, t13_p7_weierstrass_norm_v h h6⟩
        · rw [ite_eq_right h6] at hd; cases hd

noncomputable def w_pos13 (u _v : ℚ) (_h : _v ^ 2 = f13Q u) : ℤ_[7] := uniformizerP 7 0 u
noncomputable def w_neg13 (u _v : ℚ) (_h : _v ^ 2 = f13Q u) : ℤ_[7] := uniformizerP 7 0 u
noncomputable def w_W6_13 (_u v : ℚ) (_h : v ^ 2 = f13Q _u) : ℤ_[7] := uniformizerP 7 0 v
noncomputable def w_d1_13 (u _v : ℚ) (_h : _v ^ 2 = f13Q u) : ℤ_[7] := uniformizerP 7 1 u
noncomputable def w_d3_13 (u _v : ℚ) (_h : _v ^ 2 = f13Q u) : ℤ_[7] := uniformizerP 7 3 u

theorem u_eq_zero_of_w_pos13_zero (u v : ℚ) (h : v ^ 2 = f13Q u)
    (hd : diskAff13_7 u v h = T13Disk7.zeroPos) (hw : w_pos13 u v h = 0) : u = 0 :=
  u_eq_zero_of_uniformizerP_zero (diskAff13_7_eq_zeroPos_implies h hd).1 hw

theorem u_eq_zero_of_w_neg13_zero (u v : ℚ) (h : v ^ 2 = f13Q u)
    (hd : diskAff13_7 u v h = T13Disk7.zeroNeg) (hw : w_neg13 u v h = 0) : u = 0 :=
  u_eq_zero_of_uniformizerP_zero (diskAff13_7_eq_zeroNeg_implies h hd).1 hw

theorem v_eq_zero_of_w_W6_13_zero (u v : ℚ) (h : v ^ 2 = f13Q u)
    (hd : diskAff13_7 u v h = T13Disk7.W6) (hw : w_W6_13 u v h = 0) : v = 0 :=
  u_eq_zero_of_uniformizerP_zero (diskAff13_7_eq_W6_implies h hd).2 hw

noncomputable def omega13_pos (i : Fin 12) : ℕ → ℤ_[7] := omegaPosG 7 (by decide) 13 i.val
noncomputable def omega13_neg (i : Fin 12) : ℕ → ℤ_[7] := omegaNegG 7 (by decide) 13 i.val

theorem omega13_pos_eval_zero (w : Fin 12 → ℤ_[7]) :
    ∑ i : Fin 12, w i * omega13_pos i 0 = w 0 := by
  rw [Finset.sum_eq_single 0]
  · simp [omega13_pos, omegaPosG_zero_zero 7 (by decide) 13]
  · intro i _ hi
    have hpos : 0 < i.val := Nat.pos_of_ne_zero (fun h => hi (Fin.ext h))
    rw [omega13_pos, omegaPosG_pos_zero 7 (by decide) 13 hpos, mul_zero]
  · intro h0; exact absurd (Finset.mem_univ 0) h0

theorem omega13_neg_eval_zero (w : Fin 12 → ℤ_[7]) :
    ∑ i : Fin 12, w i * omega13_neg i 0 = -w 0 := by
  rw [Finset.sum_eq_single 0]
  · simp [omega13_neg, omegaNegG_zero_zero 7 (by decide) 13]
  · intro i _ hi
    have hpos : 0 < i.val := Nat.pos_of_ne_zero (fun h => hi (Fin.ext h))
    rw [omega13_neg, omegaNegG_pos_zero 7 (by decide) 13 hpos, mul_zero]
  · intro h0; exact absurd (Finset.mem_univ 0) h0

/-- Mirror of `Wall2T12T13T14ColemanCert.T13ColemanCertP7` (using `f13Q` and our `T13Disk7`). -/
structure T13ColemanCertP7 where
  J : Type*
  [instAddCommGroup : AddCommGroup J]
  D : Fin 2 → J
  L : J →+ (Fin 12 → ℚ_[7])
  finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 2 → ℤ), n ≠ 0 ∧ n • x = ∑ i, c i • D i
  w1 : Fin 12 → ℤ_[7]
  ann1 : ∀ i : Fin 2, ∑ k : Fin 12, (w1 k : ℚ_[7]) * L (D i) k = 0
  w2 : Fin 12 → ℤ_[7]
  ann2 : ∀ i : Fin 2, ∑ k : Fin 12, (w2 k : ℚ_[7]) * L (D i) k = 0
  w5 : Fin 12 → ℤ_[7]
  ann5 : ∀ i : Fin 2, ∑ k : Fin 12, (w5 k : ℚ_[7]) * L (D i) k = 0
  w10 : Fin 12 → ℤ_[7]
  ann10 : ∀ i : Fin 2, ∑ k : Fin 12, (w10 k : ℚ_[7]) * L (D i) k = 0
  hw_z0_congr : (7 : ℤ_[7]) ∣ w2 0 - (3 : ℤ_[7])
  cW6 : ℤ_[7]
  hcW6_congr : (7 : ℤ_[7]) ∣ cW6 - (2 : ℤ_[7])
  ajAff : (u v : ℚ) → v ^ 2 = f13Q u → J
  diskAff : (u v : ℚ) → v ^ 2 = f13Q u → T13Disk7
  not_inf_of_affine : ∀ (u v : ℚ) (h : v ^ 2 = f13Q u), diskAff u v h ≠ T13Disk7.inf
  F_zpos : ℤ_[7] → ℤ_[7]
  R_zpos : ℤ_[7] → ℤ_[7]
  hF_zpos_0 : F_zpos 0 = 0
  hF_zpos_eq : ∀ w, F_zpos w = w2 0 * w + R_zpos w
  hR_zpos_dvd : ∀ w, (7 : ℤ_[7]) * w ∣ R_zpos w
  t_zpos : (u v : ℚ) → v ^ 2 = f13Q u → ℤ_[7]
  t_zpos_zero_of_ann : ∀ u v h, diskAff u v h = T13Disk7.zeroPos →
    (∑ k : Fin 12, (w2 k : ℚ_[7]) * L (ajAff u v h) k = 0) → F_zpos (t_zpos u v h) = 0
  u_eq_zero_of_t_zpos : ∀ u v h, diskAff u v h = T13Disk7.zeroPos → t_zpos u v h = 0 → u = 0
  F_zneg : ℤ_[7] → ℤ_[7]
  R_zneg : ℤ_[7] → ℤ_[7]
  hF_zneg_0 : F_zneg 0 = 0
  hF_zneg_eq : ∀ w, F_zneg w = (-w2 0) * w + R_zneg w
  hR_zneg_dvd : ∀ w, (7 : ℤ_[7]) * w ∣ R_zneg w
  t_zneg : (u v : ℚ) → v ^ 2 = f13Q u → ℤ_[7]
  t_zneg_zero_of_ann : ∀ u v h, diskAff u v h = T13Disk7.zeroNeg →
    (∑ k : Fin 12, (w2 k : ℚ_[7]) * L (ajAff u v h) k = 0) → F_zneg (t_zneg u v h) = 0
  u_eq_zero_of_t_zneg : ∀ u v h, diskAff u v h = T13Disk7.zeroNeg → t_zneg u v h = 0 → u = 0
  F_W6 : ℤ_[7] → ℤ_[7]
  R_W6 : ℤ_[7] → ℤ_[7]
  hF_W6_0 : F_W6 0 = 0
  hF_W6_eq : ∀ w, F_W6 w = cW6 * w + R_W6 w
  hR_W6_dvd : ∀ w, (7 : ℤ_[7]) * w ∣ R_W6 w
  t_W6 : (u v : ℚ) → v ^ 2 = f13Q u → ℤ_[7]
  t_W6_zero_of_ann : ∀ u v h, diskAff u v h = T13Disk7.W6 →
    (∑ k : Fin 12, (w2 k : ℚ_[7]) * L (ajAff u v h) k = 0) → F_W6 (t_W6 u v h) = 0
  v_eq_zero_of_t_W6 : ∀ u v h, diskAff u v h = T13Disk7.W6 → t_W6 u v h = 0 → v = 0
  u0_d1 : ℤ_[7]
  hu0_d1_congr : (7 : ℤ_[7]) ∣ u0_d1 - (5 : ℤ_[7])
  dv_d1 : ℤ_[7]
  hdv_d1_dvd : (7 : ℤ_[7]) ∣ dv_d1
  F_d1pos : ℤ_[7] → ℤ_[7]
  R_d1pos : ℤ_[7] → ℤ_[7]
  hF_d1pos : ∀ w, F_d1pos w = (7 : ℤ_[7]) * u0_d1 + (7 : ℤ_[7]) * dv_d1 * w + (7 : ℤ_[7]) ^ 2 * R_d1pos w
  t_d1pos : (u v : ℚ) → v ^ 2 = f13Q u → ℤ_[7]
  t_d1pos_zero_of_ann : ∀ u v h, diskAff u v h = T13Disk7.d1Pos →
    (∑ k : Fin 12, (w5 k : ℚ_[7]) * L (ajAff u v h) k = 0) → F_d1pos (t_d1pos u v h) = 0
  F_d1neg : ℤ_[7] → ℤ_[7]
  R_d1neg : ℤ_[7] → ℤ_[7]
  hF_d1neg : ∀ w, F_d1neg w = (7 : ℤ_[7]) * (-u0_d1) + (7 : ℤ_[7]) * dv_d1 * w + (7 : ℤ_[7]) ^ 2 * R_d1neg w
  t_d1neg : (u v : ℚ) → v ^ 2 = f13Q u → ℤ_[7]
  t_d1neg_zero_of_ann : ∀ u v h, diskAff u v h = T13Disk7.d1Neg →
    (∑ k : Fin 12, (w5 k : ℚ_[7]) * L (ajAff u v h) k = 0) → F_d1neg (t_d1neg u v h) = 0
  a0_d3 : ℤ_[7]
  b0_d3 : ℤ_[7]
  dA_d3 : ℤ_[7]
  dB_d3 : ℤ_[7]
  ha0_d3_congr : (7 : ℤ_[7]) ∣ a0_d3 - (2 : ℤ_[7])
  hb0_d3_congr : (7 : ℤ_[7]) ∣ b0_d3 - (0 : ℤ_[7])
  hdA_d3_congr : (7 : ℤ_[7]) ∣ dA_d3 - (5 : ℤ_[7])
  hdB_d3_congr : (7 : ℤ_[7]) ∣ dB_d3 - (2 : ℤ_[7])
  FA_d3pos : ℤ_[7] → ℤ_[7]
  FB_d3pos : ℤ_[7] → ℤ_[7]
  RA_d3pos : ℤ_[7] → ℤ_[7]
  RB_d3pos : ℤ_[7] → ℤ_[7]
  hFA_d3pos : ∀ w, FA_d3pos w = (7 : ℤ_[7]) * a0_d3 + (7 : ℤ_[7]) * dA_d3 * w + (7 : ℤ_[7]) ^ 2 * RA_d3pos w
  hFB_d3pos : ∀ w, FB_d3pos w = (7 : ℤ_[7]) * b0_d3 + (7 : ℤ_[7]) * dB_d3 * w + (7 : ℤ_[7]) ^ 2 * RB_d3pos w
  t_d3pos : (u v : ℚ) → v ^ 2 = f13Q u → ℤ_[7]
  t_d3pos_zero_of_ann : ∀ u v h, diskAff u v h = T13Disk7.d3Pos →
    (∑ k : Fin 12, (w1 k : ℚ_[7]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 12, (w2 k : ℚ_[7]) * L (ajAff u v h) k = 0) →
    FA_d3pos (t_d3pos u v h) = 0 ∧ FB_d3pos (t_d3pos u v h) = 0
  FA_d3neg : ℤ_[7] → ℤ_[7]
  FB_d3neg : ℤ_[7] → ℤ_[7]
  RA_d3neg : ℤ_[7] → ℤ_[7]
  RB_d3neg : ℤ_[7] → ℤ_[7]
  hFA_d3neg : ∀ w, FA_d3neg w = (7 : ℤ_[7]) * (-a0_d3) + (7 : ℤ_[7]) * dA_d3 * w + (7 : ℤ_[7]) ^ 2 * RA_d3neg w
  hFB_d3neg : ∀ w, FB_d3neg w = (7 : ℤ_[7]) * (-b0_d3) + (7 : ℤ_[7]) * dB_d3 * w + (7 : ℤ_[7]) ^ 2 * RB_d3neg w
  t_d3neg : (u v : ℚ) → v ^ 2 = f13Q u → ℤ_[7]
  t_d3neg_zero_of_ann : ∀ u v h, diskAff u v h = T13Disk7.d3Neg →
    (∑ k : Fin 12, (w1 k : ℚ_[7]) * L (ajAff u v h) k = 0) →
    (∑ k : Fin 12, (w2 k : ℚ_[7]) * L (ajAff u v h) k = 0) →
    FA_d3neg (t_d3neg u v h) = 0 ∧ FB_d3neg (t_d3neg u v h) = 0

attribute [instance] T13ColemanCertP7.instAddCommGroup

/-- Minimal irreducible Mathlib-missing AG interface for `t = 13`, `p = 7`, `GRH = 0`
(Branch B, genus 12, rank 2). Discharges disk assignment, `𝔽_7` reduction, Weierstrass
norm drop at `W = (6, 0)`, uniformizers, all `(0, ±16777216)` binomial power-series
`F_zpos/R_zpos/F_zneg/R_zneg`, the `W = (6, 0)` `F_tiny/R_tiny` field, AND all shifted
`F_shift`/`R_tiny_divP` involution-symmetric Strassmann fields on `(1, ±3)`, `(3, ±2)`. -/
structure T13MinimalAGInterfaceP7 where
  J : Type*
  [instAddCommGroup : AddCommGroup J]
  D : Fin 2 → J   -- [D0, D5]
  L : J →+ (Fin 12 → ℚ_[7])
  finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 2 → ℤ), n ≠ 0 ∧ n • x = ∑ i, c i • D i
  w1 : Fin 12 → ℤ_[7]
  ann1 : ∀ i : Fin 2, ∑ k : Fin 12, (w1 k : ℚ_[7]) * L (D i) k = 0
  w2 : Fin 12 → ℤ_[7]
  ann2 : ∀ i : Fin 2, ∑ k : Fin 12, (w2 k : ℚ_[7]) * L (D i) k = 0
  w5 : Fin 12 → ℤ_[7]
  ann5 : ∀ i : Fin 2, ∑ k : Fin 12, (w5 k : ℚ_[7]) * L (D i) k = 0
  w10 : Fin 12 → ℤ_[7]
  ann10 : ∀ i : Fin 2, ∑ k : Fin 12, (w10 k : ℚ_[7]) * L (D i) k = 0
  hw_z0_congr : (7 : ℤ_[7]) ∣ w2 0 - (3 : ℤ_[7])
  cW6 : ℤ_[7]
  hcW6_congr : (7 : ℤ_[7]) ∣ cW6 - (2 : ℤ_[7])
  ajAff : (u v : ℚ) → v ^ 2 = f13Q u → J
  /-- Since `C_13(𝔽_7)` only has `u ∈ {0, 1, 3, 6}`, ruling out `disk(∞)` suffices unconditionally! -/
  mw_sieve_not_inf : ∀ (u v : ℚ), v ^ 2 = f13Q u → ‖(u : ℚ_[7])‖ ≤ 1
  local_match_zpos : ∀ (u v : ℚ) (h : v ^ 2 = f13Q u),
    diskAff13_7 u v h = T13Disk7.zeroPos →
    (16777216 : ℚ_[7]) * (∑ k : Fin 12, (w2 k : ℚ_[7]) * L (ajAff u v h) k) =
      ∑ k : Fin 12, (w2 k : ℚ_[7]) * tinyIntegral (omega13_pos k) (w_pos13 u v h)
  local_match_zneg : ∀ (u v : ℚ) (h : v ^ 2 = f13Q u),
    diskAff13_7 u v h = T13Disk7.zeroNeg →
    (16777216 : ℚ_[7]) * (∑ k : Fin 12, (w2 k : ℚ_[7]) * L (ajAff u v h) k) =
      ∑ k : Fin 12, (w2 k : ℚ_[7]) * tinyIntegral (omega13_neg k) (w_neg13 u v h)
  -- Local series at Weierstrass disk W = (6, 0) (via w2, uniformizer v/7)
  cW6_series : ℕ → ℤ_[7]
  hcW6_series_0 : cW6_series 0 = cW6
  local_match_W6 : ∀ (u v : ℚ) (h : v ^ 2 = f13Q u),
    diskAff13_7 u v h = T13Disk7.W6 →
    ∃ s : ℚ_[7], s ≠ 0 ∧
      s * (∑ k : Fin 12, (w2 k : ℚ_[7]) * L (ajAff u v h) k) =
        tinyIntegral cW6_series (w_W6_13 u v h)
  -- Local series on `(1, ±3)` (single w5, involution-symmetric)
  u0_d1 : ℤ_[7]
  hu0_d1_congr : (7 : ℤ_[7]) ∣ u0_d1 - (5 : ℤ_[7])
  dv_d1 : ℤ_[7]
  hdv_d1_dvd : (7 : ℤ_[7]) ∣ dv_d1
  c_d1 : ℕ → ℤ_[7]
  hc_d1_0 : c_d1 0 = dv_d1
  local_match_d1pos : ∀ u v h, diskAff13_7 u v h = T13Disk7.d1Pos →
    ∃ s : ℚ_[7], s ≠ 0 ∧
      s * (∑ k : Fin 12, (w5 k : ℚ_[7]) * L (ajAff u v h) k) =
        ((7 : ℤ_[7]) * u0_d1 : ℚ_[7]) + tinyIntegral c_d1 (w_d1_13 u v h)
  local_match_d1neg : ∀ u v h, diskAff13_7 u v h = T13Disk7.d1Neg →
    ∃ s : ℚ_[7], s ≠ 0 ∧
      s * (∑ k : Fin 12, (w5 k : ℚ_[7]) * L (ajAff u v h) k) =
        ((7 : ℤ_[7]) * u0_d1 : ℚ_[7]) + tinyIntegral c_d1 (-(w_d1_13 u v h))
  -- Local series on `(3, ±2)` (2-diff det (w1, w2), involution-symmetric)
  a0_d3 : ℤ_[7]
  b0_d3 : ℤ_[7]
  dA_d3 : ℤ_[7]
  dB_d3 : ℤ_[7]
  ha0_d3_congr : (7 : ℤ_[7]) ∣ a0_d3 - (2 : ℤ_[7])
  hb0_d3_congr : (7 : ℤ_[7]) ∣ b0_d3 - (0 : ℤ_[7])
  hdA_d3_congr : (7 : ℤ_[7]) ∣ dA_d3 - (5 : ℤ_[7])
  hdB_d3_congr : (7 : ℤ_[7]) ∣ dB_d3 - (2 : ℤ_[7])
  cA_d3 : ℕ → ℤ_[7]
  cB_d3 : ℕ → ℤ_[7]
  hcA_d3_0 : cA_d3 0 = dA_d3
  hcB_d3_0 : cB_d3 0 = dB_d3
  local_match_d3pos : ∀ u v h, diskAff13_7 u v h = T13Disk7.d3Pos →
    ∃ s : ℚ_[7], s ≠ 0 ∧
      s * (∑ k : Fin 12, (w1 k : ℚ_[7]) * L (ajAff u v h) k) =
        ((7 : ℤ_[7]) * a0_d3 : ℚ_[7]) + tinyIntegral cA_d3 (w_d3_13 u v h) ∧
      s * (∑ k : Fin 12, (w2 k : ℚ_[7]) * L (ajAff u v h) k) =
        ((7 : ℤ_[7]) * b0_d3 : ℚ_[7]) + tinyIntegral cB_d3 (w_d3_13 u v h)
  local_match_d3neg : ∀ u v h, diskAff13_7 u v h = T13Disk7.d3Neg →
    ∃ s : ℚ_[7], s ≠ 0 ∧
      s * (∑ k : Fin 12, (w1 k : ℚ_[7]) * L (ajAff u v h) k) =
        ((7 : ℤ_[7]) * a0_d3 : ℚ_[7]) + tinyIntegral cA_d3 (-(w_d3_13 u v h)) ∧
      s * (∑ k : Fin 12, (w2 k : ℚ_[7]) * L (ajAff u v h) k) =
        ((7 : ℤ_[7]) * b0_d3 : ℚ_[7]) + tinyIntegral cB_d3 (-(w_d3_13 u v h))

attribute [instance] T13MinimalAGInterfaceP7.instAddCommGroup

noncomputable def T13MinimalAGInterfaceP7.toColemanCertP7
    (m : T13MinimalAGInterfaceP7) : T13ColemanCertP7 where
  J := m.J; D := m.D; L := m.L; finite_index := m.finite_index
  w1 := m.w1; ann1 := m.ann1; w2 := m.w2; ann2 := m.ann2
  w5 := m.w5; ann5 := m.ann5; w10 := m.w10; ann10 := m.ann10
  hw_z0_congr := m.hw_z0_congr; cW6 := m.cW6; hcW6_congr := m.hcW6_congr
  ajAff := m.ajAff
  diskAff := diskAff13_7
  not_inf_of_affine := fun u v h => diskAff13_7_ne_inf_of_norm_le_one h (m.mw_sieve_not_inf u v h)
  F_zpos := F_tiny (by norm_num) (fun k => ∑ j : Fin 12, m.w2 j * omega13_pos j k)
  R_zpos := R_tiny (by norm_num) (fun k => ∑ j : Fin 12, m.w2 j * omega13_pos j k)
  hF_zpos_0 := F_tiny_zero (by norm_num) _
  hF_zpos_eq := fun w => by simp [F_tiny, omega13_pos_eval_zero]
  hR_zpos_dvd := R_tiny_dvd (by norm_num) _
  t_zpos := w_pos13
  t_zpos_zero_of_ann := by
    intro u v h hd hann
    apply F_tiny_eq_zero_of_tinyIntegral_eq_zero (by norm_num)
    rw [tinyIntegral_finset_sum (by norm_num) Finset.univ m.w2 omega13_pos,
      ← m.local_match_zpos u v h hd, hann, mul_zero]
  u_eq_zero_of_t_zpos := u_eq_zero_of_w_pos13_zero
  F_zneg := F_tiny (by norm_num) (fun k => ∑ j : Fin 12, m.w2 j * omega13_neg j k)
  R_zneg := R_tiny (by norm_num) (fun k => ∑ j : Fin 12, m.w2 j * omega13_neg j k)
  hF_zneg_0 := F_tiny_zero (by norm_num) _
  hF_zneg_eq := fun w => by simp [F_tiny, omega13_neg_eval_zero]
  hR_zneg_dvd := R_tiny_dvd (by norm_num) _
  t_zneg := w_neg13
  t_zneg_zero_of_ann := by
    intro u v h hd hann
    apply F_tiny_eq_zero_of_tinyIntegral_eq_zero (by norm_num)
    rw [tinyIntegral_finset_sum (by norm_num) Finset.univ m.w2 omega13_neg,
      ← m.local_match_zneg u v h hd, hann, mul_zero]
  u_eq_zero_of_t_zneg := u_eq_zero_of_w_neg13_zero
  F_W6 := F_tiny (by norm_num) m.cW6_series
  R_W6 := R_tiny (by norm_num) m.cW6_series
  hF_W6_0 := F_tiny_zero (by norm_num) _
  hF_W6_eq := fun w => by unfold F_tiny; rw [m.hcW6_series_0]
  hR_W6_dvd := R_tiny_dvd (by norm_num) _
  t_W6 := w_W6_13
  t_W6_zero_of_ann := by
    intro u v h hd hann
    obtain ⟨s, _, hm⟩ := m.local_match_W6 u v h hd
    apply F_tiny_eq_zero_of_tinyIntegral_eq_zero (by norm_num)
    rw [← hm, hann, mul_zero]
  v_eq_zero_of_t_W6 := v_eq_zero_of_w_W6_13_zero
  u0_d1 := m.u0_d1; hu0_d1_congr := m.hu0_d1_congr
  dv_d1 := m.dv_d1; hdv_d1_dvd := m.hdv_d1_dvd
  F_d1pos := F_shift (by norm_num) ((7 : ℤ_[7]) * m.u0_d1) m.c_d1
  R_d1pos := R_tiny_divP (by norm_num) m.c_d1
  hF_d1pos := fun w => by
    have h := F_shift_eq_p_mul (p := 7) (by norm_num) m.u0_d1 m.c_d1 w
    rw [m.hc_d1_0] at h; simpa using h
  t_d1pos := w_d1_13
  t_d1pos_zero_of_ann := by
    intro u v h hd hann
    obtain ⟨s, _, hm⟩ := m.local_match_d1pos u v h hd
    exact F_shift_eq_zero_of_add_tinyIntegral_eq_zero (by norm_num)
      (by push_cast; rw [← hm, hann, mul_zero])
  F_d1neg := fun w => -F_shift (by norm_num) ((7 : ℤ_[7]) * m.u0_d1) m.c_d1 (-w)
  R_d1neg := fun w => -R_tiny_divP (by norm_num) m.c_d1 (-w)
  hF_d1neg := fun w => by
    have h := neg_F_shift_eq_p_mul (p := 7) (by norm_num) m.u0_d1 m.c_d1 w
    rw [m.hc_d1_0] at h; simpa using h
  t_d1neg := w_d1_13
  t_d1neg_zero_of_ann := by
    intro u v h hd hann
    obtain ⟨s, _, hm⟩ := m.local_match_d1neg u v h hd
    exact neg_eq_zero.mpr (F_shift_eq_zero_of_add_tinyIntegral_eq_zero (by norm_num)
      (by push_cast; rw [← hm, hann, mul_zero]))
  a0_d3 := m.a0_d3; b0_d3 := m.b0_d3; dA_d3 := m.dA_d3; dB_d3 := m.dB_d3
  ha0_d3_congr := m.ha0_d3_congr; hb0_d3_congr := m.hb0_d3_congr
  hdA_d3_congr := m.hdA_d3_congr; hdB_d3_congr := m.hdB_d3_congr
  FA_d3pos := F_shift (by norm_num) ((7 : ℤ_[7]) * m.a0_d3) m.cA_d3
  FB_d3pos := F_shift (by norm_num) ((7 : ℤ_[7]) * m.b0_d3) m.cB_d3
  RA_d3pos := R_tiny_divP (by norm_num) m.cA_d3
  RB_d3pos := R_tiny_divP (by norm_num) m.cB_d3
  hFA_d3pos := fun w => by
    have h := F_shift_eq_p_mul (p := 7) (by norm_num) m.a0_d3 m.cA_d3 w
    rw [m.hcA_d3_0] at h; simpa using h
  hFB_d3pos := fun w => by
    have h := F_shift_eq_p_mul (p := 7) (by norm_num) m.b0_d3 m.cB_d3 w
    rw [m.hcB_d3_0] at h; simpa using h
  t_d3pos := w_d3_13
  t_d3pos_zero_of_ann := by
    intro u v h hd hann1 hann2
    obtain ⟨s, _, hm1, hm2⟩ := m.local_match_d3pos u v h hd
    exact ⟨F_shift_eq_zero_of_add_tinyIntegral_eq_zero (by norm_num)
            (by push_cast; rw [← hm1, hann1, mul_zero]),
           F_shift_eq_zero_of_add_tinyIntegral_eq_zero (by norm_num)
            (by push_cast; rw [← hm2, hann2, mul_zero])⟩
  FA_d3neg := fun w => -F_shift (by norm_num) ((7 : ℤ_[7]) * m.a0_d3) m.cA_d3 (-w)
  FB_d3neg := fun w => -F_shift (by norm_num) ((7 : ℤ_[7]) * m.b0_d3) m.cB_d3 (-w)
  RA_d3neg := fun w => -R_tiny_divP (by norm_num) m.cA_d3 (-w)
  RB_d3neg := fun w => -R_tiny_divP (by norm_num) m.cB_d3 (-w)
  hFA_d3neg := fun w => by
    have h := neg_F_shift_eq_p_mul (p := 7) (by norm_num) m.a0_d3 m.cA_d3 w
    rw [m.hcA_d3_0] at h; simpa using h
  hFB_d3neg := fun w => by
    have h := neg_F_shift_eq_p_mul (p := 7) (by norm_num) m.b0_d3 m.cB_d3 w
    rw [m.hcB_d3_0] at h; simpa using h
  t_d3neg := w_d3_13
  t_d3neg_zero_of_ann := by
    intro u v h hd hann1 hann2
    obtain ⟨s, _, hm1, hm2⟩ := m.local_match_d3neg u v h hd
    exact ⟨neg_eq_zero.mpr (F_shift_eq_zero_of_add_tinyIntegral_eq_zero (by norm_num)
            (by push_cast; rw [← hm1, hann1, mul_zero])),
           neg_eq_zero.mpr (F_shift_eq_zero_of_add_tinyIntegral_eq_zero (by norm_num)
            (by push_cast; rw [← hm2, hann2, mul_zero]))⟩

theorem t13_p7_C13_affine_u_eq_zero_of_minimal_ag (m : T13MinimalAGInterfaceP7)
    (u v : ℚ) (h : v ^ 2 = f13Q u) : u = 0 := by
  let cert := m.toColemanCertP7
  have h_w1 := annihilates_2_all_of_finite_index cert.L cert.D cert.finite_index
    cert.w1 cert.ann1 (cert.ajAff u v h)
  have h_w2 := annihilates_2_all_of_finite_index cert.L cert.D cert.finite_index
    cert.w2 cert.ann2 (cert.ajAff u v h)
  have h_w5 := annihilates_2_all_of_finite_index cert.L cert.D cert.finite_index
    cert.w5 cert.ann5 (cert.ajAff u v h)
  have hz0_u := t13_unit_w2_0_of_congr cert.hw_z0_congr
  match hd : cert.diskAff u v h with
  | T13Disk7.inf => exact absurd hd (cert.not_inf_of_affine u v h)
  | T13Disk7.zeroPos =>
    exact cert.u_eq_zero_of_t_zpos u v h hd
      (strassmann_unique_zero_at_zero cert.hF_zpos_0 cert.hF_zpos_eq hz0_u
        cert.hR_zpos_dvd _ (cert.t_zpos_zero_of_ann u v h hd h_w2))
  | T13Disk7.zeroNeg =>
    exact cert.u_eq_zero_of_t_zneg u v h hd
      (strassmann_unique_zero_at_zero cert.hF_zneg_0 cert.hF_zneg_eq (not_dvd_p_neg hz0_u)
        cert.hR_zneg_dvd _ (cert.t_zneg_zero_of_ann u v h hd h_w2))
  | T13Disk7.W6 =>
    have hcu := not_dvd_p_of_congr_int cert.hcW6_congr t13_unit_W6_int
    have hv0 := cert.v_eq_zero_of_t_W6 u v h hd
      (strassmann_unique_zero_at_zero cert.hF_W6_0 cert.hF_W6_eq hcu
        cert.hR_W6_dvd _ (cert.t_W6_zero_of_ann u v h hd h_w2))
    exfalso; apply f13Q_ne_zero u; rw [← h, hv0]; norm_num
  | T13Disk7.d1Pos =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d1_congr t13_unit_d1_int
    exact absurd (cert.t_d1pos_zero_of_ann u v h hd h_w5)
      (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d1pos hu cert.hdv_d1_dvd _)
  | T13Disk7.d1Neg =>
    have hu := not_dvd_p_of_congr_int cert.hu0_d1_congr t13_unit_d1_int
    exact absurd (cert.t_d1neg_zero_of_ann u v h hd h_w5)
      (strassmann_no_zero_val1_deriv_dvd_p cert.hF_d1neg (not_dvd_p_neg hu) cert.hdv_d1_dvd _)
  | T13Disk7.d3Pos =>
    have hdet := t13_det_d3_of_congr cert.ha0_d3_congr cert.hb0_d3_congr
      cert.hdA_d3_congr cert.hdB_d3_congr
    exact absurd (cert.t_d3pos_zero_of_ann u v h hd h_w1 h_w2)
      (strassmann_two_diff_no_common_zero cert.hFA_d3pos cert.hFB_d3pos hdet _)
  | T13Disk7.d3Neg =>
    have hdet := t13_det_d3_of_congr cert.ha0_d3_congr cert.hb0_d3_congr
      cert.hdA_d3_congr cert.hdB_d3_congr
    exact absurd (cert.t_d3neg_zero_of_ann u v h hd h_w1 h_w2)
      (strassmann_involution_symmetric cert.hFA_d3neg cert.hFB_d3neg hdet _)

theorem t13_p7_no_pos_goormaghtigh_of_minimal_ag (m : T13MinimalAGInterfaceP7)
    {x y : ℕ} (hy : 0 < y) (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 26, y ^ i) : False :=
  no_t13_goormaghtigh_of_C13_affine (t13_p7_C13_affine_u_eq_zero_of_minimal_ag m) hy h

theorem t13_p7_no_raw_of_minimal_ag (m : T13MinimalAGInterfaceP7)
    {x y : ℕ} (hy : 2 ≤ y) (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 26 - 1) : False :=
  no_t13_raw_of_C13_affine (t13_p7_C13_affine_u_eq_zero_of_minimal_ag m) hy h

/-! ### Section 6: Axiom audit -/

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
#print axioms dvd_det2_sub
#print axioms dvd_det4_sub
#print axioms annihilates_2_all_of_finite_index
#print axioms strassmann_no_zero_val1_deriv_dvd_p
-- t = 11
#print axioms f11Q_eq_geomCurveQ
#print axioms t11_goormaghtigh_to_C11
#print axioms t11_D3_on_C11
#print axioms t11_D7_on_C11
#print axioms t11_lll11_on_C11
#print axioms f11Q_ne_zero
#print axioms t11_orbit_orders_dvd_card
#print axioms t11AffinePts7_complete
#print axioms t11_known_reduction_7
#print axioms t11_reduction_u_mod7
#print axioms t11_minor_v7_eq_4
#print axioms t11_minor_det_ne_zero_of_congr
#print axioms t11_ortho_mod_7_5
#print axioms t11_unit_w1_0_witness
#print axioms t11_unit_w6_9_witness
#print axioms t11_disk1_w4_unit_and_deriv
#print axioms t11_disk2_w1_unit_and_deriv
#print axioms t11_det_disk3_v7_eq_1
#print axioms t11_det_disk3_of_congr
#print axioms t11_det_disk4_v7_eq_1
#print axioms t11_det_disk4_of_congr
#print axioms t11_p7_disk0_dichotomy
#print axioms t11_p7_disk1_dichotomy
#print axioms t11_p7_disk2_dichotomy
#print axioms t11_p7_disk3_dichotomy
#print axioms t11_p7_disk4_dichotomy
#print axioms diskAff11_7_ne_inf_of_norm_le_one
#print axioms u_eq_zero_of_w_pos11_zero
#print axioms u_eq_zero_of_w_neg11_zero
#print axioms omega11_pos_eval_zero
#print axioms omega11_neg_eval_zero
#print axioms T11MinimalAGInterfaceP7.toColemanCertP7
#print axioms t11_p7_C11_affine_u_eq_zero_of_minimal_ag
#print axioms t11_p7_no_pos_goormaghtigh_of_minimal_ag
#print axioms t11_p7_no_raw_of_minimal_ag
-- t = 13
#print axioms f13Q_eq_geomCurveQ
#print axioms t13_goormaghtigh_to_C13
#print axioms f13Q_ne_zero
#print axioms t13_orbit_orders_dvd_card
#print axioms t13AffinePts7_complete
#print axioms t13_known_reduction_7
#print axioms t13_reduction_u_mod7
#print axioms t13_minor_v7_eq_2
#print axioms t13_minor_det_ne_zero_of_congr
#print axioms t13_ortho_mod_7_4
#print axioms t13_unit_w2_0_witness
#print axioms t13_unit_w2_0_of_congr
#print axioms t13_det_d3_of_congr
#print axioms t13_p7_disk0_dichotomy
#print axioms t13_p7_d1_dichotomy
#print axioms t13_p7_d3_dichotomy
#print axioms t13_p7_weierstrass_norm_v
#print axioms diskAff13_7_ne_inf_of_norm_le_one
#print axioms u_eq_zero_of_w_pos13_zero
#print axioms u_eq_zero_of_w_neg13_zero
#print axioms v_eq_zero_of_w_W6_13_zero
#print axioms omega13_pos_eval_zero
#print axioms omega13_neg_eval_zero
#print axioms T13MinimalAGInterfaceP7.toColemanCertP7
#print axioms t13_p7_C13_affine_u_eq_zero_of_minimal_ag
#print axioms t13_p7_no_pos_goormaghtigh_of_minimal_ag
#print axioms t13_p7_no_raw_of_minimal_ag

end Wall2GRH0T11T13ColemanBridge
