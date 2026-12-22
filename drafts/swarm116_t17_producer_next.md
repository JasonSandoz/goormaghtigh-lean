# swarm116 t17 producer next — disjoint unkilled territory, partitioned ≤300s/lane

Light read-only audit; this note only. No execution/git/Lean/GHA/dispatch.
Sources: `drafts/crack19.py`–`crack31.py` headers/RESULT lines,
`drafts/swarm112_crack30_audit.md`, `drafts/swarm116_t17_gha_audit.md`,
`drafts/swarm116_t17_routeB_prep.md`, `drafts/swarm112_saturation_next.md`.

## State the producer would serve (isoUsed=2 caveat, load-bearing)

t17 span is **5/5 in the computed kernel only** (crack30: two exact
raising hits, deg8 w6 coords [1,1,1,1,0] and deg12 w8 [1,0,1,1,1],
each x4=1, independently audited swarm112). But `isoUsed=2`,
`kerDim=5`, **`kerDimUpper=7` — quote the upper, never bare 5**
(diag run 50900521298, verdict `genuine_routeA_closed`, control 7/7,
exactCertAccepted=0/70; Route B m5/m6 pool at exact cap 120→400 is
the explicit Jason/main decision still owed, swarm116 routeB prep).
Consequences for any producer lane:

- No hit can "raise" the span as currently scored: the computed
  5-dim span is already full, so every new class is non-raising in
  present coords by construction. A producer lane is a **hedge /
  basis-redundancy** buy only: banked extra classes could become
  independent if iso discharge enlarges/moves the kernel coords
  (true s may be 7, needing 2 more), and low-degree hits are
  cheaper Coleman-log material if kerDim stays 5.
- It buys no iso discharge, no cond2 row, no saturation, no
  delta_class. `GRH=1, delta_paid=0, closes=0` whatever it finds.
- Sequencing: not critical path. If Route B returns
  `routeb_exhausted_lt2` (the only kill), t17 is deprioritised and
  producer spend stops; staff these lanes only as moonshot filler
  in parallel with, or after, the cap400 decision — never instead
  of it. Every hit must be recorded with full u+v+coords
  (raising or not) or it cannot be re-scored post-iso.

## Killed territory at t17 (do not re-staff)

- deg≤4 boxes (mumford_gap); ternary u deg5..16 exhaustive to
  g=16 (crack19 deg5..12, crack21 deg13..16, produced 4th dir.);
  sparse w≤3 |c|≤3 + w4 ternary (crack20).
- deg13..16: quaternary w4..6 some |c|=2 (crack23, 32,428,080,
  kill=1); |c|=3-present w4..6 (crack26/28/29 — w≤6 |c|≤3 sparse
  deg13..16 closed); w7 deg13 some |c|=2 (crack31, 15,020,544,
  kill=1; its base_span=4/5 header predates the crack30 fold,
  box kill unaffected).
- deg5..12 w5..8, coeffs −2..2, some |c|=2 (crack30, 49,699,584
  per slice, exhausted; produced the two raising hits above).

## Next disjoint territory, partitioned (counts exact, closed form)

Count per cell: C(m−1,w−1)·(4^w−2^w) for coeffs −2..2 with some
|c|=2; C(m−1,w−1)·(6^w−4^w) for coeffs −3..3 with some |c|=3.
All lanes: monic u, c0≠0, t17 only. Planning rate 0.5M/s
(conservative vs realised crack30 ≈0.62M/s, crack33 ≈1.0M/s,
crack31-quoted 0.87–1.38M/s; contention timeouts crack23/28 are
the reason for the discount): every lane below is ≤81.4M, i.e.
≤163s at planning rate, ≤300s even at 0.27M/s. No lane needs a
cap raise; time-guard + named deferral per crack35/37 precedent.

