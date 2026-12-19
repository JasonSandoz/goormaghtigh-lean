# Plan — Goormaghtigh.goormaghtigh_conjecture.R1.H2.R1.H2

Leaf: branch B, `y ≡ 2 (mod 18)`, `t ≥ 7`, `t ≡ 1 (mod 6)`, every
divisor of `t` ≡ 1 (mod 6), `y ≥ 20`, `y-1` nonsquare → no solution of
`x²+x+1 = R_{2t}(y)`. Exact statement in `README.md` /
`lab/tree/R1.H2.R1.lean`. Status: **OPEN** (11 pts). See STATUS.md
(single source of truth) and OBLIGATIONS.md (ledger). Last updated
2026-12-19.

## Done

- [x] Reduction R1.H2.R1 proved (@rickmanelius): all preloaded
  constraints (cube split, Jacobi sets mod 7/13/17, `J(4y+1|241) ≠ -1`,
  `y-1` nonsquare, divisor condition) derived from the equation;
  `main : H1 → H2 → R1.H2` in `lab/tree/R1.H2.R1.lean`.
- [x] `y ≡ 2 (mod 4)` closed for all `t` (`h2_y_mod4_eq2_kill.lean`);
  hence branch-B remainder has `4 ∣ y`, i.e. `y ≡ 20 (mod 36)`
  (assembly glue for this field still owed, OBLIGATIONS row 2).
- [x] Spectral-tail audit (`h2_spectral_tail_audit.md`): q=7/4 cyclic
  inequality numerics + local-jet skeleton verified on paper;
  threshold improved to `t ≤ 22` for `y > 2000`.
- [x] Spectral adapter complete (`h2_spectral_adapter.lean`, 2,743
  lines, compile-checked clean, zero warnings, standard axioms):
  all ten `AdapterInputs` fields discharged.
- [x] **`hg` discharged, tail unconditional** (`d60c4e4`): 798-module
  openai/math closure at pinned rev `d8a83e95f278` built
  (`BUILD_EXIT:0`); `hg_proved`, `t_le_22_unconditional`,
  `t_le_21_unconditional` EXIT:0, standard-3 axioms
  (`h2_spectral_hg_full.lean` + check log). Branch B, `y > 2000`:
  `t ∈ {7, 13, 19}`.
- [x] Branch-B finite range `2000 < y ≤ 3640`, `y % 36 = 20`,
  `t ∈ {7,13,19}`: `no_branchB_finite`, 135 decide arms, EXIT:0
  (`c6bb8af`). t=22 finite v2 (branch A, 27 goals) EXIT:0 same commit.
- [x] Exact3 conditional formalisations checked, standard-3 axioms:
  C7 (`c6bb8af`, unconditional inputs), C13/C19 (`5a76cd3`,
  **GRH-labelled** Selmer inputs). C7 Eisenstein v2 checked EXIT:0
  conditional on labelled `FactorNormInputs` (not critical path).
- [x] Assembly dispatch checked conditional (`f6b381e` v1;
  superseded by v2): `h2_of_remaining : RemainingInputs → H2`
  EXIT:0 (`drafts/h2_r1h2_assembly_v2.lean.txt`, check2 log,
  standard-3), exactly 7 fields `c7/c7_mem/c13/c13_mem/c19/c19_mem`
  + narrowed `closed_small_B` (`y≤2000`, `y%36=20`, `31≤t`,
  `y∉52 ∨ t%2520=1`). Tail/finite/mod-4/closed52 substituted
  directly; `log_3641_ge` and `heq_of_repunit` proved in-file
  standard-3. Closed52 module staged from main-workspace for the
  check, not yet on branch.
- [x] C7 Coleman formal EXIT:0 conditional on labelled
  `C7ColemanInputs` O1–O4 (`drafts/h2_c7_coleman_formal.lean.txt`,
  check2 log, standard-3): corrected `v₂(L)=(1,1,5,2,1,3)`,
  annihilator/disk/integral-points/`no_repunit_fourteen_solution`
  derived; D₀ saturation not required (finite-index absorption).
  Unwired — assembly v2 still takes `c7`/`c7_mem`.
