# Status — R1_H2

Single source of truth. Update on every material change; README/plan.md
link here and never contradict it. Working rules: `agents.md`.
Labelled hypotheses: `OBLIGATIONS.md`. External references:
`REFERENCES.md`.

- **Exact statement:** H2 as in `README.md` / `lab/tree/R1.lean`:
  for all x y n, 2≤x → 2≤y → x≠y → 3≤n → Even n →
  repunit x 3 = repunit y n → repunit x 3 = 31 ∨ repunit x 3 = 8191.
  In desk letters: x^2+x+1 = R_{2t}(y), y small base; both known
  Goormaghtigh numbers have odd n, so H2 asserts no solutions.
- **State:** OPEN. Spectral tail unconditional (hg proved); finite
  curves Branch A t∈{6..21} / Branch B t∈{7,13,19}, small-t
  t∈{3,4,5}, assembly wiring and pronic bridge remain. BHV
  hypothesis as quantified is FALSE (Q=0 counterexample, see
  Swarm 4–8 update); pronic19 has an unconditional non-Wieferich
  sequence-level route, bridge unwired. No Left-to-Solve submission.
  Estimate 2026-12-19 ~11:23 PST (judgement, not measured):
  ~45% to complete unconditional H2 proof in repo, ~28% to
  LTS-submittable. Hardest remaining: Selmer ker ≤ t−3 at
  zero-slack Branch A curves + Coleman lead gates, neither tested
  on a real curve yet.
- **Head:** `1c3418e` on origin, plus uncommitted work listed below.
  Pins: Lean v4.34.1, Mathlib `d13f23b7`, openai/math `d8a83e95f278`.
  Submission pin is Lean v4.33.1; do not mix pins.
- **Last verified checks (in-repo logs):**
  `h2_spectral_hg_full.lean` EXIT:0 (`h2_spectral_hg_check.log`):
  `hg_proved : Global Shape.Local`, `t_le_22_unconditional`,
  `t_le_21_unconditional` (log y ≥ 8.2), standard axioms only.
  Spectral tail unconditional on 4∣y, y>2000, y%12∈{0,8}, t≥6.
  `h2_t22_finite.lean` EXIT:0 (`drafts/check_logs_overnight/t22v2.log`):
  branch-A t=22 eliminated in 2000<y≤3640; branch A remainder t∈{6..21}.
  `h2_closed_small_52.lean` EXIT:0
  (`drafts/check_logs_overnight/closed52v4.log`): 33 bases killed,
  19 pronic bases reduced to t%2520=1 (t≥2521), not yet closed
  against t≤22. Adapter v2 / bridge full EXIT:0
  (`drafts/check_logs_overnight/adapterv2.log`, `bridgefull.log`),
  bridge modulo labelled `BridgeInputs`. Adapter logs carry one
  unused-`ring` linter warning; nlinarith uses: adapter 13, v2 3.
  The 798-module hg closure build log is held outside this repo;
  in-repo evidence is `h2_spectral_hg_check.log`.
  A 75-file check-queue run was reported PASS except retired
  `h2_trackB_check` and 3 lab/tree external-module files, but its
  run logs are not in this repo, so that claim is reported, not
  verified here. `h2_check_queue.md` is superseded, to be rewritten.
- **Open obligations:** see `OBLIGATIONS.md` (86 rows extracted
  2026-12-19; rows 87–160 drafted in
  `drafts/obligations_wall_rows.md`, not yet merged; critical rows
  in `drafts/obligations_h2_critical_rows.md`). Critical path:
  Wall 1 Selmer matrices (exporters written + σ-patched, none run
  on a real curve; C7 h_K=1 certified, C13/C19 GRH-conditional),
  Wall 2 Coleman data (bridges checked p=2/3/5 + Branch A two-disk;
  lead gates untested, endgame disk is Weierstrass-residue at p=3),
  Branch A zero-slack ker, small-t, pronic orientation bridge,
  assembly wiring. BHV hypothesis false as stated (Q=0); repair
  Q≠0 designed, not applied; do not cite BHV as discharging pronic.
