# swarm119 moonshot187 (swarm117 series) — Krein–Milman / Choquet theory (extreme points, representing measures, Bauer maximum principle) for the missing generator

Status: **KILLED (cheap, exact; extreme points are exactly the points already
known, and the barycentre is equidistant from every candidate).** No Lean/GHA/git.

## Setting

Gap-1 slices t17 (known orbit-divisor span 4/5), t18 (10/11), C19 (5/6),
t12 (6/7): known orbit divisors span a hyperplane `H` of the `F_2`-Selmer
kernel `V` (`dim V = kerDim = d`); one more independent generator — a point of
the nontrivial coset `c+H`, realised as an actual Mumford/orbit divisor — plus
saturation/Coleman fusion is owed. H2 remains OPEN (~84% unconditional /
~58% LTS, judgement); this lane moves neither number.

## The moonshot

Embed `V = F_2^d` as the 0/1 cube in `R^d`. Apply Krein–Milman/Choquet to
the compact convex sets `conv(H)` and `conv(c+H)`: every point is the
barycentre of a representing measure on the extreme points, and (Bauer) a
convex surrogate objective attains its maximum at an extreme point. Hope:
optimising a convex arithmetic objective (height, Coleman-log norm, screen
score) over the convex hull — a continuous, tractable relaxation of the
discrete coset search — would have its optimiser/extreme point land on, or
round to, the missing generator; or the Choquet representing measure of some
canonically defined interior point would concentrate on it.

Distinctness: `grep -ril -E 'krein|milman|choquet|bauer maximum'` over
`drafts/theories`, `drafts/theories2`, `drafts/swarm117_moonshot*.md` = 0 hits
before this file (the single `choquet` string anywhere is inside a grep-pattern
list in moonshot169, Dempster–Shafer; `extreme points` appears once in
moonshot133, abstract interpretation, as an aside). No Krein–Milman/Choquet
entry in B1–B50. Nearest neighbours are not this: moonshot184 Hahn–Banach
*separation* of the two cosets (dual certificate; here: extreme-point/
barycentre *production*), 61 Delsarte LP bound, 49 MIP branch-and-cut,
19 SOS/Lasserre. (First title drafted for this lane was Schmidt subspace /
S-unit; dropped on the distinctness scan — already noted as H20.6 in
`drafts/theories/t20.md`.)

## Cheap test (run, pure python, exact rationals, ~2.7 s)

Wlog `H` = even-weight 0/1 vectors, `c+H` = odd-weight ones (any nonzero
`phi : F_2^d -> F_2` is parity on its support after relabelling).

1. **Extreme points produce nothing new.** For any `x` in the cube, the
   functional `w = 2x - 1 ∈ {±1}^d` satisfies `w·y <= w·x` for all cube
   points `y`, with equality iff `y = x` (coordinatewise). Hence *every*
   point of `H` is extreme in `conv(H)` and every point of `c+H` is extreme
   in `conv(c+H)`: `ext(conv(H)) = H`, `ext(conv(c+H)) = c+H`. Krein–Milman
   (`conv = conv(ext)`) is a tautology here, and Bauer's principle says a
   convex objective over `conv(H)` is maximised at a point of `H` — i.e. at
   a divisor combination already in the known span. The relaxation can never
   output a point of the missing coset, because the missing coset is not in
   the set being relaxed; relaxing `conv(c+H)` instead assumes the answer
   (you must already enumerate the coset to form its hull, and even then the
   extreme points are all `2^{d-1}` coset points, with no distinguished one).
2. **Choquet representing measures are maximally non-unique, and the
   canonical barycentre carries zero information.** `conv(H)` has dimension
   `d` but `2^{d-1}` extreme points, so it is far from a Choquet simplex:
   the affine space of representing measures of an interior point has
   dimension `2^{d-1} - d - 1`. The centroid of `H` and the centroid of
   `c+H` coincide at `(1/2, …, 1/2)`, which is at squared distance exactly
   `d/4` from **every** one of the `2^d` cube vertices — rounding the
   barycentre to a nearest candidate is a `2^d`-way tie. Any other interior
   point's representing measure is a choice, not a discovery: the data
   needed to pick the measure that concentrates on the true generator is
   exactly the generator.
3. **Exact verification at the four gap-1 dimensions** (exhaustive, rational
   arithmetic): `ext(H)=H` and `ext(c+H)=c+H` confirmed by the sign-functional
   test for all points; centroids both `(1/2,…,1/2)`; centroid squared
   distance to all vertices a single value `d/4`:

   | slice | d = kerDim | \|H\| = \|c+H\| | dist²(centroid, any vertex) | dim representing-measure space |
   |---|---|---|---|---|
   | t17 | 5 | 16 | 5/4 | 10 |
   | C19 | 6 | 32 | 3/2 | 25 |
   | t12 | 7 | 64 | 7/4 | 56 |
   | t18 | 11 | 1024 | 11/4 | 1012 |

   Fractional points of `conv(H) \ H` are not `F_2`-vectors, hence not
   Selmer classes or divisors; no rounding rule is supplied by the theory,
   and the one canonical fractional point (the centroid) is provably
   equidistant from known and missing points alike.

## Verdict: KILLED

Krein–Milman/Choquet is tautological where it applies (extreme points = the
already-known span, resp. the whole unenumerated coset) and information-free
where it is canonical (shared centroid, `2^d`-way rounding tie, representing
measures non-unique in dimension up to 1012 at t18). No generator, screen,
saturation input, or Lean-consumable artefact results. Do not revisit unless
a genuinely convex arithmetic set is exhibited whose extreme points are
divisors but which is not the convex hull of an `F_2`-coset in a 0/1
embedding — none is known; any such embedding inherits `ext = ` the embedded
set itself, by the sign-functional argument above.

## Friction footer

- Friction: first-chosen title (Schmidt subspace / S-unit) failed the
  distinctness scan — already H20.6 in `drafts/theories/t20.md` ("ineffective
  constants — useless for M_t unless quantitative"), a hit the moonshot-only
  grep missed. Smallest fix applied: distinctness grep now spans
  `drafts/theories` + `drafts/theories2` + moonshots, and the retitle is
  recorded in-file; future lanes should grep all three trees before fixing a
  title. File was opened with a title first per brief, then retitled before
  filling.
- Sibling state at check: moonshot185 on disk as a 3-line stub, 186 not yet
  present — distinctness is against files present plus B1–B50; zero-hit grep
  recorded above for one-command re-check.
- No Lean/GHA/git/CAS used; caps untouched. Pure-python exact test only.
