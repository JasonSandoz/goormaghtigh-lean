# Round 11 continuation — Quantum Specialist: Module D paper proof

Gate context (Jay, reprioritized): PHASE ONE CLOSE H1, BGK `d=2` Padé main
effort. Crude `a<=100` PASS (+0.425 nats/`m0`), `a<=64` thinner; total cost
1150–1950 lines / 18–32 checks; gate was a paper proof of the Module D
integral identity before Lean. Sources: `round11-quantum.md`,
`research-record.md` (Round 10 + LTS sync), BGK TAMS 373 (2020) §3
eqs. (18)–(22) in `lab/BeGhKr-TAMS-2020.txt`, Oceanswave leaf
`lab/tree/R1.H1.R1.lean`. **No Lean checks run. Nothing submitted.**
Lightweight exact/float python only (identity and constants re-verified
numerically, incl. `(m1,m2,a) = (1,3,101), (2,5,65), (3,7,65), (7,24,101)`
at 200-digit precision where cancellation requires it).

## 0. Verdict up front

1. **Module D is formalizable without the integral, without `π`, and
   without Gamma/Beta.** The BGK integral identity (22) is true and is
   proved on paper in §4 below (Beta expansion + Euler transformation),
   but it is *not needed for the bound*. A regrouping of the Hermite
   remainder — extending `Q`'s coefficients past its degree, where the
   full convolution vanishes — gives an exact positive series
   `δ = C(m2)·α·a^{-(m1+1)}·Σ_t A_t·binom(m1+t,m1)·a^{-t}` (§2), and the
   bound `δ ≤ 1/6` (in fact `δ ≤ 0.062`) at `a ≥ 101` follows from
   `A_t` decreasing, the negative-binomial series (in Mathlib), and an
   elementary binomial-mode bound on `A_0` (§3). This replaces the
   highest-risk module (contour/Beta/`π` bookkeeping, no lab precedent)
   with tsum comparison + finite-sum arguments, all of whose ingredients
   exist in Mathlib.
2. **Cost: Module D ≈ 300–480 lines / 5–7 checks standalone**
   (220–380 incremental if Module C shares the convolution/summability
   infrastructure), vs Round-11 estimate 300–500 / 4–7 for the integral
   route — similar lines, much lower risk. Programme total unchanged at
   ~1150–1950 / 18–32, central ~1500 / ~24. Formalizing the integral
   identity *as a statement* on top would add 150–300 lines / 3–5 checks
   for zero leaf value: **do not**.
3. **Oceanswave leaf: the `a ≤ 100` bound bites on `y`, not `x`** (§6).
   Desk `y = a` (smaller/longer base), `x = b`, `2k+5 = M`, `m0 = k+2`.
   It reduces the leaf to `y ∈ [2,100]`, `k` still unbounded, `x`
   still unbounded. Hypothesis-strengthening, not closure — same
   downstream wall as the `R1.H1.R2.H2` leaf, plus `y=2`
   (Ramanujan–Nagell) included in the leaf.
4. **Gate recommendation: PASS to Lean for Module D in series form**,
   conditional on Module C's coefficient-vanishing statement being
   frozen in `Ring.choose` form first (kill criteria §7).

## 1. Notation and inputs from Modules B/C

Jay letters: `R_M(a) = R_N(b)`, H1 case `N=3`, `M=2m0+1`, `m0 ≥ 2`,
`R_M(a) = b²+b+1`, `a ≥ 101` (main) resp. `a ≥ 65` (stretch).
`m1 = ceil(2m0/7) ≥ 1`, `m2 = m0+m1`, `α = sqrt((a-1)/a) = sqrt(1-1/a)`,
`C(k) := C(k,2) = 2^{k+v2(k!)}`, `2^k ≤ C(k) < 4^k` (Module B).
Padé polynomials (BGK (18)(19) at `d=2`), `z = -1/a`:

```
P(z) = Σ_{k=0}^{m1} binom(m2+1/2,k)·binom(m1+m2-k,m2)·z^k
Q(z) = Σ_{k=0}^{m2} binom(m1-1/2,k)·binom(m1+m2-k,m1)·z^k
δ    = C0·P1 - α·Q1 = C(m2)·a^{m2}·(P(z) - α·Q(z))
```

