# swarm95 — C13 stale-quote audit (dim-2 claims vs dim-3 branch)

Scope ONLY this file. Light grep audit, no edits to any quoted
file, no Lean/git/heavy/GHA/downloads. Source playbook:
`drafts/swarm95_c13_dim3_reopen.md` (§1 stale-quote audit;
§§2–5 downstream). This inventory executes only as a list:
it changes no label. Until the fresh dim-3 STOP lines +
explicit `ξ = γ·a` are on record (reopen §0), ceiling stands:
`dim Sel_L ∈ {2,3}` given GRH + B2a, `[269]`,
`delta_paid=0`, `poitou_owed=1`, `grh=1`. H2 OPEN. On dim 3:
every line below is stale-pending-repair per its section,
none silently edited, none quotable as standing.

Method: line grep over `drafts/*.md` + root `*.md`
(910 files), C13 context = `C13`/`c13` on the line
or `c13` in the filename (Slot V §C excepted: `rankV=32`/
`kerVdim=13`/`C13 32/13` are C13-specific on record).
Excluded: the reopen playbook itself and this file.
Historical/superseded drafts are listed anyway — on dim 3
they must be read as superseded citations, not current
claims (reopen §§1,3,5). Counts are grep hits, not distinct
claims: one claim copied into N status drafts counts N times.

## A. Core dim-2 C13 claims (reopen §1: exported row) — 76 lines / 46 files

Pattern: `kerDim[Upper]=2`, `ker2`, `C13=2`, `dim Sel_L=2`,
`Sel_L = ker M`, `ker M = ⟨α₀,α₁⟩`, complete representatives
`α₀,α₁`, `sigmaMatrix 27×2`. Root-md lines in this list
(`README.md`, `STATUS.md`, `OBLIGATIONS.md`, `plan.md`) are
the §5 md-repair set; `OBLIGATIONS.md:2216,2271` are the
long curve_B / selmer_dim_le rows (`C13 ker2`, `C13=2`).

- `OBLIGATIONS.md`:2216,2271
- `README.md`:552
- `STATUS.md`:2493
- `drafts/assembly_landing_order.md`:237
- `drafts/assembly_next.md`:33
- `drafts/assembly_wiring_ready.md`:74
- `drafts/branchA_next_export.md`:19
- `drafts/branchA_t10_t11_export.md`:14
- `drafts/branchA_t12_t14_export.md`:17
- `drafts/branchA_t15_t16_export.md`:18
- `drafts/branchA_t17_t18_export.md`:15
- `drafts/branchB_cond2_summary.md`:184
- `drafts/bridge_finish.md`:21
- `drafts/c13_cond2_next.md`:138
- `drafts/c13_json_export_plan.md`:10,94,107,185,221,233,268
- `drafts/c13_prod_pricing_v6.md`:150,199
- `drafts/c13_q_verify.md`:159,167
- `drafts/c13_verifier_next.md`:27,64,83,144,150
- `drafts/c13_verify_report.md`:15,19,33,52,142,149
- `drafts/coleman_c13_row_plan.md`:6,216,234,243
- `drafts/coleman_true_ann_plan.md`:33
- `drafts/delta_class_gs_shaving.md`:15
- `drafts/docs_foldin_exec.md`:133,307,427
- `drafts/docs_foldin_exec2.md`:120
- `drafts/docs_foldin_plan.md`:81,255,359
- `drafts/finish_status_0815.md`:46
- `drafts/gatecert3_check_plan.md`:47
- `drafts/grh_delta_c13_exec.md`:14,80
- `drafts/grh_delta_next_exec.md`:13
- `drafts/gs_delta_class_c13_exec.md`:19
- `drafts/immunity_4b_c13_profile.md`:106
- `drafts/lts_assembly_bridge.md`:103
- `drafts/lts_gatecert_bridge.md`:149
- `drafts/lts_packaging_plan.md`:27
- `drafts/lts_selmer_cert_bridge.md`:90
- `drafts/next_slots_after_phi.md`:236
- `drafts/r1h1_status_exact.md`:84
- `drafts/status_1625.md`:1
- `drafts/status_1805.md`:37
- `drafts/status_1850.md`:6
- `drafts/status_2040.md`:5
- `drafts/status_2150.md`:27
- `drafts/status_2217.md`:4333,4426,4477
- `drafts/stoll_cond2_c13_design.md`:10,88
- `drafts/t17_t18_probe_plan.md`:12
- `plan.md`:3446,4125

