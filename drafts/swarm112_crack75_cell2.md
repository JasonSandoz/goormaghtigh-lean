# swarm112 crack75 cell2 (C19)

Command: `timeout 300 python3 -u drafts/crack75.py 2` (subcell2 only, script unedited; no git/Lean/GHA)

Cell2 = `(c0,c_top)=(-3,-1)` in the 36-cell exact partition of C19 deg15 w7 coeffs -3..3, |3| present (cell total 791,446,656 = 20×23,351,328 + 16×20,276,256).

Self-tests passed: `partition_exact=1 known_hits_survive=1 sparse_eq_brute=1` (elapsed 16.4s). No asserts tripped (cell2 has |c0|=3, so per-support count 7,776 and executed 23,351,328 match the script's hard-coded asserts).

## RESULT / EXIT

```
RESULT crack75 c19_deg15_w7_abs3_present_subcell2_c0_ctop=(-3, -1) cell=791446656 partition=36cells_20x23351328_16x20276256 executed_count=23351328 deferred_cells=35 deferred_count=768095328 tested=23351328 root_survivors=2173 norm_survivors=2 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell2_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=80.5s
```

No hits, so no u+v+coords to report. Kill applies only to subcell2 (-3,-1) as producer of the missing C19 generator (c5+c6=1); the other 35 cells (768,095,328) are not killed by this run. t19_span stays 5/6, delta_paid=0, closes=0, GRH whole (isoUsed=1).

Note: the script's printed friction footer hard-codes "cell0 (-3,-3) executed" from the original run; this run executed cell2 (-3,-1) per the price/RESULT lines above.

Friction footer: none in execution — ran first try in 80.5s under the 300s cap (~293k/s root screen); only friction is the stale hard-coded footer text in crack75.py noted above, left unedited per brief.
