# GateCert3 shape/vanishes — exact next proof steps given cond2 C7/C13 rows

Date: 2026-12-19. H2 swarm6 8/10, disjoint scope: this file
only. No Lean check, no git, no heavy CAS by author; main
agent serializes Lean, one heavy CAS at a time. Nothing
committed/pushed/submitted without Jason approval.

Inputs read: `drafts/gatecert3_lean_ready.md`,
`drafts/gatecert3_check_plan.md`,
`drafts/coleman_gate_lean_draft.md`,
`drafts/coleman_gate_general_t.md`,
`drafts/coleman_true_ann_plan.md`,
`drafts/stoll_bypass_design.md` (obligations S1a/S1b/S1c),
`drafts/stoll_cond2_c7_design.md`,
`drafts/stoll_cond2_c13_design.md`,
`drafts/cond2_vacuity_screen.md`, `drafts/status_2217.md`,
Stage-1 exports `drafts/coleman_t{7,13}_p3_logD0_export.json`,
cond2 exports/logs below. This file discharges nothing; it
is the ordered obligation list the next proof/CAS/Lean
briefs execute against.

## 0. Landed state this plan consumes (quote, do not upgrade)

- **Finite GateCert3 checked EXIT:0**
  (`drafts/check_20261219_gatecert3_v3.log`, 3s): structure,
  assembly `no_curve_sol_of_gate3`, gate/root/margin finite
  checks, Stage-1 row instantiations `gateCert7/13/19` with
  row `[1,0,…,0]`, `A(2)=1`. `shape` and `vanishes` are
  still labelled theory fields taken as arguments. Green
  finite layer ≠ any curve closed.
- **C7 cond2: vacuous + validation run PASS.** Proof-side
  tag `im_eq_pi2Gamma`: s=1, kerSigmaDim=0, rank σ=1,
  `sigmaD0=e₁₁≠0`, `im σ={0,e₁₁}=π₂(Γ)`, q not needed for
  the inclusion (C7 design §2). Validation artefact
  `drafts/stoll_q_c7_export.json`,
  `drafts/stoll_q_c7_validation_20261219.log`:
  `RESULT stoll_q t=7 s=1 cond2=1 tag=q_computed_validation
  depth=1 |Y|=4 N=90/100 stable=1 constancy=mod8 calib=1
  GRH=0` + `EXIT:0`. Tag stays
  `q_computed_validation` / `VALIDATION-ONLY-NOT-C7-GATE`;
  the proof consumes `im_eq_pi2Gamma`, never this Y as a
  C7 obligation (S1b not applicable at C7).
- **C13 cond2: first real gate, computed PASS (GRH-labelled).**
  `drafts/stoll_q_c13_export.json`,
  `drafts/stoll_q_c13_20261219_n170.log`:
  `RESULT stoll_q t=13 s=2 cond2=1 tag=q_computed depth=1
  |Y|=4 N=170/180 stable=1 constancy=mod8 calib=1 GRH=1
  isoUsed=0` + `EXIT:0`. Preceding N=130 run
  (`drafts/stoll_q_c13_20261219.log`) is `EXIT:4`, trust
  floor violated (`min_abs_prec=57 < T=60`), rerun whole
  tree at N=170 per ladder — that FAIL log is evidence,
  keep it, do not quote N=130 numbers. Export facts:
  kerSigmaDim=0, rankSigma=2, `|im σ|=4`,
  `π₂(Γ)={0,sigmaD0}`, `cond2_excluded_in_Y=[]`,
  `excluded=[]`, acceptance all true, calibration pass,
  Newton cert e=25 f=1, constancy at mod 8 over reps
  y=4,12,20,28. Ambient/class/units remain
  **GRH-CONDITIONAL** (bnfcertify full+quotient EXIT:124
  @3600s; no rerun without Jason machine commitment).
- **Cond1 both curves:** `cond1=1`, kerSigmaDim=0 (σ
  injective, stronger than `ker σ⊆⟨d0⟩`), `g0ok=1`,
  isoUsed=0. C7 unconditional (bnfcertify=1); C13 GRH label
  travels into `vanishes` (§3, V6).
