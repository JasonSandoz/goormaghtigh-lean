# swarm112 crack47 neg half (C19 cell (16,6))

Command: `timeout 300 python3 -u drafts/crack47.py neg` (neg half only, script unedited; no git/Lean/GHA).

## Result

No hit. No u/v/coords to record.

```
price crack44_cell_(16,6)=127807680 partition=c0_sign pos=63903840 neg=63903840 sum=127807680 executing=neg deferred_half=pos
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_counts=1 signflip_bijection=1 known_hits_survive=1 sparse_eq_brute=1 batch_det_vs_exact_norm=1 mutation_norm683=1 elapsed=14.9s
  t=19 m=16 w=6 half=neg tested=63903840 root_survivors=6443 norm_survivors=4 rate=395921/s elapsed=176.3s
RESULT crack47 c19_cell_(16,6)_abs3_present=1 partition=c0_sign executed_half=neg deferred_half=pos half_count=63903840 counts_sum=63903840+63903840=127807680 tested=63903840 root_survivors=6443 norm_survivors=4 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_executed_half_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=176.3s
SHELL_EXIT:0
```

Interpretation: neg half (63,903,840 tested) killed as producer of the missing C19 generator; C19 span stays 5/6, c5+c6=1 still missing, delta_paid=0, closes=0, GRH labels whole. Combined with the previously recorded pos half (EXIT:0, 222.0s, hits=0, in crack47.py docstring), the full (16,6) cell (127,807,680) is now exhausted with no hit; deg17..18, w>=7, |c|>=4 and dense boxes remain open per the script's pre-registered kill criterion.

Friction footer: neg half ran faster than pos (176.3s vs 222.0s; rate 395,921/s, self-tests 14.9s), well inside the 300s cap; only 4 norm survivors and 0 exact-norm passers, so no ramified/hit printing path exercised. Script's printed `deferred_half=pos` is generic wording — pos was already executed earlier, so no half remains deferred. crack44 machinery imported unedited; no other friction.
