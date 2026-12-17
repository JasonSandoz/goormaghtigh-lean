# Round 7 — Quantum (Dr. Sana Iqbal): H2/H3 exclusions, composite lengths, length 4, Mersenne

Status: paper mathematics only. **No Lean checks run.** Algebraic identities
below were expanded/checked by exact symbolic arithmetic; that is not a Lean
proof. Literature statements are labelled as such and are not reproved.
The contents of open PR #287307 are not in the workspace, so duplication
against that PR cannot be assessed here.

## Executive verdict

1. **Composite length does not reduce H3 to prime lengths or to a length-4
   equality.** It gives factorisations of the common value `N` into
   essentially coprime factors, plus prime-divisor restrictions. That bites
   through divisor-size gaps and cyclotomic factors, not through descent to a
   smaller Goormaghtigh equality.
2. **Length 4 is not a square-squeeze problem.** `R_4(y)` is cubic. The right
   completion is a cube: with `T = 3y+1`,
   `27 R_4(y) = T^3 + 6T + 20`. This gives an elementary Runge squeeze exactly
   when `m ≡ 1 (mod 3)`, cleanest at `(n,m) = (4,7)`, proved in full in §4.
3. `(4,5)` and `(4,7)` are already solved in the literature by heavy
   machinery; `(4,6)`, `(4,8)`, `(4,9)` are not covered by the
   Bennett–Garbuz–Marten / Bennett–Gherga–Kreso theorems quoted below.
   Fixed `(4,m)` curves have genus `3,4,4` for `m=5,6,7`: Chabauty/Baker
   territory, not a ~200-line Lean argument, except the Runge case `m=7`
   (and, with a finite check, `m=10`).
4. **Mersenne branch:** parity is `R_n(y)` odd iff `y` even (any `n`) or
   `y` odd and `n` odd. Mod 8 forces much more: `y` even ⇒ `y ≡ 2 (mod 8)`;
   `y` odd ⇒ `(y,n) ≡ (1,7)` or `(5,3) (mod 8)`. Zsigmondy gives primitive
   prime divisors on both sides but no contradiction. Catalan and
   Nagell–Ljunggren are the wrong shape. Consecutive lengths `m=n+1` in the
   Mersenne branch are elementary by size alone.

## 0. Notation and leaf map

`R_d(b) = 1 + b + … + b^{d-1} = (b^d-1)/(b-1)`, `N` the common value.
Normalised as on main (`lab/tree/R1.H3.R1.lean`, read this round):
`x < y`, `4 ≤ n < m`, `R_m(x) = R_n(y) = N`, split into

- leaf **H1**: `x,y` odd, `m,n` even, `6 ≤ m` (even `N`);
- leaf **H2**: `x=2`, `2^m - 1 = R_n(y)`, `3 ≤ y`, `Odd y → Odd n`;
- leaf **H3**: `3 ≤ x < y`, odd `N`, `Odd x → Odd m`, `Odd y → Odd n`,
  `gcd(N, xy)=1`, size bounds.

"Length 4" below means `n=4`, `m≥5`, `R_m(x)=R_4(y)`, in whichever leaf
parity puts it. Our existing Lean (`chunk1.lean` repunit API, `runge2.lean`,
`abc2.lean`) contains no length-≥4-vs-length-4 result; `case35/case37` are
length 3.

## 1. Composite-length reduction: what it does and does not give

### 1.1 Factorisation and exact gcds

If `d ∣ m`, `m = dk`, then

```
R_m(b) = R_d(b) · R_k(b^d) = R_k(b) · R_d(b^k).
```

The two factors are essentially coprime, exactly:

```
gcd(R_d(b), R_k(b^d)) = gcd(R_d(b), k).
```

Proof: `R_d(b) ∣ b^d - 1`, so `b^d ≡ 1 (mod R_d(b))` and
`R_k(b^d) = Σ_{i<k} (b^d)^i ≡ k (mod R_d(b))`. Hence any common divisor
divides `k`, and any common divisor of `R_d(b)` and `k` divides `R_k(b^d)`
by the same congruence. ∎

