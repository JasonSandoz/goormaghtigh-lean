# swarm115 crack97 cell16

Command: `timeout 300 python3 -u drafts/crack97.py 16` (repo ~/workspace/goormaghtigh-lean, no git/Lean/GHA, script not edited)

```
price cell_16_7_abs3=1319077760 partition_cells=36 20x38918880+16x33793760 executing cell16=(-1, 2) count=33793760 deferred_cells=35 deferred_count=1285284000
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=11.2s
  progress supports=5000/5005 tested=33760000 root_survivors_so_far=3113 elapsed=179.6s rate=187953/s
  progress supports=5005/5005 tested=33793760 root_survivors_so_far=3116 elapsed=179.8s rate=187919/s
RESULT crack97 c19_deg16_w7_abs3_present_subcell16_c0_ctop=(-1, 2) cell=1319077760 partition=36cells_20x38918880_16x33793760 executed_count=33793760 deferred_cells=35 deferred_count=1285284000 tested=33793760 root_survivors=3116 norm_survivors=5 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell16_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=181.5s
```

Interpretation: cell16 (-1,2) fully executed, 33,793,760 tested, 0 hits / 0 raising hits; subcell16 killed as producer. Span unchanged 5/6, delta_paid=0, closes=0, grh=1. Other 35 cells (1,285,284,000) deferred, not killed.

Friction footer: script's own footer: crack75 template adapted M=16, same (c0,c_top) 36-cell partition; c0-only pieces 175-233M too big for cap, cell7 (-2,-2) 33,793,760 fits observed ~0.28-0.35M/s; hardcoded crack81 cell0 asserts replaced by executed-derived asserts; all 36 cell counts asserted vs assignment matrix; other 35 cells named deferred/rerunnable by index, not killed. Raising hit still iso-gated (isoUsed=1)+saturation/Coleman/delta_class. Execution friction: run backgrounded after ~127s despite yield_ms; completed in 181.5s under 300s cap, rate ~188k/s, no timeout.
