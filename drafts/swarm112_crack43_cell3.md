# swarm112 crack43 cell3 (C19)

Command: `timeout 300 python3 -u drafts/crack43.py 3` (cell3 only; script not edited; no git/Lean/GHA)

Cell3 = deg18, weight 7, c0<0, coefficient 17 in support, monic u, lower coeffs {-2,-1,0,1,2}, at least one |c_i|=2.

Self-tests passed: partition_counts=1 sign_halves=1 known_hits_survive=1 sparse_eq_brute=1 batch_det_vs_exact_norm=1 mutation_norm13573979=1 (elapsed 10.5s).

Cell result: tested=35503104 root_survivors=3900 norm_survivors=6 hits=0 rate=260508/s elapsed=146.8s.

No hit, so no u+v+coords to record. C19 span stays 5/6, missing c5+c6=1 not produced by this cell; kill applies only to executed cell3.

```
RESULT crack43 C19_deg15_18_w7_abs2_present=1 dead_deg15_16_crack27=130178048 new_deg17_18=331362304 executed_cells=[3] deferred_cells=[] tested=35503104 root_survivors=3900 norm_survivors=6 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_executed_cells_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=146.8s
```

Friction footer: single-cell dispatch worked cleanly inside timeout<=300 (146.8s at contended 260508/s, incl. 10.5s self-tests); note deferred_cells=[] in RESULT is per-invocation only and does not mean cells 1,2,4,5 are done — briefs/reports must not read it as box completion. Any hit would still be iso-gated (C19 isoUsed=1, kerDimUpper=7) plus saturation/Coleman/delta_class; delta_paid=0 closes=0, GRH labels whole.