### Lane A (first): |c|=3-present, deg5..12, w5..6 — 44,673,024
- w5: 792·6,752 = 5,347,584; w6: 924·42,560 = 39,325,440.
  (Same box shape crack33 killed at C19; never run at t17.)
- Disjoint: |3| present vs crack30/31/23 coeffs −2..2; deg≤12
  vs crack26/28/29 deg13..16; w≥5 vs crack20.
- Cheapest lane, lowest degrees (best log-height hedge). One lane;
  split w5/w6 only under contention.

### Lane B: some |c|=2, no |3|, deg5..12, w9 — 57,559,040
- 220·261,632 (m9..12 cells 261,632 / 2,354,688 / 11,773,440 /
  43,169,280). Per crack30's friction rule (price deg≤12 w9+
  coeff-2 before deg13..g remainders, applied at C19 by crack32).
- Disjoint: w9 vs crack30 w5..8; no-|3| vs Lane A; |2| vs ternary.
- Follow-on, separate lanes, not bundled: w10 = 69,138,432;
  w11 = 50,307,072; w12 = 16,773,120 (each ≤300s alone).

### Lane C: some |c|=2, w7, deg14..16 — 158,073,344, as 3 lanes
- deg14: 1,716·16,256 = 27,895,296; deg15: 3,003·16,256 =
  48,816,768; deg16: 5,005·16,256 = 81,361,280 (sum matches
  crack31's stated remainder). One degree per lane — combined
  158M has no 2× contention margin under 300s (crack31's own
  shrink logic).
- Disjoint: deg14..16 vs crack31 deg13; w7 vs crack23 w4..6;
  coeffs −2..2 (no |3|) vs crack26/28/29.
- Ranked last: highest degrees, worst log-height, and crack31's
  deg13 cell at this weight produced 0 hits.

### Explicitly not next
|c|=3 w7 deg7..12 (208,733,184; partitionable by degree, m12
cell alone 121,761,024) and w8 (798,969,600) at t17; w≥8
deg13..16; |c|≥4; deg≥17 (m>g, unreduced — C19 R3 analogue,
unpriced at t17); non-monic. Each is a fresh priced ask after
A–C, and none outranks the Route B cap400 decision.

## Acceptance / kill per lane (pre-registered)

Hit = separable monic u, exact u | v²−f_17 asserted, u+v+coords
printed (non-hits too if any exact-norm passer). Kill token is
per-lane only (`kill_lane_as_producer=1`); absence proves nothing
beyond the executed box and does not touch isoUsed=2/kerDimUpper=7.
Missing RESULT = failure even at EXIT:0; deferred cells named in
RESULT, never silently dropped.

RESULT swarm116_t17_producer_next span=5/5_computed_kernel_only isoUsed=2 kerDimUpper=7 routeB_cap400_decision_owed=1 killed=ternary_deg5_16,sparse_wle4,deg13_16_w4_6_abs2,deg13_16_w4_6_abs3,w7_deg13_abs2,deg5_12_w5_8_abs2 next_laneA_abs3_deg5_12_w5_6=44673024 laneB_abs2_deg5_12_w9=57559040 laneC_abs2_w7_deg14/15/16=27895296/48816768/81361280 planning_rate=0.5M/s max_lane_s_at_rate=163 lane_cap_s=300 raising_possible_in_current_coords=0 value=hedge_basis_redundancy_only GRH=1 delta_paid=0 closes=0 EXIT:0

Friction footer: t17 producer state is scattered across crack
headers written at three different span values (3/5, 4/5, 5/5) —
crack31's header still quotes base_span=4/5 post-crack30, and
STATUS headline t17 4/5 lags the crack30 fold; the killed-box
list above had to be reassembled from 8 file headers. Rule:
crack RESULT lines already carry base/combined span + isoUsed —
fold those into one t17 producer ledger row in STATUS on the
next material change so the next audit is a lookup, not a
reconstruction. No execution/git/Lean/GHA performed; this note
only.
