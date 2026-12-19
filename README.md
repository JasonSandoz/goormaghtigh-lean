# Goormaghtigh R1.H2.R1.H1 — the $y \equiv 0 \pmod 6$ case

Left-to-Solve step `Goormaghtigh.goormaghtigh_conjecture.R1.H2.R1.H1`
(open, 11 points): hypothesis **H1** of reduction **R1** (@rickmanelius) of
step **R1.H2**. Credit: Jason Sandoz; theorem guidance Gemini (Google) Neon
High; spectral-tail material after OpenAI's formalized cyclic inequality and
Tariolle (arXiv:2612.26449).

This branch contains **only** files bearing on this leaf. `main` holds
everything.

## The problem

The Goormaghtigh conjecture: the only integers with two repunit
representations (length $\ge 3$, distinct bases) are $31$ and $8191$.
Reduction R1.H2 is the even-length case
$\mathrm{repunit}_3(x) = \mathrm{repunit}_{2t}(y)$, i.e.

$$x^2 + x + 1 = R_{2t}(y) = 1 + y + \dots + y^{2t-1} = \frac{y^{2t}-1}{y-1},$$

$y$ the small base, $x$ the large base (both known solutions have odd
length, so a solution here would disprove the conjecture; the step asks to
prove none exists). Reduction R1 (@rickmanelius, `lab/tree/R1.H2.R1.lean`)
proves for any solution: $y$ even; $y \not\equiv 1 \pmod 3$; every prime
$p \mid x^2+x+1$ is $3$ or $\equiv 1 \pmod 3$ and $9 \nmid x^2+x+1$;
$x(x+1) \equiv y + y^2 \pmod{y^3}$; $y = ab$, $\gcd(a,b)=1$, $a^3 \mid x-y$,
$b^3 \mid x+y+1$; $t = 2$ impossible (conductor-19 elliptic curve);
Lebesgue-style Jacobi obstructions (below). It then splits on $y \bmod 3$.
**This leaf is $y \equiv 0 \pmod 3$**, hence $y \equiv 0 \pmod 6$, $t \ge 3$,
and every prime factor of $x^2+x+1$ is $\equiv 1 \pmod 3$ (the factor 3 is
excluded since $3 \mid y \Rightarrow x^2+x+1 \equiv 1 \pmod 3$).

## Exact statement to prove (Lean 4)

