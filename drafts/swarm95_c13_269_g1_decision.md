# swarm95 — C13 prime 269 G1 decision: PT-269 admissibility

Scope ONLY this file. Light only: no Lean/git/heavy/GHA/downloads
by author; no computation run. Inputs:
`drafts/swarm95_c13_269_redundancy_probe.md` (§§0/2-P3/4-G1/5),
`drafts/prime269_audit.md` (§§2–5, esp. §4a),
`drafts/swarm95_c13_269_spec.md` (§1.3 no-circularity, §3
acceptance), `drafts/swarm95_poitou_lemma_spec.md` (§0, the owed
Poitou row), `drafts/b2a_field_design.md` (§1.3
`omitted_complete`, §2 statement shape), `agents.md` LTS
constraints (labelled hypothesis structures; no
`sorry`/`axiom`/`native_decide`).
This note decides admissibility only. It discharges nothing.
Labels stay verbatim: `[269]`, GRH, `delta_paid=0`,
`poitou_owed=1`, `grh=1`. H2 OPEN.

## 0. Recommendation (headline)

**G1 = NO for PT-269 as stated in audit §4a / probe P3.**
Not primarily because of the no-assuming-Poitou rule (§2 below:
that part is a naming collision and is curable on record), and
not because LTS forbids theory fields (§3: it does not). The
blocking reason is mathematical: **Greenberg–Wiles does not
imply the dimension invariance PT-269 needs.** The general
statement "two Selmer structures differing at one place, both
local conditions maximal isotropic of equal dimension, have
equal Selmer dimension" is false (§1). A theory field carrying
a false general theorem is unsound, not merely conditional;
a field carrying only the C13 instance is assuming the owed
completeness conclusion itself and therefore cannot print the
spec §3 Option A acceptance lines. Either way PT-269 as
drafted cannot discharge `[269]`.

Consequence: do not spend the probe's P3 drafting/review slots
on PT-269 in this form. P0/P1 (prime enumeration, functional
machine-check) remain valid and useful for Option B pricing,
but Option A needs a new completeness ingredient (§4 options)
or falls through to Option B (enlarged-S re-export), per probe
§4 box rule. Exact decision text for main/Jason: §5.

## 1. Why dimension invariance fails (the mathematics)

Setup as in audit §§2–4: `U = U_269`, `L = Im_269`, both
maximal isotropic of dim `c−1` in `H¹(Q_269, J[2]) ≅ ker N_269`,
`U ∩ L` codimension 1 in each (witness `β₀ = 14 − θ ∈ L ∖ U`,
functional (★)). Two Selmer structures on `J[2]`, identical
away from 269, local condition `U` vs `L` at 269; both are
self-dual at every place (maximal isotropic = own orthogonal
complement, B2a at `v ∈ S_fin`, unramified outside
`S_fin ∪ {269}`, sign row at `∞`).

Greenberg–Wiles (Poitou–Tate Euler characteristic) computes,
for a Selmer structure `F`,

    dim Sel_F − dim Sel_{F*}  =  (global H⁰ term)
        − Σ_v (dim L_v − dim H⁰(Q_v, J[2]))   [up to sign convention]

i.e. it determines the difference between a Selmer group and
its **dual** Selmer group from local dimensions. It does not
determine `dim Sel_F` itself. Here `F* = F` for both choices
(self-dual everywhere), so the formula reads `0 = 0` for both:
the identical local term `dim L_269 − dim H⁰(Q_269, J[2])`
(audit §4a, probe P3 checklist) is exactly what makes the
formula tautological, not what forces the two dimensions
equal. Audit §4a's inference "same local term ⇒ same Selmer
dimension" conflates `dim Sel_F − dim Sel_{F*}` with
`dim Sel_F`. That step is invalid and must not be quoted.

What Poitou–Tate actually gives here, via the strict/relaxed
pair at 269 (condition `U ∩ L`, resp. `U + L`):

- `Sel_strict = Sel_U ∩ Sel_L`. By audit §3 (kernel basis
  `α₀, α₁` passes (★)) and the GRH-labelled ambient
  identification, `Sel_U = ker M` (dim 2) and
  `Sel_U ⊆ Sel_L`, so `Sel_strict = Sel_U = ker M`, dim 2.
- `Sel_relaxed` (condition `U + L` at 269) has
  `dim Sel_relaxed = dim Sel_strict + 1 = 3`: strict and
  relaxed are mutual duals, their local conditions at 269
  differ in dimension by 2 (`c−2` vs `c`), and Greenberg–Wiles
  applied to this genuinely dual pair gives codimension 1.
  This is the correct use of the formula.
