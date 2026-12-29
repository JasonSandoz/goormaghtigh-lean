/-
  Wall 2 Coleman Analytic Bridge (`namespace Wall2ColemanAnalyticBridge`).

  Standalone, Mathlib-only Lean 4 formalization of the `p`-adic Coleman
  power-series integration and Strassmann zero-uniqueness bridge (`p ≥ 5`)
  connecting all 17 `wall2_t*_coleman_cert.lean` certificates (starting with
  `t = 3`, `GRH=0`) to convergent analytic `p`-adic integration on residue disks.

  Contents:
  1. Exact `p`-adic valuation lower bounds on `(k + 1) - padicValNat p (k + 1)`
     for any prime `p ≥ 5` (including linear growth `m ≤ 2 * (m - v_p(m))`,
     strict dominance over the linear and quadratic terms, and divergence to `∞`).
  2. `ℤ_[p]` divisibility and norm helpers (`natCast_factor_padicVal`,
     `exists_padicInt_dvd_of_norm_le`).
  3. Formal/convergent `ℤ_[p]` power series `c : ℕ → ℤ_[p]` on `pℤ_[p]`,
     term-by-term formal integration
       `termInt c k u = (c k : ℚ_[p]) * ((p : ℚ_[p]) * (u : ℚ_[p])) ^ (k + 1) / (k + 1)`,
     exact per-term and finite-tail valuation/norm bounds, Cauchy convergence
     and `Summable` of `∑' k, termInt c k u` in `ℚ_[p]`, closed-ball `ℤ_[p]`
     divisibility bounds on infinite tails, and strict tail domination by the
     linear term when `v_p(c 0) = 0`.
  4. `ℤ_[p]`-valued scaled integral (`(1/p) * tinyIntegral c u`) and exact
     remainder decompositions matching the `F, R` hypothesis shapes of
     `wall2_t*_coleman_cert.lean`.
  5. Single-differential and 2-differential analytic Strassmann zero-uniqueness
     and no-zero theorems on `pℤ_[p]` (`tsum` form and `ℤ_[p]` decomposition
     form, including hyperelliptic involution symmetries and Weierstrass disks),
     covering all 7 Strassmann lemma shapes used across the 17 certificates.
  6. Explicit minimal global algebraic-geometry bridge structure
     `T3GlobalAGBridgeP13` (plus documentation) isolating the exact remaining
     global obligations needed to instantiate `T3ColemanCertP13` end-to-end,
     and proving that `T3GlobalAGBridgeP13` discharges all local analytic
     power-series and Strassmann obligations unconditionally.

  Zero `sorry`, zero warnings, strictly standard axioms
  (`propext`, `Classical.choice`, `Quot.sound`).
-/

import Mathlib.NumberTheory.Padics.PadicIntegers
import Mathlib.NumberTheory.Padics.PadicVal.Basic
import Mathlib.Topology.Algebra.InfiniteSum.Nonarchimedean
import Mathlib.Analysis.Normed.Group.Ultra
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.LinearCombination

namespace Wall2ColemanAnalyticBridge

open scoped BigOperators
open Filter

/-! ### Section 1: Exact `p`-adic valuation lower bounds (`p ≥ 5`) -/

/-- For every `v ≥ 1`, `v + 3 ≤ 5 ^ v`. -/
theorem add_three_le_five_pow : ∀ v : ℕ, 1 ≤ v → v + 3 ≤ 5 ^ v
  | 0, hv => by omega
  | 1, _ => by norm_num
  | v + 2, _ => by
    have ih : v + 1 + 3 ≤ 5 ^ (v + 1) := add_three_le_five_pow (v + 1) (by omega)
    have hpow : 5 ^ (v + 2) = 5 * 5 ^ (v + 1) := by ring
    omega

/-- For every `v : ℕ`, `2 * v ≤ 5 ^ v`. -/
theorem two_mul_le_five_pow : ∀ v : ℕ, 2 * v ≤ 5 ^ v
  | 0 => by norm_num
  | v + 1 => by
    have ih : 2 * v ≤ 5 ^ v := two_mul_le_five_pow v
    have hpos : 1 ≤ 5 ^ v := Nat.one_le_pow v 5 (by norm_num)
    have hpow : 5 ^ (v + 1) = 5 * 5 ^ v := by ring
    omega

/-- For any prime `p` and `m ≠ 0`, `padicValNat p m ≤ m`. -/
theorem padicValNat_le_self {p m : ℕ} (hp : p.Prime) (hm : m ≠ 0) :
    padicValNat p m ≤ m := by
  have hdvd : p ^ padicValNat p m ∣ m := pow_padicValNat_dvd
  have hpow_le : p ^ padicValNat p m ≤ m := Nat.le_of_dvd (Nat.pos_of_ne_zero hm) hdvd
  have hlt : padicValNat p m < p ^ padicValNat p m := Nat.lt_pow_self hp.one_lt
  omega

/-- For `p ≥ 5` and `m ≠ 0`, `2 * padicValNat p m ≤ m`. -/
theorem two_mul_padicValNat_le {p m : ℕ} (hp5 : 5 ≤ p) (hm : m ≠ 0) :
    2 * padicValNat p m ≤ m := by
  set v := padicValNat p m
  have hdvd : p ^ v ∣ m := pow_padicValNat_dvd
  have hle : p ^ v ≤ m := Nat.le_of_dvd (Nat.pos_of_ne_zero hm) hdvd
  have h5le : 5 ^ v ≤ p ^ v := Nat.pow_le_pow_left hp5 v
  have hbound : 2 * v ≤ 5 ^ v := two_mul_le_five_pow v
  omega

/-- Linear lower bound: for `p ≥ 5` and `m ≠ 0`, `m ≤ 2 * (m - padicValNat p m)`. -/
theorem le_two_mul_tail_exp {p m : ℕ} (hp5 : 5 ≤ p) (hm : m ≠ 0) :
    m ≤ 2 * (m - padicValNat p m) := by
  have h := two_mul_padicValNat_le hp5 hm
  omega

/-- For `p ≥ 5` and `m ≥ 3`, `padicValNat p m + 3 ≤ m`. -/
theorem padicValNat_add_three_le {p m : ℕ} (hp5 : 5 ≤ p) (hm : 3 ≤ m) :
    padicValNat p m + 3 ≤ m := by
  set v := padicValNat p m
  by_cases hv : v = 0
  · omega
  · have hdvd : p ^ v ∣ m := pow_padicValNat_dvd
    have hle : p ^ v ≤ m := Nat.le_of_dvd (by omega) hdvd
    have h5le : 5 ^ v ≤ p ^ v := Nat.pow_le_pow_left hp5 v
    have hbound : v + 3 ≤ 5 ^ v := add_three_le_five_pow v (Nat.pos_of_ne_zero hv)
    omega

/-- For `p ≥ 5` and `m ≥ 2`, `2 ≤ m - padicValNat p m`. -/
theorem tail_exp_ge_two {p m : ℕ} (hp5 : 5 ≤ p) (hm : 2 ≤ m) :
    2 ≤ m - padicValNat p m := by
  by_cases hm2 : m = 2
  · subst hm2
    have hndvd : ¬ p ∣ 2 := fun h => by
      have := Nat.le_of_dvd (by norm_num) h
      omega
    have hv0 : padicValNat p 2 = 0 := padicValNat.eq_zero_of_not_dvd hndvd
    omega
  · have h3 := padicValNat_add_three_le hp5 (by omega : 3 ≤ m)
    omega

/-- For `p ≥ 5` and `m ≥ 3`, `3 ≤ m - padicValNat p m`. -/
theorem tail_exp_ge_three {p m : ℕ} (hp5 : 5 ≤ p) (hm : 3 ≤ m) :
    3 ≤ m - padicValNat p m := by
  have h3 := padicValNat_add_three_le hp5 hm
  omega

/-- Strict dominance over the linear term (`k = 0`, exponent `1`) for all `k ≥ 1`. -/
theorem tail_exp_gt_linear {p k : ℕ} (hp5 : 5 ≤ p) (hk : 1 ≤ k) :
    1 < (k + 1) - padicValNat p (k + 1) := by
  have h2 := tail_exp_ge_two hp5 (by omega : 2 ≤ k + 1)
  omega

/-- Strict dominance over the quadratic term (`k = 1`, exponent `2`) for all `k ≥ 2`. -/
theorem tail_exp_gt_quadratic {p k : ℕ} (hp5 : 5 ≤ p) (hk : 2 ≤ k) :
    2 < (k + 1) - padicValNat p (k + 1) := by
  have h3 := tail_exp_ge_three hp5 (by omega : 3 ≤ k + 1)
  omega

/-- Explicit threshold: for `p ≥ 5` and any `B : ℕ`, `k ≥ 2 * B` implies
`B ≤ (k + 1) - padicValNat p (k + 1)`. -/
theorem tail_exp_ge_of_ge_two_mul {p B k : ℕ} (hp5 : 5 ≤ p) (hk : 2 * B ≤ k) :
    B ≤ (k + 1) - padicValNat p (k + 1) := by
  have h := le_two_mul_tail_exp hp5 (m := k + 1) (Nat.succ_ne_zero k)
  omega

/-- Strict jump along prime-power blocks: for any `p ≥ 5` and `a, b : ℕ` with `a ≥ 1`,
if `b ≥ 2 * a`, then `a - v_p(a) < b - v_p(b)`. -/
theorem tail_exp_strict_mono_double {p a b : ℕ} (hp5 : 5 ≤ p) (ha : a ≠ 0) (hab : 2 * a ≤ b) :
    a - padicValNat p a < b - padicValNat p b := by
  have hb0 : b ≠ 0 := by omega
  have h2 := le_two_mul_tail_exp hp5 hb0
  by_cases hv : padicValNat p a = 0
  · have hstrict : a - padicValNat p a = a := by omega
    by_cases ha1 : a = 1
    · subst ha1
      have hge2 := tail_exp_ge_two hp5 (by omega : 2 ≤ b)
      omega
    · have hvb := padicValNat_add_three_le hp5 (by omega : 3 ≤ b)
      have h5 : 2 * padicValNat p b ≤ b := two_mul_padicValNat_le hp5 hb0
      by_cases hb4 : b ≤ 4
      · have hvb0 : padicValNat p b = 0 := padicValNat.eq_zero_of_not_dvd fun h => by
          have := Nat.le_of_dvd (by omega) h; omega
        omega
      · have : 2 * (a - padicValNat p a) = 2 * a := by omega
        by_cases hvb0 : padicValNat p b = 0
        · omega
        · have hdvd : p ^ padicValNat p b ∣ b := pow_padicValNat_dvd
          have hle : p ^ padicValNat p b ≤ b := Nat.le_of_dvd (by omega) hdvd
          have h5le : 5 ^ padicValNat p b ≤ p ^ padicValNat p b := Nat.pow_le_pow_left hp5 _
          have h3 : 3 * padicValNat p b ≤ 5 ^ padicValNat p b := by
            have := add_three_le_five_pow (padicValNat p b) (Nat.pos_of_ne_zero hvb0)
            cases hvv : padicValNat p b with
            | zero => omega
            | succ n =>
              have hsub : 5 ^ (n + 1) = 5 * 5 ^ n := by ring
              have h2n := two_mul_le_five_pow n
              have h1n : 1 ≤ 5 ^ n := Nat.one_le_pow n 5 (by norm_num)
              rw [hvv] at *
              omega
          omega
  · have hv1 : 1 ≤ padicValNat p a := Nat.pos_of_ne_zero hv
    have hdvd : p ^ padicValNat p a ∣ a := pow_padicValNat_dvd
    have hle : p ^ padicValNat p a ≤ a := Nat.le_of_dvd (Nat.pos_of_ne_zero ha) hdvd
    have h5le : 5 ^ padicValNat p a ≤ p ^ padicValNat p a := Nat.pow_le_pow_left hp5 _
    omega

