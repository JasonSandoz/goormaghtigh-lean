# swarm116 moonshot ledger — exhausted vs live (audit, no new theory)

Read-only audit 2026-12-21; this note is the only write. No
execution/git/Lean/GHA/CAS by author. Ceilings throughout:
H2 OPEN, delta_paid=0, closes=0, GRH labels whole; a span hit
is not saturation/Coleman/delta/a closure. "Exhausted" below
means exhausted *as producer of the missing span vector in
the stated box*, per the cited RESULT/EXIT only.

## C19 — span 5/6, missing c5+c6=1, isoUsed=1, kerDimUpper=7

### Exhausted

- **deg12 w9, coeffs -3..3, |3| present: 36/36 cells, hits=0.**
  Box 1,619,566,080 (20x46,189,440 + 16x43,486,080).
  Cells 0,1,3-35 banked in `swarm112/113/114/115_crack70_cell<N>.md`;
  last hole cell2 (-3,-1) now banked:
  `RESULT crack70 ... executed_cell=2 ... tested=46189440
  hits=0 raising_hits=0 t19_span=5/6->5/6
  kill_executed_cell_as_producer=1`, EXIT:0
  (`drafts/swarm116_crack70_cell2.md`). Whole (12,9)|3| box dead.
- **deg12 lower weights:** w5..8 coeffs -2..2 |2| present dead
  (crack30, C19 no hit, tested=99,399,168 both slices, EXIT:0);
  deg9..12 w9 |2| present dead (`RESULT crack32 ...
  tested=57559040 hits=0 raising_hits=0`, EXIT:0; deg12 cell
  43,169,280 of it); deg5..12 w5..6 |3| present dead
  (crack33, tested=44,673,024, EXIT:0); w7 deg7..12 |3| and
  w8 deg8..12 |3| dead per crack38 header summary of
  crack35/37/38 (208,733,184 w7; (11,8)+(12,8) via crack38
  compiled screen) — quoted as header summary, not re-verified
  cell-by-cell here.
- **deg14 w7, coeffs -3..3, |3| present: 12/12 c0 x half
  subcells nominally, hits=0.** Box 452,255,232
  (4x40,030,848 + 8x36,516,480). Last two:
  `RESULT crack100 ... tested=36516480 hits=0 raising_hits=0
  t19_span=5/6->5/6`, EXIT:0 (`swarm116_crack100.md`), and
  `RESULT crack101 ... tested=36516480 hits=0 raising_hits=0`,
  EXIT:0 (`swarm116_crack101.md`). Caveat: crack74/84/92 have
  no in-file Result, so 12/12 is nominal, not fully quotable
  (both swarm116 notes + `swarm116_c19_next_territory.md`).
  Also dead: (14,7) coeffs -2..2 |2| present (crack36 executed
  (13,7),(14,7),(15,7), tested=91,732,608, raising=0, EXIT:0);
  (14,5),(14,6) |3| present (crack44 executed list, EXIT:0).
- **deg15 w7, coeffs -3..3, |3| present: 36/36 cells, hits=0.**
  Box 791,446,656 (20x23,351,328 + 16x20,276,256); cells 0-7
  under crack75 label (cell0: `RESULT ... subcell0 (-3,-3)
  tested 23,351,328 hits=0 raising_hits=0`, EXIT:0,
  `drafts/crack75.py`), cells 8-35 under crack85
  (`swarm115_crack85_cell{10..35}.md` + crack85 cell7 RESULT
  in `drafts/crack85.py`); completeness per
  `swarm116_c19_next_territory.md`. Also dead: (15,7) |2|
  present (crack36, above); (15,5) |3| present (crack44).
- **deg16 w7, coeffs -3..3, |3| present: 36/36 cells, hits=0.**
  Box 1,319,077,760 (20x38,918,880 + 16x33,793,760); cells 0-6
  quoted as crack81, 7-35 as crack97, every cell verbatim
  `RESULT crack{81|97} ... hits=0 raising_hits=0
  t19_span=5/6->5/6 kill_subcell<N>_as_producer=1`, EXIT:0
  (`drafts/swarm116_crack97_full_partition.md`, superseding
  the cells-7/28-open list in `swarm116_crack97_coverage.md`).
  Also dead: (16,5) |3| present (crack44); (16,7) |2| present
  c0<0 half only (`RESULT crack48 ... tested=40680640 hits=0
  deferred=[(16,7,c0_pos)]`, EXIT:0).

### Live / not exhausted (C19)

- deg17 w7 |3| present (box 2,110,524,416; needs support-half
  split, 72 lanes) then deg18 w7 |3| (3,261,719,552,
  quarter-split) — priced in `swarm116_c19_next_territory.md`,
  not executed. w7|3| is done at deg13 (crack71/77/80/86/88/90,
  modulo crack86 in-file RESULT caveat in crack90) and
  deg14/15/16 above.
