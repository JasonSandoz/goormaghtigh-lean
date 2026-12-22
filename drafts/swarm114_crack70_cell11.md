# swarm114 crack70 cell11

Command: `timeout 300 python3 -u drafts/crack70.py 11` (no edit to crack70.py; no git/Lean/GHA)

Cell: C19 deg12 w9 coeffs -3..3, |3| present, executed_cell=11, c0=-2, c_top=3.
Box=1,619,566,080, partition_cells=36, deferred_count=1,573,376,640 (all cells except 11 in this run's accounting; cell0 previously executed per script header).

Self-test: partition36_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=38.8s.
Progress: supports 165/165, tested=46,189,440, root_survivors=3,799.

RESULT crack70 C19_deg12_w9_coeff3_abs3_present=1 box=1619566080 partition_cells=36 executed_cell=11 c0=-2 c_top=3 deferred_count=1573376640 tested=46189440 root_survivors=3799 norm_survivors=5 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_executed_cell_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=230.6s

No hit at all in cell11; no u/v/coords to report. C19 span stays 5/6, c5+c6=1 still missing. Kill applies only to executed cell11. delta_paid=0 closes=0, GRH labels whole, isoUsed=1.

Friction footer: Cell11 took 230.6s under parallel swarm load (vs 147.5s cell0 in header; self-test alone 38.8s, early rate 112,544/s rising to 200,636/s) — close to the 300s cap, so dispatch remaining crack70 cells one per lane but stagger/limit concurrency or they risk timeout-censoring; (c0,c_top) 36-cell partition remains lane-sized in principle; any hit still iso-gated (C19 isoUsed=1, kerDimUpper=7) plus saturation/Coleman/delta_class.
