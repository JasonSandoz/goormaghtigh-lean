# swarm93 8/10 — Lean assembly wiring + LTS B1/B2/C1/C2 blockers

Date: 2026-12-21 ~09:41 PST. Scope ONLY this file. No Lean/git/heavy/
dispatch run by author; all EXITs quoted from STATUS/drafts/banked logs.
H2 OPEN ~81% unconditional / ~55% LTS-submittable (judgement, STATUS
09:11 fold). Nothing solved/uploadable. Wiring pays zero math debt.

## 1. Assembly wiring state (grep-verified this slot)

Target: `h2_spectral_bridge_full.lean`, sole `BridgeInputs` at :3037,
still **10 fields, step 6 NOT applied** (`prime_factor` :3070,
`exists_prime_two_mod_three` :3075, `closed_mod4` :3060 all present;
use sites `H.prime_factor` :3158, `H.exists_prime_two_mod_three` :3155,
`H.closed_mod4` :3319). Fields: `hg`, `closed_small_assembly`
(t%2520=1 ∧ y∈pronic19, discharge file `h2_closed_small_assembly.lean`
absent), `pronic_large_t` (labelled, m=1 bridge owed, NOT BHV),
`closed_mod4`, `closed_small_t`, `prime_factor`,
`exists_prime_two_mod_three`, `curve_A` (t≤19 already shrunk),
`curve_B`, `curve_B_small` (t≤21). Dispatch composition exists
(:3294–3355); no field is discharged by dispatch alone.
Kill input checked: `h2_y_mod4_eq2_kill.lean` GHA 50852376977 EXIT:0
(after `Nat.prime_three` fix; prior fail 50851678582). Ceiling whole:
kill file checks; wiring, axioms scratch, OAI-venue bridge check owed
(STATUS 09:02). `h2_assembly_restatement.lean` is draft/uninstantiated
shapes-compose only. Pronic topo check was redispatched 50854757312
(import fix) at 09:11 fold — fold owed, do not quote as landed.

## 2. Step 6 -> 7 -> 4 (exact, ready, unapplied)

Source: `drafts/assembly_fields_6_7_4.patch.txt` + count-asserted
appliers `drafts/assembly_step{6,7,4}_apply.py` over
`drafts/assembly_apply.py`. Acceptance per step: separate Lean check
EXIT:0 + log sha, axioms ⊆ {propext, Classical.choice, Quot.sound},
field count recorded. Order fixed 6, then 7, then 4 (6+7 may share a
check only if both deletions recorded against one EXIT:0).

- **Step 6 `prime_factor` 10->9**: inline `prime_dvd_x2x1` +
  `prime_factor_of_rawSol` (Route I inline; glue RawSol is a distinct
  type, defeq will not save an import), imports ZMod.Basic /
  FieldTheory.Finite.Basic / Tactic.NormNum.Prime (last up front —
  the exact gap that failed 50851678582; minimise only after green),
  delete field, rewrite sole use site. Applier dry-run/self-test PASS,
  fields 10->9, **not applied** (STATUS 09:11). Next dispatchable now.
- **Step 7 `exists_prime_two_mod_three` 9->8**: inline proof by
  `Nat.recOnMul`, import Nat.Factorization.Induction, delete field,
  rewrite use site. Gated only on step-6 green (anchor
  `prime_factor_of_rawSol` insertion point).
- **Step 4 `closed_mod4` 8->7**: wire + conversion, NOT wire-only.
  Precondition `h2_y_mod4_eq2_kill.olean` built first (absent at patch
  writing); kill:1964 `#print axioms` rides the import — fine in repo
  bridge, FORBIDDEN in any LTS copy (strip only in submission copy,
  never edit kill file in this slot). Conversion RawSol↔kill
  hypotheses is the risk; budget defeq `show`s, do not merge with 6/7
  check.
- Resting point after 6->7->4: 7 fields (`hg`,
  `closed_small_assembly`, `pronic_large_t`, `closed_small_t`,
  `curve_A`, `curve_B`, `curve_B_small`) — every one a real math/
  assembly debt, none wiring. Do not quote "7 fields" as progress
  toward closure; it removes re-labelled proved slices only.

## 3. LTS theory fields B1/B2/C1/C2 — blockers state

All four now have **statement files** in drafts/; **zero instances
constructed at any curve**; transcription ≠ discharge. No
sorry/admit/axiom text in any of the four (grep this slot).

- **B1** `drafts/theory_b1_selmer.lean` (93 lines): `AmbientInjection`
  (B1-weak: injective + defect ≤ explicit `delta`, never existential)
  vs `AmbientExhausts` (B1-strong) kept separate; weak = rank-bound
  input, sigma/Stoll needs strong or immunity (immunity dead:
  ⟺ δ_class=0). Design `drafts/theory_fields_b1_design.md`.
  Check: dispatched GHA 50854335906 (STATUS 09:11); **no banked
  EXIT found in drafts/ this slot — fold owed, quote UNCHECKED**
  until slot.log EXIT:0 is banked. Discharge owed per curve/S:
  weak needs δ_class ≤ B (tightest B=2, t9/t12; δ_unit=0 done,
  δ_class unbounded, Route A dead, R2 identification-only pays 0,
  R4/R6 Jason-gated/deferred); strong only at certify curves
  C7/t6/t8 (+t4/t5) modulo B2a-rows.
