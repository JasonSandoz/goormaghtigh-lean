# swarm115 crack97 cell13

Command: `timeout 300 python3 -u drafts/crack97.py 13` (no git/Lean/GHA, script not edited)

```
price cell_16_7_abs3=1319077760 partition_cells=36 20x38918880+16x33793760 executing cell13=(-1, -2) count=33793760 deferred_cells=35 deferred_count=1285284000
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=14.3s
RESULT crack97 c19_deg16_w7_abs3_present_subcell13_c0_ctop=(-1, -2) cell=1319077760 partition=36cells_20x38918880_16x33793760 executed_count=33793760 deferred_cells=35 deferred_count=1285284000 tested=33793760 root_survivors=3472 norm_survivors=2 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell13_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=193.2s
```

Verdict: cell13 (-1,-2) exhausted, 0 hits / 0 raising hits; killed as producer only. Other 35 cells (1,285,284,000) deferred, not killed. t19 span unchanged 5/6, delta_paid=0, closes=0.

Friction footer: exec yield capped at 120s so run backgrounded (proc) and was polled to completion; script's own friction note mentions cell7 while executing cell13 (stale template text, RESULT fields are cell13-specific). Rate ~178k/s final, slower than template estimate, but finished 193.2s < 300s cap.
