# lane130-2 HARVEST GHA (2026-12-22 ~16:13 PST / 2026-12-23T00:13Z)

Verdict first: closes=0, delta_paid=t9 only (unchanged), fields=6 checked
(5 applied in-tree at ba7e9c1, bridge recheck 51204205704 still running —
do not quote fields=5 as checked until it EXIT:0), promotions=0,
judgement ~86% unconditional / ~60% LTS unchanged. H2 OPEN, nothing solved.
Of 8 runs: 2 success, 4 failure, 2 still in_progress. No RESULT line in any
completed log (grep RESULT empty) — slot.log emits target/EXIT/axioms only;
EXIT verbatim below is the verdict line. Caps frozen, no R3/Magma.
No git/commit/push/local-Lean/dispatch by this lane. Owned file only this.

Dedupe: all 7 lane129 runs @92866b3, bridge @ba7e9c1; recent-30 heavy-slot
list shows no other run at either head, targets all distinct — no
same target+head duplicate in this set or recent list.

## Per run

### 51204205704 bridge — IN_PROGRESS, no verdict yet
- target: h2_spectral_bridge_full.lean (INFERRED: only .lean changed
  92866b3..ba7e9c1, commit msg "bridge recheck pending", OAI+repo-deps
  steps; log not readable while running — confirm target line on completion)
- head ba7e9c1c721972ed355a9377e0b976b6a01bd137, created 00:04:24Z,
  age ~9min at 00:13Z, status in_progress, Build repo deps=success,
  Run slot in_progress. RESULT/EXIT/axioms: none yet, do not invent.
- proves/fails: nothing yet. Next: re-harvest on completion; EXIT:0 +
  std axioms => fields=5 checked; EXIT:1 => fields stay 6, harvest error.

### 51203996586 lane129_3 delta — completed/failure, EXIT:1 (real Lean errors)
- target drafts/lane129_3_delta.lean @92866b3, 00:03:13–00:05:27Z
- verbatim: `EXIT:1`; errors: `drafts/lane129_3_delta.lean:166:64: error:
  unsolved goals`; `:209:6` + `:211:7` `error(lean.synthInstanceFailed):
  failed to synthesize instance of type class`; `:243:14:
  error(lean.unknownIdentifier): Unknown constant
  Lane129DeltaC13.fPole_c13_of_integral_eq`
- axioms: 8 std [propext, Classical.choice, Quot.sound]; sorryAx in
  fStep_eq_affine_on_piece, fStep_eq_zero_of_ge (consequence of errors).
- proves: autocorr/fPole/sum_gC13/R0/trapNat/trapValue/poleTerm/
  fPole_c13_of_trap elaborate std — but file as a whole FAILS; fPole C13
  piece NOT checked, delta_paid unmoved. Next: fix lane (166 unsolved,
  209/211 synth, 243 wrong name fPole_c13_of_integral_eq vs proved
  fPole_of_poleIntegral_eq/fPole_c13_of_trap), no blind redispatch.

### 51204008962 lane129_4 coleman — completed/success, EXIT:0
- target drafts/lane129_4_coleman.lean @92866b3, 00:03:17–00:05:28Z
- verbatim: `EXIT:0` (twice in log), no errors, no RESULT line.
- axioms: rows_mod3_equal + s0_eq_pin_mod3pow9 no axioms; no_unit_minor,
  minor_16_22_v1, basis_ortho_mod9, gate_basis0, basis_free_identity_mod3,
  flip_creates_unit_minor all [propext] only. sorryAx=0.
- proves: Coleman Ann([logD0;logD5]) audit shard kernel-checked — rows
  equal mod3, no unit minor, SNF/basis gate facts as stated in lane129_4.
  promotions=0, true_ann still 0; ceiling stands, no Coleman promotion.
  Next: integrator fold; fusion/true-annihilator still owed.

### 51204019283 lane129_5 sat — completed/failure, exit 143, NO VERDICT
- target drafts/lane129_5_sat.lean @92866b3, 00:03:21–00:06:28Z
- verbatim: no EXIT line, no Lean error; `##[error]Process completed with
  exit code 143.` Run slot started 00:05:05Z, killed ~82s in (inner cap
  1800s, not a timeout), Upload log skipped. Not cancelled-conclusion,
  not a Lean failure — zombie/killed, distinguish from FAIL.
- axioms: none printed. proves/fails: nothing; t15 sat witness shard
  remains UNCHECKED. Next: coordinator may redispatch same target+head
  (no verdict to dedupe against); cause of 143 unknown from log.

### 51204030200 lane129_7 delta — IN_PROGRESS, no verdict yet
- target drafts/lane129_7_delta.lean (INFERRED by elimination +
  fingerprint: no OAI, Build repo deps=skipped, matches lane129_7 card
  no-deps; _6/_9 confirmed from their logs — confirm on completion)
- head 92866b3, created 00:03:25Z, age ~10min at 00:13Z, Run slot
  in_progress (1238-line hAgg shard, inner cap 7200s per card).
- RESULT/EXIT/axioms: none yet. Next: re-harvest; acceptance EXIT:0 +
  6 std axiom lines, sorryAx=0; even then delta_paid unmoved (hIdent/
  linkage/arch owed).

### 51204041058 lane129_6 t18 — completed/failure, deps killed 143, target never ran
- target drafts/lane129_6_t18.lean @92866b3, 00:03:28–~00:09:11Z
- verbatim: `REPO_DEP drafts/lane123_8_t18bridge.lean EXIT:0`,
  `REPO_DEP drafts/lane125_6_t18.lean EXIT:0`,
  `REPO_DEP drafts/lane126_4_t18.lean EXIT:0`, then during 4th dep
  (lane127_4_t18) `##[error]Process completed with exit code 143.`
  Run slot=skipped, no target EXIT, no Lean error.
