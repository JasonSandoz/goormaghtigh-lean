# swarm116 — agents order-fixes review (descending anchors / pointer FINDs)

Audit note, 2026-12-21. Read-only except this note; **no agents.md
edit, git, Lean, or GHA.** Verifies
`drafts/swarm116_agents_order_fixes.md` against live `agents.md`
(4,487 lines, sha256
`6ef2a3dddfafa044486f485877026a1d421f0a323b1707728ac1eedc94a790b2`,
unchanged from fixes note) and
`drafts/swarm116_agents_rules_trimmed.md`. H2 OPEN; closes=0.

## Verdict: PASS (one cosmetic nit, no apply impact)

Corrected order and both pointer FIND-REPLACEs are paste-safe as
written, single uncommitted apply.

## Descending anchors — verified

736 > 664 > 626 > 613 > 551 > 467, strictly descending; each
insertion sits below every later step's anchor, so no step moves
a later anchor (pre-insertion numbers stay valid throughout).
Anchor lines read back exact, each unique as a full line:

- @736 `  that can actually be embedded in a single-file submission.`
  before :737 LTS bullet.
- @664 `  the log, not STATUS, meanwhile (swarm9/10/11 below).`
  (:665 blank, :666 LTS heading).
- @626 `  dispatch does not reorder acceptance/fold-in.`
  (Dispatch :622–626) — correctly before @613, since Rule 2
  (+23 at :613) would shift it to :649.
- @613 `  before dispatch.` (Acceptance :608–613) before
  :614 Provenance bullet.
- @551 `   new prep.` before :552 item 8.
- @467 `   and again swarm66 on the same absence).` before
  :468 Supersession; contiguous Rule 1+3a block, top-down
  within block fine.

Original-order defect confirmed arithmetically: Hunk 2 (+51
@467) shifts :613→:664, :626→:677, :664→:715. Net recount:
core 30+21+23+12+27 = 113; pointers +2+2 = 117; +3 prune = 120.

## Pointer FINDs — verified

- **FIND-REPLACE A** (trimmed sheet): both FIND blocks (order
  section, 22 lines; Pointers section, 6 lines) occur exactly
  once verbatim in `swarm116_agents_rules_trimmed.md`;
  REPLACE blocks absent (not yet applied). Applying A is
  optional; fixes note supersedes either way.
- **FIND-REPLACE B** (@664 Documentation → Rule 2): FIND
  3-line block occurs exactly once in agents.md; REPLACE adds
  dash bullet + 2-space continuation (+2), blank before LTS
  heading preserved.
- **FIND-REPLACE C** (@551 Brief item 7 → Rule 4): FIND
  3-line block (:550–552) occurs exactly once; REPLACE adds
  3-space-indent pointer (+2) before item 8. `check-prep` /
  `Zero-import prep` still 0 hits in agents.md, so sheet's
  original anchor indeed does not exist. Rule 4 lands at
  step 1, so pointer never dangles mid-apply; steps 2–3
  forward-reference Rules 2/1 (steps 4/6), hence single
  uncommitted apply / no commit between steps stands.

## Nit (cosmetic only)

Fixes note says bare `   new prep.` is "not unique" citing
:4344 `  before any new prep. START-token…`. Mechanically the
3-space full line is unique (count 1; :4344 differs in indent
and prefix). FIND C's 3-line context is still the safer anchor
— keep it; only the justification is overstated. Cosmetic
ranges also re-verified: Caps :604–607 / Dispatch :622–626
non-contiguous; swarm8 entry :1072–1088.

RESULT swarm116_agents_order_review audit_only=1 executed=0 verdict=PASS descending=736_664_626_613_551_467 anchors_unique=6/6 findA_in_trimmed=1+1 findB_in_agents=1 findC_in_agents=1 pointer_lines=2+2 core=113 net=117 net_prune=120 nit=bare_new_prep_actually_unique agents_md_sha_unchanged=6ef2a3dd agents_md_edited=0 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: nothing material; anchor/FIND verification was a
  single mechanical pass (line reads + verbatim block counts).
- Guessed: nothing; sole discrepancy (bare `new prep.`
  uniqueness) settled by count, not judgement.
- Rule that would help: "uniqueness claims in apply sheets
  carry the mechanical count (count=1) next to the anchor."
  Measure: next apply sheet, every FIND/anchor claim has a
  count, zero overstated non-uniqueness justifications.
