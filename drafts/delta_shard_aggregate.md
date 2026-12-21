# Delta t9 certify Phase-1 shard aggregate (2026-12-21)

16/16 shards completed/success on GHA, head `0553fb83eeb4b9dc750e6a7b032e25ac516d0e67`, GP `[2,17,3]`, each `slot.log` EXIT:0 with exactly one RESULT. Ranges partition `[2,47685028]` contiguously (verified lo_{i+1}=hi_i+1, final hi=BOUND). Aggregator: `python3 drafts/delta_certify_shard.py --aggregate <16 slot.logs>`.

```
RESULT delta_certify_shard aggregate_rc=0 tested=2870111 wall_s=215 phase1_shards_complete=1 phase2_owed=1 delta_paid=0
```

Totals: primes=2870354 tested=2870111 skip=7002912 e0=1435211 e1=1434900 bad=0 (e0+e1=tested=2870111); spot_ok=1, clgp=2, fu=8 every shard. Shard elapsed_ms min=116761 max=214977 sum=2736330; max peak RSS=21912 KiB. `skip` = prime ideals above BOUND norm, not tested by design; `tested` = prime ideals norm<=BOUND with `bnfisprincipal(bnf,pr,0)` in {0,1}.

| shard | run | range | primes | tested | skip | e0 | e1 | bad | elapsed_ms | peak RSS KiB | slot.log sha256[:12] |
|---:|---:|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | 50857917212 | [2,2444299] | 179288 | 179739 | 437107 | 90161 | 89578 | 0 | 116761 | 21716 | `b7db7c2c9f1a` |
| 1 | 50857929896 | [2444300,5158362] | 179447 | 179566 | 438452 | 89623 | 89943 | 0 | 157580 | 21380 | `2d3a7b4d900b` |
| 2 | 50857943804 | [5158363,7973350] | 179372 | 179299 | 437904 | 89428 | 89871 | 0 | 194225 | 21592 | `15fb5a6aaa90` |
| 3 | 50857952177 | [7973351,10853720] | 179379 | 179324 | 437271 | 89868 | 89456 | 0 | 195038 | 21488 | `538d582a6f10` |
| 4 | 50857961142 | [10853721,13782632] | 179371 | 179082 | 437809 | 89403 | 89679 | 0 | 161975 | 21368 | `b990f4a49426` |
| 5 | 50857969694 | [13782633,16750185] | 179371 | 178892 | 437369 | 89591 | 89301 | 0 | 172150 | 21632 | `b1f473268f39` |
| 6 | 50857981457 | [16750186,19749843] | 179444 | 179392 | 437956 | 89962 | 89430 | 0 | 199258 | 21344 | `437c4ddc4f88` |
| 7 | 50857990800 | [19749844,22776964] | 179385 | 178963 | 437767 | 89707 | 89256 | 0 | 200224 | 21416 | `abc6f0504a58` |
| 8 | 50858002195 | [22776965,25828083] | 179391 | 179578 | 437992 | 89780 | 89798 | 0 | 158942 | 21912 | `0b134b4c63f7` |
| 9 | 50858012559 | [25828084,28900509] | 179443 | 178790 | 437253 | 89277 | 89513 | 0 | 133034 | 21296 | `1d3b4fd82aa8` |
| 10 | 50858021899 | [28900510,31992095] | 179448 | 179758 | 437512 | 90057 | 89701 | 0 | 138557 | 21504 | `f4f43ff1db3a` |
| 11 | 50858032028 | [31992096,35101088] | 179197 | 179179 | 437632 | 89440 | 89739 | 0 | 205716 | 21712 | `bd52729b3179` |
| 12 | 50858043141 | [35101089,38226026] | 179459 | 179981 | 438029 | 89696 | 90285 | 0 | 160518 | 21812 | `d1d4451a4676` |
| 13 | 50858054041 | [38226027,41365677] | 179604 | 179886 | 437937 | 89901 | 89985 | 0 | 160928 | 21680 | `3788cf8c4088` |
| 14 | 50858063156 | [41365678,44518982] | 179202 | 179497 | 436961 | 89823 | 89674 | 0 | 214977 | 21500 | `e1a6c64d8f0c` |
| 15 | 50858072405 | [44518983,47685028] | 179553 | 179185 | 437961 | 89494 | 89691 | 0 | 166447 | 21396 | `0fa5bf900186` |

