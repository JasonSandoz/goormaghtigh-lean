# lane117 t15/t16 delta single harness — summary acceptance both, record-level refused both (banked records incomplete)

Date: 2026-12-22. Repo head `b314a9f`, branch
`Goormaghtigh.goormaghtigh_conjecture.R1.H2`. Scope ONLY
`drafts/lane117_delta*`; no git, no Lean, caps frozen, no Magma/R3,
banked bulk logs read-only. Labels whole: **H2 OPEN, closes=0,
delta_paid=0, poitou_owed=1, grh=1. Margin != paid.**

## Verdict

`drafts/lane117_delta_harness.py` (one config-driven code path,
`score_slice`, for both slices; log `drafts/lane117_delta_harness.log`,
EXIT:0, ~4 s) re-scores everything actually banked and recomputes
both margins from banked summary entries in exact Decimal arithmetic.
**Acceptance margin >= +1 holds at summary level for both slices;
record-level acceptance is REFUSED for both** because the full
record sets are not banked in-repo. No margin was fabricated from
missing records; the fallback is exactly banked RESULT/summary-line
verification for the missing shards, as the log enumerates per shard.

## What is banked vs missing (the finding)

- t15 full16: record logs present only for shards 0–3 complete
  (RESULT verified against parsed counts, shard1 EXIT line absent)
  and shard4 partial (4,772 records, no RESULT, 256-record tail
  missing). **Shards 5–15 record logs absent** (PAIRED p,r,e,alpha +
  RESULT + EXIT all missing in-repo; slot.logs live in GHA artifacts,
  lane114 follow-up still owed). Present records re-scored:
  26,876, dupes=0, W=40.126681 (banked cumulative 40.1267,
  diff −0.000019, printed not smoothed).
- t16 full32: **no complete record log in-repo.** Shard0 log partial
  (15,552 of 16,949 records, EXIT:124, no RESULT; re-scored
  W=35.210506 vs banked full-shard0 35.579827, gap 0.369321 /
  1,397 records); **shards 1–31 record logs absent** (/tmp copies
  deleted, witness slot.logs in GHA artifacts only). The one banked
  producer RESULT line in-repo (shard11, lane116 harvest log)
  verifies against the frozen tuple.
- Witness exact-verification was not rerun: it is a banked claim
  (t15 lane114; t16 GP-exact lane115/116) whose alpha fields are
  precisely what is missing for the absent shards.

## Recompute (exact Decimal; plateau coeffs exact-rational)

Weight per present record: sum_m 4 log p/(p^m+1) f_plateau(m log p)
with f_plateau cubic coefficients derived exactly as Fractions
(Simpson interpolation, 5th-point asserted) and evaluated in
Decimal prec=40, tail-truncated only under a rigorous
<1e-35/record bound. Sha256 manifest of all 13 input files in log.

- t15 hybrid (present-record aggregate shards 0–4partial + banked
  lane114 table 4tail,5–15 at 4dp, labelled hybrid): records
  78,490 exact, W=44.676781, **margin +2.488294** vs banked
  W=44.6768 / +2.4883 (diffs −0.000019 / −0.000006, inside the
  0.0006005 rounding tolerance). Acceptance >= +1: summary YES.
- t16 banked per-shard summary (32 entries, 6dp): records 412,437
  exact, W=49.022507, **margin +2.216736** vs banked 49.022508 /
  +2.216737 (diff −0.000001, tolerance 0.0000165). CONTROL31 also
  reproduces (399,595; W diff −0.000001; margin +1.879878 vs
  +1.879879). Acceptance >= +1: summary YES.
- Discrepancies beyond rounding: 0. Integrity problems in present
  records: 0 (dupes, e!=0, out-of-range, RESULT mismatches).
- `lane116_status.md` t16 figures (31/32, +1.8799) are stale,
  superseded by lane116_t16 full32; harness flags this and does not
  use them. Its t15 full16 figures are current.

## Next

Coordinator: bank the GHA slot.log artefacts into drafts/
(t15 shard4tail + 5–15; t16 shards 0-full + 1–31), then rerun this
harness unchanged — record_level_accepted flips to 1 per slice only
when every shard log is complete and the record-level margin
recomputes >= +1. Until then quote margins only as
summary/hybrid-level. Poitou formalisation/Lean consumption remains
the delta blocker either way; delta_paid=0.

RESULT lane117_delta head=b314a9f harness=drafts/lane117_delta_harness.py log=drafts/lane117_delta_harness.log exit=0 t15_complete=4/16 t15_partial=4 t15_missing_record_logs=5-15 t15_present_records=26876 t15_W_present=40.126681 t15_margin_hybrid=+2.488294 t15_banked_margin=+2.4883 t16_complete=0/32 t16_partial=0 t16_missing_record_logs=1-31 t16_present_records=15552 t16_W_present_partial_shard0=35.210506 t16_margin_summary=+2.216736 t16_banked_margin=+2.216737 record_level_accepted=0,0 summary_level_accepted=1,1 acceptance_ge_plus1_summary_both=1 discrepancies_beyond_rounding=0 integrity_problems=0 manifest_files=13 delta_paid=0 poitou_owed=1 grh=1 closes=0 git=0 lean=0
EXIT:0

## Friction footer

- Trouble: brief said "re-score both from banked shard records", but
  neither full record set is banked in-repo (t15 11/16 logs absent,
  t16 31/32 absent + shard0 partial; /tmp copies deleted). Rule:
  banking lane must land slot.logs in drafts/ in the same turn as
  the margin claim, or the next lane can only verify summary lines;
  a margin quoted without its record logs in-repo is summary-level
  until banked, however exact the original verify was.
- Trouble: exact-rational plateau derivation silently contaminated
  by float via `(a+b)/2` on int breakpoints; caught only by the
  5th-point Fraction assert on interval [58,60]. Rule: coerce every
  breakpoint to Fraction at construction in exact-arithmetic code,
  and keep an exact self-check assert — float contamination is
  invisible at 6dp.
- Trouble: CONTROL31/TOTAL32 spell the W field differently
  (`W=` vs `W_verified_gp=`), crashing the first run. Rule: banked
  log formats are per-lane dialects; a harness reading several must
  accept both spellings explicitly rather than assume one schema.
