# swarm116 status_fold2 adversarial review (read-only; only this note written)

Verdict: fold2 is safe to apply after 3 wording fixes (below).
Every headline number traces to a RESULT/EXIT in its cited
sheet; no overclaim on closes/delta/GRH/% (closes=0,
delta_paid=0, no % movement, ceilings whole). Checked by
grepping RESULT/EXIT + body of all 12 cited sheets; no
recomputation, Lean, GHA, git.

## Verified verbatim
- t18 11/11: coords, span_old/new, pi2=2048, index_new=1,
  cond2_enlarged_vacuous=1, mutations 64/64 + verifier
  136/136, span_without_crack24=10, mumford 3/3, orbit
  11/11, coords 15/15, cond1=1, GRH/stage1/q_computed=0,
  EXIT:0 (t18_next body+RESULT). 81-file exists,
  sha256 afa126388405… matches on disk.
- t12 5/7 gap2: basis, w_basis, screen, sixth_record=
  missing_6over7_rejected, sha b5efe3fd…fb01, isoUsed=0,
  kerDimUpper=7, certifyResult=0, mutations 5/5, EXIT:0;
  gap_next gate RESULT as quoted. "Rejected" is fair.
- C19 step0: rank/ker 46/6, iso row loc2_18 26/52 v=2,
  19-row XOR, both mutations + detecting/essential counts,
  quote=s_le_6_s_in_5_6, iso_discharged=0,
  verifier_edited=0, EXIT:0. span17/18, c5+c6=1, span5/6
  from iso_pricing body (cited only for cap400 — add cite).
- crack100/101: each tested=36516480 hits=0 EXIT:0;
  379,222,272+2×36,516,480=452,255,232 ✓; nominal-12/12
  caveat (crack74/84/92) present in both sheets+ledger.
- crack70: cell2 RESULT as quoted; 36/36 supported —
  36 cell sheets swarm112–116 (cells 0–35) each hits=0
  (spot grep), ledger L14–21. But fold2 cites only cell2+
  ledger; cell2 alone shows deferred_cells=35 others, so
  "last hole" rests entirely on ledger. Add cell-sheet
  range cite or "per ledger".
- crack97: box 1,319,077,760 = 20×38,918,880 +
  16×33,793,760 ✓, cells 0–6 crack81 / 7–35 crack97,
  7+28 banked. BUT full_partition has NO RESULT line of
  its own (audit sheet; per-cell RESULTs live in cell
  sheets) — fold2's "every cell verbatim RESULT…EXIT:0
  (full_partition)" must say audit-of-cell-sheets, else
  it violates its own pin-a-RESULT rule.
- cap400×2: t17 run 50900521298, kerDimUpper=7,
  exactTests=70, control 7/7, caps frozen, kill rule,
  jason_owed — verbatim routeB_prep+gha_audit RESULTs.
  C19 baseline 104=92+12, m5 972/m6 2916, kill rule —
  verbatim iso_pricing RESULT; toy120/verifier300 are
  body-only (RESULT omits) — quote as body caps.
  Defaults string in STATUS L196; neither cap named ✓.
- deg17 72 lanes / (15,6),(16,6) / w8 deferred: ledger
  L66–74 ✓, none claimed executed.
- STATUS ~84%/~58% at STATUS L12–13 ✓ (12:15 timestamp
  not re-verified).

## Fixes before main folds
1. t18 axioms: fold2 "axioms scratch … in parallel" vs
   t18_next L74 harness "owed after EXIT:0", RESULT
   next=parallel_axioms_scratch_spec. Say spec parallel,
   harness after slot EXIT:0. Also caps are
   precedent_main_confirms (RESULT), not settled —
   fold2 presents inner1800/min60/oai=false as fixed.
2. crack97 RESULT attribution + crack70 ledger-dependence
   (above); fold2's own RESULT exhausted=…36of36 inherits
   both — keep only with those cites attached.
3. C19 pricing sheet predates step0 (its RESULT:
   step0=…if_verified_s_in_5_6); fold2 merges silently.
   One clause noting pricing assumed step0, now verified,
   caps unchanged — else a reader re-derives s∈{5,6,7}
   from pricing alone.
Minor: fold-1 phi 0/11 "stands unchanged" not rechecked
in this lane; "grh=1 on every line" holds for all sheets
grepped.

RESULT swarm116_status_fold2_review verdict=apply_after_3_wording_fixes verified=t18_11of11,t12_5of7_rejected,c19_s5_6_step0,crack100_101_452255232,crack70_36of36_via_ledger,crack97_box_arithmetic,cap400x2 fixes=t18_axioms_parallel_overstated+caps_precedent_main_confirms,crack97_no_own_RESULT+crack70_ledger_dependence,c19_pricing_predates_step0 overclaim_closes_delta_grh_pct=0 status_edited=0 git_run=0 lean_run=0 gha_run=0 delta_paid=0 closes=0 EXIT:0

## Friction footer
- Trouble: fold drafts cite the summarising sheet, not the
  producing RESULT (crack97 audit sheet has none; crack70
  completeness lives in 36 cell sheets + ledger; C19
  span/c5+c6 in pricing body, cited only for cap400).
  Rule: fold citation = sheet containing the RESULT line
  quoted; audit/ledger sheets cited as such. Measure:
  every fold number greppable in its cited file.
- Guessed: nothing; STATUS 12:15 timestamp and fold-1 phi
  not re-verified, flagged above.
