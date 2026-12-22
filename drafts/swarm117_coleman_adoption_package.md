# swarm117 lane45 — Coleman t8 adoption package (one main checklist, exact order)

Draft only: this file is the only write; nothing applied, no
Lean/GHA/git/CAS. Combines, without re-deriving any text:

- labels: `drafts/swarm117_coleman_labels.md` §1 (11 paste-ready
  texts, L1 coordinate fix already applied) + §2 decision table;
- obligations: `drafts/swarm117_coleman_obligations_fixed.md`
  (companion edits A/B/C + §12 rows 87–97 + hard gates);
- the 2 paste-time nits from
  `drafts/swarm117_coleman_fixed_review.md`, pre-applied at
  steps 6C and 7 below (exact replacement strings given).

Ceiling before, during, and after adoption, whole: H2 OPEN,
`true_ann=0`, promotions=0, t8 not closed, slice y=0 mod 12,
shadow c=19980 mod 3^10 only, nothing uploadable. Adoption flips
presence only (`labels_missing 11 -> 0`, `lean_fused_ready
0 -> 1`); it discharges no row and emits nothing. Until step 3
is done, every text is "proposal, main adoption pending".

## Exact order — do not reorder, do not split across edits

Steps 3–8 land as ONE adoption edit set. If any step fails its
gate, stop the whole package; do not land a partial adoption
(labels without rows, or rows without labels).

### 0. Preflight anchors (re-verify; abort if any moved)

- [ ] `drafts/gen_t8_promotion.py:150-164` still holds exactly
  the 11 `None`s in order `L1, L3, S1a, S1b, S1c, shape` +
  `b1_b2_disposition, fused_field_name_statement,
  p0_gate_field_name, build_mechanism, lead_spec_source`
  (verified this slot, lines 150–164 as cited).
- [ ] `OBLIGATIONS.md` still ends at row 86 (verified this
  slot), header first sentence still verbatim "One row per
  labelled hypothesis in Lean." (`:3`), §10 "Genuinely open"
  bullet still ends "82, 84, 86." (per lane40, `:2359-2361`).
  If rows 87+ now exist or the bullet moved, renumber/re-anchor
  by a fresh lane — do not paste over.
- [ ] `lead_spec` anchor `h2_coleman_branchA_p3_bridge.lean:235-241`
  unchanged (per-disk `getD 0 = 0`, `not 3 | getD 1`).

### 1. Per-label decision (main's mathematical gate)

- [ ] For each of the 11 keys, record adopt / edit / STOP
  against labels §2 (options named there: L1-A vs split L1-B;
  L3-A vs fold into L1; S1c-A; C3 shrink-to-lemma preferred;
  `annihilator_vanishes_of_stoll_t8`; `p0_gate_t8` alpha_0-unit
  disjunct; standalone copy; BranchA p3 `lead_spec`).
- [ ] Edit-both-or-neither pairs, no exceptions: `S1a` ↔
  `b1_b2_disposition` (rows 89 ↔ 93); `S1c` ↔
  `fused_field_name_statement` (rows 91 ↔ 94); `shape` ↔
  `lead_spec_source` + `p0_gate_field_name` a_0=1 normalisation
  (rows 92 ↔ 97, 95). Any edit to a label text forces the
  matching row text to be re-issued in the same edit.
- [ ] Any label judged unstatable: dated STOP naming it, not a
  paraphrase; package halts (rows must not paste with OPEN
  status before adoption).

### 2. rKnown decision (before pasting anything)

- [ ] Confirm default: rKnown/coeffVal fold-in deferred to
  emission (no discharge-header anchor until `emit_fused()`
  exists; §12 intro says so; row 98 owed then). Alternative —
  add row 98 now — requires amending §12 intro + companion B +
  companion C in this same edit. Silence is not an option:
  absence must read as deferral, not coverage.

### 3. Paste labels into the gen file

- [ ] Replace `drafts/gen_t8_promotion.py:150-164` with labels
  §1 block verbatim (or step-1-edited version, partners per
  step 1). L1 must keep desk `[(0,0) - infinity]` /
  `[(1,0) - infinity]` for `X = 2x+1` with gate centres
  `(y,W) = (0,±1)` — never swarm110's bare `[(0,1) - infinity]`.
  Check: grep adopted block for divisor brackets; each carries
  its coordinate system in the same sentence.
- [ ] If gen keys `fused_field_name_statement` /
  `p0_gate_field_name` are renamed here, delete the matching
  parentheticals in rows 94/95 in step 7, same edit.

### 4. De-stale the two headers + selftest (same edit)

- [ ] `drafts/gen_t8_promotion.py` header: "Without
  --finite-only this skeleton REFUSES…" / "Fill MAIN_LABELS /
  MAIN_DECISIONS below…" wording updated — labels are now
  filled; refusal now rests solely on `emit_fused()` still
  refusing unconditionally (`:543-564`), which adoption does
  NOT remove.
- [ ] `drafts/coleman_t8_promotion.py` header (`lean_fused_ready=0`,
  "MAIN_LABELS entries set to None", friction footer) and
  selftest check `lean_not_ready_labels` (`:276-277`, asserts
  not-ready) updated in this edit — otherwise `--selftest`
  goes stale-red by design and the header misquotes the state.

### 5. Companion edit A — ledger header (same edit)

- [ ] Replace `OBLIGATIONS.md:3` first sentence "One row per
  labelled hypothesis in Lean." with, verbatim:

```markdown
One row per labelled hypothesis in Lean, plus disposition/
decision records for adopted labelled-field bundles (§12),
typed as such and discharging nothing.
```

