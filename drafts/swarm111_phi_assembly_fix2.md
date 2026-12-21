# swarm111 phi assembly fix2 — set_option after doc comment

GHA 50897891524 FAILURE (syntax): `assembly.lean:579 unexpected
token set_option`. No git/Lean/GHA run in this lane (light fix only);
re-dispatch is main's.

## Cause

In `drafts/phi_t10_split/assembly.lean` the `rows_ok_of` declaration
was laid out as:

```lean
/-- Per-row rowOk checks, ... -/

set_option maxRecDepth 8192 in
theorem rows_ok_of ...
```

A `/-- ... -/` doc comment must attach directly to a declaration
command. `set_option ... in` is a command-level modifier, not a
declaration the doc comment can attach to, so Lean 4.34's parser
rejects the `set_option` token immediately after the doc comment
(blank line in between notwithstanding).

## Fix (only file changed besides MANIFEST + this note)

Repositioned, not removed: `set_option maxRecDepth 8192 in` now
precedes the doc comment, which attaches directly to the theorem:

```lean
set_option maxRecDepth 8192 in
/-- Per-row rowOk checks, cheap-first by h degree with
the degree seventeen row last; each decide +kernel
carries one row only.  rows_ok below is assembled by
rewriting with these, with no decide over certRows.all. -/
theorem rows_ok_of
    (h0 : rowOk (5, [3, 3, 1], 620) = true)
    ...
```

Now at assembly.lean:576 (`set_option`), :577–580 (doc comment),
:581 (`theorem rows_ok_of`). The `maxRecDepth 8192` headroom is
preserved for elaborating the ten literal hypotheses, scoped by
`in` to this one command only. Proof body unchanged verbatim:
`unfold certRows` + `simp only [List.all, h0, ..., h9,
Bool.true_and]`, with the no-`show`/no-row-evaluation comment kept.
No other declaration, hypothesis, or row literal touched; net
−1 line (blank line between doc comment and `set_option` removed),
608 lines total.

Caveat: syntax validity of `set_option ... in /-- ... -/ theorem`
is by Lean 4 command grammar (the `in` command is the documented
declaration), not machine-checked here — this lane ran no Lean.
If GHA still rejects it, the fallback is converting `/-- -/` to a
plain `/- -/` block comment (loses doc attachment, zero semantics);
do not instead drop the `set_option`, which the elaboration
headroom argument in the proof comment relies on.

## Manifest

Regenerated `drafts/phi_t10_split/MANIFEST.sha256` in the existing
order (common, row0–row9, assembly), 12 entries:

- regen: `sha256sum ... > MANIFEST.sha256` EXIT:0
- verify: `sha256sum -c MANIFEST.sha256` — all 12 OK, EXIT:0
- new assembly.lean sha256:
  `ad4cde0448ac979d9c43c65a72cad9732ef35d404214e199edb45579c22d3ec1`
  (was `1e0b9483b2280458ce4d45b013542648622fc08e01d0a4025a7295f8a58f087d`)

Only the assembly line of the manifest changed value; common/row
hashes byte-identical to before.

RESULT swarm111_phi_assembly_fix2 run=50897891524 failure=syntax_set_option_after_doccomment fix=reposition_set_option_before_doccomment maxRecDepth=8192_kept proof=unfold_simp_unchanged assembly_lines=608 manifest_entries=12 manifest_regen_EXIT:0 manifest_check_EXIT:0 lean_run=0 gha_run=0 closes=0 EXIT:0

## Friction footer

- Slowed by: GHA line 579 vs local 581 (2-line offset between the
  dispatched assembly and the working copy) — located by grep for
  `set_option` rather than trusting the line number.
- Guessed: that `set_option ... in` wrapping a doc-commented
  theorem parses in 4.34 (grammar reasoning only; no Lean run
  allowed in this lane). Fallback named above if wrong.
- Rule that would help: generators/emitters that prepend
  `set_option ... in` to a declaration must insert it before any
  `/-- -/` doc comment, never between doc comment and theorem;
  add a grep lint `grep -A2 '^/-' | grep set_option` (doc comment
  immediately followed by set_option) to the phi split preflight.
