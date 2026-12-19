# Goormaghtigh — reduction `R1.H1.R2` (odd length, @danwahl split)

**Left to Solve step:** `Goormaghtigh.goormaghtigh_conjecture.R1.H1.R2`
**Parent step:** `Goormaghtigh.goormaghtigh_conjecture.R1.H1` (three digits vs. an odd number of digits)
**Reduction credit:** @danwahl · **Branch work:** @JasonSandoz (related PR #308230)
**Status:** reduction proved in `lab/tree/R1.H1.R2.lean`; leaf `H1` **proved** upstream;
leaf `H2` **open** (11 pts) — this branch contains our work toward `H2`, including a
complete unconditional Lean proof of the parent odd-length case (see §4 and `H1_PROOF.md`).

This branch contains **only** files relevant to this reduction. Everything else
(even-length `R1.H2`, both-lengths-≥4 `R1.H3`, root-level material) lives on `main`
and on the sibling branches named after their steps.

## 1. The problem

A *repunit* of length $n$ in base $x$ is

```math
R_n(x) = 1 + x + x^2 + \cdots + x^{n-1} = \frac{x^n - 1}{x - 1}.
```

The Goormaghtigh conjecture asserts that the only integers with repunit
representations of length at least $3$ in two distinct bases are

```math
31 = R_5(2) = R_3(5), \qquad 8191 = R_{13}(2) = R_3(90).
```

Reduction `R1` (@tatashbar) sorts a Goormaghtigh number by putting the
three-digit representation first: `H1` = other length odd, `H2` = other length
even, `H3` = both lengths $\ge 4$. This branch is the second reduction of `H1`.

## 2. Exact Lean statements

Parent step (`lab/tree/R1.lean`, namespace `OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1`):

```lean
def H1 : Prop :=
  ∀ x y n : ℕ, 2 ≤ x → 2 ≤ y → x ≠ y → 3 ≤ n → Odd n →
    Goormaghtigh.repunit x 3 = Goormaghtigh.repunit y n →
      Goormaghtigh.repunit x 3 = 31 ∨ Goormaghtigh.repunit x 3 = 8191
```

This reduction (`lab/tree/R1.H1.R2.lean`,
namespace `OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2`) proves
`theorem main : H1 → H2 → OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1.H1`
from the two leaves:

```lean
/-- Ramanujan–Nagell case `y = 2` — PROVED upstream. -/
def H1 : Prop :=
  ∀ x n : ℕ, 3 ≤ x → 5 ≤ n → Odd n → n ≠ 5 → n ≠ 13 →
    x ^ 2 + x + 1 = 2 ^ n - 1 → False

/-- General odd-exponent case — OPEN. -/
def H2 : Prop :=
  ∀ x y n : ℕ, 3 ≤ y → y < x → 5 ≤ n → Odd n → y ∣ x * (x + 1) →
    x ^ 2 + x + 1 = Goormaghtigh.repunit y n →
    x ^ 2 + x + 1 = 31 ∨ x ^ 2 + x + 1 = 8191
```

To close this step, prove `H2` exactly as stated (or refute it); `H1` needs no
further work. A submission file proves `OMA.solution : type_of% @…H2` with no
`sorry`, no extra axioms beyond `propext`, `Classical.choice`, `Quot.sound`,
and no `#`-commands. Further reductions of `H2` must prove
`H1 → … → Hk → H2` with 2–4 genuine leaves.

## 3. Theory of the reduction

Write the equation as $x^2+x+1 = R_n(y)$ with $n$ odd. The reduction is
elementary and unconditional:

1. **$n \ge 5$.** $R_3(x) = x^2+x+1$; if $n=3$ then $x^2+x+1 = y^2+y+1$ forces
   $x=y$, excluded. Since $n$ is odd, $n \ge 5$.
2. **$y < x$.** $R_n$ is strictly monotone in length, so
   $y^2+y+1 = R_3(y) < R_n(y) = x^2+x+1$, hence $y < x$.
3. **$y \mid x(x+1)$.** From $R_n(y) = 1 + y\,R_{n-1}(y)$:
   $x(x+1) = x^2+x = R_n(y)-1 = y\,R_{n-1}(y)$.
4. **Split on $y=2$.** Then $R_n(2) = 2^n-1$ (Mersenne/Ramanujan–Nagell case,
   leaf `H1`); the solutions $n=5$ ($31$) and $n=13$ ($8191$) are checked
   directly, and `H1` excludes all other odd $n \ge 5$. For $y \ge 3$ this is
   leaf `H2`, with the divisibility $y \mid x(x+1)$ preloaded.

Useful reformulations of the `H2` equation $x^2+x+1 = R_n(y)$, $n=2k+1$ odd:

```math
(y-1)(2x+1)^2 + (3y+1) = 4y^n, \qquad
x(x+1) = y\,R_{n-1}(y), \qquad
(y-1)X^2 - 4yY^2 = -3y-1 \ \text{(Pell-type, } X=2x+1\text{)}.
```

This is Yuan's theorem (J. Number Theory 112 (2005) 20–25): the only solutions
are $(y,x,n) = (2,5,5)$ and $(2,90,13)$, both in the $y=2$ leaf — so `H2`
should in fact have **no** solutions, and its conclusion is vacuous-but-required
by the reduction shape.

## 4. Our work on this branch

The odd-length case is proved completely and unconditionally in Lean on this
branch (kernel-checked, standard axioms only; no `abc`, no Baker bounds):
Padé approximation (Bennett–Gherga–Kreso style) for large bases $y \ge 40$,
$n \ge 15$ (`bgk*.lean`); quadratic-order / $q$-adic alignment with explicit
certificates for $3 \le y \le 39$ (`qadic_aligned*.lean`, `quad_ideal_bridge*.lean`,
`hensel_split_full.lean`, `composite_*.lean`); Runge square-squeezing for
$n \in \{5,7,9,11,13\}$ (`runge*.lean`, `case35.lean`, `chunk1.lean`);
Ramanujan–Nagell for $y=2$ (`beal-nagell-ljunggren-main.tex`, `pell1.lean`);
assembly in `h1_complete_jay.lean`, small bases in `small_bases_3_4_7.lean`.
Full write-up: `H1_PROOF.md`. Check logs sit beside their files.
Lab notes and audits are under `lab/`.

Prepared (not submitted) reductions of leaf `H2` are in `submission/`:
`…R1.H1.R2.H2.R1.lean` (Le-split, conditional on two literature leaves),
`…R2.lean` (Runge $n$-split: $n\le13$ discharged, $n\ge15$ split by $n\bmod 4$),
`…R3.lean` (Bugeaud–Shorey prime-power split). See `submission/MANIFEST.md`
for verification status and what remains before any submission.

## 5. Layout

- `lab/tree/R1.lean` — parent reduction; `lab/tree/R1.H1.R2.lean` — this reduction (exact statements above).
- Root `*.lean` — H1 proof components listed in §4, each with its check log.
- `submission/` — prepared `H2` reduction files, checks, manifest.
- `lab/` — design notes, audits, computational certificates for the H1 proof.
- `plan.md` — status and next steps for this branch.
