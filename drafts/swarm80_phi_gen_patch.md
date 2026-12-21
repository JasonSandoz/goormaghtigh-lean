# swarm80 3/10 — phi generator patch, apply-ready diff plan

Status: PLAN ONLY. No Lean, no generator run, no dispatch, no git,
nothing applied. Implements drafts/swarm79_phi_t10_fix.md
(--shape + diag variants, staged argmax row, tee streaming).
Implementer = one agent, main-serialized; files touched when
applied: drafts/gen_phi_bridge.py, .github/workflows/heavy-slot.yml,
plus generated diagnostic .lean files. Canonical
drafts/h2_phi_t10_bridge.lean never hand-edited; --shape full
(default) must emit byte-identical bytes (current sha256
e98d6cacc17c4861dc8fc97a39ac1d8c35e1a4db3c210a21dfa0d8224bfda053,
generator sha256 at read time
5d2bbc606a530b76e1d00d11ad8a68edf73c898334d5d545c8227527f64dbdf7;
re-record both before applying, line numbers below are anchors
at that generator state and will shift as hunks land).

## 1. Verified anchors (read-only inspection, this task)

gen_phi_bridge.py, 1693 lines:

- FORBIDDEN_WORDS ll.143-146; Refusal/refuse_assert ll.149-155.
- load_inputs ll.347-685 returns (result_line, rows, scaled,
  masks, inv_masks); rows are (p, h, bits) in log order, bits
  already asserted against recomputation inside load_inputs.
- emit_lean ll.702-1346: prologue ll.703-752 (coeff_lines,
  row_lines, row_literals, row_degrees, row_ok_order cheap-first
  ll.730-739, row_ok_lines ll.740-744 discarding bits as _bits,
  rows_ok_chain/simp ll.745-750, a0_scaled/s_fin/inv ll.751-753),
  header f-string ll.755-822, one body f-string ll.823-1345,
  `return header + body` l.1346.
- Body layout: namespace l.824; constants ll.826-834;
  unitCoeffs2 ll.836-842; certRows ll.844-849; invMasks l.853;
  certMasks l.855; Fp/symbol/rowOk defs ll.857-1058 (symbolBit
  ll.1011-1021, symbolMaskAux ll.1023-1030, symbolMask
  ll.1032-1033 referencing unitCoeffs2, rowOk ll.1040-1058);
  ker stack ll.1060-1310 (pow2..unitMasks, inv_ok ll.1105-1109
  decide+kernel, L1-L6, ker_trivial, ker_trivial_rows);
  per-row comment ll.1312-1315 + {row_ok_lines} l.1316;
  rows_ok ll.1318-1320; shape_ok ll.1322-1332 (references
  certRows/certMasks/invMasks); a0_row_ok ll.1334-1336;
  constants_ok ll.1338-1342; end namespace l.1344.
  Doubled braces {{ }} occur in ker stack (e.g. l.1112).
- check_emitted_text(text, row_count) ll.1349-1516: quote ban,
  FORBIDDEN_WORDS, line-initial-# ban, final newline,
  no-decide-over-certRows.all, row_ok count/order/strict-shape
  (strict regex ll.1410-1420 requires `decide +kernel` ending),
  certRows + rows_ok literal identity vs literal_by_index
  derived from row_ok theorems, rows_ok simp-list/order checks.
- main ll.1519-1615: argparse ll.1520-1549 (--curve/--log/
  --selmer/--out/--check), emit+check ll.1575-1576, refusal
  exit 2 with out-untouched sha report, --check byte-compare,
  write via tmp+os.replace, EMITTED/CHECK OK lines.

heavy-slot.yml, 93 lines: Run slot step ll.56-86, `set +e`,
header already tee'd to $LOG; lean l.72, gp l.76, python l.80
all `>>"$LOG" 2>&1; ec=$?` (no streaming); Upload log
`if: always()` ll.88-93 (does not run on job-timeout kill,
hence streaming is the fix, per swarm79 section 5).

Decide-bearing theorems in canonical emission (14): inv_ok,
row_ok_i cheap-first order [2,3,6,9,0,1,7,8,5,4] (argmax
degree row is index 4, deg 17, p=7, mask 637), shape_ok,
a0_row_ok, constants_ok. rows_ok is assembly, no decide.

## 2. Hunks, in apply order

### H1. Module docstring + shape constants (after FORBIDDEN_WORDS, ~l.146)

