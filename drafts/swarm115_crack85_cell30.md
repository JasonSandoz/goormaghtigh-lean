# swarm115 crack85 cell30

Command: `timeout 300 python3 -u drafts/crack85.py 30` (no edit; no git/Lean/GHA)

```
price cell_15_7_abs3=791446656 partition_cells=36 20x23351328+16x20276256 executing cell30=(3, -3) count=23351328 deferred_cells=35 deferred_count=768095328
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=15.7s
  progress supports=3003/3003 tested=23351328 root_survivors_so_far=1823 elapsed=134.0s rate=174271/s
RESULT crack85 c19_deg15_w7_abs3_present_subcell30_c0_ctop=(3, -3) cell=791446656 partition=36cells_20x23351328_16x20276256 executed_count=23351328 deferred_cells=35 deferred_count=768095328 tested=23351328 root_survivors=1823 norm_survivors=1 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell30_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=134.6s
```

Verdict: cell30 (3,-3) killed as producer — 23,351,328 tested, 1,823 root survivors, 1 norm survivor, 0 exact-norm pass, 0 hits/raising hits. t19 span unchanged 5/6, delta_paid=0, closes=0, grh=1. 35 cells / 768,095,328 deferred, not killed.

Friction footer: script's own footer is stale for this run (describes cell7 fix/deferred count 771,170,400); actual cell30 deferred_count=768,095,328. No other friction; backgrounded at ~129s, completed 134.6s under 300s cap. Raising hit would still be iso-gated (isoUsed=1)+saturation/Coleman/delta_class.
