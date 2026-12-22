# swarm134 crack102 — cell18 half0: KILL (piece only)

Pre-run grep (2026-12-22): no `cell=18 piece=half0`,
no `crack102_cell18_half0`, no `crack102.py 18 0` in
`drafts/` (grep exit 1); `drafts/crack102_cell18_half0.log`
absent — not previously killed. (`cell18_half1.log` existed
in-flight with START only, no RESULT, at check time; not
claimed here.)
Command: `timeout 300 python3 -u drafts/crack102.py 18 0`
Log: `drafts/crack102_cell18_half0.log`
Start 2026-12-22T12:04:47Z, wall 97s (script elapsed 91.9s).
Cap timeout 300 frozen, no raise. No Lean/GHA/git.

RESULT crack102 c19_deg17_w7_abs3 cell=18 piece=half0 c0=1 c_top=-3 tested=31135104 hits=0 raising_hits=0 root_survivors=2808 norm_survivors=4 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2079389312 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0

Tested exactly 31,135,104 (endpoint cell, 4004x7776) as
expected. hits=0/raising_hits=0 kills exactly cell18 half0
as producer of a c5+c6=1 generator — not half1, not cell18
whole, not deg17/w7/|3|. Ceiling unmoved: C19 span 5/6,
c5+c6=1 missing, isoUsed=1, kerDimUpper=7, delta_paid=0,
closes=0, GRH=1. H2 open.

## Friction footer
- Slowed by: pre-run grep over all `drafts/` took ~17s and
  backgrounded; narrow grep on `crack102_cell*_half*.log`
  + RESULT lines would be faster.
- Guessed: nothing; cell/tested count from script header
  and log price line.
- Rule that would help: briefs should name the narrow
  pre-grep pattern (log filename + `cell=N piece=halfH`)
  to avoid full-drafts scans under swarm contention.
