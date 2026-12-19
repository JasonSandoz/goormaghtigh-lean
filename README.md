# Goormaghtigh `R1.H1.R2.H2` — odd length ≥ 5, small base ≥ 3

Branch of `JasonSandoz/goormaghtigh-lean` mirroring the Left to Solve step
`Goormaghtigh.goormaghtigh_conjecture.R1.H1.R2.H2` (open, 11 points).
This branch contains only files relevant to this step; `main` holds everything.

## The problem

A Goormaghtigh number has repunit representations of length ≥ 3 in two
distinct bases; the only known examples are $31$ and $8191$. Reduction R1
splits off the case where one representation has length 3:
$x^2+x+1 = R_n(y)$ where $R_n(y) = 1+y+\dots+y^{n-1} = (y^n-1)/(y-1)$.
H1 is $n$ odd; reduction R1.H1.R2 (@danwahl) proves $n\ge5$, $y<x$, and
$y \mid x(x+1)$, then splits off $y=2$ (Ramanujan–Nagell, H1, proved).
**This step H2 is the remaining case $y \ge 3$.** Note both known solutions
have $y=2$, so here the conclusion is expected to hold vacuously — no
solution with $y\ge3$ should exist.

## Exact statement to prove (or disprove)

From `lab/tree/R1.H1.R2.lean`, namespace
`OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2`:

```lean
def H2 : Prop :=
  ∀ x y n : ℕ, 3 ≤ y → y < x → 5 ≤ n → Odd n → y ∣ x * (x + 1) →
    x ^ 2 + x + 1 = Goormaghtigh.repunit y n →
    x ^ 2 + x + 1 = 31 ∨ x ^ 2 + x + 1 = 8191
```

with `Goormaghtigh.repunit y n = ∑ i ∈ Finset.range n, y ^ i`.
A submission proves exactly this (no `sorry`, axioms ⊆
{`propext`, `Classical.choice`, `Quot.sound`}), or refutes it by exhibiting
$x,y,n$ satisfying the hypotheses with $x^2+x+1 \notin \{31, 8191\}$.

## Theory and formulas

Core equation and identities:

$$x^2+x+1 = R_n(y), \qquad (y-1)(x^2+x+1) + 1 = y^n, \qquad
x(x+1) = y\,R_{n-1}(y).$$

Pell-type form (complete the square), with $n = 2m+1$:

$$(y-1)(2x+1)^2 + (3y+1) = 4y^{2m+1}, \qquad
4(x^2+x+1) = (2x+1)^2 + 3.$$

Attack routes represented in this branch:

- **Padé / Bennett–Gherga–Kreso (`bgk*.lean`)**: for $y \ge 40$, $n \ge 15$,
  Padé approximation yields a nonzero integer divisible by a large power
  of 2 but too small in absolute value to exist.
- **Quadratic order + $q$-adic alignment (`composite_certs.lean`,
  `qadic_aligned*.lean`, `quad_ideal_bridge*.lean`, `hensel_split_full.lean`)**:
  for $3 \le y \le 39$ the equation moves into $\mathcal O_y$; class-group
  order and explicit certificates eliminate each base.
- **Runge square-squeezing (`runge1/2.lean`, `case35.lean`, `chunk1.lean`)**:
  fixed small lengths $n \in \{5,7,9,11,13\}$: squeeze $x^2+x+1$ between
  consecutive squares of polynomials in $y$.
- **Le-type gcd constraints (`pell1.lean`, submission File 2)**: literature
  (Le 2002) gives $1 < \gcd(x,y)$ and $y \nmid x$; elementarily,
  $y \mid x(x+1)$ with $\gcd(x,x+1)=1$ forces a Pell descent.
- **Sieves (`jacobi205/257.lean`, `badprime.lean`, `small_bases_3_4_7.lean`)**:
  Jacobi-symbol/residue filters thinning $(y,n)$ classes.
- **abc finiteness (`abc-nat1.lean`, `abc2.lean`)**: conditional bound only —
  gives finiteness, not the classification; excluded from submissions.

## Layout

- `h1_complete_jay.lean` — claimed complete unconditional closure of parent
  H1 stitching Tracks A/B/C (see `plan.md` for status caveats).
- `H1_proof_paper.md` — write-up of the claimed H1 proof.
- `submission/…R1.H1.R2.H2.R{1,2,3}.lean` — prepared reduction packages
  targeting this step; `submission/MANIFEST.md` documents them.
- `lab/tree/R1.H1.R2.lean` — exact reduction statement (above).
- `research-record.md`, `lab/*audit*.md` — lab record and audits.
- `plan.md` — status and next steps.

Credits: @JasonSandoz; Gemini (Google) Neon High — theorem guidance;
reduction R1.H1.R2 by @danwahl.
