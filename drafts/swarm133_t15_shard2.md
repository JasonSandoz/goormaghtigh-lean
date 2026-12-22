# swarm133 t15-shard2

Command (repo `~/workspace/goormaghtigh-lean`, head `3204691` at launch):

```
timeout 900 ~/miniforge3/envs/sage/bin/gp -q drafts/bddf_t15_shard2.gp > drafts/bddf_t15_shard2.log 2>&1
```

Log: `drafts/bddf_t15_shard2.log` (5227 lines, 3.3M, sha256 prefix `5201d8f2603c12e4`),
2026-12-22T11:47:08Z–11:54:20Z, GP 2.17.4.

Paired RESULT+EXIT (verbatim from log tail):

```
stage bnfinit_done clgp=1 cyc=[] fu=14 elapsed_ms=48167
RESULT bddf_t15_pairing_gp shard=2 lo=125000 hi=187500 primes=5230 candidates=5218 paired=5218 skipped=0 cutoff=1000000 A=58 B_taper=60 ceiling=48.2885 index=49152 elapsed_ms=431378 delta_paid=0 grh=1
EXIT:0
```

Independent recount: `grep -c '^PAIRED' = 5218`, `grep -c '^SKIP' = 0` — matches
RESULT candidates=paired=5218, skipped=0. All degree-1 prime factors in
(125000,187500] paired principal e=0 with explicit alpha witness in log.

Labels unchanged: GRH ambient (grh=1), delta_class<=5 OPEN, delta_paid=0.
This shard alone pays nothing; it is one pairing shard toward the t15 BDDF
assembly (other shards / scorer / formalisation still owed by parent lanes).

## Friction

- None in the script: bnfinit 48s, full shard 431s, well inside timeout 900.
- Exec yield cap (120s) backgrounds long GP runs; heartbeats in-log
  (every 2000 primes) made progress auditable without tailing PAIRED lines.
  Keep heartbeat + RESULT/EXIT pairing in shard generators.
- Log is 3.3M of alpha witnesses — do not paste; grep RESULT/PAIRED counts.
