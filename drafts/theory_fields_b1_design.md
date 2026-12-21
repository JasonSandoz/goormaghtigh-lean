# Theory field B1 — computed-ambient injection (design)

Date: 2026-12-20 (H2 swarm56 5/10). Scope: this file only.
No Lean, no git, no CAS run by author; nothing
committed/pushed/submitted. Design sheet only — it
authorises no run, no transcription, and no label change.

Sources: `drafts/lts_packaging_v4.md` §3 B1 (untouched, no
Lean proof, no honest field type yet — this sheet supplies
the field type), `drafts/bruin_stoll_fake_selmer.md` §5
(completeness: `U_S` vs `K(S,2)`, `ker ψ`),
`drafts/delta_unit_bound_plan.md` §1 (S-unit reduction,
theory debts (i)–(iv)), `drafts/delta_class_queue_v3.md`
(rank-bound close provisional until B1/B2a),
`drafts/cert_shape_mapping.md` (B1 currently deliberately
absent from certs, OBLIGATIONS row only),
`drafts/phi_transcription_prototype_design.md` (φ leaf
needs B1 or an explicit identification field).

## 0. What B1 is, in one paragraph

Every Selmer/cond2/φ computation in the repo runs inside a
**computed ambient**: the F2-span of exported generators
`a_0..a_{m-1}` (`ambientGeneratorCoeffs`; units `a_0..a_{t-1}`
plus one principal generator per S prime ideal, ambientDim
`m = t + |S_K|` in the clean shape). The mathematics the
rank bound and the σ route actually consume lives in the
**true ambient** `K(S,2) = {x ∈ K*/K*² : v_𝔭(x) even ∀ 𝔭 ∉ S}`,
with exact sequence (fake/true, `ψ` the local-condition map
of the exporter)

    0 → U_S/U_S² → K(S,2) → Cl_S(K)[2] → 0,
    dim K(S,2) = dim U_S/U_S² + dim Cl_S(K)[2],
    dim U_S/U_S² = t + |S_K|   (Dirichlet + torsion, odd degree).

**B1 is the statement that the computed ambient injects
into, and quantitatively exhausts enough of, the true
ambient** — i.e. that no true class the argument needs is
missing from the exported span, beyond a named defect
budget. Until B1 (with B2a, exported rows = local
conditions) is proved or carried as a labelled field,
every δ_class ≤ B rank-bound close is PROVISIONAL and φ
certificates cannot enter LTS files at full strength
(lts_packaging_v4 §2.3/§3). B1 is theory, not packaging:
transcribing tables into Lean does not discharge it, and a
field filled by transcription makes a leaf conditional
while looking proved.

## 1. Two strengths — name which one a leaf consumes

B1 is not one statement. Conflating the two strengths is
the main overclaim risk, so every use names its strength:

- **B1-strong (exhaustiveness).** The computed span *is*
  `K(S,2)`: injection is an isomorphism, defect δ = 0.
  This is what the σ/Stoll route needs per curve (or a
  per-field cond1/cond2 immunity proof instead — slack
  absorption never de-conditions σ). Equivalent forms:
  computed units generate `U_true/U_true²` **and**
  `Cl_S(K)[2] = 0` for the computed S, with S-unit
  identification (Slot V shape) identifying the two halves.
- **B1-weak (injection + defect bound).** The computed
  span injects into `K(S,2)` and the cokernel defect
  satisfies `δ = δ_unit + δ_class ≤ B` for the curve's
  honest slack `B = threshold − kerDimUpper`. This is all
  the rank-bound route needs, and it is exactly what the
  φ sweep (`δ_unit^hi = 0` everywhere) plus a future
  δ_class bound would supply — still provisional as a
  *close* until the injection half itself is a proved or
  labelled statement, because δ is defined relative to
  the true ambient the computed span is claimed to sit in.

A B1-weak discharge must never be quoted where B1-strong
is consumed (σ rows, cond2 de-conditioning), and a
B1-strong discharge at one curve (certify curves) must
never be quoted at a neighbour. Labels shrink
field-by-field, never by analogy.

## 2. Statement shape (labelled field)

Design constraints, from packaging: single self-contained
file, forbidden tokens (no sorry/axiom/native_decide/
macro/syntax/elab/attribute, no double-quote character),
field either proved in-file or carried explicitly in the
leaf statement — never a vacuous Prop, never a comment a
copy can strip. The field is stated against **abstract**
ambient data so the finite layer (tables, φ rows, σ
matrices) does not bake in the identification:

```lean
/-- B1-weak, per curve.  `computed` is the exported F2 span
    (abstract: a finite type with a map to the true ambient);
    `delta` is the named defect budget.  Carrying this field
    makes the leaf conditional on computed-ambient injection
    with defect at most `delta`; it does not assert GRH,
    certify, or exhaustiveness. -/
structure AmbientInjection (K : Type) [Field K]
    (S : Finset (Ideal (𝓞 K))) (computed : Type)
    [AddCommGroup computed] [Module (ZMod 2) computed] where
  toTrue : computed →ₗ[ZMod 2] KStarModSquares S
  injective : Function.Injective toTrue
  defect_le : finrank (ZMod 2) (KStarModSquares S)
      ≤ finrank (ZMod 2) computed + delta
```

