# swarm113 crack70 cell6

Command: `timeout 300 python3 -u drafts/crack70.py 6` (no git/Lean/GHA; script not edited)

Cell 6: c0=-2, c_top=-3. C19 deg12 w9 coeffs -3..3, |3| present.
Box 1,619,566,080 in 36 cells; executed count 46,189,440; deferred_count=1,573,376,640 (all other cells, as printed by script).

Self-tests: partition36_exact=1 known_hits_survive=1 sparse_eq_brute=1.

RESULT crack70 C19_deg12_w9_coeff3_abs3_present=1 box=1619566080 partition_cells=36 executed_cell=6 c0=-2 c_top=-3 deferred_cells=[0, 1, 2, 3, 4, 5, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35] deferred_count=1573376640 tested=46189440 root_survivors=4139 norm_survivors=4 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_executed_cell_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=191.2s

No hit at all in cell6; no u/v/coords to report. C19 span stays 5/6, c5+c6=1 still missing; kill applies only to executed cell6.

Friction footer: (c0,c_top) 36-cell partition makes the 1.62B deg12 w9 coeff-3 box lane-sized (43.5-46.2M/cell, all fit cap) where c0-only partition gives 6 cells of ~260-277M that do not; dispatch deferred cells one per lane by index in parallel, never serially; u+v+coords recorded for every hit (none here); any hit still iso-gated (C19 isoUsed=1, kerDimUpper=7) plus saturation/Coleman/delta_class. Cell6 took 191.2s at ~242k/s, within 300s cap but slower than cell0's 147.5s — keep one cell per lane.