- (15,6) and (16,6) |3| present: deferred by crack44 guard
  (85,205,120 / 127,807,680), explicitly open in its RESULT.
- w8 coeffs -2..2 |2| present at deg14/15/16: deferred by
  crack36 (112,020,480 / 224,040,960 / 420,076,800; (13,8)
  since killed per crack48 header; (16,8) partially staffed
  crack60/73). (16,7) |2| c0>0 half (40,680,640) deferred
  by crack48 RESULT.
- Unstaffed by every RESULT read here: w>=8 |3| present at
  deg14..16, |c|>=4, dense boxes, deg>=19 unreduced beyond
  the R3 w6 cells already killed (deg20 crack67/72, deg21
  crack76/82 headers). No price/kill claimed for these.

## t17 — span 5/5 computed kernel only, isoUsed=2, kerDimUpper=7

- Producer hunt as gap-closer is **exhausted by success**:
  crack30 two raising hits (deg8 w6 coords [1,1,1,1,0],
  deg12 w8 [1,0,1,1,1], x4=1), tested=99,399,168, EXIT:0
  (`drafts/crack30.py`). Quote 5/5 only with isoUsed=2 /
  kerDimUpper=7; Route B cap decision owed, not a producer.
- Killed boxes (do not re-staff): ternary deg5..16, sparse
  w<=4, deg13..16 w4..6 |2| (crack23) and |3| (crack26/28/29),
  w7 deg13 |2| (crack31), deg5..12 w5..8 |2| (crack30) —
  ledger in `drafts/swarm116_t17_producer_next.md`.
- Live only as hedge/basis-redundancy (raising impossible in
  current coords): Lane A |3| deg5..12 w5..6 (44,673,024),
  Lane B |2| deg5..12 w9 (57,559,040), Lane C |2| w7
  deg14/15/16 (27,895,296 / 48,816,768 / 81,361,280);
  `RESULT swarm116_t17_producer_next ... raising_possible_
  in_current_coords=0 value=hedge_basis_redundancy_only
  GRH=1 delta_paid=0 closes=0 EXIT:0`.

## t18 — span 11/11, isoUsed=0

- Producer territory **exhausted by success**: crack24 deg14
  hit coords [1,1,1,1,1,1,1,1,1,0,1], c11=1; enlarged
  recompute span_new=11/11, pi2_new=im_sigma=2048, index=1,
  mutations=64/64, EXIT:0; independent verifier span=11/11,
  mutations=136/136, EXIT:0 (both cited in
  `drafts/swarm116_t18_next.md`). No gap-1 producer to launch;
  live lane is the main-held enlarged-bridge Lean slot +
  axioms scratch, not moonshot search. Ceiling: GRH=1,
  Stage-1, q_computed=0; saturation/Coleman/delta owed.

## t12 — claimed 6/7 unverified; on-disk orbit span 5/7

- **Neither exhausted nor live-as-briefed:** 6/7 exists only
  as a flagged transcription; mumford_gap header recomputes
  orbit+D0 gap 2 (5/7), no sixth-generator (u,v,coords) record
  and no missing functional w on disk. Gate is D0 recompute
  before any producer screening test exists:
  `RESULT swarm116_t12_gap_next t12_span_claimed=6/7_
  unverified orbit_span_on_disk=5/7 sixth_record=not_found
  w=unrecorded gate=D0_recompute ... delta_paid=0 closes=0
  EXIT:0` (`drafts/swarm116_t12_gap_next.md`).
- Never searched at t12 (live after D0, disjoint, <=300s/lane):
  P1 ternary deg6..11 (176,904), P2 sparse (47,320),
  P3a/P3b dense |c|<=2 deg6..8 (75,000 / 312,500),
  P4 v-first extension (2,017); P5 deg9 queued only.
  Payoff ceiling: cond2 already landed GRH-conditional, so a
  hit buys enlarged-Gamma vacuity/S1b retirement only.

## Friction footer

- Label-vs-territory is the recurring trap: deg16 cells 0-6
  banked as crack81 not crack97, deg15 cells 0-7 as crack75
  not crack85, crack83.py header still says crack79; globbing
  one label falsely re-opens killed cells, while crack70's
  35 notes looked complete until indices were enumerated
  (cell2 was the hole, now banked). Rule: ledger rows key on
  (slice, deg, w, coeff-profile, partition cell), never on
  crack number alone.
- Nominal-vs-quotable: deg14 w7|3| "12/12" and deg13 w7|3|
  completeness rest partly on lanes without in-file Result
  (crack74/84/92; crack86); t12 6/7 rests on no record at
  all. Rule: a partition is quotable-complete only when every
  cell has a verbatim RESULT+EXIT in a named file; otherwise
  quote "nominal" with the missing cells named, as above.
- Guessed: nothing; counts/RESULTs quoted from the named
  headers/notes, completeness of deg15 w7|3| and C19 w7/w8
  deg<=12 taken from the cited audit/header summaries rather
  than re-enumerated cell-by-cell in this lane.
