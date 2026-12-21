# t16–t18 sequential reprice after t15 — conditional on Lmax_t15 (H2 swarm44 4/10)

Date: 2026-12-20. Scope: this file only. No Lean/git/CAS run by
author; nothing committed/pushed/submitted without Jason approval.
**Planning only; this sheet authorises no run.** Main agent owns the
serial slot (one heavy CAS at a time, Lean checks main-only
serialised); Jason owns any cap/N increase.

**Verdict: no t16/t17/t18 diag N is launchable yet. Each is priced
only when its predecessor diag lands, by the sequential rule
`N_diag(next) = ceil10(T_next + 1.3·(e_next/e_prev)·Lmax_prev)`
(`cond2_remaining_queue.md` §2), substituting the measured
per-stage-maximum Lmax over both stability trees. The first
substitution is conditional on the t15 diag (queued N=3460/3470,
`drafts/t15_diag_queue_exact.md`; at writing only
`drafts/halving_t15_toy_v7_20261220.log` START exists, no t15
diag RESULT/Lmax on disk). Stale t11-anchored N=7670 (t16) /
8170 (t17) / 8660 (t18) and veto-era ceilings 10000/11000 must
not be launched (§4). t16/t17 additionally sit behind the iso
gate (§3); if it is undis-charged at t16's turn, t18 leapfrogs
both stars and is priced directly off t15 (§2, branch B).**

Labels with every number below, same sentence: **GRH-conditional**
(certifyMode=0/certifyResult=0 on the t15–t18 v3 exports),
Stage-1/halving diag, not true-Ann; cond1=1 quoted only with
s=kerDim and isoUsed: t15 s=5, isoUsed=0, kerDimUpper=5, slack=7;
t16 s=3, **isoUsed=2**, kerDimUpper=5, honest slack=8; t17 s=5,
**isoUsed=2**, kerDimUpper=7, honest slack=7; t18 s=11,
isoUsed=0, kerDimUpper=11, slack=4. A diag/prod PASS upgrades
none of these; GRH removal, Coleman true-Ann, theory
identification and Lean wiring remain owed per curve.

## 0. Inputs (verified from disk at writing)

| curve | e=2t−1 | T=4t+8 | g | thr | s=kerDim | isoUsed | kerDimUpper | excl 2^s−2 | toy/calib N |
|---|---|---|---|---|---|---|---|---|---|
| t15 (anchor) | 29 | 68 | 14 | 12 | 5 | 0 | 5 | 30 | 190 |
| t16 | 31 | 72 | 15 | 13 | 3 | 2 | 5 | 6 nominal | 200 |
| t17 | 33 | 76 | 16 | 14 | 5 | 2 | 7 | 30 nominal | 210 |
| t18 | 35 | 80 | 17 | 15 | 11 | 0 | 11 | 2046 | 220 |

Sources: `drafts/t{15,16,17,18}_selmer_fast_v3.json` (cond1=true
each), tabulated in `drafts/cond2_remaining_queue.md` §1;
t16/t17 exclusions are nominal (bare kerDim) and not runnable
shapes until §3 fixes the true kernel. Measured loss anchors so
far: t11 Lmax=3958 (conditioning outlier), t12=1896, t14=2426
(diag N=2800, ≤694s; prod Lmax=2425 benign). t15 diag price
3460 = ceil10(68 + 1.3·(29/27)·2426), loss budget 3392, central
L̂(t15)=(29/27)·2426≈2606 (`drafts/next_slots_after_t14diag.md`
§2). Depth 4 assumed throughout (measurement, not claim);
a deeper tree or constancy split reprices everything downstream
before the next row runs.

## 1. What "Lmax_t15" must mean before any substitution

Substitute only a landed diag measurement: RESULT
`stoll_q t=15 s=5 cond2=1 tag=q_computed … N=3460/3470 stable=1
constancy=mod4 calib=1 GRH=1 isoUsed=0` + EXIT:0 + Q-verifier
ok=1, with Lmax = max over **both** stability trees of the
per-stage maxima (halve / Q+D0 / pairing / cert), recorded by
stage in the fold-in. Diag is pricing data only, never quoted
as prod, no cond2 claim from the diag alone.

Non-substitutable outcomes (stop-and-report, no downstream N
inherits a number): EXIT:4 saturated (censored loss — extract
hidden loss by the saturated rule, retry only under a fresh
reprice sheet, N ≥ ceil10(3/2·3460)=5190 or worst reps alone,
fresh main/Jason decision); EXIT:124 cap expiry; stable=0;
constancy split; missing RESULT regardless of EXIT. In every
such case §§2–3 stay conditional and the stale-N warnings of §4
remain in force. Never trim the 1.3 factor post hoc to fit a
ceiling (t12 sheet §2 rejection stands), and never widen the
benign tolerance after seeing Lmax.

