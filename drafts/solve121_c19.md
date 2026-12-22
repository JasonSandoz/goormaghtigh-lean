# solve121 — C19 gap: new v-first/pullback/a>=3/dense union KILLED

**Verdict: KILLED for this union; H2 OPEN, closes=0, span 5/6
unchanged, gap c5+c6=1 still missing, isoUsed=1, kerDimUpper=7,
GRH=1, delta_paid=0.** Not progress. Script
`drafts/solve121_c19.py`, logs `drafts/solve121_c19_shard{0,1,2}.log`
(combined `drafts/solve121_c19.log`, sha256
`47457ffa899bcc8a71cfdfecdd4c10c672449d36336559fb5a48a3e23f3da3dd`).
No Lean, no git, no cap raise.

State correction to brief: deg17 box is 72/72 exhausted (cell35
hits=0, lane121/STATUS fold), not 70/72; (16,8)|2| c0>0 is
lane122's producer, untouched here.

## Search space (exact, new)

Staying in 239/241's splitting shape (odd constant, even higher
coefficients), disjoint union of four arms, C19 only, factor
`v^2-f19` over Z (PARI GP, 4000-v chunks, RESULT asserted):

- DENSE: `v=1+2w`, `w_i in {-2..2}`, deg w<=5, some |w_i|=2 — 14,896
- PULL: `v=1+2w(phi)`, phi in {y^2+y, y^2-y, y^2-1}, w ternary
  deg 5..6; phi=y^3, w ternary deg 4..5 — 6,480 raw
- A79: `v=a+2w`, a in {7,9}, w ternary deg<=7 — 13,122
- A3D8: `v=3+2w`, w ternary deg exactly 8 — 13,122

44 pullback v collapse into the 239 union and were excluded
explicitly in-script; asserted disjoint from 239 union and 241
integer arms C5/T (E by parity, H/H2 by integrality). Union
**47,576 v**, tested in 3 stride shards (15,859/15,859/15,858),
each `timeout 300`, EXIT:0 (119.2s/98.7s/86.8s).

Scoring as 239: phi=c5+c6 via annihilator functional + FastLocal,
big factor (deg>18) phi by div(X-v)=0 relation, every distinct u
exact-verified `u | v^2-f19` by own integer division, direct
`Slice.coords_of_beta` sample validation 30/shard incl. big
factors, base/known-hit phi=0 and mutation controls asserted.

## Result

```
RESULT solve121_c19 shard=0/3 union=47576 shard_size=15859 DENSE=14896 PULL=6480 A79=13122 A3D8=13122 tested=15859 nontrivial=7127 distinct_u=7131 raising=0 span=5/6->5/6 verdict=KILLED isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=119.2s
RESULT solve121_c19 shard=1/3 union=47576 shard_size=15859 DENSE=14896 PULL=6480 A79=13122 A3D8=13122 tested=15859 nontrivial=7140 distinct_u=7144 raising=0 span=5/6->5/6 verdict=KILLED isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=98.7s
RESULT solve121_c19 shard=2/3 union=47576 shard_size=15858 DENSE=14896 PULL=6480 A79=13122 A3D8=13122 tested=15858 nontrivial=7134 distinct_u=7138 raising=0 span=5/6->5/6 verdict=KILLED isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=86.8s
```

Tested total 47,576; nontrivial 21,401 (cross-checks the first
unsharded run's GP count exactly — that run hit timeout 300 in
scoring and banked nothing, hence shards). Structural read:
per shard the only small (deg<=18) distinct factors are the 4
known ones (y, deg4, deg6 x2); everything else is a deg30–36
big factor with phi=0 forced by the relation. Dense height-2 w,
deeper pullback, and constants 7/9 / deg-8 a=3 produce no new
small factor at all, let alone a raising one. This kills exactly
this union as c5+c6 producer; larger deg w ternary (deg9:
39,366 new v), dense deg6, and non-v-first routes remain.

RESULT solve121_c19 union=47576 tested=47576 nontrivial=21401 raising=0 span=5/6->5/6 verdict=KILLED isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1 EXIT:0

## Friction footer
- Slowed by: brief state stale (70/72 vs banked 72/72); parallel
  lane122 (16,8) run + load ~4 made GP ~3x slower than 239's
  rate — unsharded 47,576 timed out at 300s in scoring.
- Guessed: nothing load-bearing; disjointness, partition
  (shard nontrivial sum = unsharded GP count), controls and
  exact division all asserted in-run.
- Rule that would help: v-first lanes over ~20k v must pre-shard
  by stride under current contention, not price from 239's
  uncontended rate.
