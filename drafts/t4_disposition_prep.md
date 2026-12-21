# t4 B1×B2 disposition prep — decision form, options priced (swarm71 8/10)

Date: 2026-12-20. Scope: this file only. No Lean/git/CAS run
by author; nothing committed/pushed/submitted. Prep only:
main picks and records the disposition; no swarm agent picks.
Prices are judgement estimates of main/swarm/Lean-slot cost,
not measurements, and move no counts: t4 not closed, no
promotion, no true-annihilator assembly, H2 open. Ceiling:
"t4 cond2 vacuous (verified, v3), bridge emit 68→69 designed
not landed, S1a/S1c + Coleman labelled/owed".

Sources (sha256 author-recomputed): `drafts/cond2_rollout_t4t5.md`
§1 (`dd401382…b20b`, vacuity verification),
`drafts/t4_bridge_emit_design.md` (`fd48a88c…649`, swarm70,
68→69 selmer-only emit), `drafts/theory_fields_b1_design.md`
(`e66cfcb5…ce48`, B1 strengths/routes/acceptance),
`drafts/b2a_field_design.md` (`1cba4047…992`, swarm70,
B2a-ker vs B2a-rows), `drafts/b2b_b3_field_design.md`
(`94073bdf…535`, swarm70, B2b-upper/exact, B3-bound),
`drafts/lts_packaging_v4.md` (`b30efd1b…8f`, bare
"B1/B2/C1/C2" banned LTS-facing; B2 = B2a+B2b+B3),
`drafts/t8_disposition_prep2.md` (`d4d0ab15…1b1`, the
(a)/(b)×(i)/(ii) option shapes priced there for t8 — shapes
reused, prices re-derived for t4, not copied).

## 0. t4 pins the disposition rests on

- Selmer v3 full-basis export `drafts/t4_selmer_fast_v3.json`
  sha256 `5303c364…8818`; RESULT: rank=13, kerDim=1 =
  threshold=1, slack=0, kerDimUpper=1, kerEqD0=1,
  sigma_rank=9/9, cond1=1, g0ok=1, isoUsed=0, depUsed=0,
  certifyMode=2/certifyResult=1 (external log
  `pari_20261219_t4_certify2.log`), clgp=[1,[],[]].
  Verifier PASS 0 errors / 1 warning (quadpair
  square-in-extension exporter-asserted — carried in every
  claim sentence), `t4_v3_verify.log` VERIFY_EXIT:0.
  Quote v3 only; v2 σ was ⟨d0⟩-only by construction.
- cond2 vacuous: kerSigmaDim=0, rank σ=1,
  sigmaD0=[0,0,0,0,0,0,1,0,1]≠0, im σ={0,σ(D0)}=π₂(Γ),
  exclusion set 2¹−2=0, tag `im_eq_pi2Gamma`. No q-export
  exists or is to be created; no halving/disk/N question.
  S1b not applicable (vacuity route, as at C7); S1a/S1c
  identification + Coleman assembly remain labelled/owed.
- Bridge emit designed, not landed: +1 theorem
  `cond2_t4_im_eq_pi2Gamma` (68→69), selmer-only generator
  path, no shape/cond1/ker_sigma quintet. The disposition
  below is owed at whichever gate first quotes t4 beyond
  finite data (emit header, S1 wiring, or assembly
  corollary) — main names that gate in the form (§3).

## 1. What B1 and B2 decompose into at t4

**B1 (ambient exhaustiveness).** t4 is certify-backed:
B1 design sheet lists "t4/t5 certify-backed" under full
bnfcertify=1, the only unconditional B1-strong discharge
route on record (C7/t6/t8 the other instances). So the t4
instance, if recorded, is **B1-strong, δ=0, S = exporter's
S_fin=[2,3,23,282809], unconditional** — never B1-weak
with δ=0, never GRH in the type. What certify does *not*
discharge: S1a/S1c identification, Coleman, B2a-rows
(pairing identification), the quadpair warning. A B1
sentence that reads as discharging those is a defect.

**B2 = B2a + B2b + B3** (packaging v4; bare "B2" banned
LTS-facing, so the form in §3 has no bare-B2 line):

- **B2a-ker** (ker M = preimage of true Selmer condition):
  isoUsed=0/depUsed=0, so no iso-completion soundness debt;
  kerDim=kerDimUpper=1. Consumed only if a rank-bound /
  fake-Selmer-dim consumer quotes kerDim=1 as a true bound.
- **B2a-rows** (exported rows/pairings are the true local
  maps/Hilbert pairings): this is what the σ route consumes
  via S1a, and vacuity does **not** remove it — the emitted
  theorem is about the finite σ columns; identifying
  sigmaD0_4 with σ(D0) in the true pairing is S1a/B2a-rows
  labelled work. isoUsed=0 removes the iso-row sub-debt
  only; soundness/completeness of the exported rows as
  true local conditions is not discharged by certify,
  transcription, or Gram calibration.
