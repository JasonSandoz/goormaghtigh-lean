# swarm125 Coleman emission prep — exact steps 3–8 edit set (READY, not adopted)

**No adoption assumed.** This is a ready-to-execute checklist only.
Execute it ONLY after Jason records go on the default combo
(`swarm121_coleman_t8_labels.md`): 11 texts substantially as-is
(L1-A unsplit + coordinate fix, L3-A unfolded, rows 96/97 kept as
ledger rows), rKnown/coeffVal deferred to emission (no row 98 now).
Any non-default — split L1-B, fold L3 into L1, drop row 96/97 to
decisions-only, row-98-now, rename any gen key, or edit any label
text beyond the step-1 partner-paired wording already in the rows
block ⇒ STOP, re-issue; stop the whole package before pasting
(fix 1 + correction A). Steps 0–2 (preflight anchors, per-label
gate, rKnown deferral) must already be recorded done; a moved
anchor ⇒ abort, fresh lane renumbers. Steps 3–8 land as ONE edit
set; any gate failure ⇒ stop whole package, no partial adoption.

Sources of verbatim text (do not re-derive, do not execute the
package alone): `swarm117_coleman_adoption_package.md` steps 3–8
+ `swarm117_coleman_package_fixes.md` fixes 1–5 +
`swarm117_coleman_corrections_ab.md` A/B, applied inline below;
label texts `swarm117_coleman_labels.md` §1; rows/companions
`swarm117_coleman_obligations_fixed.md`.

Ceiling throughout, whole: H2 OPEN, `true_ann=0`, promotions=0,
t8 not closed, slice y=0 mod 12, shadow c=19980 mod 3^10 only,
nothing uploadable. Adoption flips presence only
(`labels_missing 11→0`, `lean_fused_ready 0→1`); `emit_fused()`
still refuses; emission → serialized Lean check → axioms →
mutations still owed, separately gated, after step 8.

## Files touched (exact edit set, nothing else)

1. `drafts/gen_t8_promotion.py` — step 3 paste, step 4 de-stale.
2. `drafts/coleman_t8_promotion.py` — step 4 header/selftest/ceiling.
3. `OBLIGATIONS.md` — steps 5, 6, 7 (companions A/B/C, §12 rows).
4. `STATUS.md` — step 8 stale-quote sweep (README.md/plan.md:
   grep only; fold or record same-turn deferral naming the file).

## Step 3 — paste labels into gen file

- [ ] Replace `drafts/gen_t8_promotion.py:150-164` (11 `None`s,
  order `L1, L3, S1a, S1b, S1c, shape, b1_b2_disposition,
  fused_field_name_statement, p0_gate_field_name, build_mechanism,
  lead_spec_source`) with `swarm117_coleman_labels.md` §1 block
  verbatim. No key renames (correction A STOP list); no label edit
  beyond partner-paired wording already in rows block.
- [ ] L1 keeps desk `[(0,0) - infinity]` / `[(1,0) - infinity]`
  for `X = 2x+1`, gate centres `(y,W) = (0,±1)` — never
  swarm110's bare `[(0,1) - infinity]`. Check: grep adopted block
  for D0 divisor brackets `[(0,0)…]` / `[(1,0)…]`; each carries
  its coordinate system (`X = 2x+1`) in the same sentence.
  (`[P-infinity]` / `[S-infinity]` in S1c carry no coordinate tag
  and must not false-flag.)

## Step 4 — de-stale headers + selftest (same edit)

- [ ] `gen_t8_promotion.py` header: "Without --finite-only this
  skeleton REFUSES…" / "Fill MAIN_LABELS / MAIN_DECISIONS below…"
  updated — labels now filled; refusal rests solely on
  `emit_fused()` still refusing unconditionally (`:543-564`),
  which adoption does NOT remove.
- [ ] `gen_t8_promotion.py:143-144` comment: replace
  "# Main-supplied step-3 text (exec section 2). None = not yet
  supplied;\n# the fused emission refuses while any entry is
  None." with "# Main-supplied step-3 text (exec section 2),
  adopted <date> (OBLIGATIONS §12 rows 87-97, all OPEN);\n#
  presence only — fused emission still unimplemented and
  refusing below." (fill `<date>` in this edit).
- [ ] `emit_fused()` docstring TODO (`:546-550`): replace
  "TODO(main): supply MAIN_LABELS / MAIN_DECISIONS verbatim, pin
  the\n    fused field name/statement (suggested
  annihilator_vanishes_of_\n    stoll_t8, P0 field p0_gate_t8
  alongside it, cited in its doc\n    comment, own OBLIGATIONS
  row if it asserts beyond the finite\n    layer), decide the
  build mechanism, then implement emission here." with
  "TODO(main): MAIN_LABELS / MAIN_DECISIONS adopted <date>
  (OBLIGATIONS\n    §12 rows 87-97, all OPEN; presence only).
  Implement emission here:\n    fused field
  annihilator_vanishes_of_stoll_t8, P0 field p0_gate_t8
  alongside\n    it, cited in its doc comment; rKnown/coeffVal
  fold-in + row 98 owed\n    at emission." (fill `<date>`).
