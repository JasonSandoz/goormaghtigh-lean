/-
  Standalone Mathlib-only global AG / Coleman / Selmer bridge for `t = 3`
  (`C_3`, `p = 13`, `GRH = 0`).

  Namespace: `Wall2T3GlobalBridgeP13`.
  Zero `drafts.*` imports, zero `sorry`, zero `native_decide`, strictly standard axioms.

  What is discharged unconditionally in Lean 4:
  1. Concrete `c₀, c₁ : ℤ_[13]` witnesses matching `Wall2T3ColemanCert`
     (`c0_13_approx`, `c1_13_approx`), mod-`13^8` orthogonality `ortho_13_mod_p8`,
     `hc0_13_witness_unit : ¬ ((13 : ℤ_[13]) ∣ c0_13_witness)`,
     `hc1_13_witness_unit : ¬ ((13 : ℤ_[13]) ∣ c1_13_witness)`, and congruence lifting
     `unit_c0_13_of_congr` / `unit_c1_13_of_congr`.
  2. Concrete residue-disk assignment `diskAff13` (values in `T3Disk13`) and uniformizer
     `w13 u = u / 13 : ℤ_[13]`, proving:
     - `disk_dichotomy_of_u_lt_one` (`‖u‖ < 1` forces `‖v - 16‖ < 1` XOR `‖v + 16‖ < 1`)
     - `diskAff13_ne_inf_of_u_lt_one`
     - `diskAff13_known_pos`, `diskAff13_known_neg`, `diskAff13_neg_v`
     - `w13_spec`, `u_eq_zero_of_w_pos13_zero`, `u_eq_zero_of_w_neg13_zero`.
  3. Explicit local power-series expansions `a_pos13, b_pos13, a_neg13, b_neg13 : ℕ → ℤ_[13]`
     defined from the binomial series `invSqrtSeries` of `(1 + X)^(-1/2)` substituted with
     `hSeries13 = X + (1/4) X^2 + (1/16) X^3 + (1/64) X^4 + (1/256) X^5`, proving:
     - `(1 + X) * invSqrtSeries ^ 2 = 1` in `PowerSeries ℤ_[13]`
     - `f3Series13 * sPos13 ^ 2 = 256` and `f3Series13 * (-sPos13) ^ 2 = 256`
     - `ha_pos13_0 : a_pos13 0 = 1`, `hb_pos13_0 : b_pos13 0 = 0`
     - `ha_neg13_0 : a_neg13 0 = -1`, `hb_neg13_0 : b_neg13 0 = 0`
     - `b_pos13_succ`, `two_mul_a_pos13_one`.
  4. Composition with `Wall2T3SelmerTie` and `Wall2SelmerSExactSeq`:
     - `g6` irreducibility over `ZMod 5`, `ℤ`, `ℚ`
     - `K3 := AdjoinRoot (g6.map (Int.castRingHom ℚ))` as a `NumberField`
     - `selmerSTwoEquivOfOddClassNumber` for `K3` (`h_{K_3} = 1`, `GRH = 0`)
     - Kernel-verified `8 × 8` `ZMod 2` local Selmer matrix certificate from
       `drafts/t3_selmer_fast_v3.json` (`M * B = 0`, `L * B = 1`, `B * L + P * M = 1`)
     - `t3_ker_eq_span_d0`, `t3_finrank_ker_eq_one`
     - `t3_dim_selmer2_le_one : Module.finrank (ZMod 2) Sel2 ≤ 1`
     - `finite_index_of_equiv_free_prod_finite` (bridging rank `≤ 1` + non-torsion `D0`
       to the `finite_index` field).
  5. Minimal irreducible AG interface `T3MinimalAGInterfaceP13` (discharging 15 of the
     26 fields of `T3GlobalAGBridgeP13`, plus `ofInvolution` replacing `local_match_neg`
     with hyperelliptic involution symmetry) and end-to-end constructor
     `toGlobalAGBridge : T3MinimalAGInterfaceP13 → T3GlobalAGBridgeP13` proving
     `C_3(ℚ) = {∞, (0, ±16)}` and eliminating positive-integer `t = 3` Goormaghtigh
     solutions from `T3MinimalAGInterfaceP13`.
-/

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Field.ZMod
import Mathlib.Algebra.Polynomial.BigOperators
import Mathlib.Algebra.Polynomial.Degree.Lemmas
import Mathlib.Algebra.Polynomial.Eval.Irreducible
import Mathlib.Analysis.Normed.Group.Ultra
import Mathlib.Analysis.SpecificLimits.Normed
import Mathlib.Data.Matrix.Basic
import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.LinearAlgebra.Dimension.Finrank
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.LinearAlgebra.Matrix.ToLin
import Mathlib.NumberTheory.NumberField.ClassNumber
import Mathlib.NumberTheory.Padics.PadicIntegers
import Mathlib.NumberTheory.Padics.PadicVal.Basic
import Mathlib.RingTheory.AdjoinRoot
import Mathlib.RingTheory.ClassGroup.Basic
import Mathlib.RingTheory.ClassGroup.ExtendedHom
import Mathlib.RingTheory.DedekindDomain.Dvr
import Mathlib.RingTheory.DedekindDomain.Factorization
import Mathlib.RingTheory.DedekindDomain.SelmerGroup
import Mathlib.RingTheory.DedekindDomain.SInteger
import Mathlib.RingTheory.Polynomial.Basic
import Mathlib.RingTheory.Polynomial.GaussLemma
import Mathlib.RingTheory.PowerSeries.Basic
import Mathlib.RingTheory.PowerSeries.Derivative
import Mathlib.RingTheory.PowerSeries.Substitution
import Mathlib.Topology.Algebra.InfiniteSum.Nonarchimedean
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

namespace Wall2T3GlobalBridgeP13

open scoped BigOperators nonZeroDivisors NumberField
open Polynomial Filter

instance instFactPrime13 : Fact (Nat.Prime 13) := ⟨by decide⟩
local instance instFactPrimeFive : Fact (Nat.Prime 5) := ⟨by decide⟩
local instance instFactPrimeTwo : Fact (Nat.Prime 2) := ⟨Nat.prime_two⟩

/-! ### Section 1: `p`-adic helpers, curve `C_3`, and concrete `c₀, c₁ : ℤ_[13]` witnesses -/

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

/-- Defining polynomial `f_3(u) = u^5 + 4 u^4 + 16 u^3 + 64 u^2 + 256 u + 256` over `ℚ`
(matching `Wall2ColemanAnalyticBridge.f3Q` and `Wall2T3ColemanCert.f3Q`). -/
def f3Q (u : ℚ) : ℚ :=
  u ^ 5 + 4 * u ^ 4 + 16 * u ^ 3 + 64 * u ^ 2 + 256 * u + 256

/-- Rational change of variables mapping a `t = 3` Goormaghtigh solution to `C_3(ℚ)`. -/
theorem t3_goormaghtigh_to_C3_Q {x y : ℕ}
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 6, y ^ i) :
    ((16 * (2 * (x : ℤ) + 1) : ℤ) : ℚ) ^ 2 = f3Q ((4 * (y : ℤ) : ℤ) : ℚ) := by
  have hz : ((x : ℤ) ^ 2 + (x : ℤ) + 1)
      = 1 + (y : ℤ) + (y : ℤ) ^ 2 + (y : ℤ) ^ 3 + (y : ℤ) ^ 4 + (y : ℤ) ^ 5 := by
    have : x ^ 2 + x + 1 = 1 + y + y ^ 2 + y ^ 3 + y ^ 4 + y ^ 5 := by
      simpa [Finset.sum_range_succ, add_assoc] using h
    exact_mod_cast this
  have hC3 : (16 * (2 * (x : ℤ) + 1)) ^ 2 =
      (4 * (y : ℤ)) ^ 5 + 4 * (4 * (y : ℤ)) ^ 4 + 16 * (4 * (y : ℤ)) ^ 3 +
        64 * (4 * (y : ℤ)) ^ 2 + 256 * (4 * (y : ℤ)) + 256 := by
    linear_combination 1024 * hz
  have hq := congrArg (fun z : ℤ => (z : ℚ)) hC3
  unfold f3Q
  simpa using hq

theorem no_t3_goormaghtigh_of_C3_affine
    (hC3 : ∀ u v : ℚ, v ^ 2 = f3Q u → u = 0)
    {x y : ℕ} (hy : 0 < y)
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 6, y ^ i) : False := by
  have hpt := t3_goormaghtigh_to_C3_Q h
  have hu0 : ((4 * (y : ℤ) : ℤ) : ℚ) = 0 := hC3 _ _ hpt
  have hy0 : (y : ℚ) = 0 := by
    have : (4 : ℚ) * (y : ℚ) = 0 := by simpa using hu0
    linarith
  exact (Nat.cast_ne_zero.mpr (Nat.ne_of_gt hy)) hy0

/-- `L_0(D_0)` mod `13^8` (matching `Wall2T3ColemanCert.L0_13_approx`). -/
def L0_13_approx : ℤ :=
  12 + 4 * 13 + 10 * 13 ^ 2 + 2 * 13 ^ 3 + 10 * 13 ^ 4 + 11 * 13 ^ 5 + 3 * 13 ^ 6

/-- `L_1(D_0)` mod `13^8` (matching `Wall2T3ColemanCert.L1_13_approx`). -/
def L1_13_approx : ℤ :=
  4 + 10 * 13 + 9 * 13 ^ 2 + 10 * 13 ^ 3 + 7 * 13 ^ 5 + 2 * 13 ^ 6 + 10 * 13 ^ 7

/-- Annihilator coefficient `c_0` mod `13^8` (matching `Wall2T3ColemanCert.c0_13_approx`). -/
def c0_13_approx : ℤ :=
  4 + 4 * 13 + 6 * 13 ^ 2 + 2 * 13 ^ 3 + 8 * 13 ^ 4 + 3 * 13 ^ 5 + 9 * 13 ^ 6 + 8 * 13 ^ 7

/-- Annihilator coefficient `c_1` mod `13^8` (matching `Wall2T3ColemanCert.c1_13_approx`). -/
def c1_13_approx : ℤ := 1

/-- Concrete `ℤ_[13]` annihilator witnesses (exact integer lifts of the mod-`13^8` cert). -/
noncomputable def c0_13_witness : ℤ_[13] := (c0_13_approx : ℤ_[13])
noncomputable def c1_13_witness : ℤ_[13] := (c1_13_approx : ℤ_[13])

theorem ortho_13_mod_p8 :
    (13 : ℤ) ^ 8 ∣ c0_13_approx * L0_13_approx + c1_13_approx * L1_13_approx := by
  unfold c0_13_approx c1_13_approx L0_13_approx L1_13_approx; norm_num

theorem unit_c0_13_int : ¬ ((13 : ℤ) ∣ c0_13_approx) := by unfold c0_13_approx; norm_num
theorem unit_c1_13_int : ¬ ((13 : ℤ) ∣ c1_13_approx) := by unfold c1_13_approx; norm_num

/-- Unconditional `hc₀_unit` for the concrete witness `c0_13_witness`. -/
theorem hc0_13_witness_unit : ¬ ((13 : ℤ_[13]) ∣ c0_13_witness) :=
  not_dvd_p_of_int_not_dvd unit_c0_13_int

/-- Unconditional `hc₁_unit` for the concrete witness `c1_13_witness`. -/
theorem hc1_13_witness_unit : ¬ ((13 : ℤ_[13]) ∣ c1_13_witness) :=
  not_dvd_p_of_int_not_dvd unit_c1_13_int

theorem unit_c0_13_of_congr {c₀ : ℤ_[13]}
    (hc : (13 : ℤ_[13]) ∣ c₀ - (c0_13_approx : ℤ_[13])) :
    ¬ ((13 : ℤ_[13]) ∣ c₀) :=
  not_dvd_p_of_congr_int hc unit_c0_13_int

