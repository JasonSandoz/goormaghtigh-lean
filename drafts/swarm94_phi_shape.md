# swarm94 8/10 — phi --shape hunks (apply-ready) + diag dispatch specs

Scope ONLY this file. NO Lean/git/heavy/dispatch by author.
Source spec: drafts/swarm80_phi_gen_patch.md (H1–H9, full detail
there; this sheet is the implementer's checklist + dispatch
cards, re-anchored to disk 2026-12-21 ~09:45 PST).

FOLD: nothing applied since swarm80/83/93 — generator and
canonical shas are bit-identical to the swarm80 pins, no
--shape, no diag/cheap/row4 files, workflow still buffered.
The ONLY drift: heavy-slot.yml grew 93→177 lines (sage branch,
inner_timeout_seconds input), so swarm80 H9 line numbers are
stale; H9 below is re-anchored by content. Phi t10 remains
Lean-UNCHECKED; un-reshaped full re-dispatch stays forbidden
(local OOM EXIT:-9; GHA 50845845193 SIGTERM 143; 50847253259
VOID, 0 artifacts). Next artefact must be the applied patch
or a banked slot.log — no further phi state sheets.

## 0. Disk-verified pins (re-record immediately before applying)

- drafts/gen_phi_bridge.py: 1693 lines, sha256
  5d2bbc606a530b76e1d00d11ad8a68edf73c898334d5d545c8227527f64dbdf7
  (= swarm80 pre-patch pin). Anchors spot-verified:
  FORBIDDEN_WORDS l.143, load_inputs l.347, emit_lean l.702,
  row_ok_order ll.727–742, `return header + body` l.1346,
  check_emitted_text l.1349, main l.1519.
- drafts/h2_phi_t10_bridge.lean: 644 lines, sha256
  e98d6cacc17c4861dc8fc97a39ac1d8c35e1a4db3c210a21dfa0d8224bfda053.
  Decide theorems: inv_ok l.368; row_ok cheap-first
  [2,3,6,9,0,1,7,8,5,4] ll.579–606 (argmax row_ok_4, deg 17,
  p=7, mask 637, last); rows_ok l.609 (simp, no decide);
  shape_ok l.622, a0_row_ok l.634, constants_ok l.638. 14
  decide-bearing theorems total.
- .github/workflows/heavy-slot.yml: 177 lines, sha256
  e38ab802fb5582d5028be676d22aedc304c3c312362621b4d56b4de93abddf05.
  Inputs: kind/target/args/env/inner_timeout_seconds/
  timeout_minutes (default 120, max 350)/oai. Run-slot lean
  l.146, gp l.150, python l.154, sage l.159 — all still
  `>>"$LOG" 2>&1; ec=$?` (buffered, no tee/PIPESTATUS).
  Upload log `if: always()` present (does not survive
  job-timeout kill — streaming is the fix).