- **B2b** (`selmer_dim_eq` family): B2b-upper
  (selmerDim ≤ kerDimUpper + kerPsiBound) is rank-bound
  route; B2b-exact (selmerDim = fakeDim + kerPsiDim) only
  for exact-dimension consumers. The t4 σ/Coleman route
  consumes neither unless main routes t4 through a
  rank-bound consumer instead/additionally — applicability
  is main's call, recorded explicitly. Note slack=0:
  a B2b-upper instance at t4 has zero budget headroom
  (kerPsiBound must be 0 to stay ≤ threshold), so fielding
  B2b-upper here is a stronger claim than at slack>0
  curves; price/risk below reflects that.
- **B3** (`rank_le_selmer`, B3-bound form): descent, no
  discharge route in Mathlib at pin; labelled permanently
  on current knowledge, never `decide` on numerics
  (at t4 `1≤1`-shaped arithmetic is not descent). Consumed
  only by a rank-bound consumer, same applicability call
  as B2b.

## 2. Options priced (B1 × B2)

Cost units: main-minutes (only main supplies label text),
swarm slots (drafting/citation-check), serialized Lean
slots (main-only), CAS (none under any option — landed
v3 row needs no re-export; no halving exists to run), and
downstream label debt carried into emit header / S1 wiring
/ assembly corollary / LTS packaging. All pairings remain
recordable; pricing is not a pick.

### B1-(a): not-owed at t4, citing design sheet + certify pin

- Main: ~10–25 min. One header paragraph: curve t4,
  B1-strong, δ=0, route full bnfcertify=1
  (certifyMode/Result 2/1, log named), S=[2,3,23,282809],
  unconditional, S1a/S1c+Coleman+B2a-rows still owed,
  quadpair warning carried (design sheet §6 acceptance
  shape; missing strength/S/δ = ceiling-drop defect).
  Cheaper than t8's (a) only because the emit design
  already pins every value the paragraph cites.
- Swarm: 0 slots beyond citation-check folded into emit
  prep. Lean: 0 extra (rides emit header). CAS: 0.
- Downstream debt: none machine-visible; conditionality
  rests on pinned citation. Template scope must be marked
  certify-curves-only (C7/t4/t5/t6/t8 shape); GRH curves
  cannot copy (B1-weak, δ_class unbounded).
- Risk priced: audit rejects citation-as-disposition →
  retrofit = B1-(b) cost then, plus re-check of any text
  quoting t4. Reversible, not free after template spread.

### B1-(b): labelled field + OBLIGATIONS row

- Main: ~40–80 min. Field text per design sheet §2
  (injection + defect separate fields, delta a parameter,
  abstract true ambient, S in statement, no GRH in type,
  B1-strong its own field), final names pinned (sheet's
  `AmbientInjection`/`AmbientExhausts` are guessed
  vocabulary), OBLIGATIONS row drafted.
- Swarm: 1 drafting slot; main owns final wording.
  Lean: 0 extra if field rides the emit/S1 file;
  +1 serialized slot only if checked standalone first.
  CAS: 0.
- Downstream debt: leaf conditional on B1 in statement
  until in-Lean discharge (none exists); assembly
  corollary + quotable sentences carry the label. First
  B1 field instance would land at t4 (vacuity leaf)
  rather than a σ-prototype/rank-bound leaf — recorded
  override; B1-strong shape does not pre-pay any
  B1-weak instance elsewhere.
- Benefit priced: machine-visible conditionality, no
  audit-retrofit risk.

### B2-(i): name B2 parts at t4 with OBLIGATIONS row(s)

- Main: ~25–50 min for text rows (B2a-ker/B2a-rows status
  sentences + B2b/B3 applicability + row(s)), now that
  swarm70 design sheets give each part a strength name.
  If B2b/B3 (or B2a) become carried fields: +field text
  each (~20–40 min each), leaf conditional on them,
  discharge is theory work not priced here. Fielding
  B2b-upper at slack=0 additionally requires main to state
  kerPsiBound=0 explicitly — do not let a generic
  budget parameter imply headroom t4 does not have.
- Swarm: 1 drafting slot. Lean: 0 extra text-only;
  fields ride the consuming file's check. CAS: 0.
- Downstream: explicit status per part; no silent-drop
  surface at LTS packaging (decomposition owed there
  regardless — (i) pays it now, pins in hand). B2a-rows
  row is the one part with live content at t4 even under
  the σ route; naming it here prevents S1a wiring from
  silently absorbing it unnamed.

### B2-(ii): not-applicable at t4, with reason, per part

- Main: ~15–30 min, *only* in decomposed form: B2a-ker
  N/A-if-no-rank-bound-consumer (isoUsed=0, kerDimUpper=
  kerDim=1 pins named); B2a-rows **cannot** be bare N/A
  under the σ route — either absorbed-by-S1a stated in
  one sentence or residue named (that sentence is the
  cost); B2b/B3 N/A-for-this-leaf iff σ/Coleman route is
  the recorded consumer, scoped to t4, remaining owed
  globally for rank-bound leaves/LTS. Bare "B2 N/A" fails.
