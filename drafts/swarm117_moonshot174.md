# swarm119 moonshot174 (swarm117 series) — Propp–Wilson coupling from the past (CFTP monotone exact sampling) for the missing generator

Status: **KILLED (cheap, exact toy + reducibility/support obstruction).**
No Lean/GHA/git. closes=0, delta_paid=0. Not progress; a
tested-and-killed moonshot.

## Target / pitch

Gap-1 slices (t17 4/5, t18 10/11, C19 5/6, t12 6/7 known orbit-divisor
span vs Selmer kerDim) need one more generator: an explicit Mumford
pair / divisor class outside the known span, or a certificate none
exists (saturation). Pitch: run a Markov chain on the Mumford box
whose stationary distribution is uniform on screen survivors, and use
Propp–Wilson coupling from the past (CFTP) — run coupled copies from
time -T for every starting state, doubling T until they coalesce —
to draw an *exact* (not merely asymptotic) uniform survivor. Hope:
exactness converts sampling into a certificate: either the exact draw
lands in the missing coset (generator found), or coalescence itself
certifies the survivor set / saturation, with no burn-in bias to
argue about in Lean.

Distinct from prior lanes: Markov-basis MCMC on the Mumford fiber
(moonshot106 — ordinary MCMC, no exactness/coalescence), parallel
tempering/annealing (45), log-Sobolev mixing (137), Galton–Watson
survivor tree (163), Jarzynski survivor count (130), and B1–B50
(none is exact sampling). Grep for `coupling from the past|Propp`
over drafts/swarm117_moonshot*.md: no hits.

## Cheap test (exact, run this lane, <1s Python)

Toy model of the actual constraint shape: survivors = affine subspace
over F2 (Selmer/parity screens are F2-linear), e.g.
A = {x in F2^4 : x1+x2+x3=0, x2+x4=0} = {0000, 0111, 1010, 1101}.

1. **Single-site Gibbs is frozen (reducible), so no CFTP.** For every
   x in A, the set of coordinates flippable while staying in A is
   empty (verified by enumeration): the direction subspace
   {0000,0111,1010,1101} contains no coordinate vector e_i, so
   resampling any one coordinate conditional on the rest is
   deterministic. This is generic, not a toy accident: a single-site
   move stays in an affine subspace iff e_i lies in its direction
   subspace, and screen constraints couple coordinates precisely so
   that this fails. A frozen chain has every point as its own
   stationary distribution; coupled copies never coalesce except
   trivially, and CFTP never terminates. Block updates that do move
   (resample a whole direction) require a basis of the direction
   subspace — i.e. the linear algebra / known span we already have;
   sampling a random combination of known directions cannot leave
   the known span.
2. **Monotone sandwiching is unavailable.** CFTP is practical only
   with monotone transition maps, where tracking the top and bottom
   states bounds all others. Screen predicates are parity-like:
   f(x1,x2)=x1 xor x2 has table 00->0, 01->1, 10->1, 11->0, neither
   monotone nor antitone in either coordinate jointly with the
   other. There is no product order on Mumford coefficients making
   F2-linear screens monotone, so no two-chain sandwich exists.
3. **General (non-monotone) CFTP coalescence tracking = enumeration.**
   Without monotonicity, detecting coalescence means tracking the
   image of *every* box state under the random maps — a subset of
   the box. Bounding-chain state space is 2^|box|: already
   2^(2^10) ~ 10^308 for a 2^10 toy box, 2^(2^20) ~ 10^315652 for
   2^20. The real Mumford box is vastly larger. Tracking the image
   set is at least as much work as enumerating the box and running
   the sieve deterministically, which also *finds* every survivor
   rather than sampling one.
4. **Exactness is w.r.t. the wrong target (support obstruction).**
   CFTP exactness says: the draw is exactly uniform on survivors
   *in the chosen box*. If the missing generator has no Mumford
   representative inside the box (height bound — exactly what
   saturation would have to rule out), P(draw = missing coset) = 0
   exactly, and coalescence certifies only the box-restricted
   survivor set, not saturation. If it does have a representative
   in the box, deterministic sieve enumeration of the same box finds
   it with certainty; CFTP is then a randomised re-search of a set
   we can already list, with coalescence overhead on top. Either
   way exactness buys nothing: the gap is box-vs-coset support, not
   burn-in bias. (Uniform-on-survivors also weights cosets by their
   in-box representative counts, unknown and unequal, so even the
   hit probability for the missing coset is uncontrolled — not the
   clean 1/K of uniform-on-cosets, a chain we cannot even define
   without a representative of the missing coset to transition to.)

## Verdict

**KILLED.** On F2-linear screen constraints, single-site Gibbs/CFTP
is frozen (no e_i in the direction subspace, exact toy above);
parity predicates admit no monotone sandwich; non-monotone
coalescence tracking costs 2^|box| bounding states, worse than the
deterministic sieve; and exact sampling from in-box survivors has
probability exactly 0 of producing a generator with no in-box
representative, while coalescence certifies nothing about
saturation outside the box. Block-update variants collapse to
random combinations of the known span. No live sub-variant:
read-once / fill / bounding-chain CFTP variants all inherit
obstructions 3–4, and "exact sampling" under any name (perfect
simulation, exact MCMC) is the same mechanism. Do not re-run.

## Friction footer

- Friction: distinctness check required title-grep over
  moonshot1–173 (with in-flight gaps, e.g. 170/173 absent) plus
  keyword grep (`coupling from the past|Propp|multigrid|RANSAC|
  fountain|Paxos|cellular automat`); cheap (~1 min) but title-only
  checking could miss an idea filed under a non-obvious title.
  Mitigation: keyword grep over full moonshot texts, no hits for
  the chosen mechanism.
- No Lean/GHA/git touched, per brief. File written title-first,
  then filled.
