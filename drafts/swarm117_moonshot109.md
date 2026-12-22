# swarm119 moonshot109 (swarm117 series) — Rauzy induction / interval-exchange renormalization (Masur–Veech / Zorich) on a translation surface (C_t, ω) for the missing generator

One NEW moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git. A killed moonshot is not progress: H2 OPEN
(~84% unconditional / ~58% LTS, judgement, per STATUS.md
2026-12-21 ~12:15 PST), closes=0, delta_paid=0, hard slices
still span gap 1 (t17 4/5, t18 10/11, C19 5/6, GRH-ambient).
This lane moves none of those numbers; it only kills a
producer idea.

## The idea (steelmanned)

Target: one more independent orbit divisor at each hard
slice, e.g. C19, where known divisors span a hyperplane
`S` (dim 5) of the computed Selmer kernel `K` (dim 6) and
no banked generator has raising functional `c5+c6=1`
(moonshot68 header / STATUS gap-1 line).

Pick a holomorphic differential `ω` on `C_t`. Then
`(C_t, ω)` is a translation (flat) surface; a transversal
to the vertical flow has first-return map an interval
exchange transformation (IET) with lengths `λ` and
permutation `π`. Rauzy induction (winner interval absorbs
loser, renormalize) is the renormalization dynamics of
Teichmüller flow on the stratum of differentials
(Masur–Veech measure, Zorich acceleration,
Kontsevich–Zorich cocycle on `H^1`). Hope, in three forms:

1. **Renormalization orbit hits arithmetic.** Run Rauzy
   induction / Teichmüller flow on period coordinates;
   when the renormalized surface is (near-)rational /
   square-tiled, read off a divisor / homology class whose
   mod-2 Selmer coordinate lies outside `S`.
2. **Symbolic frequencies as candidate.** Visit frequencies
   of the IET coding (unique ergodicity, Keane) give exact
   real numbers built from periods of `ω`; round / recognise
   them as Mumford coefficients of a new `u`.
3. **KZ cocycle transport.** Rauzy matrices act on
   `H_1(C_t, Z)` by explicit integer (symplectic) matrices;
   apply them to known orbit divisors to manufacture a
   class outside the known span.

## Distinctness

Grep for
`interval.exchange|rauzy|zorich|masur|translation surface|flat surface|billiard|kontsevich.zorich|teichm`
over `drafts/swarm117_moonshot*.md`, `theories-h2.md`,
`master-theory.md`, `drafts/theories/`, `drafts/theories2/`
(B1–B50 as represented there): **0 hits** (checked before
filling; sibling titles 100–108 re-checked at fill time:
discrete tomography, Jacquet/Kuznetsov, phase retrieval,
Chevalley–Warning/EGZ, cut-and-project, Bridgeland,
Markov-basis MCMC, rough paths, cellular sheaf — none is
this). Nearest neighbours, different mechanisms:
moonshot23 (arithmetic dynamics: dynatomic / small-points
equidistribution on `P^1`, not flat-surface renormalization),
moonshot68 (Ratner/Margulis orbit closures in
`SL_n(R)/SL_n(Z)` — homogeneous dynamics, no IET, no period
coordinates, no stratum), moonshot20 (Belyi/dessin —
topological cover data, no flow), moonshot98 (Morse theory
of the Néron–Tate height on `J_t(R)`), moonshot105
(Bridgeland wall-crossing in `D^b(J_t)`). This lane is
specifically first-return IET + Rauzy winner/loser
renormalization in a stratum of differentials.

## Cheap test (run, inline python3, EXIT:0)

Toy = 2-interval IET (irrational rotation, `α=√2−1`), where
Rauzy induction is exactly the Euclidean algorithm, plus
the C19-shaped linear algebra (`S` hyperplane in `F2^6`):

```text
Rauzy steps on lengths (1-α, α): winner alternates,
lengths shrink (0.586,0.414) -> ... -> (0.017,0.012) in 8 steps,
product of elementary Rauzy matrices has det = 1 at every step.
N=30 rotation coding: alpha-interval with identical coding
  (0.413793103448, 0.416666666667), width 2.874e-03
  rationals p/q in interval (q<2000): 5627
    q even 1832 / q odd 3795 ;  p even 1881 / p odd 3746
F2 relabeling: invertible A sampled=596, A(S)!=S in 589 (98.8%)
dim S=5, dim K=6; abstract complement exists (e.g. 010000, c5+c6=1)
```

