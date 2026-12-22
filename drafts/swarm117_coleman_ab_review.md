# swarm117 lane78 — review: Coleman corrections A/B vs fixes review

Scope: `drafts/swarm117_coleman_corrections_ab.md` (lane74)
audited against corrections A/B in
`drafts/swarm117_coleman_fixes_review.md` (lane65), the
fixes sheet `drafts/swarm117_coleman_package_fixes.md`
(lane60), and live `OBLIGATIONS.md` anchors. This file is
the only write; nothing applied, no Lean/GHA/git/CAS.
Label/row mathematics not re-audited (main step-1 gate).
Ceilings unchanged: H2 OPEN, `true_ann=0`, promotions=0,
t8 not closed, slice y=0 mod 12, shadow c=19980 mod 3^10
only, nothing uploadable; adoption flips presence only.

## Verdict

**Main-ready for the default combination only** —
adopt-as-is, no rename, rKnown deferred — once main
applies corrections A+B (five substring edits total, see
below) to the lane60 fixes sheet before executing it.
No new drafting lane. Two cosmetic nits in lane74's echo
handling (below) do not block: neither leaves an
operative anchor or STOP case wrong. Any non-default
(split L1-B, fold L3, drop row 96/97, row-98-now, rename,
non-verbatim label edit) still STOPs for re-issue.

## Correction A — PASS

- Implements lane65's STOP-list version verbatim: the
  added clause "rename any gen key, or edit any label text
  beyond the step-1 partner-paired wording already in the
  rows block ⇒ STOP, re-issue" is exactly lane65's
  suggested text, correctly placed in fix 1's EXECUTABLE
  COMBINATIONS bullet. "Any gen key" (broader than the
  package step-3 pair `fused_field_name_statement` /
  `p0_gate_field_name`) matches fix 2's hard-coded 11-key
  AST `want` dict, so the rename loophole is fully closed,
  and the label-edit clause closes the "substantially
  as-is" vs step-1 re-issue limbo.
- Old substring occurs exactly once in lane60 (verified
  this slot); replacement preserves the original tail
  ("anything; steps 6–7 hard-code 11 rows 87–97, …"), so
  the rationale sentence survives intact. The resulting
  "⇒ STOP, re-issue; stop the whole package before
  pasting anything" is redundant but unambiguous —
  acceptable for a one-substring edit.

## Correction B — PASS (operative), two echo nits

- Operative edits exact and unique in lane60 (each old
  substring count = 1, verified this slot): fix 4 step-7
  anchor "first footer `## Friction footer (swarm63 …)`
  at `:3611`" → "first footer `## Friction footer
  (swarm52 5/10, OBLIGATIONS.md only)` at `:3449`", and
  step-6C delta cite `OBLIGATIONS.md:14` → `:15`.
- Live anchors re-verified this slot:
  `grep -n '^## Friction footer' OBLIGATIONS.md | head -3`
  gives `:3449` swarm52, `:3476` swarm53, `:3498`
  swarm55; §11 ends `:3448` (blank line before the
  swarm52 footer); the "Dated delta 2026-12-21 ~09:03
  PST" paragraph is at `OBLIGATIONS.md:15` (`:14` blank).
  The new heading string matches the live `:3449` heading
  character-for-character, and "immediately AFTER §11 and
  BEFORE the friction footers" now agrees with the named
  anchor (insert at `:3449`, no footer-block split).
  Anchor-string-governs and "Never at EOF" retained.
- Nit 1 (echo quoting): lane74's second echo is quoted as
  "first friction footer `:3611`", but in lane60 that
  phrase is split across a line break ("first\nfriction
  footer `:3611`"), so the quoted string does not occur
  literally (count = 0). Main: in lane60's "What was
  checked", replace `friction footer \`:3611\`` (unique)
  with `friction footer \`:3449\` (swarm52)`. The first
  echo ("`OBLIGATIONS.md:14` first head delta" → `:15`)
  is verbatim and unique as quoted.
- Nit 2 (residual example): after A+B+echoes, one
  `:3611` / `:14` pair remains in lane60's friction
  footer as a generic "line-number anchors (`:3611`,
  `:14`, `:67`) rot" example. It is not an operative
  anchor claim, so lane74's "no stale anchor claim"
  holds operatively, but its own grep-to-zero measure
  would not literally pass. Main may optionally update
  the example to (`:3449`, `:15`, `:67`); leaving it
  historical blocks nothing.

## Application sequence for main

Apply to `drafts/swarm117_coleman_package_fixes.md`, in
any order (all old substrings unique, non-overlapping):
(1) correction A STOP-list substring; (2) correction B
step-7 footer anchor; (3) correction B step-6C delta
cite `:14`→`:15`; (4) echo "`OBLIGATIONS.md:14` first
head delta" → `:15`; (5) echo `friction footer
\`:3611\`` → `friction footer \`:3449\` (swarm52)` in
"What was checked". Note lane74's header "exactly two
corrections, each a one-line edit" undercounts: B is two
operative substrings plus two echoes — apply all five,
not two. Then execute the fixes sheet for the default
combination only, per lane65's set-level condition
(fixes 2, 3, 5 and both minors already passed there;
fix 3's substring-replace caution and fix 5's
STATUS-after-check sequencing note still apply).

## What was checked / not checked

Measured this slot: lane74 A/B text vs lane65 corrections
A/B; every old substring's occurrence count in lane60
(A, B-operative ×2, echo 1: exactly 1 each; echo 2 as
quoted: 0, line-break split); in-memory simulation of
A+B+echoes leaving only the friction-footer example
`:3611`/`:14`; live `OBLIGATIONS.md` first three footer
headings, §11 end `:3448`, delta paragraph `:15`; package
step-3 rename permission and step-8 both-renamed grep
(the loophole A closes). Not verified: label/row
mathematics (main step-1 gate), AST snippet behaviour
(lane65 in-memory check taken as given), any RESULT line
(nothing run).

## Friction footer

- Trouble: lane74 quoted an echo string ("first friction
  footer `:3611`") from memory of the rendered text, not
  from the raw file, where a line break splits it — a
  literal find-replace by main would miss. Rule: quoted
  old substrings in a correction sheet are copied from
  raw file bytes and count-checked (`grep -c` / substring
  count = 1) before shipping, line breaks included.
  Measure: next correction sheet's every quoted old
  string verifies count ≥ 1 verbatim in its target.
- Trouble: lane74's header promised "exactly two
  corrections, each a one-line edit" while correction B
  alone is four substrings (2 operative + 2 echoes), and
  a fifth stale-anchor example survives in lane60's
  friction footer. Rule: a correction sheet's header
  states the total substring-edit count main must apply,
  and its grep-to-zero claim is checked against the
  whole target file, friction footer included. Measure:
  next sheet's stated edit count equals its enumerated
  substrings; post-edit grep of old strings is zero or
  each survivor is named as historical.
- Guessed: both nits classified non-blocking because no
  operative anchor/STOP case is affected and each has a
  unique obvious resolution. Measured: substring counts
  and live anchors above. Not verified: mathematics,
  RESULT lines.
