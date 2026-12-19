# Goormaghtigh Conjecture — Reduction R1

Branch: `Goormaghtigh.goormaghtigh_conjecture.R1`
Left to Solve: https://lefttosolve.com/p/Goormaghtigh.goormaghtigh_conjecture#reductions
Reduction credit: @tatashbar. This branch contains **only** files relevant to
reduction R1 itself; the full body of work lives on `main`, and each child
step has its own branch (`...R1.H1`, `...R1.H2`, `...R1.H3`, and below).

## The problem

A **Goormaghtigh number** is an integer $N$ with two repunit representations
in distinct bases, each of length at least 3:

$$N = R_m(x) = R_n(y), \qquad R_k(b) = \frac{b^k - 1}{b - 1} = 1 + b + \dots + b^{k-1},$$

with bases $x \ne y$, $x, y \ge 2$, and lengths $m, n \ge 3$. The only known
examples are

$$31 = R_3(5) = R_5(2), \qquad 8191 = R_3(90) = R_{13}(2).$$

**Conjecture:** these are the only two. The exact Lean target (from
formal-conjectures, `FormalConjectures.Wikipedia.Goormaghtigh`) is

```lean
theorem goormaghtigh_conjecture (N : ℕ) (hN : IsGoormaghtighNumber N) :
    N = 31 ∨ N = 8191
```

A disproof would instead prove `¬ (type_of% @Goormaghtigh.goormaghtigh_conjecture)`,
i.e. exhibit a third Goormaghtigh number. No `sorry`, no extra axioms
(only `propext`, `Classical.choice`, `Quot.sound`), no `native_decide`.

## What reduction R1 does

R1 is not a proof of the conjecture; it is a **case split** that replaces the
conjecture by three hypotheses H1, H2, H3. Proving all three closes the
problem; each hypothesis is its own Left-to-Solve step (22 points each, all
currently open). The split is by the lengths of the two representations,
using symmetry to put a shortest representation first:

- **H1 — 3 digits vs. odd length.** One representation has exactly 3 digits,
  the other an odd number $n \ge 3$ of digits. This is the case settled in
  the literature by P. Yuan, *On the diophantine equation
  $(x^3-1)/(x-1) = (y^n-1)/(y-1)$*, J. Number Theory 112 (2005) 20–25,
  whose only solutions are 31 and 8191 — but it still needs a Lean proof.
  ($n = 3$ would force $x = y$, so that subcase is empty.)
- **H2 — 3 digits vs. even length.** One representation has exactly 3
  digits, the other an even number $n$ of digits. Open. Parity already
  restricts it: if $y$ is odd then $R_n(y)$ is even (sum of an even number
  of odd terms) while $x^2+x+1$ is always odd, so only even $y$ can occur.
- **H3 — both lengths $\ge 4$.** Neither representation has exactly 3
  digits. Open, and generally regarded as the hardest case (no quadratic
  side to exploit).

The sorting argument is elementary: given $N = R_{d_1}(b_1) = R_{d_2}(b_2)$,
if either length is 3, put that side first and split on the parity of the
other length (H1/H2); otherwise both lengths are $\ge 4$ (H3).

## Exact Lean statements

From `lab/tree/R1.lean` (namespace
`OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1`, after
`import FormalConjectures.Wikipedia.Goormaghtigh` and `open Goormaghtigh`).
These are the statements to prove (each on its own branch) — or, for a
disproof of the conjecture via this reduction, to refute one of them with a
counterexample satisfying its hypotheses but with value $\ne 31, 8191$.

```lean
/-- Three digits against an odd number of digits (Yuan 2005). -/
def H1 : Prop :=
  ∀ x y n : ℕ, 2 ≤ x → 2 ≤ y → x ≠ y → 3 ≤ n → Odd n →
    Goormaghtigh.repunit x 3 = Goormaghtigh.repunit y n →
      Goormaghtigh.repunit x 3 = 31 ∨ Goormaghtigh.repunit x 3 = 8191

/-- Three digits against an even number of digits (open). -/
def H2 : Prop :=
  ∀ x y n : ℕ, 2 ≤ x → 2 ≤ y → x ≠ y → 3 ≤ n → Even n →
    Goormaghtigh.repunit x 3 = Goormaghtigh.repunit y n →
      Goormaghtigh.repunit x 3 = 31 ∨ Goormaghtigh.repunit x 3 = 8191

/-- At least four digits in both bases (open). -/
def H3 : Prop :=
  ∀ x y m n : ℕ, 2 ≤ x → 2 ≤ y → x ≠ y → 4 ≤ m → 4 ≤ n →
    Goormaghtigh.repunit x m = Goormaghtigh.repunit y n →
      Goormaghtigh.repunit x m = 31 ∨ Goormaghtigh.repunit x m = 8191

theorem main : H1 → H2 → H3 → type_of% @Goormaghtigh.goormaghtigh_conjecture
```

