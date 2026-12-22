# swarm112 — delta_class next cheapest formalisation step (t10/t11/t12/C13)

Date: 2026-12-21. Light only: no git/Lean/GHA/CAS run; this file only.
Inputs: `swarm110_poitou_lean_consumption.md` (14-step queue, step
numbers below are that sheet's), `swarm110_poitou_tier0.md` (P1–P6
recommendations, **unratified** — grep 2026-12-21 finds no
ratification line in swarm11* or STATUS), `swarm110_f_regularity_pin.md`
(Tier 0 step 3 done modulo journal eq.(3) wording),
`swarm99_poitou_linkage_bridge.md` §2 (LNK fields),
`drafts/PoitouBDDFCert.lean` (656 lines; `PoitouBDDFHyp` :607,
`delta_class_le_of_bddf_cert` :616), `drafts/bddf_poitou_lemma.lean`
(137 lines, statement-only, stale header).
Pays nothing: paid STRONG is t9 only (1/11); t10/t11/t12/C13 are
numeric-only, `delta_paid=0 poitou_owed=1 grh=1` at all four.
WEAK only: eventual conclusion `delta_class <= B`, never `=0`,
never cond2 de-conditioning, never GRH removal.

## State in one paragraph

Tier 0 is 2.5/3 done: step 3 (f-regularity, route (b) plateau
autocorrelation, C1, weighted-BV) banked; step 2 journal spot-check
partial (pp.1185–1187 match preprint, AMS PDF 403, eq.(3)/(16)/(21)
journal forms UNVERIFIED); step 1 P1–P6 written as recommendations
awaiting one parent ratification line. No Lean linkage, no concrete
cert, no class-field step exists. Margins (scorer 4/4): t10 B=5 d=64
+9.544615 excl-S; t11 B=4 d=32 +3.777349 excl-S; t12 B=2 d=8
+2.183851 incl-S_lb (tightest, acceptance field); C13 B=8 d=512
+8.647360 excl-S. All >1, so a=0 real-split fallback survives
numerically at all four.

## The next cheapest step, exactly

**Step 4+5 as one statement-only Lean file, gated on a one-line
parent ratification of P1–P6.** Nothing cheaper moves the formal
gate: another audit/fetch re-prices known debt; Tier 2 blocks
(steps 6–11) all presuppose the linkage shape P3/P5/P6 fix; witness
linkage (step 11, 148992 records at t12) and explicit-formula
formalisation (step 10ii, research-scale) must not start first.

### Gate (cost: one parent line, zero machine)

Parent writes ratify/override per P1–P6 from
`swarm110_poitou_tier0.md`. Defaults if silent: **do not staff
step 4** (tier0 sheet's own rule); the only staffable work is the
journal-check closure (visual read pp.1188–1197 or explicit waiver)
— one light fetch lane, no Lean. Overrides to P3 (d) or P6 (f-route)
reprice everything below and must land before the file is written,
not during.

### Deliverable: `drafts/PoitouLinkage.lean` (new file, statement-only)

One file, minimal imports (only what the statement needs; never
wholesale Mathlib), no edit to frozen `PoitouBDDFCert.lean`.
Contents, in order:

1. **Header** (~15 lines): tier declaration (Tier 1: named theory
   fields below are unproved; not LTS-submittable as-is), WEAK-only
   ceiling, P1–P6 citation "per swarm110_poitou_tier0, ratified
   <date>", journal-provenance line (preprint + pp.1185–1187 spot
   check) until step 2 closes.
