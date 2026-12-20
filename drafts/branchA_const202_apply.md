# Branch A constA apply sheet (2026-12-19)

Exact old→new replacements for `h2_spectral_bridge_full.lean`
(assembly-consumed copy first), from
`drafts/branchA_const202_corollary.md`. Old blocks extracted
verbatim from current bridge_full (line refs there); apply in
order 1–7, each Old must occur exactly once — abort and
re-extract if not. No Lean run by author; main checks serialized:
`./h2_check.sh h2_spectral_bridge_full.lean drafts/check_20261219_constA_bridge.log`
accept EXIT:0 + standard axioms only. Then mirror same 7
replacements to `h2_spectral_adapter.lean`,
`h2_spectral_adapter_v2.lean` (anchor-extract Old blocks per
copy, offsets drift; check each serialized);
`h2_spectral_hg_full.lean` optional/unchecked-marked (798-module
closure). No new imports (`ExponentialBounds` already :9).
Fallback if §5 final `linarith` fails (margin 0.000346): do not
tweak bounds — `constA := 203/100`, cutoffs `26390/1827` /
`24969000/2638577`, y-bounds `y < 2000000` / `y < 13500`
(corollary §3), record landed constant in STATUS same turn.
Height bounds only — do not write t=20/21 knocked out.

## 1. constA definition (after constUB :213)

Insert only.

Old:
```lean
/-- Rounded-up assembled constant (exact worst branch `2.3091…`
plus ε-losses; see audit §3). -/
def constUB : ℝ := 235 / 100
```
New:
```lean
/-- Rounded-up assembled constant (exact worst branch `2.3091…`
plus ε-losses; see audit §3). -/
def constUB : ℝ := 235 / 100

/-- Branch A (`y % 12 = 0`, so `3 ∣ y`) assembled constant.
Exact requirement from the `primeSum_lower_of_sol` proof inputs
(`overhead ≤ 113/100`, d9 log bounds) is `≈ 2.01965`; see
`drafts/spectral_branchA_p3_audit.md` §4. Margin `≈ 0.00035`. -/
def constA : ℝ := 202 / 100
```
## 2. cutoff_20/21_branchA (after cutoff_19 :295-312)

Insert only. Exact differences 1827/13000, 2638577/12300000.

