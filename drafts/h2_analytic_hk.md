# Analytic route C13/C19: `h_K·R_K/R(U) < 2` — NO-GO (quantified)

Date 2026-12-19. No Lean run. Computation: `drafts/h2_analytic_hk.py`,
output `drafts/h2_analytic_hk.out` (20 s; system python3 + PARI 2.17.2
subprocess for `nfinit`, candidate-unit regulator, splitting types
`p ≤ 50000`, `lfun` probe). Single target R1.H2.R1.H2, branch B `t=13,19`.
Brief inputs taken as given: Louboutin alone `10^35/10^58`, Odlyzko root-disc
fails, Stark `n!` fails non-Galois, Cassels–Tate/`ker ψ` cap with
`Φ(Sel)=Φ(F)` alone not blocking. Correction to brief shorthand: C13
`105.25` is `log|disc|`, root discriminant is `67.36`; C19 root
discriminant is `171.25` (`log|disc|=190.30`).

## 0. Verdict

**NO-GO as a closure route for both curves; C19 strictly worse.**
Numerically the statement is true with the expected margin exactly 2
(`Q≈1`, §1–2), and Euler partials already see it to 0.1%. But every
rigorous route to the factor 2 has an error budget that does not close
simultaneously:

- small `σ-1` (where archimedean/disc factor is `<2` for free) needs an
  Euler-product tail bound at `σ≈1.01–1.05` that crude `a_p≤n` bounds miss
  by 1–2 orders of magnitude in the log (§3);
- larger `σ` (where the Euler tail is tame) needs proving 71–98% of the
  zero sum `Z(σ)` (§3), and the explicit-formula minorant excess alone
  (density estimate, before rigorous zero-density constants) already
  exceeds the `log 2 = 0.693` budget at the `σ` where the tail becomes
  manageable (§5);
- certified low zeros are not available: PARI `lfunzeros` overflows for
  both fields, and the approximate-functional-equation length at the
  height where the `Z` tail drops below 0.2 is `~10^25` (C13) /
  `~10^45` (C19) coefficients (§4);
- and even if `Q<2` were proved, it does **not** by itself give
  `h_K=1`, `Cl_K[2]=0`, `ker ψ=0`, or the annihilator pattern (§6).

This is a research-level analytic-number-theory project (Beurling–Selberg
minorant + explicit zero-density/off-line bounds + explicit Euler tail +
interval archimedean integrals), not a swarm wave, and it would enter Lean
only as a labelled hypothesis (no explicit formula / Dedekind-zeta analytic
theory in Mathlib). Do not allocate further waves to it unless the
ingredients in §7 appear.

## 1. Setup, `R(U)`, regulator ratio, target

`K=ℚ[z]/(g)`, `g=z^n+4∑_{i<n}z^i`, `n=25/37`, signature `(1,12)/(1,18)`,
`w=2`. `U=⟨-1,fu_1,…,fu_{r2}⟩` candidate units (bnfinit proposals,
re-verified in script: integral-basis denominator 1, norms `±1` exactly).
2-saturation (existing drafts) gives `I:=[𝒪_K^×:U]` **odd**, value unknown.
`R(U)` recomputed from embeddings (80-digit PARI roots, weighted log matrix,
delete one place; determinant independent of deleted place to 10 digits):

| | C13 | C19 |
|---|---|---|
| `log\|disc\|` / root disc | 105.2517 / 67.36 | 190.2966 / 171.25 |
| disc factor | `2^24·538073·1167482317·3456875449·140841385373621` | `2^36·433·467·22259·393611657377·362510470041896853815854444840444253302767198698173` |
| `R(U)` | `1.98375337×10^13` | `7.52964643×10^26` |
| `R(U)/R_bnfinit` (GRH) | 1.0000000000 | 1.0000000000 |
| `Res_pred=(2π)^{r2}R(U)/√\|disc\|` | 1.048415 | 0.834878 |
| target `Res ζ_K < 2·Res_pred` | 2.096831 | 1.669755 |
| Minkowski / Bach `12log²\|disc\|` | `2.27×10^14` / `1.33×10^5` | `2.12×10^28` / `4.35×10^5` |

Class number formula (`r1=1,w=2`): `Res ζ_K=(2π)^{r2}h_KR_K/√|disc|`, and
`R_K/R(U)=1/I`, so

```
Q := h_K·R_K/R(U) = h_K/I = Res ζ_K / Res_pred,   expected Q=1 (h_K=I=1).
```

