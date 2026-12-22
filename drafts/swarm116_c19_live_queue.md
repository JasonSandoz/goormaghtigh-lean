# swarm116 C19 live queue — ranked by prior/cost (audit only)

Read-only audit 2026-12-21; this note is the only write. No
execution/git/Lean/GHA/CAS by author. Source:
`swarm116_moonshot_ledger.md` live C19 list, corrected against
later RESULTs found on disk (below). Ceilings whole: C19 span
5/6, missing c5+c6=1, isoUsed=1, kerDimUpper=7, GRH=1,
delta_paid=0, closes=0. Any raising hit still owes iso +
saturation + Coleman + delta_class; hits=0 kills only the
executed (cell, piece).

## Ledger corrections (already dead — do not re-queue)

- **(15,6) |3| present: DEAD**, not live. `RESULT crack44 ...
  executed=[(15, 6)] tested=85205120 hits=0 raising_hits=0`,
  EXIT:0, 258.8s (`swarm112_crack44_15_6.md`). Ledger quoted
  crack44's original deferral only.
- **(16,6) |3| c0<0 half: DEAD** (63,903,840, hits=0, EXIT:0,
  crack47 / `swarm112_crack47_neg.md`); only c0>0 half live.
- **Non-monic a=2 lane B: DEAD** — C0+C+B, tested=49,831,520,
  hits=0, unresolved=0, EXIT:0, 43.5s
  (`crack99_nonmonic_a2.py` header), with
  `laneA_deferred_count=79488304`. Only lane A live.
- **(13,8) |2|: DEAD** (51,701,760, hits=0, EXIT:0,
  `swarm112_crack36_13_8.md`); **(16,8) c0=-2 piece DEAD**
  (105,431,040, hits=0, EXIT:0, crack60 header).
  (16,8) c0=-1 piece (104,607,360, crack73): header records a
  timeout-124 first run and a Pool(4) rerun but **no RESULT/
  EXIT on disk** — unquotable, neither dead nor safely live;
  verify outcome before any re-queue (see rank 6).

## Ranking method

Prior = judgement, not a probability: known C19 hits are
sparse/low-height (crack20 deg7, crack25 deg13 w7 |2|,
D14 cyclotomic), so prior decays with degree, weight and
coeff height, and rises for a wholly unsearched shape class.
Cost = lanes at the frozen ≤300s cap (observed rates
0.35–1.13M/s contended; ~30–65M/lane safe). Completing a
named family (kill statement becomes quotable whole) counts
as value beyond raw hit prior.

## Ranked live queue

