# swarm95 replacement — B1 discharge spec (post-statement)

Light sheet only: no Lean/git/heavy/GHA dispatch/downloads run
here. Scope: this file only. H2 OPEN.
Inputs: `drafts/swarm95_b2_discharge_spec.md` (sibling format +
shared-budget rule §2.3), `drafts/theory_b1_selmer.lean`
(93 lines, namespace `GoormaghtighTheoryB1`),
`drafts/swarm94_b1c1_bank.md` (banked statement evidence).

## 1. What is banked, and what it is not

Banked: theory B1 statement EXIT:0, run 50854335906, head
`a8ca9815e1e880e978f1048ab76d58306eabb54f`, target
`drafts/theory_b1_selmer.lean`, empty args, wall 0:01.40,
max RSS 2,278,392 kB, slot.log 1760 B, sha256
`c5187f38bb535189c45616b67c300344a4a506f4bfaf3b2d7f563977ba9dac0a`
(`swarm94_b1c1_bank.md`; verbatim banked log copy still owed
by main under `drafts/banked_20261221_theory_b1_50854335906.log`
if wanted — the sha256 above is the pin either way).
Imports (3, exact): `Mathlib.Algebra.Module.LinearMap.Defs`,
`Mathlib.Data.ZMod.Basic`,
`Mathlib.LinearAlgebra.FiniteDimensional.Defs`.

That EXIT:0 proves only that three structures and one
definition elaborate:

- `AmbientInjection S computed trueAmbient delta` (B1-weak),
  `AmbientExhausts S computed trueAmbient` (B1-strong),
  `AmbientInjectionWithinBudget S computed trueAmbient delta B`
  (weak + budget packaging);
- `RankBoundBudget delta B : Prop := delta ≤ B` — a
  definition, not a theorem; no projection/conversion lemma
  (weak `delta = 0` → strong, strong → weak) is proved in
  the file.

Zero instances are constructed at any curve. "B1 checked"
must never be quoted as "B1 discharged" at any curve,
strength, `S`, or budget. No GRH hypothesis is in the
types: GRH / `bnfcertify` / class-group / unit-generation
status is a property of a discharge, stated per instance.

## 2. Discharge obligations, by structure

A discharge = a named term of the structure at named
parameters, proved from named inputs, banked per §5.
Parameters are part of the claim: curve `t`, `S` (explicit
place set), `computed` (exported generator span, named
export), `trueAmbient` (the `K(S,2)` identification),
`delta`, `B`, GRH/certify status are stated in the same
sentence as any discharge claim. No parameter may be
existentially hidden or chosen after the fact to fit —
`delta` least of all (the file makes it a parameter exactly
so a consumer must separately prove `delta ≤ B`).

### 2.1 B1-weak — `AmbientInjection S computed trueAmbient delta`
Three sub-debts, failing independently — all three owed,
partial credit named as such:

1. `toTrue`: identification of exported generators with
   true classes in `K(S,2) = {x ∈ K*/K*² : v_p(x) even
   ∀ p ∉ S}`, `K = Q[z]/(g_{2t})`. This is a definition/
   identification debt, not a formality: `S` occurs in
   the structure type but in no field, so nothing in the
   type ties `computed`/`trueAmbient` to this `S`, this
   curve, or this export. The discharge file must supply
   that tie by name (see §3).
2. `injective`: no exported class collapses in `K(S,2)`.
   Owed even where `delta = 0` is claimed; defect bound
   alone does not give it.
3. `defect_le : finrank trueAmbient ≤ finrank computed + delta`.
   Via `0 → U_S/U_S² → K(S,2) → Cl_S(K)[2] → 0` the defect
   decomposes as unit part + class part
   (`delta = delta_unit + delta_class` accounting must be
   shown, not asserted): `delta_unit` sweep is done
   (`dunit_hi = 0` for C13/C19/t9–t18), so the live debt
   is `delta_class`. Known dead ends must not be re-quoted
   as routes: Route A dead at every `t` (reciprocity forces
   shave = 0), immunity R3 dead (immunity iff
   `delta_class = 0`), R1 literature and all six R5 routes
   killed. Remaining: R2 (gated, identification-only),
   R4 (Jason decision), R6 (deferred). A `defect_le`
   discharge names which of these (or certify, §2.4)
   pays `delta_class`, at what `delta`.

