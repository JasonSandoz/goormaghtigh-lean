# Goormaghtigh — reduction `R1.H3.R1` (@galkatz373)

Branch: `Goormaghtigh.goormaghtigh_conjecture.R1.H3.R1`
Left to Solve: https://lefttosolve.com/p/Goormaghtigh.goormaghtigh_conjecture.R1.H3.R1
Status: **reduction stated and proved in `lab/tree/R1.H3.R1.lean`; its three
hypotheses H1/H2/H3 are all OPEN (7 points each).** This branch contains only
files relevant to this reduction; `main` holds everything.

## The problem

The Goormaghtigh conjecture: the only integers with two repunit
representations (length ≥ 3, distinct bases) are 31 and 8191, where

$$R_n(x) = \texttt{repunit}\ x\ n = 1 + x + \dots + x^{n-1} = \frac{x^n-1}{x-1}.$$

Reduction R1 (@tatashbar) splits by digit length; **H3 is the case of at
least four digits in both bases**, and this branch is @galkatz373's
reduction of H3 into three structural leaves. Note the known solutions
31 = R₅(2) = R₃(5) and 8191 = R₁₃(2) = R₃(90) have a 3-digit side, so in
the H3 range there should be **no solutions at all** — hence every leaf
concludes `False`.

## Exact Lean statements

Parent step H3 (from `lab/tree/R1.lean`, namespace
`OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1`):

```lean
def H3 : Prop :=
  ∀ x y m n : ℕ, 2 ≤ x → 2 ≤ y → x ≠ y → 4 ≤ m → 4 ≤ n →
    Goormaghtigh.repunit x m = Goormaghtigh.repunit y n →
      Goormaghtigh.repunit x m = 31 ∨ Goormaghtigh.repunit x m = 8191
```

This reduction (from `lab/tree/R1.H3.R1.lean`, namespace
`OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H3_R1`, importing
`OMAReductions.R_Goormaghtigh_goormaghtigh_conjecture_R1`) proves

```lean
theorem main : H1 → H2 → H3 →
    OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1.H3
```

from the three leaves:

```lean
/-- H1: even-repunit branch — odd bases, even lengths. -/
def H1 : Prop :=
  ∀ x y m n : ℕ, 3 ≤ x → x < y → Odd x → Odd y →
    4 ≤ n → n < m → 6 ≤ m → Even m → Even n →
    (x + 1) ∣ repunit x m → (y + 1) ∣ repunit y n →
    (y - 1) * (x ^ m - 1) = (x - 1) * (y ^ n - 1) →
    repunit x m = repunit y n →
    False

/-- H2: odd-repunit Mersenne branch, x = 2. -/
def H2 : Prop :=
  ∀ y m n : ℕ, 3 ≤ y → 4 ≤ n → n < m →
    (Odd y → Odd n) →
    (y - 1) * (2 ^ m - 1) = y ^ n - 1 →
    2 ^ m - 1 = repunit y n →
    False

/-- H3: general odd-repunit branch, 3 ≤ x < y. -/
def H3 : Prop :=
  ∀ x y m n : ℕ, 3 ≤ x → x < y → 4 ≤ n → n < m →
    (Odd x → Odd m) → (Odd y → Odd n) →
    (repunit x m).Coprime (x * y) →
    x ^ (m - 1) < y ^ n → y ^ (n - 1) < x ^ m →
    (y - 1) * (x ^ m - 1) = (x - 1) * (y ^ n - 1) →
    repunit x m = repunit y n →
    False
```

To close this branch: prove H1, H2, H3 (each is its own Left-to-Solve step
and its own branch: `...R1.H3.R1.H1`, `.H2`, `.H3`), or disprove one by
exhibiting a solution. A solution file must prove exactly the target type,
kernel-accepted, no `sorry`/extra axioms/`native_decide`.

## Theory of the reduction

Given $R_m(x) = R_n(y)$, $x \ne y$, $m, n \ge 4$:

