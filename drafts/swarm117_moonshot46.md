# swarm117 lane109 moonshot46 — Okounkov body / SAGBI valuative semigroup of (J, Θ) as a missing-generator producer

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write (test
script `/tmp/m46_test.py`). **A killed moonshot is not
progress:** H2 OPEN, C19 span 5/6 (missing functional
`c5+c6=1`), delta_paid=0, closes=0, all GRH labels whole.

## Novelty check

Grepped all of `drafts/` plus root `*.md` (covering
theories t01–t25, theories2 t01–t25 incl. its N-series,
B1–B50, and the 45 `swarm117_moonshot*.md` files present)
for `okounkov`, `sagbi`, `valuative semigroup`,
`newton-okounkov`: zero hits. Distinct from moonshot38
(level-2 theta group / Heisenberg / Kummer embedding —
that works with the finite Heisenberg action on
`H⁰(J, 2Θ)`; this works with a flag valuation and the
convex geometry of all `H⁰(J, nΘ)` at once) and from
theories2 t01 N07 (tropical Jacobian / Berkovich skeleton
annihilator — a non-archimedean degeneration; see below
for where the two would collide).

## The moonshot

C19: `C: X² = f(y)`, `f = 4R₃₈(y) − 3`, deg `f` = 37,
genus `g = 18`, `J = Jac(C)` with principal polarization
`Θ`. Pick a full flag of subvarieties in `J` (or a
rank-18 valuation on `Q(J)`) and form the Okounkov body
`Δ(J, Θ) ⊂ R¹⁸` and its valuative semigroup
`Γ = {(n, v(s)) : s ∈ H⁰(J, nΘ)}`. Hope: (i) the body is
a concrete convex set of volume `Θ¹⁸/18! = 1`, so lattice
points / semigroup holes are a *finite, enumerable*
certificate space in which the missing generator (a
rational point / Selmer class with `c5+c6=1`) might be
read off as a distinguished lattice point, instead of
searching the Mumford coefficient box (deg-17, weight-7
box alone ≈ 2.11×10⁹ candidates, per moonshot39);
(ii) a SAGBI / initial-algebra degeneration turns `J`
into a toric variety whose monomials are the semigroup,
making the span condition combinatorial. Curve-level
variant: Okounkov body of a degree-`d` divisor on `C`
itself, semigroup = pole-order semigroup at `∞`.

## Cheap test (run here, python3, <1 s)

The construction outputs sections of line bundles, and
the counts leave no window where it could output a point:

```
g=18  vol(Δ(J,Θ)) = Θ^g/g! = 1   (principal polarization)
n=1  h0(J,O(nΘ)) = n^g = 1
n=2  h0 = 262144
n=3  h0 = 387420489
n=4  h0 = 68719476736      (> 2.11e9 Mumford box)
Weierstrass gaps at ∞ (hyperelliptic): odd 1..35, count 18 = g
```

Three independent obstructions, each sufficient:

1. **Type mismatch / circularity.** The missing object is
   a point `P ∈ J(Q)` (equivalently its Selmer coords,
   `c5+c6=1`). An Okounkov body/semigroup is built from
   a *chosen* divisor and flag and records valuations of
   its sections. The only way `P` enters is by choosing
   the translated divisor `Θ_P` — i.e. by already having
   `P`. No map from `Δ(J, Θ)` or `Γ` to `J(Q)` is
   defined by the theory; bodies of algebraically
   equivalent divisors share the volume and numerical
   data, and distinguishing translates is exactly the
   original problem in convex-geometric clothing.
2. **No search window.** At `n=1`, `h⁰(J, O(Θ)) = 1`
   (principal polarization): the unique section's zero
   locus is `Θ` itself, zero freedom, nothing to
   enumerate. By `n=4` the section space
   (`4¹⁸ ≈ 6.9×10¹⁰`) already exceeds the Mumford box
   it was meant to replace, and searching it is
   theta-function zero-finding — moonshot38's Kummer
   coordinates with a flag valuation relabelling them.
   There is no intermediate `n` where the semigroup is
   both rich enough to encode `P` and smaller than the
   box.
3. **Curve-level variant is already owned.** On `C`, the
   Okounkov body of a degree-`d` divisor is an interval
   of length `d` and the semigroup at `∞` is the
   Weierstrass semigroup (gaps = odd numbers `1..35`,
   verified above) — i.e. the coordinate ring
   `Q[y, X]/(X²−f)` the Mumford representation already
   uses. A degree-0 class is not effective and not a
   section; making it effective by adding `18·∞` is
   choosing the missing divisor. And the SAGBI/toric
   degeneration of `J` in (ii) requires a totally
   degenerate reduction to be a toric degeneration of
   the abelian variety at all — that is theories2 N07's
   tropical Jacobian, already staffed/killed there; for
   a generic flag valuation the valuative semigroup of
   an abelian variety need not even be finitely
   generated, so no finite SAGBI basis is guaranteed.

## Verdict

**KILLED**, structurally: Okounkov/SAGBI machinery
repackages `H⁰(J, nΘ)` convex-geometrically; it neither
produces nor constrains rational points of `J`, the
`n=1` level is rigid (`h⁰=1`), higher levels are larger
than the Mumford box and equivalent to the killed
Kummer/theta route, and the curve-level semigroup is
the known Weierstrass semigroup. Same scaling
(`h⁰ = n^g`, `g = 18`) kills it for the other gap-1
slices (t12/t17/t18). Do not re-staff in
body/semigroup/SAGBI form. Nothing here touches
saturation, Coleman, or delta_class.

## Friction footer

- Friction: moonshot numbering on disk is gappy and
  colliding (45 files present for numbers ≤45, incl. a
  duplicate idea at 39/41; 46 absent at read time), so
  distinctness was checked against files present, not
  the intended range; a parallel lane could in principle
  land the same idea under another number. Smallest
  rule that would help: reserve the moonshot number by
  creating the file (even as a stub with the title)
  before running the test, so parallel lanes can see
  the claim.
- Friction: first candidate (tropical/Berkovich) was
  already theories2 t01 N07; the novelty grep over all
  of `drafts/` (not just moonshot files) is what caught
  it — keep that as the standard check, since
  theories2's N-series hides ideas outside the
  t01–t25 titles.
