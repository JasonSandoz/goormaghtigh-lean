# swarm112 crack52 b7

Command: `timeout 300 python3 -u drafts/crack52.py b7` (subcell b7 only, unedited)

C19 deg17 w6, signs=(1,1,1), coeffs -3..3, |3| present.

```
price c19_deg17_w5=12288640 w6=185902080 w6_eighth=23237760 total=198190720 partition=w5_whole+w6_sign_eighths guarded=0 budget=268s
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_counts_disjoint_exhaustive=1 signflip_bijections=1 known_hits_survive=1 sparse_eq_brute=1 batch_det_vs_exact_norm=1 mutation_norm683=1 elapsed=15.7s
  cell=b7 w=6 signs=(1, 1, 1) tested=23237760 root_survivors=2198 norm_survivors=1 hits=0 rate=356442/s elapsed=80.9s
RESULT crack52 c19_deg17_w5_6_abs3_present=1 executed=['b7'] deferred=[] tested=23237760 root_survivors=2198 norm_survivors=1 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_executed_cells_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=80.9s
```

No hit, so no u+v+coords. C19 span stays 5/6; b7 killed as producer of missing c5+c6=1 generator. delta_paid=0 closes=0, GRH labels whole.

Friction footer: clean single-cell run, 80.9s well under 300s cap (self-tests 15.7s of it); no edits, no git/Lean/GHA; only this note written. Remaining crack52 deferred territory per script header: b4..b6 if not since executed elsewhere.