Old:
```lean
/-- Pure-arithmetic cutoff at `t = 19`: the master inequality
forces `L < 36`. Exact coefficients: LHS `397423/300000`,
RHS `174637/138750`, difference `733691/11100000`, so
`L ≤ 26085000/733691 = 35.5531... < 36`. -/
private theorem cutoff_19 {L : ℝ}
    (h : (slopeLB - 2 / 3) * (19 : ℝ) * L
      ≤ (7 / 6 + radLossUB / (2 * (19 : ℝ) - 1)) * L + constUB) :
    L < 36 := by
  have h' : (733691 / 11100000 : ℝ) * L ≤ 235 / 100 := by
    have heq : (slopeLB - 2 / 3) * (19 : ℝ) * L
        - ((7 / 6 + radLossUB / (2 * (19 : ℝ) - 1)) * L + constUB)
        = (733691 / 11100000 : ℝ) * L - 235 / 100 := by
      unfold slopeLB radLossUB constUB
      ring
    linarith
  linarith

/-! ## 5. Labelled adapter obligations
```
New:
```lean
/-- Pure-arithmetic cutoff at `t = 19`: the master inequality
forces `L < 36`. Exact coefficients: LHS `397423/300000`,
RHS `174637/138750`, difference `733691/11100000`, so
`L ≤ 26085000/733691 = 35.5531... < 36`. -/
private theorem cutoff_19 {L : ℝ}
    (h : (slopeLB - 2 / 3) * (19 : ℝ) * L
      ≤ (7 / 6 + radLossUB / (2 * (19 : ℝ) - 1)) * L + constUB) :
    L < 36 := by
  have h' : (733691 / 11100000 : ℝ) * L ≤ 235 / 100 := by
    have heq : (slopeLB - 2 / 3) * (19 : ℝ) * L
        - ((7 / 6 + radLossUB / (2 * (19 : ℝ) - 1)) * L + constUB)
        = (733691 / 11100000 : ℝ) * L - 235 / 100 := by
      unfold slopeLB radLossUB constUB
      ring
    linarith
  linarith

/-! ## 5. Labelled adapter obligations

/-- Pure-arithmetic cutoff at `t = 20` on Branch A: difference
`1827/13000`, so `L ≤ 26260/1827 = 14.37328…`. -/
private theorem cutoff_20_branchA {L : ℝ}
    (h : (slopeLB - 2 / 3) * (20 : ℝ) * L
      ≤ (7 / 6 + radLossUB / (2 * (20 : ℝ) - 1)) * L + constA) :
    L ≤ 26260 / 1827 := by
  have h' : (1827 / 13000 : ℝ) * L ≤ 202 / 100 := by
    have heq : (slopeLB - 2 / 3) * (20 : ℝ) * L
        - ((7 / 6 + radLossUB / (2 * (20 : ℝ) - 1)) * L + constA)
        = (1827 / 13000 : ℝ) * L - 202 / 100 := by
      unfold slopeLB radLossUB constA
      ring
    linarith
  linarith

/-- Pure-arithmetic cutoff at `t = 21` on Branch A: difference
`2638577/12300000`, so `L ≤ 24846000/2638577 = 9.41643…`. -/
private theorem cutoff_21_branchA {L : ℝ}
    (h : (slopeLB - 2 / 3) * (21 : ℝ) * L
      ≤ (7 / 6 + radLossUB / (2 * (21 : ℝ) - 1)) * L + constA) :
    L ≤ 24846000 / 2638577 := by
  have h' : (2638577 / 12300000 : ℝ) * L ≤ 202 / 100 := by
    have heq : (slopeLB - 2 / 3) * (21 : ℝ) * L
        - ((7 / 6 + radLossUB / (2 * (21 : ℝ) - 1)) * L + constA)
        = (2638577 / 12300000 : ℝ) * L - 202 / 100 := by
      unfold slopeLB radLossUB constA
      ring
    linarith
  linarith
```
## 3. spectral refactor (§6 :421-479)

Proof body verbatim except: statement generalised to opaque C + hlower hypothesis, `have hlower := H.primeSum_lower` deleted, wrapper `spectral_ineq_of_global` appended with byte-identical statement. Verify wrapper statement diff-empty vs Old head.

