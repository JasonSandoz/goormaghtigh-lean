# Branch A const 202/100 + t=20/21 explicit y bounds: exact Lean patch plan

Date: 2026-12-19. Source: `drafts/spectral_branchA_p3_audit.md` §4–§5, §7.2.
No Lean run by agent; main agent checks serialized. All line refs are
`h2_spectral_adapter.lean` unless stated; other copies located by anchor
grep, not line number (offsets differ: v2 +6, bridge_full +1, hg_full +3
at §6, verified by grep 2026-12-19).

**Deliverable:** on Branch A (`s.y % 12 = 0`), master inequality with
constant `202/100` instead of `235/100`, and corollaries
`t=20 ⇒ y < 1800000`, `t=21 ⇒ y < 12800` (plus t=19 `log y ≤ 306/10`
and t=22 Branch A closed from `log_y` alone, both nearly free).
No new imports: `Mathlib.Analysis.Complex.ExponentialBounds` already
imported (`:9`), which provides `Real.log_five_gt_d9` needed below.

## 0. Which copies

Apply to `h2_spectral_bridge_full.lean` first (assembly-consumed copy,
audit §4), check, then mirror verbatim to `h2_spectral_adapter.lean`
and `h2_spectral_adapter_v2.lean`, check each serialized.
`h2_spectral_hg_full.lean` last / optional: it needs the 798-module
closure (`h2_check.sh` header) and cannot be checked in the normal
slot; if mirrored unchecked, mark header "hg copy unchecked" per
existing drift convention — do not claim checked. Anchor grep per copy:
`def constUB`, `private theorem cutoff_19`, `theorem spectral_ineq_of_global`,
`theorem primeSum_lower_of_sol`, `theorem log_y_lt_36_of_t_eq_19`,
`#print axioms adapter_inputs_of_sol`.

## 1. Constant definition (after `def constUB`, adapter :212)

```lean
/-- Branch A (`y % 12 = 0`, so `3 ∣ y`) assembled constant.
Exact requirement from the `primeSum_lower_of_sol` proof inputs
(`overhead ≤ 113/100`, d9 log bounds) is `≈ 2.01965`; see
`drafts/spectral_branchA_p3_audit.md` §4. Margin `≈ 0.00035`. -/
def constA : ℝ := 202 / 100
```

## 2. Pure-arithmetic cutoffs (after `cutoff_19`, adapter :314)

Same shape as `cutoff_19`: exact rational difference, `ring` identity,
`linarith`. Differences recomputed exactly (Python `Fraction`):
t=19: `733691/11100000` (same as `cutoff_19`), bound
`L ≤ 22422000/733691 = 30.5605…`;
t=20: `1827/13000 = 0.140538…`, `L ≤ 26260/1827 = 14.37328…`;
t=21: `2638577/12300000 = 0.214518…`, `L ≤ 24846000/2638577 = 9.41643…`;
t=22: `1858261/6450000`, `L ≤ 13029000/1858261 = 7.01139… < 76/10`.

```lean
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

Optional same-pattern `cutoff_19_branchA : L ≤ 306/10` (difference
`733691/11100000`, RHS `202/100`; `22422000/733691 ≤ 30.6` by
`linarith`) and `cutoff_22_branchA (hL : 76/10 ≤ L) (h : … t=22 …) :
False` (difference `1858261/6450000`; `13029000/1858261 < 7.6`).

## 3. `primeSum_lower_branchA` (after `primeSum_lower_of_sol`, adapter :2656)

Copy the proof of `primeSum_lower_of_sol` (`:2600-2656`) verbatim with
exactly three changes: statement `constUB → constA` plus hypothesis
`(hA : s.y % 12 = 0)`; `unfold constUB → unfold constA`; delete the
`by_cases h3` and keep only the `3 ∣ s.y` branch, with

```lean
  have h3 : 3 ∣ s.y := Nat.dvd_of_mod_eq_zero (by omega)
  rw [ite_eq_left h3, ite_eq_left h3] at hmain
  linarith [hmain, hlogN, hlogD, hover, h2lo, h2hi, h3hi, hlog4]
