# Reduction R1.H3.R2 of H3 (both lengths ≥ 4)

Branch: `Goormaghtigh.goormaghtigh_conjecture.R1.H3.R2` · Left to Solve · reduction node (leaves 11 pts each) · open

This branch is for reduction **R2** (by @i-kacba) of step R1.H3 of the
Goormaghtigh conjecture: both repunit representations have length at least 4.
Proving both hypotheses H1 and H2 below closes R1.H3. The reduction splits
on $g=\gcd(x,y)$: H1 is the coprime-gap case, H2 the $g>1$ case.

## Exact statement

Parent step (R1.H3), exact Lean statement:

```lean
def H3 : Prop :=
  ∀ x y m n : ℕ, 2 ≤ x → 2 ≤ y → x ≠ y → 4 ≤ m → 4 ≤ n →
    Goormaghtigh.repunit x m = Goormaghtigh.repunit y n →
      Goormaghtigh.repunit x m = 31 ∨ Goormaghtigh.repunit x m = 8191
```

Hypotheses of this reduction (module
`OMAReductions.R_Goormaghtigh_goormaghtigh_conjecture_R1_H3_R2`):

```lean
def H1 : Prop :=
  ∀ x d n t : ℕ, 2 ≤ x → 4 ≤ n → 2 ≤ t → 0 < d → x.Coprime d →
    d ∣ repunit x t → repunit x (n + t) = repunit (x + d) n →
      repunit x (n + t) = 31 ∨ repunit x (n + t) = 8191

def H2 : Prop :=
  ∀ x g c m n : ℕ, 2 ≤ x → 4 ≤ n → n < m → 1 < g → 0 < c →
    x.gcd (x + g ^ n * c) = g → c.Coprime x → c ∣ repunit x (m - n) →
    x.primeFactors ≠ (x + g ^ n * c).primeFactors →
    repunit x m = repunit (x + g ^ n * c) n →
      repunit x m = 31 ∨ repunit x m = 8191
```

To close this branch: prove `H1 → H2 → H3` glue is already the reduction;
the work is proving H1 and H2 (their own branches), or disproving H3.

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
