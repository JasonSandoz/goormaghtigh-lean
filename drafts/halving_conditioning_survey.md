# Halving conditioning survey — loss scaling t5–t11, s/depth/rep predictors (swarm26 9/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no
CAS/heavy run by author; nothing committed/pushed/submitted.
Arithmetic on logged integers only. Sources (exact):
`drafts/halving_t5_diag_v6_n1400_20261220.log`,
`drafts/halving_t6_diag_v6_n600_20261220.log`,
`drafts/halving_t8_diag_v6_n1400_20261220.log`,
`drafts/halving_t10_diag_v6_n2000_20261220.log`,
`drafts/halving_t11_diag_v6_n2100_20261220.log`,
`drafts/halving_t11_diag_v6_n4200_20261220.log`,
`drafts/t9_halving_diag_pricing.md`, `drafts/t11_diag_reprice.md`,
`drafts/t12_halving_diag_pricing.md`,
`drafts/cond2_rollout_remaining.md`,
`drafts/halving_diag_analysis.md`, `drafts/t5_diag_reprice.md`.
Prod logs cross-checked for loss invariance under N:
`drafts/halving_t5_prod_v6_n900_20261220.log`,
`drafts/halving_t6_prod_v6_n610_20261220.log`,
`drafts/halving_t8_prod_v6_n1280_20261220.log`,
`drafts/halving_t10_prod_v6_n1340_20261220.log`
(NODE losses identical to diag up to ±5 bits; loss is a property
of the curve/tree, not of N, once N clears it).

**Verdict: within a curve, loss is an exact affine function of
v₂(rep) at depth 0 and near-affine at depth 1 — rep magnitude
is irrelevant, only its 2-adic class. Across curves, neither s
nor genus/degree predicts loss (t5 s=2 out-loses t6 s=3 by 1.5×;
t10 s=2 ≈ t8 s=3). The only early-warning predictor that
separates the catastrophic curve (t11) from the rest is the
depth-0 double-back slope per v₂ step: 21–41 bits/step for
t6/t8/t10, 122 for t5, 421 for t11. Depth multiplies loss
roughly ×2–7 from d0 to whole-tree Lmax with no stable ratio,
so depth-0 data can flag a bad curve but cannot price its tree;
pricing still needs one overshoot diagnostic per curve. t11
N=4200 has now also EXIT:4'd (rep32 depth 1, hidden loss
≥4194 saturated vs budget 4148), falsifying the ≳3430 forecast
as a ceiling — it was a floor. No second escalation is priced
here; that is a main/Jason decision per `t11_diag_reprice.md`.**

Labels: t5/t6/t8 prod cond2=1 unconditional (certify=1,
isoUsed=0; driver prints GRH=unknown verbatim); t10 prod
cond2=1 GRH-conditional, s=kerDim=2, isoUsed=0; t11
GRH-conditional, cond1=true at s=kerDim=4, isoUsed=0, no
cond2 claim (both diags EXIT:4, no RESULT/export); t9
GRH-conditional, s=kerDim=4, cond1=0 on v3 export, halving
blocked, zero loss data; t7=C7 vacuous, no halving owed.
Stage-1/halving only throughout, not true-Ann. Loss =
NODE `loss_from_N`; hidden loss = max(NODE max, embedded
deg_w=g loss, N−abs_prec of negative/near-zero leading coeff)
per `t5_diag_reprice.md` — NODE max alone understates binding
loss at every EXIT:4 on record.

## 1. Measured loss table (diag trees, reps by v₂ class)

Branch A disk reps 4,8,12,…,32; v₂ classes 2/3/4/5 =
{4,12,20,28}/{8,24}/{16}/{32}. Tree shape identical at
t5/t6/t8/t10 and through t11 depth 1: v₂=2 terminal at d1,
v₂=3 terminal at d2, v₂=4 terminal at d3, v₂=5 (rep32) alone
reaches d4 pairing; depth=4, |Y|=4 where completed.

