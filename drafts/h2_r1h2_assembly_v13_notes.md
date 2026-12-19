# Assembly v13 — notes (root_data wired; C7 = vanishes V1–V3 only)

Date 2026-12-19, wave5 2/6. Draft:
`drafts/h2_r1h2_assembly_v13.lean.txt` (920 lines, no
`sorry` in code, minimal imports = v12 +
`h2_c7_root_data`; never `import Mathlib` wholesale).
**No Lean run by author** (task instruction) — serialized
check owed, staging/risks in file footer
(`/tmp/r1h2_asm_v13`). Leaf OPEN; conditional on
`RemainingInputs` only; C13/C19 annihilator/pattern/
vanishes fields remain GRH/kerψ=0-conditional, labels
verbatim from v12 — closure conditional on them does not
count toward R1.H2. Supersedes v12 (checked EXIT:0
conditional, `drafts/h2_r1h2_assembly_v12_check_wave4.log`,
standard-3, 13 fields). C13/C19 fields and all non-C7
proofs verbatim from v12 (mechanical transform; diff is
header, C7 block, namespace, footer).

## Input check status (honest)

- `h2_c7_log_inf_cert`, `h2_c7_vanishes_cert`: **EXIT:0**,
  wave4 logs, standard-3, linter warnings only. v12's
  "shapes assumed" caveats for these two are retired.
- `h2_c7_root_data`: **NOT green, fixing separately.**
  Wave4 log: errors from line 143 (application type
  mismatch in ErrGe approximation calculus), 74 `error:`
  lines, maxErrors cutoff. v13 wires exported shapes
  only: `affineRootData`, `infLinData`, `infCubData`,
  `coreOfRootData`, `alpha1`, `alpha2`, `tLin`, `tau`
  (namespace `GoormaghtighH2C7RootData`, signatures read
  from source: `infLinData` l.2529, `infCubData` l.2963,
  `coreOfRootData (hvan)` l.2983, `affineRootData` l.640).
  No discharge claimed until the fixed module re-checks
  EXIT:0 standard-3 with those shapes unchanged. Use
  sites if a shape changes: `c7L`, `c7L_eq_explicit`,
  `c7_tsum_obligations`,
  `RemainingInputs.c7_log_vanishes_inputs`, import.

## What changed: C7 4 fields → 1

Deleted as fields, now concrete root_data terms:
`c7_root`, `c7_inf_lin`, `c7_inf_cub`. `c7L` is a closed
definition via the data projections
(`affineRootData.α₁/α₂`, `infLinData.tLin`,
`infCubData.τ`) so `obligationsOfAffine` +
`infObligationsOfData` apply syntactically;
`c7L_eq_explicit : c7L = lcertOf (taffOf alpha1 alpha2)
(tinfLinOf · tLin) (tinfCubOf · tau) := rfl`
(projection-of-constructor reduction — main new defeq
risk, fallback in footer (ii)). `c7_tsum_obligations`,
`c7_log_val4`, `c7_log_val_zero_add_five` are now
unconditional top-level theorems (modulo root_data
check). Sole remaining C7 field:
`c7_vanishes_cert : C7VanishesCertExists c7L` — V1
(logJ D0 comps 0,4,5 = c7L) + V2 (identification) + V3
(rank-one relation, dim Sel⁽²⁾ = 1 unconditional, no
GRH). No longer a dependent field. All identification
content (α₁/α₂/tLin/τ and a63/b63 really are the
63·D₀ Coleman ingredients, disk signs) is exactly
V1/V2 at the fixed explicit c7L; v12's junk-data escape
is closed, nothing weakened.
`RemainingInputs.c7_log_vanishes_inputs` via
`coreOfRootData H.c7_vanishes`; dispatch unchanged.

## Count honesty

Literal fields **13 → 10** (C7 1 + C13 5 + C19 4),
counted from the structure. Genuine deletion, not
bundling: 13 prop sub-obligations (root 4, inf_lin 1,
inf_cub 8) + 4 data items (α₁, α₂, tLin, τ) supplied by
concrete terms. **Quote as "10 fields modulo root_data
fix"** until that module checks green — bare "10" would
overclaim while its wave4 log is red. Remaining
sub-obligation denominator: C7 5 props (V1×3 + V2 + V3)
+ existential data (J, D0, pt, logJ); C13 coeff + 4
props; C19 coeff + 3 props. **Total 12 prop
sub-obligations + 2 coeff data + V1–V3 existential
package** (v12: 25 + 6).

No discharge claimed for V1–V3 or any C13/C19 field;
no GRH/kerψ=0 discharge; no unconditional Selmer/rank
upper bound.

## Check owed / risks

Serialized staging in footer (v12 recipe +
`h2_c7_root_data` after `h2_c7_log_inf_cert`, fixed
version). `#print axioms` 16 entries (v12 15 +
`c7L_eq_explicit`), expected standard-3 conditional on
the 10 fields, once root_data is green. Main risks:
root_data shape changes (use sites above);
`c7L_eq_explicit := rfl` defeq through
`rootDataOfHenselApprox` implicit inference (fallback
`unfold …; rfl` or explicit-form `c7L`, footer (ii));
`H.c7_vanishes` at `c7L` vs `coreOfRootData`'s explicit
vector (same defeq, `c7L_eq_explicit ▸` fallback).
