# swarm113 crack75 cell5

Command: `timeout 300 python3 -u drafts/crack75.py 5` (repo `~/workspace/goormaghtigh-lean`; no git/Lean/GHA; script unedited)

Cell: C19 deg15 w7, coeffs -3..3, |3| present, exact (c0,c_top) partition cell5 = (-3,3).

```
price cell_15_7_abs3=791446656 partition_cells=36 20x23351328+16x20276256 executing cell5=(-3, 3) count=23351328 deferred_cells=35 deferred_count=768095328
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=27.5s
progress supports=3003/3003 tested=23351328 root_survivors_so_far=1766 elapsed=128.9s rate=181176/s
RESULT crack75 c19_deg15_w7_abs3_present_subcell5_c0_ctop=(-3, 3) cell=791446656 partition=36cells_20x23351328_16x20276256 executed_count=23351328 deferred_cells=35 deferred_count=768095328 tested=23351328 root_survivors=1766 norm_survivors=0 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell5_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=129.4s
```

Interpretation: subcell5 (-3,3) killed as producer of the missing C19 generator (span stays 5/6, gap c5+c6). No hits, hence no u+v+coords. Deferred 35 cells / 768,095,328 not killed by this run. delta_paid=0, closes=0, GRH whole.

Friction footer: clean run, EXIT:0 in 129.4s under 300s cap; self-tests (partition exactness, known hits survive, sparse=brute) took 27.5s of that. Script's embedded friction footer still narrates the original cell0 execution — ignore that wording for this lane; cell index argument correctly selected cell5=(-3,3) as shown in price/RESULT lines. No friction otherwise; no files edited except this note.
