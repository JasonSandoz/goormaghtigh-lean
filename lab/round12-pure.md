# Round 12 — Pure Mathematician: BGK d=2 Padé for H1, paper verification end-to-end

Notation (Jay): `R_M(a) = R_N(b)`, `a` smaller base / longer length `M`,
`b` larger base / shorter length `N`; solutions `(a,b,M,N) = (2,5,5,3)`,
`(2,90,13,3)`. H1: `N = 3`, `M = 2m0+1` odd `>= 5` (so `m0 >= 2`),
equation `R_M(a) = b^2+b+1`. Desk leaf `R1.H1.R2.H2` is flipped:
desk `x = b`, desk `y = a`, desk `n = M`; its hypotheses are
`3 <= a`, `a < b`, `5 <= M`, `M` odd, `a | b(b+1)`,
`b^2+b+1 = R_M(a)`. BGK's own letters `(x,y,m,n) = (a,b,M,N)` already
match Jay's — no translation needed for the paper, only for the desk.

Sources read: BGK TAMS 373 (2020) §§2–3, 5.1 in
`lab/BeGhKr-TAMS-2020.txt`; `round10-pure.md`; `round11-quantum.md`;
`round11-quantum-moduleD.md`; `bgk1.lean` (unverified, no Lean run by me);
desk leaf brief + `lab/tree/R1.H1.R2.lean`. All numerics below recomputed
independently (exact integer / 50–80 digit arithmetic). Nothing submitted.

## 0. Verdict

**BGK §5.1 is mathematically correct: `a <= 39` in H1, no gap found.**
The margin is thin exactly where Round 10 said (asymptotic bound
`35.77` vs threshold `40`; `delta` saddle factor `0.963` at the corner
`alpha = 9/2, a = 40`), and the two exceptions `(M,a) = (9, 40..108)`,
`(37,40)` are real and check out by discriminant. Formalizing §5.1
*as written* (Prop. 3.3 saddle `M(alpha,a)`, integral (22), `m0 <= 95`
table) is **not** recommended.

**The lab's crude redesign is also correct in conclusion** (`a <= 100`
comfortably, `a <= 64` with one extra numerics split), **but two of its
paper steps as written are wrong/incomplete and one is unnecessarily
hard.** All three are repairable; repairs below, conclusions survive
unchanged:

1. **FLAG (gap in Round-11 Quantum §1.2, repaired in §5 below).**
   The claimed termwise bound `|Q1| <= 2 binom(m1+m2,m1) C(m2,2) a^m2`
   is *not* proved by the triangle-inequality argument given: the
   triangle sum ratio `sum_k |f(k)| a^{-k} / binom(m1+m2,m1)` is
   unbounded in `m1` (at `a = 65`: ratio `1.43` at `m0 = 100`,
   `35.5` at `m0 = 1000`, `45349` at `m0 = 3000`). The actual `|Q1|`
   satisfies the bound in samples only through alternating-sign
   cancellation, which the argument does not capture. Repair: keep the
   factor `(1+1/a)^{m1}` the proof actually produces. Exponent cost
   `t log(1+1/a) <= 0.0044` nats/`m0` at `a = 65`; margins and
   exception lists at `a >= 65 / 101` are unchanged (§5, §7).
2. **FLAG (Round-11 Quantum §2.4 concern is unnecessary).** `Q1` odd
   does *not* need the full Chudnovsky valuation: termwise
   `v2(T_k) >= 1` for `k < m2` and `v2(T_{m2}) = 0` (§3.2). The last
   term is odd, every other term is even, for either parity of `a`.
   What *does* need all primes is integrality of the terms `T_k`
   themselves (§3.1) — that is the real Module B cost.
3. **Simplification (Module C mostly evaporates).** BGK's polynomial
   `P_{m1,m2}` and its coefficient-vanishing identification are not
   needed. Define `C0P1` directly from the convolution coefficients
   `F_N`, `N <= m1` (§4.1); it equals BGK's `C0P1` (verified exactly,
   `m0 < 15`, several `a`), is termwise integral, and is
   `a^{m0} * (even)` termwise. Only the full-convolution vanishing
   `F_N = 0` for `N > m1` (Module D Lemma D-a) is needed.

With these repairs the crude proof is a clean chain (§2–§7) whose only
genuinely hard Lean modules are: term integrality (all primes),
full-convolution vanishing + Cauchy product for the `delta` series,
and the `A_0` mode bound. No real logs, no `pi`, no Gamma/Beta, no
contour integral, no Prop. 3.3 saddle, no `m0 <= 95` table (finite
check is `m0 <= 11` plus a step-7 induction, §7).

**What BGK/crude buys:** an unconditional wall `a <= 39` (BGK) resp.
`a <= 64 / 100` (crude) in H1, i.e. finitely many residual bases
`a in [3,39]` resp. `[3,64] / [3,100]`, `M` still unbounded. It does
**not** close H1: BGK finishes the residual bases by Magma elliptic
integral points (§5.5.1), not Lean-feasible. Never claim closure.

## 1. Exact hypotheses — what is actually used

For the bound (either version), the *only* inputs are:

- `a >= 2`, `M = 2m0+1`, `m0 >= 2`, and the equation `R_M(a) = b^2+b+1`
  for some integer `b >= 0`;
- a threshold assumption `a >= 40` (BGK) resp. `a >= 101` / `a >= 65`
  (crude), contradicted except for named small `m0`.

Not used, despite appearing in the desk leaf / tree:

