# swarm110 phi t10 assembly fix (GHA 50896158696)

Failure: EXIT:1, maximum recursion depth at
`drafts/phi_t10_split/assembly.lean:593`, the `show` chain in
`rows_ok_of`.

## Diagnosis

The old proof did

```lean
show (rowOk lit0 && rowOk lit1 && ... && rowOk lit9 && true) = true
simp only [h0, ..., h9, Bool.true_and]
```

`show` is checked against the goal `certRows.all rowOk = true`
by defeq. Unfolding `certRows`/`List.all` gives
`Bool.and (rowOk lit0) _`, and whnf of `Bool.and` must evaluate
its first argument to choose a branch — so the elaborator
evaluates `rowOk lit0`, then lit1, … (symbolMask/powMod/irred
computation) purely to check the `show`. That is the
maxRecDepth blowup, and it also defeats the whole per-row
split: assembly was re-running every row in the elaborator
instead of consuming h0..h9.

Raising `maxRecDepth` alone would only let that evaluation
proceed further (slow, stack/memory risk, exactly the phi t10
OOM shape the split exists to avoid), so it is not the fix.

## Fix (assembly.lean only, `rows_ok_of` proof)

```lean
set_option maxRecDepth 8192 in
theorem rows_ok_of (h0 : ...) ... (h9 : ...) :
    certRows.all rowOk = true := by
  unfold certRows
  simp only [List.all, h0, h1, h2, h3, h4, h5, h6, h7,
    h8, h9, Bool.true_and]
```

- `unfold certRows` replaces only the list literal; no `show`,
  so no defeq test against an expanded `&&` chain.
- `simp only [List.all, ...]` rewrites `List.all` by its core
  equation lemmas (cons/nil) and each `rowOk lit_i` by `h_i`
  syntactically; `Bool.true_and` closes the chain. No `rowOk`
  term is evaluated, no `decide` added. Only core names are
  used (`List.all` is the def already in the goal;
  `Bool.true_and` was already used in this file) — assembly.lean
  has no imports, so no Mathlib/Batteries lemma names
  (e.g. `List.all_eq_true`, `List.all_cons`) were risked.
- `set_option maxRecDepth 8192 in` is retained only as
  headroom for elaborating the ten literal hypotheses; the
  proof no longer needs it to evaluate rows. If the next GHA
  run passes, it can be dropped in a follow-up to prove that.

Statement, hypotheses h0..h9, and everything above
`rows_ok_of` are unchanged. No other file in the split touched.

## Manifest

Regenerated `drafts/phi_t10_split/MANIFEST.sha256` in the
existing order/format (common, row0..row9, assembly):

- regen EXIT:0
- `sha256sum -c drafts/phi_t10_split/MANIFEST.sha256`: all 12
  OK, verify EXIT:0
- new assembly.lean sha256:
  `1e0b9483b2280458ce4d45b013542648622fc08e01d0a4025a7295f8a58f087d`
  (was `5283f7af1b4cd727d7836c18709020c3aa75f0a22dbf00e9e99876c02d2a922e`)

## Status / owed

NOT Lean-checked here (light task: no Lean/GHA/git). Next step
is main-agent GHA heavy-slot re-dispatch of assembly.lean
(correct ref, require RESULT+EXIT in slot.log) to confirm
EXIT:0; until then this is a justified fix, not a pass.
Residual risks if it still fails: `unfold certRows` equation
form, or `simp only [List.all]` equation-lemma shape — both
would fail fast with a named error, not maxRecDepth, and the
fallback is nested `cases` on membership via core lemmas only.

## Friction

- The split spec's assembly proof (`show` + simp) silently
  reintroduced whole-computation evaluation in the elaborator;
  rule: assembly/wiring proofs must never `show` an expanded
  Bool chain over certificate predicates — rewrite by equation
  lemmas + hypotheses only, and grep wiring files for `show`
  over `&&`/`rowOk`-style predicates before dispatch.
- No-import files: lemma-name availability (core vs
  Batteries/Mathlib) could not be verified locally without a
  Lean run; restricting to names already used in the file or
  the goal itself avoided the gamble.