2. **`PoitouLinkage` structure** (~120–160 lines): parameters
   `K B cert deltaClass` plus abstract S-class data —
   `(ClS : Type*) [AddCommGroup ClS]` and
   `deltaClass = finrank (ZMod 2) (twoTorsion ClS)` as a named
   field, **not** a definition of `SClassGroup` (that construction
   is Tier 2 step 6; defining it here is the main cost-blowup risk
   and buys nothing at statement level). Fields = swarm99 §2
   verbatim, grouped: LNK-K1..K3 (`cert.n = finrank ℚ K`,
   `cert.r1 = nrRealPlaces K = 1`, K=K_t identification),
   D1..D5 (`cert.B = B` per P2; `cert.d = 2^(B+1)` per P3;
   B<deltaClass ⇒ chosen degree-exactly-d elementary abelian
   2-extension L splitting S_fin, real places, all witness primes —
   as a named field, not proved), R1..R2 (`log |D_K| ≤ logDKUpper`,
   natural log pinned), W1..W6 (per-witness existential prime ideal
   with `absNorm 𝔭 = w.p`, `(α)=𝔭` principal / `(β)*q=𝔭`,
   q-class in H_known, mult disjointness, coefficient shape — per
   P5; fields only, no instantiation), F1..F4 (route-(b) plateau
   f_analytic, fStepRat lower-bound domination owed, pole identity
   owed — per P6). **Non-circularity (swarm95 §6.3): no field whose
   statement is, or unfolds to, `certWeightLower ≤ poitouCeilingUpper`
   or `deltaClass ≤ B`.** Every owed proof is a named field with a
   `-- owed: step <n>` comment citing the consumption sheet.
3. **Bridge lemma statement** (~20 lines):
   `delta_class_le_of_linkage : PoitouLinkage … →
   checkBDDFMargin cert = true → deltaClass ≤ B`, proved **only**
   if it follows by projection through existing
   `delta_class_le_of_bddf_cert` + a named middle field
   (M1/M2 explicit-formula field, step 10i); otherwise statement
   with the middle inequality as an explicit hypothesis argument.
   No `sorry` either way — hypothesis-argument form is the honest
   statement-only shape.
4. **Per-field literal rows** (~40 lines, step 5 folded in):
   four records (t10/t11/t12/C13) carrying n=2t−1 (19/21/23/25),
   r1=1, B (5/4/2/8), d=2^(B+1) (64/32/8/512), cComp=0,
   H_known = S-prime classes only, margin + scorer provenance
   comment (RESULT/EXIT/run id from swarm108). S_fin as
   `Finset Nat` literal **only where the literal is already on
   record**; t12 must contain 1677323 counted once via W_S, shard
   exclusion set {2,3,131,1093} is not S_fin. Any field whose
   S_fin literal is not yet transcribed gets `Sfin` as a named
   parameter + `-- owed: transcribe from model bad primes`, never
   a guessed literal. t14 row excluded (shards unbanked).
5. **Same-pass stale-header fix** in `bddf_poitou_lemma.lean`
   (BDF08 per-theorem GRH label, c0=r1 pin, eq.(18)-not-(19)
   citation) — header comment only, no statement change.

Explicitly **not** in this step: concrete certs / `checkBDDFMargin
= true` proofs (step 12), witness instantiation (11), quotient or
class-field proofs (6–7), R/L bridge inequalities (8–9), any label
flip (14). A file that smuggles any of these in as an unnamed Prop
fails review.

### Acceptance (all conjunctive, else step not done)

- One serialized local Lean check of the new file (+ header-fixed
  lemma file if touched): `EXIT:0`, RESULT line quoted; no GHA
  heavy slot needed at statement-only size.
- `#print axioms` on bridge lemma: standard axioms only
  (propext/Classical/Quot as applicable), no `sorryAx`.
- Greps clean: `sorry`, `native_decide`, opaque conclusion-shaped
  field (manual read against §2 above), wholesale Mathlib import.
- Field-count check: every swarm99 LNK field present by name or
  explicitly merged with a comment saying why; 0 fields silently
  dropped.
- Labels unchanged in the same turn: `delta_paid=0 poitou_owed=1`
  restated wherever the file is announced; STATUS/plan fold names
  the file + check RESULT/EXIT, claims no payment.

### Pricing (estimates, labelled; caps frozen, no Jason decision)