- **Next action:** serial CAS queue (`drafts/cas_queue_plan.md`):
  bnfcertify C13 (running since ~10:52 PST under timeout 3600,
  expires ~11:52 PST; expiry = ">1h at deg 25", then explicit
  quotient-vs-longer-rerun decision) → C7 Selmer export + verifier
  → Sage Coleman lead-gate route around Weierstrass-residue disk
  → C13 export (269 audit in-script) → C19 quotient certify/export
  → small-t → Branch A t=8 pilot. One heavy CAS job at a time;
  Lean checks serialized, main agent only. Jason decision
  2026-12-19: leave all current work UNCOMMITTED until the two
  walls are finished. No commit, no push, no submission until
  then or new Jason instruction. Jason has no Magma licence
  (2026-12-19); Magma escalation gates are pruned — Stoll σ +
  parity + Mumford sieve is the generator route.
- **Definition of done:** exact statement kernel-checked, no sorry,
  standard axioms only, minimal imports, pushed with detailed
  message and Jason approval, then Left-to-Solve submission.

## Claim discipline
Never write "proved/closed/green" without a check log from this branch. Labelled hypotheses stay labelled in README, plan.md, and Lean structures. GRH-conditional computations are hypotheses, never absorbed.

## Update 2026-12-19 (agents.md + 10-agent swarm, uncommitted)
- `agents.md` created: swarm coding/research/everything besides Lean
  checks with 10 agents, disjoint scopes; Lean checks strictly
  serialized, one at a time, main agent only; update all relevant
  .md files on material changes; minimal Mathlib imports only;
  self-improving loop (observe friction, log trouble, write rule,
  apply in next swarm briefs, measure, keep/revise/prune; friction
  footer in every swarm report).
- Priority audits vs brief (drafts/branchA_landscape.md,
  drafts/branchB_wall1.md, drafts/md_consistency.md,
  drafts/lts_lint_audit.md, drafts/check_env_plan.md,
  drafts/obligations_rows.md): C7/C13/C19 Selmer, bnfcertify,
  root_data, fake-Selmer dims and Assembly v14 data are NOT in this
  repo at `1c3418e`; plan.md still lists Selmer reconnaissance as
  next work. Brief constants 42/39.44/-0.391 do not appear in repo.
- C19 height bound: existing adapter constants at q=7/4 already give
  log y ≤ 35.553 < 36 at t=19 (stronger than brief log y < 42);
  (c,d)=(19,18) is the existing d=c-1 diagonal. Corollary
  `log_y_lt_36_of_t_eq_19` (+ <42 form) inserted into all four
  spectral copies 2026-12-19 and CHECKED EXIT:0 in adapter
  (57s), adapter_v2 (44s), bridge_full (66s), standard axioms
  (drafts/check_20261219_h2_spectral_*.log,
  drafts/check_20261219_c19_axioms.log). The hg_full copy plus its
  unconditional wrappers are UNCHECKED here: hg_full needs the
  798-module closure, not built on this machine. Height bound only; C19 not
  closed. q=1.737 not adopted (hardcoded q=7/4 constants; gain ~0.2).
- R3 leaf split written to
  `reductions/Goormaghtigh.goormaghtigh_conjecture.R1.H2.R3.lean`
  and glue CHECKED EXIT:0 (7s, parent module stubbed with repunit
  + R1.H2 statement from lab/tree/R1.lean; standard axioms;
  drafts/check_20261219_r3_glue.log, _r3_axioms.log). One rewrite
  fix (t+t vs 2*t) was needed. Not checked at submission pin
  v4.33.1 and not submitted.
  H1 tail t≥23 slice, H2 branch A y%12=0 6≤t≤22, H3 branch B
  y%36=20 t∈{7,13,19}, H4 y%4=2 ∨ y≤2000 ∨ t≤5. R1/R2 already
  exist, so R3 is the last reduction slot; no submission without
  Jason approval. Leaf 1 and y≤2000 part of H4 have repo proofs
  that cannot currently be embedded in a single LTS file.
