# swarm119 moonshot168 (swarm117 series) — Worst-case optimal joins / AGM fractional-edge-cover bound (Atserias–Grohe–Marx, GenericJoin) for the missing generator

Status: **KILLED** (exact: fractional edge cover is trivial here, AGM bound
degenerates to the single best screen; plus wrong logical type).
No Lean/GHA/git. delta_paid=0, closes=0. Nothing here touches saturation,
cond2, Coleman fusion, or delta_class.

## Distinctness

Grepped `worst-case optimal|AGM bound|fractional edge cover|Yannakakis|
conjunctive quer|GenericJoin|database join` over swarm117 moonshots 1–167
and theories/theories2 (B1–B50): zero hits. Nearest neighbours are
different mechanisms: 58 Bernstein batch-gcd screening (arithmetic batching,
no join hypergraph), 74 matroid intersection, 89 hypergraph containers,
21 digit DP / transfer matrix, 33 A* pruning, 49 MILP branch-and-cut.
None is database theory: conjunctive-query hypergraph, fractional edge
cover, AGM bound `|join| <= prod |R_i|^{x_i}`, GenericJoin.

## The idea, steelmanned

Gap-1 slices (known orbit span one short of Selmer kerDim): t12 6/7,
t17 4/5, t18 10/11, C19 5/6. Model each prime screen as a relation
`R_p` on the Mumford variables — degree-2 case `u = y^2 + a y + b`,
`v = c y + d`, `R_p = {(a,b,c,d) mod p : v^2 = f_t mod u}`, or just the
good `(a,b)` pairs. The survivors of all screens are the join
`R_{p1} ⋈ R_{p2} ⋈ ...` (CRT-lifted to a common modulus). AGM says the
join size, and GenericJoin's runtime, are bounded by
`prod |R_i|^{x_i}` for any fractional edge cover `x` of the query
hypergraph — for sparse queries (triangle query: `N^{3/2}` from three
size-`N` relations) this beats naive enumeration by a polynomial factor.
Hope: pick screens so the exponents `x_i` sum to `< 1` in effect,
enumerate box survivors (or prove there are none outside the known
span) far cheaper than the Mumford box, closing the gap by exhaustion.

## Cheap exact test: the cover is trivial, the bound is one screen

The query hypergraph here has the worst possible shape for AGM: **every
hyperedge is the full variable set.** A prime screen couples all Mumford
coefficients jointly — `A(a,b), B(a,b)` (remainder of `f_t` mod `u`) and
`2cd - a c^2 = A`, `d^2 - b c^2 = B` involve `a,b,c,d` together; in the
`(a,b)`-only formulation each `R_p` is a subset of the full `(a,b)`
space. There are no low-arity relations on proper variable subsets
carrying screen information (projections of `R_p` are not screens).

Fractional edge cover LP: minimise `sum x_i` s.t. for every variable,
`sum_{i ni var} x_i >= 1`, `x_i >= 0`. Since every edge contains every
variable, every constraint is the same constraint `sum x_i >= 1`.
Optimum is exactly `sum x_i = 1`, attained by `x = 1` on a single edge.
Hence the best AGM bound is

    |join| <= min_p |R_p|        (lifted to the common modulus),

i.e. "scan the single most selective screen, probe the rest" — exactly
the existing sieve, with no polynomial-factor saving. The triangle-query
magic needs edges that are proper subsets; here arity = #variables.

Exact numbers (degree-2 screen, `drafts/crack4.py:remainder_mod_quad`,
existence of `(c,d) mod p`; full enumeration mod p):

| t | p=5 good (a,b) | p=7 | p=11 | p=13 |
|---|---|---|---|---|
| 17 | 8/25 | 25/49 | 41/121 | 74/169 |
| 19 | 12/25 | 24/49 | 51/121 | 67/169 |

Lift `p = 5,7,11` to `M = 385` in the `(a,b)` formulation: lifted
relation sizes at t17 are `47432, 75625, 50225` (box `M^2 = 148225`), so
AGM certifies only `|join| <= 47432`; the actual join (CRT product
`8*25*41`) is `8200` — the bound is 5.8x loose and, more importantly,
box-scale. At t19: bound `62475`, actual `14688`, 4.3x loose. In the
`(a,b,c,d)` formulation it is worse: t17 bound `153063750` vs actual
join `111996` (1367x loose), because lifting a 4-ary relation inflates
it by `(M/p)^4`. Adding more screens never improves the AGM bound
below the single best lifted screen, while the true survivor count
keeps dropping by the product of densities — the bound cannot even
*see* the sieve's actual power, let alone exceed it.

## Why it is dead in principle, not just numerically

1. **Relations are predicates, not input tables.** AGM optimality is
   relative to input size `sum |R_i|`. Our `R_p` is defined by a cheap
   arithmetic predicate; materialising it over the box costs box-scale
   work and box-scale storage (`|R_p| ~ rho_p * |box|`). A join
   algorithm that must read its input tables therefore starts at
   `Omega(rho_min * |box|)` — one full screen pass — before doing
   anything. The predicate form (evaluate screen on the fly, early-exit)
   is strictly better and is what the sieve already does. WCOJ solves
   the problem "tables given, join huge intermediate"; ours is
   "predicate given, tables huge".
2. **Decomposing into low-arity relations is just evaluation.**
   Splitting the screen via the recurrence `y^k = p_k y + q_k`,
   `p_{k+1} = q_k - a p_k`, `q_{k+1} = -b p_k` gives a chain hypergraph
   whose join is variable elimination along the chain — i.e. computing
   `A(a,b), B(a,b)` per candidate, `O(t)` arithmetic. GenericJoin on
   that hypergraph re-derives the remainder computation with join
   overhead and intermediate tables of size `~p^3` per step. No new
   pruning appears; the chain has no cycles for AGM to exploit.
3. **Wrong logical type anyway.** Even a free, exact join only
   enumerates survivors *inside the chosen box at the chosen Mumford
   degree*. The missing generator may need degree `g = t-1` and large
   coefficients (t9's D1 was degree 8, found late); absence of
   survivors in a box is not saturation, and presence still owes
   Selmer coordinates, saturation, and Coleman fusion. Join speed
   changes none of: box bound, delta_class, cond2. delta_paid=0.

Residual value: none beyond a reminder that screen ordering by
selectivity (`rho_p`) is already the optimal "join order" here.
Do not dispatch follow-ups.

## Friction footer

- Friction: distinctness still rests on title scan + keyword grep over
  167 files (166/167 were title-pending/filling at read time); a
  one-line moonshot registry (number + title + verdict) would make
  this one grep. Title-first rule followed here.
- Friction: none in tooling; exact screen counts reused
  `crack4.remainder_mod_quad` and ran in <3 s. No Lean/GHA/git touched,
  per brief. This is a killed moonshot, not H2 progress; % unchanged.
