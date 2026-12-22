# swarm116 — trimmed agents.md rules: anchor/hunk/order audit

Audit note, 2026-12-21. Read-only except this note; **no agents.md
edit, git, Lean, or GHA.** Subject:
`drafts/swarm116_agents_rules_trimmed.md` (199 lines) against current
`agents.md` (4,487 lines, sha256
`6ef2a3dddfafa044486f485877026a1d421f0a323b1707728ac1eedc94a790b2`
at audit time; HEAD `850d710`, agents.md unmodified in tree).
H2 OPEN; closes=0; this audit moves no ceiling.

## Verdict

**Anchors/hunks: PASS. Bottom-up claim: FAIL as stated (fixable,
low severity). Paste-ready: conditional** — apply by unique anchor
text with re-grep (as the sheet itself also says) and it lands
cleanly; apply by the stated order using pre-insertion line numbers
and two anchors have moved. Corrected order below makes every
pre-insertion anchor literally valid.

## Anchors verified (all exact, all anchor phrases unique in agents.md)

- **Hunk 2a+2b after :467, before :468** ✓. Discharged-kill
  paragraph is exactly :448–467 (ends "…swarm66 on the same
  absence)."); :468 begins "Supersession lands…". Both blocks
  3-space indent, matching Brief item 7 continuation (item starts
  :418, item 8 at :552). Paste contiguously, Rule 1 then 3a.
- **Hunk 1a after :613, before :614** ✓. Acceptance bullet exactly
  :608–613 (ends "…before dispatch."); :614 Provenance bullet.
  Dash bullet + 2-space continuation matches Heavy-slot style.
- **Hunk 1b append to Dispatch bullet :622–626** ✓ (ends "…does not
  reorder acceptance/fold-in."). 2-space continuation correct.
- **Hunk 3 after :736, before :737** ✓. Audit bullet :732–736,
  :737 LTS bullet, both in Minimal imports (heading :716).
  Dash bullet + 2-space continuation correct.
- **Documentation pointer after :664, before :666 heading** ✓
  (:660–664 STATUS as-of bullet; :665 blank; :666 LTS heading).
  Inserting after :664 puts the new bullet last in Documentation
  rule, blank line preserved before heading.
- **Novelty grep** ✓: `banked|territory|zero-import|queue stamp|
  checked_against|swarm116` = 0 hits each in agents.md — no
  duplicate-rule collision.
- Cross-ref ranges mostly exact: discharged-kill :448–467 ✓,
  Acceptance :608–613 ✓. Two sloppy ranges (cosmetic, inherited
  from review RESULT): "caps+dispatch :605–626" — Caps bullet is
  :604–607 and Dispatch :622–626, non-contiguous (review body
  :106 had it right as two ranges); "swarm8 :1075–1087" — entry
  is :1072–1088 (heading :1072, `OfNat` failure :1074–1075,
  measure ends :1088).

## Bottom-up order: the flaw

Stated order is Hunk 3 (:736) → Hunk 2 (:467) → Hunk 1
(:613/:626) → Pointers (:664 + Brief 7). That is **not**
bottom-up: Hunk 2 (+51 lines at :467) shifts :613→:664,
:626→:677, :664→:715 before Hunks 1/4 run; and inside Hunk 1,
inserting 1a (+23 at :613) shifts the Dispatch anchor
:626→:649 (pre-Hunk-2 numbering) before 1b appends to it.
The sheet's "re-grep anchor text between hunks regardless"
rescues it in practice — every anchor phrase above is unique —
but "apply in this order so earlier anchors stay valid" is false
for line-number application.

**Corrected strict bottom-up order (pre-insertion numbers):**

1. Hunk 3, Rule 4 after :736 (+27).
2. Documentation pointer after :664 (+1 if truly one line; as
   written in the sheet it wraps to 2).
3. Hunk 1b, 3b appended to Dispatch bullet ending :626 (+12).
4. Hunk 1a, Rule 2 after :613 (+23; +3 more if prune trigger
   goes in the bullet rather than the adoption commit).
5. Hunk 2 after :467: 2a (+30) then 2b (+21) as one contiguous
   block — top-down *within* the block is fine.
6. Brief-item-7 → Rule 4 pointer: **no anchor given** in the
   sheet ("check-prep" occurs 0 times in agents.md; no line, no
   indent specified). Fix: fold it into step 5 as a third
   3-space paragraph/sentence immediately after 3a (review
   :89/:152 intends "from Brief item 7, after Rules 1+3a"), or
   anchor it after :551 before item 8 (:552) as its own step
   between 4 and 5. As written it is the one non-paste-ready
   piece.

Also rename on the apply sheet: hunk numbers (1=Heavy, 2=Brief,
3=Minimal, 4=pointers) vs apply steps invite exactly this
confusion; label hunks by anchor line instead.

## Size recount

Paste blocks as written: 2a 30 + 2b 21 + 1a 23 + 1b 12 + Hunk 3
27 = **113 core lines**, +2 pointers (one line each, reformatted)
+3 prune = **118** (120 if pointers pasted with their wraps).
Sheet's "~90–110 net" understates by ~8–10 even before
pointers/prune; inherited from review, not recounted. Still
acceptable on 4,487 lines, but quote 113/118, not 90–110.

## Dependencies (checked, sound)

Never Rule 3 alone ✓ (3a stamps Rule 1 verdicts; 3b cites Rule 1
+ 2(c)); Rule 2(b) territory-banked and 3b both need Rule 1 ✓
(sheet's "never 2(b)" is ambiguous between those two — both
readings true, spell it out); partial order 1+3a → 2(+3b) → 4 ✓,
with pointers only after their targets (Doc→Rule 2, Brief→Rule 4).
Verdict definitions single-homed in Rule 1, ladder in Rule 2 ✓.

RESULT swarm116_agents_trimmed_review audit_only=1 executed=0 anchors_pass=5of5_unique novelty_grep0=1 bottom_up_as_stated=0 corrected_order=R4_l736_docptr_l664_3b_l626_R2_l613_R1+3a_l467 brief7_pointer_anchor=missing_fix_fold_into_hunk2 core_lines=113 net_with_pointers_prune=118 claimed_90_110=understated agents_md_edited=0 delta_paid=0 closes=0 grh=1 EXIT:0

## Friction footer

- Slowed by: hunk numbering vs apply-step numbering (Hunk 1
  applied third, pointers = "Hunk 4" applied last but anchored
  mid-file) — had to simulate line shifts to see the order claim
  fail; Brief pointer anchor absent, so its intended home had to
  be recovered from the review sheet.
- Guessed: nothing factual; corrected-order step 6 offers two
  homes for the Brief pointer, main picks. Line counts are
  mechanical counts of the paste blocks as written.
- Rule that would help: "apply sheets name hunks by anchor line
  and state order as descending anchor lines; every pointer
  carries its own anchor + indent" — would have caught both
  defects at draft time. Measure: next apply sheet, zero anchors
  moved under its stated order, net-line estimate within ±2 of
  mechanical count.
