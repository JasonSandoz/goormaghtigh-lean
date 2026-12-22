# swarm134 moonshot223 (swarm117 series) — Kodaira vanishing (ample-twist H^i(X,K_X⊗L)=0, section existence) for the missing generator

One NEW moonshot, cheap exact test run, verdict **KILLED**. No Lean/GHA/git.
A killed moonshot is not progress: H2 OPEN, C19 span 5/6 gap 1
(`φ=c5+c6`), t12 span 5/7 gap 2, closes=0, δ_paid unchanged.

Distinctness: title written first, before the test. Grep for
`kodaira|akizuki|nakano vanishing|kawamata.viehweg|viehweg` over
`drafts/swarm117_moonshot*.md` (219 files on disk, through 222),
`drafts/theories/`, `drafts/theories2/` (B1–B50 territory),
`master-theory.md`, `dead_end.md`, `theories-h2.md` = 0 hits.
Nearest neighbours, different mechanisms: 38 (level-2 theta /
Kummer embedding — Heisenberg action on theta functions, no
vanishing theorem), 46 (Okounkov body / SAGBI semigroup of
`(J,Θ)`), 52 (Fourier–Mukai / spherical twists on `D^b(J_t)`),
105 (Bridgeland tilt stability / wall-crossing), 139 (AHK Hodge
theory for the Selmer matroid — Hodge–Riemann for a matroid Chow
ring, not Kodaira vanishing on a variety). None is Kodaira
vanishing: for `X` smooth projective over `ℂ` and `L` ample,
`H^i(X, K_X ⊗ L) = 0` for all `i > 0` (Akizuki–Nakano /
Kawamata–Viehweg are its strengthenings); on a curve of genus `g`
this is `H^1(C, K_C ⊗ L) = 0` whenever `deg L > 0`, i.e.
`deg(K_C ⊗ L) = 2g−2+deg L > 2g−2`.

## The idea (steelman)

Apply Kodaira vanishing on `C_t` (or on its Jacobian `J_t` with an
ample theta-type bundle) with the ample bundle `L` twisted so that
sections of `K ⊗ L` correspond to effective divisors in the missing
`φ=1` coset (C19; same shape t12). Vanishing `H^1 = 0` plus
Riemann–Roch then gives `h^0 = deg − g + 1 > 0` outright, so an
effective divisor in the desired class exists without sieving the
coset — producing the missing generator, or, if the twist is chosen
to encode the prime screens, certifying the coset is empty when
vanishing fails.

## Cheap test (run, exact, inline python3, EXIT:0)

C19-shaped model `X={0,1}^6`, `φ=c5+c6`, `|ker φ|=|φ=1 coset|=32`;
curve Kodaira data `(g, d=deg L, h^0(K⊗L), h^1(K⊗L))`; twists by
degree-0 classes `m∈X` (the `Pic^0` direction).

```
|ker|,|coset| 32 32
g 2 (d,degKL,h0,h1) [(1, 3, 2, 0), (2, 4, 3, 0), (3, 5, 4, 0), (4, 6, 5, 0)]
g 3 (d,degKL,h0,h1) [(1, 5, 3, 0), (2, 6, 4, 0), (3, 7, 5, 0), (4, 8, 6, 0)]
g 4 (d,degKL,h0,h1) [(1, 7, 4, 0), (2, 8, 5, 0), (3, 9, 6, 0), (4, 10, 7, 0)]
g 5 (d,degKL,h0,h1) [(1, 9, 5, 0), (2, 10, 6, 0), (3, 11, 7, 0), (4, 12, 8, 0)]
twists 64 kodaira_tuple (2, 1, 2, 0) constant_under_all_twists True phi_flipping_twists 32
x0 phi 1 A coset-good [(0, 0, 0, 0, 1, 0)] B coset-good [] agree_on_ker True same_kodaira_tuple True
twists_with_h0>0 64 of 64  phi0_twists_with_section 32
h0 2 P^{h0-1}(F2) points 3 candidate_coset_size 32
d=0: degK 2 h1(K)=g 2 ample_hypothesis_fails True
RESULT exact EXIT:0
```