### 2.2 B1-strong — `AmbientExhausts S computed trueAmbient`
Sub-debts: `toTrue` (same identification debt as §2.1.1 —
the two structures' `toTrue` must be proved equal, or the
consumer told they are different maps), `injective`,
`surjective` (every true class represented by the computed
span). This is the sigma-route strength (with B2a-rows);
B1-weak at any `delta > 0` does not imply it, and B1-weak
at `delta = 0` implies it only via a conversion lemma
(injective + `finrank` inequality + finite-dimensionality
of both sides) that does not exist in the statement file
— whoever claims the implication proves and banks that
lemma, with its `FiniteDimensional` hypotheses discharged
for the concrete ambients, not assumed. Conversely strong
→ weak at `delta = 0` likewise needs the finrank equality
lemma. Until banked, weak-0 and strong are quoted as
distinct claims. Owed only where sigma consumes it;
rank-bound leaves must not be made to carry strong.

### 2.3 Budget packaging — `AmbientInjectionWithinBudget … delta B`
Sub-debts: `injection` (§2.1 in full) and
`budget : RankBoundBudget delta B`, i.e. `delta ≤ B` where
`B = threshold − kerDimUpper` is the honest slack (iso
rows deleted; never bare `kerDim`), fixed from the export
before proof. Tightest honest slack `B = 2` at t9/t12.
Per B2 spec §2.3 this `B` is the single shared
`delta_class` budget consumed jointly by B1-weak and
B2b-upper (`fakeDimUpper + kerPsiBound ≤ t − 3`) — not two
independent slacks; a B1 budget claim quotes how much of
`B` it spends and what remains for `kerPsiBound`.
Carrying this structure makes a leaf conditional on
B1-weak at the named `delta`; it asserts neither GRH nor
B1-strong, and must not be quoted as either.

### 2.4 Provenance split (applies to §§2.1–2.3)
Unconditional only at certify curves C7, t6, t8
(`bnfcertify = 1`; t4/t5 certify-backed per B2 spec §2.4),
and there only modulo the §2.1.1 identification of the
computed span with `K(S,2)` — certify discharges
class/unit generation, not the identification. Every other
curve's instance is GRH-conditional until `delta_class ≤ B`
is proved unconditionally, and is labelled so in the
claim sentence. An instance for `S` does not transfer to
an enlarged `S` (e.g. C13 `S ∪ {269}` is a new instance
with its own `delta`), nor across curves, exports, or
normalisations.

## 3. Anti-vacuity guards (apply to every discharge)

These types are easy to inhabit vacuously; a term that
does so is a defect, not a discharge:

- No trivial/abstract-ambient instantiation:
  `computed = trueAmbient = 0` (or any abstract type with
  `toTrue = id`, `delta = 0`) satisfies every field.
  `computed` must be tied by name to the exported
  generators for that curve/`S`, `trueAmbient` to a stated
  `K(S,2)` definition, `toTrue` to the generator-wise
  identification — the type alone enforces none of this,
  and `S` is field-inert (§2.1.1).
- No `finrank = 0` trap: the structures carry no
  `FiniteDimensional` hypothesis, and `Module.finrank` of
  an infinite-dimensional module is `0` by convention, so
  `defect_le` is free if `trueAmbient` is left abstract/
  infinite-dimensional (and meaningless if `computed` is).
  A discharge exhibits finite bases / `FiniteDimensional`
  instances for both concrete ambients and the two finrank
  values, not just the inequality.
- No numeral shopping: `delta` set to whatever makes
  `defect_le`/`delta ≤ B` true after the fact, `B`
  inflated from nominal (not honest, iso-deleted) slack,
  or `computed` enlarged with extra generators to shrink
  `delta` without re-exporting `kerDimUpper`/`B`.
- No strength laundering: weak ≠ strong, weak-0 ≠ strong
  (absent the §2.2 conversion lemma), within-budget ≠
  unconditional, GRH-conditional ≠ certify. Each claim
  names its structure.
- No hypothesis smuggling: GRH, certify, class-group and
  unit data enter only as named provenance of the proof
  (§2.4), never via parameter choice (e.g. defining
  `trueAmbient` as the GRH-computed span).

## 4. First instance owed

