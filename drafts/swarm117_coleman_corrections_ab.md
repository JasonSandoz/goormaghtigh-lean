# swarm117 lane74 — exact corrections A/B to Coleman fixes sheet

Draft only: this file is the only write; nothing applied, no
Lean/GHA/git/CAS. Source: corrections A/B in
`drafts/swarm117_coleman_fixes_review.md` (lane65), applied
to `drafts/swarm117_coleman_package_fixes.md` (lane60).
Exactly two corrections, each a one-line edit main makes to
the fixes sheet before executing it. Ceilings unchanged:
H2 OPEN, `true_ann=0`, promotions=0, t8 not closed, slice
y=0 mod 12, shadow c=19980 mod 3^10 only, nothing
uploadable; adoption flips presence only. With A+B applied,
per lane65 the set is main-ready for the default
combination only (adopt-as-is, no rename, rKnown deferred).

## Correction A — close the rename/edit loophole (fix 1 STOP list)

Why: package step 3 still permits renaming gen keys
`fused_field_name_statement`/`p0_gate_field_name` and step
8's grep allows both-renamed, but fix 2's AST snippet
hard-codes the original 11 keys and would reject a renamed
block; likewise "substantially as-is" vs package step 1
"any edit to a label text forces the matching row text to
be re-issued" leaves non-verbatim edits in limbo (no
re-issued row text exists). STOP-list version chosen over
parametrising the AST `want` dict (one line, matches the
sheet's anti-improvisation rule).

In fix 1's EXECUTABLE COMBINATIONS bullet, replace the
exact substring:

```markdown
  L1-B, fold L3 into L1, drop row 96 or 97 to decisions-only,
  or row-98-now ⇒ STOP the whole package before pasting
```

with:

```markdown
  L1-B, fold L3 into L1, drop row 96 or 97 to decisions-only,
  row-98-now, rename any gen key, or edit any label text
  beyond the step-1 partner-paired wording already in the
  rows block ⇒ STOP, re-issue; stop the whole package
  before pasting
```

i.e. the one added STOP clause is: "rename any gen key, or
edit any label text beyond the step-1 partner-paired
wording already in the rows block ⇒ STOP, re-issue".
Nothing else in fix 1 changes; the existing rationale
(steps 6–7 hard-code 11 rows 87–97, §10 ranges, companion
B, delta C) now also covers the hard-coded AST keys.

## Correction B — §12 anchor: first footer is swarm52 at :3449 (fix 4)

Why: lane60's anchor names the swarm63 footer at `:3611`
(the seventh footer) as "first footer", contradicting its
own "immediately AFTER §11 and BEFORE the friction
footers" (⇒ insert at `:3449`); executing verbatim risks
inserting §12 at `:3611`, splitting the footer block after
six footers. Verified live this slot:
`grep -n '^## Friction footer' OBLIGATIONS.md | head -3`
gives `:3449` swarm52, `:3476` swarm53, `:3498` swarm55;
§11 ends `:3448`; the "Dated delta 2026-12-21 ~09:03 PST"
paragraph is at `OBLIGATIONS.md:15` (`:14` is blank).

In fix 4's step-7 replacement block, replace the exact
substring:

```markdown
(`OBLIGATIONS.md` §11 `:2382-3448`, first footer
`## Friction footer (swarm63 …)` at `:3611` this slot;
```

with:

```markdown
(`OBLIGATIONS.md` §11 `:2382-3448`, first footer
`## Friction footer (swarm52 5/10, OBLIGATIONS.md only)`
at `:3449` this slot;
```

Same correction, delta cite in fix 4's step-6C block:
replace "(`OBLIGATIONS.md:14` this slot;" with
"(`OBLIGATIONS.md:15` this slot;". Apply the identical
substitution to the two echoes in lane60's "What was
checked" ("`OBLIGATIONS.md:14` first head delta" →
"`:15`"; "first friction footer `:3611`" → "`:3449`
(swarm52)") so the sheet carries no stale anchor claim.
Anchor-string-governs wording and "Never at EOF after the
footers" stay as written.

## What was checked / not checked

Measured this slot: lane65 corrections A/B text; lane60
fix 1 STOP-list wording and fix 4 anchor blocks verbatim
(old substrings above copied from the sheet); live
`OBLIGATIONS.md` extremal anchors by grep (first footer
swarm52 `:3449`, delta paragraph `:15`, §11 end `:3448`).
Not verified: label/row mathematics (main step-1 gate),
AST snippet behaviour (lane65 in-memory check taken as
given), any RESULT line (nothing run).

## Friction footer

- Trouble: correction B is "one-line" in the operative
  fix-4 block but the same two wrong anchors echo in
  lane60's "What was checked", so a literal one-line edit
  would leave the sheet self-contradicting. Rule: a
  correction sheet states the operative edit plus every
  echo site of the corrected string in the same document,
  found by grepping the old string, not by memory.
  Measure: next correction sheet's old strings grep to
  zero remaining hits after its stated edits.
- Guessed: correction A's insertion keeps lane60's
  trailing "stop the whole package before pasting
  anything" tail after the added "STOP, re-issue" clause
  rather than rewriting the bullet, to stay a true
  one-line edit.
  Measured: old/new substrings and live anchors above.
  Not verified: mathematics, RESULT lines.
