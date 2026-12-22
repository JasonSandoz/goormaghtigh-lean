# swarm115 crack85 cell13

Command: `timeout 300 python3 -u drafts/crack85.py 13` (no git/Lean/GHA; script not edited)

```
price cell_15_7_abs3=791446656 partition_cells=36 20x23351328+16x20276256 executing cell13=(-1, -2) count=20276256 deferred_cells=35 deferred_count=771170400
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=15.5s
  progress supports=500/3003 tested=3376000 root_survivors_so_far=338 elapsed=29.9s rate=112859/s
  progress supports=1000/3003 tested=6752000 root_survivors_so_far=679 elapsed=43.0s rate=156963/s
  progress supports=1500/3003 tested=10128000 root_survivors_so_far=1043 elapsed=51.3s rate=197415/s
  progress supports=2000/3003 tested=13504000 root_survivors_so_far=1392 elapsed=61.2s rate=220644/s
  progress supports=2500/3003 tested=16880000 root_survivors_so_far=1769 elapsed=78.1s rate=216150/s
  progress supports=3000/3003 tested=20256000 root_survivors_so_far=2139 elapsed=93.8s rate=215954/s
  progress supports=3003/3003 tested=20276256 root_survivors_so_far=2145 elapsed=93.8s rate=216086/s
    ramified_other u=[-1, 1, 0, 0, 0, 0, -1, 3, -2, 0, 0, 0, 0, 1, -2, 1]
RAMIFIED_OTHER u=[-1, 1, 0, 0, 0, 0, -1, 3, -2, 0, 0, 0, 0, 1, -2, 1]
RESULT crack85 c19_deg15_w7_abs3_present_subcell13_c0_ctop=(-1, -2) cell=791446656 partition=36cells_20x23351328_16x20276256 executed_count=20276256 deferred_cells=35 deferred_count=771170400 tested=20276256 root_survivors=2145 norm_survivors=3 exact_norm_pass=1 hits=0 raising_hits=0 ramified_square=0 ramified_other=1 t19_span=5/6->5/6 kill_subcell13_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=95.1s
```

Interpretation: cell13 `(-1,-2)` executed fully (20,276,256 tested), 0 hits / 0 raising hits, span unchanged 5/6->5/6, `kill_subcell13_as_producer=1`, `delta_paid=0 closes=0 grh=1`. One ramified_other survivor noted above; 35 cells / 771,170,400 deferred.

Friction footer: Script's embedded friction footer refers to cell7 (copied crack75; hardcoded asserts fixed) — stale for this run; cell13 only executed, other 35 cells deferred/rerunnable by index, not killed. Raising hit still iso-gated (isoUsed=1)+saturation/Coleman/delta_class. No other friction; completed in 95.1s under 300s cap.