- **Stage-1 rows both curves:** Sage 10.10 prec 10 guard 8,
  gate row index 0, `A_hol(2) mod 3 = A_full(2) mod 3 = 1`,
  `ortho_mod_ok=true`, minor rows [0,1] cols [0,1]
  det_mod=1. Full 2g coeffs mod 3^10: C7
  `[1,0,0,0,0,0,0,0,0,0,0,45792]`, C13
  `[1,0,…,0,19476]` (length 24). Provenance string in both
  exports: Stage-1 D0-only, necessary-not-sufficient,
  saturation NOT certified. Cond2 landing is what promotes
  D0-orthogonality to slice-vanishing — via §3, not by
  relabelling the export.
- **C19 is not in this plan's discharge set:** no cond2 row
  (s=6, isoUsed=1), GRH-conditional. `gateCert19` stays
  Stage-1 until its own cond2 + iso-row replacement land.
  Do not template C7/C13 conclusions to C19.

## 1. Obligation 0 (blocking, decide before any discharge): pin `gateValue` and the full row

Two mismatches must be resolved on paper first; every
later step depends on the resolution, and discharging
`shape`/`vanishes` against different proxies would be a
silent non-proof.

1. **Full 2g row vs holomorphic truncation.** The exported
   annihilator row is length 2g in basis
   `ω_i=y^i dy/W, i=0..2g-1` (Sage factor `2·4^(i+1-t)`, a
   3-adic unit); GateCert3's `row` is its holomorphic
   truncation `[1,0,…,0]` (length g). `ω_0` alone does
   **not** annihilate `log D0` — orthogonality uses the
   last coefficient (45792 / 19476 mod 3^10). Therefore:
   - Define α_t as the full de Rham row
     `α = ω_0 + c_t·ω_{2g-1}`, `c_t∈Z_3` exact (V1 below),
     in the stated basis with the Sage unit factor carried
     explicitly. `A_full(y)=1+c_t·y^{2g-1}`.
   - `shape` is a statement about the local series of
     `F_α` at S for this α. It is compatible with the
     checked finite gate because
     `b0 ≡ 2·A_full(2) ≡ 2·A_hol(2) = 2 (mod 3)`
     (`c_t≡0 mod 3` in both exports: 45792, 19476 both
     divisible by 3 — verify from exact c_t, V1, not from
     the mod-3^10 print alone), and the `3K` tail in
     `shape` absorbs the difference. Write this congruence
     chain explicitly; if exact c_t ≢ 0 mod 3, the checked
     row must be replaced by the full-row `A_full(2)` gate
     and the finite check rerun — do not absorb a unit
     discrepancy into K.
   - Alternative (only if main agent prefers): restate
     GateCert3 `row` as the full 2g row with
     `row_length=2g`. That is a structure change + serialized
     recheck, not a transcription. Default: keep checked
     structure, carry α_t in the discharge header.
2. **Integer proxy pin.** `gateValue : CurveSol t → ℤ` is
   currently abstract supplied data; the Coleman value
   `F_α(P)∈Q_3` is not an integer. Before discharge, pin
   one definition under which both fields are simultaneously
   meaningful, e.g. (main agent chooses, record choice in
   OBLIGATIONS):
   - (a) Restate `shape`/`vanishes` over `Q_3`/`Z_3`
     (`F_α(P)=W·u`, `u∈Z_3`, `u≡2 mod 3`; `F_α(P)=0`) and
     redo assembly in that ring — cleanest mathematically,
     largest Lean change, needs PadicInt import decision
     (minimal-import rule: name the exact modules).
   - (b) Keep ℤ proxy with an explicit scaling/rounding
     definition and prove both fields for that definition.
     A proxy defined only up to the two fields' conclusions
     is circular and forbidden.
   Until pinned, all steps below are stated for `F_α(P)`
   itself; they transfer to (a) verbatim and to (b) only
   through the pinned definition.

## 2. `shape` — exact next proof steps (uniform t∈{7,13}, then C19 later)

Notation pins: `g_t(y)=4R_{2t}(y)-3=W²`, `W=2x+1`,
`S=(r,-1/2)`, `r∈Z_3`, `r≡2 mod 3`, uniformizer `w=W`,
endgame `y%36=20 ⇒ y≡2 mod 9`, `W≡0 mod 3`, `m=v_3(W)≥1`.

