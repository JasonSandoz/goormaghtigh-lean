# swarm122 moonshot199 (swarm117 series) — Littlewood–Offord / Halász anti-concentration of signed Mumford-coefficient sums for the missing generator

One NEW moonshot, cheap exact test run, verdict **KILLED**. No Lean/GHA/git.

Distinctness: grep over `drafts/swarm117_moonshot*.md` (≤198, title written
first) gives 0 prior hits for Littlewood / Offord; "Halász" occurs once,
in moonshot82's distinctness grep list (Halász mean-value theorem for
Dirichlet polynomials — a different theorem from Halász anti-concentration
for signed sums). Not in B1–B50 as recorded. Closest neighbours, different
mechanisms: moonshot129 (hypercontractivity/noise smoothing of the
bad-root indicator), moonshot152 (Shearer/Loomis–Whitney entropy),
moonshot155 (Gaussian comparison/generic chaining — suprema, not point
mass of signed sums).

## The idea

Live gaps: C19 orbit-divisor span 5/6 (gap 1), t12 span 5/7 (gap 2). A
candidate generator is a Mumford pair in a coefficient box cut by prime
screens; it must land in a prescribed missing coset of the known span in
the Selmer kernel (an `F2`-quotient: 1 missing dimension at C19, 2 at t12).
Model the screen/coset statistic as a signed sum `S = Σ ε_i a_i`,
`ε_i = ±1`, over `g ≤ 11` coefficients. Littlewood–Offord / Halász
anti-concentration says `P(S ∈ I) = O(1/√g)` for any short interval `I`
(when the `a_i` are nonzero / not too additively structured). Hope: mass
cannot concentrate on the already-known coset / bad values, so a survivor
in the missing coset is forced once the box is large enough — an existence
proof replacing enumeration, or at least a rigorous density lower bound
for the missing coset to size the search box.

## Cheap test (run, exact)

Exact enumeration of all `2^g` sign vectors, three coefficient profiles:

```
g=6  ones:    max point mass 20/64   = 0.312500  support 7
g=6  1..g:    max point mass 5/64    = 0.078125  support 22
g=6  powers2: max point mass 1/64    = 0.015625  support 64
g=8  ones:    max point mass 70/256  = 0.273438  support 9
g=8  1..g:    max point mass 14/256  = 0.054688  support 37
g=8  powers2: max point mass 1/256   = 0.003906  support 256
g=11 ones:    max point mass 462/2048 = 0.225586 support 12
g=11 1..g:    max point mass 70/2048  = 0.034180 support 67
g=11 powers2: max point mass 1/2048   = 0.000488 support 2048
LO scale sqrt(2/(pi*g)): g=6: 0.3257, g=8: 0.2821, g=11: 0.2406
F2 parity analogue: target hits exactly 1/2 of all sign vectors (g=6,11)
```

## Why it dies (structural, three independent reasons)

1. **Wrong direction of inequality.** Littlewood–Offord is an *upper*
   bound on concentration: no value gets too much mass. We need a *lower*
   bound: the prescribed missing coset gets some mass among actual
   screen survivors. The reverse inequality is false in general — the
   `powers2` row is the counterexample in miniature: perfectly
   anti-concentrated (max mass `2^-g`), yet any prescribed target value
   has mass `≤ 2^-g`, i.e. anti-concentration is exactly what makes a
   specified target *rare*, not forced. Existence in a named coset needs
   a local-limit / equidistribution input with arithmetic structure of
   the `a_i` (which is the sieve/screen analysis already in hand), not
   an anti-concentration theorem.
2. **The target is `F2`, where the theorem is vacuous.** The missing
   coset is cut out by `F2`-linear functionals on the Selmer kernel. For
   a single parity functional the sign model gives exactly `1/2` hits
   (table, last line) with no `1/√g` content; reduction mod 2 destroys
   the real-line interval structure LO/Halász is about. Any map from
   real signed sums to the `F2` coset either factors through parity
   (vacuous) or is an unjustified modelling choice.
3. **Conditioning on screens voids the probability space.** LO assumes
   independent uniform signs. Our candidates are deterministic lattice
   points conditioned on passing prime screens — precisely a conditioning
   that can concentrate mass arbitrarily (the screens are chosen to kill
   the known span's complement patterns). No independence, no product
   measure, no theorem. And at `g ≤ 11` the LO scale `0.24–0.33` is not
   even small: it would not separate cosets at the densities in play
   (`1/2` at C19, `1/4` at t12) if it applied.

Salvage: none for H2. As a heuristic sanity check it only restates that
unconditioned random candidates spread out — already assumed by the box
search sizing. Pays nothing toward span, saturation, cond2, Coleman, or
δ_class. Do not retry with Erdős–Littlewood–Offord refinements,
Halász-type structure theorems, or mod-`p` LO analogues: reasons 1–2 are
direction/type errors, not constant-factor losses.

## Friction footer

- Title-first worked: file created with title before any test, so a
  parallel lane can see the claim. Friction: moonshot197 was a
  "TBD title (filling)" stub and 198 not yet on disk at grep time, so
  distinctness vs 197/198 rests on their eventual titles not colliding
  with Littlewood–Offord — main should re-grep at fold time.
- Smallest rule kept: grep the *mechanism* keywords (Littlewood, Offord,
  Halász) not just the headline noun, and check whether a hit is a real
  prior use or only a distinctness-list mention (moonshot82 case).