- [x] C7 Selmer cert EXIT:0 (`drafts/h2_c7_selmer_cert.lean.txt`,
  check4 log): `finite_kernel_check` axiom-free, dim/rank=1
  derived conditional on labelled bridge G1–G7. fu audit
  resolved — unit norms/combo as printed; errors were
  `vec2Masks` transcriptions, corrected (dead_end.md).
- [x] Curve reconnaissance: C7 dim Sel=1/rank 1/Sha[2]=0 unconditional,
  Coleman `v₂(L)=(1,1,5,2,1,3)`, annihilator `ω₀+a₄ω₄+ω₅`;
  C13 dim Sel=3 **GRH**, C19 dim Sel=6 **GRH**, Coleman valuations
  computed; full-`V_ann` good-pattern annihilators for C13/C19 via
  local Selmer pairing at 2 (vann_mod2, GRH-inherited) — no MW
  generators / rank determination / 4-descent needed for that step.
- [x] closed52 covering certificates iterated to v4 EXIT:0
  (main-workspace drafts log; 33 FULL bases die, 19 pronic die unless
  `t%2520=1`). Not yet on this branch — see Next 2.
- [x] Import minimization across repo (minimal imports rule);
  serialized-check discipline in place (one Lean check at a time).
- [x] Assembly v6 EXIT:0 conditional 47 fields, v7 EXIT:0
  conditional **44 fields** (standard-3; `drafts/h2_r1h2_assembly_v7_check.log`)
  — **but v7 C13/C19 local-audit/no-GRH labels superseded**:
  quotient bound invalid (below), GRH `ker ψ = 0` restored;
  relabel + serialized recheck owed. Audit
  (`drafts/h2_remaining_inputs_audit.md`): only **18/47** v6
  fields load-bearing (17 after C7 log shrink).
- [x] Repunit alignment stub EXIT:0, standard-3 (main-workspace
  `drafts/h2_repunit_alignment_stub.lean.txt` + check log;
  inlined bodies, statement-shape/glue only, not on branch yet).
- [x] Wave1–2 serialized EXIT:0 (standard-3 where printed):
  assembly v9 **17 fields**, v10 **18 fields** (C13 disk wired,
  +3 pattern restored); C13 disk coeffs; C19 disk coeffs
  (wave2, unwired); C13/C19 affine integral-def standalone
  (**12 vs v9**, unwired into v10); C7 bridge discharge
  (supplies no retained field); C7 tsum affine chunk (wave2).
  Weakened disk **not** checked clean (omega error/`sorryAx`).
- [x] kerψ removal NO-GO both curves; C13 PT detector partial
  GO `Φ(Sel⁽²⁾)=Φ(F)` (companion MW injectivity owed);
  C19 PT detector dead (`ψ≡0`). C7 bridge-data corrections
  recorded (`eisP -12`, additive vec2, etc.). No Lean for
  kerψ/PT/bridge-data computations.
- [x] Wave3: assembly **v11 EXIT:0 conditional 12 fields**
  (standard-3; affine −5 packaging, C19 disk net 0, weakened
  −1; GRH labels preserved); weakened disk **EXIT:0**
  standard-3 (wave2 omega/`sorryAx` superseded), wired v11.
  C7 bridge/inf/vanishes wave3 drafts **errors/`sorryAx`,
  not checked clean**. Level-4 **NO-GO both** (known-point
  saturation/CT/level-2; detector = dual 4-Selmer in `K(i)`,
  infeasible). Leaf OPEN.

## In progress / next

1. **Assembly**: v11 checked EXIT:0 conditional **12 fields**
   (affine/C19-disk/weakened integrated wave3; GRH
   `ker ψ = 0` preserved). Discharge retained fields:
   C7 log pair + `c7_vanishes`, C13/C19 pattern +
   GRH-labelled vanishes (O3+O4b each). Fix C7
   bridge/inf/vanishes wave3 errors before wiring.
   Alignment stub checked (main-workspace); copy to branch /
   real-upstream alignment at final integration.
2. **closed_small_B**: discharged in assembly v5 via spectral
   Sol′ cutoff_31 (STATUS/OBLIGATIONS row 16); piecewise/pronic
   routes fallback only, do not re-attack.
