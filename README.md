# Goormaghtigh — reduction `R1.H2.R2` (@danwahl)

Branch: `Goormaghtigh.goormaghtigh_conjecture.R1.H2.R2`
Left to Solve: https://lefttosolve.com/p/Goormaghtigh.goormaghtigh_conjecture.R1.H2.R2

This branch contains **only** the files relevant to this reduction node.
Everything (all branches' work) lives on `main`.

## The problem

The Goormaghtigh conjecture: the only integers with two repunit
representations in distinct bases, each of length at least 3, are
$31 = R_3(5) = R_5(2)$ and $8191 = R_3(90) = R_{13}(2)$, where
$R_n(y) = 1 + y + \dots + y^{n-1} = \dfrac{y^n-1}{y-1}$.

Reduction `R1` (@tatashbar) splits on the lengths. This node is the
second reduction (`R2`, by @danwahl) of hypothesis `R1.H2`, the
**even-length case**: a 3-digit repunit equals an even-length repunit.

## Exact statements (Lean 4)

Parent step `R1.H2` (defined in `lab/tree/R1.lean`):

```lean
def H2 : Prop :=
  ∀ x y n : ℕ, 2 ≤ x → 2 ≤ y → x ≠ y → 3 ≤ n → Even n →
    Goormaghtigh.repunit x 3 = Goormaghtigh.repunit y n →
      Goormaghtigh.repunit x 3 = 31 ∨ Goormaghtigh.repunit x 3 = 8191
```

This reduction (`lab/tree/R1.H2.R2.lean`, namespace
`OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H2_R2`) proves
unconditionally that any solution must satisfy $4 \le y < x$, $y$ even,
$n \ge 4$ even, and $y \mid x(x+1)$, and splits the remainder into:

```lean
/-- Quartic/elliptic case `n = 4`: `x^2 + x = y^3 + y^2 + y` with `4 ≤ y < x` and `Even y`. -/
def H1 : Prop :=
  ∀ x y : ℕ, 4 ≤ y → Even y → y < x → x ^ 2 + x = y ^ 3 + y ^ 2 + y →
    x ^ 2 + x + 1 = 31 ∨ x ^ 2 + x + 1 = 8191

/-- Higher even-exponent case `6 ≤ n` (`Even n`), `4 ≤ y < x`, `Even y`, `y ∣ x * (x + 1)`. -/
def H2 : Prop :=
  ∀ x y n : ℕ, 4 ≤ y → Even y → y < x → 6 ≤ n → Even n → y ∣ x * (x + 1) →
    x ^ 2 + x + 1 = Goormaghtigh.repunit y n →
    x ^ 2 + x + 1 = 31 ∨ x ^ 2 + x + 1 = 8191

theorem main : H1 → H2 → OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1.H2
```

Status: `H1` is **proved** (see below); `H2` is **open** (11 points on
Left to Solve). Proving `H2` therefore closes `R1.H2` via this route.

## Theory and formulas

Write the equation as

$$x^2 + x + 1 = R_n(y), \qquad n \text{ even},\ n \ge 4.$$

The reduction eliminates everything except $4 \le y < x$, $y$ even:

1. **Parity.** $x^2+x+1$ is always odd ($x(x+1)$ is even). If $y$ is odd,
   $R_n(y) \equiv n \pmod 2 \equiv 0$, contradiction. Hence $y$ is even.
2. **Base $y = 2$ eliminated for all even $n = 2k \ge 4$.**
   $x^2+x+1 = 2^{2k}-1$ gives $(2x+1)^2 + 7 = (2^{k+1})^2$, i.e.
   $$(2^{k+1} - (2x+1))\,(2^{k+1} + (2x+1)) = 7,$$
   impossible since the second factor is $\ge 13 > 7$. Hence $y \ge 4$.
3. **Ordering and divisibility.** $R_3(y) < R_n(y)$ forces $y < x$, and
   $R_n(y) = 1 + y\,R_{n-1}(y)$ gives $x(x+1) = y\,R_{n-1}(y)$, so
   $y \mid x(x+1)$.

The split is then $n = 4$ versus $n \ge 6$:

- **`H1` ($n = 4$, proved):** $x^2+x = y^3+y^2+y$ factors as
  $(x-y)(x+y+1) = y^3$ with coprime factors (difference $2y+1$, coprime
  to $y$), so both factors are cubes $u^3 < v^3$ with $y = uv$ and
  $v^3 - u^3 = 2y+1 = 2uv+1$ — but the cube gap is too large.
  In fact there are no solutions at all with $1 \le y < x$; the
  hypotheses $4 \le y$ and `Even y` are not needed.
  Proof: `lab/tree/proofs-R1.H2.R2.H1.lean` (submission form) and
  `h2_r2_h1.lean` (standalone, zero `sorry`/`nlinarith`).
- **`H2` ($n \ge 6$ even, open):** with $n = 2t$, $t \ge 3$, this is
  $x^2+x+1 = R_{2t}(y)$, $4 \le y < x$, $y$ even, $y \mid x(x+1)$.
  This is the live frontier of the whole `R1.H2` programme; the bulk
  of the work (congruence kills, spectral tail bound $t \le 22$ on
  $4 \mid y$, finite curves) lives on `main` and the `R1.H2` /
  `R1.H2.R2.H2` branches, not here.

## Files on this branch

| File | Contents |
|---|---|
| `lab/tree/R1.lean` | Parent reduction; defines `R1.H2` exactly |
| `lab/tree/R1.H2.R2.lean` | This reduction: `H1`, `H2`, `main : H1 → H2 → R1.H2` |
| `lab/tree/proofs-R1.H2.R2.H1.lean` | Accepted proof of child `H1` |
| `h2_r2_h1.lean` | Standalone closure of `H1` (stronger hypotheses) |
| `README.md`, `plan.md` | This file; status and next steps |

Credits: reduction @danwahl; parent reduction @tatashbar.