- C7 cert structures in `h2_c7_certs.lean`, CHECKED EXIT:0 (9s,
  no warnings, standard axioms; drafts/check_20261219_h2_c7_certs.log,
  _c7_axioms.log), uninstantiated: five cert structures + finite
  layer (point counts #C7(Fp)=3,4,5,10 for p=2,3,5,7 incl.
  infinity). Two probably-false bridge fields from the draft were
  replaced with consistency fields; basis maximality and unit
  generation remain external obligations, not formalized fields.
- 2612.03209 audit: Pham Hexagon v1 (17 Dec 2026, unrefereed)
  kills even n≥16 conditional on OpenAI Theorem 3.3 plus Hotta
  local bounds; covers C13 (y≤29) and C19 (y≤6) on those
  hypotheses. Theorem 3.3 is not formalized; full formalization
  is not a feasible single-file LTS route. Recommended: specialized
  Map-R leaf for n∈{26,38}, and first check whether the formalized
  cyclic inequality adapts to the D12 cover (margin positive
  n≥24 per Pham remark, unverified).
- Wall 1 reframing: if brief fake dims import as stated, Exact-3
  needs only dim ker ψ ≤ 7 (C13) / ≤ 10 (C19), not ker ψ = 0.
  Normalisation must be pinned on import. C13 has no spectral
  height bound (coefficient negative); sequence C13 data first.
- Check environment: Lean v4.34.1, Mathlib `d13f23b7` cache
  EXIT:0 on this machine; 7 OAI modules fetched at
  `d8a83e95f278` to ~/workspace/oai-lean and built EXIT:0 each.
  `h2_check.sh` added: serialized single-file check with log
  header (head, pins, LEAN_PATH, memory, elapsed, exit).
  hg_full needs the 798-module closure and is not to be attempted
  here without Jason decision.
- Head `1c3418e` is on origin. Jason decision 2026-12-19: leave
  uncommitted until the two walls are finished.

## Walls swarm 2026-12-19 (10 agents, drafts/wall*.md, d12*.md)
- Field data computed exactly (sympy, scripts in drafts):
  C7 disc(g14)=2^24·17·30337082355658157, index 64, integral
  basis 1..z^6,z^7/2..z^12/2, d_K=2^12·17·P, signature (1,6),
  ramified {2,17,P}, 2 totally ramified. Class group NOT computed.
  C13 disc=2^48·269^2·538073·1167482317·3456875449·140841385373621
  fully factored, signature (1,12), irreducible by Newton polygon
  at 2 (totally ramified), index divisible by 2, 269 status open.
  C19 disc=2^72·433·467·22259·393611657377·P51 fully factored,
  signature (1,18), odd index part 1, five odd ramified primes,
  2-adic maximal order open. At most 6 ramified rational primes
  each; brief large-unfactored-cofactor obstruction does not
  apply to these polynomial discriminants.
- Fake/psi reconstruction (drafts/wall1_fake_selmer_reconstruction.md):
  nothing defined in repo; standard Schaefer shape targets
  Cl_{K,S}[2], ker psi=0 strictly weaker than Cl_K[2]=0, D0 anchor
  delta(D0)=-z, N(-z)=4. Brief equivalence ker=0 iff Cl[2]=0
  flagged unproved. Normalisation N0-N6 must be pinned; C7
  calibration protocol given.
- Ker bound routes: unconditional routes 3-8 give kills or
  conditionals only. Most feasible: GRH-conditional Bach/Grenie-
  Molteni presentation bound for Cl_{K,S} 2-rank (presented rank
  <=7/10 suffices, no bnfcertify/saturation). Whether GRH-labelled
  Wall 1 is acceptable is a Jason decision. Shafarevich/GS gives
  <=9/<=10 but tower finiteness unproved at these root discs.
