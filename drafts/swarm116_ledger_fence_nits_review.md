# swarm116 — ledger fence nits fix review

2026-12-21. Light read-only audit; this note is the only write.
NO edits/git writes/Lean/GHA/dispatch. H2 OPEN, closes=0.
Reviewed: `drafts/swarm116_ledger_fence_nits_fix.md` against
`drafts/swarm116_ledger_fence_review.md` (source 2 nits),
target `drafts/swarm116_ledger_fence_nit_fix.md`, and the
underlying `drafts/swarm116_ledger_nit_fix.md` (N1/N2) +
`drafts/swarm116_ledger_transcription_fixes.md`, working tree
at HEAD `acb792a` cohort. Method: parse quad-fenced payload
blocks, count, simulate in memory; nothing applied.

## Verdict: PASS, no nits (both edits apply-ready)

Both FIND-REPLACE pairs are exact, disjoint (either order),
prose-only, and their replacement claims re-derive exactly.
Payloads main would later apply (deviation, ready deviated
N2) are provably untouched by the simulated edits.

## FIND counts / simulated apply to the fence note

- Nits note parses to 4 payload blocks: Nit 1 FIND/REPLACE,
  Nit 2 FIND/REPLACE. In the fence note: FIND counts 1 and 1,
  REPLACE pre-counts 0 and 0, FIND spans disjoint, neither
  FIND nor REPLACE contains a triple-backtick token.
- Simulated apply of both edits: the fence note's 4
  quad-fenced payload blocks are byte-identical as a list
  before/after (4/4), all `##` headings identical,
  triple-backtick substrings 9 → 9, quad-fence substrings
  8 → 8. So deviation/ready-N2 payloads and every count/pin
  inside them are unaffected, as claimed.

## Nit 1 — metric predicates (re-derived)

Simulated N1 then N2 on the fixes note (N1 FIND = 1, N2
FIND = 1 at their steps; ready deviated N2 REPLACE equals
verbatim N2 REPLACE with the single token substitution).
Pre-apply: triple-backtick substrings 72, quad-fence
substrings 36, contains-line 72, literal line-start
triple-but-not-quad 36, left-stripped line-start 36.
Verbatim N2: 73 / 36 / 73 / 36 / 37. Deviated N2:
72 / 36 / 72 / 36 / 36. The Nit 1 REPLACE states exactly
the three relevant predicates with these numbers
(left-stripped 36 → 36 deviated, 36 → 37 verbatim; literal
36 → 36 both; contains-line 72 → 72 deviated, 72 → 73
verbatim) and names the three-space indent causing the
split. The original unqualified "lines starting with"
claim is thereby corrected, with no overstatement left:
the deviation's benefit holds under substring,
contains-line and left-stripped predicates, not literal
line-start.

## Nit 2 — scoped STOP guard a/b/c (evaluated current)

Current pre-apply state passes all three clauses as
written in the Nit 2 REPLACE: (a) deviated line count in
the fixes note = 0 (also 0 for the full two-line deviation
REPLACE there); (b) deviation FIND count inside N2's
REPLACE payload in the nit-fix note = 1 (and 1 in that
note overall, deviation REPLACE pre-count 0 there);
(c) N1 FIND = 1 and N2 FIND = 1 in the fixes note. Each
clause names file + expected count, matching the review's
prescribed scoped form. Guard coverage sanity: already-
applied N1 or N2 trips (c) (FIND consumed), deviated N2
already in target trips (a) and (c), verbatim N2 trips
(c), pre-edited nit-fix note trips (b) — so the one-route
intent is preserved. The parenthetical is correct: old
indented line count in the fixes note is 0 before apply
and 0 after simulated correct deviated apply, so its
absence there rightly is not a STOP trigger; the old
unscoped guard's target-only reading would false-trigger
now (old line = 0). Post-apply measures re-derived after
simulated N1 → deviated N2: deviated line = 1, old line
= 0, triple-backtick substrings 72, stale `F1–F8` = 0,
`F1–F9` = 3, fixes-note payload blocks 18/18 unchanged.
Leaving the fence note's friction-footer shorthand
unedited is sound: it is a summary, and its half ("STOP
if the deviated line is already present") does not
false-trigger; the intro guard being replaced is the
operative one.

## What this buys / does not buy

Buys: main can apply both prose edits to the fence note
exactly as written, making its metric claim predicate-
exact and its STOP guard file-scoped and non-false-
triggering, payloads untouched. Does not buy: applied
edits here, applied N1/N2 or F1–F9, a seeded ledger,
dedupe/dispatch state, or % movement — closes=0,
delta_paid=0, caps frozen. No dispatch/cap raise/
same-shape retry authorised here.

RESULT swarm116_ledger_fence_nits_review verdict=PASS_no_nits target=drafts/swarm116_ledger_fence_nits_fix.md applies_to=drafts/swarm116_ledger_fence_nit_fix.md find_counts=1_1 replace_pre=0_0 disjoint=either_order simulated_apply_payload_blocks_unchanged=4/4 headings_unchanged=ok fence_note_triple_substrings=9_to_9 quad=8_to_8 nit1_predicates=lstrip_36to36_dev_36to37_verb_literal_36to36_both_contains_72to72_dev_72to73_verb_substring_72to72_dev_72to73_verb nit2_scoped_guard_passes=a_devline_fixes_0_b_devfind_nitfix_N2replace_1_c_N1N2find_fixes_1_1 old_line_fixes_pre_post=0_0 post_deviated_line=1 triple=72 stale_F1-F8=0 F1-F9=3 edits=0_except_this_note git_writes=0 lean_run=0 gha_run=0 dispatched=0 closes=0 H2_open EXIT:0

## Friction footer
- Trouble: none new; the two source nits (unnamed counting
  predicate, unscoped two-file STOP guard) are both fixed
  in the reviewed note, so the review's rules — name the
  exact predicate; state file + expected count per guard
  clause — are now satisfied rather than re-violated.
  Measure: FIND 1/1, REPLACE pre 0/0, payload blocks 4/4
  unchanged, guard a/b/c = 0/1/(1,1) on current files.
- What worked: re-deriving all five fence metrics under
  verbatim vs deviated N2 and evaluating each guard clause
  against current file state (plus already-applied
  trip-checks) made PASS a measured verdict. Guessed:
  nothing load-bearing.
