# Goormaghtigh R1.H1.R1.H2 — the odd-exponent exponential equation

Branch: `Goormaghtigh.goormaghtigh_conjecture.R1.H1.R1.H2`
Status: **open** (11 points on Left to Solve). Reduction R1.H1.R1 by @Oceanswave;
sibling hypothesis R1.H1.R1.H1 is proved, this one is not.

## The problem

The Goormaghtigh conjecture says the only integers with two repunit
representations in distinct bases (lengths ≥ 3) are

$$31 = 11111_2 = 111_5, \qquad 8191 = 1111111111111_2 = 111_{90}.$$

Reduction R1 splits on the parity of the longer length; H1 is the odd-length
case $\mathrm{repunit}_3(x) = \mathrm{repunit}_n(y)$ with $n$ odd, i.e.
$x^2+x+1 = (y^n-1)/(y-1)$. Reduction R1.H1.R1 (@Oceanswave) further reduces
H1 to two hypotheses; H1 is proved and this branch is the remaining one, H2,
in which the equation has been cleared of denominators and the odd length
written $n = 2k+5$.

## Exact statement to prove (or disprove)

```lean
theorem OMA.solution :
    ∀ x y k : ℕ, 2 ≤ y → y < x →
      (x ^ 2 + x + 1) * (y - 1) + 1 = y ^ (2 * k + 5) →
      x = 5 ∨ x = 90 := by
  sorry
```

Equivalently, with $N = x^2+x+1$: $N(y-1) + 1$ is a pure power of $y$ with
odd exponent $2k+5 \ge 5$, and one must show $N \in \{31, 8191\}$.

The two solutions: $x=5$, $N=31$, $y=2$, $k=0$: $31\cdot 1 + 1 = 32 = 2^5$.
And $x=90$, $N=8191$, $y=2$, $k=4$: $8191\cdot 1 + 1 = 8192 = 2^{13}$.
Note both have $y=2$; the statement does not assume that, and ruling out
$y \ge 3$ is part of the work.

## Theory

Exponential Diophantine equation of Nagell–Ljunggren type. With $n = 2k+5$,

$$x^2 + x + 1 = \frac{y^n - 1}{y - 1} = 1 + y + y^2 + \dots + y^{n-1}.$$

- **Discriminant form.** $4(x^2+x+1) = (2x+1)^2 + 3$; with $X = 2x+1$,
  $X^2 + 3 = 4(y^n-1)/(y-1)$.
- **Eisenstein integers.** $x^2+x+1 = \mathrm{Norm}(x-\omega)$ in
  $\mathbb{Z}[\omega]$, $\omega = e^{2\pi i/3}$, a UFD. Prime divisors
  $p \mid x^2+x+1$ with $p \nmid 3x$ satisfy $p \equiv 1 \pmod 6$.
- **Zsigmondy.** $y^n-1$ ($n\ge5$ odd) has a primitive prime divisor
  $p \equiv 1 \pmod n$ apart from small exceptions; it divides $x^2+x+1$,
  forcing $p \equiv 1 \pmod 6$ and linking $n \bmod 6$ to the size of $x$.
- **Size.** $y^{n-1} < x^2+x+1 < (x+1)^2$, so $y^{(n-1)/2} \lesssim x$.
- **The $y=2$ slice** is Ramanujan–Nagell type: $x^2+x+2 = 2^{2k+5}$, i.e.
  $(2x+1)^2+7 = 2^{2k+7}$; only solutions $x=5$ ($2^5$), $x=90$ ($2^{13}$).

## Formulas

- Repunit: $R_n(y) = (y^n-1)/(y-1) = \sum_{i=0}^{n-1} y^i$.
- Equation: $(x^2+x+1)(y-1) + 1 = y^{2k+5}$.
- Solutions: $(x,y,k) = (5,2,0)$ giving $31$; $(90,2,4)$ giving $8191$.
- Norm form: $x^2+x+1 = \mathrm{Norm}_{\mathbb{Q}(\sqrt{-3})/\mathbb{Q}}(x-\omega)$.
- Prime divisors: $p \mid x^2+x+1,\ p \nmid 3x \Rightarrow p \equiv 1 \pmod 6$.

## Branch contents

Only files relevant to this reduction belong on this branch (plus README
and `plan.md`); `main` carries everything. See `plan.md`.

Credit: @JasonSandoz; theorem guidance Gemini (Google) Neon High.
