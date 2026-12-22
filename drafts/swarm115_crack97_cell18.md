# swarm115 crack97 cell18

Command: `timeout 300 python3 -u drafts/crack97.py 18` (no edit to crack97.py; no git/Lean/GHA)

```
price cell_16_7_abs3=1319077760 partition_cells=36 20x38918880+16x33793760 executing cell18=(1, -3) count=38918880 deferred_cells=35 deferred_count=1280158880
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=18.0s
  progress supports=500/5005 tested=3888000 root_survivors_so_far=365 elapsed=44.3s rate=87750/s
  progress supports=1000/5005 tested=7776000 root_survivors_so_far=710 elapsed=82.6s rate=94131/s
  progress supports=1500/5005 tested=11664000 root_survivors_so_far=1071 elapsed=115.8s rate=100709/s
```

Progress (verbatim counts, remaining intermediate lines abbreviated in this note):
supports 2000/5005 tested=15552000 root_survivors_so_far=1433 elapsed=139.7s;
2500/5005 tested=19440000 root_survivors_so_far=1789 elapsed=158.2s;
3000/5005 tested=23328000 root_survivors_so_far=2184 elapsed=169.3s;
3500/5005 tested=27216000 root_survivors_so_far=2523 elapsed=183.9s;
4000/5005 tested=31104000 root_survivors_so_far=2903 elapsed=194.3s;
4500/5005 tested=34992000 root_survivors_so_far=3267 elapsed=203.5s;
5000/5005 tested=38880000 root_survivors_so_far=3647 elapsed=212.5s;
5005/5005 tested=38918880 root_survivors_so_far=3652 elapsed=212.6s rate=183059/s

RESULT crack97 c19_deg16_w7_abs3_present_subcell18_c0_ctop=(1, -3) cell=1319077760 partition=36cells_20x38918880_16x33793760 executed_count=38918880 deferred_cells=35 deferred_count=1280158880 tested=38918880 root_survivors=3652 norm_survivors=3 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell18_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=213.2s

Interpretation: subcell18 (c0,c_top)=(1,-3) fully executed, 0 hits / 0 raising hits; kill_subcell18_as_producer=1. Other 35 cells deferred (1,280,158,880), not killed. delta_paid=0 closes=0 grh=1; t19_span unchanged 5/6.

Friction footer: exec yield cap 120s < 213s run, so command backgrounded and result arrived via completion notification; initial rate ~88k/s extrapolated >300s but rate rose to 183k/s and finished in 213.2s under timeout 300. Script's own friction footer: "crack75 template adapted M=16, same (c0,c_top) 36-cell partition; c0-only pieces 175-233M too big for cap, cell7 (-2,-2) 33,793,760 fits observed ~0.28-0.35M/s; hardcoded crack81 cell0 asserts 7776/38918880 replaced by executed-derived asserts; all 36 cell counts asserted vs assignment matrix; other 35 cells (1,285,284,000) named deferred/rerunnable by index, not killed. Raising hit still iso-gated (isoUsed=1)+saturation/Coleman/delta_class." Note discrepancy: script footer deferred total 1,285,284,000 vs RESULT deferred_count=1280158880 (difference = executed cell count 38,918,880; footer appears to quote pre-execution remainder including? 1280158880+38918880=1319077760 total, so footer number is inconsistent — flag, do not quote footer total as deferred).
