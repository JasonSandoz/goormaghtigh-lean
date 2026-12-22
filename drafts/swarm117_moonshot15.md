# swarm117 lane67 moonshot15 — Homotopy continuation / numerical algebraic geometry for the missing generator

HEAD `acb792a`. One new moonshot, cheap test run, verdict below.
No Lean/GHA/git run; this note is the only repo write (test scripts
in `/tmp`). **A killed moonshot is not progress:** H2 OPEN, C19
span 5/6, delta_paid=0, closes=0, all GRH labels whole.

## Novelty check (done before proposing)

Grepped `theories-h2.md`, `master-theory.md`,
`drafts/theories/t01–t25`, `drafts/theories2/t01–t25`,
`drafts/batchP*.md`, `drafts/b26_*.py` (B26–B50 headers), and
`drafts/swarm117_moonshot{1..10,12,13,14}.md` on disk at writing
(11 absent) for: `homotopy continuation`, `numerical algebraic`.
**Zero hits.** The swarm117 sequence so far: 1 square sieve,
2 GA/hill-climbing, 3 determinant method, 4 Vieta jumping,
5 Wagner assembly, 6 affine sieve, 7 CDCL/SMT, 8 Coppersmith,
9 NFS index calculus, 10 Mason–Stothers, 12 Gröbner/XL,
13 quantum Grover/Hallgren, 14 quantum class group. This is none
of those. Closest neighbour is 12 (also "solve the Mumford
polynomial system"), but the mechanism is disjoint: 12 is exact
algebra (F4/F5 linearization, finite-field/integer flavour),
this is numerical path-tracking over ℂ (Bertini/HomotopyContinuation.jl
style) — and the kill below is specific to the numerical/complex
setting, not shared with 12.

## The moonshot

C19: `X² = f(y)`, `f = 1+4y+…+4y³⁷`, genus 18, span 5/6, missing
functional `c5+c6=1`. A closing generator is a monic Mumford pair
`(u,v)`, `deg u = m` (say 14), `deg v < m`, `u | v²−f`, `u,v ∈ ℤ[y]`,
kernel coords hitting the missing functional. As a polynomial
system: unknowns `u₀…u_{m−1}, v₀…v_{m−1}` (2m unknowns), equations
= the m coefficients of the remainder of `v²−f` upon division by
the monic `u` (equivalently `v²−f = u·q` with quotient unknowns).
Proposal: hand this system to homotopy continuation — track
solution paths from a start system with known solutions
(total-degree / polyhedral homotopy), recover all isolated complex
solutions, and read off / round to the integer one. Same idea
applied to integral points on `X²=f(y)` itself. Numerical
algebraic geometry is routinely devastating on square systems
with isolated solutions (kinematics, chemistry); if the Mumford
system behaved that way, the missing generator would fall out of
a path-tracking run, and the found `(u,v)` would be a classical
certificate checkable exactly.

## Cheap test (run, /tmp/moonshot15_test2.py, sympy+numpy)

The system is **not square and has no isolated solutions at all**:
it is positive-dimensional of dimension exactly m. Reason: for
*any* distinct `r₁,…,r_m ∈ ℂ` (none a root of f), set
`u = ∏(y−rᵢ)` and let `v` be the degree-<m interpolant of chosen
square roots `√f(rᵢ)` at the `rᵢ`. Then `v²−f` vanishes at every
`rᵢ`, so `u | v²−f`. The solution set therefore contains the
m-dimensional family parametrised by unordered m-tuples of points
on the curve (the symmetric product `C^(m)`, mapping to the
Jacobian by Abel–Jacobi — i.e. the parametrisation is the one
already in use, nothing new).

Verified concretely:

- Exact symbolic (sympy, C19 `f` itself): roots `(1,2,3)` (m=3)
  and `(1,2,3,4,5)` (m=5), `v` = exact algebraic interpolant of
  `+√f(rᵢ)`; remainder of `v²−f` mod `u` has **all coefficients
  exactly 0** in both cases. Arbitrary roots work; integrality of
  `u` (here automatic, roots integral) buys nothing — `v` is
  wildly non-integral, and perturbing any root continuously
  keeps `u | v²−f` while destroying integrality of `u`.
- Jacobian rank (well-conditioned analogue, t=5 `f₅=1+4y+…+4y⁹`,
  m=4, roots `0.2,0.7,1.3,2.1`): max|remainder| `4.6e-12`;
  Jacobian of the 4 remainder equations in 8 unknowns has
  singular values `9.19e3, 80.8, 14.2, 5.50`, rank 4 = full row
  rank, **nullity 4 = m**. Solution set is a smooth m-fold near
  the constructed point, matching the dimension count
  (2m unknowns, m equations, m-dimensional family).
- (First attempt at m=14 on C19 directly was numerically
  ill-conditioned — remainder relative error `3e-5` at roots
  1..14, `f`-values ~10³⁸ — itself a small warning about
  path-tracking this system at C19 scale, but the kill does not
  rest on conditioning.)

## Why the standard rescues fail

1. **Slice to a square system** (add m generic linear equations,
   track isolated solutions of the slice): the sliced solutions
   are generic points of the m-fold, hence non-integral with
   probability 1. The slice only returns the wanted generator if
   it is chosen to pass through it — i.e. if the answer is
   already known. Rounding a sliced solution to the nearest
   integer `u` lands at distance O(1) from a lattice point whose
   remainder is generically enormous (remainder coefficients are
   polynomials of degree ≥2 in the unknowns with `f`-scale
   constants); there is no basin of attraction, because every
   nearby point is an equally exact complex solution.
2. **Witness sets / numerical irreducible decomposition:** these
   describe the m-dimensional component faithfully — and that is
   the problem. Integrality of `(u,v)` and the kernel-coordinate
   condition `c5+c6=1` are arithmetic, not algebraic: no equation
   over ℂ cuts the component down to the integral points, which
   are a discrete subset of a continuum. A witness set contains
   exactly the information "m-tuples of points on C", already
   known.
3. **Parameter/monodromy homotopy** (vary the roots, track):
   this just retraces the symmetric-product parametrisation.
   Searching it for small integral `u` is the original
   coefficient-box search (crack19–101 territory), with path
   tracking as pure overhead.
4. **Integral points on `X²=f(y)` directly:** 1 equation,
   2 unknowns, dimension 1 — homotopy finds points on the curve
   trivially and integrality is again invisible.

Contrast moonshot12 (Gröbner/XL): exact methods at least see the
finite-field/integer structure; the dimension obstruction above
does not by itself kill 12. It kills precisely the
complex-numerical mechanism proposed here.

## Verdict

**KILLED, structurally.** Homotopy continuation solves square
systems with isolated complex solutions; the Mumford system is
m-dimensional over ℂ by explicit construction (verified exactly
at m=3,5 on C19 `f`; Jacobian nullity = m in the analogue), and
the wanted generator is singled out only by integrality +
kernel coordinates, which no complex-algebraic or numerical
method can see. Slicing presupposes the answer; witness sets
recover only the known symmetric-product parametrisation.
No lane should be staffed on Bertini/HomotopyContinuation-style
solving for the span gap or for integral points on `C_t`.

```
RESULT swarm117_moonshot15 mechanism=homotopy_continuation_NAG novelty_grep=0_hits exact_construction_m3_m5=remainder_0 analogue_jacobian_rank=4/4 nullity=4=m verdict=KILLED_structural_positive_dimensional delta_paid=0 closes=0 EXIT:0
```

## Friction footer

- Near-collision caught by re-globbing before writing: moonshot13
  (quantum Grover) and moonshot14 landed on disk during this
  lane; an initial quantum idea was discarded on that check, and
  moonshot11 was still absent at writing, so distinctness from
  11 is asserted only against the grep corpus, not its text.
  Rule (again): re-glob `swarm117_moonshot*.md` immediately
  before committing to a mechanism, not just at lane start.
- Conditioning trap: the direct C19-scale numeric test
  (m=14, roots 1..14) produced garbage-scale remainders
  (rel. err 3e-5) that could have been misread as "construction
  fails". Exact symbolic check at small m + a scaled analogue
  for the Jacobian separated the structural fact (dimension m)
  from float noise. Rule: for C19-scale systems, exact-small +
  analogue-numeric beats direct-numeric.
- Guessed: nothing load-bearing; dimension claim is proved by
  the interpolation construction and spot-verified exactly.