Special cases: even length `R_{2t}(b) = R_t(b)(b^t+1)` with
`gcd = gcd(R_t(b),2)`; `4∣m` gives `R_4(b) ∣ N`; smallest prime factor
`ℓ∣m` gives `R_ℓ(b) ∣ N` with cofactor gcd dividing `m/ℓ`.

**Same-base gcd is exact, no small factor:**

```
gcd(R_m(b), R_n(b)) = R_{gcd(m,n)}(b).
```

Proof: write `m = qn + r`. Then `R_m(b) = R_{qn}(b) + b^{qn} R_r(b)`,
`R_n(b) ∣ R_{qn}(b)`, and `b^n ≡ 1 (mod R_n(b))`, so
`R_m(b) ≡ R_r(b) (mod R_n(b))`. This is the Euclidean algorithm on
`(m,n)`. ∎ (Also true at `b=1`: `R_d(1)=d`.)

**Cross-base there is no such identity.** `gcd(R_m(x),R_n(y)) = N` is a
tautology given the equality, and `gcd(m,n)` does not control it:
`gcd(R_4(2),R_6(3)) = gcd(15,364) = 1` while `gcd(4,6)=2`;
`gcd(R_4(2),R_4(3)) = gcd(15,40) = 5`, neither `R_4(2)` nor `R_4(3)`.
What `g = gcd(m,n)` does give is two (distinct, since `x<y`) common
divisors `R_g(x) ∣ N` and `R_g(y) ∣ N` when `g ≥ 2`. No contradiction:
distinct divisors of one integer need not be equal. This is the exact point
where "reduce to prime length" fails: `R_d(x) ∣ R_n(y)` is divisibility,
not a smaller equality, and the cofactor `R_{m/d}(x^d)` has a huge base, so
there is no descent in either variable.

Trap, recorded because it is tempting: in leaf H1 with `m=2M`, `n=2N'`,
`M,N'` odd, `N = R_M(x)(x^M+1) = R_{N'}(y)(y^{N'}+1)` with coprime factors
on each side. It does **not** follow that `R_M(x)=R_{N'}(y)` is the odd
part of `N`: `x^M+1` has an odd part `>1` in general
(e.g. `R_6(3)=364=13·28`, odd part `91=13·7`). Coprime factorisation into
odd×even is not the odd/even part decomposition.

### 1.2 Prime-divisor restrictions (the real content)

For a prime `p ∣ R_m(x)`: `p ∤ x` (since `R_m(x) ≡ 1 (mod x)`). Either
`x ≡ 1 (mod p)`, in which case `R_m(x) ≡ m (mod p)` so `p ∣ m`; or
`ord_p(x) = d` with `1 < d ∣ m` and `d ∣ p-1`. Consequences:

- **Prime length `ℓ=m`:** every prime divisor `p` of `N` satisfies
  `p = ℓ` (only if `x ≡ 1 (mod ℓ)`) or `p ≡ 1 (mod ℓ)`. Moreover
  `v_ℓ(N) ≤ 1` for odd `ℓ`: if `x = 1+ℓt` then
  `R_ℓ(x) = ℓ + ℓt·ℓ(ℓ-1)/2 + (terms divisible by ℓ²) ≡ ℓ (mod ℓ²)`.
- **Cyclotomic factor:** `R_m(x) = ∏_{d∣m, d>1} Φ_d(x)`, and for a prime
  `p ∣ Φ_m(x)`, either `p ∣ m` or `ord_p(x)=m`, hence `p ≡ 1 (mod m)`.
  (Proof: if `ord_p(x)=d<m`, `d∣m`, then `Φ_m(x) ∣ (x^m-1)/(x^d-1)
  = 1+x^d+…+x^{m-d} ≡ m/d (mod p)`, so `p ∣ m/d ∣ m`.) Small `φ(m)` gives
  a small such factor: `Φ_4=x²+1`, `Φ_6=x²-x+1`, `Φ_8=x⁴+1`,
  `Φ_9=x⁶+x³+1`, `Φ_10=x⁴-x³+x²-x+1`, `Φ_12=x⁴-x²+1`.
