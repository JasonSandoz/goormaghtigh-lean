# lane126-10 audit/status fold — head a59798d

Verdict: **H2 OPEN, closes=0, delta_paid t9 only, ~86%/~60%
judgement unchanged, fields=6, promotions=0.** Canonical
STATUS.md still tops at lane123 fold; lane124 (committed a59798d)
+ lane125 (partly untracked) are unfolded. Apply-ready patch:
`drafts/lane126_10_status.patch` (prepends lane124+125 fold to
STATUS.md, inserts dated delta in OBLIGATIONS.md before first
"Dated delta"; `git apply --check` verified by this lane).
No canonical edit, no commit by this lane.

## Headline vs slot.log audit (lane124/125)

VERIFIED (log/md-harvest with target+head+EXIT+axioms):
- Delta hC t11 51180694468 EXIT:0 805s axioms std x8; C13
  51180700754 EXIT:0. Linkage gamma/arch/m1 owed — delta_paid=0.
  NOTE: slot.logs for both NOT banked in tree (grep drafts/*.log:
  0 hits); evidence is lane124_1/lane124_delta harvest md only.
- t14 wiring 51184330442 EXIT:0 (after 51182642411 EXIT:1
  decide-freevar x2, fix 41c8767); t14 FP bin cert 51186168777
  @d2e1946 EXIT:0 binAgg=46647789 scaled margin 726401 axioms
  std x4 sorryAx=0 (lane125_1/125_7 harvests agree). hTerm/hAgg/
  hMargin-variant owed; alpha_reverified=0 in lane124_7 log.
- t18 A3 51182627109 EXIT:0 shape conjuncts1-4 only, NO RESULT,
  NO axioms printed; D 51183717631 EXIT:0 28/28 axioms
  none/propext; AS wiring 51183946832 EXIT:0 axioms
  propext/none/propext (banked lane124_9_t18_as.slot.log) but
  A3/D were hypotheses at dispatch — merged chunks+S1c owed,
  lane125_6 merged shard (1.1MB) emitted UNCHECKED.
- Coleman t8 cert 51180705836 EXIT:0 (banked slot.log, axioms
  std, EXIT:0 tail) promotions=0; C13 gate lane124_coleman.log
  RESULT+EXIT:0 but lean_checked=0, lift shadow mod3^8 not 3^10,
  sat244_consumed=0. logD5 EXIT:1 x3 (51183863945/51184502318/
  51184970702), calib mod3^10 exact, logD5=0.
- Poitou lemma 51183161395 EXIT:0 projection-only 2 thms,
  axioms_printed=0, consumption=0.
- C19 killed EXIT:0 span5/6: lane124_c19 union80190 (4 shards
  RESULT+EXIT:0), lane124_2 union52488, moonshot251 reciprocal
  26244 + SMT KILLED_AT_BUDGET, moonshot252 automorphisms killed.
- closed_small_assembly target NEVER ran: 51182635182 EXIT:1
  repo_dep h2_free_kills:96 (sorryAx taint in dep axioms, banked
  repo-deps.log), 51184339479 EXIT:1 repo_dep real_quad ring;
  both 1-line fixes in tree, redispatch owed. Fields=6.
- Pronic: gate EXIT:0 fields=6, but GHA 51183150927 EXIT:1
  repo-deps, 51183932807 EXIT:1 48err sorryAx in
  h2_pronic_complete_all_k (banked slot.log). pronic_large_t
  LABELLED_UNDISCHARGED, supplier_wired=0.

## Overclaim flags

- O1 HEAD commit msg "t18A3/Coleman/Poitou EXIT0" bare-Coleman
  overclaims: logD5 EXIT:1, promotions=0, C13 lean_checked=0.
- O2 STATUS:1 "delta t11/C13 EXIT:0 (hC/linkage owed)" — hC is
  DISCHARGED, only linkage owed; wording underclaims/mislabels.
- O3 Stale tokens in logs: lane124_10_moonshot251.log
  isoUsed=1 kerDimUpper19=7; lane125_3_c19_shard*.log isoUsed=1
  kerDimUpper=7, union61024 IN PROGRESS no RESULT/EXIT — never
  quote as killed or as current iso state (isoUsed=0, upper=6).
- O4 Gate/verifier EXIT:0 ≠ Lean EXIT:0: lane125_5 (r4 log),
  lane125_8 (pronic), lane125_9 (fusion), lane124_5/6, lane125_6
  all Lean-unchecked/pending dispatch despite RESULT+EXIT:0 md
  footers. RESULT also prints on EXIT:1 (t14 FP pre-fix x2,
  lane124_delta_slot.log EXIT:1 with std axioms) — acceptance =
  EXIT + axioms + target/head, never RESULT alone.
- O5 lane124_audit F1-F6 still live in canonical: t15/t16 exact
  +2.488271/+2.216737 record-level (alpha_reverified=0) vs
  STATUS/OBLIGATIONS refused-acceptance 4dp lines; saturation
  verify-log no RESULT/EXIT (F4), basis-Γ/C19-NA scope (F5);
  post-apply-bridge-owed stale (F6). Patch fixes F1/F2/F6 wording;
  F4 log-banking still owed.
- O6 "A3 DISCHARGED" (lane124_t18.md title) = shape conjuncts
  1-4 only, no axioms; "AS EXIT:0" = wiring under hypotheses.
  Neither makes t18 cond2 quotable.

## Apply instructions

`git apply drafts/lane126_10_status.patch` then fold README/plan
headlines to match (not in patch scope); bank slot.logs for
51180694468/51180700754/51186168777/51183717631 or keep harvest-md
provenance wording. Decisions still Jason's: BDF08 waiver-vs-fetch,
R3 held, caps frozen.

RESULT lane126_10_status head=a59798d closes=0 delta_paid=t9_only fields=6 promotions=0 patch=drafts/lane126_10_status.patch flags=O1_commitmsg_coleman,O2_status_hC_wording,O3_stale_iso_tokens_inprogress_c19,O4_gate_exit_ne_lean,O5_F1F6_canonical_stale,O6_A3_AS_scope
EXIT:0

Friction footer: headlines lag logs both directions (hC discharged
but STATUS says owed; Coleman EXIT0 headline vs logD5 EXIT:1);
several EXIT:0 claims rest on harvest md, slot.log unbanked.
Rule: bank slot.log beside every harvested run before folding;
footer RESULT must name lean_checked=0 when gate-only. Guessed: nothing.
