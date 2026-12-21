# φ Lean OOM redesign — split `rows_ok`, deg-17 alternatives

Date: 2026-12-20 (swarm63 3/10). Design only: no Lean, CAS, git, or
generator run in this scope. Nothing here changes any mathematical
claim, ceiling, or GRH label; φ still contributes zero submittable
bytes until its acceptance gate passes.

## 0. Evidence and what it does not show

- `drafts/check_20261220_phi_t10_bridge.log`: `wall_s 73.04`,
  `peak_rss_kb 6014260` (≈5.7 GiB), `EXIT:-9` (SIGKILL/OOM),
  `avail_kb 349824` at start, gate `reqFree=300Mi memGate=PASS`.
  File: `drafts/h2_phi_t10_bridge.lean` (600 lines, sha256 in log),
  emitted by `drafts/gen_phi_bridge.py:emit_lean`.
- The log does **not** localise the kill to a theorem. Brief premise
  is the `decide +kernel` layer; the only heavy candidate is
  `rows_ok` (line 575), but `inv_ok` (368), the `omega`/`simp` lemma
  stack, `shape_ok`/`a0_row_ok`/`constants_ok` (578–598) are not
  excluded by the log alone. First redesign goal is therefore
  localisation, not just speed.
- The 300 MiB free gate was meaningless against a 5.7 GiB peak: it
  passed with 350 MiB available on a saturated box. Do not "fix"
  this by raising the gate or by appealing to LTS CI (~7 GB): a
  6.0 GB RSS peak is already at the CI ceiling with no margin, and
  the work estimate (`phi_transcription_prototype_design.md` §5:
  ~10⁴ small-Nat ops, "expected: seconds") says the blow-up is a
  reduction-shape defect, not intrinsic size. Target after redesign:
  whole file peak RSS < 2 GiB and wall < 120 s locally, measured,
  before any C19 extrapolation.

## 1. Where the work actually is

`certRows` (10 rows, log order): nine rows have deg h ≤ 3,
p ≤ 19 — negligible. One row dominates:

- Row index 4 (5th): p = 7, h length 18, **deg h = 17**, mask 637.
  - `irreducible`: `irredFuel 8` — 8 Frobenius steps
    `cur := powMod p cur p h`, each with a `gcdPoly` (Euclidean
    chain of `modPoly`/`monicPoly`) against h.
  - `symbolMask`: 10 unit rows, each `symbolBit` =
    `powMod p r ((7^17 − 1)/2) h`, exponent 116315256993603
    (≈2⁴⁶·⁷), so ~47 squarings/multiplications of deg-<17 polys
    per symbol, 10 symbols.
  - `modPoly p g h == []` for the deg-19 g: one reduction, cheap
    by comparison.

Suspected blow-up mechanisms (kernel reduction, no graph sharing —
a subterm occurring twice is in general re-evaluated twice;
`let`-bound values are substituted, not thunk-updated):

1. **`powModFuel` base doubling.** Recursion passes
   `modPoly p (mulMod p base base) h` as the next `base`, where
   `base` is itself the previous such expression. The expression
   tree doubles per squaring level (~47 levels for the symbol
   exponent) unless each level is forced to a literal normal form
   before reuse. `mulMod p base base` and `mulMod p half base`
   each duplicate their argument. This alone can turn 10⁴ ops
   into unbounded re-evaluation. Same shape in `powModNatFuel`
   (harmless: p ≤ 19) and compounded in `irredFuel`, where `cur`
   nests 8 deep through `powMod`.
2. **`modFuel` let-reuse.** `a'` is used for `a'.length`,
   `lastOrZero a'`, and inside `subMod p a' …`; each use
   re-forces `trim (a.map …)` over the previous step's expression.
   ~17 reduction steps × branching factor > 1.
3. **`trim`-in-`addMod`/`subMod`.** Every cons cell wraps a
   `trim` that re-traverses the tail; `mulMod` nests `addMod`
   per coefficient. O(n³)-ish traversals at n ≈ 34 — small
   constants, but multiplied by (1) and (2) at every node.
4. `symbolMaskAux` evaluates `symbolBit` and the recursive call
   under one `match` — linear, not a suspect. `powNat p 16` and
   Nat arithmetic generally are kernel-accelerated (GMP literals);
   the exponent's *value* is not the problem, its use as a
   recursion driver over duplicated poly expressions is.