- True Selmer `Sel_L` sits between: `ker M = Sel_strict ⊆
  Sel_L ⊆ Sel_relaxed`, so `dim Sel_L ∈ {2, 3}`. The extra
  relaxed class (mod `Sel_strict`) localizes at 269 outside
  `U` (else it would lie in `Sel_U = Sel_strict`); completeness
  is exactly the question whether its localization lies in
  `L ∖ U` (then `dim Sel_L = 3`, exported kernel too small,
  C13 row wrong as exported) or in `(U+L) ∖ (U ∪ L)` (then
  `dim Sel_L = 2`, Option A conclusion true). No dimension
  formula distinguishes these; it is one bit of genuine
  arithmetic about the relaxed class.

General counterexample to invariance, for the record: swapping
a maximal-isotropic local condition at one place for a
different one of the same dimension changes Selmer dimension
in general — e.g. the Gross–Parson parity lemma (unramified vs
transverse condition at one place, both maximal isotropic
lines in a hyperbolic plane): the two Selmer dimensions differ
by exactly 1. Direct-summing a fixed maximal-isotropic
summand gives the same phenomenon with `U ∩ L` codimension 1
in higher dimension, i.e. exactly the C13 local shape. So
PT-269 cannot be repaired by citing Greenberg–Wiles more
carefully; the needed invariance is not a theorem.

Note what survives: audit §§1–3 are untouched (index/disc
arithmetic, `β₀` witness, (★), kernel pass, `ker M ⊆ Sel`).
Only §4a's closing step fails. Audit §4b (enlarged-S finite
check) remains a valid closer, as does any argument that
computes the relaxed class's 269-localization (§4, option C).

## 2. No-assuming-Poitou rule (spec §1.3): not the blocker

There are two distinct "Poitou" objects in swarm95 and they
must not be conflated in either direction:

- **The owed Poitou row** (`poitou_owed=1`): the
  Poitou/Tate explicit-formula (BDDF) numeric-to-`delta_class`
  lemma, `drafts/swarm95_poitou_lemma_spec.md` §0 — from a
  certified scorer margin `> 0` plus explicit-formula and
  quotient/`H_known` accounting to `delta_class ≤ B`. Spec
  §1.3's "the Poitou row it is meant to unlock" is this row:
  C13 instantiation is held, and the redundancy proof may not
  assume the row whose instantiation the hold blocks.
- **PT-269**: Poitou–Tate/Greenberg–Wiles global duality for
  Selmer structures on `J[2]`. Different inputs (local
  conditions at 269), different output (Selmer dimension /
  completeness at 269), no `delta_class`, no `H_known`, no
  scorer margin, no descent conclusion.

Dependency check: PT-269 (even if it were true) would not
assume the owed Poitou row, the `delta_class` bound, or the
C13 descent conclusion, and the owed row does not assume
PT-269. No circularity between them. So under a
substance-over-name reading, spec §1.3 is **not** violated by
invoking Poitou–Tate duality. But the shared name makes a
literal reading ("may not assume … the Poitou row") arguable,
and probe §0 correctly requires the distinction be accepted
on record, not assumed by the prover. If any future
duality-based completeness argument is pursued (§4 options
C/D), main/Jason should record the one-line interpretation:
"spec §1.3 bars assuming the BDDF Poitou lemma row /
`delta_class` bound / C13 descent conclusion; Poitou–Tate
global duality as a named theory input is not that row."
Without that line on record, a reviewer can void the
discharge on wording alone.

One further spec §1.3 tension, independent of PT-269: §1.3
says the proof "may not assume GRH", while probe §0/A-269
allows GRH as the already-labelled ambient-completeness field
(`U_S = K(S,2)`, bnfcertify EXIT:124 @3600s on record) and
audit §5 inherits it. Literally read, §1.3 makes Option A
impossible as scoped (the identification `Sel_U = ker M` is
GRH-conditional today); read as "may not assume GRH *to
discharge `[269]` beyond its existing labelled use, and the
GRH label survives acceptance*", it is consistent with spec
§§0/3 ("GRH label is NOT discharged by either option").
This interpretation also needs one line on record at G1;
otherwise Option A acceptance is voidable on the same
wording ground. Recommendation: adopt the second reading
explicitly (§5), since the first reading silently converts
the `[269]` hold into a GRH-removal hold, which spec §0
disclaims.

## 3. LTS theory-field rules: fields allowed, this field not

LTS constraints (`agents.md`): single self-contained file, no
`sorry`/`axiom`/`native_decide`/etc., standard axioms only,
conditionality expressed as labelled hypothesis structures.
The repo already carries B1/B2a/B2b/B3 + Coleman C1/C2 as named
theory fields (designs complete, none discharged; B3 expected
permanent on current Mathlib). So a *new* named field is not
per se an LTS violation — probe P3's worry ("if LTS rules
reject a new field at this stage, Option A fails on
packaging") is a policy choice for main/Jason, not a rule
already in force. What LTS discipline does forbid, in effect:

1. **A false field.** PT-269 stated generally (dimension
   invariance for equal-dimension maximal-isotropic swaps)
   is false (§1). Carrying it as a hypothesis structure makes
   every consuming leaf conditional on a false statement —
   worse than B2a/B3, which are true-but-unformalized. No
   labelling cures this; the field must not be stated in
   general form at all.
2. **A conclusion-shaped field presented as discharge.**
   PT-269 stated only for C13 ("`dim Sel_L = dim Sel_U` for
   this curve") is, given audit §3 inclusion, logically
   equivalent to the owed completeness itself
   (`Sel_L = ker M`), i.e. to B2a's `omitted_complete`
   instance at C13 (`b2a_field_design.md` §1.3: "[269] is a
   missing instance of it, not a footnote"). Carrying it is
   LTS-legal as a labelled hypothesis — it is exactly
   `omitted_complete` renamed — but it discharges nothing:
   `[269]` becomes "PT-269 field owed", the C13 leaf stays
   conditional at the same strength, and spec §3 Option A
   lines must **not** print. Presenting that relabel as
   Option A acceptance would be a ceiling breach.
3. **Field proliferation without strength accounting.**
   If a duality input is ever carried, it should fold into
   the existing B2a `omitted_complete` sub-field for the C13
   instance (named strength, per-curve, `S` as parameter),
   not become a standalone top-level field beside B1/B2/C1/C2
   that later leaves can consume at unstated strength.
   B2a-design §2 constraints apply unchanged: abstract true
   local data, no GRH/B1 baked into the type, instance does
   not transfer to `S ∪ {269}`.

Ceiling consequence either way: PT-269 in any admissible
form does not raise the LTS-submittable percentage. A carried
field is a conditional leaf; a Lean formalization of
Poitou–Tate/Greenberg–Wiles for `J[2]` is research-scale
(no genus-≥2 Jacobian / descent API in Mathlib at pin
`d13f23b7`, cf. B3 status) and probe §2 correctly excludes
pricing it inside Option A. If Jason/main require
Lean-checked duality, that is a G1 "no" to Option A outright,
not a bigger Option A box.

## 4. Options

**A. PT-269 as drafted (audit §4a). REJECT.** Unsound general
statement (§1); C13-instance form is conclusion-shaped (§3.2).
Do not draft, do not review, do not print acceptance lines.
Audit §4a and probe P3 should be marked superseded by this
note at next fold (main agent; not edited here, scope).

**B. Enlarged-S re-export (spec §2). VALID, deterministic.**
`S_fin' = S_fin ∪ {269}`, full downstream re-derivation,
kerDim-threshold risk, frozen caps, heavy CAS slot(s). This
is audit §4b and the probe §4 fall-through. It also directly
settles `dim Sel_L ∈ {2,3}`: kerDim 2 with same `d₀` confirms
completeness; kerDim 3 is STOP-and-report (exported row
wrong, σ/cond2/Slot V all reopen), not a reason to revert.
Does not discharge GRH. P0/P1 probe steps feed this option
(prime enumeration above 269, (★) functional row) and are not
wasted if run.

**C. Relaxed-class finite check (new, needs design + pricing
before any run).** §1 reduces completeness to one bit: the
269-localization of the extra relaxed class. The relaxed
ambient is `K(S,2)` plus at most one extra direction (odd
`v_{P_twin}`, even at other `P | 269`, unramified outside
`S_fin ∪ {269}`), for which `β₀`-type explicit elements are
candidates — potentially far lighter than full Option B
re-export (ambient 46-ish, not `45 + c` with full downstream
re-derivation), *provided* (i) the extra generator's norm /
square-class adjustment is explicit, (ii) ambient
completeness for the relaxed ambient is proved from the
existing GRH-labelled `K(S,2)` identification plus the
valuation-at-`P_twin` quotient argument, not re-assumed, and
(iii) negative controls from probe §3 are carried over
(functional nonzero on ambient, wrong-prime template fails).
This is a design task first (one light slot), then at most
light CAS; it is **not** authorized by this note and its
soundness is not asserted here — in particular the
norm-adjustment and quotient steps are exactly where a
silent gap would hide. If the design does not close those
steps on paper, fall through to B without spending CAS.

**D. Carry `omitted_complete` (C13 instance) as labelled
field, defer discharge. LEGAL, NO PROGRESS.** Unblocks
*wiring* work that is explicitly conditional on B2a including
the 269 instance, at unchanged ceiling: every C13 claim keeps
`[269]`-equivalent labelling (field named in-sentence),
`delta_paid=0 poitou_owed=1 grh=1` unchanged, no spec §3
lines, no Poitou-row instantiation presented as discharged.
Only worth doing if main judges conditional wiring now beats
waiting for B/C; it must not be recorded as Option A
progress.

**E. Parity / Cassels–Tate salvage. INSUFFICIENT alone.**
Parity arguments (§1, Gross–Parson shape) constrain
`dim Sel_L − dim Sel_U` mod 2 or via strict/relaxed
codimension; with inclusion and `dim ∈ {2,3}` they do not
exclude 3 without an independent parity input for
`dim Sel_L` (rank + `Ш[2]` parity), which is not on record
and would itself be a theory field at least as strong.
Do not spend a slot unless a concrete parity input is named.

## 5. Exact decision owed (main/Jason)

Record all four lines; partial recording leaves the hold
voidable on wording (§2) or the field unsound (§§1/3):

1. **G1 = NO**: PT-269 dimension invariance (audit §4a /
   probe P3) is rejected as a discharge route — Greenberg–
   Wiles gives `dim Sel_F − dim Sel_{F*}`, both structures
   self-dual, invariance false in general (strict/relaxed
   codimension 1, `dim Sel_L ∈ {2,3}` undecided by duality).
   No P3 drafting/review slots; audit §4a marked superseded.
2. **Interpretation**: spec §1.3 bars assuming the BDDF
   Poitou lemma row, the `delta_class` bound, and the C13
   descent conclusion; Poitou–Tate global duality as a named
   input is not that row. Spec §1.3's GRH clause bars using
   GRH to discharge `[269]` beyond its existing labelled
   ambient use; GRH label survives any Option A acceptance.
3. **Route**: choose B (enlarged-S, spec §2, frozen caps) or
   C-design-first (relaxed-class check, one light design
   slot, CAS only if design closes on paper, else B), or D
   (carry `omitted_complete`, conditional wiring only).
   Default if no choice is recorded within the probe §4
   one-swarm-cycle box: fall through to the Option B
   decision, per probe §4 — do not extend Option A silently.
4. **Ceilings until spec §3 lines print fresh**: `[269]` +
   GRH labels and `delta_paid=0 poitou_owed=1 grh=1` stand;
   allowed claim is audit §5's sentence with §4a replaced by
   "completeness at 269 open, `dim Sel ∈ {2,3}` given
   GRH + B2a, relaxed-class bit undecided"; forbidden:
   "dimension invariance", "Greenberg–Wiles ⇒ kerDim
   unchanged", dropping `[269]`, quoting PT-269 as a field
   discharge, or any C13 Poitou-row instantiation presented
   as unconditional on the 269 instance.

FOLD: G1 = NO for PT-269 as stated — not for naming/LTS
reasons (Poitou–Tate duality ≠ owed BDDF Poitou row, no
circularity; labelled theory fields are LTS-legal and fold
into B2a `omitted_complete`), but because Greenberg–Wiles
determines `dim Sel_F − dim Sel_{F*}`, both 269 structures
are self-dual, and equal-dimension maximal-isotropic swaps
do not preserve Selmer dimension in general: strict =
`ker M` (dim 2, audit §3 inclusion), relaxed dim 3,
true `dim Sel_L ∈ {2,3}`, completeness = one undecided bit
(localization of the extra relaxed class). General PT-269
is a false field; C13-only PT-269 is `omitted_complete`
renamed and prints no acceptance lines. Route decision owed:
B enlarged-S vs C relaxed-class design-first vs D carry-field,
with §1.3 interpretation lines recorded; labels
`[269]`, GRH, `delta_paid=0 poitou_owed=1 grh=1` stand until
spec §3 fresh lines.

Friction footer:
- Trouble: audit §4a/probe P3 presented Greenberg–Wiles as a
  dimension-invariance theorem; the formula's dual-Selmer
  term is invisible when both structures are self-dual, so
  the gap reads as a packaging/admissibility question (G1
  naming + LTS fields) when it is actually a false inference
  — a swarm could have spent the full Option A box drafting
  and reviewing a field that no reviewer should sign, or
  worse, signed it.
- Smallest fixing rule: any dimension-formula invocation in
  a brief must write the formula with its dual term
  (`dim Sel_F − dim Sel_{F*}`) and state `F*` explicitly;
  a claim of the form "equal local dimensions ⇒ equal Selmer
  dimensions" is a STOP unless `F*` differs from `F` in a
  way that makes the formula bite (strict/relaxed pairs).
  Same-name theory inputs (Poitou row vs Poitou–Tate) get a
  one-line disambiguation in the spec that bars one of them.
- Measure: no slot is spent drafting PT-269; C13 completeness
  is settled only by Option B acceptance lines, a signed
  Option C design + its finite check, or explicitly carried
  as B2a `omitted_complete` at unchanged ceiling; any future
  "dimension invariance" quote without the dual term is a
  HOLD.
