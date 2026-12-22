# swarm116 — ledger fence nit fix (exact one-word deviation)

2026-12-21. Light read-only audit; this note is the only write.
NO edits/git writes/Lean/GHA/dispatch. H2 OPEN, closes=0.
Source: the sole rendering nit in
`drafts/swarm116_ledger_nit_review.md` (PASS with 1 nit) on
`drafts/swarm116_ledger_nit_fix.md` N2. Canonical route, per
that review: main applies N1 then N2 into
`drafts/swarm116_ledger_transcription_fixes.md`, with the
single one-word deviation below inside N2's REPLACE. Do NOT
also pre-edit the nit-fix note — one route only; if the
deviated line is already present or the old line absent at
apply time, STOP and re-check (already applied / drift).

## The deviation (exactly one word)

Within N2's REPLACE payload only, the token naming the fence
type is replaced by the spelled-out word `fenced-text`.
Nothing else changes: counts, the `q=Q2|Q3|Q1|Q4` schema pin,
and all other wording are byte-identical.

FIND (exactly once in N2's REPLACE payload in
`swarm116_ledger_nit_fix.md`; verified in-lane, working tree
at HEAD `acb792a` cohort, else STOP):

````text
   Counting trap: after F1–F9 the seed spec contains 16
   ```text row-shaped blocks and 16 `dedupe_checked_at=`
````

REPLACE:

````text
   Counting trap: after F1–F9 the seed spec contains 16
   fenced-text row-shaped blocks and 16 `dedupe_checked_at=`
````

Why: applied verbatim, the FIND's second line becomes a bare
triple-backtick line in checklist prose of the fixes note —
rendering as a garbled code span and miscounting by one under
any naive fence-counting parser, the exact failure mode N2
warns about. Spelling it `fenced-text` removes the planted
token while preserving the trap's meaning and numbers.

## Ready-to-apply N2 (deviation already folded in)

N2 FIND is unchanged from the nit-fix note (exactly once in
`swarm116_ledger_transcription_fixes.md`):

````text
2. Seeded ledger: 19 rows total (15 dispatch + 4 exclusion);
   every dispatch row has exactly the 22 fields in §1 order,
   zero blanks; Q4 `slot_log=ABSENT` and wrapper sha is the
   full `a1c6ecf8…962e`; no exclusion row has a run_id.
````

N2 REPLACE, with the one-word deviation (use this, not the
verbatim REPLACE in the nit-fix note):

````text
2. Seeded ledger: 19 rows total (15 dispatch + 4 exclusion);
   every dispatch row has exactly the 22 fields in §1 order,
   zero blanks; Q4 `slot_log=ABSENT` and wrapper sha is the
   full `a1c6ecf8…962e`; no exclusion row has a run_id.
   Counting trap: after F1–F9 the seed spec contains 16
   fenced-text row-shaped blocks and 16 `dedupe_checked_at=`
   lines — the extra block is the §1 schema template
   (`q=Q2|Q3|Q1|Q4`), not a 16th dispatch row. Do not seed
   the schema block; seeded ledger stays 15 dispatch
   (Q2×1, Q3×12, Q1×1, Q4×1) + 4 exclusion = 19 rows.
````

N1 is applied first, exactly as in the nit-fix note, with no
deviation.

## Verification (in-lane, in-memory only; nothing applied)

- Deviation FIND count in the nit-fix note = 1 (and = 1 inside
  N2's REPLACE payload); deviation REPLACE pre-count = 0.
  Word-level diff of deviated vs verbatim N2 REPLACE: exactly
  one token substituted, all other words identical.
- Simulated sequential apply N1 → deviated-N2 on the fixes
  note: N1 FIND = 1, N2 FIND = 1 at their steps; deviated N2
  REPLACE pre-count = 0. Afterwards stale `F1–F8` = 0,
  `F1–F9` = 3, deviated line present once, bare old line = 0.
- Fence counts of the fixes note (substring counts, matching
  the review's method): verbatim N2 takes triple-backtick
  substrings 72 → 73 with quad-fence substrings 36 → 36 (one
  unmatched line); deviated N2 keeps 72 → 72 and 36 → 36.
  Lines starting with a triple-but-not-quad fence likewise
  stay 36 → 36 under the deviation (36 → 37 verbatim).
- Payload invariance: the fixes note's 18 quad-fenced payload
  blocks are byte-identical as a list before/after simulated
  N1 → deviated-N2, and all `##` headings are identical, so
  the transcription review's PASS (F1–F9 FINDs 9/9, 15×22
  rows, Q3 sha 12/12) and the 16 = 15 dispatch + 1 schema
  trap (schema block first, pinned by `q=Q2|Q3|Q1|Q4`) are
  unaffected.

## What this buys / does not buy

Buys: N1/N2 become apply-ready with no planted fence token,
so the fixes note stays clean under rendering and naive
fence counting, with the counting trap's numbers intact.
Does not buy: applied N1/N2 or F1–F9, a seeded ledger,
dedupe/dispatch state, or % movement — closes=0,
delta_paid=0, caps frozen. No dispatch/cap raise/same-shape
retry authorised here.

RESULT swarm116_ledger_fence_nit_fix verdict=one_word_deviation_ready source=drafts/swarm116_ledger_nit_review.md target=drafts/swarm116_ledger_transcription_fixes.md deviation=bare_triple_backtick_text_token_to_fenced-text_in_N2_REPLACE_only deviation_find_exactly_once=1/1 deviation_replace_pre_present=0 word_diff=1_token simulated_N1_deviatedN2=ok triple_backtick_substrings=72_to_72_verbatim_would_be_73 quad_fence_substrings=36_to_36 payload_blocks_unchanged=18/18 headings_unchanged=ok stale_F1-F8_after=0 F1-F9_after=3 edits=0_except_this_note git_writes=0 lean_run=0 gha_run=0 dispatched=0 closes=0 H2_open EXIT:0

## Friction footer
- Trouble: the deviation can be described two ways (pre-edit
  the nit-fix note vs deviate at N2 apply time), inviting a
  double-apply attempt. Fix here: one canonical route named
  (deviate at apply time, per the review), a ready-to-apply
  deviated N2 REPLACE so main does no mental edit, and a
  STOP guard if the deviated line is already present.
  Measure: after apply, deviated line count = 1, bare old
  line = 0, triple-backtick substring count unchanged (72).
- What worked: parsing the nit-fix note's 4 payload blocks
  and simulating verbatim vs deviated N2 side by side made
  the +1 fence-token plant and its removal a measured diff,
  not an assertion; keep as standard light-audit method.
  Guessed: nothing load-bearing; rendering harm is the
  review's claim, the fence-count delta is re-derived here.
