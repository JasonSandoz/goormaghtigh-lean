# lane115 — Coleman fusion: refusal diagnosed, emit_fused implemented in scope copy (UNCHECKED)

Head `7a4d9f3`. Scope only `drafts/lane115_coleman*`; no git, no
local Lean. Ceiling whole: H2 OPEN, `true_ann=0`, promotions=0,
t8 not closed, labels 11/11 presence only (rows 87–97 OPEN),
fused Lean below UNCHECKED, nothing uploadable. **No promotion
claim.**

## Exact refusal gate (measured)

`python3 drafts/gen_t8_promotion.py` EXIT:1
`REFUSE fused-emission-not-implemented: labels/decisions adopted
… fused emission not yet implemented.` Diagnosis: not labels,
not pins. `emit_fused()` (gen :705–727) computes `missing` but
refuses **unconditionally** — it never branches on `missing`
being empty and returns nothing; `main()` then wrote
`emit_finite()` regardless of mode, so `--check` could only ever
certify the finite layer (swarm116 traps 1–2, confirmed live).
Pins are clean at this head (lane114 fix landed):
`--finite-only --check` vs `h2_coleman_t8_finite.lean` EXIT:0.

## Fix in scope copy only

`drafts/lane115_coleman.py` = gen copy, diff confined to
`emit_fused` region + 2 `main()` lines (mode branch
`text = emit_finite() if finite_only else emit_fused(root)`;
WROTE wording). Implemented, exec §3.3 single-row shape:

- Labels gate: refuses `labels-missing` unless all 11 adopted
  texts are non-empty strings. Labels cited by OBLIGATIONS row,
  **not embedded verbatim** (swarm116 decision (a)): label prose
  contains FORBIDDEN substrings; scan stays whole-file.
- Finite body byte-identical to banked finite layer (verifier
  below); cond2 bodies (`xorVec/combo/allCoeffs/zero17/
  sigmaCols8/sigmaD0_8/qSet8/cond2_t8/cond2_t8_excluded`)
  **extracted from the pinned bridge at emit time**, standalone
  copy per `build_mechanism`, no hand-copied tables, no import.
- `T8FusedCert`: 6 label Prop parameters (L1/L3/S1a/S1b/S1c/
  shape, rows 87–92; L2 cited) + concrete fields
  `annihilator_vanishes_of_stoll_t8` (row 94, slice packaging,
  not bare congruence), `series_shape` (c0=0, c1=±1, tail
  `(y*3)*K'`), `p0_gate_t8` (row 95; finite half separately
  proved `p0_gate_t8_finite`, coeffVal identification labelled),
  `tail_beats`. No instance constructed; empty-Prop label fill
  named a shape defect in the doc comment. Assembly corollary
  `no_slice_point8_of_fused : SlicePoint8 -> False` modulo cert
  (y%12=0, y>2000, repunit equation), single-row route.
- rKnown/coeffVal fold-in recorded, row 98 still owed:
  `rKnown8=1`, `coeffVal8` wrapper with index-0 dummy explicit
  (`coeffVal8_zero_dummy/one` rfl), numerals t8/p3/g7/rSel3/
  delta0/deltaR2/vKnownDim6/e1/jetRank1/gateE1/V0/m374 in
  `fused_numerals` (decide), `checked_range_empty_t8` (empty
  horizon range, omega).
- Scan-scope decision recorded in emitted header: FORBIDDEN
  `import Mathlib` substring also bans the minimal tactic
  imports exec §3.3 allows (`Mathlib.Tactic.Ring/Linarith`,
  needed for assembly `ring`/`linarith`); fused mode makes that
  one entry line-exact (wholesale import still refused), finite
  mode scan unchanged. No scan entry dropped.
- **Not in this emission:** `TrueAnnihilatorPackage` terms
  (15 Prop parameters × 2 disks, swarm96/116 layer). That is a
  separate main decision — exec §3.3 cert vs package layer —
  not silently folded in here.

Output toy: `drafts/lane115_coleman_fused.lean.txt`
(320 lines, sha256 `6208f3de…8e16a5`), emit + `--check`
byte-identical EXIT:0; `--finite-only --check` EXIT:0 unchanged.

## Exporter/verifier toy (run this lane, EXIT:0)

- `coleman_t8_export_fix.py --self-test` EXIT:0; validator on
  pinned export: `PASS_ALPHA0_UNIT`, FULL_STAGE1_EXPORT, EXIT:0.
- `coleman_t8_promotion.py --selftest` green, `labels_missing=0`;
  bare run `promoted_slice_modulo_theory=1 lean_fused_ready=1`
  (presence only; its ceiling still says emit_fused owed — that
  string is gen-side, main updates at landing).
- `drafts/lane115_coleman_verify.py`: 47/47 — finite body and
  9 cond2 blocks byte-identical to sources, forbidden/vacuous
  scans clean, labels 11, mutation controls (shadow
  19981/49707/11880 dots nonzero, pivot 44466, alpha0 3,
  gateE 1→2 range nonempty).

## Main landing (not done here)

Review scope diff → apply to `gen_t8_promotion.py` → emit
`drafts/h2_coleman_t8_promotion.lean` → row 98 → serialized/
GHA Lean Check B (RESULT+EXIT) → axioms → mutations (finite six
+ gateE/vKnownDim/deltaR/sign-swap). Risks to check first:
`omega` Int-dvd/cast goals, `decide +kernel` on `¬3∣(-1)`,
repunit equation shape vs assembly `CurveSolA3 8` wiring
(separate gate). Any Lean failure = fix-or-STOP at this shape.

RESULT lane115_coleman gate=fused-emission-not-implemented_unconditional_emit_fused labels=11/11 pins_ok=18/18 finite_check=OK fixed_in_scope_copy=1 fused_emit_check=OK fused_lines=320 fused_sha256=6208f3de verify_toy=47/47 exporter_selftest=1 validator=PASS_ALPHA0_UNIT promotion_selftest=1 labels_missing=0 lean_checked=0 package_terms=0 row98_owed=1 true_ann=0 promotions=0 closes=0 EXIT:0

## Friction footer
- Trouble: two scan traps fired only on first emit —
  `import Mathlib` substring bans minimal imports, and my own
  doc comment contained a vacuous-shape word. Rule: emission
  acceptance quotes the first REFUSE line + scan-scope decision;
  never weaken scan silently. Measure: main landing emit EXIT:0
  with header scan note present.
- Trouble: exec §3.3 cert and swarm96 package are two fused
  shapes; brief said "fusion next" without naming layer. Rule:
  fusion briefs name cert and/or package explicitly. This lane
  did cert only and says so in RESULT (`package_terms=0`).
- Guessed: SlicePoint8 packaging (y>2000 endgame strength, not
  all rational slice points — stated in doc comment), minimal
  tactic imports over Prelude-only proof. Not verified: Lean
  (none run, main serialized/GHA), label mathematics, package
  layer, row 98 text.