Old:
```lean

/-- The spectral inequality for one solution, conditional on
`hg : Global Shape.Local` and the labelled adapter inputs.
Instantiation: `s = hex`, `ι = Unit`, `a = a₁`, `b = b₁`,
`q = 7/4`, `cap = 0`, `R = {z₁, z₁⁻¹}`. -/
theorem spectral_ineq_of_global (hg : Global Shape.Local)
    (s : Sol) (H : AdapterInputs s) :
    (slopeLB - 2 / 3) * (s.t : ℝ) * Real.log s.y
      ≤ (7 / 6 + radLossUB / (2 * (s.t : ℝ) - 1)) * Real.log s.y
        + constUB := by
  obtain ⟨u, hu⟩ := IsAlgClosed.exists_pow_nat_eq
    (-3 : Qbar) (by norm_num : 0 < 2)
  set w : Qbar := (u - 1) / 2 with hw_def
  have hw : Shape.hex.Root w := by
    unfold Shape.Root Shape.e
    norm_num
    rw [hw_def]
    linear_combination hu / 4
  obtain ⟨δ, hδ⟩ := IsAlgClosed.exists_pow_nat_eq
    (((D s : ℕ) : Qbar)) (by norm_num : 0 < 2)
  obtain ⟨henv, havoid, hcard⟩ := H.envelope w hw δ hδ
  have hnine : 9 + primeSum (fun _ : Nat.Primes => (0 : ℝ))
      ≤ Aarch s := by
    have hps : primeSum (fun _ : Nat.Primes => (0 : ℝ)) = 0 := by
      simp [primeSum]
    rw [hps, add_zero]
    unfold Aarch
    have htR : (6 : ℝ) ≤ s.t := by exact_mod_cast s.ht
    have hlog4 : 0 ≤ Real.log 4 := Real.log_nonneg (by norm_num)
    have htL : 6 * Real.log s.y ≤ (s.t : ℝ) * Real.log s.y :=
      mul_le_mul_of_nonneg_right htR (by linarith [H.log_y])
    linarith [H.log_y]
  have h := hg Shape.hex w {z1 s δ, (z1 s δ)⁻¹}
    (fun _ : Unit => a1 s δ) (fun _ : Unit => b1 s δ)
    (7 / 4) (Aarch s) (gain s) (fun _ : Nat.Primes => (0 : ℝ))
    hw henv havoid
    (by intro i; show a1 s δ / b1 s δ ∈ _; rw [← z1]
        exact Finset.mem_insert_self _ _)
    (by norm_num)
    H.gain_finite
    Function.hasFiniteSupport_zero
    (by intro i σ; exact H.arch σ δ hδ)
    (by
      intro p σ
      obtain ⟨hloc, hpad⟩ := local_of_inputs s H p σ δ hδ
      refine ⟨fun _ : Unit => gain s p, fun i => ⟨hloc, by simp [hpad]⟩,
        ?_⟩
      simp [hpad])
    hnine
  -- `h : primeSum (gain s) ≤ Aarch s + hex.delta
  --        + max 0 (log (hex.n * R.card / 2) + budget (7/4))`
  rw [delta_hex, hcard] at h
  have hn : Shape.hex.n = 3 := rfl
  rw [hn] at h
  norm_num at h
  have hlower := H.primeSum_lower
  unfold Aarch at h
  unfold overhead at hlower
  linarith
```
New:
```lean

/-- The spectral inequality for one solution, conditional on
`hg : Global Shape.Local` and the labelled adapter inputs.
Instantiation: `s = hex`, `ι = Unit`, `a = a₁`, `b = b₁`,
`q = 7/4`, `cap = 0`, `R = {z₁, z₁⁻¹}`. -/
theorem spectral_ineq_of_primeSum_lower (hg : Global Shape.Local)
    (s : Sol) (H : AdapterInputs s) {C : ℝ}
    (hlower : slopeLB * (s.t : ℝ) * Real.log s.y
        - (7 / 6 + radLossUB / (2 * (s.t : ℝ) - 1)) * Real.log s.y
        - (C - 2 / 3 * Real.log 4 - 1 / 1000 - overhead)
      ≤ primeSum (gain s)) :
    (slopeLB - 2 / 3) * (s.t : ℝ) * Real.log s.y
      ≤ (7 / 6 + radLossUB / (2 * (s.t : ℝ) - 1)) * Real.log s.y
        + C := by
  obtain ⟨u, hu⟩ := IsAlgClosed.exists_pow_nat_eq
    (-3 : Qbar) (by norm_num : 0 < 2)
  set w : Qbar := (u - 1) / 2 with hw_def
  have hw : Shape.hex.Root w := by
    unfold Shape.Root Shape.e
    norm_num
    rw [hw_def]
    linear_combination hu / 4
  obtain ⟨δ, hδ⟩ := IsAlgClosed.exists_pow_nat_eq
    (((D s : ℕ) : Qbar)) (by norm_num : 0 < 2)
  obtain ⟨henv, havoid, hcard⟩ := H.envelope w hw δ hδ
  have hnine : 9 + primeSum (fun _ : Nat.Primes => (0 : ℝ))
      ≤ Aarch s := by
    have hps : primeSum (fun _ : Nat.Primes => (0 : ℝ)) = 0 := by
      simp [primeSum]
    rw [hps, add_zero]
    unfold Aarch
    have htR : (6 : ℝ) ≤ s.t := by exact_mod_cast s.ht
    have hlog4 : 0 ≤ Real.log 4 := Real.log_nonneg (by norm_num)
    have htL : 6 * Real.log s.y ≤ (s.t : ℝ) * Real.log s.y :=
      mul_le_mul_of_nonneg_right htR (by linarith [H.log_y])
    linarith [H.log_y]
  have h := hg Shape.hex w {z1 s δ, (z1 s δ)⁻¹}
    (fun _ : Unit => a1 s δ) (fun _ : Unit => b1 s δ)
    (7 / 4) (Aarch s) (gain s) (fun _ : Nat.Primes => (0 : ℝ))
    hw henv havoid
    (by intro i; show a1 s δ / b1 s δ ∈ _; rw [← z1]
        exact Finset.mem_insert_self _ _)
    (by norm_num)
    H.gain_finite
    Function.hasFiniteSupport_zero
    (by intro i σ; exact H.arch σ δ hδ)
    (by
      intro p σ
      obtain ⟨hloc, hpad⟩ := local_of_inputs s H p σ δ hδ
      refine ⟨fun _ : Unit => gain s p, fun i => ⟨hloc, by simp [hpad]⟩,
        ?_⟩
      simp [hpad])
    hnine
  -- `h : primeSum (gain s) ≤ Aarch s + hex.delta
  --        + max 0 (log (hex.n * R.card / 2) + budget (7/4))`
  rw [delta_hex, hcard] at h
  have hn : Shape.hex.n = 3 := rfl
  rw [hn] at h
  norm_num at h
  unfold Aarch at h
  unfold overhead at hlower
  linarith

/-- The spectral inequality for one solution, conditional on
`hg : Global Shape.Local` and the labelled adapter inputs.
Statement unchanged from before the Branch A refactor. -/
theorem spectral_ineq_of_global (hg : Global Shape.Local)
    (s : Sol) (H : AdapterInputs s) :
    (slopeLB - 2 / 3) * (s.t : ℝ) * Real.log s.y
      ≤ (7 / 6 + radLossUB / (2 * (s.t : ℝ) - 1)) * Real.log s.y
        + constUB :=
  spectral_ineq_of_primeSum_lower hg s H H.primeSum_lower
```
## 4. primeSum_lower_branchA (after primeSum_lower_of_sol :2591-2657)

