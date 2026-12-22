# swarm113 crack75 cell3

Command: `timeout 300 python3 -u drafts/crack75.py 3` (repo `~/workspace/goormaghtigh-lean`; no git/Lean/GHA; script not edited)

```
price cell_15_7_abs3=791446656 partition_cells=36 20x23351328+16x20276256 executing cell3=(-3, 1) count=23351328 deferred_cells=35 deferred_count=768095328
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=15.9s
  progress supports=500/3003 tested=3888000 root_survivors_so_far=342 elapsed=50.8s rate=76516/s
  progress supports=1000/3003 tested=7776000 root_survivors_so_far=692 elapsed=84.7s rate=91833/s
  progress supports=1500/3003 tested=11664000 root_survivors_so_far=1001 elapsed=100.0s rate=116641/s
  progress supports=2000/3003 tested=15552000 root_survivors_so_far=1347 elapsed=120.6s rate=128963/s
  progress supports=2500/3003 tested=19440000 root_survivors_so_far=1675 elapsed=130.9s rate=148535/s
  progress supports=3000/3003 tested=23328000 root_survivors_so_far=1972 elapsed=155.5s rate=150031/s
  progress supports=3003/3003 tested=23351328 root_survivors_so_far=1974 elapsed=155.6s rate=150076/s
RESULT crack75 c19_deg15_w7_abs3_present_subcell3_c0_ctop=(-3, 1) cell=791446656 partition=36cells_20x23351328_16x20276256 executed_count=23351328 deferred_cells=35 deferred_count=768095328 tested=23351328 root_survivors=1974 norm_survivors=2 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell3_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=156.3s
```

Shell EXIT:0. Cell3 `(-3,1)` killed as producer: tested=23351328, root_survivors=1974, norm_survivors=2, exact_norm_pass=0, hits=0, raising_hits=0; t19 span unchanged 5/6->5/6, delta_paid=0, closes=0, grh=1. Remaining deferred: 35 cells / 768095328.

Friction footer: crack71 template adapted M=15 with (c0,c_top) 36-cell partition (c0-only pieces 127-140M too big for cap); filtered rows 6^5=7,776 since both endpoints supply |3| -- asserted vs assignment matrix for all 36 cells; cell0 (-3,-3) executed, other 35 cells (768,095,328) named deferred/rerunnable by index, not killed. Raising hit still iso-gated (isoUsed=1)+saturation/Coleman/delta_class.
