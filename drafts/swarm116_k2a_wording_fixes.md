# swarm116 K2a wording fixes — exact FIND–REPLACE

Light read-only audit 2026-12-21; this note is the only
write. No edits to the draft or any other file, no
git/Lean/GHA/CAS. Source:
`drafts/swarm116_k2a_fold_review.md` (three wording fixes,
none load-bearing); target:
`drafts/swarm116_k2a_fold_draft.md`. Each FIND below was
checked to occur exactly once in the target at audit time.
Apply in order 1→3; fix 3 has two FIND–REPLACE pairs (the
uncovered-territory sentence plus its RESULT-token echo,
and the review's minor EXIT-token clarification folded
into the same fix). No count, ceiling, or gate wording
changes: span 5/6, isoUsed=1, kerDimUpper=7, GRH=1,
extension gate shut, delta_paid=0, closes=0 throughout.

## Fix 1 — short form restores the cell bounds

Review: the short form's unbounded "a=2 sparse |c|≤2 dead
as C19 producer" violates the draft's own
forbidden-overclaim rule ("'a=2 dead' without the cell
bounds") if copied standalone.

FIND:

```
Short form for queue/ledger lines: "a=2 sparse |c|≤2 dead as
C19 producer (K2a, crack61+crack99_nonmonic_a2, 129,319,824,
hits=0); extension gate shut; span 5/6."
```

REPLACE:

```
Short form for queue/ledger lines: "a=2 sparse |c|≤2 dead as
C19 producer at deg13..18 w≤6 / deg5..12 w≤8 / deg1..4
dense (K2a, crack61+crack99_nonmonic_a2, 129,319,824,
hits=0); extension gate shut; span 5/6."
```

## Fix 2 — Φ₁₁ control is crack61-only

Review: the controls parenthetical implies both lanes ran
the Φ₁₁ norm control; per the headers it is crack61-only,
so it moves into the "crack61 additionally" clause. No
effect on the kill (spec §6 joint conditions met as banked
either way).

FIND:

```
met as banked: controls asserted pre-RESULT in both headers
(planted 2Φ₁₄ / 2(y⁷−y⁶−1) / 2y, a-factor mutation, Φ₁₁ norm
13573979 nonsquare, screen-vs-brute, base span rank 5 with all
c5+c6=0; crack61 additionally per-factor R4 square_decision
and the Res identities).
```

REPLACE:

```
met as banked: controls asserted pre-RESULT in both headers
(planted 2Φ₁₄ / 2(y⁷−y⁶−1) / 2y, a-factor mutation,
screen-vs-brute, base span rank 5 with all c5+c6=0; crack61
additionally Φ₁₁ norm 13573979 nonsquare, per-factor R4
square_decision and the Res identities).
```

## Fix 3 — uncovered list adds deg≥19; EXIT token clarified

Review: the uncovered list omits deg≥19 a=2 (the R3
unreduced territory spec §6 names as a remaining route);
add it rather than scoping the list to deg≤18, and echo
it in the RESULT line's `uncovered=` token so the two
stay consistent. Minor, same fix: `EXIT:0_x2_headers`
misreads as two EXITs total; it is three EXIT:0 runs
across two headers (crack61 ×2 + lane B ×1).

FIND (3a):

```
dispatch.** Uncovered territory, plainly: deg5..12 w9..12
(193,777,664), deg13..18 w≥7 (w7 alone 504,456,192), |c|≥3 at
any weight, a≥3 at any shape.
```

REPLACE (3a):

```
dispatch.** Uncovered territory, plainly: deg5..12 w9..12
(193,777,664), deg13..18 w≥7 (w7 alone 504,456,192), deg≥19
a=2 (R3 unreduced territory), |c|≥3 at any weight, a≥3 at
any shape.
```

FIND (3b):

```
uncovered=deg5_12_w9_12,deg13_18_w7plus,abs_c_ge3,a_ge3
```

REPLACE (3b):

```
uncovered=deg5_12_w9_12,deg13_18_w7plus,deg_ge19_a2,abs_c_ge3,a_ge3
```

FIND (3c):

```
delta_paid=0 closes=0 EXIT:0_x2_headers`
```

REPLACE (3c):

```
delta_paid=0 closes=0 EXIT:0_x3_runs_across_2_headers`
```

## Post-apply check (for whoever applies; not run here)

Each FIND must match exactly once before replacing and
zero times after; then grep the draft for the three
residuals — unbounded short form (`dead as` followed
directly by `C19 producer (`), `Φ₁₁` outside the
"crack61 additionally" clause, and `EXIT:0_x2_headers` —
all must return 0. Counts and ceilings are untouched by
all three fixes, so no RESULT number changes.

RESULT swarm116_k2a_wording_fixes audit_only=1 executed=0 target=drafts/swarm116_k2a_fold_draft.md fixes=3_find_replace_pairs=5_each_find_count1 short_form=cell_bounds_restored_deg13_18_w_le6_deg5_12_w_le8_deg1_4_dense Phi11=moved_to_crack61_additionally uncovered=deg_ge19_a2_added_sentence_and_RESULT_token exit_token=0_x3_runs_across_2_headers ceilings_unchanged=span5/6_isoUsed1_kerDimUpper7_grh1_gate_shut delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: nothing structural — the review already
  named all three fixes with example wording; the work
  was transcribing them into exact, unique FIND strings
  against the draft as it stands. One judgement call:
  fix 3's deg≥19 addition also needs its RESULT-token
  echo (3b) or the sentence and the one-liner disagree,
  which the review did not spell out.
- Guessed: nothing load-bearing; every FIND verified
  count=1 in the target, replacement wording taken from
  the review's own suggestions (bounds restored verbatim,
  Φ₁₁ moved not rewritten, deg≥19 added not scoped).
  The EXIT-token spelling `0_x3_runs_across_2_headers`
  is new wording for the review's minor point — flag if
  a downstream parser expects the old token shape.
- Rule that would help: when a review fix touches a
  claim that is echoed in the draft's RESULT token,
  the fix note should list the token echo as part of
  the same fix, so sentence and token cannot drift.
