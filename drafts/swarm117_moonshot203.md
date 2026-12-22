# swarm124 moonshot203 (swarm117 series) — Chen–Stein Poisson approximation / Stein's method for the missing generator

One NEW moonshot, cheap exact test run, verdict **KILLED**. No Lean/GHA/git.

Distinctness: title written first. Grep over `drafts/swarm117_moonshot*.md`
(≤202, incl. 200 Brunn–Minkowski/Prékopa–Leindler, 201 Anderson
localization, 202 Baire category) gives 0 hits for
`chen.stein|poisson approx|stein.method|stein's method`. Not in B1–B50
as recorded. Closest neighbours, different mechanisms: moonshot194
(Harris–FKG/Russo–Margulis threshold — correlation inequalities, no
Poisson limit law), moonshot163 (Galton–Watson extinction fixed point),
moonshot152 (Shearer/Loomis–Whitney entropy bounds).

## The idea

Live gaps: C19 orbit-divisor span 5/6 (gap 1), t12 span 5/7 (gap 2).
Let `W` = number of candidates in a producer box landing in the missing
`F2`-coset and passing all prime screens. Hope: model `W` as a sum of
rare, weakly dependent indicators, apply Chen–Stein to get
`W ≈ Poisson(λ)`, `λ = E W`, hence `P(W=0) ≈ e^{-λ} < 1`, so a missing
generator exists once the box is large enough that `λ` is moderately
large — existence without enumeration.

## Cheap test (run, exact)

Toy congruence model with perfectly correlated screens: `x` uniform mod
100, `k` screens all equivalent to the single parity condition "`x`
even" (one `F2` condition read `k` ways — the analogue of many screens
all probing the same missing-coset parity). `W = k·1[x even]`,
`λ = k/2`:

```
k=2  lambda=1  Var=1   Var/lambda=1   P(W=0)=1/2  Poisson e^-lambda=0.367879
k=4  lambda=2  Var=4   Var/lambda=2   P(W=0)=1/2  Poisson e^-lambda=0.135335
k=6  lambda=3  Var=9   Var/lambda=3   P(W=0)=1/2  Poisson e^-lambda=0.049787
k=8  lambda=4  Var=16  Var/lambda=4   P(W=0)=1/2  Poisson e^-lambda=0.018316
k=20 lambda=10 Var=100 Var/lambda=10  P(W=0)=1/2  Poisson e^-lambda=0.000045
k=2 b2=1 ; k=4 b2=6 ; k=8 b2=28   (Chen-Stein dependence term b2)
```

## Why it dies (structural, three independent reasons)

1. **The dependence is the whole problem, and it is not weak.** All
   candidates are tested against the *same* known span, the *same*
   missing coset, in the *same* field, with screens at primes whose
   splitting is governed by that field — the dependency graph is
   essentially complete, so the Chen–Stein error terms `b1+b2+b3` are
   `O(λ²)`, not `o(1)`. The toy shows the failure is not a constant
   factor: `P(W=0)=1/2` for every `k` while `e^{-λ}→0`, and already at
   `k=2` the first two moments match Poisson exactly (`Var=λ=1`) yet
   `P(W=0)=1/2 ≠ e^{-1}`. Matching `λ` (even `λ` and `Var`) proves
   nothing about `P(W=0)` without a dependence bound, and a dependence
   bound here *is* equidistribution of candidates in the missing coset
   — the arithmetic content we don't have. Chen–Stein assumes away the
   gap.
2. **There is no probability space.** `W` for the actual C19/t12 boxes
   is a fixed integer, and extensive producer boxes (incl. non-monic
   `a=2`) have already returned no hit for C19: the empirical `W=0`
   on searched boxes is data, and a Poisson heuristic predicting
   `P(W=0)≈e^{-λ}` with `λ` fitted from box size is either falsified
   by those searches or has `λ` so small it predicts nothing. A limit
   law for an invented random model cannot override an exact
   enumeration result, nor extend it to unsearched boxes.
3. **No certificate.** Even a valid `P(W>0)>0` in some model names no
   generator, gives no coefficient bound, no screen/span verification,
   and nothing Lean-checkable. The gaps need a named orbit divisor (or
   a proof of absence in a box); distributional approximation pays
   nothing toward span, saturation, cond2, Coleman, or δ_class.

Do not retry with Stein's method for normal approximation (same
dependence/type errors, plus `W` is a count whose zero is the question,
not a fluctuation), with Poisson–Dirichlet/compound-Poisson fits
(fitting the correlation post hoc still names no generator), or with
"random candidate" sampling justified by Chen–Stein (sampling is just
enumeration with worse coverage; the searched boxes already cover it).

Salvage: none for H2. (The `k=2` line is a reusable caution: moment
matching `Var=λ` does not license a Poisson `P(W=0)`.)

## Friction footer

- Title-first worked: file created with title only before the test;
  200/201/202 titles were on disk at distinctness-check time, so the
  ≤202 claim is checked, not assumed.
- Smallest rule kept: grep mechanism keywords
  (`chen.stein|poisson approx|stein.method`), and verify the three
  immediately preceding moonshot titles explicitly since parallel lanes
  land them during the run.