These are hypotheses ranked by shape, to be confirmed by the
bisection protocol in §5 — not asserted as measured.

## 2. Step 1 (do first, regardless): split `rows_ok` per row

Necessary for localisation and incremental progress; **not
sufficient alone** — peak RSS becomes max-over-rows, and row 4
alone presumably still OOMs. But nine rows + `inv_ok` + shape pins
become checkable today, and row 4 becomes an isolated target.

Emitted shape:

```lean
def certRow0 : Nat × List Nat × Nat := (5, [3, 3, 1], 620)
-- … certRow1 … certRow9, same tuples, log order …
def certRows : List (Nat × List Nat × Nat) :=
  [certRow0, certRow1, …, certRow9]

theorem row_ok_0 : rowOk certRow0 = true := by decide +kernel
-- … row_ok_1 … row_ok_9 (row_ok_4 last, see ordering below) …

theorem rows_ok : certRows.all rowOk = true := by
  simp only [certRows, List.all_cons, List.all_nil,
    row_ok_0, row_ok_1, …, row_ok_9, Bool.and_true]
```

Rules:

- Assembly of `rows_ok` must **never** be `decide +kernel` again
  (that re-runs row 4 inside one decide and re-creates the OOM).
  `simp only`/`rw` over the per-row theorems only. If
  `List.all_cons` is not the right core name at the pin, fall back
  to `show (rowOk certRow0 && … && true) = true` (definitional
  unfolding of `List.all` on a literal list) then
  `rw [row_ok_0, …]`; verify the exact form in the serialized
  slot, do not guess-and-commit. No `List.get ⟨i, by decide⟩`
  indexing and no re-emitted literal tuples in theorem statements
  (drift risk); named `certRow<i>` defs are the single source.
- Ordering in file: `shape_ok`, `constants_ok`, `a0_row_ok`,
  `inv_ok`, `row_ok_0..3`, `row_ok_5..9`, then row-4 material,
  then `rows_ok`. Cheap theorems land first; a kill in row 4
  still leaves a log that proves everything else. (This reorders
  current lines 368/575–598; `ker_trivial` depends only on
  `inv_ok`, unaffected.)
- Same treatment available for `unitCoeffs2` if per-symbol split
  (§3B) is taken: `unitRow0..9` defs, `unitCoeffs2 := [unitRow0,
  …]`, `a0_row_ok` restated against `unitRow0`.

## 3. Step 2: deg-17 row alternatives, ranked

### 3A. Trace/certificate reflection (recommended if 3C fails)

Emit the intermediate values as literals; the checker only
verifies one step at a time between literals, so no computed
expression is ever duplicated or nested. This is reflection by
data + Bool checker defs — the only kind available under LTS
(no `macro`/`syntax`/`elab`, §4).

- **Symbols:** for each unit row i, emit the squaring chain
  `b0 = r_i, b_{k+1} = b_k² mod h` (k < 47) and accumulator chain
  for the exponent bits, as `List (List Nat)` literals; checker
  `checkPowChain p h chain = true` walks adjacent pairs verifying
  `modPoly p (mulMod p b b) h == b'`, similarly accumulator steps
  `acc' == modPoly p (mulMod p acc b) h` or `acc' == acc` per bit.
  Final `acc == [1]` or `[p−1]` gives the bit. Each step is one
  deg-17 `mulMod`+`modPoly` between literals — the §1(1) doubling
  is structurally impossible. Cost: ~47×2 lists × 18 coeffs × 10
  symbols ≈ 17k small numbers, roughly 40–70 KB emitted. Acceptable
  in a single LTS file; generator already asserts these values in
  Python (`fp_powmod`), so emission is transcription, not new CAS.
  Split as 10 theorems `row4_symbol_0..9` (or one per symbol with
  its chain as a named def) so peak is one chain.
