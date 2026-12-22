# swarm116 crack97 cell32

Command: `timeout 300 python3 -u drafts/crack97.py 32` (script not edited; no git/Lean/GHA)

```
price cell_16_7_abs3=1319077760 partition_cells=36 20x38918880+16x33793760 executing cell32=(3, -1) count=38918880 deferred_cells=35 deferred_count=1280158880
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=10.3s
  progress supports=500/5005 tested=3888000 root_survivors_so_far=404 elapsed=26.4s rate=147269/s
  progress supports=1000/5005 tested=7776000 root_survivors_so_far=779 elapsed=47.8s rate=162726/s
  progress supports=1500/5005 tested=11664000 root_survivors_so_far=1148 elapsed=77.0s rate=151534/s
  progress supports=2000/5005 tested=15552000 root_survivors_so_far=1547 elapsed=101.9s rate=152616/s
  progress supports=2500/5005 tested=19440000 root_survivors_so_far=1915 elapsed=114.5s rate=169793/s
  progress supports=3000/5005 tested=23328000 root_survivors_so_far=2359 elapsed=135.0s rate=172800/s
  progress supports=3500/5005 tested=27216000 root_survivors_so_far=2755 elapsed=153.9s rate=176834/s
  progress supports=4000/5005 tested=31104000 root_survivors_so_far=3137 elapsed=170.6s rate=182335/s
  progress supports=4500/5005 tested=34992000 root_survivors_so_far=3495 elapsed=182.0s rate=192278/s
  progress supports=5000/5005 tested=38880000 root_survivors_so_far=3819 elapsed=194.8s rate=199581/s
  progress supports=5005/5005 tested=38918880 root_survivors_so_far=3821 elapsed=194.9s rate=199696/s
RESULT crack97 c19_deg16_w7_abs3_present_subcell32_c0_ctop=(3, -1) cell=1319077760 partition=36cells_20x38918880_16x33793760 executed_count=38918880 deferred_cells=35 deferred_count=1280158880 tested=38918880 root_survivors=3821 norm_survivors=6 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell32_as_producer=1 delta_paid=0 closes=0 grh=1
Friction footer: crack75 template adapted M=16, same (c0,c_top) 36-cell partition; c0-only pieces 175-233M too big for cap, cell7 (-2,-2) 33,793,760 fits observed ~0.28-0.35M/s; hardcoded crack81 cell0 asserts 7776/38918880 replaced by executed-derived asserts; all 36 cell counts asserted vs assignment matrix; other 35 cells (1,285,284,000) named deferred/rerunnable by index, not killed. Raising hit still iso-gated (isoUsed=1)+saturation/Coleman/delta_class.
EXIT:0 elapsed=195.5s
EXIT:0
```

## Friction footer
- Backgrounded after ~125s (yield cap); completed in 195.5s under timeout 300, no rerun needed.
- Only this note written; script unedited, no git/Lean/GHA.
