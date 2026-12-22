# lane_next assembly — BridgeInputs next discharge (Lane6)
Verdict: H2 OPEN ~86% uncond / ~60% LTS (judgement), closes=0,
delta_paid t9 only. Brief said "7 fields next discharge": STALE.
Tree at head 61206ff (= origin ref): BridgeInputs has **6**
fields — hg, closed_small_assembly, pronic_large_t,
closed_small_t, curve_A, curve_B
(`h2_spectral_bridge_full.lean:3104`). curve_B_small was
discharged (slot 51168232789 EXIT:0) and APPLIED c95ce64
(7->6); post-apply bridge recheck discharged by lane123-7
(slot 51175063366 EXIT:0, axioms standard, sorryAx=0).
Scope: this file only, disjoint, no commit.

## Next field: closed_small_assembly (artefact exists, unchecked)
Cheapest of the 6 (hg = OAI 774-module closure beyond venue;
pronic_large_t Matveev-external; closed_small_t/curve_A/
curve_B Chabauty/Coleman/delta walls). Artefact
`drafts/lane123_7_assembly.lean` (784 lines, other lane,
UNTRACKED — not on ref, so heavy-slot guard would REFUSE it;
no-commit scope here cannot land it): proves field type
verbatim `closed_small_assembly_of_rawSol`, BridgeInputs5 +
toBridgeInputs + no_rawSol5, #print axioms x3, no sorry/admit.
Coverage verifier re-run this lane:
`python3 drafts/lane123_7_assembly.verify.py` EXIT:0
(coverage=1 branches=323 frontier=538 closed52=52 rem=647,
fields6=1). Static audit this lane: repo_deps order in
lane123-7 dispatch string is topologically valid against
actual imports (frontier<-free/real_quad/small_unit/zone5;
trackB_closed<-quad/hensel/free/engine/ruleB/helpers;
ruleB<-qadic<-small_bases/quad/hensel); signatures match
(closed_small_52 :1674 conclusion list = pronic19 :3031
verbatim; h2_trackB_closed :1254; frontier h2_y<N> ht+hsum;
not_mod12_four is `!=` form, `(not_mod12_four s h).elim` ok).
Residual risks only Lean can settle: repunit defeq at 323
exacts, pronic19 unfold at 52 exacts, 323-branch rcases cost.

## Patch/dispatch executed this lane
The one executable step without commit: pre-check the three
imported pieces on-ref (never previously GHA-dispatched as
targets; grep of drafts/*.md+STATUS found no prior dispatch),
validating lane123-7's repo_deps chain before integrator
spends the assembly slot. Dispatched 2026-12-22, ref
Goormaghtigh.goormaghtigh_conjecture.R1.H2 @61206ff,
kind=lean oai=false timeout=120:
- 51179451981 target=h2_frontier_62_to_2000_rq.lean
  repo_deps="h2_free_kills.lean h2_real_quad_theory1.lean
  h2_small_unit_and_squares.lean h2_zone5_cuts_and_nagell.lean"
- 51179461080 target=h2_closed_small_52.lean (no repo_deps)
- 51179470355 target=h2_trackB_closed.lean
  repo_deps="h2_free_kills.lean quad_ideal_bridge.lean
  hensel_split.lean h2_trackB_engine.lean
  small_bases_3_4_7.lean qadic_aligned_jay.lean
  h2_trackB_ruleB.lean h2_trackB_helpers.lean"
Harvest (all @61206ff):
- 51179461080 closed_small_52: **EXIT:0**, elapsed 34s.
  Piece checks standalone at pin.
- 51179451981 frontier: **EXIT:1 in repo_deps**, first dep:
  `h2_free_kills.lean:96:58: error: unsolved goals ⊢ Nat.Prime 3`
  (sha256 8830797d...). Frontier itself never reached.
- 51179470355 trackB_closed: **EXIT:1, identical** first-dep
  error h2_free_kills.lean:96:58. Chain never reached.
Root cause: `h2_free_kills.lean:96`
`(Nat.prime_dvd_prime_iff_eq hp (by norm_num))` — norm_num
without NormNum.Prime extension cannot prove `Nat.Prime 3`
at pin. Same bug class already fixed in mod4 kill via
`Nat.prime_three` (`h2_y_mod4_eq2_kill.lean:130`). Only
instance in the whole 18-file chain (grep this lane).
Until fixed, `h2_not_mod_three_eq_one` /
`h2_odd_t_of_mod_three_eq_two` carry sorryAx (slot axioms
lines) — trackB_closed consumes the former, so this fix is
load-bearing for axioms cleanliness, not cosmetic.
**Consequence: lane123-7's integrator dispatch as written
would fail at repo_dep #5 (h2_free_kills) before checking
the assembly artefact.** This lane's pre-check found it
without spending that slot / misreading it as assembly
failure.

## Exact patch for integrator (1 line, shared file — out of
this lane's disjoint scope, not applied here)
```diff
--- a/h2_free_kills.lean
+++ b/h2_free_kills.lean
@@ -93,7 +93,7 @@
-    have hp_eq : p = 3 := (Nat.prime_dvd_prime_iff_eq hp (by norm_num)).mp h3
+    have hp_eq : p = 3 := (Nat.prime_dvd_prime_iff_eq hp Nat.prime_three).mp h3
```
Then, in order: (1) commit patch + drafts/lane123_7_assembly.*
(+ this file); (2) redispatch the two failed piece slots
above verbatim (frontier + trackB_closed) — both must
EXIT:0 with REPO_DEP EXIT:0 lines, else next chain error
surfaces there cheaply; (3) dispatch assembly exactly as
in drafts/lane123_7_assembly.md (kind=lean oai=true
target=drafts/lane123_7_assembly.lean, 18 repo_deps);
(4) on EXIT:0 + standard axioms (sorryAx=0): delete
closed_small_assembly field, inline/import discharge,
fields 6->5, redispatch bridge oai=true, fold docs.
Do NOT re-apply curve_B_small; do NOT quote 5 fields before
step (3) passes. No field discharged this lane; fields=6.

## RESULT / EXIT
RESULT lane_next_assembly verdict=brief_stale_fields6_not7_next_closed_small_assembly_artefact_unchecked_blocker_found_h2_free_kills96_norm_num_prime3_patch_exact closed52_slot=51179461080_EXIT0 frontier_slot=51179451981_EXIT1_repo_dep trackB_slot=51179470355_EXIT1_repo_dep fields=6 closes=0 delta_paid=t9_only H2_open
EXIT:0
## Friction footer
- Trouble: brief stale by one field (7 vs 6, curve_B_small
  already applied); next-field artefact exists but is
  untracked/other-lane, so "execute dispatch" cannot target
  it under no-commit disjoint scope; the executable residue
  (piece pre-checks) exposed a latent pin break in
  h2_free_kills:96 that would have sunk the integrator
  assembly slot at repo_dep stage and tainted axioms via
  sorryAx in two lemmas.
- Rule: assembly briefs pin head+field list; before any
  multi-dep assembly dispatch, pre-dispatch each imported
  piece as its own target (parallel per-target) so chain
  breaks surface attributed, not as assembly failure;
  `Nat.Prime <lit>` goals use `Nat.prime_three`-style terms
  or import NormNum.Prime — bare norm_num is void at pin.
- Measure: integrator applies 1-line patch, frontier+
  trackB piece slots EXIT:0, then assembly slot EXIT:0 and
  fields 6->5; re-deriving coverage, re-applying
  curve_B_small, or dispatching assembly before the
  free_kills fix = failure.
