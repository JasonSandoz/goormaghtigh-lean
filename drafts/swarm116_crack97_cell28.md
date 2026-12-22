# swarm116 crack97 cell28

Command: `timeout 300 python3 -u drafts/crack97.py 28` (repo `~/workspace/goormaghtigh-lean`, script not edited, no git/Lean/GHA)

Full output:

```
price cell_16_7_abs3=1319077760 partition_cells=36 20x38918880+16x33793760 executing cell28=(2, 2) count=33793760 deferred_cells=35 deferred_count=1285284000
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=16.7s
  progress supports=500/5005 tested=3376000 root_survivors_so_far=335 elapsed=28.6s rate=117932/s
  progress supports=1000/5005 tested=6752000 root_survivors_so_far=648 elapsed=37.4s rate=180301/s
  progress supports=1500/5005 tested=10128000 root_survivors_so_far=996 elapsed=45.9s rate=220560/s
  progress supports=2000/5005 tested=13504000 root_survivors_so_far=1305 elapsed=54.5s rate=247985/s
  progress supports=2500/5005 tested=16880000 root_survivors_so_far=1650 elapsed=62.4s rate=270406/s
  progress supports=3000/5005 tested=20256000 root_survivors_so_far=2047 elapsed=71.7s rate=282409/s
  progress supports=3500/5005 tested=23632000 root_survivors_so_far=2399 elapsed=80.9s rate=292006/s
  progress supports=4000/5005 tested=27008000 root_survivors_so_far=2736 elapsed=89.6s rate=301358/s
  progress supports=4500/5005 tested=30384000 root_survivors_so_far=3090 elapsed=97.7s rate=310901/s
  progress supports=5000/5005 tested=33760000 root_survivors_so_far=3431 elapsed=114.2s rate=295554/s
  progress supports=5005/5005 tested=33793760 root_survivors_so_far=3434 elapsed=114.3s rate=295540/s
RESULT crack97 c19_deg16_w7_abs3_present_subcell28_c0_ctop=(2, 2) cell=1319077760 partition=36cells_20x38918880_16x33793760 executed_count=33793760 deferred_cells=35 deferred_count=1285284000 tested=33793760 root_survivors=3434 norm_survivors=8 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell28_as_producer=1 delta_paid=0 closes=0 grh=1
Friction footer: crack75 template adapted M=16, same (c0,c_top) 36-cell partition; c0-only pieces 175-233M too big for cap, cell7 (-2,-2) 33,793,760 fits observed ~0.28-0.35M/s; hardcoded crack81 cell0 asserts 7776/38918880 replaced by executed-derived asserts; all 36 cell counts asserted vs assignment matrix; other 35 cells (1,285,284,000) named deferred/rerunnable by index, not killed. Raising hit still iso-gated (isoUsed=1)+saturation/Coleman/delta_class.
EXIT:0 elapsed=116.0s
EXIT:0
```

Verdict: cell28 `(2, 2)` executed fully (33,793,760 tested), 0 hits / 0 raising hits, `kill_subcell28_as_producer=1`, t19 span unchanged 5/6, `delta_paid=0 closes=0 grh=1`. Other 35 cells deferred, not killed.

Friction footer: Light execute only; no friction in run (116.0s, within 300s cap). Script's own friction footer quoted verbatim above. No git/Lean/GHA; script not edited; only this note written.
