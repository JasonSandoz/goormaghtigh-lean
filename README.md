# Goormaghtigh — step `R1.H2.R2.H1` (PROVED)

Branch: `Goormaghtigh.goormaghtigh_conjecture.R1.H2.R2.H1`
Left to Solve: https://lefttosolve.com/p/Goormaghtigh.goormaghtigh_conjecture.R1.H2.R2.H1

This branch contains **only** the files relevant to this step.
Everything (all branches' work) lives on `main`.

## The problem

The Goormaghtigh conjecture: the only integers with two repunit
representations in distinct bases, each of length at least 3, are
$31 = R_3(5) = R_5(2)$ and $8191 = R_3(90) = R_{13}(2)$, where
$R_n(y) = 1 + y + \dots + y^{n-1}$.

This step is the $n = 4$ leaf of reduction `R1.H2.R2` (@danwahl) of the
even-length case `R1.H2`: a 3-digit repunit equal to a 4-digit repunit,
$$x^2 + x + 1 = R_4(y) = y^3 + y^2 + y + 1,$$
with the reduction having already forced $4 \le y < x$ and $y$ even
(parity kills odd $y$; $y = 2$ is killed for every even length by
$(2^{k+1}-(2x+1))(2^{k+1}+(2x+1)) = 7$).

**Status: PROVED** on Left to Solve. The conclusion
$x^2+x+1 \in \{31, 8191\}$ holds vacuously: the equation has no
solutions at all.

## Exact statement (Lean 4)

Defined in `lab/tree/R1.H2.R2.lean`, namespace
`OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H2_R2`:

```lean
/-- Quartic/elliptic case `n = 4`: `x^2 + x = y^3 + y^2 + y` with `4 ≤ y < x` and `Even y`. -/
def H1 : Prop :=
  ∀ x y : ℕ, 4 ≤ y → Even y → y < x → x ^ 2 + x = y ^ 3 + y ^ 2 + y →
    x ^ 2 + x + 1 = 31 ∨ x ^ 2 + x + 1 = 8191
```

Submission form (`lab/tree/proofs-R1.H2.R2.H1.lean`):

```lean
theorem OMA.solution : OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H2_R2.H1
```

Standalone stronger form (`h2_r2_h1.lean`, namespace
`GoormaghtighH2R2H1`): the hypotheses $4 \le y$ and `Even y` are
unnecessary —

```lean
theorem no_sol_t2 {x y : ℕ} (hy : 1 ≤ y) (hxy : y < x)
    (heq : x ^ 2 + x = y ^ 3 + y ^ 2 + y) : False

theorem H1 :
    ∀ x y : ℕ, 4 ≤ y → Even y → y < x → x ^ 2 + x = y ^ 3 + y ^ 2 + y →
      x ^ 2 + x + 1 = 31 ∨ x ^ 2 + x + 1 = 8191
```

No `sorry`, no `native_decide`; axioms only `propext`,
`Classical.choice`, `Quot.sound` (`#print axioms H1` in the file).

## Theory and formulas

Subtract the common part of $x^2+x = y^3+y^2+y$ to factor:

$$(x-y)(x+y+1) = y^3.$$

The two factors differ by $2y+1$, which is coprime to $y$
($\gcd(y, 2y+1) = 1$), hence the factors are coprime to each other.
A coprime factorisation of a cube forces each factor to be a cube:

$$x - y = u^3, \qquad x + y + 1 = v^3, \qquad y = uv, \qquad u < v.$$

Subtracting, the cube gap is exactly

$$v^3 - u^3 = 2y + 1 = 2uv + 1.$$

But $v \ge u+1$ makes the gap too big:
$v^3 - u^3 = (v-u)(u^2+uv+v^2) \ge u^2+uv+v^2 \ge 3uv > 2uv+1$
for $uv = y \ge 1$ (using $u^2+v^2 \ge 2uv$). Contradiction — no
solutions in $\mathbb{N}$ with $1 \le y < x$, so in particular none
with $4 \le y$ even. (Equivalently, this is the $t = 2$ curve
$x^2+x+1 = R_{2t}(y)$ dying elementarily, no elliptic-curve machinery
needed despite the "quartic/elliptic" label.)

## Files on this branch

| File | Contents |
|---|---|
| `lab/tree/R1.H2.R2.lean` | Parent reduction; defines this step `H1` exactly |
| `lab/tree/proofs-R1.H2.R2.H1.lean` | Accepted proof (`OMA.solution`) |
| `h2_r2_h1.lean` | Standalone closure, stronger form, self-contained cube lemma |
| `README.md`, `plan.md` | This file; status and next steps |

Credits: parent reduction @danwahl.
