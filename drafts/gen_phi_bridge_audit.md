# gen_phi_bridge.py audit vs phi_gen_prototype_exec.md

Date: 2026-12-20 (H2 swarm59 6/10). Scope: this file only.
Static audit of `drafts/gen_phi_bridge.py` (1153 lines)
against `drafts/phi_gen_prototype_exec.md` (exec §0–§9,
gaps G1–G8 from `gen_phi_bridge_design_check.md`).
Generator NOT run, no Lean/git/CAS/commit by this agent;
`drafts/h2_phi_t10_bridge.lean` does not exist at audit
time, so nothing below is a measured emit/compile/timing
result. Line numbers are gen_phi_bridge.py unless named.

## 0. Verdict

Asserts and header discipline are close to exec §3–§4 and
in places stricter. Two findings block quoting the slot
as ready, one of them likely fatal to `rows_ok` as
templated:

1. **Lean gcd divisor is not normalised to monic**
   (§2.1 below): `modFuel` cancels the leading term
   assuming a monic divisor, but `gcdFuel` feeds it
   non-monic remainders. Python side does this correctly
   (`fp_divmod` uses `inv_lc`, line 179); Lean side does
   not. Fix before the serialized Lean slot, or expect
   the deg-17 row's irreducibility check to exhaust fuel
   and return the `[]` sentinel.
2. **ker_trivial is absent and its sketched route does
   not match the emitted orientation** (§3): `inv_ok`
   states M·N = I with N by columns; applying inverse
   rows needs N·M = I / transposed row masks, which are
   neither emitted nor stated. Priced as unknown in the
   generator (lines 51–57), which exec §5/G5 allows, but
   the price is understated: it is a statement-shape +
   transpose + parity-linearity job, not only popcount.

Everything else is prototype-acceptable or a recorded
generalisation debt. Ceiling (§0 exec) is carried whole
in docstring (lines 31–49) and emitted header template
(lines 688–702); no δ=0 / GRH-removed / t10-closed claim
found. φ remains zero submittable bytes.

## 1. Refuse-to-emit asserts vs exec §3.1–§3.7

All checks run inside `load_inputs` + `check_emitted_text`
before the sole write (tmp file + `os.replace`, lines
1115–1123); refusal exits 2 with named reason and reports
out-file sha256 before/after (lines 1046–1094). `--check`
regenerates and byte-compares, never writes (1096–1113).

| Exec item | State | Notes |
|---|---|---|
| §3.1 pins, one CERT_JSON, one RESULT, fields = registry, CERT_JSON agrees | Pass, stricter | Exact dict equality for RESULT fields (381–385) incl. no repeated keys; also `field=t10`, `Pmax=2000` checked (391–401). RESULT head `t10` hard-coded (369–373), not registry-driven. |
| §3.2 export facts = registry, slack recomputed | Pass | t/degree/index/threshold/kerDimUpper/S_fin/omitted/certifyMode (412–443); slack = 7−2 recomputed and export slack cross-checked (444–453), but also hard-coded `== 5`. |
| §3.3 row shape, p sequence, h degrees | Pass, stricter | Exact ordered p sequence and h-degree list (561–570), stronger than exec's multiset. p odd/prime/≤2000/∤512/∉S_fin/∤denominators, h monic, coeffs in [0,p), 1≤deg≤18, bits 10×{0,1} (537–560). Bool excluded for p/h/bits. |
| §3.4 denominators ⊆{1,2}, 10×19, a₀=−1 | Pass with holes | Shape and a₀ exact both as Fractions and scaled (496–511). Holes in §1.1. |
| §3.5 independent recomputation | Pass | h∣g mod p, irreducibility gcd(x^(p^i)−x,h)=1 for i≤deg/2 (217–227, 577–585; deg-1 vacuous-true is correct), symbol bits recomputed twice — scaled with 2⁻¹ factor and straight from Fractions — and both must equal log bits (586–603); zero/non-±1 residue refuses (230–267); F₂-rank of masks = 10 (604–607). Log bits never trusted. |
| §3.6 inverse witness, both products, orientation | Pass in Python | N·M and M·N both asserted identity, plus entrywise parity check (619–636); orientation documented in header template (726–733). Lean emits only M·N — see §3. |
| §3.7 forbidden-token scan | Pass | Word-boundary regex over full emitted text incl. comments for sorry/admit/axiom/native_decide/macro/syntax/elab/attribute, zero double-quotes, no line-initial `#`, final newline (1004–1022). Header token-clean by construction; scan is backstop, as exec requires. |

