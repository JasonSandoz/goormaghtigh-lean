# swarm131 moonshot217 (swarm117 series) — CAT(0) / Alexandrov nonpositively-curved geometry (unique geodesics, barycentres, convex projection, Bruhat–Tits fixed point) for the missing generator

One NEW moonshot, cheap exact test run, verdict **KILLED**. No Lean/GHA/git.
A killed moonshot is not progress: H2 OPEN, C19 span 5/6 gap 1
(`φ=c5+c6`), t12 span 5/7 gap 2, closes=0, δ_paid unchanged.

Distinctness: title written first, before the test. Grep over
`drafts/swarm117_moonshot*.md` (1–216 on disk) plus
`drafts/theories/`, `drafts/theories2/` (B1–B50 territory) for
`cat(0)|alexandrov|nonpositively curved` = 0 hits. The only
`hadamard` hits are Walsh–Hadamard matrices (moonshots 28/112/122/
134/136), not Hadamard manifolds; the only `bruhat` hit is double
Bruhat cells inside moonshot186 (cluster algebras), not the
Bruhat–Tits fixed-point theorem. Nearest neighbours, different
mechanisms: moonshot137 (Bakry–Émery curvature–dimension /
log-Sobolev mixing — analytic, no geodesic convexity), 175
(Koebe circle packing / discrete uniformization — conformal, not
NPC), 177 (Gromov δ-hyperbolic groups — negative curvature in the
coarse/group sense, Dehn algorithm; no barycentre/projection
producer), 204 (Helly/Radon/Carathéodory — finite convex
combinatorics, no metric comparison geometry). None is CAT(0)
geometry: triangle comparison against Euclidean model triangles,
unique geodesics and convex distance function, existence/
uniqueness of barycentres (circumcentres) of bounded sets,
nearest-point projection onto closed convex subsets, and the
Bruhat–Tits fixed-point theorem (an isometric action of a group
with bounded orbits on a complete CAT(0) space has a fixed point).

## The idea

Embed the known orbit divisors / Mumford box in a CAT(0) space
(`R^d` with the coefficient embedding, or a Bruhat–Tits building
at a prime). Take the barycentre (or circumcentre) of the known
divisors, or project a `φ=1`-side target onto their closed convex
hull: CAT(0) gives a *unique* such point, and the hope is that
uniqueness plus the symmetry group of the known set forces that
point to be (or to round canonically to) a screen-good `φ=1`
generator at C19 (same shape t12), with the Bruhat–Tits fixed
point supplying the invariance. No sieving of the coset.

## Cheap test (run, exact, `/tmp/m217.py`, EXIT:0)

C19-shaped model `X=F2^6` embedded as `{0,1}^6 ⊂ R^6` (CAT(0)),
`φ=c5+c6`, known span `S=ker φ`, `|S|=32`, `φ=1` coset 32 points.
Barycentre = centroid of `S`, exact rational arithmetic:

```
|X| 64 |S=ker phi| 32 |phi=1| 32
centroid_S (1/2, 1/2, 1/2, 1/2, 1/2, 1/2)  phi_R(centroid)=c5+c6= 1
dist2_to_centroid Counter {3/2: 64}
nearest in X 3/2 ties 64 ties_phi1 32 ties_phi0 32
centroid_in_F2^6 False
midpoint (0,0,0,0,0,0) (0,0,0,0,1,0) -> (0,0,0,0,1/2,0) in_X False
phi_R over S vertices [0, 2]  over phi1 vertices [1]
worldA add (0,0,0,0,1,0) centroid (16/33,16/33,16/33,16/33,17/33,16/33)
worldA add (1,1,1,1,1,0) centroid (17/33,17/33,17/33,17/33,17/33,16/33)
```

## Why it dies (the unique CAT(0) point is maximally non-selective)

