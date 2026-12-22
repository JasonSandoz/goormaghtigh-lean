# swarm115 crack70 cell30

Command: `timeout 300 python3 -u drafts/crack70.py 30` (repo `~/workspace/goormaghtigh-lean`; no git/Lean/GHA; script not edited)

## Output

```
price C19 deg12_w9_abs3 box=1619566080 cells=36 cell_counts=20x46189440+16x43486080 executing_cell=30 c0_ctop=(3, -3) count=46189440 deferred_cells=[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 31, 32, 33, 34, 35] deferred_count=1573376640
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition36_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=30.7s
  progress supports=55/165 tested=15396480 root_survivors_so_far=1188 elapsed=105.4s rate=146092/s
  progress supports=110/165 tested=30792960 root_survivors_so_far=2342 elapsed=152.8s rate=201519/s
  progress supports=165/165 tested=46189440 root_survivors_so_far=3453 elapsed=209.9s rate=220060/s
RESULT crack70 C19_deg12_w9_coeff3_abs3_present=1 box=1619566080 partition_cells=36 executed_cell=30 c0=3 c_top=-3 deferred_cells=[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 31, 32, 33, 34, 35] deferred_count=1573376640 tested=46189440 root_survivors=3453 norm_survivors=4 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_executed_cell_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=210.6s
```

Shell EXIT:0. Duration ~216.8s wall including startup.

Verdict: cell 30 (c0=3, c_top=-3) fully tested 46,189,440; root_survivors=3453, norm_survivors=4, exact_norm_pass=0, hits=0, raising_hits=0; span stays 5/6, delta_paid=0, closes=0, grh=1. Cell killed as producer; other 35 cells deferred (1,573,376,640).

Friction footer: (c0,c_top) 36-cell partition makes the 1.62B deg12 w9 coeff-3 box lane-sized (43.5-46.2M/cell, all fit cap) where c0-only partition gives 6 cells of ~260-277M that do not; dispatch deferred cells one per lane by index (crack70.py 1..35) in parallel, never serially; u+v+coords recorded for every hit; any hit still iso-gated (C19 isoUsed=1, kerDimUpper=7) plus saturation/Coleman/delta_class. Run itself: self_test 30.7s overhead before enumeration; progress rate rose 146k/s -> 220k/s, total 210.6s inside 300s cap.
