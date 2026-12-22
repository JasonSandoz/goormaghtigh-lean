# swarm129 crack102 cell10 half0

Pre-check: grepped repo (`drafts/`, `*.md`, excluding `.git`) for `crack102` cell10/half0 patterns — no prior kill/RESULT for cell10 half0 and no `drafts/crack102_cell10_half0.log` existed (only `crack102_cell10_half1.log`, price line only, in flight; cells 1,2,3,7,8,9,15,23 both halves already banked EXIT:0). Proceeded.

Command: `timeout 300 python3 -u drafts/crack102.py 10 0`
Log: `drafts/crack102_cell10_half0.log` (START 2026-12-22T11:30:47+00:00, END 2026-12-22T11:32:40+00:00)

RESULT crack102 c19_deg17_w7_abs3 cell=10 piece=half0 c0=-2 c_top=2 tested=27035008 hits=0 raising_hits=0 root_survivors=2380 norm_survivors=3 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2083489408 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=109.0s

tested=27035008 as specified (interior cell (-2,+2), 4004 supports x 6752 per support). Self-test passed (partition_exact=1 known_hits_survive=1 sparse_eq_brute=1, 14.3s). No hits, no raising hits; this kills exactly cell10 half0 as producer of a c5+c6=1 generator — not half1, not cell10 whole, not deg17/w7/|3|. C19 span remains 5/6, gap c5+c6 unfilled by this cell/half, isoUsed=1, kerDimUpper=7, delta_paid=0, closes=0, GRH=1. H2 open.

## Friction footer
- Friction: minor contention only — ran concurrently with cell10 half1 and cell4 half0/half1 lanes, so elapsed 109.0s vs ~83-95s for earlier less-contended halves; still well under the frozen 300s cap and under the 200s green threshold. First broad `grep crack102` returned ~47k chars of spec hits; a narrow cell10-half0 grep + log listing settled the not-killed check. Log carries script `EXIT:0 elapsed=109.0s` plus appended bare `EXIT:0` from the wrapper.
- Guessed: nothing; command and tested count were exact as briefed.
- Rule suggestion: briefs should name the narrow grep pattern (cell+half) up front to avoid the broad-grep output dump; disjoint cell/half partition otherwise worked as designed.
