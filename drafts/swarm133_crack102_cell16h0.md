# swarm133 crack102 cell16 half0

Pre-run grep: no banked crack102 RESULT for `cell=16` / `cell16` / `crack102.py 16` in `drafts/*.md`/`*.log` (only crack70/85/97 cell16 kills, different boxes); `drafts/crack102_cell16_half0.log` and this sheet absent before run. Not already killed.

Command: `timeout 300 python3 -u drafts/crack102.py 16 0`
Log: `drafts/crack102_cell16_half0.log`

RESULT crack102 c19_deg17_w7_abs3 cell=16 piece=half0 c0=-1 c_top=2 tested=27035008 hits=0 raising_hits=0 root_survivors=2601 norm_survivors=4 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2083489408 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=139.8s

tested=27035008 exact (interior half, 4004 supports x 6752). No hits, no raising hits; kills exactly cell16 (-1,2) half0 as producer of a c5+c6=1 generator — not half1, not cell16 whole, not deg17/w7/|3|. C19 span remains 5/6, gap c5+c6 unfilled by this piece, isoUsed=1, kerDimUpper=7, delta_paid=0, closes=0, GRH=1. H2 open.

## Friction footer
- Friction: none material; script self-test passed (partition_exact=1 known_hits_survive=1 sparse_eq_brute=1, 11.3s), completed under frozen 300s cap (139.8s; slower than some earlier lanes, presumably parallel-lane contention — a zero-byte `crack102_cell16_half1.log` was present at launch). Exec backgrounded after ~126s despite yield_ms; result recovered via process poll, log intact.
- Guessed: nothing; command and tested count exact as briefed.
- Rule suggestion: none needed; disjoint cell/half partition worked as designed.