- **Zsigmondy:** `x^m-1` has a primitive prime divisor (order exactly `m`,
  so `≡1 (mod m)`, dividing `R_m(x)`) except `(x,m)=(2,6)` and the
  `m=2`, `x+1` a power of 2 case. In H3 (`x≥3`, `m≥5`) there is no
  exception. This is a cited theorem, absent from Mathlib per the record;
  its payoff here is only "some prime factor `≥ m+1`", far below `N`.

### 1.3 Where it bites

**(a) Divisor gap against a prime length.** If `m=ℓ` is an odd prime,
every divisor `D>1` of `N` satisfies `D=ℓ` or `D ≥ 2ℓ+1` (prime factors
are `ℓ` once at most, or primes `≡1 (mod ℓ)`, the smallest being
`≥2ℓ+1` since `ℓ+1` is even). Apply with `D=R_d(y)` for a proper divisor
`d∣n`, `d≥2`, when `n` is composite: if `R_d(y) < 2m+1` and `R_d(y) ≠ m`,
contradiction. Since `R_d(y) ≈ y^{d-1}` while size gives
`x^{m-1} < N < 2y^{n-1}`, this bites when `m` is large relative to `y`
(e.g. fixed `y`, `d=2` or `3`, `n` large): it bounds `m = O(y^{d-1})`,
hence `n = O(y^{d-1}/log y)`. A bound, not an exclusion. Symmetrically if
`n` is prime and `m` composite: `R_d(x)` avoids the interval around `n`.

**(b) Both lengths composite.** `N` has two essentially coprime
factorisations. Prime factors of `Φ_m(x)` are `∣m` or `≡1 (mod m)`, and
each such prime `p∣R_n(y)` has `ord_p(y)∣n` or `p∣gcd(n,y-1)`. If also
`n` is prime, a prime factor of `Φ_m(x)` must be `n` or `≡1 (mod n)`, so
apart from small factors dividing `m` or equalling `n` it is
`≡1 (mod lcm(m,n))`. For small `φ(m)` and small `x` relative to `n` this
is impossible (e.g. `Φ_6(3)=7` cannot divide any `R_5(y)`, whose prime
factors are `5` or `≡1 (mod 5)`). In general it is a size constraint
`Φ_m(x) ≈ x^{φ(m)}` versus `mn`, not a contradiction.

**(c) One length divides the other.** If `n∣m`, `m=nk`, then
`R_n(x) ∣ R_n(y)` with quotient `R_k(x^n)`, and `y^n ≡ 1 (mod R_n(x))`.
A primitive prime divisor `p` of `R_n(x)` (`p≡1 (mod n)`) cannot have
`y≡1 (mod p)` (that forces `p∣n`), so `ord_p(y)∣n`, `ord_p(y)>1`. Still
no contradiction; the quotient is large (`≈x^{m-n}`).

**(d) Both lengths even.** `x+1 ∣ N` and `y+1 ∣ N` (in H1 both bases odd;
in H3 both bases even). From `(y-1)(x^m-1)=(x-1)(y^n-1)` mod `x+1`
(`m` even): `x+1 ∣ 2(y^n-1)`, and symmetrically `y+1 ∣ 2(x^m-1)`.
Useful congruence package, not an exclusion.

**(e) The condition that actually drives Runge is `gcd(m-1,n-1)>1`, not
`gcd(m,n)`.** It controls the places at infinity / polynomial approximation
of `y` in terms of `x`. Composite `m,n` neither imply nor are implied by
it (both even ⇒ `m-1,n-1` odd, gcd possibly 1). Literature:
Bennett–Gherga–Kreso (Trans. AMS 2020) effectively bound, and for
`n∈{3,4,5}` completely solve, the equation under `gcd(m-1,n-1)>1`;
Bennett–Garbuz–Marten (Publ. Math. Debrecen 96, 2020; local PDF) solve
`m=n+1`, `3≤n≤17`, and `gcd(m-1,n-1)>1`, `m≤50`. Neither is formalisable
in ~200 lines; both are cited here only for status.

