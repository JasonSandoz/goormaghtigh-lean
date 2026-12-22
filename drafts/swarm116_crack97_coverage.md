# swarm116 crack97 coverage audit (cells 0–31)

Read-only audit of `drafts/swarm11*_crack97*.md` plus `drafts/crack97.py`
header (and, for cells 0–7 only, the same-partition `crack81` notes that
crack97 was copied from). No reruns, no git/Lean/GHA.

Territory (crack97.py header): C19 deg16 w7, coeffs −3..3, |3| present,
exact (c0,c_top) partition into 36 cells, total 1,319,077,760
(20 cells × 38,918,880 where an endpoint has |·|=3, 16 × 33,793,760
otherwise). Cells 0–31 total 1,163,402,240; cells 32–35 (outside this
audit) total 155,675,520.

## Quotable RESULT hits=0 under crack97 label: 23 cells

Cells **8–27 and 29–31**, each in `drafts/swarm115_crack97_cell<N>.md`
with a verbatim `RESULT crack97 … hits=0 raising_hits=0
kill_subcell<N>_as_producer=1 delta_paid=0 closes=0 grh=1` line and
`EXIT:0`:

- 33,793,760 tested each: 8 (−2,−1), 9 (−2,1), 10 (−2,2), 13 (−1,−2),
  14 (−1,−1), 15 (−1,1), 16 (−1,2), 19 (1,−2), 20 (1,−1), 21 (1,1),
  22 (1,2), 25 (2,−2), 26 (2,−1), 27 (2,1).
- 38,918,880 tested each: 11 (−2,3), 12 (−1,−3), 17 (−1,3), 18 (1,−3),
  23 (1,3), 24 (2,−3), 29 (2,3), 30 (3,−3), 31 (3,−2).

Crack97-labelled tested total: **823,382,560** (14×33,793,760 +
9×38,918,880), all hits=0 / raising_hits=0, span 5/6→5/6 throughout.
(Nonzero exact_norm_pass in cells 19/20/22 was ramified only; hits
still 0.)

## Cells 0–6: banked, but under crack81 label (same territory)

No `swarm11*_crack97_cell{0..6}.md` exists. However cells 0–6 have
quotable `RESULT crack81 … hits=0 raising_hits=0 …` + `EXIT:0` lines
for the identical (16,7) |3|-present (c0,c_top) partition
(cell=1,319,077,760, same per-cell counts), in
`drafts/swarm113_crack81.md` (cell0), `swarm113_crack81_cell1.md`,
`swarm114_crack81_cell2.md`, `swarm115_crack81_cell{3,4,5,6}.md`.
Each tested 38,918,880; subtotal **272,432,160**, all hits=0.
These kill cells 0–6 as producers for the territory, but must be
quoted as crack81, not crack97. (crack97.py header's "no prior
(16,7) |3| lane" is stale relative to crack81, from which it was
copied.)

## Missing / unbanked in 0–31: cells 7 and 28

- **Cell7 (−2,−2), 33,793,760: unbanked.** crack97.py header says it
  executes cell7, but no crack97 cell7 note/RESULT exists in drafts/.
  The crack81 attempt (`drafts/swarm115_crack81_cell7.md`) is
  `RESULT: FAIL`, `EXIT:1` — hardcoded assertion abort before the
  sweep. Not killed; do not quote.
- **Cell28 (2,2), 33,793,760: missing.** No
  `swarm115_crack97_cell28.md` (the only gap in 8–31) and no RESULT
  line for it anywhere in drafts/. Not killed.

## Totals for cells 0–31

- Territory-banked (crack81 0–6 + crack97 8–27,29–31): **30/32 cells,
  1,095,814,720 tested**, all hits=0 / raising_hits=0.
- Unbanked: **2/32 cells (7, 28), 67,587,520** candidates.
- 1,095,814,720 + 67,587,520 = 1,163,402,240 = cells 0–31 total. ✓
- Strictly crack97-labelled only: 23/32 cells, 823,382,560 tested;
  9 cells (0–7, 28) / 340,019,680 have no crack97 RESULT, of which
  0–6 are covered by crack81 and only 7+28 are truly open.
- delta_paid=0, closes=0, GRH whole, C19 span unchanged 5/6 in every
  banked cell. Nothing here closes H2; cells 32–35 also remain
  outside this audit/unbanked under crack97.

Friction footer: audit friction only — crack97 notes' script footers
still name cell7/(−2,−2) and a stale deferred total (1,285,284,000)
even for 38,918,880 cells; RESULT lines are authoritative and were
used. Main trap: cells 0–6 look missing under a crack97-only glob but
are banked as crack81 on the identical partition; conversely cell7
looks executed from the crack97.py header but has no banked RESULT
(crack81 attempt EXIT:1). No reruns performed per brief.
