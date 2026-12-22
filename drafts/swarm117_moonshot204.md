# swarm124 moonshot204 (swarm117 series) — Helly / Radon / Carathéodory convex geometry ((p,q)-theorem, colorful / fractional Helly) for the missing generator

One NEW moonshot, cheap exact test run, verdict **KILLED**. No Lean/GHA/git.
A killed moonshot is not progress: H2 OPEN, C19 span 5/6 gap 1
(`φ=c5+c6`), t12 span 5/7 gap 2, closes=0, δ_paid unchanged.

Distinctness: title written first, before the test. Grep over
`drafts/swarm117_moonshot*.md` (≤202 on disk; 203 in flight, not seen)
for `helly|radon theorem|colorful carath|fractional helly|(p,q)-theorem`
= 0 hits other than this file's own title. Not in B1–B50 as recorded
(the only `carath` hits in `drafts/theories*` are Borel–Carathéodory,
complex analysis — a different theorem). Closest neighbours, different
mechanisms: moonshot69 (Borsuk–Ulam/Tucker topological combinatorics),
moonshot135 (Banaszczyk/Beck–Fiala discrepancy balancing), moonshot184
(Hahn–Banach separating hyperplane — one dual certificate, not Helly-type
finite-intersection combinatorics), moonshot200 (Brunn–Minkowski sumset
growth). This lane is Helly/Radon/Carathéodory: bounded-size subfamilies
deciding intersection / convex-hull membership.

## The idea

Encode each prime screen and the missing-coset condition `φ=1` as a subset
of Mumford coefficient space `R^g`. Hope, three variants: (i) Helly — if
every `g+1` screen sets intersect, all intersect, producing a generator
without searching the box; (ii) (p,q)-theorem / fractional / colorful
Helly — a positive fraction of screens share a point, or a bounded
subfamily already certifies emptiness, giving a small checkable
certificate; (iii) Carathéodory/Radon — the missing coset representative
is a convex combination of ≤`g+1` known orbit divisors, or a Radon
partition of known divisors yields the missing relation/generator.

## Cheap test (run, exact, `/tmp/m204.py`, EXIT:0)

```
pairwise: [[0], [2], [1]] triple: []          # S={0,2},{0,1},{1,2} in R^1
hulls: [(0,2),(0,1),(1,2)] hull intersection: (1,1)
midpoint(0,2)=1 even? False                    # parity class not convex
target phi=1: (1,0),(3,0) phi=[1,1], midpoint (2,0) phi=0
screen-good in [0,7]: [0,2,5,7] bad inside hull: [1,3,4,6]   # residues {0,2} mod 5
lines x=0,y=0,x+y=1: pairwise meet, triple empty             # Helly sharp in R^2
C(20,7)=77520  C(30,7)=2035800                               # (g+1)-checks, g=6
halving ambiguity 2^(2g), g=6: 4096
radon {00,11}|{01,10}: midpoints both (1/2,1/2); F2 sums both 11
```

## Why it dies (structural, three independent reasons)

1. **The screen/coset sets are not convex, and convexifying destroys
   exactly the arithmetic.** Helly/Radon/Carathéodory are theorems about
   convex sets in `R^g`. A parity/`F2`-coset preimage and a mod-`p`
   screen are periodic congruence sets: `0,2` are even, midpoint `1` is
   not; `(1,0),(3,0)` lie in the target coset `φ=1`, midpoint `(2,0)`
   has `φ=0`; the hull `[0,7]` of screen-good `{0,2,5,7}` contains the
   bad residues `1,3,4,6`. So the hypotheses fail for the real sets
   (exact `R^1` counterexample above: pairwise-intersecting
   `{0,2},{0,1},{1,2}`, Helly number 2, yet triple intersection empty),
   and applied to hulls the conclusion is a real point — possibly
   non-integral (`3/2`), possibly integral with the wrong coset/residue
   — which is not a Mumford tuple, passes no screen, and represents no
   divisor. Rounding a Helly point changes residues and `φ` uncontrolled.
   This is a type error, not a constant to optimise.
2. **Even for genuinely convex sets, Helly buys no search reduction
   here.** In `R^g` one must verify `(g+1)`-wise intersections (sharp:
   `x=0, y=0, x+y=1` in `R^2`), i.e. `C(m,g+1)` subfamily checks —
   77,520 at `m=20, g=6`, 2,035,800 at `m=30` — each check being the same
   congruence/coset feasibility problem as the original search, and
   (p,q)/fractional variants conclude only that *some* positive fraction
   of screens share a point, with constants depending on `p,q,g`:
   a generator must pass *all* screens and land in one prescribed coset,
   so a fractional/colorful conclusion pays nothing toward span,
   saturation, cond2, Coleman, or δ_class, and yields no named,
   Lean-checkable element.
3. **Carathéodory/Radon coefficients are real; the group law is not
   convex combination.** `½P+½Q` in `J_t` means solving `2X=P+Q`, which
   if solvable has `2^{2g}` solutions (4096 at `g=6`) differing by
   2-torsion — precisely the halving ambiguity already met at t15, not a
   canonical generator; and `F2`-span membership has no `½`. Radon on
   `F2` points degenerates to an equality of `F2` sums (`00+11=01+10=11`
   above): a relation among known elements, which by definition stays
   inside the known span and cannot produce the missing coset.

Do not retry with integer Helly / Helly number of lattice-convex sets
(congruence sets are not lattice-convex either: `{0,2}` misses lattice
point `1` of its hull, same counterexample), with "convex hull in the
Mumford box + rounding" (reason 1: rounding flips `φ`/residues), or with
fractional Helly as a heuristic ranking of screens (reason 2: no exact
certificate; ranking is moonshot18's already-killed lane).

Salvage: none for H2.

## Friction footer

- Title-first worked; distinctness grep is clean only after excluding
  this file's own title (self-hit) — grep before writing the title, or
  exclude the target file, to avoid the false positive.
- 203 was not on disk at check time (in flight in a sibling lane), so
  distinctness vs 203 is by title allocation, not verified content.
- First midpoint example had endpoints in the wrong coset for the
  narrative (`φ=0` endpoints, `φ=1` midpoint reads as a feature);
  re-ran with target-coset endpoints before writing. Check the sign of
  a counterexample against the claim it is meant to kill.