3. **Coleman/Selmer labelled inputs per curve**, order
   C7 → C13 → C19: C7 bridge previous version EXIT:0 (no
   retained field), expanded wave3 bridge/inf/vanishes
   errors owed fixes, tsum affine chunk EXIT:0;
   C13/C19 disk + affine + weakened wired v11;
   `integral_vanishes` GRH-labelled both. Prioritise the
   retained v11/12 fields, not inert provenance. Mathlib lacks
   Jacobians/Selmer/Coleman, so discharge = formalise or keep
   precisely labelled fields with computational certificates;
   no silent absorption.
4. **Remove GRH labels**: label restored narrowed to
   `ker ψ = 0`, `ψ : Cl_K[2] → Q_loc` (⇐ `Cl_K[2] = 0` ⇐ GRH
   `h_K = 1`); quotient bound `dim ker ψ ≤ dim Q_loc` is a
   dead end (kernel vs codomain, dead_end.md), so saturation
   gives fake dim 3/6 only, no unconditional dim/rank bound.
   Removal needs genuinely global `ker ψ`/`Cl_K[2]` input
   (`bnfcertify` futile C13 ~3000yr, hard C19 deg 37, last);
   kerψ routes NO-GO both, C19 PT detector dead (`ψ≡0`),
   C13 PT gives `Φ(Sel)=Φ(F)` but needs MW Φ-injectivity
   companion, level-4 saturation/CT NO-GO both (detector =
   dual 4-Selmer in `K(i)`, infeasible). Until then
   GRH-conditional, does not count.
5. **Final assembly + submission format**: exact `H2`, no sorry,
   standard axioms, minimal imports; single-file Left-to-Solve vs
   798-module closure route TBD, needs Jason approval. Credits:
   @JasonSandoz, Gemini Neon High, @rickmanelius (reduction),
   OpenAI/Tariolle (spectral).

## Risks / open questions

- GRH removal on C19 may be infeasible by `bnfcertify` (deg 37);
  alternatives (4-descent, MW generators, odd-p Chabauty + sieve)
  all still need rank/MW data — see dead_end.md before retrying.
  Quotient bound does not bound `ker ψ`; hypothetical rank
  bound alone would not validate the annihilator pattern.
- Coleman O4 formalisation is the largest formal gap on every curve;
  computational certificates exist but are not Lean proofs.
- Pronic `t≥2521` remainder: BHV-repaired route is conditional on a
  labelled hypothesis; formalizing BHV itself infeasible.
- Composite-`t` pullback does not exist in general — not needed here
  (branch B tail leaves only prime `t`), do not assume it elsewhere.
- Submission/push rule (Jason, 2026-12-18): push only after
  confirmed proof/disproof with valid Lean checks; local detailed
  commits meanwhile; never stall waiting for permission.

## Living log

- 2026-12-18 (overnight): C7 field deg 13 h=1, `bnfcertify=1`
  unconditional, unit rank 6. Bridge-B dispatch y≡20 mod36,
  t∈{7,13,19}; finite 2000<y≤3640 candidates killed mod-p p≤29
  (Python then; Lean since checked, `c6bb8af`). Correction:
  "all y≤2000 closed" is piecewise/unassembled — 52-base gap;
  BHV hypothesis as formalized false (Q=0), repair drafted.
- 2026-12-19: C7 dim Sel^(2)=1 unconditional (PARI), rank=1,
  Sha[2]=0. Exact-3 GO. C13 h=1 GRH-conditional, certify timed out
  1176s, logdisc 105.25. C19 bnfinit inconclusive under load,
  logdisc ~190; sequence last.
- 2026-12-19: **hg proved** (`d60c4e4`), tail unconditional.
  Serialized checks `c6bb8af` (finite/t22/Eisenstein/C7 exact3
  conditional), `5a76cd3` (C13/C19 exact3 conditional, GRH),
  `f6b381e` (assembly conditional) all EXIT:0, standard-3 axioms
  where printed. C7 Coleman valuations corrected (1,1,5,2,1,3).
  vann_mod2: C13/C19 full-annihilator patterns computed,
  GRH-inherited. closed52 v4 EXIT:0 in main-workspace drafts
  (v2 OOM/errors, v3 EXIT:1); not on branch, pronic t≥2521 owed.
  Leaf remains OPEN; remaining obligations OBLIGATIONS.md rows 2–12.