1. **Normalization.** Swap sides so $2 \le x < y$. `repunit` is strictly
   monotone in the base (for ≥ 2 digits) and monotone in the digit count,
   so $R_m(x) = R_n(y) > R_n(x)$ forces $n < m$ (hence $m \ge 5$).
2. **Invariants** (all preloaded into the leaves):
   - geometric identity $(y-1)(x^m-1) = (x-1)(y^n-1)$;
   - coprimality $\gcd(R_m(x), xy) = 1$ (since $R_m(x) \equiv 1 \pmod x$ and
     $R_m(x) = R_n(y) \equiv 1 \pmod y$);
   - growth bounds $x^{m-1} < y^n$ and $y^{n-1} < x^m$, from
     $x^{m-1} < R_m(x) < x^m$;
   - parity: $R_m(x)$ is even iff $x$ is odd and $m$ is even (an even base
     gives an odd repunit; an odd base gives $R_m(x) \equiv m \pmod 2$).
3. **Three-way split** on that parity:
   - **H1 (even repunit):** $x, y$ odd, $m, n$ even. Pairing terms,
     $x+1 \mid R_m(x)$ and $y+1 \mid R_n(y)$; also $x \ge 3$, $m \ge 6$.
   - **H2 (odd repunit, $x = 2$):** Mersenne equation
     $2^m - 1 = R_n(y)$, $(y-1)(2^m-1) = y^n - 1$, $3 \le y$, $4 \le n < m$,
     and $y$ odd $\Rightarrow n$ odd.
   - **H3 (odd repunit, $3 \le x < y$):** general case with
     $x$ odd $\Rightarrow m$ odd, $y$ odd $\Rightarrow n$ odd, plus the
     coprimality and growth invariants.

## Formulas

$$R_n(x) = \sum_{i=0}^{n-1} x^i, \qquad (x-1)R_n(x) = x^n - 1, \qquad
x^{n-1} < R_n(x) < x^n \ (x \ge 2,\ n \ge 2)$$

$$(y-1)(x^m-1) = (x-1)(y^n-1), \qquad
x^{m-1} < y^n, \quad y^{n-1} < x^m
\;\Longrightarrow\; \frac{\log y}{\log x} \approx \frac{m}{n}$$

$$R_{2a}(x) = R_a(x)\,(x^a+1), \qquad x+1 \mid R_{2a}(x), \qquad
d \mid m \Rightarrow R_d(x) \mid R_m(x)$$

$$R_m(x) \bmod 2 = \begin{cases} 1 & x \text{ even} \\ m \bmod 2 & x \text{ odd} \end{cases}$$

Related infinite-family result kept on this branch (`fencepost.lean`,
Jay 2026-12-16): $R_n(y) = R_{2n-1}(x)$ has no solutions for $n \ge 4$ —
the family $(4,7), (5,9), (6,11), \dots$ — by rational fenceposts
$x^2 + \frac{x-1}{d} < y < x^2 + \frac{x}{d}$ ($d = n-1$). Note composite
lengths do **not** factor-reduce to prime lengths:
$R_{da}(x) = R_{db}(y)$ gives $R_d(x)R_a(x^d) = R_d(y)R_b(y^d)$ with no
cancellation (see `jay-h3-fencepost-and-h2-filters.md`).

## Files on this branch

- `lab/tree/R1.H3.R1.lean` — the reduction itself: leaf definitions
  H1/H2/H3 and `theorem main` (normalization + split, fully proved).
- `lab/tree/R1.lean` — parent reduction R1 (@tatashbar); defines the H3
  step this branch reduces.
- `fencepost.lean` — $R_n(y) = R_{2n-1}(x)$ no-solutions family (H3 range).
- `jay-h3-fencepost-and-h2-filters.md` — fencepost design notes, traps
  (no square-squeezes on odd degree, no composite-length reduction).
- `README.md`, `plan.md` — this file and the work plan.

Everything else from the full repo lives on `main`.

## Credits

Reduction by @galkatz373; parent reduction R1 by @tatashbar. Repo work by
@JasonSandoz; theorem guidance: Gemini (Google) Neon High.
