# swarm79 3/10 — phi_t10 next-shape fix, implement-ready spec

Status: SPEC ONLY. No Lean, no generator run, no dispatch, no git.
Implements the fix ordered in drafts/swarm78_phi_t10_fail.md
(run 50845845193, exit 143 SIGTERM at ~228 s lean time,
inconclusive; prime suspect row_ok_4, p=7, deg-17 h, last).
Sole Lean writer stays drafts/gen_phi_bridge.py; never hand-edit
any emitted .lean. Dispatch remains main-agent-only, serialized.

## 0. Skeleton

1. Conflict found in swarm78 step 1 (markers vs generator bans)
2. Design: --shape variants of one generator, canonical unchanged
3. Exact gen_phi_bridge.py changes (CLI, emit refactor, checks)
4. Staged row_ok_4 sub-theorems + assembly proof shape
5. heavy-slot.yml streaming change
6. Dispatch sequence + acceptance / interpretation table
7. Risks, fallbacks, mutation tests
8. Friction footer

## 1. Conflict: swarm78 markers cannot go in the canonical file

swarm78 step 1 suggests generator-emitted
`#eval IO.println "row_ok_2 done"` markers. As-is that breaks
the generator's own backstop, check_emitted_text
(gen_phi_bridge.py, ~line 1355):

- any double-quote character anywhere in emitted text refuses;
- any line-initial `#` refuses;
- FORBIDDEN_WORDS (sorry/admit/axiom/native_decide/macro/
  syntax/elab/attribute) refuse, word-boundary.

These bans are deliberate LTS hygiene (no string literals, no
commands), not accidents. Relaxing them in the canonical
h2_phi_t10_bridge.lean to gain diagnostics would permanently
weaken the submittable artifact for a one-run debugging need.
There is also no marker spelling that prints without a
command: a `theorem ..._done : True := trivial` prints
nothing, and every printing command (`#eval`, `#check`) is
line-initial `#`.

Resolution: markers live only in a generated diagnostic
variant, proved byte-identical to its non-diagnostic twin
modulo the marker lines themselves (section 3.4). The
canonical file keeps every current ban and, at default
settings, stays byte-identical to today's emission.

Second correction to swarm78 step 2: the nine cheap rows
cannot certify "rows_ok-shape" without row 4 — rows_ok is
certRows.all rowOk and its simp assembly names all ten
row_ok_i. The cheap variant therefore certifies inv_ok +
ker stack + nine row_ok_i + shape/a0/constants, and
explicitly has no rows_ok. That is still the right split:
it converts "cheap rows may have passed inside 228 s,
unprovable" into a checked fact, and isolates row 4.

## 2. Design: --shape variants, one generator, canonical frozen

Add `--shape {full,cheap,row4,row4staged,diag-cheap,
diag-row4staged,diag-full}`, default `full`.

- full: exactly today's emission, byte-identical (regression
  gate, section 6 step 1). Canonical path
  drafts/h2_phi_t10_bridge.lean. This remains the only
  LTS-quotable phi artifact; all other shapes are diagnostics
  whose headers say so.
- cheap: header + defs (t10 constants, unitCoeffs2, certRows,
  invMasks, certMasks, all Fp/symbol/rowOk defs) + ker stack
  (pow2..ker_trivial_rows, incl. inv_ok) + the nine
  row_ok_i for i != 4 in current cheap-first order +
  shape_ok/a0_row_ok/constants_ok. No row_ok_4, no rows_ok.
  Suggested out: drafts/h2_phi_t10_cheap.lean.
- row4: header + defs needed by rowOk/symbolMask only
  (t10index, t10Sfin, unitCoeffs2, Fp defs, symbolBit/
  symbolMask, rowOk; certRows/invMasks/ker stack omitted —
  row_ok_4's statement is a literal tuple and needs none of
  them) + row_ok_4 alone. Out: drafts/h2_phi_t10_row4.lean.
  This is the direct test of swarm78's prime suspect.
- row4staged: as row4, but row_ok_4 proved by assembly from
  staged sub-theorems (section 4), each one kernel reduction.
  Out: drafts/h2_phi_t10_row4staged.lean.
