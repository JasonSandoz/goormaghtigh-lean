# swarm116 crack97 full-partition audit (cells 0–35)

Read-only audit of the 36 per-cell notes (no rerun, no git/Lean/GHA):
cells 0–6 under the crack81 label (`drafts/swarm113_crack81.md` for
cell0, `swarm113_crack81_cell1.md`, `swarm114_crack81_cell2.md`,
`swarm115_crack81_cell{3,4,5,6}.md`), cells 7–35 under the crack97
label (`swarm115_crack97_cell{8..27,29,30,31}.md`,
`swarm116_crack97_cell{7,28,32,33,34,35}.md`). Same territory
throughout: C19 deg16 w7, coeffs −3..3, |3| present, exact
(c0,c_top) 36-cell partition.

## Verdict: partition exhausted as producer

Every one of the 36 cells has a quotable verbatim
`RESULT crack{81|97} c19_deg16_w7_abs3_present_subcell<N>_c0_ctop=(…)
cell=1319077760 partition=36cells_20x38918880_16x33793760 …
hits=0 raising_hits=0 … t19_span=5/6->5/6
kill_subcell<N>_as_producer=1 delta_paid=0 closes=0 grh=1`
line plus `EXIT:0` in its note. The 36 (c0,c_top) endpoints are
pairwise distinct and cover all of {−3,−2,−1,1,2,3}², so no cell is
double-counted and none is missing.

- Cells 0–6 (crack81): 7 × 38,918,880 = **272,432,160** tested.
  Endpoints (−3,−3),(−3,−2),(−3,−1),(−3,1),(−3,2),(−3,3),(−2,−3).
- Cells 7–35 (crack97): **1,046,645,600** tested
  (13 × 38,918,880 + 16 × 33,793,760).
- Sum tested = **1,319,077,760** = 20×38,918,880 + 16×33,793,760,
  exactly the full partition total. ✓

All 36: hits=0, raising_hits=0 (nonzero exact_norm_pass in cells
19/20/22 was ramified only), span 5/6→5/6 in every cell,
delta_paid=0, closes=0, grh=1.

So the entire C19 deg16 w7 |3|-present (c0,c_top) partition is
**exhausted as a producer**: no further cell of this partition can
raise the C19 span, which remains **5/6**, and **closes=0**. This
kills the territory as a source of the missing sixth span vector;
it does not close C19 or H2, and pays no delta. Cells 0–6 must be
quoted as crack81, not crack97.

Friction footer: audit friction only — several crack97 notes carry
stale template footer text naming cell7/(−2,−2) and a deferred
total of 1,285,284,000 even for 38,918,880 cells; the verbatim
RESULT/EXIT lines are authoritative and were used. Earlier coverage
note (`swarm116_crack97_coverage.md`, cells 0–31) had cells 7 and
28 unbanked; both are now banked under crack97 (cell7
`swarm116_crack97_cell7.md`, cell28 `swarm116_crack97_cell28.md`),
as are 32–35, superseding that note's open list. No reruns
performed per brief.
