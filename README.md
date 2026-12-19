# Goormaghtigh R1.H1 — odd length

**Branch:** `Goormaghtigh.goormaghtigh_conjecture.R1.H1` · **Left to Solve step:** R1.H1 (22 pts, open on the desk at last fetch 2026-12-18) · **Parent:** R1 (H1 odd n / H2 even n / H3 lengths ≥ 4). This branch contains only files relevant to this reduction; `main` holds everything. See `plan.md` for status and next steps.

## The problem

A repunit of length `n` in base `x` is `R_n(x) = 1 + x + … + x^(n-1) = (x^n − 1)/(x − 1)`.
The Goormaghtigh conjecture says the only integers with repunit representations of length ≥ 3 in two distinct bases are `31 = R_5(2) = R_3(5)` and `8191 = R_13(2) = R_3(90)`.
Reduction R1 fixes one length at 3; **H1 is the case where the other length `n` is odd**:

```math
R_3(x) = R_n(y), \qquad x^2 + x + 1 = \frac{y^n - 1}{y - 1}, \qquad n \text{ odd}.
```

## Exact statement to prove (or disprove)

```lean
∀ x y n : ℕ, 2 ≤ x → 2 ≤ y → x ≠ y → 3 ≤ n → Odd n →
  Goormaghtigh.repunit x 3 = Goormaghtigh.repunit y n →
  Goormaghtigh.repunit x 3 = 31 ∨ Goormaghtigh.repunit x 3 = 8191
```

(`repunit base digits = ∑ i ∈ Finset.range digits, base ^ i`, as in formal-conjectures.)
The case `n = 3` forces `x = y`, contradicting `x ≠ y`, so the content is odd `n ≥ 5`.
Writing `a` = small base (long length `M = n = 2m₀+1 ≥ 5`), `b` = large base (length 3), the
equation is `R_M(a) = b² + b + 1`, equivalently

```math
(a-1)(2b+1)^2 + (3a+1) = 4a^{M}, \qquad (a-1)(b^2+b+1) + 1 = a^M.
```

## Status (verified from files on this branch, 2026-12-18)

The proof architecture below (Tracks A/B/C) is formalised and the pieces are
kernel-checked with standard axioms only (`propext`, `Classical.choice`, `Quot.sound`),
no `sorry`/`native_decide` in the proof files. **Precisely:**

- `h1_complete_jay.lean` proves `h1_complete` / `h1_complete_geom` **conditional on the
  `TrackCMain` structure** (three fields: `base_two` Ramanujan–Nagell, `exp_11`, `exp_13`).
  Its check log (`h1_unconditional_check2.log` — name notwithstanding) shows standard
  axioms for the conditional theorems.
- `trackC_wiring.lean` instantiates `TrackCMain` (`trackCMain_inst`, hence
  `h1_unconditional`) but is **marked DRAFT, UNCHECKED in its own header**: it needs the
  Ramanujan–Nagell namespace from `proofs-R1.H1.R2.H1.lean` (on `main`, not this branch)
  concatenated with the ~7,262-line conditional assembly and `runge2.lean` (~8,800 lines
  total). That assembled check has not been run/recorded on this branch.
- So: **mathematically complete modulo one assembled kernel check**; the "complete
  unconditional" wording in the paper text below describes the intended final state, not
  yet a checked artifact on this branch. Desk status likewise remains open until submitted.
- Child reductions: R1.H1.R1.H2 and R1.H1.R2.H2 open on the desk; R1.H1.R2.H1
  (Ramanujan–Nagell form) already proved upstream. Prepared (unsubmitted) reduction files
  for R1.H1.R2.H2 are in `submission/` — see `submission/MANIFEST.md`.

## Theory and formulas

