# STATUS / plan / README update draft — 2026-12-19 11:17 PST

Exact text for main agent to apply. Nothing here is applied yet.
Claim discipline: "CHECKED" only with named log EXIT:0; scripts
written ≠ run; GRH-conditional stays labelled; H2 remains OPEN;
everything uncommitted until both walls finished (Jason decision
2026-12-19). Do not upgrade any item below beyond its evidence.

---

## 1. STATUS.md — append at end of file (exact text)

```markdown
## Swarm 4-6 + serialized checks 2026-12-19 (~11:07-11:17 PST)
Focus instruction (Jason 2026-12-19): all efforts on closing H2,
critical path only; never stop, always a subagent working.
- CHECKED EXIT:0 (serialized, main agent): h2_coleman_p3_bridge.lean
  8s (drafts/check_20261219_h2_coleman_p3_bridge.log; p=3 Coleman
  bridge, endgame disk y=2 mod 9, lead gate v3(c0)=0, labelled
  C1-C3, no Coleman data supplied), h2_assembly_restatement.lean
  4s (drafts/check_20261219_assembly_restatement.log; restated
  closed_small assembly + pronic_large_t shapes compose, curve_A
  dispatch t<=21 + t22 pieces; fields labelled, not discharged),
  h2_t22_y4096_ext.lean 14s
  (drafts/check_20261219_t22_y4096_ext.log; branch-A t=22 finite
  range extended y<=3640 to y<=4096, 8 new cases, smallest killing
  primes re-verified; not yet folded into h2_t22_finite.lean),
  h2_coleman_p5_bridge.lean 30s
  (drafts/check_20261219_h2_coleman_p5_bridge.log; p=5 multi-disk
  bridge for 3|t Branch A t in {6,9,12,15,18,21}, two gate types,
  disk-dependent tail factor, labelled C1-C3, no data supplied).
- Selmer export scripts WRITTEN, NOT RUN (CAS queue): 
  drafts/c7_selmer_export.gp (18x18, rank17/ker<d0> target,
  assertions + JSON in verifier schema; verifier
  drafts/c7_selmer_export_verifier.py self-test PASS),
  drafts/c13_selmer_export.gp (45x45, ker3 target, 269 audit stage
  with enlarged-S fallback), drafts/c19_selmer_export.gp (52x52,
  ker6 target, GRH-CONDITIONAL flags), drafts/selmer_export_general.gp
  (parametrised t/S/threshold for Branch A/B reuse, omitted
  model-bad primes exported). No Selmer matrix has been computed
  yet. Stoll design (below) requires a sigmaPairingMatrix added
  to exporters BEFORE they run.
- bnfcertify C13 still running (started ~10:52 PST,
  drafts/pari_20261219_c13_bnfcertify.log shows clgp trivial only);
  C13/C19 class group + units remain GRH-CONDITIONAL until
  certify/quotient-certify returns. C7 h_K=1 certified (above).
  Serial CAS queue: bnfcertify C13 -> C7 Selmer export -> verifier
  -> C13 export (269 resolved in-script) -> C19 certify/export ->
  small-t t=3/4/5 certify -> Branch A batch easiest first.
  One heavy CAS job at a time.
- Sage NOT installed yet: first conda attempt failed (python=3.14
  pin conflict); retry in python=3.12 env running. Coleman p=3
  lead gate v3(c0)=0 for C7 is therefore untested; scripts
  drafts/sage_coleman_c7_script.py and
  drafts/sage_coleman_general_script.py are probe-ready
  (pure-Python self-tests PASS, Sage API unverified).
- Branch A field data complete t=6..21
  (drafts/branchA_t*_field_data.md) except t=20 discriminant
  cofactor unsplit; pattern 3 ramified iff 3|t. t=17 disc
  2^64*P25*P38, ramified only {2,P25,P38}. Pipeline
  generalization (drafts/branchA_pipeline_generalization.md):
  Selmer generalizes verbatim, threshold dim Sel<=t-3, ZERO-SLACK
  prior is main risk (ambient unit dim t is 3 above threshold);
  ker>t-3 or Cl_S[2]!=0 at any t likely kills route there.
  Coleman p=3 only for 3∤t; for 3|t (6,9,12,15,18,21) p=3 is bad
  reduction and p=5 is good with #C(F5)=4,7,3,5,5,6
  (drafts/coleman_alt_prime_3divt.md); t=12 Exact-3-shaped at p=5.
  Per-t pipelines drafted t=6 (threshold 3, zero slack), t=8
  (28x28, threshold 5, p=3 disks (0,0)/(0,2) rational centres).
  No Branch A class/Selmer/Coleman data computed yet.
- BHV audit (drafts/bhv_pronic_audit.md): BHVOddLehmerHyp as
  quantified is FALSE (Q=0 counterexample (R,Q,l)=(-1,0,15);
  earlier repair added R!=cQ but not Q!=0). One-line repair Q!=0
  specified in drafts/bhv_q_repair_patch.md, not yet applied or
  rechecked. Pronic19 does not need BHV: all 19 bases have a
  small non-Wieferich prime <=89 dividing 2k+1, so formalized
  unconditional h2_pronic_universal_non_wieferich applies at
  sequence level. Missing piece is the bridge (H2 solution at
  pronic y, odd t, to sequence statement); "pronic closed modulo
  BHV" overstates — sequence-level only, unwired to pronic_large_t.
  Bridge design drafts/pronic_bridge_design.md: general-k closed
  forms hold all k; orientation dispatch is the real work
  (134 mixed patterns, ~48 per-base certificates estimated).
- Assembly: coverage machine-verified 970/970
  (drafts/closed_small_assembly_script.py: 538 frontier + 52
  closed52 + 216 mod4 + 162 mod12=4 + 2 prime-power; 323 literal
  dispatch cases generated). Wiring patch specified exact
  (drafts/assembly_wiring_patch.md): delete undischargable
  closed_small, add closed_small_assembly + labelled
  pronic_large_t, curve_A/curve_B_small t<=21, t22 discharged
  inline (y<=4096 checked + log split). Not yet applied;
  hensel_split rename patch specified
  (drafts/hensel_split_fix_patch.md), not yet applied.
- Generator/Stoll/Cassels-Tate designs: annihilator rows need a
  finite-index subgroup, not MW basis; "Coleman log of Selmer
  basis" is a category error at p=3 (drafts/mw_generators_rank_gt1.md).
  Parity (mod labelled CT2): C13 s=3 => r in {1,3}, one extra
  class forces r=3; C19 s=6 => r in {2,4,6}; naive CT matrix is
  identically zero by reciprocity, CT not computable from current
  export (drafts/cassels_tate_target.md). Stoll bypass replaces
  generator search, not Coleman; Gamma=<D0> forced, torsion form
  provably fails; condition (1) needs sigmaPairingMatrix in
  exporters before they run (drafts/stoll_bypass_design.md).
  C13 generator search design drafts/c13_generator_search_design.md.
- Small t: t=3 genus 2 rank 1, p=13 MW-sieve + Coleman route,
  gates G1-G6 (drafts/t3_small_curve_pipeline.md); t=4/t=5 export
  design M14 rank13 / M15 rank13 targets, zero slack
  (drafts/zone3_t4_t5_export_design.md). Nothing computed yet.
- Critical obligations refreshed drafts/obligations_h2_critical_rows.md;
  rows 87-160 still unmerged into OBLIGATIONS.md.
- R1.H2 still OPEN. Remaining: Branch B t in {7,13,19} Selmer
  matrices + Coleman data + generator/Stoll gate; Branch A 13
  distinct curves t in {6,8,9,10,11,12,14,15,16,17,18,20,21};
  small t in {3,4,5}; assembly wiring + pronic bridge; y<=2000
  dispatch. Nothing committed/pushed/submitted.
```

