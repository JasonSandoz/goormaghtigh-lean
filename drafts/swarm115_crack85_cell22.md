# swarm115 crack85 cell22

Command: `timeout 300 python3 -u drafts/crack85.py 22` (no edit; no git/Lean/GHA)
EXIT:0 elapsed=102.1s (wall 105.7s)

```
price cell_15_7_abs3=791446656 partition_cells=36 20x23351328+16x20276256 executing cell22=(1, 2) count=20276256 deferred_cells=35 deferred_count=771170400
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=21.9s
RESULT crack85 c19_deg15_w7_abs3_present_subcell22_c0_ctop=(1, 2) cell=791446656 partition=36cells_20x23351328_16x20276256 executed_count=20276256 deferred_cells=35 deferred_count=771170400 tested=20276256 root_survivors=2048 norm_survivors=4 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell22_as_producer=1 delta_paid=0 closes=0 grh=1
```

Verdict: cell22=(1,2) killed as producer (hits=0, raising_hits=0); t19 span stays 5/6; 35 cells / 771,170,400 deferred; delta_paid=0 closes=0 grh=1. No progress toward closing H2 from this cell.

Friction footer: script's own footer (copied crack75; hardcoded asserts fixed for non-|endpoint|=3 cells) printed verbatim in run output; this run had no friction — completed within cap, self_test all 1. Only this note written.
