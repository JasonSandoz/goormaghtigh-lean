# Goormaghtigh R1.H3.R1.H3 — the general odd-repunit case

Branch: `Goormaghtigh.goormaghtigh_conjecture.R1.H3.R1.H3`
Status: **open**, 7 points on Left to Solve. This branch contains only files
relevant to this step; `main` holds everything.

## The problem

The Goormaghtigh conjecture says the only integers that are repunits
(strings of 1's) of length ≥ 3 in two distinct bases are

$$31 = R_3(5) = R_5(2), \qquad 8191 = R_3(90) = R_{13}(2),$$

where $R_n(y) = 1 + y + \dots + y^{n-1} = \dfrac{y^n-1}{y-1}$.

Reduction R1 (@tatashbar) splits by digit lengths; **H3** is the case where
both representations have ≥ 4 digits. Reduction R1.H3.R1 (@galkatz373)
normalizes $2 \le x < y$ (so $4 \le n < m$ by monotonicity) and splits on
parity of the common value. **This step, H3, is the odd-repunit case with
both bases ≥ 3**: the general equation $R_m(x) = R_n(y)$, $3 \le x < y$,
with coprimality and size constraints preloaded by the parent reduction.
(Sibling H1 is the even-repunit case; sibling H2 is $x = 2$.)

## Exact statement to prove (or disprove)

The hypothesis, exactly as defined in `lab/tree/R1.H3.R1.lean`
(namespace `OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H3_R1`):

```lean
def H3 : Prop :=
  ∀ x y m n : ℕ, 3 ≤ x → x < y → 4 ≤ n → n < m →
    (Odd x → Odd m) → (Odd y → Odd n) →
    (repunit x m).Coprime (x * y) →
    x ^ (m - 1) < y ^ n → y ^ (n - 1) < x ^ m →
    (y - 1) * (x ^ m - 1) = (x - 1) * (y ^ n - 1) →
    repunit x m = repunit y n →
    False
```

with `repunit x m = ∑ i ∈ Finset.range m, x ^ i` (upstream
`Goormaghtigh.repunit`, formal-conjectures). The conclusion is `False`:
both known solutions have a 3-digit representation and are excluded by
`4 ≤ n`. A disproof is a single tuple $(x, y, m, n)$ satisfying every
hypothesis.

Caveat: the exact submission-file target form (`theorem OMA.solution :
type_of% …` in `proofs/Goormaghtigh.goormaghtigh_conjecture.R1.H3.R1.H3.lean`)
has not been verified against the live step page; the `def H3` above is
verbatim from the repo copy of the accepted reduction file. Verify the
target before submitting. No `sorry`, no extra axioms (only `propext`,
`Classical.choice`, `Quot.sound`), no `native_decide`.

## Theory and formulas

The equation and its equivalent forms:

$$R_m(x) = R_n(y), \qquad (y-1)(x^m - 1) = (x-1)(y^n - 1), \qquad
3 \le x < y,\ 4 \le n < m.$$

- **Parity forcing (preloaded).** The common value is odd. If $x$ is
  odd, $R_m(x) \equiv m \pmod 2$, so $m$ odd; likewise $y$ odd forces
  $n$ odd. Even bases are unconstrained by parity. (The both-odd-bases,
  both-even-lengths case makes the value even and is sibling H1.)
- **Coprimality (preloaded).** $\gcd(R_m(x), x) = 1$ since
  $R_m(x) \equiv 1 \pmod x$, and $\gcd(R_m(x), y) = \gcd(R_n(y), y) = 1$;
  hence $\gcd(R_m(x), xy) = 1$. Every prime divisor $p$ of the common
  value satisfies $x^m \equiv 1$, $y^n \equiv 1 \pmod p$ with
  $p \nmid xy$, so $\operatorname{ord}_p(x) \mid m$,
  $\operatorname{ord}_p(y) \mid n$, and $p \equiv 1$ modulo both orders.
- **Size window (preloaded).** $x^{m-1} < R_m(x) = R_n(y) < y^n$ and
  $y^{n-1} < R_n(y) = R_m(x) < x^m$. Taking logs:
  $(m-1)\log x < n \log y$ and $(n-1)\log y < m \log x$, pinning
  $m/n \approx \log y / \log x > 1$.
- **Fencepost exclusion (proved in this repo).** $R_n(y) = R_{2n-1}(x)$
  has no solutions for $n \ge 4$ (`fencepost.lean`; also inlined in
  `submission/Goormaghtigh.goormaghtigh_conjecture.R1.H3.R2.lean`).
  Here that removes the length pair $m = 2n - 1$ outright.
- **Gap-two exclusion (proved in this repo, even lengths).** Odd bases
  differing by 2 with even lengths have no equal repunits
  (`gap2.lean`); in this odd-value branch it still removes the
  corresponding $y = x + 2$ pattern where lengths are even.
- **Primitive prime divisors (Zsigmondy / Bang).** $R_m(x)$ has a
  primitive prime divisor $p \equiv 1 \pmod m$ (order of $x$ mod $p$
  exactly $m$), except $(x, m) = (2, 6)$ — excluded since $x \ge 3$ —
  and $m = 2$ cases. This $p \mid R_n(y)$, so
  $\operatorname{ord}_p(y) \mid n$ and $p \equiv 1 \pmod{\operatorname{ord}_p(y)}$.
  Symmetrically a primitive prime divisor $q \equiv 1 \pmod n$ of
  $R_n(y)$ divides $R_m(x)$. The tension: a prime $\equiv 1 \pmod m$
  whose $y$-order divides the smaller $n < m$, and vice versa. If
  $m$ is prime, $p \ge 2m + 1$ and $p \mid R_n(y) < y^n$ bounds
  $m$ against $y^n$; the real content is in the order congruences.
- **Composite lengths factor.** If $d \mid m$, $R_d(x) \mid R_m(x) =
  R_n(y)$; if $d \mid n$, $R_d(y) \mid R_m(x)$. Also
  $\gcd(R_a(x), R_b(x)) = R_{\gcd(a,b)}(x)$ when $\gcd(a,b)$ is odd
  (with a factor 2 correction in general), so shared length factors
  force shared repunit divisors in both bases.
- **LTE.** For $p \mid x - 1$, $p \nmid x$: $v_p(R_m(x)) = v_p(m)$
  under the usual side conditions ($p$ odd, or $p = 2$ with
  $x \equiv 1 \pmod 4$ / $m$ even variants). Since $R_m(x) = R_n(y)$,
  valuations at primes dividing $x-1$ or $y-1$ must match on both
  sides — strong constraints linking $m, n$ to $x-1, y-1$.
- **Cross equation.** $(y-1)(x^m-1) = (x-1)(y^n-1)$ is the form suited
  to $S$-unit / abc arguments: $x^m$ and $y^n$ are multiplicatively
  close. Effective abc would bound solutions (`abc-nat1.lean`,
  `abc2.lean` are the repo's conditional abc interface, not yet
  Lean-checked end-to-end). Unconditional closure likely needs the
  primitive-divisor/order argument plus modular sieves, or
  Bilu–Hanrot–Tzanakis-type results for fixed length pairs $(m, n)$,
  where $R_m(x) = R_n(y)$ is a curve of genus growing with $m, n$.
- **Nagell–Ljunggren neighbours.** $(y^n-1)/(y-1) = z^q$ has only the
  known solutions $(y,n,z,q) = (3,5,11,2), (7,4,20,2), (18,3,7,3),
  (-19,3,7,3)$; `beal-nagell-ljunggren-main.tex` is background.

## Files on this branch

- `lab/tree/R1.lean`, `lab/tree/R1.H3.R1.lean` — parent reductions;
  the exact `H3` definition lives in the latter.
- `fencepost.lean`, `gap2.lean`, `jay-h3-fencepost-and-h2-filters.md` —
  proved exclusions ($m = 2n-1$; gap-two patterns) that strengthen
  this leaf.
- `submission/Goormaghtigh.goormaghtigh_conjecture.R1.H3.R2.lean`,
  `submission/MANIFEST.md` — competing H3 reduction whose leaves are
  this branch's leaves strengthened by the exclusions above.
- `abc-nat1.lean`, `abc2.lean` — conditional abc interface.
- `beal-nagell-ljunggren-main.tex` — background.
- `agent.txt`, `assemble_check.py` — Left-to-Solve brief and check
  assembly tooling.
- `plan.md` — work plan (template; this branch is untouched so far).

## Rules

Minimal imports only (never wholesale `import Mathlib` in new files);
Lean checks are serialized by the orchestrator — do not run concurrent
checks. Credits: reduction @galkatz373, R1 @tatashbar; repo work
@JasonSandoz with Gemini (Google) Neon High theorem guidance.
