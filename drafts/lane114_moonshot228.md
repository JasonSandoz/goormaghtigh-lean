# Moonshot 228 (lane114) — Legendre continued-fraction convergent forcing on the Pell norm `U²−(y−1)X²=3y+1`

Verdict: **KILLED** (proved for all `t ≥ 1`, `y ≥ 2`; exact computation
corroborates, including on the actual `t=1` solution family).
Salvage: none beyond the already-known norm reformulation.
`delta_paid=0, closes=0`. H2 OPEN; t12 span 5/7 gap 2 / C19 span 5/6
gap 1 stand. No git, no local Lean; this file is the only write.

## Novelty / distinctness

Mechanism is Diophantine approximation: Legendre's theorem on
continued-fraction convergents applied to `√(y−1)`. Grep over
`drafts/*moonshot*.md` for `continued fraction|legendre.*convergent|
partial quotient|pell`: no hits for this mechanism (only
Riemann–Hurwitz / Markov–Hurwitz false friends, moonshots 4/10/68).
Not BDDF kernel, covering, unit, kappa, spectral tightening,
Jacobian factor, or cyclotomic; not the Eisenstein-reciprocity locks
226/227. Honest caveat: the norm identity below is **not** new — it is
the abc triple `(y−1)(2x+1)² + (3y+1) = 4y^{2t}`
(`drafts/batchP_P08_abc.md`) and the `Q(√(y−1))` norm of B11
(`drafts/pdf_breakthroughs.md`). What is new here is only the
convergent-forcing attack on it, and it dies.

## The moonshot

Hypothetical H2 solution `x²+x+1 = R_{2t}(y) = (y^{2t}−1)/(y−1)`,
`X = 2x+1`, `U = 2y^t`, `d = y−1`. Then

```
d·X² = 4y^{2t} − 3y − 1,   i.e.   U² − d·X² = 3y + 1.        (∗)
```

The norm `3y+1` is tiny relative to `U² = 4y^{2t}` (ratio
`~ y^{1−2t}`). Hope: `U/X` is therefore an exceptionally good rational
approximation to `√d = √(y−1)`, so by Legendre's theorem
(`|α − p/q| < 1/(2q²)` ⇒ `p/q` a convergent) `U/X` must be a
continued-fraction convergent of `√(y−1)`. Convergents of `√d` are
rigid: denominators grow by the period, the maximal partial quotient
`2⌊√d⌋` occurs only at period end, and a convergent with
`U = 2y^t` a pure power would force `2y^t` to sit in the period
structure of `√(y−1)` — plausibly impossible for the hard slices
`t = 12, 19` except for tiny `y`, cracking H2 elementarily.

## Kill: wrong scale — the approximation constant grows like `(3/2)√y`

Continued fractions care about the **absolute** constant
`E := X²·|√d − U/X|`, not the relative norm ratio. From (∗),
`U/X > √d` and

```
E = X(3y+1) / (U + X√d) = (3y+1) / (U/X + √(y−1)).
```

Now `X² = 4R_{2t}(y) − 3 > 4y^{2t−1}` (since `R_{2t}(y) > y^{2t−1}`),
so `U/X = 2y^t/X < √y`, and `√(y−1) < √y`. Hence for every
`t ≥ 1`, `y ≥ 2`:

```
E > (3y+1)/(2√y) = (3/2)√y + 1/(2√y) ≥ 2.47…   (y = 2; increasing in y)
```

Legendre needs `E < 1/2`: missed by a factor `> 3√y`, growing
without bound. Worse, `E > 1` alone proves `U/X` is **never** a
convergent of `√(y−1)` at all: for a convergent `p_n/q_n`,
`q_n²|α − p_n/q_n| < 1/a_{n+1} ≤ 1`. (Fraction is reduced:
`gcd(U,X)=1`, since a prime dividing `X` and `U=2y^t` is odd, divides
`y`, but then `X² = 4R_{2t}(y)−3 ≡ 4·1−3 = 1 (mod p)`, contradiction.)
So there is no period forcing, no partial-quotient constraint, no
best-approximation property to exploit — the small norm `3y+1` is
exactly cancelled by the large denominator scale `X ~ 2y^t/√y`.
The same computation kills the semiconvergent variant: intermediate
fractions approximate worse than convergents, and `E > 2.47` is
already worse than every convergent.

## Exact test (inline python3, stdlib; no file written)

1. Actual solutions, `t=1` family `y = x²+x` (`R₂(y)=y+1=x²+x+1`):
   identity (∗) verified exactly, and `E` computed via
   `E = X(3y+1)/(U+X√(y−1))`:

   ```
   x     y        U²−(y−1)X²   3y+1      E          E/√y
   2     6        19           19        4.098301   1.673124
   3     12       37           37        5.485385   1.583494
   5     30       91           91        8.395058   1.532721
   10    110      331          331       15.824830  1.508838
   100   10100    30301        30301     150.757774 1.500096
   1000  1001000  3003001      3003001   1500.750781 1.500001
   ```

   On genuine solutions `E ~ (3/2)√y → ∞`: the hoped-for forcing
   fails on solutions themselves, not just hypothetically.

2. Hard slices, real `X = √(4R_{2t}(y)−3)` (no integrality assumed),
   `t ∈ {12, 19}` (identical `E` to 6 dp — `E` is `t`-independent at
   this scale since `U/X → √y`):

   ```
   y     E          E/√y
   2     3.500000   2.474874
   3     3.535534   2.041241
   5     4.000000   1.788854
   10    5.166667   1.633843
   100   15.125819  1.512582
   ```

3. Sweep `y = 2..199`, `t ∈ {2, 12, 19}`: `min E = 3.3987` (t=2,
   y=2) / `3.5000` (t=12,19, y=2), `max E = 21.2490`;
   count of `E < 0.5` (Legendre threshold) = **0** in all three
   sweeps, consistent with the proved bound `E > (3y+1)/(2√y)`.

## Verdict

KILLED in full generality, not just in range: the Pell-norm
smallness is relative (`y^{1−2t}`) while Legendre/convergent forcing
needs absolute smallness (`E < 1/2`), and the two scales differ by
exactly the factor `~3√y` that the denominator `X ~ 2y^t/√y`
introduces. No filter salvage: `E > 2.47` holds for every
hypothetical solution and every non-solution alike, so it eliminates
no `(t, y)`. Do not re-staff as Hurwitz/Markov–Lagrange-spectrum or
best-approximation variants — same constant `E`, same kill.

RESULT moonshot228 mechanism=legendre_cf_convergent_forcing_pell_norm novel=1 norm_identity_known=1 E_lower_bound=(3y+1)/(2sqrt_y) E_min_sweep=3.3987 legendre_threshold=0.5 E_below_threshold=0/594 t1_solutions_E_over_sqrt_y->1.5 verdict=KILLED delta_paid=0 closes=0 EXIT:0

Friction: first candidate (coprime split `R_t(y)·(y^t+1)`, each factor
an Eisenstein norm) was dropped pre-test — already in-tree as
cyclotomic-factor norms (`drafts/batchP_P17_cyclotomic.md`) and
excluded by the brief; grep-before-propose caught it, but only after
designing it. Smallest fix applied: novelty-grep the mechanism nouns
before deriving anything.
