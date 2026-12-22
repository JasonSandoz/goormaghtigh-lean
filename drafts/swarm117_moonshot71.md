# swarm117 lane134 moonshot71 — Chip-firing / sandpile critical group of the coordinate cube

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write (test
script `/tmp/m71_test.py`). **A killed moonshot is not
progress:** H2 OPEN, span gap 1 at t17 (4/5), t18 (10/11),
C19 (5/6, missing functional φ = c5+c6 per sibling lanes),
delta_paid=0, closes=0, all GRH/Stage-1 labels whole.

## Distinctness

Grepped `drafts/swarm117_moonshot*.md`, `theories-h2.md`,
`master-theory.md`, `drafts/theories/*.md`,
`drafts/theories2/*.md` for `chip-firing|sandpile|critical
group|Kirchhoff|effective resistance|electrical network|
spanning tree|Matrix-Tree`: **0 hits**. Not in
theories/B1–B50 or swarm117 moonshots on disk as far as the
corpus shows. Nearest neighbours are distinct mechanisms:
moonshot46 (Okounkov/SAGBI valuative semigroup — tropical
Jacobian territory, no chip-firing dynamics or critical
group), moonshot51/53 (graph cuts — s–t min-cut on the
bad-root energy, no Laplacian/critical-group structure),
moonshot11 (percolation clusters), moonshot24 (belief
propagation). Chip-firing's specific claim — the abelian
sandpile stabilization / odometer and the critical group
K(G) (recurrent configurations, order = number of spanning
trees by Kirchhoff) canonically produce a distinguished
divisor class — is none of those.

## The moonshot

For a gap-1 slice (C19: kerDim 6, known orbit span S of dim
5, missing coset φ = c5+c6 = 1; t17: 4/5; t18: 10/11), build
the coordinate cube Q_d (d = kerDim; vertices F₂^d, edges =
flip one coordinate), or more ambitiously a graph whose
vertices are Mumford-box candidates. Run chip-firing:
hope that (a) stabilization (abelian property: order of
firings irrelevant, odometer function canonical) of some
natural seed configuration lands on a recurrent configuration
whose mod-2 reduction lies in the missing coset and is
Mumford-realizable (v² ≡ f mod u), producing the missing
generator with no box search; or (b) the critical group
K(Q_d) — whose order τ(Q_d) is a spanning-tree count —
has a canonical 2-torsion / index-2 feature matching the
span index 2, certifying the missing functional.

## Cheap test (run, EXIT:0)

Exact computation for d = 5, 6, 11 (t17/C19/t18 kerDims):
τ(Q_d) from the Laplacian spectrum (eigenvalues 2k,
multiplicity C(d,k)); Q₆ coset sizes; chip-firing
stabilization with a sink on 200 random configurations,
checked against translation by a = (0,0,0,0,1,0) (φ(a) = 1,
so translation swaps the known/missing cosets and is a
graph automorphism); mod-2 fibres of stable configurations;
effective resistance between adjacent vertices (spectral
formula).

```text
d=5 vertices=32 tau_digits=20 v2(tau)=46
d=6 vertices=64 tau_digits=46 v2(tau)=103
d=11 vertices=2048 tau_digits=2082 v2(tau)=3719
coset sizes 32 32 max_stable_total_no_sink 320
phi(a)= 1 phi(sink)= 0 phi(sink+a)= 1
stabilize_commutes_coset_swap_with_moved_sink 200/200
stable_mod2_fiber_each=3^64 uniform: True
R_adjacent= 21/256 0.08203125
RESULT moonshot71 stabilization_commutes_coset_swap=1 stable_mod2_uniform=1 sink_choice_arbitrary=1 new_arithmetic_input=0 verdict=KILLED EXIT:0
```

## Why killed (structural dichotomy)

1. **Cube graph: symmetry forbids distinguishing the
   cosets.** Q_d is vertex-transitive; translation by any
   a with φ(a) = 1 is a graph automorphism swapping the
   known span coset and the missing coset. Stabilization
   commutes with automorphisms (test: 200/200, sink moved
   along), recurrence, odometer, energy, effective
   resistance (21/256 for every adjacent pair) are all
   graph invariants — so every output is exactly as
   compatible with φ = 0 as with φ = 1. The only way to
   break the symmetry is an arbitrary seed/sink choice
   (test: sink at origin has φ = 0, its translate φ = 1;
   the pairs (Q₆, sink) are isomorphic), and an arbitrary
   choice carries no reason for the resulting configuration
   to satisfy the nonlinear Mumford condition, which
   chip-firing never checks. Also without a sink,
   stabilization need not even exist (stable total ≤ 320
   on Q₆); the sink is extra non-arithmetic input.
2. **Mod-2 reduction carries no selection.** Stable
   configurations (0..5 chips per vertex on Q₆) reduce
   mod 2 with every fibre of F₂⁶ hit exactly 3⁶⁴ times
   (test) — uniform, so "recurrent/stable then reduce"
   prefers no coset and no representative.
3. **Critical-group order is the wrong invariant.**
   v₂(τ(Q_d)) = 46/103/3719 for d = 5/6/11 — enormous,
   a pure function of d, with no index-2 feature tied to
   the arithmetic span; τ knows nothing about f_t, local
   Selmer conditions, or which functional is missing
   (φ = c5+c6 at C19 vs other slices).
4. **Arithmetic graph: the cost is the search.** If edges/
   weights are defined from Mumford data (bad-root
   adjacency, local conditions) to break symmetry, building
   the graph already enumerates/scores the box, and
   recurrent configurations of that graph still have no
   theorem relating them to v² ≡ f (mod u) — that relation
   would be the whole content, i.e. a restatement of the
   missing-generator problem, not a solution. (Weighted
   Laplacian / resistance variants inherit the same gap;
   cf. graph-cut moonshots 51/53, already killed on the
   bad-root energy.)

Revival condition (none met): a theorem identifying
recurrent configurations of an arithmetically defined graph
— constructible without enumerating the Mumford box — with
Selmer/Mumford-realizable classes, with φ read off the
critical group. Absent that, do not staff.

## Friction footer

- Friction: first stabilization attempt (no sink) did not
  terminate — random configs had total chips > 5·64 = 320,
  above the max stable total, so chip-firing fires forever
  on a closed graph; killed and reran with a sink. That
  failure is itself part of the kill (sink = arbitrary
  symmetry-breaking input), recorded above rather than
  hidden.
- Friction: novelty check needed the full theories +
  theories2 + swarm117 corpus; several earlier candidates
  (tropical/Berkovich, Cassels–Tate, quadratic Chabauty,
  Heegner) were already staffed/killed there. Rule kept:
  grep the mechanism name across all three corpora before
  writing, not just swarm117 titles.
- No Lean/GHA/git/CAS-heavy run; only `/tmp/m71_test.py`
  (exact integer/Fraction arithmetic, <4s) and this file.