## B. Derived dim-2 numbers (reopen §§1–2,5: s, σ shape, slack) — 46 lines / 25 files

Pattern: `t=13 s=2` / `C13 s=2`, `rankSigma=2`,
`sigmaMatrix 27×2`, C13 `slack 8` (= thr 10 − kerDim 2;
dim 3 gives slack 7, threshold headroom re-priced §5).
`s=2` is the σ/cond2 instantiation dimension: every such
line consumed the dim-2 kernel (reopen §2 inventory input).

- `STATUS.md`:1944
- `drafts/branchA_finish.md`:17
- `drafts/branchB_cond2_closeout.md`:157
- `drafts/branchB_cond2_summary.md`:169,202
- `drafts/branchB_finish.md`:129,143
- `drafts/c13_cond2_next.md`:35,55,69,91,140
- `drafts/c13_halving_runbook.md`:49,257,259,325
- `drafts/c13_json_export_plan.md`:185
- `drafts/c13_prod_pricing_v6.md`:20,150,199,200,250
- `drafts/c13_q_verify.md`:13,52,53,159,175
- `drafts/c13_verifier_next.md`:16,61
- `drafts/coleman_trueann_next.md`:26
- `drafts/cond1_family_complete_next.md`:55
- `drafts/delta_class_gs_shaving.md`:15
- `drafts/estimate_rejudge24_20261220.md`:46
- `drafts/gatecert3_theory_next.md`:220
- `drafts/grh_c13_c19_next.md`:11,73
- `drafts/grh_delta_c13_exec.md`:127
- `drafts/grh_delta_c13_t9.md`:122,173
- `drafts/grh_removal_plan.md`:225
- `drafts/grh_slack_next.md`:128
- `drafts/immunity_4b_c13_profile.md`:106
- `drafts/status_2217.md`:1993,3946
- `drafts/stoll_cond2_c13_design.md`:88
- `plan.md`:2733

## C. Slot V C13 numbers (reopen §3) — 54 lines / 39 files

Pattern: `rankV=32`, `kerVdim=13`, `C13 32/13`. Per reopen
§3 both numbers are stale on dim 3 until recomputed or
proven kernel-dim-independent; old `32/13` retained solely
as superseded citation. Includes root `README/STATUS/
OBLIGATIONS/agents/plan.md` lines.

