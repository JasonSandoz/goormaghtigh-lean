# swarm131 crack102 cell6 half1

Lane: C19 deg17 w7 |3|-present, exact `(c0,c_top)` cell6 `(-2,-3)`,
support piece half1 (`SUPPORTS[4004:]`, 4,004 supports).
Endpoint cell (`|c_top|=3`), per-support 7,776.

Pre-run grep: no banked `crack102 cell=6 piece=half1` RESULT in
`drafts/*.md|*.log|*.py`; `drafts/crack102_cell6_half1.log` and this
report were absent before the run. Argv confirmed in
`drafts/crack102.py`: exactly `<cell 0..35> <0|1|q0|q1|q2|q3>`.

Command (once, cap frozen):

```sh
timeout 300 python3 -u drafts/crack102.py 6 1 > drafts/crack102_cell6_half1.log 2>&1
```

Log: `drafts/crack102_cell6_half1.log`

```
price box_17_7_abs3=2110524416 partition_cells=36 20x62270208+16x54070016 executing cell6=(-2, -3) piece=half1 supports=4004 per_support=7776 count=31135104 deferred_count=2079389312
RESULT crack102 c19_deg17_w7_abs3 cell=6 piece=half1 c0=-2 c_top=-3 tested=31135104 hits=0 raising_hits=0 root_survivors=2970 norm_survivors=4 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2079389312 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=101.4s
```

Verdict: lane killed only — cell6 half1 (31,135,104 tested, exact
expected count) has no hit and no raising hit. This does not kill
cell6 half0, any other cell/piece, deg17 w7 |3| as a whole, or C19.
Span unchanged `5/6 -> 5/6` (c5+c6=1 still missing), isoUsed=1,
kerDimUpper=7, delta_paid=0, closes=0, grh=1. H2 open.

Friction: none blocking. Runtime 101.4s, well inside frozen 300s cap
(~309k tested/s); self-test passed (`partition_exact=1
known_hits_survive=1 sparse_eq_brute=1`). Note: `drafts/crack102.py`
was untracked (`??`) in git status at pre-run check — left as found;
no Lean/GHA/git/commit action taken in this lane.
