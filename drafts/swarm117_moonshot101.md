# swarm119 lane12 moonshot101 — Jacquet relative trace formula / Kuznetsov–Waldspurger periods for the missing generator

## Verdict: KILLED (cheap test: degree/type mismatch + scale; no computation needed)

A killed moonshot is not progress: H2 OPEN, closes=0, δ_paid unchanged,
span gaps (t17 4/5, t18 10/11, C19 5/6, t12 6/7) unchanged.
No Lean / GHA / git run in this lane.

## Distinctness

Grep over all `drafts/*.md` for
`waldspurger|kuznetsov|relative trace|gross.prasad|ichino|period integral`
returned **no hits** (other than this file's stub). So this mechanism is
absent from B1–B50, theories/theories2, and swarm117 moonshots 1–100
(97–100 were still stubs at scan time; their eventual text could not be
checked, but none of the mechanism terms above was present anywhere in
`drafts/`).

Adjacent but distinct:
- theories2/t07 (automorphy of `L(J_t,s)` / Hilbert modular forms):
  uses the L-function for analytic rank / effective Chebotarev. This
  lane instead proposed *period integrals* (Waldspurger / Gross–Prasad /
  Ichino) and the *relative trace formula* (Jacquet; Kuznetsov as the
  GL₂ case) as a producer/detector of the missing orbit-divisor
  generator. Different input, different output, tested on its own terms.
- moonshot84 (Katz–Sarnak low-lying zeros), moonshot91 (Gross–Zagier
  Heegner points): spectral statistics / CM points, not periods/RTF.
- moonshot65 (Kudla arithmetic theta lifting): theta series, not RTF.

## Idea

Setup (from theories2/t07): `C_t : X² = 4R_{2t}(y) − 3`, genus `g = t−1`,
`J_t = Jac(C_t)`. Hard slices t17/t18/C19 have `g = 16/17/18` and a
span gap of 1: known orbit divisors span all but one dimension of the
Selmer kernel.

Hope: a period integral `∫_{[H]} φ` of an automorphic form `φ`
attached to `J_t`, over a subgroup `H` (torus for Waldspurger,
`GL_n × GL_{n−1}`-type for Gross–Prasad, triple product for Ichino),
detects / produces the missing generator — e.g. nonvanishing certifies
the extra class exists in a form convertible to an explicit Mumford
`(u,v)`, or the RTF geometric side enumerates the relevant orbits
(= divisors) while the spectral side is computable.

## Cheap test (three independent kills)

1. **Degree kill for the computable case.** Kuznetsov / Waldspurger in
   their computationally realised form are GL₂ tools: they act on a
   modular form whose L-function has degree 2. `L(J_t, s)` has degree
   `2g = 32/34/36` at t17/t18/C19. There is no GL₂ form encoding `J_t`
   (that would force an elliptic-curve isogeny factor carrying the whole
   Jacobian, false at genus ≥ 16 with the known Selmer kernel dims
   5/11/6). So the only version of RTF anyone can compute does not apply.

2. **Type mismatch (the decisive kill).** Waldspurger/Gross–Prasad/
   Ichino formulas have the shape
   `|period(φ, test vector)|² = C · L(1/2, π) · ∏ local factors`.
   Input: an automorphic representation `π` plus a chosen test vector.
   Output: one complex scalar, i.e. essentially the central L-value.
   The missing object is an explicit divisor class — a specific vector
   in a known finite F₂ space (the 1-dimensional span quotient), with a
   Mumford `(u,v)` representative that must pass exact checks to feed a
   Lean certificate. There is no known map from a 2-Selmer / orbit-
   divisor class to a test vector such that the period separates
   classes; constructing a test vector that encodes the missing class
   presupposes already having the class (circular). And a single
   zero/nonzero bit about `L(1/2, π)` — analytic-rank information —
   cannot name which coset representative is missing, nor certify
   saturation, nor produce `(u,v)`. Even a perfect period computation
   pays 0 toward span, saturation, Coleman fusion, and δ_class.

3. **Scale kill for the general case.** Granting automorphy of `J_t`
   (itself unproved — t07's open hypothesis) puts `π` on `GL_{2g}` /
   `GSp_{2g}` with `g = 16–18`: `dim GL_{2g} = (2g)²−1 = 1023/1155/1295`,
   Siegel upper half-space dimension `g(g+1)/2 = 136/153/171`
   (computed directly). RTF at that rank, at level = conductor of `J_t`
   (bad primes dividing the discriminant of `4R_{2t}−3`), has no
   algorithm, no software (and no Magma licence in any case), and a
   spectral side with no truncation bound anywhere near the Mumford box
   sizes already being screened (~2³¹, moonshot92). Known RTF
   computations live at GL₂/GL₃, low level — orders of magnitude of
   rank away.

Any one of (1)–(3) kills it; (2) kills it even if (1) and (3) were
magically solved, because the output type cannot feed the certificate
pipeline.

## What would revive it

An explicit, proved dictionary `Selmer/orbit-divisor class ↦ test
vector` with a period-separation theorem (periods distinguish the
missing coset), *plus* a computable low-rank quotient of `J_t` to run
it on. The second half alone collapses this into t07 / Frey-modular
territory; the first half is a new theorem in the Langlands program,
not a computation this project can dispatch. Neither is on any horizon
relevant to H2.

## Friction footer

- Friction: moonshots 97–100 were still stubs during the distinctness
  scan, so "distinct from 1–100" rests on a whole-`drafts/` mechanism
  grep (zero hits) rather than reading finished titles. Smallest fix
  applied: grep mechanism-specific terms (`waldspurger`, `kuznetsov`,
  `relative trace`, `ichino`) across all drafts, not just moonshot
  titles — generic terms like "automorphic" would have false-collided
  with theories2/t07.
- Friction: adjacent t07 (automorphy) initially looked like a possible
  duplicate; reading its claim section separated L-function/rank use
  from period/RTF use. Rule kept: check the nearest neighbour's actual
  mechanism, not its title keywords.
- No Lean/GHA/git; genus/box inputs borrowed from theories2/t07 and
  moonshot92, flagged as borrowed — verdict is insensitive to their
  exact values (any `g ≥ 2` triggers kill 1, any genus triggers kill 2).
