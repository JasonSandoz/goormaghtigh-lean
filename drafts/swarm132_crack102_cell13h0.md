# swarm132 crack102 cell13 half0 — KILL (piece only)

Pre-check: grep confirmed not killed — no `cell=13 piece=half0` RESULT in `drafts/` (grep exit 1) and `drafts/crack102_cell13_half0.log` absent before run. Banked crack102 kills were other cells/halves (1,2,3,4,5,6,7,8,9,10,11,12,15,23). Branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2`, head `3204691`.

Command (timeout 300 frozen, no raise):
`timeout 300 python3 -u drafts/crack102.py 13 0 > drafts/crack102_cell13_half0.log 2>&1`

Log: `drafts/crack102_cell13_half0.log`
- price: `box_17_7_abs3=2110524416 partition_cells=36 20x62270208+16x54070016 executing cell13=(-1, -2) piece=half0 supports=4004 per_support=6752 count=27035008 deferred_count=2083489408`
- self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1

```
RESULT crack102 c19_deg17_w7_abs3 cell=13 piece=half0 c0=-1 c_top=-2 tested=27035008 hits=0 raising_hits=0 root_survivors=2627 norm_survivors=1 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2083489408 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=108.8s
EXIT:0
```

Verdict: cell13 half0 (c0=-1, c_top=-2, interior) exhausted exactly 27,035,008 tested, 0 hits / 0 raising hits; killed as producer of c5+c6=1 for this piece only (not half1, not cell13 whole, not deg17/w7|3|). Span unchanged 5/6->5/6, delta_paid=0, closes=0, grh=1. No u/v/coords to report.

Friction footer: none material. Broad initial grep for cell13/half0 returned many unrelated crack46/68/74 etc. hits; narrow `cell=13 piece=half0` grep + log listing settled not-killed. Elapsed 108.8s under 300s cap (concurrent swarm lanes); log carries script `EXIT:0 elapsed=108.8s` plus appended bare `EXIT:0` from wrapper. Raising hit would still be iso-gated (isoUsed=1)+saturation/Coleman/delta_class; none found.