theorem unit_c1_13_of_congr {c₁ : ℤ_[13]}
    (hc : (13 : ℤ_[13]) ∣ c₁ - (c1_13_approx : ℤ_[13])) :
    ¬ ((13 : ℤ_[13]) ∣ c₁) :=
  not_dvd_p_of_congr_int hc unit_c1_13_int

/-! ### Section 2: Concrete `13`-adic disk assignment and uniformizer `w = u / 13` -/

/-- The 3 surviving residue disks of `C_3` at `p = 13`
(matching `Wall2ColemanAnalyticBridge.T3Disk13`). -/
inductive T3Disk13
  | inf
  | zeroPos   -- (0, 3) ≡ (0, 16) mod 13
  | zeroNeg   -- (0, 10) ≡ (0, -16) mod 13
  deriving DecidableEq

/-- If `‖(u : ℚ_[13])‖ < 1`, then `‖(f3Q u : ℚ_[13]) - 256‖ < 1`. -/
theorem norm_f3_sub_256_lt_one {u : ℚ} (hu : ‖(u : ℚ_[13])‖ < 1) :
    ‖((f3Q u : ℚ) : ℚ_[13]) - 256‖ < 1 := by
  have hu_le : ‖(u : ℚ_[13])‖ ≤ 1 := hu.le
  have hfac : ((f3Q u : ℚ) : ℚ_[13]) - 256 =
      (u : ℚ_[13]) * ((u : ℚ_[13]) ^ 4 + 4 * (u : ℚ_[13]) ^ 3 +
        16 * (u : ℚ_[13]) ^ 2 + 64 * (u : ℚ_[13]) + 256) := by
    unfold f3Q; push_cast; ring
  have hnat_le : ∀ n : ℕ, ‖(n : ℚ_[13])‖ ≤ 1 := fun n => by
    have := PadicInt.norm_le_one (n : ℤ_[13])
    simpa [PadicInt.norm_def] using this
  have hinner :
      ‖(u : ℚ_[13]) ^ 4 + 4 * (u : ℚ_[13]) ^ 3 +
        16 * (u : ℚ_[13]) ^ 2 + 64 * (u : ℚ_[13]) + 256‖ ≤ 1 := by
    refine le_trans (IsUltrametricDist.norm_add_le_max _ _) (max_le ?_ (hnat_le 256))
    refine le_trans (IsUltrametricDist.norm_add_le_max _ _) (max_le ?_ ?_)
    · refine le_trans (IsUltrametricDist.norm_add_le_max _ _) (max_le ?_ ?_)
      · refine le_trans (IsUltrametricDist.norm_add_le_max _ _) (max_le ?_ ?_)
        · rw [norm_pow]; exact pow_le_one₀ (norm_nonneg _) hu_le
        · rw [norm_mul, norm_pow]
          exact le_trans (mul_le_mul (hnat_le 4) (pow_le_one₀ (norm_nonneg _) hu_le)
            (by positivity) (by positivity)) (by norm_num)
      · rw [norm_mul, norm_pow]
        exact le_trans (mul_le_mul (hnat_le 16) (pow_le_one₀ (norm_nonneg _) hu_le)
          (by positivity) (by positivity)) (by norm_num)
    · rw [norm_mul]
      exact le_trans (mul_le_mul (hnat_le 64) hu_le (norm_nonneg _) (by positivity)) (by norm_num)
  rw [hfac, norm_mul]
  calc ‖(u : ℚ_[13])‖ * _
      ≤ ‖(u : ℚ_[13])‖ * 1 := mul_le_mul_of_nonneg_left hinner (norm_nonneg _)
    _ = ‖(u : ℚ_[13])‖ := mul_one _
    _ < 1 := hu

/-- On `v^2 = f3Q u` with `‖u‖_13 < 1`, `(u, v)` reduces to EXACTLY one of `(0, 3)` or `(0, 10)`
modulo `13`. -/
theorem disk_dichotomy_of_u_lt_one {u v : ℚ} (h : v ^ 2 = f3Q u) (hu : ‖(u : ℚ_[13])‖ < 1) :
    (‖(v : ℚ_[13]) - 16‖ < 1 ∨ ‖(v : ℚ_[13]) + 16‖ < 1) ∧
    ¬ (‖(v : ℚ_[13]) - 16‖ < 1 ∧ ‖(v : ℚ_[13]) + 16‖ < 1) := by
  have hf := norm_f3_sub_256_lt_one hu
  have hprod : ‖((v : ℚ_[13]) - 16) * ((v : ℚ_[13]) + 16)‖ < 1 := by
    have heq : ((v : ℚ_[13]) - 16) * ((v : ℚ_[13]) + 16) = ((f3Q u : ℚ) : ℚ_[13]) - 256 := by
      rw [← h]; push_cast; ring
    rw [heq]; exact hf
  rw [norm_mul] at hprod
  constructor
  · by_contra hboth
    push Not at hboth
    have h1 : (1 : ℝ) ≤ ‖(v : ℚ_[13]) - 16‖ * ‖(v : ℚ_[13]) + 16‖ :=
      one_le_mul_of_one_le_of_one_le hboth.1 hboth.2
    linarith
  · rintro ⟨hpos, hneg⟩
    have h32_eq : (32 : ℚ_[13]) = ((v : ℚ_[13]) + 16) + (-((v : ℚ_[13]) - 16)) := by ring
    have h32_lt : ‖(32 : ℚ_[13])‖ < 1 := by
      rw [h32_eq]
      exact lt_of_le_of_lt (IsUltrametricDist.norm_add_le_max _ _)
        (max_lt hneg (by rwa [norm_neg]))
    have h32_one : ‖(32 : ℚ_[13])‖ = 1 := by
      have hnd : ¬ ((13 : ℤ_[13]) ∣ (32 : ℤ_[13])) :=
        not_dvd_p_of_int_not_dvd (p := 13) (a := 32) (by norm_num)
      have h1 : ‖(32 : ℤ_[13])‖ = 1 := norm_eq_one_of_not_dvd_p hnd
      rw [PadicInt.norm_def] at h1
      exact_mod_cast h1
    linarith

theorem disk_involution_swap (v : ℚ) :
    ‖(v : ℚ_[13]) + 16‖ < 1 ↔ ‖((-v : ℚ) : ℚ_[13]) - 16‖ < 1 := by
  have heq : ((-v : ℚ) : ℚ_[13]) - 16 = -((v : ℚ_[13]) + 16) := by push_cast; ring
  rw [heq, norm_neg]

/-- Concrete residue-disk assignment for affine points of `C_3(ℚ)` at `p = 13`. -/
noncomputable def diskAff13 (u v : ℚ) (_h : v ^ 2 = f3Q u) : T3Disk13 :=
  if ‖(u : ℚ_[13])‖ < 1 then
    if ‖(v : ℚ_[13]) - 16‖ < 1 then T3Disk13.zeroPos else T3Disk13.zeroNeg
  else T3Disk13.inf

theorem diskAff13_ne_inf_of_u_lt_one {u v : ℚ} (h : v ^ 2 = f3Q u) (hu : ‖(u : ℚ_[13])‖ < 1) :
    diskAff13 u v h ≠ T3Disk13.inf := by
  unfold diskAff13
  rw [ite_eq_left hu]
  split_ifs <;> decide

theorem diskAff13_eq_zeroPos_implies {u v : ℚ} (h : v ^ 2 = f3Q u)
    (hd : diskAff13 u v h = T3Disk13.zeroPos) :
    ‖(u : ℚ_[13])‖ < 1 ∧ ‖(v : ℚ_[13]) - 16‖ < 1 := by
  unfold diskAff13 at hd
  by_cases hu : ‖(u : ℚ_[13])‖ < 1
  · rw [ite_eq_left hu] at hd
    by_cases hv : ‖(v : ℚ_[13]) - 16‖ < 1
    · exact ⟨hu, hv⟩
    · rw [ite_eq_right hv] at hd; cases hd
  · rw [ite_eq_right hu] at hd; cases hd

theorem diskAff13_eq_zeroNeg_implies {u v : ℚ} (h : v ^ 2 = f3Q u)
    (hd : diskAff13 u v h = T3Disk13.zeroNeg) :
    ‖(u : ℚ_[13])‖ < 1 ∧ ‖(v : ℚ_[13]) + 16‖ < 1 := by
  unfold diskAff13 at hd
  by_cases hu : ‖(u : ℚ_[13])‖ < 1
  · rw [ite_eq_left hu] at hd
    by_cases hv : ‖(v : ℚ_[13]) - 16‖ < 1
    · rw [ite_eq_left hv] at hd; cases hd
    · exact ⟨hu, (disk_dichotomy_of_u_lt_one h hu).1.resolve_left hv⟩
  · rw [ite_eq_right hu] at hd; cases hd

theorem diskAff13_known_pos : diskAff13 0 16 (by unfold f3Q; norm_num) = T3Disk13.zeroPos := by
  unfold diskAff13
  have h0 : ‖((0 : ℚ) : ℚ_[13])‖ < 1 := by rw [Rat.cast_zero, norm_zero]; norm_num
  have h16 : ‖((16 : ℚ) : ℚ_[13]) - 16‖ < 1 := by rw [Rat.cast_ofNat, sub_self, norm_zero]; norm_num
  rw [ite_eq_left h0, ite_eq_left h16]

theorem diskAff13_known_neg : diskAff13 0 (-16) (by unfold f3Q; norm_num) = T3Disk13.zeroNeg := by
  unfold diskAff13
  have h0 : ‖((0 : ℚ) : ℚ_[13])‖ < 1 := by rw [Rat.cast_zero, norm_zero]; norm_num
  have h32_one : ‖(32 : ℚ_[13])‖ = 1 := by
    have hnd : ¬ ((13 : ℤ_[13]) ∣ (32 : ℤ_[13])) :=
      not_dvd_p_of_int_not_dvd (p := 13) (a := 32) (by norm_num)
    have h1 : ‖(32 : ℤ_[13])‖ = 1 := norm_eq_one_of_not_dvd_p hnd
    rw [PadicInt.norm_def] at h1
    exact_mod_cast h1
  have hnot : ¬ ‖((-16 : ℚ) : ℚ_[13]) - 16‖ < 1 := by
    have heq : ((-16 : ℚ) : ℚ_[13]) - 16 = -(32 : ℚ_[13]) := by push_cast; ring
    rw [heq, norm_neg, h32_one]
    norm_num
  rw [ite_eq_left h0, ite_eq_right hnot]

theorem diskAff13_neg_v_of_zeroNeg {u v : ℚ} (h : v ^ 2 = f3Q u)
    (hd : diskAff13 u v h = T3Disk13.zeroNeg) :
    diskAff13 u (-v) (by simpa using h) = T3Disk13.zeroPos := by
  obtain ⟨hu, hvp⟩ := diskAff13_eq_zeroNeg_implies h hd
  unfold diskAff13
  rw [ite_eq_left hu, ite_eq_left ((disk_involution_swap v).mp hvp)]

/-- If `‖(u : ℚ_[13])‖ < 1`, then `‖(u : ℚ_[13]) / 13‖ ≤ 1`. -/
theorem norm_div_13_le_one {u : ℚ} (hu : ‖(u : ℚ_[13])‖ < 1) :
    ‖(u : ℚ_[13]) / (13 : ℚ_[13])‖ ≤ 1 := by
  have hu_int : ‖(u : ℚ_[13])‖ ≤ 1 := hu.le
  let uz : ℤ_[13] := ⟨(u : ℚ_[13]), hu_int⟩
  have hdvd : ((13 : ℕ) : ℤ_[13]) ∣ uz := by
    rw [← PadicInt.norm_lt_one_iff_dvd]
    rw [PadicInt.norm_def]
    exact hu
  obtain ⟨q, hq⟩ := hdvd
  have hdiv : (u : ℚ_[13]) / (13 : ℚ_[13]) = (q : ℚ_[13]) := by
    have h13 : (13 : ℚ_[13]) ≠ 0 := prime_q_ne_zero 13
    have huz : (u : ℚ_[13]) = (13 : ℚ_[13]) * (q : ℚ_[13]) := by
      have := congrArg (fun x : ℤ_[13] => (x : ℚ_[13])) hq
      change (u : ℚ_[13]) = ((13 : ℕ) : ℚ_[13]) * (q : ℚ_[13]) at this
      simpa using this
    rw [huz, mul_div_cancel_left₀ _ h13]
  rw [hdiv, ← PadicInt.norm_def]
  exact PadicInt.norm_le_one q