- D12 transfer verdict: NO direct transfer of formalized cyclic
  inequality (Shape square|hex only, slope max 0.7366 < 0.7669
  needed C13, Hotta p=2,3 bounds missing, worst-case beta3).
  Map-R leaf dominates D12 leaf; both conditional.
- Wall 2 designs: Coleman bridge 3 layers, exactly 3 labelled
  fields C1-C3 tied to concrete matrices/series, finite layer
  decide+kernel. Selmer bridge: Mathlib HAS K(S,n) Selmer group
  (RingTheory/DedekindDomain/SelmerGroup.lean) but exact sequence
  and finiteness are TODO there; F2KernelCert projection-identity
  design proves kernel dim upper bound by 3 matrix identities.
  General-t cert draft (drafts/wall2_cert_general_draft.lean.txt,
  404 lines, unchecked): selmerDim=fake+ker, fake+ker<=t-3 slack
  form, no classNumber=1 asserted.
- Assembly plan gates G0-G6 in drafts/wall_assembly_plan.md;
  bnfcertify(bnf,1) quotient variant flagged verify-direction-first.
- PARI/gp 2.15.4 installed 2026-12-19. C7 nfinit confirms sympy:
  disc 2112431718589188788224, index 64, sign (1,6)
  (drafts/pari_20261219_c7_nfinit.log). C7 bnfinit 66ms:
  clgp trivial, 6 fundamental units, reg 530620.53
  (drafts/pari_20261219_c7_bnfinit.log). C7 bnfcertify=1 in 3.8s
  (drafts/pari_20261219_c7_bnfcertify.log): h_K=1 CERTIFIED
  unconditional for C7 field, brief claim now evidenced.
  C13 nfinit 69ms: disc 5131276625031220962583755683685140497929601024
  =2^24*538073*1167482317*3456875449*140841385373621, index
  1101824, sign (1,12); 269 does not divide field disc (index
  prime, unramified). C13 bnfinit 1.1s: clgp trivial, 12 units,
  GRH-conditional (bnfinit default GRH-rigorous) until bnfcertify
  (drafts/pari_20261219_c13_bnfinit.log). If certified, Cl[2]=0
  and Wall 1 C13 collapses to fake-Selmer normalisation + local
  matrices. C19 nfinit 292ms disc=2^36*433*467*22259*393611657377*P51,
  index 262144=2^18, sign (1,18); bnfinit 112.9s clgp trivial,
  18 units, GRH-conditional until bnfcertify
  (drafts/pari_20261219_c19_bnfinit.log). C13 index=2^12*269.
  bnfcertify C13 running main-agent serial CAS.

## Update 2026-12-19 overnight (hg + t22 verified)
- hg closure build 798/798 EXIT:0 (build log outside repo;
  in-repo evidence `h2_spectral_hg_check.log`).
- `h2_spectral_hg_full.lean` CHECKED EXIT:0: `hg_proved`,
  unconditional t≤22 / t≤21 (log y ≥ 8.2), standard axioms only.
- `h2_t22_finite.lean` CHECKED EXIT:0: t=22 branch-A eliminated
  in 2000<y≤3640. Branch A remainder t∈{6..21}.
- Adapter v2 and bridge full CHECKED EXIT:0, bridge modulo
  labelled BridgeInputs.
- R1.H2 still OPEN: branch A t∈{6..21} / branch B t∈{7,13,19}
  finite curves, Zone 3 conditional, BHV labelled, assembly gaps
  (y≤2000 dispatch, t=22 wiring, 19 closed_small_52 pronic bases).

## Swarm 2 2026-12-19
- bnfinit default GRH-rigorous (not heuristic); bnfcertify(bnf,1)
  quotient direction verified: true Cl quotient of computed, so
  trivial computed + quotient-certify => h=1 unconditional.
  drafts/wall1_bnfcertify_semantics.md.