- 2026-12-19 (later): **assembly v2 EXIT:0 conditional** on
  `RemainingInputs` 7 fields (`c7/c13/c19` + `_mem` each,
  narrowed `closed_small_B`); `log_3641_ge` + `heq_of_repunit`
  proved standard-3. **C7 Coleman formal EXIT:0 conditional**
  on labelled `C7ColemanInputs`, corrected `v₂(L)=(1,1,5,2,1,3)`.
  **C7 Selmer cert EXIT:0**, finite kernel check axiom-free,
  fu audit resolved (vec2Masks transcription errors corrected).
  All three drafts + check logs copied into branch `drafts/`;
  stale "unchecked/recheck owed" headers superseded by logs.
  Leaf remains OPEN (C13/C19 GRH, closed_small_B narrowed but
  open, C7 labelled bridges unwired); local commit only, no push.

- 2026-12-19 (assembly v3 wave): closed52 on branch EXIT:0; assembly v3 C7-wired EXIT:0 standard-3 (mod4 NormNum.Prime import fix); C13/C19 Coleman formal EXIT:0 conditional GRH-labelled; closed_small_B spectral Sol′ route identified (cutoff_31), piecewise fallback audited. Leaf OPEN.

- 2026-12-19 v5: hg_v2 Sol' cutoff_31 EXIT:0; assembly v4/v5 EXIT:0; closed_small_B discharged, remaining 51 labelled Coleman/Selmer fields.
- 2026-12-19 correction wave: assembly v6 EXIT:0 47 fields,
  v7 EXIT:0 conditional 44 fields standard-3 **but labels
  superseded** — quotient bound dead end (`dim ker ψ ≤ dim Q_loc`
  invalid), C13/C19 GRH `ker ψ = 0` label restored, `dim/rank
  ≤ 6/12` unconditional retracted. RemainingInputs audit:
  18/47 load-bearing. Alignment stub EXIT:0 standard-3
  (main-workspace, inlined bodies). Leaf OPEN.

- 2026-12-19 wave1–2: assembly v9 EXIT:0 conditional **17
  fields**, v10 EXIT:0 conditional **18 fields** (C13 disk
  wired −2 +3 pattern); C13/C19 disk coeffs EXIT:0 (C19
  wave2, unwired); affine integral-def EXIT:0 standalone
  (**12 vs v9**, integration into v10 owed — current count
  18); C7 bridge EXIT:0 (no retained field), tsum affine
  EXIT:0 wave2; weakened disk NOT clean (omega/`sorryAx`).
  kerψ NO-GO both; C13 PT `Φ(Sel)=Φ(F)` partial, C19 PT
  dead `ψ≡0`; bridge-data corrections (`eisP -12` etc.).
  Leaf OPEN, GRH `ker ψ=0` stands.

- 2026-12-19 wave3: assembly v11 EXIT:0 conditional **12
  fields** standard-3 (18→12: affine −5 packaging, C19 disk
  net 0 explicit `d`, weakened −1 `c13_ann_c1_even` deleted;
  retained C7 3 + C13 5 + C19 4, GRH `ker ψ=0` preserved);
  weakened disk EXIT:0 standard-3 (wave2 superseded), wired.
  C7 bridge (21 errors), log-inf (14 + `sorryAx`), vanishes
  cert (5 + `sorryAx`) wave3 NOT checked clean — fix +
  serialized recheck owed, no retained C7 field discharged.
  Level-4 NO-GO both curves (saturation/CT/level-2 abstract
  countermodels; dual 4-Selmer in `K(i)` deg 50/74
  infeasible, `2^k,k≥3` invisible). Leaf OPEN.

- 2026-12-19 wave4: C7 bridge/inf/vanishes **EXIT:0**
  (inf/vanishes standard-3, wave3 errors superseded);
  assembly **v12 EXIT:0 conditional 13 fields** standard-3
  (C7 log pair + merged vanishes derived about defined
  `c7L`; retained C7 4 data/cert + C13 5 + C19 4, GRH
  verbatim — 12→13 is content down, not up). C7 root_data
  **101 errors** (`maxErrors` cap), NOT checked clean —
  fix + serialized recheck is the C7 critical path, then
  `c7_vanishes_cert` V1–V3. C19 PT star **GO**
  `Φ(Sel⁽²⁾)=Φ(F)` (β=fu1 unit detector, mode (A)
  eliminated both curves; mode (B)/Φ-injectivity open).
  Blocker synthesis: Wall 1 GRH-strength annihilator
  (C13/C19) + Wall 2 Coleman/Selmer formalisation (all
  curves; sole C7 blocker); synthesis mode-(A)-open
  superseded by PT star. Leaf OPEN, GRH `ker ψ=0` stands,
  no push/submission.