**Verdict on (1):** no prime-length or length-4-core reduction exists.
The correct normal form is: prime length ⇒ prime-divisor congruence +
divisor gap; composite length ⇒ essentially coprime factorisation +
cyclotomic factor with restricted prime divisors. A Lean "structural
package" (`R_{dk}` factorisation, the exact gcd formula, same-base gcd,
prime-length divisor restriction) is feasible and reusable, but it
excludes no leaf by itself.

## 2. Length 4: `R_m(x) = R_4(y)`, `m ≥ 5`

### 2.1 Algebra and parity

```
R_4(y) = y³+y²+y+1 = (y+1)(y²+1),   gcd(y+1, y²+1) = gcd(y+1,2).
27 R_4(y) = T³ + 6T + 20,   T = 3y+1.
```

Prime divisors of `y²+1` are `2` or `≡1 (mod 4)`; both `y+1` and `y²+1`
divide `R_m(x)`. Note `4R_4(y)` versus `(2y+1)²` is a degree mismatch
(cubic vs quadratic) — there is no square squeeze; the cube completion
above is the analogue of the length-3 discriminant squeeze. Also
`y³ < R_4(y) < (y+1)³`, so `R_m(x)` is not a cube — weak information.

Parity (from `R_d(b)` odd iff `b` even or `d` odd):

| `m` | conclusion | leaf |
|---|---|---|
| 5 | `N` odd, `y` even | H3 (`x≥3`) or H2 (`x=2`) |
| 6 | `x,y` same parity | both odd: H1; both even: H3/H2 |
| 7 | `N` odd, `y` even | H3 or H2 |
| 8 | `x,y` same parity | both odd: H1; both even: H3/H2 |

In general `m` odd ⇒ `y` even; `m` even ⇒ `x≡y (mod 2)`. `(4,4)` is
trivial by strict monotonicity in the base: `x=y`.

### 2.2 Genus for fixed `m=5,6,7`

Curve `C_m: R_4(y) - R_m(x) = 0`, projection to `x` of degree 3.
Discriminant in `y` (depressed cubic `z³ + (2/3)z + 20/27 - R_m(x)`,
`z=y+1/3`):

```
Δ(x) = -(32/27 + 27(R_m(x) - 20/27)²),   deg Δ = 2m-2.
```

`Δ` is separable for `m=5,6,7` (exact symbolic check: discriminant of `Δ`
is a nonzero integer in each case). A triple root is impossible
(`p=2/3≠0`), so each root of `Δ` is one simple ramification point
(contribution 1). At infinity, `y ~ ζ x^{(m-1)/3}`: if `3∤(m-1)` one
place, totally ramified (contribution 2); if `3∣(m-1)` three places
`y/x^{(m-1)/3} → ζ`, `ζ³=1`, each unramified (implicit function theorem
in `t=1/x`, `Y=y/x^{(m-1)/3}`, since `∂/∂Y` at `(0,ζ)` is `3ζ²≠0`).
Irreducibility: for `m=5,6` the single place at infinity (Newton segment
slope `-(m-1)/3`, denominator 3) rules out a `1+2` splitting; for `m=7`
a linear factor `y=ax²+bx+c` forces `a³=1`, `b=a/3`, `c=2a/9-1/3` from
the top three coefficients, but then the constant term
`c(c²+c+1)≠0` since `|c|≤5/9<1` and `c≠0`. Riemann–Hurwitz
`2g-2 = -6 + (2m-2) + (2 if 3∤m-1 else 0)`:

| `m` | `(m-1)/3` | genus | status |
|---|---|---|---|
| 5 | `4/3` | 3 | solved in literature (`m=n+1`, BGM), heavy |
| 6 | `5/3` | 4 | not covered by BGM/BGK theorems above |
| 7 | `2` | 4 | solved in literature (`gcd(6,3)>1`), **and elementary: §4** |
| 8 | `7/3` | 6* | not covered (`gcd(7,3)=1`) |
| 9 | `8/3` | 7* | not covered (`gcd(8,3)=1`) |
| 10 | `3` | 7* | literature (`gcd(9,3)>1`); elementary Runge + finite check, §4 |

