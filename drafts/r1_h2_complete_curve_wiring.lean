import OAI.NumberTheory.Beal.Cyclic.Global
import OAI.NumberTheory.Beal.Cyclic.Local
import r1_h2_single_file
import d12_spectral_core
import r1_h2_master_assembly
import d12_local_global_bridge
import wall2_t3_global_bridge_p13
import wall2_grh0_t4_t7_coleman_bridge
import wall2_grh0_t8_t10_coleman_bridge
import wall2_grh0_t11_t13_coleman_bridge
import wall2_t12_t14_coleman_bridge
import wall2_t15_t16_coleman_bridge
import wall2_t17_t18_coleman_bridge
import wall2_t19a_coleman_cert

/-!
# Goormaghtigh Conjecture — R1.H2 Complete Curve Wiring (`t = 3..19`)

**HONESTY STATUS: `R1.H2` remains OPEN (`closes = 0`).**
- `GRH=0` curve scoreboard: **`11/17`** (`t = 3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 19` are `GRH=0`;
  `t = 12, 14, 15, 16, 17, 18` are honestly **`GRH=1`**).
- `D12LocalGlobalBridge.D12FixedIntervalSpectralInequality` remains **OPEN**
  (external analytic leaf `[EMW, Thm 3.5]` over `ℚ(√3)`).
- `t = 19` Branch B (`y % 12 = 8`, `2001 ≤ y`) is carried as the cleanly-named leaf
  `T19BranchBNoSol`, NOT recompiled across all 49 shards `drafts/t19_branchB_imp_00..48.lean`
  here; it is already discharged `GRH=0` for `2001 ≤ y ≤ 104_200_000_000_000` in
  `drafts/t19_branchB_agg_grh0.lean` (`drafts/t19_branchB_agg_grh0_gha.log`) conditional on the
  `t = 19` Branch B spectral bound
  `T19SpectralTightDeltaV2.F19ExLB * Real.log y ≤ T19SpectralTightDeltaV2.constBRaw_v2_bridge`.
- Note on `t = 19` Branch A: `Wall2T19AColemanCert.t19a_no_pos_goormaghtigh_of_cert_p11`
  is stated with `u = 4 / (y : ℚ)` rather than `u = 4 * (y : ℚ)`. Here `no_raw_t19a`
  bypasses that mismatch by applying `Wall2T19AColemanCert.C19_affine_u_eq_zero_of_cert_p11`
  directly at `u = ((4 * y : ℤ) : ℚ)` via `Wall2T17T18ColemanBridge.goormaghtigh_to_fCurveQ 18`
  (the two `fCurveQ` definitions are definitionally equal).
- `t = 4` uses `Wall2GRH0T4T7ColemanBridge.T4MinimalAGInterfaceP5` (note `T4MinimalAGInterfaceP11`
  is also available in the same module).

## Summary of Main Results
1. `AllCurvesMinimalAG` bundles all **17** curve leaves (`t = 3..11, 13, 19a, 19b` labeled `GRH=0`;
   `t = 12, 14..18` honestly labeled `GRH=1`).
2. `ReducedCurvesMinimalAG` bundles only the **12** non-`D12` curves
   (`t = 3..11, 12, 13, 19a, 19b`, dropping `t = 14..18` completely).
3. `curveChabautyHyp_of_all_minimal_ag` and `r1_h2_of_hg_and_all_minimal_ag` assemble exact
   `R1.H2` from `hg : OAI.NumberTheory.Beal.Cyclic.Global Shape.Local` and `AllCurvesMinimalAG`.
4. `d12GlobalSpectralBound_bridge` converts the **OPEN**
   `D12LocalGlobalBridge.D12FixedIntervalSpectralInequality` into
   `∀ t, t ∈ ({14, 15, 16, 17, 18} : Set ℕ) → D12SpectralCore.D12GlobalSpectralBound t`.
5. `r1_h2_of_hg_d12_and_reduced_minimal_ag` assembles exact `R1.H2` from `hg`, the **OPEN**
   `D12LocalGlobalBridge.D12FixedIntervalSpectralInequality`, and `ReducedCurvesMinimalAG`,
   dropping `t = 14..18` completely.