### 6. Companion edits B and C — §10 + dated delta (same edit)

- [ ] B: append `, 87-92, 94, 95 (Coleman t8 fused labels, §12; 91 OPEN-PUBLISHED)`
  before the closing period of the §10 "Genuinely open on H2
  critical path" bullet; add after it, verbatim:

```markdown
- Disposition/decision records (discharge nothing): rows
  93, 96, 97 (§12).
```

- [ ] C: dated delta at file head, with paste nit 1 pre-applied
  (91 was double-listed as both OPEN and OPEN-PUBLISHED;
  corrected range below — do not reintroduce "87-92, 94, 95
  OPEN, 91 OPEN-PUBLISHED"). Fill `<date>`/`<head>` now:

```markdown
Dated delta <date>: §12 rows 87-97 added at head `<head>`
(Coleman t8 fused promotion labels adopted; 87-90, 92, 94, 95
OPEN, 91 OPEN-PUBLISHED, 93/96/97 OPEN records; header
amended to admit disposition/decision records; rKnown/
coeffVal deferred to emission, row 98 owed then). Adoption
flips presence only (labels_missing 11 -> 0); emission,
serialized Lean check, axioms, mutations still owed; t8 not
closed, H2 open, nothing uploadable.
```

  (If step 2 chose row 98 now, amend the rKnown sentence here
  and in §12 intro/B accordingly.)

### 7. Paste §12 rows 87–97 (same edit, after step 3 only)

- [ ] Paste the corrected block from
  `swarm117_coleman_obligations_fixed.md` verbatim, with
  paste nit 2 pre-applied in row 93: replace
  "B1-strong finite gate discharged unconditional at t8;
  disposition OPEN via full bnfcertify=1" with
  "B1-strong finite gate discharged unconditional at t8 via
  full bnfcertify=1; disposition OPEN" (the "via" must attach
  to "discharged", not "OPEN", for clean quotation).
- [ ] Fill every `<date>` (block head `adopted <date>` + delta
  C) and `<head>` in this paste edit; no placeholder survives.
- [ ] Row ↔ key map sanity, in order: 87 `L1`, 88 `L3`,
  89 `S1a`, 90 `S1b`, 91 `S1c` (OPEN-PUBLISHED), 92 `shape`,
  93 `b1_b2_disposition` (record), 94
  `annihilator_vanishes_of_stoll_t8` (gen key
  `fused_field_name_statement`), 95 `p0_gate_t8` (gen key
  `p0_gate_field_name`), 96 `build_mechanism` (record),
  97 `lead_spec_source` (record). Statuses: 87–90, 92, 94, 95
  `OPEN —`; 91 `OPEN-PUBLISHED —`; 93/96/97 `OPEN — record:`.
  No row claims DISCHARGED; "discharged" appears only negated
  (87/88/89) or as row 93's qualified finite gate / row 95's
  "finite side satisfied … row remains OPEN".

### 8. Post-paste verification (before quoting anything)

- [ ] Grep gen file and `OBLIGATIONS.md` for
  `fused_field_name_statement` and `p0_gate_field_name`:
  identical strings both sides (or both renamed per step 3).
- [ ] Rows 87–97 all present, each 7 unescaped pipes / 6
  columns; §12 intro cites `gen_t8_promotion.py:150-164` and
  carries the rKnown deferral sentence.
- [ ] No `<date>`/`<head>` placeholder remains anywhere in the
  adoption edit; companion A/B/C all present (none silent).
- [ ] Light check only (main-run): `labels_missing=0`,
  `lean_fused_ready=1` quoted from the check RESULT, not from
  this sheet; updated `--selftest` green. Presence flip only —
  `missing_main_labels()` does not check correctness.

### 9. What adoption does NOT buy (quote with any status line)

- [ ] `emit_fused()` still refuses unconditionally; fused
  emission, serialized Lean check, axioms, mutations remain
  owed in that order; row 98 (rKnown/coeffVal) owed at
  emission. Ceiling restated whole: `true_ann=0`,
  promotions=0, C1-slice vanishing at t8 (y=0 mod 12) modulo
  rows 87–97, shadow c=19980 mod 3^10 only, t8 not closed,
  H2 open, nothing uploadable. Never "t8 closed", "alpha in
  Ann", or "true-Ann done" without the label sentence.

## Friction footer

- Trouble: the package now spans four sheets (labels,
  obligations, fixed, fixed-review) and the two nits lived only
  in the review sheet — exactly where a main doing the paste
  would not look. Rule: review nits on a paste-ready block are
  folded into the block/checklist as pre-applied exact-string
  replacements (steps 6C, 7 here), never left as prose in a
  separate review. Measure: adoption edit diff shows both nit
  strings already correct, zero nit-fix commits after.
- Trouble: ordering constraints were scattered (paste rows
  only after labels; A/B/C same edit; de-stale selftest same
  edit; fill placeholders in paste edit) across three sheets'
  checklists. Rule: one numbered checklist owns the order;
  source sheets supply text only. Measure: next adoption
  package is a single checklist citing source blocks, not
  three checklists to merge mentally.
- Guessed: steps 3–8 as one edit set (sources say "same
  adoption edit" piecemeal; unified here), step 4 header/selftest
  de-staling placed before obligations paste (any same-edit
  position works; fixed here to remove choice). Measured:
  gen-file `None` keys/order/lines 150–164, `emit_fused()`
  refusal 543–564, selftest assert 276–277, ledger row-86
  terminus and header sentence, this slot. Not verified:
  label/row mathematics (main step-1 gate), light-check RESULT
  (not re-run; `labels_missing=11` by direct read of the gen
  file).
