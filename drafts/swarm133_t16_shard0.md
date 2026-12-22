# swarm133 t16-shard0 — local GP run TIMEOUT at cap 900 (EXIT:124, no RESULT)

Date: 2026-12-22. Shard 0 of 32 from `drafts/swarm132_t16_emit.md`
(lo=0 hi=187500, cutoff=6000000, index=32768, A=65 B_taper=60
ceiling=55.9937, W_S=9.1879288114). Ran shard 0 only, locally,
no git/GHA/Lean, cap frozen at 900 s (no raise, no rerun).
Labels whole: delta_paid=0, poitou_owed=1, grh=1, certified=0,
closes=0. Partial log is NOT verifier-usable: no RESULT line,
range incomplete, shard counts 0/32 done.

## Run

Command:
`timeout 900 ~/miniforge3/envs/sage/bin/gp -q drafts/bddf_t16_shard0.gp > drafts/bddf_t16_shard0.log 2>&1`
then `EXIT:$?` appended to log. Wall 900 s, killed by timeout.

Shard sha256 `a0fa9f3145e1b5dd82da5e36518c3fdb6be703650fb61ba457158c09e35a7364`
matches swarm132 emit k0 exactly.
Log `drafts/bddf_t16_shard0.log`: 15563 lines, 10469093 bytes,
sha256 `0aadacc59ee70ddae09712a18b43d7e3e9fa0a3fe2fded885a6017bb375fa2be`.

Verbatim key lines:

```
START bddf_t16_pairing_gp shard=0 lo=0 hi=187500 gp=[2, 17, 4]
stage bnfinit_done clgp=1 cyc=[] fu=15 elapsed_ms=138491
heartbeat shard=0 p=17431 cand=1932 paired=1932 skip=0 elapsed_ms=270886
heartbeat shard=0 p=37871 cand=3928 paired=3928 skip=0 elapsed_ms=423591
heartbeat shard=0 p=59399 cand=5998 paired=5998 skip=0 elapsed_ms=502610
heartbeat shard=0 p=81869 cand=8004 paired=8004 skip=0 elapsed_ms=584617
heartbeat shard=0 p=104779 cand=10037 paired=10037 skip=0 elapsed_ms=666709
heartbeat shard=0 p=128237 cand=12047 paired=12047 skip=0 elapsed_ms=752015
heartbeat shard=0 p=151771 cand=13995 paired=13995 skip=0 elapsed_ms=834097
EXIT:124
```

Counts cross-checked on disk: `grep -c '^PAIRED'` = 15552,
`grep -c '^SKIP'` = 0, no RESULT, no ABORT (clgp=1, cyc=[],
fu=15 as asserted). Last PAIRED p=170707, i.e. 91.04% of the
p-range; remaining range (170707, 187500], est. ~1530 candidates
by p-fraction scaling (est. total ~17082), ~64 s at the solo
rate below. So this shard missed the cap by roughly a minute,
not by a factor.

## Why it missed: contention, not shard width

Launched 11:47:16 UTC with ~442 MiB available; two sibling GP
lanes (`bddf_t15_shard2`, `bddf_t15_shard3`) ran concurrently on
the 1.5-CPU / balloon-tight host until ~11:55. Candidate rate:
13.1 cand/s over elapsed 271–424 s (contended), then
23.6–26.2 cand/s solo (heartbeats 503–834 s). bnfinit alone took
138.5 s contended. A truly solo local rerun, or a GHA slot,
prices at roughly 760–840 s — inside cap 900 — but that is an
estimate from the solo heartbeat rate, not a run; rerun/slot
choice is parent's, cap unchanged either way. Do NOT dispatch
the remaining 31 t16 shards 3-wide locally at this width: at
contended rate each prices >1100 s. One local GP at a time, or
GHA parallel per-target.

## Next

Rerun shard 0 solo-local or on GHA (shards still untracked —
push before dispatch, require RESULT+EXIT in slot.log), same
for shards 1..31, then
`python3 drafts/bddf_t16_shards.py --t 16 --index 32768 --verify-log <32 logs>`
for the deduped margin (acceptance >= +1.0, priced +2.2168 per
swarm132). delta_paid stays 0 until Poitou formalisation/Lean
consumption. No Jason decision owed (no cap raise needed if run
solo/GHA; a raise is only needed if parent insists on local
parallel GP).

RESULT swarm133_t16_shard0 shard=0 lo=0 hi=187500 timeout=1 last_paired_p=170707 paired_partial=15552 skipped=0 result_line=0 cutoff=6000000 A=65 B_taper=60 ceiling=55.9937 index=32768 bnfinit_ms=138491 wall_s=900 cap_s=900 log=drafts/bddf_t16_shard0.log log_lines=15563 log_bytes=10469093 gp_run=1 gha=0 lean=0 git=0 delta_paid=0 poitou_owed=1 grh=1 certified=0 closes=0
EXIT:124

## Friction footer

- Trouble: first launch attempt used `/usr/bin/time -v`, absent
  on this host — EXIT:127 in 18 ms, gp never ran, log overwritten
  by the real run. Rule: no `/usr/bin/time` in briefs/scripts
  here; use shell timing or heartbeat elapsed_ms.
- Trouble: "memory tight stagger if needed" was not actionable
  as stated — no stagger slot/queue exists, and 3 GP lanes
  (t15 shard2/3 + this) self-launched simultaneously, halving
  cand/s and pushing a ~800 s solo shard past cap 900. Rule:
  local GP lanes need an explicit 1-at-a-time token (or GHA);
  stagger advice without a mechanism does not stagger.
- Measure: t16 shard width 187500 prices ~760–840 s solo
  (bnfinit contended 138 s + pairing at ~24 cand/s solo,
  ~17082 est. candidates); 900 s cap is adequate solo/GHA,
  inadequate under local parallelism. Heartbeats every 2000
  primes made the miss diagnosable mid-run — keep them.
