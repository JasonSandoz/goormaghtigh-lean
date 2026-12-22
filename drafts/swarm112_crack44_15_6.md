# swarm112 crack44 deferred cell (15,6) — C19 gap 5/6

Command: `timeout 300 python3 -u drafts/crack44.py 15 6`
(no git/Lean/GHA; crack44.py not edited)

Deferred cell from prior crack44 run: C19, monic Mumford u deg m=15,
weight w=6, lower coeffs in {-3,-2,-1,0,1,2,3}, c0!=0, at least
one |c_i|=3. Missing functional c5+c6=1 (indices 4,5), isoUsed=1,
kerDimUpper=7, GRH labels whole.

Output:
```
price c19_deg13_16_w5=24145152 w6=301495040 total=325640192 cells_smallest_first_guarded_budget=260s
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test known_hits_survive=1 sparse_eq_brute=1 batch_det_vs_exact_norm=1 mutation_norm683=1 elapsed=16.5s
  t=19 m=15 w=6 tested=85205120 root_survivors=8377 norm_survivors=9 hits=0 rate=351652/s elapsed=258.8s
RESULT crack44 c19_deg13_16_w5_6_abs3_present=1 executed=[(15, 6)] deferred=[] tested=85205120 root_survivors=8377 norm_survivors=9 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_executed_cells_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=258.8s
```

No hit at all, so no u+v+coords to record. C19 span stays 5/6,
c5+c6=1 still missing; cell (15,6) killed as producer of the
missing generator (pre-registered kill criterion, this cell only).
Remaining deferred crack44 cell: (16,6) only.
delta_paid=0 closes=0, GRH labels whole.

Friction footer: cell took 258.8s at 351,652/s (well below prior
~604k/s contended rate; self-tests alone 16.5s) — close to the
300s cap despite single-cell rerun; (16,6) at 127,807,680 tested
projects ~364s at this rate, over a 300s cap, so it needs a
faster/contended-free window or a split, not a plain rerun.
No other friction; disjointness and guards as in crack44.py.
