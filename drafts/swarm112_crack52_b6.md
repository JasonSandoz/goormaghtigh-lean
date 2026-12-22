# swarm112 crack52 b6 — C19 deg17 w6 sign-eighth b6

Command (light, no git/Lean/GHA, script unedited):
`timeout 300 python3 -u drafts/crack52.py b6`

Subcell b6 only: C19, monic u deg 17, weight 6, lower coeffs in
{-3,-2,-1,0,1,2,3}, c_0 != 0, at least one |c_i|=3, sign triple
(a0,a1,a2)=(-1,+1,+1) for first three assignment coefficients.
This was a deferred eighth from the original crack52 run
(executed w5+b0..b3, deferred b4..b7).

Output (verbatim key lines):

```
price c19_deg17_w5=12288640 w6=185902080 w6_eighth=23237760 total=198190720 partition=w5_whole+w6_sign_eighths guarded=0 budget=268s
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_counts_disjoint_exhaustive=1 signflip_bijections=1 known_hits_survive=1 sparse_eq_brute=1 batch_det_vs_exact_norm=1 mutation_norm683=1 elapsed=6.7s
  cell=b6 w=6 signs=(-1, 1, 1) tested=23237760 root_survivors=2462 norm_survivors=3 hits=0 rate=450324/s elapsed=58.3s
RESULT crack52 c19_deg17_w5_6_abs3_present=1 executed=['b6'] deferred=[] tested=23237760 root_survivors=2462 norm_survivors=3 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_executed_cells_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=58.3s
```

No hit: hits=0, raising_hits=0, exact_norm_pass=0,
ramified_square=0, ramified_other=0 — so no u+v+coords to report.
C19 span stays 5/6, missing functional c5+c6=1 still missing.
Kill criterion met for subcell b6 only as producer of the missing
C19 generator; other deferred eighths (b4,b5,b7, unless since run
elsewhere) remain outside this note. delta_paid=0 closes=0, GRH
labels whole; any raising hit would still owe iso discharge
(isoUsed=1), independence, saturation, Coleman, delta_class.

Friction footer: clean single-cell rerun, 58.3s at 450,324/s
well under the 300s cap, unguarded as designed for `b<i>` argv;
self-tests (partition disjoint/exhaustive, sign-flip bijections,
known hits survive, sparse=brute, batch det vs exact norm,
mutation norm683) all passed before search. No edits to
drafts/crack52.py; only this note written. No git/Lean/GHA.
