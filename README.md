# Goormaghtigh.goormaghtigh_conjecture.R1.H3.R3

**Reduction R1.H3.R3 (@danwahl) — parity split of the both-lengths-≥4 case**

**Status: OPEN reduction node: both hypotheses H1, H2 open (11 pts each). Proving both closes R1.H3.**

This branch mirrors one node of the Left-to-Solve reduction tree for
the Goormaghtigh conjecture and contains only files relevant to this
node; the `main` branch of JasonSandoz/goormaghtigh-lean holds
everything. See `plan.md` for the work plan.

## The problem

The Goormaghtigh conjecture says the only integers with two repunit
representations in distinct bases (both of length at least 3) are
$31$ and $8191$.

Reduction `R1` (@tatashbar) splits the Goormaghtigh conjecture into
H1 (length 3 vs odd length), H2 (length 3 vs even length) and
**H3: both representations have length at least 4**. This branch is
`R1.H3.R3`, a reduction of H3 by @danwahl splitting on the parity of
the lengths, after normalising to $2\le y<x$ and $m<n$ and carving
out the two known solutions from the small-base side
($y=2$, $n\in\{5,13\}$):

- **H1** (`R1.H3.R3.H1`): both lengths odd, $5\le m<n$;
- **H2** (`R1.H3.R3.H2`): at least one length even, $4\le m<n$.

Every case of H3 lands in one of these (an odd $m\ge4$ has $m\ge5$;
$m=4$ is even), modulo the ordering/exception glue proved in the
upstream reduction file. Work on the leaves belongs on the
`...R1.H3.R3.H1` / `...R1.H3.R3.H2` branches; this branch records the
reduction node itself.

## Exact statement

Parent statement `R1.H3` (both lengths at least 4), in Lean:

```lean
∀ x y m n : ℕ, 2 ≤ x → 2 ≤ y → x ≠ y → 4 ≤ m → 4 ≤ n →
  Goormaghtigh.repunit x m = Goormaghtigh.repunit y n →
  Goormaghtigh.repunit x m = 31 ∨ Goormaghtigh.repunit x m = 8191
```

The two hypotheses of this reduction (module
`OMAReductions.R_Goormaghtigh_goormaghtigh_conjecture_R1_H3_R3`,
transcribed 2026-12-18 from the Left-to-Solve step pages) are:

```lean
def H1 : Prop :=
  ∀ x y m n : ℕ, 2 ≤ y → y < x → 5 ≤ m → m < n → Odd m → Odd n →
    ¬ (y = 2 ∧ n = 5) → ¬ (y = 2 ∧ n = 13) →
    Goormaghtigh.repunit x m = Goormaghtigh.repunit y n →
    Goormaghtigh.repunit x m = 31 ∨ Goormaghtigh.repunit x m = 8191

def H2 : Prop :=
  ∀ x y m n : ℕ, 2 ≤ y → y < x → 4 ≤ m → m < n → (Even m ∨ Even n) →
    ¬ (y = 2 ∧ n = 5) → ¬ (y = 2 ∧ n = 13) →
    Goormaghtigh.repunit x m = Goormaghtigh.repunit y n →
    Goormaghtigh.repunit x m = 31 ∨ Goormaghtigh.repunit x m = 8191
```

To close this node one proves `H1` and `H2` (each as
`theorem OMA.solution : OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H3_R3.H1`
resp. `.H2` in its own submission file); the implication
`H1 → H2 → R1.H3` is the upstream reduction glue. A disproof would
exhibit $x,y,m,n$ satisfying one hypothesis's assumptions with
$R_m(x)\notin\{31,8191\}$.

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

## Parity split

If $m,n$ are both odd, $R_m(x)\equiv1\pmod{x+1}$-type information
($R_m(-1)=1$ for odd $m$) replaces the factorisation available for
even length: if $m$ is even,
$R_m(x)=R_{m/2}(x)\,(x^{m/2}+1)$, and similarly for $n$ — the even
case (H2) therefore has an extra algebraic factor to exploit
(gcd of the two factors divides $2$), while the odd case (H1) is
the one closest to Nagell–Ljunggren / primitive-divisor methods.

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
