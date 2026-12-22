# swarm114 crack70 cell13

Command: `timeout 300 python3 -u drafts/crack70.py 13` (repo `~/workspace/goormaghtigh-lean`, script unedited)

```
price C19 deg12_w9_abs3 box=1619566080 cells=36 cell_counts=20x46189440+16x43486080 executing_cell=13 c0_ctop=(-1, -2) count=43486080 deferred_cells=[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35] deferred_count=1576080000
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition36_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=38.2s
  progress supports=55/165 tested=14495360 root_survivors_so_far=1451 elapsed=89.4s rate=162166/s
  progress supports=110/165 tested=28990720 root_survivors_so_far=2855 elapsed=178.9s rate=162048/s
  progress supports=165/165 tested=43486080 root_survivors_so_far=4215 elapsed=232.2s rate=187290/s
RESULT crack70 C19_deg12_w9_coeff3_abs3_present=1 box=1619566080 partition_cells=36 executed_cell=13 c0=-1 c_top=-2 deferred_cells=[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35] deferred_count=1576080000 tested=43486080 root_survivors=4215 norm_survivors=6 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_executed_cell_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=232.6s
```

Verdict: cell 13 (c0=-1, c_top=-2) exhausted: tested=43486080, root_survivors=4215, norm_survivors=6, exact_norm_pass=0, hits=0, raising_hits=0; span unchanged 5/6, delta_paid=0, closes=0. Remaining 35 deferred cells (deferred_count=1576080000) not executed in this lane.

Friction footer: script self-test consumed 38.2s of the 232.6s total before enumeration; cell itself fit the 300s cap comfortably at ~162-187k/s. No other friction; no git/Lean/GHA used, script unedited.
