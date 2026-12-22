# swarm115 crack85 cell20

Command: `timeout 300 python3 -u drafts/crack85.py 20` (repo `~/workspace/goormaghtigh-lean`, no git/Lean/GHA, script not edited)

```
price cell_15_7_abs3=791446656 partition_cells=36 20x23351328+16x20276256 executing cell20=(1, -1) count=20276256 deferred_cells=35 deferred_count=771170400
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=22.0s
  progress supports=500/3003 tested=3376000 root_survivors_so_far=327 elapsed=43.3s rate=77957/s
  progress supports=1000/3003 tested=6752000 root_survivors_so_far=653 elapsed=52.7s rate=128115/s
  progress supports=1500/3003 tested=10128000 root_survivors_so_far=1026 elapsed=70.8s rate=143101/s
  progress supports=2000/3003 tested=13504000 root_survivors_so_far=1366 elapsed=84.0s rate=160807/s
  progress supports=2500/3003 tested=16880000 root_survivors_so_far=1721 elapsed=92.9s rate=181698/s
  progress supports=3000/3003 tested=20256000 root_survivors_so_far=2100 elapsed=107.2s rate=188950/s
  progress supports=3003/3003 tested=20276256 root_survivors_so_far=2103 elapsed=107.3s rate=188968/s
RESULT crack85 c19_deg15_w7_abs3_present_subcell20_c0_ctop=(1, -1) cell=791446656 partition=36cells_20x23351328_16x20276256 executed_count=20276256 deferred_cells=35 deferred_count=771170400 tested=20276256 root_survivors=2103 norm_survivors=3 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell20_as_producer=1 delta_paid=0 closes=0 grh=1
Friction footer: copied crack75; hardcoded 7776 assert (valid only for |endpoint|=3 cells) fixed to executed//len(SUPPORTS) (=6,752 for cell7 (-2,-2), neither endpoint |3| so middle supplies |3|), and analogous hardcoded seen==23351328 relaxed to seen==executed; cell7 only executed, other 35 cells (771,170,400) deferred/rerunnable by index, not killed. Raising hit still iso-gated (isoUsed=1)+saturation/Coleman/delta_class.
EXIT:0 elapsed=108.0s
EXIT:0
```

Verdict: cell20 (1,-1) executed in full (20,276,256 tested), hits=0, raising_hits=0, kill_subcell20_as_producer=1; t19 span unchanged 5/6, delta_paid=0, closes=0, grh=1. 35 cells / 771,170,400 deferred, not killed.

Friction footer: none in execution (clean EXIT:0 in 108.0s, well under 300s timeout; self-tests partition_exact/known_hits_survive/sparse_eq_brute all 1). Script-embedded footer notes prior hardcoded-assert fixes and that a raising hit would still be iso-gated (isoUsed=1) + saturation/Coleman/delta_class.