## Why this kills it

1. **Renormalization leaves the arithmetic locus.**
   Rauzy induction / Teichmüller flow moves `(C_t, ω)` inside
   its stratum: the renormalized surface is a *different*
   point of the moduli of differentials, with a different
   complex structure and generally a different Jacobian
   `J' ≠ J_t`, defined over `R`/`C` with no `Q`-structure.
   A divisor or rational point produced there has no
   transport back to `J_t` preserving rationality, the
   Abel–Jacobi map, or the 2-primary Selmer local
   conditions that define `K`. The arithmetic locus
   (surfaces whose Jacobian is `J_t` over `Q`) is
   measure-zero in the stratum; Masur–Veech equidistribution
   of a generic Teichmüller orbit is equidistribution
   *away* from any fixed arithmetic point, not toward it.
   The exceptional case (periodic Teichmüller orbit /
   Veech surface) gives affine diffeomorphisms of the flat
   surface, not holomorphic automorphisms of `C_t` over
   `Q`, so it still manufactures no rational divisor.
2. **KZ transport is relabeling, and relabeling fakes the
   raise.** Form (3) only applies an integer matrix to
   homology. Mod 2 that is some `A ∈ GL(6, F2)` applied to
   `S`; the test shows `A(S) ≠ S` for 98.8% of sampled
   invertible `A`, i.e. "a vector outside `S`" is obtained
   by almost any relabeling — but we already know an
   abstract complement exists (`010000` above). What is
   missing is not a vector but a *certificate*: a rational
   divisor on `C_t` whose Selmer coordinate is that vector.
   A topological identification `H_1(X,Z) ≅ H_1(X',Z)`
   between the original and renormalized surfaces preserves
   neither Hodge structure nor Galois action nor local
   Selmer conditions, so the transported class certifies
   nothing about `K`. Any variant that fixes the transport
   to preserve those structures is assuming an automorphism
   of the arithmetic data — i.e. assuming the producer.
3. **Finite IET data cannot pin a discrete F2 invariant.**
   Form (2) needs exact frequencies/periods. But any finite
   coding prefix is shared by an interval of parameters of
   positive width (test: width `2.9e-03` at `N=30`, containing
   rationals of both parities of numerator and denominator).
   So no finite Rauzy/coding computation determines a
   parity-type coordinate like `c5+c6 ∈ F2`; the exact real
   period vector would, but periods of `ω` are transcendental
   data with no finite exact certificate — recognising an
   exact algebraic relation among them *is* finding the
   rational divisor, circularly. Unique ergodicity makes
   frequencies converge to `λ`, never land on a certifiable
   rational candidate at finite time (irrational case), and
   in the rational/square-tiled case the surface is a
   branched cover of a torus, not `C_t` with its Selmer
   kernel (form 1 again).

Each prong kills one form of the proposal; together they
cover orbit-hitting, frequency-reading, and matrix
transport. No variant survives that is still "Rauzy
induction produces the generator" rather than "some other
arithmetic producer, decorated with flat geometry".

## What would revive it

A theorem that a specific `(C_t, ω)` is a Veech surface
whose Veech group action lifts to `Q`-rational
correspondences on `J_t` preserving the Selmer kernel and
moving `S` — that is new arithmetic input about `C_t`,
not IET theory off the shelf, and nothing in the repo
points to it. Absent that: do not staff.

## Friction footer

- Sibling moonshots 100/107/108 were stubs at first check
  and filled during this lane; distinctness was re-verified
  against their final titles at fill time, and rests on the
  full-text grep above, not titles alone. Moonshot110 was
  still a placeholder at fill time — re-grep
  `rauzy|interval.exchange|teichm` before banking if 110
  later claims flat-surface renormalization.
- B1–B50 have no single title index; distinctness vs them
  is by full-text grep over `drafts/theories{,2}/` +
  `theories-h2.md` + `master-theory.md`, so a B-lane using
  this idea under different vocabulary would be missed.
  Smallest fix (repeat of moonshot106's): moonshot ledger
  should carry one-line titles for B1–B50.
- Toy test is mechanism-level (2-IET = rotation; `F2^6`
  hyperplane for C19's 5/6), not H2 data; the kill rests
  on prongs 1–3, with the toy as exact finite witness for
  prongs 2–3. Genus/stratum dimensions for `C_t` were not
  needed and not asserted.
- Placeholder-first worked as intended; no friction there.