(last equality: `C0·P1 = a^{m2}C(m2)P(z)`, `Q1 = a^{m2}C(m2)Q(z)` by the
definitions in Round 11 §1.1). Ratio range, from `2m0/7 ≤ m1 ≤ m0/2`
(the upper bound: `ceil(2m0/7) ≤ m0/2` for `m0 ≥ 4` since
`2m0/7+6/7 ≤ m0/2 ⟺ m0 ≥ 4`; `m0=2,3` give `m1=1` directly):

```
3·m1 ≤ m2,   2·m2 ≤ 9·m1        (i.e. r := m2/m1 ∈ [3, 9/2])
```

**Input from Module C** (exact statement D needs): coefficient vanishing
`[z^N](P(z) - Q(z)·sqrt(1+z)) = 0` for `0 ≤ N ≤ m1+m2`, where
`sqrt(1+z) = Σ_{s≥0} binom(1/2,s)z^s` as a formal/absolutely convergent
series at `|z|<1`, and the `binom(·,·)` with half-integer top are
`Ring.choose`. Everything below is D's own work given that input and
`C(m2) < 4^{m2}` from B.

## 2. The regrouped remainder identity (Hermite remainder, series form)

Extend `Q`'s coefficients past its degree using the *generalized*
binomial in the second factor:

```
q̃_k = binom(m1-1/2,k)·binom_gen(m1+m2-k, m1),   k ≥ 0,
Q̃(z) = Σ_{k≥0} q̃_k z^k.
```

For `k ≤ m2`, `q̃_k` is `Q`'s coefficient. For `m2 < k ≤ m1+m2`,
`binom_gen(m1+m2-k,m1) = 0` (integer top `0 ≤ m1+m2-k < m1`). For
`k > m1+m2` the generalized binomial is nonzero:
`binom_gen(m1+m2-k,m1) = (-1)^{m1}·binom(k-m2-1,m1)`. Hence, with
`K := m1+m2+1`,

```
Q(z) = Q̃(z) - Tail(z),   Tail(z) = Σ_{t≥0} q̃_{K+t}·z^{K+t}.      (D1)
```

**Lemma D-a (full convolution).** For `N > m1`,
`F_N := Σ_{k=0}^{N} binom(m1-1/2,k)·binom_gen(m1+m2-k,m1)·binom(1/2,N-k) = 0`.

*Proof.* `φ(k) := binom_gen(m1+m2-k,m1)` is a polynomial in `k` of
degree `m1`; write `φ(k) = Σ_{s=0}^{m1} γ_s·k^{\underline{s}}` in the
falling-factorial basis. For each `s ≤ m1`, using
`k^{\underline{s}}·binom(m1-1/2,k) = (m1-1/2)^{\underline{s}}·binom(m1-1/2-s,k-s)`
and shifting `k' = k-s`, Chu–Vandermonde (generalized,
`Ring.choose.add_choose_eq` in Mathlib) gives

```
Σ_k binom(m1-1/2,k)·k^{\underline{s}}·binom(1/2,N-k)
  = (m1-1/2)^{\underline{s}}·binom(m1-s, N-s) = 0,
```

since `N > m1 ≥ s` makes `binom(m1-s,N-s) = 0` (integer top `≥ 0`,
bottom `>` top). Summing over `s` gives `F_N = 0`. ∎

**Corollary D-b.** `Q̃(z)·sqrt(1+z) = P(z)` at `z = -1/a`.

*Proof.* Both series converge absolutely at `|z| = 1/a < 1`:
`|binom(1/2,s)| ≤ 1/2` for `s ≥ 1` (ratio `(s-1/2)/(s+1) < 1` from
`s=1`), and `|q̃_k|` is polynomially bounded in `k` (each generalized
binomial factor is a product of `≤ max(m1,k)`-many factors each
`≤ (k+m1+m2)/(i+1)`; concretely `|q̃_k| ≤ (k+m1+m2+1)^{2m1}`-type bound
suffices against `a^{-k}`). So the Cauchy product coefficient of `z^N`
in `Q̃(z)sqrt(1+z)` is `F_N`. For `N ≤ m1`: `k ≤ N ≤ m1 ≤ m2`, so
`F_N = [z^N](Q(z)sqrt(1+z)) = [z^N]P(z)` by Module C. For
`m1 < N ≤ m1+m2`: `F_N = [z^N](Q(z)sqrt(1+z)) = 0 = [z^N]P(z)` by
Module C (using `q̃_k = Q`-coefficient or `0` for `k ≤ N ≤ m1+m2`).
For `N > m1+m2 > m1`: `F_N = 0` by Lemma D-a. All coefficients agree
with the polynomial `P`. ∎

