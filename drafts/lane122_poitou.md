# lane122-1 Poitou dispatch (lane121 maxRecDepth fix)

**Verdict: H2 OPEN ~86% uncond / ~60% LTS judgement, closes=0,
delta_paid=t9 only. Slot FAILED EXIT:1, hC NOT discharged,
check_certT10sub sorryAx. Even a PASS would leave delta_paid=0
(gamma/arch/m1/linkage owed). No redispatch (once rule).**

## Dispatch
- Verified before dispatch: c7a889b ancestor of ref
  Goormaghtigh.goormaghtigh_conjecture.R1.H2 (head 0153376),
  drafts/lane121_poitou.lean on ref (2233 lines, sha256
  37c3e16c...3680, 4x `set_option maxRecDepth 100000 in`, sorry=0
  by grep). lane121_status.patch NOT applied (stale).
- Dedupe: gh run list heavy-slot (50, branch ref) — no in-progress
  run, no prior lane121_poitou target run; grep drafts/*.md|*.log
  for lane121_poitou.lean outside lane121 md/integration: none.
- Dispatched once: run 51165860718, kind=lean
  target=drafts/lane121_poitou.lean inner7200 timeout180,
  headSha 015337698deea2a52861a6d68f839d2a59cadcaa (correct ref).
  Completed failure 2m14s; Lean elapsed 9s, max RSS 3580784 kB.
  Harvested slot.log from artifact with TMPDIR under ~/workspace
  (gh --log tail-50 alone hides first errors).

## Slot result (51165860718, EXIT:1 x2 in slot.log)
Errors, in order:
1. :702:9 synthInstanceFailed MulRightStrictMono ℚ (in
   checkBDDFMargin_spec, `(mul_lt_mul_left hscale).mp`) — pre-existing
   in lane120 file (diff lane120->121 is only the 4 maxRecDepth
   lines), not mentioned in lane121_poitou.md.
2. :2037:50 / :2038:66 maximum recursion depth (length=790 and
   witnesses.all checkWitnessValid examples — these have NO
   maxRecDepth line; lane121 report claimed these PASS, slot.log
   here shows FAIL).
3. :2044/:2048/:2052 probes 100/200/400: `decide` failed, reduction
   stuck at `match checkBDDFMargin (certT10subTake k), false` —
   maxRecDepth 100000 did NOT make decide reduce (previously
   100/200 reportedly passed, 400 hit maxRecDepth; now all three
   stuck — the inserted line sits between `set_option profiler
   true in` and the example, interaction unpriced).
4. :2056:61 unexpected token 'set_option'; expected 'lemma'
   (doc-comment + profiler/maxRecDepth chain before
   check_certT10sub), then :2060 decide stuck on full 790 check.

Axioms (#print axioms in file, 7 lines):
- STANDARD [propext, Classical.choice, Quot.sound]:
  Lane116Poitou.linkage_to_bddfHyp,
  Lane120Poitou.gammaLog4piLower_le_of_split,
  Lane120Poitou.r4_of_ingredients,
  Lane120Poitou.r4_field_t10sub_of_ingredients.
- sorryAx present: PoitouLinkageNs.delta_class_le_of_linkage,
  Lane116Poitou.budget_of_linkage (from :702 failure),
  Lane118PoitouSubset.check_certT10sub (hC NOT discharged).
- No ofReduceBool.

So maxRecDepth fix as prepared does not discharge hC; next fix
(not this lane, once rule) must address all of: MulRightStrictMono
instance/import at :702, maxRecDepth on length/all examples,
decide-reduction stuck (native_decide forbidden presumably;
chunked fold lemmas / decide +kernel whnf pricing), and
doc-comment/set_option chaining. delta_paid stays 0 regardless
until gamma/arch/m1/linkage land.

RESULT lane122_poitou run=51165860718 headSha=0153376 target=drafts/lane121_poitou.lean EXIT:1 hC_discharged=0 check_certT10sub=sorryAx r4_axioms=standard linkage_axioms=standard delta_budget_axioms=sorryAx errors=MulRightStrictMono702+maxRec2037,2038+decide_stuck2044,2048,2052,2060+parse2056 delta_paid=0 closes=0
EXIT:1

## Friction footer
- Trouble: lane121 report (from gh --log tail-50) claimed
  length/all/probes100,200 PASS and only maxRecDepth binding;
  full slot.log shows :702 instance failure + length/all
  maxRecDepth too. Rule: harvest full slot.log artifact (TMPDIR
  workspace) and grep ALL error lines before pricing a fix;
  tail-50 is not a verdict. Last rule (maxRecDepth grep) helped
  dispatch readiness but fix was under-scoped.
- Trouble: `set_option profiler true in` + inserted
  `set_option maxRecDepth ... in` + doc comment broke parse at
  check theorem and decide still stuck. Rule: generated decide
  files put maxRecDepth as file-level set_option (not chained
  `in` after profiler/doc), verifier greps placement.
- Measure: next Poitou slot EXIT:0 + 7/7 standard axioms, no
  sorryAx, discharges hC at certT10sub; delta_paid still 0.
