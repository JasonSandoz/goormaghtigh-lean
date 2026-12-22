# lane123-1 integrate — solve121_* + lane122_moonshot244_verify.*

Verdict: H2 OPEN, judgement ~86% unconditional / ~60%
LTS-submittable (unchanged), closes=0, delta_paid at t9 only.
Head at start verified 88b7b30 on
Goormaghtigh.goormaghtigh_conjecture.R1.H2. No local Lean,
caps frozen, no R3/Magma. Other lanes' lane123_* files not
swept (lane123_2/3/5/6/7 in progress at commit time).

## What landed, in two commits

1. `93e75e9` (committed+pushed by main mid-lane, 21:31Z,
   while this lane was folding): all solve121_* artefacts
   (assembly, c19, c19iso, coleman, moon, pronic, sat) +
   this lane's canonical fold in STATUS/plan/README/
   OBLIGATIONS/agents.md. Note it included
   solve121_c19_shard{0,1,2}.log (1.2K each) despite this
   lane's planned exclusion — harmless, RESULTs also in
   combined solve121_c19.log.
2. This lane's follow-up commit (hash in git log after
   93e75e9): lane122_moonshot244_verify.{md,py,log} +
   _t18.log, this report, and canonical amendments for
   solve121_sat, which landed during the fold and
   supersedes the brief's "t18 ell5 rank5/11 missing".

## Facts folded (evidence)

- C19 iso DISCHARGED: solve121_c19iso toy 51167788804 +
  full 51168049992 RESULT+EXIT:0, isoUsed 1->0,
  kerDimUpper 7->6=kerDim, exactTests=105<cap120 capHit=0,
  cap400 not used/moot, GRH=1, verifier PASS 0err/3warn.
  Span still 5/6, gap c5+c6=1.
- t18 nodup_pi 8/8 EXIT:0, axioms propext+Quot.sound
  (ad8b226/86233d2); bridge integration owed.
- curve_B_small discharged 51168232789 EXIT:0 standard
  axioms and APPLIED c95ce64: BridgeInputs 7->6 in tree
  (hg, closed_small_assembly, pronic_large_t,
  closed_small_t, curve_A, curve_B). Brief's "pending
  apply" was stale; post-apply bridge recheck owed.
- moonshot244 saturation LIVE 4/5 VERIFIED
  lane122_moonshot244_verify.md EXIT:0 (KILLED was a
  mislabel; C13/t12/t15/t17 Coleman-sat, t18 ell5 then
  5/11), missing 1/5 then DISCHARGED solve121_sat EXIT:0:
  t18 ell5 scan p<=281 rank 11/11 sat5=1; C19 known-5
  sat3=1 rank5/5, full-Gamma NA span5/6 (its isoUsed=1
  label superseded). All full-span slices Coleman-ell
  saturated. F_{p^5} arm killed.
- Poitou hC slot 51170042640 EXIT:1, check_certT10sub
  standard, 2 direction bugs (:898,:979) corrected
  in-tree 7b34ab4, not redispatched as of 88b7b30
  (lane123_2 slot in flight separately); delta monolith
  51168011512 cancelled/superseded by chunked route, do
  not redispatch monolithic. Poitou moment 51170253391
  EXIT:0 R3.1 1/4. delta_paid still t9 only.
- Killed EXIT:0, span 5/6: C19 deg17 72/72 exhausted,
  (16,8)|2| c0>0 half (1ba5da4), solve121_c19 union
  47,576, solve121_moon structured-u.
- Prep only: Coleman slice_true_ann t7/t8/C13=1
  promotions=0; pronic check EXIT:0 pronic_large_t
  LABELLED; assembly smoke 51167700181 EXIT:0 venue live.

## Excluded (size-checked, left untracked/dirty)

__pycache__ (incl. tracked deletions/modifications, not
staged), drafts/bddf_t15_shard*.log + bddf_t16_shard0.log
(~27MB bulk), crack105/106/109.log,
lane122_assembly_slot/repo-deps.log (out of scope),
all other lane123_* in-progress files. Staged explicit
paths only, never git add -A. Included artefacts are
small (largest solve121_c19iso_export.json 130K,
full_slot.log 37K; moonshot244_verify files <12K).

RESULT lane123_1_integrate head_start=88b7b30 main_commit=93e75e9_pushed followup=moonshot244_verify+sat_amendments c19_iso=DISCHARGED_isoUsed0_ker6 t18_nodup_pi=8of8 bridgeInputs=6_applied_c95ce64 saturation=all_fullspan_Coleman_sat poitou_hC=EXIT1_fixed_7b34ab4_not_redispatched delta_monolith=cancelled moon=KILLED c19_span=5of6 delta_paid=t9_only closes=0 EXIT:0

## Friction footer
- Trouble: brief state stale twice (curve_B_small pending
  apply; t18 ell5 missing) and head moved mid-lane (main
  committed 93e75e9 incl. this lane's canonical edits and
  the excluded c19 shard logs). Rule (folded into
  agents.md): integrators verify field counts/isoUsed/
  saturation in tree+logs before folding, fold corrections
  explicitly, re-check HEAD+status immediately before
  staging, stage explicit paths only.
- Trouble: solve121_sat.{md,log} landed during the fold;
  first canonical version quoted it as script-only.
  Rule: re-list scope glob before commit; a RESULT
  appearing mid-fold amends the fold, not the next lane.
- Guessed: nothing load-bearing; 86/60 unchanged judgement.
