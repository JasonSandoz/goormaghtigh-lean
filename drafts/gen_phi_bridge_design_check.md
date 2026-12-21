# φ transcription prototype design — LTS-constraint check

Date: 2026-12-20 (H2 swarm56 8/10). Scope: this file only.
Review only — no Lean, git, CAS, or commit by this agent;
nothing run, nothing submitted. Subject:
`drafts/phi_transcription_prototype_design.md` (swarm55 10/10,
t10 prototype). Constraint source:
`drafts/lts_packaging_v4.md` §0/§2/§4 (standing LTS rules),
checked against pins re-hashed at writing: φ log
`6f83fec2…547918c`, t10 export `339fa5af…cdaf`, φ script
`ce08edd1…7478b` — all three match the design §0 pins, so
no pin-drift finding. (Bridge sha has since moved to
`f9bfe6b5…0d38`, C7 gate fold; the design does not pin the
bridge, correctly.)

## 0. Verdict

The design is LTS-shaped in intent and gets the load-bearing
decisions right: sole-writer generator with sha pins and
refuse-to-emit, independent Python recomputation, Lean
re-verification (h ∣ g, irreducibility, symbols, rank via
inverse witness), import-free structural recursion, labelled
fields for identification/Dedekind/Legendre/δ-bound, ceiling
in the corollary name, mutations pre-registered with binding
labels, pass-or-logged-defect exit. It does **not** yet
satisfy the LTS constraints as written: eight gaps below,
three of them blocking for generalisation past the t10
prototype (G1 coefficient-provenance decision, G2 leaf-merge
shape, G3 labelled-field types), the rest fixable in the
generator/header/acceptance text before the prototype slot
runs. None requires re-designing the finite layer.

Standing constraints used (lts_packaging_v4 §0): single
self-contained file per PR, no external repo imports;
forbidden sorry/admit/axiom/native_decide/macro/syntax/elab/
attribute, line-initial `#`, and any double-quote character,
zero textually incl. comments; CI 30 min / ~7 GB per file;
max 3 reductions, R3 last slot keep H1–H4; theory field
either proved in-file or carried explicitly in the leaf
statement; bare "B1/B2/C1/C2" banned in LTS-facing text
(v3 canonical naming, carried by v4); per-curve files inside
~1,300-line / ~130 KB soft ceiling (v4 §4.3).

## 1. Gaps

### G1 (blocking, decision owed): unit coefficients in-file vs B1-absence rule

v4 §2.3: `ambientGeneratorCoeffs` **stay out** of LTS files
while B1 is absent; either B1/B2a injection lands, or the φ
leaf carries coefficient identification as an explicit
labelled field, or the certificate is stated against
abstract generators. The design §2 emits `unitCoeffs2`
(the coefficients themselves) plus a labelled
`unit_identification` field — that is v4's middle option,
but the design never names it as a decision taken against
§2.3, and §2's provenance warning understates it: once the
numbers are in the file, every downstream copy inherits
them, and the labelled field is the only thing separating
"transcribed data" from "identified true units". Fix before
the slot: one paragraph in the design (and the emitted
header) recording which §2.3 option is taken, that the
coefficients enter as unidentified data, and that no
corollary may be quoted without the identification field
discharged or carried. Without that, the prototype
silently settles a packaging decision v4 left open.

### G2 (blocking, generalisation): no leaf-merge shape

The prototype emits a standalone import-free file
(`h2_phi_t10_bridge.lean`, namespace `GoormaghtighH2PhiT10`,
generic helper names `trim`/`addMod`/`mulMod`/`modPoly`/
`powMod`/`rowOk`). LTS is one self-contained file per PR:
eleven curves × (routine + data) either share one routine
copy or duplicate it eleven times under eleven namespaces.
The design prices neither: no line/KB estimate for the
routine or the data against the ~1,300-line / ~130 KB
per-curve soft ceiling, no statement whether the routine is
emitted once per leaf or once per curve, and no name-collision
plan for merging with the cond2 bridge helpers in the same
leaf. t10 data is small (10×19 coeffs, 10 rows); the routine
is the fixed cost and it is unmeasured in the design.
Fix: prototype acceptance (§7) gains "record emitted
lines/bytes, routine vs data split" so the merge decision
is priced from the prototype, exactly as decide timing is.
Do not generalise to a registry until that number exists —
the design's own C19-timing gate (§5.3) needs the size twin.

### G3 (blocking, statement shape): labelled fields have no types