## Why it dies

1. **Kodaira data is invariant under exactly the twist that moves
   the answer.** Twisting `L` by a degree-0 bundle `M∈Pic^0`
   leaves `deg L`, ampleness, `h^1(K⊗L)=0` and (by Riemann–Roch)
   `h^0=d+g−1` unchanged — in the model the tuple `(2,1,2,0)` is
   constant under all 64 twists, while 32 of those twists flip
   `φ`. The missing generator *is* a class/coordinate in that
   `Pic^0`/coset direction, so vanishing is blind to it by
   construction: worlds A (unique coset-good `x0=(0,0,0,0,1,0)`)
   and B (no coset-good point), agreeing on `ker φ`, have
   identical Kodaira data for every `(g,d)` checked. No
   vanishing statement separates them.
2. **Section existence is automatic, hence carries no screen
   information.** For every `d>0`, every genus, and every twist —
   including all 32 `φ=0` twists and screen-bad classes —
   `h^0>0` already. So "vanishing + RR gives an effective
   divisor" fires unconditionally; the divisor it gives is in
   whatever class `L` was chosen in. Choosing `L` so that class
   is `φ=1` *and* has a representative passing the prime screens
   (local conditions at `S`, parity) is the original coset
   problem, untouched. Effective ≠ Selmer/screen-good, and
   ampleness (positivity of degree / a Kähler class over `ℂ`)
   has no slot for the `F2` place-by-place screens.
3. **The output type is wrong and unselective.** Vanishing
   returns a dimension, not a divisor: the section space is
   `P^{h^0−1}(ℂ)`, infinite, with no `φ` defined on it (even its
   `F2`-points number `2^{h^0}−1=3` at `h^0=2`, against a
   32-point coset, with no canonical labelling). Extracting a
   named Mumford divisor from it requires exactly the sieve.
   The contrapositive direction is equally empty: vanishing
   never fails inside its hypothesis (`d>0` always gives
   `h^1=0` on a curve, in any characteristic, by degree alone);
   it only fails at `d=0`, where `h^1(K)=g` but ampleness —
   the hypothesis — is already gone, so failure certifies
   nothing about the coset. On `J_t` instead of `C_t` the same
   `Pic^0(J_t)`-twist invariance applies, and Kodaira there is
   a characteristic-0 statement while the screens are mod-2
   arithmetic at finite places.

No salvage as producer or certificate: what survives is only the
generic fact `h^0(K⊗L)=d+g−1>0`, already implied by Riemann–Roch
degree counting, which neither finds a coset divisor nor bounds
`δ_class`. Do not retry as Akizuki–Nakano / Kawamata–Viehweg /
Nadel multiplier-ideal vanishing (same twist-invariance, point 1)
or as Serre vanishing `H^i(X,L^{⊗n})=0` for `n≫0` (same automatic
section existence, point 2, with an unspecified `n` besides).
Critical path unchanged: C19 gap-1 / t12 gap-2 orbit-divisor
production, iso discharge, saturation/Coleman fusion, δ_class
formalisation.

## Friction

- First candidate (Brunn–Minkowski / Prékopa–Leindler) was dropped
  before writing: an en-dash in the first grep pattern
  (`Brunn.Minkowski`) missed moonshot200, which is exactly that
  mechanism; a plain-substring re-grep (`Brunn`) caught it.
  Grep mechanism names as bare substrings, never with punctuation
  patterns, or en-dashes in titles silently hide prior art.
- `ample` alone hits 66 moonshot files as a substring of
  "example/sample", so distinctness had to rest on the theorem
  names (`kodaira|akizuki|viehweg`), not the hypothesis keyword.
