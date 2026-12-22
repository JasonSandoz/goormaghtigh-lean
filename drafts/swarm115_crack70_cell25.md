# swarm115 crack70 cell25

Command: `timeout 300 python3 -u drafts/crack70.py 25` (no edit; no git/Lean/GHA)

```
price C19 deg12_w9_abs3 box=1619566080 cells=36 cell_counts=20x46189440+16x43486080 executing_cell=25 c0_ctop=(2, -2) count=43486080 deferred_cells=[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35] deferred_count=1576080000
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition36_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=45.9s
  progress supports=55/165 tested=14495360 root_survivors_so_far=1291 elapsed=118.0s rate=122836/s
  progress supports=110/165 tested=28990720 root_survivors_so_far=2626 elapsed=181.4s rate=159823/s
  progress supports=165/165 tested=43486080 root_survivors_so_far=3941 elapsed=242.7s rate=179170/s
RESULT crack70 C19_deg12_w9_coeff3_abs3_present=1 box=1619566080 partition_cells=36 executed_cell=25 c0=2 c_top=-2 deferred_cells=[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35] deferred_count=1576080000 tested=43486080 root_survivors=3941 norm_survivors=6 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_executed_cell_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=243.5s
```

Interpretation: NO HIT in cell25 (c0=2, c_top=-2); kill applies only to this cell. C19 span stays 5/6, c5+c6=1 still missing. delta_paid=0 closes=0, GRH labels whole, isoUsed=1.

Friction footer: Contended rate ~179k/s incl. 45.9s self-tests, 243.5s total — close to 300s cap despite smaller 43.5M cell (vs cell0 46.2M/147.5s previously); one cell/lane still right, do not batch cells serially under contention. (c0,c_top) partition remains lane-sized; dispatch remaining cells one per lane by index in parallel. Any hit still iso-gated (C19 isoUsed=1, kerDimUpper=7) plus saturation/Coleman/delta_class.
