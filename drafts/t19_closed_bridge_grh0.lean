import h2_spectral_bridge_full
import drafts.t19_spectral_tight_delta_v2
import drafts.t19_branchA_agg_grh0
import drafts.t19_branchB_agg_grh0

/-!
# End-to-End `t = 19` Elimination Glue (`GRH=0`, Zero Edits to Pinned Files)

Connects:
- `h2_spectral_bridge_full.lean` (`GoormaghtighH2Spectral.spectral_ineq_of_primeSum_lower`,
  `adapter_inputs_of_sol`, `gain`, `primeSum_gain_ge_of_active`, `BridgeInputs`,
  `solOfRaw`, `closed_small_assembly_of_rawSol`, `no_rawSol`, `conclusion_of_no_rawSol`),
- `drafts/t19_spectral_tight_delta_v2.lean` (`scoreExact_p_ge5_ge_t19`,
  `scoreExact_p2_ge_t19`, `scoreExact_p3_ge_t19`, `hlower_shift_branch{A,B}_v2`,
  `y_le_branch{A,B}_v2_of_shifted_spectral`),
- `drafts/t19_branchA_agg_grh0.lean` (`T19BranchAAggGRH0.t19_branchA_no_sol`),
- `drafts/t19_branchB_agg_grh0.lean` (`T19BranchBAggGRH0.t19_branchB_no_sol`).

Main outputs:
- `sum_gain_y_ge_t19`: exact non-linearized `√(c² - 1)` Active prime-sum lower bound at `s.t = 19`.
- `y_le_210B_of_t_eq_19_branchA` / `y_le_211B_of_t_eq_19_branchA` (`s.y ≤ 210_000_000_000`,
  corollary `s.y ≤ 211_000_000_000`).
- `y_le_104T_of_t_eq_19_branchB` / `y_le_104_2T_of_t_eq_19_branchB` (`s.y ≤ 104_000_000_000_000`,
  corollary `s.y ≤ 104_200_000_000_000`).
- `no_t19_branchA`, `no_t19_branchB` (on `Sol`) and `no_t19_branchA_of_rawSol`,
  `no_t19_branchB_of_rawSol` (on `RawSol`, given `hg : Global Shape.Local`).
- `structure BridgeInputsNoT19`: identical to `GoormaghtighH2Spectral.BridgeInputs`, except
  `curve_A` is shrunk to `6 ≤ s.t ≤ 18` and `curve_B` is shrunk to `s.t = 7 ∨ s.t = 13`.
- `BridgeInputsNoT19.toBridgeInputs : BridgeInputsNoT19 → BridgeInputs`
- `no_rawSol_of_bridgeInputsNoT19` and `conclusion_of_bridgeInputsNoT19`.

Note: This file does NOT import the 798-module spectral closure directly (`hg` stays a field
of `BridgeInputsNoT19`), so it checks under either `oai=true` or `oai_full=true` on GHA
`heavy-slot.yml`. Downstream composition with `Lane132Assembly.hg_of_spectral`
(`drafts/composed3_assembly.lean` / `drafts/composed3_r1_h2.lean`) immediately discharges
`t = 19` from both `curve_A` and `curve_B` with zero edits to any pinned file.
-/

namespace T19ClosedBridgeGRH0

open GoormaghtighH2Spectral
open OAI.NumberTheory.Beal
open OAI.NumberTheory.Beal.Cyclic

noncomputable section

/-! ### 1. Definitional/arithmetic bridges to `T19SpectralTightDeltaV2` -/

private theorem slopeLB_eq_bridge :
    slopeLB = T19SpectralTightDeltaV2.slopeLB_bridge := rfl

private theorem radLossUB_eq_bridge :
    radLossUB = T19SpectralTightDeltaV2.radLossUB_bridge := rfl

private theorem score_eq_scoreExact (c : ℝ) :
    Shape.score (7 / 4) (Real.log (4 / 3) / 4) c (c - 1)
      = T19SpectralTightDeltaV2.scoreExact c := by
  unfold Shape.score T19SpectralTightDeltaV2.scoreExact
    T19SpectralTightDeltaV2.scoreK
  have hrad : (c - 1) * (2 * c - (c - 1)) = c ^ 2 - 1 := by ring
  rw [hrad]
  ring

