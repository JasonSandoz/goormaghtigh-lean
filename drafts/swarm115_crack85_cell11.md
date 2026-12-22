# swarm115 crack85 cell11

Command: `timeout 300 python3 -u drafts/crack85.py 11` (repo `~/workspace/goormaghtigh-lean`, no git/Lean/GHA, script not edited)

```
price cell_15_7_abs3=791446656 partition_cells=36 20x23351328+16x20276256 executing cell11=(-2, 3) count=23351328 deferred_cells=35 deferred_count=768095328
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=42.1s
  progress supports=3003/3003 tested=23351328 root_survivors_so_far=1869 elapsed=192.5s rate=121309/s
RESULT crack85 c19_deg15_w7_abs3_present_subcell11_c0_ctop=(-2, 3) cell=791446656 partition=36cells_20x23351328_16x20276256 executed_count=23351328 deferred_cells=35 deferred_count=768095328 tested=23351328 root_survivors=1869 norm_survivors=1 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell11_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=193.6s
```

Verdict: cell11 `(-2,3)` killed as producer — 23,351,328 tested, 1,869 root survivors, 1 norm survivor, 0 exact-norm pass, hits=0, raising_hits=0; t19 span stays 5/6, delta_paid=0, closes=0. 35 cells / 768,095,328 deferred.

Friction footer: script's own footer references cell7 hardcoded-assert fixes (copied crack75; 7776 assert fixed to executed//len(SUPPORTS), seen==23351328 relaxed) and notes other cells deferred/rerunnable by index, raising hit iso-gated (isoUsed=1)+saturation/Coleman/delta_class. Run itself: self_test 42.1s of 193.6s total; backgrounded past yield_ms cap, completed within 300s timeout, no other friction.
