# swarm124 crack102 P3 — cell23 half0: kill=1 (piece only)

Run 2026-12-22, after swarm123 review PASS. Exact command
(cap `timeout 300` frozen, no raise):

```
timeout 300 python3 -u drafts/crack102.py 23 0
```

Log: `drafts/crack102_cell23_half0.log`.

## RESULT+EXIT (verbatim from log)

```
RESULT crack102 c19_deg17_w7_abs3 cell=23 piece=half0 c0=1 c_top=3 tested=31135104 hits=0 raising_hits=0 root_survivors=2819 norm_survivors=3 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2079389312 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=89.1s
```

Tested 31,135,104 matches the pre-registered endpoint-half
count exactly (4,004 supports × 7,776 per support); self-test
in log: `partition_exact=1 known_hits_survive=1
sparse_eq_brute=1`.

## Interpretation

raising_hits=0 at EXIT:0 kills exactly this executed piece —
C19 deg17 w7 |3|-present cell23 (c0=+1, c_top=+3), half0 —
as a producer of a c5+c6=1 generator. It does not kill half1,
cell23 as a whole, deg17, or w7|3| generally; deferred
2,079,389,312 candidates remain untested by this lane.
Ceiling unchanged: span 5/6, c5+c6=1 missing, isoUsed=1,
kerDimUpper=7, delta_paid=0, closes=0, GRH=1. H2 open.
Elapsed 89.1s recorded for this lane only; no pilot-batch
timing licence is claimed from this single-lane report.

## Friction footer

- Slowed by: nothing material; lane completed well inside
  the frozen 300s cap.
- Guessed: nothing; tested count, RESULT fields, and EXIT
  are taken verbatim from the log.
- Rule that would help: none new from this lane; keep
  banking RESULT+EXIT verbatim with the log path in the
  same turn (crack73 lesson).
