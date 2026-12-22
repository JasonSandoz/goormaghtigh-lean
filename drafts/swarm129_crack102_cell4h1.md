# swarm129 crack102 cell4 half1

Command (once, cap frozen): `timeout 300 python3 -u drafts/crack102.py 4 1`
Log: `drafts/crack102_cell4_half1.log`
Pre-grep: no banked `RESULT crack102 ... cell=4 piece=half1` in drafts/; log/report absent before run. Header confirms cell4=(-3,2) endpoint-|3|, half1=SUPPORTS[4004:] (4004 supports), per_support=7776, expected tested=31,135,104.

```
RESULT crack102 c19_deg17_w7_abs3 cell=4 piece=half1 c0=-3 c_top=2 tested=31135104 hits=0 raising_hits=0 root_survivors=2635 norm_survivors=4 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2079389312 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=125.1s
EXIT:0 elapsed_wall=127s
```

Verdict: kill=1 for exactly cell4 half1 as producer of a c5+c6=1 generator; not cell4 whole, not deg17/w7/|3| whole. Span stays 5/6, isoUsed=1, kerDimUpper=7, delta_paid=0, closes=0, grh=1. H2 open, no close.

Friction: none in script/run; exec backgrounded at ~126s (yield cap) but completion delivered cleanly with RESULT+EXIT in log. No Lean/GHA/git/cap change.
