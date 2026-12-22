# swarm112 crack43 cell2

Command (cell2 only, script unedited, no git/Lean/GHA):
`timeout 300 python3 -u drafts/crack43.py 2`

Cell2 = C19 deg18, weight 7, coeff-2 present (`|c_i|=2` for at least one lower coeff), `c0>0`, position 17 in support; 35,503,104 candidates.

Self-tests passed: partition_counts, sign_halves, known_hits_survive, sparse_eq_brute, batch_det_vs_exact_norm, mutation_norm13573979 (elapsed 18.0s).

Cell result: tested=35503104, root_survivors=4321, norm_survivors=9, exact_norm_pass=6 (ramified_square=4, ramified_other=2), hits=0, raising_hits=0, rate=242649/s, elapsed=164.3s. No hit, so no u+v+coords to record. C19 span stays 5/6; missing c5+c6=1 not produced by this cell. Kill applies only to executed cell2; other cells (1,3,4,5, and cell0 already done separately) are not settled by this run. delta_paid=0, closes=0, GRH labels whole, isoUsed=1.

```
RESULT crack43 C19_deg15_18_w7_abs2_present=1 dead_deg15_16_crack27=130178048 new_deg17_18=331362304 executed_cells=[2] deferred_cells=[] tested=35503104 root_survivors=4321 norm_survivors=9 exact_norm_pass=6 hits=0 raising_hits=0 ramified_square=4 ramified_other=2 t19_span=5/6->5/6 kill_executed_cells_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=164.3s
```

Friction footer: one-cell-per-lane dispatch worked (164.3s inside 300s cap despite 18.0s self-tests and contended 242,649/s rate); exact_norm_pass=6 all ramified-classified with gap asserted 0, none a hit. Remaining crack43 cells still need their own lanes; any future hit remains iso-gated (C19 isoUsed=1, kerDimUpper=7) plus saturation/Coleman/delta_class.
