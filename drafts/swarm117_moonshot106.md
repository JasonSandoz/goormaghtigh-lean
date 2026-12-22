# swarm119 lane17 moonshot106 — Algebraic statistics: Diaconis–Sturmfels Markov-basis MCMC on the Mumford fiber

One NEW moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git. Ceilings whole: H2 OPEN, closes=0,
delta_paid=0; hard slices still span gap 1 (C19 5/6,
t17/t18 per STATUS/ledger, GRH labels stand). This lane
moves none of those numbers; it only kills a producer idea.

## The idea

Encode a candidate Mumford `u` (coefficient/support vector
`x >= 0`) by linear sufficient statistics `A x = b`:
weight, degree, coefficient-sum, and the Selmer-coordinate
functionals. Algebraic statistics (Diaconis–Sturmfels 1998)
says: a Markov basis for `A` — moves in `ker_Z A` generating
the toric ideal `I_A` — connects every fiber
`{x >= 0 : A x = b}`. So: start at a known orbit divisor,
walk the fiber by Markov moves (MCMC with the usual
Metropolis correction), and wait to land on a point whose
coordinate vector is outside the known span (e.g. C19
`c5+c6=1`), instead of enumerating coefficient boxes
(the exhausted C19 boxes run to ~1.6e9 points, hits=0,
per `drafts/swarm116_moonshot_ledger.md`).

## Distinctness

Grep for `markov basis|algebraic statistic|diaconis-sturmfels|toric markov`
over `drafts/`, `theories-h2.md`, `master-theory.md`
(B1–B50 live in `drafts/theories{,2}/` + `theories-h2.md`):
only hit is `swarm117_moonshot74.md` listing
"markov basis / algebraic statistic" among terms with
**0 hits / not used there**. No B1–B50 or swarm117
moonshot 1–105 uses it. Nearest neighbours, and why this
is not them: moonshot2/45 (stochastic local search /
annealing — heuristic energy descent, no fiber-connectivity
theorem), moonshot11 (percolation cluster exploration),
moonshot12 (Gröbner/XL on the MQ system — solves equations,
does not sample a toric fiber), moonshot74 (matroid basis
exchange — linear-algebraic, no toric ideal / MCMC),
moonshot96 (Ehrhart/Barvinok counting of lattice points —
counts a polytope, does not walk a fiber). The mechanism
here — toric Markov basis + fiber MCMC — is new to the list.

## Cheap test (run, mechanism-level, exact enumeration)

The Mumford condition is quadratic, not linear: existence
of `v` with `v^2 ≡ f_t (mod u)` is a system of quadratic
equations in the coefficients. Markov connectivity is a
theorem about the **linear** fiber only. Toy model with
exactly that shape, enumerated in full (python3, <0.1s):

- `x ∈ {0,1}^4`, `A = [1 1 1 1]`, fiber `A x = 2` (6 points).
- Quadratic (Mumford-like) condition `Q(x) = x1x2 + x3x4 = 1`.
- Raising functional `ℓ(x) = x3` (analogue of `c5+c6`:
  0 on the known point, 1 on the missing one).
- Markov basis for `A`: moves `e_j − e_k`, `j ≠ k`.

Result:

```
fiber 6 points;  M = {Q=1} = {(1,1,0,0), (0,0,1,1)}, ell = 0, 1
fiber components under Markov moves:        1   (theorem holds)
M-induced components (moves staying in M):  2   (disconnected)
valid Markov moves out of M points: 8, staying in M: 0
```

Every single Markov move from a Mumford-valid point leaves
the Mumford locus. The known point `(1,1,0,0)` and the
raising point `(0,0,1,1)` are in the same fiber but are
connected only through non-Mumford intermediates.

## Why this kills it (dilemma, not just the toy)

1. **Walk must leave M.** If the walk ranges over the whole
   fiber, Markov connectivity buys nothing over any other
   fiber sampler: acceptance of a step as a *candidate*
   still requires the quadratic Mumford check, and the hit
   rate is `|M ∩ fiber| / |fiber|` with no gradient toward
   `ℓ=1`. At H2 scale that density is the thing box
   enumeration already measured as ~0 (1.6e9-point C19 box,
   hits=0). This collapses to moonshot2/45-style stochastic
   search with extra toric machinery.
2. **Restricting to M disconnects.** If moves are required
   to stay Mumford-valid, the connectivity theorem no
   longer applies — toy: 2 components, 0/8 moves stay in M.
   No guarantee the raising component is reachable at all.
3. **Encoding ℓ in A blocks the target; encoding M in A
   is the original problem.** If the raising functional
   (or any functional vanishing on the known span) is a row
   of `A`, it is invariant under every Markov move, so
   `ℓ=1` is unreachable from known generators by
   construction. If instead `A` is enlarged (Veronese-style
   monomial features) so `A x = b` encodes the quadratic
   Mumford equations, the "fiber" in feature space contains
   non-realizable feature vectors, moves leave the image of
   the feature map, and computing the Markov basis is a
   toric Gröbner computation — moonshot12 territory, with
   Markov complexity known to be unbounded in general even
   for small `A`. No cheap basis, no certificate.

Any one of (1)–(3) suffices; together they cover every
variant of the proposal (sample fiber / walk inside M /
encode constraints in A).

## What would revive it

A Markov-type basis for the **quadratic** Mumford ideal
itself (moves preserving `v^2 ≡ f_t mod u`, not just linear
statistics) with a connectivity theorem on the raising
slice — that is a new theorem, not algebraic statistics
off the shelf, and nothing in the repo points to one.
Absent that: do not staff.

## Friction footer

- Sibling moonshots 97–105 were still stubs at check time,
  so distinctness vs those numbers rests on the full-text
  grep above (only moonshot74's unused-terms list hits),
  not on their titles. Re-grep before banking if a sibling
  later claims Markov/algebraic-statistics.
- B1–B50 have no single title index; distinctness was
  checked by full-text grep over `drafts/theories/`,
  `drafts/theories2/`, `theories-h2.md`, `master-theory.md`
  rather than a ledger — a B-lane using the idea under
  different vocabulary would be missed. Smallest fix:
  moonshot ledger should carry one-line titles for B1–B50.
- Toy test is mechanism-level (quadratic-vs-linear), not
  H2 data; the kill rests on the dilemma in (1)–(3), with
  the toy as the exact finite witness for (2).