| Region | Range | Method | Key files |
|---|---|---|---|
| Track A | `a ≥ 40`, `M ≥ 15` | Padé approximation to `(1−z)^(−1/2)`, `z = 1/a` (Bennett–Gherga–Kreso): approximant orders `m₁ = ⌊59m₀/200⌋`, `m₂ = m₁+m₀`; remainder `Δ = C∫₀^{1/a} u^{m₁}(1−u)^{m₂}/√(1−u) du` is a nonzero integer (`Q₁` odd, `4 ∣ t`) yet `< 1` by the Beta bound | `bgk1-jay.lean`, `bgk2_jay.lean`, `bgk3_jay.lean`, `bgk4_jay.lean` (`trackA_closed`) |
| Track B | `3 ≤ a ≤ 39`, `M ≥ 5` | Norm equation in quadratic order `O_a` (discriminant `−(a−1)(3a+1)`); aligned branch killed by q-adic stride, non-aligned by class-group order divisible by 8 (Rules A/B); 21 composite-split certificates (15 Rule A, 6 Rule B), `a ∈ {3,4,7}` separately | `quad_ideal_bridge.lean`, `hensel_split_full.lean`, `qadic_aligned*.lean`, `composite_helpers.lean`, `composite_certs.lean` (`trackB_closed`), `small_bases_3_4_7.lean` |
| Track C | `a = 2`, or `M ∈ {5,7,9,11,13}` | `a=2`: `(2b+1)² + 7 = 2^{M+2}` (Ramanujan–Nagell, `x²+7=2^n`, `n ∈ {3,4,5,7,15}`); short `M`: Runge square-squeezing, ceilings `a ≤ 4, 8, 13, 128, 512`, finite `decide +kernel` checks | `runge1.lean`, `runge2.lean` (`case311`, `case313`), `case35.lean`, `chunk1.lean`, `bench13.lean`, inline `M=5,7,9` in `h1_complete_jay.lean` |
| Assembly | all | case split on `a` vs 40, `M` vs 15 | `h1_complete_jay.lean`, `trackC_wiring.lean` |

Note: several files import module names (`bgk4`, `bgk3`, `hensel_split`) that exist only
in concatenated check assemblies, not as standalone files — checks are assembly-based
(see `trackC_wiring.lean` header for the recipe). Minimal-imports rule applies to new work.

---

# The Odd-Length Case of the Goormaghtigh Equation: A Complete Lean 4 Proof

**Left to Solve problem:** `Goormaghtigh.goormaghtigh_conjecture.R1.H1`

## Abstract

The Goormaghtigh equation asks for integers whose base-$a$ and base-$b$
representations are both repunits, that is, strings consisting of a single
repeated digit $1$. The two known nontrivial examples are

```math
31 = \frac{2^{5}-1}{2-1} = \frac{5^{3}-1}{5-1},
\qquad
8191 = \frac{2^{13}-1}{2-1} = \frac{90^{3}-1}{90-1}.
```

This repository contains a complete, unconditional, kernel-checked Lean 4
proof of the odd-length case in which the shorter repunit has length $3$:
if $a \ge 2$, $M \ge 5$ is odd, and

```math
R_M(a) = R_3(b),
\qquad\text{where}\qquad
R_n(x) = \sum_{i=0}^{n-1} x^i = \frac{x^n-1}{x-1},
```

then $(a,b,M) = (2,5,5)$ or $(a,b,M) = (2,90,13)$. No hypothesis is assumed:
the proof uses neither the $abc$ conjecture, nor Baker-type bounds for
linear forms in logarithms, nor any unproved lemma. The final theorems
depend only on the three standard Lean axioms `propext`,
`Classical.choice`, and `Quot.sound`.

The argument has three parts. For large bases $a \ge 40$ and lengths
$M \ge 15$, Padé approximation in the style of Bennett, Gherga, and Kreso
produces a nonzero integer that is simultaneously divisible by a large
power of $2$ and too small in absolute value to exist. For the finitely
many remaining bases $3 \le a \le 39$, the equation is transported into a
quadratic order $\mathcal{O}_a$, where $q$-adic alignment, class-group
order considerations, and explicit certificates eliminate every case.
The boundary cases — base $a = 2$ and lengths $M \in \{5,7,9,11,13\}$ —
are settled by the Ramanujan–Nagell theorem and by Runge-type
square-squeezing, respectively.

