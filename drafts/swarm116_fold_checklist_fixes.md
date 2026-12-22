# swarm116 fold-checklist fixes (exact FIND→REPLACE; this note only)

Target: `drafts/swarm116_fold_apply_checklist.md` (326 ln, head
`850d710`), per `drafts/swarm116_fold_checklist_review.md`
verdict=apply_after_checklist_corrections, items 1–8.
Main applies by substitution only. Every FIND below was
count-checked in the checklist at audit: count=1 each, except
Fix 2 `(§6)` count=2 (apply both). No edits/git/Lean/GHA/CAS
in this lane; ceilings unchanged (closes=0, delta_paid=0 on
fold items, cap400×2 unbundled, no % movement).

## Grep hit counts (pre-apply, 5 targets, run at audit)

`F="STATUS.md README.md plan.md OBLIGATIONS.md agents.md"`,
`grep -nE PATTERN $F | wc -l`:

| pattern (old → widened) | old | widened |
|---|---|---|
| t18 stale: `t18[^.]{0,80}(10/11\|9/11\|gap ?1\|one more\|one independent)` → Fix 3 line 1 | 1 | **3** |
| t12: `t12[^.]{0,80}(6/7\|gap ?1)` → `gap[- ]?1` + reverse order | 0 | 0 |
| s567: `s ∈ \{5, ?6, ?7\}` → `s ?∈ ?\{5, ?6, ?7\}\|s∈\{5,6,7\}` | 0 | 0 |
| cell7: `cell ?7[^.]{0,60}(only unaccounted\|open)` → +`cell7-only\|only unaccounted` | 0 | 0 |
| single: `single (Jason )?decision\|one named Jason decision` → +`single cap400\|one decision` | 0 | 0 |
| phi: `phi[^.]{0,60}split checked` → `[Pp]hi[^.]{0,80}split checked` | 0 | 0 |
| kerDim: `bare (kerDim=5\|kerDim=6)\|t18 cond2=1` → `kerDim=[56]\|t18 cond2=1` | 8 | **48** |
| `77[- ]theorem` (unchanged) | 1 | 1 |
| `cap400\|120→400` (expectation fixed, Fix 3) | 0 | 0 |
| `%` lines STATUS/README/plan/OBLIGATIONS | 49 (17/11/14/1… see note) | — |
| `crack(70\|97\|100\|101)` / axioms-scratch | 0 / 0 | 0 / 0 |
| `inner1800` → `inner ?=? ?1800`; `toy120/verifier300` → `toy ?=? ?120\|verifier ?=? ?300` | 0 / 0 | 0 / 0 |

Notes on counts: % per-file `grep -cE '~84%|~58%|~81%|~55%'`
= STATUS 17, README 11, plan 14, OBLIGATIONS 1 (sum 43; the
49 above is the 5-file run incl. agents — recount at apply).
t18 old=1 is STATUS:54 only; it misses STATUS:60-61
"vacuity NO at t17/t18/C19 … exactly one independent
generator short" and STATUS:76-77 "one more independent /
generator at each of t17/t18/C19" (wrapped — even
`one more independent generator` alone misses; the widened
pattern keys on `one more independent` + `vacuity NO at
t17/t18/C19` and hits all 3: L54, L60, L76). `gap-1` hits
in targets=0, in checklist=7 — dominant spelling is the
checklist's own. kerDim widened 48 = every `kerDim=5/6`
needs ceiling inspection (bare vs kerDimUpper context);
old 8 catches only never-quote phrasing. Zero-count greps
are not proof of absence: targets wrap ~70 cols, so §4 is a
floor; acceptance also requires eyeballing the pinned
supersession lines (Fix 3 preamble).

## Fix 1 — line pins (review item 1)

