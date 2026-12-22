# swarm116 — ledger nit fix review (N1/N2)

2026-12-21. Light read-only audit; this note is the only write.
NO edits/git writes/Lean/GHA/dispatch. H2 OPEN, closes=0.
Reviewed: `drafts/swarm116_ledger_nit_fix.md` (N1 preamble
F1–F8→F1–F9, N2 schema counting trap) against target
`drafts/swarm116_ledger_transcription_fixes.md`, seed spec
`drafts/swarm116_ledger_seed_spec.md`, and source nit in
`drafts/swarm116_ledger_transcription_review.md`. Verified
against the current working tree (HEAD `acb792a…`; the nit
note was written in the `850d7101…` cohort — counts below
still hold verbatim, so no drift). Method: parse the
````text FIND/REPLACE blocks, count, simulate in memory;
nothing applied.

## Verdict: PASS with 1 rendering nit (non-blocking)

## FIND exactly once + simulation (re-derived)

- Nit note parses to exactly 4 payload blocks (N1 FIND/REPLACE,
  N2 FIND/REPLACE). In the fixes note: N1 FIND count = 1,
  REPLACE pre-count = 0; N2 FIND count = 1, REPLACE
  pre-count = 0. Claim `finds_exactly_once=2/2
  replace_pre_present=0/2` confirmed.
- Simulated sequential N1→N2: each FIND still counts 1 at its
  step. Afterwards stale `F1–F8` = 0 (was 1), `F1–F9` = 3
  (was 1: checklist; +preamble, +N2 trap sentence). Matches
  the note exactly.
- Payload invariance: fixes note has 18 ````text blocks
  before and after simulated N1/N2, byte-identical as a list;
  all `##` headings identical. So the transcription review's
  PASS (F1–F9 FINDs 9/9, 15×22 rows, Q3 sha 12/12) is indeed
  unaffected. N1's rationale also checks: F9 exists (9 fix
  pairs), checklist already said F1–F9, preamble was the lone
  stale F1–F8 — following it literally would skip F9.

## Schema trap (re-derived, not quoted)

- Simulated F1→F9 on the seed spec: every FIND counts exactly
  1 at its step, every REPLACE pre-count 0 (9/9).
- After: 16 fenced ```text blocks, 16 `dedupe_checked_at=`
  lines, schema line `q=Q2|Q3|Q1|Q4` exactly once, dispatch
  `q=` counts Q2:1, Q3:12, Q1:1, Q4:1 (=15). 16 − 1 schema =
  15 dispatch; +4 exclusion (prose in §3, no row blocks) = 19.
  All numbers in N2/RESULT confirmed.
- Positional correction confirmed and worth keeping: the
  schema block is index 0 of 16 (first, §1), NOT "the 16th"
  as the source review phrased it. N2's "extra block" +
  pinning by the unique `q=Q2|Q3|Q1|Q4` line is the right fix;
  a seeder hunting a trailing extra block would miss it.
  Measure stands: no seeded row may contain `|` in `q=`.

## Nit: N2 REPLACE embeds a bare ```text fence opener

N2's REPLACE contains the line
`   ```text row-shaped blocks and 16 \`dedupe_checked_at=\``
Inside the nit note it is safely wrapped in a ```` fence, but
once main applies N2 into the fixes note it becomes a bare
triple-backtick line in checklist prose (simulated: triple-
backtick-starting lines 72→73, quad-fence lines unchanged 36;
the line is the only unmatched one). CommonMark will not
treat it as a fence opener (info string contains backticks),
so payloads/headings are unharmed — but it renders as a
garbled multi-line code span, and any naive ```-counting
parser run over the fixes note afterwards miscounts by one,
ironically the exact failure mode N2 warns about. Fix at
apply time (main, one word): in N2's REPLACE write
"16 fenced-text row-shaped blocks" instead of
"16 ```text row-shaped blocks", or escape the backticks.
That deviation from verbatim REPLACE is safe: the trap's
counts/wording are otherwise unchanged. If main prefers
verbatim apply, consequence is cosmetic + parser-count only;
nothing in F1–F9 seeding depends on the fixes note's fences.

## What this buys / does not buy

Buys: independent confirmation that N1/N2 are mechanically
apply-ready (modulo the one-word fence nit), F9 cannot be
skipped via the preamble, and the 16 = 15+1 schema trap is
real with the schema block first, not last. Does not buy:
applied N1/N2 or F1–F9, a seeded ledger, dedupe/dispatch
state, or % movement — closes=0, delta_paid=0, caps frozen.
No dispatch/cap raise/same-shape retry authorised here.

RESULT swarm116_ledger_nit_review verdict=PASS_with_1_rendering_nit target=drafts/swarm116_ledger_nit_fix.md N1_N2_finds_exactly_once=2/2 replace_pre_present=0/2 simulated_N1_N2=ok stale_F1-F8_after=0 F1-F9_after=3 payload_blocks_unchanged=18/18 headings_unchanged=ok simulated_F1-F9_on_seed_spec=9/9 blocks=16 dedupe_lines=16 schema_block_index0=0_of_16 dispatch_q_Q2:1,Q3:12,Q1:1,Q4:1 ledger_rows=19 nit=N2_replace_bare_triple_backtick_line_fix_fenced-text_at_apply edits=0_except_this_note git_writes=0 lean_run=0 gha_run=0 dispatched=0 closes=0 H2_open EXIT:0

## Friction footer
- Trouble: a fix note about a counting trap itself embeds the
  counted token (```text) in its REPLACE payload, so applying
  it verbatim plants the trap in the target file. Rule: FIND/
  REPLACE payloads that mention fence markers must spell them
  ("fenced-text") or escape them, never emit them bare outside
  the wrapping fence. Measure: after apply, fence-marker line
  count of target unchanged except intended payload blocks.
- Trouble: HEAD in the nit note (`850d7101…`) no longer matches
  the tree (`acb792a…`) and all swarm116 notes are untracked,
  so "verified at HEAD" claims age silently. What worked:
  re-counting against the working tree reproduced every
  number, so the claim survived; keep re-derivation, not HEAD
  citation, as the audit standard. Guessed: CommonMark
  rendering of the bare fence line (not rendered in-lane);
  the +1 unmatched fence-line count is measured, not guessed.
