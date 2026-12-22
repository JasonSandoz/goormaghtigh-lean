# swarm115 crack81 cell3

Command: `timeout 300 python3 -u drafts/crack81.py 3` (no git/Lean/GHA, script not edited)

```
price cell_16_7_abs3=1319077760 partition_cells=36 20x38918880+16x33793760 executing cell3=(-3, 1) count=38918880 deferred_cells=35 deferred_count=1280158880
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=42.3s
  progress supports=5005/5005 tested=38918880 root_survivors_so_far=3278 elapsed=202.3s rate=192375/s
RESULT crack81 c19_deg16_w7_abs3_present_subcell3_c0_ctop=(-3, 1) cell=1319077760 partition=36cells_20x38918880_16x33793760 executed_count=38918880 deferred_cells=35 deferred_count=1280158880 tested=38918880 root_survivors=3278 norm_survivors=3 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell3_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=203.3s
```

Verdict: cell3 (-3,1) exhausted, 38,918,880 tested, 0 hits / 0 raising hits, span unchanged 5/6. Subcell3 killed as producer only; 35 cells (1,280,158,880) remain deferred, not killed. delta_paid=0, closes=0, grh=1.

Friction footer: crack75 template adapted M=16, same (c0,c_top) 36-cell partition; c0-only pieces 175-233M too big for cap, cell0 38,918,880 fits observed ~0.28-0.35M/s; all 36 cell counts asserted vs assignment matrix; other 35 cells (1,280,158,880) named deferred/rerunnable by index, not killed. Raising hit still iso-gated (isoUsed=1)+saturation/Coleman/delta_class. Run took 203.3s under parallel load (self_test 42.3s of it); rate ~192k/s vs template estimate — budget full 300s per cell under swarm contention.