FIND:
```
  implied); L74-79 Next list "one more independent generator at
  each of t17/t18/C19" → t17/C19 only, t18 = Lean slot;
  "Jason decisions owed" L80-83 → add cap400×2. L46 "vacuous at
```
REPLACE:
```
  implied); L73-79 Next list (L76-77 "one more independent
  generator at each of t17/t18/C19") → t17/C19 only, t18 =
  Lean slot; "Jason decisions owed" L79-83 → add cap400×2.
  L41-42 "vacuous at
```

FIND:
```
- [ ] Debts line must not repeat 09:05's "cond2 t15/t16-iso/t17/
```
REPLACE:
```
- [ ] Debts line (README L39-41) must not repeat 09:05's
  "cond2 t15/t16-iso/t17/
```

FIND (RESULT pin):
```
stale_pinned=STATUS_L8_12h15_L46_L51to62_L74to83,README_L18,plan_L3,OBLIGATIONS_L15
```
REPLACE:
```
stale_pinned=STATUS_L8_12h15_L41to42_L51to62_L73to83,README_L18_L39to41,plan_L3,OBLIGATIONS_L15
```

## Fix 2 — dangling §6 (review item 2; count=2, both)

FIND (×2): `(§6)` → REPLACE (×2): `(§4)`

## Fix 3 — §4 greps widened (review item 3)

FIND:
```
## 4. Supersession greps (run after apply; hits allowed only in
dated-history or explicit "superseded/never quote" context)

```sh
cd ~/workspace/goormaghtigh-lean
F="STATUS.md README.md plan.md OBLIGATIONS.md agents.md"
grep -nE 't18[^.]{0,80}(10/11|9/11|gap ?1|one more|one independent)' $F
grep -nE 't12[^.]{0,80}(6/7|gap ?1)' $F
grep -nE 'potentially 5/7|s ∈ \{5, ?6, ?7\}|s_in_5_6_7' $F
grep -nE 'cell ?7[^.]{0,60}(only unaccounted|open)' $F
grep -nE 'single (Jason )?decision|one named Jason decision' $F
grep -nE 'phi[^.]{0,60}split checked|banked_common_rows=[^0]' $F
grep -nE 'bare (kerDim=5|kerDim=6)|t18 cond2=1' $F   # only as never-quote
grep -nE '77[- ]theorem' $F                          # only as retired
grep -nE 'cap400|120→400' $F                         # expect ×2, unbundled
grep -nE '~84%|~58%|~81%|~55%' STATUS.md README.md plan.md OBLIGATIONS.md
# newest % per file must agree; older hits dated history only
grep -nE 'crack(70|97|100|101)' $F  # 36/36 per-ledger/audit wording, pair quoted
grep -nE 'axioms scratch[^.]{0,40}in parallel' $F  # must say spec-only/harness-after-EXIT:0
grep -nE 'inner1800' $F             # must say precedent, main to confirm
grep -nE 'toy120/verifier300' $F    # C19: labelled body-only caps
```
```
REPLACE:
```
## 4. Supersession greps (run after apply; hits allowed only in
dated-history or explicit "superseded/never quote" context).
Greps are a floor, not the gate: targets wrap ~70 cols, so
wrapped claims escape single-line patterns — also eyeball
every §3 pinned line post-apply. Pre-apply counts on current
targets (swarm116_fold_checklist_fixes.md): t18 widened=3
(old=1, missed STATUS L60/L76), kerDim plain=48 (old bare=8),
cap400=0, most stale-claim greps=0.

```sh
cd ~/workspace/goormaghtigh-lean
F="STATUS.md README.md plan.md OBLIGATIONS.md agents.md"
grep -nE 'one more independent|vacuity NO at t17/t18/C19|t18[^.]{0,80}(10/11|9/11|gap[- ]?1|one more|one independent)|(10/11|9/11|gap[- ]?1)[^.]{0,80}t18' $F
grep -nE 't12[^.]{0,80}(6/7|gap[- ]?1)|(6/7|gap[- ]?1)[^.]{0,80}t12' $F
grep -nE 'potentially 5/7|s ?∈ ?\{5, ?6, ?7\}|s∈\{5,6,7\}|s_in_5_6_7' $F
grep -nE 'cell ?7[^.]{0,60}(only unaccounted|open)|cell7-only|only unaccounted' $F
grep -nE 'single (Jason )?decision|one named Jason decision|single cap400|one decision' $F
grep -nE '[Pp]hi[^.]{0,80}split checked|banked_common_rows=[^0]' $F
grep -nE 'kerDim=[56]|t18 cond2=1' $F  # inspect each: kerDimUpper/never-quote only, no bare live claim
grep -nE '77[- ]theorem' $F                          # only as retired
grep -nE 'cap400|120→400' $F  # expect ≥2 distinct Jason items (t17, C19), separately stated; count will be ≫2
grep -nE '~84%|~58%|~81%|~55%' STATUS.md README.md plan.md OBLIGATIONS.md
# newest % per file must agree; older hits dated history only
grep -nE 'crack(70|97|100|101)' $F  # 36/36 per-ledger/audit wording, pair quoted
grep -nE 'axioms scratch[^.]{0,40}in parallel' $F  # must say spec-only/harness-after-EXIT:0
grep -nE 'inner ?=? ?1800' $F       # must say precedent, main to confirm
grep -nE 'toy ?=? ?120|verifier ?=? ?300' $F  # C19: one labelling only (Fix 6), values unchanged
```
```