| curve | g | e | T=4t+8 | s | d0 half (v₂=2,3,4,5) | d0 double | d1 double (v₂=3,4,5) | Lmax (binding node) | prod N |
|---|---|---|---|---|---|---|---|---|---|
| t5 | 4 | 9 | 28 | 2 | 21/50/81/112 | 41/162/284/406 | 202/502/811 | 854 (d2 rep32 double) | 900 |
| t6 | 5 | 11 | 32 | 3 | 16/30/44/58 | 18/38/60/82 | 193/255/333 | 567 (d3 rep32 double) | 610 |
| t8 | 7 | 15 | 40 | 3 | 18/38/58/78 | 20/50/82/114 | 461/515/627 | 1225 (d3 rep32 double) | 1280 |
| t9 | 8 | 17 | 44 | 4 | — blocked cond1=0 — | | | no data | — |
| t10 | 9 | 19 | 48 | 2 | 19/45/71/97 | 21/61/103/145 | 429/588/746 | 1271 (d3 rep32 double) | 1340 |
| t11 | 10 | 21 | 52 | 4 | 24/101/180/259 | 57/478/899/1320 | 897/3570/**FAIL** | ≥4194 censored (d1 rep32, N=4200) | ? |

rep32 half-loss by depth (d0→d3): t5 112→434→642→742;
t6 58→257→406→503; t8 78→462→764→1036;
t10 97→567→915→1088; t11 259→(rep32 unreached/failed;
rep16 d1 half 1374, double 3570).

## 2. Predictor: rep (v₂ class) — exact within curve, useless across

- Depth-0 half loss is affine in v₂ with slope = per-curve
  constant: t6 +14/step exact, t8 +20 exact, t10 +26 exact,
  t5 +29/+31/+31, t11 +77/+79/+79. Within-class spread is
  zero at t6/t8/t10/t11 (rep 28 ≡ rep 4 exactly); t5 is the
  only curve with any within-class variation, and it is small
  (see `t11_diag_reprice.md` §1 note). Pricing by "worst rep"
  or rep magnitude is wrong; price by v₂ class
  (`halving_diag_analysis.md` §0.1, confirmed on 5 curves now).
- Depth-0 **double-back** loss is the expensive operation and
  its v₂ slope is the conditioning fingerprint: t6 ≈21/step,
  t8 ≈31, t10 ≈41, t5 ≈122, t11 exactly +421/step. Note t5
  breaks genus order here too (g=4 slope 3× t10's g=9 slope),
  which is why t5's Lmax (854) sits above t6's (567) despite
  smaller everything.
- Depth-1 input (Q+D0) loss inherits the affine shape
  (t11 steps +466/+468/+468) because it is d0-double plus a
  coset-addition increment that is itself affine in v₂
  (t11 +389/step exact). Conditioning is systematic
  arithmetic-progression structure, not noise — a curve's
  whole d0/d1 loss surface is determined by ~2 slopes.

## 3. Predictor: depth — monotone, decelerating, no stable multiplier

- Binding node is always a double-back, never a half or
  pairing: d3 rep32 double at t6/t8/t10, d2 rep32 double at
  t5 (854 > d3's 793 — the only non-monotone-in-depth Lmax;
  t5's d3 half increment collapsed to +100).
- rep32 half increments d0→d1→d2→d3 decelerate everywhere:
  t5 +322/+208/+100, t6 +199/+149/+97, t8 +384/+302/+272,
  t10 +470/+348/+173. The d0→d1 jump is the largest single
  increment on every completed curve. If t11's tree shape
  holds, its unmeasured d2/d3 increments should also
  decelerate relative to its d1 — but its d1 rep16 double
  (3570) already exceeds every other curve's whole-tree Lmax
  by ~2.8×, so deceleration does not rescue a cheap N.
- Lmax / d0-rep32-double ratio: t5 2.1, t6 6.9, t8 10.7,
  t10 8.8. No usable multiplier: depth-0 data cannot price
  the tree, only rank curves. Remaining-tree pricing
  (failing node + max increment × remaining depths,
  `t5_diag_reprice.md`) remains the only sanctioned formula,
  and t11 shows even it is a floor when the failing node's
  hidden loss is saturated/censored (forecast ≳3430, actual
  ≥4194 and still censored at N=4200).

## 4. Predictor: s — no signal; do not price or order by it

- s vs Lmax: s=2 → 854 (t5), 1271 (t10); s=3 → 567 (t6),
  1225 (t8); s=4 → ≥4194 censored (t11), no data (t9).
  Same-s spread is ~2.2× (t6 vs t8); cross-s ordering is
  inverted at the low end (t5 s=2 > t6 s=3). s determines
  exclusion count 2^s−2 (F₂ bookkeeping, trivial) and tree
  shape not at all so far (identical shape s=2,3,4-through-d1).
- Genus/degree is equally void as a formula: Lmax/e =
  95 (t5), 52 (t6), 82 (t8), 67 (t10), ≥200 censored (t11).
  t-ascending order is a weak prior for queueing only
  (`cond2_rollout_remaining.md` §2.1), never an N formula.
  The t9 conditional N=1800 and t12 N=5000 sheets already
  price by overshoot off worst anchor, correctly; this
  survey adds that t12's anchor just moved: t11 censored
  ≥4194 at depth 1 (not ≳3430 whole-tree), so t12 N=5000
  headroom over degree-scaled t11 (4194×23/21 ≈ 4593, +T)
  is now ~350 bits, not ~1187 — main should reprice t12
  before its slot, not after a saturated EXIT:4.

## 5. What would make loss predictable (cheap measurements)

1. **d0 double slope as triage**: it is measurable from the
   first 8 nodes of any diag (or a d0-only truncated run) and
   cleanly separates regimes: slope ≤~45 → Lmax ≲1300 on
   record; slope ~122 → 854 but d2-binding; slope 421 →
   censored ≥4194. A slope >~150 on t12/t14+ should trigger
   immediate N reprice before burning the full tree slot.
2. **Report slopes, not just Lmax**, in every diag sheet:
   d0 half slope, d0 double slope, d1 input slope. They are
   exact integers, comparable across curves, and the only
   quantities that extrapolated correctly (t11 d1 failure was
   visible in its d0 double slope before any d1 node ran).
3. Nothing else on record predicts: not s, slack, clgp order
   (t9 clgp 2 untested), ambientDim, or disc size quoted in
   rollout sheets. Do not add them to pricing formulas
   without a measured correlation across ≥3 new curves.

## Friction footer

- Slowed: t11 N=4200 log landed mid-survey and changed the
  headline (forecast floor falsified as ceiling; t12 headroom
  shrank) — sheets pricing off "t11 in flight" (`t12_halving_
  diag_pricing.md`, rollout §2) are already stale on that cell.
- Guessed: nothing priced; slope-regime thresholds in §5 are
  5-curve heuristics, labelled as triage, not formulas.
- Rule: every diag/pricing sheet quotes d0 half+double v₂
  slopes alongside Lmax, and any sheet anchored on a censored
  (saturated) loss states the anchor as a floor with the
  censoring N, re-deriving headroom when the escalation lands
  — t11's ≳3430 was quoted downstream as if it were a
  measurement, and it was a censored lower bound.