- **B2** `drafts/theory_b2_descent.lean` (233 lines): B2a-ker /
  B2a-rows / B2b-upper / B2b-exact / B3-bound separate structures,
  bare "B2" banned; shared single δ_class budget with B1-weak
  (kerPsiDim = δ_class mod B1/B2a), never two slacks.
  **Checked EXIT:0** GHA 50855103096, head b78f8ee, 2s
  (`drafts/banked_20261221_theory_b2_50855103096.log`,
  `drafts/coleman_results_0920.md`). Statement-only, closes nothing.
  Discharge: B2a owed every curve (rows_sound at risk iso rows
  C19/t16/t17 — quote kerDimUpper; omitted_complete = C13 [269]
  debt, audit PASS but PT269/enlarged-S owed, [269]+GRH labels
  stay); B2b-exact at kerPsiDim=0 only modulo B1/B2a at certify
  curves; B2b-upper at no GRH curve; B3 open everywhere incl. C7
  (no Jacobian/descent API in Mathlib at pin d13f23b7).
- **C1** `drafts/theory_c1_coleman.lean` (153 lines):
  `AnnihilatorVanishes` slice vs global; four sub-debts (exact lift,
  membership, value identification, row/gate compatibility) separate
  fields, bare `vanishes` ≠ C1; gate = α₀-unit or c_e Newton polygon,
  j0 banned; membership consumes B1-strong + B2a-rows by name, δ
  slack never de-conditions a sigma row. Check: dispatched GHA
  50854345325 (STATUS 09:11); **no banked EXIT found — fold owed,
  quote UNCHECKED**. Discharge: Stage-1 exports only (now
  C7/C13/C19/t8 + t5/t6/t10/t12 per coleman_results_0920, all
  true_ann=0, GRH labels as recorded), promotions/true-Ann/closed
  = 0; t8 slice-true-Ann modulo theory only, lean_fused_ready=0,
  labels_missing=11.
- **C2** `drafts/theory_c2_disk.lean` (265 lines): C2 shape+tail /
  C3 diskOf_spec separate from C1; truncated row + unit leading
  coeff ≠ C2 (tail bound + right disk owed); p=5 one row gates every
  disk. **Checked EXIT:0** GHA 50855108386, head b78f8ee, 1s
  (banked log as B2). Statement-only. Discharge owed per
  curve/prime/disk/row; nothing transfers Branch B p=3 ↔ Branch A
  3∤t p=3 ↔ 3∣t p=5.
- LTS packaging around them: `drafts/lts_lint.py` built, lint-only
  (single file, specific Mathlib imports, no
  sorry/admit/axiom/native_decide/macro/syntax/elab/attribute/
  #-commands/double-quote, 2–4 leaves + main); does not check
  elaboration/axioms/pin (v4.34.1 repo vs v4.33.1 submission).
  `submission/MANIFEST.md` targets R1.H3/R1.H1.R2.H2, NOT R1.H2,
  not submitted — do not reuse as H2 package. R3 leaves H1–H4 held,
  spent only on Jason approval; spectral/OAI imports = labelled
  leaf, never inlined. Theory fields are the blockers, not packaging
  (`drafts/finish_lts.md`).

## 4. Next dispatchable (in order, disjoint)

1. **Main/GHA serialized**: apply step 6 (`assembly_step6_apply.py
   --apply`) → bridge Lean check (OAI venue) EXIT:0 + axioms scratch
   + fields=9 recorded. Then step 7 same shape → fields=8. Then
   build kill olean → step 4 → fields=7. No other bridge edits in
   these slots; anchor drift = abort, re-grep, never force.
2. **Fold owed (cheap, parallel-safe)**: bank slot.log EXIT for
   theory B1 50854335906 + C1 50854345325 (missing RESULT/EXIT =
   failure, never workflow-conclusion scoring); fold pronic topo
   50854757312. Until banked, B1/C1 stay UNCHECKED in every sheet.
3. **Consumer wiring (draft-only, no Lean)**: one consumer citing
   named B2/C2 structures (checked) + B1/C1 (once banked) per leaf
   with strength + curve/S/budget-vs-slack in-sentence; bare
   B1/B2/C1/C2 mentions banned. Instantiation attempts only at
   certify curves C7/t6/t8 first (B1-strong/B2b-exact modulo B2a),
   never GRH curves.
4. **Not dispatchable here**: δ_class discharge (R4 Jason / R6
   deferred), Coleman true-Ann promotions (true-ann intersection +
   validator/mutation where owed + C1/C2 instances), closed_small
   assembly file, pronic m=1 bridge, R3 spend (Jason). Naming them
   as next without their gate repeats the stale-sheet failure.

FOLD: assembly = 10 fields, 6->7->4 patch+appliers ready, step6
dry-run PASS unapplied, kill checked 50852376977; B2/C2 statement
files checked EXIT:0 (50855103096/50855108386), B1/C1 dispatched
50854335906/50854345325 with no banked EXIT found — fold owed;
zero theory instances anywhere, B1/B2/C1/C2 remain discharge
blockers (δ_class, B2a-rows/[269], true-Ann=0, tail/disk), LTS
lint-only, R3 held. Next: step6 apply+check, bank B1/C1 EXITs.
Friction: STATUS 09:11 lists B1/C1/B2/C2 all in-flight while newer
drafts bank only B2/C2 — in-flight lists go stale within one swarm;
rule: every theory/assembly claim carries run-id + banked-log path
in-sentence, and "dispatched" expires at next fold unless banked.