- `OBLIGATIONS.md`:985,1526,3362
- `README.md`:287,1829,1918
- `STATUS.md`:149,1753,1799
- `agents.md`:3117
- `drafts/after_delta.md`:12
- `drafts/c13_gs_death_diagnosis.md`:21
- `drafts/c13_slot_gs_script_design.md`:20
- `drafts/c19_slot_v_design.md`:16
- `drafts/c7_slot_v_design.md`:15
- `drafts/delta_class_alternatives_after_routeA.md`:173
- `drafts/delta_class_queue_v3.md`:216
- `drafts/delta_r2_next_exact.md`:16
- `drafts/do_delta.md`:16
- `drafts/estimate_rejudge25_20261220.md`:32,33
- `drafts/estimate_rejudge28_20261220.md`:80
- `drafts/final_delta.md`:24
- `drafts/final_status.md`:37
- `drafts/finish_delta.md`:30
- `drafts/finish_status_0815.md`:56
- `drafts/fold_delta_exec.md`:18
- `drafts/fold_status_exec.md`:36
- `drafts/gate_delta_next_exec.md`:16
- `drafts/go_delta.md`:18
- `drafts/go_status.md`:46
- `drafts/gs_delta_class_c13_exec.md`:129,227
- `drafts/later_delta.md`:19
- `drafts/next_delta.md`:26
- `drafts/next_slots_after_c13gate.md`:60,169
- `drafts/next_slots_after_c13timeout.md`:33
- `drafts/next_slots_after_gsdeath.md`:38
- `drafts/next_slots_after_slotv.md`:13
- `drafts/next_status.md`:27
- `drafts/now_delta.md`:19
- `drafts/now_status.md`:27
- `drafts/status_2217.md`:40,1769,1848
- `drafts/swarm83_critical_path.md`:58
- `drafts/swarm93_c19_ortho.md`:80
- `drafts/then_delta.md`:20
- `plan.md`:1294,1771,2368,2468,2636

## D. σ/cond2 PASS instantiations at dim 2 (reopen §2) — 39 lines / 29 files

Pattern: C13 + `cond2 PASS`/`cond2=1`, `t=13 s=2 cond2=1`,
cond2 table row `| C13 (t=13`. These do not state dim 2
numerically on every line but were instantiated against
`⟨α₀,α₁⟩` (`|Y|=4`, depth 1, N=170/180 on record): reopen
§2 requires per-statement survive / re-adjoin-ξ / fall
disposition, controls re-run; none quotable from §0.

- `OBLIGATIONS.md`:2216,2273
- `STATUS.md`:3382
- `drafts/branchB_cond2_summary.md`:140
- `drafts/bridge_patch_exec_plan.md`:456
- `drafts/c13_cond2_next.md`:35
- `drafts/c13_prod_pricing_v6.md`:20
- `drafts/c13_verifier_next.md`:16,113
- `drafts/c19_halving_runbook.md`:44
- `drafts/coleman_trueann_next.md`:26
- `drafts/cond2_rollout_remaining.md`:78
- `drafts/cond2_rows_landed.md`:24
- `drafts/cond2_rows_landed_v10.md`:37
- `drafts/cond2_rows_landed_v2.md`:27
- `drafts/cond2_rows_landed_v3.md`:32
- `drafts/cond2_rows_landed_v4.md`:33
- `drafts/cond2_rows_landed_v5.md`:38
- `drafts/cond2_rows_landed_v6.md`:36
- `drafts/cond2_rows_landed_v7.md`:36
- `drafts/cond2_rows_landed_v8.md`:34
- `drafts/cond2_rows_landed_v9.md`:39
- `drafts/docs_foldin_exec.md`:75,307,327,360,427
- `drafts/docs_foldin_plan.md`:57,235,294
- `drafts/grh_c13_c19_next.md`:11
- `drafts/grh_delta_next.md`:59
- `drafts/lts_fields_b1b2c1c2_next.md`:51,53
- `drafts/next_slots_after_phi.md`:157,340
- `drafts/pairing_cost_analysis.md`:31
- `drafts/r1h1_status_exact.md`:84
- `plan.md`:3453

## E. swarm95 conditional dim-2 branch (not standing claims) — 55 lines / 9 files

`drafts/swarm95_c13_*.md` lines stating the dim-2 branch
(`star_extra=1` outcome, forbidden-quote lists, dim-3 STOP
templates quoting `exported_kerDim=2`). Not stale claims:
on dim 3 this branch is the superseded alternative and
must not be quoted as the outcome; listed so §1 audit does
not mistake template/forbidden lines for standing quotes.