Proving `Q<2` is proving the residue within a factor 2 of prediction.
Louboutin alone (brief `h_KR_K≲10^35/10^58`) gives `Q≲5.0×10^21 /
1.3×10^31`: hopeless by 21/31 orders. Stark-type `n!` index bounds
(`25!≈1.6×10^25`, `37!≈1.4×10^43`) are likewise useless against 2 even
where they apply, and per brief they do not apply non-Galois.

## 2. Splitting primes and Euler product: heuristic is excellent

Splitting types from `factormod(g,p)` (prime-ideal residue degrees at
ramified/index primes via `idealprimedec`), `p≤50000`, 5133 primes.
`a_p` = number of degree-1 prime ideals:

| | C13 | C19 |
|---|---|---|
| mean `a_p` / var / max | 1.0304 / 1.054 / 6 | 1.0107 / 1.050 / 7 |
| `a_p` distribution 0,1,2,3,4,5,6,(7) | 1862,1854,957,343,94,22,1 | 1906,1859,912,345,89,19,2,1 |
| `a_p`, `p≤50` | 2:1 3:1 5:0 7:1 11:0 13:1 17:1 19:1 23:3 29:0 31:1 37:1 41:1 43:1 47:1 | 2:1 3:1 5:0 7:1 11:1 13:1 17:2 19:1 23:0 29:2 31:0 37:1 41:2 43:1 47:1 |

Mean/var ≈ Poisson(1), as for `S_n` Frobenius. For `L=ζ_K/ζ` (entire,
`L(1)=Res ζ_K`), Euler partials
`L_X(s)=∏_{p≤X}(1-p^{-s})∏_i(1-p^{-f_i s})^{-1}`:

| X | C13 `L_X(1)` | C13 `L_X(1.1)` | C19 `L_X(1)` | C19 `L_X(1.1)` |
|---|---|---|---|---|
| 97 | 1.0415 | 0.9956 | 0.8017 | 0.8332 |
| 997 | 1.0406 | 0.9931 | 0.8192 | 0.8427 |
| 4999 | 1.0433 | 0.9945 | 0.8331 | 0.8493 |
| 19997 | 1.0449 | 0.9951 | 0.8345 | 0.8499 |
| 49999 | 1.0498 | 0.9967 | 0.8351 | 0.8501 |

`L_X(1)/Res_pred = 1.0013 / 1.0003` at `X=50000`. Mertens difference
`∑_{p≤X}(∑_i p^{-f_i}-1/p) = 0.0693 / -0.1579`, stable from `X≈1000`.
So the actual Euler tail beyond 50000 is `~10^-3` in the log. The entire
difficulty is *proving* a tail bound `≪0.693` without assuming the
cancellation `a_p-1` average 0 — i.e. without a prime-ideal theorem for
`K` with explicit error at `log X≈10.8`, `log|disc|=105/190`, where
classical zero-free regions (`β≤1-c/log|disc|`, `c` small) give decay
`X^{-c/log|disc|}≈1`.

## 3. The `σ` tradeoff: archimedean factor vs zero sum vs Euler tail

With `Λ_L(s)=|disc|^{s/2}Γ_C(s)^{r2}L(s)`, `Γ_C(s)=2(2π)^{-s}Γ(s)`,
Hadamard pairing gives, for `σ>1`,

```
log L(1) = log L(σ) + arch(σ) - Z(σ),
arch(σ) = ½(σ-1)log|disc| + r2·log(Γ_C(σ)/Γ_C(1)),
Z(σ) = Σ_{zero pairs} log[(t²+(σ-½)²)/(t²+¼)]   (critical-line form;
       off-line/Siegel quartets have the analogous ≥0 contribution).
```

`Z(σ)≥0` alone (monotonicity of `Λ_L` on `[1,σ]`) suffices iff
`exp(arch(σ))·L(σ) < 2·Res_pred`. Using `L_X(σ)` for `L(σ)`:

| σ | C13 arch | C13 `Z_req/Z_act` | C19 arch | C19 `Z_req/Z_act` |
|---|---|---|---|---|
| 1.01 | 0.237 | −0.461/0.232 (free) | 0.518 | −0.173/0.520 (free) |
| 1.02 | 0.477 | −0.228/0.465 (free) | 1.039 | 0.350/1.043 = 34% |
| 1.05 | 1.206 | 0.485/1.178 = 41% | 2.620 | 1.935/2.628 = 74% |
| 1.10 | 2.459 | 1.715/2.408 = 71% | 5.309 | 4.634/5.327 = 87% |
| 1.20 | 5.090 | 4.318/5.011 = 86% | 10.877 | 10.222/10.916 = 94% |
| 1.30 | 7.873 | 7.086/7.780 = 91% | 16.673 | 16.039/16.732 = 96% |
| 1.50 | 13.836 | 13.042/13.735 = 95% | 28.859 | 28.258/28.952 = 98% |

(`Z_req=arch-log(2Res_pred/L_X(σ))` is what must be proved `≤Z(σ)`;
`Z_act` is implied by `Res_pred` and `L_X(σ)`, i.e. assuming `Q=1` and
negligible Euler tail. Margin in `Z` is exactly `log 2` at every `σ`.)

Crude Euler-tail order estimates `n·∑_{p>X}p^{-σ}` (PNT-shaped
`nX^{1-σ}/((σ-1)log X)`, `a_p≤n`, no cancellation; rigorous versions are
worse by constants):

| X | field | σ=1.02 | 1.05 | 1.10 | 1.20 | 1.30 | 1.50 |
|---|---|---|---|---|---|---|---|
| 5×10^4 | C13 | 93 | 26.9 | 7.83 | 1.33 | 0.30 | 0.021 |
| 5×10^4 | C19 | 138 | 39.8 | 11.6 | 1.96 | 0.444 | 0.031 |
| 10^6 | C13 | 68.6 | 18.1 | 4.55 | 0.571 | 0.096 | 0.004 |
| 10^6 | C19 | 102 | 26.8 | 6.73 | 0.845 | 0.141 | 0.005 |
| 10^8 | C13 | 46.9 | 10.8 | 2.15 | 0.17 | 0.018 | 0.0003 |
| 10^8 | C19 | 69.5 | 16.0 | 3.18 | 0.252 | 0.027 | 0.0004 |

No window: at `σ` where `Z_req` is free/small (≤1.05) the crude tail is
`27–138` in the log vs budget `0.693`; at `σ` where the tail is `<0.693`
(σ≥1.2, X≥10^6) one must prove 86–94% of `Z(σ)`, i.e. `Z` to absolute
accuracy `<0.693` out of `5.0/10.9`. Splitting to `X=10^6/10^8` is not the
bottleneck (GP `factormod` loop: 5133 primes in ~1–1.5 s in prototype;
extrapolated ~15–25 s to `10^6`, ~20–30 min to `10^8`).

## 4. Low zeros: density, AFE length, PARI `lfun` overflow

Zero-density main term `A_K(t)/(2π)`,
`A_L(t)=log|disc|+r2[-2log(2π)+2Reψ(½+it)]`, `A_K=A_L+[-logπ+Reψ(¼+it/2)]`.
Archimedean cancellation makes `A_L(0)=14.0/53.4` despite
`log|disc|=105/190`, but `A_L` grows fast (many complex places):

| T | C13 `A_L(T)` | C13 `N_est(0<t<T)` | C13 AFE len `e^{A_L/2}` | C19 `A_L(T)` | C19 `N_est` | C19 AFE len |
|---|---|---|---|---|---|---|
| 0 | 14.0 | 0 | 1.1×10^3 | 53.4 | 0 | 4.0×10^11 |
| 0.5 | 40.3 | 1.6 | 5.7×10^8 | 92.9 | 5.2 | 1.5×10^20 |
| 1 | 59.9 | 5.5 | 1.0×10^13 | 122.3 | 13.7 | 3.6×10^26 |
| 2 | 77.5 | 16.4 | 6.8×10^16 | 148.7 | 35.3 | 1.9×10^32 |
| 5 | 99.7 | 59.2 | 4.5×10^21 | 182.0 | 115.2 | 3.3×10^39 |
| 10 | 116.4 | 146.1 | 1.9×10^25 | 207.0 | 271.2 | 9.0×10^44 |
| 20 | 133.0 | 347.5 | 7.7×10^28 | 232.0 | 624.2 | 2.4×10^50 |

`Z(σ)` tail beyond `T` (density integral; totals match `Z_act` to ~2%:
`Z(1.2)` density 4.97/10.68 vs implied 5.01/10.92):