- No drafts/*phi*diag*, *cheap*, *row4* files exist.

## 1. Hunks in apply order (one implementer, main-serialized)

Files touched: drafts/gen_phi_bridge.py,
.github/workflows/heavy-slot.yml, generated diagnostic .lean
files. Canonical bridge never hand-edited.

- H1 constants (~l.146, after FORBIDDEN_WORDS): docstring
  --shape paragraph (full = only canonical/LTS-quotable;
  cheap/row4/row4staged/diag-* diagnostic-only, headers say
  so); SHAPES=("full","cheap","row4","row4staged",
  "diag-cheap","diag-row4staged","diag-full"); DIAG_TWIN map;
  CANONICAL_OUT=Path("drafts/h2_phi_t10_bridge.lean");
  MARKER_RE for exactly `#eval IO.eprintln "MARKER <name> done"`
  (eprintln only — one spelling, no println dialect).
- H2 helpers (before emit_lean, after fmt_int_list ~l.698):
  argmax_degree_index(rows) with refuse_assert unique max
  degree (never hard-code 4/17/7/637); marker_line(name).
- H3 emit_lean signature/prologue (ll.702–753): shape="full"
  default; idx/base_shape/markers derived after row_ok_order
  asserts; staged data (p4,h4,bits4) only for row4staged,
  with mask/bits refuse_asserts; row_ok_lines becomes a
  function of the emitted index set.
- H4 header variant (ll.755–822): full header untouched;
  non-full inserts ONE shape paragraph before closing `-/`
  via single replace + refuse_assert fired once (never fork
  the header f-string). Paragraph overrides ker/rows_ok
  claims for absent content, diagnostic-only, passes all
  bans (no quotes, no line-initial #, no forbidden words).
- H5 body segment refactor (ll.823–1346) — RISKY hunk.
  Split the one body f-string into verbatim segment
  f-strings (keep f-string form everywhere: zero brace
  edits, {{ }} doubling preserved). Join convention: each
  segment ends single "\n", no edge blank lines, join with
  "\n", final = header + "\n" + "\n".join(segments).
  Segments: defs(include_cert) ll.824–1058 composed of
  pre-cert/cert(ll.844–855, dropped iff row4*)/post-cert
  chunks — unitCoeffs2 KEPT always (symbolMask references
  it); ker ll.1060–1310 (+ inv_ok marker by targeted
  replace, count==1); rows(indices) with shape-true comment
  (non-full comment must not claim rows_ok below);
  staged (H6); tail (full: rows_ok+shape_ok+a0+constants;
  cheap: minus rows_ok; row4*: empty; markers by targeted
  replaces anchored on statement text, not bare decide
  line); end namespace. Assembly per swarm80 §H5 table;
  cheap row order = cheap-first minus idx.
- H6 staged block (row4staged): derived names row{idx}_*
  (row4_* at t10), all literals derived, order:
  _modg decide, _bit_0..9 symbolBit decides, _irred decide,
  _mask via `show symbolMaskAux …; simp only [symbolMaskAux,
  _bit_0..9] <;> decide +kernel`, row_ok_{idx} via show-chain
  + `simp only [_modg,_irred,_mask] <;> decide +kernel`.
  Generator assert: chain contains modg/irred/mask subterms
  character-for-character as emitted, else refuse.
  UNTESTED until first slot (simp match unfolding, show
  defeq, residue decide).
- H7 check_emitted_text(text,row_count,shape="full",
  row_literals=None,idx=None): defaults = today's checks
  exactly. Diag pre-pass: marker names/order must equal
  expected inventory, strip marker lines, run twin checks
  on stripped text (bans unchanged). Per-shape presence/
  absence asserts (cheap: no row_ok_{idx}/rows_ok, certRows
  vs passed row_literals; row4*: no inv_ok/ker/rows_ok/
  certRows/invMasks/certMasks/shape_ok/a0/constants).
  Staged checks: exact theorem-name order, bit RHS sum
  == mask in row_ok literal, exact simp lists, assembly
  proofs end exactly `<;> decide +kernel`. Every relaxation
  shape-scoped + paired absence assert; any hunk relaxing
  full-shape checks = STOP, out of plan.
- H8 main CLI/guards (ll.1519–1615): --shape choices=SHAPES
  default full; path guards refuse exit 2 out-untouched
  (non-full→canonical out; full→_diag/_cheap/_row4 basename;
  diag must end _diag.lean, non-diag must not contain
  _diag). emit_lean returns (text,row_literals,idx) — no
  literal recomputation in main (drift site). Diag
  equivalence: strip markers, byte-identical to in-memory
  twin, else refuse. EMITTED/CHECK OK gain shape=.
  Suggested outs: drafts/h2_phi_t10_cheap.lean,
  _row4.lean, _row4staged.lean, diag = twin basename
  + _diag.lean (i.e. h2_phi_t10_cheap_diag.lean,
  h2_phi_t10_row4staged_diag.lean).
- H9 workflow streaming (re-anchored): all FOUR branches
  (lean l.146, gp l.150, python l.154, sage l.159 — sage
  is new since swarm80; patch it too or record why not).
  Replace `>>"$LOG" 2>&1` + `ec=$?` with
  `… 2>&1 | tee -a "$LOG"` then `ec=${PIPESTATUS[0]}` on
  the immediately following line. No pipefail. Nothing
  else in the workflow changes.

## 2. Byte-identity gate (ladder, in order, stop on fail)

1. py_compile. Regenerate --shape full (default) to a TEMP
   path; sha256 MUST equal e98d6cac…da053 (re-recorded
   pre-apply pin). Mismatch = segment-join drift: fix
   segments, NEVER regenerate canonical to match, do not
   proceed past a mismatch for any reason. Then --check
   full against canonical: PASS required.
2. Generate cheap, row4, row4staged, diag-cheap,
   diag-row4staged, diag-full to suggested paths; --check
   each; eyeball non-full headers carry shape paragraph,
   canonical header unchanged, canonical sha still pinned.
3. Negative tests (temp copies/outs only): corrupt marker
   name → REFUSE; flip staged bit RHS → REFUSE; flip mask
   digit in row_ok_4 literal → REFUSE; --shape cheap with
   canonical --out → REFUSE untouched; --shape full with
   _diag out → REFUSE. (Flip h-coeff in one bit theorem:
   checker passes, decide binds at slot — record as such.)
4. Static audit staged text once: names, literals vs
   certRows row 4, simp lists, chain subterm identity.
Only then: prep at Jason-approved pushed head (commit/push
within standing H2 approval; this sheet authorizes neither
dispatch nor push by itself).

## 3. Dispatch spec A — diag-cheap FIRST (main only)

- Preconditions: §2 ladder green; generator+workflow+diag
  files at pushed head; dispatch record same minute
  (run/kind/target/head/target-sha256/caps); one-heavy-slot
  discipline (queue_v3) — no parallel phi slot.
- Inputs: kind=lean,
  target=drafts/h2_phi_t10_cheap_diag.lean, args="",
  env="", oai=false, timeout_minutes=60,
  inner_timeout_seconds=3300. Inner < job timeout by
  design: inner kill banks EXIT:124 + elapsed + upload,
  instead of job-kill VOID with zero bytes (50847253259).
  Never ~5m; never un-reshaped full.
- Expected markers in slot.log, in order (13): inv_ok,
  row_ok_2, row_ok_3, row_ok_6, row_ok_9, row_ok_0,
  row_ok_1, row_ok_7, row_ok_8, row_ok_5, shape_ok,
  a0_row_ok, constants_ok. (Cheap-first minus row_ok_4.)
- Acceptance: banked slot.log with EXIT:0 + elapsed_seconds
  + /usr/bin/time -v peak RSS + head line == dispatched
  head + all 13 markers. Run conclusion alone ≠ acceptance.
- Reading: EXIT:0 ⇒ everything except argmax row is cheap;
  row_ok_4 isolated as the cost. Stall/timeout ⇒ last
  marker names the expensive theorem; do NOT dispatch B
  until folded. Cheap pass says NOTHING about row 4.

## 4. Dispatch spec B — diag-row4staged SECOND (main only)

- Preconditions: A banked EXIT:0 (or explicit main fold
  overriding); same record discipline. Plain row4
  (monolithic argmax decide) is NOT dispatched — it is the
  suspect shape; row4 file exists only as checker/twin
  artefact unless main explicitly cards it.
- Inputs: kind=lean,
  target=drafts/h2_phi_t10_row4staged_diag.lean, args="",
  env="", oai=false, timeout_minutes=90,
  inner_timeout_seconds=4800.
- Expected markers in order (14): row4_modg,
  row4_bit_0 … row4_bit_9, row4_irred, row4_mask,
  row_ok_4.
- Acceptance: as A (EXIT:0 + elapsed + peak RSS + head +
  14 markers). Marker gaps localize: hang in a _bit_i ⇒
  granularity exhausted, next lever certificate-style
  staged squaring (separate spec); fail at _mask/row_ok_4
  assembly ⇒ simp-unfolding/show-defeq spelling, fast and
  located, record shipped spelling; residue decide
  re-paying full row cost shows as long _mask→row_ok_4 gap.
- Reading: staged pass says NOTHING about monolithic
  timing. Canonical acceptance still needs full-shape pass
  OR recorded Jason decision to fold staged block into
  full. Only after A+B EXIT:0: axioms scratch + M1–M6
  mutations, serial slots (apply_phi_axioms_card bundle,
  re-grep inventory; its Gate 0 referencing 50847253259
  is dead as written).
- Ceiling either way: t10 finite layer only; delta_class
  open (slack 5); GRH label unmoved; native_decide
  forbidden in all shapes here (diagnostic-only elsewhere,
  ofReduceBool, not LTS).

## 5. Friction footer

- FOLD: swarm79/80 specified this apply-ready; swarm83→93→94
  re-verified non-application three times. Owner rule
  (restated, now with the slot named): ONE main-serialized
  implementer applies H1–H9 + §2 ladder as the next phi
  assignment, then main dispatches A then B per §3/§4.
  Any next swarm brief carrying phi as a re-check instead
  of that assignment is the friction repeating.
- New friction caught this sheet: swarm80 H9 anchors rotted
  in 1 day (workflow 93→177 lines, sage branch + inner
  timeout added) while generator anchors held exactly.
  Smallest fixing rule: patch plans anchor by quoted
  content + file sha, line numbers secondary; implementer
  re-verifies sha first and re-anchors by content on
  mismatch instead of trusting lines. Measure: H9 applies
  with zero line-number questions.
- Guessed/untested (no Lean/generator run in scope): simp
  match unfolding, show-chain defeq, `<;> decide +kernel`
  residue, eprintln flush under tee, per-bit kernel cost,
  inner-timeout banking under tee (PIPESTATUS after timeout
  kill). Not guessed: pins/anchors above, marker
  inventories, guard/ladder logic, workflow input names.