/-- Concrete uniformizer `w = u / 13 : ℤ_[13]` on the disks `‖u‖_13 < 1`. -/
noncomputable def w13 (u : ℚ) : ℤ_[13] :=
  if hu : ‖(u : ℚ_[13])‖ < 1 then
    (⟨(u : ℚ_[13]) / (13 : ℚ_[13]), norm_div_13_le_one hu⟩ : ℤ_[13])
  else 0

theorem w13_spec {u : ℚ} (hu : ‖(u : ℚ_[13])‖ < 1) :
    (13 : ℚ_[13]) * (w13 u : ℚ_[13]) = (u : ℚ_[13]) := by
  have hw : w13 u = (⟨(u : ℚ_[13]) / (13 : ℚ_[13]), norm_div_13_le_one hu⟩ : ℤ_[13]) := by
    simp only [w13, hu, ↓reduceDIte]
    exact Subtype.ext rfl
  rw [hw]
  change (13 : ℚ_[13]) * ((u : ℚ_[13]) / (13 : ℚ_[13])) = (u : ℚ_[13])
  exact mul_div_cancel₀ _ (prime_q_ne_zero 13)

theorem u_eq_zero_of_w13_zero {u : ℚ} (hu : ‖(u : ℚ_[13])‖ < 1) (hw : w13 u = 0) :
    u = 0 := by
  have hq : (u : ℚ_[13]) = 0 := by
    rw [← w13_spec hu, hw]
    simp
  exact_mod_cast hq

noncomputable def w_pos13 (u _v : ℚ) (_h : _v ^ 2 = f3Q u) : ℤ_[13] := w13 u
noncomputable def w_neg13 (u _v : ℚ) (_h : _v ^ 2 = f3Q u) : ℤ_[13] := w13 u

theorem u_eq_zero_of_w_pos13_zero (u v : ℚ) (h : v ^ 2 = f3Q u)
    (hd : diskAff13 u v h = T3Disk13.zeroPos) (hw : w_pos13 u v h = 0) : u = 0 :=
  u_eq_zero_of_w13_zero (diskAff13_eq_zeroPos_implies h hd).1 hw

theorem u_eq_zero_of_w_neg13_zero (u v : ℚ) (h : v ^ 2 = f3Q u)
    (hd : diskAff13 u v h = T3Disk13.zeroNeg) (hw : w_neg13 u v h = 0) : u = 0 :=
  u_eq_zero_of_w13_zero (diskAff13_eq_zeroNeg_implies h hd).1 hw

/-! ### Section 3: Explicit binomial power series `a_pos13, b_pos13, a_neg13, b_neg13` -/

/-- Inverse of `4` in `ℤ_[13]` (since `13 ∤ 4`). -/
noncomputable def inv4_13 : ℤ_[13] :=
  ↑(isUnit_natCast_of_not_dvd (p := 13) (m := 4) (by decide)).unit⁻¹

theorem four_mul_inv4_13 : (4 : ℤ_[13]) * inv4_13 = 1 := by
  unfold inv4_13
  exact (isUnit_natCast_of_not_dvd (p := 13) (m := 4) (by decide)).mul_val_inv

/-- Generalized binomial coefficient `binom(-1/2, m) = (-1)^m * C(2m, m) * 4^{-m} ∈ ℤ_[13]`. -/
noncomputable def binomHalfNeg (m : ℕ) : ℤ_[13] :=
  (-1 : ℤ_[13]) ^ m * (Nat.choose (2 * m) m : ℤ_[13]) * inv4_13 ^ m

theorem binomHalfNeg_zero : binomHalfNeg 0 = 1 := by
  simp [binomHalfNeg]

/-- Key binomial recurrence `(m + 1) * C(2m + 2, m + 1) = (4m + 2) * C(2m, m)` over `ℕ`. -/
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

theorem binomHalfNeg_recurrence (m : ℕ) :
    2 * ((m : ℤ_[13]) + 1) * binomHalfNeg (m + 1) + (2 * (m : ℤ_[13]) + 1) * binomHalfNeg m = 0 := by
  unfold binomHalfNeg
  have hnat : ((m : ℤ_[13]) + 1) * (Nat.choose (2 * (m + 1)) (m + 1) : ℤ_[13]) =
      (4 * (m : ℤ_[13]) + 2) * (Nat.choose (2 * m) m : ℤ_[13]) := by
    exact_mod_cast succ_mul_choose_two_mul_succ m
  have h4 := four_mul_inv4_13
  calc 2 * ((m : ℤ_[13]) + 1) *
        ((-1 : ℤ_[13]) ^ (m + 1) * (Nat.choose (2 * (m + 1)) (m + 1) : ℤ_[13]) * inv4_13 ^ (m + 1))
      + (2 * (m : ℤ_[13]) + 1) * ((-1 : ℤ_[13]) ^ m * (Nat.choose (2 * m) m : ℤ_[13]) * inv4_13 ^ m)
      = -2 * (-1 : ℤ_[13]) ^ m * inv4_13 ^ m * inv4_13 *
          (((m : ℤ_[13]) + 1) * (Nat.choose (2 * (m + 1)) (m + 1) : ℤ_[13]))
        + (2 * (m : ℤ_[13]) + 1) * (-1 : ℤ_[13]) ^ m *
          (Nat.choose (2 * m) m : ℤ_[13]) * inv4_13 ^ m := by
          rw [pow_succ, pow_succ]; ring
    _ = -2 * (-1 : ℤ_[13]) ^ m * inv4_13 ^ m * inv4_13 *
          ((4 * (m : ℤ_[13]) + 2) * (Nat.choose (2 * m) m : ℤ_[13]))
        + (2 * (m : ℤ_[13]) + 1) * (-1 : ℤ_[13]) ^ m *
          (Nat.choose (2 * m) m : ℤ_[13]) * inv4_13 ^ m := by rw [hnat]
    _ = (1 - (4 : ℤ_[13]) * inv4_13) *
          ((2 * (m : ℤ_[13]) + 1) * (-1 : ℤ_[13]) ^ m *
            (Nat.choose (2 * m) m : ℤ_[13]) * inv4_13 ^ m) := by ring
    _ = 0 := by rw [h4]; ring

/-- Formal power series `(1 + X)^(-1/2) ∈ ℤ_[13]⟦X⟧`. -/
noncomputable def invSqrtSeries : PowerSeries ℤ_[13] :=
  PowerSeries.mk binomHalfNeg

theorem invSqrtSeries_constantCoeff : PowerSeries.constantCoeff invSqrtSeries = 1 := by
  rw [invSqrtSeries, PowerSeries.constantCoeff_mk, binomHalfNeg_zero]

/-- Differential equation `2 * (1 + X) * invSqrtSeries' + invSqrtSeries = 0` in `ℤ_[13]⟦X⟧`. -/
theorem invSqrtSeries_diffeq :
    (2 : PowerSeries ℤ_[13]) * (1 + PowerSeries.X) * PowerSeries.derivative invSqrtSeries
      + invSqrtSeries = 0 := by
  ext n
  have hd : ∀ k : ℕ,
      PowerSeries.coeff k (PowerSeries.derivative invSqrtSeries) =
        ((k : ℤ_[13]) + 1) * binomHalfNeg (k + 1) := by
    intro k
    simp [invSqrtSeries, PowerSeries.coeff_derivative, mul_comm]
  have hrew : (2 : PowerSeries ℤ_[13]) * (1 + PowerSeries.X) *
        PowerSeries.derivative invSqrtSeries =
      2 * PowerSeries.derivative invSqrtSeries +
        2 * (PowerSeries.X * PowerSeries.derivative invSqrtSeries) := by ring
  rw [map_add, map_zero, hrew, map_add,
    show (2 : PowerSeries ℤ_[13]) = PowerSeries.C (2 : ℤ_[13]) from (map_ofNat _ 2).symm,
    PowerSeries.coeff_C_mul, PowerSeries.coeff_C_mul,
    show PowerSeries.coeff n invSqrtSeries = binomHalfNeg n from
      PowerSeries.coeff_mk n binomHalfNeg]
  cases n with
  | zero =>
    rw [PowerSeries.coeff_zero_X_mul, hd 0]
    simpa [binomHalfNeg_zero] using binomHalfNeg_recurrence 0
  | succ m =>
    rw [PowerSeries.coeff_succ_X_mul, hd (m + 1), hd m]
    have hrec := binomHalfNeg_recurrence (m + 1)
    push_cast at hrec ⊢
    linear_combination hrec

/-- In `ℤ_[13]⟦X⟧`, `(1 + X) * ((1 + X)^(-1/2))^2 = 1`. -/
theorem one_add_X_mul_invSqrtSeries_sq :
    (1 + PowerSeries.X) * invSqrtSeries ^ 2 = 1 := by
  set g : PowerSeries ℤ_[13] := (1 + PowerSeries.X) * invSqrtSeries ^ 2 with hg_def
  have hdg : PowerSeries.derivative g = 0 := by
    rw [hg_def]
    calc PowerSeries.derivative ((1 + PowerSeries.X) * invSqrtSeries ^ 2)
        = (PowerSeries.derivative (1 + PowerSeries.X)) * invSqrtSeries ^ 2 +
            (1 + PowerSeries.X) * PowerSeries.derivative (invSqrtSeries ^ 2) := by
            rw [Derivation.leibniz, smul_eq_mul, smul_eq_mul]
            ring
      _ = 1 * invSqrtSeries ^ 2 +
            (1 + PowerSeries.X) * ((2 : PowerSeries ℤ_[13]) * invSqrtSeries *
              PowerSeries.derivative invSqrtSeries) := by
            have hd1 : PowerSeries.derivative (1 + PowerSeries.X : PowerSeries ℤ_[13]) = 1 := by
              simp [map_add]
            have hdsq : PowerSeries.derivative (invSqrtSeries ^ 2) =
                (2 : PowerSeries ℤ_[13]) * invSqrtSeries *
                  PowerSeries.derivative invSqrtSeries := by
              rw [sq, Derivation.leibniz, smul_eq_mul]
              ring
            rw [hd1, hdsq]
      _ = invSqrtSeries *
            ((2 : PowerSeries ℤ_[13]) * (1 + PowerSeries.X) *
              PowerSeries.derivative invSqrtSeries + invSqrtSeries) := by ring
      _ = 0 := by rw [invSqrtSeries_diffeq, mul_zero]
  ext n
  cases n with
  | zero =>
    simp only [PowerSeries.coeff_zero_eq_constantCoeff]
    rw [hg_def, map_mul, map_pow, map_add, map_one, PowerSeries.constantCoeff_X,
      invSqrtSeries_constantCoeff]
    ring
  | succ k =>
    have hcoeff0 : PowerSeries.coeff k (PowerSeries.derivative g) = 0 := by
      rw [hdg, map_zero]
    rw [PowerSeries.coeff_derivative] at hcoeff0
    have hnat_ne : ((k : ℤ_[13]) + 1) ≠ 0 := by
      have hq : (((k + 1 : ℕ) : ℚ_[13])) ≠ 0 := Nat.cast_ne_zero.mpr (Nat.succ_ne_zero k)
      intro h0
      apply hq
      have := congrArg (fun x : ℤ_[13] => (x : ℚ_[13])) h0
      simpa using this
    have : PowerSeries.coeff (k + 1) g = 0 :=
      (mul_eq_zero.mp (by simpa [mul_comm] using hcoeff0)).resolve_left hnat_ne
    rw [this, PowerSeries.coeff_one, ite_eq_right (Nat.succ_ne_zero k)]

