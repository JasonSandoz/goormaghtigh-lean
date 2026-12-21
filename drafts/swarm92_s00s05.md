# swarm92 3/10 — t9 shards s00–s05: dispatched, complete, union [2,16750185]

Date: 2026-12-21 (~09:36 PST). Scope ONLY this file. No Lean/git/heavy/
dispatch; light `gh run view` (6 runs) + banked logs + manifest only.
Repo JasonSandoz/goormaghtigh-lean, workflow `heavy-slot`, kind `gp`,
head `0553fb83eeb4b9dc750e6a7b032e25ac516d0e67` (all six, gh + log).

## Verdict

**Yes — dispatched, all 6 completed/success, nothing owed for s00–s05.**
This closes the gap `drafts/swarm90_shards.md` left explicitly unchecked
(s06–s15 only, union [16750186,47685028]). Together s00–s15 partition
[2,47685028]; see ceiling below — Phase-1 only, `delta_paid=0`.

| shard | run id | created→updated (UTC) | range | RESULT (verbatim) |
|---|---|---|---|---|
| s00 | 50857917212 | 17:27:13→17:29:45Z | [2,2444299] | `RESULT delta_shard_t9 shard=0 lo=2 hi=2444299 primes=179288 tested=179739 skip=437107 e0=90161 e1=89578 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=116761` |
| s01 | 50857929896 | 17:27:17→17:30:41Z | [2444300,5158362] | `RESULT delta_shard_t9 shard=1 lo=2444300 hi=5158362 primes=179447 tested=179566 skip=438452 e0=89623 e1=89943 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=157580` |
| s02 | 50857943804 | 17:27:21→17:31:12Z | [5158363,7973350] | `RESULT delta_shard_t9 shard=2 lo=5158363 hi=7973350 primes=179372 tested=179299 skip=437904 e0=89428 e1=89871 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=194225` |
| s03 | 50857952177 | 17:27:24→17:31:20Z | [7973351,10853720] | `RESULT delta_shard_t9 shard=3 lo=7973351 hi=10853720 primes=179379 tested=179324 skip=437271 e0=89868 e1=89456 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=195038` |
| s04 | 50857961142 | 17:27:27→17:31:10Z | [10853721,13782632] | `RESULT delta_shard_t9 shard=4 lo=10853721 hi=13782632 primes=179371 tested=179082 skip=437809 e0=89403 e1=89679 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=161975` |
| s05 | 50857969694 | 17:27:30→17:31:01Z | [13782633,16750185] | `RESULT delta_shard_t9 shard=5 lo=13782633 hi=16750185 primes=179371 tested=178892 skip=437369 e0=89591 e1=89301 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=172150` |

Evidence triple-agrees: (1) `gh run view` status/conclusion/head above;
(2) banked logs `drafts/banked_20261221_delta_shard_t9_s0{0..5}_<run>.log`
— each `target: drafts/delta_shard_t9_s0N.gp`, `START ... gp=[2, 17, 3]`,
exactly the RESULT above, `EXIT:0`, peak RSS 21368–21716 KiB;
(3) `drafts/delta_shard_aggregate.md` + `drafts/delta_gha_0930.md` rows
identical (incl. slot.log sha256[:12] b7db7c2c9f1a, 2d3a7b4d900b,
15fb5a6aaa90, 538d582a6f10, b990f4a49426, b1f473268f39).

## Union / non-vacuity (recomputed)

- Contiguous: hi_i+1 = lo_{i+1} for i=0..4; ranges match
  `drafts/delta_shard_t9_manifest.json` shards 0–5 exactly.
  **Union = [2,16750185]** (width 16,750,184), adjoining s06 lo=16750186
  with no gap/overlap.
- Totals s00–s05: primes=1,076,228; tested=1,075,902; skip=2,625,912;
  e0=538,074; e1=537,828; bad=0. e0+e1=tested on every shard.
- Non-vacuous: tested≈179k/shard, both classes ≈89–90k, spot_ok=1,
  clgp=2, fu=8, elapsed 117–195s (cap600) — no empty-loop pass.

## Owed / ceiling

- **s00–s05 dispatch/result: owed = none. Do not re-dispatch.**
- Ceiling whole: shard complete != cert=1. Per aggregate:
  `phase1_shards_complete=1 phase2_owed=1 delta_paid=0` — Phase 2
  (units/relations) / single-run certify verdict still owed, t9 remains
  GRH-conditional, closes no curve/leaf. Next artefact is that Phase-2/
  cert RESULT, not another shard sheet.

FOLD: swarm90's scope cut (s06–s15) left s00–s05 "not checked here",
which re-asked as swarm92 even though `delta_shard_aggregate.md` +
banked s00–s05 logs already answered it — a shard-range sheet must
either cover the full manifest or cite the sibling range's verdict/
aggregate row in its header, and a dispatch question must grep banked
logs/aggregate before spawning a check agent. Measure: 0 future
re-checks of already-banked shard ranges.
