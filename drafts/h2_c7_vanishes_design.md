# C₇ `vanishes` — certificate design avoiding a Jacobian in Mathlib

Date 2026-12-19. **No Lean run** (per task; serialized check owed,
staging/risks in draft footer). Draft:
`drafts/h2_c7_vanishes_cert.lean.txt` (no `sorry`).
Context: `h2_c7_log_vanishes.md` (log shrink 3→2, tsum skeleton,
`vanishes` bridge), `h2_c7_integral_def.md` (diskwise integral),
`h2_c7_coleman_cert_design.md` (O2 exact-tsum `Lcert`),
`h2_c7_bridge_discharge.md` (Selmer G1–G6 shapes, `vanishes_of_shape`),
STATUS/OBLIGATIONS rows 13–14. `dim Sel⁽²⁾(J/ℚ) = 1`, rank 1,
Sha[2] = 0, **unconditional** (`bnfcertify = 1`, h = 1); no GRH
anywhere in C7. Correct `v₂(L) = (1,1,5,2,1,3)`,
`L/2 mod 256 = (179,31,240,202,241,52)`, `annA4 L ≡ 169 (mod 256)`,
a unit; spurious `(1,1,4,2,3,1)`/u-series must not be reused.

## 1. What remains, exactly

After the disk-coeffs + integral-def + log-shrink discharges, the
C7 Coleman surface is three fields (`C7LogVanishesInputs`):

```
log_val4              : (L 4).valuation = 1
log_val_zero_add_five : (L 0 + L 5).valuation = 1
vanishes              : ∀ x y : ℤ, x^2+x = S y → c7Integral L x y = 0
```

The two log fields are about the explicit vector `L` and have a
discharge path (exact tsum `L := Lcert`, nine mod-16 obligations,
affine chunk done; ~1250–2000 lines total, cert design O2a–O2f).
`vanishes` packages (i) identification of the true Coleman
integral `∫_∞^q ω`, `ω = ω₀ + annA4 L·ω₄ + ω₅`, with the
diskwise-defined `c7Integral`, and (ii) annihilation of `J(ℚ)` by
`ω`. Mathlib has no Jacobian, Coleman integration, or formal-group
log, so neither half is formalisable from first principles today.
The question is therefore not "prove `vanishes`" but "state the
labelled remainder in its most primitive, separately auditable
form, prove everything downstream of it, and identify what a
future discharge must actually supply". That is what the draft
does. It is a decomposition, not a discharge, and must not be
reported as one.

## 2. The decomposition (implemented in the draft)

`J` is an abstract `AddCommGroup` (intended: `J(ℚ)`), with
`D0 = [(0,0) − ∞]`, `pt x y = [(x,y) − ∞]`,
`logJ : J →+ (Fin 6 → ℚ_[2])` the Coleman log in the basis
`ω_j = y^j dy/X`. Annihilator made explicit:
`omegaCoeff L = (1,0,0,0,annA4 L,1)`,
`omegaEval L v = v₀ + annA4 L·v₄ + v₅`. Three labelled fields
(`C7VanishesCert`):

| field | statement | mathematical source |
|---|---|---|
| V1 `log_D0_zero/four/five` | `logJ D0 j = L j` for `j = 0,4,5` only | explicit 2-adic log of `D₀`: `63•D₀` Mumford `a63/b63` (`63 = #J(𝔽₂)`), tiny integrals on the three residue disks summing to `63L` (affine roots `α₁≡2380`, `α₂≡1474`, `γ=1/β≡3476 mod 4096`, cubic trace at ∞) |
| V2 `identification` | `c7Integral L x y = omegaEval L (logJ (pt x y))` at integral points | Coleman expansion on affine disks: tiny integral `= diskIntegral (c7DiskCoeffs (annA4 L)) y` (coefficients already explicit/checked), centre constants `±L_ω`, sign `(−1)^x`, convergence `v₂(y) ≥ 1` |
| V3 `rank_one_relation` | `∃ n≠0, m, T` torsion, `n • pt x y = m • D0 + T` | `dim Sel⁽²⁾ = 1` unconditional ⇒ rank `≤ 1`; `D₀` non-torsion (derived, §3) |

Proved in the draft from V1–V3 + `log_val4` (pure algebra, no
further labelled content):

- `logJ_torsion_eq_zero` — torsion logs vanish (`ℚ₂⁶`
  torsion-free). **Triviality of `J(ℚ)_tors` is not an input**
  (true here, `gcd(848,14791) = 1`, but unused).
- `omegaEval_logJ_D0_eq_zero` — `ω(log D₀) = L₀ + annA4 L·L₄ + L₅
  = 0` by the checked `ann_vanishes`. Annihilator construction
  needs only `L₄ ≠ 0`.
- `D0_nontorsion_of_cert` — `D₀` non-torsion is **derived** from
  V1 + `v₂(L₄) = 1`: `k•D₀ = 0 ⇒ k•L₄ = 0 ⇒ k = 0`. The explicit
  log computation itself certifies non-torsion; no separate field,
  no height/saturation input.
