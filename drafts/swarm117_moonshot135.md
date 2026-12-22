# swarm119 moonshot135 (swarm117 series) — Banaszczyk / Beck–Fiala partial-colouring discrepancy balancing of orbit divisors for the missing generator

One new moonshot, cheap exact test run this lane, verdict **KILLED**
(structural F2 obstruction, not computational). No Lean/GHA/git.
H2 OPEN; `delta_paid=0`, `closes=0`, GRH/iso labels unchanged.

## Distinctness

Grep over `drafts/*.md`, `drafts/theories/`, `drafts/theories2/`,
top-level `*.md` at time of writing: `Banaszczyk`, `Beck-Fiala`,
`Steinitz`, `partial coloring`, `partial colouring`,
`balancing vector` = **0 hits each** (the bare word "discrepancy"
occurs only in its generic sense). Not in B1–B50 / theories /
theories2 and not among swarm117 moonshots 1–134 titles (checked
by title list; 133 was still TBD and 134/136/137 are
Frobenius-sieve / ZX-calculus / Bakry–Émery, none this).
Nearest neighbours, and why this is not them: moonshot43 is
lattice sieving/CVP/SVP (GaussSieve/BDGL/Babai/Voronoi) on the
height/Coleman-log lattice — already KILLED there by the same
hyperplane, and this lane does not re-run it; moonshot2 is
GA/hill-climbing stochastic local search over Mumford
coefficients; moonshot45 is annealing/Wang–Landau on bad-root
energy; moonshot120 is ADMM consensus projections. This lane is
signing/partial-colouring discrepancy theory (Banaszczyk's
balancing theorem, Beck–Fiala) applied to the known orbit
divisors themselves — different object (coefficient signs, not
coefficient search, not a lattice target).

## Idea

Live debts it was aimed at (state per `swarm112_saturation_next.md`
§1 and moonshot43, superseding older gap-1 quotes): C19 span is
5/6 in the computed kernel, span = {c : c4+c5=0} (0-indexed),
closing test c4+c5=1, isoUsed=1/kerDimUpper=7, GRH=1; the
span-full slices (C13 2/2, t15 5/5, t18 11/11, t17 5/5 computed
but iso-gated) still owe 3-saturation (claim C, UNKNOWN
everywhere), consumed by Coleman fusion.

Hope: discrepancy theory is the one classical tool that produces
*small signed combinations* with a guarantee. Banaszczyk: given
vectors v_i in R^n with ‖v_i‖ ≤ 1 there is a signing
ε ∈ {±1}^k with ‖Σ ε_i v_i‖_∞ ≤ √(n) (up to the sharp
constant); Beck–Fiala partial colouring: if each coordinate lies
in at most t of the sets, a partial signing with discrepancy
≤ 2t−1 exists and can be iterated. Apply with v_i = Coleman-log /
height-pairing / screen vectors of the known orbit divisors
D_i: a balanced signed combination Σ ε_i D_i has small height /
small Coleman log, hence (hope) is either (a) a small-height
representative that Mumford-box search would have missed only
because signs were never balanced, landing in the C19 closing
coset, or (b) at span-full slices, a combination whose Coleman
log is divisible by 3, witnessing failure of 3-saturation /
primitivity cheaper than the owed integral-lattice
normalisation design (swarm112 §2).

## Cheap test (exact enumeration, run this lane)

The Selmer coordinate map is a group homomorphism to an
F2-vector space, and −1 ≡ +1 (mod 2), 0 stays 0. So for *any*
signing or partial colouring, the F2 class of Σ ε_i D_i depends
only on the support {i : ε_i ≠ 0}: it is the subset sum of the
known classes, i.e. an element of the known span, by definition.
Balancing quality is irrelevant — a perfect discrepancy-0
signing and the worst signing land in the same span. Enumerated
exactly on the C19 hyperplane basis
{e0, e1, e2, e3, e4+e5} ⊂ F2^6:

```
full signing {+-1}^5:        32 signings,  1 distinct F2 class
                             (= sum of all five basis classes,
                              since -1 = +1 mod 2),
                             closing c4+c5=1 hits: 0
partial coloring {-1,0,1}^5: 243 signings, 32 distinct F2 classes
                             (= the whole known span, subset sums),
                             closing c4+c5=1 hits: 0
best signing discrepancy on the basis vectors = 1
  (Banaszczyk bound ~sqrt(6) = 2.45; Beck-Fiala t=1, bound 2t-1 = 1)
mod-3 residue vectors reached by partial colourings: 243 of 243
```

So even where the discrepancy bounds are met with room to
spare, the closing coset is hit 0 times, necessarily: the known
span is the c4+c5=0 hyperplane and no choice of signs leaves a
subspace. This is the same exact obstruction that killed
moonshot43, but it bites discrepancy theory *before* any
geometry: signs are invisible mod 2, so the entire apparatus
(Banaszczyk, Beck–Fiala, Steinitz, partial-colouring iteration)
acts trivially on the only invariant that defines the missing
generator.

The mod-3 loophole (hope (b)) also closes, by counting: partial
colourings of k generators realise *all* 3^k residue vectors
mod 3 (243/243 above at k=5), because {−1,0,1} is already a
complete residue system. So a "balanced combination with log
divisible by 3" search over signings is exactly the full
(Z/3)^k enumeration that SNF / log-lattice primitivity already
prices (swarm112: C13 pilot first, normalisation is the whole
content) — discrepancy adds no congruence control, since
Banaszczyk/Beck–Fiala bound real coordinates, and a real-small
log vector is not a 3-divisible one. No pruning, no certificate,
no saving over the owed route.

## Verdict

**KILLED.** Discrepancy balancing (Banaszczyk / Beck–Fiala /
Steinitz / partial colouring, all variants) cannot produce the
C19 closing generator (signs vanish mod 2; signed combinations
of known divisors stay in the known span = c4+c5=0 hyperplane,
closing hits 0/32 full signings and 0/243 partial colourings in
the exact test) and cannot decide 3-saturation (partial
colourings exhaust (Z/3)^k, so it is the already-priced SNF /
Coleman-log primitivity enumeration with a real-valued bound
that does not constrain the congruence). Nothing here moves
span, saturation, delta_class, or any GRH/iso label;
`delta_paid=0`, `closes=0`.

What would revive it: nothing within signing of *known*
divisors — revival would require a genuinely new divisor class
outside the span to balance with, at which point the span gap
is already closed by that class and discrepancy is decoration.
Do not re-dispatch as "signed/weighted orbit combination
search" under another name; any coefficient scheme with
coefficients in Z acting on known classes has F2 image inside
the known span, and mod-3 image inside the full (Z/3)^k already
owned by the saturation route.

## Friction footer

Friction: this lane's first title (Voronoi relevant vectors of
the height lattice) was written to the file before checking
moonshot43's body, which already names and kills Voronoi/CVP by
the same hyperplane — title-list distinctness is not enough
when a neighbour's *body* enumerates variants. Pivoted to
Banaszczyk/Beck–Fiala (0 grep hits, bodies checked) before
filling. Rule: before writing a moonshot title, grep the
candidate keyword over `drafts/swarm117_moonshot*.md` bodies,
not just titles; a keyword appearing in a killed neighbour's
variant list is spent. Also: C19 span state had to be taken
from swarm112/moonshot43 (t17/t18 span-full, C19 c4+c5=0),
superseding the gap-1 summary in memory — quote slice state
from the newest saturation/span file, not from memory.