- **Parity/mod of `a`: none.** `M` odd makes `R_M(a)` odd for both
  parities of `a`; `b^2+b+1` is always odd. No congruence on `a`
  (mod 3, mod 6, …) enters anywhere. `Q1` odd holds for `a` even or
  odd (§3.2). `alpha = sqrt((a-1)/a)` needs only `a >= 2`; `a-1` a
  perfect square is fine (no irrationality is used: positivity of
  `Lambda, delta` comes from conjugate/series identities).
- **`a | b(b+1)`: automatic from the equation**
  (`b(b+1) = R_M(a)-1 = a * R_{M-1}(a)`) **and unused** by Padé.
  The determinant nonvanishing uses only `Q = 2b+1` odd.
- **`a < b`: automatic** for `M >= 4`, `a >= 2`
  (`R_M(a) > a^2+a+1`), and in the crude version not even needed:
  `Lambda` bounds come from the conjugate identity, not from
  comparing `a^{m0}` with `b`. (BGK's Prop. 2.1 constants do use
  `b > a >= 40`, via their (8): `a^{m0} < b < 1.013 a^{m0}`.)
- **`m0 > n0 = 1`**, i.e. `m0 >= 2`, is load-bearing in exactly one
  place: the determinant bracket is `2 mod 4` because
  `v2(C(m2,2)/C(m1,2)) >= m0 >= 2` (§3.3). At `m0 = 1` (`M = 3`) the
  argument collapses, as it must (`a = b` solutions exist).

Parameters: `m1 = ceil(2m0/7) >= 1`, `m2 = m0 + m1`, ratio
`r = m2/m1 in [3, 9/2]`, i.e. `3m1 <= m2` and `2m2 <= 9m1`.
(Proof: `2m0/7 <= m1` gives `m0 <= 7m1/2`, i.e. `2m2 = 2m0+2m1 <= 9m1`;
`m1 <= m0/2` for `m0 >= 2` — equality cases `m0 = 2,3` give `m1 = 1`,
for `m0 >= 4`, `ceil(2m0/7) <= 2m0/7 + 6/7 <= m0/2` — gives
`m2 = m0+m1 >= 3m1`.) Also `m1 <= (2m0+6)/7`, `m0 - m1 >= (5m0-6)/7`.

## 2. First linear form `Lambda` (Module A; `bgk1.lean` skeleton)

`alpha = sqrt((a-1)/a)`, `P = 2a^{m0}`, `Q = 2b+1`,
`Lambda = P - alpha Q`. Pell identity from the equation:
`(2a^{m0})^2 - (a-1)(2b+1)^2 = 3a+1` (expand
`(a-1)R_M(a) = a^{2m0+1}-1`, `(2b+1)^2 = 4R_M(a)-3`). Hence

```
P^2 - alpha^2 Q^2 = (3a+1)/a,
Lambda = (3a+1) / (a (P + alpha Q)),   0 < Lambda <= 2/a^{m0},
Q <= 3 a^{m0}    (from (a-1)Q^2 <= P^2 = 4a^{2m0}, a >= 2).
```

Sharp size `Lambda ~ 3/(4a^{m0})`; crude bound loses factor `8/3`,
absorbed everywhere below. This is BGK Prop. 2.1 at `d = 2, n0 = 1`
(`C(1,2) = 2`, `A_0 = 1`, `A_1 = 1/2`) with the constant `0.779/b`
replaced by the elementary conjugate bound — no series, no MVT, no
`a >= 40`. `bgk1.lean` `pell_identity` + `lambda_bounds` state exactly
this; paper-checked, Lean-unverified (per instructions I ran no check).

## 3. Padé approximant, integrality, determinant

### 3.0 Definitions

`C(k) := C(k,2) = 2^{k + v2(k!)}`, so `2^k <= C(k) < 4^k`
(`v2(k!) = k - popcount(k) < k`; in fact `C(k) = 2^{2k-popcount(k)}`).
BGK (18)(19) at `d = 2`, `z = -1/a`:

```
Q(z) = sum_{k=0}^{m2} binom(m1-1/2, k) binom(m1+m2-k, m1) z^k
Q1   = a^{m2} C(m2) Q(-1/a) = sum_k (-1)^k a^{m2-k} T_k,
T_k  = C(m2) binom(m1-1/2, k) binom(m1+m2-k, m1).
C0P1 = a^{m2} C(m2) P(-1/a)   (P as in §4.1; equals BGK's C0*P1)
delta = C0P1 - alpha Q1.
```

### 3.1 Integrality of `T_k` (the arithmetic heart)

Write `binom(m1-1/2,k) = P_k/(2^k k!)` with
`P_k = prod_{i<k} (2m1-1-2i)`, a product of `k` odd integers in AP
with difference `-2`. Claim: `T_k in Z` for all `0 <= k <= m2`.
Proof by prime valuations. For odd prime `p`:
`v_p(P_k) >= v_p(k!)`, because `v_p(k!) = sum_e floor(k/p^e)` and
among `k` terms of an AP with difference coprime to `p`, at least
`floor(k/p^e)` terms are `0 mod p^e`. The other factors of `T_k` are
integers (`C(m2)`, `binom(m1+m2-k,m1)`), so `v_p(T_k) >= 0`.
For `p = 2`: `P_k` odd, so

```
v2(T_k) = m2 - k + v2(m2!/k!) + v2(binom(m1+m2-k, m1)) >= m2 - k >= 0.
```

Hence `T_k in Z`. This is Chudnovsky's lemma at `d = 2`, made
elementary; the AP-counting step is the part with no Mathlib API
(`padicValNat` exists; "at least `floor(k/p^e)` hits in an AP" does
not). Verified exactly: `m0 < 30`, `a in {3,4,40,65,101}`, `Q1, P1`
integral and odd in all cases.