Pre-slot decisions (exec §1): G1 packaging paragraph in
docstring (16–22) and emitted header (703–708) — recorded,
not silent. G3 finite-layer-only in docstring (23–27) and
header (710–716); no stub structure/corollary emitted.
G8 script pin dropped everywhere, recorded in docstring
(28–33); emitted header pins only log+export (679–683)
but does not state the drop — absence is the ruling, a
reader of the emitted file alone cannot tell it was
decided. Pins re-hashed at slot start (exec §1 last box)
is not evidenced anywhere yet; generator verifies pins on
every run, which subsumes it once the slot actually runs.

### 1.1 Assert holes (all unreachable under current sha pins; live if pins ever move)

- **Type laxity outside rows.** Export/CERT_JSON integer
  fields compare by `==` only: `certifyMode: false` passes
  (`False == 0`, lines 433–443). Ambient coefficient pairs
  go through `int(pair[0])` (478): bools, numeric strings,
  and floats (`int(1.9) == 1`) are silently coerced.
  Rows got explicit bool exclusion; coefficients/export
  did not. M6's export mutation is caught by sha first,
  so this only bites on a deliberate re-pin.
- **Extra data ignored.** `ambientGeneratorCoeffs` need
  only have length ≥ t; rows past [0..9] are dropped
  unread (459–461). Exec §3.4 says [0..9], so compliant,
  but an 11th generator appearing in a re-pinned export
  would be silently ignored rather than refused.
  Unknown extra export/CERT_JSON fields likewise ignored
  (sha pin covers this today).
- **Out path not guarded.** `--out` may equal `--log` or
  `--selmer`; inputs are read first, then overwritten by
  the emitted Lean (1044–1123). No `out != inputs` assert.
  Write failure leaves the predictable `.tmp` sibling
  behind (1115–1121) — out file untouched as exec
  requires, but litter/symlink-following `write_bytes`
  on a pre-planted `.tmp` is unguarded. Local-slot risk
  only.
- **CLI defaults vs exec §2.** Exec: CLI exactly curve /
  log / selmer / out / check. Generator: `--curve`
  required, the three paths default to the t10 files
  (1032–1058). Harmless at t10-only; a future curve row
  added without touching defaults would silently read
  t10 inputs and refuse on sha — fail-closed, but the
  header template hard-codes the t10 input filenames
  (678–682) regardless of the paths actually passed, so
  emitting from byte-identical copies (M6 style) produces
  a header naming files that were not the ones read.
  Content-identical, provenance-mislabelled.
- **Registry-row claim is false as written.** Docstring
  (81–87) and exec §2 promise later curves are registry
  rows only. In fact t10 shape is hard-coded throughout:
  RESULT/cert `t10` (369, 391), 10 rows / 10 bits /
  10×19 (508–514, 556), slack `== 5` (446), identity
  10×10 (659–664), `dotFuel 10` (971), inverse-of-two
  `(p+1)/2` instead of registry `scale_factor` (920),
  g's coefficient 4 with degree from registry (572,
  956–958), namespace/constants named t10. Adding a
  second registry row today would emit a t10-shaped file
  with wrong constants, possibly without refusal (e.g.
  scale factor 6 row still gets `(p+1)/2`). Either guard
  `curve == t10` as prototype-only in code, or
  parameterise before any generalisation quote. This is
  the G8 registry debt made concrete.

## 2. Lean template risks (emit_lean, lines 650–1001)

