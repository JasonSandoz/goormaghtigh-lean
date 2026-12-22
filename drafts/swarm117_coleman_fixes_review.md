# swarm117 lane65 — review: Coleman package fixes vs review fixes 1–5

Scope: `drafts/swarm117_coleman_package_fixes.md` (lane60)
audited against the 5 fixes (+2 minors) in
`drafts/swarm117_coleman_package_review.md` (lane51), the
package `drafts/swarm117_coleman_adoption_package.md`
(lane45), and live anchors in `drafts/gen_t8_promotion.py`,
`drafts/coleman_t8_promotion.py`, `OBLIGATIONS.md`,
`STATUS.md`/`README.md`/`plan.md`. This file is the only
write; nothing applied, no Lean/GHA/git/CAS. Label/row
mathematics not re-audited (main step-1 gate). Ceilings
unchanged throughout: H2 OPEN, `true_ann=0`, promotions=0,
t8 not closed, slice y=0 mod 12, shadow c=19980 mod 3^10
only, nothing uploadable; adoption flips presence only.

## Verdict

**Not main-ready as a set — two small corrections owed,
then ready; no new drafting lane.** Fixes 2, 3, 5 and both
minors pass as written (exact strings/anchors verified
below). Fix 1 faithfully implements review fix 1 but
introduces/leaves a rename loophole against fix 2's
hard-coded AST keys (correction A). Fix 4's §12 anchor
misidentifies the first friction footer, giving main two
contradictory placement anchors (correction B). Both
corrections are one-line edits main can make to the fixes
sheet before executing; executing the sheet verbatim as-is
risks a mis-placed §12 or a verification step that rejects
a package-legal rename. Default-decisions condition from
lane51 stands: adopt-as-is + rKnown deferred only.

## Per-fix audit

### Fix 1 (default-only scope) — PASS vs review, correction A owed

- Executable-combinations bullet, step-2 replacement, and
  deletion of step 6C's dead row-98 parenthetical all
  present, correctly located (step 1 first bullet; step 2
  sentence; 6C trailing parenthetical), and cover exactly
  review fix 1's four STOP cases: split L1-B, fold L3,
  drop row 96/97, row-98-now. Rationale (steps 6–7 hard-code
  11 rows 87–97, §10 ranges, companion B, delta C; no
  row-98 text/§12-intro replacement exists) is accurate.
- **Correction A (rename/edit loophole):** package step 3
  still permits renaming gen keys
  `fused_field_name_statement`/`p0_gate_field_name` (with
  row 94/95 parenthetical deletion), and step 8's grep
  allows both-renamed; but fix 2's AST snippet hard-codes
  the original 11 keys and would reject a renamed block,
  and fix 1's STOP list does not mention rename. Likewise
  "adopt the 11 texts substantially as-is" vs package
  step 1 "any edit to a label text forces the matching row
  text to be re-issued" leaves non-verbatim edits in limbo:
  no re-issued row text exists in the package. Add to
  fix 1's STOP list: "rename any gen key, or edit any label
  text beyond the step-1 partner-paired wording already in
  the rows block ⇒ STOP, re-issue" — or parametrise the
  AST `want` dict. The STOP-list version is one line and
  matches the sheet's own anti-improvisation rule.

### Fix 2 (step-8 verification) — PASS

- AST snippet logic verified this slot in-memory (not
  applied): the labels-sheet block
  (`swarm117_coleman_labels.md` §1) parses to exactly the
  11 keys in gen order, every value an `ast.Constant`
  non-empty string (implicit concatenation collapses to a
  single Constant; lengths 424–1233 chars), so the snippet
  accepts the intended paste. It rejects dropped/renamed/
  reordered keys, empty/whitespace strings, and `+`-
  concatenated values — strictly stronger than
  `missing_main_labels()` (`coleman_t8_promotion.py:130-152`,
  counts only `None` among keys present; semantics as
  lane60 states). Failure modes are fail-closed
  (AssertionError/AttributeError), never silent pass.
  Implicit repo-root cwd matches the named light-check
  commands' `drafts/…` paths.
