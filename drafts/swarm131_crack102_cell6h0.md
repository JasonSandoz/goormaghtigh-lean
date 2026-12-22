# swarm131 crack102 cell6 half0

Repo: `~/workspace/goormaghtigh-lean` (branch
`Goormaghtigh.goormaghtigh_conjecture.R1.H2`, HEAD 3204691 at lane start)

Command: `timeout 300 python3 -u drafts/crack102.py 6 0`
Log: `drafts/crack102_cell6_half0.log`

Grep/header confirm: crack102 is C19 deg17 w7 coeffs -3..3, |3| present,
exact (c0,c_top) cell x support-piece partition; argv exactly
`<cell 0..35> <0|1|q0|q1|q2|q3>`; cell6 = (-2,-3) endpoint cell
(|c_top|=3), half0 = SUPPORTS[:4004] (4,004 supports),
per_support=7776, expected tested = 4004*7776 = 31,135,104.
No prior `drafts/crack102_cell6_half0.log` or
`drafts/swarm131_crack102_cell6h0.md` found before launch.

## RESULT + EXIT

```
RESULT crack102 c19_deg17_w7_abs3 cell=6 piece=half0 c0=-2 c_top=-3 tested=31135104 hits=0 raising_hits=0 root_survivors=2967 norm_survivors=4 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2079389312 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=101.5s
```

Wrapper also appended `EXIT:0 elapsed=104s` to the log (wall incl. shell).
Self-test in log: `partition_exact=1 known_hits_survive=1
sparse_eq_brute=1 elapsed=8.3s`.

Interpretation (pre-registered kill criterion): EXIT:0, tested exact,
raising_hits=0 kills exactly cell6 half0 as producer of a c5+c6=1
generator. Not cell6 half1, not cell6 whole, not deg17, not w7|3|.
Span stays 5/6, isoUsed=1, kerDimUpper=7, delta_paid=0, closes=0,
grh=1. C19 gap 1 remains; iso discharge, saturation, Coleman fusion,
delta_class still owed. H2 open.

## Friction

- None in execution: 101.5s well under frozen 300s cap, single run,
  no retries/cap change, self_test passed.
- Minor: log carries both script EXIT line and wrapper EXIT line
  (same as swarm130 cell5h0); future lanes could rely on script
  line alone to avoid duplicate-EXIT confusion.
- No Lean/GHA/git/commit in this lane.
