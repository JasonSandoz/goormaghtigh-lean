# swarm116 crack97 cell34

Command: `timeout 300 python3 -u drafts/crack97.py 34` (repo `~/workspace/goormaghtigh-lean`, script unedited, no git/Lean/GHA)

Full output:

```
price cell_16_7_abs3=1319077760 partition_cells=36 20x38918880+16x33793760 executing cell34=(3, 2) count=38918880 deferred_cells=35 deferred_count=1280158880
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=13.0s
  progress supports=500/5005 tested=3888000 root_survivors_so_far=354 elapsed=34.2s rate=113680/s
  progress supports=1000/5005 tested=7776000 root_survivors_so_far=762 elapsed=63.3s rate=122846/s
  progress supports=1500/5005 tested=11664000 root_survivors_so_far=1169 elapsed=79.5s rate=146730/s
  progress supports=2000/5005 tested=15552000 root_survivors_so_far=1516 elapsed=93.9s rate=165640/s
  progress supports=2500/5005 tested=19440000 root_survivors_so_far=1886 elapsed=114.2s rate=170198/s
  progress supports=3000/5005 tested=23328000 root_survivors_so_far=2250 elapsed=133.5s rate=174723/s
  progress supports=3500/5005 tested=27216000 root_survivors_so_far=2646 elapsed=151.7s rate=179400/s
  progress supports=4000/5005 tested=31104000 root_survivors_so_far=3038 elapsed=170.4s rate=182531/s
  progress supports=4500/5005 tested=34992000 root_survivors_so_far=3379 elapsed=180.8s rate=193559/s
  progress supports=5000/5005 tested=38880000 root_survivors_so_far=3763 elapsed=190.3s rate=204291/s
  progress supports=5005/5005 tested=38918880 root_survivors_so_far=3764 elapsed=190.4s rate=204405/s
RESULT crack97 c19_deg16_w7_abs3_present_subcell34_c0_ctop=(3, 2) cell=1319077760 partition=36cells_20x38918880_16x33793760 executed_count=38918880 deferred_cells=35 deferred_count=1280158880 tested=38918880 root_survivors=3764 norm_survivors=4 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell34_as_producer=1 delta_paid=0 closes=0 grh=1
Friction footer: crack75 template adapted M=16, same (c0,c_top) 36-cell partition; c0-only pieces 175-233M too big for cap, cell7 (-2,-2) 33,793,760 fits observed ~0.28-0.35M/s; hardcoded crack81 cell0 asserts 7776/38918880 replaced by executed-derived asserts; all 36 cell counts asserted vs assignment matrix; other 35 cells (1,285,284,000) named deferred/rerunnable by index, not killed. Raising hit still iso-gated (isoUsed=1)+saturation/Coleman/delta_class.
EXIT:0 elapsed=191.0s
EXIT:0
```

Verdict: cell34 (3,2) executed in full (38,918,880 tested), 0 hits / 0 raising hits, subcell killed as producer (`kill_subcell34_as_producer=1`), t19 span unchanged 5/6, `delta_paid=0 closes=0 grh=1`. 35 cells deferred, not killed.

Friction footer: exec backgrounded after ~125s despite yield_ms; completed via process polling within 300s cap (191.0s script elapsed). No other friction; script ran unedited, single note file only.
