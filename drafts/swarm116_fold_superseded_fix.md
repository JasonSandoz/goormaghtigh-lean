# swarm116 fold superseded/gap-1 fix (exact FIND→REPLACE; this note only)

Source: `drafts/swarm116_fold_fixes_review.md`, "Two side
counts that do not reproduce" (1)–(2). Target of both
substitutions: `drafts/swarm116_fold_checklist_fixes.md`
(main applies; this lane edited nothing else — no checklist,
STATUS, git, Lean, GHA, CAS). Both FIND blocks below were
count-checked verbatim in that file at audit: count=1 each.
No number/ceiling/decision change beyond correcting the two
counts: closes=0, delta_paid=0, no % movement.

## Fix A — `superseded=52` → 47 (inside Fix 8 REPLACE; propagates)

Review: `grep -c superseded agents.md` = 47 lines = 47
occurrences (case-insensitive 51); no variant gives 52.
Re-verified at this audit: 47/47 case-sensitive, 51
case-insensitive. Apply in the fixes sheet *before* using
its Fix 8 REPLACE, or correct the token while transcribing
that REPLACE into the checklist — one of the two, not both.
Recount at apply: `agents.md` is volatile, so if the count
has moved, write the fresh `grep -c` value or drop the
number; never carry 52 (or a stale 47) forward unchecked.
The substantive claim (no existing do-not-use list) is
unchanged from Fix 8; only the count token is corrected.

FIND:
```
  77-theorem enlarged file + t12 6/7 + t18 gap-1 producer brief
  as do-not-use. agents.md has no existing do-not-use list
  (grep superseded=52 rule mentions, no list) — create a dated
  list or explicitly skip; do not assume one to append to.
```
REPLACE:
```
  77-theorem enlarged file + t12 6/7 + t18 gap-1 producer brief
  as do-not-use. agents.md has no existing do-not-use list
  (grep -c superseded agents.md = 47, no list) — create a
  dated list or explicitly skip; do not assume one to append to.
```

## Fix B — `gap-1` 0/7 preamble (pattern mix; nothing propagates)

Review: the claimed targets=0 / checklist=7 pair mixes two
patterns. Literal `gap-1`: targets 0, checklist 5
(L103/105/187/227/267). Widened `gap[- ]?1`: targets 1
(STATUS:53 "(4) crack spans gap 1 on all hard slices,
GRH-ambient,"), checklist 7 (adds L184 "gap 1", L323
"gap1"). Re-verified exactly at this audit. This text sits
in the fixes sheet's grep-count preamble, inside no
REPLACE, so no checklist edit is owed for Fix B itself —
but STATUS:53 is a live "gap 1 on all hard slices" line
the widened t18 grep does not catch (no `t18` within 80
chars): eyeball it at apply, per Fix 3's floor-not-gate
warning. If main has already consumed the preamble, skip
the substitution and keep only that eyeball step.

FIND:
```
t17/t18/C19` and hits all 3: L54, L60, L76). `gap-1` hits
in targets=0, in checklist=7 — dominant spelling is the
checklist's own. kerDim widened 48 = every `kerDim=5/6`
```
REPLACE:
```
t17/t18/C19` and hits all 3: L54, L60, L76). Gap spelling
counts (pattern-named; the old 0/7 pair mixed patterns):
literal `gap-1` targets=0, checklist=5 (L103/105/187/227/
267); widened `gap[- ]?1` targets=1 (STATUS:53 "(4) crack
spans gap 1 on all hard slices" — live line, eyeball at
apply; widened t18 grep misses it, no `t18` within 80
chars), checklist=7 (adds L184 "gap 1", L323 "gap1").
kerDim widened 48 = every `kerDim=5/6`
```

Not owed: the fixes sheet's RESULT line carries neither
count, so no RESULT token changes. All other FIND counts
and the grep table stand as the review reproduced them.

RESULT swarm116_fold_superseded_fix target=swarm116_fold_checklist_fixes fixes=2_exact_find_replace_count1_each fixA=superseded52_to_grep_c_47_in_Fix8_REPLACE_recount_at_apply_never_carry_52 fixB=gap1_preamble_literal_targets0_checklist5_widened_targets1_STATUS53_live_eyeball_checklist7_no_replace_propagation result_line_unchanged status_edited=0 checklist_edited=0 fixes_edited=0 git_run=0 lean_run=0 gha_run=0 cas_run=0 delta_paid=0 closes=0 EXIT:0

## Friction footer
- Trouble: both wrong counts came from unnamed patterns
  (`superseded` case/variant unstated; `gap-1` literal vs
  widened mixed in one pair), so neither reproduced from
  the text alone. Rule: every count in a fold sheet names
  its exact command/pattern, file set, and case sensitivity
  inline (e.g. `grep -c superseded agents.md = 47`), never
  a bare `token=N`. Measure: next fold review, zero
  side-count discrepancies.
- Guessed: nothing; FIND blocks copied verbatim from the
  fixes sheet (count=1 each) and both corrected counts
  re-run read-only at audit. Origin of 52 not determined,
  as in the review.
