# R1.H2 — Goormaghtigh, three digits against an even number of digits

Branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2` of
[JasonSandoz/goormaghtigh-lean](https://github.com/JasonSandoz/goormaghtigh-lean).
This branch contains **only** material relevant to step **H2** of reduction
**R1** of the Goormaghtigh conjecture on
[Left to Solve](https://lefttosolve.com/p/Goormaghtigh.goormaghtigh_conjecture#reductions)
(open, 22 points). The `main` branch keeps everything; sibling branches
cover H1 (odd length, Yuan 2005) and H3 (both lengths ≥ 4). The previous
1655-line zone README is preserved as `h2_zones_readme.md`.

Credit convention: theorem guidance by **Gemini (Google) Neon High** is
credited in every submission derived from this work. The spectral-tail
material additionally credits **OpenAI** (formalized cyclic spectral
inequality, `openai/math` @ `d8a83e95f278`) and **Tariolle**
(arXiv:2612.26449).

## The problem

A Goormaghtigh number is an integer that is a repunit (all digits 1) in
two distinct bases, with at least three digits in each. The only known
examples are

$$31 = R_3(5) = R_5(2), \qquad 8191 = R_3(90) = R_{13}(2),$$

where $R_n(b) = 1 + b + \dots + b^{n-1} = (b^n-1)/(b-1)$. The conjecture
says there are no others. Reduction R1 (@tatashbar) splits according to
the digit lengths: H1 = 3 against odd $n$ (Yuan's theorem), **H2 = 3
against even $n$ (this branch, open)**, H3 = both lengths $\ge 4$ (open).

Note both known solutions have odd $n$, so H2 in fact asserts there is
**no** solution at all with $n$ even; the `31 ∨ 8191` disjunction is kept
for uniformity with H1/H3.

## Exact statement to prove (or disprove)

From `lab/tree/R1.lean` (namespace
`OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1`), the exact Lean target:

```lean
/-- Three digits against an even number of digits (open). -/
def H2 : Prop :=
  ∀ x y n : ℕ, 2 ≤ x → 2 ≤ y → x ≠ y → 3 ≤ n → Even n →
    Goormaghtigh.repunit x 3 = Goormaghtigh.repunit y n →
      Goormaghtigh.repunit x 3 = 31 ∨ Goormaghtigh.repunit x 3 = 8191