- Swarm: 0–1 citation-check slot. Lean/CAS: 0.
- Risk priced: assembly later routes t4 through a
  rank-bound consumer → B2 re-opens at (i) cost, at
  slack=0 with no budget slack to absorb kerPsiBound>0.
  Record must name the consumer assumption so drift
  re-triggers.

### Pairing totals (judgement, main-minutes / extra slots)

| pairing | main | swarm | Lean extra | label debt in leaf |
|---|---|---|---|---|
| (a)+(ii) cheapest | ~25–55 | 0–1 | 0 | none beyond S1a/S1c/Coleman |
| (a)+(i) | ~35–75 | 1 | 0 | B2 parts if fielded |
| (b)+(ii) | ~55–110 | 1 | 0–1 | B1 |
| (b)+(i) most conservative | ~65–130+ | 1–2 | 0–1 | B1 + B2 parts if fielded |

No pairing blocks on CAS, certify re-runs, halving, or
Jason decisions; scarce resource is main-minutes for label
text. Cheapest honest batching: decide in the same sitting
as the emit-header/S1 label text, reusing the §0 pins;
splitting re-pays pin re-verification. t4-specific note:
because cond2 is vacuous and the emit is +1 theorem, the
disposition text is proportionally the largest remaining
t4 paperwork item — under-pricing it as "vacuous curve,
no labels" is exactly the failure this form exists to
prevent (B2a-rows/S1a survive vacuity).

## 3. Decision form for main (gate artefact — fill, paste into consuming header)

```
t4 B1xB2 disposition — recorded by main, date: ______
Gate where this lands (emit header / S1 wiring / assembly): ______
Pins re-verified at recording: Selmer v3 sha 5303c364…8818 [ ]
  bridge sha / theorem count at gate: ______  drift = STOP [ ]

B1:  [ ] (a) not-owed, citation paragraph (strength B1-strong,
         δ=0, S=[2,3,23,282809], certify 2/1 log named,
         S1a/S1c+Coleman+B2a-rows still owed, quadpair warning)
     [ ] (b) labelled field: name ______  OBLIGATIONS row ______
     Template scope: certify-curves-only marked [ ]

B2a-ker:  [ ] named row ______  [ ] N/A, no rank-bound consumer,
          pins isoUsed=0/depUsed=0/kerDimUpper=1 stated
B2a-rows: [ ] absorbed by S1a (sentence: ______)
          [ ] residue named / row ______  [ ] fielded: ______
B2b:      [ ] upper fielded (kerPsiBound=0 stated, slack=0) ______
          [ ] exact fielded ______  [ ] N/A-for-t4, σ route, scoped
B3:       [ ] bound fielded ______  [ ] N/A-for-t4, σ route, scoped
Consumer assumption recorded (σ/Coleman vs rank-bound): ______
Pairing accepted: (a|b)+(i|ii) ______  main-minutes spent: ______
```

Exit criterion: nothing owed is silence — every line above
filled or explicitly scoped N/A with reason + pins. A label
that cannot be stated exactly pauses the consuming gate
(finite vacuity data remains valid finite data); logged
outcome, not silent deferral. Nothing committed/pushed/
submitted without Jason approval.

## Friction footer

- Trouble: t4's vacuity invites "no halving, no labels"
  shorthand, but B2a-rows/S1a identification survives
  vacuity (finite σ columns ≠ true pairing) and slack=0
  makes a fielded B2b-upper a zero-budget claim unlike
  slack>0 neighbours. Rule applied: priced B2 by part
  (ker/rows, upper/exact, bound) with the slack=0 and
  vacuity caveats inside the option text, not footnotes.
  Expected effect: main's pick cannot accidentally field
  a generic-budget B2b or bare-N/A B2a-rows.
- Trouble: t8 prep2 pricing is the nearest template and
  copying its numbers would misprice t4 (emit already
  designed, +1 theorem, S1b N/A, no prod/diag question).
  Rule applied: reused (a)/(b)×(i)/(ii) shapes only,
  re-derived minutes from t4 pins, said so in Sources.
  Expected effect: pairing totals are t4-honest and the
  form batches with the emit sitting.
- Trouble: swarm70 B2a/B2b design sheets landed after
  packaging v4's B2=B2a+B2b+B3 naming; older t4 text
  ("THEORY-BRIDGE-B2a/B2b/B3" exporter flags) predates
  the strength names. Rule applied: form uses only
  B2a-ker/B2a-rows/B2b-upper/B2b-exact/B3-bound, no bare
  B2 line. Expected effect: LTS-legal names from the
  first recording, nothing to rename at packaging.
- Guessed: all minute/slot prices (judgement, no measured
  label-drafting anchor). Measured by author: sha256 of
  sources + Selmer JSON. Inherited: vacuity, pins, emit
  shape, strengths, ceilings; stale on next landing
  touching certify pins, S, bridge sha/count, or B2 naming.
