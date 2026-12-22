# swarm112 crack35 deferred cell (12,7) — C19

Command (light, no git/Lean/GHA, `crack35.py` not edited):

```
timeout 300 python3 -u drafts/crack35.py 19 12 7
```

## RESULT / EXIT

```
price full_box=1007702784 w7=208733184 w8=798969600 cells_ascending=[(7, 7, 263552), (8, 8, 1614080), (8, 7, 1844864), (9, 7, 7379456), (9, 8, 12912640), (10, 7, 22138368), (11, 7, 55345920), (10, 8, 58106880), (12, 7, 121761024), (11, 8, 193689600), (12, 8, 532646400)]
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test known_hits_survive=1 sparse_eq_brute=1 batch_det_vs_exact_norm=1 mutation_norm683=1 elapsed=11.7s
EXIT:124
```

- **No RESULT line: cell (m,w)=(12,7) did NOT complete** within the 300s cap
  (timeout kill, EXIT:124, ~300s wall). No hit (raising or otherwise) was
  printed before the kill, but the scan is incomplete, so this is **not** a
  kill of the (12,7) cell and no u/v/coords exist to report.
- C19 span stays **5/6**, missing functional c5+c6=1 (isoUsed=1,
  kerDimUpper=7, GRH labels whole). delta_paid=0, closes=0.
- Cell size 121,761,024 (monic u deg 12, weight 7, coeffs in -3..3,
  c0!=0, at least one |c_i|=3). The in-file projection (~150–200s at
  0.60–0.81M/s) was not met under current swarm contention; effective
  rate was < ~0.42M/s net of the 11.7s self-tests.
- Still deferred/unsearched: (12,7) [this attempt, incomplete],
  (11,8) 193,689,600, (12,8) 532,646,400, |c|>=4, deg13..g, dense boxes.
  Completing (12,7) needs either a longer cap (Jason decision — caps
  frozen) or a split of the cell (e.g. by support / leading coefficient
  sign) into <=300s sub-cells, which would require editing/wrapping
  crack35.py beyond this brief's scope.

## Friction footer

- Friction: single-cell rerun has no intra-cell progress/checkpoint
  output, so a 300s timeout yields zero partial coverage information
  (unknown fraction scanned) and the work is unrecoverable.
- Smallest fix for next brief: allow a wrapper/split (support-partitioned
  sub-cells with per-sub-cell RESULT lines) or pre-register a progress
  print in crack35.py before dispatching >100M cells under a 300s cap
  during swarm contention; otherwise dispatch such cells only when the
  box is uncontended.
