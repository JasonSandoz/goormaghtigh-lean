# Round 9 — Computational Mathematician: odd–odd LTE ingredients, gap-two brute force, checker-time estimate

Computation is hypothesis generation / sanity check, never proof. No Lean
checks were run (coordinator owns checks); §3 uses only existing logs,
mtimes, and recorded timings.

- Script: `lab/round9-computational.py` (492 lines), log:
  `lab/round9-computational.log` (140 lines). Exit code **0**, elapsed 3.1 s.
  Exit 0 means every claim that is supposed to hold held on the grids below;
  two expected-false items (naive `p=3` bound, printed `3h_j` formula) were
  counted, not treated as failures.

## Headline

1. **No counterexample to any LTE ingredient.** `v_p(W_ℓ)=v_p(ℓ)` for
   `p≥5`, the `p=3` form with base term, the exact lemma
   `v_p(W_{pm})=v_p(W_p)+v_p(m)`, quotient formula, Taylor congruence, and
   both quotient-valuation cases all held on every grid below (tens of
   thousands of cases).
2. **One design slip found (constant factor, conclusion unaffected):** the
   closed form printed in `lab/round8-outside.md:245`,
   `3h_j = (-1)^(j+1)(2j+1)j(j+1)`, is **false for every `j≥1`** — it is
   missing a factor 2. Correct: `3h_j = 2(-1)^(j+1)(2j+1)j(j+1)`
   (51/51 for `j=0..50`; e.g. `j=1`: `h_1=4`, `3h_1=12`, printed RHS `6`;
   `j=2`: `h_2=-20`, `3h_2=-60`, printed RHS `-30`). The step it feeds —
   `p∣h_j` for `p≥5`, `p∣2j+1`, since `p∤3` — is unchanged (the extra 2 is
   also coprime to `p`). Fix the constant before formalizing; do not
   formalize the printed form.
3. **Gap-two brute force:** no collisions, `t=1..500`, lengths `3..15`;
   parity claim confirmed on all values.
4. **Merged package checker time: ≈3 min estimated, fits 30 min with
   ~10× margin** even under pessimistic assumptions (§3). Memory (7 GB)
   cannot be verified from logs — flagged, not asserted.

## 0. Definitions used (reconstruction, and a notation warning)

From Round 8 Outside §2.1 / Pure §A.6, unambiguous:

- `(U_0,V_0)=(1,1)`,
  `(U_{k+1},V_{k+1}) = ((2t+1)U_k + 2(t+1)V_k, 2tU_k + (2t+1)V_k)`.
- For odd `ℓ`: `A_ℓ = U_{(ℓ-1)/2}`, `W_ℓ = V_{(ℓ-1)/2}`.
- Application: `y≥3` odd, `x=y+2`, `2t=(y-1)(y+2)`, so `t+1=y(y+1)/2`;
  `p` odd prime, `p∣y`, hence `p∣t+1`.
- `chebG s j` via `chebPair s 0=(1,4s+1)`, step `(a,b)↦(b,(4s+2)b-a)`;
  `chebH`: `h_0=0, h_1=4, h_{j+1}=4g_j-2h_j-h_{j-1}`, `g_j=chebG(-1,j)`.

**Notation warning:** two different `t`s circulate. In the LTE design `t`
is the Pell parameter above (`t=(y-1)(y+2)/2`); in the gap-two brute force
(and `gap2.lean`) bases are `2t+1, 2t+3`, i.e. `y=2t+1`. To cover both
readings of "t up to 200" I tested the LTE claims on (a) Pell-`t=1..200`
with every odd prime `p∣t+1`, and (b) the actual parametrization
`y` odd `3..401` (Pell-`t` up to 80,600) with every prime `p∣y`.

## 1. LTE design ingredients

### 1a. Pair infrastructure
- Invariant `tU_k²+1=(t+1)V_k²`: `t=1..200, k=0..25`, 5,200 cases. ✓
- Congruence `U_k≡(-1)^k`, `V_k≡(-1)^k(2k+1) (mod t+1)`: 5,200 cases. ✓
  (Hence `W_ℓ≡(-1)^((ℓ-1)/2)·ℓ (mod p)`, separately checked: 7,046 cases.)