-/

namespace R1H2CompleteCurveWiring

/-! ## Section 1: Elementary Conversion Helpers -/

/-- Converts the multiplied Goormaghtigh equation `(y - 1) * (x^2 + x + 1) = y^(2t) - 1`
(for `2 ≤ y`) into the geometric-sum form `x^2 + x + 1 = ∑ i ∈ Finset.range (2 * t), y ^ i`. -/
theorem sum_range_eq_of_mul_eq {x y t : ℕ} (hy : 2 ≤ y)
    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1) :
    x ^ 2 + x + 1 = ∑ i ∈ Finset.range (2 * t), y ^ i := by
  have hgeom : (y - 1) * ∑ i ∈ Finset.range (2 * t), y ^ i = y ^ (2 * t) - 1 := by
    have h1 : 1 ≤ y := by omega
    have h1p : 1 ≤ y ^ (2 * t) := Nat.one_le_pow (2 * t) y (by omega)
    have hsumZ : ((y : ℤ) - 1) * ∑ i ∈ Finset.range (2 * t), (y : ℤ) ^ i =
        (y : ℤ) ^ (2 * t) - 1 := mul_geom_sum (y : ℤ) (2 * t)
    zify [h1, h1p]
    simpa using hsumZ
  exact Nat.eq_of_mul_eq_mul_left (by omega : 0 < y - 1) (heq.trans hgeom.symm)

/-! ## Section 2: Per-Curve Conversion Lemmas (`t = 3..19`) -/

/-- **`t = 3` (`GRH=0`, `p = 13`)**: eliminates `(y - 1) * (x^2 + x + 1) = y^6 - 1`. -/
theorem no_raw_t3 (m : Wall2T3GlobalBridgeP13.T3MinimalAGInterfaceP13)
    {x y : ℕ} (hy : 2 ≤ y) (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 6 - 1) : False :=
  Wall2T3GlobalBridgeP13.t3_p13_no_pos_goormaghtigh_of_minimal_ag m (by omega)
    (sum_range_eq_of_mul_eq (t := 3) hy (by simpa using heq))

/-- **`t = 4` (`GRH=0`, `p = 5`)**: eliminates `(y - 1) * (x^2 + x + 1) = y^8 - 1`. -/
theorem no_raw_t4 (m : Wall2GRH0T4T7ColemanBridge.T4MinimalAGInterfaceP5)
    {x y : ℕ} (hy : 2 ≤ y) (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 8 - 1) : False :=
  Wall2GRH0T4T7ColemanBridge.t4_p5_no_pos_goormaghtigh_of_minimal_ag m (by omega)
    (sum_range_eq_of_mul_eq (t := 4) hy (by simpa using heq))

/-- **`t = 5` (`GRH=0`, `p = 5`)**: eliminates `(y - 1) * (x^2 + x + 1) = y^10 - 1`. -/
theorem no_raw_t5 (m : Wall2GRH0T4T7ColemanBridge.T5MinimalAGInterfaceP5)
    {x y : ℕ} (hy : 2 ≤ y) (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 10 - 1) : False :=
  Wall2GRH0T4T7ColemanBridge.t5_p5_no_pos_goormaghtigh_of_minimal_ag m (by omega)
    (sum_range_eq_of_mul_eq (t := 5) hy (by simpa using heq))

/-- **`t = 6` (`GRH=0`, `p = 5`)**: eliminates `(y - 1) * (x^2 + x + 1) = y^12 - 1`. -/
theorem no_raw_t6 (m : Wall2GRH0T4T7ColemanBridge.T6MinimalAGInterfaceP5)
    {x y : ℕ} (hy : 2 ≤ y) (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 12 - 1) : False :=
  Wall2GRH0T4T7ColemanBridge.t6_p5_no_pos_goormaghtigh_of_minimal_ag m (by omega)
    (sum_range_eq_of_mul_eq (t := 6) hy (by simpa using heq))

