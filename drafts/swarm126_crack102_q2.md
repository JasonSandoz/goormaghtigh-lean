# swarm126 crack102-Q2 — cell7 half1

Command (exactly as briefed, timeout 300 frozen):
`timeout 300 python3 -u drafts/crack102.py 7 1`
Log: `drafts/crack102_cell7_half1.log`

## RESULT+EXIT

```
RESULT crack102 c19_deg17_w7_abs3 cell=7 piece=half1 c0=-2 c_top=-2 tested=27035008 hits=0 raising_hits=0 root_survivors=2665 norm_survivors=4 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2083489408 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=87.6s
```

- tested=27035008 exactly as expected for an interior half-lane
  (4004 supports × 6752 per support); self_test
  partition_exact=1 known_hits_survive=1 sparse_eq_brute=1.
- hits=0, raising_hits=0, kill=1: this kills exactly cell7
  (c0,c_top)=(-2,-2) half1 as a producer of a c5+c6=1 generator
  in the C19 deg17 w7 |3|-present box — not half0, not cell7
  whole, not deg17, not w7|3|.
- Ceiling unchanged: t19_span 5/6->5/6, isoUsed=1,
  kerDimUpper=7, delta_paid=0, closes=0, grh=1. H2 open.
  Deferred (whole-box remainder per script accounting):
  2083489408.

## Friction footer

- Friction: none material. Lane ran clean in 87.6s under the
  frozen timeout 300; no cap raise, no retry, no Lean/GHA/git.
- Note: shell `EXIT:0` echoed outside the log; the log itself
  ends with the script's `EXIT:0 elapsed=87.6s` line, so
  RESULT+EXIT are banked in the log file proper.