- `omegaEval_logJ_pt_eq_zero`, `vanishes_of_cert` — multiply by
  the relation's `n ≠ 0`, kill `m•D₀` and torsion terms, divide
  by `n` (`finite_index_absorption`, checked). **Saturation of
  `D₀` is exactly what this avoids**: `n` is existential, the
  index of `D₀` in `J(ℚ)` is never computed, the `ℓ = 67`
  saturation gap and the odd-`ℓ ≤ 100` table are evidence, not
  inputs. No generator of `J(ℚ)` is named.
- `toLogVanishesInputs`, `integral_points_of_cert`,
  `no_repunit_fourteen_solution_of_cert` — assembly wiring;
  `C7VanishesCertExists L` is the one-for-one replacement field
  for assembly v7's `c7_vanishes` (patch spec in draft footer).

## 3. Why V1 asserts only components 0, 4, 5

`ω` sees only `v₀, v₄, v₅`, and `Lcert` (the exact-tsum
definition that discharges the log fields) sets components
`1,2,3` to `0` — the true `log D₀` has `v₂(L₁,L₂,L₃) = (1,5,2)`,
so a full-vector field `logJ D0 = L` would be **false at
`L := Lcert`** and would block the O2 discharge from ever being
combined with the vanishes certificate. Componentwise V1 is the
strongest form compatible with both discharges. Same trap family
as truncated `L` (annihilator only mod 256 ⇒ `vanishes` false):
any "simplification" of `L` must be checked against V1/V2, not
just against the valuation fields.

## 4. Minimality / no hidden strength

None of V1–V3 restates `vanishes`, and each is load-bearing
(countermodels at the abstract-interface level):

- Drop V3: take `J = ℤ²`, `D0 = (1,0)`, `pt` hitting `(0,1)`,
  `logJ` with `ω(log (0,1)) ≠ 0`, V1/V2 holding — `vanishes`
  fails. This is the rank-2 world; V3 is precisely where
  Selmer dim 1 enters, and it enters as a *relation*, not as
  the numeral `selmer_dim = 1` (which is inert downstream —
  assembly's `c7_selmer` is provenance for V3, nothing more).
- Drop V1: `L` arbitrary with `v₂(L₄) = 1` but unrelated to
  `log D₀`; then `annA4 L` need not annihilate `log D₀` and
  annihilation collapses, while V2/V3 and both log fields can
  still hold. V1 is the tie between the explicit series and
  `D₀`; the tsum certificate alone (valuations of `Lcert`)
  does not provide it.
- Drop V2: V1/V3 say `ω` kills `log [q−∞]`, but `c7Integral`
  is then an unrelated diskwise formula; nothing forces it to
  vanish. V2 is the Coleman-expansion content.
- Log fields vs certificate: neither implies the other. Log
  fields are about explicit `L` (tsum certificate); V1–V3 are
  Coleman/Selmer content. With `L₄ = 0`, `c7Integral` is still
  defined and V2/V3 could hold while DiskCoeffs/unique-zero
  collapses — so `log_val4` stays. Conversely valuations say
  nothing about rational points.

Strength check in the other direction: V1+V2+V3 is not stronger
than `vanishes` + known math — each field is a true statement
about the intended instantiation, proved in the literature/
computation cited, and jointly they are exactly the standard
Coleman–Chabauty argument at rank 1 < genus 6 specialised to
integral points. No Sha, no `∞`-disk, no membership/O5, no
rational-points cover is needed for the repunit application.

## 5. Discharge routes, per field (avoiding a general Jacobian)

The abstract-`J` interface means a discharge never needs
"Jacobians in Mathlib" in general; it needs three concrete
constructions, in increasing order of difficulty:

1. **V3 (Selmer → relation).** Finite part already exists:
   `finite_kernel_check` axiom-free, kernel `{0, fu1·fu5·fu6}`,
   `vec2 = 4352` (selmer cert, EXIT:0 conditional). Remaining
   is the bridge G1 (descent description `α : Sel → Kˣ/Kˣ²`
   injective, local conditions at `S = {2,17,P}`), G2
   (`h_K = 1`, units `fu1..fu6` generate — `bnfcertify = 1`
   content; relation-matrix certificate is the only feasible
   finite form, Minkowski enumeration of 285405 prime ideals
   is not, bridge-data §4), G6 (descent injectivity ⇒ rank
   `≤ 1`; point class `= basisCoord`). Even with G1–G6 done,
   the last step "rank `≤ 1` + `D₀` non-torsion ⇒ V3 relation"
   is Mordell–Weil structure theory; at the abstract interface
   it can be taken as the labelled form of G6 itself
   (`descent_injective` shape in bridge discharge), i.e. V3
   *is* the usable output of the Selmer computation. Estimate:
   G1/G2/G6 formalisation is a multi-thousand-line project;
   realistically V3 stays labelled, with the finite kernel +
   `bnfcertify` transcript as its audit trail. Unconditional:
   no GRH label attaches to V3.
2. **V1 (explicit log of `D₀`).** The series side is the O2
   tsum certificate (in progress; affine obligations done,
   six infinity obligations remain, hardest `lin5+cub5`
   cancellation mod 16). V1 additionally needs: `a63/b63`
   really are `63•D₀` (Mumford/Cantor arithmetic over `ℚ` —
   finite, in principle `decide`/`norm_num`-checkable once
   Cantor addition for this curve is implemented as explicit
   polynomial arithmetic; coefficients are 196–294 digits, so
   this is a computation certificate, not a `decide`), and
   `63•log D₀ =` sum of tiny integrals over the three disks
   (Coleman log via Frobenius/tiny integrals — genuine Coleman
   theory, no Mathlib path). Realistic status: labelled, with
   the series computation (truncations 80/120/160 stable,
   `factorpadic` N=60) as audit trail.
3. **V2 (identification).** Sub-split: tiny-integral
   coefficients (done: `c7DiskCoeffs` explicit, DiskCoeffs
   checked), centre constant/sign (definitional in
   `c7Integral`), convergence at `v₂(y) ≥ 1` (termwise bounds
   already in `diskIntegral_ne_zero` machinery). Remaining
   core: true Coleman integral on a residue disk equals its
   tiny-integral series, and `∫_∞^q ω = ω(log [q−∞])`. No
   Mathlib path; labelled.

A Mumford-representation Jacobian for this specific curve
(Cantor algorithm as explicit polynomial arithmetic, associativity
by computation) could in principle discharge the *group* part of
V1/V3's language, but not Coleman log (V1/V2) nor descent (V3's
content) — it would move the label, not remove it, at large
cost. Not recommended. The abstract interface is the right
resting point until Mathlib grows Coleman integration.

