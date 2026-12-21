# t11 diag reprice — N=2100 EXIT:4 saturated, one escalation N=4200 (swarm24 7/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. Sources:
`drafts/halving_t11_diag_v6_n2100_20261220.log` (EXIT:4, no
RESULT, no export, no cond2 claim),
`drafts/halving_t11_toy_v6_20261220.log` /
`drafts/halving_t11_calib_v6_20261220.log` (both EXIT:0),
`drafts/t11_halving_diag_pricing.md` (N=2100 pricing + §4 EXIT:4
extraction rule), `drafts/t5_diag_reprice.md` (hidden-loss /
remaining-tree rule), anchors
`drafts/halving_t10_diag_v6_n2000_20261220.log` (Lmax=1271),
`drafts/halving_t8_diag_v6_n1400_20261220.log` (Lmax=1225).
Pins rechecked at writing: driver `drafts/stoll_halving.py`
sha256 `82e9b5ec…e7bd`, helper
`drafts/stoll_halving_hilbert_fast.gp` `a5143aeb…da07`, Selmer
`drafts/t11_selmer_fast_v3.json` `dc21cc7a…bc28` — all match
the diag log START header.

**Verdict: ONE escalation diagnostic at N=4200, outer cap 1800s,
`--gp-timeout 600`, priced to measure the whole tree in one rung.
The N=2100 failure is precision exhaustion (guard working), never
a cond2 failure: the failing coset's pairing vector is 0, i.e. the
class is divisible. Hidden loss at the failing node is ≥2073,
saturated against budget 2048, so it censors Lmax — the
agents.md floor for a saturated rung is
ceil10(3/2·2100)=3150, but §4's remaining-tree forecast
(Lmax ≳3430) shows 3150 would predictably burn the one escalation
on a second EXIT:4. N=4200 = 2·N_failed, budget 4148. If N=4200
also EXIT:4s, stop and report — no automatic ladder, no second
escalation without a new main/Jason decision (pricing sheet §4
one-escalation-rung-max). Diag = pricing data only, no PASS claim,
never quoted as prod.**

Labels travelling with every number below, same sentence:
**GRH-conditional** (certify mode=0/result=0; class/units GRH,
t11 certify EXIT:124 @900s on record), cond1=true at
s=kerDim=4, kerSigmaDim=0, rankSigma=4, sigmaD0≠0, isoUsed=0,
depUsed=0 (preflight + export, rechecked); Stage-1/halving diag,
not true-Ann; T=52, e=21, g=10, Branch A disk y≡0 mod 4,
reps 4,8,12,16,20,24,28,32.

## 1. Per-rep / per-depth loss (N=2100, by v₂ class)

Loss = NODE `loss_from_N`. Reps in a v₂ class are identical at
every measured node (no within-class spread, unlike t5).

| v₂ | reps | d0 half | d0 double | d1 Q | d1 input (Q+D0) | d1 half | d1 double | status |
|---|---|---|---|---|---|---|---|---|
| 2 | 4,12,20,28 | 23 | 56 | 23 | 62 | — | — | terminal d1 (both vecs ≠ 0) |
| 3 | 8,24 | 100 | 477 | 100 | 528 | 621 | 895 | continues |
| 4 | 16 | 179 | 898 | 179 | 996 | **hidden ≥2073** | — | **FAIL d1 halve** |
| 5 | 32 | 258 | 1319 | 258 | 1464 | not reached | — | pairing done, halve unreached |

Structure (exact arithmetic progressions in v₂ — conditioning is
systematic, not noise):

- d0 half steps +77/+79/+79; d0 **double** steps exactly **+421**
  per v₂ step (56/477/898/1319). Double-back verification is the
  expensive operation, as at t5. Already at d0, rep32 double
  1319 exceeds t10's whole-tree Lmax=1271 and t8's 1225 — t11 is
  the worst-conditioned Branch A curve measured, at depth 0.
- d1 input steps +466/+468/+468 (62/528/996/1464); Q→Q+D0
  addition increment 39/428/817/1206, steps exactly **+389**.
- rep8/24 d1: half = input+93, double = half+274
  (= d0 double+418). This is the only completed d1 halve.
- Tree shape through d1 matches t6/t8/t10 exactly (v₂=2 terminal
  at d1, v₂≥3 continue; depth-4/|Y|=4 there). s=4 bought no
  shape change so far. Depth/|Y| for t11 remain measurements.
- Wall: START 10:23:02Z, log mtime 10:24:18Z — ~76s to fail at
  d1. Overshoot is cheap; undershoot costs a slot per node.

## 2. Hidden-loss extraction (pricing sheet §4 rule)

Failing node: rep=16, depth=1, path=root/D0, deg_a=10,
input loss 996, pairing vec for Q+D0 = 0 (divisible).

- **NODE max = 1464** (rep32 d1 pairing, a different node than
  the failure). Reading NODE max alone understates the binding
  loss by ≥609 bits — the t5 §2.2 trap, larger here.
