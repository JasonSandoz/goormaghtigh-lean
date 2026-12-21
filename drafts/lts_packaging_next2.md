# LTS packaging next2 — theory fields B1/B2/C1/C2 blockers, next steps (swarm69 4/10)

Date: 2026-12-20. Scope: this file only. No Lean, git, or
CAS run by author; **nothing committed/pushed/submitted.**
Successor to `drafts/lts_packaging_v4.md` (swarm54) read
against `drafts/status_2217.md` (swarm68 headline),
`drafts/estimate_rejudge30_20261220.md`,
`drafts/theory_fields_b1_design.md` (swarm56),
`drafts/gatecert3_theory_next.md`, and the immunity/R1
kill sheets. Where this note and v4 differ, this note
wins on what changed since; v4's canonical naming (bare
"B1/B2/C1/C2" banned in LTS-facing text; B2 = B2a+B2b+B3;
C1/C2 must name the spelling in the file) and packaging
rules stand. Standing LTS constraints unchanged: single
self-contained file per PR, no external repo imports;
forbidden sorry/admit/axiom/native_decide/macro/syntax/
elab/attribute, line-initial `#`, any double-quote
character, zero textually incl. comments; CI 30 min /
~7 GB per file; max 3 reductions; R3 keeps H1–H4, last
slot, spent only on Jason's explicit approval. **H2 open.**

## 0. Headline: no theory field discharged; two escape routes dead, one field designed

Deltas since v4, none discharges B1/B2a/B2b/B3/C1/C2:

1. **C7 gate-1 closed** (v4 §1/§4.1 done): verifier PASS
   ok=1 + mutations M1–M4 EXIT:1, bridge gate1 fully
   discharged header-only sha `f9bfe6b5…`, serialized
   Lean + axioms EXIT:0. The landed finite set now has
   no verifier hole; v4's "C7 acceptance
   exporter-asserted" ceiling is retired. Ceilings that
   survive verbatim: C7 vacuity route (`im_eq_pi2Gamma`,
   validation-only q-run), C13 [269] omitted-model-bad-
   prime completeness debt (never gate on `--canonical`),
   exporter-asserted quadpair/divpoly certs, GRH-ambient
   labels, Stage-1 not true-annihilator everywhere.
   Quote the bridge only as f9bfe6b5… + header-only +
   [269]/GRH ceilings; f2709ae3…/dd0514a3… are stale.
2. **B1 has a field type** (`theory_fields_b1_design.md`):
   B1-weak (injection + defect ≤ named budget, separate
   fields, delta a parameter, abstract true ambient, S
   in the statement, no GRH in the type) vs B1-strong
   (exhaustiveness, delta=0 + surjectivity, own field).
   Every B1 mention names strength/curve/S/budget vs
   honest slack B in the same sentence. No Lean instance
   exists yet; certs still omit B1 deliberately.
3. **Immunity is dead as a weakening** (4a/4b/4c):
   immunity (I1)+(I2) ⟺ δ_class = 0 modulo the B1/B2a
   identifications immunity itself needs (ψ=0,
   q = dim Cl_S(K)[2] = δ_class); C13 dim P = 2 = s
   clean projection is the forced no-information
   outcome, not route-alive; Cassels–Tate killed both
   directions. Packaging consequences, binding:
   - v4 §3 B1 / B1-design §3.5 "immunity instead of B1"
     is **struck** as a discharge route. A
     `SigmaImmunity`-style field is δ_class = 0 under a
     weaker-sounding name and must never be shipped as
     a middle state; if such a field is ever written,
     its header states δ_class = 0-strength explicitly.
   - σ/Stoll de-conditioning now has exactly two exits:
     δ = 0 total (δ_class = 0 with δ_unit^hi = 0;
     Jason-gated certify or a new class bound) or
     GRH-conditional ship with the label in-sentence.
     There is no third, cheaper field to design.
4. **R1 literature pack killed on all three prongs**
   (Shafarevich c ≥ 2: no theorem proves c ≥ 2 or even
   c ≥ 1 at C13, c = 1 is a kill not half a shave;
   finiteness thresholds ≈23 unconditional / ≈47–49
   GRH vs root discs 63.48–171.25, insufficient
   everywhere; Hecke/KASH no 2-part-only proof mode,
   do not install). δ_class remains unbounded at all
   eleven GRH-conditional curves; any GS bound is
   conditional on unproved 2-tower finiteness in the
   same sentence, permanently on current knowledge.
   B1-weak discharge via GS therefore ships as a
   conditional leaf, never as de-conditioning.