- `s+1` identity, `s=t·A_m² ⇒ s+1=(t+1)W_m²`: `t=1..200`, odd `m=1..51`,
  5,200 cases. ✓

### 1b. Quotient formula (Outside §2.2, "the only real lemma")
`W_{(2j+1)m} = W_m · chebG(t·A_m², j)`: `t=1..50` plus `t=3827` (the
`y=87` case), odd `m=1..15`, `j=0..10` (`ℓ≤315`): **4,488 cases, all
exact.** ✓ (Outside reported spot checks at 4 values of `t`; this is the
wide version.)

### 1c. Taylor step (Outside §2.3)
- `chebG(-1,j)=(-1)^j(2j+1)`, `j=0..50`: 51/51. ✓
- `3h_j` closed form: **printed form false, corrected form true** — see
  Headline 2. This is the one place the written design is wrong; it does
  not propagate (`p∣h_j` still follows for `p≥5`).
- Taylor congruence `chebG(s,j) ≡ g_j + h_j(s+1) (mod (s+1)²)`:
  generic `s=-20..50, j=0..25` plus applied `s=t·A_m²`
  (`t=1..50`, odd `m≤15`, `j≤10`): 6,246 cases. ✓

### 1d. Main valuations, generic Pell-`t` grid
`t=1..200`, every odd prime `p∣t+1` (primes from 3 to 199 occur), odd
`ℓ=1..51`:

| claim | cases | result |
|---|---|---|
| `p≥5`: `v_p(W_p)=1` (base) | 204 | all ✓ |
| `p≥5`: `v_p(W_ℓ)=v_p(ℓ)` | 5,304 | all ✓ |
| `p=3`, `3∣ℓ`: `v_3(W_ℓ)=v_3(W_3)+v_3(ℓ/3)` | 603 | all ✓ |
| `p=3`, `3∤ℓ`: `v_3(W_ℓ)=0` | 1,139 | all ✓ |

`v_3(W_3)` distribution over the 67 values `t≤200` with `3∣t+1`:
`{1:44, 2:16, 3:4, 4:2, 6:1}` — base term genuinely exceeds 1 in 23/67
cases, so carrying it is not optional.

### 1e. Exact lemma, extended range
`v_p(W_{pm}) = v_p(W_p) + v_p(m)`: `t=1..200`, `p∣t+1` odd prime, odd
`m`, `pm≤501`: **10,047 cases** (`p=3`: 5,628; `p=5`: 2,000; `p=7`: 1,008;
rest spread to `p=199`), all ✓. Note this includes `p∤m` and `m=1`, i.e.
the lemma as stated needs no `p∣m` hypothesis.

### 1f. Quotient valuations (the step the proof actually iterates)
`Q_m = W_{pm}/W_m` (exact division checked), `t=1..200`, odd `m=1..51`,
`pm≤501`:

| case | cases | result |
|---|---|---|
| `p≥5`: `v_p(Q_m)=1`, and `Q_m≡±p (mod p²)` | 3,179 | all ✓ |
| `p=3`, `3∣m`: `v_3(Q_m)=1` | 603 | all ✓ |
| `p=3`, `3∤m`: `v_3(Q_m)=v_3(W_3)` | 1,139 | all ✓ |

### 1g. `p=3` auxiliary claims (Outside §2.4)
`t=1..200`, `3∣t+1`, odd `m=1..51` unless noted — all ✓:
`W_3=4t+1`; `Q_m=4(t+1)W_m²-3` (1,742); `3∣m⇒3∣W_m` (603);
`3∤m⇒W_3∣W_m²-1` (1,139) and `Q_m=W_3(1+4(t+1)z)` with bracket `≡1 mod 3`
(1,139); `V_{k+3}≡-V_k (mod W_3)`, `k=0..27` (1,876);
`V_k≡±1 (mod W_3)` for `k≠1 mod 3`, `k=0..30` (1,407).

