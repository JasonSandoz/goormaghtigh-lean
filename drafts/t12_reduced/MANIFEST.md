# t12 REDUCED recovery MANIFEST (swarm99 execute)

H2 OPEN, delta_paid=0, grh=1. Spec: `drafts/swarm97_t12_reduced_recovery_spec.md`;
preflight: `drafts/swarm98_t12_recovery_preflight.md`.
Executor: swarm99 subagent, 2026-12-21T19:05:05+00:00. Staging: `drafts/t12_reduced/staging_shard<i>`
(home disk, never /tmp), one bundle at a time, deleted only after verified extraction.
Pre-download: `gh run view` on all 16 runs, heavy-slot-log artefact confirmed 16/16.
Disk at start: total=161042399232 used=10831851520 avail=149539606528 bytes (139.3 GiB avail).
Aggregate pins: shards=16 records=148992 primes=148929 candidates=148992 skipped=0 sha_match=16,
intervals contiguous covering (0,2000000] exactly once. Total .gz >50MB = Jason decision before commit (spec S5).

| shard | run | lo | hi | primes | candidates | reduced | slot.log sha256[:12] pin | slot.log full sha256 | slot.log bytes | .gz file | .gz sha256 | .gz bytes | extracted lines | RESULT ok | EXIT | bundle deleted |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 0 | 50859032362 | 0 | 125000 | 11730 | 11635 | 11635 | 846414d28259 | 846414d2825976f551d0f53e2bc431a4e5bebbeb040c37d62bf30ee0a2b78836 | 5468861 | shard00.reduced.txt.gz | 801debc53a3d3128b5928d459630cdad8f8daea573ba80e348620c5c96ba1115 | 908157 | 11635 | 1 | 0 | 1 |
| 1 | 50859041304 | 125000 | 250000 | 10310 | 10198 | 10198 | 258192da581a | 258192da581ad583def9af8ef589e91e70046fb5489bfcf8b6913022ec35431d | 4815922 | shard01.reduced.txt.gz | 3daf8eaf89db64c14ae82d5cb64907c87c22d290f8687149c497ed5aa7e12bd9 | 801448 | 10198 | 1 | 0 | 1 |
| 2 | 50859100746 | 250000 | 375000 | 9860 | 9942 | 9942 | aa025034b7de | aa025034b7dec5f740b0585f2801257b72a17866f8357253c8bd78b7c8a7d0f2 | 4704334 | shard02.reduced.txt.gz | e05773bcc7c9929049cbc9f301c9b775e4238002899435758c39acaae66e03db | 787394 | 9942 | 1 | 0 | 1 |
| 3 | 50859109588 | 375000 | 500000 | 9634 | 9628 | 9628 | 6f5cb7548f89 | 6f5cb7548f8916922a35e22fbdf56c0bcabe42033384c0673322a08901d118a8 | 4558671 | shard03.reduced.txt.gz | 7839e31af46e90d180ab9946c7e1f4b7f9092edfbd90b5573b5700c3306740f0 | 764823 | 9628 | 1 | 0 | 1 |
| 4 | 50859116416 | 500000 | 625000 | 9448 | 9562 | 9562 | 4732141230e2 | 4732141230e241754710fd16bd6a44aa1263c09d4f1ad3c7ba172cc6792c08c3 | 4523782 | shard04.reduced.txt.gz | 220a36e27f4f482cd7d1fbdf8a9fba000b494b40d03c4de4ea7f89444b54d810 | 757403 | 9562 | 1 | 0 | 1 |
| 5 | 50859123149 | 625000 | 750000 | 9252 | 9364 | 9364 | 9489a23cf403 | 9489a23cf403a84f788defd3eabdce1c1dfbc1538fcd65715d50afea8a096347 | 4435650 | shard05.reduced.txt.gz | 0262fed21a828156a269b4396f5adf4531c390a5b0968bf4d4aab4061b85ab6b | 744501 | 9364 | 1 | 0 | 1 |
| 6 | 50859131135 | 750000 | 875000 | 9210 | 9082 | 9082 | d34e7d5b6812 | d34e7d5b68129d81191ff55bab4de81f932aee55a760f3f7a1e11fce209b1ff9 | 4307530 | shard06.reduced.txt.gz | 2e015e1c2f6d3bf8ddc788b0f3cf305fce74b88ac3f46e68a9316b30607fc90c | 725775 | 9082 | 1 | 0 | 1 |
| 7 | 50859137698 | 875000 | 1000000 | 9050 | 9077 | 9077 | f3aacda70b82 | f3aacda70b82d98aab936d8a936d1e46754ac266ee21985c3560df70b5c200b3 | 4300560 | shard07.reduced.txt.gz | 780b0b7e18058ac5fb8b29a1bd42ef0a46e18f3a03f2b3a6c3ea7ff3656dd93d | 723759 | 9077 | 1 | 0 | 1 |
| 8 | 50859145843 | 1000000 | 1125000 | 9021 | 8863 | 8863 | ca5112e9c321 | ca5112e9c3213ef8eaa6d8dfd5d3efebc313a4f1092f52b8816a6635516dd4b0 | 4212019 | shard08.reduced.txt.gz | d4b71ed9d66e868a373f624e28cfeb67897eeb2b75cc119b9208eeaaf97559fc | 707831 | 8863 | 1 | 0 | 1 |
| 9 | 50859153137 | 1125000 | 1250000 | 8950 | 8826 | 8826 | d29713e65348 | d29713e6534823865d7deb0842c4916e20825e5b6af964ece0b551dd4ac4a49f | 4197879 | shard09.reduced.txt.gz | 67e03b1e365415da7f16e07f15afc12af1c8e90f501ebc5fc5f6cef7faec7017 | 706490 | 8826 | 1 | 0 | 1 |
| 10 | 50859050440 | 1250000 | 1375000 | 8844 | 8853 | 8853 | 8d5c2c0a54ca | 8d5c2c0a54ca6e7b50796b923f1b1a0fd2a6e731de04693c600e2d847e365db5 | 4205886 | shard10.reduced.txt.gz | f51c55cfd63b7d09c0f618eddd41b4138c88660ace59581657486a77c4d053c8 | 706545 | 8853 | 1 | 0 | 1 |
| 11 | 50859057753 | 1375000 | 1500000 | 8842 | 8902 | 8902 | 6ed0e489d5d3 | 6ed0e489d5d30244aefc8550e59e4820d8bda262995dd359e1c88a033b9875c8 | 4231461 | shard11.reduced.txt.gz | 9a29a021aeaf6e5c95bb4fd821c412976fd2fce793f12f46b4eb3d2d80b6450e | 710274 | 8902 | 1 | 0 | 1 |
| 12 | 50859065622 | 1500000 | 1625000 | 8730 | 8860 | 8860 | 701e2d32f1b8 | 701e2d32f1b8d8063fc41feeaecbbe9c5336e6f8790be4730432f4adf4ceceba | 4211273 | shard12.reduced.txt.gz | 45f398e6f68623313d7205fcc3894a426fb5ad76eb1aa3c9c044104c767ed81c | 707169 | 8860 | 1 | 0 | 1 |
| 13 | 50859074393 | 1625000 | 1750000 | 8723 | 8665 | 8665 | 7c18b6316fb2 | 7c18b6316fb29a315b84679f232051455b8d657fd4afea79591391c88814a3d7 | 4124387 | shard13.reduced.txt.gz | 774a09429e682395053932fa996344e6b83309782daf259e05a4a920390a2c04 | 696199 | 8665 | 1 | 0 | 1 |
| 14 | 50859083047 | 1750000 | 1875000 | 8683 | 8784 | 8784 | 9327bace573f | 9327bace573f73d14d4278c08e3ccad881fd38a665e0fd70855908429803f0c6 | 4191457 | shard14.reduced.txt.gz | 0ca13e304ef3d6a638201def39e9fbf5527aa2e41268b558ddc7b497a44b886e | 711906 | 8784 | 1 | 0 | 1 |
| 15 | 50859092293 | 1875000 | 2000000 | 8642 | 8751 | 8751 | c1bdd75bf0ae | c1bdd75bf0ae4468bb4078914b0a3199bde30f393f99481012124ac9a1f6bcbf | 4172059 | shard15.reduced.txt.gz | a260bfcec56eebd01ab5153b7f2634d18ebc33d43d9b39d394fb9996b363b473 | 705581 | 8751 | 1 | 0 | 1 |

