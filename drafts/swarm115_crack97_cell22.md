# swarm115 crack97 cell22

Command: `timeout 300 python3 -u drafts/crack97.py 22` (no edit, no git/Lean/GHA)

```
price cell_16_7_abs3=1319077760 partition_cells=36 20x38918880+16x33793760 executing cell22=(1, 2) count=33793760 deferred_cells=35 deferred_count=1285284000
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=14.5s
  progress supports=5005/5005 tested=33793760 root_survivors_so_far=3365 elapsed=237.7s rate=142170/s
    ramified_square u=[1, 0, -2, 0, 3, 0, -2, 0, 3, 0, -2, 0, 2, 0, 0, 0, 1] kernel_coords=[0, 0, 0, 0, 0, 0]
    ramified_square u=[1, 0, 2, 0, 3, 0, 2, 0, 3, 0, 2, 0, 2, 0, 0, 0, 1] kernel_coords=[0, 0, 0, 0, 0, 0]
    ramified_square u=[1, 0, 0, 0, -2, 0, 2, 0, 3, 0, -2, 0, -1, 0, 2, 0, 1] kernel_coords=[0, 0, 0, 0, 0, 0]
    ramified_square u=[1, 0, 0, 0, -2, 0, -2, 0, -1, 0, 2, 0, 3, 0, 2, 0, 1] kernel_coords=[0, 0, 0, 0, 0, 0]
    ramified_square u=[1, 0, 0, 0, 2, 0, 2, 0, 3, 0, 2, 0, 3, 0, 2, 0, 1] kernel_coords=[0, 0, 0, 0, 0, 0]
RESULT crack97 c19_deg16_w7_abs3_present_subcell22_c0_ctop=(1, 2) cell=1319077760 partition=36cells_20x38918880_16x33793760 executed_count=33793760 deferred_cells=35 deferred_count=1285284000 tested=33793760 root_survivors=3365 norm_survivors=13 exact_norm_pass=5 hits=0 raising_hits=0 ramified_square=5 ramified_other=0 t19_span=5/6->5/6 kill_subcell22_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=240.6s
```

Interpretation: cell22=(1,2) killed as producer (hits=0, raising_hits=0, 5 ramified_square all kernel_coords zero); t19 span unchanged 5/6; 35 cells / 1,285,284,000 deferred, not killed; delta_paid=0 closes=0.

Friction footer: First foreground exec was interrupted by service restart (no note/process left); reran backgrounded to /tmp log, completed 243s wall. No other friction; script unedited.
