# swarm119 moonshot175 (swarm117 series) — Koebe–Andreev–Thurston circle packing / discrete uniformization for the missing generator

Status: **KILLED (cheap, exact nonplanarity + rigidity/type obstruction).**
No Lean/GHA/git. closes=0, delta_paid=0. Not progress; a
tested-and-killed moonshot.

## Target

The gap-1 slices (t17 4/5, t18 10/11, C19 5/6, t12 6/7 known orbit
span) need one more independent generator: an exact element of a
finite F2 span quotient, equivalently a Mumford `u` satisfying exact
algebraic relations and surviving the prime screens. Any producer
must output that discrete object, with a certificate.

## The moonshot

Koebe–Andreev–Thurston (KAT): every planar triangulation is the
tangency graph of a circle packing in the sphere, unique up to
Möbius transformation; Andreev's version prescribes dihedral angles
of a hyperbolic polyhedron. Proposal: build a graph with vertices =
Mumford candidates + prime screens (or orbit divisors), edges =
incidence (candidate passes / is killed by screen), compute the
discrete-uniformization packing, and read the missing generator off
an extremal radius / radius ratio / Andreev angle — the "tightest"
circle supposedly singling out the missing coset, with tangency as a
rigid certificate.

Distinctness: title scan of moonshot1–174 plus keyword grep
(`koebe|andreev|circle packing`, no hits in repo `.md` files before
this file) — nearest neighbours are Rauzy/translation surfaces
(109, flat geometry), tropical/Berkovich (140), TDA (36); none is
discrete uniformization. Not in B1–B50 by the same grep.

## Cheap test (exact, run locally in Python, <1 s)

Toy incidence instance, candidates `{0,30,60}`, screens `{2,3,5}`,
edge iff screen divides candidate:

```
candidates=[0, 30, 60] screens=[2, 3, 5]
incidence edges=9 (complete bipartite K3,3: True)
vertices v=6; planar bipartite bound e <= 2v-4 = 8; 9 > 8 => nonplanar
general planar bound 3v-6=12 (not violated; bipartite refinement is the killer)
n=100 maximal planar e=3n-6=294: params 3n=300, tangencies 294, minus Mobius 6 => rigid (0-dim) when maximal
```

## Why it dies

1. **Nonplanarity (faithful encoding impossible).** KAT requires a
   planar (triangulated) tangency graph. The candidate–screen
   incidence graph contains K3,3 whenever three candidates are each
   incident to the same three screens — the toy above is the exact
   minimal instance (9 edges > bipartite planar bound 2v−4 = 8), and
   in the real sieve, where far more than three candidates survive
   any given three screens, such a subgraph is unavoidable. So no
   circle packing has this tangency graph. Pruning edges/vertices
   to a planar subgraph discards screens — i.e. discards exactly the
   constraints defining a survivor — and the choice of pruning is
   arbitrary; any "missing generator" read off afterwards was put
   in by the pruning choice, not produced by uniformization.

2. **Rigidity = no new information.** When the graph *is* a planar
   triangulation, the packing is unique up to Möbius maps: radii are
   a function of the combinatorics alone (parameter count above:
   3n − (3n−6) − 6 = 0). The output therefore contains nothing not
   already in the input graph; if the graph encoded the full sieve,
   extracting the generator from it is the original problem
   relabelled. Worse, any radius-threshold selector is not even
   well-defined: the Möbius map z ↦ 2z doubles every radius with
   identical combinatorics, flipping any absolute threshold. When
   the graph is non-maximal the packing has positive-dimensional
   moduli, and then the radii are free continuous choices — encoding
   the generator bit in them is input, not output.

3. **Type mismatch.** The missing object lives in a finite F2 vector
   space (span quotient, gap 1) with exact algebraic relations.
   Packing outputs radii in R_{>0}^n / Andreev angles in (0,π), a
   continuous Teichmüller-type moduli point. There is no functor
   from radii to J_t(Q)/2 or to the span quotient, and no exact
   certificate: tangency of real circles certifies planarity of a
   graph we already had, not membership of a divisor class.

Salvage: none as a producer or certificate. A packing picture of a
pruned planar subgraph could be a visualisation, with zero proof
value. Do not re-run under aliases (discrete uniformization,
Andreev polyhedra, Thurston packing algorithm, circle-packing
embedding): all inherit obstruction 1 verbatim.

## Friction footer

- Friction: distinctness needed a title scan of moonshot1–174
  (output truncated in the middle; 170–174 and in-flight 176–179
  checked separately) plus a repo-wide keyword grep for
  `koebe|andreev|circle packing|ricci flow|perelman` (no hits).
  Title-only checking could miss an idea under a non-obvious title;
  the full-text keyword grep is the mitigation and was clean.
- Cheap test is a toy incidence instance, not the real screen data;
  the K3,3 argument is structural (any 3 candidates × same 3
  screens), so the toy is a faithful minimal witness, but no real
  Mumford box was loaded — deliberately, since the obstruction is
  graph-theoretic and data-independent.
- No Lean/GHA/git touched, per brief. File written title-first,
  then filled.
