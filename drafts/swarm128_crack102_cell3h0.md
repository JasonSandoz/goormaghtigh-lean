# swarm128 crack102 — cell3 half0

Pre-run grep: no banked crack102 cell3/half0 RESULT or
`drafts/crack102_cell3_half0.log` found (only unrelated
crack43/crack70/crack75/crack81 cell3 lanes); not killed.
Command: `timeout 300 python3 -u drafts/crack102.py 3 0`
Log: `drafts/crack102_cell3_half0.log`
Start 2026-12-22T11:26:53+00:00, end
2026-12-22T11:28:25+00:00, wall 92.0s
(script elapsed 88.9s). Cap timeout 300 frozen, no raise.
No Lean/GHA/git.

RESULT crack102 c19_deg17_w7_abs3 cell=3 piece=half0 c0=-3 c_top=1 tested=31135104 hits=0 raising_hits=0 root_survivors=2866 norm_survivors=3 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2079389312 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=88.9s

Tested exactly 31,135,104 (endpoint cell, 4004x7776).
raising_hits=0 kills exactly cell3 half0 as producer of a
c5+c6=1 generator — not half1, not cell3 whole, not
deg17/w7/|3|. Ceiling unmoved: C19 span 5/6, c5+c6=1
missing, isoUsed=1, kerDimUpper=7, delta_paid=0, closes=0,
GRH=1. H2 open.
licence_evidence=none (single-lane report; no batch
timing claim made here).

## Friction footer
- Slowed by: nothing material; script self-test 9.8s of
  the 88.9s elapsed; broad initial grep returned many
  unrelated crack102 lanes before the cell3-specific grep.
- Guessed: nothing; cell3=(c0,c_top)=(-3,1) and tested
  count confirmed from script header/log price line.
- Rule that would help: briefs naming cell+half should
  grep `cell=<n> piece=` / exact log filename first to
  avoid unrelated-lane noise.
