# swarm132 t15-shard1 run

- Repo: `~/workspace/goormaghtigh-lean`, branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2`, head `3204691` at launch.
- Command: `timeout 900 ~/miniforge3/envs/sage/bin/gp -q drafts/bddf_t15_shard1.gp > drafts/bddf_t15_shard1.log 2>&1`
  (`gp` not on PATH; PARI/GP 2.17.4 from miniforge sage env.)
- Wall: 2026-12-22T11:41:26Z → 11:46:25Z (~299s, within 900s cap).

## RESULT + EXIT

```
RESULT bddf_t15_pairing_gp shard=1 lo=62500 hi=125000 primes=5459 candidates=5526 paired=5526 skipped=0 cutoff=1000000 A=58 B_taper=60 ceiling=48.2885 index=49152 elapsed_ms=299429 delta_paid=0 grh=1
EXIT:0
```

- Log: `drafts/bddf_t15_shard1.log` (5532 lines, 3.4M, sha256 `fdaede81887f340dcfbcede76c97acfcb3e084c0f18b982d1b3f669aa0aeed5e`)
- Script sha256: `d1b2398e62d869b43156814074c00c84f8b6e163b9a2e2f4195b0d12db95a707`
- Cross-checks: `grep -c '^PAIRED'` = 5526 = paired=candidates; `grep -c '^SKIP'` = 0 = skipped.
- Stage: `bnfinit_done clgp=1 cyc=[] fu=14 elapsed_ms=51881` (trivial class group as script header assumed; pairing=principal e=0 only).
- Labels unchanged: GRH ambient (`grh=1`), `delta_paid=0`. This shard alone pays nothing toward delta_class; it is one pairing shard (primes (62500,125000]) toward cutoff=1000000.

## Friction

- `gp` not on PATH and `/usr/bin/time` absent: first launch attempt died instantly EXIT:127 (log overwritten by the real run, no data loss). Briefs should spell `~/miniforge3/envs/sage/bin/gp`.
- Memory tight at launch (~834MB available, script parisize=2GB; ~405MB available mid-run) — completed anyway, but parallel shard launches risk OOM/swap thrash; stagger or lower parisize.
- No other friction; heartbeat lines every 2000 primes made progress legible.