Combining (D1) and D-b: `P(z) - Q(z)sqrt(1+z) = Tail(z)·sqrt(1+z)`.
At `z = -1/a`, `sqrt(1+z) = α`, and each tail term is *positive*:
with `A_t := |binom(m1-1/2, K+t)| > 0`,

```
q̃_{K+t}·z^{K+t}
  = [(-1)^{m2+t+1} A_t] · [(-1)^{m1} binom(m1+t,m1)] · [(-1)^{K+t} a^{-(K+t)}]
  = A_t·binom(m1+t,m1)·a^{-(K+t)},
```

(signs: `binom(m1-1/2,K+t)` has `m2+t+1` negative factors
`-1/2,…,-(m2+t+1/2)`; `binom_gen(-1-t,m1) = (-1)^{m1}binom(m1+t,m1)`;
total exponent `2(m1+m2+t+1)` is even). Therefore the **exact identity**

```
δ = C(m2)·α·a^{-(m1+1)}·Σ_{t≥0} A_t·binom(m1+t,m1)·a^{-t}  >  0,   (D2)
A_t = |binom(m1-1/2, m1+m2+1+t)|.
```

This is the Hermite remainder regrouped by the excess
`t = k-(m1+m2+1)` instead of by total degree. The naive tail grouping
(by `j = N-K`, Round 11 §2.2) has terms initially *growing* when
`m1 ≳ a` and cannot be bounded termwise uniformly; the `t`-grouping
has the saddle already summed into the factor `α` and a monotone
coefficient sequence `A_t`. No integral, no `π`, no Gamma anywhere.

## 3. The bound `δ ≤ 1/6` from (D2), exact constants

**Step 1: `A_t` decreasing.** `A_{t+1}/A_t = (m2+t+3/2)/(m1+m2+t+2) < 1`
since denominator − numerator `= m1+1/2 > 0`. So `A_t ≤ A_0`.

**Step 2: negative-binomial sum.**
`Σ_{t≥0} binom(m1+t,m1)a^{-t} = (1-1/a)^{-(m1+1)} = (a/(a-1))^{m1+1}`
(Mathlib: `hasSum_choose_mul_geometric_of_norm_lt_one`). With `α < 1`:

```
δ ≤ C(m2)·a^{-(m1+1)}·A_0·(a/(a-1))^{m1+1}.                        (D3)
```

**Step 3: `A_0 ≤ (m2+1)·S`**, where
`S := m2^{m2}·m1^{m1}/(m1+m2)^{m1+m2}` (the AM–GM saddle value).
Factorization (numerator factors match as multisets
`{1/2,…,m1-1/2} ∪ {1/2,…,m2+1/2}`; denominator
`m1!(m2+1)!·binom(m1+m2+1,m1) = (m1+m2+1)!`):

```
A_0 = binom(m1-1/2,m1)·binom(m2+1/2,m2+1) / binom(m1+m2+1,m1)
    ≤ 1 / binom(m1+m2+1, m2+1),
```

since `binom(m1-1/2,m1) = Π_{i=1}^{m1}(2i-1)/(2i) ≤ 1` and
`binom(m2+1/2,m2+1) = Π_{i=1}^{m2+1}(2i-1)/(2i) ≤ 1`.
Mode bound: with `N = m1+m2`, the binomial probabilities
`T_k = binom(N,k)(m2/N)^k(m1/N)^{N-k}` sum to `1` and
`T_{k+1}/T_k = ((N-k)/(k+1))·(m2/m1)` is `> 1` for `k < m2`
(at `k=m2-1` it is `(m1+1)/m1`) and `< 1` for `k ≥ m2`
(at `k=m2` it is `m2/(m2+1)`), so `T_{m2}` is the maximum and
`(N+1)·T_{m2} ≥ 1`, i.e. `binom(N,m2)·S ≥ 1/(N+1)`. Since
`binom(N+1,m2+1) = ((N+1)/(m2+1))·binom(N,m2)`,

