# swarm115 crack97 cell12

Command: `timeout 300 python3 -u drafts/crack97.py 12` (no edit to crack97.py; no git/Lean/GHA)

```
price cell_16_7_abs3=1319077760 partition_cells=36 20x38918880+16x33793760 executing cell12=(-1, -3) count=38918880 deferred_cells=35 deferred_count=1280158880
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=8.4s
RESULT crack97 c19_deg16_w7_abs3_present_subcell12_c0_ctop=(-1, -3) cell=1319077760 partition=36cells_20x38918880_16x33793760 executed_count=38918880 deferred_cells=35 deferred_count=1280158880 tested=38918880 root_survivors=3818 norm_survivors=3 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell12_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=165.5s
```

Interpretation: cell12 (-1,-3) exhausted, 38,918,880 tested, 3818 root survivors, 3 norm survivors, 0 exact-norm pass / hits / raising hits. t19 span unchanged 5/6, delta_paid=0, closes=0, grh=1. 35 cells deferred (1,280,158,880), not killed.

Friction footer: crack75 template adapted M=16, same (c0,c_top) 36-cell partition; c0-only pieces 175-233M too big for cap, cell7 (-2,-2) 33,793,760 fits observed ~0.28-0.35M/s; hardcoded crack81 cell0 asserts 7776/38918880 replaced by executed-derived asserts; all 36 cell counts asserted vs assignment matrix; other 35 cells (1,285,284,000) named deferred/rerunnable by index, not killed. Raising hit still iso-gated (isoUsed=1)+saturation/Coleman/delta_class.
Note: script friction text says deferred 1,285,284,000 vs RESULT deferred_count=1280158880; RESULT line is authoritative for this run.