Notes on the shape (decisions, not guesses to silently
change at transcription time):

1. **Injection and defect are separate fields.** A defect
   bound without injectivity is meaningless (a collapsing
   map has small image and the bound can hold vacuously);
   injectivity without a defect bound is B1-weak with
   `delta = ⊤`, which closes nothing. Both halves are
   owed; a discharge proof may establish them together
   (e.g. dimension count) but the field records both.
2. **`delta` is a parameter, not existentially hidden.**
   The rank-bound consumer needs `delta ≤ B` with B the
   honest slack (t16 B=8 not nominal 10, t17 B=7 not 9,
   C19 B=9 not 10 — nominal-slack misread fakes closure).
   An `∃ delta, …` field would let a leaf look closed at
   any budget. B1-strong is the specialisation `delta = 0`
   plus surjectivity, stated as its own field
   (`AmbientExhausts`), not as B1-weak with delta
   silently set to 0.
3. **True ambient is abstract in the finite leaf.**
   `KStarModSquares S` is whatever vocabulary the Stoll
   packaging adopts (cf. fake-selmer sheet §6); the finite
   tables never define it. The identification of exported
   coefficient vectors with elements of the true ambient
   (unit-coefficient provenance) is part of `toTrue`'s
   construction at discharge time, not a definitional
   equality the transcription may assume. This is the
   §2.3 fork resolved in favour of "explicit labelled
   field" until a discharge lands.
4. **S is part of the statement.** Omitted model-bad
   primes change the true ambient (C13 [269] debt is the
   standing example): a B1 field for S does not transfer
   to S ∪ {269} or any enlarged S, and the S in the field
   must be the exporter's S_fin, named in the header.
   Enlarging S is a new field instance, owed its own
   discharge.
5. **No GRH in the field.** GRH-conditionality is a
   property of a *discharge* (bnfinit uncertified), not of
   the statement. A leaf carrying B1 as a hypothesis is
   conditional on B1; a leaf where B1 is discharged via
   GRH-conditional class/unit data must say GRH in the
   same sentence as any PASS claim (packaging §3 GRH
   labelling). Baking `GRH →` into the field type would
   hide which curves are actually unconditional.

## 3. What discharges B1, per route

A discharge is a proof of the field instance for a named
curve, S, and strength, with its own ceilings stated.
Known routes, in order of strength:

1. **Full `bnfcertify = 1` (B1-strong, unconditional).**
   Certified class group + units ⇒ computed generators
   generate, `Cl_S[2]` accounted, δ = 0. Landed: C7, t6,
   t8 (and t4/t5 certify-backed). This is the only
   unconditional B1-strong discharge currently on record
   anywhere. Expired certify caps (C13 @3600s, t9–t12
   @900s) are not a plan; longer runs are Jason
   machine-commitment decisions, never silently extended.
2. **Quotient `bnfcertify(bnf,1) = 1` (class half only).**
   Gives δ_class = 0; B1-weak then needs δ_unit (φ,
   landed `δ_unit^hi = 0` at every GRH curve) plus S-unit
   identification. Quotient certify is unattempted at t10
   (cheapest test) and Jason-gated, t9 diagnostic first;
   no run is queued by this sheet.
3. **φ + δ_class bound + Slot V (B1-weak, rank-bound).**
   δ_unit^hi = 0 (φ RESULT per curve, log-resident until
   transcribed) + δ_class^hi ≤ B + S-unit identification
   (valuation-parity matrix full rank, permBlock,
   unitValsZero — C13 Slot V landed at expected shape;
   t10/t15/t16 designs pre-register clean Slot V as a GS
   kill there, not progress) + the ordinary theory debts:
   (i) dim U_true/U_true² = t (Dirichlet + torsion),
   (ii) Dedekind correspondence at p ∤ index,
   (iii) S-generator valuation exactness or the
   full-ambient φ fallback. None of (i)–(iii) is
   GRH-conditional; they are formalisation debts. If the
   δ_class bound comes from Golod–Shafarevich shaving,
   the discharge is **conditional on unproved 2-tower
   finiteness, hypothesis in the same sentence** — the
   finiteness-threshold literature route is dead at every
   field (thresholds ≈23 vs root discs 63–171, GRH
   version also insufficient), and Route B c ≥ 2 is dead
   (λ ≥ c tower property, no literature correction), so
   a GS discharge is conditional-permanent on current
   knowledge and must be labelled that way in the leaf.
4. **Bruin–Stoll ambient completion (B1-strong modulo
   class data).** Add `Cl_S(K)[2]` representatives to the
   ambient (ideal representatives, norm check, local
   rows for extra columns) so the computed span is
   `K(S,2)` by construction (fake-selmer sheet §5 option
   (a), preferred over ker ψ obstruction bounds). Cost:
   bnfinit class-group data at degree up to 37, GRH label
   travels; iso-completion rows (C19/t16/t17) are a
   partial, ALGEBRAIC-B2a-flagged version of this and do
   **not** by themselves discharge B1 — quote
   kerDimUpper, never bare kerDim.
