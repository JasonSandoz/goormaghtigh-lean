# lane124_1 harvest (2026-12-22)

Verdict: H2 OPEN, closes=0, delta_paid=t9 only, BridgeInputs fields=6
(unchanged). Real: t11 delta cert EXIT:0 (51180694468); t18 A3 core
shape EXIT:0. Prep/blockers: closed_small never reached target
(repo_dep h2_free_kills:96), t14 delta 2 decide errors — both
minimal-fixed, committed 41c8767, redispatched once deduped
(51184330442 t14 EXIT:0, 51184339479 closed_small advanced one dep
then EXIT:1 at next dep; Ring-import fix committed, NOT redispatched
again per once-only brief — coordinator/lane124-5 redispatches).
Canonical md NOT touched (coordinator folds).

## Runs harvested (slot.log via artifact / gh run view --log, TMPDIR=~/workspace/gh_tmp)

- 51182627109 t18 A3: target=drafts/lane123_8_t18bridge.lean
  head=03f0dea, EXIT:0, elapsed 0.37s, NO RESULT line in slot.log,
  no #print axioms. Content = shape_t18_enlarged_core conjuncts 1-4
  only (sigma 11x37, gamma 11x11 lengths, decide+kernel, sorry=0).
  Real but tiny shape shard; conjuncts 5-9/D/AS still owed.
- 51182635182 closed_small_assembly: target=drafts/lane123_7_assembly.lean
  oai=true, 18 repo_deps, head=03f0dea. FAILED in repo_dep #5
  h2_free_kills.lean:96:58 `error: unsolved goals ⊢ Nat.Prime 3`
  ((by norm_num) has no NormNum.Prime at pin; exactly the blocker
  priced in drafts/lane_next_assembly.md). Target never ran; no
  target RESULT/EXIT. REPO_DEP EXIT:0 x4 before it (t20_t21, t22,
  y_mod4, bridge). Axioms taint in that dep: h2_not_mod_three_eq_one,
  h2_odd_t_of_mod_three_eq_two = [propext, sorryAx, Classical.choice,
  Quot.sound]. Fields stay 6; NOT applied.
- 51182642411 t14 delta: target=drafts/lane123_9_deltaconsume.lean
  head=03f0dea, EXIT:1, elapsed=114s, no RESULT line. Only errors:
  :2803:50 and :2807:49 `Expected type must not contain free
  variables` (the two cert-shape examples `by decide` under a
  `principal` binder). Both t14 theorems elaborated, axioms standard
  [propext, Classical.choice, Quot.sound] x2 (+11 upstream standard).
  delta_paid unchanged (hC hypothesis, not discharged).
- 51180694468 identified: target=drafts/lane_next_delta_t11.lean
  head=444f73d, EXIT:0, elapsed=805s, no RESULT line, axioms
  standard x8 incl LaneNextDeltaT11.check_certT11sub /
  margin_certT11sub / delta_le_4_of_linkage_t11sub / budget_t11sub,
  sorryAx=0. Real: t11 subset hC cert kernel-checked; delta_paid
  still t9 only (linkage/gamma/arch/m1 owed).

## Minimal fixes applied (commit 41c8767, pushed; no pycache/bulk)

- h2_free_kills.lean:96 `(by norm_num)` -> `Nat.prime_three`
  (verbatim pattern h2_y_mod4_eq2_kill.lean:130, which EXIT:0 in
  51182635182). 1 line.
- drafts/lane123_9_deltaconsume.lean:2802-2811: two examples keep
  general `principal` statement; proof `show 6+5 ≤ 14-3; decide`
  and `show (64:ℕ) = 2^(5+1); decide` (B/d projections defeq).
  sorry/admit/native_decide introduced: 0.

## Redispatch (deduped: no runs at 41c8767 before dispatch)

- t14: 51184330442 kind=lean inner7200 timeout180 @41c8767:
  EXIT:0, elapsed=87s, Lane123DeltaT14 axioms standard x2, no
  RESULT line. t14 wiring Lean-checked; delta_paid still t9 only.
- closed_small: 51184339479 kind=lean oai=true timeout120, same
  18 repo_deps @41c8767: REPO_DEP EXIT:0 x5 (h2_free_kills fixed),
  then h2_real_quad_theory1.lean EXIT:1 — 21x `unknown tactic`,
  every site is `ring` (first :78:39); file imports NormNum/
  Linarith/etc but not Mathlib.Tactic.Ring. sorryAx taint in its
  printed axioms until fixed. Target still never ran; fields=6.
  Fix applied in harvest commit: +`import Mathlib.Tactic.Ring`
  (1 line, sibling pattern h2_free_kills.lean:9). NOT redispatched
  by this lane (once-only); next dispatch = same command as
  51184339479 at new head, expect next dep or target.
  If EXIT:0 + standard axioms x3: coordinator applies fields 6->5
  per drafts/lane123_7_assembly.md (delete closed_small_assembly
  field, inline/import assembly, redispatch bridge oai=true).
  This lane did not apply (no EXIT:0 yet at fix time).

RESULT lane124_1_harvest a3_51182627109_EXIT0_shape_only closed_small_51182635182_EXIT1_repodep_h2_free_kills96 t14_51182642411_EXIT1_decide_freevar_x2 t11_51180694468_EXIT0_805s_axioms_std_x8 fixes_commit=41c8767 redispatch_t14=51184330442 redispatch_closed_small=51184339479 fields=6 closes=0 delta_paid=t9_only
EXIT:0

## Friction footer
- Trouble: lean heavy-slots emit EXIT but no RESULT line in slot.log
  (3/4 runs) — RESULT+EXIT acceptance cannot be literal for lean
  targets; harvest must quote target/head/EXIT/axioms instead.
  Artifact bundles whole slot-out (10.9MB for A3) though slot.log
  is 1.8K; gh run view --log grep is cheaper and gives target even
  when brief only says "identify". In-progress --log is empty until
  step completes (51180694468 unidentifiable until done; siblings
  51180700754 c13 / 51180705836 coleman identified the batch).
- Rule: dedupe/identify by slot.log target+head via --log, TMPDIR
  workspace; price repo_dep chain breaks before assembly dispatch
  (lane_next_assembly predicted this exact failure, slot spent anyway).