- [ ] `emit_fused()` refusal (`:560-564`): replace the
  `refuse(...)` call with
  `refuse("fused-emission-not-implemented", "labels/decisions
  adopted (OBLIGATIONS §12 rows 87-97 OPEN, presence only); "
  "fused emission not yet implemented. Use --finite-only for "
  "the exec 3.2 finite layer.")`
  (`missing` computation may stay as guard; must not appear in
  message when empty. Refusal itself stays; wording only.)
- [ ] `coleman_t8_promotion.py` header (`lean_fused_ready=0`,
  "MAIN_LABELS entries set to None", friction footer) updated.
- [ ] Selftest exact replacement at `coleman_t8_promotion.py:276-277`:
  `("lean_not_ready_labels", not cert["lean_fused_ready"]
  and len(cert["main_labels_missing"]) >= 1)` becomes
  `("lean_ready_labels_adopted", cert["lean_fused_ready"]
  and cert["main_labels_missing"] == [])`
  (assertion replaced, not deleted).
- [ ] `coleman_t8_promotion.py` `verify()` ceiling string
  (`:253`): replace "fused Lean promotion blocked on
  MAIN_LABELS; " with "fused Lean promotion blocked on
  emit_fused() implementation (labels adopted, presence
  only); " — rest of ceiling unchanged ("closes no
  curve/leaf; H2 open; nothing uploadable").

## Step 5 — companion A, ledger header (same edit)

- [ ] Replace `OBLIGATIONS.md:3` first sentence "One row per
  labelled hypothesis in Lean." with, verbatim:

```markdown
One row per labelled hypothesis in Lean, plus disposition/
decision records for adopted labelled-field bundles (§12),
typed as such and discharging nothing.
```

## Step 6 — companions B and C, §10 + dated delta (same edit)

- [ ] B: append `, 87-92, 94, 95 (Coleman t8 fused labels, §12; 91 OPEN-PUBLISHED)`
  before the closing period of the §10 "Genuinely open on H2
  critical path" bullet (ends "82, 84, 86."); add after it,
  verbatim:

```markdown
- Disposition/decision records (discharge nothing): rows
  93, 96, 97 (§12).
```

- [ ] C: dated delta at file head, inserted as the NEWEST head
  delta: immediately before the existing "Dated delta 2026-12-21
  ~09:03 PST" paragraph (`OBLIGATIONS.md:15` at correction-B
  slot; re-verify — anchor is that paragraph, not the line
  number), after the status-vocabulary paragraph. Paste nit 1
  pre-applied (91 not double-listed; do not reintroduce
  "87-92, 94, 95 OPEN, 91 OPEN-PUBLISHED"). Fill
  `<date>`/`<head>` in this edit:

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

## Step 7 — paste §12 rows 87–97 (same edit, after step 3 only)

- [ ] Paste corrected block from
  `swarm117_coleman_obligations_fixed.md` verbatim, §12 placed
  immediately AFTER §11 and BEFORE the friction footers
  (`OBLIGATIONS.md` §11 `:2382-3448`, first footer
  `## Friction footer (swarm52 5/10, OBLIGATIONS.md only)`
  at `:3449` at correction-B slot; re-verify — anchor is that
  footer heading, not the line number). Never at EOF after the
  footers. (Fix 4 as corrected by B; swarm63/:3611 is wrong.)
- [ ] Paste nit 2 pre-applied in row 93: replace
  "B1-strong finite gate discharged unconditional at t8;
  disposition OPEN via full bnfcertify=1" with
  "B1-strong finite gate discharged unconditional at t8 via
  full bnfcertify=1; disposition OPEN".
- [ ] Fill every `<date>` (block head `adopted <date>`, delta C,
  step-4 strings) and `<head>` in this paste edit; no
  placeholder survives.
- [ ] Row ↔ key map sanity, in order: 87 `L1`, 88 `L3`,
  89 `S1a`, 90 `S1b`, 91 `S1c` (OPEN-PUBLISHED), 92 `shape`,
  93 `b1_b2_disposition` (record), 94
  `annihilator_vanishes_of_stoll_t8` (gen key
  `fused_field_name_statement`), 95 `p0_gate_t8` (gen key
  `p0_gate_field_name`), 96 `build_mechanism` (record),
  97 `lead_spec_source` (record). Statuses: 87–90, 92, 94, 95
  `OPEN —`; 91 `OPEN-PUBLISHED —`; 93/96/97 `OPEN — record:`.
  No row claims DISCHARGED; "discharged" only negated
  (87/88/89) or row 93's qualified finite gate / row 95's
  "finite side satisfied … row remains OPEN".

## Step 8 — post-paste verification (before quoting anything)

- [ ] Grep gen file and `OBLIGATIONS.md` for
  `fused_field_name_statement` and `p0_gate_field_name`:
  identical strings both sides (renames are STOP, correction A).
- [ ] Rows 87–97 all present, each 7 unescaped pipes / 6
  columns; §12 intro cites `gen_t8_promotion.py:150-164` and
  carries the rKnown deferral sentence.