- C7 Selmer pipeline designed: S={2,3,17,P}, dim U_S=18, stacked
  18x18 rank17 ker=<d0> target, D0=-z, pairing local rows B2a.
- Wall2 drafts written unchecked: F2 kernel cert 150 lines,
  Coleman bridge 318 lines (lead_spec c0=0 strengthening noted).
- Branch A t6: disc -2^20*3^11*47*8995391, index96, sign(1,5),
  ramified {2,3,47,8995391}, threshold dim Sel<=3 zero slack.
- closed_small field as stated CANNOT discharge (pronic t>=2521
  vs tail y>2000); restate assembly + pronic_large_t BHV field.
  Coverage otherwise exact. hensel_split module missing.
- EMW D12 constants primary-located, K2 pass, K1 normalization
  corrected C0/R*=3.215, derivation still owed.
- R3 imports 16->10 target, LTS lint clean, header stale.
- Obligations rows 87-160 drafted; Mathlib API inventory drafted.

## Swarm 3 + serialized checks 2026-12-19
- CHECKED EXIT:0: h2_selmer_kernel_cert.lean 4s, h2_coleman_exact3_bridge.lean 4s, h2_bridge_glue.lean 6s, h2_branchB_certs.lean 6s (logs drafts/check_20261219_h2_*.log). Fixes main-agent: Module.finrank, open scoped Matrix, abs_add_le+Ring.Abs import, NormNum.Prime, hCurveNat, noncomputable gPolyInt/Rat, decide counts dropped (stuck).
- C13 pipeline: dim U_S=45, M45 rank42 ker3 target; 269 model-bad unramified audit, enlarged-S variant pre-registered. C19: dim52 M52 rank46 ker6.
- Branch A t8-11 field data factored; 3-ramified t-specific.
- Coleman C7: p=2 outside Sage/BBK, integer rows are mod-2^prec reductions, tail form false as stated (amend tail=y*K,2|K or valuation form), p=3 fallback redesign.
- Rank>=1 witness -z nonsquare primes 29/19/11, J(Q)[2]=0 load-bearing.
- hensel_split fix option A rename, qadic namespace trap, bgk3 missing.

## Swarm 4–8 + serialized checks 2026-12-19 (~11:07–11:26 PST)
Focus instruction (Jason 2026-12-19): all efforts on closing H2,
critical path only; never stop, always a subagent working.
- CHECKED EXIT:0 (serialized, main agent): h2_coleman_p3_bridge.lean
  8s (drafts/check_20261219_h2_coleman_p3_bridge.log; p=3 bridge,
  endgame disk y≡2 mod 9, lead gate v3(c0)=0, labelled C1–C3, no
  Coleman data), h2_assembly_restatement.lean 4s
  (drafts/check_20261219_assembly_restatement.log; restated
  closed_small + pronic_large_t shapes compose, curve_A dispatch
  t≤21 + t22 pieces; fields labelled, not discharged),
  h2_t22_y4096_ext.lean 14s
  (drafts/check_20261219_t22_y4096_ext.log; t=22 branch-A finite
  range y≤3640→y≤4096, 8 new cases; not yet folded into
  h2_t22_finite.lean), h2_coleman_p5_bridge.lean 30s
  (drafts/check_20261219_h2_coleman_p5_bridge.log; p=5 multi-disk
  bridge, 3|t Branch A, two gate types, disk-dependent tail
  factor, labelled C1–C3, no data),
  h2_coleman_branchA_p3_bridge.lean 48s
  (drafts/check_20261219_coleman_branchA_p3_bridge.log; Branch A
  two-disk p=3 bridge, disks (0,0)/(0,−1) rational centres, lead
  gate ¬3∣c1, tail factor y*3, labelled C1–C3, no data).
  Earlier today also EXIT:0: F2 Selmer kernel cert, Coleman p=2
  bridge, bridge glue, general Branch B certs (Swarm 3 above),
  C19 log y<36 corollary, R3 glue (stubbed parent), h2_c7_certs
  uninstantiated interfaces.
