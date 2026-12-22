# swarm124 crack102 P2 — cell15 half1: KILL (piece only)

Run lane, 2026-12-22. Review PASS per
`drafts/swarm123_crack102_review.md`. Ran exactly once,
cap frozen, no cap raise:

```
timeout 300 python3 -u drafts/crack102.py 15 1
```

Log: `drafts/crack102_cell15_half1.log`.

## Result (verbatim from log)

```
RESULT crack102 c19_deg17_w7_abs3 cell=15 piece=half1 c0=-1 c_top=1 tested=27035008 hits=0 raising_hits=0 root_survivors=2756 norm_survivors=3 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2083489408 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=84.8s
```

Shell exit also 0. `tested=27035008` matches the
pre-registered exact count for this lane
(4,004 supports × 6,752 per support, cell15
(c0,c_top)=(-1,+1) interior).

## Scope / ceiling

`raising_hits=0` kills exactly cell15 half1 of the
C19 deg17 w7 |3|-present box as a producer of a
c5+c6=1 generator — not cell15 as a whole, not
deg17, not w7|3|. Span stays 5/6; ceiling unchanged:
(span 5/6, c5+c6=1 missing, isoUsed=1,
kerDimUpper=7, delta_paid=0, closes=0, GRH=1).
H2 open. No other lane run in this task; no
Lean/GHA/git.

## Friction footer

- Slowed by: nothing material; run finished in
  84.8s under the frozen `timeout 300`.
- Guessed: nothing; command, log path, and exact
  tested count were all specified in the brief and
  matched the script header/review.
- Rule that would help: none new; exact-command +
  exact-tested briefs make banking mechanical.
