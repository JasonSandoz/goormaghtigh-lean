# swarm119 moonshot167 (swarm117 series) — Gaussian-process Bayesian optimisation / kriging expected-improvement for the missing generator

Status: **KILLED (cheap exact/numeric toy + structural).** No Lean/GHA/git.
closes=0, delta_paid=0. Distinct from B1–B50 and swarm117 moonshots
1–166 by title/keyword check (nearest neighbours: 18 learned ML
ranking, 35 MCTS, 66 diffusion sampling, 164 conformal prediction —
none is GP/kriging Bayesian optimisation with an acquisition rule).

## Target

Gap-1 slices (t12 6/7, t17 4/5, t18 10/11, C19 5/6 known orbit-divisor
span) need one more generator in the missing coset, or a saturation
certificate that none exists in the box. Moonshot: treat a Mumford
candidate `u` in the box as a point `x` in coefficient space, define a
black-box score `f(x)` = number of prime screens passed (or negative
bad-root count), fit a Gaussian process with an RBF/Hamming kernel
over coefficients, and adaptively query the next candidate by expected
improvement (EI) / GP-UCB. Hope: smoothness of `f` lets ~hundreds of
queries find the survivor that enumeration of the box cannot reach,
and posterior variance certifies the unexplored remainder.

## Cheap test (run locally, Python, <30 s)

Arithmetic toy with the same local structure as a screen score:
`x ∈ [0, 8192)`, `s(x) = #{p ≤ 43, p odd : Legendre(x,p) = +1}`
(13 primes, mean 5.930, sd 1.799). Neighbour correlations and a GP
(kernel-ridge posterior mean, 200 train / 1000 test, Hamming-RBF
kernel, λ=1) at four lengthscales:

```
lag 1 corr -0.1704    lag 2 corr -0.0643    lag 3 corr +0.0324
lag 4 corr -0.1720    lag 8 corr -0.0647    lag 16 corr -0.1699
Hamming-1 corr -0.1232  (53248 pairs)
GP ls 0.5  test R^2 -0.0086  corr -0.0898
GP ls 1    test R^2 -0.1447  corr -0.1136
GP ls 2    test R^2 -0.1540  corr -0.0925
GP ls 4    test R^2 -0.0836  corr -0.0609
```

Every lengthscale is **worse than predicting the mean** (R² < 0).
Neighbour correlation is not merely absent, it is negative — the
residue-class anti-correlation mod small primes — so the GP's core
assumption (nearby coefficients ⇒ similar score, exploitable by EI)
is false in exactly the regime that matters. The only real structure
is periodic mod `p` for each screen prime, which is CRT/screen
information the existing sieve already uses exactly; a kernel built
on residues mod `p` is the screen itself, not a surrogate for it.

## Why dead in principle

1. **Wrong output type.** A GP posterior is a distribution over a
   real-valued score. H2 needs an element of the missing
   F₂-coset (explicit Mumford pair + Selmer coordinates) or a proof
   none exists. EI can at most reorder queries; the certificate
   still comes from exact screens/Coleman, unchanged.
2. **No saturation.** Posterior variance at unqueried points is
   > 0 for any non-degenerate kernel, so "GP says no survivor
   remains" is never a proof. Certifying absence still requires
   querying/screening everything the sieve already screens.
3. **No-free-lunch ceiling.** Absent true smoothness (refuted
   above), adaptive acquisition is a permutation of the box: with
   `s` survivors in a box of size `N` at unknown locations,
   P(hit in first `q` queries) = `1 − C(N−s,q)/C(N,q)` for *any*
   score-based adaptive rule under random relabelling — identical
   to random ordering. GP adaptivity buys nothing the arithmetic
   doesn't already encode.
4. **Cost anti-pattern.** GP refits are O(n³) Cholesky in the
   number of queries and inherently sequential, destroying the
   batch/vectorised screening (cf. moonshot58 batch gcd) that makes
   the current sieve cheap per candidate. It pays cubic overhead to
   order queries worse than the exact screens order them.

Residual value: none for the proof, and negative as a search
heuristic (R² < 0 on the toy). Do not dispatch follow-ups; if a
ranker is ever wanted, exact partial screen scores dominate any
surrogate of them.

## Friction footer

- Friction: title-first rule followed, but distinctness check
  required grepping ~160 moonshot titles; 163/165/166 were still
  TBD/filling at read time, so distinctness vs in-flight lanes
  rests on titles present, not final bodies.
- Friction: naive pure-Python GP solve (200×200 Gauss elimination,
  no numpy path taken) took ~27 s and backgrounded — cheap-test
  scripts should cap train size at ~100 or use closed-form toys to
  stay in the foreground.
- Friction: none in tooling otherwise; no Lean/GHA/git touched.
