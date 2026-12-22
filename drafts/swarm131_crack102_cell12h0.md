# swarm131 crack102 cell12 half0 — KILL (piece only)

Repo `~/workspace/goormaghtigh-lean`, HEAD `3204691` at launch.
Pre-run grep for `crack102.*cell.?12|cell12.*crack102|crack102\.py 12|crack102_cell12`
in `drafts/` (*.md/*.log/*.py): no matches (grep exit 1); no
`drafts/crack102_cell12*` log existed — cell12 half0 not previously killed.
(Concurrent lanes were writing other cell logs during this run, e.g.
`crack102_cell12_half1.log` appeared; not touched by this lane.)

Command (exactly once, cap frozen):

```
timeout 300 python3 -u drafts/crack102.py 12 0
```

Log: `drafts/crack102_cell12_half0.log`.

Cell12 = (c0,c_top)=(-1,-3), endpoint-|3| cell, half0 = SUPPORTS[:4004],
per_support=7776, expected tested=31,135,104.

```
RESULT crack102 c19_deg17_w7_abs3 cell=12 piece=half0 c0=-1 c_top=-3 tested=31135104 hits=0 raising_hits=0 root_survivors=3003 norm_survivors=8 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2079389312 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=95.3s
```

Kill is piece-only: cell12 half0 produces no c5+c6=1 generator.
Not half1, not whole cell12, not deg17/w7|3| as a whole.
Span stays 5/6, isoUsed=1, kerDimUpper=7, delta_paid=0, closes=0, grh=1.
No cap raise, no rerun.

Friction: none in-lane. Note only: broad `grep crack102` output is now
very large (many banked lanes/manifests) — cell-specific grep is the
usable pre-check; concurrent lanes create sibling logs mid-run, so
"not killed" must be checked per-piece, not per-cell.