`main` (the sorting argument above) is proved in `lab/tree/R1.lean`.
What remains is exactly H1, H2, H3.

## Theory and formulas

The repunit is a geometric sum:

$$R_k(b) = \sum_{i=0}^{k-1} b^i = \frac{b^k - 1}{b - 1}, \qquad
R_3(x) = x^2 + x + 1.$$

So H1 and H2 are both the exponential Diophantine equation

$$x^2 + x + 1 = \frac{y^n - 1}{y - 1}
\qquad\Longleftrightarrow\qquad
(y-1)(x^2 + x + 1) = y^n - 1,$$

split by the parity of $n$; H3 is the symmetric equation
$(x-1)(y^n - 1) = (y-1)(x^m - 1)$ with $m, n \ge 4$.

Useful elementary facts driving the split and the child reductions:

- **Parity.** $R_k(b) \bmod 2$: if $b$ is even, $R_k(b)$ is odd; if $b$ is
  odd, $R_k(b) \equiv k \pmod 2$. Since $x^2 + x + 1$ is always odd, H2
  forces $y$ even; in H3, an odd base forces odd length on that side.
- **Size.** $b^{k-1} < R_k(b) < b^{k-1} \cdot \frac{b}{b-1}$, so
  $x^2 < R_n(y) < y^{n-1} \cdot \frac{y}{y-1}$ pins $x \approx y^{(n-1)/2}$
  in H1/H2 — the source of the curve $x^2 + x + 1 = R_{2t}(y)$ (genus
  $t-1$) in the even case $n = 2t$ studied on the H2 branch.
- **Divisibility.** $d \mid k \Rightarrow R_d(b) \mid R_k(b)$, and
  $\gcd(R_m(b), R_n(b)) = R_{\gcd(m,n)}(b)$ when $\gcd(m,n)$ is odd
  (in general $1$ or $R_{\gcd(m,n)}(b)$ depending on parity) — the
  standard tool for reducing to prime/odd lengths.
- **Modulo the base.** $R_k(b) \equiv 1 \pmod b$ and
  $R_k(b) \equiv k \pmod{b-1}$, giving congruence constraints linking
  $x, y$ and the lengths (e.g. $y \mid x(x+1)$-type conditions appear in
  the child reductions).

Known results by case: H1 is Yuan 2005 (above). H2 and H3 are open in
general; partial results (small bases, congruence classes, bounded length)
are tracked on the child branches and in `plan.md`.

## Files on this branch

- `lab/tree/R1.lean` — the reduction itself: H1/H2/H3 definitions and the
  proved `main : H1 → H2 → H3 → conjecture`.
- `lab/tree/R1.H1.R2.lean`, `lab/tree/R1.H2.R1.lean`,
  `lab/tree/R1.H2.R2.lean`, `lab/tree/R1.H3.R1.lean` — the known child
  reductions one level down (kept as the map of where H1/H2/H3 go next;
  the work on each lives on its own branch).
- `lab/tree/proofs-R1.H2.R2.H1.lean` — proof of an already-proved
  grandchild hypothesis, kept with the tree files.
- `submission/MANIFEST.md` — reduction-submission format notes (a reduction
  file must prove `H1 → … → Hk → parent`, 2–4 leaves, lint-enforced).
- `agent.txt` — Left-to-Solve agent instructions for this problem.
- `README.md`, `plan.md` — this file and the branch plan/status.

Everything else (the H1/H2/H3 proof development, audits, logs) was pruned
from this branch; it lives on `main` and on the child branches.

## Credits

Reduction R1: @tatashbar. Theorem guidance in derived submissions:
Gemini (Google) Neon High. Repository: @JasonSandoz.
