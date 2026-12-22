# swarm132 moonshot219 (swarm117 series) — Kirillov orbit method / coadjoint-orbit geometric quantisation for the missing generator

One NEW moonshot, cheap exact test run, verdict **KILLED**. No Lean/GHA/git.
A killed moonshot is not progress: H2 OPEN, C19 span 5/6 gap 1
(`φ=c5+c6`), t12 span 5/7 gap 2, closes=0, δ_paid unchanged.

Distinctness: title written first, before the test. Grep over
`drafts/swarm117_moonshot*.md` (1–218 on disk; 218 = Noether
continuous symmetry) plus `drafts/theories/`, `drafts/theories2/`
(B1–B50 territory) for `kirillov|coadjoint|orbit method` = 0 hits.
Nearest neighbours, different mechanisms: moonshot38 (level-2
theta / Kummer embedding, Heisenberg–Schrödinger representation
as an embedding of `J_t[2]` — no coadjoint orbits, no
orbit↔irrep classification), 146 (finite Galois-group isotypic
projection / Maschke averaging), 28 (Boolean Fourier/Walsh —
abelian characters only), 208 (Burnside/Pólya finite orbit
counting — orbits of a group on a set, not coadjoint orbits in
`𝔤*`), 52 (Fourier–Mukai). None is Kirillov's orbit method:
irreducible unitary representations of a nilpotent Lie group
↔ coadjoint orbits in `𝔤*`, `dim π = sqrt(|orbit|)` in the
finite analogue, geometric quantisation of a coadjoint orbit
(with polarisation + half-form correction) producing the irrep.

## The idea

Quantise the right coadjoint orbit: put a Heisenberg-type
central extension over the candidate coordinates (the theta
group over `J_t` is the natural one), classify its irreps by
coadjoint orbits, and hope the orbit with the correct central
character is forced to contain — or its quantisation to
produce — a screen-good divisor in the `φ=1` coset at C19
(same shape t12), the way Kirillov theory forces an irrep of
dimension `p` for every nonzero central character, without
sieving the coset.

## Cheap test (run, exact, `/tmp/m219.py`, EXIT:0)

Finite Heisenberg analogue, exact enumeration. `𝔥* = F_p³`,
coordinates `(a,b,λ)`, coadjoint action
`(u,v)·(a,b,λ) = (a+λv, b−λu, λ)`; model `φ=(a+b) mod 2`
(the `c5+c6` shape):

```
p=2 |h*|=8   orbits=5  sizes={1:4, 4:1}   sum_dim2=8   |H|=8   phi_mixed_orbits=1
p=3 |h*|=27  orbits=11 sizes={1:9, 9:2}   sum_dim2=27  |H|=27  phi_mixed_orbits=2
p=5 |h*|=125 orbits=29 sizes={1:25, 25:4} sum_dim2=125 |H|=125 phi_mixed_orbits=4
p=7 |h*|=343 orbits=55 sizes={1:49, 49:6} sum_dim2=343 |H|=343 phi_mixed_orbits=6
A screen_good_phi1 1 orbit_size 9 central_lambda 1 irrep_dim 3
B screen_good_phi1 0 orbit_size 9 central_lambda 1 irrep_dim 3
orbit_data_identical=True screen_input_to_orbit_method=False
abelian_orbit_sizes={1:64} on F2^6 model, invariant functions=all functions, new_info=0
```

Orbit structure confirmed exactly: `λ≠0` ⇒ one orbit per `λ`,
size `p²`, sweeping **all** `(a,b)`; `λ=0` ⇒ `p²` point orbits.
`Σ (dim π)² = p²·1 + (p−1)p² = p³ = |H|`, as Kirillov predicts.

## Why it dies (dichotomy: nonabelian ⇒ orbit mixes φ; abelian ⇒ orbit is a point)

1. **The forced irrep lives on an orbit that is φ-blind.**
   Every `λ≠0` orbit — exactly the ones carrying the forced
   `p`-dimensional irrep — contains all `(a,b)`, hence both
   `φ` values (`phi_mixed_orbits` = every non-point orbit, all
   `p` tested). Any coadjoint-invariant quantity (orbit,
   central character `λ`, dimension, Kirillov character formula
   values) is constant on the orbit and therefore cannot
   separate `φ=0` from `φ=1`, let alone select a screen-good
   point inside the `φ=1` part. Quantisation outputs a Hilbert
   space / representation, not a divisor in the coset.
2. **The screen is not an input to the orbit method.**
   Worlds A/B above share identical orbit data (same orbit,
   `λ=1`, `dim=3`) but A has a screen-good `φ=1` point and B
   has none. Screen-goodness is a finite set of prime
   congruence conditions on a Mumford divisor; it is not a
   function of `(𝔤, orbit, polarisation)`. Any procedure that
   does decide A vs B must input the screen and search the
   coset — that is the existing sieve, with Kirillov adding
   nothing. Same for `δ_class`: class-group data is not a
   coadjoint invariant of any group in sight.
3. **Abelian case collapses to what is already known.** The
   Jacobian torus / Selmer `F2`-space is abelian: bracket 0,
   every coadjoint orbit a point (64 point orbits on the
   `F2^6` model), quantisation = characters = Boolean Fourier
   (moonshot28, killed). The only nonabelian structure
   available, the theta/Heisenberg group, is moonshot38's
   territory and its central character is the level, already
   fixed — it does not vary with the candidate divisor.
4. **Wrong output type regardless.** An irrep / quantised
   Hilbert space is not a divisor, not a span certificate, and
   pays 0 toward span, saturation, cond2, Coleman, or
   δ_class; no Lean-checkable artefact. Polarisation choice
   and half-form correction are extra choices with no
   arithmetic screen to fix them.

Do not retry with Mackey induction / imprimitivity or
Plancherel formula (same representation-theoretic output type,
same screen-blindness), Duflo isomorphism / star products
(deformation quantisation of `𝔤*` — invariant functions still
constant on orbits, point 1), or orbit method for `p`-adic /
finite groups of Lie type (character values of a group that
does not act on the candidate set; A/B indistinguishability
unchanged).

Salvage: none for H2.

`RESULT swarm132_moonshot219 theory=kirillov_orbit_method_coadjoint_quantisation novel=1 orbits_p3=11 sizes=1x9+9x2 sum_dim2=27 phi_mixed=2 worldAB_orbit_data_identical=1 producer=0 verdict=KILLED delta_paid=0 closes=0 EXIT:0`

## Friction footer

- Title-first + grep distinctness clean (0 hits for
  kirillov/coadjoint/orbit-method incl. B1–B50 territory;
  neighbour titles checked, not just keywords: 38 Heisenberg–
  Schrödinger is an embedding, 208 is set-orbit counting —
  neither is coadjoint-orbit classification).
- The kill is a dichotomy (nonabelian orbit mixes `φ`;
  abelian orbit is a point = Fourier), so the exact test only
  had to enumerate coadjoint orbits for `p=2,3,5,7` and exhibit
  the A/B pair; no parameter tuning. Honest caveat recorded:
  `p=2` is outside classical Kirillov hypotheses (odd/`R`
  nilpotent), included only as the `F2`-shaped model — the
  dichotomy already holds at odd `p`, so nothing rests on it.
- Only this file written; no Lean/GHA/git/CAS beyond the
  `/tmp` exact enumeration.
