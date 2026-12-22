# swarm116 — agents.md apply-order fixes (corrected bottom-up + pointer anchors)

Audit note, 2026-12-21. Read-only except this note; **no agents.md
edit, git, Lean, or GHA.** Implements the two defects in
`drafts/swarm116_agents_trimmed_review.md` against
`drafts/swarm116_agents_rules_trimmed.md`. Re-verified this run:
`agents.md` still 4,487 lines, sha256
`6ef2a3dddfafa044486f485877026a1d421f0a323b1707728ac1eedc94a790b2`
(same as review); every anchor line below read back exact;
`check-prep` / `Zero-import prep` still 0 hits in agents.md.
H2 OPEN; closes=0; moves no ceiling.

## Verdict

Trimmed sheet is paste-ready **iff** applied in the corrected
descending-anchor order below (single uncommitted apply) with the
Brief-item-7 pointer anchored as in FIND-REPLACE C. Its stated
order (Hunk 3 → Hunk 2 → Hunk 1 → Pointers) is not bottom-up:
Hunk 2 (+51 at :467) shifts :613→:664, :626→:677, :664→:715, and
inside Hunk 1, 1a (+23 at :613) shifts the Dispatch anchor
:626→:649 before 1b appends to it. Anchor-text application
rescues it (all anchor phrases unique), line-number application
does not.

## Corrected strict bottom-up order (pre-insertion line numbers)