## 2. STATUS.md — replace State / Next action bullets (exact text)

Replace:
`- **State:** OPEN. Spectral tail unconditional (hg proved); finite
  curves, assembly wiring, Zone 3 and BHV labelled hypotheses remain.
  No Left-to-Solve submission.`
with:
`- **State:** OPEN. Spectral tail unconditional (hg proved); finite
  curves (Branch A t∈{6..21}, Branch B t∈{7,13,19}), small
  t∈{3,4,5}, assembly wiring and pronic bridge remain.
  BHVOddLehmerHyp as quantified is FALSE (Q=0 counterexample,
  2026-12-19 audit); pronic19 has an unconditional sequence-level
  route, bridge unwired. No Left-to-Solve submission.`

Replace:
`- **Next action:** finish the two walls (Wall 1: C13/C19
  2-Selmer/ker psi data or bound; Wall 2: Coleman/Selmer bridge
  formalisation). Jason decision 2026-12-19: leave all current
  work UNCOMMITTED until the two walls are finished. No commit,
  no push, no submission until then or new Jason instruction.`
with:
`- **Next action:** close H2, critical path only (Jason
  2026-12-19). Serial CAS: bnfcertify C13 (running) → C7 Selmer
  export + verifier → C13/C19 certify/export → small-t → Branch A
  batch. Sage install (python=3.12 env) → Coleman p=3 C7 lead
  gate v3(c0)=0. Add sigmaPairingMatrix to exporters before they
  run (Stoll condition 1). Jason decision 2026-12-19: leave all
  current work UNCOMMITTED until the two walls are finished.
  No commit, no push, no submission until then or new Jason
  instruction.`

