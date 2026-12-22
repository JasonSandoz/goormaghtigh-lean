# swarm133 t15 shard3

Command (repo `~/workspace/goormaghtigh-lean`, head `3204691` at launch):

```sh
timeout 900 ~/miniforge3/envs/sage/bin/gp -q drafts/bddf_t15_shard3.gp > drafts/bddf_t15_shard3.log 2>&1
```

## RESULT + EXIT

```
START bddf_t15_pairing_gp shard=3 lo=187500 hi=250000 gp=[2, 17, 4]
stage bnfinit_done clgp=1 cyc=[] fu=14 elapsed_ms=42085
RESULT bddf_t15_pairing_gp shard=3 lo=187500 hi=250000 primes=5080 candidates=5083 paired=5083 skipped=0 cutoff=1000000 A=58 B_taper=60 ceiling=48.2885 index=49152 elapsed_ms=421495 delta_paid=0 grh=1
EXIT:0 elapsed_s:422
```

- All 5083 candidates paired (`^PAIRED` count 5083), 0 skipped (`^SKIP` count 0), over 5080 primes in (187500, 250000].
- Log: `drafts/bddf_t15_shard3.log`, 5090 lines, 3273566 bytes.
- sha256: script `9af13a658214ea4af8ffd78ef8f8792a1c0de49988b339b9f83f2a9b72999217`, log `53f1b003e72f03277933f2770dfe57d62427644f73e09f379676da200f4158a6`.
- Labels unchanged from script: GRH ambient (`grh=1`), `delta_paid=0`; this run alone does not pay delta_class. No commit/push made in this lane.

## Friction

- None blocking. Run backgrounded after ~127s (exec foreground cap) and completed at 422s, well inside the 900s timeout; bnfinit took ~42s of it. Some `alpha=` witnesses are very large (coefficients up to ~10^12), so downstream parsing/verification should stream the 3.3MB log rather than load witnesses wholesale.
