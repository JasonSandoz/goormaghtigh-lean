# swarm116 fold-fixes review (FIND/grep counts; this note only)

Audit of `drafts/swarm116_fold_checklist_fixes.md` against
`drafts/swarm116_fold_apply_checklist.md` (326 ln, confirmed)
and targets `STATUS.md README.md plan.md OBLIGATIONS.md
agents.md`. Method: literal substring count for FINDs;
`grep -nE PATTERN $F | wc -l` (hit *lines*, not occurrences)
for greps. No edits/git/Lean/GHA/CAS in this lane.

## Verdict

FIND counts and the main grep table reproduce **exactly**.
Two side counts in the fixes note do not (below); one of them
sits inside a REPLACE string, so correct that token at apply.
Nothing here blocks substitution; closes=0, delta_paid=0,
no % movement.

## FIND counts — all as claimed (13 FINDs, 14 occurrences)

| fix | FIND (first line, truncated) | count |
|---|---|---|
| 1a | `  implied); L74-79 Next list "one more independent…` | 1 |
| 1b | `- [ ] Debts line must not repeat 09:05's "cond2…` | 1 |
| 1c | `stale_pinned=STATUS_L8_12h15_L46_L51to62_L74to83,…` | 1 |
| 2 | `(§6)` (checklist L56, L227; `(§4)` currently 0) | **2** |
| 3 | `## 4. Supersession greps…` whole block, 21 ln incl. 14 grep lines (each grep line also count=1) | 1 |
| 4 | `  certifyResult=0, GRH=1, mutations_drop_basis=5/5…` | 1 |
| 5a | `  as producer; live C19 territory is deg17 w7 \|3\|…` | 1 |
| 5b | `  c4_or_c3xor_c5); C19 producer next = deg17 w7…` | 1 |
| 6 | `  exporter1800/inner2400/timeout60 per pricing…` | 1 |
| 7a | `H2 OPEN, closes=0, delta_paid=0, grh=1 on every…` | 1 |
| 7b | `  closes=0 delta_paid=0 grh=1, Jason-owed = cap400…` | 1 |
| 8a | `Also grep the two named stale sheets before…` | 1 |
| 8b | `  77-theorem enlarged file + t12 6/7 + t18 gap-1…` | 1 |

## Grep hit counts — table reproduced exactly

Old → widened, 5 targets, hit lines:

- t18: 1 → **3** (widened hits STATUS L54, L60, L76 exactly
  as claimed; old hits L54 only).
- t12: 0 → 0. s567: 0 → 0. cell7: 0 → 0. single: 0 → 0.
  phi: 0 → 0. (Zero rows checked under both the table's
  abbreviated patterns and the full Fix-3 REPLACE patterns,
  incl. `potentially 5/7|s_in_5_6_7` and
  `banked_common_rows=[^0]` — all 0.)
- kerDim: 8 → **48** (widened per file STATUS 9 / README 7 /
  plan 13 / OBLIGATIONS 16 / agents 3; old 0/2/4/2/0).
- `77[- ]theorem`: 1 (STATUS:51 "77 theorems vs" — space +
  plural prefix, not the hyphenated form; count as claimed).
- `cap400|120→400`: 0. `crack(70|97|100|101)`: 0.
  axioms-scratch: 0. inner1800 → widened: 0 → 0.
  toy120/verifier300 → widened: 0 → 0.
- `%`: per-file lines STATUS 17 / README 11 / plan 14 /
  OBLIGATIONS 1 / agents 6; 4-file total 43, 5-file total 49
  — both numbers in the note are right once the file set is
  named (occurrences, for reference: 71 across 5 files).

## Two side counts that do not reproduce

1. **`superseded=52` (Fix 8 REPLACE) — wrong, and it
   propagates.** `grep -c superseded agents.md` = **47**
   lines = 47 occurrences (case-insensitive: 51). No variant
   tried gives 52 (`supersed`=64, `superseded|supersession`
   =49 lines/51 occ). The FIND still matches count=1, but
   main should write 47 (or drop the number) when applying
   Fix 8, else the checklist inherits a false count. The
   substantive claim (no existing do-not-use list) was not
   re-audited here beyond the count.
2. **`gap-1` targets=0 / checklist=7 — pattern mixing,
   preamble only.** Literal `gap-1`: targets 0, checklist
   **5** (L103/105/187/227/267). Widened `gap[- ]?1`:
   targets **1** (STATUS:53 "crack spans gap 1 on all hard
   slices"), checklist 7 (adds L184 "gap 1", L323 "gap1").
   Neither pattern gives the claimed 0/7 pair. This note
   text is not inside any REPLACE, so nothing propagates;
   but the STATUS:53 hit is a live "gap 1 on all hard
   slices" line the widened t18 grep does not catch (no
   `t18` within 80 chars) — eyeball it at apply per Fix 3's
   own floor-not-gate warning.

RESULT swarm116_fold_fixes_review find_counts=13_finds_12x1_plus_section6x2_all_as_claimed grep_table=reproduced_exactly t18_1to3_STATUS54_60_76 kerDim_8to48 cap400_0 pct_43_4file_49_5file_17_11_14_1_plus_agents6 discrepancies=superseded52_actual47_in_Fix8_REPLACE_correct_at_apply,gap1_pair_0_7_is_pattern_mix_literal_0_5_widened_1_7_STATUS53_gap1_live verdict=apply_with_superseded_token_fix status_edited=0 git_run=0 lean_run=0 gha_run=0 delta_paid=0 closes=0 EXIT:0

## Friction footer
- Trouble: Fix 3's FIND block nests a ```sh fence inside the
  outer fence, so naive fence-parsing truncated it; verified
  by counting the full 21-line block (count=1) plus each of
  its 14 grep lines individually. Rule: fold sheets should
  avoid nested fences in FIND/REPLACE blocks (indent the
  inner block) so counts are machine-checkable in one pass.
- Guessed: nothing in counts; the superseded=52 origin
  (stale agents.md vs different pattern) not determined —
  reported as unreproduced, not explained.