## 3. plan.md — exact replacements

(a) Replace pronic bullet:
`- [x] Pronic $y=k(k+1)$ all $k$ — **conditional on BHV** ($\ell\ge15$,
      labelled `BHVOddLehmerHyp`).`
with:
`- [ ] Pronic $y=k(k+1)$: `BHVOddLehmerHyp` as quantified is
      **false** ($Q=0$ counterexample, audit 2026-12-19;
      `drafts/bhv_pronic_audit.md`, repair $Q\ne0$ specified
      unapplied). Pronic19 needs no BHV: non-Wieferich kill
      unconditional at sequence level; bridge to `pronic_large_t`
      unwired (`drafts/pronic_bridge_design.md`).`

(b) Replace wiring bullet:
`- [ ] Wire checked pieces into bridge dispatch: discharge
      `closed_small`, remove $t=22$ from `curve_A`, close the 19
      `closed_small_52` pronic bases against $t\le22$.`
with:
`- [ ] Wire checked pieces into bridge dispatch per
      `drafts/assembly_wiring_patch.md`: delete undischargable
      `closed_small`, add `closed_small_assembly` + labelled
      `pronic_large_t`, `curve_A`/`curve_B_small` $t\le21$, $t=22$
      inline ($y\le4096$ checked EXIT:0 + log split). Assembly
      restatement + coverage 970/970 checked/verified 2026-12-19;
      patch not yet applied.`

(c) Replace order items 1b–6 with:
```markdown
1b. [ ] Wall 1 matrices: export scripts written unrun
       (`drafts/c{7,13,19}_selmer_export.gp`,
       `drafts/selmer_export_general.gp`); add `sigmaPairingMatrix`
       (Stoll) before running. C7 $h_K=1$ certified; C13
       `bnfcertify` running, C13/C19 GRH-conditional until certify.
       Targets ker $1/3/6$, thresholds dim Sel $\le4/10/16$.
2. [ ] Coleman data: Sage install pending (python=3.12 env);
       p=3 bridge checked EXIT:0, lead gate $v_3(c_0)=0$ untested
       at C7. Generator gate: finite-index subgroup or Stoll
       bypass ($\Gamma=\langle D_0\rangle$); parity cuts search
       target by one. C7 end-to-end before scaling.
3. [ ] Branch A 13 distinct curves $t\in\{6,8,9,10,11,12,14,15,16,
       17,18,20,21\}$ ($7/13/19$ shared with Branch B): field data
       complete except $t=20$ cofactor; Selmer zero-slack prior is
       main risk, kill criterion ker $>t-3$ ⇒ park $t$; Coleman
       p=3 for $3\nmid t$, p=5 for $3\mid t$ (bridge checked
       EXIT:0). Order $8\to10\to11\to14\to17/16/20\to3\mid t$.
4. [ ] Small $t\in\{3,4,5\}$: t=3 p=13 sieve+Coleman gates;
       t=4/t=5 Selmer exports M14/M15 zero slack. Nothing computed.
5. [ ] Pronic bridge + BHV $Q\ne0$ repair/recheck; discharge
       `pronic_large_t` unconditionally via non-Wieferich kill.
6. [ ] Assembly wiring (item above) + hensel_split rename patch.
```

