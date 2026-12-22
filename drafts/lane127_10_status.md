# lane127-10 audit/status/territory — head 8ff14b7

Verdict: **H2 OPEN, closes=0, delta_paid t9 only, ~86%/~60%
judgement unchanged, fields=6, promotions=0.** STATUS.md still
tops at lane123 fold. `drafts/lane126_10_status.patch` still
`git apply --check`-applies but is STALE — do NOT apply it
(head a59798d; misses lane126-1..7 + lane125_2 dep7 chain;
three claims superseded, §2). Apply instead
`drafts/lane127_10_status.patch` (lane124+125+126 fold,
STATUS+OBLIGATIONS, apply-check verified this lane).
No canonical edit, no commit, no dispatch by this lane.
Acceptance rule used throughout: EXIT + axioms + target/head;
RESULT alone never suffices (RESULT prints on EXIT:1);
gate/verifier EXIT:0 ≠ Lean EXIT:0.

## 1. Quotable claims (banked RESULT+EXIT / slot.log)

Span/discharge:
- C19 span 5/6, gap c5+c6=1, iso DISCHARGED isoUsed=0,
  kerDim=kerDimUpper=6, GRH=1 (solve121 51168049992
  RESULT+EXIT:0, exactTests105<cap120; STATUS lane123-1 fold).
  Every lane123-126 C19 RESULT re-asserts 5/6->5/6 raising=0.
- t17 iso discharged, t18 span 11/11, t12 span 7/7: fold-sourced
  (STATUS lane114-117 fold), not re-verified this lane; quote
  only with their ceilings (GRH=1, cond2/bridge owed).
- Delta hC t11 51180694468 EXIT:0 axioms std x8, C13
  51180700754 EXIT:0 — harvest-md evidence ONLY, slot.logs
  unbanked (lane126-10). Quotable with that provenance;
  linkage owed, delta_paid unmoved.
- t14 FP bin cert 51186168777 @d2e1946 EXIT:0, binAgg=46647789,
  scaled margin 726401, axioms std x4 sorryAx=0 (lane125_1/7
  harvests agree). hTerm/hAgg/hMargin owed — no t14 payment.
- Coleman C13 gate 51187575726 EXIT:0, banked slot.log
  `lane126_3_coleman_slot51187575726.log`, axioms std x4, no
  RESULT (lean kind). Shadow mod3^8, 10 labelled inputs,
  promotions=0. L2 C13 finite/code audit PASS (lane126_3
  RESULT+EXIT:0, 34/34) — label not discharged.
- Saturation lane126_6 RESULT+EXIT:0 banked log: C13 sat3=1
  second-method confirmed, t8 sat3=1 extension (rank3/3).
  CAS only; N engine (PARI hyperellcharpoly) shared with
  moonshot244; other slices not rechecked there.
- Pronic wiring/BHV consumer 51188284797 @499dadd EXIT:0
  axioms std (lane126_7 log): h2_pronic_complete_all_k std.
  Matveev LABELLED, BHV OPEN-PUBLISHED, seq bridge owed,
  pronic_large_t LABELLED, supplier_wired=0.
- t18 A3 51182627109 EXIT:0 shape conjuncts1-4 (no
  RESULT/axioms), D 51183717631 EXIT:0 28/28, AS wiring
  51183946832 EXIT:0 under hypotheses. Merged AS (lane125_6)
  + S1c (lane126_4) Lean NOT_RUN — t18 cond2 NOT quotable.
- Margins: t15 +2.488271 / t16 +2.216737 record-level only,
  alpha_reverified=0, GRH=1 (lane124_audit). Never bare-exact,
  never 4dp-as-exact. t14 726401 as above, alpha_reverified=0.
- Assembly fields=6 exact; dep5/dep6 fixes verified EXIT:0
  inside 51188301572; dep7 EXIT:1 at 499dadd (banked gha log).

## 2. Stale / false / overclaim flags (plain)

- S1 lane126-10 patch STALE, do not apply (superseded by
  lane127 patch). Its O3 "lane125_3 union61024 IN PROGRESS no
  RESULT/EXIT" is now FALSE: 4 shard logs + combined log all
  banked RESULT+EXIT:0, union61024 KILLED. Header banner in
  those logs still prints isoUsed=1/kerDimUpper=7 (crack33
  import) while RESULT lines correctly say 0/6 — banner token
  stale, RESULT quotable. Same banner in lane126_1 (noted
  there) and moonshot251 RESULT itself (isoUsed=1) — never
  quote those tokens as current iso state.
- S2 lane126-10 "C13 lean_checked=0" superseded by
  51187575726 EXIT:0 banked (lane126_3). "Pronic BHV sorryAx=1
  51183932807" superseded by 51188284797 EXIT:0 std.
  "closed_small fixes in tree, redispatch owed" superseded:
  chain advanced to dep7, still EXIT:1 at 499dadd; dep7b
  imports at 8ff14b7, run 51189651898 unharvested at writing —
  dep7-fixed and fields=5 both UNQUOTABLE until harvest.
- S3 lane126_2 title "discharged in Lean (unchecked)" is an
  overclaim in wording: r4(ii) proof written, verifier EXIT:0,
  lean_checked=pending_dispatch, off-ref. Ingredient paid
  only on slot PASS. Same class: lane125_5/8/9, lane126_3 lean
  shard, lane126_4 S1c, lane125_6 — gate EXIT:0, Lean unchecked.
- S4 lane125_4_coleman.{py,log}: log truncated, no RESULT, no
  EXIT, no md. UNQUOTABLE; treat as dead/in-flight unknown,
  re-staff or harvest before citing anything from it.
