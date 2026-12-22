# swarm113 crack75 cell6

Command: `timeout 300 python3 -u drafts/crack75.py 6` (no edits, no git/Lean/GHA)

```
price cell_15_7_abs3=791446656 partition_cells=36 20x23351328+16x20276256 executing cell6=(-2, -3) count=23351328 deferred_cells=35 deferred_count=768095328
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=21.0s
  progress supports=3003/3003 tested=23351328 root_survivors_so_far=2222 elapsed=124.1s rate=188137/s
RESULT crack75 c19_deg15_w7_abs3_present_subcell6_c0_ctop=(-2, -3) cell=791446656 partition=36cells_20x23351328_16x20276256 executed_count=23351328 deferred_cells=35 deferred_count=768095328 tested=23351328 root_survivors=2222 norm_survivors=2 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell6_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=124.4s
```

Verdict: cell6 (-2,-3) killed as producer; hits=0, raising_hits=0, span unchanged 5/6, delta_paid=0, closes=0. 35 cells / 768,095,328 deferred, not killed.

Friction footer: Script's printed friction footer is stale for this run (says "cell0 (-3,-3) executed, other 35 cells...") — RESULT line above is authoritative for cell6. Exec backgrounded after ~125s yield cap; completed via poll, total 130.7s wall, script elapsed 124.4s, within 300s cap. No other friction.