(d) Replace "Explicitly not investing" BHV-adjacent line — add:
`- BHV formalization: hypothesis false as stated; repaired form is
  published-but-unformalized and unnecessary for pronic19. Bridge
  first.`

## 4. README.md — exact replacements

(a) Replace:
`- Pronic $y = k(k+1)$ all $k$, **conditional on BHV** for $\ell \ge 15$
  (labelled hypothesis, published but unformalized).`
with:
`- Pronic $y = k(k+1)$: the labelled BHV hypothesis as quantified
  is false ($Q=0$ counterexample, 2026-12-19 audit in STATUS.md);
  the 19 surviving pronic bases have an unconditional
  sequence-level non-Wieferich kill, bridge to the assembly
  still unwired.`

(b) After the `closed_small_52` bullet, insert:
`- Coleman bridges p=3 (Branch B endgame disk) and p=5 ($3\mid t$
  Branch A multi-disk), assembly restatement shapes, and branch-A
  $t=22$ extension to $y\le4096$: checked EXIT:0 2026-12-19
  (logs in STATUS.md), labelled fields only — no Coleman/Selmer
  data supplied yet. C7 field $h_K=1$ certified by PARI
  `bnfcertify`; C13/C19 class data GRH-conditional pending
  certify; Selmer export scripts written, not yet run.`

(c) Replace open-remainder paragraph:
`Open remainder: branch A $y\equiv0\pmod{12}$, $t\in\{6,\dots,21\}$;
branch B $y\equiv8\pmod{12}$ (in fact $y\equiv20\pmod{36}$),
$t\in\{7,13,19\}$; Zone 3 $t\in\{3,4,5\}$ conditional; assembly
wiring of checked pieces. **R1.H2 is not closed.**`
with:
`Open remainder: branch A $y\equiv0\pmod{12}$, $t\in\{6,\dots,21\}$
(13 distinct curves beyond Branch B); branch B
$y\equiv20\pmod{36}$, $t\in\{7,13,19\}$; small $t\in\{3,4,5\}$;
assembly wiring and pronic bridge. **R1.H2 is not closed.**
Everything since head `1c3418e` is uncommitted (Jason decision
2026-12-19: leave uncommitted until the two walls are finished).`

## 5. Do-not-write list (claim discipline)

- Do not write Selmer dims $1/3/6$ as computed: targets only,
  scripts unrun, no matrix exists yet.
- Do not write C13/C19 $h_K=1$ unconditionally: GRH-conditional
  until certify returns; bnfcertify C13 still running.
- Do not write Coleman lead gate passed: Sage not installed,
  gate untested; bridges checked with labelled fields only.
- Do not write pronic closed: sequence-level kill only, bridge
  unwired, BHV hypothesis false as stated.
- Do not write assembly closed: shapes checked + coverage
  verified, wiring patch unapplied, hensel module still missing.

## Friction footer
Slowed by: STATUS already contained swarm 1-3, so "all today"
needed diffing against existing sections to avoid duplication;
several headline items (Sage, bnfcertify) are in-flight states
that will stale within hours. Guessed: exact anchor strings for
plan/README replacements (copied from files read this session).
Rule that would help: status-update briefs state the last STATUS
section already integrated (here: "Swarm 3 + serialized checks")
so the draft is purely additive from that point.
