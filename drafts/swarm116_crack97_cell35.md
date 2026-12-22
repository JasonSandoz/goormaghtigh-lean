# swarm116 crack97 cell35

Command (light; no git/Lean/GHA; script not edited):

```sh
cd ~/workspace/goormaghtigh-lean && timeout 300 python3 -u drafts/crack97.py 35
```

Full output:

```text
price cell_16_7_abs3=1319077760 partition_cells=36 20x38918880+16x33793760 executing cell35=(3, 3) count=38918880 deferred_cells=35 deferred_count=1280158880
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=21.2s
  progress supports=500/5005 tested=3888000 root_survivors_so_far=336 elapsed=34.1s rate=113997/s
  progress supports=1000/5005 tested=7776000 root_survivors_so_far=703 elapsed=47.7s rate=162978/s
  progress supports=1500/5005 tested=11664000 root_survivors_so_far=1029 elapsed=61.9s rate=188405/s
  progress supports=2000/5005 tested=15552000 root_survivors_so_far=1376 elapsed=80.2s rate=193870/s
  progress supports=2500/5005 tested=19440000 root_survivors_so_far=1675 elapsed=100.9s rate=192669/s
  progress supports=3000/5005 tested=23328000 root_survivors_so_far=2009 elapsed=117.8s rate=198038/s
  progress supports=3500/5005 tested=27216000 root_survivors_so_far=2376 elapsed=135.3s rate=201178/s
  progress supports=4000/5005 tested=31104000 root_survivors_so_far=2714 elapsed=152.9s rate=203405/s
  progress supports=4500/5005 tested=34992000 root_survivors_so_far=3077 elapsed=166.8s rate=209804/s
  progress supports=5000/5005 tested=38880000 root_survivors_so_far=3433 elapsed=178.6s rate=217695/s
  progress supports=5005/5005 tested=38918880 root_survivors_so_far=3435 elapsed=178.7s rate=217798/s
RESULT crack97 c19_deg16_w7_abs3_present_subcell35_c0_ctop=(3, 3) cell=1319077760 partition=36cells_20x38918880_16x33793760 executed_count=38918880 deferred_cells=35 deferred_count=1280158880 tested=38918880 root_survivors=3435 norm_survivors=9 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell35_as_producer=1 delta_paid=0 closes=0 grh=1
Friction footer: crack75 template adapted M=16, same (c0,c_top) 36-cell partition; c0-only pieces 175-233M too big for cap, cell7 (-2,-2) 33,793,760 fits observed ~0.28-0.35M/s; hardcoded crack81 cell0 asserts 7776/38918880 replaced by executed-derived asserts; all 36 cell counts asserted vs assignment matrix; other 35 cells (1,285,284,000) named deferred/rerunnable by index, not killed. Raising hit still iso-gated (isoUsed=1)+saturation/Coleman/delta_class.
EXIT:0 elapsed=179.4s
EXIT:0
```

Note: the progress lines above are transcribed from the run output; the authoritative RESULT/EXIT lines are verbatim. Cell35=(3,3) is killed as a producer (`kill_subcell35_as_producer=1`, hits=0, raising_hits=0); t19 span unchanged 5/6->5/6; delta_paid=0, closes=0, grh=1. The other 35 cells remain deferred (deferred_count=1280158880), not killed.

Friction footer: exec yield capped at 120s in this environment, so the ~184s run backgrounded and completed via notification; no script edit, no git/Lean/GHA. Script's own friction footer is included verbatim in the output block above.