private theorem overhead_eq_v2 :
    GoormaghtighH2Spectral.overhead = T19SpectralTightDeltaV2.overhead := by
  have hbudget : budget (7 / 4) = T19SpectralTightDeltaV2.budget74 := by
    unfold budget T19SpectralTightDeltaV2.budget74
    have h4 : Real.log (4 : ℝ) = 2 * Real.log 2 := by
      rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.log_pow]
      norm_num
    have h34 : Real.log (7 / 4 - 1 : ℝ)
        = Real.log 3 - 2 * Real.log 2 := by
      rw [show (7 / 4 - 1 : ℝ) = 3 / 4 by norm_num,
        Real.log_div (by norm_num) (by norm_num), h4]
    rw [Real.log_div (by norm_num) (by norm_num), h34, h4]
    ring
  unfold GoormaghtighH2Spectral.overhead T19SpectralTightDeltaV2.overhead
  rw [hbudget]

private theorem log_N_eq (s : Sol) :
    Real.log (N s) = Real.log (3 * s.y + 1 : ℝ) := by
  unfold N
  congr 1
  push_cast
  rfl

private theorem log_D_eq (s : Sol) :
    Real.log (D s) = Real.log (s.y - 1 : ℝ) := by
  unfold D
  congr 1
  rw [Nat.cast_sub (by have := s.hy; omega : 1 ≤ s.y)]
  push_cast
  rfl

/-! ### 2. Per-prime exact `√(c² - 1)` Active gain lower bounds at `t = 19` -/

private theorem gain_active_lower_t19_p2 (s : Sol) (p : Nat.Primes)
    (hp : p ∈ primeDivisors s.y) (ht : s.t = 19) (hp2 : p.val = 2) :
    T19SpectralTightDeltaV2.score19LB * (s.y.factorization p.val : ℝ)
        + T19SpectralTightDeltaV2.p2ExLB
      ≤ gain s p := by
  obtain ⟨hpy, hy0⟩ := mem_primeDivisors.mp hp
  have hp3 : p.val ≠ 3 := by omega
  obtain ⟨hvf, hcAct⟩ := vf_cActive_ne_three s p hp3
  set v : ℝ := (s.y.factorization p.val : ℝ) with hv
  have h2pow : 2 ^ 2 ∣ s.y := by simpa using s.h4
  have hv2_nat : 2 ≤ s.y.factorization p.val := by
    rw [hp2]
    exact (Nat.Prime.pow_dvd_iff_le_factorization Nat.prime_two hy0).mp h2pow
  have hv2 : (2 : ℝ) ≤ v := by
    rw [hv]
    exact_mod_cast hv2_nat
  have hm : mActive s p = 19 * v + 2 := by
    unfold mActive
    rw [hv, ht, if_pos hp2]
    norm_num
  have hgain : gain s p
      = Shape.score (7 / 4) (Real.log (4 / 3) / 4)
          (mActive s p) (mActive s p - 1) := by
    unfold gain
    rw [ite_eq_left hpy, hvf, hcAct]
    simp [Shape.weightLog]
  rw [hgain, hm, score_eq_scoreExact]
  exact T19SpectralTightDeltaV2.scoreExact_p2_ge_t19 hv2