## 2. Sequential reprice formulas (conditional; substitute in order)

### Branch A — iso discharged, serial order t15 → t16 → t17 → t18

```text
N_diag(t16) = ceil10(72 + 1.3·(31/29)·Lmax_t15) = ceil10(72 + 1.38966·Lmax_t15)
N_diag(t17) = ceil10(76 + 1.3·(33/31)·Lmax_t16) = ceil10(76 + 1.38387·Lmax_t16)
N_diag(t18) = ceil10(80 + 1.3·(35/33)·Lmax_t17) = ceil10(80 + 1.37879·Lmax_t17)
```

Each step substitutes only the immediately preceding **measured**
diag Lmax — t17 is not priced off t15 once t16 has run, and t18
is not priced off t15/t16 once t17 has run. If a measured Lmax
pushes a formula above that curve's old ceiling reference
(t16 10000, t17 11000, t18 none on record), that row needs its
own Jason machine-commitment decision recorded in its START
header before launch; the formula value governs, not the ceiling.

### Branch B — iso undis-charged at t16's turn: t18 star-defer leapfrog

```text
N_diag(t18) = ceil10(80 + 1.3·(35/29)·Lmax_t15) = ceil10(80 + 1.56897·Lmax_t15)
```

t16/t17 rejoin behind t18 and are then priced off the most
recent measured diag at their turn (t18 if it landed):
`N_diag(t16) = ceil10(72 + 1.3·(31/35)·Lmax_t18)` only if main
explicitly re-anchors backwards in degree — otherwise retain the
t15-anchored branch-A formula for t16 and price t17 off t16.
Do not silently mix anchors; the START header must name the
anchor curve, its Lmax, and the formula (see Friction).

### Prod pricing (each curve, from its own diag only)

```text
Np(t16) = ceil10(72 + Lmax_t16 + 15)    pair Np/Np+10
Np(t17) = ceil10(76 + Lmax_t17 + 15)    pair Np/Np+10
Np(t18) = ceil10(80 + Lmax_t18 + 15)    pair Np/Np+10
```

Pre-registered acceptance, fixed before seeing any Lmax:
`Lmax_prod ≤ Lmax_diag + 15`, `min_abs_prec ≥ T` at every node,
Y/depth/vec/stable matching diag, Q-verifier ok=1 same slot.
Prod is never auto-queued from a diag EXIT:0; it is a new sheet
+ main/Jason decision. Central forecasts (1.3 removed) are for
lane budgeting only: L̂(next) = (e_next/e_prev)·Lmax_prev,
Np̂ = ceil10(T_next + L̂ + 15).

### Illustrative substitutions (scenarios, NOT prices)

Conditional on hypothetical landed Lmax_t15 values spanning the
measured landscape (t12-like 1896, t14-like 2426, central 2606,
budget-max 3392):

| Lmax_t15 | N_diag(t16) branch A | N_diag(t18) branch B direct |
|---|---|---|
| 1896 | 2710 | 3060 |
| 2000 | 2860 | 3220 |
| 2426 | 3450 | 3890 |
| 2606 (central L̂) | 3700 | 4170 |
| 3000 | 4250 | 4790 |
| 3392 (t15 budget max) | 4790 | 5410 |

Reading: even a budget-max t15 loss prices t16/t18 far below the
stale 7670/8660. The stale values would only be reached at
Lmax_t15 ≈ 5468 — impossible inside the t15 diag budget 3392 —
so on any landed t15 diag, launching a stale N is a pure
overshoot. Wall warning: t14 at N=6680 cap-expired >1800s while
N=2800 landed ≤694s; overshoot is the dominant wall cost, not
insurance. Caps stay toy/calib 600s outer / `--gp-timeout 300`,
diag/prod 1800s / `--gp-timeout 600`, guard 10, depth-cap 40
(FAIL cap, not target) unless main/Jason re-register them in
the queue sheet for that row — t18 (e=35, s=11, 2046 exclusions)
needs its cap/memory pre-registered before staffing, since it
has no ceiling on record. Expiry = record + diagnose, never
silently extend in-slot.

## 3. Iso gates t16/t17 (blocking, independent of N)

t16 and t17 each carry 2 iso-completion rows at v=2
(isoUsed=2; kerDimUpper=5/7 vs thresholds 13/14 — not
threshold-critical, but kernel-exactness-critical: a diag on the
with-iso kernel prices a kernel possibly smaller than true
Selmer, the direction that voids cond2). **No t16/t17
toy/calib/diag/prod at any N until one of:**

