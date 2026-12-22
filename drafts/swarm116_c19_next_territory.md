# swarm116 C19 next producer territory (audit, no execution)

Read-only audit of `drafts/crack*.py` headers + `drafts/swarm11*.md`
RESULT lines. No search/CAS/Lean/GHA/git run; this note is the only write.
C19 ceiling throughout: span 5/6, missing c5+c6=1, isoUsed=1,
delta_paid=0, closes=0, GRH whole. A raising hit anywhere still owes
iso + saturation + Coleman + delta_class.

## Just exhausted (do not re-queue)

- **deg16 w7, coeffs -3..3, |3| present: all 36/36 cells, hits=0.**
  Box 1,319,077,760 = 20x38,918,880 + 16x33,793,760 (exact (c0,c_top)
  partition, supports C(15,6)=5,005). Cells 0-6 banked under crack81
  label, 8-27/29-31 under crack97 (per `swarm116_crack97_coverage.md`),
  and the six then-open cells now banked in swarm116 notes: cell7
  (-2,-2) and cell28 (2,2), 33,793,760 each; cells 32-35
  (3,-1)/(3,1)/(3,2)/(3,3), 38,918,880 each — all `RESULT crack97
  ... hits=0 raising_hits=0 kill_subcell<N>_as_producer=1`, EXIT:0.
- **deg14 w7, coeffs -3..3, |3| present: 12/12 c0 x half subcells
  nominally, hits=0.** Box 452,255,232 = 4x40,030,848 (c0=+-3) +
  8x36,516,480 (c0=+-1,+-2); crack100 (c0=+1/half0) and crack101
  (c0=+1/half1), 36,516,480 each, RESULT hits=0 EXIT:0, were the last
  two. Caveat carried from both headers: crack74/84/92 have no
  in-file Result, so "12/12" is nominal, not fully quotable.
- Sanity: deg15 w7 |3| also complete (crack75 cells 0-7 + crack85
  cells 8-35, box 791,446,656), so w7 |3| is done at deg14/15/16.

## NEXT lane (recommended): crack70 cell2 — sole hole in deg12 w9

Territory: C19 monic u deg12, weight exactly 9, lower coeffs
-3..3, c0!=0, at least one |c_i|=3, exact (c0,c_top) cell2 =
**(-3,-1)**. This is the only unbanked cell of its partition:
RESULT lines with hits=0/EXIT:0 exist for cells 0,1,3-35
(`swarm112/113/114/115_crack70_cell<N>.md`, cell0 also
`swarm115_crack70_cell0_verify.md`); no `executed_cell=2` RESULT and
no cell2 note exist in drafts/.

Partition counts (crack70.py header, asserted in code):
- Supports C(11,8)=165 ({0} plus 8 of positions 1..11);
  assignments/support 6^9-4^9=9,815,552; box
  165x9,815,552 = **1,619,566,080**.
- 36 cells: 20 endpoint-|3| cells of 165x6^7=46,189,440 and
  16 interior cells of 165x(6^7-4^7)=43,486,080
  (20x46,189,440+16x43,486,080=1,619,566,080).
- Banked 35/36 cells = **1,573,376,640** tested, hits=0 (matches the
  `deferred_count` printed by endpoint cells). Remaining: cell2 only,
  **46,189,440** (c0=-3 supplies |3|, middle 7 coeffs free in 6 values:
  165x279,936).

Disjointness: from crack32 deg9..12 w9 coeffs -2..2 |2| present by
|3| present; from all w<=8 coeff-3 families (crack35/44/70-neighbours
aside) by weight 9; from deg14/15/16 w7 above by degree+weight.
No other crack lane covers (12,9,|3|,c0=-3,c_top=-1).

Lane size: one cell, `timeout 300 python3 -u drafts/crack70.py 2`
(script already takes cell index; no new script needed). Neighbouring
endpoint cells of identical size ran EXIT:0 in 147.5s (cell0),
151.2s (cell35), 200.2s (cell3) — fits the <=300s cap with margin,
budget the full 300s under swarm contention. Kill criterion
pre-registered in crack70.py: hits=0 kills cell2 only, which would
close the whole (12,9) |3| box as producer; span/delta/closes
unchanged either way unless raising_hits>0.

## Runner-up after cell2 (not yet priced as lanes)

- **deg17 w7 |3| present** (w7 |3| done at deg13/14/15/16; deg17 w5/w6
  |3| done via crack52, deg17 w7 coeffs -2..2 done via crack43):
  supports C(16,6)=8,008, box 8,008x263,552=2,110,524,416;
  (c0,c_top) cells 20x62,270,208 + 16x54,070,016. A whole cell is
  ~1.6x a crack97 cell (100-196s observed) => 160-320s, too risky
  unsplit; split each cell by support-half (~31.1M/27.0M per lane,
  72 lanes) to stay <=300s. Needs a new crack script (copy crack97,
  M=17, add half index) — design only here, not executed.
- deg18 w7 |3| is larger still (box 3,261,719,552; cells
  96,235,776/83,562,752) and should queue after deg17, quarter-split.

Friction footer: main trap was label-vs-territory — deg16 cells 0-6
are banked as crack81 not crack97, and deg15 cells 0-7 as crack75
not crack85; globbing one label falsely re-opens killed cells.
Conversely crack70's 35 notes look complete until the cell indices
are enumerated (cell2 missing; `*cell2*` glob matches cell20-29).
deg14 "complete" still rests on crack74/84/92 without in-file
Results — quote as nominal. No execution performed per brief, so
cell2 timing is extrapolated from same-size neighbours, not measured.
