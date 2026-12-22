# lane123-3 delta t11/C13 — already dispatched, harvested PASS, no duplicate
Verdict: H2 OPEN ~86% uncond/~60% LTS judgement, closes=0.
delta_paid = t9 only; t11/C13 delta_paid=0 (see below).
Prepared files found exactly as lane122_delta2.md specified, already
committed on ref (b058306; local head 88b7b30, the solve121-delta
monolith-51168011512-cancel commit) and ALREADY dispatched before
this lane: gh run list (heavy-slot, ref
Goormaghtigh.goormaghtigh_conjecture.R1.H2) showed no
queued/in_progress runs, and the two runs at head b058306 identify
by slot.log target as exactly these files. Redispatching would be
a duplicate, so none was made; harvested instead.
- t11 run 51170624170 target=drafts/lane122_delta2_t11.lean
  sha256 39ba434a...447bf (matches lane122_delta2.md)
  EXIT:0 elapsed 43s maxRSS 4054340kB, errors 0 (2 simp warnings)
  #eval true/true W_fp 34626715/32475945 C_fp 31427312
  length 5864 mult 9322 — all as expected
  axioms x4 [propext,Classical.choice,Quot.sound]:
  checkBDDFMargin_spec, delta_class_le_of_linkage,
  linkage_to_bddfHyp, budget_of_linkage; no sorryAx/ofReduceBool
  log: drafts/lane123_3_delta_t11_slot.log
- C13 run 51170634301 target=drafts/lane122_delta2_c13.lean
  sha256 53d694bd...84920 (matches lane122_delta2.md)
  EXIT:0 elapsed 42s maxRSS 4074904kB, errors 0 (2 simp warnings)
  #eval true/true W_fp 36761328/29297118 C_fp 28245526
  length 6114 mult 9778 — all as expected
  axioms x4 standard as above; no sorryAx/ofReduceBool
  log: drafts/lane123_3_delta_c13_slot.log
(Third b058306 run 51170707243 was h2_spectral_bridge_full.lean,
unrelated.)
What PASS buys: file elaborates, witnesses length/all-valid decide
examples kernel-checked, margin spec + linkage/budget theorems
standard-axiom. What it does NOT buy: checkBDDFMargin full/sub is
#eval only, not kernel-asserted (source says so, ~:1228/7128);
subset margin hC not discharged here, linkage fields
(gamma/arch/m1) + Poitou consumption still owed. Hence
delta_paid unchanged: t9 only, t11/C13 = 0. Next step is chunked
decide+kernel hC discharge (as lane122-1b did for t10sub in 114s)
+ linkage instantiation, not another monolith dispatch.
RESULT lane123_3_delta dispatched_new=0 harvested=2 t11_run=51170624170 t11_EXIT=0 c13_run=51170634301 c13_EXIT=0 axioms=standard_x4_each eval=as_expected delta_paid=t9_only closes=0
EXIT:0
## Friction
- Brief said dispatch; slots had already run 21:09Z (before lane123)
  but lane122_delta2.md still said dispatched=0 — stale md nearly
  caused duplicate dispatch. Dedupe by slot.log target, not md.
- gh run list displayTitle="heavy-slot" only, no target input;
  identification requires harvesting each candidate run's log.
- "chunked" in brief vs prepared files: these are monolith files
  with decide length/all only; margin chunking is still owed work,
  not in the prepared artefacts.
