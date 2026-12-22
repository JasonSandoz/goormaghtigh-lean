# swarm122 moonshot197 (swarm117 series) — Khovanov categorification / graded Euler characteristic for the missing generator

## Verdict: KILLED (cheap, exact; categorification cannot manufacture the missing rank)

## Target (self-contained)
Goormaghtigh R1.H2 remaining gaps include C19 orbit-divisor span 5/6
(missing direction c5+c6=1) and t12 span 5/7. A "missing generator" is an
explicit divisor/unit whose Selmer/coordinate vector supplies the missing
F2 direction; producing it (or proving the computed kernel is the whole
kernel, iso discharge) is the bottleneck. This lane asks whether
categorification can extract that direction from data already in hand.

## Distinctness
No prior moonshot (B1–B50, ≤196, checked by title/grep over
`drafts/*moonshot*.md`) uses Khovanov homology, Jones polynomial, or
categorification. Nearest neighbours are different mechanisms: 143
(Jones subfactor / planar algebras — von Neumann index, not knot
homology), 105 (Bridgeland stability), 154 (operads/Koszul duality),
185 (Combinatorial Nullstellenssatz). "Khovanov", "Alexander polynomial"
grep to zero files.

## The idea (steelmanned)
Khovanov homology categorifies the Jones polynomial: a bigraded chain
complex of a link diagram whose graded Euler characteristic is the Jones
polynomial, with homology strictly richer than the polynomial. Analogue:
build a chain complex from the landed prime-screen / Selmer data (terms =
known orbit divisors and local conditions, differential = incidence /
restriction maps), arranged so that (a) its Euler characteristic is a
known quantity (e.g. kerDim − rank data), and (b) a homology class in the
right degree *is* the missing generator, with the extra grading
separating it from the known span — the way Khovanov separates knots
with equal Jones polynomials. If the complex is functorial in the curve
J_t, the missing class would be produced, not searched for.

## Cheap test (run, exact, python3, EXIT:0)
The obstruction is already visible in the smallest possible complex.
Two complexes over F2 with *identical* graded terms C1=F2 → C0=F2 and
identical Euler characteristic χ=0:

```
d=0  H1 dim 1 H0 dim 1 chi 0 alt sum H 0
d=id H1 dim 0 H0 dim 0 chi 0 alt sum H 0
EXIT:0
```

Same terms, same χ, opposite homology: one has the extra class, the
other has none. Everything categorification adds beyond χ lives in the
differential d.

## Why this kills it (dilemma, not just the toy)
1. **The differential is the missing input.** In the toy, deciding
   H1≠0 is exactly deciding d=0 vs d=id. In the real setting, a complex
   built only from landed data (known span, known local conditions) has
   a differential computable from that data, so its homology is a
   repackaging of known linear algebra — it cannot contain a class
   whose coordinate vector (c5+c6=1 at C19) is precisely what landed
   data fails to determine. A complex whose differential *does* encode
   the missing direction has smuggled in the answer as an input.
2. **No knot, no Khovanov.** The actual Khovanov construction needs a
   link diagram; J_t / its Selmer group has no canonical knot whose
   homology is arithmetically meaningful here, and any ad hoc diagram
   choice makes the output an invariant of the choice, not of the
   slice. There is no functor from (curve, S, Selmer conditions) to
   links in the literature to cite, and inventing one is the whole
   problem restated.
3. **Euler characteristic is already spent.** χ of any such complex is
   an alternating sum of dimensions of known spaces — i.e. the
   kerDim/rank bookkeeping already on disk (C19 kerDimUpper=7,
   isoUsed=1). Categorification refines χ only via d, per (1).

## What would revive it
A theorem giving a canonical chain complex (not just a group) attached
to the Selmer problem whose differential is computable from local data
yet whose homology provably exceeds the known span — that is, a new
arithmetic input of exactly the strength of the missing generator /
iso discharge itself. Absent that, this is a relabelling.

## Friction footer
- Friction: title/grep distinctness check over ~196 moonshot files was
  the slow part; first candidate (permanent/Birkhoff) turned out to be
  moonshot95 despite a plausible-sounding novelty. Rule that helped:
  grep the *mechanism keywords* and read the title of any hit before
  computing — keyword hits in distinctness lists are noise, title hits
  are duplicates.
- No Lean, no GHA, no git touched; only this file written.