- diag-*: the corresponding shape plus one marker line after
  every decide-bearing theorem (and after inv_ok / each
  staged sub-theorem), marker text exactly
  `#eval IO.println "MARKER <theorem_name> done"`.
  Out: same basename + `_diag.lean`. Diagnostic only, never
  quoted, never committed as evidence of anything except
  where a run stopped.

Which index is "row 4" must not be hard-coded: it is the
unique argmax of h degree (deg 17; assert uniqueness, refuse
on tie — a tie means the split premise is false for that
curve). Name shapes by role, not index, so the mechanism
survives later registry rows; theorem names keep their
log-order indices (row_ok_4 at t10).

Ordering note: in full/cheap, inv_ok sits before every
row_ok_i (ker stack precedes the row block). inv_ok is a
combo decide over 10 masks — believed cheap, never yet
observed to complete. diag-cheap markers after inv_ok and
each row_ok_i settle that too; do not reorder the canonical
file for this (byte-identity gate).

## 3. Exact gen_phi_bridge.py changes

### 3.1 CLI (main(), ~line 1527)

- `parser.add_argument("--shape", choices=[...], default="full")`.
- Path guard, refuse (exit 2, out untouched) when:
  shape != full and resolved --out is the canonical
  drafts/h2_phi_t10_bridge.lean; or shape == full and --out
  basename contains `_diag` / `_cheap` / `_row4` (prevents a
  diagnostic slot silently checking canonical bytes or vice
  versa). --check works per shape exactly as now
  (regenerate, byte-compare, never write).
- EMITTED/CHECK OK lines gain `shape=<shape>`; refusal
  messages unchanged in form.
- Header text: non-full shapes get an added header paragraph
  naming the shape, stating diagnostic-only / not the phi
  finite layer / rows_ok absent where applicable, and that
  the ceiling text is inherited unchanged. Full header
  untouched (byte-identity).

### 3.2 emit_lean refactor (~lines 702-1350)

Current emit_lean builds header + one giant body f-string.
Refactor into segment builders, concatenated per shape:

- seg_defs(reg, ...): namespace open, t10 constants,
  unitCoeffs2, certRows, invMasks, certMasks, Fp defs
  (trim..irreducible), intCoeffMod, symbolBit, symbolMaskAux,
  symbolMask, rowOk. For row4/row4staged, a flag drops
  certRows/invMasks/certMasks (and t10t/t10deg/t10slackB may
  stay; harmless, keeps segment single-sourced — keep them,
  drop only what references omitted defs; nothing in seg_defs
  references certRows except certMasks).
- seg_ker(): pow2, dotF, xorF, comboF, unitMasks, inv_ok,
  L1-L6, ker_trivial, ker_trivial_rows. (full/cheap only)
- seg_rows(indices, staged=False): row_ok_i theorems for the
  given index set in cheap-first order (existing
  row_ok_order filtered), or the staged block of section 4.
- seg_tail(shape): rows_ok (full only), shape_ok,
  a0_row_ok, constants_ok (full/cheap only; row4 shapes end
  after row_ok_4), namespace close. shape_ok references
  certRows/invMasks, hence full/cheap only.
- Marker insertion: seg builders take `markers: bool`; when
  true, append the exact marker line after each
  decide-bearing theorem they emit. No other text changes.

Thread the per-row bits through: rows already carry
(p, h, bits) from load_inputs and emit_lean currently
discards bits as _bits. Staged emission needs bits of the
max-degree row; assert there (again, cheap) that
mask == sum(b << i) — load_inputs already asserts the
recomputed bits equal log bits, so this is belt-and-braces
against refactor drift.

F-string brace hazard: seg_ker contains literal braces
({α β : Type} etc. currently doubled {{ }}). Moving text
between f-strings is where this refactor breaks; the
byte-identity gate on full (section 6) is the catch, and it
must be run before any other shape is trusted.

### 3.3 check_emitted_text(text, row_count, shape)

Parametrize, do not fork:

- Forbidden words, final newline, no-decide-over-certRows.all:
  all shapes, unchanged.
- Quote/hash bans: unchanged for non-diag shapes. For diag
  shapes, first extract lines matching exactly
  `^#eval IO\.println "MARKER [a-z0-9_]+ done"$`; refuse if
  any other line starts with # or contains a quote; run all
  remaining checks on the marker-stripped text. Additionally
  assert marker names, in order, equal the decide-bearing
  theorem names in emission order (re-parsed from text), so
  a marker cannot claim a theorem that is not above it.
