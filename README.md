# Goormaghtigh.goormaghtigh_conjecture (root)

Branch for the root Left-to-Solve step:
<https://lefttosolve.com/p/Goormaghtigh.goormaghtigh_conjecture>
Open, 63 points, difficulty 93/100. This branch contains only
root-relevant files: this README, `plan.md`, and `lab/tree/R1.lean`
(the R1 reduction). All work lives on `main`; each tree node has its
own branch named after its step.

## The problem

A **Goormaghtigh number** is an integer with two different representations
as a repunit (a string of 1's) in integer bases, both of length at least 3:

$$N = \frac{a^m-1}{a-1} = \frac{b^n-1}{b-1}, \qquad a\ne b,\ a,b\ge 2,\ m,n>2.$$

The only known examples are

$$31 = 111_5 = 11111_2, \qquad 8191 = 111_{90} = 1111111111111_2$$

($31 = 5^2+5+1 = 2^5-1$, $8191 = 90^2+90+1 = 2^{13}-1$).
The conjecture: there are no others.

## Exact Lean statement to prove (or disprove)

```lean
import FormalConjectures.Wikipedia.Goormaghtigh

theorem goormaghtigh_conjecture (N : ℕ) (hN : IsGoormaghtighNumber N) :
    N = 31 ∨ N = 8191
```

Left-to-Solve form: prove
`OMA.solution : type_of% @Goormaghtigh.goormaghtigh_conjecture`
(no `sorry`, axioms ⊆ {propext, Classical.choice, Quot.sound},
no `native_decide`), or refute it as
`OMA.disproof : ¬ (type_of% @Goormaghtigh.goormaghtigh_conjecture)`.
`Goormaghtigh.repunit x n = 1 + x + … + x^(n-1) = (x^n-1)/(x-1)`;
a 3-digit repunit is $x^2+x+1$.

## Theory: the R1 reduction

Putting a shortest representation first, every Goormaghtigh number is in
exactly one case (reduction **R1** by @tatashbar, formalized in
`lab/tree/R1.lean` as `main : H1 → H2 → H3 → goormaghtigh_conjecture`):

- **H1** — 3 digits vs odd length $n\ge3$:
  $x^2+x+1 = (y^n-1)/(y-1)$, $n$ odd. (Yuan 2005 mathematically.)
- **H2** — 3 digits vs even length $n=2t$:
  $x^2+x+1 = R_{2t}(y) = (y^{2t}-1)/(y-1)$. Parity forces $y$ even. Open.
- **H3** — both lengths $\ge4$:
  $(x^m-1)/(x-1) = (y^n-1)/(y-1)$, $m,n\ge4$. Open.

Useful formulas: $d\mid n \Rightarrow R_d(y)\mid R_n(y)$;
$(y-1)R_n(y)=y^n-1$; for H2, $(y-1)(x^2+x+1)=y^{2t}-1$, and with
$D=y-1$, $N=3y+1$, $X=2x+1$: $(2y^t)^2-DX^2=N$.

Proving H1, H2, H3 (each its own branch/step, with sub-reductions)
closes the root. See `plan.md`.