### 3.2 `Q1` odd, `C0P1 = a^{m0} * (even)` — termwise

From the `v2` formula: `k = m2` gives
`v2(T_{m2}) = v2(binom(m1,m1)) = 0`, `T_{m2}` odd; `k < m2` gives
`v2(T_k) >= m2-k >= 1`, `T_k` even. So in
`Q1 = sum_k (-1)^k a^{m2-k} T_k` every term with `k < m2` is even
(regardless of `a`'s parity) and the `k = m2` term is odd:
**`Q1` is odd.** (Samples: `(m1,m2) = (2,5)`, `T = (5376, 5760, 960,
-96, 18, -3)`.) Same argument with `m1, m2` swapped gives BGK's
`P1 = a^{m1}C(m1)P_{m1,m2}(-1/a)` odd, though §4.1 makes `P1`
unnecessary. For `C0P1` see §4.1: each term is divisible by
`a^{m0} * 2^{m0}`, in particular `C0P1 = a^{m0} t` with `t` even
(in fact `4 | t` since `m0 >= 2`). This matches `bgk1.lean`'s
hypothesis `hC0` exactly.

### 3.3 Determinant / nonvanishing / lower bound on `|Q1|`

```
Lambda Q1 - delta Q = P Q1 - C0P1 Q = a^{m0} (2 Q1 - t Q),
```

with `Q1, Q` odd and `t` even, so the bracket is `2 mod 4`, in
particular `|Lambda Q1 - delta Q| >= 2 a^{m0}`. This is BGK Lemma 3.1
+ (24) at `d = 2, n0 = 1`: their general `ord_p` computation
(`ord_p(C0P1Q/PQ1) = (m0-n0) ord_p(d) + ord_p(m2!/(m1!n0!)) > 0`)
collapses to the parity statement above because
`v2(C(m2)/C(m1)) = m0 + v2(m2!) - v2(m1!) >= m0 >= 2`. It is **not** a
determinant identity checkable by `ring`; the content is §3.1–3.2.
Given `|delta| <= 1/6` (§4), `Q <= 3a^{m0}`, `Lambda <= 2/a^{m0}`:

```
Lambda |Q1| >= 2a^{m0} - (1/6)(3a^{m0}) = (3/2) a^{m0},
|Q1| >= (1/2) a^{2m0}.        (LOW)
```

(`bgk1.lean` `q1_lower_bound` is exactly this implication;
paper-checked.) BGK's optimized constant is `2.477 a^{2m0}` (their
(44): `1.28 * 2 * (1 - 1.039*0.031) = 2.4776` ✓); we lose a factor
`~5`, i.e. `1.6` nats total, negligible against §5 margins.

## 4. The `delta` bound without integral/`pi`/Gamma

### 4.1 Regrouped remainder (Module D series form, verified)

Extend `Q`'s coefficients past degree `m2` by the generalized
binomial: `q~_k = binom(m1-1/2,k) binom_gen(m1+m2-k, m1)`, `k >= 0`.
Middle terms vanish (`m2 < k <= m1+m2`: integer top in `[0,m1)`), and
for `k > m1+m2`,
`binom_gen(m1+m2-k,m1) = (-1)^{m1} binom(k-m2-1, m1)`.
Define `F_N = sum_{k=0}^N q~_k binom(1/2, N-k)` (convolution with
`sqrt(1+z)` coefficients) and `P~(z) = sum_{N=0}^{m1} F_N z^N`,
`C0P1 := a^{m2} C(m2) P~(-1/a)`.

**Lemma (full convolution).** `F_N = 0` for all `N > m1`.
Proof (Module D Lemma D-a, rechecked): `phi(k) = binom_gen(m1+m2-k,m1)`
is a polynomial in `k` of degree `m1`; expand in falling factorials
`k^{underline s}`, `s <= m1` (explicitly
`phi(k) = (-1)^{m1} sum_s binom(k,s) binom(-m2-1, m1-s)` by
Vandermonde). Using
`k^{underline s} binom(m1-1/2,k) = (m1-1/2)^{underline s} binom(m1-1/2-s, k-s)`
and generalized Chu–Vandermonde, the `s`-part of `F_N` is
`(m1-1/2)^{underline s} binom(m1-s, N-s) = 0` for `N > m1 >= s`. ∎

Hence, both series converging absolutely at `z = -1/a`
(`|q~_k| <= (k+1)^{m1}`-type bound: `|binom(m1-1/2,k)| <= 1` for
`k >= m1` by §5, `|binom_gen| = binom(k-m2-1,m1) <= k^{m1}`;
`|binom(1/2,s)| <= 1/2` for `s >= 1`), Cauchy product gives
`Q~(z) sqrt(1+z) = P~(z)` at `z = -1/a`, where
`Q~(z) = sum_k q~_k z^k`. Since `Q(z) = Q~(z) - Tail(z)` with
`Tail(z) = sum_{t>=0} q~_{K+t} z^{K+t}`, `K = m1+m2+1`, and each tail
term at `z = -1/a` is positive (sign count: total exponent
`2(m1+m2+t+1)`, even — rechecked), we get the exact identity

```
delta = C(m2) alpha a^{-(m1+1)} sum_{t>=0} A_t binom(m1+t, m1) a^{-t} > 0,
A_t = |binom(m1-1/2, m1+m2+1+t)|.                              (D2)
```

