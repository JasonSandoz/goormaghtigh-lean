# swarm113 crack83 — C19 deg14 w7 |3| c0=-3 half0

Command: `timeout 300 python3 -u drafts/crack83.py` (no edit, no git/Lean/GHA)

```
price cell_14_7_abs3=452255232 partition_c0_x_half={(-3, 0): 40030848, (-3, 1): 40030848, (-2, 0): 36516480, (-2, 1): 36516480, (-1, 0): 36516480, (-1, 1): 36516480, (1, 0): 36516480, (1, 1): 36516480, (2, 0): 36516480, (2, 1): 36516480, (3, 0): 40030848, (3, 1): 40030848} executing c0=-3 half=0 count=40030848 prior_done=80061696 deferred_after_this=332162688 deferred_subcells=[(-3, 1), (-2, 0), (-2, 1), (-1, 0), (-1, 1), (1, 0), (1, 1), (2, 0), (2, 1)]
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=18.9s
RESULT crack83 c19_deg14_w7_abs3_present_subcell_c0_eq_minus3_half0=1 cell=452255232 partition_c0_x_half={(-3, 0): 40030848, (-3, 1): 40030848, (-2, 0): 36516480, (-2, 1): 36516480, (-1, 0): 36516480, (-1, 1): 36516480, (1, 0): 36516480, (1, 1): 36516480, (2, 0): 36516480, (2, 1): 36516480, (3, 0): 40030848, (3, 1): 40030848} executed_count=40030848 prior_done=80061696 deferred_count=332162688 deferred_subcells=[(-3, 1), (-2, 0), (-2, 1), (-1, 0), (-1, 1), (1, 0), (1, 1), (2, 0), (2, 1)] tested=40030848 root_survivors=3375 norm_survivors=3 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell_c0_minus3_half0_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=225.6s
```

Verdict: no hit — no u/v/coords to report. Subcell c0=-3 half0 killed as producer; span stays 5/6, delta_paid=0, closes=0.

Friction footer: crack79 template C0 +3->-3, HALF 1->0; prior_done now whole c0=+3 class 80,061,696 (crack74 half0 + crack79 half1), so deferred=332,162,688 over 9 subcells (not netting any parallel lanes after brief); filtered rows 6^6=46,656 since c0=-3 supplies |3| -- asserted vs assignment matrix; boundary supports asserted. Raising hit still iso-gated (isoUsed=1)+saturation/Coleman/delta_class.
