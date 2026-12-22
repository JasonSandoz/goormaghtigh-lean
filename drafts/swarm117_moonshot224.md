# swarm134 moonshot224 (swarm117 series) — Gromov waist inequality (quantitative fiber-volume lower bound: some fiber of a map to R^k is large) for the missing generator

One NEW moonshot, cheap exact test run, verdict **KILLED**. No Lean/GHA/git.
A killed moonshot is not progress: H2 OPEN, C19 span 5/6 gap 1
(`φ=c5+c6`), t12 span 5/7 gap 2, closes=0, δ_paid unchanged.

Distinctness: title fixed first, before the test. Grep for
`waist` over `drafts/swarm117_moonshot*.md` (on disk through 222;
223 not yet on disk at check time), `drafts/theories/`,
`drafts/theories2/` (B1–B50 territory), `theories-h2.md`,
`master-theory.md`, `dead_end.md` = 0 hits. Nearest neighbours,
different mechanisms: 69 (Borsuk–Ulam/Tucker — antipodal
coincidence `f(x)=f(−x)`, qualitative, no fiber-size bound),
196 (Dvoretzky–Milman/John — almost-Euclidean *sections* of a
convex body, not fibers of a map), 204 (Helly/Radon/Carathéodory),
216 (Frostman/Marstrand — dimension of projections, a.e.
direction, no prescribed-fiber volume). None is Gromov's waist
inequality: for a continuous `f : S^n → R^k` (cube version:
`f : [0,1]^n → R^k`) some fiber `f⁻¹(y)` has `(n−k)`-dimensional
volume at least that of the model fiber (`vol S^{n−k}`, resp. 1
for the cube) — a quantitative "one fiber is unavoidably large"
statement.

## The idea (steelman)

Encode the independent screen conditions as a continuous map
`f` from (a continuum model of) the Mumford-coefficient box to
`R^k`, `k` = number of independent screens. Waist then forces a
fiber of `(n−k)`-volume `≥ 1` — a large continuum of
screen-satisfying coefficient vectors. A fiber that large,
the hope goes, cannot dodge the discrete candidate lattice:
it must pass through (or arbitrarily near, then round to) an
integral divisor, and by dimension/counting it cannot be
confined to the known span `ker φ`, so it yields a screen-good
point in the `φ=1` coset (C19; same shape t12) without sieving
the coset. Contrapositively, waist would certify existence
where producer boxes have so far found nothing.

## Cheap test (run, exact, inline python3, EXIT:0)

C19-shaped model: box `[0,1]^6`, vertices `X={0,1}^6`,
`φ=c5+c6`, `|ker φ|=|φ=1 coset|=32`. Three maps to `R^5`,
every nonempty fiber a unit segment (waist bound attained
with equality everywhere, the strongest possible waist data):

- `f_A(x)=(x1,…,x5)`: fiber over target `0` is
  `{(0,0,0,0,0,t)}`, contains vertices `(0,0,0,0,0,0)` (`φ=0`)
  and `(0,0,0,0,0,1)` (`φ=1`) — missing generator present.
- `f_B(x)=(x1−1/2,…,x5−1/2)`: fiber over `0` is
  `{(1/2,…,1/2,t)}`, length 1, contains **no vertex at all**;
  min squared distance from fiber to any vertex `= 5/4`.
- `f_C(x)=(x1+1,x2,…,x5)`: every nonempty fiber length 1,
  fiber over `0` **empty**.

```
|verts| 64 ker 32 coset 32
A fiber over 0: length 1, vertices on fiber
  [(0,0,0,0,0,0),(0,0,0,0,0,1)] phi [0,1]
A min dist^2 fiber-to-vertex 0
B fiber over 0: length 1, vertices on fiber []
B min dist^2 fiber-to-vertex 5/4
C: image x1-coord [1,2], fiber over 0 empty,
  every nonempty fiber length 1
waist(A)=waist(B)=1 (sup fiber length, attained at
  every image point)
RESULT exact EXIT:0
```

## Why it dies

1. **Waist controls *some* fiber, never the prescribed one.**
   The screen conditions fix a target value (`f=0`); waist is
   invariant under translating the target, the screen problem
   is not. `f_C` has maximal waist data (every fiber a unit
   segment) and empty fiber over `0`. Any argument that the
   large fiber sits over the screen-good value is an extra
   input waist does not supply — and supplying it is exactly
   locating screen-good points, i.e. the existing sieve.
2. **A large fiber need not contain, or even approach, a
   candidate.** `f_B`'s fiber over the correct target `0`
   has length 1 yet stays at squared distance `≥5/4` from
   every vertex: volume in the continuum model is
   orthogonal to hitting the discrete Mumford lattice.
   Rounding a fiber point to a vertex moves it by `≥√5/2`
   in these coordinates and destroys the screen equations
   it was supposed to satisfy; `φ`, defined mod 2 on
   vertices, has no canonical value along the fiber to
   force a `φ=1` crossing.
3. **Waist data cannot distinguish the two worlds.**
   `f_A` (coset generator on the target fiber) and `f_B`
   (no candidate on the target fiber) have identical waist
   profiles — sup fiber length 1, attained at every image
   point. So no waist-shaped quantity, with any constant,
   separates "missing generator exists on the screen fiber"
   from "it does not"; a fortiori it produces neither the
   generator nor a certificate of absence, and says nothing
   about `δ_class`. Engineering `f` so its large fiber is
   pinned to the right value and through a coset vertex
   already encodes the answer.

No salvage as producer or certificate: what survives is only
the generic reminder that continuous relaxations have large
solution fibers, which the discrete screens neither inherit
nor need. Critical path unchanged: C19 gap-1 / t12 gap-2
orbit-divisor production, iso discharge, saturation/Coleman
fusion, δ_class formalisation.

## Friction

- 223 not on disk at distinctness-check time (parallel lane),
  so distinctness vs 223 rests on the obscurity of the
  mechanism name, same caveat as 222 vs 221.
- Nearest neighbour 69 (Borsuk–Ulam) is also topological
  forcing; had to check its body to confirm it is antipodal
  coincidence with no fiber-volume content, so waist is a
  different mechanism, not a relabel.