- S5 STATUS:1 "delta t11/C13 EXIT:0 (hC/linkage owed)" —
  hC discharged, only linkage owed (lane126-10 O2, still live
  until lane127 patch applied). Head commit a59798d msg bare
  "Coleman EXIT0" overclaims (logD5 EXIT:1, promotions=0).
- S6 lane126_6 headline "extension landed" quotable only as
  CAS saturation extension; not Lean, not promotion, C19
  full-Gamma saturation still NA (span 5/6).
- S7 No lane125_2/lane126_8/lane126_9 artefacts in tree
  (lane125_2 = commits 499dadd/8ff14b7 only). Briefs citing
  those lane numbers as sheets will miss.

## 3. C19 territory ledger — killed, do not re-run

All span 5/6->5/6, raising/hits=0, GRH=1 unless noted.
Pre-iso arms carry stale isoUsed=1/kerDimUpper=7 tokens (§2 S1);
kill verdicts stand, tokens do not.

Exhausted boxes (whole box accounted):
- deg17 w7 |coeff|<=3 (crack102): 72/72 half-lanes,
  2,110,524,416 tested, box_exhausted=1 (lane121_c19
  RESULT+EXIT:0). No cell/half remains.
- (16,8)|2| c0>0 half (lane122_c19/b): 210,038,400 accounted
  (probe 26,155,904 + rest 78,451,456 + c0=2 105,431,040),
  kill c0pos-half only. c0<0 half NOT killed by this — do not
  quote whole-box exhaustion.
- Ternary a=1 v-first through w-deg10: lane126_1 A1D10 union
  118,096 (+2 excluded_old sparse pair = raw 118,098) EXIT:0
  8 shards. Subsumes priced-not-run A1D10; earlier a=1 arms
  below are subsets/overlaps, not new territory.

Killed v-first/pullback unions (exact arm definitions in sheets):
- solve121_c19 union 47,576 (DENSE+PULL+A79+A3D8) EXIT:0;
  solve121_moon structured-u (armB 6,993,000) KILLED.
- lane123_5 union 52,434 (A1D9+PULL2, excl 54) EXIT:0.
- lane124_c19 union 80,190 (PULL3+A579D8+Y3D6) EXIT:0.
- lane124_2 union 52,488 (A1113+A579D8, nontrivial=9) EXIT:0.
- lane125_3 union 61,024 dense height-2 w-deg6 (raw 61,042,
  excl 18) EXIT:0 4 shards.
- moonshot240 quad-v norm/trace 6,318 cases KILLED;
  moonshot241 parity/ternary/half-integer unions 24,594 +
  23,778 KILLED; moonshot245 rational v=a/b 45,927 pairs
  KILLED; moonshot251 reciprocal union 26,244 KILLED +
  SMT dense box u[-3,3]v[-15,15]q[-64,64] KILLED_AT_BUDGET
  (unknown at m12/m18 — budget kill, NOT exhaustion; do not
  quote as proved-empty, do not re-run same budget).
- moonshot239 C19 arm: 0 raising / 20,484 distinct u KILLED
  (t12 arm live/full — slice-specific, do not cross-quote).

Killed routes (not boxes): moonshot242 Eisenstein sieve,
243 continued-fraction (kmax40, phi1_hits=0), 246 q-saturation
obstructed 6/6, 247 Richelot/Göpel 6/6, 249 isogeny-character
0/12, 252 automorphisms/quotient all t=3..19, 253 root-number
parity W(J19)=+1. Saturation 244/250/254 are t18/Coleman-ell
territory, not C19 producers.

Priced, NOT killed (do not ledger as dead): quad pullback
w-deg9 118,098; dense height-2 w-deg7 308,126 raw; a=3 w-deg9
39,366 (lane126_1); u-first (17,8)|2| gated by lane122
hit-first rule. Shard sizing: ~15k v/shard at timeout300
under swarm load (lane126_1 4x29,524 died, 8x14,762 banked).

## 4. Apply instructions

`git apply drafts/lane127_10_status.patch` (verified
apply-check at 8ff14b7); do NOT also apply lane126-10 patch.
Then: bank slot.logs 51180694468/51180700754 or keep
harvest-md provenance; harvest 51189651898 before any
fields/dep7 claim; commit+dispatch off-ref shards
(lane126_2, lane125_6, lane126_3/4 lean, lane125_8) in
coordinator order. Decisions Jason's: BDF08 waiver-vs-fetch,
R3 held, caps frozen.

RESULT lane127_10_status head=8ff14b7 closes=0 delta_paid=t9_only fields=6 promotions=0 patch=drafts/lane127_10_status.patch patch_apply_check=1 lane126_patch=STALE_do_not_apply flags=S1_O3_false_banner_stale,S2_C13_pronic_dep7_superseded,S3_r4_title_overclaim,S4_lane125_4_unquotable,S5_status_hC_wording,S6_sat_scope,S7_missing_lane_sheets c19_ledger=deg17_exhausted,c0pos_half,ternary_a1_wdeg10,unions_47576_52434_80190_52488_61024_118096
EXIT:0

Friction footer: status patches go stale within one swarm
round (lane126-10 patch superseded before application;
head moved a59798d->8ff14b7, 7 sibling lanes landed).
Rule: fold patches name head + superseded patch explicitly,
and coordinator applies or kills a fold patch same round;
banner tokens imported from crack33 (isoUsed=1) keep
poisoning new logs — fix banner at source. Guessed: nothing;
t17/t18/t12 spans fold-sourced, flagged as such.