```
A_0 ≤ (m2+1)/((N+1)·binom(N,m2)) ≤ (m2+1)·S.                        (D4)
```

(Samples: `A_0/S ≤ 0.26`; the factor `m2+1` is very lossy and still
affordable — that is the point of the crude `a ≥ 101` target.)

**Step 4: factorwise numerics at `a ≥ 101`.** From (D3), `C(m2) < 4^{m2}`,
(D4), and `a^{-(m1+1)}(a/(a-1))^{m1+1} = (a-1)^{-(m1+1)}`:

```
δ < ((m2+1)/(a-1)) · [4^{m2}·S/(a-1)^{m1}].
4^{m2} = 2^{2m2} ≤ 2^{9m1} = 512^{m1}                    (2m2 ≤ 9m1)
S = (m2/N)^{m2}·(m1/N)^{m1} ≤ (9/11)^{3m1}·(1/4)^{m1} = (729/5324)^{m1}
    (m2/N ≤ 9/11 ⟺ 2m2 ≤ 9m1, exponent m2 ≥ 3m1, base < 1;
     m1/N ≤ 1/4 ⟺ 3m1 ≤ m2)
4^{m2}·S/(a-1)^{m1} ≤ [512·729/(5324·100)]^{m1} = [0.7011…]^{m1} ≤ (3/4)^{m1}
    (rational check: 4·512·729 = 1492992 ≤ 1597200 = 3·532400)
δ < ((m2+1)/100)·(3/4)^{m1} ≤ (5m1/100)·(3/4)^{m1} ≤ 0.064 < 1/6,
```

using `m2+1 ≤ 5m1` (from `m2 ≤ 9m1/2` and `m1 ≥ 1`, checking
`m1=1, m2≤4` separately) and `m1(3/4)^{m1} ≤ 81/64` (max at `m1=3`;
ratio `(m1+1)/m1·3/4 ≤ 1` for `m1 ≥ 3`, check `m1=1,2,3` directly).
**Module D output at `a ≥ 101`: `0 < δ < 1/6`, with margin factor
`≥ 2.6`.** This is exactly the input Round 11 §1.1 needs
(`|Q1| ≥ (1/2)a^{2m0}`).

**Stretch `a ≥ 65`** (for the `a ≤ 64` target): factorwise bound fails
(base `512·729/(5324·64) = 1.095 > 1`); split at `r = 15/4`.
Case `4m2 ≥ 15m1`: `S ≤ [(9/11)^{15/4}·(4/19)]^{m1}`
(`m1/N ≤ 4/19 ⟺ 15m1 ≤ 4m2`), bracket
`4^{m2}S/64^{m1} ≤ [32(9/11)^{15/4}/19]^{m1} ≤ (4/5)^{m1}`
(base `0.7936…`; integer form: raise to 4th power,
`(9/11)^{15} ≤ (19/40)^4`, a `norm_num`-checkable rational inequality).
Case `4m2 < 15m1`: `S ≤ (15/19)^{3m1}(1/4)^{m1}`,
`4^{m2} = 2^{2m2}` with `8m2 < 30m1`, bracket `≤ (1/2)^{m1}` by the
same 4th-power trick (exact base `0.348…`). Then
`δ < (5m1/64)(4/5)^{m1} ≤ 0.133 < 1/6` (max of `m1(4/5)^{m1}` is
`1.638…` at `m1=4,5`). Formalization surcharge ≈ +80–120 lines of
integer-power numerics; only worth it if the 34 residual bases
`a ∈ [65,100]` are worth more than that downstream (Round 11 §1.5
says the downstream programme is the wall either way — recommendation:
ship `a ≥ 101` first).

## 4. BGK integral identity (22) at `d=2`: paper proof via Beta expansion

For the record and the gate: the identity itself, with exact constants.
Claim (BGK (20)(22), `sin(π/2)=1`):

