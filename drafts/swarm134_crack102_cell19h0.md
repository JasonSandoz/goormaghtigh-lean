# swarm134 crack102 cell19 half0

Grep-confirm (pre-run): `drafts/crack102.py` present; header snapshot
2026-12-22T11:47Z listed cell19 among remaining cells, no
`drafts/crack102_cell19_half0.log` existed and no `cell=19` RESULT in
`drafts/crack102_cell*.log` / `drafts/swarm*_crack102*.md`. Not banked;
lane was dispatchable.

Command (timeout 300 frozen, run once):
`timeout 300 python3 -u drafts/crack102.py 19 0 > drafts/crack102_cell19_half0.log 2>&1`

Log: `drafts/crack102_cell19_half0.log`

```
RESULT crack102 c19_deg17_w7_abs3 cell=19 piece=half0 c0=1 c_top=-2 tested=27035008 hits=0 raising_hits=0 root_survivors=2604 norm_survivors=4 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2083489408 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=111.8s
```

Verdict: lane killed (kill=1), hits=0, raising_hits=0. Tested exact
27,035,008 as expected for interior half (4004 supports x 6752).
Cell19 half1 remains owed for full cell kill. No span change:
t19_span 5/6->5/6, isoUsed=1, kerDimUpper=7, delta_paid=0, closes=0,
grh=1. H2 open; this is one half-lane of crack102 deg17 w7 |3| box only.

## Friction
- None material. Header snapshot was already slightly stale vs logs on
  disk (cells 16/17 half logs present), but cell19 absence was unambiguous
  via direct ls/grep. Runtime 111.8s well under 300s cap.