Insert only. Copied proof, 3 changes: hA hypothesis + constA, unfold constA, by_cases deleted (3∣y forced, omega from hA).

Old:
```lean
/-- The `primeSum_lower` field of `AdapterInputs`, discharged.
Constant accounting (worst branch `3 ∤ y`, slack `≈ 0.0337`):
`constUB - (2/3)log 4 - 1/1000 - overhead + 2·slopeLB·log 2
  - (7/6)log 3 - (2/3)/3000 ≥ 0`, where `(7/6)log 3` is the
`N`-cost `(2/3)log 3` plus the off-class `(1/2)log 3`; in the
`3 ∣ y` branch `(7/6)log 3` is replaced by
`(2/3 + 23/100)log 3`, with larger slack. -/
theorem primeSum_lower_of_sol (s : Sol) :
    slopeLB * (s.t : ℝ) * Real.log s.y
        - (7 / 6 + radLossUB / (2 * (s.t : ℝ) - 1)) * Real.log s.y
        - (constUB - 2 / 3 * Real.log 4 - 1 / 1000 - overhead)
      ≤ primeSum (gain s) := by
  have hyR : (2000 : ℝ) ≤ s.y := by
    have := s.hy
    exact_mod_cast this.le
  have hypos : (0 : ℝ) < s.y := by linarith
  have hlogN : Real.log (N s)
      ≤ Real.log s.y + Real.log 3 + 1 / 3000 := by
    have hN_eq : (N s : ℝ) = s.y * (3 + 1 / s.y) := by
      unfold N
      push_cast
      field_simp
    rw [hN_eq, Real.log_mul hypos.ne' (by positivity)]
    have h1 : Real.log (3 + 1 / (s.y : ℝ))
        ≤ Real.log 3 + 1 / 3000 := by
      have h2 : (3 : ℝ) + 1 / s.y ≤ 3 * (1 + 1 / 3000) := by
        have h3 : (1 : ℝ) / s.y ≤ 1 / 2000 := by
          apply one_div_le_one_div_of_le (by norm_num) hyR
        linarith
      calc Real.log (3 + 1 / (s.y : ℝ))
          ≤ Real.log (3 * (1 + 1 / 3000 : ℝ)) :=
            Real.log_le_log (by positivity) h2
        _ = Real.log 3 + Real.log (1 + 1 / 3000 : ℝ) := by
            rw [Real.log_mul (by norm_num) (by norm_num)]
        _ ≤ Real.log 3 + 1 / 3000 := by
            have h := Real.log_le_sub_one_of_pos
              (show (0 : ℝ) < 1 + 1 / 3000 by norm_num)
            linarith
    linarith
  have hlogD : Real.log (D s) ≤ Real.log s.y := by
    apply Real.log_le_log
    · have hy := s.hy
      unfold D
      exact_mod_cast (by omega : 0 < s.y - 1)
    · unfold D
      exact_mod_cast Nat.sub_le s.y 1
  have hover := overhead_le
  have h2lo := Real.log_two_gt_d9
  have h2hi := Real.log_two_lt_d9
  have h3hi := Real.log_three_lt_d9
  have hlog4 : Real.log (4 : ℝ) = 2 * Real.log 2 := by
    rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.log_pow]
    norm_num
  have hmain := primeSum_gain_ge_of_active s (sum_gain_y_ge s)
  have hexpand :
      (7 / 6 + radLossUB / (2 * (s.t : ℝ) - 1)) * Real.log s.y
        = 7 / 6 * Real.log s.y
          + radLossUB / (2 * (s.t : ℝ) - 1) * Real.log s.y := by
    ring
  rw [hexpand]
  unfold slopeLB at hmain ⊢
  unfold constUB
  by_cases h3 : 3 ∣ s.y
  · rw [ite_eq_left h3, ite_eq_left h3] at hmain
    linarith [hmain, hlogN, hlogD, hover, h2lo, h2hi, h3hi, hlog4]
  · rw [ite_eq_right h3, ite_eq_right h3] at hmain
    linarith [hmain, hlogN, hlogD, hover, h2lo, h2hi, h3hi, hlog4]
```
New:
```lean
/-- The `primeSum_lower` field of `AdapterInputs`, discharged.
Constant accounting (worst branch `3 ∤ y`, slack `≈ 0.0337`):
`constUB - (2/3)log 4 - 1/1000 - overhead + 2·slopeLB·log 2
  - (7/6)log 3 - (2/3)/3000 ≥ 0`, where `(7/6)log 3` is the
`N`-cost `(2/3)log 3` plus the off-class `(1/2)log 3`; in the
`3 ∣ y` branch `(7/6)log 3` is replaced by
`(2/3 + 23/100)log 3`, with larger slack. -/
theorem primeSum_lower_of_sol (s : Sol) :
    slopeLB * (s.t : ℝ) * Real.log s.y
        - (7 / 6 + radLossUB / (2 * (s.t : ℝ) - 1)) * Real.log s.y
        - (constUB - 2 / 3 * Real.log 4 - 1 / 1000 - overhead)
      ≤ primeSum (gain s) := by
  have hyR : (2000 : ℝ) ≤ s.y := by
    have := s.hy
    exact_mod_cast this.le
  have hypos : (0 : ℝ) < s.y := by linarith
  have hlogN : Real.log (N s)
      ≤ Real.log s.y + Real.log 3 + 1 / 3000 := by
    have hN_eq : (N s : ℝ) = s.y * (3 + 1 / s.y) := by
      unfold N
      push_cast
      field_simp
    rw [hN_eq, Real.log_mul hypos.ne' (by positivity)]
    have h1 : Real.log (3 + 1 / (s.y : ℝ))
        ≤ Real.log 3 + 1 / 3000 := by
      have h2 : (3 : ℝ) + 1 / s.y ≤ 3 * (1 + 1 / 3000) := by
        have h3 : (1 : ℝ) / s.y ≤ 1 / 2000 := by
          apply one_div_le_one_div_of_le (by norm_num) hyR
        linarith
      calc Real.log (3 + 1 / (s.y : ℝ))
          ≤ Real.log (3 * (1 + 1 / 3000 : ℝ)) :=
            Real.log_le_log (by positivity) h2
        _ = Real.log 3 + Real.log (1 + 1 / 3000 : ℝ) := by
            rw [Real.log_mul (by norm_num) (by norm_num)]
        _ ≤ Real.log 3 + 1 / 3000 := by
            have h := Real.log_le_sub_one_of_pos
              (show (0 : ℝ) < 1 + 1 / 3000 by norm_num)
            linarith
    linarith
  have hlogD : Real.log (D s) ≤ Real.log s.y := by
    apply Real.log_le_log
    · have hy := s.hy
      unfold D
      exact_mod_cast (by omega : 0 < s.y - 1)
    · unfold D
      exact_mod_cast Nat.sub_le s.y 1
  have hover := overhead_le
  have h2lo := Real.log_two_gt_d9
  have h2hi := Real.log_two_lt_d9
  have h3hi := Real.log_three_lt_d9
  have hlog4 : Real.log (4 : ℝ) = 2 * Real.log 2 := by
    rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.log_pow]
    norm_num
  have hmain := primeSum_gain_ge_of_active s (sum_gain_y_ge s)
  have hexpand :
      (7 / 6 + radLossUB / (2 * (s.t : ℝ) - 1)) * Real.log s.y
        = 7 / 6 * Real.log s.y
          + radLossUB / (2 * (s.t : ℝ) - 1) * Real.log s.y := by
    ring
  rw [hexpand]
  unfold slopeLB at hmain ⊢
  unfold constUB
  by_cases h3 : 3 ∣ s.y
  · rw [ite_eq_left h3, ite_eq_left h3] at hmain
    linarith [hmain, hlogN, hlogD, hover, h2lo, h2hi, h3hi, hlog4]
  · rw [ite_eq_right h3, ite_eq_right h3] at hmain
    linarith [hmain, hlogN, hlogD, hover, h2lo, h2hi, h3hi, hlog4]

/-- Branch A sharpening of `primeSum_lower_of_sol`: on
`s.y % 12 = 0` the `3 ∣ y` branch is forced, and its constant
accounting closes at `constA = 202/100` (required `≈ 2.01965`,
margin `≈ 0.00035`; audit `drafts/spectral_branchA_p3_audit.md`
§4). Proof copied from `primeSum_lower_of_sol` with the
`3 ∤ y` branch deleted. -/
theorem primeSum_lower_branchA (s : Sol) (hA : s.y % 12 = 0) :
    slopeLB * (s.t : ℝ) * Real.log s.y
        - (7 / 6 + radLossUB / (2 * (s.t : ℝ) - 1)) * Real.log s.y
        - (constA - 2 / 3 * Real.log 4 - 1 / 1000 - overhead)
      ≤ primeSum (gain s) := by
  have hyR : (2000 : ℝ) ≤ s.y := by
    have := s.hy
    exact_mod_cast this.le
  have hypos : (0 : ℝ) < s.y := by linarith
  have hlogN : Real.log (N s)
      ≤ Real.log s.y + Real.log 3 + 1 / 3000 := by
    have hN_eq : (N s : ℝ) = s.y * (3 + 1 / s.y) := by
      unfold N
      push_cast
      field_simp
    rw [hN_eq, Real.log_mul hypos.ne' (by positivity)]
    have h1 : Real.log (3 + 1 / (s.y : ℝ))
        ≤ Real.log 3 + 1 / 3000 := by
      have h2 : (3 : ℝ) + 1 / s.y ≤ 3 * (1 + 1 / 3000) := by
        have h3 : (1 : ℝ) / s.y ≤ 1 / 2000 := by
          apply one_div_le_one_div_of_le (by norm_num) hyR
        linarith
      calc Real.log (3 + 1 / (s.y : ℝ))
          ≤ Real.log (3 * (1 + 1 / 3000 : ℝ)) :=
            Real.log_le_log (by positivity) h2
        _ = Real.log 3 + Real.log (1 + 1 / 3000 : ℝ) := by
            rw [Real.log_mul (by norm_num) (by norm_num)]
        _ ≤ Real.log 3 + 1 / 3000 := by
            have h := Real.log_le_sub_one_of_pos
              (show (0 : ℝ) < 1 + 1 / 3000 by norm_num)
            linarith
    linarith
  have hlogD : Real.log (D s) ≤ Real.log s.y := by
    apply Real.log_le_log
    · have hy := s.hy
      unfold D
      exact_mod_cast (by omega : 0 < s.y - 1)
    · unfold D
      exact_mod_cast Nat.sub_le s.y 1
  have hover := overhead_le
  have h2lo := Real.log_two_gt_d9
  have h2hi := Real.log_two_lt_d9
  have h3hi := Real.log_three_lt_d9
  have hlog4 : Real.log (4 : ℝ) = 2 * Real.log 2 := by
    rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.log_pow]
    norm_num
  have hmain := primeSum_gain_ge_of_active s (sum_gain_y_ge s)
  have hexpand :
      (7 / 6 + radLossUB / (2 * (s.t : ℝ) - 1)) * Real.log s.y
        = 7 / 6 * Real.log s.y
          + radLossUB / (2 * (s.t : ℝ) - 1) * Real.log s.y := by
    ring
  rw [hexpand]
  unfold slopeLB at hmain ⊢
  unfold constA
  have h3 : 3 ∣ s.y := Nat.dvd_of_mod_eq_zero (by omega)
  rw [ite_eq_left h3, ite_eq_left h3] at hmain
  linarith [hmain, hlogN, hlogD, hover, h2lo, h2hi, h3hi, hlog4]
```
## 5. spectral_ineq_branchA (after spectral_ineq :2714-2720)

