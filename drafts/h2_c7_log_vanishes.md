# C₇ first chunk — log shrink 3→2, tsum certificate skeleton, `vanishes` bridge

Date 2026-12-19. **No Lean run** (per task; serialized check owed, staging
in draft footer). Draft: `drafts/h2_c7_log_vanishes.lean.txt` (571 lines,
no `sorry`). Computation: `drafts/h2_c7_log_vanishes_verify.py/.out`
(PARI `factorpadic` N=60, sign +1, truncations 80/120/160 stable;
a63/b63 parsed from `h2_c7_coleman_cert.lean.txt`). Context:
`h2_c7_coleman_cert_design.md` (O2a–O2f, 1250–2000 lines),
`h2_c7_integral_def.md` (diskwise integral), `h2_c7_coleman_formal.md`,
`h2_c7_saturation.py/.out` §D. Correct `v₂(L)=(1,1,5,2,1,3)`;
spurious `(1,1,4,2,3,1)` / u-series must not be reused.

## 1. Log field shrink 3→2 (implemented in draft)

Downstream uses are only `annA4_valuation` (needs `v₂(L₀+L₅)=v₂(L₄)=1`)
and `ann_vanishes` (needs `L₄≠0`). Replace in `C7ColemanInputs` /
assembly `RemainingInputs`

```
log_val0 : (L 0).valuation = 1
log_val4 : (L 4).valuation = 1
log_val5 : (L 5).valuation = 3
```
by
```
log_val4 : (L 4).valuation = 1
log_val_zero_add_five : (L 0 + L 5).valuation = 1
```
Draft proves: `log_val_sum_of_old` (old ⇒ new, strict ultrametric),
`annA4_valuation_of_shrunk` (unit, no ultrametric step),
`c7DiskCoeffs_annA4_ok_of_shrunk`. Converse false/unneeded.
`C7ColemanInputs` cannot be rebuilt from the pair (contains
`log_val0/5` literally), so draft proves `integral_points_shrunk` /
`no_repunit_fourteen_solution_shrunk` directly
(`diskIntegral_ne_zero` + explicit coeffs + `ann_vanishes` + `vanishes`).
Assembly: C7 Coleman fields 8→3, total 51→45 with integral-def patch;
exact patch in draft footer. Do not shrink further to
`(annA4 L).valuation=0 ∧ L 4≠0` (hides Coleman content, not certified).

## 2. Finite mod-16 data (computed this session)

Components of `T_j = 63·L_j = Taff+TinfLin+TinfCub`, stable trunc
80/120/160 (`.out`):

| j | Taff mod16 (v₂) | TinfLin mod16 (v₂) | TinfCub mod16 (v₂) | T mod16 | L mod16 |
|---|---|---|---|---|---|
| 0 | 10 (1) | 0 (11) | 0 (5) | 10 | 6 |
| 4 | 0 (5) | 8 (3) | 6 (1) | 14 | 2 |
| 5 | 0 (5) | 6 (1) | 2 (1) | 8 | 8 |

**Cancellation j=5: 6+2=8 mod 16**, both summands v₂=1, sum v₂=3 —
joint mod-16 computation essential; bounds alone give v₂≥1.
`T₀+T₅≡2`, `L₀+L₅≡14 (mod 16)`, `annA4≡9 (mod 16)`.
Mod 256: T=(26,158,152), components aff (250,160,224), lin (0,104,198),
cub (32,150,242); `L/2=(179,241,52)`, `annA4=169`.
Roots: α₁≡2380, α₂≡1474 (signs −1,+1), `4β≡621`, `γ=1/β≡3476 (mod 4096)`;
`t_lin` v₂=1, `t_lin/2≡101 (mod 256)`; cubic coeff vals (0,5,2,2) low→high;
`Tr(t_cub^e)` vals e=1..6: 1,2,1,5,3,2, residues mod16: 2,4,6,0,8,12
(β-basis coordinates; γ-basis in cert design differs).
W coeffs mod256 n=0..14 in `.out` (odd vanish; W₅=−1+2t²−3t⁴+4t⁶−…,
W₄=−t²+3t⁴−6t⁶+…, W₀=−t¹⁰+7t¹²−28t¹⁴+…); h=(1,−2,4,−10,26,−70,192,…).

