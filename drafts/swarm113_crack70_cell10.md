# swarm113 crack70 cell10

Command (no git/Lean/GHA, script not edited):
`timeout 300 python3 -u drafts/crack70.py 10`

## Output

```
price C19 deg12_w9_abs3 box=1619566080 cells=36 cell_counts=20x46189440+16x43486080 executing_cell=10 c0_ctop=(-2, 2) count=43486080 deferred_cells=[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35] deferred_count=1576080000
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition36_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=24.9s
  progress supports=55/165 tested=14495360 root_survivors_so_far=1271 elapsed=45.8s rate=316777/s
  progress supports=110/165 tested=28990720 root_survivors_so_far=2559 elapsed=59.7s rate=485307/s
  progress supports=165/165 tested=43486080 root_survivors_so_far=3793 elapsed=71.0s rate=612708/s
RESULT crack70 C19_deg12_w9_coeff3_abs3_present=1 box=1619566080 partition_cells=36 executed_cell=10 c0=-2 c_top=2 deferred_cells=[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35] deferred_count=1576080000 tested=43486080 root_survivors=3793 norm_survivors=2 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_executed_cell_as_producer=1 delta_paid=0 closes=0 grh=1
Friction footer: (c0,c_top) 36-cell partition makes the 1.62B deg12 w9 coeff-3 box lane-sized (43.5-46.2M/cell, all fit cap) where c0-only partition gives 6 cells of ~260-277M that do not; dispatch deferred cells one per lane by index (crack70.py 1..35) in parallel, never serially; u+v+coords recorded for every hit; any hit still iso-gated (C19 isoUsed=1, kerDimUpper=7) plus saturation/Coleman/delta_class.
EXIT:0 elapsed=71.1s
EXIT:0
```

## Verdict

- RESULT: cell 10 (c0=-2, c_top=2) tested 43,486,080; root_survivors=3793, norm_survivors=2, exact_norm_pass=0, hits=0, raising_hits=0; t19_span 5/6->5/6, kill_executed_cell_as_producer=1, delta_paid=0, closes=0, grh=1.
- EXIT:0 (71.1s script elapsed; within 300s cap).
- Deferred: 35 cells, deferred_count=1,576,080,000.

Friction footer: (c0,c_top) 36-cell partition makes the 1.62B deg12 w9 coeff-3 box lane-sized (43.5-46.2M/cell, all fit cap) where c0-only partition gives 6 cells of ~260-277M that do not; dispatch deferred cells one per lane by index (crack70.py 1..35) in parallel, never serially; u+v+coords recorded for every hit; any hit still iso-gated (C19 isoUsed=1, kerDimUpper=7) plus saturation/Coleman/delta_class. No friction in this run itself: self_test partition36_exact=1 known_hits_survive=1 sparse_eq_brute=1, clean EXIT:0.