| Item | Cost | Notes |
|---|---|---|
| P1–P6 ratification | 1 parent line | blocks all below; override of P3/P6 reprices |
| Draft `PoitouLinkage.lean` | 1 light agent lane, ~200–280 lines | transcription of swarm99 §2 + tier0 P1–P6; no CAS, no search |
| S_fin literal transcription | 0–1 light lane | only fields lacking on-record literal; parameter fallback keeps it off critical path |
| Serialized Lean check | 1 main-agent slot | statement-only; expect minutes, not a heavy slot; failure mode is Mathlib spelling (finrank/nrRealPlaces/absNorm), fix-forward in same lane |
| Review vs non-circularity | 1 light lane | read-only audit against swarm95 §6.3 + field-count check |
| **Total** | **~3 light lanes + 1 serialized check** | zero GHA, zero CAS cap, zero Jason cap decision |

Risk register: (i) Mathlib spelling drift for `nrRealPlaces` /
`Ideal.absNorm` / two-torsion finrank — priced into fix-forward,
kill criterion: if `twoTorsion` needs a new definition, abstract it
as a parameterised submodule field rather than building theory;
(ii) temptation to define `SClassGroup` — refused above, step 6;
(iii) journal eq.(3) demanding C2 — does not block this file
(F-fields are named/owed), blocks step 8/9 pricing only.

## What follows, priced in one line each (do not staff yet)

Step 8 R3 moment constants + step 9 L3 log-bound soundness: pure,
field-independent, reusable at all four fields + t14 — cheapest
Tier 2 pair, ~1 lane each + serialized checks, staff immediately
after step 4 lands. Step 6 quotient/a=0-carry and step 7
class-field: named-theory-field vs formalisation is the Tier-1/
LTS decision (Jason D4 territory), price separately. Step 11
witness linkage: most expensive per-field block, venue/kernel-cost
decision before building, t10 first (+9.54, 9442 records), accept
on t12. Step 12 concrete certs: order t10, C13, t11, t12 by margin.
Step 10ii full explicit-formula formalisation: research-scale,
Jason direction only; default is 10i named lemma + tier label.

## Ceilings (unchanged)

Paid STRONG t9 only; t10/t11/t12/C13 numeric-only,
`delta_paid=0 poitou_owed=1 grh=1`; WEAK `delta_class<=B` is the
only conclusion this lane can ever pay; BDF08 Thm 5.1 unconditional
de-conditions nothing until steps 4–13 pass conjunctively per field.

RESULT swarm112_delta_next paid_strong=t9_only_1of11 numeric_only=t10_B5_d64_+9.544615,t11_B4_d32_+3.777349,t12_B2_d8_+2.183851_inclS,C13_B8_d512_+8.647360 tier0=step3_done_step2_partial_journal_step1_P1-P6_unratified next_cheapest=parent_ratify_P1-P6_then_step4plus5_PoitouLinkage_lean_statement_only_200-280lines_abstract_ClS_no_SClassGroup_def price=~3_light_lanes+1_serialized_check_zero_GHA_CAS_Jason acceptance=EXIT0_standard_axioms_no_sorry_fieldcount_labels_unchanged delta_paid=0 poitou_owed=1
EXIT:0

## Friction footer

- Trouble: Tier 0 step 1 has been "one parent decision sheet" since
  swarm110 while step 3 (f-regularity) and further pricing sheets
  (this one) keep landing around it — the cheapest step is gated on
  the one artefact no swarm lane can produce. Rule: status reports
  name "P1–P6 ratification owed (parent)" as a blocking item with
  the same prominence as a running slot, until the line exists;
  no fourth Poitou pricing/audit sheet before it.
- Trouble: statement-only files in this lane have repeatedly
  over-claimed in docstrings (`PoitouBDDFHyp` body links neither K
  nor deltaClass; `bddf_poitou_lemma.lean` stale GRH header), so a
  new linkage file risks inheriting the habit. Rule: header tier
  label + per-field `-- owed: step <n>` comments are acceptance
  criteria, not style; reviewer greps docstring claims against
  field list.
- Measure: next delta artefact is the ratification line, then
  `PoitouLinkage.lean` with quoted check RESULT/EXIT; 0 further
  delta_next/pricing sheets until one of those lands.
