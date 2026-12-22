# lane125_2 CLOSED_SMALL (2026-12-22)

Verdict: H2 OPEN, closes=0, delta_paid=t9 only, BridgeInputs
fields=6 (unchanged, NOT applied — target never ran, no EXIT:0).
Real progress: dep5 free_kills + dep6 real_quad Ring fixes verified
EXIT:0 standard axioms; dep7 small_unit errors 3 -> 1 over 3 dep-fix
iterations (cap reached). Prep/blocker: dep7 sole remaining error
`sub_dvd_pow_sub_pow` unknown; exact next fix known (below), needs
coordinator authorisation beyond this lane's 3-fix cap.

## Runs (target=drafts/lane123_7_assembly.lean, kind=lean oai=true
timeout120, 18 repo_deps verbatim lane123_7_assembly.md,
--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2; no RESULT line in
any slot.log — deps-stage failure, REPO_DEP lines only)

- 51187039404 @d2e1946 (brief head verified; Ring fix in
  h2_real_quad_theory1.lean:8): REPO_DEP EXIT:0 x6 (t20_t21, t22,
  mod4_kill, bridge, free_kills, real_quad — axioms standard,
  sorryAx=0 in deps1-6), dep7 h2_small_unit_and_squares EXIT:1,
  3 errors: :136 sub_dvd_pow_sub_pow unknown, :1006 IsCoprime
  unknown, :1008 hnat.isCoprime invalid field. sorryAx taint in
  dep7: h2_small_unit_impossible, h2_m2_sub_one/add_two/
  add_three_impossible, h2_square_base_nonprincipal_elim +
  level2 pos/neg squeeze (error recovery).
- Fix1 commit 499dadd (pushed, explicit path only):
  +Mathlib.Data.Nat.GCD.Basic +Mathlib.RingTheory.Coprime.Basic
  (sibling h2_3y_plus_1_square.lean:6). Redispatch 51188292526
  @499dadd: deps1-6 EXIT:0, dep7 EXIT:1, 2 errors
  (:138 sub_dvd_pow_sub_pow, :1010 isCoprime; IsCoprime fixed).
- Fix2 commit 8ff14b7: +Mathlib.Data.Int.GCD
  +Mathlib.RingTheory.Coprime.Lemmas (sibling hensel_split.lean)
  +Mathlib.Algebra.Order.GroupWithZero.Basic (sibling
  h2_half_period_nagell.lean). Redispatch 51189651898 @8ff14b7:
  deps1-6 EXIT:0, dep7 EXIT:1, 1 error (:141 sub_dvd_pow_sub_pow;
  isCoprime fixed).
- Fix3 commit af8df49: +Mathlib.Algebra.Ring.Parity
  +Mathlib.Algebra.Divisibility.Basic +Mathlib.Tactic.NormNum
  (siblings h2_3y_plus_1_square/h2_m2_add_five_complete/gap2odd).
  Redispatch 51191414372 @af8df49: deps1-6 EXIT:0, dep7 EXIT:1,
  still exactly 1 error :144:26 Unknown identifier
  `sub_dvd_pow_sub_pow`. Axioms dep7: nagell_dual_number_descent,
  level2 pos/neg squeeze, reduced_forms_count_lt standard;
  sorryAx remains h2_small_unit_impossible, h2_m2_sub_one/
  add_two/add_three_impossible, h2_square_base_nonprincipal_elim.
  Target axioms (smallBases_cover/closed_small_assembly_of_rawSol/
  no_rawSol5) unmeasured — target never reached in any run.

## Next fix (not applied: 3-fix cap exhausted)
Add `import Mathlib.Algebra.Ring.GeomSum` to
h2_small_unit_and_squares.lean (pattern h2_closed_small_52.lean:8,
identified lane126_5/lane127 fold 4f2a21e), commit explicit path,
redispatch identical slot; expect dep8 h2_zone5_cuts_and_nagell
next, then frontier/closed52/trackB chain. Fields 6->5 ONLY on
target EXIT:0 + standard axioms x3, then apply per
drafts/lane123_7_assembly.md. Until then fields=6.

RESULT lane125_2_closed_small run51187039404@d2e1946_EXIT1_dep7_3err fix1=499dadd run51188292526_EXIT1_dep7_2err fix2=8ff14b7 run51189651898_EXIT1_dep7_1err fix3=af8df49 run51191414372_EXIT1_dep7_sub_dvd_pow_sub_pow_only deps1-6_EXIT0_axioms_standard target_not_reached fields=6 closes=0 delta_paid=t9_only
EXIT:0

## Friction footer
- Trouble: brief said "next dep" singular; dep7 carried 3 stacked
  unknown-identifier errors and sibling import patterns were
  misleading (h2_half_period_nagell GroupWithZero pattern does NOT
  provide sub_dvd_pow_sub_pow — that sibling is itself unchecked;
  Ring.Parity/Divisibility.Basic/NormNum also do not). Each GHA
  iteration ~5min to learn one import fact; head moved twice under
  lane (d2e1946->a59798d->4f2a21e, dep files untouched, verified).
- Rule: unknown-identifier fixes cite a sibling that is GHA-green
  at pin (closed_small_52 GeomSum), not merely a sibling using the
  lemma; grep all errors in dep log (first harvest grep truncated
  dep7's :136 error behind warnings — full `grep error` first).
- Measure: coordinator authorises GeomSum import + redispatch;
  dep7 EXIT:0 then dep8+ attributed; quoting fields5 or
  dep7-fixed before that = failure.
