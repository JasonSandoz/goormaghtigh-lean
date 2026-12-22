# swarm115 crack85 cell17

Command: `timeout 300 python3 -u drafts/crack85.py 17` (no edit, no git/Lean/GHA)
Duration: 132.9s wall (script elapsed=125.8s)

```
price cell_15_7_abs3=791446656 partition_cells=36 20x23351328+16x20276256 executing cell17=(-1, 3) count=23351328 deferred_cells=35 deferred_count=768095328
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=15.5s
progress supports=3003/3003 tested=23351328 root_survivors_so_far=2066 elapsed=124.9s rate=186996/s
RESULT crack85 c19_deg15_w7_abs3_present_subcell17_c0_ctop=(-1, 3) cell=791446656 partition=36cells_20x23351328_16x20276256 executed_count=23351328 deferred_cells=35 deferred_count=768095328 tested=23351328 root_survivors=2066 norm_survivors=3 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell17_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=125.8s
EXIT:0
```

Verdict: cell17 `(-1,3)` killed as producer (hits=0, raising_hits=0, exact_norm_pass=0 despite norm_survivors=3); t19/C19 span stays 5/6, delta_paid=0, closes=0. 35 cells / 768,095,328 candidates deferred.

Friction footer: exec backgrounded after ~126s despite yield_ms request (cap 120s), result delivered asynchronously; no other friction. Script's own footer: copied crack75; hardcoded 7776 assert fixed to executed//len(SUPPORTS), seen==23351328 relaxed to seen==executed; raising hit still iso-gated (isoUsed=1)+saturation/Coleman/delta_class.
