# STATUS apply sheet — 2026-12-19 11:26 PST

Exact text for main agent to apply to `STATUS.md` only.
Supersedes the STATUS.md portion of `drafts/status_update_1117.md`
(that draft was never applied; STATUS.md still ends at Swarm 3).
Apply §1 replacements first, then append §2 verbatim at end of file.
Nothing here is applied yet. Claim discipline: "CHECKED" only with
named log EXIT:0; scripts written ≠ run; toy run ≠ Branch A/B run;
GRH-conditional stays labelled; H2 remains OPEN; everything
uncommitted until both walls finished (Jason decision 2026-12-19).
Do not upgrade any item below beyond its evidence.

---

## 1. STATUS.md header replacements (exact old → new)

### 1a. State (lines 13–15)

Old:
```markdown
- **State:** OPEN. Spectral tail unconditional (hg proved); finite
  curves, assembly wiring, Zone 3 and BHV labelled hypotheses remain.
  No Left-to-Solve submission.
```
New:
```markdown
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
```

### 1b. Open obligations (lines 40–45)

Old:
```markdown
- **Open obligations:** see `OBLIGATIONS.md` (86 rows extracted
  2026-12-19). Critical path: BridgeInputs wiring
  (`closed_small` y≤2000 assembly, `curve_A` t∈{6..21} with t=22
  wiring, `curve_B` t∈{7,13,19}, `closed_small_t` Zone 3),
  BHV labelled hypothesis, Wall 1 (2-Selmer/ker ψ data for
  C7/C13/C19 — not in repo at `1c3418e`), Wall 2 (Coleman/Selmer
  bridge formalisation; no Mathlib Jacobian/Coleman/2-descent).
```
New:
```markdown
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
```

### 1c. Next action (lines 46–50)

Old:
```markdown
- **Next action:** finish the two walls (Wall 1: C13/C19
  2-Selmer/ker psi data or bound; Wall 2: Coleman/Selmer bridge
  formalisation). Jason decision 2026-12-19: leave all current
  work UNCOMMITTED until the two walls are finished. No commit,
  no push, no submission until then or new Jason instruction.
```
New:
```markdown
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
```

---

## 2. STATUS.md — append at end of file (exact text)

```markdown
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
```

---

## 3. Do-not-write list (claim discipline)

- No Selmer dimension as computed (all ker values are targets);
  t=3 toy exporter run is plumbing validation only.
- No unconditional C13/C19 h_K=1 (GRH-conditional until certify).
- No Coleman lead gate passed or failed (method-blocked at P*).
- No pronic/assembly closed; BHV not repaired in Lean yet.
- No Branch A ker, rank, or Coleman data (designs only).
- % figures only as labelled estimate with date.
- Sage log D0 values only after rerun into a repo log.

## 4. Verification after applying

- `grep -n "Swarm 4" STATUS.md` finds the appended section once.
- Header State/Open obligations/Next action match §1 verbatim;
  no remaining "BHV labelled hypotheses remain" in header.
- plan.md/README.md pronic + Sage wording still stale after this
  sheet (separate apply; drafts/status_update_1117.md §§2–3 are
  the starting text, updated for Sage-installed/Magma-no).
- OBLIGATIONS.md rows for BHV Q=0, σ exporters, Sage lead-gate
  block, Magma-pruned still owed same turn.

## Friction footer
- Slowed by: STATUS.md never received the 11:17 draft, so this
  sheet had to supersede rather than append; in-flight states
  (bnfcertify expiry 11:52, Sage lead-gate method) will stale
  within the hour.
- Guessed: nothing factual; % estimate carried from main-agent
  11:23 message, labelled as estimate in §1a.
- Rule that would help: status apply sheets name the last
  integrated STATUS section and expiry time of in-flight jobs;
  main agent applies or explicitly defers same turn, so the next
  sheet is a delta, not a supersession.
