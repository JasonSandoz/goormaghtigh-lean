# swarm113 crack70 cell5

Executed unedited: `timeout 300 python3 -u drafts/crack70.py 5` (165.0s).
Cell 5 = (c0=-3, c_top=3), C19 deg12 w9 coeffs -3..3, |3| present.

Self-tests: partition36_exact=1, known_hits_survive=1, sparse_eq_brute=1 (25.5s).
No hit at all: tested=46,189,440, root_survivors=3,583, norm_survivors=1,
exact_norm_pass=0, hits=0, raising_hits=0, ramified_square=0,
ramified_other=0 (no u/v/coords to report). C19 span stays 5/6->5/6,
c5+c6=1 still missing; kill applies to cell5 only as producer.
Deferred (from this run's perspective): other 35 cells,
deferred_count=1,573,376,640, rerunnable one per lane by index.
delta_paid=0, closes=0, grh=1, isoUsed=1, kerDimUpper=7.

RESULT crack70 C19_deg12_w9_coeff3_abs3_present=1 box=1619566080 partition_cells=36 executed_cell=5 c0=-3 c_top=3 deferred_count=1573376640 tested=46189440 root_survivors=3583 norm_survivors=1 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_executed_cell_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0

Friction footer: (c0,c_top) 36-cell partition makes the 1.62B deg12 w9
coeff-3 box lane-sized (43.5-46.2M/cell, all fit cap) where c0-only
partition gives 6 cells of ~260-277M that do not; dispatch deferred
cells one per lane by index in parallel, never serially; u+v+coords
recorded for every hit (none here); any hit still iso-gated (C19
isoUsed=1, kerDimUpper=7) plus saturation/Coleman/delta_class. Net rate
~0.28M/s contended (165.0s incl. 25.5s self-tests), so one cell/lane
is right; note-only lane avoided editing crack70.py, whose embedded
result records cell0 only.