- [ ] No `<date>`/`<head>` placeholder remains anywhere in the
  adoption edit; companions A/B/C all present (none silent).
- [ ] Machine check on adopted block (fix 2; `missing_main_labels()`
  alone cannot see dropped/renamed/empty-string entry). Run
  verbatim from repo root, quote its output, not this sheet:

      python3 - <<'EOF'
      import ast
      tree = ast.parse(open("drafts/gen_t8_promotion.py").read())
      want = {"MAIN_LABELS": ["L1","L3","S1a","S1b","S1c","shape"],
              "MAIN_DECISIONS": ["b1_b2_disposition",
                  "fused_field_name_statement","p0_gate_field_name",
                  "build_mechanism","lead_spec_source"]}
      seen = {}
      for node in tree.body:
          if isinstance(node, ast.Assign) and len(node.targets) == 1:
              name = getattr(node.targets[0], "id", None)
              if name in want:
                  seen[name] = [(k.value, v) for k, v in
                      zip(node.value.keys, node.value.values)]
      assert set(seen) == set(want), seen.keys()
      for name, keys in want.items():
          assert [k for k, _ in seen[name]] == keys, (name, seen[name])
          for k, v in seen[name]:
              assert isinstance(v, ast.Constant) \
                  and isinstance(v.value, str) and v.value.strip(), \
                  (name, k)
      print("ADOPTED_BLOCK_OK keys=11 nonempty=11")
      EOF

  Required quote: `ADOPTED_BLOCK_OK keys=11 nonempty=11`.
- [ ] Light check only (main-run), named commands:
  `python3 drafts/coleman_t8_promotion.py` RESULT quoting
  `labels_missing=0`, `lean_fused_ready=1`; and
  `python3 drafts/coleman_t8_promotion.py --selftest` green with
  the step-4 replacement assertion present (deleting the check
  does not count as green). Presence flip only — neither check
  verifies label correctness.
- [ ] Stale-quote sweep (fix 5, same edit set): grep
  `labels_missing|lean_fused_ready` across STATUS.md /
  README.md / plan.md; fold presence flip at its ceiling
  (emission/Lean/axioms/mutations still owed) or record explicit
  same-turn deferral naming the file. Known hits at fix-5 slot,
  STATUS.md only (README/plan: no hits; re-verify anchor strings,
  line numbers rot):
  - `:67-70` replace "finite layer banked, true_ann=0,
    lean_fused_ready=0,\nlabels_missing=11 blocks fused
    promotion first, then\nm/rKnown pins, emission, serialized
    Lean, axiom gate,\nmutations." with "finite layer banked,
    true_ann=0, lean_fused_ready=1,\nlabels_missing=0
    (presence only; §12 rows 87-97 OPEN);\nfused promotion
    blocked first by emission, then m/rKnown\npins, serialized
    Lean, axiom gate, mutations."
  - `:124` replace "lean_fused_ready=0, labels_missing=11;"
    with "lean_fused_ready=1, labels_missing=0 (presence
    only);".
- [ ] Any status line after step 8 restates ceiling whole
  (package step 9): `emit_fused()` still refuses; emission,
  serialized Lean check, axioms, mutations owed in that order;
  row 98 (rKnown/coeffVal) owed at emission; `true_ann=0`,
  promotions=0, C1-slice vanishing at t8 (y=0 mod 12) modulo
  rows 87–97, shadow c=19980 mod 3^10 only, t8 not closed,
  H2 open, nothing uploadable. Never "t8 closed", "alpha in
  Ann", or "true-Ann done" without the label sentence.

RESULT swarm125_coleman_emission_prep state=ready_not_adopted steps=3-8_one_edit_set files=gen_t8_promotion.py,coleman_t8_promotion.py,OBLIGATIONS.md,STATUS.md default_combo_only=1 nondefault=STOP_reissue fixes1-5+correctionsAB=inline anchors=swarm52_footer,deltapara_string_governs verify=ADOPTED_BLOCK_OK+lightcheck+selftest+stale_sweep closes=0 EXIT:0

## Friction footer
- Trouble: executable truth still split across package + fixes +
  corrections; this sheet folds them inline for steps 3–8, but
  label/row verbatim texts still live in labels/obligations_fixed
  sheets — executor must paste from those, not paraphrase here.
  Rule: checklist owns order/edits, source sheets own verbatim
  blocks; never retype a block into a checklist. Measure:
  adoption diff blocks byte-match source §1/§12 (modulo nits).
- Trouble: line anchors (`:3449`, `:15`, STATUS `:67-70/:124`,
  gen `:150-164`) rot under parallel lanes. Rule: quoted anchor
  string governs, line number is a hint; moved anchor ⇒ abort,
  fresh lane renumbers, no in-edit improvisation. Measure: zero
  anchor-fix commits after adoption edit.
- Guessed: nothing new — steps 3–8 transcribed from package +
  fixes 1–5 + corrections A/B as summarised in swarm121.
  Measured: source sheets read this slot. Not verified: live
  anchors, label/row mathematics, AST/light-check RESULTs
  (nothing run). No Lean/GHA/git/CAS run; only this file written;
  no adoption assumed or effected.
