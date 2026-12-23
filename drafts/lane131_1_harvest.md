# lane131-1 HARVEST GHA (2026-12-22 ~16:25 PST / 2026-12-23T00:25Z)

Verdict first: **H2 OPEN, closes=0, delta_paid=t9 only (unchanged),
promotions=0, judgement ~86% unconditional / ~60% LTS unchanged.
Bridge 51204205704 PASS (EXIT:0, sorryAx=0, 25 axiom lines all
standard) — YES, BridgeInputs fields=5 is now checked-quotable**
(was fields=6 checked / 5 applied-in-tree pending this run;
lane130-9 Variant B condition met, modulo RESULT which kind=lean
never emits). Of the 6 slots @58a1236: 2 PASS (lane128_5 gamma,
lane128_3 C13), 3 FAIL real Lean errors (lane128_7 arch,
lane130_6 delta, lane130_6 delta_assembly), 1 NO-VERDICT
(lane129_6 t18, dep lane127_4 killed 143 again, target never ran).
No field discharged by any slot here, no delta paid, no promotion.
Caps frozen, no R3/Magma. No git/commit/push/local-Lean/dispatch
by this lane; owned file only this. All 7 runs polled to completion
(~00:19–00:24Z, inside the ~25min bound); every verdict below is
from the downloaded slot.log artefact (heavy-slot-log), except
51206397766 which produced no slot.log (deps died first) and is
verified from the job log.

Identification: dispatch order + slot.log `target:` lines match the
lane130 cards exactly — lane130-3 order (lane128_5, lane128_7,
lane128_3), then lane130-6 order (lane130_6_delta,
lane130_6_delta_assembly), then lane130-8 card (lane129_6_t18,
confirmed by job-log `TARGET: drafts/lane129_6_t18.lean` and the
4 repo_deps; OAI step skipped, so not lane130-7 pronic which is
oai=true). lane130-5 Coleman was NOT in this batch. No RESULT line
in any slot.log (kind=lean emits kind/target/head/EXIT/axioms
only); PASS = EXIT:0 + sorryAx=0 + standard axioms, per brief.

## Per run

### 51204205704 bridge — completed/success, PASS, fields=5 checked-quotable
- kind=lean, target `h2_spectral_bridge_full.lean`,
  head ba7e9c1c721972ed355a9377e0b976b6a01bd137 (slot.log head line),
  created 00:04:24Z, updated 00:22:42Z (wall 18m18s; Install Lean
  00:04:41–00:06:29, OAI success, Build repo deps
  00:06:43–00:10:44 success, Run slot 00:10:44–00:22:36).
- slot.log: `elapsed_seconds: 712`, `EXIT:0`, RESULT absent
  (kind=lean), sorryAx count 0, 25 axiom lines (22 distinct;
  adapter_inputs_of_sol/t_le_22/t_le_21 printed twice) ALL exactly
  `[propext, Classical.choice, Quot.sound]`. Only diagnostics:
  unused/unreachable `ring` warnings :3166/:3251. No errors.