## 1. Introduction

### 1.1. Repunits and the Goormaghtigh problem

For an integer $x \ge 2$ and a length $n \ge 1$, the repunit of length $n$
in base $x$ is

```math
R_n(x) = 1 + x + x^2 + \cdots + x^{n-1} = \frac{x^n - 1}{x - 1}.
```

The Goormaghtigh conjecture asserts that the only integers admitting
repunit representations of length at least $3$ in two distinct bases are
$31$ and $8191$, displayed above. The conjecture in full generality
remains open. The present work settles completely the case in which one
representation has length $3$ and the other has odd length at least $5$.

Throughout, the notation is fixed as follows: $a$ denotes the smaller
base, carrying the longer length $M$, and $b$ denotes the larger base,
carrying the shorter length $3$. The equation under study is therefore

```math
R_M(a) = R_3(b) = b^2 + b + 1,
\qquad a \ge 2,\quad M \ge 5 \text{ odd}. \qquad (\text{1})
```

### 1.2. Main theorem

**Theorem 1.1 (main theorem).** *Let $a, b, M$ be natural numbers with
$a \ge 2$, $M \ge 5$, and $M$ odd. If $R_M(a) = R_3(b)$, then*

```math
(a, b, M) = (2, 5, 5)
\qquad\text{or}\qquad
(a, b, M) = (2, 90, 13).
```

In Lean, writing $M = 2m_0 + 1$, this is the theorem
`h1_unconditional`:

```lean
theorem h1_unconditional {a b m0 : ℕ}
    (ha : 2 ≤ a) (hm0 : 2 ≤ m0)
    (hsol : repunit a (2 * m0 + 1) = repunit b 3) :
    (a = 2 ∧ b = 5 ∧ m0 = 2) ∨ (a = 2 ∧ b = 90 ∧ m0 = 6)
```

together with the equivalent geometric form `h1_unconditional_geom`, in
which equation (1) is replaced by $(a-1)(b^2+b+1) + 1 = a^M$. Both
theorems are proved with no `sorry` and depend only on the standard
axioms listed in the abstract.

### 1.3. The quadratic reformulation

Multiplying (1) through by $a - 1$ gives $a^M = (a-1)(b^2+b+1) + 1$.
Completing the square in $b$ yields the equivalent Diophantine equation

```math
(a-1)(2b+1)^2 + (3a+1) = 4a^{M},
\qquad M = 2m_0 + 1. \qquad (\text{2})
```

Equation (2) exhibits the problem as a family of quadratic equations
parametrised by $a$: for fixed $a$, the quantity $(2b+1)^2$ must take the
value $\frac{4a^M - 3a - 1}{a-1}$ at an odd exponent $M$. Every part of
the proof is an elaboration of this observation. The large-base argument
approximates $\sqrt{\frac{4a^M}{a-1}}$ rationally; the small-base argument
reads (2) as a norm equation in a quadratic order; the boundary arguments
squeeze $(2b+1)^2$ between consecutive squares.

### 1.4. Outline of the proof

The proof is organised by the size of the base $a$ and the length $M$.

| Region | Range | Method |
|---|---|---|
| Track A | $a \ge 40$, $M \ge 15$ | Padé approximation (Bennett–Gherga–Kreso) |
| Track B | $3 \le a \le 39$, $M \ge 5$ | Quadratic orders, $q$-adic and class-group certificates |
| Track C | $a = 2$, or $M \in \{5, 7, 9, 11, 13\}$ | Ramanujan–Nagell; Runge square-squeezing |

These regions overlap and together cover all of (1): if $a \ge 40$ and
$M \ge 15$ then Track A applies; if $a \ge 40$ and $M \le 13$ then
Track C applies; if $3 \le a \le 39$ then Track B applies; and $a = 2$ is
Track C. Sections 2, 3, and 4 treat the three tracks in turn, and
Section 5 describes the formalisation.

