# Goormaghtigh R1.H1.R2.H1 — the Ramanujan–Nagell case (PROVED)

Branch: `Goormaghtigh.goormaghtigh_conjecture.R1.H1.R2.H1`
Status on Left to Solve: **proved** (hypothesis H1 of reduction R1.H1.R2, by @danwahl's reduction; proof credited in repo audit to @mjkang-estrella). This branch contains only material relevant to this leaf; everything else lives on `main`.

## The problem

The Goormaghtigh conjecture says the only integers with two repunit
representations in distinct bases (length ≥ 3) are 31 and 8191:

$$31 = R_3(5) = R_5(2), \qquad 8191 = R_3(90) = R_{13}(2),$$

where $R_k(b) = 1 + b + \dots + b^{k-1} = (b^k-1)/(b-1)$.

Reduction R1 splits on the lengths; **H1** is the 3-digit vs odd-length case
$R_3(x) = R_n(y)$ with $n$ odd. Reduction R1.H1.R2 (@danwahl) further splits
off the smallest possible base $y = 2$. Since $R_n(2) = 2^n - 1$ (a Mersenne
number) and $R_3(x) = x^2 + x + 1$, this leaf is the equation

$$x^2 + x + 1 = 2^n - 1, \qquad n \text{ odd},\ n \ge 5.$$

The two known solutions are exactly $n = 5$ ($x = 5$, value 31) and $n = 13$
($x = 90$, value 8191). This hypothesis asserts there are no others.

## Exact Lean statement

As defined in `lab/tree/R1.H1.R2.lean` (namespace
`OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2`), the statement to
prove (it is already proved upstream; a disproof would exhibit a
counterexample) is:

```lean
/-- Ramanujan-Nagell case `y = 2`: `x^2 + x + 1 = 2^n - 1` with `5 ≤ n` odd, `n ≠ 5`, `n ≠ 13`. -/
def H1 : Prop :=
  ∀ x n : ℕ, 3 ≤ x → 5 ≤ n → Odd n → n ≠ 5 → n ≠ 13 →
    x ^ 2 + x + 1 = 2 ^ n - 1 → False
```

The parent reduction's `main : H1 → H2 → R1.H1` stitches this leaf back in:
$y = 2$ with $n = 5$ gives 31, $n = 13$ gives 8191, and every other odd
$n \ge 5$ is killed by H1.

## Theory

This is a Ramanujan–Nagell-flavoured exponential Diophantine equation: a
quadratic polynomial value equal to one less than a power of 2. Completing
the square,

$$4(x^2 + x + 1) = (2x+1)^2 + 3 = 2^{n+2} - 4,
\qquad\text{i.e.}\qquad 2^{n+2} - (2x+1)^2 = 7,$$

so with $u = 2x+1$ the equation is the classical **Ramanujan–Nagell
equation**

$$2^{m} - 7 = u^2, \qquad m = n + 2,$$

whose complete solution (Nagell, 1948) is $m \in \{3, 4, 5, 7, 15\}$,
$u \in \{1, 3, 5, 11, 181\}$. Imposing $u = 2x+1$ with $x \ge 3$ and $n = m-2$
odd, $n \ge 5$, leaves only $m = 7$ ($n = 5$, $x = 5$) and $m = 15$
($n = 13$, $x = 90$) — precisely the two excluded cases. Hence H1.

Standard proof ingredients for Ramanujan–Nagell: factorisation in
$\mathbb{Q}(\sqrt{-7})$ (class number 1, so $\mathbb{Z}[(1+\sqrt{-7})/2]$ is a
UFD),

$$\frac{u + \sqrt{-7}}{2} \cdot \frac{u - \sqrt{-7}}{2} = 2^{m-2},$$

forcing each factor to be, up to a unit ($\pm 1$), a power of the prime
above 2, i.e. $(1 \pm \sqrt{-7})/2$ raised to the $(m-2)$-nd power; comparing
$\sqrt{-7}$-coefficients gives an exponential congruence solved by elementary
2-adic / modulo arguments (only finitely many $m$ survive).

Equivalent formulations useful in Lean:

- $x(x+1) = 2^n - 2 = 2(2^{n-1} - 1)$, with $\gcd(x, x+1) = 1$, so each of
  $x, x+1$ is of the form $2^a \cdot s$ with the odd parts multiplying to
  $2^{n-1} - 1$; since exactly one of $x, x+1$ is even, one factor is a power
  of 2 times an odd divisor of the Mersenne number $2^{n-1}-1$.
- Catalan/Mihăilescu-type bounds and lower bounds for linear forms in
  logarithms (Baker) also finitise the equation, but the
  $\mathbb{Q}(\sqrt{-7})$ argument is sharp and elementary.

## Formulas

- $R_3(x) = x^2 + x + 1$, $\quad R_n(2) = 2^n - 1$.
- $x^2 + x + 1 = 2^n - 1 \iff 2^{n+2} - (2x+1)^2 = 7$ (Ramanujan–Nagell with $m = n+2$, $u = 2x+1$).
- Solutions: $(x, n) = (5, 5) \Rightarrow 31$; $(x, n) = (90, 13) \Rightarrow 8191$.
- Norm form: $N\!\left(\frac{u + \sqrt{-7}}{2}\right) = \frac{u^2 + 7}{4} = 2^{m-2}$.

## Contents of this branch

- `lab/tree/R1.H1.R2.lean` — parent reduction (@danwahl) defining H1 exactly
  as above and proving `H1 → H2 → R1.H1`. This is the only proof file
  relevant to this leaf; the H1 proof itself is upstream on Left to Solve
  (repo audit `lab/trackC-bridge-design.md` on `main` records it as
  `proofs-R1.H1.R2.H1.lean`, 484 lines, @mjkang-estrella, covering exactly
  this edge — it is not vendored in this repo).
- `README.md` — this file.
- `plan.md` — plan/status for this leaf (marked proved).

Credit: reduction @danwahl; H1 proof @mjkang-estrella (per repo audit);
theorem guidance Gemini (Google) Neon High where derived from repo work.
