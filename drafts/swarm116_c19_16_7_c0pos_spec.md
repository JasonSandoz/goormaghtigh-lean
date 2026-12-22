# swarm116 C19 (16,7) |2| c0>0 half — exact spec (audit only)

Read-only audit 2026-12-21; this note is the only write. No
execution/git/Lean/GHA/CAS by author. Source:
`swarm116_c19_live_queue.md` rank 2.

## Verdict: ALREADY EXECUTED — do not re-queue / re-run

The queue's rank-2 item is stale. `drafts/crack49.py` already
executed exactly this half and banked a RESULT in its header:

```
RESULT crack49 C19_deg16_w7_abs2_present=1 half=c0_pos
executed=[(16,7,c0_pos)] deferred=[]
other_half_done=[(16,7,c0_neg,crack48_no_hit)]
half_count=40680640 other_half_count=40680640
halves_sum=81361280 full_cell=81361280 tested=40680640
root_survivors=5181 norm_survivors=23 exact_norm_pass=16
hits=0 raising_hits=0 ramified_square=16 ramified_other=0
t19_span=5/6->5/6 kill_executed_half_as_producer=1
delta_paid=0 closes=0 grh=1
EXIT:0   (127.3s, 2026-12-21)
```

With crack48's c0<0 half (tested=40,680,640, hits=0,
raising=0, EXIT:0, 197.6s), cell (16,7) — 81,361,280 — is
fully killed as a producer, and the deg13..16 w7 |2| family
completion the queue priced at rank 2 is already banked.
Ceilings unchanged: C19 span 5/6, missing c5+c6=1,
isoUsed=1, kerDimUpper=7, GRH=1, delta_paid=0, closes=0.
Queue action: strike rank 2; promote ranks below it.

## Exact script / invocation / counts (for the record)

- Script: `drafts/crack49.py` (no new script needed; it is
  crack48 with only the sign filter flipped — verified by
  diff: `HALF='c0_pos'`, `half_assignments` returns
  `A[A[:,0]>0]`, sign asserts `>0` at self-test, survivor,
  and per-hit sites, RESULT label; machinery otherwise
  identical). It imports crack36 machinery verbatim
  (`build_base`, `screen_mats`/`ROOT_PRIMES`, `norm_screen`,
  `verify_hit`), plus `orbit_coords`, `crack19`,
  `mumford_gap`; all present on disk. `T,M,W = 19,16,7`
  hard-coded; no argv selector (`assert len(sys.argv)==1`).
- Invocation (as executed; re-run only if a repeat is ever
  explicitly authorised — it would re-test dead territory):
  from repo root, `timeout 300 python3 -u drafts/crack49.py`
  with no arguments. Header budget: timeout<=300; realised
  127.3s, so 1 lane at the frozen cap.
- Territory: monic u, deg 16, weight 7, lower coeffs in
  {-2,-1,0,1,2}, c0 != 0, at least one |ci|=2, c0>0 half.
- Counts (asserted in code): position sets C(15,6)=5,005;
  assignments per set 4^7-2^7=16,256, split 8,128/8,128 by
  c0 sign (c0=2: 4^6=4,096; c0=1: 4^6-2^6=4,032); half
  5,005*8,128=40,680,640; halves sum 81,361,280 =
  `box_count(16,7)`. Partition exact: c0!=0 always, so
  c0<0 xor c0>0 is exhaustive and disjoint; asserted against
  the full assignment array, plus sparse-vs-brute,
  known-hits-survive, batch-det-vs-exact-norm, and mutation
  (norm 13573979) self-tests; tested count asserted vs
  closed form.
- Scoring/kill semantics: exact Norm+square, separability,
  `reconstruct_v_exact`, own u|v^2-f_19 asserted per hit;
  scored vs base D0+orbit+D14+crack20 (base span 5/6,
  c5+c6=0 asserted), raising iff c5+c6=1. Banked outcome
  hits=0 kills this half (and with crack48 the whole cell)
  as producer only; proves nothing re (14,8),(15,8),(16,8),
  w>=9 deg>=13, |c|>=3, deg17..18. A hit would still have
  owed iso discharge, independence, saturation, Coleman,
  delta_class.

RESULT swarm116_c19_16_7_c0pos_spec audit_only=1 executed=0 already_executed=crack49 tested=40680640 hits=0 raising_hits=0 EXIT_banked=0 elapsed_banked=127.3s cell_16_7=81361280_fully_killed_with_crack48 queue_rank2=stale_strike span=5/6 delta_paid=0 closes=0 grh=1 EXIT:0

## Friction footer

- Slowed by: the live queue listed as live a half that
  crack49 had already killed — same staleness class the
  queue itself flagged in the ledger (three places), now
  recurring one level up. Grep for the executed RESULT
  under any crack label before dispatching rank 2 would
  have saved a 40.7M-candidate duplicate lane.
- Guessed: nothing load-bearing; invocation reconstructed
  from header (`timeout<=300 python3 -u`, no argv assert)
  rather than a logged command line, which is not on disk.
- Rule that would help: queue notes carry a "checked
  against drafts/ as of <time>" stamp and dispatchers
  re-grep the (deg,w,profile,piece) RESULT key at launch,
  not at queue-writing time. Measure: zero duplicate lanes
  dispatched from stale queue ranks.
