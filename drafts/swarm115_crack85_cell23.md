# swarm115 crack85 cell23

Command: `timeout 300 python3 -u drafts/crack85.py 23` (repo `~/workspace/goormaghtigh-lean`, script not edited, no git/Lean/GHA)

```
price cell_15_7_abs3=791446656 partition_cells=36 20x23351328+16x20276256 executing cell23=(1, 3) count=23351328 deferred_cells=35 deferred_count=768095328
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=17.6s
  progress supports=3003/3003 tested=23351328 root_survivors_so_far=2142 elapsed=89.5s rate=260965/s
RESULT crack85 c19_deg15_w7_abs3_present_subcell23_c0_ctop=(1, 3) cell=791446656 partition=36cells_20x23351328_16x20276256 executed_count=23351328 deferred_cells=35 deferred_count=768095328 tested=23351328 root_survivors=2142 norm_survivors=2 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell23_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=90.5s
```

Interpretation: cell23=(1,3) executed in full (23,351,328 tested), 2,142 root survivors, 2 norm survivors, 0 exact norm pass, 0 hits / 0 raising hits. Subcell23 killed as producer (`kill_subcell23_as_producer=1`); span stays 5/6, delta_paid=0, closes=0, grh=1. Remaining 35 cells (768,095,328) deferred, not killed.

Friction footer: none in execution — script ran unedited to EXIT:0 in 90.5s within the 300s cap; self_test partition_exact/known_hits_survive/sparse_eq_brute all =1. Script's own printed friction note refers to earlier cell7 fixes and deferred cells, not this run.