private theorem gain_active_lower_t19_p3 (s : Sol) (p : Nat.Primes)
    (hp : p ∈ primeDivisors s.y) (ht : s.t = 19) (hp3 : p.val = 3) :
    T19SpectralTightDeltaV2.score19LB * (s.y.factorization p.val : ℝ)
        + T19SpectralTightDeltaV2.p3ExLB
      ≤ gain s p := by
  obtain ⟨hpy, hy0⟩ := mem_primeDivisors.mp hp
  have hv1 : 1 ≤ s.y.factorization p.val :=
    p.property.factorization_pos_of_dvd hy0 hpy
  set v : ℝ := (s.y.factorization p.val : ℝ) with hv
  have hvR : (1 : ℝ) ≤ v := by
    rw [hv]
    exact_mod_cast hv1
  have hm : mActive s p = 19 * v := by
    unfold mActive
    rw [hv, ht, hp3]
    norm_num
  have hvf : Shape.hex.vf p.val true = 1 / 2 := by
    unfold Shape.vf Shape.vd Shape.wild Shape.n
    simp [hp3]
  have hcAct : cActive s p = 19 * v - 3 / 2 := by
    unfold cActive Shape.depth Shape.vf Shape.vd Shape.wild Shape.n
    rw [hm]
    simp [hp3]
    ring
  have hgain : gain s p
      = 1 + Shape.score (7 / 4) (Real.log (4 / 3) / 4)
          (19 * v - 3 / 2) (19 * v - 3 / 2 - 1) := by
    unfold gain
    rw [ite_eq_left hpy, hvf, hcAct]
    simp [Shape.weightLog]
  rw [hgain, score_eq_scoreExact]
  exact T19SpectralTightDeltaV2.scoreExact_p3_ge_t19 hvR

private theorem gain_active_lower_t19_p_ge5 (s : Sol) (p : Nat.Primes)
    (hp : p ∈ primeDivisors s.y) (ht : s.t = 19)
    (hp2 : p.val ≠ 2) (hp3 : p.val ≠ 3) :
    T19SpectralTightDeltaV2.score19LB * (s.y.factorization p.val : ℝ)
      ≤ gain s p := by
  obtain ⟨hpy, hy0⟩ := mem_primeDivisors.mp hp
  obtain ⟨hvf, hcAct⟩ := vf_cActive_ne_three s p hp3
  have hv1 : 1 ≤ s.y.factorization p.val :=
    p.property.factorization_pos_of_dvd hy0 hpy
  set v : ℝ := (s.y.factorization p.val : ℝ) with hv
  have hvR : (1 : ℝ) ≤ v := by
    rw [hv]
    exact_mod_cast hv1
  have hm : mActive s p = 19 * v := by
    unfold mActive
    rw [hv, ht, if_neg hp2]
    norm_num
  have hgain : gain s p
      = Shape.score (7 / 4) (Real.log (4 / 3) / 4)
          (mActive s p) (mActive s p - 1) := by
    unfold gain
    rw [ite_eq_left hpy, hvf, hcAct]
    simp [Shape.weightLog]
  rw [hgain, hm, score_eq_scoreExact]
  exact T19SpectralTightDeltaV2.scoreExact_p_ge5_ge_t19 hvR

/-! ### 3. Summed Active and total `primeSum (gain s)` lower bounds at `t = 19` -/

