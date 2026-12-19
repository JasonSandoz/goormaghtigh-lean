# Wave 13 — C19 y-bound corollary adapted to actual adapter names

Date: 2026-12-19. Draft: `drafts/h2_wave13_c19_ybound.lean.txt`.
**No Lean run** (coordinator serializes checks), no commit.
Arithmetic below recomputed exactly with rational arithmetic
(`fractions`) and 50-digit floats for the score values; sources
read as plain text: `h2_spectral_adapter.lean` (§3 constants,
§4 `cutoff_22/23`, §6 `spectral_ineq_of_global`, §12
`score_lower`, §15 `spectral_ineq`), `drafts/h2_spectral_hg_v2.lean.txt`
(same adapter body, `Sol` with `20 ≤ y`, tail `hg_proved`),
`drafts/h2_wave12_audit_q174.md` (score formula / q=1.74 audit).

## Name mapping (the point of the adaptation)

`localScore`, `qParam`, `sigmaPlus` do not exist in the adapter
and are not used. Actual names used by the draft:

| role | actual name | where |
|---|---|---|
| slope lower bound | `slopeLB = 73639/100000` | adapter §3 |
| radical-loss upper bound | `radLossUB = 34032/10000` | adapter §3 |
| assembled constant | `constUB = 235/100` | adapter §3 |
| score lower bound | `score_lower : 1 ≤ c → slopeLB*c - radLossUB/(2*c-1) ≤ Shape.score (7/4) (Real.log (4/3)/4) c (c-1)` | adapter §12 |
| spectral inequality | `spectral_ineq (hg) (s) : (slopeLB - 2/3)*t*log y ≤ (7/6 + radLossUB/(2*t-1))*log y + constUB` | adapter §15 (of `spectral_ineq_of_global`, §6) |
| `hg` discharge | `hg_proved : Global Shape.Local` | hg_v2 tail, root namespace |
| solution slice | `GoormaghtighH2Spectral.Sol` (`20 ≤ y` in hg_v2; `2000 < y` in adapter — corollary works for either) | §1 |
| cutoffs | `cutoff_22`, `cutoff_23` are `private`, bound `t` given `log y`; **not used** — draft is the dual fixed-`t` arithmetic | adapter §4 |

Staging: append verbatim after hg_v2's tail (preferred, zero new
imports), or import the coordinator-staged hg_v2/adapter module
(no module name invented in the draft) keeping its two `open`
lines. On adapter-only staging, delete the draft's §5
(`hg_proved` block); §§1–4 need only `spectral_ineq`,
`score_lower`, and the three constants.

## Claim 1: `score(19,18) ≥ 13.894` — TRUE, margin ≈ 0.008

`score(q,σ,c,d) = 2(K√(d(2c−d)) − c)/(q−1)`,
`σ = log(4/3)/4`, `K = (4/3)^(−1/8)·√q` (wave-12 audit §1).
At `(c,d) = (19,18)`:

- exact, `q = 7/4`: `13.901977184489183…`
- exact, `q = 1.74`: `13.902599030819800…` (not needed; adapter
  is hardcoded `7/4` and already suffices)
- adapter `score_lower` at `c = 19` (what the draft proves from):
  `slopeLB·19 − radLossUB/37`
  `= 1399141/100000 − 2127/23125`
  `= 51427897/3700000 = 13.899431621621622…`
  `≥ 13.899 > 13.894`, margin over the claim `0.00543162…`.

Draft: `c19_score_19_18_ge_sharp` (`≥ 13899/1000`),
`c19_score_19_18_ge` (claimed `13894/1000`, verbatim), plus
`c19_score_19_18_ge_weightLog` in `gain`'s spelling
`Shape.hex.weightLog true`. The last is the draft's only
simp-normal-form risk (`simpa [Shape.weightLog]`, the same step
`gain_active_lower_ne_three` uses to identify
`weightLog true = log(4/3)/4`); if it fails at the serialized
check, delete it — nothing else uses it. The score lemmas are a
cross-check, not load-bearing for the y-bound.

## Claim 2: surplus `≥ 3/50` — TRUE, exact surplus `0.06609828…`

Surplus of `spectral_ineq` at `t = 19` (coefficient of `L = log y`
moved to one side), exact rational arithmetic:

```
(slopeLB − 2/3)·19        = 397423/300000   = 1.324743333333333…
7/6 + radLossUB/37        = 174637/138750   = 1.258645045045045…
surplus = difference      = 733691/11100000 = 0.066098288288288…
                          ≥ 3/50 = 0.06     (margin 0.00609828…)
```

