# Goormaghtigh — step `R1.H3.R1.H1` (even-repunit branch)

Branch: `Goormaghtigh.goormaghtigh_conjecture.R1.H3.R1.H1`
Left to Solve: https://lefttosolve.com/p/Goormaghtigh.goormaghtigh_conjecture.R1.H3.R1.H1
Status: **OPEN, 7 points, untouched.** This branch contains only files
relevant to this step; `main` holds everything.

## The problem

The Goormaghtigh conjecture: the only integers with two repunit
representations (length ≥ 3, distinct bases) are 31 and 8191, where

$$R_n(x) = \texttt{repunit}\ x\ n = 1 + x + \dots + x^{n-1} = \frac{x^n-1}{x-1}.$$

Reduction R1 (@tatashbar) splits by digit length; H3 is "at least four
digits in both bases"; @galkatz373's reduction R1.H3.R1 normalizes
$x < y$ (forcing $n < m$) and splits on parity. **This step H1 is the
even-repunit case: both bases odd, both lengths even.** Since the known
solutions 31 and 8191 have a 3-digit side, no solution should exist here
at all — the target concludes `False`.

## Exact Lean statement to prove (or disprove)

From `lab/tree/R1.H3.R1.lean`, namespace
`OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H3_R1`:

```lean
def H1 : Prop :=
  ∀ x y m n : ℕ, 3 ≤ x → x < y → Odd x → Odd y →
    4 ≤ n → n < m → 6 ≤ m → Even m → Even n →
    (x + 1) ∣ repunit x m → (y + 1) ∣ repunit y n →
    (y - 1) * (x ^ m - 1) = (x - 1) * (y ^ n - 1) →
    repunit x m = repunit y n →
    False
```

(`repunit` is `Goormaghtigh.repunit` from FormalConjectures, opened in
that file.) A solution proves exactly this type, kernel-accepted, no
`sorry`, axioms ⊆ {propext, Classical.choice, Quot.sound}, no
`native_decide`; a disproof exhibits $x, y, m, n$ satisfying every
hypothesis. Proving H1 together with its siblings H2, H3 closes R1.H3
via `theorem main` in the same file.

## Theory

Write $m = 2a$, $n = 2b$ with $a > b \ge 2$ (so $a \ge 3$), $3 \le x < y$,
$x, y$ odd. The equation is $R_{2a}(x) = R_{2b}(y)$, an even number.

**Half-length factorization.** Even length splits:

$$R_{2a}(x) = R_a(x)\,(x^a + 1), \qquad R_{2b}(y) = R_b(y)\,(y^b + 1),$$

and pairing consecutive terms gives the preloaded divisibilities
$x+1 \mid R_{2a}(x)$, $y+1 \mid R_{2b}(y)$. More generally
$d \mid m \Rightarrow R_d(x) \mid R_m(x)$, but composite lengths do not
reduce to prime lengths: $R_d(x) \ne R_d(y)$, no cancellation.

**2-adic constraint (LTE).** For odd $x$ and even $m$,

$$v_2(R_m(x)) = v_2\!\left(\frac{x^m-1}{x-1}\right) = v_2(x+1) + v_2(m) - 1,$$

so equality forces $v_2(x+1) + v_2(m) = v_2(y+1) + v_2(n)$ — a strong
link between the bases' 2-adic size and the lengths.

**Coprimality.** $\gcd(R_m(x), xy) = 1$; also $\gcd(R_a(x), x^a+1)$ is
small (any common prime $p$ has $x^a \equiv -1$ and $R_a(x) \equiv 0$,
forcing the order of $x \bmod p$ to divide $2a$ but not $a$, unless
$p \mid a$). So the two factors on each side are nearly coprime, and each
must be assembled from the other side's factors.

**Primitive prime divisors.** By Zsigmondy (and Bilu–Hanrot–Tzanakis for
the Lucas-sequence form), $x^m - 1$ has a primitive prime divisor
$p \equiv 1 \pmod m$ except for small exceptions; such a $p \mid R_m(x)
= R_n(y)$ forces the order of $y \bmod p$ to divide $n$ — the standard
route to bounding $m$ against $n$.

**Size.** $x^{m-1} < R_m(x) < x^m$ and the cross equation
$(y-1)(x^m-1) = (x-1)(y^n-1)$ give $x^{m-1} < y^n$, $y^{n-1} < x^m$,
i.e. $\log y / \log x \approx m/n > 1$.

## Formulas

$$R_{2a}(x) = \frac{x^{2a}-1}{x-1} = R_a(x)\,(x^a+1), \qquad
(x-1)R_m(x) = x^m - 1$$

$$(y-1)(x^m-1) = (x-1)(y^n-1), \qquad x + 1 \mid R_m(x), \quad y + 1 \mid R_n(y)$$

$$v_2(R_m(x)) = v_2(x+1) + v_2(m) - 1 \quad (x \text{ odd}, m \text{ even})$$

$$x^{m-1} < y^n, \qquad y^{n-1} < x^m, \qquad \gcd(R_m(x), xy) = 1$$

Smallest instance shape: $x = 3$, $m = 6$, $n = 4$, $y \ge 5$ odd:
$R_6(3) = 364$; $R_4(y) = y^3+y^2+y+1$ jumps from $R_4(5) = 156$ to
$R_4(7) = 400$ — no hit, as expected.

## Files on this branch

- `lab/tree/R1.H3.R1.lean` — defines this step (H1) and its siblings,
  and proves `theorem main : H1 → H2 → H3 → R1.H3` (normalization +
  parity split, @galkatz373).
- `lab/tree/R1.lean` — parent reduction R1 (@tatashbar); defines H3.
- `jay-h3-fencepost-and-h2-filters.md` — H3 design notes and traps
  (composite lengths don't factor-reduce; fencepost family).
- `README.md`, `plan.md` — this file and the work plan.

Everything else from the full repo lives on `main`.

## Credits

Reduction by @galkatz373; parent reduction R1 by @tatashbar. Repo work by
@JasonSandoz; theorem guidance: Gemini (Google) Neon High.
