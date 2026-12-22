# swarm116 — ledger fence nits fix (exact metric + scoped STOP guard)

2026-12-21. Light read-only audit; this note is the only write.
NO edits/git writes/Lean/GHA/dispatch. H2 OPEN, closes=0.
Source: the 2 wording nits in
`drafts/swarm116_ledger_fence_review.md` (PASS with 2 nits) on
`drafts/swarm116_ledger_fence_nit_fix.md`. Both nits are in that
note's descriptive prose, not its payloads. Below are the two
exact FIND-REPLACE edits main applies to
`drafts/swarm116_ledger_fence_nit_fix.md` (disjoint, either
order; each FIND verified exactly once there at HEAD `acb792a`
cohort, each REPLACE pre-count 0, else STOP). Nothing else in
that note changes; in particular the deviation and ready-to-apply
deviated N2 payloads are untouched.

## Nit 1 — exact metric predicate

The claim "lines starting with a triple-but-not-quad fence"
holds only for left-stripped line-starts (planted line is
indented three spaces). FIND:

````text
  Lines starting with a triple-but-not-quad fence likewise
  stay 36 → 36 under the deviation (36 → 37 verbatim).
````

REPLACE:

````text
  Exact predicates (planted line is indented three spaces):
  left-stripped line-start triple-but-not-quad fence counts
  stay 36 → 36 under the deviation (36 → 37 verbatim);
  literal (unstripped) line-start counts stay 36 → 36 under
  both; lines containing a triple-backtick stay 72 → 72
  under the deviation (72 → 73 verbatim).
````

Re-derived on the fixes note
(`drafts/swarm116_ledger_transcription_fixes.md`), simulated
N1 then N2: pre-apply triple-backtick substrings 72, quad-fence
substrings 36, contains-line 72, literal line-start 36,
left-stripped line-start 36; verbatim N2 gives 73 / 36 / 73 /
36 / 37; deviated N2 gives 72 / 36 / 72 / 36 / 36. So the
deviation's benefit is real under substring, contains-line and
left-stripped predicates; only the unqualified "starting with"
phrasing overstated which naive parser would trip.

## Nit 2 — scoped STOP guard

The intro guard did not say in which file each half is checked,
and a literal target-only reading false-triggers now (old line
count in the fixes note is 0 before apply and stays 0 after a
correct deviated apply). FIND:

````text
also pre-edit the nit-fix note — one route only; if the
deviated line is already present or the old line absent at
apply time, STOP and re-check (already applied / drift).
````

REPLACE:

````text
also pre-edit the nit-fix note — one route only. Scoped STOP
guard at apply time — STOP and re-check (already applied /
drift) unless all of: (a) deviated line count in the fixes
note (`swarm116_ledger_transcription_fixes.md`) = 0;
(b) deviation FIND count inside N2's REPLACE payload in the
nit-fix note (`swarm116_ledger_nit_fix.md`) = 1; (c) N1 FIND
and N2 FIND each count 1 in the fixes note. (The old line is
absent from the fixes note both before and after a correct
deviated apply, so its absence there is not a STOP trigger.)
````

Current pre-apply state passes the scoped guard, measured:
(a) deviated line in fixes note = 0; (b) deviation FIND inside
the nit-fix note's N2 REPLACE payload = 1; (c) N1 FIND = 1 and
N2 FIND = 1 in the fixes note. Post-apply measures (from the
review, re-derived in the fence note's simulation): deviated
line = 1, old line = 0, triple-backtick substrings unchanged
at 72, stale `F1–F8` = 0, `F1–F9` = 3. The fence note's
friction-footer shorthand ("a STOP guard if the deviated line
is already present") is a non-operative summary and is left
as-is; the intro guard above is the operative one.

## Verification (in-lane, in-memory only; nothing applied)

- Both FINDs count 1 in the fence note; both REPLACEs
  pre-count 0; neither FIND nor REPLACE contains a
  triple-backtick token (spelled out), so the edits plant no
  fence token.
- Simulated apply of both edits to the fence note: its 4
  quad-fenced payload blocks are byte-identical as a list
  before/after, all `##` headings identical, triple-backtick
  substrings 9 → 9 and quad-fence substrings 8 → 8. The
  deviation, ready deviated N2, and all counts/pins in the
  payloads are therefore unaffected.
- Scoped guard evaluated against current files: passes
  (a=0, b=1, c=1/1); the old unscoped guard false-triggers
  on the target-only reading (old line in fixes note = 0).

## What this buys / does not buy

Buys: the fence note's two descriptive claims become exact —
named counting predicates and a file-scoped STOP guard that
cannot false-trigger — with payloads provably untouched.
Does not buy: applied edits here, applied N1/N2 or F1–F9, a
seeded ledger, dedupe/dispatch state, or % movement —
closes=0, delta_paid=0, caps frozen. No dispatch/cap
raise/same-shape retry authorised here.

RESULT swarm116_ledger_fence_nits_fix verdict=2_nits_exact_find_replace_ready source=drafts/swarm116_ledger_fence_review.md target=drafts/swarm116_ledger_fence_nit_fix.md nit1=exact_metric_predicate_lstrip_36to36_dev_36to37_verb_literal_36to36_both_contains_72to72_dev_72to73_verb nit2=scoped_STOP_guard_a_devline_fixes_0_b_devfind_nitfix_N2replace_1_c_N1N2find_fixes_1_1 find_counts=1_1 replace_pre=0_0 simulated_apply_payload_blocks_unchanged=4/4 headings_unchanged=ok fence_note_triple_substrings=9_to_9 quad=8_to_8 edits=0_except_this_note git_writes=0 lean_run=0 gha_run=0 dispatched=0 closes=0 H2_open EXIT:0

## Friction footer
- Trouble: both nits were prose-only, yet each needed a
  multi-file re-derivation to fix safely (four counting
  predicates; guard clauses split across two files). Rule
  (from the review, applied here): name the exact counting
  predicate, and state file + expected count per STOP-guard
  clause. Measure: FIND counts 1/1, REPLACE pre 0/0, payload
  blocks 4/4 unchanged under simulated apply.
- What worked: simulating both edits in memory and checking
  payload-block/heading invariance, plus evaluating the
  scoped guard against current file state, made "prose-only,
  no payload consequence" a measured claim. Guessed: nothing
  load-bearing; leaving the friction-footer shorthand
  unedited is a judgement call, flagged in Nit 2 above.