- **Irreducibility:** emit Frobenius iterates `cur_1..cur_8` as
  literals (check `cur_{i+1} == powMod p cur_i p h` — exponent 7,
  depth-3 squaring, shallow) and replace `gcdPoly … == [1]` by a
  Bézout witness per i: emit `u_i, v_i` with checker verifying
  `addMod p (mulMod p u_i (subMod p cur_i [0,1])) (mulMod p v_i h)
  == [1]`. One mul-add equality per i; the Euclidean `gcdFuel`
  chain (mechanism §1(2), fuel sentinel, monic normalisation)
  leaves the deg-17 path entirely. Generator computes `u_i, v_i`
  in Python extended gcd and asserts the identity before emission.
  Note: this changes what `rowOk` *means* if folded into it —
  prefer keeping `rowOk` definition untouched and proving
  `row_ok_4` from component theorems (§3B), with the Bézout/chain
  checkers as separate defs whose connection to `irreducible`/
  `symbolMask` is either (i) a short proved lemma, or (ii)
  explicitly carried in the labelled layer. Option (ii) widens
  the labelled bridge; (i) is preferred and must be priced before
  choosing. Do not silently redefine `rowOk` to the certificate
  checker — that moves unaudited semantics into the finite layer.
- **Divisibility** `modPoly p g h == []`: keep as-is (one
  reduction), or emit quotient q and check
  `mulMod p q h == g mod p` — trivial either way.

### 3B. Split row 4 into components (do with 3A or 3C)

Factor `rowOk` into named Bool defs with identical semantics:

```lean
def rowShapeOk (row) : Bool := …bounds, monic, coeffs < p…
def rowDividesOk (row) : Bool := modPoly … == []
def rowIrredOk (row) : Bool := irreducible p h
def rowSymbolOk (row) : Bool := symbolMask p h == some mask
def rowOk (row) : Bool :=
  rowShapeOk row && rowDividesOk row
    && rowIrredOk row && rowSymbolOk row
```

Then `row4_shape`, `row4_divides`, `row4_irred`, `row4_symbol`
(each `decide +kernel`, or 3A checkers), and `row_ok_4` assembled
by `simp only [rowOk, row4_shape, row4_divides, row4_irred,
row4_symbol, Bool.and_true]` — again never by decide. Further
split `row4_symbol` per unit row (`symbolBit p h unitRow<i> =
some bit_i`, 10 theorems; mask assembly by `simp only
[symbolMask, symbolMaskAux, …]` or a proved fold lemma — price
the assembly proof, it is the fiddly part) and `row4_irred` per
Frobenius index only via 3A literals (standalone per-i
`powMod p [0,1] (p^i) h` reintroduces depth-22 squaring chains).
Component split alone, without 3A/3C, only bisects the OOM; a
single `symbolBit` decide may still blow up by §1(1).

### 3C. Fix the algorithms' sharing shape (try first — cheapest)

Keep statements and `rowOk` semantics byte-identical; change only
checker internals so kernel reduction is linear:

- `powMod`: LSB-first tail recursion with accumulator,
  `powModAux fuel p base e acc h`, squaring `base` each step.
  **Caveat:** tail recursion alone does not force `base` to a
  literal; the squared expression still nests. Must pair with a
  forcing normaliser that the kernel actually evaluates eagerly
  in this position — e.g. match on the full list structure via a
  `forcePoly` that rebuilds the list cell-by-cell and is applied
  before the value is duplicated. Whether kernel whnf evaluates
  `forcePoly x` to normal form before substituting it twice is
  an empirical question for the serialized slot (test on one
  symbol, §5); do not assume.
- `modFuel`: compute `a'` once and pass length/leading coeff as
  separate already-evaluated arguments, or restructure to
  coefficient-list recursion that pattern-matches the leading
  coefficient instead of `length`/`lastOrZero` traversals of a
  let-bound expression.
- `addMod`/`subMod`: drop per-cell `trim`; trim once at the end
  (callers already tolerate leading zeros? audit each caller —
  `modFuel` length test and `== []`/`== [1]` comparisons depend
  on trimmed form, so trim-at-boundary must be proved/asserted
  per call site, in Python first).
- `mulMod`: accumulate via `addMod` as now but with trim-at-end.

If one-symbol test (§5) passes with peak ≪ 1 GiB, 3C + §2 + §3B
is the whole fix and 3A's 50 KB of trace data is unnecessary.
If it still blows up, kernel sharing is the wall and 3A is the
route — do not iterate blind algorithm tweaks against OOM kills.

### 3D. `decide` vs `decide +kernel` vs `rfl`

- Current: `decide +kernel` — elaborator skips evaluation, kernel
  checks `Decidable.decide … = true` by defeq. Already the
  cheapest decide variant.