(*genus formula conditional on `Δ` separable; verified symbolically for
`m≤8`, not proved for all `m` here.)

### 2.3 Honest assessment of methods

- **Runge** works iff `m≡1 (mod 3)` (polynomial approximation
  `y ≈ x^{(m-1)/3} + (1/3)x^{(m-4)/3} + …`); §4. For `m=5,6` the Puiseux
  exponent is fractional, there is one place at infinity, and classical
  Runge fails.
- **Chabauty** on genus 3–4 curves is possible in principle if the
  Jacobian rank is `< g`, but rank computation + integral points is a
  research computation with no Mathlib API. Not a Lean plan.
- **Baker / S-unit** gives effective finiteness for each fixed pair
  `(4,m)` (Davenport–Lewis–Schinzel; Bugeaud–Shorey), with bounds far too
  large to formalise or check.
- **Factorisation** at `m=6`:
  `R_6(x)=(x+1)(x²+x+1)(x²-x+1)` with `gcd(x²+x+1,x²-x+1)=1` (common prime
  divisor is odd, divides `2x`, hence `x`, hence `1`) and
  `gcd(x+1,x²+x+1)=1`, `gcd(x+1,x²-x+1)∣3`, against
  `R_4(y)=(y+1)(y²+1)`, `gcd∣2`. Prime factors of `x²+x+1` are `3` or
  `≡1 (mod 3)`; of `x²-x+1=Φ_6(x)` are `3` or `≡1 (mod 6)`; of `y²+1`
  are `2` or `≡1 (mod 4)`. Splitting into Thue/elliptic subcases is
  conceivable but is a project, not an exclusion. There is no elliptic
  curve directly: genus `≥3` for all `m≥5` in the table.
- **abc-conditional** finiteness already covers `n=4` (`abc2.lean`
  Case 1); length 4 needs no separate conditional argument.

## 3. Mersenne branch (leaf H2): `2^m - 1 = R_n(y)`, `4 ≤ n < m`, `y ≥ 3`

### 3.1 Parity and mod 8 (elementary, strong)

`2^m-1` is odd. `R_n(y)` odd iff `y` even (any `n`) or `y` odd and `n`
odd — so `y` even is **not** excluded; it is the generic case. Mod 8,
for `m≥3`, `2^m-1 ≡ 7 (mod 8)`, while for `n≥3`:

- `y` even: `R_n(y) ≡ 1+y+y² (mod 8)` (higher terms `0 mod 8`), giving
  `1,7,5,3` for `y≡0,2,4,6 (mod 8)`. Hence **`y ≡ 2 (mod 8)`**.
- `y` odd, `n` odd: `y≡1` ⇒ `R_n≡n`, so `n≡7 (mod 8)`;
  `y≡3` ⇒ `R_n∈{1,5}`, impossible; `y≡5` ⇒ `R_n = 6·(n-1)/2+1`, so
  `(n-1)/2≡1 (mod 4)`, `n≡3 (mod 8)`; `y≡7` ⇒ `R_n≡1`, impossible.

