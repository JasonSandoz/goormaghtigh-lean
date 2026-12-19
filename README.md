# R1.H3.R2.H2 — gcd g > 1, differing prime supports

Branch: `Goormaghtigh.goormaghtigh_conjecture.R1.H3.R2.H2` · Left to Solve · 11 pts · open

Hypothesis H2 of @i-kacba's reduction R2 of R1.H3 (both lengths ≥ 4).
Here $y=x+g^n c$ with $g=\gcd(x,y)>1$, $\gcd(c,x)=1$, $c\mid R_{m-n}(x)$,
and $x,y$ have different sets of prime factors. Proving this (with H1)
closes R1.H3.

## Exact statement

Exact Lean statement to prove (module
`OMAReductions.R_Goormaghtigh_goormaghtigh_conjecture_R1_H3_R2`); submission
file proves `theorem OMA.solution : OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H3_R2.H2`:

```lean
def H2 : Prop :=
  ∀ x g c m n : ℕ, 2 ≤ x → 4 ≤ n → n < m → 1 < g → 0 < c →
    x.gcd (x + g ^ n * c) = g → c.Coprime x → c ∣ repunit x (m - n) →
    x.primeFactors ≠ (x + g ^ n * c).primeFactors →
    repunit x m = repunit (x + g ^ n * c) n →
      repunit x m = 31 ∨ repunit x m = 8191
```

As with H1, lengths $m>n\ge4$ make $31$ unreachable and $8191$ force a
length-3 or base-2 representation, so the content is no solutions with
$\gcd(x,y)=g>1$ and $\mathrm{primeFactors}(x)\ne\mathrm{primeFactors}(y)$.
Disproof would require an actual solution.

## Theory and formulas

The repunit of length $n$ in base $x$ is

$$R_n(x)=\sum_{i=0}^{n-1}x^i=\frac{x^n-1}{x-1}.$$

The only known Goormaghtigh numbers are $31=R_3(5)=R_5(2)$ and
$8191=R_3(90)=R_{13}(2)$; both have a length-3 representation, so in the
both-lengths-$\ge4$ case the conclusion $=31\lor =8191$ is expected to be
unreachable and the real content is: **no solutions at all**.

Useful identities for any equal-repunits equation $R_m(x)=R_n(y)$:

- Cross-multiplied form: $(y-1)(x^m-1)=(x-1)(y^n-1)$.
- Block splitting: $R_{n+t}(x)=R_t(x)+x^tR_n(x)$.
- Divisibility: $R_a(x)\mid R_b(x)$ iff $a\mid b$ (for $x\ge2$), and
  $\gcd(R_a(x),R_b(x))=R_{\gcd(a,b)}(x)$.
- Coprimality: $\gcd(R_n(x),x)=1$; any prime $p\mid R_n(x)$ with $p\nmid n$
  has multiplicative order of $x\bmod p$ exactly $n$, hence $n\mid p-1$
  (primitive prime divisors / Zsigmondy).
- Size: $x^{m-1}<R_m(x)<x^{m-1}\cdot\frac{x}{x-1}$, so $R_m(x)=R_n(y)$ with
  $x<y$ forces $n<m$ and $x^{m-1}\approx y^{n-1}$.

Repo results relevant here (kept on this branch): the fencepost theorem
$R_n(y)\ne R_{2n-1}(x)$ for $n\ge4$ (`fencepost.lean`, lengths
$(4,7),(5,9),\dots$ excluded), gap-two even-even exclusion for odd bases
differing by 2 (`gap2.lean`), its odd-odd companion (`gap2odd.lean`), and
Jason's competing strengthened reduction of H3 in
`submission/Goormaghtigh.goormaghtigh_conjecture.R1.H3.R2.lean` (note: same
name as @i-kacba's reduction, different leaves — do not confuse them).
`lab/tree/R1.H3.R1.lean` is @galkatz373's sibling reduction (normalization
$x<y$, $n<m$, parity forcing) and `lab/tree/R1.lean` defines the parent H3.

## Status

Open. Untouched by our work so far beyond the shared H3 exclusions above.
`main` holds everything; this branch holds only files relevant to this step.
