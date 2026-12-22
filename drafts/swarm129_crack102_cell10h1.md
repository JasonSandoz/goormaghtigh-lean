# swarm129 crack102 cell10 half1

Lane: C19 deg17 w7 coeffs -3..3, |3| present, exact
(c0,c_top) cell10=(-2,+2) interior, piece half1
(SUPPORTS[4004:], 4,004 supports x 6,752 = 27,035,008).

Pre-run grep confirm: no prior banked
`cell=10 piece=half1` / `crack102_cell10_half1` in
drafts/*.md|*.log|*.py; log/report absent before run.
Branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2`,
head `3204691` at launch.

Command (once, cap frozen):
`timeout 300 python3 -u drafts/crack102.py 10 1`
Log: `drafts/crack102_cell10_half1.log`

```
RESULT crack102 c19_deg17_w7_abs3 cell=10 piece=half1 c0=-2 c_top=2 tested=27035008 hits=0 raising_hits=0 root_survivors=2365 norm_survivors=2 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2083489408 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=122.3s
```

Verdict: kill=1 for exactly cell10 half1 as producer of a
c5+c6=1 generator. No hit, no raising hit. Ceiling
unchanged: t19_span 5/6->5/6, isoUsed=1, kerDimUpper=7,
delta_paid=0, closes=0, grh=1. Does not kill cell10
half0, cell10 as a whole, deg17, or w7|3|; deferred
2,083,489,408 in-box candidates remain (per script count).

Friction: none in execution; self-test 9.2s included in
122.3s wall. Note `drafts/crack102.py` is untracked in
git status (pre-existing, not modified by this lane);
parent should bank script+log+this report together if
committing. No Lean/GHA/Magma/git action taken.
