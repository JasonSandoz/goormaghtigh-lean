# Finish assembly — BridgeInputs discharge order

Date: 2026-12-21. H2 slice 6/10. No Lean/git/heavy CAS by
author; main agent checks serialized, smallest first, quiesce
swarm + memory gate re-read at launch (never trimmed).
Supersedes state in `drafts/assembly_next.md` (2026-12-19,
pre-patch) and `drafts/bridge_finish.md`; their patch text is
now landed, do not re-apply. Credit: Gemini (Google) Neon High
in every derived submission; spectral additionally OpenAI
openai/math + Tariolle.

Exact target (`lab/tree/R1.lean:33-36`): H2 ∀ x y n, 2≤x →
2≤y → x≠y → 3≤n → Even n → repunit x 3 = repunit y n →
repunit x 3 = 31 ∨ = 8191.

## 0. Grep-verified state (not memory)

- Dispatch LANDED in `h2_spectral_bridge_full.lean`:
  `BridgeInputs:3037`, `curve_A … s.t ≤ 19 :3084` (never ≤21),
  `no_rawSol:3309` (y≤2000 → closed_small_assembly +
  pronic_large_t; y%4=2 → closed_mod4; t≤5 → closed_small_t;
  y%12=4 excluded; Branch A t≤19 field, 20/21 height+finite
  glue, 22 finite+log; Branch B log split curve_B /
  curve_B_small, needs ht6 hypothesis), 
  `conclusion_of_no_rawSol:3368`. Bridge wiring check EXIT:0
  (`drafts/check_20261219_bridge_wiring.log`).
- 10 fields remain, none discharged in-file: `hg`,
  `closed_small_assembly`, `pronic_large_t`, `closed_mod4`,
  `closed_small_t`, `prime_factor`,
  `exists_prime_two_mod_three`, `curve_A` (t 6..19),
  `curve_B` (t∈{7,13,19}), `curve_B_small` (t≤21, t%6=1).
- `h2_closed_small_assembly.lean` still absent (970/970
  script-verified only). `h2_y_mod4_eq2_kill.lean` present.
  `h2_bridge_glue.lean:192,224` already proves
  prime_factor / exists_prime_two_mod_three shapes.
- Cond2 bridge: 69 thm, Lean check PASSED per 2026-12-20
  cron report; axioms check failed/uncounted — re-run axioms
  scratch before quoting. φ t10 split emitted, Lean-unchecked
  (earlier shape OOM EXIT:-9; do not retry same shape).
- Math ceilings (Stage-1, not closure): cond2 done
  C7/C13/C19/t4/t5/t6/t8/t10/t11/t12/t14; t9 cond1 defect,
  t15–t18 cond2 owed. δ_unit=0 sweep done; δ_class unbounded
  (σ needs δ_class=0, rank needs ≤slack; GS conditional on
  unproved tower finiteness, same sentence). Unconditional
  curves C7/t4/t5/t6/t8 only; rest GRH-labelled.
- Estimate ~81% unconditional / ~55% LTS, judgement.

## 1. Discharge order (each = one serialized check)

1. **Free fields first**: wire `prime_factor` +
   `exists_prime_two_mod_three` from `h2_bridge_glue.lean`
   (check defeq of RawSol/repunit forms; minimal imports
   only, copy verbatim to first green then minimize);
   wire `closed_mod4` from `h2_y_mod4_eq2_kill.lean`.
   Acceptance: bridge EXIT:0, fields deleted not shadowed,
   axioms scratch = propext/Classical.choice/Quot.sound.
2. **hg**: inline spectral closure only when hg_full closure
   builds within LTS budget; until then labelled leaf.
   Never claim hg discharged from adapter copies.
3. **closed_small_assembly**: hensel_split rename/fix →
   standalone `h2_closed_small_assembly.lean` EXIT:0 →
   import, delete field. Blockers: olean topo order, repunit
   defeq, 323-case elaboration cost. Canonical pronic19
   owner = assembly file once checked.
4. **pronic_large_t**: general-k bridge check → BHV Q≠0
   repair (BHV false as quantified, Q=0; never wire
   unrepaired, never "closed modulo BHV") → u-order
   ClassEq one-split gate → bulk certs → collapse survivors.
   Sequence kill already unconditional.
5. **closed_small_t** (t3/4/5): t4/t5 Selmer+cond2 done
   unconditional; discharge needs Coleman true-Ann per
   curve, t3 p13 route. Field shrinks slice by slice only
   as dispatch actually discharges.
6. **curve_A / curve_B / curve_B_small**: per-curve
   promotion = Selmer + cond1 + cond2 + Coleman true-Ann
   (α₀-unit / c_e Newton polygon gate, never j0 alone;
   Stage-1 rows necessary-not-sufficient) + δ_class=0 for
   σ de-conditioning (R2 gated / R4 Jason decision / R6
   labelled GRH fallback; R1/R5/immunity dead). Order:
   t8 template → C7 → t6/t5 → C13/C19 → t10–t14 →
   t15–t18 (t15 fork + t9 paircheck are Jason/memory
   decisions, do not silently extend caps) → curve_B_small
   frontier extension or sharper tail. GRH/iso
   (kerDimUpper C19/t16/t17) labels travel per curve.
7. **Final assembly**: all fields deleted, `no_rawSol`
   unconditional (ht6 supplied from leaf), repunit glue to
   H2 statement, axioms scratch, LTS lint (single file, no
   sorry/admit/axiom/native_decide/macro/syntax/elab/
   attribute/#-commands/double-quote, submission pin check),
   docs STATUS/plan/README/OBLIGATIONS same turn as EXIT:0.
   R3 leaves H1–H4 unchanged until Jason approval; nothing
   committed/pushed/submitted without Jason approval for
   that action.

## 2. Do-not-write list

- "Assembly done / H2 closed" while any BridgeInputs field
  remains; wiring ≠ discharge, cond2 ≠ Coleman closure.
- curve_A ≤21, closed_small as False, BHV-conditional,
  δ_class bounded, GS unconditional, φ Lean-checked.
- % bump from wiring/docs alone; estimate is judgement.

## Friction footer

- Trouble: assembly sheets at three states (pre-patch
  assembly_next, bridge_finish, landed dispatch) invite
  re-applying the t20/21 patch or quoting fields as
  discharged; cond2-bridge 69-thm check/axioms status
  differs between status_2217 (emitted-not-checked) and
  later cron report (passed, axioms uncounted).
- Rule: assembly briefs grep BridgeInputs fields +
  no_rawSol dispatch at write time, state landed-vs-field
  per item, and quote check/axioms only with log name +
  byte sha; superseded sheets get pointer at top, one
  live finish sheet superseded in place.
- Expected effect: no double-apply, no field silently
  upgraded to discharged, stale status never overrides
  grep + named log.