| σ | field | tail T=0.5 | T=1 | T=2 | T=5 | T=10 | T=20 |
|---|---|---|---|---|---|---|---|
| 1.05 | C13 | 0.896 | 0.637 | 0.391 | 0.181 | 0.092 | 0.040 |
| 1.10 | C13 | 1.850 | 1.326 | 0.818 | 0.378 | 0.192 | 0.084 |
| 1.20 | C13 | 3.918 | 2.854 | 1.778 | 0.825 | 0.419 | 0.183 |
| 1.05 | C19 | 1.757 | 1.200 | 0.715 | 0.320 | 0.160 | 0.069 |
| 1.10 | C19 | 3.625 | 2.499 | 1.495 | 0.671 | 0.335 | 0.145 |
| 1.20 | C19 | 7.659 | 5.374 | 3.247 | 1.463 | 0.731 | 0.316 |

Certifying zeros to where the tail is `<0.2` needs `T≈10–20`,
`N≈150–350` (C13) / `270–620` (C19) zeros, at AFE lengths
`10^25–10^50`. Even `T=0.5` (1.6/5.2 expected zeros, `Z(1.1)` tail still
1.85/3.63) needs `5.7×10^8 / 1.5×10^20` coefficients. PARI confirms the
obstruction in its own terms: `lfuncreate(nf)` succeeds (conductor
`|disc|`, 46/83 digits) but `lfunzeros(L,1)` raises
`lfunzeros: overflow in lg()` for both fields (script probe;
`√|disc|=7.2×10^22 / 2.1×10^41`). Custom AFE/theta evaluation does not
rescue this: the archimedean factor that helps at `t=0` (`A_L(0)=14`,
C13) is gone by `t=0.5`. **Certified-low-zeros route: dead for both.**

Siegel zero: a real zero `β→1` would make `Res` small, so `Q<2` would be
*true more easily*, and its quartet contribution to `Z(σ)` is large
positive (`≈log((σ-β)/(1-β))`). It hurts the proof, not the statement:
a minorant `h_F≤h_σ` must also hold at complex `γ=i(β-½)` (where
`h_σ(γ)→∞`, so this direction is favourable) and for general off-line
quartets, where standard unconditional Odlyzko handling invokes
zero-free regions with constants depending on `log|disc|=105/190`.
Assuming no Siegel/off-line zeros is GRH in a box — exactly what cannot
be certified per above.

## 5. Explicit-formula test functions: excess already eats the budget

Weil explicit formula for `L=ζ_K/ζ`, test function `F` supported in
`[-α,α]`, `h(t)=∫F(x)e^{itx}dx`:
`∑_ρ h(γ_ρ) = (1/2π)∫h(t)A_L(t)dt - 2·prime_diff(F)`, prime sum over
prime ideals with `log N𝔭<α` minus rational primes (computable from §2
splitting for `α≤log 50000=10.8`).

**Fejér/Odlyzko shape** `F=(1-|x|/α)_+`, `h=α·sinc²(αt/2)≥0`:
`log|disc| ≥ log|disc| - margin`, `margin=∑h(γ)`:

| α | C13 margin | C13 rootdisc ≥ | C19 margin | C19 rootdisc ≥ |
|---|---|---|---|---|
| 2 | 54.60 | 7.58 | 114.01 | 7.86 |
| 4 | 39.18 | 14.05 | 92.77 | 13.96 |
| 6 | 29.68 | 20.55 | 82.87 | 18.24 |
| 8 | 22.69 | 27.18 | 74.79 | 22.69 |
| 10.8 | 15.35 | 36.46 | 64.15 | 30.25 |

Actual root discriminants 67.36/171.25. Even at `α=10.8` (`X=50000`
splitting) the simple Fejér bound is a factor ~2/~6 short in root
discriminant; optimal Odlyzko functions improve constants, not the
conclusion (brief: Odlyzko fails). The margin `∑h(γ)=15.3/64.1` is the
zero sum that positivity drops — compare budget `0.693` in `Z`.

**Bandlimited `g_σ` minorant attempt.** `h_σ(t)=log[(t²+(σ-½)²)/(t²+¼)]`
has Fourier transform `g_σ(x)=(e^{-|x|/2}-e^{-(½+δ)|x|})/|x|`, `δ=σ-1`.
Take `F(x)=g_σ(x)(1-(x/α)²)²`, `|x|<α`. Then
`RHS=arch_int-2·prime_diff=∑_ρ h_F(γ_ρ)`, to be compared with
`2Z(σ)=∑_ρ h_σ(γ_ρ)`. `diff=RHS-2Z_act>0` is excess that a rigorous
argument must bound (minorant failure, mostly `h_F` tail from the kink of
`g_σ` at 0); `excess_int=∫(A_L/2π)[h_F-h_σ]_+dt` is its density estimate:

| δ | α | C13 diff | C13 excess_int | C19 diff | C19 excess_int |
|---|---|---|---|---|---|
| 0.02 | 8 | 0.232 | 0.127 | 0.380 | 0.230 |
| 0.02 | 10.8 | 0.285 | 0.153 | 0.483 | 0.271 |
| 0.05 | 8 | 0.576 | 0.316 | 0.942 | 0.569 |
| 0.05 | 10.8 | 0.710 | 0.382 | 1.203 | 0.675 |
| 0.10 | 8 | 1.133 | 0.625 | 1.858 | 1.123 |
| 0.10 | 10.8 | 1.407 | 0.759 | 2.387 | 1.341 |
| 0.20 | 8 | 2.193 | 1.227 | 3.624 | 2.194 |
| 0.20 | 10.8 | 2.763 | 1.505 | 4.705 | 2.651 |

Budget is `diff`-error `<1.386` (i.e. `0.693` in `Z`) *minus* Euler tail
and all other errors, and `excess_int` is only the density main term —
a rigorous zero-density upper bound for `∑[h_F-h_σ]_+` will be larger,
before off-line/Siegel terms. Simultaneous check (best compromises):
C13 `σ=1.10,α=10.8`: excess_int `0.759>0.693` already, Euler tail crude
`7.83`. C13 `σ=1.20,α=8`: excess `1.227`, tail (X=5×10^4) `1.33`.
C19 `σ=1.05,α=8`: excess `0.569`, tail `39.8`. C19 `σ=1.10,α=8`:
excess `1.123`, tail `11.6`. **No parameter window closes.** An optimized
Beurling–Selberg minorant (smoothing the `g_σ` kink at 0, extremal
bandlimited minorant for the density measure) might reduce excess by a
factor of a few — that is precisely the unbuilt research ingredient,
together with explicit zero-density constants at `log|disc|=105/190`.

## 6. Downstream logic: `Q<2` alone does not close anything

`Q=h_K/I<2` with `I` odd (2-saturation) does not imply `h_K=1` or
`Cl_K[2]=0`: e.g. `(h_K,I)=(2,3),(4,3),(6,5)` all satisfy `Q<2` with
`2|h_K`. It does not bound `dim ker ψ` (thresholds need `≤7/≤10`), nor
prove `Φ(Sel)=Φ(F)` or the good-pattern annihilator. Per brief,
Cassels–Tate/`ker ψ` cap arguments with `Φ(Sel)=Φ(F)` alone do not block
the pattern — but the analytic bound also does not *supply* `Φ(Sel)=Φ(F)`.
To use `Q<2` downstream one additionally needs e.g. `I=1` (full unit
saturation at odd primes, not just mod squares), or a relation-lattice
identity making `h_K/I` integral, or a direct `ker ψ`/`Φ` argument.
None is in hand. This gap is independent of the analytic difficulty:
even a proved `Q<2` would leave the GRH label essentially where it is.

## 7. What would change the verdict

1. A rigorous Beurling–Selberg-type minorant for `h_σ` at some
   `σ≈1.1–1.2`, `α≈14–18` (`X≈10^6–10^8` splitting, feasible) with
   *proved* excess `<0.2` in `Z`, including off-line/Siegel quartets —
   i.e. explicit zero-density bounds with usable constants at
   `log|disc|=105/190`, not density main terms.
2. Explicit Euler-tail bound at that `σ,X` with constants (explicit
   prime-sum bounds + `a_p≤n` is borderline at `σ=1.2,X=10^8`:
   PNT-shaped `0.17/0.25`, before constants).
3. Interval-arithmetic archimedean integrals and prime sums (routine
   but unbuilt), and a Lean labelled-hypothesis transcription.
4. Downstream: `I=1` or equivalent (§6).

Absent (1), further numeric optimization of test-function shape is not
expected to close a budget that is already exceeded by the density main
term at every feasible `(σ,α)`. **Recommendation: NO-GO; record as dead
end for swarm purposes, keep GRH label on `h_K=1`/Selmer dims, pursue
`ker ψ`/`Φ` or certification routes instead.**
