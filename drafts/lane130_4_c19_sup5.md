# lane130-4 — C19 sup5 w-deg14 arm 32032 KILLED

**Verdict: KILLED for this arm; not progress.** H2 OPEN,
closes=0, C19 span 5/6 -> 5/6 (recomputed), gap c5+c6=1
still missing, isoUsed=0, kerDim=kerDimUpper=6, GRH=1,
delta_paid=0. Head ba7e9c1 at start and end. Caps frozen
(arm 32032 raw as given, no raise; timeout 300/shard,
4 shards), no R3/Magma/git/commit/push/local-Lean.
Moonshot265 fake-Selmer claim NOT assumed. Owned only
`drafts/lane130_4_c19_sup5.md` + `.py` (script sha256
`1c42aa2cfa9ed47d8dd5bb413e7b46f889def35f747041561bba427cccdbd736`;
shard logs in /tmp only, hashes below).

## Scope (prior artefacts, unambiguous)

lane128_1 killed sparse ternary sup5 w-deg11..13
(union 49,248) and priced sup5 w-deg14 raw
32*C(14,4)=32,032; lane129_1 killed sup6 w-deg11
(29,568) and re-priced sup5 w-deg14 as next sparse step.
This lane runs exactly that arm, nothing wider:
`v=trim([1]+2w)`, `w` ternary, `deg w=14` exactly
(`deg v=15`), `support(w)=5` exactly, `v0=1`, `|v_i|<=2`.
Raw 32,032 asserted in-script.

Disjointness by asserted shape vs killed ledger:
lane128_1 sup5 w-deg11..13 (deg differs), lane129_1 sup6
w-deg11 (support/deg differ), lane128_3 sup2..4
w-deg11..17, ternary dense a=1 through w-deg10, dense
height-2 some `|v_i|=4`, moonshot252 deg v<=8, a>1 arms
v0!=1, 241 E/H/T, moonshot245 denominator nonconstant.
Same-shape overlaps regenerated exactly in-script and
subtracted: moonshot251A excluded_251A=32 (support subset
of positions>=10 forces others exactly {10,11,12,13},
2^5 signs — asserted, real overlap), quad/y^3 pullbacks
excluded_pullback=0 (exact regeneration). Union=32,000
genuinely new v; no killed v retested.

## Method / exact verification

Producer adapted from lane129_1 (shape asserts rewritten,
py_compile + greps before running). Smoke shard 0/50
EXIT:0 first (640 tested, union counts asserted). Then
4 stride shards of 8,000, parallel, all EXIT:0
(53.4/53.3/53.0/52.5s). GP factor v^2-f19 (RESULT token
asserted, never GP exit), factor-degree sum=37 and monic
asserted for every v; every distinct factor exact-verified
u|v^2-f19 by own integer division; phi=c5+c6 via
annihilator functional + FastLocal for small factors
(known-u phi=0 computed, not assumed), big factor
(deg>18) phi by div(X-v)=0 relation; direct
Slice.coords_of_beta recompute on 24 factors/shard
(4 small + 20 big, full kernel coords, phi=c5+c6
asserted). Negative controls asserted every shard:
mutated v breaks divisibility of known deg6 factor;
mutated annihilator [0,0,0,0,1,0] nonzero on a base row
(binding); known hits score phi=0 by direct computation.
Base recomputed exact every shard: base_kernel
[[1,0,1,0,0,0],[1,1,0,0,1,1],[0,0,0,0,1,1],[0,1,1,0,0,0],
[1,0,1,0,0,0],[1,1,0,1,0,0],[1,1,1,1,1,1]], rank 5/6,
annihilator [[0,0,0,0,1,1]], d0=[1,0,1,0,0,0], phi(d0)=0
(crack33 import banner stale isoUsed=1/kerDimUpper=7;
RESULT lines use discharged 0/6). Any raising hit would
have gotten exact division + full coords + span-rank
recompute before any 6/6 claim — none occurred.
Independent check: `INDEPENDENT_CHECK tested=32000=
32032-32 raw32C14_4=32032 raising=0 base_rank=5/6
phi_annihilates_base=1 OK` (re-derived from shard logs).
Shard log sha256 (/tmp): smoke f253980b…, shard0
e8a25301…, shard1 4dd6d2f6…, shard2 f1f01eed…,
shard3 64cbc861… (full hashes in lane report).

## Result

Tested 32,000/32,000 union (32,032 raw − 32 excluded
251A), all nontrivial (v0=1 forces y|v^2-f19), raising=0,
span 5/6 -> 5/6. Per shard distinct u=8,004 = 8,000 big
factors (deg 23..36, phi=0 by relation) + only the 4
known small factors (y, deg4, two deg6), phi=0 computed
directly. No new small factor at all: sup5 sparse ternary
at w-deg14 does not reproduce extra splitting, extending
lane128_1's sup5 collapse through w-deg14. Kill applies
to exactly this arm; remaining priced sparse steps from
prior ledgers: sup6 w-deg12 (50,688 raw), sup5 w-deg15
(43,680 raw = 32*C(15,4)), plus dense height-2 / pullback
/ a=3 arms. Coordinator decision; no cap raise taken.

RESULT lane130_4_c19_sup5 union=32000 tested=32000 nontrivial=32000 raising=0 span=5/6->5/6 verdict=KILLED isoUsed=0 kerDimUpper=6 delta_paid=0 closes=0 grh=1 EXIT:0

## Friction footer
- Trouble: script-generation transform asserted twice
  (replacement-order / docstring lane129 mention) and
  wrote nothing both times; fixed, py_compile + shape
  greps, smoke shard before full run. No other friction.
- Guessed: nothing material — scope was fully priced in
  lane128_1/lane129_1; 251A overlap 32 was predicted by
  formula and asserted against exact regeneration.
- Rule that would help: territory ledger add
  `sparse ternary sup5 wdeg14 raw32032 union32000 KILLED`;
  sup5 now dead through w-deg14, next sparse step is
  sup6 wdeg12 (50,688) or sup5 wdeg15 (43,680), not a
  re-price of sup5 <=14.
