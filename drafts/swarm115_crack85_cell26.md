# swarm115 crack85 cell26

Command: `timeout 300 python3 -u drafts/crack85.py 26` (no edit; no git/Lean/GHA)

```
price cell_15_7_abs3=791446656 partition_cells=36 20x23351328+16x20276256 executing cell26=(2, -1) count=20276256 deferred_cells=35 deferred_count=771170400
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=21.4s
  progress supports=500/3003 tested=3376000 root_survivors_so_far=359 elapsed=39.3s rate=85948/s
  progress supports=1000/3003 tested=6752000 root_survivors_so_far=685 elapsed=63.7s rate=105999/s
  progress supports=1500/3003 tested=10128000 root_survivors_so_far=1016 elapsed=86.2s rate=117518/s
  progress supports=2000/3003 tested=13504000 root_survivors_so_far=1332 elapsed=108.4s rate=124592/s
  progress supports=2500/3003 tested=16880000 root_survivors_so_far=1678 elapsed=132.7s rate=127215/s
  progress supports=3000/3003 tested=20256000 root_survivors_so_far=1980 elapsed=150.4s rate=134690/s
  progress supports=3003/3003 tested=20276256 root_survivors_so_far=1982 elapsed=150.6s rate=134658/s
RESULT crack85 c19_deg15_w7_abs3_present_subcell26_c0_ctop=(2, -1) cell=791446656 partition=36cells_20x23351328_16x20276256 executed_count=20276256 deferred_cells=35 deferred_count=771170400 tested=20276256 root_survivors=1982 norm_survivors=3 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell26_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=151.8s
```

Verdict: cell26 (2,-1) killed as producer: tested=20276256, root_survivors=1982, norm_survivors=3, exact_norm_pass=0, hits=0, raising_hits=0, span unchanged 5/6, delta_paid=0, closes=0, grh=1. 35 cells / 771170400 deferred.

Friction footer: exec backgrounded after ~126s despite yield_ms request (cap 120s); needed polling to recover RESULT. Script itself clean: self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1. No edit made. Note in-script friction: copied crack75; hardcoded asserts generalized; raising hit would still be iso-gated (isoUsed=1)+saturation/Coleman/delta_class.
