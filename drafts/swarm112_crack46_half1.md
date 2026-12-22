# swarm112 crack46 half1 — C19 cell (12,7) second half

Executed 2026-12-21 (light only, no git/Lean/GHA, no edits to
`drafts/crack46.py`):

```
timeout 300 python3 -u drafts/crack46.py 1
```

## Result

NO HIT AT ALL in half1. Combined with the previously executed
half0 (EXIT:0, hits=0), the whole C19 cell (12,7) —
121,761,024 monic deg-12 weight-7 u, lower coeffs in -3..3,
c_0 != 0, at least one |c_i| = 3 — is now exhausted with no
hit, hence no producer of the missing C19 generator
(c5+c6=1) in this cell. C19 span stays 5/6.

- Half1: support indices 231..461, first support (1,5,6,7,8,9),
  last support (6,7,8,9,10,11), half_count=60,880,512.
- tested=60,880,512, root_survivors=5,977, norm_survivors=7,
  exact_norm_pass=0, hits=0, raising_hits=0,
  ramified_square=0, ramified_other=0.
- No u/v/coords to report (hits=0).
- Self-tests passed: partition_exact=1,
  filtered_eq_crack33_support0=1, known_hits_survive=1,
  mutation_norm683=1.
- Still open as producers: (11,8), (12,8), |c|>=4, deg13..g,
  dense boxes. iso discharge (isoUsed=1), saturation, Coleman
  true-annihilator, delta_class still owed.
  delta_paid=0 closes=0, GRH labels whole.

```
RESULT crack46 c19_cell12_7_half1 partition=lexicographic_supports half1_support_indices=231..461 first_support=(1, 5, 6, 7, 8, 9) last_support=(6, 7, 8, 9, 10, 11) half_count=60880512 other_half_count=60880512 sum=121761024 cell_count=121761024 tested=60880512 root_survivors=5977 norm_survivors=7 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_executed_half_as_producer=1 other_half_owed=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=178.7s
```

Note: the script's printed `other_half_owed=1` / friction line
is generic per-half wording; half0 was already executed
separately with EXIT:0 and hits=0 (recorded in the crack46.py
docstring), so after this run neither half is owed and the
full (12,7) cell kill is complete.

Friction footer: none new in execution — half1 completed in
178.7s under the 300s cap at ~0.38M/s with progress prints
every 25 supports; the support pre-split worked as designed.
Minor friction: the script's RESULT/friction text hard-codes
"other half owed" wording that is stale once both halves have
run, so the integrator must combine half0+half1 records
manually; rule: per-half scripts should print the complementary
half's status as "check record" rather than asserting it owed.