- deg_w=0..8: inconsistent, residual rhs val=17–29 at
  abs_prec=1118–1121 (≫T=52): genuine inconsistency, correctly
  rejected. Not precision, not priced.
- deg_w=9: system solves, candidate deg_a=9, Mumford invariant
  remainder vals=[48,48,45,47,45,44,41,45,40],
  abs_precs≈1054–1064, embedded loss_from_N=1045. **Excluded**:
  deg_w=9<g=10 is a rejected candidate (true halves here are
  deg_a=10 at d0 and rep8 d1); remainder vals ~45 at abs_prec
  ~1060 prove it is a near-miss, not the half (a true candidate's
  remainder is exactly 0, vals≈abs_prec). Feeding 1045 to any
  formula is the t5 deg_w<g trap. It would not bind anyway.
- deg_w=10=g: `PrecisionExhaustedError: pp_divmod dividend
  (Cantor reduction (g_t-b^2)/a): leading coefficient is zero at
  precision (abs_prec=27 < trust_floor T=52 < zero_thresh=2090,
  deg_nominal=34)`. Hidden loss = N − abs_prec = 2100 − 27 =
  **2073**. This is the binding number:
  max(NODE 1464, deg_w=g 2073) = **2073**.
- **Saturated**: 2073 ≥ N−T = 2048 (exceeds budget by exactly
  T−abs_prec=25). The leading coefficient is known only to
  abs_prec=27, so 2073 is a **lower bound, not a measurement** —
  true loss at this node is censored and could exceed it by an
  unknown amount. Any formula of the form hidden+T+fixed-guard
  (2073+52+60=2185, etc.) is void: it prices the censoring
  point, not the loss (agents.md saturated-loss rule).

No code defect is indicated: toy pass=1 / calib=1 EXIT:0,
preflight s=kerDim=4 as gated, vecs and v₂ progressions exact,
driver refuses rather than returning an unverified half. Do not
patch the driver before the escalation (changed sha reprices
everything, forces toy/calib reruns); the FAIL line already
carries the extractable abs_prec.

## 3. Why N=2100 undershot

Pricing sheet §2 sized N from the worst anchor (t10 Lmax=1271,
degree-scaled ≈1405, budget 2048 = 1.61× t10 Lmax). t11's d0
rep32 double alone (1319) already exceeds t10's whole-tree
Lmax, and the d1 halve internal Cantor loss (≥2073 at rep16,
input only 996) is a different, larger mechanism than the
double-back loss the anchors priced. Loss is per-curve
conditioning, not a genus/degree function (t5 §2.1, re-confirmed
at the top of the ladder): e=21 vs t10's e=19 predicted ≈+10%,
actual d0 double is 9× t10's rep32 d0 double (1319 vs 145).
First-diag overshoot from anchors remains the right standard;
the anchor spread itself was the risk, and it materialised.

## 4. Escalation: N=4200, exact command, caps

Remaining-tree forecast (a forecast, not a claim; assumes the
t6/t8/t10 depth-4 shape — d2 halves at rep16/32, d3 at rep32,
d4 terminal pairing):

- rep32 d1 halve hidden: extrapolate the censored rep16 bound
  by one v₂ step at the d0-double step: ≥2073+421 = **2494**
  (lower-bound chain; censoring only pushes it up).
- Two further halve depths (d2, d3) priced at the largest
  observed t11 increment, the d1 input step **+468**, no decay
  assumed (t8/t10 rep32 double increments decayed
  +513→+290→+308 / +601→+336→+189, but t11's increments are
  still growing with v₂ and its binding mechanism is halve-
  internal, so decay is not assumed): Lmax ≳ 2494 + 2·468 =
  **3430**, +T=52 ⇒ N ≥ 3482 before any censoring headroom.
- The saturated-rule floor 3150 (budget 3098) is **below** this
  forecast: it would clear rep16/32 d1 and predictably EXIT:4
  again at d2/d3, burning the one escalation. Rejected.
- **N=4200** (budget 4148; stability pair 4200/4210): 718 bits
  headroom over forecast+T, absorbing censoring excess at rep16
  d1 plus ~1.5 extra increment steps. Cost is bounded: the
  failed partial tree took ~76s at N=2100; a full two-tree diag
  at N=4200 is priced well inside the unchanged caps
  (**1800s outer / `--gp-timeout 600`** — ceilings, not
  predictions; expiry = record + diagnose, never silently
  extend, beyond-cap is a Jason machine-commitment decision).
  Note the N=2100 START header showed only 292Mi available —
  it ran, but the escalation must not compete: no other heavy
  GP/Sage/Lean job live, `free -h` in the START header, main
  defers if memory is tighter than that header.

