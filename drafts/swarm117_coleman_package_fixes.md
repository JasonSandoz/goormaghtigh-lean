# swarm117 lane60 — exact amendments to Coleman adoption package

Draft only: this file is the only write; nothing applied, no
Lean/GHA/git/CAS. Source: `drafts/swarm117_coleman_package_review.md`
fixes 1–5 (+ its two minors), against
`drafts/swarm117_coleman_adoption_package.md` (lane45). Each
amendment below is paste-ready: location in the package,
exact insert/replace text. Main applies these to the package
(or executes them inline during the adoption edit); ceilings
unchanged throughout: H2 OPEN, `true_ann=0`, promotions=0, t8
not closed, slice y=0 mod 12, shadow c=19980 mod 3^10 only,
nothing uploadable; adoption flips presence only.

## Fix 1 — default-only scope (blocking for non-defaults)

Insert as a new first bullet in package step 1, before "For
each of the 11 keys":

```markdown
- [ ] EXECUTABLE COMBINATIONS — this package executes ONLY:
  adopt the 11 texts substantially as-is (L1-A unsplit, L3-A
  unfolded, rows 96/97 kept as ledger rows) + rKnown deferred
  to emission (step 2 default, no row 98 now). Any of: split
  L1-B, fold L3 into L1, drop row 96 or 97 to decisions-only,
  or row-98-now ⇒ STOP the whole package before pasting
  anything; steps 6–7 hard-code 11 rows numbered 87–97, the
  §10 ranges, companion B's records bullet, and delta C, and
  no row-98 text or §12-intro replacement exists in this
  package. A non-default choice needs a re-issued rows block
  (fresh lane), not an in-edit improvisation.
```

And in step 2, replace the sentence "Alternative — add row 98
now — requires amending §12 intro + companion B + companion C
in this same edit." with:

```markdown
Alternative — add row 98 now — is NOT executable from this
package (no row text, no exact §12-intro replacement): STOP
per step 1 and re-issue.
```

Also delete step 6C's trailing parenthetical "(If step 2 chose
row 98 now, amend the rKnown sentence here and in §12 intro/B
accordingly.)" — dead branch once fix 1 lands.

## Fix 2 — step-8 verification strength

Replace package step 8's last bullet ("Light check only…")
with:

```markdown
- [ ] Machine check on the adopted block (the labels-sheet
  check; `missing_main_labels()` alone cannot see a dropped,
  renamed, or empty-string entry — it counts only `None`
  values among keys present, `coleman_t8_promotion.py:130-152`):
  adopted block compiles, exactly the 11 keys in gen order,
  every value a non-empty string. Run verbatim:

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

  Quote `ADOPTED_BLOCK_OK keys=11 nonempty=11`, not this sheet.
- [ ] Light check only (main-run), named commands:
  `python3 drafts/coleman_t8_promotion.py` RESULT quoting
  `labels_missing=0`, `lean_fused_ready=1`; and
  `python3 drafts/coleman_t8_promotion.py --selftest` green
  with the replacement assertion below present (deleting the
  check does not count as green). Presence flip only — neither
  check verifies label correctness.
```

And in step 4, after "selftest check `lean_not_ready_labels`
(`:276-277`, asserts not-ready) updated in this edit", insert
the exact replacement:

```markdown
  Exact replacement at `coleman_t8_promotion.py:276-277`:
  `("lean_not_ready_labels", not cert["lean_fused_ready"]
  and len(cert["main_labels_missing"]) >= 1)` becomes
  `("lean_ready_labels_adopted", cert["lean_fused_ready"]
  and cert["main_labels_missing"] == [])`.
```

## Fix 3 — de-stale scope (step 4 additions)

Append four bullets to package step 4 (refusal itself stays;
wording only):

```markdown
- [ ] `drafts/gen_t8_promotion.py:143-144` comment: replace
  "# Main-supplied step-3 text (exec section 2). None = not yet
  supplied;\n# the fused emission refuses while any entry is
  None." with "# Main-supplied step-3 text (exec section 2),
  adopted <date> (OBLIGATIONS §12 rows 87-97, all OPEN);\n#
  presence only — fused emission still unimplemented and
  refusing below."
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
  fold-in + row 98 owed\n    at emission."
- [ ] `emit_fused()` refusal (`:560-564`): post-adoption it
  would refuse under gate `fused-not-staffed` with "main-
  supplied text/decisions owed: " + empty list — misleading.
  Replace the `refuse(...)` call with:
  `refuse("fused-emission-not-implemented", "labels/decisions
  adopted (OBLIGATIONS §12 rows 87-97 OPEN, presence only); "
  "fused emission not yet implemented. Use --finite-only for "
  "the exec 3.2 finite layer.")`
  (The `missing` computation above it may stay as a guard; if
  kept, it must not appear in the message when empty.)
- [ ] `drafts/coleman_t8_promotion.py` `verify()` ceiling
  string (`:253`): replace "fused Lean promotion blocked on
  MAIN_LABELS; " with "fused Lean promotion blocked on
  emit_fused() implementation (labels adopted, presence
  only); " — otherwise every RESULT print keeps quoting the
  stale blocker. Rest of ceiling unchanged ("closes no
  curve/leaf; H2 open; nothing uploadable").
```

