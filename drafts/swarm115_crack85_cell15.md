# swarm115 crack85 cell15

Command: `timeout 300 python3 -u drafts/crack85.py 15` (no edit; no git/Lean/GHA)

Cell15 = (c0,c_top)=(-1,1) of C19 deg15 w7 coeffs -3..3, |3| present, exact 36-cell partition.

```
price cell_15_7_abs3=791446656 partition_cells=36 20x23351328+16x20276256 executing cell15=(-1, 1) count=20276256 deferred_cells=35 deferred_count=771170400
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=20.6s
  progress supports=3003/3003 tested=20276256 root_survivors_so_far=2087 elapsed=99.2s rate=204417/s
RESULT crack85 c19_deg15_w7_abs3_present_subcell15_c0_ctop=(-1, 1) cell=791446656 partition=36cells_20x23351328_16x20276256 executed_count=20276256 deferred_cells=35 deferred_count=771170400 tested=20276256 root_survivors=2087 norm_survivors=4 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell15_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=99.6s
```

Kill applies ONLY to cell15 (-1,1) as producer of missing C19 generator (c5+c6=1). Deferred 35 cells / 771,170,400 not killed. No hits, so no u+v+coords. delta_paid=0 closes=0, GRH whole, span unchanged 5/6.

Friction footer: none in execution — script ran unedited to EXIT:0 in 99.6s (<300s cap); its printed friction note refers to the earlier cell7 authoring fix (hardcoded 7776/23351328 asserts generalized). Note written only to this file per brief.
