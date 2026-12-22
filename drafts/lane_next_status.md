# lane_next (lane10) — canonical status fold, apply-ready patch

**Verdict: H2 OPEN, closes=0, nothing solved/uploadable,
delta_paid t9 only, judgement ~86% unconditional / ~60% LTS
unchanged. Not solved, not closer by this lane (fold only).
Base head `61206ff` on
`Goormaghtigh.goormaghtigh_conjecture.R1.H2`; canonical files
were NOT edited by this lane and nothing was committed --
the patch below is the sole deliverable, in this file only
(disjoint scope). Patch verified: extracted diff
`git apply --check` + apply PASS in a temp copy of the five
canonical files (STATUS.md, README.md, plan.md,
OBLIGATIONS.md, agents.md), 5 files, prepend-only hunks
anchored on the lane123-1 headlines. If head/canonical
files moved, regenerate -- never force.**

## Banked facts folded (RESULT+EXIT in source md/log only)

Real progress: lane123-2 Poitou redispatch DISCHARGED
51171411826 EXIT:0, 11/11 standard axioms, hC+spec+margin/
delta/budget clean; lane123-3 delta t11 51170624170 /
C13 51170634301 EXIT:0 standard x4 (hC #eval-only, linkage
gamma/arch/m1 owed, delta_paid=0 outside t9); lane123-7
post-apply bridge recheck DISCHARGED 51175063366 EXIT:0,
BridgeInputs=6, closed_small_assembly artefact verifier
EXIT:0 but Lean-unchecked (6->5 only on slot PASS+apply);
lane123-8 t18 A2 cond1 DISCHARGED 51174872995 EXIT:0, A3
emitted undispatched, D/AS remain.
Killed/prep, ceilings whole: lane123-5 C19 union 52,434
KILLED EXIT:0 raising=0 span 5/6 gap c5+c6=1 isoUsed=0;
lane123-6 Coleman C13 Route-A finite=1 modulo labels,
promotions=0, lift mod 3^8 not 3^10, Route B missing
log-D5 row; lane123-9 t14 S-witness dispatch-ready, exact
EXIT:0, cert-shape fp_margin +0.952883 != banked +2.1440,
hC not discharged (prefix 170496/220153), unchecked.
Superseded by this fold: lane123-1 "Poitou not
redispatched" and "post-apply bridge recheck owed".
Not folded (no banked RESULT+EXIT): lane123-4 t18sat scan
incomplete (log ends rank 10/11 at p=277) and superseded
by solve121_sat t18 ell5 11/11; lane123-10 moonshot250
script only, no log/md, sat5-unknown premise superseded.
Decisions/caps: none new owed by this fold; caps frozen,
R3 held, no Magma. Queue for coordinator: commit lane123
artefacts, dedupe-check then dispatch A3 /
closed_small_assembly / t14 slots; C19 new producer;
Coleman log-D5/fusion; delta chunked hC + linkage; t18 D/AS.

## Apply (coordinator only)

Extract the diff fence below to a patch file, then
`git apply --check <patch> && git apply <patch>` at head
`61206ff` (fail closed if anchors moved), grep headlines
for `51171411826`, `51175063366`, `51174872995` present in
STATUS.md, and commit the five canonical files exact-path
with this sheet; exclude pycache/bulk logs.