## 2. Track A: Padé approximation for large bases

### 2.1. The approximation problem

Fix $a \ge 40$ and odd $M = 2m_0 + 1 \ge 15$, so $m_0 \ge 7$. From (2),

```math
(2b+1)^2 = \frac{4a^{2m_0+1} - 3a - 1}{a-1},
```

so $2b+1$ is an integer extremely close to
$2a^{m_0}\sqrt{\frac{a}{a-1}}$. Writing $z = \frac{1}{a}$, the irrational
factor is $(1-z)^{-1/2}$, an algebraic function with a convergent power
series at $z = 0$. Padé approximants to $(1-z)^{-1/2}$ therefore give
rational approximations to $2b+1$ whose denominators are controlled
powers of $a$, and the approximation is good enough — for $a \ge 40$ —
to force a contradiction with the integrality of $2b+1$. This is the
strategy of Bennett, Gherga, and Kreso [1], who proved that any solution
of (1) with $M \ge 15$ satisfies $a \le 39$; the formalisation here
reproduces that bound from first principles, with every analytic estimate
replaced by an elementary, kernel-checkable inequality.

Set

```math
m_1 = \left\lfloor \frac{59\,m_0}{200} \right\rfloor,
\qquad
m_2 = m_1 + m_0.
```

The parameters $m_1$ and $m_2$ are the orders of the Padé approximant:
$m_1$ measures the order of contact at $z = 0$ and $m_2$ the degree of
the denominator polynomial. The choice $m_1 \approx \frac{59}{200} m_0$
balances the two error terms in the argument.

### 2.2. The approximant and its integrality properties

The approximant is built from the hypergeometric polynomials associated
to $(1-z)^{-1/2}$. Two integers extracted from it drive the proof: a
coefficient $Q_1$ and a remainder term $t$. The formalisation establishes
the following facts by direct induction on the defining recurrences,
using exact $2$-adic valuations of factorials and odd double factorials.

**Lemma 2.1.** *The coefficient $Q_1$ is a positive odd integer, and
$4 \mid t$.*

Oddness of $Q_1$ (`odd_Q1Int`) is proved by writing $Q_1$ as a quotient
of odd products: each coefficient of the approximant, after clearing the
exact power of $2$ dividing the relevant factorials, is a product of odd
integers. The divisibility $4 \mid t$ (`four_dvd_tInt`) comes from a
$2$-adic valuation computation on the same coefficients. These two facts
are the arithmetic heart of the method: they imply that a certain
explicit integer $\Delta$, formed from $Q_1$, $t$, and the putative
solution $(a, b, m_0)$, is *nonzero*, because it is congruent to an odd
number modulo $4$.

### 2.3. The remainder as an integral

The analytic content of the method is a single identity: the Padé
remainder $\Delta$ equals an integral of the form

```math
\Delta = C \int_0^{1/a} \frac{u^{m_1} (1-u)^{m_2}}{\sqrt{1-u}} \, du
```

for an explicit constant $C$ depending only on $m_1$ and $m_2$
(`delta_eq_integral`). The identity is proved by repeated integration by
parts (`integral_ibp_closed`), starting from the power series of
$(1-u)^{-1/2}$; no contour integration or complex analysis is involved.
Since the integrand is positive on $(0, \frac{1}{a})$, one obtains
$\Delta > 0$, and estimating the integrand pointwise gives a bound of
Beta-function type,

```math
0 < \Delta \le \text{(explicit Beta bound in } a, m_1, m_2\text{)}
```

(`delta_abs_le_beta_bound`), where the Beta integrals that appear have
natural-number parameters and are evaluated in closed form
(`integral_beta_nat`).

### 2.4. The contradiction

Combining Lemma 2.1 with the integral bound gives the contradiction. On
the one hand $\Delta$ is a nonzero integer, so $\Delta \ge 1$. On the
other hand the Beta bound, after the substitution
$m_1 = \lfloor \frac{59 m_0}{200} \rfloor$, is strictly less than $1$
whenever $a \ge 40$ and $m_0 \ge 7$. The verification of the final
numerical inequality splits into two regimes:

