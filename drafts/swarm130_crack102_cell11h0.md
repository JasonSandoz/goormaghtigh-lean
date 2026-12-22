# swarm130 crack102 cell11 half0

Repo `~/workspace/goormaghtigh-lean`, branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2`, HEAD `3204691`.

Pre-run grep: no `crack102.*cell=11`, `crack102_cell11`, `crack102.py 11`, or cell11-half0 record in `drafts/`/`*.md`; no `drafts/crack102_cell11*` log existed — piece not previously killed/banked. (Other scripts' cell11 kills, e.g. crack70/85/97, are different deg/weight boxes.)

Command (once, cap frozen):
`timeout 300 python3 -u drafts/crack102.py 11 0`
Log: `drafts/crack102_cell11_half0.log`

Cell: C19 deg17 w7 coeffs -3..3, |3| present, cell11 `(c0,c_top)=(-2,3)` endpoint, piece half0, supports 4004, per_support 7776.

```
RESULT crack102 c19_deg17_w7_abs3 cell=11 piece=half0 c0=-2 c_top=3 tested=31135104 hits=0 raising_hits=0 root_survivors=2474 norm_survivors=1 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2079389312 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=96.9s
```

Verdict: kill=1 for exactly this piece (cell11 half0) as producer of a c5+c6=1 generator — tested exact 31,135,104, hits=0, raising_hits=0, 2,474 root survivors, 1 norm survivor, 0 exact-norm pass. Not half1, not whole cell11, not deg17/w7|3|. t19 span stays 5/6, c5+c6=1 still missing; delta_paid=0, closes=0, grh=1, isoUsed=1, kerDimUpper=7. No u/v/coords to report.

Friction footer: Clean run, 96.9s script elapsed (100s wall) well under 300s cap; self-test 9.7s of that, steady rate rising to ~323k/s. Broad initial grep was noisy (30k chars, mostly other crack scripts' cell11 / crack102 queue docs) — targeted `crack102.*cell=11|crack102_cell11|crack102.py 11` grep is the right pre-check pattern for remaining lanes. Any future hit remains iso/saturation/Coleman/delta_class-gated.
