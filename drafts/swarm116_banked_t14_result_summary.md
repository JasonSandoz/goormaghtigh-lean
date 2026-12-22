# swarm116 — banked_t14 shard RESULT/EXIT audit

Read-only extraction of RESULT/EXIT lines only from the 32 `drafts/banked_t14_shard{0..31}/slot.log` files. No git/Lean/GHA run; raw logs not copied or committed. SHA-256 is over each full `slot.log` as found.

## Totals

- Shards: 32/32 with exactly one RESULT and one EXIT line; EXIT:0 in 32/32.
- Coverage: lo/hi contiguous=true, 0..5000000 in 156250-wide shards; B0=5000000 in 32/32.
- primes=348510 candidates=348145 paired=348145 skipped=0 (paired==candidates in every shard).
- elapsed_ms sum=4081270 (sum over shards, not wall-clock).
- delta_paid=0 in 32/32 (sum 0); grh=1 in 32/32 (sum 32). So this bank does **not** by itself pay delta_class / remove GRH at t14.
- Total log bytes=202397021.

## Per-shard RESULT/EXIT + sha256

| shard | bytes | sha256(slot.log) | RESULT | EXIT |
|---:|---:|---|---|---|
| 0 | 8147629 | `f4c33b438787099789406532246c5b557a5d2125f97b5d04cf8c9bc72aeeede0` | `RESULT bddf_t14_pairing_gp shard=0 lo=0 hi=156250 primes=14373 candidates=14165 paired=14165 skipped=0 B0=5000000 elapsed_ms=100802 delta_paid=0 grh=1` | `EXIT:0` |
| 1 | 7301974 | `0e7ff8cc54e325971db4bcff6ee62da127efe5b7ac996e169e838e8a1377a364` | `RESULT bddf_t14_pairing_gp shard=1 lo=156250 hi=312500 primes=12616 candidates=12621 paired=12621 skipped=0 B0=5000000 elapsed_ms=130106 delta_paid=0 grh=1` | `EXIT:0` |
| 2 | 7045159 | `75d818bac2c6cb3f75857d523e0c2d1bf4f65077931c5bcf55344d358c5348b1` | `RESULT bddf_t14_pairing_gp shard=2 lo=312500 hi=468750 primes=12139 candidates=12174 paired=12174 skipped=0 B0=5000000 elapsed_ms=133303 delta_paid=0 grh=1` | `EXIT:0` |
| 3 | 6787954 | `757591cc30d6f4a96e258865da8d02e9b55bd5b1c036a8ad81c940c0b56e5243` | `RESULT bddf_t14_pairing_gp shard=3 lo=468750 hi=625000 primes=11855 candidates=11721 paired=11721 skipped=0 B0=5000000 elapsed_ms=161020 delta_paid=0 grh=1` | `EXIT:0` |
| 4 | 6678517 | `b425934d7a57d9faa294ac8714fddaf631a4d8a4b4ba3626b2b7227e356c1e31` | `RESULT bddf_t14_pairing_gp shard=4 lo=625000 hi=781250 primes=11573 candidates=11526 paired=11526 skipped=0 B0=5000000 elapsed_ms=99431 delta_paid=0 grh=1` | `EXIT:0` |
| 5 | 6597217 | `190febdae828e8ee779994c08d33eed87ae1b7b27d184ba2981f6eead0e2a4bd` | `RESULT bddf_t14_pairing_gp shard=5 lo=781250 hi=937500 primes=11447 candidates=11380 paired=11380 skipped=0 B0=5000000 elapsed_ms=128633 delta_paid=0 grh=1` | `EXIT:0` |
| 6 | 6580042 | `77b36d5dc0c50921ac1ceb3bcac477b57b73e35255161dfe5451e5d639137d83` | `RESULT bddf_t14_pairing_gp shard=6 lo=937500 hi=1093750 primes=11259 candidates=11326 paired=11326 skipped=0 B0=5000000 elapsed_ms=99693 delta_paid=0 grh=1` | `EXIT:0` |
| 7 | 6561159 | `b215e779b559b03af70e02d9c03274d267673a428cbe311b7e6d61fe74e90521` | `RESULT bddf_t14_pairing_gp shard=7 lo=1093750 hi=1250000 primes=11204 candidates=11297 paired=11297 skipped=0 B0=5000000 elapsed_ms=105101 delta_paid=0 grh=1` | `EXIT:0` |
| 8 | 6441715 | `2d28f9f964c742671f9e190f55769c82d22e03eb718772817d13a6b5aec7f6de` | `RESULT bddf_t14_pairing_gp shard=8 lo=1250000 hi=1406250 primes=11072 candidates=11078 paired=11078 skipped=0 B0=5000000 elapsed_ms=139630 delta_paid=0 grh=1` | `EXIT:0` |
| 9 | 6440341 | `2662b12d026bff7f923a84d49d5e4a68f97681656893bdc8bb7ac135456b3a5b` | `RESULT bddf_t14_pairing_gp shard=9 lo=1406250 hi=1562500 primes=10998 candidates=11057 paired=11057 skipped=0 B0=5000000 elapsed_ms=120688 delta_paid=0 grh=1` | `EXIT:0` |
| 10 | 6340907 | `fdf19c2553d9e469c990584daff34d7373490ba96397643422e8934236135cc4` | `RESULT bddf_t14_pairing_gp shard=10 lo=1562500 hi=1718750 primes=10903 candidates=10912 paired=10912 skipped=0 B0=5000000 elapsed_ms=118320 delta_paid=0 grh=1` | `EXIT:0` |
| 11 | 6309758 | `d746ebdb0ff1232aa66d7c83bbd784625ae0e3148b8aee85ffbe99e6a9f327e2` | `RESULT bddf_t14_pairing_gp shard=11 lo=1718750 hi=1875000 primes=10849 candidates=10848 paired=10848 skipped=0 B0=5000000 elapsed_ms=158002 delta_paid=0 grh=1` | `EXIT:0` |
| 12 | 6388408 | `f5a368baecbbb385e60391999f3cd421d2fbef8dd27bffb4a1dde8371cd51be9` | `RESULT bddf_t14_pairing_gp shard=12 lo=1875000 hi=2031250 primes=10810 candidates=10978 paired=10978 skipped=0 B0=5000000 elapsed_ms=154006 delta_paid=0 grh=1` | `EXIT:0` |
| 13 | 6269859 | `4739daa06723a6b3b3636088565915ec748e7dab111237013ccd7ae0ff250eb9` | `RESULT bddf_t14_pairing_gp shard=13 lo=2031250 hi=2187500 primes=10721 candidates=10766 paired=10766 skipped=0 B0=5000000 elapsed_ms=100769 delta_paid=0 grh=1` | `EXIT:0` |
| 14 | 6119550 | `908cd970a42223851bb6d10834dcea9c73c2ca9905f34905f4cb640f1adf342a` | `RESULT bddf_t14_pairing_gp shard=14 lo=2187500 hi=2343750 primes=10645 candidates=10522 paired=10522 skipped=0 B0=5000000 elapsed_ms=117294 delta_paid=0 grh=1` | `EXIT:0` |
| 15 | 6169861 | `50cae782301beb151e1fe23a6ac58db5fc6a376cbe83c73f1240f92976485e0a` | `RESULT bddf_t14_pairing_gp shard=15 lo=2343750 hi=2500000 primes=10605 candidates=10607 paired=10607 skipped=0 B0=5000000 elapsed_ms=115372 delta_paid=0 grh=1` | `EXIT:0` |
| 16 | 6144981 | `13019050e82beb72bad2949560e48479651da0b9e52afccb5b9bc6dd41b5cbcb` | `RESULT bddf_t14_pairing_gp shard=16 lo=2500000 hi=2656250 primes=10614 candidates=10549 paired=10549 skipped=0 B0=5000000 elapsed_ms=132201 delta_paid=0 grh=1` | `EXIT:0` |
| 17 | 6176231 | `f2c5a2fd0f3757500e72e977dca57cf0a628326a8a874f765017cda58ab37df9` | `RESULT bddf_t14_pairing_gp shard=17 lo=2656250 hi=2812500 primes=10545 candidates=10616 paired=10616 skipped=0 B0=5000000 elapsed_ms=131141 delta_paid=0 grh=1` | `EXIT:0` |
| 18 | 6044024 | `1c90371ecfb6be8d949f9efe4e8af1e351ef428c0eaf3b601a4d9ad86e41498c` | `RESULT bddf_t14_pairing_gp shard=18 lo=2812500 hi=2968750 primes=10483 candidates=10372 paired=10372 skipped=0 B0=5000000 elapsed_ms=101293 delta_paid=0 grh=1` | `EXIT:0` |
| 19 | 6133279 | `a14ac96fa9325444fa2c4f6c74694c0737c4be1f47b777bac95d763919d372b0` | `RESULT bddf_t14_pairing_gp shard=19 lo=2968750 hi=3125000 primes=10461 candidates=10553 paired=10553 skipped=0 B0=5000000 elapsed_ms=161353 delta_paid=0 grh=1` | `EXIT:0` |
| 20 | 6117464 | `65780c59685567a105a41c3b5c2658fc244443bc09d6b6e2d4cb0524fb176620` | `RESULT bddf_t14_pairing_gp shard=20 lo=3125000 hi=3281250 primes=10495 candidates=10519 paired=10519 skipped=0 B0=5000000 elapsed_ms=119525 delta_paid=0 grh=1` | `EXIT:0` |
| 21 | 6131096 | `5665aeb1f6ea735e86b698f61165eda71beddd20fcb958d8b9d1cdb5181be40f` | `RESULT bddf_t14_pairing_gp shard=21 lo=3281250 hi=3437500 primes=10397 candidates=10509 paired=10509 skipped=0 B0=5000000 elapsed_ms=105749 delta_paid=0 grh=1` | `EXIT:0` |
| 22 | 6020654 | `2c2009e7e86c9e48ddc1afcedeb72fe0ba21ba5d40f9d6d9068849f4bd5922ee` | `RESULT bddf_t14_pairing_gp shard=22 lo=3437500 hi=3593750 primes=10231 candidates=10330 paired=10330 skipped=0 B0=5000000 elapsed_ms=127930 delta_paid=0 grh=1` | `EXIT:0` |
| 23 | 6097591 | `2b1d442e25d836a5d51418f7d513676ed3680b205818f69baa15c591f8c85b36` | `RESULT bddf_t14_pairing_gp shard=23 lo=3593750 hi=3750000 primes=10419 candidates=10460 paired=10460 skipped=0 B0=5000000 elapsed_ms=133303 delta_paid=0 grh=1` | `EXIT:0` |
| 24 | 5981330 | `9e2030dab9cb3b0c75a01afe417814898450b38019b82e9211ddb7aaaaaf56e6` | `RESULT bddf_t14_pairing_gp shard=24 lo=3750000 hi=3906250 primes=10277 candidates=10246 paired=10246 skipped=0 B0=5000000 elapsed_ms=117338 delta_paid=0 grh=1` | `EXIT:0` |
| 25 | 5969982 | `6d8f05a4f81bf806bd445c4b1ba533a976e43bd9c87650f5ac4c12ea18a9f29a` | `RESULT bddf_t14_pairing_gp shard=25 lo=3906250 hi=4062500 primes=10300 candidates=10238 paired=10238 skipped=0 B0=5000000 elapsed_ms=156007 delta_paid=0 grh=1` | `EXIT:0` |
| 26 | 5852402 | `fd9e85fb737228ac3f51fbea29940500a6e7b67142d4c617d38304dbc96415ac` | `RESULT bddf_t14_pairing_gp shard=26 lo=4062500 hi=4218750 primes=10258 candidates=10057 paired=10057 skipped=0 B0=5000000 elapsed_ms=154304 delta_paid=0 grh=1` | `EXIT:0` |
| 27 | 5898891 | `556e22aacceceaf9ba2206a16119453127a4ac1bdc4ae6d361f5b23972e82dba` | `RESULT bddf_t14_pairing_gp shard=27 lo=4218750 hi=4375000 primes=10175 candidates=10133 paired=10133 skipped=0 B0=5000000 elapsed_ms=139187 delta_paid=0 grh=1` | `EXIT:0` |
| 28 | 5990722 | `b8731e677f6aa015e4ea66c276f1c8d32852fddb0d8e459e17b732eefbe9420e` | `RESULT bddf_t14_pairing_gp shard=28 lo=4375000 hi=4531250 primes=10238 candidates=10273 paired=10273 skipped=0 B0=5000000 elapsed_ms=129433 delta_paid=0 grh=1` | `EXIT:0` |
| 29 | 5896644 | `a43a53b85962c0914e713414e94b10afc5f72a45c33f7b8ed17bbd696106f7f7` | `RESULT bddf_t14_pairing_gp shard=29 lo=4531250 hi=4687500 primes=10200 candidates=10130 paired=10130 skipped=0 B0=5000000 elapsed_ms=130198 delta_paid=0 grh=1` | `EXIT:0` |
| 30 | 5825128 | `5220583040ebc1000443f67528480b9f5949733075b40f1424b7cb17638a4128` | `RESULT bddf_t14_pairing_gp shard=30 lo=4687500 hi=4843750 primes=10127 candidates=9994 paired=9994 skipped=0 B0=5000000 elapsed_ms=100980 delta_paid=0 grh=1` | `EXIT:0` |
| 31 | 5936552 | `c9ee9d71f2d1a767f3d66d49090155623b570060ed32374fce0768a006eda405` | `RESULT bddf_t14_pairing_gp shard=31 lo=4843750 hi=5000000 primes=10221 candidates=10188 paired=10188 skipped=0 B0=5000000 elapsed_ms=159158 delta_paid=0 grh=1` | `EXIT:0` |

## Friction footer

- Friction: none material. Logs are ~5.8–8.1 MB each; extracting only RESULT/EXIT + hashing avoids copying ~202 MB of raw logs. Lexicographic sort interleaves shard10 before shard2, so numeric ordering was used explicitly.