## Fix 4 — t12 citation pin (review item 4)

FIND:
```
  certifyResult=0, GRH=1, mutations_drop_basis=5/5, EXIT:0;
  gate `swarm116_t12_gap_next.md`). Two hits needed for
```
REPLACE:
```
  certifyResult=0, GRH=1, mutations_drop_basis=5/5, EXIT:0;
  numbers: `drafts/swarm116_t12_D0_recompute.md` RESULT L125;
  `swarm116_t12_gap_next.md` RESULT L133 is the pre-recompute
  state (w=unrecorded, sixth_record=not_found, 6/7 unverified)
  — cite it for gate/payoff only, never for basis/w/screen/sha).
  Two hits needed for
```
Same caution, item (1): verifier tokens are not all in
`t18_next`/ledger RESULTs — cite the sheet each token came
from when folding; do not attribute the whole string to both.

## Fix 5 — C19 queue reranked (review item 5; both sites)

FIND (§1):
```
  as producer; live C19 territory is deg17 w7 |3| (72 lanes) then
  deg18 + deferred (15,6)/(16,6) |3|, w8 |2| (ledger; none
  executed, none authorised by this fold).
```
REPLACE:
```
  as producer; live C19 territory per
  `swarm116_c19_queue_recheck.md` RESULT L99: deg17 w7 |3|
  pilot 4 of 72 lanes, then (16,8) |2| c0>0, then deg18 w7
  |3|; (16,6) |3|, (16,7)/(14,8)/(15,8) struck dead — do not
  re-staff (none executed, none authorised by this fold).
```

FIND (plan queue):
```
  c4_or_c3xor_c5); C19 producer next = deg17 w7 |3| 72 lanes
  then deg18/deferred cells (unauthorised until staffed),
```
REPLACE:
```
  c4_or_c3xor_c5); C19 producer next = deg17 w7 |3| pilot
  4/72, then (16,8) |2| c0>0, then deg18 (queue_recheck L99;
  (16,6) |3| dead, unauthorised until staffed),
```

## Fix 6 — cap400 labelling tension (review item 6)

`swarm116_cap400_decision_card.md` L55/L89: C19 caps
"frozen toy120/exp1800/ver300/inner2400", cost
"1to2light prep + 1GHA"; Fix 3 (checklist §2(5b)) labels
toy120/verifier300 body-only. Values agree; labelling and
cost line do not. Pick one in the fold — do not fold both
sheets verbatim. Recommended single wording:

