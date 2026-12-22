# swarm128 crack102 cell9 half1

Grep confirmed not killed: no `cell=9 piece=half1` RESULT in `drafts/`, and `drafts/crack102_cell9_half1.log` absent before run. Banked prior kills were other cells (15, 23, 7, 1, 8, 2).

Command (once, cap frozen):
`timeout 300 python3 -u drafts/crack102.py 9 1`
Log: `drafts/crack102_cell9_half1.log`

```
RESULT crack102 c19_deg17_w7_abs3 cell=9 piece=half1 c0=-2 c_top=1 tested=27035008 hits=0 raising_hits=0 root_survivors=2493 norm_survivors=3 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2083489408 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=94.5s
```

Kill is piece-only (cell9 half1, c0=-2 c_top=1); span unchanged 5/6, closes=0.

Friction: none; grep clean, run 94.5s well under timeout 300, RESULT+EXIT in log.
