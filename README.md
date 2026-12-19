# Goormaghtigh.goormaghtigh_conjecture.R1.H3.R3.H2

**R1.H3.R3.H2 — at least one length even**

**Status: OPEN, 11 pts. Hypothesis H2 of reduction R1.H3.R3 (@danwahl).**

This branch mirrors one node of the Left-to-Solve reduction tree for
the Goormaghtigh conjecture and contains only files relevant to this
node; the `main` branch of JasonSandoz/goormaghtigh-lean holds
everything. See `plan.md` for the work plan.

## The problem

The Goormaghtigh conjecture says the only integers with two repunit
representations in distinct bases (both of length at least 3) are
$31$ and $8191$.

Leaf of reduction `R1.H3.R3` (@danwahl) of `R1.H3` (both repunit
lengths at least 4, reduction `R1` by @tatashbar). This leaf is the
**at-least-one-length-even** case, normalised to $2\le y<x$,
$4\le m<n$, $\mathrm{Even}\ m\lor\mathrm{Even}\ n$, with the two
known solutions carved out from the small-base side ($y=2$, $n=5$
giving $31$; $y=2$, $n=13$ giving $8191$ — note both have $n$ odd,
so they would only enter this leaf via even $m$). Sibling
`R1.H3.R3.H1` covers both lengths odd.

## Exact statement

Exact statement to prove (module
`OMAReductions.R_Goormaghtigh_goormaghtigh_conjecture_R1_H3_R3`,
transcribed 2026-12-18 from the Left-to-Solve step page; submission
file proves `theorem OMA.solution :
OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H3_R3.H2`):

```lean
def H2 : Prop :=
  ∀ x y m n : ℕ, 2 ≤ y → y < x → 4 ≤ m → m < n → (Even m ∨ Even n) →
    ¬ (y = 2 ∧ n = 5) → ¬ (y = 2 ∧ n = 13) →
    Goormaghtigh.repunit x m = Goormaghtigh.repunit y n →
    Goormaghtigh.repunit x m = 31 ∨ Goormaghtigh.repunit x m = 8191
```

A disproof would exhibit $x,y,m,n$ satisfying the hypotheses with
$R_m(x)\notin\{31,8191\}$ — i.e. a new Goormaghtigh number.

## Theory and formulas

Write $R_n(b)=1+b+\dots+b^{n-1}=\dfrac{b^n-1}{b-1}$ for the length-$n$
repunit in base $b$ (`Goormaghtigh.repunit b n`). The equation is

$$R_m(x)=R_n(y),\qquad\text{i.e.}\qquad
\frac{x^m-1}{x-1}=\frac{y^n-1}{y-1},
\qquad (x^m-1)(y-1)=(y^n-1)(x-1). \tag{$\ast$}$$

The two known Goormaghtigh numbers, which the conclusion allows, are

$$31=R_3(5)=R_5(2),\qquad 8191=R_3(90)=R_{13}(2).$$

Note the excluded cases $\neg(y=2\land n=5)$ and $\neg(y=2\land n=13)$
are exactly these two solutions seen from the small-base side:
$R_5(2)=31$ and $R_{13}(2)=8191$. They are carved out by the reduction
(@danwahl) so this hypothesis only has to rule out *new* solutions;
the reduction glue discharges the carved-out cases separately (there
the conclusion $R_m(x)\in\{31,8191\}$ is in fact automatic from
$(\ast)$).

Useful general facts for any attack:

- **Size/ordering.** $b^{\,n-1}<R_n(b)<b^{\,n-1}\cdot\frac{b}{b-1}\le 2b^{\,n-1}$
  for $b\ge2$, so $(\ast)$ with $y<x$ forces $m<n$ up to a small
  constant factor; the reduction has already normalised to $y<x$,
  $m<n$.
- **Divisibility.** $d\mid n\Rightarrow R_d(b)\mid R_n(b)$, and
  $\gcd(R_a(b),R_c(b))=R_{\gcd(a,c)}(b)$ when... precisely
  $\gcd\!\left(\frac{b^a-1}{b-1},\frac{b^c-1}{b-1}\right)=
  \frac{b^{\gcd(a,c)}-1}{b-1}$ if $\gcd(a,c)$-parity conditions hold
  (in general the gcd is $R_{\gcd(a,c)}(b)$ or $1$/$2$ variants);
  also $R_n(b)\equiv n\pmod{b-1}$ and $R_n(b)\equiv1\pmod b$.
- **Primitive prime divisors (Zsigmondy/Bang).** $b^n-1$ has a prime
  divisor not dividing $b^k-1$ for $k<n$, except $(b,n)=(2,1),(2,6)$
  and $n=2$, $b+1$ a power of $2$. Such a prime $p\equiv1\pmod n$,
  giving strong size constraints when the same number is a repunit
  in another base — the classical engine behind Goormaghtigh-type
  results, together with lower bounds for linear forms in logarithms
  (Baker) and the Nagell–Ljunggren equation
  $\frac{x^n-1}{x-1}=y^q$.
- **Parity.** If $b$ is odd, $R_n(b)\equiv n\pmod 2$; if $b$ is even,
  $R_n(b)$ is odd. Hence in $(\ast)$: $x$ odd $\Rightarrow$
  $m\equiv R_m(x)=R_n(y)\pmod 2$, etc. — parity of lengths and bases
  is heavily constrained, which is what this reduction splits on.

## Even-length specifics

- If $m=2k$ is even: $R_m(x)=R_k(x)\,(x^k+1)$ with
  $\gcd(R_k(x),x^k+1)\mid2$ (any common divisor divides
  $R_k(x)$ and $x^k-1=(x-1)R_k(x)$, hence divides $2$). So the
  common value splits into two nearly coprime factors, each of
  which must be composed of primes dividing $R_n(y)$ — strong
  gcd/primitive-divisor leverage. Similarly if $n$ is even:
  $R_n(y)=R_{n/2}(y)\,(y^{n/2}+1)$.
- Parity: $x$ odd and $m$ even $\Rightarrow R_m(x)$ even, forcing
  $y$ odd and $n$ even; $x$ even $\Rightarrow R_m(x)$ odd. The
  sub-cases (which of $m,n$ is even; parities of $x,y$) should be
  split first — several die immediately mod 2 or mod 4.
- Smallest case $m=4$: $R_4(x)=x^3+x^2+x+1=(x+1)(x^2+1)=R_n(y)$,
  $n>4$ — elliptic/exponential Diophantine territory for fixed $n$.
- $R_{2k}(b)\equiv0\pmod{b+1}$ when the length is even, so
  $x+1\mid R_n(y)$ (if $m$ even) giving $R_n(y)\equiv0\pmod{x+1}$,
  i.e. order-of-$y$ mod $(x+1)$ constraints.

## Files on this branch

- `README.md` — this file: problem, exact statement, theory, formulas.
- `plan.md` — plan/status template for this node.
- `lab/tree/R1.lean` — parent reduction `R1` (@tatashbar): statements
  of H1/H2/H3 and the glue to the conjecture (kept for reference;
  imports `FormalConjectures.Wikipedia.Goormaghtigh`).

## Credits

Reduction `R1.H3.R3` by @danwahl; parent reduction `R1` by
@tatashbar. Branch structure per JasonSandoz/goormaghtigh-lean
(main = everything; each reduction branch = only its own files).