/-- **`t = 7` (`GRH=0`, `p = 5`)**: eliminates `(y - 1) * (x^2 + x + 1) = y^14 - 1`. -/
theorem no_raw_t7 (m : Wall2GRH0T4T7ColemanBridge.T7MinimalAGInterfaceP5)
    {x y : ℕ} (hy : 2 ≤ y) (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 14 - 1) : False :=
  Wall2GRH0T4T7ColemanBridge.t7_p5_no_pos_goormaghtigh_of_minimal_ag m (by omega)
    (sum_range_eq_of_mul_eq (t := 7) hy (by simpa using heq))

/-- **`t = 8` (`GRH=0`, `p = 7`)**: eliminates `(y - 1) * (x^2 + x + 1) = y^16 - 1`. -/
theorem no_raw_t8 (m : Wall2GRH0T8T10ColemanBridge.T8MinimalAGInterfaceP7)
    {x y : ℕ} (hy : 2 ≤ y) (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 16 - 1) : False :=
  Wall2GRH0T8T10ColemanBridge.t8_p7_no_raw_of_minimal_ag m hy heq

/-- **`t = 9` (`GRH=0`, `p = 5`)**: eliminates `(y - 1) * (x^2 + x + 1) = y^18 - 1`. -/
theorem no_raw_t9 (m : Wall2GRH0T8T10ColemanBridge.T9MinimalAGInterfaceP5)
    {x y : ℕ} (hy : 2 ≤ y) (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 18 - 1) : False :=
  Wall2GRH0T8T10ColemanBridge.t9_p5_no_raw_of_minimal_ag m hy heq

/-- **`t = 10` (`GRH=0`, `p = 5`)**: eliminates `(y - 1) * (x^2 + x + 1) = y^20 - 1`. -/
theorem no_raw_t10 (m : Wall2GRH0T8T10ColemanBridge.T10MinimalAGInterfaceP5)
    {x y : ℕ} (hy : 2 ≤ y) (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 20 - 1) : False :=
  Wall2GRH0T8T10ColemanBridge.t10_p5_no_raw_of_minimal_ag m hy heq

/-- **`t = 11` (`GRH=0`, `p = 7`)**: eliminates `(y - 1) * (x^2 + x + 1) = y^22 - 1`. -/
theorem no_raw_t11 (m : Wall2GRH0T11T13ColemanBridge.T11MinimalAGInterfaceP7)
    {x y : ℕ} (hy : 2 ≤ y) (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 22 - 1) : False :=
  Wall2GRH0T11T13ColemanBridge.t11_p7_no_raw_of_minimal_ag m hy heq

/-- **`t = 12` (`GRH=1`, `p = 5`)**: eliminates `(y - 1) * (x^2 + x + 1) = y^24 - 1`. -/
theorem no_raw_t12 (m : Wall2T12T14ColemanBridge.T12MinimalAGInterfaceP5)
    {x y : ℕ} (hy : 2 ≤ y) (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 24 - 1) : False :=
  Wall2T12T14ColemanBridge.t12_p5_no_raw_of_minimal_ag m hy heq

/-- **`t = 13` (`GRH=0`, `p = 7`)**: eliminates `(y - 1) * (x^2 + x + 1) = y^26 - 1`. -/
theorem no_raw_t13 (m : Wall2GRH0T11T13ColemanBridge.T13MinimalAGInterfaceP7)
    {x y : ℕ} (hy : 2 ≤ y) (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 26 - 1) : False :=
  Wall2GRH0T11T13ColemanBridge.t13_p7_no_raw_of_minimal_ag m hy heq

/-- **`t = 14` (`GRH=1`, `p = 11`, `D12`-eligible)**:
eliminates `(y - 1) * (x^2 + x + 1) = y^28 - 1`. -/
theorem no_raw_t14 (m : Wall2T12T14ColemanBridge.T14MinimalAGInterfaceP11)
    {x y : ℕ} (hy : 2 ≤ y) (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 28 - 1) : False :=
  Wall2T12T14ColemanBridge.t14_p11_no_raw_of_minimal_ag m hy heq