- **S1. Hensel root.** From checked finite facts
  `g_t(2)%3=0`, `g_t'(2)%3=1` (`gate_root_t7/t13`), cite
  Hensel for unique `r∈Z_3`, `g_t(r)=0`, `r≡2 mod 3`,
  `g_t'(r)` a unit, `g_t'(r)≡1 mod 3`. Labelled theory
  (no PadicInt formalisation unless route 1.2(a) chosen);
  record exported `root_mod_3_12` (55487 / 448697) and
  `gprime_mod9` (1 / 7) as consistency data only — mod 3
  is all that is consumed.
- **S2. Formal inversion / series integrality.** Write
  `y=Y(w²)`, `Y∈Z_3[[u]]` by formal inversion at the simple
  root (`Y(0)=r`, `Y'(0)=1/g_t'(r)`), hence for
  `α=A_full(y)dy/W`:
  `F_α = b0·w + Σ_{k≥1} b_{2k} w^{2k+1}/(2k+1)`,
  `b_{2k}∈Z_3` all k, `b0=2A_full(r)/g_t'(r)`.
  This step must be written for the full A_full (§1.1),
  including why non-holomorphicity at ∞ is irrelevant
  locally at S (A_full is a polynomial; α is analytic on
  the S-disk). No step may quote the truncation's series.
- **S3. Leading congruence.** `b0 ≡ 2·A_full(2) ≡ 2 (mod 3)`
  using `r≡2 mod 3`, `g_t'(r)≡1 mod 3`, exact `c_t≡0 mod 3`
  (V1), and checked gate `¬3∣evalCoeffs row 2`. Conclude
  b0 is a 3-adic unit. This is the only place the finite
  gate enters `shape`.
- **S4. Basepoint.** `F_α(S)=0` with the same normalisation
  as V5: Coleman integral based so that
  `F_α(P)=⟨α, log[P-∞]⟩` and `[S-∞]` is 2-torsion, hence
  log zero. State the basepoint identity once, cite it in
  both S4 and V5; two different normalisations = gap.
- **S5. Margin / tail.** For endgame P, `m=v_3(W)≥1`
  (from `y%36=20` + curve equation; write the derivation,
  do not assume `W≡0 mod 3` from the congruence alone
  without the equation step). Tail term k has valuation
  `≥(2k+1)m - v_3(2k+1) ≥ m+1` by checked
  `margin_not_dvd` (`3^{2k}∤2k+1`, k≥1) — cite the checked
  lemma, do not reprove. Hence `F_α(P)/W = b0 + 3T`,
  `T∈Z_3`, i.e. `shape`'s factor form under §1.2 pin, and
  `v_3(F_α(P))=m` exactly. Convergence on the disk
  (`|w|_3<1`) stated, not hand-waved.
- **Acceptance for shape:** a written discharge (paper
  proof in repo, or Lean under 1.2(a)) covering S1–S5 for
  t=7 and t=13 with α_t exact, referencing checked finite
  lemmas by name. Sage series numerics are not a shape
  discharge. Shape is curve-uniform: C19 reuses S1–S5 once
  its α_19/cond2 exist; no separate C19 series work.

## 3. `vanishes` — exact next proof steps (C7 first, then C13)

Chain: exact α annihilates `log D0` (V1) + Stoll cond1/cond2
⇒ rational endgame `i(P)` in saturation of `⟨D0⟩` (V2–V4)
⇒ `F_α(P)=0` (V5). Labels V6, Lean consumption V7.

- **V0. Independent q-verifier PASS (do first, light).**
  Run `drafts/stoll_q_verifier.py` on both cond2 exports;
  acceptance is verifier-recomputed inclusion from
  Y + sigmaMatrix (C13: Y∩im σ⊆{0,sigmaD0},
  excluded empty; C7: `im_eq_pi2Gamma` recomputed from
  stollSigma, validation Y checked as validation only),
  mutation tests green, exit 0, log saved. RESULT booleans
  in the halving logs are reports, not certificates —
  no `vanishes` step consumes cond2 before V0 passes.
  If verifier and export disagree, stop: plumbing fix,
  rerun, do not proceed on the RESULT line.
