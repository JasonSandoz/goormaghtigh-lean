# Goormaghtigh.goormaghtigh_conjecture.R1.H1.R1.H1

**Status: PROVED** (by others, via the Left-to-Solve reduction
`R1.H1.R1` by @Oceanswave). This branch is a record/placeholder branch:
it mirrors one node of the Left-to-Solve reduction tree for the
Goormaghtigh conjecture and contains only files relevant to this node.
No work is needed here; see `plan.md`.

## The problem

The Goormaghtigh conjecture says the only integers with two repunit
representations in distinct bases (both of length at least 3) are

$$31 = R_3(5) = R_5(2), \qquad 8191 = R_3(90) = R_{13}(2),$$

where $R_n(b) = 1 + b + \dots + b^{n-1} = \dfrac{b^n-1}{b-1}$ is the
length-$n$ repunit in base $b$.

Reduction `R1` (@tatashbar) splits the conjecture by the length of the
second representation. This node sits under:

- `R1.H1` — the **odd-length** case: a length-3 repunit equals a
  repunit of odd length $n \ge 3$;
- `R1.H1.R1` — a further reduction of `R1.H1` by @Oceanswave into two
  hypotheses `H1` (this node, proved) and `H2` (open, 11 pts).

## Exact statement

The parent statement `R1.H1` is, in Lean form (with
`Goormaghtigh.repunit b n = (b^n - 1) / (b - 1)`):

```lean
∀ x y n : ℕ, 2 ≤ x → 2 ≤ y → x ≠ y → 3 ≤ n → Odd n →
  Goormaghtigh.repunit x 3 = Goormaghtigh.repunit y n →
  Goormaghtigh.repunit x 3 = 31 ∨ Goormaghtigh.repunit x 3 = 8191
```

The sibling hypothesis `R1.H1.R1.H2` (the open half of this reduction)
is:

```lean
∀ x y k : ℕ, 2 ≤ y → y < x →
  (x^2 + x + 1) * (y - 1) + 1 = y ^ (2 * k + 5) →
  x = 5 ∨ x = 90
```

**This node `R1.H1.R1.H1` is recorded on Left-to-Solve as PROVED in
implication form, with no step page linked**, so its exact Lean
statement was not available to transcribe when this branch was created
(2026-12-18, from the reduction-tree map in the main repo). In this
reduction pattern, the proved implication-form hypothesis is the glue
half of the reduction: it packages the implication from the sibling
hypothesis `H2` (together with the elementary case analysis — small
lengths, ordering of the bases, the known solutions) to the parent
statement `R1.H1`. That description is an inference from the reduction
shape, **not** a transcription of the exact statement; the authoritative
statement is the one in the `R1.H1.R1` reduction file on Left-to-Solve
(module `OMAReductions.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R1`
naming pattern). Anyone needing the exact form should read it there
rather than rely on this README.

## Theory and formulas

Writing the length-3 repunit out, the equation in `R1.H1` is

$$x^2 + x + 1 \;=\; R_n(y) \;=\; \frac{y^n-1}{y-1},
\qquad n \text{ odd},\ n \ge 3,$$

equivalently

$$(x^2+x+1)(y-1) + 1 \;=\; y^n. \tag{$\ast$}$$

The reduction `R1.H1.R1` separates the elementary content from the
Diophantine core:

- The **core** is the sibling `H2`: for odd $n \ge 5$ (written
  $n = 2k+5$) and $y < x$, equation $(\ast)$ forces $x \in \{5, 90\}$,
  i.e. $x^2+x+1 \in \{31, 8191\}$ — exactly the two known Goormaghtigh
  numbers, with $(x,y,n) = (5,2,5)$ and $(90,2,13)$.
- The **glue** (this node, proved) handles everything around the core:
  reducing the parent hypotheses ($x \ne y$, $n$ odd, $n \ge 3$, no
  ordering assumed) to the core's hypotheses ($y < x$, $n \ge 5$ odd),
  disposing of the boundary cases (e.g. $n = 3$, where
  $x^2+x+1 = y^2+y+1$ forces $x = y$, contradicting $x \ne y$; and the
  case $x < y$, where size bounds $R_n(y) > y^{n-1}$ against
  $x^2+x+1$ leave only finitely many small possibilities), and
  converting $x = 5 \lor x = 90$ back into
  $x^2+x+1 = 31 \lor x^2+x+1 = 8191$.

Useful identities: $4(x^2+x+1) = (2x+1)^2 + 3$ (Eisenstein norm form,
$x^2+x+1 = N_{\mathbb{Q}(\sqrt{-3})}(x - \omega)$), and
$R_n(y) \equiv n \pmod{y-1}$, so $(\ast)$ gives
$x^2+x+1 \equiv n \pmod{y-1}$-type congruence constraints used in the
elementary case analysis.

Because this hypothesis is already proved upstream, the remaining
content of `R1.H1.R1` is entirely the sibling `R1.H1.R1.H2`; work on
the odd-length case should target that branch (or the parallel
reduction `R1.H1.R2`), not this one.

## Credits

Reduction `R1.H1.R1` by @Oceanswave; parent reduction `R1` by
@tatashbar. Branch structure per JasonSandoz/goormaghtigh-lean
(main branch holds everything; each reduction branch holds only its
own files).