- `drafts/swarm95_c13_269_g1_decision.md`:74,75,89,188,229,319
- `drafts/swarm95_c13_269_redundancy_probe.md`:32,43,44,195
- `drafts/swarm95_c13_c0_spec.md`:173,178
- `drafts/swarm95_c13_clgp_vacuous.md`:158,164
- `drafts/swarm95_c13_dispatch_brief.md`:249,254
- `drafts/swarm95_c13_final_acceptance.md`:11,68,133,167,168,183,193,200,209,211,213,222,227,235,241,288,299,301,322,336
- `drafts/swarm95_c13_gamma_light_spec.md`:32,211
- `drafts/swarm95_c13_gamma_pricing.md`:47,49,60,142
- `drafts/swarm95_c13_relaxed_check_design.md`:31,32,35,56,72,268,274,329,364,365,379,390,401

## F. Poitou / assembly consumers (reopen §§4–5)

- `drafts/swarm95_poitou_lemma_spec.md`:201 — per-curve table
  row `C13 | 25 | 8 | …`: B/slack 8 is kerDim-2-derived,
  stale on dim 3 (B=7 if thr 10 stands); §4 re-instantiation
  input, `poitou_owed=1` itself survives (reopen §4).
- No other Poitou draft line greps as a C13 dim-2
  instantiation: `Poitou` hits in C13 files are
  `poitou_owed=1` labels (survive) or Poitou–Tate duality
  discussion (PT-269), not kerDim-2 rows. Grep-negative,
  not proof of absence (see blind spots).
- Assembly/LTS/threshold consumers are already in §A
  (assembly_*, lts_*, bridge_finish, docs_foldin_*, root md):
  reopen §5 order — inventory, main re-price, then repair
  thresholds → halving → wiring → LTS, md in same change set.
- `[269]`/`omittedModelBadPrimes=[269]` lines are NOT listed
  as stale: `[269]` stays undischarged on dim 3 (reopen §1c);
  only an Option A discharge citation would go stale, and
  none greps as standing (spec/design lines are in §E files).

## Blind spots (grep-negative ≠ absent)

- Table/section-context rows: a bare `2` under a C13 heading
  or in a kerDim column with C13 only in a neighbouring row
  (cond2_rows §D caught by row pattern; other tables not).
- Prose paraphrases without the §A tokens ("two-dimensional
  Selmer", "both representatives", halving counts from s=2,
  `|Y|=4` without C13 on the line).
- Non-md artefacts: exports/JSON/Lean bridge rows quoting
  kerDim 2 are out of this md-only scope; reopen §1(a)
  audit must list them separately before any re-export.
- Wrapped lines: claim split across lines with C13 and the
  number on different lines and no `c13` filename.

FOLD: on fresh dim-3 STOP + explicit ξ (reopen §0), §A core
(76 lines) + §B derived (46) + §C Slot V
(54) + §D cond2 (39) + §F Poitou B=8 are
stale-pending-repair in reopen §§1–5 order; §E swarm95
dim-2 branch lines are superseded templates, not claims;
`[269]`/`poitou_owed=1`/GRH/B2a/`delta_paid=0`/`grh=1` survive;
no quoted file edited by this audit.

Friction footer:
- Trouble: the same dim-2 claim is copied across dozens of
  status/fold-in drafts and root md, while other consumers
  hide behind derived numbers (`s=2`, slack 8, `32/13`,
  cond2 PASS) with no `kerDim=2` token — a token-only repair
  leaves a coherent-looking mixture of dim-2 and dim-3 state.
- Smallest fixing rule: audit by pattern classes (§§A–D,F)
  before any edit, mark stale-pending-repair, repair only
  in reopen §§1–5 order citing the step-1 export sha, and
  treat §E conditional lines and historical drafts as
  superseded citations, never current quotes.
- Measure: reopen log §1 `stale_quotes_audited=<n>` reconciles
  against §§A–D,F counts here (plus non-md artefacts), each
  section's acceptance prints before its lines are quoted
  again, and a re-grep of §A patterns over root md returns
  zero standing dim-2 C13 claims after §5 md update.