## Per-shard RESULT lines

```
RESULT t12_reduced_recovery shard=0 run=50859032362 sha12=846414d28259 sha_match=1 reduced=11635 extracted=11635 result_ok=1 exit_ok=1 bundle_deleted=1 delta_paid=0 grh=1
EXIT:0
RESULT t12_reduced_recovery shard=1 run=50859041304 sha12=258192da581a sha_match=1 reduced=10198 extracted=10198 result_ok=1 exit_ok=1 bundle_deleted=1 delta_paid=0 grh=1
EXIT:0
RESULT t12_reduced_recovery shard=2 run=50859100746 sha12=aa025034b7de sha_match=1 reduced=9942 extracted=9942 result_ok=1 exit_ok=1 bundle_deleted=1 delta_paid=0 grh=1
EXIT:0
RESULT t12_reduced_recovery shard=3 run=50859109588 sha12=6f5cb7548f89 sha_match=1 reduced=9628 extracted=9628 result_ok=1 exit_ok=1 bundle_deleted=1 delta_paid=0 grh=1
EXIT:0
RESULT t12_reduced_recovery shard=4 run=50859116416 sha12=4732141230e2 sha_match=1 reduced=9562 extracted=9562 result_ok=1 exit_ok=1 bundle_deleted=1 delta_paid=0 grh=1
EXIT:0
RESULT t12_reduced_recovery shard=5 run=50859123149 sha12=9489a23cf403 sha_match=1 reduced=9364 extracted=9364 result_ok=1 exit_ok=1 bundle_deleted=1 delta_paid=0 grh=1
EXIT:0
RESULT t12_reduced_recovery shard=6 run=50859131135 sha12=d34e7d5b6812 sha_match=1 reduced=9082 extracted=9082 result_ok=1 exit_ok=1 bundle_deleted=1 delta_paid=0 grh=1
EXIT:0
RESULT t12_reduced_recovery shard=7 run=50859137698 sha12=f3aacda70b82 sha_match=1 reduced=9077 extracted=9077 result_ok=1 exit_ok=1 bundle_deleted=1 delta_paid=0 grh=1
EXIT:0
RESULT t12_reduced_recovery shard=8 run=50859145843 sha12=ca5112e9c321 sha_match=1 reduced=8863 extracted=8863 result_ok=1 exit_ok=1 bundle_deleted=1 delta_paid=0 grh=1
EXIT:0
RESULT t12_reduced_recovery shard=9 run=50859153137 sha12=d29713e65348 sha_match=1 reduced=8826 extracted=8826 result_ok=1 exit_ok=1 bundle_deleted=1 delta_paid=0 grh=1
EXIT:0
RESULT t12_reduced_recovery shard=10 run=50859050440 sha12=8d5c2c0a54ca sha_match=1 reduced=8853 extracted=8853 result_ok=1 exit_ok=1 bundle_deleted=1 delta_paid=0 grh=1
EXIT:0
RESULT t12_reduced_recovery shard=11 run=50859057753 sha12=6ed0e489d5d3 sha_match=1 reduced=8902 extracted=8902 result_ok=1 exit_ok=1 bundle_deleted=1 delta_paid=0 grh=1
EXIT:0
RESULT t12_reduced_recovery shard=12 run=50859065622 sha12=701e2d32f1b8 sha_match=1 reduced=8860 extracted=8860 result_ok=1 exit_ok=1 bundle_deleted=1 delta_paid=0 grh=1
EXIT:0
RESULT t12_reduced_recovery shard=13 run=50859074393 sha12=7c18b6316fb2 sha_match=1 reduced=8665 extracted=8665 result_ok=1 exit_ok=1 bundle_deleted=1 delta_paid=0 grh=1
EXIT:0
RESULT t12_reduced_recovery shard=14 run=50859083047 sha12=9327bace573f sha_match=1 reduced=8784 extracted=8784 result_ok=1 exit_ok=1 bundle_deleted=1 delta_paid=0 grh=1
EXIT:0
RESULT t12_reduced_recovery shard=15 run=50859092293 sha12=c1bdd75bf0ae sha_match=1 reduced=8751 extracted=8751 result_ok=1 exit_ok=1 bundle_deleted=1 delta_paid=0 grh=1
EXIT:0
```

## Aggregate

```
RESULT t12_reduced_recovery shards=16 records=148992 primes=148929 skipped=0 sha_match=16 manifest=drafts/t12_reduced/MANIFEST.md delta_paid=0 grh=1
EXIT:0
```

Aggregate check: sum_primes=148929 sum_candidates=148992 sum_reduced=148992 sum_skipped=0 intervals contiguous (0,2000000] sha_match=16/16.
Total .gz bytes=11865255 (11.87 MB); over_50mb=0 (spec S5 Jason gate not triggered).
Conversion stats (spec S2) NOT run in this dispatch; recovery only. delta_paid=0 grh=1.