§4's `PhiT10Inputs` fields are angle-bracket prose, and the
corollary concludes `δ_unit^hi t10 = 0 ∧ δ_class t10 open
∧ B = 5` in a δ vocabulary that does not exist yet —
"δ_class open" is not a proposition, and a structure field
whose type is later chosen as `True`-shaped would make the
corollary vacuous while looking proved (the exact failure
v4 §0 warns against for theory fields). The design flags
the vocabulary debt but sets no guard. Fix: acceptance
requires each field type to be written out before the
corollary is stated, field types reviewed against the
vacuity trap (never `Prop`-valued placeholders, never
mod-only congruences — t8 promotion precedent), and until
then the emitted file carries the finite layer only, with
the structure absent rather than stubbed. A stub structure
in a checked file is quotable; an absent one is not.

### G4: forbidden-token scan is under-specified both ways

Design §1 asserts absence of
sorry/admit/axiom/native_decide/macro/syntax/elab/attribute/
#-command tokens plus `chr(34)`. Against the LTS rule
(zero textually incl. comments; line-initial `#`):

- The ceiling header the design mandates (§0/§4: δ_class
  open, B, route, B1/B2a provisional) must itself avoid the
  banned words — a header sentence containing the word
  "axiom" (e.g. describing the axiom gate) trips the
  zero-textual rule. The design does not constrain header
  prose; the generator assert would catch it only as an
  unexplained refusal. Specify: header template is
  token-clean by construction, assert is the backstop.
- Bare "B1/B2a" in the header violates v4's canonical
  naming ban (bare B1/B2/C1/C2 banned in LTS-facing text;
  spell what the field is). The design uses B1/B2a
  throughout §0/§4. Emitted header/corollary must spell
  the fields; design-internal shorthand is fine.
- "#-command tokens" anywhere is stricter than the
  line-initial-`#` rule — safe, but the axiom-gate scratch
  (`#print axioms`) must then live in a separate scratch
  file never submitted (v4 §4.5); §7.2 does not say so.
  Add it, or a later agent appends the scratch to the
  emitted file and breaks the token rule.
- "RESULT quoted verbatim … with quotes stripped" (§1) is
  not verbatim. Say "RESULT fields quoted, quote characters
  removed" so nobody later restores verbatim-ness by
  re-adding a double-quote.
- Substring vs token matching unspecified: substring scan
  false-positives on innocent identifiers containing e.g.
  "elab"; token scan can miss `sorry` inside a comment
  word-boundary variant. Pin the matching rule in the
  generator spec (word-boundary regex over full text incl.
  comments is the LTS-faithful choice).

### G5: decide spelling and the human-proof step

§3.4 says "decide +kernel"; §3.3/§3.4 then write plain
"decide" for `rows_ok`/`inv_ok`, and §7.2's axiom gate
(none/propext only, no ofReduceBool) is the only thing
that would catch a plain-`decide` slip. Pin the exact
spelling `by decide +kernel` for every finite theorem in
the design text; do not rely on the axiom gate as the
spelling check. Separately, `ker_trivial` is "a short
human proof" over mask parity/popcount in import-free
Lean: bitwise-AND/popcount lemmas without Mathlib are
the one place this design could turn into real proof
work (Nat bitwise API in core is thin), and no lemma
shape is sketched. Either sketch the parity-lemma route
(induction on bits with fuel, matching §3's shape) or
price it as an unknown in §5's risk list — currently §5
prices only decide timing, so a ker_trivial stall would
read as a shape defect it is not.

### G6: rowOk does not check everything Dedekind needs

Lean-side `rowOk` (§3.2) checks p odd, p ∤ 512, p ∉ S_fin,
monic, coeffs < p, h ∣ g, irreducible, symbol mask. It
does **not** check: p prime (generator-only, §1.3);
p dividing no coefficient denominator (generator/registry
only — at t10 dens ⊆ {1,2} and p odd covers it, but the
design generalises by registry row and t15 dens {1,2,3,6}
breaks the p-odd shortcut); the 2⁻¹ scaling's validity
beyond p odd. Each unchecked hypothesis must land either
in `rowOk` or explicitly in the `dedekind_rows` labelled
field type (G3) — currently §4's field prose says
"excluded-prime conditions in rowOk are exactly Dedekind's
hypotheses", which is false as written (primality and
denominators are missing). Fix the sentence or the check;
the false "exactly" is the kind of claim that survives
copying into a leaf header.

Also §3.2's irreducibility test is stated as "x^(p^i) gcd
test": the correct test is gcd(x^(p^i) − x, h) = 1 for
1 ≤ i ≤ deg(h)/2. The design mirrors the φ script's
`fp_is_irreducible`, so the implementation will presumably
be right, but the spec text must say `x^(p^i) − x` — a
generator author implementing from the design alone could
emit the wrong check and M2 (reducible h) might still
pass it.

### G7: CI budget is a local cap, not a CI argument