1. **The barycentre is not a candidate, and rounding it is a
   64-way tie.** The centroid of the known span is the cube centre
   `(1/2)^6`. Seductively its real-linear `φ_R=c5+c6` equals
   exactly `1` — the missing value — but the point is not in
   `F2^6`, is not a Mumford divisor, and has no prime screen.
   Worse, it is at squared distance exactly `3/2` from *every*
   one of the 64 vertices: nearest-point projection back to the
   candidate set ties 32 `φ=0` against 32 `φ=1` points, i.e. it
   selects nothing at all. CAT(0) uniqueness holds in the ambient
   continuum precisely where the arithmetic is absent; the
   discrete set where the question lives has no geodesics
   (midpoint of a `φ=0` point and its `φ=1` flip is
   `(0,0,0,0,1/2,0) ∉ X`), no convex subsets beyond singletons,
   and no barycentre.
2. **Convexity does not see `φ` or the screen.** Over `R`,
   `φ_R=c5+c6` takes values `{0,2}` on known vertices and `{1}`
   on the missing coset, so the convex hull of `S` already
   contains points with every `φ_R ∈ [0,2]`, including `1`,
   without containing any `φ=1` vertex. The screen-good predicate
   is a finite union of congruence conditions, not a convex
   subset of any such embedding, so projection-onto-convex-set
   theorems have no target set to project onto; projecting onto
   `hull(S)` returns points of `hull(S)`, by construction already
   known-side data.
3. **Fixed-point invariance points the wrong way.** The symmetry
   group of `S` (coordinate permutations preserving `φ`, sign
   flips `x ↦ x+v`, `v∈S`) acts isometrically with bounded
   orbits, and its Bruhat–Tits fixed point is exactly the cube
   centre above — the most symmetric, least arithmetic point.
   Invariance under the known-side group cannot break the
   32/32 tie toward a specific screen-good coset element;
   breaking it requires exactly the non-symmetric arithmetic
   input (a divisor, a screen computation) the moonshot was
   meant to avoid. In a Bruhat–Tits building the same applies:
   the fixed point of the known stabiliser is a vertex/apartment
   determined by known data, and adjacency in the building is
   not the Mumford screen.
4. **World A/B.** The centroid computed from known data is
   identical whether or not a screen-good `φ=1` generator exists;
   adding a hypothetical `x*` moves it to `(16/33,…,17/33,…)`
   etc. (above), but that uses `x*` as input. No function of the
   known-side barycentre/projection/fixed point distinguishes
   the worlds, and none outputs a divisor, span certificate, or
   anything paying toward span, saturation, cond2, Coleman, or
   δ_class; no Lean-checkable artefact.

Do not retry with CAT(κ)/Alexandrov curvature bounds for other
`κ` (same continuum-vs-finite-set obstruction), median spaces /
cube complexes (the median of `S` in `{0,1}^6` is again a tie:
every coordinate is balanced 16/16), Gromov–Hausdorff limits of
rescaled boxes (limit is a continuum cube, point 1), or
building-theoretic retractions onto apartments (retraction is
known-side data, point 3).

Salvage: none for H2.

`RESULT swarm131_moonshot217 theory=cat0_alexandrov_barycentre_projection novel=1 centroid=(1/2)^6 phi_R=1 dist2_all_vertices=3/2 ties=64 ties_phi1=32 producer=0 verdict=KILLED delta_paid=0 closes=0 EXIT:0`

## Friction footer

- Title-first + grep distinctness was clean (0 hits for
  cat(0)/alexandrov/nonpositively curved incl. B1–B50 territory);
  `hadamard`/`bruhat` neighbour hits checked by eye — Walsh
  matrices and double Bruhat cells, different mechanisms.
- The exact test was unusually decisive for one line of
  arithmetic: centroid `φ_R=1` exactly, yet equidistant (`3/2`)
  from all 64 vertices — the seductive value and the total
  non-selectivity are the same computation, no parameter tuning.
- Friction: none beyond the standing one — 212 title lines for
  216 numbers (gaps/duplicates in the series), so distinctness
  still needs the full-text grep, not titles alone.