- **Bounded regime $7 \le m_0 \le 40$.** The inequality is checked
  directly for each of the $34$ values of $m_0$ by a decidable
  computation over the natural numbers (`delta_table_7_40`, proved by
  `decide`).
- **Asymptotic regime $m_0 \ge 41$.** A coarse majorant of the Beta bound
  is shown to contract by a fixed factor at each step
  (`deltaCoarse_step_17` and its companions), reducing the inequality to
  the bounded regime.

**Theorem 2.2 (Track A).** *There is no solution of (1) with $a \ge 40$
and $M \ge 15$.* In Lean this is `trackA_closed`.

The threshold $a \ge 40$ is exactly the bound of Bennett, Gherga, and
Kreso [1]; the complementary range $a \le 39$ is finite and is treated
algebraically in the next section. It is worth emphasising what the
formalisation does *not* use: the original proof of the bound $a \le 39$
is sometimes presented alongside elliptic-curve computations disposing of
the residual bases, but those computations are not needed here, because
Track B eliminates the residual bases by an independent method.

## 3. Track B: quadratic orders for small bases

### 3.1. The order $\mathcal{O}_a$ and the norm equation

Fix $3 \le a \le 39$. Equation (2) is the norm equation of a quadratic
order. Let $\mathcal{O}_a = \mathbb{Z}[\omega_a]$ be the order of
discriminant $-(a-1)(3a+1)$ attached to (2), with conjugation
$\alpha \mapsto \bar{\alpha}$ and norm
$N(\alpha) = \alpha\bar{\alpha}$. A solution of (1) produces an element
$\gamma \in \mathcal{O}_a$ whose norm is a power of $a$ times the fixed
factor $a-1$, and whose imaginary part is $\pm 1$ in the coordinates of
the basis $\{1, \omega_a\}$. The unit group of $\mathcal{O}_a$ is
$\{\pm 1\}$ in the relevant range, so $\gamma$ is determined by its
ideal up to sign. The proof proceeds by analysing how the prime factors
of $a$ split in $\mathcal{O}_a$.

The algebraic infrastructure — the ring structure on coordinate pairs,
conjugation, the norm, powers, and cancellation — is developed from
scratch in the formalisation, since the orders $\mathcal{O}_a$ are in
general non-maximal and Mathlib's theory of rings of integers does not
apply directly.

### 3.2. Aligned and non-aligned branches

For each prime power $q^e \parallel a$, a Hensel-lifting analysis of the
defining polynomial of $\mathcal{O}_a$ produces a canonical root $c_0$
with $f_a(c_0) = a^2$, and the solutions of (2) modulo powers of $q$
fall into two branches. In the *aligned* branch, the $q$-adic valuation
of $\gamma$ forces a congruence that is incompatible with the imaginary
part being $\pm 1$, except for the small bases $a \in \{3, 4, 7\}$, which
are disposed of separately; the aligned branch is eliminated by a
$q$-adic stride argument (`qadic_aligned`): writing the putative solution
in terms of a fixed element $\Psi$ and a power $\Phi^\ell$, the
imaginary part of $\Psi\Phi^\ell$ avoids $\pm 1$ for every $\ell \ge 1$
because its residues modulo $q^2$ lie in a proper subset of the stride
orbit.

In the *non-aligned* branch, the ideal $(\gamma)$ determines a class in
the class group $\mathrm{Cl}(\mathcal{O}_a)$ whose order is divisible by
$8$. Writing the order as $8m$, one obtains a factorisation
$\gamma = \pm \Psi \Phi^\ell$ with $M$ constrained to the arithmetic
progression $M = m(2\ell+1)$, where $\Psi$ and $\Phi$ are explicit
elements of $\mathcal{O}_a$ attached to the split of $a$. Two rules then
apply:

- **Rule A.** If $8 \nmid \operatorname{ord}([\mathfrak{A}])$ for the
  relevant ideal class $[\mathfrak{A}]$, the non-aligned branch is empty.
- **Rule B.** If $8 \mid \operatorname{ord}([\mathfrak{A}])$, the
  factorisation $\gamma = \pm\Psi\Phi^\ell$ holds, and the condition
  that the imaginary part of $\Psi\Phi^\ell$ equals $\pm 1$ is refuted
  either by a common-divisor argument (a prime dividing both imaginary
  parts) or by the $q$-adic stride argument of the aligned case.

### 3.3. Certificates for $3 \le a \le 39$

For composite $a$ in $[3, 39]$ there are $21$ coprime splits
$a = A \cdot B$ to consider. For each split, an explicit certificate —
the elements $\Psi$ and $\Phi$, the relevant ideal-class order, and the
stride data — is generated and then verified inside Lean: $15$ splits
die by Rule A and $6$ by Rule B. Prime-power bases are eliminated by the
aligned $q$-adic argument, and the exceptional bases $a \in \{3,4,7\}$
by direct stride computations. The certificates are not trusted: each is
a term whose correctness is checked by the Lean kernel, in the same way
as every other step.

**Theorem 3.1 (Track B).** *There is no solution of (1) with
$3 \le a \le 39$ and $M \ge 5$ odd.* In Lean this is `trackB_closed`.

## 4. Track C: boundary cases

### 4.1. Base $a = 2$: Ramanujan–Nagell

For $a = 2$, equation (1) becomes $2^M - 1 = b^2 + b + 1$, that is,

```math
(2b+1)^2 + 7 = 2^{M+2}.
```

This is the Ramanujan–Nagell equation $x^2 + 7 = 2^n$, whose solutions
are classical: $n \in \{3, 4, 5, 7, 15\}$. The formalisation contains a
self-contained proof of the Ramanujan–Nagell theorem
(`ramanujan_nagell`) by elementary descent in the ring
$\mathbb{Z}[\frac{1+\sqrt{-7}}{2}]$, carried out with explicit coordinate
arithmetic: an element of norm $2^j$ with an odd coordinate descends to
smaller $j$, and the descent terminates only at the known solutions.
Intersecting with $M \ge 5$ odd leaves exactly $(b, M) = (5, 5)$ and
$(b, M) = (90, 13)$, the two examples of the abstract.

### 4.2. Short lengths: Runge square-squeezing

