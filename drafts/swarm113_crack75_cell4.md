# swarm113 crack75 cell4 — EXECUTE light

Command (no edit to `drafts/crack75.py`, no git/Lean/GHA):
`timeout 300 python3 -u drafts/crack75.py 4`

Cell: C19 deg15 w7, coeffs -3..3, |3| present, exact (c0,c_top)
partition (36 cells); cell4 = (c0,c_top)=(-3,2), count 23,351,328
of whole cell 791,446,656; deferred 35 cells / 768,095,328 not killed.

Self-tests: partition_exact=1 known_hits_survive=1 sparse_eq_brute=1.

RESULT crack75 c19_deg15_w7_abs3_present_subcell4_c0_ctop=(-3, 2) cell=791446656 partition=36cells_20x23351328_16x20276256 executed_count=23351328 deferred_cells=35 deferred_count=768095328 tested=23351328 root_survivors=1955 norm_survivors=1 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell4_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=85.4s

No hits, so no u+v+coords. Kill applies ONLY to subcell4 (-3,2)
as producer of missing C19 generator (c5+c6=1); span stays 5/6,
delta_paid=0 closes=0, GRH whole. Raising hit would still owe
iso discharge (isoUsed=1), independence, saturation, Coleman,
delta_class.

Friction footer: script's printed friction footer is stale
hardcoded cell0 text ("both endpoints supply |3|", "cell0 (-3,-3)
executed") — inaccurate for cell4 (-3,2), where only c0 supplies
|3| (filtered rows still 6^5=7,776); RESULT line itself is
cell-correct. No other friction; 85.4s well under 300 cap.
