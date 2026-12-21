# swarm90 shards — runs 50857981457..50858072405

Date: 2026-12-21. Checked 17:29–17:33 UTC (09:29–09:33 PST) via light
`gh` reads only. No Lean/git/heavy/dispatch. Scope: ONLY this file.
Repo: JasonSandoz/goormaghtigh-lean, workflow `heavy-slot`, kind `gp`.

## Verdict

Exactly 10 runs in the inclusive range — they are t9 delta-certify
Phase-1 shards s06..s15 (`drafts/delta_shard_t9_s{06..15}.gp`,
manifest `drafts/delta_shard_t9_manifest.json`, bound 47685028).
**All 10 completed / success, EXIT:0, bad=0, spot_ok=1, clgp=2, fu=8.**
At first poll (17:29Z) all 10 were `in_progress` (dispatched
17:27:34–17:28:03Z); by 17:33:10Z all 10 were completed success.

Caveat (from shard header + manifest): shard complete != cert=1;
Phase 2 owed; `delta_paid=0`. This range alone does NOT cover the
full bound — s00..s05 ([2, 16750185], runs before this range) are
outside this scope and were not checked here.

## Runs (target confirmed from each completed log's `target ok:` line)

| run id | shard / target | status | RESULT (verbatim fields) |
|---|---|---|---|
| 50857981457 | s06 `drafts/delta_shard_t9_s06.gp` | completed success | `RESULT delta_shard_t9 shard=6 lo=16750186 hi=19749843 primes=179444 tested=179392 skip=437956 e0=89962 e1=89430 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=199258` |
| 50857990800 | s07 `drafts/delta_shard_t9_s07.gp` | completed success | `RESULT delta_shard_t9 shard=7 lo=19749844 hi=22776964 primes=179385 tested=178963 skip=437767 e0=89707 e1=89256 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=200224` |
| 50858002195 | s08 `drafts/delta_shard_t9_s08.gp` | completed success | `RESULT delta_shard_t9 shard=8 lo=22776965 hi=25828083 primes=179391 tested=179578 skip=437992 e0=89780 e1=89798 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=158942` |
| 50858012559 | s09 `drafts/delta_shard_t9_s09.gp` | completed success | `RESULT delta_shard_t9 shard=9 lo=25828084 hi=28900509 primes=179443 tested=178790 skip=437253 e0=89277 e1=89513 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=133034` |
| 50858021899 | s10 `drafts/delta_shard_t9_s10.gp` | completed success | `RESULT delta_shard_t9 shard=10 lo=28900510 hi=31992095 primes=179448 tested=179758 skip=437512 e0=90057 e1=89701 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=138557` |
| 50858032028 | s11 `drafts/delta_shard_t9_s11.gp` | completed success | `RESULT delta_shard_t9 shard=11 lo=31992096 hi=35101088 primes=179197 tested=179179 skip=437632 e0=89440 e1=89739 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=205716` |
| 50858043141 | s12 `drafts/delta_shard_t9_s12.gp` | completed success | `RESULT delta_shard_t9 shard=12 lo=35101089 hi=38226026 primes=179459 tested=179981 skip=438029 e0=89696 e1=90285 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=160518` |
| 50858054041 | s13 `drafts/delta_shard_t9_s13.gp` | completed success | `RESULT delta_shard_t9 shard=13 lo=38226027 hi=41365677 primes=179604 tested=179886 skip=437937 e0=89901 e1=89985 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=160928` |
| 50858063156 | s14 `drafts/delta_shard_t9_s14.gp` | completed success | `RESULT delta_shard_t9 shard=14 lo=41365678 hi=44518982 primes=179202 tested=179497 skip=436961 e0=89823 e1=89674 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=214977` |
| 50858072405 | s15 `drafts/delta_shard_t9_s15.gp` | completed success | `RESULT delta_shard_t9 shard=15 lo=44518983 hi=47685028 primes=179553 tested=179185 skip=437961 e0=89494 e1=89691 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=166447` |

## Union coverage

- Ranges are pairwise contiguous: each `hi+1` = next shard's `lo`
  (verified arithmetically), and match the manifest ranges for
  shards 6..15 exactly. No gaps, no overlaps.
- Union of these 10 = **[16750186, 47685028]** (width 30,934,843),
  i.e. the top 10/16 of the planned [2, 47685028] sweep, ending
  exactly at bound=47685028.
- Totals over the 10: primes=1,794,126; tested=1,794,209;
  skip=4,377,000; e0=897,137; e1=897,072; bad=0.
  (`tested` counts prime ideals with norm<=bound, `skip` those with
  norm>bound, so tested can exceed primes — e.g. s10, s12.)

## Vacuous check — PASS, non-vacuous

- Every shard: tested ≈179k (>0 by five orders), e0 and e1 both
  ≈89–90k (neither class empty), bad=0, spot_ok=1, clgp=2, fu=8,
  elapsed_ms 133k–215k, EXIT:0. Not an empty-loop / early-return pass:
  the ABORT branches (clgp/fu mismatch, spot fail) would print a
  different RESULT and did not fire.
- Internal consistency: e0+e1 = tested for all 10 shards (verified).
- lo/hi in each RESULT match the manifest and the shard file header,
  so no shard silently ran a different (e.g. empty) range.

FOLD: `gh run list` shows only displayTitle `heavy-slot` — target is
invisible until a run completes and its log's `target ok:` line can be
grepped; in-progress shard identity had to be inferred from dispatch
order + manifest (later confirmed for all 10). Log grep must drop the
ANSI script-echo lines and the tail-50 RESULT duplicate. Status is a
moving target at this shard size (~2–3.5 min slot): timestamp every
poll, and re-poll once before reporting `in_progress` as final.
