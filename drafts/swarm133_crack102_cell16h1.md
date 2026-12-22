# swarm133 crack102 cell16 half1

Command (timeout 300 frozen):
`timeout 300 python3 -u drafts/crack102.py 16 1`
Log: `drafts/crack102_cell16_half1.log`

Pre-run grep: no banked RESULT+EXIT for cell16/half1 found in drafts/*.md|*.log (only unrelated matches); log/report files absent before run. Script header confirmed: C19 deg17 w7 coeffs -3..3, |3| present, (c0,c_top) cell partition; cell16 = (c0,c_top)=(-1,2), interior, expected half tested = 4004*6752 = 27,035,008.

## RESULT+EXIT (verbatim from log)

```
RESULT crack102 c19_deg17_w7_abs3 cell=16 piece=half1 c0=-1 c_top=2 tested=27035008 hits=0 raising_hits=0 root_survivors=2553 norm_survivors=2 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2083489408 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=132.4s
```

Shell wrapper also appended `EXIT:0 elapsed=136s` to the log (wall incl. startup).

## Interpretation

- kill=1 for this lane only: cell16 half1 (27,035,008 tested, exact expected count) has hits=0, raising_hits=0.
- No span movement: t19_span=5/6->5/6, c5+c6=1 still missing; isoUsed=1, kerDimUpper=7, delta_paid=0, closes=0, grh=1. H2 remains open; this does not close C19.
- deferred=2,083,489,408 of the 2,110,524,416 box remains untested by this lane (deferred != killed).
- Self-test in log: partition_exact=1 known_hits_survive=1 sparse_eq_brute=1.

## Friction

- None material. Exec backgrounded after ~126s (yield cap 120s despite yield_ms request); completion delivered automatically, no rerun needed. Log carries both script EXIT line and shell wrapper EXIT line — quote the script one (132.4s) as canonical.
