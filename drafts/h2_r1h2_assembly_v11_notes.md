# Assembly v11 — notes (field count diff)

Date 2026-12-19. Draft: `drafts/h2_r1h2_assembly_v11.lean.txt`
(1015 lines, no `sorry` in code, minimal imports = v10 +
`h2_c13_c19_affine`, `h2_c19_disk_coeffs`, `h2_disk_weakened`;
never `import Mathlib` wholesale).
**No Lean run by author** — serialized check owed, exact
staging/risks in the file footer (`/tmp/r1h2_asm_v11`).
Leaf OPEN; conditional on `RemainingInputs` only, whose
C13/C19 annihilator/pattern/vanishes fields remain
GRH/kerψ=0-conditional — a closure conditional on them does
not count toward R1.H2. Supersedes v10 (checked EXIT:0
conditional, `drafts/h2_r1h2_assembly_v10_check_wave2.log`,
standard-3, 18 fields).

## Field count diff: 18 → 12 (−5 +0 −1)

| Curve | v10 | v11 | Change |
|---|---|---|---|
| C7 | 3 | 3 | none |
| C13 | 8 | 5 | −2 affine, −1 weakened `c₁` |
| C19 | 7 | 4 | −3 affine, 0 disk (−2+2) |
| **Total** | **18** | **12** | target core met, no bundling |

Retained v11 core (12): C7 `c7_log_val4`,
`c7_log_val_zero_add_five`, `c7_vanishes`; C13
`c13_ann_coeff`, `c13_ann_integral`, `c13_ann_c0_ne_zero`,
`c13_ann_c0_val`,
`c13_integral_vanishes_grh_ker_psi_eq_zero` (restated);
C19 `c19_ann_coeff`, `c19_ann_c0_eq_one`,
`c19_ann_integral`,
`c19_integral_vanishes_grh_ker_psi_eq_zero` (restated).

### Affine integrated (checked input) — −5, packaging

`drafts/h2_c13_c19_affine.lean.txt` checked EXIT:0
(`drafts/h2_c13_c19_affine_check_wave2.log`, standard-3).
Integrals are now the defined diskwise `c13Integral` /
`c19Integral` with `d` instantiated at the explicit
sequences, so `c13_integral`, `c13_affine_expansion`,
`c19_integral`, `c19_affine_expansion` are deleted
(expansions are the checked definitional theorems, used
in the mirrors), and `c19_ann_vanishes_D0` is deleted as
a field — derived as `RemainingInputs.c19_centre_const_eq_zero`
from vanishes at `(0,0)`, as C13 already was. Vanishes
field names and GRH/kerψ=0 labels preserved verbatim;
statements restated about the defined explicit integrals.
Each vanishes now packages (O3) annihilation + (O4b)
identification, like `c7_vanishes`. Honesty: this −5 is
definitional packaging (checked `*_vanishes_of_old_fields`:
no strength change), NOT a discharge of either half; each
vanishes carries two sub-obligations, so 12 understates
sub-obligation count in that direction.
The affine structures `C13AffineInputs`/`C19AffineInputs`
are deliberately not constructed: they demand strong
`DiskCoeffs`, which the weakened pattern no longer
supplies — mirrors are in-file.

### C19 disk integrated (checked input) — net 0, content down

