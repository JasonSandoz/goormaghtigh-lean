# Moonshot 237 — New test-function families / zero-sum input for BDDF δ at t17–C19

Verdict: **KILLED** (computed, `drafts/moonshot237.py`, EXIT:0, ~6 s).
Best new family gains ≤ +1.42 over the banked plateau and ≤ +0.07 over
re-optimised plateau, against anchored deficits 18.27/25.59/30.35.
Even the unattainable ideal `f≡1` cap and even crediting the *full
expected* discarded zero sum leave every margin negative at B0=1e6.
`delta_paid=0, closes=0`, H2 OPEN. No git, no Lean.

## Setup (banked inputs, swarm116/129)

BDDF ceiling `W ≤ D0 + ∫(1−f)H + 4∫₀^∞f/d`, `D0=log|D_K|−n(γ+log4π)−1`,
`H=n/sinh x+1/(1+cosh x)`, plateau `A=Bt=32.5`, B0=1e6 (`L=13.8155`),
incl-all-S anchored margins (exact `W_S`, t14-anchored `W_all` est.):

| | n | d | D0 | ceil | anchored margin | density margin | residual |
|---|---|---|---|---|---|---|---|
| t17 | 33 | 256 | 61.5657 | 62.2534 | −18.27±1.5 | −5.9119 | 12.3581 |
| t18 | 35 | 32 | 67.8683 | 72.8263 | −25.59±1.5 | −13.2602 | 12.3298 |
| C19 | 37 | 1024 | 74.2918 | 74.5317 | −30.35±1.5 | −18.0231 | 12.3269 |

Script reproduces banked ceilings to <0.01 and `W_S`=3.8874/7.1120/4.0545
exactly. (t17 iso discharge since, kerDimUpper 7→5, d 256→1024, only
lowers the pole term further; banked d kept for comparability, and it
does not touch the slope cap below.) Residual = density − anchored
margin ≈ 12.33–12.36 at all three fields: the field-Mertens/residue
shift, equivalently the expected size of the discarded zero sum.

## New families tested (not Hann/SoS/f_cos/plateau/tent)

All even, `f(0)=1`, `0≤f≤1`, `f̂≥0`, scale optimised per field:
Gaussian `exp(−x²/2a²)`, sech, Cauchy `1/(1+(x/a)²)`, Matérn ν=3/2 and
5/2, exp-power `exp(−(x/a)^1.5)` (Schoenberg), Fejér/sinc²
`(sin(x/2a)/(x/2a))²` (FT triangular), Wendland `(1−x/S)⁴(4x/S+1)₊`
(PD in R³). Margin transfer is honest: anchored margin of new `f` =
banked plateau margin + Δ(density margin) + ΔW_S − Δceiling, with
`W_S(f)` recomputed on the exact swarm129 S-ideal norms; the
field-Mertens shift multiplies `f(0)=1` and cancels in Δ.

Anchored margins at optimal scale (gain vs banked plateau):

| family | t17 | t18 | C19 |
|---|---|---|---|
| gauss | −17.44 (+0.83) | −25.51 (+0.08) | −28.94 (+1.41) |
| sech | −17.70 (+0.57) | −26.52 (−0.93) | −29.05 (+1.30) |
| cauchy | −18.02 (+0.25) | −28.09 (−2.50) | −29.13 (+1.22) |
| matern32 | −17.95 (+0.32) | −27.20 (−1.61) | −29.15 (+1.20) |
| matern52 | −17.67 (+0.60) | −26.36 (−0.77) | −29.04 (+1.31) |
| exppow15 | −18.39 (−0.12) | −27.94 (−2.35) | −29.41 (+0.94) |
| fejer | **−17.42 (+0.85)** | −25.54 (+0.05) | **−28.93 (+1.42)** |
| wendland | −17.61 (+0.66) | −25.97 (−0.38) | −29.32 (+1.03) |
| plateau re-opt (grid, small held fixed) | −17.47 (+0.80) | **−25.43 (+0.16)** | −28.99 (+1.36) |