- Assembly coverage machine-verified 970/970
  (drafts/closed_small_assembly_script.py, verifier PASS:
  538 frontier + 52 closed52 + 216 mod4 + 162 mod12=4 +
  2 prime-power; 323 literal dispatch cases generated).
  Wiring patch designed (drafts/assembly_wiring_patch.md):
  delete undischargable closed_small, add closed_small_assembly
  + labelled pronic_large_t, curve_A/curve_B_small t≤21,
  t22/log-split discharged inline. Not applied. hensel_split
  rename + h2_check extension patches designed, not applied
  (drafts/hensel_split_fix_patch.md,
  drafts/h2_check_extension_apply.md); hensel rename blocks
  checking pronic general-k bridge and Track B closure.
- BHV: BHVOddLehmerHyp as quantified is FALSE — Q=0
  counterexample (R,Q,ℓ)=(−1,0,15), repair added R≠c·Q but not
  Q≠0 (drafts/bhv_pronic_audit.md). Exact Q≠0 patch designed
  (drafts/bhv_q_repair_patch.md, h2_pronic_complete_bhv.lean:208
  + sole call site :231; concatenated _check copy must be
  regenerated/hand-patched identically), not applied. Pronic19
  does not need BHV: all 19 bases have non-Wieferich p∣2k+1,
  p≤89, already-formalized h2_pronic_universal_non_wieferich
  applies at sequence level. 19 is the count of bases, not an
  exponent (no Φ19/y^19 condition). Bridge is the missing piece:
  general-k closed forms drafted
  (drafts/pronic_general_k_bridge.lean.txt, unchecked, hensel
  blocked); orientation patterns all 134 classified PASS
  (drafts/pronic_orientation_generator.py: 38 k-split, 88 killed
  by class-group u-order, 8 patterns/4 splits survive to collapse
  certificates; u-order kills need a NEW Lean lemma, not in repo;
  correction p=79 not 13 at y=1560). pronic_large_t NOT discharged.
- Wall 1 exporters: drafts/c7_selmer_export.gp (18×18, ker⟨d0⟩
  target), c13 (45×45, ker3, 269 audit + enlarged-S fallback),
  c19 (52×52, ker6, GRH-CONDITIONAL flags),
  selmer_export_general.gp (parametrised t/S/threshold, schema v2,
  omitted model-bad primes exported) — all σ-patched
  (Stoll sigmaPairingMatrix, augmented columns; ambient-only rank
  gate 2t+1 unattainable, toy-verified) and GP parse-fixed
  (main()-wrap, hoisted defs, brace-wrapped helpers;
  definitions-load clean). General exporter validated end-to-end
  on t=3 toy only: kerDim=1, sigma_rank=7/7, cond1=1, g0ok=1.
  NO Selmer matrix computed on any real curve yet. Generic
  verifier drafts/generic_selmer_verifier.py self-test PASS
  (35 mutation tests caught); schema v2 only, per-t v1 exports
  fail loudly. User-supplied σ snippet audited, do not paste:
  valuation rows only, unit characters never computed, kernel is
  neither Selmer nor ker σ (drafts/user_sigma_snippet_audit.md);
  idealstar coordinates are a valid independent cross-check
  (t=3 toy: rank 7/7, G0 holds, ~70× cheaper marginal cost),
  nfhilbert pairing stays primary.
- Class groups: C7 h_K=1 CERTIFIED unconditional (bnfcertify=1,
  3.8s). C13/C19 clgp trivial GRH-CONDITIONAL; bnfcertify C13
  running since ~10:52 PST under timeout 3600 (expires ~11:52
  PST, drafts/pari_20261219_c13_bnfcertify.log shows clgp only);
  C19 certify not run, quotient-first queued. At most 6 ramified
  rational primes per Branch B curve; discriminants fully factored.
