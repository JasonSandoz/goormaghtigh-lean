# swarm115 crack97 cell14

Command: `timeout 300 python3 -u drafts/crack97.py 14` in `~/workspace/goormaghtigh-lean` (no git/Lean/GHA; script not edited).

```text
price cell_16_7_abs3=1319077760 partition_cells=36 20x38918880+16x33793760 executing cell14=(-1, -1) count=33793760 deferred_cells=35 deferred_count=1285284000
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=13.9s
  progress supports=500/5005 tested=3376000 root_survivors_so_far=320 elapsed=32.6s rate=103575/s
  progress supports=1000/5005 tested=6752000 root_survivors_so_far=645 elapsed=55.5s rate=121705/s
  progress supports=1500/5005 tested=10128000 root_survivors_so_far=968 elapsed=78.8s rate=128550/s
  progress supports=2000/5005 tested=13504000 root_survivors_so_far=1351 elapsed=97.7s rate=138240/s
  progress supports=2500/5005 tested=16880000 root_survivors_so_far=1682 elapsed=107.3s rate=157307/s
  progress supports=3000/5005 tested=20256000 root_survivors_so_far=2044 elapsed=118.7s rate=170693/s
  progress supports=3500/5005 tested=23632000 root_survivors_so_far=2414 elapsed=134.2s rate=176134/s
  progress supports=4000/5005 tested=27008000 root_survivors_so_far=2743 elapsed=143.7s rate=187972/s
  progress supports=4500/5005 tested=30384000 root_survivors_so_far=3099 elapsed=163.9s rate=185406/s
  progress supports=5000/5005 tested=33760000 root_survivors_so_far=3457 elapsed=184.2s rate=183299/s
  progress supports=5005/5005 tested=33793760 root_survivors_so_far=3459 elapsed=184.4s rate=183283/s
RESULT crack97 c19_deg16_w7_abs3_present_subcell14_c0_ctop=(-1, -1) cell=1319077760 partition=36cells_20x38918880_16x33793760 executed_count=33793760 deferred_cells=35 deferred_count=1285284000 tested=33793760 root_survivors=3459 norm_survivors=7 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell14_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=185.8s
```

Interpretation: cell14 `(-1,-1)` fully executed (33,793,760 tested); no hits/raising hits, span unchanged 5/6, `kill_subcell14_as_producer=1`, `delta_paid=0`, `closes=0`. Other 35 cells deferred (1,285,284,000), not killed.

Friction footer: crack75 template adapted M=16, same (c0,c_top) 36-cell partition; c0-only pieces 175-233M too big for cap, cell7 (-2,-2) 33,793,760 fits observed ~0.28-0.35M/s; hardcoded crack81 cell0 asserts 7776/38918880 replaced by executed-derived asserts; all 36 cell counts asserted vs assignment matrix; other 35 cells (1,285,284,000) named deferred/rerunnable by index, not killed. Raising hit still iso-gated (isoUsed=1)+saturation/Coleman/delta_class. Execution friction: foreground yield capped below 300s, so run completed via background delivery (~189.8s wall).