Note shrink saving: labelled fields need only `T₄ mod 4`, `(T₀+T₅) mod 4`
(i.e. `T₅≡0 mod 4`); mod-16 table is the stronger certificate target,
retaining `v₂(L₅)=3` as a derived record theorem.

## 3. Tsum certificate skeleton (implemented interface, obligations labelled)

Exact series only: `L := Lcert`, `63·Lcert_j=Taff_j+TinfLin_j+TinfCub_j`
(cert draft). Truncated `L_trunc` makes `vanishes` **false** (annihilator
only mod 256) — dead end, do not use.

Draft isolates the whole O2 discharge as nine obligations
`C7TsumCertObligations A Lin Cub`: each component agrees with its
mod-16 residue above to error valuation ≥4 (`aff0/lin0/cub0/aff4/lin4/
cub4/aff5/lin5/cub5`). Proved from them (pure ultrametric perturbation
`valuation_eq_of_sub_valuation_gt`, `sub_valuation_ge_add`, unit-63):
`lcertOf_log_val4`, `lcertOf_log_val_zero_add_five`, `lcertOf_log_val5`
(record), and `coreOfCert` assembling the 3-field core at `Lcert` given
`vanishes`. Finite table consistency `decide`-checked in draft
(`mod16_component_sums`, `mod16_cancellation_j5`, `mod16_annihilator`) —
arithmetic only, not the certificate.

Remaining per obligation (O2a–O2e, unchanged estimates 1250–2000 total):
finite partial sum as `ZMod (2^k)` congruence (`decide`, k≤12; j=5
n≤N≈60 at majorant slope 1/6, ≈90 at 1/4) + tail bound (majorant
`v₂(c_{j,n})≥−n/6−C` — riskiest; `t_cub` decay; trace bound) +
approximation error (Hensel α₁,α₂,γ + Newton bound; cubic quotient
Lipschitz losses v₂(a63)≥−4, v₂(β)=−2). Easiest: aff0/lin0/cub0/aff4/aff5
(bounds/short sum). Hardest: lin5+cub5 jointly mod 16.
No obligation is proved in this chunk; none is an axiom/`sorry`.

## 4. `vanishes` bridge — minimal labelled form

Single field (in `C7LogVanishesInputs`, 3 fields total):
```
vanishes : ∀ x y : ℤ, x^2+x = S y → c7Integral L x y = 0
```
`c7Integral` = diskwise tiny integral + centre constant
`L₀+annA4 L·L₄+L₅`, sign (−1)ˣ (integral-def draft; equivalence with old
O3+O4b pair proved there). Packages exactly:
(i) **identification** — true Coleman `∫_∞^q ω` (`ω=ω₀+annA4 L·ω₄+ω₅`)
equals `c7Integral` on affine disks (centre constants ±L_ω, L = log D₀
normalised at (0,0), coefficient identification, tsum convergence
v₂(y)≥1, involution sign);
(ii) **annihilation** — integral =0 at integral points since ω kills
J(ℚ): dim Sel⁽²⁾=1 unconditional ⇒ rank≤1, D₀ finite index
(torsion 0; saturation unnecessary, `finite_index_absorption`),
Coleman log homomorphism, ω(log D₀)=0 by `annA4` construction.
Genuine: no Jacobian/Coleman integration/formal-group log in Mathlib;
no discharge path currently. Minimal: `vanishes` ⇏ log fields
(L₄=0/non-integral annA4 still defines `c7Integral`, DiskCoeffs fails,
unique-zero collapses) and log fields ⇏ `vanishes` (no rational-point
content). Rank/selmer inert downstream; disk coeffs/expansion/centre
proved or definitional. After O2 certificate, C7 Coleman content =
`vanishes` at explicit `Lcert` alone (`coreOfCert`).

## Check risks (draft footer detail)

`Padic.valuation_natCast`+`norm_num [padicValNat]` literal valuations;
`valuation_div_63` cast alignment; `simpa [tsumT]` residue arithmetic;
`exact_mod_cast` ℕ-cast vs literal in ℚ_[2]; `mod16Table` pattern match +
`decide` ZMod 16; `open` shadowing. Expected standard-3 axioms.
Not Lean-green; do not claim closure.