## Fix 4 — insertion anchors for §12 and delta C

In package step 6C, replace "dated delta at file head" with:

```markdown
dated delta at file head, inserted as the NEWEST head delta:
immediately before the existing "Dated delta 2026-12-21
~09:03 PST" paragraph (`OBLIGATIONS.md:14` this slot;
re-verify — anchor is that paragraph, not the line number),
after the status-vocabulary paragraph.
```

In package step 7, replace "Paste the corrected block from
`swarm117_coleman_obligations_fixed.md` verbatim" with:

```markdown
Paste the corrected block from
`swarm117_coleman_obligations_fixed.md` verbatim, §12 placed
immediately AFTER §11 and BEFORE the friction footers
(`OBLIGATIONS.md` §11 `:2382-3448`, first footer
`## Friction footer (swarm63 …)` at `:3611` this slot;
re-verify — anchor is that footer heading, not the line
number). Never at EOF after the footers.
```

## Fix 5 — STATUS.md in the edit set (+ minors)

Append to package step 8:

```markdown
- [ ] Stale-quote sweep (same edit set): grep
  `labels_missing|lean_fused_ready` across STATUS.md /
  README.md / plan.md; fold the presence flip at its ceiling
  (emission/Lean/axioms/mutations still owed) or record an
  explicit same-turn deferral naming the file. Known hits
  this slot, STATUS.md only (README/plan: no hits):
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
```

Minors, same class:

- Step 0: replace "`OBLIGATIONS.md` still ends at row 86
  (verified this slot)" with "`OBLIGATIONS.md` numbered rows
  still end at 86 (file continues §10/§11/footers; verified
  this slot)". Also add the path the review noted missing:
  step 0's third bullet already cites
  `h2_coleman_branchA_p3_bridge.lean:235-241` — append "(repo
  root, not `drafts/`)".
- Step 3: replace "Check: grep adopted block for divisor
  brackets; each carries its coordinate system in the same
  sentence." with "Check: grep adopted block for the D0
  divisor brackets `[(0,0)…]` / `[(1,0)…]`; each carries its
  coordinate system (`X = 2x+1`) in the same sentence.
  (`[P-infinity]` / `[S-infinity]` in S1c carry no coordinate
  tag and must not false-flag.)"

## What was checked / not checked

Measured this slot: package text (steps 0–9) line-by-line
against review fixes 1–5; live anchors re-read —
`gen_t8_promotion.py:143-164` (comment + 11 `None`s),
`emit_fused()` `:543-564` (TODO + `fused-not-staffed`
refusal), `coleman_t8_promotion.py` `missing_main_labels()`
`:130-152`, ceiling `:253`, selftest `:276-277`; STATUS.md
hits `:67-68,124` (README/plan no hits);
`OBLIGATIONS.md:14` first head delta, §11 `:2382`, first
friction footer `:3611`, EOF `:3840`; labels-sheet machine
check wording (`swarm117_coleman_labels.md:31-32`). Not
verified: label/row mathematics (main step-1 gate), the AST
snippet executed (drafted, not run — no-apply scope), whether
main prefers default vs alternative decisions in fix 1.

## Friction footer

- Trouble: review fixes stated *what* was missing but several
  (de-stale strings, STATUS lines, anchors) still required the
  executing main to compose replacement text mid-edit — the
  exact improvisation fix 1 forbids for decisions. Rule: a
  review fix that is "main-fixable in-edit" ships with exact
  old→new strings and anchors, or it is reclassified as a
  drafting lane. Measure: adoption edit diff contains the
  strings above verbatim; zero composed-on-the-fly de-stale
  wording.
- Trouble: line-number anchors (`:3611`, `:14`, `:67`) rot
  under parallel lanes within hours. Rule: every anchor pairs
  line number with a greppable heading/paragraph string and
  says which one governs. Measure: next package's anchors all
  carry a quoted anchor string.
- Guessed: exact replacement wordings in fix 3 (gate rename
  `fused-emission-not-implemented`, ceiling string) and fix 5
  STATUS reflow — main may reword, but must not drop the
  presence-only qualifier. Measured: anchors/strings above.
  Not verified: mathematics, snippet execution, RESULT lines.
