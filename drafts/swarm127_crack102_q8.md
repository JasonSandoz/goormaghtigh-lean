# swarm127 crack102-Q8

Command: `timeout 300 python3 -u drafts/crack102.py 2 1`
Log: `drafts/crack102_cell2_half1.log`

## Result

```
price box_17_7_abs3=2110524416 partition_cells=36 20x62270208+16x54070016 executing cell2=(-3, -1) piece=half1 supports=4004 per_support=7776 count=31135104 deferred_count=2079389312
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=8.8s
RESULT crack102 c19_deg17_w7_abs3 cell=2 piece=half1 c0=-3 c_top=-1 tested=31135104 hits=0 raising_hits=0 root_survivors=2774 norm_survivors=3 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2079389312 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=93.6s
```

- tested=31135104 (matches expected 31135104)
- hits=0, raising_hits=0
- root_survivors=2774, norm_survivors=3, exact_norm_pass=0
- kill=1 for this cell/piece; t19_span unchanged 5/6->5/6, closes=0, delta_paid=0
- Process EXIT:0

## Friction footer
- Friction: none. Script self-test passed (partition_exact=1 known_hits_survive=1 sparse_eq_brute=1), completed in 93.6s well under 300s timeout, no retries needed.
- Smallest fixing rule: none needed; keep cell/piece partitioning as-is.
