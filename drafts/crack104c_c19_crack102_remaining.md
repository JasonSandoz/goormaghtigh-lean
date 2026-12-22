# crack104c — C19 crack102 deg17 remaining inventory (no run)

Snapshot 2026-12-22T17:08Z. Inventory only: no crack102 run,
no Lean/heavy CAS, no git. Caps frozen (`timeout 300`/lane).
Sources: `drafts/swarm133_crack102_bank.md` (32/72 at
2026-12-22T11:47Z), swarm133 cell16/17 sheets, swarm134
cell18/19 sheets, verified directly against logs:
`grep -h "^RESULT crack102" drafts/crack102_cell*_half*.log`
= 40 lines, 40 logs, every one `hits=0 raising_hits=0
kill=1` with `EXIT:0` in the same log. Re-grep before any
dispatch — concurrent lanes make this snapshot stale.

Ceiling unchanged: C19 span **5/6, gap c5+c6=1 missing**,
isoUsed=1, kerDimUpper=7, delta_paid=0, closes=0, GRH=1.
H2 open. No raising hit anywhere banked.

## Totals (grep-verified)

- Banked/killed: **40/72 half-lanes**, **20/36 cells fully
  killed** (both halves each; no half-banked cell):
  1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17,
  18, 19, 23. (swarm133 bank's 16 cells + 16, 17, 18, 19.)
- Tested banked: 1,171,602,432 / 2,110,524,416 (55.5%)
  = 9 interior cells × 54,070,016 + 11 endpoint cells ×
  62,270,208.
- Remaining: **32 half-lanes / 16 cells**, volume
  938,921,984 = 7 interior × 54,070,016 + 9 endpoint ×
  62,270,208. No log file exists for any remaining cell.
- Half-lane bounds: interior tested=27,035,008
  (4004 supports × 6,752), endpoint tested=31,135,104
  (4004 × 7,776); half0=SUPPORTS[:4004],
  half1=SUPPORTS[4004:].

## Remaining cells

| cell | (c0,c_top) | class | halves owed | tested owed |
|---:|---|---|---|---:|
| 0 | (-3,-3) | endpoint corner, G4-held | half0, half1 | 62,270,208 |
| 20 | (+1,-1) | interior | half0, half1 | 54,070,016 |
| 21 | (+1,+1) | interior | half0, half1 | 54,070,016 |
| 22 | (+1,+2) | interior | half0, half1 | 54,070,016 |
| 24 | (+2,-3) | endpoint | half0, half1 | 62,270,208 |
| 25 | (+2,-2) | interior | half0, half1 | 54,070,016 |
| 26 | (+2,-1) | interior | half0, half1 | 54,070,016 |
| 27 | (+2,+1) | interior | half0, half1 | 54,070,016 |
| 28 | (+2,+2) | interior | half0, half1 | 54,070,016 |
| 29 | (+2,+3) | endpoint | half0, half1 | 62,270,208 |
| 30 | (+3,-3) | endpoint corner, G4-held | half0, half1 | 62,270,208 |
| 31 | (+3,-2) | endpoint | half0, half1 | 62,270,208 |
| 32 | (+3,-1) | endpoint | half0, half1 | 62,270,208 |
| 33 | (+3,+1) | endpoint | half0, half1 | 62,270,208 |
| 34 | (+3,+2) | endpoint | half0, half1 | 62,270,208 |
| 35 | (+3,+3) | endpoint corner, G4-held | half0, half1 | 62,270,208 |

Killed cells for the record (both halves, kill=1, EXIT:0):
1 (-3,-2), 2 (-3,-1), 3 (-3,+1), 4 (-3,+2), 5 (-3,+3),
6 (-2,-3), 7 (-2,-2), 8 (-2,-1), 9 (-2,+1), 10 (-2,+2),
11 (-2,+3), 12 (-1,-3), 13 (-1,-2), 14 (-1,-1),
15 (-1,+1), 16 (-1,+2), 17 (-1,+3), 18 (+1,-3),
19 (+1,-2), 23 (+1,+3).

## Exact next cells (B3 canonical queue, per class)

Per `drafts/crack102.py` header B3 + `swarm125` queue rule:
ascending cell within class, half0 before half1, skip
banked, corners {0,5,30,35} held out until G4 (5 already
banked; 0/30/35 still held), batches of 2 interior +
2 endpoint lanes. Next batch, exact:

| # | cell (c0,c_top) | half | tested exact | command |
|---|---|---|---:|---|
| 1 | 20 (+1,-1) int | half0 | 27,035,008 | `timeout 300 python3 -u drafts/crack102.py 20 0` |
| 2 | 20 (+1,-1) int | half1 | 27,035,008 | `timeout 300 python3 -u drafts/crack102.py 20 1` |
| 3 | 24 (+2,-3) end | half0 | 31,135,104 | `timeout 300 python3 -u drafts/crack102.py 24 0` |
| 4 | 24 (+2,-3) end | half1 | 31,135,104 | `timeout 300 python3 -u drafts/crack102.py 24 1` |

Batch volume 116,340,224; if all bank raising=0, remaining
falls to 28 half-lanes / 822,581,760, span still 5/6.
Following batches in queue order: (21 int + 29 end),
(22 int + 31 end), (25 int + 32 end), (26 int + 33 end),
(27 int + 34 end), then interior 28 alone (endpoint
non-corner queue exhausted) and corners 0/30/35 only via
G4 monitored batch. Pre-launch per lane: re-grep
`cell=<n> piece=half<h>` in `drafts/crack102_cell*_half*.log`;
a banked RESULT+EXIT cancels that lane. Bankable iff
EXIT:0 + tested exact + kill field present; raising_hits≥1
stops the queue for independent re-verification, ceiling
unmoved in the producing lane. Timeout 124 banks nothing,
cap does not raise.

RESULT crack104c_c19_crack102_remaining banked=40/72_half-lanes cells_killed=20/36 tested=1171602432/2110524416 remaining=32_half-lanes_16_cells volume_remaining=938921984 remaining_cells=0,20,21,22,24,25,26,27,28,29,30,31,32,33,34,35 corners_held=0,30,35 next_batch=20h0,20h1,24h0,24h1 next_tested=27035008_int_31135104_end cap=timeout300_frozen span=5/6 gap=c5+c6=1 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1 executed=0 EXIT:0

## Friction footer
- Slowed by: nothing material; narrow RESULT grep over
  `crack102_cell*_half*.log` is fast. swarm133 bank header
  (32/72) and crack102.py header snapshot are both stale
  by cells 16–19 — logs are the only dispatch authority.
- Guessed: nothing; counts, (c0,c_top), tested and queue
  order all grep/header-verified. Note corner cell5 is
  banked despite B3 corner holdout — recorded as-is, not
  explained by sources read here.
- Rule that would help: banking lane refreshes the
  crack102.py header count in the same turn a batch lands
  (B2), so inventory lanes don't have to reconcile three
  snapshots.