Verified numerically against direct `C0P1 - alpha Q1` at
`(m1,m2,a) = (1,3,101), (2,5,65), (3,7,65), (7,17,65), (2,5,40)`
(agreement to all printed digits). This is BGK's integral (22)
regrouped; equivalence via Beta expansion + Euler transformation is
Module D §4, rechecked on paper, **not needed for the bound and not
to be formalized**. Note the naive tail grouping by total degree
fails uniformly in `m0` (first ratio `~0.83 m1`, Round-11 §2.2);
the `t`-grouping is essential.

`C0P1` integrality/divisibility, termwise: the `(N,k)` term of
`a^{m2}C(m2)P~(-1/a)`, `N <= m1`, `k <= N`, is
`(-1)^N a^{m2-N} T_k binom(1/2, N-k)`. With
`binom(1/2,t) = Q_t/(2^t t!)`, `Q_t = prod_{i<t}(1-2i)` odd AP
product: odd primes cancel by the §3.1 AP lemma applied to `P_k, Q_t`
separately; `v2 = m2 - N + v2(m2!/(k!(N-k)!)) >= m2 - N >= m0`
(`m2!/(k!(N-k)!)` is an integer since `N-k <= m2-k`). So each term
is an integer divisible by `a^{m2-N} 2^{m0}`, hence by `a^{m0} * 2^{m0}`.
No BGK `P_{m1,m2}` coefficient identification is needed anywhere.

### 4.2 Bound `delta < 1/6` at `a >= 101` (resp. `65`)

`A_{t+1}/A_t = (m2+t+3/2)/(m1+m2+t+2) < 1`, so `A_t <= A_0`.
Negative-binomial sum `sum_t binom(m1+t,m1) a^{-t} = (a/(a-1))^{m1+1}`
(Mathlib `hasSum_choose_mul_geometric_of_norm_lt_one`), `alpha < 1`:

```
delta <= C(m2) A_0 / (a-1)^{m1+1}.                             (D3)
A_0 = binom(m1-1/2,m1) binom(m2+1/2,m2+1) / binom(m1+m2+1, m1)
    <= 1 / binom(m1+m2+1, m2+1) <= (m2+1) S,
S = (m2/N)^{m2} (m1/N)^{m1},  N = m1+m2   (rational, no real powers)
```

(factorization: numerator multisets `{1/2,...,m1-1/2} u {1/2,...,m2+1/2}`,
denominator `(m1+m2+1)!`; each half-binomial factor is a product of
terms `(2i-1)/(2i) <= 1`; mode bound: binomial probabilities
`binom(N,k)(m2/N)^k(m1/N)^{N-k}` peak at `k = m2` — ratios
`(m1+1)/m1 > 1` at `k = m2-1`, `m2/(m2+1) < 1` at `k = m2` — so
`(N+1) binom(N,m2) S >= 1`, and
`binom(N+1,m2+1) = ((N+1)/(m2+1)) binom(N,m2)`.) Then with
`C(m2) < 4^{m2} = 2^{2m2} <= 512^{m1}` and
`S <= (9/11)^{3m1} (1/4)^{m1} = (729/5324)^{m1}`
(`m2/N <= 9/11`, exponent `m2 >= 3m1`; `m1/N <= 1/4`):

```
a >= 101: delta < ((m2+1)/100) [512*729/(5324*100)]^{m1}
                <= (5m1/100)(3/4)^{m1} <= 0.064 < 1/6.
```

(rational check `4*512*729 = 1492992 <= 1597200 = 3*532400`;
`m2+1 <= 5m1`; `m1(3/4)^{m1} <= 81/64`, max at `m1 = 3`.)
Margin factor `>= 2.6`. Exact `delta` is far smaller
(`<= 2.7e-4` for `m0 < 60`, `a = 101`); the bound's lossiness is the
point of the crude target.

`a >= 65` needs the `r = 15/4` split (factorwise base
`512*729/(5324*64) = 1.095 > 1`): case `4m2 >= 15m1` uses
`S <= (9/11)^{15m1/4} (4/19)^{m1}`, bracket base
`32(9/11)^{15/4}/19 = 0.794 <= 4/5` (integer form
`(9/11)^{15} <= (19/40)^4`, margin ~3%); case `4m2 < 15m1` uses
`S <= (15/19)^{3m1}(1/4)^{m1}`, `4^{m2} <= 2^{15m1/2}`, bracket base
`0.348`. Result `delta < (5m1/64)(4/5)^{m1} <= 0.128 < 1/6`.
Formalization surcharge: fourth-power integer inequalities to avoid
real exponents. At `a = 57` this style of bound fails
(factorwise base `1.25`; exact saddle base `0.717 < 1`, so `delta`
is still tiny — `<= 8.3e-4` for `m0 < 60` — but proving it needs a
sharper `A_0` estimate). **Do not target `a <= 56` without a new
`delta` idea**, even though §5 numerics alone would allow it.

## 5. Upper bound on `|Q1|` (repaired termwise bound)

Triangle inequality on `Q1 = sum_k (-1)^k a^{m2-k} T_k`, using
`binom(m1+m2-k,m1) <= binom(m1+m2,m1)`:

```
|Q1| <= C(m2) a^{m2} binom(m1+m2, m1) * S1,
S1 = sum_{k=0}^{m2} |binom(m1-1/2,k)| a^{-k}
   <= (1 + 1/a)^{m1} + 1/64 <= 2 (1 + 1/a)^{m1}.
```