FIND:
```
  exporter1800/inner2400/timeout60 per pricing RESULT;
  toy120/verifier300 body-only caps; pricing predates step0
```
REPLACE:
```
  exporter1800/inner2400/timeout60 per pricing RESULT;
  toy120/verifier300 values unchanged, labelling main to
  confirm once (pricing body-only vs decision-card frozen-
  per-precedent; cost = 1–2 light prep + 1 GHA heavy slot);
  pricing predates step0
```

## Fix 7 — grh scope, t9 survives (review item 7)

STATUS L16/L19: t9 delta PAID STRONG, grh=0. Blanket
"grh=1 on every fold line" must not overwrite it.

FIND:
```
H2 OPEN, closes=0, delta_paid=0, grh=1 on every fold line, **no %
```
REPLACE:
```
H2 OPEN, closes=0, delta_paid=0 on fold items (1)–(5)/phi,
grh=1 on those lines only — t9 row untouched (delta PAID
STRONG, grh=0, STATUS L16/L19) — **no %
```

FIND (§5):
```
  closes=0 delta_paid=0 grh=1, Jason-owed = cap400 (t17) and
```
REPLACE:
```
  closes=0, delta_paid=0/grh=1 on fold items with t9
  PAID-STRONG/grh=0 intact, Jason-owed = cap400 (t17) and
```

## Fix 8 — residual stale sheets + agents list (review item 8)

FIND:
```
Also grep the two named stale sheets before re-staffing from them:
`drafts/swarm116_next_critical.md` §9 and
`drafts/swarm116_enlarged_axioms_prep.md` t18 lines (fold2
supersession list) — annotate or do-not-use, don't silently reuse.
```
REPLACE:
```
Also grep the named stale sheets before re-staffing from them:
`drafts/swarm116_next_critical.md` §5 (L77, phi "bank
assembly, dispatch 1"), §6 (L96, enlarged C13+t15 promotion)
and §9 (L147, t18 10/11 gap-1), and
`drafts/swarm116_enlarged_axioms_prep.md` t18 lines (fold2
supersession list) — annotate or do-not-use, don't silently reuse.
```

FIND:
```
  77-theorem enlarged file + t12 6/7 + t18 gap-1 producer brief
  as do-not-use if main keeps that list current.
```
REPLACE:
```
  77-theorem enlarged file + t12 6/7 + t18 gap-1 producer brief
  as do-not-use. agents.md has no existing do-not-use list
  (grep superseded=52 rule mentions, no list) — create a dated
  list or explicitly skip; do not assume one to append to.
```

RESULT swarm116_fold_checklist_fixes target=swarm116_fold_apply_checklist_326ln fixes=8_review_items find_counts=1_each_except_section6_x2 grep_preapply=t18_old1_widened3_hits_STATUS54_60_76,kerDim_bare8_plain48,cap400_0,pct_STATUS17_README11_plan14_OBLIG1,crack0,inner0,toy0 pins_fixed=L41to42_L73to79_L79to83_README_L39to41 citation=t12_D0_L125_not_gap_next_L133 queue=deg17pilot4of72_then_16_8c0pos_then_deg18_16_6dead cap400_labelling=pick_one_values_unchanged grh_scope=t9_paid_strong_grh0_intact stale_sheets=next_critical_s5_L77_s6_L96_s9_L147 status_edited=0 git_run=0 lean_run=0 gha_run=0 delta_paid=0 closes=0 EXIT:0

## Friction footer
- Trouble: % count table first run conflated 5-file (49) vs
  4-file (43) totals — shipped both with per-file counts and
  a recount-at-apply note rather than a single clean number.
  Rule: grep counts in a fold sheet always name file set +
  per-file split. Measure: next fold sheet, zero bare totals.
- Guessed: cap400 labelling recommendation (values unchanged,
  main confirms) and % recount note; all FIND strings and
  counts machine-checked at audit.