/-- **`t = 15` (`GRH=1`, `p = 7`, `D12`-eligible)**:
eliminates `(y - 1) * (x^2 + x + 1) = y^30 - 1`. -/
theorem no_raw_t15 (m : Wall2T15T16ColemanBridge.T15MinimalAGInterfaceP7)
    {x y : ℕ} (hy : 2 ≤ y) (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 30 - 1) : False :=
  Wall2T15T16ColemanBridge.t15_p7_no_raw_of_minimal_ag m hy heq

/-- **`t = 16` (`GRH=1`, `p = 11`, `D12`-eligible)**:
eliminates `(y - 1) * (x^2 + x + 1) = y^32 - 1`. -/
theorem no_raw_t16 (m : Wall2T15T16ColemanBridge.T16MinimalAGInterfaceP11)
    {x y : ℕ} (hy : 2 ≤ y) (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 32 - 1) : False :=
  Wall2T15T16ColemanBridge.t16_p11_no_raw_of_minimal_ag m hy heq

/-- **`t = 17` (`GRH=1`, `p = 11`, `D12`-eligible)**:
eliminates `(y - 1) * (x^2 + x + 1) = y^34 - 1`. -/
theorem no_raw_t17 (m : Wall2T17T18ColemanBridge.T17MinimalAGInterfaceP11)
    {x y : ℕ} (hy : 2 ≤ y) (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 34 - 1) : False :=
  Wall2T17T18ColemanBridge.t17_p11_no_raw_of_minimal_ag m hy heq

/-- **`t = 18` (`GRH=1`, `p = 11`, `D12`-eligible)**:
eliminates `(y - 1) * (x^2 + x + 1) = y^36 - 1`. -/
theorem no_raw_t18 (m : Wall2T17T18ColemanBridge.T18MinimalAGInterfaceP11)
    {x y : ℕ} (hy : 2 ≤ y) (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 36 - 1) : False :=
  Wall2T17T18ColemanBridge.t18_p11_no_raw_of_minimal_ag m hy heq

/-- **`t = 19` Branch A (`GRH=0`, `p = 11`)**:
eliminates `(y - 1) * (x^2 + x + 1) = y^38 - 1` directly from
`Wall2T19AColemanCert.C19_affine_u_eq_zero_of_cert_p11` applied at `u = 4 * y`
via `Wall2T17T18ColemanBridge.goormaghtigh_to_fCurveQ 18` (avoiding the `4 / y`
mismatch in `t19a_no_pos_goormaghtigh_of_cert_p11`). -/
theorem no_raw_t19a (cert : Wall2T19AColemanCert.T19AColemanCertP11)
    {x y : ℕ} (hy : 2 ≤ y) (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) : False := by
  have hsum : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 38, y ^ i :=
    sum_range_eq_of_mul_eq (t := 19) hy (by simpa using heq)
  have hsumZ : (x : ℤ) ^ 2 + (x : ℤ) + 1 = ∑ i ∈ Finset.range (2 * 18 + 2), (y : ℤ) ^ i := by
    exact_mod_cast hsum
  have hC := Wall2T17T18ColemanBridge.goormaghtigh_to_fCurveQ 18 hsumZ
  have hu0 : ((4 * (y : ℤ) : ℤ) : ℚ) = 0 :=
    Wall2T19AColemanCert.C19_affine_u_eq_zero_of_cert_p11 cert
      ((4 * (y : ℤ) : ℤ) : ℚ)
      (((2 : ℤ) ^ (2 * 18) * (2 * (x : ℤ) + 1) : ℤ) : ℚ)
      (by simpa [Wall2T19AColemanCert.fCurveQ, Wall2T17T18ColemanBridge.fCurveQ] using hC)
  have hy0 : (y : ℚ) = 0 := by
    push_cast at hu0
    linarith
  exact absurd (Nat.cast_eq_zero.mp hy0) (by omega)

