# swarm116 crack97 cell7

Command: `timeout 300 python3 -u drafts/crack97.py 7`
Repo: `~/workspace/goormaghtigh-lean`
Cell: 7 = (-2,-2), previously unbanked. Script not edited. No git/Lean/GHA.

## Full output

```
price cell_16_7_abs3=1319077760 partition_cells=36 20x38918880+16x33793760 executing cell7=(-2, -2) count=33793760 deferred_cells=35 deferred_count=1285284000
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=18.5s
  progress supports=500/5005 tested=3376000 root_survivors_so_far=347 elapsed=39.3s rate=85857/s
  progress supports=1000/5005 tested=6752000 root_survivors_so_far=644 elapsed=55.6s rate=121375/s
  progress supports=1500/5005 tested=10128000 root_survivors_so_far=991 elapsed=65.6s rate=154311/s
  progress supports=2000/5005 tested=13504000 root_survivors_so_far=1308 elapsed=78.1s rate=172888/s
  progress supports=2500/5005 tested=16880000 root_survivors_so_far=1601 elapsed=86.1s rate=195944/s
  progress supports=3000/5005 tested=20256000 root_survivors_so_far=1964 elapsed=89.0s rate=227642/s
  progress supports=3500/5005 tested=23632000 root_survivors_so_far=2333 elapsed=91.9s rate=257114/s
  progress supports=4000/5005 tested=27008000 root_survivors_so_far=2642 elapsed=94.8s rate=284850/s
  progress supports=4500/5005 tested=30384000 root_survivors_so_far=2983 elapsed=97.6s rate=311315/s
  progress supports=5000/5005 tested=33760000 root_survivors_so_far=3314 elapsed=100.6s rate=335680/s
  progress supports=5005/5005 tested=33793760 root_survivors_so_far=3318 elapsed=100.6s rate=335900/s
RESULT crack97 c19_deg16_w7_abs3_present_subcell7_c0_ctop=(-2, -2) cell=1319077760 partition=36cells_20x38918880_16x33793760 executed_count=33793760 deferred_cells=35 deferred_count=1285284000 tested=33793760 root_survivors=3318 norm_survivors=1 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell7_as_producer=1 delta_paid=0 closes=0 grh=1
Friction footer: crack75 template adapted M=16, same (c0,c_top) 36-cell partition; c0-only pieces 175-233M too big for cap, cell7 (-2,-2) 33,793,760 fits observed ~0.28-0.35M/s; hardcoded crack81 cell0 asserts 7776/38918880 replaced by executed-derived asserts; all 36 cell counts asserted vs assignment matrix; other 35 cells (1,285,284,000) named deferred/rerunnable by index, not killed. Raising hit still iso-gated (isoUsed=1)+saturation/Coleman/delta_class.
EXIT:0 elapsed=100.8s
EXIT:0
```

## RESULT / EXIT

```
RESULT crack97 c19_deg16_w7_abs3_present_subcell7_c0_ctop=(-2, -2) cell=1319077760 partition=36cells_20x38918880_16x33793760 executed_count=33793760 deferred_cells=35 deferred_count=1285284000 tested=33793760 root_survivors=3318 norm_survivors=1 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell7_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=100.8s
EXIT:0
```

Interpretation: cell7 (-2,-2) executed in full (33,793,760 tested), root_survivors=3318, norm_survivors=1, exact_norm_pass=0, hits=0, raising_hits=0, t19_span unchanged 5/6->5/6, kill_subcell7_as_producer=1, delta_paid=0, closes=0, grh=1. Other 35 cells deferred (1,285,284,000), not killed.

Friction footer: crack75 template adapted M=16, same (c0,c_top) 36-cell partition; c0-only pieces 175-233M too big for cap, cell7 (-2,-2) 33,793,760 fits observed ~0.28-0.35M/s; hardcoded crack81 cell0 asserts 7776/38918880 replaced by executed-derived asserts; all 36 cell counts asserted vs assignment matrix; other 35 cells (1,285,284,000) named deferred/rerunnable by index, not killed. Raising hit still iso-gated (isoUsed=1)+saturation/Coleman/delta_class. Execution friction: none; completed in 100.8s under 300s cap, self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1.
