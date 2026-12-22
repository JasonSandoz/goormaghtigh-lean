# swarm116 — ledger transcription nit fix (exact FIND-REPLACE)

2026-12-21. Light read-only audit; this note is the only write.
NO edits/git writes/Lean/GHA/dispatch. H2 OPEN, closes=0.
Source: `drafts/swarm116_ledger_transcription_review.md` nit +
counting trap. Target of N1–N2 below is
`drafts/swarm116_ledger_transcription_fixes.md` ONLY (not the
seed spec): N1 fixes its preamble range F1–F8 → F1–F9, N2
inserts the schema counting trap into its apply checklist.
Main applies N1 then N2, then F1–F9 as before; each FIND must
occur exactly once (verified in-lane at writing, HEAD
`850d7101c2459149b9d47b394e498366632b617b` cohort) else STOP.
This note seeds no ledger and authorises no
dispatch/cap raise/same-shape retry.

## N1 — preamble range: F1–F8 → F1–F9 (do not skip F9)

FIND (exactly once in `swarm116_ledger_transcription_fixes.md`):

````text
Main applies F1–F8 in order; each FIND must occur exactly once
(verified in-lane at writing) else STOP. This note seeds no
ledger and authorises no dispatch/cap raise/same-shape retry.
````

REPLACE:

````text
Main applies F1–F9 in order; each FIND must occur exactly once
(verified in-lane at writing) else STOP. This note seeds no
ledger and authorises no dispatch/cap raise/same-shape retry.
````

Why: there are nine fixes and the apply checklist already
says F1–F9; following the stale preamble literally would skip
F9 (exclusion rows), leaving F1's 19-row total and F2's
`retired|hold` enum without the rows they exist for.

## N2 — apply checklist: schema counting trap (16 blocks ≠ 16 dispatch rows)

FIND (exactly once in `swarm116_ledger_transcription_fixes.md`):

````text
2. Seeded ledger: 19 rows total (15 dispatch + 4 exclusion);
   every dispatch row has exactly the 22 fields in §1 order,
   zero blanks; Q4 `slot_log=ABSENT` and wrapper sha is the
   full `a1c6ecf8…962e`; no exclusion row has a run_id.
````

REPLACE:

````text
2. Seeded ledger: 19 rows total (15 dispatch + 4 exclusion);
   every dispatch row has exactly the 22 fields in §1 order,
   zero blanks; Q4 `slot_log=ABSENT` and wrapper sha is the
   full `a1c6ecf8…962e`; no exclusion row has a run_id.
   Counting trap: after F1–F9 the seed spec contains 16
   ```text row-shaped blocks and 16 `dedupe_checked_at=`
   lines — the extra block is the §1 schema template
   (`q=Q2|Q3|Q1|Q4`), not a 16th dispatch row. Do not seed
   the schema block; seeded ledger stays 15 dispatch
   (Q2×1, Q3×12, Q1×1, Q4×1) + 4 exclusion = 19 rows.
````

Wording note: the schema template is the extra block by count
(it sits first in the spec, §1), so N2 says "extra block",
not "the 16th block" positionally.

## Verification (in-lane, in-memory only; nothing applied)

- N1 FIND count in fixes note = 1, REPLACE pre-count = 0;
  N2 FIND count = 1, REPLACE pre-count = 0. Simulated
  sequential apply N1→N2: each FIND still counts 1 at its
  step; afterwards stale `F1–F8` count = 0, `F1–F9` count = 3
  (preamble, checklist item 1, N2 trap sentence).
- N1/N2 touch preamble + checklist only: all 18 F1–F9
  FIND/REPLACE payload blocks and all `##` headings of the
  fixes note are byte-identical before/after simulated apply,
  so the review's PASS (FINDs 9/9 exactly once, 15×22 rows,
  Q3 sha 12/12) is unaffected.
- Counting trap re-derived, not just quoted: simulated
  F1→F9 apply to `drafts/swarm116_ledger_seed_spec.md` gives
  16 fenced-text blocks, 16 `dedupe_checked_at=` lines,
  schema line `q=Q2|Q3|Q1|Q4` exactly once, dispatch `q=`
  lines Q2:1, Q3:12, Q1:1, Q4:1 (= 15). 16 − 1 schema = 15
  dispatch; + 4 exclusion (prose, no blocks) = 19 ledger rows.

## What this buys / does not buy

Buys: the review's sole nit and its counting trap as
mechanical FIND-REPLACE on the fixes note, so main cannot
skip F9 by following the preamble, nor seed/false-alarm the
schema template by naive block counting. Does not buy: the
ledger itself, applied F1–F9, remote/GHA dedupe state, any
dispatch, or % movement — closes=0, delta_paid=0, caps frozen.

RESULT swarm116_ledger_nit_fix target=drafts/swarm116_ledger_transcription_fixes.md N1_preamble_F1-F8_to_F1-F9 N2_checklist_schema_counting_trap_16_blocks_eq_15_dispatch_plus_1_schema_template_do_not_seed_schema finds_exactly_once=2/2 replace_pre_present=0/2 simulated_N1_N2=ok stale_F1-F8_after=0 F1-F9_after=3 payload_blocks_unchanged=18/18 headings_unchanged=ok simulated_F1-F9_on_seed_spec_blocks=16 dedupe_lines=16 dispatch_q_Q2:1,Q3:12,Q1:1,Q4:1 ledger_rows=19 edits=0_except_this_note git_writes=0 lean_run=0 gha_run=0 dispatched=0 closes=0 H2_open EXIT:0

## Friction footer
- Trouble: review called the schema template "the 16th"
  block, but it is positionally 1st (§1, before all rows);
  a seeder hunting for a trailing extra block would not find
  it. Fix here: N2 says "extra block" and pins it by its
  unique line `q=Q2|Q3|Q1|Q4`. Measure: seeded ledger has no
  row with a `|` in `q=`, row count 19.
- Trouble: range drift (F1–F8 preamble vs F1–F9 checklist)
  survived because each mention is locally plausible. Rule
  (from review, restated): when a fixes note gains a fix,
  grep its own preamble/checklist/RESULT for the old range
  before handoff. Measure: range mentions agree, stale = 0.
- What worked: parsing the ````text blocks and simulating
  both applies (N1→N2 on fixes, F1→F9 on spec) in memory
  verified uniqueness, payload invariance, and the 16 = 15+1
  count with zero retyping; keep as standard light-audit
  method. Guessed: N1/N2 labels and trap placement in
  checklist item 2 are this note's design; counts/ranges
  trace to review + fixes + seed spec at HEAD above.