- Named commands + quotable `ADOPTED_BLOCK_OK keys=11
  nonempty=11` and `labels_missing=0`/`lean_fused_ready=1`
  RESULT: as review fix 2 required; presence-only qualifier
  retained.
- Selftest replacement exact: old tuple at
  `coleman_t8_promotion.py:276-277` verbatim; replacement
  `("lean_ready_labels_adopted", cert["lean_fused_ready"]
  and cert["main_labels_missing"] == [])` preserves the
  list bracket and cannot be satisfied by deleting the
  check. Note it is a substring replacement of the tuple
  only — the trailing `]` of `checks = […]` stays.

### Fix 3 (de-stale scope) — PASS, one ambiguity to note

All four review items present with exact old strings
verified live: gen comment `:143-144`, `emit_fused()`
TODO `:546-550`, refusal `:560-564` (gate
`fused-not-staffed`, empty-list message post-adoption —
correctly diagnosed), ceiling string `:253`
("fused Lean promotion blocked on MAIN_LABELS; " verbatim;
replacement keeps "closes no curve/leaf; H2 open; nothing
uploadable"). Gate rename to
`fused-emission-not-implemented` has no code consumers
(grep: only the refuse site + prose sheets), so no
downstream break. Refusal itself stays; wording only.
- Ambiguity (non-blocking if read as substring replace):
  gen `:144` continues "…entry is None. L2 is audited and"
  into the L2-audit comment `:145-149`. Lane60's quoted old
  string ends at "None.", so a substring replacement
  preserves " L2 is audited and…" after the new text —
  correct — but a whole-line replacement would orphan the
  L2 comment. Main: substring-replace, keep the suffix.
  Same for the TODO: replacement ends at "…row 98 owed\n
  at emission." and the following "Forbidden shapes:…"
  docstring lines must stay.

### Fix 4 (insertion anchors) — FAIL as written, correction B

- Delta C anchor: substantively right (newest head delta,
  before the "Dated delta 2026-12-21 ~09:03 PST" paragraph,
  after the status-vocabulary paragraph) but the line cite
  is off by one: that paragraph is at `OBLIGATIONS.md:15`,
  not `:14` (`:14` is blank). Anchor-string-governs rule
  saves it; fix the cite.
- **§12 anchor wrong:** lane60 says "§11 `:2382-3448`,
  first footer `## Friction footer (swarm63 …)` at `:3611`;
  anchor is that footer heading". Live file: §11 heading
  `:2382`, §11 ends `:3448`, but the first friction footer
  is `## Friction footer (swarm52 5/10, OBLIGATIONS.md
  only)` at `:3449`, followed by swarm53/55/60/61/62
  footers before swarm63 at `:3611` (EOF `:3840` correct).
  The instruction thus carries two contradictory anchors:
  "immediately AFTER §11 and BEFORE the friction footers"
  (⇒ insert at `:3449`) vs "anchor is that [swarm63]
  footer heading" (⇒ insert at `:3611`, splitting the
  footer block after six footers). **Correction B:**
  replace "first footer `## Friction footer (swarm63 …)`
  at `:3611`" with "first footer `## Friction footer
  (swarm52 5/10, OBLIGATIONS.md only)` at `:3449`", and
  delta cite `:14`→`:15`. Lane60's "What was checked"
  repeats both errors ("`OBLIGATIONS.md:14` first head
  delta… first friction footer `:3611`"), so its anchor
  re-verification claim does not hold for fix 4.

### Fix 5 (STATUS.md + minors) — PASS

- Sweep item present (grep `labels_missing|lean_fused_ready`
  across STATUS/README/plan; fold at ceiling or explicit
  same-turn deferral). Live grep this slot: STATUS.md hits
  exactly `:67-68` and `:124`; README.md/plan.md no hits —
  as lane60 states. Both old strings verbatim in STATUS.md;
  replacements keep the presence-only qualifier and the
  emission/Lean/axiom/mutation debt, and correctly re-order
  the blocker to emission first. Sequencing note: appended
  to step 8, so main should land the STATUS fold only
  after the AST + RESULT checks in the same step pass
  (whole-package stop rule covers revert, but don't quote
  the flipped STATUS before the check).
- Minors both present and correct: step 0 "numbered rows
  still end at 86 (file continues §10/§11/footers)" plus
  "(repo root, not `drafts/`)" for
  `h2_coleman_branchA_p3_bridge.lean:235-241` (verified:
  file at repo root, `lead_spec` at `:235-241`, no
  `drafts/` copy); step 3 divisor-bracket grep scoped to
  D0 brackets `[(0,0)…]`/`[(1,0)…]` with `X = 2x+1` tag,
  `[P-infinity]`/`[S-infinity]` false-flag excluded
  (ellipsis is semantic, not a literal grep pattern — main
  reads it as such).

## Set-level check

- Coverage: 5/5 review fixes + 2/2 minors addressed, each
  with location + paste-ready text; nothing in lane51 left
  unimplemented, nothing extra smuggled in (gate rename and
  STATUS reflow are within fix 3/5 wording latitude and
  flagged as guessed by lane60).
- Consistency: ceilings identical across package, review,
  fixes; presence-only qualifier survives every replacement
  string; no fix reopens row numbering or companion A/B/C
  text. The only cross-fix inconsistency is correction A
  (fix 1 scope vs fix 2 hard-coded keys vs package step 3
  rename option).
- With corrections A+B applied to the fixes sheet, the set
  is main-ready for the default combination only
  (adopt-as-is, no rename, rKnown deferred); any
  non-default still STOPs for a re-issued rows block.

## What was checked / not checked

Measured this slot: fixes sheet vs review fixes 1–5 +
minors line-by-line; live anchors — gen `:143-164`,
`:543-564`; promotion `missing_main_labels()` `:130-152`,
ceiling `:253`, selftest `:276-277`; STATUS `:67-70,124`
exact old strings, README/plan grep-empty; OBLIGATIONS
head delta `:15`, §11 `:2382-3448`, footers
`:3449` (swarm52) … `:3611` (swarm63), EOF `:3840`;
labels-sheet block AST shape (11 keys, Constant strings);
AST snippet accept/reject behaviour in-memory on the
labels block and synthetic mutations; `fused-not-staffed`
consumers by grep. Not verified: label/row mathematics
(main step-1 gate), light-check RESULT (not run;
`labels_missing=11` by direct read), whether main prefers
default vs alternative decisions.

## Friction footer

- Trouble: lane60's anchor re-verification claimed
  "`OBLIGATIONS.md:14` first head delta… first friction
  footer `:3611`" — both wrong (delta `:15`; first footer
  swarm52 `:3449`, swarm63 is the seventh footer), and
  fix 4 then told main the wrong heading governs. The
  sheet's own rule (pair line number with greppable
  heading) was followed in form but the heading was never
  grepped for "first". Rule: an anchor claimed as
  first/last/only ships with the grep that proves
  extremality (e.g. `grep -n '^## Friction footer' |
  head -1`), not a single line read. Measure: next fixes
  sheet's extremal anchors cite the extremality grep.
- Trouble: fix 2 strengthened verification by hard-coding
  the 11 keys, silently narrowing the package's legal
  rename option (step 3) without fix 1's STOP list noticing
  — a cross-fix interaction neither sheet checked. Rule:
  when a verification fix hard-codes names/order, grep the
  package for options that vary those names and either
  STOP-list or parametrise them in the same sheet.
  Measure: next verification snippet ships with its
  hard-coded identifiers cross-checked against package
  options.
- Guessed: corrections A/B classified main-applicable
  one-liners rather than re-issue-blocking, since both
  have a unique correct form derivable from live anchors.
  Measured: anchors/strings/AST behaviour above. Not
  verified: mathematics, RESULT lines.
