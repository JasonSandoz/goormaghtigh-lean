# Assembly v7 — notes (field count, exact changes)

Date 2026-12-19. Draft: `drafts/h2_r1h2_assembly_v7.lean.txt`
(1100 lines, no `sorry`, minimal imports, never `import Mathlib`
wholesale). **No Lean run by author** — serialized check owed,
exact staging/risks in the file footer. Leaf OPEN; conditional
on `RemainingInputs` only. Identical copy in main-workspace
`drafts/`.

## Field count: 44 = C7 4 + C13 21 + C19 19

Counted from the structure. From v6 (47 = 5+21+21, EXIT:0
conditional, standard-3):

| step | delta | running |
|---|---|---|
| v6 | — | 47 |
| C7 log shrink: delete `c7_log_val0`, `c7_log_val5`; add `c7_log_val_zero_add_five` | −1 | 46 |
| C13 `dim = 3` → `3 ≤ dim ∧ dim ≤ 6` (one field for one field) | 0 | 46 |
| C19 `dim = 6` → `6 ≤ dim ∧ dim ≤ 12` (one for one) | 0 | 46 |
| C19 delete GRH Prop fields `c19_grh_input`, `c19_grh_input_holds` | −2 | **44** |

Count traps, explicitly not used: log_vanishes footer
"51 → 46 → 45" is off by one vs the actual v6 structure (v6
footer correction); a 46-field v7 exists only by retaining the
two inert C19 GRH Prop fields — deliberately deleted, since the
corrected bound needs no GRH/`h_K=1` and carrying them would
mislabel the input. Splitting each conjunction bound into two
fields would also give 46 with no extra content (lower fake-dim
+ upper quotient bound are one saturation/local-audit package).

## Exact changes from v6

1. **C7 log shrink 3→2.** Keep `c7_log_val4`; replace
   `c7_log_val0`/`c7_log_val5` by
   `c7_log_val_zero_add_five : (L 0 + L 5).valuation = 1`
   (log_vanishes draft, EXIT:0 conditional check3, standard-3).
   `RemainingInputs.c7_coleman` deleted (`C7ColemanInputs`
   literally contains `log_val0/log_val5`, cannot rebuild);
   new `RemainingInputs.c7_log_vanishes_inputs` +
   t=7 dispatch via `no_repunit_fourteen_solution_shrunk`.
   Import `h2_c7_log_vanishes` added; direct
   `import h2_c7_disk_coeffs` dropped (unreferenced here,
   still staged for integral-def/log-vanishes).
   `c7_selmer`, `c7_vanishes` unchanged.
2. **C13 corrected bound, no GRH equality.**
   `c13_selmer_dim_eq_three_local_audit : dim = 3` →
   `c13_selmer_dim_between_three_and_six_local_audit :
   3 ≤ dim ∧ dim ≤ 6`, local-audit-labelled, not discharged.
   Grounds: local audit PASS local/saturation (fake dim 3),
   FAIL `dim=3` unconditional (Cl(K)[2] quotient:
   `dim = 3 + dim image`); quotient bound gives `dim ≤ 6`.
   Derived `c13_rank_le_six` (`2 ≤ rank ≤ 6 ≤ 10 = g−2`).
   `c13_ann_coeff`/`c13_integral_vanishes_local_audit` wording
   corrected: pattern annihilator of true J(ℚ) still labelled;
   fake-basis W=U + margin `dim V_ann ≥ 6` do not supply it if
   Cl[2] kernel nontrivial.
3. **C19 corrected bound, GRH fields deleted.**
   `c19_selmer_dim_eq_six : dim = 6` →
   `c19_selmer_dim_between_six_and_twelve_local_audit :
   6 ≤ dim ∧ dim ≤ 12`, local-audit-labelled, not discharged
   (saturation fake dim 6 + quotient bound ≤12; equality needs
   Cl[2] kernel vanishing / GRH `h_K=1`, not asserted).
   `c19_grh_input`/`c19_grh_input_holds` deleted.
   `c19_integral_vanishes` → `c19_integral_vanishes_local_audit`;
   ann wording corrected as C13 (margin `dim V_ann ≥ 6`).
   Derived `c19_rank_le_twelve` (`1 ≤ rank ≤ 12 ≤ 16 = g−2`).
4. **Forced dispatch consequence.** Imported
   `C13ColemanInputs`/`C19ColemanInputs` demand
   `selmer_dim_eq_three_GRH : dim = 3` resp. GRH Prop +
   `selmer_dim_eq_six : dim = 6`; a ≤ bound cannot supply them
   and dummy exact values would be a disguised equality claim
   (not done). `c13_coleman`/`c19_coleman` deleted; new in-file
   mirrors `c13_centre_const_eq_zero`, `c13_integral_points`,
   `c13_no_repunit_26`, `c19_integral_points`,
   `c19_no_repunit_38` using only the fields the checked
   imported `integral_points` proofs consumed. (O1) fields were
   already inert downstream of (O3); they stay as corrected-bound
   provenance. Relaxing the imported structures = separate
   edit + serialized recheck, not done.
5. Namespace `…AssemblyV7`; `#print axioms` list updated
   (11 entries); header/footer rewritten with staging
   (`/tmp/r1h2_asm_v7`, log-vanishes module added in dependency
   order) and check risks. Everything else v6 verbatim:
   spectral tail, finite, mod-4, H2 statement, dispatch shape.

## Not claimed

No proof/disproof, no Selmer equality (`dim=3`/`dim=6`), no GRH
discharge or GRH premise, no local-audit discharge, no (O3)
annihilator/vanishes discharge from saturation. Expected at
check: EXIT:0, standard-3 axioms for all `#print axioms`
entries, conditional only on the 44 labelled fields.
