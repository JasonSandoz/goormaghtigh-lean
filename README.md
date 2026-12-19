# Goormaghtigh R1.H3.R1.H2 — the Mersenne–repunit case

Branch: `Goormaghtigh.goormaghtigh_conjecture.R1.H3.R1.H2`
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
parity of the common value. **This step, H2, is the odd-repunit case with
the smaller base $x = 2$**: a Mersenne number that is also a repunit of
length ≥ 4 in a larger base.

## Exact statement to prove (or disprove)

The hypothesis, exactly as defined in `lab/tree/R1.H3.R1.lean`
(namespace `OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H3_R1`):

```lean
def H2 : Prop :=
  ∀ y m n : ℕ, 3 ≤ y → 4 ≤ n → n < m →
    (Odd y → Odd n) →
    (y - 1) * (2 ^ m - 1) = y ^ n - 1 →
    2 ^ m - 1 = repunit y n →
    False
```

with `repunit y n = ∑ i ∈ Finset.range n, y ^ i` (upstream
`Goormaghtigh.repunit`, formal-conjectures). Note the conclusion is
`False`: the known solutions $31 = 2^5-1 = R_3(5)$ and
$8191 = 2^{13}-1 = R_3(90)$ have $n = 3$ and are excluded by `4 ≤ n`, so
this branch claims **no solutions at all**. A disproof is a single tuple
$(y, m, n)$ satisfying every hypothesis.

Caveat: the exact submission-file target form (`theorem OMA.solution :
type_of% …` in `proofs/Goormaghtigh.goormaghtigh_conjecture.R1.H3.R1.H2.lean`)
has not been verified against the live step page; the `def H2` above is
verbatim from the repo copy of the accepted reduction file. Verify the
target before submitting. No `sorry`, no extra axioms (only `propext`,
`Classical.choice`, `Quot.sound`), no `native_decide`.

## Theory and formulas

The equation and its equivalent forms:

$$2^m - 1 = R_n(y) = 1 + y + \cdots + y^{n-1}, \qquad
(y-1)(2^m - 1) = y^n - 1, \qquad 3 \le y,\ 4 \le n < m.$$

- **Parity forcing.** $2^m-1$ is odd. If $y$ is odd, $R_n(y) \equiv n
  \pmod 2$, hence $n$ odd — this is the `Odd y → Odd n` hypothesis,
  already discharged by the parent reduction. If $y$ is even, no parity
  constraint on $n$.
- **Size window.** $y^{n-1} < R_n(y) < y^n$ gives
  $(n-1)\log_2 y < m < n \log_2 y + 1$ roughly; in particular
  $2^{m-1} < y^n < 2^{m+1}$-type bounds pin $m/n \approx \log_2 y$.
- **Fencepost exclusion (proved in this repo).** $R_n(y) = R_{2n-1}(x)$
  has no solutions for $n \ge 4$ (`fencepost.lean`; also inlined in
  `submission/Goormaghtigh.goormaghtigh_conjecture.R1.H3.R2.lean`).
  Here that removes the length pair $m = 2n - 1$ outright.
- **Primitive prime divisors (Zsigmondy / Bang).** $R_n(y)$ has a
  primitive prime divisor $p \equiv 1 \pmod n$ (order of $y$ mod $p$
  exactly $n$), except for $(y, n) = (2, 6)$ and the $n = 2$,
  $y + 1$ a power of 2 case — neither applies here since $y \ge 3$,
  $n \ge 4$ (the $(y,n)$ with $n$ prime and $y \equiv 1$ exceptions
  still yield $p \equiv 1 \pmod n$ or $p \mid n$). Such a $p \mid 2^m-1$
  forces $\operatorname{ord}_p(2) \mid m$ and
  $p \equiv 1 \pmod{\operatorname{ord}_p(2)}$; combined with
  $p \equiv 1 \pmod n$ this constrains $m$ against $n$. Symmetrically a
  primitive prime divisor of $2^m - 1$ is $\equiv 1 \pmod m$
  (for $m \ne 1, 6$) and divides $R_n(y)$, so the order of $y$ mod $p$
  divides $n$ — the two congruences fight unless $m, n$ share structure.
- **Composite lengths factor.** If $d \mid n$, $R_d(y) \mid R_n(y)$; if
  $d \mid m$, $2^d - 1 \mid 2^m - 1$. So $R_d(y) \mid 2^m-1$ for every
  $d \mid n$, and each such divisor's primitive part is
  $\equiv 1 \pmod d$. Reducing to prime $n$ (resp. prime $m$) is
  usually the first move, at the cost of a stronger equation.
- **LTE.** For odd $y$ and odd $n$:
  $v_2(y^n - 1) = v_2(y-1) + v_2(n) = v_2(y-1)$, consistent with
  $v_2((y-1)(2^m-1)) = v_2(y-1)$ — no contradiction, but $p$-adic
  valuations are rigid: $v_p(R_n(y)) = v_p(n)$ when $p \mid y - 1$,
  $p \nmid y$, under the usual LTE side conditions.
- **Nagell–Ljunggren neighbours.** $(y^n-1)/(y-1) = z^q$ has only the
  known solutions $(y,n,z,q) = (3,5,11,2), (7,4,20,2), (18,3,7,3),
  (-19,3,7,3)$. Our equation is the "$z^q$ replaced by $2^m-1$"
  cousin; `beal-nagell-ljunggren-main.tex` is background reading.
- **abc finiteness.** $(y-1)(2^m-1) = y^n - 1$ is an exponential
  Diophantine of $S$-unit type; effective abc would bound solutions
  (`abc-nat1.lean`, `abc2.lean` are the repo's conditional abc
  interface, not yet Lean-checked end-to-end). Unconditional closure
  likely needs the primitive-divisor/order argument plus modular
  sieves, or a Bilu–Hanrot–Tzanakis-type result for the fixed-$n$
  curves $2^m - 1 = R_n(y)$.

## Files on this branch

- `lab/tree/R1.lean`, `lab/tree/R1.H3.R1.lean` — parent reductions;
  the exact `H2` definition lives in the latter.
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