```diff
--- a/STATUS.md
+++ b/STATUS.md
@@ -1,4 +1,50 @@
 # Status — R1_H2
+
+**Lane_next fold 2026-12-22 (lane123-2/3/5/6/7/8/9 banked
+facts at head `61206ff`; supersedes lane123-1 fold below
+where they conflict, incl. its Poitou-not-redispatched and
+post-apply-bridge-recheck-owed lines). Verdict: H2 OPEN,
+closes=0, nothing solved/uploadable; judgement unchanged
+~86% unconditional / ~60% LTS; delta_paid at t9 only.**
+Real progress: (1) Poitou redispatch DISCHARGED: run
+51171411826 EXIT:0, 11/11 axioms standard, sorryAx=0; hC +
+checkBDDFMargin_spec + margin/delta/budget t10sub clean
+(`drafts/lane123_2_poitou.md`). Delta t11/C13 slots PASS:
+51170624170 / 51170634301 EXIT:0, axioms standard x4 each,
+#eval as expected (`drafts/lane123_3_delta.md`) -- but hC
+subset margin is #eval-only there, linkage gamma/arch/m1
+owed, so delta_paid still 0 outside t9. (2) Assembly:
+post-apply bridge recheck DISCHARGED, run 51175063366
+EXIT:0 standard axioms, BridgeInputs still 6 fields;
+`closed_small_assembly` artefact emitted + coverage
+verifier EXIT:0 but Lean-UNCHECKED/not on ref -- fields
+6->5 only if its slot passes and integrator applies
+(`drafts/lane123_7_assembly.md`). (3) t18 enlarged bridge
+A2 cond1 DISCHARGED, run 51174872995 EXIT:0 (11s);
+A3 emitted, verifier EXIT:0, NOT dispatched/not on ref;
+D + AS assembly remain, no single cond2 theorem yet
+(`drafts/lane123_8_t18bridge.md`). Killed/prep, no closure:
+C19 deg9/deeper-pullback v-first union 52,434 KILLED
+EXIT:0, raising=0, span 5/6 gap c5+c6=1, isoUsed=0
+(`drafts/lane123_5_c19.md`); Coleman C13 Route-A finite
+conjunction re-verified EXIT:0, slice_true_ann_modulo_
+labels=1, promotions=0, true_ann_fused=0, lift shadow
+certified mod 3^8 not 3^10, Route B blocked on Coleman
+log row of D5 (`drafts/lane123_6_coleman.md`); t14 delta
+S-witness wiring dispatch-ready, exact checker EXIT:0,
+cert-shape fp_margin +0.952883 (not banked +2.1440),
+hC NOT discharged (prefix 170496/220153 entries, literal
+infeasible), Lean-unchecked/undispatched, delta_paid=0
+(`drafts/lane123_9_deltaconsume.md`). Not folded (no
+banked RESULT+EXIT): lane123-4 t18sat scan incomplete
+(log ends rank 10/11 at p=277, no RESULT/EXIT) and in any
+case superseded by solve121_sat t18 ell5 11/11 above;
+lane123-10 moonshot250 script only, no log/md, premise
+(t18 sat5 unknown) superseded likewise. Queue: dispatch
+A3 + closed_small_assembly + t14 deltaconsume slots
+(after commit, dedupe by slot.log target first); C19 new
+producer; Coleman log-D5/fusion; delta hC chunked +
+linkage; t18 D/AS. Detail: `drafts/lane_next_status.md`.
 
 **Lane123-1 fold 2026-12-22 (solve121 + moonshot244 verify,
 head `88b7b30`; supersedes lane122 fold below where they
--- a/README.md
+++ b/README.md
@@ -14,6 +14,25 @@
 material additionally credits **OpenAI** (formalized cyclic spectral
 inequality, `openai/math` @ `d8a83e95f278`) and **Tariolle**
 (arXiv:2612.26449).
+
+## Status delta 2026-12-22 (lane_next fold, lane123-2/3/5/6/7/8/9, head `61206ff`)
+
+H2 remains **OPEN**, closes=0, nothing solved/uploadable;
+estimate ~86% unconditional / ~60% LTS (judgement, unchanged);
+$\delta_{\mathrm{class}}$ paid at t9 only. Poitou redispatch
+DISCHARGED (51171411826 EXIT:0, 11/11 standard axioms) and
+delta t11/C13 slots PASS (51170624170/51170634301 EXIT:0;
+hC #eval-only, linkage owed, delta_paid=0 outside t9);
+post-apply bridge recheck DISCHARGED (51175063366 EXIT:0,
+BridgeInputs 6 fields; closed_small_assembly artefact
+Lean-unchecked, 6->5 only on slot PASS+apply); t18 A2 cond1
+DISCHARGED (51174872995 EXIT:0), A3 emitted undispatched,
+D/AS remain. C19 v-first union 52,434 KILLED EXIT:0, span
+5/6 gap c5+c6=1; Coleman C13 promotions=0, lift mod 3^8
+not 3^10, Route B missing log-D5 row; t14 S-witness wiring
+dispatch-ready unchecked, hC not discharged. Lane123-4/10
+not folded (no banked RESULT+EXIT; t18 sat5 already 11/11).
+See STATUS.md lane_next headline.
 
 ## Status delta 2026-12-22 (lane123-1 fold, solve121+moonshot244, head `88b7b30`)
 
--- a/plan.md
+++ b/plan.md
@@ -1,4 +1,27 @@
 # Plan — R1.H2 (even length)
+
+## Execution fold 2026-12-22 (lane_next, lane123-2/3/5/6/7/8/9, head `61206ff`; supersedes below where conflicts)
+
+Verdict: H2 OPEN, closes=0, nothing solved/uploadable;
+judgement unchanged ~86% unconditional / ~60% LTS;
+delta_paid t9 only. Real: Poitou redispatch DISCHARGED
+51171411826 EXIT:0 11/11 standard; delta t11/C13 PASS
+51170624170/51170634301 EXIT:0 (hC #eval-only, linkage
+gamma/arch/m1 owed, delta_paid=0 outside t9); post-apply
+bridge recheck DISCHARGED 51175063366 EXIT:0, fields=6,
+closed_small_assembly artefact verifier EXIT:0 but
+Lean-unchecked (6->5 only on slot PASS+apply); t18 A2
+cond1 DISCHARGED 51174872995 EXIT:0, A3 emitted
+undispatched, D/AS remain. Killed/prep: C19 union 52,434
+KILLED EXIT:0 span 5/6; Coleman C13 promotions=0, lift
+mod 3^8 not 3^10, Route B missing log-D5; t14 S-witness
+dispatch-ready unchecked, hC prefix 170496 infeasible
+literal. Not folded: lane123-4 (incomplete, no RESULT/
+EXIT, superseded by solve121_sat 11/11), lane123-10
+(script only). Queue: commit+dispatch A3,
+closed_small_assembly, t14 slots (dedupe first); C19 new
+producer; Coleman log-D5/fusion; delta hC+linkage; t18
+D/AS. Full fold: STATUS.md lane_next.
 
 ## Execution fold 2026-12-22 (lane123-1, solve121+moonshot244, head `88b7b30`; supersedes below where conflicts)
 
--- a/OBLIGATIONS.md
+++ b/OBLIGATIONS.md
@@ -13,6 +13,26 @@
 wiring/statement-match owed), OPEN, OPEN-PUBLISHED, VACUOUS
 (field assumes nothing; restate before discharge), DRAFT, SUPERSEDED.
 Owner is a suggested role; no owner is recorded in the repo.
+
+Dated delta 2026-12-22 (lane_next fold, lane123-2/3/5/6/7/8/9,
+head `61206ff`; supersedes lane123-1 delta below where they
+conflict): H2 OPEN, closes=0, delta_paid t9 only, 86/60
+judgement unchanged. (i) Poitou hC redispatch DISCHARGED
+51171411826 EXIT:0, 11/11 standard axioms, sorryAx=0 --
+rows citing "not redispatched" superseded; delta t11/C13
+51170624170/51170634301 EXIT:0 standard x4, but hC there
+is #eval-only and gamma/arch/m1 linkage owed, so no delta
+row moves, delta_paid=0 outside t9. t14 S-witness wiring
+exact EXIT:0, Lean-unchecked, hC not discharged.
+(ii) BridgeInputs still 6: post-apply recheck DISCHARGED
+51175063366 EXIT:0; closed_small_assembly artefact
+Lean-unchecked, no field discharged yet. (iii) t18 A2
+cond1 DISCHARGED 51174872995 EXIT:0; A3 undispatched,
+D/AS owed, no single cond2 theorem. (iv) C19 span 5/6
+gap c5+c6=1 (union 52,434 KILLED EXIT:0); Coleman C13
+promotions=0, lift shadow mod 3^8 not 3^10, Route B
+missing log-D5 row. Lane123-4/10 carry no banked
+RESULT+EXIT and move no row (t18 sat5 already 11/11).
 
 Dated delta 2026-12-22 (lane123-1 fold, solve121+moonshot244,
 head `88b7b30`; supersedes lane122 delta below where they
--- a/agents.md
+++ b/agents.md
@@ -5,6 +5,23 @@
 `x^2 + x + 1 = R_{2t}(y)` in desk letters (y small base, x large base).
 Exact statement: see `README.md`. Current state: see `STATUS.md`
 (single source of truth; README/plan.md link there and never contradict it).
+
+## Lane_next integration note (2026-12-22)
+
+- Dedupe before every dispatch, even when the brief asserts
+  not-dispatched: lane123-2 (Poitou 51171411826) and
+  lane123-3 (delta t11/C13) had already run; lane123-7/8
+  briefs were stale on apply/blocker state. Rule: list
+  recent heavy-slot runs and identify target via
+  `gh run view --log` slot.log target+head before
+  dispatching; a stale .md "dispatched=0" is not evidence.
+  Measure: zero duplicate dispatches in lane123.
+- A lane is banked only with RESULT+EXIT in its own log/md:
+  lane123-4 (scan log ends mid-run, no RESULT/EXIT) and
+  lane123-10 (script only) were not folded, and their
+  t18-sat5-unknown premise was already superseded by
+  solve121_sat 11/11. Fold scripts must fail closed on a
+  missing RESULT/EXIT rather than quote partial ranks.
 
 ## Lane123-1 integration note (2026-12-22)
 
```