- Plain `decide`: elaborator whnf (with its caches/sharing)
  **then** kernel re-checks the proof term — strictly more work,
  peak at least as high. Not a fix; useful only as a diagnostic
  (if elaborator succeeds and kernel dies, that itself confirms
  the sharing hypothesis).
- `by rfl` for `rowOk certRow4 = true`: kernel defeq only, same
  reduction as `decide +kernel` minus Decidable-instance
  unfolding. Marginal; try in bisection, keep whichever is
  measured cheaper. Statement form unchanged either way.
- `native_decide`: **forbidden** (§4). Also `Decidable` instance
  tricks, `unsafe`, `@[implemented_by]`: forbidden/axiom-tainting,
  same bucket.

### 3E. Packed-Nat polynomial encoding (not recommended)

Encode a poly as one Nat in base B (B > max convolution
coefficient, e.g. B = 1024 > 18·36 = 648): `mulMod` becomes
kernel-accelerated `Nat.mul` returning a literal, killing §1(1)
and (3). But reduction mod h is not `Nat.mod`: coefficient
extraction (`/ B^k % B`, accelerated) plus coeffwise subtraction
needs borrow-avoidance biasing since `c·h_j` can exceed B, and
every checker (`irreducible`, `symbolBit`, Bézout) must be
re-expressed and re-audited in packed arithmetic, widening the
labelled-layer bridge from "list poly ops" to "packed encoding
correctness". Nat-binary tricks already present (binary exponent,
GMP Nat literals, masks as Nat) are sufficient; the bottleneck
is expression duplication, not Nat representation. Revisit only
if 3A+3C both fail, e.g. at C19 scale (deg 37) — and then as a
separately audited checker, not a silent swap.

### 3F. Proof-term / lemma-based discharge (long-term)

Prove generic lemmas (powMod correctness, gcd=1 from Bézout,
Frobenius criterion) once and discharge row 4 by applying them to
emitted witnesses — i.e. 3A with proved connection lemmas (option
(i) there). This is the LTS-cleanest end state and the only route
that scales to C19 without trace-size growth, but it is a
multi-hundred-line proof development, not an OOM patch. Sequence
it after the prototype gate, not before.

## 4. LTS constraints (binding on every option above)

Per `agents.md` LTS section / `drafts/lts_lint_audit.md`:

- Single self-contained file, no external imports (current φ file
  is import-free; keep it so), minimal imports rule.
- Forbidden tokens, **including in comments** (naive lint):
  `sorry`, `admit`, `axiom`, `native_decide`, `macro`, `syntax`,
  `elab`, `attribute`, line-initial `#`, any double-quote
  character. Hence: no custom reflection tactic, no
  `native_decide` shortcut, generator header/comments must stay
  token-clean (current template already is; new theorem names /
  comments must be checked by `check_emitted_text`).
- Standard axioms only (propext, Classical.choice, Quot.sound),
  verified from a separate scratch check, never `#print axioms`
  in the submission file. `decide +kernel`/`rfl` add none;
  `native_decide` would add `Lean.ofReduceBool` — the concrete
  reason it is banned, not just lint.
- CI budget 30 min wall / ~7 GB RAM per file; local target in §0
  is stricter on purpose. Max 3 reductions per problem — φ file
  layout must not assume it can be split across submissions.
- Lean pin drift: repo v4.34.1 vs LTS v4.33.1. Any core lemma name
  relied on in assembly (`List.all_cons`, `Bool.and_true`, …)
  must be checked at both pins or avoided via the `show … from
  rfl` fallback; the current file's own-lemma-stack discipline
  (L1–L6) exists for this reason — extend it, don't regress it.
- Nothing committed/pushed/submitted without Jason approval.

## 5. Bisection protocol (main, serialized, one at a time)

Scratch copies under `/tmp`, exact lean path + MemAvailable +
peak RSS + wall in each log, pre-registered cap per run, swarm
quiesced (RAM rule). Order cheapest-first; stop at first OOM and
record which theorem — that record is the deliverable of the slot:

1. File with `rows_ok` replaced by §2 split, row 4 theorems
   omitted (assembly omitted too): expect EXIT:0 seconds. Proves
   lemma stack + `inv_ok` + 9 rows innocent.
2. Add `row4_shape`, `row4_divides` only.
3. Add one symbol: `symbolBit 7 h4 unitRow0 = some b0` standalone.
   This is the §1(1) test. Then `row4_irred` standalone.