- Stoll bypass design (drafts/stoll_bypass_design.md): replaces
  generator search, not Coleman; Γ=⟨D0⟩ forced (torsion form
  provably fails, endgame local class = σ(d0)); cond1 ker σ⊆⟨d0⟩
  computable only because σ matrix now in exporters pre-run.
  Cassels–Tate naive matrix identically zero (reciprocity);
  parity cuts search: C13 one extra class forces rank 3, C19
  four extra force rank 6 but 5th still needed for finite index
  (drafts/cassels_tate_target.md, c13/c19_generator_search_design.md).
  MW generator span remains a gate wherever Stoll cond1 fails.
  Jason has no Magma licence (2026-12-19): RankBounds/TwoDescent
  escalation pruned.
- Sage 10.10 INSTALLED and working (conda env python=3.12;
  must run with PATH including ~/miniforge3/envs/sage/bin or gap
  is not found; sage_version import fixed to sage.version).
  Probe PASS (drafts/sage_probe_20261219.log, genus 6 curve
  constructed; Coleman methods live on HyperellipticCurve_padic_field
  after change_ring(Qp), not on QQ curve). Coleman integrals
  computed in probe on scaled monic model (x_desk=4X, W=4^t·V;
  h≠0 model and leading-coeff-4 model both NotImplemented in
  Sage): log D0 vector obtained (probe transcript, rerun to a
  repo log before citing values). Lead gate BLOCKED on method,
  not yet failed: endgame centre P* (y* Hensel R=3, x=1, W=3)
  lies in Weierstrass-residue disk mod 3 (W≡0 mod 3 on whole
  disk); coleman_integrals_on_basis to P* fails under both
  Frobenius (sqrt extension NotImplemented) and teichmuller
  (IndexError) algorithms (drafts/coleman_lead_probe_20261219.log).
  Next: boundary-point / tiny-integral route or subdisk centre;
  v3(c0)=0 neither passed nor failed.
- Branch A: field data t=6..21 complete except t=20 disc
  cofactor C70 composite unsplit (ECM gate, S not yet writable;
  drafts/branchA_t20_pipeline.md) and symbolic c3 (#primes above
  3) for 3|t curves t=6,15,18,21. Pipelines designed t=6,8,9,10,
  11,12,14,15,16,17,18,20,21 (drafts/branchA_t*_pipeline.md):
  threshold dim Sel ≤ t−3, unit bound t−2, ambient unit dim t —
  zero slack everywhere, ker>t−3 or Cl_S[2]≠0 likely kills route
  at that t; this is the main Branch A risk, not matrix size.
  Coleman: 3∤t p=3 two rational-centre disks, lead gate ¬3∣a0;
  3|t p=3 bad reduction, p=5 good, tiny #C(F5), multi-disk
  (t=12 Exact-3-shaped at p=5, t=15 backup p=11 Exact-3).
  Known points exactly (0,0),(0,−1),∞ known at every t
  (drafts/known_points_table.md; false (2,90) on C7 flagged,
  completeness is closure target, not claimed). Small-t:
  t=3 genus2 rank1 p=13 sieve+Coleman design, t=4/t=5 zero-slack
  export designs (ker≤1/≤2). No Branch A/small-t class, Selmer
  or Coleman data computed yet.
- Process: agents.md self-improving loop; ~60 friction footers
  synthesised (drafts/agents_rules_update_1121.md: brief checklists
  verbatim into briefs, repeat footer = brief-template defect;
  27 new rules drafted, agents.md itself not yet updated with
  them). Risk register drafts/h2_risk_register.md. CAS queue
  drafts/cas_queue_plan.md. Everything uncommitted; nothing
  pushed/submitted. H2 OPEN.