- Impact: BridgeInputs at ba7e9c1 has exactly 5 fields
  (hg, pronic_large_t, closed_small_t, curve_A, curve_B;
  closed_small_assembly already discharged separately,
  51200947078), and `git diff ba7e9c1 58a1236 --
  h2_spectral_bridge_full.lean` is empty, so fields=5
  checked-quotable carries to current head 58a1236 for this file.
  Caveat, unchanged: the 5 remaining fields are still owed
  (structure checked ≠ fields discharged); closes/delta/promotions
  unmoved. Next: coordinator folds Variant B wording; lane130-7
  pronic_small card's bridge-PASS prerequisite is now satisfied
  (dispatch is coordinator's, dedupe target+head first).

### 51206336494 lane128_5 delta (gamma) — completed/success, PASS
- kind=lean, target `drafts/lane128_5_delta.lean` @58a1236,
  00:16:16–00:18:32Z (wall 2m16s, mostly Lean install),
  slot `elapsed_seconds: 3`, `EXIT:0`, RESULT absent, sorryAx=0.
- Axioms: 10 lines, all `[propext, Classical.choice, Quot.sound]`
  (seq_succ_sub_ge, seq_ge_of_ge20, log_twentyone_le, gamma_ge,
  arch_le_of_moment_errors, false_of_joint_budget,
  t11/c13_twelve/t14_eight archUpper_lt_margin,
  t11_factor_two_absorbed) — exactly lane130-3 acceptance (10).
- Proves: lane130-3 gamma literal fix (:121-126) works; gamma
  half checked standalone. delta_paid stays t9 only (arch
  (a)/(c)/integrability, m1/l5/fDom/witnessData, linkage owed).

### 51206348740 lane128_7 arch — completed/failure, EXIT:1 real errors
- kind=lean, target `drafts/lane128_7_arch.lean` @58a1236,
  00:16:20–00:18:17Z (wall 1m57s), `elapsed_seconds: 4`, `EXIT:1`,
  RESULT absent, sorryAx=6.
- Errors verbatim: `:102:4: error: No goals to be solved`;
  `:196:33: error: Application type mismatch … HPow.hPow h`
  (argument h has the archIntegralOf ≤ … Prop type, expected ℝ).
- Axioms: 7 lines; only Hfun_nonneg_of_pos clean std;
  integrand_le_of_hughes, arch_le_of_moments,
  arch_le_factor_of_moments, arch_t11/c13/t14_le_form_add_margin
  all `[propext, sorryAx, Classical.choice, Quot.sound]`.
- Read: the lane130-3 μ/MeasureSpace import fix did land (no μ
  synth error, all 7 theorems now present at #print axioms), but
  the file still FAILS on :102/:196 — and the integrand_le_of_hughes
  sorryAx residue lane130-3 flagged persists, localising to that
  proof, not μ. Arch step (b) NOT checked. Next: fix lane
  (:102 excess tactic, :196 h shadowing/HPow parse), no blind
  redispatch; delta_paid unmoved.

### 51206360838 lane128_3 delta (C13 monolith) — completed/success, PASS
- kind=lean, target `drafts/lane128_3_delta.lean` @58a1236,
  00:16:24–00:21:59Z (wall 5m35s), `elapsed_seconds: 215`,
  `EXIT:0`, RESULT absent, sorryAx=0.
- Axioms: 16 lines, all `[propext, Classical.choice, Quot.sound]`
  (check_certC13sub printed twice; incl. delta_class_le_of_linkage,
  linkage_to_bddfHyp, budget_of_linkage, checkBDDFMargin_spec,
  margin/delta_le_8/budget_c13sub, hgamma_discharged,
  r4_c13sub_of_remaining, r4_field_c13sub_of_remaining,
  Lane126Delta.gamma_ge/gammaLog4pi_ge) — exactly lane130-3
  acceptance (16). Warnings only (simpa :111, unused simp arg
  :112, push_neg deprecated :967).
- Proves: C13 parse fix + masked inlined gamma fix both work;
  C13 r4 gamma-eliminated shard checked. delta_paid still t9
  only: r4 is `of_remaining` — remaining linkage/arch/m1 etc.
  still owed, nothing paid by this PASS alone.

### 51206372720 lane130_6 delta — completed/failure, EXIT:1 real errors
- kind=lean, target `drafts/lane130_6_delta.lean` @58a1236,
  00:16:27–00:18:36Z (wall 2m09s), `elapsed_seconds: 3`, `EXIT:1`,
  RESULT absent, sorryAx=1.
- Errors verbatim: `:161:10` rewrite pattern not found;
  parse `unexpected token '..'` :201:31, :264:32;
  `unexpected token '('` :281:16, :313:16; unknown constants
  :386-389 integral_fStep_piece, sum_integral_fStep_piece,
  hAssembly_c13_of_sum, fPole_c13_of_hIdent (cascade of the
  parse failures).
- Axioms: 9 lines; 8 clean std (autocorr_zero, fRat_zero,
  fStep_zero_eq_one, fStep_nonneg, hIdent_of_pointwise,
  false_of_joint_budget, c13_m1_allowance,
  c13_m1_allowance_exact_arch); fStep_eq_affine_on_closed_piece
  carries sorryAx.
- Read: hAssembly NOT discharged, fPole-at-C13 not checked;
  clean-axiom pieces do not count while the file fails. Next:
  fix lane (parse sites first — `..`/`(` shapes — then :161
  rewrite), no blind redispatch; delta_paid unmoved.

### 51206385282 lane130_6 delta_assembly — completed/failure, EXIT:1
- kind=lean, target `drafts/lane130_6_delta_assembly.lean`
  @58a1236, 00:16:32–00:18:37Z (wall 2m05s),
  `elapsed_seconds: 1`, `EXIT:1`, RESULT absent, sorryAx=1.
- Errors verbatim: `:113:10` rewrite pattern not found;
  `:151:4` Function expected; `:174:27` invalid field
  `intervalIntegrable` (no Function.intervalIntegrable);
  parse `unexpected token '..'` :183:23, :213:36;
  `unexpected token '('` :263:16; unknown constants :272-274
  integral_fStep_zero_to, integral_fStep_Ioi_eq_sum, hSum_c13.
- Axioms: 3 lines — fStep_eq_zero_of_ge std,
  fStep_eq_affine_on_closed_piece sorryAx (multiline print),
  intervalIntegrable_fStep_piece no axioms.
- Read: risk-isolated hSum shard FAILS as written; same parse
  defect family as its sibling shard. Next: fix with the
  lane130_6 fix lane (shared `..`/`(` sites), no blind
  redispatch; delta_paid unmoved.

### 51206397766 lane129_6 t18 binding — completed/failure, dep 143, NO VERDICT
- kind=lean (inferred from steps/card; no slot.log exists),
  target `drafts/lane129_6_t18.lean` @58a1236 (job-log TARGET env),
  00:16:36–00:22:40Z (wall 6m04s). Build repo deps
  00:18:24–00:22:37 failure; Run slot skipped, Upload log
  skipped, no artefact, no RESULT/EXIT/axioms for the target.
- Job log verbatim: `REPO_DEP drafts/lane123_8_t18bridge.lean
  EXIT:0`, `REPO_DEP drafts/lane125_6_t18.lean EXIT:0` (~85s),
  `REPO_DEP drafts/lane126_4_t18.lean EXIT:0`, then building
  dep `drafts/lane127_4_t18.lean` from 00:19:51, killed
  `##[error]Process completed with exit code 143.` at 00:22:37
  (~167s into that dep, no Lean error printed).
- Read: target never ran — NO VERDICT, not a Lean FAIL. This is
  the same lane127_4 dep-143 as 51204041058 (lane130-2) and
  51192362018 before it: third kill on this dep shape. S1c +
  pi↔γ/im↔σ binding still NOT quotable. Next: coordinator
  should use lane130-8's chunked fallback (or split lane127_4)
  rather than retrying the same shape a fourth time; caps
  frozen, no raise. closes/delta/promotions unmoved.

## Summary table
| run | kind/target | head | conclusion | EXIT | sorryAx | verdict |
|---|---|---|---|---|---|---|
| 51204205704 | lean h2_spectral_bridge_full.lean | ba7e9c1 | success | EXIT:0 (712s) | 0 | PASS, fields=5 quotable |
| 51206336494 | lean drafts/lane128_5_delta.lean | 58a1236 | success | EXIT:0 (3s) | 0 | PASS gamma |
| 51206348740 | lean drafts/lane128_7_arch.lean | 58a1236 | failure | EXIT:1 (4s) | 6 | FAIL :102/:196 |
| 51206360838 | lean drafts/lane128_3_delta.lean | 58a1236 | success | EXIT:0 (215s) | 0 | PASS C13 |
| 51206372720 | lean drafts/lane130_6_delta.lean | 58a1236 | failure | EXIT:1 (3s) | 1 | FAIL parse/:161 |
| 51206385282 | lean drafts/lane130_6_delta_assembly.lean | 58a1236 | failure | EXIT:1 (1s) | 1 | FAIL parse/:113/:174 |
| 51206397766 | lean drafts/lane129_6_t18.lean | 58a1236 | failure 143 dep | none, target not run | — | NO VERDICT |

RESULT lane131_1_harvest bridge51204205704=PASS_EXIT0_sorryAx0_axioms25std fields=5_checked_quotable pass=2(lane128_5_gamma,lane128_3_C13) fail_real=3(lane128_7_arch,lane130_6_delta,lane130_6_delta_assembly) killed143_no_verdict=1(lane129_6_t18_dep_lane127_4_third_time) closes=0 delta_paid=t9_only promotions=0 pct=86/60_unchanged
EXIT:0

## Friction footer
- Trouble: heavy-slot artefact is ~49MB per run because the
  workflow copies all drafts/*.log + drafts/*.json into slot-out/
  to ship one ~3KB slot.log; harvesting 6 runs meant ~300MB of
  downloads. Rule: upload only slot.log (or slot-out/slot.log
  path), keep banked logs out of the artefact.
- Trouble: dep-143 on lane127_4_t18 has now killed three slots
  (51192362018, 51204041058, 51206397766) with conclusion=failure
  and no slot.log (Upload log skipped despite if: always() when
  Build repo deps fails), so harvest must fall back to job log.
  Rule: chunk/split lane127_4 per lane130-8 fallback; make
  Upload log truly always() so dep failures still ship a log.
- Trouble: lane130-6's two shards were dispatched with parse
  errors (`..`/`(` tokens) that any syntax-only pre-check would
  catch; seconds-scale EXIT:1s still cost ~2min wall each in
  Lean install. Rule: pre-dispatch parse/elaboration smoke check
  on new shards (or at minimum grep the known-bad token shapes)
  before spending slots.
- Trouble: acceptance cards still say RESULT+EXIT in places
  (lane130-6) although kind=lean slot.log never contains RESULT;
  harvest acceptance is EXIT+sorryAx+axioms+target/head. Rule:
  fix card templates (carried from lane130-2, still unfixed).
- Measure: next harvest — zero RESULT demands on kind=lean,
  artefact <1MB/run, no fourth same-shape lane127_4 dispatch.
