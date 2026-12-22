# swarm133 crack102 bank (header-bank lane, no run)

Snapshot: 2026-12-22T11:47Z, from `grep -h "^RESULT crack102"
drafts/crack102_cell*_half*.log` + `EXIT:0` in same log.
No crack102 run / GHA / git in this lane. Concurrent lanes had
just created cell16 half0/half1 and cell17 half1 logs with no
RESULT yet at snapshot: in-flight, **not banked, not killed**,
counted remaining below. Re-grep before dispatching any cell.

Ceiling unchanged: span 5/6, c5+c6=1 missing, isoUsed=1,
kerDimUpper=7, delta_paid=0, closes=0, GRH=1. H2 open.
All banked lanes: hits=0, raising_hits=0, kill=1, EXIT:0.

## Totals

- Banked: 32/72 half-lanes; fully killed cells
  16/36: 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 23.
- Tested banked: 938,921,984 / 2,110,524,416 (44.5%).
- Remaining: 40 half-lanes, 20 cells:
  0, 16, 17, 18, 19, 20, 21, 22, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35; volume 1,171,602,432.
  (Endpoint half=31,135,104; interior half=27,035,008.)
- No half-banked cell at snapshot (every banked cell has
  both halves).

## Cells

| cell | (c0,c_top) | class | half0 | half1 | tested banked | status |
|---:|---|---|---|---|---:|---|
| 0 | (-3,-3) | endpoint | — | — | 0 | remaining |
| 1 | (-3,-2) | endpoint | kill=1 | kill=1 | 62,270,208 | KILLED (both halves) |
| 2 | (-3,-1) | endpoint | kill=1 | kill=1 | 62,270,208 | KILLED (both halves) |
| 3 | (-3,+1) | endpoint | kill=1 | kill=1 | 62,270,208 | KILLED (both halves) |
| 4 | (-3,+2) | endpoint | kill=1 | kill=1 | 62,270,208 | KILLED (both halves) |
| 5 | (-3,+3) | endpoint | kill=1 | kill=1 | 62,270,208 | KILLED (both halves) |
| 6 | (-2,-3) | endpoint | kill=1 | kill=1 | 62,270,208 | KILLED (both halves) |
| 7 | (-2,-2) | interior | kill=1 | kill=1 | 54,070,016 | KILLED (both halves) |
| 8 | (-2,-1) | interior | kill=1 | kill=1 | 54,070,016 | KILLED (both halves) |
| 9 | (-2,+1) | interior | kill=1 | kill=1 | 54,070,016 | KILLED (both halves) |
| 10 | (-2,+2) | interior | kill=1 | kill=1 | 54,070,016 | KILLED (both halves) |
| 11 | (-2,+3) | endpoint | kill=1 | kill=1 | 62,270,208 | KILLED (both halves) |
| 12 | (-1,-3) | endpoint | kill=1 | kill=1 | 62,270,208 | KILLED (both halves) |
| 13 | (-1,-2) | interior | kill=1 | kill=1 | 54,070,016 | KILLED (both halves) |
| 14 | (-1,-1) | interior | kill=1 | kill=1 | 54,070,016 | KILLED (both halves) |
| 15 | (-1,+1) | interior | kill=1 | kill=1 | 54,070,016 | KILLED (both halves) |
| 16 | (-1,+2) | interior | — | — | 0 | remaining |
| 17 | (-1,+3) | endpoint | — | — | 0 | remaining |
| 18 | (+1,-3) | endpoint | — | — | 0 | remaining |
| 19 | (+1,-2) | interior | — | — | 0 | remaining |
| 20 | (+1,-1) | interior | — | — | 0 | remaining |
| 21 | (+1,+1) | interior | — | — | 0 | remaining |
| 22 | (+1,+2) | interior | — | — | 0 | remaining |
| 23 | (+1,+3) | endpoint | kill=1 | kill=1 | 62,270,208 | KILLED (both halves) |
| 24 | (+2,-3) | endpoint | — | — | 0 | remaining |
| 25 | (+2,-2) | interior | — | — | 0 | remaining |
| 26 | (+2,-1) | interior | — | — | 0 | remaining |
| 27 | (+2,+1) | interior | — | — | 0 | remaining |
| 28 | (+2,+2) | interior | — | — | 0 | remaining |
| 29 | (+2,+3) | endpoint | — | — | 0 | remaining |
| 30 | (+3,-3) | endpoint | — | — | 0 | remaining |
| 31 | (+3,-2) | endpoint | — | — | 0 | remaining |
| 32 | (+3,-1) | endpoint | — | — | 0 | remaining |
| 33 | (+3,+1) | endpoint | — | — | 0 | remaining |
| 34 | (+3,+2) | endpoint | — | — | 0 | remaining |
| 35 | (+3,+3) | endpoint | — | — | 0 | remaining |

## Friction

- Header said PENDING while 32 lanes were already banked in
  logs/reports; concurrent lane reports explicitly deferred
  header banking to an integrator. This lane is that fold-in,
  but a snapshot header goes stale the moment cells 16/17
  (already in flight) land — next integrator must re-grep
  RESULT+EXIT, not trust this table for dispatch.
- Duplicate EXIT lines in several logs (script EXIT + lane
  wrapper EXIT) — grep counts must key on RESULT lines, not
  EXIT lines.