Proof of `S1` bound: for `k <= m1`,
`|binom(m1-1/2,k)| <= binom(m1,k)` factorwise
(`(m1-1/2-i)/(i+1) <= (m1-i)/(i+1)`, all factors positive), so those
terms sum to `<= (1+1/a)^{m1}`. For `k > m1`,
`|binom(m1-1/2,k)| <= |binom(m1-1/2,m1)| = prod_{j=1}^{m1} (2j-1)/(2j) <= 1`
(ratio `(k-m1+1/2)/(k+1) < 1` for `k >= m1`), so the tail is
`<= sum_{k>m1} a^{-k} <= 1/(a^{m1}(a-1)) <= 1/64` at `a >= 65`.
This replaces BGK Prop. 3.3 (saddle `M(alpha,a)`, MVT, `e(alpha+1)`)
and Prop. 3.4 (which needs `a >= m1m2/(m1+m2)`, failing for
`m0 >~ 278` at `a = 65`) — the termwise bound works for all `m0`,
at the price of the `(1+1/a)^{m1}` factor flagged in §0.1.
Combining with (LOW):

```
a^{m0-m1} <= 4 binom(m1+m2, m1) C(m2) (1 + 1/a)^{m1}.          (KEY)
```

Asymptotic exponent gap per `m0` at `t = m1/m0 = 2/7`, using
`binom <= 2^{m1+m2}`, `C(m2) < 4^{m2}`:
`G(a) = (1-t) ln a - (3+4t) ln 2 - t ln(1+1/a)`:
`G(101) = +0.422`, `G(65) = +0.106`, `G(57) = +0.011`,
`G(56) = -0.001`, `G(40) = -0.244`. So crude numerics cap at
`a <= 56` asymptotically and fail at `a = 40` — exactly why BGK
needs Prop. 3.3's sharper saddle (entropy-strength binom bound)
to reach `39`. With the entropy bound `binom(n,k) <= (en/k)^k`,
`G(65)` would be `+0.454`; not needed at our targets, and real
`exp/log` in Lean is avoidable entirely via §7.

## 6. BGK §5.1 as written: where `a <= 39` comes from (verification)

For the record, BGK's chain with `a >= 40`, same `m1, m2, r <= 9/2`:

1. `delta < 0.031`: from integral (22) via (43),
   `|delta| < (sqrt(M(alpha,a))/(pi a)) [4^alpha/(a M(alpha,a))]^{m1}`,
   `M` the saddle value (29). Corner check `alpha = 9/2, a = 40`:
   `M = 13.29`, `4^alpha/(aM) = 0.963 < 1` (thin!), prefactor
   `sqrt(M)/(pi a) = 0.029 < 0.031` using `M < e(alpha+1) <= 14.95`
   (their (31)). ✓ but margin is 3–4% at the corner.
2. `|Q1| > 2.477 a^{2m0}` (44) ✓ (§3.3).
3. Large `m0 >= 96`: Prop. 3.3,
   `|Q1| < 6.81 * 14.95^{m1} (4a)^{m0+m1}` (constants:
   `(alpha+1)^2/alpha <= 6.72` at `alpha = 9/2`, times
   `sqrt(a/(a-1)) <= sqrt(40/39)` gives `6.81` ✓;
   `e(alpha+1) <= 5.5e = 14.95` ✓), hence
   `a < (2.75 * 14.95^{m1} 4^{m0+m1})^{1/(m0-m1)}` (45).
   Recomputed: bound `38.73` at `m0 = 96`, `38.01` at `100`,
   decreasing to asymptotic `exp((2 ln 14.95 + 9 ln 4)/5) = 35.77`.
   Note `m0 = 95` gives `40.06 > 40` — the split at `96` is exact,
   not slack. Margin vs `40`: 3.2% at `m0 = 96`, 11.8% asymptotic.
4. Small `m0 <= 95`: Prop. 3.4 (hypothesis
   `a > m1m2/(m1+m2)`, since `m1 <= 28 < 40 <= a` ✓) gives
   `a < (C(m2) binom(m1+m2,m1)/2.415)^{1/(m0-m1)}`
   (`2.415 = 2.477 * 39/40` ✓). Recomputed all `m0 = 2..95` with
   exact `C(k) = 2^{k+v2(k!)}`: bound `< 40` except exactly
   `m0 = 4` (bound `108.96`, paper `a <= 108`) and `m0 = 18`
   (bound `40.10`, paper `a <= 40`). ✓ Independent reproduction exact.
5. Exceptions: `m0 = 18` is `(M,a) = (37,40)`; `m0 = 4` is
   `M = 9`, `40 <= a <= 108`. Discriminant `4R_M(a)-3` is a
   nonsquare in all cases (recomputed). For us `M = 9` is already
   Runge `case39` (all `a`); `(37,40)` is one discriminant check.
6. `M = 5` (`m0 = 2`): BGK imports Karanicoloff to assume `m0 >= 3`
   in §2; for us Runge `case35` discharges `M = 5` (`a = 2` only).
   Do not stretch BGK's chain over `m0 = 2` silently.

Conclusion: `a <= 39` is literature-proved, unconditional, no
Baker/BHV/Magma in this step. The residual `a in [3,39]` (37 bases;
`a = 2` is Ramanujan–Nagell, on main) is finished in BGK §5.5.1 by
elliptic integral points — the wall remains downstream.

## 7. Crude numerics: finite check + step-7 induction (no logs)

(KEY) at threshold `A` (i.e. `a >= A`) is implied by the integer
inequality at `a = A`, since `a^{m0-m1}/(1+1/a)^{m1}` is increasing
in `a` (`m0 > m1`): contradiction follows from

```
A^{m0} > 4 binom(m1+m2, m1) C(m2) (A+1)^{m1}.                  (NUM)
```