- Docstring Usage block: add --shape line + one paragraph:
  full is the only canonical/LTS-quotable shape; cheap/row4/
  row4staged/diag-* are diagnostics, headers say so, never
  quoted as the phi finite layer. Keep G1/G3/G8/ceiling text.
- Add:
  ```python
  SHAPES = ("full", "cheap", "row4", "row4staged",
            "diag-cheap", "diag-row4staged", "diag-full")
  DIAG_TWIN = {"diag-cheap": "cheap",
               "diag-row4staged": "row4staged",
               "diag-full": "full"}
  CANONICAL_OUT = Path("drafts/h2_phi_t10_bridge.lean")
  MARKER_RE = re.compile(
      r'^#eval IO\.eprintln "MARKER ([a-z0-9_]+) done"$')
  ```
  Marker spelling decision (resolves swarm79 section 2 vs 7):
  emit eprintln only (stderr, unbuffered under tee), checker
  accepts eprintln only. One spelling, tightest regex; do not
  accept println as a second dialect.

### H2. Argmax + marker helpers (before emit_lean, after fmt_int_list l.698)

```python
def argmax_degree_index(rows) -> int:
    degrees = [len(h) - 1 for _p, h, _bits in rows]
    top = max(degrees)
    refuse_assert(degrees.count(top) == 1,
                  "max h degree is not unique; shape split "
                  "premise false for this curve")
    return degrees.index(top)

def marker_line(name: str) -> str:
    return f'#eval IO.eprintln "MARKER {name} done"'
```
Never hard-code 4/17/7/637 in generator code; theorem names
keep log-order index (row_ok_4, staged prefix row4_ at t10,
generally f"row{idx}_").

### H3. emit_lean signature + prologue (ll.702-753)

- `def emit_lean(reg, result_line, rows, scaled, masks,
  inv_masks, shape="full") -> str:` Default keeps any other
  caller byte-identical.
- After row_ok_order asserts (l.739): `idx = argmax_degree_index(rows)`,
  `base_shape = DIAG_TWIN.get(shape, shape)`,
  `markers = shape in DIAG_TWIN`.
- Staged data, only if base_shape == "row4staged":
  `p4, h4, bits4 = rows[idx]`; refuse_assert
  `masks[idx] == sum(b << i for i, b in enumerate(bits4))`
  and `len(bits4) == len(scaled)` and all b in {0,1}.
- row_ok_lines becomes a function of index set (H5), not a
  fixed all-rows string; rows_ok_chain/simp unchanged (full).

### H4. Header variant (ll.755-822)

Full/diag-full-twin header: untouched text. For base_shape
!= full, insert one paragraph before the closing `-/`
(after the ker_trivial paragraph, which itself describes
absent content in row4 shapes — the inserted paragraph must
explicitly override: which of inv_ok/ker stack/rows_ok/
certRows are absent in this shape, diagnostic-only, not the
phi finite layer, ceiling above inherited unchanged, marker
lines present iff diag). Implement as
`header = header_full if base_shape == "full" else
header_full.replace("\n-/\n", shape_para + "\n-/\n", 1)`
with refuse_assert the replace fired exactly once; never
fork the whole header f-string (drift risk). Header para
must itself pass bans: no quotes, no line-initial #, no
forbidden words (write "shape cheap" etc. in words).

### H5. Body segment refactor (ll.823-1346) — the risky hunk

Split the one body f-string into segment f-strings by moving
text verbatim, no retyping. Join convention (this is what
makes byte-identity checkable): every segment ends with a
single "\n" after its last content line and carries no
leading/trailing blank line; segments join with "\n" (one
blank line); final text = header + "\n" + "\n".join(segments),
where the last segment (end namespace) already ends with
"\n", giving the final newline with nothing appended.
Concretely verify against current layout: header ends "-/\n", body begins
"\nnamespace" (one blank), each block above is separated by
exactly one blank line, file ends "end ...\n". Encode that
once in the join, strip exactly the corresponding blank
lines at segment edges, nothing else.

Segments:
- seg_defs(include_cert: bool): ll.824-1058 verbatim, except
  when include_cert is False drop ll.844-855 blocks
  (certRows comment+def, invMasks comment+def, certMasks def)
  as whole blocks. Keep constants, unitCoeffs2 (symbolMask
  references it — dropping it breaks row4 shapes; swarm79
  section 3.2 keep-list corrected on this point), all Fp/
  symbol/rowOk defs. Implement the drop by composing
  seg_defs from three verbatim chunks (pre-cert ll.824-842,
  cert ll.844-855, post-cert ll.857-1058) joined per the
  convention; full/cheap include all three.