Insert only.

Old:
```lean
/-- The spectral inequality conditional only on
`hg : Global Shape.Local`. -/
theorem spectral_ineq (hg : Global Shape.Local) (s : Sol) :
    (slopeLB - 2 / 3) * (s.t : ℝ) * Real.log s.y
      ≤ (7 / 6 + radLossUB / (2 * (s.t : ℝ) - 1)) * Real.log s.y
        + constUB :=
  spectral_ineq_of_global hg s (adapter_inputs_of_sol s)
```
New:
```lean
/-- The spectral inequality conditional only on
`hg : Global Shape.Local`. -/
theorem spectral_ineq (hg : Global Shape.Local) (s : Sol) :
    (slopeLB - 2 / 3) * (s.t : ℝ) * Real.log s.y
      ≤ (7 / 6 + radLossUB / (2 * (s.t : ℝ) - 1)) * Real.log s.y
        + constUB :=
  spectral_ineq_of_global hg s (adapter_inputs_of_sol s)

/-- Spectral inequality on Branch A with the sharper constant. -/
theorem spectral_ineq_branchA (hg : Global Shape.Local) (s : Sol)
    (hA : s.y % 12 = 0) :
    (slopeLB - 2 / 3) * (s.t : ℝ) * Real.log s.y
      ≤ (7 / 6 + radLossUB / (2 * (s.t : ℝ) - 1)) * Real.log s.y
        + constA :=
  spectral_ineq_of_primeSum_lower hg s (adapter_inputs_of_sol s)
    (primeSum_lower_branchA s hA)
```
## 6. y bounds (after log_y_lt_42 :2748-2754)