5. **φ transcription: emitted, not checked.** Generator
   emitted `h2_phi_t10_bridge.lean` (sha `9d857cb2…`,
   --check byte-identical), Lean check OOM EXIT:-9,
   per-row split landed in generator **unrun**, static
   audit + M1–M6 mutation card are prep. Zero checked
   φ bytes; emitted ≠ checked; no φ/t10/δ/GRH claim
   moves. v4 §2's transcription debt is half-paid
   (generator shape exists) and now memory-gated:
   MemAvailable ~433MiB snapshot, heavy gates FAIL
   (2.5GiB GS, 2GiB φ-prototype; 300Mi Lean gate
   nominally cleared but no launch licence vs 5.7GiB
   φ peak; re-read at launch, gate not lowered).
6. **Estimate rejudge30: ~81% unconditional (72–87,
   scored 81.25) / ~55% LTS-submittable (46–60, scored
   55.0)**, judgement, −1.25/−0.75 on rejudge29 (R1 +
   immunity kills; prep priced +0/0). v4's 84.75/57.0
   and status_2217's 82.5/55.75 are both stale; do not
   quote either. δ_class unbounded + theory fields +
   Coleman still cap LTS hardest.

**Verdict: the finite layer is quotable (68 theorems,
gate1 closed both halves); the blockers are exactly
B1/B2a/B2b/B3 + Coleman C1/C2, they are theory not
packaging, and the next packaging work is giving each
remaining field the B1-design treatment — a named,
non-vacuous field type with discharge routes and
ceilings — before any leaf freezes around an implicit
assumption.** A theory field filled by transcription
makes a leaf conditional while looking proved: each
field is either proved in-file or carried explicitly
in the leaf statement.

## 1. B1 (ambient injection/exhaustion) — designed, uninstantiated

State: field type landed (§0.2); B1-strong discharged
unconditionally only at C7/t6/t8 (+ t4/t5 certify-
backed); B1-weak discharged nowhere (δ_unit^hi = 0 at
all eleven GRH curves, δ_class unbounded everywhere;
honest B: t9/t12=2, t11/t18=4, t10/t14=5, t15/t17=7,
t16/C13=8, C19=9 — nominal-slack misread fakes closure
and must not enter any header).

Next, in order:

1. **First instantiation is the φ t10 leaf** (or the
   rank-bound leaf if a δ_class bound lands first):
   carry B1-weak as a labelled field, delta = honest B
   named, S = exporter's S_fin named in header,
   unit-coefficient provenance inside `toTrue`'s
   construction, never definitional. Blocked only by
   the φ memory gate (§0.5), not by design.
2. **Discharge routes, priced honestly:** full
   bnfcertify=1 (B1-strong unconditional; expired caps
   C13 @3600s, t9–t12 @900s are not a plan, longer
   runs are Jason decisions); quotient certify
   (δ_class=0, unattempted at t10, Jason-gated, t9
   diagnostic first); φ + δ_class ≤ B + Slot V
   (B1-weak; GS-sourced bound = conditional on
   unproved 2-tower finiteness in the leaf statement;
   Slot V landed C7/C13/C19, t16 script written not
   run, s=0 identification pre-registered not
   failure); Bruin–Stoll ambient completion (GRH label
   travels; iso rows C19/t16/t17 are partial and do
   not discharge B1). Immunity is **not** on this list
   (§0.3).
3. **Do-not-write:** B1-weak quoted where B1-strong is
   consumed (σ rows, cond2 de-conditioning);
   `ambientGeneratorCoeffs` in an LTS file while B1 is
   absent at that curve; `∃ delta` hiding the budget;
   GRH baked into the field type; a discharge recorded
   wholesale or by neighbour analogy — OBLIGATIONS
   rows split by strength and curve.

## 2. B2a (exported rows = local conditions) — no field type yet; design owed

State: untouched theory; caveats live in Lean header
text and must survive every downstream copy verbatim —
iso rows C19 (1), t16 (2), t17 (2) ALGEBRAIC-B2a (quote
kerDimUpper 7/5/7 vs thresholds 16/13/14, never bare
kerDim), C13 [269] completeness debt (adjudicated, not
discharged; justify under the 269 rule before import).
t10/t11 isoUsed=0 add no B2a debt. Certs omit B2a
deliberately with an OBLIGATIONS row
(`cert_shape_mapping.md`); there is no field type to
copy, so the first transcription could bake row
identification in definitionally — the exact failure
B1-design was written to prevent, one field over.

Next:

1. **B2a design sheet** (mirror of B1-design, swarm-
   staffable, no CAS/Lean): statement shape against
   abstract local-condition data (exported row matrix
   maps to the true local maps at S, kernel = true
   Selmer conditions), S and M in the statement
   ([269]/iso scope: conclusion is exported S/M only
   where those debts stand), separate fields for
   row-exactness vs completeness-at-omitted-primes so
   [269] is a named missing field, not a comment.
2. **Discharge routes to price in that sheet:**
   Dedekind correspondence at p ∤ index + local
   Hilbert-symbol identification (formalisation debt,
   not GRH); iso-row replacement with true rows
   (t16–t18 anchors stale-adverse, iso gates blocking
   cond2 there anyway); [269] justification or S
   enlargement (new field instance, own discharge —
   B1-design §2.4 applies identically).
3. Until the sheet lands, any leaf consuming exported
   rows carries the iso/[269] flags in its header
   verbatim; dropping them silently upgrades the row.

## 3. B2b/B3 (`selmer_dim_eq`, `rank_le_selmer`) — labelled fields, still owed

State: names frozen in `cert_shape_mapping.md`
(`selmer_dim_eq : selmerDim = fakeSelmerDim +
kerPsiDim`, B2b; `rank_le_selmer`, B3, in the SEL cert,
GEN duplicate deleted). Numeric instances are not the
bridge; finite-Lean ker-triviality theorems (incl.
t10/t11) are σ-side identities, not `rank_le_selmer`;
never fill by `decide` on numerics.

Next:

1. **B2b/B3 design sheet** (same treatment): B2b stated
   so kerPsiDim is the true ψ-kernel dimension, not
   the computed one — i.e. B2b consumption names its
   B1 strength (weak suffices for rank-bound with
   delta ≤ B; strong for σ), because with immunity
   dead there is no reading where B2b + slack
   de-conditions a σ row. B3 stated against the true
   Selmer group; the rank-bound close sentence is
   exactly: δ_unit^hi = 0 + δ_class^hi ≤ B + B1-weak +
   B2a + B2b + B3, every conditional hypothesis (GRH,
   2-tower finiteness if GS-sourced) in the same
   sentence, provisional until each field is proved or
   carried.
2. **C7 calibration instance:** at C7, B1-strong +
   class_number=1 make `selmer_dim_eq_of_class` the
   one place B2b/B3 can be proved rather than carried
   first; use it to fix the field spellings before
   they freeze across leaves (superseded C7 hardcoded
   fake=1/ker=0 spelling must not propagate).
3. Slack labels in every header: honest B (§1), never
   nominal.

## 4. C1/C2 (Coleman `annihilator_vanishes` / `series_tail_bounds`) — binding constraint

State: exactly four Stage-1 D0 rows (C7, C13, C19,
t8), **zero promotions / true-Ann assemblies**; t8
basis audit PASS retires the convention shadow only,
promotion steps 3–5 still owed (S1a/S1b/S1c + theory
labels main-supplied → single-row fused cert, full
length-14 row → serialized Lean + axioms,
`drafts/t8_promotion_exec.md`); t8 disposition prep2
landed, nothing checked. `gatecert3_theory_next.md`
gives shape/vanishes steps for t∈{7,13} but Obligation
0 (pin `gateValue` + full row) blocks any discharge
there. C3 `diskOf_spec` travels with C1/C2; GEN/C7
bundled `chabauty_bridge` spelling is superseded —
never resurrect it.

Next, in order:

1. **t8 promotion steps 3–5** — first true-Ann
   template and the Coleman size calibration; until
   one promotion lands end-to-end, H2/H3 file sizes
   are estimates, not measurements (68 theorems / 34s
   measures the finite bridge, not Coleman). Gate:
   α₀-unit or c_e Newton polygon, never j0 patterns;
   Stage-1 rows necessary-not-sufficient; S1a/S1b/S1c
   labelled per curve. Memory gate re-read at launch.
2. **GateCert3 Obligation 0** (pin gateValue/full row)
   before any shape/vanishes discharge at C7/C13;
   C7 first, then C13, C19 later, per that sheet.
3. **C1/C2 field-type sheet** if t8 promotion does not
   itself freeze the spelling: annihilator stated
   against the true Selmer annihilator (consumes B1
   strength by name — a Stage-1/halving annihilator
   is not `annihilator_vanishes`), tail bounds with
   precision budget explicit, no field fillable by
   transcribing a D0 row.
