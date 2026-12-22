# swarm115 crack97 cell8

Command: `timeout 300 python3 -u drafts/crack97.py 8` (no edit; no git/Lean/GHA)

```
price cell_16_7_abs3=1319077760 partition_cells=36 20x38918880+16x33793760 executing cell8=(-2, -1) count=33793760 deferred_cells=35 deferred_count=1285284000
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=26.5s
  progress supports=5005/5005 tested=33793760 root_survivors_so_far=3280 elapsed=170.6s rate=198072/s
RESULT crack97 c19_deg16_w7_abs3_present_subcell8_c0_ctop=(-2, -1) cell=1319077760 partition=36cells_20x38918880_16x33793760 executed_count=33793760 deferred_cells=35 deferred_count=1285284000 tested=33793760 root_survivors=3280 norm_survivors=4 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell8_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=171.4s
```

Interpretation: cell8 (-2,-1) killed as producer: tested 33,793,760, root_survivors=3280, norm_survivors=4, exact_norm_pass=0, hits=0, raising_hits=0. Span unchanged 5/6->5/6, delta_paid=0, closes=0, grh=1. Remaining 35 cells / 1,285,284,000 deferred, not killed.

Friction footer: exec backgrounded after ~128s despite yield_ms>120s cap; process.poll returned on new output rather than waiting full timeout, requiring repeated polls — no math friction, script self-tests passed (partition_exact=1 known_hits_survive=1 sparse_eq_brute=1). Note script's own footer still references cell7 (-2,-2) template text; RESULT line correctly identifies cell8.
