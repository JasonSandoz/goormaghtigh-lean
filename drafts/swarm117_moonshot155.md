# swarm119 moonshot155 (swarm117 series) — Gaussian comparison (Slepian / Gordon / Sudakov–Fernique, generic chaining) for the missing generator

## Target

The gap-1 orbit-span slices (t17 4/5, t18 10/11, C19 5/6, t12 6/7): find
the one missing Mumford generator in the coefficient box `B`, i.e. the
candidate `u ∈ B` whose score `S(u)` (screens passed / negative bad-root
energy) is maximal, without scanning all of `B`.

## Idea

Put a centred Gaussian process `{Z_u}_{u∈B}` on the box with covariance
built from prime-screen overlap,
`Cov(Z_u, Z_v) = #{screens on which u,v agree}` (normalised). Then:

- **Slepian / Sudakov–Fernique:** if a simpler process `{Y_u}` (e.g. one
  with tree/ultrametric covariance, or independent coordinates) has
  `E[(Z_u−Z_v)²] ≤ E[(Y_u−Y_v)²]` for all `u,v`, then
  `E sup_u Z_u ≤ E sup_u Y_u`.
- **Gordon:** the same comparison for `E min_u max_v`-type saddle values.
- **Talagrand generic chaining:** `E sup Z ≍ γ₂(B, d)` for the canonical
  metric `d(u,v)² = E[(Z_u−Z_v)²]`, with Sudakov minoration giving the
  matching lower bound from packing numbers.

Hope: bound `E sup S` from above by a computable process and from below
by Sudakov packing, squeeze until the supremum is pinned, and read off
that a unique survivor must exist / where it sits — a saturation
certificate without evaluating `S` on all of `B`.

## Distinctness

Not B1–B50 and not swarm117 moonshots 1–154. Nearest neighbours, all
different mechanisms: moonshot147 (Fisher–Rao information geometry /
Cramér–Rao on the screen likelihood — Riemannian geometry of a parametric
family, not Gaussian-process comparison), 129 (Bonami–Beckner
hypercontractivity — noise-operator smoothing of the indicator), 114
(anytime-valid e-values / test martingales), 152 (Shearer / Loomis–Whitney
projection entropy), 153 (Cheeger / expander mixing), 154 (operads /
Koszul duality). Grep for `Slepian|Sudakov|Fernique|Gaussian comparison`
over `drafts/` returned no hits before this file.

## Cheap test (exact, python3, EXIT:0)

Two-point box `B = {X, Y}`, standard bivariate Gaussian with correlation
`ρ`. Closed form: `max(X,Y) = (X+Y+|X−Y|)/2`, so
`E max = sqrt((1−ρ)/π)`, while `P(argmax = Y) = P(X−Y<0) = 1/2` for every
`ρ < 1` by symmetry:

```
rho=-0.9 E[max]=0.777682 P(argmax=Y)=0.500000
rho=-0.5 E[max]=0.690988 P(argmax=Y)=0.500000
rho=+0.0 E[max]=0.564190 P(argmax=Y)=0.500000
rho=+0.5 E[max]=0.398942 P(argmax=Y)=0.500000
rho=+0.9 E[max]=0.178412 P(argmax=Y)=0.500000
EXIT:0
```

The comparison-controlled quantity `E sup` moves by a factor >4 across
this family while the location information is identically zero. Slepian /
Gordon / Sudakov–Fernique / γ₂ all control exactly this quantity (expected
supremum of a centred process); none of them sees `argmax`.

## Why it dies (structural)

1. **Wrong functional.** Every comparison theorem bounds `E sup_u Z_u`.
   The missing generator is an `argmax` identity plus a uniqueness/gap
   statement (top score strictly above second). Expected-supremum bounds
   give neither: the test above shows `E sup` can be squeezed arbitrarily
   while `argmax` stays a fair coin. Anti-concentration for the top-two
   gap is a different, unavailable input.
2. **The answer must be injected as the mean.** Location information can
   only enter via a non-centred process, `Z_u = μ_u + noise` with
   `μ_u = S(u)` — i.e. evaluating the score on every candidate, which is
   the original full box scan. Centred comparison is location-blind by
   symmetry, as computed.
3. **Covariance construction already costs the scan.** The screen-overlap
   Gram matrix needs each candidate's screen vector (diagonal alone is
   `|B|` screen evaluations); pairwise entries are worse. There is no
   regime where building `Cov` is cheaper than finding the survivor
   directly, and once screen vectors are known the survivor is read off
   exactly, no Gaussian machinery needed.
4. **Probabilistic ≠ certificate.** The screens are deterministic; the
   Gaussian randomness is invented. An expectation bound over invented
   noise cannot certify a specific survivor for Lean/LTS consumption —
   at best it is a heuristic for where to look, strictly dominated by the
   exact screen data it was built from.

## Verdict

**KILLED** (structural, cheap exact test above). Gaussian comparison
controls expected suprema, which carry no argmax/location information
without injecting the full score vector as the mean — at which point the
search is already done. Do not revisit Slepian/Gordon/Sudakov–Fernique/
generic-chaining variants for the gap-1 slices. No Lean/GHA/git used.

## Friction footer

- Title-first placeholder written before any investigation, then filled —
  no friction.
- Distinctness check was one grep over `drafts/` plus the moonshot title
  list; moonshot152 was still title-only when checked, so distinctness
  against in-flight lanes rests on titles (152 Shearer, 153 Cheeger,
  154 operads — all disjoint from Gaussian comparison).
- Cheap test needed only the two-point closed form; no box data, caps, or
  heavy slots touched.