## Update 2026-12-19 11:52 PST
- C13 full bnfcertify EXIT:124 timeout 3600s (>1h deg25); C13 GRH-CONDITIONAL. No extension; quotient after C13 export.
- Q1 C7 Selmer export launched serialized timeout1800.
- Bridge_full constA=202/100 EXIT:0; t20 y<1800000, t21 y<12800 Branch A. Sweep cert next.
- C7 Coleman S-centred exact valuation resolves conflict; gate A(2) mod3 !=0 named row + Selmer s=1. t13/19 per-t row empirical.
- Valuation kill EXIT:0.
## Update 2026-12-19 13:05 PST
- t=20/21 Branch A CLOSED modulo assembly wiring: finite
  certificate h2_t20_t21_finite.lean (741 lines, generator
  drafts/gen_t20_t21_finite.py; t20 step 2460 via forcing
  primes 5/41, 19 survivors; t21 step 12, 24 survivors;
  witness primes <=59) CHECKED EXIT:0 in 101s
  (drafts/check_20261219_t20_t21_finite_v5.log). Combined with
  checked constA=202/100 height bounds in bridge_full
  (t20 y<1800000, t21 y<12800, EXIT:0), both curves close once
  wired into curve_A assembly. C70 ECM and degree-41 bnfinit
  are OFF the critical path permanently (parked, not deleted;
  revive only if wiring exposes a bound/interface mismatch).
  Fixes en route: set_option maxRecDepth 8192 scoped to filter
  decides, check requires 0<k (k=0/y=0 was the extra survivor),
  fin_cases for membership rcases, Ring import/omega.
- C7 Selmer export still NOT computed; s=1 not landed. Three
  runs: v1 FAIL beta span v=2 2/6 (valuation filter discarded
  infinity-disk fractional candidates; diagnosis
  drafts/c7_beta_span_diagnosis.md); v2 killed by runtime
  restart mid-beta-stage; v3 Patch A (infinity-disk families,
  fixed square test) TIMEOUT EXIT:124 at 1800s, still span 2/6.
  Root cause now identified as nfhilbert throughput, not
  candidates: thousands of calls, each rebuilding wild-ramified
  local structure at e=13, no precomputed structure accepted
  (drafts/nfhilbert_speed.md). Fast design ready
  (drafts/selmer_local_rows_fast.md): idealstar/ideallog
  coordinates once per generator/candidate + Gram matrix once
  per place, local rows by F2 dot product; export shape
  unchanged, verifier recomputes from exported coords/G.
  Gates: toy t=3 three-mode identical matrix -> C7 calibration
  with legacy spot-checks -> C13 -> C19. Implement + C7 rerun
  is the next CAS job. No matrix/kerDim/sigma-rank/cond1 from
  any run is quotable.
- C13 full bnfcertify EXIT:124 (>1h deg25); C13/C19 remain
  GRH-CONDITIONAL. Quotient certify after C13 export; no
  extension, no silent flag upgrade.
- Coleman C7: S-centred exact valuation v3(F_alpha(P))=m
  resolves probe conflict (survivor centres (3^k-1)/2 converge
  to S=-1/2); closure conditional on Selmer s=1 + one named
  primitive row A(2) mod 3 != 0. Generalisation to C13/C19
  audited (drafts/coleman_gate_general_t.md): Hensel roots
  verified, but dim(Ann) does not imply a row outside
  ker(A(2) mod 3) — per-t row existence empirical until D0
  log/sigma export (plan drafts/sage_logD0_t13_t19_plan.md).
  p=7 Branch B audited and rejected as route (multi-disk,
  slice evaporates; drafts/coleman_p7_branchB_audit.md).
- Valuation-kill Lean EXIT:0. Everything uncommitted; nothing
  pushed/submitted (Jason: leave uncommitted until both walls
  finished). H2 OPEN: Branch A t in {6..18} (t<=18 F(t)<0, no
  spectral height bound; Selmer/Coleman only), Branch B
  t in {7,13,19}, small-t, pronic/assembly wiring.
