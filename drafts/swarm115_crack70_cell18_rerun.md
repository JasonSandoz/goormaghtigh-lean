# swarm115 crack70 cell18 rerun

Date: 2026-12-21
Command: `timeout 300 python3 -u drafts/crack70.py 18`
Scope: light only; no git/Lean/GHA; script not edited.
Prior: EXIT:124 timeout, cell18 not killed. This rerun completes it.

Cell: C19 deg12 w9 coeffs -3..3, |3| present, cell18
(c0=1, c_top=-3), count=46,189,440. Box=1,619,566,080,
36 cells, deferred_count=1,573,376,640 (all other cells).
Base: t=19 kerDim=6, span 5/6, gap c5+c6, isoUsed=1,
kerDimUpper=7.
Self-tests: partition36_exact=1, known_hits_survive=1,
sparse_eq_brute=1 (32.4s).
Progress: 55/165 tested=15,396,480 root_survivors=1,358
elapsed=84.0s; 110/165 tested=30,792,960 root_survivors=2,750
elapsed=144.5s; 165/165 tested=46,189,440
root_survivors=4,196 elapsed=197.3s.

RESULT crack70 C19_deg12_w9_coeff3_abs3_present=1 box=1619566080 partition_cells=36 executed_cell=18 c0=1 c_top=-3 deferred_count=1573376640 tested=46189440 root_survivors=4196 norm_survivors=6 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_executed_cell_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=198.7s

Interpretation: no hit at all in cell18; kill applies only to
cell18 as producer. C19 span stays 5/6, c5+c6=1 still missing.
delta_paid=0, closes=0, GRH labels whole, isoUsed=1.

Friction footer: prior EXIT:124 left cell18 unkilled; rerun at
same 300s cap finished in 198.7s (rate rose 183k/s to 234k/s),
so timeouts here are load variance, not cell size — rerun once
before splitting further. (c0,c_top) 36-cell partition keeps
cells lane-sized (43.5-46.2M); dispatch deferred cells one per
lane by index in parallel, never serially. Any future hit is
still iso-gated (C19 isoUsed=1, kerDimUpper=7) plus
saturation/Coleman/delta_class.
