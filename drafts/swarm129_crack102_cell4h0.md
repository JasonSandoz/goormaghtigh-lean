# swarm129 crack102 — cell4 half0

Pre-run grep: `drafts/crack102.py` present; no banked
`RESULT crack102 ... cell=4 piece=half0`,
`drafts/crack102_cell4_half0.log`, or
`drafts/swarm129_crack102_cell4h0.md` found; not killed.
Command: `timeout 300 python3 -u drafts/crack102.py 4 0`
Log: `drafts/crack102_cell4_half0.log`
Start 2026-12-22T11:30:35+00:00, end
2026-12-22T11:32:34+00:00, wall 118.9s
(script elapsed 115.7s). Cap timeout 300 frozen, no raise.
No Lean/GHA/git.

RESULT crack102 c19_deg17_w7_abs3 cell=4 piece=half0 c0=-3 c_top=2 tested=31135104 hits=0 raising_hits=0 root_survivors=2612 norm_survivors=2 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2079389312 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=115.7s

Tested exactly 31,135,104 (endpoint cell, 4004x7776).
raising_hits=0 kills exactly cell4 half0 as producer of a
c5+c6=1 generator — not half1, not cell4 whole, not
deg17/w7/|3|. Ceiling unmoved: C19 span 5/6, c5+c6=1
missing, isoUsed=1, kerDimUpper=7, delta_paid=0, closes=0,
GRH=1. H2 open.
licence_evidence=none (single-lane report; no batch
timing claim made here).

## Friction footer
- Slowed by: nothing material; script self-test 10.2s of
  the 115.7s elapsed. Elapsed was above recent ~89-92s
  endpoint half-lanes, consistent with concurrent-lane
  contention (a 0-byte cell4 half1 log existed at pre-run
  check), but no timing/licence claim is made from this
  single lane.
- Guessed: nothing; cell4=(c0,c_top)=(-3,2) and tested
  count confirmed from script header/log price line.
- Rule that would help: briefs naming cell+half should
  grep `cell=<n> piece=` / exact log filename first to
  avoid unrelated-lane noise.