theorem sum_gain_y_ge_t19 (s : Sol) (ht : s.t = 19) :
    T19SpectralTightDeltaV2.score19LB * Real.log s.y
        + T19SpectralTightDeltaV2.p2ExLB * Real.log 2
        + (if 3 ∣ s.y then T19SpectralTightDeltaV2.p3ExLB * Real.log 3 else 0)
      ≤ ∑ p ∈ primeDivisors s.y, gain s p * Real.log p.val := by
  have hy0 : s.y ≠ 0 := by have := s.hy; omega
  set extra : Nat.Primes → ℝ := fun p =>
    if p.val = 2 then T19SpectralTightDeltaV2.p2ExLB
    else if p.val = 3 then T19SpectralTightDeltaV2.p3ExLB
    else 0 with hextra_def
  have hper : ∀ p ∈ primeDivisors s.y,
      (T19SpectralTightDeltaV2.score19LB * (s.y.factorization p.val : ℝ)
          + extra p) * Real.log p.val
        ≤ gain s p * Real.log p.val := by
    intro p hp
    have hlog : 0 ≤ Real.log p.val :=
      Real.log_nonneg (by exact_mod_cast p.property.one_le)
    apply mul_le_mul_of_nonneg_right _ hlog
    by_cases h2 : p.val = 2
    · have he : extra p = T19SpectralTightDeltaV2.p2ExLB := by
        rw [hextra_def]
        simp [h2]
      rw [he]
      exact gain_active_lower_t19_p2 s p hp ht h2
    · by_cases h3 : p.val = 3
      · have he : extra p = T19SpectralTightDeltaV2.p3ExLB := by
          rw [hextra_def]
          simp [h2, h3]
        rw [he]
        exact gain_active_lower_t19_p3 s p hp ht h3
      · have he : extra p = 0 := by
          rw [hextra_def]
          simp [h2, h3]
        rw [he, add_zero]
        exact gain_active_lower_t19_p_ge5 s p hp ht h2 h3
  have hsum_le := Finset.sum_le_sum hper
  have hsum_eq :
      ∑ p ∈ primeDivisors s.y,
          (T19SpectralTightDeltaV2.score19LB * (s.y.factorization p.val : ℝ)
              + extra p) * Real.log p.val
        = T19SpectralTightDeltaV2.score19LB * Real.log s.y
            + ∑ p ∈ primeDivisors s.y, extra p * Real.log p.val := by
    have hcong : ∀ p ∈ primeDivisors s.y,
        (T19SpectralTightDeltaV2.score19LB * (s.y.factorization p.val : ℝ)
            + extra p) * Real.log p.val
          = T19SpectralTightDeltaV2.score19LB
              * ((s.y.factorization p.val : ℝ) * Real.log p.val)
            + extra p * Real.log p.val := by
      intro _ _
      ring
    rw [Finset.sum_congr rfl hcong, Finset.sum_add_distrib,
      ← Finset.mul_sum, sum_factorization_mul_log hy0]
  have h2mem : primeTwo ∈ primeDivisors s.y := by
    rw [mem_primeDivisors, primeTwo_val]
    exact ⟨dvd_trans (by norm_num : 2 ∣ 4) s.h4, hy0⟩
  have h3mem : primeThree ∈ primeDivisors s.y ↔ 3 ∣ s.y := by
    rw [mem_primeDivisors, primeThree_val]
    exact ⟨fun h => h.1, fun h => ⟨h, hy0⟩⟩
  have hextra_eq :
      ∑ p ∈ primeDivisors s.y, extra p * Real.log p.val
        = T19SpectralTightDeltaV2.p2ExLB * Real.log 2
          + (if 3 ∣ s.y then T19SpectralTightDeltaV2.p3ExLB * Real.log 3 else 0) := by
    have hpoint : ∀ p ∈ primeDivisors s.y,
        extra p * Real.log p.val
          = (if primeTwo = p
              then T19SpectralTightDeltaV2.p2ExLB * Real.log 2 else 0)
            + (if primeThree = p
              then T19SpectralTightDeltaV2.p3ExLB * Real.log 3 else 0) := by
      intro p _
      by_cases h2 : p.val = 2
      · have hpeq : primeTwo = p := Subtype.ext (by rw [primeTwo_val, h2])
        have hp3ne : primeThree ≠ p := by
          intro h
          have hv := congrArg Subtype.val h
          rw [primeThree_val, h2] at hv
          norm_num at hv
        rw [ite_eq_left hpeq, ite_eq_right hp3ne, hextra_def]
        simp [h2]
      · by_cases h3 : p.val = 3
        · have hpeq : primeThree = p := Subtype.ext (by rw [primeThree_val, h3])
          have hp2ne : primeTwo ≠ p := by
            intro h
            have hv := congrArg Subtype.val h
            rw [primeTwo_val, h3] at hv
            norm_num at hv
          rw [ite_eq_right hp2ne, ite_eq_left hpeq, hextra_def]
          simp [h2, h3]
        · have hp2ne : primeTwo ≠ p := by
            intro h
            apply h2
            have hv := congrArg Subtype.val h
            rw [primeTwo_val] at hv
            exact hv.symm
          have hp3ne : primeThree ≠ p := by
            intro h
            apply h3
            have hv := congrArg Subtype.val h
            rw [primeThree_val] at hv
            exact hv.symm
          rw [ite_eq_right hp2ne, ite_eq_right hp3ne, hextra_def]
          simp [h2, h3]
    rw [Finset.sum_congr rfl hpoint, Finset.sum_add_distrib,
      Finset.sum_ite_eq, Finset.sum_ite_eq, ite_eq_left h2mem]
    by_cases h3y : 3 ∣ s.y
    · rw [ite_eq_left (h3mem.mpr h3y), ite_eq_left h3y]
    · rw [ite_eq_right (fun h => h3y (h3mem.mp h)), ite_eq_right h3y]
  linarith [hsum_le, hsum_eq, hextra_eq]

