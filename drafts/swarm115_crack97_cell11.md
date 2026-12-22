# swarm115 crack97 cell11

Command: `timeout 300 python3 -u drafts/crack97.py 11` (repo `~/workspace/goormaghtigh-lean`, no git/Lean/GHA, script not edited)

```
price cell_16_7_abs3=1319077760 partition_cells=36 20x38918880+16x33793760 executing cell11=(-2, 3) count=38918880 deferred_cells=35 deferred_count=1280158880
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=16.4s
RESULT crack97 c19_deg16_w7_abs3_present_subcell11_c0_ctop=(-2, 3) cell=1319077760 partition=36cells_20x38918880_16x33793760 executed_count=38918880 deferred_cells=35 deferred_count=1280158880 tested=38918880 root_survivors=3356 norm_survivors=4 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell11_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=138.5s
```

Interpretation: cell11 `(c0,c_top)=(-2,3)` fully executed: 38,918,880 tested, 3,356 root survivors, 4 norm survivors, 0 exact-norm passes / hits / raising hits. Subcell11 killed as producer (`kill_subcell11_as_producer=1`); t19 span unchanged 5/6, `delta_paid=0`, `closes=0`, `grh=1`. Remaining 35 cells deferred (1,280,158,880).

Friction footer: Script's own footer notes crack75 template adapted M=16, same (c0,c_top) 36-cell partition; other 35 cells named deferred/rerunnable by index, not killed; raising hit would still be iso-gated (isoUsed=1)+saturation/Coleman/delta_class. Execution friction: run took 138.5s and backgrounded after ~125s in this harness; completed EXIT:0 within 300s cap. No script edits, no git/Lean/GHA.
