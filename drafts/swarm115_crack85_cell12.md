# swarm115 crack85 cell12

Command: `timeout 300 python3 -u drafts/crack85.py 12` (no edit, no git/Lean/GHA)

```
price cell_15_7_abs3=791446656 partition_cells=36 20x23351328+16x20276256 executing cell12=(-1, -3) count=23351328 deferred_cells=35 deferred_count=768095328
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=16.6s
  progress supports=3003/3003 tested=23351328 root_survivors_so_far=2361 elapsed=98.8s rate=236327/s
RESULT crack85 c19_deg15_w7_abs3_present_subcell12_c0_ctop=(-1, -3) cell=791446656 partition=36cells_20x23351328_16x20276256 executed_count=23351328 deferred_cells=35 deferred_count=768095328 tested=23351328 root_survivors=2361 norm_survivors=2 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell12_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=99.2s
```

Interpretation: subcell12 (-1,-3) killed as producer (0 hits / 0 raising hits); t19 span unchanged 5/6; delta_paid=0, closes=0, GRH-conditional. 35 cells / 768,095,328 candidates deferred.

Friction footer: script's own footer refers to cell7 fix history (hardcoded 7776 assert fixed, seen assert relaxed); for this run no friction — clean self-tests (partition_exact=1, known_hits_survive=1, sparse_eq_brute=1), finished 99.2s < 300s cap. Raising hit would still be iso-gated (isoUsed=1) + saturation/Coleman/delta_class.
