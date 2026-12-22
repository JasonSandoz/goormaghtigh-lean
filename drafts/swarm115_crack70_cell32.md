# swarm115 crack70 cell32

Command: `timeout 300 python3 -u drafts/crack70.py 32` (no edit to crack70.py; no git/Lean/GHA)

C19 deg12 w9 coeffs -3..3, |3| present, cell32: c0=3, c_top=-1.
Box=1,619,566,080, 36 cells, executed count=46,189,440, deferred_count=1,573,376,640 (cells other than 32).
Self-tests: partition36_exact=1 known_hits_survive=1 sparse_eq_brute=1 (33.0s).
Progress: 165/165 supports, root_survivors_so_far=4064, elapsed 215.0s.
No hit at all: root_survivors=4064, norm_survivors=4, exact_norm_pass=0, hits=0, raising_hits=0, ramified_square=0, ramified_other=0. No u/v/coords to report. C19 span stays 5/6, c5+c6=1 still missing; kill applies only to executed cell32.

RESULT crack70 C19_deg12_w9_coeff3_abs3_present=1 box=1619566080 partition_cells=36 executed_cell=32 c0=3 c_top=-1 deferred_count=1573376640 tested=46189440 root_survivors=4064 norm_survivors=4 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_executed_cell_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=215.4s

Friction footer: (c0,c_top) 36-cell partition makes the 1.62B deg12 w9 coeff-3 box lane-sized (43.5-46.2M/cell, all fit cap) where c0-only partition gives 6 cells of ~260-277M that do not; dispatch deferred cells one per lane by index in parallel, never serially; u+v+coords recorded for every hit (none); any hit still iso-gated (C19 isoUsed=1, kerDimUpper=7) plus saturation/Coleman/delta_class. Net rate ~0.21M/s contended (215.4s incl. 33s self-tests), still within 300s cap but close enough that one cell/lane is right and parallel contention should be watched.