Verbatim shard RESULTs (banked slot.logs `drafts/banked_20261221_delta_shard_t9_sNN_<run>.log`):

```
RESULT delta_shard_t9 shard=0 lo=2 hi=2444299 primes=179288 tested=179739 skip=437107 e0=90161 e1=89578 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=116761
RESULT delta_shard_t9 shard=1 lo=2444300 hi=5158362 primes=179447 tested=179566 skip=438452 e0=89623 e1=89943 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=157580
RESULT delta_shard_t9 shard=2 lo=5158363 hi=7973350 primes=179372 tested=179299 skip=437904 e0=89428 e1=89871 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=194225
RESULT delta_shard_t9 shard=3 lo=7973351 hi=10853720 primes=179379 tested=179324 skip=437271 e0=89868 e1=89456 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=195038
RESULT delta_shard_t9 shard=4 lo=10853721 hi=13782632 primes=179371 tested=179082 skip=437809 e0=89403 e1=89679 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=161975
RESULT delta_shard_t9 shard=5 lo=13782633 hi=16750185 primes=179371 tested=178892 skip=437369 e0=89591 e1=89301 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=172150
RESULT delta_shard_t9 shard=6 lo=16750186 hi=19749843 primes=179444 tested=179392 skip=437956 e0=89962 e1=89430 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=199258
RESULT delta_shard_t9 shard=7 lo=19749844 hi=22776964 primes=179385 tested=178963 skip=437767 e0=89707 e1=89256 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=200224
RESULT delta_shard_t9 shard=8 lo=22776965 hi=25828083 primes=179391 tested=179578 skip=437992 e0=89780 e1=89798 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=158942
RESULT delta_shard_t9 shard=9 lo=25828084 hi=28900509 primes=179443 tested=178790 skip=437253 e0=89277 e1=89513 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=133034
RESULT delta_shard_t9 shard=10 lo=28900510 hi=31992095 primes=179448 tested=179758 skip=437512 e0=90057 e1=89701 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=138557
RESULT delta_shard_t9 shard=11 lo=31992096 hi=35101088 primes=179197 tested=179179 skip=437632 e0=89440 e1=89739 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=205716
RESULT delta_shard_t9 shard=12 lo=35101089 hi=38226026 primes=179459 tested=179981 skip=438029 e0=89696 e1=90285 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=160518
RESULT delta_shard_t9 shard=13 lo=38226027 hi=41365677 primes=179604 tested=179886 skip=437937 e0=89901 e1=89985 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=160928
RESULT delta_shard_t9 shard=14 lo=41365678 hi=44518982 primes=179202 tested=179497 skip=436961 e0=89823 e1=89674 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=214977
RESULT delta_shard_t9 shard=15 lo=44518983 hi=47685028 primes=179553 tested=179185 skip=437961 e0=89494 e1=89691 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=166447
```

**Ceiling whole:** Phase-1 prime-ideal test complete over the full Zimmert bound with bad=0 — every tested prime ideal's class lies in the computed factor-base group. Shard union is **not** `cert=1`: Phase 2 (units/relations) is still owed, `delta_paid=0`, t9 remains GRH-conditional with B=2 open, closes no curve/leaf. Next artefact: Phase-2 / single-run certify verdict (cap1800 run) scored against this Phase-1 completion, not another shard sheet.

Friction footer: artefact bundles carry ~5.7MB stale sibling logs each — extracted `slot.log` only via artifact zip, serially, sha256 per row, banked logs in-tree, /tmp copies removed. Measure next delta artefact by Phase-2/cert RESULT, 0 new shard aggregates.
