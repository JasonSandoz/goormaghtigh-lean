# lane124-5 assembly — BridgeInputs fields / closed_small
Verdict: H2 OPEN ~86% uncond / ~60% LTS (judgement), closes=0,
delta_paid t9 only. Fields = **6** exact at head 03f0dea
(= origin Goormaghtigh.goormaghtigh_conjecture.R1.H2).
closed_small_assembly artefact is now ON REF and dispatched
this lane (run 51183532840); fields5 NOT quotable until that
slot (or its post-fix rerun) EXIT:0 + standard axioms.
No commit this lane; this file only.

## 1. Exact fields count (tree, verified this lane)
`h2_spectral_bridge_full.lean:3104` structure BridgeInputs,
6 fields: hg (:3108), closed_small_assembly (:3114),
pronic_large_t (:3123), closed_small_t (:3128), curve_A
(:3137), curve_B (:3141). No curve_B_small field (applied
c95ce64, 7->6; post-apply bridge slot 51175063366 EXIT:0).
Independent check re-run this lane:
`python3 -u drafts/lane123_7_assembly.verify.py` EXIT:0 —
coverage=1 branches=323 frontier=538 closed52=52 rem=647,
bridge_fields6=1, curve_B_small_no_field=1, field list as
above. Sole use site of the field: `no_rawSol`
`H.closed_small_assembly s hsmall` (bridge :3438).

## 2. closed_small / closed_small_assembly artefacts
Artefact `drafts/lane123_7_assembly.lean` (784 lines, tracked
at 03f0dea — lane_next's "untracked/not on ref" is superseded):
imports bridge/frontier/closed52/trackB_closed (:1-4);
`closed_small_assembly_of_rawSol` :82 (field type verbatim);
`BridgeInputs5` :752 (5 fields, types verbatim),
`BridgeInputs5.toBridgeInputs` :766, `no_rawSol5` :776,
#print axioms x3 :780-782, no sorry/admit (grep this lane).
Bridge doc comment :3111-3113 still says discharge file
"absent" — stale, fold on apply.
Known blocker, still present at 03f0dea (verified this lane):
`h2_free_kills.lean:96`
`(Nat.prime_dvd_prime_iff_eq hp (by norm_num))` — norm_num
without NormNum.Prime cannot prove `Nat.Prime 3` at pin;
frontier (:3) and trackB_closed (:8) both import free_kills,
so the assembly chain hits it at repo_dep #5. Prior evidence
@61206ff: frontier slot 51179451981 + trackB slot 51179470355
both EXIT:1 identical first-dep error; closed52 slot
51179461080 EXIT:0 standalone. Until fixed, free_kills lemmas
carry sorryAx — fix is load-bearing for axioms, not cosmetic.

## 3. GHA dispatch / verification (this lane)
Dispatched 2026-12-22T22:13:09Z, ref
Goormaghtigh.goormaghtigh_conjecture.R1.H2 @03f0dea,
kind=lean oai=true timeout_minutes=120
target=drafts/lane123_7_assembly.lean, 18 repo_deps exactly
as drafts/lane123_7_assembly.md integrator sheet
(t20_t21, t22, mod4_kill, bridge, free_kills, real_quad,
small_unit, zone5, frontier, closed52, quad_ideal, hensel,
trackB_engine, small_bases, qadic, ruleB, helpers,
trackB_closed) → **run 51183532840**.
Harvest: run 51183532840 completed **failure** @03f0dea.
No slot.log (failed in repo_deps stage; artifact =
repo-deps.log + oai.log, copied to
drafts/lane124_assembly.repo-deps.log). REPO_DEP EXIT:0 x4
(t20_t21, t22, mod4_kill, bridge — bridge re-verified at
03f0dea), then dep #5 h2_free_kills EXIT:1:
`h2_free_kills.lean:96:58: error: unsolved goals ⊢ Nat.Prime 3`;
sorryAx in h2_not_mod_three_eq_one + h2_odd_t_of_mod_three_eq_two.
Assembly target never reached — this is the known blocker
reproduced at current head, NOT an assembly-artefact failure.
Fields remain 6; fields5 not quotable.

## 4. Prep to fields5 (integrator, in order)
1. Apply 1-line fix (shared file, out of this lane's scope):
```diff
--- a/h2_free_kills.lean
+++ b/h2_free_kills.lean
@@ -93,7 +93,7 @@
-    have hp_eq : p = 3 := (Nat.prime_dvd_prime_iff_eq hp (by norm_num)).mp h3
+    have hp_eq : p = 3 := (Nat.prime_dvd_prime_iff_eq hp Nat.prime_three).mp h3
```
2. Commit fix (+ this file). Redispatch piece slots frontier
   + trackB_closed verbatim from drafts/lane_next_assembly.md;
   both must EXIT:0 (REPO_DEP lines) — next chain error, if
   any, surfaces there attributed, cheap.
3. Redispatch assembly slot exactly as §3. On EXIT:0 +
   axioms standard/sorryAx=0 for closed_small_assembly_of_rawSol
   + no_rawSol5: fields5 apply = delete closed_small_assembly
   field (:3109-3115 incl. doc) from bridge, supply
   closed_small_assembly_of_rawSol at use site :3438 (inline
   artefact proof or import it — BridgeInputs5/toBridgeInputs/
   no_rawSol5 in artefact :752-778 is the ready wiring if
   keeping 6-field structure during transition), fix stale
   doc :3111, redispatch bridge oai=true
   (repo_deps t20_t21/t22/mod4_kill + assembly chain),
   fold STATUS/OBLIGATIONS. Only then quote fields=5.
   Remaining 5: hg, pronic_large_t, closed_small_t, curve_A,
   curve_B — all walls (OAI closure / Matveev / Chabauty-
   Coleman-delta); closed_small is the last finite-assembly
   field, so no further cheap discharge after it.

RESULT lane124_assembly fields=6_exact slot=51183532840_EXIT1_repo_dep5_free_kills96 assembly_target_not_reached fields5_prep_ready closes=0 delta_paid=t9_only H2_open
EXIT:0
## Friction
- Trouble: brief "fields6, closed_small prep fields5" was
  accurate, but the 1-line free_kills fix identified by
  lane_next (@61206ff) is still unapplied at 03f0dea, so the
  assembly dispatch — now possible since the artefact landed
  on ref — deterministically dies at repo_dep #5 before
  checking the artefact; a deps-stage failure also yields no
  slot.log/RESULT, only repo-deps.log REPO_DEP lines.
- Rule: a named 1-line blocker fix is integrator-critical-path
  and lands in the same fold that identifies it; assembly
  slots are not redispatched until the blocker commit is on
  ref (piece slots frontier/trackB first, per §4).
- Measure: integrator commits Nat.prime_three fix, piece
  slots EXIT:0, assembly slot EXIT:0 + standard axioms,
  fields 6->5 applied; another assembly dispatch pre-fix, or
  quoting fields5 from artefact existence, = failure.