```

(`omega` closes `s.y % 3 = 0` from `hA`.) Feasibility of the final
`linarith`, worst case over the supplied bounds (`overhead = 113/100`,
`log 2` at d9 lower bound — required constant
`C = overhead + (2/3)log 4 + 1/1000 + (2/3)(log 3 + 1/3000)
  - 2·slopeLB·log 2 + (23/100)log 3`, `log 4 = 2 log 2` supplied as
`hlog4`, so `log 2` coefficient is `4/3 - 2·0.73639 < 0`, worst at
`h2lo`; `log 3` coefficient `2/3 + 23/100 > 0`, worst at `h3hi`):
`C_max = 2.019654… ≤ 2.02`, margin `0.000346`. Recomputed in Python
from the d9 endpoints. `h2hi` is then unused — keep it in the list
(harmless) to minimise diff, or drop; either checks.

**Fallback if `linarith` fails** (margin is thin; do not debug by
tweaking bounds): set `constA := 203 / 100` and change §2 RHS
constants and bounds: t=20 `L ≤ 26390/1827 = 14.444…`, y-bound
`y < 2000000` (`2000000 = 2^7·5^6`, `log > 14.509` from d9);
t=21 `L ≤ 24969000/2638577 = 9.4630…`, y-bound `y < 13500`
(`13500 = 2^2·3^3·5^3`, `log > 9.510`); t=19 `L ≤ 307/10`;
t=22 still closed (`7.046 < 7.6`). Record which constant landed in
STATUS — downstream finite-check budgeting depends on it.

## 4. Spectral inequality, Branch A (refactor, adapter §6 :425-479)

`spectral_ineq_of_global` routes through the `AdapterInputs.primeSum_lower`
field, whose statement hardcodes `constUB`; the branch version cannot
reuse it as-is. Do **not** copy the 55-line proof. Generalise once:

```lean
theorem spectral_ineq_of_primeSum_lower (hg : Global Shape.Local)
    (s : Sol) (H : AdapterInputs s) {C : ℝ}
    (hlower : slopeLB * (s.t : ℝ) * Real.log s.y
        - (7 / 6 + radLossUB / (2 * (s.t : ℝ) - 1)) * Real.log s.y
        - (C - 2 / 3 * Real.log 4 - 1 / 1000 - overhead)
      ≤ primeSum (gain s)) :
    (slopeLB - 2 / 3) * (s.t : ℝ) * Real.log s.y
      ≤ (7 / 6 + radLossUB / (2 * (s.t : ℝ) - 1)) * Real.log s.y
        + C := by
  -- existing proof of spectral_ineq_of_global verbatim, except
  -- `have hlower := H.primeSum_lower` deleted (now a hypothesis)
  -- and final `linarith` unchanged (C is opaque to it).
```

Then `spectral_ineq_of_global hg s H :=
spectral_ineq_of_primeSum_lower hg s H H.primeSum_lower` (statement
unchanged, `C := constUB` inferred), and in §15 after `spectral_ineq`
(adapter :2708):

```lean
/-- Spectral inequality on Branch A with the sharper constant. -/
theorem spectral_ineq_branchA (hg : Global Shape.Local) (s : Sol)
    (hA : s.y % 12 = 0) :
    (slopeLB - 2 / 3) * (s.t : ℝ) * Real.log s.y
      ≤ (7 / 6 + radLossUB / (2 * (s.t : ℝ) - 1)) * Real.log s.y
        + constA :=
  spectral_ineq_of_primeSum_lower hg s (adapter_inputs_of_sol s)
    (primeSum_lower_branchA s hA)