- 2026-12-19 C19 PT audit + analytic `h_K`: PT audit
  **PASS** (`drafts/h2_c19_pt_audit.md`, EXIT:0 96.6 s) —
  star `Φ(Sel⁽²⁾)=Φ(F)` and detector `ψ≡0` reconciled
  (fake `F`⊂ isotropic `L₂` blind inside `L₂`; units meet
  `L₂` in `F`, pair rank 12 with `L₂/F`; `(λ₀,β)₂=−1`
  independently certified). Mode (A) closed modulo
  labelled inputs; mode (B)/Φ-injectivity, `dim Sel⁽²⁾=
  6+dim Cl_K[2]`, GRH `ker ψ=0` all stand. Analytic
  `h_K·R_K/R(U)<2` **NO-GO both curves**
  (`drafts/h2_analytic_hk.md/.py/.out`): numerically
  `Q≈1` but no `(σ,α)` window (Euler tail vs `log 2`
  budget at small `σ`; 86–94% of `Z(σ)` + minorant
  excess over budget at `σ≥1.2`; `lfunzeros` overflow,
  AFE `~10²⁵/10⁴⁵`), and `Q<2` alone ⇏ `h_K=1`/
  `Cl_K[2]=0`/`ker ψ`/pattern. **Remove analytic route
  from swarm allocation** absent note §7 ingredients;
  Wall-1 effort stays on `ker ψ`/`Φ`/certification,
  Wall-2 Coleman/Selmer formalisation unchanged.
  Leaf OPEN, no push/submission.

- 2026-12-19 waves5–8: C7 root_data **EXIT:0
  standard-3 wave8** (101→22→72→3→0 errors, cite
  wave8 log only); assembly **v13 EXIT:0 conditional
  10 fields standard-3** (13→10 genuine deletion of
  `c7_root`/`c7_inf_lin`/`c7_inf_cub`; retained C7 1
  `c7_vanishes_cert` V1–V3 no GRH + C13 5 + C19 4 GRH
  verbatim; v13 notes root_data caveat superseded).
  PT detector cert **EXIT:0 wave6** (empty log; wave5
  errors superseded): `Φ(Sel)=Φ(F)`, `e₀∉Φ(Sel)` from
  `decide` `1=Fᵀ*S+T*A` modulo `PTDetectorInputs`
  supplier checklist (1)–(7), all labelled. C13/C19
  vanishes cert **EXIT:0 standard-3 wave5**: V1/V2
  formal + V3a mod-4 (mode A dead) + V3b exact lift
  (mode B, GRH-strength). Next: supply C7 V1–V3,
  instantiate PT checklist, wire both certs (10→3
  literal = bundling, quote sub-obligations). PT audit
  **PASS**, analytic `h_K` **NO-GO** (above) stand.
  Leaf OPEN, GRH `ker ψ=0` in V3b, no push/submission.

- 2026-12-19 FINAL v14: assembly **v14 EXIT:0 conditional**
  (wave9 log, standard-3, defProp warnings only; commit
  `5699602`), PT + vanishes certs wired. Literal 10→3 =
  bundling, **34 atomic props** (C7 5 / C13 15 / C19 14);
  GRH label mode-B only (`modeB_lift_of_ann_mod_four`
  per curve). Exhaustive blocker = **two walls**:
  Wall 1 mode-(B) Φ-injectivity (C13/C19, GRH-strength,
  all known attacks dead/infeasible, `h2_blocker_final.md`);
  Wall 2 Coleman/Selmer formalisation (all curves, sole
  C7 blocker). Allocation only to Wall-2 supplier work
  (C7 V1–V3, V1/V2, PT checklist (1)–(7), Φ→Coleman
  bridge) or genuinely new Wall-1 theory; no retry of
  dead_end.md routes. Leaf OPEN, no push/submission.
