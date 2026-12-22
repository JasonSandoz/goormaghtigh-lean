# swarm115 crack85 cell24

Command: `timeout 300 python3 -u drafts/crack85.py 24` (no edits to script; no git/Lean/GHA)

```
price cell_15_7_abs3=791446656 partition_cells=36 20x23351328+16x20276256 executing cell24=(2, -3) count=23351328 deferred_cells=35 deferred_count=768095328
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=9.0s
  progress supports=500/3003 tested=3888000 root_survivors_so_far=326 elapsed=18.5s rate=210230/s
  progress supports=1000/3003 tested=7776000 root_survivors_so_far=660 elapsed=30.3s rate=256504/s
  progress supports=1500/3003 tested=11664000 root_survivors_so_far=984 elapsed=55.3s rate=210814/s
  progress supports=2000/3003 tested=15552000 root_survivors_so_far=1332 elapsed=74.8s rate=207859/s
  progress supports=2500/3003 tested=19440000 root_survivors_so_far=1688 elapsed=102.9s rate=188930/s
  progress supports=3000/3003 tested=23328000 root_survivors_so_far=2014 elapsed=124.0s rate=188122/s
  progress supports=3003/3003 tested=23351328 root_survivors_so_far=2016 elapsed=124.2s rate=188024/s
RESULT crack85 c19_deg15_w7_abs3_present_subcell24_c0_ctop=(2, -3) cell=791446656 partition=36cells_20x23351328_16x20276256 executed_count=23351328 deferred_cells=35 deferred_count=768095328 tested=23351328 root_survivors=2016 norm_survivors=6 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell24_as_producer=1 delta_paid=0 closes=0 grh=1
Friction footer: copied crack75; hardcoded 7776 assert (valid only for |endpoint|=3 cells) fixed to executed//len(SUPPORTS) (=6,752 for cell7 (-2,-2), neither endpoint |3| so middle supplies |3|), and analogous hardcoded seen==23351328 relaxed to seen==executed; cell7 only executed, other 35 cells (771,170,400) deferred/rerunnable by index, not killed. Raising hit still iso-gated (isoUsed=1)+saturation/Coleman/delta_class.
EXIT:0 elapsed=125.1s
EXIT:0
```

Verdict: cell24 (2,-3) killed as producer: tested=23351328, root_survivors=2016, norm_survivors=6, exact_norm_pass=0, hits=0, raising_hits=0. t19_span unchanged 5/6->5/6, delta_paid=0, closes=0, grh=1. Remaining 35 cells deferred (768095328 candidates).

Friction footer: Script output's embedded friction note refers to cell7 / 771,170,400 deferred — stale relative to this cell24 run (deferred_count here is 768095328); RESULT line itself is cell24-specific and consistent. Execution backgrounded after ~126s foreground yield but completed within 300s cap (125.1s elapsed). No other friction; no git/Lean/GHA used.