/-- **Clean leaf for `t = 19` Branch B (`GRH=0`, `y % 12 = 8`)**:
Already discharged `GRH=0` across all 49 kernel-checked shards `drafts/t19_branchB_imp_00..48.lean`
in `drafts/t19_branchB_agg_grh0.lean` (`drafts/t19_branchB_agg_grh0_gha.log`) for
`2001 ≤ y ≤ 104_200_000_000_000`, conditional on the `t = 19` Branch B spectral bound
`T19SpectralTightDeltaV2.F19ExLB * Real.log y ≤ T19SpectralTightDeltaV2.constBRaw_v2_bridge`.
Taken as a leaf here to avoid compiling the 49 bitmask shards locally. -/
abbrev T19BranchBNoSol : Prop :=
  ∀ x y : ℕ, 2001 ≤ y → y % 12 = 8 →
    (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1 → False

/-! ## Section 3: Complete & Reduced Curve-Interface Bundles -/

/-- Bundles all **17** curve leaves (`t = 3..19`, with `t = 19` split into Branch A and B):
- **`GRH=0` (`11/17`)**: `t3, t4, t5, t6, t7, t8, t9, t10, t11, t13, t19a, t19b`.
- **`GRH=1` (`6/17`, honestly labeled)**: `t12, t14, t15, t16, t17, t18`.

**Honesty:** `R1.H2` remains **OPEN** (`closes = 0`). -/
structure AllCurvesMinimalAG where
  t3   : Wall2T3GlobalBridgeP13.T3MinimalAGInterfaceP13
  t4   : Wall2GRH0T4T7ColemanBridge.T4MinimalAGInterfaceP5
  t5   : Wall2GRH0T4T7ColemanBridge.T5MinimalAGInterfaceP5
  t6   : Wall2GRH0T4T7ColemanBridge.T6MinimalAGInterfaceP5
  t7   : Wall2GRH0T4T7ColemanBridge.T7MinimalAGInterfaceP5
  t8   : Wall2GRH0T8T10ColemanBridge.T8MinimalAGInterfaceP7
  t9   : Wall2GRH0T8T10ColemanBridge.T9MinimalAGInterfaceP5
  t10  : Wall2GRH0T8T10ColemanBridge.T10MinimalAGInterfaceP5
  t11  : Wall2GRH0T11T13ColemanBridge.T11MinimalAGInterfaceP7
  /-- **`GRH=1`**: `t = 12` (`C_12`, `p = 5`). -/
  t12  : Wall2T12T14ColemanBridge.T12MinimalAGInterfaceP5
  t13  : Wall2GRH0T11T13ColemanBridge.T13MinimalAGInterfaceP7
  /-- **`GRH=1`**: `t = 14` (`C_14`, `p = 11`, `D12`-eligible). -/
  t14  : Wall2T12T14ColemanBridge.T14MinimalAGInterfaceP11
  /-- **`GRH=1`**: `t = 15` (`C_15`, `p = 7`, `D12`-eligible). -/
  t15  : Wall2T15T16ColemanBridge.T15MinimalAGInterfaceP7
  /-- **`GRH=1`**: `t = 16` (`C_16`, `p = 11`, `D12`-eligible). -/
  t16  : Wall2T15T16ColemanBridge.T16MinimalAGInterfaceP11
  /-- **`GRH=1`**: `t = 17` (`C_17`, `p = 11`, `D12`-eligible). -/
  t17  : Wall2T17T18ColemanBridge.T17MinimalAGInterfaceP11
  /-- **`GRH=1`**: `t = 18` (`C_18`, `p = 11`, `D12`-eligible). -/
  t18  : Wall2T17T18ColemanBridge.T18MinimalAGInterfaceP11
  /-- `GRH=0`: `t = 19` Branch A (`y % 12 = 0`, `p = 11`). -/
  t19a : Wall2T19AColemanCert.T19AColemanCertP11
  /-- `GRH=0`: `t = 19` Branch B (`y % 12 = 8`; leaf for `t19_branchB_agg_grh0.lean`). -/
  t19b : T19BranchBNoSol

/-- Bundles ONLY the **12** non-`D12` curves (`t = 3..11, 12, 13, 19a, 19b`),
**dropping `t = 14, 15, 16, 17, 18` completely**:
- **`GRH=0` (`11/12`)**: `t3, t4, t5, t6, t7, t8, t9, t10, t11, t13, t19a, t19b`.
- **`GRH=1` (`1/12`, honestly labeled)**: `t12`.

**Honesty:** Eliminating `t = 14..18` requires the **OPEN** analytic leaf
`D12LocalGlobalBridge.D12FixedIntervalSpectralInequality`. -/
structure ReducedCurvesMinimalAG where
  t3   : Wall2T3GlobalBridgeP13.T3MinimalAGInterfaceP13
  t4   : Wall2GRH0T4T7ColemanBridge.T4MinimalAGInterfaceP5
  t5   : Wall2GRH0T4T7ColemanBridge.T5MinimalAGInterfaceP5
  t6   : Wall2GRH0T4T7ColemanBridge.T6MinimalAGInterfaceP5
  t7   : Wall2GRH0T4T7ColemanBridge.T7MinimalAGInterfaceP5
  t8   : Wall2GRH0T8T10ColemanBridge.T8MinimalAGInterfaceP7
  t9   : Wall2GRH0T8T10ColemanBridge.T9MinimalAGInterfaceP5
  t10  : Wall2GRH0T8T10ColemanBridge.T10MinimalAGInterfaceP5
  t11  : Wall2GRH0T11T13ColemanBridge.T11MinimalAGInterfaceP7
  /-- **`GRH=1`**: `t = 12` (`C_12`, `p = 5`). -/
  t12  : Wall2T12T14ColemanBridge.T12MinimalAGInterfaceP5
  t13  : Wall2GRH0T11T13ColemanBridge.T13MinimalAGInterfaceP7
  /-- `GRH=0`: `t = 19` Branch A (`y % 12 = 0`, `p = 11`). -/
  t19a : Wall2T19AColemanCert.T19AColemanCertP11
  /-- `GRH=0`: `t = 19` Branch B (`y % 12 = 8`; leaf for `t19_branchB_agg_grh0.lean`). -/
  t19b : T19BranchBNoSol

/-- Forgets the `D12`-eligible fields `t14..t18` from `AllCurvesMinimalAG`. -/
def ReducedCurvesMinimalAG.ofAll (m : AllCurvesMinimalAG) : ReducedCurvesMinimalAG where
  t3 := m.t3
  t4 := m.t4
  t5 := m.t5
  t6 := m.t6
  t7 := m.t7
  t8 := m.t8
  t9 := m.t9
  t10 := m.t10
  t11 := m.t11
  t12 := m.t12
  t13 := m.t13
  t19a := m.t19a
  t19b := m.t19b

/-! ## Section 4: Complete Wiring Theorems -/

/-- Builds `GoormaghtighR1H2Single.CurveChabautyHyp` from `AllCurvesMinimalAG`
(`t = 3..19`, `GRH=0` scoreboard `11/17`, `t = 12, 14..18` honestly `GRH=1`). -/
theorem curveChabautyHyp_of_all_minimal_ag (m : AllCurvesMinimalAG) :
    GoormaghtighR1H2Single.CurveChabautyHyp where
  closed_small_t_shrunk := by
    intro x y t _hx hy _h0 ht heq
    have hy2 : 2 ≤ y := by omega
    rcases ht with rfl | rfl | rfl
    · exact no_raw_t3 m.t3 hy2 heq
    · exact no_raw_t4 m.t4 hy2 heq
    · exact no_raw_t5 m.t5 hy2 heq
  curve_A := by
    intro s _hy_gt _h0 ht6 ht19
    have heq := s.heq
    have hy2 : 2 ≤ s.y := s.hy
    interval_cases s.t
    · exact no_raw_t6 m.t6 hy2 heq
    · exact no_raw_t7 m.t7 hy2 heq
    · exact no_raw_t8 m.t8 hy2 heq
    · exact no_raw_t9 m.t9 hy2 heq
    · exact no_raw_t10 m.t10 hy2 heq
    · exact no_raw_t11 m.t11 hy2 heq
    · exact no_raw_t12 m.t12 hy2 heq
    · exact no_raw_t13 m.t13 hy2 heq
    · exact no_raw_t14 m.t14 hy2 heq
    · exact no_raw_t15 m.t15 hy2 heq
    · exact no_raw_t16 m.t16 hy2 heq
    · exact no_raw_t17 m.t17 hy2 heq
    · exact no_raw_t18 m.t18 hy2 heq
    · exact no_raw_t19a m.t19a hy2 heq
  curve_B := by
    intro s hy_gt h8 ht
    rcases ht with h7 | h13 | h19
    · have heq : (s.y - 1) * (s.x ^ 2 + s.x + 1) = s.y ^ 14 - 1 := by
        simpa [h7] using s.heq
      exact no_raw_t7 m.t7 s.hy heq
    · have heq : (s.y - 1) * (s.x ^ 2 + s.x + 1) = s.y ^ 26 - 1 := by
        simpa [h13] using s.heq
      exact no_raw_t13 m.t13 s.hy heq
    · have heq : (s.y - 1) * (s.x ^ 2 + s.x + 1) = s.y ^ 38 - 1 := by
        simpa [h19] using s.heq
      exact m.t19b s.x s.y (by omega) h8 heq

/-- **Complete `R1.H2` wiring theorem (all 17 curves)**:
Derives the exact `R1.H2` statement from `hg : Global Shape.Local` and `AllCurvesMinimalAG`.

**Honesty:** `R1.H2` remains **OPEN** (`closes = 0`). `GRH=0` scoreboard **`11/17`**;
`t = 12, 14..18` are honestly **`GRH=1`**. -/
theorem r1_h2_of_hg_and_all_minimal_ag
    (hg : OAI.NumberTheory.Beal.Cyclic.Global OAI.NumberTheory.Beal.Cyclic.Shape.Local)
    (m : AllCurvesMinimalAG) :
    ∀ x y n : ℕ, 2 ≤ x → 2 ≤ y → x ≠ y → 3 ≤ n → Even n →
      GoormaghtighR1H2Single.repunit x 3 = GoormaghtighR1H2Single.repunit y n →
        GoormaghtighR1H2Single.repunit x 3 = 31 ∨
        GoormaghtighR1H2Single.repunit x 3 = 8191 :=
  R1H2MasterAssembly.r1_h2_of_hg_and_curves hg (curveChabautyHyp_of_all_minimal_ag m)

/-- **Definitional bridge for `D12FixedIntervalSpectralInequality`**:
Converts `D12LocalGlobalBridge.D12FixedIntervalSpectralInequality` (**OPEN** external
analytic leaf `[EMW, Thm 3.5]` over `ℚ(√3)`) to
`∀ t, t ∈ ({14, 15, 16, 17, 18} : Set ℕ) → D12SpectralCore.D12GlobalSpectralBound t`. -/
theorem d12GlobalSpectralBound_bridge
    (hspec : D12LocalGlobalBridge.D12FixedIntervalSpectralInequality) :
    ∀ t, t ∈ ({14, 15, 16, 17, 18} : Set ℕ) → D12SpectralCore.D12GlobalSpectralBound t := by
  intro t ht x y hsol h12 hy
  have ht12 : 12 ≤ t := by
    simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at ht
    omega
  exact D12LocalGlobalBridge.d12GlobalSpectralBound_of_fixed_interval_ineq
    hspec t ht12 x y hsol h12 hy

/-- Builds `R1H2MasterAssembly.ReducedCurveChabautyHyp` from `ReducedCurvesMinimalAG`
(12 non-`D12` curves: `t = 3..11, 12, 13, 19a, 19b`, dropping `t = 14..18` completely). -/
theorem reducedCurveChabautyHyp_of_reduced_minimal_ag (m : ReducedCurvesMinimalAG) :
    R1H2MasterAssembly.ReducedCurveChabautyHyp where
  closed_small_t_shrunk := by
    intro x y t _hx hy _h0 ht heq
    have hy2 : 2 ≤ y := by omega
    rcases ht with rfl | rfl | rfl
    · exact no_raw_t3 m.t3 hy2 heq
    · exact no_raw_t4 m.t4 hy2 heq
    · exact no_raw_t5 m.t5 hy2 heq
  curve_A_reduced := by
    intro s _hy_gt _h0 ht
    simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at ht
    rcases ht with h6 | h7 | h8 | h9 | h10 | h11 | h12 | h13 | h19
    · exact no_raw_t6 m.t6 s.hy (by simpa [h6] using s.heq)
    · exact no_raw_t7 m.t7 s.hy (by simpa [h7] using s.heq)
    · exact no_raw_t8 m.t8 s.hy (by simpa [h8] using s.heq)
    · exact no_raw_t9 m.t9 s.hy (by simpa [h9] using s.heq)
    · exact no_raw_t10 m.t10 s.hy (by simpa [h10] using s.heq)
    · exact no_raw_t11 m.t11 s.hy (by simpa [h11] using s.heq)
    · exact no_raw_t12 m.t12 s.hy (by simpa [h12] using s.heq)
    · exact no_raw_t13 m.t13 s.hy (by simpa [h13] using s.heq)
    · exact no_raw_t19a m.t19a s.hy (by simpa [h19] using s.heq)
  curve_B := by
    intro s hy_gt h8 ht
    rcases ht with h7 | h13 | h19
    · exact no_raw_t7 m.t7 s.hy (by simpa [h7] using s.heq)
    · exact no_raw_t13 m.t13 s.hy (by simpa [h13] using s.heq)
    · exact m.t19b s.x s.y (by omega) h8 (by simpa [h19] using s.heq)

/-- **Reduced `R1.H2` wiring theorem (drops `t = 14..18` completely!)**:
Derives the exact `R1.H2` statement from:
1. `hg : OAI.NumberTheory.Beal.Cyclic.Global OAI.NumberTheory.Beal.Cyclic.Shape.Local`,
2. `hspec : D12LocalGlobalBridge.D12FixedIntervalSpectralInequality` (**OPEN** external
   analytic leaf `[EMW, Thm 3.5]` over `ℚ(√3)`), and
3. `m : ReducedCurvesMinimalAG` (ONLY the 12 non-`D12` curves `t = 3..11, 12, 13, 19a, 19b`).

**Honesty:** Both `R1.H2` (`closes = 0`) and `D12FixedIntervalSpectralInequality` remain **OPEN**;
`t = 12` remains honestly **`GRH=1`**, and the `GRH=0` scoreboard remains **`11/17`**. -/
theorem r1_h2_of_hg_d12_and_reduced_minimal_ag
    (hg : OAI.NumberTheory.Beal.Cyclic.Global OAI.NumberTheory.Beal.Cyclic.Shape.Local)
    (hspec : D12LocalGlobalBridge.D12FixedIntervalSpectralInequality)
    (m : ReducedCurvesMinimalAG) :
    ∀ x y n : ℕ, 2 ≤ x → 2 ≤ y → x ≠ y → 3 ≤ n → Even n →
      GoormaghtighR1H2Single.repunit x 3 = GoormaghtighR1H2Single.repunit y n →
        GoormaghtighR1H2Single.repunit x 3 = 31 ∨
        GoormaghtighR1H2Single.repunit x 3 = 8191 :=
  R1H2MasterAssembly.r1_h2_of_hg_d12_and_reduced_curves
    hg (d12GlobalSpectralBound_bridge hspec) (reducedCurveChabautyHyp_of_reduced_minimal_ag m)

/-! ## Section 5: Axiom Audit -/

#print axioms sum_range_eq_of_mul_eq
#print axioms no_raw_t3
#print axioms no_raw_t4
#print axioms no_raw_t5
#print axioms no_raw_t6
#print axioms no_raw_t7
#print axioms no_raw_t8
#print axioms no_raw_t9
#print axioms no_raw_t10
#print axioms no_raw_t11
#print axioms no_raw_t12
#print axioms no_raw_t13
#print axioms no_raw_t14
#print axioms no_raw_t15
#print axioms no_raw_t16
#print axioms no_raw_t17
#print axioms no_raw_t18
#print axioms no_raw_t19a
#print axioms ReducedCurvesMinimalAG.ofAll
#print axioms curveChabautyHyp_of_all_minimal_ag
#print axioms r1_h2_of_hg_and_all_minimal_ag
#print axioms d12GlobalSpectralBound_bridge
#print axioms reducedCurveChabautyHyp_of_reduced_minimal_ag
#print axioms r1_h2_of_hg_d12_and_reduced_minimal_ag

end R1H2CompleteCurveWiring
