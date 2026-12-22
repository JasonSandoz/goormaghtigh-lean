# crack85 cell34

Command: `timeout 300 python3 -u drafts/crack85.py 34` (no edit, no git/Lean/GHA)

```
price cell_15_7_abs3=791446656 partition_cells=36 20x23351328+16x20276256 executing cell34=(3, 2) count=23351328 deferred_cells=35 deferred_count=768095328
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=15.8s
RESULT crack85 c19_deg15_w7_abs3_present_subcell34_c0_ctop=(3, 2) cell=791446656 partition=36cells_20x23351328_16x20276256 executed_count=23351328 deferred_cells=35 deferred_count=768095328 tested=23351328 root_survivors=2188 norm_survivors=2 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell34_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=110.4s
```

Interpretation: subcell34 (3,2) killed as producer; no hits/raising hits; span unchanged 5/6; 35 cells deferred.

Friction footer: script's own footer refers to cell7/hardcoded asserts from its origin copy; this run was cell34 only, clean EXIT:0 in 110.4s, no friction encountered. No git/Lean/GHA.
