# Delta GHA extract 09:25 PST 2026-12-21

Scope: DELTA ONLY (δ_class). Two runs, artefact `slot.log` authoritative
(bundle carries ~394 stale sibling logs/json — ignored). Acceptance =
EXIT + RESULT in slot.log; missing RESULT = failure.

## 1. Shard calibration t9 — run 50857142544

- Workflow heavy-slot, completed/success, head
  `bdb2b27eb77a504692682b94a0363093e622dd4a`, created 17:23:11Z,
  updated 17:24:04Z.
- kind=gp, target `drafts/delta_shard_t9_cal.gp`, cap 300s (timeout in log).
- slot.log sha256
  `8897ef1cc940ce2add04a4a255e45c13f23ed804d289b2f15136e8f9d44df09e`

```text
START delta_shard_t9 shard=0 lo=2 hi=200000 gp=[2, 17, 3]
stage spot_ok=1 e0=[0]~
RESULT delta_shard_t9 shard=0 lo=2 hi=200000 primes=17984 tested=18472 skip=43314 e0=9206 e1=9266 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=17302
elapsed_seconds: 18
EXIT:0
```

Peak RSS 21,660 kB, wall 17.32s, runner 15Gi/14Gi available, GP 2.17.3.

Reading: calibration shard [2,200000) PASS shape — EXIT:0 + RESULT,
bad=0, spot_ok=1, clgp=2, fu=8 as expected for t9. Rate: 18,472 tested
in 17.3s ≈ 1,068 tested/s on this shard. This is calibration only:
it prices sharding, pays no δ_class, t9 stays GRH-conditional, B9=2,
δ_class≤2 still open. Do not extrapolate linearly to full Phase-1 range
without per-shard rates (prime density / ideal cost grows with p).

## 2. Factor-base doubling t12 — run 50856895105

- Workflow heavy-slot, completed/success, head
  `2501fa6345e08d2d330754d507eb4c289dbea3bd`, created 17:21:53Z,
  updated 17:24:09Z.
- kind=python, target `drafts/delta_factorbase_double.py`,
  args `--run-slot --t 12`, env `DELTA_FB_AUTHORIZED=1`, cap 3900s.
- slot.log sha256
  `43f65702febee0541a1b8ff6547827d5bbc73201027b2d4ee41d757db804fe4e`

```text
RESULT delta_fb_rung t=12 c=0.0 clgp=1 cyc=[] fu=11 reg=88947716976483.406725767866184523584086 hR=88947716976483.406725767866184523584086 ms=875
RESULT delta_fb_rung t=12 c=0.6 clgp=1 cyc=[] fu=11 reg=88947716976483.406725767866184523584086 hR=88947716976483.406725767866184523584086 ms=3740
RESULT delta_fb_rung t=12 c=1.2 clgp=1 cyc=[] fu=11 reg=88947716976483.406725767866184523584086 hR=88947716976483.406725767866184523584086 ms=10479
RESULT delta_fb_rung t=12 c=2.4 clgp=1 cyc=[] fu=11 reg=88947716976483.406725767866184523584086 hR=88947716976483.406725767866184523584086 ms=30299
RESULT delta_factorbase_double t=12 B=2 verdict=STABLE clgp_seq=1,1,1,1 hR_ratio_max=0 rungs=4 delta_paid=0 grh=1 evidence_only=1
elapsed_seconds: 46
EXIT:0
```

Peak RSS 1,882,720 kB, wall 45.76s, GP 2.17.3. (GP stack-size warnings
between rungs are benign, not failures.)

Reading: FB-doubling probe STABLE at t12 — clgp=1, fu=11, hR identical
to all printed digits across c=0.0/0.6/1.2/2.4, hR_ratio_max=0.
No missing-2-class signal at these factor-base sizes. Evidence only
(`evidence_only=1 delta_paid=0 grh=1` in RESULT itself): stability
under doubling does not prove δ_class≤2, t12 stays GRH-conditional,
B12=2 open. Rung cost grows ~3x per doubling (0.9s→3.7s→10.5s→30.3s),
so further rungs price steeply.

## Ceiling whole

Both slots PASS shape (EXIT:0 + RESULT, heads recorded). Neither pays
δ_class: shard cal is pricing, FB-double is stability evidence.
δ_class≤2 at t9/t12 remains open; GRH labels whole.

## Friction footer

- Trouble: artefact bundles carry ~394 stale sibling files; only
  slot.log scored, sha256 pinned above.
- Trouble: none in extraction; both RESULTs present verbatim, no
  false-green (EXIT:0 alone never scored).
- Rule: calibration/evidence RESULTs quoted with delta_paid/evidence
  labels in same sentence, never as δ progress.
- Measure: next delta artefact must be a gate log that moves
  δ_class (certify cert=, BDDF ceiling vs certified prime weight),
  0 new calibration/evidence sheets.