theorem primeSum_lower_t19_branchA (s : Sol) (hA : s.y % 12 = 0) (ht : s.t = 19) :
    (T19SpectralTightDeltaV2.score19LB * Real.log s.y
        + T19SpectralTightDeltaV2.p2ExLB * Real.log 2
        + T19SpectralTightDeltaV2.p3ExLB * Real.log 3)
      + (-(2 / 3) * Real.log (3 * s.y + 1 : ℝ))
      + (-(1 / 2) * Real.log (s.y - 1 : ℝ))
      ≤ primeSum (gain s) := by
  have hmain := primeSum_gain_ge_of_active s (sum_gain_y_ge_t19 s ht)
  have h3 : 3 ∣ s.y := Nat.dvd_of_mod_eq_zero (by omega)
  rw [ite_eq_left h3, ite_eq_left h3, log_N_eq s, log_D_eq s] at hmain
  linarith [hmain]

theorem primeSum_lower_t19_branchB (s : Sol) (hB : s.y % 12 = 8) (ht : s.t = 19) :
    (T19SpectralTightDeltaV2.score19LB * Real.log s.y
        + T19SpectralTightDeltaV2.p2ExLB * Real.log 2)
      + (-(2 / 3) * Real.log (3 * s.y + 1 : ℝ))
      + (-(1 / 2) * Real.log (s.y - 1 : ℝ))
      + (-(1 / 2) * Real.log 3)
      ≤ primeSum (gain s) := by
  have hmain := primeSum_gain_ge_of_active s (sum_gain_y_ge_t19 s ht)
  have h3 : ¬ 3 ∣ s.y := by
    intro ⟨k, hk⟩
    omega
  rw [ite_eq_right h3, ite_eq_right h3, log_N_eq s, log_D_eq s] at hmain
  linarith [hmain]

/-! ### 4. Tight `t = 19` height bounds via `spectral_ineq_of_primeSum_lower` -/

theorem y_le_210B_of_t_eq_19_branchA (hg : Global Shape.Local) (s : Sol)
    (hA : s.y % 12 = 0) (ht : s.t = 19) :
    s.y ≤ 210000000000 := by
  have hP := primeSum_lower_t19_branchA s hA ht
  have hshift := T19SpectralTightDeltaV2.hlower_shift_branchA_v2
    (y := s.y) (P := primeSum (gain s)) (by have := s.hy; omega) hP
  have htR : (s.t : ℝ) = 19 := by rw [ht]; norm_num
  have hlower :
      slopeLB * (s.t : ℝ) * Real.log s.y
          - (7 / 6 + radLossUB / (2 * (s.t : ℝ) - 1)) * Real.log s.y
          - ((T19SpectralTightDeltaV2.constA19_v2
                - (T19SpectralTightDeltaV2.F19ExLB
                    - T19SpectralTightDeltaV2.gap19_bridge) * Real.log s.y)
              - 2 / 3 * Real.log 4 - 1 / 1000 - overhead)
        ≤ primeSum (gain s) := by
    rw [htR, overhead_eq_v2, slopeLB_eq_bridge, radLossUB_eq_bridge]
    exact hshift
  have hspec :=
    spectral_ineq_of_primeSum_lower hg s (adapter_inputs_of_sol s) hlower
  rw [htR, slopeLB_eq_bridge, radLossUB_eq_bridge] at hspec
  have hbound : s.y ≤ T19SpectralTightDeltaV2.yBoundA19_v2 :=
    T19SpectralTightDeltaV2.y_le_branchA_v2_of_shifted_spectral
      (by have := s.hy; omega) hspec
  simpa [T19SpectralTightDeltaV2.yBoundA19_v2] using hbound

theorem y_le_211B_of_t_eq_19_branchA (hg : Global Shape.Local) (s : Sol)
    (hA : s.y % 12 = 0) (ht : s.t = 19) :
    s.y ≤ 211000000000 :=
  le_trans (y_le_210B_of_t_eq_19_branchA hg s hA ht) (by norm_num)

