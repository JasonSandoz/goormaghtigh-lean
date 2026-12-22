# swarm117 moonshot133 — Abstract interpretation (Cousot Galois connections, interval/octagon/polyhedral domains, widening) over the Mumford sieve, as a saturation certificate for the gap-1 slices

## Verdict: KILLED (cheap, <1 min compute + two structural obstructions)

## The idea

Treat the Mumford sieve as a program and analyse it by abstract interpretation:
coefficient vectors of (u, v) live in a box; each prime screen / Selmer linear
condition / divisibility condition u | f_t − v² is an abstract transformer on a
Galois-connection domain (intervals ⊂ octagons ⊂ convex polyhedra); iterate the
meet of transformers to a fixpoint, using widening ∇ to force termination.
Hope: the abstract fixpoint over-approximates the survivor set tightly enough
that, on a gap-1 slice (t12 6/7, t17 4/5, t18 10/11, C19 5/6), it certifies
saturation from the other side — no survivor outside the known orbit-divisor
span — closing the gap without producing the missing generator.

Distinct from: moonshot33 (A*/branch-and-bound: exact search with splitting),
moonshot32 (CAD/QE: exact), moonshot22 (ROBDD: exact non-convex), moonshot19
(SOS/Lasserre moment SDP) and moonshot49 (MILP LP relaxation + cuts) — those
two are also convex relaxations, but neither is a Galois-connection domain
lattice with abstract transformers and a widening fixpoint over sieve
iteration; this lane is specifically that machinery, and its kill below is
partly shared with them (convexity) and partly its own (widening, F₂ mismatch).
Grep 2026-12-21: zero hits for "abstract interpretation / Galois connection /
widening / octagon" in moonshots 1–132, theories-h2.md, drafts/theories2
(tropical/Berkovich, the usual first candidate, was already killed in
theories2 — not reused).

## Cheap test run

Toy 1 — divisibility + congruence screens vs convex abstraction (the Mumford
shape in miniature): S = {(a,b) : 1≤a≤60, |b|≤60, a | b²−2}.

- True survivors: 296 / 7260 box points (4.1%).
- Best convex-polyhedral abstraction conv(S): 5859 integer points,
  5563 spurious (**94.9% of the abstraction is spurious**).
- Add two more prime screens (b mod 7 ∈ {1,6}, b mod 11 ∈ {2,9}):
  true survivors collapse 296 → 10, but conv(·) only shrinks 5859 → 1955
  integer points, 1945 spurious (**99.5% spurious**). Screens that do almost
  all the real work move the abstraction by a factor ~3.
- Interval/octagon domains are weaker still (interval hull = essentially the
  full box).

Toy 2 — F₂ span vs real convex hull (t18-shaped): 10 random known vectors in
F₂¹¹ of rank 10 (seed 133). Their F₂-span has 1024 points; the integer points
of conv(knowns) inside that span are exactly the 10 knowns themselves
(cube vertices are extreme points, so no other 0/1 point — not even 0, which
is in the span — lies in the hull), while conv(knowns) contains a continuum
of non-survivor midpoints, e.g. (½,1,1,½,½,½,0,½,1,1,0).

## Why it cannot work (obstructions, not just toy evidence)

1. **Wrong category: F₂-linear vs R-convex.** Saturation is a statement about
   F₂-codimension of the orbit-divisor span inside the Selmer kernel.
   Abstract-interpretation domains are ordered, R-convex (or interval)
   over-approximations. Toy 2 is the general fact: conv(knowns) misses
   1014/1024 span points (parity flips leave the hull) while containing
   non-points — the abstraction is *incomparable* with the span, so no
   fixpoint in such a domain can certify "span = kernel" or exhibit the
   missing coset. The Selmer linear conditions are the one part polyhedra
   capture exactly, and they are already consumed as exact F₂ linear algebra.
2. **Divisibility/congruence screens are periodic, hence hull-invisible.**
   The conditions doing the work (u | f_t − v², prime screens) define
   periodic/non-convex sets whose convex hull is ~the whole box (Toy 1:
   94.9% → 99.5% spurious as screens are added). Best abstraction in any
   convex domain is conv(S); that is a theorem about the domain, not a
   tuning problem. Widening only loses more (it exists to force termination
   by jumping to a post-fixpoint, i.e. strictly coarser).
3. **Escapes are already-owned lanes.** Making the domain non-convex enough
   to see periodicity is disjunctive completion / powerset domain = the
   original enumeration, or BDD (22) / CAD (32) / branch-and-bound splitting
   (33) under another name; adding cuts to the polyhedron is MILP
   branch-and-cut (49). There is no remaining "abstract interpretation"
   content once any of those is bolted on.

## What would revive it

Only a genuinely new abstract domain that is simultaneously F₂-affine and
congruence/divisibility-aware with a cheap meet and a widening that provably
loses nothing on the gap-1 slices — but that domain's elements would
essentially *be* Selmer cosets plus Mumford residue data, i.e. the existing
Stoll σ + parity + Mumford sieve, not a moonshot. Absent a concrete such
domain with a termination + precision proof on one slice, do not spend a slot.

## Friction footer

- Friction: moonshots 128/131/132 were title-only/in-flight when this lane
  started, so distinctness is checked against landed titles 1–127, 129, 130
  plus grep over 1–132/theories-h2/theories2 for this lane's keywords; a
  collision with an in-flight title would be a naming clash, not duplicated
  work (mechanism here is specific).
- Friction: first toy (exact curve b²=a³−a+30 in a box) had only 2 points and
  a degenerate hull — useless; replaced with the divisibility toy above,
  which matches the Mumford constraint shape. Rule: sanity-check toy survivor
  counts before computing hulls.
- No Lean, no GHA, no git touched, per brief.