Insert only. Friction: Real.log_pow Nat-cast shape absorbed by norm_num;ring — if rw association mismatches, show 2^6*(3^2*5^5).

Old:
```lean
/-- Weaker form matching the brief target: `t = 19` forces
`log y < 42`, conditional only on `hg : Global Shape.Local`.
Equivalently, no `Sol` with `t = 19` has `42 ≤ log y`. -/
theorem log_y_lt_42_of_t_eq_19 (hg : Global Shape.Local) (s : Sol)
    (ht : s.t = 19) : Real.log s.y < 42 := by
  have h36 := log_y_lt_36_of_t_eq_19 hg s ht
  linarith
```
New:
```lean
/-- Weaker form matching the brief target: `t = 19` forces
`log y < 42`, conditional only on `hg : Global Shape.Local`.
Equivalently, no `Sol` with `t = 19` has `42 ≤ log y`. -/
theorem log_y_lt_42_of_t_eq_19 (hg : Global Shape.Local) (s : Sol)
    (ht : s.t = 19) : Real.log s.y < 42 := by
  have h36 := log_y_lt_36_of_t_eq_19 hg s ht
  linarith

/-- Branch A height bound at `t = 20`: `y < 1800000`.
`log y ≤ 26260/1827 = 14.37328…` and
`log 1800000 = 6 log 2 + 2 log 3 + 5 log 5 > 14.403` by d9. -/
theorem y_lt_1800000_of_t_eq_20_branchA (hg : Global Shape.Local)
    (s : Sol) (hA : s.y % 12 = 0) (ht : s.t = 20) :
    s.y < 1800000 := by
  have h := spectral_ineq_branchA hg s hA
  have htR : (s.t : ℝ) = 20 := by rw [ht]; norm_num
  rw [htR] at h
  have hL := cutoff_20_branchA h
  by_contra hcon
  push Not at hcon
  have hlog : Real.log 1800000 ≤ Real.log s.y :=
    Real.log_le_log (by norm_num) (by exact_mod_cast hcon)
  have hfact : Real.log (1800000 : ℝ)
      = 6 * Real.log 2 + 2 * Real.log 3 + 5 * Real.log 5 := by
    rw [show (1800000 : ℝ) = 2 ^ 6 * 3 ^ 2 * 5 ^ 5 by norm_num,
      Real.log_mul (by norm_num) (by norm_num),
      Real.log_mul (by norm_num) (by norm_num),
      Real.log_pow, Real.log_pow, Real.log_pow]
    norm_num
    ring
  have h2 := Real.log_two_gt_d9
  have h3 := Real.log_three_gt_d9
  have h5 := Real.log_five_gt_d9
  linarith

/-- Branch A height bound at `t = 21`: `y < 12800`.
`log y ≤ 24846000/2638577 = 9.41643…` and
`log 12800 = 9 log 2 + 2 log 5 > 9.457` by d9. -/
theorem y_lt_12800_of_t_eq_21_branchA (hg : Global Shape.Local)
    (s : Sol) (hA : s.y % 12 = 0) (ht : s.t = 21) :
    s.y < 12800 := by
  have h := spectral_ineq_branchA hg s hA
  have htR : (s.t : ℝ) = 21 := by rw [ht]; norm_num
  rw [htR] at h
  have hL := cutoff_21_branchA h
  by_contra hcon
  push Not at hcon
  have hlog : Real.log 12800 ≤ Real.log s.y :=
    Real.log_le_log (by norm_num) (by exact_mod_cast hcon)
  have hfact : Real.log (12800 : ℝ)
      = 9 * Real.log 2 + 2 * Real.log 5 := by
    rw [show (12800 : ℝ) = 2 ^ 9 * 5 ^ 2 by norm_num,
      Real.log_mul (by norm_num) (by norm_num),
      Real.log_pow, Real.log_pow]
    norm_num
    ring
  have h2 := Real.log_two_gt_d9
  have h5 := Real.log_five_gt_d9
  linarith
```
## 7. axioms block (:2756-2759)

