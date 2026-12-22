# swarm112 crack52 b4 — C19 deg17 w6 sign-eighth b4

Command (light, no git/Lean/GHA, script unedited):
`timeout 300 python3 -u drafts/crack52.py b4`

Cell: b4 = w=6, signs (-1,-1,+1) for first three assignment coeffs
(a0=c0, a1/a2 at two smallest support positions >0), monic u deg17,
lower coeffs -3..3, c0!=0, at least one |c_i|=3. One exact eighth
of (17,6): 23,237,760. Previously deferred in crack52 main run
(w5+b0..b3 executed, b4..b7 deferred); this executes b4 alone,
unguarded. Remaining deferred after this: b5,b6,b7.

Output:
```
price c19_deg17_w5=12288640 w6=185902080 w6_eighth=23237760 total=198190720 partition=w5_whole+w6_sign_eighths guarded=0 budget=268s
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_counts_disjoint_exhaustive=1 signflip_bijections=1 known_hits_survive=1 sparse_eq_brute=1 batch_det_vs_exact_norm=1 mutation_norm683=1 elapsed=6.4s
  cell=b4 w=6 signs=(-1, -1, 1) tested=23237760 root_survivors=2122 norm_survivors=5 hits=0 rate=326774/s elapsed=77.5s
RESULT crack52 c19_deg17_w5_6_abs3_present=1 executed=['b4'] deferred=[] tested=23237760 root_survivors=2122 norm_survivors=5 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_executed_cells_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=77.5s
```

Interpretation: NO HIT AT ALL in b4 (hits=0, raising=0,
exact_norm_pass=0, ramified 0/0); no u+v+coords to report.
C19 span stays 5/6, missing c5+c6=1 still missing. Kill criterion
met for b4 exactly: b4 killed as producer of missing C19
generator. Combined crack52 executed now w5+b0..b4; b5..b7
(69,713,280) remain open. delta_paid=0 closes=0, GRH labels whole.
A raising hit would still owe iso discharge (isoUsed=1),
independence, saturation, Coleman, delta_class.

Friction footer: b4 alone 77.5s at 326,774/s (contention lower
than feared; ~6.4s self-tests/base included in elapsed before
search progress). No friction beyond deferred-cell bookkeeping:
single-cell argv `b4` worked unguarded as documented, RESULT
deferred=[] refers to this invocation only — b5..b7 from main
run remain unexecuted and must not be read as done. Script
unedited; only this note written; no git/Lean/GHA.
