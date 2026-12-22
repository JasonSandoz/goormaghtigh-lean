# swarm116 C19 deg17 w7 |3| support-half split spec (design only)

Runner-up territory from `drafts/swarm116_c19_next_territory.md`,
priced as lanes. NO script created or executed for this note; no
git/Lean/GHA. C19 ceiling unchanged throughout: span 5/6, missing
c5+c6=1, isoUsed=1, delta_paid=0, closes=0, GRH whole. A raising
hit in any lane still owes iso + saturation + Coleman +
delta_class; hits=0 in a lane kills that lane only.

## Territory

Monic u, deg m=17, weight w=7 (nonzero lower coeffs, c0 != 0),
lower coeffs in {-3,-2,-1,0,1,2,3}, at least one |c_i|=3.
Disjoint from crack43 (deg17 w7 coeffs -2..2) by |3| present;
from crack52 (deg17 w5/w6 |3|) by weight; from deg13-16 w7 |3|
(crack71/77, 74/79/100/101, 75/85, 81/97) by degree. Queue after
crack70 cell2 (deg12 w9 hole) per territory note.

## Counts (exact)

- Supports: C(16,6) = 8,008 ({0} plus 6 of positions 1..16).
- Assignments/support: 6^7 - 4^7 = 279,936 - 16,384 = 263,552.
- Box: 8,008 x 263,552 = **2,110,524,416**.
- (c0, c_top) cells, c_top = coeff at highest support position,
  each in VALS = (-3,-2,-1,1,2,3): 36 cells. Per support the
  middle 5 coeffs are free in 6 values (6^5 = 7,776) if
  |c0|=3 or |c_top|=3, else must supply the |3|
  (6^5 - 4^5 = 6,752).
  - 20 endpoint-|3| cells: 8,008 x 7,776 = 62,270,208 each.
  - 16 interior cells:     8,008 x 6,752 = 54,070,016 each.
  - Check: 20x62,270,208 + 16x54,070,016 = 2,110,524,416. ✓
- Support-half split (crack100 precedent): supports in
  lexicographic `combinations(range(1,17),6)` order;
  half0 = lex indices 0..4003, half1 = 4004..8007, 4,004
  supports each (8,008 is even, halves exactly equal in count).

## 72 lanes

Lane id = 2*cell + half, cell = 6*i + j with i,j indices into
VALS for (c0, c_top); half in {0,1}. One lane per invocation.

| class | cells | lanes | per-lane count | class total |
|---|---|---|---|---|
| endpoint-\|3\| | 20 | 40 | 4,004 x 7,776 = 31,135,104 | 1,245,404,160 |
| interior | 16 | 32 | 4,004 x 6,752 = 27,035,008 | 865,120,256 |
| total | 36 | **72** | — | **2,110,524,416** ✓ |

Endpoint cell indices (i in {0,5} any j, or j in {0,5}):
0,1,2,3,4,5, 6,11, 12,17, 18,23, 24,29, 30,31,32,33,34,35.
Interior cell indices:
7,8,9,10, 13,14,15,16, 19,20,21,22, 25,26,27,28.
Lane count is determined by cell class alone; half does not
change the count. Deferred after one lane: box minus lane count
(2,079,389,312 endpoint / 2,083,489,408 interior).

## Timing estimate (extrapolated, not measured)

Whole cells (54.1M/62.3M) are ~1.6x a crack97 deg16 cell
(33.8M/38.9M, 100-196s observed) => 160-320s unsplit, too risky
against the 300s cap. Half lanes (27.0M/31.1M) are 0.80x a
crack97 cell => ~80-160s nominal, inside cap with margin.
Caveat: lex halves are position-skewed (half0 supports cluster
on low positions), so screen survival — hence runtime — may
differ between halves despite equal counts. Pilot first: run
both halves of one interior cell and both halves of one
endpoint cell (4 lanes) before mass-queuing the other 68; if
either half class threatens 300s under swarm contention,
quarter-split that class (144 lanes total) instead of raising
the cap. Do not interleave/stride supports to balance load
unless the pilot shows imbalance — lex halves match crack100
precedent and keep boundary asserts simple.

## Script design (to be created in a later lane, not here)

New crack script copied from crack97.py with exactly these
changes; crack33/75 machinery imported unedited:

- M, W = 17, 7; argv = `<cell 0..35> <half 0|1>` (reject
  out-of-range; no default cell, to avoid silently re-running
  a banked lane).
- SUPPORTS = combinations(range(1,17),6); HALVES =
  [SUPPORTS[:4004], SUPPORTS[4004:]]; iterate HALVES[half] only.
- Header restates territory, disjointness, this count table,
  and pre-registered kill criterion: hits=0 kills exactly
  (cell, half) as producer; nothing about the other 71 lanes.
- Asserts: len(SUPPORTS)=8,008; halves disjoint, union =
  SUPPORTS, 4,004 each; boundary supports printed (last of
  half0, first of half1) and asserted against the lex list;
  partition sum = 2,110,524,416; empirical assignment-matrix
  counts for all 36 cells; filtered rows per support = 7,776
  or 6,752 by cell class (derived from executed cell, not
  hardcoded from crack97); |3| presence and (c0,c_top) match
  on filtered rows; tested count == lane count at end.
- Self-tests as crack97: sparse vs brute random in-lane;
  known C19 hits survive root+norm screens.
- Screens/scoring unchanged: simple-bad-root primes 5..101
  support-only, norm-QR 101..149, exact Norm+square,
  separability, crack19.reconstruct_v_exact, own exact
  division u|v^2-f_19 per hit, scoring vs C19 base
  D0+orbit+D14+crack20 (raising iff c5+c6=1); every hit
  printed with u+v+coords, ramified classified.
- RESULT line must carry: cell, half, (c0,c_top), tested,
  hits, raising_hits, deferred_count,
  kill_lane_cell<N>_half<H>_as_producer (1 iff hits=0),
  span/delta/closes unchanged fields. One note per lane:
  `drafts/swarm<NNN>_crack<NN>_cell<N>_half<H>.md` quoting
  RESULT + EXIT verbatim; coverage note only after all 72
  RESULTs enumerated by (cell,half) pair, not by glob.
- Invocation: `timeout 300 python3 -u drafts/crack<NN>.py
  <cell> <half>`, light only (numpy+exact), no Magma.

## Ordering

Any order is sound (lanes disjoint, exhaustive). Suggested:
4 pilot lanes above, then interior lanes (smaller, bank
coverage fast), then endpoint lanes; or interleave classes so
a stop mid-way leaves both classes partially covered. deg18
w7 |3| (box 3,261,719,552) queues after deg17, quarter-split,
per territory note — not priced here.

Friction footer: main traps are (1) label-vs-territory again —
deg17 w7 coeffs -2..2 (crack43) and w5/w6 |3| (crack52) look
like coverage of this box but are disjoint by |3|/weight;
(2) globbing lane notes (`*cell1*` matches cell10-19, and
half suffixes double the count) — enumerate (cell,half) pairs
explicitly for the 72/72 claim; (3) equal lane counts do not
imply equal runtimes across lex halves — hence the 4-lane
pilot before mass queue; (4) crack97's hardcoded per-support
figures (7,776/38,918,880 in its cell0 ancestor) must be
re-derived for M=17, not copied. No execution performed per
brief; all timings extrapolated from crack97 neighbours.
