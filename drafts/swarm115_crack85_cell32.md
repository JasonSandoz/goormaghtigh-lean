# swarm115 crack85 cell32

Command: `timeout 300 python3 -u drafts/crack85.py 32` (no edit to script; no git/Lean/GHA)

```
price cell_15_7_abs3=791446656 partition_cells=36 20x23351328+16x20276256 executing cell32=(3, -1) count=23351328 deferred_cells=35 deferred_count=768095328
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=25.3s
  progress supports=3003/3003 tested=23351328 root_survivors_so_far=2094 elapsed=126.7s rate=184295/s
RESULT crack85 c19_deg15_w7_abs3_present_subcell32_c0_ctop=(3, -1) cell=791446656 partition=36cells_20x23351328_16x20276256 executed_count=23351328 deferred_cells=35 deferred_count=768095328 tested=23351328 root_survivors=2094 norm_survivors=0 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell32_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=127.1s
EXIT:0
```

Verdict: cell32=(3,-1) killed as producer: 23,351,328 tested, 2,094 root survivors, 0 norm/exact/hits/raising. t19 span unchanged 5/6, delta_paid=0, closes=0, grh=1. Remaining 35 cells / 768,095,328 deferred, not killed.

Friction footer: script self-test + sparse scan took 127.1s of 300s budget (25.3s self-test); backgrounded after ~128s in harness but completed EXIT:0. No friction editing (execute-only). Note: script's printed friction footer refers to cell7 history, not this cell32 run — do not quote it as cell32-specific.
