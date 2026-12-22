# lane118-9 — t15/t16 shard slot.log extracts banked; record-level acceptance MET both (p,r,e,W), alpha still GHA-bound

Date: 2026-12-22. Branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2`,
head at lane start `40163f3` (moved to `f764d4b` by coordinator during
lane; no git action here). Scope ONLY `drafts/lane118_delta_*`; banked
`drafts/bddf_t15_shard*.log`/`bddf_t16_shard0.log` read-only, untouched.
Caps frozen, no dispatch/redispatch, no Lean, no Magma/R3, no commit/push.
Labels whole: **H2 OPEN, closes=0, delta_paid=0, poitou_owed=1, grh=1.
Margin != paid.**

## Verdict

**Record-level acceptance (>= +1, recomputed from records alone, no
summary entries) is now MET for both slices**: t15 16/16 shards,
78,490 records, W=44.676758, **margin +2.488271**; t16 32/32 shards,
412,437 records, W=49.022508, **margin +2.216737**. Dupes=0,
integrity problems=0, every shard count = its RESULT `paired`,
skipped=0. This supersedes lane117's record-level REFUSED (summary/
hybrid only: t15 +2.488294, t16 +2.216736; diffs here −0.000023 /
+0.000001 are the banked-table rounding lane117 carried, now removed).

Caveat, exact: extracts bank every `(shard,p,r,e)` record plus per-shard
run id/target/head/conclusion/artifact id+bytes/slot.log sha256+bytes/
RESULT/EXIT — **alpha witness fields are not in the extracts**. Alpha
exact-verification remains the banked lane114 (t15) / lane115–116 GP
(t16) claim, bound to these records by the slot.log sha256 in
`lane118_delta_bank.log`. If acceptance is defined to require alpha
records physically in-repo, that axis is still refused for exactly:
t15 4tail+5–15 (51,614 records) and t16 0–31 (412,437 records);
t15 shards 0–3 + shard4-partial alpha logs are banked in-repo
(shard1 log lacks its EXIT line; shard4 completed by 4tail extract,
256 records, RESULT+EXIT:0 from run 51127711832). No shard/record is
missing at (p,r,e) level for either slice.

## Banking (streamed, slot.log only)

`drafts/lane118_delta_bank.py` (log `lane118_delta_bank.log`, EXIT:0):
44 runs streamed sequentially — artifact zip piped through memory,
only `slot.log` extracted, rest discarded, nothing written to /tmp
(512MB tmpfs untouched). Artifacts were 8.5–12.4MB each (510 files:
workflow copies all `drafts/*.log` in), not 48MB. All 44:
conclusion=success, kind=gp, RESULT present, EXIT:0, skips=0, ok=1.

- t15 12 runs (lane114 table): 4tail 51127711832, 5 51127717341,
  6 51127724488, 7 51127733569, 8 51127745538, 9 51137987101
  (redispatch), 10 51127760394, 11 51127768664, 12 51138008003
  (redispatch), 13 51127782562, 14 51127789602, 15 51127797077.
  Heads: 26ad6a4 first batch, d1b629d redispatched 9/12. Extracted
  51,614 records → `lane118_delta_t15_records.txt` (926K).
- t16 32 runs (lane114 dispatch log; shard11 success 51144986621
  after apt-hung 51137130905/51141781788): 51136956686 … 51137426957,
  head d1b629d (shard11 7a4d9f3). Extracted 412,437 records →
  `lane118_delta_t16_records.txt` (7.9MB). Banked partial shard0 log
  (15,552 records, EXIT:124) verified exact subset of full extract.

## Harness rerun

`drafts/lane118_delta_harness.py` (log `lane118_delta_harness.log`,
EXIT:0, ~53 s) imports lane117's weight/plateau/RESULT-verification
code unchanged; assembles t15 = banked shards 0–4partial + extracts
4tail,5–15 and t16 = extracts 0–31; dedupes on (p, r mod p), checks
e=0, p in shard range, RESULT frozen tuple + paired=candidates=
parsed count per shard, recomputes W/margin from records only.
Per-shard lines, manifest sha256s, and VERDICT lines in the log.
t15 W diff vs banked 44.6768 is −0.000042 (banked 4dp rounding);
t16 W matches banked 49.022508 exactly at 6dp.

Next: coordinator may now quote both margins as record-level
(p,r,e,W) with the alpha caveat above; delta_paid stays 0 until
Poitou formalisation/Lean consumption. Banking full alpha slot.logs
in-repo (~35MB t15 + ~270MB t16 uncompressed) is a coordinator
decision, not needed for the margin recompute.

RESULT lane118_delta head_start=40163f3 head_end=f764d4b bank=drafts/lane118_delta_bank.py bank_log=drafts/lane118_delta_bank.log bank_exit=0 runs_streamed=44 runs_ok=44 t15_shards_banked=12 t15_records_extracted=51614 t16_shards_banked=32 t16_records_extracted=412437 harness=drafts/lane118_delta_harness.py harness_log=drafts/lane118_delta_harness.log harness_exit=0 t15_complete=16/16 t15_records=78490 t15_W=44.676758 t15_margin_record_level=+2.488271 t16_complete=32/32 t16_records=412437 t16_W=49.022508 t16_margin_record_level=+2.216737 record_level_accepted_t15=1 record_level_accepted_t16=1 dupes=0 integrity_problems=0 alpha_in_extract=0 alpha_reverified=0 alpha_bound_by_slotlog_sha256=1 alpha_missing_inrepo=t15_4tail_5-15,t16_0-31 delta_paid=0 poitou_owed=1 grh=1 closes=0 git=0 lean=0
EXIT:0

## Friction footer

- Trouble: first bank run crashed at t16 shard11 — artifact contains
  copied `drafts/*slot.log` files, so `endswith("slot.log")` matched
  several; only shard11's later head had such files in-tree. Rule:
  match basename exactly `slot.log`, never suffix, in artifact zips
  that copy drafts/*.log.
- Trouble: brief priced artifacts at 48MB; actual 8.5–12.4MB, but
  510 files each (workflow copies all drafts/*.log+json). Streaming
  zip→memory→slot.log-only worked, ~7 s/run, /tmp untouched. Rule:
  stream-and-discard is the default harvest; workflow fix candidate
  (stop copying drafts/*.log) still stands from lane114.
- Trouble: head moved 40163f3→f764d4b mid-lane (coordinator active);
  banked bddf logs unchanged. Rule: record head_start/head_end in
  lane sheets under parallel coordination, don't quote a single head.
