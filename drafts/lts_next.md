# LTS next steps for H2 — 2026-12-19 21:50 PST (agent 9/10)

Scope: what to do next on the Left-to-Solve (LTS) bridges for
`Goormaghtigh.goormaghtigh_conjecture.R1.H2`, given the ten bridge
notes in `drafts/lts_*.md` and `drafts/status_2150.md`. No Lean
check, git, or heavy CAS was run for this note. Nothing is
committed, pushed, or submitted; R3 is the last reduction slot and
is spent only on Jason's explicit approval.

## Where LTS stands

- All Selmer data computed: Branch B kerDim 1/2/6 (C7
  unconditional), Branch A t6=3, t8=3, t9=4, t10=2, t11=4, t12=7,
  t14=6, t15=5, t16=3, t17=5, t18=11, all σ full rank cond1=1,
  all under threshold t−3. t6/t8 now unconditional
  (`bnfcertify=1`); t9–t12 certify EXIT:124 @900s, t9 quotient
  pending; C13/C19 and t14–t18 remain GRH-conditional.
- Bridge layer is LTS-shaped: non-spectral bridges have
  Mathlib-only specific imports, zero forbidden tokens
  (`sorry/admit/axiom/native_decide/macro/syntax/elab/attribute/
  #-commands/double-quote`), decide counts 1–5. Sole import
  failure is `h2_spectral_bridge_full.lean` (3 external `OAI.*`
  imports) — spectral stays a labelled leaf, never inlined.
- R3 glue already EXIT:0 (stubbed parent, standard axioms), 312
  lines; keep leaves H1–H4 exactly as stated. Shrinking H2 to
  t≤19 was rejected (t20/21 proof not embeddable: finite cert +
  spectral OAI closure); honesty via header disclosure instead.
- Honest blockers are theory, not packaging: Selmer B1/B2a/B2b/B3,
  Coleman C1/C2 (`shape`/`vanishes`), Stoll cond2 (C7 vacuous,
  C13 first genuine gate), GRH ambient exhaustiveness, pronic
  orientation bridge (BHV false as quantified, Q=0), H4 decide
  budget (~7,766 lines / 1,411 decides naive, ~6× ceiling).

## Next, in order

1. **Freeze leaf shapes before spending R3.** Assembly resting
   point first: repo `curve_A` restated t≤19 (t20/21 height+finite
   dispatch, t22 ext+log split), `closed_small_assembly` +
   labelled `pronic_large_t`, one canonical `pronic19`, named
   equation forms with the checked conversion lemma. Repo-field
   shrink is free; any R3 leaf re-cut is a Jason decision.
2. **First closed curve as calibration artifact.** C7 is the only
   curve with unconditional Selmer + vacuous cond2 + Stage-1 gate
   row; close it end-to-end in one file (Selmer F2 cert: 3
   `decide +kernel` matrix identities + generic finrank theorem;
   GateCert3 shape/vanishes discharged or honestly leafed) and
   measure lines/decides/time. That measurement sizes H2/H3;
   do not estimate packaging before it exists.
3. **Emit Lean-ready JSON for C13/C19/Branch A.** Currently
   log-only except C7. Schema fixes from the Selmer bridge note:
   witness-length mismatch, lossy quadruple, drop large-prime
   primality field, include `kerDimUpper` (iso rows deleted:
   C19/t16/t17 = 7/5/7 vs thresholds 16/13/14 — slack absorbs,
   quote upper, never bare kerDim as exact), exact GRH provenance
   header per curve. Verifier recomputes quadpair/divpoly/iso
   branches; square cert is exporter-asserted until then.
4. **Stoll cond2 halving, C7 validation then C13 gate.** Vacuity
   screen first (rank σ=1 with sigmaD0≠0 ⇒ vacuous); C13 needs
   the Y-halving computation (e=25, N=70/80, depth cap 40,
   calibration asserts, pre-registered PASS/FAIL routing to
   Route B generator search). Blocking dependency: step 3's C13
   JSON so testCoeffs/testLabels match the exporter verbatim.
5. **GRH slack-absorption, not h_K=1.** Need ambient defect
   δ (class half + unit 2-part) ≤ slack per curve. Quotient
   certify pays class half only; unit defect (2-saturation /
   index prime-divisor bound, C7 toy calibration) is the research
   item. Certify cliff is mapped between t8 (success) and t9
   (900s expiry); longer runs are a Jason machine-commitment
   decision, never a silent cap extension. Fallback if GRH
   stands: GRH-conditional H2 labelled in statement/leaf, with
   per-field certification shrinking the conditional surface.
6. **Pronic queue in gate order.** Hensel rename/extension →
   general-k bridge check → BHV Q≠0 repair → u-order abstract
   lemma → one ClassEq split end-to-end (format gate) → bulk 44
   certs + collapse survivors → assembly wiring incl. even-t
   check. Never label it "closed modulo BHV".
7. **H4 decide-compression timing gate.** Batching experiment
   decides single-file vs reduction split for H4 *before* R3
   submission; Coleman bridge dedup is likewise a packaging
   prerequisite (bridge floor ~3,200 lines before per-curve data;
   Branch A F2 data ~130 KB in one file argues per-t reduction).
8. **R3 finish pass (Jason approval gate).** Apply audited import
   minimisation 16→10 and replacement header (credits: Gemini
   Neon High; spectral additionally OpenAI `openai/math` +
   Tariolle — scoped, not copied onto non-spectral files) →
   serialized checks at v4.34.1 then submission pin v4.33.1 →
   axiom scratch check (standard axioms only, no `#` in
   submission bytes) → text lint on exact bytes → duplication
   diff vs R1/R2 leaves → submit. Stop if H2 closes first.
9. **Small-t {3,4,5} and GateCert3 check** slot into the
   serialized Lean queue smallest-first (GateCert3 extraction
   exists in `drafts/gatecert3_lean_ready.md`, unchecked;
   Stage-1 rows `[1,0,…,0]` necessary-not-sufficient, shape/
   vanishes stay theory fields until step 2/4 land).

## Do-not-do

- Do not spend R3, commit, push, or submit without Jason approval.
- Do not inline spectral/OAI, upgrade GRH or iso-row provenance in
  transcription, or quote bare kerDim for C19/t16/t17.
- Do not re-propose H2 leaf shrink to t≤19 (rejected, recorded in
  `drafts/lts_r3_bridge.md`) or placeholder qSet for C7 cond2.
- Do not hand-copy survivor/kernel tables into Lean; generator-
  asserted tables only, schema ships with Lean consumer template.

## Friction footer

- Trouble: ten bridge notes each carry their own "next" list;
  without one ordered queue, agents re-derive sequencing (and
  nearly re-proposed the rejected H2 leaf shrink) every swarm.
- Rule: one `lts_next.md` queue, updated same turn whenever a
  RESULT line changes leaf data status; bridge notes link here
  instead of restating order. Briefs state input form, superseded
  patch, canonical owner, and interim resting point.
- Expected effect: sequencing decided once, measured gates
  (first closed curve, H4 decide timing) precede packaging
  estimates, and no LTS slot is spent on stale leaf shapes.
