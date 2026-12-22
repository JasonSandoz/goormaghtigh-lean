# swarm112 crack70 cell1

Command: `timeout 300 python3 -u drafts/crack70.py 1` (cell1 only; script not edited; no git/Lean/GHA)

C19 deg12 w9 coeffs -3..3, |3| present, cell1: c0=-3, c_top=-2.
Base: t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7.
Self-tests: partition36_exact=1 known_hits_survive=1 sparse_eq_brute=1 (21.8s).

No hit at all in cell1, so no u/v/coords exist to report. C19 span stays 5/6; c5+c6=1 still missing. Kill applies only to executed cell1.

```
RESULT crack70 C19_deg12_w9_coeff3_abs3_present=1 box=1619566080 partition_cells=36 executed_cell=1 c0=-3 c_top=-2 deferred_cells=[0, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35] deferred_count=1573376640 tested=46189440 root_survivors=4008 norm_survivors=4 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_executed_cell_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=163.7s
```

Note: deferred list as printed by script includes cell0 (already executed previously per script header); remaining unexecuted after this run are cells 2..35.

Friction footer: (c0,c_top) 36-cell partition makes the 1.62B deg12 w9 coeff-3 box lane-sized (43.5-46.2M/cell, all fit cap) where c0-only partition gives 6 cells of ~260-277M that do not; dispatch deferred cells one per lane by index in parallel, never serially; u+v+coords recorded for every hit (none here); any hit still iso-gated (C19 isoUsed=1, kerDimUpper=7) plus saturation/Coleman/delta_class. Net rate ~0.28M/s contended (163.7s incl. 21.8s self-tests), so one cell/lane is right.