Verbatim from `lab/tree/R1.H2.R1.lean`, namespace
`OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H2_R1`. Proving `H1` (as
`OMA.solution : type_of% @…H1` in the submission file) closes the leaf;
disproving it means exhibiting $x,y,t$ satisfying every hypothesis with
$\mathrm{repunit}_3(x) = \mathrm{repunit}_{2t}(y)$.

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
```

All hypotheses are preloaded (proved upstream in the reduction); a proof may
use any subset. Note $y \equiv 0 \pmod 6$ with $4 \mid y$ forces
$y \equiv 0 \pmod{12}$ — "branch A" in our notes.

## Theory and formulas

**Norm form.** With $D = y-1$, $N = 3y+1$, $X = 2x+1$:
$$(2y^t)^2 - D X^2 = N, \qquad K = \mathbb{Q}(\sqrt D),\quad
a_1 = X\sqrt D + 2y^t,\ b_1 = X\sqrt D - 2y^t,$$
$$a_1 b_1 = -N, \qquad a_1 - b_1 = 4y^t, \qquad z_1 = a_1/b_1,\quad
\tau(z_1) = z_1^{-1}.$$

**Factorisations.** $x^2+x+1 = (y+1)\,R_t(y^2) = R_t(y)\,(y^t+1)$;
$(x-y)(x+y+1) = y^3 R_{2t-3}(y)$ with $\gcd$ of the factors dividing $2y+1$
(the source of $y = ab$, $a^3 \mid x-y$, $b^3 \mid x+y+1$);
$x^2+x+1 \equiv 2t \pmod{y-1}$.

**Jacobi obstructions (preloaded).** Modulo a cyclotomic value $\Phi_k(y)$
dividing $R_{2t}(y)$, the equation forces $4y+1$ (or $8y-7$) to be a square;
quadratic reciprocity ($4y+1 \equiv 1 \pmod 4$) moves the symbol to a fixed
modulus: $t$ odd $\Rightarrow J(4y+1 \mid 17) \ne -1$;
$t \equiv 1 \pmod 3 \Rightarrow$ conditions mod 7 and 13;
$t \equiv 2 \pmod 3$, $3 \mid y \Rightarrow$ condition mod 19;
$t \equiv 1 \pmod 6 \Rightarrow J(4y+1 \mid 241) \ne -1$. These are the
residue sets in the statement.

**What is already closed (repo, LEAN-GREEN).** $y \equiv 2 \pmod 4$ for all
$t$ (so on this leaf only $4 \mid y$ survives, i.e. $y \equiv 0 \pmod{12}$),
and all $y \le 2000$. Open remainder on this leaf: $y \equiv 0 \pmod{12}$,
$y > 2000$, $t \ge 6$ ($t = 3,4,5$ are Zone-3 conditional Chabauty).

**Spectral tail (this branch, `h2_spectral_adapter.lean`).** The q=7/4 cyclic
spectral inequality applied to $z_1$ with five local classes
($p \mid y$ Active, $p \mid N$ Inactive-with-loss, $p \mid D$ Light,
$p \mid X$ / other Inactive) gives, for $y > 2000$, $4 \mid y$:
$$t \le 22, \qquad t \le 21 \text{ if } \log y \ge 8.2\ (y \gtrsim 3010).$$
Slope $S_+(7/4) \approx 0.7364 > 2/3$ is what makes $q = 7/4$ work where
$q = 4$ fails. The adapter (2,743 lines) is compile-checked clean and
axiom-clean, conditional only on `hg : Global Shape.Local` from
openai/math @ `d8a83e95f278` (798-module closure build in progress). See
`h2_spectral_tail_audit.md`, `h2_cyclic_signatures.md`.

**Finite remainder (branch A).** After the tail: $t \in \{6, \dots, 22\}$
($t = 22$ only for $2000 < y \lesssim 3010$). Prime $t \in \{7,11,13,17,19\}$
are new curves $C_t : x^2+x+1 = R_{2t}(y)$ of genus $t-1$; composite $t$
does **not** pull back to lower curves ($d \mid t$ gives only
$R_{2d}(y) \mid x^2+x+1$), so each $t$ needs its own argument
(Chabauty/Selmer reconnaissance, Eisenstein/cyclotomic cuts, sieves).

## Files on this branch

- `lab/tree/R1.H2.R1.lean` — the reduction; exact `H1` statement above.
- `h2_spectral_adapter.lean`, `h2_spectral_tail_audit.md`,
  `h2_cyclic_signatures.md` — spectral tail $t \le 22$.
- `h2_*.lean` — branch-A machinery: zone carve, frontier $y \le 2000$,
  Eisenstein locks, Nagell/conductor descent, Track B certificates,
  pronic/BHV, $y \bmod 4$ kills, local obstructions.
- `ct_*.lean`, `h2_n6_chabauty.lean`, `h2_n8_chabauty.lean`, `case35.lean` —
  fixed-$t$ Chabauty/Selmer work ($t = 3,4,5,6,8$).
- `c3/c4/c5_mod*_sieve.lean`, `h2mod5.lean`, `jacobi205/257.lean`,
  `badprime.lean`, `fencepost.lean`, `gap2*.lean` — modular/Jacobi sieves.
- `composite_*.lean`, `gen_*.py` — composite-$t$ certificates.
- `quad_ideal_bridge*.lean`, `hensel_split_full.lean`, `qadic_aligned*.lean`,
  `pell1.lean`, `runge*.lean`, `small_bases_3_4_7.lean`, `trackC_wiring.lean`
  — supporting algebra/descent.
- `h2_plan.md`, `h2_check_queue.md`, `master-theory.md`, `lab/` audits —
  notes. `plan.md` — status and next steps for this leaf.

Pruned as irrelevant to this leaf: H1 (odd-$n$) and H3 material, sibling
reduction R1.H2.R2 files, abc/BGK background, submission packages for other
steps, lab round notes/PDFs, logs. They remain on `main`.

## Rules

Minimal imports only (never wholesale `import Mathlib`); Lean checks are
serialized by the orchestrator — do not run concurrent checks. No `sorry`,
no extra axioms, no `native_decide` in anything meant for submission.
