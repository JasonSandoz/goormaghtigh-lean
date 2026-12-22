# swarm116 crack101 execute (light)

Command: `timeout 300 python3 -u drafts/crack101.py` (repo `~/workspace/goormaghtigh-lean`; script not edited; no git/Lean/GHA)
Wall: real 2m28.623s (script elapsed=145.1s)

## Full output

```
price cell_14_7_abs3=452255232 partition_c0_x_half={(-3, 0): 40030848, (-3, 1): 40030848, (-2, 0): 36516480, (-2, 1): 36516480, (-1, 0): 36516480, (-1, 1): 36516480, (1, 0): 36516480, (1, 1): 36516480, (2, 0): 36516480, (2, 1): 36516480, (3, 0): 40030848, (3, 1): 40030848} executing c0=+1 half=1 count=36516480 prior_done=379222272 deferred_after_this=36516480 deferred_subcells=[(1, 0)]
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=11.2s
  progress supports=100/858 tested=4256000 root_survivors_so_far=484 elapsed=33.0s rate=129087/s
  progress supports=200/858 tested=8512000 root_survivors_so_far=909 elapsed=57.8s rate=147348/s
  progress supports=300/858 tested=12768000 root_survivors_so_far=1387 elapsed=75.0s rate=170282/s
  progress supports=400/858 tested=17024000 root_survivors_so_far=1807 elapsed=88.0s rate=193440/s
  progress supports=500/858 tested=21280000 root_survivors_so_far=2257 elapsed=101.4s rate=209854/s
  progress supports=600/858 tested=25536000 root_survivors_so_far=2666 elapsed=119.2s rate=214249/s
  progress supports=700/858 tested=29792000 root_survivors_so_far=3121 elapsed=129.5s rate=230079/s
  progress supports=800/858 tested=34048000 root_survivors_so_far=3536 elapsed=139.4s rate=244276/s
  progress supports=858/858 tested=36516480 root_survivors_so_far=3809 elapsed=144.3s rate=253082/s
RESULT crack101 c19_deg14_w7_abs3_present_subcell_c0_eq_plus1_half1=1 cell=452255232 partition_c0_x_half={(-3, 0): 40030848, (-3, 1): 40030848, (-2, 0): 36516480, (-2, 1): 36516480, (-1, 0): 36516480, (-1, 1): 36516480, (1, 0): 36516480, (1, 1): 36516480, (2, 0): 36516480, (2, 1): 36516480, (3, 0): 40030848, (3, 1): 40030848} executed_count=36516480 prior_done=379222272 deferred_count=36516480 deferred_subcells=[(1, 0)] tested=36516480 root_survivors=3809 norm_survivors=6 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell_c0_plus1_half1_as_producer=1 delta_paid=0 closes=0 grh=1
Friction footer: crack99 template C0 -1->+1, HALF=1 unchanged (filtered rows 6^6-4^6=42,560 since c0=+1 does not supply |3| -- asserted vs assignment matrix + |3| presence); prior_done=379,222,272 nominal (c0=+-3 both halves + c0=-2 both halves + crack95/96/98/99; caveat crack74/84/92 no in-file Result, crack94/95/96/98/99 Result EXIT:0 NO HIT; crack100 c0=+1/half0 absent at check, NOT counted, sole deferred subcell); deferred=36,516,480 over 1 subcell (c0=+1/half0; not netting parallel lanes after brief); boundary supports asserted. Only drafts/crack101.py written; no git/Lean/GHA. Raising hit still iso-gated (isoUsed=1)+saturation/Coleman/delta_class.
EXIT:0 elapsed=145.1s
EXIT:0
```

## Verdict

NO HIT in C19 deg14 w7 coeffs -3..3, |3| present, c0=+1/half1 subcell (tested=36,516,480, root_survivors=3809, norm_survivors=6, exact_norm_pass=0, hits=0, raising=0). Span 5/6->5/6, c5+c6=1 still missing, kill met for this subcell only. Deferred: c0=+1/half0 (36,516,480). delta_paid=0 closes=0 grh=1. Matches in-file Result line already in crack101.py header (175.5s there; 145.1s this rerun, identical counts).

## Friction footer

- Script already carried an in-file Result EXIT:0 NO HIT (175.5s) before this execute lane; reran unedited per brief, counts identical, so this is a verification rerun, not new territory.
- Exec backgrounded after ~125s despite yield_ms=290000 (cap 120s); completed via process poll/background delivery, no rerun needed.
- Only file written: drafts/swarm116_crack101.md. No git/Lean/GHA. Script not edited.
