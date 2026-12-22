# swarm127 crack102-Q5

Command: `timeout 300 python3 -u drafts/crack102.py 8 0`
Log: `drafts/crack102_cell8_half0.log`

RESULT crack102 c19_deg17_w7_abs3 cell=8 piece=half0 c0=-2 c_top=-1 tested=27035008 hits=0 raising_hits=0 root_survivors=2673 norm_survivors=3 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2083489408 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=84.4s

tested=27035008 as specified. No hits, no raising hits; this kills exactly cell8 half0 as producer of a c5+c6=1 generator — not half1, not cell8 whole, not deg17/w7/|3|. C19 span remains 5/6, gap c5+c6 unfilled by this cell/half, isoUsed=1, kerDimUpper=7, delta_paid=0, closes=0, GRH=1. H2 open.

## Friction footer
- Friction: none material; script self-test passed (partition_exact=1 known_hits_survive=1 sparse_eq_brute=1, 10.0s), completed well under the frozen 300s cap (84.4s elapsed). Log carries script `EXIT:0 elapsed=84.4s` plus appended bare `EXIT:0` from the wrapper.
- Guessed: nothing; command and tested count were exact as briefed.
- Rule suggestion: none needed; disjoint cell/half partition worked as designed.