- axioms (deps only): cond2_t18_tree none; nodup_piTree,
  shape_t18_enlarged_tree_rest [propext, Quot.sound];
  cond2_forall_qset_of_im_eq_pi, shape10_of_core_rest, t18_s1c_bundle none.
- proves: 3/4 deps rechecked EXIT:0; pi<->gamma binding shard NOT_RUN,
  no verdict. Next: redispatch permissible (killed, not failed); if 143
  recurs on lane127_4 dep, split/chunk that dep, don't raise caps.

### 51204053167 lane129_8 pronic — completed/failure, dep EXIT:1, target never ran
- target drafts/lane129_8_pronic.lean @92866b3, 00:03:32–00:06:28Z
- verbatim: 9 deps EXIT:0 (quad_ideal_bridge, small_bases_3_4_7,
  hensel_split, qadic_aligned_jay, h2_free_kills, h2_trackB_engine,
  h2_trackB_ruleB, h2_pronic_universal, drafts/lane125_8_pronic), then
  dep drafts/lane127_8_pronic.lean errors: `:147:18`, `:158:18`,
  `:169:6`, `:255:35`, `:276:35` `error: Tactic rewrite failed: Did not
  find an occurrence of the pattern`; `:339:64`, `:342:49` unsolved
  goals; `:364:30` No goals to be solved; `##[error]Process completed
  with exit code 1.` Run slot=skipped, no target EXIT/axioms.
- proves: deps through lane125_8 rechecked; lane129_8 pronic shard
  NOT checked, pronic_large_t still LABELLED_UNDISCHARGED, fields unmoved.
  Next: fix lane127_8 rewrite errors first (or drop it from repo_deps if
  lane129_8 doesn't consume it — integrator call), no blind redispatch.

### 51204065246 lane129_9 assembly — completed/success, EXIT:0
- target drafts/lane129_9_assembly.lean @92866b3, 00:03:36–~00:08:28Z
- verbatim: deps `REPO_DEP h2_t20_t21_finite.lean EXIT:0`,
  `h2_t22_y4096_ext.lean EXIT:0`, `h2_y_mod4_eq2_kill.lean EXIT:0`,
  `h2_spectral_bridge_full.lean EXIT:0` (pre-apply 6-field bridge @92866b3);
  target `EXIT:0`, no errors, no RESULT line.
- axioms: finite_kill_small_t [propext]; closed_small_t_le4096_of_rawSol,
  no_rawSol_shrunk [propext, Classical.choice, Quot.sound]. sorryAx=0.
  Matches lane129_9 acceptance exactly.
- proves: closed_small_t shrink shard kernel-checked (1572 cases).
  fields stay 6 on this evidence alone; ba7e9c1 already applied 6->5 via
  closed_small_assembly route — this is corroborating, bridge recheck
  51204205704 is the gating run. Next: fold; no field discharge claimed
  from this run alone.

## Summary table
| run | target | head | status | EXIT |
|---|---|---|---|---|
| 51204205704 | h2_spectral_bridge_full.lean (inferred) | ba7e9c1 | in_progress ~9min, Run slot | — |
| 51203996586 | lane129_3_delta | 92866b3 | failure | EXIT:1 real errors |
| 51204008962 | lane129_4_coleman | 92866b3 | success | EXIT:0 |
| 51204019283 | lane129_5_sat | 92866b3 | failure 143 killed | none, no verdict |
| 51204030200 | lane129_7_delta (inferred) | 92866b3 | in_progress ~10min, Run slot | — |
| 51204041058 | lane129_6_t18 | 92866b3 | failure 143 in dep4 | target never ran |
| 51204053167 | lane129_8_pronic | 92866b3 | failure dep lane127_8 | target never ran |
| 51204065246 | lane129_9_assembly | 92866b3 | success | EXIT:0 |

RESULT lane130_2_harvest success=2(lane129_4_coleman,lane129_9_assembly) fail_real=1(lane129_3_delta_EXIT1) killed143_no_verdict=2(lane129_5_sat,lane129_6_t18_dep4) dep_fail_target_not_run=1(lane129_8_pronic_via_lane127_8) running=2(bridge51204205704,lane129_7_delta51204030200) closes=0 delta_paid=t9_only fields=6_checked_5_applied_pending_bridge promotions=0 pct=86/60_unchanged
EXIT:0

## Friction footer
- Trouble: acceptance cards demand "slot.log RESULT+EXIT:0" but heavy-slot
  logs contain no RESULT line at all (grep empty on all 6 completed);
  only target/EXIT/axioms. Rule: harvest acceptance = EXIT+axioms+target/
  head; fix cards or make slot echo target's RESULT comment.
- Trouble: two exit-143 kills (51204019283 target, 51204041058 dep) with
  conclusion=failure, no EXIT, no error — indistinguishable from Lean FAIL
  in run list. Rule: always grep 143/EXIT before calling a run failed;
  killed = no verdict, redispatchable, not a fix-owed failure.
- Trouble: in-progress runs expose no log/target via gh; targets for
  bridge + lane129_7 inferred by diff/fingerprint, flagged as such.
  Rule: coordinator records target in dispatch note/STATUS at dispatch
  time so harvest never guesses.
- Trouble: dep failures (lane127_8) burn a slot and mask target state.
  Rule: pre-check repo_deps chain heads before dispatching dependents.
