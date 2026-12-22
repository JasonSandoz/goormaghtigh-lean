# swarm116 crack97 cell33

Command (timeout<=300, script not edited, no git/Lean/GHA):
`timeout 300 python3 -u drafts/crack97.py 33`

Full output:
```
price cell_16_7_abs3=1319077760 partition_cells=36 20x38918880+16x33793760 executing cell33=(3, 1) count=38918880 deferred_cells=35 deferred_count=1280158880
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=13.8s
  progress supports=500/5005 tested=3888000 root_survivors_so_far=396 elapsed=36.6s rate=106295/s
  progress supports=1000/5005 tested=7776000 root_survivors_so_far=769 elapsed=49.0s rate=158757/s
  progress supports=1500/5005 tested=11664000 root_survivors_so_far=1161 elapsed=59.7s rate=195398/s
  progress supports=2000/5005 tested=15552000 root_survivors_so_far=1556 elapsed=70.4s rate=220951/s
  progress supports=2500/5005 tested=19440000 root_survivors_so_far=1939 elapsed=92.3s rate=210630/s
  progress supports=3000/5005 tested=23328000 root_survivors_so_far=2347 elapsed=106.0s rate=220062/s
  progress supports=3500/5005 tested=27216000 root_survivors_so_far=2738 elapsed=127.2s rate=213980/s
  progress supports=4000/5005 tested=31104000 root_survivors_so_far=3141 elapsed=147.5s rate=210888/s
  progress supports=4500/5005 tested=34992000 root_survivors_so_far=3531 elapsed=159.6s rate=219275/s
  progress supports=5000/5005 tested=38880000 root_survivors_so_far=3897 elapsed=168.2s rate=231145/s
  progress supports=5005/5005 tested=38918880 root_survivors_so_far=3898 elapsed=168.3s rate=231223/s
RESULT crack97 c19_deg16_w7_abs3_present_subcell33_c0_ctop=(3, 1) cell=1319077760 partition=36cells_20x38918880_16x33793760 executed_count=38918880 deferred_cells=35 deferred_count=1280158880 tested=38918880 root_survivors=3898 norm_survivors=4 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell33_as_producer=1 delta_paid=0 closes=0 grh=1
Friction footer: crack75 template adapted M=16, same (c0,c_top) 36-cell partition; c0-only pieces 175-233M too big for cap, cell7 (-2,-2) 33,793,760 fits observed ~0.28-0.35M/s; hardcoded crack81 cell0 asserts 7776/38918880 replaced by executed-derived asserts; all 36 cell counts asserted vs assignment matrix; other 35 cells (1,285,284,000) named deferred/rerunnable by index, not killed. Raising hit still iso-gated (isoUsed=1)+saturation/Coleman/delta_class.
EXIT:0 elapsed=169.1s
EXIT:0
```

Verdict: cell33=(3,1) exhausted, hits=0, raising_hits=0, kill_subcell33_as_producer=1, t19_span unchanged 5/6->5/6, delta_paid=0, closes=0. Other 35 cells deferred, not killed.

Friction footer: exec backgrounded after ~125s despite yield_ms request (cap 120s), requiring process.poll to completion (~169.1s script elapsed, within 300s timeout); no other friction. Script unedited; only this note written; no git/Lean/GHA.