Exact recomputation of (NUM) failure sets (`m0 < 400`; beyond that
§5 asymptotics + step-7 below):

```
A = 101: fails only m0 in {2, 4}        (M = 5, 9: Runge)
A = 65:  fails only m0 in {2, 4, 5}     (M = 5, 9, 11: Runge)
A = 57:  fails only m0 in {2, 4, 5, 8}  (M = 17, a in [57,60]: finite disc.)
```

Largest non-excluded `a` by `m0` (honest factor included):
`m0 = 2: 256, 3: 51, 4: 339, 5: 67, 6: 49, 8: 60, 11: 52, 12: 50,
15: 47, 18: 48`, decreasing thereafter. Note `M = 7, 13`
(`m0 = 3, 6`) need no Runge at `A = 65/101` — (NUM) already excludes
them; Runge is only consumed at `M = 5, 9` (and `11` for `A = 65`).

Lean-friendly proof of (NUM) for all large `m0` without real logs:
use the sufficient bound `C(m2) < 4^{m2}` and induction in steps of
`7` (`m0 -> m0+7` sends `m1 -> m1+2`, `m2 -> m2+9`). Step ratio:
LHS multiplies by `A^7`; RHS by
`[binom(m1+m2+9, m1+2)/binom(m1+m2, m1)] * 4^9 * (A+1)^2`, and the
binom ratio is `<= 367` uniformly (pair seven factors
`(m1+m2+i)/(m2+i) <= 4/3`, remaining two
`(m1+m2+8)(m1+m2+9)/((m1+1)(m1+2)) <= 49` for `m1 >= 2`;
true ratio `<= ~124`). At `A = 65`:
`367 * 262144 * 66^2 = 4.2e11 < 65^7 = 4.9e12` ✓ (factor 12 margin;
at `A = 101` margin is ~200x). **Warning:** do not induct with exact
`C(m2)`: `C(m2+9)/C(m2) = 2^{9+v2((m2+9)!/m2!)}` is unbounded
(`m2+9 = 2^17` gives `v2` contribution `17+`), so the exact-C step
ratio fails at powers of 2; the `4^{m2}` sufficient bound is what
makes the step uniform. Base cases: sufficient-inequality failures
are `m0 in {2,4,5}` at `A = 101`, `{2,4,5,8,11}` at `A = 65`
(recomputed, `m0 < 200`); so verify (NUM) with exact `C(m2)` for
`m0 <= 11`, `m0 notin {2,4,5}` (seven integer inequalities, largest
`65^11 ~ 2e20`, `decide`/`norm_num` territory), and the sufficient
version for base window `m0 = 12..18`, then step-7. This replaces
BGK's `m0 <= 95` table (94 inequalities with `40^77`-scale integers)
by 14 small ones. Real logs/exponents: **none** — every numerics
step is a Nat inequality or a rational-power comparison cleared by
raising to the 4th power (§4.2, `A = 65` case only).

Tradeoff summary: `A = 101` (`a <= 100`): delta bound one-line
factorwise, exceptions `M = 5, 9` only, residual 98 bases.
`A = 65` (`a <= 64`): delta needs `r`-split (+~80–120 lines),
exception adds `M = 11` (Runge, free), residual 62 bases.
`A = 57` (`a <= 56`): delta proof breaks (§4.2), exception adds
finite `(M,a) = (17, 57..60)` discriminant checks, residual 54 bases.
Recommendation unchanged from Round 11: **ship `a <= 100` first**;
`a <= 64` only if the 36 residual bases are worth more downstream
than the delta surcharge — downstream per-base finisher is the wall
either way, so they are not.

## 8. Hard steps in Lean, ranked

1. **Term integrality `T_k in Z` + `C0P1` terms** (§3.1, §4.1):
   AP valuation counting for all odd primes. No Mathlib API.
   Est. 180–300 lines. *This* is Module B's cost, not `Q1` odd.
2. **Cauchy product `Q~(z) sqrt(1+z) = P~(z)` at `z = -1/a`**
   (§4.1): summability of both series + `tsum_mul_tsum_eq_tsum_sum_range`
   assembly. Est. 70–120 lines; prototype first (Module D kill
   criterion 2). Fallback: coefficient-tail double sum (Tonelli),
   +~50 lines.
3. **Full convolution `F_N = 0`, `N > m1`** (§4.1): falling-factorial
   expansion of `phi` + generalized Chu–Vandermonde
   (`Ring.choose.add_choose_eq` — name/API to verify at
   implementation; do not trust this report for the exact name).
   Est. 60–100 lines.
4. **`A_0 <= (m2+1)S` mode bound** (§4.2): factorization of
   half-binomials + binomial-mode monotonicity. Est. 60–90 lines.
   Margin absorbs a weaker `(m2+1)^2 S` only for small `m1` — check
   numerics before accepting any weakening.
5. **`Q1` upper triangle bound** (§5): half-binomial factorwise
   bounds + geometric tail. Est. 100–180 lines. No `exp`: keep
   `(1+1/a)^{m1}` symbolic until (NUM).
6. **Numerics** (§7): finite `m0 <= 11` exact checks + base window +
   step-7 ratio bound (binom ratio `<= 367`). Est. 120–200 lines.
   Kernel `decide` on `65^11`-scale ints should be fine; if not,
   `norm_num` extensions / explicit `Nat` computation lemmas.
7. **Assembly + Runge interface**: exceptions `M in {5,9}` (resp.
   `{5,9,11}`) must be discharged in-file (sibling imports
   unavailable in submission files; `case35/case39` shapes reproved
   or the leaf stated with those `M` excluded). Est. 80–150 lines.