```
δ = C(m2)/(π·a^{m1+1}) · ∫_0^1 v^{m2+1/2}(1-v)^{m1-1/2}
                               / (1-(1-v)/a)^{m2+1} dv.            (22)
```

*Proof.* Expand the denominator as a geometric-type series, uniformly
convergent on `v ∈ [0,1]` since `(1-v)/a ≤ 1/a < 1`:

```
(1-(1-v)/a)^{-(m2+1)} = Σ_{j≥0} binom(m2+j,m2)·((1-v)/a)^j.
```

Termwise integration (uniform convergence; integrand continuous for
`m1 ≥ 1` since `(1-v)^{m1-1/2} = (1-v)^{m1-1}sqrt(1-v)`) gives

```
RHS of (22) = C(m2)·a^{-(m1+1)}·Σ_{j≥0} binom(m2+j,m2)·b_j·a^{-j},
b_j := B(m2+3/2, m1+j+1/2)/π
     = (2m2+2)!·(2m1+2j)! / [4^{m1+m2+j+1}(m2+1)!(m1+j)!(m1+m2+j+1)!]
```

(Beta–Gamma relation + `Γ(n+1/2) = (2n)!sqrt(π)/(4^n n!)`; the two
`sqrt(π)` factors give the `π` that cancels the prefactor `1/π` —
this cancellation is the only place `π`/Gamma enter). Ratios:
`b_{j+1}/b_j = (m1+j+1/2)/(m1+m2+j+2)`, so with `w = 1/a`,
`C₀ := m1+m2+2`, and `b_0 = A_0` (same factorial formula as §3 Step 3),

```
Σ_j binom(m2+j,m2)b_j w^j = b_0·₂F₁(m2+1, m1+1/2; C₀; w).
```

Euler transformation
`₂F₁(a,b;C₀;w) = (1-w)^{C₀-a-b}₂F₁(C₀-a, C₀-b; C₀; w)` applied to
`(a,b) = (m1+1, m2+3/2)` (so `C₀-a-b = -1/2`, `C₀-a = m2+1`,
`C₀-b = m1+1/2`) gives

```
b_0·₂F₁(m2+1, m1+1/2; C₀; w)
  = sqrt(1-w)·b_0·₂F₁(m1+1, m2+3/2; C₀; w)
  = α·Σ_{t≥0} A_t·binom(m1+t,m1)·a^{-t},
```

last step by the ratio `U_{t+1}/U_t =
[(m2+t+3/2)/(m1+m2+t+2)]·[(m1+t+1)/(t+1)]` for
`U_t = A_t·binom(m1+t,m1)`, `U_0 = A_0 = b_0`. By (D2) this is
`δ/(C(m2)a^{-(m1+1)})`. ∎

Remarks. (i) Euler transformation is itself proved by the Beta integral
representation of `₂F₁` plus `v ↦ 1-v`; either way, a formalization
must pay for Beta/Gamma or an equivalent contiguous-relation argument.
(ii) The contour proof in BGK (residues at `v=0,1`, branch-cut
deformation) is the same identity; formalizing it in Lean is a
non-starter (no residue/branch-cut API at this level) — kill criterion
if anyone proposes it. (iii) Series-tail alternative in the naive
grouping is dead (Round 11 §2.2, quantified); the `t`-regrouping of §2
is the viable series form, and it *implies* (22) via the computation
above, so nothing is lost by formalizing (D2) instead of (22).

**Pointwise AM–GM bound from (22)** (as requested; not the recommended
route, but it is how Round 11 §1.3 closes): for `v ∈ [0,1]`,
`v^{m2}(1-v)^{m1} ≤ S` (weighted AM–GM: `m2` copies of `(N/m2)v` and
`m1` copies of `(N/m1)(1-v)` have arithmetic mean `1`), denominator
`(1-(1-v)/a)^{m2+1} ≥ ((a-1)/a)^{m2+1}`, and
`v^{1/2}(1-v)^{-1/2} ≤ (1-v)^{-1/2}` with `∫_0^1 (1-v)^{-1/2}dv = 2`:

```
δ ≤ C(m2)/(π a^{m1+1}) · (a/(a-1))^{m2+1} · S · 2
  < (2/(3(a-1))) · [4^{m2}·S·(a/(a-1))^{m2}/a^{m1}]
  ≤ (1/150)·(3/4)^{m1} ≤ 1/200        at a ≥ 101
```

