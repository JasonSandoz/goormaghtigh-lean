# Assembly v8 — notes (field count, exact changes)

Date 2026-12-19. Draft: `drafts/h2_r1h2_assembly_v8.lean.txt`
(1073 lines, no `sorry`, minimal imports identical to v7, never
`import Mathlib` wholesale). **No Lean run by author** —
serialized check owed, exact staging/risks in the file footer
(`/tmp/r1h2_asm_v8`). Leaf OPEN; conditional on
`RemainingInputs` only, whose C13/C19 Selmer/(O3) fields are
now precisely GRH/kerψ=0-conditional — a closure conditional
on them does not count toward R1.H2. Supersedes v7 (checked
EXIT:0 conditional, 44 fields).

## Critical correction applied

Per `drafts/h2_c13_c19_dim_bounds.md` (main workspace): v7's
quotient bound is INVALID. Extra Selmer classes are
`ker(ψ : Cl_K[2] → Q_loc)`, `dim Q_loc = 3` (C13) / `6` (C19),
and `dim kerψ ≤ dim Q_loc` does not follow (kernel vs
codomain). True formulas: `dim Sel = 3 + dim kerψ` (C13),
`dim Sel = 6 + dim kerψ` (C19), fake dims 3/6 unconditional
modulo local/descent audit. **No unconditional upper bound**
on `dim Sel`/rank is claimed in v8 — not `dim ≤ 6/12`, not
`rank ≤ 6 (C13)/12 (C19)`, not thresholds `≤ g−2 = 10/16`
unconditionally. Equality needs exactly `kerψ = 0` (weaker
than `Cl_K[2] = 0`, supplied e.g. by GRH `h_K = 1`);
threshold alone would need `dim kerψ ≤ 7/10` (unavailable,
and insufficient for the annihilator pattern, audit §4).

## Field count: 44 = C7 4 + C13 21 + C19 19 (unchanged)

Counted from the structure (incl. `c19_ann_vanishes_D0`).
Every change is one-field-for-one-field or a rename; no inert
GRH Prop fields re-added for C19 or added for C13 —
conditionality is carried by field names/docs, so no
disconnected data and no count inflation.

## Exact changes from v7

1. **C13 (O1) Selmer field.**
   `c13_selmer_dim_between_three_and_six_local_audit :
   3 ≤ dim ∧ dim ≤ 6` (RETRACTED) →
   `c13_selmer_dim_eq_three_grh_ker_psi_eq_zero : dim = 3`,
   GRH/kerψ=0-conditional, not discharged. Derived
   `c13_rank_le_six : rank ≤ 6` DELETED →
   `c13_rank_le_three_grh_ker_psi_eq_zero : rank ≤ 3`
   (`2 ≤ rank ≤ 3 ≤ 10 = g−2`, margin 7, under that label
   only; proof still `omega` on `hdim`/`hrank`).
   `c13_rank_ge_two` doc corrected likewise.
2. **C19 (O1) Selmer field.**
   `c19_selmer_dim_between_six_and_twelve_local_audit :
   6 ≤ dim ∧ dim ≤ 12` (RETRACTED) →
   `c19_selmer_dim_eq_six_grh_ker_psi_eq_zero : dim = 6`,
   GRH/kerψ=0-conditional, not discharged. Derived
   `c19_rank_le_twelve : rank ≤ 12` DELETED →
   `c19_rank_le_six_grh_ker_psi_eq_zero : rank ≤ 6`
   (`1 ≤ rank ≤ 6 ≤ 16 = g−2`, margin 10, under that label
   only). `c19_rank` doc: GRH Prop fields stay deleted.
3. **Inherited (O3) relabels (renames only).**
   `c13_integral_vanishes_local_audit` →
   `c13_integral_vanishes_grh_ker_psi_eq_zero`;
   `c19_integral_vanishes_local_audit` →
   `c19_integral_vanishes_grh_ker_psi_eq_zero` (all uses
   updated). `c13_ann_coeff`/`c19_ann_coeff` pattern docs
   corrected: `W = U_F` uses `dim Sel = dim F` (kerψ=0);
   if `Sel ⊋ F`, `W ⊆ U_true ⊆ U_F` possibly strictly and
   explicit `c` may fail; hypothetical rank bound alone
   would not supply pattern; v7 `dim V_ann ≥ 6` margin
   wording deleted. Dispatch NOT rewired (in-file mirrors
   stay; (O1) inert downstream of (O3); rebuilding/relaxing
   imported `C13/C19ColemanInputs` = separate edit+recheck).
4. Namespace `…AssemblyV8`; header/footer rewritten
   (correction (0), staging `/tmp/r1h2_asm_v8`, `#print
   axioms` 12 entries with renamed rank theorems).
   Everything else v7 verbatim — verified by code-only diff:
   only namespace, the 4 field decls above, the 2 derived
   rank theorems, 3 `rw` uses of renamed vanishes fields,
   and 2 `#print axioms` lines differ in code.

## Not claimed

No proof/disproof, no unconditional Selmer/rank upper bound,
no GRH/kerψ=0 discharge, no (O3) annihilator/vanishes
discharge from saturation/fake dim/rank bound. Remaining
`≤ 6/≤ 12` mentions in the file are explicitly
retracted/hypothetical/negated, except C19 `rank ≤ 6`
GRH/kerψ=0-conditional. Expected at serialized check:
EXIT:0, standard-3 axioms, conditional only on the 44
labelled fields. Main risk: downstream suppliers on v7 field
names break (intended); `omega` on equality `hdim`
(fallback `exact hdim ▸ hrank`).