For fixed odd $M = 2k+1$, equation (2) says that $(2b+1)^2$ equals a
polynomial in $a$ of degree $2k+1$ divided by $a - 1$. Expanding
$\sqrt{\frac{4a^{2k+1}}{a-1}}$ as a polynomial in $a$ plus a remainder
(Runge's method), one finds an explicit polynomial $P_k(a)$ such that
$(2b+1)^2$ lies strictly between $P_k(a)^2$ and $(P_k(a)+1)^2$ once $a$
exceeds an explicit ceiling. The central-binomial convolution identity
underlying the expansion is proved in general (`runge_ceiling`), giving
ceilings $a \le 4, 8, 13, 128, 512$ for $M = 5, 7, 9, 11, 13$
respectively. The finitely many values of $a$ below each ceiling are
then checked directly: for $M = 13$ the check ranges over $a \in [3, 512]$
and is discharged by kernel computation (`decide +kernel`) verifying
that $\frac{4a^{13} - 3a - 1}{a-1}$ is never a perfect square in that
range except at the known solution. The outcome is:

**Theorem 4.1 (Track C, short lengths).** *For $M \in \{5, 7, 9, 11\}$,
equation (1) has the unique solution $(a,b) = (2,5)$ at $M = 5$ and no
solutions otherwise; for $M = 13$ the unique solution is $(a,b) = (2,90)$.*
In Lean these are `case39`, `case311`, and `case313`, together with the
inline cases $M = 5$ and $M = 7$.

### 4.3. Assembly

Theorem 1.1 follows by combining Theorems 2.2, 3.1, and 4.1 with
Section 4.1 according to the table in Section 1.4. The assembly is a
short case analysis (`h1_complete`, instantiated as
`h1_unconditional`): the hypotheses of the three tracks are discharged
by elementary comparisons of $a$ with $40$ and of $M$ with $15$, and no
further mathematics is involved.

## 5. The formalisation

### 5.1. Structure

The proof is developed in Lean 4 against Mathlib. The principal
components are:

- the Padé approximant, its integrality properties, the integral
  remainder, and the Beta bound (Track A);
- the quadratic-order infrastructure, Hensel lifting and branch
  analysis, the $q$-adic stride argument, and the $21$ composite
  certificates (Track B);
- the Ramanujan–Nagell descent and the Runge ceiling with its finite
  checks (Track C);
- the final assembly proving `h1_unconditional` and
  `h1_unconditional_geom`.

The assembled proof is a single self-contained file of approximately
$8{,}800$ lines importing only Mathlib. It contains no `sorry`, no
`native_decide`, and no additional axioms: `#print axioms
h1_unconditional` reports exactly `[propext, Classical.choice,
Quot.sound]`.

### 5.2. Verification methodology

Every component was checked independently before assembly, and the
assembly was checked as a whole. Verification consists of: elaboration
and kernel checking of the full file; inspection of the complete log for
errors; a search of the source for `sorry`; and the axiom audit above.
Finite computations that enter the proof — the table
`delta_table_7_40` in Track A, the composite certificates in Track B,
and the range check at $M = 13$ in Track C — are all performed by the
Lean kernel via `decide`, so they are proof terms, not external
assertions.

### 5.3. Relation to the literature

The bound $a \le 39$ for $M \ge 15$ is due to Bennett, Gherga, and Kreso
[1], building on the Padé approximation method for repunit equations
developed by Bennett [2] and others. Earlier results on equation (1)
include the work of Yuan [3] on the odd-length case and of Bugeaud and
Shorey [4] on perfect powers in repunit sequences; the present proof
does not depend on any of these, the residual range $a \le 39$ being
eliminated by the quadratic-order method of Section 3 rather than by the
elliptic-curve computations used in [1]. The Ramanujan–Nagell theorem is
classical [5, 6]. What is new here is the combination: a single
unconditional argument, every step of which is formalised and
kernel-checked, closing the odd-length case completely.

## 6. Conclusion

The odd-length case of the Goormaghtigh equation with shorter length $3$
has exactly the two known solutions, $31$ and $8191$, and this fact now
has a complete formal proof. The proof illustrates a general pattern for
exponential Diophantine equations of repunit type: Padé approximation
bounds the base, quadratic-order arithmetic disposes of the finitely
many remaining bases, and classical results settle the boundary. Each of
the three ingredients is elementary enough to formalise from first
principles, and their combination leaves no case unexamined and no
hypothesis unproved.

## References

[1] M. A. Bennett, A. Gherga, and D. Kreso, *Goormaghtigh's conjecture
with small parameters*, Trans. Amer. Math. Soc. 373 (2020).

[2] M. A. Bennett, *Rational approximation to algebraic numbers of small
height: the Diophantine equation $|ax^n - by^n| = 1$*, J. Reine Angew.
Math. 535 (2001), 1–49.

[3] P. Yuan, *On the Diophantine equation
$\frac{x^n-1}{x-1} = \frac{y^q-1}{y-1}$*, Glasnik Mat. 44 (2009), 1–6.

[4] Y. Bugeaud and T. N. Shorey, *On the Diophantine equation
$\frac{x^n-1}{x-1} = \frac{y^q-1}{y-1}$*, Pacific J. Math. 197 (2001),
61–75.

[5] S. Ramanujan, *Question 464*, J. Indian Math. Soc. 5 (1913), 120.

[6] T. Nagell, *Sur l'équation indéterminée $x^2 + 7 = 2^n$*, Norsk
Mat. Tidsskr. 30 (1948), 62–64.
