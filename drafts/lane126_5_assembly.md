# lane126_5_assembly — BridgeInputs fields6 -> 5 verification/dispatch
Verdict: H2 OPEN, closes=0, delta_paid t9 only. Fields=6 exact
(hg, closed_small_assembly, pronic_large_t, closed_small_t,
curve_A, curve_B; bridge structure :3104, verify.py EXIT:0
coverage=1 branches=323 frontier=538 closed52=52 rem=647
bridge_fields6=1). Fields5 NOT quotable yet: assembly target
still never reached; chain now dies at repo_dep #7.
No commit, no local Lean; only drafts/lane126_5_assembly.*.

## Dispatch executed (on-ref only)
2026-12-22T22:37:25Z, ref
Goormaghtigh.goormaghtigh_conjecture.R1.H2, kind=lean oai=true
timeout_minutes=120 target=drafts/lane123_7_assembly.lean,
18 repo_deps verbatim lane123_7 sheet -> run 51188301572
@499dadd (head had advanced a59798d->499dadd lane125_2 dep7
Coprime imports between brief and dispatch; Ring dep6 fix
95d235a + Nat.prime_three dep5 fix 41c8767 both ancestors).
Dedupe checked: no assembly run at a59798d (51187581721=t18_d,
51187575726=coleman_gate).

## Result 51188301572: FAILURE in Build repo deps, target not reached
REPO_DEP EXIT:0 x6: t20_t21, t22, y_mod4_kill, bridge,
free_kills (dep5 fix verified: h2_not_mod_three_eq_one +
h2_odd_t_of_mod_three_eq_two now [propext, Classical.choice,
Quot.sound], sorryAx gone), real_quad_theory1 (dep6 Ring fix
verified: 5/5 axioms standard/[propext,Quot.sound], sorryAx=0).
Dep #7 h2_small_unit_and_squares.lean EXIT:1, exactly 2 errors:
- :138:26 Unknown identifier `sub_dvd_pow_sub_pow`
- :1010:26 Invalid field `isCoprime` (no Eq.isCoprime)
sorryAx taint in that dep: h2_small_unit_impossible,
h2_m2_sub_one/add_two/add_three_impossible,
h2_square_base_nonprincipal_elim, level2 pos/neg squeeze
(all [propext, sorryAx, Classical.choice, Quot.sound]);
nagell_dual_number_descent + reduced_forms_count_lt standard.
Log: drafts/lane126_5_assembly.gha.log (gh run view --log).
Exact target axioms (smallBases_cover /
closed_small_assembly_of_rawSol / no_rawSol5, artefact
:780-782) still UNMEASURED — target never ran.

## Concurrent sibling fix (not this lane, dedupe)
8ff14b7 lane125_2 dep7b: GroupWithZero+Int.GCD+Coprime.Lemmas
imports (for exactly sub_dvd_pow_sub_pow/isCoprime); run
51189651898 @8ff14b7 in flight at writing — this lane did NOT
duplicate-dispatch; harvest that run / redispatch only if it is
not the assembly target. (Update below on completion.)

## Fields6->5 apply (integrator, only on EXIT:0 + axioms)
Delete closed_small_assembly field+doc (bridge :3109-3115),
supply closed_small_assembly_of_rawSol at use site
H.closed_small_assembly (sole use, no_rawSol), or adopt
artefact BridgeInputs5/toBridgeInputs/no_rawSol5 (:752-778);
fix stale doc "absent"; redispatch bridge oai=true; fold
STATUS/OBLIGATIONS. Remaining 5 all walls: hg (OAI closure),
pronic_large_t (Matveev), closed_small_t/curve_A/curve_B
(Chabauty/Coleman/delta). No cheap discharge after this.

## Update: sibling run 51189651898 @8ff14b7 harvested
Same target drafts/lane123_7_assembly.lean, FAILURE repo_deps:
REPO_DEP EXIT:0 x6 (same six), dep7 h2_small_unit EXIT:1 now
exactly 1 error: :141:26 Unknown identifier
`sub_dvd_pow_sub_pow` (dep7b fixed isCoprime). sorryAx taint
unchanged in dep7 theorems listed above. Target never reached;
fields=6, fields5 unquotable, target axioms unmeasured.
Exact next fix (shared file, integrator/sibling scope, not
applied here): add `import Mathlib.Algebra.Ring.GeomSum` to
h2_small_unit_and_squares.lean imports (pattern:
h2_closed_small_52.lean:8, same lemma name at pin), commit,
redispatch identical 18-dep assembly slot on-ref; expect dep8
h2_zone5_cuts_and_nagell next. Do not redispatch pre-fix.

RESULT lane126_5_assembly fields=6_exact verify_EXIT0 slot=51188301572@499dadd_EXIT1_repodep7_small_unit_2err sibling51189651898@8ff14b7_EXIT1_repodep7_1err_sub_dvd_pow_sub_pow dep5_dep6_fixes_verified_axioms_standard target_not_reached fields5_not_quotable closes=0 delta_paid=t9_only H2_open
EXIT:0
## Friction
- Trouble: brief "closed_small fix landed" was one dep behind
  reality (dep5+dep6 fixes verified EXIT:0/standard axioms this
  lane, but dep7 was already failing and being iterated by
  lane125_2 concurrently: 499dadd/8ff14b7 landed mid-lane, and
  my dispatch + sibling 51188292526 duplicated the same target
  at same head 499dadd 2s apart).
- Rule: assembly dispatch briefs pin head sha + next dep index;
  dedupe check is by target+head in run list immediately before
  dispatch (displayTitle is uniformly "heavy-slot", so target
  identification costs a --log fetch per run — workflow should
  put target in run name).
- Measure: GeomSum import lands, next assembly slot passes dep7
  (REPO_DEP EXIT:0 x>=7) or reaches target; another pre-fix
  assembly dispatch, or quoting fields5/axioms from artefact
  existence, = failure.