§5's 600 s prototype cap and ≥300 Mi MemAvailable floor
are local-slot discipline; LTS CI is 30 min / ~7 GB **per
file**, and the φ layer will share a leaf with cond2
tables and Coleman material. The design records wall time
but no peak memory, and the C19 ~120 s split threshold is
per-curve decide with no aggregate budget across eleven
curves in one file. Fix: acceptance records peak RSS of
the serialized check alongside wall time, and the
generalisation decision (G2) budgets Σ decide over curves
in the leaf against 30 min with the cond2 34 s datum as
the co-tenant, not against 600 s.

### G8: version pins and registry generalisation debts

- Both-pin check absent: repo Lean v4.34.1 vs submission
  v4.33.1 (v4 §4.5). Import-free `List` code is exactly
  where core API drift (`List.all`, bitwise names) bites;
  §7 should require the prototype check on the submission
  pin too, or record why prototype-stage defers it.
- Registry generalisation (§1) inherits debts the design
  names only in passing: per-curve scale factor (t15),
  C13 index 2¹²·269 and [269] denominator/omitted-prime
  handling in `rowOk` (p ∤ index is hard-coded 512 in
  §3.2's shape), C13/C19 exports lacking fu/clgp keys,
  iso curves' honest-vs-nominal slack (t16 B=8≠10,
  t17 B=7≠9, C19 B=9≠10 — generator recomputes honest
  slack at t10, keep that assert per registry row),
  t9 clgp=[2] δ-accounting in the `delta_unit_bound`
  field. None blocks the t10 prototype; all block
  "registry row = done" quoting. The design's friction
  footer already says generalisation is a new scoped
  decision — G8 is that decision's checklist, recorded
  here so it is not re-derived.
- φ script sha pin: design §0 pins script bytes
  `ce08edd1…7478b` (verified current at writing), but §1's
  refuse list pins only log+export shas. Either pin the
  script in the generator header too or drop the §0 pin;
  a half-pin invites drift arguments. (The PINNED-table
  refactor of `delta_unit_legendre.py` is still owed per
  agents.md; when it lands the script sha moves and any
  pin must move with it, log RESULTs unchanged.)

## 2. What already satisfies LTS (keep)

- Sole-writer generator, sha pins, refuse-to-emit with
  sentinel untouched, `--check` byte-identical: matches
  cond2 bridge discipline and v4 §2.1.
- Independent recomputation in generator **and** Lean
  re-verification: exceeds v4 §2.2; log bits never trusted.
- Inverse-witness rank instead of a Lean rank algorithm;
  no 1024-case decide; fuel sentinel fails closed (M3).
- Ceiling in corollary name; bare δ=0/GRH-removed named
  as defect; δ_class/B/route in the same sentence (v4 §2.4)
  — modulo G4's B1/B2a spelling.
- Mutations M1–M6 pre-registered with binding labels,
  M5 non-binding outcome allowed honestly; quote
  per-mutation, never bare.
- Timing honesty: t10 seconds not extrapolated to C19;
  C19 scratch gate before leaf split; timeout = shape
  defect, cap never silently raised.
- Transcription-state fold in acceptance §7.4
  (log-resident → generator-emitted → Lean-checked),
  per v4 friction rule.

## 3. Recommended disposition

Prototype slot may run after G4/G5/G6 text fixes (header
token-clean + field spelling, decide spelling, rowOk
"exactly" sentence + x^(p^i)−x) — all design-text edits,
no shape change. G1 decision paragraph and G2 size
recording join acceptance §7. G3 (field types, no stub
structure) and G7/G8 (CI aggregate, both-pin, registry
checklist) gate generalisation past t10, not the prototype.
Estimate consequence: none — φ stays zero submittable
bytes until the prototype lands, as rejudge24/25 already
price it; this check moves no number.

## Friction footer

- Trouble: the design is careful about mathematics
  ceilings and decide shape, so its LTS gaps hide in
  packaging text — header prose that would trip the
  token scan it mandates, a B1/B2a shorthand the LTS
  naming rule bans, coefficients entering the file
  under a rule that says they stay out, and a labelled
  structure whose untyped fields could be stubbed into
  vacuity. Each gap is small; copied into a leaf, each
  becomes a silent upgrade.
- Rule: a transcription design is checked against the
  packaging sheet's constraint list line by line
  (tokens incl. comments, naming, single-file merge,
  CI aggregate, both-pin, field-or-carry) before its
  slot runs, and every "exactly"/"verbatim" claim in
  the design is verified against its own check list.
- Expected effect: prototype lands once, at quotable
  strength, and generalisation inherits a priced size/
  timing/decision checklist instead of eleven surprises.
- Guessed: nothing numerical; pins re-hashed at writing,
  constraints quoted from lts_packaging_v4. Judgement:
  G1–G3 blocking classification and the disposition
  split in §3.
