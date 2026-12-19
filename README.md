# The Goormaghtigh Conjecture — main branch (everything)

This is the **main** branch: it contains *all* work in this repository
(H1 odd-length case, H2 even-length case, lab notes, submissions).
Every other branch contains only the files relevant to one node of the
[Left to Solve](https://lefttosolve.com/p/Goormaghtigh.goormaghtigh_conjecture#reductions)
reduction tree, plus its own `README.md` and `plan.md`. Branch names match
the Left-to-Solve step names exactly. The previous H2-focused README is
preserved as `README_H2.md`.

## The problem

A **Goormaghtigh number** is an integer with two different representations
as a repunit (a string of 1's) in integer bases, both of length at least 3:

$$N = \frac{a^m-1}{a-1} = \frac{b^n-1}{b-1}, \qquad a\ne b,\ a,b\ge 2,\ m,n>2.$$

The only known examples are

$$31 = 111_5 = 11111_2, \qquad 8191 = 111_{90} = 1111111111111_2$$

(i.e. $31 = 5^2+5+1 = 2^5-1$ and $8191 = 90^2+90+1 = 2^{13}-1$).
The **Goormaghtigh conjecture** says there are no others. It is open
(Left to Solve: 63 points, difficulty 93/100).

## Exact Lean statement (root target)

From `FormalConjectures.Wikipedia.Goormaghtigh` (formal-conjectures):

```lean
import FormalConjectures.Wikipedia.Goormaghtigh

theorem goormaghtigh_conjecture (N : ℕ) (hN : IsGoormaghtighNumber N) :
    N = 31 ∨ N = 8191
```

On Left to Solve this is proved as `OMA.solution : type_of% @Goormaghtigh.goormaghtigh_conjecture`
(no `sorry`, no extra axioms, no `native_decide`), or refuted as
`OMA.disproof : ¬ (type_of% @Goormaghtigh.goormaghtigh_conjecture)`.
Here `Goormaghtigh.repunit x n = (x^n - 1) / (x - 1) = 1 + x + … + x^(n-1)`,
so a 3-digit repunit is $x^2+x+1$.

## Reduction tree (R1, @tatashbar)

Any Goormaghtigh number, putting a shortest representation first, falls in
exactly one of three cases — the hypotheses of reduction **R1**
(`lab/tree/R1.lean` proves `H1 → H2 → H3 → goormaghtigh_conjecture`):

- **H1** (odd): `repunit x 3 = repunit y n`, `n` odd, `n ≥ 3` — the theorem of
  Yuan (2005) mathematically; formalization in progress here.
  $$x^2+x+1 = \frac{y^n-1}{y-1},\quad n \text{ odd}$$
- **H2** (even): `repunit x 3 = repunit y n`, `n` even, `n = 2t` — open.
  Parity forces $y$ even:
  $$x^2+x+1 = R_{2t}(y) = \frac{y^{2t}-1}{y-1}$$
- **H3**: both lengths ≥ 4 — open.
  $$\frac{x^m-1}{x-1} = \frac{y^n-1}{y-1},\quad m,n \ge 4$$

Each of H1/H2/H3 has further Left-to-Solve reductions (R1.H1.R1/R2,
R1.H2.R1/R2, R1.H3.R1/R2/R3) with leaf hypotheses; see the branch index
below and `plan.md` for status. Three leaves are already proved on the
site (R1.H1.R1.H1, R1.H1.R2.H1, R1.H2.R2.H1); twelve leaves are open.

## Theory and formulas used in this repo

- **Repunit algebra:** $R_n(y) = 1+y+\dots+y^{n-1}$; $d \mid n \Rightarrow R_d(y) \mid R_n(y)$;
  $(y-1)R_n(y) = y^n-1$. For H2: $(y-1)(x^2+x+1) = y^{2t}-1$.
- **Norm form (H2):** with $D=y-1$, $N=3y+1$, $X=2x+1$:
  $(2y^t)^2 - D X^2 = N$, i.e. in $K=\mathbb{Q}(\sqrt D)$,
  $a_1 = X\sqrt D + 2y^t$, $b_1 = X\sqrt D - 2y^t$, $a_1b_1 = -N$,
  $a_1-b_1 = 4y^t$, $z_1 = a_1/b_1$.
- **Spectral tail (H2, 2026-12-18):** the q=7/4 cyclic spectral inequality
  (openai/math, via Tariolle) applied to $z_1$ gives $t \le 22$ for
  $4\mid y$, $y>2000$ ($t\le 21$ for $\log y \ge 8.2$), conditional only on
  the upstream global inequality `hg : Global Shape.Local`. This turns the
  H2 tail into finitely many fixed-$t$ curves $C_t : x^2+x+1 = R_{2t}(y)$
  (genus $t-1$).
- **Local methods:** Jacobi-symbol / quadratic-reciprocity locks, Eisenstein
  inert-prime locks, Nagell-type ladders, Chabauty for small $t$,
  cyclotomic cuts for composite $t$.

## Branch index

All branches are named `Goormaghtigh.goormaghtigh_conjecture` + suffix:

| Suffix | Node | Status |
|---|---|---|
| *(root)* | whole conjecture | open, 63 pts |
| `.R1` | reduction H1+H2+H3 ⇒ root | proved (reduction) |
| `.R1.H1` | 3 digits vs odd length | open, 22 pts |
| `.R1.H1.R1`, `.R1.H1.R2` | H1 reductions | 1 leaf proved each |
| `.R1.H2` | 3 digits vs even length | open, 22 pts |
| `.R1.H2.R1`, `.R1.H2.R2` | H2 reductions | R2.H1 proved |
| `.R1.H3` | both lengths ≥ 4 | open, 22 pts |
| `.R1.H3.R1/.R2/.R3` | H3 reductions | all leaves open |
| `….H1/.H2/.H3` leaves | leaf hypotheses | 3 proved, 12 open |

## Conventions

- Lean files import only the libraries they need — never wholesale
  `import Mathlib` when specific modules suffice (faster checks).
- Lean checks are serialized: never two at once (upstream closure builds
  may run up to 3-wide).
- Credit: @JasonSandoz; theorem guidance Gemini (Google) Neon High;
  spectral material OpenAI (openai/math) via Tariolle.

See `plan.md` for current status and next steps.