### 1h. `y`-parametrized grid (actual use case)
`y` odd `3..401`, `2t=(y-1)(y+2)`, every prime `p∣y`, odd `ℓ=1..51`:
`p≥5` base `v_p(W_p)=1` (255), `v_p(W_ℓ)=v_p(ℓ)` (6,630), `p=3` LTE form
(603), `v_3=0` off multiples (1,139) — all ✓. Exact lemma extended
(`pm≤501`): 10,205 cases, all ✓.

### 1i. Naive bound and `y=87`
Naive `v_p(W_ℓ) ≤ v_p(ℓ)+1` (and a fortiori `v_p(W_ℓ)=v_p(ℓ)` at `p=3`):
**false, only at `p=3`** — 63 failures in the `t≤200` grid, 63 in the
`y≤401` grid, 0 at any `p≥5` (there equality `v_p(W_ℓ)=v_p(ℓ)` holds).
Smallest generic-`t` example: `t=20, ℓ=3`: `v_3(W_3)=4 > v_3(3)+1=2`.
Smallest `y` example: `y=33, ℓ=3`: `v_3(W_3)=3`. (Smallest `y` with
`v_3(W_3)≥2` at all: `y=15`.)

`y=87` spotlight, as recorded: `t=3827`, `W_3=4t+1=15309=3⁷·7`,
`v_3(W_3)=7` vs naive bound `2`. With base term carried, LTE holds:
`v_3(W_ℓ)=7,8,7,7,9,8,7` for `ℓ=3,9,15,21,27,45,51`, matching
`v_3(W_3)+v_3(ℓ/3)` exactly. Wider scan (`y` odd multiple of 3,
`y≤2001`, 334 values): max `v_3(W_3)` is `7` at `y=87` (next `6` at
`y=1545`); `v_3(W_3)≥2` for 111/334 values. So `y=87` is the extreme in
range but large base valuation is common, not a freak case.

### 1j. Hypothesis necessity (sanity, not a counterexample)
Dropping `p∣t+1`: `t=1..50`, odd prime `p≤47`, `p∤t+1`, odd `ℓ≤51`:
`v_p(W_ℓ)≠v_p(ℓ)` in 2,025/16,796 cases (first: `t=1,p=3,ℓ=3`,
`v_3(W_3)=0≠1`). The hypothesis is load-bearing, as the design assumes.

**Verdict on §1:** the elementary LTE design is numerically sound in every
ingredient, including the two delicate points (Taylor quotient valuation
at `p≥5` for *every* odd `m`, and the `p=3` split). Only repair needed:
the factor 2 in `3h_j`. This is evidence for the design, not a proof of
any step.

## 2. Gap-two brute force

Bases `(2t+1, 2t+3)`, `t=1..500` (bases `3..1001` vs `5..1003`), lengths
`3..15` on both sides: 84,500 cross-base comparisons, **zero collisions**
(exact big-integer repunits). Odd–odd subgrid widened to `t=1..2000`, odd
lengths `3..15`: zero collisions.

Parity claim: `R_n(b) mod 2 = n mod 2` for odd `b` checked on all 13,000
values in the main grid, 0 violations. So any collision would need equal
length parity; mixed-parity length pairs are excluded by parity alone
(the computation confirms the instances; the general fact is the term
count). Expected result, confirmed — no surprise solutions hiding in
range, and nothing here substitutes for the odd–odd proof.

## 3. Merged-package checker-time estimate

Package (per brief): fencepost 379, runge2 1025, abc2 1012, gap2 235,
jacobi257 178, jacobi205 175, chunk1 174 (script count; brief said 173),
pell1 174 — **3,352 lines total, ≈3,345 merged** (one `import Mathlib`
instead of eight). All eight files: single `import Mathlib`, declarations
inside one distinct namespace each (`GoormaghtighFencepost`, `…Runge`,
`…Abc`, `…GapTwo`, `…Jacobi257`, `…Jacobi205`, `…Chunk1`, `…Pell`)
spanning to end of file — so concatenation with namespaces retained has
no obvious name-collision obstruction. Every existing `.log` greps to
0 `error`, 0 `sorry` (script-verified).

