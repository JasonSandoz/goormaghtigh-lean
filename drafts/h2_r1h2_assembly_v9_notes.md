# Assembly v9 — notes (field count diff)

Date 2026-12-19. Draft: `drafts/h2_r1h2_assembly_v9.lean.txt`
(846 lines, no `sorry`, minimal imports, never `import Mathlib`
wholesale). **No Lean run by author** — serialized check owed,
exact staging/risks in the file footer (`/tmp/r1h2_asm_v9`).
Leaf OPEN; conditional on `RemainingInputs` only, whose C13/C19
(O3) fields remain GRH/kerψ=0-conditional — a closure conditional
on them does not count toward R1.H2. Supersedes v8 (checked
EXIT:0 conditional, 44 fields). Basis:
`drafts/h2_remaining_inputs_audit.md` (v6: 47 fields, 18
load-bearing, 29 inert/vacuous).

## Field count diff: 44 → 17 (−27)

| Curve | v8 | v9 | Deleted |
|---|---|---|---|
| C7 | 4 | 3 | 1 (`c7_selmer`) |
| C13 | 21 | 7 | 14 |
| C19 | 19 | 7 | 12 |
| **Total** | **44** | **17** | **27** |

Reconciliation with audit: 29 inert in v6 − 2 vacuous C19 GRH
Prop fields already deleted in v7 = 27 deleted here; 18
load-bearing in v6 − 1 (C7 log shrink 3→2 in v7) = 17 retained.
No field added, no retained field restated (verified by
code-only diff vs v8: only deletions, namespace V8→V9, and
`SelmerClass`-parameter removal in theorem signatures).

Retained core (17): C7 `c7_log_val4`,
`c7_log_val_zero_add_five`, `c7_vanishes`; C13 `c13_ann_coeff`,
`c13_ann_c0_ne_zero`, `c13_integral`,
`c13_integral_vanishes_grh_ker_psi_eq_zero`, `c13_disk_coeffs`,
`c13_disk_coeffs_ok`, `c13_affine_expansion`; C19
`c19_ann_coeff`, `c19_ann_vanishes_D0`, `c19_integral`,
`c19_integral_vanishes_grh_ker_psi_eq_zero`, `c19_disk_coeffs`,
`c19_disk_coeffs_ok`, `c19_affine_expansion`.

Deleted (27), content moved to a provenance comment block in
the v9 header (not fields/assumptions, no logical strength;
bookkeeping, not discharge progress): C7 `c7_selmer`; C13 (O1)
`c13_rank`, `c13_rank_ge_two`, `c13_selmer_dim`,
`c13_selmer_dim_eq_three_grh_ker_psi_eq_zero`,
`c13_rank_le_selmer`, (O2) `c13_log_val`, (O3) pattern
`c13_ann_integral`, `c13_ann_c0_val`, `c13_ann_c1_even`,
`c13_ann_mid_even`, `c13_ann_c10_ne_zero`, `c13_ann_c10_val`,
`c13_ann_c11_ne_zero`, `c13_ann_c11_val`; C19 (O1) `c19_rank`,
`c19_rank_ge_one`, `c19_selmer_dim`,
`c19_selmer_dim_eq_six_grh_ker_psi_eq_zero`,
`c19_rank_le_selmer`, (O2) `c19_log_val`,
`c19_log_val_eleven`, `c19_log_val_zero_add_seventeen`, (O3)
pattern `c19_ann_c0`, `c19_ann_odd`, `c19_ann_even`,
`c19_ann_integral`. Deleted pattern/log fields are recorded as
construction inputs for the future explicit disk-coefficient /
log-certificate work, per audit Tier 1.

## Dispatch, labels, L-tie

- Dispatch unbroken by construction: v8's in-file C13/C19
  mirrors and shrunk C7 core already consumed only core fields.
  Only deletions downstream: provenance-only theorems
  `RemainingInputs.c7_o1`,
  `RemainingInputs.c13_rank_le_three_grh_ker_psi_eq_zero`,
  `RemainingInputs.c19_rank_le_six_grh_ker_psi_eq_zero`
  (`#print axioms` 12 → 9), the unused `SelmerClass` parameter,
  and two now-unused imports (`h2_c7_selmer_cert`,
  `Mathlib.Data.Fin.VecNotation` — `![...]` occurred only in
  deleted log fields; verified `h2_c7_log_vanishes` does not
  import the Selmer cert).
- GRH/kerψ=0 labels preserved exactly (v8 correction):
  `c13/c19_integral_vanishes_grh_ker_psi_eq_zero` names/docs and
  `c13/c19_ann_coeff` pattern docs retained; deleting the
  vacuous (O1) equality fields does not discharge/drop the
  conditionality. `dim Sel = 3 + dim kerψ` / `6 + dim kerψ`,
  fake dims 3/6, no unconditional Selmer/rank upper bound
  anywhere; v7 quotient bound stays retracted.
- L13/L19 tie: explicit log-vector definitions retained as
  structure parameters `L`, `L13`, `L19` (not fields, not
  existentials; no closed-form definition exists in the Coleman
  files to inline, none invented). Retained formal ties: C7 log
  fields + `c7Integral L`; C13 centre constant
  `∑ c_j L13_j` in affine expansion (derived `= 0`); C19
  `c19_ann_vanishes_D0` + centre constant. Deleted valuation
  vectors recorded in provenance block; must be re-established
  in Tier 1/3 constructions (audit §5).

## Not claimed

No proof/disproof, no discharge progress (deleting inert fields
does not weaken `RemainingInputs → H2` nor advance the
mathematics), no GRH/kerψ=0 discharge, no unconditional
Selmer/rank bound. Expected at serialized check: EXIT:0,
standard-3 axioms, conditional only on the 17 labelled fields.
Main risks: missed deleted-field/`SelmerClass` reference in
code (author grep: deleted names occur only in comments),
unused-import warning, downstream v8 suppliers break on deleted
fields (intended).