Label hunks by anchor line, not hunk number (review's rename).
Descending anchors: 736 > 664 > 626 > 613 > 551 > 467. No step
moves a later step's anchor.

1. **@736 Rule 4** (was Hunk 3, +27): after audit bullet
   :732–736 (`  that can actually be embedded in a single-file
   submission.`), before LTS bullet :737
   (`- Submission-bound files additionally obey the LTS
   constraints`). Dash bullet, 2-space continuation.
2. **@664 Documentation → Rule 2 pointer** (+2 as wrapped):
   FIND-REPLACE B below.
3. **@626 Rule 3b** (was Hunk 1b, +12): append to Dispatch
   bullet :622–626, anchor end line
   `  dispatch does not reorder acceptance/fold-in.` (unique).
   2-space continuation. **Before** Rule 2, not after: 1a above
   it would shift this anchor.
4. **@613 Rule 2** (was Hunk 1a, +23; +3 more if prune trigger
   goes in the bullet): new bullet after Acceptance :608–613
   (ends `  before dispatch.`), before Provenance :614
   (`- Provenance rides the log: runner GP is apt's version`).
   Dash bullet, 2-space continuation.
5. **@551 Brief item 7 → Rule 4 pointer** (+2 as wrapped):
   FIND-REPLACE C below. End of item 7, before item 8 (:552) —
   chosen over review's alternative (fold into step 6 after 3a):
   keeps the pointer out of the Rule 1/3a block and gives it
   its own descending anchor. 3-space indent (item-7
   continuation).
6. **@467 Rules 1 + 3a** (was Hunk 2a+2b, +30 then +21): after
   discharged-kill paragraph :448–467 (ends
   `   and again swarm66 on the same absence).`), before
   Supersession :468 (`   Supersession lands in the superseded
   sheet`). One contiguous 3-space block, Rule 1 then 3a;
   top-down *within* the block is fine.

**Single-apply only.** Steps 2–3 insert cross-references to
Rules 2/1 before those rules land (steps 4/6), and step 5's
target (Rule 4) lands at step 1. Fine in one uncommitted edit;
do not commit between steps. If staging is required, use the
dependency partial order instead — 1+3a (@467), then 2+3b
(@613/@626), then 4 (@736) + both pointers — and re-grep every
anchor text between stages, since pre-insertion numbers are
then void. Dependencies unchanged: never Rule 3 alone; never
Rule 2(b) territory-banked nor 3b without Rule 1 (sheet's
"never 2(b)" spelled out both ways — both readings true).

**Net lines (mechanical recount, paste blocks as written):**
core 30+21+23+12+27 = **113**; pointers +2+2 wrapped as below
= **117**; +3 prune trigger in Rule 2 bullet = **120** (117 if
prune goes in the adoption commit). Quote 113/117/120, not the
sheet's ~90–110.

## FIND-REPLACE A — fix the trimmed sheet's order section

In `drafts/swarm116_agents_rules_trimmed.md` (only if main wants
the sheet itself corrected; this note supersedes it either way):

FIND:
```
Apply in this order so earlier anchors stay valid; re-grep anchor
text between hunks regardless (parallel lanes may have moved it):

1. **Hunk 3 — Rule 4:** Minimal imports, after audit bullet
   (:732–736), before LTS bullet (:737).
2. **Hunk 2 — Rules 1 + 3a:** Brief item 7, after discharged-kill
   paragraph ends (:467), before Supersession (:468). Paste both
   blocks contiguously, 3-space indent, Rule 1 first.
3. **Hunk 1 — Rule 2 + 3b:** Heavy-slot, Rule 2 as new bullet
   after Acceptance (:608–613), before Provenance (:614); then
   3b appended to Dispatch bullet (:622–626), incl. Rule 1
   cross-ref clause.
4. **Pointers (one line each, no copies):** Documentation rule
   (after :664, before :666 heading) → Rule 2 ladder; Brief
   item 7 check-prep mention → Rule 4. Ladder's single home is
   Rule 2; verdict definitions' single home is Rule 1.

Never 3 alone (stamp with nothing to stamp); never 2(b) without
Rule 1. Partial order if staged: 1+3a, then 2, then 4.
Estimated net: ~90–110 lines. If smaller is required, cut Rule 3a
header to `checked_against/as_of/grep_key` before cutting any
verdict definition.
```

REPLACE:
```
Apply in this descending-anchor order (pre-insertion line
numbers; corrected per drafts/swarm116_agents_order_fixes.md —
the original Hunk 3→2→1→Pointers order was not bottom-up).
Single uncommitted apply only: steps 2–3 cross-reference rules
inserted at steps 4/6. Re-grep anchor text between hunks
regardless (parallel lanes may have moved it):

1. **@736 Rule 4:** Minimal imports, after audit bullet
   (:732–736), before LTS bullet (:737). (+27)
2. **@664 Documentation → Rule 2 pointer** (+2, FIND-REPLACE B
   in the order-fixes note).
3. **@626 Rule 3b:** appended to Dispatch bullet (:622–626),
   incl. Rule 1 cross-ref clause. (+12; before Rule 2, whose
   insertion above would shift this anchor.)
4. **@613 Rule 2:** Heavy-slot, new bullet after Acceptance
   (:608–613), before Provenance (:614). (+23)
5. **@551 Brief item 7 → Rule 4 pointer** (+2, 3-space indent,
   before item 8 at :552; FIND-REPLACE C in the order-fixes
   note — there is no "check-prep" text in agents.md to anchor
   to).
6. **@467 Rules 1 + 3a:** Brief item 7, after discharged-kill
   paragraph ends (:467), before Supersession (:468). Paste
   both blocks contiguously, 3-space indent, Rule 1 first.
   (+30+21)

Never 3 alone (stamp with nothing to stamp); never Rule 2(b)
territory-banked nor 3b without Rule 1. Partial order if
staged (re-grep anchors, pre-insertion numbers void): 1+3a,
then 2+3b, then 4 + pointers. Net: 113 core, 117 with
pointers, 120 with prune trigger in the Rule 2 bullet. If
smaller is required, cut Rule 3a header to
`checked_against/as_of/grep_key` before cutting any verdict
definition.
```

And its Pointers section, FIND:
```
## Pointers (Hunk 4, one line each)

- Documentation rule, after :664: `- Fold/status sheets quote
  banked state via Rule 2 ladder (Heavy-slot), not prose.`
- Brief item 7 check-prep: `Zero-import prep sheets: Rule 4
  three-list + per-name core citations (Minimal imports).`
```
REPLACE:
```
## Pointers (2 lines each as wrapped; anchors in
drafts/swarm116_agents_order_fixes.md FIND-REPLACE B/C)

- Documentation rule @664 → Rule 2 ladder (dash bullet,
  2-space continuation, before :665 blank / :666 heading).
- Brief item 7 @551 → Rule 4 (3-space indent, before item 8
  :552; no "check-prep" anchor exists in agents.md).
```

## FIND-REPLACE B — Documentation pointer in agents.md (step 2)

FIND (unique; :664–666):
```
  the log, not STATUS, meanwhile (swarm9/10/11 below).

## Left-to-Solve (LTS) constraints for submission files
```
REPLACE:
```
  the log, not STATUS, meanwhile (swarm9/10/11 below).
- Fold/status sheets quote banked state via Rule 2 ladder
  (Heavy-slot), not prose.

## Left-to-Solve (LTS) constraints for submission files
```
New bullet is last in Documentation rule; blank line before the
LTS heading preserved. +2 lines.

## FIND-REPLACE C — Brief item 7 pointer in agents.md (step 5)

The sheet's "Brief item 7 check-prep mention" has no anchor:
`check-prep` occurs 0 times in agents.md, no line/indent given.
Anchor instead at the end of item 7. FIND must include the
preceding line — bare `   new prep.` is **not** unique
(also :4344 `  before any new prep. START-token…`); the
three-line block below is unique (:550–552):

FIND:
```
   plus any owed superseded-sheet banner, before
   new prep.
8. Friction footer required: trouble, guess, one rule.
```
REPLACE:
```
   plus any owed superseded-sheet banner, before
   new prep.
   Zero-import prep sheets: Rule 4 three-list + per-name core
   citations (Minimal imports).
8. Friction footer required: trouble, guess, one rule.
```
3-space indent matches item-7 continuation (items' sub-paragraphs
:448–551); pointer text is the sheet's, re-wrapped to file width.
+2 lines. Lands after step 4 (@613) and before step 6 (@467), so
neither moves its anchor; Rule 4 itself already inserted at
step 1, so this pointer never dangles even if inspected mid-apply.

## Cosmetic cross-ref fixes (optional, same sheet header)

Review-flagged sloppy ranges, re-verified: "caps+dispatch
:605–626" → Caps bullet :604–607 and Dispatch :622–626
(non-contiguous); "swarm8 :1075–1087" → entry :1072–1088
(heading :1072, `OfNat` failure :1074–1075). No anchor impact.

RESULT swarm116_agents_order_fixes audit_only=1 executed=0 corrected_order=@736_R4_@664_docptr_@626_3b_@613_R2_@551_brief7ptr_@467_R1+3a descending=1 single_apply_only=1 brief7_anchor=@551_before_item8_l552_indent3 find_replace=A_sheet_order_B_docptr_C_brief7ptr pointer_lines=2+2 core_lines=113 net=117 net_with_prune=120 agents_md_sha_unchanged=6ef2a3dd agents_md_edited=0 delta_paid=0 closes=0 grh=1 EXIT:0

## Friction footer

- Slowed by: hunk-number vs apply-step numbering in the trimmed
  sheet (Hunk 1 applied third, pointers "Hunk 4" anchored
  mid-file) — order had to be re-derived by simulating shifts;
  `   new prep.` non-unique as a FIND, needed the :550 context
  line.
- Guessed: Brief-pointer home @551 over review's fold-into-@467
  alternative (both valid; @551 keeps its own anchor and stays
  out of the Rule 1/3a block — main can flip it, order then
  drops step 5 into step 6). Pointer wraps (+2 each) chosen to
  match file width over the sheet's "one line each".
- Rule that would help: "apply sheets name hunks by anchor line,
  state order as descending anchor lines, and every pointer
  carries its own FIND block + indent; net-line estimate from
  mechanical count, not inherited." Measure: next apply sheet,
  zero anchors moved under its stated order, estimate within
  ±2 of mechanical count.
