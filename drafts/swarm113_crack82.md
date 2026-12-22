# swarm113 crack82 — C19 deg21 w6 |2| c0{+1,+2}

Executed `timeout 300 python3 -u drafts/crack82.py` (no edit, no git/Lean/GHA).

```
price cell_deg21_w6=62512128 partition={-2: 15876096, -1: 15379968, 1: 15379968, 2: 15876096} executed_c0=(1, 2) executed=31256064 prior_c0=(-2,-1)_done_crack76=31256064 deferred=0 r3_w6_deg22_28_unsearched=1300223232
t=19 kerDim=6 base_span=5/6 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]] isoUsed=1 kerDimUpper=7
self_test partition_exact=1 sparse_filtered_eq_dense=1 root_vs_brute_deg21=1 known_hits_survive=1 batch_det_vs_exact_norm_deg21=1 mutation683=1 elapsed=22.1s
  m=21 w=6 c0=(1, 2) tested=31256064 root_survivors=3819 norm_survivors=2 elapsed=286.0s
RESULT crack82 c19_r3_deg21_w6_abs2_present_subcells_c0_in_p1_p2=1 cell=62512128 executed=31256064 prior_c0_in_m2_m1_done_crack76=31256064 deferred=0 deg21_cell_complete=1 tested=31256064 root_survivors=3819 norm_survivors=2 exact_norm_pass=0 hits=0 c5plusc6eq1_hits=0 ramified_square=0 ramified_other=0 ramified_odd_raising=0 exact_no_v=0 base_span=5/6 combined_span=5/6 kill_subcells_as_producer=1 kill_deg21_w6_cell_as_producer=1 r3_w6_deg22_28_unsearched=1300223232 isoUsed=1 kerDimUpper=7 certify=0 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=286.0s
```

No hit, so no u+v+coords. Jointly with crack76 (c0<0 half), deg21 w6 |2| cell complete as producer kill; span remains 5/6, closes=0.

Friction footer: deg21 w6 cell 62,512,128 split exactly by c0 into 15,876,096/15,379,968/15,379,968/15,876,096; crack76 killed c0<0 half 31,256,064 NO HIT, this lane executes c0>0 half 31,256,064 completing the cell search, so a whole-cell producer kill is claimed only jointly with crack76. Reuses crack76 filtered sparse screen with C0_EXEC=(1,2) and re-runs partition/sparse==dense/root-vs-brute/known-hit/batch-det/mutation self-tests at deg21. Empty kills deg21 w6 |2| cell as producer only; deg22..28 w6 (1,300,223,232), w>=7, |c|>=3, non-monic remain. Even a raising hit owes iso discharge (isoUsed=1), Mumford reduction, saturation/Coleman/delta_class before quotable. Runtime 286s close to 300s cap — future deg22+ cells need splitting, not cap raise without approval.
