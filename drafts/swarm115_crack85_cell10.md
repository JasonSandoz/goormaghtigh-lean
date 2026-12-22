# swarm115 crack85 cell10

Command: `timeout 300 python3 -u drafts/crack85.py 10` (no git/Lean/GHA, script not edited)

```
price cell_15_7_abs3=791446656 partition_cells=36 20x23351328+16x20276256 executing cell10=(-2, 2) count=20276256 deferred_cells=35 deferred_count=771170400
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=42.6s
  progress supports=3003/3003 tested=20276256 root_survivors_so_far=1808 elapsed=143.6s rate=141212/s
RESULT crack85 c19_deg15_w7_abs3_present_subcell10_c0_ctop=(-2, 2) cell=791446656 partition=36cells_20x23351328_16x20276256 executed_count=20276256 deferred_cells=35 deferred_count=771170400 tested=20276256 root_survivors=1808 norm_survivors=0 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell10_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=144.2s
```

Verdict: cell10 (-2,2) killed as producer (0 hits / 0 raising_hits); t19 span unchanged 5/6; delta_paid=0, closes=0. Other 35 cells deferred (771,170,400).

Friction footer: exec backgrounded after ~126s despite yield_ms request (cap 120s); completed via poll, total 144.2s < 300s timeout. No other friction; script self_test passed (partition_exact=1 known_hits_survive=1 sparse_eq_brute=1).
