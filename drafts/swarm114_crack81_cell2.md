# swarm114 crack81 cell2

Command: `timeout 300 python3 -u drafts/crack81.py 2` (no edit, no git/Lean/GHA)

```
price cell_16_7_abs3=1319077760 partition_cells=36 20x38918880+16x33793760 executing cell2=(-3, -1) count=38918880 deferred_cells=35 deferred_count=1280158880
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=14.6s
RESULT crack81 c19_deg16_w7_abs3_present_subcell2_c0_ctop=(-3, -1) cell=1319077760 partition=36cells_20x38918880_16x33793760 executed_count=38918880 deferred_cells=35 deferred_count=1280158880 tested=38918880 root_survivors=3369 norm_survivors=4 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell2_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=194.9s
```

Interpretation: subcell2 (c0,c_top)=(-3,-1) killed as producer: 38,918,880 tested, 3,369 root survivors, 4 norm survivors, 0 exact-norm passes, 0 hits/raising hits. Span unchanged 5/6. Remaining 35 cells / 1,280,158,880 deferred, not killed. delta_paid=0, closes=0, grh=1.

Friction footer: run slower than script's assumed ~0.28-0.35M/s (observed ~202k/s overall, parallel load), 194.9s still within 300s cap; script's embedded friction footer references cell0 rates, not this cell. No other friction.
