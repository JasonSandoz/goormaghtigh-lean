# swarm115 crack85 cell14

Command: `timeout 300 python3 -u drafts/crack85.py 14` in `~/workspace/goormaghtigh-lean` (no git/Lean/GHA, no edits to script).

```
price cell_15_7_abs3=791446656 partition_cells=36 20x23351328+16x20276256 executing cell14=(-1, -1) count=20276256 deferred_cells=35 deferred_count=771170400
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=19.7s
  progress supports=3003/3003 tested=20276256 root_survivors_so_far=2204 elapsed=103.5s rate=195904/s
RESULT crack85 c19_deg15_w7_abs3_present_subcell14_c0_ctop=(-1, -1) cell=791446656 partition=36cells_20x23351328_16x20276256 executed_count=20276256 deferred_cells=35 deferred_count=771170400 tested=20276256 root_survivors=2204 norm_survivors=2 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell14_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=103.8s
```

Interpretation: cell14 `(-1,-1)` fully tested (20,276,256), 0 hits / 0 raising hits; killed as producer only. Other 35 cells (771,170,400) deferred, not killed. Span unchanged 5/6, delta_paid=0, closes=0.

Friction footer: none in execution; script's own footer notes copied crack75 with hardcoded asserts fixed, cell7-only prior execution, and raising hit still iso-gated (isoUsed=1)+saturation/Coleman/delta_class. No friction encountered running cell14; completed in 103.8s within 300s cap.
