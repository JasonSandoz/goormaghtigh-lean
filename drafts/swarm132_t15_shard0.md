# swarm132 t15-shard0-run — local GP run PASS, all candidates paired

Date: 2026-12-22. Read `drafts/swarm131_t15_emit.md` (16 shards
emitted UNRUN, cutoff 1e6, index=49152, A=58 B_taper=60
ceiling=48.2885, W_S=6.1000125633). Ran shard 0 only, locally,
no git/GHA/Lean. Labels whole: delta_paid=0, poitou_owed=1,
grh=1, certified=0, closes=0. This is 1/16 shard input to the
t15 verifier, not a margin/certificate by itself.

## Run

Command (gp not on PATH; miniforge sage env, GP/PARI 2.17.4):
`timeout 900 ~/miniforge3/envs/sage/bin/gp -q drafts/bddf_t15_shard0.gp > drafts/bddf_t15_shard0.log 2>&1`
then `EXIT:$?` appended to log. Wall 296 s (< 900 cap, no raise).

Shard sha256 `3e380a1969046c2208fd7cb10de3d4a176ecf0a92d3e104d364a54883ae97d85`
matches swarm131 emit k0 exactly.
Log `drafts/bddf_t15_shard0.log`: 6285 lines, 4008608 bytes,
sha256 `a6d54d55e574fe9a78fed6c1e67b9a3446de8c5a9035667397ec9553e028aac5`.

Verbatim key lines:

```
START bddf_t15_pairing_gp shard=0 lo=0 hi=62500 gp=[2, 17, 4]
stage bnfinit_done clgp=1 cyc=[] fu=14 elapsed_ms=52287
RESULT bddf_t15_pairing_gp shard=0 lo=0 hi=62500 primes=6273 candidates=6277 paired=6277 skipped=0 cutoff=1000000 A=58 B_taper=60 ceiling=48.2885 index=49152 elapsed_ms=295447 delta_paid=0 grh=1
EXIT:0
```

Counts cross-checked on disk: `grep -c '^PAIRED'` = 6277 =
candidates = paired; `grep -c '^SKIP'` = 0 = skipped. No ABORT
(clgp=1, cyc=[], fu=14 as asserted). Primes 6273 = primes in
(0,62500] minus S={2,3}. Heartbeats at np=2000/4000/6000 all
paired=cand, skip=0.

## Next

Shards 1..15 same local/GHA treatment, then
`python3 drafts/bddf_t15_shards.py --t 15 --index 49152 --verify-log <16 logs>`
for deduped margin (acceptance >= +1.0, priced +2.4861 per
swarm131). delta_paid stays 0 until Poitou formalisation/Lean
consumption. No Jason decision owed.

RESULT swarm132_t15_shard0 shard=0 lo=0 hi=62500 primes=6273 candidates=6277 paired=6277 skipped=0 cutoff=1000000 A=58 B_taper=60 ceiling=48.2885 index=49152 bnfinit_ms=52287 elapsed_ms=295447 wall_s=296 cap_s=900 log=drafts/bddf_t15_shard0.log log_lines=6285 log_bytes=4008608 gp_run=1 gha=0 lean=0 git=0 delta_paid=0 poitou_owed=1 grh=1 certified=0 closes=0
EXIT:0

## Friction footer

- Trouble: `gp` not on PATH (`command not found`); located at
  `~/miniforge3/envs/sage/bin/gp` via prior drafts grep. Briefs
  saying bare `gp -q` cost a lookup each lane. Rule: gp briefs
  state full path `~/miniforge3/envs/sage/bin/gp`.
- Trouble: exec yield caps at 120 s, so a 296 s run backgrounds;
  interim status sent, completion delivered async. Fine, but
  brief should expect backgrounding for any shard >120 s.
- Measure: shard0 296 s wall locally (bnfinit 52 s of it) under
  heavy parallel load / tight memory (~0.7 GB free at launch);
  900 s cap comfortable for remaining shards at this width.