RESULT lane_next_status base=61206ff patch_files=5_STATUS_README_plan_OBLIGATIONS_agents apply_check=temp_PASS canonical_edited=0 committed=0 folded=lane123_2_3_5_6_7_8_9 poitou=51171411826_EXIT0 delta_t11_C13=EXIT0_hC_eval_only bridge_recheck=51175063366_EXIT0_fields6 t18_A2=51174872995_EXIT0_A3_undispatched c19=KILLED_span5/6 coleman_prom0_lift3^8 t14_unchecked_hC_owed not_folded=lane123_4_incomplete_lane123_10_script_only delta_paid=t9_only closes=0 judgement=86/60_unchanged
EXIT:0

## Friction footer
- Trouble: brief state stale across lane123 (2/3 already
  dispatched, 7 apply done, 8 blocker fixed, 4/10 premises
  superseded by solve121_sat) -- folded correction
  explicitly, dedupe-by-slot.log-target rule added to
  agents.md in the patch. Measure: zero duplicate
  dispatches, zero partial-rank quotes in this fold.
- Trouble: disjoint scope vs canonical fold -- resolved as
  apply-ready patch embedded in this sole file, temp-apply
  verified, canonical files untouched. Rule: status lane
  under disjoint scope ships patch+apply-check, never edits
  canonical files directly.
