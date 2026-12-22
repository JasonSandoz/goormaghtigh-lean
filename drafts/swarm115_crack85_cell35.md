# swarm115 crack85 cell35

Command: `timeout 300 python3 -u drafts/crack85.py 35` (no edit; no git/Lean/GHA)

```
price cell_15_7_abs3=791446656 partition_cells=36 20x23351328+16x20276256 executing cell35=(3, 3) count=23351328 deferred_cells=35 deferred_count=768095328
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=16.0s
  progress supports=3003/3003 tested=23351328 root_survivors_so_far=2075 elapsed=129.0s rate=180995/s
RESULT crack85 c19_deg15_w7_abs3_present_subcell35_c0_ctop=(3, 3) cell=791446656 partition=36cells_20x23351328_16x20276256 executed_count=23351328 deferred_cells=35 deferred_count=768095328 tested=23351328 root_survivors=2075 norm_survivors=0 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell35_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=129.4s
```

Interpretation: subcell35 (c0,ctop)=(3,3) fully tested (23,351,328), 2,075 root survivors, 0 norm/exact/hits/raising; killed as producer only. Span stays 5/6, delta_paid=0, closes=0, grh=1. Other 35 cells deferred (768,095,328).

Friction footer: exec backgrounded after ~127s despite yield request; completion arrived via runtime notification, no poll/rerun needed. Script's own friction note refers to cell7 history, not this run.