`drafts/h2_c19_disk_coeffs.lean.txt` checked EXIT:0
(`drafts/h2_c19_disk_coeffs_check_wave2.log`, standard-3,
linter warnings only; the "not check-clean" warnings in
the affine/weakened headers are superseded by that log).
Deleted free data `c19_disk_coeffs` + labelled
`c19_disk_coeffs_ok`; `d := c19DiskCoeffs c19_ann_coeff`,
the general sequence applied to the **true** annihilator.
The sparse D₀-only `c19AnnCoeff L19` is explicitly not
substituted (that file's integration warning: it would
silently strengthen vanishes to "D₀-only differential
annihilates J(ℚ)"). Derived
`RemainingInputs.c19_disk_coeffs_weak_ok` :=
`diskCoeffsWeak_of (c19DiskCoeffs_zero …)
(c19DiskCoeffs_valuation_nonneg …)`, consuming exactly
two restored pattern fields: `c19_ann_c0_eq_one`
(`c₀ = 1` normalisation the no-`c₀`-factor `c19Integral`
encodes; scaling by the unit `c₀⁻¹`) and
`c19_ann_integral`. Both are deleted-v8 provenance,
load-bearing again with the explicit sequence, part of
the GRH/kerψ=0-conditional pattern — not new content.
Net 0 fields, chosen data + labelled bounds → definition
+ checked proof (mirror of C13 disk in v10).

### Weakened pattern, branch-B `hy36` (shapes assumed) — −1

`drafts/h2_disk_weakened.lean.txt`: **not claimed
checked.** Its wave2 log shows one `omega` error (line
222, `d (0+1)` vs `d 1` atoms) with `sorryAx` downstream;
fix is separate, statement shapes assumed per task.
Shapes used: `DiskCoeffsWeak` (`d₀ = 1`, all `d_m ∈ ℤ₂`,
no `d₁` condition), `c13DiskCoeffs_weak_ok`,
`diskCoeffsWeak_of`,
`diskIntegral_ne_zero_weak_c13/c19_of_mod36`. Branch B
`y % 36 = 20` ⇒ `v₂(y) ≥ 2`, replacing `d₁` even.

- `c13_ann_c1_even` deleted; C13 pattern is now `c₀` odd
  (`c13_ann_c0_ne_zero` + `c13_ann_c0_val`) + integrality,
  nothing on `c₁..c₁₁`. Derived
  `RemainingInputs.c13_disk_coeffs_weak_ok` replaces v10's
  strong derived ok.
- No `1 ≤ v₂(c₁ − 2)` field for C19 — the strong
  `c19DiskCoeffs_ok_of` would have needed it
  (`c19_ann_even` doesn't imply it, `c₁ = 2` trap), so
  weakening is what makes C19 disk net 0 rather than +1.
- Mirrors restated branch-B only:
  `c13/c19_integral_points_branchB (hpt) (hy36 : y % 36 = 20) : False`
  (`y : ℤ`), `c13_no_repunit_26` / `c19_no_repunit_38`
  gain `(hy36 : y % 36 = 20)` (`y : ℕ`, cast via
  `exact_mod_cast`); former `2 ≤ y` dropped as subsumed.
  The all-integral-points classification is **not**
  claimed — false from weakened coefficients alone
  (sharpness `y − y²/2` at `y = 2`); no `v₂(y) = 1` or
  ∞-disk kill.
- Dispatch: `h36` derived before `hcurve` in
  `h2_of_remaining` (`y % 4 = 2` kill, `h4dvd`, `h36`,
  `h8` moved above it) and threaded into t=13/19 cases.
  No new preload.

## Count honesty

12 counted field-by-field from the structure. Pattern
facets counted individually (C13 three, C19 two):
bundling `c13_ann_c0_ne_zero ∧ c13_ann_c0_val` as
`IsUnit (c 0)` or pattern conjunctions would report ≤11
with identical content — not done. Conversely each
vanishes packages identification + annihilation, so the
genuine core is really: 3 vanishes (×2 halves) + C7 (O2)
pair, with annihilator data + weakened pattern as
supplier obligations. No further genuine field deletion
found without bundling or strengthening a labelled field.

## Labels, not claimed, check owed

- GRH/kerψ=0 labels preserved exactly (names + docs);
  weakened pattern (`c₀` odd alone, detector `e₀ ∉ W^⊥`)
  does not move them. `dim Sel = 3 + dim kerψ` /
  `6 + dim kerψ`; no unconditional Selmer/rank upper
  bound anywhere. No GRH in C7; bridge discharge still
  supplies no C7 field, not imported.
- No proof/disproof, no (O3)/(O4b) discharge, no
  GRH/kerψ=0 discharge, no all-points classification.
- Check owed (serialized, footer staging): v11 cannot go
  green until the weakened omega fix lands and that
  module re-checks EXIT:0 standard-3. Then expected
  EXIT:0, standard-3, conditional only on the 12 fields;
  `#print axioms` 12 entries. Main risks (footer):
  weakened shape changes (only weak-ok + branchB use
  sites), affine-expansion/vanishes term matching at
  explicit sequences, `exact_mod_cast hy36` cast
  (fallback `omega`), downstream v10 suppliers break
  (intended).