/-- The exponent sequence `k ↦ (k + 1) - padicValNat p (k + 1)` tends to `+∞`. -/
theorem tail_exp_tendsto_atTop {p : ℕ} (hp5 : 5 ≤ p) :
    Tendsto (fun k : ℕ => (k + 1) - padicValNat p (k + 1)) atTop atTop := by
  rw [Filter.tendsto_atTop_atTop]
  intro B
  exact ⟨2 * B, fun k hk => tail_exp_ge_of_ge_two_mul hp5 hk⟩

/-! ### Section 2: `ℤ_[p]` divisibility and norm helpers -/

/-- The prime `p` cast to `ℤ_[p]` is nonzero. -/
theorem prime_cast_ne_zero (p : ℕ) [hp : Fact p.Prime] : (p : ℤ_[p]) ≠ 0 := by
  intro h
  have hq : (p : ℚ_[p]) = 0 := by
    have := congrArg (fun x : ℤ_[p] => (x : ℚ_[p])) h
    simpa using this
  exact Nat.cast_ne_zero.mpr hp.out.ne_zero hq

/-- The prime `p` cast to `ℚ_[p]` is nonzero. -/
theorem prime_q_ne_zero (p : ℕ) [hp : Fact p.Prime] : (p : ℚ_[p]) ≠ 0 :=
  Nat.cast_ne_zero.mpr hp.out.ne_zero

/-- Negation preserves non-divisibility by `p` in `ℤ_[p]`. -/
theorem not_dvd_p_neg {p : ℕ} [Fact p.Prime] {x : ℤ_[p]}
    (hx : ¬ ((p : ℤ_[p]) ∣ x)) : ¬ ((p : ℤ_[p]) ∣ -x) := by
  intro h
  exact hx (by simpa using dvd_neg.mp h)

/-- Multiplication by a sign `±1` preserves non-divisibility by `p` in `ℤ_[p]`. -/
theorem not_dvd_p_mul_sign {p : ℕ} [Fact p.Prime] {s x : ℤ_[p]}
    (hs : s = 1 ∨ s = -1) (hx : ¬ ((p : ℤ_[p]) ∣ x)) :
    ¬ ((p : ℤ_[p]) ∣ s * x) := by
  rcases hs with rfl | rfl
  · simpa using hx
  · simpa using not_dvd_p_neg hx

