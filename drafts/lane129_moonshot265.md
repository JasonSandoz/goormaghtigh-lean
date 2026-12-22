# Moonshot265 — Bruin–Stoll fake-Selmer local-image sieve on the C19 missing coset: LIVE

Verdict: **LIVE** (exact test `drafts/lane129_moonshot265.py`, log
`drafts/lane129_moonshot265.log`, EXIT:0, 24.1s). **No rational
point of C19 lies in the missing coset** `{c in F2^6 : c5+c6=1}`
(within the exported GRH-conditional kernel, GRH=1): the single
auxiliary prime **p=7** excludes all 32 missing-coset classes.
H2 OPEN, `closes=0`, `delta_paid=0`, span still **5/6** (no sixth
generator found), Coleman promotions=0. No commit/push, no local
Lean; only `drafts/lane129_moonshot265.{py,md,log}` written.

## Mechanism (new computation, design existed uncomputed)

`drafts/bruin_stoll_fake_selmer.md` (2026-12-19) designed a slice
fake-Selmer set at v=2,3 only and was never computed; no
two-cover/fake-Selmer local image appears in moonshots 230–256
(grepped). Here: each kernel coord vector c has an explicit
representative `beta_c = prod amb_i^{(KB c)_i}` from
`drafts/c19_selmer_export.json` (`ambientGeneratorCoeffs` +
`kernelCert.kernelBasis`; asserted `basisLeftInv*KB=I`,
`KB*d0Coords=d0`), so the missing coset can be localised without
the missing generator. At auxiliary p (odd, p∉S, g separable
mod p, beta_j unit above p), a rational point P with coords c
forces `Lambda_p(c) = mu_p(P)` in
`prod_{g_i|g mod p} F_{p^{deg g_i}}^*/squares`, components
Legendre_p of norms: `Lambda_p` from `Res(g_i,beta_{e_j})`;
`mu_p(y)` from `delta(P)=y-theta = z(yz-1)` mod squares, norm
`y^{d_i} g_i(0) g_i(1/y)`, plus Weierstrass-disk vectors
(`f(y0)=0`: bit `Legendre f'(y0)` on the linear factor, valuation
even since `X^2=(y-theta)h(y)`) and infinity-disk vectors
(`s*(d_i mod 2)`, s∈{0,1}; odd valuation excluded as beta_c is a
unit above p). Known span = ker L asserted (orbit coords via
`mumford_gap.Slice(19)` scratch + D14/crack20/crack25 from
crack33.py: rank 5, all L=0).

## Result

- p=7: factor degrees [1,2,16,18], |mu_7|=4, Lambda_7 columns
  `[[0,0,0,0],[0,1,1,0],[0,1,1,0],[0,1,1,0],[0,0,1,1],[0,0,1,1]]`,
  so missing-coset Lambda values are exactly
  `{[0,0,1,1],[0,1,0,1]}`, disjoint from mu_7: **32/32 killed
  at p=7 alone** (8 of them already at p=5).
- Calibration: `Lambda_p(d0Coords)=mu_p(0)` asserted at all
  **44/44** used primes p≤200 (2 skipped: p=2,3∈S); mutation
  (flip one bit) breaks it; p=5,7 Lambda/mu recomputed
  independently via sympy resultants mod p, exact match.
- Ceiling, whole: exclusion is inside the exported kernel
  identification (GRH=1, delta_class still owed — a point whose
  true Selmer class had a component outside the exported kernel
  is not addressed); it does **not** give the sixth generator,
  saturation, or the Coleman true annihilator (log-span rank 6
  still needed there).

## What it buys / next step (for integrator, not claimed here)

Rational points satisfy coords in ker L = known span, i.e.
`[P-inf] in Gamma + 2J(Q)` modulo the GRH kernel identification
and injectivity of J(Q)/2J(Q)->Selmer. The image of
`Gamma + 2J(Q)` in J(F_l) is `Gamma_l + 2J(F_l)`, computable
without the sixth generator — so a Mordell–Weil/Stoll sieve
consuming Gamma+2J(Q) cosets could replace the cond1-at-Gamma
step that fails by dimension (5<6) at C19. Whether the repo's
cond2 consumption can be re-pointed at those cosets is a theory
audit for the integrator; not asserted here. Producer search for
the sixth generator remains relevant for Coleman/saturation.

RESULT moonshot265 verdict=LIVE pmax=200 primes_used=44
primes_skipped=2 missing_coset=32 killed=32 survivors=[]
calib_d0=44/44 span=5/6->5/6 delta_paid=0 closes=0 grh=1
EXIT:0

## Friction

- `mumford_gap.Slice(19)` setup took 13.9s in scratch just for
  orbit coords; script hardcodes them with provenance instead of
  importing Slice (rule: quote coords with source, don't pay
  Slice setup in a light sieve script).
- sympy GF(p) factor coefficients arrive as signed
  representatives; every consumer must reduce mod p before
  Legendre/determinant use (resultant cross-check at p=5,7
  caught-or-confirmed this; keep that check in any reuse).
