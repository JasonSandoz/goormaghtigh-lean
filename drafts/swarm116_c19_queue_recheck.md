# swarm116 C19 queue recheck — live-queue ranks vs executed RESULTs

Audit only 2026-12-21; this note is the only write. No
execution/git/Lean/GHA/CAS. Method: every rank in
`swarm116_c19_live_queue.md` re-grepped across `drafts/`
(*.md/*.py/*.log/*.json) keyed by (deg, w, profile, piece)
and by exact candidate count, not by crack label. Ceilings
whole: span 5/6, missing c5+c6=1, isoUsed=1, kerDimUpper=7,
GRH=1, delta_paid=0, closes=0. Verdict: **ranks 1, 2, 3, 5
are all already dead** — the live queue itself is stale in
four places, ~527M candidates. Only ranks 4, 6, 7 survive,
and rank 6 is half-unquotable.

## Struck dead (do not re-queue)

- **Rank 1, non-monic a=2 lane A (deg13..18, w1..6, |c|≤2,
  odd-present, 79,488,304): DEAD via crack61**, under the
  R2-A label the queue/verify notes missed. Identical
  territory (same count formula C(m−1,w−1)(4^w−2^w), same
  profile): `RESULT crack61 c19_R2A_a2_deg13_18_w_le6=1
  tested=79488304 deferred=[] hits=0 raising=0
  unresolved=0 EXIT:0` (two runs, 193.4s + 29.3s).
  With lane B (crack99_nonmonic_a2, 49,831,520, hits=0,
  EXIT:0) the whole a=2 sparse |c|≤2 shape is dead and
  **K2a is quotable whole** — contrary to
  `swarm116_c19_a2_laneA_verify.md`, which prices a lane-A
  dispatch that would re-run dead territory. Extension
  gate (a≥3, w7+, |c|≥3) stays shut: no hit, no
  exact-norm passer, no populated-shape signal in either
  lane.
- **Rank 2, (16,7) |2| present c0>0 (40,680,640): DEAD
  via crack49** (`RESULT crack49 C19_deg16_w7_abs2_present=1
  half=c0_pos tested=40680640 hits=0 raising=0`, EXIT:0,
  127.3s; cf. `swarm116_c19_16_7_c0pos_spec.md`, which
  already flags queue rank 2 stale). With crack48 (c0<0)
  the (16,7) cell 81,361,280 is exhausted; deg13..16 w7
  |2| family complete, hits=0 throughout bar crack25
  rediscovery.
- **Rank 3, (16,6) |3| present c0>0 (63,903,840): DEAD
  via crack47 pos** (`RESULT crack47
  c19_cell_(16,6)_abs3_present=1 executed_half=pos
  tested=63903840 hits=0 raising=0`, EXIT:0, 222.0s; cf.
  `swarm116_c19_16_6_c0pos_spec.md` DO_NOT_RUN). The queue
  recorded only the neg half as dead; both halves are
  banked, whole cell 127,807,680 exhausted, and with
  (15,6) (crack44 rerun) deg13..16 w5..6 |3| is complete.
- **Rank 5, w8 |2| (14,8) 112,020,480 then (15,8)
  224,040,960: BOTH DEAD.** (14,8): crack51 c0<0 +
  crack55 c0>0, 56,010,240 each, hits=0, EXIT:0
  (134.0s/148.8s). (15,8): crack56 c0<0 + crack64 c0>0,
  112,020,480 each, hits=0, EXIT:0 (223.8s/172.3s).
  w8 |2| is now dead at deg13,14,15 whole and (16,8)
  c0<0 modulo crack73 (below); no hit in family.

Adjacent, also newly dead since the queue's sources:
crack70 cell2 (12,9,|3|,c0=−3,c_top=−1, 46,189,440,
hits=0, EXIT:0, 39.5s, `swarm116_crack70_cell2.md`) —
the (12,9) |3| box 1,619,566,080 is now 36/36, so
`swarm116_c19_next_territory.md`'s recommended lane is
likewise stale. deg14/15/16 w7 |3| complete (crack100/101
last; caveat crack74/84/92 headerless, per next_territory).

## Surviving queue, reranked

1. **deg17 w7 |3| pilot, 4 lanes** (old rank 4; cells
   15/23, both halves, 27,035,008 + 31,135,104 per half;
   `swarm116_deg17_pilot_plan.md` gates G0–G4). No
   deg17 w7 |3| RESULT exists on disk (grep by deg/count:
   only the queue note itself). Now the top item by
   default, not by improved prior: w7 |3| dead deg13..16
   (~3.0B, hits=0), so the purchase is still timing
   information for the 2,110,524,416 / 72-lane box, and
   green timing alone still does not license mass-queue.
2. **(16,8) |2| c0>0 half** (old rank 6; pieces c0=+1
   104,607,360 + c0=+2 105,431,040 = 210,038,400, 2 lanes
   at crack60's realised 105M/219.5s, prefer split under
   contention). No RESULT for either piece on disk.
   Completes w8 |2| deg13..16 — family-completion value
   only; prior lowest of the survivors bar deg18.
   **Bookkeeping first:** c0=−1 piece (104,607,360,
   crack73) still has no RESULT/EXIT on disk (header:
   timeout-124 serial run, Pool(4) rerun, "see runtime
   output"; no crack73 mention in any other note). Until
   that outcome is banked or the piece re-run, (16,8)
   c0<0 and hence the whole w8 family kill is unquotable
   even after rank 2 here lands.
3. **deg18 w7 |3| present** (old rank 7; 3,261,719,552,
   quarter-split ~144 lanes). No RESULT on disk. Only
   after deg17 pilot + explicit mass-queue decision;
   lowest prior/cost named. Unstaffed w≥8 |3|, |c|≥4,
   dense, deg≥19, a≥3/w7+ non-monic: no price/prior
   claimed, not queued (unchanged).

Net: dispatchable now = pilot 4 lanes + (16,8) c0>0
2 lanes (disjoint), with crack73 outcome recovery as a
zero-search prerequisite for quotability. Everything the
old queue put first (ranks 1–3, 5) must not be dispatched.

RESULT swarm116_c19_queue_recheck audit_only=1 executed=0 struck_dead=rank1_a2_laneA_crack61:79488304,rank2_(16,7)abs2_c0pos_crack49:40680640,rank3_(16,6)abs3_c0pos_crack47:63903840,rank5_(14,8)_crack51+55:112020480,(15,8)_crack56+64:224040960 all_hits0_EXIT0 K2a_quotable_whole=1 adjacent_dead=crack70_cell2_(12,9) reranked=1:deg17_w7_abs3_pilot4of72,2:(16,8)abs2_c0pos:210038400_2lanes_plus_crack73_c0neg1_unquotable,3:deg18_w7_abs3:3261719552 span=5/6 delta_paid=0 closes=0 grh=1 EXIT:0

## Friction footer

- Slowed by: the live queue repeated the exact failure it
  diagnosed in the ledger — deferral records quoted,
  executed RESULTs under other labels missed (lane A as
  crack61/R2-A, halves as crack47pos/49/51/55/56/64).
  Two same-day spec notes (16_6, 16_7) and the a2 verify
  note each caught at most one; none re-grepped the whole
  queue. Rule: any queue/ledger note must carry, per rank,
  the grep keys (deg,w,profile,piece,count) and a
  recheck date; a rank without a fresh count-keyed grep
  is presumed stale. Measure: zero dead ranks at next
  recheck.
- Guessed: rerank priors inherited from the queue
  (judgement, no density model); (16,8) lane sizing from
  crack60 alone; crack73 outcome still unknown — treated
  as unquotable, neither dead nor live.
- Rule that would help: script headers are the RESULT
  bank — a lane is not done until its header carries
  RESULT+EXIT (crack73 still violates this; crack74/84/92
  likewise). Audit headers, not note titles, when
  striking territory.