- Row-theorem count/order/literal checks: expected index set
  per shape — full: 0..9 cheap-first as now; cheap: all but
  argmax-degree index, cheap-first, and refuse if row_ok_4
  (argmax index) or rows_ok appears; row4: exactly the
  argmax index, refuse if inv_ok/ker_trivial/rows_ok/
  certRows appears; row4staged: section 4 checks instead of
  the single-decide row shape for that index.
- certRows/rows_ok literal-identity checks: only shapes that
  contain certRows/rows_ok (full; cheap keeps certRows
  literal check against the full log-order literal list,
  which requires literal_by_index for the omitted row too —
  parse certRows first and derive the omitted literal from
  it, or pass row_literals into the checker. Prefer passing
  expected literals in; re-parsing was for drift-catching,
  and the passed list is itself asserted against certRows
  text, so nothing is lost).
- Staged checks (row4staged/diag-row4staged): exactly the
  sub-theorem names of section 4, each single decide+kernel
  except the two assembly theorems, which must contain no
  decide except the final cheap-remainder decide in
  row_ok_4 (assert its statement is the literal rowOk tuple
  and its simp list names exactly the staged theorems);
  bit-theorem RHS values re-parsed and asserted to assemble
  to the row mask (sum b_i 2^i == mask from the tuple
  literal), so a flipped bit refuses at emit, not at slot.

### 3.4 Diag equivalence assertion

In main(), for diag shapes: also generate the non-diag twin
in memory, strip marker lines from the diag text, refuse
unless byte-identical. This is what licenses reading a diag
run's marker frontier as a statement about the real shape.
Cost: one extra emit; no file written for the twin.

## 4. Staged row_ok_4 (shape row4staged)

h4 = [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1],
p = 7, mask = 637 (from certRows literal; generator derives
all three, nothing hard-coded). Emission order cheap-first
within the row; each decide+kernel carries one reduction:

1. row4_modg : (modPoly 7 (trim (List.replicate 19 (4 % 7)
   ++ [1 % 7])) h4 == []) = true := by decide +kernel
   (statement mirrors the rowOk subterm verbatim, including
   the == [] Bool form, so simp can rewrite it)
2. row4_bit_i : symbolBit 7 h4 <scaled[i] literal> = some b_i
   for i = 0..9, b_i from rows[4] bits. Coeffs as literals,
   not unitCoeffs2[i] projections — kernel then never
   unfolds the 10x19 table per bit, and each theorem is
   self-contained. This is the expensive core: ten powMods,
   exponent (7^17-1)/2 ≈ 1.16e14, ~47 squaring levels each.
   Splitting bounds transient term size per declaration; it
   does not reduce total work. If one bit alone exceeds the
   slot, section 7 fallback applies.
3. row4_irred : irreducible 7 h4 = true := by decide +kernel
   (irredFuel 8: gcds against x^(7^k) mod h4, k ≤ 8; placed
   after bits because its cost is the least predictable —
   markers then distinguish bit-cost from irred-cost)