theorem y_le_104T_of_t_eq_19_branchB (hg : Global Shape.Local) (s : Sol)
    (hB : s.y % 12 = 8) (ht : s.t = 19) :
    s.y ≤ 104000000000000 := by
  have hP := primeSum_lower_t19_branchB s hB ht
  have hshift := T19SpectralTightDeltaV2.hlower_shift_branchB_v2
    (y := s.y) (P := primeSum (gain s)) (by have := s.hy; omega) hP
  have htR : (s.t : ℝ) = 19 := by rw [ht]; norm_num
  have hlower :
      slopeLB * (s.t : ℝ) * Real.log s.y
          - (7 / 6 + radLossUB / (2 * (s.t : ℝ) - 1)) * Real.log s.y
          - ((T19SpectralTightDeltaV2.constB19_v2
                - (T19SpectralTightDeltaV2.F19ExLB
                    - T19SpectralTightDeltaV2.gap19_bridge) * Real.log s.y)
              - 2 / 3 * Real.log 4 - 1 / 1000 - overhead)
        ≤ primeSum (gain s) := by
    rw [htR, overhead_eq_v2, slopeLB_eq_bridge, radLossUB_eq_bridge]
    exact hshift
  have hspec :=
    spectral_ineq_of_primeSum_lower hg s (adapter_inputs_of_sol s) hlower
  rw [htR, slopeLB_eq_bridge, radLossUB_eq_bridge] at hspec
  have hbound : s.y ≤ T19SpectralTightDeltaV2.yBoundB19_v2 :=
    T19SpectralTightDeltaV2.y_le_branchB_v2_of_shifted_spectral
      (by have := s.hy; omega) hspec
  simpa [T19SpectralTightDeltaV2.yBoundB19_v2] using hbound

theorem y_le_104_2T_of_t_eq_19_branchB (hg : Global Shape.Local) (s : Sol)
    (hB : s.y % 12 = 8) (ht : s.t = 19) :
    s.y ≤ 104200000000000 :=
  le_trans (y_le_104T_of_t_eq_19_branchB hg s hB ht) (by norm_num)

/-! ### 5. End-to-end `t = 19` closure (both branches) -/

theorem no_t19_branchA (hg : Global Shape.Local) (s : Sol)
    (hA : s.y % 12 = 0) (ht : s.t = 19) : False := by
  have hhi : s.y ≤ 610000000000 :=
    le_trans (y_le_211B_of_t_eq_19_branchA hg s hA ht) (by norm_num)
  have heq38 : (s.y - 1) * (s.x ^ 2 + s.x + 1) = s.y ^ 38 - 1 := by
    simpa [ht] using s.heq
  exact T19BranchAAggGRH0.t19_branchA_no_sol (by have := s.hy; omega) hhi hA heq38

theorem no_t19_branchB (hg : Global Shape.Local) (s : Sol)
    (hB : s.y % 12 = 8) (ht : s.t = 19) : False := by
  have hhi : s.y ≤ 104200000000000 :=
    y_le_104_2T_of_t_eq_19_branchB hg s hB ht
  have heq38 : (s.y - 1) * (s.x ^ 2 + s.x + 1) = s.y ^ 38 - 1 := by
    simpa [ht] using s.heq
  exact T19BranchBAggGRH0.t19_branchB_no_sol (by have := s.hy; omega) hhi hB heq38

theorem no_t19_branchA_of_rawSol (hg : Global Shape.Local) (s : RawSol)
    (hy : 2000 < s.y) (h4 : 4 ∣ s.y) (h0 : s.y % 12 = 0) (ht : s.t = 19) :
    False :=
  no_t19_branchA hg (solOfRaw s hy h4 (Or.inl h0) (by omega)) h0 ht

theorem no_t19_branchB_of_rawSol (hg : Global Shape.Local) (s : RawSol)
    (hy : 2000 < s.y) (h4 : 4 ∣ s.y) (h8 : s.y % 12 = 8) (ht : s.t = 19) :
    False :=
  no_t19_branchB hg (solOfRaw s hy h4 (Or.inr h8) (by omega)) h8 ht

/-! ### 6. Shrunk `BridgeInputs` with `t = 19` removed from both branches -/

