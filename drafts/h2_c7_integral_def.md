# C₇ integral defined diskwise — `affine_expansion` definitional, `vanishes` sole core

Date 2026-12-19. **No Lean check run** (per task; serialized check
owed, staging command in draft footer). Draft:
`drafts/h2_c7_integral_def.lean.txt` (268 lines; imports
`h2_c7_coleman_formal`, sibling `h2_c7_disk_coeffs`, two parity
modules). Target: assembly v5 fields `c7_integral /
c7_integral_vanishes / c7_affine_expansion` (with sibling O4a
discharge of `c7_disk_coeffs(_ok)`).

## Definition

```
centreConst L := L 0 + annA4 L * L 4 + L 5
c7Integral L x y := (-1 : ℚ_[2])^x
  * (diskIntegral (c7DiskCoeffs (annA4 L)) (y : ℚ_[2]) + centreConst L)
```

Diskwise tiny integral + centre constant, sign by disk: integral
points have `y` even (proved in Coleman module), disks `(0,0)`
(`x` even, `X≡+1`, centre `+L_ω`) / `(-1,0)` (`x` odd, `X≡-1`,
involution flips both terms); `ε=(-1)ˣ`, `L` normalised at
`(x,y)=(0,0)`. Theorem `affine_expansion` in exactly the
`C7ColemanInputs.affine_expansion` shape, proof
`⟨(-1)^x, parity, rfl⟩`.

## Remaining labelled core, precisely

`C7IntegralInputs L`, 4 fields: `log_val0/4/5` (O2) and

```
vanishes : ∀ x y : ℤ, x^2+x = S y → c7Integral L x y = 0
```

`vanishes` = conjunction of old (O3) `c7_integral_vanishes` and
(O4b) `c7_affine_expansion`, no separate Lean statements left:
(i) identification of true Coleman `∫_∞^q ω` with the defined
formula (centre constants, tiny integral, coefficient
identification, sign, convergence); (ii) annihilation on `J(ℚ)`
(rank 1/Selmer, `D₀` finite index, torsion trivial, log
homomorphism). Packaging shrink, not a proof of either half;
equivalence in draft (`vanishes_of_old_fields`; converse
definitional). `toColemanInputs` rebuilds `C7ColemanInputs L`
(rank/selmer inert witnesses `1,1`, or assembly's `c7_selmer`
values); t=7 closure corollary included.

Assembly v5: delete 5 fields, add single `c7_vanishes`
(exact snippet in draft footer); field count 51 → 46 combined
with sibling disk-coeffs discharge. Risks: `centreConst` defeq
in `rfl`/`hsum`, parity lemma names (verified in local Mathlib),
namespace `open` shadowing (corollary qualifies explicitly).
Not Lean-green; do not claim closure.