```

Ordering constraint: `primeSum_lower_branchA` is in §14, after §6 —
fine, since `spectral_ineq_branchA` sits in §15. The §6 refactor must
not reference §14. No change to `AdapterInputs` structure or
`adapter_inputs_of_sol` (branch bound is stronger, but the field
keeps `constUB`; nothing downstream needs the field strengthened).

## 5. Explicit y bounds (§15, after `log_y_lt_42_of_t_eq_19`, adapter :2757)

Log-to-y step via factorable thresholds (only primes 2, 3, 5, whose
d9 bounds are in the already-imported ExponentialBounds):
`1800000 = 2^6·3^2·5^5`, d9 lower bound
`6·0.6931471803 + 2·1.0986122885 + 5·1.6094379123 = 14.4032972203
  > 144/10 > 26260/1827 = 14.37328…`;
`12800 = 2^9·5^2`, d9 lower bound
`9·0.6931471803 + 2·1.6094379123 = 9.4572004473
  > 945/100 > 24846000/2638577 = 9.41643…`.
(True optima: `y ≤ 1746788` t=20, `y ≤ 12288` t=21; the round
thresholds cost <3% / <5% of range and keep the Lean numeric step
to d9 bounds + `linarith`. Do not state the optima without an
interval proof of `log` at those points.)

```lean
theorem y_lt_1800000_of_t_eq_20_branchA (hg : Global Shape.Local)
    (s : Sol) (hA : s.y % 12 = 0) (ht : s.t = 20) :
    s.y < 1800000 := by
  have h := spectral_ineq_branchA hg s hA
  have htR : (s.t : ℝ) = 20 := by rw [ht]; norm_num
  rw [htR] at h
  have hL := cutoff_20_branchA h          -- log y ≤ 26260/1827
  by_contra hcon
  push Not at hcon                        -- 1800000 ≤ s.y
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
```

`t=21` identical with `12800`, `show (12800 : ℝ) = 2 ^ 9 * 5 ^ 2`,
`hfact : log 12800 = 9 * log 2 + 2 * log 5`, inputs `h2, h5` only,
`cutoff_21_branchA`. Likely friction points: `Real.log_pow` gives
`(↑n) * log x` with Nat cast — the trailing `norm_num; ring` (or
`push_cast; ring`) absorbs it; if `rw` leaves `log (2^6 * 3^2) + …`
association mismatched, adjust `show` to `2^6 * (3^2 * 5^5)`.
`exact_mod_cast hcon`: `hcon : 1800000 ≤ s.y` in ℕ, goal
`(1800000 : ℝ) ≤ s.y` — standard.

Optional, same pattern, near-free:
`log_y_le_of_t_eq_19_branchA … : Real.log s.y ≤ 306 / 10`
(via `cutoff_19_branchA`; improves unified `< 36` on Branch A only —
Branch B t=19 keeps `log_y_lt_36_of_t_eq_19`, do not merge statements);
`t_ne_22_branchA (hg) (s) (hA) : s.t ≠ 22` via `cutoff_22_branchA`
+ `log_y_of_sol s` (makes t=22 finite check redundant on Branch A;
do not delete that check — it also covers Branch B dispatch).

## 6. Header, axioms, check, bookkeeping

- Header STATUS block: add one line, e.g. "Branch A constant
  `constA = 202/100` with t=20 `y < 1800000`, t=21 `y < 12800`
  corollaries added 2026-12-19 (audit `drafts/spectral_branchA_p3_audit.md`)",
  only after the check passes, with the log name.
- Add to `#print axioms` block (adapter :2759+):
  `#print axioms spectral_ineq_branchA`,
  `#print axioms y_lt_1800000_of_t_eq_20_branchA`,
  `#print axioms y_lt_12800_of_t_eq_21_branchA`
  (accept: `propext, Classical.choice, Quot.sound` only).
- Check per copy, serialized, main agent only:
  `./h2_check.sh h2_spectral_bridge_full.lean drafts/check_20261219_constA_bridge.log`
  then adapter, then v2 (hg_full excluded, §0). Accept EXIT:0 +
  standard axioms. Bridge copy is the long pole (~3052 lines);
  adapter check historically ~8s per header.
- No new imports, no `AdapterInputs` change, no statement changes to
  existing theorems except the §4 refactor (proof-only; verify
  `spectral_ineq_of_global` statement byte-identical after edit).
- After green: STATUS + OBLIGATIONS same turn (new corollaries,
  which constant landed if fallback used, hg copy status); plan/README
  height ranges for t=20/21 updated to `y < 1800000` / `y < 12800`
  on Branch A. Do not write "t=20/21 knocked out" — audit §5: height
  bounds only, `F(17), F(18) < 0` untouched by this patch.

## Friction footer

- Slowed by: four adapter copies with drifting line offsets — plan
  gives anchor greps + per-copy offsets instead of trusting one
  copy's lines. `cutoff_19` pattern made §2 mechanical once exact
  fractions were recomputed; audit's decimal table alone was not
  enough to write Lean (needed `1827/13000`, `2638577/12300000`).
- Guessed: `linarith` closes §3 at margin `0.000346` (verified
  arithmetically against d9 endpoints, not by running Lean);
  `Real.log_pow` cast shape in §5 `hfact`; `omega` for `s.y % 3 = 0`.
  Fallback constant pre-registered in §3 so a failure is a
  one-line change, not a redesign.
- Rule that would help: constant/cutoff audit drafts should ship
  exact rational differences and bounds (not only decimals) and a
  factorable-threshold y bound with its d9 margin, so the Lean
  patch plan is transcription, not recomputation.
