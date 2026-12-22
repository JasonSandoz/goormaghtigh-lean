# swarm116 — ledger fence nit fix review

2026-12-21. Light read-only audit; this note is the only write.
NO edits/git writes/Lean/GHA/dispatch. H2 OPEN, closes=0.
Reviewed: `drafts/swarm116_ledger_fence_nit_fix.md` against
`drafts/swarm116_ledger_nit_fix.md` (N1/N2),
`drafts/swarm116_ledger_nit_review.md` (source nit), and target
`drafts/swarm116_ledger_transcription_fixes.md`, working tree at
HEAD `acb792a`. Method: parse quad-fenced payload blocks, count,
simulate N1 then N2 (verbatim vs deviated) in memory; nothing
applied.

## Verdict: PASS with 2 wording nits (non-blocking, apply-ready)

The one-word deviation is exactly as claimed and the ready-to-apply
deviated N2 is correct. The nits are in the fence note's own
descriptive text (a fence-count metric and the STOP guard's scope),
not in the payload main would apply.

## One-word deviation (re-derived)

- Fence note parses to 4 payload blocks: deviation FIND/REPLACE,
  ready N2 FIND/REPLACE. Nit-fix note likewise 4: N1/N2 FIND/REPLACE.
- Deviation FIND count = 1 in the nit-fix note, and that 1 is inside
  N2's REPLACE payload; deviation REPLACE pre-count = 0 there and
  0 in the fixes note. Matches the claim exactly.
- Ready N2 FIND is byte-identical to the nit-fix N2 FIND. Word diff
  of ready (deviated) vs verbatim N2 REPLACE: exactly one token
  substituted (the triple-backtick-text token becomes `fenced-text`),
  all other words identical; ready REPLACE equals verbatim REPLACE
  with that single substitution, and the token occurs once in the
  verbatim payload. Counts, the `q=Q2|Q3|Q1|Q4` schema pin, and all
  other wording are unchanged. This is precisely the fix the source
  review prescribed.
- Simulated sequential N1 then deviated-N2 on the fixes note: N1
  FIND = 1, N2 FIND = 1 at their steps, deviated REPLACE pre-count
  = 0; afterwards stale `F1–F8` = 0, `F1–F9` = 3, deviated line
  present once, old indented triple-backtick line = 0. Payload
  invariance holds: the fixes note's 18 quad-fenced payload blocks
  are byte-identical as a list before/after, all `##` headings
  identical, so the earlier PASSes and the 16 = 15 dispatch + 1
  schema trap are unaffected.

## Fence counts (re-derived; one metric misstated)

Substring counts match the fence note exactly: verbatim N2 takes
triple-backtick substrings in the fixes note 72 to 73 with
quad-fence substrings 36 to 36; deviated N2 keeps 72 to 72 and
36 to 36.

Nit 1: the subsidiary claim "lines starting with a triple-but-not-
quad fence stay 36 to 36 under the deviation (36 to 37 verbatim)"
is true only after stripping leading whitespace. The planted line
is indented three spaces, so literal line-start counts are 36 to 36
under BOTH verbatim and deviated N2; the 36-to-37 verbatim rise
appears only in left-stripped line-start counts (equivalently,
lines containing a triple-backtick go 72 to 73 verbatim, 72 to 72
deviated). The deviation's benefit is real under substring,
left-stripped, and contains-line metrics; only the "starting with"
phrasing overstates which naive parser would trip. Cosmetic; no
payload consequence. (Same imprecision, inherited, in the source
review's "triple-backtick-starting lines 72 to 73": that is the
substring/contains count, not a line-start count.)

## STOP guard (sound intent, unscoped as written)

The fence note names one canonical route (deviate at N2 apply time,
do not also pre-edit the nit-fix note) and guards it: "if the
deviated line is already present or the old line absent at apply
time, STOP and re-check (already applied / drift)."

Nit 2: the guard does not say in which file each half is checked,
and the two halves live in different files. Current pre-apply
state, measured: fixes note has deviated line 0 and old line 0,
N1 FIND 1, N2 FIND 1; nit-fix note has old deviation FIND 1 and
deviated REPLACE 0. So the intended reading passes (deviated absent
from target, old present in source payload), but a literal
target-only reading false-triggers STOP right now, because the old
line is absent from the fixes note before apply — and stays absent
after a correct deviated apply. The guard fails closed (STOP and
re-check), so it cannot cause a bad apply, only a spurious halt.

Safe scoped form for main at apply time: STOP unless (a) deviated
line count in the fixes note = 0, (b) deviation FIND count in the
nit-fix note's N2 REPLACE = 1, and (c) N1 FIND and N2 FIND each
count 1 in the fixes note. Post-apply measures: deviated line = 1,
old line = 0, triple-backtick substrings unchanged at 72,
`F1–F8` = 0, `F1–F9` = 3.

## What this buys / does not buy

Buys: independent confirmation that the deviated N2 is apply-ready
as a single-token deviation with fence counts preserved, plus a
scoped STOP guard that will not false-trigger. Does not buy:
applied N1/N2 or F1–F9, a seeded ledger, dedupe/dispatch state, or
% movement — closes=0, delta_paid=0, caps frozen. No dispatch/cap
raise/same-shape retry authorised here.

RESULT swarm116_ledger_fence_review verdict=PASS_with_2_wording_nits target=drafts/swarm116_ledger_fence_nit_fix.md deviation_find_exactly_once=1/1_in_N2_REPLACE deviation_replace_pre_present=0 word_diff=1_token ready_N2_find_byte_identical=ok simulated_N1_deviatedN2=ok triple_backtick_substrings=72_to_72_verbatim_73 quad_fence_substrings=36_to_36 payload_blocks_unchanged=18/18 headings_unchanged=ok stale_F1-F8_after=0 F1-F9_after=3 nit1=line_start_metric_needs_lstrip_36_to_36_both_ways_literal nit2=STOP_guard_unscoped_old_line_absent_in_target_pre_and_post_use_scoped_form edits=0_except_this_note git_writes=0 lean_run=0 gha_run=0 dispatched=0 closes=0 H2_open EXIT:0

## Friction footer
- Trouble: fence-count claims drift between metrics (substring,
  contains-line, line-start, left-stripped line-start) because all
  four coincide on the unmodified fixes note (72/72/72 and 36) and
  only separate on the indented planted line. Rule: name the exact
  counting predicate in the claim, especially for indented lines.
  Measure: re-derived counts under the named predicate match.
- Trouble: a two-file guard written as one clause ("deviated present
  or old absent") reads as a single-file check and false-triggers.
  Rule: STOP guards state file + expected count per clause. What
  worked: simulating verbatim vs deviated side by side and counting
  pre-apply state in both files exposed both nits mechanically.
  Guessed: nothing load-bearing; rendering harm remains the source
  review's claim, all counts here are measured.