## 6. False variants to avoid (dead-end candidates)

- `logJ D0 = L` full-vector: false at `Lcert` (§3).
- V3 with `n = 1` (`pt = m•D0 + T`): asserts `D₀` generates
  `J(ℚ)` up to torsion — saturation, unproved (`ℓ = 67` gap),
  and unnecessary. Any draft requiring it is a regression.
- V3 without torsion term: same saturation content in disguise
  (needs `J(ℚ)_tors = 0` *and* index control to absorb).
- Replacing V1–V3 by `∃ n≠0 m, n • c7Integral L x y =
  m • centreConst L`: logically sufficient given
  `centreConst = 0`, but collapses identification+annihilation
  back into one opaque field — hides exactly what this
  decomposition exposes. Do not adopt.
- Truncated `L_trunc` anywhere in V1/V2: annihilator correct
  only mod 256, V2 false (cert design dead end, unchanged).
- Citing assembly v7's `c7_selmer` numeral as discharging V3:
  it is inert provenance; V3 is the load-bearing form.

## 7. Assembly integration

Replace `c7_vanishes` by `c7_vanishes_cert :
C7VanishesCertExists L` (exact patch in draft footer); supply
`vanishes_of_cert_exists H.c7_vanishes_cert H.c7_log_val4`
where `H.c7_vanishes` was used. Field count unchanged. Gain is
decomposition + auditability (V1/V2/V3 separately sourced:
computation / Coleman theory / Selmer), plus `D₀` non-torsion
and torsion-vanishing derived rather than assumed, plus the
explicit statement that saturation/generator/torsion-triviality
are not inputs. `c7_selmer` may then be deleted from the
load-bearing surface as bookkeeping — explicitly not progress
on G1–G6. Leaf remains OPEN; nothing here is Lean-green until
the serialized check (risks in draft footer: `map_zsmul` form,
`simp [omegaEval]` on `omegaEval L 0`, `Fin 6` literal
simp, `ann_vanishes` defeq, existential-instance destructuring).

## Dead-end entry draft (for `dead_end.md`)

> **2026-12-19 — C7 `vanishes`: saturation/generator/torsion
> routes are unnecessary; full-vector `log D₀ = L` is false at
> `Lcert`.** Annihilation needs only the rank-one relation
> `∃ n≠0, m, T` torsion, `n•[q−∞] = m•D₀ + T` (from
> `dim Sel⁽²⁾ = 1` unconditional + `D₀` non-torsion, the latter
> derived from `v₂(L₄) = 1` via V1), torsion killed by `log`,
> division by `n` via `finite_index_absorption`. Drafts
> requiring `n = 1`, a generator of `J(ℚ)`, `J(ℚ)_tors = 0`, or
> the `ℓ = 67` saturation gap are regressions. Separately,
> `logJ D0 = L` as a `Fin 6` equality is false for the exact-tsum
> `Lcert` (components 1,2,3 zeroed; true valuations `(1,5,2)`);
> V1 must assert components `0,4,5` only, which is all `ω` sees.
> Design/draft: `drafts/h2_c7_vanishes_design.md`,
> `drafts/h2_c7_vanishes_cert.lean.txt` (unchecked, no `sorry`).
