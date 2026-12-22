# swarm115 crack70 cell33

Command: `timeout 300 python3 -u drafts/crack70.py 33` (repo ~/workspace/goormaghtigh-lean; no git/Lean/GHA; script not edited)

```
price C19 deg12_w9_abs3 box=1619566080 cells=36 cell_counts=20x46189440+16x43486080 executing_cell=33 c0_ctop=(3, 1) count=46189440 deferred_cells=[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 34, 35] deferred_count=1573376640
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition36_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=33.0s
  progress supports=55/165 tested=15396480 root_survivors_so_far=1483 elapsed=97.6s rate=157736/s
  progress supports=110/165 tested=30792960 root_survivors_so_far=2943 elapsed=165.6s rate=185957/s
  progress supports=165/165 tested=46189440 root_survivors_so_far=4391 elapsed=214.7s rate=215140/s
RESULT crack70 C19_deg12_w9_coeff3_abs3_present=1 box=1619566080 partition_cells=36 executed_cell=33 c0=3 c_top=1 deferred_cells=[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 34, 35] deferred_count=1573376640 tested=46189440 root_survivors=4391 norm_survivors=8 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_executed_cell_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=215.2s
```

Verdict: cell33 (c0=3,c_top=1) executed fully, tested=46189440, hits=0/raising_hits=0, span unchanged 5/6, kill_executed_cell_as_producer=1, delta_paid=0, closes=0. Other 35 cells deferred (deferred_count=1573376640).

Friction footer: (c0,c_top) 36-cell partition makes the 1.62B deg12 w9 coeff-3 box lane-sized (43.5-46.2M/cell, all fit cap) where c0-only partition gives 6 cells of ~260-277M that do not; dispatch deferred cells one per lane by index (crack70.py 1..35) in parallel, never serially; u+v+coords recorded for every hit; any hit still iso-gated (C19 isoUsed=1, kerDimUpper=7) plus saturation/Coleman/delta_class. Run itself: ~215s within 300s cap, self_test 33s overhead included; no friction beyond backgrounding of >120s exec.