- **Route A** (preferred, `drafts/iso_routeA_t16t17_plan.md`):
  exact square cert replaces both rows (candidate budgets
  t16 ≤120 tests, t17 ≤63 tests, one CAS slot per curve,
  toy-validate the exact test first, stop at span target, no
  Route-B chaining); then re-export, verifier replacement patch
  landed (else Route A rows fail verification by construction),
  cond1 re-earned on the re-export with isoUsed=0 and recomputed
  kerDim/kerDimUpper quoted. §0 s=3/s=5 shapes, nominal
  exclusions 6/30 and toy N=200/210 are then rechecked against
  the recomputed kernel before staffing (the §2 N formula is
  degree-driven and expected to stand; exclusions/reps may move).
  Partial discharge (1 row): isoUsed=1, quote
  kerDimUpper=kerDim+1, gate remains closed.
- **Route C**: B2a justification accepted by main in writing,
  recorded in the START header; quotes keep kerDimUpper=5/7
  forever, never bare kerDim, and isoUsed=2 travels in every
  claim sentence.

**Star-defer:** if iso is undis-charged when t16's turn comes,
t18 (isoUsed=0, critical-path) leapfrogs both stars per §2
branch B — never block the lane on a star, never staff Route A
under time pressure to unblock it. Route A slots are CAS and
serialise with the halving lane (one heavy CAS at a time).
t15/t18 have no iso gate (isoUsed=0); t15's norm-audit landing
discharge is a t15 START-header item, not a t16–t18 gate, but
"t15 norm-audit owed" travels with t15 quotes until recorded.

## 4. Stale-N warnings (do not launch, do not quote as prices)

| stale N | curve | source | why void |
|---|---|---|---|
| 7670 | t16 diag | `cond2_remaining_queue.md` §3 | t11-anchored (L=3958 outlier); superseded row-by-row by §2 rule |
| 8170 | t17 diag | `cond2_remaining_queue.md` §3 | same |
| 8660 | t18 diag | `cond2_remaining_queue.md` §3 | same; also no ceiling/cap pre-registration on record |
| 10000 | t16 | `t16_halving_diag_pricing.md` | veto-era ceiling, reference only |
| 11000 | t17 | `t17_halving_diag_pricing.md` | veto-era ceiling, reference only |
| 5930 / 6320 / 6700 | t16/t17/t18 prod | `cond2_remaining_queue.md` §3 Np̂ | t11-anchored forecasts; prod priced from own diag only (§2) |
| 7180 / 9000 | t15 diag | queue §3 / `t15_halving_diag_pricing.md` | already superseded by 3460; listed so the pattern is not repeated downstream |

Any sheet, status cell or START header still carrying these
values for t16–t18 is stale pending the §2 substitution; main's
fold-in of the t15 diag should flag t16–t18 cells "stale pending
reprice" in the same pass (per `t15_diag_queue_exact.md` §4
bookkeeping), and each subsequent diag fold-in reprices exactly
one next row. A skim-launch of a stale N risks the t14@6680
failure mode: cap-expiry in the second stability tree returning
a censored loss that prices nothing.

## 5. Launch checklist pointer (per row, when its turn comes)

Queue sheet for the row must pin: driver/helper/Q-verifier and
Selmer JSON sha256 (drift = stop + reprice; toy/calib rerun
mandatory on new driver sha), anchor curve + Lmax + formula in
the START header, iso discharge ref (t16/t17) or isoUsed=0
(t18), GRH-conditional + s/kerDim/isoUsed/kerDimUpper +
diag-not-prod + Stage1-not-trueAnn labels, reqFree checked,
main-held foreground, stop at first nonzero EXIT, new dated
log/export names never overwriting. Test elements echoed
verbatim from the JSON, never re-selected; never hand-edit
cond1. Full checklist: `cond2_remaining_queue.md` §5.

## Friction footer

- Slowed by: t15 Lmax does not exist yet (toy START only), so
  this sheet is necessarily conditional; three generations of
  t16–t18 N (veto ceilings, t11-anchored table, sequential rule)
  coexist on disk and every headline number had to be checked
  against its anchor before use.
- Guessed: 1.3 factor and degree-ratio scaling extrapolate from
  t14→t15 to e=35/s=11 (t18 shape risk unmeasured); depth stays
  4; caps 1800s/600s retained as ceilings pending per-row
  registration, especially t18.
- Rule that would help: every diag START header and fold-in
  appends `REPRICE next=<curve> anchor=<curve> Lmax=<value>
  N=<formula value>` (or `next=star-defer-t18`), so the next
  row's price is transcription from the log, not re-derivation
  across sheets — and stale cells get flagged in the same pass.
