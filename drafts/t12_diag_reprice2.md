# t12 diag reprice 2 — t11 N=4200 saturated again, N=5000 vetoed, DEFER exact N (swarm26 8/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. This sheet
queues nothing; main agent owns slot decisions, one heavy CAS at
a time.

Sources: `drafts/halving_t11_diag_v6_n4200_20261220.log`
(START 2026-12-20T10:30:35Z, EXIT:4, no RESULT, no export —
`drafts/stoll_q_t11_diag_v6_n4200_export.json` absent at check),
`drafts/halving_t11_diag_v6_n2100_20261220.log` (EXIT:4),
`drafts/t11_diag_reprice.md` (forecast Lmax ≳3430, one-rung-max),
`drafts/t12_halving_diag_pricing.md` (N=5000 + Gate 0(iii) veto),
anchors `drafts/halving_t8_diag_v6_n1400_20261220.log`
(Lmax=1225), `drafts/halving_t10_diag_v6_n2000_20261220.log`
(Lmax=1271). Pins rechecked at writing: driver
`drafts/stoll_halving.py` sha256 `82e9b5ec…e7bd`, helper
`drafts/stoll_halving_hilbert_fast.gp` `a5143aeb…da07`, t12
Selmer `drafts/t12_selmer_fast_v3.json` `b5efe3fd…fb01` — all
match prior sheets. No `drafts/halving_t12*` /
`drafts/stoll_q_t12*` existed at check.

**Verdict: DEFER. Gate 0(iii) of the t12 pricing sheet has fired:
t11's escalation diag EXIT:4'd saturated a second time, so
t12 N=5000 is vetoed and no exact replacement N is defensible
today. The t11 remaining-tree floor already degree-scales past
N≈8080 for t12 before censoring excess, s=7 risk, or a
conditioning step — and the true t11 loss is still censored,
not measured, after two rungs. Pricing t12 now (at 8000, 10000,
or any number) would price a censoring point, which the
saturated-loss rule forbids. t12 diag waits on the t11
second-escalation decision (main/Jason, one-rung-max already
spent) and its landed measurement; §4 gives the mechanical
reprice formula for that day. Toy/calib at N=160 are unaffected
and may proceed under the prior sheet (§4).**

Labels travelling with every number below, same sentence:
t11/t12 both **GRH-conditional** (certify mode=0/result=0,
class/units GRH), t11 cond1=true s=kerDim=4 isoUsed=0, t12
cond1=true s=kerDim=7 kerSigmaDim=0 slack=2 isoUsed=0,
Stage-1/halving diag, not true-Ann, diag ≠ prod, no cond2
claim for either curve at any N yet.

## 1. What t11 N=4200 actually measured

EXIT:4 at rep=32, depth=1, path=root/D0, input loss 1465,
pairing vec for Q+D0 = 0 (divisible class — precision
exhaustion, never a cond2 failure), ~205s wall (10:30:35Z →
log mtime 10:34:00Z). Per-v₂ losses (NODE `loss_from_N`;
N=2100 values +1 throughout, as expected):

| v₂ | reps | d0 half | d0 double | d1 input | d1 half | d1 double | status |
|---|---|---|---|---|---|---|---|
| 2 | 4,12,20,28 | 24 | 57 | 63 | — | — | terminal d1 |
| 3 | 8 / 24 | 101 | 478 | 529 | 623 / 627 | 897 / 917 | continues |
| 4 | 16 | 180 | 899 | 997 | 1374 | **3570** | continues |
| 5 | 32 | 259 | 1320 | 1465 | **hidden ≥4194** | unreached | **FAIL d1 halve** |

Hidden-loss extraction (pre-registered rule, deg_w=g only):
deg_w=10=g `Cantor reduction a': leading coefficient is zero
at precision (abs_prec=6 < T=52)`, so hidden loss =
4200 − 6 = **4194**, saturated against budget 4148 (exceeds
by T−abs_prec=46). deg_w=9 near-miss (embedded loss 1530,
remainder vals 31–47) excluded as before; deg_w≤8 genuinely
inconsistent. NODE max = 3570 (rep16 d1 double) understates
the binding loss by ≥624 bits — NODE-max pricing is void
again, by more than at N=2100 (≥609).

Two forecast falsifications in one rung:

- The reprice forecast Lmax ≳3430 (2494 + 2·468) is already
  exceeded at the d1 *half* of rep32 (≥4194), before its
  double-back and before depths 2–3. The +468/depth increment
  assumption is dead: rep16 half→double increment alone is
  3570−1374 = **+2196**, and d1 double steps v₂=3→4 by
  3570−897 = **+2673** (d0 double step was +421). Increments
  are growing with v₂ and depth, not decaying as at t8/t10.
- t11 d1 double max 3570 is already 2.8× t10's whole-tree
  Lmax=1271. At t8/t10, Lmax/d1-double-max was 1225/627≈1.95
  and 1271/746≈1.70 — and that ratio method still understates
  t11, because rep32's d1 double is unreached and censored
  below by §2's chain.

No code defect indicated: preflight as gated, vecs/constancy
shape unchanged (v₂=2 terminal at d1), driver refuses rather
than returning an unverified half. Do not patch the driver
before the next rung (changed sha reprices everything).

## 2. Remaining-tree floor for t11 (lower-bound chain)

Assuming the t6/t8/t10 depth-4 shape (d2 halves v₂=4,5; d3
halve v₂=5; d4 terminal pairing) — itself now an assumption
to re-examine, since increments no longer decay:

- rep32 d1 double ≥ 4194 + 2196 = **6390** (censored half +
  rep16's half→double increment, no decay). Cross-check by
  v₂ step: 3570 + 2673 = 6243. Take the larger: 6390.
- Two further double depths (d2, d3) at the *old* +468/depth
  floor — conservative, since every observed t11 increment
  at d1 is ≥2196: t11 Lmax ≳ 6390 + 2·468 = **7326**.
- Every term is a lower bound: 4194 censors the true rep32
  d1 half loss (abs_prec=6 bounds nothing above), and
  censoring excess propagates through the whole chain.

## 3. Why this vetoes N=5000 and every exact N today

- Gate 0(iii) triggers twice over: t11 EXIT:4'd saturated
  again (explicit stop-and-reprice clause), and hidden loss
  4194 > the sheet's ~4060 veto threshold. Note the trap:
  degree-scaling the censored bound alone,
  4194·23/21 + 56 ≈ 4649 < 5000, would *pass* N=5000 — that
  is exactly the censoring-point pricing the saturated rule
  forbids. The binding number is the remaining-tree floor.
- Scaled floor: 7326·23/21 + T 56 ≈ **8080** for t12, before
  (a) censoring excess in 4194, (b) any t11→t12 conditioning
  step (t10→t11 exhibited a 2.8× step at d1 double), (c) s=7
  / 126-exclusion tree-shape risk (depth/|Y| unmeasured;
  s has bought no shape change yet, but t12 is the largest
  s in the lane). N=5000's budget 4944 is 0.62× this floor:
  a predictable saturated EXIT:4, spending the slot to
  re-measure an undershoot t11 already paid twice to reveal.
- Why not simply name N=10000 or 12000? (i) The anchor is
  censored twice; the true loss is unbounded by the data,
  and the last two forecasts (ladder 2100, forecast 3430)
  both undershot at depth 1 — a third guess has no measured
  quantity left to anchor to. (ii) Caps are unpriced there:
  1800s outer / `--gp-timeout 600` were inherited from
  N≤4200 *partial-failure* timings (~76s/~205s); a successful
  diag needs two full stability trees at >2× the precision,
  and expiry (EXIT:124) wastes the slot with no Lmax.
  Memory likewise: N=4200 START header showed 1.1Gi
  available. (iii) Queue order: t11 is ahead of t12 in the
  lane, its one escalation rung is spent, and the
  second-escalation call (another ≥3/2 jump, worst-rep probe,
  or method change) is a main/Jason decision — its landed
  Lmax is precisely the measurement that reprices t12.
  Leapfrogging with a guessed five-figure N spends the one
  heavy slot on the s=7 curve ahead of that decision.
  (iv) Conditioning is per-curve and non-monotone
  (t5/t8/t10 precedent): t12 may be benign, in which case a
  huge N burns cap/memory for nothing, or worse than t11,
  in which case it saturates anyway. Either way the number
  would be a guess wearing a price tag.

## 4. Defer terms (mechanical, so the next sheet is arithmetic)

- **t12 diag: deferred** until (a) main/Jason decides the t11
  second-escalation question, and (b) that rung lands a
  measured Lmax (RESULT + EXIT:0, both stability trees) —
  or saturates a third time, in which case the decision is
  method-level (driver precision strategy / worst-rep
  probing per agents.md saturated rule), not another blind
  doubling for either curve, and t12 stays deferred pending
  that decision. No t12 tree command is authorised by this
  sheet; the prior sheet's Step 3 (N=5000) is **void**, not
  postponed.
- **Reprice formula on t11 landing** (L = measured t11 Lmax):
  `N_t12 = ceil10(56 + 1.3 · (23/21) · L)`, floor 5000.
  The 1.3 factor replaces the prior sheet's ~1187-bit
  headroom (≈31% over its scaled forecast) as a proportion,
  since absolute headroom does not scale to a ≥7326 anchor;
  it absorbs the conditioning step + s=7 shape risk, and a
  saturated EXIT:4 at that N is then itself the finding
  (one escalation rung max, reprice from extracted hidden
  loss). Caps must be repriced in the same sheet from the
  t11 rung's actual wall/memory at its N — do not inherit
  1800/600 silently past N≈8000.
- **Toy/calib may proceed now** under
  `drafts/t12_halving_diag_pricing.md` Steps 1–2 verbatim
  (N=160, caps 600/300, Gate 0(i)(ii)(iv) still required;
  Gate 0(iii) applied to the tree only). They validate the
  s=7 export shape at trivial cost and say nothing about
  tree N. Main agent only, one heavy CAS at a time; if the
  slot is contested, t11's decision outranks them.
- **Bookkeeping (main, same turn as any landing):** t11
  EXIT:4 + hidden ≥4194 + NODE max 3570 into STATUS/status
  sheet with GRH labels; rollout t11 cell = diag saturated
  twice, t12 cell = diag deferred per this sheet, N=5000
  void. Nothing committed/pushed/submitted without Jason
  approval.

## Friction footer

- Slowed: the anchor censored twice — N=2100 hid ≥2073,
  the escalation priced off that bound (forecast 3430) and
  N=4200 hid ≥4194 at the same depth, so after two rungs
  there is still no measured t11 Lmax to price t12 from,
  only a lower-bound chain (≥7326) whose every term the
  censoring can only raise.
- Guessed: depth-4 shape by analogy, +2196 no-decay
  half→double step, +468/depth floor for d2/d3, degree
  scaling 23/21, and the 1.3 headroom factor in §4 — all
  labelled; the defer verdict does not depend on their
  exact values, since even the most conservative chain
  (6243 by v₂ step, no d2/d3 term) scales past N=5000.
- Rule: when the anchor curve saturates a second time, the
  next curve's sheet must not convert the censored bound
  into a bigger exact N — defer with a mechanical reprice
  formula keyed to the anchor's eventual measured Lmax,
  because two consecutive forecast falsifications at the
  same depth mean the increment model, not just the
  constant, is wrong.