- **V1. Exact α_t lift (precision-to-exactness, per t).**
  From the Stage-1 export: one linear equation
  `⟨α, log D0⟩=0` over Q_3 in 2g unknowns, pivot column
  2g-1 with scaled log entry a unit (C7 last log entry 61,
  scaling exponent -1; C13 last entry 2304=3²·256, scaling
  exponent -2 — i.e. unit after the exported scaling;
  re-derive, do not trust this parenthesis). Hence exact
  solution `α_t=ω_0+c_t·ω_{2g-1}`, `c_t∈Z_3` uniquely
  determined, `c_t mod 3^10` = 45792 / 19476 as exported,
  in particular `c_t≡0 mod 3` (feeds S3). Write the pivot/
  unit argument explicitly with basis factor
  `2·4^(i+1-t)` accounted; `ortho_mod_ok` + minor det=1 are
  the finite shadows, not the proof. If the pivot is not a
  unit after scaling, α_t existence with `a_0=1` fails as
  stated — stop and re-choose the gate row combination
  (φ|Ann test, general-t draft §3), do not lower precision
  claims silently.
- **V2. Cond1 finite evidence.** Transcribe (generator, never
  hand-copy) sigmaMatrix/sigmaD0 per curve — C7 15×1
  column e₁₁; C13 27×2 from `stoll_q_c13_export.json`
  sigma block — and finite-check kerSigmaDim=0,
  sigmaD0≠0, d0Coords consistency. Label S1a: identification
  of pairing coordinates with `J(Q_2)/2J(Q_2)` via δ_2
  (bridge B2a) — same labelled input cond1 already
  consumes; cond2 adds none here.
- **V3. Cond2 finite evidence, two constructors.**
  `Cond2Evidence := ImEqPi2Gamma | QSetInclusion`
  (C7 design §5). C7 instantiates `ImEqPi2Gamma` (V2 data
  alone: colspace={0,sigmaD0}); **no qSet field, no
  placeholder Y**. C13 instantiates `QSetInclusion`:
  qSet=Y (4 vectors length 27 from export), finite
  membership check `Y∩colspace(sigmaMatrix)⊆{0,sigmaD0}`
  by decide/F2KernelCert projection identities,
  generator-transcribed. Label S1b for C13 only:
  `Y⊇q(i(X)+Γ)` rests on halving completeness + Cor 3.2
  constancy (exported constancy_at_mod=8, reps 4,12,20,28,
  N=170/180 stability, trust floor T=60, depth 1<cap 40,
  per-node doubling asserts, `J(Q_2)[2]=0` Newton cert
  e=25) — each cited from the export header/flags, none
  recomputed by the finite check. C7 S1b: explicitly
  not-applicable, with vacuity criterion recorded.
- **V4. Stoll Thm 2.1 application (S1c, labelled).**
  Γ=⟨D0⟩, X={y≡4 mod 8} (Branch B slice y%36=20 lands in
  X — write this inclusion), cond1 (V2) + cond2 (V3)
  ⇒ every rational endgame P has `i(P)∈Γ̄` saturation of
  ⟨D0⟩. Cite Thm 2.1 form used (torsion-Γ form is
  inapplicable; endgame class = σ(d0), G0 cross-check
  `pairVec4MinusTheta=sigmaD0` / calibration vec_i_P =
  sigmaD0 in both exports). Conclusion is saturation
  membership, **not** disk-empty and not `i(P)∈Γ` on the
  nose.
- **V5. Saturation ⇒ vanishing.** From V4: ∃n≠0, m∈Z with
  `n·i(P)=m·D0` in J(Q) (state saturation definition used).
  Apply log (Q_3-vector-space valued, torsion kernel) and
  pair with α_t: `n·F_α(P)=m·⟨α_t,log D0⟩=0` by V1, using
  basepoint identity S4 (`F_α(P)=⟨α,log[P-∞]⟩`). n≠0 in
  char 0 ⇒ `F_α(P)=0`, i.e. `vanishes` under §1.2 pin.
  No MW generators, no saturation index, no 3-saturation
  question enters — if a draft of V5 needs one, it has
  left the Stoll route; stop and re-brief.