/-- A natural number not divisible by `p` casts to a unit in `ℤ_[p]`. -/
theorem isUnit_natCast_of_not_dvd {p m : ℕ} [Fact p.Prime] (hm : ¬ p ∣ m) :
    IsUnit (m : ℤ_[p]) := by
  by_contra h
  rw [PadicInt.not_isUnit_iff] at h
  have h' : ‖((m : ℤ) : ℤ_[p])‖ < 1 := by simpa using h
  rw [PadicInt.norm_int_lt_one_iff_dvd] at h'
  exact hm (Int.natCast_dvd_natCast.mp h')

/-- Factor any nonzero `m : ℕ` in `ℤ_[p]` as `p ^ (padicValNat p m) * u` with `u` a unit. -/
theorem natCast_factor_padicVal {p m : ℕ} [Fact p.Prime] (hm : m ≠ 0) :
    ∃ u : ℤ_[p]ˣ, (m : ℤ_[p]) = (p : ℤ_[p]) ^ padicValNat p m * (u : ℤ_[p]) := by
  set v := padicValNat p m
  obtain ⟨q, hq⟩ := pow_padicValNat_dvd (p := p) (n := m)
  have hndvd : ¬ p ∣ q := by
    intro hpq
    have hpdvd : p ^ (v + 1) ∣ m := by
      rw [hq, pow_succ]
      exact mul_dvd_mul_left (p ^ v) hpq
    have hle : v + 1 ≤ v := (padicValNat_dvd_iff_le hm).mp hpdvd
    omega
  obtain ⟨u, hu⟩ := isUnit_natCast_of_not_dvd hndvd
  refine ⟨u, ?_⟩
  have hcast : (m : ℤ_[p]) = (p : ℤ_[p]) ^ v * (q : ℤ_[p]) := by
    rw [hq]; push_cast; ring
  rw [hcast, hu]

/-- Any `x : ℤ_[p]` not divisible by `p` has `p`-adic norm `1`. -/
theorem norm_eq_one_of_not_dvd_p {p : ℕ} [Fact p.Prime] {x : ℤ_[p]}
    (hx : ¬ ((p : ℤ_[p]) ∣ x)) : ‖x‖ = 1 := by
  apply le_antisymm (PadicInt.norm_le_one x)
  by_contra hlt
  push Not at hlt
  exact hx ((PadicInt.norm_lt_one_iff_dvd x).mp hlt)

/-- The `p`-adic norm of `(p : ℚ_[p]) ^ n` equals `((p : ℝ)⁻¹) ^ n`. -/
theorem norm_pow_p {p : ℕ} [Fact p.Prime] (n : ℕ) :
    ‖(p : ℚ_[p]) ^ n‖ = ((p : ℝ)⁻¹) ^ n := by
  rw [norm_pow, Padic.norm_p]

/-- `‖(p : ℚ_[p]) ^ n‖ = (p : ℝ) ^ (-(n : ℤ))`. -/
theorem norm_pow_p_zpow {p : ℕ} [Fact p.Prime] (n : ℕ) :
    ‖(p : ℚ_[p]) ^ n‖ = (p : ℝ) ^ (-(n : ℤ)) := by
  rw [norm_pow_p, zpow_neg, zpow_natCast, inv_pow]

/-- Monotonicity of `((p : ℝ)⁻¹) ^ n` in the exponent `n`. -/
theorem inv_p_pow_le {p m n : ℕ} [hp : Fact p.Prime] (hmn : m ≤ n) :
    ((p : ℝ)⁻¹) ^ n ≤ ((p : ℝ)⁻¹) ^ m := by
  have hp1 : (1 : ℝ) ≤ (p : ℝ) := by exact_mod_cast hp.out.one_lt.le
  have hp0 : (0 : ℝ) < (p : ℝ) := by exact_mod_cast hp.out.pos
  have hinv_le : (p : ℝ)⁻¹ ≤ 1 := by exact inv_le_one_of_one_le₀ hp1
  exact pow_le_pow_of_le_one (inv_nonneg.mpr hp0.le) hinv_le hmn

/-- Strict antitonicity of `((p : ℝ)⁻¹) ^ n` in the exponent `n`. -/
theorem inv_p_pow_lt {p m n : ℕ} [hp : Fact p.Prime] (hmn : m < n) :
    ((p : ℝ)⁻¹) ^ n < ((p : ℝ)⁻¹) ^ m := by
  have hp1 : (1 : ℝ) < (p : ℝ) := by exact_mod_cast hp.out.one_lt
  have hp0 : (0 : ℝ) < (p : ℝ) := by exact_mod_cast hp.out.pos
  exact pow_lt_pow_right_of_lt_one₀ (inv_pos.mpr hp0) (inv_lt_one_of_one_lt₀ hp1) hmn

/-- Divisibility in `ℤ_[p]` implies the corresponding norm inequality in `ℚ_[p]`. -/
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

/-- Converse: a norm inequality `‖x‖ ≤ ‖(a : ℚ_[p])‖` in `ℚ_[p]` produces `t : ℤ_[p]`
with `(t : ℚ_[p]) = x` and `a ∣ t`. -/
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

/-! ### Section 3: Formal `ℤ_[p]` power series, integration, valuation bounds, and convergence -/

/-- The `k`-th term of the formal integral `∫_0^{p u} (∑_{k ≥ 0} c_k T^k) dT` in `ℚ_[p]`. -/
noncomputable def termInt {p : ℕ} [Fact p.Prime] (c : ℕ → ℤ_[p]) (k : ℕ) (u : ℤ_[p]) : ℚ_[p] :=
  (c k : ℚ_[p]) * ((p : ℚ_[p]) * (u : ℚ_[p])) ^ (k + 1) / ((k + 1 : ℕ) : ℚ_[p])

/-- The convergent tiny integral `∫_0^{p u} (∑_{k ≥ 0} c_k T^k) dT` in `ℚ_[p]`. -/
noncomputable def tinyIntegral {p : ℕ} [Fact p.Prime] (c : ℕ → ℤ_[p]) (u : ℤ_[p]) : ℚ_[p] :=
  ∑' k : ℕ, termInt c k u

/-- The disk integral `I₀ + ∫_0^{p u} (∑_{k ≥ 0} c_k T^k) dT` with constant of integration `I₀`. -/
noncomputable def diskIntegral {p : ℕ} [Fact p.Prime] (I₀ : ℚ_[p])
    (c : ℕ → ℤ_[p]) (u : ℤ_[p]) : ℚ_[p] :=
  I₀ + tinyIntegral c u

/-- The `k = 0` (linear) term is `(c 0 : ℚ_[p]) * p * u`. -/
theorem termInt_zero {p : ℕ} [Fact p.Prime] (c : ℕ → ℤ_[p]) (u : ℤ_[p]) :
    termInt c 0 u = (c 0 : ℚ_[p]) * (p : ℚ_[p]) * (u : ℚ_[p]) := by
  unfold termInt
  simp [mul_assoc]

/-- Every integration term vanishes at `u = 0`. -/
theorem termInt_at_zero {p : ℕ} [Fact p.Prime] (c : ℕ → ℤ_[p]) (k : ℕ) :
    termInt c k 0 = 0 := by
  unfold termInt
  simp [zero_pow (Nat.succ_ne_zero k)]

/-- The tiny integral vanishes at `u = 0`. -/
theorem tinyIntegral_at_zero {p : ℕ} [Fact p.Prime] (c : ℕ → ℤ_[p]) :
    tinyIntegral c 0 = 0 := by
  unfold tinyIntegral
  simp [termInt_at_zero]

/-- Exact `ℤ_[p]` ideal membership of every integration term:
`termInt c k u ∈ p ^ ((k + 1) - v_p(k + 1)) * u ^ (k + 1) * ℤ_[p]`. -/
theorem termInt_in_ideal_pow {p : ℕ} [hp : Fact p.Prime]
    (c : ℕ → ℤ_[p]) (k : ℕ) (u : ℤ_[p]) :
    ∃ t : ℤ_[p],
      (t : ℚ_[p]) = termInt c k u ∧
      (p : ℤ_[p]) ^ ((k + 1) - padicValNat p (k + 1)) * u ^ (k + 1) ∣ t := by
  set m := k + 1
  set v := padicValNat p m
  have hm0 : m ≠ 0 := Nat.succ_ne_zero k
  have hv_le : v ≤ m := padicValNat_le_self hp.out hm0
  obtain ⟨ut, hut⟩ := natCast_factor_padicVal (p := p) hm0
  refine ⟨(p : ℤ_[p]) ^ (m - v) * u ^ m * (c k * (ut⁻¹ : ℤ_[p]ˣ)), ?_, ⟨_, rfl⟩⟩
  have hpq : (p : ℚ_[p]) ≠ 0 := prime_q_ne_zero p
  have huq : ((ut : ℤ_[p]) : ℚ_[p]) ≠ 0 := PadicInt.coe_ne_zero.mpr ut.ne_zero
  have hmq : (m : ℚ_[p]) = (p : ℚ_[p]) ^ v * ((ut : ℤ_[p]) : ℚ_[p]) := by
    have := congrArg (fun x : ℤ_[p] => (x : ℚ_[p])) hut
    simpa using this
  have hsplit : (p : ℚ_[p]) ^ m = (p : ℚ_[p]) ^ (m - v) * (p : ℚ_[p]) ^ v := by
    rw [← pow_add, Nat.sub_add_cancel hv_le]
  have hut_inv : (((ut⁻¹ : ℤ_[p]ˣ) : ℤ_[p]) : ℚ_[p]) * ((ut : ℤ_[p]) : ℚ_[p]) = 1 := by
    change (((ut⁻¹ * ut : ℤ_[p]ˣ) : ℤ_[p]) : ℚ_[p]) = 1
    simp
  unfold termInt
  change (((p : ℤ_[p]) ^ (m - v) * u ^ m * (c k * ((ut⁻¹ : ℤ_[p]ˣ) : ℤ_[p])) : ℤ_[p]) : ℚ_[p])
      = (c k : ℚ_[p]) * ((p : ℚ_[p]) * (u : ℚ_[p])) ^ m / (m : ℚ_[p])
  rw [hmq, mul_pow, hsplit]
  push_cast
  field_simp [hpq, huq]
  linear_combination (c k : ℚ_[p]) * (u : ℚ_[p]) ^ m * hut_inv

/-- Exact `p`-adic norm bound on `termInt c k u` retaining `‖u‖ ^ (k + 1)`. -/
theorem norm_termInt_le_mul_norm_pow {p : ℕ} [Fact p.Prime]
    (c : ℕ → ℤ_[p]) (k : ℕ) (u : ℤ_[p]) :
    ‖termInt c k u‖ ≤
      ((p : ℝ)⁻¹) ^ ((k + 1) - padicValNat p (k + 1)) * ‖(u : ℚ_[p])‖ ^ (k + 1) := by
  obtain ⟨t, ht_eq, ht_dvd⟩ := termInt_in_ideal_pow c k u
  rw [← ht_eq]
  have hle := norm_le_of_padicInt_dvd ht_dvd
  calc ‖(t : ℚ_[p])‖
      ≤ ‖(((p : ℤ_[p]) ^ ((k + 1) - padicValNat p (k + 1)) * u ^ (k + 1) : ℤ_[p]) : ℚ_[p])‖ := hle
    _ = ‖(p : ℚ_[p]) ^ ((k + 1) - padicValNat p (k + 1))‖ * ‖(u : ℚ_[p]) ^ (k + 1)‖ := by
        push_cast; rw [norm_mul]
    _ = ((p : ℝ)⁻¹) ^ ((k + 1) - padicValNat p (k + 1)) * ‖(u : ℚ_[p])‖ ^ (k + 1) := by
        rw [norm_pow_p, norm_pow]

/-- Exact `p`-adic norm bound on `termInt c k u` in `zpow` form:
`‖termInt c k u‖ ≤ p ^ (-((k + 1) - v_p(k + 1)))`. -/
theorem norm_termInt_le_zpow {p : ℕ} [Fact p.Prime]
    (c : ℕ → ℤ_[p]) (k : ℕ) (u : ℤ_[p]) :
    ‖termInt c k u‖ ≤ (p : ℝ) ^ (-(((k + 1) - padicValNat p (k + 1) : ℕ) : ℤ)) := by
  have h := norm_termInt_le_mul_norm_pow c k u
  have hu1 : ‖(u : ℚ_[p])‖ ^ (k + 1) ≤ 1 := by
    have : ‖(u : ℚ_[p])‖ ≤ 1 := by
      rw [← PadicInt.norm_def]; exact PadicInt.norm_le_one u
    exact pow_le_one₀ (norm_nonneg _) this
  calc ‖termInt c k u‖
      ≤ ((p : ℝ)⁻¹) ^ ((k + 1) - padicValNat p (k + 1)) * ‖(u : ℚ_[p])‖ ^ (k + 1) := h
    _ ≤ ((p : ℝ)⁻¹) ^ ((k + 1) - padicValNat p (k + 1)) * 1 :=
        mul_le_mul_of_nonneg_left hu1 (by positivity)
    _ = (p : ℝ) ^ (-(((k + 1) - padicValNat p (k + 1) : ℕ) : ℤ)) := by
        rw [mul_one, zpow_neg, zpow_natCast, inv_pow]

/-- Norm bound `‖termInt c k u‖ ≤ ((p : ℝ)⁻¹) ^ B` whenever `B ≤ (k + 1) - v_p(k + 1)`. -/
theorem norm_termInt_le_inv_p_pow {p B k : ℕ} [Fact p.Prime]
    (hB : B ≤ (k + 1) - padicValNat p (k + 1)) (c : ℕ → ℤ_[p]) (u : ℤ_[p]) :
    ‖termInt c k u‖ ≤ ((p : ℝ)⁻¹) ^ B := by
  have h := norm_termInt_le_zpow c k u
  rw [zpow_neg, zpow_natCast, ← inv_pow] at h
  exact le_trans h (inv_p_pow_le hB)

/-- For `p ≥ 5` and `k ≥ 1`, `‖termInt c k u‖ ≤ ‖(p^2 * u : ℚ_[p])‖`. -/
theorem norm_termInt_le_p_sq_mul_u {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    {k : ℕ} (hk : 1 ≤ k) (c : ℕ → ℤ_[p]) (u : ℤ_[p]) :
    ‖termInt c k u‖ ≤ ‖(((p : ℤ_[p]) ^ 2 * u : ℤ_[p]) : ℚ_[p])‖ := by
  have h := norm_termInt_le_mul_norm_pow c k u
  have h2 : 2 ≤ (k + 1) - padicValNat p (k + 1) := tail_exp_ge_two hp5 (by omega)
  have hu_le : ‖(u : ℚ_[p])‖ ^ (k + 1) ≤ ‖(u : ℚ_[p])‖ := by
    have hu1 : ‖(u : ℚ_[p])‖ ≤ 1 := by rw [← PadicInt.norm_def]; exact PadicInt.norm_le_one u
    calc ‖(u : ℚ_[p])‖ ^ (k + 1)
        = ‖(u : ℚ_[p])‖ * ‖(u : ℚ_[p])‖ ^ k := by rw [pow_succ']
      _ ≤ ‖(u : ℚ_[p])‖ * 1 :=
          mul_le_mul_of_nonneg_left (pow_le_one₀ (norm_nonneg _) hu1) (norm_nonneg _)
      _ = ‖(u : ℚ_[p])‖ := mul_one _
  calc ‖termInt c k u‖
      ≤ ((p : ℝ)⁻¹) ^ ((k + 1) - padicValNat p (k + 1)) * ‖(u : ℚ_[p])‖ ^ (k + 1) := h
    _ ≤ ((p : ℝ)⁻¹) ^ 2 * ‖(u : ℚ_[p])‖ :=
        mul_le_mul (inv_p_pow_le h2) hu_le (by positivity) (by positivity)
    _ = ‖(((p : ℤ_[p]) ^ 2 * u : ℤ_[p]) : ℚ_[p])‖ := by
        push_cast; rw [norm_mul, norm_pow_p]

/-- For `p ≥ 5` and `k ≥ 2`, `‖termInt c k u‖ ≤ ‖(p^3 : ℚ_[p])‖`. -/
theorem norm_termInt_le_p_cube {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    {k : ℕ} (hk : 2 ≤ k) (c : ℕ → ℤ_[p]) (u : ℤ_[p]) :
    ‖termInt c k u‖ ≤ ‖(((p : ℤ_[p]) ^ 3 : ℤ_[p]) : ℚ_[p])‖ := by
  have h3 : 3 ≤ (k + 1) - padicValNat p (k + 1) := tail_exp_ge_three hp5 (by omega)
  have h := norm_termInt_le_inv_p_pow h3 c u
  simpa [norm_pow_p] using h

/-- For `p ≥ 5` and `k ≥ 1`, `‖termInt c k u‖ ≤ ‖(p^2 : ℚ_[p])‖`. -/
theorem norm_termInt_le_p_sq {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    {k : ℕ} (hk : 1 ≤ k) (c : ℕ → ℤ_[p]) (u : ℤ_[p]) :
    ‖termInt c k u‖ ≤ ‖(((p : ℤ_[p]) ^ 2 : ℤ_[p]) : ℚ_[p])‖ := by
  have h2 : 2 ≤ (k + 1) - padicValNat p (k + 1) := tail_exp_ge_two hp5 (by omega)
  have h := norm_termInt_le_inv_p_pow h2 c u
  simpa [norm_pow_p] using h

/-- When `p ∤ c 0`, the norm of the linear term is exactly `p⁻¹ * ‖u‖`. -/
theorem norm_termInt_linear_eq {p : ℕ} [Fact p.Prime]
    {c : ℕ → ℤ_[p]} (hc0 : ¬ ((p : ℤ_[p]) ∣ c 0)) (u : ℤ_[p]) :
    ‖termInt c 0 u‖ = (p : ℝ)⁻¹ * ‖(u : ℚ_[p])‖ := by
  rw [termInt_zero, norm_mul, norm_mul, Padic.norm_p]
  have hc1 : ‖(c 0 : ℚ_[p])‖ = 1 := by
    rw [← PadicInt.norm_def]
    exact norm_eq_one_of_not_dvd_p hc0
  rw [hc1, one_mul]

/-- Strict termwise domination by the linear term for `p ≥ 5`, `p ∤ c 0`, `u ≠ 0`, `k ≥ 1`. -/
theorem norm_termInt_lt_linear {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    {c : ℕ → ℤ_[p]} (hc0 : ¬ ((p : ℤ_[p]) ∣ c 0)) {u : ℤ_[p]} (hu : u ≠ 0)
    {k : ℕ} (hk : 1 ≤ k) :
    ‖termInt c k u‖ < ‖termInt c 0 u‖ := by
  have hle := norm_termInt_le_p_sq_mul_u hp5 hk c u
  rw [norm_termInt_linear_eq hc0 u]
  have hupos : 0 < ‖(u : ℚ_[p])‖ := norm_pos_iff.mpr (PadicInt.coe_ne_zero.mpr hu)
  have hp_lt : ((p : ℝ)⁻¹) ^ 2 < (p : ℝ)⁻¹ := by
    simpa using inv_p_pow_lt (p := p) (m := 1) (n := 2) (by omega)
  calc ‖termInt c k u‖
      ≤ ‖(((p : ℤ_[p]) ^ 2 * u : ℤ_[p]) : ℚ_[p])‖ := hle
    _ = ((p : ℝ)⁻¹) ^ 2 * ‖(u : ℚ_[p])‖ := by push_cast; rw [norm_mul, norm_pow_p]
    _ < (p : ℝ)⁻¹ * ‖(u : ℚ_[p])‖ := mul_lt_mul_of_pos_right hp_lt hupos

/-- Exact norm bound on any finite tail sum `∑_{k ∈ range N, k ≥ K} termInt c k u`. -/
theorem norm_partial_tail_sum_le {p B K N : ℕ} [Fact p.Prime]
    (hB : ∀ k : ℕ, K ≤ k → B ≤ (k + 1) - padicValNat p (k + 1))
    (c : ℕ → ℤ_[p]) (u : ℤ_[p]) :
    ‖∑ k ∈ (Finset.range N).filter (fun k => K ≤ k), termInt c k u‖ ≤ ((p : ℝ)⁻¹) ^ B := by
  refine IsUltrametricDist.norm_sum_le_of_forall_le_of_nonneg (by positivity) ?_
  intro k hk
  exact norm_termInt_le_inv_p_pow (hB k (Finset.mem_filter.mp hk).2) c u

/-- Finite tail sum for `k ≥ 1` lies in `p^2 * u * ℤ_[p]` for any prime `p ≥ 5`. -/
theorem partial_tail_sum_dvd_p_sq_mul_u {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (N : ℕ) (c : ℕ → ℤ_[p]) (u : ℤ_[p]) :
    ∃ t : ℤ_[p],
      (t : ℚ_[p]) = ∑ k ∈ (Finset.range N).filter (fun k => 1 ≤ k), termInt c k u ∧
      (p : ℤ_[p]) ^ 2 * u ∣ t := by
  refine exists_padicInt_dvd_of_norm_le ?_
  refine IsUltrametricDist.norm_sum_le_of_forall_le_of_nonneg (norm_nonneg _) ?_
  intro k hk
  exact norm_termInt_le_p_sq_mul_u hp5 (Finset.mem_filter.mp hk).2 c u

/-- Finite tail sum for `k ≥ 2` lies in `p^3 * ℤ_[p]` for any prime `p ≥ 5`. -/
theorem partial_tail_sum_dvd_p_cube {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (N : ℕ) (c : ℕ → ℤ_[p]) (u : ℤ_[p]) :
    ∃ t : ℤ_[p],
      (t : ℚ_[p]) = ∑ k ∈ (Finset.range N).filter (fun k => 2 ≤ k), termInt c k u ∧
      (p : ℤ_[p]) ^ 3 ∣ t := by
  refine exists_padicInt_dvd_of_norm_le ?_
  refine IsUltrametricDist.norm_sum_le_of_forall_le_of_nonneg (norm_nonneg _) ?_
  intro k hk
  exact norm_termInt_le_p_cube hp5 (Finset.mem_filter.mp hk).2 c u

/-- For any prime `p ≥ 5`, `termInt c k u → 0` in `ℚ_[p]` as `k → ∞`. -/
theorem tendsto_termInt_zero {p : ℕ} [hp : Fact p.Prime] (hp5 : 5 ≤ p)
    (c : ℕ → ℤ_[p]) (u : ℤ_[p]) :
    Tendsto (fun k : ℕ => termInt c k u) atTop (nhds 0) := by
  rw [Metric.tendsto_atTop]
  intro ε hε
  have hp_inv_lt : (p : ℝ)⁻¹ < 1 := by
    have : (1 : ℝ) < (p : ℝ) := by exact_mod_cast hp.out.one_lt
    exact inv_lt_one_of_one_lt₀ this
  have hp_inv_nonneg : 0 ≤ (p : ℝ)⁻¹ := by positivity
  obtain ⟨B, hB⟩ := exists_pow_lt_of_lt_one hε hp_inv_lt
  refine ⟨2 * B, fun k hk => ?_⟩
  rw [dist_zero_right]
  have hle : ‖termInt c k u‖ ≤ ((p : ℝ)⁻¹) ^ B :=
    norm_termInt_le_inv_p_pow (tail_exp_ge_of_ge_two_mul hp5 hk) c u
  exact lt_of_le_of_lt hle hB

/-- **Convergence**: for any prime `p ≥ 5`, `c : ℕ → ℤ_[p]`, and `u : ℤ_[p]`,
the integration series `∑' k, termInt c k u` is `Summable` in `ℚ_[p]`. -/
theorem summable_termInt {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (c : ℕ → ℤ_[p]) (u : ℤ_[p]) :
    Summable (fun k : ℕ => termInt c k u) := by
  refine NonarchimedeanAddGroup.summable_of_tendsto_cofinite_zero ?_
  rw [Nat.cofinite_eq_atTop]
  exact tendsto_termInt_zero hp5 c u

/-- **Cauchy convergence**: the partial sums `∑_{k < N} termInt c k u` form a Cauchy
sequence in `ℚ_[p]` for any prime `p ≥ 5`. -/
theorem cauchySeq_partial_sum_termInt {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (c : ℕ → ℤ_[p]) (u : ℤ_[p]) :
    CauchySeq (fun N : ℕ => ∑ k ∈ Finset.range N, termInt c k u) :=
  ((summable_termInt hp5 c u).hasSum.tendsto_sum_nat).cauchySeq

/-- The shifted tail `∑' k, termInt c (k + 1) u` lies in `p^2 * u * ℤ_[p]`. -/
theorem tsum_tail1_in_ideal {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (c : ℕ → ℤ_[p]) (u : ℤ_[p]) :
    ∃ t : ℤ_[p],
      (t : ℚ_[p]) = ∑' k : ℕ, termInt c (k + 1) u ∧
      (p : ℤ_[p]) ^ 2 * u ∣ t := by
  refine exists_padicInt_dvd_of_norm_le ?_
  refine IsUltrametricDist.norm_tsum_le_of_forall_le ?_
  intro k
  exact norm_termInt_le_p_sq_mul_u hp5 (Nat.succ_pos k) c u

/-- The shifted tail `∑' k, termInt c (k + 2) u` lies in `p^3 * ℤ_[p]`. -/
theorem tsum_tail2_in_ideal {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (c : ℕ → ℤ_[p]) (u : ℤ_[p]) :
    ∃ t : ℤ_[p],
      (t : ℚ_[p]) = ∑' k : ℕ, termInt c (k + 2) u ∧
      (p : ℤ_[p]) ^ 3 ∣ t := by
  refine exists_padicInt_dvd_of_norm_le ?_
  refine IsUltrametricDist.norm_tsum_le_of_forall_le ?_
  intro k
  exact norm_termInt_le_p_cube hp5 (by omega) c u

/-- The shifted tail `∑' k, termInt c (k + 1) u` lies in `p^2 * ℤ_[p]`. -/
theorem tsum_tail1_dvd_p_sq {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (c : ℕ → ℤ_[p]) (u : ℤ_[p]) :
    ∃ t : ℤ_[p],
      (t : ℚ_[p]) = ∑' k : ℕ, termInt c (k + 1) u ∧
      (p : ℤ_[p]) ^ 2 ∣ t := by
  obtain ⟨t, ht_eq, ht_dvd⟩ := tsum_tail1_in_ideal hp5 c u
  exact ⟨t, ht_eq, dvd_trans (dvd_mul_right _ _) ht_dvd⟩

/-- Splitting `tinyIntegral` into linear term plus `k ≥ 1` tail. -/
theorem tinyIntegral_eq_linear_add_tail {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (c : ℕ → ℤ_[p]) (u : ℤ_[p]) :
    tinyIntegral c u =
      (c 0 : ℚ_[p]) * (p : ℚ_[p]) * (u : ℚ_[p]) + ∑' k : ℕ, termInt c (k + 1) u := by
  unfold tinyIntegral
  rw [(summable_termInt hp5 c u).tsum_eq_zero_add, termInt_zero]

/-- Splitting `tinyIntegral` into linear term, quadratic term, plus `k ≥ 2` tail. -/
theorem tinyIntegral_eq_linear_quad_add_tail {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (c : ℕ → ℤ_[p]) (u : ℤ_[p]) :
    tinyIntegral c u =
      (c 0 : ℚ_[p]) * (p : ℚ_[p]) * (u : ℚ_[p])
        + termInt c 1 u
        + ∑' k : ℕ, termInt c (k + 2) u := by
  rw [tinyIntegral_eq_linear_add_tail hp5 c u]
  have hs : Summable (fun k : ℕ => termInt c (k + 1) u) :=
    (summable_termInt hp5 c u).comp_injective Nat.succ_injective
  rw [hs.tsum_eq_zero_add, add_assoc]

/-- **Tail domination by the linear term**: for `p ≥ 5`, `p ∤ c 0`, and `u ≠ 0`,
`‖∑' k, termInt c (k + 1) u‖ < ‖termInt c 0 u‖`. -/
theorem tsum_tail_norm_lt_linear {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    {c : ℕ → ℤ_[p]} (hc0 : ¬ ((p : ℤ_[p]) ∣ c 0)) {u : ℤ_[p]} (hu : u ≠ 0) :
    ‖∑' k : ℕ, termInt c (k + 1) u‖ < ‖termInt c 0 u‖ := by
  obtain ⟨t, ht_eq, ht_dvd⟩ := tsum_tail1_in_ideal hp5 c u
  rw [← ht_eq, norm_termInt_linear_eq hc0 u]
  have hle := norm_le_of_padicInt_dvd ht_dvd
  have hupos : 0 < ‖(u : ℚ_[p])‖ := norm_pos_iff.mpr (PadicInt.coe_ne_zero.mpr hu)
  have hp_lt : ((p : ℝ)⁻¹) ^ 2 < (p : ℝ)⁻¹ := by
    simpa using inv_p_pow_lt (p := p) (m := 1) (n := 2) (by omega)
  calc ‖(t : ℚ_[p])‖
      ≤ ‖(((p : ℤ_[p]) ^ 2 * u : ℤ_[p]) : ℚ_[p])‖ := hle
    _ = ((p : ℝ)⁻¹) ^ 2 * ‖(u : ℚ_[p])‖ := by push_cast; rw [norm_mul, norm_pow_p]
    _ < (p : ℝ)⁻¹ * ‖(u : ℚ_[p])‖ := mul_lt_mul_of_pos_right hp_lt hupos

/-- Exact norm of `tinyIntegral c u` when `p ∤ c 0` (`p ≥ 5`):
it equals `‖termInt c 0 u‖ = p⁻¹ * ‖u‖`. -/
theorem tinyIntegral_norm_eq_linear {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    {c : ℕ → ℤ_[p]} (hc0 : ¬ ((p : ℤ_[p]) ∣ c 0)) (u : ℤ_[p]) :
    ‖tinyIntegral c u‖ = (p : ℝ)⁻¹ * ‖(u : ℚ_[p])‖ := by
  by_cases hu : u = 0
  · subst hu; simp [tinyIntegral_at_zero]
  · rw [tinyIntegral_eq_linear_add_tail hp5 c u, ← termInt_zero c u]
    have hlt := tsum_tail_norm_lt_linear hp5 hc0 hu
    have hne : ‖termInt c 0 u‖ ≠ ‖∑' k : ℕ, termInt c (k + 1) u‖ := ne_of_gt hlt
    have heq : ‖termInt c 0 u + ∑' k : ℕ, termInt c (k + 1) u‖
        = max ‖termInt c 0 u‖ ‖∑' k : ℕ, termInt c (k + 1) u‖ :=
      IsUltrametricDist.norm_add_eq_max_of_norm_ne_norm hne
    rw [heq, max_eq_left hlt.le, norm_termInt_linear_eq hc0 u]

/-- Linearity of `tinyIntegral` in the power-series coefficients. -/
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

/-- Scalar multiplication commutes with `tinyIntegral`. -/
theorem tinyIntegral_smul {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (α : ℤ_[p]) (c : ℕ → ℤ_[p]) (u : ℤ_[p]) :
    tinyIntegral (fun k => α * c k) u = (α : ℚ_[p]) * tinyIntegral c u := by
  simpa using tinyIntegral_linear_comb hp5 α 0 c (fun _ => 0) u

/-- Negation commutes with `tinyIntegral`. -/
theorem tinyIntegral_neg {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (c : ℕ → ℤ_[p]) (u : ℤ_[p]) :
    tinyIntegral (fun k => -c k) u = -tinyIntegral c u := by
  simpa using tinyIntegral_smul hp5 (-1) c u

/-! ### Section 4: `ℤ_[p]`-valued scaled integral and remainder decompositions -/

/-- `tinyIntegral c u` always lies in `p * ℤ_[p]` for any prime `p ≥ 5`. -/
theorem tinyIntegral_in_p {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (c : ℕ → ℤ_[p]) (u : ℤ_[p]) :
    ∃ t : ℤ_[p], (t : ℚ_[p]) = tinyIntegral c u ∧ (p : ℤ_[p]) ∣ t := by
  rw [tinyIntegral_eq_linear_add_tail hp5 c u]
  obtain ⟨r, hr_eq, hr_dvd⟩ := tsum_tail1_dvd_p_sq hp5 c u
  rw [← hr_eq]
  obtain ⟨q, hq⟩ := hr_dvd
  refine ⟨(p : ℤ_[p]) * (c 0 * u + (p : ℤ_[p]) * q), ?_, ⟨_, rfl⟩⟩
  rw [hq]; push_cast; ring

/-- The `ℤ_[p]`-valued scaled tiny integral `u ↦ (1/p) * ∫_0^{p u} (∑ c_k T^k) dT`. -/
noncomputable def scaledTinyIntegral {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (c : ℕ → ℤ_[p]) (u : ℤ_[p]) : ℤ_[p] :=
  ⟨tinyIntegral c u / (p : ℚ_[p]), by
    obtain ⟨t, ht_eq, q, hq⟩ := tinyIntegral_in_p hp5 c u
    have hpq : (p : ℚ_[p]) ≠ 0 := prime_q_ne_zero p
    have hdiv : tinyIntegral c u / (p : ℚ_[p]) = (q : ℚ_[p]) := by
      rw [← ht_eq, hq]; push_cast; exact mul_div_cancel_left₀ (q : ℚ_[p]) hpq
    rw [hdiv, ← PadicInt.norm_def]
    exact PadicInt.norm_le_one q⟩

/-- Coercion specification for `scaledTinyIntegral`. -/
theorem scaledTinyIntegral_coe {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (c : ℕ → ℤ_[p]) (u : ℤ_[p]) :
    (scaledTinyIntegral hp5 c u : ℚ_[p]) = tinyIntegral c u / (p : ℚ_[p]) := rfl

/-- `scaledTinyIntegral` vanishes at `0`. -/
theorem scaledTinyIntegral_zero {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p) (c : ℕ → ℤ_[p]) :
    scaledTinyIntegral hp5 c 0 = 0 := by
  apply Subtype.ext
  change tinyIntegral c 0 / (p : ℚ_[p]) = 0
  simp [tinyIntegral_at_zero]

/-- `tinyIntegral c u = p * scaledTinyIntegral hp5 c u` in `ℚ_[p]`. -/
theorem tinyIntegral_eq_p_mul_scaled {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (c : ℕ → ℤ_[p]) (u : ℤ_[p]) :
    tinyIntegral c u = (p : ℚ_[p]) * (scaledTinyIntegral hp5 c u : ℚ_[p]) := by
  rw [scaledTinyIntegral_coe]
  exact (mul_div_cancel₀ _ (prime_q_ne_zero p)).symm

/-- **Exact `ℤ_[p]` decomposition matching `strassmann_unique_zero_at_zero` and
`T3ColemanCertP13`**: `scaledTinyIntegral hp5 c u = c 0 * u + R u` with `p * u ∣ R u`. -/
theorem scaledTinyIntegral_decomp {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (c : ℕ → ℤ_[p]) :
    ∃ R : ℤ_[p] → ℤ_[p],
      (∀ u : ℤ_[p], scaledTinyIntegral hp5 c u = c 0 * u + R u) ∧
      (∀ u : ℤ_[p], (p : ℤ_[p]) * u ∣ R u) := by
  let R : ℤ_[p] → ℤ_[p] := fun u => scaledTinyIntegral hp5 c u - c 0 * u
  refine ⟨R, fun u => by simp [R], ?_⟩
  intro u
  obtain ⟨t, ht_eq, q, hq⟩ := tsum_tail1_in_ideal hp5 c u
  refine ⟨q, ?_⟩
  apply Subtype.ext
  have hpq : (p : ℚ_[p]) ≠ 0 := prime_q_ne_zero p
  have hsplit := tinyIntegral_eq_linear_add_tail hp5 c u
  rw [← ht_eq, hq] at hsplit
  change tinyIntegral c u / (p : ℚ_[p]) - (c 0 : ℚ_[p]) * (u : ℚ_[p])
      = (p : ℚ_[p]) * (u : ℚ_[p]) * (q : ℚ_[p])
  rw [hsplit]
  push_cast
  field_simp [hpq]
  ring

/-- **Exact `ℤ_[p]` decomposition for `diskIntegral (I₀ : ℚ_[p]) c u`**:
`F u = I₀ + c 0 * p * u + R u` with `p^2 ∣ R u` for all `u : ℤ_[p]`.
Matches `strassmann_single_no_zero_v1` verbatim. -/
theorem diskIntegral_decomp_p_sq {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (I₀ : ℤ_[p]) (c : ℕ → ℤ_[p]) :
    ∃ (F R : ℤ_[p] → ℤ_[p]),
      (∀ u : ℤ_[p], (F u : ℚ_[p]) = diskIntegral (I₀ : ℚ_[p]) c u) ∧
      (∀ u : ℤ_[p], F u = I₀ + c 0 * (p : ℤ_[p]) * u + R u) ∧
      (∀ u : ℤ_[p], (p : ℤ_[p]) ^ 2 ∣ R u) := by
  let F : ℤ_[p] → ℤ_[p] := fun u => I₀ + (p : ℤ_[p]) * scaledTinyIntegral hp5 c u
  let R : ℤ_[p] → ℤ_[p] := fun u => F u - (I₀ + c 0 * (p : ℤ_[p]) * u)
  refine ⟨F, R, ?_, fun u => by simp [R], ?_⟩
  · intro u
    unfold diskIntegral
    change (I₀ : ℚ_[p]) + (p : ℚ_[p]) * (scaledTinyIntegral hp5 c u : ℚ_[p])
        = (I₀ : ℚ_[p]) + tinyIntegral c u
    rw [tinyIntegral_eq_p_mul_scaled hp5 c u]
  · intro u
    obtain ⟨t, ht_eq, q, hq⟩ := tsum_tail1_dvd_p_sq hp5 c u
    refine ⟨q, ?_⟩
    apply Subtype.ext
    have hF : (F u : ℚ_[p]) = (I₀ : ℚ_[p]) + tinyIntegral c u := by
      change (I₀ : ℚ_[p]) + (p : ℚ_[p]) * (scaledTinyIntegral hp5 c u : ℚ_[p])
          = (I₀ : ℚ_[p]) + tinyIntegral c u
      rw [tinyIntegral_eq_p_mul_scaled hp5 c u]
    have hsplit := tinyIntegral_eq_linear_add_tail hp5 c u
    rw [← ht_eq, hq] at hsplit
    change (F u : ℚ_[p]) - ((I₀ : ℚ_[p]) + (c 0 : ℚ_[p]) * (p : ℚ_[p]) * (u : ℚ_[p]))
        = (p : ℚ_[p]) ^ 2 * (q : ℚ_[p])
    rw [hF, hsplit]
    push_cast
    ring

/-- **Exact `ℤ_[p]` decomposition for `diskIntegral (p * a₀) c u`**:
`F u = p * a₀ + p * c 0 * u + p^2 * R u` for all `u : ℤ_[p]`.
Matches `strassmann_no_zero_val1_deriv0`, `strassmann_no_zero_val1_deriv_dvd_p`,
`strassmann_two_diff_no_common_zero`, and `strassmann_involution_symmetric` verbatim. -/
theorem diskIntegral_val1_decomp {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (a₀ : ℤ_[p]) (c : ℕ → ℤ_[p]) :
    ∃ (F R : ℤ_[p] → ℤ_[p]),
      (∀ u : ℤ_[p], (F u : ℚ_[p]) = diskIntegral ((p : ℚ_[p]) * (a₀ : ℚ_[p])) c u) ∧
      (∀ u : ℤ_[p], F u = (p : ℤ_[p]) * a₀ + (p : ℤ_[p]) * c 0 * u + (p : ℤ_[p]) ^ 2 * R u) := by
  obtain ⟨F, R₀, hF_eq, hF_decomp, hR₀_dvd⟩ := diskIntegral_decomp_p_sq hp5 ((p : ℤ_[p]) * a₀) c
  refine ⟨F, fun u => (Classical.choose (hR₀_dvd u)), ?_, ?_⟩
  · intro u; simpa using hF_eq u
  · intro u
    have hq := Classical.choose_spec (hR₀_dvd u)
    rw [hF_decomp u, hq]
    ring

/-! ### Section 5: Analytic single- and 2-differential Strassmann theorems on `pℤ_[p]` -/

/-- **Single-differential analytic Strassmann unique-zero theorem** (`tsum` form):
for any prime `p ≥ 5` and `c : ℕ → ℤ_[p]` with `p ∤ c 0`, the unique zero of
`tinyIntegral c u = ∑' k, termInt c k u` on `ℤ_[p]` is `u = 0`. -/
theorem analytic_unique_zero_at_zero {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    {c : ℕ → ℤ_[p]} (hc0 : ¬ ((p : ℤ_[p]) ∣ c 0)) (u : ℤ_[p]) :
    tinyIntegral c u = 0 ↔ u = 0 := by
  constructor
  · intro hu0
    by_contra hne
    have hnorm := tinyIntegral_norm_eq_linear hp5 hc0 u
    rw [hu0, norm_zero] at hnorm
    have hpos : 0 < (p : ℝ)⁻¹ * ‖(u : ℚ_[p])‖ := by
      have hp_pos : (0 : ℝ) < (p : ℝ)⁻¹ := by
        have : (0 : ℝ) < (p : ℝ) := by exact_mod_cast (Fact.out : p.Prime).pos
        exact inv_pos.mpr this
      exact mul_pos hp_pos (norm_pos_iff.mpr (PadicInt.coe_ne_zero.mpr hne))
    linarith
  · intro hu0; subst hu0; exact tinyIntegral_at_zero c

/-- **Direct `pℤ_[p]` form** of `analytic_unique_zero_at_zero`:
for `z ∈ ℤ_[p]` with `p ∣ z`, `∑' k, (c k : ℚ_[p]) * z^(k+1) / (k+1) = 0 ↔ z = 0`. -/
theorem analytic_unique_zero_on_pZp {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    {c : ℕ → ℤ_[p]} (hc0 : ¬ ((p : ℤ_[p]) ∣ c 0)) {z : ℤ_[p]} (hz : (p : ℤ_[p]) ∣ z) :
    (∑' k : ℕ, (c k : ℚ_[p]) * (z : ℚ_[p]) ^ (k + 1) / ((k + 1 : ℕ) : ℚ_[p])) = 0 ↔ z = 0 := by
  obtain ⟨u, rfl⟩ := hz
  have h := analytic_unique_zero_at_zero hp5 hc0 u
  have hsum :
      (∑' k : ℕ, (c k : ℚ_[p]) * (((p : ℤ_[p]) * u : ℤ_[p]) : ℚ_[p]) ^ (k + 1)
          / ((k + 1 : ℕ) : ℚ_[p])) = tinyIntegral c u := by
    unfold tinyIntegral termInt; push_cast; rfl
  rw [hsum, h]
  constructor
  · intro hu; simp [hu]
  · intro hpu
    exact (mul_eq_zero.mp hpu).resolve_left (prime_cast_ne_zero p)

/-- **Linear-combination unique-zero theorem** (for `ω = c₀ ω₀ + c₁ ω₁`):
if `p ∤ (c₀ * a 0 + c₁ * b 0)`, then the unique zero of
`c₀ * tinyIntegral a u + c₁ * tinyIntegral b u` on `ℤ_[p]` is `u = 0`. -/
theorem analytic_linear_comb_unique_zero_at_zero {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    {c₀ c₁ : ℤ_[p]} {a b : ℕ → ℤ_[p]}
    (hlead : ¬ ((p : ℤ_[p]) ∣ c₀ * a 0 + c₁ * b 0)) (u : ℤ_[p]) :
    (c₀ : ℚ_[p]) * tinyIntegral a u + (c₁ : ℚ_[p]) * tinyIntegral b u = 0 ↔ u = 0 := by
  rw [← tinyIntegral_linear_comb hp5 c₀ c₁ a b u]
  exact analytic_unique_zero_at_zero hp5 hlead u

/-- **Weierstrass disk unique-zero theorem** (e.g., `W = (4, 0)` at `p = 7` for `t = 3`):
if `c 0 = (c₀ + c₁ * uW) * unitFactor` with `p ∤ (c₀ + c₁ * uW)` and `p ∤ unitFactor`,
then `tinyIntegral c w = 0 ↔ w = 0`. -/
theorem analytic_weierstrass_unique_zero_at_zero {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    {c : ℕ → ℤ_[p]} {c₀ c₁ uW unitFactor : ℤ_[p]}
    (hc0_eq : c 0 = (c₀ + c₁ * uW) * unitFactor)
    (hW : ¬ ((p : ℤ_[p]) ∣ c₀ + c₁ * uW))
    (hunit : ¬ ((p : ℤ_[p]) ∣ unitFactor)) (w : ℤ_[p]) :
    tinyIntegral c w = 0 ↔ w = 0 := by
  have hc0 : ¬ ((p : ℤ_[p]) ∣ c 0) := by
    rw [hc0_eq]
    intro hdvd
    have hnorm : ‖(c₀ + c₁ * uW) * unitFactor‖ < 1 :=
      (PadicInt.norm_lt_one_iff_dvd _).mpr hdvd
    rw [norm_mul, norm_eq_one_of_not_dvd_p hW, norm_eq_one_of_not_dvd_p hunit, mul_one] at hnorm
    exact lt_irrefl 1 hnorm
  exact analytic_unique_zero_at_zero hp5 hc0 w

/-- **Unit constant-term no-zero theorem** (`tsum` form, matching `strassmann_no_zero_unit`):
if `p ∤ I₀`, then `I₀ + tinyIntegral c u ≠ 0` for all `u : ℤ_[p]`. -/
theorem analytic_no_zero_unit {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    {I₀ : ℤ_[p]} (hI₀ : ¬ ((p : ℤ_[p]) ∣ I₀)) (c : ℕ → ℤ_[p]) (u : ℤ_[p]) :
    diskIntegral (I₀ : ℚ_[p]) c u ≠ 0 := by
  intro hzero
  obtain ⟨t, ht_eq, q, hq⟩ := tinyIntegral_in_p hp5 c u
  unfold diskIntegral at hzero
  rw [← ht_eq, hq] at hzero
  have hI0_eq : I₀ = -(p : ℤ_[p]) * q := by
    apply Subtype.ext
    push_cast at hzero ⊢
    linear_combination hzero
  apply hI₀
  exact ⟨-q, by linear_combination hI0_eq⟩

/-- **Valuation-1 single-differential no-zero theorem** (`tsum` form, matching
`strassmann_single_no_zero_v1`): if `¬ (p^2 ∣ I₀)` and `p ∣ c 0`, then
`I₀ + tinyIntegral c u ≠ 0` for all `u : ℤ_[p]`. -/
theorem analytic_single_no_zero_v1 {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    {I₀ : ℤ_[p]} (hI₀ : ¬ ((p : ℤ_[p]) ^ 2 ∣ I₀))
    {c : ℕ → ℤ_[p]} (hc0 : (p : ℤ_[p]) ∣ c 0) (u : ℤ_[p]) :
    diskIntegral (I₀ : ℚ_[p]) c u ≠ 0 := by
  intro hzero
  obtain ⟨F, R, hF_eq, hF_decomp, hR_dvd⟩ := diskIntegral_decomp_p_sq hp5 I₀ c
  have hFu0 : F u = 0 := Subtype.ext (by simpa [hF_eq u] using hzero)
  rw [hF_decomp u] at hFu0
  have hdp : (p : ℤ_[p]) ^ 2 ∣ c 0 * (p : ℤ_[p]) * u := by
    obtain ⟨q, hq⟩ := hc0
    exact ⟨q * u, by rw [hq]; ring⟩
  have hsum : (p : ℤ_[p]) ^ 2 ∣ c 0 * (p : ℤ_[p]) * u + R u := dvd_add hdp (hR_dvd u)
  apply hI₀
  have hIeq : I₀ = -(c 0 * (p : ℤ_[p]) * u + R u) := by linear_combination hFu0
  rw [hIeq]
  exact dvd_neg.mpr hsum

/-- **Valuation-1 no-zero theorem with derivative divisible by `p`** (`tsum` form,
matching `strassmann_no_zero_val1_deriv0` and `strassmann_no_zero_val1_deriv_dvd_p`):
if `p ∤ a₀` and `p ∣ c 0`, then `p * a₀ + tinyIntegral c u ≠ 0` for all `u : ℤ_[p]`. -/
theorem analytic_no_zero_val1_deriv_dvd_p {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    {a₀ : ℤ_[p]} (ha₀ : ¬ ((p : ℤ_[p]) ∣ a₀))
    {c : ℕ → ℤ_[p]} (hc0 : (p : ℤ_[p]) ∣ c 0) (u : ℤ_[p]) :
    diskIntegral ((p : ℚ_[p]) * (a₀ : ℚ_[p])) c u ≠ 0 := by
  have hpa : ¬ ((p : ℤ_[p]) ^ 2 ∣ (p : ℤ_[p]) * a₀) := by
    rintro ⟨q, hq⟩
    apply ha₀
    refine ⟨q, ?_⟩
    have hfac : (p : ℤ_[p]) * (a₀ - (p : ℤ_[p]) * q) = 0 := by linear_combination hq
    have hsub := (mul_eq_zero.mp hfac).resolve_left (prime_cast_ne_zero p)
    linear_combination hsub
  simpa using analytic_single_no_zero_v1 hp5 hpa hc0 u

/-- **Two-differential analytic Strassmann no-common-zero theorem** (`tsum` form,
matching `strassmann_two_diff_no_common_zero`):
if `p ∤ (a₀ * c_B 0 - b₀ * c_A 0)`, then `p * a₀ + tinyIntegral c_A u` and
`p * b₀ + tinyIntegral c_B u` have NO common zero on `ℤ_[p]`. -/
theorem analytic_two_diff_no_common_zero {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    {a₀ b₀ : ℤ_[p]} {c_A c_B : ℕ → ℤ_[p]}
    (hdet : ¬ ((p : ℤ_[p]) ∣ a₀ * c_B 0 - b₀ * c_A 0)) :
    ∀ u : ℤ_[p],
      ¬ (diskIntegral ((p : ℚ_[p]) * (a₀ : ℚ_[p])) c_A u = 0 ∧
         diskIntegral ((p : ℚ_[p]) * (b₀ : ℚ_[p])) c_B u = 0) := by
  obtain ⟨FA, RA, hFA_eq, hFA⟩ := diskIntegral_val1_decomp hp5 a₀ c_A
  obtain ⟨FB, RB, hFB_eq, hFB⟩ := diskIntegral_val1_decomp hp5 b₀ c_B
  intro u ⟨hA0, hB0⟩
  have hFA0 : FA u = 0 := Subtype.ext (by simpa [hFA_eq u] using hA0)
  have hFB0 : FB u = 0 := Subtype.ext (by simpa [hFB_eq u] using hB0)
  rw [hFA u] at hFA0
  rw [hFB u] at hFB0
  have hcA : a₀ + c_A 0 * u + (p : ℤ_[p]) * RA u = 0 :=
    (mul_eq_zero.mp (by linear_combination hFA0 : (p : ℤ_[p]) * _ = 0)).resolve_left
      (prime_cast_ne_zero p)
  have hcB : b₀ + c_B 0 * u + (p : ℤ_[p]) * RB u = 0 :=
    (mul_eq_zero.mp (by linear_combination hFB0 : (p : ℤ_[p]) * _ = 0)).resolve_left
      (prime_cast_ne_zero p)
  apply hdet
  refine ⟨-(c_B 0 * RA u - c_A 0 * RB u), ?_⟩
  linear_combination c_B 0 * hcA - c_A 0 * hcB

/-- **Hyperelliptic involution symmetry** (negating `a₀, b₀`, keeping `c_A 0, c_B 0`):
the same determinant hypothesis excludes common zeros on the conjugate disk. -/
theorem analytic_two_diff_involution_symmetric {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    {a₀ b₀ : ℤ_[p]} {c_A c_B : ℕ → ℤ_[p]}
    (hdet : ¬ ((p : ℤ_[p]) ∣ a₀ * c_B 0 - b₀ * c_A 0)) :
    ∀ u : ℤ_[p],
      ¬ (diskIntegral ((p : ℚ_[p]) * ((-a₀ : ℤ_[p]) : ℚ_[p])) c_A u = 0 ∧
         diskIntegral ((p : ℚ_[p]) * ((-b₀ : ℤ_[p]) : ℚ_[p])) c_B u = 0) := by
  refine analytic_two_diff_no_common_zero hp5 ?_
  have heq : (-a₀) * c_B 0 - (-b₀) * c_A 0 = -(a₀ * c_B 0 - b₀ * c_A 0) := by ring
  rw [heq]
  exact not_dvd_p_neg hdet

/-- **Hyperelliptic involution symmetry** (negating both `a₀, b₀` and `c_A, c_B`). -/
theorem analytic_two_diff_involution_neg_both {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    {a₀ b₀ : ℤ_[p]} {c_A c_B : ℕ → ℤ_[p]}
    (hdet : ¬ ((p : ℤ_[p]) ∣ a₀ * c_B 0 - b₀ * c_A 0)) :
    ∀ u : ℤ_[p],
      ¬ (diskIntegral ((p : ℚ_[p]) * ((-a₀ : ℤ_[p]) : ℚ_[p])) (fun k => -c_A k) u = 0 ∧
         diskIntegral ((p : ℚ_[p]) * ((-b₀ : ℤ_[p]) : ℚ_[p])) (fun k => -c_B k) u = 0) := by
  refine analytic_two_diff_no_common_zero hp5 ?_
  simpa using hdet

/-- **Bridge lemma for `scaledTinyIntegral` in `wall2_t*_coleman_cert.lean` format**:
for a linear combination `c = c₀ * a + c₁ * b`, produces `F, R : ℤ_[p] → ℤ_[p]` with
`F 0 = 0`, `F w = (c₀ * a 0 + c₁ * b 0) * w + R w`, `p * w ∣ R w`, and
`(F w : ℚ_[p]) * p = c₀ * tinyIntegral a w + c₁ * tinyIntegral b w`. -/
theorem linear_comb_scaled_decomp {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (c₀ c₁ : ℤ_[p]) (a b : ℕ → ℤ_[p]) :
    ∃ (F R : ℤ_[p] → ℤ_[p]),
      F 0 = 0 ∧
      (∀ w : ℤ_[p], F w = (c₀ * a 0 + c₁ * b 0) * w + R w) ∧
      (∀ w : ℤ_[p], (p : ℤ_[p]) * w ∣ R w) ∧
      (∀ w : ℤ_[p],
        (p : ℚ_[p]) * (F w : ℚ_[p]) =
          (c₀ : ℚ_[p]) * tinyIntegral a w + (c₁ : ℚ_[p]) * tinyIntegral b w) := by
  let c : ℕ → ℤ_[p] := fun k => c₀ * a k + c₁ * b k
  obtain ⟨R, hR_eq, hR_dvd⟩ := scaledTinyIntegral_decomp hp5 c
  refine ⟨scaledTinyIntegral hp5 c, R, scaledTinyIntegral_zero hp5 c, hR_eq, hR_dvd, ?_⟩
  intro w
  rw [← tinyIntegral_eq_p_mul_scaled hp5 c w]
  exact tinyIntegral_linear_comb hp5 c₀ c₁ a b w

/-! ### Section 6: Exact remaining global algebraic-geometry obligations for `T3ColemanCertP13`

Everything below is strictly self-contained (zero `drafts.*` imports). It documents
and types the **exact remaining global algebraic-geometry obligations** needed to
instantiate `Wall2T3ColemanCert.T3ColemanCertP13` end-to-end once the analytic
Coleman power-series integration & Strassmann layer from Sections 1–5 is in place:

1. **Global Mordell–Weil group & `rank J_3(ℚ) = 1` (`bnfcertify=1`)**:
   - The Jacobian Mordell–Weil group `J` (representing `J_3(ℚ)`), generator
     `D0 = [(0, 16) - ∞]`, and `finite_index` asserting that `ℤ · D0` has finite
     index in `J` (coming from unconditional `rank J_3(ℚ) = 1` via 2-descent with
     `bnfcertify=1`, together with `D0` non-torsion from `torsion_gcd_eq_one`).
2. **Coleman logarithm homomorphism on `J_3(ℚ_13)`**:
   - The additive homomorphism `L : J →+ ℚ_[13] × ℚ_[13]` (given by
     `D ↦ (∫_D ω_0, ∫_D ω_1)` with `ω_0 = du/v`, `ω_1 = u du/v`), exact `ℤ_[13]`
     annihilator coefficients `(c₀, c₁)` matching PARI/GP mod `13`, and
     `ann_D0 : c₀ * (L D0).1 + c₁ * (L D0).2 = 0`.
3. **Abel–Jacobi map & MW-sieve residue-disk assignment**:
   - `ajAff : (u v : ℚ) → v^2 = f3Q u → J` and `diskAff` landing in the 3 surviving
     disks `{inf, zeroPos, zeroNeg}` (discharged by `#J(F_13) = 208`,
     `orbit_D0_p13`, and the 4 kernel-verified `saturation_witness_*` theorems),
     plus `not_inf_of_affine`.
4. **Local power-series match on each surviving residue disk**:
   - On `zeroPos` (resp. `zeroNeg`), the local uniformizer `u = 13 * w` (`w : ℤ_[13]`),
     the local `ℤ_[13]` power-series expansions `a_pos, b_pos` (resp. `a_neg, b_neg`)
     of the unit-scaled differentials `16 * ω_0, 16 * ω_1` with `a_pos 0 = 1, b_pos 0 = 0`
     (resp. `a_neg 0 = -1, b_neg 0 = 0`), and the identity equating the Coleman
     integral `16 * (c₀ * (L (ajAff u v h)).1 + c₁ * (L (ajAff u v h)).2)` to
     `c₀ * tinyIntegral a_disk w + c₁ * tinyIntegral b_disk w`.

With `T3GlobalAGBridgeP13` supplied, Sections 1–5 construct ALL `F_pos, R_pos,
hF_pos_0, hF_pos_eq, hR_pos_dvd, w_pos_zero_of_ann` (and conjugate `F_neg, R_neg`)
fields of `T3ColemanCertP13` and close `C_3(ℚ) = {∞, (0, ±16)}` unconditionally.
-/

/-- The 3 surviving residue disks of `C_3` at `p = 13` (matching `Wall2T3ColemanCert.Disk13`). -/
inductive T3Disk13
  | inf
  | zeroPos   -- (0, 3) ≡ (0, 16) mod 13
  | zeroNeg   -- (0, 10) ≡ (0, -16) mod 13
  deriving DecidableEq

/-- Defining polynomial `f_3(u) = u^5 + 4 u^4 + 16 u^3 + 64 u^2 + 256 u + 256` over `ℚ`. -/
def f3Q (u : ℚ) : ℚ :=
  u ^ 5 + 4 * u ^ 4 + 16 * u ^ 3 + 64 * u ^ 2 + 256 * u + 256

instance instFactPrime13 : Fact (Nat.Prime 13) := ⟨by decide⟩

/-- Minimal global algebraic-geometry obligations remaining to instantiate
`Wall2T3ColemanCert.T3ColemanCertP13` end-to-end. All local convergence,
`p`-adic tail valuation bounds, and Strassmann unique-zero proofs are supplied
unconditionally by Sections 1–5. -/
structure T3GlobalAGBridgeP13 where
  /-- Rational Mordell–Weil group `J_3(ℚ)`. -/
  J : Type*
  [instAddCommGroup : AddCommGroup J]
  /-- Generator `D_0 = [(0, 16) - ∞] ∈ J_3(ℚ)`. -/
  D0 : J
  /-- Coleman logarithm homomorphism `L = (∫ ω_0, ∫ ω_1) : J_3(ℚ) →+ ℚ_[13] × ℚ_[13]`. -/
  L : J →+ (ℚ_[13] × ℚ_[13])
  /-- `rank J_3(ℚ) = 1` (from `bnfcertify=1` 2-descent) + `D_0` non-torsion:
      `ℤ · D_0` has finite index in `J_3(ℚ)`. -/
  finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 1 → ℤ),
    n ≠ 0 ∧ n • x = ∑ i, c i • (fun _ => D0) i
  /-- Exact `ℤ_[13]` annihilator coefficients with `13 ∤ c₀` and `ann_D0`. -/
  c₀ : ℤ_[13]
  c₁ : ℤ_[13]
  hc₀_unit : ¬ ((13 : ℤ_[13]) ∣ c₀)
  ann_D0 : (c₀ : ℚ_[13]) * (L D0).1 + (c₁ : ℚ_[13]) * (L D0).2 = 0
  /-- Abel–Jacobi map and surviving MW-sieve disk assignment. -/
  ajAff : (u v : ℚ) → v ^ 2 = f3Q u → J
  diskAff : (u v : ℚ) → v ^ 2 = f3Q u → T3Disk13
  not_inf_of_affine : ∀ (u v : ℚ) (h : v ^ 2 = f3Q u), diskAff u v h ≠ T3Disk13.inf
  /-- Local power-series match on `(0, +16)` in uniformizer `u = 13 w`. -/
  a_pos : ℕ → ℤ_[13]
  b_pos : ℕ → ℤ_[13]
  ha_pos_0 : a_pos 0 = 1
  hb_pos_0 : b_pos 0 = 0
  w_pos : (u v : ℚ) → v ^ 2 = f3Q u → ℤ_[13]
  local_match_pos : ∀ (u v : ℚ) (h : v ^ 2 = f3Q u),
    diskAff u v h = T3Disk13.zeroPos →
    (16 : ℚ_[13]) * ((c₀ : ℚ_[13]) * (L (ajAff u v h)).1 + (c₁ : ℚ_[13]) * (L (ajAff u v h)).2) =
      (c₀ : ℚ_[13]) * tinyIntegral a_pos (w_pos u v h)
        + (c₁ : ℚ_[13]) * tinyIntegral b_pos (w_pos u v h)
  u_eq_zero_of_w_pos_zero : ∀ (u v : ℚ) (h : v ^ 2 = f3Q u),
    diskAff u v h = T3Disk13.zeroPos → w_pos u v h = 0 → u = 0
  /-- Local power-series match on the conjugate disk `(0, -16)` in uniformizer `u = 13 w`. -/
  a_neg : ℕ → ℤ_[13]
  b_neg : ℕ → ℤ_[13]
  ha_neg_0 : a_neg 0 = -1
  hb_neg_0 : b_neg 0 = 0
  w_neg : (u v : ℚ) → v ^ 2 = f3Q u → ℤ_[13]
  local_match_neg : ∀ (u v : ℚ) (h : v ^ 2 = f3Q u),
    diskAff u v h = T3Disk13.zeroNeg →
    (16 : ℚ_[13]) * ((c₀ : ℚ_[13]) * (L (ajAff u v h)).1 + (c₁ : ℚ_[13]) * (L (ajAff u v h)).2) =
      (c₀ : ℚ_[13]) * tinyIntegral a_neg (w_neg u v h)
        + (c₁ : ℚ_[13]) * tinyIntegral b_neg (w_neg u v h)
  u_eq_zero_of_w_neg_zero : ∀ (u v : ℚ) (h : v ^ 2 = f3Q u),
    diskAff u v h = T3Disk13.zeroNeg → w_neg u v h = 0 → u = 0

attribute [instance] T3GlobalAGBridgeP13.instAddCommGroup

/-- **Disk-level `T3ColemanCertP13` field synthesizer**:
given `T3GlobalAGBridgeP13`, Sections 1–5 construct the exact `F_pos, R_pos` and
`F_neg, R_neg` data matching `T3ColemanCertP13`'s field signatures verbatim. -/
theorem t3_p13_cert_disk_fields_of_global_ag (g : T3GlobalAGBridgeP13) :
    (∃ (F_pos R_pos : ℤ_[13] → ℤ_[13]),
      F_pos 0 = 0 ∧
      (∀ w : ℤ_[13], F_pos w = g.c₀ * w + R_pos w) ∧
      (∀ w : ℤ_[13], (13 : ℤ_[13]) * w ∣ R_pos w) ∧
      (∀ (u v : ℚ) (h : v ^ 2 = f3Q u),
        g.diskAff u v h = T3Disk13.zeroPos →
        (g.c₀ : ℚ_[13]) * (g.L (g.ajAff u v h)).1
          + (g.c₁ : ℚ_[13]) * (g.L (g.ajAff u v h)).2 = 0 →
        F_pos (g.w_pos u v h) = 0)) ∧
    (∃ (F_neg R_neg : ℤ_[13] → ℤ_[13]),
      F_neg 0 = 0 ∧
      (∀ w : ℤ_[13], F_neg w = (-g.c₀) * w + R_neg w) ∧
      (∀ w : ℤ_[13], (13 : ℤ_[13]) * w ∣ R_neg w) ∧
      (∀ (u v : ℚ) (h : v ^ 2 = f3Q u),
        g.diskAff u v h = T3Disk13.zeroNeg →
        (g.c₀ : ℚ_[13]) * (g.L (g.ajAff u v h)).1
          + (g.c₁ : ℚ_[13]) * (g.L (g.ajAff u v h)).2 = 0 →
        F_neg (g.w_neg u v h) = 0)) := by
  have hp5 : (5 : ℕ) ≤ 13 := by norm_num
  have h13 : (13 : ℚ_[13]) ≠ 0 := prime_q_ne_zero 13
  constructor
  · obtain ⟨F_pos, R_pos, h0, hEq, hDvd, hMatch⟩ :=
      linear_comb_scaled_decomp (p := 13) hp5 g.c₀ g.c₁ g.a_pos g.b_pos
    refine ⟨F_pos, R_pos, h0, ?_, hDvd, ?_⟩
    · intro w; simpa [g.ha_pos_0, g.hb_pos_0] using hEq w
    · intro u v h hd hann
      have hmul : ((13 : ℕ) : ℚ_[13]) * (F_pos (g.w_pos u v h) : ℚ_[13]) = 0 := by
        rw [hMatch (g.w_pos u v h), ← g.local_match_pos u v h hd, hann, mul_zero]
      have hq0 : (F_pos (g.w_pos u v h) : ℚ_[13]) = 0 := (mul_eq_zero.mp hmul).resolve_left h13
      exact Subtype.ext hq0
  · obtain ⟨F_neg, R_neg, h0, hEq, hDvd, hMatch⟩ :=
      linear_comb_scaled_decomp (p := 13) hp5 g.c₀ g.c₁ g.a_neg g.b_neg
    refine ⟨F_neg, R_neg, h0, ?_, hDvd, ?_⟩
    · intro w; simpa [g.ha_neg_0, g.hb_neg_0] using hEq w
    · intro u v h hd hann
      have hmul : ((13 : ℕ) : ℚ_[13]) * (F_neg (g.w_neg u v h) : ℚ_[13]) = 0 := by
        rw [hMatch (g.w_neg u v h), ← g.local_match_neg u v h hd, hann, mul_zero]
      have hq0 : (F_neg (g.w_neg u v h) : ℚ_[13]) = 0 := (mul_eq_zero.mp hmul).resolve_left h13
      exact Subtype.ext hq0

/-- **Direct analytic end-to-end `t = 3` (`p = 13`) theorem** from `T3GlobalAGBridgeP13`. -/
theorem t3_p13_C3_affine_u_eq_zero_of_global_ag (g : T3GlobalAGBridgeP13)
    (u v : ℚ) (h : v ^ 2 = f3Q u) : u = 0 := by
  have hp5 : (5 : ℕ) ≤ 13 := by norm_num
  have hann : (g.c₀ : ℚ_[13]) * (g.L (g.ajAff u v h)).1
      + (g.c₁ : ℚ_[13]) * (g.L (g.ajAff u v h)).2 = 0 := by
    obtain ⟨n, c, hn, hnx⟩ := g.finite_index (g.ajAff u v h)
    let ω : (ℚ_[13] × ℚ_[13]) →ₗ[ℚ_[13]] ℚ_[13] :=
      { toFun := fun z => (g.c₀ : ℚ_[13]) * z.1 + (g.c₁ : ℚ_[13]) * z.2
        map_add' := fun z₁ z₂ => by simp; ring
        map_smul' := fun r z => by simp; ring }
    have hmap : ω (g.L (n • g.ajAff u v h)) = ω (g.L (∑ i, c i • (fun _ => g.D0) i)) := by
      rw [hnx]
    rw [map_nsmul, map_nsmul, map_sum, map_sum] at hmap
    have hrhs : ∑ i : Fin 1, ω (g.L (c i • (fun _ => g.D0) i)) = 0 := by
      refine Finset.sum_eq_zero fun i _ => ?_
      rw [map_zsmul, map_zsmul]
      change c i • ((g.c₀ : ℚ_[13]) * (g.L g.D0).1 + (g.c₁ : ℚ_[13]) * (g.L g.D0).2) = 0
      rw [g.ann_D0, smul_zero]
    rw [hrhs, nsmul_eq_mul] at hmap
    exact (mul_eq_zero.mp hmap).resolve_left (Nat.cast_ne_zero.mpr hn)
  match hd : g.diskAff u v h with
  | T3Disk13.inf => exact absurd hd (g.not_inf_of_affine u v h)
  | T3Disk13.zeroPos =>
    have htiny :
        (g.c₀ : ℚ_[13]) * tinyIntegral g.a_pos (g.w_pos u v h)
          + (g.c₁ : ℚ_[13]) * tinyIntegral g.b_pos (g.w_pos u v h) = 0 := by
      rw [← g.local_match_pos u v h hd, hann, mul_zero]
    have hlead : ¬ ((13 : ℤ_[13]) ∣ g.c₀ * g.a_pos 0 + g.c₁ * g.b_pos 0) := by
      simpa [g.ha_pos_0, g.hb_pos_0] using g.hc₀_unit
    have hw0 := (analytic_linear_comb_unique_zero_at_zero hp5 hlead _).mp htiny
    exact g.u_eq_zero_of_w_pos_zero u v h hd hw0
  | T3Disk13.zeroNeg =>
    have htiny :
        (g.c₀ : ℚ_[13]) * tinyIntegral g.a_neg (g.w_neg u v h)
          + (g.c₁ : ℚ_[13]) * tinyIntegral g.b_neg (g.w_neg u v h) = 0 := by
      rw [← g.local_match_neg u v h hd, hann, mul_zero]
    have hlead : ¬ ((13 : ℤ_[13]) ∣ g.c₀ * g.a_neg 0 + g.c₁ * g.b_neg 0) := by
      simpa [g.ha_neg_0, g.hb_neg_0] using not_dvd_p_neg g.hc₀_unit
    have hw0 := (analytic_linear_comb_unique_zero_at_zero hp5 hlead _).mp htiny
    exact g.u_eq_zero_of_w_neg_zero u v h hd hw0

/-! ### Section 7: Axiom audit -/

#print axioms tail_exp_ge_two
#print axioms tail_exp_ge_three
#print axioms tail_exp_gt_linear
#print axioms tail_exp_gt_quadratic
#print axioms tail_exp_strict_mono_double
#print axioms tail_exp_tendsto_atTop
#print axioms exists_padicInt_dvd_of_norm_le
#print axioms termInt_in_ideal_pow
#print axioms norm_termInt_le_mul_norm_pow
#print axioms norm_termInt_le_zpow
#print axioms norm_termInt_lt_linear
#print axioms norm_partial_tail_sum_le
#print axioms partial_tail_sum_dvd_p_sq_mul_u
#print axioms partial_tail_sum_dvd_p_cube
#print axioms tendsto_termInt_zero
#print axioms summable_termInt
#print axioms cauchySeq_partial_sum_termInt
#print axioms tsum_tail1_in_ideal
#print axioms tsum_tail2_in_ideal
#print axioms tsum_tail_norm_lt_linear
#print axioms tinyIntegral_norm_eq_linear
#print axioms tinyIntegral_linear_comb
#print axioms scaledTinyIntegral_decomp
#print axioms diskIntegral_decomp_p_sq
#print axioms diskIntegral_val1_decomp
#print axioms analytic_unique_zero_at_zero
#print axioms analytic_unique_zero_on_pZp
#print axioms analytic_linear_comb_unique_zero_at_zero
#print axioms analytic_weierstrass_unique_zero_at_zero
#print axioms analytic_no_zero_unit
#print axioms analytic_single_no_zero_v1
#print axioms analytic_no_zero_val1_deriv_dvd_p
#print axioms analytic_two_diff_no_common_zero
#print axioms analytic_two_diff_involution_symmetric
#print axioms analytic_two_diff_involution_neg_both
#print axioms linear_comb_scaled_decomp
#print axioms t3_p13_cert_disk_fields_of_global_ag
#print axioms t3_p13_C3_affine_u_eq_zero_of_global_ag

end Wall2ColemanAnalyticBridge