4. If (3) OOMs: apply 3C to `powMod` in scratch, rerun (3) only.
   If still OOM: stop tweaking, go 3A.
5. Full file, then mutation re-run (M1 mask flip → exactly the
   affected `row_ok_i` fails; M2 reducible deg-17 h → `row4_irred`
   fails; M3 gcd fuel=1 → only if `gcdFuel` still on path, else
   replace M3 with Bézout-witness flip; M5 unit coeff → affected
   `row4_symbol_i`/`row_ok_i` fails). Per-row failure localisation
   is a strict improvement over whole-`rows_ok` failure; update
   mutation card bindings accordingly.

Memory gate for these slots: require MemAvailable ≥ 2 GiB at
launch (not 300 MiB) until peak is measured < 1 GiB; a kill under
a saturated box wastes the slot and proves nothing.

## 6. Exact generator changes (`drafts/gen_phi_bridge.py`)

Sole writer remains the generator; no hand edits to emitted Lean.

1. `emit_lean` (line 702): build `cert_row_defs` and
   `row_theorems` strings in Python from the existing `rows`
   list (log order preserved, never sorted) and interpolate into
   the template; replace the `certRows` literal block (template
   ~810) with `certRow<i>` defs + `certRows := [certRow0, …]`,
   and the `rows_ok` block (template 1276–1278) with per-row
   theorems + `simp only` assembly (§2). Beware f-string brace
   escaping in the big template — generated blocks are plain
   strings joined in Python, inserted as single `{...}` holes.
2. Theorem ordering per §2 (cheap first, row 4 last, `rows_ok`
   after all `row_ok_i`); move `shape_ok`/`constants_ok`/
   `a0_row_ok` before row theorems in template.
3. If §3B: factor `rowOk` template (1004–1025) into the four
   component defs; semantics identical, Python-side assert each
   component true per row before emission (mirror in
   `fp_*` helpers: shape/divides/irred/symbol separately).
4. If §3A: Python computes chains/Bézout witnesses with existing
   `fp_powmod`/`fp_gcd` (add extended-gcd helper), asserts every
   emitted step identity in Python before emission, emits chains
   as named defs + checker defs + per-symbol/per-i theorems.
   Refuse (existing `refuse_assert` style) on any step mismatch.
5. If §3C: template-only changes to `powModFuel`/`modFuel`/
   `addMod`/`subMod`/`mulMod` defs; Python mirror functions
   updated in lockstep and cross-asserted on all rows (the
   monicPoly fix precedent: template and mirror must not drift).
6. New generator asserts: exactly `len(rows)` `row_ok_<i>`
   theorems; `rows_ok` assembly mentions every `row_ok_<i>`;
   no `decide` on `certRows.all` anywhere in emitted text;
   emitted-text forbidden-token scan (`check_emitted_text`,
   1306) unchanged and still passing, comments included.
7. Header: add one paragraph recording the split (per-row
   theorems, assembly by rewriting, deg-17 row isolated) —
   token-clean, no double quotes. Ceiling/packaging paragraphs
   unchanged.
8. `--check` byte-identical re-emission still required; mutation
   card (`phi_m1_m6_mutation_card.md`) bindings updated per §5(5)
   before the acceptance slot, not after.

## 7. Recommendation

§2 + §3B immediately (generator change, no semantics change),
bisection §5 in the next serialized slot, 3C attempted only
against the isolated one-symbol test, 3A if 3C fails, 3F as the
post-prototype hardening. Do not raise caps/gates, do not use
`native_decide`, do not extrapolate t10 timings to C19.

## Friction footer

- Trouble: brief said "Phi decide+kernel OOM 73s" but the log
  does not localise the kill to a theorem, and the design doc's
  "expected: seconds" estimate (§5) had no per-theorem timing
  gate to catch which decide exploded; had to reconstruct row
  data and reduction shapes from the emitted file + generator.
- Guess: §1 mechanisms (powModFuel base doubling, modFuel
  let-reuse) are shape-based hypotheses, unmeasured — no Lean run
  permitted in this scope to confirm.
- One rule: every emitted `decide +kernel` over a list/structure
  ships split per element with cheap-first ordering and a
  per-theorem peak-RSS log line in its first serialized check;
  a whole-structure decide is a defect at review time, not a
  timing surprise at check time. Measure: OOM kills with
  unlocalised theorem = 0 after adoption.
