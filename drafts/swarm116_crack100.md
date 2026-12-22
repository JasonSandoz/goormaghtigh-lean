# swarm116 crack100 execute

Invocation: `timeout 300 python3 -u drafts/crack100.py` (no args; documented in header). Script not edited. No git/Lean/GHA.

Note: header already carried a prior Result (EXIT:0, 220.7s, NO HIT); this is an independent re-execution confirming it.

## Full output

```
price cell_14_7_abs3=452255232 partition_c0_x_half={(-3, 0): 40030848, (-3, 1): 40030848, (-2, 0): 36516480, (-2, 1): 36516480, (-1, 0): 36516480, (-1, 1): 36516480, (1, 0): 36516480, (1, 1): 36516480, (2, 0): 36516480, (2, 1): 36516480, (3, 0): 40030848, (3, 1): 40030848} executing c0=+1 half=0 count=36516480 prior_done=379222272 deferred_after_this=36516480 deferred_subcells=[(1, 1)]
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=20.4s
  progress supports=100/858 tested=4256000 root_survivors_so_far=430 elapsed=43.5s rate=97894/s
  progress supports=200/858 tested=8512000 root_survivors_so_far=846 elapsed=70.2s rate=121289/s
  progress supports=300/858 tested=12768000 root_survivors_so_far=1254 elapsed=95.3s rate=133987/s
  progress supports=400/858 tested=17024000 root_survivors_so_far=1696 elapsed=117.3s rate=145128/s
  progress supports=500/858 tested=21280000 root_survivors_so_far=2130 elapsed=138.9s rate=153200/s
  progress supports=600/858 tested=25536000 root_survivors_so_far=2576 elapsed=157.4s rate=162232/s
  progress supports=700/858 tested=29792000 root_survivors_so_far=3014 elapsed=170.5s rate=174727/s
  progress supports=800/858 tested=34048000 root_survivors_so_far=3423 elapsed=180.8s rate=188341/s
  progress supports=858/858 tested=36516480 root_survivors_so_far=3665 elapsed=185.3s rate=197072/s
RESULT crack100 c19_deg14_w7_abs3_present_subcell_c0_eq_plus1_half0=1 cell=452255232 partition_c0_x_half={(-3, 0): 40030848, (-3, 1): 40030848, (-2, 0): 36516480, (-2, 1): 36516480, (-1, 0): 36516480, (-1, 1): 36516480, (1, 0): 36516480, (1, 1): 36516480, (2, 0): 36516480, (2, 1): 36516480, (3, 0): 40030848, (3, 1): 40030848} executed_count=36516480 prior_done=379222272 deferred_count=36516480 deferred_subcells=[(1, 1)] tested=36516480 root_survivors=3665 norm_survivors=7 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell_c0_plus1_half0_as_producer=1 delta_paid=0 closes=0 grh=1
Friction footer: crack96 template C0 -1->+1, HALF 0 unchanged (filtered rows 6^6-4^6=42,560 since c0=+1 does not supply |3| -- asserted vs assignment matrix + |3| presence); prior_done=379,222,272 nominal (c0=+-3 both halves + c0=-2/+2/-1 both halves; caveat crack74/84/92 no in-file Result, crack94/95/96/98/99 Result EXIT:0 NO HIT verified at check); deferred=36,516,480 over 1 subcell (c0=+1/half1; not netting parallel lanes after brief); boundary supports asserted. Only drafts/crack100.py written; no git/Lean/GHA. Raising hit still iso-gated (isoUsed=1)+saturation/Coleman/delta_class.
EXIT:0 elapsed=185.8s
EXIT:0
```

## Verdict

NO HIT AT ALL in C19 deg14 w7 |3|-present c0=+1/half0 subcell (36,516,480 tested, root_survivors=3665, norm_survivors=7, exact_norm_pass=0, hits=0, raising=0, ramified=0). Kill criterion met for this subcell only; span 5/6->5/6, c5+c6=1 still missing. Deferred: 1 subcell c0=+1/half1 (36,516,480). delta_paid=0 closes=0 grh=1.

## Friction footer

- Friction: none material. Script already had in-header Result from prior run, so this execution is a confirmation re-run (185.8s vs prior 220.7s, identical counts). Exec backgrounded after ~126s despite yield request; completion via background notification/process poll.
- Only file written: drafts/swarm116_crack100.md. No git/Lean/GHA, script unedited.