Dependency order, not convenience order: sigma needs
B1-strong + B2a-rows, rank-bound needs B1-weak-within-
budget + B2a-ker + B2b-upper + B3, and `delta_class` is
open at every non-certify curve — so the first instance
owed is **one `AmbientInjectionWithinBudget` at `delta = 0`
at one certify curve (C7, t6, or t8; main picks by exported-
`S` availability and generator-export completeness, naming
the choice and why)**, with §2.1 parameters concrete, both
finranks exhibited (§3), `B` the honest slack, and
`bnfcertify = 1` provenance stated. If `K(S,2)` is not yet
formalised enough for the §2.1.1 identification, that
identification lemma is the first sub-debt and the instance
is labelled conditional/partial until it banks — a term
over an abstract `trueAmbient` is not the first instance.
Explicitly not first: B1-weak at t9/t12 (tightest `B = 2`,
`delta_class` unknown — the hardest, not the pilot),
B1-strong at any GRH curve quoted without its GRH label,
any `delta > 0` instance with `delta` chosen post hoc,
and any abstract-ambient/`toTrue = id` term. A banked
certify instance also does not by itself give B1-strong
for sigma: that still owes §2.2 (`surjective`, or the
conversion lemma) plus B2a-rows. Until the first instance
banks, every B1 consumer leaf stays conditional and quotes
the structure + `delta` + `B` it carries.

## 5. Acceptance — RESULT/EXIT for a discharge dispatch

Pre-dispatch: preflight greps verbatim on the discharge
file (imports copied from closest checked sibling, no
wholesale `import Mathlib`, zero `sorry|admit|axiom`,
zero `native_decide|#print|set_option`, quotes comment-only,
one namespace, friction footer, named head, sanity
envelope). A discharge file is a new file/target, not an
edit that rewrites the banked statement file's meaning; if
it imports or copies the structures, the copy is diffed
against `theory_b1_selmer.lean` at head `a8ca981` and any
drift named. Any CAS/certify input the proof consumes is
pinned by artefact + sha256 in the file header, with caps
frozen (cap raises are Jason decisions, not dispatch
defaults).

Banking (per B2 spec §5): slot.log `EXIT:0` at a named head
is the evidence, never workflow conclusion; bank log +
size + sha256 even on failure; no `RESULT` line is expected
for lean kind, so absence of RESULT is not a failure and a
RESULT-like line in output is not acceptance. Wall/RSS
must sit in the pre-stated envelope (statement file:
1.40 s / ~2.28 GB; a near-instant tiny-RSS EXIT means wrong
target/head — do not bank). The banked claim sentence
names: structure (weak / strong / within-budget), curve,
`S`, export + `kerDimUpper`, `delta` with unit/class split,
`B` and shared-budget remainder (§2.3), sub-fields proved,
GRH/certify status, run id, head, sha256. Anything less is
"statement elaborates" or "partial", never "B1 discharged".

## 6. Ceilings

Statement EXIT:0 (50854335906) + this spec move no
percentage, discharge zero instances, and de-condition no
leaf. Even a banked first certify instance (§4) discharges
B1-weak-within-budget at that curve/`S`/export/`delta = 0`
only: no transfer to other curves, enlarged `S`, B1-strong,
B2a-rows, or sigma; slice ≠ global. `delta_unit = 0`,
`bnfcertify = 1`, and GRH-conditional class data each pay
only their named part of `delta` and none pays the
§2.1.1 identification. B1-weak/`delta` slack never
de-conditions a sigma row; cond2/verifier PASS ≠
`delta_class = 0`; Route A / immunity / R1 / R5 remain dead
and must not re-enter as discharge routes without new
evidence named as such. `delta_class ≤ B` at non-certify
curves (tightest t9/t12, `B = 2`) remains the open B1 debt,
gated on R2/R4/R6 as in §2.1.3.

Friction footer:
Trouble: B1 statement EXIT:0 is quotable as "B1 done"
while zero instances exist; the structures are vacuously
inhabitable (abstract/trivial ambients, `toTrue = id`,
`finrank = 0` on infinite-dimensional `trueAmbient`,
post-hoc `delta`, inflated `B`), `S` is field-inert, and
weak/strong/within-budget plus GRH/certify provenance
collapse in casual quoting — with `B` silently double-
spent across B1-weak and B2b-upper.
Rule: every discharge claim names structure + curve + `S`
+ export + `delta` (unit/class split) + honest `B` +
shared-budget remainder + GRH/certify status in one
sentence, passes §3 anti-vacuity guards (concrete
`K(S,2)` identification, both finranks exhibited), and
banks by slot.log EXIT:0 at a named head with sha256 (§5);
first instance owed is one within-budget `delta = 0`
instance at a named certify curve (§4), never t9/t12 or an
abstract ambient.
Measure: zero "B1 discharged" quotes without that sentence;
zero banked instances failing §3 on audit; zero leaves
spending the same `B` twice.