So: `y≡2 (mod 8)`, or `(y,n)≡(1,7) (mod 8)`, or `(y,n)≡(5,3) (mod 8)`.
In particular `n` even ⇒ `y≡2 (mod 8)`; `y=3` is impossible outright.
(Whether PR #287307 already has this is unknown from the workspace.)

More modular constraints: if `ℓ∣m` then `2^ℓ-1 ∣ R_n(y)`; e.g. `m` even
⇒ `3∣R_n(y)`, and `R_n(y) mod 3` is `1` (`y≡0`), `n` (`y≡1`), or
`0/1` for `n` even/odd (`y≡2`), so `m` even forces
(`y≡1 (mod 3)`, `3∣n`) or (`y≡2 (mod 3)`, `n` even).
At `n=5`: `R_5(y) mod 3 ∈ {1,2}`, never `0`, so `m` even is impossible;
`m` odd is `gcd(m-1,4)>1`, covered by BGK in the literature. At `n=4`:
`y` even, `y≡2 (mod 8)`, `2^m-1=(y+1)(y²+1)` with `gcd(y+1,y²+1)=1`
(both odd), `y²+1≡1 (mod 4)` forcing `y≡2 (mod 4)` (weaker than mod 8).

### 3.2 Zsigmondy, Catalan, Ljunggren: what they give

- **Zsigmondy on `2^m-1`:** primitive prime `p`, `ord_p(2)=m`,
  `p≡1 (mod m)`, `p≥2m+1`; exception `m=6` (`63=3²·7`), which is
  dispatched by size (`n∈{4,5}`, `R_4(3)=40`, `R_4(4)=85`, `R_5(3)=121`).
  Since `p∣R_n(y)`, `y^n≡1 (mod p)` and `y≠1 (mod p)` (else `p∣n<m<p`),
  so `ord_p(y)∣n`, `>1`. No contradiction: `F_p^*` is cyclic and happily
  contains elements of orders `m` and a divisor of `n`.
- **Zsigmondy on `y^n-1`** (`y≥3`, `n≥4`: no exceptions): primitive prime
  `q`, `ord_q(y)=n`, `q≡1 (mod n)`, `q∣R_n(y)=2^m-1`, so `ord_q(2)∣m`.
  Symmetric, equally non-contradictory. If `m,n` are distinct odd primes,
  every prime factor of `N` is `≡1 (mod 2m)` and (`=n` impossible since
  `ord_n(2)∣m` would force `m∣n-1`, against `n<m`) `≡1 (mod n)`, so
  `N≡1 (mod 2mn)` — consistent, not contradictory.
- **Catalan/Mihăilescu: wrong shape.** The equation rewrites as
  `y^n - (y-1)2^m = 2-y`, an S-unit equation, not a difference of two
  perfect powers (that would need `y=2`, excluded). Also
  `2^m = R_n(y)+1 = 2+y+…+y^{n-1}`, a sum, not a power.
- **Nagell–Ljunggren: wrong shape.** It classifies `R_n(y)` a perfect
  power; here `R_n(y)=2^m-1` and `R_n(y)+1` is the power. (`R_n(y)` a
  square is already impossible mod 4.) No transfer, consistent with the
  Round 1 verdict.

### 3.3 Size and status

`y^{n-1} < 2^m = R_n(y)+1 < y^n` for `y≥3`, `n≥4`, so
`(n-1)log y < m log 2 < n log y`: `y ≈ 2^{m/n}`, and `m/n` grows with `y`.
**Consecutive lengths are elementary:** if `m=n+1` then
`3^{n-1} ≤ y^{n-1} < 2^{n+1}`, forcing `n≤4` (for `n≥5`,
`(3/2)^{n-1} ≥ (3/2)^4 > 4`); `n=4,m=5` gives `y³<32`, `y=3`,
`R_4(3)=40≠31`. So leaf H2 with `m=n+1` is closed by size alone, no
literature needed. Beyond that: BGM/BGK cover `m=n+1` (`n≤17`, general
`x`), `gcd(m-1,n-1)>1` with `m≤50`, and `n∈{4,5}` with `gcd(m-1,n-1)>1`
(all `m`) in the literature; the general Mersenne leaf remains open, and
nothing in Zsigmondy/Catalan/Ljunggren closes it. The mod-8 package and
the consecutive-length argument are the formalisable increments.

## 4. An elementary H3 sub-family in ~200 Lean lines: `(n,m)=(4,7)`

**Theorem.** There are no `x,y ≥ 2` with `R_7(x) = R_4(y)`. (Covers leaf
H3 with `n=4,m=7`, leaf H2 with `x=2`, and is independent of parity. This
case is in the literature via Runge/BGM; the point is an elementary,
formalisation-sized proof. No novelty claimed.)

**Proof.** Put `T=3y+1`, `A=3x²+x`, `f(T)=T³+6T+20`. Expanding,
`27R_4(y) = f(T)` (since `R_4(y)=y³+y²+y+1` and `y=(T-1)/3`).
`f` is strictly increasing on `ℝ`. Two expansions:

```
f(A + 2/3) - 27R_7(x) = -(378x³ + 81x² + 531x + 73)/27  < 0,
f(A + 1)   - 27R_7(x) = x(9x³ - 8x² + 3x - 18)          > 0  for x ≥ 2,
```

the second because `9x³-8x²+3x-18 = (x-2)(9x²+10x+23)+28 ≥ 28`.
Hence `f(A+2/3) < 27R_7(x) < f(A+1)`. If `R_7(x)=R_4(y)` then
`27R_7(x)=f(T)`, so `A+2/3 < T < A+1` by strict monotonicity of `f`.
But `A` and `T` are integers and the interval `(A+2/3, A+1)` contains no
integer. Contradiction. ∎

Integer-scaled form for Lean (no fractions): with `U=9y+3`,
`V=9x²+3x+2`, `g(U)=U³+54U+540`,

```
g(U) = 729 R_4(y),
729 R_7(x) - g(V)   = 378x³ + 81x² + 531x + 73        > 0,
g(V+1) - 729 R_7(x) = 27x((x-2)(9x²+10x+23)+28)       > 0   (x≥2).
```

So `g(V) < g(U) < g(V+1)`; `g` strictly monotone on `ℕ`
(`Nat.pow_le_pow_left` + addition) gives `V < U < V+1`, impossible by
`omega`. Lean sketch: `repunit_four` (new, by `simp [repunit,
Finset.sum_range_succ]; ring`, as `repunit_three` in chunk1),
`repunit_seven` (already in chunk1), three `have`s proved by `ring`/
`nlinarith` from the expansions, monotonicity lemma for `g` (~10 lines),
`omega`. Estimated 50–90 lines, well inside budget; not written or
checked here.

**Extension `(4,10)`** (sketch, also literature-covered): with
`P = 3x³+x²+(2/3)x+14/27`, `f(P)-27R_10(x)` is a polynomial with all
coefficients negative (leading term `-35x⁵/3`), and
`f(P+1/27)-27R_10(x) = (729x⁶-8019x⁵-12636x⁴-2700x³-14094x²-16317x-2548)/729
> 0` for `x≥13` (crude domination). Then `T∈(P,P+1/27)`, an interval
between consecutive multiples of `1/27`, contains no integer. Remaining
`2≤x≤12`: bracket each `R_10(x)` between consecutive values `R_4(y)`,
`R_4(y+1)` (e.g. `x=12`: `y=1778`) and use monotonicity of `R_4` in `y`;
12 numeric cases. Feasible but longer; `(4,7)` first. In general each
fixed `m=3k+1` admits such a Runge squeeze with denominator `3^k`-ish
and a threshold/finite check growing in `k` — not a uniform elementary
proof for all `k`.

## 5. Recommendations

1. **Formalise `(4,7)`** (§4): smallest complete H3-leaf exclusion
   available, ~50–90 lines on top of chunk1. Then `(4,10)` if the finite
   bracketing is wanted.
2. **Structural package** (reusable, excludes nothing alone):
   `R_{dk}` factorisation + exact gcd `gcd(R_d(b),R_k(b^d))=gcd(R_d(b),k)`,
   same-base gcd, prime-length prime-divisor restriction + divisor gap,
   Mersenne mod-8 package + consecutive-length size argument.
3. **Do not pursue:** composite-to-prime-length reduction (false, §1.1),
   odd-part descent in H1 (false, §1.1), `(4,6)`/`(4,8)` by elementary
   means (genus 4/6, no Runge), Catalan/Ljunggren on the Mersenne leaf
   (wrong shape, §3.2), full Zsigmondy (payoff ≪ cost, as recorded).
4. Duplication check against PR #287307 still needed before any of §3.1/§4
   is claimed as new; from the workspace alone that check cannot be done.