- seg_ker(markers): ll.1060-1310 verbatim. Marker insertion:
  if markers, insert marker_line("inv_ok") + "\n" immediately
  after inv_ok's `  decide +kernel` line (l.1109), before the
  blank line preceding L1 comment. Implement as a targeted
  replace on the segment string with refuse_assert count==1
  on the anchor "      = unitMasks 10 := by\n  decide +kernel\n"
  — do not build a general marker-injection framework.
- seg_rows(indices, markers): per-row comment + row theorems.
  Full: comment ll.1312-1315 verbatim. Non-full: replacement
  comment stating shape and that rows_ok is absent (current
  comment claims rows_ok below; false in cheap/row4 — must
  not ship). Each theorem exactly as today:
  `theorem row_ok_{i} : rowOk {row_literals[i]} = true := by\n
  decide +kernel`, joined "\n\n"; if markers, append
  "\n" + marker_line(f"row_ok_{i}") to each theorem chunk
  (marker directly after decide line, blank separator after).
- seg_staged(markers): H6, replaces seg_rows for row4staged.
- seg_tail(base_shape, markers): full: rows_ok+shape_ok+
  a0_row_ok+constants_ok verbatim ll.1318-1342; cheap:
  shape_ok+a0_row_ok+constants_ok only; row4/row4staged:
  empty. Markers after shape_ok/a0_row_ok/constants_ok
  decide lines (targeted replaces, count==1 each; anchors are
  their closing `  decide +kernel` lines — anchor on enough
  preceding statement text to be unique, since the bare
  decide line repeats).
- seg_end: `end {namespace}` l.1344.

Assembly:
```python
parts = {
  "full":       [defs(True), ker, rows(all), tail],
  "cheap":      [defs(True), ker, rows(all_but_idx), tail],
  "row4":       [defs(False), rows([idx])],
  "row4staged": [defs(False), staged],
}[base_shape] + [end]
```
cheap row order = row_ok_order filtered to i != idx.
Brace hazard: ker segment keeps {{ }} doubling exactly as
today; any segment converted to a plain (non-f) string must
have braces un-doubled in the same edit — prefer keeping
every segment an f-string even if it interpolates nothing,
so moved text needs zero brace edits.

### H6. Staged block emission (new code, swarm79 section 4)

Names: pre = f"row{idx}" (row4 at t10). All literals derived:
p4, h4 via fmt_int_list, mask4 = masks[idx], scaled literals
fmt_int_list(scaled[i]), bits4. Emission order, each chunk
joined "\n\n", marker appended per chunk iff markers:

1. `{pre}_modg : (modPoly {p4} (trim (List.replicate
   {reg["degree"]} (4 % {p4}) ++ [1 % {p4}])) {h4lit}
   == []) = true := by decide +kernel`
   (mirrors rowOk subterm with p/h substituted; degree from
   registry, not literal 19 in code).
2. `{pre}_bit_{i} : symbolBit {p4} {h4lit} {scaled_lit_i}
   = some {bits4[i]} := by decide +kernel` for i in range.
3. `{pre}_irred : irreducible {p4} {h4lit} = true := by
   decide +kernel`
4. `{pre}_mask : symbolMask {p4} {h4lit} = some {mask4} := by`
   `  show symbolMaskAux {p4} {h4lit} [{scaled lits joined}] 1
        = some {mask4}`
   `  simp only [symbolMaskAux, {pre}_bit_0, ..., {pre}_bit_9]
        <;> decide +kernel`
   The `<;> decide +kernel` closes either a leftover closed
   Nat/Option equality or nothing (zero goals = success);
   this replaces swarm79's untestable post-simp fallback.
   Still UNTESTED until first slot (match unfolding).
5. `row_ok_{idx} : rowOk {row_literals[idx]} = true := by`
   `  show ({chain}) = true`
   `  simp only [{pre}_modg, {pre}_irred, {pre}_mask]
        <;> decide +kernel`
   where chain is rowOk's conjunct chain (ll.1045-1058) with
   p/h/mask literals substituted and t10index/t10Sfin/pmax/
   degree kept as in the def (defeq by unfolding rowOk lets,
   same pattern as rows_ok show). Generator-side assert:
   chain contains the modg/irred/mask subterms
   character-for-character as emitted in 1/3/4 LHSs, else
   refuse (simp must not silently miss).
   Note residue decide re-runs only cheap conjuncts; the
   three expensive subterms are already rewritten to true /
   some mask. If simp only fails to rewrite inside `==`,
   residue decide would re-pay full row cost — checker
   cannot detect this; first diag slot markers bracket it
   (marker after {pre}_mask, then row_ok_{idx}).

