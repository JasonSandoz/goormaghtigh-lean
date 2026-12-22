# swarm134 crack102 cell18 half1

Pre-run grep confirm: no `drafts/crack102_cell18_half*.log` existed
(grep exit 2, no banked RESULT+EXIT for cell18); header snapshot in
`drafts/crack102.py` listed cell 18 among remaining cells. Lane not
previously banked, so dispatched as assigned.

Command (once, cap frozen):
`timeout 300 python3 -u drafts/crack102.py 18 1`
Log: `drafts/crack102_cell18_half1.log`
Window: START 2026-12-22T12:04:02Z, END 2026-12-22T12:06:17Z.

## RESULT+EXIT (verbatim from log)

```
RESULT crack102 c19_deg17_w7_abs3 cell=18 piece=half1 c0=1 c_top=-3 tested=31135104 hits=0 raising_hits=0 root_survivors=2887 norm_survivors=6 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2079389312 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=131.8s
EXIT:0 END 2026-12-22T12:06:17Z
```

## Interpretation

Bankable kill of exactly cell18 half1 (c0=1, c_top=-3, endpoint,
tested=31,135,104 exact for a half endpoint lane): hits=0,
raising_hits=0, kill=1. No c5+c6=1 generator in this piece; C19 span
stays 5/6, isoUsed=1, kerDimUpper=7, delta_paid=0, closes=0, grh=1.
Does not kill cell18 half0, cell18 as a whole, deg17, or w7|3|.
H2 remains open.

## Friction

- None material. Exec backgrounded after ~125s (yield cap) and the
  completion arrived via handoff; log itself is complete with
  RESULT+EXIT, no re-run needed. Elapsed 131.8s is within the
  300s cap (and <=200s green band per header timing rules, though
  batch licence verdicts are the monitor's, not this lane's).