Basis for timing: no log records durations, so I used
`mtime(.log) − mtime(.lean)` per file (check presumably started after
last edit, log written at end — this *overstates* check time by any idle
gap), cross-checked against the one recorded whole-file time:

| file | lines | mtime delta |
|---|---|---|
| fencepost | 379 | 24.8 s |
| runge2 | 1025 | 41.1 s (record: whole file 41.5 s ✓ consistent) |
| abc2 | 1012 | 43.0 s |
| gap2 | 235 | 18.8 s |
| jacobi257 | 178 | 11.9 s |
| jacobi205 | 175 | 11.8 s |
| chunk1 | 174 | 51.2 s (suspect: idle gap; smallest file, largest delta) |
| pell1 | 174 | 22.7 s |
| **sum** | **3,352** | **225.3 s** |

Merged estimate: sum minus 7 imports. Import baseline on record is 6.8 s
(bench13, `import Mathlib.Tactic`; full `import Mathlib` from cached
oleans is the same order — jacobi files check end-to-end in ~12 s
including it). At 5–10 s/import: **155–190 s ≈ 2.6–3.2 min**. Even with
*no* import saving and a checker 3× slower than this machine:
676 s ≈ 11.3 min. **Fits the 30-min limit with roughly 3–10× margin**
under every variant tried. Adding the Phase A odd–odd chunk (est.
250–350 lines LTE + 150–190 assembly) at the package's observed
~15 lines/s worst-file rate adds ≲35 s — immaterial to the limit.

Dominance: runge2+abc2 = 84.1 s of 225.3 s (37%); no single file
dominates. The `decide +kernel` work is *not* separately measurable from
logs, and the record says runge2's `discrOdd` checks (`Icc 2 128`,
`Icc 2 512`, `Icc 3 2048`) were "cheap" inside its 41.5 s whole-file
time — do **not** extrapolate bench13's ~12 s kernel time (repunit form,
`Icc 3 512`) to runge2; formulation changed the cost. 5 `decide +kernel`
occurrences in runge2 (3 finite checks + 2 small), 0 elsewhere.

Uncertainty / flags:
- Mtime deltas are upper-bound-flavoured, not measured durations; only
  runge2 is anchored (41.1 vs recorded 41.5 s). True merged time is
  plausibly *less* than 3 min (chunk1's 51.2 s is almost surely mostly
  idle).
- **Memory (7 GB) cannot be estimated from logs** — no memory data
  anywhere. Reasoning only: elaboration is sequential, peak should be
  ~max single file (runge2/abc2) plus the accumulated environment of
  3,352 lines, with the Mathlib environment itself dominating; nothing
  in the package (no `native_decide`, kernel decide ranges ≤2048) looks
  like a memory risk. This is an argument, not a measurement — if the
  checker reports peak RSS on a trial merge, record it.
- Assumes prebuilt Mathlib oleans and the same Lean pin as the scratch
  checks; a cold Mathlib build would blow any limit and is presumably
  not the checker's model.
- Optional saving, not counted: abc2 already contains a copy of chunk1's
  API/case35, so chunk1 is partly duplicated work in the merge (~up to
  its delta); keeping it is harmless at this margin. Keep namespaces
  distinct when merging; retain `set_option maxRecDepth 10000 in` on
  runge2's three finite checks.

## Bottom line for the coordinator

- LTE design: proceed; fix `3h_j` factor 2 in the design doc before
  anyone formalizes from it. No other ingredient showed any numerical
  resistance, including `p=3` at `y=87` and quotient valuations for all
  odd `m`.
- Brute force: clean, as expected; parity confirmed.
- Package: merge-and-check is a ~3-minute proposition against a 30-minute
  limit; time is not a reason to trim files. Memory is the only
  unmeasured quantity.
