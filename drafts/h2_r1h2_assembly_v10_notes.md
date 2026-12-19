# Assembly v10 — notes (field count diff)

Date 2026-12-19. Draft: `drafts/h2_r1h2_assembly_v10.lean.txt`
(1022 lines, no `sorry`, minimal imports = v9 +
`h2_c13_disk_coeffs`, never `import Mathlib` wholesale).
**No Lean run by author** — serialized check owed, exact
staging/risks in the file footer (`/tmp/r1h2_asm_v10`).
Leaf OPEN; conditional on `RemainingInputs` only, whose
C13/C19 (O3) fields remain GRH/kerψ=0-conditional — a closure
conditional on them does not count toward R1.H2. Supersedes
v9 (checked EXIT:0 conditional,
`drafts/h2_r1h2_assembly_v9_check_wave.log`, standard-3,
17 fields).

## Field count diff: 17 → 18 (−2 +3)

| Curve | v9 | v10 | Change |
|---|---|---|---|
| C7 | 3 | 3 | none (bridge supplies nothing, below) |
| C13 | 7 | 8 | −2 disk, +3 restored pattern |
| C19 | 7 | 7 | none |
| **Total** | **17** | **18** | **+1 bookkeeping, content down** |

### C13 disk coefficients integrated (checked input)

`drafts/h2_c13_disk_coeffs.lean.txt` checked EXIT:0
(`drafts/h2_c13_disk_coeffs_check_wave.log`, standard-3
axioms, one `simpa` linter warning). Wired exactly per its
footer integration snippet, adapted to v9:

- Deleted fields `c13_disk_coeffs` (free data) and
  `c13_disk_coeffs_ok` (labelled (O4a) bounds).
- `c13_affine_expansion` restated with the explicit full
  12-coefficient sequence
  `GoormaghtighH2C13DiskCoeffs.c13DiskCoeffs c13_ann_coeff`
  inside `diskIntegral`. Still labelled (O4b) Coleman
  identification — NOT discharged. The 3-term
  `c13DiskCoeffs3 (annC10D0 L13) 1` D₀-only sequence is
  explicitly not wired (false substitute at rank 2–3).
- New derived theorem `RemainingInputs.c13_disk_coeffs_ok`
  (name kept so the mirror use site is unchanged) :=
  checked `c13DiskCoeffs_ok` applied to pattern fields.
  Mirror `c13_integral_points`: two `H.c13_disk_coeffs`
  uses → explicit sequence; `H.c13_disk_coeffs_ok` now
  resolves to the derived theorem. `#print axioms` 9 → 10.
- **Why +3:** checked `c13DiskCoeffs_ok` consumes
  integrality of all `c_j`, `v₂(c₀)=0` (+ retained
  `c13_ann_c0_ne_zero`), `c₁` even-or-zero. Those were v8
  fields `c13_ann_integral`, `c13_ann_c0_val`,
  `c13_ann_c1_even`, deleted in v9 as inert only because
  the free `c13_disk_coeffs_ok` field bypassed them. With
  the explicit sequence they are load-bearing, so v10
  restores exactly those three, statements verbatim from
  v8. Not new content: part of the GRH/kerψ=0-conditional
  mod-2 pattern already in the provenance block. The rest
  of the pattern (`c₂..c₉` even, `c₁₀`/`c₁₁` units) stays
  deleted — the checked proof doesn't need it.
- Count honesty: bundling the three pattern props into one
  conjunction field, or folding
  `DiskCoeffs (explicit sequence)` into
  `c13_affine_expansion`, would report 15–16 with identical
  logical content. v10 does neither; 18 is the honest
  count, and logical content strictly decreased (chosen
  data + labelled bounds → definition + checked proof).

Retained v10 core (18): C7 `c7_log_val4`,
`c7_log_val_zero_add_five`, `c7_vanishes`; C13
`c13_ann_coeff`, `c13_ann_integral`, `c13_ann_c0_ne_zero`,
`c13_ann_c0_val`, `c13_ann_c1_even`, `c13_integral`,
`c13_integral_vanishes_grh_ker_psi_eq_zero`,
`c13_affine_expansion` (restated); C19 `c19_ann_coeff`,
`c19_ann_vanishes_D0`, `c19_integral`,
`c19_integral_vanishes_grh_ker_psi_eq_zero`,
`c19_disk_coeffs`, `c19_disk_coeffs_ok`,
`c19_affine_expansion`.

### C7 bridge discharge: checked, nothing wired

`drafts/h2_c7_bridge_discharge.lean.txt` checked EXIT:0
(`drafts/h2_c7_bridge_discharge_check_wave.log`, warnings
only: `letI`/`haveI` style, unused variables, deprecated
`push_neg`). It genuinely supplies **no** retained C7
field, so v10 does not import it (importing would pull the
Selmer-cert/finite-certs chain for zero consumed theorems):

- Proved there: `prime_P_unconditional` (Pratt glue, with
  the `1 < p` repair of the false-as-stated
  `zmod_pow_ne_one_of_powMod`), `toSelmerCertificate` /
  rank-dimension packaging from `C7SelmerBridgeV2`,
  `vec2_class_eq`, point nontorsion, abstract
  `VanishesShape` split of `c7_vanishes`. All of this feeds
  the deleted inert `c7_selmer` provenance, not a retained
  field.
- Still owed there (data tables, per its footer/notes):
  `norm_table` (15 lifts/norms; `π_P,2/3/4`
  transcript-labelled until CRT certificate), Legendre
  tables at 17/P, `vec2` witnesses `w,t,s` (degree-91
  quotient certificate), Minkowski prime list + principal
  generators + exact bound, `eisP` sign convention; plus
  labelled G1/G2/G6 and `FiniteCertBridgeV2` bridge
  implications. Shapes are real, contents are not yet
  supplied.
- Consequently `c7_log_val4`, `c7_log_val_zero_add_five`
  (exact-tsum certificate still the route) and
  `c7_vanishes` (both halves: Coleman identification +
  annihilation on `J(ℚ)`) remain labelled exactly as in
  v9. No C7 discharge is claimed. No GRH in C7.

## Labels, dispatch, not claimed

- GRH/kerψ=0 labels preserved exactly; restored C13 pattern
  fields carry the same conditional pattern status (docs
  say so). `dim Sel = 3 + dim kerψ` / `6 + dim kerψ`, no
  unconditional Selmer/rank upper bound anywhere.
- Dispatch unchanged except C13 mirror explicit-sequence
  uses above; C19 untouched (its disk-coeffs integration
  is a separate task, not done here).
- No proof/disproof, no (O4b) discharge, no C7 field
  discharge, no GRH/kerψ=0 discharge.
- Expected at serialized check: EXIT:0, standard-3 axioms,
  conditional only on the 18 labelled fields. Main risks
  (footer): derived-theorem/field name reuse
  `RemainingInputs.c13_disk_coeffs_ok` dot-notation
  resolution (fallback rename `..._derived`), explicit-
  sequence unification in mirror/`diskIntegral_ne_zero`,
  checked `c13DiskCoeffs_ok` argument order
  `hInt hc₀ hc₀val hc₁` (verified vs source), downstream
  v9 suppliers break on deleted disk fields + must supply
  3 pattern fields (intended).