4. **Do-not-write:** any header/STATUS/leaf quoting a
   Stage-1 row, cond2 PASS, or D0 row as "curve /
   Branch A / H2 closed"; Coleman sizes quoted from
   the finite bridge; P₀ gate argued from j0.

## 5. GRH labelling (travels with B1)

Unconditional: C7, t6, t8 (bnfcertify=1), t4/t5
certify-backed (driver `GRH=unknown` is ignorance, not
conditionality). Everything else landed — t10, t11,
t12, t14, C13, C19 — GRH-conditional, said in the same
sentence as any PASS claim and in any importing file
header; φ δ_unit^hi = 0 moves no label; a GS-sourced
δ_class bound adds "conditional on unproved 2-tower
finiteness" permanently on current knowledge. Certify
caps never silently extended; longer runs and the t15
fork (worst-reps diag N=6000–6200 vs full N≥5900 at
cap 2700–3600s) are Jason decisions. Finite cond2
scoreboard unchanged: rows t5/t6/t8/t10/t11/t12/t14/
C13/C19 + C7 vacuous; none t9 (cond1=0), t15 (diag
EXIT:4, not landed, not cond2=0), t16–t18 (iso gates).

## 6. Order from here (LTS-facing slice only)

1. **Design sheets B2a, then B2b/B3** (§2.1, §3.1) —
   swarm-staffable now, no memory/CAS gate; C1/C2
   sheet (§4.3) only if t8 promotion won't freeze it.
2. **φ t10 split emit + serialized check** when the
   memory gate passes at launch minute — first B1-weak
   instantiation (§1.1), M1–M6 mutations binding
   per-mutation, ceilings in-sentence. Emitted ≠
   checked until EXIT:0 + standard axioms.
3. **t8 promotion steps 3–5** (§4.1), then GateCert3
   Obligation 0 → C7 shape/vanishes (§4.2).
4. Assembly W1 glue (copy bodies, don't import; fields
   10→8; `drafts/w1_assembly_prep2.md` current),
   W2 only if import cost priced. H4 decide-compression
   timing + Coleman-bridge dedup before leaf shapes
   freeze; H1 spectral stays a labelled leaf.
5. δ_class: no staffed route except Jason-gated
   certify / quotient-certify test or a new bound;
   Slot V completions (t16 script run main-held) are
   identification, not δ progress. Any bound that
   lands enters packaging only with its hypotheses in
   the leaf statement (§3.1 sentence).
6. R3 finish pass prepared, **not spent**, Jason
   approval gate. **Nothing submitted** at any step.

Acceptance for any theory-field discharge claim:
self-describing artefact (curve, S, field + strength,
budget vs honest B, route); claim sentence names
δ_unit/δ_class status, B, route (rank-bound vs σ),
and every conditional hypothesis in the same sentence;
STATUS/OBLIGATIONS updated in the landing swarm, rows
split per field/curve/strength, never wholesale. A
discharge recorded without strength or budget is a
ceiling-drop defect and reverts to "provisional".

## Friction footer

- Slowed by: v4 went stale in six places at once
  (C7 gate open→closed, B1 undesigned→designed,
  immunity alive→dead, R1 queued→killed, φ
  log-resident→emitted-unchecked, estimate
  84.75/57.0→81.25/55.0), each delta owned by a
  different sheet; v4's friction ask (one canonical
  slot-ordering line, refresh touches ≤2 authority
  sheets) is **still not met** — this refresh diffed
  five. Bridge sha churn (dd0514a3…→f2709ae3…→
  f9bfe6b5…) keeps forcing sha-carrying quotations.
- Guessed: nothing numerical; estimate quoted from
  rejudge30 as judgement, shas/counts/slacks from
  status_2217/B1-design headlines; B2a/B2b/B3/C1/C2
  field spellings explicitly owed (§2–§4), not
  invented here; φ/Coleman checked sizes unmeasured.
- Rule that would help: keep the v4 ask, sharpened
  twice — (a) each landing sheet names the one
  quotable sentence + sha + transcription state
  (log-resident / emitted / Lean-checked), refresh
  sheets quote it instead of re-deriving; (b) every
  theory field gets its design sheet **before** its
  first consumer leaf is staffed (B1 done; B2a/B2b/
  B3/C1/C2 now the queue), and a killed route is
  struck from every sheet that lists it as a discharge
  option in the swarm that kills it (immunity still
  sits in B1-design §3.5 / v4 §3 until folded).
  Measure: next LTS refresh touches ≤2 authority
  sheets, every cited certificate carries a
  transcription state, and no killed route appears
  as a live option anywhere it is cited.
