# Goormaghtigh.goormaghtigh_conjecture.R1.H2.R1

Reduction **R1.H2.R1** (credit: @rickmanelius) of step **R1.H2** in the
[Left to Solve](https://lefttosolve.com/p/Goormaghtigh.goormaghtigh_conjecture#reductions)
Goormaghtigh reduction tree. This branch contains only files relevant to this
reduction; `main` holds everything.

## The problem

The Goormaghtigh conjecture: the only integers with two repunit
representations (length ≥ 3, distinct bases) are 31 and 8191, where
`repunit b n = 1 + b + … + b^(n-1) = (b^n - 1)/(b - 1)`.

Reduction R1 (@tatashbar) splits on the length `n` of the long repunit.
**R1.H2 is the even case** `n = 2t`:

```
∀ x y n, 2 ≤ x → 2 ≤ y → x ≠ y → 3 ≤ n → Even n →
  repunit x 3 = repunit y n → repunit x 3 = 31 ∨ repunit x 3 = 8191
```

Both known solutions have `n` odd, so H2 amounts to: the equation

$$x^2 + x + 1 = R_{2t}(y) = 1 + y + \dots + y^{2t-1}$$

has **no solutions** at all. (Desk notation throughout this branch: `y` is the
small base, `x` the large base, `n = 2t`.)

## This reduction

R1.H2.R1 proves everything elementary about a hypothetical solution and
splits the remainder by `y mod 3` into two leaves, each worth 11 points,
both **open**:

- **H1** (`…R1.H2.R1.H1`): `y % 6 = 0`, `t ≥ 3` — every prime factor of
  `x^2+x+1` is `1 mod 3`.
- **H2** (`…R1.H2.R1.H2`): `y % 18 = 2`, `t ≥ 7`, `t % 6 = 1`, every divisor
  of `t` is `1 mod 6`, `y ≥ 20`, `y - 1` nonsquare — `3` exactly divides
  `x^2+x+1`.

The reduction itself is proved in `lab/tree/R1.H2.R1.lean` (941 lines):

```lean
theorem main : H1 → H2 → OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1.H2
```

in namespace `OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H2_R1`, importing
`OMAReductions.R_Goormaghtigh_goormaghtigh_conjecture_R1` plus minimal
Mathlib modules. To close this node, prove `H1` and `H2` below (or refute
the parent by exhibiting a solution — none is known; Yuan 2005 settled odd
`n`, even `n` is open).

## Exact Lean statements to prove

Verbatim from `lab/tree/R1.H2.R1.lean`:

```lean
def H1 : Prop := ∀ x y t : ℕ, 2 ≤ x → 3 ≤ t → 6 ≤ y → y % 6 = 0 → y < x → x % 3 ≠ 1 →
  (∀ p : ℕ, p.Prime → p ∣ x ^ 2 + x + 1 → p % 3 = 1) →
  x * (x + 1) % y ^ 3 = y + y ^ 2 →
  (∃ a b : ℕ, a * b = y ∧ Nat.Coprime a b ∧ a ^ 3 ∣ x - y ∧ b ^ 3 ∣ x + y + 1) →
  (x ^ 2 + x + 1) % (y - 1) = 2 * t % (y - 1) →
  (t % 2 = 0 → y ^ 2 + 1 ∣ x ^ 2 + x + 1) →
  (t % 2 = 1 → y % 17 ∈ ({0, 2, 3, 4, 5, 6, 8, 12, 13} : Finset ℕ)) →
  (t % 3 = 1 → y % 7 ∈ ({0, 2, 5, 6} : Finset ℕ) ∧
    y % 13 ∈ ({0, 2, 3, 4, 6, 7, 12} : Finset ℕ)) →
  (t % 3 = 2 → y % 19 ∈ ({0, 5, 6, 8, 9, 12, 13, 14, 15, 17} : Finset ℕ)) →
  (t % 6 = 1 → jacobiSym (4 * y + 1) 241 ≠ -1) →
  Goormaghtigh.repunit x 3 ≠ Goormaghtigh.repunit y (2 * t)

def H2 : Prop := ∀ x y t : ℕ, 2 ≤ x → 7 ≤ t → 20 ≤ y → y % 18 = 2 → t % 6 = 1 →
  (∀ d : ℕ, d ∣ t → d % 6 = 1) → y < x →
  x % 3 = 1 → ¬ IsSquare (y - 1) →
  (∀ p : ℕ, p.Prime → p ∣ x ^ 2 + x + 1 → p = 3 ∨ p % 3 = 1) → ¬ 9 ∣ x ^ 2 + x + 1 →
  x * (x + 1) % y ^ 3 = y + y ^ 2 →
  (∃ a b : ℕ, a * b = y ∧ Nat.Coprime a b ∧ a ^ 3 ∣ x - y ∧ b ^ 3 ∣ x + y + 1) →
  (x ^ 2 + x + 1) % (y - 1) = 2 * t % (y - 1) →
  y % 17 ∈ ({0, 2, 3, 4, 5, 6, 8, 12, 13} : Finset ℕ) →
  y % 13 ∈ ({0, 2, 3, 4, 6, 7, 12} : Finset ℕ) →
  y % 7 ∈ ({0, 2, 5, 6} : Finset ℕ) →
  jacobiSym (4 * y + 1) 241 ≠ -1 →
  Goormaghtigh.repunit x 3 ≠ Goormaghtigh.repunit y (2 * t)
```

Every hypothesis after the bounds is **preloaded**: proved in `main` from the
equation, so a leaf proof may use all of them for free.

## Theory: what the reduction proves, and why

For a solution of `x^2 + x + 1 = R_{2t}(y)`, `N := x^2 + x + 1`:

1. **Parity.** `y` is even (odd `y` makes `R_{2t}(y)` a sum of `2t` odd
   terms, but `N` is odd). Hence `y % 3 = 0 ⇒ y % 6 = 0`.
2. **Factorisations.**
   $$N = (y+1)\,R_t(y^2) = R_t(y)\,(y^t+1), \qquad
     (x-y)(x+y+1) = y^3 R_{2t-3}(y).$$
3. **Prime divisors.** Every prime `p ∣ N` is `3` or `≡ 1 (mod 3)`
   (`x^3 ≡ 1 mod p`, `x ≢ 1`, Fermat), and `9 ∤ N`. So every divisor of `N`
   prime to 3 is `1 mod 3`; in particular `y ≢ 1 (mod 3)` (`y+1` would be
   `2 mod 3`), leaving `y % 3 ∈ {0, 2}` — the leaf split.
4. **Cube splitting.** `gcd(x-y, x+y+1) ∣ 2y+1`, so `y = ab` with
   `gcd(a,b)=1`, `a^3 ∣ x-y`, `b^3 ∣ x+y+1`. Also `y < x`,
   `x(x+1) ≡ y + y^2 (mod y^3)`, `N ≡ 2t (mod y-1)`.
5. **`t = 2` (`n = 4`) impossible:** then `(x-y)(x+y+1) = y^3`, forcing
   `b^3 = a^3 + 2ab + 1`, no solution with `a ≥ 1` (3-descent on the
   conductor-19 elliptic curve `x^2+x = y^3+y^2+y`). So `t ≥ 3`.
6. **Jacobi obstructions (Lebesgue-style).** Modulo a cyclotomic value
   `Φ_k(y)` the equation makes `4y+1` (or `8y-7`) a square; quadratic
   reciprocity (`4y+1 ≡ 1 mod 4`) moves the symbol to a fixed modulus:
   - `t` odd (`k=4`): `J(4y+1 | 17) ≠ -1`, so
     `y % 17 ∈ {0,2,3,4,5,6,8,12,13}`;
   - `t ≡ 1 (mod 3)` (`k=3,6`): `y % 13 ∈ {0,2,3,4,6,7,12}`,
     `y % 7 ∈ {0,2,5,6}` (the latter sharpened for `y = 18q+2`);
   - `t ≡ 2 (mod 3)`, `3 ∣ y` (`k=6`, `8y-7`):
     `y % 19 ∈ {0,5,6,8,9,12,13,14,15,17}`;
   - `t ≡ 1 (mod 6)` (`k=12`): `J(4y+1 | 241) ≠ -1`;
   - `t` even: `y^2+1 ∣ N`.
7. **The `y ≡ 2 (mod 3)` sharpening (leaf H2).** `3 ∣ y+1`, `9 ∤ y+1`, so
   `(y+1)/3 ≡ 1 (mod 3)` and `y ≡ 2 (mod 9)`, i.e. `y % 18 = 2`. Even `t`
   gives `y^t+1 ≡ 2 (mod 3)` dividing `N` — impossible — so `t` is odd;
   every `d ∣ t` has `R_d(y^2) ≡ d (mod 3)` dividing the 3-prime-to-`N`
   factor, so `d ≡ 1 (mod 3)`: **every divisor of `t` is `1 mod 6`**
   (`n ≡ 2 mod 12`, `n ≥ 14`, `t ≥ 7`). Finally the norm form
   $$(2y^t)^2 - (y-1)(2x+1)^2 = 3y+1$$
   shows `y-1` is not a square (else LHS factors below `2y^2`; this also
   covers `y=2`, the Ramanujan–Nagell equation `x^2+x+2 = 2^n`), so
   `y ≥ 20`.

## Formulas used downstream

With `D = y-1`, `N' = 3y+1`, `X = 2x+1` (spectral-tail notation, see
`plan.md`):

$$(y-1)(x^2+x+1) = y^{2t}-1, \qquad (2y^t)^2 - D X^2 = N',$$
$$a_1 = X\sqrt{D} + 2y^t,\quad b_1 = X\sqrt{D} - 2y^t,\quad
  a_1 b_1 = -N',\quad a_1 - b_1 = 4y^t,\quad z_1 = a_1/b_1$$
in `K = ℚ(√D)`. Fixed-`t` curves `C_t : x^2+x+1 = R_{2t}(y)` have genus
`t-1`; composite `t` does **not** pull back to a divisor curve
(`d ∣ t` gives only `R_{2d}(y) ∣ x^2+x+1`).

## Branch contents

- `lab/tree/R1.H2.R1.lean` — the reduction (`H1`, `H2`, `main`).
- `lab/tree/R1.lean` — parent R1 statement/context.
- `h2_*.lean` — our H2 work against these leaves: zone carve, free kills,
  frontier `y ≤ 2000`, `y % 4 = 2` kill, Eisenstein locks, Nagell/Pell,
  Track B certificates, pronic/BHV, Chabauty `t = 6, 8`, architecture A.
- Support: `quad_ideal_bridge*.lean`, `hensel_split_full.lean`, `pell1.lean`,
  `jacobi*.lean`, `c*_mod*_sieve.lean`, `composite_*.lean`,
  `small_bases_3_4_7.lean`, `qadic_aligned*.lean`, `assemble_check.py`,
  certificate generators `gen_*.py`.
- `h2_plan.md`, `h2_check_queue.md`, `master-theory.md`,
  `research-record.md`, audits in `lab/`.
- `plan.md` — status against the leaves and next steps.

Everything else (H1/H3 material, submission packages, logs, experiments)
lives on `main` only.

## Rules for this branch

- Minimal Mathlib imports only — never wholesale `import Mathlib`.
- One Lean check at a time (serialized by the orchestrator).
- Credit: @rickmanelius (reduction), @tatashbar (R1), Gemini (Google) Neon
  High — theorem guidance, in submissions derived from this work.