```sh
cd ~/workspace/goormaghtigh-lean
# pre-flight: no other heavy GP/Sage/Lean job live; outputs absent;
# shas must match pins in header (driver 82e9b5ec…, helper a5143aeb…,
# selmer dc21cc7a…) or stop — this sheet is repriced. Toy/calib need
# not rerun: same shas, both EXIT:0 (logs named in header).
export PATH="$HOME/miniforge3/envs/sage/bin:$PATH"
command -v gp   # must print .../miniforge3/envs/sage/bin/gp
test ! -e drafts/halving_t11_diag_v6_n4200_20261220.log
test ! -e drafts/stoll_q_t11_diag_v6_n4200_export.json
{ echo "START t11 DIAGNOSTIC v6 N4200 cap1800 gp-timeout600 $(date -u +%FT%TZ) reprice drafts/t11_diag_reprice.md saturated2073+421+2x468+T52+headroom718 no-PASS-claim GRH-conditional cond1=true s=kerDim=4 isoUsed=0"; \
  echo "DISK branch A y==0 mod4 reps=4,8,12,16,20,24,28,32"; \
  free -h; \
  sha256sum drafts/stoll_halving.py drafts/stoll_halving_hilbert_fast.gp \
    drafts/t11_selmer_fast_v3.json; } \
  > drafts/halving_t11_diag_v6_n4200_20261220.log
timeout 1800 python3 drafts/stoll_halving.py \
  --t 11 --selmer-json drafts/t11_selmer_fast_v3.json \
  --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
  --N 4200 --guard 10 --depth-cap 40 \
  --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 600 \
  --output drafts/stoll_q_t11_diag_v6_n4200_export.json \
  >> drafts/halving_t11_diag_v6_n4200_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_t11_diag_v6_n4200_20261220.log
```

(If run on a later date, re-date filenames; never overwrite an
existing log/export. No `--force`, no `--allow-partition-union`,
no widened tolerance/trust floor. One heavy CAS at a time, main
agent only.)

Gates:

- **Preflight** must read `t=11 s=4 kerDim=4 kerSigmaDim=0
  rankSigma=4 sigmaD0_nonzero=1 mode=tree cond2_tag=q_computed
  N=4200 floor=52 reps=[4, 8, 12, 16, 20, 24, 28, 32]` and
  `trust_floor T=52 N=4200 loss_budget=4148`; anything else =
  stop before tree. A cond1 validation error means export drift
  — stop, quote nothing, never edit cond1.
- **Success:** RESULT `stoll_q t=11 s=4 cond2=1 tag=q_computed
  depth=<d> |Y|=<n> N=4200/4210 stable=1 constancy=mod4 calib=1
  GRH=1 isoUsed=0` + EXIT:0 (`GRH=unknown`/`GRH=0` = provenance
  drift, stop). Record Lmax = max NODE loss over **both**
  stability trees, depth, |Y|; label **diag** in every quote,
  never prod. Prod is then priced, not auto-queued:
  `Np = ceil10(52 + Lmax + 15)`, fresh tree, export
  `drafts/stoll_q_t11_export.json`, Q-verifier
  (`drafts/stoll_q_verifier.py`) ok=1 same slot; claim sentence
  carries GRH-conditional + isoUsed=0 + witness-warning labels.
  Cond2 alone closes neither t11, Branch A, nor H2 (Coleman
  true-Ann, GRH removal via δ≤slack=4, theory identification,
  Lean wiring remain).
- **EXIT:4 again:** extract hidden loss by §2's rule (max of
  NODE max, deg_w=10 embedded/N−abs_prec; never deg_w<10),
  record failing rep/depth/path, stop. A second EXIT:4 at
  budget 4148 falsifies the depth-4/increment forecast itself
  (depth>4, increments growing, or censoring excess >718) — a
  finding to report to Jason/main, not a cue for +60 or a
  second escalation in-slot.
- **Constancy split / EXIT:124 / missing RESULT / stable=0:**
  record + diagnose; never export truncated Y, never extend
  caps in-slot, partition-union only under its own priced sheet.
- **Bookkeeping same turn (main):** RESULT/EXIT verbatim + shas
  + Lmax/depth/|Y| (or extracted hidden loss) into
  STATUS/status sheet with GRH labels; rollout t11 cell updated.
  Nothing committed/pushed/submitted without Jason approval.

## Friction footer

- Slowed: the binding loss is censored, not measured — the FAIL
  line gives abs_prec=27 against T=52, so §2 extraction yields
  only a lower bound (2073) and the escalation had to be priced
  from v₂-step extrapolation (+421/+468 exact progressions)
  rather than a measured Lmax; the deg_w=9 near-miss (loss 1045,
  remainder vals ~45) sits in the same line as a trap for any
  formula that reads embedded losses indiscriminately.
- Guessed: depth-4 shape by t6/t8/t10 analogy, rep32 d1 hidden
  ≥2494 by one v₂ step on a censored bound, +468/depth with no
  decay for d2/d3, and that 718 bits of headroom absorbs the
  unknown censoring excess — N=4200 is sized so the guess can
  be wrong by ~700 bits and still measure the tree in the one
  escalation rung.
- Rule: when a failing loss is saturated (≥N−T), the
  ceil10(3/2·N_failed) floor is a floor, not the price — check
  it against the remaining-tree forecast (censored bound +
  per-v₂ step to the worst unreached rep + per-depth increment
  × remaining depths + T) and take the larger, since a floor
  below forecast spends the one escalation on a predictable
  second EXIT:4.