/-- `h(T) = T + (1/4) T^2 + (1/16) T^3 + (1/64) T^4 + (1/256) T^5 ∈ ℤ_[13]⟦T⟧`,
so `f_3(T) = 256 * (1 + h(T))`. -/
noncomputable def hSeries13 : PowerSeries ℤ_[13] :=
  PowerSeries.X + PowerSeries.C inv4_13 * PowerSeries.X ^ 2
    + PowerSeries.C (inv4_13 ^ 2) * PowerSeries.X ^ 3
    + PowerSeries.C (inv4_13 ^ 3) * PowerSeries.X ^ 4
    + PowerSeries.C (inv4_13 ^ 4) * PowerSeries.X ^ 5

/-- Defining polynomial `f_3(T) ∈ ℤ_[13]⟦T⟧`. -/
noncomputable def f3Series13 : PowerSeries ℤ_[13] :=
  256 + 256 * PowerSeries.X + 64 * PowerSeries.X ^ 2 + 16 * PowerSeries.X ^ 3
    + 4 * PowerSeries.X ^ 4 + PowerSeries.X ^ 5

theorem f3Series13_eq :
    f3Series13 = 256 * (1 + hSeries13) := by
  have h4 := four_mul_inv4_13
  have hc4 : (4 : PowerSeries ℤ_[13]) * PowerSeries.C inv4_13 = 1 := by
    rw [show (4 : PowerSeries ℤ_[13]) = PowerSeries.C (4 : ℤ_[13]) from (map_ofNat _ 4).symm,
      ← map_mul, h4, map_one]
  have hc16 : (16 : PowerSeries ℤ_[13]) * PowerSeries.C (inv4_13 ^ 2) = 1 := by
    rw [map_pow, show (16 : PowerSeries ℤ_[13]) = (4 : PowerSeries ℤ_[13]) ^ 2 by ring, ← mul_pow,
      hc4, one_pow]
  have hc64 : (64 : PowerSeries ℤ_[13]) * PowerSeries.C (inv4_13 ^ 3) = 1 := by
    rw [map_pow, show (64 : PowerSeries ℤ_[13]) = (4 : PowerSeries ℤ_[13]) ^ 3 by ring, ← mul_pow,
      hc4, one_pow]
  have hc256 : (256 : PowerSeries ℤ_[13]) * PowerSeries.C (inv4_13 ^ 4) = 1 := by
    rw [map_pow, show (256 : PowerSeries ℤ_[13]) = (4 : PowerSeries ℤ_[13]) ^ 4 by ring, ← mul_pow,
      hc4, one_pow]
  unfold f3Series13 hSeries13
  calc (256 : PowerSeries ℤ_[13]) + 256 * PowerSeries.X + 64 * PowerSeries.X ^ 2 +
        16 * PowerSeries.X ^ 3 + 4 * PowerSeries.X ^ 4 + PowerSeries.X ^ 5
      = 256 + 256 * PowerSeries.X +
        64 * ((4 * PowerSeries.C inv4_13) * PowerSeries.X ^ 2) +
        16 * ((16 * PowerSeries.C (inv4_13 ^ 2)) * PowerSeries.X ^ 3) +
        4 * ((64 * PowerSeries.C (inv4_13 ^ 3)) * PowerSeries.X ^ 4) +
        (256 * PowerSeries.C (inv4_13 ^ 4)) * PowerSeries.X ^ 5 := by
          rw [hc4, hc16, hc64, hc256]; ring
    _ = 256 * (1 + (PowerSeries.X + PowerSeries.C inv4_13 * PowerSeries.X ^ 2 +
        PowerSeries.C (inv4_13 ^ 2) * PowerSeries.X ^ 3 +
        PowerSeries.C (inv4_13 ^ 3) * PowerSeries.X ^ 4 +
        PowerSeries.C (inv4_13 ^ 4) * PowerSeries.X ^ 5)) := by ring

theorem hSeries13_constantCoeff : PowerSeries.constantCoeff hSeries13 = 0 := by
  unfold hSeries13
  simp

theorem hasSubst_hSeries13 : PowerSeries.HasSubst hSeries13 :=
  PowerSeries.HasSubst.of_constantCoeff_zero hSeries13_constantCoeff

/-- Explicit formal power series `16 / v = (1 + h(T))^(-1/2) ∈ ℤ_[13]⟦T⟧` on `(0, +16)`. -/
noncomputable def sPos13 : PowerSeries ℤ_[13] :=
  invSqrtSeries.subst hSeries13

/-- Exact differential-expansion identity: `f_3(T) * (16 / v)^2 = 256 = 16^2` in `ℤ_[13]⟦T⟧`. -/
theorem f3Series13_mul_sPos13_sq :
    f3Series13 * sPos13 ^ 2 = 256 := by
  have hs := hasSubst_hSeries13
  have hsub : (1 + hSeries13) * sPos13 ^ 2 = 1 := by
    have h1 := congrArg (PowerSeries.subst hSeries13) one_add_X_mul_invSqrtSeries_sq
    rw [PowerSeries.subst_mul hs, PowerSeries.subst_add hs, PowerSeries.subst_pow hs,
      PowerSeries.subst_X hs,
      show (1 : PowerSeries ℤ_[13]) = PowerSeries.C (1 : ℤ_[13]) from (map_one _).symm,
      PowerSeries.subst_C (1 : ℤ_[13])] at h1
    change (1 + hSeries13) * sPos13 ^ 2 = 1 at h1
    exact h1
  rw [f3Series13_eq, mul_assoc, hsub, mul_one]

theorem f3Series13_mul_sNeg13_sq :
    f3Series13 * (-sPos13) ^ 2 = 256 := by
  simpa using f3Series13_mul_sPos13_sq

theorem sPos13_constantCoeff : PowerSeries.constantCoeff sPos13 = 1 := by
  change MvPowerSeries.constantCoeff (PowerSeries.subst hSeries13 invSqrtSeries) = 1
  rw [PowerSeries.constantCoeff_subst hasSubst_hSeries13]
  have hsum :
      (∑ᶠ d : ℕ, (PowerSeries.coeff d invSqrtSeries) • MvPowerSeries.constantCoeff (hSeries13 ^ d)) =
        PowerSeries.coeff 0 invSqrtSeries := by
    rw [finsum_eq_single _ 0]
    · simp
    · intro d hd
      rw [map_pow, show MvPowerSeries.constantCoeff hSeries13 = 0 from hSeries13_constantCoeff,
        zero_pow hd, smul_zero]
  rw [hsum, PowerSeries.coeff_zero_eq_constantCoeff, invSqrtSeries_constantCoeff]

/-- Explicit `ℤ_[13]` power-series coefficients of `16 * ω_0 = 16 du / v` on `(0, +16)`. -/
noncomputable def a_pos13 (k : ℕ) : ℤ_[13] := PowerSeries.coeff k sPos13

/-- Explicit `ℤ_[13]` power-series coefficients of `16 * ω_1 = 16 u du / v` on `(0, +16)`. -/
noncomputable def b_pos13 (k : ℕ) : ℤ_[13] := PowerSeries.coeff k (PowerSeries.X * sPos13)

/-- Explicit `ℤ_[13]` power-series coefficients of `16 * ω_0` on `(0, -16)`. -/
noncomputable def a_neg13 (k : ℕ) : ℤ_[13] := -a_pos13 k

/-- Explicit `ℤ_[13]` power-series coefficients of `16 * ω_1` on `(0, -16)`. -/
noncomputable def b_neg13 (k : ℕ) : ℤ_[13] := -b_pos13 k

theorem ha_pos13_0 : a_pos13 0 = 1 := by
  unfold a_pos13
  rw [PowerSeries.coeff_zero_eq_constantCoeff, sPos13_constantCoeff]
theorem hb_pos13_0 : b_pos13 0 = 0 := by unfold b_pos13; simp
theorem ha_neg13_0 : a_neg13 0 = -1 := by unfold a_neg13; rw [ha_pos13_0]
theorem hb_neg13_0 : b_neg13 0 = 0 := by unfold b_neg13; rw [hb_pos13_0, neg_zero]

theorem b_pos13_succ (k : ℕ) : b_pos13 (k + 1) = a_pos13 k := by
  unfold b_pos13 a_pos13
  rw [PowerSeries.coeff_succ_X_mul]

/-- Check first derivative coefficient `a_pos13 1 = -1/2` (from `f3 * s^2 = 256` at coeff `1`). -/
theorem two_mul_a_pos13_one : (2 : ℤ_[13]) * a_pos13 1 = -1 := by
  have hc1 := congrArg (PowerSeries.coeff 1) f3Series13_mul_sPos13_sq
  have h1 : PowerSeries.coeff 1 (256 : PowerSeries ℤ_[13]) = 0 := by
    rw [show (256 : PowerSeries ℤ_[13]) = PowerSeries.C (256 : ℤ_[13]) from (map_ofNat _ 256).symm,
      PowerSeries.coeff_C, ite_eq_right (by decide)]
  rw [h1, PowerSeries.coeff_one_mul] at hc1
  have hfs0 : PowerSeries.constantCoeff f3Series13 = 256 := by
    unfold f3Series13
    rw [show (256 : PowerSeries ℤ_[13]) = PowerSeries.C (256 : ℤ_[13]) from (map_ofNat _ 256).symm]
    simp
  have hfs1 : PowerSeries.coeff 1 f3Series13 = 256 := by
    unfold f3Series13
    rw [show (256 : PowerSeries ℤ_[13]) = PowerSeries.C (256 : ℤ_[13]) from (map_ofNat _ 256).symm]
    simp [PowerSeries.coeff_X_pow]
  have hs0 : PowerSeries.constantCoeff (sPos13 ^ 2) = 1 := by
    rw [map_pow, sPos13_constantCoeff, one_pow]
  have hs1 : PowerSeries.coeff 1 (sPos13 ^ 2) = 2 * a_pos13 1 := by
    rw [sq, PowerSeries.coeff_one_mul, sPos13_constantCoeff,
      show PowerSeries.coeff 1 sPos13 = a_pos13 1 from rfl]
    ring
  rw [hfs0, hfs1, hs0, hs1] at hc1
  have h256 : (256 : ℤ_[13]) ≠ 0 := by
    intro h0
    have := congrArg (fun x : ℤ_[13] => (x : ℚ_[13])) h0
    norm_num at this
  exact mul_left_cancel₀ h256 (by linear_combination hc1)

/-! ### Section 4: Minimal self-contained `tinyIntegral` core & `T3GlobalAGBridgeP13` -/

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
    have hdvd : p ^ v ∣ n := pow_padicValNat_dvd
    have hle : p ^ v ≤ n := Nat.le_of_dvd (by omega) hdvd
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
    ∃ t : ℤ_[p],
      (t : ℚ_[p]) = ∑' k : ℕ, termInt c (k + 1) u ∧
      (p : ℤ_[p]) ^ 2 * u ∣ t :=
  exists_padicInt_dvd_of_norm_le <|
    IsUltrametricDist.norm_tsum_le_of_forall_le fun k =>
      norm_termInt_le_p_sq_mul_u hp5 (Nat.succ_pos k) c u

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

