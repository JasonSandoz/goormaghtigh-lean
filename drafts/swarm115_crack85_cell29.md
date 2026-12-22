# crack85 cell 29

Command: `timeout 300 python3 -u drafts/crack85.py 29` (no edits; no git/Lean/GHA)

```
price cell_15_7_abs3=791446656 partition_cells=36 20x23351328+16x20276256 executing cell29=(2, 3) count=23351328 deferred_cells=35 deferred_count=768095328
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=14.4s
RESULT crack85 c19_deg15_w7_abs3_present_subcell29_c0_ctop=(2, 3) cell=791446656 partition=36cells_20x23351328_16x20276256 executed_count=23351328 deferred_cells=35 deferred_count=768095328 tested=23351328 root_survivors=2223 norm_survivors=3 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell29_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=127.8s
```

Verdict: cell29 (2,3) killed as producer: 23,351,328 tested, 2,223 root survivors, 3 norm survivors, 0 exact-norm pass / hits / raising hits. t19 span unchanged 5/6, delta_paid=0, closes=0, grh=1. 35 cells / 768,095,328 candidates deferred.

Friction footer: none new; script ran unedited to completion within timeout (127.8s of 300s). Backgrounded after ~129s by harness but completed EXIT:0. Script's own footer notes its crack75-copy fixes and that a raising hit would still be iso-gated (isoUsed=1) + saturation/Coleman/delta_class.