- **V6. Provenance labels (travel with the field).**
  C7: unconditional (bnfcertify=1, isoUsed=0, GRH=0);
  labels S1a + S1c only. C13: labels S1a + S1b + S1c +
  **GRH-CONDITIONAL ambient** (exported kernel ⊇ true
  Selmer direction must be stated: Route A robustness
  needs ambient exhaustive + local conditions necessary;
  GRH failure shrinking the ambient is the dangerous
  direction — write which direction is consumed, per
  true-ann plan §4). C13 `vanishes` is never quoted
  without the GRH label until δ≤slack GRH removal or
  another unconditional ambient argument lands; certify
  reruns are closed (EXIT:124 ×2, Jason decision to reopen).
- **V7. Lean consumption (main, serialized).** Fuse into
  one labelled field `annihilator_vanishes_of_stoll`
  consuming V2/V3 finite checks + V1 ortho finite shadow
  (ortho_mod at stated precision, exactness labelled V1),
  doc comment citing Thm 2.1, Γ=⟨D0⟩, saturation ⇒
  vanishing, per-curve tag (`im_eq_pi2Gamma` C7 /
  `q_computed` C13) and GRH label C13. Minimal imports
  only, generator-transcribed matrices, serialized check
  EXIT:0 + axioms scratch (standard only). Order: C7
  end-to-end first (unconditional calibration artefact),
  then C13 instantiation of the same structure. A checked
  V7 with S1a/S1b/S1c still labelled is progress, not
  closure — STATUS wording per §4.

## 4. Order of execution and do-not-write list

1. V0 q-verifier on C7+C13 exports (light, unblocks all).
2. §1 decisions (full-row α_t notation; proxy pin (a)/(b))
   recorded in OBLIGATIONS.md by main agent.
3. V1 exact-lift writeup t=7,13 (feeds S3 and V5).
4. S1–S5 shape writeup uniform t∈{7,13}.
5. V2–V6 vanishes writeup C7, then C13 (+GRH label).
6. V7 Lean fused field C7 → serialized check → C13.
7. Only then: C19 cond2 (s=6, iso-row replacement first)
   reusing S1–S5/V1–V7 shapes; Branch A analogues are
   separate disks/primes, not templated from here.

Do not write, at any intermediate stage: "C7/C13 closed"
(until shape+vanishes both discharged under §1 pin and
checked), "GateCert3 closes H3", "cond2 PASS ⇒ vanishes"
(skips V0–V5), "Stage-1 row is true-Ann" unqualified
(slice-vanishing via Stoll is the statement), "C13
unconditional", or any % bump from cond2 alone. Correct
interim wording: "cond2 computed PASS C7 (vacuous,
validation Y) and C13 (q_computed, GRH-labelled), depth 1
|Y|=4 both; GateCert3 finite layer EXIT:0; shape/vanishes
discharge steps V0–V7/S1–S5 in
drafts/gatecert3_theory_next.md."

## Friction footer

- Trouble: cond2 landing (C7 validation + C13 real, both
  depth 1 |Y|=4) postdates status_2217.md, which still
  prices C13 halving as unmeasured/EXIT:124 GP calibration
  — the live cond2 facts had to be read from the export
  JSONs/logs directly, and the N=130 EXIT:4 trust-floor
  log sits next to the N=170 PASS log with near-identical
  names. Second trouble: GateCert3's checked row is a
  holomorphic truncation while orthogonality lives in the
  full 2g row, and `gateValue`'s integer proxy is unpinned
  — both invisible if briefs only say "shape/vanishes
  remain".
- Guessed: nothing numeric; all RESULT/export values quoted
  from files read this turn. Judgement calls: §1.2(a) vs
  (b) left to main agent with (a) recommended; V0 before
  V1 ordering; C7-before-C13 Lean order.
- Rule: every theory-discharge brief states, up front,
  (i) exact row (full vs truncation, basis, pivot unit),
  (ii) proxy/normalisation pin shared by shape and
  vanishes, (iii) cond2 tag per curve
  (`im_eq_pi2Gamma` / `q_computed_validation` /
  `q_computed`) with verifier status, (iv) GRH/iso labels
  travelling into the field. A discharge that cannot fill
  these four lines is not ready to staff.
