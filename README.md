# Goormaghtigh.goormaghtigh_conjecture.R1.H2.R1.H2

Branch for exactly one Left to Solve leaf: **R1.H2.R1.H2** (open, 11 pts),
the `y ≡ 2 (mod 18)` case ("branch B") of the even-length Goormaghtigh
problem. This branch keeps only files relevant to this leaf; everything
else lives on `main`.

Credits: @JasonSandoz; Gemini (Google) Neon High — theorem guidance;
reduction R1.H2.R1 by @rickmanelius; spectral-tail material after
OpenAI (openai/math, cyclic spectral inequality) via Tariolle
(arXiv:2612.26449).

## The problem

The Goormaghtigh conjecture: the only integers with two repunit
representations in distinct bases (length ≥ 3) are 31 and 8191.
Reduction R1 splits by length parity; R1.H2 is the even-length case
`repunit x 3 = repunit y n`, `n` even. Writing `n = 2t`:

$$x^2 + x + 1 = R_{2t}(y) = 1 + y + \dots + y^{2t-1} = \frac{y^{2t}-1}{y-1},$$

with `y` the small base and `x` the large base. Both known solutions
(31, 8191) have odd `n`, so H2 expects **no solutions at all**.
Reduction R1.H2.R1 (@rickmanelius, in `lab/tree/R1.H2.R1.lean`) proves
every hypothetical solution satisfies a long list of constraints and
splits by `y mod 3`: H1 is `y ≡ 0 (mod 6)`; **this branch is H2,
`y ≡ 2 (mod 3)`**, sharpened to `y ≡ 2 (mod 18)`.

## Exact statement to prove (Lean 4)

Verbatim from `lab/tree/R1.H2.R1.lean`
(namespace `OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H2_R1`):

