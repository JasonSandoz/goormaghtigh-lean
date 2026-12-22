# swarm134 crack102 cell19 half1

Repo: `~/workspace/goormaghtigh-lean`, HEAD `3204691` at dispatch.
Grep-confirm before run: `drafts/crack102.py` present; header snapshot
(2026-12-22T11:47Z, swarm133) listed cell 19 among remaining cells;
no pre-existing `drafts/crack102_cell19*` log / banked RESULT+EXIT for
this lane, so no duplicate run. Argv contract confirmed in source:
exactly `<cell 0..35> <0|1|q0|q1|q2|q3>`, no default.
Cell 19 = `(c0,c_top)=(1,-2)`, interior, expected tested
`4004*6752=27035008`.

Command (timeout 300 frozen, run once):
`timeout 300 python3 -u drafts/crack102.py 19 1`
Log: `drafts/crack102_cell19_half1.log`
Window: START 2026-12-22T12:04:03Z, END 2026-12-22T12:05:48Z.

## RESULT+EXIT (verbatim from log)

```
RESULT crack102 c19_deg17_w7_abs3 cell=19 piece=half1 c0=1 c_top=-2 tested=27035008 hits=0 raising_hits=0 root_survivors=2636 norm_survivors=2 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2083489408 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=100.9s
```

Shell wrapper also recorded `EXIT:0 END 2026-12-22T12:05:48Z`.
Self-test in log: `partition_exact=1 known_hits_survive=1 sparse_eq_brute=1`.

## Verdict

Bankable kill of exactly cell19 half1 as a producer of a c5+c6=1
raising generator (tested exact, EXIT:0, under timeout 300).
Not a kill of cell19 half0, cell19 whole, deg17, or w7|3|.
Ceiling unchanged: C19 span stays 5/6, isoUsed=1, kerDimUpper=7,
delta_paid=0, closes=0, GRH=1. H2 remains open; no raising hit,
so no candidate / re-verification triggered.

## Friction

- None in execution: no pre-existing log, argv/header matched,
  elapsed 100.9s well under the 300s cap (green band, no amber/red).
- Note only: worktree had many pre-existing `drafts/__pycache__`
  deletions/modifications at dispatch (unrelated, untouched);
  header banked snapshot in `crack102.py` is now stale by this lane
  (parent/banking lane to refresh the 32/72 table — not edited here
  to keep disjoint scope).