theorem tinyIntegral_neg {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (c : ℕ → ℤ_[p]) (u : ℤ_[p]) :
    tinyIntegral (fun k => -c k) u = -tinyIntegral c u := by
  simpa using tinyIntegral_linear_comb hp5 (-1) 0 c (fun _ => 0) u

theorem analytic_linear_comb_unique_zero_at_zero {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    {c₀ c₁ : ℤ_[p]} {a b : ℕ → ℤ_[p]}
    (hlead : ¬ ((p : ℤ_[p]) ∣ c₀ * a 0 + c₁ * b 0)) (u : ℤ_[p]) :
    (c₀ : ℚ_[p]) * tinyIntegral a u + (c₁ : ℚ_[p]) * tinyIntegral b u = 0 ↔ u = 0 := by
  constructor
  · intro h0
    let c : ℕ → ℤ_[p] := fun k => c₀ * a k + c₁ * b k
    have hc0 : ¬ ((p : ℤ_[p]) ∣ c 0) := hlead
    have htiny : tinyIntegral c u = 0 := by
      rw [tinyIntegral_linear_comb hp5 c₀ c₁ a b u, h0]
    by_contra hu
    have hlin : ‖termInt c 0 u‖ = (p : ℝ)⁻¹ * ‖(u : ℚ_[p])‖ := by
      rw [termInt_zero, norm_mul, norm_mul, Padic.norm_p]
      have hc1 : ‖(c 0 : ℚ_[p])‖ = 1 := by
        rw [← PadicInt.norm_def]; exact norm_eq_one_of_not_dvd_p hc0
      rw [hc1, one_mul]
    obtain ⟨t, ht_eq, ht_dvd⟩ := tsum_tail1_in_ideal hp5 c u
    have hlt : ‖∑' k : ℕ, termInt c (k + 1) u‖ < ‖termInt c 0 u‖ := by
      rw [← ht_eq, hlin]
      have hupos : 0 < ‖(u : ℚ_[p])‖ := norm_pos_iff.mpr (PadicInt.coe_ne_zero.mpr hu)
      have hp_lt : ((p : ℝ)⁻¹) ^ 2 < (p : ℝ)⁻¹ := by
        simpa using inv_p_pow_lt (p := p) (m := 1) (n := 2) (by omega)
      calc ‖(t : ℚ_[p])‖
          ≤ ‖(((p : ℤ_[p]) ^ 2 * u : ℤ_[p]) : ℚ_[p])‖ := norm_le_of_padicInt_dvd ht_dvd
        _ = ((p : ℝ)⁻¹) ^ 2 * ‖(u : ℚ_[p])‖ := by push_cast; rw [norm_mul, norm_pow_p]
        _ < (p : ℝ)⁻¹ * ‖(u : ℚ_[p])‖ := mul_lt_mul_of_pos_right hp_lt hupos
    have hsplit : tinyIntegral c u = termInt c 0 u + ∑' k : ℕ, termInt c (k + 1) u := by
      unfold tinyIntegral; exact (summable_termInt hp5 c u).tsum_eq_zero_add
    have hnorm0 : ‖tinyIntegral c u‖ = 0 := by rw [htiny, norm_zero]
    rw [hsplit, IsUltrametricDist.norm_add_eq_max_of_norm_ne_norm (ne_of_gt hlt),
      max_eq_left hlt.le, hlin] at hnorm0
    have hupos : 0 < ‖(u : ℚ_[p])‖ := norm_pos_iff.mpr (PadicInt.coe_ne_zero.mpr hu)
    have hp_inv_pos : 0 < (p : ℝ)⁻¹ := by
      have : (0 : ℝ) < (p : ℝ) := by exact_mod_cast (Fact.out : p.Prime).pos
      positivity
    linarith [mul_pos hp_inv_pos hupos]
  · intro hu; subst hu; simp [tinyIntegral_at_zero]

/-- Verbatim copy of `Wall2ColemanAnalyticBridge.T3GlobalAGBridgeP13`. -/
structure T3GlobalAGBridgeP13 where
  J : Type*
  [instAddCommGroup : AddCommGroup J]
  D0 : J
  L : J →+ (ℚ_[13] × ℚ_[13])
  finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 1 → ℤ),
    n ≠ 0 ∧ n • x = ∑ i, c i • (fun _ => D0) i
  c₀ : ℤ_[13]
  c₁ : ℤ_[13]
  hc₀_unit : ¬ ((13 : ℤ_[13]) ∣ c₀)
  ann_D0 : (c₀ : ℚ_[13]) * (L D0).1 + (c₁ : ℚ_[13]) * (L D0).2 = 0
  ajAff : (u v : ℚ) → v ^ 2 = f3Q u → J
  diskAff : (u v : ℚ) → v ^ 2 = f3Q u → T3Disk13
  not_inf_of_affine : ∀ (u v : ℚ) (h : v ^ 2 = f3Q u), diskAff u v h ≠ T3Disk13.inf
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

/-! ### Section 5: Composition with `Wall2T3SelmerTie` & `Wall2SelmerSExactSeq`
    (`K_3 = ℚ[X]/(g6)`, `h_{K_3} = 1`, `GRH = 0`, `dim_F2 Sel^2(J_3) ≤ 1`) -/

/-- The `t = 3` defining polynomial `g6(X) = X^5 + 4 X^4 + 4 X^3 + 4 X^2 + 4 X + 4` over `ℤ`
(matching `Wall2T3SelmerTie.g6`). -/
noncomputable def g6 : Polynomial ℤ :=
  X ^ 5 + 4 * X ^ 4 + 4 * X ^ 3 + 4 * X ^ 2 + 4 * X + 4

private theorem g6_eq_C :
    g6 = X ^ 5 + C 4 * X ^ 4 + C 4 * X ^ 3 + C 4 * X ^ 2 + C 4 * X + C 4 := by
  unfold g6; simp [map_ofNat]

theorem g6_coeff_five : g6.coeff 5 = 1 := by
  rw [g6_eq_C]; simp [coeff_X_pow, coeff_X]

theorem g6_coeff_gt_five {i : ℕ} (hi : 5 < i) : g6.coeff i = 0 := by
  rw [g6_eq_C]
  have h4 : (4 : Polynomial ℤ).coeff i = 0 := by
    rw [show (4 : Polynomial ℤ) = C 4 from (map_ofNat C 4).symm, coeff_C, ite_eq_right (by omega)]
  simp [coeff_X_pow, coeff_X, h4, show i ≠ 5 by omega, show i ≠ 4 by omega,
    show i ≠ 3 by omega, show i ≠ 2 by omega, show (1 : ℕ) ≠ i by omega]

theorem g6_natDegree : g6.natDegree = 5 := by
  apply Polynomial.natDegree_eq_of_le_of_coeff_ne_zero
  · rw [Polynomial.natDegree_le_iff_coeff_eq_zero]; exact fun i hi => g6_coeff_gt_five hi
  · rw [g6_coeff_five]; norm_num

theorem g6_monic : g6.Monic := by
  rw [Polynomial.Monic, Polynomial.leadingCoeff, g6_natDegree, g6_coeff_five]

private noncomputable def g6Mod5 : Polynomial (ZMod 5) :=
  g6.map (Int.castRingHom (ZMod 5))

private theorem g6Mod5_eq :
    g6Mod5 = X ^ 5 + C (4 : ZMod 5) * X ^ 4 + C (4 : ZMod 5) * X ^ 3
      + C (4 : ZMod 5) * X ^ 2 + C (4 : ZMod 5) * X + C (4 : ZMod 5) := by
  unfold g6Mod5 g6
  simp [Polynomial.map_add, Polynomial.map_mul, Polynomial.map_pow, map_ofNat]

private def rem1 (a b : ZMod 5) : ZMod 5 :=
  let c2 := 4 - a
  let c1 := 4 - b - a * c2
  let c0 := 4 - a * c1 - b * c2
  4 - b * c1 - a * c0

private def rem0 (a b : ZMod 5) : ZMod 5 :=
  let c2 := 4 - a
  let c1 := 4 - b - a * c2
  let c0 := 4 - a * c1 - b * c2
  4 - b * c0

private theorem g6Mod5_no_root : ∀ x : ZMod 5, g6Mod5.eval x ≠ 0 := by
  have h : ∀ x : ZMod 5, x ^ 5 + 4 * x ^ 4 + 4 * x ^ 3 + 4 * x ^ 2 + 4 * x + 4 ≠ 0 := by decide
  intro x; rw [g6Mod5_eq]; simpa using h x

private theorem g6Mod5_no_common_rem : ∀ a b : ZMod 5, ¬ (rem1 a b = 0 ∧ rem0 a b = 0) := by
  decide

private theorem g6Mod5_no_monic_quad_dvd (a b : ZMod 5) :
    ¬ (X ^ 2 + C a * X + C b) ∣ g6Mod5 := by
  set p : Polynomial (ZMod 5) := X ^ 2 + C a * X + C b with hp_def
  intro hdvd
  have hq : ∃ q : Polynomial (ZMod 5),
      g6Mod5 = p * q + (C (rem1 a b) * X + C (rem0 a b)) := by
    refine ⟨X ^ 3 + C (4 - a) * X ^ 2 + C (4 - b - a * (4 - a)) * X
        + C (4 - a * (4 - b - a * (4 - a)) - b * (4 - a)), ?_⟩
    rw [g6Mod5_eq]; unfold rem1 rem0; simp only [hp_def, map_sub, map_mul, map_ofNat]; ring
  obtain ⟨q, hq⟩ := hq
  have hrem_dvd : p ∣ C (rem1 a b) * X + C (rem0 a b) := by
    have hsub : C (rem1 a b) * X + C (rem0 a b) = g6Mod5 - p * q := by rw [hq]; ring
    rw [hsub]; exact dvd_sub hdvd (dvd_mul_right p q)
  have hp_deg : p.natDegree = 2 := by rw [hp_def]; compute_degree!
  have hr_deg : (C (rem1 a b) * X + C (rem0 a b)).natDegree < 2 := by
    calc (C (rem1 a b) * X + C (rem0 a b)).natDegree
        ≤ max (C (rem1 a b) * X).natDegree (C (rem0 a b)).natDegree := natDegree_add_le _ _
      _ ≤ max 1 0 := by
          gcongr
          · calc (C (rem1 a b) * X).natDegree
                ≤ (C (rem1 a b)).natDegree + X.natDegree := natDegree_mul_le
              _ ≤ 0 + 1 := by simp [natDegree_C]
          · simp [natDegree_C]
      _ < 2 := by norm_num
  have hr_zero : C (rem1 a b) * X + C (rem0 a b) = 0 := by
    by_contra hne
    have hle := Polynomial.natDegree_le_of_dvd hrem_dvd hne
    omega
  exact g6Mod5_no_common_rem a b
    ⟨by simpa [coeff_C_mul, coeff_X] using congrArg (fun f => f.coeff 1) hr_zero,
     by simpa [coeff_C_mul, coeff_X] using congrArg (fun f => f.coeff 0) hr_zero⟩

private theorem no_monic_deg1_or_deg2_dvd_g6Mod5 (d : Polynomial (ZMod 5))
    (hmon : d.Monic) (hdvd : d ∣ g6Mod5) (hdeg : d.natDegree = 1 ∨ d.natDegree = 2) : False := by
  rcases hdeg with h1 | h2
  · have hd : d = X + C (d.coeff 0) := by
      ext n
      cases n with
      | zero => simp
      | succ n =>
        cases n with
        | zero =>
          have hl := hmon.leadingCoeff; rw [leadingCoeff, h1] at hl; simp [hl]
        | succ n =>
          rw [coeff_eq_zero_of_natDegree_lt (by omega : d.natDegree < n + 2)]; simp [coeff_X]
    have hroot : g6Mod5.eval (-d.coeff 0) = 0 := by
      rcases hdvd with ⟨q, hq⟩; rw [hq, hd]; simp
    exact g6Mod5_no_root (-d.coeff 0) hroot
  · have hd : d = X ^ 2 + C (d.coeff 1) * X + C (d.coeff 0) := by
      ext n
      cases n with
      | zero => simp
      | succ n =>
        cases n with
        | zero => simp
        | succ n =>
          cases n with
          | zero =>
            have hl := hmon.leadingCoeff; rw [leadingCoeff, h2] at hl; simp [hl]
          | succ n =>
            rw [coeff_eq_zero_of_natDegree_lt (by omega : d.natDegree < n + 3)]
            simp [coeff_X_pow, show n + 3 ≠ 2 by omega]
    rw [hd] at hdvd
    exact g6Mod5_no_monic_quad_dvd (d.coeff 1) (d.coeff 0) hdvd

theorem g6_irreducible_zmod5 : Irreducible (g6.map (Int.castRingHom (ZMod 5))) := by
  change Irreducible g6Mod5
  have hmon5 : g6Mod5.Monic := g6_monic.map _
  have hdeg5 : g6Mod5.natDegree = 5 := by rw [g6Mod5, g6_monic.natDegree_map, g6_natDegree]
  refine ⟨?_, ?_⟩
  · intro hu
    have hdeg := Polynomial.natDegree_eq_zero_of_isUnit hu
    rw [hdeg5] at hdeg; norm_num at hdeg
  · intro f h hmul
    by_contra hcon; push Not at hcon
    obtain ⟨hf_nu, hh_nu⟩ := hcon
    have hg_ne : g6Mod5 ≠ 0 := hmon5.ne_zero
    have hf_ne : f ≠ 0 := fun hf0 => hg_ne (by rw [hf0, zero_mul] at hmul; exact hmul)
    have hh_ne : h ≠ 0 := fun hh0 => hg_ne (by rw [hh0, mul_zero] at hmul; exact hmul)
    have hf_pos : 0 < f.natDegree := by
      by_contra h0; push Not at h0
      exact hf_nu (Polynomial.isUnit_iff_degree_eq_zero.mpr (by
        rw [Polynomial.degree_eq_natDegree hf_ne, Nat.eq_zero_of_le_zero h0]; rfl))
    have hh_pos : 0 < h.natDegree := by
      by_contra h0; push Not at h0
      exact hh_nu (Polynomial.isUnit_iff_degree_eq_zero.mpr (by
        rw [Polynomial.degree_eq_natDegree hh_ne, Nat.eq_zero_of_le_zero h0]; rfl))
    have hsum : f.natDegree + h.natDegree = 5 := by
      rw [← Polynomial.natDegree_mul hf_ne hh_ne, ← hmul, hdeg5]
    have hchoose : (f.natDegree = 1 ∨ f.natDegree = 2) ∨ (h.natDegree = 1 ∨ h.natDegree = 2) := by
      omega
    have kill : ∀ (p q : Polynomial (ZMod 5)), p ≠ 0 → p * q = g6Mod5 →
        (p.natDegree = 1 ∨ p.natDegree = 2) → False := by
      intro p q hp_ne hpq hpdeg
      let d := C p.leadingCoeff⁻¹ * p
      have hc : p.leadingCoeff ≠ 0 := Polynomial.leadingCoeff_ne_zero.mpr hp_ne
      have hd_mon : d.Monic := by
        rw [Polynomial.Monic, Polynomial.leadingCoeff_mul, Polynomial.leadingCoeff_C,
          inv_mul_cancel₀ hc]
      have hd_deg : d.natDegree = p.natDegree :=
        Polynomial.natDegree_C_mul (inv_ne_zero hc)
      have hd_dvd : d ∣ g6Mod5 := by
        refine ⟨C p.leadingCoeff * q, ?_⟩
        rw [← hpq]; dsimp [d]
        have hi : C p.leadingCoeff⁻¹ * C p.leadingCoeff = (1 : Polynomial (ZMod 5)) := by
          rw [← map_mul, inv_mul_cancel₀ hc, map_one]
        calc p * q = (C p.leadingCoeff⁻¹ * C p.leadingCoeff) * (p * q) := by rw [hi, one_mul]
          _ = C p.leadingCoeff⁻¹ * p * (C p.leadingCoeff * q) := by ring
      exact no_monic_deg1_or_deg2_dvd_g6Mod5 d hd_mon hd_dvd (hd_deg ▸ hpdeg)
    rcases hchoose with hfdeg | hhdeg
    · exact kill f h hf_ne hmul.symm hfdeg
    · exact kill h f hh_ne (by rw [mul_comm, ← hmul]) hhdeg

theorem g6_irreducible_int : Irreducible g6 :=
  g6_monic.irreducible_of_irreducible_map (Int.castRingHom (ZMod 5)) g6 g6_irreducible_zmod5

theorem g6_irreducible_rat : Irreducible (g6.map (Int.castRingHom ℚ)) :=
  (Polynomial.IsPrimitive.Int.irreducible_iff_irreducible_map_cast g6_monic.isPrimitive).mp
    g6_irreducible_int

/-- The quintic `t = 3` number field `K_3 = ℚ[X] / (g6)`. -/
noncomputable abbrev g6Q : Polynomial ℚ := g6.map (Int.castRingHom ℚ)

instance instFactIrredG6Q : Fact (Irreducible g6Q) := ⟨g6_irreducible_rat⟩

abbrev K3 : Type := AdjoinRoot g6Q

instance instNumberFieldK3 : NumberField K3 :=
  { to_charZero := inferInstance
    to_finiteDimensional := by
      have hne : g6Q ≠ 0 := g6_irreducible_rat.ne_zero
      exact (AdjoinRoot.powerBasis hne).finite }

private instance : Fact (0 < 2) := ⟨by decide⟩

/-- `ZMod 2`-module structure on any additive commutative group killed by `2`
(avoids `SubmonoidClass.toCommMonoid` diamonds on `Additive ↥selmerGroup`). -/
@[instance_reducible]
def zmod2ModuleOfTwoNsmul {A : Type*} [AddCommMonoid A] (h2 : ∀ x : A, (2 : ℕ) • x = 0) :
    Module (ZMod 2) A where
  smul a x := (a.val : ℕ) • x
  one_smul x := one_nsmul x
  mul_smul a b x := by
    change ((a * b).val : ℕ) • x = (a.val : ℕ) • ((b.val : ℕ) • x)
    rw [ZMod.val_mul, ← mul_nsmul']
    have hmod : a.val * b.val = a.val * b.val % 2 + (a.val * b.val / 2) * 2 :=
      (Nat.div_add_mod _ 2).symm.trans (by ring)
    conv_rhs => rw [hmod]
    rw [add_nsmul, mul_nsmul', h2, nsmul_zero, add_zero]
  smul_zero a := nsmul_zero _
  smul_add a x y := nsmul_add x y _
  add_smul a b x := by
    change ((a + b).val : ℕ) • x = (a.val : ℕ) • x + (b.val : ℕ) • x
    rw [ZMod.val_add, ← add_nsmul]
    have hmod : a.val + b.val = (a.val + b.val) % 2 + ((a.val + b.val) / 2) * 2 :=
      (Nat.div_add_mod _ 2).symm.trans (by ring)
    conv_rhs => rw [hmod]
    rw [add_nsmul, mul_nsmul', h2, nsmul_zero, add_zero]
  zero_smul x := zero_nsmul x

open IsDedekindDomain IsDedekindDomain.selmerGroup

local notation:max K "⟮" S "," n "⟯" => @selmerGroup _ _ _ K _ _ _ S n

/-- Kernel-verified `8 × 8` `ZMod 2` local Selmer matrix from `drafts/t3_selmer_fast_v3.json`
(`rowLabels = [norm_sign, norm_2, norm_3, norm_23, loc2_1, loc2_2, loc3_1, loc23_1]`). -/
def t3LocalMatrix : Matrix (Fin 8) (Fin 8) (ZMod 2) :=
  ![![1, 1, 0, 1, 0, 0, 0, 0],
    ![0, 0, 0, 1, 0, 0, 0, 0],
    ![0, 0, 0, 0, 1, 1, 0, 0],
    ![0, 0, 0, 0, 0, 0, 1, 1],
    ![0, 0, 0, 0, 0, 1, 1, 0],
    ![0, 1, 1, 0, 0, 0, 0, 1],
    ![0, 0, 0, 0, 0, 1, 0, 0],
    ![0, 0, 0, 0, 0, 0, 1, 0]]

/-- Kernel basis matrix `B` (`d0 = [1,1,1,0,0,0,0,0]^T`) from `t3_selmer_fast_v3.json`. -/
def t3KernelBasis : Matrix (Fin 8) (Fin 1) (ZMod 2) :=
  ![![1], ![1], ![1], ![0], ![0], ![0], ![0], ![0]]

/-- Left inverse `L` of `B` from `t3_selmer_fast_v3.json`. -/
def t3BasisLeftInv : Matrix (Fin 1) (Fin 8) (ZMod 2) :=
  ![![1, 0, 0, 0, 0, 0, 0, 0]]

/-- Projection complement `P` from `t3_selmer_fast_v3.json`. -/
def t3ProjComplement : Matrix (Fin 8) (Fin 8) (ZMod 2) :=
  ![![0, 0, 0, 0, 0, 0, 0, 0],
    ![1, 1, 0, 0, 0, 0, 0, 0],
    ![1, 1, 0, 1, 1, 1, 1, 0],
    ![0, 1, 0, 0, 0, 0, 0, 0],
    ![0, 0, 1, 0, 0, 0, 1, 0],
    ![0, 0, 0, 0, 0, 0, 1, 0],
    ![0, 0, 0, 0, 1, 0, 1, 0],
    ![0, 0, 0, 1, 1, 0, 1, 0]]

/-- The distinguished generator `d0 = [1,1,1,0,0,0,0,0]` of `ker(t3LocalMatrix)`. -/
def t3D0Vec : Fin 8 → ZMod 2 := ![1, 1, 1, 0, 0, 0, 0, 0]

/-- Kernel-verified matrix identity `M * B = 0` over `ZMod 2` (no `native_decide`). -/
theorem t3_M_mul_B : t3LocalMatrix * t3KernelBasis = 0 := by
  ext i j; fin_cases i <;> fin_cases j <;> decide

/-- Kernel-verified matrix identity `L * B = 1` over `ZMod 2`. -/
theorem t3_L_mul_B : t3BasisLeftInv * t3KernelBasis = 1 := by
  ext i j; fin_cases i; fin_cases j; decide

/-- Kernel-verified matrix identity `B * L + P * M = I_8` over `ZMod 2`. -/
theorem t3_BL_add_PM :
    t3KernelBasis * t3BasisLeftInv + t3ProjComplement * t3LocalMatrix = 1 := by
  ext i j; fin_cases i <;> fin_cases j <;> decide

theorem t3_M_mulVec_d0 : t3LocalMatrix.mulVec t3D0Vec = 0 := by
  ext i; fin_cases i <;> decide

theorem t3_d0_ne_zero : t3D0Vec ≠ 0 := by
  intro h
  have := congrFun h 0
  revert this; decide

/-- Exact kernel characterization: `ker(t3LocalMatrix) = span_{F_2} {d0}`. -/
theorem t3_ker_eq_span_d0 :
    LinearMap.ker t3LocalMatrix.mulVecLin = Submodule.span (ZMod 2) {t3D0Vec} := by
  ext x
  rw [LinearMap.mem_ker, Submodule.mem_span_singleton]
  constructor
  · intro hx
    refine ⟨(t3BasisLeftInv.mulVec x) 0, ?_⟩
    have hmul :
        (t3KernelBasis * t3BasisLeftInv + t3ProjComplement * t3LocalMatrix).mulVec x = x := by
      rw [t3_BL_add_PM, Matrix.one_mulVec]
    rw [Matrix.add_mulVec, ← Matrix.mulVec_mulVec, ← Matrix.mulVec_mulVec,
      show t3LocalMatrix.mulVec x = 0 from hx, Matrix.mulVec_zero, add_zero] at hmul
    ext i
    have hi := congrFun hmul i
    have hB : (t3KernelBasis.mulVec (t3BasisLeftInv.mulVec x)) i =
        ((t3BasisLeftInv.mulVec x) 0) * t3D0Vec i := by
      simp [Matrix.mulVec, dotProduct, t3KernelBasis, t3D0Vec, mul_comm]
      fin_cases i <;> simp
    rw [← hi, hB]; simp [Pi.smul_apply]
  · rintro ⟨a, rfl⟩
    change t3LocalMatrix.mulVec (a • t3D0Vec) = 0
    rw [Matrix.mulVec_smul, t3_M_mulVec_d0, smul_zero]

/-- **Unconditional kernel-verified `F_2`-dimension**: `dim_{F_2} ker(t3LocalMatrix) = 1`. -/
theorem t3_finrank_ker_eq_one :
    Module.finrank (ZMod 2) (LinearMap.ker t3LocalMatrix.mulVecLin) = 1 := by
  rw [t3_ker_eq_span_d0, finrank_span_singleton t3_d0_ne_zero]

/-- Every element of `K3⟮S, 2⟯` has square `1`. -/
theorem selmer2_sq_eq_one (S : Set (HeightOneSpectrum (𝓞 K3))) (x : K3⟮S, 2⟯) :
    x ^ 2 = 1 := by
  rcases x with ⟨q, _⟩
  obtain ⟨u, rfl⟩ := QuotientGroup.mk_surjective q
  apply Subtype.ext
  change (QuotientGroup.mk u : K3ˣ ⧸ (powMonoidHom 2 : K3ˣ →* K3ˣ).range) ^ 2 = 1
  rw [← QuotientGroup.mk_pow, QuotientGroup.eq_one_iff]
  exact ⟨u, rfl⟩

/-- Every element of `S.unit K3 / (S.unit K3)²` has square `1`. -/
theorem sunitQuot2_sq_eq_one (S : Set (HeightOneSpectrum (𝓞 K3)))
    (x : S.unit K3 ⧸ (powMonoidHom 2 : S.unit K3 →* S.unit K3).range) :
    x ^ 2 = 1 := by
  obtain ⟨u, rfl⟩ := QuotientGroup.mk_surjective x
  rw [← QuotientGroup.mk_pow, QuotientGroup.eq_one_iff]
  exact ⟨u, rfl⟩

theorem selmer2_two_nsmul_eq_zero (S : Set (HeightOneSpectrum (𝓞 K3))) (x : Additive (K3⟮S, 2⟯)) :
    (2 : ℕ) • x = 0 := by
  show Additive.ofMul (Additive.toMul x ^ 2) = Additive.ofMul 1
  rw [selmer2_sq_eq_one]

theorem sunitQuot2_two_nsmul_eq_zero (S : Set (HeightOneSpectrum (𝓞 K3)))
    (x : Additive (S.unit K3 ⧸ (powMonoidHom 2 : S.unit K3 →* S.unit K3).range)) :
    (2 : ℕ) • x = 0 := by
  show Additive.ofMul (Additive.toMul x ^ 2) = Additive.ofMul 1
  rw [sunitQuot2_sq_eq_one]

/-- Clean `ZMod 2`-module structure on `Additive (K3⟮S, 2⟯)` (no `CommMonoid` diamond). -/
@[instance_reducible]
noncomputable def instZMod2Selmer2 (S : Set (HeightOneSpectrum (𝓞 K3))) :
    Module (ZMod 2) (Additive (K3⟮S, 2⟯)) :=
  zmod2ModuleOfTwoNsmul (selmer2_two_nsmul_eq_zero S)

/-- Clean `ZMod 2`-module structure on `Additive (S.unit K3 / (S.unit K3)²)` (no diamond). -/
@[instance_reducible]
noncomputable def instZMod2SUnitQuot2 (S : Set (HeightOneSpectrum (𝓞 K3))) :
    Module (ZMod 2) (Additive (S.unit K3 ⧸ (powMonoidHom 2 : S.unit K3 →* S.unit K3).range)) :=
  zmod2ModuleOfTwoNsmul (sunitQuot2_two_nsmul_eq_zero S)

section Selmer2RankBound

attribute [local instance] instZMod2Selmer2 instZMod2SUnitQuot2

/-- **Composition theorem (`t = 3`, `h_{K_3} = 1`, `GRH = 0`)**:
For any `S : Set (HeightOneSpectrum (𝓞 K3))` (specifically `S = {primes above 2, 3, 23}`),
given:
- the `Wall2SelmerSExactSeq.selmerSTwoEquivOfOddClassNumber` equivalence
  `selEquiv : (S.unit K3 / (S.unit K3)²) ≃* K3⟮S, 2⟯`,
- an `S`-unit mod-squares coordinate isomorphism
  `sunitCoords : Additive (S.unit K3 / (S.unit K3)²) ≃ₗ[ZMod 2] (Fin 8 → ZMod 2)`
  (representing the certified 8-generator `S`-unit ambient space from `t3_selmer_fast_v3.json`), and
- a `ZMod 2`-submodule `Sel2` of `Additive K3⟮S, 2⟯` satisfying the `t3_selmer_fast_v3.json`
  norm + local conditions (`t3LocalMatrix · coords x = 0`),
we get `Module.finrank (ZMod 2) Sel2 ≤ 1`! -/
theorem t3_dim_selmer2_le_one
    (S : Set (HeightOneSpectrum (𝓞 K3)))
    (selEquiv : (S.unit K3 ⧸ (powMonoidHom 2 : S.unit K3 →* S.unit K3).range) ≃* K3⟮S, 2⟯)
    (sunitCoords :
      Additive (S.unit K3 ⧸ (powMonoidHom 2 : S.unit K3 →* S.unit K3).range) ≃ₗ[ZMod 2] (Fin 8 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive (K3⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2,
      t3LocalMatrix.mulVec (sunitCoords (Additive.ofMul (selEquiv.symm (Additive.toMul x)))) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 1 := by
  let selAddEquiv : Additive (K3⟮S, 2⟯) ≃ₗ[ZMod 2]
      Additive (S.unit K3 ⧸ (powMonoidHom 2 : S.unit K3 →* S.unit K3).range) :=
    { toFun := fun x => Additive.ofMul (selEquiv.symm (Additive.toMul x))
      invFun := fun y => Additive.ofMul (selEquiv (Additive.toMul y))
      left_inv := fun x => by simp
      right_inv := fun y => by simp
      map_add' := fun x y => by
        show Additive.ofMul (selEquiv.symm (Additive.toMul x * Additive.toMul y)) = _
        rw [map_mul]; rfl
      map_smul' := fun a x => by
        dsimp only [RingHom.id_apply]
        change Additive.ofMul (selEquiv.symm (Additive.toMul x ^ a.val)) =
          Additive.ofMul (selEquiv.symm (Additive.toMul x) ^ a.val)
        rw [map_pow] }
  let coords : Additive (K3⟮S, 2⟯) ≃ₗ[ZMod 2] (Fin 8 → ZMod 2) := selAddEquiv.trans sunitCoords
  let Ksub : Submodule (ZMod 2) (Fin 8 → ZMod 2) := LinearMap.ker t3LocalMatrix.mulVecLin
  have hle : Sel2.map coords.toLinearMap ≤ Ksub := by
    rintro _ ⟨x, hx, rfl⟩
    exact hlocal x hx
  have hfin_map : Module.finrank (ZMod 2) (Sel2.map coords.toLinearMap) =
      Module.finrank (ZMod 2) Sel2 :=
    (Submodule.equivMapOfInjective coords.toLinearMap coords.injective Sel2).symm.finrank_eq
  calc Module.finrank (ZMod 2) Sel2
      = Module.finrank (ZMod 2) (Sel2.map coords.toLinearMap) := hfin_map.symm
    _ ≤ Module.finrank (ZMod 2) Ksub := Submodule.finrank_mono hle
    _ = 1 := t3_finrank_ker_eq_one

/-- `t = 3` (`GRH = 0`) specialization: given coordinates on `Additive K3⟮S, 2⟯`
satisfying `t3LocalMatrix · coords x = 0`, yields `finrank (ZMod 2) Sel2 ≤ 1`. -/
theorem t3_finrank_selmer2_le_one_of_classNumber_eq_one
    (S : Set (HeightOneSpectrum (𝓞 K3)))
    (coords : Additive (K3⟮S, 2⟯) ≃ₗ[ZMod 2] (Fin 8 → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive (K3⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2, t3LocalMatrix.mulVec (coords x) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ 1 := by
  let Ksub : Submodule (ZMod 2) (Fin 8 → ZMod 2) := LinearMap.ker t3LocalMatrix.mulVecLin
  have hle : Sel2.map coords.toLinearMap ≤ Ksub := by
    rintro _ ⟨x, hx, rfl⟩
    exact hlocal x hx
  have hfin_map : Module.finrank (ZMod 2) (Sel2.map coords.toLinearMap) =
      Module.finrank (ZMod 2) Sel2 :=
    (Submodule.equivMapOfInjective coords.toLinearMap coords.injective Sel2).symm.finrank_eq
  calc Module.finrank (ZMod 2) Sel2
      = Module.finrank (ZMod 2) (Sel2.map coords.toLinearMap) := hfin_map.symm
    _ ≤ Module.finrank (ZMod 2) Ksub := Submodule.finrank_mono hle
    _ = 1 := t3_finrank_ker_eq_one

end Selmer2RankBound

/-- Pure Mordell–Weil bridge: if `J ≃+ (Fin r → ℤ) × T` with `Finite T`, `r ≤ 1`,
and `D0 : J` is non-torsion, then `ℤ · D0` has finite index in `J`. -/
theorem finite_index_of_equiv_free_prod_finite
    {J T : Type*} [AddCommGroup J] [AddCommGroup T] [Finite T]
    {r : ℕ} (hr : r ≤ 1) (e : J ≃+ (Fin r → ℤ) × T)
    (D0 : J) (hnt : ∀ n : ℕ, n ≠ 0 → n • D0 ≠ 0) :
    ∀ x : J, ∃ (n : ℕ) (c : Fin 1 → ℤ),
      n ≠ 0 ∧ n • x = ∑ i, c i • (fun _ => D0) i := by
  have : Fintype T := Fintype.ofFinite T
  set m : ℕ := Fintype.card T
  have hm_pos : 0 < m := Fintype.card_pos_iff.mpr ⟨0⟩
  have hT_kill : ∀ t : T, m • t = 0 := fun t => by
    obtain ⟨k, hk⟩ := addOrderOf_dvd_card (x := t)
    change Fintype.card T • t = 0
    rw [hk, mul_comm, mul_nsmul', addOrderOf_nsmul_eq_zero, nsmul_zero]
  match r, hr with
  | 0, _ =>
    exfalso
    apply hnt m hm_pos.ne'
    apply e.injective
    rw [map_nsmul, map_zero]
    apply Prod.ext
    · ext i; exact Fin.elim0 i
    · exact hT_kill _
  | 1, _ =>
    have hd0_ne : (e D0).1 0 ≠ 0 := by
      intro hd0
      apply hnt m hm_pos.ne'
      apply e.injective
      rw [map_nsmul, map_zero]
      apply Prod.ext
      · ext i; fin_cases i; show m • (e D0).1 0 = 0; rw [hd0, nsmul_zero]
      · exact hT_kill _
    set d : ℤ := (e D0).1 0
    intro x
    refine ⟨d.natAbs * m, fun _ => (e x).1 0 * d.sign * (m : ℤ),
      Nat.mul_ne_zero (Int.natAbs_ne_zero.mpr hd0_ne) hm_pos.ne', ?_⟩
    apply e.injective
    simp only [Fin.sum_univ_one, map_nsmul, map_zsmul]
    apply Prod.ext
    · ext i; fin_cases i
      change ((d.natAbs * m : ℕ) : ℤ) * (e x).1 0 = ((e x).1 0 * d.sign * (m : ℤ)) * d
      have hds : d.sign * d = |d| := by
        rw [mul_comm, Int.mul_sign_self, Int.natCast_natAbs]
      push_cast
      linear_combination -(e x).1 0 * (m : ℤ) * hds
    · change (d.natAbs * m) • (e x).2 = ((e x).1 0 * d.sign * (m : ℤ)) • (e D0).2
      have hl : (d.natAbs * m) • (e x).2 = 0 := by
        rw [mul_nsmul, hT_kill]
      have hr' : ((e x).1 0 * d.sign * (m : ℤ)) • (e D0).2 = 0 := by
        rw [mul_zsmul, natCast_zsmul, hT_kill, smul_zero]
      rw [hl, hr']

/-! ### Section 6: Minimal irreducible AG interface `T3MinimalAGInterfaceP13` -/

/-- Truly minimal remaining Mathlib-missing algebraic-geometry obligations for
`t = 3`, `p = 13`, `GRH = 0`. Compared to `T3GlobalAGBridgeP13`, all 15 algebraic,
local-disk, uniformizer, unit, and binomial power-series fields are discharged
unconditionally above. -/
structure T3MinimalAGInterfaceP13 where
  /-- Rational Mordell–Weil group `J_3(ℚ)`. -/
  J : Type*
  [instAddCommGroup : AddCommGroup J]
  /-- Generator `D_0 = [(0, 16) - ∞] ∈ J_3(ℚ)`. -/
  D0 : J
  /-- Coleman logarithm `L = (∫ ω_0, ∫ ω_1) : J_3(ℚ) →+ ℚ_[13] × ℚ_[13]`. -/
  L : J →+ (ℚ_[13] × ℚ_[13])
  /-- `rank J_3(ℚ) = 1` + `D_0` non-torsion (bridged from `t3_dim_selmer2_le_one`
      and `finite_index_of_equiv_free_prod_finite`). -/
  finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 1 → ℤ),
    n ≠ 0 ∧ n • x = ∑ i, c i • (fun _ => D0) i
  /-- Exact `ℤ_[13]` annihilator coefficients congruent to `c0_13_approx, c1_13_approx` mod `13`. -/
  c₀ : ℤ_[13]
  c₁ : ℤ_[13]
  hc₀_congr : (13 : ℤ_[13]) ∣ c₀ - (c0_13_approx : ℤ_[13])
  hc₁_congr : (13 : ℤ_[13]) ∣ c₁ - (c1_13_approx : ℤ_[13])
  ann_D0 : (c₀ : ℚ_[13]) * (L D0).1 + (c₁ : ℚ_[13]) * (L D0).2 = 0
  /-- Abel–Jacobi map `(u, v) ↦ [(u, v) - ∞]`. -/
  ajAff : (u v : ℚ) → v ^ 2 = f3Q u → J
  /-- MW-sieve surviving-disk output at `p = 13`: every rational affine point lies in
      the residue disks above `u ≡ 0 (mod 13)` (automatically `(0, 3)` XOR `(0, 10)`
      by `disk_dichotomy_of_u_lt_one`). -/
  mw_sieve_surviving : ∀ (u v : ℚ), v ^ 2 = f3Q u → ‖(u : ℚ_[13])‖ < 1
  /-- Local Coleman-integral match on `(0, +16)` against the explicit binomial series
      `a_pos13, b_pos13` and uniformizer `w_pos13 u v h = u / 13`. -/
  local_match_pos : ∀ (u v : ℚ) (h : v ^ 2 = f3Q u),
    diskAff13 u v h = T3Disk13.zeroPos →
    (16 : ℚ_[13]) * ((c₀ : ℚ_[13]) * (L (ajAff u v h)).1 + (c₁ : ℚ_[13]) * (L (ajAff u v h)).2) =
      (c₀ : ℚ_[13]) * tinyIntegral a_pos13 (w_pos13 u v h)
        + (c₁ : ℚ_[13]) * tinyIntegral b_pos13 (w_pos13 u v h)
  /-- Local Coleman-integral match on `(0, -16)` against `a_neg13 = -a_pos13`, `b_neg13 = -b_pos13`. -/
  local_match_neg : ∀ (u v : ℚ) (h : v ^ 2 = f3Q u),
    diskAff13 u v h = T3Disk13.zeroNeg →
    (16 : ℚ_[13]) * ((c₀ : ℚ_[13]) * (L (ajAff u v h)).1 + (c₁ : ℚ_[13]) * (L (ajAff u v h)).2) =
      (c₀ : ℚ_[13]) * tinyIntegral a_neg13 (w_neg13 u v h)
        + (c₁ : ℚ_[13]) * tinyIntegral b_neg13 (w_neg13 u v h)

attribute [instance] T3MinimalAGInterfaceP13.instAddCommGroup

/-- Hyperelliptic involution constructor: `local_match_neg` follows automatically from
`local_match_pos` and `L (ajAff u (-v)) = - L (ajAff u v)`. -/
def T3MinimalAGInterfaceP13.ofInvolution
    (J : Type*) [AddCommGroup J] (D0 : J) (L : J →+ (ℚ_[13] × ℚ_[13]))
    (finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 1 → ℤ),
      n ≠ 0 ∧ n • x = ∑ i, c i • (fun _ => D0) i)
    (c₀ c₁ : ℤ_[13])
    (hc₀_congr : (13 : ℤ_[13]) ∣ c₀ - (c0_13_approx : ℤ_[13]))
    (hc₁_congr : (13 : ℤ_[13]) ∣ c₁ - (c1_13_approx : ℤ_[13]))
    (ann_D0 : (c₀ : ℚ_[13]) * (L D0).1 + (c₁ : ℚ_[13]) * (L D0).2 = 0)
    (ajAff : (u v : ℚ) → v ^ 2 = f3Q u → J)
    (mw_sieve_surviving : ∀ (u v : ℚ), v ^ 2 = f3Q u → ‖(u : ℚ_[13])‖ < 1)
    (involution_neg : ∀ (u v : ℚ) (h : v ^ 2 = f3Q u),
      L (ajAff u (-v) (by simpa using h)) = - L (ajAff u v h))
    (local_match_pos : ∀ (u v : ℚ) (h : v ^ 2 = f3Q u),
      diskAff13 u v h = T3Disk13.zeroPos →
      (16 : ℚ_[13]) * ((c₀ : ℚ_[13]) * (L (ajAff u v h)).1 + (c₁ : ℚ_[13]) * (L (ajAff u v h)).2) =
        (c₀ : ℚ_[13]) * tinyIntegral a_pos13 (w_pos13 u v h)
          + (c₁ : ℚ_[13]) * tinyIntegral b_pos13 (w_pos13 u v h)) :
    T3MinimalAGInterfaceP13 where
  J := J
  D0 := D0
  L := L
  finite_index := finite_index
  c₀ := c₀
  c₁ := c₁
  hc₀_congr := hc₀_congr
  hc₁_congr := hc₁_congr
  ann_D0 := ann_D0
  ajAff := ajAff
  mw_sieve_surviving := mw_sieve_surviving
  local_match_pos := local_match_pos
  local_match_neg := by
    intro u v h hd
    have hp5 : (5 : ℕ) ≤ 13 := by norm_num
    have hdpos := diskAff13_neg_v_of_zeroNeg h hd
    have hpos := local_match_pos u (-v) (by simpa using h) hdpos
    rw [involution_neg u v h] at hpos
    have hna : tinyIntegral a_neg13 (w_neg13 u v h) = -tinyIntegral a_pos13 (w_pos13 u (-v) (by simpa using h)) := by
      exact tinyIntegral_neg hp5 a_pos13 (w13 u)
    have hnb : tinyIntegral b_neg13 (w_neg13 u v h) = -tinyIntegral b_pos13 (w_pos13 u (-v) (by simpa using h)) := by
      exact tinyIntegral_neg hp5 b_pos13 (w13 u)
    rw [hna, hnb]
    simp only [Prod.fst_neg, Prod.snd_neg] at hpos
    linear_combination -hpos

/-- Direct construction of `T3GlobalAGBridgeP13` from `T3MinimalAGInterfaceP13`,
filling all 15 algebraic/local/analytic fields unconditionally. -/
noncomputable def T3MinimalAGInterfaceP13.toGlobalAGBridge
    (m : T3MinimalAGInterfaceP13) : T3GlobalAGBridgeP13 where
  J := m.J
  D0 := m.D0
  L := m.L
  finite_index := m.finite_index
  c₀ := m.c₀
  c₁ := m.c₁
  hc₀_unit := unit_c0_13_of_congr m.hc₀_congr
  ann_D0 := m.ann_D0
  ajAff := m.ajAff
  diskAff := diskAff13
  not_inf_of_affine := fun u v h => diskAff13_ne_inf_of_u_lt_one h (m.mw_sieve_surviving u v h)
  a_pos := a_pos13
  b_pos := b_pos13
  ha_pos_0 := ha_pos13_0
  hb_pos_0 := hb_pos13_0
  w_pos := w_pos13
  local_match_pos := m.local_match_pos
  u_eq_zero_of_w_pos_zero := u_eq_zero_of_w_pos13_zero
  a_neg := a_neg13
  b_neg := b_neg13
  ha_neg_0 := ha_neg13_0
  hb_neg_0 := hb_neg13_0
  w_neg := w_neg13
  local_match_neg := m.local_match_neg
  u_eq_zero_of_w_neg_zero := u_eq_zero_of_w_neg13_zero

/-- **End-to-end `C_3(ℚ) = {∞, (0, ±16)}`** from `T3MinimalAGInterfaceP13`. -/
theorem t3_p13_C3_affine_u_eq_zero_of_minimal_ag (m : T3MinimalAGInterfaceP13)
    (u v : ℚ) (h : v ^ 2 = f3Q u) : u = 0 :=
  t3_p13_C3_affine_u_eq_zero_of_global_ag m.toGlobalAGBridge u v h

/-- **End-to-end `t = 3` Goormaghtigh elimination** from `T3MinimalAGInterfaceP13`. -/
theorem t3_p13_no_pos_goormaghtigh_of_minimal_ag (m : T3MinimalAGInterfaceP13)
    {x y : ℕ} (hy : 0 < y) (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 6, y ^ i) : False :=
  no_t3_goormaghtigh_of_C3_affine (t3_p13_C3_affine_u_eq_zero_of_minimal_ag m) hy h

/-! ### Section 7: Axiom audit -/

#print axioms ortho_13_mod_p8
#print axioms hc0_13_witness_unit
#print axioms hc1_13_witness_unit
#print axioms unit_c0_13_of_congr
#print axioms unit_c1_13_of_congr
#print axioms norm_f3_sub_256_lt_one
#print axioms disk_dichotomy_of_u_lt_one
#print axioms diskAff13_ne_inf_of_u_lt_one
#print axioms diskAff13_known_pos
#print axioms diskAff13_known_neg
#print axioms diskAff13_neg_v_of_zeroNeg
#print axioms w13_spec
#print axioms u_eq_zero_of_w_pos13_zero
#print axioms u_eq_zero_of_w_neg13_zero
#print axioms four_mul_inv4_13
#print axioms binomHalfNeg_recurrence
#print axioms invSqrtSeries_diffeq
#print axioms one_add_X_mul_invSqrtSeries_sq
#print axioms f3Series13_eq
#print axioms f3Series13_mul_sPos13_sq
#print axioms f3Series13_mul_sNeg13_sq
#print axioms ha_pos13_0
#print axioms hb_pos13_0
#print axioms ha_neg13_0
#print axioms hb_neg13_0
#print axioms b_pos13_succ
#print axioms two_mul_a_pos13_one
#print axioms g6_irreducible_zmod5
#print axioms g6_irreducible_int
#print axioms g6_irreducible_rat
#print axioms t3_M_mul_B
#print axioms t3_L_mul_B
#print axioms t3_BL_add_PM
#print axioms t3_ker_eq_span_d0
#print axioms t3_finrank_ker_eq_one
#print axioms t3_dim_selmer2_le_one
#print axioms t3_finrank_selmer2_le_one_of_classNumber_eq_one
#print axioms finite_index_of_equiv_free_prod_finite
#print axioms T3MinimalAGInterfaceP13.ofInvolution
#print axioms T3MinimalAGInterfaceP13.toGlobalAGBridge
#print axioms t3_p13_C3_affine_u_eq_zero_of_global_ag
#print axioms t3_p13_C3_affine_u_eq_zero_of_minimal_ag
#print axioms t3_p13_no_pos_goormaghtigh_of_minimal_ag

end Wall2T3GlobalBridgeP13