Insert only.

Old:
```lean
#print axioms adapter_inputs_of_sol
#print axioms spectral_ineq
#print axioms t_le_22
#print axioms t_le_21
```
New:
```lean
#print axioms adapter_inputs_of_sol
#print axioms spectral_ineq
#print axioms t_le_22
#print axioms t_le_21
#print axioms spectral_ineq_branchA
#print axioms y_lt_1800000_of_t_eq_20_branchA
#print axioms y_lt_12800_of_t_eq_21_branchA
```

## Post-apply verification

- `grep -c "theorem spectral_ineq_of_global" <file>` = 1;
  statement identical to Old §3 head.
- Axioms for 3 new theorems: propext/Classical.choice/Quot.sound.
- Header STATUS line added only after green, with log name.
- STATUS/OBLIGATIONS/plan/README same turn: constA landed
  (202 or fallback 203), y<1800000 / y<12800 Branch A, hg copy
  checked-or-marked. Optional t19 log≤306/10, t22 Branch A
  closed: corollary §2/§5, not in this sheet — separate apply.

## Friction footer

- Trouble: corollary plan was prose+snippets; exact apply needed
  verbatim Old blocks and full copied primeSum proof (60 lines)
  — extracted programmatically from bridge_full to avoid
  transcription drift; §3 Old block is 59 lines, apply tool must
  match whole block, not head.
- Guessed: linarith margin, log_pow cast, omega mod — all
  pre-registered with fallbacks above.
- Rule: patch plans for adapter copies ship as old→new apply
  sheets with programmatic extraction; repeat footer = brief
  template defect.