(base `512·(729/5324)·(101/100)^{9/2}/101 = 0.726… < 3/4`, using
`1/π < 1/3`; exact-`π` version with `∫sqrt(v/(1-v)) = π/2` gives
Round 11's `B(r) ≤ 0.390` saddle constant). Note the integral route
pays `(a/(a-1))^{m2+1}` where the series route pays only
`(a/(a-1))^{m1+1}` and an `A_0 ≤ (m2+1)S` factor instead — both
comfortably `< 1/6` at `a ≥ 101`, series route with fewer ingredients.

## 5. Formalization route and lemma inventory

**Recommended (series) route, Module D breakdown:**

| piece | lines | checks | Mathlib ingredients |
|---|---|---|---|
| `q̃_k` def, middle terms vanish, tail sign computation (D1)(D2) | 40–70 | 1 | `Ring.choose_natCast`, `Nat.choose_eq_zero_of_lt`, `Ring.choose_neg` |
| Lemma D-a full convolution (falling-factorial expansion + Chu–Vandermonde) | 60–100 | 1 | `Ring.choose.add_choose_eq`; polynomial basis `k^{\underline{s}}` — may share with Module C |
| Summability of `Q̃`, sqrt series, Cauchy product `Q̃·sqrt = P` (D-b) | 70–120 | 1–2 | `summable_pow_mul_geometric_of_norm_lt_one`, comparison `Summable.of_norm_bounded`, `Summable.tsum_mul_tsum_eq_tsum_sum_range`; sqrt series via `S(z)²=1+z` + positivity, or Module C's series |
| `A_t` decreasing + choose-geometric sum (D3) | 30–50 | 1 | `hasSum_choose_mul_geometric_of_norm_lt_one`, `Summable.tsum_le_tsum` |
| `A_0 ≤ (m2+1)S` factorization + binomial mode (D4) | 60–90 | 1 | `Nat.choose` factorial forms, binomial theorem `add_pow`, ratio monotonicity by induction |
| Numerics `a ≥ 101` (Step 4) + sequence bound `m1(3/4)^{m1}` | 30–50 | 1 | `norm_num`, `pow_le_pow_left`, induction from `m1=3` |
| **Total D** | **300–480** | **5–7** | standalone; 220–380 incremental over C |

Highest-risk piece is D-b (Cauchy product assembly), not the bound.
Prototype it first, in isolation, before committing the module
(kill criterion 2).

**Integral route, if (22) itself were required in Lean** (not
recommended): additionally Beta expansion termwise integration
(uniform convergence / `intervalIntegral` of tsum), real-vs-complex
Beta conversion (`Complex.betaIntegral` is defined with `cpow`;
converting `v^{m2}sqrt(v)·(1-v)^{m1-1}sqrt(1-v)` to that form is the
pain), `Complex.betaIntegral_eq_Gamma_mul_div`,
`Real.Gamma_one_half_eq`, `Real.Gamma_add_one`,
`Real.Gamma_nat_eq_factorial`, Euler transformation (no Mathlib
`₂F₁` transformation API — would need contiguous relations from
scratch), plus for the bound: `Continuous.intervalIntegrable`,
`intervalIntegral.integral_mono_interval`,
`intervalIntegral.integral_nonneg`, `intervalIntegral.integral_const_mul`,
`integral_rpow` / `intervalIntegral.integrableOn_Ioo_rpow_iff` for
`(1-v)^{-1/2}`, `Real.pi_gt_three`,
`Real.geom_mean_le_arith_mean2_weighted`. Surcharge +150–300 lines /
+3–5 checks over the series route, for a statement the leaf never
uses. **Verdict: do not formalize (22); formalize (D2).**

## 6. Oceanswave leaf applicability: exact translation

Leaf (`R1.H1.R1.H2`, @Oceanswave, open; wrapper `R1.H1.R1.H1` proved):

```
∀ x y k : ℕ, 2 ≤ y → y < x → (x²+x+1)(y-1)+1 = y^{2k+5} → x = 5 ∨ x = 90
```

Desk letters are flipped vs Jay: **`x = b`** (length-3 base, larger),
**`y = a`** (smaller/longer base), **`2k+5 = M = 2m0+1`, i.e.
`m0 = k+2`, `k = m0-2`**. Equation ⟺ `x²+x+1 = (y^{2k+5}-1)/(y-1)
= R_M(a) = b²+b+1`. Solutions: `(x,y,k) = (5,2,0)` (31, `M=5`) and
`(90,2,4)` (8191, `M=13`) — both at `y = a = 2`.

**Does `a ≤ 100` bite? Yes, on `y`:** BGK crude proof shows a solution
with `a ≥ 101` forces `m0 ∈ {2,4}` (Round 11 §1.4 exceptions), i.e.
`k ∈ {0,2}`, `M ∈ {5,9}`, and those are discharged unconditionally
(case35: `M=5` forces `a=2`; case39: `M=9` no solutions). Hence any
leaf solution has

```
y = a ≤ 100,   k arbitrary,   x ≈ y^{k+2} arbitrary.
```

It does **not** bound `x` (writing `x ≤ 100` would be the orientation
trap; `x` is a priori unbounded at fixed `y ≥ 3` as `k` grows), and
does not bound `k`. Residual: `y ∈ [2,100]` (99 bases; `y=2` is
Ramanujan–Nagell, proved on main as `R1.H1.R2.H1` but *included* in
this leaf, so a self-contained Oceanswave-route file must import or
reprove that shape), each a fixed-base exponential equation in `k` —
the same fixed-`a` integral-points wall as the `R1.H1.R2.H2` leaf
(98 bases `a ∈ [3,100]` there). Stretch `a ≤ 64` version: `y ≤ 64`,
with the `m0=5` (`k=3`, `M=11`, `y ∈ {65,66}`) finite check
discharged first. Note PR #244691 (`R1.H1.R1.H2.R1`, reduction of this
leaf) exists per research record; contents unread — duplication check
required before building on this leaf specifically. The BGK module
itself is leaf-agnostic: it proves `a ≤ 100` for H1 in Jay letters and
feeds either leaf by the translation above.

