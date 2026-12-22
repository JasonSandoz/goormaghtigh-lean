# swarm114 crack85 cell 9

Command: `timeout 300 python3 -u drafts/crack85.py 9` (repo `~/workspace/goormaghtigh-lean`; no edits to script, no git/Lean/GHA)

```
price cell_15_7_abs3=791446656 partition_cells=36 20x23351328+16x20276256 executing cell9=(-2, 1) count=20276256 deferred_cells=35 deferred_count=771170400
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=19.5s
  progress supports=3003/3003 tested=20276256 root_survivors_so_far=1927 elapsed=170.4s rate=118989/s
RESULT crack85 c19_deg15_w7_abs3_present_subcell9_c0_ctop=(-2, 1) cell=791446656 partition=36cells_20x23351328_16x20276256 executed_count=20276256 deferred_cells=35 deferred_count=771170400 tested=20276256 root_survivors=1927 norm_survivors=2 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell9_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=171.4s
```

Interpretation: subcell 9 `(-2,1)` fully executed (20,276,256 tested), no hits / no raising hits; killed as a producer (`kill_subcell9_as_producer=1`). Span unchanged 5/6 -> 5/6; `delta_paid=0`, `closes=0`, `grh=1`. Remaining 35 cells (771,170,400 candidates) deferred, not killed.

Friction footer: long run backgrounded after ~127s despite 300s timeout request (yield cap); completed in 171.4s with EXIT:0. No other friction; script unedited.
