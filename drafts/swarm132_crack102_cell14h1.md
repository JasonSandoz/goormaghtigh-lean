# swarm132 crack102 cell14 half1

Repo HEAD at launch: `3204691`.

Grep confirm (pre-run): `grep -R -n "crack102.*cell=14.*piece=half1|cell14.*half1|cell14_half1|cell14h1" drafts/ --include='*.md' --include='*.log' --include='*.py'` returned no hits; neither `drafts/crack102_cell14_half1.log` nor this report existed. `drafts/crack102.py` header confirms argv `<cell 0..35> <0|1|q0|q1|q2|q3>`, cell14 is an interior cell, half = 4,004 supports, expected tested = 27,035,008 (= 4004 x 6,752).

Command (once, cap frozen):

```sh
timeout 300 python3 -u drafts/crack102.py 14 1 > drafts/crack102_cell14_half1.log 2>&1
```

Log: `drafts/crack102_cell14_half1.log`. Outer exit 0, wall 108s.

Executing line: `cell14=(-1, -1) piece=half1 supports=4004 per_support=6752 count=27035008 deferred_count=2083489408`; self-test `partition_exact=1 known_hits_survive=1 sparse_eq_brute=1`.

## RESULT+EXIT (verbatim from log)

```
RESULT crack102 c19_deg17_w7_abs3 cell=14 piece=half1 c0=-1 c_top=-1 tested=27035008 hits=0 raising_hits=0 root_survivors=2812 norm_survivors=1 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2083489408 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=106.0s
```

## Interpretation

Bankable lane: EXIT:0, tested exact (27,035,008), raising_hits=0, kill=1 for exactly this piece — cell14 (c0=-1, c_top=-1) half1 of C19 deg17 w7 |3|-present is killed as a producer of a c5+c6=1 generator. Not cell14 whole, not deg17 w7|3| whole. Span stays 5/6; ceiling unchanged (isoUsed=1, kerDimUpper=7, delta_paid=0, closes=0, grh=1). H2 open.

## Friction

- None blocking. Pre-existing dirty `drafts/__pycache__/` entries in git status were present before launch and untouched. `drafts/crack102.py` header RESULT banking not done in this lane (concurrent lanes share the file; this report + log are the banked artefacts) — integrator should fold RESULT lines into header/queue accounting.
