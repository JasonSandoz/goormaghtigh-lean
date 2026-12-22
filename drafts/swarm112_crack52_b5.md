# swarm112 crack52 b5 — C19 deg17 w6 sign-eighth b5

Command (light only; no git/Lean/GHA, script unedited):
`timeout 300 python3 -u drafts/crack52.py b5`

Cell: C19, monic u deg 17, weight w=6, lower coeffs in {-3..3},
at least one |c_i|=3, sign triple (a0,a1,a2)=(+,-,+) i.e. signs=(1,-1,1).
Base asserted: kerDim=6, base_span=5/6, gap=c5plusc6, isoUsed=1,
kerDimUpper=7.
Self-tests passed: partition_counts_disjoint_exhaustive=1,
signflip_bijections=1, known_hits_survive=1, sparse_eq_brute=1,
batch_det_vs_exact_norm=1, mutation_norm683=1 (elapsed 13.5s).

No hit, so no u+v+coords to report; no ramified passers.

```
cell=b5 w=6 signs=(1, -1, 1) tested=23237760 root_survivors=2404 norm_survivors=3 hits=0 rate=328221/s elapsed=84.3s
RESULT crack52 c19_deg17_w5_6_abs3_present=1 executed=['b5'] deferred=[] tested=23237760 root_survivors=2404 norm_survivors=3 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_executed_cells_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=84.3s
```

Interpretation: kill criterion met for b5 only — this eighth is killed
as producer of the missing C19 generator (c5+c6=1). C19 span stays 5/6.
delta_paid=0 closes=0, GRH labels whole. Other deferred eighths
(b4, b6, b7 per the original crack52 run; b5 now executed) remain
open territory unless separately run.

Friction footer: none material — single-cell unguarded rerun finished
in 84.3s, well under the 300s cap (rate 328,221/s; self-tests 13.5s of
that). Script imported crack44 machinery unedited; only this note
written. A raising hit would still have been iso-gated (C19 isoUsed=1)
plus saturation/Coleman/delta_class.
