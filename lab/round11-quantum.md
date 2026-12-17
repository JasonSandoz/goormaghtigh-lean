# Round 11 — Quantum Specialist (Padé/analytic): BGK d=2 paper gate

Notation (Jay): `R_M(a) = R_N(b)`, `a` smaller/longer, `b` larger/shorter.
H1 case: `N=3`, `M=2m0+1`, `m0>=2`, `R_M(a)=b^2+b+1`.
H3 gcd=2 case: `M-1=2m0`, `N-1=2n0`, `gcd(m0,n0)=1`, `m0>n0>=2`.
Sources: BGK TAMS 373 (2020) 5707-5745, text at `lab/BeGhKr-TAMS-2020.txt`
(§2 pp.5710-12, §3 pp.5712-16, §5.1 pp.5719-20); research record Round 10;
`jay-gemini-notes-digest.md`; `jay-gemini-chat-understanding.md`.
No Lean checks run. Nothing submitted. Lightweight exact/float python only.

## 0. Verdicts up front

1. **Crude-constant redesign: PASS on paper for `a<=100`, PASS with thinner
   margin for `a<=64`.** Keeping BGK's `m1=ceil(2m0/7)`, `m2=m0+m1`, but
   replacing every optimized constant (0.031, 2.477, 14.95^m1, the `m0=96`
   split, Prop. 3.3's saddle `M(alpha,a)`) by crude bounds, the exponent
   margin per `m0` is `0.43` nats at `a>=101` and `0.11` nats at `a>=65`
   (vs `~0.08` at BGK's `a>=40`, and that only with Prop. 3.3). Prop. 3.3
   is genuinely dodgeable by a termwise `Q1` bound. **What is not dodged:
   the delta integral identity (BGK eq. (22))** — every elementary
   substitute (separate `C(m2)<4^m2` + integral `<1`; series tail;
   norm/conjugate) fails by an exponential factor, quantified in §2.3.
   Residual cost: 98 bases (`a=3..100`) or 62 (`a=3..64`) vs 37 (`a=3..39`)
   in the leaf — same leaf shape, downstream per-base cost +165% / +68%.
2. **Tail formula: exact integral + exact series below (§2). `Q1` odd:
   verified on all samples, including `a=40,65,101` (§2.4).** Also `P1` odd.
   Correction to Round-10 Outside: `C(k,2)=2^(k+v2(k!))`, **not**
   `2^popcount(k)` (sign inverted; Architect had it right). This matters:
   `C(k,2)` is near `4^k`, not `<=2k`, and is the intrinsic `4^N` floor
   in §4.
3. **Cost divergence resolved: Architect is right, Outside undercounts.**
   Itemized crude-design total **1150-1950 lines / 18-32 checks, central
   ~1500 / ~24** (§3). Outside's 600-1000 / 6-10 treats the integral
   identity, integrality, and `Q1`-odd as free analytic lemmas and
   under-budgets check failures against lab calibration
   (runge2 coefficient chunk 1025 lines; fencepost 379 lines / 6 checks).
   Crude constants save numerics pain in two modules, not modules.
4. **Strategist H3 gcd=2 mechanism: mechanism CORRECT, constants mostly
   correct with sharp caveats (§4).** Divisibility raising the nonzero
   lower bound: correct and proved in isolation below. `a>=~6.8^N`
   exclusion: correct as a bound for `N>=11` by crude BGK props, and for
   `N=5,7,9` only via BGK's refined table — the crude factor at `n0=2`
   is 11.37, not 6.8, so a uniform crude derivation of 6.8 is **false**.
   `4^N` floor: correct and intrinsic to this Padé normalization
   (balance argument §4.3). `Q=8b^2+4b+3`, constant 8: exact and tight.
   Flat `16b^2+8b+6`, constant 16: exact as `2Q`, but the doubling buys
   nothing — `Lambda` doubles too; as a determinant lower bound
   `16a^m0` with the un-doubled approximant it is **refuted mod 16**.

## 1. Crude-constant redesign

### 1.1 The two linear forms at d=2, n0=1 (exact)

`alpha = sqrt((a-1)/a)`, `P = 2a^m0`, `Q = 2b+1`, `Lambda = P - alpha Q`.
Conjugate product, from `4a^M-(a-1)(2b+1)^2 = 3a+1`:

```
P^2 - alpha^2 Q^2 = (3a+1)/a,
Lambda = (3a+1) / (a(P + alpha Q))  <=  (3a+1)/(2a^(m0+1))  <=  2/a^m0.
```

(Sharp size `Lambda ~ 3/(4a^m0)`; crude bound loses only a factor 8/3.)
Also `Q^2 = 4R_M(a)-3 < 4a^(2m0+1)/(a-1)`, so `Q <= 3a^m0` for `a>=2`
(crude; sharp `Q ~ 2a^m0`).

Padé form: `m1 = ceil(2m0/7)`, `m2 = m0+m1`, `alpha_pade = m2/m1 in [3, 9/2]`
(call it `r` below to avoid clash with `alpha` above; BGK's `alpha`).
Polynomials (BGK (18)(19) at `d=2`, verified symbolically: coefficients of
`P(z)-Q(z)sqrt(1+z)` vanish through degree `m1+m2`):

```
P_{m1,m2}(z) = sum_{k=0}^{m1} binom(m2+1/2, k) binom(m1+m2-k, m2) z^k
Q_{m1,m2}(z) = sum_{k=0}^{m2} binom(m1-1/2, k) binom(m1+m2-k, m1) z^k
C(k,2) = 2^(k+v2(k!)),   2^k <= C(k,2) < 4^k
Q1   = a^m2 C(m2,2) Q_{m1,m2}(-1/a)
C0P1 = a^m2 C(m2,2) P_{m1,m2}(-1/a),   C0 = a^m0 C(m2,2)/C(m1,2)
delta = C0P1 - alpha Q1
```

Determinant: `Lambda Q1 - delta Q = P Q1 - C0 P1 Q`, divisible by `a^m0`
(both `P` and `C0` are), and

```
(P Q1 - C0 P1 Q)/a^m0 = 2 Q1 - (C(m2,2)/C(m1,2)) P1 Q.
```

`v2(C(m2,2)/C(m1,2)) = m0 + v2(m2!) - v2(m1!) >= m0 >= 2`, `Q` odd, and
`Q1` odd (§2.4) give the bracket `= 2 mod 4`, hence
`|Lambda Q1 - delta Q| >= 2a^m0`. This is BGK Lemma 3.1 + (24) at
`d=2,n0=1`, with the general `ord_p` computation replaced by one parity
fact. **Gate item: `Q1` odd is load-bearing; samples in §2.4.**

Lower bound on `|Q1|` (crude Prop. 3.2): if `|delta| <= 1/6`,

```
|Q1| >= (2a^m0 - |delta| Q)/Lambda >= (2 - 1/2) a^m0 / (2/a^m0)
     = (3/4) a^(2m0)   >=   (1/2) a^(2m0)   (use this; slack kept).
```

BGK's optimized version is `2.477 a^(2m0)`; we lose a factor ~5, i.e.
`log 5 = 1.6` nats total, negligible against margins below once
`m0 >= ~15-40`, and absorbed by exact small-`m0` bounds (§1.4).

### 1.2 Upper bound on |Q1| without Prop. 3.3 (termwise)

Claim shape (BGK Prop. 3.4 form, constant worsened):
`|Q1| <= 2 binom(m1+m2, m1) C(m2,2) a^m2`.
Numeric check: `|Q1| / (binom(m1+m2,m1) C(m2,2) a^m2) < 1` in all samples
`a in {65,101}`, `m0 <= 60` (max 0.994 at `m0=2`), and at
`(a,m0) = (65,300), (101,300), (65,1000)` the log2 difference is
`-1.6, -1.0, -5.2` — the bound holds well past Prop. 3.4's hypothesis
`a >= m1 m2/(m1+m2)` (which fails for `m0 >~ 278` at `a=65`; that is
exactly where BGK switches to Prop. 3.3). Termwise proof route:
term `k` over term `0` is

```
T_k/T_0 = |binom(m1-1/2,k)| * [binom(m1+m2-k,m1)/binom(m1+m2,m1)] * a^(-k)
        <= |binom(m1-1/2,k)| a^(-k)          (binom ratio <= 1)
        <= (m1^k/k!) a^(-k)                  (k <= m1: numerator factors <= m1)
        <= 2^m1 a^(-k) <= (2/a)^m1           (k > m1: |binom(m1-1/2,k)|
                                              <= |binom(m1-1/2,m1)| <= 2^m1,
                                              to be verified in formalization)
```

so `|Q1| <= T_0 * (sum_k (m1/a)^k/k! + m2 (2/a)^m1)
<= T_0 * (e^(m1/a) + small)`. The factor `e^(m1/a)` costs exponent
`t/a <= 0.0044` nats per `m0` at `a=65` — negligible. This kills
Prop. 3.3's `r(alpha,u)`, `M(alpha,a)`, `e^(alpha+1)` entirely.
(Architect's component D already hoped for this; the termwise bound
above is the concrete mechanism, and it works for all `m0`, no split.)

Then with `binom(m1+m2,m1) <= 2^(m1+m2)` (crudest) and `C(m2,2) < 4^m2`,
contradiction `upper < lower` needs, per `m0` with `t = m1/m0 ~ 2/7`:

```
exponent gap  G(a) = (1-t) log a - (3+4t) log 2   > 0.
a=40:  G = -0.237   FAILS (this is why BGK needs Prop. 3.3 at a>=40)
a=65:  G = +0.110   margin 11.6% in base per m0
a=101: G = +0.425   margin 53% in base per m0
```

With the entropy binom bound `binom(n,k) <= (en/k)^k` instead:
`G(65) = +0.454`, `G(101) = +0.769`, and even `t=1/3` works at `a=65`
(`G=+0.101` entropy, `-0.221` crude-`2^n` — so at `a<=64` keep
`t=2/7` or pay for the entropy bound). Recommendation: **`a<=100`
target, `t=2/7`, crudest binom bound; margin is fat everywhere.**
`a<=64` is a stretch goal with the same modules and thinner numerics.

### 1.3 Delta bound with crude constants (saddle by AM-GM, no M(alpha,a))

From the exact integral (§2.1), `g(v) = av/(a-1+v) <= (a/(a-1)) v`, so

```
|delta| <= C(m2,2)/(pi a^(m1+1)) * (a/(a-1))^(m2+1)
           * int_0^1 v^(m2+1/2) (1-v)^(m1-1/2) dv
        <= [1/(2a)] (a/(a-1)) * B(alpha_pade)^(m1),
B(r) = 4^r (a/(a-1))^r * sup_v v^r (1-v) / a
     = 4^r (a/(a-1))^r r^r/(r+1)^(r+1) / a,  r in [3, 9/2]
     (the (a/(a-1))^r absorbs the (a/(a-1))^m2 factor; B increasing in r)
a=65:  B <= 0.622,  |delta| <= 0.008 * 0.622^(m1-1)  << 1/6
a=101: B <= 0.390,  |delta| <= 0.005 * 0.390^(m1-1)  << 1/6
```

Compare BGK: `|delta| < 0.031` via `M(alpha,a)` calculus. The crude
bound is better and elementary — **given the integral identity**.
The exact saddle value (numeric maximization) is base `0.588` at
`a=65`, `0.377` at `a=101`, `0.963` at `a=40` (`t=2/7`): BGK's
optimization is genuinely tight at `a=40` and genuinely unnecessary
at `a>=65`. That is the whole crude-redesign trade in one line.

### 1.4 Small-m0 exceptions (exact bound, not asymptotic)

Asymptotic margins do not close small `m0` (ceil rounding + constants).
Using the exact form `a^(m0-m1) < 4 binom(m1+m2,m1) C(m2,2)`
(from `upper < lower` with the constants of §1.1-1.2), the largest
`a` not excluded, by `m0` (`t=2/7` choice):

```
m0:    2     3     4     5     6     7     8    11    15    18   >=19
a_max: 256   50.6  338.7 66.6  49.3  27.0  59.8  52.1  47.5  48.4  <=43.5
```

So at `a>=101`: exceptions only `m0=2` (`M=5`, our case35) and `m0=4`
(`M=9`, our case39) — both already proved unconditionally in scratch.
At `a>=65`: additionally `m0=5` (`M=11`) with `a in {65,66}` only —
a two-base finite discriminant check, or leaf it. BGK's exceptions
(`M=9, a<=108`; `M=37, a=40`) are strictly worse; crude target
**removes** the `(40,37)` check. Note the exceptions are finite
`(a,M)` checks only because the exact bound caps `a` per `m0`;
the asymptotic inequality alone would leave `m0<=~38` (crude binom,
`a=65`) with `a` unbounded — the exact binom/`C` values in the
finite table are load-bearing, formalize as a monotone/ratio
argument or a bounded `decide` over `m0` with integer arithmetic,
not real powers (Architect's warning stands).

### 1.5 Residual bases cost

Leaf shape identical for any bound `B`: one `forall`-leaf
`a in [3,B]`. Counts: `B=39`: 37 bases; `B=64`: 62 (+25, +68%);
`B=100`: 98 (+61, +165%). Downstream per-base finisher is not uniform
(Round-10 Quantum: class numbers up to 64 already in `3..39`, `h=1`
only at `a in {5,8,33,37}`; BGK's own finisher is Magma integral
points). So the crude trade is: **save ~15-25% of Padé-module
numerics pain, pay +68-165% on a downstream programme that is
currently the wall anyway.** Verdict: take `a<=100` if the Padé
module is built at all (its value is the leaf-strengthening +
H3-slice reuse, not the exact bound); do not chase `a<=39` constants;
do not pretend the residual bases got easier.

## 2. Tail formula for delta at d=2, n0=1; Q1-odd samples

### 2.1 Exact integral (BGK (20)(22) at d=2)

```
delta = C(m2,2)/(pi a^(m1+1)) *
        int_0^1 v^(m2+1/2) (1-v)^(m1-1/2) / (1-(1-v)/a)^(m2+1) dv  >  0.
```

(`sin(pi/2)=1`.) Verified numerically against direct high-precision
evaluation of `C0P1 - alpha Q1`: `(m1,m2,a)=(2,5,40)`: `1.2604e-5`
both ways; `(3,7,65)`: `4.4241e-8`; `(7,17,65)`: `8.4059e-13`;
`(10,30,65)`: `1.4726e-14` (needs >120-digit arithmetic — float64
cancellation gives garbage, a formalization-testing warning).
Sign: `delta > 0` in all samples, consistent with the integral.

### 2.2 Exact series tail

```
P(z) - Q(z) sqrt(1+z) = sum_{j>=m1+m2+1} r_j z^j,
r_j = -sum_{k=0}^{m2} binom(m1-1/2,k) binom(m1+m2-k,m1) binom(1/2, j-k)
      (j > m1+m2; coefficients vanish for m1 < j <= m1+m2 — Chu-Vandermonde)
delta = a^m2 C(m2,2) sum_{j>=m1+m2+1} r_j (-1/a)^j
      = K/a^(m1+1) * (1 + O(ratio/a)),   K = C(m2,2) r_{m1+m2+1}.
```

Samples: `(m1,m2)=(2,5)`: `r_8 = 99/32768`, `K=99/128`;
`(3,7)`: `r_11=-195/524288`, `K=-195/256`; `(1,3)`: `K=-7/16`;
`(4,10)`: `K=-2261/256`. `|K|^(1/m0) -> ~2.6` at `t=2/7`
(`m1=20,m0=70`: `K=1.32e29`). **Series tail is not a viable delta
bound uniformly in `m0`:** first ratio `|r_{j+1}/r_j| ~ 0.83 m1`
(`m1=20`: 16.7), so for `m1 >~ a` tail terms initially grow and the
leading-term bound underestimates `delta` by an exponential factor;
bounding the peak term is the saddle analysis again. Architect's
route C1 has this hidden regime; C2 (integral) is the honest route,
with the pointwise bound of §1.3 replacing BGK's `M(alpha,a)`.

### 2.3 Why the cheap delta bounds fail (quantified)

- Separate crude: `C(m2,2)<4^m2`, integral `<1` (BGK Thm-1 style):
  `|delta| <~ 4^(1+t)m0 / a^(t m0)`, exponent per `m0` at `t=2/7`:
  `+0.589` (`a=65`), `+0.464` (`a=101`) — grows, useless. The saddle
  saving needed is `exp(-0.74 m0)` at `a=65`; §1.3's AM-GM sup bound
  captures it because `g(v) ~ v`, i.e. the integrand peak is at
  `v* ~ 0.82`, not `v=1`.
- Norm/conjugate: `delta (C0P1 + alpha Q1) = a^(2m2) C(m2,2)^2 N(-1/a)`
  with `N(z)=P(z)^2-(1+z)Q(z)^2 = z^(m1+m2+1) * (deg m0 poly)`,
  coefficients alternating, lead `|coeff| ~ 0.1`. Numerator bound
  `~0.2 a^(m0-1) 16^m2` needs denominator `C0P1+alpha Q1` lower bound
  of size `~3400^m0` (actual, `a=65`) — but the only independent
  lower bounds are `Q1>=1` (odd) or tail-last-term `|C(m2,2) f(m2)|`
  (base `~2.8` per `m0`). Circular: the good `Q1` lower bound is
  what delta-smallness is for. Dead end, do not budget.
- Binomial-series truncation for `alpha` directly: clearing
  denominators costs `~4^T T!`, error `~T! (4/a)^T`, grows. Dead.

### 2.4 Q1 odd (and P1 odd): samples

Exact integer arithmetic, `Q1 = a^m2 C(m2,2) Q_{m1,m2}(-1/a)`:

```
(m1,m2)   a=40        a=65             a=101            odd?
(0,2)     12963       34063            82015            yes (P1=1)
(1,3)     4057439     17474339         65694035         yes
(2,5)     535818394323  6135166846773  55903902453693   yes
(3,7)     38525673369214395  1172584478521583395  ...  yes
(4,10)    ...8077     ...68035577      ...              yes
(7,17),(10,30),(14,44)  a in {3,4,40,65,101}             yes, P1 odd too
```

Also `a=3,4` samples odd. Mechanism (to formalize): `Q1` mod 2 via the
explicit integer sum — term `k=m2` is `C(m2,2) binom(m1-1/2,m2) (-1)^m2`,
an odd integer (samples: `(m1,m2)=(2,8)`: 99; `(4,16)`: 52003;
`(10,40)`: 6444233956237), other terms carry a factor `a` — **but
that only gives `Q1 = odd mod a`, not mod 2 when `a` is odd.**
BGK Lemma 3.1 asserts `ord_2(Q1)=0` in general; the formalization
needs the 2-adic valuation of the full sum (Chudnovsky integrality
+ valuation), not just the last term. Budget accordingly (§3, module B).
Same warning for `P1` odd (needed in §4, not in §1.1 where only
`Q1` odd + `v2(ratio)>=2` is used... in fact §1.1 needs only
`Q1` odd; `P1 Q` parity is absorbed by `v2(ratio)>=m0>=2`).

## 3. Cost divergence resolved: itemized modules (crude a<=100 design)

Calibration: runge2 = 1025 lines (coefficient machinery, identity
already proved in runge1); fencepost = 379 lines / 6 checks;
gap2 = 235 / 3; jacobi257 = 178 / 3. Whole-file checks, log-grepped.

| # | module | lines | checks | notes |
|---|---|---|---|---|
| A | Setup: repunit bridge, `alpha`, Lambda conjugate bound, `Q<=3a^m0` | 60-100 | 1-2 | elementary; pell1 identity reuse |
| B | `C(k,2)=2^(k+v2(k!))`, bounds, ratio integrality; `P1,Q1` integer sums; **`Q1` odd** (2-adic valuation of half-integer binom sums) | 180-300 | 3-5 | no Mathlib half-integer valuation API; Ring.choose exists, valuation lemmas do not. Outside budgets ~0 here — main undercount |
| C | Padé coefficient vanishing (Chu-Vandermonde for Ring.choose) | 150-250 | 2-4 | runge2 convolution precedent helps |
| D | **Delta integral identity** (BGK (22) via Beta expansion / Hermite remainder) + pointwise AM-GM bound §1.3 | 300-500 | 4-7 | highest risk; pi/Beta/Gamma bookkeeping; identity, not bound, is the cost |
| E | `Q1` upper termwise §1.2 (no Prop. 3.3) | 150-250 | 2-4 | term-ratio + `e^x` series bound + `k>m1` binom bound |
| F | Determinant divisibility + parity (§1.1) | 80-150 | 1-3 | cheap given B |
| G | Lower bound assembly, `m1=ceil(2m0/7)` numerics, exact small-`m0` table §1.4 | 150-250 | 2-4 | crude constants help here only |
| H | Exceptions `M=5,9` discharge (import case35/39 shapes), leaf assembly, v4.33.1 port-check | 80-150 | 2-3 | self-contained file; sibling imports not available |
| | **Total** | **1150-1950** | **18-32** | central ~1500 lines / ~24 checks |

Architect: 1150-2050 / 22-38 — **confirmed**, crude design shaves the
top end (Prop. 3.3 gone, exceptions smaller) but no module disappears.
Outside: 600-1000 / 6-10 — **refuted as a planning number**: it prices
Prop. 3.3 at 250-400 lines (we dodge it, saving that) but prices
B+C+D (integrality, vanishing, integral identity) at near zero and
assumes ~1 check per module against lab calibration of 2-5.
Skeptic's 15-30% one-sprint useful-movement odds are consistent with
~24 checks at historical burn rates. Gate recommendation: **do not
start Lean until module D has a paper proof** (Beta-expansion
identification written out with constants), since D is 1/3 of the
cost and the only module with no lab precedent.

## 4. Strategist H3 gcd=2 audit

Setting: `d=gcd(M-1,N-1)=2`, so `M,N` odd, `M-1=2m0`, `N-1=2n0`,
`gcd(m0,n0)=1`, `m0>n0>=2` (`N>=5`; `N=3` is H1). General BGK forms:

```
A_k = binom(2k,k)/4^k  (coeffs of (1-X)^(-1/2): 1, 1/2, 3/8, 5/16, ...)
P = C(n0,2) a^m0,   Q = C(n0,2) sum_{k=0}^{n0} A_k b^(n0-k)
Lambda = P - alpha Q,   0 < Lambda < 0.779 C(n0,2)/(2b)   (BGK Prop. 2.1)
delta, Q1, P1, C0 as in §1.1 with m1 = floor(m0/(2n0)), m2 = m0+m1
|Q1| > 1.28*2*(1-1.039|delta|) a^(m0+m0/n0)              (BGK Prop. 3.2)
```

### 4.1 Both determinant approximants + isolated a^m0 divisibility: CORRECT

Approximant 1 (`Lambda`): numerator `P` divisible by `a^m0` — the
whole Beukers/BGK trick; naive approximation `|u/(2a^m0) - sqrt(a/(a-1))|
~ 3/(2q^2)` is Dirichlet-borderline and proves nothing (the retracted
mu-gate: irrationality measure `<2` is impossible, formula value 1.501
at `n0=2,a=1000` was the tell). Approximant 2 (`delta`): Padé form
with `C0` divisible by `a^m0`. Determinant:

```
Lambda Q1 - delta Q = P Q1 - C0 P1 Q,   a^m0 | (P Q1 - C0 P1 Q)
```
since `a^m0 | P` and `a^m0 | C0`. Nonvanishing (isolated proof):
divide by `a^m0`:

```
det/a^m0 = C(n0,2) Q1 - (C(m2,2)/C(m1,2)) P1 Q
v2(first term)  = v2(C(n0,2))            (Q1 odd)
v2(second term) >= m0 + v2(m2!) - v2(m1!)   (P1, Q odd)
difference: [m0 - n0] + v2(m2!/(m1! n0!)) > 0
  because m2!/(m1! n0!) = binom(m2,m1) * (m0!/n0!) is an integer
  (m0>=n0) and m0>n0.   (BGK Lemma 3.1 at p=2.)
```

Hence `|det| >= C(n0,2) a^m0` — divisibility **raises** the nonzero
lower bound from `>=1` to `>= C(n0,2) a^m0`, exactly as Strategist
corrected. Samples (`a=65,b=100`, determinant identity is algebraic,
no solution needed): `(n0,m0) in {(2,3),(2,4),(2,5),(3,4),(3,7),
(1,2),(1,4)}` all give `Q,Q1,P1` odd and
`det/a^m0 = C(n0,2) mod 2C(n0,2)`. Boundary cases: `m0=n0` impossible
(`M=N`, `a<b`); `m0=n0+1` minimal, difference above `>=1` still;
`m1=0` when `m0<2n0` (e.g. `n0=2,m0=3`): Padé degenerates to
`P_{0,m0}=1`, `Q1` odd still, Prop. 3.4 replaces 3.3 — handled, but
must be a named case in any formalization. `m0=2,n0=1` is H1 `M=5`
(case35), `m0=4,n0=1` is `M=9` (case39): the H3 mechanism's boundary
is exactly the proved Runge cases, no gap.

### 4.2 Exclusion a >= ~6.8^N: TRUE as bound, FALSE as uniform crude derivation

With `t=m1/m0 ~ 1/(2n0)`, crude BGK props give contradiction when
`a^(m0/(2n0))` beats the per-`m0` factor
`F(n0) = 4^(1+1/(2n0)) (e(2n0+2))^(1/(2n0))` (from `C(m2,2)<4^m2`
and Prop. 3.3's `(e(r+1))^m1`, `r~2n0+1`):

```
n0:    2     3     4     5     10    30    ->inf
N:     5     7     9     11    21    61
F(n0): 11.37 8.42  7.19  6.51  5.26  4.46  -> 4
```

Since `a=c^N` gives `a^(m0/(2n0)) ~ c^m0`, crude exclusion needs
`c > F(n0)`: **`c=6.8` works only for `n0>=5` (`N>=11`)** — verified
by scan over `n0 in [5,80)`, `m0<3000`: worst log-ratio
`log(upper/lower) = -0.72` at `(n0,m0,m1)=(5,10,1)`, all negative;
`c=6.0` fails at `(5,10,1)` by `+0.66`, `c=5.5` by `+1.61` (small-`m0`
prefactors, not asymptotics). For `N=5,7,9` the bound `a<6.8^N` is
still true but only via BGK's refined §5 table (`a<=676, 11647,
195712` vs `6.8^5=14539`, `6.8^7=6.7e5`, `6.8^9=3.1e7`) — i.e. via
the optimized machinery, not the crude mechanism. Prefactor check
`n0=2,N=5`: at `a=ceil(36^5)=60466176`, `m0=3,4,5`:
`delta_crude = 8.4e-8, 2.2e-14, 8.9e-14`,
`upper/lower = 1.3e-11, 1.9e-4, 1.3e-7` — exclusion is overwhelming
there (BGK Thm 1 territory). At `a=14540~6.8^5`, `m0=3,4,5`:
ratios `3.6e-6, 0.81, 0.036` — `m0=4` is the tight prefactor case,
and large `m0` at `n0=2` fails crude entirely (`F=11.37>6.8`),
rescued only by BGK §5.3's `a<720`. **Verdict: quote `a<6.8^N` only
as "BGK refined (small N) + crude props (N>=11)"; residual
`a<36^N` in the literature is BGK Thm 1, and closing the residual
per fixed `N` is Baker/Thue-Mahler/integral-points gated — correct
in the digest, not a Padé consequence.**

### 4.3 Floor 4^N: CORRECT and intrinsic

Balance: put `t=s/n0`, `a=c^N~c^(2n0)`. Delta-smallness needs
`4^(r)/a` base `<1` with `r~n0/s`: `c > 2^(1/s)`. `Q1` upper-vs-lower
needs `(1/n0-t) log a > log 4` (the `C(m2,2)~4^m2` clearing factor):
`c > 2^(1/(1-s))`. Both hold iff `c>4` (optimum `s=1/2`, BGK's
choice). Sharper saddle/entropy constants do not move this: the
`4^m2` is forced by 2-adic clearing (`Q1` odd => no common factor
to remove), and the two conditions with exact asymptotics still
meet at `c=4`. So this Padé shape cannot exclude `a <~ 4^N`;
`4^N` is a floor for the method, not a proved bound (attaining
`a<(4+eps)^N` uniformly would need the small-`n0`/small-`m0`
prefactors of §4.2 controlled, which crude props do not).

### 4.4 Q = 8b^2+4b+3 constant 8 / flat 16b^2+8b+6 constant 16

`n0=2`: `C(2,2)=2^(2+v2(2!))=8`, `A=(1,1/2,3/8)`,
`Q = 8(b^2 + b/2 + 3/8) = 8b^2+4b+3` — **exact**, `P=8a^m0`.
Constant 8 is tight twice over: (i) determinant
`|det| >= 8a^m0` with `det/a^m0 = 8 mod 16` in samples
`(m0,m1)=(3,0),(4,1),(5,1)` — so `>=16a^m0` for the un-doubled
approximant is **refuted**; (ii) `Lambda ~ 2.5/b` exactly
(conjugate product `P^2-alpha^2 Q^2 = 64/a + ((a-1)/a)(40b+55)`,
denominator `P+alpha Q ~ 16b^2`), BGK bound `Lambda < 3.116/b`;
a claimed `Lambda<8/b` is true but loose by 3x, `16/b` looser.
Flat form `16b^2+8b+6 = 2Q`, `16a^m0=2P`: determinant lower bound
doubles to `16a^m0` **and** `Lambda` doubles — ratio unchanged,
no gain; it is a rescaling, not a shortcut. Using flat `Q` with
un-doubled `P=8a^m0` (the dropped-`a^m0`/swapped-degrees error
family) makes `Lambda` not small at all. **Verdict: 8 exact/tight,
16 exact-as-rescaling, worthless as improvement, false as
un-doubled determinant bound.**

## 5. Gate recommendation

1. If BGK module is built: target **`a<=100`**, `m1=ceil(2m0/7)`,
   termwise `Q1` upper, AM-GM delta bound, exact small-`m0` table;
   exceptions `M=5,9` only (already proved). Budget **~1500 lines /
   ~24 checks**, gated on a paper proof of the delta integral
   identity (module D) before any Lean.
2. Do not budget series-tail delta (C1) or norm/conjugate delta:
   both fail uniformly in `m0` (§2.2-2.3).
3. Strategist H3 exclusion is a hypothesis-strengthening
   (`a<6.8^N` with the §4.2 provenance split; `4^N` floor), not a
   leaf-closer; residual is Baker-gated. No Lean budget against it
   beyond what the H1 module reuses.
4. Corrections to record: `C(k,2)=2^(k+v2(k!))` (not popcount);
   `Q1`-odd needs full 2-adic valuation, not last-term mod `a`;
   crude `6.8^N` derivation fails at `n0=2,3,4`.
