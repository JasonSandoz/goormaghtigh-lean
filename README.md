# R1.H3 — Both repunit representations have at least four digits

Branch: `Goormaghtigh.goormaghtigh_conjecture.R1.H3`
Left to Solve step: hypothesis **H3** of reduction **R1** (@tatashbar) of the
Goormaghtigh conjecture. Status: **open**, 22 points. This branch contains
only files relevant to this step; `main` holds everything.

## The problem

A Goormaghtigh number is an integer with two repunit representations in
distinct bases, each of length at least 3:
$N = R_m(x) = R_n(y)$ where $R_k(b) = 1 + b + \dots + b^{k-1} = \frac{b^k-1}{b-1}$.
The only known examples are $31 = R_3(5) = R_5(2)$ and $8191 = R_3(90) = R_{13}(2)$.
Reduction R1 splits by the lengths: H1 (length 3 vs odd length, Yuan 2005),
H2 (length 3 vs even length), and **H3: both lengths at least 4**. Note both
known examples have a length-3 representation, so H3 is expected to have
**no solutions at all** — the conclusion $N \in \{31, 8191\}$ should be
vacuous here, reached by deriving a contradiction.

## Exact statement to prove (Lean 4)

As defined in `lab/tree/R1.lean` (namespace
`OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1`):

```lean
def H3 : Prop :=
  ∀ x y m n : ℕ, 2 ≤ x → 2 ≤ y → x ≠ y → 4 ≤ m → 4 ≤ n →
    Goormaghtigh.repunit x m = Goormaghtigh.repunit y n →
      Goormaghtigh.repunit x m = 31 ∨ Goormaghtigh.repunit x m = 8191
```

where `Goormaghtigh.repunit b k = ∑ i ∈ Finset.range k, b ^ i`
(from `FormalConjectures.Wikipedia.Goormaghtigh`). A submission proves
`theorem OMA.solution : type_of% H3`-shaped target for this step, kernel-accepted,
no `sorry`, axioms ⊆ {propext, Classical.choice, Quot.sound}; or refutes it by
exhibiting a counterexample. Alternatively, reduce H3 into 2–4 hypotheses
(each becomes its own step) — three such reductions already exist downstream:
R1.H3.R1 (@galkatz373), R1.H3.R2 (@i-kacba; a competing @JasonSandoz version is
in `submission/`), R1.H3.R3 (@danwahl). All their leaves are open.

## Theory

**Normalization.** By symmetry assume $2 \le x < y$; strict monotonicity of
$R_k(b)$ in both arguments then forces $4 \le n < m$ (so $m \ge 5$): the
smaller base carries the longer representation.

**Core equation.** Clearing denominators,
$$(y-1)(x^m - 1) = (x-1)(y^n - 1), \qquad x^{m-1} < y^n,\quad y^{n-1} < x^m.$$

**Coprimality.** $\gcd(R_m(x), x) = 1$ (since $R_m(x) = 1 + x R_{m-1}(x)$),
hence $\gcd(R_m(x), xy) = 1$; every prime divisor $p$ of the common value has
$\operatorname{ord}_p(x) \mid m$, $\operatorname{ord}_p(y) \mid n$, with the
usual primitive-divisor (Bang–Zsigmondy) constraints. Composite lengths do
**not** factor-reduce: $R_{da}(x) = R_{db}(y)$ gives
$R_d(x)R_a(x^d) = R_d(y)R_b(y^d)$ with $R_d(x) \ne R_d(y)$, no cancellation.

**Parity.** $R_k(b)$ is even iff $b$ is odd and $k$ is even, so
$(\text{odd } x \wedge \text{even } m) \leftrightarrow (\text{odd } y \wedge \text{even } n)$.
This drives the R1.H3.R1 three-way split: (i) even value — both bases odd,
both lengths even, $(x+1) \mid R_m(x)$, $(y+1) \mid R_n(y)$; (ii) odd value,
$x = 2$ — Mersenne–repunit equation $(y-1)(2^m-1) = y^n - 1$; (iii) odd
value, $3 \le x < y$ — the general equation above with coprimality.

**Nagell–Ljunggren context.** The equation $\frac{x^m-1}{x-1} = y^q$ (repunit
equal to a perfect power) is Nagell–Ljunggren, solved by Bugeaud–Mignotte–Siksek
(2007) via modular methods; H3 is the two-repunit analogue with neither side a
pure power. Fixed length pairs $(m,n)$ give superelliptic curves
$R_m(x) = R_n(y)$; Faltings gives finiteness per pair but no uniform bound.
Known unconditional exclusions in this repo: the **fencepost family**
$R_n(y) = R_{2n-1}(x)$ has no solutions for $n \ge 4$ (`fencepost.lean`,
rational squeeze $x^2 + \frac{x-1}{n-1} < y < x^2 + \frac{x}{n-1}$), killing
length pairs $(4,7), (5,9), (6,11), \dots$; and **gap-two even–even**
(`gap2.lean`): odd bases differing by 2 with even lengths never collide.
Polynomial square-squeezes only track when $(n-1) \mid (m-1)$.

## Files on this branch

- `lab/tree/R1.lean` — parent reduction; exact H3 statement.
- `lab/tree/R1.H3.R1.lean` — @galkatz373 normalization + 3-way split.
- `submission/Goormaghtigh.goormaghtigh_conjecture.R1.H3.R2.lean` — competing
  reduction with fencepost + gap-two exclusions discharged in `main`.
- `fencepost.lean`, `gap2.lean`, `gap2odd.lean` — the two exclusions.
- `jay-h3-fencepost-and-h2-filters.md` — derivation notes (verify before use).

Credits: @tatashbar (R1), @galkatz373 (R1.H3.R1), @JasonSandoz; theorem
guidance credit per repo convention where applicable.
