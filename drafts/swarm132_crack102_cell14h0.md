# swarm132 crack102 cell14 half0

- Repo/branch/head: `~/workspace/goormaghtigh-lean`, `Goormaghtigh.goormaghtigh_conjecture.R1.H2`, `3204691`
- Grep confirm: `drafts/crack102.py` exists; argv exactly `<cell 0..35> <0|1|q0|q1|q2|q3>`; cell14 = `(c0,c_top)=(-1,-1)` interior, per_support=6752, half0 supports=4004, expected tested=27035008. No prior `drafts/crack102_cell14_half0.log`, no prior banked cell14/half0 RESULT found in drafts grep.
- Command (once): `timeout 300 python3 -u drafts/crack102.py 14 0 > drafts/crack102_cell14_half0.log 2>&1`
- Log: `drafts/crack102_cell14_half0.log`
- Wall: 2026-12-22T11:41:15Z to 11:42:54Z; script elapsed=97.7s; shell EXIT:0.

## RESULT+EXIT (verbatim from log)

```
RESULT crack102 c19_deg17_w7_abs3 cell=14 piece=half0 c0=-1 c_top=-1 tested=27035008 hits=0 raising_hits=0 root_survivors=2801 norm_survivors=2 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2083489408 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=97.7s
```

## Interpretation

Bankable kill of exactly cell14 half0 (deg17 w7 |3| present, c0=-1, c_top=-1, supports half0) as producer of a c5+c6=1 raising generator: hits=0, raising_hits=0, tested exact. Does not kill cell14 half1, cell14 whole, deg17, or w7|3| generally. Span stays 5/6; isoUsed=1, kerDimUpper=7, delta_paid=0, closes=0, grh=1. H2 remains open.

## Friction

None material. Note header in crack102.py still says RESULT/EXIT PENDING / target cell15 half0 (construction lane); this lane's banking is in this report + log, header not edited per disjoint scope. Self-test took 7.2s included in elapsed.
