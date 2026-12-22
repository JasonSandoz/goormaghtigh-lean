# swarm113 crack81 cell1 — EXECUTE light

Command (no git/Lean/GHA, script unedited):
`timeout 300 python3 -u drafts/crack81.py 1`

Scope: C19 deg16 w7 coeffs -3..3, |3| present, exact (c0,c_top)
partition (36 cells); executed ONLY cell1 (c0,c_top)=(-3,-2).

Output:
```
price cell_16_7_abs3=1319077760 partition_cells=36 20x38918880+16x33793760 executing cell1=(-3, -2) count=38918880 deferred_cells=35 deferred_count=1280158880
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=8.2s
  progress supports=5005/5005 tested=38918880 root_survivors_so_far=3547 elapsed=170.6s rate=228118/s
RESULT crack81 c19_deg16_w7_abs3_present_subcell1_c0_ctop=(-3, -2) cell=1319077760 partition=36cells_20x38918880_16x33793760 executed_count=38918880 deferred_cells=35 deferred_count=1280158880 tested=38918880 root_survivors=3547 norm_survivors=7 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell1_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=171.8s
```

Verdict: no hits / no raising hits; kills ONLY subcell1
(c0,c_top)=(-3,-2) of C19 (16,7) |3|-present as producer of the
missing generator (c5+c6=1). Span stays 5/6, delta_paid=0,
closes=0, GRH whole (isoUsed=1). Other 35 cells
(1,280,158,880) deferred/rerunnable by index, not killed by
this run.

Friction footer: rate ~228k/s under parallel load (below the
0.28-0.35M/s priced in crack81.py header), 171.8s still inside
timeout<=300; no other friction. Script unedited; only this
note written.
