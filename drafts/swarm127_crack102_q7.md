# swarm127 crack102 Q7 — cell2 half0

Command (timeout 300 frozen, run once):
`timeout 300 python3 -u drafts/crack102.py 2 0`
Log: `drafts/crack102_cell2_half0.log`

Cell 2 = (c0, c_top) = (-3, -1), endpoint cell (|c0|=3);
piece half0 = first 4,004 of 8,008 supports; per-support
7,776 assignments; expected tested = 4,004 x 7,776 =
31,135,104, matching the task's tested31135104.

## RESULT+EXIT (verbatim from log)

```
RESULT crack102 c19_deg17_w7_abs3 cell=2 piece=half0 c0=-3 c_top=-1 tested=31135104 hits=0 raising_hits=0 root_survivors=2973 norm_survivors=1 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2079389312 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=91.7s
```

Self-test in log: `partition_exact=1 known_hits_survive=1
sparse_eq_brute=1`. Outer shell exit also 0.

## Interpretation

Bankable kill (EXIT:0, tested exact 31,135,104): exactly
cell2 half0 of C19 deg17 w7 |3|-present is killed as a
producer of a c5+c6=1 raising generator — not cell2 half1,
not cell2 whole, not deg17, not w7|3| generally.
hits=0, raising_hits=0, exact_norm_pass=0.

Ceiling unchanged: t19_span=5/6->5/6, isoUsed=1,
kerDimUpper=7, delta_paid=0, closes=0, grh=1. H2 remains
open; no span/close claim from this lane. Deferred in-box
count as printed: 2,079,389,312 (whole-box minus this lane;
other lanes banked separately are not subtracted here).

## Friction footer

- Friction: none material. Script header already specified
  exact lane counts/kill scope; run completed in 91.7s well
  under the 300s cap, tested matched pre-registered
  31,135,104 exactly.
- Note: report filename uses task label `q7` while the
  executed piece is `half0` (argv `2 0`), per task brief;
  RESULT line above is authoritative for the piece.