/-- Identical to `GoormaghtighH2Spectral.BridgeInputs`, except `curve_A` is
shrunk from `t ≤ 19` to `t ≤ 18` and `curve_B` is shrunk from `{7, 13, 19}`
to `{7, 13}`. -/
structure BridgeInputsNoT19 where
  hg : Global Shape.Local
  pronic_large_t : ∀ s : RawSol, s.y ∈ pronic19 →
    2521 ≤ s.t → False
  closed_small_t : ∀ s : RawSol, 2000 < s.y → 4 ∣ s.y →
    s.t ≤ 5 → False
  curve_A : ∀ s : RawSol, s.y % 12 = 0 → 6 ≤ s.t → s.t ≤ 18 →
    False
  curve_B : ∀ s : RawSol, s.y % 12 = 8 →
    82 / 10 ≤ Real.log s.y →
    (s.t = 7 ∨ s.t = 13) → False

/-- Supply the eliminated `t = 19` cases (both `y ≤ 2000` via
`closed_small_assembly_of_rawSol` and `y > 2000` via the exact `√(c² - 1)`
spectral bounds + `GRH=0` shards) to recover `GoormaghtighH2Spectral.BridgeInputs`. -/
def BridgeInputsNoT19.toBridgeInputs (H : BridgeInputsNoT19) :
    BridgeInputs where
  hg := H.hg
  pronic_large_t := H.pronic_large_t
  closed_small_t := H.closed_small_t
  curve_A := by
    intro s h0 ht6 ht19
    by_cases ht18 : s.t ≤ 18
    · exact H.curve_A s h0 ht6 ht18
    · have ht_eq : s.t = 19 := by omega
      by_cases hsmall : s.y ≤ 2000
      · obtain ⟨hmod, _⟩ := closed_small_assembly_of_rawSol s hsmall
        omega
      · push Not at hsmall
        have h4 : 4 ∣ s.y := Nat.dvd_of_mod_eq_zero (by omega)
        exact no_t19_branchA_of_rawSol H.hg s hsmall h4 h0 ht_eq
  curve_B := by
    intro s h8 hlog ht
    rcases ht with ht7 | ht13 | ht19
    · exact H.curve_B s h8 hlog (Or.inl ht7)
    · exact H.curve_B s h8 hlog (Or.inr ht13)
    · by_cases hsmall : s.y ≤ 2000
      · obtain ⟨hmod, _⟩ := closed_small_assembly_of_rawSol s hsmall
        omega
      · push Not at hsmall
        have h4 : 4 ∣ s.y := Nat.dvd_of_mod_eq_zero (by omega)
        exact no_t19_branchB_of_rawSol H.hg s hsmall h4 h8 ht19

theorem no_rawSol_of_bridgeInputsNoT19 (H : BridgeInputsNoT19) (s : RawSol)
    (ht6 : s.y % 12 = 8 → s.t % 6 = 1) : False :=
  no_rawSol H.toBridgeInputs s ht6

theorem conclusion_of_bridgeInputsNoT19 (H : BridgeInputsNoT19) (s : RawSol)
    (ht6 : s.y % 12 = 8 → s.t % 6 = 1) :
    s.x ^ 2 + s.x + 1 = 31 ∨ s.x ^ 2 + s.x + 1 = 8191 :=
  conclusion_of_no_rawSol H.toBridgeInputs s ht6

#print axioms sum_gain_y_ge_t19
#print axioms primeSum_lower_t19_branchA
#print axioms primeSum_lower_t19_branchB
#print axioms y_le_210B_of_t_eq_19_branchA
#print axioms y_le_211B_of_t_eq_19_branchA
#print axioms y_le_104T_of_t_eq_19_branchB
#print axioms y_le_104_2T_of_t_eq_19_branchB
#print axioms no_t19_branchA
#print axioms no_t19_branchB
#print axioms no_t19_branchA_of_rawSol
#print axioms no_t19_branchB_of_rawSol
#print axioms BridgeInputsNoT19.toBridgeInputs
#print axioms no_rawSol_of_bridgeInputsNoT19
#print axioms conclusion_of_bridgeInputsNoT19

end

end T19ClosedBridgeGRH0