4. row4_mask : symbolMask 7 h4 = some 637 := by
   show symbolMaskAux 7 h4 [<ten scaled literals>] 1
     = some 637
   simp only [symbolMaskAux, row4_bit_0, ..., row4_bit_9]
   The show is defeq (symbolMask unfolds to symbolMaskAux
   over unitCoeffs2, whose literal is the same list);
   simp only with symbolMaskAux's equation lemmas walks the
   cons cells, each match reduces once its row4_bit_i
   rewrites symbolBit ... to some b_i, and the arithmetic
   b*bit+m must close by rfl-level reduction — if simp only
   leaves a Nat arithmetic residue, append `rfl` fallback is
   NOT available post-simp in one tactic block without
   testing; emit instead:
   simp only [symbolMaskAux, row4_bit_0, ..., row4_bit_9,
     Option.some.injEq] then decide +kernel on the residue
   only if residue is a closed Nat equality. UNTESTED shape
   (no Lean run in this spec's scope): first slot is its
   test, and diag markers bracket it (marker after
   row4_bit_9, marker after row4_mask) so an assembly hang
   is distinguishable from a bit hang. If simp only
   [symbolMaskAux] fails to unfold the match (equation
   lemmas for match-bearing defs can be awkward), fallback
   spelling: unfold symbolMaskAux via its equation lemmas
   explicitly or prove row4_mask by decide +kernel and
   accept that staging then only isolates irred/modg, not
   the mask — record which spelling was used in the check
   log either way.
5. row_ok_4 : rowOk (7, h4, 637) = true := by
   show (<exact rowOk conjunct chain for p=7, h=h4,
     mask=637, generator-emitted mirroring the rowOk def
     with lets substituted>) = true
   simp only [row4_modg, row4_irred, row4_mask]
   decide +kernel
   The show mirrors rows_ok's existing show-chain pattern
   (defeq by unfolding rowOk and its lets). After simp, the
   remaining conjuncts are the cheap ones (bounds, parity,
   contains, coeff bounds, powNat bound) plus true-valued
   conjuncts; decide +kernel on that residue is trivial.
   Generator asserts the emitted chain contains the modg /
   irred / mask subterms character-for-character as the
   sub-theorem LHSs, so simp cannot silently miss.

Note what staging does not do: total kernel work is the
same ten powMods + irred. It buys (a) bounded transient
memory per declaration (the monolithic shape died at
6 GiB RSS locally; per-row split may still carry that
inside row_ok_4), (b) a marker frontier naming the exact
sub-reduction that hangs, (c) nine-tenths of the bits
certified even if the tenth hangs. That is the whole point;
do not sell it as a speedup.

## 5. heavy-slot.yml streaming (swarm78 step 1, second half)

In the lean branch of "Run slot", replace

  /usr/bin/time -v lean -j1 -s65536 "$target" >>"$LOG" 2>&1
  ec=$?

with

  /usr/bin/time -v lean -j1 -s65536 "$target" 2>&1 | tee -a "$LOG"
  ec=${PIPESTATUS[0]}

(/usr/bin/time -v summary goes to stderr, hence into the
pipe and the log; PIPESTATUS[0] is time's exit, which
propagates lean's.) Same change for gp/python branches for
uniformity. Rationale: on job timeout the Upload-log step
is skipped (observed run 50845845193), so anything not
streamed to the job log is lost; tee makes markers visible
in `gh run view --log` even when the job is killed.
Dispatch discipline (main agent, agents.md checklist):
timeout_minutes explicit, ≥ 60 for any decide+kernel phi
shape, never ~5 (install alone eats ~90 s); record head +
target sha256 in the check log before dispatch.

## 6. Dispatch sequence + acceptance

Implementation order (one agent, gen file + workflow only):

1. Refactor + --shape; py_compile; regenerate full to a temp
   path and byte-compare against current
   drafts/h2_phi_t10_bridge.lean (sha256 must match the
   pre-refactor file; if it differs, stop — refactor drift,
   not a shape improvement). Then --check full.
2. Generate cheap, row4, row4staged, diag-cheap,
   diag-row4staged; --check each; confirm diag equivalence
   assertion fires on a deliberately corrupted marker
   (negative test in temp copy, not in repo files).
3. Static audit pass over emitted staged text (names,
   literals, simp lists) before any slot is spent.

Slot order (main agent only, serialized, timeout ≥ 60):

4. diag-cheap slot. Pass ⇒ inv_ok, ker stack, nine cheap
   rows, shape/a0/constants all kernel-checked; the only
   unchecked phi content is row 4 + rows_ok assembly.
   Hang ⇒ last MARKER names the theorem; that theorem gets
   the staged treatment, row 4 waits.
5. diag-row4staged slot. Pass ⇒ row 4 content checked in
   staged form; remaining gap is only that canonical full
   carries row_ok_4 as one decide (see step 6 decision).
   Hang ⇒ marker frontier distinguishes modg / bit_i /
   irred / mask-assembly / final assembly; section 7.
6. Decision point, Jason-visible: if staged passes but
   monolithic row_ok_4 (row4 shape, or full) still cannot
   finish in 60 min, options are (a) accept staged
   sub-theorems into the canonical full file (generator
   change: full emits staged block for argmax row, rows_ok
   assembly unchanged since row_ok_4 name/statement are
   preserved; byte-identity gate retired deliberately and
   recorded), or (b) keep canonical monolithic and spend a
   longer slot (timeout up to 350) on full. Recommendation:
   (a) — same statements, same axioms (decide+kernel
   throughout, no native_decide, no ofReduceBool), strictly
   bounded per-declaration kernel work; monolithic form has
   no submittability advantage. Either way the final
   acceptance is a full-shape slot pass at recorded head +
   sha256, axioms check included.
7. Record outcome (pass/hang frontier, elapsed, peak RSS
   from time -v, head, sha256) in the phi check log and
   STATUS, whichever way it goes. A second silent 143 is
   now impossible by construction: streaming + markers mean
   even a timeout names its theorem.

Interpretation guardrails: a diag pass is evidence about
the twin shape (byte-equivalence asserted), not itself
quotable; a cheap pass says nothing about row 4; a staged
pass says nothing about monolithic row_ok_4 timing. GRH /
delta_class ceiling unchanged by any of this — phi finite
layer only, as the header states.

## 7. Risks + fallbacks

- Single bit_i hangs/OOMs: kernel reduction of powModFuel
  nest is the bottleneck, not theorem granularity. Next
  lever (separate spec, do not improvise in-slot):
  certificate-style staged squaring — emit intermediate
  residue literals r_k = base^(2^k) mod h4 as theorems
  r_{k+1} = modPoly 7 (mulMod 7 r_k r_k) h4 by decide, then
  assemble the powMod result by rewriting; or change the
  emitted powMod algorithm (e.g. Horner over exponent bits
  with explicit fuel) — any algorithm change reopens the
  symbolBit correctness-by-construction argument and needs
  its own audit. native_decide remains diagnostic-only to
  separate algorithm cost from kernel cost; it is in
  FORBIDDEN_WORDS, so even a diagnostic native variant
  needs an explicit, recorded relaxation in a diag shape —
  recommend against; staged markers already localize.
- simp assembly (row4_mask / row_ok_4) fails to close:
  elaboration error, fast and located — cheap failure,
  fix spelling per section 4 fallbacks, re-emit, re-slot.
  This is the most likely first-slot failure and it is
  benign.
- #eval marker output buffering through tee: IO.println to
  a pipe may buffer; Lean's stdout is line-buffered to
  terminal, block-buffered to pipe in some builds. If
  markers arrive only at process exit, a killed run loses
  the frontier again. Mitigation if observed: marker via
  `#eval IO.eprintln ...` (stderr unbuffered; still merged
  by 2>&1 | tee). Spec the marker regex to accept either
  println/eprintln from the start, emit eprintln first —
  diagnostic stream, no downside.
- Refactor drift in seg_ker braces/literals: caught by
  step-1 byte-identity gate; do not proceed past a mismatch
  by regenerating canonical to match the refactor.
- Mutation binding: flipping any b_i, mask digit, or h4
  coefficient in emitted staged text must refuse in
  check_emitted_text (section 3.3) or fail its decide;
  flipping a scaled coeff literal changes symbolBit value
  and fails row4_bit_i decide (or mask assembly). Add these
  three flips to the static audit in step 3 as text-level
  negative tests against the checker, no Lean needed.

## 8. Friction footer

- Friction: swarm78's marker fix, taken literally, would
  have been refused by the generator's own quote/hash bans
  — the failure analysis and the generator were written
  against different mental models of the emitted file, and
  the collision would only have surfaced at emit time in
  the serialized path. Also "nine cheap rows + rows_ok-
  shape" overstated what the cheap split certifies.
- Smallest fixing rule: any proposed emitted-text feature
  must be checked against check_emitted_text's ban list in
  the same document that proposes it; diagnostics that
  violate canonical hygiene go in a diag variant with a
  byte-equivalence assertion, never by relaxing canonical
  bans. Measure: next shape proposal cites the ban list
  explicitly; no emit-time REFUSE surprises in main path.
- Guessed (untested, no Lean/generator run in scope):
  simp only [symbolMaskAux] unfolding the match, show-chain
  defeq for row_ok_4 assembly, eprintln flush behaviour
  under tee, per-bit kernel cost. Not guessed: ban list,
  row literals/mask, theorem inventory, workflow tee/
  PIPESTATUS mechanics, rows_ok dependency on all ten rows.