5. **Immunity instead of B1 (σ route only).** A per-field
   proof that cond1/cond2 conclusions are insensitive to
   the missing ambient directions discharges the σ
   consumer without B1. It does not discharge B1 for the
   rank-bound or φ consumers and must not be recorded as
   a B1 discharge in obligations.

## 4. What does NOT discharge B1

- Finite Lean checks of exported tables (cond2 bridge,
  68 theorems): they verify the computed span's internal
  linear algebra, not its relation to `K(S,2)`.
- Verifier PASS logs (C7/C13 gate-1 discharge): plumbing
  corroboration of frozen exports, validation-only at C7;
  vacuity remains the C7 proof route.
- φ full rank alone: δ_unit^hi = 0 is the unit half of
  the defect; δ_class is untouched by it, and the
  injection statement itself is still owed.
- Slot V clean shape alone: S-unit identification of the
  computed generators; no δ_class bound, no GRH label
  move (C13 Slot V ceiling).
- Computed `clgpOrder = 1` / `fuCount = t−1` in an
  uncertified export: GRH-conditional provenance, asserted
  as such in loaders; quoting it as exhaustiveness is the
  exact overclaim B1 exists to block.
- Neighbouring curves' discharges, nominal slack
  arithmetic, or `kerDim` quoted where `kerDimUpper` is
  owed (iso curves).

## 5. Per-curve status at writing (2026-12-20)

- **B1-strong discharged (unconditional):** C7, t6, t8;
  t4/t5 certify-backed. σ consumers at these curves owe
  S1a/S1b/S1c + Coleman, not B1.
- **B1-weak: no curve discharged.** δ_unit^hi = 0 at all
  eleven GRH curves (C13, C19, t9–t12, t14–t18); δ_class
  unbounded everywhere; honest budgets B: t9=2, t12=2,
  t11=4, t18=4, t10=5, t14=5, t15=7, t17=7, t16=8,
  C13=8, C19=9. GS shave needed (conditional on unproved
  2-tower finiteness): C13=1, C19=1, t16/t15=2, t10/t17=3,
  t11/t14=4, t18/t9=6, t12=7 — t18/t9/t12 GS-dead,
  closing δ only via δ_class = 0 outright or immunity.
  C13 Slot V landed; Slot GS gated behind negative
  control. t9 additionally cond1=0-blocked regardless.
- **Field type:** this sheet. No Lean instance exists;
  certs currently omit B1 deliberately with an
  OBLIGATIONS row (cert_shape_mapping). First consumer
  expected: φ transcription prototype (t10) carrying
  B1-weak as a labelled field, or rank-bound leaf if a
  δ_class bound lands first.

## 6. Acceptance for a B1 discharge claim

Log/artefact self-describes (curve, S, strength
weak/strong, delta budget vs honest B, route §3.1–3.5);
claim sentence names δ_unit status, δ_class status, B,
route (rank-bound provisional vs σ), and every conditional
hypothesis (GRH, 2-tower finiteness, B2a iso/[269] flags)
in the same sentence; STATUS/OBLIGATIONS updated in the
swarm that lands it, B1 row split by strength and curve,
never wholesale. A discharge recorded without strength or
budget is a ceiling-drop defect and reverts to
"provisional" on sight.

## Friction footer

- Trouble: "B1" has been used as one label for two
  strengths (exhaustiveness for σ, injection+budget for
  rank-bound/φ), so a future δ_class ≤ B landing invites
  being quoted as de-conditioning cond2 rows it does not
  touch; certs omit B1 entirely today, so there is no
  field type to copy and the first transcription could
  bake the identification in definitionally; honest-vs-
  nominal slack and S-omission ([269]) both silently
  change the statement being discharged.
- Rule: every B1 mention names strength (weak/strong),
  curve, S, and delta budget vs honest B in the same
  sentence; the field type above (injection + defect as
  separate fields, delta a parameter, abstract true
  ambient, no GRH in the type) is the shape to instantiate
  or explicitly supersede in writing before first use;
  discharges recorded per curve/strength in OBLIGATIONS,
  never wholesale, never by neighbour analogy.
- Expected effect: φ prototype and any δ_class landing
  have a field to carry instead of an implicit assumption;
  σ rows stay GRH/Stage-1-labelled until B1-strong or
  immunity actually lands per curve; no rank-bound close
  is quoted unconditional while its B1-weak discharge is
  GS-conditional or still owed.
- Guessed: Lean vocabulary names (`KStarModSquares`,
  `AmbientInjection`/`AmbientExhausts`), whether
  `finrank` or an explicit dimension equation is the
  cheaper defect spelling in the eventual leaf, and which
  consumer (φ prototype vs rank-bound) instantiates first.
  Not guessed: strengths, budgets, discharge routes, and
  ceilings, all read from the sheets cited above.
