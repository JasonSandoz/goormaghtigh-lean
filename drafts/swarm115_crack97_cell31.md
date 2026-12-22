# swarm115 crack97 cell31

Command: `timeout 300 python3 -u drafts/crack97.py 31` (no edit; no git/Lean/GHA)

```
price cell_16_7_abs3=1319077760 partition_cells=36 20x38918880+16x33793760 executing cell31=(3, -2) count=38918880 deferred_cells=35 deferred_count=1280158880
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=6.3s
  progress supports=5005/5005 tested=38918880 root_survivors_so_far=3622 elapsed=218.8s rate=177888/s
RESULT crack97 c19_deg16_w7_abs3_present_subcell31_c0_ctop=(3, -2) cell=1319077760 partition=36cells_20x38918880_16x33793760 executed_count=38918880 deferred_cells=35 deferred_count=1280158880 tested=38918880 root_survivors=3622 norm_survivors=4 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell31_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=221.0s
```

Interpretation: cell31 (c0,c_top)=(3,-2) executed in full (38,918,880 tested); 3622 root survivors, 4 norm survivors, 0 exact-norm passes, 0 hits / 0 raising hits. Subcell31 killed as producer; t19 span unchanged 5/6. Remaining 35 cells (1,280,158,880) deferred, not killed. delta_paid=0, closes=0, grh=1.

Friction footer: crack75 template adapted M=16, same (c0,c_top) 36-cell partition; c0-only pieces 175-233M too big for cap, cell7 (-2,-2) 33,793,760 fits observed ~0.28-0.35M/s; hardcoded crack81 cell0 asserts 7776/38918880 replaced by executed-derived asserts; all 36 cell counts asserted vs assignment matrix; other 35 cells (1,285,284,000) named deferred/rerunnable by index, not killed. Raising hit still iso-gated (isoUsed=1)+saturation/Coleman/delta_class. Execution friction: run backgrounded after ~127s foreground yield; completed within 300s cap at 221.0s, no retry needed.