### H7. check_emitted_text parametrization (ll.1349-1516)

New signature:
`check_emitted_text(text, row_count, shape="full",
row_literals=None, idx=None)` — defaults reproduce today's
checks exactly. main always passes all five.

- Diag pre-pass: if shape in DIAG_TWIN, extract lines
  matching MARKER_RE; marker names in order must equal the
  expected decide-bearing inventory for the twin (table
  below); strip those lines, run every remaining check on
  stripped text as the twin shape. Any other line-initial #
  or any quote outside marker lines refuses (existing bans
  then apply unchanged to stripped text — implement by
  checking stripped text, plus asserting stripped text has
  no marker-shaped line left).
- Expected row_ok index set/order per base shape: full =
  today; cheap = cheap-first minus idx, refuse if
  row_ok_{idx} or `theorem rows_ok` present; row4 = [idx]
  only, refuse if inv_ok/ker_trivial/rows_ok/certRows/
  invMasks/certMasks present; row4staged = [idx] but strict
  decide-shape regex does not apply to it (assembly proof),
  staged checks below instead. Degree/order re-parse from
  literals: for cheap, expected order computed over emitted
  subset; literal_by_index incomplete by design.
- certRows literal identity: full as today; cheap compares
  certRows literals against passed row_literals (full log
  order, incl. omitted row) — refuse if row_literals is
  None for cheap; row4/staged: assert no certRows def.
- rows_ok block checks: full only; other shapes assert
  absence. shape_ok/a0/constants presence: full+cheap
  exactly once each; row4/staged absent. inv_ok/ker_trivial
  presence: full+cheap; absent in row4/staged.
- Staged checks (row4staged + diag twin after stripping):
  theorem names exactly [{pre}_modg, {pre}_bit_0..9,
  {pre}_irred, {pre}_mask, row_ok_{idx}] in order; modg/
  bit/irred each end `decide +kernel` single-decide shape;
  bit RHS values re-parsed, sum b_i*2^i == mask parsed from
  row_ok_{idx} literal; bit scaled-coeff literals count ==
  row_count; {pre}_mask simp list names exactly
  symbolMaskAux + bit theorems; row_ok_{idx} statement is
  the literal tuple, simp list exactly [modg, irred, mask],
  and no decide in either assembly except the trailing
  `<;> decide +kernel` residue form (assert exact suffix).
- Forbidden words / final newline / no-decide-over-
  certRows.all: all shapes, unchanged.

Expected marker inventories:
- diag-full: inv_ok, row_ok_[2,3,6,9,0,1,7,8,5,4] (cheap-
  first, derived not hard-coded), shape_ok, a0_row_ok,
  constants_ok (14).
- diag-cheap: inv_ok, cheap-first minus idx, shape_ok,
  a0_row_ok, constants_ok (13 at t10).
- diag-row4staged: row4_modg, row4_bit_0..9, row4_irred,
  row4_mask, row_ok_4 (14 at t10; names derived from idx).

### H8. main CLI + guards + diag equivalence (ll.1519-1615)

- Add `--shape` choices=SHAPES default="full".
- Path guards before load_inputs (refuse exit 2, out
  untouched, same REFUSE format; perform before out_before
  snapshot is fine, but keep snapshot first so untouched
  report still prints):
  - shape != full and out resolves to CANONICAL_OUT: refuse.
  - shape == full and basename contains _diag/_cheap/_row4:
    refuse.
  - diag shape and not basename.endswith("_diag.lean"):
    refuse; non-diag shape and "_diag" in basename: refuse.
  Suggested outs (document in --help): cheap ->
  drafts/h2_phi_t10_cheap.lean, row4 -> ..._row4.lean,
  row4staged -> ..._row4staged.lean, diag-X -> twin
  basename + _diag.lean. Not enforced beyond guards above.
- Emit: `text = emit_lean(..., shape=args.shape)`;
  row_literals recomputed in main? No — emit_lean owns
  literals; return them or recompute identically in main
  from rows/masks via fmt_int_list (same formula ll.725-728;
  duplication is a drift site — prefer emit_lean returning
  (text, row_literals, idx) and updating the one caller).
  Then check_emitted_text(text, len(rows), args.shape,
  row_literals, idx).