```

A Left-to-Solve solution is a single file
`proofs/Goormaghtigh.goormaghtigh_conjecture.R1.H2.lean` proving
`OMA.solution : type_of% @…H2`, kernel-accepted, no `sorry`, axioms
⊆ {`propext`, `Classical.choice`, `Quot.sound`}; a disproof proves its
negation as `OMA.disproof`. Alternatively the step may be reduced into
2–4 genuine hypotheses, each becoming its own step. Sub-reductions
already on the site: R1.H2.R1 (@rickmanelius; leaves $y \equiv 0 \pmod 6$
and $y \equiv 2 \pmod{18}$, both open) and R1.H2.R2 (@danwahl; $t=2$
leaf proved, $t \ge 3$ leaf open) — see `lab/tree/R1.H2.R1.lean`,
`lab/tree/R1.H2.R2.lean`.

## Theory and formulas

Desk notation: write $n = 2t$, $y$ = small base, $x$ = large base. The
equation is

$$x^2 + x + 1 = R_{2t}(y) = \frac{y^{2t}-1}{y-1}, \qquad (y-1)(x^2+x+1) = y^{2t}-1.$$

Basic structure (all formalized in the R1.H2.R1 reduction):

- $y$ is even: for odd $y$, $R_{2t}(y)$ is a sum of $2t$ odd terms,
  hence even, but $x^2+x+1$ is odd.
- Factorization: $x^2+x+1 = (y+1)\,R_t(y^2) = R_t(y)\,(y^t+1)$.
- Every prime $p \mid x^2+x+1$ is $3$ or $\equiv 1 \pmod 3$, and
  $9 \nmid x^2+x+1$; hence $y \not\equiv 1 \pmod 3$.
- $(x-y)(x+y+1) = y^3 R_{2t-3}(y)$, with $\gcd$ of the factors dividing
  $2y+1$; so $y = ab$ coprime with $a^3 \mid x-y$, $b^3 \mid x+y+1$.
- $n = 4$ ($t = 2$) is impossible: it reduces to $x^2+x = y^3+y^2+y$,
  a 3-descent on the conductor-19 elliptic curve (closed in-repo,
  `h2_r2_h1.lean`; also the proved R1.H2.R2.H1 leaf).
- Jacobi-symbol obstructions: modulo cyclotomic values $\Phi_k(y)$,
  $4y+1$ (or $8y-7$) must be a square, and quadratic reciprocity moves
  the condition to a fixed modulus (17, 13, 7, 19, 241, …).
- If $y \equiv 2 \pmod 3$ then $y \equiv 2 \pmod 9$, $t$ is odd, and
  every divisor of $t$ is $\equiv 1 \pmod 6$ (so $n \equiv 2 \pmod{12}$,
  $n \ge 14$). This is leaf H2 of R1.H2.R1; leaf H1 is $y \equiv 0
  \pmod 6$, $t \ge 3$.

Norm form used by the spectral tail: with $D = y-1$, $N = 3y+1$,
$X = 2x+1$,

$$(2y^t)^2 - D X^2 = N,$$

so in $K = \mathbb{Q}(\sqrt D)$, $a_1 = X\sqrt D + 2y^t$ and
$b_1 = X\sqrt D - 2y^t$ satisfy $a_1 b_1 = -N$, $a_1 - b_1 = 4y^t$,
and $z_1 = a_1/b_1$ is fed to the cyclic spectral inequality at
$q = 7/4$ (local classes: $p \mid y$ Active, $p \mid N$ Inactive with
jet loss, $p \mid D$ Light, $p \mid X$ and generic $p$ Inactive).

### What is closed, what is open

Closed in this repo (LEAN-GREEN per repo logs, Lean v4.34.1, standard
axioms; base commit `792abeb`):

- **All $y \equiv 2 \pmod 4$, all $t$** (`h2_y_mod4_eq2_kill.lean`).
- **All $y \le 2000$** (`h2_frontier_62_to_2000_rq.lean` + Track B /
  pronic / square remainder).
- Odd $y$, $y \equiv 4 \pmod 6$, prime powers, square $y$,
  Richaud–Degert and small-unit families, most of $3y+1 = m^2$.
- Pronic $y = k(k+1)$ all $k$, **conditional on BHV** for $\ell \ge 15$
  (labelled hypothesis, published but unformalized).

Open remainder: $4 \mid y$, $y > 2000$, $t \ge 6$, surviving only
$y \equiv 0, 8 \pmod{12}$ ($y \equiv 4 \pmod{12}$ is dead since
$y \equiv 1 \pmod 3$). **R1.H2 is not closed.**

### Spectral tail (in progress, uncommitted at time of writing)

`h2_spectral_adapter.lean` (2,743 lines, **not yet in this branch's
commits** — it lives in the working tree of the main clone) adapts the
equation to OpenAI's formalized cyclic spectral inequality. It is
compile-checked clean (zero warnings, axiom-clean, minimal imports)
with all ten adapter obligations discharged, proving

$$t \le 22 \quad (4 \mid y,\ y > 2000,\ y \bmod 12 \in \{0,8\}), \qquad
  t \le 21 \ \text{once } \log y \ge 8.2,$$

conditional **only** on `hg : Global Shape.Local`, discharged upstream
by `global_of_spectral @Spectral.inequality localBridge`. The
798-module upstream closure build (791 modules to compile, 3-wide by
dependency level) is in progress; until it lands, the tail bound is
conditional. It cannot be embedded in a single-file Left-to-Solve
submission as-is (submission pin Lean v4.33.1 vs 4.34.1 here, plus the
798-module closure).

After the tail, the remaining finite landscape is: branch A
$y \equiv 0 \pmod{12}$, $t \in \{6,\dots,22\}$ ($t=22$ only
$y \lesssim 3010$; new prime curves $t \in \{7,11,13,17,19\}$);
branch B $y \equiv 8 \pmod{12}$, $t \in \{7,13,19\}$; plus Zone 3
$t \in \{3,4,5\}$ Chabauty–Coleman conditional on labelled
Selmer/Coleman hypotheses. Composite $t$ does **not** pull back to
lower curves ($d \mid t$ gives only $R_{2d}(y) \mid x^2+x+1$); each
curve $C_t : x^2+x+1 = R_{2t}(y)$ (genus $t-1$) needs its own argument.
See `plan.md`.

## Layout of this branch

- `h2_*.lean` (+ `*_check*.lean` assembled checks and `.log` evidence):
  the H2 proof files — zone carve, frontier, Track B, Eisenstein locks,
  Nagell ladders, pronic/BHV, conductor descent, Chabauty $t=6,8$, …
- `lab/tree/R1.lean`, `lab/tree/R1.H2.R1.lean`, `lab/tree/R1.H2.R2.lean`,
  `lab/tree/proofs-R1.H2.R2.H1.lean`: reduction statements/leaves.
- Shared infrastructure used by H2: `assemble_check.py`, `bgk*.lean`,
  `ct_*.lean`, `quad_ideal_bridge*.lean`, `hensel_split_full.lean`,
  `qadic_aligned*.lean`, `jacobi*.lean`, `c{3,4,5}_mod*_sieve.lean`,
  `composite_*.lean`, `runge*.lean`, `pell1.lean`, `abc*.lean`, …
- `submission/MANIFEST.md`, `submission/build_package.py`: submission
  packaging (no H2 leaf file yet).
- `h2_plan.md` is **stale** (pre-`792abeb`); `plan.md` is current.

## Conventions

- Lean files import only the libraries they need — never
  `import Mathlib` wholesale when specific modules suffice.
- Lean checks are serialized: never two checks at the same time
  (upstream closure modules may build 3-wide by dependency level).
- Conditional results are labelled hypotheses in structures, never
  `sorry`/`axiom`/`native_decide`.