Equivalently `surplus = (slopeLB·19 − radLossUB/37) − 38/3 − 7/6`,
i.e. score-lower-bound minus Archimedean `(2/3)·19` minus
`N`/`D`-cost `7/6`. Through the crude claimed score bound alone:
`13.894 − 38/3 − 7/6 = 91/1500 = 0.060666… ≥ 3/50` (margin
`0.000666…`) — so the claim chain is consistent, just lossy.

Draft: `c19_surplus_eq`, `c19_surplus_ge`,
`c19_surplus_ge_of_score_claim`.

## Claim 3: C19 `log y ≥ 42` impossible — TRUE; sharper bound `log y ≤ 35.553…`

`spectral_ineq` at `t = 19` rearranges to
`surplus · L ≤ constUB = 235/100`, i.e.

```
L ≤ (235/100) / (733691/11100000) = 26085000/733691
  = 35.55311432196933…
```

Hence `L ≤ 35.56`, `L < 36`, and a fortiori `¬ 42 ≤ L`.
Margins (`surplus·L₀ − 2.35`): at `L₀ = 35.56`, `+0.00045513…`;
at `36`, `+0.02953837…`; at `42`, `+0.42612810…`. (At `35.55`
the margin is `−0.00020585…`, so `35.56` is the tightest
2-decimal bound from these rounded constants; exact-constant
`q = 7/4` bound is `L ≤ 34.854…`, wave-12 audit §2 — not what
the checked constants prove.)

Crude chains for comparison: surplus `3/50` alone gives
`L ≤ 235/6 = 39.166…`; claimed score `13.894` alone gives
`L ≤ 3525/91 = 38.736…`. Both kill `42`; the draft proves the
exact-constant bound instead. Numeric gloss (not formalized):
`y < e^35.56 ≈ 2.89e15`, exact form `y ≤ e^35.5531… ≈ 2.76e15`,
matching wave-12's rounded-constants `2.76e15`.

No `y % 36 = 20` hypothesis is needed: every `Sol` with `t = 19`
on the whole hg_v2 slice (`20 ≤ y`, `4 ∣ y`, `y % 12 ∈ {0,8}`)
satisfies the bound. Draft includes a `y % 36 = 20` wrapper
(`c19_log_y_lt_36_of_y_mod_36`, hypothesis unused) purely as an
interface convenience.

Draft theorems: `c19_L_le_exact` / `c19_L_le_35_56` /
`c19_L_lt_36` / `c19_not_L_ge_42` (bare-real arithmetic),
`c19_log_y_le_exact_of_global` / `c19_log_y_lt_36_of_global` /
`c19_not_log_y_ge_42_of_global` (conditional only on `hg`), and
unconditional `c19_log_y_le_exact` / `c19_log_y_le_35_56` /
`c19_log_y_lt_36` / `c19_not_log_y_ge_42` via `hg_proved`.
`#print axioms` lines included for the main ones; expected
standard-3 (`propext`, `Classical.choice`, `Quot.sound`) once
checked, since everything is `norm_num`/`linarith` over
`spectral_ineq`/`score_lower`/`hg_proved`.

## Check risks (for the serialized check)

1. `c19_score_19_18_ge_weightLog`: `simpa [Shape.weightLog]`
   normal form (see above). Deletable.
2. `c19_L_le_exact`: `linarith [h]` after unfolding the three
   constants in `h` — relies on `linarith`'s `ring_nf`
   preprocessing normalizing `(34032/10000)/(2*19−1) * L` etc. to
   a rational coefficient times `L`. Fallback if it fails:
   `norm_num at h` before `linarith`, or derive `key` from
   `c19_surplus_eq` by `nlinarith`-free rearrangement.
3. `exact_mod_cast ht` for `(s.t : ℝ) = 19`: routine.
4. Everything else is rational `norm_num` / `linarith` with the
   margins above; no `sorry`, no new imports, no `import Mathlib`.

## Bottom line

All three claims verify against the actual adapter constants,
and the draft proves strictly more than claimed at the checked
`q = 7/4`: `score(19,18) ≥ 13.899`, surplus
`= 733691/11100000 ≈ 0.06610 ≥ 3/50`, and at `t = 19`,
`log y ≤ 26085000/733691 ≈ 35.553` (so `log y < 36`, killing
`log y ≥ 42` with margin `0.426` in the inequality). Status:
UNCHECKED draft, serialized Lean check owed; not a closure of
C19 (finite range `y ≲ 2.76e15` remains), just the y-bound
corollary in adapter names.
