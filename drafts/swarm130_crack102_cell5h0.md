# swarm130 crack102 cell5 half0

Command: `timeout 300 python3 -u drafts/crack102.py 5 0`
Log: `drafts/crack102_cell5_half0.log`

Grep/header confirm: crack102 is C19 deg17 w7 coeffs -3..3, |3| present,
exact (c0,c_top) cell x support-piece partition; cell5 = (-3,+3) corner
endpoint cell, half0 = SUPPORTS[:4004], per_support=7776,
expected tested = 4004*7776 = 31,135,104. No prior banked cell5 log/report
found before launch.

## RESULT

```
RESULT crack102 c19_deg17_w7_abs3 cell=5 piece=half0 c0=-3 c_top=3 tested=31135104 hits=0 raising_hits=0 root_survivors=2373 norm_survivors=3 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2079389312 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=101.2s
```

Wrapper also appended `EXIT:0 elapsed=103s` to the log (wall incl. shell).

Interpretation (pre-registered kill criterion): EXIT:0, tested exact,
raising_hits=0 kills exactly cell5 half0 as producer of a c5+c6=1
generator. Not cell5 whole, not deg17, not w7|3|. Span stays 5/6,
isoUsed=1, kerDimUpper=7, delta_paid=0, closes=0, grh=1. H2 open.

## Friction

- None in execution: ~101s well under frozen 300s cap, self_test passed
  (partition_exact=1 known_hits_survive=1 sparse_eq_brute=1).
- Minor: log carries both script EXIT line and wrapper EXIT line; future
  lanes could rely on script line alone to avoid duplicate-EXIT confusion.