So the "new family" advantage over simply re-optimising plateau is
+0.05 (t17), −0.08 (t18), +0.07 (C19) — shape is already near-optimal;
the gains vs banked are mostly the wider scale the banked grid capped.
Crossing B0 shrinks by at most `e^{1.42/3.63}≈1.5×` vs banked
(≈1.02× vs re-optimised plateau), against crossings ~2e8/2.2e9/9.4e9.
Heavy tails (Cauchy/Matérn/exppow) are actively bad at t18 where
`d=32` makes the pole term `4∫f/d` expensive (ceil−D0=4.96 already).

## Why no family can rescue at fixed B0 (universal cap)

Admissible `f` (PD, `f(0)=1`, `f≥0` to discard non-split primes) has
`0≤f≤1`, so `W(f)≤W(f≡1)` termwise and `ceil(f)≥D0` (H-integral and
pole both ≥0). Script: `Wdens(1)=54.2816`, `W_S(1)`=3.8953/7.1345/4.0660,
hence

```
density margin  ≤ −3.39 (t17),  −6.45 (t18),  −15.94 (C19)
anchored margin ≤ −15.75,        −18.78,        −28.27   (residual-shifted, est.)
```

The slope cap is the whole story: `dW/dL=4f(L)≤4`, ceiling floor is
already `D0` with plateau only 0.69/4.96/0.24 above it, and `W` at
`L=13.82` cannot reach `D0` for any shape. Only larger B0 (Jason-scale
campaign) or a non-explicit-formula input moves these slices.

## Automorphic / zero-density input: wrong direction, and capped anyway

Discarding zeros (`f̂≥0`) throws away a nonnegative sum
`(1/d)Σ_χ Σ_ρ f̂(γ_ρ)` over the unknown quotient characters χ of K
(GL₁/K Hecke L-functions; no automorphic lift over Q is available or
would change the sign structure). Crediting it in full at its expected
size ≈ residual 12.33 is *exactly* passing from anchored to density
margin — best-family density margins are still
**−5.06 / −13.18 / −16.60**. And no rigorous credit exists:
zero-density theorems (and zero-free regions) bound zero counts from
*above*/away from 1, i.e. they bound the discarded sum from above,
the wrong direction; a lower bound would need forced low-lying zeros
for every hypothetical χ, which GRH alone does not give (it puts zeros
on the line, not near γ=0 where `f̂` concentrates, width ~1/support).
A Siegel-type zero would help but cannot be forced. Do not re-staff
as Odlyzko-style sign-changing `f̂`, low-zero computation for ζ_K
(χ are unknown, ζ_K is one of d characters), or Rankin–Selberg
positivity — same cap, same wrong-direction bound.

## Result

```
RESULT moonshot237 t17_best=fejer@24.4_anchored-17.42_idealcap_dens-3.39_anchored-15.75_residual12.36 t18_best=plateau_reopt@24.0_anchored-25.43_idealcap_dens-6.45_anchored-18.78_residual12.33 C19_best=fejer@40.0_anchored-28.93_idealcap_dens-15.94_anchored-28.27_residual12.33 zero_sum_credit_max=density_margin_still_negative verdict=KILLED delta_paid=0 closes=0 EXIT:0
```

Friction: first script version evaluated `small(f)` over 200k primes
per (family, scale, field) and ran >2 min before being killed;
binning the `small(f)` coefficients on a 0.02 grid (same bins for all
`f`, error <1e-3, banked ceilings/W_S still reproduced exactly) cut
it to ~6 s. Rule: BDDF test-function sweeps bin `small(f)` coefficients
once per n; never re-sum primes inside a scale optimiser. Also
Wendland/exppow optima hit the scale-grid cap (a≈210) at t17/C19 —
immaterial (gains already below Fejér/plateau-reopt there), but grid
caps must be stated when quoting an optimum.