```lean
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

A solution is a proof of this `H2` (no `sorry`, no extra axioms, no
`native_decide`); together with the sibling leaf H1 it closes R1.H2 via
`theorem main : H1 → H2 → OMA.…_R1.H2` in the same file. A disproof
would exhibit `x, y, t` satisfying every hypothesis with
`repunit x 3 = repunit y (2t)`.

## Theory

Why the hypotheses look like this (all proved in the reduction file):

- **Parity/mod 3.** `x²+x+1` is odd, so `y` is even. Every prime
  `p ∣ x²+x+1` is `3` or `≡ 1 (mod 3)` (order of `x mod p` is 3), and
  `9 ∤ x²+x+1`; hence every divisor prime to 3 is `≡ 1 (mod 3)`.
  Since `y+1 ∣ R_{2t}(y)`, `y ≢ 1 (mod 3)`. In branch B,
  `3 ∣ y+1` exactly once, forcing `x ≡ 1 (mod 3)` and `y ≡ 2 (mod 9)`,
  i.e. `y ≡ 2 (mod 18)` with `y` even.
- **The exponent.** `R_{2t}(y) = (y+1)·R_t(y²) = R_t(y)·(y^t+1)`.
  `R_t(y²) ≡ t (mod 3)` is prime to 3 and divides `x²+x+1`, so
  `t ≡ 1 (mod 3)`; even `t` would make `y^t+1 ≡ 2 (mod 3)` divide
  `x²+x+1`, impossible, so `t` is odd: `t ≡ 1 (mod 6)`, `n = 2t ≡ 2
  (mod 12)`. The same argument on divisors gives `d ∣ t ⇒ d ≡ 1
  (mod 6)`; in particular `t` has no prime factor `≡ 5 (mod 6)` and
  `t = 1` or `t ≥ 7`. (`t = 2`, i.e. `n = 4`, dies by coprime cubes:
  `(x-y)(x+y+1) = y³`.)
- **Cube split.** `(x-y)(x+y+1) = y³·R_{2t-3}(y)` and
  `gcd(x-y, x+y+1) ∣ 2y+1` is prime to `y`, so `y = ab` coprime with
  `a³ ∣ x-y`, `b³ ∣ x+y+1`. Also `x(x+1) ≡ y+y² (mod y³)` and
  `x²+x+1 ≡ 2t (mod y-1)`.
- **`y-1` nonsquare, `y ≥ 20`.** With `D = y-1`, `N = 3y+1`,
  `X = 2x+1`: `(2y^t)² - D·X² = N`. If `D = s²` this factors and
  bounds `2y^t ≤ 3y+1`, impossible for `t ≥ 2` — this also kills
  `y = 2` (Ramanujan–Nagell). With `y ≡ 2 (mod 18)`, `y ≥ 20`.
- **Jacobi obstructions (Lebesgue-style).** Modulo a cyclotomic value
  `Φ_k(y)` the repunit collapses to `y+1`, so `4y+1 = (2x+1)²` is a
  square there; quadratic reciprocity (`4y+1 ≡ 1 (mod 4)`) moves the
  symbol to a fixed modulus: `Φ_4` gives `J(4y+1|17) ≠ -1`
  (`y mod 17 ∈ {0,2,3,4,5,6,8,12,13}`), `Φ_3` gives the mod-13 set,
  `Φ_6` (after removing the factor 3, using `y = 18q+2`) the mod-7
  set, `Φ_12` gives `J(4y+1|241) ≠ -1`.

### Where this branch stands

Repo results (on `main`, relevant slices kept here): `y ≡ 2 (mod 4)`
is closed for all `t` (`h2_y_mod4_eq2_kill.lean`), and all `y ≤ 2000`
are closed. So branch B's open remainder has `4 ∣ y`; combined with
`y ≡ 2 (mod 18)` that means

$$y \equiv 20 \pmod{36}, \qquad y > 2000, \qquad t \equiv 1 \pmod 6,\ t \ge 7.$$

**Spectral tail.** `h2_spectral_adapter.lean` (2,743 lines,
compile-checked clean, standard axioms only) adapts OpenAI's
formalized cyclic spectral inequality at `q = 7/4` to this equation.
With `a₁ = X√D + 2y^t`, `b₁ = X√D - 2y^t` in `K = ℚ(√D)`
(`a₁b₁ = -N`, `a₁-b₁ = 4y^t`, `z₁ = a₁/b₁`), local jet gains at
primes dividing `y` (active), `N`, `D`, `X` sum against the
Archimedean term to give, conditional only on
`hg : Global Shape.Local` (798-module upstream closure build in
progress):

$$t \le 22 \ \text{for } y > 2000, \qquad t \le 21 \ \text{for } \log y \ge 8.2.$$

On branch B (`t ≡ 1 (mod 6)`, every divisor `≡ 1 (mod 6)`) this
leaves exactly

$$t \in \{7, 13, 19\},$$

three fixed curves `C_t : x²+x+1 = R_{2t}(y)` of genus `t-1`
(6, 12, 18). Composite `t` does not pull back to smaller curves
(`d ∣ t` gives only divisibility `R_{2d}(y) ∣ x²+x+1`), but branch B
has no composite `t` left anyway. Remaining work: discharge `hg`,
then kill `C_7, C_13, C_19` (rank/Selmer reconnaissance, Chabauty at
`p = 2`, Eisenstein/cyclotomic cuts, sieves from the preloaded
residue constraints). See `plan.md`.

## Formulas

- Equation: `x² + x + 1 = (y^{2t} - 1)/(y - 1)`, `y ≡ 2 (mod 18)`,
  `t ≡ 1 (mod 6)`, `∀ d ∣ t, d ≡ 1 (mod 6)`, `y ≥ 20`, `y < x`.
- Factorizations: `R_{2t}(y) = (y+1)·R_t(y²) = R_t(y)·(y^t + 1)`.
- Norm form: `(2y^t)² - (y-1)(2x+1)² = 3y + 1`.
- Cube split: `(x-y)(x+y+1) = y³·R_{2t-3}(y)`, `y = ab`,
  `gcd(a,b) = 1`, `a³ ∣ x-y`, `b³ ∣ x+y+1`.
- Spectral constants: `q = 7/4`, slope
  `S₊(q) = 2(α√q - 1)/(q-1) ≈ 0.7364` with `α = (4/3)^{-1/8}`,
  surplus over `2/3` ≈ `0.0697`; budget `(7/4) ≈ -0.5239`,
  overhead `½log 3 + max(0, log 3 + budget) ≈ 1.1241`.
- Open remainder: `y ≡ 20 (mod 36)`, `y > 2000`, `t ∈ {7, 13, 19}`
  (tail bound conditional on `hg`).

## Files on this branch

- `lab/tree/R1.H2.R1.lean` — exact leaf statement + proved reduction.
- `h2_spectral_adapter.lean`, `h2_spectral_tail_audit.md`,
  `h2_cyclic_signatures.md` — spectral tail `t ≤ 22 / 21`.
- `h2_y_mod4_eq2_kill.lean`, `h2_y_mod4_eq0_local_obstruction*.lean`,
  `h2_frontier_62_to_2000_rq*.lean`, `h2_zone_carve.lean`,
  `h2_zones1_to_4_master*.lean`, `h2_free_kills.lean`,
  `h2_free_aligned*.lean` — closed regions / zone carve.
- `h2_eisenstein_*.lean`, `jacobi205.lean`, `jacobi257.lean` —
  Eisenstein locks and Jacobi sieves.
- `h2_half_period_nagell*.lean`, `h2_neg_norm_nagell*.lean`,
  `h2_real_quad_theory1.lean`, `h2_small_unit_and_squares*.lean`,
  `h2_conductor_descent*.lean`, `quad_ideal_bridge.lean`,
  `hensel_split_full.lean`, `h2_3y_plus_1_square*.lean`,
  `h2_theory1_sign_and_sqbase.lean` — quadratic-field machinery.
- `h2_trackB*.lean`, `gen_h2_trackB_certs.py`,
  `lab/h2-trackb-audit.md` — small-base (`y ≤ 60`) certificates.
- `h2_ct_algebra.lean`, `h2_architectureA_hypotheses.lean`,
  `h2_abc_reduction.lean`, `h2_zone5_cuts*.lean` — curve/abc routes.
- `h2_plan.md`, `h2_check_queue.md`, `assemble_check.py`,
  `submission/MANIFEST.md` — process.

Rules: minimal Mathlib imports only (never wholesale `import Mathlib`);
Lean checks serialized, one at a time (orchestrator-run).

## Status log

- 2026-12-18: OPEN. Spectral adapter complete conditional only on
  `hg` (798-module closure build in progress, ~438/798 at last
  check); branch B reduces to C7/C13/C19 plus finite y≤3640 sieve
  (Python-killed, Lean owed) once hg lands. C7 field class number 1
  certified unconditionally (PARI bnfcertify). See `plan.md` (living)
  and `dead_end.md` (consult before retrying routes).