Not needed at all: real logs, `pi`, Gamma/Beta, contour integrals,
Prop. 3.3 saddle/MVT, `M(alpha,a)` calculus, Chudnovsky as a black
box, Karanicoloff, Magma. Total crude programme ~1150–1950 lines /
18–32 checks (Round-11 estimate stands; §0 repairs move lines between
modules, they do not delete modules — except Module C's P-polynomial
identification, ~50–100 lines saved against Round-11 Quantum §3).

`bgk1.lean` status: `pell_identity`, `lambda_bounds`,
`q1_lower_bound` are paper-correct and their hypotheses
(`Odd Q1`, `C0P1 = a^{m0} * even`, `|delta| <= 1/6`) are exactly what
§3–§4 supply. File remains Lean-unverified; coordinator to check
serially and grep log for `error`/`sorry` + `#print axioms` before
any reliance (Jay's standing double-check rule).

## 9. Chunkable lemma list (exact statements)

Definitions (standalone file, local `repunit` as in `bgk1.lean`):
`C2 k := 2 ^ (k + padicValNat 2 k.factorial)`;
`m1Of m0 := (2*m0 + 6) / 7` (Nat div = `ceil(2m0/7)`);
`T m1 m2 k : ℚ := C2 m2 * Ring.choose ((m1:ℚ) - 1/2) k * (m1+m2-k).choose m1`;
`Q1r a m1 m2 : ℚ := sum k in range (m2+1), (-1)^k * a^(m2-k) * T m1 m2 k`;
`F m1 m2 N : ℚ := sum k in range (N+1), q~ k * Ring.choose (1/2) (N-k)`
with `q~ k := Ring.choose ((m1:ℚ)-1/2) k * Ring.choose (m1+m2-k : ℚ) m1`;
`C0P1r a m1 m2 : ℚ := sum N in range (m1+1), (-1)^N * a^(m2-N) * C2 m2 * F m1 m2 N`.

```lean
-- L1 (Module A; bgk1.lean, unverified)
theorem pell_identity {a b m0 : ℕ} (ha : 2 ≤ a)
    (h : repunit a (2*m0+1) = repunit b 3) :
    (2*(a:ℤ)^m0)^2 - ((a:ℤ)-1)*(2*(b:ℤ)+1)^2 = 3*(a:ℤ)+1
theorem lambda_bounds {a b m0 : ℕ} (ha : 2 ≤ a)
    (h : repunit a (2*m0+1) = repunit b 3) :
    0 < 2*(a:ℝ)^m0 - Real.sqrt ((a-1:ℝ)/a) * (2*b+1)
    ∧ 2*(a:ℝ)^m0 - Real.sqrt ((a-1:ℝ)/a) * (2*b+1) ≤ 2/(a:ℝ)^m0
    ∧ (2*b+1 : ℝ) ≤ 3*(a:ℝ)^m0

-- L2 parameters
theorem m1_bounds {m0 : ℕ} (hm0 : 2 ≤ m0) :
    1 ≤ m1Of m0 ∧ 3 * m1Of m0 ≤ m0 + m1Of m0 ∧ 2 * (m0 + m1Of m0) ≤ 9 * m1Of m0
    ∧ m1Of m0 < m0

-- L3 C2 bounds
theorem C2_bounds (k : ℕ) : 2^k ≤ C2 k ∧ C2 k < 4^k

-- L4 term integrality + parity (hardest; §3.1–3.2)
theorem T_int {m1 m2 k : ℕ} (hk : k ≤ m2) : ∃ t : ℤ, T m1 m2 k = t
theorem T_parity {m1 m2 k : ℕ} (hk : k ≤ m2) :
    (k < m2 → ∃ t : ℤ, T m1 m2 k = 2*t) ∧ (k = m2 → ∃ t : ℤ, T m1 m2 k = 2*t+1)
theorem Q1_odd {a m1 m2 : ℕ} : ∃ q : ℤ, Q1r a m1 m2 = q ∧ Odd q

-- L5 C0P1 integrality/divisibility (§4.1)
theorem C0P1_form {a m0 : ℕ} (hm0 : 2 ≤ m0) :
    ∃ t : ℤ, C0P1r a (m1Of m0) (m0 + m1Of m0) = (a:ℚ)^m0 * t ∧ Even t

-- L6 full convolution (§4.1)
theorem F_eq_zero {m1 m2 N : ℕ} (hN : m1 < N) :
    F m1 m2 N = 0   -- holds for all m1 m2; only N > m1 matters

-- L7 delta series identity + bound (§4.1–4.2), A = 101 version
theorem delta_series {a m0 : ℕ} (ha : 2 ≤ a) (hm0 : 2 ≤ m0) :
    (C0P1r a (m1Of m0) (m0+m1Of m0) : ℝ)
      - Real.sqrt ((a-1:ℝ)/a) * (Q1r a (m1Of m0) (m0+m1Of m0) : ℝ)
    = C2 (m0+m1Of m0) * Real.sqrt ((a-1:ℝ)/a) * (a:ℝ)^(-(m1Of m0+1 : ℤ))
      * ∑' t : ℕ, |Ring.choose ((m1Of m0:ℚ)-1/2) (m1Of m0+(m0+m1Of m0)+1+t)|
          * (m1Of m0+t).choose (m1Of m0) * (a:ℝ)^(-(t:ℤ))
theorem delta_lt {a m0 : ℕ} (ha : 101 ≤ a) (hm0 : 2 ≤ m0) :
    |(C0P1r a (m1Of m0) (m0+m1Of m0) : ℝ)
      - Real.sqrt ((a-1:ℝ)/a) * (Q1r a (m1Of m0) (m0+m1Of m0) : ℝ)| ≤ 1/6
-- A = 65 version: same with 65 ≤ a, proof via r-split (§4.2)

-- L8 Q1 upper (§5)
theorem Q1_upper {a m1 m2 : ℕ} (ha : 65 ≤ a) (h1 : 3*m1 ≤ m2) (h2 : 2*m2 ≤ 9*m1) :
    |(Q1r a m1 m2 : ℝ)| ≤ 2 * (m1+m2).choose m1 * C2 m2 * (a:ℝ)^m2 * (1 + 1/a)^m1

-- L9 determinant lower bound (bgk1.lean q1_lower_bound, unverified)
theorem q1_lower_bound {a b m0 : ℕ} (ha : 2 ≤ a) (hm0 : 1 ≤ m0)
    (h : repunit a (2*m0+1) = repunit b 3) (Q1 C0P1 : ℤ) (hQ1odd : Odd Q1)
    (hC0 : ∃ t : ℤ, C0P1 = (a:ℤ)^m0 * t ∧ Even t)
    (hdelta : |C0P1 - Real.sqrt ((a-1:ℝ)/a) * Q1| ≤ 1/6) :
    (1/2 : ℝ) * (a:ℝ)^(2*m0) ≤ |Q1|

-- L10 numerics (§7), A = 101 version
theorem numerics_101 {m0 : ℕ} (hm0 : 2 ≤ m0) (h : m0 ≠ 2 ∧ m0 ≠ 4) :
    101^m0 > 4 * (m1Of m0 + (m0+m1Of m0)).choose (m1Of m0)
             * C2 (m0+m1Of m0) * 102^(m1Of m0)
-- A = 65 version: 65^m0 > 4 * binom * C2 * 66^(m1Of m0), h : m0 ∉ {2,4,5}
theorem numerics_mono {a A m0 : ℕ} (hA : A ≤ a) -- (NUM) at A ⇒ (KEY) fails at a
    (hnum : A^m0 > 4 * (m1Of m0+(m0+m1Of m0)).choose (m1Of m0)
                  * C2 (m0+m1Of m0) * (A+1)^(m1Of m0)) :
    (a:ℝ)^(m0 - m1Of m0) > 4 * (m1Of m0+(m0+m1Of m0)).choose (m1Of m0)
                  * C2 (m0+m1Of m0) * (1 + 1/a)^(m1Of m0)

-- L11 assembly (A = 101; Runge exceptions as hypotheses, discharged in-file)
theorem bgk_crude_101 {a b m0 : ℕ} (ha : 2 ≤ a) (hm0 : 2 ≤ m0)
    (h : repunit a (2*m0+1) = repunit b 3) :
    a ≤ 100 ∨ m0 = 2 ∨ m0 = 4
theorem bgk_crude_65 {a b m0 : ℕ} (ha : 2 ≤ a) (hm0 : 2 ≤ m0)
    (h : repunit a (2*m0+1) = repunit b 3) :
    a ≤ 64 ∨ m0 = 2 ∨ m0 = 4 ∨ m0 = 5

-- L12 residual leaf after Runge M = 5, 9 (resp. 5, 9, 11): NOT closed.
-- ∀ a b M, 3 ≤ a → a ≤ 100 → 5 ≤ M → Odd M → repunit a M ≠ repunit b 3
--   modulo the two known solutions at a = 2 (excluded here by 3 ≤ a).
```

Desk translation of L11/L12 for leaf `R1.H1.R2.H2`
(desk `x = b`, `y = a`, `n = M = 2m0+1`): any leaf solution has
`y <= 100` (resp. `64`), `x, n` unbounded; the bound bites on desk
`y`, never on desk `x`. Residual is 98 (resp. 62) fixed-base
exponential equations — same shape as BGK's 37, larger count,
identical downstream wall (elliptic integral points / Baker).

## 10. Flags for Jay

- **No mathematical gap in BGK §5.1.** `a <= 39` stands as literature.
  Thin margins are real but verified: `delta` corner factor `0.963`,
  large-`m0` bound `38.73` at `m0 = 96` vs threshold `40`,
  small-`m0` exceptions exactly `(9, 40..108)` and `(37,40)`.
- **One gap in the lab's crude write-up, repaired:** the
  `|Q1| <= 2 binom C a^m2` termwise claim (§0.1). With the honest
  `(1+1/a)^{m1}` factor every conclusion (`a <= 100 / 64`, exception
  lists, margins `+0.42 / +0.11` nats per `m0`) survives. Do not
  formalize the un-repaired statement; its triangle-sum proof is
  false for large `m1` even though the inequality itself held in
  samples by cancellation.
- **Two simplifications to bank:** `Q1` odd is termwise `v2` (§3.2),
  not a Chudnovsky black box; BGK's `P` polynomial identification is
  unnecessary via the convolution definition of `C0P1` (§4.1).
  Integrality of `T_k` for odd primes (AP valuation counting) remains
  a genuine hard module — budget it, do not assume it.
- **Do not chase `a <= 39` constants or `a <= 56`:** the former needs
  Prop. 3.3 saddle + integral (22) + `m0 <= 95` table; the latter
  breaks the elementary `delta` bound. `a <= 100` first, `a <= 64`
  stretch, residual bases are the wall either way.
- Nothing here closes H1 or the desk leaf. BGK/crude is a wall
  (`a` bounded), Le-split is a conditional closure, residual
  fixed bases need integral-points/Baker input. Keep all three
  labelled as such.