Shape compliance first: import-free, namespace
`GoormaghtighH2PhiT10`, Nat/Int list literals only, no
Fin/Vector/Mathlib; data = scaled coeffs 10×19, certRows
(p,h,mask) in log order, invMasks, plain-def constants;
all five theorems spelled `by decide +kernel`
(976–997); rowOk conjuncts match exec §5 incl. extra
p ≤ 2000 and symbol-exponent ≤ 2⁶⁴ bound (944–962);
p-prime and denominator items named generator-asserted
in header (718–724 per G6, no false "exactly Dedekind"
claim); symbol residue other than [1]/[p−1] gives `none`
and fails rowOk (915–925). Routines are structural
recursion + fuel; no well-founded recursion visible.

### 2.1 Headline defect: gcdFuel / modFuel non-monic divisor

`modFuel` (817–827) cancels the leading term by
subtracting `c • shiftPoly k h` where `c = lastOrZero a'`
— correct only if h is monic. Its callers: divisibility
and symbol/powMod use h (monic, rowOk-checked), but
`gcdFuel` (878–884) calls `modPoly p a b'` where b' is
the previous remainder, generally non-monic. Consequences:

- Degree need not drop: new leading coefficient is
  `c·(1 − lc(b'))`, nonzero when lc(b') ≠ 1, length
  unchanged, fuel `a.length + 2` exhausts, `modFuel`
  returns the trimmed input (not a fail sentinel in
  itself), `gcdFuel` swaps and cycles until its own
  fuel `h.length + 1` exhausts into the `[]` sentinel,
  `irreducible` returns false.
- For the deg-17, p=7 row this is the expected path
  unless every successive remainder happens monic:
  first gcd step already feeds `a = x^(7^i) − x mod h`
  (deg < 17, leading coefficient arbitrary) as divisor
  against h. So `rows_ok` most likely fails on that row
  — a template defect, not a data defect, and exactly
  the kind of stall exec §9(b) wants named, except it
  can be named now, before burning the serialized slot.
- Soundness nuance: it cannot easily false-pass. Each
  step replaces (a,b) by (b, a − q·b) for some q, which
  preserves the gcd ideal; if it terminated with b = []
  the monic-normalised a would be a true gcd. The
  defect is completeness/termination (fuel), i.e.
  false-negative `rows_ok`, not a wrong irreducibility
  claim. M2 (reducible h) would still fail, possibly
  via fuel rather than via a nontrivial gcd — mutation
  label would need that recorded.
- Fix is one line and `monicPoly` already exists
  (869–874): in `gcdFuel`, reduce modulo
  `monicPoly p b'`, or thread lc(b')⁻¹ into `modFuel`.
  `monicPoly` uses Fermat inverse `c^(p−2)` with fuel 16
  (exponent ≤ 1998, halving depth ~11 — adequate);
  correctness needs p prime and lc ≠ 0 mod p, both true
  for emitted rows, primality generator-asserted per G6.
  After the fix degree drops each step and fuel
  `deg h + 2` is adequate (first swap included).

Related fuel/sentinel audit: `modFuel` exhaustion
returns trimmed input — in divisibility position that
fails `== []` unless input was already []; in symbol
position the unreduced residue is re-reduced by
`powMod`'s initial `modPoly`, so not obviously
fail-open, but the template comment (812–816) claims
"fails the row checks that use it" more broadly than
proved. `powModFuel` exhaustion returns `[]`, which
symbolBit maps to `none` (fail-closed) but `irredFuel`
feeds into `gcdPoly p (subMod p [] [0,1]) h`, which
could return [1] and pass that i-step — fuel 64 vs
rowOk's exponent bound < 2⁶³ makes exhaustion
unreachable for symbol exponents (depth ≤ 63, counted
against the `e = 0` base pattern), and irred exponents
are p ≤ 19, so this is a comment-accuracy point, not a
live hole. `gcdFuel` exhaustion `[] ≠ [1]` fail-closed
as exec requires (M3 shape correct).

### 2.2 Kernel-reduction and elaboration risks (untested; first test is main's serialized check)

- **Structural-recursion unfolding under `decide
  +kernel`** is the main shape risk (design §5.1):
  trim/addMod/subMod/mulMod/modFuel/powModFuel/
  symbolMaskAux are pattern-matching definitions;
  kernel whnf through their equation/matcher machinery
  on the deg-17 row (~47 squarings of length-17 polys
  per symbol, 10 symbols, plus 8 gcd steps) is
  unmeasured. Generator offers no per-row theorem split
  option; exec §5 allows splitting only if §7 timing
  forces it, which would mean editing the generator
  mid-slot. Expected seconds per exec §7, but that
  estimate assumed the gcd works.
- **Core API surface** (both-pin risk G8, v4.34.1 vs
  v4.33.1): `List.contains` via dot notation (951),
  `.all`, `.head?`, `.map`, BEq instances for
  `List Nat` / `Option Nat` (`h == []`, `s == [1]`,
  `symbolMask p h == some mask`, 821–962), `decide`
  returning Bool inside rowOk (948–961), Int constructor
  patterns `Int.ofNat`/`Int.negSucc` (905–907), negative
  Int literals in data + `decide` equality on
  `List Int` (753–758, 990–992). All plausible core,
  none verified by this audit; a rename/instance gap
  surfaces as elaboration failure, not wrong math.
- **Termination checker**: overlapping patterns in
  addMod/subMod (`[], b` then `a, []`), trim's nested
  match on `trim (y :: ys)`, powModFuel recursing on
  fuel with `(e+1)/2` — all structurally decreasing on
  inspection (fuel or subterm), but Lean's equation
  compiler acceptance is untested. `symbolMaskAux`
  matches on the pair of symbolBit and its own recursive
  call (927–934): evaluates the whole tail even after a
  `none` — fine at 10 rows, no short-circuit.
- **rowOk gaps vs its own claims**: mask < 1024 is
  implied by equality with symbolMask output (10 bits,
  weights ≤ 512), not stated; p = 1 excluded only via
  `t10index % p == 0`; composite odd p not excluded
  (G6, header-named). `invMasks` has no shape/bound
  theorem: `shape_ok` pins certRows and unitCoeffs2
  only (983–987); inv_ok's equality to a 10×10 identity
  forces lengths but not invMask < 1024, and
  `parityAnd` reads only low 10 bits (`dotFuel 10`), so
  high bits in an inverse mask would be invisible to
  every emitted theorem. Data is generator-produced
  < 1024; the Lean file alone does not prove it.
- **Header overclaim, minor**: "Every number below
  derives from the two pinned inputs" (676–677) —
  identityMasks, fuel constants, 2⁶⁴ bound, and registry
  constants derive from template/registry (cross-checked
  against export where applicable), not from the inputs.
  RESULT line is quoted with quote-removal correctly
  labelled not-verbatim (684–686); in fact RESULT
  equality assert makes a quote character impossible, so
  the removal is moot. No bare B1/B2/C1/C2 shorthand in
  emitted text (G4 satisfied); identification and
  true-generator fields spelled in words.
- **Merge shape (G2) unpriced by construction**: generic
  helper names inside one namespace; emitted size
  unknown until run. Generator prints bytes/lines on
  emit (1124–1127) but not routine-vs-data split; exec
  §7/G2 size record will need that split measured by
  hand or by a generator tweak.

## 3. ker_trivial gap

State: not emitted, by recorded decision (docstring
51–57, header 726–733). Exec §5 box requires the
parity/popcount route sketched before the slot **or**
explicitly priced as unknown; generator takes the priced
branch, so the slot may run — but exec §9 acceptance
never mentions ker_trivial, so "prototype landed" under
§9 would still leave rank/kernel-triviality unproved in
Lean. That ambiguity should be resolved in the slot
report, not discovered at generalisation.

Why the price is higher than "popcount lemma":

- **Orientation mismatch.** Emitted `invMasks[c]` is
  column c of N = M⁻¹; `inv_ok` is M·N = I entrywise by
  parity-of-AND (973–981). Kernel triviality — ∀ v,
  (∀ row r, parityAnd (certMask r) v = 0) → v = 0 —
  applies inverse **rows**: bit i of v equals
  Σ_c N[i][c]·(row c · v), needing N·M = I and row masks
  `invRowMask i = Σ_c N[i][c]·2^c`, i.e. the transpose
  of the emitted columns. Python asserts both products
  (619–622); Lean is given only one, and transposing a
  list-of-masks equality / extracting N·M from M·N is
  itself proof work (finite square matrices: one-sided
  inverse implies two-sided is not free in import-free
  Lean). Header phrase "applying inverse rows" (731-732)
  therefore names data the file does not contain.
- **Statement shape unwritten.** v as Nat < 1024, as
  List Bool length 10, or as bit predicate — each gives
  a different lemma stack, and the future labelled layer
  (exec §6) will consume whichever is chosen. No shape
  is recorded in generator or header beyond the phrase
  "kernel triviality". Also missing bounds (§2.2) mean
  the statement must either carry v < 1024 or conclude
  only low-10-bits zero.
- **Lemma stack, concretely** (sketch exec §5/G5 asked
  for, supplied here so the price is visible):
  (a) parity linearity in first argument,
  `parityAnd (a ^^^ b) v = (parityAnd a v + parityAnd b v) % 2`,
  by induction on dotFuel fuel generalising a, b, v —
  needs xor bit lemmas (`(a^^^b)%2`, `(a^^^b)/2`) in core
  Nat API, the thin spot G5 flagged;
  (b) xor-selection: define fold selecting certMasks by
  bits of invRowMask i, prove by `decide +kernel` the
  concrete equality selected-xor = [1,2,4,…,512] —
  requires invRowMasks emitted or a transpose def;
  (c) bit extraction `parityAnd (2^i) v = (v / 2^i) % 2`
  for i < 10, and v < 1024 with all 10 bits zero → v = 0
  by fuel induction. No 1024-case decide anywhere.
  Estimated a few hundred lines of import-free proof —
  real proof-work cost, plausibly larger than the whole
  finite-layer routine, and it gates any Lean-side rank
  quote even after rows_ok/inv_ok pass.

Until then: inv_ok proves a concrete matrix identity;
"rank 10 / kernel trivial in Lean" is not quotable from
the emitted file, and δ-side quotability additionally
waits on the §6 labelled fields regardless.

## 4. What is not verified (exec §7–§9, all pending)

No emit, no `--check` byte-identity, no M1–M6 mutation,
no Lean EXIT/timing/RSS, no axiom gate, no both-pin
check, no size split has been run — by scope here, and
the emitted file's absence confirms the slot has not
landed. Recommended order for the slot: fix §2.1 gcd
normalisation first (one line, re-audit diff), decide
ker_trivial statement shape + invRowMasks emission
before or explicitly after the prototype (record which),
then generator emit → check mode → M6 → serialized Lean
per exec §7 with pre-registered cap → M1–M5 → docs fold.
Nothing committed/pushed/submitted; this audit changes
no estimate.

## Friction footer

- Trouble: the generator faithfully implements the exec
  checklist's asserts and header discipline, so its two
  real defects hide where the checklist was vaguest —
  Lean routine internals (gcd divisor normalisation,
  specified in Python's fp_divmod but never in the Lean
  shape) and the priced-as-unknown ker_trivial, whose
  inverse-row route does not match the column-oriented
  witness actually emitted. A slot run without this
  audit would burn the serialized Lean check on a
  fuel-exhaustion rows_ok failure and read it as a
  decide-shape defect.
- Rule: transcription generators get a static audit
  against their exec checklist before the serialized
  slot, checking (i) every Python-side arithmetic
  normalisation has a Lean-side twin, (ii) every
  "priced unknown" proof step's data/orientation is
  present in the emitted file or named missing, and
  (iii) registry-row claims against hard-coded literals.
- Expected effect: prototype slot runs once on a
  template that can pass; failures that remain are
  timing/shape measurements, not rediscovered spec gaps.
- Guessed: deg-17 gcd remainders are non-monic (not
  computed here — no CAS/generator run by scope); if
  they happen monic at every step, §2.1 degrades from
  likely rows_ok failure to latent fragility, fix still
  owed. Kernel-reduction timing and core-API acceptance
  are judgement, untested. Not guessed: assert mapping,
  orientation of invMasks/inv_ok, hard-coded literals —
  read directly from source.