1. **Non-monic a=2 lane A** — deg13..18, w1..6, |c|≤2,
   odd-present, 79,488,304, **1 lane** (spec
   `swarm116_c19_nonmonic_a2_spec.md`: 70–221s projected;
   lane B's realised 49.8M/43.5s suggests the fast end).
   Highest prior/cost: the only unsearched *shape class*
   (denominator-2 u, invisible to every monic box and to
   unit-only α-reduction K1a) at low weights, and completing
   it makes K2a quotable — sparse height-≤1 shape closed in
   both integral and denominator-2 forms. Discount: lane B
   (deg≤12) found no hit at all, so shape is not obviously
   populated; extension gate (a≥3, w7+) stays shut without a
   signal from this lane.
2. **(16,7) |2| present, c0>0 half** — 40,680,640, **1 lane**
   (crack48 deferred half; c0<0 dead, hits=0, EXIT:0).
   Cheapest live lane in the queue and completes the
   deg13..16 w7 |2| family. Prior low-medium: w7 |2| at
   deg13/14/15 + (16,7) neg all dead, sole hit anywhere in
   family was crack25 rediscovery — but at ~half the cost of
   rank 3 it wins on prior/cost.
3. **(16,6) |3| present, c0>0 half** — 63,903,840, **1 lane**
   (crack47 deferred half). Completes (15,6)+(16,6) and with
   them deg13..16 w5..6 |3|. w6 is a better prior shape than
   w7/w8, but the family is 7/8 dead by candidate count
   ((13..15,6) + neg half, all hits=0) and the lane is the
   largest single-lane item here — (15,6) alone took 258.8s
   at 85.2M, so budget full cap / low contention.
4. **deg17 w7 |3| pilot, 4 lanes only** — cells 15/23, both
   halves, 27,035,008 + 31,135,104 per half
   (`swarm116_deg17_pilot_plan.md`, gates G0–G4 pre-registered).
   Pilot lanes are bankable coverage (4/72), but the real
   purchase is timing information: full box is 2,110,524,416 /
   72 lanes, w7 |3| already dead at deg13..16 (~3.0B tested,
   hits=0), so hit prior per lane is the lowest of ranks 1–4
   and mass-queueing 68 more lanes needs the pilot gates
   *plus* a fresh prior decision — green timing alone does
   not justify 72 lanes. Do not start deg18 w7 |3|
   (3,261,719,552, quarter-split) before deg17 verdict.
5. **w8 |2| present, (14,8) then (15,8)** — 112,020,480 /
   224,040,960 (crack36 deferred). ~2 + ~4 lanes at safe
   piece sizes (c0-value pieces as crack60/73, ~105M pieces
   ran 219.5s — near cap, prefer halves of pieces under
   contention). Prior below w6/w7 lanes: w8 |2| dead at
   deg≤13 and (16,8) c0=-2, no hit in family; value is
   mostly family completion. (14,8) before (15,8) strictly
   by degree+cost.
6. **(16,8) remainder** — c0>0 half 210,038,400 (~2–4 lanes)
   **plus** c0=-1 piece 104,607,360 whose crack73 rerun
   outcome is not on disk. First action is bookkeeping, not
   search: find/confirm crack73 RESULT; re-queue c0=-1 only
   if no banked RESULT exists. Largest, highest-degree w8
   territory — last by prior/cost.
7. **deg18 w7 |3| present** — 3,261,719,552, quarter-split,
   ~144 lanes. Only after deg17 pilot + mass-queue decision;
   on current evidence (w7 |3| dead deg13..16, deg17
   untested) this is the lowest prior/cost item named.
   Unstaffed w≥8 |3|, |c|≥4, dense, deg≥19 unreduced: no
   price/prior claimed, not queued (ledger, unchanged).

Suggested dispatch order if slots free in parallel: 1+2+3
immediately (3 lanes, disjoint, each completes a family);
pilot (4) alongside only if contention stays representative
per its run conditions — note ranks 1–3 running concurrently
*is* representative contention, record it. w8 (5,6) after.

RESULT swarm116_c19_live_queue audit_only=1 executed=0 rank1=nonmonic_a2_laneA:79488304_1lane rank2=(16,7)abs2_c0pos:40680640_1lane rank3=(16,6)abs3_c0pos:63903840_1lane rank4=deg17_w7_abs3_pilot4of72 rank5=w8_abs2_(14,8):112020480_then_(15,8):224040960 rank6=(16,8)_c0pos:210038400_plus_c0neg1:104607360_unquotable_verify_crack73 rank7=deg18_w7_abs3:3261719552 ledger_corrections=(15,6)_dead,(16,6)neg_dead,a2_laneB_dead,(13,8)_dead,(16,8)c0neg2_dead span=5/6 delta_paid=0 closes=0 grh=1 EXIT:0

## Friction footer

- Slowed by: the ledger's live list was already stale in
  three places ((15,6), a=2 lane B, (16,6) neg half all
  executed after the deferrals it quoted) — ranking from the
  ledger alone would have re-queued ~199M dead candidates.
  Rule: before queueing any "deferred" cell, grep drafts for
  its executed RESULT under *any* crack label (crack44 cell
  rerun, crack47, crack99), keying on (deg, w, profile,
  piece), per the ledger's own label-vs-territory rule.
- Guessed: all priors (judgement from hit shapes + dead-box
  counts, no density model); lane counts for w8 pieces
  extrapolated from crack60's 105M/219.5s; crack73 rerun
  outcome unknown — treated as unquotable, not dead.
- Rule that would help: a lane that times out and reruns
  must land its RESULT in the script header or a named note
  before the swarm closes; header saying "see runtime output"
  (crack73) leaves territory in limbo. Measure: zero
  executed-but-unquotable pieces at next ledger audit.
