# swarm117 lane146 moonshot83 — De Bruijn / genome assembly (k-mer Eulerian reconstruction) of the missing generator

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write (test inline
below). **A killed moonshot is not progress:** H2 OPEN, span gap 1
at t17 (4/5), t18 (10/11), C19 (5/6, missing functional `c5+c6=1`),
delta_paid=0, closes=0, all GRH labels whole.

## Distinctness

Grep for `de bruijn|k-mer|genome assembl|eulerian.*assembl|
overlap-layout` over `theories-h2.md`, `drafts/theories/`,
`drafts/theories2/` and `drafts/swarm117_moonshot*.md`: **0 genuine
hits** (the only matches anywhere in `drafts/` are "K-Mertens" in
`bddf_exact.py`/`artin_barrier.py`, a false positive). Not B1–B50,
not theories/theories2, not swarm117 moonshots present (nearest
neighbours are distinct mechanisms: moonshot21 finite-state digit
DP, 22 ROBDD, 39/41 Reed–Solomon list decoding, 58 Bernstein batch
gcd — none is read-assembly / Eulerian-trail reconstruction).

## Idea

Genome assemblers reconstruct a long unknown string from many short
reads: cut reads into k-mers, build the de Bruijn graph (nodes =
(k−1)-mers, edges = k-mers), and read the genome off an Eulerian
trail. Transpose to H2: the missing generator is a short unknown
"string" — the Mumford pair `(u,v)` (C19: `deg u ≤ g = 9`, so ~10
coefficient slots for `u`, similar for `v`), or its Selmer
coordinates. Local data we can compute cheaply at many primes /
disks (reductions mod p, local Selmer rows, Coleman-disk data) would
play the role of reads: each is a "window" onto a few coordinates of
the unknown. Hope: assemble the windows in a de Bruijn graph and
read off the missing `(u,v)` (or a `c5+c6=1` class) without
enumerating the Mumford box — assembly is linear in total read
length, enumeration is not.

## Cheap test (run, inline Python, seed 83)

Two parts: (a) ambiguity — how many distinct strings share the same
k-mer multiset (exact Eulerian-trail count by memoised DFS on the
de Bruijn multigraph), as a function of window size k vs length L;
(b) oracle cost — where the reads would have to come from.

```
alpha=2 L=20 k=3  mean_consistent=368.03 max=1200 unique=0/30
alpha=2 L=20 k=4  mean_consistent=21.97  max=96   unique=0/30
alpha=2 L=20 k=5  mean_consistent=3.30   max=12   unique=8/30
alpha=2 L=20 k=6  mean_consistent=1.27   max=3    unique=23/30
alpha=2 L=20 k=8  mean_consistent=1.00   max=1    unique=30/30
alpha=4 L=16 k=3  mean_consistent=4.90   max=10   unique=4/20
alpha=4 L=16 k=4  mean_consistent=1.10   max=3    unique=19/20
alpha=4 L=16 k=5  mean_consistent=1.00   max=1    unique=20/20
```

Uniqueness only arrives when k is a substantial fraction of L
(k/L ≳ 0.3–0.4 in the binary model; the real object is far worse —
see kill reason 2). For the oracle part no simulation is needed:
reads must be substrings **of the target**. The only ways to obtain
a window of the missing generator are (i) sample it from the missing
class itself — no such sampler exists, that is the problem; or
(ii) enumerate box candidates, test each, and record windows of
survivors — which is the original enumeration, with assembly as pure
overhead. Speedup vs enumeration ≤ 1 by construction.

## Why killed (structural, three independent reasons)

1. **No read oracle — assembly presupposes the answer's substrings.**
   A genome assembler works because a sequencer physically samples
   fragments of the target molecule. There is no analogous sampler
   for a Selmer class outside the known span: every "read" we can
   actually produce comes either from a known-span element (assembles
   back to known span, `c5+c6=0`) or from enumerating and testing
   box candidates (the search we were trying to avoid). Local Selmer
   rows at extra primes are not reads either: they are *equations
   every class satisfies*, already imposed in the matrices that gave
   kerDim 5/11/6 — constraints, not positive observations of the
   target's coordinates. Constraint satisfaction ≠ assembly, and
   re-imposing the same constraints in graph form adds no rows.
2. **The object is too short and has no overlap structure.** Assembly
   gains power when L ≫ k with a finite alphabet and genuine
   overlap-consistency between adjacent windows. Here L ≈ 10
   coefficient slots (C19), each coefficient an integer of large
   height (unbounded alphabet), and adjacency of coefficient slots
   carries no arithmetic relation — the Mumford condition
   `u | f − v²` is a global divisibility, not a local adjacency
   constraint between neighbouring coefficients. Any "overlap" is an
   artefact of an encoding we impose, so a window big enough to
   disambiguate (test above: k a large fraction of L, and that is
   with a tiny alphabet) is essentially the whole candidate —
   assembly degenerates to enumeration again.
3. **Even perfect assembly of coordinates is not a certificate.**
   Assembling Selmer coordinates with `c5+c6=1` restates existence,
   which gap 1 already proves abstractly; H2 needs an explicit
   Mumford pair `(u,v)` with exact divisibility to feed
   cond2/Coleman fusion. A de Bruijn trail outputs a string of
   symbols, and the only symbol-string that would help is `(u,v)`
   itself — which, per reason 1, can only be read off after it has
   been found. Same existence-vs-certificate wall as moonshots
   31/34/36/77, in bioinformatics dress. It also says nothing about
   delta_class, so GRH labels are untouched either way.

## Verdict

**KILLED.** Do not dispatch. No salvageable fragment beyond
bookkeeping: if a future lane ever holds many independently-found
partial fragments of one candidate, stitching them is CRT / linear
algebra over the known coordinates, already available without a
de Bruijn graph. The missing ingredient is a sampler for the
missing class, and assembly assumes exactly that ingredient.

## Friction footer

- Friction: moonshot numbers 60, 65, 73, 76, 78–82 were absent from
  `drafts/` at lane start (presumably in flight in sibling lanes),
  so distinctness could only be checked against files present; the
  0-hit grep terms above make collision with an in-flight lane
  unlikely but not impossible. Rule: briefs should name the
  moonshot's mechanism keywords so distinctness greps are
  reproducible.
- Friction: first cheap-test attempt brute-forced all `alpha^L`
  candidates and backgrounded past 10s; memoised Eulerian-trail DFS
  ran in <0.2s. Rule: for counting-consistent-objects tests, count
  via DP/memoisation over the constraint graph, never brute force
  the ambient space.
- No Lean/GHA/git touched, per brief; only this file written.