- Diag equivalence: if diag, also emit twin in memory,
  strip MARKER_RE lines from diag text, refuse unless
  byte-identical to twin. (Checker already validates marker
  inventory; this validates everything else.)
- EMITTED/CHECK OK lines gain `shape={args.shape}`.
  --check semantics unchanged per shape.

### H9. heavy-slot.yml streaming (ll.72/76/80)

Each branch, replace `>>"$LOG" 2>&1` + `ec=$?` with:
```yaml
/usr/bin/time -v lean -j1 -s65536 "${{ inputs.target }}" 2>&1 | tee -a "$LOG"
ec=${PIPESTATUS[0]}
```
Same for gp/python. PIPESTATUS read on the immediately
following line only; no pipefail (set +e already, and
pipefail would make ec tee's failure mode ambiguous).
Nothing else in the workflow changes; timeout_minutes stays
dispatch-time discipline (explicit, >=60 for phi decide
shapes, main agent only, record head + target sha256).

## 3. Verification ladder (implementer, in order, stop on fail)

1. py_compile generator. Regenerate full to a temp path,
   sha256 must equal pre-patch canonical sha (recorded
   above / re-recorded at apply time). Mismatch = refactor
   drift: fix segments, never regenerate canonical to match.
   Then --check full against canonical.
2. Generate cheap, row4, row4staged, diag-cheap,
   diag-row4staged, diag-full to suggested paths; --check
   each. Confirm headers carry shape paragraph (non-full)
   and canonical header unchanged.
3. Negative tests (temp copies / temp outs only, never repo
   files): corrupt one marker name -> REFUSE; flip one
   staged bit RHS -> REFUSE (mask assembly assert); flip
   mask digit in row_ok_4 literal -> REFUSE; flip h4
   coefficient in a bit theorem only -> checker passes but
   decide would fail at slot (record as slot-binding, not
   checker-binding); --shape cheap with canonical --out ->
   REFUSE untouched; --shape full with _diag out -> REFUSE.
4. Static audit of staged text: names, literals vs certRows
   row 4, simp lists, chain subterm identity (H6 assert
   already enforces; eyeball once anyway).
5. Slots (main only, serialized, timeout >= 60, head +
   sha256 logged): diag-cheap first, then diag-row4staged.
   Interpretation per swarm79 section 6: diag pass is
   evidence about the twin, cheap pass says nothing about
   row 4, staged pass says nothing about monolithic timing;
   canonical acceptance still needs full-shape pass (or the
   recorded Jason decision to fold staged block into full).
   No slot is authorized by this plan itself.

## 4. Risks / stop conditions

- Segment join blank-line drift: caught at ladder step 1;
  do not proceed past a sha mismatch for any reason.
- simp only [symbolMaskAux] match unfolding and row_ok_4
  show-chain defeq: untested, first diag-row4staged slot is
  the test; failure is fast/located, markers bracket it.
  Fallback spellings per swarm79 section 4 item 4; record
  which spelling shipped in the check log.
- Single bit theorem hangs/OOMs: granularity exhausted;
  next lever is certificate-style staged squaring (separate
  spec). native_decide stays forbidden in all shapes here.
- Checker weakening creep: every relaxation above is
  shape-scoped and paired with an absence assertion for the
  other shapes; a hunk that relaxes full-shape checks is
  out of plan, stop and re-spec.

## 5. Friction footer

- Friction: swarm79 spec was implementable but three details
  would have cost the implementer a discovery round each:
  marker spelling conflict (println section 2 vs eprintln
  section 7), unitCoeffs2 wrongly droppable in row4 defs
  (symbolMask references it), and the per-row comment
  claiming rows_ok below in shapes where it is absent. Also
  checker literal derivation silently assumes every row has
  a row_ok theorem, false in cheap.
- Smallest fixing rule: a shape/variant spec must include
  (a) one exact spelling for any new emitted syntax,
  (b) a def-dependency check for every dropped block
  (grep references, not memory), (c) an inventory of
  comments/assertions whose truth depends on shape.
  Measure: implementer applies H1-H9 with zero spec
  questions; ladder step 1 sha match on first or second try.
- Guessed (untested; no Lean/generator run in this scope):
  simp match unfolding, show-chain defeq, `<;> decide
  +kernel` residue behaviour, eprintln flush under tee,
  per-bit kernel cost. Not guessed: anchors/line layout,
  theorem inventory and order, ban list, checker structure,
  workflow tee/PIPESTATUS mechanics, canonical sha above.
