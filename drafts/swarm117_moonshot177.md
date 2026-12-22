# swarm119 moonshot177 (swarm117 series) — Gromov δ-hyperbolic groups / Dehn algorithm + small cancellation C'(1/6) word reduction for the missing generator

## Verdict: KILLED (cheap, structural — no computation on slices needed)

## The moonshot as proposed

Gap-1 slices (per status context): known orbit-divisor span is codimension 1
in the Selmer kernel — t12 6/7, t17 4/5, C19 5/6, t18 10/11. The missing
generator is any kernel vector outside the known span.

Encode the search as a word problem: generators `S` = known orbit divisors
plus Mumford-box moves, relators `R` = Jacobian relations + prime-screen
relations, giving `G = <S | R>`. If `G` were δ-hyperbolic (Gromov), or
satisfied small cancellation `C'(1/6)`, then Dehn's algorithm would solve the
word problem greedily in linear time: any word representing a candidate
reduces by repeatedly replacing a subword that is more than half a relator
by the shorter complementary arc. A long random/screen-surviving word would
collapse to a short normal form, and reading off that normal form would
exhibit the missing generator (or certify a candidate lies in the known span)
without enumerating the box.

## Why it dies: a two-horn dichotomy

**Horn 1 — faithful presentation ⇒ not hyperbolic.**
Jacobian addition is abelian, so every pair of generators commutes:
`[a,b] = 1` is a relator for all `a,b ∈ S`. On every gap-1 slice the known
span has dimension ≥ 4 (4, 5, 6, 10 above), so there are at least two
independent commuting generators. Insofar as those generators have
independent infinite-order images (the free part of `J_t(Q)`), they generate
a `Z²` subgroup. A δ-hyperbolic group contains no `Z²` subgroup (flat torus
theorem; equivalently, centralizers in hyperbolic groups are virtually
cyclic, but the centralizer of `a` here contains the independent element
`b`). Hence a faithful `G` is not hyperbolic for any δ, Dehn's algorithm
has no correctness guarantee, and greedy reduction can stall on a word that
is trivial / in-span but locally irreducible — exactly the failure mode the
moonshot needed to exclude.

**Horn 2 — kill the obstruction ⇒ unsound or vacuous.**
To get hyperbolicity one must quotient away commutativity or independence,
but then the quotient map is not injective on the elements we care about:
a short reduced word in the quotient need not represent the same Jacobian
element / kernel vector, so the "generator read off the normal form" is not
certified to be in the kernel or outside the known span. The remaining
escape — work entirely in the finite kernel `K ≅ (F₂)^d` — makes `G` finite,
hence trivially hyperbolic, but with δ comparable to the diameter of the
Cayley graph: hyperbolicity then carries no compression and greedy reduction
is just Gaussian elimination / BFS in disguise, i.e. the linear algebra
already in hand. No new producer, no new certificate.

**Small cancellation fails even before hyperbolicity.** The unavoidable
commutator relators `r_ab = a b a⁻¹ b⁻¹` have length 4. `C'(1/6)` requires
every piece (a word common to two distinct symmetrized relators) to have
length `< 4/6 < 1`, i.e. no nonempty pieces at all — impossible since single
letters already recur across relators. Verified by exact enumeration of the
symmetrized commutator relator sets (script run inline, 2026-12-21):

```
n=2  relators=8   L=1 pieces=4   piece ratio >= 1/4 = 0.25
n=4  relators=48  L=1 pieces=8   piece ratio >= 1/4 = 0.25
n=5  relators=80  L=1 pieces=10  piece ratio >= 1/4 = 0.25
n=6  relators=120 L=1 pieces=12  piece ratio >= 1/4 = 0.25
n=10 relators=360 L=1 pieces=20  piece ratio >= 1/4 = 0.25
C'(1/6) needs piece < 0.667 letters: FAILS at L=1 for every n>=2
t12 known 6/7, t17 4/5, C19 5/6, t18 10/11: independent commuting gens >= 2 on all gap-1 slices
```

(Length-2 pieces also abound, ratio ≥ 1/2, so even `C'(1/4)` and `C'(1/2)`-style
greedy thresholds are not available from these relators; adding screen
relators only adds pieces, never removes the commutator pieces.)

## Distinctness

Not among B1–B50 or swarm117 moonshots 1–176 (titles scanned; the only
"Gromov" hits are Gromov–Witten, moonshot117, and Gromov–Wasserstein in
moonshot40 — different subjects; no hyperbolic-groups / Dehn / small-
cancellation entry; moonshot178, already present, is Bang–Zsigmondy+LTE).

## What would revive it

Nothing short of a nonabelian faithful encoding of the kernel coset whose
relations are not forced to include commutators — but the target object is
a vector in an `F₂`-space / element of an abelian group, so any faithful
encoding inherits commutativity. A genuinely nonabelian lift (e.g. a
Heisenberg-type central extension where the missing vector is detected by a
commutator pairing) is a different moonshot (cf. moonshot38, level-2 theta /
Heisenberg–Schrödinger) and would still face Horn 1 for its abelian
subgroups of rank ≥ 2. Do not spend slice computation on this.

## Friction footer

- Friction: moonshot numbering is non-monotonic on disk (178 already existed
  before 177 was written; 174–176 absent at scan time), so distinctness had
  to be checked by scanning all titles rather than trusting the number.
  Smallest fix: keep doing the title scan; it is one `head -1` loop.
- No Lean, no GHA, no git used, per brief. Kill is structural + a 20-line
  exact enumeration; no slice data was recomputed or assumed beyond the
  known-span dimensions in the status context.