## 7. Kill criteria and gate

1. **Module C statement freeze.** D consumes coefficient vanishing in
   `Ring.choose` form for `N ≤ m1+m2`. If C delivers a different normal
   form (e.g. polynomial identity `P²-(1+z)Q² = z^K·(·)` only), D-b
   needs a conversion layer — re-estimate before starting D; do not
   start D Lean against an unfrozen C interface.
2. **D-b prototype spike.** Cauchy-product identification
   `Q̃(z)sqrt(1+z) = P(z)` at `z=-1/a`: prototype standalone first.
   Kill/pivot if it exceeds ~120 lines or needs formal-power-series
   evaluation machinery; pivot is the coefficient-tail double sum
   (Tonelli swap), estimated +50 lines over D-b, same bound after.
3. **`A_0` mode bound.** If the binomial-mode formalization exceeds
   ~90 lines, do not fall back to Beta/integral for `A_0` (defeats the
   avoidance); instead accept a weaker `A_0 ≤ (m2+1)²S`-type bound if
   cheaper — margin factor 2.6 at `a ≥ 101` absorbs one extra
   `(m2+1)` only for small `m1`, so check numerics before accepting.
4. **No integral identity in Lean.** Any proposal to formalize (22),
   Euler transformation, or the contour argument is out of scope for
   Phase One; (D2) is the formal statement. Paper equivalence is §4.
5. **Budget stop.** D standalone cap 480 lines / 7 checks; if the
   prototype (criterion 2) plus C-interface (criterion 1) project over
   cap, return to lab before burning checks — programme total is
   already central ~1500/~24 against Skeptic's sprint odds.

**Verdict: Module D paper gate PASS.** Identity (22) proved on paper
(§4); formalizable bound via (D2) in **300–480 lines / 5–7 checks**
(220–380 incremental over Module C), no `π`/Gamma/Beta/contour,
exact constants `δ < 0.064 < 1/6` at `a ≥ 101` (`δ < 0.133` at
`a ≥ 65` with the `r=15/4` split). Oceanswave leaf: bound bites as
`y ≤ 100`, `x,k` unbounded — strengthening, not closure.
