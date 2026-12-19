# Goormaghtigh — Reduction `R1.H1.R1` (@Oceanswave)

Branch: `Goormaghtigh.goormaghtigh_conjecture.R1.H1.R1`
Left to Solve: https://lefttosolve.com/p/Goormaghtigh.goormaghtigh_conjecture.R1.H1.R1
Status: reduction accepted on site; child **H1 proved**, child **H2 open** (11 pts).
This branch contains only files relevant to this reduction; `main` holds everything.

## The problem

The Goormaghtigh conjecture: the only integers with repunit representations
of length at least 3 in two distinct bases are 31 and 8191, where the repunit
of length $n$ in base $x$ is

$$R_n(x) = 1 + x + \cdots + x^{n-1} = \frac{x^n-1}{x-1}, \qquad
31 = R_3(5) = R_5(2), \quad 8191 = R_3(90) = R_{13}(2).$$

Reduction R1 (@tatashbar) splits by length: H1 = length 3 vs odd length,
H2 = length 3 vs even length, H3 = both lengths $\ge 4$ (see `lab/tree/R1.lean`).
This branch is a sub-reduction of **R1.H1** (the odd-length case, classically
Yuan 2005).

## Exact statements

Parent step R1.H1, in Lean (module `OMAReductions.R_Goormaghtigh_goormaghtigh_conjecture_R1`,
definition `H1`; mirrored in `lab/tree/R1.lean`):

```lean
def H1 : Prop :=
  ∀ x y n : ℕ, 2 ≤ x → 2 ≤ y → x ≠ y → 3 ≤ n → Odd n →
    Goormaghtigh.repunit x 3 = Goormaghtigh.repunit y n →
      Goormaghtigh.repunit x 3 = 31 ∨ Goormaghtigh.repunit x 3 = 8191
```

Reduction R1.H1.R1 (@Oceanswave) proves `H1 → H2 → R1.H1` from two hypotheses:

- **H1 — PROVED** on Left to Solve (implication form; no separate step page).
- **H2 — OPEN**, 11 pts, exact statement:

```lean
∀ x y k : ℕ, 2 ≤ y → y < x → (x ^ 2 + x + 1) * (y - 1) + 1 = y ^ (2 * k + 5) →
  x = 5 ∨ x = 90
```

Proving H2 (in a file `proofs/Goormaghtigh.goormaghtigh_conjecture.R1.H1.R1.H2.lean`
with `theorem OMA.solution : type_of% …H2`, no `sorry`/extra axioms), together
with the already-proved H1 and the reduction implication, closes R1.H1.
A disproof would instead prove the negation as `OMA.disproof`.

## Theory and formulas

Since $R_3(x) = x^2+x+1$ and $(y-1)R_n(y) = y^n - 1$, the H2 equation is
exactly the odd-length Goormaghtigh equation with length $n = 2k+5 \ge 5$:

$$(x^2+x+1)(y-1) + 1 = y^{2k+5} \iff x^2+x+1 = R_{2k+5}(y).$$

The two solutions are $(x,y,k) = (5,2,0)$ giving 31 and $(90,2,4)$ giving 8191;
H2 asserts there are no others with $2 \le y < x$. Useful reformulations:

- Norm form: with $D = y-1$, $N = 3y+1$, $X = 2x+1$, completing the square
  gives a Pell-type norm equation in $\mathbb{Q}(\sqrt{y-1})$
  (quadratic-order descent).
- Size: $x^2 \approx y^{2k+5}/(y-1)$, so $x \approx y^{k+2}\sqrt{y/(y-1)}$;
  $y < x$ is automatic except in small cases.
- Known proof routes for the odd case (Yuan 2005; this repo's H1 work):
  Padé approximation (Bennett–Gherga–Kreso style) for large base/length —
  a nonzero integer divisible by a large power of 2 but too small to exist;
  quadratic-order $q$-adic alignment + class-group certificates for small
  bases; Ramanujan–Nagell for $y=2$; Runge square-squeezing for small
  lengths $2k+5 \in \{5,7,9,11,13\}$.

## Files on this branch

Odd-case proof ecosystem relevant to H2: `h1_complete_jay.lean` (assembly),
`bgk*.lean` (Padé/BGK tracks), `composite_certs.lean`/`composite_helpers.lean`
(small-base certificates), `qadic_aligned*.lean`, `quad_ideal_bridge*.lean`,
`hensel_split_full.lean` (quadratic-order machinery), `runge1/2.lean`,
`small_bases_3_4_7.lean`, `gap2*.lean`, `pell1.lean`, `jacobi*.lean`,
`abc*.lean`, `badprime.lean`, `case35.lean`, `chunk1.lean`, `bench13.lean`,
`trackC_wiring.lean`, `lab/tree/R1.lean` (parent reduction statements),
`research-record.md`, and the two `jay-*.md` theory notes.
Note: some files import modules by concatenation names (e.g. `bgk4`,
`hensel_split`) — see `plan.md`. Lean files should import only the libraries
they need, never wholesale `import Mathlib` where specific modules suffice.
